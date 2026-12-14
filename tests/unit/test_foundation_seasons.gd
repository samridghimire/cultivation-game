extends TestCase
## C-508: eight Foundation-gated seasonal encounters, two per season, once-only.

const IDS: Array[String] = [
	"azure_spring_thaw_cave", "marsh_spring_pale_lotus", "ridge_summer_storm_stone", "azure_summer_cloud_sea",
	"forest_autumn_spirit_geese", "ridge_autumn_wind_chimes", "marsh_winter_frost_nest", "forest_winter_silent_grove",
]


func test_foundation_seasonal_encounters() -> void:
	var per: Dictionary = {}
	for id: String in IDS:
		var e: Dictionary = data().encounters[id]
		assert_eq(String(e["min_realm"]), "foundation_establishment", "%s is Foundation-gated" % id)
		var seasons: Array = e["seasons"]
		assert_eq(seasons.size(), 1, "%s has one season" % id)
		per[seasons[0]] = int(per.get(seasons[0], 0)) + 1
		assert_true(String(e.get("blocked_by_flag", "")) != "", "%s happens once" % id)
		assert_true(String(e.get("scene", "")) != "", "%s has a scene" % id)
		for choice: Dictionary in e["choices"]:
			assert_eq(String((choice["effects"] as Dictionary).get("set_flag", "")), String(e["blocked_by_flag"]), "%s choice sets its flag" % id)
	for season: String in ["spring", "summer", "autumn", "winter"]:
		assert_eq(int(per.get(season, 0)), 2, "%s has two" % season)
