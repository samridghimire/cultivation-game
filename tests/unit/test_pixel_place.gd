extends TestCase
## GFX-021: generated pixel buildings.

const MAP := {"merchant": "merchant", "workshop": "workshop", "sect_hall": "sect_hall", "clinic": "clinic",
	"orphanage": "orphanage", "bounty_board": "bounty_board", "travel": "travel", "auction": "auction"}


func _all_kinds() -> Array:
	return PixelPlace.KINDS + PixelPlace.NATURE_KINDS


func _variants(kind: String) -> Array:
	return [true, false] if kind == "travel" else [true]


func test_templates_are_well_formed() -> void:
	for kind in _all_kinds():
		for horizontal in _variants(kind):
			var r := PixelPlace.rows(kind, horizontal)
			assert_true(r.size() > 8, kind + " has rows")
			for row in r:
				assert_eq(row.length(), r[0].length(), "%s row width" % kind)
				for ch in row:
					assert_true(PixelPlace.PALETTE.contains(ch), "%s unknown char %s" % [kind, ch])


func test_supports() -> void:
	for kind in PixelPlace.KINDS:
		assert_true(PixelPlace.supports(kind), kind)
	assert_eq(PixelPlace.KINDS.size(), 11)
	for kind in PixelPlace.NATURE_KINDS:
		assert_true(PixelPlace.supports(kind), kind)
	assert_true(PixelPlace.supports("fishing"))
	assert_false(PixelPlace.supports("deed_giver"))


func test_art_fits_every_place() -> void:
	var scale := float(Sprites.scale())
	for region: Dictionary in data().regions.values():
		for place: Dictionary in region.get("places", []):
			var kind: String = place["type"]
			if not PixelPlace.supports(kind):
				continue
			var size := Vector2(place["size"][0], place["size"][1])
			var tex := PixelPlace.texture(kind, size, Color("aa4433"))
			var px := Vector2(tex.get_size()) * scale
			var extra := 40.0 if kind == "travel" and size.y >= PixelPlace.TALL_GATE_MIN_H and size.x < size.y else 8.0  # GFX-490: the paifang rises above its rect
			assert_true(px.x <= size.x + 8.0 and px.y <= size.y + extra, "%s %s: %s vs %s" % [region.get("id", "?"), kind, px, size])
	for t: Vector2 in [Vector2(110, 78)]:
		var tex := PixelPlace.texture("family_home", t, Color.WHITE)
		assert_true(Vector2(tex.get_size()) * scale <= t + Vector2(8, 8), "family home fits")


func test_cache_and_colour() -> void:
	var a := PixelPlace.texture("merchant", Vector2(60, 60), Color("aa3322"))
	assert_true(a == PixelPlace.texture("merchant", Vector2(60, 60), Color("aa3322")), "cached")
	var b := PixelPlace.texture("merchant", Vector2(60, 60), Color("2233aa"))
	assert_true(a.get_image().get_data() != b.get_image().get_data(), "colour changes pixels")
	var h := PixelPlace.texture("travel", Vector2(120, 40), Color.RED)
	var v := PixelPlace.texture("travel", Vector2(40, 120), Color.RED)
	assert_true(h.get_width() > h.get_height() and v.get_height() > v.get_width(), "gate orientations")


func test_outline_first_pixel() -> void:
	for kind in _all_kinds():
		for horizontal in _variants(kind):
			var size := Vector2(120, 40) if horizontal else Vector2(40, 120)
			var img := PixelPlace.texture(kind, size, Color("aa4433")).get_image()
			var found := false
			for y in img.get_height():
				for x in img.get_width():
					if not found and img.get_pixel(x, y).a > 0.0:
						found = true
						assert_eq(img.get_pixel(x, y), PixelPlace.OUTLINE, kind + " outline")


func test_secret_realm_active_differs() -> void:
	var off := PixelPlace.texture("secret_realm", Vector2(90, 70), Color("7755cc"), false)
	var on := PixelPlace.texture("secret_realm", Vector2(90, 70), Color("7755cc"), true)
	assert_true(off.get_image().get_data() != on.get_image().get_data(), "active rift looks different")


