extends TestCase
## WU-644: the Qingshi arrival banner lists up to three lines of what waits after 30+ days away.

const HUD := preload("res://src/ui/hud.gd")


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _start() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Homebody", gs.data, seeded_rng(5))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	return c


func test_nothing_after_a_short_trip_or_when_nothing_waits() -> void:
	var gs := _gs()
	var c := _start()
	c.friend_news["xiao_ling"] = {"kind": "qi_start", "realm": "Qi Refining", "day": 0, "told": false}
	assert_true(Guidance.home_waiting_lines(c, gs.data, gs.npcs, 5, 10).is_empty(), "short trip")
	c.friend_news.clear()
	c.field_plots.clear()
	var lines := Guidance.home_waiting_lines(c, gs.data, gs.npcs, 5, 40)
	for l in lines:
		assert_false(String(l).contains("ripe"), l)
		assert_false(String(l).contains("news"), l)


func test_lines_capped_and_ripe_plot_counted() -> void:
	var gs := _gs()
	var c := _start()
	c.friend_news["xiao_ling"] = {"kind": "qi_start", "realm": "Qi Refining", "day": 5, "told": false}
	c.field_plots["qingshi_village:Field"] = {"crops": [{"item": "x", "days_left": 0}, {"item": "x", "days_left": 0}]}
	var lines := Guidance.home_waiting_lines(c, gs.data, gs.npcs, 6, 45)
	assert_true(lines.size() <= Guidance.HOME_LINES_MAX, "max three")
	var joined := "\n".join(lines)
	assert_true(joined.contains("2 crops ripe"), joined)


func test_hud_text_only_for_qingshi() -> void:
	var flags := {"home_lines": ["A", "B", "C", "D"]}
	assert_eq(HUD.home_lines_text(flags, "azure_peak"), "")
	assert_eq(HUD.home_lines_text(flags, SeasonTasks.REGION), "A\nB\nC")
	assert_eq(HUD.home_lines_text({}, SeasonTasks.REGION), "")


func test_note_home_lines_uses_the_left_day_flag() -> void:
	var gs := _gs()
	var c := _start()
	c.field_plots["qingshi_village:Field"] = {"crops": [{"item": "x", "days_left": 0}]}
	gs.current_region = SeasonTasks.REGION
	gs.world_flags["home_left_day"] = GameClock.total_days - 3
	gs._note_home_lines()
	var short: Array = gs.world_flags.get("home_lines", [])  # WU-678: only the season task, never the ripe crop
	assert_true(short.size() <= 1 and not "\n".join(PackedStringArray(short)).contains("ripe"), "3 days is a short trip")
	gs.world_flags["home_left_day"] = GameClock.total_days - 50
	gs._note_home_lines()
	assert_true(gs.world_flags.has("home_lines"))
	assert_false(gs.world_flags.has("home_left_day"), "cleared once home")


func test_leaving_home_by_any_road_is_noted() -> void:
	var gs := _gs()
	var c := _start()
	c.field_plots["qingshi_village:Field"] = {"crops": [{"item": "x", "days_left": 0}]}
	gs.current_region = SeasonTasks.REGION
	gs.world_flags.erase("home_left_day")
	gs._set_region("azure_peak")  # an anchor or respawn moves the player without travel()
	assert_true(gs.world_flags.has("home_left_day"), "left Qingshi")
	gs.world_flags["home_left_day"] = GameClock.total_days - 30
	gs._set_region(SeasonTasks.REGION)
	assert_true(gs.world_flags.has("home_left_day"), "arriving does not clear it by itself")
	gs._note_home_lines()
	assert_true(gs.world_flags.has("home_lines"), "30 days away, then home")


func test_waiting_season_line_names_days_left() -> void:
	var gs := _gs()
	var c := _start()
	var today := 10
	var lines := Guidance.home_waiting(c, gs.data, gs.npcs, today)
	var left := Calendar.days_left_in_season(today)
	var found := false
	for l in lines:
		if String(l).begins_with("Season tasks"):
			found = true
			assert_true(String(l).ends_with("(%d %s left)" % [left, "day" if left == 1 else "days"]), l)
	assert_true(found, str(lines))


## C-433: a friend with favor >= 25 welcomes you home first; none below 25; the line is in their voice.
func test_welcome_home_line_comes_from_the_best_friend() -> void:
	var gs := _gs()
	_start()
	gs.current_region = SeasonTasks.REGION
	gs.npc_favor.clear()
	gs.world_flags["home_left_day"] = GameClock.total_days - 40
	gs._note_home_lines()
	assert_eq(Folk.welcome_home_line(gs.data, gs.npc_favor, "P", 5, 40), "", "nobody fond enough")
	gs.npc_favor["hunter_ma"] = 30
	gs.npc_favor["xiao_ling"] = 60
	gs.world_flags["home_left_day"] = GameClock.total_days - 40
	gs._note_home_lines()
	var first := String(gs.world_flags["home_lines"][0])
	var second := String(gs.world_flags["home_lines"][1])  # WU-678: the season task, when open, leads
	var ok := false
	for l: String in gs.data.npcs["xiao_ling"]["welcome_home_lines"]:
		var want := l.replace("{player}", gs.player.name).replace("{days}", "40")
		ok = ok or first == want or second == want
	assert_true(ok, first + " / " + second)
	assert_true(gs.world_flags["home_lines"].size() <= Guidance.HOME_LINES_MAX)


