extends TestCase


func test_items_sorted_by_display_name() -> void:
	var c := new_character()
	c.inventory = {}
	c.add_item("spirit_stone", 5)
	c.add_item("qi_gathering_pill", 1)
	c.add_item("foundation_establishment_pill", 1)
	assert_eq(InventoryScreen.sorted_item_ids(c, data()), ["foundation_establishment_pill", "qi_gathering_pill", "spirit_stone"])


func test_describe_effects_lists_each_effect() -> void:
	var lines := InventoryScreen.describe_effects({"qi": 150, "breakthrough_bonus": 0.25, "alignment": -5, "items": {"spirit_stone": 3}}, data())
	assert_eq(lines.size(), 4)
	assert_true(lines.has("+150 qi"))
	assert_true(lines.has("+25% to your next breakthrough"))
	assert_true(lines.has("Alignment -5"))
	assert_true(lines.has("+3 Spirit Stone"))


func test_describe_effects_empty() -> void:
	assert_eq(InventoryScreen.describe_effects({}, data()).size(), 0)


func test_describe_effects_names_taught_technique() -> void:
	var lines := InventoryScreen.describe_effects({"learn_technique": "basic_breathing"}, data())
	assert_eq(lines, PackedStringArray(["Teaches the technique: Basic Breathing Method"]))


func test_describe_effects_healing() -> void:
	assert_eq(InventoryScreen.describe_effects({"heal_injury": "all"}, data()), PackedStringArray(["Heals every injury"]))
	var name := Injuries.injury_name(data(), "broken_bones")
	assert_eq(InventoryScreen.describe_effects({"heal_injury": "broken_bones"}, data()), PackedStringArray(["Heals: %s" % name]))


func test_describe_equipment_shows_slot_stats_and_replacement() -> void:
	var c := new_character()
	var lines := InventoryScreen.describe_equipment(c, data(), "iron_sword")
	assert_eq(lines.size(), 1)
	assert_true(lines[0].begins_with("Weapon: ") and lines[0].contains("attack"), lines[0])
	c.equipment["weapon"] = "cold_iron_saber"
	lines = InventoryScreen.describe_equipment(c, data(), "iron_sword")
	assert_eq(lines.size(), 2)
	assert_true(lines[1].contains("Replaces your"), lines[1])


func test_equipment_button_equips_and_sheet_unequips() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var c := CharacterFactory.create("Smith", gs.data, seeded_rng())
	gs.start_session(c)
	c.inventory = {"iron_sword": 1}
	var inv := InventoryScreen.new()
	root.add_child(inv)
	inv.open()
	assert_eq(inv._use_button.text, "Equip")
	assert_true(inv._use_button.visible and not inv._use_button.disabled)
	assert_true(inv._effects.text.contains("Weapon: "), inv._effects.text)
	inv._use_selected()
	assert_eq(String(c.equipment.get("weapon", "")), "iron_sword")
	assert_eq(c.item_count("iron_sword"), 0)
	inv.free()
	var sheet := CharacterSheet.new()
	root.add_child(sheet)
	sheet.open()
	var text: String = sheet._text.get_parsed_text()
	var weapon_row := sheet._gear_box.get_node("gear_weapon") as Button
	assert_true(weapon_row.text.begins_with(gs.data.items["iron_sword"]["name"]), weapon_row.text)
	assert_true(weapon_row.focus_mode != Control.FOCUS_NONE)
	var armor_row := sheet._gear_box.get_node("gear_armor") as Button
	assert_eq(armor_row.text, "No armor")
	assert_eq(armor_row.focus_mode, Control.FOCUS_NONE)
	assert_true(sheet._gear_stats.text.begins_with("Attack "))
	weapon_row.pressed.emit()
	assert_false(c.equipment.has("weapon"))
	assert_eq(c.item_count("iron_sword"), 1)
	assert_eq((sheet._gear_box.get_node("gear_weapon") as Button).text, "No weapon")
	assert_false(sheet._equip_row.visible, "no gear, no unequip row")
	sheet.free()
	gs.end_session()