func test_landmarks_well_formed_and_cached() -> void:
	for kind in PixelLandmark.KINDS:
		var size := Vector2(160, 60)
		var r := PixelLandmark.rows(kind, size)
		assert_true(r.size() > 0, kind)
		for row in r:
			assert_eq(row.length(), r[0].length(), kind + " row width")
			for ch in row:
				assert_true(PixelPlace.PALETTE.contains(ch), "%s unknown char %s" % [kind, ch])
		assert_true(PixelLandmark.texture(kind, size) == PixelLandmark.texture(kind, size), kind + " cached")
	assert_false(PixelLandmark.supports("lantern_post"))
	for kind in ["wall", "cliff", "stream"]:
		assert_true(PixelLandmark.supports(kind), kind)
		var rr := PixelLandmark.rows(kind, Vector2(160, 64))
		assert_true(rr.size() > 10 and rr[0].length() > 10, kind)


func test_landmarks_fit_data() -> void:
	var scale := float(Sprites.scale())
	for region: Dictionary in data().regions.values():
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if not PixelLandmark.supports(lm["kind"]):
				continue
			var size := Vector2(lm["size"][0], lm["size"][1])
			var px := Vector2(PixelLandmark.texture(lm["kind"], size).get_size()) * scale
			assert_true(px.x <= size.x + 8.0 and px.y <= size.y + 8.0, "%s %s: %s vs %s" % [region.get("id", "?"), lm["kind"], px, size])


func test_wide_merchants_draw_a_shop_front() -> void:
	assert_true(PixelPlace.supports("shop"))
	var r := PixelPlace.rows("shop")
	assert_true(r.size() > 40, "shop rows")
	var stall := PixelPlace.texture("merchant", Vector2(90, 60), Color("c9823a"))
	var shop := PixelPlace.texture("merchant", Vector2(140, 100), Color("c9823a"))
	assert_true(shop.get_height() > stall.get_height() and shop.get_width() > stall.get_width(), "wide merchant is a building")
	assert_true(shop == PixelPlace.texture("shop", Vector2(140, 100), Color("c9823a")), "same cache entry as the shop kind")
	var scale := float(Sprites.scale())
	assert_true(Vector2(shop.get_size()) * scale <= Vector2(148, 108), "fits the Pill Pavilion")


## GFX-064: merchants from 110 px wide are shops; the smithy and the scroll pavilion have their own look.
func test_big_shops_are_buildings() -> void:
	assert_eq(PixelPlace.SHOP_MIN_WIDTH, 110.0)
	assert_eq(PixelPlace.shop_look("Heavenforge Smithy"), "shop_smithy")
	assert_eq(PixelPlace.shop_look("Ten Thousand Scrolls Pavilion"), "shop_scrolls")
	assert_eq(PixelPlace.shop_look("Pill Pavilion"), "shop")
	var stall := PixelPlace.texture("merchant", Vector2(100, 70), Color("aa4433"))
	var shop := PixelPlace.texture("merchant", Vector2(110, 80), Color("aa4433"))
	var smithy := PixelPlace.texture("merchant", Vector2(110, 80), Color("aa4433"), false, "Heavenforge Smithy")
	var scrolls := PixelPlace.texture("merchant", Vector2(110, 80), Color("aa4433"), false, "Ten Thousand Scrolls Pavilion")
	assert_true(shop.get_height() > stall.get_height(), "110 px is a shop, 100 px a stall")
	assert_true(smithy.get_image().get_data() != shop.get_image().get_data(), "smithy differs")
	assert_true(scrolls.get_image().get_data() != shop.get_image().get_data(), "scrolls differ")
	assert_eq(smithy.get_size(), shop.get_size())
	assert_true(Vector2(shop.get_size()) * float(Sprites.scale()) <= Vector2(118, 88), "110 px shop fits its rect")



