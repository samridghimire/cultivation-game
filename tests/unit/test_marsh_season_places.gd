extends TestCase
## C-556: Withered Bone Marsh's explore places hold seasonal happenings, once-only and costing something.

const NEW_IDS: Array[String] = [
	"marsh_spring_blood_pool_thaw", "marsh_spring_reed_shoots", "marsh_summer_rot_bloom",
	"marsh_autumn_bone_harvest", "marsh_autumn_fog_toll", "marsh_winter_frozen_battlefield",
]


func _seasonal_count(c: CharacterData, place: Dictionary, season: String) -> int:
	var tags: Array = Exploration.roll_tags(data(), "withered_bone_marsh", place)
	var n := 0
	for entry in Exploration.eligible_encounters(c, data(), tags, {}, null, 1.0, season, "withered_bone_marsh"):
		if not ((entry["encounter"] as Dictionary).get("seasons", []) as Array).is_empty():
			n += 1
	return n


func test_every_ridge_explore_place_has_a_seasonal_happening_each_season() -> void:
	var region: Dictionary = data().regions["withered_bone_marsh"]
	var found := 0
	for realm_id: String in ["qi_refining", "foundation_establishment"]:
		var c := CharacterData.new()
		c.realm_index = data().realm_index_of(realm_id)
		c.stage = 2 if realm_id == "qi_refining" else 0
		for pl: Dictionary in region["places"]:
			if String(pl.get("type", "")) != "explore":
				continue
			found += 1
			for season: String in ["spring", "summer", "autumn", "winter"]:
				assert_true(_seasonal_count(c, pl, season) >= 1, "%s %s %s has a seasonal happening" % [realm_id, pl.get("display_name", "?"), season])
	assert_true(found >= 2, "marsh has explore places")


func test_new_marsh_stories_are_once_only_and_cost_something() -> void:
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
