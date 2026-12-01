extends TestCase
## SECT-059: Guidance.coming_up_hint names the nearest dated event within 60 days.


func _disciple() -> CharacterData:
	var c := new_character()
	c.spiritual_roots = {"fire": 80}
	c.realm_index = 1
	Sects.join(c, data(), "azure_cloud_sect")
	c.sect["reported"] = true  # SECT-060: the gathering needs a reported disciple
	c.sect["lecture_month"] = Sects._month_index(0)  # set per test day below
	return c


func _at(c: CharacterData, day: int) -> String:
	c.sect["lecture_month"] = Sects._month_index(day)  # this month's lecture already attended
	return Guidance.coming_up_hint(c, data(), {}, {}, "azure_peak", day)


func test_year_end_named_with_days() -> void:
	var c := _disciple()
	var day := int(Sects.year_end_def(c, data())["day_min"]) - 12
	var line := _at(c, day)
	assert_true(line.begins_with("Coming up: the year-end gathering"), line)
	assert_true(line.contains("in 12 days"), line)
	assert_true(line.length() <= Guidance.COMING_UP_MAX_CHARS, line)


func test_each_event_kind_is_dated() -> void:
	var c := _disciple()
	assert_eq(Sects.days_until_lecture(c, data(), 10), 0 if Sects.check_lecture(c, data(), 10) == "" else Sects.days_left_in_month(10))
	c.sect["lecture_month"] = Sects._month_index(10)
	assert_eq(Sects.days_until_lecture(c, data(), 10), Sects.days_left_in_month(10))
	var outing := Sects.outing_def(c, data())
	assert_eq(Sects.days_until_outing(c, data(), int(outing["day_min"]) - 20), 20)
	var contest_month := int(Sects.contest_def(c, data())["month"])
	c.sect["reported"] = true
	var first := (contest_month - 1) * Calendar.DAYS_PER_MONTH
	assert_eq(Sects.days_until_contest(c, data(), first - 5), 5)
	assert_eq(Sects.days_until_contest(c, data(), first), 0)
	assert_eq(Sects.days_until_year_end(new_character(), data(), 10), -1)


func test_nearest_wins() -> void:
	var c := _disciple()
	var day := int(Sects.outing_def(c, data())["day_min"]) - 20  # outing in 20 days
	var line := _at(c, day)
	assert_true(line.contains("in 20 days") or line.contains("in "), line)
	var days := int(line.split(" in ")[1].get_slice(" ", 0))
	for other: int in [Sects.days_until_lecture(c, data(), day), Sects.days_until_year_end(c, data(), day), Sects.days_until_contest(c, data(), day), Calendar.days_left_in_season(day)]:
		assert_true(other < 1 or other >= days, "%d nearer than %d" % [other, days])


func test_empty_when_stronger_line_or_far() -> void:
	var c := _disciple()
	var day := int(Sects.year_end_def(c, data())["day_min"]) - 12
	c.sect["lecture_month"] = Sects._month_index(day)
	assert_eq(Guidance.coming_up_hint(c, data(), {}, {}, "azure_peak", day, {}, false), "")
	var rogue := new_character()
	rogue.realm_index = 1
	# a rogue still sees the season's tasks when within 60 days, never a sect event
	var line := Guidance.coming_up_hint(rogue, data(), {}, {}, "azure_peak", 10)
	assert_false(line.contains("sect") or line.contains("gathering") or line.contains("outing"), line)


func test_quiet_card_detection() -> void:
	assert_true(Guidance._quiet_card(PackedStringArray(["Gather 40 more qi to reach X.", "Easy fight: Wild Boar"])))
	assert_false(Guidance._quiet_card(PackedStringArray(["Gather 40 more qi.", "Make a friend: Mo"])))


func test_yearly_events_recur_in_year_two() -> void:
	var c := _disciple()
	var ye := Sects.year_end_def(c, data())
	var d1 := int(ye["day_min"])
	Sects.take_year_end(c, data(), d1)
	assert_eq(Sects.year_end_phase(c, data(), d1 + 1), "done")
	assert_eq(Sects.year_end_phase(c, data(), d1 + Calendar.DAYS_PER_YEAR), "open")
	assert_eq(Sects.days_until_year_end(c, data(), d1 + 1), Calendar.DAYS_PER_YEAR - 1)
	var o := Sects.outing_def(c, data())
	var o1 := int(o["day_min"])
	c.sect["outing_year"] = Calendar.year_of(o1)
	assert_eq(Sects.outing_phase(c, data(), o1 + Calendar.DAYS_PER_YEAR), "open")
	c.sect["reported"] = true
	var cm := (int(Sects.contest_def(c, data())["month"]) - 1) * Calendar.DAYS_PER_MONTH
	assert_eq(Sects.days_until_contest(c, data(), cm + Calendar.DAYS_PER_YEAR), 0)


