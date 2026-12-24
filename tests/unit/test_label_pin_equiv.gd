extends TestCase
## PERF-024: the pin pass builds its obstacle rects once; the result is pinned by a golden hash of 150 random crowds.

const NPC_SCRIPT := preload("res://src/world/interactables/npc.gd")
const VIEW := Rect2(0, 0, 1280, 800)
const GOLDEN := "abf0ed6df693f56a1e6b90326cb0a592"  # GFX-499: re-pinned, a place plate drifts at most 40 px sideways  # WU-769: re-pinned, a last pass fades a plate lying on another plate or place name  # GFX-278: re-pinned, a person's label also keeps off other persons' figures (WU-595: and the player's)  # WU-698: re-pinned, an unplaced person plate is hidden, not faded  # WU-703: re-pinned, a plate also leaves its own face and body  # REVIEW: re-pinned, that pass keeps off the player, seated figures and great beasts  # WU-716: re-pinned, a plate prefers a spot off building and stall art  # GFX-439: re-pinned, a place label keeps off the bodies of people whose own plate is hidden  # WU-766: re-pinned, a plate with no clear spot takes one off every body, else fades


func _scene_hash() -> String:
	var rng := seeded_rng()
	var out := PackedStringArray()
	for scene in 150:
		var nodes: Array = []
		for i in rng.randi_range(6, 24):
			var n: Interactable
			if rng.randf() < 0.6:
				n = NPC_SCRIPT.new()
				n.npc_id = "npc_%d" % i
			else:
				n = Interactable.new()
				n.size = Vector2(60, 60)
			n.display_name = "Name %d of the Hall" % rng.randi_range(0, 99)
			n.position = Vector2(rng.randf_range(100, 700), rng.randf_range(100, 500))
			if n.size == Vector2(32, 32) or n.get("npc_id") != null:
				n.size = Vector2(28, 28)
			nodes.append(n)
		Interactable.spread_on_screen(nodes, VIEW, [] as Array[Rect2], Vector2(400, 300))
		for n: Interactable in nodes:
			out.append("%.2f,%.2f,%s,%s" % [n.screen_lift, n.screen_shift_x, n.label_covered, n.crowd_hidden])
		for n: Node in nodes:
			n.free()
	return ("\n".join(out)).md5_text()


func test_pin_pass_output_is_unchanged() -> void:
	var h := _scene_hash()
	if GOLDEN == "@GOLDEN@":
		print("GOLDEN=", h)
		return
	assert_eq(h, GOLDEN)


## REVIEW (WU-703 follow-up): after every pass, no drawn person plate sits on the player's body.
func test_no_person_plate_on_the_player() -> void:
	var rng := seeded_rng()
	var player := Vector2(400, 300)
	var body := Interactable.player_body_rect(player)
	for scene in 60:
		var nodes: Array = []
		for i in rng.randi_range(6, 18):
			var n: Interactable = NPC_SCRIPT.new()
			n.npc_id = "npc_%d" % i
			n.size = Vector2(28, 28)
			n.display_name = "Name %d of the Hall" % rng.randi_range(0, 99)
			n.position = player + Vector2(rng.randf_range(-120, 120), rng.randf_range(-90, 90))
			nodes.append(n)
		Interactable.spread_on_screen(nodes, VIEW, [] as Array[Rect2], player)
		for n: Interactable in nodes:
			if n.label_drawn():
				assert_false(n.drawn_label_rect(VIEW).intersects(body), "scene %d: %s's plate on the player" % [scene, n.display_name])
		for n: Node in nodes:
			n.free()
