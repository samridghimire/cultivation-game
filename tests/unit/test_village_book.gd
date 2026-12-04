extends TestCase
## WU-414: the village book lists every fish, caught ones in colour, missing ones as silhouettes with hints.


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _frames(n: int = 2) -> void:
	for i in n:
		await _tree().process_frame


func test_order_matches_catchable() -> void:
	var order := VillageBook.fish_order(data())
	var all := Fishing.catchable(data())
	assert_eq(order.size(), all.size(), "one entry per catchable fish")
	for id in all:
		assert_true(order.has(id), "%s listed" % id)
	assert_eq(order[0], "silver_carp" if data().items["silver_carp"]["price"] <= data().items["marsh_eel"]["price"] else "marsh_eel", "start region first, cheapest first")


func test_hint_for_caught_uncaught_and_unvisited() -> void:
	var c := new_character()
	Fishing.record_catch(c, "silver_carp", 1)
	assert_true(VillageBook.hint_for("silver_carp", data(), c).contains("Bites at"), "caught shows where")
	assert_true(VillageBook.hint_for("marsh_eel", data(), c).begins_with("Try "), "start region fish gets a place")
	assert_eq(VillageBook.hint_for("mist_koi", data(), c), "Somewhere you have not been.")
	c.visited_regions.append("misty_forest")
	assert_true(VillageBook.hint_for("mist_koi", data(), c).contains("Misty Pond Jetty"), "visited region names the jetty")


func test_book_opens_focused_and_closes() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	var c := new_character()
	Fishing.record_catch(c, "silver_carp", 2)
	gs.start_session(c)
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	var journal: Control = hud.get("_screens")["toggle_journal"]
	journal.open()
	journal.set_page("journal")
	await _frames()
	var button := journal.find_child("VillageBookButton", true, false) as Button
	assert_true(button != null, "journal has the Village book button")
	if button != null:
		button.pressed.emit()
	await _frames()
	var book: VillageBook = hud.get("_village_book")
	assert_true(book.visible, "book opens")
	assert_false(journal.visible, "journal closes")
	var grid := book.get("_grid") as GridContainer
	assert_eq(grid.get_child_count(), Fishing.catchable(data()).size(), "one slot per fish")
	var carp := grid.get_node("silver_carp") as Button
	var eel := grid.get_node("marsh_eel") as Button
	assert_true(carp.get_meta("found"), "carp found")
	assert_false(eel.get_meta("found"), "eel missing")
	assert_eq(eel.text, "???")
	assert_true(carp.text.contains("caught 2"))
	assert_true(grid.get_child(0).has_focus(), "first slot focused")
	var closed := [false]
	book.closed.connect(func() -> void: closed[0] = true)
	book.close()
	assert_true(closed[0], "closed emitted")
	hud.queue_free()
	await _frames()


func test_herbs_page_lists_every_findable_herb() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	var c := new_character()
	var herbs := HerbLore.findable(data())
	HerbLore.record_find(c, herbs[0], 3)
	gs.start_session(c)
	gs.pending_event = ""
	var book := VillageBook.new()
	root.add_child(book)
	book.open()
	book.set_page("herbs")
	await _frames()
	var grid := book.get("_grid") as GridContainer
	assert_eq(grid.get_child_count(), herbs.size(), "one slot per findable herb")
	var first := grid.get_node(herbs[0]) as Button
	var second := grid.get_node(herbs[1]) as Button
	assert_true(first.text.contains("found 3"), "found herb shows its count")
	assert_eq(second.text, "???", "unfound herb is ???")
	assert_true(VillageBook.herb_order(data()).size() == herbs.size())
	assert_true(grid.get_child(0).has_focus(), "a slot is focused after switching pages")
	book.set_page("fish")
	await _frames()
	assert_eq(grid.get_child_count(), Fishing.catchable(data()).size(), "fish page again")
	assert_true(grid.get_child(0).has_focus(), "focus kept after switching back")
	book.queue_free()
	await _frames()


func test_item_icon_fish_tints_are_stable_and_distinct() -> void:
	var a := ItemIcon.tint_for("silver_carp", data().items["silver_carp"])
	var b := ItemIcon.tint_for("marsh_eel", data().items["marsh_eel"])
	assert_true(a != b, "different fish, different tints")
	assert_eq(a, ItemIcon.tint_for("silver_carp", data().items["silver_carp"]), "same id, same tint")
	assert_eq(ItemIcon.kind_of(data().items["silver_carp"]), "fish")


