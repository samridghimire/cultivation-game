extends TestCase
## CAL-001: VillageCalendar.upcoming / month_grid / month_start.


func _village(npcs: Dictionary, count: int) -> void:
	for i in count:
		Npcs.spawn(npcs, data(), seeded_rng(10 + i), {"age_years": 20 + i * 10, "region": "qingshi_village", "realm": "mortal"})


func _kinds(entries: Array, kind: String) -> Array:
	return entries.filter(func(e: Dictionary) -> bool: return e["kind"] == kind)


func test_market_days_listed_for_region_with_stall() -> void:
	var e := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 30)
	var days: Array = _kinds(e, "market").map(func(x: Dictionary) -> int: return Calendar.day_of(int(x["day"])))
	assert_eq(days, [10, 25])
	assert_true(String(_kinds(e, "market")[0]["text"]).begins_with("Market: "))
	assert_eq(_kinds(VillageCalendar.upcoming(data(), {}, {}, [], "misty_forest", 0, 30), "market").size(), 0)


func test_birthday_needs_favor() -> void:
	var npcs := {}
	_village(npcs, 1)
	var npc: CharacterData = npcs[npcs.keys()[0]]
	var b := Folk.birthday_day(npc, data())
	var start := b + Calendar.DAYS_PER_YEAR - 3
	assert_eq(_kinds(VillageCalendar.upcoming(data(), npcs, {npc.id: 9}, [], "qingshi_village", start), "birthday").size(), 0)
	var e := _kinds(VillageCalendar.upcoming(data(), npcs, {npc.id: 10}, [], "qingshi_village", start), "birthday")
	assert_eq(e.size(), 1)
	assert_eq(int(e[0]["day"]), start + Folk.days_to_birthday(npc, data(), start))
	assert_true(String(e[0]["text"]).contains("birthday"))


func test_active_festival_once_with_end_date() -> void:
	var start := 9 * Calendar.DAYS_PER_MONTH  # month 10
	var inst := {"id": "lantern_festival", "region": "qingshi_village", "start_day": start - 2, "end_day": start + 5}
	var e := VillageCalendar.upcoming(data(), {}, {}, [inst], "qingshi_village", start)
	var act := _kinds(e, "festival_active")
	assert_eq(act.size(), 1)
	assert_eq(int(act[0]["day"]), start)
	assert_true(String(act[0]["text"]).contains("to " + Calendar.format_date(start + 4)))
	assert_eq(_kinds(e, "festival_month").size(), 0)


func test_festival_month_on_day_one_when_not_active() -> void:
	var start := 8 * Calendar.DAYS_PER_MONTH + 20  # month 9, day 21
	var e := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", start), "festival_month")
	assert_eq(e.size(), 1)
	assert_eq(int(e[0]["day"]), 9 * Calendar.DAYS_PER_MONTH)
	assert_true(String(e[0]["text"]).contains("Lantern Festival this month"))


func test_season_entry_and_ordering_and_grid() -> void:
	var start := 9 * Calendar.DAYS_PER_MONTH - 5  # late month 9
	var e := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", start)
	var s := _kinds(e, "season")
	assert_eq(s.size(), 1)
	assert_eq(int(s[0]["day"]), 9 * Calendar.DAYS_PER_MONTH)
	assert_eq(s[0]["text"], "Winter begins")
	# festival_month and season share that day: festival_month sorts first.
	var same: Array = e.filter(func(x: Dictionary) -> bool: return int(x["day"]) == 9 * Calendar.DAYS_PER_MONTH)
	assert_eq(same[0]["kind"], "festival_month")
	assert_eq(same[1]["kind"], "season")
	var ms := VillageCalendar.month_start(start + 10)
	assert_eq(ms, 9 * Calendar.DAYS_PER_MONTH)
	var grid := VillageCalendar.month_grid(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", ms), ms)
	assert_eq((grid[1] as Array).size(), 2)
	assert_true(grid.has(10) and grid.has(25))


## Review: a window starting mid-month reaches into the next month; month_grid keeps only the asked month.
func test_month_grid_leaves_out_other_months() -> void:
	var start := 9 * Calendar.DAYS_PER_MONTH + 14  # day 15 of month 10: the window runs into month 11
	var e := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", start)
	var next_month := start + 16  # day 1 of month 11
	assert_true(e.any(func(x: Dictionary) -> bool: return int(x["day"]) == next_month + 9), "next month's day-10 market is in the window")
	var grid := VillageCalendar.month_grid(e, VillageCalendar.month_start(start))
	assert_false(grid.has(10), "day 10 of the next month does not land in this month's cell")
	assert_true(grid.has(25))
	var later := VillageCalendar.month_grid(e, next_month)
	assert_true(later.has(10))
	assert_false(later.has(25))


## CAL-002: the player's own dates.
func _calendar_player() -> CharacterData:
	var c := new_character()
	c.realm_index = data().realm_index_of("qi_refining")
	return c


func test_own_dates_null_matches_old_output() -> void:
	var a := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 30)
	var b := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 30, null)
	assert_eq(a, b)
	assert_eq(_kinds(a, "field").size(), 0)


