extends TestCase
## VIS-003: every place type has placeholder art and interaction targets pulse.


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


## Place types that existed at VIS-003. Newer types fall back to a plain box
## until they get art (VIS-004), so this list is deliberately not data-driven.
func test_core_place_types_have_art() -> void:
	for kind in ["meditation", "merchant", "sect_hall", "workshop", "deed_giver", "explore", "travel", "gather", "npc"]:
		assert_true(PlaceArt.KINDS.has(kind), "no art for '%s'" % kind)


func test_highlight_pulses_only_while_targeted() -> void:
	var node := Interactable.new()
	node.art_kind = "meditation"
	_root().add_child(node)
	assert_false(node.is_processing(), "idle places do not redraw every frame")
	node.highlighted = true
	assert_true(node.is_processing())
	node.highlighted = false
	assert_false(node.is_processing())
	node.free()


## VIS-004: every place type in regions.json (and abodes) has its own art,
## and drawing each one raises no errors.
func test_every_place_type_has_art_and_draws() -> void:
	for region: Dictionary in data().regions.values():
		for place: Dictionary in region.get("places", []):
			assert_true(PlaceArt.KINDS.has(String(place["type"])), "no art for '%s'" % place["type"])
	assert_true(PlaceArt.KINDS.has("abode"))
	var nodes: Array = []
	for kind in PlaceArt.KINDS:
		var node := Interactable.new()
		node.art_kind = kind
		node.anchor_id = "qingshi_rock" if kind == "meditation" else ""
		_root().add_child(node)
		node.queue_redraw()
		nodes.append(node)
	await _root().get_tree().process_frame
	await _root().get_tree().process_frame
	for node in nodes:
		node.free()


## W-005e: the rift glows while a realm in the region is open.
func test_secret_realm_rift_glows_while_open() -> void:
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	gs.start_session(new_character())
	gs.current_region = "misty_forest"
	var rift: Node = load("res://src/world/interactables/secret_realm_entrance.gd").new()
	var def := SecretRealms.realm(gs.data, "verdant_remnant")
	var open_day := -1
	for day in range(0, 3650 * 4, 5):
		if SecretRealms.is_open(def, day):
			open_day = day
			break
	assert_true(open_day >= 0)
	clock.total_days = open_day
	assert_true(rift.art_active())
	clock.total_days = open_day + int(def.get("open_days", 30)) + 1
	assert_false(rift.art_active())
	rift.free()
	gs.end_session()


## GFX-333: the woods sites get pack trees in every season, inside their rect; other kinds fall back.
func test_tree_group_keys_and_fallback() -> void:
	var size := Vector2(160, 110)
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		for kind in ["explore_woods", "explore_woods_herbs"]:
			var spots := PlaceArt.tree_group_spots(kind, size, "misty_forest", season, 7)
			assert_true(spots.size() >= 2, "%s %s" % [kind, season])
			for sp: Dictionary in spots:
				var p: Vector2 = sp["pos"]
				assert_true(absf(p.x) <= size.x / 2.0 and p.y <= size.y / 2.0, "inside the rect")
	assert_true(PlaceArt.tree_group_spots("gather", size, "misty_forest", "Spring", 7).is_empty())
	assert_true(PlaceArt.tree_group_spots("explore_woods", size, "", "Spring", 7).is_empty())


## GFX-333: the quarry rubble is a pack-stone cluster inside its rect in every season, deterministic per seed.
func test_rubble_rects() -> void:
	var size := Vector2(110, 70)
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		var a := PlaceArt.rubble_rects(size, "qingshi_village", season, 5)
		assert_true(a.size() >= 1 and a.size() <= 4, season)
		assert_eq(a, PlaceArt.rubble_rects(size, "qingshi_village", season, 5))
		for m in a:
			assert_true(Rect2(-size / 2.0, size).grow(0.5).encloses(m), "inside the rect")
	assert_true(PlaceArt.rubble_rects(size, "", "Spring", 5).is_empty())


