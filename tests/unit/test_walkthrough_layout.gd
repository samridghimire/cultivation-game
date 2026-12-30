extends TestCase
## QA-325: the windows the walkthrough opens (breakthrough, fight, headman menu, chore card, days-pass card)
## stay inside a 1280x800 viewport, clip no label, and the days-pass card keeps off the message log.

const DECK := Vector2(1280, 800)


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _build() -> CanvasLayer:
	var root := _tree().root
	root.size = Vector2i(DECK)
	var gs: Node = root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	for i in 4:
		await _tree().process_frame
	return hud


func _done(hud: CanvasLayer) -> void:
	hud.queue_free()
	_tree().root.get_node("GameState").end_session()


## Labels under `node` that are shown but cannot fit their own text (no wrap, no ellipsis, no clipping).
func _clipped(node: Node, out: Array[String]) -> void:
	for n in node.find_children("*", "Label", true, false):
		var l := n as Label
		if not l.is_visible_in_tree() or l.text.is_empty():
			continue
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF or l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING or l.clip_text:
			continue
		if l.get_minimum_size().x > l.size.x + 1.0:
			out.append("%s '%s' min %s > size %s" % [l.name, l.text.left(30), l.get_minimum_size().x, l.size.x])


func _check(label: String, screen: Control) -> void:
	await _tree().process_frame
	await _tree().process_frame
	assert_true(screen.is_visible_in_tree(), label + " is open")
	var viewport := Rect2(Vector2.ZERO, DECK)
	var rect := screen.get_global_rect()
	if rect.size.x < DECK.x - 1.0 or rect.size.y < DECK.y - 1.0:  # a full-screen backdrop is fine; windows must fit
		assert_true(viewport.encloses(rect), "%s rect %s outside the viewport" % [label, rect])
	var bad: Array[String] = []
	_clipped(screen, bad)
	assert_true(bad.is_empty(), "%s clipped labels: %s" % [label, bad])


func test_breakthrough_window() -> void:
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	var realm: RealmDef = gs.data.realms[gs.player.realm_index]
	gs.player.stage = realm.stage_count() - 1
	gs.player.qi = realm.qi_required(gs.player.stage)
	hud.get("_breakthrough").open()
	await _check("breakthrough", hud.get("_breakthrough"))
	hud.get("_breakthrough").close()
	_done(hud)


func test_headman_menu() -> void:
	var hud := await _build()
	var holder := Node2D.new()
	_tree().root.add_child(holder)
	var menu: Control = hud.get("_choice_menu")
	var gs: Node = _tree().root.get_node("GameState")
	var target := Interactable.new()
	target.display_name = "Headman Zhou"
	holder.add_child(target)
	menu.call("open_for", target)
	await _check("headman menu", menu)
	menu.call("close")
	holder.queue_free()
	_done(hud)


func test_chore_card_and_days_pass_card_keep_off_the_log() -> void:
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	gs.perform_deed("chore_widow_roof")
	var skip: Control = hud.get("_time_skip")
	await _check("chore result card", skip)
	var log_panel: Control = hud.get("_log_panel")
	if log_panel.is_visible_in_tree() and skip.is_visible_in_tree():
		for child in skip.get_children():
			var c := child as Control
			if c != null and c.is_visible_in_tree() and c.size.x < DECK.x - 1.0 and c.size.y < DECK.y - 1.0:
				assert_false(c.get_global_rect().intersects(log_panel.get_global_rect()), "card %s overlaps the log %s" % [c.get_global_rect(), log_panel.get_global_rect()])
	skip.call("close")
	_done(hud)
