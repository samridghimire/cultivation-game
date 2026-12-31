extends TestCase


func test_all_enemies_and_techniques_load() -> void:
	assert_eq(data().load_errors.size(), 0, ", ".join(data().load_errors))
	assert_gt(data().enemies.size(), 0)
	assert_gt(data().techniques.size(), 0)


func test_higher_realm_means_stronger_stats() -> void:
	var c := new_character()
	var mortal := Combat.stats(c, data())
	c.realm_index = 1
	var refining := Combat.stats(c, data())
	assert_gt(refining["attack"], mortal["attack"])
	assert_gt(refining["max_hp"], mortal["max_hp"])


func test_resolve_does_not_mutate_character() -> void:
	var c := new_character()
	var before := c.to_dict()
	Combat.resolve(c, data(), data().enemies["mountain_bandit"], seeded_rng())
	assert_eq(c.to_dict(), before)


func test_resolve_is_deterministic_for_a_seed() -> void:
	var c := new_character()
	var a := Combat.resolve(c, data(), data().enemies["mountain_bandit"], seeded_rng(7))
	var b := Combat.resolve(c, data(), data().enemies["mountain_bandit"], seeded_rng(7))
	assert_eq(a["log"], b["log"])
	assert_eq(a["victory"], b["victory"])


func test_mortal_cannot_beat_foundation_beast() -> void:
	var c := new_character()
	for i in 20:
		assert_false(Combat.resolve(c, data(), data().enemies["cloud_eagle"], seeded_rng(i))["victory"])
	assert_eq(Combat.danger_label(c, data(), data().enemies["cloud_eagle"]), "Deadly")


func test_qi_refining_cultivator_beats_wild_boar() -> void:
	var c := new_character()
	c.realm_index = 1
	for i in 20:
		assert_true(Combat.resolve(c, data(), data().enemies["wild_boar"], seeded_rng(i))["victory"])
	assert_eq(Combat.danger_label(c, data(), data().enemies["wild_boar"]), "Weak")


func test_mortal_vs_boar_is_winnable() -> void:
	var c := new_character()
	var wins := 0
	for i in 50:
		if Combat.resolve(c, data(), data().enemies["wild_boar"], seeded_rng(i))["victory"]:
			wins += 1
	assert_gt(wins, 25, "an ordinary mortal should usually beat a boar")


func test_victory_grants_rewards() -> void:
	var c := new_character()
	var hides := c.item_count("boar_hide")
	var enemy: Dictionary = data().enemies["wild_boar"]
	var outcome := Combat.apply_outcome(c, data(), enemy, {"victory": true, "draw": false}, {}, seeded_rng())
	assert_false(outcome["died"])
	assert_eq(c.item_count("boar_hide"), hides + int(enemy["rewards"]["items"]["boar_hide"]))


func test_nonlethal_defeat_costs_stones_and_injures() -> void:
	var c := new_character()
	c.inventory = {"spirit_stone": 100}
	c.attributes["fortune"] = 10
	var outcome := Combat.apply_outcome(c, data(), data().enemies["mountain_bandit"], {"victory": false, "draw": false}, {}, seeded_rng())
	assert_false(outcome["died"])
	assert_eq(c.item_count("spirit_stone"), 80)
	assert_eq(outcome["days"], 1)
	assert_true(c.injuries.has(outcome["injury"]), "a non-lethal defeat at average fortune always injures")


func _lost_stones(tactic: String, seed_value: int = 3) -> int:
	var c := new_character()
	c.inventory = {"spirit_stone": 100}
	c.combat_tactic = tactic
	Combat.apply_outcome(c, data(), data().enemies["mountain_bandit"], {"victory": false, "draw": false}, {}, seeded_rng(seed_value))
	return 100 - c.item_count("spirit_stone")


func test_tactic_changes_stones_lost_on_defeat() -> void:  # SIM-410
	assert_eq(_lost_stones("steady"), 20)
	assert_eq(_lost_stones("guard"), 10)
	assert_eq(_lost_stones("press"), 25)


func test_tactic_scales_injury_chance() -> void:  # SIM-410
	var c := new_character()
	c.attributes["fortune"] = 10
	c.combat_tactic = "steady"
	var base := Injuries.chance(c, data(), "combat_defeat")
	c.combat_tactic = "guard"
	var enemy: Dictionary = data().enemies["mountain_bandit"]
	var injured := 0
	var steady_injured := 0
	for i in 200:
		var g := new_character()
		g.inventory = {"spirit_stone": 10}
		g.attributes["fortune"] = 10
		g.combat_tactic = "guard"
		if Combat.apply_outcome(g, data(), enemy, {"victory": false, "draw": false}, {}, seeded_rng(i))["injury"] != "":
			injured += 1
		var s := new_character()
		s.inventory = {"spirit_stone": 10}
		s.attributes["fortune"] = 10
		if Combat.apply_outcome(s, data(), enemy, {"victory": false, "draw": false}, {}, seeded_rng(i))["injury"] != "":
			steady_injured += 1
	assert_true(base > 0.0)
	assert_true(injured < steady_injured or base >= 1.0 and injured <= steady_injured, "guard injures less: %d vs %d" % [injured, steady_injured])


