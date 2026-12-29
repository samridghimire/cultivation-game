extends TestCase
## UI-006: the HUD warns when lifespan runs low and when a breakthrough is due.

const HUD := preload("res://src/ui/hud.gd")


func test_lifespan_category_thresholds() -> void:
	assert_eq(HUD.lifespan_category(50, 80), "")
	assert_eq(HUD.lifespan_category(12, 80), "warning")
	assert_eq(HUD.lifespan_category(4, 80), "danger")
	assert_eq(HUD.lifespan_category(3, 1000), "danger", "a few years left is always urgent")
	assert_eq(HUD.lifespan_category(100, 1000), "warning")
	assert_eq(HUD.lifespan_category(0, 0), "danger")


func test_bottleneck_hint_only_at_bottleneck() -> void:
	var d := data()
	var c := new_character()
	assert_eq(HUD.bottleneck_hint(c, d), "")
	var realm: RealmDef = d.realms[c.realm_index]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	assert_true(Cultivation.can_attempt_breakthrough(c, d))
	var hint: String = HUD.bottleneck_hint(c, d)
	assert_true(hint.begins_with("Bottleneck!"), hint)
	assert_true(hint.contains("%d%%" % int(Cultivation.breakthrough_chance(c, d) * 100)), hint)
	c.realm_index = d.realms.size() - 1
	realm = d.realms[c.realm_index]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	assert_eq(HUD.bottleneck_hint(c, d), "You stand at the peak of the known realms.")


## WU-014: the HUD hint panel follows the "hud_hints" setting.
func test_hud_hint_panel_follows_setting() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs: Node = tree.root.get_node("GameState")
	var st: Node = tree.root.get_node("Settings")
	var old: Variant = st.get_value("hud_hints")
	gs.start_session(new_character())
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	tree.root.add_child(hud)
	await tree.process_frame
	var hint: Label = hud.get("_hint")
	st.set_value("hud_hints", 0)
	assert_false(hint.visible, "0 hides the panel")
	st.set_value("hud_hints", 1)
	assert_true(hint.visible)
	assert_eq(hint.text.split("\n").size(), 1)
	st.set_value("hud_hints", 3)
	var lines := hint.text.split("\n").size()
	assert_true(lines >= 2 and lines <= 3, "up to three lines, got %d" % lines)
	st.set_value("hud_hints", old)
	hud.queue_free()
	gs.end_session()


## WU-028: the status panel and log hide behind modals, not behind the time-skip overlay.
func test_hud_panels_hide_behind_modals() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs: Node = tree.root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	tree.root.add_child(hud)
	await tree.process_frame
	var status: Control = hud.get("_status_panel")
	var log_panel: Control = hud.get("_log_panel")
	assert_true(status.visible and log_panel.visible)
	var screens: Dictionary = hud.get("_screens")
	var inv: Control = screens["toggle_inventory"]
	inv.open()
	hud.call("_update_modal")
	assert_false(status.visible, "status panel hidden behind the inventory")
	assert_false(log_panel.visible, "log hidden behind the inventory")
	inv.close()
	hud.call("_update_modal")
	assert_true(status.visible and log_panel.visible)
	var skip: Control = hud.get("_time_skip")
	skip.visible = true
	hud.call("_update_modal")
	assert_true(status.visible and not log_panel.visible, "time-skip overlay keeps the status card but hides the log (WU-844)")
	skip.visible = false
	hud.queue_free()


## WU-041: a dim line under the qi bar says how long until the next layer.
func test_hud_next_layer_label() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs: Node = tree.root.get_node("GameState")
	var c := new_character()
	gs.start_session(c)
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	tree.root.add_child(hud)
	await tree.process_frame
	var label: Label = hud.get("_region_extra")
	var days: int = gs.days_to_next_stage(gs.region_qi_density())
	assert_true(days > 0 and days <= 3650)
	assert_true(label.text.contains("~%d " % days), "shows %d days, got '%s'" % [days, label.text])
	c.qi = Cultivation.qi_required(c, gs.data) - 0.0
	c.stage = gs.data.realms[c.realm_index].stage_names.size() - 1
	c.qi = Cultivation.qi_required(c, gs.data)
	assert_true(Cultivation.is_at_bottleneck(c, gs.data))
	assert_eq(HUD.next_layer_text(-1, c, gs.data), "")
	assert_eq(HUD.next_layer_text(5, c, gs.data), "", "hidden at the bottleneck")
	hud.queue_free()
	gs.end_session()


