extends Interactable
## A place to cultivate. Denser spiritual energy = faster qi gathering.
## Spouses living in this region can join for dual cultivation (FAM-002b)
## or try for a child (FAM-003c). A breakthrough that brings a Heavenly
## Tribulation opens the TribulationScreen first (TRIB-001b).
## Glimpsed Dao insights can be contemplated here (DAO-001b), and the body
## tempered (BODY-001).

@export var qi_density := 1.0


func get_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	options.append_array(next_stage_option(qi_density, func(days: int) -> void: GameState.cultivate(days, qi_density)))
	if not options.is_empty():
		var far := far_spot_line(GameState.player, GameState.data, GameState.current_region, GameState.world_flags, qi_density)
		if far != "":
			options[0]["description"] = String(options[0].get("description", "")) + "\n" + far
	options.append_array([
		{"label": "Meditate (1 month)", "description": GameState.meditation_preview(Calendar.DAYS_PER_MONTH, qi_density), "action": GameState.cultivate.bind(Calendar.DAYS_PER_MONTH, qi_density), "keep_open": true},
		{"label": "Closed-door cultivation (1 year)", "description": GameState.meditation_preview(Calendar.DAYS_PER_YEAR, qi_density), "action": GameState.cultivate.bind(Calendar.DAYS_PER_YEAR, qi_density), "keep_open": true},
	])
	var qi_note := Weather.effect_note(GameState.data, Weather.of(GameState.data, GameState.current_region, GameClock.total_days), "meditate")
	if qi_note != "" and options.size() >= 2:
		var meditate: Dictionary = options[options.size() - 2]
		meditate["description"] = String(meditate.get("description", "")) + "\n" + qi_note
	options.append_array(_dual_cultivation_options())
	options.append_array(_friend_meditation_options())
	if Cultivation.can_attempt_breakthrough(GameState.player, GameState.data):
		var chance := Cultivation.breakthrough_chance(GameState.player, GameState.data)
		var odds := Guidance.chance_text(GameState.player, GameState.data)
		var pill_hint := Guidance.pill_source_hint(GameState.player, GameState.data)
		if pill_hint != "":
			odds += "\n" + pill_hint
		var risk := Guidance.breakthrough_risk_text(GameState.player, GameState.data)
		if risk != "":
			odds += "\n" + risk
		var patience := Guidance.breakthrough_patience_line(GameState.player, GameState.data)
		if patience != "":
			odds += "\n" + patience
		var tone := ""
		if GameState.tribulation_preview()["has_tribulation"]:
			var trib := Guidance.tribulation_note(GameState.player, GameState.data)
			if not trib.is_empty():
				odds += "\n" + String(trib["text"])
				tone = String(trib["tone"])
			# A tribulation can kill: show the preparation screen before attempting.
			options.append({"label": "Attempt breakthrough (%d%% chance, Heavenly Tribulation!)" % int(chance * 100), "description": odds, "tone": tone, "action": EventBus.tribulation_prepare_requested.emit})
		elif GameState.player.realm_index + 1 >= 2:
			# Foundation Establishment and up: the breakthrough window shows the terms first (WU-134).
			options.append({"label": "Attempt breakthrough (%d%% chance)" % int(chance * 100), "description": odds, "action": EventBus.breakthrough_prepare_requested.emit})
		else:
			options.append({"label": "Attempt breakthrough (%d%% chance)" % int(chance * 100), "description": odds, "action": GameState.attempt_breakthrough, "keep_open": true})
	for tech_id in GameState.player.techniques:
		if Techniques.is_mastered(GameState.player, GameState.data, tech_id):
			continue
		var tech_name: String = GameState.data.techniques[tech_id].name
		options.append({"label": "Practice %s (1 month)" % tech_name, "action": GameState.practice_technique.bind(tech_id, Calendar.DAYS_PER_MONTH), "keep_open": true})
	options.append_array(_contemplation_options())
	var temper := _temper_option()
	if not temper.is_empty():
		options.append(temper)
	return options


## "Contemplate the <insight> (1 month)" for each glimpsed Dao insight (DAO-001b).
func _contemplation_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	for insight_id in Dao.known_ids(p, data):
		var label := "Contemplate the %s (1 month) [%s]" % [Dao.def_of(data, insight_id)["name"], Dao.progress_text(p, data, insight_id)]
		var reason := Dao.check_contemplate(p, data, insight_id)
		if Weather.dao_mult(data, Weather.of(data, GameState.current_region, GameClock.total_days), insight_id) > 1.0:
			label += " " + Weather.effect_note(data, "storm", "meditate")
		options.append({"label": label, "action": GameState.contemplate_dao.bind(insight_id, Calendar.DAYS_PER_MONTH), "disabled": reason != "", "reason": reason, "keep_open": true})
	return options


## "Temper your body: <stage> (cost)" with the BodyTempering.check_temper reason
## when disabled; {} once the body is fully tempered.
static func _temper_option() -> Dictionary:
	var p := GameState.player
	var data := GameState.data
	var stage := BodyTempering.next_stage(p, data)
	if stage.is_empty():
		return {}
	var label := "Temper your body: %s (%s)" % [stage["name"], BodyTempering.describe_next(p, data)]
	var reason := BodyTempering.check_temper(p, data)
	return {"label": label, "action": GameState.temper_body, "disabled": reason != "", "reason": reason, "keep_open": true}


