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
