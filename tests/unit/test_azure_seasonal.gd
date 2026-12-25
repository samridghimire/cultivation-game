extends TestCase
## C-567: Azure Peak holds eight once-only seasonal happenings for Foundation disciples (two per season), each with a rumour.

const IDS: Array[String] = [
	"azure_season_spring_sword_washing", "azure_season_spring_junior_pointers",
	"azure_season_summer_cloud_bathing", "azure_season_summer_storm_roofs",
	"azure_season_autumn_tea_harvest", "azure_season_autumn_moon_sword",
	"azure_season_winter_robe_distribution", "azure_season_winter_snowbound_stair",
]


func test_shape_and_rumours() -> void:
	var per: Dictionary = {}
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(e.get("regions", []), ["azure_peak"], "%s regions" % id)
		assert_eq(String(e.get("min_realm", "")), "foundation_establishment", "%s Foundation-gated" % id)
		assert_eq((e.get("seasons", []) as Array).size(), 1, "%s one season" % id)
		per[e["seasons"][0]] = int(per.get(e["seasons"][0], 0)) + 1
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s once-only" % id)
		for ch: Dictionary in e["choices"]:
			assert_false(ch.has("enemy"), "%s has no fight" % id)
			assert_eq(String(ch["effects"].get("set_flag", "")), "met_" + id)
		var n := 0
		for r: Dictionary in data().rumors.values():
			if String(r.get("blocked_by_flag", "")) == "met_" + id:
				n += 1
				assert_eq(String(r.get("region", "")), "azure_peak")
		assert_eq(n, 1, "%s has one rumour" % id)
	for s: String in ["spring", "summer", "autumn", "winter"]:
		assert_eq(int(per.get(s, 0)), 2, "two in %s" % s)


func test_rolls_in_season_for_foundation_only() -> void:
	var f := new_character()
	f.realm_index = data().realm_index_of("foundation_establishment")
	var q := new_character()
	var tags: Array = ["mountain", "wild", "azure_cliffs", "ruins"]
	var seen: Dictionary = {}
	for season: String in ["spring", "summer", "autumn", "winter"]:
		for en in Exploration.eligible_encounters(f, data(), tags, {}, null, 1.0, season, "azure_peak"):
			seen[String(en["encounter"]["id"])] = season
		for en in Exploration.eligible_encounters(q, data(), tags, {}, null, 1.0, season, "azure_peak"):
			assert_false(String(en["encounter"]["id"]).begins_with("azure_season_"), "never at Qi Refining")
	for id: String in IDS:
		assert_true(seen.has(id), "%s rolls" % id)
