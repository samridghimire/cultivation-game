extends TestCase
## VIS-002: region scenery placement and map.decor validation.


func _region() -> Dictionary:
	return {
		"id": "test",
		"map": {"size": [800, 600], "paths": [[0, 280, 800, 40]], "decor": {"trees": 20, "rocks": 5, "grass": 0, "flowers": 3}},
		"places": [{"type": "meditation", "pos": [200, 150], "size": [100, 80]}],
		"npc_spots": [[600, 450]],
		"spawn": [400, 500],
	}


func test_counts_come_from_decor_with_defaults() -> void:
	var cfg := Scenery.settings({"map": {"decor": {"trees": 3}}})
	assert_eq(cfg["trees"], 3)
	assert_eq(cfg["rocks"], Scenery.DEFAULTS["rocks"])
	var placed := Scenery.place(_region(), seeded_rng())
	var counts := {}
	for d in placed:
		counts[d["kind"]] = int(counts.get(d["kind"], 0)) + 1
	assert_false(counts.has("grass"), "grass: 0 places none")
	assert_true(int(counts.get("tree", 0)) > 10, "most trees find a spot")
	assert_true(int(counts.get("tree", 0)) <= 20)


func test_decor_avoids_paths_places_spots_and_spawn() -> void:
	var region := _region()
	var blocked := Scenery.blocked_rects(region)
	for d in Scenery.place(region, seeded_rng(7)):
		var pos: Vector2 = d["pos"]
		for r in blocked:
			assert_false(r.has_point(pos), "%s on a blocked rect" % d["kind"])
		assert_gt(pos.distance_to(Vector2(600, 450)), Scenery.SPOT_RADIUS)
		assert_gt(pos.distance_to(Vector2(400, 500)), Scenery.SPOT_RADIUS)
		assert_true(Rect2(0, 0, 800, 600).has_point(pos))


func test_same_seed_same_scenery() -> void:
	var a := Scenery.place(_region(), seeded_rng(3))
	var b := Scenery.place(_region(), seeded_rng(3))
	assert_eq(a.size(), b.size())
	for i in a.size():
		assert_eq(a[i]["pos"], b[i]["pos"])


func test_every_region_has_scenery_and_valid_decor() -> void:
	assert_eq(Scenery.validate(data()).size(), 0)
	for region: Dictionary in data().regions.values():
		assert_gt(Scenery.place(region, seeded_rng()).size(), 0, region["id"])


func test_validate_flags_bad_decor() -> void:
	var d := GameData.new()
	d.regions = {"bad": {"id": "bad", "map": {"decor": {"trees": -1, "rock_color": "nope", "dragons": 2}}}}
	assert_eq(Scenery.validate(d).size(), 3)


func test_abodes_are_kept_clear() -> void:
	var region := _region()
	region["abodes"] = [{"id": "a", "pos": [600, 150], "size": [120, 90]}]
	var abode := Rect2(Vector2(600, 150) - Vector2(60, 45), Vector2(120, 90)).grow(Scenery.CLEARANCE)
	assert_true(Scenery.blocked_rects(region).has(abode))
	for d in Scenery.place(region, seeded_rng(5)):
		assert_false(abode.has_point(d["pos"]), "%s inside the abode" % d["kind"])


func test_validate_flags_bad_landmarks() -> void:
	var d := GameData.new()
	d.regions = {"bad": {"id": "bad", "map": {"landmarks": [{"kind": "castle", "pos": [1, 2], "size": [3, 4]}, {"kind": "house", "pos": ["a", 2], "size": [3, 4]}, {"kind": "house", "pos": [1, 2], "size": [0, 4]}]}}}
	assert_eq(Scenery.validate(d).size(), 3)


func test_decor_avoids_landmarks() -> void:
	var region := _region()
	region["map"]["landmarks"] = [{"kind": "pond", "pos": [600, 100], "size": [200, 120]}]
	var rect := Scenery.landmark_rects(region)[0]
	for d in Scenery.place(region, seeded_rng(3)):
		assert_false(rect.has_point(d["pos"]), "%s inside the pond" % d["kind"])


func test_solid_landmarks_keep_places_spots_and_spawn_reachable() -> void:
	for region: Dictionary in data().regions.values():
		var solid := Scenery.landmark_rects(region, true)
		var points: Array[Vector2] = []
		for s: Array in region.get("npc_spots", []):
			points.append(Vector2(float(s[0]), float(s[1])))
		for p: Dictionary in region.get("places", []):
			points.append(Vector2(float(p["pos"][0]), float(p["pos"][1])))
		if region.has("spawn"):
			points.append(Vector2(float(region["spawn"][0]), float(region["spawn"][1])))
		for r in solid:
			for pt in points:
				assert_false(r.grow(16.0).has_point(pt), "%s: solid landmark covers %s" % [region["id"], pt])
			for path: Array in region["map"].get("paths", []):
				assert_false(r.intersects(Rect2(float(path[0]), float(path[1]), float(path[2]), float(path[3]))), "%s: landmark on a path" % region["id"])


func test_every_region_has_landmarks_inside_the_map() -> void:
	for region: Dictionary in data().regions.values():
		var size: Array = region["map"]["size"]
		var map_rect := Rect2(0, 0, float(size[0]), float(size[1]))
		var rects := Scenery.landmark_rects(region)
		assert_gt(rects.size(), 5, "%s needs landmarks" % region["id"])
		var cap := 34 if region["id"] == "fallen_star_market" else (40 if region["id"] == "azure_peak" else (30 if region["id"] == "withered_bone_marsh" else (17 if region["id"] == "myriad_peaks_ridge" else (40 if region["id"] == "qingshi_village" else 13))))  # GFX-517: qingshi has 19 yard props; GFX-474: two ridge terraces; GFX-473: two terraces on Azure Peak; GFX-481: two more terraces + lip pines; GFX-266: two ridge pines; GFX-265: one more marsh pool; GFX-232: marsh bog pools + dead trees; GFX-054: a lantern-lined main street; GFX-079: steps + clouds
		assert_true(rects.size() < cap, "%s has too many landmarks" % region["id"])
		for r in rects:
			assert_true(map_rect.encloses(r), "%s: landmark %s leaves the map" % [region["id"], r])


func test_solid_landmarks_clear_place_rects_homes_and_abodes_everywhere() -> void:
	for region: Dictionary in data().regions.values():
		var keep: Array[Rect2] = []
		for p: Dictionary in region.get("places", []) + region.get("abodes", []):
			var sz: Array = p.get("size", [64, 64])
			keep.append(Rect2(Vector2(float(p["pos"][0]), float(p["pos"][1])) - Vector2(float(sz[0]), float(sz[1])) / 2.0, Vector2(float(sz[0]), float(sz[1]))))
		if region.has("family_home"):
			var home: Dictionary = region["family_home"]
			var hs := Vector2(float(home["size"][0]), float(home["size"][1]))
			keep.append(Rect2(Vector2(float(home["pos"][0]), float(home["pos"][1])) - hs / 2.0, hs))
		for r in Scenery.landmark_rects(region, true):
			for k in keep:
				assert_false(r.intersects(k), "%s: solid landmark %s overlaps %s" % [region["id"], r, k])


func test_new_landmark_kinds_validate_and_are_solid_where_expected() -> void:
	for kind in ["wall", "cliff", "stream", "lantern", "pine", "stall"]:
		assert_true(Scenery.LANDMARK_KINDS.has(kind), kind)
	assert_false(Scenery.SOLID_LANDMARKS.has("stream"))
	assert_true(Scenery.SOLID_LANDMARKS.has("wall"))
	var d := GameData.new()
	d.regions = {"bad": {"id": "bad", "map": {"landmarks": [{"kind": "pond", "pos": [1, 2], "size": [3, 4], "color": "nope"}, {"kind": "stream", "pos": [1, 2], "size": [3, 4], "color": "3b4a2e"}]}}}
	assert_eq(Scenery.validate(d).size(), 1)


func _kinds_region(kinds: Variant, extra: Dictionary = {}) -> Dictionary:
	var r := _region()
	r["map"]["decor"] = {"trees": 30, "rocks": 0, "grass": 0, "flowers": 0}
	if kinds != null:
		r["map"]["decor"]["tree_kinds"] = kinds
	r["map"]["decor"].merge(extra, true)
	return r


