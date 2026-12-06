extends TestCase
## GFX-317: at spawn in Qingshi Village (1280x800, camera on the player) no place the day-1 goals name sits under a HUD card.

const DECK := Vector2(1280, 800)
const HudScript := preload("res://src/ui/hud.gd")


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func test_named_places_clear_of_hud_cards() -> void:
	await _check(DECK)


## WU-714: the same at 1280x720 and with every place a day-1..7 card line can name.
func test_card_named_places_clear_at_720() -> void:
	await _check(Vector2(1280, 720))


func _check(deck: Vector2) -> void:
	var root := _tree().root
	root.size = Vector2i(deck)
	var gs: Node = root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	for i in 4:
		await _tree().process_frame
	var rects: Array[Rect2] = []
	for n: String in ["_status_panel", "_guide_panel", "_log_panel"]:
		rects.append((hud.get(n) as Control).get_global_rect())
	var region: Dictionary = gs.data.regions["qingshi_village"]
	var spawn := Vector2((region["spawn"] as Array)[0], (region["spawn"] as Array)[1])
	# The names the day-1 goal ladder uses: fishing, the workshop, the meditation spot (Elder Mo's rock).
	var named: Array[String] = [Guidance._first_place_of_type(gs.data, "qingshi_village", "fishing"), Guidance.workshop_place(gs.data, "qingshi_village")]
	for t: String in ["meditation", "gather", "bounty_board", "sect_hall"]:
		named.append(Guidance._first_place_of_type(gs.data, "qingshi_village", t))
	for n: String in ["Headman Zhou", "Village Herb Slope", "Meditation Rock", "Hunters' Bounty Board", "Sect Recruitment Hall"]:
		named.append(n)
	var checked := 0
	for p: Dictionary in region["places"]:
		if String(p.get("display_name", "")) not in named or String(p.get("display_name", "")) == "":
			continue
		var size := Vector2((p["size"] as Array)[0], (p["size"] as Array)[1])
		var centre := Vector2((p["pos"] as Array)[0], (p["pos"] as Array)[1]) - spawn + deck / 2.0
		var box := Rect2(centre - size / 2.0, size)
		checked += 1
		for r in rects:
			assert_false(box.intersects(r), "%s %s sits under a HUD card %s at %s" % [p["display_name"], box, r, deck])
	assert_true(checked >= 5, "found the named places")
	# WU-715: Elder Mo (no place entry) at his day-1 work spot (his `pos` is the rest-day home, test_folk_spots): his body and plate clear of the cards too.
	var mo: Dictionary = gs.data.npcs["elder_mo"] if gs.data.npcs.has("elder_mo") else {}
	var spots: Array = [(mo.get("spots", {}) as Dictionary).get("work", [540, 300])]
	for sp: Array in spots:
		var c := Vector2(sp[0], sp[1]) - spawn + deck / 2.0
		var body := Rect2(c - Vector2(16, 40), Vector2(32, 42)).merge(Rect2(c - Vector2(30, 62), Vector2(60, 20)))
		for r in rects:
			assert_false(body.intersects(r), "Elder Mo at %s sits under a HUD card %s at %s" % [sp, r, deck])
	hud.queue_free()
	gs.end_session()
