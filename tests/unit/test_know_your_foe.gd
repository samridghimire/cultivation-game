extends TestCase
## SIM-404: a foe's style is something you learn by fighting it (style_known / style_clause / losses_by_foe).


func _qr3() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = 3
	return c


func _styled() -> Dictionary:
	return {"id": "t_brute", "name": "Brute Foe", "realm": "mortal", "stage": 2, "hp": 240, "attack": 35, "defense": -30, "style": "brute"}


func test_clause_plain_unknown_and_known() -> void:
	var c := _qr3()
	var plain := {"id": "t_plain", "name": "Plain", "realm": "mortal", "stage": 1, "hp": 50, "attack": 5, "defense": 0}
	assert_eq(Combat.style_clause(c, data(), plain), "")
	var foe := _styled()
	assert_eq(Combat.style_clause(c, data(), foe), "style unknown until you fight it")
	assert_false(Combat.style_known(c, "t_brute"))
	c.losses_by_foe["t_brute"] = 1
	assert_true(Combat.style_known(c, "t_brute"))
	assert_eq(Combat.style_clause(c, data(), foe), "fights like a brute: Guard counters it")
	var c2 := _qr3()
	c2.wins_by_foe["t_brute"] = 1
	assert_true(Combat.style_known(c2, "t_brute"))


func test_losses_round_trip_and_old_dict() -> void:
	var c := new_character()
	c.losses_by_foe["wild_boar"] = 2
	assert_eq(int(CharacterData.from_dict(c.to_dict()).losses_by_foe.get("wild_boar", 0)), 2)
	var d := c.to_dict()
	d.erase("losses_by_foe")
	assert_eq(CharacterData.from_dict(d).losses_by_foe, {})


func test_card_clause_hidden_until_style_known() -> void:
	var c := _qr3()
	var foe := _styled()
	data().enemies["t_brute"] = foe
	var chance := Combat.win_chance(c, data(), foe)
	var entries: Array[Dictionary] = [{"text": "Fair fight: Brute Foe", "chance": chance, "enemy_id": "t_brute"}]
	Guidance._add_tactic_clause(entries, c, data())
	assert_false(entries[0].has("tactic"), "no leak before a fight")
	c.losses_by_foe["t_brute"] = 1
	var entries2: Array[Dictionary] = [{"text": "Fair fight: Brute Foe", "chance": chance, "enemy_id": "t_brute"}]
	Guidance._add_tactic_clause(entries2, c, data())
	data().enemies.erase("t_brute")
	assert_true(entries2[0].has("tactic"), "clause after one loss: %s" % [entries2[0]])


func _rooted_npc(roots: Dictionary) -> CharacterData:
	var n := new_character()
	n.id = "t_rooted"
	n.name = "Rooted"
	n.spiritual_roots = roots
	return n


func test_person_foe_style_from_strongest_root() -> void:
	var d := data()
	assert_eq(String(Karma.npc_enemy(_rooted_npc({"fire": 60, "water": 20}), d).get("style", "")), "brute")
	assert_eq(String(Karma.npc_enemy(_rooted_npc({"earth": 50}), d).get("style", "")), "armored")
	assert_eq(String(Karma.npc_enemy(_rooted_npc({"water": 50, "wood": 50}), d).get("style", "")), "swift", "tie: wood before water, both swift")
	assert_eq(String(Karma.npc_enemy(_rooted_npc({"metal": 40, "fire": 40}), d).get("style", "")), "brute")
	var plain := Karma.npc_enemy(_rooted_npc({}), d)
	assert_false(plain.has("style"))


func test_style_by_element_validation() -> void:
	var d := data()
	var saved: Dictionary = d.person_foe_style_by_element
	var errs := d.load_errors.size()
	d.person_foe_style_by_element = {"fire": "nimble"}
	d._validate()
	assert_true(d.load_errors.size() > errs)
	d.load_errors.resize(errs)
	d.person_foe_style_by_element = saved


func test_draw_marks_style_known_but_spar_does_not() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Integration", gs.data, seeded_rng(4242))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	var foe := {"id": "t_wall", "name": "Wall", "realm": "mortal", "stage": 0, "hp": 900000, "attack": -100, "defense": 900000, "style": "armored", "techniques": [], "rewards": {}}
	assert_false(Combat.style_known(c, "t_wall"))
	var spar := foe.duplicate()
	spar["spar"] = true
	gs.fight_enemy(spar)
	assert_false(Combat.style_known(c, "t_wall"), "a spar teaches nothing")
	gs.fight_enemy(foe)
	assert_true(Combat.style_known(c, "t_wall"), "a draw or escape marks the style known")
	assert_true(Combat.style_clause(c, gs.data, foe).contains("Press counters"))
	assert_false(c.losses_by_foe.has("t_wall"), "a draw is not a loss")
	assert_eq(CharacterData.from_dict(c.to_dict()).fought_foes, c.fought_foes)
	gs.end_session()


