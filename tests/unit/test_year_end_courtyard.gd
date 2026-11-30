extends TestCase
## GFX-285: the year-end courtyard (lanterns, guests): shown only while the gathering is open at the sect's home.


func _member() -> CharacterData:
	var c := CharacterData.new()
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	return c


func _day(data: GameData, offset: int) -> int:
	return 3 * Calendar.DAYS_PER_YEAR + int(data.sects["azure_cloud_sect"].year_end["day_min"]) + offset


func test_staged_only_while_open_at_home() -> void:
	var data := GameData.load_from_dir()
	var home: String = data.sects["azure_cloud_sect"].home_region
	var c := _member()
	assert_true(YearEndCourtyard.staged(c, data, home, _day(data, 1)), "open")
	assert_false(YearEndCourtyard.staged(c, data, home, _day(data, -3)), "notice phase")
	assert_false(YearEndCourtyard.staged(c, data, home, _day(data, 300)), "after")
	assert_false(YearEndCourtyard.staged(c, data, "misty_forest", _day(data, 1)), "away from home")
	assert_false(YearEndCourtyard.staged(CharacterData.new(), data, home, _day(data, 1)), "rogue")
	c.sect["year_end_year"] = Calendar.year_of(_day(data, 1))
	assert_false(YearEndCourtyard.staged(c, data, home, _day(data, 1)), "already attended")


func test_layout_counts_and_bounds() -> void:
	var wide := Rect2(100, 100, 300, 200)
	var lay := YearEndCourtyard.layout(wide, 5)
	assert_eq((lay["posts"] as Array).size(), 4)
	assert_eq((lay["guests"] as Array).size(), YearEndCourtyard.MAX_GUESTS, "guests capped")
	for p: Vector2 in lay["posts"]:
		assert_true(wide.has_point(p), "post inside the court")
	assert_eq((YearEndCourtyard.layout(Rect2(0, 0, 120, 90), 0)["posts"] as Array).size(), 2)
	assert_eq((YearEndCourtyard.layout(wide, 0)["guests"] as Array).size(), 0)


func test_node_builds_with_0_1_3_guests() -> void:
	var data := GameData.load_from_dir()
	var node := YearEndCourtyard.new()
	var court := Rect2(100, 100, 300, 200)
	node.setup(false, data.sects["azure_cloud_sect"], court, 3)
	assert_eq(node.lantern_count(), 0)
	for n in [0, 1, 3]:
		node.setup(true, data.sects["azure_cloud_sect"], court, n)
		assert_eq(node.guest_count(), n)
		assert_eq(node.lantern_count(), 4)
		assert_eq(node.figure_rects().size(), n)
	node.free()


func test_lantern_size_readable() -> void:
	assert_true(YearEndCourtyard.LANTERN_SIZE.x >= 20.0 and YearEndCourtyard.LANTERN_SIZE.y >= 26.0, "GFX-288: lanterns readable at 1280x720")


func test_posts_stay_on_solid_ground() -> void:
	var court := Rect2(100, 100, 300, 200)
	var blocker: Array[Rect2] = [Rect2(90, 250, 80, 80)]
	var lay := YearEndCourtyard.layout(court, 0, blocker)
	assert_true((lay["posts"] as Array).size() >= 2)
	for p: Vector2 in lay["posts"]:
		assert_true(court.encloses(Rect2(p - Vector2(12, 12), Vector2(24, 12))), "footprint inside the court, off its rim")
	assert_false(YearEndCourtyard.post_on_ground(Vector2(court.position.x + 2.0, court.end.y - 8.0), court, []), "a post on the rim is rejected")
	assert_false(YearEndCourtyard.post_on_ground(Vector2(120, 290), court, blocker), "a post under another place is rejected")


func test_blood_lotus_home_posts_on_the_platform() -> void:
	var data := GameData.load_from_dir()
	var home: String = (data.sects["blood_lotus_sect"] as SectDef).home_region
	var region: Dictionary = data.regions.get(home, {})
	assert_false(region.is_empty())
	for pl: Dictionary in region["places"]:
		if String(pl.get("sect", "")) == "blood_lotus_sect" and String(pl["type"]) == "sect_hall":
			var court := SectCourt.court_rect(pl, region)
			var lay := YearEndCourtyard.layout(court, 3)
			assert_true((lay["posts"] as Array).size() >= 2)
			for p: Vector2 in lay["posts"]:
				assert_true(YearEndCourtyard.post_on_ground(p, court, []), "post fully inside the court")
