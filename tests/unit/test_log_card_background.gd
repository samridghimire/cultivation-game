extends TestCase
## WU-813: the message log card hides its dark box while the log has no lines, and shows it with one.


func test_empty_log_has_no_background() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var bus := root.get_node("EventBus")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	bus.clear_history()
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	hud.call("_fit_log_card")
	assert_false(hud.call("log_card_background_shown"), "empty log: background hidden")
	bus.post("A breeze stirs.", "info")
	hud.call("_fit_log_card")
	assert_true(hud.call("log_card_background_shown"), "one line: background shown")
	hud.free()
	gs.end_session()
	bus.clear_history()
