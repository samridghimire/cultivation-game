extends TestCase
## FAM-001b: the character sheet shows family links and a one-time gender picker.


func _game_state() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func test_sheet_shows_family_and_gender_picker() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(77), "male")
	gs.start_session(c)
	var wife := Npcs.spawn(gs.npcs, gs.data, seeded_rng(78), {"gender": "female"})
	Family.marry(c, wife, "wife")
	c.gender = ""
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	var text := sheet._text.get_parsed_text()
	assert_true(text.contains("Family"), text)
	assert_true(text.contains(wife.name), text)
	assert_true(text.contains("of the Han family"), text)
	assert_true(sheet._gender_row.visible, "unknown gender shows the picker")
	sheet._choose_gender("male")
	assert_eq(c.gender, "male")
	assert_false(sheet._gender_row.visible)
	assert_true(sheet._text.get_parsed_text().contains("Wife: %s" % wife.name))
	sheet.free()


func test_sheet_shows_spouse_pregnancy_and_meditation_offers_try_for_child() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(77), "male")
	gs.start_session(c)
	var wife := Npcs.spawn(gs.npcs, gs.data, seeded_rng(78), {"gender": "female", "region": gs.current_region})
	wife.age_days = 20 * Calendar.DAYS_PER_YEAR
	Family.marry(c, wife, "wife")
	var spot: Node = load("res://src/world/interactables/meditation_spot.gd").new()
	var tries: Array = spot.get_options().filter(func(o: Dictionary) -> bool: return String(o["label"]).begins_with("Try for a child"))
	assert_eq(tries.size(), 1)
	assert_false(tries[0]["disabled"], tries[0]["label"])
	wife.pregnancy = {"partner": c.id, "days_left": 60}
	tries = spot.get_options().filter(func(o: Dictionary) -> bool: return String(o["label"]).begins_with("Try for a child"))
	assert_true(tries[0]["disabled"], "already with child")
	assert_true(String(tries[0]["reason"]).contains("already with child"), tries[0]["reason"])
	spot.free()
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	var text := sheet._text.get_parsed_text()
	assert_true(text.contains("%s is with your child (2 months to the birth)" % wife.name), text)
	sheet.free()
	gs.end_session()


func test_milestones_section_and_signal() -> void:
	var gs := _game_state()
	var bus := (Engine.get_main_loop() as SceneTree).root.get_node("EventBus")
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(79), "male")
	gs.start_session(c)
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	var text := sheet._text.get_parsed_text()
	assert_true(text.contains("Milestones (%d of %d)" % [c.milestones.size(), gs.data.milestones.size()]), text)
	# Award one directly and see it listed with its description.
	var def: Dictionary = gs.data.milestones[0]
	var id := String(def["id"])
	c.milestones.erase(id)
	var fired: Array = []
	var cb := func(mid: String, _n: String) -> void: fired.append(mid)
	bus.milestone_reached.connect(cb)
	bus.milestone_reached.emit(id, String(def["name"]))
	bus.milestone_reached.disconnect(cb)
	assert_eq(fired, [id])
	c.milestones.append(id)
	sheet.open()
	text = sheet._text.get_parsed_text()
	assert_true(text.contains("%s: %s" % [def["name"], def.get("description", "")]), text)
	sheet.free()
	gs.end_session()


## WU-016: the Adventures section appears only once there is progress.
func test_adventures_section() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(80), "male")
	gs.start_session(c)
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	assert_false(sheet._text.get_parsed_text().contains("Adventures"), "hidden when empty")
	var id: String = gs.data.inheritances.keys()[0]
	c.trial_progress[id] = 1
	sheet.open()
	var text := sheet._text.get_parsed_text()
	assert_true(text.contains("Adventures") and text.contains("%s: 1/" % gs.data.inheritances[id]["name"]), text)
	sheet.free()


func test_strongest_foe_line() -> void:
	var gs := _game_state()
	assert_eq(CharacterSheet.strongest_foe_line(gs.data, {}), "")
	var low: RealmDef = gs.data.realms[0]
	var high: RealmDef = gs.data.realms[1]
	var flags := {Guidance.beat_realm_flag(low.id): true}
	assert_eq(CharacterSheet.strongest_foe_line(gs.data, flags), "Strongest foe beaten: %s" % low.name)
	flags[Guidance.beat_realm_flag(high.id)] = true
	assert_eq(CharacterSheet.strongest_foe_line(gs.data, flags), "Strongest foe beaten: %s" % high.name)


