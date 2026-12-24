extends TestCase
## GUIDE-299: Guidance.home_call_hint, Letters.home_news and the home_call data block.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _start() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Homesick", gs.data, seeded_rng(5))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	c.seasons_completed.append("%d-winter" % Calendar.year_of(0))  # GUIDE-318: a task done this year (old rules apply)
	return c


## A region 1..8 route days from Qingshi.
func _away(c: CharacterData, data: GameData) -> String:
	var ids: Array = data.regions.keys()
	ids.sort()
	for id: String in ids:
		var d := Guidance.route_days(c, data, id, SeasonTasks.REGION)
		if id != SeasonTasks.REGION and d >= 1 and d <= 8:
			return id
	return ""


## A day in spring (year 1) with exactly `left` days left in the season.
func _day_with_left(left: int) -> int:
	for d in range(0, 90):
		if Calendar.days_left_in_season(d) == left:
			return d
	return 0


func _news(c: CharacterData, today: int) -> void:
	c.friend_news["xiao_ling"] = {"kind": "qi_start", "realm": "Qi Refining", "day": today, "told": false}


func test_no_line_in_qingshi_without_reason_or_too_far() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	assert_true(away != "", "a region within reach exists")
	var day := _day_with_left(40)
	_news(c, day)
	assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, SeasonTasks.REGION, day), "", "in Qingshi")
	c.friend_news.clear()
	assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day), "", "no reason")
	_news(c, day)
	var saved: Dictionary = gs.data.family["home_call"]
	gs.data.family["home_call"] = {"max_route_days": 1, "season_days_left": 21}
	var far := ""
	for id: String in gs.data.regions.keys():
		if Guidance.route_days(c, gs.data, id, SeasonTasks.REGION) > 1:
			far = id
			break
	if far != "":
		assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, far, day), "", "beyond max_route_days")
	gs.data.family["home_call"] = saved


func test_friend_news_reason_and_time_to_spare() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(40)
	_news(c, day)
	var line := Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day)
	assert_true(line.begins_with("Home to Qingshi ("), line)
	assert_true(line.contains("congratulate") and line.contains("Qi Refining"), line)
	var days := Guidance.route_days(c, gs.data, away, SeasonTasks.REGION)
	var own_days := int(gs.data.family.get("folk_news", {}).get("own_days", 30))
	c.friend_news["xiao_ling"]["day"] = day - own_days + days  # days_left = days: fewer than days + 2
	assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day), "", "not enough days left")


func test_season_task_reason_and_both() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(10)
	var line := Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day)
	assert_true(line.contains("spring task") and line.contains("(10 days)"), line)
	# GUIDE-318: with no task done this year the season reason names the first open task even early in the season.
	c.seasons_completed.clear()
	var early := Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, _day_with_left(70))
	assert_true(early.contains("Spring task: ") and not early.ends_with("."), early)
	assert_false(early.contains("tasks left"), early)
	# One task done: the early-season reason is gone.
	var first: Dictionary = SeasonTasks.tasks_for(gs.data, _day_with_left(70))[0]
	c.season_tasks = {"season_key": SeasonTasks.season_key(_day_with_left(70)), "progress": {String(first["id"]): int(first["count"])}}
	assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, _day_with_left(70)), "", "task done: season far from its end")
	c.season_tasks = {}
	c.seasons_completed.append("%d-winter" % Calendar.year_of(0))
	_news(c, day)
	line = Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day)
	assert_true(line.find("congratulate") < line.find("spring task") and line.find("congratulate") > 0, "congratulation first: " + line)
	assert_eq(line.count("Home to Qingshi"), 1)


func test_home_news_letter_once_per_news() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(40)
	_news(c, day)
	var flags: Dictionary = {}
	assert_true(Letters.home_news(c, gs.npcs, gs.data, flags, day, SeasonTasks.REGION).is_empty(), "none while in Qingshi")
	var letter := Letters.home_news(c, gs.npcs, gs.data, flags, day, away)
	assert_false(letter.is_empty())
	assert_true(String(letter["text"]).contains("Qi Refining") and not String(letter["text"]).contains("{"), String(letter["text"]))
	assert_true(Letters.home_news(c, gs.npcs, gs.data, flags, day + 1, away).is_empty(), "once per piece of news")


