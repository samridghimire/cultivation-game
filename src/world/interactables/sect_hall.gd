extends Interactable
## Recruitment hall where sects accept (or reject) new disciples, and where
## members open the mission board, attempt promotion trials (G-011b) and spend
## contribution in their sect's shop (Sects.shop_items).


## "leave" or "join:<sect id>" while the menu asks "are you sure?" (WU-032).
var _pending := ""

## MISSION-002: the sect whose hall this is ("" = open to every disciple).
@export var sect := ""


func on_menu_closed() -> void:
	_pending = ""


func get_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var player := GameState.player
	GameState.world_flags[Guidance.SECT_HALL_FLAG] = true  # GOAL-009: idempotent marker, "has seen a hall"
	if _pending != "":
		return _confirm_options()
	if not player.is_rogue() and not Sects.hall_serves(player, {"sect": sect}):
		var own := GameState.data.sects.get(sect) as SectDef
		var board := Sects.board_reason(player, GameState.data, GameState.current_region)
		options.append({"label": "Mission board (not your sect's hall)", "disabled": true, "action": func() -> void: pass,
			"reason": "This is the %s's hall. Your board: %s" % [own.name if own != null else "another sect", board.trim_prefix("The mission board is at ")]})
	elif not player.is_rogue():
		if Sects.needs_report(player):
			options.append({"label": "Report as a new disciple", "action": GameState.report_to_sect})
		else:
			options.append({"label": overview_label(player, GameState.data, GameClock.total_days, GameState.world_flags),
				"action": func() -> void: EventBus.sect_overview_requested.emit(self)})
		var ids := Sects.available_missions(player, GameState.data, GameState.world_flags)
		var ready := ids.filter(func(id: String) -> bool: return Sects.check_mission(player, GameState.data, id, GameState.world_flags) == "").size()
		options.append({"label": "Mission board (%d of %d available)" % [ready, ids.size()], "action": EventBus.mission_board_requested.emit})
		var lecture := lecture_option()
		if not lecture.is_empty():
			options.append(lecture)
		if Sects.outing_phase(player, GameState.data, GameClock.total_days) in ["notice", "open"]:  # SECT-055
			var outing_reason := Sects.check_outing(player, GameState.data, GameClock.total_days, GameState.current_region)
			options.append({"label": "Join the autumn outing to %s (%s)" % [Exploration.region_name(GameState.data, Sects.outing_region(player, GameState.data, GameClock.total_days)), Calendar.format_duration(maxi(int(Sects.outing_def(player, GameState.data)["days"]), Sects.outing_days(player, GameState.data, GameState.current_region, Sects.outing_region(player, GameState.data, GameClock.total_days))))], "action": GameState.join_outing, "disabled": outing_reason != "", "reason": outing_reason, "keep_open": true})
		if not Sects.needs_report(player) and Sects.year_end_phase(player, GameState.data, GameClock.total_days) in ["notice", "open"]:  # SECT-058, SECT-060
			var ye_reason := Sects.check_year_end(player, GameState.data, GameClock.total_days, GameState.current_region)
			options.append({"label": "Attend the year-end gathering (1 day)", "action": GameState.attend_year_end, "disabled": ye_reason != "", "reason": ye_reason, "keep_open": true})
		var along := Folk.outing_hint(player, GameState.data, GameState.npcs, GameState.world_flags, GameState.current_region, GameClock.total_days)  # FOLK-061
		if along != "":
			options.append({"label": along if along.ends_with(" days)") else along + " (1 day)", "action": GameState.explore_with_mate})
		if not Sects.contest_def(player, GameState.data).is_empty():
			var contest_reason := Sects.check_contest(player, GameState.data, GameClock.total_days)
			options.append({"label": "Enter the %s" % Sects.contest_name(player, GameState.data), "action": GameState.offer_sect_contest, "disabled": contest_reason != "", "reason": contest_reason})
		var trial := trial_option()
		if not trial.is_empty():
			options.append(trial)
	for sect: SectDef in GameState.data.sects.values():
		if player.sect.get("id", "") == sect.id:
			options.append({"label": "Leave the %s" % sect.name, "action": _ask.bind("leave"), "keep_open": true})
		elif not player.sect.has("id"):  # WU-839: a member can only join another sect after leaving
			var check := Sects.check_join(player, GameState.data, sect.id)
			var label := "Join the %s (%s)" % [sect.name, sect.alignment_tag]
			options.append({"label": label, "action": _ask.bind("join:" + sect.id), "disabled": not check["ok"], "reason": "" if check["ok"] else check["reason"], "keep_open": true})
	options.append({"label": "Balance of power", "action": EventBus.sect_balance_requested.emit})
	if not Sects.shop_items(player, GameState.data).is_empty():  # WU-839: one row, the Shop tab has the wares
		options.append({"label": "Sect treasury (%d contribution)" % Sects.contribution_balance(player), "action": EventBus.sect_treasury_requested.emit})
	options.append_array(preload("res://src/world/interactables/explore_site.gd").event_options())
	return options


