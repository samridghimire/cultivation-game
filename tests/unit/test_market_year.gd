extends TestCase
## C-570: Fallen Star Market holds eight once-only seasonal happenings (two per season, half mortal/Qi Refining, half Foundation), each with a rumour.

const IDS: Array[String] = [
	"market_year_spring_seed_auction", "market_year_spring_lost_ledger",
	"market_year_summer_night_market", "market_year_summer_pickpocket",
	"market_year_autumn_herb_caravan", "market_year_autumn_debt_collector",
	"market_year_winter_lantern_street", "market_year_winter_cold_purse",
]


func test_shape_and_rumours() -> void:
	var per: Dictionary = {}
	var low: int = 0
	var high: int = 0
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(e.get("regions", []), ["fallen_star_market"], "%s regions" % id)
		assert_true((e.get("tags", []) as Array).has("city"), "%s city tag" % id)
		if String(e.get("max_realm", "")) == "qi_refining":
			low += 1
		elif String(e.get("min_realm", "")) == "foundation_establishment":
			high += 1
		assert_eq((e.get("seasons", []) as Array).size(), 1, "%s one season" % id)
		per[e["seasons"][0]] = int(per.get(e["seasons"][0], 0)) + 1
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s once-only" % id)
		assert_true(String(e.get("text", "")).length() <= 420, "%s text length" % id)
		assert_true((e["choices"] as Array).size() >= 2 and (e["choices"] as Array).size() <= 3, "%s choice count" % id)
		for ch: Dictionary in e["choices"]:
			assert_false(ch.has("enemy"), "%s has no fight" % id)
			assert_eq(String(ch["effects"].get("set_flag", "")), "met_" + id)
			var stones: int = int(ch["effects"].get("items", {}).get("spirit_stone", 0))
			assert_true(stones >= -40 and stones <= 40, "%s stones in range" % id)
			assert_true(int(ch.get("days", 0)) <= 2, "%s days" % id)
		var n: int = 0
		for r: Dictionary in data().rumors.values():
			if String(r.get("blocked_by_flag", "")) == "met_" + id:
				n += 1
				assert_eq(String(r.get("region", "")), "fallen_star_market")
		assert_eq(n, 1, "%s has one rumour" % id)
	assert_eq(low, 4, "four for mortals/Qi Refining")
	assert_eq(high, 4, "four for Foundation and up")
	for s: String in ["spring", "summer", "autumn", "winter"]:
		assert_eq(int(per.get(s, 0)), 2, "two in %s" % s)


func test_rolls_in_season_in_the_market() -> void:
	var q := new_character()
	var seen: Dictionary = {}
	for season: String in ["spring", "summer", "autumn", "winter"]:
		for en in Exploration.eligible_encounters(q, data(), ["city", "road"], {}, null, 1.0, season, "fallen_star_market"):
			seen[String(en["encounter"]["id"])] = season
	for id: String in ["market_year_spring_seed_auction", "market_year_summer_night_market", "market_year_autumn_herb_caravan", "market_year_winter_lantern_street"]:
		assert_true(seen.has(id), "%s rolls for a mortal" % id)
	for id: String in ["market_year_spring_lost_ledger", "market_year_winter_cold_purse"]:
		assert_false(seen.has(id), "%s needs Foundation" % id)
