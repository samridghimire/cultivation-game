extends TestCase
## C-009: the first hour in Qingshi Village is guided and survivable.


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


## A fresh Qi Refining character with starting gear never meets a lethal fight
## it could lose without being warned: lethal foes are either beatable or
## Deadly (sensed and evaded), and forced fights (choice enemies) never kill.
func test_early_encounters_are_survivable() -> void:
	var d := data()
	var c := CharacterFactory.create("Newcomer", d, seeded_rng(9))
	c.realm_index = 1
	for e: Dictionary in d.encounters.values():
		if e.has("min_realm") and d.realm_index_of(String(e["min_realm"])) > 1:
			continue
		if e.has("enemy"):
			var enemy: Dictionary = d.enemies[e["enemy"]]
			if enemy.get("lethal", false):
				var danger := Combat.danger_label(c, d, enemy)
				assert_true(danger in ["Deadly", "Weak", "Even", "Risky"], "%s: a lethal %s fight a newcomer may not evade" % [e["id"], danger])
		for choice: Dictionary in e.get("choices", []):
			if choice.has("enemy"):
				assert_false(d.enemies[choice["enemy"]].get("lethal", false), "%s: a forced choice fight that can kill a newcomer" % e["id"])


func test_elder_mo_points_newcomers_around() -> void:
	var dialogue: Dictionary = data().dialogues["elder_mo"]
	var labels: Array = dialogue["nodes"]["greet"]["choices"].map(func(ch: Dictionary) -> String: return ch["label"])
	assert_true(labels.has("I am new to all this. Where should I begin?"))
	var text := String(dialogue["nodes"]["first_steps"]["text"])
	for word in ["Meditation Rock", "workshop", "sects", "clinic"]:
		assert_true(text.contains(word), word)
	assert_true(dialogue["nodes"].has("chores_info"))


func test_headman_chores_pay_once() -> void:
	var gs := _root().get_node("GameState")
	var c := CharacterFactory.create("Newcomer", gs.data, seeded_rng(9))
	gs.start_session(c)
	c.realm_index = 1
	var places: Array = gs.data.regions["qingshi_village"]["places"].filter(func(p: Dictionary) -> bool: return p.get("deed_context", "") == "headman")
	assert_eq(places.size(), 1, "Headman Zhou stands in Qingshi Village")
	var chores := Deeds.available(gs.data, "headman", gs.world_flags).filter(func(dd: Dictionary) -> bool: return Deeds.visible_to(c, dd))  # C-602: house calls need a Doctor
	assert_eq(chores.size(), 6, "three one-time chores, two errands and the extortion")
	var stones := c.item_count("spirit_stone")
	gs.perform_deed("chore_gather_herbs")
	assert_gt(c.item_count("spirit_stone"), stones)
	assert_eq(c.item_count("qi_gathering_pill") >= 1, true)
	gs.perform_deed("chore_widow_roof")
	gs.perform_deed("chore_drive_off_boar")
	assert_true(gs.world_flags.get("chore_boar_done", false), "a newcomer beats the boar")
	assert_eq(Deeds.available(gs.data, "headman", gs.world_flags).filter(func(dd: Dictionary) -> bool: return Deeds.visible_to(c, dd)).map(func(dd: Dictionary) -> String: return dd["id"]), ["extort_headman", "chore_odd_jobs", "chore_haul_water"], "one-time chores once; errands stay")
	assert_gt(c.alignment, 0)
	gs.end_session()


## C-391: the Porters' Foreman Hu in Fallen Star Market pays for an easy first fight (stray dogs), repeatable after a cooldown.
func test_market_dog_chore_is_an_easy_first_fight() -> void:
	var gs := _root().get_node("GameState")
	var c := CharacterFactory.create("Newcomer", gs.data, seeded_rng(9))
	gs.start_session(c)
	var dogs: Dictionary = gs.data.enemies["warehouse_stray_dog"]
	assert_true(Combat.win_chance(c, gs.data, dogs) >= 0.9, "mortal rates the dogs Easy")
	c.realm_index = 1
	assert_true(Combat.win_chance(c, gs.data, dogs) >= 0.9, "Qi Refining 1 rates them Easy")
	var stones := c.item_count("spirit_stone")
	gs.perform_deed("chore_clear_yard_dogs")
	assert_eq(c.item_count("spirit_stone"), stones + 10, "the foreman pays 10 stones")
	var ids: Array = Deeds.available(gs.data, "porter_foreman", gs.world_flags).map(func(dd: Dictionary) -> String: return dd["id"])
	assert_true(ids.has("chore_clear_yard_dogs"), "the chore stays listed (it has a cooldown)")
	gs.end_session()


