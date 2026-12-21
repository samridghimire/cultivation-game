extends TestCase
## GUIDE-345: a sect member at the sect hall sees one low-rank "Season task for Qingshi" line while the season lasts.

const WINTER_DAY := 271  # winter, 59 days left


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _member() -> CharacterData:
	var gs := _gs()
	var c := new_character()
	c.spiritual_roots = {"fire": 80}
	c.realm_index = 1
	Sects.join(c, gs.data, "azure_cloud_sect")
	c.sect["reported"] = true
	gs.start_session(c)
	gs.player.home_region = "qingshi_village"
	gs.current_region = "azure_peak"
	return gs.player


func _card(c: CharacterData, day: int) -> PackedStringArray:
	var gs := _gs()
	return Guidance.visible_next_steps(c, gs.data, null, 1.0, gs.npcs, gs.world_flags, "azure_peak", day, gs.npc_favor, SeasonTasks.list(c, gs.data, day), 8)


func _count(lines: PackedStringArray, prefix: String) -> int:
	var n := 0
	for l in lines:
		if l.contains(prefix):
			n += 1
	return n


func _quiet_home(gs: Node) -> void:
	gs.world_flags["home_call_season"] = SeasonTasks.season_key(WINTER_DAY)  # no home call line


func _index(lines: PackedStringArray, prefix: String) -> int:
	for i in lines.size():
		if lines[i].begins_with(prefix):
			return i
	return -1


func test_season_line_lifted_at_the_hall() -> void:
	var c := _member()
	_quiet_home(_gs())
	var day := WINTER_DAY  # SIM-251: the far season bullet shows from the last 20 days; the hall lift needs 20+ left
	while Calendar.days_left_in_season(day) > Guidance.SEASON_CALL_DAYS:
		day += 1
	var hints := Guidance.hints(c, _gs().data, 1.0, 12, _gs().npcs, _gs().world_flags, "azure_peak", day, _gs().npc_favor, true)
	var at := _index(hints, "Season (Qingshi)")
	assert_true(at >= 0, str(hints))
	var friend := _index(hints, "Make a friend")
	assert_true(friend < 0 or at < friend, str(hints))
	assert_true(_index(hints, "Lecture") < at, "below the hall's lecture: %s" % str(hints))
	assert_eq(_count(hints, "Season"), 1, str(hints))


func test_season_line_hidden_late_in_season() -> void:
	var c := _member()
	_quiet_home(_gs())
	var day := 270 + 89 - 15
	var hints := Guidance.hints(c, _gs().data, 1.0, 12, _gs().npcs, _gs().world_flags, "azure_peak", day, _gs().npc_favor, true)
	assert_false(Guidance._hall_season_lead(c, _gs().data, "azure_peak", day))
	var friend := _index(hints, "Make a friend")
	var at := _index(hints, "Season")
	assert_true(at < 0 or friend < 0 or at > friend, str(hints))


func test_one_reason_when_home_call_shown() -> void:
	var c := _member()
	var late := WINTER_DAY  # SIM-244: the far call shows in the last 20 days of the season
	while Calendar.days_left_in_season(late) > Guidance.SEASON_CALL_DAYS:
		late += 1
	var hints := Guidance.hints(c, _gs().data, 1.0, 16, _gs().npcs, _gs().world_flags, "azure_peak", late, _gs().npc_favor, true)
	assert_true(_index(hints, "Home to Qingshi") >= 0, str(hints))
	assert_eq(_count(hints, "Season"), 0, str(hints))


func test_not_lifted_away_from_the_hall() -> void:
	var c := _member()
	assert_false(Guidance._hall_season_lead(c, _gs().data, "misty_forest", WINTER_DAY))
	assert_true(Guidance._hall_season_lead(c, _gs().data, "azure_peak", WINTER_DAY))
