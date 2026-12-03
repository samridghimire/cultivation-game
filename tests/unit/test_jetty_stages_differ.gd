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