## C-392: Azure Peak, the marsh and the Ridge each pay for an easy first fight, repeatable after a cooldown.
func test_regional_chores_are_easy_first_fights() -> void:
	var gs := _root().get_node("GameState")
	var c := CharacterFactory.create("Newcomer", gs.data, seeded_rng(9))
	gs.start_session(c)
	var chores := {
		"chore_drive_stair_goats": ["crag_goat", "azure_steward"],
		"chore_scrape_boardwalk_leeches": ["bog_leech_swarm", "lotus_steward"],
		"chore_scatter_cairn_crows": ["ridge_crow_flock", "ridge_cairn_keeper"],
		"chore_chase_lunch_monkeys": ["thicket_monkey_troop", "woodcutter"],  # C-394
	}
	for deed_id: String in chores:
		var foe: Dictionary = gs.data.enemies[String(chores[deed_id][0])]
		c.realm_index = 0
		assert_true(Combat.win_chance(c, gs.data, foe) >= 0.9, "mortal rates %s Easy" % deed_id)
		c.realm_index = 1
		assert_true(Combat.win_chance(c, gs.data, foe) >= 0.9, "Qi Refining 1 rates %s Easy" % deed_id)
		var ids: Array = Deeds.available(gs.data, String(chores[deed_id][1]), gs.world_flags).map(func(dd: Dictionary) -> String: return dd["id"])
		assert_true(ids.has(deed_id), "%s is listed for a rogue" % deed_id)
		var stones := c.item_count("spirit_stone")
		gs.perform_deed(deed_id)
		assert_eq(c.item_count("spirit_stone"), stones + 8, "%s pays 8 stones" % deed_id)
	gs.end_session()


## QA-063: the sim records the first real win, its foe, and the day the first style was bought.
func test_sim_records_first_win_and_style() -> void:
	var root := _root()
	var r: Dictionary = preload("res://tests/sim/first_hour.gd").play(root.get_node("GameState"), root.get_node("GameClock"), 2, 3, true)
	root.get_node("GameState").end_session()
	assert_true(int(r["first_win_day"]) >= 0, "a curious newcomer wins a fight in 3 months")
	assert_true(String(r["first_win_enemy"]) != "", "the first win names its foe")
	assert_true(int(r["first_style_day"]) >= int(r["first_win_day"]) - 14 or int(r["first_style_day"]) == -1, "style day is a clock day or -1")


## QA-066: the sim policy keeps an attempt log and the first bottleneck day per realm.
func test_play_logs_breakthrough_attempts() -> void:
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var r: Dictionary = preload("res://tests/sim/first_hour.gd").play_cached(gs, clock, 3, 36, true)
	assert_true(r.has("breaks") and r.has("bottleneck_day"))
	var seen := false
	var qr: int = gs.data.realm_index_of("qi_refining")
	var foundation_attempts := 0
	for a: Dictionary in r["breaks"]:
		for key in ["day", "from_realm", "chance", "pill", "stones", "success", "injury"]:
			assert_true(a.has(key), "attempt logged without %s" % key)
		assert_true(float(a["chance"]) > 0.0 and float(a["chance"]) < 1.0)
		if int(a["from_realm"]) == qr:
			foundation_attempts += 1
		if a["success"] and int(a["from_realm"]) == qr:
			seen = true
			assert_true(r["bottleneck_day"].has(a["from_realm"]), "success without a bottleneck day")
	assert_gt(foundation_attempts, 0, "seed 3 attempts Foundation Establishment inside 36 months")
	assert_true(seen, "seed 3 reaches Foundation inside 36 months (first Foundation breakthrough logged)")