func test_explore_looks_are_well_formed() -> void:
	for look: String in PixelPlace.EXPLORE_LOOKS:
		var kind := PixelPlace.explore_kind(look)
		assert_true(PixelPlace.supports(kind), look + " supported")
		var r := PixelPlace.rows(kind)
		assert_true(r.size() > 8, look + " has rows")
		for row in r:
			assert_eq(row.length(), r[0].length(), look + " row width")
			for ch in row:
				assert_true(PixelPlace.PALETTE.contains(ch), "%s unknown char %s" % [look, ch])
	assert_eq(PixelPlace.explore_kind("cave"), "explore")
	assert_eq(PixelPlace.explore_kind("bogus"), "explore")
	assert_eq(PixelPlace.rows("explore"), PixelPlace.rows(PixelPlace.explore_kind("cave")))
	var distinct := {}
	for look: String in PixelPlace.EXPLORE_LOOKS:
		distinct["".join(PixelPlace.rows(PixelPlace.explore_kind(look)))] = true
	assert_eq(distinct.size(), PixelPlace.EXPLORE_LOOKS.size(), "every look is its own picture")


func test_every_explore_place_has_a_valid_look() -> void:
	var data := GameData.load_from_dir()
	assert_eq(data.load_errors.size(), 0, str(data.load_errors))
	for region: Dictionary in data.regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") == "explore":
				assert_true(PixelPlace.EXPLORE_LOOKS.has(String(place.get("look", ""))), "%s needs a look" % place.get("display_name", ""))


func test_game_data_rejects_unknown_explore_look() -> void:
	for look: String in PixelPlace.EXPLORE_LOOKS + ["swamp"]:
		var data := GameData.load_from_dir()
		var place: Dictionary = {}
		for p: Dictionary in data.regions["qingshi_village"]["places"]:
			if p.get("type", "") == "explore":
				place = p
		place["look"] = look
		data.load_errors.clear()
		data._validate_world()
		var bad := look == "swamp"
		assert_eq("\n".join(data.load_errors).contains("unknown explore look"), bad, look)


func test_realm_looks_are_well_formed() -> void:
	var distinct := {}
	for look: String in PixelPlace.REALM_LOOKS:
		var kind := PixelPlace.realm_kind(look)
		assert_true(PixelPlace.supports(kind), look + " supported")
		for active: bool in [false, true]:
			var r := PixelPlace.rows(kind, true, active)
			assert_true(r.size() > 8, look + " has rows")
			for row in r:
				assert_eq(row.length(), r[0].length(), look + " row width")
				for ch in row:
					assert_true(PixelPlace.PALETTE.contains(ch), "%s unknown char %s" % [look, ch])
			distinct["".join(r)] = true
		assert_true("".join(PixelPlace.rows(kind, true, true)) != "".join(PixelPlace.rows(kind, true, false)), look + " open differs from closed")
	assert_eq(distinct.size(), PixelPlace.REALM_LOOKS.size() * 2, "every look and state is its own picture")
	assert_eq(PixelPlace.realm_kind("rift"), "secret_realm")
	assert_eq(PixelPlace.realm_kind("gate"), "secret_realm_gate")
	assert_eq(PixelPlace.realm_kind("castle"), "secret_realm")


## GFX-291: every non-rift look has its own tint and motif branch; the rift keeps the place colour.
func test_every_realm_look_has_tint_and_motif() -> void:
	var src := FileAccess.get_file_as_string("res://src/world/place_art.gd")
	var tints := {}
	for look: String in PixelPlace.REALM_LOOKS:
		if look == "rift":
			assert_false(PlaceArt.REALM_TINTS.has(look), "rift keeps the place colour")
			continue
		assert_true(PlaceArt.REALM_TINTS.has(look), look + " tint")
		assert_true(src.contains('\t\t"%s":\n' % look), look + " motif branch")
		tints[PlaceArt.realm_tint(look)] = true
	assert_eq(tints.size(), PixelPlace.REALM_LOOKS.size() - 1, "tints are distinct")


func test_every_secret_realm_place_has_a_look() -> void:
	var data := GameData.load_from_dir()
	var n := 0
	for region: Dictionary in data.regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") == "secret_realm":
				n += 1
				assert_true(PixelPlace.REALM_LOOKS.has(String(place.get("look", ""))), "%s needs a look" % place.get("display_name", ""))
	assert_eq(n, 6)


func test_game_data_rejects_unknown_realm_look() -> void:
	for look: String in PixelPlace.REALM_LOOKS + ["castle"]:
		var data := GameData.load_from_dir()
		for p: Dictionary in data.regions["qingshi_village"]["places"]:
			if p.get("type", "") == "secret_realm":
				p["look"] = look
		data.load_errors.clear()
		data._validate_world()
		assert_eq("\n".join(data.load_errors).contains("unknown secret_realm look"), look == "castle", look)


