extends TestCase
## GFX-010: the HUD cards (status top-left, "Next steps" top-right, key strip, log) leave the world visible.

const DECK := Vector2(1280, 800)
const HudScript := preload("res://src/ui/hud.gd")


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _build() -> CanvasLayer:
	var root := _tree().root
	root.size = Vector2i(DECK)
	var gs: Node = root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	for i in 4:
		await _tree().process_frame
	return hud


func _done(hud: CanvasLayer) -> void:
	hud.queue_free()
	var gs: Node = _tree().root.get_node("GameState")
	gs.end_session()


func test_cards_do_not_overlap_and_cover_little() -> void:
	var hud := await _build()
	hud.set("_target_name", "Elder Mo")
	hud.call("_refresh_key_hints")
	await _tree().process_frame
	var rects: Dictionary = {}
	for name: String in ["_status_panel", "_guide_panel", "_log_panel", "_key_bar", "_prompt"]:
		var c: Control = hud.get(name)
		assert_true(c.visible, name + " visible")
		rects[name] = c.get_global_rect()
	var names := rects.keys()
	for i in names.size():
		for j in range(i + 1, names.size()):
			assert_false((rects[names[i]] as Rect2).intersects(rects[names[j]]), "%s %s overlaps %s %s" % [names[i], rects[names[i]], names[j], rects[names[j]]])
	var limit := DECK.y - HudScript.LOG_HEIGHT - HudScript.STATUS_MARGIN
	assert_true((rects["_status_panel"] as Rect2).end.y <= limit, "status card above the log")
	assert_true((rects["_guide_panel"] as Rect2).end.y <= limit, "guide card above the log")
	var area: float = 0.0
	for name: String in ["_status_panel", "_guide_panel", "_log_panel"]:
		area += (rects[name] as Rect2).get_area()
	assert_true(area < 0.18 * DECK.x * DECK.y, "cards cover %.1f%% %s" % [100.0 * area / (DECK.x * DECK.y), rects])
	_done(hud)


func test_lines_moved_into_their_rows() -> void:
	var hud := await _build()
	assert_false((hud.get("_status") as Label).text.contains("Qi: "))
	assert_true((hud.get("_qi_text") as Label).text.begins_with("Qi "))
	assert_true((hud.get("_currency") as Label).text != "")
	var hints: PackedStringArray = hud.get("_hint_lines")
	if not hints.is_empty():
		assert_true((hud.get("_hint") as Label).text.contains(HudScript.cap_hint(hints[0]).substr(0, 20)))
	_done(hud)


func test_key_help_setting() -> void:
	var old: Variant = Settings.get_value("key_help")
	var hud := await _build()
	Settings.set_value("key_help", false)
	assert_false((hud.get("_key_bar") as Label).visible)
	Settings.set_value("key_help", true)
	assert_true((hud.get("_key_bar") as Label).visible)
	assert_eq(Settings.sanitize("key_help", "yes"), true, "non-bool falls back to the default")
	Settings.set_value("key_help", old)
	_done(hud)


func test_hunt_line_shows_with_hints_off() -> void:
	var old: Variant = Settings.get_value("hud_hints")
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	var bounty_id: String = gs.data.bounties.keys()[0]
	gs.player.bounty = {"id": bounty_id, "until_day": GameClock.total_days + 10}
	Settings.set_value("hud_hints", 0)
	hud.call("_refresh")
	hud.call("_refresh_fair_fight")
	hud.call("_fit_panels")
	assert_true((hud.get("_hunt") as Label).visible, "hunt line")
	assert_true((hud.get("_guide_panel") as Control).visible, "the hunt deadline stays on screen with hints off")
	gs.player.bounty = {}
	hud.call("_refresh")
	hud.call("_refresh_fair_fight")
	hud.call("_fit_panels")
	assert_false((hud.get("_guide_panel") as Control).visible, "nothing to show with hints off")
	Settings.set_value("hud_hints", old)
	_done(hud)


func test_log_idle_alpha() -> void:
	assert_eq(HudScript.log_idle_alpha(0.0), 1.0)
	assert_true(HudScript.log_idle_alpha(9.0) <= 0.55)


