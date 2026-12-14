extends TestCase
## C-376: every season has newcomer-reachable seasonal encounters, so the year feels different.

const NEWCOMER_TAGS: Array[String] = ["village", "forest", "wild", "road"]
const NEW_IDS: Array[String] = [
	"village_spring_kite_day", "road_spring_swollen_ford", "village_summer_firefly_night", "village_summer_hailstorm",
	"village_autumn_persimmon_harvest", "wild_autumn_migrating_geese", "forest_winter_frozen_pond", "road_winter_snowbound_traveller",
]


func test_each_season_has_two_newcomer_season_encounters() -> void:
	for season: String in ["spring", "summer", "autumn", "winter"]:
		var n := 0
		for id: String in NEW_IDS:
			var e: Dictionary = data().encounters[id]
			if (e["seasons"] as Array).has(season):
				n += 1
		assert_eq(n, 2, "%s has two new season encounters" % season)
		var reachable := 0
		for e: Dictionary in data().encounters.values():
			if not (e.get("seasons", []) as Array).has(season):
				continue
			if data().realm_index_of(String(e.get("min_realm", "mortal"))) > data().realm_index_of("qi_refining"):
				continue
			for t: String in e.get("tags", []):
				if NEWCOMER_TAGS.has(t):
					reachable += 1
					break
		assert_true(reachable >= 2, "%s has >= 2 newcomer-reachable season encounters (%d)" % [season, reachable])


func test_new_season_encounters_are_small_and_once_only() -> void:
	for id: String in NEW_IDS:
		var e: Dictionary = data().encounters[id]
		assert_true(String(e["text"]).length() <= 420, "%s text fits" % id)
		assert_true(String(e.get("scene", "")) != "" and String(e.get("figure", "")) != "", "%s has a scene and a figure" % id)
		assert_true(String(e.get("blocked_by_flag", "")) != "", "%s happens once" % id)
		assert_false(e.has("min_realm") and data().realm_index_of(String(e["min_realm"])) > data().realm_index_of("qi_refining"), "%s is for newcomers" % id)
		assert_eq((e["choices"] as Array).size(), 2, "%s has two choices" % id)
		for choice: Dictionary in e["choices"]:
			var fx: Dictionary = choice.get("effects", {})
			assert_eq(String(fx.get("set_flag", "")), String(e["blocked_by_flag"]), "%s choice sets its flag" % id)
			assert_true(int(fx.get("villager_favor", 0)) <= 3, "%s favor stays small" % id)
			assert_true(int(fx.get("items", {}).get("spirit_stone", 0)) <= 10, "%s stones stay small" % id)


func test_every_season_has_four_village_and_four_forest_newcomer_encounters() -> void:
	for season: String in ["spring", "summer", "autumn", "winter"]:
		for tag: String in ["village", "forest"]:
			var n := 0
			for e: Dictionary in data().encounters.values():
				if not (e.get("seasons", []) as Array).has(season) or not (e.get("tags", []) as Array).has(tag):
					continue
				if data().realm_index_of(String(e.get("min_realm", "mortal"))) > data().realm_index_of("qi_refining"):
					continue
				if e.has("max_realm") and data().realm_index_of(String(e["max_realm"])) < data().realm_index_of("qi_refining"):
					continue
				n += 1
			assert_true(n >= 4, "%s has >= 4 %s qi_refining encounters (%d)" % [season, tag, n])


const MOUNTAIN_IDS: Array[String] = [
	"mountain_spring_tea_pickers", "mountain_spring_crane_nest", "mountain_spring_melt_rubble",
	"mountain_summer_struck_pine", "mountain_summer_lost_basket", "mountain_summer_fireflies",
	"mountain_autumn_red_maples", "mountain_autumn_stag_warning", "mountain_autumn_grave_sweeping",
	"mountain_winter_icy_stair", "mountain_winter_hermit_wine", "mountain_winter_wolf_tracks",
]