func test_planted_crop_shows_on_ready_day() -> void:
	var c := _calendar_player()
	c.field_plots["qingshi_village:Test"] = {"paid_until": 200, "crops": [{"item": "spirit_herb", "days_left": 5}]}
	var place := FieldPlots.place_def(data(), "qingshi_village")
	var start := 10  # spring: not frozen
	var e := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", start, 30, c), "field")
	if place.is_empty():
		return
	assert_eq(e.size(), 1)
	assert_eq(int(e[0]["day"]), start + 5)
	assert_true(String(e[0]["text"]).begins_with("Your "))


func test_crop_not_ready_when_rent_lapses_first() -> void:
	# FieldPlots.advance grows a crop on reaching each paid day, so 5 days left with rent paid until start + 5
	# only grows 4 days: the crop never ripens and the calendar must not promise it.
	var c := _calendar_player()
	var start := 10
	c.field_plots["qingshi_village:Test"] = {"paid_until": start + 5, "crops": [{"item": "spirit_herb", "days_left": 5}]}
	if FieldPlots.place_def(data(), "qingshi_village").is_empty():
		return
	assert_eq(_kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", start, 30, c), "field").size(), 0)
	c.field_plots["qingshi_village:Test"]["paid_until"] = start + 6
	assert_eq(_kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", start, 30, c), "field").size(), 1)


func test_rent_end_listed() -> void:
	var c := _calendar_player()
	c.field_plots["qingshi_village:Test"] = {"paid_until": 20, "crops": []}
	var e := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 30, c), "rent")
	assert_eq(e.size(), 1)
	assert_eq(int(e[0]["day"]), 20)


func test_request_shows_on_until_day() -> void:
	var c := _calendar_player()
	c.letter_requests.append({"npc_id": "nobody", "item": "spirit_herb", "count": 2, "until": 12, "favor": 1, "effects": {}})
	var e := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 30, c), "request")
	assert_eq(e.size(), 1)
	assert_eq(int(e[0]["day"]), 12)
	assert_true(String(e[0]["text"]).contains("ask is due: 2"))


func test_secret_realm_opening_once_and_barrier() -> void:
	var def: Dictionary = data().secret_realms["peach_blossom_grotto"]
	var opens := int(def["offset_years"]) * Calendar.DAYS_PER_YEAR
	var c := _calendar_player()
	var e := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "misty_forest", opens - 5, 30, c), "secret_realm")
	var opening := e.filter(func(x: Dictionary) -> bool: return String(x["text"]) == "Peach Blossom Grotto opens")
	assert_eq(opening.size(), 1)
	assert_eq(int(opening[0]["day"]), opens)
	assert_eq(String(opening[0]["region"]), "qingshi_village")
	c.realm_index = data().realm_index_of("core_formation")
	var closed := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "misty_forest", opens - 5, 30, c), "secret_realm")
	assert_eq(closed.filter(func(x: Dictionary) -> bool: return String(x["text"]).begins_with("Peach")).size(), 0)


func test_one_region_festival_month_has_region() -> void:
	var start := 8 * Calendar.DAYS_PER_MONTH + 20
	var e := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", start), "festival_month")
	assert_eq(e.size(), 1)
	assert_true(e[0].has("region"))


## CAL-003: tomorrow's reminders.
func test_reminder_market_tomorrow() -> void:
	var r := VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 8, null)
	assert_eq(r.size(), 2, "market day and the spring hunt (C-309)")
	assert_true(r[0].begins_with("Tomorrow: market day at "), r[0])
	assert_eq(VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 10, null).size(), 0)


