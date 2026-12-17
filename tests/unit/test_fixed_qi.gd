extends TestCase
## SIM-176: fixed qi sources (pills, deeds, Devouring) are scaled by the realm's fixed_qi_scale.


func _in_realm(id: String) -> CharacterData:
	var c := new_character()
	c.realm_index = data().realm_index_of(id)
	c.stage = 0
	c.qi = 0.0
	return c


func test_pill_at_foundation_is_scaled_and_at_qi_refining_is_not() -> void:
	var d := data()
	var qr := _in_realm("qi_refining")
	qr.add_item("superior_qi_gathering_pill", 1)
	var r := Items.use(qr, d, "superior_qi_gathering_pill", {})
	assert_true(bool(r.get("ok", false)), str(r))
	assert_almost_eq(qr.qi, 400.0, 0.01)
	var f := _in_realm("foundation_establishment")
	f.add_item("superior_qi_gathering_pill", 1)
	Items.use(f, d, "superior_qi_gathering_pill", {})
	assert_almost_eq(f.qi, 10.0, 0.01)


func test_core_effect_is_scaled() -> void:
	var c := _in_realm("core_formation")
	Effects.apply(c, data(), {"qi": 1000}, {})
	assert_almost_eq(c.qi, 26.7, 0.01)


func test_meditation_is_not_scaled() -> void:
	var c := _in_realm("foundation_establishment")
	var per_day := Cultivation.qi_per_day(c, data())
	var r := Cultivation.cultivate(c, data(), 10)
	assert_almost_eq(float(r["qi_gained"]), per_day * 10.0, 0.01)


func test_describe_effects_shows_scaled_qi() -> void:
	var c := _in_realm("foundation_establishment")
	assert_eq(Items.describe_effects({"qi": 400}, data(), c)[0], "+10 qi")
	assert_eq(Items.describe_effects({"qi": 400}, data())[0], "+400 qi")


func test_rejects_bad_fixed_qi_scale() -> void:
	for bad in [0.0, 1.5]:
		var d := GameData.new()
		var r := RealmDef.new()
		r.id = "x"
		r.fixed_qi_scale = bad
		d.realms = [r]
		d.load_errors.clear()
		d._validate()
		var found := false
		for e in d.load_errors:
			if "fixed_qi_scale" in e:
				found = true
		assert_true(found, "fixed_qi_scale %s rejected" % bad)


## REVIEW: a food item's few qi, scaled in Foundation, reads "+0.3 qi", never "+0 qi".
func test_small_scaled_qi_never_reads_zero() -> void:
	var f := _in_realm("foundation_establishment")
	assert_eq(Items.describe_effects({"qi": 12}, data(), f)[0], "+0.3 qi")
	var r := Effects.apply(f, data(), {"qi": 12}, {})
	assert_true(str(r).contains("+0.3 qi"), str(r))
	assert_eq(Items.describe_effects({"qi": 400}, data(), f)[0], "+10 qi")
	assert_eq(Text.qi_amount(150.0), "150")
	assert_eq(Text.qi_amount(3.72), "3.7")