func test_tactic_does_not_change_lethal_defeat_or_spar() -> void:  # SIM-410
	var c := new_character()
	c.combat_tactic = "guard"
	assert_true(Combat.apply_outcome(c, data(), data().enemies["mist_wolf"], {"victory": false, "draw": false}, {}, seeded_rng())["died"])
	var spar: Dictionary = data().enemies["mountain_bandit"].duplicate()
	spar["spar"] = true
	c.inventory = {"spirit_stone": 100}
	assert_eq(Combat.defeat_stones_lost(c, data(), spar), 0)


func test_loss_advice_names_guard_halving() -> void:  # SIM-410
	var c := new_character()
	c.combat_tactic = "guard"
	var enemy: Dictionary = data().enemies["mountain_bandit"]
	var lost := {"victory": false, "draw": false}
	assert_true(Combat.loss_advice(c, data(), enemy, lost, {"notes": PackedStringArray(["-5 Spirit Stone"])}).contains("Guard halved your losses"))
	assert_false(Combat.loss_advice(c, data(), enemy, lost, {"notes": PackedStringArray()}).contains("halved"))


func test_validation_rejects_bad_loss_mult() -> void:  # SIM-410
	var d := data()
	d.load_errors = []
	d.combat_tactics["guard"]["loss_stones_mult"] = 3.0
	d._validate_combat()
	var found := false
	for e in d.load_errors:
		if String(e).contains("loss_stones_mult"):
			found = true
	d.combat_tactics["guard"]["loss_stones_mult"] = 0.5
	d.load_errors = []
	assert_true(found)


func test_friendly_defeat_never_injures() -> void:
	var enemy: Dictionary = data().enemies["mountain_bandit"].duplicate()
	enemy["spar"] = true
	enemy["friendly"] = true
	for i in 50:
		var c := new_character()
		c.inventory = {"spirit_stone": 100}
		var outcome := Combat.apply_outcome(c, data(), enemy, {"victory": false, "draw": false}, {}, seeded_rng(i))
		assert_eq(outcome["injury"], "")
		assert_eq(c.item_count("spirit_stone"), 100)
		assert_true(c.injuries.is_empty())


func test_lethal_defeat_kills() -> void:
	var c := new_character()
	var outcome := Combat.apply_outcome(c, data(), data().enemies["mist_wolf"], {"victory": false, "draw": false}, {}, seeded_rng())
	assert_true(outcome["died"])
	assert_true(outcome["cause"].contains("Mist Wolf"))


func test_combat_techniques_raise_attack() -> void:
	var c := new_character()
	var base: int = Combat.stats(c, data())["attack"]
	assert_true(Techniques.learn(c, data(), "iron_fist")["ok"])
	assert_gt(Combat.stats(c, data())["attack"], base)


func test_danger_label_matches_win_chance() -> void:
	var c := new_character()
	c.realm_index = 1
	c.stage = 8
	# A fight the player cannot win must never be rated better than Deadly.
	assert_eq(Combat.win_chance(c, data(), data().enemies["rogue_cultivator"]), 0.0)
	assert_eq(Combat.danger_label(c, data(), data().enemies["rogue_cultivator"]), "Deadly")


func test_win_chance_does_not_use_game_rng_or_mutate() -> void:
	var c := new_character()
	var before := c.to_dict()
	var a := Combat.win_chance(c, data(), data().enemies["mountain_bandit"])
	assert_eq(Combat.win_chance(c, data(), data().enemies["mountain_bandit"]), a)
	assert_eq(c.to_dict(), before)


func test_realm_training_strengthens_enemies_and_repeats_last_entry() -> void:
	var d := data()
	assert_false(d.enemy_realm_training.is_empty())
	var last: Dictionary = d.enemy_realm_training[-1]
	assert_eq(Combat.realm_training(d, d.realms.size() - 1), last, "higher realms use the last entry")
	var enemy := {"name": "x", "realm": "foundation_establishment", "stage": 0, "techniques": []}
	var saved := d.enemy_realm_training
	d.enemy_realm_training = []
	var untrained := Combat.enemy_stats(enemy, d)
	d.enemy_realm_training = saved
	var trained := Combat.enemy_stats(enemy, d)
	assert_gt(trained["attack"], untrained["attack"])
	assert_gt(trained["max_hp"], untrained["max_hp"])


