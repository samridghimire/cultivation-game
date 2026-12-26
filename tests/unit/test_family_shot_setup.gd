extends TestCase
## GFX-404: the `--family` screenshot helper builds a family the family screen lists.

const Setup := preload("res://tests/sim/family_shot_setup.gd")


func test_setup_family_is_listed() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(new_character())
	var ids: Dictionary = Setup.setup(gs)
	assert_eq(ids.size(), 11)
	var groups := FamilyScreen.generations(gs.player, gs.npcs)
	var listed: Array = []
	for g: Array in groups:
		listed.append_array(g[1])
	for role: String in ids:
		if role.begins_with("match_") or role == "in_law":  # in-laws are not listed  # WU-812: candidates are not relatives
			continue
		assert_true(listed.has(ids[role]), "%s listed" % role)
	var son: CharacterData = gs.npcs[ids["son"]]
	var daughter: CharacterData = gs.npcs[ids["daughter"]]
	assert_true(son.age_days > daughter.age_days, "children of different ages")
	gs.end_session()
