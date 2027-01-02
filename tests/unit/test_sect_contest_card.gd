extends TestCase
## SectContestCard (WU-611): the outer-sect contest as a moment. Ladder, odds, offer from the hall, a result card per bout.

func _frames(n: int = 4) -> void:
	for i in n:
		await (Engine.get_main_loop() as SceneTree).process_frame


func _setup(hud_out: Array) -> Node:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	gs.player.alignment = 0
	gs.player.realm_index = maxi(gs.player.realm_index, 1)
	gs.join_sect("azure_cloud_sect")
	gs.player.sect["reported"] = true
	var contest: Dictionary = gs.data.sects["azure_cloud_sect"].contest
	root.get_node("GameClock").total_days = (int(contest["month"]) - 1) * Calendar.DAYS_PER_MONTH
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	hud_out.append(hud)
	return gs


func _teardown(gs: Node, hud: CanvasLayer) -> void:
	gs.end_session()
	hud.get_parent().remove_child(hud)
	hud.free()


func test_pure_text() -> void:
	assert_eq(SectContestCard.prize_text({"contribution": 10, "spirit_stones": 15}), "10 contribution, 15 spirit stones")
	assert_eq(SectContestCard.prize_text({}), "no prize")
	assert_eq(SectContestCard.result_subtitle({"round": 2, "rounds": 3, "won": true}), "Round 2 of 3: won")
	assert_true(SectContestCard.result_text({"round": 2, "won": false, "foe": "Boxer"}).contains("You placed in round 2"))
	assert_true(SectContestCard.result_text({"round": 3, "won": true, "foe": "Boxer", "prize": {"contribution": 40}, "next_foe": ""}).contains("every round"))


func test_card_lists_the_ladder_and_odds() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	var card: SectContestCard = hud.get("_sect_contest_card")
	assert_true(card.open(gs.player, gs.data, gs.get_node("/root/GameClock").total_days))
	var t := card.all_text()
	assert_true(t.contains("outer-sect contest"), t)
	assert_true(t.contains("Round 1:") and t.contains("Round 3:"), t)
	assert_true(t.contains(" in 100)"), t)
	await _frames()
	assert_true(card.enter_button().has_focus() or card.back_button().has_focus(), "a button holds focus")
	_teardown(gs, hud)


func test_offer_opens_card_and_wrong_month_does_not() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	var card: SectContestCard = hud.get("_sect_contest_card")
	gs.offer_sect_contest()
	await _frames()
	assert_true(card.visible)
	assert_true(hud.call("_is_blocking"))
	card.close()
	assert_false(gs.player.sect.has("contest_year"), "Not yet enters nothing")
	gs.get_node("/root/GameClock").total_days = 0
	gs.offer_sect_contest()
	await _frames()
	assert_false(card.visible, "no card outside the contest month")
	_teardown(gs, hud)


func test_enter_queues_a_result_card_per_bout() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	var card: SectContestCard = hud.get("_sect_contest_card")
	gs.offer_sect_contest()
	await _frames()
	card.enter_button().pressed.emit()
	await _frames(6)
	assert_eq(int(gs.player.sect["contest_year"]), Calendar.year_of(gs.get_node("/root/GameClock").total_days))
	# Dismiss whatever cards open (combat report, results) until the queue is empty; at least one result card shows.
	var saw_result := false
	var report: Control = hud.get("_combat_report")
	for i in 20:
		if report.visible:
			report.call("_finish")  # skip the fight animation
			report.close()
		elif (hud.get("_dialogue") as Control).visible:  # an unrelated story talk can open after the fight
			hud.get("_dialogue").close()
		elif card.visible:
			saw_result = saw_result or card.all_text().contains("Round ")
			card.back_button().pressed.emit()
		await _frames(3)
	assert_true(saw_result, "a bout result card was shown")
	_teardown(gs, hud)


func test_hall_row_action_is_the_offer() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hall: Node = load("res://src/world/interactables/sect_hall.gd").new()
	var found := false
	for o: Dictionary in hall.get_options():
		if String(o.get("label", "")).contains("contest"):
			found = true
			assert_eq(o["action"], gs.offer_sect_contest)
	assert_true(found)
	hall.free()
	_teardown(gs, out[0])