## WU-044: the goal line on the HUD.
func test_goal_text() -> void:
	var d := data()
	var c := new_character()
	var first: Array[Dictionary] = Guidance.first_goals(c, d, {})
	assert_eq(HUD.goal_text(c, d, {}, null, 1.0), "Goal: " + str(first[0]["text"]))
	c.realm_index = 2
	# WU-191: with a realm ladder active, the Goal line is its first unfinished row.
	var found := false
	for ri in range(2, d.realms.size()):
		var cc := new_character()
		cc.realm_index = ri
		var ladder: Array[Dictionary] = Guidance.active_goal_ladder(cc, d, {}, null)
		for row in ladder:
			if not row["done"]:
				assert_eq(HUD.goal_text(cc, d, {}, null, 1.0), "Goal: " + str(row["text"]))
				found = true
				break
	assert_true(found, "some realm has an unfinished ladder row")
	var top := new_character()
	top.realm_index = d.realms.size() - 1
	if Guidance.active_goal_ladder(top, d, {}, null).is_empty():
		var tl := Guidance.goals(top, d, {}, null, 1.0)
		assert_eq(HUD.goal_text(top, d, {}, null, 1.0), "Goal: " + tl[0] if not tl.is_empty() else "")


## WU-379: the HUD Goal line passes the region and day through to Guidance.goals (faster-spot clause etc.).
func test_goal_text_region_aware() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	var flags := {}
	var expected := ""
	var ladder_open := false
	for row in Guidance.active_goal_ladder(c, d, flags, null):
		if not row["done"]:
			ladder_open = true
	if not ladder_open:
		var lines := Guidance.goals(c, d, flags, null, 1.0, "qingshi_village", 100)
		expected = "Goal: " + lines[0] if not lines.is_empty() else ""
	var got := HUD.goal_text(c, d, flags, null, 1.0, "qingshi_village", 100)
	if not ladder_open:
		assert_eq(got, expected)
	# Defaults keep the old behaviour.
	assert_eq(HUD.goal_text(c, d, flags, null, 1.0), HUD.goal_text(c, d, flags, null, 1.0, "", -1))


## QA-172: the HUD Goal line carries GUIDE-168's faster-spot clause only when given the region and day.
func test_goal_text_faster_spot_clause() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.stage = 1
	# Finish the Foundation ladder so the realm goal (not an open ladder row) is the Goal line.
	c.sect = {"id": "azure_cloud_sect", "rank": 2, "contribution": 0, "spent": 0}
	c.techniques = {"stone_skin": {"level": 1, "xp": 0.0}}
	c.equipment["armor"] = "cloth_robe"
	c.abode = "cave"
	c.body_stage = 1
	var flags := {Guidance.beat_realm_flag("foundation_establishment"): true}
	for row in Guidance.active_goal_ladder(c, d, flags, null):
		assert_true(row["done"], str(row["text"]))
	var with_region := HUD.goal_text(c, d, flags, null, 1.0, "qingshi_village", 100)
	assert_true(with_region.contains("Azure Peak"), with_region)
	assert_false(HUD.goal_text(c, d, flags, null, 1.0).contains("Azure Peak"))


## QA-195 (GOAL-011): a Foundation Early character with the ladder done is told to reach Middle, then the great beast.
func test_goal_text_foundation_middle_then_great_beast() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 2, "contribution": 0, "spent": 0}
	c.techniques = {"basic_breathing": {"level": 1}, "iron_fist": {"level": 1, "xp": 0.0}, "stone_skin": {"level": 1, "xp": 0.0}}
	c.equipment["armor"] = "cloth_robe"
	c.abode = "cave"
	c.cooked_meals["x"] = 1
	for stat: String in ["fights_won", "foraged", "harvests"]:
		LifeStats.add(c, stat)
	c.body_stage = 1
	var flags := {Guidance.beat_realm_flag("foundation_establishment"): true, Guidance.ELDER_MO_FLAG: true}
	assert_true(HUD.goal_text(c, d, flags, null, 1.0, "qingshi_village", 100).begins_with("Goal: Reach Foundation Establishment Middle"))
	c.stage = 1
	var after := HUD.goal_text(c, d, flags, null, 1.0, "qingshi_village", 100)
	assert_true(after.begins_with("Goal: Beat a great beast of your realm: "), after)