func test_reminder_birthday_with_and_without_known_like() -> void:
	var npcs := {}
	_village(npcs, 1)
	var npc: CharacterData = npcs[npcs.keys()[0]]
	npc.gender = "female"
	var today := Folk.birthday_day(npc, data()) + Calendar.DAYS_PER_YEAR - 1
	var r := VillageCalendar.reminders(data(), npcs, {npc.id: 10}, [], "qingshi_village", today, null)
	assert_eq(r.size(), 1)
	assert_true(r[0].begins_with("Tomorrow: ") and r[0].contains("birthday") and not r[0].contains("likes"), r[0])
	var item_id: String = data().items.keys()[0]
	var flags := {"taste_%s_%s" % [npc.id, item_id]: 1}
	r = VillageCalendar.reminders(data(), npcs, {npc.id: 10}, [], "qingshi_village", today, null, flags)
	assert_true(r[0].contains("she likes"), r[0])
	assert_eq(VillageCalendar.reminders(data(), npcs, {npc.id: 9}, [], "qingshi_village", today, null).size(), 0, "unknown villager")


func test_reminders_capped_at_three() -> void:
	var c := _calendar_player()
	for i in 5:
		c.letter_requests.append({"npc_id": "nobody", "item": "spirit_herb", "count": 1, "until": 9, "favor": 1, "effects": {}})
	var r := VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 8, c)
	assert_eq(r.size(), VillageCalendar.MAX_REMINDERS)


## CAL-004: the day before rent lapses gets a reminder; the lapse day is a calendar entry.
func test_rent_reminder_fires_day_before() -> void:
	var c := _calendar_player()
	c.field_plots["qingshi_village:Test"] = {"paid_until": 20, "crops": []}
	var r := VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 19, c)
	assert_true(r.has("Tomorrow: field rent is due."))
	assert_eq(_kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 20, 30, c), "rent").size(), 1)


func test_request_reminder_wording() -> void:
	var c := _calendar_player()
	c.letter_requests.append({"npc_id": "nobody", "item": "spirit_herb", "count": 2, "until": 12, "favor": 1, "effects": {}})
	var r := VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 11, c)
	assert_eq(r.size(), 1)
	assert_true(r[0].begins_with("Tomorrow: a neighbour's request is due (2 "), r[0])
	var e := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 30, c), "request")
	assert_true(String(e[0]["text"]).begins_with("A neighbour's ask is due"))


## FORAGE-003: a visited region's seasonal forage shows the day before its season starts.
func test_forage_season_line_only_for_visited() -> void:
	var c := CharacterFactory.create("Lin Ren", data(), seeded_rng(), "male")
	c.visited_regions = ["qingshi_village"]
	var e := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 359, 3, c), "forage")
	assert_eq(e.size(), 1)
	assert_eq(e[0]["day"], 360)
	assert_eq(e[0]["region"], "qingshi_village")
	assert_true(String(e[0]["text"]).contains(String(data().items["peach_blossom_petal"]["name"])), e[0]["text"])
	assert_true(VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 359, c).size() >= 1)
	c.visited_regions = []
	assert_eq(_kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 359, 3, c), "forage").size(), 0)
	c.visited_regions = ["qingshi_village"]
	assert_eq(_kinds(VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 100, 5, c), "forage").size(), 0)


## CAL-006: marked days.
func _market_label() -> String:
	var e := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 30)
	return String(_kinds(e, "market")[0]["text"])


func test_mark_checks_cap_and_label() -> void:
	var c := new_character()
	var entries := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 30)
	var m: Dictionary = _kinds(entries, "market")[0]
	var day := int(m["day"])
	assert_eq(VillageCalendar.check_mark(c, entries, 0, day, String(m["text"])), "")
	assert_true(VillageCalendar.check_mark(c, entries, 0, day, "nonsense") != "")
	assert_true(VillageCalendar.check_mark(c, entries, day, day, String(m["text"])) != "", "not a future day")
	for i in VillageCalendar.MAX_MARKS:
		c.marked_days[100 + i] = "x"
	assert_true(VillageCalendar.check_mark(c, entries, 0, day, String(m["text"])).contains("at most"))


func test_prune_and_lines() -> void:
	var c := new_character()
	c.marked_days = {3: "old", 5: "Market: Qingshi", 6: "Festival"}
	VillageCalendar.prune_marks(c, 5)
	assert_false(c.marked_days.has(3))
	assert_eq(Array(VillageCalendar.mark_lines(c, 5)), ["Today: Market: Qingshi (you marked it).", "Tomorrow: Festival."])
	assert_eq(VillageCalendar.mark_lines(c, 20).size(), 0)


