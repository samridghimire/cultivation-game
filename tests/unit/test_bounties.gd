extends TestCase
## BOUNTY-001: bounties taken from a board, hunted while exploring, paid on a win.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _qi(stage: int = 4) -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = stage
	return c


func _errors_after(mutate: Callable) -> Array:
	var d := GameData.load_from_dir()
	mutate.call(d)
	d.load_errors.clear()
	d._validate_bounties()
	return d.load_errors


func test_shipped_bounties_validate() -> void:
	assert_eq(data().bounties.size(), 23)
	var puppet: Dictionary = data().bounties["marsh_corpse_puppet_bounty"]
	assert_eq(puppet["min_realm"], "qi_refining", "C-081: the marsh posts a Qi Refining bounty")
	assert_eq(int(_count_in("qingshi_village")), 7, "C-064/C-218/C-228/C-596: Qingshi posts four Qi Refining-era and three Foundation bounties")
	var regions := {}
	for b: Dictionary in data().bounties.values():
		regions[b["region"]] = int(regions.get(b["region"], 0)) + 1
	assert_eq(regions.size(), data().regions.size(), "every region posts a bounty")
	assert_eq(_errors_after(func(_d: GameData) -> void: pass), [])


func test_qingshi_foundation_postings() -> void:
	## C-596: a Foundation cultivator back home finds work; a Qi Refining one sees none of it.
	var ids := ["roadside_rogue_bounty", "moon_ridge_elk_bounty", "market_road_chieftain_bounty", "founders_well_ghost_bounty"]
	var f := _qi(4)
	f.realm_index = data().realm_index_of("foundation_establishment")
	f.stage = 4
	var offered := Bounties.offers(f, data(), 0).filter(func(b: Dictionary) -> bool: return b["region"] == "qingshi_village").map(func(b: Dictionary) -> String: return b["id"])
	assert_true(offered.size() >= 1, "a Foundation player in Qingshi has a doable posting: %s" % str(offered))
	var q := _qi(9)
	var qi_ids := Bounties.offers(q, data(), 0).map(func(b: Dictionary) -> String: return b["id"])
	for id: String in ids:
		assert_true(data().bounties.has(id), id)
		assert_eq(data().bounties[id]["min_realm"], "foundation_establishment", id)
		assert_false(qi_ids.has(id), "%s is hidden from Qi Refining" % id)


func test_core_bounties_pay_the_core_band() -> void:
	## C-512: every bounty open to Core Formation pays 350-450 stones, 90 days, cooldown 200; sword madman is a Foundation foe.
	var core := 0
	for b: Dictionary in data().bounties.values():
		if b["min_realm"] != "core_formation":
			continue
		core += 1
		assert_true(int(b["reward_stones"]) >= 350 and int(b["reward_stones"]) <= 450, "%s pays the Core band" % b["id"])
		assert_eq(int(b["days"]), 90, "%s days" % b["id"])
		assert_eq(int(b["cooldown_days"]), 200, "%s cooldown" % b["id"])
		assert_eq(data().enemies[b["enemy"]]["realm"], "core_formation", "%s hunts a Core foe" % b["id"])
	assert_eq(core, 4, "ridge, Azure Peak, marsh, Misty Forest: four Core bounties")
	var sm: Dictionary = data().bounties["sword_madman_bounty"]
	assert_eq(sm["min_realm"], "foundation_establishment")
	assert_eq(sm["max_realm"], "foundation_establishment")


func test_validator_rejects_bad_bounties() -> void:
	var mutations := {
		"enemy": func(b: Dictionary) -> void: b["enemy"] = "no_such_enemy",
		"region": func(b: Dictionary) -> void: b["region"] = "no_such_region",
		"reward_stones": func(b: Dictionary) -> void: b["reward_stones"] = 0,
		"days": func(b: Dictionary) -> void: b["days"] = 6,
	}
	for key: String in mutations:
		var errors := _errors_after(func(d: GameData) -> void: mutations[key].call(d.bounties["iron_back_boar_bounty"]))
		assert_true(errors.any(func(m: String) -> bool: return m.contains(key)), key + ": " + str(errors))