func test_form_roll_stays_in_spread() -> void:
	var d := data()
	var rng := seeded_rng()
	for i in 50:
		var form := Combat.roll_form(d, rng)
		assert_true(form >= 1.0 - d.combat_form_spread and form <= 1.0 + d.combat_form_spread)
	var saved := d.combat_form_spread
	d.combat_form_spread = 0.0
	assert_eq(Combat.roll_form(d, rng), 1.0)
	d.combat_form_spread = saved


func test_combat_tuning_is_validated() -> void:
	var d := data()
	var saved_spread := d.combat_form_spread
	var saved_training := d.enemy_realm_training
	d.load_errors = []
	d.combat_form_spread = 1.5
	d.enemy_realm_training = [{"luck": 3}, 4]
	d._validate_combat()
	var errors := d.load_errors.duplicate()
	d.combat_form_spread = saved_spread
	d.enemy_realm_training = saved_training
	d.load_errors = []
	d._validate_combat()
	assert_eq(errors.size() - d.load_errors.size(), 3, ", ".join(errors))


func test_fight_log_names_people_without_an_article() -> void:
	var c := new_character()
	var boar: Dictionary = data().enemies["wild_boar"]
	assert_eq(Combat.foe_name(boar), "the Wild Boar")
	var person := {"name": "Lin Ren", "proper_name": true, "realm": "mortal", "stage": 0}
	assert_eq(Combat.foe_name(person), "Lin Ren")
	var log: PackedStringArray = Combat.resolve(c, data(), person, seeded_rng())["log"]
	assert_true(log[0].begins_with("You face Lin Ren."), log[0])
	for line in log:
		assert_false(line.contains("the Lin Ren"), line)
	var npc := new_character(99)
	npc.name = "Xue Yao"
	assert_eq(Combat.foe_name(Karma.npc_enemy(npc, data())), "Xue Yao", "NPC foes are people")


func test_resolve_starts_at_given_hp() -> void:
	var c := new_character()
	var full := Combat.resolve(c, data(), data().enemies["mountain_bandit"], seeded_rng(3))
	var low := Combat.resolve(c, data(), data().enemies["mountain_bandit"], seeded_rng(3), [], 2)
	assert_true(String(low["log"][0]).contains("You: 2 hp"))
	assert_true(int(low["player_hp"]) <= 2)
	assert_eq(low["player_max_hp"], full["player_max_hp"])
	var over := Combat.resolve(c, data(), data().enemies["mountain_bandit"], seeded_rng(3), [], 99999)
	assert_true(String(over["log"][0]).contains("You: %d hp" % full["player_max_hp"]))


func _foe(realm: String, stage: int, hp: int, attack: int, defense: int) -> Dictionary:
	return {"id": "t", "name": "Test Foe", "realm": realm, "stage": stage, "hp": hp, "attack": attack, "defense": defense, "speed": 0, "techniques": [], "rewards": {}}


func test_loss_advice_branches() -> void:
	var c := new_character()
	var lost := {"victory": false, "draw": false, "escaped": false}
	var d := data()
	assert_true(Combat.loss_advice(c, d, _foe("foundation_establishment", 0, 0, 0, 0), lost).contains("far above you"), Combat.loss_advice(c, d, _foe("foundation", 0, 0, 0, 0), lost))
	var p := Combat.stats(c, d)
	var hard := _foe("mortal", 0, 0, p["max_hp"] * 4, 0)
	assert_true(Combat.loss_advice(c, d, hard, lost).contains("hits too hard"), Combat.loss_advice(c, d, hard, lost))
	var tank := _foe("mortal", 0, 100000, 0, 100000)
	assert_true(Combat.loss_advice(c, d, tank, lost).contains("barely scratch"), Combat.loss_advice(c, d, tank, lost))
	var even := _foe("mortal", 0, 0, 0, 0)
	assert_true(Combat.loss_advice(c, d, even, lost).contains("stronger fighter today"), Combat.loss_advice(c, d, even, lost))
	for r in [{"victory": true, "draw": false}, {"victory": false, "draw": true}, {"victory": false, "draw": false, "escaped": true}]:
		assert_eq(Combat.loss_advice(c, d, even, r), "")