func test_auto_tactic_resolves_by_known_style() -> void:  # SIM-411
	var c := _qr3()
	var foe := _styled()
	c.combat_tactic = "auto"
	assert_eq(Combat.effective_tactic(c, data(), foe), "steady")  # unknown style
	c.losses_by_foe["t_brute"] = 1
	assert_eq(Combat.effective_tactic(c, data(), foe), "guard")  # known brute
	var plain := {"id": "t_plain", "name": "Plain", "realm": "mortal", "stage": 1, "hp": 50, "attack": 5, "defense": 0}
	assert_eq(Combat.effective_tactic(c, data(), plain), "steady")
	c.combat_tactic = "press"
	assert_eq(Combat.effective_tactic(c, data(), foe), "press")


func test_auto_rates_and_fights_like_guard_when_known() -> void:  # SIM-411
	var c := _qr3()
	var foe := _styled()
	c.losses_by_foe["t_brute"] = 1
	assert_eq(Combat.win_chance_with(c, data(), foe, "auto"), Combat.win_chance_with(c, data(), foe, "guard"))
	c.combat_tactic = "auto"
	var r := Combat.resolve(c, data(), foe, seeded_rng())
	assert_true(String(r["log"][0] if r.has("log") and r["log"] is Array else str(r)).contains("on guard") or str(r).contains("on guard"))
	assert_eq(c.combat_tactic, "auto")
	var unknown := _qr3()
	assert_eq(Combat.win_chance_with(unknown, data(), foe, "auto"), Combat.win_chance_with(unknown, data(), foe, "steady"))


func test_auto_loss_cost_and_best_tactic_skips_auto() -> void:  # SIM-411
	var c := _qr3()
	c.inventory = {"spirit_stone": 100}
	var foe := _styled()
	c.combat_tactic = "auto"
	assert_eq(Combat.defeat_stones_lost(c, data(), foe), 20)
	c.losses_by_foe["t_brute"] = 1
	assert_eq(Combat.defeat_stones_lost(c, data(), foe), 10)
	assert_false(Combat.best_tactic(c, data(), foe) == "auto")


func test_auto_validation_and_save() -> void:  # SIM-411
	var d := data()
	d.load_errors = []
	d.combat_tactics["auto"]["attack"] = 1.0
	d._validate_combat()
	var found := false
	for e in d.load_errors:
		if String(e).contains("auto must not have"):
			found = true
	d.combat_tactics["auto"].erase("attack")
	d.load_errors = []
	assert_true(found)
	var c := new_character()
	c.combat_tactic = "auto"
	assert_eq(CharacterData.from_dict(c.to_dict()).combat_tactic, "auto")


func test_eye_reads_style_when_unsealed() -> void:  # SIM-412
	var c := _qr3()
	var foe := _styled()
	assert_eq(Combat.style_clause(c, data(), foe), "style unknown until you fight it")
	assert_false(Combat.style_seen(c, data(), "t_brute"))
	c.artifact_functions.append(Appraisal.FUNCTION)
	assert_true(Combat.style_seen(c, data(), "t_brute"))
	assert_false(Combat.style_known(c, "t_brute"))
	var clause := Combat.style_clause(c, data(), foe)
	assert_true(clause.begins_with("the Eye reads it: fights like a brute"), clause)
	assert_true(clause.length() <= 64, clause)
	c.combat_tactic = "auto"
	assert_eq(Combat.effective_tactic(c, data(), foe), "guard")
	c.wins_by_foe["t_brute"] = 1
	assert_eq(Combat.style_clause(c, data(), foe), "fights like a brute: Guard counters it")


func test_watched_foe_counts_as_known() -> void:  # SIM-430
	var c := _qr3()
	assert_false(Combat.style_known(c, "t_brute"))
	c.watched_foes.append("t_brute")
	assert_true(Combat.style_known(c, "t_brute"))
	assert_eq(Combat.style_clause(c, data(), _styled()), "fights like a brute: Guard counters it")
	var back := CharacterData.from_dict(c.to_dict())
	assert_eq(back.watched_foes, c.watched_foes)
	var d := c.to_dict()
	d.erase("watched_foes")
	assert_eq(CharacterData.from_dict(d).watched_foes.size(), 0)