func test_offers_follow_realm_and_cooldown() -> void:
	var c := _qi()
	var ids := Bounties.offers(c, data(), 0).map(func(b: Dictionary) -> String: return b["id"])
	assert_true(ids.has("iron_back_boar_bounty"), str(ids))
	c.bounty_cooldowns["iron_back_boar_bounty"] = 50
	var cooling := Bounties.offers(c, data(), 10).map(func(b: Dictionary) -> String: return b["id"])
	assert_false(cooling.has("iron_back_boar_bounty"), str(cooling))
	var again := Bounties.offers(c, data(), 50).map(func(b: Dictionary) -> String: return b["id"])
	assert_true(again.has("iron_back_boar_bounty"), str(again))
	c.realm_index = data().realm_index_of("core_formation")
	ids = Bounties.offers(c, data(), 500).map(func(b: Dictionary) -> String: return b["id"])
	assert_true(ids.has("black_iron_bear_king_bounty") and ids.has("thunderwing_roc_bounty"), str(ids))
	assert_false(ids.has("iron_back_boar_bounty"), "max_realm hides the Qi Refining and Foundation postings")


func test_take_active_and_expire() -> void:
	var c := _qi()
	assert_eq(Bounties.check_take(c, data(), "iron_back_boar_bounty", 0), "")
	Bounties.take(c, data(), "iron_back_boar_bounty", 10)
	assert_eq(Bounties.check_take(c, data(), "iron_back_boar_bounty", 10), "You are already on a hunt.")
	assert_eq(Bounties.active(c, data(), 20)["until_day"], 70)
	var held := Bounties.offers(c, data(), 20).map(func(b: Dictionary) -> String: return b["id"])
	assert_false(held.has("iron_back_boar_bounty"), "the taken posting leaves the board")
	assert_eq(Bounties.expire(c, data(), 70), "")
	assert_eq(Bounties.expire(c, data(), 71), "iron_back_boar_bounty")
	assert_true(c.bounty.is_empty())
	assert_eq(c.bounty_cooldowns["iron_back_boar_bounty"], 71 + 120)
	assert_true(Bounties.check_take(c, data(), "iron_back_boar_bounty", 72).begins_with("Posted again in"))
	assert_eq(Bounties.check_take(c, data(), "black_iron_bear_king_bounty", 72), "That bounty is not posted for you.")


func test_hunt_roll_only_in_the_region() -> void:
	var c := _qi()
	var rng := seeded_rng(5)
	assert_eq(Bounties.hunt_roll(c, data(), "misty_forest", 0, rng), "")
	Bounties.take(c, data(), "iron_back_boar_bounty", 0)
	var hits := 0
	for i in 50:
		assert_eq(Bounties.hunt_roll(c, data(), "azure_peak", 1, rng), "")
		if Bounties.hunt_roll(c, data(), "misty_forest", 1, rng) == "iron_back_boar":
			hits += 1
	assert_true(hits > 0 and hits < 50, str(hits))


func test_complete_pays_and_counts() -> void:
	var c := _qi()
	Bounties.take(c, data(), "iron_back_boar_bounty", 0)
	var before := c.item_count("spirit_stone")
	assert_eq(Bounties.complete(c, data(), 30), {"stones": 40, "bonus": 0})
	assert_eq(c.item_count("spirit_stone"), before + 40)
	assert_eq(LifeStats.get_stat(c, "bounties_done"), 1)
	assert_eq(LifeStats.get_stat(c, "stones_earned"), 40, "bounty pay is income")
	assert_true(c.bounty.is_empty())
	assert_eq(c.bounty_cooldowns["iron_back_boar_bounty"], 150)
	Bounties.take(c, data(), "iron_back_boar_bounty", 200)
	Bounties.abandon(c, data(), 210)
	assert_true(c.bounty.is_empty())
	assert_eq(c.bounty_cooldowns["iron_back_boar_bounty"], 330)