func test_describe_talisman_kind_power_and_readied() -> void:
	var c := new_character()
	c.inventory = {"fire_strike_talisman": 2}
	var amount := CombatTalismans.amount(data(), "fire_strike_talisman")
	assert_eq(InventoryScreen.describe_talisman(c, data(), "fire_strike_talisman"), PackedStringArray(["Strike talisman: deals %d damage at the start of a fight" % amount]))
	assert_true(InventoryScreen.describe_talisman(c, data(), "earth_wall_talisman")[0].begins_with("Shield talisman: absorbs"))
	assert_true(InventoryScreen.describe_talisman(c, data(), "thousand_li_escape_talisman")[0].begins_with("Escape talisman"))
	CombatTalismans.ready_talisman(c, data(), "fire_strike_talisman")
	assert_eq(InventoryScreen.describe_talisman(c, data(), "fire_strike_talisman").size(), 2)


func test_readied_summary() -> void:
	var c := new_character()
	c.inventory = {"fire_strike_talisman": 2, "earth_wall_talisman": 1}
	assert_eq(InventoryScreen.readied_summary(c, data()), "No talismans readied for battle.")
	CombatTalismans.ready_talisman(c, data(), "fire_strike_talisman")
	CombatTalismans.ready_talisman(c, data(), "earth_wall_talisman")
	var text := InventoryScreen.readied_summary(c, data())
	assert_true(text.contains("Fire Strike Talisman x2") and text.contains("Earth Wall Talisman x1") and text.ends_with("(2/%d)" % CombatTalismans.MAX_READIED), text)


func test_ready_button_readies_and_puts_away_talismans() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var c := CharacterFactory.create("Inscriber", gs.data, seeded_rng())
	gs.start_session(c)
	c.inventory = {"fire_strike_talisman": 1, "earth_wall_talisman": 1, "five_thunder_talisman": 1, "black_tortoise_shell_talisman": 1, "spirit_stone": 3}
	var inv := InventoryScreen.new()
	root.add_child(inv)
	inv.open()
	inv._select("spirit_stone")
	assert_false(inv._ready_button.visible, "not a talisman")
	for item_id in ["black_tortoise_shell_talisman", "earth_wall_talisman", "fire_strike_talisman"]:
		inv._select(item_id)
		assert_true(inv._ready_button.visible and not inv._ready_button.disabled, item_id)
		assert_eq(inv._ready_button.text, "Ready for battle")
		inv._toggle_ready()
		assert_true(c.readied_talismans.has(item_id), item_id)
	assert_eq(inv._ready_button.text, "Put away")
	assert_true((inv._list.get_node("fire_strike_talisman") as Button).text.contains("(readied)"))
	assert_true(inv._readied.text.contains("(3/3)"), inv._readied.text)
	inv._select("five_thunder_talisman")
	assert_true(inv._ready_button.disabled, "all slots taken")
	assert_true(inv._effects.text.contains("kinds of talisman"), inv._effects.text)
	inv._select("fire_strike_talisman")
	inv._toggle_ready()
	assert_false(c.readied_talismans.has("fire_strike_talisman"))
	inv._select("five_thunder_talisman")
	assert_false(inv._ready_button.disabled, "a slot is free again")
	inv.free()
	gs.end_session()


func test_item_categories() -> void:
	var d := data()
	assert_eq(Items.category(d.items["iron_sword"]), "Equipment")
	assert_eq(Items.category(d.items["qi_gathering_pill"]), "Pills")
	assert_eq(Items.category(d.items["spirit_stone"]), "Other")
	for id in d.items:
		assert_true(Items.CATEGORIES.has(Items.category(d.items[id])), id)
	var kinds := {}
	for id in d.items:
		kinds[Items.category(d.items[id])] = true
	for cat in Items.CATEGORIES:
		if cat != "All":
			assert_true(kinds.has(cat), "no item in " + cat)