func test_welcome_home_lines_validation() -> void:
	var d := data()
	var mo: Array = d.npcs["elder_mo"]["welcome_home_lines"]
	var ma: Array = d.npcs["hunter_ma"]["welcome_home_lines"]
	d.npcs["elder_mo"]["welcome_home_lines"] = ["a", "b", "c"]
	d.npcs["hunter_ma"]["welcome_home_lines"] = ["x".repeat(121)]
	d.load_errors.clear()
	d._validate()
	var text := "\n".join(d.load_errors)
	d.npcs["elder_mo"]["welcome_home_lines"] = mo
	d.npcs["hunter_ma"]["welcome_home_lines"] = ma
	d.load_errors.clear()
	assert_true(text.contains("'elder_mo' welcome_home_lines needs 1-2"), text)
	assert_true(text.contains("'hunter_ma' welcome_home_lines entries"), text)


## C-433 review: a friend who no longer lives in Qingshi (moved to your sect) or has died does not welcome you home.
func test_welcome_home_skips_friends_who_moved_or_died() -> void:
	var gs := _gs()
	_start()
	gs.npc_favor.clear()
	gs.npc_favor["hunter_ma"] = 30
	gs.npc_favor["xiao_ling"] = 60
	var ling: CharacterData = gs.npcs["xiao_ling"]
	ling.home_region = "azure_peak"
	var line := Folk.welcome_home_line(gs.data, gs.npc_favor, "P", 5, 40, gs.npcs)
	assert_true(line != "" and line in Array(gs.data.npcs["hunter_ma"]["welcome_home_lines"]).map(func(l: String) -> String: return l.replace("{player}", "P").replace("{days}", "40")), line)
	gs.npcs["hunter_ma"].alive = false
	ling.home_region = ""
	var back := Folk.welcome_home_line(gs.data, gs.npc_favor, "P", 5, 40, gs.npcs)
	assert_true(back in Array(gs.data.npcs["xiao_ling"]["welcome_home_lines"]).map(func(l: String) -> String: return l.replace("{player}", "P").replace("{days}", "40")), back)
	gs.npcs["hunter_ma"].alive = true


func test_season_task_leads_the_arrival_lines_only_when_open() -> void:
	var gs := _gs()
	var c := _start()
	var day := 10  # spring
	var lines := Guidance.home_arrival_lines(c, gs.data, day, PackedStringArray(["B", "C", "D"]))
	var hint := Guidance.season_task_hint(c, gs.data, SeasonTasks.REGION, day)
	if hint == "":
		assert_eq(lines.size(), 3, "no task open: lines unchanged")
		return
	assert_eq(lines[0], Guidance.tag_season_line(hint, c, gs.data, day))
	assert_eq(lines.size(), Guidance.HOME_LINES_MAX, "capped")
	assert_false(lines.has("D"), "the last line made room")
	c.season_tasks = {"season_key": SeasonTasks.season_key(day), "done": true, "progress": {}}
	assert_eq(Guidance.home_arrival_lines(c, gs.data, day, PackedStringArray(["B"])).size() >= 1, true)


func test_note_home_lines_short_trip_still_leads_with_task() -> void:
	var gs := _gs()
	var c := _start()
	gs.current_region = SeasonTasks.REGION
	gs.world_flags["home_left_day"] = GameClock.total_days - 3
	gs._note_home_lines()
	var hint := Guidance.season_task_hint(c, gs.data, SeasonTasks.REGION, GameClock.total_days)
	if hint == "":
		assert_false(gs.world_flags.has("home_lines"))
	else:
		assert_eq(String(gs.world_flags["home_lines"][0]), Guidance.tag_season_line(hint, c, gs.data, GameClock.total_days))


## WU-681: the tagged task line carries the count; the "Season tasks n/m done" line is not repeated.
func test_arrival_lines_name_the_season_task_once() -> void:
	var gs := _gs()
	var c := _start()
	var day := 10
	var hint := Guidance.season_task_hint(c, gs.data, SeasonTasks.REGION, day)
	assert_true(hint != "", "setup: a season task is open on day 10")  # [REVIEW] was `if hint == "": return`
	var waiting := Guidance.home_waiting(c, gs.data, gs.npcs, day)
	var lines := Guidance.home_arrival_lines(c, gs.data, day, waiting)
	var n := 0
	for l in lines:
		if String(l).begins_with("Season task"):
			n += 1
		assert_false(String(l).begins_with("Season tasks"), str(lines))
	assert_eq(n, 1, str(lines))
	assert_true(lines[0].begins_with("Season task ("), lines[0])
	assert_true(lines[0].contains(" this spring): "), lines[0])


func test_tag_season_line_leaves_other_lines_alone() -> void:
	var gs := _gs()
	var c := _start()
	assert_eq(Guidance.tag_season_line("Coming up: x", c, gs.data, 10), "Coming up: x")
	assert_eq(Guidance.tag_season_line("", c, gs.data, 10), "")


func test_no_season_task_line_prints_a_stray_period() -> void:
	var gs := _gs()
	var c := _start()
	for day in [10, 100, 190, 280]:
		var line := Guidance.season_task_hint(c, gs.data, SeasonTasks.REGION, day)
		assert_false(line.contains(". at ") or line.contains(". in "), line)