## WU-192: the arrival banner subtitle names the region's renown title.
func test_arrival_subtitle() -> void:
	var d := data()
	var c := new_character()
	var region: String = d.start_region
	assert_eq(HUD.arrival_subtitle(c, d, region, 1.5, "Calm", false), "Qi x1.5 · Calm")
	assert_eq(HUD.arrival_subtitle(null, d, region, 1.0, "Calm", true), "First visit · Qi x1 · Calm")
	var tiers: Array = d.renown["tiers"]
	var t: Dictionary = tiers[1]
	c.renown[region] = int(t["min"])
	var sub: String = HUD.arrival_subtitle(c, d, region, 1.5, "Calm", false)
	assert_true(sub.ends_with("Known here: " + str(t["title"])), sub)
	sub = HUD.arrival_subtitle(c, d, region, 1.5, "Calm", true)
	assert_true(sub.begins_with("First visit · ") and sub.ends_with("Known here: " + str(t["title"])), sub)


## WU-514: the banner subtitle never says "Today in" or "Danger:"; each danger word has a colour.
func test_arrival_subtitle_is_short_and_coloured() -> void:
	var d := data()
	var c := new_character()
	for region: String in d.regions:
		var word := WorldMapScreen.danger_name(d, region)
		var sub: String = HUD.arrival_subtitle(c, d, region, 1.0, word, true)
		assert_false(sub.contains("Today in") or sub.contains("Danger:"), sub)
		assert_true(UIStyle.ARRIVAL_DANGER_COLORS.has(word), word)
	for word: String in WorldMapScreen.DANGER_NAMES:
		assert_true(UIStyle.ARRIVAL_DANGER_COLORS.has(word), word)
	assert_true(UIStyle.arrival_danger_color("Safe").g > UIStyle.arrival_danger_color("Safe").r, "safe is green")
	assert_true(UIStyle.arrival_danger_color("Deadly").r > UIStyle.arrival_danger_color("Deadly").g, "deadly is red")


## WU-082: the hunt line, the quarry note and the bounty banner.
func test_hunt_line_and_banner() -> void:
	var d := data()
	var c := new_character()
	assert_eq(HUD.hunt_line(c, d, 100), "")
	Bounties.take(c, d, "iron_back_boar_bounty", 100)
	var line: String = HUD.hunt_line(c, d, 100)
	assert_true(line.begins_with("Hunting: "), line)
	assert_true(line.contains("(60 days left)"), line)
	assert_true(HUD.hunt_line(c, d, 159).ends_with("(1 day left)"))
	assert_eq(HUD.hunt_line(c, d, 161), "")
	assert_eq(HUD.bounty_banner("Boar", 40), PackedStringArray(["Bounty claimed", "Boar: 40 spirit stones"]))


## WU-351: the HUD currency line shows spendable contribution for sect members only.
func test_currency_line() -> void:
	var c := new_character()
	c.inventory = {"spirit_stone": 1296}
	assert_eq(HUD.currency_line(c), "1296")
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 7773, "spent": 0}
	var line: String = HUD.currency_line(c)
	assert_true(line.contains("Contribution: 7773"), line)
	assert_true(line.begins_with("1296"), line)
	c.sect["spent"] = 73
	assert_true(HUD.currency_line(c).contains("Contribution: 7700"))


## WU-125: the fair-fight status line.
func test_fair_fight_line() -> void:
	assert_eq(HUD.fair_fight_line([]), "")
	var one: Array[Dictionary] = [{"text": "Sect mission: Boar (80%)", "chance": 0.8, "kind": "mission"}, {"text": "Other", "chance": 0.6, "kind": "deed"}]
	assert_eq(HUD.fair_fight_line(one), "Fair fight: Sect mission: Boar (80%)")
	var named: Array[Dictionary] = [{"text": "Sect mission: Boar Hunt (Even, 80 in 100)", "chance": 0.8, "kind": "mission", "enemy": "Boar"}]
	assert_eq(HUD.fair_fight_line(named), "Fair fight: Boar (80 in 100)")
	var here: Array[Dictionary] = [{"text": "x", "chance": 0.99, "kind": "roamer", "enemy": "Wild Boar", "short": "Wild Boar roams here"}]
	assert_eq(HUD.fair_fight_line(here), "Easy fight: Wild Boar roams here (99 in 100)")
	# SIM-187: an in-season beast says why
	var season: Array[Dictionary] = [{"text": "x", "chance": 0.92, "kind": "roamer", "enemy": "Den Wolf", "short": "Den Wolf (double den wolf pelts this winter)"}]
	assert_eq(HUD.fair_fight_line(season), "Easy fight: Den Wolf (double den wolf pelts this winter, 92 in 100)")
	var far: Array[Dictionary] = [{"text": "x", "chance": 0.99, "kind": "roamer", "enemy": "Wild Boar", "short": "Wild Boar in Withered Bone Marsh (6 days)", "days": 6}]
	assert_eq(HUD.fair_fight_line(far), "Easy fight: Wild Boar in Withered Bone Marsh (6 days, 99 in 100)")


