extends TestCase
## WU-707: generated mortals show a role on the near plate where the region names one; every misty_forest person has plate text.


func test_folk_role_text() -> void:
	assert_eq(Npcs.folk_role_text("Ah Bo", {"folk_role": "Forager"}), "Ah Bo (Forager)")
	assert_eq(Npcs.folk_role_text("Ah Bo", {}), "Ah Bo")


func test_misty_forest_has_a_role() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	assert_true("Forager" in (gs.data.regions["misty_forest"]["folk_role"] as Array))


func test_every_misty_forest_person_has_plate_text() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var region: Dictionary = gs.data.regions["misty_forest"]
	for id: String in gs.data.npcs:
		if String(gs.data.npcs[id].get("region", "")) == "misty_forest":
			assert_true(String(gs.data.npcs[id].get("name", "")) != "", "%s has a name" % id)
	assert_true(Npcs.folk_role_text("Someone", region).length() > "Someone".length())


## C-463/C-465: every region names its roles, none repeats inside a region, and no two regions share the same set
## (the spec lets a trade such as Porter appear in two regions).
func test_every_region_has_a_distinct_role() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var seen: Dictionary = {}
	for id: String in gs.data.regions:
		var raw: Variant = gs.data.regions[id].get("folk_role", "")
		assert_true(raw is Array or String(raw) != "", "%s sets folk_role" % id)
		var roles: Array = raw if raw is Array else [raw]
		var inside: Dictionary = {}
		for role: Variant in roles:
			assert_false(inside.has(role), "%s repeats role %s" % [id, role])
			inside[role] = true
		var key := ",".join(PackedStringArray(roles))
		assert_false(seen.has(key), "%s repeats the role set %s" % [id, key])
		seen[key] = true


## C-465: a list picks by hash of the id (deterministic, every role used); the string form is unchanged.
func test_many_trades_pick() -> void:
	var region := {"folk_role": ["Farmer", "Fisher", "Weaver"]}
	var used: Dictionary = {}
	for i in 30:
		var id := "mortal_%d" % i
		var role := Npcs.folk_role_of(region, id)
		assert_eq(role, Npcs.folk_role_of(region, id))
		assert_true(role in region["folk_role"])
		used[role] = true
	assert_eq(used.size(), 3)
	assert_eq(Npcs.folk_role_of({"folk_role": "Forager"}, "x"), "Forager")
	assert_eq(Npcs.folk_role_of({}, "x"), "")
	assert_eq(Npcs.folk_role_text("Ah Bo", {"folk_role": "Forager"}, "x"), "Ah Bo (Forager)")
