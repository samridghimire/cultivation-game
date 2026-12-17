extends TestCase
## GFX-429: Azure Peak Winter trees have no lime under the snow, small rocks keep only a thin snow cap,
## Misty Forest's Winter landmark pine has a light top over a dark crown.


func _px(key: String) -> Array:
	var tex := Sprites.texture(key)
	assert_true(tex != null, key + " exists")
	var out: Array = []
	if tex == null:
		return out
	var img := tex.get_image()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				out.append([x, y, c])
	return out


func test_azure_winter_trees_have_no_lime() -> void:
	for key in ["decor_tree_pine_azure_peak_winter", "decor_tree_bamboo_azure_peak_winter", "landmark_pine_alt1_azure_peak_winter"]:
		var lime := 0
		for p: Array in _px(key):
			var c: Color = p[2]
			if c.g > c.r + 0.15 and c.g > c.b + 0.3 and c.g > 0.55:
				lime += 1
		assert_eq(lime, 0, key + " has no lime pixels")


func test_small_winter_rock_cap_is_thin() -> void:
	for key in ["decor_rock_azure_peak_winter", "decor_rock_myriad_peaks_ridge_winter", "decor_stone_qingshi_village_winter"]:
		var white_rows: Dictionary = {}
		var stone := 0
		for p: Array in _px(key):
			var c: Color = p[2]
			if c.r > 0.93 and c.g > 0.9 and c.b > 0.9:
				white_rows[p[1]] = true
			elif p[1] >= 7 and c.r < 0.6 and c.b < 0.6:
				stone += 1
		assert_true(white_rows.size() <= 4, "%s: white band at most 4 rows (%d)" % [key, white_rows.size()])
		assert_true(stone >= 20, "%s: stone body visible (%d)" % [key, stone])


func test_misty_winter_landmark_pine_has_a_snow_top() -> void:
	var top_light := 0
	var light := 0
	var total := 0
	for p: Array in _px("landmark_pine_misty_forest_winter"):
		var c: Color = p[2]
		total += 1
		var l := c.r > 0.78 and c.g > 0.8 and c.b > 0.8
		if l:
			light += 1
			if p[1] < 14:
				top_light += 1
	assert_true(top_light >= 10, "light pixels in the top rows (%d)" % top_light)
	assert_true(light * 4 < total, "the crown body is not near-white (%d of %d)" % [light, total])