func test_sheet_button_opens_book() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	var c := new_character()
	c.fishing_xp = 5
	gs.start_session(c)
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await _frames()
	var sheet: Control = hud.get("_screens")["toggle_character_sheet"]
	sheet.open()
	await _frames(3)
	var button := sheet.find_child("VillageBookButton", true, false) as Button
	assert_true(button != null, "sheet has the Open village book button")
	if button != null:
		button.pressed.emit()
	await _frames()
	var book: VillageBook = hud.get("_village_book")
	assert_true(book.visible, "book opens")
	assert_false(sheet.visible, "sheet hides")
	book.close()
	await _frames()
	assert_true(sheet.visible, "closing returns to the sheet")
	hud.queue_free()
	await _frames()


func test_people_page_cards_and_unknown_tastes() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var book := VillageBook.new()
	root.add_child(book)
	book.open()
	book.set_page("people")
	await _frames()
	assert_eq(VillageBook.PAGES.size(), 5, "five pages")
	var grid := book.get("_grid") as GridContainer
	assert_eq(grid.get_child_count(), 0, "nobody known yet")
	assert_eq(book.get("_detail").text, "You have not got to know anyone here yet.")
	var people := Npcs.in_region(gs.npcs, gs.data, gs.current_region)
	assert_true(people.size() >= 2, "region has villagers")
	gs.npc_favor[people[0].id] = 40
	gs.npc_favor[people[1].id] = 20
	book.set_page("people")
	await _frames()
	assert_eq(grid.get_child_count(), 2, "cards for two known villagers")
	assert_true(grid.get_child(0).has_focus(), "first card focused")
	var entry: Dictionary = gs.people_entries()[0]
	var row := VillageBook.taste_row(gs.data, [], 2)
	assert_eq(row.get_child_count(), 2, "unknown tastes are two ?")
	assert_eq((row.get_child(0) as Label).text, "?")
	assert_true(VillageBook.people_detail(entry, gs.data).contains("give a gift to learn"), "unknown likes worded")
	book.queue_free()
	await _frames()


func test_hunts_page_shows_hunted_and_hides_unhunted() -> void:
	var c := new_character()
	var all := Wildlife.huntable(data())
	assert_true(all.size() >= 2)
	Wildlife.record_hunt(c, all[0])
	Wildlife.record_hunt(c, all[0])
	var name0 := String(data().enemies[all[0]]["name"])
	assert_true(VillageBook.hunt_text(data(), c, all[0]).contains(name0))
	assert_true(VillageBook.hunt_text(data(), c, all[0]).contains("hunted 2"))
	var hidden := VillageBook.hunt_text(data(), c, all[1])
	assert_true(hidden.begins_with("???"), hidden)
	assert_false(hidden.contains(String(data().enemies[all[1]]["name"])))
	assert_true(hidden.contains("roams"))
	assert_true(VillageBook.hunt_detail(data(), c, all[0]).contains("spoils unknown"), "old save: no spoils recorded")
	Wildlife.record_spoils(c, all[0], {"spirit_herb": 2})
	assert_true(VillageBook.hunt_detail(data(), c, all[0]).contains("Spoils:"))


func test_trophy_rows_list_great_beasts_in_region_order() -> void:
	var c := CharacterFactory.create("T", data(), seeded_rng(), "male")
	var rows := VillageBook.trophy_rows(c, data())
	assert_eq(rows.size(), 11, "four great beasts, three middle steps and four return slots")
	assert_eq(String(rows[0]["enemy"]), "old_tusker_boar", "regions.json order")
	assert_false(bool(rows[0]["won"]))
	assert_true(String(rows[0]["text"]).begins_with("???"), "unwon is a mystery")
	assert_true(String(rows[0]["text"]).contains("Misty Forest"), "says where")
	Wildlife.record_great(c, data(), "old_tusker_boar", "misty_forest", 9)
	rows = VillageBook.trophy_rows(c, data())
	assert_true(bool(rows[0]["won"]))
	assert_true(String(rows[0]["text"]).contains("Great Old Tusker"))
	assert_true(String(rows[0]["detail"]).contains("slain day 10"))
	assert_true(String(rows[0]["detail"]).contains("tusk"), "the trophy's description")
	assert_false(bool(rows[1]["won"]), "others stay unwon")


