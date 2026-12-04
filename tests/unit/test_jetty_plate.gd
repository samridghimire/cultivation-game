extends TestCase
## WU-699: a jetty's name plate sits beside the planks on the bank, never on them.


func _plate(spot: Dictionary) -> Rect2:
	var sz := Interactable.label_text_size(String(spot["display_name"]))
	var pos := Vector2(float(spot["pos"][0]), float(spot["pos"][1]))
	var size := Vector2(float(spot["size"][0]), float(spot["size"][1]))
	var off := Vector2(float(spot.get("label_offset", [0, 0])[0]), float(spot.get("label_offset", [0, 0])[1]))
	return Rect2(pos + Vector2(-sz.x / 2.0, -size.y / 2.0 - 8.0 - sz.y * 0.8) + off, sz)


func test_jetty_plate_clears_the_planks() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var checked := 0
	for region: Dictionary in gs.data.regions.values():
		if region["id"] != "misty_forest" and region["id"] != "qingshi_village":
			continue
		for lm: Dictionary in region["map"]["landmarks"]:
			if lm["kind"] != "jetty":
				continue
			var planks: Rect2 = Scenery.jetty_layout(region, lm)["rect"]
			for spot: Dictionary in region["places"]:
				if spot.get("type", "") == "fishing" and String(spot["display_name"]).contains("Jetty"):
					checked += 1
					assert_false(_plate(spot).grow(2.0).intersects(planks), "%s: plate off the planks" % region["id"])
	assert_eq(checked, 2)


## GFX-309: the marsh's Bog Pond Shore plate sits below the jetty, not on its planks.
func test_marsh_shore_plate_clears_the_planks() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var region: Dictionary = gs.data.regions["withered_bone_marsh"]
	var checked := 0
	for lm: Dictionary in region["map"]["landmarks"]:
		if lm["kind"] != "jetty":
			continue
		var planks: Rect2 = Scenery.jetty_layout(region, lm)["rect"]
		for spot: Dictionary in region["places"]:
			if spot.get("display_name", "") == "Bog Pond Shore":
				checked += 1
				assert_false(_plate(spot).grow(2.0).intersects(planks), "marsh: plate off the planks")
	assert_eq(checked, 1)
