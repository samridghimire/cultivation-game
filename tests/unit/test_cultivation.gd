extends TestCase


func test_new_character_is_mortal() -> void:
	var c := new_character()
	assert_eq(c.realm_index, 0)
	assert_eq(c.stage, 0)
	assert_eq(c.qi, 0.0)


func test_cultivating_gathers_qi() -> void:
	var c := new_character()
	var result := Cultivation.cultivate(c, data(), 10)
	assert_gt(result["qi_gained"], 0.0)
	assert_almost_eq(c.qi, result["qi_gained"])


func test_qi_per_day_scales_with_density() -> void:
	var c := new_character()
	var base := Cultivation.qi_per_day(c, data(), 1.0)
	assert_almost_eq(Cultivation.qi_per_day(c, data(), 2.0), base * 2.0)


func test_stages_advance_automatically_within_a_realm() -> void:
	var c := new_character()
	c.realm_index = 1  # Qi Refining, 1st layer
	var needed := data().realms[1].qi_required(0)
	var result := Cultivation.add_qi(c, data(), needed + 1.0)
	assert_eq(c.stage, 1)
	assert_eq(result["stages_gained"], 1)
	assert_almost_eq(c.qi, 1.0)


func test_qi_caps_at_bottleneck() -> void:
	var c := new_character()
	var cap := data().realms[0].qi_required(0)
	var result := Cultivation.add_qi(c, data(), cap * 10.0)
	assert_almost_eq(c.qi, cap)
	assert_almost_eq(result["qi_gained"], cap)
	assert_true(result["at_bottleneck"])
	assert_true(Cultivation.can_attempt_breakthrough(c, data()))


func test_cannot_break_through_before_bottleneck() -> void:
	var c := new_character()
	var result := Cultivation.attempt_breakthrough(c, data(), seeded_rng())
	assert_false(result["attempted"])
	assert_eq(c.realm_index, 0)


func test_successful_breakthrough_enters_next_realm() -> void:
	var c := new_character()
	Cultivation.add_qi(c, data(), 1e9)
	c.breakthrough_bonus = 1.0  # guarantees success (chance clamps to 0.99)
	var rng := seeded_rng()
	var result := {}
	for i in 20:  # 0.99 per try; effectively certain
		result = Cultivation.attempt_breakthrough(c, data(), rng)
		if result["success"]:
			break
		c.breakthrough_bonus = 1.0
		Cultivation.add_qi(c, data(), 1e9)
	assert_true(result["success"])
	assert_eq(c.realm_index, 1)
	assert_eq(c.stage, 0)
	assert_eq(c.qi, 0.0)
	assert_eq(c.breakthrough_bonus, 0.0)


func test_breakthrough_clears_pace_marks() -> void:
	# SIM-206 review: the old realm's qi marks would inflate the new realm's recent pace (10 qi/day vs ~1 at Foundation).
	var c := new_character()
	c.qi_pace_marks = [[0, 0.0], [30, 300.0]]
	var rng := seeded_rng()
	var result := {}
	for i in 20:  # 0.99 per try, as in test_successful_breakthrough_enters_next_realm
		c.breakthrough_bonus = 1.0
		Cultivation.add_qi(c, data(), 1e9)
		result = Cultivation.attempt_breakthrough(c, data(), rng)
		if result["success"]:
			break
		assert_eq(c.qi_pace_marks.size(), 2)  # a failed attempt keeps the realm and its marks
	assert_true(result["success"])
	assert_true(c.qi_pace_marks.is_empty(), str(c.qi_pace_marks))
	assert_almost_eq(Cultivation.recent_qi_per_day(c, 200), -1.0)


func test_failed_breakthrough_loses_qi() -> void:
	var c := new_character()
	c.realm_index = 1
	c.stage = data().realms[1].stage_count() - 1
	Cultivation.add_qi(c, data(), 1e12)
	var before := c.qi
	c.breakthrough_bonus = -5.0  # forces minimum chance (1%)
	var rng := seeded_rng()
	var result := Cultivation.attempt_breakthrough(c, data(), rng)
	while result["success"]:  # astronomically unlikely, but stay deterministic-safe
		c.realm_index = 1
		Cultivation.add_qi(c, data(), 1e12)
		before = c.qi
		c.breakthrough_bonus = -5.0
		result = Cultivation.attempt_breakthrough(c, data(), rng)
	assert_eq(c.realm_index, 1)
	assert_almost_eq(c.qi, before * (1.0 - data().realms[2].failure_qi_loss), 0.01)