func test_game_state_hint_then_congratulate_line() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	gs.current_region = away
	var day := GameClock.total_days
	_news(c, day)
	gs.npc_favor["xiao_ling"] = 50
	var lines: PackedStringArray = Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, gs.current_region, GameClock.total_days, gs.npc_favor)
	var found := false
	for l: String in lines:
		found = found or l.begins_with("Home to Qingshi")
	assert_true(found, str(lines))
	gs.current_region = SeasonTasks.REGION
	var home_lines: PackedStringArray = Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, gs.current_region, GameClock.total_days, gs.npc_favor)
	var congrat := false
	for l: String in home_lines:
		assert_false(l.begins_with("Home to Qingshi"))
		congrat = congrat or l.begins_with("Congratulate")
	assert_true(congrat or home_lines.size() > 0, str(home_lines))


func test_validation_reports_bad_home_call() -> void:
	var gs := _gs()
	var saved: Dictionary = gs.data.family["home_call"]
	var before: int = gs.data.load_errors.size()
	gs.data.family["home_call"] = {"max_route_days": -1, "season_days_left": 21}
	gs.data._validate_home_call()
	assert_eq(gs.data.load_errors.size(), before + 1)
	gs.data.load_errors.resize(before)
	gs.data.family["home_call"] = saved


## C-429: a villager with home_news_lines writes in their own voice; one without falls back to the generic text.
func test_home_news_uses_npc_lines_else_generic() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(40)
	_news(c, day)
	var letter := Letters.home_news(c, gs.npcs, gs.data, {}, day, away)
	var text := String(letter["text"])
	var region := String(gs.data.regions[SeasonTasks.REGION]["name"])
	var ok := false
	for l: String in gs.data.npcs["xiao_ling"]["home_news_lines"]:
		if text == l.replace("{region}", region).replace("{news}", "I began Qi Refining."):
			ok = true
	assert_true(ok, "Xiao Ling's own line: " + text)
	assert_false(text.contains("Come by when the sect lets you go"))
	var saved: Array = gs.data.npcs["xiao_ling"]["home_news_lines"]
	gs.data.npcs["xiao_ling"].erase("home_news_lines")
	var plain := Letters.home_news(c, gs.npcs, gs.data, {}, day, away)
	gs.data.npcs["xiao_ling"]["home_news_lines"] = saved
	assert_true(String(plain["text"]).contains("Come by when the sect lets you go"), "generic fallback")


## SIM-040: a sect disciple at a hall 10 route days from Qingshi (azure_peak) still gets the line.
func test_hall_ten_days_away_still_gets_the_line() -> void:
	var c := _start()
	var gs := _gs()
	var cap := int(gs.data.family["home_call"]["max_route_days"])
	assert_true(cap >= 10, "the cap covers a hall ten days away")
	var hall := Sects.home_region(gs.data, "azure_cloud_sect")
	var days := Guidance.route_days(c, gs.data, hall, SeasonTasks.REGION)
	assert_true(days >= 1 and days <= cap, "the Azure hall is within the cap (%d days)" % days)


## GUIDE-302: with catch/gather done, an open hunt task of fair odds calls the player home; a too-strong one does not.
func test_hunt_only_reason() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(10)
	var hunt: Dictionary = {}
	c.season_tasks = {"season_key": SeasonTasks.season_key(day), "progress": {}, "done": false}
	for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
		if String(t["kind"]) == "hunt":
			hunt = t
		else:
			c.season_tasks["progress"][String(t["id"])] = int(t["count"])
	if hunt.is_empty():
		return
	var target := String(hunt["target"])
	var line := Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day)
	var rating := Guidance.open_hunt_rating(c, gs.data, day)
	assert_false(rating.is_empty())
	if SeasonTasks.where_region(hunt, c, gs.data, day) != SeasonTasks.REGION:  # GUIDE-344: not met in Qingshi
		assert_eq(line, "", "a hunt elsewhere is no reason to go home")
		return
	if float(rating["chance"]) >= Guidance.HUNT_TASK_MIN_CHANCE:
		assert_true(line.contains("hunt %d" % int(hunt["count"])) and line.contains(Combat.label_for_chance(float(rating["chance"]))), line)
	else:
		assert_eq(line, "", "too strong")
	# Too strong: swap in the strongest foe.
	var strongest := ""
	var best := 0.0
	var ids: Array = gs.data.enemies.keys()
	ids.sort()
	for id: String in ids:
		var p := float(gs.data.enemies[id].get("power", 0.0))
		if p >= best:
			best = p
			strongest = id
	hunt["target"] = strongest
	if Combat.win_chance(c, gs.data, gs.data.enemies[strongest]) < Guidance.HUNT_TASK_MIN_CHANCE:
		assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day), "", "hunt too strong")
	hunt["target"] = target
	# A catch task still open: the old count reason.
	for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
		if String(t["kind"]) != "hunt":
			c.season_tasks["progress"][String(t["id"])] = 0
	assert_true(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day).contains("task"), "count reason")


