extends TestCase
## QA-258: after GFX-322's filter, no kept pack tree's lower half sits on a place, exit, landmark or path in any season.


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _check_region(region_id: String) -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	gs.current_region = region_id
	var world: Node = load("res://src/world/world.tscn").instantiate()
	_root().add_child(world)
	var region: Dictionary = gs.data.regions[region_id]
	var blockers := Scenery.tree_blockers(region)
	var trees := 0
	var bad: Array[String] = []
	for d: Dictionary in world._decor:
		if str(d["kind"]) != "tree":
			continue
		for season in ["Spring", "Summer", "Autumn", "Winter"]:
			var tex := Sprites.for_place("decor_tree_" + str(d.get("tree_kind", "round")), region_id, season)
			if tex == null:
				continue
			trees += 1
			var sz := tex.get_size() * float(maxi(1, roundi(Sprites.scale() * float(d["scale"]))))
			if not Scenery.tree_clear(d["pos"], sz, blockers):
				bad.append("%s tree at %s in %s" % [region_id, d["pos"], season])
	assert_eq(bad.size(), 0, "; ".join(bad))
	world.queue_free()
	gs.end_session()


func test_no_kept_tree_covers_a_place_in_qingshi_village() -> void:
	_check_region("qingshi_village")


func test_no_kept_tree_covers_a_place_in_misty_forest() -> void:
	_check_region("misty_forest")


func test_no_kept_tree_covers_a_place_in_withered_bone_marsh() -> void:  # GFX-325
	_check_region("withered_bone_marsh")


func test_no_kept_tree_covers_a_place_in_azure_peak() -> void:  # GFX-327
	_check_region("azure_peak")


func test_no_kept_tree_covers_a_place_in_myriad_peaks_ridge() -> void:  # GFX-327
	_check_region("myriad_peaks_ridge")


func test_crown_clear_rejects_a_crown_over_a_place_with_the_foot_outside() -> void:  # GFX-408
	var region := {"id": "r", "places": [{"pos": [200, 100], "size": [30, 30]}]}
	var keep := Scenery.crown_keepouts(region, [])
	var size := Vector2(100, 100)
	assert_false(Scenery.crown_clear(Vector2(200, 200), size, keep), "foot below the place, crown over it")
	assert_true(Scenery.crown_clear(Vector2(200, 127 + 100 + 20), size, keep), "20 px clear is kept")


func test_crown_keepouts_cover_a_named_npc_and_plate() -> void:  # GFX-408
	var defs: Array = [{"region": "r", "pos": [500, 300], "spots": {"work": [700, 300], "rest_weekday": "Earthday"}}]
	var keep := Scenery.crown_keepouts({"id": "r", "places": []}, defs)
	var size := Vector2(60, 60)
	assert_false(Scenery.crown_clear(Vector2(500, 330), size, keep), "on the stand")
	assert_false(Scenery.crown_clear(Vector2(700, 300 - 20 + 60), size, keep), "over the work-spot plate")
	assert_true(Scenery.crown_clear(Vector2(900, 300), size, keep))
	assert_eq(Scenery.crown_keepouts({"id": "other", "places": []}, defs).size(), 0, "other regions' people ignored")


func test_qingshi_crowns_miss_places_and_named_people() -> void:  # GFX-408
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	gs.current_region = "qingshi_village"
	var world: Node = load("res://src/world/world.tscn").instantiate()
	_root().add_child(world)
	var keep := Scenery.crown_keepouts(gs.data.regions["qingshi_village"], gs.data.npcs.values())
	var bad: Array[String] = []
	for d: Dictionary in world._decor:
		if str(d["kind"]) != "tree":
			continue
		var tex := Sprites.for_place("decor_tree_" + str(d.get("tree_kind", "round")), "qingshi_village", "Spring")
		if tex != null and not Scenery.crown_clear(d["pos"], tex.get_size() * float(maxi(1, roundi(Sprites.scale() * float(d["scale"])))), keep):
			bad.append(str(d["pos"]))
	assert_eq(bad.size(), 0, "crowns over people: " + ", ".join(bad))
	world.queue_free()
	gs.end_session()


func test_qingshi_winter_round_trees_are_mostly_bare() -> void:  # GFX-408
	var bare := 0
	for i in 40:
		if Scenery.winter_tree_kind("round", Vector2(i * 37, i * 91 + 5), "Winter", "qingshi_village") == "round_bare":
			bare += 1
	assert_true(bare >= 25 and bare < 40, "bare %d of 40" % bare)