func test_marks_save_round_trip_and_old_saves_load() -> void:
	var c := new_character()
	c.marked_days = {12: "Market: x"}
	var back := CharacterData.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	assert_eq(back.marked_days, {12: "Market: x"})
	var d := c.to_dict()
	d.erase("marked_days")
	assert_eq(CharacterData.from_dict(d).marked_days, {})


func test_game_state_mark_day() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var clock: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameClock")
	gs.start_session(new_character())
	gs.current_region = "qingshi_village"
	clock.total_days = 0
	var label := _market_label()
	var day := 9
	assert_false(gs.mark_day(day, "made up"))
	assert_true(gs.mark_day(day, label))
	assert_eq(gs.player.marked_days[day], label)
	assert_false(gs.mark_day(day, label), "already marked")
	gs.unmark_day(day)
	assert_false(gs.player.marked_days.has(day))
	gs.mark_day(day, label)
	clock.total_days = day - 1
	gs.player.marked_days[day] = "Market: Qingshi"
	assert_eq(Array(VillageCalendar.mark_lines(gs.player, day - 1)), ["Tomorrow: Market: Qingshi."])
	gs.end_session()


func test_festival_fills_every_day_cell() -> void:
	var ms := 9 * Calendar.DAYS_PER_MONTH
	var inst := {"id": "lantern_festival", "region": "qingshi_village", "start_day": ms, "end_day": ms + 8}
	var g := VillageCalendar.month_grid(VillageCalendar.upcoming(data(), {}, {}, [inst], "qingshi_village", ms), ms)
	for d in range(1, 9):
		var kinds: Array = (g[d] as Array).map(func(x: Dictionary) -> String: return String(x["kind"]))
		assert_true(kinds.has("festival_active" if d == 1 else "festival_day"), "day %d" % d)
	assert_false(g.has(9) and ((g[9] as Array).any(func(x: Dictionary) -> bool: return String(x["kind"]) == "festival_day")))
	var full := 0
	for d in g:
		for x: Dictionary in g[d]:
			if x["kind"] == "festival_active":
				full += 1
	assert_eq(full, 1)


func test_festival_from_last_month_fills_from_day_one() -> void:
	var ms := 9 * Calendar.DAYS_PER_MONTH
	var inst := {"id": "lantern_festival", "region": "qingshi_village", "start_day": ms - 3, "end_day": ms + 4}
	var g := VillageCalendar.month_grid(VillageCalendar.upcoming(data(), {}, {}, [inst], "qingshi_village", ms - 3), ms)
	for d in range(1, 5):
		assert_true((g[d] as Array).any(func(x: Dictionary) -> bool: return x["kind"] == "festival_day"), "day %d" % d)
	assert_false(g.has(5) and ((g[5] as Array).any(func(x: Dictionary) -> bool: return String(x["kind"]) == "festival_day")))


func test_today_line_names_festival_day() -> void:
	var ms := 9 * Calendar.DAYS_PER_MONTH
	var inst := {"id": "lantern_festival", "region": "qingshi_village", "start_day": ms, "end_day": ms + 8}
	var c := CharacterData.new()
	var l3 := Guidance.today_lines(c, data(), {}, [inst], ms + 2, "qingshi_village")
	assert_true(l3[0].contains("(day 3 of 8)"), l3[0])
	var l1 := Guidance.today_lines(c, data(), {}, [inst], ms, "qingshi_village")
	assert_false(l1[0].contains("(day"), l1[0])


## WILD-020: a wild region still has something to plan in a 40-day window.
func test_wild_region_has_great_beast_and_season_entries() -> void:
	var c := CharacterFactory.create("Lin Ren", data(), seeded_rng(), "male")
	c.visited_regions = ["misty_forest"]
	var start := 0  # spring, no season change inside 40 days
	var e := VillageCalendar.upcoming(data(), {}, {}, [], "misty_forest", start, 40, c)
	assert_eq(_kinds(e, "great_beast").size() > 0, true, "great beast")
	assert_true(_kinds(e, "forage").size() >= 1, "forage/season entry")
	assert_true(String(_kinds(e, "forage")[0]["text"]).contains("in season now"))