## GFX-016: slimmer cards.
func test_status_card_is_slim_and_merged() -> void:
	var hud := await _build()
	var panel := hud.get("_status_panel") as Control
	assert_true(panel.size.y <= 180.0, "status card %.0f px tall: %s | %s | bottleneck %s" % [panel.size.y, (hud.get("_status") as Label).text, (hud.get("_status") as Label).size, (hud.get("_bottleneck") as Label).text])
	var text: String = (hud.get("_status") as Label).text
	assert_false(text.contains("Alignment:"), text)
	assert_true(text.contains(" · Rogue Cultivator"), text)
	var key_bar := hud.get("_key_bar") as Label
	assert_eq(key_bar.get_line_count(), 1, key_bar.text)
	assert_true(key_bar.get_global_rect().end.x <= DECK.x)
	_done(hud)


func test_card_text_helpers() -> void:
	assert_eq(HudScript.alignment_line("Neutral", "Rogue Cultivator"), "Neutral · Rogue Cultivator")
	var font := ThemeDB.fallback_font
	assert_eq(HudScript.region_line("Qingshi Village (Qi x1.0)", "~70 days to the next stage"), "Qingshi Village (Qi x1.0) · ~70 days to the next stage")
	assert_eq(HudScript.region_line("Qingshi Village (Qi x1.0)", "", font, 13, 300.0), "Qingshi Village (Qi x1.0)")
	assert_true(HudScript.region_line("Qingshi Village (Qi x1.0)", "~70 days to the next stage", font, 13, 100.0).contains("\n"), "wraps only when too wide")
	var lines := PackedStringArray(["a", "b", "c", "d", "e", "f"])
	assert_eq(HudScript.overflow_cut(lines, 5), PackedStringArray(["a", "b", "c", "d", "... more in the journal (J)"]))
	assert_eq(HudScript.overflow_cut(lines.slice(0, 5), 5), lines.slice(0, 5))
	assert_true(HudScript.wrapped_lines("one two three four five six seven eight", font, 14, 60.0).size() > 1)
	var rect := Rect2(16, 16, 316, 150)
	assert_eq(HudScript.card_fade_target(rect, Vector2(100, 100)), 0.35)
	assert_eq(HudScript.card_fade_target(rect, Vector2(340, 100)), 0.35, "within the 16 px margin")
	assert_eq(HudScript.card_fade_target(rect, Vector2(400, 100)), 1.0)


func test_guide_card_caps_wrapped_lines() -> void:
	var hud := await _build()
	var long := PackedStringArray()
	for i in 6:
		long.append("Hint number %d says something fairly long so that it wraps across the card." % i)
	hud.call("_set_hint_text", long)
	hud.call("_fit_panels")
	var font: Font = (hud.get("_hint") as Label).get_theme_font("font")
	var shown := HudScript.wrapped_lines((hud.get("_hint") as Label).text, font, 14, 316.0)
	assert_true(shown.size() <= HudScript.GUIDE_MAX_LINES, str(shown))
	assert_true((hud.get("_hint") as Label).text.contains("More in the Journal (J)"))
	_done(hud)


## WU-413: the invited friend's chip shows on the invite day only.
func test_companion_chip_only_on_invite_day() -> void:
	var hud := await _build()
	assert_true(hud.get("_companion_chip") == null, "PERF-038: not built before a friend is invited")
	var npc := Npcs.spawn(GameState.npcs, GameState.data, seeded_rng(3), {"age_years": 30, "region": "qingshi_village", "realm": "qi_refining"})
	Folk.invite(GameState.player, npc.id, GameClock.total_days)
	hud.call("_refresh")
	var chip: Control = hud.get("_companion_chip")
	assert_true(chip.visible)
	assert_true((hud.get("_companion_label") as Label).text.contains(npc.name))
	assert_true((hud.get("_companion_portrait") as Control).visible)
	Folk.invite(GameState.player, npc.id, GameClock.total_days - 1)
	hud.call("_refresh")
	assert_false(chip.visible, "the next day the chip is gone")
	GameState.npcs.erase(npc.id)
	_done(hud)


