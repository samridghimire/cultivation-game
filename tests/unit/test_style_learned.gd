extends TestCase
## WU-866: the first real fight with a styled foe reveals its style; the fight window then offers the counter.

const BRUTE := {"id": "t_brute", "name": "Test Brute", "realm": "mortal", "stage": 1, "hp": 5, "attack": 1, "defense": 0, "speed": 0, "style": "brute", "techniques": [], "rewards": {}}


func _gs() -> Node:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	gs.player.realm_index = 1
	gs.player.stage = 3
	return gs


func test_first_fight_reveals_style_second_does_not() -> void:
	var gs := _gs()
	gs.fight_enemy(BRUTE.duplicate())
	assert_eq(gs.last_fight_style_learned, "brute")
	gs.fight_enemy(BRUTE.duplicate())
	assert_eq(gs.last_fight_style_learned, "", "already known")
	gs.end_session()


func test_spar_and_plain_foe_teach_nothing() -> void:
	var gs := _gs()
	var spar := BRUTE.duplicate()
	spar["spar"] = true
	gs.fight_enemy(spar)
	assert_eq(gs.last_fight_style_learned, "")
	var plain := BRUTE.duplicate()
	plain.erase("style")
	plain["id"] = "t_plain"
	gs.fight_enemy(plain)
	assert_eq(gs.last_fight_style_learned, "")
	gs.end_session()


func _report(gs: Node) -> CombatReport:
	var r := CombatReport.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(r)
	r.style_learned = "brute"
	r.show_fight("Test Brute", true, PackedStringArray(["Round 1: a."]), "", PackedStringArray(), [], 0, 0, false)
	r.skip()
	return r


func test_report_offers_the_counter_on_steady() -> void:
	var gs := _gs()
	gs.player.combat_tactic = "steady"
	var r := _report(gs)
	var use := r._counter_buttons.get_node_or_null("UseCounter") as Button
	assert_true(use != null and use.text == "Use Guard", "Use Guard button")
	assert_true(r._counter_line.text.contains("fights like a brute: Guard counters it."), r._counter_line.text)
	assert_true(r._counter_buttons.get_node_or_null("UseAuto") != null)
	use.pressed.emit()
	assert_eq(gs.player.combat_tactic, "guard")
	assert_eq(r._counter_line.text, "Tactic set: Guard.")
	assert_eq(r._counter_buttons.get_child_count(), 0)
	r.queue_free()
	gs.end_session()


func test_report_on_auto_shows_only_the_line() -> void:
	var gs := _gs()
	gs.player.combat_tactic = "auto"
	var r := _report(gs)
	assert_true(r._counter_box.visible)
	assert_true(r._counter_line.text.ends_with("(Auto will use it next time.)"), r._counter_line.text)
	assert_eq(r._counter_buttons.get_child_count(), 0)
	r.queue_free()
	gs.end_session()


func test_report_hidden_when_counter_already_set() -> void:
	var gs := _gs()
	gs.player.combat_tactic = "guard"
	var r := _report(gs)
	assert_false(r._counter_box.visible)
	r.queue_free()
	gs.end_session()
