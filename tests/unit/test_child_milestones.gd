extends TestCase
## SIM-331: a child's 6th, 8th and 16th birthdays post once.


func _kid(people: Dictionary, id: String, age_days: int, alive: bool = true) -> void:
	var n := CharacterData.new()
	n.id = id
	n.name = id.capitalize()
	n.age_days = age_days
	n.alive = alive
	people[id] = n


func test_crossing_six_in_a_long_span_posts_once() -> void:
	var c := new_character()
	var people := {}
	_kid(people, "kid", 5 * Calendar.DAYS_PER_YEAR + 300)
	c.children.append("kid")
	var flags := {}
	var lines := Children.milestone_lines(c, people, data(), 100, flags)
	assert_eq(lines.size(), 1)
	assert_true(String(lines[0]["text"]).contains("turns 6"))
	assert_eq(Children.milestone_lines(c, people, data(), 100, flags).size(), 0, "stamped")


func test_dead_child_and_no_crossing_post_nothing() -> void:
	var c := new_character()
	var people := {}
	_kid(people, "dead", 5 * Calendar.DAYS_PER_YEAR + 360, false)
	_kid(people, "quiet", 3 * Calendar.DAYS_PER_YEAR)
	c.children.append_array(["dead", "quiet"])
	assert_eq(Children.milestone_lines(c, people, data(), 30, {}).size(), 0)


func test_game_state_posts_on_the_sixth_birthday() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var c := CharacterFactory.create("Parent", gs.data, seeded_rng(5))
	gs.start_session(c)
	var kid := Npcs.spawn(gs.npcs, gs.data, seeded_rng(6), {"age_years": 5, "region": gs.current_region, "realm": "mortal"})
	kid.age_days = 5 * Calendar.DAYS_PER_YEAR + Calendar.DAYS_PER_YEAR - 3
	c.children.append(kid.id)
	GameClock.advance(10)
	assert_true(gs.world_flags.has("child_milestone_%s_6" % kid.id))
	assert_eq((gs.world_flags.get("child_notes", []) as Array).size(), 1)
	var fam := 0
	for r in Guidance.journal(c, gs.data, gs.world_flags, GameClock.total_days, gs.current_region):
		if r["section"] == "Family":
			fam += 1
	assert_eq(fam, 1)
	gs.end_session()


func test_notes_are_dated_and_old_strings_normalise() -> void:
	var flags := {"child_notes": ["old line"]}
	Children.note_milestone(flags, "new", 42)
	var n := Children.notes(flags)
	assert_eq(n.size(), 2)
	assert_eq(n[0]["day"], -1)
	assert_eq(n[0]["text"], "old line")
	assert_eq(n[1]["day"], 42)


func test_long_step_birthday_drops_today_and_stamps_the_day() -> void:
	var c := new_character()
	var people := {}
	_kid(people, "kid", 6 * Calendar.DAYS_PER_YEAR - 20)
	c.children.append("kid")
	var lines := Children.milestone_lines(c, people, data(), 30, {}, 1000)
	assert_eq(lines.size(), 1)
	assert_false(String(lines[0]["text"]).contains("today"))
	assert_eq(lines[0]["day"], 1020)
	var people2 := {}
	_kid(people2, "kid", 6 * Calendar.DAYS_PER_YEAR - 1)
	var lines2 := Children.milestone_lines(c, people2, data(), 1, {}, 1000)
	assert_true(String(lines2[0]["text"]).contains("today"))


func test_journal_family_section() -> void:
	var c := new_character()
	var flags := {}
	Children.note_milestone(flags, "older", 900)
	Children.note_milestone(flags, "recent", 990)
	Children.note_milestone(flags, "undated")
	var rows: Array[Dictionary] = []
	Guidance._family_entry(rows, flags, 1000)
	assert_eq(rows.size(), 3)
	assert_eq(rows[0]["text"], "undated")
	assert_true(String(rows[1]["text"]).ends_with("recent") and String(rows[1]["text"]).contains("Year"))
	assert_eq(rows[1]["tone"], "normal")
	assert_eq(rows[2]["tone"], "dim")
	var none: Array[Dictionary] = []
	Guidance._family_entry(none, {}, 1000)
	assert_eq(none.size(), 0)
	var j := Guidance.journal(c, data(), flags, 1000, "qingshi_village")
	var fam := 0
	for r in j:
		if r["section"] == "Family":
			fam += 1
	assert_eq(fam, 3)
