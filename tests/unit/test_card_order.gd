extends TestCase
## GUIDE-319: the order of the Next steps card, pinned for four states (GUIDE-313/315/SECT-059 ranking).


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


## The full ranked card for the current GameState at `region`/`day`.
func _card(region: String, day: int) -> PackedStringArray:
	var gs := _gs()
	return Guidance.hints(gs.player, gs.data, 1.0, 12, gs.npcs, gs.world_flags, region, day, gs.npc_favor)


func _index(lines: PackedStringArray, prefix: String) -> int:
	for i in lines.size():
		if lines[i].begins_with(prefix):
			return i
	return -1


func _start_pavilion() -> void:
	var gs := _gs()
	var p := new_character()
	p.realm_index = 1
	p.sect = {"id": "myriad_treasure_pavilion", "rank": 1, "contribution": 300}
	gs.start_session(p)
	gs.current_region = "qingshi_village"
	gs.npc_favor["xiao_ling"] = 42
	gs.npcs["xiao_ling"].realm_index = 1
	gs.npcs["xiao_ling"].alignment = 0


func test_grow_closer_in_first_three() -> void:
	_start_pavilion()
	var lines := _card("qingshi_village", 400)
	var i := _index(lines, "Grow closer")
	assert_true(i >= 0 and i < 3, "Grow closer at %d: %s" % [i, str(lines)])


func test_season_line_second_until_a_task_is_done() -> void:
	var gs := _gs()
	var c := CharacterFactory.create("Seasonal", gs.data, seeded_rng(96))
	gs.start_session(c)
	c.home_region = "qingshi_village"
	gs.current_region = "qingshi_village"
	var lines := _card("qingshi_village", 10)
	assert_eq(_index(lines, "Season task"), 1, str(lines))
	c.seasons_completed.append("%d-spring" % Calendar.year_of(10))  # a task done this year
	lines = _card("qingshi_village", 10)
	var i := _index(lines, "Season task")
	assert_true(i == -1 or i >= 3, "back at its old place: %s" % str(lines))


## A real card is rarely quiet, so the quiet path is pinned in two halves: a busy card never ends with "Coming up:",
## and a quiet one (only qi-gathering lines) gets the line appended last by the same call hints() makes.
func test_quiet_card_ends_with_coming_up() -> void:
	var gs := _gs()
	var c := new_character()
	c.spiritual_roots = {"fire": 80}
	c.realm_index = 1
	Sects.join(c, gs.data, "azure_cloud_sect")
	c.sect["reported"] = true
	gs.start_session(c)
	gs.current_region = "azure_peak"
	var day := int(Sects.year_end_def(c, gs.data)["day_min"]) - 20
	c.sect["lecture_month"] = Sects._month_index(day)
	var busy := _card("azure_peak", day)
	assert_false(busy[busy.size() - 1].begins_with("Coming up:"), "busy card: %s" % str(busy))
	var quiet := PackedStringArray(["Gather 900 more qi to reach the next stage."])
	assert_true(Guidance._quiet_card(quiet))
	var line := Guidance.coming_up_hint(c, gs.data, gs.npcs, gs.world_flags, "azure_peak", day, gs.npc_favor, true)
	assert_true(line.begins_with("Coming up: the year-end gathering"), line)


## GUIDE-320: in Qingshi right after a trip home, the open season task leads the card.
func test_season_task_leads_after_trip_home() -> void:
	_start_pavilion()
	var gs := _gs()
	gs.player.seasons_completed.clear()
	gs.player.season_tasks = {}
	var day := 400
	gs.world_flags["home_call_arrived"] = day
	var lines := _card("qingshi_village", day)
	var i := _index(lines, "Season task")
	assert_true(i >= 0, "setup: an open Qingshi season task: %s" % str(lines))  # REVIEW: the test must not pass vacuously
	assert_eq(i, 0, str(lines))
	gs.world_flags["home_call_arrived"] = day - Guidance.HOME_STAY_DAYS - 1
	assert_true(_index(_card("qingshi_village", day), "Season task") != 0, "after the 21-day stay the line no longer leads")