func test_next_steps_text_caps_at_three() -> void:
	var two := CharacterSheet.next_steps_text(PackedStringArray(["a", "b"]), "J")
	assert_eq(two.count("\n"), 2)
	assert_false(two.contains("More"))
	var four := CharacterSheet.next_steps_text(PackedStringArray(["a", "b", "c", "d"]), "J")
	assert_eq(four.count("\n"), 4)
	assert_true(four.contains("More in the Journal (J)"))
	assert_false(four.contains("- d"))


func test_contribution_line() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(79), "male")
	assert_eq(CharacterSheet.contribution_line(c), "")
	c.sect = {"id": "azure_cloud", "rank": 1, "contribution": 7773, "spent": 1000}
	assert_eq(CharacterSheet.contribution_line(c), "Contribution: 6773 to spend (lifetime 7773)")


## GFX-024: the left column shows one root bar per element with the character's values.
func test_root_bars_and_portrait() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(81), "male")
	gs.start_session(c)
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	var rows := CharacterSheet.root_rows(c.spiritual_roots, gs.data)
	assert_eq(rows.size(), gs.data.root_elements.size())
	assert_eq(sheet._root_box.get_child_count(), rows.size())
	for row in rows:
		assert_eq(row["value"], int(c.spiritual_roots.get(row["id"], 0)))
		var bar := sheet._root_box.get_node("root_" + String(row["id"])).get_child(1) as ProgressBar
		assert_eq(int(bar.value), row["value"])
	assert_true(sheet._portrait.texture != null, "portrait drawn")
	assert_eq(sheet._name_label.text, c.name)
	assert_false(sheet._text.get_parsed_text().contains("Spiritual Root:"), "moved to the bars")
	sheet.free()
	gs.end_session()


func test_split_sections_makes_a_card_per_header() -> void:
	var a := UIStyle.ACCENT.to_html(false)
	var secs := CharacterSheet.split_sections("Intro line\n[color=#%s]Attributes[/color]\n  Str: 3\n\n[color=#%s]Sect Reputation[/color]\n  none\n" % [a, a])
	assert_eq(secs.size(), 3)
	assert_eq(secs[0]["title"], "")
	assert_eq(secs[1]["title"], "Attributes")
	assert_true(String(secs[1]["body"]).contains("Str: 3"))
	assert_false(String(secs[1]["body"]).contains("Sect"), "sections do not run into each other")
	assert_eq(secs[2]["title"], "Sect Reputation")
	assert_eq(secs[1]["body"], "  Str: 3", "the first row keeps its indent (WU-565)")


func test_sheet_polish_gfx034() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(81), "male")
	gs.start_session(c)
	c.qi = 0.0
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	assert_true(sheet._qi_bar.has_theme_stylebox_override("background"), "trough")
	assert_eq(sheet._qi_bar.value, 0.0)
	assert_eq(String(sheet._cards.get_child(0).get_meta("title")), "Path")
	assert_true(sheet._cards.find_child("card_Village crafts", true, false) == null, "no crafts yet")
	var hints := CharacterSheet.next_steps_text(PackedStringArray(["a", "b"]), "J")
	for line in hints.strip_edges().split("\n"):
		assert_true(line.begins_with("- "), line)
	c.fishing_xp = 12
	c.gather_xp = 20
	sheet.open()
	var card := sheet._cards.find_child("card_Village crafts", true, false)
	assert_true(card != null, "crafts card")
	var fb := (card.find_child("craft_Fishing", true, false) as Node).find_child("bar", true, false) as ProgressBar
	assert_true(absf(fb.value - Fishing.progress(12)) < 0.001)
	var hb := (card.find_child("craft_Herb lore", true, false) as Node).find_child("bar", true, false) as ProgressBar
	assert_true(absf(hb.value - HerbLore.progress(gs.data.herb_lore, 20)) < 0.001)
	assert_false(sheet._text.get_parsed_text().contains("Fishing: Angler (12)\nFishing"), "listed once")
	sheet.free()
	gs.end_session()


func test_sheet_age_line_names_the_arts_share() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Tester", gs.data, seeded_rng(77), "male")
	gs.start_session(c)
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	assert_false(sheet._age_label.text.contains("from arts"))
	c.spiritual_roots = {}
	c.techniques["stone_skin"] = {"level": 6, "xp": 0.0}
	sheet.open()
	assert_true(sheet._age_label.text.contains("+6 yrs from arts"), sheet._age_label.text)
	sheet.free()