## SECT-061: the lecture is named only when close and nothing bigger is near.
func test_lecture_yields_to_year_end() -> void:
	var c := _disciple()
	var day := int(Sects.year_end_def(c, data())["day_min"]) - 20
	c.sect["lecture_month"] = Sects._month_index(day - 1)  # attended; next lecture in days_left_in_month
	var want := Sects.days_left_in_month(day)
	# put the day 5 days before the next month's lecture
	var d5 := day
	while Sects.days_until_lecture(c, data(), d5) != 5 and d5 < day + 40:
		d5 += 1
		c.sect["lecture_month"] = Sects._month_index(d5)
	assert_eq(Sects.days_until_lecture(c, data(), d5), 5, "setup: lecture 5 days off")
	var d_year := Sects.days_until_year_end(c, data(), d5)
	assert_true(d_year >= 1 and d_year <= 30, "setup: year-end within 30 days (%d)" % d_year)
	var line := _at(c, d5)
	assert_true(line.contains("year-end") and not line.contains("lecture"), line)
	assert_true(want >= 0)


func test_lecture_named_when_close_and_alone() -> void:
	var c := _disciple()
	var day := 20  # early year: no year-end/outing/contest within 30 days
	var near := day
	while true:
		c.sect["lecture_month"] = Sects._month_index(near)
		if Sects.days_until_lecture(c, data(), near) == 5:
			break
		near += 1
	for d: int in [Sects.days_until_year_end(c, data(), near), Sects.days_until_outing(c, data(), near), Sects.days_until_contest(c, data(), near)]:
		assert_true(d < 1 or d > 30, "setup: nothing big within 30 days")
	assert_true(_at(c, near).contains("sect lecture"))
	var far := near - 7  # 12 days before the lecture
	c.sect["lecture_month"] = Sects._month_index(far)
	assert_false(Guidance.coming_up_hint(c, data(), {}, {}, "azure_peak", far).contains("lecture"))


## GUIDE-322: the secret realm on the calendar.
func _qr_rogue() -> CharacterData:
	var c := new_character()
	c.realm_index = data().realm_index_of("qi_refining")
	return c


func test_secret_realm_named_before_opening() -> void:
	var c := _qr_rogue()
	var line := Guidance.coming_up_hint(c, data(), {}, {}, "qingshi_village", 190)
	assert_true(line.contains("Verdant Remnant") and line.contains("Misty Forest") and line.contains("in 10 days") and line.contains("walk"), line)


func test_secret_realm_not_named_far_or_when_barred() -> void:
	var c := _qr_rogue()
	assert_false(Guidance.coming_up_hint(c, data(), {}, {}, "qingshi_village", 150).contains("Verdant"))
	var mortal := new_character()
	assert_false(Guidance.coming_up_hint(mortal, data(), {}, {}, "qingshi_village", 190).contains("Verdant"))
	var found := _qr_rogue()
	found.realm_index = data().realm_index_of("foundation_establishment")
	assert_false(Guidance.coming_up_hint(found, data(), {}, {}, "qingshi_village", 190).contains("Verdant"))


func test_secret_realm_open_with_nothing_cleared_then_cleared() -> void:
	var c := _qr_rogue()
	var line := Guidance.coming_up_hint(c, data(), {}, {}, "qingshi_village", 225)
	assert_true(line.contains("Verdant Remnant is open in Misty Forest for 35 more days"), line)
	var def: Dictionary = data().secret_realms["verdant_remnant"]
	c.secret_realms["verdant_remnant"] = {"opening": SecretRealms.opening_index(def, 225), "floor": 3}
	assert_false(Guidance.coming_up_hint(c, data(), {}, {}, "qingshi_village", 225).contains("Verdant"))


func test_calendar_lists_window_and_meditation_wakes_on_opening() -> void:
	var c := _qr_rogue()
	var ev := VillageCalendar.upcoming(data(), {}, {}, [], "misty_forest", 190, 30, c)
	var opens := ev.filter(func(x: Dictionary) -> bool: return String(x["text"]) == "Verdant Remnant opens")
	assert_eq(opens.size(), 1)
	assert_eq(int(opens[0]["day"]), 200)
	var wake := VillageCalendar.wake_day(data(), {}, {}, [], "misty_forest", 190, 30, c, {})
	assert_eq(int(wake.get("day", -1)), 200)


