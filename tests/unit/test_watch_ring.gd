extends TestCase
## SIM-438: watching the outer disciples spar before the contest reveals the round-1 foe's style.


func _member() -> Array:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	gs.player.alignment = 0
	gs.player.realm_index = maxi(gs.player.realm_index, 1)
	gs.join_sect("azure_cloud_sect")
	gs.player.sect["reported"] = true
	return [gs, gs.player, gs.data]


func _contest_day(c: CharacterData, d: GameData, before: int) -> int:
	var month := int(Sects.contest_def(c, d).get("month", 1))
	return (month - 1) * Calendar.DAYS_PER_MONTH - before + Calendar.DAYS_PER_YEAR


func test_ring_only_in_the_window_and_once_a_year() -> void:
	var m := _member()
	var c: CharacterData = m[1]
	var d: GameData = m[2]
	assert_true(Sects.check_watch_ring(c, d, _contest_day(c, d, 40)) != "", "too early")
	assert_eq(Sects.check_watch_ring(c, d, _contest_day(c, d, 10)), "")
	var foe := Sects.watch_ring(c, d, _contest_day(c, d, 10))
	assert_true(not foe.is_empty())
	assert_true(c.watched_foes.has(String(foe["id"])))
	assert_true(Sects.check_watch_ring(c, d, _contest_day(c, d, 9)) != "", "second use refused")
	assert_true(Sects.watch_ring(c, d, _contest_day(c, d, 9)).is_empty())
	(m[0] as Node).end_session()


func test_ring_save_round_trip_and_old_dict() -> void:
	var c := CharacterData.new()
	c.ring_watched_year = 3
	assert_eq(CharacterData.from_dict(c.to_dict()).ring_watched_year, 3)
	var d := c.to_dict()
	d.erase("ring_watched_year")
	assert_eq(CharacterData.from_dict(d).ring_watched_year, -1)


func test_ring_game_state_action_posts_and_takes_a_day() -> void:
	var m := _member()
	var gs: Node = m[0]
	var c: CharacterData = m[1]
	var d: GameData = m[2]
	var clock: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameClock")
	clock.total_days = _contest_day(c, d, 10)
	var before: int = clock.total_days
	gs.watch_ring()
	assert_true(c.ring_watched_year >= 0)
	assert_true(clock.total_days > before, "a day passed")
	gs.end_session()
