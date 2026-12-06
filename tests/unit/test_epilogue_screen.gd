extends TestCase
## END-002: the Ascension epilogue screen.


func _summary() -> Dictionary:
	return {"name": "Li Wei", "age_years": 412, "realm_name": "Tribulation Transcendence Peak", "alignment_value": 55,
		"alignment_label": "Upright", "path": "righteous", "sect_name": "Azure Cloud Sect", "sect_rank_name": "Elder",
		"deeds_count": 2, "top_deeds": ["Saved the village", "Slew the boar"], "clan_name": "Li", "descendants_count": 5,
		"children_count": 2, "spouse_name": "Mei", "professions": [{"name": "Alchemist", "rank_name": "Adept"}],
		"years_cultivated": 90, "deaths": 1}


func test_lines_cover_the_life() -> void:
	var text := "\n".join(EpilogueScreen.summary_lines(_summary()))
	for part in ["Li Wei", "412", "Tribulation Transcendence", "righteous", "Azure Cloud Sect", "Elder", "Saved the village", "Clan: Li", "Spouse: Mei", "descendants: 5", "Alchemist (Adept)", "Years in seclusion: 90", "Artifact lives spent: 1"]:
		assert_true(text.contains(part), part + " in " + text)
	assert_false(text.contains("<null>"), text)


func test_lines_skip_empty_parts_for_a_rogue() -> void:
	var s := _summary()
	s["sect_name"] = ""
	s["clan_name"] = ""
	s["spouse_name"] = ""
	s["children_count"] = 0
	s["descendants_count"] = 0
	s["professions"] = []
	s["top_deeds"] = []
	s["deaths"] = 0
	var text := "\n".join(EpilogueScreen.summary_lines(s))
	assert_true(text.contains("rogue"), text)
	for part in ["Clan:", "Spouse:", "Children", "Professions", "Deeds", "Artifact lives"]:
		assert_false(text.contains(part), part + " in " + text)


func test_game_ended_opens_screen_with_focused_button() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await root.get_tree().process_frame
	EventBus.game_ended.emit(_summary())
	await root.get_tree().process_frame
	var screen: EpilogueScreen = hud.call("epilogue_screen")
	assert_true(screen != null and screen.visible)
	assert_true((screen.find_child("Lines", true, false) as Label).text.contains("Li Wei"))
	assert_true(screen.find_children("*", "Button", true, false)[0].has_focus())
	assert_true(bool(hud.call("_is_blocking")), "[REVIEW] the epilogue blocks the world (no walking behind it)")
	hud.queue_free()


func test_ascended_save_opens_screen_on_hud_load() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	var c := new_character()
	c.ascended = true
	gs.start_session(c)
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await root.get_tree().process_frame
	await root.get_tree().process_frame
	var screen: EpilogueScreen = hud.call("epilogue_screen")
	assert_true(screen != null and screen.visible)
	hud.queue_free()


func test_report_open_defers_epilogue_until_closed() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await root.get_tree().process_frame
	var trib: Control = hud.get("_tribulation")
	trib.visible = true
	EventBus.game_ended.emit(_summary())
	await root.get_tree().process_frame
	assert_true(trib.visible, "report stays open")
	assert_true(hud.call("epilogue_screen") == null or not (hud.call("epilogue_screen") as Control).visible)
	assert_true(bool(hud.call("_is_blocking")))
	trib.call("close")
	await root.get_tree().process_frame
	var screen: EpilogueScreen = hud.call("epilogue_screen")
	assert_true(screen != null and screen.visible, "epilogue opens after the report closes")
	hud.queue_free()
