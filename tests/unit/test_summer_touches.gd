extends TestCase
## GFX-300: summer touches are Summer-only, deterministic, and keep off the jetty and places.


func _region() -> Dictionary:
	return {"id": "t_region", "places": [{"pos": [300, 300], "size": [60, 40]}], "map": {"yards": true, "paths": [[0, 100, 600, 40]], "landmarks": [
		{"kind": "pond", "pos": [200, 200], "size": [150, 100]},
		{"kind": "jetty", "pos": [200, 160], "size": [88, 28]},
		{"kind": "fence", "pos": [400, 350], "size": [160, 40]},
		{"kind": "house", "pos": [100, 400], "size": [100, 80]}]}}


func test_only_summer() -> void:
	for s in ["Spring", "Autumn", "Winter"]:
		var l := SummerTouches.layout(_region(), Vector2(600, 500), s)
		assert_eq((l["pads"] as Array).size() + (l["clumps"] as Array).size() + (l["sunflowers"] as Array).size(), 0)
	var sm := SummerTouches.layout(_region(), Vector2(600, 500), "Summer")
	assert_true((sm["pads"] as Array).size() > 0)
	assert_true((sm["lotus"] as Array).size() >= 1 and (sm["lotus"] as Array).size() <= 3)
	assert_true((sm["clumps"] as Array).size() > 0)
	assert_true((sm["sunflowers"] as Array).size() > 0)


func test_pads_avoid_jetty_and_cached() -> void:
	var a := SummerTouches.layout(_region(), Vector2(600, 500), "Summer")
	var jetty := Rect2(200 - 44, 160 - 14, 88, 28)
	for p: Dictionary in a["pads"]:
		assert_false(jetty.has_point(p["pos"]))
	assert_true(a == SummerTouches.layout(_region(), Vector2(600, 500), "Summer"))


func test_pads_avoid_standing_people_and_are_larger() -> void:
	var stands: Array = [Vector2(200, 200)]
	var a := SummerTouches.layout({"id": "t_region2", "map": _region()["map"], "places": []}, Vector2(600, 500), "Summer", stands)
	assert_true((a["pads"] as Array).size() >= 3)
	var label := Rect2(Vector2(200, 200) + Vector2(-56, -36), Vector2(112, 46))
	var hit := 0
	for p: Dictionary in a["pads"]:
		assert_true(float(p["r"]) >= 6.0)
		if label.has_point(p["pos"]):
			hit += 1
	assert_true(hit <= 1)  # the label band is skipped for all but a last-resort pad


func test_snowy_plate_is_stronger() -> void:
	assert_true(Interactable.plate_alpha(1.0, true) > Interactable.plate_alpha(1.0))


## GFX-360: at most six pads, scattered: none on the same spot; those found before the last-resort tries keep 18 px apart.
func test_pads_scattered_not_gridded() -> void:
	var pads: Array = SummerTouches.layout(_region(), Vector2(600, 500), "Summer")["pads"]
	assert_true(pads.size() <= 6)
	for i in pads.size():
		for j in range(i + 1, pads.size()):
			assert_true((pads[i]["pos"] as Vector2) != (pads[j]["pos"] as Vector2))
	assert_true(SummerTouches._pad_too_aligned(Vector2(100, 100), [{"pos": Vector2(100, 160), "r": 6.0}]))
	assert_false(SummerTouches._pad_too_aligned(Vector2(100, 100), [{"pos": Vector2(130, 140), "r": 6.0}]))
