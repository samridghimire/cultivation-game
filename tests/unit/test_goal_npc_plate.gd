extends TestCase
## WU-715: the person the first-goal card names always shows a name plate.


func _open_qingshi() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	tree.root.size = Vector2i(1280, 800)
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = "qingshi_village"
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	Interactable.labels_dimmed = false  # WU-828: the opening dream hides plates; these check the world after it closes
	world.call("_spread_on_screen")
	return world


func _mo(world: Node) -> Interactable:
	for node in world.get_children():
		if node is Interactable and node.get("npc_id") == "elder_mo":
			return node as Interactable
	return null


func _close(world: Node) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	world.queue_free()
	tree.root.get_node("GameState").end_session()
	await tree.process_frame
	await tree.process_frame


## Day 1: Elder Mo's plate is drawn, readable, and touches no other drawn plate or body but his own.
func test_elder_mo_plate_shows_on_day_one() -> void:
	var world := await _open_qingshi()
	var mo := _mo(world)
	var view: Rect2 = world.get_canvas_transform().affine_inverse() * world.get_viewport_rect()
	assert_true(mo.goal_target, "the goal card names Elder Mo")
	assert_true(mo.label_drawn(), "Elder Mo's plate is drawn")
	assert_eq(mo.label_text(), "Elder Mo")
	var r := mo.drawn_label_rect(view)
	for node in world.get_children():
		if node is Interactable and node != mo and (node as Interactable).label_drawn():
			var n := node as Interactable
			assert_false(n.drawn_label_rect(view).intersects(r), "'%s' plate overlaps Elder Mo's" % n.label_text())
			if n.is_person():
				assert_false(Interactable.person_figure_rect(n).intersects(r), "%s's body is under Elder Mo's plate" % n.label_text())
	await _close(world)


## Once the goal moves on, Elder Mo is an ordinary villager again (no forced priority).
func test_priority_ends_with_the_goal() -> void:
	var world := await _open_qingshi()
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.world_flags["talked_elder_mo"] = true
	world.call("_spread_on_screen")
	assert_false(_mo(world).goal_target, "no longer the goal target")
	await _close(world)