func test_journal_line_while_hunting() -> void:
	var c := _qi()
	Bounties.take(c, data(), "iron_back_boar_bounty", 0)
	var rows := Guidance.journal(c, data(), {}, 5, "misty_forest")
	assert_true(rows.any(func(r: Dictionary) -> bool: return String(r.get("text", "")).begins_with("Bounty: Iron-Back Boar")), str(rows))


func test_old_saves_have_no_bounty() -> void:
	var d := new_character().to_dict()
	d.erase("bounty")
	d.erase("bounty_cooldowns")
	var c := CharacterData.from_dict(d)
	assert_true(c.bounty.is_empty() and c.bounty_cooldowns.is_empty())


func _start_hunt(gs: Node, enemy_id: String) -> CharacterData:
	var c := CharacterFactory.create("Hunter", gs.data, seeded_rng(9))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	gs.current_region = "misty_forest"
	gs.world_flags["discovered_misty_forest"] = true
	gs.data.bounties["t_bounty"] = {"id": "t_bounty", "enemy": enemy_id, "region": "misty_forest", "reward_stones": 25, "days": 30, "cooldown_days": 10, "text": "Test posting."}
	gs.data.bounty_config["hunt_chance"] = 1.0
	return c


func _finish(gs: Node) -> void:
	gs.data.bounties.erase("t_bounty")
	gs.data.bounty_config["hunt_chance"] = 0.3
	gs.data.enemies.erase("t_titan")
	gs.data.enemies.erase("t_weakling")
	gs.end_session()


func test_gamestate_win_claims_the_bounty() -> void:
	var gs := _gs()
	var weak: Dictionary = gs.data.enemies["wild_boar"].duplicate(true)
	weak.merge({"id": "t_weakling", "hp": -1000, "attack": -1000, "defense": -1000, "speed": -1000}, true)
	gs.data.enemies["t_weakling"] = weak  # a sure win under any seed
	var c := _start_hunt(gs, "t_weakling")
	gs.take_bounty("t_bounty")
	assert_eq(String(c.bounty.get("id", "")), "t_bounty")
	var stones := c.item_count("spirit_stone")
	gs.explore()
	assert_true(c.bounty.is_empty(), "claimed")
	assert_eq(c.item_count("spirit_stone"), stones + 25)
	assert_eq(LifeStats.get_stat(c, "bounties_done"), 1)
	assert_eq(String(gs.world_flags["village_news"]["kind"]), "bounty", "FOLK-034: the village hears of it")
	_finish(gs)


func test_gamestate_trail_on_the_last_day_still_pays() -> void:
	var gs := _gs()
	var c := _start_hunt(gs, "wild_boar")
	gs.take_bounty("t_bounty")
	var clock := (Engine.get_main_loop() as SceneTree).root.get_node("GameClock")
	clock.advance(int(c.bounty["until_day"]) - int(clock.total_days))
	assert_eq(String(c.bounty.get("id", "")), "t_bounty", "still open on its last day")
	var stones := c.item_count("spirit_stone")
	gs.explore()
	assert_eq(c.item_count("spirit_stone"), stones + 25, "claimed before the day ran out")
	assert_eq(LifeStats.get_stat(c, "bounties_done"), 1)
	_finish(gs)


func test_gamestate_deadly_foe_keeps_the_bounty() -> void:
	var gs := _gs()
	var foe: Dictionary = gs.data.enemies["mist_wolf"].duplicate(true)
	foe.merge({"id": "t_titan", "realm": "core_formation", "attack": 900, "hp": 9000, "lethal": true}, true)
	gs.data.enemies["t_titan"] = foe
	var c := _start_hunt(gs, "t_titan")
	assert_true(Exploration.should_evade(c, gs.data, "t_titan"))
	gs.take_bounty("t_bounty")
	var fights := LifeStats.get_stat(c, "fights_won") + LifeStats.get_stat(c, "fights_lost")
	gs.explore()
	assert_eq(String(c.bounty.get("id", "")), "t_bounty", "the bounty stays open")
	assert_eq(LifeStats.get_stat(c, "fights_won") + LifeStats.get_stat(c, "fights_lost"), fights, "no fight happened")
	_finish(gs)


