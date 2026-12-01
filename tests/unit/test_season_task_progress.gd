extends TestCase
## SEASON-027: every year-1 season task kind counts through the GameState path a player uses.

func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _start(day: int) -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Tasker", gs.data, seeded_rng(27))
	gs.start_session(c)
	GameClock.total_days = day
	gs.current_region = SeasonTasks.REGION
	return c


func _task(day: int, kind: String) -> Dictionary:
	for t: Dictionary in SeasonTasks.tasks_for(_gs().data, day):
		if String(t["kind"]) == kind:
			return t
	return {}


func _n(c: CharacterData, id: String) -> int:
	return int((c.season_tasks.get("progress", {}) as Dictionary).get(id, 0))


## Day 5 spring, 95 summer, 185 autumn, 275 winter.
func test_catch_counts_every_season() -> void:
	var gs := _gs()
	for day in [5, 95, 185, 275]:
		var c := _start(day)
		var t := _task(day, "catch")
		assert_false(t.is_empty(), "catch task on day %d" % day)
		var table := [{"item": String(t["target"]), "weight": 1, "min": 1, "max": 1}]
		for i in 40:
			if _n(c, String(t["id"])) > 0:
				break
			GameClock.total_days = day
			gs.fish(table, 2, "Test Pond")
		assert_true(_n(c, String(t["id"])) >= 1, "%s counts" % t["id"])
		gs.end_session()


func test_gather_counts_every_unit() -> void:
	var gs := _gs()
	var c := _start(5)
	var t := _task(5, "gather")
	var table := [{"item": String(t["target"]), "weight": 1, "min": 2, "max": 2}]
	gs.gather(table, 1)
	assert_true(_n(c, String(t["id"])) >= 2, "every unit counts (bonus units too), not one per day")
	gs.end_session()


func test_hunt_win_counts() -> void:
	var gs := _gs()
	for day in [5, 185, 275]:
		var c := _start(day)
		var t := _task(day, "hunt")
		assert_false(t.is_empty())
		gs._season_note("hunt", String(t["target"]), 1)
		assert_eq(_n(c, String(t["id"])), 1, "%s counts" % t["id"])
		gs.end_session()
	# A real win through the exploring path.
	var c2 := _start(5)
	c2.realm_index = 0
	var won := false
	for i in 30:
		if gs._explore_fight("wild_boar"):
			won = true
			break
	assert_true(won, "setup: an explore fight was won in 30 tries")
	assert_eq(_n(c2, "spring_stag"), 1, "a won explore fight counts")
	gs.end_session()


func test_contest_entry_counts() -> void:
	var gs := _gs()
	for day in [95, 275]:
		var c := _start(day)
		var t := _task(day, "contest")
		assert_false(t.is_empty())
		gs._season_note("contest", String(t["target"]), 1)
		assert_eq(_n(c, String(t["id"])), 1)
		gs.end_session()


func test_sell_wanted_counts_units() -> void:
	var gs := _gs()
	var c := _start(185)
	var t := _task(185, "sell_wanted")
	gs._season_note("sell_wanted", "", 2)
	assert_eq(_n(c, String(t["id"])), 2)
	gs.end_session()


func test_year_two_task_counts() -> void:
	var gs := _gs()
	var c := _start(5 + 360)
	var t := _task(5 + 360, "catch")
	assert_false(t.is_empty())
	gs._season_note("catch", String(t["target"]), int(t["count"]))
	assert_eq(_n(c, String(t["id"])), int(t["count"]))
	gs.end_session()
