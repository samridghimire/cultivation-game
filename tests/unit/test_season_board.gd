extends TestCase
## WU-466: the village board's season task card: option label, near-village gating, rows and focus.


func _tasks(done: Array) -> Array:
	var out: Array = []
	for i in done.size():
		out.append({"text": "Task %d" % (i + 1), "n": 1 if done[i] else 0, "count": 1, "done": done[i]})
	return out


func test_option_label_for_0_2_and_3_done() -> void:
	assert_eq(SeasonBoard.option_label(_tasks([false, false, false]), "spring"), "Village tasks this spring (0 of 3 done)")
	assert_eq(SeasonBoard.option_label(_tasks([true, true, false]), "spring"), "Village tasks this spring (2 of 3 done)")
	assert_eq(SeasonBoard.option_label(_tasks([true, true, true]), "spring"), "Village tasks this spring: all done")


func test_one_left_line_only_near_qingshi() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	assert_true(SeasonBoard.near_village(gs.data, "qingshi_village"))
	var far := ""
	for id: String in gs.data.regions:
		if id != "qingshi_village" and not Exploration.is_nearby(gs.data, id, "qingshi_village"):
			far = id
			break
	assert_true(far != "", "some region lies more than one road from Qingshi")
	assert_false(SeasonBoard.near_village(gs.data, far))


func test_journal_header_names_qingshi_when_elsewhere() -> void:
	assert_eq(JournalScreen.season_header("qingshi_village"), "The season's tasks")
	assert_true(JournalScreen.season_header("misty_forest").contains("(in Qingshi Village)"))


func test_board_builds_rows_and_takes_focus() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	var board := SeasonBoard.new()
	root.add_child(board)
	board.build(_tasks([true, false, false]), "spring", "", "Old shrine: 1 of 4 stages restored", "5 stones")
	board.visible = true
	assert_eq(board.row_count(), 3)
	board.first_row().grab_focus()
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_true(board.first_row().has_focus())
	board.close()
	assert_false(board.visible)
	board.queue_free()


func test_board_option_on_bounty_board_in_qingshi() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(new_character())
	gs.current_region = "qingshi_village"
	var board := preload("res://src/world/interactables/bounty_board.gd").new()
	var opts: Array[Dictionary] = board.get_options()
	assert_true(String(opts[0]["label"]).begins_with("Village tasks this"))
	board.free()


func test_where_line_only_when_text_lacks_the_place() -> void:
	assert_eq(SeasonBoard.where_line("Sell herbs at the Herb Stall", "herb stall"), "")
	assert_eq(SeasonBoard.where_line("Win a contest", "Qingshi Village"), "at Qingshi Village")
	assert_eq(SeasonBoard.where_line("Win a contest", ""), "")


func test_done_row_has_checked_box_and_where_line() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	root.get_node("GameState").start_session(new_character())
	var board := SeasonBoard.new()
	root.add_child(board)
	var tasks := _tasks([true, false])
	tasks[0]["where"] = "Old Well"
	board.build(tasks, "spring", "", "", "5 stones")
	assert_true(board.row_check(0).checked)
	assert_false(board.row_check(1).checked)
	assert_eq(board.row_button(0).get_parent().get_child_count(), 2, "where on its own line")
	assert_eq(board.row_button(1).get_parent().get_child_count(), 1)
	board.queue_free()


func test_shop_title_is_one_line_with_notes_in_another_label() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	var shop := ShopScreen.new()
	root.add_child(shop)
	shop.open("Wandering Merchant")
	assert_eq(shop._title.text, "Wandering Merchant")
	assert_true(shop._title_notes != null)
	assert_false(shop._title_notes.text.begins_with(" "))
	shop.queue_free()