func test_every_season_has_three_new_mountain_encounters() -> void:
	for season: String in ["spring", "summer", "autumn", "winter"]:
		var n := 0
		for id: String in MOUNTAIN_IDS:
			var e: Dictionary = data().encounters[id]
			assert_eq((e["seasons"] as Array).size(), 1, "%s is in exactly one season" % id)
			if (e["seasons"] as Array).has(season):
				n += 1
		assert_eq(n, 3, "%s has 3 new mountain encounters" % season)
		var valid := 0
		for e: Dictionary in data().encounters.values():
			if (e.get("seasons", []) as Array).has(season) and (e.get("tags", []) as Array).has("mountain") \
					and data().realm_index_of(String(e.get("min_realm", "mortal"))) <= data().realm_index_of("qi_refining"):
				valid += 1
		assert_true(valid >= 3, "%s has >= 3 mountain encounters for qi_refining (%d)" % [season, valid])


func test_new_mountain_encounters_stay_small() -> void:
	for id: String in MOUNTAIN_IDS:
		var e: Dictionary = data().encounters[id]
		assert_true((e["tags"] as Array).has("mountain"), "%s is a mountain encounter" % id)
		assert_true(String(e.get("blocked_by_flag", "")) != "", "%s happens once" % id)
		assert_eq(data().realm_index_of(String(e["max_realm"])), data().realm_index_of("qi_refining"), "%s is for qi_refining" % id)
		var choices: Array = e["choices"]
		assert_true(choices.size() >= 2 and choices.size() <= 3, "%s has 2-3 choices" % id)
		for choice: Dictionary in choices:
			assert_false(choice.has("enemy"), "%s has no fight" % id)
			var fx: Dictionary = choice.get("effects", {})
			assert_true(absi(int(fx.get("alignment", 0))) <= 5, "%s alignment stays small" % id)
			assert_true(int(fx.get("items", {}).get("spirit_stone", 0)) <= 10, "%s stones stay small" % id)


const MARSH_IDS: Array[String] = [
	"marsh_spring_bone_reed_song", "marsh_spring_drowned_cart",
	"marsh_summer_wisp_lights", "marsh_summer_leech_cutter",
	"marsh_autumn_reed_cutters", "marsh_autumn_last_crossing",
	"marsh_winter_frozen_crossing", "marsh_winter_corpse_crows",
]


func test_every_season_has_two_new_marsh_encounters() -> void:
	for season: String in ["spring", "summer", "autumn", "winter"]:
		var n := 0
		for id: String in MARSH_IDS:
			var e: Dictionary = data().encounters[id]
			assert_eq((e["seasons"] as Array).size(), 1, "%s is in exactly one season" % id)
			if (e["seasons"] as Array).has(season):
				n += 1
		assert_eq(n, 2, "%s has 2 new marsh encounters" % season)


func test_new_marsh_encounters_stay_small_and_lean_both_ways() -> void:
	var demonic := 0
	var righteous := 0
	var favor := 0
	for id: String in MARSH_IDS:
		var e: Dictionary = data().encounters[id]
		assert_true((e["tags"] as Array).has("marsh"), "%s is a marsh encounter" % id)
		assert_eq(data().realm_index_of(String(e["max_realm"])), data().realm_index_of("qi_refining"), "%s is for qi_refining" % id)
		var has_favor := false
		for choice: Dictionary in e["choices"]:
			assert_false(choice.has("enemy"), "%s has no fight" % id)
			var fx: Dictionary = choice.get("effects", {})
			assert_eq(String(fx.get("set_flag", "")), String(e["blocked_by_flag"]), "%s choice sets its flag" % id)
			var a: int = int(fx.get("alignment", 0))
			assert_true(absi(a) <= 3, "%s alignment within 3" % id)
			assert_true(int(fx.get("items", {}).get("spirit_stone", 0)) <= 3, "%s stones <= 3" % id)
			if a <= -1:
				demonic += 1
			if a >= 1:
				righteous += 1
			if int(fx.get("villager_favor", 0)) > 0:
				has_favor = true
		if has_favor:
			favor += 1
	assert_true(demonic >= 2, "at least 2 demonic choices (%d)" % demonic)
	assert_true(righteous >= 2, "at least 2 righteous choices (%d)" % righteous)
	assert_true(favor <= 1, "at most one favor-bearing marsh encounter (%d)" % favor)