func test_pace_line_plurals() -> void:
	# WU-727 / SIM-237: the next realm is named and the wait is rough ("~3 months"), never "~1 year" for 90 days.
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(79), "male")
	var nxt: String = gs.data.realms[c.realm_index + 1].name
	assert_eq(CharacterSheet.pace_line(c, gs.data, 0.26, 57), nxt + " at this pace: ~3 months (57 years left)")
	assert_eq(CharacterSheet.pace_line(c, gs.data, 4.0, 1), nxt + " at this pace: ~4 years (1 year left)")
	assert_eq(CharacterSheet.pace_line(c, gs.data, 0.1, 1), nxt + " at this pace: ~36 days (1 year left)")
	assert_eq(CharacterSheet.pace_line(c, gs.data, 0.0, 54), nxt + ": ready to break through (%d%%)" % roundi(Cultivation.breakthrough_chance(c, gs.data) * 100))  # SIM-380: no lifespan clause at the bottleneck
	assert_eq(Text.count_of(1, "day"), "1 day")
	assert_eq(Text.count_of(0, "day"), "0 days")
	assert_eq(Text.count_of(2, "day"), "2 days")


func test_recharge_button_states() -> void:
	assert_eq(CharacterSheet.recharge_label(100, 10), "Recharge artifact (100 spirit stones, you have 10)")
	assert_eq(CharacterSheet.recharge_label(100, 100), "Recharge artifact (100 spirit stones)")
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(79), "male")
	gs.start_session(c)
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	c.artifact_lives = int(gs.data.artifact.get("max_lives", 9))
	sheet.open()
	assert_false(sheet._recharge.visible, "full artifact hides recharge")
	c.artifact_lives = 1
	c.add_item("spirit_stone", -c.item_count("spirit_stone"))
	sheet.open()
	assert_true(sheet._recharge.visible)
	assert_true(sheet._recharge.disabled)
	assert_true(sheet._recharge.text.contains("you have 0"), sheet._recharge.text)
	sheet.free()


func test_recent_pace_line_text() -> void:
	# SIM-206 / SIM-237
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(79), "male")
	var nxt: String = gs.data.realms[c.realm_index + 1].name
	assert_eq(CharacterSheet.recent_pace_line(c, gs.data, 4.0, 57), nxt + " at your recent pace: ~4 years (57 years left)")
	assert_eq(CharacterSheet.recent_pace_line(c, gs.data, 1.0, 1), nxt + " at your recent pace: ~12 months (1 year left)")



func test_scroll_hint_only_when_overflowing() -> void:
	var gs := _game_state()
	gs.start_session(CharacterFactory.create("Han Wen", gs.data, seeded_rng(81), "male"))
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	assert_eq(sheet.scroll_hint.visible, sheet.overflows(), "hint follows overflow")
	var filler := Control.new()
	filler.custom_minimum_size = Vector2(0, 2000)
	sheet._cards.add_child(filler)
	assert_true(sheet.overflows(), "tall sheet overflows")
	sheet.open()
	assert_true(sheet.scroll_hint.visible, "hint shown when long")
	sheet.free()
	gs.end_session()


## WU-745: cards sit closer and are padded less, so one more block shows.
func test_cards_are_tightened() -> void:
	var gs := _game_state()
	gs.start_session(CharacterFactory.create("Han Wen", gs.data, seeded_rng(82), "male"))
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	assert_eq(sheet._cards.get_theme_constant("separation"), CharacterSheet.CARD_GAP)
	assert_true(CharacterSheet.CARD_GAP <= 4)
	for card in sheet._cards.get_children():
		if card is PanelContainer:
			var sb: StyleBox = card.get_theme_stylebox("panel")
			assert_eq(sb.content_margin_top, float(CharacterSheet.CARD_PAD_V))
	sheet.free()
	gs.end_session()


func test_sheet_pace_agrees_with_hud_for_a_mortal() -> void:
	# SIM-237: a day-1 mortal (one stage, no failed attempts) must read the same wait on the HUD and the sheet.
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(79), "male")
	var days := Cultivation.days_to_next_stage(c, gs.data, 1.0)
	var years := Cultivation.years_to_next_realm(c, gs.data, 1.0)
	assert_true(years >= 0.0)
	assert_true(absi(roundi(years * Calendar.DAYS_PER_YEAR) - days) <= Calendar.DAYS_PER_MONTH, "sheet %s vs HUD %d days" % [years, days])
	assert_false(CharacterSheet.pace_line(c, gs.data, years, 57).contains("~1 year"))


