extends TestCase
## GFX-578: Azure Peak's pines stack into cones (map.decor.conifer_tiers) and resolve to a pack sprite.


func test_conifer_tiers_only_for_pine_and_fir_with_the_flag() -> void:
	var map := {"decor": {"conifer_tiers": 3}}
	assert_eq(Scenery.conifer_tiers("pine", map), 3)
	assert_eq(Scenery.conifer_tiers("fir", map), 3)
	assert_eq(Scenery.conifer_tiers("round", map), 1)
	assert_eq(Scenery.conifer_tiers("pine", {"decor": {}}), 1)
	assert_eq(Scenery.conifer_tiers("pine", {}), 1)


func test_azure_peak_pines_stack_and_qingshi_does_not() -> void:
	var d := GameData.load_from_dir()
	assert_true(Scenery.conifer_tiers("pine", d.regions["azure_peak"]["map"]) >= 3)
	assert_eq(Scenery.conifer_tiers("pine", d.regions["qingshi_village"]["map"]), 1)


func test_azure_pine_has_a_pack_sprite_and_a_missing_one_falls_back() -> void:
	assert_true(Sprites.for_place("decor_tree_pine", "azure_peak", "Summer") != null)
	assert_true(Sprites.for_place("decor_tree_nowhere_kind", "no_region", "Summer") == null)


func test_validation_rejects_bad_tiers() -> void:
	var d := GameData.load_from_dir()
	assert_eq(Scenery.validate(d).size(), 0)
	d.regions["azure_peak"]["map"]["decor"]["conifer_tiers"] = 9
	var hit := false
	for e in Scenery.validate(d):
		if "conifer_tiers" in e:
			hit = true
	assert_true(hit)