func test_rival_in_the_final_round() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	var rival := Rivals.spawn(gs.player, gs.npcs, gs.data, seeded_rng(6), "qingshi_village")
	rival.realm_index = gs.player.realm_index
	rival.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	var card: SectContestCard = hud.get("_sect_contest_card")
	var days: int = gs.get_node("/root/GameClock").total_days
	assert_true(card.open(gs.player, gs.data, days, UIStyle.ACCENT, rival))
	var t := card.all_text()
	assert_true(t.contains("Your rival %s waits in the final round." % rival.name), t)
	var lines := SectContestCard.ladder_lines(gs.player, gs.data, 0, rival)
	assert_true(lines[lines.size() - 1].contains(rival.name), lines[lines.size() - 1])
	assert_false(lines[0].contains(rival.name))
	card.close()
	# No rival in the sect: the generic ladder and no rival line.
	rival.sect = {}
	assert_true(card.open(gs.player, gs.data, days, UIStyle.ACCENT, rival))
	assert_false(card.all_text().contains("waits in the final round"))
	card.close()
	# Result card naming the rival as the next foe.
	card.open_result("Azure", {"round": 2, "rounds": 3, "won": true, "foe": "Boxer", "prize": {}, "next_foe": rival.name, "next_rival": true, "next_chance": 0.5})
	assert_true(card.all_text().contains("Your rival %s waits in the final round." % rival.name))
	assert_true(SectContestCard.result_text({"round": 3, "won": false, "foe": rival.name, "rival": true}).contains("Your rival " + rival.name))
	card.close()
	_teardown(gs, hud)


func test_arena_mode_follows_the_bout_result() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	var card: SectContestCard = hud.get("_sect_contest_card")
	assert_true(card.open(gs.player, gs.data, gs.get_node("/root/GameClock").total_days))
	assert_eq(card.arena().mode, "ready")
	card.open_result("Azure", {"round": 1, "rounds": 3, "won": true, "foe": "Boxer", "prize": {}, "next_foe": "X"})
	assert_eq(card.arena().mode, "won")
	card.open_result("Azure", {"round": 2, "rounds": 3, "won": false, "foe": "Boxer"})
	assert_eq(card.arena().mode, "lost")
	assert_true(card.arena().foe_look.is_empty(), "a plain foe uses the default look")
	_teardown(gs, hud)


func test_rival_round_names_and_looks_like_the_rival() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	var card: SectContestCard = hud.get("_sect_contest_card")
	var rival := CharacterFactory.create("Han", gs.data, seeded_rng(9), "male")
	rival.id = "test_rival"
	gs.npcs["test_rival"] = rival
	card.open_result("Azure", {"round": 3, "rounds": 3, "won": true, "foe": "Han", "rival": true, "foe_person": "test_rival", "prize": {}, "next_foe": ""})
	assert_false(card.arena().foe_look.is_empty(), "the foe wears the rival's look")
	assert_eq(card.arena().rival_name, "Han")
	assert_true(card.all_text().to_lower().contains("your rival han"), card.all_text())
	card.open_result("Azure", {"round": 3, "rounds": 3, "won": false, "foe": "Han", "rival": true, "foe_person": "test_rival"})
	assert_true(card.all_text().contains("beats you"), card.all_text())
	_teardown(gs, hud)


func test_champion_pure_text() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.player.alignment = 0
	gs.player.realm_index = maxi(gs.player.realm_index, 1)
	gs.join_sect("azure_cloud_sect")
	var total := SectContestCard.total_prize(gs.player, gs.data)
	assert_true(int(total["contribution"]) > 0, "rounds' prizes add up")
	assert_eq(SectContestCard.champion_title("Azure Cloud Sect"), "Champion of the Azure Cloud Sect contest")
	assert_true(SectContestCard.champion_text(total, true).contains("Word will reach your friends."))
	assert_false(SectContestCard.champion_text(total, false).contains("Word will reach"))
	gs.end_session()


func _bout(round_n: int, won: bool, next_foe: String) -> Dictionary:
	return {"round": round_n, "rounds": 3, "won": won, "foe": "Foe", "prize": {"contribution": 5}, "next_foe": next_foe, "next_chance": 0.5}