const FOREST_IDS: Array[String] = [
	"forest_spring_rain_mushrooms", "forest_spring_caught_fawn",
	"forest_summer_lost_axe", "forest_summer_pond_fireflies",
	"forest_autumn_chestnut_drop", "forest_autumn_snare_fox",
	"forest_winter_fresh_tracks", "forest_winter_frozen_pond_fisher",
]


func test_every_season_has_two_new_forest_encounters() -> void:
	for season: String in ["spring", "summer", "autumn", "winter"]:
		var n := 0
		for id: String in FOREST_IDS:
			var e: Dictionary = data().encounters[id]
			assert_eq((e["seasons"] as Array).size(), 1, "%s is in exactly one season" % id)
			if (e["seasons"] as Array).has(season):
				n += 1
		assert_eq(n, 2, "%s has 2 new forest encounters" % season)


func test_new_forest_encounters_are_small_and_flagged() -> void:
	var favor := 0
	for id: String in FOREST_IDS:
		var e: Dictionary = data().encounters[id]
		assert_true((e["tags"] as Array).has("forest"), "%s is a forest encounter" % id)
		assert_true(String(e.get("scene", "")) != "", "%s has a scene" % id)
		assert_eq(data().realm_index_of(String(e["max_realm"])), data().realm_index_of("qi_refining"), "%s is for qi_refining" % id)
		var has_favor := false
		for choice: Dictionary in e["choices"]:
			assert_false(choice.has("enemy"), "%s has no fight" % id)
			var fx: Dictionary = choice.get("effects", {})
			assert_eq(String(fx.get("set_flag", "")), String(e["blocked_by_flag"]), "%s choice sets its flag" % id)
			assert_true(absi(int(fx.get("alignment", 0))) <= 3, "%s alignment within 3" % id)
			assert_true(int(fx.get("items", {}).get("spirit_stone", 0)) <= 15, "%s stones <= 15" % id)
			if int(fx.get("villager_favor", 0)) > 0:
				has_favor = true
		if has_favor:
			favor += 1
	assert_true(favor <= 1, "at most one favor-bearing forest encounter (%d)" % favor)


const C500_IDS := ["village_autumn_toppled_persimmon_cart", "village_autumn_kite_in_ginkgo", "forest_autumn_chestnuts_under_boar", "forest_autumn_mushroom_ring"]


func test_c500_autumn_finds_are_autumn_only_newcomer_and_one_shot() -> void:
	var found := 0
	for id: String in C500_IDS:
		var e: Dictionary = data().encounters[id]
		found += 1
		assert_eq(e["seasons"], ["autumn"], str(e["id"]) + " is autumn only")
		assert_eq(e["max_realm"], "qi_refining", str(e["id"]) + " stops at Qi Refining")
		assert_true(e.has("scene") and e.has("blocked_by_flag"), str(e["id"]) + " has a scene and is one-shot")
		var checked := false
		for c: Dictionary in e["choices"]:
			if c.has("check"):
				checked = true
				assert_true(c.has("on_fail"), str(e["id"]) + " check has a mild on_fail")
		assert_true(checked, str(e["id"]) + " has an attribute check")
	assert_eq(found, 4)


const C504_IDS := ["marsh_summer_heron_at_dusk", "marsh_summer_raft_on_mudbank", "market_summer_melon_barrow", "market_summer_leaking_cask"]


func test_c504_summer_finds_are_summer_only_newcomer_and_one_shot() -> void:
	var found := 0
	for id: String in C504_IDS:
		var e: Dictionary = data().encounters[id]
		found += 1
		assert_eq(e["seasons"], ["summer"], str(e["id"]) + " is summer only")
		assert_eq(e["max_realm"], "qi_refining", str(e["id"]) + " stops at Qi Refining")
		assert_true(e.has("scene") and e.has("blocked_by_flag"), str(e["id"]) + " has a scene and is one-shot")
		var checked := false
		for c: Dictionary in e["choices"]:
			if c.has("check"):
				checked = true
				assert_true(c.has("on_fail"), str(e["id"]) + " check has a mild on_fail")
		assert_true(checked, str(e["id"]) + " has an attribute check")
	assert_eq(found, 4)
