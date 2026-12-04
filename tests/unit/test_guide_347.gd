extends TestCase
## GUIDE-347: the home line names the season item and fits the card's 84 characters.

const HudScript := preload("res://src/ui/hud.gd")


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func test_home_task_item_keeps_the_noun() -> void:
	assert_eq(Guidance.home_task_item("Land a Peach-Blossom Bream at Village Pond Jetty."), "Peach-Blossom Bream")
	assert_eq(Guidance.home_task_item("Land a Peach-Blossom Bream."), "Peach-Blossom Bream")
	assert_eq(Guidance.home_task_item("Gather 3 Spirit Herbs"), "Gather 3 Spirit Herbs")
	assert_eq(Guidance.home_task_item("Fish"), "Fish")


func test_home_line_names_item_in_every_season_and_road() -> void:
	var gs := _gs()
	var c := CharacterFactory.create("Homesick", gs.data, seeded_rng(5))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	var checked := 0
	for season_day in [0, 90, 180, 270]:
		for id: String in gs.data.regions.keys():
			var d := Guidance.route_days(c, gs.data, id, SeasonTasks.REGION)
			if id == SeasonTasks.REGION or d < 1 or d > 12:
				continue
			var line := Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, id, season_day)
			if line == "":
				continue
			checked += 1
			assert_true(line.length() <= Guidance.HOME_LINE_MAX, line)
			assert_eq(HudScript.cap_hint(line), line, "the card keeps the whole line")
			assert_true(line.begins_with("Home to Qingshi (%dd): " % d), line)
			if line.contains(" task: "):
				assert_false(line.contains("…"), "item not cut: " + line)
	assert_true(checked > 0, "some home line was built")


func test_every_catch_gather_text_fits_uncut() -> void:
	var gs := _gs()
	var longest := 0
	for day in [0, 90, 180, 270]:
		for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
			if ["catch", "gather"].has(String(t["kind"])):
				var item := Guidance.home_task_item(String(t.get("text", "")))
				longest = maxi(longest, item.length())
				assert_true(item != "" and not item.ends_with("."), item)
	var room := Guidance.HOME_LINE_MAX - "Home to Qingshi (12d): Summer task: ".length()
	assert_true(longest <= room, "longest item %d must fit %d" % [longest, room])