func test_champion_card_only_after_a_full_win() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	var card: SectContestCard = hud.get("_sect_contest_card")
	var bus := gs.get_node("/root/EventBus")
	# A partial run (won round 1, lost round 2) never shows the champion card.
	bus.sect_contest_bout.emit("azure_cloud_sect", _bout(1, true, "Next"))
	bus.sect_contest_bout.emit("azure_cloud_sect", _bout(2, false, ""))
	for i in 6:
		await _frames(3)
		if card.visible:
			assert_false(card.all_text().contains("Champion of"), "no champion card on a partial run")
			card.back_button().pressed.emit()
	# A full win: the last bout card, then the champion card, which grabs focus.
	bus.sect_contest_bout.emit("azure_cloud_sect", _bout(3, true, ""))
	var saw_champion := false
	for i in 8:
		await _frames(3)
		if card.visible:
			if card.all_text().contains("Champion of"):
				saw_champion = true
				assert_true(card.back_button().has_focus(), "champion card grabs focus")
				assert_eq(card.arena().mode, "champion")
			card.back_button().pressed.emit()
	assert_true(saw_champion, "champion card shown after a full win")
	_teardown(gs, hud)


func test_entry_card_has_a_tactic_row_that_cycles() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	var card: SectContestCard = hud.get("_sect_contest_card")
	assert_true(card.open(gs.player, gs.data, gs.get_node("/root/GameClock").total_days))
	var row := card.tactic_row()
	assert_true(row != null, "entry card has a TacticRow")
	var before: String = gs.player.combat_tactic
	row.pressed.emit()
	assert_true(gs.player.combat_tactic != before, "pressing the row changes the tactic")
	await _frames()
	assert_true(card.tactic_row() != null and card.tactic_row().text.contains("Tactic:"))
	card.open_result("Azure Cloud Sect", {"round": 1, "rounds": 3, "won": true, "foe": "Boxer", "prize": {}, "next_foe": "Second", "next_chance": 0.5})
	assert_true(card.tactic_row() == null, "result cards have no row: the bouts are already fought")
	card.open_champion("Azure Cloud Sect", {}, false)
	assert_true(card.tactic_row() == null)
	_teardown(gs, hud)


## WU-874: one bout at a time. Confirming fights round 1 only; the card shows the next foe's row and both buttons.
func _between_card(out: Array) -> Array:
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	var card: SectContestCard = hud.get("_sect_contest_card")
	gs.offer_sect_contest()
	await _frames()
	return [gs, hud, card]


func _settle_to_between(hud: CanvasLayer, card: SectContestCard) -> bool:
	var report: Control = hud.get("_combat_report")
	for i in 20:
		if report.visible:
			report.call("_finish")
			report.close()
		elif (hud.get("_dialogue") as Control).visible:
			hud.get("_dialogue").close()
		elif card.visible and card.is_between():
			return true
		await _frames(3)
	return false


func test_between_bouts_card_has_row_and_buttons() -> void:
	var out: Array = []
	var r: Array = await _between_card(out)
	var gs: Node = r[0]
	var hud: CanvasLayer = r[1]
	var card: SectContestCard = r[2]
	card.enter_button().pressed.emit()
	await _frames(6)
	var settled: bool = await _settle_to_between(hud, card)
	assert_true(settled, "the seeded first bout is won, so the between-bout card shows")  # reviewer: assert, never guard
	if not settled:
		_teardown(gs, hud)
		return
	assert_true(gs.contest_in_progress())
	assert_eq(int(gs.contest_run["index"]), 1, "one bout fought")
	assert_true(card.tactic_row() != null, "the next foe's tactic row")
	# WU-888: the foe's name is its own row under the art, clear of the stage.
	var cap: Label = card.foe_caption()
	assert_true(cap.visible and cap.text != "", "the foe caption shows")
	assert_false(cap.get_global_rect().intersects(card.arena().get_global_rect()), "caption clear of the stage art")
	assert_eq(card.enter_button().text, "Next bout")
	assert_eq(card.back_button().text, "Bow out")
	var before: String = gs.player.combat_tactic
	card.tactic_row().pressed.emit()
	assert_true(gs.player.combat_tactic != before, "the row cycles the tactic")
	# Esc/B asks first; No keeps the card, Yes ends the run with 1 round won.
	card.back_button().pressed.emit()
	assert_true(card.is_confirming() and card.all_text().contains("Bow out of the contest?"))
	assert_eq(card.back_button().text, "No")
	card.back_button().pressed.emit()
	assert_false(card.is_confirming())
	assert_true(gs.contest_in_progress())
	card.back_button().pressed.emit()
	card.enter_button().pressed.emit()  # Yes
	await _frames(4)
	assert_false(gs.contest_in_progress())
	assert_eq(int(gs.player.contest_record.get("outer", {}).get("last_rounds_won", -1)), 1, "1 round won")
	_teardown(gs, hud)