func test_gamestate_bounty_lapses_and_abandons() -> void:
	var gs := _gs()
	var c := _start_hunt(gs, "wild_boar")
	gs.take_bounty("t_bounty")
	gs.take_bounty("t_bounty")
	gs.abandon_bounty()
	assert_true(c.bounty.is_empty())
	assert_true(c.bounty_cooldowns.has("t_bounty"))
	c.bounty_cooldowns.clear()
	gs.take_bounty("t_bounty")
	(Engine.get_main_loop() as SceneTree).root.get_node("GameClock").advance(31)
	assert_true(c.bounty.is_empty(), "lapsed")
	_finish(gs)


func _fixture(d: GameData) -> void:
	d.bounties.clear()
	d.bounty_config["offers"] = 3
	var rows := [["b_far1", "azure_peak"], ["b_far2", "azure_peak"], ["b_near", "misty_forest"], ["b_local1", "qingshi_village"], ["b_local2", "qingshi_village"]]
	for row: Array in rows:
		d.bounties[row[0]] = {"id": row[0], "enemy": "wild_boar", "region": row[1], "reward_stones": 10, "days": 30, "cooldown_days": 10, "text": "x"}


func _ids(list: Array[Dictionary]) -> Array:
	return list.map(func(b: Dictionary) -> String: return b["id"])


func test_offers_list_local_then_nearby_first() -> void:
	var d := GameData.load_from_dir()
	_fixture(d)
	var c := _qi()
	assert_eq(_ids(Bounties.offers(c, d, 0, "qingshi_village")), ["b_local1", "b_local2", "b_near"])
	assert_eq(_ids(Bounties.offers(c, d, 0)), ["b_far1", "b_far2", "b_near"], "no region keeps data order")
	c.bounty_cooldowns["b_local1"] = 50
	assert_eq(_ids(Bounties.offers(c, d, 10, "qingshi_village")), ["b_local2", "b_near", "b_far1"])
	d.bounties["b_local2"]["min_realm"] = "core_formation"
	assert_eq(_ids(Bounties.offers(c, d, 10, "qingshi_village")), ["b_near", "b_far1", "b_far2"], "realm gate hides it")


func test_board_lists_nearby_hunts_first() -> void:
	var gs := _gs()
	var c := _qi(3)
	gs.start_session(c)
	var board: Node = load("res://src/world/interactables/bounty_board.gd").new()
	var first: Dictionary = board.get_options()[2]  # WU-466: the season task entry comes first in Qingshi; WU-857: then the Tactic row
	var near := Bounties.offers(c, gs.data, GameClock.total_days, gs.current_region)
	var here: bool = String(near[0]["region"]) == gs.current_region
	assert_eq(String(first["label"]).contains(" here " if here else Exploration.region_name(gs.data, String(near[0]["region"]))), true, first["label"])
	gs.end_session()


func test_complete_pays_the_renown_bonus() -> void:
	var c := _qi()
	c.renown["misty_forest"] = 50
	Bounties.take(c, data(), "iron_back_boar_bounty", 0)
	var before := c.item_count("spirit_stone")
	assert_eq(Bounties.complete(c, data(), 30), {"stones": 48, "bonus": 8})
	assert_eq(c.item_count("spirit_stone"), before + 48)


func test_board_label_shows_the_renown_pay() -> void:
	var gs := _gs()
	var c := _qi(3)
	gs.start_session(c)
	c.renown["misty_forest"] = 50
	var board: Node = load("res://src/world/interactables/bounty_board.gd").new()
	var labels: Array = board.get_options().map(func(o: Dictionary) -> String: return o["label"])
	assert_true(labels.any(func(l: String) -> bool: return l.contains("48 stones (+20%)")), str(labels))
	assert_true(labels.all(func(l: String) -> bool: return not l.contains("for your name") and l.count("Deadly") <= 1), str(labels))
	gs.end_session()


