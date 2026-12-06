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


func test_pooled_face_follows_home_region_not_current_region() -> void:
	_start()
	var home := ""
	var id := ""
	for nid: String in GameState.npcs:
		var c: CharacterData = GameState.npcs[nid]
		if GameState.data.npcs.has(nid) or not c.is_rogue() or c.realm_index != 0 or c.age_years() < 12:
			continue
		if c.home_region != "" and not Sprites.pool(c.home_region).is_empty():
			home = c.home_region
			id = nid
			break
	if id == "":
		return  # no pooled villager in this seed
	var expected := NPC_SCRIPT.pool_prefix_of(id)
	var saved: String = GameState.current_region
	for rid: String in GameState.data.regions:
		if rid != home:
			GameState.current_region = rid
			assert_eq(NPC_SCRIPT.pool_prefix_of(id), expected, "a villager keeps one face away from %s (now in %s)" % [home, rid])
	GameState.current_region = saved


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
