extends TestCase
## GUIDE-336: SeasonTasks.where_region, and the season lines that say a task is done right here (not at home).


const FOREST := "misty_forest"


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


## A year-1 summer day.
func _summer() -> int:
	for d in range(0, 120):
		if Calendar.season_of(d).to_lower() == "summer" and Calendar.days_left_in_season(d) > 20:
			return d
	return 0


func _task(data: GameData, day: int, id: String) -> Dictionary:
	for t: Dictionary in SeasonTasks.tasks_for(data, day):
		if String(t["id"]) == id:
			return t
	return {}


func _start() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Angler", gs.data, seeded_rng(5))
	gs.start_session(c)
	return c


func test_where_region_names_the_forest_pond() -> void:
	var c := _start()
	var data: GameData = _gs().data
	var day := _summer()
	var bass := _task(data, day, "summer_bass")
	assert_true(not bass.is_empty(), "summer_bass is a year-1 summer task")
	assert_eq(SeasonTasks.where_region(bass, c, data, day), FOREST)
	assert_true(SeasonTasks.where(bass, c, data, day).contains("Misty Forest"))


func test_home_call_ignores_a_task_done_elsewhere() -> void:
	var c := _start()
	var gs := _gs()
	var day := _summer()
	var line := Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, FOREST, day)
	assert_true(not line.contains("Summer task"), "pond task is no home reason: %s" % line)


func test_status_line_says_here_in_the_forest_only() -> void:
	var c := _start()
	var data: GameData = _gs().data
	var day := _summer()
	var tasks: Array = SeasonTasks.list(c, data, day)
	var line := Guidance.season_status_line(data, FOREST, tasks, SeasonTasks.season_name(day))
	assert_true(line.begins_with("Summer task here: "), line)
	assert_true(line.contains("Misty Pond Jetty"), line)
	var home := Guidance.season_status_line(data, SeasonTasks.REGION, tasks, SeasonTasks.season_name(day))
	assert_true(not home.contains("task here"), home)


func test_next_steps_show_the_task_once() -> void:
	var c := _start()
	var gs := _gs()
	var day := _summer()
	var tasks: Array = SeasonTasks.list(c, gs.data, day)
	var lines := Guidance.visible_next_steps(c, gs.data, null, 1.0, gs.npcs, gs.world_flags, FOREST, day, {}, tasks, 4)
	var n := 0
	for l: String in lines:
		if l.contains("Lotus Bass"):
			n += 1
	assert_true(n <= 1, "Lotus Bass shown %d times: %s" % [n, str(lines)])


func test_guide_338_away_short_form_keeps_task_and_count() -> void:
	var line := "Season task for Qingshi: Land a Peach-Blossom Carp for the spring feast at the Village Pond Jetty (0/1), 12 days left"
	var s := Guidance.short_hint(line, _gs().data)
	assert_true(s.length() <= Guidance.SHORT_HINT_CHARS, s)
	assert_true(s.ends_with(" 0/1"), s)
	assert_true(s.length() > "Season (Qingshi):  0/1".length() + 3, s)


func test_guide_338_status_line_names_place_and_card_has_one_season_line() -> void:
	var c := _start()
	var gs := _gs()
	var day := _summer()
	var tasks: Array = SeasonTasks.list(c, gs.data, day)
	var lines := Guidance.visible_next_steps(c, gs.data, null, 1.0, gs.npcs, gs.world_flags, FOREST, day, {}, tasks, 4)
	var n := 0
	for l: String in lines:
		if l.begins_with("Season") or l.contains(" task here") or l.contains(" tasks "):
			n += 1
	assert_true(n <= 1, "season lines: %s" % str(lines))
	var fake: Array = [{"text": "Land a Peach-Blossom Carp.", "done": false, "region": "x", "where": "at the Village Pond Jetty"}, {"text": "B", "done": true}, {"text": "C", "done": true}]
	var st := Guidance.season_status_line(gs.data, SeasonTasks.REGION, fake, "spring")
	assert_true(st.contains("Village Pond Jetty"), st)
