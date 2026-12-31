extends TestCase
## JournalScreen (WU-007): renders Guidance.journal, opens from the HUD key and the pause menu.


func test_format_groups_by_section() -> void:
	var text := JournalScreen.format_entries([
		{"section": "Next steps", "text": "Do a thing [now]"},
		{"section": "Next steps", "text": "Another"},
		{"section": "Sect", "text": "Duty"},
	])
	assert_eq(text.count("Next steps"), 1)
	assert_true(text.contains("Sect"))
	assert_true(text.contains("[lb]now]"), "brackets are escaped")


func test_hud_registers_journal_key_and_pause_entry() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await root.get_tree().process_frame
	assert_true(InputMap.has_action("toggle_journal"))
	var journal: JournalScreen = hud.get("_screens").get("toggle_journal")
	assert_true(journal is JournalScreen)
	hud.call("_open_journal")
	assert_true(journal.visible)
	assert_false((hud.get("_pause_menu") as Control).visible)
	journal.set_page("journal")  # PERF-037: built on first show
	assert_true(journal._text.get_parsed_text().contains("Breakthrough"))
	journal.close()
	hud.queue_free()


func test_format_entries_colors_by_tone() -> void:
	var text := JournalScreen.format_entries([
		{"section": "S", "text": "Urgent", "tone": "warning"},
		{"section": "S", "text": "Waiting", "tone": "dim"},
		{"section": "S", "text": "Plain", "tone": "normal"},
	])
	var lines := text.split("\n")
	assert_true(lines[1].contains("[color=#e8a04a]"))
	assert_true(lines[2].contains("[color=#999999]"))
	assert_false(lines[3].contains("[color"))


func test_cards_one_per_section_with_goal_boxes() -> void:
	var j := JournalScreen.new()
	j._build_cards([
		{"section": "First goals", "text": "[x] Meditate"},
		{"section": "First goals", "text": "[ ] Gather herbs"},
		{"section": "Next steps", "text": "Rest"},
	])
	assert_eq(j._cards.get_child_count(), 2)
	assert_eq(String(j._cards.get_child(0).get_meta("title")), "First goals")
	assert_eq(JournalScreen.parse_goal("[x] A"), {"done": true, "text": "A"})
	assert_true(JournalScreen.parse_goal("Plain").is_empty())
	var first: Node = j._cards.get_child(0).get_child(0)
	assert_true(first.get_child(1).get_child(0) is JournalScreen.CheckBox_pixel, "goal row has a pixel box")
	j.free()


## WU-605: the Sect tab exists for a member only; the page names the rank and the next rank's needs.
func test_sect_tab_for_members_only() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await root.get_tree().process_frame
	var journal: JournalScreen = hud.get("_screens").get("toggle_journal")
	journal.open()
	assert_false((journal._tabs.get_node("Tab_sect") as Button).visible, "rogues never see the tab")
	journal.close()
	gs.player.alignment = 0
	gs.player.realm_index = maxi(gs.player.realm_index, 1)
	gs.join_sect("azure_cloud_sect")
	(hud.get("_pending_moments") as Array).clear()
	(hud.get("_sect_card") as Control).close()
	journal.open()
	assert_true((journal._tabs.get_node("Tab_sect") as Button).visible)
	journal.set_page("sect")
	assert_true(journal._sect.visible)
	var def: SectDef = gs.data.sects["azure_cloud_sect"]
	var ladder := Sects.ladder(gs.player, gs.data)
	var texts := PackedStringArray()
	for n in journal._sect.find_children("*", "Label", true, false):
		texts.append((n as Label).text)
	var all := "\n".join(texts)
	assert_true(all.contains(def.rank_name(int(gs.player.sect["rank"]))))
	for r: Dictionary in ladder:
		if not bool(r["reached"]) and not (r["needs"] as PackedStringArray).is_empty():
			assert_true(all.contains(String((r["needs"] as PackedStringArray)[0])), "next rank's needs shown")
			break
	journal.close()
	hud.queue_free()


