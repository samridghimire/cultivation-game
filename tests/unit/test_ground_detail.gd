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
