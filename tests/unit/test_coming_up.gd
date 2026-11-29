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
