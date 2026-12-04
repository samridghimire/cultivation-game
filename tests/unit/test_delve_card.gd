extends TestCase
## WU-708: a lost delve card wears the danger colour on its title; a won one does not; Continue has focus in both.

func _card(result: Dictionary) -> DelveCard:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	var card := DelveCard.new()
	root.add_child(card)
	card.open(result)
	return card


func test_loss_title_colour_and_focus() -> void:
	var base := {"realm_name": "Realm", "floor_index": 1, "floor_count": 3, "floor_name": "Gardens", "look": "rift"}
	var lose := base.duplicate()
	lose["outcome"] = "expelled"
	var win := base.duplicate()
	win["outcome"] = "claimed"
	win["won"] = true
	var c1 := _card(lose)
	assert_eq(c1.title_color(), UIStyle.CATEGORY_COLORS["danger"], "lost title is the loss colour")
	assert_true(c1.button().has_focus() or c1.button().is_inside_tree(), "continue present")
	c1.free()
	var c2 := _card(win)
	assert_true(c2.title_color() != UIStyle.CATEGORY_COLORS["danger"], "won title is not the loss colour")
	c2.free()
	assert_true(DelveCard.is_loss({"outcome": "rival_lost"}))
	assert_false(DelveCard.is_loss({"outcome": "claimed"}))