func test_cannot_break_through_past_final_realm() -> void:
	var c := new_character()
	c.realm_index = data().realms.size() - 1
	c.stage = data().realms[c.realm_index].stage_count() - 1
	Cultivation.add_qi(c, data(), 1e15)
	assert_false(Cultivation.can_attempt_breakthrough(c, data()))


func test_lifespan_grows_with_realm() -> void:
	var c := new_character()
	var mortal := Cultivation.lifespan_years(c, data())
	c.realm_index = 2
	assert_gt(Cultivation.lifespan_years(c, data()), mortal)


func test_expected_realm_years_counts_stages_and_failed_attempts() -> void:
	var realm: RealmDef = data().realms[2]
	var next: RealmDef = data().realms[3]
	var qi := 0.0
	for stage in realm.stage_count():
		qi += realm.qi_required(stage)
	var failures := (1.0 - next.breakthrough_chance) / next.breakthrough_chance
	qi += failures * realm.qi_required(realm.stage_count() - 1) * next.failure_qi_loss
	var expected := qi / realm.base_qi_per_day / Calendar.DAYS_PER_YEAR
	assert_almost_eq(Cultivation.expected_realm_years(data(), 2), expected, 0.001)
	assert_almost_eq(Cultivation.expected_realm_years(data(), 2, 2.0), expected / 2.0, 0.001)


func test_expected_realm_years_final_realm_has_no_breakthrough() -> void:
	var last := data().realms.size() - 1
	var realm: RealmDef = data().realms[last]
	var qi := 0.0
	for stage in realm.stage_count():
		qi += realm.qi_required(stage)
	assert_almost_eq(Cultivation.expected_realm_years(data(), last), qi / realm.base_qi_per_day / Calendar.DAYS_PER_YEAR, 0.001)


func test_days_to_bottleneck_matches_hand_computation() -> void:
	var c := new_character()
	var realm: RealmDef = data().realms[0]
	var per_day := Cultivation.qi_per_day(c, data())
	var remaining := 0.0
	for stage in realm.stage_count():
		remaining += realm.qi_required(stage)
	assert_eq(Cultivation.days_to_bottleneck(c, data()), ceili(remaining / per_day - 0.000001))
	c.qi = 0.0
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	assert_eq(Cultivation.days_to_bottleneck(c, data()), 0)


func test_days_to_bottleneck_without_qi_rate_is_minus_one() -> void:
	var c := new_character()
	c.spiritual_roots = {}
	assert_eq(Cultivation.days_to_bottleneck(c, data()), -1)


func _old_chance(c: CharacterData) -> float:
	var next: RealmDef = data().realms[c.realm_index + 1]
	return clampf(next.breakthrough_chance + float(SpiritualRoots.grade_for(c.spiritual_roots, data()).get("breakthrough_mod", 0.0)) + c.breakthrough_bonus + (c.attribute("fortune") - 10) * 0.01 + Bloodlines.bonus(c, data(), "breakthrough") + Dao.breakthrough_bonus(c, data()), 0.01, 0.99)


func test_chance_breakdown_sums_to_chance() -> void:
	var c := new_character()
	c.realm_index = 1
	c.attributes["fortune"] = 14
	c.breakthrough_bonus = 0.25
	c.breakthrough_pill = "foundation_establishment"
	var terms := Cultivation.chance_breakdown(c, data())
	assert_true(String(terms[0]["label"]).begins_with("Base") or float(terms[0]["value"]) >= float(terms[-1]["value"]))
	var sum := 0.0
	for term in terms:
		assert_false(is_zero_approx(float(term["value"])))
		sum += float(term["value"])
	assert_almost_eq(clampf(sum, 0.01, 0.99), Cultivation.breakthrough_chance(c, data()), 0.0001)
	assert_true(terms.any(func(t: Dictionary) -> bool: return String(t["label"]) == "Fortune 14"))
	assert_true(terms.any(func(t: Dictionary) -> bool: return String(t["label"]).contains("Pill")))