func test_odds_reason_branches() -> void:
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	var d := data()
	var far := Combat.odds_reason(c, d, _foe("qi_refining", 5, 0, 0, 0))
	assert_eq(far, "Far above you (Qi Refining, 6th Layer)")
	assert_true(far.length() <= 48)
	var p := Combat.stats(c, d)
	assert_eq(Combat.odds_reason(c, d, _foe("qi_refining", 0, 0, p["max_hp"] * 4, 0)), "It hits harder than you can take")
	assert_eq(Combat.odds_reason(c, d, _foe("qi_refining", 0, 100000, -1000, 100000)), "You barely scratch it")
	assert_eq(Combat.odds_reason(c, d, _foe("qi_refining", 0, -1000, -1000, 0)), "")
	var weak := _foe("mortal", 0, -1000, -1000, 0)
	assert_eq(Combat.odds_reason(c, d, weak), "Well below you")
	assert_eq(Combat.odds_reason(new_character(), d, weak), "")


func test_loss_advice_nudges_unreadied_talismans() -> void:
	var c := new_character()
	var lost := {"victory": false, "draw": false, "escaped": false}
	var even := _foe("mortal", 0, 0, 0, 0)
	c.inventory["fire_strike_talisman"] = 1
	assert_true(Combat.loss_advice(c, data(), even, lost).ends_with("Readied talismans can turn a fight."))
	CombatTalismans.ready_talisman(c, data(), "fire_strike_talisman")
	assert_false(Combat.loss_advice(c, data(), even, lost).contains("talisman"))


func test_log_names_attack_techniques() -> void:
	var plain := new_character()
	var log_plain := "\n".join(Combat.resolve(plain, data(), data().enemies["mountain_bandit"], seeded_rng())["log"])
	assert_false(log_plain.contains(" with "))
	var c := new_character()
	assert_true(Techniques.learn(c, data(), "iron_fist")["ok"])
	var log_known := "\n".join(Combat.resolve(c, data(), data().enemies["mountain_bandit"], seeded_rng())["log"])
	assert_true(log_known.contains("You strike with Iron Fist") or log_known.contains("You strike critically with Iron Fist"))


func test_enemy_techniques_named_in_log() -> void:
	var c := new_character()
	var lines: Array = Combat.resolve(c, data(), data().enemies["rogue_cultivator"], seeded_rng())["log"]
	assert_true("\n".join(lines).contains("attacks with Metal Edge Sword"))
	var plain: Array = Combat.resolve(c, data(), data().enemies["wild_boar"], seeded_rng())["log"]
	assert_true("\n".join(plain).contains("gores you") or "\n".join(plain).contains("charges you"))


func test_trace_matches_log_and_final_hp() -> void:
	var c := new_character()
	var r := Combat.resolve(c, data(), data().enemies["mountain_bandit"], seeded_rng())
	assert_eq(r["trace"].size(), r["log"].size())
	var last: Array = r["trace"][r["trace"].size() - 1]
	assert_eq(last[0], r["player_hp"])
	assert_eq(last[1], r["enemy_hp"])



# --- CMB-003: fights read with weight ----------------------------------------

func test_blow_phrase_thresholds() -> void:
	assert_eq(Combat.blow_phrase(1, 100), ": a glancing blow")
	assert_eq(Combat.blow_phrase(10, 100), "")
	assert_eq(Combat.blow_phrase(25, 100), ": a solid blow")
	assert_eq(Combat.blow_phrase(40, 100), ": a crushing blow")


func test_fight_log_has_weighted_blows_and_finishing_line() -> void:
	var c := new_character()
	var boar: Dictionary = data().enemies["wild_boar"].duplicate(true)
	var r := Combat.resolve(c, data(), boar, seeded_rng())
	var text := "\n".join(r["log"])
	assert_true(text.contains("blow"), text)
	var last := String(r["log"][r["log"].size() - 1])
	if r["victory"]:
		assert_true(last.contains("Wild Boar"), last)
	elif r["draw"] or r["escaped"]:
		assert_false(last.contains("does not rise"))
	else:
		assert_eq(last, "You are beaten down.")
	assert_eq(r["trace"].size(), r["log"].size())


func test_finishing_lines_by_outcome() -> void:
	var c := new_character()
	var weak: Dictionary = data().enemies["wild_boar"].duplicate(true)
	weak["attack"] = 1
	weak["hp"] = 1
	weak["spar"] = true
	var r := Combat.resolve(c, data(), weak, seeded_rng())
	if r["victory"]:
		assert_true(String(r["log"][r["log"].size() - 1]).ends_with("yields."))
	var deadly: Dictionary = data().enemies["wild_boar"].duplicate(true)
	deadly["lethal"] = true
	deadly["hp"] = 100000
	deadly["attack"] = 100000
	var r2 := Combat.resolve(c, data(), deadly, seeded_rng())
	assert_eq(String(r2["log"][r2["log"].size() - 1]), "You fall.")
	assert_eq(r2["trace"].size(), r2["log"].size())


