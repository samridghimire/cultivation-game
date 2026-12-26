extends TestCase
## SIM-348: the grown-child loop sim (tests/sim/family_years.gd) runs one seed and reports a match day.

const FamilyYears := preload("res://tests/sim/family_years.gd")


func test_one_seed_reports_a_match_day() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var saves: Node = root.get_node("SaveManager")
	var autosave_was: bool = saves.autosave_enabled
	saves.autosave_enabled = false
	var row := FamilyYears.run_seed(root.get_node("GameState"), root.get_node("GameClock"), root.get_node("EventBus"), 1, 400, true)
	saves.autosave_enabled = autosave_was
	assert_true(int(row["match_day"]) >= 0, "a match was arranged: %s" % str(row))
	assert_true(int(row["age_a"]) >= 0 and int(row["age_b"]) >= 0, "both children came of age")
	assert_true(int(row["candidates"]) > 0)