func test_breakthrough_chance_matches_old_formula() -> void:
	for i in 3:
		var c := new_character(100 + i)
		c.realm_index = i
		c.attributes["fortune"] = 6 + i * 6
		c.breakthrough_bonus = [0.0, 0.25, 5.0][i]
		assert_almost_eq(Cultivation.breakthrough_chance(c, data()), _old_chance(c), 0.0001)


func test_low_fortune_is_a_negative_term_and_final_realm_is_empty() -> void:
	var c := new_character()
	c.attributes["fortune"] = 7
	var terms := Cultivation.chance_breakdown(c, data())
	var fortune := terms.filter(func(t: Dictionary) -> bool: return String(t["label"]) == "Fortune 7")
	assert_eq(fortune.size(), 1)
	assert_almost_eq(float(fortune[0]["value"]), -0.03, 0.0001)
	c.realm_index = data().realms.size() - 1
	assert_eq(Cultivation.chance_breakdown(c, data()).size(), 0)
	assert_eq(Cultivation.breakthrough_chance(c, data()), 0.0)


func test_preview_matches_real_cultivation_and_is_pure() -> void:
	var c := new_character()
	c.realm_index = 1
	c.stage = 2
	for days in [30, 360]:
		var before := c.to_dict()
		var p := Cultivation.preview(c, data(), days, 1.5)
		assert_eq(c.to_dict(), before)
		var copy := CharacterData.from_dict(c.to_dict())
		var capped: int = mini(days, maxi(Cultivation.days_to_bottleneck(copy, data(), 1.5), 1))
		var real := Cultivation.cultivate(copy, data(), capped, 1.5)
		assert_eq(p["days"], capped)
		assert_eq(p["qi_gain"], int(real["qi_gained"]))
		assert_eq(p["stages_gained"], real["stages_gained"])
		assert_eq(p["realm_label"], Cultivation.realm_label(copy, data()))


func test_preview_caps_days_at_the_bottleneck() -> void:
	var c := new_character()
	c.realm_index = 1
	var needed := Cultivation.days_to_bottleneck(c, data(), 1.0)
	var p := Cultivation.preview(c, data(), needed + 500, 1.0)
	assert_eq(p["days"], needed)
	assert_true(p["stops_at_bottleneck"])


func test_preview_at_bottleneck_is_empty() -> void:
	var c := new_character()
	var realm: RealmDef = data().realms[0]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	var p := Cultivation.preview(c, data(), 30, 1.0)
	assert_eq(p["days"], 0)
	assert_eq(p["qi_gain"], 0)


## CULT-001: days to the next stage and progress text.
func test_days_to_next_stage_matches_hand_calculation() -> void:
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	c.qi = 10.0
	for density in [1.0, 2.5]:
		var per_day := Cultivation.qi_per_day(c, data(), density)
		var expected := maxi(1, ceili((data().realms[1].qi_required(0) - 10.0) / per_day - 0.000001))
		assert_eq(Cultivation.days_to_next_stage(c, data(), density), expected)
	assert_true(Cultivation.days_to_next_stage(c, data(), 2.5) < Cultivation.days_to_next_stage(c, data(), 1.0))


func test_days_to_next_stage_is_minus_one_at_bottleneck() -> void:
	var c := new_character()
	c.realm_index = 1
	c.stage = data().realms[1].stage_count() - 1
	c.qi = data().realms[1].qi_required(c.stage)
	assert_eq(Cultivation.days_to_next_stage(c, data()), -1)
	assert_true(Cultivation.progress_text(c, data()).begins_with("ready to break through to "))


func test_progress_text_names_the_next_stage() -> void:
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	c.qi = 12.0
	var text := Cultivation.progress_text(c, data())
	assert_true(text.begins_with("12/"))
	assert_true(text.ends_with("qi to the 2nd Layer"))
	for bad in ["%", "{"]:
		assert_false(text.contains(bad))
	c.stage = data().realms[1].stage_count() - 1
	c.qi = 1.0
	assert_true(Cultivation.progress_text(c, data()).ends_with("qi to the bottleneck"))


func _bottleneck_character() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = data().realms[1].stage_count() - 1
	c.qi = data().realms[1].qi_required(c.stage)
	return c


func test_failure_lessons_add_no_term_at_zero_failures() -> void:
	var c := _bottleneck_character()
	for term in Cultivation.chance_breakdown(c, data()):
		assert_false(String(term["label"]).begins_with("Lessons"))


