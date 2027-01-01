extends TestCase
## SIM-396: fight tactics (Press / Steady / Guard) shift Combat.stats and the fight ratings.

const GLASS := {"id": "t_glass", "name": "Glass Foe", "realm": "mortal", "stage": 2, "hp": 100, "attack": 60, "defense": 0}
const HEAVY := {"id": "t_heavy", "name": "Heavy Foe", "realm": "mortal", "stage": 2, "hp": 500, "attack": 20, "defense": -20}


func _qr3() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = 3
	return c


func test_press_and_guard_scale_stats() -> void:
	var c := _qr3()
	var steady := Combat.stats(c, data())
	c.combat_tactic = "press"
	var press := Combat.stats(c, data())
	var tactics: Dictionary = data().combat_tactics
	assert_eq(press["attack"], roundi(steady["attack"] * float(tactics["press"]["attack"])))
	assert_eq(press["defense"], roundi(steady["defense"] * float(tactics["press"]["defense"])))
	c.combat_tactic = "guard"
	var guard := Combat.stats(c, data())
	assert_eq(guard["attack"], roundi(steady["attack"] * float(tactics["guard"]["attack"])))
	assert_eq(guard["defense"], roundi(steady["defense"] * float(tactics["guard"]["defense"])))
	assert_eq(guard["max_hp"], steady["max_hp"])


func test_unknown_tactic_is_steady() -> void:
	var c := _qr3()
	var steady := Combat.stats(c, data())
	c.combat_tactic = "bogus"
	assert_eq(Combat.stats(c, data()), steady)


func test_rating_key_differs_by_tactic() -> void:
	var c := _qr3()
	var a := Combat.rating_key(c, data())
	c.combat_tactic = "press"
	assert_true(a != Combat.rating_key(c, data()))


func test_press_beats_guard_on_a_glass_foe_and_guard_on_a_heavy_hitter() -> void:
	var c := _qr3()
	assert_gt(Combat.win_chance_with(c, data(), GLASS, "press"), Combat.win_chance_with(c, data(), GLASS, "guard"))
	assert_gt(Combat.win_chance_with(c, data(), HEAVY, "guard"), Combat.win_chance_with(c, data(), HEAVY, "press"))


func test_win_chance_with_restores_the_tactic() -> void:
	var c := _qr3()
	c.combat_tactic = "guard"
	Combat.win_chance_with(c, data(), GLASS, "press")
	assert_eq(c.combat_tactic, "guard")


func test_best_tactic_is_steady_when_it_does_not_matter() -> void:
	var c := _qr3()
	c.realm_index = 2
	assert_eq(Combat.best_tactic(c, data(), data().enemies["wild_boar"]), "steady")


func test_best_tactic_picks_the_winning_stance() -> void:
	var c := _qr3()
	assert_eq(Combat.best_tactic(c, data(), GLASS), "press")
	assert_eq(Combat.best_tactic(c, data(), HEAVY), "guard")


func test_opening_line_names_the_tactic() -> void:
	var c := _qr3()
	var boar: Dictionary = data().enemies["wild_boar"]
	c.combat_tactic = "press"
	var press := "\n".join(Combat.resolve(c, data(), boar, seeded_rng(3))["log"])
	assert_true(press.contains(", pressing hard."), press)
	c.combat_tactic = "steady"
	var plain := "\n".join(Combat.resolve(c, data(), boar, seeded_rng(3))["log"])
	assert_false(plain.contains("pressing hard") or plain.contains("on guard"))


func test_character_round_trips_the_tactic() -> void:
	var c := new_character()
	assert_eq(c.combat_tactic, "steady")
	c.combat_tactic = "guard"
	assert_eq(CharacterData.from_dict(c.to_dict()).combat_tactic, "guard")
	var d := c.to_dict()
	d.erase("combat_tactic")
	assert_eq(CharacterData.from_dict(d).combat_tactic, "steady")


func test_tactics_block_without_steady_is_a_load_error() -> void:
	var d := data()
	var saved: Dictionary = d.combat_tactics
	var errors_before := d.load_errors.size()
	d.combat_tactics = {"press": saved["press"]}
	d._validate_combat()
	var added := d.load_errors.size() - errors_before
	d.combat_tactics = saved
	d.load_errors.resize(errors_before)
	assert_gt(added, 0)


