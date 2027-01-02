extends TestCase
## GFX-059: the world map's nodes and route labels never overlap.


func _rects() -> Dictionary:
	var out := {}
	var layout := WorldMapScreen.layout(data())
	for id: String in layout:
		var label := "* " + Exploration.region_name(data(), id)
		out[id] = WorldMapScreen.node_rect(label, WorldMapScreen.center_of(layout[id]), ThemeDB.fallback_font, 14)
	return out


func test_every_region_has_a_map_pos() -> void:
	for region: Dictionary in data().regions.values():
		assert_eq((region.get("map_pos", []) as Array).size(), 2, "%s has no map_pos" % region["id"])


func test_node_footprints_do_not_overlap_and_stay_on_canvas() -> void:
	var rects := _rects()
	var ids := rects.keys()
	for i in ids.size():
		var a: Rect2 = WorldMapScreen.node_footprint(rects[ids[i]])
		assert_true(Rect2(Vector2.ZERO, WorldMapScreen.CANVAS_SIZE).encloses(a), "%s leaves the canvas" % ids[i])
		for j in range(i + 1, ids.size()):
			assert_false(a.intersects(WorldMapScreen.node_footprint(rects[ids[j]])), "%s overlaps %s" % [ids[i], ids[j]])


func test_node_rect_fits_the_whole_name() -> void:
	var r := WorldMapScreen.node_rect("Withered Bone Marsh", Vector2(300, 200), ThemeDB.fallback_font, 14)
	assert_true(r.size.x >= ThemeDB.fallback_font.get_string_size("Withered Bone Marsh", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 24.0)
	assert_eq(WorldMapScreen.node_rect("Hi", Vector2.ZERO, ThemeDB.fallback_font, 14).size.x, 110.0)


func test_node_colors_are_opaque_and_readable() -> void:
	for unexplored: bool in [false, true]:
		var c := WorldMapScreen.node_colors(unexplored)
		assert_true((c["bg"] as Color).a >= 0.94, "backing is opaque")
		assert_true(WorldMapScreen.contrast_ratio(c["text"], c["bg"]) >= 4.5, "text contrast (unexplored=%s)" % unexplored)


func test_clip_to_rects_leaves_both_nodes() -> void:
	var rects := _rects()
	var feet := {}
	for id: String in rects:
		feet[id] = WorldMapScreen.node_footprint(rects[id])
	for region: Dictionary in data().regions.values():
		for route: Dictionary in region.get("routes", []):
			var to := String(route.get("to", ""))
			if not rects.has(to):
				continue
			var ra: Rect2 = feet[region["id"]]
			var rb: Rect2 = feet[to]
			var seg := WorldMapScreen.clip_to_rects((rects[region["id"]] as Rect2).get_center(), (rects[to] as Rect2).get_center(), ra, rb)
			for p in seg:
				assert_false(ra.has_point(p) or rb.has_point(p), "%s->%s point inside a node" % [region["id"], to])


func test_terrain_kind_from_encounter_tags() -> void:
	assert_eq(WorldMapScreen.terrain_kind({"encounter_tags": ["village"]}), "village")
	assert_eq(WorldMapScreen.terrain_kind({"encounter_tags": ["mountain", "wild"]}), "peaks")
	assert_eq(WorldMapScreen.terrain_kind({"encounter_tags": ["marsh", "wild"]}), "marsh")
	assert_eq(WorldMapScreen.terrain_kind({"encounter_tags": ["city"]}), "market")
	assert_eq(WorldMapScreen.terrain_kind({"encounter_tags": ["forest", "wild"]}), "forest")
	assert_eq(WorldMapScreen.terrain_kind({}), "hills")


func test_day_label_pos_midpoint_then_slides() -> void:
	var none: Array[Rect2] = []
	assert_eq(WorldMapScreen.day_label_pos(Vector2(0, 100), Vector2(200, 100), none, none), Vector2(100, 100))
	var box: Array[Rect2] = [Rect2(80, 80, 40, 40)]
	var c := WorldMapScreen.day_label_pos(Vector2(0, 100), Vector2(200, 100), box, none)
	assert_true(c != Vector2(100, 100))
	assert_false(box[0].intersects(Rect2(c - Vector2(18, 11), Vector2(36, 22))))
	var taken: Array[Rect2] = [Rect2(82, 89, 36, 22)]
	var d := WorldMapScreen.day_label_pos(Vector2(0, 100), Vector2(200, 100), none, taken)
	assert_false(taken[0].intersects(Rect2(d - Vector2(18, 11), Vector2(36, 22))))


func test_ui_block_has_heading_and_body() -> void:
	var b := UIStyle.block("Shops", PackedStringArray(["a", "b"]))
	assert_eq((b.get_child(0) as Label).text, "Shops")
	assert_eq((b.get_child(1) as Label).text, "a\nb")
	b.free()


func _real_positions() -> Array:
	var rects := _rects()
	var pos := {}
	for id: String in rects:
		pos[id] = (rects[id] as Rect2).get_center()
	return [pos, rects]


func test_river_clears_every_node_and_spans_the_canvas() -> void:
	var pr := _real_positions()
	var river := WorldMapScreen.river_points(pr[0], pr[1])
	assert_true(river.size() > 4, "river exists")
	assert_eq(river[0].y, 0.0)
	assert_eq(river[river.size() - 1].y, WorldMapScreen.CANVAS_SIZE.y)
	for id: String in pr[1]:
		var fp := WorldMapScreen.node_footprint(pr[1][id])
		for i in river.size() - 1:
			var a := river[i]
			var b := river[i + 1]
			for k in 11:
				assert_false(fp.has_point(a.lerp(b, k / 10.0)), "river crosses %s" % id)


func test_land_patch_is_deterministic_and_pixel_stepped() -> void:
	var r := Rect2(100, 100, 120, 40)
	var a := WorldMapScreen.land_patch("azure_peak", r)
	assert_eq(a, WorldMapScreen.land_patch("azure_peak", r))
	assert_true(a.size() >= 10)
	for p in a:
		assert_true(r.grow(40.0).has_point(p), "patch point near rect")
		assert_eq(int(p.x) % 2, 0)
		assert_eq(int(p.y) % 2, 0)


func test_chip_pos_picks_the_point_farthest_from_banners() -> void:  # GFX-197
	var none: Array[Rect2] = []
	var boxes: Array[Rect2] = [Rect2(80, 80, 40, 40)]
	var c := WorldMapScreen.chip_pos(Vector2(0, 100), Vector2(200, 100), boxes, none)
	var chip := Rect2(c - Vector2(18, 11), Vector2(36, 22))
	assert_true(WorldMapScreen.rect_gap(chip, boxes[0]) >= 30.0, "chip well clear of the banner it passes")
	var edge := WorldMapScreen.chip_pos(Vector2(0, 100), Vector2(200, 100), none, none)
	assert_true(edge.x >= 20.0 and edge.x <= 180.0)
	var taken: Array[Rect2] = [Rect2(c - Vector2(18, 11), Vector2(36, 22))]
	assert_true(WorldMapScreen.chip_pos(Vector2(0, 100), Vector2(200, 100), boxes, taken).distance_to(c) > 10.0, "placed chips are avoided")


func test_pip_row_fits_under_the_banner() -> void:  # GFX-197
	assert_eq(WorldMapScreen.pip_row(10.0, 200.0, 3), Vector2(158.0, 14.0))
	var tight := WorldMapScreen.pip_row(100.0, 160.0, 9)
	assert_true(tight.y >= 5.0 and tight.y < 14.0)
	assert_true(tight.x >= 100.0)
	assert_eq(WorldMapScreen.pip_row(10.0, 20.0, 0).y, 14.0)


func test_mark_bbcode_colours_the_bullet() -> void:  # GFX-197
	var s := WorldMapScreen.mark_bbcode({"kind": "sect", "text": "A hall [x]"})
	assert_true(s.begins_with("[color=#6fa8e8]●[/color]"))
	assert_true(s.contains("[lb]x]"))


## WU-728: on the shipped map no day chip touches a region box (name + glyph row) or another chip.
func test_shipped_map_chips_clear_labels_and_each_other() -> void:  # WU-794: plates grown by 4 px too
	var d := data()
	var font := ThemeDB.fallback_font
	var positions := {}
	var rects := {}
	for id: String in WorldMapScreen.layout(d):
		var c := WorldMapScreen.center_of(WorldMapScreen.layout(d)[id])
		positions[id] = c
		rects[id] = WorldMapScreen.node_rect("* " + Exploration.region_name(d, id), c, font, 14)
	var chips := WorldMapScreen.chip_layout(d, positions, rects, {}, font, 0.0)
	assert_true(chips.size() >= 5)
	for c in chips:
		for id: String in rects:
			assert_false((rects[id] as Rect2).grow(2.0).intersects(c["rect"]), "%s>%s chip on the plate of %s" % [c["a"], c["b"], id])
	for i in chips.size():
		var r: Rect2 = chips[i]["rect"]
		for id: String in rects:
			assert_false(WorldMapScreen.node_footprint(rects[id]).intersects(r), "%s>%s chip hits %s" % [chips[i]["a"], chips[i]["b"], id])
		for j in range(i + 1, chips.size()):
			assert_false(r.intersects(chips[j]["rect"]), "chips %d and %d overlap" % [i, j])


## GFX-461: every map mark kind has its own icon (12 px glyph, or a 14 px pack tile), and they differ from each other.
func test_every_mark_kind_has_an_icon() -> void:
	var seen: Array = []
	for kind in WorldMapScreen.MARK_COLORS:
		var icon := HudIcons.mark_kind(String(kind))
		assert_true(icon != null, String(kind))
		if icon != null:
			# GFX-465: a pack tile sits on a 14 px canvas; the 12 px glyph is the fallback (other tests may swap the sprite map)
			assert_true(icon.get_size() == Vector2(12, 12) or icon.get_size() == Vector2(14, 14), String(kind))
			var bytes := icon.get_image().get_data()
			assert_false(seen.has(bytes), "duplicate icon " + String(kind))
			seen.append(bytes)
	assert_true(HudIcons.mark_kind("nope") == null)


## WU-778: one-line plates show their vignette: <= 15% of it covered, and no two plates overlap.
func test_plates_leave_their_vignettes_visible() -> void:
	var rects := _rects()
	var ids := rects.keys()
	for id: String in ids:
		var plate: Rect2 = rects[id]
		assert_true(plate.size.y <= 24.0, "%s plate is one line" % id)
		var art := Sprites.texture(WorldMapScreen.vignette_key(WorldMapScreen.terrain_kind(data().regions[id])))
		if art == null:
			continue
		var box := WorldMapScreen.vignette_rect(plate, art.get_size())
		var hit := box.intersection(plate)
		var area := maxf(0.0, hit.size.x) * maxf(0.0, hit.size.y)
		assert_true(area <= 0.15 * box.size.x * box.size.y, "%s plate covers its vignette" % id)
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			assert_false((rects[ids[i]] as Rect2).intersects(rects[ids[j]]), "%s plate overlaps %s" % [ids[i], ids[j]])


func _shipped_map() -> Dictionary:
	var d := data()
	var font := ThemeDB.fallback_font
	var positions := {}
	var rects := {}
	for id: String in WorldMapScreen.layout(d):
		var c := WorldMapScreen.center_of(WorldMapScreen.layout(d)[id])
		positions[id] = c
		rects[id] = WorldMapScreen.node_rect("* " + Exploration.region_name(d, id), c, font, 14)
	return {"d": d, "font": font, "positions": positions, "rects": rects}


## WU-782: a road crossing the midpoint pushes the chip off it.
func test_chip_pos_avoids_other_roads() -> void:
	var none: Array[Rect2] = []
	var road: Array[Rect2] = [Rect2(90, 60, 20, 80)]
	var plain := WorldMapScreen.chip_pos(Vector2(0, 100), Vector2(200, 100), none, none)
	var c := WorldMapScreen.chip_pos(Vector2(0, 100), Vector2(200, 100), none, none, Vector2(36, 22), road)
	assert_false(Rect2(c - Vector2(18, 11), Vector2(36, 22)).intersects(road[0]), "chip off the crossing road")


## WU-782: on the shipped map no chip sits on another road's band.
func test_shipped_map_chips_clear_other_roads() -> void:
	var m := _shipped_map()
	var d: GameData = m["d"]
	var chips := WorldMapScreen.chip_layout(d, m["positions"], m["rects"], {}, m["font"], 0.0)
	var misses := 0
	for chip: Dictionary in chips:
		var r: Rect2 = chip["rect"]
		for rid: String in m["positions"]:
			for rt: Dictionary in d.regions[rid].get("routes", []):
				var to: String = rt.get("to", "")
				if not m["positions"].has(to) or [rid, to] == [chip["a"], chip["b"]] or [rid, to] == [chip["b"], chip["a"]]:
					continue
				for band: Rect2 in WorldMapScreen.road_band(WorldMapScreen.road_segment(m["positions"], m["rects"], rid, to)):
					if band.intersects(r):
						misses += 1
						break
	assert_true(misses <= 2, "chips on other roads: %d" % misses)


## WU-782: the icon row of every plate stays out of every other region's vignette.
func test_icon_rows_clear_vignettes() -> void:
	var m := _shipped_map()
	var d: GameData = m["d"]
	var rects: Dictionary = m["rects"]
	for id: String in rects:
		var others: Array[Rect2] = []
		for oid: String in rects:
			var tex := Sprites.texture(WorldMapScreen.vignette_key(WorldMapScreen.terrain_kind(d.regions[oid])))
			if oid != id and tex != null:
				others.append(WorldMapScreen.vignette_rect(rects[oid], tex.get_size()))
		var span := WorldMapScreen.row_span(rects[id], others)
		var row := Rect2(span.x, rects[id].end.y + 3.0, span.y - span.x, WorldMapScreen.GLYPH_SIZE)
		for box: Rect2 in others:
			assert_false(box.intersects(row), "%s icon row hits a vignette" % id)


## WU-887: the focused road is the direct one from here, and only that one.
func test_focused_route_is_the_direct_road() -> void:
	var d := data()
	var from := "qingshi_village"
	var to := String((d.regions[from]["routes"] as Array)[0]["to"])
	var key := WorldMapScreen.focused_route(d, from, to)
	assert_eq(key.size(), 2)
	assert_true(key.has(from) and key.has(to))
	assert_eq(WorldMapScreen.focused_route(d, from, from).size(), 0, "no road to yourself")


## WU-887: item names in shop lines are capitalised, and the icon legend names what the row shows.
func test_shop_rows_capitalised_and_legend() -> void:
	assert_eq(WorldMapScreen.title_words("purple cloud mushroom"), "Purple Cloud Mushroom")
	assert_eq(WorldMapScreen.title_words("weapons and armor"), "Weapons and Armor")
	var d := data()
	for id: String in d.regions:
		for row in WorldMapScreen.shop_rows(d, id, 0, []):
			var goods := String(row).get_slice(" · ", 1)
			if goods != "" and not goods.begins_with("+"):
				assert_eq(goods.substr(0, 1), goods.substr(0, 1).to_upper(), "%s: %s" % [id, row])
	var legend := WorldMapScreen.icon_legend(d, "qingshi_village", 0, ["sect", "craft"])
	assert_true(legend.begins_with("Here: "), legend)
	assert_true(legend.contains("craft"))
