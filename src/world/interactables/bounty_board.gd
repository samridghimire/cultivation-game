extends Interactable
## A bounty board (BOUNTY-001, WU-076): lists the hunts posted for the player and
## lets them take one or abandon the active hunt.


## " (here)", " (N days away)" for a direct road, "" for regions further off (WU-092).
static func distance_note(c: CharacterData, data: GameData, from_id: String, to_id: String) -> String:
	if from_id == to_id:
		return " (here)"
	for route: Dictionary in Exploration.routes(c, data, from_id):
		if route["to"] == to_id and route["ok"]:
			return " (%s away)" % Calendar.format_duration(int(route["days"]))
	return ""


## WU-732: one row shape: "[Deadly] Foe · Region (3 days away) · 143 stones (+30%) · 0 in 100, to the death".
static func hunt_label(foe: String, chance: float, region: String, note: String, pay: String, lethal: bool) -> String:
	var where := region + note
	if note == " (here)":
		where = "here"
	return "[%s] %s · %s · %s · %d in 100%s" % [Combat.odds_word(chance), foe, where, pay, roundi(chance * 100.0), ", to the death" if lethal else ""]


## WU-729: hunt rows best odds first (stable for ties); each row carries "chance" (0..1). Pure.
static func sort_hunts(rows: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r: Dictionary in rows:
		var i := out.size()
		while i > 0 and float(out[i - 1]["chance"]) < float(r["chance"]):
			i -= 1
		out.insert(i, r)
	return out


## WU-729: the Combat rating band ("Weak", "Even", "Risky", "Dangerous", "Deadly") of a hunt's win chance.
static func hunt_band(chance: float) -> String:
	return Combat.label_for_chance(chance)


## WU-729: the row's text colour: its band's row colour, Deadly dimmed (still selectable).
static func hunt_color(chance: float) -> Color:
	var band := hunt_band(chance)
	var col := UIStyle.row_danger_color(band)
	return col.darkened(0.25) if band == "Deadly" else col


## WU-730: the short info row: the stage and place, without the long duration or the qi multiplier tail.
## SIM-190: a non-empty `lever` (Guidance.bounty_lever) replaces the long wait: "Nothing here suits you yet. An Iron Sword (...) puts ...".
static func info_label(goal: String, lever: String = "") -> String:
	if lever != "":
		return "Nothing here suits you yet. %s" % lever
	if goal == "":
		return "Nothing here suits you yet. Grow stronger first"
	var out := goal
	var comma := out.find(",")
	var at := out.find(" at ")
	if comma >= 0 and at > comma:
		out = out.substr(0, comma) + out.substr(at)  # drop "10 months and 6 days"
	var paren := out.find(" (")
	if paren >= 0:
		out = out.substr(0, paren)  # drop the qi multiplier tail
	return "Nothing here suits you yet. Next: %s" % out


## WU-729: true when there are hunts and every one is Deadly.
static func all_deadly(rows: Array[Dictionary]) -> bool:
	if rows.is_empty():
		return false
	for r: Dictionary in rows:
		if hunt_band(float(r["chance"])) != "Deadly":
			return false
	return true


func get_options() -> Array[Dictionary]:
	var c: CharacterData = GameState.player
	var data: GameData = GameState.data
	var today := GameClock.total_days
	var options: Array[Dictionary] = []
	var hunts: Array[Dictionary] = []
	var tasks := GameState.season_tasks()  # WU-466
	if not tasks.is_empty() and GameState.current_region == SeasonTasks.REGION:
		options.append({"label": SeasonBoard.option_label(tasks, SeasonTasks.season_name(today)), "action": EventBus.season_board_requested.emit})
	for b: Dictionary in Bounties.offers(c, data, today, GameState.current_region):
		var enemy: Dictionary = data.enemies.get(String(b["enemy"]), {})
		var paid := Bounties.paid_stones(c, data, b)
		var pay := "%d stones" % paid
		if paid > int(b["reward_stones"]):
			pay += " (+%d%%)" % roundi((Renown.bounty_multiplier(c, data, String(b["region"])) - 1.0) * 100.0)
		var chance := Combat.win_chance(c, data, enemy)
		var label := hunt_label(String(enemy.get("name", b["enemy"])), chance, Exploration.region_name(data, String(b["region"])), distance_note(c, data, GameState.current_region, String(b["region"])), pay, bool(enemy.get("lethal", false)))
		if hunt_band(chance) == "Deadly":
			label += Guidance.fair_from_suffix(c, data, enemy)  # SIM-197
		var reason := Bounties.check_take(c, data, String(b["id"]), today)
		var style_note := Combat.style_sentence(c, data, enemy)  # WU-862
		hunts.append({"label": label, "description": Warnings.append_to(c, "%s (%s to finish)%s%s" % [b["text"], Calendar.format_duration(int(b["days"])), " The extra pay is your renown in %s." % Exploration.region_name(data, String(b["region"])) if paid > int(b["reward_stones"]) else "", style_note]), "action": GameState.take_bounty.bind(String(b["id"])), "disabled": reason != "", "reason": reason, "keep_open": true, "chance": chance, "color": hunt_color(chance), "foe": enemy})
	hunts = sort_hunts(hunts)
	if not hunts.is_empty():
		# WU-857: the hunt rows re-rate under the chosen tactic; the row's odds are for the top-listed hunt (review fix).
		options.append(ChoiceMenu.tactic_option(hunts[0]["foe"] as Dictionary))
	options.append_array(hunts)
	if all_deadly(hunts):
		var goal := Guidance.stage_goal_hint(c, data, GameState.current_region).trim_prefix("Goal: ")
		options.append({"label": info_label(goal, Guidance.bounty_lever(c, data, GameState.current_region, today)), "disabled": true, "reason": "Take on easier work until you are stronger.", "action": func() -> void: pass})
	var village_beast := GameState.village_hunt_quarry()  # WILD-016
	if village_beast != "":
		var vname: String = data.enemies.get(village_beast, {}).get("name", village_beast)
		options.append({"label": "Join the village hunt: %s (1 day)" % vname, "description": VillageHunt.notice(data, GameState.current_region, today), "action": GameState.join_village_hunt})
	var hunt := Bounties.active(c, data, today)
	if not hunt.is_empty():
		var prey: String = data.enemies.get(String(hunt["enemy"]), {}).get("name", hunt["enemy"])
		options.append({"label": "Abandon your hunt (%s)" % prey, "action": GameState.abandon_bounty, "keep_open": true})
	if options.is_empty():
		options.append({"label": "Nothing is posted for you", "disabled": true, "reason": "Come back as you grow stronger.", "action": func() -> void: pass})
	return options