## GFX-363: Deep Woods keeps its trees off the trail; the glade and the moss ring are seeded and inside their rects.
func test_misty_spots_layouts() -> void:
	var size := Vector2(160, 110)
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		for s: Dictionary in PlaceArt.trail_clear_trees(size, "misty_forest", season, 7):
			assert_true(absf((s["pos"] as Vector2).x) >= 24.0, "no tree on the trail")
		var a := PlaceArt.scatter_tufts(Vector2(180, 90), "misty_forest", season, 3, 11, 4, false)
		assert_eq(a.size(), 11, "glade tufts " + season)
		assert_eq(a.size(), PlaceArt.scatter_tufts(Vector2(180, 90), "misty_forest", season, 3, 11, 4, false).size())
		var ring := PlaceArt.moss_ring(Vector2(110, 80), "misty_forest", season, 3)
		assert_eq(ring.size(), 5, "moss ring " + season)
		for t: Dictionary in ring + a:
			assert_true(Rect2(-100, -60, 200, 120).encloses(t["rect"]), "inside")


## GFX-422: a place's flowers are drawn 1x (16 px), never at the pixel scale.
func test_place_flowers_one_x() -> void:
	for season in ["Spring", "Summer"]:
		var a := PlaceArt.scatter_tufts(Vector2(180, 90), "misty_forest", season, 3, 11, 4, false)
		for i in 4:
			assert_true((a[i]["rect"] as Rect2).size.x <= 16.0, "flower 1x " + season)
		for t: Dictionary in PlaceArt.isle_tufts(Vector2(120, 90), "misty_forest", season, 3):
			if t["key"] == "decor_flower":
				assert_true((t["rect"] as Rect2).size.x <= 16.0, "isle flower 1x " + season)


func test_winter_sprigs_one_x() -> void:
	for t: Dictionary in PlaceArt.scatter_tufts(Vector2(180, 90), "misty_forest", "Winter", 3, 11, 4, false):
		assert_true((t["rect"] as Rect2).size.x <= 16.0, "winter sprig 1x")


## GFX-369: the moss carpet and Deep Woods undergrowth change with the season (Winter is lighter than Spring).
func test_misty_seasonal_colours() -> void:
	assert_true(PlaceArt.moss_colors("Winter")[1].v > PlaceArt.moss_colors("Spring")[1].v, "winter moss is snowy")
	assert_true(PlaceArt.moss_colors("Autumn")[1] != PlaceArt.moss_colors("Spring")[1], "autumn moss differs")
	assert_true(PlaceArt.undergrowth_colors("Winter")[1].v > PlaceArt.undergrowth_colors("Spring")[1].v, "winter undergrowth is pale")
	assert_true(PlaceArt.undergrowth_colors("Autumn")[0] != PlaceArt.undergrowth_colors("Spring")[0], "autumn undergrowth differs")


## GFX-363: Herb Valley is the glade look, Deep Woods stays woods; both validate.
func test_misty_forest_looks() -> void:
	var data := GameData.load_from_dir()
	assert_eq(data.load_errors.size(), 0, str(data.load_errors))
	var looks := {}
	for p: Dictionary in data.regions["misty_forest"]["places"]:
		if p.get("type", "") == "explore":
			looks[p["display_name"]] = p["look"]
	assert_eq(looks["Herb Valley"], "glade")
	assert_eq(looks["Deep Woods"], "woods")
	assert_eq(PixelPlace.explore_kind("glade", ["herbs"]), "explore_glade")


## GFX-375: the small bed's tilled marks are seeded, uneven, and stay clear of the edges.
func test_tilled_marks() -> void:
	var rect := Rect2(-42, -48, 84, 96)
	var a := PlaceArt.tilled_marks(rect, 5)
	assert_eq(a["rows"].size(), PlaceArt.tilled_marks(rect, 5)["rows"].size(), "deterministic")
	assert_true(a["rows"].size() >= 3, "several furrows")
	var widths := {}
	for r: Rect2 in a["rows"]:
		assert_true(rect.grow(-4.0).encloses(r), "furrow stops short of the edge")
		widths[snappedf(r.size.x, 1.0)] = true
	assert_true(widths.size() > 1, "uneven lengths")
	assert_eq(a["weeds"].size(), 3, "weed tufts")
	assert_true(a["clods"].size() >= 4, "clods")


func test_winter_sprigs_inside_glade_and_deterministic() -> void:  # GFX-414
	var size := Vector2(180, 90)
	var a := PlaceArt.winter_sprigs(size, 5)
	assert_eq(a.size(), 7, "seven sprigs")
	assert_eq(a, PlaceArt.winter_sprigs(size, 5), "same seed, same sprigs")
	var oval := Rect2(-size / 2.0, size)
	for r: Rect2 in a:
		assert_true(oval.encloses(r), "sprig stays inside the glade")
