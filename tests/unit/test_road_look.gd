## GFX-141: roads that are walked, not painted: wandering wheel tracks, ragged verges, an old-boards boardwalk.
extends TestCase


func _region(style: String = "grass", water: String = "clear") -> Dictionary:
	return {"id": "r", "map": {"ground_style": style, "water": water, "landmarks": []}}


func _offs(rect: Rect2, winter: bool) -> Array[float]:
	var out: Array[float] = []
	for t in Scenery.path_tiles(_region(), rect, "clear", winter):
		if t["kind"] == "rut":
			out.append(((t["rect"] as Rect2).get_center().y - rect.get_center().y) / rect.size.y)
	return out


func test_winter_ruts_sit_off_the_centre_on_both_sides() -> void:
	var rect := Rect2(0, 470, 1600, 60)
	var offs := _offs(rect, true)
	var below := 0
	var above := 0
	for o in offs:
		assert_true(absf(o) >= 0.15, "rut off the centre line")
		if o < 0.0:
			above += 1
		else:
			below += 1
	assert_true(above > 3 and below > 3, "two tracks")


func test_ruts_are_not_evenly_dashed() -> void:
	var rect := Rect2(0, 470, 400, 60)
	var lens := {}
	for t in Scenery.path_tiles(_region(), rect):
		if t["kind"] == "rut":
			lens[snappedf((t["rect"] as Rect2).size.x, 0.01)] = true
	assert_true(lens.size() > 3, "varied dash lengths")


func test_road_verge_both_edges_deterministic_and_clear() -> void:
	var rect := Rect2(0, 470, 800, 60)
	var reg := _region()
	reg["places"] = [{"type": "merchant", "pos": [400, 440], "size": [100, 60]}]
	var a := Scenery.road_verge(rect, 7, reg)
	assert_eq(a, Scenery.road_verge(rect, 7, reg), "deterministic")
	var top := 0
	var bottom := 0
	var k := Npcs.place_keepout(reg["places"][0])
	for r in a:
		assert_false(k.intersects(r), "clear of the place")
		if r.get_center().y < rect.get_center().y:
			top += 1
		else:
			bottom += 1
	assert_true(top > 5 and bottom > 5, "both long edges")


func test_boardwalk_missing_boards_are_rare_and_never_adjacent() -> void:
	var rect := Rect2(0, 470, 1600, 60)
	var planks: Array = []
	for t in Scenery.path_tiles(_region("bog", "murky"), rect):
		if t["kind"] == "plank":
			planks.append(t)
	var missing := 0
	for i in planks.size():
		if planks[i]["flag"] == "missing":
			missing += 1
			if i > 0:
				assert_true(planks[i - 1]["flag"] != "missing", "no two in a row")
	assert_true(float(missing) <= float(planks.size()) / 12.0, "rare")


## GFX-146: the boardwalk is a centred walkway with mud verges, pilings 24-60 px apart (GFX-162: uneven, a few leaning, three reed tuft shapes) and a stub by each missing board.
func test_boardwalk_walkway_is_narrow_with_pilings() -> void:
	for rect: Rect2 in [Rect2(0, 470, 1600, 50), Rect2(300, 0, 50, 900)]:
		var along_x := rect.size.x >= rect.size.y
		var width := rect.size.y if along_x else rect.size.x
		var tiles := Scenery.path_tiles(_region("bog", "murky"), rect)
		var kinds := {}
		var pil: Array[float] = []
		for t in tiles:
			kinds[t["kind"]] = true
			var r: Rect2 = t["rect"]
			if t["kind"] == "plank":
				assert_true((r.size.y if along_x else r.size.x) <= width * 0.6 + 0.01, "board span <= 0.6 x width")
			if t["kind"] == "piling" and (r.position.y if along_x else r.position.x) < (rect.position.y if along_x else rect.position.x) + width * 0.5:
				pil.append(r.position.x if along_x else r.position.y)
		assert_true(kinds.has("mud") and kinds.has("piling") and kinds.has("stub"), "verges, pilings, stubs")
		assert_true(pil.size() > 5, "pilings")
		var gaps := {}
		for i in range(1, pil.size()):
			var gap := pil[i] - pil[i - 1]
			assert_true(gap >= 19.99 and gap <= 64.01, "piling spacing %f" % gap)
			gaps[snappedf(gap, 4.0)] = true
		assert_true(gaps.size() >= 4, "uneven spacing")
		var shapes := {}
		for t in tiles:
			if t["kind"] == "tuft":
				shapes[t["flag"]] = true
		assert_eq(shapes.size(), 3, "three tuft shapes")


