extends TestCase
## SIM-377: named NPCs never start past (or near) their lifespan.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func test_every_data_npc_has_years_left() -> void:
	for npc: Dictionary in data().npcs.values():
		assert_eq(data().npc_lifespan_error(npc), "", "npc %s" % npc.get("id", "?"))


func test_old_mortal_is_reported() -> void:
	var fake := {"id": "fake_old", "realm": "mortal", "age_years": 80}
	assert_true(data().npc_lifespan_error(fake) != "")
	assert_eq(data().npc_lifespan_error({"id": "ok", "realm": "mortal", "age_years": 55}), "")
	assert_eq(data().npc_lifespan_error({"id": "noage", "realm": "mortal"}), "")


func test_gong_and_pei_alive_after_30_days() -> void:
	var gs := _gs()
	var c := CharacterFactory.create("Ager", gs.data, seeded_rng(11))
	gs.start_session(c)
	(Engine.get_main_loop() as SceneTree).root.get_node("GameClock").advance(30)
	for id in ["elder_gong", "fisher_pei"]:
		assert_true(gs.npcs.has(id), id)
		assert_true((gs.npcs[id] as CharacterData).alive, id)
