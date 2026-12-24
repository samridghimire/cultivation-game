extends TestCase
## SECT-032: reporting at the sect hall (Sects.report, GameState.report_to_sect, Guidance.report_hint).

var _reports: Array = []


func _on_reported(id: String, items: Dictionary) -> void:
	_reports.append([id, items])


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _bus() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("EventBus")


func _start() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Reporter", gs.data, seeded_rng(5))
	c.spiritual_roots = {"fire": 80}
	c.alignment = 0
	gs.start_session(c)
	return c


func test_join_needs_report() -> void:
	var d := _gs().data as GameData
	var c := CharacterFactory.create("R", d, seeded_rng(1))
	c.realm_index = 1
	c.alignment = 50
	assert_true(Sects.join(c, d, "azure_cloud_sect")["ok"])
	assert_true(Sects.needs_report(c))
	c.sect.erase("reported")
	assert_false(Sects.needs_report(c))


func test_report_home_only_once_and_rejoin() -> void:
	var d := _gs().data as GameData
	var c := CharacterFactory.create("R", d, seeded_rng(1))
	c.realm_index = 1
	c.alignment = 50
	Sects.join(c, d, "azure_cloud_sect")
	var away := Sects.report(c, d, "qingshi_village")
	assert_false(away["ok"])
	assert_true(String(away["reason"]).begins_with("Report at the"))
	var before := c.item_count("qi_gathering_pill")
	var ok := Sects.report(c, d, "azure_peak")
	assert_true(ok["ok"])
	assert_eq(c.item_count("qi_gathering_pill"), before + 2)
	assert_true(String(ok["line"]).contains("R"))
	assert_false(Sects.report(c, d, "azure_peak")["ok"])
	Sects.leave(c)
	Sects.join(c, d, "azure_cloud_sect")
	assert_true(Sects.needs_report(c))


func test_game_state_report_and_hint() -> void:
	var c := _start()
	var gs := _gs()
	c.realm_index = 1
	gs.join_sect("azure_cloud_sect")
	var d := gs.data as GameData
	assert_true(Guidance.report_hint(c, d, "qingshi_village").contains("(") and Guidance.report_hint(c, d, "qingshi_village").begins_with("Report at the"))
	assert_true(Guidance.report_hint(c, d, "azure_peak").ends_with("get their issue there."))
	_reports.clear()
	_bus().sect_reported.connect(_on_reported)
	gs.current_region = "azure_peak"
	var day: int = gs.get_node("/root/GameClock").total_days
	gs.report_to_sect()
	assert_eq(_reports.size(), 1)
	assert_eq(_reports[0][0], "azure_cloud_sect")
	assert_eq(int(_reports[0][1]["qi_gathering_pill"]), 2)
	assert_eq(gs.get_node("/root/GameClock").total_days, day)
	gs.report_to_sect()
	assert_eq(_reports.size(), 1)
	assert_eq(Guidance.report_hint(c, d, "azure_peak"), "")
	_bus().sect_reported.disconnect(_on_reported)


## SECT-036: an unreported member's Goal row is the report line (it leads every routine goal); reported, it is gone.
func test_goal_row_leads_with_report() -> void:
	var c := _start()
	var gs := _gs()
	c.realm_index = 1
	gs.join_sect("azure_cloud_sect")
	var d := gs.data as GameData
	var goal := Guidance.hud_goal_text(c, d, {}, "azure_peak", 0)
	assert_true(goal.begins_with("Report at the"), goal)
	gs.current_region = "azure_peak"
	gs.report_to_sect()
	assert_false(Guidance.hud_goal_text(c, d, {}, "azure_peak", 0).begins_with("Report at the"))


func test_validate_rejects_bad_item() -> void:
	var d := GameData.new()
	d.items = data().items
	var def := SectDef.new()
	def.id = "test_sect"
	def.welcome = {"line": "Hi", "items": {"no_such_item": 1}}
	d._validate_welcome(def)
	assert_eq(d.load_errors.size(), 1)


## SECT-034: the hall's lecture row says it is open all month; the report line leads the sect's lines.
func test_lecture_row_and_report_first() -> void:
	var c := _start()
	var gs := _gs()
	c.realm_index = 1
	gs.join_sect("azure_cloud_sect")
	var d := gs.data as GameData
	var rows := Guidance.hall_services(c, d, "qingshi_village", 3, {})
	var found := false
	for r in rows:
		if String(r).begins_with("Lecture:"):
			found = true
			assert_true(String(r).contains("open this month (27d left)"), r)
	assert_true(found)
	var hints := Guidance.hints(c, d, 1.0, 10, {}, {}, "qingshi_village", 3)
	assert_true(hints.size() > 0 and String(hints[0]).begins_with("Report at the"), str(hints))


