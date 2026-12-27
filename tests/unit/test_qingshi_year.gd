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


## C-575: the market's and the mountain's stories warm named NPCs of their own region.
const FAVOR_IDS: Array[String] = [
	"market_year_spring_seed_auction", "market_year_spring_lost_ledger", "market_year_summer_night_market",
	"market_year_summer_pickpocket", "market_year_autumn_herb_caravan", "market_year_autumn_debt_collector",
	"market_year_winter_lantern_street", "market_year_winter_cold_purse", "azure_hermit_chess_ford",
	"azure_hermit_chess_game", "azure_cliffside_hermit_garden", "azure_lost_disciple_sword",
	"azure_poisoned_junior", "azure_junior_stance_drill", "azure_foundation_elders_tea_brick",
	"marsh_bone_carver_tools", "marsh_autumn_bone_harvest", "marsh_reed_cutter_debt", "marsh_foundation_bone_lamp_rite",
	"marsh_foundation_broken_oath", "marsh_autumn_fog_toll", "marsh_spring_drowned_cart", "ridge_cracked_ward_pillar",
	"ridge_collapsing_formation", "ridge_spring_cairn_mending", "ridge_sundered_peak_boundary_stone",
	"ridge_cracked_beast_ward", "ridge_nascent_elder_test",
	"ridge_xuan_skull_cairn", "ridge_xuan_moon_cake_watch", "ridge_xuan_wall_breach", "ridge_ye_cloud_orchids", "ridge_ye_lingzhi_rain"
]


func test_market_and_mountain_favor() -> void:
	for id: String in FAVOR_IDS:
		var e: Dictionary = data().encounters[id]
		var warm := 0
		for ch: Dictionary in e["choices"]:
			var fv: Dictionary = ch.get("effects", {}).get("npc_favor", {})
			for npc_id: String in fv:
				var def: Dictionary = data().npcs.get(npc_id, {})
				assert_true((e["regions"] as Array).has(String(def.get("region", "?"))), "%s: %s lives in a bound region" % [id, npc_id])
				var v := int(fv[npc_id])
				assert_true((v >= 2 and v <= 6) or (v <= -2 and v >= -4), "%s: %s favor %d in range" % [id, npc_id, v])
				if v > 0:
					warm += 1
		assert_true(warm >= 1, "%s warms someone" % id)