func test_foundation_sees_the_return_beast() -> void:
	var c := CharacterFactory.create("Lin Ren", data(), seeded_rng(), "male")
	c.visited_regions = ["misty_forest"]
	var e := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "misty_forest", 0, 40, c), "great_beast")
	assert_true(e.size() > 0)
	assert_eq(e[0]["enemy"], "old_tusker_boar")
	c.realm_index = data().realm_index_of("foundation_establishment")
	c.great_beasts["old_tusker_boar"] = 1
	var f := _kinds(VillageCalendar.upcoming(data(), {}, {}, [], "misty_forest", 0, 40, c), "great_beast")
	assert_true(f.size() > 0)
	assert_eq(f[0]["enemy"], "scarred_old_tusker")


## CAL-008: far reminders carry the travel time, or vanish when you could not arrive in time.
func _far_fest(region: String, today: int, length: int) -> Array:
	return [{"id": "lantern_festival", "region": region, "start_day": today + 1, "end_day": today + 1 + length}]


func _travelling_char() -> CharacterData:
	var c := new_character()
	c.realm_index = data().realms.size() - 1
	return c


func test_far_festival_too_short_gives_no_reminder() -> void:
	var c := _travelling_char()
	var days := Guidance.route_days(c, data(), "qingshi_village", "fallen_star_market")
	assert_true(days > 3)
	var r := VillageCalendar.reminders(data(), {}, {}, _far_fest("fallen_star_market", 100, 3), "qingshi_village", 100, c)
	assert_eq(r.size(), 0, str(r))


## GUIDE-227: leave today, arrive on day today + route_days: a festival whose last day is exactly then is kept.
func test_far_festival_ending_on_arrival_day_is_kept_one_day_earlier_is_dropped() -> void:
	var c := _travelling_char()
	var days := Guidance.route_days(c, data(), "qingshi_village", "fallen_star_market")
	assert_true(days >= 1)
	var kept := VillageCalendar.reminders(data(), {}, {}, _far_fest("fallen_star_market", 100, days), "qingshi_village", 100, c)
	assert_eq(kept.size(), 1, str(kept))
	var dropped := VillageCalendar.reminders(data(), {}, {}, _far_fest("fallen_star_market", 100, days - 1), "qingshi_village", 100, c)
	assert_eq(dropped.size(), 0, str(dropped))


func test_far_festival_long_enough_gets_travel_note() -> void:
	var c := _travelling_char()
	var days := Guidance.route_days(c, data(), "qingshi_village", "fallen_star_market")
	var r := VillageCalendar.reminders(data(), {}, {}, _far_fest("fallen_star_market", 100, days + 5), "qingshi_village", 100, c)
	assert_eq(r.size(), 1, str(r))
	assert_true(r[0].contains("(%d days' travel)" % days), r[0])


func test_near_and_local_festival_reminders_unchanged() -> void:
	var c := _travelling_char()
	for region in ["qingshi_village", "misty_forest"]:
		var inst := _far_fest(region, 100, 3)
		var with_c := VillageCalendar.reminders(data(), {}, {}, inst, "qingshi_village", 100, c)
		var without := VillageCalendar.reminders(data(), {}, {}, inst, "qingshi_village", 100, null)
		assert_eq(with_c, without)
		for line in with_c:
			assert_false(line.contains("travel)"), line)


func test_far_festival_without_character_is_dropped() -> void:
	var r := VillageCalendar.reminders(data(), {}, {}, _far_fest("fallen_star_market", 100, 30), "qingshi_village", 100, null)
	assert_eq(r.size(), 0, str(r))


## CAL-011: a non-plain tomorrow adds a last almanac reminder; a plain one adds none; the cap holds.
func test_reminders_almanac_last() -> void:
	var fish := {"id": "f", "name": "Good for fishing", "text": "t", "weight": 1, "boost": {"fishing_mult": 1.2}}
	var plain := {"id": "p", "name": "Plain", "text": "t", "weight": 1, "boost": {}}
	var r := VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 10, null, {}, fish)
	assert_eq(r[r.size() - 1], "Tomorrow: good for fishing.")
	assert_eq(VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 10, null, {}, plain).size(), 0)
	r = VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 8, null, {}, fish)
	assert_true(r.size() <= VillageCalendar.MAX_REMINDERS)
	assert_eq(r[r.size() - 1], "Tomorrow: good for fishing.")


