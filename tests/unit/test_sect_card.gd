extends TestCase
## SectCard (WU-602): opens on sect_joined with the sect name and first step, Continue has focus, close emits, blocks the HUD.

func _frames(n: int = 4) -> void:
	for i in n:
		await (Engine.get_main_loop() as SceneTree).process_frame


func test_home_line() -> void:
	assert_eq(SectCard.home_line({"home_days": 0, "home_region_name": "Azure Peak"}), "You are at the sect's home")
	assert_eq(SectCard.home_line({"home_days": 3, "home_region_name": "Azure Peak"}), "Home: Azure Peak, 3 days' walk")
	assert_eq(SectCard.home_line({"home_days": 1, "home_region_name": "Azure Peak"}), "Home: Azure Peak, 1 day's walk")


func test_hud_opens_card_on_join() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	var card: SectCard = hud.get("_sect_card")
	assert_false(card.visible)
	var blocked_before: bool = hud.call("_is_blocking")
	gs.player.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	EventBus.sect_joined.emit("azure_cloud_sect")
	await _frames()
	assert_true(card.visible)
	assert_true(card.all_text().contains("Azure Cloud Sect"))
	assert_true(card.all_text().contains("First step:"))
	assert_true(card.button().has_focus(), "Continue holds focus for the gamepad")
	assert_true(hud.call("_is_blocking"), "the card blocks the HUD")
	var closed := [false]
	card.closed.connect(func() -> void: closed[0] = true)
	card.close()
	assert_true(closed[0])
	await _frames()
	assert_eq(hud.call("_is_blocking"), blocked_before, "closing the card releases only its own block")
	gs.end_session()
	root.remove_child(hud)
	hud.free()


func test_promotion_card() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	var card: SectCard = hud.get("_sect_card")
	gs.player.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 0}
	EventBus.sect_promoted.emit("azure_cloud_sect", 1)
	await _frames()
	assert_true(card.visible)
	assert_true(card.all_text().contains("Promoted: "))
	assert_true(card.all_text().contains("Next rank:"), "a next rank is shown mid-ladder")
	assert_true(card.button().has_focus())
	card.close()
	var top: int = gs.data.sects["azure_cloud_sect"].ranks.size() - 1
	gs.player.sect = {"id": "azure_cloud_sect", "rank": top, "contribution": 0}
	EventBus.sect_promoted.emit("azure_cloud_sect", top)
	await _frames()
	assert_true(card.visible)
	assert_false(card.all_text().contains("Next rank:") or card._step.visible, "no Next rank row at the top")
	card.close()
	gs.end_session()
	root.remove_child(hud)
	hud.free()


## Review: a promotion from the mission board (which stays open) waits for it to close, then takes focus.
func test_promotion_waits_for_open_menu() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	var card: SectCard = hud.get("_sect_card")
	var menu: Control = hud.get("_choice_menu")
	gs.player.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 0}
	menu.visible = true
	EventBus.sect_promoted.emit("azure_cloud_sect", 1)
	await _frames()
	assert_false(card.visible, "the promotion card waits while a menu is open")
	menu.visible = false
	hud.call("_update_modal")
	await _frames()
	assert_true(card.visible, "it plays once the menu closes")
	assert_true(card.button().has_focus())
	card.close()
	gs.end_session()
	root.remove_child(hud)
	hud.free()


func test_perk_line() -> void:
	assert_eq(SectCard.perk_line("gather qi x1.5"), "Gather qi 1.5x faster")
	assert_eq(SectCard.perk_line("hear Elder Feng's lecture each month"), "Hear Elder Feng's lecture each month")


func test_hall_services_for_fresh_disciple() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male")
	assert_eq(Guidance.hall_services(c, gs.data, "azure_peak", 0).size(), 0, "rogues get no rows")
	c.alignment = 0
	c.realm_index = 1
	assert_true(Sects.join(c, gs.data, "azure_cloud_sect")["ok"])
	var rows := Guidance.hall_services(c, gs.data, "azure_peak", 0)
	assert_true(rows.size() <= 4)
	var text := "\n".join(rows)
	assert_true(text.contains("Mission board:"), text)
	assert_true(text.contains("Next rank:"), text)