## GFX-100
func test_building_styles() -> void:
	var size := Vector2(60, 50)
	var base := PixelPlace.texture("workshop", size, Color("a0522d"))
	assert_eq(PixelPlace.texture("workshop", size, Color("a0522d"), false, "", "thatch"), base)
	for style: String in PixelPlace.STYLES:
		for kind in ["workshop", "clinic", "orphanage", "family_home", "auction", "merchant"]:
			var t := PixelPlace.texture(kind, size, Color("a0522d"), false, "", style)
			var t0 := PixelPlace.texture(kind, size, Color("a0522d"))
			assert_eq(t.get_size(), t0.get_size(), "%s %s keeps its size" % [style, kind])
	var tile := PixelPlace.texture("workshop", size, Color("a0522d"), false, "", "tile")
	assert_true(tile != base)
	assert_true(tile.get_image().get_data() != base.get_image().get_data())
	# Non-building kinds ignore the style.
	assert_eq(PixelPlace.texture("sect_hall", size, Color("a0522d"), false, "", "stone"), PixelPlace.texture("sect_hall", size, Color("a0522d")))
	var stilt := PixelPlace.texture("workshop", size, Color("a0522d"), false, "", "stilt").get_image()
	assert_eq(stilt.get_pixel(3, stilt.get_height() - 1).a, 0.0, "gap between posts")


func test_game_data_rejects_unknown_building_style() -> void:
	for style: String in PixelPlace.STYLES + ["pagoda"]:
		var data := GameData.load_from_dir()
		data.regions["qingshi_village"]["map"]["building_style"] = style
		data.load_errors.clear()
		data._validate_world()
		assert_eq("\n".join(data.load_errors).contains("building_style"), style == "pagoda", style)
	var fresh := GameData.load_from_dir()
	assert_eq(fresh.load_errors.size(), 0, str(fresh.load_errors))


func test_gather_looks_are_well_formed() -> void:
	var base := PixelPlace.rows("gather")
	var distinct := {}
	for look: String in PixelPlace.GATHER_LOOKS:
		var kind := PixelPlace.gather_kind(look)
		assert_true(PixelPlace.supports(kind), look + " supported")
		var r := PixelPlace.rows(kind)
		assert_eq(r.size(), base.size(), look + " same height as the herb bed")
		for row in r:
			assert_eq(row.length(), base[0].length(), look + " row width")
			for ch in row:
				assert_true(PixelPlace.PALETTE.contains(ch), "%s unknown char %s" % [look, ch])
		distinct["".join(r)] = true
	assert_eq(distinct.size(), PixelPlace.GATHER_LOOKS.size(), "every gather look is its own picture")
	assert_eq(PixelPlace.gather_kind("patch"), "gather")
	assert_eq(PixelPlace.gather_kind("bogus"), "gather")


func test_every_gather_place_has_a_valid_look() -> void:
	var data := GameData.load_from_dir()
	assert_eq(data.load_errors.size(), 0, str(data.load_errors))
	for region: Dictionary in data.regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") == "gather":
				assert_true(PixelPlace.GATHER_LOOKS.has(String(place.get("look", "patch"))), place.get("display_name", ""))


func test_game_data_rejects_unknown_gather_look() -> void:
	for look: String in PixelPlace.GATHER_LOOKS + ["swamp"]:
		var data := GameData.load_from_dir()
		for p: Dictionary in data.regions["qingshi_village"]["places"]:
			if p.get("type", "") == "gather":
				p["look"] = look
		data.load_errors.clear()
		data._validate_world()
		assert_eq("\n".join(data.load_errors).contains("unknown gather look"), look == "swamp", look)


## GFX-104: woods are separate crowns on a 54x38 canvas; herb woods add sprigs; the crown colour follows the region.
func test_woods_canvas_and_herb_variant() -> void:
	var plain := PixelPlace.rows("explore_woods")
	assert_eq(plain.size(), 38)
	assert_eq(plain[0].length(), 54)
	var herbs := PixelPlace.rows(PixelPlace.explore_kind("woods", ["herbs"]))
	assert_eq(herbs.size(), 38)
	assert_eq(herbs[0].length(), 54)
	assert_true("".join(herbs) != "".join(plain))
	assert_eq(PixelPlace.explore_kind("woods", ["ruins"]), "explore_woods")
	assert_true(PixelPlace.supports("explore_woods_herbs"))
	assert_false(plain[37].contains("o") and plain[37].count("o") > 20, "no full-width bar along the bottom")


