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
