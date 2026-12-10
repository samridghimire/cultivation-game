extends TestCase
## GFX-352: Qingshi's fields use pack brown dirt with a grass rim and pack plants, never the TilesetField colour fill.

func test_soil_is_not_the_field_colour_fill() -> void:
	for key in ["field_soil", "field_soil_winter"]:
		var path := String(Sprites._entry(key).get("path", ""))
		assert_true(path != "" and not path.ends_with("TilesetField.png"), key + " is real soil")


func test_rim_pieces_resolve_to_16px_tiles() -> void:
	for winter in [false, true]:
		assert_true(PlaceArt.has_soil_rim("field_soil", winter), "rim complete, winter=%s" % winter)
		for suffix in PlaceArt.SOIL_RIM:
			var t := PlaceArt.soil_piece("field_soil", suffix, winter)
			assert_true(t != null and t.get_size() == Vector2(16, 16), "field_soil%s 16x16" % suffix)


func test_crop_sprites_resolve_and_are_6_to_16px_tall() -> void:
	for style in ["sprout", "tall", "golden", "young", "leafy", "ripe"]:
		var c := PlaceArt.crop_sprite(style)
		var tex: Texture2D = c["tex"]
		assert_true(tex != null, style + " crop texture")
		if tex != null:
			var h := tex.get_size().y * float(c["scale"])
			assert_true(h >= 6.0 and h <= 16.0, "%s crop drawn height %s" % [style, h])


func test_crop_kept_thins_to_a_sparse_grid() -> void:
	var kept := 0
	for i in 40:
		for j in 20:
			if PlaceArt.crop_kept(Vector2(i * 8.0, j * 8.0), Vector2.ZERO, 3):
				kept += 1
	assert_true(kept > 0 and kept < 800 / 3, "about a quarter of the positions are drawn: %d" % kept)
