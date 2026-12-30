extends TestCase
## FAM-010: the family tree screen (FamilyScreen) and its character sheet button.


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _person(people: Dictionary, id: String, seed_value: int) -> CharacterData:
	var n := new_character(seed_value)
	n.id = id
	n.name = id
	people[id] = n
	return n


func test_generations_group_relatives() -> void:
	var people := {}
	var me := new_character()
	var father := _person(people, "father", 2)
	var wife := _person(people, "wife", 3)
	var son := _person(people, "son", 4)
	var grandson := _person(people, "grandson", 5)
	me.parents = [father.id, "unknown"] as Array[String]
	me.spouses = [wife.id] as Array[String]
	me.children = [son.id] as Array[String]
	son.children = [grandson.id] as Array[String]
	assert_eq(FamilyScreen.generations(me, people), [["Parents", ["father"]], ["Spouses", ["wife"]], ["Children", ["son"]], ["Grandchildren", ["grandson"]]])
	assert_eq(FamilyScreen.generations(new_character(), people), [], "no family, no groups")


func test_person_lines() -> void:
	var people := {}
	var me := new_character()
	var son := _person(people, "son", 4)
	son.age_days = 8 * Calendar.DAYS_PER_YEAR
	me.children = [son.id] as Array[String]
	var lines := FamilyScreen.person_lines(me, son, data(), people, {"son": 12}, null)
	assert_true(lines[0].ends_with("age 8"), lines[0])
	assert_false(lines.has("Favor: 12"), "favour is a heart row now (WU-847)")
	assert_true(lines.has("Training: none"), str(lines))
	son.alive = false
	son.cause_of_death = "fell in battle"
	assert_eq(FamilyScreen.person_lines(me, son, data(), people, {}, null), PackedStringArray(["Departed: fell in battle, at 8."]))


func test_screen_lists_family_and_names_an_heir() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male")
	gs.start_session(c)
	c.realm_index = gs.data.realm_index_of("foundation_establishment")
	c.inventory["spirit_stone"] = 2000
	var wife := Npcs.spawn(gs.npcs, gs.data, seeded_rng(40), {"gender": "female", "region": gs.current_region})
	wife.age_days = 30 * Calendar.DAYS_PER_YEAR
	Family.marry(c, wife, "wife")
	var son := Npcs.spawn(gs.npcs, gs.data, seeded_rng(5), {"age_years": 5, "region": gs.current_region})
	var daughter := Npcs.spawn(gs.npcs, gs.data, seeded_rng(6), {"age_years": 3, "region": gs.current_region})
	c.children.append_array([son.id, daughter.id])
	c.abode = "waterfall_cave"
	gs.found_clan()

	var sheet := CharacterSheet.new()
	sheet._rebuild()
	assert_true(sheet._family_button.visible)
	var opened: Array = []
	var cb := func(): opened.append(true)
	EventBus.family_requested.connect(cb)
	sheet._family_button.pressed.emit()
	EventBus.family_requested.disconnect(cb)
	assert_eq(opened.size(), 1, "the sheet button asks for the family screen")
	sheet.free()

	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	assert_true(screen._list.get_node_or_null(NodePath(wife.id)) != null, "spouse listed")
	assert_true(screen._list.get_node_or_null(NodePath(daughter.id)) != null, "child listed")
	assert_eq(screen._selected, wife.id, "first relative selected")
	assert_true(screen._actions.get_node_or_null("Training") == null, "no training for a spouse")
	screen._select(daughter.id)
	assert_true(screen._info.text.contains("Training: none"), screen._info.text)
	assert_true(screen._favor_slot.get_node_or_null("FavorRow") == null, "no favour field, no heart row (WU-847)")
	gs.npc_favor[daughter.id] = 25
	screen._select(daughter.id)
	var favor_row := screen._favor_slot.get_node_or_null("FavorRow")
	assert_true(favor_row != null and favor_row.get_node_or_null("Hearts") != null, "favour 25 shows the heart row")
	assert_true(favor_row.get_child(1).text == "Favor: 25", "the number stays as text")
	assert_true(screen._actions.get_node_or_null("Training") != null)
	var heir := screen._actions.get_node("NameHeir") as Button
	assert_false(heir.disabled, heir.tooltip_text)
	heir.pressed.emit()
	assert_eq(gs.clan.heir, daughter.id)
	assert_true(screen._info.text.contains(Clans.heir_title(gs.data, daughter.gender)), screen._info.text)
	assert_true((screen._actions.get_node("NameHeir") as Button).disabled, "already the heir")
	screen.close()
	assert_false(screen.visible)
	screen.free()
	gs.end_session()


