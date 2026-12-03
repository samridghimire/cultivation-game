extends TestCase
## SEASON-028: away from Qingshi, an open season task that only Qingshi serves (the winter ice perch, a festival contest) is named with the road days.

const WINTER_DAY := 272  # year 1, month 10 day 3: the Lantern Festival is on (days 1-7+)


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _start() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Winterer", gs.data, seeded_rng(28))
	gs.start_session(c)
	c.home_region = "qingshi_village"
	gs.current_region = "qingshi_village"
	return c


## A region 1..max_days road days from Qingshi, or "".
func _far_region(c: CharacterData, min_days: int, max_days: int, skip_forest := false) -> String:
	var gs := _gs()
	var ids: Array = gs.data.regions.keys()
	ids.sort()
	for rid: String in ids:
		if skip_forest and rid == "misty_forest":
			continue  # C-451: the forest pond serves the ice perch itself
		var d := Guidance.route_days(c, gs.data, rid, SeasonTasks.REGION)
		if d >= min_days and d <= max_days:
			return rid
	return ""


func _finish_except(c: CharacterData, kinds: Array, day: int) -> void:
	var gs := _gs()
	for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
		if not kinds.has(String(t["kind"])):
			SeasonTasks.note(c, gs.data, String(t["kind"]), String(t["target"]), int(t["count"]), day)


func test_perch_line_from_a_far_region() -> void:
	var c := _start()
	var gs := _gs()
	var far := _far_region(c, 1, 30, true)
	assert_true(far != "", "a far region exists")
	var days := Guidance.route_days(c, gs.data, far, SeasonTasks.REGION)
	var day := 270 + 1  # winter, 59 days left
	var line := Guidance.season_task_away_hint(c, gs.data, far, day)
	assert_true(line.begins_with("Season task for Qingshi: "), line)
	assert_true(line.contains("Ice Perch") and line.contains("%d days' travel" % days), line)
	assert_eq(Guidance.season_task_away_hint(c, gs.data, SeasonTasks.REGION, day), "")


func test_perch_line_absent_when_done_or_trip_does_not_fit() -> void:
	var c := _start()
	var gs := _gs()
	var far := _far_region(c, 1, 30, true)
	var days := Guidance.route_days(c, gs.data, far, SeasonTasks.REGION)
	var day := 270 + 1
	# season_ends with fewer than days + 2 days left: the last days of winter
	var late := 270 + 89 - (days)  # days left = days: does not fit
	_finish_except(c, ["catch"], late)
	assert_eq(Guidance.season_task_away_hint(c, gs.data, far, late), "")
	SeasonTasks.note(c, gs.data, "catch", "ice_perch", 1, day)
	assert_false(Guidance.season_task_away_hint(c, gs.data, far, day).contains("Ice Perch"))


func test_festival_line_when_on_and_reachable() -> void:
	var c := _start()
	var gs := _gs()
	var far := _far_region(c, 1, 3)
	assert_true(far != "", "a near region exists")
	_finish_except(c, ["contest"], WINTER_DAY)
	var line := Guidance.season_task_away_hint(c, gs.data, far, WINTER_DAY)
	assert_true(line.contains("Lantern Festival") and line.contains("month 10"), line)
	SeasonTasks.note(c, gs.data, "contest", "lantern_festival", 1, WINTER_DAY)
	assert_eq(Guidance.season_task_away_hint(c, gs.data, far, WINTER_DAY), "")


func test_festival_line_absent_when_over_before_arrival() -> void:
	var c := _start()
	var gs := _gs()
	var far := _far_region(c, 1, 8)
	var days := Guidance.route_days(c, gs.data, far, SeasonTasks.REGION)
	var day := 270 + 9  # month 10 day 10: the festival (<= 10 days) is over or ends before arrival
	_finish_except(c, ["contest"], day)
	assert_eq(Guidance.season_task_away_hint(c, gs.data, far, day), "", "days=%d" % days)


func test_one_reason_to_go_home_on_the_card() -> void:
	var c := _start()
	var gs := _gs()
	var far := _far_region(c, 1, 8)
	var lines := Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, far, 271, gs.npc_favor)
	var n := 0
	for l in lines:
		if l.contains("Qingshi") and (l.begins_with("Season task for Qingshi") or l.begins_with("Home to Qingshi")):
			n += 1
	assert_true(n <= 1, str(lines))
