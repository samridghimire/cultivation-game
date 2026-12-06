extends TestCase
## WU-713: friend cards show a pack face (PortraitBox) when the person has a pack sheet, and still build without one.

const NPC_SCRIPT := preload("res://src/world/interactables/npc.gd")


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _start() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))


func test_face_for_id_handles_unknown_and_empty() -> void:
	_start()
	assert_true(NPC_SCRIPT.face_for_id("") == null)
	assert_true(NPC_SCRIPT.face_for_id("no_such_person") == null)


func test_every_card_builds_for_each_npc() -> void:
	_start()
	var ids: Array = GameState.data.npcs.keys().slice(0, 8)
	ids.append("no_such_person")
	for id in ids:
		var sid := String(id)
		var scene := FriendSceneCard.new()
		_root().add_child(scene)
		scene.open(sid, "Name", "text")
		assert_true(scene.visible)
		var face := NPC_SCRIPT.face_for_id(sid)
		assert_eq(scene.get("_portrait").get_child(0).texture != null, true, "scene card has a portrait for " + sid)
		if face != null:
			assert_eq(scene.get("_portrait").get_child(0).texture, face, "pack face on the scene card for " + sid)
		scene.queue_free()
		var thanks := FriendThanksCard.new()
		_root().add_child(thanks)
		thanks.open(sid, "Name", GameState.data.items.keys()[0])
		assert_true(thanks.face_box() != null)
		assert_eq(thanks.face_box().visible, face != null)
		thanks.queue_free()
		var letter := LetterCard.new()
		_root().add_child(letter)
		letter.open(sid, "Name", "hello")
		assert_true(letter.face_box() != null)
		assert_eq(letter.face_box().visible, face != null)
		letter.queue_free()
		var aid := FriendAidCard.new()
		_root().add_child(aid)
		aid.open(sid, "Name", "Pill", true)
		assert_eq(aid.face_box().visible, face != null)
		aid.queue_free()
		var med := FriendMeditationCard.new()
		_root().add_child(med)
		if GameState.npcs.has(sid):
			med.open(sid, "Name")
			assert_eq(med.face_box().visible, face != null)
		med.queue_free()
