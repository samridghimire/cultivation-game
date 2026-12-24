extends TestCase
## WU-789: no place sits under a HUD panel when the camera is clamped into a map corner.

const HudScript := preload("res://src/ui/hud.gd")
const VIEW := Vector2(1280, 800)


func test_hand_made_region_is_flagged() -> void:
	var region := {"map": {"size": [1600, 1000]}, "places": [{"display_name": "Hidden Hall", "pos": [60, 60], "size": [64, 64]}, {"display_name": "Clear Hall", "pos": [800, 500], "size": [64, 64]}]}
	var hit := HudScript.covered_places(region, VIEW, HudScript.panel_rects_for(VIEW))
	assert_eq(hit, ["Hidden Hall"] as Array[String])


func test_no_region_has_covered_places() -> void:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/regions.json"))
	var rects := HudScript.panel_rects_for(VIEW)
	for id: String in doc:
		if not (doc[id] is Dictionary) or not (doc[id] as Dictionary).has("places"):
			continue
		assert_eq(HudScript.covered_places(doc[id], VIEW, rects), [] as Array[String], "%s has places under the HUD" % id)


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _frames() -> void:
	for _i in 3:
		await _tree().process_frame


## WU-795: the constant rects are >= the live HUD panels (Next steps at its tallest) at 1280x800, anchored to the same corners.
func test_constants_cover_the_live_panels() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var win: Window = root
	var old_size := win.size
	win.size = Vector2i(1280, 800)
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	# Next steps at its tallest: a wrapped goal plus the hunt, season and hint lines.
	var long_line := "Goal: Reach Tribulation Transcendence Middle and then keep going"
	(hud.get("_goal") as Label).text = long_line
	(hud.get("_hunt") as Label).text = "Easy fight: Stair Crag Goat · 100%"
	(hud.get("_season_task") as Label).text = "Season task: gather the spring herbs on the slope"
	(hud.get("_season_task") as Label).visible = true
	(hud.get("_hint") as Label).text = "Make a friend: lend Yun Feng a hand 0/20"
	(hud.get("_hint") as Label).visible = true
	await _frames()
	var view := Vector2(win.size)
	var rects := HudScript.panel_rects_for(view)
	var live := {
		"status": hud.get("_status_panel") as Control,
		"guide": hud.get("_guide_panel") as Control,
		"log": hud.get("_log_panel") as Control,
		"key_bar": hud.get("_key_bar") as Control,
	}
	for key: String in live:
		var c: Control = live[key]
		var r: Rect2 = c.get_global_rect()
		var k: Rect2 = rects[key]
		assert_true(k.size.x >= r.size.x - 0.5 and k.size.y >= r.size.y - 0.5, "%s: constant %s is smaller than the live panel %s" % [key, k.size, r.size])
		assert_true(k.encloses(r.grow(-0.5)), "%s: constant rect %s does not enclose the live panel %s" % [key, k, r])
	hud.queue_free()
	win.size = old_size
