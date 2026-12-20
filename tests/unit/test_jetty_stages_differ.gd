extends TestCase
## GFX-305: each Village Pond Jetty stage 0..3 has its own look, and the jetty is drawn after ponds.

func test_each_stage_has_a_distinct_look() -> void:
	var seen: Array = []
	for stage in 4:
		var look: Dictionary = Scenery.jetty_stage_look(stage)
		assert_false(seen.has(look), "stage %d repeats an earlier look" % stage)
		seen.append(look)


func test_stage_one_has_fewer_planks_than_two() -> void:
	assert_true(float(Scenery.jetty_stage_look(1)["frac"]) < float(Scenery.jetty_stage_look(2)["frac"]))
	assert_true(bool(Scenery.jetty_stage_look(3)["lantern"]))
	assert_false(bool(Scenery.jetty_stage_look(2)["lantern"]))


func test_world_draws_jetties_after_other_landmarks() -> void:
	var src := FileAccess.get_file_as_string("res://src/world/world.gd")
	assert_true(src.contains('if str(lm.get("kind", "")) != "jetty":'), "non-jetty landmarks first")
	assert_true(src.contains("jetties last"))


## GFX-467: the unmended deck keeps a few boards at the shore end with one missing, all inside the jetty rect.
func test_broken_boards_leave_a_gap_inside_the_rect() -> void:
	var full := Rect2(100, 50, 90, 40)
	var boards := Scenery.jetty_broken_boards(full, false, -1)
	assert_eq(boards.size(), 3)
	for b: Rect2 in boards:
		assert_true(full.encloses(b), "board inside the jetty rect")
	assert_true(boards[0].end.x == full.end.x, "first board at the shore end")
	assert_true(boards[0].position.x - boards[1].end.x > 1.0, "a plank is missing between the first two")
	var v := Scenery.jetty_broken_boards(Rect2(0, 0, 40, 90), true, 1)
	assert_true(Rect2(0, 0, 40, 90).encloses(v[0]) and v[0].position.y == 0.0)
