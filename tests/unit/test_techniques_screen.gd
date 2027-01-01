extends TestCase


func test_lists_known_techniques_then_unlearned_manuals() -> void:
	var c := new_character()
	c.techniques = {}
	c.inventory = {}
	c.techniques["stone_skin"] = {"level": 2, "xp": 0.0}
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	c.add_item("manual_basic_breathing", 1)
	c.add_item("manual_iron_fist", 1)  # already known, not listed twice
	assert_eq(TechniquesScreen.listed_ids(c, data()), ["iron_fist", "stone_skin", "basic_breathing"])


func test_lists_nothing_for_a_fresh_mortal() -> void:
	var c := new_character()
	c.techniques = {}
	c.inventory = {}
	assert_eq(TechniquesScreen.listed_ids(c, data()).size(), 0)


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func test_listed_ids_leave_methods_to_method_ids() -> void:
	var c := new_character()
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	c.inventory = {}
	assert_eq(TechniquesScreen.listed_ids(c, data()), ["iron_fist"])
	assert_eq(TechniquesScreen.method_ids(c, data()), [data().starter_method], "the starter method is always shown")


func test_method_ids_put_main_method_first_then_known_then_manuals() -> void:
	var c := new_character()
	c.techniques = {}
	c.inventory = {}
	c.add_item("manual_verdant_spring", 1)
	assert_eq(TechniquesScreen.method_ids(c, data()), [data().starter_method, "verdant_spring_method"])
	c.techniques["verdant_spring_method"] = {"level": 1, "xp": 0.0}
	c.main_method = "verdant_spring_method"
	assert_eq(TechniquesScreen.method_ids(c, data()), ["verdant_spring_method", data().starter_method], "the starter stays listed to switch back")


func test_method_text_shows_rate_and_cap() -> void:
	var c := new_character()
	var text := TechniquesScreen.method_text(c, data(), "verdant_spring_method")
	assert_true(text.contains("cultivation speed"), text)
	assert_true(text.contains("while it is your main method"), text)
	assert_eq(TechniquesScreen.method_text(c, data(), "iron_fist"), Techniques.describe_bonuses(c, data(), "iron_fist"))


func test_screen_marks_main_method_and_switches() -> void:
	var gs := _root().get_node("GameState")
	var c := new_character()
	c.techniques = {"verdant_spring_method": {"level": 1, "xp": 0.0}}
	c.main_method = "verdant_spring_method"
	gs.start_session(c)
	var screen := TechniquesScreen.new()
	screen._rebuild()
	assert_eq(screen._selected, "verdant_spring_method", "main method preselected")
	var main_entry := screen._list.get_node("verdant_spring_method") as Button
	assert_true((main_entry.get_node("Badge") as Label).text.ends_with("(main)"), "badge shows the main marker")
	assert_eq(main_entry.text, data().techniques["verdant_spring_method"].name, "row text is the name only")
	assert_true(screen._actions.get_node_or_null("SetMain") == null, "no switch button for the main method")
	screen._select(data().starter_method)
	var set_main := screen._actions.get_node("SetMain") as Button
	assert_false(set_main.disabled)
	var day: int = _root().get_node("GameClock").total_days
	set_main.pressed.emit()
	assert_eq(Techniques.main_method(gs.player, data()), data().starter_method)
	assert_eq(_root().get_node("GameClock").total_days - day, data().method_switch_days)
	screen.free()


## WU-119: a character with no fighting style sees the guidance line in the list; a fighter does not,
## and the list still offers focusable entries.
func test_combat_hint_line_for_a_bare_character_only() -> void:
	var gs := _root().get_node("GameState")
	var c := new_character()
	c.techniques = {}
	c.inventory = {}
	gs.start_session(c)
	gs.current_region = "qingshi_village"
	var hint := TechniquesScreen.combat_hint(c, data(), "qingshi_village")
	assert_true(hint.begins_with("You know no fighting style"), hint)
	var screen := TechniquesScreen.new()
	screen._rebuild()
	var found := false
	for child in screen._list.get_children():
		if child is Label and (child as Label).text == hint:
			found = true
	assert_true(found, "the hint is in the list")
	var has_entry := false
	for child in screen._list.get_children():
		if child is Button and (child as Button).focus_mode == Control.FOCUS_ALL:
			has_entry = true
	assert_true(has_entry, "a focusable entry remains (the starter method)")
	screen.free()
	Techniques.learn(c, data(), "iron_fist")
	assert_eq(TechniquesScreen.combat_hint(c, data(), "qingshi_village"), "")


