extends TestCase
## WU-641: the lecture scene stages only for a member whose home-hall region is here and whose lecture is open.

const HUD := preload("res://src/ui/hud.gd")


func _member() -> Array:
	var data := GameData.load_from_dir()
	var c := CharacterData.new()
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	return [c, data, Sects.home_region(data, "azure_cloud_sect")]


func test_staged_when_open_in_home_region() -> void:
	var m := _member()
	assert_true(LectureHallScene.staged(m[0], m[1], m[2], 40))
	assert_false(LectureHallScene.staged(m[0], m[1], "no_such_region", 40))
	assert_false(LectureHallScene.staged(null, m[1], m[2], 40))


func test_not_staged_after_attending_or_as_rogue() -> void:
	var m := _member()
	var c: CharacterData = m[0]
	c.sect["lecture_month"] = Sects._month_index(40)
	assert_false(LectureHallScene.staged(c, m[1], m[2], 40))
	assert_true(LectureHallScene.staged(c, m[1], m[2], 40 + 12 * Calendar.DAYS_PER_MONTH))
	assert_false(LectureHallScene.staged(CharacterData.new(), m[1], m[2], 40))


func test_layout_in_front_of_hall_clear_of_blockers() -> void:
	var hall := Rect2(360, 210, 180, 50)
	var map := Vector2(1000, 800)
	var blocker := Vector2(406, 330)
	var lay := LectureHallScene.layout(hall, map, [blocker])
	var mat: Rect2 = lay["mat"]
	assert_false(mat.intersects(hall))
	assert_true(mat.position.y >= hall.end.y)
	assert_true(Rect2(Vector2.ZERO, map).encloses(mat))
	assert_true((lay["seats"] as Array).size() >= 3)
	for s: Vector2 in lay["seats"]:
		assert_true(s.distance_to(blocker) >= LectureHallScene.BLOCKER_CLEAR)
		assert_false(mat.has_point(s))
	assert_eq(lay["seats"], LectureHallScene.layout(hall, map, [blocker])["seats"])


func test_arrival_subtitle_mentions_lecture_only_when_open() -> void:
	var m := _member()
	assert_true(HUD.arrival_subtitle(m[0], m[1], m[2], 1.0, "Calm", false, 40).contains("Lecture today"))
	assert_false(HUD.arrival_subtitle(m[0], m[1], m[2], 1.0, "Calm", false).contains("Lecture today"))
	assert_false(HUD.arrival_subtitle(m[0], m[1], "no_such_region", 1.0, "Calm", false, 40).contains("Lecture today"))


func test_mate_sits_in_front_row_with_name() -> void:  # WU-647
	var m := _member()
	var sect: SectDef = (m[1] as GameData).sects["azure_cloud_sect"]
	var scene := LectureHallScene.new()
	var hall := Rect2(360, 210, 180, 50)
	scene.setup(true, sect, hall, [], Vector2(1000, 800), false)
	assert_eq(scene.mate_name(), "", "no mate, no label")
	scene.setup(true, sect, hall, [], Vector2(1000, 800), false, "xiao_ling", "Xiao Ling")
	assert_eq(scene.mate_name(), "Xiao Ling")
	assert_true(scene.mate_seat_pos().y > scene.mat_rect().end.y, "south of the mat")
	scene.setup(false, null, Rect2(), [], Vector2(1000, 800), false, "xiao_ling", "Xiao Ling")
	assert_eq(scene.mate_name(), "", "hidden scene keeps no mate")
	scene.free()


func test_layout_near_bottom_edge_sits_beside_hall() -> void:  # WU-648
	var map := Vector2(1000, 800)
	var hall := Rect2(400, map.y - 40.0 - 50.0, 180, 50)
	var lay := LectureHallScene.layout(hall, map, [])
	assert_true((lay["seats"] as Array).size() >= 3)
	for s: Vector2 in lay["seats"]:
		assert_true(s.y <= map.y - 72.0)
		assert_true(Rect2(Vector2.ZERO, map).has_point(s))
	assert_false((lay["mat"] as Rect2).intersects(hall))


func test_lecture_mate_node_hidden_until_attended() -> void:  # WU-651
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var p := new_character()
	p.realm_index = 1
	p.sect = {"id": "myriad_treasure_pavilion", "rank": 1, "contribution": 300}
	gs.start_session(p)
	gs.npc_favor["xiao_ling"] = 60
	gs.npcs["xiao_ling"].realm_index = 1
	gs.npcs["xiao_ling"].alignment = 0
	gs.invite_friend_to_sect("xiao_ling")
	gs.current_region = Sects.home_region(gs.data, "myriad_treasure_pavilion")
	var world: Node = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	var node: Node = null
	for n in world.get_children():
		if n is Interactable and n.get("npc_id") == "xiao_ling":
			node = n
	assert_true(node != null, "xiao ling walks the hall region")
	if node != null:
		assert_false(node.visible, "seated in the lecture, so the walking node hides")
		assert_eq(world._lecture_scene.mate_name(), "Xiao Ling")
		gs.attend_lecture()
		world._refresh_lecture_scene()
		assert_true(node.visible, "visible again after the lecture")
	world.free()
	gs.end_session()


