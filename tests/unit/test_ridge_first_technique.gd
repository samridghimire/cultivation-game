extends TestCase
## SIM-279: a newcomer to Myriad Peaks Ridge is told to ask Sage Wen, and the ask works (choose "Would you show me?" then "Thank you").


func _newcomer() -> Node:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Tester", gs.data, seeded_rng(7))
	c.techniques = {}
	gs.start_session(c)
	gs.pending_event = ""
	gs.current_region = "myriad_peaks_ridge"
	return gs


func test_goal_names_the_ridge_sage() -> void:
	var gs := _newcomer()
	assert_eq(Guidance.local_first_teacher(gs.player, gs.data, "myriad_peaks_ridge", gs.world_flags, gs.npc_favor), "Wen Qingxu", "the ridge's free teacher")


func test_sage_wen_teaches_through_the_show_me_choice() -> void:
	var gs := _newcomer()
	gs.start_dialogue("sage_wen")
	var shown := false
	for ch: Dictionary in gs.dialogue_view().get("choices", []):
		if String(ch.get("label", "")).contains("Would you show me"):
			gs.choose_dialogue(int(ch["index"]))
			shown = true
			break
	assert_true(shown, "the greeting offers the lesson")
	for ch: Dictionary in gs.dialogue_view().get("choices", []):
		if String(ch.get("label", "")).contains("(Learn "):
			gs.choose_dialogue(int(ch["index"]))
			break
	if gs.in_dialogue():
		gs.end_dialogue()
	assert_true(gs.player.techniques.has("basic_breathing"), "Basic Breathing learned from Sage Wen")
