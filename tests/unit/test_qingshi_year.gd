extends TestCase
## C-571: Qingshi Village holds eight once-only seasonal happenings for mortals and Qi Refining (two per season), each with a rumour.

const IDS: Array[String] = [
	"qingshi_year_spring_planting",
	"qingshi_year_spring_plum",
	"qingshi_year_summer_storm",
	"qingshi_year_summer_cicada",
	"qingshi_year_autumn_harvest",
	"qingshi_year_autumn_lanterns",
	"qingshi_year_winter_firewood",
	"qingshi_year_winter_sick_neighbour"
]


func test_shape_and_rumours() -> void:
	var per: Dictionary = {}
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(e.get("regions", []), ["qingshi_village"], "%s regions" % id)
		assert_eq(String(e.get("max_realm", "")), "qi_refining", "%s realm cap" % id)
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
				assert_eq(String(r.get("region", "")), "qingshi_village")
		assert_eq(n, 1, "%s has one rumour" % id)
	for s: String in ["spring", "summer", "autumn", "winter"]:
		assert_eq(int(per.get(s, 0)), 2, "two in %s" % s)


func test_rolls_in_season_for_mortals() -> void:
	var q := new_character()
	var tags: Array = ["village", "road"]
	var seen: Dictionary = {}
	for season: String in ["spring", "summer", "autumn", "winter"]:
		for en in Exploration.eligible_encounters(q, data(), tags, {}, null, 1.0, season, "qingshi_village"):
			seen[String(en["encounter"]["id"])] = season
	for id: String in IDS:
		assert_true(seen.has(id), "%s rolls" % id)


func test_kind_choices_warm_named_villagers() -> void:
	for id: String in IDS:
		var warm := 0
		for ch: Dictionary in data().encounters[id]["choices"]:
			var fv: Dictionary = ch["effects"].get("npc_favor", {})
			for npc_id: String in fv:
				var def: Dictionary = data().npcs.get(npc_id, {})
				assert_eq(String(def.get("region", "")), "qingshi_village", "%s: %s lives in Qingshi" % [id, npc_id])
				var v := int(fv[npc_id])
				assert_true(v != 0 and v >= -4 and v <= 6, "%s: %s favor %d in range" % [id, npc_id, v])
				if v > 0:
					warm += 1
		assert_true(warm >= 1, "%s warms someone" % id)


const TIAN_IDS: Array[String] = ["village_spring_planting", "village_summer_hailstorm", "village_summer_flood", "village_spring_seedling_beds", "village_autumn_rice_threshing", "village_broken_plough_share"]


func test_farmer_tian_is_a_named_villager() -> void:
	var def: Dictionary = data().npcs.get("farmer_tian", {})
	assert_eq(String(def.get("region", "")), "qingshi_village", "Tian lives in Qingshi")
	assert_eq(String(def.get("deed_context", "")), "villager", "Tian gives the villager deeds")
	for region_id: String in data().regions:
		for place: Dictionary in data().regions[region_id].get("places", []):
			assert_true(String(place.get("display_name", "")) != "Farmer Tian" or String(place.get("type", "")) != "deed_giver", "no second Tian plate")
	for id: String in TIAN_IDS:
		var enc: Dictionary = data().encounters[id]
		assert_true((enc.get("regions", []) as Array).has("qingshi_village"), "%s bound to Qingshi" % id)
		var warm := 0
		for ch: Dictionary in enc["choices"]:
			var fv: Dictionary = ch.get("effects", {}).get("npc_favor", {})
			if fv.has("farmer_tian"):
				var v := int(fv["farmer_tian"])
				assert_true(v != 0 and v >= -4 and v <= 6, "%s: Tian favor %d in range" % [id, v])
				if v > 0:
					warm += 1
		assert_true(warm >= 1, "%s warms Tian" % id)