## GUIDE-325: an open realm is ranked by days left; within CLOSING_SOON_DAYS it leads.
func test_open_realm_ranks_by_days_left() -> void:
	var c := _disciple()
	var def: Dictionary = data().secret_realms["verdant_remnant"]
	var far_day := -1
	var near_day := -1
	for day in range(200, 261):
		var close := SecretRealms.days_until_close(def, day)
		var lec := Sects.days_left_in_month(day)
		if far_day < 0 and close > Guidance.CLOSING_SOON_DAYS + 3 and lec >= 1 and lec <= 3:
			far_day = day
		if near_day < 0 and close >= 1 and close <= Guidance.CLOSING_SOON_DAYS and lec >= 2:
			near_day = day
	assert_true(far_day > 0 and near_day > 0, "setup found days %d %d" % [far_day, near_day])
	var far_line := _at(c, far_day)
	assert_true(far_line.contains("lecture"), far_line)
	var near_line := _at(c, near_day)
	assert_true(near_line.contains("Verdant Remnant is open"), near_line)


func test_notice_days_shared() -> void:
	assert_eq(Guidance.SECRET_REALM_NAMED_DAYS, SecretRealms.NOTICE_DAYS)


## GUIDE-326: after floor 1 the line names floor 2 with odds, a raise-the-odds step, or nothing.
func _delved(floors: int) -> CharacterData:
	var c := _qr_rogue()
	var def: Dictionary = data().secret_realms["verdant_remnant"]
	c.secret_realms["verdant_remnant"] = {"opening": SecretRealms.opening_index(def, 225), "floor": floors}
	return c


func test_next_floor_named_with_odds_when_fair() -> void:
	var c := _delved(1)
	var def: Dictionary = data().secret_realms["verdant_remnant"]
	var foe: Dictionary = data().enemies[String(def["floors"][1]["guardian"])]
	var pct := roundi(Combat.win_chance(c, data(), foe) * 100.0)
	var line := Guidance._next_floor_line(c, data(), def, 225)
	if pct >= Guidance.SECRET_FLOOR_FAIR_PERCENT:
		assert_true(line.begins_with("Floor 2 of the Verdant Remnant: the "), line)
		assert_true(line.contains("%d)" % pct) and line.contains("left"), line)
	else:
		assert_true(line.contains("beyond you"), line)


func test_next_floor_unfair_names_a_step() -> void:
	var c := _delved(1)
	var def: Dictionary = (data().secret_realms["verdant_remnant"] as Dictionary).duplicate(true)
	def["floors"][1]["guardian"] = "jade_python"
	var pct := roundi(Combat.win_chance(c, data(), data().enemies["jade_python"]) * 100.0)
	assert_true(pct < Guidance.SECRET_FLOOR_FAIR_PERCENT, "setup: the python is unfair (%d)" % pct)
	var line := Guidance._next_floor_line(c, data(), def, 225)
	assert_true(line.begins_with("Floor 2 of the Verdant Remnant is beyond you"), line)
	assert_true(line.contains("practise") or line.contains("grow a stage") or line.contains("comes back in 5 years"), line)
	c.techniques.clear()
	assert_true(Guidance._next_floor_line(c, data(), def, 225).contains("comes back in 5 years"))


func test_next_floor_nothing_when_closed_or_all_cleared() -> void:
	var def: Dictionary = data().secret_realms["verdant_remnant"]
	assert_eq(Guidance._next_floor_line(_delved(1), data(), def, 100), "", "closed realm")
	assert_eq(Guidance._next_floor_line(_delved(3), data(), def, 225), "", "all floors cleared")


## GUIDE-335: a fair next floor of a delved, open realm leads the card, once, without a doubled "the".
func test_next_floor_leads_the_card() -> void:
	var c := _delved(1)
	var def: Dictionary = data().secret_realms["verdant_remnant"]
	var want := Guidance._next_floor_line(c, data(), def, 225)
	var line := Guidance.open_next_floor_line(c, data(), 225)
	assert_false(want.contains("the the"), want)
	if want != "" and not want.contains(" is beyond you"):
		assert_eq(line, want)
	else:
		assert_eq(line, "")
	assert_eq(Guidance.open_next_floor_line(_delved(1), data(), 100), "", "closed realm")
	assert_eq(Guidance.open_next_floor_line(_delved(0), data(), 225), "", "nothing delved yet")
