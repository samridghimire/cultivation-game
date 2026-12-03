extends TestCase
## GUIDE-296: an open catch/gather season task a Qingshi place serves shows in the first four Next steps until done.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _start() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Seasonal", gs.data, seeded_rng(96))
	gs.start_session(c)
	c.home_region = "qingshi_village"
	gs.current_region = "qingshi_village"
	return c


func _hints(c: CharacterData, region: String, day: int) -> PackedStringArray:
	var gs := _gs()
	return Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, region, day, gs.npc_favor)


func _index(lines: PackedStringArray) -> int:
	for i in lines.size():
		if lines[i].begins_with("Season task: "):
			return i
	return -1


func test_open_task_in_first_three_then_gone_when_done() -> void:
	var c := _start()
	var gs := _gs()
	var lines := _hints(c, "qingshi_village", 3)
	var i := _index(lines)
	assert_true(i >= 0 and i < 4, "season line among the first 4: %s" % str(lines))
	assert_eq(_index(_hints(c, "withered_bone_marsh", 3)), -1)
	var tasks := SeasonTasks.tasks_for(gs.data, 3)
	for t: Dictionary in tasks:
		SeasonTasks.note(c, gs.data, String(t["kind"]), String(t["target"]), int(t["count"]), 3)
	assert_eq(_index(_hints(c, "qingshi_village", 3)), -1)


func test_hint_empty_without_day_or_in_other_region() -> void:
	var c := _start()
	assert_eq(Guidance.season_task_hint(c, _gs().data, "qingshi_village", -1), "")
	assert_eq(Guidance.season_task_hint(c, _gs().data, "withered_bone_marsh", 3), "")


func _finish_gathers(c: CharacterData, day: int) -> void:
	for t: Dictionary in SeasonTasks.tasks_for(_gs().data, day):
		if String(t["kind"]) != "hunt":
			SeasonTasks.note(c, _gs().data, String(t["kind"]), String(t["target"]), int(t["count"]), day)


## GUIDE-300: with only the hunt left the line names the foe's odds, or says it is too strong.
func test_hunt_line_shows_odds_or_too_strong() -> void:
	var c := _start()
	var gs := _gs()
	_finish_gathers(c, 3)
	var line := Guidance.season_task_hint(c, gs.data, "qingshi_village", 3)
	assert_true(line.begins_with("Season task: "), line)
	assert_true(line.contains(" in 100)") and not line.contains("(0/1)"), line)
	var t: Dictionary = {}
	for x: Dictionary in SeasonTasks.tasks_for(gs.data, 3):
		if String(x["kind"]) == "hunt":
			t = x
	var enemy: Dictionary = gs.data.enemies[String(t["target"])]
	var chance := Combat.win_chance(c, gs.data, enemy)
	if chance >= 0.4:
		assert_true(line.contains(Combat.odds_word(chance)), line)
	c.realm_index = 0
	c.stage = 0
	var strong: Dictionary = gs.data.enemies["fog_antler_stag"]
	var old: Dictionary = gs.data.enemies[String(t["target"])]
	gs.data.enemies[String(t["target"])] = strong
	var hard := Guidance.season_task_hint(c, gs.data, "qingshi_village", 3)
	gs.data.enemies[String(t["target"])] = old
	if Combat.win_chance(c, gs.data, strong) < 0.4:
		assert_true(hard.contains("too strong for now: "), hard)


func test_days_left_suffix_near_season_end() -> void:
	var c := _start()
	var gs := _gs()
	_finish_gathers(c, 3)
	assert_false(Guidance.season_task_hint(c, gs.data, "qingshi_village", 3).contains("left in"))
	var late := 80
	var left := Calendar.days_left_in_season(late)
	assert_true(left <= 21)
	_finish_gathers(c, late)
	var line := Guidance.season_task_hint(c, gs.data, "qingshi_village", late)
	var tail := "%d days left in %s" % [left, Calendar.season_of(late).to_lower()]  # GUIDE-334: the payout may follow it
	assert_true(line.ends_with(tail) or line.contains(tail + " (set pays ") or line == "", line)


func _day_of(season: String) -> int:
	for d in range(0, 400):
		if Calendar.season_of(d) == season and Calendar.year_of(d) == Calendar.year_of(3):
			return d + 10
	return -1


