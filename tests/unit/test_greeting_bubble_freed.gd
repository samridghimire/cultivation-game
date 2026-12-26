extends TestCase
## WU-809: a greeting bubble freed while the world still holds it must not break the name-plate layout.


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func test_freed_greeting_bubble_leaves_plates_laying_out() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs: Node = _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	var world: Node = load("res://src/world/world.tscn").instantiate()
	_root().add_child(world)
	var host: Interactable = null
	for child in world.get_children():
		if child is Interactable and child.is_person():
			host = child
			break
	assert_true(host != null, "a person to greet")
	var bubble: Control = VillagerGreeting.show_bubble(host, host.size.y, "Good day.", true)
	world.set("_greet_bubble", bubble)
	await tree.process_frame
	bubble.free()  # freed behind the world's back
	await tree.process_frame
	await tree.process_frame
	assert_true(world.get("_greet_bubble") == null or is_instance_valid(world.get("_greet_bubble")), "stale bubble dropped")
	var nodes: Array = []
	for child in world.get_children():
		if child is Interactable:
			nodes.append(child)
	world.call("_fade_labels", nodes, Rect2(-2000, -2000, 4000, 4000), Rect2())  # the name plates still lay out
	assert_true(nodes.size() > 0)
	_root().remove_child(world)
	world.free()
	await tree.process_frame
	gs.end_session()
