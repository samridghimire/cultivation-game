extends TestCase
## GFX-577: at most 8 unpinned name plates show at once; pinned ones (goal, exits, target, nearest) always stay.

func test_crowd_keep_nearest_unpinned() -> void:
	var d: Array[float] = [50.0, 10.0, 30.0, 20.0, 40.0]
	var pin: Array[bool] = [false, false, false, false, true]
	var keep := LabelFade.crowd_keep(d, pin, 2)
	assert_eq(keep, [false, true, false, true, true] as Array[bool])


func test_pinned_far_plate_stays() -> void:
	var d: Array[float] = []
	var pin: Array[bool] = []
	for i in 12:
		d.append(float(i))
		pin.append(false)
	d.append(1.0e9)
	pin.append(true)
	var keep := LabelFade.crowd_keep(d, pin, 8)
	assert_true(keep[12])
	assert_eq(keep.filter(func(k: bool) -> bool: return k).size(), 9)


func test_qingshi_crossroads_shows_at_most_eight_unpinned() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 800)
	var old_rm: Variant = Settings.get_value("reduce_motion")
	Settings.set_value("reduce_motion", true)
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(1)))
	gs.current_region = "qingshi_village"
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	world.call("_spread_on_screen")
	var unpinned := 0
	var nearest: Interactable = null
	var best := INF
	var p: Node2D = world.get("player")
	for node in world.get_children():
		if node is Interactable and (node as Interactable).label_drawn():
			var n := node as Interactable
			var d := n.position.distance_squared_to(p.position)
			if d < best:
				best = d
				nearest = n
	for node in world.get_children():
		if node is Interactable and (node as Interactable).label_drawn():
			var n := node as Interactable
			var pinned := n == nearest or n is TravelPoint or n.goal_target or n.highlighted or n.hinted
			if not pinned and n.crowd_cap > 0.99:
				unpinned += 1
	world.queue_free()
	Settings.set_value("reduce_motion", old_rm)
	tree.root.size = old_size
	assert_true(unpinned <= 8, "unpinned plates shown: %d" % unpinned)