## LOG-001: a dawn folds into at most 3 entries.
func test_dawn_lines_fold() -> void:
	var none := VillageCalendar.dawn_lines(PackedStringArray(), "", PackedStringArray())
	assert_eq(none.size(), 0)
	var omen := VillageCalendar.dawn_lines(PackedStringArray(), "A fine day.", PackedStringArray())
	assert_eq(omen.size(), 1)
	assert_eq(String(omen[0]["category"]), "almanac")
	var three := VillageCalendar.dawn_lines(PackedStringArray(), "A fine day.",
			PackedStringArray(["Tomorrow: Market day.", "Tomorrow: Mo's birthday.", "Tomorrow: good for fishing."]))
	assert_eq(three.size(), 2)
	assert_eq(String(three[1]["text"]), "Tomorrow: Market day, Mo's birthday and good for fishing.")
	assert_eq(String(three[1]["category"]), "world")
	var marks := VillageCalendar.dawn_lines(PackedStringArray(["Today: Fair (you marked it).", "Tomorrow: Feast."]),
			"A fine day.", PackedStringArray(["Tomorrow: Market day."]))
	assert_eq(marks.size(), 3)
	assert_eq(String(marks[0]["text"]), "Today: Fair (you marked it).")
	assert_eq(String(marks[2]["text"]), "Tomorrow: Feast and Market day.")


## [REVIEW] LOG-001: reminders that do not start with "Tomorrow: " fold without a doubled "Tomorrow".
func test_dawn_lines_fold_other_reminder_shapes() -> void:
	var out := VillageCalendar.dawn_lines(PackedStringArray(), "", PackedStringArray([
			"Mei asked you to the Lantern Festival tomorrow.", "Tomorrow Fish Stall wants Boar Hide (x1.5); you have 3."]))
	assert_eq(out.size(), 1)
	assert_eq(String(out[0]["text"]), "Tomorrow: Mei asked you to the Lantern Festival and Fish Stall wants Boar Hide (x1.5; you have 3).")
	assert_eq(VillageCalendar._reminder_body("Tomorrow Fish Stall wants Boar Hide; you have 3."), "Fish Stall wants Boar Hide (you have 3)")


## SKIP-001: wake_day.
func _lantern(start: int, offset: int, region: String = "qingshi_village") -> Array:
	return [{"id": "lantern_festival", "region": region, "start_day": start + offset, "end_day": start + offset + 5}]


func test_wake_day_finds_a_festival_in_the_span() -> void:
	var start := 9 * Calendar.DAYS_PER_MONTH + 12  # clear of the season's village hunt
	var w := VillageCalendar.wake_day(data(), {}, {}, _lantern(start, 10), "qingshi_village", start, 30, null, {})
	assert_eq(int(w.get("day", -1)), start + 10)
	assert_eq(String(w["kind"]), "festival_active")
	assert_true(VillageCalendar.wake_day(data(), {}, {}, _lantern(start, 10), "qingshi_village", start, 5, null, {}).is_empty())


func test_wake_day_ignores_other_regions_markets_and_today() -> void:
	var start := 9 * Calendar.DAYS_PER_MONTH + 12
	assert_true(VillageCalendar.wake_day(data(), {}, {}, _lantern(start, 10, "misty_forest"), "qingshi_village", start, 30, null, {}).is_empty())
	assert_true(VillageCalendar.wake_day(data(), {}, {}, [], "qingshi_village", start, 12, null, {}).is_empty(), "market days never wake")
	assert_true(VillageCalendar.wake_day(data(), {}, {}, _lantern(start, 0), "qingshi_village", start, 30, null, {}).is_empty(), "today is ignored")


## [REVIEW] an event that ends (or a realm that closes) inside the span does not wake you; one that begins does.
func test_wake_day_skips_endings() -> void:
	var start := 9 * Calendar.DAYS_PER_MONTH + 12
	var eid := ""
	for id: String in data().world_events:
		if not WorldEvents.is_festival(data(), id):
			eid = id
			break
	if eid == "":
		return
	var c := CharacterData.new()  # events are the player's own dates: only listed with a character
	var ending := [{"id": eid, "region": "qingshi_village", "start_day": start - 3, "end_day": start + 4}]
	var w := VillageCalendar.wake_day(data(), {}, {}, ending, "qingshi_village", start, 12, c, {})
	assert_false(not w.is_empty() and String(w["text"]).contains(" ends "), str(w))
	var beginning := [{"id": eid, "region": "qingshi_village", "start_day": start + 4, "end_day": start + 9}]
	w = VillageCalendar.wake_day(data(), {}, {}, beginning, "qingshi_village", start, 12, c, {})
	assert_true(not w.is_empty() and int(w["day"]) <= start + 4, str(w))