func test_next_bout_fights_round_two() -> void:
	var out: Array = []
	var r: Array = await _between_card(out)
	var gs: Node = r[0]
	var hud: CanvasLayer = r[1]
	var card: SectContestCard = r[2]
	card.enter_button().pressed.emit()
	await _frames(6)
	var settled: bool = await _settle_to_between(hud, card)
	assert_true(settled, "the seeded first bout is won, so the between-bout card shows")  # reviewer: assert, never guard
	if not settled:
		_teardown(gs, hud)
		return
	card.enter_button().pressed.emit()  # Next bout
	await _frames(4)
	assert_true(int(gs.contest_run.get("index", 2)) >= 2 or not gs.contest_in_progress(), "round 2 was fought")
	_teardown(gs, hud)


func test_a_saved_run_reopens_the_between_card() -> void:
	var out: Array = []
	var gs := _setup(out)
	var hud: CanvasLayer = out[0]
	await _frames()
	gs.begin_sect_contest()
	gs.contest_run["index"] = 1
	gs.contest_run["won"] = 1
	hud.call("resume_contest_card")
	await _frames(3)
	var card: SectContestCard = hud.get("_sect_contest_card")
	assert_true(card.visible and card.is_between(), "card reopens for a run under way")
	assert_true(card.all_text().contains("The contest goes on"), card.all_text())
	assert_true(card.tactic_row() != null)
	_teardown(gs, hud)


## WU-882: the round pips read won / next / ahead, with the stakes line under them.
func test_pip_states_pure() -> void:
	assert_eq(Array(SectContestCard.pip_states(1, 3)), ["won", "next", "ahead"])
	assert_eq(Array(SectContestCard.pip_states(0, 2)), ["next", "ahead"])


func test_between_card_shows_pips_and_stakes() -> void:
	var out: Array = []
	var r: Array = await _between_card(out)
	var gs: Node = r[0]
	var hud: CanvasLayer = r[1]
	var card: SectContestCard = r[2]
	var rounds: int = int(Sects.contest_def(gs.player, gs.data).get("rounds", 0))
	gs.contest_run = {"index": 1, "won": 1, "kind": "outer", "beaten_by": ""}  # round 1 won, as after a bout
	card.open_result("Azure Cloud Sect", {"round": 1, "rounds": rounds, "won": true, "more": true, "foe": "Boar", "prize": {},
		"next_foe": "Boar", "next_chance": 0.5})
	assert_true(card.is_between())
	assert_eq(card.pip_count(), rounds, "one pip per round")
	assert_true(rounds >= 2)
	assert_eq(card.pip_state(0), "won")
	assert_eq(card.pip_state(1), "next")
	assert_eq(card.pip_state(rounds - 1), "next" if rounds == 2 else "ahead")
	assert_true(card.stakes_text().begins_with("Round 2 of %d" % rounds), card.stakes_text())
	gs.contest_run = {}
	_teardown(gs, hud)


func test_pulse_skipped_with_reduce_motion() -> void:
	var old: Variant = Settings.get_value("reduce_motion")
	for on in [true, false]:
		Settings.set_value("reduce_motion", on)
		var card := SectContestCard.new()
		card.call("_fill_pips", 1, 3)
		assert_eq(card.pip_pulsed(), not on, "pulse runs only without reduce_motion")
		card.free()
	Settings.set_value("reduce_motion", old)


func test_style_line_three_states() -> void:  # WU-888
	var data := GameData.new()
	var c := CharacterData.new()
	var foe := {"id": "wu888_foe", "name": "Taishi Hanyan", "title": "Taishi Hanyan", "proper_name": true, "style": "brute"}
	assert_eq(SectContestCard.style_line(c, data, foe), "You have not seen Taishi Hanyan fight.")
	c.watched_foes.append("wu888_foe")
	var watched := SectContestCard.style_line(c, data, foe)
	assert_true(watched.begins_with("From the stands: Taishi Hanyan fights like a brute"), watched)
	c.fought_foes["wu888_foe"] = true
	assert_false(SectContestCard.style_line(c, data, foe).begins_with("From the stands"))
	assert_eq(SectContestCard.style_line(c, data, {"id": "x", "name": "Boxer"}), "", "a plain foe has no line")