func test_every_qi_refining_fight_region_posts_a_qi_refining_bounty() -> void:
	# C-085: a region where a newcomer can be pulled into a fight also posts a newcomer hunt.
	for region_id: String in data().regions:
		var tags: Array = data().regions[region_id].get("encounter_tags", [])
		var fights := false
		for e: Dictionary in data().encounters.values():
			if not Exploration._shares_tag(e.get("tags", []), tags) or not Exploration._may_fight(e):
				continue
			if e.get("discovery_only", false):
				continue
			var gate: String = e.get("min_realm", "")
			if gate == "" or gate == "qi_refining":
				fights = true
				break
		if not fights:
			continue
		var has_bounty := false
		for b: Dictionary in data().bounties.values():
			if b["region"] == region_id and b.get("min_realm", "") == "qi_refining":
				has_bounty = true
		assert_true(has_bounty, "%s has a Qi Refining fight but no Qi Refining bounty" % region_id)


func _count_in(region_id: String) -> int:
	var n := 0
	for b: Dictionary in data().bounties.values():
		if b["region"] == region_id:
			n += 1
	return n


## C-195: a first-year forest hunt between the boar and the marsh puppet.
func test_fog_antler_stag_bounty_opens_at_the_fifth_layer() -> void:
	var b: Dictionary = data().bounties["fog_antler_stag_bounty"]
	assert_true(data().enemies.has(b["enemy"]))
	assert_eq(b["region"], "misty_forest")
	assert_eq(int(b["min_stage"]), 4)
	var c := _qi(3)
	assert_false(Bounties.offers(c, data(), 0, "misty_forest").any(func(o: Dictionary) -> bool: return o["id"] == "fog_antler_stag_bounty"), "not at the 4th layer")
	c.stage = 4
	var ids := Bounties.offers(c, data(), 0, "misty_forest").map(func(o: Dictionary) -> String: return o["id"])
	assert_true(ids.has("fog_antler_stag_bounty"), str(ids))


## C-197: an upper-layer forest hunt above the fog-antler stag.
func test_mist_python_bounty_opens_at_the_seventh_layer() -> void:
	var b: Dictionary = data().bounties["mist_python_bounty"]
	assert_true(data().enemies.has(b["enemy"]))
	assert_eq(b["region"], "misty_forest")
	assert_eq(int(b["min_stage"]), 6)
	assert_gt(int(b["reward_stones"]), int(data().bounties["fog_antler_stag_bounty"]["reward_stones"]))
	var c := _qi(5)
	assert_false(Bounties.offers(c, data(), 0, "misty_forest").any(func(o: Dictionary) -> bool: return o["id"] == "mist_python_bounty"), "not at the 6th layer")
	c.stage = 6
	var ids := Bounties.offers(c, data(), 0, "misty_forest").map(func(o: Dictionary) -> String: return o["id"])
	assert_true(ids.has("mist_python_bounty"), str(ids))
	assert_eq(data().encounters["forest_mist_python"]["enemy"], "mist_python")


## C-218: a middle-layer Qingshi hunt, a fair fight for the 5th-7th layers.
func test_salt_road_captain_bounty_is_a_fair_hunt_for_the_middle_layers() -> void:
	var b: Dictionary = data().bounties["salt_road_captain_bounty"]
	assert_eq(b["enemy"], "salt_road_captain")
	assert_eq(b["region"], "qingshi_village")
	assert_eq(int(b["min_stage"]), 4)
	assert_false(bool(data().enemies["salt_road_captain"]["lethal"]))
	var c := _qi(3)
	assert_false(Bounties.offers(c, data(), 0, "qingshi_village").any(func(o: Dictionary) -> bool: return o["id"] == "salt_road_captain_bounty"), "not at the 4th layer")
	for stage: int in [4, 6]:
		var f := _qi(stage)
		f.techniques["iron_fist"] = {"level": 3, "xp": 0.0}
		assert_true(Bounties.offers(f, data(), 0, "qingshi_village").any(func(o: Dictionary) -> bool: return o["id"] == "salt_road_captain_bounty"), "offered at index %d" % stage)
		var odds := Combat.win_chance(f, data(), data().enemies["salt_road_captain"])
		print("C-218 odds stage index %d, Iron Fist L3: %.2f" % [stage, odds])
		assert_true(odds >= 0.45 and odds <= 0.95, "odds %.2f at index %d" % [odds, stage])