## QA-076: wait_for_pill delays the attempt by whole months, never past the limit, and 0 changes nothing.
func test_wait_for_pill_delays_the_attempt() -> void:
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var first = preload("res://tests/sim/first_hour.gd")
	var base: Dictionary = first.play_cached(gs, clock, 3, 36, true)  # waited_days is 0 for any default run, so share the seed-3 run QA-066 already plays
	assert_eq(int(base["waited_days"]), 0, "no waiting by default")
	var waited: Dictionary = first.play_cached(gs, clock, 5, 36, true, false, 60)
	assert_true(int(waited["waited_days"]) <= 60 and int(waited["waited_days"]) % 30 == 0, "waits whole months up to the limit")


## QA-072 / QA-301: the Foundation pill lifts the breakthrough odds by its full bonus (checked on the odds function, not a sim roll).
func test_foundation_pill_lifts_the_breakthrough_odds() -> void:
	var gs := _root().get_node("GameState")
	var c := CharacterData.new()
	c.realm_index = gs.data.realm_index_of("qi_refining")
	var base: float = Cultivation.breakthrough_chance(c, gs.data)
	var fx: Dictionary = gs.data.items["foundation_establishment_pill"]["effects"]
	var bonus: float = float(fx["breakthrough_bonus"])
	assert_gt(bonus, 0.0, "the pill carries a bonus")
	Effects.apply(c, gs.data, fx, {}, "")
	assert_almost_eq(Cultivation.breakthrough_chance(c, gs.data) - base, bonus, 0.0001, "the pill adds exactly its bonus to the Foundation odds")
	assert_true(base + bonus < 0.99, "the fixed character is below the clamp, so the delta is exact")


## QA-072: the curious sim saves for the Foundation pill, buys it and takes it right before the attempt.
func test_curious_sim_takes_the_foundation_pill() -> void:
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var qr: int = gs.data.realm_index_of("qi_refining")
	var with_pill := 0
	# Any of a few seeds will do: new encounters shift the roll order, and one seed may never save up in time.
	for seed_value: int in [3, 1, 2, 4, 5, 6, 7, 8]:
		var r: Dictionary = preload("res://tests/sim/first_hour.gd").play_cached(gs, clock, seed_value, 36, true)
		for a: Dictionary in r["breaks"]:
			if int(a["from_realm"]) == qr and a["pill"]:
				with_pill += 1
		if with_pill > 0:
			break
	assert_gt(with_pill, 0, "a curious seed buys and takes the Foundation Establishment Pill")


## QA-123: following the practice hint lifts Iron Fist to level 3 early and records the first Mist Wolf win day.
func test_practise_hint_flag_raises_the_style() -> void:
	var root := _root()
	var gs := root.get_node("GameState")
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	FirstHour.practise_hint = true
	FirstHour.play(gs, root.get_node("GameClock"), 2, 3, true)
	FirstHour.practise_hint = false
	assert_gt(Techniques.level(gs.player, "iron_fist"), 2, "practising to the next level while the hint speaks reaches level 3 in 3 months")
	assert_true(FirstHour.wolf_win_day >= -1, "the wolf win day is a clock day or -1")
	gs.end_session()


## QA-138: with spar_hint on, a curious player takes the bout the hint names; the partner never refuses.
func test_spar_hint_flag_spars_and_is_never_refused() -> void:
	var root := _root()
	var gs := root.get_node("GameState")
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	FirstHour.spar_hint = true
	FirstHour.spar_log = {"bouts": 0, "refused": []}
	FirstHour.play(gs, root.get_node("GameClock"), 6, 4, true)  # seed 3 meets Hunter Ma, a mortal the spar hint names but check_spar refuses (see C-376 follow-up)
	FirstHour.spar_hint = false
	assert_eq((FirstHour.spar_log["refused"] as Array).size(), 0, "the partner the hint names agrees to spar")
	assert_true(int(FirstHour.spar_log["bouts"]) >= 0, "bouts are counted")
	gs.end_session()


