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


## [REVIEW] GUIDE-338: the HUD and visible_next_steps share one rule, so the real card has one season line too.
func test_one_season_line_rule() -> void:
	var away := "Season (Qingshi): Land a Peach-Blossom 0/1"
	var soft := Guidance.one_season_line("Spring tasks 1/3: Land a Peach-Blossom Carp at Village Pond Jetty", PackedStringArray([away, "Gather herbs"]))
	assert_eq(String(soft["season"]), "", "the soft status line yields to a visible season hint")
	assert_eq((soft["hints"] as PackedStringArray).size(), 2)
	var here := Guidance.one_season_line("Summer task here: Land a Lotus Bass at Misty Pond Jetty", PackedStringArray([away, "Season task: x (0/1)", "Gather herbs"]))
	assert_eq(String(here["season"]), "Summer task here: Land a Lotus Bass at Misty Pond Jetty")
	assert_eq(here["hints"] as PackedStringArray, PackedStringArray(["Gather herbs"]), "the task-here line drops the season hints")
	var plain := Guidance.one_season_line("Spring tasks 1/3: Land a carp", PackedStringArray(["Gather herbs"]))
	assert_eq(String(plain["season"]), "Spring tasks 1/3: Land a carp", "kept when no season hint shows")


## [REVIEW] GUIDE-338: the HUD's real card (not only the sim mirror) shows at most one season line in Misty Forest.
func test_hud_card_has_one_season_line() -> void:
	var c := _start()
	var gs := _gs()
	var clock := (Engine.get_main_loop() as SceneTree).root.get_node("GameClock")
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	clock.total_days = _summer()
	gs.current_region = FOREST
	(Engine.get_main_loop() as SceneTree).root.add_child(hud)
	await (Engine.get_main_loop() as SceneTree).process_frame
	hud.call("_refresh")
	var n := 0
	var lines: Array = []
	var season_label: Label = hud.get("_season_task")
	if season_label.visible:
		lines.append(season_label.text)
	lines.append_array(Array(hud.get("_hint_lines")))
	for l: String in lines:
		if l.begins_with("Season") or l.contains(" task here") or l.contains(" tasks "):
			n += 1
	hud.free()
	gs.end_session()
	assert_true(c != null and lines.size() > 0, str(lines))
	assert_true(n <= 1, "season lines on the real card: %s" % str(lines))


func test_away_hint_keeps_long_item_name_whole() -> void:  # GFX-302
	var line := "Season task for Qingshi: Gather 2 Qi Condensing Grass for the elder's tonic. at the Qi Pond (0/2), more"
	var s := Guidance.short_hint(line, null)
	assert_eq(s, "Season: Gather 2 Qi Condensing Grass 0/2")


## C-451: the winter Ice Perch also bites at the forest pond, and the winter boar is a common roamer there.
func test_winter_perch_bites_at_forest_jetty() -> void:
	var c := _start()
	var data: GameData = _gs().data
	var line := Guidance.season_task_away_hint(c, data, FOREST, 275)
	assert_true(line.contains("Ice Perch") and line.contains("Misty Pond Jetty"), line)


func test_winter_boar_weight_in_forest() -> void:
	var data: GameData = _gs().data
	var total := 0.0
	var boar := 0.0
	for e: Dictionary in data.regions[FOREST]["roamers"]["enemies"]:
		if e.has("min_realm") or (e.has("seasons") and not (e["seasons"] as Array).has("winter")):
			continue
		total += float(e["weight"])
		if String(e["enemy"]) == "wild_boar":
			boar += float(e["weight"])
	assert_eq(boar, 8.0)
	assert_true(boar / total > 0.5, "boar is over half of the winter pool")


## SIM-118: a place with its own preposition ("by the village paths") never reads "at by the village paths".
func test_status_line_keeps_a_places_own_preposition() -> void:
	var data: GameData = _gs().data
	var tasks: Array = [
		{"text": "Gather 3 Peach Blossom Petals.", "where": "by the village paths", "region": "", "days": 0, "done": false, "n": 0, "count": 3},
		{"text": "Land a fish.", "where": "at the Village Pond Jetty", "region": "", "days": 0, "done": false, "n": 0, "count": 1}]
	var line := Guidance.season_status_line(data, SeasonTasks.REGION, tasks, "spring")
	assert_eq(line, "Spring tasks 0/2: Gather 3 Peach Blossom Petals by the village paths")
	tasks[0]["where"] = "at the Village Workshop"
	assert_eq(Guidance.season_status_line(data, SeasonTasks.REGION, tasks, "spring"), "Spring tasks 0/2: Gather 3 Peach Blossom Petals at Village Workshop")