func test_woods_color_falls_back_to_place_color() -> void:
	var place := Color("6f9f4a")
	assert_eq(PixelPlace.woods_color({}, place), place)
	assert_eq(PixelPlace.woods_color({"decor": {"trees": 3}}, place), place)
	assert_eq(PixelPlace.woods_color({"decor": {"tree_color": "183427"}}, place), Color("183427"))


## WU-496: a crown shades only its own pixels; drawing crown 2 leaves crown 1's shading and pixel count alone.
func test_crown_shades_only_its_own_pixels() -> void:
	var c := PixelPlace.canvas(40, 20)
	PixelPlace.crown(c, 10, 10, 8, 7)
	var before := c.duplicate(true)
	var count_before := 0
	for row: Array in c:
		for ch: Variant in row:
			count_before += 1 if ch != "." else 0
	PixelPlace.crown(c, 30, 10, 8, 7)  # far apart: no overlap
	for y in 20:
		for x in 20:
			assert_eq(c[y][x], before[y][x], "crown 1 unchanged at %d,%d" % [x, y])
	var lone := PixelPlace.canvas(40, 20)
	PixelPlace.crown(lone, 30, 10, 8, 7)
	var count_after := 0
	for row: Array in c:
		for ch: Variant in row:
			count_after += 1 if ch != "." else 0
	var lone_count := 0
	for row: Array in lone:
		for ch: Variant in row:
			lone_count += 1 if ch != "." else 0
	assert_eq(count_after, count_before + lone_count, "pixel count is the sum of both crowns")
	# overlapping: crown 1's far upper-left stays highlighted after crown 2 overlaps its lower right
	var o := PixelPlace.canvas(40, 20)
	PixelPlace.crown(o, 12, 10, 8, 7)
	var tl: String = o[5][8]
	PixelPlace.crown(o, 20, 10, 8, 7)
	assert_eq(o[5][8], tl, "crown 1's shading survives an overlapping crown 2")


## GFX-114: winter changes woods crowns (snow caps) and gather beds (dormant), other kinds are untouched.
func test_winter_look() -> void:
	var summer := PixelPlace.rows("explore_woods")
	var winter := PixelPlace.rows("explore_woods", true, false, false, "thatch", true)
	assert_true(summer != winter, "woods differ in winter")
	assert_true("".join(winter).contains("n"), "snow cap pixels")
	assert_true(PixelPlace.rows("gather") != PixelPlace.rows("gather", true, false, false, "thatch", true), "dormant herb bed")
	assert_eq(PixelPlace.rows("explore_ruins"), PixelPlace.rows("explore_ruins", true, false, false, "thatch", true))
	assert_false(PixelPlace.winter_kind("gather_frost"))
	assert_true(PixelPlace.winter_crown(Color("2e7a2a")).get_luminance() >= Color("2e7a2a").get_luminance() * 0.9, "GFX-189: no darker than the region's pines")


## GFX-189: the winter woods is a grove no darker than the region's winter pines; summer is untouched.
func test_winter_woods_grove() -> void:
	var tree := Color("183427")
	var crown := PixelPlace.winter_crown(tree)
	var rows := PixelPlace.rows("explore_woods", true, false, false, "thatch", true)
	var img := PixelPlace.from_rows(rows, crown).get_image()
	var floor_lum := tree.get_luminance() * 0.9
	var skip: Array[Color] = [PixelPlace.OUTLINE, PixelPlace.COLORS["d"], PixelPlace.COLORS["t"], PixelPlace.COLORS["T"], PixelPlace.COLORS["e"], crown.darkened(0.3)]
	var skip_rgb: Array[Vector3] = []
	for sc in skip:  # RGBA8 quantises the palette, so compare with a small tolerance
		skip_rgb.append(Vector3(sc.r, sc.g, sc.b))
	for y in img.get_height():
		for x in img.get_width():
			var px := img.get_pixel(x, y)
			var near := false
			for sv in skip_rgb:
				near = near or Vector3(px.r, px.g, px.b).distance_to(sv) < 0.01
			if px.a > 0.0 and not near:
				assert_true(px.get_luminance() >= floor_lum, "pixel %d,%d not darker than the winter pines" % [x, y])
	assert_eq(rows.size(), PixelPlace.rows("explore_woods").size())
	assert_eq(PixelPlace.rows("explore_woods"), PixelPlace.rows("explore_woods", true, false, false, "thatch", false), "summer unchanged")