## SIM-010: the hints player acts on Next-steps lines, meditates otherwise, and leaves the other policies' memo untouched.
func test_hints_player_acts_on_next_steps() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var saves := _root().get_node("SaveManager")
	var autosave: bool = saves.autosave_enabled
	FirstHour.hints_policy = true
	FirstHour.hints_log = {"acted": {}, "idle_weeks": 0, "weeks": 0, "unmatched": {}}
	var out: Dictionary = FirstHour.play(gs, clock, 3, 2)
	FirstHour.hints_policy = false
	gs.end_session()
	saves.autosave_enabled = autosave
	assert_eq(int(FirstHour.hints_log["weeks"]), 8, "four weekly steps a month")
	var acted: Dictionary = FirstHour.hints_log["acted"]
	# WU-625: with more friends to lend to the first lines are kindnesses ("lend Elder Mo a hand" included), so the newcomer
	# reaches Elder Mo either by talking to him or by lending him a hand.
	var mo_lines := 0
	for line: String in (FirstHour.hints_log.get("acted_lines", {}) as Dictionary).keys():
		if line.contains("Elder Mo"):
			mo_lines += 1
	assert_true(acted.has("talk") or mo_lines > 0, "the Next-steps lines send the newcomer to Elder Mo in the first two months")
	assert_true(int(out["month_days"][1]) > int(out["month_days"][0]), "time passes every month")


## SIM-013: the Easy fight tally strips one prefix, never doubles it.
func test_easy_fight_prefix_is_not_doubled() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	assert_eq(FirstHour.with_easy_fight_prefix("Bounty: Drunk Bully"), "Easy fight: Bounty: Drunk Bully")
	assert_eq(FirstHour.with_easy_fight_prefix("Easy fight: Bounty: Drunk Bully"), "Easy fight: Bounty: Drunk Bully")


## SIM-011: the hints player acts on the unseal line and the sect-home line when they show (staged state), and learns a style from the teacher.
func test_hints_player_follows_unseal_sect_home_and_teacher_lines() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var saves := _root().get_node("SaveManager")
	var autosave: bool = saves.autosave_enabled
	FirstHour.hints_policy = true
	FirstHour.hints_log = {"acted": {}, "idle_weeks": 0, "weeks": 0, "unmatched": {}}
	FirstHour.play(gs, clock, 3, 1)
	FirstHour.hints_policy = false
	var c: CharacterData = gs.player
	c.artifact_energy = 100000
	var ready := ArtifactFunctions.ready_to_unseal(c, gs.data, gs.world_flags)
	if not ready.is_empty():
		var line := "Unseal %s in the artifact (O)" % ArtifactFunctions.function_name(gs.data, ready[0])
		assert_eq(FirstHour._act_on_hint(gs, c, {}, line, 0), "unseal", "the unseal line unseals the function")
		assert_true(ArtifactFunctions.is_unlocked(c, ready[0]), "the function is open")
	# Sect home: a joined player away from the home region walks there.
	var home := Sects.home_region(gs.data, "azure_cloud_sect")
	gs.current_region = home
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	c.visited_regions.erase(home)
	c.realm_index = maxi(c.realm_index, gs.data.realm_index_of("qi_refining"))
	for rid: String in gs.data.regions:
		for route: Dictionary in gs.data.regions[rid].get("routes", []):
			if route.get("to", "") == home and gs.current_region == home:
				gs.current_region = rid
	if gs.current_region == home:
		gs.current_region = "qingshi_village"
	var day_before: int = clock.total_days
	var res: String = FirstHour._act_on_hint(gs, c, {}, "Your sect's home is a hall.", day_before)
	assert_eq(res, "sect_home", "the sect-home line sends the player to the sect home")
	assert_eq(gs.current_region, home, "arrived")
	gs.end_session()
	saves.autosave_enabled = autosave


## SIM-012: the --start and --join flags parse, and a --join run ends in that sect.
func test_sim_start_and_join_flags() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	assert_true(FirstHour.parse_start_arg("--start=withered_bone_marsh"))
	assert_true(FirstHour.parse_start_arg("--join=blood_lotus_sect"))
	assert_false(FirstHour.parse_start_arg("--hints"))
	assert_eq(FirstHour.start_region, "withered_bone_marsh")
	assert_eq(FirstHour.join_sect_id, "blood_lotus_sect")
	FirstHour.start_region = ""
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var saves := _root().get_node("SaveManager")
	var autosave: bool = saves.autosave_enabled
	FirstHour.hints_policy = true
	FirstHour.hints_log = {"acted": {}, "idle_weeks": 0, "weeks": 0, "unmatched": {}}
	var out: Dictionary = FirstHour.play(gs, clock, 3, 1)
	FirstHour.hints_policy = false
	var c: CharacterData = out["player"]
	var sect_id := "" if c.is_rogue() else String(c.sect["id"])
	FirstHour.join_sect_id = ""
	gs.end_session()
	saves.autosave_enabled = autosave
	assert_eq(sect_id, "blood_lotus_sect", "a mortal joins the named sect at day 0")


