extends TestCase
## GFX-347: Qingshi's fields, herb slope and shrine resolve pack art in every season; soil tiles keep the integer scale.


func test_soil_and_shrine_sprites_resolve_each_season() -> void:
	for winter in [false, true]:
		assert_true(PlaceArt.soil_texture("field_soil", winter) != null, "field soil, winter=%s" % winter)
		assert_true(PlaceArt.soil_texture("herb_soil", winter) != null, "herb soil, winter=%s" % winter)
	assert_true(Sprites.texture("shrine_altar") != null, "shrine guardian")
	assert_true(Sprites.texture("shrine_rubble") != null, "shrine rubble")


func test_qingshi_has_field_and_herb_places() -> void:
	var data := GameData.load_from_dir()
	var types: Array = []
	for place: Dictionary in data.regions["qingshi_village"].get("places", []):
		types.append(place["type"])
	for t in ["field_plot", "gather", "shrine"]:
		assert_true(types.has(t), "qingshi has a %s place" % t)
	var fields := 0
	for lm: Dictionary in data.regions["qingshi_village"]["map"]["landmarks"]:
		if lm["kind"] == "field":
			fields += 1
	assert_true(fields >= 2, "big fields stay landmarks")


func test_herb_bed_has_tufts_and_soil() -> void:
	assert_true(Sprites.for_place("decor_grass", "qingshi_village", "Spring") != null, "pack tuft for the bed")
	assert_eq(Sprites.texture("field_soil").get_size(), Vector2(16, 16))
	assert_eq(Sprites.texture("herb_soil").get_size(), Vector2(16, 16))