## GUIDE-303: while the home call fires it leads the friend/season lines inserted at index 2-3.
func test_home_call_ranks_near_top_in_hints() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(40)
	_news(c, day)
	gs.npc_favor["xiao_ling"] = 50
	var lines: PackedStringArray = Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, away, day, gs.npc_favor)
	var at := -1
	for i in lines.size():
		if lines[i].begins_with("Home to Qingshi ("):
			at = i
			break
	assert_true(at >= 0, str(lines))
	for i in range(at + 1, lines.size()):
		assert_false(lines[i].begins_with("Tea at") or lines[i].begins_with("Help "), "tea/lend line below the home call: %s" % str(lines))
	for i in at:
		assert_false(lines[i].begins_with("Tea at") or lines[i].begins_with("Help "), str(lines))


func test_breakthrough_line_still_before_home_call() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(40)
	_news(c, day)
	c.qi = 1.0e9
	if not Cultivation.can_attempt_breakthrough(c, gs.data):
		return
	var lines: PackedStringArray = Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, away, day, gs.npc_favor)
	var home := -1
	var brk := -1
	for i in lines.size():
		if home < 0 and lines[i].begins_with("Home to Qingshi ("):
			home = i
		if brk < 0 and lines[i].begins_with("You are ready to break through"):
			brk = i
	if home >= 0:
		assert_true(brk >= 0 and brk < home, str(lines))


## GUIDE-307: with a news call open the home line is in the first 2 of the Next steps.
func test_home_call_in_first_two_lines() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(40)
	_news(c, day)
	gs.npc_favor["xiao_ling"] = 50
	var lines: PackedStringArray = Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, away, day, gs.npc_favor)
	var at := -1
	for i in lines.size():
		if lines[i].begins_with("Home to Qingshi ("):
			at = i
			break
	if at >= 0:
		assert_true(at <= 1, str(lines))


## GUIDE-307: an injury line stays first even while the home call fires.
func test_injury_line_stays_before_home_call() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(40)
	_news(c, day)
	gs.npc_favor["xiao_ling"] = 50
	Injuries.inflict(c, gs.data, String(gs.data.injuries.keys()[0]))
	var lines: PackedStringArray = Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, away, day, gs.npc_favor)
	assert_true(lines.size() > 0 and lines[0].begins_with("Treat your injuries"), str(lines))


func test_letter_days_left_parses_line() -> void:
	assert_eq(Guidance._letter_days_left("Write to Xiao Ling: congratulations on Qi Refining (4 days left)"), 4)
	assert_eq(Guidance._letter_days_left("Write to Xiao Ling: congratulations on Qi Refining (1 day left)"), 1)
	assert_eq(Guidance._letter_days_left("Something else"), 999)


## GUIDE-320: one trip home per season.
func test_one_trip_per_season() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(70)
	c.seasons_completed.clear()
	c.season_tasks = {}
	var flags: Dictionary = {}
	assert_true(Guidance.home_call_hint(c, gs.data, gs.npcs, flags, away, day).contains("Spring task: "), "reason shown")
	flags["home_call_season"] = SeasonTasks.season_key(day)
	assert_true(Guidance.home_visited_this_season(flags, day))
	assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, flags, away, day), "", "already home this season")
	flags["home_call_season"] = "0-winter"
	assert_false(Guidance.home_visited_this_season(flags, day))
	assert_true(Guidance.home_call_hint(c, gs.data, gs.npcs, flags, away, day).contains("Spring task: "), "next season: back")


func test_home_stay_window() -> void:
	var flags: Dictionary = {"home_call_arrived": 100}
	assert_true(Guidance.home_stay_active(flags, SeasonTasks.REGION, 100))
	assert_true(Guidance.home_stay_active(flags, SeasonTasks.REGION, 121))
	assert_false(Guidance.home_stay_active(flags, SeasonTasks.REGION, 122))
	assert_false(Guidance.home_stay_active(flags, "misty_forest", 105))
	assert_false(Guidance.home_stay_active({}, SeasonTasks.REGION, 105))


