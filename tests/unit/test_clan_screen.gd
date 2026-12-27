extends TestCase
## FAM-005b: the clan screen (found a clan, deposit, ranks, recruit).


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _founder() -> CharacterData:
	var c := new_character()
	c.gender = "male"
	c.surname = "Lin"
	c.realm_index = data().realm_index_of("foundation_establishment")
	c.inventory = {"spirit_stone": 1000}
	c.abode = "waterfall_cave"  # a clan needs a seat (FAM-005c)
	return c


func _buttons(screen: Control) -> Array:
	return screen.find_children("*", "Button", true, false)


func _button(screen: Control, text_prefix: String) -> Button:
	for b: Button in _buttons(screen):
		if b.text.begins_with(text_prefix):
			return b
	return null


func test_founding_text_names_realm_cost_and_time() -> void:
	var text := ClanScreen.founding_text(data())
	var r := Clans.rules(data())
	assert_true(text.contains(data().realms[data().realm_index_of(String(r["min_realm"]))].name), text)
	assert_true(text.contains("%d spirit stones" % int(r["found_cost"])), text)


func test_found_button_disabled_with_reason_then_founds() -> void:
	var gs := _root().get_node("GameState")
	var weak := _founder()
	weak.realm_index = 1
	gs.start_session(weak)
	var screen := ClanScreen.new()
	screen._rebuild()
	assert_true(screen._found_button.disabled)
	assert_true(screen._found_status.text.contains("realm"), screen._found_status.text)
	gs.start_session(_founder())
	screen._rebuild()
	assert_false(screen._found_button.disabled)
	assert_eq(screen._found_button.text, "Found the Lin Clan")
	screen._found()
	assert_true(gs.clan != null, "clan founded")
	screen._rebuild()
	assert_false(screen._found_box.visible)
	assert_eq(screen._title.text, "Lin Clan")
	assert_eq(screen._selected, "m:" + gs.player.id, "the head is listed first")
	screen.free()


func test_deposit_moves_stones_into_treasury() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	gs.found_clan()
	var carried: int = gs.player.item_count("spirit_stone")
	var screen := ClanScreen.new()
	screen._rebuild()
	screen._deposit(100)
	assert_eq(gs.clan.treasury, 100)
	assert_eq(gs.player.item_count("spirit_stone"), carried - 100)
	screen.free()


func test_members_sorted_by_rank_and_rank_change() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	gs.found_clan()
	var wife := new_character(7)
	wife.id = "gen_test_wife"
	wife.name = "Su Mei"
	wife.gender = "female"
	wife.age_days = 20 * Calendar.DAYS_PER_YEAR
	wife.realm_index = data().realm_index_of("foundation_establishment")
	gs.npcs[wife.id] = wife
	gs.clan.members[wife.id] = "core"
	var people: Dictionary = gs.npcs.duplicate()
	people[gs.player.id] = gs.player
	var order := ClanScreen.sorted_members(gs.clan, people, data())
	assert_eq(order, [gs.player.id, wife.id] as Array[String])
	var screen := ClanScreen.new()
	screen._rebuild()
	screen._select("m:" + wife.id)
	var make_elder := _button(screen, "Make Elder")
	assert_true(make_elder != null, "rank buttons for a member")
	assert_false(make_elder.disabled)
	make_elder.pressed.emit()
	assert_eq(String(gs.clan.members[wife.id]), "elder")
	screen.free()