## SKIP-002: a request wakes you the day before it is due.
func test_wake_day_request_eve() -> void:
	var c := new_character()
	c.letter_requests.append({"npc_id": "nobody", "item": "spirit_herb", "count": 2, "until": 8, "favor": 1, "effects": {}})
	var w := VillageCalendar.wake_day(data(), {}, {}, [], "qingshi_village", 0, 9, c, {})
	assert_eq(int(w.get("day", -1)), 7)
	c.letter_requests[0]["until"] = 1
	assert_true(VillageCalendar.wake_day(data(), {}, {}, [], "qingshi_village", 0, 9, c, {}).is_empty(), "eve is today: nothing to wake for")


## WU-619: the sect's year on the calendar.
func _member() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	assert_true(Sects.join(c, data(), "azure_cloud_sect")["ok"])
	c.sect["reported"] = true
	return c


func _sect_kinds(es: Array) -> Array:
	return es.filter(func(e: Dictionary) -> bool: return ["lecture", "duty", "sect_contest"].has(e["kind"]))


func test_sect_dates_rogue_has_none() -> void:
	var es := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 90, new_character(), {})
	assert_eq(_sect_kinds(es).size(), 0)


func test_sect_dates_member() -> void:
	var c := _member()
	var es := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 90, c, {})
	var lec := _kinds(es, "lecture")
	assert_eq(lec.size(), 3)
	assert_eq(int(lec[0]["day"]), 0)
	assert_true(String(lec[0]["text"]).begins_with("Lecture: "))
	if Sects.monthly_duty(c, data()) > 0:
		var duty := _kinds(es, "duty")
		assert_eq(int(duty[0]["day"]), Calendar.DAYS_PER_MONTH - 1)
		assert_true(String(duty[0]["text"]).contains("/"))
	var contest := _kinds(es, "sect_contest")
	assert_eq(contest.size(), 1)
	assert_eq(int(contest[0]["day"]), 2 * Calendar.DAYS_PER_MONTH)


func test_sect_lecture_attended_moves_to_next_month() -> void:
	var c := _member()
	Sects.attend_lecture(c, data(), seeded_rng(1), 0)
	var es := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", 0, 60, c, {})
	var lec := _kinds(es, "lecture")
	assert_eq(lec.size(), 1)
	assert_eq(int(lec[0]["day"]), Calendar.DAYS_PER_MONTH)


func test_sect_contest_gone_after_entry_and_today_inside_month() -> void:
	var c := _member()
	var inside := 2 * Calendar.DAYS_PER_MONTH + 10
	var es := VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", inside, 10, c, {})
	assert_eq(int(_kinds(es, "sect_contest")[0]["day"]), inside)
	Sects.enter_contest(c, data(), inside)
	es = VillageCalendar.upcoming(data(), {}, {}, [], "qingshi_village", inside, 10, c, {})
	assert_eq(_kinds(es, "sect_contest").size(), 0)


func test_sect_contest_reminder_only_on_opening_day() -> void:
	var c := _member()
	var open := 2 * Calendar.DAYS_PER_MONTH
	var r := VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", open - 1, c)
	assert_true(r.size() > 0 and String(r[0]).contains("outer-sect contest"), str(r))
	r = VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", open + 4, c)
	for line in r:
		assert_false(String(line).contains("outer-sect contest"))


## SECT-061: a long meditation wakes on the first day of the year-end gathering, even away from the hall.
func test_wake_day_includes_year_end_anywhere() -> void:
	assert_true(VillageCalendar.WAKE_KINDS.has("year_end") and VillageCalendar.WAKE_KINDS.has("outing") and VillageCalendar.WAKE_KINDS.has("sect_contest"))
	var c := new_character()
	c.spiritual_roots = {"fire": 80}
	c.realm_index = 1
	Sects.join(c, data(), "azure_cloud_sect")
	c.sect["reported"] = true
	var first := int(Sects.year_end_def(c, data())["day_min"])
	var start := first - 10
	var w := VillageCalendar.wake_day(data(), {}, {}, [], "qingshi_village", start, 30, c, {})
	assert_eq(String(w.get("kind", "")), "year_end")
	assert_eq(int(w.get("day", -1)), first)


