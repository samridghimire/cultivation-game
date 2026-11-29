extends TestCase
## GFX-280: the friend who came along walks behind the player; their own node hides meanwhile.


func test_trail_point_walks_back_along_the_path() -> void:
	var s: Array[Vector2] = [Vector2(0, 0), Vector2(10, 0), Vector2(20, 0), Vector2(20, 10)]
	assert_eq(Follower.trail_point(s, 5.0), Vector2(20, 5))
	assert_eq(Follower.trail_point(s, 15.0), Vector2(15, 0))
	assert_eq(Follower.trail_point(s, 999.0), Vector2(0, 0), "clamps to the oldest sample")
	assert_eq(Follower.trail_point([] as Array[Vector2], 5.0), Vector2.ZERO)


func test_push_sample_steps_and_caps() -> void:
	var s: Array[Vector2] = []
	assert_true(Follower.push_sample(s, Vector2.ZERO))
	assert_false(Follower.push_sample(s, Vector2(1, 0)), "under one step")
	assert_true(Follower.push_sample(s, Vector2(Follower.SAMPLE_STEP, 0)))
	for i in 100:
		Follower.push_sample(s, Vector2(10.0 * (i + 2), 0))
	assert_eq(s.size(), Follower.MAX_SAMPLES)


func test_world_spawns_one_follower_and_hides_the_npc() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Feng", gs.data, seeded_rng(), "male"))
	gs.current_region = "qingshi_village"
	var id := ""
	for c in Npcs.in_region(gs.npcs, gs.data, "qingshi_village"):
		if gs.data.npcs.has(c.id):
			id = c.id
			break
	assert_true(id != "", "a named villager lives in Qingshi")
	var world: Node = load("res://src/world/world.tscn").instantiate()
	Engine.get_main_loop().root.add_child(world)
	assert_eq(world.follower_id(), "")
	Folk.invite(gs.player, id, GameClock.total_days)
	EventBus.player_changed.emit()
	assert_eq(world.follower_id(), id)
	var followers := 0
	var hidden := false
	for n in world.get_children():
		if n is Follower:
			followers += 1
		if n is Interactable and n.get("npc_id") == id:
			hidden = not n.visible
	assert_eq(followers, 1)
	assert_true(hidden, "the villager's own node hides while they follow")
	EventBus.player_changed.emit()
	var count := 0
	for n in world.get_children():
		if n is Follower and not n.is_queued_for_deletion():
			count += 1
	assert_eq(count, 1, "no duplicate on refresh")
	gs.player.folk_companion = {}
	EventBus.player_changed.emit()
	assert_eq(world.follower_id(), "")
	world.free()
