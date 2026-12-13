extends TestCase
## GFX-293: Winter snow placement is deterministic and keeps off roads, doorways and solid footprints.


func _region(rid: String) -> Dictionary:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	return gs.data.regions.get(rid, {})


func test_layout_is_deterministic() -> void:
	var r := {"id": "t", "map": {"paths": [[0, 100, 400, 40]], "landmarks": [{"kind": "house", "pos": [200, 300], "size": [100, 80]}]}, "places": []}
	var a := WinterSnow.layout(r, Vector2(600, 500))
	var b := WinterSnow.layout(r, Vector2(600, 500))
	assert_eq(a["drifts"], b["drifts"])
	assert_eq(a["patches"], b["patches"])
	assert_true((a["drifts"] as Array).size() > 0, "house and road get drifts")


func test_nothing_on_roads_or_door() -> void:
	var road := Rect2(0, 100, 400, 40)
	var r := {"id": "t2", "map": {"paths": [[0, 100, 400, 40]], "landmarks": [{"kind": "house", "pos": [200, 300], "size": [100, 80]}]}, "places": []}
	var l := WinterSnow.layout(r, Vector2(600, 500))
	for d: Dictionary in l["drifts"]:
		assert_false(road.intersects(d["rect"]), "drift on the road")
		var rc: Rect2 = d["rect"]
		assert_false(rc.get_center().y > 330.0 and absf(rc.get_center().x - 200.0) < 14.0, "drift in the doorway")
	for p: Dictionary in l["patches"]:
		assert_false(road.intersects(p["rect"]), "patch on the road")
		assert_false(Rect2(150, 260, 100, 80).intersects(p["rect"]), "patch on the house")


func test_real_regions_have_snow() -> void:
	for rid in ["qingshi_village", "azure_peak"]:
		var reg := _region(rid)
		if reg.is_empty():
			continue
		var l := WinterSnow.layout(reg, Vector2(float(reg["map"]["size"][0]), float(reg["map"]["size"][1])))
		assert_true((l["patches"] as Array).size() >= 20, rid + " patches")


## GFX-297: banks keep gaps, no unbroken bright line.
func test_road_banks_are_broken_not_continuous() -> void:
	var r := {"id": "t3", "map": {"paths": [[100, 0, 40, 500], [0, 200, 600, 40]]}, "places": []}
	var l := WinterSnow.layout(r, Vector2(600, 500))
	var roads: Array[Rect2] = [Rect2(100, 0, 40, 500), Rect2(0, 200, 600, 40)]
	for road in roads:
		var horizontal := road.size.x >= road.size.y
		var length := road.size.x if horizontal else road.size.y
		var covered := 0.0
		var edge_len := 0.0
		for d: Dictionary in l["drifts"]:
			var rc: Rect2 = d["rect"]
			if not d.has("road") or d["horizontal"] != horizontal:
				continue
			var on_road := rc.grow(1.0).intersects(road) and not road.intersects(rc)
			if on_road:
				edge_len += rc.size.x if horizontal else rc.size.y
		covered = edge_len / (2.0 * length)
		assert_true(covered >= 0.35 and covered <= 0.85, "road edge coverage %.2f" % covered)


func test_layout_cached_and_patch_variety() -> void:
	var r := {"id": "t4", "map": {"paths": []}, "places": []}
	var a := WinterSnow.layout(r, Vector2(1280, 720))
	assert_true(is_same(a, WinterSnow.layout(r, Vector2(1280, 720))))
	var min_w := 999.0
	var max_w := 0.0
	for p: Dictionary in a["patches"]:
		min_w = minf(min_w, (p["rect"] as Rect2).size.x)
		max_w = maxf(max_w, (p["rect"] as Rect2).size.x)
	assert_true(max_w - min_w > 15.0, "patch sizes vary")


func test_dimmed_label_keeps_backing() -> void:
	assert_true(Interactable.plate_alpha(0.0) == 0.0)
	assert_true(Interactable.plate_alpha(0.1) >= 0.4 * 0.6)
	assert_true(Interactable.plate_alpha(1.0) == 0.4)


## GFX-411: snow patches are longer than tall and carry at most one grass tip, never a side-by-side pair of dots.
func test_patches_are_flat_with_single_tip() -> void:
	var lay: Dictionary = WinterSnow.layout(_region("qingshi_village"), Vector2(1600, 1200))
	for p: Dictionary in lay["patches"]:
		var r: Rect2 = p["rect"]
		assert_true(r.size.x > r.size.y, "patch longer than tall")
		assert_true((p["specks"] as Array).size() <= 1, "at most one grass tip")