## WU-610: rank progress, treasury costs and ready missions on the Sect page (pure helpers + page).
func test_sect_page_progress() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	gs.player.alignment = 0
	gs.player.realm_index = maxi(gs.player.realm_index, 1)
	gs.join_sect("azure_cloud_sect")
	var prog := Sects.rank_progress(gs.player, gs.data)
	assert_false(prog.is_empty())
	assert_true(JournalScreen.rank_progress_text(prog).contains(" / "))
	var rows := Sects.treasury_rows(gs.player, gs.data)
	assert_false(rows.is_empty())
	assert_true(String(rows[0]["text"]).ends_with(")"))
	gs.player.sect["contribution"] = 100000
	var shop := Sects.shop_items(gs.player, gs.data)
	var after := Sects.treasury_rows(gs.player, gs.data)
	for i in after.size():
		var open := int(shop[i].get("min_rank", 0)) <= int(gs.player.sect["rank"])
		assert_eq(bool(after[i]["affordable"]), open, "rich: affordable exactly when the rank allows")
	assert_true(Sects.ready_mission_names(gs.player, gs.data, {}, 2).size() <= 2)
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await root.get_tree().process_frame
	var journal: JournalScreen = hud.get("_screens").get("toggle_journal")
	journal.open()
	journal.set_page("sect")
	assert_true(journal._sect.find_child("RankBar", true, false) != null)
	assert_true(journal._sect.find_child("SectTreasury", true, false) != null)
	hud.queue_free()


## WU-613: the tab focus follows the page, the treasury is one block (affordable first) and no "within reach" duplicate.
func test_sect_page_tidy() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	gs.player.alignment = 0
	gs.player.realm_index = maxi(gs.player.realm_index, 1)
	gs.join_sect("azure_cloud_sect")
	var journal := JournalScreen.new()
	root.add_child(journal)
	journal.open()
	await root.get_tree().process_frame
	journal.set_page("sect")
	await root.get_tree().process_frame
	assert_true(root.get_viewport().gui_get_focus_owner() == journal._tabs.get_node("Tab_sect"), "focus follows to the Sect tab")
	journal.set_page("journal")
	assert_true(root.get_viewport().gui_get_focus_owner() == journal._tabs.get_node("Tab_journal"), "and to every other tab")
	var rows: Array[Dictionary] = [{"text": "a (9)", "affordable": false}, {"text": "b (1)", "affordable": true}, {"text": "c (2)", "affordable": true}]
	var ordered := JournalScreen.treasury_order(rows)
	assert_eq(String(ordered[0]["text"]), "b (1)")
	assert_eq(String(ordered[2]["text"]), "a (9)")
	var lines := JournalScreen.month_lines(Sects.month_status(gs.player, gs.data, GameClock.total_days, gs.world_flags))
	for l in lines:
		assert_false(l.begins_with("Treasury"), "the treasury lives in one block")
	assert_eq(journal._sect.find_children("SectTreasury", "", true, false).size(), 1 if not Sects.treasury_rows(gs.player, gs.data).is_empty() else 0)
	journal.free()


func test_month_lines_show_contest_line() -> void:
	var lines := JournalScreen.month_lines({"duty": 0, "stipend": {}, "lecture": "", "contest": "Contest: month 3 (in 10 days)"})
	assert_true("Contest: month 3 (in 10 days)" in lines)
	assert_false("Contest" in "".join(JournalScreen.month_lines({"duty": 0, "stipend": {}})))


## WU-618: the rank goals show on the Sect page for rank 1, not rank 0 or rogues.
func test_sect_goal_rows_by_rank() -> void:
	var d := GameData.load_from_dir()
	var c := CharacterFactory.create("Goals", d, seeded_rng(3))
	c.realm_index = 1
	c.alignment = 50
	assert_true(JournalScreen.sect_goal_rows(c, d, {}).is_empty())
	Sects.join(c, d, "azure_cloud_sect")
	assert_true(JournalScreen.sect_goal_rows(c, d, {}).is_empty())
	c.sect["rank"] = 1
	var rows := JournalScreen.sect_goal_rows(c, d, {})
	assert_false(rows.is_empty())
	assert_eq(JournalScreen.sect_goals_heading(c, d), "Rise to %s" % d.sects["azure_cloud_sect"].rank_name(2))


## WU-622: the blocker line formats buckets in a fixed order and hides when empty.
func test_blockers_text() -> void:
	assert_eq(JournalScreen.blockers_text({}), "")
	assert_eq(JournalScreen.blockers_text({"blockers": {"items": 5, "rank": 9}}), "9 need a higher rank, 5 need items")