## WU-608: "Sect overview: <rank>, duty n/m, <balance> contribution" for a reported member; "" otherwise.
static func overview_label(player: CharacterData, data: GameData, total_days: int, flags: Dictionary) -> String:
	var status := Sects.month_status(player, data, total_days, flags)
	if status.is_empty() or Sects.needs_report(player):
		return ""
	var def: SectDef = data.sects[player.sect["id"]]
	var duty := "no duty"
	if int(status["duty"]) > 0:
		duty = "duty done" if int(status["progress"]) >= int(status["duty"]) else "duty %d/%d" % [int(status["progress"]), int(status["duty"])]
	return "Sect overview: %s, %s, %d contribution" % [def.rank_name(int(player.sect["rank"])), duty, int(status["balance"])]


func _ask(what: String) -> void:
	_pending = what


## "No" first (so gamepad focus lands on the safe choice), then "Yes".
func _confirm_options() -> Array[Dictionary]:
	var text := confirm_text(GameState.player, GameState.data, _pending)
	var yes: Callable = GameState.leave_sect if _pending == "leave" else GameState.join_sect.bind(_pending.trim_prefix("join:"))
	var yes_label := "Yes, leave the sect" if _pending == "leave" else "Yes, join the sect"
	return [
		{"label": "No", "action": _ask.bind(""), "keep_open": true, "description": text},
		{"label": yes_label, "action": func() -> void:
			_pending = ""
			yes.call(), "description": text},
	]


## What the player gives up (leave) or takes on (join "join:<id>").
static func confirm_text(player: CharacterData, data: GameData, what: String) -> String:
	if what == "leave":
		var sect: SectDef = data.sects.get(String(player.sect.get("id", "")))
		if sect == null:
			return "Leave your sect?"
		var text := "Leave %s? You lose your rank (%s), %d contribution and standing with the sect." % [sect.name, sect.rank_name(int(player.sect.get("rank", 0))), int(player.sect.get("contribution", 0))]
		var penalty := int(data.sect_reputation.get("leave_penalty", 0))
		if penalty > 0:
			text += " Your reputation with them drops by %d." % penalty
		return text
	var join: SectDef = data.sects.get(what.trim_prefix("join:"))
	if join == null:
		return "Join this sect?"
	var duty := ""
	if not join.ranks.is_empty() and int(join.ranks[0].get("monthly_duty", 0)) > 0:
		duty = " Monthly duty: %d contribution." % int(join.ranks[0]["monthly_duty"])
	var perks := Sects.membership_line(player, data, join.id)
	if perks != "":
		perks = " " + perks
	return "Join %s (%s sect)?%s%s You can leave later, at a cost." % [join.name, join.alignment_tag, perks, duty]


## "Attend <lecture> (N days)" for a disciple whose sect holds a monthly lecture
## (disabled with Sects.check_lecture's reason); {} otherwise.
func lecture_option() -> Dictionary:
	var lecture := Sects.lecture_def(GameState.player, GameState.data)
	if lecture.is_empty():
		return {}
	var reason := Sects.check_lecture(GameState.player, GameState.data, GameClock.total_days)
	return {"label": "Attend %s (%s)" % [lecture.get("name", "the lecture"), Calendar.format_duration(int(lecture.get("days", 1)))], "action": GameState.attend_lecture, "disabled": reason != "", "reason": reason, "keep_open": true}


## "Attempt the trial for <rank> (vs <foe>, <danger>)" when the next rank of the
## player's sect has a promotion trial (Sects.check_promotion reason when
## disabled); {} otherwise.
func trial_option() -> Dictionary:
	var player := GameState.player
	var data := GameState.data
	var enemy_id := Sects.trial_enemy(player, data)
	if enemy_id == "":
		return {}
	var sect: SectDef = data.sects[player.sect["id"]]
	var enemy: Dictionary = data.enemies[enemy_id]
	var label := "Attempt the trial for %s (vs %s, %s)" % [sect.rank_name(Sects.next_rank(player, data)), enemy["name"], UIStyle.fight_label(player, data, enemy)]
	var reason := Sects.check_promotion(player, data)
	return {"label": label, "action": GameState.offer_promotion_trial, "disabled": reason != "", "reason": reason}


## One "Claim <item>" entry per item in the player's sect shop; unavailable
## ones are disabled with the Sects.check_purchase reason.
func shop_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var player := GameState.player
	var data := GameState.data
	for entry in Sects.shop_items(player, data):
		var item_id := String(entry["item_id"])
		var label := "Claim %s (%d of %d contribution)" % [data.items[item_id].get("name", item_id), int(entry["contribution"]), Sects.contribution_balance(player)]
		var reason := Sects.check_purchase(player, data, item_id)
		options.append({"label": label, "action": GameState.buy_with_contribution.bind(item_id), "disabled": reason != "", "reason": reason, "keep_open": true})
	return options
