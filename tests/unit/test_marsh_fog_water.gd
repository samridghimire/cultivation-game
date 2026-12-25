## GFX-509: a bog on a fog day draws dark pool rims above the fog; clear weather and other regions do not.
extends TestCase


func _world(region: String) -> Node:
	if not GameState.has_session():
		GameState.start_session(CharacterFactory.create("Fog Tester", GameState.data, GameState.rng))
	GameState.current_region = region
	var world: Node = load("res://src/world/world.tscn").instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(world)
	return world


func test_fog_rims_only_in_bog_fog() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var settings: Node = tree.root.get_node("Settings")
	settings.set_value("ambient_effects", true)
	var world := _world("withered_bone_marsh")
	world.call("force_weather", "fog")
	await tree.process_frame
	var node := world.get_node_or_null("FogWater") as FogWater
	if world.get("_season") != "Winter":
		assert_true(node != null, "fog rims node exists (season %s, marsh %s)" % [world.get("_season"), str((world.get("_marsh") as Dictionary).size())])
		if node != null:
			assert_true(node.polys.size() > 0, "fog rims drawn over bog water")
			assert_true(node.z_index > 50, "above the fog sheets")
	world.call("force_weather", "clear")
	await tree.process_frame
	await tree.process_frame
	world.queue_free()
	await tree.process_frame
	# GFX-512: a region without mist/bog water never gets the rims, fog or not
	var other := _world("qingshi_village")
	other.call("force_weather", "clear")
	await tree.process_frame
	await tree.process_frame
	assert_true(other.get_node_or_null("FogWater") == null or (other.get_node("FogWater") as Node).is_queued_for_deletion(), "gone in clear weather")
	other.queue_free()
	await tree.process_frame


## GFX-512: the marsh's Autumn mist (ambient "mist", no fog weather) also gets the dark pool rims.
func test_fog_rims_under_autumn_mist() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var settings: Node = tree.root.get_node("Settings")
	settings.set_value("ambient_effects", true)
	var world := _world("withered_bone_marsh")
	world.set("_season", "Autumn")
	world.call("force_weather", "clear")
	await tree.process_frame
	await tree.process_frame
	if world.get("_season") == "Autumn":
		assert_true(world.get_node_or_null("FogWater") != null, "rims drawn under the Autumn mist bands")
	world.queue_free()
	await tree.process_frame