func test_sheet_button_hidden_without_family() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(new_character())
	var sheet := CharacterSheet.new()
	sheet._rebuild()
	assert_false(sheet._family_button.visible)
	sheet.free()
	gs.end_session()


func test_relation_words() -> void:
	var people := {}
	var me := new_character()
	var wife := _person(people, "wife", 3)
	wife.gender = "female"
	var concubine := _person(people, "conc", 4)
	var companion := _person(people, "dao", 5)
	var son := _person(people, "son", 6)
	son.gender = "male"
	son.birth_rank = "wife"
	var daughter := _person(people, "dau", 7)
	daughter.gender = "female"
	daughter.birth_rank = "wife"
	var adopted := _person(people, "adop", 8)
	adopted.gender = "male"
	adopted.birth_rank = ""
	var mother := _person(people, "mum", 9)
	mother.gender = "female"
	var grandson := _person(people, "gs", 10)
	grandson.gender = "male"
	me.spouses = [wife.id, concubine.id, companion.id] as Array[String]
	me.spouse_ranks = {"wife": "wife", "conc": "concubine", "dao": "dao_companion"}
	me.children = [son.id, daughter.id, adopted.id] as Array[String]
	me.parents = [mother.id] as Array[String]
	assert_eq(FamilyScreen.relation_word(me, wife), "Wife")
	assert_eq(FamilyScreen.relation_word(me, concubine), "Concubine")
	assert_eq(FamilyScreen.relation_word(me, companion), "Dao companion")
	assert_eq(FamilyScreen.relation_word(me, son), "Son")
	assert_eq(FamilyScreen.relation_word(me, daughter), "Daughter")
	assert_eq(FamilyScreen.relation_word(me, adopted), "Adopted son")
	assert_eq(FamilyScreen.relation_word(me, mother), "Mother")
	assert_eq(FamilyScreen.relation_word(me, grandson), "Grandson")


func test_realm_short_and_row_tag() -> void:
	var c := new_character()
	var d := data()
	c.realm_index = d.realm_index_of("mortal")
	assert_eq(FamilyScreen.realm_short(c, d), "Mortal")
	c.realm_index = d.realm_index_of("qi_refining")
	c.stage = 2
	assert_eq(FamilyScreen.realm_short(c, d), "QR 3")
	c.realm_index = d.realm_index_of("foundation_establishment")
	assert_eq(FamilyScreen.realm_short(c, d), "Foundation")
	c.age_days = 28 * Calendar.DAYS_PER_YEAR
	assert_eq(FamilyScreen.row_tag(c, d), "Foundation  28")
	c.alive = false
	assert_eq(FamilyScreen.row_tag(c, d), "(died, age 28)")


func test_empty_family_and_big_family_layout() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male")
	gs.start_session(c)
	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	assert_true(screen.find_child("Empty", true, false) != null)
	assert_eq((screen.find_child("Empty", true, false) as Label).text, FamilyScreen.EMPTY_TEXT)
	for i in 2:
		var w := Npcs.spawn(gs.npcs, gs.data, seeded_rng(40 + i), {"gender": "female", "region": gs.current_region})
		Family.marry(c, w, "wife" if i == 0 else "concubine")
	for i in 6:
		var kid := Npcs.spawn(gs.npcs, gs.data, seeded_rng(60 + i), {"age_years": 3 + i, "region": gs.current_region})
		c.children.append(kid.id)
	screen.close()
	screen.open()
	assert_true(screen.find_child("Empty", true, false) == null)
	var row := screen.find_child(String(c.children[0]), true, false) as Button
	assert_true(row != null and row.icon != null and row.find_child("Tag", false, false) != null)
	var scroll := _list_scroll(screen)
	assert_true(scroll != null and scroll.custom_minimum_size.y <= 360.0, "the 8-person list scrolls instead of growing the window")
	screen.queue_free()


func _list_scroll(node: Node) -> ScrollContainer:
	for n in node.find_children("*", "ScrollContainer", true, false):
		return n
	return null


## WU-725: every family row has an icon, a pack face when the person has one; the detail box is a framed PortraitBox.
func test_family_rows_use_pack_faces_or_fallback() -> void:
	var gs: Node = _root().get_node("GameState")
	var me := new_character()
	gs.start_session(me)
	var c: CharacterData = gs.player
	var wife := Npcs.spawn(gs.npcs, gs.data, seeded_rng(40), {"gender": "female", "region": gs.current_region})
	wife.age_days = 25 * Calendar.DAYS_PER_YEAR
	Family.marry(c, wife, "wife")
	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	var row := screen._list.get_node(NodePath(wife.id)) as Button
	assert_true(row.icon != null, "row has an icon")
	var face := FamilyScreen.face_of(wife)
	if face != null:
		assert_true(PortraitBox.is_face(row.icon), "pack face on the row")
	assert_true(screen._portrait is PortraitBox)
	assert_true(screen._portrait.visible, "detail portrait shown")
	var tex := FamilyScreen.portrait_of(wife)
	assert_true(tex != null, "face or documented figure fallback")
	screen.close()
	screen.free()
	gs.end_session()