func test_great_rumors_exist_and_show_on_unwon_rows() -> void:
	for rid: String in data().regions:
		var g: Dictionary = data().regions[rid].get("roamers", {}).get("great", {})
		if g.is_empty():
			continue
		var r := String(g.get("rumor", ""))
		assert_true(r != "" and r.length() <= 140, "%s has a rumor <= 140 chars" % rid)
		assert_false(r.to_lower().contains(String(data().enemies[g["enemy"]]["name"]).to_lower()), "%s rumor does not name the beast" % rid)
	var c := CharacterFactory.create("T", data(), seeded_rng(), "male")
	var rows := VillageBook.trophy_rows(c, data())
	assert_true(String(rows[0]["detail"]).contains(Wildlife.rumor_of(data(), "misty_forest")), "unwon row shows the rumor")
	Wildlife.record_great(c, data(), "old_tusker_boar", "misty_forest", 9)
	rows = VillageBook.trophy_rows(c, data())
	assert_false(String(rows[0]["detail"]).contains("Hunters say"), "won row drops the rumor")


func test_return_slot_sits_beside_the_first_and_opens_after_it() -> void:
	var c := CharacterFactory.create("T", data(), seeded_rng(), "male")
	var rows := VillageBook.trophy_rows(c, data())
	assert_eq(String(rows[1]["enemy"]), "tuskers_sow_boar", "second slot beside the first")
	assert_eq(String(rows[2]["enemy"]), "scarred_old_tusker", "the trail's last step follows")
	assert_false(bool(rows[1]["won"]))
	assert_true(String(rows[1]["text"]).begins_with("???"))
	assert_false(String(rows[1]["detail"]).contains("Hunters say"), "no spoiler before the first win")
	Wildlife.record_great(c, data(), "old_tusker_boar", "misty_forest", 9)
	rows = VillageBook.trophy_rows(c, data())
	assert_eq(rows.size(), 11, "slot count is stable")
	assert_false(bool(rows[1]["won"]))
	assert_true(String(rows[1]["text"]).contains("Wed") or String(rows[1]["text"]).contains("(Misty Forest,"), String(rows[1]["text"]))
	assert_true(String(rows[1]["detail"]).contains(Wildlife.rumor_of(data(), "misty_forest", c)), "the return's rumour")
	Wildlife.record_great(c, data(), "tuskers_sow_boar", "misty_forest", 20)
	rows = VillageBook.trophy_rows(c, data())
	assert_true(bool(rows[1]["won"]))
	assert_true(String(rows[1]["text"]).contains("Sow"), String(rows[1]["text"]))
	Wildlife.record_great(c, data(), "scarred_old_tusker", "misty_forest", 30)
	rows = VillageBook.trophy_rows(c, data())
	assert_true(bool(rows[2]["won"]))
	assert_true(String(rows[2]["text"]).contains("Scarred Old Tusker"), String(rows[2]["text"]))


func test_festival_card_lines_from_a_fixed_history_row() -> void:
	var h := {"event_id": "lantern_festival", "festival": "Lantern Festival", "month": 1, "region": "qingshi_village",
		"contest": "Lantern Riddles", "last_place": 1, "last_year": 3, "champion": "You", "streak": 2,
		"keepsake": "", "keepsake_owned": false}
	var lines := VillageBook.festival_card_lines(h, "Qingshi Village")
	assert_eq(lines[0], "Lantern Festival")
	assert_true(lines[1].contains("Qingshi Village"))
	assert_true(lines.has("Last: 1st, year 3"), str(lines))
	assert_true(lines.has("Champion: You"))
	assert_true(lines.has("2 years running"))
	h["last_place"] = 0
	h["champion"] = ""
	h["streak"] = 0
	var fresh := VillageBook.festival_card_lines(h, "Qingshi Village")
	assert_true(fresh.has("Not entered yet"))
	assert_true(fresh.has("Champion: not yet crowned"))


func test_festivals_page_builds_a_card_per_contest_and_focuses_first() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var book := VillageBook.new()
	root.add_child(book)
	book.open()
	book.set_page("festivals")
	await _frames()
	var rows := FestivalContest.history(gs.data, gs.world_flags, gs.player, 1)
	assert_true(rows.size() >= 1, "data has contest festivals")
	var grid := book.get("_grid") as GridContainer
	assert_eq(grid.get_child_count(), rows.size())
	assert_true(grid.get_child(0).has_focus(), "first card focused")
	book.free()
	gs.end_session()


