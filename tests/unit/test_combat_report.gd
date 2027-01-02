extends TestCase
## WU-548: a friendly spar's report shows bars, a result block, no "Defeated" tag, and the bout's loser kneels.


func test_spar_result_lines() -> void:
	var a := Mentorship.spar_result_lines("Ma", true, PackedStringArray(["Iron Fist"]), 3, 2, PackedStringArray(["Iron Fist reaches level 2"]), "Ma nods: you graduate.")
	assert_eq(a[0], "You held your own.")
	assert_true(a.has("Iron Fist: +3 practice"))
	assert_true(a.has("Ma nods: you graduate."))
	var b := Mentorship.spar_result_lines("Ma", false, PackedStringArray(), 3, 0)
	assert_eq(b.size(), 1)
	assert_eq(b[0], "Ma got the better of you.")


func test_spar_report_shows_stage_result_and_kneel() -> void:
	var old: Variant = (Engine.get_main_loop() as SceneTree).root.get_node("Settings").get_value("animate_fights")
	(Engine.get_main_loop() as SceneTree).root.get_node("Settings").set_value("animate_fights", false)
	var r := CombatReport.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(r)
	r.show_fight("Ma", false, PackedStringArray(["Round 1: a.", "Round 2: b."]), "", PackedStringArray(), [[40, 30], [38, 20]], 40, 30, true)
	r.show_spar_result(PackedStringArray(["Ma got the better of you.", "Iron Fist: +3 practice"]))
	assert_true(r._stage.visible)
	assert_true(r._stage.is_kneeling(0))
	assert_false(r._stage.is_kneeling(1))
	assert_false(r._stage.is_fallen(0) or r._stage.is_fallen(1), "nobody lies defeated in a spar")
	var text := r._log.get_parsed_text()
	assert_true(text.contains("got the better of you") and text.contains("Iron Fist: +3 practice"))
	assert_true(r._log.custom_minimum_size.y <= CombatReport.log_room(720.0) + 1.0, "fits 1280x720")
	r.queue_free()
	(Engine.get_main_loop() as SceneTree).root.get_node("Settings").set_value("animate_fights", old)


## WU-700: a finished report's log is as tall as its text (+ padding), for 3 and 6 lines.
func test_log_shrinks_to_content() -> void:
	var settings: Node = (Engine.get_main_loop() as SceneTree).root.get_node("Settings")
	var old: Variant = settings.get_value("animate_fights")
	settings.set_value("animate_fights", false)
	for n in [3, 6]:
		var r := CombatReport.new()
		(Engine.get_main_loop() as SceneTree).root.add_child(r)
		var lines := PackedStringArray()
		for i in n:
			lines.append("Round %d: you strike the boar." % (i + 1))
		r.show_fight("Boar", true, lines, "", PackedStringArray(["+1 Boar Hide"]), [], 0, 0, false)
		var want := float(r._log.get_content_height()) + CombatReport.LOG_PAD
		assert_true(absf(r._log.custom_minimum_size.y - maxf(want, 48.0)) < 1.0, "log fits %d lines: %s vs %s" % [n, r._log.custom_minimum_size.y, want])
		assert_true(r._log.custom_minimum_size.y < CombatReport.log_height(n + 5), "tighter than the row estimate")
		r.queue_free()
	settings.set_value("animate_fights", old)


## WU-892: a 3-line report card is shorter than a 12-line one, and both fit 1280x800.
func test_card_height_follows_lines() -> void:
	var settings: Node = (Engine.get_main_loop() as SceneTree).root.get_node("Settings")
	var old: Variant = settings.get_value("animate_fights")
	settings.set_value("animate_fights", false)
	var heights: Array[float] = []
	for n in [3, 12]:
		var r := CombatReport.new()
		(Engine.get_main_loop() as SceneTree).root.add_child(r)
		var lines := PackedStringArray()
		for i in n:
			lines.append("Round %d: you strike the boar." % (i + 1))
		r.show_fight("Boar", true, lines, "", PackedStringArray(), [], 0, 0, false)
		r.show_every_blow()
		heights.append(r._log.custom_minimum_size.y)
		assert_true(r._log.custom_minimum_size.y <= CombatReport.log_room(800.0) + 1.0, "%d lines fit 1280x800" % n)
		r.queue_free()
	assert_true(heights[0] < heights[1], "3-line card is shorter: %s vs %s" % [heights[0], heights[1]])
	settings.set_value("animate_fights", old)