## SIM-397: the card's fight line names a better tactic, once, only on a rated (not Easy, not Deadly) line.
func _tactic_entry(c: CharacterData, foe: Dictionary) -> Array[Dictionary]:
	data().enemies[foe["id"]] = foe
	var chance := Combat.win_chance(c, data(), foe)
	var entries: Array[Dictionary] = [{"text": "Fair fight: %s" % foe["name"], "chance": chance, "enemy_id": foe["id"]}]
	Guidance._add_tactic_clause(entries, c, data())
	data().enemies.erase(foe["id"])
	return entries


func test_hint_names_press_for_a_glass_foe() -> void:
	var c := _qr3()
	var foe := {"id": "t_glass2", "name": "Glass Foe", "realm": "mortal", "stage": 2, "hp": 80, "attack": 45, "defense": 30}
	var e := _tactic_entry(c, foe)
	assert_true(String(e[0].get("tactic", "")).begins_with("(Press: "), "got %s" % [e[0]])
	assert_true(String(e[0]["text"]).ends_with(String(e[0]["tactic"])))


func test_hint_names_guard_for_a_heavy_hitter() -> void:
	var c := _qr3()
	var foe := {"id": "t_heavy2", "name": "Heavy Foe", "realm": "mortal", "stage": 2, "hp": 250, "attack": 35, "defense": -30}
	var e := _tactic_entry(c, foe)
	assert_true(String(e[0].get("tactic", "")).begins_with("(Guard: "), "got %s" % [e[0]])


func test_hint_absent_on_an_easy_fight() -> void:
	var c := _qr3()
	c.realm_index = 2
	var boar: Dictionary = data().enemies["wild_boar"]
	var entries: Array[Dictionary] = [{"text": "Easy fight: boar", "chance": 0.97, "enemy_id": "wild_boar"}]
	Guidance._add_tactic_clause(entries, c, data())
	assert_false(entries[0].has("tactic"))
	assert_true(not boar.is_empty())


# --- SIM-398: foe styles ---

func _plain() -> Dictionary:
	return {"id": "t_plain", "name": "Wild Boar", "realm": "mortal", "stage": 2, "hp": 40, "attack": 10, "defense": 5}


func test_brute_hits_harder_and_guards_less() -> void:
	var plain := Combat.enemy_stats(_plain(), data())
	var f := _plain()
	f["style"] = "brute"
	var brute := Combat.enemy_stats(f, data())
	assert_true(brute["attack"] > plain["attack"])
	assert_true(brute["defense"] < plain["defense"])


func test_swift_and_armored_stats() -> void:
	var plain := Combat.enemy_stats(_plain(), data())
	var f := _plain()
	f["style"] = "swift"
	var swift := Combat.enemy_stats(f, data())
	assert_true(swift["speed"] >= plain["speed"])
	assert_true(swift["max_hp"] <= plain["max_hp"])
	f["style"] = "armored"
	var armored := Combat.enemy_stats(f, data())
	assert_true(armored["defense"] > plain["defense"])
	assert_true(armored["speed"] <= plain["speed"])


func test_tactic_counter_map() -> void:
	assert_eq(Combat.tactic_counter("brute", data()), "guard")
	assert_eq(Combat.tactic_counter("armored", data()), "press")
	assert_eq(Combat.tactic_counter("swift", data()), "guard")
	assert_eq(Combat.tactic_counter("", data()), "")


func test_loss_advice_clause_present_and_absent() -> void:
	var c := _qr3()
	var f := _plain()
	f["style"] = "brute"
	var lost := {"victory": false, "draw": false, "escaped": false}
	assert_true(Combat.loss_advice(c, data(), f, lost).begins_with("It fights like a brute: try Guard."))
	c.combat_tactic = "guard"
	assert_false(Combat.loss_advice(c, data(), f, lost).contains("fights like"))
	assert_false(Combat.loss_advice(_qr3(), data(), _plain(), lost).contains("fights like"))


func test_style_line_once_for_styled_foes_only() -> void:
	var f := _plain()
	f["style"] = "armored"
	var r := Combat.resolve(_qr3(), data(), f, seeded_rng())
	assert_eq(String(r["log"][1]), "The Wild Boar fights like an armored.")
	var n := 0
	for line in r["log"]:
		if String(line).contains("fights like"):
			n += 1
	assert_eq(n, 1)
	var plain := Combat.resolve(_qr3(), data(), _plain(), seeded_rng())
	for line in plain["log"]:
		assert_false(String(line).contains("fights like"))


