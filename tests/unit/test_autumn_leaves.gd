extends TestCase
## GFX-296: autumn leaf placement is deterministic and keeps off roads, solids and place spots.


func _region() -> Dictionary:
	return {"id": "t_leaf", "map": {"paths": [[0, 100, 400, 40]], "landmarks": [{"kind": "fence", "pos": [200, 300], "size": [100, 10]}]},
		"places": [{"pos": [300, 400], "size": [60, 60]}]}


func _decor() -> Array:
	return [{"kind": "tree", "pos": Vector2(100, 250), "scale": 1.0, "color": Color("2e5a2a"), "tree_kind": "round"},
		{"kind": "tree", "pos": Vector2(500, 250), "scale": 1.0, "color": Color("2e5a2a"), "tree_kind": "pine"}]


func test_deterministic() -> void:
	var a := AutumnLeaves.layout(_region(), Vector2(600, 500), _decor())
	var b := AutumnLeaves.layout(_region(), Vector2(600, 500), _decor())
	assert_eq(a["leaves"], b["leaves"])
	assert_true((a["leaves"] as Array).size() > 6, "litter and fence drifts")


func test_off_roads_and_places() -> void:
	var road := Rect2(0, 100, 400, 40)
	var place := Rect2(270, 370, 60, 60)
	for l: Dictionary in AutumnLeaves.layout(_region(), Vector2(600, 500), _decor())["leaves"]:
		assert_false(road.intersects(l["rect"]), "leaf on the road")
		assert_false(place.intersects(l["rect"]), "leaf on a place")


func test_no_litter_under_pines() -> void:
	var near_pine := 0
	for l: Dictionary in AutumnLeaves.layout(_region(), Vector2(600, 500), _decor())["leaves"]:
		if (l["rect"] as Rect2).get_center().distance_to(Vector2(500, 264)) < 30.0:
			near_pine += 1
	assert_eq(near_pine, 0)


func test_layout_cached_until_cleared() -> void:
	var r := {"id": "wu690", "map": {"ground_style": "grass", "paths": []}, "places": []}
	var a := AutumnLeaves.layout(r, Vector2(960, 640))
	assert_true(is_same(a, AutumnLeaves.layout(r, Vector2(960, 640))), "same region: same object")
	AutumnLeaves.clear_cache()
	assert_true(not is_same(a, AutumnLeaves.layout(r, Vector2(960, 640))), "cleared: rebuilt")