func test_each_failure_adds_the_bonus_and_it_caps() -> void:
	var c := _bottleneck_character()
	var base := Cultivation.breakthrough_chance(c, data())
	c.breakthrough_failures = 1
	assert_almost_eq(Cultivation.breakthrough_chance(c, data()), base + 0.03, 0.0001)
	var labels: Array[String] = []
	for term in Cultivation.chance_breakdown(c, data()):
		labels.append(String(term["label"]))
	assert_true(labels.has("Lessons of 1 failed attempt"))
	c.breakthrough_failures = 4
	assert_almost_eq(Cultivation.breakthrough_chance(c, data()), base + 0.09, 0.0001)


func test_failed_attempt_counts_and_success_resets() -> void:
	var c := _bottleneck_character()
	var rng := seeded_rng()
	var tries := 0
	while tries < 200:
		c.qi = data().realms[1].qi_required(c.stage)
		var before := c.breakthrough_failures
		var result := Cultivation.attempt_breakthrough(c, data(), rng)
		tries += 1
		if result["success"]:
			assert_eq(c.breakthrough_failures, 0)
			return
		assert_eq(c.breakthrough_failures, before + 1)
	assert_true(false, "never succeeded")


func test_breakthrough_failures_round_trip() -> void:
	var c := new_character()
	c.breakthrough_failures = 3
	assert_eq(CharacterData.from_dict(c.to_dict()).breakthrough_failures, 3)
	var d := c.to_dict()
	d.erase("breakthrough_failures")
	assert_eq(CharacterData.from_dict(d).breakthrough_failures, 0)


func test_qi_to_bottleneck() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	c.qi = 0.0
	var total := 0.0
	for stage in d.realms[1].stage_count():
		total += d.realms[1].qi_required(stage)
	assert_eq(Cultivation.qi_to_bottleneck(c, d), total)
	c.stage = d.realms[1].stage_count() - 1
	c.qi = d.realms[1].qi_required(c.stage)
	assert_eq(Cultivation.qi_to_bottleneck(c, d), 0.0)


func _chance_with_roots(roots: Dictionary) -> float:
	var c := new_character()
	c.realm_index = 1
	c.attributes["fortune"] = 10
	c.spiritual_roots = roots
	return Cultivation.breakthrough_chance(c, data())


func test_root_grade_shifts_breakthrough_chance() -> void:
	var human := _chance_with_roots({"metal": 50, "wood": 50, "water": 50})
	var pseudo := _chance_with_roots({"metal": 50, "wood": 50, "water": 50, "fire": 50, "earth": 50})
	var heaven := _chance_with_roots({"metal": 50})
	assert_almost_eq(human - pseudo, 0.10, 0.0001)
	assert_almost_eq(heaven - human, 0.10, 0.0001)
	var c := new_character()
	c.realm_index = 1
	c.spiritual_roots = {"metal": 50, "wood": 50, "water": 50}
	assert_false(Cultivation.chance_breakdown(c, data()).any(func(t: Dictionary) -> bool: return String(t["label"]) == "Human Root"))
	c.spiritual_roots = {"metal": 50, "wood": 50, "water": 50, "fire": 50, "earth": 50}
	var terms := Cultivation.chance_breakdown(c, data()).filter(func(t: Dictionary) -> bool: return String(t["label"]) == "Pseudo Root")
	assert_eq(terms.size(), 1)
	assert_almost_eq(float(terms[0]["value"]), -0.10, 0.0001)
	c.spiritual_roots = {}
	assert_almost_eq(Cultivation.breakthrough_chance(c, data()), clampf(data().realms[2].breakthrough_chance + (c.attribute("fortune") - 10) * 0.01, 0.01, 0.99), 0.0001)


func test_root_grade_chance_stays_clamped() -> void:
	var c := new_character()
	c.realm_index = 1
	c.spiritual_roots = {"metal": 50}
	c.breakthrough_bonus = 5.0
	assert_almost_eq(Cultivation.breakthrough_chance(c, data()), 0.99, 0.0001)
	c.breakthrough_bonus = -5.0
	assert_almost_eq(Cultivation.breakthrough_chance(c, data()), 0.01, 0.0001)


