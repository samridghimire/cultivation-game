extends TestCase
## SIM-199: Techniques.lagging_arts / days_to_level and Guidance.art_lag_hint.


func _fighter(stone_level: int, fist_level: int = 0) -> CharacterData:
	var c := new_character(41)
	c.realm_index = 1
	c.stage = 0
	c.techniques.clear()
	c.techniques["stone_skin"] = {"level": stone_level, "xp": 0.0}
	if fist_level > 0:
		c.techniques["iron_fist"] = {"level": fist_level, "xp": 0.0}
	return c


func test_exact_line() -> void:
	var c := _fighter(1)
	var d := data()
	var days := Techniques.days_to_level(c, d, "stone_skin", 3)
	assert_true(days > 0)
	var expected := "Your Stone Skin Tempering is Lv 1; a %s cultivator usually holds Lv 3 (about %s of practice). Practise it on the Techniques screen." % [
		d.realms[1].name, Calendar.format_duration_rough(days)]
	assert_eq(Guidance.art_lag_hint(c, d), expected)


func test_two_arts_lag() -> void:
	var c := _fighter(1, 1)
	var d := data()
	var rows := Techniques.lagging_arts(c, d)
	assert_eq(rows.size(), 2)
	assert_true(int(rows[0]["days"]) <= int(rows[1]["days"]))
	var other: String = d.techniques[String(rows[1]["id"])].name
	var line := Guidance.art_lag_hint(c, d)
	assert_true(line.length() <= 140, line)
	assert_true(line.ends_with(" %s lags too." % other) or not line.contains("lags too"), line)


func test_one_below_target_is_not_lag() -> void:
	assert_eq(Guidance.art_lag_hint(_fighter(2), data()), "")
	assert_eq(Guidance.art_lag_hint(_fighter(3), data()), "")


func test_mortal_gets_nothing() -> void:
	var c := _fighter(1)
	c.realm_index = 0
	assert_eq(Guidance.art_lag_hint(c, data()), "")


func test_days_to_level_matches_stepping() -> void:
	var c := _fighter(1)
	c.techniques["stone_skin"]["xp"] = 7.0
	var d := data()
	var total := Techniques.days_to_level(c, d, "stone_skin", 3)
	var copy := CharacterData.from_dict(c.to_dict())
	var stepped := 0
	while Techniques.level(copy, "stone_skin") < 3:
		var step := Techniques.days_to_next(copy, d, "stone_skin")
		Techniques.practice(copy, d, "stone_skin", step)
		stepped += step
	assert_true(absi(total - stepped) <= 2, "%d vs %d" % [total, stepped])
	assert_eq(Techniques.days_to_level(c, d, "stone_skin", 1), 0)


func test_hints_lead_with_art_lag() -> void:
	var c := _fighter(1)
	var d := data()
	var lines := Guidance.hints(c, d, 1.0, 12, {}, {}, "qingshi_village", 0)
	assert_true(lines.has(Guidance.art_lag_hint(c, d)), str(lines))


## SIM-207: even weeks lead with the art-lag line; odd weeks move it below the lines that were beneath it, never dropping it.
func test_art_lag_rotates_by_week() -> void:
	var c := _fighter(1)
	var d := data()
	var even_day := 14  # week 2
	var odd_day := 21   # week 3
	assert_false(Guidance.art_lag_odd_week(even_day))
	assert_true(Guidance.art_lag_odd_week(odd_day))
	assert_false(Guidance.art_lag_odd_week(20))
	var lag := Guidance.art_lag_hint(c, d)
	var even_lines := Guidance.hints(c, d, 1.0, 50, {}, {}, "qingshi_village", even_day)
	var odd_lines := Guidance.hints(c, d, 1.0, 50, {}, {}, "qingshi_village", odd_day)
	assert_true(even_lines.has(lag), str(even_lines))
	assert_true(odd_lines.has(lag), str(odd_lines))
	assert_true(odd_lines.find(lag) >= even_lines.find(lag), "%s vs %s" % [even_lines, odd_lines])


## SIM-204: a starter combat/body art reaches a Qi Refining player's typical Lv 3 in under a quarter of the ~511 days
## to Foundation (SIM-200 measured ~170 days with the old rate), about 11% of it at comprehension 10.
func test_lv3_days_fit_within_realm() -> void:
	var c := _fighter(1)
	c.attributes["comprehension"] = 10
	var d := data()
	for id in ["stone_skin", "iron_fist", "wind_step"]:
		c.techniques[id] = {"level": 1, "xp": 0.0}
		var days := Techniques.days_to_level(c, d, id, 3)
		assert_true(days > 0 and days <= 128, "%s Lv1->3 in %d days" % [id, days])
	assert_true(Techniques.days_to_level(c, d, "stone_skin", 3) <= 60)


## SIM-259: the card's short form keeps the action, and the sim reads both forms.
func test_short_form_names_the_practise() -> void:
	var c := _fighter(1)
	var d := data()
	var short := Guidance.short_hint(Guidance.art_lag_hint(c, d), d)
	assert_eq(short, "Practise Stone Skin Tempering (Lv 1/3)")
	assert_true(short.length() <= Guidance.SHORT_HINT_CHARS + 2, short)
	var FH := load("res://tests/sim/first_hour.gd")
	assert_eq(FH.art_lag_art_name(short), "Stone Skin Tempering")
	assert_eq(FH.art_lag_art_name(Guidance.art_lag_hint(c, d)), "Stone Skin Tempering")
	assert_true(FH._is_practise_line(short))