## WU-150: the longest enemy name still fits the 316px label (percent dropped first).
func test_fair_fight_line_fits_longest_enemy() -> void:
	var font: Font = ThemeDB.fallback_font
	var longest := ""
	for id: String in data().enemies:
		var n: String = data().enemies[id].name
		if n.length() > longest.length():
			longest = n
	var e: Array[Dictionary] = [{"text": "x", "chance": 0.55, "kind": "mission", "enemy": longest}]
	var line: String = HUD.fair_fight_line(e, font, 14, 316.0)
	assert_true(line.begins_with("Fair fight: " + longest), line)
	var full := "Fair fight: %s (55 in 100)" % longest
	if HUD.wrapped_lines(full, font, 14, 316.0).size() > 2:
		assert_true(not line.ends_with("55)"), "percent dropped: " + line)
	var short: Array[Dictionary] = [{"text": "x", "chance": 0.8, "kind": "mission", "enemy": "Boar"}]
	assert_eq(HUD.fair_fight_line(short, font, 14, 316.0), "Fair fight: Boar (80 in 100)")


func test_quarry_note_only_in_the_bounty_region() -> void:
	var d := data()
	var c := new_character()
	var Site := preload("res://src/world/interactables/explore_site.gd")
	assert_eq(Site.quarry_note(c, d, "misty_forest", 100), "")
	Bounties.take(c, d, "iron_back_boar_bounty", 100)
	assert_true(Site.quarry_note(c, d, "misty_forest", 100).ends_with("trail may be found here."))
	assert_eq(Site.quarry_note(c, d, "qingshi_village", 100), "")


## WU-130: technique level-ups are reported as a diff of levels.
func test_leveled_techniques() -> void:
	var d := data()
	var c := new_character()
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	var before := {"iron_fist": 1}
	assert_eq(HUD.leveled_techniques(before, c, d).size(), 0)
	c.techniques["iron_fist"]["level"] = 2
	var out: Array[Dictionary] = HUD.leveled_techniques(before, c, d)
	assert_eq(out.size(), 1)
	assert_eq(int(out[0]["level"]), 2)
	assert_eq(HUD.leveled_techniques({}, c, d).size(), 0, "a newly learned technique is not announced")


## WU-131: newly done first goals are reported in list order.
func test_newly_done_goals() -> void:
	var goals: Array[Dictionary] = [{"text": "A", "done": true}, {"text": "B", "done": false}, {"text": "C", "done": false}]
	var before: Array[String] = ["A"]
	assert_eq(HUD.newly_done_goals(before, goals).size(), 0)
	goals[1]["done"] = true
	assert_eq(HUD.newly_done_goals(before, goals), ["B"] as Array[String])
	goals[2]["done"] = true
	assert_eq(HUD.newly_done_goals([] as Array[String], goals), ["A", "B", "C"] as Array[String])


## The last goal of a ladder is still announced, and names the ladder it completes.
func test_goals_done_banner() -> void:
	var goals: Array[Dictionary] = [{"text": "A", "done": true}, {"text": "B", "done": false}]
	assert_eq(HUD.goals_done_banner(["A"] as Array[String], goals, "first", "J"), "")
	assert_eq(HUD.goals_done_banner([] as Array[String], goals, "first", "J"), "A  Next: B")
	goals[1]["done"] = true
	assert_eq(HUD.goals_done_banner(["A"] as Array[String], goals, "first", "J"), "B  Your first goals are done; the journal (J) has more.")
	assert_eq(HUD.goals_done_banner(["A"] as Array[String], goals, "foundation", "J"), "B  Your Foundation goals are done; the journal (J) has more.")
	assert_eq(HUD.goals_done_banner(["A"] as Array[String], goals, "core", "J"), "B  Your Core Formation goals are done; the journal (J) has more.")


## WU-340: the gold "!" sits beside the Lives label while the first hint is the artifact lives line.
func test_lives_badge_follows_lives_hint() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var c := CharacterFactory.create("Wanderer", gs.data, seeded_rng(3))
	c.artifact_lives = 1
	gs.start_session(c)
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	hud.call("_refresh")
	hud.call("_set_hint_text", PackedStringArray(["Your Creation Artifact holds 1 life. Recharge it."]))
	assert_true(hud.lives_badge_visible(), "badge shows for the lives hint")
	hud.call("_set_hint_text", PackedStringArray(["Meditate to gain qi."]))
	assert_false(hud.lives_badge_visible(), "badge hidden for other hints")
	hud.free()
	gs.end_session()