## WU-622: mission_blockers buckets every not-ready mission once; ready + blocked = total.
func test_mission_blockers_buckets() -> void:
	var d := GameData.load_from_dir()
	var c := CharacterFactory.create("Blocked", d, seeded_rng(5))
	assert_true(Sects.mission_blockers(c, d, {}).is_empty(), "rogues have none")
	c.realm_index = 1
	c.alignment = 50
	Sects.join(c, d, "azure_cloud_sect")
	var st := Sects.month_status(c, d, 0, {})
	var blocked := 0
	for k: String in st["blockers"]:
		blocked += int(st["blockers"][k])
	assert_eq(int(st["missions_ready"]) + blocked, int(st["missions_total"]))
	c.sect["rank"] = 0
	assert_true(int(Sects.mission_blockers(c, d, {}).get("rank", 0)) > 0 or int(st["missions_total"]) == int(st["missions_ready"]), "rank-0 sees rank-gated missions")


## WU-622: a met duty line is flagged met by progress >= duty (text unchanged).
func test_duty_line_text() -> void:
	var lines := JournalScreen.month_lines({"duty": 30, "progress": 12, "days_left": 9, "stipend": {}})
	assert_eq(lines[0], "Duty: 12 / 30 contribution, 9 days left")


## GFX-257: goal rows draw a tick box with the done state; the contribution row hides under the rank bar.
func test_goal_box_row_and_no_duplicate_contribution() -> void:
	var done_row := JournalScreen.goal_box_row(true, "Done thing")
	var open_row := JournalScreen.goal_box_row(false, "Open thing")
	assert_true(done_row.get_node("GoalBox").done)
	assert_false(open_row.get_node("GoalBox").done)
	done_row.free()
	open_row.free()
	var d := GameData.load_from_dir()
	var c := CharacterFactory.create("Ticks", d, seeded_rng(3))
	c.realm_index = 1
	c.alignment = 50
	Sects.join(c, d, "azure_cloud_sect")
	c.sect["rank"] = 1
	for g: Dictionary in JournalScreen.sect_goal_rows(c, d, {}):
		assert_true(String(g.get("key", "")) != "contribution")


## WU-627: the contest record line is absent before the first contest and present after.
func test_contest_record_line() -> void:
	var d := GameData.load_from_dir()
	var c := CharacterFactory.create("Rec", d, seeded_rng(5))
	c.realm_index = 1
	Sects.join(c, d, "azure_cloud_sect")
	assert_eq(Sects.contest_record_line(c, d), "")
	Sects.record_contest(c, d, 2, 3, 100)
	var line := Sects.contest_record_line(c, d)
	assert_true(line.begins_with("Contest record: best round 2"), line)
	assert_false(line.contains("champion"))
	Sects.record_contest(c, d, 3, 3, 100)
	assert_true(Sects.contest_record_line(c, d).ends_with("champion 1 time"))
	assert_true("Contest record: x" in JournalScreen.month_lines({"duty": 0, "stipend": {}, "contest_record": "Contest record: x"}))


## SECT-051: the Sect page shows the trial preview row under the goals only while the odds are poor.
func test_sect_page_trial_preview_row() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	gs.player.alignment = 0
	gs.player.realm_index = maxi(gs.player.realm_index, 1)
	gs.join_sect("azure_cloud_sect")
	gs.player.sect["rank"] = 1
	for k: String in gs.player.attributes:
		gs.player.attributes[k] = 1
	gs.player.techniques = {}
	var sect: SectDef = gs.data.sects["azure_cloud_sect"]
	var need := int(sect.ranks[2].get("contribution", 0))
	gs.player.sect["contribution"] = need / 2
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await root.get_tree().process_frame
	var journal: JournalScreen = hud.get("_screens").get("toggle_journal")
	journal.open()
	journal.set_page("sect")
	var expect := not Guidance.trial_preview(gs.player, gs.data).is_empty()
	assert_eq(journal._sect.find_child("TrialPreview", true, false) != null, expect)
	gs.player.sect["contribution"] = 0
	journal.open()
	journal.set_page("sect")
	assert_true(journal._sect.find_child("TrialPreview", true, false) == null)
	hud.queue_free()


## WU-653: a far friend's news row has a "Send congratulations" button; a friend here keeps the plain text.
func test_far_friend_news_row_has_send_button() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	FolkNews.queue_own(gs.player, gs.data, {"xiao_ling": 50}, gs.npcs["xiao_ling"], "qi_start", "Qi Refining", GameClock.total_days)
	gs.npc_favor["xiao_ling"] = 50
	var journal := JournalScreen.new()
	root.add_child(journal)
	await root.get_tree().process_frame
	gs.current_region = "qingshi_village"
	journal.open()
	journal.set_page("journal")
	assert_true(journal.find_child("Send_xiao_ling", true, false) == null, "friend is here: congratulate in person")
	gs.current_region = "withered_bone_marsh"
	journal.open()
	journal.set_page("journal")
	var btn := journal.find_child("Send_xiao_ling", true, false) as Button
	assert_true(btn != null, "far friend gets a button")
	btn.pressed.emit()
	assert_false(gs.player.friend_news.has("xiao_ling"), "the note was sent")
	assert_true(journal.find_child("Send_xiao_ling", true, false) == null, "row removed")
	journal.queue_free()