func test_report_card_and_queue_behind_menu() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	var card: SectCard = hud.get("_sect_card")
	gs.player.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	var menu: Control = hud.get("_choice_menu")
	menu.visible = true
	EventBus.sect_joined.emit("azure_cloud_sect")
	await _frames()
	assert_false(card.visible, "the join card waits while the hall menu is open")
	menu.visible = false
	hud.call("_update_modal")
	await _frames()
	assert_true(card.visible, "it plays once the menu closes")
	card.close()
	await _frames()
	var item_id := String(gs.data.items.keys()[0])
	gs.last_report_line = "Welcome, Lin."
	EventBus.sect_reported.emit("azure_cloud_sect", {item_id: 2})
	await _frames()
	assert_true(card.visible)
	var text := card.all_text()
	assert_true(text.contains("Welcome to the hall"), text)
	assert_true(text.contains("Welcome, Lin."), text)
	assert_true(text.contains("2 x %s" % gs.data.items[item_id].name), text)
	assert_true(card.button().has_focus())
	card.close()
	gs.end_session()
	root.remove_child(hud)
	hud.free()


func test_open_lecture_text() -> void:
	var card := SectCard.new()
	card.open_lecture("Azure Cloud Sect", "the dawn lecture", "Elder Feng speaks of wind.", 12, "", Color.CYAN)
	var t := card.all_text()
	assert_true(t.contains("The dawn lecture"))
	assert_true(t.contains("Elder Feng speaks of wind."))
	assert_true(t.contains("+12 qi"))
	assert_false(t.contains("Insight glimpsed"))
	var scene: Control = null
	for n in card._rows.get_children():
		if n is SectCard.LectureScene:
			scene = n
	assert_true(scene != null and scene.custom_minimum_size.x > 0 and scene.custom_minimum_size.y > 0, "vignette has a size")
	card.open_lecture("Azure Cloud Sect", "x", "Line.", 0, "Wind Glimpse", Color.CYAN)
	t = card.all_text()
	assert_true(t.contains("bottleneck"))
	assert_true(t.contains("Insight glimpsed: Wind Glimpse"))
	card.free()


func test_lecture_moment_waits_for_open_menu() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	var card: SectCard = hud.get("_sect_card")
	var menu: Control = hud.get("_choice_menu")
	gs.player.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 0}
	menu.visible = true
	EventBus.sect_lecture_attended.emit("azure_cloud_sect", {"name": "the lecture", "line": "", "qi": 5, "insight_name": ""})
	await _frames()
	assert_false(card.visible, "waits while a menu is open")
	menu.visible = false
	hud.call("_update_modal")
	await _frames()
	assert_true(card.visible)
	assert_true(card.all_text().contains("You attend the lecture."))
	assert_true(card.button().has_focus())
	card.close()
	gs.end_session()
	root.remove_child(hud)
	hud.free()


## GFX-246: each of the join, report and promotion modes carries a header vignette; lecture mode keeps its own scene.
func test_modes_have_vignettes() -> void:
	var gd: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	var card := SectCard.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(card)
	card.open({"name": "Azure", "rank_name": "Outer", "duty": "d", "perks": PackedStringArray(), "first_step": "go"}, Color.SKY_BLUE)
	assert_true(card.vignette != null and card.vignette.mode == "join" and card.vignette.custom_minimum_size.x > 0 and card.vignette.custom_minimum_size.y > 0)
	card.open_report("Azure", "Outer", "Welcome", [], PackedStringArray(), gd, Color.SKY_BLUE)
	assert_eq(card.vignette.mode, "report")
	assert_eq(card.vignette.custom_minimum_size, Vector2(SectCard.SectVignette.W, SectCard.SectVignette.H))
	card.open_promotion("Azure", {"rank_name": "Inner"}, true, Color.SKY_BLUE)
	assert_eq(card.vignette.mode, "promote")
	card.open_lecture("Azure", "lecture", "line", 5, "", Color.SKY_BLUE)
	assert_true(card.vignette == null)
	card.free()


## GFX-250: the vignette is 2x (480x128), carries the sect id for its props, and draws without error for every sect and mode.
func test_vignette_sect_props() -> void:
	assert_eq(Vector2(SectCard.SectVignette.W, SectCard.SectVignette.H), Vector2(480, 128))
	var card := SectCard.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(card)
	for sid in ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]:
		card.open({"name": "S", "rank_name": "Outer", "duty": "d", "perks": PackedStringArray(), "first_step": "go"}, Color.SKY_BLUE, sid)
		assert_eq(card.vignette.sect_id, sid)
		card.vignette.queue_redraw()
		await (Engine.get_main_loop() as SceneTree).process_frame
	card.free()