func test_child_rows_offer_training_and_teach() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(new_character())
	var Setup := preload("res://tests/sim/family_shot_setup.gd")
	var ids: Dictionary = Setup.setup(gs)
	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	screen._select(String(ids["son"]))  # age 7
	var train := screen._actions.get_node_or_null("Training") as Button
	assert_true(train != null, "Assign training for a 7-year-old")
	assert_eq(train.text, "Assign training")
	assert_eq(train.focus_mode, Control.FOCUS_ALL)
	var young_teach := screen._actions.get_node_or_null("Teach") as Button  # WU-822: shown disabled with the reason
	assert_true(young_teach != null and young_teach.disabled, "Teach disabled under 8")
	assert_true(young_teach.tooltip_text.contains("too young"), young_teach.tooltip_text)
	assert_true(screen._info.text.contains("Not yet cultivating"), screen._info.text)
	screen._select(String(ids["elder"]))  # age 9
	var teach := screen._actions.get_node_or_null("Teach") as Button
	assert_true(teach != null, "Teach from age 8")
	assert_eq(teach.focus_mode, Control.FOCUS_ALL)
	screen.free()
	gs.end_session()


func test_milestone_lines_name_the_right_child() -> void:
	var me := new_character()
	var a := new_character(4)
	a.id = "aming"
	a.name = "Aming"
	var b := new_character(5)
	b.id = "bohai"
	b.name = "Bohai"
	var flags := {}
	Children.note_milestone(flags, "Aming turns 6: old enough.", 400)
	Children.note_milestone(flags, "Bohai turns 9: old enough.", 500)
	Children.note_milestone(flags, "Aming turns 9: taught.", 600)
	Children.note_milestone(flags, "Aming turns 16 and comes of age.", 700)
	var lines := FamilyScreen.milestone_lines(a, flags)
	assert_eq(lines.size(), 2)
	assert_true(lines[0].contains("turns 9") and lines[1].contains("comes of age"), str(lines))
	assert_true(lines[0].contains("Year"), str(lines))
	assert_eq(FamilyScreen.milestone_lines(b, flags).size(), 1)
	b.age_days = 16 * Calendar.DAYS_PER_YEAR
	me.children = [b.id] as Array[String]
	assert_true(FamilyScreen.came_of_age(me, b, data()))
	assert_false(FamilyScreen.came_of_age(me, a, data()))


func test_milestone_lines_skip_a_longer_name() -> void:
	var a := new_character(4)
	a.name = "Shen Li"
	var flags := {}
	Children.note_milestone(flags, "Shen Lin turns 6: old enough.", 400)
	Children.note_milestone(flags, "Shen Li turns 6: old enough.", 410)
	var lines := FamilyScreen.milestone_lines(a, flags)
	assert_eq(lines.size(), 1, str(lines))
	assert_true(lines[0].contains("Shen Li turns"), str(lines))


func test_arrange_a_match_button_list_and_cancel() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(new_character())
	var ids: Dictionary = preload("res://tests/sim/family_shot_setup.gd").setup(gs)
	gs.player.add_item("spirit_stone", 500)
	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	screen._select(String(ids["son"]))  # 7: too young
	assert_true(screen._actions.get_node_or_null("Match") == null, "no match button for a child")
	screen._select(String(ids["grown"]))  # 18, unmarried
	var btn := screen._actions.get_node_or_null("Match") as Button
	assert_true(btn != null, "Arrange a match for an unmarried adult own child")
	assert_false(btn.disabled)
	assert_eq(btn.focus_mode, Control.FOCUS_ALL)
	screen._show_match(String(ids["grown"]))
	await _root().get_tree().process_frame
	await _root().get_tree().process_frame
	var choose := screen._sect_actions.find_child("Choose", true, false) as Button
	assert_true(choose != null, "a Choose button per candidate")
	assert_true(choose.is_inside_tree() and screen.get_viewport().gui_get_focus_owner() == choose, "focus on the first Choose")
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	screen._unhandled_input(cancel)
	assert_true(screen.visible, "cancel closes the list, not the screen")
	assert_false(screen._match_open)
	await _root().get_tree().process_frame
	await _root().get_tree().process_frame
	assert_eq(screen.get_viewport().gui_get_focus_owner(), screen._actions.get_node("Match"), "focus back on the child's button")
	screen.free()
	gs.end_session()