func test_wording_does_not_change_the_fight() -> void:
	var c := new_character()
	var boar: Dictionary = data().enemies["wild_boar"]
	var a := Combat.resolve(c, data(), boar, seeded_rng())
	var b := Combat.resolve(c, data(), boar, seeded_rng())
	assert_eq(a["victory"], b["victory"])
	assert_eq(a["rounds"], b["rounds"])
	assert_eq(a["player_hp"], b["player_hp"])


func test_label_for_chance_bands() -> void:
	var cases := [[0.95, "Weak"], [0.9, "Weak"], [0.8, "Even"], [0.7, "Even"], [0.6, "Risky"], [0.5, "Risky"], [0.3, "Dangerous"], [0.15, "Dangerous"], [0.1, "Deadly"]]
	for pair: Array in cases:
		assert_eq(Combat.label_for_chance(pair[0]), pair[1], "chance %s" % pair[0])


func test_loss_advice_mentions_missing_fighting_style() -> void:
	var c := new_character()
	var lost := {"victory": false, "draw": false, "escaped": false}
	var foe := _foe("mortal", 0, 0, 0, 0)
	c.techniques = {}
	assert_true(Combat.loss_advice(c, data(), foe, lost).contains("no fighting style"))
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	assert_false(Combat.loss_advice(c, data(), foe, lost).contains("no fighting style"))


func test_loss_advice_body_art_wording() -> void:
	var c := new_character()
	var lost := {"victory": false, "draw": false, "escaped": false}
	c.techniques = {"stone_skin": {"level": 1, "xp": 0.0}}
	var advice := Combat.loss_advice(c, data(), _foe("mortal", 0, 0, 0, 0), lost)
	assert_true(advice.contains("no striking technique yet"), advice)


func test_loss_advice_suggests_practising_a_low_level_style() -> void:
	var c := new_character()
	var d := data()
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	var lost := {"victory": false, "draw": false, "escaped": false}
	var even := _foe("mortal", 0, 0, 0, 0)
	assert_true(Combat.loss_advice(c, d, even, lost).contains("Practising Iron Fist would raise your odds."))
	c.techniques["iron_fist"]["level"] = 3
	assert_false(Combat.loss_advice(c, d, even, lost).contains("Practising"))


func test_win_chance_is_cached_per_fingerprint() -> void:
	var c := new_character()
	var enemy: Dictionary = data().enemies["mountain_bandit"]
	var first := Combat.win_chance(c, data(), enemy)
	var sims := Combat._sim_count
	assert_eq(Combat.win_chance(c, data(), enemy), first)
	assert_eq(Combat._sim_count, sims, "second call must not simulate")


func test_fight_fingerprint_changes_with_technique_level() -> void:
	var c := new_character()
	c.techniques["common_qi_gathering"] = {"level": 1, "xp": 0.0}
	var before := Combat.fight_fingerprint(c)
	c.techniques["common_qi_gathering"]["level"] = 2
	assert_true(Combat.fight_fingerprint(c) != before)


func test_fingerprint_ignores_days_left_but_not_buff_strength_or_injury_kind() -> void:
	# PERF-028: a buff or injury ticking down a day is the same fighter; a different buff or injury is not.
	var c := new_character()
	Buffs.add(c, "rage", "Rage", 10, {"attack": 0.4})
	c.injuries = {"broken_ribs": 12}
	var before := Combat.fight_fingerprint(c)
	Buffs.pass_days(c, 3)
	c.injuries["broken_ribs"] = 9
	assert_eq(Combat.fight_fingerprint(c), before)
	Buffs.add(c, "rage", "Rage", 10, {"attack": 0.8})
	assert_true(Combat.fight_fingerprint(c) != before)
	Buffs.add(c, "rage", "Rage", 10, {"attack": 0.4})
	assert_eq(Combat.fight_fingerprint(c), before)
	c.injuries["cracked_skull"] = 5
	assert_true(Combat.fight_fingerprint(c) != before)


func test_buff_days_ticking_does_not_rerate_a_fight() -> void:
	var c := new_character()
	var enemy: Dictionary = data().enemies["mountain_bandit"]
	Buffs.add(c, "rage", "Rage", 10, {"attack": 0.4})
	var first := Combat.win_chance(c, data(), enemy)
	var sims := Combat._sim_count
	Buffs.pass_days(c, 1)
	assert_eq(Combat.win_chance(c, data(), enemy), first)
	assert_eq(Combat._sim_count, sims, "a buff losing a day must not simulate again")


