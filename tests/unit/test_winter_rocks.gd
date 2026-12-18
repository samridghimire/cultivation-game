extends TestCase
## GFX-444: Winter rocks/stones are grey stone under a snow cap (no cyan), Winter dead trees have grey-brown bark (no red).

const REGIONS: Array[String] = ["azure_peak", "myriad_peaks_ridge", "qingshi_village", "withered_bone_marsh"]


func _pixels(key: String) -> Array[Color]:
	var out: Array[Color] = []
	var tex := Sprites.texture(key)
	assert_true(tex != null, key + " exists")
	if tex == null:
		return out
	var img := tex.get_image()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				out.append(c)
	return out


func test_winter_rocks_have_no_saturated_cyan() -> void:
	for r in REGIONS:
		for kind in ["decor_rock_", "decor_stone_", "mound_", "crag_"]:
			if (kind == "mound_" or kind == "crag_") and not r in ["azure_peak", "myriad_peaks_ridge"]:
				continue
			var key: String = kind + r + "_winter"
			var bad := 0
			for c in _pixels(key):
				if c.s > 0.35 and c.b > c.r + 0.1:
					bad += 1
			assert_eq(bad, 0, key + " has no saturated cyan pixels")


func test_winter_dead_trees_have_no_red() -> void:
	for key in ["decor_tree_dead_misty_forest_winter", "decor_tree_dead_myriad_peaks_ridge_winter", "decor_tree_round_bare_qingshi_village_winter"]:
		var bad := 0
		for c in _pixels(key):
			if c.r > c.g * 1.35 and c.r > c.b * 1.35 and c.r > 0.3:
				bad += 1
		assert_eq(bad, 0, key + " has no red-dominant pixels")


## GFX-449: Winter bushes (decor_grass) and the Meditation Rock have no cyan-dominant pixel (b > r+40 and g > r+40).
func test_winter_bushes_and_meditation_rock_have_no_cyan() -> void:
	var keys: Array[String] = ["place_meditation_rock_qingshi_village_winter"]
	for r in ["qingshi_village", "misty_forest", "withered_bone_marsh", "azure_peak", "myriad_peaks_ridge", "fallen_star_market"]:
		keys.append("decor_grass_" + r + "_winter")
		keys.append("decor_flower_" + r + "_winter")
	for key in keys:
		var bad := 0
		for c in _pixels(key):
			if c.b > c.r + 40.0 / 255.0 and c.g > c.r + 40.0 / 255.0:
				bad += 1
		assert_eq(bad, 0, key + " has no cyan-dominant pixels")