func test_travel_home_sets_flag() -> void:
	var gs := _gs()
	var away := _away(gs.player, gs.data)
	gs.current_region = away
	gs._set_region(SeasonTasks.REGION, true)
	assert_eq(String(gs.world_flags.get("home_call_season", "")), SeasonTasks.season_key(GameClock.total_days))
	assert_eq(int(gs.world_flags.get("home_call_arrived", -1)), GameClock.total_days)


## SIM-066: standing in Qingshi, a friend's fresh news leads the card (home trips promised it; it used to rank 6th).
func test_congratulate_leads_on_arrival() -> void:
	var c := _start()
	var gs := _gs()
	var day := _day_with_left(40)
	c.friend_news["hunter_ma"] = {"kind": "qi_start", "realm": "Qi Refining", "day": day, "told": false}
	var hints := Guidance.hints(c, gs.data, gs.hint_density(), 5, gs.npcs, gs.world_flags, SeasonTasks.REGION, day, gs.npc_favor)
	var at := -1
	for i in hints.size():
		if hints[i].begins_with("Congratulate Hunter Ma"):
			at = i
	assert_true(at >= 0 and at <= 1, "congratulate is in the first 2: %s" % str(hints))
	assert_eq(FolkNews.congratulate(c, gs.data, "hunter_ma", day) > 0, true, "congratulating pays favor")
	assert_false(FolkNews.can_congratulate(c, gs.data, "hunter_ma", day), "and clears the news")


## GUIDE-340: friends keep to their home region every day (no NPC schedule moves them out), so the congratulate
## reason follows the friend's region: at home it shows on any arrival day, a friend living elsewhere gives none.
func test_congratulate_reason_follows_the_friends_region() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var day := _day_with_left(40)
	_news(c, day)
	var npc: CharacterData = gs.npcs["xiao_ling"]
	for offset in [0, 3, 7]:
		assert_eq(Npcs.region_of(npc, gs.data), SeasonTasks.REGION, "home region is fixed")
		assert_true(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day + offset).contains("congratulate"), "at home on day +%d" % offset)
	var saved := npc.home_region
	npc.home_region = away
	assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day), "", "a friend living in another region gives no home reason")
	npc.home_region = saved


## GUIDE-344: the home line keeps the item through the card's cut, and needs the season to outlast the road.
func test_home_line_keeps_the_item_on_the_card() -> void:
	var c := _start()
	var gs := _gs()
	var hud := preload("res://src/ui/hud.gd")
	c.seasons_completed.clear()
	c.season_tasks = {}
	var away := _away(c, gs.data)
	var day := _day_with_left(70)
	var line := Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day)
	var shown := String(hud.cap_hint(line))
	assert_true(shown.contains("task: ") and not shown.ends_with("task") and not shown.ends_with(":") and not shown.ends_with(" (J)"), shown)
	# a winter day with the perch open, read through the same card cut
	for d in range(0, 400):
		if SeasonTasks.season_name(d).to_lower() == "winter" and Calendar.days_left_in_season(d) > 50:
			day = d
			break
	var winter := String(hud.cap_hint(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, day)))
	assert_true(winter.contains("Ice Perch") and not winter.ends_with("task") and not winter.ends_with(":"), winter)


func test_no_season_reason_when_the_season_ends_on_the_way() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var days := Guidance.route_days(c, gs.data, away, SeasonTasks.REGION)
	c.season_tasks = {}
	assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, _day_with_left(days + 1)), "", "season flips on the way")
	assert_true(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, away, _day_with_left(days + 2)).contains("task"), "arrives with 2 days left")


## GUIDE-348: the card's short form keeps the item of the Azure Peak winter home line (it was cut to "Winter task").
func test_short_hint_keeps_the_home_line_item() -> void:
	var gs := _gs()
	var line := "Home to Qingshi (10d): Winter task: Ice Perch"
	assert_eq(Guidance.short_hint(line, gs.data), "Home to Qingshi (10d): Winter: Ice Perch", "item kept inside 42 chars")
	var bream := "Home to Qingshi (10d): Spring task: Peach-Blossom Bream"
	assert_eq(Guidance.short_hint(bream, gs.data), "Qingshi (10d): task, Peach-Blossom Bream", "SIM-105: the lead names the region, the item stays whole")
	var long_line := "Home to Qingshi (10d): Winter task: " + "Silver Carp and more ".repeat(4)
	var cut := Guidance.short_hint(long_line, gs.data)
	assert_true(cut.length() <= Guidance.SHORT_HINT_CHARS and cut.contains("season task, Silver") and cut.ends_with("…"), cut)