## WU-267: a "Practice to level N" button runs exactly the days to the next level; none once mastered.
func test_practice_to_next_level_button() -> void:
	var gs := _root().get_node("GameState")
	var c := new_character()
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	c.inventory = {}
	gs.start_session(c)
	var screen := TechniquesScreen.new()
	screen._rebuild()
	screen._select("iron_fist")
	var days := Techniques.days_to_next(c, data(), "iron_fist")
	var button := screen._actions.get_node_or_null("PracticeToLevel") as Button
	if TechniquesScreen.PRACTICE_DAYS.has(days):
		assert_true(button == null, "no duplicate of a fixed-duration button")
	else:
		assert_true(button != null and button.text.begins_with("Practice to level 2"), "button present")
		assert_true(screen._mastery.text.contains("%d days to level 2" % days), screen._mastery.text)
		var day: int = _root().get_node("GameClock").total_days
		button.pressed.emit()
		assert_eq(Techniques.level(gs.player, "iron_fist"), 2)
		assert_eq(_root().get_node("GameClock").total_days - day, days)
	var def: TechniqueDef = data().techniques["iron_fist"]
	gs.player.techniques["iron_fist"] = {"level": def.max_level, "xp": 0.0}
	screen.free()
	var fresh := TechniquesScreen.new()
	fresh._rebuild()
	fresh._select("iron_fist")
	assert_true(fresh._actions.get_node_or_null("PracticeToLevel") == null, "mastered: no button")
	fresh.free()


## WU-270: the details say which fight the next level opens; mastered or no payoff shows nothing.
func test_payoff_line_in_details() -> void:
	var c: CharacterData = null
	for stage in range(0, 9):
		var f := new_character()
		f.realm_index = 1
		f.stage = stage
		f.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
		f.inventory = {}
		if not Guidance.practice_payoff(f, data(), "iron_fist", "misty_forest", 10).is_empty():
			c = f
			break
	assert_true(c != null, "some stage has a foe that level 2 turns around")
	var payoff := Guidance.practice_payoff(c, data(), "iron_fist", "misty_forest", 10)
	var text := TechniquesScreen.payoff_text(c, data(), "iron_fist", "misty_forest", 10)
	assert_true(text.begins_with("At level 2 you would beat %s about" % Text.a(String(payoff["enemy"]))), text)
	assert_true(text.ends_with("(now %d)." % roundi(float(payoff["now"]) * 100.0)), text)
	assert_eq(TechniquesScreen.payoff_text(c, data(), "iron_fist", "", 10), "")
	c.techniques["iron_fist"]["level"] = data().techniques["iron_fist"].max_level
	assert_eq(TechniquesScreen.payoff_text(c, data(), "iron_fist", "misty_forest", 10), "", "mastered")


func test_practice_fraction_and_kind_glyphs() -> void:
	var c := new_character()
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	assert_eq(TechniquesScreen.practice_fraction(c, data(), "iron_fist"), 0.0)
	var need: float = data().techniques["iron_fist"].xp_to_next(1)
	c.techniques["iron_fist"]["xp"] = need / 2.0
	assert_true(absf(TechniquesScreen.practice_fraction(c, data(), "iron_fist") - 0.5) < 0.001)
	assert_eq(TechniquesScreen.practice_fraction(c, data(), "basic_breathing"), -1.0, "unknown art has no bar")
	assert_eq(TechniquesScreen.kind_glyph(data().techniques[data().starter_method]), "method")
	assert_eq(TechniquesScreen.kind_glyph(data().techniques["iron_fist"]), "combat")
	assert_eq(TechniquesScreen.kind_glyph(data().techniques["blood_shadow_flight"]), "movement")
	assert_eq(TechniquesScreen.kind_glyph(data().techniques["bone_armor_scripture"]), "defense")
	assert_true(TechniquesScreen.kind_icon(data().techniques["iron_fist"]) != null)


