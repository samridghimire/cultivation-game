extends TestCase
## END-001: Ascension at the Peak of the final realm ends the game.


func _tt_peak(c: CharacterData, d: GameData) -> CharacterData:
	c.realm_index = d.realms.size() - 1
	c.stage = d.realms[c.realm_index].stage_count() - 1
	c.qi = d.realms[c.realm_index].qi_required(c.stage)
	return c


## Weak waves so the trial is survivable; `chance` is the roll.
func _easy_data(chance: float, strength: float = 0.001) -> GameData:
	var d := GameData.load_from_dir()
	d.ascension = {"waves": 2, "strength": strength, "growth": 1.0, "variance": 0.0, "chance": chance}
	return d


func test_ascension_data_is_valid() -> void:
	assert_false(data().ascension.is_empty())
	assert_true(data().load_errors.is_empty())


func test_can_attempt_only_at_final_peak_with_full_qi() -> void:
	var d := data()
	var c := _tt_peak(CharacterFactory.create("Asc", d, seeded_rng()), d)
	assert_true(Cultivation.can_attempt_ascension(c, d))
	c.qi = 0.0
	assert_false(Cultivation.can_attempt_ascension(c, d), "qi short")
	c = _tt_peak(c, d)
	c.stage -= 1
	assert_false(Cultivation.can_attempt_ascension(c, d), "one stage lower")
	c = _tt_peak(c, d)
	c.ascended = true
	assert_false(Cultivation.can_attempt_ascension(c, d), "already ascended")


func test_chance_has_base_and_fortune_terms() -> void:
	var d := data()
	var c := _tt_peak(CharacterFactory.create("Asc", d, seeded_rng()), d)
	c.attributes["fortune"] = 20
	var labels: Array[String] = []
	for term in Cultivation.ascension_breakdown(c, d):
		labels.append(String(term["label"]))
	assert_true(labels.has("Base (Ascension)"))
	assert_true(labels.has("Fortune 20"))
	assert_almost_eq(Cultivation.ascension_chance(c, d), float(d.ascension["chance"]) + 0.10 + _root_term(c, d), 0.0001)
	assert_eq(Cultivation.breakthrough_chance(c, d), 0.0, "normal breakthrough unchanged in the final realm")


func _root_term(c: CharacterData, d: GameData) -> float:
	return float(SpiritualRoots.grade_for(c.spiritual_roots, d).get("breakthrough_mod", 0.0))


func test_waves_failed_is_death() -> void:
	var d := _easy_data(0.99, 1000.0)
	var c := _tt_peak(CharacterFactory.create("Asc", d, seeded_rng()), d)
	var result := Cultivation.attempt_ascension(c, d, seeded_rng())
	assert_true(result["attempted"])
	assert_true(result["died"])
	assert_false(result["success"])
	assert_false(c.ascended)


func test_failed_roll_costs_qi_not_life() -> void:
	var d := _easy_data(0.01)
	var failed := false
	for i in 40:
		var c := _tt_peak(CharacterFactory.create("Asc", d, seeded_rng(i)), d)
		c.attributes["fortune"] = 1
		var qi := c.qi
		var result := Cultivation.attempt_ascension(c, d, seeded_rng(i))
		if not result["success"]:
			failed = true
			assert_false(result["died"])
			assert_false(c.ascended)
			assert_eq(c.breakthrough_failures, 1)
			assert_true(c.qi < qi, "qi lost")
			break
	assert_true(failed, "some seed fails the roll")


func test_success_marks_ascended() -> void:
	var d := _easy_data(0.99)
	var c := _tt_peak(CharacterFactory.create("Asc", d, seeded_rng()), d)
	c.attributes["fortune"] = 30
	var result := Cultivation.attempt_ascension(c, d, seeded_rng(3))
	assert_true(result["success"])
	assert_true(c.ascended)


func test_summary_for_rogue_without_clan() -> void:
	var d := data()
	var c := _tt_peak(CharacterFactory.create("Lone Asc", d, seeded_rng()), d)
	c.alignment = -80
	var s := Epilogue.summary(c, d)
	assert_eq(s["name"], "Lone Asc")
	assert_eq(s["sect_name"], "")
	assert_eq(s["clan_name"], "")
	assert_eq(s["path"], "demonic")
	assert_eq(s["children_count"], 0)
	assert_eq(s["spouse_name"], "")
	assert_eq(s["realm_name"], Cultivation.realm_label(c, d))


func test_summary_for_sect_member_with_clan_and_children() -> void:
	var d := data()
	var c := _tt_peak(CharacterFactory.create("Elder Asc", d, seeded_rng()), d)
	var sect_id := String(d.sects.keys()[0])
	c.sect = {"id": sect_id, "rank": 0}
	c.alignment = 90
	var kid_a := CharacterFactory.create("KidA", d, seeded_rng(1))
	var kid_b := CharacterFactory.create("KidB", d, seeded_rng(2))
	kid_a.id = "kid_a"
	kid_b.id = "kid_b"
	c.children = ["kid_a", "kid_b"]
	var deed_ids: Array = d.deeds.keys()
	c.deed_days = {deed_ids[0]: 10, deed_ids[1]: 50}
	var s := Epilogue.summary(c, d, {"kid_a": kid_a, "kid_b": kid_b}, ClanData.new())
	assert_eq(s["sect_name"], (d.sects[sect_id] as SectDef).name)
	assert_eq(s["path"], "righteous")
	assert_eq(s["children_count"], 2)
	assert_eq(s["descendants_count"], 2)
	assert_eq(s["deeds_count"], 2)
	assert_eq(s["top_deeds"][0], String(d.deeds[deed_ids[1]]["name"]), "most recent first")
	assert_true(String(s["clan_name"]).ends_with("Clan"))


func test_ascended_saves_round_trip() -> void:
	var c := CharacterData.new()
	c.ascended = true
	c.ascended_day = 777
	var back := CharacterData.from_dict(c.to_dict())
	assert_true(back.ascended)
	assert_eq(back.ascended_day, 777)
	assert_false(CharacterData.from_dict({}).ascended)