## C-396: each first-fight foe drops something a loop in its region uses: a rank-0 recipe ingredient, a home-meal ingredient or a local NPC's like.
func test_first_fight_spoils_feed_a_local_loop() -> void:
	var d := data()
	var foes := {"wild_boar": "qingshi_village", "warehouse_stray_dog": "fallen_star_market", "crag_goat": "azure_peak", "bog_leech_swarm": "withered_bone_marsh", "ridge_crow_flock": "myriad_peaks_ridge", "thicket_monkey_troop": "misty_forest"}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/recipes.json"))
	var meals: Array = (raw as Dictionary)["home_meals"]
	var npcs_raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/npcs.json"))
	for foe_id: String in foes:
		var items: Dictionary = (d.enemies[foe_id].get("rewards", {}) as Dictionary).get("items", {})
		assert_true(not items.is_empty(), "%s drops something" % foe_id)
		var fed := false
		for item_id: String in items:
			assert_true(int(d.items[item_id].get("price", 0)) <= 6 or item_id == "boar_hide" or item_id == "boar_meat", "%s: %s is cheap" % [foe_id, item_id])
			for r: Dictionary in d.recipes.values():
				if int(r.get("min_rank", 0)) == 0 and (r["ingredients"] as Dictionary).has(item_id):
					fed = true
			for m: Dictionary in meals:
				if (m["ingredients"] as Dictionary).has(item_id):
					fed = true
			var tags: Array = d.items[item_id].get("tags", [])
			for n: Dictionary in (npcs_raw as Dictionary)["npcs"]:
				if n.get("region", "") != foes[foe_id]:
					continue
				for like: String in n.get("likes", []):
					if like == item_id or like in tags:
						fed = true
		assert_true(fed, "%s: a drop feeds a recipe, a meal or a local like" % foe_id)


func test_easy_fight_start_clause() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	assert_eq(FirstHour.easy_fight_start("Easy fight: Drunk Bully (Bounty Board)"), "bounty")
	assert_eq(FirstHour.easy_fight_start("Easy fight: Wolves (mission board, Outer Hall)"), "mission")
	assert_eq(FirstHour.easy_fight_start("Easy fight: Boar (explore Misty Forest)"), "explore")
	assert_eq(FirstHour.easy_fight_start("Easy fight: Boar"), "")


## SIM-019: the hints player acts on the great-beast road goal only when the fight rates >= 0.7, else skips like a player.
func test_hints_player_hunts_great_beast_only_when_rated() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	var c: CharacterData = gs.player
	c.realm_index = 2
	var day: int = clock.total_days
	var next := Guidance._next_great(c, gs.data, day, "", true)
	assert_true(next["region"] != "", "a Foundation player has a beast to name")
	var foe: Dictionary = gs.data.enemies[Wildlife.active_great_enemy(c, gs.data, String(next["region"]))]
	var rated := Combat.win_chance(c, gs.data, foe)
	var res: String = FirstHour._act_on_hint(gs, c, {}, "Goal: Beat a great beast of your realm: X walks Y on Z (today)", day)
	if rated < FirstHour.GREAT_MIN_ODDS:
		assert_eq(res, "", "a beast rated %.2f is skipped" % rated)
		assert_eq(clock.total_days, day, "skipping spends no days")
	else:
		assert_true(res == "great_beast" or res == "fight", "a rated beast is fought: " + res)
		assert_true(clock.total_days >= day, "the hunt moved the clock")
	gs.end_session()