func test_category_tabs_filter_list_and_focus_first() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Tabber", gs.data, seeded_rng()))
	gs.player.inventory = {"iron_sword": 1, "qi_gathering_pill": 2}
	var inv := InventoryScreen.new()
	root.add_child(inv)
	inv.open()
	assert_eq(inv._list.get_child_count(), 2)
	inv._set_category("Equipment")
	assert_eq(inv._list.get_child_count(), 1)
	assert_eq(inv._selected, "iron_sword")
	inv._set_category("Talismans")
	assert_eq(inv._list.get_child_count(), 1)
	assert_eq((inv._list.get_child(0) as Label).text, "Nothing here.")
	inv._set_category("All")
	inv.queue_free()


func test_use_lines_show_buyers_and_recipes() -> void:
	var lines := InventoryScreen.use_lines(data(), "boar_hide", "qingshi_village")
	var text := "\n".join(lines)
	assert_true(text.contains("Sells for"), text)
	assert_true(text.contains("Merchant Sun (Qingshi Village)"), text)
	assert_true(text.contains("Used in: Boar Hide Jerkin"), text)


func test_season_lines_mark_current_season() -> void:
	var winter := InventoryScreen.season_lines(data(), "ice_soul_flower", "Winter")
	assert_eq(winter.size(), 1)
	assert_eq(winter[0], "Richest in Winter at Frost Ledge (Azure Peak) (now)")
	var summer := InventoryScreen.season_lines(data(), "ice_soul_flower", "Summer")
	assert_eq(summer[0], "Richest in Winter at Frost Ledge (Azure Peak)")
	assert_eq(InventoryScreen.season_lines(data(), "cold_iron", "Winter").size(), 0)


func test_qi_worth_line_matches_meditation_days() -> void:
	var data := data()
	var c := new_character()
	var line := InventoryScreen.qi_worth_line(c, data, "spirit_herb", "qingshi_village", {})
	assert_true(line.begins_with("Worth about ") and line.ends_with(" of meditation here"), line)
	var rate := Cultivation.qi_per_day(c, data, float(Guidance.best_qi_in_region(c, data, "qingshi_village", {})["density"]))
	assert_eq(line, "Worth about %s of meditation here" % Calendar.format_duration(maxi(1, ceili(80.0 / rate))))


func test_qi_worth_line_empty_for_non_qi_and_harmful() -> void:
	var data := data()
	var c := new_character()
	assert_eq(InventoryScreen.qi_worth_line(c, data, "golden_bell_talisman", "qingshi_village", {}), "")
	data.items["bad_pill"] = {"effects": {"qi": 50, "burn_lifespan": 5}}
	assert_eq(InventoryScreen.qi_worth_line(c, data, "bad_pill", "qingshi_village", {}), "")


func test_wanted_by_sect_line_skips_missions_on_cooldown() -> void:
	var data := data()
	var c := new_character()
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	var saved: Dictionary = data.sect_missions
	data.sect_missions = {"tithe": {"id": "tithe", "name": "Tithe", "sects": [], "requires": {"items": {"spirit_herb": 3}}, "contribution": 5, "cooldown_days": 30}}
	assert_true(InventoryScreen.wanted_by_sect_line(c, data, "spirit_herb", {}).contains("Tithe"), "ready mission gives a line")
	c.mission_cooldowns["tithe"] = c.age_days + 10
	assert_eq(InventoryScreen.wanted_by_sect_line(c, data, "spirit_herb", {}), "", "on cooldown gives none")
	c.mission_cooldowns.clear()
	data.sect_missions["tithe"]["min_rank"] = 3
	assert_eq(InventoryScreen.wanted_by_sect_line(c, data, "spirit_herb", {}), "", "above rank gives none")
	data.sect_missions = saved