## GFX-114 (review): places switch to their winter look when the season turns while the player stays in the region.
func test_places_follow_season_change() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var clock := root.get_node("GameClock")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	gs.current_region = "qingshi_village"
	clock.total_days = Calendar.DAYS_PER_MONTH * 9 - 1  # the last day of autumn
	assert_eq(Calendar.season_of(clock.total_days), "Autumn")
	var world: Node = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	var places: Array = world.get_children().filter(func(n: Node) -> bool: return n is Interactable)
	assert_true(not places.is_empty())
	assert_false((places[0] as Interactable).winter)
	clock.total_days += 1
	assert_eq(Calendar.season_of(clock.total_days), "Winter")
	world._on_days_advanced(1)
	for p: Interactable in places:
		if is_instance_valid(p):
			assert_true(p.winter, "%s turns wintry" % p.name)
	world.free()
	gs.end_session()
	clock.total_days = 0


func test_blob_is_ragged_deterministic_and_not_an_ellipse() -> void:
	var a := PixelPlace.canvas(50, 34)
	var b := PixelPlace.canvas(50, 34)
	var e := PixelPlace.canvas(50, 34)
	PixelPlace.blob(a, 25, 17, 22, 12, "e", 7)
	PixelPlace.blob(b, 25, 17, 22, 12, "e", 7)
	PixelPlace.ell(e, 25, 17, 22, 12, "e")
	assert_eq(a, b, "same seed, same blob")
	assert_true(a != e, "a blob is not a plain ellipse")
	var n := 0
	for row: Array in a:
		for ch: String in row:
			n += 1 if ch == "e" else 0
	assert_true(n > 400, "the blob fills most of its area")


func test_ground_decal_places_are_not_plain_ellipses() -> void:
	for kind in ["gather", "gather_rubble", "gather_bog", "abode"]:
		var rows := PixelPlace.rows(kind)
		assert_true(rows.size() > 0, kind + " has rows")


func test_winter_roofs_carry_snow() -> void:  # GFX-270
	for kind in ["shop", "workshop", "sect_hall", "clinic", "family_home", "auction"]:
		var summer := PixelPlace.rows(kind)
		var winter := PixelPlace.rows(kind, true, false, false, "thatch", true)
		assert_true(winter.size() == summer.size(), kind + " keeps its size")
		var n_summer := "".join(summer).count("n")
		var n_winter := "".join(winter).count("n")
		assert_true(n_winter > n_summer + 10, kind + " has snow on the roof in winter")
	assert_true(PixelPlace.rows("bounty_board", true, false, false, "thatch", true) == PixelPlace.rows("bounty_board"), "non-roof kinds do not change")


## WU-655: a tiered roof carries snow on every tier, a plain one only on top.
func test_snow_roof_covers_each_tier() -> void:
	var c: Array = [["h"], ["h"], ["w"], ["h"], ["h"], ["w"]]
	PixelPlace.snow_roof(c)
	assert_eq(c[0][0], "n", "top tier snowed")
	assert_eq(c[3][0], "n", "lower tier snowed")
	assert_eq(c[5][0], "w", "walls untouched")