## LIFE-003: years to the next realm at the current pace.
func test_years_to_next_realm_grows_when_rate_halves() -> void:
	var c := new_character()
	c.realm_index = 1
	var d := data()
	var base := Cultivation.years_to_next_realm(c, d, 1.0)
	assert_gt(base, 0.0)
	assert_gt(Cultivation.years_to_next_realm(c, d, 0.5), base * 1.9)


func test_years_to_next_realm_is_minus_one_at_top_realm() -> void:
	var c := new_character()
	c.realm_index = data().realms.size() - 1
	assert_almost_eq(Cultivation.years_to_next_realm(c, data()), -1.0)


func test_pace_line_for_pseudo_root_and_not_heavenly() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = d.realms[1].stage_count() - 2
	c.spiritual_roots = {"fire": 20, "water": 20, "wood": 20, "metal": 20, "earth": 20}
	c.age_days = (Cultivation.lifespan_years(c, d) - 3) * Calendar.DAYS_PER_YEAR
	assert_true(Cultivation.outlives_lifespan(c, d))
	var line := Guidance.lifespan_pace_hint(c, d)
	assert_true(line.begins_with("At this pace you die before"), line)
	assert_true(line.length() <= 84, line)
	var h := new_character()
	h.realm_index = 1
	h.stage = d.realms[1].stage_count() - 2
	h.spiritual_roots = {"fire": 100}
	h.age_days = 0
	assert_false(Cultivation.outlives_lifespan(h, d))
	assert_eq(Guidance.lifespan_pace_hint(h, d), "")


## LIFE-004: the pace estimate assumes the best region the player can cultivate in (here or the abode's).
func test_pace_density_uses_abode_region_when_richer() -> void:
	var d := data()
	var c := new_character()
	assert_almost_eq(Cultivation.pace_density(c, d, "qingshi_village"), 1.0)
	assert_eq(Cultivation.pace_region(c, d, "qingshi_village"), "")
	c.abode = "waterfall_cave"
	assert_almost_eq(Cultivation.pace_density(c, d, "qingshi_village"), 1.5)
	assert_eq(Cultivation.pace_region(c, d, "qingshi_village"), "misty_forest")
	assert_eq(Cultivation.pace_region(c, d, "misty_forest"), "")
	assert_almost_eq(Cultivation.pace_density(c, d, "azure_peak"), 2.5)
	assert_eq(Cultivation.pace_region(c, d, "azure_peak"), "")


## SIM-096: a Qi Refining disciple at Azure Peak (x2.5) is never pointed at Myriad Peaks Ridge (x4.0): the road is
## closed before Core Formation, and `pace_region` only ever names the abode's region. Intended: a sect disciple stays near the hall.
func test_pace_region_never_names_the_closed_ridge_for_qi_refining() -> void:
	var d := data()
	var c := new_character()
	c.spiritual_roots = {"metal": 81, "fire": 75, "earth": 41, "water": 32, "wood": 26}  # SIM-092 seed 4
	c.realm_index = d.realm_index_of("qi_refining")
	c.stage = 4
	assert_true(Exploration.qi_density(d, "myriad_peaks_ridge") > Exploration.qi_density(d, "azure_peak"))
	assert_false(Exploration.check_travel(c, d, "azure_peak", "myriad_peaks_ridge")["ok"])
	assert_eq(Cultivation.pace_region(c, d, "azure_peak"), "")
	assert_almost_eq(Cultivation.pace_density(c, d, "azure_peak"), 2.5)
	c.realm_index = d.realm_index_of("core_formation")
	assert_true(Exploration.check_travel(c, d, "azure_peak", "myriad_peaks_ridge")["ok"])


func test_pace_hint_matches_sheet_helper_with_abode() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = d.realms[1].stage_count() - 2
	c.spiritual_roots = {"fire": 20, "water": 20, "wood": 20, "metal": 20, "earth": 20}
	c.age_days = (Cultivation.lifespan_years(c, d) - 3) * Calendar.DAYS_PER_YEAR
	var thin := Cultivation.years_to_next_realm(c, d, Cultivation.pace_density(c, d, "qingshi_village"))
	c.abode = "waterfall_cave"
	var rich := Cultivation.years_to_next_realm(c, d, Cultivation.pace_density(c, d, "qingshi_village"))
	assert_true(rich < thin)
	var line := Guidance.lifespan_pace_hint(c, d, 1.0, "qingshi_village")
	if line != "":
		assert_true(line.contains("~%d yrs" % ceili(rich)), line)
	c.abode = ""
	assert_true(Guidance.lifespan_pace_hint(c, d, 1.0, "qingshi_village").contains("~%d yrs" % ceili(thin)))


