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


func test_seal_slab_is_small() -> void:
	var tex := Sprites.texture("place_secret_realm_seal")
	assert_true(tex != null)
	assert_true(tex.get_size().x * Sprites.scale() <= 40.0, "seal slab at most 40 px")


func test_qi_glow_has_no_ground_ring() -> void:
	var src := FileAccess.get_file_as_string("res://src/world/qi_spring_glow.gd")
	assert_true(not src.contains("draw_arc"), "no debug ring")