func test_rejected_bounded_ratings_are_remembered() -> void:
	# PERF-028: a rating that gave up returns -1.0 again without simulating, and the exact chance is unchanged.
	var c := new_character()
	var enemy: Dictionary = data().enemies["mountain_bandit"]
	var d := data()
	var exact := Combat.win_chance(c, d, enemy)
	Combat._chance_cache.clear()
	var floor_chance := minf(1.0, exact + 0.2)
	assert_eq(Combat.win_chance_at_least(c, d, enemy, floor_chance), -1.0)
	var resolves := Combat._chance_cache.size()
	assert_eq(Combat.win_chance_at_least(c, d, enemy, floor_chance), -1.0)
	assert_eq(Combat._chance_cache.size(), resolves)
	assert_eq(Combat.win_chance(c, d, enemy), exact)


func test_win_chance_cache_clears_past_limit() -> void:
	var c := new_character()
	var enemy: Dictionary = data().enemies["mountain_bandit"]
	for i in Combat.CHANCE_CACHE_MAX + 5:
		c.attributes["fortune"] = 10 + i
		Combat.win_chance(c, data(), enemy, 1)
	assert_gt(Combat.CHANCE_CACHE_MAX + 1, Combat._chance_cache.size())


func test_power_mult_scales_scaled_stats_before_flat_bonus() -> void:
	var base := {"realm": "qi_refining", "stage": 3}
	var plain := Combat.enemy_stats(base, data())
	var strong := Combat.enemy_stats({"realm": "qi_refining", "stage": 3, "power_mult": 1.2}, data())
	assert_eq(strong["max_hp"], roundi(plain["max_hp"] * 1.2))
	assert_eq(strong["attack"], roundi(plain["attack"] * 1.2))
	assert_eq(strong["defense"], roundi(plain["defense"] * 1.2))
	assert_eq(strong["speed"], plain["speed"])
	var flat := Combat.enemy_stats({"realm": "qi_refining", "stage": 3, "power_mult": 1.2, "hp": 10}, data())
	assert_eq(flat["max_hp"], strong["max_hp"] + 10)
	assert_eq(Combat.enemy_stats({"realm": "qi_refining", "stage": 3, "power_mult": 1.0}, data()), plain)


func test_power_mult_out_of_range_is_a_load_error() -> void:
	var d := GameData.load_from_dir()
	d.enemies[d.enemies.keys()[0]]["power_mult"] = 2.0
	d.load_errors.clear()
	d._validate()
	var found := false
	for e in d.load_errors:
		if "power_mult must be a number in [0.5, 1.5]" in e:
			found = true
	assert_true(found, str(d.load_errors))


## GUIDE-156: the shown odds (RATING_SAMPLES fights) stay within 5 points of a 2000-fight estimate.
func test_win_chance_close_to_large_sample() -> void:
	var worst := 0.0
	for foe_id in ["mist_wolf", "iron_back_boar"]:
		for stage in [2, 4, 6]:
			var c := new_character()
			c.realm_index = 1
			c.stage = stage
			c.techniques["common_qi_gathering"] = {"level": 1, "xp": 0.0}
			var foe: Dictionary = data().enemies[foe_id]
			var gap := absf(Combat.win_chance(c, data(), foe) - Combat.win_chance(c, data(), foe, 2000))
			worst = maxf(worst, gap)
			assert_true(gap < 0.05, "%s stage %d off by %.3f" % [foe_id, stage, gap])


func _fake_result(victory: bool, hp: int, best: int, word: String = "solid blow") -> Dictionary:
	return {"victory": victory, "draw": false, "escaped": false, "rounds": 5, "player_hp": hp, "player_max_hp": 50, "best_blow": {"damage": best, "word": word}}


func test_summary_for_an_easy_win() -> void:
	var lines := Combat.summary(_fake_result(true, 26, 10, "a solid blow"), "the Wild Boar", 0.95)
	assert_eq(lines.size(), 2)
	assert_eq(lines[0], "You beat the Wild Boar in 5 exchanges, losing 24 hp.")
	assert_eq(lines[1], "Your best blow: a solid blow for 10.")


func test_summary_empty_for_a_fair_fight() -> void:
	assert_eq(Combat.summary(_fake_result(true, 26, 10), "the Wild Boar", 0.6).size(), 0)
	assert_eq(Combat.summary(_fake_result(false, 0, 10), "the Wild Boar", 0.6).size(), 0)


func test_summary_for_a_hopeless_loss() -> void:
	var lines := Combat.summary(_fake_result(false, 0, 3, ""), "the Mist Wolf", 0.05)
	assert_eq(lines.size(), 2)
	assert_true(lines[0].begins_with("You fell to the Mist Wolf in 5 exchanges"))
	assert_eq(lines[1], "Your best blow: a blow for 3.")


func test_resolve_reports_best_blow_and_summary_is_deterministic() -> void:
	var c := new_character()
	c.realm_index = 1
	var enemy: Dictionary = data().enemies["mountain_bandit"]
	var a := Combat.resolve(c, data(), enemy, seeded_rng())
	var b := Combat.resolve(c, data(), enemy, seeded_rng())
	assert_eq(a["best_blow"], b["best_blow"])
	assert_eq(Combat.summary(a, "the bandit", 0.95), Combat.summary(b, "the bandit", 0.95))