func test_black_ferry_ringleader_bounty_is_a_fair_hunt_for_the_upper_layers() -> void:
	var b: Dictionary = data().bounties["black_ferry_ringleader_bounty"]
	assert_eq(b["enemy"], "black_ferry_ringleader")
	assert_eq(b["region"], "qingshi_village")
	assert_eq(int(b["min_stage"]), 7)
	assert_false(bool(data().enemies["black_ferry_ringleader"]["lethal"]))
	var offered := func(c: CharacterData) -> bool:
		return Bounties.offers(c, data(), 0, "qingshi_village").any(func(o: Dictionary) -> bool: return o["id"] == "black_ferry_ringleader_bounty")
	assert_false(offered.call(_qi(6)), "not at index 6")
	for stage: int in [7, 8]:
		var f := _qi(stage)
		f.techniques["iron_fist"] = {"level": 5, "xp": 0.0}
		assert_true(offered.call(f), "offered at index %d" % stage)
		var odds := Combat.win_chance(f, data(), data().enemies["black_ferry_ringleader"])
		print("C-228 odds stage index %d, Iron Fist L5: %.2f" % [stage, odds])
		assert_true(odds >= 0.45 and odds <= 0.85, "odds %.2f at index %d" % [odds, stage])


func _weakling(gs: Node) -> void:
	var weak: Dictionary = gs.data.enemies["wild_boar"].duplicate(true)
	weak.merge({"id": "t_weakling", "hp": -1000, "attack": -1000, "defense": -1000, "speed": -1000}, true)
	gs.data.enemies["t_weakling"] = weak


func test_wild_hunt_roams_only_with_active_bounty_in_region() -> void:
	var gs := _gs()
	_weakling(gs)
	var c := _start_hunt(gs, "t_weakling")
	var day := int(GameClock.total_days)
	assert_true(Wildlife.bounty_roamer(c, gs.data, "misty_forest", day, {}).is_empty(), "no bounty, no roamer")
	gs.take_bounty("t_bounty")
	var r := Wildlife.bounty_roamer(c, gs.data, "misty_forest", day, {})
	assert_eq(int(r["slot"]), 100)
	assert_eq(String(r["enemy"]), "t_weakling")
	assert_true(Wildlife.bounty_roamer(c, gs.data, "qingshi_village", day, {}).is_empty(), "other region")
	var found := false
	for x in gs.roamers_here():
		found = found or int(x["slot"]) == 100
	assert_true(found, "roamers_here lists the hunted beast")
	_finish(gs)


func test_wild_hunt_win_pays_once_and_clears() -> void:
	var gs := _gs()
	_weakling(gs)
	var c := _start_hunt(gs, "t_weakling")
	gs.take_bounty("t_bounty")
	var stones := c.item_count("spirit_stone")
	assert_true(gs.engage_roamer(100))
	assert_true(c.bounty.is_empty())
	assert_eq(c.item_count("spirit_stone"), stones + 25)
	assert_eq(LifeStats.get_stat(c, "bounties_done"), 1)
	var pay := int(Wildlife.spoils_of(c, "t_weakling").get("spirit_stone", 0))
	assert_true(pay < 25, "the bounty's pay is not recorded as the beast's spoils")
	for x in gs.roamers_here():
		assert_true(int(x["slot"]) != 100, "gone after the win")
	assert_false(gs.engage_roamer(100), "no second payout")
	assert_eq(LifeStats.get_stat(c, "bounties_done"), 1)
	_finish(gs)


## WILD-008: the great beast that is also the bounty quarry settles the bounty in one fight.
func test_great_beast_completes_matching_bounty() -> void:
	var gs := _gs()
	_weakling(gs)
	var c := _start_hunt(gs, "t_weakling")
	var def: Dictionary = gs.data.regions["misty_forest"]["roamers"]["great"]
	var old_enemy: Variant = def["enemy"]
	def["enemy"] = "t_weakling"
	GameClock.total_days = 7 * 50 + Wildlife.great_day("misty_forest", def)
	gs.take_bounty("t_bounty")
	var stones := c.item_count("spirit_stone")
	assert_true(gs.engage_roamer(Wildlife.GREAT_SLOT))
	assert_true(c.bounty.is_empty(), "bounty done by the great beast")
	assert_eq(LifeStats.get_stat(c, "bounties_done"), 1)
	assert_true(c.item_count("spirit_stone") >= stones + 25)
	assert_true(["great_beast", "great_trail"].has(String(gs.world_flags["village_news"]["kind"])), "the bounty news does not replace the great beast's")
	for x in gs.roamers_here():
		assert_true(int(x["slot"]) != 100 and int(x["slot"]) != Wildlife.GREAT_SLOT, "no roamer reappears today")
	def["enemy"] = old_enemy
	_finish(gs)


