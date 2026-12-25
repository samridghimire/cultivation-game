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
	assert_true(lines[0].contains("turns 6"))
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
	gs.end_session()
