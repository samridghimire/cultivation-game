extends TestCase
## DialogueWindow renders GameState.dialogue_view() and drives choose_dialogue.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func test_choice_label_shows_lock_reason() -> void:
	assert_eq(DialogueWindow.choice_label({"label": "Hi", "disabled": false, "reason": ""}), "Hi")
	assert_eq(DialogueWindow.choice_label({"label": "Gift", "disabled": true, "reason": "Need 10 stones"}), "Gift  (Need 10 stones)")


func test_window_renders_and_advances_conversation() -> void:
	var gs := _gs()
	gs.start_session(new_character())
	gs.npc_favor["elder_mo"] = 5  # WU-568: the village talk opens with his first favor
	gs.start_dialogue("elder_mo")
	var window := DialogueWindow.new()
	window.open()
	assert_true(window.visible)
	var view: Dictionary = gs.dialogue_view()
	assert_eq(window.speaker_text(), view["speaker"])
	assert_eq(window.line_text(), view["text"])
	var buttons := window.choice_buttons()
	assert_eq(buttons.size(), view["choices"].size())
	# "What lies beyond the village?" leads to another node, so the window stays open with new text.
	var world_index := -1
	for i in view["choices"].size():
		if view["choices"][i]["label"].begins_with("What lies beyond"):
			world_index = i
	assert_true(world_index >= 0)
	buttons[world_index].pressed.emit()
	assert_true(window.visible)
	assert_eq(window.line_text(), gs.dialogue_view()["text"])
	assert_true(window.line_text() != view["text"])
	gs.end_dialogue()
	window.open()
	assert_false(window.visible)
	window.free()


func test_window_closes_when_conversation_ends() -> void:
	var gs := _gs()
	gs.start_session(new_character())
	gs.start_dialogue("elder_mo")
	var window := DialogueWindow.new()
	window.open()
	var closed := [false]
	window.closed.connect(func(): closed[0] = true)
	var view: Dictionary = gs.dialogue_view()
	for i in view["choices"].size():
		if view["choices"][i]["label"].begins_with("Farewell"):
			window.choice_buttons()[i].pressed.emit()
	assert_eq(gs.dialogue_npc, "")
	assert_false(window.visible)
	assert_true(closed[0])
	window.free()


func test_window_plays_a_story_event() -> void:
	var gs := _gs()
	gs.start_session(new_character())
	gs.start_pending_event()
	var window := DialogueWindow.new()
	window.open()
	assert_true(window.visible, "an event without an NPC opens the window")
	assert_eq(window.line_text(), gs.dialogue_view()["text"])
	window.choice_buttons()[0].pressed.emit()
	assert_true(window.visible, "the event continues to its next node")
	assert_eq(window.speaker_text(), "The Creation Artifact")
	gs.end_dialogue()
	gs.end_session()
	window.free()


## WU-833: the opening dream is speakerless with a night village strip; no blank speaker band.
func test_speakerless_node_hides_speaker_and_scene_shows_strip() -> void:
	var gs := _gs()
	gs.start_session(new_character())
	gs.start_pending_event()
	assert_true(gs.in_dialogue())
	var window := DialogueWindow.new()
	window.open()
	assert_false(window.speaker_visible(), "the dream has no speaker")
	assert_true(window.scene_visible(), "the dream shows the village strip")
	assert_true(window._scene.is_night())
	assert_eq(window._scene.look_kind, "roofs")
	window.choice_buttons()[0].pressed.emit()
	assert_true(window.speaker_visible(), "the artifact's voice has a speaker")
	assert_true(window.scene_visible())
	gs.end_dialogue()


func test_dialogue_validation_rejects_unknown_scene() -> void:
	var bad := {"id": "bad", "entries": [{"node": "a"}], "nodes": {"a": {"text": "x", "scene": "moon", "choices": []}}}
	var errors := Dialogue.validate(bad, data())
	assert_true(Array(errors).any(func(e: String) -> bool: return e.contains("unknown scene 'moon'")), str(errors))


func test_dialogue_scenes_match_encounter_scene_backdrops() -> void:
	var keys: Array = EncounterScene.LOOK_BACKDROPS.keys()
	keys.sort()
	var scenes: Array = Dialogue.SCENES.duplicate()
	scenes.sort()
	assert_eq(scenes, keys)
