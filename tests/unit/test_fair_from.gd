extends TestCase
## SIM-197: Guidance.fair_from names the stage at which a Deadly foe turns fair.


func _foe(realm: String, stage: int, mult: float = 1.0, lethal: bool = true) -> Dictionary:
	return {"id": "t_%s_%d_%s" % [realm, stage, str(mult)], "name": "Test Foe", "realm": realm, "stage": stage, "power_mult": mult, "hp": 0, "attack": 0, "defense": 0, "speed": 0, "lethal": lethal, "techniques": [], "tags": []}


func _player(stage: int) -> CharacterData:
	var c := new_character(41)
	c.realm_index = 1
	c.stage = stage
	return c


func test_already_fair_names_current_stage() -> void:
	var d := data()
	var c := _player(5)
	var foe := _foe("qi_refining", 0, 0.5)
	assert_true(Combat.win_chance(c, d, foe) >= 0.7, "premise: fair now")
	var r := Guidance.fair_from(c, d, foe)
	assert_eq(int(r["stage"]), 5)
	assert_eq(String(r["label"]), "Qi Refining 6th Layer")


func test_borderline_foe_names_a_later_stage() -> void:
	var d := data()
	var c := _player(5)
	var found := false
	for stage in range(0, 4):
		for mult in [0.6, 0.8, 1.0, 1.2, 1.5]:
			var foe := _foe("foundation_establishment", stage, mult)
			var r := Guidance.fair_from(c, d, foe)
			if r.is_empty() or (int(r["realm_index"]) == 1 and int(r["stage"]) == 5):
				continue
			found = true
			var at := _player(0)
			at.realm_index = int(r["realm_index"])
			at.stage = int(r["stage"])
			assert_true(Combat.win_chance(at, d, foe) >= 0.7)
			assert_true(Combat.win_chance(c, d, foe) < 0.7)
			break
		if found:
			break
	assert_true(found, "some foe becomes fair at a later stage")


func test_foe_two_realms_up_is_never_fair() -> void:
	var d := data()
	assert_eq(Guidance.fair_from(_player(2), d, _foe("core_formation", 3, 1.5)), {})


func test_deterministic_and_leaves_rng_alone() -> void:
	var d := data()
	var c := _player(0)
	var foe := _foe("qi_refining", 6, 1.2)
	var a := Guidance.fair_from(c, d, foe)
	var b := Guidance.fair_from(c, d, foe)
	assert_eq(a, b)
	assert_eq(c.stage, 0, "the character is not advanced")


func test_suffix_and_empty_enemy() -> void:
	var d := data()
	assert_eq(Guidance.fair_from(_player(0), d, {}), {})
	assert_eq(Guidance.fair_from_suffix(_player(2), d, _foe("core_formation", 3, 1.5)), "")
	assert_eq(Guidance.fair_from_suffix(_player(5), d, _foe("qi_refining", 0, 0.5)), " · fair at Qi Refining 6th Layer")
	assert_eq(Guidance.short_stage_label(2, 1, d), "Foundation Middle")


## REVIEW: the suffix cache keys on the fight floor too, so low artifact lives (floor 0.9) never reuse a 0.7 answer.
func test_suffix_cache_keys_on_fight_floor() -> void:
	var d := data()
	var c := _player(5)
	var foe := _foe("qi_refining", 6, 1.0)
	c.artifact_lives = -1
	var plain := Guidance.fair_from_suffix(c, d, foe)  # fills the cache at the 0.7 floor
	c.artifact_lives = Guidance.LOW_ARTIFACT_LIVES
	var label := String(Guidance.fair_from(c, d, foe).get("label", ""))
	var expected := "" if label == "" else " · fair at %s" % label
	assert_true(expected != plain, "premise: the 0.9 floor names a later stage")
	assert_eq(Guidance.fair_from_suffix(c, d, foe), expected)