## WU-321: "Cloud-Sea Cliff in Azure Peak (10 days away): about 1 month and 24 days."; empty without a far offer.
static func far_spot_line(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, density: float) -> String:
	var offer := Guidance.far_qi_offer(c, data, region_id, flags, density)
	if offer.is_empty():
		return ""
	var where := String(offer["region_name"])
	if int(offer["away"]) > 0:
		where += " (%s away)" % Calendar.format_duration(int(offer["away"]))
	return "%s in %s: about %s." % [GameData.plain_name(String(offer["place"])), where, Calendar.format_duration(int(offer["days_far"]))]


## "Meditate until the next layer (~N days)" (WU-034); empty at the bottleneck or when
## the wait is over a year. `run` takes the number of days to meditate.
static func next_stage_option(density: float, run: Callable) -> Array[Dictionary]:
	var days := GameState.days_to_next_stage(density)
	if days < 0 or days > Calendar.DAYS_PER_YEAR:
		return []
	var p := GameState.player
	var realm: RealmDef = GameState.data.realms[p.realm_index]
	var goal := "the next layer" if realm.id == "qi_refining" else "the next stage"
	if p.stage == realm.stage_count() - 1:
		goal = "your bottleneck"
	return [{"label": "Meditate until %s (~%s)" % [goal, Calendar.format_duration(days)], "description": GameState.meditation_preview(days, density), "action": run.bind(days), "keep_open": true}]


func _dual_cultivation_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	for spouse in Family.spouses_in_region(p, GameState.npcs, data, GameState.current_region):
		var bonus := roundi((Family.dual_multiplier(p, spouse, data) - 1.0) * 100.0)
		var label := "Dual cultivate with %s (1 month, +%d%% qi)" % [spouse.name, bonus]
		var reason := Family.check_dual_cultivation(p, spouse, data)
		options.append({"label": label, "description": GameState.meditation_preview(Calendar.DAYS_PER_MONTH, qi_density * Family.dual_multiplier(p, spouse, data)), "action": GameState.dual_cultivate.bind(spouse.id, Calendar.DAYS_PER_MONTH, qi_density), "disabled": reason != "", "reason": reason, "keep_open": true})
		var child_days := int(Children.rules(data).get("conception_days", 30))
		label = "Try for a child with %s (%s)" % [spouse.name, Calendar.format_duration(child_days)]
		reason = Children.check_conception(p, spouse, data)
		options.append({"label": label, "action": GameState.try_for_child.bind(spouse.id), "disabled": reason != "", "reason": reason, "keep_open": true})
	return options


## FOLK-052: "Meditate with <friend> (7 days)" for up to two friends who can sit with you here.
func _friend_meditation_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var data := GameState.data
	var rules := Folk.meditation_rules(data)
	var ids := Folk.meditation_friends(GameState.player, data, GameState.npcs, GameState.npc_favor, GameState.world_flags, GameState.current_region, GameClock.total_days)
	for id in ids.slice(0, 2):
		var npc: CharacterData = GameState.npcs[id]
		options.append({"label": "Meditate with %s (%d days)" % [npc.name, int(rules.get("days", 7))],
			"description": "+%d%% qi, favor +%d. Once every %d days." % [roundi((float(rules.get("qi_mult", 1.1)) - 1.0) * 100.0), int(rules.get("favor", 2)), int(rules.get("cooldown_days", 14))],
			"action": GameState.request_friend_meditation.bind(id, qi_density), "keep_open": true})
	return options


## GFX-349c: the marsh isle is a round earth-and-tuft island, not a tile crop.
func draw_generated_art() -> bool:
	if art_look == "room":  # GFX-499: a rented room in the city is a roofed house with a door lantern, not a mossy hut
		PlaceArt.draw(self, "workshop", size, color, false, display_name, building_style, winter)
		var lamp := Vector2(size.x * 0.18, size.y * 0.5 - 30.0)
		draw_line(lamp + Vector2(0, -8), lamp + Vector2(0, -4), Color("4f3d26"), 1.0)
		draw_rect(Rect2(lamp + Vector2(-3, -4), Vector2(6, 8)), Color("e8742a"))
		draw_rect(Rect2(lamp + Vector2(-3, -4), Vector2(6, 8)), Color("2b2118"), false, 1.0)
		return true
	if art_look == "cliff":  # GFX-502: a rock ledge over the cloud sea, not the pack's pink pillar
		RidgeArt.cliff_seat(self, size / 2.0, color, winter)
		return true
	if art_look != "isle":
		return false
	PlaceArt.draw_isle(self, size, region_id, season, hash(display_name))
	return true


## GFX-349c: the isle has no sprite at all (it must not fall back to the plain meditation stump).
func sprite_keys() -> PackedStringArray:
	return PackedStringArray() if art_look == "isle" or art_look == "room" or art_look == "cliff" else super.sprite_keys()


## GFX-363: Mossy Clearing sits on a moss carpet, ringed by a few flowers and tufts (the back ones under the stone).
func _draw_art_underlay() -> void:
	if art_look != "moss":
		return
	PlaceArt.draw_moss_carpet(self, size, hash(display_name), season)
	for t: Dictionary in PlaceArt.moss_ring(size, region_id, season, hash(display_name)):
		if not t["front"]:
			draw_texture_rect(t["tex"], t["rect"], false)


func _draw_art_overlay() -> void:
	if art_look != "moss":
		return
	for t: Dictionary in PlaceArt.moss_ring(size, region_id, season, hash(display_name)):
		if t["front"]:
			draw_texture_rect(t["tex"], t["rect"], false)
