extends TestCase
## C-510: four Core-gated seasonal encounters, one per season, once-only.

const IDS: Array[String] = [
	"ridge_spring_thunder_melt", "azure_summer_sword_wind", "market_autumn_star_auction", "ridge_winter_frozen_cairn",
]


func test_core_seasonal_encounters() -> void:
	var seen: Dictionary = {}
	for id: String in IDS:
		var e: Dictionary = data().encounters[id]
		assert_eq(String(e["min_realm"]), "core_formation", "%s is Core-gated" % id)
		var seasons: Array = e["seasons"]
		assert_eq(seasons.size(), 1, "%s has one season" % id)
		seen[seasons[0]] = true
		assert_true(String(e.get("blocked_by_flag", "")) != "", "%s happens once" % id)
		assert_true(String(e.get("scene", "")) != "", "%s has a scene" % id)
		for choice: Dictionary in e["choices"]:
			assert_eq(String((choice["effects"] as Dictionary).get("set_flag", "")), String(e["blocked_by_flag"]), "%s choice sets its flag" % id)
	assert_eq(seen.size(), 4, "one per season")