func test_wanted_by_sect_line_names_mission_count_and_contribution() -> void:
	var data := data()
	var c := new_character()
	assert_eq(InventoryScreen.wanted_by_sect_line(c, data, "spirit_herb", {}), "", "rogues are not asked")
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	var line := InventoryScreen.wanted_by_sect_line(c, data, "spirit_herb", {})
	assert_true(line.begins_with("Wanted by the sect: "), line)
	assert_true(line.ends_with(" contribution)") and line.contains(" for "), line)
	assert_eq(InventoryScreen.wanted_by_sect_line(c, data, "spirit_stone", {}), "")


func test_qi_worth_line_says_when_qi_will_not_fit() -> void:
	var data := data()
	var c := new_character()
	data.items["big_pill"] = {"effects": {"qi": 7000}}
	var room := Cultivation.qi_to_bottleneck(c, data)
	var line := InventoryScreen.qi_worth_line(c, data, "big_pill", "qingshi_village", {})
	assert_true(line.begins_with("Only %d of its 7000 qi fit before your breakthrough (about " % roundi(room)), line)
	c.qi += room
	assert_eq(InventoryScreen.qi_worth_line(c, data, "big_pill", "qingshi_village", {}), "None of its 7000 qi fits before your breakthrough")


func test_one_money_line_per_item() -> void:
	var hide := "\n".join(InventoryScreen.use_lines(data(), "boar_hide", "qingshi_village"))
	assert_true(hide.contains("Sells for") and not hide.contains("each") and not hide.contains("Worth about"), hide)
	assert_true("\n".join(InventoryScreen.use_lines(data(), "boar_hide", "qingshi_village", 3)).contains(" each at "))
	var pill := "\n".join(InventoryScreen.use_lines(data(), "qi_gathering_pill", "qingshi_village"))
	assert_true(pill.contains("Worth about 15") and pill.contains("no merchant buys it") and not pill.contains("Sells for"), pill)


func test_qi_worth_line_uses_scaled_qi_in_foundation() -> void:
	# REVIEW: SIM-176 scales fixed qi in Foundation; the worth line must not price a pill at its Qi Refining size.
	var data := data()
	var c := new_character()
	c.realm_index = data.realm_index_of("foundation_establishment")
	var rate := Cultivation.qi_per_day(c, data, float(Guidance.best_qi_in_region(c, data, "qingshi_village", {})["density"]))
	var qi := Cultivation.fixed_qi(c, data, 80.0)
	assert_true(qi < 80.0, "Foundation scales fixed qi down")
	var line := InventoryScreen.qi_worth_line(c, data, "spirit_herb", "qingshi_village", {})
	assert_eq(line, "Worth about %s of meditation here" % Calendar.format_duration(maxi(1, ceili(qi / rate))))


func test_wasteful_qi_pill_needs_two_presses() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var c := new_character()
	gs.start_session(c)
	c.inventory = {"qi_gathering_pill": 2}
	var inv := InventoryScreen.new()
	root.add_child(inv)
	inv.open()
	inv._select("qi_gathering_pill")
	assert_false(InventoryScreen.wastes_qi(c, gs.data, "qi_gathering_pill"), "fits: plain Use")
	assert_eq(inv._use_button.text, "Use")
	inv._use_selected()
	assert_eq(c.item_count("qi_gathering_pill"), 1, "fitting pill uses on one press")
	c.qi += Cultivation.qi_to_bottleneck(c, gs.data)
	inv._show_details()
	assert_true(InventoryScreen.wastes_qi(c, gs.data, "qi_gathering_pill"))
	assert_eq(inv._use_button.text, "Use anyway (qi wasted)")
	inv._use_selected()
	assert_eq(c.item_count("qi_gathering_pill"), 1, "first press only arms")
	assert_eq(inv._use_button.text, "Press again to waste it")
	inv._use_selected()
	assert_eq(c.item_count("qi_gathering_pill"), 0, "second press uses it")
	inv.free()
	gs.end_session()
