extends TestCase
## GFX-298: ground detail is deterministic, season-aware and keeps off roads, places, landmarks and NPC spots.


func _region() -> Dictionary:
	return {"id": "t_gd", "map": {"paths": [[0, 100, 400, 40]], "landmarks": [{"kind": "pond", "pos": [200, 300], "size": [100, 60]}]},
		"places": [{"pos": [300, 400], "size": [60, 60]}], "npc_spots": [[100, 200]]}


func test_deterministic_and_dense() -> void:
	var a := GroundDetail.layout(_region(), Vector2(480, 480), "Summer")
	var b := GroundDetail.layout(_region(), Vector2(480, 480), "Summer")
	assert_eq(a["items"], b["items"])
	assert_true((a["items"] as Array).size() > 40, "about one per 48px cell")


func test_keeps_clear() -> void:
	var blocked: Array[Rect2] = [Rect2(0, 100, 400, 40), Rect2(150, 270, 100, 60), Rect2(270, 370, 60, 60), Rect2(82, 182, 36, 36)]
	for season: String in ["Spring", "Autumn"]:
		for it: Dictionary in GroundDetail.layout(_region(), Vector2(480, 480), season)["items"]:
			for r: Rect2 in blocked:
				assert_false(r.intersects(it["rect"]), "detail on a blocked area")


func test_none_in_winter_or_off_grass() -> void:
	assert_eq((GroundDetail.layout(_region(), Vector2(480, 480), "Winter")["items"] as Array).size(), 0)
	var scree := _region()
	scree["id"] = "t_gd2"
	scree["map"]["ground_style"] = "scree"
	assert_eq((GroundDetail.layout(scree, Vector2(480, 480), "Summer")["items"] as Array).size(), 0)


## WU-690: layouts are cached per (region, season): the same key returns the same object, a season change rebuilds.
func test_layout_cache_key_per_season() -> void:
	var r := {"id": "wu690", "map": {"ground_style": "grass", "paths": []}, "places": []}
	var sz := Vector2(960, 640)
	var a := GroundDetail.layout(r, sz, "Spring")
	assert_true(a == GroundDetail.layout(r, sz, "Spring"), "same season: same object")
	var s := GroundDetail.layout(r, sz, "Summer")
	assert_true(not is_same(a, s), "a season change rebuilds")
	GroundDetail.clear_cache()
	assert_true(not is_same(a, GroundDetail.layout(r, sz, "Spring")), "clear_cache drops it")


func test_pebbles_near_a_tree_are_capped() -> void:  # GFX-360b
	var region := {"id": "t_pebbles", "map": {"ground_style": "grass"}}
	var tree := Vector2(200, 200)
	var items: Array = GroundDetail.layout(region, Vector2(480, 480), "Spring", [{"kind": "tree", "pos": tree}])["items"]
	var near := 0
	for it: Dictionary in items:
		if it["color"] == GroundDetail.PEBBLE and ((it["rect"] as Rect2).position - tree).length() < GroundDetail.TREE_PEBBLE_REACH:
			near += 1
	assert_true(near <= GroundDetail.TREE_PEBBLES, "at most %d pebbles near the tree, got %d" % [GroundDetail.TREE_PEBBLES, near])