func test_tactic_row_label_shows_loss() -> void:  # SIM-413
	var c := _qr3()
	c.combat_tactic = "guard"
	c.inventory = {"spirit_stone": 40}
	var foe := {"id": "t_foe", "name": "Foe", "realm": "mortal", "stage": 2, "hp": 100, "attack": 20, "defense": 0}
	var label := Combat.tactic_row_label(c, data(), foe)
	assert_true(label.begins_with("Tactic: Guard \u00b7 "), label)
	assert_true(label.contains("\u00b7 a loss: -"), label)
	assert_true(label.length() <= 60, label)
	var spar := foe.duplicate()
	spar["spar"] = true
	assert_false(Combat.tactic_row_label(c, data(), spar).contains("a loss"))
	var lethal := foe.duplicate()
	lethal["lethal"] = true
	assert_true(Combat.tactic_row_label(c, data(), lethal).ends_with("a loss may kill you"))


func test_loss_advice_reads_multiplier() -> void:  # SIM-413
	var c := _qr3()
	var d := data()
	var foe := {"id": "t_foe", "name": "Foe", "realm": "mortal", "stage": 2, "hp": 100, "attack": 20, "defense": 0}
	var lost := {"victory": false, "draw": false}
	var out := {"notes": PackedStringArray(["-5 Spirit Stone"])}
	c.combat_tactic = "guard"
	d.combat_tactics["guard"]["loss_stones_mult"] = 0.5
	assert_true(Combat.loss_advice(c, d, foe, lost, out).contains("Guard: losses halved"))
	d.combat_tactics["guard"]["loss_stones_mult"] = 0.7
	assert_true(Combat.loss_advice(c, d, foe, lost, out).contains("Guard: losses x0.7"))
	d.combat_tactics["guard"]["loss_stones_mult"] = 0.75
	assert_true(Combat.loss_advice(c, d, foe, lost, out).contains("losses cut by a quarter"))
	d.combat_tactics["guard"]["loss_stones_mult"] = 1.25
	assert_true(Combat.loss_advice(c, d, foe, lost, out).contains("Guard: losses a quarter worse"))
	d.combat_tactics["guard"]["loss_stones_mult"] = 0.5


## SIM-421: a strike line over the cap comes back without its flourish.
func test_long_strike_line_drops_flourish() -> void:
	var c := _qr3()
	var d := data()
	d.combat_tactics["press"]["strike_phrases"] = ["x".repeat(40)]
	c.combat_tactic = "press"
	d.combat_tactics["press"]["log_phrase"] = ""
	var foe := {"id": "t_foe", "name": "Long Named Foe Of The Ninth Hollow Mountain Pass", "realm": "mortal", "stage": 1, "hp": 400, "attack": 1, "defense": 0}
	var res := Combat.resolve(c, d, foe, seeded_rng(3))
	for line in res["log"]:
		if String(line).begins_with("You strike"):
			assert_true(String(line).length() <= Combat.MAX_LOG_LINE, String(line))
			assert_false(String(line).contains("xxxx"), "the flourish is dropped on a long line")


func test_tactic_row_names_auto_pick_and_loss_phrase() -> void:  # SIM-424
	var c := _qr3()
	c.combat_tactic = "auto"
	c.inventory = {"spirit_stone": 40}
	var foe := {"id": "t_brute", "name": "Brute", "realm": "mortal", "stage": 2, "hp": 100, "attack": 20, "defense": 0, "style": "brute"}
	assert_true(Combat.tactic_row_label(c, data(), foe).begins_with("Tactic: Auto \u00b7"), "unknown style")
	c.fought_foes["t_brute"] = true
	var counter := Combat.effective_tactic(c, data(), foe)
	assert_true(counter != "steady")
	var label := Combat.tactic_row_label(c, data(), foe)
	assert_true(label.begins_with("Tactic: Auto (%s) \u00b7" % String(data().combat_tactics[counter]["name"])), label)
	c.combat_tactic = "guard"
	assert_true(Combat.loss_cost_text(c, data(), foe).contains("(halved)"), Combat.loss_cost_text(c, data(), foe))
	assert_eq(Combat.loss_mult_short(1.0), "")
	assert_eq(Combat.loss_mult_short(0.5), "halved")
	assert_eq(Combat.loss_mult_short(1.25), "+25%")
	assert_eq(Combat.loss_mult_short(0.75), "-25%")
	assert_eq(Combat.loss_mult_short(0.8), "x0.8")
	for fid in data().enemies:
		var e: Dictionary = data().enemies[fid].duplicate()
		e["id"] = fid
		for tid in data().combat_tactics:
			c.combat_tactic = tid
			assert_true(Combat.tactic_row_label(c, data(), e).length() <= 60, "%s/%s" % [fid, tid])
