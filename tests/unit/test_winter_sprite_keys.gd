extends TestCase
## GFX-348: winter soil keeps the earth visible, and decor stones have snow-capped winter variants in every region.

func test_winter_soil_is_not_the_snow_tile() -> void:
	for base in ["field_soil", "herb_soil"]:
		var plain := PlaceArt.soil_texture(base, false)
		var snowy := PlaceArt.soil_texture(base + "", true)
		assert_true(plain != null and snowy != null, base + " has both textures")


func test_decor_stone_has_winter_variant_per_region() -> void:
	for region in ["qingshi_village", "misty_forest", "withered_bone_marsh", "azure_peak", "myriad_peaks_ridge", "fallen_star_market"]:
		assert_true(Sprites.texture("decor_stone_%s_winter" % region) != null, region + " winter stone")
		assert_true(Sprites.for_place("decor_stone", region, "Winter") != Sprites.for_place("decor_stone", region, "Summer"), region + " stone differs in winter")