## SIM-208: the autumn outing reminder posts only on the eve of the window opening and the eve of its last day.
func test_outing_reminder_only_on_window_eves() -> void:
	var c := _member()
	var def := Sects.outing_def(c, data())
	var year0 := 3 * Calendar.DAYS_PER_YEAR
	var first := year0 + int(def["day_min"])
	var last := year0 + int(def["day_max"])
	var line := "Tomorrow: Autumn outing (join at the hall)."
	for today in [first - 1, last - 1]:
		assert_true(Array(VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", today, c)).has(line), "eve %d" % today)
	for today in [first, first + 10, last - 2]:
		assert_false(Array(VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", today, c)).has(line), "mid-window %d" % today)


## SIM-219: with an empty purse and nothing a stall buys there is no market-day reminder; stones bring it back.
func test_market_reminder_needs_stones_or_goods() -> void:
	var c := _calendar_player()
	c.inventory.clear()
	for l in VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 8, c):
		assert_false(l.begins_with("Tomorrow: market day"), l)
	c.inventory["spirit_stone"] = 500
	var found := false
	for l in VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 8, c):
		if l.begins_with("Tomorrow: market day"):
			found = true
	assert_true(found, "stones bring the market reminder back")


## SIM-232: one market's "Tomorrow" line is logged at most once per Almanac.FORECAST_WINDOW days.
func test_market_reminder_once_per_window() -> void:
	var seen := {}
	var first := VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 8, null, {}, {}, seen)
	assert_true(first[0].begins_with("Tomorrow: market day at "), first[0])
	for l in VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 8 + Almanac.FORECAST_WINDOW, null, {}, {}, seen):
		assert_false(l.begins_with("Tomorrow: market day"), "inside the window: " + l)
	assert_eq(seen.size(), 1)
	for k: String in seen:
		seen[k] = 8 - Almanac.FORECAST_WINDOW - 1
	var again := VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 8, null, {}, {}, seen)
	assert_true(again[0].begins_with("Tomorrow: market day at "), "after the window it is logged again")


## SIM-252: the log hears of a market only on the day itself, in its region, with something to trade; the card keeps the eve.
func test_market_log_line_only_on_the_day_with_goods() -> void:
	var c := _calendar_player()
	c.inventory.clear()
	c.inventory["spirit_stone"] = 500
	var card := VillageCalendar.reminders(data(), {}, {}, [], "qingshi_village", 8, c)
	assert_true(card[0].begins_with("Tomorrow: market day at "), "the card keeps the eve line")
	assert_eq(VillageCalendar.market_today_log_line(data(), "qingshi_village", 8, c), "", "not on the eve")
	assert_true(VillageCalendar.market_today_log_line(data(), "qingshi_village", 9, c).begins_with("Market day today at "))
	assert_eq(VillageCalendar.market_today_log_line(data(), "misty_forest", 9, c), "", "not in another region")
	c.inventory.clear()
	assert_eq(VillageCalendar.market_today_log_line(data(), "qingshi_village", 9, c), "", "nothing to trade")


## SIM-268: with stones only, the log names the market on the first open day of the month, not the second;
## carrying something the stall buys brings the line back.
func test_market_log_line_first_open_day_or_sellable() -> void:
	var c := _calendar_player()
	c.inventory.clear()
	c.inventory["spirit_stone"] = 500
	assert_true(VillageCalendar.market_today_log_line(data(), "qingshi_village", 9, c).begins_with("Market day today at "), "first open day")
	assert_eq(VillageCalendar.market_today_log_line(data(), "qingshi_village", 24, c), "", "second open day, stones only")
	assert_true(VillageCalendar.market_today_log_line(data(), "qingshi_village", 39, c).begins_with("Market day today at "), "first open day of the next month")
	c.inventory["village_mugwort"] = 2
	var place: Dictionary = {}
	for p: Dictionary in data().regions["qingshi_village"]["places"]:
		if p.has("open_days"):
			place = p
	var sells := not Items.buyback_ids(c, data(), Places.stock_tags_today(place, 24), place.get("buy_tags", [])).is_empty()
	if sells:
		assert_true(VillageCalendar.market_today_log_line(data(), "qingshi_village", 24, c).begins_with("Market day today at "), "sellable herb")
	assert_eq(VillageCalendar.market_today_log_line(data(), "misty_forest", 9, c), "", "wrong region")