## WU-660: focusing a row's button scrolls the whole row (every line) into view, not only the button.
func test_focused_row_is_fully_visible() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	FolkNews.queue_own(gs.player, gs.data, {"xiao_ling": 50}, gs.npcs["xiao_ling"], "qi_start", "Qi Refining", GameClock.total_days)
	gs.npc_favor["xiao_ling"] = 50
	gs.current_region = "withered_bone_marsh"
	var journal := JournalScreen.new()
	root.add_child(journal)
	await root.get_tree().process_frame
	journal.open()
	journal.set_page("journal")
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(10, 1500)
	journal._cards.add_child(pad)
	journal._cards.move_child(pad, 0)
	for _i in 3:
		await root.get_tree().process_frame
	var btn := journal.find_child("Send_xiao_ling", true, false) as Button
	assert_true(btn != null)
	journal._scroll.scroll_vertical = 0
	journal.show_row(btn)
	for _i in 3:
		await root.get_tree().process_frame
	var row := btn.get_parent() as Control
	var top := row.global_position.y - journal._scroll.global_position.y
	assert_true(top >= -1.0, "row top in view")
	assert_true(top + row.size.y <= journal._scroll.size.y + 1.0, "row bottom in view")
	assert_true(journal._scroll.scroll_vertical > 0)
	journal.queue_free()


func test_pages_build_lazily_and_focus_lands() -> void:  # PERF-037
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	var j := JournalScreen.new()
	root.add_child(j)
	j.open()
	assert_true(j._built.get("today", false))
	assert_false(j._built.get("journal", false), "journal page not built on open")
	assert_eq(j._cards.get_child_count(), 0)
	j.refresh_nothing_built_is_safe()
	for page: String in JournalScreen.PAGES:
		if page == "sect" and not (j._tabs.get_node("Tab_sect") as Button).visible:
			continue
		j.set_page(page)
		assert_true(j._built.get(page, false), page)
	assert_true(j._cards.get_child_count() > 0)
	assert_true(j._today.get_child_count() > 0)
	await root.get_tree().process_frame
	await root.get_tree().process_frame
	assert_true(root.get_viewport().gui_get_focus_owner() is Button, "focus lands on a tab")
	j.open()
	assert_false(j._built.get("journal", false), "reopen resets")
	j.queue_free()


## WU-793: season rows built through GameState carry their kind, so catch/gather/hunt get three different icons.
func test_season_rows_from_game_state_have_distinct_icons() -> void:
	var c := new_character()
	var root := (Engine.get_main_loop() as SceneTree).root
	root.get_node("GameState").start_session(c)
	var tasks: Array[Dictionary] = GameState.season_tasks()
	var by_kind := {}
	for t in tasks:
		assert_true(String(t.get("kind", "")) != "", "task has a kind: %s" % t.get("text", ""))
		by_kind[String(t["kind"])] = JournalScreen.season_row_icon(t)
	var seen := []
	for k in by_kind:
		assert_false(seen.has(by_kind[k]), "icon for %s is its own texture" % k)
		seen.append(by_kind[k])


func _foes_journal() -> Array:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await root.get_tree().process_frame
	return [gs, hud.get("_screens").get("toggle_journal"), hud]