## GFX-149: a scree road is a wandering grit trail with stepping stones, not a grid of flagstones.
func test_scree_trail_has_grit_and_irregular_stones() -> void:
	var rect := Rect2(0, 470, 1600, 60)
	var tiles := Scenery.path_tiles(_region("scree"), rect)
	assert_eq(tiles, Scenery.path_tiles(_region("scree"), rect), "deterministic")
	var grit := 0
	var polys := 0
	var offsets := {}
	var lo := rect.position.y + rect.size.y * 0.15
	var hi := rect.end.y - rect.size.y * 0.15
	for t in tiles:
		var r: Rect2 = t["rect"]
		match str(t["kind"]):
			"grit":
				grit += 1
			"flag_poly":
				polys += 1
				assert_eq((t["points"] as PackedVector2Array).size(), 4)
			"slab":
				assert_true(r.size.x <= 18.0 and r.size.y <= 12.0, "stepping stone size %s" % r.size)
				assert_true(r.position.y >= lo and r.end.y <= hi, "slab inside the central 70%%: %s" % r)
				offsets[snappedf(r.position.y, 0.5)] = true
	assert_true(grit > 10, "grit bed")
	assert_true(polys >= 1, "tilted flagstones")
	assert_true(offsets.size() > 3, "slabs are not on a grid: %d offsets" % offsets.size())


## GFX-149: the market's paved street is unchanged (captured on main before the trail split).
func test_paved_market_street_unchanged() -> void:
	var tiles := Scenery.path_tiles(data().regions["fallen_star_market"], Rect2(0, 470, 1600, 60))
	assert_eq(tiles.size(), 112)
	assert_eq(tiles[0]["rect"], Rect2(0, 470, 1600, 3))
	assert_eq(tiles[1]["rect"], Rect2(0, 527, 1600, 3))
	assert_true((tiles[2]["rect"] as Rect2).is_equal_approx(Rect2(3, 476, 32.98705, 24)), "first slab")


## GFX-152: the Reed Hall platform's board joints are long and irregular, never a brick pattern.
func test_reed_hall_outline_still_ragged() -> void:
	var o := SectCourt.reed_hall_outline(Rect2(100, 100, 240, 120))
	assert_true(o.size() > 8, "ragged outline kept")


## GFX-156: boards lie inside the bed for both a horizontal and a vertical bog road; puddles sit on the verges.
func test_bog_bed_contains_every_board() -> void:
	for rect: Rect2 in [Rect2(0, 470, 1600, 60), Rect2(700, 0, 60, 900)]:
		var bed := Scenery.bog_bed_rect(rect)
		assert_true(rect.encloses(bed), "bed inside the road")
		for t in Scenery.path_tiles(_region("bog", "murky"), rect):
			if t["kind"] == "plank":
				assert_true(bed.grow(0.01).encloses(t["rect"] as Rect2), "board %s inside bed %s" % [t["rect"], bed])
		for pud in Scenery.bog_puddles(rect, 5):
			assert_true(rect.encloses(pud) and not bed.intersects(pud), "puddle on the verge")
		assert_true(Scenery.bog_bed_polygon(rect, 3).size() >= 4, "polygon")


## GFX-368: the Reed Hall platform rim is clean (small wobble), and the marsh groves have two single-tree alternatives.
func test_reed_hall_rim_is_clean_and_marsh_groves_vary() -> void:
	var court := Rect2(100, 100, 240, 120)
	for q in SectCourt.reed_hall_outline(court):
		assert_true(court.grow(4.0).has_point(q), "rim wobble stays within 4 px of the court")
	for key in ["landmark_pine_alt1_withered_bone_marsh", "landmark_pine_alt2_withered_bone_marsh"]:
		assert_true(Sprites.texture(key) != null, key + " loads")
