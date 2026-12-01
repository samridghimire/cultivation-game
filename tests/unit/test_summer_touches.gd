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
