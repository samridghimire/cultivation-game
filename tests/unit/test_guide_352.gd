extends TestCase
## GUIDE-352: a season task whose place is in another region names the region and the road days on every Qingshi card form.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _start() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Roads", gs.data, seeded_rng(352))
	gs.start_session(c)
	c.home_region = "qingshi_village"
	return c


func test_road_days() -> void:
	var data: GameData = _gs().data
	assert_eq(SeasonTasks.road_days(data, "qingshi_village"), 0)
	assert_eq(SeasonTasks.road_days(data, "misty_forest"), 3)
	assert_eq(SeasonTasks.road_days(data, ""), -1)


func test_far_task_lines_name_region_and_days() -> void:
	var gs := _gs()
	var c := _start()
	var far_seen := 0
	for day in range(0, 360, 15):
		var tasks := SeasonTasks.list(c, gs.data, day)
		var name := SeasonTasks.season_name(day)
		for t: Dictionary in tasks:
			var rid := String(t["region"])
			if rid == "" or rid == SeasonTasks.REGION:
				continue
			far_seen += 1
			var rname := String(gs.data.regions[rid]["name"])
			var days := int(t["days"])
			assert_true(days > 0)
			var lines := PackedStringArray()
			lines.append(Guidance.season_status_line(gs.data, SeasonTasks.REGION, [t], name))
			lines.append(Guidance.season_status_line(gs.data, SeasonTasks.REGION, [t, {"text": "x", "where": "", "region": "", "done": false}], name))
			for l in lines:
				if l == "" or not l.contains("Land") and not l.contains("Gather"):
					continue
				assert_true(l.contains(rname), "region missing: " + l)
				assert_true(l.contains("%dd)" % days), "days missing: " + l)
	assert_true(far_seen > 0)


func test_autumn_card_line() -> void:
	var gs := _gs()
	var c := _start()
	var day := 0
	for d in range(0, 400):
		if SeasonTasks.season_name(d) == "autumn":
			day = d
			break
	var hint := Guidance.season_task_hint(c, gs.data, SeasonTasks.REGION, day)
	assert_eq(hint, "Season task: Land a Maple Roach at Misty Pond Jetty in Misty Forest (3d)")
	assert_eq(Guidance.short_hint(hint, gs.data), "Land a Maple Roach: Misty Forest (3d)")


func test_same_region_task_keeps_its_place() -> void:
	var gs := _gs()
	var c := _start()
	var day := 0
	for d in range(0, 400):
		if SeasonTasks.season_name(d) == "winter":
			day = d
			break
	var hint := Guidance.season_task_hint(c, gs.data, SeasonTasks.REGION, day)
	assert_true(hint.contains("at Village Pond Jetty"))
	assert_false(hint.contains("d)"))