## WU-639: the spring set's world spots in Qingshi.
func test_task_spots_for_spring_set() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var data: GameData = gs.data
	var tasks: Array = [
		{"id": "a", "kind": "catch", "target": "peach_blossom_bream", "count": 1},
		{"id": "b", "kind": "gather", "target": "spirit_herb", "count": 3},
		{"id": "c", "kind": "contest", "target": "qingming_festival", "count": 1},
	]
	var spots := SeasonBoard.task_spots(data, "qingshi_village", tasks, {}, "spring", 0)
	var by_task: Dictionary = {}
	for s: Dictionary in spots:
		by_task[s["task_id"]] = s["interactable_id"]
	assert_eq(by_task.get("a"), "Village Pond Jetty")
	assert_eq(by_task.get("b"), "Village Herb Slope")
	assert_false(by_task.has("c"), "a contest has no spot and is skipped")
	# in winter the bream is not in the table; a finished task is skipped
	assert_eq(SeasonBoard.task_spots(data, "qingshi_village", [tasks[0]], {}, "winter", 0).size(), 0)
	assert_eq(SeasonBoard.task_spots(data, "qingshi_village", [tasks[1]], {"b": 3}, "spring", 0).size(), 0)
	assert_eq(SeasonBoard.task_spots(data, "no_such_region", tasks, {}, "spring", 0).size(), 0)


func test_season_line_wording() -> void:
	var t := func(done: bool, text: String) -> Dictionary: return {"text": text, "done": done}
	assert_eq(SeasonBoard.season_line([t.call(true, "A"), t.call(false, "Land a bream."), t.call(false, "C")], "spring"), "Spring tasks 1/3: Land a bream.")
	assert_eq(SeasonBoard.season_line([t.call(true, "A"), t.call(true, "B"), t.call(false, "C")], "spring"), "", "one left keeps WU-462's wording")
	assert_eq(SeasonBoard.season_line([], "spring"), "")
	assert_true(SeasonBoard.season_line([t.call(false, "x".repeat(80)), t.call(false, "B")], "spring").length() < 50)


func test_task_spots_skip_done_tasks() -> void:
	var data: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	var tasks := SeasonTasks.tasks_for(data, 3)
	var all := SeasonBoard.task_spots(data, SeasonTasks.REGION, tasks, {}, SeasonTasks.season_name(3), 3)
	var progress := {}
	for t: Dictionary in tasks:
		progress[String(t["id"])] = int(t["count"])
	assert_eq(SeasonBoard.task_spots(data, SeasonTasks.REGION, tasks, progress, SeasonTasks.season_name(3), 3).size(), 0, "a done task draws no marker")
	assert_true(all.size() >= 1, "open tasks get markers")


func test_marker_size_constants_readable() -> void:
	assert_true(SeasonMarkers.SCALE >= 1.3, "WU-673: the leaf is larger than the first cut")
	assert_true(SeasonMarkers.PULSE < 0.3)


## WU-693: the leaf also marks a place one road from Qingshi (Misty Pond Jetty for the Lotus Bass), by season.
func test_markers_names_for_nearby_region() -> void:
	var data: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	var bass: Dictionary = {"id": "bass", "kind": "catch", "target": "lotus_bass", "count": 1}
	var hunt: Dictionary = {"id": "h", "kind": "hunt", "target": "wild_boar", "count": 1}
	var summer := SeasonMarkers.names_for(data, "misty_forest", [bass, hunt], {}, "summer", 0)
	assert_true(summer.has("Misty Pond Jetty"), "summer bass marks the misty pond")
	assert_eq(summer.size(), 1, "a hunt task marks nothing away from Qingshi")
	assert_eq(SeasonMarkers.names_for(data, "misty_forest", [bass], {"bass": 1}, "summer", 0).size(), 0, "done unmarks")
	assert_eq(SeasonMarkers.names_for(data, "misty_forest", [bass], {}, "winter", 0).size(), 0, "no bass in winter")
	assert_eq(SeasonMarkers.names_for(data, "misty_forest", [bass], {}, "summer", 0, "Misty Pond Jetty").size(), 0, "goal place skipped")