func test_lesson_lines_taught_and_unknown() -> void:
	var gs: Node = _tree().root.get_node("GameState")
	gs.start_session(new_character())
	var rows: Array[Dictionary] = gs.lessons_for("hunter_ma")
	assert_true(rows.size() >= 1, "Hunter Ma has lessons")
	var lines: PackedStringArray = VillageBook.lesson_lines("hunter_ma", rows, gs.data)
	assert_true(String(lines[0]).begins_with("At ") and String(lines[0]).ends_with(": ???"), lines[0])
	gs.player.lessons_taught["hunter_ma:0"] = 1
	lines = VillageBook.lesson_lines("hunter_ma", gs.lessons_for("hunter_ma"), gs.data)
	assert_true(String(lines[0]).begins_with("Taught you: "), lines[0])
	assert_true(String(lines[0]).contains("practice"), "first lesson is practice days")
	if lines.size() > 1:
		assert_true(String(lines[1]).begins_with("At "), "second lesson still unknown")


func test_lesson_lines_reached_untaught() -> void:
	var gs: Node = _tree().root.get_node("GameState")
	gs.start_session(new_character())
	var rows: Array[Dictionary] = gs.lessons_for("hunter_ma")
	var lines: PackedStringArray = VillageBook.lesson_lines("hunter_ma", rows, gs.data, 99, "Hunter Ma")
	assert_eq(lines[0], VillageBook.LESSON_WAITING)
	lines = VillageBook.lesson_lines("hunter_ma", rows, gs.data, -1, "Hunter Ma")
	assert_true(String(lines[0]).ends_with(": ???"), "unreached keeps ???")
	gs.end_session()


## WU-592: every label on a people card fits the card's text column.
func test_people_card_labels_fit() -> void:
	var gs: Node = _tree().root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var people := Npcs.in_region(gs.npcs, gs.data, gs.current_region)
	var favors := [10, 40, 80]
	for i in mini(people.size(), 3):
		gs.npc_favor[people[i].id] = favors[i]
	var book := VillageBook.new()
	_tree().root.add_child(book)
	book.open()
	book.set_page("people")
	await _frames()
	var grid := book.get("_grid") as GridContainer
	assert_true(grid.get_child_count() >= 2, "cards built")
	for card in grid.get_children():
		for l in card.find_children("*", "Label", true, false):
			var lab := l as Label
			if lab.get_parent() is HBoxContainer:
				continue  # the "?" taste markers
			var font := lab.get_theme_font("font")
			var fs := lab.get_theme_font_size("font_size")
			var lines := lab.text.split("\n")
			assert_eq(lab.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART, "wraps: " + lab.text)
			assert_true(lab.custom_minimum_size.x <= VillageBook.CARD_TEXT_WIDTH + 0.1)
			for ln in lines:
				var w := font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				assert_true(w <= VillageBook.CARD_TEXT_WIDTH * 2.0, "line fits within two wrapped rows: " + ln)
	book.queue_free()
	await _frames()
	gs.end_session()


## WU-634: friends who cultivate show their realm under the name (mortals nothing); fresh own news adds the star.
func test_people_card_realm_line_and_news_star() -> void:
	var root := _tree().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var people := Npcs.in_region(gs.npcs, gs.data, gs.current_region)
	var a: CharacterData = people[0]
	var b: CharacterData = people[1]
	a.realm_index = 1
	a.stage = 1
	b.realm_index = 0
	assert_eq(Folk.people_realm_line(b, gs.data), "", "mortals hidden")
	assert_eq(Folk.people_realm_line(a, gs.data), Cultivation.realm_label(a, gs.data))
	gs.npc_favor[a.id] = 40
	gs.npc_favor[b.id] = 30
	gs.player.friend_news[a.id] = {"kind": "qi_start", "realm": "Qi Refining", "day": GameClock.total_days, "told": false}
	var rows: Array = gs.people_entries()
	var ea: Dictionary = rows.filter(func(r: Dictionary) -> bool: return r["id"] == a.id)[0]
	var eb: Dictionary = rows.filter(func(r: Dictionary) -> bool: return r["id"] == b.id)[0]
	assert_true(bool(ea["has_news"]) and not bool(eb["has_news"]))
	assert_eq(String(eb["realm_line"]), "")
	assert_true(VillageBook.people_detail(ea, gs.data).contains("Has news: congratulate them"))
	var book := VillageBook.new()
	root.add_child(book)
	book.open()
	book.set_page("people")
	await _frames()
	var card := (book.get("_grid") as GridContainer).get_node(String(a.id))
	assert_true(card.find_child("NewsStar", true, false) != null, "star on the news card")
	assert_true(card.find_child("RealmLine", true, false) != null, "realm line on the cultivating friend")
	var card_b := (book.get("_grid") as GridContainer).get_node(String(b.id))
	assert_true(card_b.find_child("RealmLine", true, false) == null and card_b.find_child("NewsStar", true, false) == null)
	book.queue_free()
	await _frames()