## C-555: each sect's welcome includes a grade-1 weapon; the validator allows 3 kinds, not 4 or 61 stones.
func test_welcome_weapons_and_validator_limits() -> void:
	var d := data()
	var want := {"azure_cloud_sect": "wooden_practice_sword", "blood_lotus_sect": "fang_hunting_knife", "myriad_treasure_pavilion": "ledger_skinning_knife"}
	for sid: String in want:
		assert_true(d.sects.has(sid), sid)
		var items: Dictionary = d.sects[sid].welcome.get("items", {})
		assert_true(items.has(want[sid]), "%s welcome holds %s" % [sid, want[sid]])
		assert_true(items.size() <= 3)
	var def := SectDef.new()
	def.id = "t"
	var v := GameData.new()
	v.items = d.items
	def.welcome = {"line": "Hi", "items": {"qi_gathering_pill": 1, "burn_salve": 1, "talisman_paper": 1}}
	v._validate_welcome(def)
	assert_eq(v.load_errors.size(), 0, str(v.load_errors))
	def.welcome = {"line": "Hi", "items": {"qi_gathering_pill": 1, "burn_salve": 1, "talisman_paper": 1, "wooden_practice_sword": 1}}
	v._validate_welcome(def)
	assert_true(str(v.load_errors).contains("more than 3"), str(v.load_errors))
	v.load_errors.clear()
	def.welcome = {"line": "Hi", "items": {"wooden_practice_sword": 3}}
	v._validate_welcome(def)
	assert_true(str(v.load_errors).contains("max 60"), str(v.load_errors))


## C-555 / SIM-299: a freshly reported Azure disciple wears the practice sword (no hint needed); with a
## filled-then-emptied bag state the equip hint still names it.
func test_reported_azure_disciple_gets_equip_hint() -> void:
	var c := _start()
	var gs := _gs()
	c.realm_index = 1
	c.equipment = {}
	gs.join_sect("azure_cloud_sect")
	gs.current_region = "azure_peak"
	gs.report_to_sect()
	assert_eq(String(c.equipment.get("weapon", "")), "wooden_practice_sword")
	assert_eq(c.item_count("wooden_practice_sword"), 0)
	gs.unequip("weapon")
	assert_eq(c.item_count("wooden_practice_sword"), 1)
	assert_true(Guidance.equip_hint(c, gs.data).begins_with("Equip the Wooden Practice Sword"), Guidance.equip_hint(c, gs.data))


## SIM-299: handed gear is worn when the slot is empty, and never swaps.
func test_report_wears_welcome_weapon_only_into_empty_slot() -> void:
	var d := _gs().data as GameData
	var c := CharacterFactory.create("R", d, seeded_rng(1))
	c.realm_index = 1
	c.alignment = 50
	Sects.join(c, d, "azure_cloud_sect")
	var ok := Sects.report(c, d, "azure_peak")
	assert_eq(String(c.equipment.get("weapon", "")), "wooden_practice_sword")
	assert_eq(c.item_count("wooden_practice_sword"), 0)
	assert_true(String(ok["line"]).contains("You belt on the Wooden Practice Sword"), String(ok["line"]))
	# filled slot: untouched
	var c2 := CharacterFactory.create("S", d, seeded_rng(2))
	c2.realm_index = 1
	c2.alignment = 50
	c2.equipment["weapon"] = "iron_sword"
	c2.add_item("iron_sword", 0)
	Sects.join(c2, d, "azure_cloud_sect")
	Sects.report(c2, d, "azure_peak")
	assert_eq(String(c2.equipment["weapon"]), "iron_sword")
	assert_eq(c2.item_count("wooden_practice_sword"), 1)


func test_equip_if_empty_skips_unknown_and_non_equipment() -> void:
	var d := _gs().data as GameData
	var c := CharacterFactory.create("R", d, seeded_rng(1))
	c.add_item("qi_gathering_pill", 1)
	assert_eq(Items.equip_if_empty(c, d, "qi_gathering_pill"), "")
	assert_eq(Items.equip_if_empty(c, d, "nope"), "")
	assert_eq(c.item_count("qi_gathering_pill"), 1)