func test_choosing_a_match_marries_the_child() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(new_character())
	var ids: Dictionary = preload("res://tests/sim/family_shot_setup.gd").setup(gs)
	gs.player.add_item("spirit_stone", 500)
	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	screen._select(String(ids["grown"]))
	screen._show_match(String(ids["grown"]))
	var choose := screen._sect_actions.find_child("Choose", true, false) as Button
	choose.pressed.emit()
	var grown: CharacterData = gs.npcs[ids["grown"]]
	assert_eq(grown.spouses.size(), 1)
	var lines := FamilyScreen.marriage_lines(grown, gs.npcs)
	assert_true(lines[0].begins_with("Married to "), str(lines))
	assert_true(screen._list.get_node_or_null("Notes_%s" % ids["grown"]) != null)
	assert_true(screen._actions.get_node_or_null("Match") == null, "no second match")
	screen.free()
	gs.end_session()


func test_match_button_disabled_without_candidates() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(new_character())
	var ids: Dictionary = preload("res://tests/sim/family_shot_setup.gd").setup(gs)
	var related: Array = [ids["spouse"], ids["parent"], ids["son"], ids["elder"], ids["daughter"], ids["grown"]]
	for id in gs.npcs.keys():  # nobody left who could be matched
		if not related.has(id):
			gs.npcs.erase(id)
	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	screen._select(String(ids["grown"]))
	var btn := screen._actions.get_node_or_null("Match") as Button
	assert_true(btn != null and btn.disabled, "disabled with no candidate")
	assert_true(btn.tooltip_text != "")
	assert_true(screen._sect_actions.get_node_or_null("MatchReason") != null)
	screen.free()
	gs.end_session()


## [REVIEW] SIM-347 x WU-812: the screen's candidate list skips someone the player is courting.
func test_match_list_skips_courted_candidates() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(new_character())
	var ids: Dictionary = preload("res://tests/sim/family_shot_setup.gd").setup(gs)
	gs.player.add_item("spirit_stone", 500)
	var grown: CharacterData = gs.npcs[ids["grown"]]
	var all := Family.child_match_candidates(gs.player, grown, gs.npcs, gs.data)
	assert_true(all.size() >= 1, "setup offers a candidate")
	gs.npc_favor[all[0]] = 50  # the player courts the top candidate
	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	screen._select(String(ids["grown"]))
	screen._show_match(String(ids["grown"]))
	assert_true(screen._sect_actions.get_node_or_null("Cand_" + String(all[0])) == null, "courted candidate not listed")
	screen.free()
	gs.end_session()


func test_grandchild_row_and_clan_in_married_line() -> void:  # WU-814
	var gs: Node = _root().get_node("GameState")
	gs.start_session(new_character())
	var ids: Dictionary = preload("res://tests/sim/family_shot_setup.gd").setup(gs)
	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	var row := screen._list.find_child(String(ids["grandchild"]), true, false) as Button
	assert_true(row != null, "grandchild row exists")
	assert_true(row.get_parent() is MarginContainer, "indented under the parent")
	var lines := FamilyScreen.marriage_lines(gs.npcs[ids["wed"]], gs.npcs, gs.npc_clans, gs.data)
	var clan_name: String = (gs.npc_clans[(gs.npc_clans.keys() as Array)[0]] as ClanData).name
	assert_true(lines[0].begins_with("Married to ") and lines[0].contains(clan_name), str(lines))
	var notes := screen._list.find_child("Notes_%s" % ids["wed"], true, false) as Label
	assert_true(notes != null and notes.text.contains(clan_name))
	screen.free()
	gs.end_session()


## WU-820: three generations: grandchild buttons are focusable, a code-selected grandchild scrolls into view, the sect grandson can be recalled.
func test_grandchild_rows_focusable_and_scrolled_into_view() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(new_character())
	var ids: Dictionary = preload("res://tests/sim/family_shot_setup.gd").setup(gs)
	var screen := FamilyScreen.new()
	_root().add_child(screen)
	screen.open()
	for role: String in ["grandchild", "grand_kid", "grand_sect"]:
		var row := screen._list.find_child(String(ids[role]), true, false) as Button
		assert_true(row != null, "%s has a row" % role)
		assert_eq(row.focus_mode, Control.FOCUS_ALL, "%s row focusable" % role)
	screen._select(String(ids["grand_sect"]))
	await _root().get_tree().process_frame
	await _root().get_tree().process_frame
	assert_true(screen._actions.get_node_or_null("Teach") != null or screen._actions.find_child("Teach", true, false) != null, "Teach for a grandchild of age")
	assert_true(screen._sect_actions.get_child_count() > 0, "a sect action (Recall) shows")
	assert_true(screen._scroll != null and screen._scroll.follow_focus, "list follows focus")
	screen.free()
	gs.end_session()