## SIM-047: with catch/gather/hunt done, an open contest or sell_wanted task is named with where it is served.
func test_contest_and_sell_wanted_tasks_are_named() -> void:
	var gs := _gs()
	for season: String in ["Summer", "Autumn", "Winter"]:
		var c := _start()
		var day := _day_of(season)
		var other := ""
		for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
			if ["contest", "sell_wanted"].has(String(t["kind"])):
				other = String(t["kind"])
			else:
				SeasonTasks.note(c, gs.data, String(t["kind"]), String(t["target"]), int(t["count"]), day)
		if other == "":
			continue
		var line := Guidance.season_task_hint(c, gs.data, "qingshi_village", day)
		var where := ""
		for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
			if String(t["kind"]) == other:
				where = SeasonTasks.where(t, c, gs.data, day)
		if where == "":
			assert_eq(line, "", "%s: no place serves it, no line" % season)
		else:
			assert_true(line.begins_with("Season task: ") and line.contains(where) and line.contains("(0/"), line)


## GUIDE-308: away from Qingshi, an open catch/gather task a place here serves gets "Season task for Qingshi: ...".
func _away_region(gs: Node, day: int) -> Array:
	var season := Calendar.season_of(day).to_lower()
	for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
		if not ["catch", "gather"].has(String(t["kind"])):
			continue
		var key := "catch_table" if String(t["kind"]) == "catch" else "gather_table"
		for rid: String in gs.data.regions:
			if rid == "qingshi_village":
				continue
			for pl: Dictionary in gs.data.regions[rid].get("places", []):
				for e: Dictionary in pl.get(key, []):
					if String(e.get("item", "")) == String(t["target"]) and Exploration.in_season(e, season):
						return [rid, pl["display_name"], t]
	return []


func test_away_line_names_place_and_unchanged_home() -> void:
	var c := _start()
	var gs := _gs()
	var found: Array = []
	var day := 3
	for d in [3, 100, 190, 280]:
		found = _away_region(gs, d)
		if not found.is_empty():
			day = d
			break
	if found.is_empty():
		return
	var line := Guidance.season_task_away_hint(c, gs.data, String(found[0]), day)
	assert_true(line.begins_with("Season task for Qingshi: "), line)
	assert_true(line.contains(String(found[1])), line)
	assert_eq(Guidance.season_task_away_hint(c, gs.data, "qingshi_village", day), "")
	assert_eq(Guidance.season_task_away_hint(c, gs.data, "no_such_region", day), "")
	var short := Guidance.short_hint(line, gs.data)
	assert_true(short.begins_with("Season (Qingshi)"), short)
	var t: Dictionary = found[2]
	SeasonTasks.note(c, gs.data, String(t["kind"]), String(t["target"]), int(t["count"]), day)
	assert_false(Guidance.season_task_away_hint(c, gs.data, String(found[0]), day).contains(String(t["text"]).trim_suffix(".")))
	var lines := _hints(c, String(found[0]), day)
	var n := 0
	for l in lines:
		if l.begins_with("Season task for Qingshi: ") or (l.begins_with("Home to Qingshi") and l.contains("task")):
			n += 1
	assert_true(n <= 1, str(lines))


## GUIDE-313: until a season task is done this year the line leads (2nd); once one is done it is 4th again.
func test_first_season_task_ranks_second_then_fourth() -> void:
	var c := _start()
	var gs := _gs()
	assert_true(Guidance.no_season_task_this_year(c, gs.data, 3))
	assert_true(_index(_hints(c, "qingshi_village", 3)) <= 1, "first season line leads")
	var done := false
	for t: Dictionary in SeasonTasks.tasks_for(gs.data, 3):
		if ["catch", "gather"].has(String(t["kind"])) and not done:
			SeasonTasks.note(c, gs.data, String(t["kind"]), String(t["target"]), int(t["count"]), 3)
			done = true
	assert_false(Guidance.no_season_task_this_year(c, gs.data, 3))
	var i := _index(_hints(c, "qingshi_village", 3))
	assert_true(i < 0 or i >= 2, "after a task is done the line is no longer 2nd")


## GUIDE-313: when only a far place serves an open catch/gather task, the line names it (fewest road days first).
func test_far_task_is_named_when_no_local_one() -> void:
	var gs := _gs()
	var tested := false
	for season: String in ["Spring", "Summer", "Autumn", "Winter"]:
		var c := _start()
		var day := _day_of(season)
		var far := {}
		for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
			var w := SeasonTasks.where(t, c, gs.data, day)
			if ["catch", "gather"].has(String(t["kind"])) and w.contains(" in ") and far.is_empty():
				far = t
			else:
				SeasonTasks.note(c, gs.data, String(t["kind"]), String(t["target"]), int(t["count"]), day)
		if far.is_empty():
			continue
		tested = true
		var line := Guidance.season_task_hint(c, gs.data, "qingshi_village", day)
		assert_true(line.contains(SeasonTasks.where(far, c, gs.data, day)) and not line.contains("(0/1)"), line)
	assert_true(tested, "some season has a catch/gather task served only outside Qingshi")


