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
	assert_eq(press["attack"], roundi(steady["attack"] * 1.2))
	assert_eq(press["defense"], roundi(steady["defense"] * 0.8))
	c.combat_tactic = "guard"
	var guard := Combat.stats(c, data())
	assert_eq(guard["attack"], roundi(steady["attack"] * 0.9))
	assert_eq(guard["defense"], roundi(steady["defense"] * 2.0))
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
