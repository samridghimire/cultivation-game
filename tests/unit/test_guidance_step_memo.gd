extends TestCase
## SIM-270: has_in_region_step's precomputed lines equal the lines the builders compute on their own.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _check(c: CharacterData, region_id: String, today: int, label: String) -> void:
	var gs := _gs()
	var memo: Dictionary = {}
	var fresh := Guidance.has_in_region_step(c, gs.data, gs.npcs, gs.world_flags, region_id, today)
	var first := Guidance.has_in_region_step(c, gs.data, gs.npcs, gs.world_flags, region_id, today, memo)
	var again := Guidance.has_in_region_step(c, gs.data, gs.npcs, gs.world_flags, region_id, today, memo)
	assert_eq(first, fresh, label + ": memo fill changes nothing")
	assert_eq(again, fresh, label + ": memo reuse changes nothing")
	if memo.has("herb"):
		assert_eq(memo["herb"], Guidance.herb_here_hint(c, gs.data, region_id, today), label + ": herb line")
	if memo.has("odd_jobs"):
		assert_eq(memo["odd_jobs"], Guidance._odd_jobs_hint(c, gs.data, region_id), label + ": odd jobs line")
	if memo.has("sect_work"):
		assert_eq(memo["sect_work"], Guidance.sect_work_hint(c, gs.data, gs.world_flags, region_id, today, gs.npcs, {}), label + ": sect work line")
	if memo.has("invite"):
		assert_eq(memo["invite"], Guidance.friend_invite_hint(c, gs.data, gs.npcs, {}, gs.world_flags, region_id, today), label + ": invite line")
	# hints() is stable across calls (the memo is per call, never leaks).
	var h1 := Guidance.hints(c, gs.data, 1.0, 5, gs.npcs, gs.world_flags, region_id, today)
	var h2 := Guidance.hints(c, gs.data, 1.0, 5, gs.npcs, gs.world_flags, region_id, today)
	assert_eq(h1, h2, label + ": hints stable")


func test_memo_matches_builders() -> void:
	var gs := _gs()
	var c := CharacterFactory.create("Memo", gs.data, seeded_rng(11))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	_check(c, SeasonTasks.REGION, 3, "fresh mortal")
	var far := ""
	for id: String in gs.data.regions.keys():
		if id != SeasonTasks.REGION:
			far = id
			break
	_check(c, far, 40, "away from home")
	c.realm_index = 2
	_check(c, far, 200, "foundation away")
	c.injuries["internal_injury"] = 100
	_check(c, SeasonTasks.REGION, 60, "injured")
