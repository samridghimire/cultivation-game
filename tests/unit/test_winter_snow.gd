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
