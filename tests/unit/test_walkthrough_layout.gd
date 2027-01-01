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


## QA-326: the fight window at full log (a long fight, spoils, advice, rating), both the grown playback state and the finished one.
func test_fight_window_full_log() -> void:
	var hud := await _build()
	var report: Control = hud.get("_combat_report")
	var lines := PackedStringArray()
	var trace: Array = []
	for i in 40:
		lines.append("Round %d: you strike the Gray Boar for %d damage; it gores you for %d." % [i + 1, 3 + i, 2 + i])
		trace.append([100 - i, 120 - i])
	var spoils := PackedStringArray(["Boar Tusk x2", "Boar Hide", "Spirit Grass x3"])
	report.call("show_fight", "Gray Boar", true, lines, "Rest and eat before the next fight.", spoils, trace, 100, 120, false, "Fair fight", "", [])
	await _check("fight window (playing, grown)", report)
	report.call("skip")
	await _check("fight window (finished)", report)
	report.call("show_fight", "Gray Boar", false, lines, "Rest and eat before the next fight.", spoils)
	await _check("fight window (defeat, no bars)", report)
	report.call("skip")
	report.visible = false
	_done(hud)


## QA-326: the sect hall menu for a member (overview, mission board, lecture, outing, ...).
func test_sect_hall_menu_for_a_member() -> void:
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	gs.player.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 40}
	var hall: Interactable = load("res://src/world/interactables/sect_hall.gd").new()
	hall.sect = "azure_cloud_sect"
	hall.display_name = "Azure Cloud Hall"
	_tree().root.add_child(hall)
	var menu: Control = hud.get("_choice_menu")
	menu.call("open_for", hall)
	await _check("sect hall menu", menu)
	menu.call("close")
	hall.queue_free()
	_done(hud)


## QA-326: a friend's menu with every row, the courtship and proposal rows greyed.
func test_friend_menu_with_marriage_rows_greyed() -> void:
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	gs.player.gender = "male"
	gs.npc_favor["xiao_ling"] = int(gs.data.family["courtship"]["min_favor"])
	var npc: Node = load("res://src/world/interactables/npc.gd").new()
	npc.npc_id = "xiao_ling"
	npc.display_name = "Xiao Ling"
	_tree().root.add_child(npc)
	var greyed := 0
	for o: Dictionary in npc.get_options():
		if (String(o["label"]).begins_with("Court ") or String(o["label"]).begins_with("Propose ")) and bool(o.get("disabled", false)):
			greyed += 1
	assert_gt(greyed, 0, "the staged friend shows greyed marriage rows")
	var menu: Control = hud.get("_choice_menu")
	menu.call("open_for", npc)
	await _check("friend menu", menu)
	menu.call("close")
	npc.queue_free()
	_done(hud)


## WU-853: after a breakthrough outcome and Continue no part of the window stays visible, and an encounter
## window opened next shows no other modal frame behind it.
func test_encounter_has_no_ghost_frame() -> void:
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	var bt: BreakthroughScreen = hud.get("_breakthrough")
	bt.open()
	bt.debug_show_outcome(false, 120)
	await _tree().process_frame
	bt.call("_on_continue")
	await _tree().process_frame
	assert_false(bt.is_visible_in_tree(), "breakthrough window hides after Continue")
	gs.pending_encounter = "road_overturned_cart"
	var enc: Control = hud.get("_encounter")
	enc.open()
	await _tree().process_frame
	await _tree().process_frame
	assert_true(enc.is_visible_in_tree(), "encounter window is open")
	var ghosts: Array[String] = []
	var modals: Array = hud.get("_screens").values()
	modals.append(bt)
	for m: Variant in modals:
		var c := m as Control
		if c != null and c != enc and c.is_visible_in_tree():
			ghosts.append("%s %s" % [c.name, c.get_global_rect()])
	assert_true(ghosts.is_empty(), "other modal frames visible behind the encounter: %s" % [ghosts])
	_done(hud)


func test_crafting_window_fits() -> void:  # WU-864
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	gs.player.add_item("qi_gathering_pill", 3)
	var screen: Control = CraftingScreen.new()
	hud.add_child(screen)
	screen.call("open")
	await _check("crafting", screen)
	screen.queue_free()
	_done(hud)


func test_shop_window_fits() -> void:  # WU-867
	var hud := await _build()
	var screen: Control = ShopScreen.new()
	hud.add_child(screen)
	screen.call("open", "Merchant")
	await _check("shop", screen)
	screen.queue_free()
	_done(hud)


func test_techniques_window_fits() -> void:  # WU-868
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	gs.player.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	var screen: Control = TechniquesScreen.new()
	hud.add_child(screen)
	screen.call("open")
	await _check("techniques", screen)
	screen.queue_free()
	_done(hud)