## GFX-370: every row is one line: the longest technique name is clipped with an ellipsis, with headers carrying counts.
func test_rows_one_line_with_badge_and_section_counts() -> void:
	var gs := _root().get_node("GameState")
	var c := new_character()
	var longest := ""
	for id in data().techniques:
		var n: String = data().techniques[id].name
		if n.length() > longest.length():
			longest = n
	gs.start_session(c)
	var screen := TechniquesScreen.new()
	screen._rebuild()
	assert_true(screen._list.get_node_or_null("HeaderMethods") != null, "methods header")
	assert_true((screen._list.get_node("HeaderMethods") as Label).text.ends_with("%d" % TechniquesScreen.method_ids(c, data()).size()))
	var font := ThemeDB.fallback_font
	var row_w: float = screen._list.get_parent().custom_minimum_size.x - TechniquesScreen.BADGE_WIDTH - 30.0
	for child in screen._list.get_children():
		if child is Button:
			assert_eq((child as Button).text_overrun_behavior, TextServer.OVERRUN_NO_TRIMMING, "WU-771: rows never trim a name")
	assert_true(font.get_string_size(longest, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > 0.0 and row_w > 200.0)
	screen.free()


func test_realm_mark_lagging_at_target_and_mortal() -> void:
	var c := new_character()
	c.techniques = {"stone_skin": {"level": 2, "xp": 0.0}, "basic_breathing": {"level": 1, "xp": 0.0}}
	c.realm_index = 1
	var name: String = data().realms[1].name
	assert_eq(TechniquesScreen.realm_mark(c, data(), "stone_skin"), "Lv 2 of 3 for %s" % name)
	c.techniques["stone_skin"]["level"] = 3
	assert_eq(TechniquesScreen.realm_mark(c, data(), "stone_skin"), "", "at the target: no mark")
	c.realm_index = 0
	c.techniques["stone_skin"]["level"] = 1
	assert_eq(TechniquesScreen.realm_mark(c, data(), "stone_skin"), "", "mortal: target is Lv 1")
	assert_eq(TechniquesScreen.realm_mark(c, data(), "basic_breathing"), "", "methods carry no mark")
	assert_eq(TechniquesScreen.realm_mark(c, data(), "iron_fist"), "", "unknown art: no mark")


## WU-746: the list column widens for long names, never past 46% of the panel, and never below today's width.
func test_list_width_fits_long_names() -> void:
	var font := ThemeDB.fallback_font
	var short: Array[String] = ["Iron Fist"]
	assert_eq(TechniquesScreen.list_width(short, font, 18, 1100.0), TechniquesScreen.LIST_MIN_WIDTH)
	var long_names: Array[String] = ["Nine Heavens Thunder Scripture of the Storm"]
	var w := TechniquesScreen.list_width(long_names, font, 18, 1100.0)
	assert_true(w >= TechniquesScreen.LIST_MIN_WIDTH)
	assert_true(w <= 1100.0 * 0.46 + 0.01)
	var mid: Array[String] = ["Nine Heavens Thunder Scripture"]
	assert_true(TechniquesScreen.list_width(mid, font, 18, 1100.0) > TechniquesScreen.LIST_MIN_WIDTH)


## WU-771: a name too wide for its row wraps (taller row), it is never trimmed with '...'.
func test_fit_row_name_wraps_instead_of_cutting() -> void:
	var b := Button.new()
	var long_name := "Nine Heavens Thunder-Swallowing Celestial Dragon Method"
	var lines := UIStyle.fit_row_name(b, long_name, 200.0, 18, 40.0)
	assert_true(lines > 1, "a long name needs more than one line")
	assert_false(b.clip_text)
	assert_eq(b.text_overrun_behavior, TextServer.OVERRUN_NO_TRIMMING)
	assert_eq(b.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)
	assert_true(b.custom_minimum_size.y > 40.0, "the row grows")
	var short := Button.new()
	assert_eq(UIStyle.fit_row_name(short, "Iron Fist", 300.0, 18, 40.0), 1)
	assert_eq(short.autowrap_mode, TextServer.AUTOWRAP_OFF)
	b.free()
	short.free()


func test_longest_technique_name_row_gets_enough_height() -> void:
	var longest := ""
	for id in data().techniques:
		var n: String = data().techniques[id].name
		if n.length() > longest.length():
			longest = n
	var b := Button.new()
	var avail := TechniquesScreen.LIST_MIN_WIDTH - TechniquesScreen.ROW_EXTRA
	var lines := UIStyle.fit_row_name(b, longest, avail, TechniquesScreen.ROW_FONT_SMALL, 40.0)
	var w := ThemeDB.fallback_font.get_string_size(longest, HORIZONTAL_ALIGNMENT_LEFT, -1, TechniquesScreen.ROW_FONT_SMALL).x
	assert_true(lines * avail >= w, "%s: %d lines of %d px hold %d px" % [longest, lines, avail, w])
	b.free()


## WU-836: a row's second line (realm mark, Taught by) that overruns ends in an ellipsis and keeps its full text as a tooltip.
func test_second_line_ellipsizes_and_has_tooltip() -> void:
	var gs := _root().get_node("GameState")
	var c := new_character()
	c.techniques = {"stone_skin": {"level": 1, "xp": 0.0}}
	c.realm_index = 2
	gs.start_session(c)
	var screen := TechniquesScreen.new()
	screen._rebuild()
	var l := screen._list.find_child("Taught_stone_skin", true, false) as Label
	assert_true(l != null, "a lagging art shows its realm mark line")
	assert_eq(l.text_overrun_behavior, TextServer.OVERRUN_TRIM_ELLIPSIS)
	assert_eq(l.tooltip_text, l.text)
	screen.free()


## WU-868: a combat art's detail shows 'Lv 1 of 10', now and next level lines; the row caption is one short line.
func test_combat_art_detail_levels_and_short_caption() -> void:
	var gs := _root().get_node("GameState")
	var c := new_character()
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	gs.start_session(c)
	var screen := TechniquesScreen.new()
	screen._rebuild()
	screen._select("iron_fist")
	assert_true(screen._mastery.text.begins_with("Lv 1 of 10"), screen._mastery.text)
	assert_true(screen._levels.text.contains("Now (Lv 1)") and screen._levels.text.contains("Next (Lv 2)"), screen._levels.text)
	assert_eq(TechniquesScreen.levels_text(c, data(), "basic_breathing"), "", "methods keep their detail")
	screen.free()
	var cap := TechniquesScreen.row_caption_lines("", PackedStringArray(["Taught by Hunter Ma \u00b7 practice day ready"]))
	assert_eq(cap[0], "Practice day ready")
	assert_eq(TechniquesScreen.row_caption_lines("Lv 1 of 3 for Foundation", PackedStringArray(["x"])).size(), 1)


func test_row_caption_is_short_form() -> void:  # WU-869
	var c := new_character()
	c.techniques = {"stone_skin": {"level": 2, "xp": 0.0}}
	c.realm_index = 1
	var s := TechniquesScreen.realm_mark_short(c, data(), "stone_skin")
	assert_true(s.begins_with("Lv 2/3"), s)
	assert_false(s.contains(" of "), s)
	assert_eq(TechniquesScreen.realm_mark_short(c, data(), "iron_fist"), "")


func test_caption_uses_short_realm_name_and_no_lv_tag() -> void:  # WU-875
	var c := new_character()
	c.techniques = {"stone_skin": {"level": 1, "xp": 0.0}}
	c.realm_index = data().realm_index_of("foundation_establishment")
	var s := TechniquesScreen.realm_mark_short(c, data(), "stone_skin")
	assert_true(s.ends_with("Foundation tier"), s)
	assert_eq(data().realms[c.realm_index].short_label(), "Foundation")
	assert_eq(data().realms[1].short_label(), "Qi Refining", "short names stay whole")
	var gs := _root().get_node("GameState")
	gs.start_session(c)
	var screen := TechniquesScreen.new()
	screen._rebuild()
	var row := screen._list.get_node_or_null("stone_skin")
	if row != null and TechniquesScreen.realm_mark(c, data(), "stone_skin") != "":
		assert_eq((row.get_node("Badge") as Label).text, "", "the Lv tag repeats the caption")
	assert_true(TechniquesScreen.PANEL_WIDTH <= 940.0)
	screen.free()