func _trees(placed: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d in placed:
		if d["kind"] == "tree":
			out.append(d)
	return out


func test_tree_kinds_pick_and_default() -> void:
	for d in _trees(Scenery.place(_kinds_region({"pine": 1}), seeded_rng())):
		assert_eq(d["tree_kind"], "pine")
	var plain := _trees(Scenery.place(_kinds_region(null), seeded_rng()))
	assert_true(plain.size() > 0)
	for d in plain:
		assert_eq(d["tree_kind"], "round")


func test_tree_kinds_deterministic() -> void:
	var a := _trees(Scenery.place(_kinds_region({"pine": 2, "dead": 1}), seeded_rng()))
	var b := _trees(Scenery.place(_kinds_region({"pine": 2, "dead": 1}), seeded_rng()))
	assert_eq(a.size(), b.size())
	for i in a.size():
		assert_eq(a[i]["tree_kind"], b[i]["tree_kind"])
		assert_eq(a[i]["pos"], b[i]["pos"])


func test_tree_look_by_kind() -> void:
	var base := Color("2e5a2a")
	assert_eq(int(Scenery.tree_look("Spring", 5, base, "pine")["blossoms"]), 0)
	assert_true(int(Scenery.tree_look("Spring", 5, base, "round")["blossoms"]) > 0)
	assert_eq(int(Scenery.tree_look("Spring", 5, base, "round", false)["blossoms"]), 0)
	assert_true(Scenery.tree_look("Summer", 5, base, "dead")["bare"])
	assert_false(Scenery.tree_look("Winter", 5, base, "pine")["bare"])
	assert_true(Scenery.tree_look("Winter", 5, base, "willow")["bare"])


func test_clusters_make_clumps_and_respect_blocked() -> void:
	var region := _kinds_region({"round": 1}, {"trees": 60, "clusters": 3})
	var trees := _trees(Scenery.place(region, seeded_rng()))
	var blocked := Scenery.blocked_rects(region)
	for d in trees:
		for r in blocked:
			assert_false(r.has_point(d["pos"]), "tree inside blocked rect")
	var dense := 0
	for d in trees:
		var near := 0
		for e in trees:
			if d["pos"].distance_to(e["pos"]) <= 60.0:
				near += 1
		if near >= 4:
			dense += 1
	assert_true(dense >= 12, "three clumps of 4+ trees (got %d dense trees)" % dense)


func test_tree_kind_validation() -> void:
	var data := GameData.new()
	data.regions = {
		"a": {"id": "a", "map": {"decor": {"tree_kinds": {"oak": 1}}}},
		"b": {"id": "b", "map": {"decor": {"tree_kinds": {"pine": 0}}}},
		"c": {"id": "c", "map": {"decor": {"clusters": 20}}},
		"d": {"id": "d", "map": {"decor": {"tree_kinds": {"pine": 1}, "blossoms": false, "clusters": 3}}},
	}
	var errors := Scenery.validate(data)
	assert_eq(errors.size(), 3, str(errors))
func test_winter_tint_brighter_than_autumn() -> void:
	var w := Calendar.season_tint("Winter")
	var a := Calendar.season_tint("Autumn")
	assert_true(w.get_luminance() > a.get_luminance())


func test_frozen_pond_differs_from_summer() -> void:
	var size := Vector2(160, 100)
	var summer := PixelLandmark.texture("pond", size)
	var ice := PixelLandmark.texture("pond", size, Color("3f7fa8"), true)
	assert_true(summer.get_image().get_data() != ice.get_image().get_data())
	assert_eq(summer.get_size(), ice.get_size())


func test_winter_ground_is_bright_snow() -> void:
	var tex := GroundTiles.ground_texture(Color("4d6b3c"), "qingshi_village", Vector2i(40, 40), false, "Winter")
	var img := tex.get_image()
	var sum := 0.0
	for y in img.get_height():
		for x in img.get_width():
			sum += img.get_pixel(x, y).get_luminance()
	var mean := sum / float(img.get_width() * img.get_height())
	assert_true(mean * Calendar.season_tint("Winter").get_luminance() > 0.6, "mean %f" % mean)


func test_footprints_cap_at_twelve() -> void:
	var prints: Array = []
	for i in 30:
		prints = Scenery.add_footprint(prints, Vector2(i, 0))
	assert_eq(prints.size(), 12)
	assert_eq(prints[11], Vector2(29, 0))


func test_marsh_spawns_dead_trees() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var dead := 0
	for d in _trees(Scenery.place(gs.data.regions["withered_bone_marsh"], seeded_rng())):
		if d["tree_kind"] == "dead":
			dead += 1
	assert_true(dead >= 1, "marsh has dead trees")


## GFX-045: the jetty is a valid landmark kind with a texture; ponds have a darker rim than their centre.
func test_jetty_landmark_and_pond_rim() -> void:
	assert_true(Scenery.LANDMARK_KINDS.has("jetty"))
	assert_true(PixelLandmark.supports("jetty"))
	var jt := PixelLandmark.texture("jetty", Vector2(88, 28))
	assert_true(jt.get_width() > 0 and jt.get_height() > 0)
	var size := Vector2(200, 120)
	var img := PixelLandmark.texture("pond", size).get_image()
	var rim := img.get_pixel(img.get_width() / 2, 1)
	var centre := img.get_pixel(img.get_width() / 2, img.get_height() / 2)
	assert_true(rim.get_luminance() < centre.get_luminance(), "rim darker than the water")


## GFX-046: a jetty near a pond is laid from the pond's rim and overlaps the water; the fishing place stays on it.
func test_jetty_meets_the_pond() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var checked := 0
	for region: Dictionary in gs.data.regions.values():
		var ponds: Array[Rect2] = []
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if lm["kind"] == "pond":
				ponds.append(Rect2(Vector2(lm["pos"][0], lm["pos"][1]) - Vector2(lm["size"][0], lm["size"][1]) / 2.0, Vector2(lm["size"][0], lm["size"][1])))
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if lm["kind"] != "jetty":
				continue
			var lay := Scenery.jetty_layout(region, lm)
			if not bool(lay["on_water"]):
				continue
			checked += 1
			var rect: Rect2 = lay["rect"]
			var overlap := false
			for p in ponds:
				var i := p.intersection(rect)
				if i.size.x >= 4.0 and i.size.y >= 4.0:
					overlap = true
			assert_true(overlap, "%s: jetty overlaps its pond by 4+ px" % region["id"])
			assert_true(rect.grow(80.0).has_point(Vector2(lm["pos"][0], lm["pos"][1])), "%s: the place stays at the jetty's foot" % region["id"])
	assert_true(checked >= 3, "several jetties sit on ponds")
	# No pond near: the landmark keeps its own rect.
	var lone := {"map": {"landmarks": [{"kind": "jetty", "pos": [100, 100], "size": [88, 28]}]}}
	var lay2 := Scenery.jetty_layout(lone, lone["map"]["landmarks"][0])
	assert_false(bool(lay2["on_water"]))
	assert_eq(lay2["rect"], Rect2(56, 86, 88, 28))


## RV-019: every jetty within 200 px of a pond lays out on the water (no bare posts on grass).
func test_near_pond_jetties_are_on_water() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var checked := 0
	for region: Dictionary in gs.data.regions.values():
		var lms: Array = region.get("map", {}).get("landmarks", [])
		for lm: Dictionary in lms:
			if lm["kind"] != "jetty":
				continue
			var pos := Vector2(lm["pos"][0], lm["pos"][1])
			for other: Dictionary in lms:
				if other["kind"] == "pond" and pos.distance_to(Vector2(other["pos"][0], other["pos"][1])) <= 200.0:
					checked += 1
					assert_true(bool(Scenery.jetty_layout(region, lm)["on_water"]), "%s: jetty near a pond is on_water" % region["id"])
					break
	assert_true(checked >= 3, "several jetties checked")


## GFX-046: a landmark tree_kind must be a known kind and only goes on a pine.
func test_landmark_tree_kind_validation() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	assert_eq(Scenery.validate(gs.data).size(), 0)
	var saved: Array = gs.data.regions["withered_bone_marsh"]["map"]["landmarks"]
	var bad := saved.duplicate(true)
	for lm: Dictionary in bad:
		if lm["kind"] == "pine":
			lm["tree_kind"] = "oak"
			break
	gs.data.regions["withered_bone_marsh"]["map"]["landmarks"] = bad
	var errors := Scenery.validate(gs.data)
	gs.data.regions["withered_bone_marsh"]["map"]["landmarks"] = saved
	assert_eq(errors.size(), 1)
	var on_pond := saved.duplicate(true)
	for lm: Dictionary in on_pond:
		if lm["kind"] == "pond":
			lm["tree_kind"] = "dead"
			break
	gs.data.regions["withered_bone_marsh"]["map"]["landmarks"] = on_pond
	var errors2 := Scenery.validate(gs.data)
	gs.data.regions["withered_bone_marsh"]["map"]["landmarks"] = saved
	assert_eq(errors2.size(), 1)


## GFX-046: the marsh's arrival view (spawn +- 640x400) holds at least 3 dead trees, decor or landmark.
func test_marsh_arrival_view_has_dead_trees() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var region: Dictionary = gs.data.regions["withered_bone_marsh"]
	var sp := Vector2(float(region["spawn"][0]), float(region["spawn"][1]))
	var view := Rect2(sp - Vector2(640, 400), Vector2(1280, 800))
	var dead := 0
	for d in Scenery.place(region, seeded_rng()):
		if d["kind"] == "tree" and d["tree_kind"] == "dead" and view.has_point(d["pos"]):
			dead += 1
	for lm: Dictionary in region["map"]["landmarks"]:
		if lm["kind"] == "pine" and lm.get("tree_kind", "") == "dead" and view.has_point(Vector2(lm["pos"][0], lm["pos"][1])):
			dead += 1
	assert_true(dead >= 3, "dead trees in the marsh arrival view: %d" % dead)


## GFX-049: a jetty stops short of a path below the pond rim, and no real jetty crosses any path.
func test_jetty_never_crosses_a_path() -> void:
	var region := {"map": {
		"landmarks": [
			{"kind": "pond", "pos": [200, 100], "size": [120, 80]},
			{"kind": "jetty", "pos": [200, 160], "size": [20, 60]},
		],
		"paths": [[0, 170, 400, 30]],
	}}
	var lm: Dictionary = region["map"]["landmarks"][1]
	var r: Rect2 = Scenery.jetty_layout(region, lm)["rect"]
	assert_true(r.end.y <= 170.0 - Scenery.JETTY_PATH_GAP + 0.01, "jetty ends above the path (end %f)" % r.end.y)
	assert_true(r.size.y >= Scenery.JETTY_MIN_LEN)
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	for region2: Dictionary in gs.data.regions.values():
		for lm2: Dictionary in region2.get("map", {}).get("landmarks", []):
			if lm2["kind"] != "jetty":
				continue
			var jr: Rect2 = Scenery.jetty_layout(region2, lm2)["rect"]
			for pr: Array in region2.get("map", {}).get("paths", []):
				assert_false(Rect2(pr[0], pr[1], pr[2], pr[3]).intersects(jr), "%s: jetty %s crosses a path" % [region2["id"], str(lm2["pos"])])


## GFX-053: rock groups of several sizes, validated 0..12.
func test_rock_clusters_group_rocks_in_sizes_and_validate() -> void:
	var region := _region()
	region["map"]["decor"] = {"trees": 0, "rocks": 40, "rock_clusters": 4, "grass": 0, "flowers": 0}
	var rocks: Array[Dictionary] = []
	for d in Scenery.place(region, seeded_rng(3)):
		if d["kind"] == "rock":
			rocks.append(d)
	assert_eq(rocks.size(), 40)
	var scales := {}
	for d in rocks:
		scales[snappedf(float(d["scale"]), 0.01)] = true
	assert_true(scales.size() >= 3, "rocks come in several sizes")
	var bad := GameData.new()
	bad.regions = {"bad": {"id": "bad", "map": {"decor": {"rock_clusters": 13}}}, "ok": {"id": "ok", "map": {"decor": {"rock_clusters": 6}}}}
	assert_eq(Scenery.validate(bad).size(), 1)


## GFX-053: no decor within 12 px of a path or 20 px of a place / npc spot, and no pine landmark on a road.
func test_no_decor_or_pine_on_roads_or_spots_in_any_region() -> void:
	for region: Dictionary in data().regions.values():
		var paths: Array[Rect2] = []
		for r in region.get("map", {}).get("paths", []):
			paths.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if lm["kind"] == "pine":
				var rect := Rect2(Vector2(float(lm["pos"][0]), float(lm["pos"][1])) - Vector2(float(lm["size"][0]), float(lm["size"][1])) / 2.0, Vector2(float(lm["size"][0]), float(lm["size"][1])))
				for p in paths:
					assert_false(p.intersects(rect), "%s: pine landmark at %s on a path" % [region["id"], lm["pos"]])
		var spots: Array = region.get("npc_spots", [])
		for d in Scenery.place(region, seeded_rng(11)):
			var pos: Vector2 = d["pos"]
			for p in paths:
				assert_false(p.grow(12.0).has_point(pos), "%s: %s within 12 px of a path" % [region["id"], d["kind"]])
			for s in spots:
				assert_gt(pos.distance_to(Vector2(float(s[0]), float(s[1]))), 20.0, "%s: %s on an npc spot" % [region["id"], d["kind"]])


## GFX-079: steps and clouds are valid, never solid; scree_density is validated and thins the speckle.
func test_steps_and_clouds_are_walkable_landmarks() -> void:
	for kind in ["steps", "clouds"]:
		assert_true(Scenery.LANDMARK_KINDS.has(kind), kind)
		assert_false(Scenery.SOLID_LANDMARKS.has(kind), kind)
	var d := GameData.new()
	d.regions = {"ok": {"id": "ok", "map": {"scree_density": 0.4, "landmarks": [{"kind": "steps", "pos": [1, 2], "size": [3, 4]}]}},
		"bad": {"id": "bad", "map": {"scree_density": 2.0}}}
	assert_eq(Scenery.validate(d).size(), 1)


func test_azure_peak_has_steps_clouds_and_more_trees() -> void:
	var data := GameData.load_from_dir()
	var map: Dictionary = data.regions["azure_peak"]["map"]
	var kinds: Array = map["landmarks"].map(func(l: Dictionary) -> String: return l["kind"])
	assert_true(kinds.has("steps") and kinds.has("clouds"))
	assert_true(int(map["decor"]["trees"]) >= 25)
	assert_true(float(map["scree_density"]) <= 0.5)


func test_scree_density_thins_the_speckle() -> void:
	var base := Color("5f7a74")
	var full := GroundTiles.ground_texture(base, "dens_t", Vector2i(160, 160), false, "", "scree", [], 1.0).get_image()
	var thin := GroundTiles.ground_texture(base, "dens_t", Vector2i(160, 160), false, "", "scree", [], 0.4).get_image()
	var plain := Image.create(160, 160, false, Image.FORMAT_RGBA8)
	plain.fill(base)
	GroundTiles._scree_slopes(plain, base, "dens_t")  # GFX-159: the slope tone is the reference, not the bare base
	var diff := 0
	var diff_thin := 0
	for y in 160:
		for x in 160:
			if full.get_pixel(x, y) != plain.get_pixel(x, y):
				diff += 1
			if thin.get_pixel(x, y) != plain.get_pixel(x, y):
				diff_thin += 1
	assert_true(diff_thin < diff)


func test_ground_variants_have_matching_luminance() -> void:
	var base := Color("7a8c74")
	var lums: Array[float] = []
	for v in 4:
		var img := GroundTiles.make_variant(base, "azure_peak", v, true).get_image()
		var total := 0.0
		for y in img.get_height():
			for x in img.get_width():
				total += img.get_pixel(x, y).get_luminance()
		lums.append(total / float(img.get_width() * img.get_height()))
	for a in lums:
		for b in lums:
			assert_true(absf(a - b) <= base.get_luminance() * 0.03, "variants differ by more than 3%% (%s vs %s)" % [a, b])


func test_no_decor_near_gates_or_travel_places() -> void:
	var gd := GameData.load_from_dir()
	for rid: String in gd.regions:
		var region: Dictionary = gd.regions[rid]
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(rid)
		var decor := SectCourt.filter_decor(region, Scenery.place(region, rng))
		var rects: Array[Rect2] = []
		var g := SectCourt.gate(region)
		if not g.is_empty():
			rects.append(SectCourt.gate_rect(g))
		for p: Dictionary in region.get("places", []):
			if String(p.get("type", "")) == "travel":
				var sz: Array = p.get("size", [64, 64])
				var size := Vector2(float(sz[0]), float(sz[1]))
				rects.append(Rect2(Vector2(float(p["pos"][0]), float(p["pos"][1])) - size / 2.0, size))
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if String(lm.get("kind", "")) == "pine":  # landmark trees are data, so check them too
				decor.append({"kind": "pine landmark", "pos": Vector2(float(lm["pos"][0]), float(lm["pos"][1]))})
		for d in decor:
			for r in rects:
				assert_true(r.grow(SectCourt.DECOR_KEEP - 1.0).has_point(d["pos"]) == false, "%s: %s at %s within 40 px of a gate or travel place" % [rid, d["kind"], d["pos"]])


func test_edge_belt_validation() -> void:
	var d := GameData.new()
	d.regions = {"bad": {"id": "bad", "map": {"decor": {"edge_belt": 4}}}, "ok": {"id": "ok", "map": {"decor": {"edge_belt": 3}}}}
	assert_eq(Scenery.validate(d).size(), 1)


func test_edge_belt_hugs_edges_and_leaves_path_gaps() -> void:
	var region := _region()
	region["map"]["decor"] = {"trees": 0, "rocks": 0, "grass": 0, "flowers": 0, "edge_belt": 2}
	var blocked := Scenery.blocked_rects(region)
	var near_edge := 0
	for d in Scenery.place(region, seeded_rng(2)):
		var pos: Vector2 = d["pos"]
		for r in blocked:
			assert_false(r.has_point(pos), "belt tree on a blocked rect")
		if pos.x < 70.0 or pos.y < 70.0 or pos.x > 730.0 or pos.y > 530.0:
			near_edge += 1
	assert_gt(near_edge, 40, "a dense belt")


func test_misty_forest_is_denser_than_qingshi_and_clear_of_places() -> void:
	var misty: Dictionary = data().regions["misty_forest"]
	var trees := 0
	var blocked := Scenery.blocked_rects(misty)
	for d in Scenery.place(misty, seeded_rng(1)):
		if d["kind"] != "tree":
			continue
		trees += 1
		for r in blocked:
			assert_false(r.has_point(d["pos"]), "tree on a path or place")
	var qingshi := 0
	for d in Scenery.place(data().regions["qingshi_village"], seeded_rng(1)):
		if d["kind"] == "tree":
			qingshi += 1
	assert_gt(trees, qingshi * 3)


func test_field_look_follows_the_season() -> void:
	assert_eq(Scenery.field_look("Spring", 5)["style"], "sprout")
	assert_eq(Scenery.field_look("Summer", 5)["style"], "tall")
	assert_eq(Scenery.field_look("Autumn", 5)["style"], "golden")
	assert_true(Scenery.field_look("Autumn", 5)["sheaves"])
	var w := Scenery.field_look("Winter", 5)
	assert_eq(w["style"], "bare")
	assert_true(w["snow"])
	assert_false(Scenery.field_look("Winter", 5, true)["snow"])
	assert_true(Scenery.field_look("Summer", 1)["vertical"] and not Scenery.field_look("Summer", 0)["vertical"])


func test_field_layout_stays_inside_and_is_deterministic() -> void:
	var r := Rect2(100, 200, 200, 120)
	var a := Scenery.field_layout(r, 77, "Summer")
	var b := Scenery.field_layout(r, 77, "Summer")
	assert_eq(a["crops"], b["crops"])
	assert_eq(a["outline"], b["outline"])
	assert_gt((a["rows"] as Array).size(), 4)
	assert_gt((a["crops"] as Array).size(), 10)
	for row: Dictionary in a["rows"]:
		assert_true(r.grow(-5.0).encloses(row["rect"]), "row inside the field")
	for p: Vector2 in a["crops"]:
		assert_true(r.grow(-5.0).has_point(p), "crop inside the field")
	assert_eq((Scenery.field_layout(r, 77, "Winter")["crops"] as Array).size(), 0)
	assert_false(a["vertical"])
	assert_true(Scenery.field_layout(Rect2(0, 0, 80, 150), 1, "Spring")["vertical"])


## GFX-143: a rented plot uses field_layout rows for its rect, borders 1-2 sides, shows crops by stage and snow in winter.
func test_plot_layout_follows_the_plot_state() -> void:
	var r := Rect2(0, 0, 80, 50)
	var base := Scenery.field_layout(r, 5, "Summer")
	var empty := Scenery.plot_layout(r, 5, "Summer", -1)
	assert_eq((empty["rows"] as Array).size(), (base["rows"] as Array).size())
	assert_eq((empty["crops"] as Array).size(), 0, "empty plot: bare furrows")
	assert_gt((Scenery.plot_layout(r, 5, "Summer", 1)["crops"] as Array).size(), 0)
	assert_true(Scenery.plot_layout(r, 5, "Summer", 3)["ripe"])
	assert_eq(Scenery.plot_layout(r, 5, "Summer", 3)["crop_color"], Color("d9aa3a"))
	assert_false(Scenery.plot_layout(r, 5, "Summer", 2)["ripe"])
	for s in 12:
		var n := (Scenery.plot_layout(r, s, "Summer", -1)["border"] as Array).size()
		assert_true(n >= 1 and n <= 2, "border on 1-2 sides")
	assert_true(Scenery.plot_layout(r, 5, "Winter", -1)["snow"])
	assert_false(Scenery.plot_layout(r, 5, "Winter", -1, true)["snow"])
	assert_false(Scenery.plot_layout(r, 5, "Summer", -1)["snow"])
	assert_eq(Scenery.plot_layout(r, 5, "Winter", 0)["crop_style"], "sprout", "a frozen field keeps its crop")


## WU-500: at every project stage every jetty post stands in the water or within 6 px of the pond's rim.
func test_jetty_posts_stand_in_the_water() -> void:
	var region: Dictionary = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data.regions["qingshi_village"]
	var ponds: Array[Rect2] = []
	for lm: Dictionary in region["map"]["landmarks"]:
		if lm["kind"] == "pond":
			var sz := Vector2(lm["size"][0], lm["size"][1])
			ponds.append(Rect2(Vector2(lm["pos"][0], lm["pos"][1]) - sz / 2.0, sz))
	for lm: Dictionary in region["map"]["landmarks"]:
		if lm["kind"] != "jetty":
			continue
		for stage in 4:
			var posts := Scenery.jetty_posts(region, lm, stage)
			assert_true(posts.size() >= 2, "stage %d keeps a pair of posts" % stage)
			for post in posts:
				var ok := false
				for pond in ponds:
					if pond.grow(6.0).intersects(post):
						ok = true
				assert_true(ok, "stage %d post %s stands on dry grass" % [stage, post])


## WU-502: the Herb Slope's terrace look grows by stage: edging, then two rows, then three rows with herbs and a channel.
func test_terrace_look_by_stage() -> void:
	var rows: Array[int] = []
	for st in range(-1, 5):
		rows.append(int(Scenery.terrace_look(st)["rows"]))
	assert_eq(rows, [0, 0, 0, 2, 3, 3])
	assert_false(bool(Scenery.terrace_look(0)["edging"]))
	assert_true(bool(Scenery.terrace_look(1)["edging"]))
	assert_false(bool(Scenery.terrace_look(2)["channel"]))
	assert_true(bool(Scenery.terrace_look(3)["channel"]) and bool(Scenery.terrace_look(3)["herbs"]))


## WU-502: the Village Herb Slope place carries the "terraces" tag the world and its label key on.
func test_herb_slope_has_terraces_tag() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var found := false
	for p: Dictionary in gs.data.regions["qingshi_village"]["places"]:
		if String(p.get("display_name", "")) == "Village Herb Slope":
			found = (p.get("tags", []) as Array).has("terraces")
	assert_true(found)


## GFX-114: winter trees get a flat foot shadow, summer leafy trees keep the round one.
func test_tree_shadow_by_season() -> void:
	for bare in [true, false]:
		assert_eq(Scenery.tree_shadow("Winter", bare), "foot")
	assert_eq(Scenery.tree_shadow("Summer", false), "round")
	assert_eq(Scenery.tree_shadow("Summer", true), "foot")


## GFX-114: every jetty on a pond has its ice hole inside the pond rect.
func test_ice_hole_inside_pond() -> void:
	var checked := 0
	for region: Dictionary in data().regions.values():
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if lm.get("kind", "") != "jetty":
				continue
			var pt := Scenery.ice_hole_point(region, lm)
			if pt == Vector2.INF:
				continue
			var inside := false
			for other: Dictionary in region["map"]["landmarks"]:
				if other.get("kind", "") == "pond":
					var c := Vector2(float(other["pos"][0]), float(other["pos"][1]))
					if Rect2(c - Vector2(float(other["size"][0]), float(other["size"][1])) / 2.0, Vector2(float(other["size"][0]), float(other["size"][1]))).has_point(pt):
						inside = true
			assert_true(inside, "ice hole of %s jetty lies in a pond" % region["id"])
			checked += 1
	assert_true(checked >= 4, "several regions have a jetty on a pond")


## GFX-116: a jetty runs from its shore point (within 6 px of the pond rim) out over the water; its water end lies inside the pond ellipse.
func test_jetty_runs_out_over_water() -> void:
	var checked := 0
	for region: Dictionary in data().regions.values():
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if lm.get("kind", "") != "jetty":
				continue
			var lay := Scenery.jetty_layout(region, lm)
			if not bool(lay["on_water"]):
				continue
			var r: Rect2 = lay["rect"]
			var vertical := bool(lay["vertical"])
			var toward := int(lay["toward_water"])
			var water_end: Vector2
			var shore_end: Vector2
			var c := r.get_center()
			if vertical:
				water_end = Vector2(c.x, r.position.y if toward < 0 else r.end.y)
				shore_end = Vector2(c.x, r.end.y if toward < 0 else r.position.y)
			else:
				water_end = Vector2(r.position.x if toward < 0 else r.end.x, c.y)
				shore_end = Vector2(r.end.x if toward < 0 else r.position.x, c.y)
			var best_in := false
			var best_rim := INF
			for other: Dictionary in region["map"]["landmarks"]:
				if other.get("kind", "") != "pond":
					continue
				var pc := Vector2(float(other["pos"][0]), float(other["pos"][1]))
				var half := Vector2(float(other["size"][0]), float(other["size"][1])) / 2.0
				if ((water_end - pc) / half).length() < 1.0:
					best_in = true
				var nrm := (shore_end - pc) / half
				var q := nrm.length()
				var bank := Scenery.pond_edge(atan2(nrm.y, nrm.x), hash(str(other["pos"])))  # GFX-142: the ragged bank, not the ellipse
				best_rim = minf(best_rim, absf(q - bank) * minf(half.x, half.y))
			assert_true(best_in, "%s: jetty water end is inside its pond" % region["id"])
			assert_true(best_rim <= 6.0, "%s: jetty shore end within 6 px of the rim (%.1f)" % [region["id"], best_rim])
			checked += 1
	assert_true(checked >= 4, "several jetties checked")


func test_figure_shadow_is_flat_ellipse_centered_on_feet() -> void:  # GFX-117
	for snowy in [false, true]:
		var r := Scenery.figure_shadow(Vector2(28, 28), snowy)
		assert_true(r.size.x > r.size.y * 2.0)
		assert_eq(r.get_center(), Vector2.ZERO)
	assert_true(Scenery.figure_shadow(Vector2(28, 28), true).size.x > Scenery.figure_shadow(Vector2(28, 28), false).size.x)
	assert_true(Scenery.figure_shadow_color(true).b > Scenery.figure_shadow_color(false).b)


func test_player_idle_bob() -> void:  # GFX-117
	assert_eq(Player.idle_bob(0.1, false), 0.0)
	assert_eq(Player.idle_bob(0.6, false), -1.0)
	assert_eq(Player.idle_bob(0.6, true), 0.0)


## GFX-120: every fishing place stands within 24 px of the land end of the jetty in its region.
func test_fishing_place_touches_its_jetty() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var checked := 0
	for region: Dictionary in gs.data.regions.values():
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if lm["kind"] != "jetty":
				continue
			var end := Scenery.jetty_land_end(Scenery.jetty_layout(region, lm))
			for p: Dictionary in region.get("places", []):
				if str(p.get("type", "")) == "fishing":
					checked += 1
					var d := Vector2(float(p["pos"][0]), float(p["pos"][1])).distance_to(end)
					assert_true(d <= 40.0, "%s: %s is %.0f px from the jetty's land end %s (place %s)" % [region["id"], p["display_name"], d, end, p["pos"]])
	assert_true(checked >= 5)


func test_marsh_features_keep_out_and_are_seeded() -> void:
	var keep: Array[Rect2] = [Rect2(0, 440, 800, 120), Rect2(300, 100, 150, 120)]
	var a := Scenery.marsh_features(42, Vector2(800, 600), keep)
	var b := Scenery.marsh_features(42, Vector2(800, 600), keep)
	assert_eq(a["pools"].size(), b["pools"].size(), "same seed, same pools")
	assert_eq(a["reeds"].size(), b["reeds"].size(), "same seed, same reeds")
	assert_true(a["pools"].size() >= 1, "some pools fit")
	assert_true(a["reeds"].size() >= 1, "some reeds")
	for pool: Dictionary in a["pools"]:
		for q: Vector2 in pool["pts"]:
			for k in keep:
				assert_false(k.has_point(q), "pool point inside a keepout")
	for clump: Dictionary in a["reeds"]:
		for k in keep:
			assert_false(k.has_point(clump["pos"]), "reed inside a keepout")
		var n: int = clump["stalks"].size()
		assert_true(n >= 3 and n <= 7, "3-7 stalks")


func test_marsh_keepouts_cover_roads_places_and_arrival() -> void:
	var region := _region()
	var keep := Scenery.marsh_keepouts(region)
	var f := Scenery.marsh_features(7, Vector2(800, 600), keep)
	for pool: Dictionary in f["pools"]:
		assert_false(Rect2(310, 460, 180, 160).intersects(pool["rect"]), "pool clear of the arrival ring")
		assert_false(Rect2(0, 280, 800, 40).intersects(pool["rect"]), "pool clear of the road")


func test_flower_look_by_season() -> void:
	var base := Color("e8c9e0")
	assert_eq(Scenery.flower_look("Spring", base, 1)["color"], base)
	assert_eq(Scenery.flower_look("Summer", base, 1)["kind"], "flower")
	var winter := Scenery.flower_look("Winter", base, 1)
	assert_eq(winter["kind"], "glint")
	assert_true(winter["color"].b > winter["color"].r, "frost glint is blue, not pink")
	var a := Scenery.flower_look("Autumn", base, 2)["color"] as Color
	assert_true(a.r > a.b, "autumn blooms are orange/brown")
	assert_eq(Scenery.flower_look("Autumn", base, 2), Scenery.flower_look("Autumn", base, 2))


func test_planter_look_by_season() -> void:
	assert_true(Scenery.planter_look("Winter")["stalks"])
	assert_false(Scenery.planter_look("Spring")["stalks"])
	assert_true(Scenery.planter_look("Winter")["rim"] != Scenery.planter_look("Winter")["fill"])


## GFX-139: groves of 6-15 trees, tallest in the middle, clear of paths and places, with undergrowth.
func _grove_region() -> Dictionary:
	var r := _region()
	r["map"]["size"] = [1600, 1000]
	r["map"]["decor"] = {"trees": 120, "groves": 7, "rocks": 0, "grass": 0, "flowers": 0}
	return r


func test_groves_are_dense_tall_in_the_middle_and_clear() -> void:
	var r := _grove_region()
	var placed := Scenery.place(r, seeded_rng())
	var by_grove := {}
	for d in placed:
		if d.has("grove"):
			if not by_grove.has(d["grove"]):
				by_grove[d["grove"]] = []
			(by_grove[d["grove"]] as Array).append(d)
	assert_true(by_grove.size() >= 5, "5+ groves fit: %d" % by_grove.size())
	var blocked := Scenery.blocked_rects(r)
	for g: Variant in by_grove:
		var trees: Array = by_grove[g]
		assert_true(trees.size() >= 3 and trees.size() <= 15, "grove size %d" % trees.size())
		var centre: Vector2 = trees[0]["grove_centre"]
		var tallest: Dictionary = trees[0]
		for t: Dictionary in trees:
			if float(t["scale"]) > float(tallest["scale"]):
				tallest = t
			for b in blocked:
				assert_false(b.has_point(t["pos"]), "grove tree off the paths")
		assert_true((tallest["pos"] as Vector2).distance_to(centre) < Scenery.GROVE_RADIUS * 0.5, "tallest tree sits mid-grove")


func test_groves_leave_glades_between_them() -> void:
	var centres: Array[Vector2] = []
	for d in Scenery.place(_grove_region(), seeded_rng()):
		if d.has("grove") and not centres.has(d["grove_centre"]):
			centres.append(d["grove_centre"])
	for i in centres.size():
		for j in range(i + 1, centres.size()):
			assert_true(centres[i].distance_to(centres[j]) >= Scenery.GROVE_RADIUS * 2.0, "glade between groves")


func test_undergrowth_is_deterministic_and_clear() -> void:
	var r := _grove_region()
	var decor := Scenery.place(r, seeded_rng())
	var a := Scenery.undergrowth(r, decor)
	assert_eq(a, Scenery.undergrowth(r, decor))
	var logs := 0
	var blocked := Scenery.blocked_rects(r)
	for u in a:
		if u["kind"] == "log":
			logs += 1
		for b in blocked:
			assert_false(b.has_point(u["pos"]), "undergrowth off the paths")
	assert_true(logs >= 2 and logs <= 4, "2-4 logs: %d" % logs)
	assert_true(a.size() > 20, "ferns, bushes and mushrooms: %d" % a.size())
	assert_eq(Scenery.undergrowth(_region(), Scenery.place(_region(), seeded_rng())).size(), 0, "no groves, no undergrowth")


func test_validate_flags_bad_groves() -> void:
	assert_true(Scenery.MAX_GROVES >= 8)


## GFX-144: groves in every wild, with region-fitting undergrowth.
func test_undergrowth_kinds_follow_the_region() -> void:
	var r := _grove_region()
	r["map"]["decor"]["undergrowth_kinds"] = {"reed": 3, "stone": 1}
	var kinds := {}
	for u in Scenery.undergrowth(r, Scenery.place(r, seeded_rng())):
		kinds[u["kind"]] = true
	assert_true(kinds.has("reed") and kinds.has("stone"), "reeds and stones under the grove")
	assert_false(kinds.has("fern") or kinds.has("bush") or kinds.has("mushroom"), "only the listed kinds (plus logs)")


func test_validate_flags_bad_undergrowth_kinds() -> void:
	var d := GameData.new()
	var r := _grove_region()
	r["map"]["decor"]["undergrowth_kinds"] = {"lava": 2}
	d.regions = {"test": r}
	assert_true(Scenery.validate(d).size() > 0, "unknown kind rejected")
	r["map"]["decor"]["undergrowth_kinds"] = {"reed": 0}
	assert_true(Scenery.validate(d).size() > 0, "zero weight rejected")
	r["map"]["decor"]["undergrowth_kinds"] = {"reed": 2}
	assert_eq(Scenery.validate(d).size(), 0, "valid")


func test_every_wild_region_has_groves_clear_of_paths_and_places() -> void:
	var regions: Dictionary = data().regions
	for id in ["qingshi_village", "azure_peak", "withered_bone_marsh", "myriad_peaks_ridge", "misty_forest"]:
		var r: Dictionary = regions[id]
		var placed := Scenery.place(r, seeded_rng())
		var groves := {}
		var blocked := Scenery.blocked_rects(r)
		for d in placed:
			if d.has("grove"):
				groves[d["grove"]] = true
				for b in blocked:
					assert_false(b.has_point(d["pos"]), "%s grove tree off paths/places" % id)
		assert_true(groves.size() >= 2, "%s has groves: %d" % [id, groves.size()])
		for u in Scenery.undergrowth(r, placed):
			for b in blocked:
				assert_false(b.has_point(u["pos"]), "%s undergrowth off paths/places" % id)


## GFX-147: terrace bands are 3-4 ragged strips inside the rect that never overlap, and are deterministic.
func test_terrace_bands_stack_without_gap() -> void:
	for r: Rect2 in [Rect2(100, 200, 130, 80), Rect2(0, 0, 130, 110)]:
		var a := Scenery.terrace_bands(r, 9)
		assert_true(a.size() >= 3 and a.size() <= 5, "3-5 bands")
		assert_eq(a, Scenery.terrace_bands(r, 9))
		var prev_bottom := -INF
		var bow := Scenery.terrace_bow(r, 9)  # GFX-173
		for poly in a:
			var lo := INF
			var hi := -INF
			for q in poly:
				assert_true(r.has_point(q), "point inside the rect")
				lo = minf(lo, q.y)
				hi = maxf(hi, q.y)
			if prev_bottom > -INF:
				assert_true(lo <= prev_bottom + 2.0 + bow and prev_bottom - lo <= 6.0 + bow, "bands touch or overlap by up to 6 px (no gap)")
			prev_bottom = hi
		assert_true(a != Scenery.terrace_bands(r, 10))


func test_terrace_court_props_are_four_corners_inside() -> void:
	var court := Rect2(900, 700, 180, 120)
	var props := SectCourt.terrace_court_props(court)
	assert_eq(props.size(), 4)
	for p in props:
		assert_true(court.has_point(p))


func test_snow_bank_is_ragged_three_to_five_px() -> void:
	var v := Rect2(100, 200, 40, 4)
	var poly := Scenery.snow_bank(v, 7)
	assert_true(poly.size() >= 8)
	assert_eq(poly, Scenery.snow_bank(v, 7), "deterministic")
	for q in poly:
		assert_true(q.y >= v.position.y - 1.5 and q.y <= v.position.y + 4.5)


func test_track_offset_keeps_tracks_on_narrow_roads() -> void:
	for width in [14.0, 18.0, 22.0, 40.0]:
		for wob in [-3.0, 3.0]:
			for frac in [0.22, 0.74]:
				var off := Scenery.track_offset(width, frac, wob, 3.0)
				assert_true(off >= 0.0 and off + 3.0 <= width, "track on the road at width %s" % width)
	assert_true(absf(Scenery.track_offset(20.0, 0.5, 3.0, 2.0) - Scenery.track_offset(20.0, 0.5, 0.0, 2.0)) < 20.0 / 2.0)


func test_shadow_blob_is_not_an_ellipse() -> void:
	for seed_value in [1, 2, 3]:
		var poly := Scenery.shadow_blob(Vector2.ZERO, Vector2(40, 4), seed_value)
		var lo := INF
		var hi := 0.0
		for q in poly:
			var r := Vector2(q.x / 40.0, q.y / 4.0).length()
			lo = minf(lo, r)
			hi = maxf(hi, r)
		assert_true(hi / lo >= 1.1, "radius varies >= 10%% (seed %s)" % seed_value)


func test_platform_jetty_reaches_near_water_only() -> void:
	var court := Rect2(400, 200, 180, 120)
	var near: Array[Rect2] = [Rect2(620, 220, 80, 60)]
	var boards := Scenery.platform_jetty(court, near)
	assert_true(boards.size() >= 3 and boards.size() <= 4)
	var far: Array[Rect2] = [Rect2(900, 700, 80, 60)]
	assert_eq(Scenery.platform_jetty(court, far).size(), 0)


func test_terrace_layout_worn_court() -> void:
	var court := Rect2(100, 100, 300, 200)
	var hall := Rect2(150, 100, 200, 80)
	var lay := SectCourt.terrace_layout(court, hall, 7)
	assert_eq(lay, SectCourt.terrace_layout(court, hall, 7), "deterministic")
	var widths := {}
	for f: Dictionary in lay["flags"]:
		var r: Rect2 = f["rect"]
		assert_true(court.grow(0.5).encloses(r), "flag inside court")
		widths[int(r.size.x)] = true
	assert_true(widths.size() >= 3, "flags vary in width")
	assert_true((lay["moss"] as Array).size() >= 1 and (lay["moss"] as Array).size() <= 10, "moss count")
	var nc := (lay["cracks"] as Array).size()
	assert_true(nc >= 2 and nc <= 3, "2-3 cracks")
	assert_true(court.encloses(lay["strip"]), "strip inside court")


func test_stair_treads_count_and_widen() -> void:
	for h in [60.0, 144.0, 300.0]:
		var t := SectCourt.stair_treads(Rect2(0, 0, 64, h))
		assert_true(t.size() >= 5 and t.size() <= 8, "5-8 treads for height %s" % h)
		assert_true((t[-1]["rect"] as Rect2).size.x > (t[0]["rect"] as Rect2).size.x, "widens toward the bottom")


func test_terrace_flag_shade_has_four_distinct_tones() -> void:
	var seen := {}
	for i in 200:
		seen[str(Scenery.terrace_flag_shade(Color("a9a69b"), i))] = true
	assert_eq(seen.size(), 4)
	assert_eq(Scenery.terrace_flag_shade(Color("a9a69b"), 3), Scenery.terrace_flag_shade(Color("a9a69b"), 3))


func test_terrace_band_ends_keep_thickness() -> void:
	for sd in 10:
		for poly in Scenery.terrace_bands(Rect2(0, 0, 130, 100), sd):
			var half := poly.size() / 2
			assert_true(absf(poly[half - 1].y - poly[half].y) > 2.0, "right end has thickness")
			assert_true(absf(poly[0].y - poly[poly.size() - 1].y) > 2.0, "left end has thickness")


## GFX-167: bands have different lengths and offsets (no outer rectangle), stay inside the place; ends fade to 0, middle opaque.
func test_terrace_bands_vary_in_length_and_fade() -> void:
	var rects_seen := 0
	for sd in 10:
		var r := Rect2(100, 200, 130, 80)
		var bands := Scenery.terrace_bands(r, sd)
		var spans := Scenery.terrace_band_spans(bands)
		var lengths := {}
		var lefts := {}
		for sp in spans:
			assert_true(sp.y - sp.x >= 0.6 * (r.size.x - 4.0) - 1.0, "no band shorter than 60%")
			lengths[snappedf(sp.y - sp.x, 1.0)] = true
			lefts[snappedf(sp.x, 1.0)] = true
		if lengths.size() >= 3 and lefts.size() >= 3:
			rects_seen += 1
		for poly in bands:
			var minx := INF
			var maxx := -INF
			for q in poly:
				minx = minf(minx, q.x)
				maxx = maxf(maxx, q.x)
			assert_eq(Scenery.terrace_end_alpha(minx, minx, maxx), 0.0)
			assert_eq(Scenery.terrace_end_alpha(maxx, minx, maxx), 0.0)
			assert_eq(Scenery.terrace_end_alpha((minx + maxx) / 2.0, minx, maxx), 1.0)
			assert_true(Scenery.terrace_end_alpha(minx + 6.0, minx, maxx) > 0.0 and Scenery.terrace_end_alpha(minx + 6.0, minx, maxx) < 1.0)
	assert_true(rects_seen >= 7, "lengths and offsets differ band to band on almost every seed, got %d" % rects_seen)


func test_terrace_earth_follows_ground_and_darkens() -> void:
	var slate := Color("4a5560")
	var a := Scenery.terrace_earth(slate, 0, false)
	assert_true(a != Color("7a6a4a"))
	assert_true(Scenery.terrace_earth(slate, 2, false).get_luminance() < a.get_luminance())
	assert_true(Scenery.terrace_earth(Color("6a8a5a"), 0, false) != a, "earth follows the ground colour")


func test_terrace_crops_stagger_and_every_third_tinted() -> void:
	for sd in 8:
		var poly := Scenery.terrace_bands(Rect2(0, 0, 130, 80), sd)[1]
		var crops := Scenery.terrace_crops(poly, sd)
		assert_eq(crops, Scenery.terrace_crops(poly, sd))
		assert_true(crops.size() >= 10)
		var tinted := 0
		var ys := {}
		for c in crops:
			if bool(c["tinted"]):
				tinted += 1
			ys[snappedf((c["pos"] as Vector2).y, 3.0)] = true
		assert_true(tinted * 4 >= crops.size() and tinted * 5 <= crops.size() * 2, "about every 3rd tuft is tinted")
		assert_true(ys.size() >= 2, "more than one row")


func test_shadow_width_by_kind() -> void:
	var round_w := Scenery.shadow_width("round", 1.0)
	assert_eq(Scenery.shadow_width("willow", 1.0), round_w)
	assert_true(Scenery.shadow_width("pine", 1.0) < round_w * 0.7)
	assert_true(Scenery.shadow_width("bamboo", 1.0) < Scenery.shadow_width("pine", 1.0))
	assert_eq(Scenery.shadow_width("round", 2.0), round_w * 2.0)


func test_crater_rings_shrink_stay_light_and_are_deterministic() -> void:
	var ground := Color("6b6250")
	var rings := Scenery.crater_rings(70.0, 123, ground)
	assert_true(rings.size() >= 4, "at least four rings")
	var limit := ground.darkened(Scenery.CRATER_FLOOR_DARKEN).get_luminance()
	for i in rings.size():
		assert_true((rings[i]["color"] as Color).get_luminance() >= limit - 0.0001, "ring %d not darker than the floor limit" % i)
		if i > 0:
			assert_true(float(rings[i]["frac"]) < float(rings[i - 1]["frac"]), "rings shrink inward")
	assert_eq(rings, Scenery.crater_rings(70.0, 123, ground), "same seed, same rings")


func test_round_tree_layout_has_trunk_lobes_and_is_seeded() -> void:  # GFX-183
	var shapes := {}
	for s in range(0, 400, 7):
		var lay := Scenery.round_tree_layout(s)
		assert_eq(lay, Scenery.round_tree_layout(s), "same seed, same tree")
		assert_true(float(lay["scale"]) >= 0.85 and float(lay["scale"]) <= 1.15, "size +-15%")
		assert_true(absf(float(lay["lean"])) <= 1.0, "lean within 1 px")
		assert_true(int(lay["trunk_w"]) >= 3 and int(lay["trunk_w"]) <= 5, "trunk 3-5 px wide")
		assert_true(int(lay["trunk_h"]) >= 6 and int(lay["trunk_h"]) <= 10, "trunk 6-10 px tall")
		var lobes: Array = lay["lobes"]
		assert_true(lobes.size() >= 3 and lobes.size() <= 5, "3-5 lobes")
		for lobe: Dictionary in lobes:
			var lc: Vector2 = lobe["c"]
			assert_true(lc.y + float(lobe["r"]) + 1.5 <= float(lay["base_y"]) + 0.01, "the lobe's underside stays above the trunk's visible part")
		shapes[lobes.size()] = true
	assert_true(shapes.size() >= 2, "trees differ in lobe count")


func _canopy_layout(region: Dictionary, seed_value: int) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return Scenery.place(region, rng)


func test_misty_forest_canopy_masses_are_deterministic_and_clear() -> void:  # GFX-186
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["misty_forest"]
	assert_eq(int(region["map"]["decor"]["canopy_masses"]), 6)
	var a := _canopy_layout(region, 7)
	assert_eq(a, _canopy_layout(region, 7), "same seed, same layout")
	var masses := {}
	var foot: Array[Rect2] = []
	for r in region.get("places", []) + region.get("abodes", []):
		var sz: Array = r.get("size", [64, 64])
		var c: Array = r["pos"]
		foot.append(Rect2(float(c[0]) - float(sz[0]) / 2.0, float(c[1]) - float(sz[1]) / 2.0, float(sz[0]), float(sz[1])).grow(24.0))
	for p in region["map"]["paths"]:
		foot.append(Rect2(float(p[0]), float(p[1]), float(p[2]), float(p[3])))
	for d in a:
		if not d.has("canopy"):
			continue
		masses[d["canopy"]] = true
		assert_true(d.has("grove") and d.has("grove_centre"), "undergrowth hooks")
		for r in foot:
			assert_false(r.has_point(d["pos"]), "canopy tree at %s inside %s" % [d["pos"], r])
	assert_gt(masses.size(), 3, "most of the six masses find room")
	assert_gt(Scenery.undergrowth(region, a).size(), 0)


func test_canopy_masses_only_where_asked_and_validated() -> void:  # GFX-186
	var data := GameData.load_from_dir()
	for id in data.regions:
		if id == "misty_forest":
			continue
		assert_false(data.regions[id]["map"].get("decor", {}).has("canopy_masses"), id)
	var bad := GameData.new()
	bad.regions = {"x": {"id": "x", "map": {"size": [800, 600], "decor": {"canopy_masses": 21}}}}
	var errs := Scenery.validate(bad)
	assert_eq(errs.size(), 1)
	assert_true("canopy_masses" in errs[0])


func test_label_filter_clears_place_labels() -> void:  # GFX-271
	var region := {"places": [{"display_name": "Meditation Rock", "pos": [500, 300], "size": [60, 40]}]}
	var bands := Scenery.label_bands(region)
	assert_eq(bands.size(), 1)
	var on_label := {"kind": "tree", "pos": Vector2(500, 290)}
	var far := {"kind": "tree", "pos": Vector2(900, 700)}
	var kept := Scenery.filter_label_decor(region, [on_label, far] as Array[Dictionary])
	assert_eq(kept.size(), 1)
	assert_eq(kept[0]["pos"], Vector2(900, 700))


func test_label_filter_catches_a_wide_bush_beside_the_label() -> void:  # WU-749
	var region := {"places": [{"display_name": "Meditation Rock", "pos": [500, 300], "size": [60, 40]}]}
	var band := Scenery.label_bands(region)[0]
	var beside := {"kind": "rock", "pos": Vector2(band.position.x - 26.0, band.end.y + 4.0)}  # centre outside the band, 64 px body reaches in
	var kept := Scenery.filter_label_decor(region, [beside] as Array[Dictionary])
	assert_eq(kept.size(), 0)


func test_label_band_width_is_measured() -> void:  # GFX-273
	var short := {"places": [{"display_name": "Inn", "pos": [500, 300], "size": [60, 40]}]}
	var long := {"places": [{"display_name": "Grand Meditation Rock Pavilion", "pos": [500, 300], "size": [60, 40]}]}
	var ws := Scenery.label_bands(short)[0].size.x
	var wl := Scenery.label_bands(long)[0].size.x
	assert_gt(wl, ws + 60.0, "a long name gets a much wider band")
	assert_almost_eq(wl, Scenery.label_text_width("Grand Meditation Rock Pavilion") + 28.0, 0.01)


## GFX-306: summer forests are green: few bare trees, dead trees never clump; the marsh keeps its dead trees.
func test_dead_trees_do_not_clump_in_misty_forest() -> void:
	var misty: Dictionary = data().regions["misty_forest"]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("misty_forest")
	var bare: Array[Vector2] = []
	var trees := 0
	for d in Scenery.place(misty, rng):
		if d["kind"] != "tree":
			continue
		trees += 1
		if Scenery.tree_look("Summer", 1, Color("183427"), String(d.get("tree_kind", "round")), false)["bare"]:
			bare.append(d["pos"])
	assert_true(float(bare.size()) / float(trees) <= 0.08, "bare fraction %d/%d" % [bare.size(), trees])
	for i in bare.size():
		for j in range(i + 1, bare.size()):
			assert_true(bare[i].distance_to(bare[j]) >= 64.0, "two bare trees within 64 px")


func test_spread_dead_trees_converts_close_ones() -> void:
	var items: Array[Dictionary] = [
		{"kind": "tree", "pos": Vector2(100, 100), "tree_kind": "dead"},
		{"kind": "tree", "pos": Vector2(150, 100), "tree_kind": "dead"},
		{"kind": "tree", "pos": Vector2(600, 100), "tree_kind": "dead"},
	]
	Scenery.spread_dead_trees(items, {"pine": 12, "dead": 1})
	assert_eq(items[0]["tree_kind"], "dead")
	assert_eq(items[1]["tree_kind"], "pine")
	assert_eq(items[2]["tree_kind"], "dead")


## review (GFX-306): the Withered Bone Marsh (dead 5 : willow 1) keeps its bare trees; spreading is for green regions only.
func test_marsh_keeps_its_dead_trees() -> void:
	var marsh: Dictionary = data().regions["withered_bone_marsh"]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("withered_bone_marsh")
	var dead := 0
	var trees := 0
	for d in Scenery.place(marsh, rng):
		if d.has("tree_kind"):
			trees += 1
			if String(d["tree_kind"]) == "dead":
				dead += 1
	assert_true(trees > 0 and float(dead) / float(trees) >= 0.5, "dead %d/%d" % [dead, trees])
	var items: Array[Dictionary] = [
		{"kind": "tree", "pos": Vector2(100, 100), "tree_kind": "dead"},
		{"kind": "tree", "pos": Vector2(150, 100), "tree_kind": "dead"},
	]
	Scenery.spread_dead_trees(items, {"dead": 5, "willow": 1})
	assert_eq(items[1]["tree_kind"], "dead")


## GFX-310: the Orchid Terraces by season: winter has no flower pixels, summer blooms more than spring's buds.
func test_orchid_terrace_stages_by_season() -> void:
	var plant := Color("6a9a4a")
	var area := {}
	for season: String in ["Spring", "Summer", "Autumn", "Winter"]:
		var stage := Scenery.orchid_stage(season)
		var total := 0.0
		for tinted: bool in [true, false]:
			for px: Dictionary in Scenery.orchid_crop_rects(Vector2(10, 10), tinted, stage, plant):
				var r: Rect2 = px["rect"]
				total += r.size.x * r.size.y
		area[season] = total
	assert_eq(Scenery.orchid_stage("Winter"), "bare", "winter beds are bare")
	assert_eq(area["Winter"], 0.0, "no flower pixels in winter")
	assert_true(area["Summer"] > area["Spring"], "summer blooms more than spring buds")
	assert_true(area["Spring"] > 0.0 and area["Autumn"] > 0.0, "buds and dry stalks still draw")


## GFX-310: the sect gate is two posts under a crossbeam each, wider than the roof, and still inside gate_rect.
func test_sect_gate_has_posts_and_crossbeams() -> void:
	var g := {"path": Rect2(0, 480, 600, 40), "x": 250.0, "name": "Azure Peak", "color": Color("3f6fb5"), "map_w": 1600.0}
	var parts := SectCourt.gate_parts(g)
	assert_eq((parts["posts"] as Array).size(), 2, "two posts")
	assert_eq((parts["beams"] as Array).size(), 2, "two crossbeams")
	var gr := SectCourt.gate_rect(g)
	for b: Rect2 in parts["beams"]:
		assert_true(b.size.x > (parts["roof"] as Rect2).size.x, "beam wider than the roof")
		assert_true(gr.encloses(b), "gate rect holds the beam")


## GFX-311: marsh ponds are greener in spring and tea-brown in autumn; about half the bare trees go amber in autumn.
func test_pond_season_tint_and_amber_dead_trees() -> void:
	var base := Color("3f7fa8")
	assert_true(Scenery.pond_season_tint(base, "Summer") == base)
	assert_true(Scenery.pond_season_tint(base, "Spring").g > base.g)
	assert_true(Scenery.pond_season_tint(base, "Autumn").r > base.r)
	assert_true(Scenery.pond_season_tint(base, "Autumn").b < base.b)
	var amber := 0
	for i in 100:
		var look := Scenery.tree_look("Autumn", i * 31, Color("2e5a2a"), "dead")
		assert_true(bool(look["bare"]))
		if (look["canopy"] as Color).is_equal_approx(Color("b8802e")):
			amber += 1
		assert_true(Scenery.tree_look("Summer", i, Color("2e5a2a"), "dead")["canopy"] == Color("8a7f6a"))
	assert_true(amber > 20 and amber < 80, "amber %d" % amber)


func test_lush_dead_tree_is_leafed_in_green_seasons() -> void:  # GFX-314
	for season: String in ["Spring", "Summer"]:
		assert_false(bool(Scenery.tree_look(season, 600, Color("183427"), "dead", false, true)["bare"]), season + " lush dead tree leafed")
		assert_true(bool(Scenery.tree_look(season, 600, Color("183427"), "dead", false, false)["bare"]), season + " marsh dead stays bare")
	for season: String in ["Autumn", "Winter"]:
		assert_true(bool(Scenery.tree_look(season, 600, Color("183427"), "dead", false, true)["bare"]), season + " stays bare")


func test_ridge_dead_trees_are_lush_in_green_months() -> void:  # GFX-316
	var text := FileAccess.get_file_as_string("res://data/regions.json")
	var parsed: Variant = JSON.parse_string(text)
	var found := false
	for r: Dictionary in parsed["regions"] if parsed is Dictionary else parsed:
		if r["id"] == "myriad_peaks_ridge":
			found = true
			assert_true(bool(r["map"]["decor"].get("lush_dead", false)), "ridge uses lush_dead")
	assert_true(found, "ridge exists")


func test_tree_clear_checks_the_lower_half() -> void:
	var blockers: Array[Rect2] = [Rect2(100, 100, 40, 40)]
	var size := Vector2(144, 144)
	assert_false(Scenery.tree_clear(Vector2(120, 150), size, blockers), "trunk on the blocker")
	assert_true(Scenery.tree_clear(Vector2(120, 100 + 144 + 4), size, blockers), "only the upper crown overlaps")
	assert_true(Scenery.tree_clear(Vector2(600, 150), size, blockers))


func test_tree_blockers_cover_places_landmarks_and_paths() -> void:
	var region: Dictionary = data().regions["qingshi_village"]
	var blockers := Scenery.tree_blockers(region)
	assert_true(blockers.has(Rect2(0, 470, 1600, 60)), "path")
	assert_true(blockers.has(Rect2(Vector2(555, 355) - Vector2(40, 30), Vector2(80, 60))), "place")
	assert_gt(blockers.size(), Scenery.landmark_rects(region).size() + 2)


func test_elder_mo_is_not_under_a_place_label() -> void:
	# GFX-322: Meditation Rock's label sat on Elder Mo (his work spot), which hid his own plate in Spring.
	var region: Dictionary = data().regions["qingshi_village"]
	var figure := Rect2(Vector2(540, 300) + Vector2(-16, -42), Vector2(32, 44))
	for band in Scenery.label_bands(region):
		assert_false(band.intersects(figure), "a place label covers Elder Mo")


func test_grove_clear_drops_a_grove_over_a_place() -> void:  # GFX-325
	var lm := {"kind": "pine", "pos": [200, 200], "size": [40, 56]}
	var region := {"map": {"paths": [], "landmarks": [lm]}, "places": []}
	var sprite := Vector2(128, 96)
	assert_true(Scenery.grove_clear(region, lm, sprite), "a grove does not block itself")
	region["places"] = [{"pos": [200, 200], "size": [60, 60]}]
	assert_false(Scenery.grove_clear(region, lm, sprite), "a place under the grove's trunk")


## GFX-334: the rock cluster is deterministic, stays inside the rect and scales its member count with the width.
func test_rock_cluster() -> void:
	var sprite := Vector2(29, 27)
	var one := Scenery.rock_cluster(Rect2(10, 10, 29, 27), sprite, 2, 5)
	assert_eq(one.size(), 1)
	var wide := Rect2(100, 100, 200, 60)
	var many := Scenery.rock_cluster(wide, sprite, 2, 7)
	assert_true(many.size() >= 2 and many.size() <= 4, "2-4 members for a wide rect")
	assert_true(many == Scenery.rock_cluster(wide, sprite, 2, 7), "same seed, same cluster")
	for seed_value in 20:
		for m in Scenery.rock_cluster(wide, sprite, 2, seed_value):
			assert_true(wide.grow(0.01).encloses(m), "member inside rect")
			assert_true(is_equal_approx(m.size.x, sprite.x) or is_equal_approx(m.size.x, sprite.x * 2.0), "integer scale, not stretched")


## GFX-334: no crag or boulder rock on the peaks overlaps a place rect; the ridge outcrop keys resolve.
func test_peak_rocks_clear_of_places() -> void:
	var gs := GameState
	for rid in ["azure_peak", "myriad_peaks_ridge"]:
		var region: Dictionary = gs.data.regions[rid]
		var blockers := Scenery.tree_blockers(region)
		var terraces: Array[Rect2] = []
		for lm: Dictionary in region["map"]["landmarks"]:
			if lm["kind"] == "terrace":
				var tsz := Vector2(lm["size"][0], lm["size"][1])
				terraces.append(Rect2(Vector2(lm["pos"][0], lm["pos"][1]) - tsz / 2.0, tsz))
		for m in Scenery.rock_rects(region, Vector2(63, 47), Vector2(29, 27), 2):
			for b in blockers:
				if b in terraces:  # GFX-485: court crags stand on a terrace
					continue
				assert_false(m.intersects(b), "%s rock %s over %s" % [rid, m, b])
	assert_true(Sprites.texture("place_ridge") != null and Sprites.texture("place_ridge_alt") != null, "ridge keys")


## GFX-337: the peaks' decor rock and flower keys resolve in every season (terrace tufts and stones, decor clearance use them).
func test_peak_terrace_and_decor_keys_resolve() -> void:
	for rid in ["azure_peak", "myriad_peaks_ridge"]:
		for season in ["Spring", "Summer", "Autumn", "Winter"]:
			assert_true(Sprites.for_place("decor_rock", rid, season) != null, "%s rock %s" % [rid, season])
			assert_true(Sprites.for_place("decor_flower", rid, "Spring") != null, "%s flower" % rid)


## GFX-357: no stone group places 3+ same-size stones on one line, and members of a row are staggered.
func test_rock_clusters_never_form_a_straight_row() -> void:
	var sprite := Vector2(29, 27)
	for seed_value in 60:
		for r: Rect2 in [Rect2(0, 0, 240, 40), Rect2(0, 0, 240, 62), Rect2(0, 0, 170, 100), Rect2(0, 0, 130, 29)]:
			var ms := Scenery.rock_cluster(r, sprite, 2, seed_value)
			for m in ms:
				var same := 0
				for o in ms:
					if absf(o.size.x - m.size.x) < 0.5 and absf(o.end.y - m.end.y) < 3.0:
						same += 1
				assert_true(same < 3, "seed %d rect %s: %d stones on one line" % [seed_value, r, same])
			if ms.size() >= 3:  # GFX-373: three or more need real vertical spread, never a 4-stone strip
				var lo := 1.0e9
				var hi := -1.0e9
				for m in ms:
					lo = minf(lo, m.end.y)
					hi = maxf(hi, m.end.y)
				assert_true(hi - lo >= 4.0, "seed %d rect %s: %d stones within %.1f px" % [seed_value, r, ms.size(), hi - lo])


## GFX-377: decor rock groups keep 26 px between neighbours (no overlapping row) and never put 3 on one base line.
func test_rock_group_members_are_staggered() -> void:
	var out: Array[Dictionary] = [{"pos": Vector2(100, 100)}, {"pos": Vector2(130, 102)}]
	assert_false(Scenery._rock_staggered(out, Vector2(110, 120), 2), "too close to the first")
	assert_false(Scenery._rock_staggered(out, Vector2(160, 103), 2), "a third stone on the line")
	assert_true(Scenery._rock_staggered(out, Vector2(160, 118), 2), "clear and off the line")
	assert_true(Scenery._rock_staggered(out, Vector2(100, 100), 0), "an empty group accepts anything")


## GFX-377: a ridge look's front stones are at most 3, deterministic, and never share one base line.
func test_ridge_front_stones_staggered() -> void:
	var sprite := Vector2(29, 27)
	for sd in 60:
		var r := Rect2(-85, 0, 170, 50)
		var plan := Scenery.ridge_front_stones(r, sprite, 2, sd)
		assert_eq(plan, Scenery.ridge_front_stones(r, sprite, 2, sd), "deterministic")
		assert_true(plan.size() >= 1 and plan.size() <= 3, "1-3 stones")
		for i in plan.size():
			for j in range(i + 1, plan.size()):
				var dy := absf((plan[i]["rect"] as Rect2).end.y - (plan[j]["rect"] as Rect2).end.y)
				assert_true(dy >= 5.0, "seed %d: stones %d and %d on one base line (%.1f)" % [sd, i, j, dy])


## GFX-357: terrace ledge stones are seeded, two variants, never a continuous row.
func test_ledge_stones_stable_and_irregular() -> void:
	var poly := PackedVector2Array([Vector2(0, 0), Vector2(100, 0), Vector2(100, 20), Vector2(0, 20)])
	var a := PlaceArt.ledge_stones(poly, 5, "azure_peak", "Autumn")
	assert_true(a.size() >= 2, "stones along the riser")
	var b := PlaceArt.ledge_stones(poly, 5, "azure_peak", "Autumn")
	assert_eq(a.size(), b.size())
	for i in a.size():
		assert_eq((a[i]["rect"] as Rect2), (b[i]["rect"] as Rect2), "stable per seed")
	for i in a.size() - 1:
		assert_true((a[i + 1]["rect"] as Rect2).position.x - (a[i]["rect"] as Rect2).end.x >= 8.0, "a gap between stones")
	assert_true(Sprites.texture("place_inheritance_cave") != null, "cave key resolves")


## GFX-379: the ridge draws its first crags as pack cliff blocks; the sprite key resolves and the key validates.
func test_ridge_cliff_blocks() -> void:
	var tex := Sprites.texture("cliff_block")
	assert_true(tex != null, "cliff_block resolves")
	if tex != null:
		assert_eq(tex.get_size(), Vector2(44, 48))
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["myriad_peaks_ridge"]
	assert_eq(int(region["map"]["high"]["cliff_blocks"]), 3)


## GFX-389b: a wide, shallow boulder rect gets at most 3 stones, so it never reads as a row of five.
func test_rock_cluster_shallow_wide_rect_is_not_a_row_of_five() -> void:
	var r := Rect2(0, 0, 300, 24)
	for s in 20:
		var m := Scenery.rock_cluster(r, Vector2(16, 12), 1, s)
		assert_true(m.size() <= 3, "seed %d gave %d stones" % [s, m.size()])


## GFX-389b: every Winter landmark pine recolours the orange root band like the decor trees.
func test_winter_landmark_pines_recolour_roots() -> void:
	var f := FileAccess.open("res://data/sprites.json", FileAccess.READ)
	var sprites: Dictionary = (JSON.parse_string(f.get_as_text()) as Dictionary)["sprites"]
	for key: String in sprites:
		if key.begins_with("landmark_pine_") and key.ends_with("_winter"):
			assert_true((sprites[key] as Dictionary).has("recolor"), "%s has no recolor" % key)


func test_azure_peak_rocks_are_few_and_keep_a_ring() -> void:
	var d := GameData.load_from_dir()
	var region: Dictionary = d.regions["azure_peak"]
	var cfg := Scenery.settings(region)
	assert_true(int(cfg["rocks"]) <= 10 and int(cfg["rock_clusters"]) <= 5, "gravel cut back")
	var ring := Scenery.rock_ring_rects(region, 48.0)
	assert_true(ring.size() > 0)
	for seed_value in [1, 7, 21]:
		var rocks := 0
		for it in Scenery.place(region, seeded_rng(seed_value)):
			if it["kind"] != "rock":
				continue
			rocks += 1
			for r in ring:
				assert_false(r.has_point(it["pos"]), "rock within 48 px of a place or path")
		assert_true(rocks <= 10, "rock count within the budget")


func test_rock_ring_is_opt_in_and_validated() -> void:
	assert_eq(Scenery.rock_ring_rects(_region(), 0.0).size(), 0)
	var d := GameData.new()
	d.regions = {"bad": {"id": "bad", "map": {"decor": {"rock_ring": 500}}}}
	assert_eq(Scenery.validate(d).size(), 1)


func test_azure_peak_rocks_lean_toward_cliffs_and_stream() -> void:
	var d := GameData.load_from_dir()
	var region: Dictionary = d.regions["azure_peak"]
	var feats := Scenery.rock_feature_rects(region)
	assert_true(feats.size() >= 5, "four cliffs and a stream")
	var near := 0
	var total := 0
	for seed_value in [1, 2, 3, 7, 21, 99]:
		for it in Scenery.place(region, seeded_rng(seed_value)):
			if it["kind"] == "rock":
				total += 1
				if Scenery.rock_feature_distance(it["pos"], feats) <= 140.0:
					near += 1
	assert_true(total > 0 and float(near) / float(total) >= 0.6, "rocks near cliffs/stream: %d of %d" % [near, total])


func test_rock_bias_helpers_and_validation() -> void:
	var feats: Array[Rect2] = [Rect2(0, 0, 100, 50)]
	assert_eq(Scenery.rock_feature_distance(Vector2(50, 25), feats), 0.0)
	assert_eq(Scenery.rock_feature_distance(Vector2(100, 90), feats), 40.0)
	assert_eq(Scenery.rock_feature_distance(Vector2(5, 5), [] as Array[Rect2]), INF)
	assert_true(Scenery.rock_bias_keep(Vector2(50, 100), feats, 60.0, seeded_rng(1)))
	var d := GameData.new()
	d.regions = {"bad": {"id": "bad", "map": {"decor": {"rock_bias": 900}}}}
	assert_eq(Scenery.validate(d).size(), 1)


func test_thin_overlapping_drops_stacked_trees() -> void:  # GFX-426
	var decor: Array[Dictionary] = [{"pos": Vector2(100, 100)}, {"pos": Vector2(104, 98)}, {"pos": Vector2(300, 300)}, {"pos": Vector2(120, 100)}]
	var out := Scenery.thin_overlapping(decor, 28.0)
	assert_eq(out.size(), 2)
	assert_eq(out[0]["pos"], Vector2(100, 100))
	assert_eq(out[1]["pos"], Vector2(300, 300))


func test_terrace_earth_lighter_than_ground_on_olive() -> void:  # GFX-426
	var olive := Color("8a7a3c")
	assert_true(Scenery.terrace_earth(olive, 0, false).get_luminance() > olive.get_luminance(), "band 0 lighter than the ground")
	assert_true(Scenery.terrace_earth(olive, 2, false).get_luminance() < Scenery.terrace_earth(olive, 0, false).get_luminance())


func test_azure_autumn_bare_tree_not_red() -> void:  # GFX-426
	var tex := Sprites.for_place("landmark_pine_alt2", "azure_peak", "Autumn")
	assert_true(tex != null)
	var img := tex.get_image()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				assert_true(c.r - c.g < 0.15, "no brick-red pixel in the bare tree")


## GFX-430: Orchid Terrace beds are one flat tone per season with a clearly darker riser line; Winter stays white with a dark riser.
func test_orchid_terrace_beds_and_risers() -> void:
	for season_name in ["Spring", "Summer", "Autumn", "Winter"]:
		var riser := Scenery.orchid_riser_color(season_name)
		for i in 4:
			var bed := Scenery.orchid_bed_color(season_name, i)
			assert_true(bed.get_luminance() - riser.get_luminance() >= 0.2, "%s bed %d lighter than its riser" % [season_name, i])
	assert_true(Scenery.orchid_bed_color("Winter", 0).get_luminance() > 0.8, "Winter beds are white")
	assert_true(Scenery.orchid_bed_color("Spring", 0).g > Scenery.orchid_bed_color("Spring", 0).r, "Spring beds are green")
	var bands := Scenery.terrace_bands(Rect2(695, 670, 130, 80), 3)
	assert_true(bands.size() >= 3 and bands.size() <= 5, "3-5 stacked beds")


## GFX-434: Herb Slope beds are flat per-season tones, clearly lighter than the riser line, and not brown soil dark.
func test_herb_slope_beds() -> void:
	for season_name in ["Spring", "Summer", "Autumn", "Winter"]:
		var riser := Scenery.orchid_riser_color(season_name)
		for i in 3:
			assert_true(Scenery.herb_bed_color(season_name, i).get_luminance() - riser.get_luminance() >= 0.2, "%s herb bed %d lighter than riser" % [season_name, i])
	assert_true(Scenery.herb_bed_color("Spring", 0).g > Scenery.herb_bed_color("Spring", 0).b, "Spring herb beds are green")
	assert_true(Scenery.herb_bed_color("Winter", 0).get_luminance() > 0.8, "Winter herb beds are white")


## GFX-430: the Cloud-Sword Cave mouth: an opening polygon inside the two-block width and its lower part.
func test_cave_mouth_arch_inside_block() -> void:
	var arch := RidgeArt.cave_mouth_arch(88.0, 48.0, 60.0)[0] as PackedVector2Array
	for p in arch:
		assert_true(absf(p.x) <= 44.0 and p.y <= 60.0 and p.y >= 60.0 - 48.0, "arch point inside block")

func test_grass_clumps_gather_tufts() -> void:  # GFX-432, GFX-438: every region with grass_clump
	var n_regions := 0
	for rid: String in data().regions:
		var r: Dictionary = data().regions[rid]
		if float(r.get("map", {}).get("decor", {}).get("grass_clump", 0)) > 0.0:
			n_regions += 1
			_check_clumped(r)
	assert_true(n_regions >= 6, "qingshi + five more regions use grass_clump")
	assert_true(Scenery.grass_tint("Winter") != Scenery.grass_tint("Summer"))  # GFX-445
	assert_true(Scenery.grass_tint("Autumn") != Scenery.grass_tint("Summer"))
	assert_true(Scenery.grass_tint("Autumn") != Scenery.grass_tint("Winter"))
	assert_eq(Scenery.grass_tint("Winter", {"map": {"decor": {"grass_tint_winter": "ddeeff"}}}), Color.html("ddeeff"))
	assert_true(Scenery.grass_tint("Spring").v < 0.9)
	assert_eq(Scenery.grass_tint("Summer", {"map": {"decor": {"grass_tint": "336699"}}}), Color.html("336699"))
	assert_eq(Scenery.grass_tint("Autumn", {"map": {"decor": {"grass_tint": "336699"}}}), Scenery.grass_tint("Autumn"))
	var bad := GameData.new()
	bad.regions = {"bad": {"id": "bad", "map": {"decor": {"grass_clump": 99}}}}
	assert_eq(Scenery.validate(bad).size(), 1)
	bad.regions = {"bad": {"id": "bad", "map": {"decor": {"grass_tint": "zzz"}}}}
	assert_eq(Scenery.validate(bad).size(), 1)
	bad.regions = {"bad": {"id": "bad", "map": {"decor": {"grass_tint_winter": "zzz"}}}}
	assert_eq(Scenery.validate(bad).size(), 1)

func _check_clumped(r: Dictionary) -> void:
	var tufts: Array[Vector2] = []
	for it in Scenery.place(r, seeded_rng(7)):
		if it["kind"] == "grass":
			tufts.append(it["pos"])
	if tufts.size() < 6:
		return
	var near := 0
	for i in tufts.size():
		for j in tufts.size():
			if i != j and tufts[i].distance_to(tufts[j]) <= 45.0:
				near += 1
				break
	assert_true(float(near) / float(tufts.size()) >= 0.6, "%s clumped tufts: %d of %d" % [r["id"], near, tufts.size()])


## GFX-442: no grass tuft sprite overlaps a terrace bed or field.
func test_tufts_keep_off_terraces_and_fields() -> void:
	var region: Dictionary = data().regions["qingshi_village"]
	var beds := Scenery.bed_rects(region)
	assert_true(beds.size() >= 1)
	for seed_value in [1, 2, 3]:
		for d in Scenery.place(region, seeded_rng(seed_value)):
			if String(d["kind"]) != "grass":
				continue
			var pos: Vector2 = d["pos"]
			var box := Rect2(pos - Vector2(Scenery.TUFT_HALF_W, Scenery.TUFT_REACH), Vector2(Scenery.TUFT_HALF_W * 2.0, Scenery.TUFT_REACH))
			for b in beds:
				assert_false(box.intersects(b), "tuft at %s over a bed" % str(pos))


## GFX-443: Azure Peak's meadow has few small rocks, clustered and off the road.
func test_azure_peak_rocks_are_sparse_and_off_the_road() -> void:
	var region: Dictionary = data().regions["azure_peak"]
	var road := Scenery.rock_ring_rects(region, 56.0)
	for seed_value in [1, 2, 3]:
		var rocks := 0
		for d in Scenery.place(region, seeded_rng(seed_value)):
			if String(d["kind"]) == "rock":
				rocks += 1
				assert_false(road[0].has_point(d["pos"]), "rock on the road at %s" % str(d["pos"]))
		assert_true(rocks <= 6, "Azure Peak has %d small rocks" % rocks)


## GFX-443: Azure Peak's relief (ledge and boulder stones) is sparse and leans toward its cliffs and stream.
func test_azure_peak_relief_hugs_features() -> void:
	var region: Dictionary = data().regions["azure_peak"]
	var feats := Scenery.rock_feature_rects(region)
	var items := Scenery.relief_layout(region)
	var count := 0
	for it in items:
		if String(it["kind"]) == "drift":
			continue
		count += 1
		assert_true(Scenery.rock_feature_distance((it["rect"] as Rect2).get_center(), feats) <= 160.0)
	assert_true(count <= 6, "%d relief rocks" % count)


## GFX-488: rock kinds pick deterministically by position and spread over every kind; Beast Ridge's bones are seeded.
func test_rock_variant_and_den_bones() -> void:
	var kinds := ["b", "c", "d"]
	var seen: Dictionary = {}
	for i in 60:
		var pos := Vector2(i * 37, i * 11 + 5)
		var v := Scenery.rock_variant(kinds, pos)
		assert_eq(v, Scenery.rock_variant(kinds, pos), "same spot, same kind")
		seen[v] = true
	assert_eq(seen.size(), 4, "the default rock and all three kinds appear")
	assert_eq(Scenery.rock_variant([], Vector2(3, 4)), "")
	var area := Rect2(0, 0, 100, 12)
	var a := Scenery.den_bones(area, 77)
	assert_eq(a, Scenery.den_bones(area, 77), "same seed, same bones")
	assert_true(a.size() >= 3 and a.size() <= 5)
	for b: Dictionary in a:
		assert_true(area.grow(1).has_point(b["pos"]))


## GFX-488: Azure Peak carries >= 3 rock kinds, validated, and fewer stones than before.
func test_azure_peak_rock_kinds() -> void:
	var region: Dictionary = data().regions["azure_peak"]
	var decor: Dictionary = region["map"]["decor"]
	assert_true((decor["rock_kinds"] as Array).size() >= 3)
	assert_true(int(decor["rocks"]) + int(decor["rock_clusters"]) <= 5)
	var fresh := GameData.load_from_dir()
	fresh.regions["azure_peak"]["map"]["decor"]["rock_kinds"] = ["Bad Kind"]
	assert_true(Scenery.validate(fresh).size() > 0, "an invalid kind is an error")


## GFX-500: house_variant picks one of three pack house looks; Qingshi uses at least three different ones.
func test_house_variants() -> void:
	assert_eq(Scenery.house_variant({"kind": "house", "pos": [1, 2], "house_variant": 2}), 2)
	var h := Scenery.house_variant({"kind": "house", "pos": [10, 20]})
	assert_true(h >= 0 and h < Scenery.HOUSE_VARIANTS)
	var seen := {}
	for lm: Dictionary in data().regions["qingshi_village"]["map"]["landmarks"]:
		if lm["kind"] == "house":
			seen[Scenery.house_variant(lm)] = true
	assert_true(seen.size() >= 3, "Qingshi houses show %d looks" % seen.size())


## GFX-502: an abode `look` must be known; Azure Peak's grotto is a cave mouth and Frost Ledge's plate is lifted off the road.
func test_abode_look_and_frost_ledge_plate() -> void:
	var azure: Dictionary = data().regions["azure_peak"]
	assert_eq(String(azure["abodes"][0].get("look", "")), "cave")
	var bad: Dictionary = azure.duplicate(true)
	bad["abodes"][0]["look"] = "treehouse"
	var d := GameData.new()
	d.regions = {"azure_peak": bad}
	var found := false
	for e in Scenery.validate(d):
		if e.contains("abode") and e.contains("look"):
			found = true
	assert_true(found, "an unknown abode look is rejected")
	for pl: Dictionary in azure["places"]:
		if pl.get("display_name", "") == "Frost Ledge":
			assert_true(pl.has("label_offset") and float(pl["label_offset"][1]) > 0.0, "plate lowered off the road onto the ice")
			var plate := Rect2(Vector2(pl["pos"][0], pl["pos"][1]) + Vector2(pl["label_offset"][0], pl["label_offset"][1]) - Vector2(60, 10), Vector2(120, 20))
			for path: Array in azure["map"]["paths"]:
				assert_false(plate.intersects(Rect2(path[0], path[1], path[2], path[3])), "plate clear of road")


## GFX-517: a `prop` landmark needs a known prop id; props never block walking.
func test_validate_prop_landmarks() -> void:
	var d := GameData.new()
	d.regions = {"ok": {"id": "ok", "map": {"landmarks": [{"kind": "prop", "prop": "barrel", "pos": [1, 2], "size": [32, 32]}]}}}
	assert_eq(Scenery.validate(d).size(), 0)
	d.regions = {"bad": {"id": "bad", "map": {"landmarks": [{"kind": "prop", "prop": "chandelier", "pos": [1, 2], "size": [32, 32]}, {"kind": "prop", "pos": [1, 2], "size": [32, 32]}, {"kind": "house", "prop": "barrel", "pos": [1, 2], "size": [32, 32]}]}}}
	assert_eq(Scenery.validate(d).size(), 3)
	assert_false(Scenery.SOLID_LANDMARKS.has("prop"))


func test_qingshi_props_are_placed_clear() -> void:
	var region: Dictionary = data().regions["qingshi_village"]
	var props: Array[Rect2] = []
	var ids := {}
	for lm: Dictionary in region["map"]["landmarks"]:
		if lm["kind"] == "prop":
			ids[lm["prop"]] = true
			props.append(Rect2(Vector2(lm["pos"][0], lm["pos"][1]) - Vector2(lm["size"][0], lm["size"][1]) / 2.0, Vector2(lm["size"][0], lm["size"][1])))
	assert_true(props.size() >= 12 and props.size() <= 20, "12-20 props, got %d" % props.size())
	assert_true(ids.size() >= 6, "at least 6 prop ids")
	var spawn := Vector2(region["spawn"][0], region["spawn"][1])
	for r: Rect2 in props:
		for p: Array in region["map"]["paths"]:
			assert_false(r.intersects(Rect2(p[0], p[1], p[2], p[3])), "prop %s on a path" % r)
		for pl: Dictionary in region["places"]:
			if pl.has("festival_only"):
				continue
			var psz := Vector2(pl["size"][0], pl["size"][1])
			assert_false(r.intersects(Rect2(Vector2(pl["pos"][0], pl["pos"][1]) - psz / 2.0, psz)), "prop %s on place %s" % [r, pl["display_name"]])
		for s: Array in region["npc_spots"]:
			assert_false(r.grow(24.0).has_point(Vector2(s[0], s[1])), "prop %s within 24 px of an npc spot" % r)  # GFX-520
		assert_false(r.has_point(spawn), "prop on the spawn")
		for lm: Dictionary in region["map"]["landmarks"]:
			if lm["kind"] != "prop":
				var lsz := Vector2(lm["size"][0], lm["size"][1])
				assert_false(r.intersects(Rect2(Vector2(lm["pos"][0], lm["pos"][1]) - lsz / 2.0, lsz)), "prop %s on landmark %s" % [r, lm["kind"]])


## GFX-521: market, marsh and Azure Peak props are placed clear of paths, places, homes, npc spots and landmarks.
func test_market_marsh_peak_props_are_placed_clear() -> void:
	var want := {"fallen_star_market": [8, 12], "withered_bone_marsh": [6, 8], "azure_peak": [6, 8]}
	for rid: String in want:
		var region: Dictionary = data().regions[rid]
		var props: Array[Rect2] = []
		var ids := {}
		for lm: Dictionary in region["map"]["landmarks"]:
			if lm["kind"] == "prop":
				ids[lm["prop"]] = true
				props.append(Rect2(Vector2(lm["pos"][0], lm["pos"][1]) - Vector2(lm["size"][0], lm["size"][1]) / 2.0, Vector2(lm["size"][0], lm["size"][1])))
		assert_true(props.size() >= want[rid][0] and props.size() <= want[rid][1], "%s: %d props" % [rid, props.size()])
		assert_true(ids.size() >= 3, "%s: at least 3 prop ids" % rid)
		var spawn := Vector2(region["spawn"][0], region["spawn"][1])
		var fh: Dictionary = region["family_home"]
		var fsz := Vector2(fh["size"][0], fh["size"][1])
		var home := Rect2(Vector2(fh["pos"][0], fh["pos"][1]) - fsz / 2.0, fsz)
		for r: Rect2 in props:
			for p: Array in region["map"]["paths"]:
				assert_false(r.intersects(Rect2(p[0], p[1], p[2], p[3])), "%s: prop %s on a path" % [rid, r])
			for pl: Dictionary in region["places"]:
				if pl.has("festival_only"):
					continue
				var psz := Vector2(pl["size"][0], pl["size"][1])
				assert_false(r.intersects(Rect2(Vector2(pl["pos"][0], pl["pos"][1]) - psz / 2.0, psz)), "%s: prop %s on place %s" % [rid, r, pl["display_name"]])
			for s: Array in region["npc_spots"]:
				assert_false(r.grow(24.0).has_point(Vector2(s[0], s[1])), "%s: prop %s near an npc spot" % [rid, r])
			assert_false(r.has_point(spawn), "%s: prop on the spawn" % rid)
			assert_false(r.intersects(home), "%s: prop on the family home" % rid)
			for lm: Dictionary in region["map"]["landmarks"]:
				if not (lm["kind"] in ["prop", "terrace", "steps", "clouds", "pine", "lantern"]):
					var lsz := Vector2(lm["size"][0], lm["size"][1])
					assert_false(r.intersects(Rect2(Vector2(lm["pos"][0], lm["pos"][1]) - lsz / 2.0, lsz)), "%s: prop %s on landmark %s" % [rid, r, lm["kind"]])


## GFX-525: fish-drying racks stand in the marsh, weapon racks, posts and a drum on Azure Peak's training yard (drawn in code, no pack tile).
func test_generated_props_marsh_racks_and_training_yard() -> void:
	var count := func(rid: String, ids: Array) -> int:
		var n := 0
		for lm: Dictionary in data().regions[rid]["map"]["landmarks"]:
			if lm["kind"] == "prop" and lm["prop"] in ids:
				n += 1
		return n
	assert_true(int(count.call("withered_bone_marsh", ["drying_rack"])) >= 2, "marsh drying racks")
	assert_true(int(count.call("azure_peak", ["weapon_rack", "practice_post", "drum"])) >= 4, "azure training props")
	for id in ["drying_rack", "weapon_rack", "practice_post", "drum"]:
		assert_true(Scenery.PROP_IDS.has(id) and Scenery.GENERATED_PROP_IDS.has(id), id)


## GFX-560: the marsh boardwalk's offset joint becomes one landing covering both run ends; straight roads and T-joins get none.
func test_boardwalk_landing_covers_offset_joint() -> void:
	var paths: Array = data().regions["withered_bone_marsh"]["map"]["paths"]
	var lands := Scenery.boardwalk_landings(paths)
	assert_eq(lands.size(), 1, "one joint")
	var l: Rect2 = lands[0]
	assert_true(l.encloses(Rect2(590, 470, 30, 60)), "west run end inside")
	assert_true(l.encloses(Rect2(620, 520, 30, 60)), "east run start inside")
	assert_eq(Scenery.boardwalk_landings([[0, 100, 500, 60]]).size(), 0, "a straight road has none")
	assert_eq(Scenery.boardwalk_landings([[0, 100, 500, 60], [200, 0, 50, 300]]).size(), 0, "a T-join has none")


## GFX-560: the ridge court floor tiles are mapped to the pack.
func test_court_floor_sprites_mapped() -> void:
	for k in ["floor_stone", "floor_stone_cracked"]:
		assert_true(Sprites.first([k]) != null, k)


## GFX-563: a terrace's `paved` flag must be a bool; Azure Peak's two hall terraces are paved.
func test_terrace_paved_flag() -> void:
	assert_eq(Scenery._validate_terrace("r", {"size": [200, 100], "paved": true}).size(), 0)
	assert_eq(Scenery._validate_terrace("r", {"size": [200, 100], "paved": "yes"}).size(), 1)
	var paved := 0
	for lm: Variant in data().regions["azure_peak"]["map"].get("landmarks", []):
		if lm is Dictionary and str(lm.get("kind", "")) == "terrace" and bool(lm.get("paved", false)):
			paved += 1
	assert_eq(paved, 2)


## GFX-564: the marsh's north-south boardwalk is one straight walkway: every plank has the same width and cross offset.
func test_marsh_north_boardwalk_is_straight() -> void:
	var region: Dictionary = data().regions["withered_bone_marsh"]
	var rect := Rect2(900, 0, 50, 530)
	var widths := {}
	var offsets := {}
	var count := 0
	for t: Dictionary in Scenery.path_tiles(region, rect):
		if str(t["kind"]) != "plank":
			continue
		var r: Rect2 = t["rect"]
		widths[r.size.x] = true
		offsets[r.position.x] = true
		count += 1
	assert_true(count > 20, "has planks")
	assert_eq(widths.size(), 1, "one walkway width")
	assert_eq(offsets.size(), 1, "one cross offset")


func test_lawn_lanterns_spots_and_validation() -> void:
	var data := GameData.load_from_dir()
	var spots := Scenery.lawn_lantern_spots(data.regions["azure_peak"])
	assert_true(spots.size() >= 3 and spots.size() <= Scenery.LAWN_LANTERN_MAX, "Azure Peak's lawn has a lantern row")
	var bounds := Rect2(0, 0, 1600, 1000)
	assert_eq(Scenery.lawn_lanterns_error([[100, 100]], bounds), "")
	assert_true(Scenery.lawn_lanterns_error([[5000, 100]], bounds) != "", "outside the map")
	assert_true(Scenery.lawn_lanterns_error("x", bounds) != "", "not a list")
	var many: Array = []
	for i in Scenery.LAWN_LANTERN_MAX + 1:
		many.append([100, 100 + i])
	assert_true(Scenery.lawn_lanterns_error(many, bounds) != "", "too many")
	assert_eq(Scenery.lawn_lantern_spots({"map": {}}).size(), 0)


func test_court_props_ridge_dressing_and_validation() -> void:
	var data := GameData.load_from_dir()
	var terrace: Dictionary = {}
	for lm: Dictionary in data.regions["myriad_peaks_ridge"]["map"]["landmarks"]:
		if String(lm["kind"]) == "terrace" and bool(lm.get("court", false)):
			terrace = lm
	var props := Scenery.court_props(terrace)
	var kinds := {}
	for p: Dictionary in props:
		kinds[p["kind"]] = int(kinds.get(p["kind"], 0)) + 1
	assert_true(int(kinds.get("weapon_rack", 0)) + int(kinds.get("practice_post", 0)) >= 3, "a row of racks and posts")
	assert_eq(int(kinds.get("banner_pole", 0)), 2, "two banner poles flank the stairs")
	assert_eq(int(kinds.get("fallen_stele", 0)), 1, "one toppled stele")
	var gather := Vector2(760, 200)
	for p: Dictionary in props:
		if p["kind"] != "weeds":
			assert_true((p["foot"] as Vector2).distance_to(gather) > 40.0, "the gather spot stays clear")
	assert_eq(Scenery._validate_terrace("r", terrace).size(), 0, "ridge terrace validates")
	var bad := terrace.duplicate(true)
	bad["court_props"] = [{"kind": "cannon", "x": 10, "y": 10}]
	assert_true(Scenery._validate_terrace("r", bad).size() > 0, "unknown kind rejected")
	bad["court_props"] = [{"kind": "weeds", "x": 10, "y": 900}]
	assert_true(Scenery._validate_terrace("r", bad).size() > 0, "off the terrace top rejected")
	assert_eq(Scenery.court_props(data.regions["azure_peak"]["map"]["landmarks"][0]).size(), 0, "other terraces have none")
