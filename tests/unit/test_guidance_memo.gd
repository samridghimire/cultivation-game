extends TestCase
## PERF-040: the memoised card builders (first gear, near qi-pill offer, fighting hint) equal their scans on a hit and miss on any change.

const REGIONS := ["qingshi_village", "myriad_peaks_ridge", "misty_forest", "withered_bone_marsh", "azure_peak", "fallen_star_market"]


func _walker(stones: int, realm: int) -> CharacterData:
	var c := CharacterFactory.create("Memo", data(), seeded_rng(7))
	c.realm_index = realm
	c.stage = 5 if realm > 0 else 1
	c.equipment = {}
	c.inventory = {"spirit_stone": stones}
	return c


func test_hits_equal_scans() -> void:
	for region_id: String in REGIONS:
		for stones: int in [10, 400]:
			for realm: int in [0, 1]:
				var c := _walker(stones, realm)
				var f := {"_today": 40, "_season": "Spring"}
				var tag := "%s %d stones realm %d" % [region_id, stones, realm]
				var gear := Guidance._first_gear_scan(c, data(), region_id, f, 40, {}, {})
				assert_eq(Guidance.first_gear_hint(c, data(), region_id, f, 40, {}, {}), gear, "gear miss " + tag)
				assert_eq(Guidance.first_gear_hint(c, data(), region_id, f, 40, {}, {}), gear, "gear hit " + tag)
				var pill := Guidance._qi_pill_offer_near_scan(c, data(), region_id, f)
				assert_eq(Guidance.qi_pill_offer_near(c, data(), region_id, f), pill, "pill miss " + tag)
				assert_eq(Guidance.qi_pill_offer_near(c, data(), region_id, f), pill, "pill hit " + tag)
				var fight := Guidance._fighting_hint_scan(c, data(), region_id, {}, {}, f, 40)
				assert_eq(Guidance.fighting_hint(c, data(), region_id, {}, {}, f, 40), fight, "fight miss " + tag)
				assert_eq(Guidance.fighting_hint(c, data(), region_id, {}, {}, f, 40), fight, "fight hit " + tag)


func test_misses_when_stones_or_day_change() -> void:
	var c := _walker(400, 1)
	var f := {"_today": 40, "_season": "Spring"}
	Guidance.first_gear_hint(c, data(), "qingshi_village", f, 40)
	var sig := Guidance._gear_cache_sig
	c.inventory["spirit_stone"] = 300
	Guidance.first_gear_hint(c, data(), "qingshi_village", f, 40)
	assert_true(Guidance._gear_cache_sig != sig, "stones changed")
	sig = Guidance._gear_cache_sig
	Guidance.first_gear_hint(c, data(), "qingshi_village", {"_today": 41, "_season": "Spring"}, 41)
	assert_true(Guidance._gear_cache_sig != sig, "a day passed")
	Guidance.qi_pill_offer_near(c, data(), "qingshi_village", f)
	sig = Guidance._pill_near_cache_sig
	c.inventory["spirit_stone"] = 50
	Guidance.qi_pill_offer_near(c, data(), "qingshi_village", f)
	assert_true(Guidance._pill_near_cache_sig != sig, "pill cache: stones changed")


func test_pill_offer_is_a_copy() -> void:
	var c := _walker(400, 1)
	var f := {"_today": 40, "_season": "Spring"}
	var o := Guidance.qi_pill_offer_near(c, data(), "qingshi_village", f)
	o["price"] = -5
	o["junk"] = true
	assert_eq(Guidance.qi_pill_offer_near(c, data(), "qingshi_village", f), Guidance._qi_pill_offer_near_scan(c, data(), "qingshi_village", f))