## WU-848: while a fight plays, the log starts at four rows and grows with each revealed line.
func test_log_grows_with_lines_while_playing() -> void:
	var settings: Node = (Engine.get_main_loop() as SceneTree).root.get_node("Settings")
	var old: Variant = settings.get_value("animate_fights")
	settings.set_value("animate_fights", true)
	var r := CombatReport.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(r)
	var lines := PackedStringArray()
	var trace: Array = []
	for i in 10:
		lines.append("Round %d: you strike the boar for 5." % (i + 1))
		trace.append([100, 100 - 5 * (i + 1)])
	r.show_fight("Boar", true, lines, "", PackedStringArray(), trace, 100, 100, false)
	assert_true(r.playing, "playing")
	assert_eq(r._log.custom_minimum_size.y, CombatReport.log_height(CombatReport.PLAY_MIN_ROWS), "starts at four rows")
	for i in 7:
		r.tick()
	assert_eq(r._log.custom_minimum_size.y, CombatReport.log_height(7), "grows with seven lines")
	r.skip()
	r.queue_free()
	settings.set_value("animate_fights", old)


func test_bar_text() -> void:  # WU-741
	assert_eq(CombatReport.bar_text(176, 200), "176 / 200")
	assert_eq(CombatReport.bar_text(-4, 90), "0 / 90")


func test_bar_text_color() -> void:  # WU-743
	assert_eq(CombatReport.bar_text_color(1.0), Color("#2a1d10"), "dark over the fill")
	assert_eq(CombatReport.bar_text_color(0.0), Color.WHITE, "white over the empty track")
	assert_true(CombatReport.bar_text_is_dark(0.5))
	assert_false(CombatReport.bar_text_is_dark(0.49))


## WU-878: the resolved report shows a short recap, no hp or style clause, and no slash FX over the foe.
func test_recap_line_is_short() -> void:
	var gd := GameData.new()
	var c := CharacterData.new()
	var enemy := {"id": "x", "name": "Foe", "hp": 10, "attack": 1, "defense": 0, "realm": "mortal"}
	var line := CombatReport.recap_line(c, gd, enemy)
	assert_true(line.begins_with("Your odds were "))
	assert_false(line.contains(" · ") or line.contains("hp"))
	enemy["friendly"] = true
	assert_eq(CombatReport.recap_line(c, gd, enemy), "")


func test_finished_report_shows_recap_and_no_fx() -> void:
	var settings: Node = (Engine.get_main_loop() as SceneTree).root.get_node("Settings")
	var old: Variant = settings.get_value("animate_fights")
	settings.set_value("animate_fights", false)
	var r := CombatReport.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(r)
	r.recap = "Your odds were Easy (95 in 100) on Auto."
	r.show_fight("Boar", true, PackedStringArray(["Round 1: a.", "Round 2: b."]), "", PackedStringArray(), [[40, 30], [38, 0]], 40, 30, false, "Your odds before the fight: Easy, 95 in 100, close: you would finish near 25 of 50 hp.")
	assert_eq(r._rated.text, r.recap)
	assert_false(r._stage.has_active_fx())
	r._stage.blow(1)
	assert_true(r._stage.has_active_fx())
	r._stage.clear_fx()
	assert_false(r._stage.has_active_fx())
	r.queue_free()
	settings.set_value("animate_fights", old)