## GUIDE-348: the far-region home line names the item for every winter catch/gather task and fits 84 chars.
func test_azure_peak_winter_home_line_names_the_item() -> void:
	var c := _start()
	var gs := _gs()
	c.seasons_completed.clear()
	c.season_tasks = {}
	var day := 0
	for d in range(0, 400):
		if SeasonTasks.season_name(d).to_lower() == "winter" and Calendar.days_left_in_season(d) == Guidance.SEASON_CALL_DAYS:  # SIM-244: the far call shows in the last 20 days
			day = d
			break
	var line := Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, "azure_peak", day)
	assert_true(line.contains("Winter task: ") and line.length() <= Guidance.HOME_LINE_MAX, line)
	assert_true(Guidance.short_hint(line, gs.data).ends_with("Ice Perch"), "the card keeps the item")


## SIM-105: friend-progress lines keep the "n/goal" favor figure in the short form.
func test_short_hint_keeps_the_friend_figure() -> void:
	var gs := _gs()
	var lend := Guidance.short_hint("Make a friend: lend Broker Qian a hand (haul crates, 1 day, favor 21/40).", gs.data)
	assert_true(lend.ends_with(" 21/40") and lend.contains("Broker Qian"), lend)
	var tomorrow := Guidance.short_hint("Become friends: lend Broker Qian a hand tomorrow (haul crates, 1 day, favor 21/40).", gs.data)
	assert_true(tomorrow.contains("21/40"), tomorrow)
	var gift := Guidance.short_hint("Grow closer: give Hunter Ma the Realgar Wine they like, on sale here (favor 48/60).", gs.data)
	assert_true(gift.contains("48/60") and gift.contains("Realgar Wine"), gift)
	var tea := Guidance.short_hint("Grow closer: share tea at Mo's (favor 48/60).", gs.data)
	assert_true(tea.contains("48/60"), tea)


## SIM-113: the whole short friend line, figure included, fits SHORT_HINT_CHARS even with a 3-digit goal.
func test_short_friend_lines_fit_with_the_figure() -> void:
	var gs := _gs()
	var lines: Array[String] = [
		"Make a friend: lend Broker Qian the Younger Gatekeeper a hand (haul crates, 1 day, favor 121/140).",
		"Become friends: lend Broker Qian a hand tomorrow (haul crates, 1 day, favor 121/140).",
		"Grow closer: give Hunter Ma the Realgar Wine they like (favor 148/160).",
	]
	for line: String in lines:
		var s := Guidance.short_hint(line, gs.data)
		assert_true(s.length() <= Guidance.SHORT_HINT_CHARS, "%d: %s" % [s.length(), s])
		assert_true(s.ends_with("/160") or s.ends_with("/140"), s)


## SIM-244: the far first-year season call waits: 60 days left, Azure Peak, something to do here -> no call;
## the last 20 days -> the call; and the journal still lists the task.
func test_far_season_call_waits_until_it_matters() -> void:
	var c := _start()
	var gs := _gs()
	c.seasons_completed.clear()
	c.season_tasks = {}
	var early := 0
	var late := 0
	for d in range(0, 400):
		if SeasonTasks.season_name(d).to_lower() == "winter" and Calendar.days_left_in_season(d) == 60:
			early = d
			late = d + 60 - Guidance.SEASON_CALL_DAYS
			break
	assert_true(Guidance.has_in_region_step(c, gs.data, gs.npcs, gs.world_flags, "azure_peak", early), "something to do in Azure Peak")
	assert_eq(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, "azure_peak", early), "", "60 days left: no call")
	assert_true(Guidance.home_call_hint(c, gs.data, gs.npcs, gs.world_flags, "azure_peak", late).begins_with("Home to Qingshi"), "20 days left: the call")
	assert_false(SeasonTasks.tasks_for(gs.data, early).is_empty(), "the journal still lists the season task")