func test_display_name_great() -> void:
	var d := data()
	assert_eq(Wildlife.display_name(d, "wild_boar", true), "Great " + String(d.enemies["wild_boar"]["name"]))
	assert_eq(Wildlife.display_name(d, "wild_boar", false), String(d.enemies["wild_boar"]["name"]))


func test_wild_hunt_loss_keeps_bounty_and_beast_is_down() -> void:
	var gs := _gs()
	var strong: Dictionary = gs.data.enemies["wild_boar"].duplicate(true)
	strong.merge({"id": "t_titan", "attack": 5000, "hp": 50000, "defense": 5000}, true)
	gs.data.enemies["t_titan"] = strong
	var c := _start_hunt(gs, "t_titan")
	gs.take_bounty("t_bounty")
	var won: bool = gs.engage_roamer(100)
	assert_false(won)
	if c.alive:
		assert_eq(String(c.bounty.get("id", "")), "t_bounty", "bounty kept")
		assert_eq(LifeStats.get_stat(c, "bounties_done"), 0, "nothing paid")
		assert_true(Wildlife.bounty_roamer(c, gs.data, "misty_forest", int(GameClock.total_days), gs.world_flags).is_empty(), "down for the day")
	_finish(gs)


func test_wild_hunt_never_shows_a_deadly_lethal_target() -> void:
	var gs := _gs()
	var foe: Dictionary = gs.data.enemies["mist_wolf"].duplicate(true)
	foe.merge({"id": "t_titan", "realm": "core_formation", "attack": 900, "hp": 9000, "lethal": true}, true)
	gs.data.enemies["t_titan"] = foe
	var c := _start_hunt(gs, "t_titan")
	gs.take_bounty("t_bounty")
	assert_true(Wildlife.bounty_roamer(c, gs.data, "misty_forest", int(GameClock.total_days), {}).is_empty())
	_finish(gs)


func test_wild_hunt_journal_note() -> void:
	var gs := _gs()
	_weakling(gs)
	var c := _start_hunt(gs, "t_weakling")
	gs.take_bounty("t_bounty")
	var day := int(GameClock.total_days)
	var lines := ""
	for e: Dictionary in Guidance.journal(c, gs.data, gs.world_flags, day, "misty_forest"):
		lines += String(e["text"]) + "\n"
	assert_true(lines.contains("roams the"), lines)
	_finish(gs)


func test_wild_hunt_never_shows_an_easy_lethal_or_non_beast_target() -> void:
	# [REVIEW] Lethal hunts stay exploration-only even when the player outclasses them, and a bounty on a
	# cultivator or ghost never walks the map as a beast figure.
	var gs := _gs()
	var easy_lethal: Dictionary = gs.data.enemies["wild_boar"].duplicate(true)
	easy_lethal.merge({"id": "t_easy_lethal", "hp": -1000, "attack": -1000, "defense": -1000, "speed": -1000, "lethal": true}, true)
	gs.data.enemies["t_easy_lethal"] = easy_lethal
	var c := _start_hunt(gs, "t_easy_lethal")
	gs.take_bounty("t_bounty")
	assert_true(Wildlife.bounty_roamer(c, gs.data, "misty_forest", int(GameClock.total_days), {}).is_empty(), "easy lethal")
	_finish(gs)
	var person: Dictionary = gs.data.enemies["wild_boar"].duplicate(true)
	person.merge({"id": "t_bandit", "hp": -1000, "attack": -1000, "defense": -1000, "speed": -1000, "tags": ["cultivator"]}, true)
	gs.data.enemies["t_bandit"] = person
	c = _start_hunt(gs, "t_bandit")
	gs.take_bounty("t_bounty")
	assert_true(Wildlife.bounty_roamer(c, gs.data, "misty_forest", int(GameClock.total_days), {}).is_empty(), "non-beast")
	_finish(gs)
	gs.data.enemies.erase("t_easy_lethal")
	gs.data.enemies.erase("t_bandit")


