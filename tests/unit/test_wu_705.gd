extends TestCase
## WU-705: people are drawn at a larger integer zoom on the fight stage; a focused shop row scrolls into view.


func test_person_zoom_doubles_when_the_body_fits() -> void:
	var z := DuelStage.person_zoom(3.0, 20.0)
	assert_eq(z, 6.0, "a 20 px tall person at x3 doubles to x6 (120 px) inside the 182 px stage")
	assert_true(20.0 * z <= DuelStage.STAGE_HEIGHT - DuelStage.FEET_INSET, "and still fits above the feet")


func test_person_zoom_keeps_the_base_when_it_would_not_fit() -> void:
	assert_eq(DuelStage.person_zoom(3.0, 20.0, 120.0), 3.0, "a short stage keeps the old zoom")
	assert_eq(DuelStage.person_zoom(3.0, 40.0), 3.0, "a very tall texture keeps the old zoom")


func test_person_zoom_is_an_integer_multiple() -> void:
	assert_eq(DuelStage.person_zoom(4.0, 16.0) / 4.0, float(DuelStage.FIGURE_SCALE))


func test_shop_last_row_focus_stays_inside_the_scroll() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs: Node = tree.root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var shop: Control = load("res://src/ui/shop_screen.gd").new()
	tree.root.add_child(shop)
	shop.open("Test Stall", 0, [])
	await tree.process_frame
	await tree.process_frame
	var scroll: ScrollContainer = shop.get("_scroll")
	assert_true(scroll != null and scroll.follow_focus, "the list scroll follows focus")
	var list: Control = shop.get("_list")
	var buttons: Array = list.get_children().filter(func(n: Node) -> bool: return n is Button and (n as Button).visible)
	assert_gt(buttons.size(), 0)
	var last: Button = buttons[buttons.size() - 1]
	last.grab_focus()
	await tree.process_frame
	await tree.process_frame
	await tree.process_frame
	var view := scroll.get_global_rect()
	var r := last.get_global_rect()
	assert_true(r.position.y >= view.position.y - 1.0 and r.end.y <= view.end.y + 1.0, "the last row is inside the scroll's rect %s vs %s" % [r, view])
	shop.queue_free()
