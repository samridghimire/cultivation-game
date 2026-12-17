extends TestCase
## GFX-433: the Winter fight-stage backdrop trees have no lime crown pixels.


func test_winter_backdrop_trees_have_no_lime() -> void:
	for key in ["backdrop_pines_tree_winter", "backdrop_pines_broad_winter"]:
		var tex := Sprites.texture(key)
		assert_true(tex != null, key)
		if tex == null:
			continue
		var img := tex.get_image()
		var lime := 0
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.5 and c.g > c.r + 0.1 and c.g > c.b + 0.2 and c.g > 0.45:
					lime += 1
		assert_eq(lime, 0, key + " has no lime pixels")
