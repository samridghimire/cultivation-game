extends TestCase
## C-553: Beast Ridge and the Ancient Cave hold >= 2 Qi Refining (stage 2) encounters in every season,
## and the seasonal stories at those places are once-only.

const NEW_IDS: Array[String] = [
	"azure_autumn_antler_shedding", "azure_autumn_red_leaf_ledger", "azure_winter_ice_ladder",
	"azure_winter_snowbound_hut", "ruin_spring_meltwater_gate", "ruin_summer_noon_shade",
]


func test_every_azure_explore_place_has_two_qi_refining_encounters_per_season() -> void:
	var region: Dictionary = data().regions["azure_peak"]
	var c := CharacterData.new()
	c.realm_index = data().realm_index_of("qi_refining")
	c.stage = 2
	var found := 0
	for pl: Dictionary in region["places"]:
		if String(pl.get("type", "")) != "explore":
			continue
		found += 1
		var tags: Array = Exploration.roll_tags(data(), "azure_peak", pl)
		for season: String in ["spring", "summer", "autumn", "winter"]:
			var n := Exploration.eligible_encounters(c, data(), tags, {}, null, 1.0, season, "azure_peak").size()
			assert_true(n >= 2, "%s in %s has >= 2 encounters (%d)" % [pl.get("display_name", "?"), season, n])
	assert_true(found >= 2, "azure_peak has explore places")


func test_new_seasonal_stories_are_once_only_and_cost_something() -> void:
	for id: String in NEW_IDS:
		var e: Dictionary = data().encounters[id]
		assert_true((e.get("seasons", []) as Array).size() == 1, "%s has one season" % id)
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s is once-only" % id)
		var costs := false
		for ch: Dictionary in e["choices"]:
			var fx: Dictionary = ch.get("effects", {})
			assert_eq(String(fx.get("set_flag", "")), "met_" + id, "%s choice sets the flag" % id)
			if int(ch.get("days", 1)) > 1 or int(fx.get("qi", 0)) < 0 or int((fx.get("items", {}) as Dictionary).get("spirit_stone", 0)) < 0:
				costs = true
		assert_true(costs, "%s has a costing choice" % id)
