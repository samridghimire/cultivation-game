extends TestCase
## GFX-081: the old shrine landmark follows SeasonTasks.restoration_stage.

func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func test_variant_follows_stage() -> void:
	var seen := {}
	for s in 5:
		seen[Shrine.variant(s)] = true
	assert_eq(seen.size(), 5, "five distinct drawings")
	assert_eq(Shrine.variant(0), "broken")
	assert_eq(Shrine.variant(4), "lit")
	assert_eq(Shrine.variant(9), "lit", "clamped")


func test_need_line() -> void:
	assert_eq(Shrine.need_line(2, 4), "Finish this season's three village tasks to repair the roof.")
	assert_true(Shrine.need_line(4, 4).begins_with("The shrine stands whole"))


func test_place_is_in_qingshi_and_label_counts() -> void:
	var gs := _gs()
	var c := CharacterFactory.create("Pilgrim", gs.data, seeded_rng(5))
	gs.start_session(c)
	var found := false
	for p: Dictionary in gs.data.regions["qingshi_village"]["places"]:
		if p["type"] == "shrine":
			found = true
	assert_true(found, "shrine place in qingshi_village")
	var node := Shrine.new()
	node.display_name = "Old Shrine"
	assert_eq(node.label_text(), "Old Shrine (0/4)")
	c.seasons_completed.assign(["a", "b"])
	assert_eq(Shrine.stage_now(), 2)
	assert_eq(node.label_text(), "Old Shrine (2/4)")
	assert_eq(node.get_options().size(), 1)
	assert_true(node.get_options()[0]["disabled"])
	c.seasons_completed.assign(["a", "b", "c", "d"])
	assert_eq(node.label_text(), "Old Shrine")
	node.free()


func test_incense_state_follows_flag() -> void:
	var gs := _gs()
	var flags := {}
	assert_eq(Shrine.incense_state(gs.data, flags, 10), "cold")
	flags["shrine_incense"] = {"until": 11}
	assert_eq(Shrine.incense_state(gs.data, flags, 10), "burning")
	assert_eq(Shrine.incense_state(gs.data, flags, 11), "cold", "the day after it is out")


## GFX-360: grey pack stones replace the beige rubble: 3 staggered at stage 0, 1 at stage 1, none after.
func test_rubble_spots_by_stage() -> void:
	var h := Vector2(35, 35)
	var s0 := Shrine.rubble_spots(h, 0)
	assert_eq(s0.size(), 3)
	assert_eq(Shrine.rubble_spots(h, 1).size(), 1)
	for st in range(2, 5):
		assert_eq(Shrine.rubble_spots(h, st).size(), 0)
	assert_true(s0[0]["pos"].y != s0[1]["pos"].y and s0[1]["pos"].y != s0[2]["pos"].y and s0[0]["pos"].y != s0[2]["pos"].y, "staggered, not a line")



## GFX-380: the plinth is two stacked steps inside the footprint, the lower one wider.
func test_plinth_steps() -> void:
	var h := Vector2(35, 35)
	var r := Shrine.plinth_rects(h)
	assert_eq(r.size(), 2)
	assert_true(r[0].size.x > r[1].size.x and r[1].end.y <= r[0].end.y, "wide step below, narrow above")
	assert_true(r[0].end.y <= h.y, "inside the footprint")


## GFX-383: the fence encloses the top and both sides of a bed and leaves the bottom open.
func test_fence_segments_enclose_three_sides() -> void:
	var rect := Rect2(100, 200, 84, 96)
	var segs := PlaceArt.fence_segments(rect)
	assert_eq(segs.size(), 3)
	assert_true(segs[0].position.y < rect.position.y and segs[0].end.x > rect.end.x and segs[0].position.x < rect.position.x, "top run overhangs")
	assert_eq(segs[1].end.x, rect.position.x, "left run stands outside the bed")
	assert_eq(segs[2].position.x, rect.end.x, "right run stands outside the bed")
	for s: Rect2 in segs:
		assert_true(s.end.y <= rect.end.y, "nothing runs across the open bottom")
		assert_false(s.intersects(Rect2(rect.position.x, rect.end.y - 1.0, rect.size.x, 6.0)), "bottom open for the path")


## GFX-383: the pre-restoration shrine carries a small roof on two posts.
func test_small_roof_has_two_posts() -> void:
	var sr := Shrine.small_roof(Vector2(35, 35))
	assert_eq((sr["posts"] as Array).size(), 2)
	assert_eq((sr["roof"] as PackedVector2Array).size(), 4)
