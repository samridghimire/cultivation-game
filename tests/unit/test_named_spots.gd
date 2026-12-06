extends TestCase
## SPOT-002: hand-placed named folk keep off road crossings, the arrival point and entrances, and each other.

const REGIONS: PackedStringArray = ["qingshi_village", "withered_bone_marsh", "misty_forest"]


func _stands(region_id: String, day: int, weather: String) -> Dictionary:
	var region: Dictionary = data().regions[region_id]
	var stands := {}
	for id: String in data().npcs:
		var def: Dictionary = data().npcs[id]
		if String(def.get("region", "")) != region_id:
			continue
		var pos: Vector2 = Folk.spot_for(data(), def, day, weather, [])["pos"]
		stands[id] = Npcs.settle_stand(pos, region, true)
	return Npcs.settle_named(stands, region)


func test_named_folk_are_legal_in_the_first_hour_regions() -> void:
	for region_id in data().regions:
		var region: Dictionary = data().regions[region_id]
		var arrivals := Npcs.arrival_points(region)
		var crossings := Npcs.road_crossings(region)
		for day in [0, 3, 6, 9]:
			for weather in ["clear", "rain"]:
				var stands := _stands(region_id, day, weather)
				var ids: Array = stands.keys()
				for i in ids.size():
					var p: Vector2 = stands[ids[i]]
					for a in arrivals:
						assert_true(p.distance_to(a) >= Npcs.NAMED_ARRIVAL_CLEAR, "%s %s near arrival" % [region_id, ids[i]])
					for r in crossings:
						assert_false(r.has_point(p), "%s %s on a crossing" % [region_id, ids[i]])
					for j in range(i + 1, ids.size()):
						assert_true(p.distance_to(stands[ids[j]]) >= Npcs.HAUNT_SPACING, "%s %s and %s crowd" % [region_id, ids[i], ids[j]])


func test_legal_spot_is_kept_and_illegal_one_moves() -> void:
	var region: Dictionary = data().regions["qingshi_village"]
	var legal := Vector2(200, 200)
	var spawn := Npcs.arrival_points(region)[0]
	var out := Npcs.settle_named({"a": legal, "b": spawn}, region)
	assert_eq(out["a"], legal)
	assert_true((out["b"] as Vector2).distance_to(spawn) >= Npcs.NAMED_ARRIVAL_CLEAR)


func test_crossing_is_found_in_qingshi() -> void:
	assert_eq(Npcs.road_crossings(data().regions["qingshi_village"]).size(), 1)


func test_on_stair_detects_steps_landmark() -> void:  # WU-540
	var region := {"map": {"landmarks": [{"kind": "steps", "pos": [980, 520], "size": [70, 100]}]}}
	assert_true(Npcs.on_stair(Vector2(980, 520), region))
	assert_true(Npcs.on_stair(Vector2(1000, 575), region))
	assert_false(Npcs.on_stair(Vector2(900, 520), region))
	assert_false(Npcs.on_stair(Vector2(980, 600), {"map": {}}))


## C-468: every stall and clinic has a named keeper, none a reserved famous name.
func test_every_shop_and_clinic_has_a_keeper() -> void:
	var d := GameData.load_from_dir()
	var reserved: Array = d.names.get("reserved_full_names", [])
	for rid: String in d.regions:
		if rid.begins_with("_") or typeof(d.regions[rid]) != TYPE_DICTIONARY:
			continue
		var seen := {}
		for place: Dictionary in d.regions[rid].get("places", []):
			if not ["merchant", "clinic"].has(String(place.get("type", ""))):
				continue
			var k := String(place.get("keeper", ""))
			var n := String(place.get("display_name", ""))
			if n.begins_with("Merchant ") or n.begins_with("Herb Seller ") or n.begins_with("Scroll Seller ") or n.begins_with("Pedlar ") or n.begins_with("Hermit Physician "):
				continue  # named in the label itself (C-467)
			assert_true(k != "", "%s in %s has no keeper" % [n, rid])
			assert_false(seen.has(k), "duplicate keeper %s in %s" % [k, rid])
			seen[k] = true
			assert_false(reserved.has(k.get_slice(" ", k.get_slice_count(" ") - 1)), k)


## C-469: the moon cake encounter names the same person as the Mooncake Stall keeper.
func test_moon_cake_encounter_uses_stall_keeper_name() -> void:
	var d := GameData.load_from_dir()
	var keeper := ""
	for rid: String in d.regions:
		if rid.begins_with("_") or typeof(d.regions[rid]) != TYPE_DICTIONARY:
			continue
		for place: Dictionary in d.regions[rid].get("places", []):
			if String(place.get("display_name", "")) == "Mooncake Stall":
				keeper = String(place.get("keeper", ""))
	assert_true(keeper != "", "Mooncake Stall has a keeper")
	var enc: Dictionary = d.encounters.get("festival_moon_cake_stall", {})
	assert_true(String(enc.get("text", "")).contains(keeper), "encounter text names %s" % keeper)


## C-471: the ghost ferryman and the mortal causeway ferryman never share a name; recurring figures keep one name.
func test_ferrymen_have_different_names() -> void:
	var ghost: String = String(_encounter_text("marsh_ferryman"))
	var mortal: String = String(_encounter_text("road_marsh_ferryman"))
	assert_true(ghost.contains("Ferryman Hui"), ghost)
	assert_true(mortal.contains("Ferryman Kuang"), mortal)
	assert_false(ghost.contains("Kuang"), "ghost is not Kuang")
	assert_false(mortal.contains("Hui"), "mortal is not Hui")
	assert_true(_encounter_text("mountain_hermit").contains("Hermit Zhi"))
	assert_true(_encounter_text("mountain_hermit_teaching").contains("Hermit Zhi"))
	assert_true(_encounter_text("village_wandering_monk_well").contains("Brother Heng"))
	assert_true(_encounter_text("village_temple_bell").contains("Brother Heng"))


func _encounter_text(id: String) -> String:
	return String((data().encounters[id] as Dictionary).get("text", ""))
