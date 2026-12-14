extends TestCase
## GFX-427: no white-puff boulders or lime saplings left in the Ridge/Misty Forest seasonal sprites.


func _count(key: String, pred: Callable) -> int:
	var tex := Sprites.texture(key)
	assert_true(tex != null, key + " exists")
	if tex == null:
		return -1
	var img := tex.get_image()
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and pred.call(c):
				n += 1
	return n


func test_ridge_winter_boulders_are_stone_with_a_thin_cap() -> void:
	for key in ["mound_myriad_peaks_ridge_winter", "crag_myriad_peaks_ridge_winter"]:
		var white := _count(key, func(c: Color) -> bool: return c.r > 0.95 and c.g > 0.95 and c.b > 0.95)
		assert_true(white >= 0 and white < 130, "%s: only a thin white cap (%d px)" % [key, white])


func test_ridge_autumn_alt_pine_has_no_lime() -> void:
	var green := _count("landmark_pine_alt1_myriad_peaks_ridge_autumn", func(c: Color) -> bool: return c.g > c.r + 0.08 and c.g > c.b + 0.08)
	assert_eq(green, 0, "alt1 autumn pine has no green pixels")


func test_misty_winter_willow_is_bare() -> void:
	var white := _count("decor_tree_willow_misty_forest_winter", func(c: Color) -> bool: return c.r > 0.9 and c.g > 0.9 and c.b > 0.9)
	assert_eq(white, 0, "no snow-blob crown")