## QA-226: C-377 meant the hill dog as a fair fight for Qi Refining 2-3 (a starter with a style) and Deadly on layer 1.
func test_hill_dog_odds_follow_the_stage() -> void:
	var c := new_character()
	c.realm_index = data().realm_index_of("qi_refining")
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	var dog: Dictionary = data().enemies["hill_dog"]
	c.stage = 0
	assert_true(Combat.win_chance(c, data(), dog) < 0.35, "layer 1 should be a bad fight")
	c.stage = 3
	assert_gt(Combat.win_chance(c, data(), dog), 0.35, "layer 4 should be fair")
	assert_eq(Combat.odds_reason(c, data(), dog), "")
	var boar: Dictionary = data().enemies["wild_boar"]
	assert_eq(Combat.odds_reason(c, data(), boar), "Well below you")


func test_win_chance_at_least_matches_win_chance() -> void:
	# GUIDE-255: the early exit never changes a rating that reaches the floor, for every enemy and three builds.
	var d := data()
	for build in 3:
		var c := new_character()
		c.realm_index = build
		c.stage = 2 + build
		c.attributes["strength"] = 10 + 15 * build
		for id: String in d.enemies:
			var enemy: Dictionary = d.enemies[id]
			Combat._chance_cache.clear()
			var full := Combat.win_chance(c, d, enemy)
			Combat._chance_cache.clear()
			var early := Combat.win_chance_at_least(c, d, enemy, 0.7)
			if full >= 0.7:
				assert_eq(early, full, "%s build %d" % [id, build])
			else:
				assert_true(early < 0.7, "%s build %d" % [id, build])


func test_rating_key_ignores_stat_neutral_fields_but_not_attack() -> void:
	# PERF-029
	var a := new_character()
	var b := new_character()
	b.alignment = a.alignment + 5
	b.dao = {"sword": 3}
	assert_eq(Combat.rating_key(a, data()), Combat.rating_key(b, data()))
	b.attributes["constitution"] = int(b.attributes.get("constitution", 10)) + 5
	assert_true(Combat.rating_key(a, data()) != Combat.rating_key(b, data()), "a stat change must change the key")


func test_cached_rating_matches_uncached_for_random_fights() -> void:
	# PERF-029: the stats-keyed cache never changes a rating's value.
	var rng := seeded_rng(29)
	var ids: Array = data().enemies.keys()
	ids.sort()
	for i in 20:
		var c := new_character()
		c.realm_index = rng.randi_range(0, 2)
		c.attributes["constitution"] = rng.randi_range(3, 30)
		var enemy: Dictionary = data().enemies[ids[rng.randi_range(0, ids.size() - 1)]]
		Combat._chance_cache.clear()
		var fresh := Combat.win_chance(c, data(), enemy)
		var sims := Combat._sim_count
		assert_eq(Combat.win_chance(c, data(), enemy), fresh)
		assert_eq(Combat._sim_count, sims)
		var wins := 0
		var r := RandomNumberGenerator.new()
		r.seed = 1
		for k in Combat.RATING_SAMPLES:
			if Combat.resolve(c, data(), enemy, r, [], -1, true)["victory"]:
				wins += 1
		assert_eq(fresh, float(wins) / Combat.RATING_SAMPLES)


## SIM-191: a foe's repeated plain strikes read as varied verbs, the technique on round 1, crits and every third round.
func _fight_log(enemy: Dictionary, seed_value: int = 7) -> Dictionary:
	var c := new_character()
	c.realm_index = 2
	return Combat.resolve(c, data(), enemy, seeded_rng(seed_value))


func test_one_technique_foe_varies_its_strike_lines() -> void:
	var foe: Dictionary = data().enemies["rogue_cultivator"].duplicate(true)
	foe["techniques"] = ["metal_edge_sword_art"] if data().techniques.has("metal_edge_sword_art") else foe.get("techniques", [])
	var res := _fight_log(foe)
	var enemy_lines: Array[String] = []
	for l: String in res["log"]:
		if l.contains("(You: ") and not l.begins_with("You ") and l.contains(" for "):
			enemy_lines.append(l)
	if enemy_lines.size() >= 2:
		assert_true(enemy_lines[0].contains("attacks with ") or enemy_lines[0].contains("you"), enemy_lines[0])
		var plain := 0
		for l in enemy_lines:
			if not l.contains("attacks with "):
				plain += 1
		assert_gt(plain, 0, "some rounds use a verb: %s" % str(enemy_lines))