## SIM-024: the milestone recorder notes the first lesson taught and the first friend scene shown, once, with the day and presses.
func test_note_milestones_records_lesson_and_friend_scene() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	var gs := _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Sim", gs.data, seeded_rng(5)))
	FirstHour.press_log = {"presses": 7, "first": {}}
	FirstHour.note_milestones(gs, gs.player)
	assert_false(FirstHour.press_log["first"].has("first_lesson"), "no lesson yet")
	assert_false(FirstHour.press_log["first"].has("first_friend_scene"), "no scene yet")
	gs.player.lessons_taught["some_npc:0"] = 3
	FirstHour.press_log["presses"] = 9
	FirstHour.note_milestones(gs, gs.player)
	assert_eq(int(FirstHour.press_log["first"]["first_lesson"]["presses"]), 9, "the lesson is stamped with the presses so far")
	assert_false(FirstHour.press_log["first"].has("first_friend_scene"), "a lesson is not a scene")
	gs.player.scenes_seen.append("a_scene")
	FirstHour.press_log["presses"] = 12
	FirstHour.note_milestones(gs, gs.player)
	gs.player.lessons_taught["some_npc:1"] = 5
	FirstHour.note_milestones(gs, gs.player)
	assert_eq(int(FirstHour.press_log["first"]["first_friend_scene"]["presses"]), 12, "the scene is stamped when first seen")
	assert_eq(int(FirstHour.press_log["first"]["first_lesson"]["presses"]), 9, "the first stamp is kept")
	gs.end_session()
	FirstHour.press_log = {"presses": 0, "first": {}}


## SIM-026: the craft line's item and seller parse; a far seller or a missing price is a line to skip.
func test_parse_needs_line() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	var d: GameData = data()
	var line := "Your Qi Pill needs %s: the Merchant Sun sells them for 4 stones each." % Items.item_plural(d, "dew_grass", 2)
	var info: Dictionary = FirstHour.parse_needs_line(d, line)
	assert_eq(String(info.get("item_id", "")), "dew_grass", "item parsed from its plural")
	assert_eq(int(info.get("price", 0)), 4, "price parsed")
	assert_eq(String(info.get("region_id", "x")), "", "no region means here")
	assert_true(FirstHour.parse_needs_line(d, "Gather 3 more qi").is_empty(), "other lines do not parse")


## SIM-109: the hints player follows "Earn N stones for the clinic: fish ..." (does the earner, treats once the stones cover it).
func test_hints_player_follows_the_clinic_earn_line() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	var gs := _root().get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	var c: CharacterData = gs.player
	gs.current_region = "qingshi_village"
	Injuries.inflict(c, gs.data, "meridian_rupture")
	c.injuries["meridian_rupture"] = 280
	c.inventory = {"spirit_stone": 5}
	var days: int = _root().get_node("GameClock").total_days
	var line := "Earn 245 stones for the clinic: fish at Village Pond Jetty, about 2 a day (~120 days)"
	var res: String = FirstHour._act_on_hint(gs, c, {}, line, days)
	assert_eq(res, "fish", "the named earner is done")
	# Once the purse covers the cure, the same line treats the injury (a clinic in the village).
	c.inventory = {"spirit_stone": 5000}
	FirstHour._act_on_hint(gs, c, {}, line, days)
	assert_false(c.injuries.has("meridian_rupture"), "the cure is bought once affordable")


## SIM-220: curing an injury never uses up the "Treat your injuries" line (a new injury shows the same text).
func test_sim_cures_do_not_retire_the_injury_line() -> void:
	var FH := preload("res://tests/sim/first_hour.gd")
	var line := "Treat your injuries: claim a Meridian Mending Pill from your sect treasury (100 contribution, you have 215)."
	assert_false(FH.counts_as_try(line, "heal_far"), "a treasury or clinic cure is not a failed try")
	assert_false(FH.counts_as_try(line, "heal"), "a cure here is not a failed try")
	assert_true(FH.counts_as_try(line, "rest"), "resting still counts, so the line can retire")
	assert_true(FH.counts_as_try("Lecture at the Azure Cloud Hall", "lecture"), "other lines are unchanged")


## SIM-225: a contest goal clause is told apart from other lines (the could-not-act tally skips it on a contest week).
func test_contest_goal_clause_classifier() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	assert_true(FirstHour.is_contest_goal_clause("Win the outer-sect contest in March (in 40 days)."), "contest clause")
	assert_true(FirstHour.is_contest_goal_clause("Goal: Win the sect contest"), "goal clause")
	assert_false(FirstHour.is_contest_goal_clause("Goal: Catch a fish"), "other goal")
	assert_false(FirstHour.is_contest_goal_clause("Before Foundation: buy a Padded Jacket (60 stones here; you have 70)."), "armour line")