func test_recruit_candidates_show_reason_and_recruit() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	gs.found_clan()
	var screen := ClanScreen.new()
	var candidates := ClanScreen.recruit_candidates(gs.clan, gs.npcs, data(), gs.current_region)
	var adult: CharacterData = null
	for c: CharacterData in candidates:
		assert_false(gs.clan.members.has(c.id))
		if adult == null and c.age_years() >= int(data().family.get("adult_age", 16)):
			adult = c
	assert_true(adult != null, "someone to recruit in the start region")
	gs.npc_favor[adult.id] = 0
	screen._rebuild()
	screen._select("r:" + adult.id)
	var recruit := _button(screen, "Recruit")
	assert_true(recruit.disabled)
	assert_true(screen._status.text.contains("trust"), screen._status.text)
	gs.npc_favor[adult.id] = 100
	screen._rebuild()
	screen._select("m:" + gs.player.id)
	screen._select("r:" + adult.id)
	recruit = _button(screen, "Recruit")
	assert_false(recruit.disabled)
	recruit.pressed.emit()
	assert_true(gs.clan.members.has(adult.id), "recruited")
	screen.free()


func test_hud_registers_clan_screen_on_its_action() -> void:
	assert_true(InputMap.has_action("toggle_clan"))
	var hud: Node = load("res://src/ui/hud.tscn").instantiate()
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	_root().add_child(hud)
	assert_true(hud._screens.get("toggle_clan") is ClanScreen)
	hud.free()


## WU-020: the family screen opens from anywhere with F or the right trigger.
func test_family_hotkey_opens_family_screen() -> void:
	assert_true(InputMap.has_action("toggle_family"))
	var has_key := false
	var has_trigger := false
	for ev in InputMap.action_get_events("toggle_family"):
		has_key = has_key or ev is InputEventKey
		has_trigger = has_trigger or (ev is InputEventJoypadMotion and ev.axis == JOY_AXIS_TRIGGER_RIGHT)
	assert_true(has_key, "keyboard binding")
	assert_true(has_trigger, "right trigger binding")
	var hud: Node = load("res://src/ui/hud.tscn").instantiate()
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	_root().add_child(hud)
	var family: Control = hud._screens.get("toggle_family")
	assert_true(family is FamilyScreen)
	var ev := InputEventAction.new()
	ev.action = "toggle_family"
	ev.pressed = true
	hud._unhandled_input(ev)
	assert_true(family.visible, "opened")
	hud._unhandled_input(ev)
	assert_false(family.visible, "toggled closed")
	hud.free()


## WU-015: the journal opens with the left trigger on a gamepad, and the pad key bar has no empty brackets.
func test_journal_left_trigger_opens_journal() -> void:
	var has_trigger := false
	for ev in InputMap.action_get_events("toggle_journal"):
		has_trigger = has_trigger or (ev is InputEventJoypadMotion and ev.axis == JOY_AXIS_TRIGGER_LEFT and ev.axis_value == 1.0)
	assert_true(has_trigger, "left trigger binding")
	var hud: Node = load("res://src/ui/hud.tscn").instantiate()
	_root().get_node("GameState").start_session(_founder())
	_root().add_child(hud)
	var journal: Control = hud._screens.get("toggle_journal")
	var ev := InputEventJoypadMotion.new()
	ev.axis = JOY_AXIS_TRIGGER_LEFT
	ev.axis_value = 1.0
	assert_true(ev.is_action("toggle_journal"), "trigger matches the action")
	var act := InputEventAction.new()
	act.action = "toggle_journal"
	act.pressed = true
	hud._unhandled_input(act)
	assert_true(journal.visible, "opened")
	hud.free()
	var ic: Node = _root().get_node("InputConfig")
	var saved: bool = ic.last_input_joypad
	ic.last_input_joypad = true
	var bar: String = ic.key_bar_text(load("res://src/ui/hud.gd").KEY_HINTS)
	assert_false(bar.contains("[]"), "no empty glyphs")
	assert_true(bar.contains("] journal"))
	ic.last_input_joypad = saved