## WU-429: the guide card keeps whole entries and never ends mid-word.
func test_cut_entries_keeps_whole_entries() -> void:
	var font := ThemeDB.fallback_font
	var entries := PackedStringArray(["> Short one.", "> Look for the Manual: Iron Fist (Sold at Merchant Sun stall near the old gate)", "> Third hint.", "> Fourth hint.", "> Fifth hint."])
	var cut := HudScript.cut_entries(entries, font, 14, 316.0, 4)
	assert_true(cut.size() <= 4 + 1)
	assert_eq(cut[cut.size() - 1], "More in the Journal (J)")
	assert_eq(cut[0], "> Short one.")
	for e in cut:
		assert_true(HudScript.wrapped_lines(e, font, 14, 316.0).size() <= 2, e)
	var long := PackedStringArray(["> " + "alpha bravo charlie delta ".repeat(8), "> " + "echo foxtrot golf hotel ".repeat(8), "> third"])
	var cut2 := HudScript.cut_entries(long, font, 14, 316.0, 3)
	assert_true(cut2[0].ends_with("…"), cut2[0])
	assert_true(HudScript.wrapped_lines(cut2[0], font, 14, 316.0).size() <= 2)
	assert_true(cut2[0].trim_suffix("…").split(" ")[-1] in ["alpha", "bravo", "charlie", "delta"], "word boundary")
	assert_eq(HudScript.cut_entries(PackedStringArray(["a", "b"]), font, 14, 316.0, 5), PackedStringArray(["a", "b"]))


## WU-579: a trimmed entry ends at a word boundary with an ellipsis, never on a bare preposition; tiny leftovers drop.
func test_cut_entries_trims_at_words_and_drops_scraps() -> void:
	var font := ThemeDB.fallback_font
	var three := PackedStringArray(["> Goal: reach the village gate before dusk falls.", "> Today: Headman Zhou has work today.", "> Headman Zhou has work today: Drive off the wolves that haunt the northern ridge and the old farm paths, then return to the headman for your reward and the gratitude of the whole village."])
	var cut := HudScript.cut_entries(three, font, 14, 316.0, 5)
	assert_true(HudScript.wrapped_lines(three[2], font, 14, 316.0).size() >= 4, "third entry wraps past the budget")
	assert_true(cut.size() >= 3, str(cut))
	var tail := cut[2]
	assert_true(tail.ends_with("…") or tail.ends_with("..."), tail)
	var last_word := tail.trim_suffix("…").trim_suffix("...").split(" ")[-1].to_lower()
	assert_false(last_word in ["off", "to", "the", "of", "a"], last_word)
	assert_true(three[2].begins_with(tail.trim_suffix("…").trim_suffix("...")), "a prefix at a word boundary")
	var scrap := PackedStringArray(["> " + "alpha bravo charlie delta echo foxtrot golf hotel india juliet ".repeat(2), "> Two words but long enough to wrap onto a second line for sure yes indeed"])
	var cut2 := HudScript.cut_entries(scrap, font, 14, 316.0, 3)
	assert_eq(cut2[cut2.size() - 1], "More in the Journal (J)")
	assert_eq(HudScript.trim_entry("> Go now", font, 14, 316.0, 1), "", "fewer than 3 words is dropped")
	assert_false(HudScript.trim_entry("> Drive off the wolves from here", font, 14, 100.0, 1).ends_with("off…"))


func test_key_bar_is_wide_enough_for_its_hints() -> void:  # GFX-065
	var hud := await _build()
	var bar: Label = hud.get("_key_bar")
	await _tree().process_frame
	assert_true(bar.get_global_rect().size.x >= bar.get_minimum_size().x - 24.0 - 1.0, "key bar text fits its box")
	assert_true(bar.get_global_rect().position.x >= 0.0, "key bar stays on screen")
	_done(hud)