func test_foes_page_rows_counts_and_realm_headers() -> void:
	var g: Array = await _foes_journal()
	var gs: Node = g[0]
	var journal: JournalScreen = g[1]
	gs.player.wins_by_foe = {"wild_boar": 3}
	gs.player.losses_by_foe = {"mist_wolf": 1, "not_an_enemy": 2}
	var rows := JournalScreen.foe_rows(gs.player, gs.data)
	assert_eq(rows.size(), 2, "unknown ids are skipped")
	assert_eq(String(rows[0]["id"]), "mist_wolf", "newest realm first")
	journal.open()
	journal.set_page("foes")
	assert_true(journal._foes.visible)
	assert_true(journal.get_viewport().gui_get_focus_owner() is Button and journal._foes.is_ancestor_of(journal.get_viewport().gui_get_focus_owner()), "first row has focus")
	var boar := journal._foes.get_node("Foe_wild_boar") as Button
	await _wait_odds(journal)
	assert_true(String(boar.get_meta("line1")).contains("won 3, lost 0"))
	assert_true(String(boar.get_meta("line2")).contains("odds now"))
	var wolf := journal._foes.get_node("Foe_mist_wolf") as Button
	assert_true(String(wolf.get_meta("line1")).contains("won 0, lost 1"))
	var headers := PackedStringArray()
	for l in journal._foes.get_children():
		if l is Label:
			headers.append((l as Label).text)
	assert_eq(headers.size(), 2)
	assert_eq(headers[1], gs.data.realms[0].name)
	journal.close()
	(g[2] as Node).free()


func test_foes_page_styled_foe_clause_and_empty_state() -> void:
	var g: Array = await _foes_journal()
	var gs: Node = g[0]
	var journal: JournalScreen = g[1]
	journal.open()
	journal.set_page("foes")
	assert_true(journal._foes.get_node("FoesEmpty").text.begins_with("No foes yet."))
	journal.close()
	gs.data.enemies["wild_boar"]["style"] = "brute"
	gs.player.wins_by_foe = {"wild_boar": 1}
	journal.open()
	journal.set_page("foes")
	var boar := journal._foes.get_node("Foe_wild_boar") as Button
	await _wait_odds(journal)
	assert_true(String(boar.get_meta("line2")).contains("counters it"), String(boar.get_meta("line2")))
	gs.data.enemies["wild_boar"].erase("style")
	journal.close()
	(g[2] as Node).free()


func test_foes_page_lists_people_with_style_and_skips_removed() -> void:
	var g: Array = await _foes_journal()
	var gs: Node = g[0]
	var journal: JournalScreen = g[1]
	var npc := CharacterData.new()
	npc.id = "rival_wu"
	npc.name = "Wu Tanjian"
	npc.realm_index = 0
	npc.spiritual_roots = {"metal": 8}
	gs.npcs["rival_wu"] = npc
	gs.player.rival = "rival_wu"
	gs.player.losses_by_foe = {"rival_wu": 1, "gone_npc": 2}
	journal.open()
	journal.set_page("foes")
	assert_true(journal._foes.get_node_or_null("FoesPeople") != null, "People header")
	var row := journal._foes.get_node("Foe_rival_wu") as Button
	await _wait_odds(journal)
	assert_true(String(row.get_meta("line1")).contains("Wu Tanjian (rival)"), String(row.get_meta("line1")))
	assert_true(String(row.get_meta("line1")).contains("lost 1"))
	assert_true(String(row.get_meta("line2")).contains("odds now"), String(row.get_meta("line2")))
	assert_true(journal._foes.get_node_or_null("Foe_gone_npc") == null, "removed NPC skipped")
	journal.close()
	gs.npcs.erase("rival_wu")
	(g[2] as Node).free()


## WU-865: waits until the Foes page has rated every row.
func _wait_odds(journal: JournalScreen) -> void:
	for _i in 60:
		if journal._pending_odds.is_empty():
			break
		await (Engine.get_main_loop() as SceneTree).process_frame
	await (Engine.get_main_loop() as SceneTree).process_frame


func test_foes_page_names_show_at_once_and_odds_fill_lazily() -> void:
	var g: Array = await _foes_journal()
	var gs: Node = g[0]
	var journal: JournalScreen = g[1]
	var wins := {}
	for id: String in gs.data.enemies:
		wins[id] = 1
		if wins.size() >= 40:
			break
	gs.player.wins_by_foe = wins
	journal.open()
	journal.set_page("foes")
	var first := journal._foes.get_child(journal._foes.get_child_count() - 1)
	assert_true(first != null)
	var rows := 0
	for ch in journal._foes.get_children():
		if ch is Button:
			rows += 1
			assert_true(String(ch.get_meta("line1")).contains("won 1"), "name is there at once")
	assert_eq(rows, wins.size())
	assert_true(journal._pending_odds.size() > 0, "odds are not all rated in the opening frame")
	await _wait_odds(journal)
	assert_eq(journal._pending_odds.size(), 0)
	for ch in journal._foes.get_children():
		if ch is Button:
			assert_true(String(ch.get_meta("line2")).contains("odds now"))
	journal.close()
	(g[2] as Node).free()