## FAM-008b: the heir is named in the summary and marked in the list, and a
## descendant member can be named heir.
func test_heir_shown_and_designated() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	gs.found_clan()
	var kids: Array = []
	for i in 2:
		var kid := Npcs.spawn(gs.npcs, gs.data, seeded_rng(30 + i), {"age_years": 18 - i * 4, "region": gs.current_region, "gender": "male"})
		kid.parents = [gs.player.id] as Array[String]
		gs.player.children.append(kid.id)
		gs.clan.members[kid.id] = "core"
		kids.append(kid)
	var screen := ClanScreen.new()
	screen.open()
	var eldest: CharacterData = kids[0]
	var younger: CharacterData = kids[1]
	assert_true(screen._summary.text.contains("%s: %s" % [Clans.heir_title(gs.data), eldest.name]), screen._summary.text)
	assert_true((screen._list.get_node("m_" + eldest.id) as Button).text.contains("(%s)" % Clans.heir_title(gs.data, "male")))
	screen._select("m:" + younger.id)
	var name_heir := _button(screen, "Name as")
	assert_true(name_heir != null and not name_heir.disabled, "a descendant can be named heir")
	name_heir.pressed.emit()
	assert_eq(gs.clan.heir, younger.id)
	assert_true(screen._summary.text.contains(younger.name), screen._summary.text)
	screen._select("m:" + younger.id)
	assert_true(_button(screen, "Name as").disabled, "already the heir")
	screen.free()
	gs.end_session()


## FAM-006b: the Estate section lists buildings and starts construction.
func test_estate_section_builds() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	gs.found_clan()
	var screen := ClanScreen.new()
	screen.open()
	var building_id: String = ClanEstate.building_ids(gs.data)[0]
	var row := screen._list.get_node("b_" + building_id) as Button
	assert_true(row != null and row.text.contains("(not built)"), row.text if row != null else "no row")
	screen._select("b:" + building_id)
	assert_true(screen._info.text.contains("Costs "), screen._info.text)
	var build := _button(screen, "Build")
	assert_true(build != null and build.disabled, "the treasury is empty")
	gs.clan.treasury = 100000
	screen._rebuild()
	screen._select("b:" + building_id)
	build = _button(screen, "Build")
	assert_false(build.disabled, screen._status.text)
	build.pressed.emit()
	assert_eq(String(gs.clan.construction.get("building", "")), building_id)
	assert_true(screen._summary.text.contains("Builders: "), screen._summary.text)
	assert_true((screen._list.get_node("b_" + building_id) as Button).text.contains("[building]"))
	screen.free()
	gs.end_session()


func test_relation_grid_is_n_by_n_with_blank_diagonal() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	var n: int = gs.npc_clans.size()
	var g := NpcClans.relation_grid(gs.npc_clans, gs.data, null)
	assert_eq((g["ids"] as Array).size(), n)
	for r in n:
		assert_eq((g["cells"][r] as Array).size(), n)
		assert_true((g["cells"][r][r] as Dictionary).is_empty(), "diagonal blank")
	gs.found_clan()
	g = NpcClans.relation_grid(gs.npc_clans, gs.data, gs.clan)
	assert_eq((g["ids"] as Array).size(), n + 1, "player's clan joins the grid")
	assert_eq(g["ids"][0], NpcClans.PLAYER, "player's clan is the first row")
	assert_eq(g["labels"][0], "Lin")


func test_clan_screen_grid_replaces_pair_sentences() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	gs.npc_clans["mo_clan"].relations["yin_clan"] = -80
	var screen := ClanScreen.new()
	screen._rebuild()
	var n: int = gs.npc_clans.size()
	assert_eq(screen._cards.get_child_count(), n, "one card per clan, no grid")
	for l: Label in screen.find_children("*", "Label", true, false):
		assert_false(l.text.contains(" are Hostile."), l.text)
		assert_false(l.text.contains(" and the "), l.text)
	gs.found_clan()
	screen._rebuild()
	assert_eq(screen._clan_grid.get_child_count(), (n + 2) * (n + 2))
	screen.free()


func test_requirement_checklist_rows() -> void:
	var weak := new_character()
	weak.inventory = {"spirit_stone": 10}
	var rows := Clans.found_requirement_rows(weak, data())
	assert_eq(rows.size(), 3)
	for r in rows:
		assert_false(bool(r["ok"]), str(r))
	assert_true(String(rows[1]["text"]).contains("you have 10"), str(rows[1]))
	for r in Clans.found_requirement_rows(_founder(), data()):
		assert_true(bool(r["ok"]), str(r))


