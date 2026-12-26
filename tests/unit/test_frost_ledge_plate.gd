extends TestCase
## GFX-519: Azure Peak's Frost Ledge plate sits under its ice art (below the art box bottom edge, x-range over the art), not beside it.


func test_frost_ledge_plate_sits_under_its_art() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var region: Dictionary = gs.data.regions["azure_peak"]
	var checked := 0
	for spot: Dictionary in region["places"]:
		if typeof(spot.get("look", "")) != TYPE_STRING or spot.get("look", "") != "frost":
			continue
		checked += 1
		var sz := Interactable.label_text_size(String(spot["display_name"]))
		var pos := Vector2(float(spot["pos"][0]), float(spot["pos"][1]))
		var size := Vector2(float(spot["size"][0]), float(spot["size"][1]))
		var off := Vector2(float(spot.get("label_offset", [0, 0])[0]), float(spot.get("label_offset", [0, 0])[1]))
		var plate := Rect2(pos + Vector2(-sz.x / 2.0, -size.y / 2.0 - 8.0 - sz.y * 0.8) + off, sz)
		var art := Rect2(pos - size / 2.0, size)
		assert_true(plate.position.y >= art.end.y - 12.0, "plate is below the art")
		assert_true(absf(plate.get_center().x - pos.x) < size.x, "plate stays under its art, not beside it")
	assert_eq(checked, 1)
