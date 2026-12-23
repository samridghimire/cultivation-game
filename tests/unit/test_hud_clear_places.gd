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
