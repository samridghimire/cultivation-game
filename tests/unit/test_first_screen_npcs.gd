extends TestCase
## WU-706: on day 1 nobody stands on the spawn point and no named NPC's plate lies across a place label.


func _plate(pos: Vector2, text: String) -> Rect2:
	var sz := Interactable.label_text_size(text)
	return Rect2(pos + Vector2(-sz.x / 2.0, -15.0 - 8.0 - sz.y * 0.8), sz)


func test_nobody_stands_on_the_spawn_on_day_one() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var region: Dictionary = gs.data.regions["qingshi_village"]
	var spawn := Vector2(float(region["spawn"][0]), float(region["spawn"][1]))
	var checked := 0
	for npc: Dictionary in gs.data.npcs.values():
		if String(npc.get("region", "")) != "qingshi_village":
			continue
		var spot: Dictionary = Folk.spot_for(gs.data, npc, 1, "clear", [])
		checked += 1
		assert_true((spot["pos"] as Vector2).distance_to(spawn) >= 64.0, "%s is clear of the spawn" % npc["id"])
	assert_true(checked > 0)


func test_hunter_ma_plate_clears_place_labels() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var region: Dictionary = gs.data.regions["qingshi_village"]
	var ma: Dictionary = gs.data.npcs["hunter_ma"]
	for day in [1, 2, 3, 4, 5, 6, 7]:
		var spot: Dictionary = Folk.spot_for(gs.data, ma, day, "clear", [])
		var plate := _plate(spot["pos"], "Hunter Ma")
		for p: Dictionary in region["places"]:
			var name := String(p["display_name"])
			var pos := Vector2(float(p["pos"][0]), float(p["pos"][1]))
			var size := Vector2(float(p["size"][0]), float(p["size"][1]))
			var lsz := Interactable.label_text_size(name)
			var label := Rect2(pos + Vector2(-lsz.x / 2.0, -size.y / 2.0 - 8.0 - lsz.y * 0.8), lsz)
			assert_false(plate.intersects(label), "day %d: Ma's plate clear of %s" % [day, name])