func test_reputation_rows_fold_unknown_sects() -> void:
	var c := CharacterData.new()
	var rows := CharacterSheet.reputation_rows(c, data())
	assert_eq(rows.size(), 1)
	assert_true(rows[0].begins_with("Unknown to: "))
	assert_false(rows[0].contains("(0)"))
	Reputation.change(c, data(), "azure_cloud_sect", 30)
	var rows2 := CharacterSheet.reputation_rows(c, data())
	assert_eq(rows2.size(), 2)
	assert_true(rows2[0].begins_with("Azure Cloud Sect: "))
	assert_false(rows2[1].contains("Azure Cloud Sect"))


func test_next_step_rows_goal_first_and_today_dropped() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(5), "male")
	var hints := PackedStringArray(["Today in Qingshi Village: Peach Blossom Petal by the path.", "Join the lecture.", "Goal text"])
	var rows := CharacterSheet.next_step_rows(c, hints, "Goal: Goal text", 4)
	assert_eq(rows[0], "Goal text")
	assert_true(rows.has("Today in Qingshi Village: Peach Blossom Petal by the path."), "newcomer keeps forage")
	assert_eq(rows.size(), 3)
	c.realm_index = 1
	var adv := CharacterSheet.next_step_rows(c, hints, "Goal: Goal text", 4)
	assert_eq(adv[0], "Goal text")
	assert_eq(adv.size(), 2)
	for r in adv:
		assert_false(r.begins_with("Today in "))


## WU-834: Attributes (no header) sit in the left column (two per row), inside the 1280x800 screen, not in the scroll cards.
func test_attributes_in_left_column_visible() -> void:
	var gs := _game_state()
	gs.start_session(CharacterFactory.create("Han Wen", gs.data, seeded_rng(81), "male"))
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	await (Engine.get_main_loop() as SceneTree).process_frame
	await (Engine.get_main_loop() as SceneTree).process_frame
	var text := CharacterSheet.attribute_text(gs.player, gs.data)
	assert_eq(text.split("\n").size(), (gs.data.attributes.size() + 1) / 2)
	assert_eq(sheet._attr_label.text, text)
	assert_true(sheet._cards.find_child("card_Attributes", true, false) == null, "no Attributes card")
	assert_true(sheet._attr_label.get_global_rect().end.y <= 800.0, "attributes inside 800 px")
	assert_false(sheet._scroll.is_ancestor_of(sheet._attr_label))
	sheet.queue_free()


func test_pace_line_bottleneck_has_chance_not_years_left() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(79), "male")
	var line := CharacterSheet.pace_line(c, gs.data, 0.0, 54)
	assert_true(line.contains("ready to break through ("), line)
	assert_true(line.contains("%"), line)
	assert_false(line.contains("years left"), line)
	assert_true(CharacterSheet.pace_line(c, gs.data, 4.0, 10).contains("(10 years left)"))


func test_item_note_plurals() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(79), "male")
	var two := Effects.apply(c, gs.data, {"items": {"qi_gathering_pill": 2}}, {})
	assert_true(", ".join(two).contains("+2 Qi Gathering Pills"), ", ".join(two))
	var one := Effects.apply(c, gs.data, {"items": {"qi_gathering_pill": 1}}, {})
	assert_true(", ".join(one).contains("+1 Qi Gathering Pill") and not ", ".join(one).contains("Pills"), ", ".join(one))


## WU-855: the Combat section's tactic button cycles steady -> press -> guard -> steady and persists.
func test_sheet_tactic_button_cycles() -> void:
	var gs := _game_state()
	var c := CharacterFactory.create("Han Wen", gs.data, seeded_rng(77), "male")
	gs.start_session(c)
	var sheet := CharacterSheet.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(sheet)
	sheet.open()
	assert_eq(sheet._tactic_button.text, "Tactic: Steady")
	sheet._tactic_button.pressed.emit()
	assert_eq(c.combat_tactic, "press")
	assert_eq(sheet._tactic_button.text, "Tactic: Press")
	assert_true(sheet._tactic_blurb.text != "", "blurb shown")
	sheet._tactic_button.pressed.emit()
	assert_eq(c.combat_tactic, "guard")
	sheet._tactic_button.pressed.emit()
	assert_eq(c.combat_tactic, "auto")  # SIM-411
	sheet._tactic_button.pressed.emit()
	assert_eq(c.combat_tactic, "steady")
	assert_eq(Combat.next_tactic(gs.data, "nonsense"), "steady")
	sheet.free()