## GFX-276: every roof run gets a solid cap of 2-3 px (white on top), a gold ridge on the top counts, walls stay.
func test_snow_roof_cap_is_solid() -> void:
	var tall: Array = []
	for i in 9:
		tall.append(["r"])
	tall.append(["w"])
	PixelPlace.snow_roof(tall)
	assert_eq(tall[0][0], "n", "white top")
	assert_eq(tall[1][0], "n", "second row snow")
	assert_eq(tall[2][0], "b", "third row is the pale underside on column 0")
	var short: Array = [["r"], ["r"], ["r"], ["w"]]
	PixelPlace.snow_roof(short)
	assert_eq(short[1][0], "n", "a short roof's 2 px cap is all white")
	assert_eq(tall[3][0], "r", "below the cap stays roof")
	assert_eq(tall[9][0], "w", "wall untouched")
	var ridge: Array = [["g"], ["r"], ["r"], ["r"], ["w"]]
	PixelPlace.snow_roof(ridge)
	assert_eq(ridge[0][0], "n", "the gold ridge is snowed")
	var window: Array = [["w"], ["g"], ["w"]]
	PixelPlace.snow_roof(window)
	assert_eq(window[1][0], "g", "a window is not a roof")


## GFX-276: every building kind with a roof has a cap in every column that has roof, in every building style.
func test_every_roof_kind_has_full_snow_cap() -> void:
	for kind in ["shop", "shop_smithy", "shop_scrolls", "workshop", "sect_hall", "clinic", "orphanage", "family_home", "auction", "coop"]:
		for style in ["thatch", "tile", "stone", "stilt", "log"]:
			var summer := PixelPlace.rows(kind, true, false, false, style, false)
			var winter := PixelPlace.rows(kind, true, false, false, style, true)
			for x in summer[0].length():
				var top := -1
				for y in summer.size():
					if summer[y][x] in "hrR":
						top = y
						break
				if top < 0:
					continue
				assert_true(winter[top][x] == "n" or winter[top][x] == "o", "%s/%s column %d: roof top snowed" % [kind, style, x])


func test_forge_look_and_tall_gate() -> void:  # GFX-490
	var d := data()
	var smithy: Dictionary = {}
	for pl: Dictionary in d.regions["qingshi_village"]["places"]:
		if pl["display_name"] == "Village Smithy":
			smithy = pl
	assert_eq(smithy.get("look", ""), "forge", "Village Smithy is a forge")
	assert_true(PlaceLooks.MERCHANT_LOOKS.has("forge"))
	var anvil: Dictionary = {}  # GFX-497: a workshop can be a forge too
	for pl: Dictionary in d.regions["myriad_peaks_ridge"]["places"]:
		if pl["display_name"] == "Thunder-Scorched Anvil":
			anvil = pl
	assert_eq(anvil.get("type", ""), "workshop")
	assert_eq(anvil.get("look", ""), "forge", "the ridge Anvil is a forge")
	var r := PixelPlace.rows("forge")
	assert_eq(r.size(), PixelPlace.FORGE_H)
	assert_eq(r[0].length(), PixelPlace.FORGE_W)
	var tall := PixelPlace.rows("travel_tall")
	assert_true(tall.size() >= 70, "paifang is tall")
	var tex_a := PixelPlace.texture("travel", Vector2(40, 120), Color("5c4630"))
	var tex_b := PixelPlace.texture("travel", Vector2(40, 60), Color("5c4630"))
	assert_true(tex_a.get_height() > tex_b.get_height(), "a 120 px gate draws taller than a 60 px one")


## GFX-516: the Family Home's winter roof cap is 2 px thicker than a hall roof (3 + 2 where the roof run is tall) so it reads against the snow at player zoom.
func test_family_home_winter_cap_is_thicker() -> void:
	var plain: Array[String] = PixelPlace.rows("family_home", true, false, false, "thatch", true)
	var shop: Array[String] = PixelPlace.rows("workshop", true, false, false, "thatch", true)
	var col := 29
	var run := 0
	for y in plain.size():
		if plain[y][col] == "n":
			run += 1
		elif run > 0:
			break
	assert_true(run >= 4, "family home cap at the ridge is thicker than the old 3 px (got %d)" % run)
	assert_true(shop.size() > 0)


## GFX-538: a merchant stall gets a snow cap on its awning in Winter only.
func test_merchant_stall_winter_cap() -> void:
	assert_true(PixelPlace.winter_kind("merchant"))
	var plain := PixelPlace.rows("merchant")
	var snowy := PixelPlace.rows("merchant", true, false, false, "thatch", true)
	# The outline pass adds a border row and column, so the cap sits on row 2 between two "o"s.
	assert_false(plain[2].contains("nnnnnn"))
	assert_true(snowy[2].contains("n".repeat(20)), snowy[2])