## WU-507: every region name + its Qi chip, and the longest sect rank line, fit the fixed card width.
func test_status_card_text_fits_width() -> void:
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	var font := (hud.get("_region_name") as Label).get_theme_font("font")
	var width := HudScript.STATUS_TEXT_WIDTH
	for id: String in gs.data.regions:
		var name_w := font.get_string_size(Exploration.region_name(gs.data, id), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var chip_w := font.get_string_size(HudScript.region_chip_text(gs.data.regions[id].get("qi_density", 1.0)), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		assert_true(name_w + chip_w + 6.0 <= width, "%s name %.0f + chip %.0f > %.0f" % [id, name_w, chip_w, width])
	var longest := 0.0
	for sect: SectDef in gs.data.sects.values():
		for r in sect.ranks.size():
			var line := HudScript.alignment_line("Righteous Hero", "%s, %s" % [sect.name, sect.rank_name(r)])
			longest = maxf(longest, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x)
	assert_true(longest <= width or (hud.get("_status") as Label).text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS, "longest sect line %.0f" % longest)
	assert_eq(HudScript.region_chip_text(1.8), "Qi x1.8")
	assert_true(HudScript.region_chip_color(1.8).g > HudScript.region_chip_color(1.0).g)
	_done(hud)


## WU-516: every region name either fits its label whole or ends with an ellipsis, never a cut word.
func test_region_name_fits_or_ellipsis() -> void:
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	var label: Label = hud.get("_region_name")
	var font: Font = label.get_theme_font("font")
	for id: String in gs.data.regions.keys():
		gs.current_region = id
		hud.call("_refresh")
		await _tree().process_frame
		await _tree().process_frame
		var full: String = label.text
		var need := font.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		if need <= label.size.x:
			assert_true(label.get_combined_minimum_size().x >= need - 1.0, id + " name keeps its width")
		else:
			assert_true(label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS, id + " trims with an ellipsis")
	_done(hud)


# WU-580
func test_goal_row_trims_with_an_ellipsis_at_card_width() -> void:
	var font := ThemeDB.fallback_font
	var long := "Goal: See Elder Mo in Qingshi (opens at Core Disciple rank, then wait for the new moon and the elders to gather in the great hall)"
	var fit: String = HudScript.fit_goal(long, font)
	assert_true(HudScript.wrapped_lines(fit, font, 14, HudScript.GOAL_W).size() <= 2, fit)
	assert_true(fit.ends_with("…") or fit.ends_with("..."), fit)
	assert_eq(HudScript.fit_goal("Goal: Reach the 2nd layer", font), "Goal: Reach the 2nd layer")


func test_icon_row_trims_at_icon_adjusted_width() -> void:
	var font := ThemeDB.fallback_font
	var t: String = HudScript.trim_entry("Ask Elder Mo in Qingshi Village where the sect opens its gates", font, 14, HudScript.HINT_W, 1)
	assert_true(t.ends_with("…") or t.ends_with("..."), t)
	assert_false(t.trim_suffix("…").strip_edges().ends_with("where"), t)


func test_stick_released_only_for_right_y_in_dead_zone() -> void:
	var cc: GDScript = load("res://src/ui/character_creation.gd")
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_LEFT_X
	e.axis_value = 0.0
	assert_false(cc.stick_released(e), "left stick drift must not re-arm")
	e.axis = JOY_AXIS_RIGHT_Y
	e.axis_value = 0.9
	assert_false(cc.stick_released(e))
	e.axis_value = 0.1
	assert_true(cc.stick_released(e))



## WU-626: the goal row keeps the whole goal when its two rows hold it: no "…" unless the full text needs a 3rd row.
func _goal_row_for(gs: Node, c: CharacterData) -> Array:
	var clock: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameClock")
	var font := ThemeDB.fallback_font
	var goal: String = HudScript.goal_text(c, gs.data, gs.world_flags, gs.clan, gs.hint_density(), gs.current_region, clock.total_days)
	var row: String = HudScript.goal_row(goal, gs.data, font)
	var compact := Guidance.compact_goal(goal, gs.data)
	return [row, HudScript.wrapped_lines(compact, font, 14, HudScript.GOAL_W).size() > 2, goal]


func test_goal_row_reads_whole_for_sect_members_and_rogues() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var cut: Array[String] = []
	var checked := 0
	for region in ["qingshi_village", "withered_bone_marsh", "myriad_peaks_ridge", "azure_peak", "fallen_star_market", "misty_forest"]:
		var c := CharacterFactory.create("Newcomer", gs.data, seeded_rng(7))
		gs.start_session(c)
		gs.current_region = region
		var res := _goal_row_for(gs, c)
		checked += 1
		if String(res[0]).ends_with("…") and not bool(res[1]):
			cut.append("rogue %s: %s" % [region, res[2]])
		gs.end_session()
	for sect_id: String in ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]:
		if not gs.data.sects.has(sect_id):
			continue
		for stage in ["unreported", "reported", "trial_ready"]:
			var c := CharacterFactory.create("Newcomer", gs.data, seeded_rng(7))
			gs.start_session(c)
			c.alignment = 0
			c.realm_index = maxi(c.realm_index, 1)
			Sects.join(c, gs.data, sect_id)  # not gs.join_sect: no join card queued for a HUD
			gs.current_region = Sects.home_region(gs.data, sect_id)
			if stage != "unreported":
				c.sect["reported"] = true
			if stage == "trial_ready":
				Sects.add_contribution(c, gs.data, int((gs.data.sects[sect_id] as SectDef).ranks[1].get("contribution", 0)))
			var res := _goal_row_for(gs, c)
			checked += 1
			if String(res[0]).ends_with("…") and not bool(res[1]):
				cut.append("%s %s: %s" % [sect_id, stage, res[2]])
			gs.end_session()
	assert_true(checked >= 9, "walked the goals")
	assert_eq(cut.size(), 0, "cut although two rows hold it: " + " | ".join(cut))


func test_goal_row_keeps_a_goal_two_rows_hold() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var font := ThemeDB.fallback_font
	var line := "Goal: Report at the Azure Cloud Hall: new disciples register"
	var row: String = HudScript.goal_row(line, gs.data, font)
	assert_eq(row, line)


## WU-689: a season line squeezed to two lines keeps its place and never ends mid-phrase.
func test_shorten_season_line_keeps_the_place() -> void:
	var font := ThemeDB.fallback_font
	var fits := "Season task (0/1 this summer): Catch a bass at the pond"
	assert_eq(HudScript.shorten_season_line(fits, font, 14, 300.0, 2), fits)
	var lotus := "Season task (0/3 this summer): Land a Lotus Bass from the forest pond"
	assert_eq(HudScript.shorten_season_line(lotus, font, 14, 300.0, 2), lotus, "fits two lines")
	var tight := HudScript.shorten_season_line(lotus, font, 14, 300.0, 1)
	assert_true(tight.contains("forest pond"), tight)
	assert_false(tight.contains("this summer"), tight)
	var pays := "Season task (0/3 this summer): Land a Lotus Bass from the forest pond (set pays 120 stones)"
	var s2 := HudScript.shorten_season_line(pays, font, 14, 230.0, 2)
	assert_true(s2.contains("forest pond") and not s2.contains("set pays"), s2)
	var s3 := HudScript.shorten_season_line("Season task (0/3 this summer): Land a Lotus Bass and then another large one from the forest pond (4 days' travel)", font, 14, 300.0, 2)
	assert_true(s3.contains("forest pond") and s3.ends_with("(4 days' travel)"), s3)


## WU-691: the cut text never ends on an article ("Land a... from the village pond").
func test_shorten_season_line_never_ends_on_an_article() -> void:
	var font := ThemeDB.fallback_font
	var t := "Season task (0/3): Land a Peach-Blossom Bream from the village pond at Village Pond Jetty (0/1)"
	for w in [200.0, 240.0, 280.0, 320.0]:
		var s := HudScript.shorten_season_line(t, font, 14, w, 2)
		assert_false(s.contains(" a..."), s)
		assert_false(s.contains(" the..."), s)


## WU-692: the season line the card really gets (short hints, cap, cut) keeps its place, two lines at most, no dangling preposition.
func test_real_card_season_line_keeps_its_place() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var font := ThemeDB.fallback_font
	for day in [92, 182]:  # summer, autumn
		var c := CharacterFactory.create("Seasonal", gs.data, RandomNumberGenerator.new())
		gs.start_session(c)
		c.home_region = "qingshi_village"
		gs.current_region = "qingshi_village"
		var lines := Guidance.hints(c, gs.data, 1.0, 12, gs.npcs, gs.world_flags, "qingshi_village", day, gs.npc_favor, false)
		var found := false
		for l in lines:
			if not l.begins_with("Season task"):
				continue
			found = true
			var tagged := Guidance.tag_season_line(l, c, gs.data, day)
			var shown := HudScript.cut_entries(PackedStringArray([HudScript.cap_hint(tagged)]), font, 14, HudScript.HINT_W, 5)[0]
			assert_true(HudScript.wrapped_lines(shown, font, 14, HudScript.HINT_W).size() <= 2, shown)
			for bad in [" from", " at", " in"]:
				assert_false(shown.ends_with(bad), shown)
			assert_true(shown.contains(" at ") or shown.contains(" from ") or shown.contains(" in "), "place kept: " + shown)
		assert_true(found, "a season task line on day %d" % day)
		gs.end_session()


## PERF-038: the injuries line is built on first injury, sits right after the bottleneck line, and refresh before then is safe.
func test_injuries_line_builds_lazily_in_place() -> void:
	var hud := await _build()
	assert_true(hud.get("_injuries") == null, "no injuries, no label yet")
	hud.call("_refresh")  # must not crash with the row unbuilt
	var p: CharacterData = GameState.player
	p.injuries["torn_shoulder"] = 5
	hud.call("_refresh")
	var lbl: Label = hud.get("_injuries")
	assert_true(lbl != null and lbl.visible and lbl.text.begins_with("Injured:"))
	assert_eq(lbl.get_index(), (hud.get("_bottleneck") as Label).get_index() + 1)
	p.injuries.clear()
	hud.call("_refresh")
	assert_false(lbl.visible)
	_done(hud)


## WU-739: the sect report goal reads whole on the card's two lines.
func test_goal_row_keeps_the_report_goal_whole() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var font := ThemeDB.fallback_font
	for line in ["Goal: Report at the Azure Cloud Hall in Azure Cloud Sect (2d)", "Goal: Report at the Azure Cloud Hall in Azure Cloud Sect (2 days)", "Goal: Report at the Azure Cloud Hall in Azure Peak (2 days)"]:
		var row: String = HudScript.goal_row(line, gs.data, font)
		assert_false(row.contains("…") or row.contains("..."), row)
		assert_true(row.contains("Azure Cloud Hall"), row)
	var three := "Goal: " + "wander through the endless misty forest and gather every rare herb you can find there ".repeat(3)
	var cut: String = HudScript.fit_goal(three, font)
	assert_true(cut.ends_with("…") or cut.ends_with("..."), cut)
	assert_true(HudScript.wrapped_lines(cut, font, 14, HudScript.GOAL_W).size() <= 2, cut)


func test_goal_row_report_goal_drops_tail_and_doubled_days() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var line := "Goal: Report at the Azure Cloud Hall in Azure Peak (10d): new disciples get their issue there. (10 days)"
	var compact := Guidance.compact_goal(line, gs.data)
	assert_true(compact.contains("Azure Cloud Hall") and not compact.contains("new disciples") and not compact.contains("(10d)"), compact)
	assert_true(compact.ends_with("10d"), compact)


## WU-767: a rank-1 member's goal line (with SIM-249's tier mission note and the SIM-168 board name) fits the card's
## 2 rows, Azure and Blood Lotus, in the hall's region and away from it, with every tier mission's note.
func test_rank1_goal_line_fits_two_rows() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var font := ThemeDB.fallback_font
	var checked := 0
	var bad: Array[String] = []
	for sect_id: String in ["azure_cloud_sect", "blood_lotus_sect"]:
		for region in [Sects.home_region(gs.data, sect_id), "qingshi_village"]:
			var c := CharacterFactory.create("Newcomer", gs.data, seeded_rng(7))
			gs.start_session(c)
			c.realm_index = 1
			c.stage = 6
			Sects.join(c, gs.data, sect_id)
			c.sect["reported"] = true
			c.sect["rank"] = 1
			var head := "Finish a mission for %s" % SeasonTasks.a_or_an((gs.data.sects[sect_id] as SectDef).rank_name(1))
			var goal := "Goal: " + Guidance._mission_goal_text(c, gs.data, String(region), head + Guidance.rank_tier_mission_note(c, gs.data))
			var row: String = HudScript.goal_row(goal, gs.data, font)
			print("WU767 ", sect_id, " ", region, " | ", goal, " => ", row)
			if not row.contains(": ") or HudScript.wrapped_lines(row, font, 14, HudScript.GOAL_W).size() > 2:
				bad.append(row)
			checked += 1
			gs.end_session()
	assert_eq(checked, 4)
	assert_eq(bad.size(), 0, "cut or note lost: " + " | ".join(bad))
	assert_eq(Guidance.drop_mission_board("Goal: Finish a mission for an Inner Disciple at the Azure Hall mission board in Azure Peak (2d): Clear the Path"), "Goal: Finish a mission for an Inner Disciple: Clear the Path")
	assert_eq(Guidance.drop_mission_board("Goal: Report at the Azure Cloud Hall"), "Goal: Report at the Azure Cloud Hall")
