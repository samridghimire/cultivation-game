extends TestCase
## C-565: Misty Forest's explore places hold eight once-only seasonal happenings (two per season), each with a rumour.

const IDS: Array[String] = [
	"forest_spring_coal_burners_return", "forest_spring_valley_first_shoots",
	"forest_summer_wen_long_shade", "forest_summer_valley_droning_bees",
	"forest_autumn_clearing_mushroom_pickers", "forest_autumn_valley_seed_week",
	"forest_winter_charcoal_hut", "forest_winter_valley_winter_roots",
]


func _seasonal_count(c: CharacterData, place: Dictionary, season: String) -> int:
	var tags: Array = Exploration.roll_tags(data(), "misty_forest", place)
	var n := 0
	for entry in Exploration.eligible_encounters(c, data(), tags, {}, null, 1.0, season, "misty_forest"):
		if not ((entry["encounter"] as Dictionary).get("seasons", []) as Array).is_empty():
			n += 1
	return n


func test_every_explore_place_has_a_seasonal_happening_each_season() -> void:
	var c := CharacterData.new()
	c.realm_index = data().realm_index_of("qi_refining")
	c.stage = 2
	var found := 0
	for pl: Dictionary in data().regions["misty_forest"]["places"]:
		if String(pl.get("type", "")) != "explore":
			continue
		found += 1
		for season: String in ["spring", "summer", "autumn", "winter"]:
			assert_true(_seasonal_count(c, pl, season) >= 1, "%s %s has a seasonal happening" % [pl.get("display_name", "?"), season])
	assert_true(found >= 2, "misty forest has explore places")


func test_shape_and_rumours() -> void:
	var per: Dictionary = {}
	var fights := 0
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(e.get("regions", []), ["misty_forest"], "%s regions" % id)
		assert_eq((e.get("seasons", []) as Array).size(), 1, "%s one season" % id)
		per[e["seasons"][0]] = int(per.get(e["seasons"][0], 0)) + 1
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s once-only" % id)
		assert_true(e.has("scene") and e.has("figure"), "%s scene/figure" % id)
		for ch: Dictionary in e["choices"]:
			assert_eq(String(ch["effects"].get("set_flag", "")), "met_" + id)
			if ch.has("enemy"):
				fights += 1
		var n := 0
		for r: Dictionary in data().rumors.values():
			if String(r.get("blocked_by_flag", "")) == "met_" + id:
				n += 1
				assert_eq(String(r.get("region", "")), "misty_forest")
		assert_eq(n, 1, "%s has one rumour" % id)
	for s: String in ["spring", "summer", "autumn", "winter"]:
		assert_eq(int(per.get(s, 0)), 2, "two in %s" % s)
	assert_true(IDS.size() - fights >= 6, "at least 6 without a fight")
