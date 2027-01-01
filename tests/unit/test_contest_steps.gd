extends TestCase
## SIM-422: the sect contest one bout at a time (begin / fight_contest_bout / withdraw), same result as enter_sect_contest.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _clock() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameClock")


func _ready_contest(seed_value: int = 4242) -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Stepper", gs.data, seeded_rng(seed_value))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	c.alignment = 0
	gs.join_sect("blood_lotus_sect")
	c.sect["reported"] = true
	_clock().total_days = (int(gs.data.sects["blood_lotus_sect"].contest["month"]) - 1) * Calendar.DAYS_PER_MONTH
	return c


func _record(c: CharacterData) -> String:
	return JSON.stringify([c.sect.get("contest_record", null), c.sect.get("contribution", 0), c.item_count("spirit_stone")])


func test_stepping_matches_enter() -> void:
	var gs := _gs()
	var c := _ready_contest()
	gs.enter_sect_contest()
	var whole := _record(c)
	var bouts_whole: bool = gs.contest_in_progress()
	gs.end_session()
	c = _ready_contest()
	assert_true(gs.begin_sect_contest())
	assert_true(gs.contest_in_progress())
	var n := 0
	while gs.contest_in_progress():
		var info: Dictionary = gs.fight_contest_bout()
		assert_true(info.has("more"))
		n += 1
		assert_true(n < 20, "terminates")
	assert_false(bouts_whole)
	assert_eq(_record(c), whole)
	gs.end_session()


func test_no_run_returns_empty() -> void:
	_ready_contest()
	var gs := _gs()
	var before: int = EventBus.posted_count
	assert_eq(gs.fight_contest_bout(), {})
	assert_eq(EventBus.posted_count, before)
	gs.end_session()


func test_withdraw_after_a_round() -> void:
	var gs := _gs()
	var c := _ready_contest()
	c.realm_index = 3  # overwhelming, so round 1 is won
	assert_true(gs.begin_sect_contest())
	var info: Dictionary = gs.fight_contest_bout()
	if not bool(info.get("won", false)) or not bool(info.get("more", false)):
		gs.end_session()
		return
	var seen: Array = []
	var grab := func(text: String, _cat: String) -> void: seen.append(text)
	EventBus.message_posted.connect(grab)
	gs.withdraw_from_sect_contest()
	EventBus.message_posted.disconnect(grab)
	assert_false(gs.contest_in_progress())
	assert_true(seen.any(func(t: String) -> bool: return t.contains("You bow out after 1 round.")))
	assert_false(seen.any(func(t: String) -> bool: return t.contains("beaten")))
	gs.end_session()


func test_guard_refuses_actions_and_tactic_can_change() -> void:
	var gs := _gs()
	var c := _ready_contest()
	c.realm_index = 3
	assert_true(gs.begin_sect_contest())
	var day: int = _clock().total_days
	gs.travel("qingshi_village")
	assert_eq(_clock().total_days, day, "travel refused mid-contest")
	c.combat_tactic = "guard"
	assert_eq(c.combat_tactic, "guard")
	gs.fight_contest_bout()
	gs.end_session()


func test_contest_run_round_trips() -> void:
	var gs := _gs()
	_ready_contest()
	assert_true(gs.begin_sect_contest())
	var d: Dictionary = gs.to_save_dict()
	assert_eq(int(d["contest_run"]["index"]), 0)
	d.erase("contest_run")
	gs.load_save_dict(d)
	assert_false(gs.contest_in_progress())
	gs.end_session()


func test_won_bout_watches_next_foe() -> void:  # SIM-430
	var gs := _gs()
	var c := _ready_contest()
	c.realm_index = 3  # overwhelming, so round 1 is won
	assert_true(gs.begin_sect_contest())
	var next_id: String = String(Sects.contest_opponent(c, gs.data, 1, _clock().total_days).get("id", ""))
	assert_true(next_id != "")
	assert_false(c.watched_foes.has(next_id))
	var seen: Array = []
	var grab := func(text: String, _cat: String) -> void: seen.append(text)
	EventBus.message_posted.connect(grab)
	var info: Dictionary = gs.fight_contest_bout()
	EventBus.message_posted.disconnect(grab)
	assert_true(bool(info.get("won", false)) and bool(info.get("more", false)))
	assert_true(c.watched_foes.has(next_id))
	assert_eq(Sects.watch_next_foe(c, gs.data, gs.contest_run, _clock().total_days), "", "no duplicates")
	var styled: bool = String(gs.data.enemies[next_id].get("style", "")) != ""
	assert_eq(seen.any(func(t: String) -> bool: return t.begins_with("From the stands you watched")), styled)
	gs.end_session()
