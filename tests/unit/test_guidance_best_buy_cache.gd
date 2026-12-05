extends TestCase
## PERF-039: `Guidance.best_buy_offer` is memoised in a one-entry cache; it must equal the uncached scan and miss on any change.


func _walker(stones: int, seed_value: int) -> CharacterData:
	var c := CharacterFactory.create("Buyer", data(), seeded_rng(seed_value))
	c.realm_index = 1
	c.stage = 4
	c.equipment = {}
	c.inventory = {"spirit_stone": stones}
	return c


func test_cached_matches_uncached() -> void:
	for seed_value: int in [1, 2, 3]:
		for region_id: String in ["qingshi_village", "myriad_peaks_ridge", "misty_forest"]:
			var c := _walker(500, seed_value)
			var flags := {"_today": 30, "_season": "Spring"}
			var fresh := Guidance._best_buy_scan(c, data(), region_id, flags)
			var first := Guidance.best_buy_offer(c, data(), region_id, flags)
			var again := Guidance.best_buy_offer(c, data(), region_id, flags)
			assert_eq(first, fresh, "first call = scan (%s, seed %d)" % [region_id, seed_value])
			assert_eq(again, fresh, "cached call = scan (%s, seed %d)" % [region_id, seed_value])


func test_cache_misses_when_stones_change_or_a_day_passes() -> void:
	var c := _walker(500, 4)
	var flags := {"_today": 30, "_season": "Spring"}
	Guidance.best_buy_offer(c, data(), "qingshi_village", flags)
	var sig_before := Guidance._best_buy_cache_sig
	c.inventory["spirit_stone"] = 400
	Guidance.best_buy_offer(c, data(), "qingshi_village", flags)
	assert_true(Guidance._best_buy_cache_sig != sig_before, "stones changed")
	var sig_stones := Guidance._best_buy_cache_sig
	Guidance.best_buy_offer(c, data(), "qingshi_village", {"_today": 31, "_season": "Spring"})
	assert_true(Guidance._best_buy_cache_sig != sig_stones, "a day passed")


func test_returned_offer_is_a_copy() -> void:
	var c := _walker(500, 5)
	var flags := {"_today": 30}
	var o := Guidance.best_buy_offer(c, data(), "qingshi_village", flags)
	o["price"] = -1
	o["junk"] = true
	assert_eq(Guidance.best_buy_offer(c, data(), "qingshi_village", flags), Guidance._best_buy_scan(c, data(), "qingshi_village", flags))