func test_layout_hall_160_above_bottom_goes_beside() -> void:  # GFX-272: Azure Peak's case, rows would sit under the key bar
	var map := Vector2(1000, 800)
	var hall := Rect2(400, map.y - 160.0 - 50.0, 180, 50)
	var lay := LectureHallScene.layout(hall, map, [])
	var mat: Rect2 = lay["mat"]
	assert_true(mat.end.x <= hall.position.x or mat.position.x >= hall.end.x, "mat beside the hall")
	assert_true((lay["seats"] as Array).size() >= 3)


func test_seat_rects_cover_each_seat_and_hide_with_the_scene() -> void:  # GFX-275
	var m := _member()
	var sect: SectDef = (m[1] as GameData).sects["azure_cloud_sect"]
	var scene := LectureHallScene.new()
	scene.setup(true, sect, Rect2(360, 210, 180, 50), [], Vector2(1000, 800), false)
	var plain := scene.seat_rects()
	assert_eq(plain.size(), scene.seat_count())
	scene.setup(true, sect, Rect2(360, 210, 180, 50), [], Vector2(1000, 800), false, "xiao_ling", "Xiao Ling")
	assert_eq(scene.seat_rects().size(), scene.seat_count() + 1, "the mate's name strip too")
	scene.setup(false, null, Rect2(), [], Vector2(1000, 800), false)
	assert_true(scene.seat_rects().is_empty())
	scene.free()


func test_side_layout_skips_spots_touching_other_places() -> void:  # WU-674
	var hall := Rect2(900, 675, 160, 110)
	var map := Vector2(1600, 1000)  # the hall sits near the bottom, so the lecture goes beside it
	var plain := LectureHallScene.layout(hall, map)
	var avoid: Array[Rect2] = [(plain["mat"] as Rect2).grow(30.0)]
	var lay := LectureHallScene.layout(hall, map, [], avoid)
	assert_false((lay["mat"] as Rect2).intersects(avoid[0]), "the mat moves off the other place")
	assert_eq((lay["seats"] as Array).size(), 4)
	for p: Vector2 in lay["seats"]:
		assert_false(avoid[0].has_point(p))


func test_mate_plate_inside_view_and_off_place_label() -> void:  # WU-699
	var view := Rect2(0, 0, 1280, 800)
	var r := LectureHallScene.plate_rect_for(Vector2(1250, 400), view, [])
	assert_true(r.end.x <= 1272.0, "plate ends inside the 8 px margin")
	var label := Rect2(1100, 408, 160, 20)
	var r2 := LectureHallScene.plate_rect_for(Vector2(1200, 400), view, [label])
	assert_false(r2.intersects(label), "plate moved off the place label")
	var r3 := LectureHallScene.plate_rect_for(Vector2(600, 400), view, [])
	assert_eq(r3.position, Vector2(540, 412))


func test_lecture_keeps_off_named_npc_stands() -> void:  # GFX-401
	var hall := Rect2(900, 675, 160, 110)
	var map := Vector2(1600, 1000)
	var stands: Array[Vector2] = [Vector2(1200, 700), Vector2(1140, 590)]  # Bai Qingwu and Patriarch Lin's work spots
	var lay := LectureHallScene.layout(hall, map, [], LectureHallScene.stand_keepouts(stands))
	assert_eq((lay["seats"] as Array).size(), 4)
	for p: Vector2 in lay["seats"]:
		for s in stands:
			assert_true(p.distance_to(s) >= 28.0, "a seat is %s px from a named NPC" % p.distance_to(s))
	for s in stands:
		assert_false((lay["mat"] as Rect2).grow(14.0).has_point(s))


func test_every_sect_court_seats_keep_28px_off_npc_spots() -> void:  # GFX-410
	var data := GameData.load_from_dir()
	var checked := 0
	for sid: String in data.sects:
		var rid := Sects.home_region(data, sid)
		var region: Dictionary = data.regions.get(rid, {})
		if region.is_empty():
			continue
		var c := CharacterData.new()
		c.sect = {"id": sid, "rank": 0, "contribution": 0}
		var place: Dictionary = {}
		for pl: Dictionary in region.get("places", []):
			if SectCourt.drill_sect_id(pl, rid, data.sects) == sid:
				place = pl
		if place.is_empty():
			continue
		var sz := Vector2(float((place.get("size", [64, 64]) as Array)[0]), float((place.get("size", [64, 64]) as Array)[1]))
		var pos := Vector2(float((place["pos"] as Array)[0]), float((place["pos"] as Array)[1]))
		var spots: Array[Vector2] = []
		for sp: Array in region.get("npc_spots", []):
			spots.append(Vector2(float(sp[0]), float(sp[1])))
		var map := Vector2(float((region["size"] as Array)[0]), float((region["size"] as Array)[1])) if region.has("size") else Vector2(1600, 1000)
		var lay := LectureHallScene.layout(Rect2(pos - sz / 2.0, sz), map, spots, [])
		for p: Vector2 in lay["seats"]:
			for s in spots:
				assert_true(p.distance_to(s) >= 28.0, "%s: a seat is %s px from an npc spot" % [sid, p.distance_to(s)])
		checked += 1
	assert_true(checked >= 3, "all three sect courts checked")