## GUIDE-266: the HUD's Goal line is Guidance.hud_goal_text, for day 0, a sect member and a Foundation player.
func test_goal_text_is_hud_goal_text() -> void:
	var d := data()
	var c := new_character()
	assert_eq(HUD.goal_text(c, d, {}, null, 1.0, d.start_region, 0), "Goal: " + Guidance.hud_goal_text(c, d, {}, d.start_region, 0) + Guidance.goal_trip_note(c, d, Guidance.hud_goal_text(c, d, {}, d.start_region, 0), d.start_region))
	var m := new_character()
	m.sect = {"id": "blood_lotus_sect", "contribution": 0}
	var flags := {Guidance.ELDER_MO_FLAG: true}
	LifeStats.add(m, "fights_won", 1)
	var mt := Guidance.hud_goal_text(m, d, flags, d.start_region, 100)
	assert_true(mt != "", "a sect member has a goal")
	assert_eq(HUD.goal_text(m, d, flags, null, 1.0, d.start_region, 100), "Goal: " + mt)
	var f := new_character()
	f.realm_index = 2
	var ft := Guidance.hud_goal_text(f, d, {}, d.start_region, 100)
	assert_eq(HUD.goal_text(f, d, {}, null, 1.0, d.start_region, 100), "Goal: " + ft if ft != "" else "")


func test_easy_fight_line_stays_on_one_row() -> void:  # WU-571
	var font: Font = ThemeDB.fallback_font
	var long_line := "Easy fight: Stray Warehouse Dog (ask Foreman) · 100%"
	var out: String = HUD.one_row_fight_text(long_line, font, 14, 316.0)
	assert_eq(HUD.wrapped_lines(out, font, 14, 316.0).size(), 1, out)
	assert_eq(HUD.one_row_fight_text("Easy fight: Wild Boar (ask Zhou) · 99%", font, 14, 2000.0), "Easy fight: Wild Boar (ask Zhou) · 99%")


## SIM-212: the status card takes the recent pace when it is 10% shorter.
func test_stage_estimate_text() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := new_character()
	gs.start_session(c)
	var d: GameData = gs.data
	assert_eq(HUD.stage_estimate_text(40, -1, c, d), "~40 days to the next stage")
	assert_eq(HUD.stage_estimate_text(40, 30, c, d), "~30 days to the next stage at your pace")
	assert_eq(HUD.stage_estimate_text(40, 37, c, d), "~40 days to the next stage", "within 10%")
	assert_eq(HUD.stage_estimate_text(5000, 400, c, d), "~400 days to the next stage at your pace")
	assert_eq(HUD.stage_estimate_text(5000, 4000, c, d), "")
	assert_eq(HUD.stage_estimate_text(-1, -1, c, d), "")
	gs.end_session()


## SIM-217: the HUD's stage line says "at your pace" only when recent marks beat meditation by 10%+.
func test_hud_stage_line_uses_recent_pace() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs: Node = tree.root.get_node("GameState")
	var c := new_character()
	gs.start_session(c)
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	tree.root.add_child(hud)
	await tree.process_frame
	var label: Label = hud.get("_region_extra")
	var meditate: int = gs.days_to_next_stage(gs.region_qi_density())
	assert_true(meditate > 0)
	assert_false(label.text.contains("at your pace"), "no marks: " + label.text)
	assert_true(label.text.contains("~%d " % meditate), label.text)
	var day: int = GameClock.total_days
	var remaining: float = gs.data.realms[c.realm_index].qi_required(c.stage) - c.qi
	var rate: float = remaining / float(meditate) * 4.0
	c.qi_earned_total = 1000.0 + rate * 60.0
	c.qi_pace_marks = [[day - 120, 1000.0 - rate * 60.0], [day - 60, 1000.0]]
	hud.call("_refresh")
	assert_true(label.text.contains("at your pace"), "fast pace: " + label.text)
	c.qi_pace_marks = [[day - 60, 1000.0]]
	c.qi_earned_total = 1000.0 + rate * 0.125 * 60.0  # half the meditation rate
	hud.call("_refresh")
	assert_false(label.text.contains("at your pace"), "slow pace: " + label.text)
	hud.queue_free()
	gs.end_session()