func test_pace_numbers_and_line_length_over_every_realm() -> void:
	var d := data()
	for i in d.realms.size() - 1:
		var c := new_character()
		c.realm_index = i
		c.stage = 1
		c.abode = "waterfall_cave"
		c.age_days = (Cultivation.lifespan_years(c, d) - 1) * Calendar.DAYS_PER_YEAR
		var pd := Cultivation.pace_density(c, d, "qingshi_village")
		assert_true(Cultivation.years_to_next_realm(c, d, pd) >= -1.0)
		assert_true(Guidance.lifespan_pace_hint(c, d, 1.0, "qingshi_village").length() <= 84)
	var last := new_character()
	last.realm_index = d.realms.size() - 1
	assert_almost_eq(Cultivation.years_to_next_realm(last, d, Cultivation.pace_density(last, d, "qingshi_village")), -1.0)
	assert_eq(Guidance.lifespan_pace_hint(last, d, 1.0, "qingshi_village"), "")


## LIFE-005: a near-dead thin-rooted character whose pace line fires.
func _dying(region_stage: int = 2) -> CharacterData:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = d.realms[1].stage_count() - region_stage
	c.spiritual_roots = {"fire": 20, "water": 20, "wood": 20, "metal": 20, "earth": 20}
	c.age_days = (Cultivation.lifespan_years(c, d) - 3) * Calendar.DAYS_PER_YEAR
	return c


func test_remedy_empty_when_pace_line_silent() -> void:
	var d := data()
	var h := _dying()
	h.spiritual_roots = {"fire": 100}
	h.age_days = 0
	assert_eq(Guidance.lifespan_remedy(h, d, "qingshi_village"), "")


func test_remedy_nothing_fits() -> void:
	var d := data()
	var c := _dying()
	c.alignment = 0
	var line := Guidance.lifespan_remedy(c, d, "qingshi_village")
	assert_false(line.begins_with("Eat"), line)
	assert_true(line.length() <= 84, line)


func test_remedy_pill_branch() -> void:
	var d := data()
	var c := _dying()
	# unreachable region lines are not an issue: force every earlier branch off by checking the helper directly
	c.add_item("longevity_pill", 1)
	assert_eq(Guidance._remedy_pill(c, d), "Eat your Longevity Pill: +20 yrs")


func test_remedy_practise_branch() -> void:
	var d := data()
	var c := _dying()
	c.techniques["stone_skin"] = {"level": 2, "xp": 0.0}
	assert_eq(Guidance._remedy_practise(c, d), "Practise Stone Skin Tempering: +1 yr per level")
	c.techniques["stone_skin"] = {"level": 10, "xp": 0.0}
	assert_eq(Guidance._remedy_practise(c, d), "")


func test_remedy_manual_branch_needs_stones_and_reach() -> void:
	var d := data()
	var c := _dying()
	var found := false
	for r: String in d.regions:
		c.add_item("spirit_stone", 100000)
		var line := Guidance._remedy_manual(c, d, r, {})
		if line != "":
			found = true
			assert_true(line.begins_with("Buy "), line)
			assert_true(line.length() <= 84, line)
			c.inventory.erase("spirit_stone")
			assert_eq(Guidance._remedy_manual(c, d, r, {}), "")
		c.inventory.erase("spirit_stone")
	assert_true(found, "some region sells a lifespan manual within 2 days")


func test_remedy_region_branch_and_first_match_order() -> void:
	var d := data()
	var c := _dying(2)
	var line := Guidance._remedy_region(c, d, "qingshi_village")
	if line != "":
		assert_true(line.begins_with("Cultivate in "), line)
		c.add_item("longevity_pill", 1)
		assert_eq(Guidance.lifespan_remedy(c, d, "qingshi_village"), line)
	c.techniques["stone_skin"] = {"level": 1, "xp": 0.0}
	c.add_item("longevity_pill", 1)
	var full := Guidance.lifespan_remedy(c, d, "qingshi_village")
	assert_true(full.begins_with("Cultivate in ") or full.begins_with("Practise "), full)


