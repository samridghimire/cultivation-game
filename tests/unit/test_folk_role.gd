extends TestCase
## WU-707: generated mortals show a role on the near plate where the region names one; every misty_forest person has plate text.


func test_folk_role_text() -> void:
	assert_eq(Npcs.folk_role_text("Ah Bo", {"folk_role": "Forager"}), "Ah Bo (Forager)")
	assert_eq(Npcs.folk_role_text("Ah Bo", {}), "Ah Bo")


func test_misty_forest_has_a_role() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	assert_eq(String(gs.data.regions["misty_forest"].get("folk_role", "")), "Forager")


func test_every_misty_forest_person_has_plate_text() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var region: Dictionary = gs.data.regions["misty_forest"]
	for id: String in gs.data.npcs:
		if String(gs.data.npcs[id].get("region", "")) == "misty_forest":
			assert_true(String(gs.data.npcs[id].get("name", "")) != "", "%s has a name" % id)
	assert_true(Npcs.folk_role_text("Someone", region).length() > "Someone".length())


## C-463: every region names one role, and no two regions share it.
func test_every_region_has_a_distinct_role() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var seen: Dictionary = {}
	for id: String in gs.data.regions:
		var role: String = String(gs.data.regions[id].get("folk_role", ""))
		assert_true(role != "", "%s sets folk_role" % id)
		assert_false(seen.has(role), "%s repeats role %s" % [id, role])
		seen[role] = true