## C-514: a bounty with a min_stage always names the realm it counts in, and the
## stage exists in that realm; the foes rated 0-30% at their realm's gate open later.
func test_min_stage_names_a_realm() -> void:
	for id: String in data().bounties:
		var b: Dictionary = data().bounties[id]
		if not b.has("min_stage"):
			continue
		assert_true(b.has("min_realm"), id + " has min_stage without min_realm")
		var idx: int = data().realm_index_of(String(b.get("min_realm", "")))
		assert_true(idx >= 0, id + " min_realm unknown")
		assert_true(int(b["min_stage"]) < data().realms[idx].stage_count(), id + " min_stage past the realm")
	for id: String in ["azure_crane_bounty", "rogue_cultivator_bounty", "ridge_stone_ape_bounty", "sword_madman_bounty"]:
		assert_true(int(data().bounties[id].get("min_stage", 0)) >= 3, id + " should open at a later stage")


## C-517: the two bounties that had no fair stage now name weaker variants whose entry
## odds (typical player at min_realm/min_stage) land in the 40-60% band.
func test_wolf_and_ghost_bounties_enter_fair() -> void:
	var CB: GDScript = load("res://tests/sim/combat_balance.gd")
	for id: String in ["blood_eyed_wolf_bounty", "drowned_yin_ghost_bounty"]:
		var b: Dictionary = data().bounties[id]
		var realm: int = data().realm_index_of(String(b["min_realm"]))
		var stage: int = int(b.get("min_stage", 0))
		var enemy: Dictionary = data().enemies[String(b["enemy"])]
		var rate: float = CB.win_rate(CB.typical_player(data(), realm, stage), data(), enemy, 200)
		assert_true(rate >= 0.38 and rate <= 0.62, "%s entry odds %.2f outside 40-60%%" % [id, rate])


func test_hunt_label_one_shape() -> void:
	var board: GDScript = load("res://src/world/interactables/bounty_board.gd")
	assert_eq(board.hunt_label("Boar", 0.0, "Misty Forest", " (3 days away)", "143 stones (+30%)", true), "[Deadly] Boar · Misty Forest (3 days away) · 143 stones (+30%) · 0 in 100, to the death")
	assert_eq(board.hunt_label("Wolf", 0.95, "Qingshi", " (here)", "20 stones", false), "[Easy] Wolf · here · 20 stones · 95 in 100")


func test_board_hunt_description_names_the_foe_style() -> void:
	var gs := _gs()
	var c := _qi(3)
	gs.start_session(c)
	var had := {}
	for k: String in gs.data.enemies:
		had[k] = gs.data.enemies[k].get("style", null)
		gs.data.enemies[k]["style"] = "brute"
	var board: Node = load("res://src/world/interactables/bounty_board.gd").new()
	var hunts: Array = board.get_options().filter(func(o: Dictionary) -> bool: return o.has("foe"))
	assert_false(hunts.is_empty())
	assert_true(String(hunts[0]["description"]).contains("until you fight it"), String(hunts[0]["description"]))
	var foe: Dictionary = hunts[0]["foe"]
	c.wins_by_foe[String(foe.get("id", foe.get("name", "")))] = 1
	var again: Array = board.get_options().filter(func(o: Dictionary) -> bool: return o.has("foe"))
	var found := false
	for o: Dictionary in again:
		if String(o["description"]).contains("counters it"):
			found = true
	assert_true(found, "a known foe shows its counter")
	for k: String in had:  # shared data: restore
		if had[k] == null:
			gs.data.enemies[k].erase("style")
		else:
			gs.data.enemies[k]["style"] = had[k]
	gs.end_session()