func test_found_view_checklist_cards_and_detail_pane() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(_founder())
	gs.npc_clans["mo_clan"].relations["yin_clan"] = -80
	var screen := ClanScreen.new()
	screen._rebuild()
	assert_eq(screen._check_box.get_child_count(), 3)
	assert_false(screen._found_button.disabled)
	var card := screen._cards.get_node("card_mo_clan") as Button
	assert_true(card != null)
	card.focus_entered.emit()
	assert_true(screen._card_detail.text.contains("Hostile to"), screen._card_detail.text)
	assert_true(screen._card_detail.text.contains("Yin"), screen._card_detail.text)
	screen.free()


func test_allied_clan_lines_name_the_wed_pair_and_gift() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(new_character())
	var ids: Dictionary = load("res://tests/sim/family_shot_setup.gd").setup(gs)
	var desc := Children.descendants(gs.player, gs.npcs)
	var lines := ClanScreen.ally_note_lines(gs.npc_clans, gs.npcs, gs.world_flags, desc)
	assert_eq(lines.size(), 1)
	var wed: CharacterData = gs.npcs[ids["wed"]]
	var in_law: CharacterData = gs.npcs[ids["in_law"]]
	assert_true(lines[0].contains("Bound by the marriage of %s and %s" % [wed.name, in_law.name]), lines[0])
	assert_true(lines[0].contains("Last New Year gift: 18 spirit stones (Year 3)"), lines[0])
	# no wed pair: no bond line
	var clan_id: String = (gs.npc_clans.keys() as Array)[0]
	assert_eq(NpcClans.marriage_bond_line(gs.npc_clans, gs.npcs, clan_id, [] as Array[String]), "")
	# the screen opens for a player with no clan and shows the note
	gs.clan = null
	var screen := ClanScreen.new()
	_root().add_child(screen)
	screen.open()
	var note := screen.find_child("AllyNote", true, false) as Label
	assert_true(note.visible and note.text.contains("You have founded no clan"), note.text)
	# WU-817: the pair line is a child right after its clan's card; non-allied clans have none
	var allied: String = ""
	for cid: String in gs.npc_clans:
		if (gs.npc_clans[cid] as ClanData).allies.has(NpcClans.PLAYER):
			allied = cid
	assert_true(allied != "")
	var cards := screen.find_child("Cards", true, false) as VBoxContainer
	var card := cards.get_node("card_" + allied)
	var nxt := cards.get_child(card.get_index() + 1)
	assert_eq(String(nxt.name), "note_" + allied)
	assert_true((nxt as Label).text.contains("Last New Year gift"))
	for cid: String in gs.npc_clans:
		if cid != allied:
			assert_true(cards.get_node_or_null("note_" + cid) == null)
	screen.queue_free()
	gs.end_session()


## [REVIEW] WU-815: the player wed to a clan member (the first alliance case) names the pair too.
func test_allied_clan_line_names_the_players_own_marriage() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(new_character())
	var clan_id: String = (gs.npc_clans.keys() as Array)[0]
	var clan: ClanData = gs.npc_clans[clan_id]
	var member: CharacterData = gs.npcs[clan.head]
	if not clan.allies.has(NpcClans.PLAYER):
		clan.allies.append(NpcClans.PLAYER)
	member.spouses.append(gs.player.id)
	var none: Array[String] = []
	assert_eq(NpcClans.marriage_bond_line(gs.npc_clans, gs.npcs, clan_id, none), "", "without the player no pair")
	var line := NpcClans.marriage_bond_line(gs.npc_clans, gs.npcs, clan_id, none, gs.player)
	assert_eq(line, "Bound by the marriage of %s and %s" % [gs.player.name, member.name])
	member.spouses.erase(gs.player.id)