## GFX-248: the lecture hall is drawn at 2x (480x144), centred, with a scene node.
func test_lecture_scene_is_large() -> void:
	var card := SectCard.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(card)
	card.open_lecture("Azure", "lecture", "line", 5, "", Color.SKY_BLUE)
	var found := false
	for c in card._rows.get_children():
		if c is SectCard.LectureScene:
			found = true
			assert_true(c.custom_minimum_size.x >= 480 and c.custom_minimum_size.y >= 140)
	assert_true(found)
	card.free()


## WU-717: vignettes draw pack sprites (player sheet, the sect's pooled disciple sheets) and every mode draws for all sects.
func test_vignette_pack_people() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	for sect: String in ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]:
		var prefix := SectCard.SectVignette.disciple_prefix(sect, "steward")
		assert_true(prefix != "", "%s has a pooled disciple sheet" % sect)
		assert_true(SectCard.SectVignette.pack_frame(prefix, "left") != null, sect)
		var nodes: Array[SectCard.SectVignette] = []
		for mode: String in ["join", "report", "promote"]:
			var v := SectCard.SectVignette.new()
			v.sect_id = sect
			v.mode = mode
			v.color = Color.CORNFLOWER_BLUE
			nodes.append(v)
		for mode: String in ["ready", "won", "lost", "champion"]:
			var a := SectContestCard.ContestArena.new()
			a.setup(sect, Color.CORNFLOWER_BLUE, {})
			a.mode = mode
			nodes.append(a)
		for n in nodes:
			root.add_child(n)
		await (Engine.get_main_loop() as SceneTree).process_frame
		await (Engine.get_main_loop() as SceneTree).process_frame
		for n in nodes:
			n.free()
	assert_true(SectCard.SectVignette.pack_frame("player_", "right", true) != null, "player strike frame")
	assert_true(SectCard.SectVignette.pack_frame("", "right") == null, "no prefix, no pack frame")


## WU-719: every sect's hall and examiner elders resolve a named pack sheet, and the three sects use distinct hall elders.
func test_each_sect_resolves_named_elders() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	var halls := {}
	for sect_id: String in gs.data.sects:
		for role in ["hall", "examiner"]:
			var prefix := SectCard.SectVignette.elder_prefix(sect_id, role)
			assert_true(prefix.begins_with("npc_"), "%s %s resolves a named sheet" % [sect_id, role])
			assert_true(SectCard.SectVignette.pack_frame(prefix, "left") != null, "%s %s has an idle frame" % [sect_id, role])
		halls[SectCard.SectVignette.elder_prefix(sect_id, "hall")] = true
	assert_eq(halls.size(), gs.data.sects.size(), "no two sects share a hall elder")
	assert_eq(SectCard.SectVignette.elder_prefix("no_such_sect", "hall"), "", "an unknown sect falls back to today's figure")
	gs.end_session()


## C-480: each sect's elder lines resolve to "<Elder name>: line", are used by the cards, and a sect without them falls back.
func test_elder_lines_used_and_fallback() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	for sect_id: String in gs.data.sects:
		var def: SectDef = gs.data.sects[sect_id]
		for key: String in Sects.ELDER_LINE_KEYS:
			var line := Sects.elder_line(gs.data, sect_id, key, "Lin")
			assert_true(line.contains(": "), "%s %s has a named line" % [sect_id, key])
			assert_false(line.contains("{player}"), "%s %s fills {player}" % [sect_id, key])
		assert_true(Sects.elder_line(gs.data, sect_id, "join", "Lin").begins_with(String(gs.data.npcs[def.elder_npc("hall")].name)), "%s join is the hall elder's" % sect_id)
	var sect_id: String = gs.data.sects.keys()[0]
	var card := SectCard.new()
	root.add_child(card)
	card.open_report("S", "Outer", "Welcome.", [], PackedStringArray(), gs.data, Color.WHITE, sect_id)
	assert_true(card.all_text().contains(Sects.elder_line(gs.data, sect_id, "report", "Lin")), "the report card shows the hall elder's line")
	var def0: SectDef = gs.data.sects[sect_id]
	var saved := def0.elder_lines
	def0.elder_lines = {}
	assert_eq(Sects.elder_line(gs.data, sect_id, "join", "Lin"), "", "no lines: empty, the card keeps its own text")
	card.open_report("S", "Outer", "Welcome.", [], PackedStringArray(), gs.data, Color.WHITE, sect_id)
	assert_true(card.all_text().contains("Welcome."), "the fallback card still reads")
	def0.elder_lines = saved
	card.free()
	gs.end_session()
