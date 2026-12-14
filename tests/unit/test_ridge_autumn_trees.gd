extends TestCase
## GFX-425: Myriad Peaks Ridge's Autumn pines are russet-gold crowns, not the pack's lime-green.


func _green_pixels(key: String) -> int:
	var tex := Sprites.texture(key)
	assert_true(tex != null, key + " exists")
	if tex == null:
		return -1
	var img := tex.get_image()
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and c.g > c.r + 0.08 and c.g > c.b + 0.08:
				n += 1
	return n


func test_ridge_autumn_pines_have_no_lime_crown() -> void:
	for key in ["decor_tree_pine_myriad_peaks_ridge_autumn", "landmark_pine_myriad_peaks_ridge_autumn"]:
		assert_eq(_green_pixels(key), 0, key + " has no green pixels")


func test_ridge_summer_pines_stay_green() -> void:
	assert_true(_green_pixels("decor_tree_pine_myriad_peaks_ridge_summer") > 20, "summer pine is green")