## GUIDE-331: the set's payout shows on the season line only near its end.
func test_reward_suffix_shown_late_or_at_one_left_and_hidden_early_and_done() -> void:
	var c := _start()
	var d: GameData = _gs().data
	var early := 3  # spring day 3: ~86 days left in the season
	assert_eq(Guidance.season_reward_suffix(c, d, early), "", "3 tasks left, early: hidden")
	var late := 80  # <= 20 days left in the season
	var s := Guidance.season_reward_suffix(c, d, late)
	assert_true(s.begins_with(" (set pays "), "late: shown: '%s'" % s)
	assert_true(s.length() <= 30, "<= 30 chars: '%s'" % s)
	var tasks := SeasonTasks.tasks_for(d, early)
	for i in 2:
		var t: Dictionary = tasks[i]
		SeasonTasks.note(c, d, String(t["kind"]), String(t["target"]), int(t["count"]), early)
	assert_true(Guidance.season_reward_suffix(c, d, early).begins_with(" (set pays "), "1 left: shown")
	var t3: Dictionary = tasks[2]
	SeasonTasks.note(c, d, String(t3["kind"]), String(t3["target"]), int(t3["count"]), early)
	assert_eq(Guidance.season_reward_suffix(c, d, early), "", "set done: hidden")


## GUIDE-342: a long task text is cut at a word boundary with "…" (cut_at_word) so payout and count still fit.
func test_fit_item_word_boundary() -> void:
	var t := "Land an Ice Perch for the harvest table at the Misty Pond Jetty"
	var cut := Guidance._fit_item(t, 20)
	assert_true(cut.ends_with("…") and not cut.contains("..."), cut)
	assert_true(cut.length() <= t.length() - 20, cut)
	assert_eq(Guidance._fit_item(t, 0), t)
	assert_eq(Guidance._fit_item("Short text", 30), "Short text", "too short to cut stays whole")


func test_task_count_and_compact_where() -> void:
	assert_eq(Guidance._task_count(0, 1), "")
	assert_eq(Guidance._task_count(1, 3), " (1/3)")
	assert_eq(Guidance._compact_where("at Misty Pond Jetty in Misty Forest", 5), "at Misty Pond Jetty (Misty Forest)")
	assert_eq(Guidance._compact_where("at Misty Pond Jetty in Misty Forest", 0), "at Misty Pond Jetty in Misty Forest")


func test_tag_season_line_one_count() -> void:
	var c := _start()
	var d: GameData = _gs().data
	var one := Guidance.tag_season_line("Season task: Land a Maple Roach at Misty Pond Jetty (Misty Forest)", c, d, 80)
	assert_true(one.begins_with("Season task (0/"), one)
	assert_false(one.contains("(0/1)"), one)
	var many := Guidance.tag_season_line("Season task: Hunt 3 boars at Pine Ridge (1/3)", c, d, 80)
	assert_eq(many, "Season task: Hunt 3 boars at Pine Ridge (1/3)")


func test_long_task_keeps_payout_and_progress() -> void:
	var c := _start()
	var d: GameData = _gs().data
	var late := 80
	var saved: Array[String] = []
	var tasks := SeasonTasks.tasks_for(d, late)
	for t: Dictionary in tasks:
		saved.append(String(t["text"]))
		t["text"] = "Land the rare and shy fish that only the oldest anglers of the whole village ever speak of, and bring it to the harvest table by the pond " + "so that every neighbour can share it."
	var line := Guidance.season_task_hint(c, d, "qingshi_village", late)
	for i in tasks.size():
		(tasks[i] as Dictionary)["text"] = saved[i]
	assert_true(line.contains("(set pays "), line)
	assert_true(line.contains("…") and not line.contains("..."), line)
	assert_true(line.length() <= Guidance.SEASON_LINE_MAX, "%d: %s" % [line.length(), line])


func test_arrival_names_the_season_task_once() -> void:
	var c := _start()
	var d: GameData = _gs().data
	var day := 3
	var waiting := PackedStringArray(["Season tasks 0/3 done (87 days left)"])
	var lines := Guidance.home_arrival_lines(c, d, day, waiting)
	var named := 0
	for l in lines:
		if l.begins_with("Season task"):
			named += 1
	assert_eq(named, 1, str(lines))
