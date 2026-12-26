extends TestCase
## C-574: Misty Forest holds eight once-only seasonal happenings (two per season, half mortal/Qi Refining, half Foundation), each with a rumour.

const IDS: Array[String] = [
	"forest_year_spring_mushroom_ring", "forest_year_spring_lost_picker",
	"forest_year_summer_firefly_glade", "forest_year_summer_fox_test",
	"forest_year_autumn_chestnut_fall", "forest_year_autumn_hunter_snare",
	"forest_year_winter_woodcutter_hut", "forest_year_winter_frozen_spring",
]


func test_shape_and_rumours() -> void:
	var per: Dictionary = {}
	var low: int = 0
	var high: int = 0
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(e.get("regions", []), ["misty_forest"], "%s regions" % id)
		assert_true((e.get("tags", []) as Array).has("forest"), "%s forest tag" % id)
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
				assert_eq(String(r.get("region", "")), "misty_forest")
		assert_eq(n, 1, "%s has one rumour" % id)
	assert_eq(low, 4, "four for mortals/Qi Refining")
	assert_eq(high, 4, "four for Foundation and up")
	for s: String in ["spring", "summer", "autumn", "winter"]:
		assert_eq(int(per.get(s, 0)), 2, "two in %s" % s)


func test_rolls_in_season_in_the_forest() -> void:
	var q := new_character()
	var seen: Dictionary = {}
	for season: String in ["spring", "summer", "autumn", "winter"]:
		for en in Exploration.eligible_encounters(q, data(), ["forest"], {}, null, 1.0, season, "misty_forest"):
			seen[String(en["encounter"]["id"])] = season
	for id: String in ["forest_year_spring_mushroom_ring", "forest_year_summer_firefly_glade", "forest_year_autumn_chestnut_fall", "forest_year_winter_woodcutter_hut"]:
		assert_true(seen.has(id), "%s rolls for a mortal" % id)
	for id: String in ["forest_year_spring_lost_picker", "forest_year_winter_frozen_spring"]:
		assert_false(seen.has(id), "%s needs Foundation" % id)


func test_favor_ids_are_villagers_and_costs_checked() -> void:
	var costs: int = 0
	for id: String in IDS:
		for ch: Dictionary in data().encounters[id]["choices"]:
			for k: String in ch["effects"].get("npc_favor", {}):
				assert_true(data().npcs.has(k) and String(data().npcs[k].get("region", "")) == "qingshi_village", "%s favor %s" % [id, k])
			for v: Variant in ch["effects"].get("items", {}).values():
				if int(v) < 0:
					costs += 1
	assert_true(costs >= 2, "at least two choices cost something")
