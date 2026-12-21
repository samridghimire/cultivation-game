extends TestCase
## G-009b: sect reputation on the character sheet and tier prices at faction merchants.

const FACTION := "myriad_treasure_pavilion"


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func test_faction_shop_shows_reputation_price() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Trader", gs.data, seeded_rng()))
	var screen := ShopScreen.new()
	_root().add_child(screen)
	screen.open("Pavilion", 0, [], FACTION)
	assert_false(screen._title_notes.text.contains(" price)"), "neutral standing has no note: %s" % screen._title_notes.text)
	var item_id: String = screen.item_ids()[-1]  # priciest, so the discount survives rounding
	var list_price := ShopScreen.unit_price(gs.player, gs.data, item_id, false, FACTION)
	assert_eq(list_price, int(gs.data.items[item_id]["price"]))
	Reputation.change(gs.player, gs.data, FACTION, 350)
	screen.open("Pavilion", 0, [], FACTION)
	assert_true(screen._title_notes.text.ends_with("(Honored price)"), screen._title_notes.text)
	assert_true(ShopScreen.unit_price(gs.player, gs.data, item_id, false, FACTION) < list_price, "honored customers pay less")
	screen.open("Pavilion", 0, [], "")
	assert_false(screen._title_notes.text.contains(" price)"), "unaffiliated merchants ignore reputation")
	screen.free()
	gs.end_session()


func test_character_sheet_lists_sect_reputation() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Known", gs.data, seeded_rng()))
	Reputation.change(gs.player, gs.data, FACTION, 350)
	var sheet := CharacterSheet.new()
	sheet._rebuild()
	var text := String(sheet._text.text)
	assert_true(text.contains("Sect Reputation"), text)
	for line in CharacterSheet.reputation_rows(gs.player, gs.data):
		assert_true(text.contains(line), line)
	sheet.free()
	gs.end_session()


func test_character_sheet_shows_rival() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Foe", gs.data, seeded_rng()))
	var sheet := CharacterSheet.new()
	var rival: CharacterData = gs.npcs[gs.player.rival]
	assert_eq(CharacterSheet.rival_line(gs.player, gs.data, gs.npcs, {}, {}), "", "unmet rival is not named")
	gs.world_flags[Rivals.FIRST_MEETING_FLAG] = true
	sheet._rebuild()
	assert_true(String(sheet._text.text).contains("Rival[/color]"))
	assert_eq(CharacterSheet.rival_line(CharacterData.new(), gs.data, gs.npcs, {}, {Rivals.FIRST_MEETING_FLAG: true}), "", "no rival, no line")
	rival.realm_index = gs.player.realm_index + 1
	gs.player.grudges[rival.id] = 3
	sheet._rebuild()
	var text := String(sheet._text.text)
	assert_true(text.contains(rival.name), text)
	assert_true(text.contains("ahead of you"), text)
	assert_true(text.contains("a slight"), text)
	assert_false(text.contains("grudge 3"), text)
	rival.realm_index = gs.player.realm_index
	assert_true(CharacterSheet.rival_line(gs.player, gs.data, gs.npcs, {}, {Rivals.FIRST_MEETING_FLAG: true}).contains("level with you"))
	gs.player.grudges[rival.id] = 50
	var bitter := CharacterSheet.rival_line(gs.player, gs.data, gs.npcs, {}, {Rivals.FIRST_MEETING_FLAG: true})
	assert_true(bitter.contains("; they hold a grudge"), bitter)
	gs.player.grudges[rival.id] = 0
	var friendly := CharacterSheet.rival_line(gs.player, gs.data, gs.npcs, {rival.id: 50}, {Rivals.FIRST_MEETING_FLAG: true})
	assert_true(friendly.contains("; a friendly rivalry"), friendly)
	assert_false(friendly.contains("bouts"), "no bouts, no record")
	var scored := CharacterSheet.rival_line(gs.player, gs.data, gs.npcs, {}, {Rivals.FIRST_MEETING_FLAG: true, Rivals.BOUTS_WON_FLAG: 1})
	assert_true(scored.ends_with("(bouts 1 won, 0 lost)"), scored)
	rival.alive = false
	assert_eq(CharacterSheet.rival_line(gs.player, gs.data, gs.npcs, {}, {Rivals.FIRST_MEETING_FLAG: true}), "%s has died." % rival.name)
	sheet.free()
	gs.end_session()


