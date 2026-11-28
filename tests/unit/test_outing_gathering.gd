extends TestCase
## GFX-277: the outing party at the gate: shown for a member in the window, hidden before/after and for rogues.


func _member(data: GameData) -> CharacterData:
	var c := CharacterData.new()
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	return c


func _day(data: GameData, id: String, offset: int) -> int:
	return 3 * Calendar.DAYS_PER_YEAR + int(data.sects[id].outing["day_min"]) + offset


func test_staged_in_window_for_member_only() -> void:
	var data := GameData.load_from_dir()
	var home: String = data.sects["azure_cloud_sect"].home_region
	var c := _member(data)
	assert_true(OutingGathering.staged(c, data, home, _day(data, "azure_cloud_sect", 3)), "inside the window")
	assert_false(OutingGathering.staged(c, data, home, _day(data, "azure_cloud_sect", -30)), "before")
	assert_false(OutingGathering.staged(c, data, home, _day(data, "azure_cloud_sect", 200)), "after")
	assert_false(OutingGathering.staged(c, data, "misty_forest", _day(data, "azure_cloud_sect", 3)), "away from home")
	assert_false(OutingGathering.staged(CharacterData.new(), data, home, _day(data, "azure_cloud_sect", 3)), "rogue")
	c.sect["outing_year"] = Calendar.year_of(_day(data, "azure_cloud_sect", 3))
	assert_false(OutingGathering.staged(c, data, home, _day(data, "azure_cloud_sect", 3)), "already joined this year")


func test_layout_inside_gate_and_label() -> void:
	var gate := {"path": Rect2(0, 300, 400, 60), "x": 60.0, "map_w": 1200.0}
	var lay := OutingGathering.layout(gate)
	assert_eq((lay["feet"] as Array).size(), OutingGathering.FIGURES)
	for p: Vector2 in lay["feet"]:
		assert_true(p.x > 60.0 and p.y > 360.0, "inside the gate, south of the road")
	var right := OutingGathering.layout({"path": Rect2(800, 300, 400, 60), "x": 1140.0, "map_w": 1200.0})
	assert_true((right["feet"] as Array)[0].x < 1140.0, "mirrored at the east gate")


func test_node_label_and_visibility() -> void:
	var data := GameData.load_from_dir()
	var node := OutingGathering.new()
	var gate := {"path": Rect2(0, 300, 400, 60), "x": 60.0, "map_w": 1200.0}
	node.setup(false, data.sects["azure_cloud_sect"], gate)
	assert_false(node.visible)
	assert_eq(node.label_text(), "")
	node.setup(true, data.sects["azure_cloud_sect"], gate)
	assert_true(node.visible)
	assert_eq(node.label_text(), "Autumn outing (join at the hall)")
	assert_eq(node.figure_count(), 4)
	assert_eq(node.blocker_rects().size(), 2)
	node.free()