func test_remedy_line_length_over_every_realm_and_region() -> void:
	var d := data()
	for i in d.realms.size() - 1:
		for r: String in d.regions:
			var c := _dying()
			c.realm_index = i
			c.stage = 1
			c.age_days = (Cultivation.lifespan_years(c, d) - 1) * Calendar.DAYS_PER_YEAR
			c.add_item("spirit_stone", 500)
			assert_true(Guidance.lifespan_remedy(c, d, r).length() <= 84, "%d %s" % [i, r])


func _fail_attempts(realm_index: int, n: int) -> Dictionary:
	var d := data()
	var rng := seeded_rng(7)
	var injured := 0
	var qi_ok := true
	for i in n:
		var c := new_character(i + 1)
		c.realm_index = realm_index
		c.stage = d.realms[realm_index].stage_count() - 1
		c.qi = d.realms[realm_index].qi_required(c.stage)
		c.breakthrough_bonus = -5.0  # minimum chance, so almost every attempt fails
		var before := c.qi
		var r := Cultivation.attempt_breakthrough(c, d, rng)
		if r["success"]:
			continue
		if not c.injuries.is_empty():
			injured += 1
		if absf(c.qi - before * (1.0 - d.realms[realm_index + 1].failure_qi_loss)) > 0.01:
			qi_ok = false
	return {"injured": injured, "qi_ok": qi_ok}


func test_mortal_gate_forgives_failures() -> void:
	assert_almost_eq(data().realms[1].failure_qi_loss, 0.15)
	var r := _fail_attempts(0, 50)
	assert_eq(r["injured"], 0)
	assert_true(r["qi_ok"])


func test_foundation_gate_still_injures() -> void:
	var r := _fail_attempts(1, 50)
	assert_gt(r["injured"], 0)
	assert_true(r["qi_ok"])


func test_failure_injury_chance_validation() -> void:
	var d := GameData.load_from_dir()
	d.realms[1].failure_injury_chance = 1.5
	d.load_errors.clear()
	d._validate()
	var found := false
	for e: String in d.load_errors:
		if e.contains("failure_injury_chance"):
			found = true
	assert_true(found)


func test_qi_earned_total_counts_gains_not_losses() -> void:
	# SIM-206
	var c := new_character()
	Cultivation.add_qi(c, data(), 10.0)
	assert_almost_eq(c.qi_earned_total, 10.0)
	Cultivation.add_qi(c, data(), 100000.0)  # across stage-ups
	assert_almost_eq(c.qi_earned_total, 100010.0)
	Cultivation.add_qi(c, data(), -50.0)
	assert_almost_eq(c.qi_earned_total, 100010.0)


func test_pace_marks_and_recent_rate() -> void:
	# SIM-206
	var c := new_character()
	assert_almost_eq(Cultivation.recent_qi_per_day(c, 100), -1.0)
	c.qi_earned_total = 0.0
	Cultivation.note_pace_mark(c, 100)
	Cultivation.note_pace_mark(c, 120)  # under 30 days: no new mark
	assert_eq(c.qi_pace_marks.size(), 1)
	c.qi_earned_total = 400.0
	assert_almost_eq(Cultivation.recent_qi_per_day(c, 150), -1.0)  # only 50 days of history
	assert_almost_eq(Cultivation.recent_qi_per_day(c, 160), 400.0 / 60.0)
	for day in [135, 170, 205, 240]:
		Cultivation.note_pace_mark(c, day)
	assert_eq(c.qi_pace_marks.size(), 4)
	assert_eq(int((c.qi_pace_marks[0] as Array)[0]), 135)


func test_years_to_next_realm_recent() -> void:
	# SIM-206
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = d.realms[1].stage_count() - 2
	assert_almost_eq(Cultivation.years_to_next_realm_recent(c, d, 100), -1.0)
	c.qi_pace_marks = [[0, 0.0]]
	c.qi_earned_total = 6000.0
	var expected := Cultivation.qi_to_next_realm(c, d) / 100.0 / Calendar.DAYS_PER_YEAR
	assert_almost_eq(Cultivation.years_to_next_realm_recent(c, d, 60), expected, 0.01)


