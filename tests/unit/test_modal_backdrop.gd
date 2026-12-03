extends TestCase
## GFX-017: an open modal dims the world and hides the interact prompt; the log card fits its lines.

const HudScript := preload("res://src/ui/hud.gd")


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _frames(n: int = 4) -> void:
	for i in n:
		await _tree().process_frame


func test_panel_is_opaque() -> void:
	assert_eq(UIStyle.PANEL.a, 1.0)


func test_log_card_height_clamps_to_one_to_four_lines() -> void:
	assert_eq(HudScript.log_card_height(0), 20.0)
	assert_eq(HudScript.log_card_height(40), 40.0)
	assert_eq(HudScript.log_card_height(400), 80.0)


func test_backdrop_and_prompt_follow_modals() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	hud.call("_update_modal")
	var backdrop: ColorRect = hud.get("_backdrop")
	var prompt: Label = hud.get("_prompt")
	hud.call("_on_target_changed", "Elder Mo")
	assert_true(not backdrop.visible)
	assert_true(prompt.visible)
	for action: String in ["toggle_inventory", "toggle_map"]:
		var screen: Control = hud.get("_screens")[action]
		screen.open()
		hud.call("_update_modal")
		assert_true(backdrop.visible, action + " dims the world")
		assert_true(not prompt.visible, action + " hides the prompt")
		screen.close()
		hud.call("_update_modal")
		assert_true(not backdrop.visible, action + " closed")
		assert_true(prompt.visible)
	# GFX-228: a time-skip card hides the interact prompt, closing it brings it back
	var skip: Control = hud.get("_time_skip")
	skip.show_skip({"title": "Tea", "days": 1, "lines": ["x"]})
	hud.call("_update_modal")
	assert_true(not prompt.visible, "a skip card hides the prompt")
	skip.close()
	hud.call("_update_modal")
	assert_true(prompt.visible, "the prompt is back after the card")
	hud.queue_free()
	gs.end_session()


func test_log_card_grows_with_lines() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	var panel: Control = hud.get("_log_panel")
	# Start from an empty log: the start-day lines (a long forage hint wraps) would otherwise already fill the card.
	(hud.get("_log") as RichTextLabel).clear()
	(hud.get("_log_lines") as Array).clear()
	(hud.get("_log_ids") as Array).clear()
	hud.call("_on_message", "First line.", "info")
	await _frames()
	var one := panel.size.y
	hud.call("_on_message", "Second line.", "info")
	hud.call("_on_message", "Third line.", "info")
	await _frames()
	assert_true(panel.size.y > one, "three lines make a taller card than one (%s vs %s)" % [panel.size.y, one])
	hud.queue_free()
	gs.end_session()


## PERF-031: no modal is built until it is first opened; opening builds it once.
func test_modals_build_on_first_use() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	assert_eq((hud.get("_built_screens") as Dictionary).size(), 0)
	assert_true(hud.get("_shop_n") == null and hud.get("_village_book_n") == null)
	# PERF-034: the rare cards are not built either; touching one builds it once and it is a child.
	for f: String in ["_respawn_n", "_tribulation_n", "_season_card_n", "_year_end_card_n", "_sect_card_n", "_friend_card_n", "_dialogue_n", "_encounter_n", "_combat_report_n", "_pause_menu_n"]:
		assert_true(hud.get(f) == null, f + " not built on a fresh HUD")
	var card: Control = hud.get("_season_card")
	assert_true(card != null and card == hud.get("_season_card_n") and card.is_inside_tree())
	# PERF-035: dialogue, encounter, combat report and pause menu build on first use and take focus.
	var pause: Control = hud.get("_pause_menu")
	assert_true(pause == hud.get("_pause_menu_n") and pause.is_inside_tree())
	pause.open()
	assert_true(pause.visible and hud.call("_is_blocking"), "pause menu open blocks")
	pause.close()
	for f: String in ["_dialogue", "_encounter", "_combat_report"]:
		var c: Control = hud.get(f)
		assert_true(c == hud.get(f + "_n") and c.is_inside_tree() and not c.visible, f + " built once, hidden")
	var inv: Control = hud.call("_screen", "toggle_inventory")
	assert_true(inv == hud.call("_screen", "toggle_inventory"), "built once")
	assert_eq((hud.get("_built_screens") as Dictionary).size(), 1)
	assert_true(not hud.call("_any_screen_open"))
	inv.open()
	assert_true(hud.call("_any_screen_open"))
	hud.call("_close_screens")
	assert_true(not hud.call("_any_screen_open"))
	hud.call("_on_shop_requested", "Vendor", 100, [], "", [])
	assert_true(hud.get("_shop_n") != null and hud.call("_any_screen_open"))
	hud.queue_free()
	await _frames()
