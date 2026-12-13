extends TestCase
## QA-261: in all six regions, no decor tree or stone (all four seasons' sprite sizes) and no village-square tree or
## stone stands on a place, landmark, path or travel exit.

const REGIONS := ["qingshi_village", "withered_bone_marsh", "azure_peak", "misty_forest", "myriad_peaks_ridge", "fallen_star_market"]
const SEASONS := ["Spring", "Summer", "Autumn", "Winter"]


func test_decor_keeps_off_places_paths_and_exits() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	var bad: Array[String] = []
	for region: String in REGIONS:
		gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
		gs.current_region = region
		var world: Node = load("res://src/world/world.tscn").instantiate()
		tree.root.add_child(world)
		for i in 4:
			await tree.process_frame
		var rdef: Dictionary = world.get("_region")
		var blockers := Scenery.tree_blockers(rdef)
		for d: Dictionary in world.get("_decor"):
			var kind := str(d["kind"])
			if kind != "tree" and kind != "rock":
				continue
			for season in SEASONS:
				var key := "decor_tree_" + str(d.get("tree_kind", "round")) if kind == "tree" else "decor_rock"
				var tex := Sprites.for_place(key, region, season)
				if tex == null:
					continue
				var z := float(maxi(1, roundi(Sprites.scale() * float(d["scale"])))) if kind == "tree" else float(Sprites.scale())
				if not Scenery.tree_clear(d["pos"], tex.get_size() * z, blockers):
					bad.append("%s %s %s at %s" % [region, season, kind, d["pos"]])
					break
		var sq: Dictionary = world.get("_square")
		if not sq.is_empty() and not (sq["tree"] as Dictionary).is_empty():
			var foot: Vector2 = (sq["tree"] as Dictionary)["pos"] + Vector2(0, 16)
			for season in SEASONS:
				var t := Sprites.for_place("decor_tree_round", region, season)
				var r := Sprites.for_place("decor_rock", region, season)
				if t == null or r == null:
					continue
				var k := float(Sprites.scale())
				if not Scenery.tree_clear(foot, t.get_size() * k, blockers):
					bad.append("%s %s square tree" % [region, season])
				for sp: Vector2 in PlaceArt.SQUARE_STONE_SPOTS:
					var rsz := r.get_size() * k * PlaceArt.SQUARE_STONE_SCALE
					var rr := Rect2(foot + sp - Vector2(rsz.x / 2.0, rsz.y), rsz)
					for b in blockers:
						if rr.intersects(b):
							bad.append("%s %s square stone at %s" % [region, season, foot + sp])
							break
		world.queue_free()
		gs.end_session()
	assert_true(bad.is_empty(), "decor on places/paths/exits: %s" % ["; ".join(bad)])


## GFX-345: the marsh's decor stones are village-size (at most 32 px tall at their drawn scale), and its secret-realm gate
## resolves the pack's gate sprite.
func test_marsh_stones_are_village_size_and_gate_has_pack_art() -> void:
	for season in SEASONS:
		var r := Sprites.for_place("decor_rock", "withered_bone_marsh", season)
		assert_true(r != null, "marsh rock " + season)
		assert_true(r.get_size().y * float(Sprites.scale()) <= 32.0, "marsh stone too tall in " + season)
	var keys := PackedStringArray(["place_" + PixelPlace.realm_kind("gate") + "_withered_bone_marsh", "place_" + PixelPlace.realm_kind("gate")])
	assert_true(Sprites.first(keys) != null, "marsh gate resolves pack art")


## GFX-397: the Sunken Palace Gate's pack pillars resolve and sit wholly inside the place rect.
func test_sunken_gate_pillars_inside_place_rect() -> void:
	assert_true(Sprites.texture("ruin_pillar_tall") != null, "tall pillar sprite")
	assert_true(Sprites.texture("ruin_pillar_broken") != null, "broken pillar sprite")
	var size := Vector2(90, 80)
	for r in PlaceArt.sunken_gate_pillars(size):
		assert_true(Rect2(Vector2.ZERO, size).encloses(r), "pillar %s inside the place rect" % [r])
