extends TestCase
## GFX-349b: the rift's stone ring, the crystal vein's boulders and gems, and the herb bed's rim are pack art, seeded and stable.


func test_gem_sprites_resolve() -> void:
	for k in ["green", "purple", "red", "yellow"]:
		assert_true(Sprites.texture("place_gem_" + k) != null, "gem " + k)


func test_stone_ring_is_eight_stones_inside_the_place() -> void:
	var size := Vector2(90, 80)
	var ring := PlaceArt.stone_ring_rects(size, "misty_forest", "Spring", 5)
	assert_eq(ring.size(), 8)
	for r in ring:
		assert_true(absf(r.get_center().x) <= size.x / 2.0 + 16.0, "stone within the place width")
	assert_eq(ring, PlaceArt.stone_ring_rects(size, "misty_forest", "Spring", 5), "seeded")


func test_stone_ring_empty_without_region() -> void:
	assert_true(PlaceArt.stone_ring_rects(Vector2(90, 80), "", "Spring", 5).is_empty())


func test_crystal_vein_has_three_to_five_gems_stable() -> void:
	var a := PlaceArt.crystal_vein_layout(Vector2(120, 80), "azure_peak", "Spring", 42)
	assert_true(not (a["stones"] as Array).is_empty(), "stones")
	var n := (a["gems"] as Array).size()
	assert_true(n >= 3 and n <= 5, "3-5 gems, got %d" % n)
	for g: Dictionary in a["gems"]:
		assert_true(Sprites.texture(g["key"]) != null, "gem key resolves")
	var b := PlaceArt.crystal_vein_layout(Vector2(120, 80), "azure_peak", "Spring", 42)
	assert_eq(a["gems"].size(), b["gems"].size())
	assert_eq(a["gems"][0]["rect"], b["gems"][0]["rect"], "seeded")


func test_mossy_clearing_look_resolves_and_is_small() -> void:
	var tex := Sprites.texture("place_meditation_moss")
	assert_true(tex != null)
	assert_true(tex.get_size().x * Sprites.scale() <= 48.0, "meditation sprite at village scale")


## GFX-349c: the marsh isle is tufts on an earth blob (no tile crop), seeded and inside the place.
func test_isle_tufts_stable_and_small() -> void:
	var a := PlaceArt.isle_tufts(Vector2(100, 70), "withered_bone_marsh", "Spring", 7)
	assert_true(a.size() >= 5, "tufts resolve")
	assert_eq(a.size(), PlaceArt.isle_tufts(Vector2(100, 70), "withered_bone_marsh", "Spring", 7).size())
	for t: Dictionary in a:
		assert_true(absf((t["rect"] as Rect2).get_center().x) <= 50.0, "tuft inside the isle")
	assert_true(Sprites.texture("place_meditation_isle") == null, "no square isle crop")


## GFX-361: the seal is the carved round stone (pixel art), not the cream temple-wall crop.
func test_seal_is_carved_stone_not_cream_crop() -> void:
	assert_true(Sprites.texture("place_secret_realm_seal") == null, "no cream wall crop")
	assert_eq(PixelPlace.realm_look("secret_realm_seal"), "seal")


func test_qi_glow_has_no_ground_ring() -> void:
	var src := FileAccess.get_file_as_string("res://src/world/qi_spring_glow.gd")
	assert_true(not src.contains("draw_arc"), "no debug ring")


## GFX-349d: cave abode, well ring, shrine statue tint, herb bed patches, earth court.
func test_abode_cave_and_well_stone_resolve() -> void:
	var cave := Sprites.texture("place_abode")
	assert_true(cave != null, "abode cave")
	assert_eq(cave.get_size(), Vector2(64, 48), "the cave mouth, not boulders")
	assert_true(Sprites.texture("place_well_stone") != null, "well stone")


func test_well_ring_small_and_stable() -> void:
	var ring := PlaceArt.well_ring_rects(Vector2.ZERO, 30.0, "place_well_stone")
	assert_eq(ring.size(), 8)
	var all := ring[0]
	for s in ring:
		all = all.merge(s)
	assert_true(all.size.x <= 80.0, "well within 80 px")
	assert_true(PlaceArt.well_ring_rects(Vector2.ZERO, 30.0, "no_such_key").is_empty())


func test_shrine_statue_is_opaque_at_every_stage() -> void:
	for stage in 5:
		assert_eq(Shrine.statue_tint(stage).a, 1.0, "alpha at stage %d" % stage)
	assert_true(Shrine.statue_tint(0).r < Shrine.statue_tint(4).r, "brighter when repaired")


func test_bed_patches_inside_and_seeded() -> void:
	var rect := Rect2(-60, -35, 120, 70)
	var a := PlaceArt.bed_patches(rect, 9)
	assert_true(a.size() >= 3 and a.size() <= 4)
	for p in a:
		assert_true(rect.grow(0.01).encloses(p), "patch inside the bed")
	assert_eq(a, PlaceArt.bed_patches(rect, 9))


func test_envoy_hall_has_earth_court() -> void:
	assert_true(PlaceLooks.HALL_GROUNDS.has("earth"))
	var gd := GameData.load_from_dir()
	for p: Dictionary in gd.regions["fallen_star_market"]["places"]:
		if p.get("display_name", "") == "Sect Envoy Hall":
			assert_eq(SectCourt.court_style(p), "earth")


## GFX-361: the festival square has no red/gold ring and an earth hall court without a path tile is flat earth, not slab.
func test_festival_decor_has_no_range_ring() -> void:
	var src := FileAccess.get_file_as_string("res://src/world/festival_decor.gd")
	assert_true(not src.contains("draw_arc"), "no festival ring")


func test_earth_court_without_tile_is_not_slab() -> void:
	var src := FileAccess.get_file_as_string("res://src/world/sect_court.gd")
	assert_true(src.contains("_draw_flat_earth_court"), "flat earth fallback exists")


## GFX-361: the Waterfall Cave draws a falling-water strip.
func test_waterfall_strip_draws() -> void:
	var src := FileAccess.get_file_as_string("res://src/world/interactables/abode.gd")
	assert_true(src.contains("waterfall_strip"), "abode draws it")


func test_shrine_statue_is_light_grey_stone() -> void:  # GFX-383 (was GFX-360b's dark tint)
	for stage in 5:
		assert_true(Shrine.statue_tint(stage).v >= 0.78, "light stone, not a dark box at stage %d" % stage)
