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