func test_pace_fields_round_trip_and_old_saves() -> void:
	# SIM-206
	var c := new_character()
	c.qi_earned_total = 123.5
	c.qi_pace_marks = [[10, 5.0], [40, 60.0]]
	var back := CharacterData.from_dict(c.to_dict())
	assert_almost_eq(back.qi_earned_total, 123.5)
	assert_eq(back.qi_pace_marks.size(), 2)
	var d := c.to_dict()
	d.erase("qi_earned_total")
	d.erase("qi_pace_marks")
	var old := CharacterData.from_dict(d)
	assert_almost_eq(old.qi_earned_total, 0.0)
	assert_true(old.qi_pace_marks.is_empty())


func test_days_to_next_stage_recent() -> void:
	# SIM-212
	var c := new_character()
	assert_eq(Cultivation.days_to_next_stage_recent(c, data(), 100), -1, "no marks")
	c.qi_pace_marks = [[100, 0.0]]
	c.qi_earned_total = 600.0
	var need: float = data().realms[c.realm_index].qi_required(c.stage) - c.qi
	assert_eq(Cultivation.days_to_next_stage_recent(c, data(), 160), maxi(1, ceili(need / 10.0 - 0.000001)))  # 600 qi / 60 days
	c.stage = data().realms[c.realm_index].stage_count() - 1
	c.qi = Cultivation.qi_required(c, data())
	assert_eq(Cultivation.days_to_next_stage_recent(c, data(), 160), -1, "bottleneck")


## SIM-257: the warning uses the recent real pace (like the sheet's line), so a slow nominal rate no longer cries wolf.
func test_lifespan_warning_uses_recent_pace_like_the_sheet() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.spiritual_roots = {"fire": 20, "water": 20, "wood": 20, "metal": 20, "earth": 20}
	c.age_days = 18 * Calendar.DAYS_PER_YEAR
	var nominal := Cultivation.years_to_next_realm(c, d)
	assert_true(nominal > float(Cultivation.years_left(c, d)), "nominal pace is too slow")
	assert_true(Guidance.lifespan_pace_hint(c, d).begins_with("At this pace"))
	# 150 days ago the player had 0 qi earned; since then a fast real pace.
	c.qi_pace_marks = [[0, 0.0]]
	c.qi_earned_total = Cultivation.qi_to_next_realm(c, d) / 10.0 * 150.0 / Calendar.DAYS_PER_YEAR * 1.0
	var recent := Cultivation.years_to_next_realm_recent(c, d, 150)
	assert_true(recent >= 0.0 and recent < float(Cultivation.years_left(c, d)), "recent %f" % recent)
	assert_eq(Guidance.lifespan_pace_hint(c, d, 1.0, "", 150), "")
	assert_eq(Guidance.lifespan_remedy(c, d, "qingshi_village", {}, 150), "")
	# Truly too few years left: still warns at the recent pace.
	c.age_days = (Cultivation.lifespan_years(c, d) - 1) * Calendar.DAYS_PER_YEAR
	var line := Guidance.lifespan_pace_hint(c, d, 1.0, "", 150)
	assert_true(line.begins_with("At this pace you die before"), line)


## SIM-260: no warning in the first months of a realm (under 120 days of pace history) or at a standstill (no recent qi); with history and a slow pace it shows.
func test_lifespan_warning_gated_by_history_and_standstill() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.spiritual_roots = {"fire": 20, "water": 20, "wood": 20, "metal": 20, "earth": 20}
	c.age_days = 18 * Calendar.DAYS_PER_YEAR
	assert_true(Guidance.lifespan_pace_hint(c, d).begins_with("At this pace"), "without `today` the nominal rule stands")
	assert_eq(Guidance.lifespan_pace_hint(c, d, 1.0, "", 500), "", "no marks: no history yet")
	c.qi_pace_marks = [[400, 0.0]]
	assert_eq(Guidance.lifespan_pace_hint(c, d, 1.0, "", 500), "", "only 100 days of history")
	c.qi_pace_marks = [[300, 0.0]]
	assert_eq(Guidance.lifespan_pace_hint(c, d, 1.0, "", 500), "", "200 days of history but no qi gained: a standstill")
	c.qi_earned_total = 1.0  # a trickle: genuinely too slow
	assert_true(Guidance.lifespan_pace_hint(c, d, 1.0, "", 500).begins_with("At this pace you die before"))