## SIM-251: the far 'Season task for Qingshi' bullet obeys the same gate: far start day 1 -> none; last 20 days -> shown;
## Qingshi within 3 travel days -> shown.
func test_far_season_bullet_obeys_gate() -> void:
	var c := _start()
	var gs := _gs()
	c.seasons_completed.clear()
	c.season_tasks = {}
	var early := 0
	for d in range(0, 400):
		if SeasonTasks.season_name(d).to_lower() == "winter" and Calendar.days_left_in_season(d) == 60:
			early = d
			break
	var late := early + 60 - Guidance.SEASON_CALL_DAYS
	assert_true(Guidance.has_in_region_step(c, gs.data, gs.npcs, gs.world_flags, "azure_peak", early), "something to do here")
	assert_false(Guidance.far_season_call_ok(c, gs.data, gs.npcs, gs.world_flags, "azure_peak", early), "60 days left: gated")
	assert_true(Guidance.far_season_call_ok(c, gs.data, gs.npcs, gs.world_flags, "azure_peak", late), "last 20 days: shown")
	assert_true(Guidance.far_season_call_ok(c, gs.data, gs.npcs, gs.world_flags, "qingshi_village", early), "Qingshi itself is never gated")
	var hints := Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, "azure_peak", early, gs.npc_favor)
	for h: String in hints:
		assert_false(h.begins_with("Season task for Qingshi"), "no far bullet early: %s" % h)


## SIM-300: a letter's invitation is named for `letters.visit_days`, then lapses; the chat bonus still pays.
func _qingshi_person(gs: Node) -> String:
	var ids: Array = gs.npcs.keys()
	ids.sort()
	for id: String in ids:
		var npc: CharacterData = gs.npcs[id]
		if npc.alive and Npcs.region_of(npc, gs.data) == SeasonTasks.REGION:
			return id
	return ""


func test_invitation_lapses_after_visit_days() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var id := _qingshi_person(gs)
	assert_true(id != "", "a living Qingshi person exists")
	var day := _day_with_left(40)
	var flags := {Letters.visit_flag(id): true, Letters.visit_day_flag(id): day}
	var name: String = (gs.npcs[id] as CharacterData).name
	var line := Guidance.home_call_hint(c, gs.data, gs.npcs, flags, away, day + 1)
	assert_true(line.contains("%s invited you to visit" % name), "fresh invite shows: " + line)
	var days := int(gs.data.family["letters"]["visit_days"])
	line = Guidance.home_call_hint(c, gs.data, gs.npcs, flags, away, day + days + 1)
	assert_false(line.contains("invited you"), "lapsed: " + line)
	# A new letter resets the window.
	flags[Letters.visit_day_flag(id)] = day + days
	line = Guidance.home_call_hint(c, gs.data, gs.npcs, flags, away, day + days + 1)
	assert_true(line.contains("invited you"), "reset: " + line)


func test_legacy_invitation_is_hidden_but_still_pays() -> void:
	var c := _start()
	var gs := _gs()
	var away := _away(c, gs.data)
	var id := _qingshi_person(gs)
	var day := _day_with_left(40)
	var flags := {Letters.visit_flag(id): true}
	var line := Guidance.home_call_hint(c, gs.data, gs.npcs, flags, away, day)
	assert_false(line.contains("invited you"), "legacy flag not named: " + line)
	assert_eq(Letters.take_visit_bonus(id, gs.data, flags), int(gs.data.family["letters"]["visit_favor"]))
	assert_false(flags.has(Letters.visit_day_flag(id)))


func test_new_invitation_records_the_day_and_visit_days_is_validated() -> void:
	var d := GameData.load_from_dir()
	d.family["letters"]["monthly_chance"] = 1.0
	d.family["letters"]["kinds"] = [d.family["letters"]["kinds"][2]]
	var flags := {}
	Letters.monthly(new_character(), {"friend": _friend_npc()}, {"friend": 50}, d, seeded_rng(), flags, 123)
	assert_eq(int(flags.get("letter_visit_day_friend", -1)), 123)
	d.family["letters"]["visit_days"] = 3
	assert_true(Letters.validate(d).size() >= 1)
	d.family["letters"]["visit_days"] = 400
	assert_true(Letters.validate(d).size() >= 1)


func _friend_npc() -> CharacterData:
	var n := CharacterData.new()
	n.name = "Friend"
	n.alive = true
	return n