## WU-105: the highest-favor living non-family NPCs, in order.
func test_people_lines_rank_by_favor_and_skip_family_and_dead() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Foe", gs.data, seeded_rng()))
	var ids: Array = gs.npcs.keys().slice(0, 4)
	var favor := {ids[0]: 5, ids[1]: 50, ids[2]: 90, ids[3]: 0}
	gs.player.spouses.append(ids[2])
	var lines := CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, favor)
	assert_eq(lines.size(), 2, "family and strangers left out")
	assert_true(lines[0].begins_with(gs.npcs[ids[1]].name), lines[0])
	assert_true(lines[1].begins_with(gs.npcs[ids[0]].name), lines[1])
	assert_true(lines[1].ends_with("acquainted"), lines[1])
	gs.npcs[ids[1]].alive = false
	assert_eq(CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, favor).size(), 1, "dead left out")
	assert_eq(CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, favor, 0).size(), 0)
	gs.end_session()


## WU-178: debts and grudges list someone at favor 0; the rival is left to the Rival line.
func test_people_lines_debts_and_grudges() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Foe", gs.data, seeded_rng()))
	var ids: Array = []
	for id: String in gs.npcs.keys():
		if id != gs.player.rival and not gs.player.parents.has(id) and not gs.player.children.has(id) and not gs.player.spouses.has(id):
			ids.append(id)
		if ids.size() == 4:
			break
	gs.player.gratitude[ids[0]] = 500
	gs.player.grudges[ids[1]] = 20
	gs.player.gratitude[ids[3]] = 0
	var lines := CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, {})
	assert_eq(lines.size(), 2, str(lines))
	assert_true(lines[0].contains("(owes you)"), lines[0])
	assert_true(lines[1].contains("(holds a grudge)"), lines[1])
	if gs.player.rival != "":
		gs.player.grudges[gs.player.rival] = 5
		assert_eq(CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, {}).size(), 2, "rival skipped")
	gs.end_session()


## WU-106: "(likes N known)" on the People list.
func test_people_lines_known_likes() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Foe", gs.data, seeded_rng()))
	var id: String = gs.npcs.keys()[0]
	var items: Array = gs.data.items.keys()
	items.sort()
	var favor := {id: 50}
	var flags := {"taste_%s_%s" % [id, items[0]]: 1, "taste_%s_%s" % [id, items[1]]: 1}
	assert_true(CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, favor, 6, flags)[0].ends_with("(likes 2 known)"))
	flags = {"taste_%s_%s" % [id, items[0]]: -1}
	assert_false(CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, favor, 6, flags)[0].contains("likes"))
	gs.end_session()


## WU-115: who is waiting on you shows on the People list until the request runs out.
func test_people_lines_open_request() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Foe", gs.data, seeded_rng()))
	var id: String = gs.npcs.keys()[0]
	var item: String = gs.data.items.keys()[0]
	var item_name: String = gs.data.items[item].get("name", item)
	gs.player.letter_requests.append({"npc_id": id, "item": item, "count": 1, "until": 40, "favor": 5, "effects": {}})
	var favor := {id: 50}
	var line: String = CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, favor, 6, {}, 30)[0]
	assert_true(line.ends_with("(asked for %s, 10 days left)" % item_name), line)
	assert_false(CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, favor, 6, {}, 41)[0].contains("asked for"), "expired")
	assert_false(CharacterSheet.people_lines(gs.player, gs.data, gs.npcs, favor)[0].contains("asked for"), "no date given")
	gs.end_session()


func test_sheet_rival_line_names_other_region() -> void:
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Foe", gs.data, seeded_rng()))
	var rival: CharacterData = gs.npcs[gs.player.rival]
	rival.home_region = "misty_forest"
	var flags := {Rivals.FIRST_MEETING_FLAG: true}
	var there := CharacterSheet.rival_line(gs.player, gs.data, gs.npcs, {}, flags, "qingshi_village")
	assert_true(there.contains(", in %s" % Exploration.region_name(gs.data, "misty_forest")), there)
	assert_false(CharacterSheet.rival_line(gs.player, gs.data, gs.npcs, {}, flags, "misty_forest").contains(", in "), "same region")
	assert_true(CharacterSheet.rival_line(gs.player, gs.data, gs.npcs, {}, flags).contains(", in "), "default param: region shown")
	gs.end_session()