func test_strike_verb_is_deterministic_and_tag_aware() -> void:
	var wolf := {"id": "mist_wolf", "tags": ["beast"]}
	assert_true(Combat.strike_verb(wolf, 1) in ["bites you", "lunges at your throat"])
	assert_eq(Combat.strike_verb(wolf, 2), Combat.strike_verb(wolf, 2))
	assert_true(Combat.strike_verb({"id": "stone_ape", "tags": ["beast"]}, 3) in ["pounds you", "swipes at you"])
	assert_true(Combat.strike_verb({"id": "bandit"}, 1) in ["strikes you", "slashes at you"])
	assert_eq(Combat.strike_verb({"id": "x", "strike_verbs": ["only verb"]}, 5), "only verb")


func test_strike_verbs_validation_rejects_non_strings() -> void:
	var d := GameData.load_from_dir()
	d.enemies["wild_boar"] = d.enemies["wild_boar"].duplicate(true)
	d.enemies["wild_boar"]["strike_verbs"] = [5]
	d.load_errors.clear()
	d._validate()
	var found := false
	for e: String in d.load_errors:
		if e.contains("strike_verbs"):
			found = true
	assert_true(found)


func test_expected_hp_left_and_cost_clause() -> void:
	# SIM-381: a mortal vs a wild boar wins mostly, but at a cost; a weak foe costs nothing.
	var c := new_character()
	var boar: Dictionary = data().enemies["wild_boar"]
	var left := Combat.expected_hp_left(c, data(), boar)
	assert_gt(left, 0.0)
	assert_true(left < 1.0)
	var clause := Combat.odds_cost_clause(c, data(), boar)
	if left < Combat.COSTLY_HP_LEFT:
		assert_true(clause.begins_with("close: you would finish near "), clause)
		assert_true(clause.ends_with(" hp"), clause)
	else:
		assert_eq(clause, "")
	# a strong player has hp to spare against the same foe
	var strong := new_character()
	strong.realm_index = 1
	assert_eq(Combat.odds_cost_clause(strong, data(), boar), "")


func test_cost_clause_for_rounds_to_five() -> void:
	assert_eq(Combat.cost_clause_for(0.2, 50), "close: you would finish near 10 of 50 hp")
	assert_eq(Combat.cost_clause_for(0.5, 50), "")
	assert_eq(Combat.cost_clause_for(0.0, 50), "close: you would finish near 5 of 50 hp")


func test_expected_hp_left_adds_no_sims_after_win_chance() -> void:
	var c := new_character()
	var boar: Dictionary = data().enemies["wild_boar"]
	Combat._chance_cache.clear()
	Combat._hp_cache.clear()
	var chance := Combat.win_chance(c, data(), boar)
	var sims := Combat._sim_count
	var a := Combat.expected_hp_left(c, data(), boar)
	var b := Combat.expected_hp_left(c, data(), boar)
	assert_eq(Combat._sim_count, sims)
	assert_eq(a, b)
	assert_eq(Combat.win_chance(c, data(), boar), chance)


func test_fair_fight_prefix_costly_easy_is_fair() -> void:  # SIM-395: fights start at full hp, so a cost clause no longer downgrades
	assert_eq(Guidance.fair_fight_prefix({"chance": 0.96, "hp_left": 0.2}), "Easy fight")
	assert_eq(Guidance.fair_fight_prefix({"chance": 0.96, "hp_left": 0.8}), "Easy fight")
	assert_eq(Guidance.fair_fight_prefix({"chance": 0.96}), "Easy fight")


func test_odds_wording_appends_cost() -> void:
	assert_eq(UIStyle.odds_wording(0.96, false, "close: you would finish near 10 of 50 hp"), "Easy, 96 in 100, close: you would finish near 10 of 50 hp")
	assert_eq(UIStyle.odds_wording(0.96, false), "Easy, 96 in 100")


func test_odds_label_one_rule() -> void:  # WU-841
	assert_eq(Combat.odds_label_for(0.96, "close: you would finish near 20 of 50 hp"), "Easy")  # SIM-395
	assert_eq(Combat.odds_label_for(0.96, "close: you would finish near 20 of 50 hp", true), "Fair", "a tournament bout carries hp")
	assert_eq(Combat.odds_label_for(0.96, ""), "Easy")
	assert_eq(Combat.odds_label_for(0.04, ""), "Deadly")
	assert_eq(Combat.odds_label_for(0.8, ""), "Even")
	var cost := "close: you would finish near 20 of 50 hp"
	assert_eq(Guidance.fair_fight_prefix({"chance": 0.96, "hp_left": 0.4}), "Easy fight")
	assert_true(UIStyle.odds_wording(0.96, false, cost).begins_with("Easy, 96 in 100, close"))
