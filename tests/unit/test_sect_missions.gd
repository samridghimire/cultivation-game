extends TestCase
## G-008: sect missions (data/sect_missions.json, Sects missions, GameState.take_mission).


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _disciple(sect_id: String = "azure_cloud_sect") -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": sect_id, "rank": 0, "contribution": 0}
	return c


func test_mission_data_is_valid() -> void:
	assert_true(Sects.validate_missions(data()).is_empty(), str(Sects.validate_missions(data())))
	assert_gt(data().sect_missions.size(), 0)
	var d := GameData.new()
	d.realms = data().realms
	d.sect_missions = {"bad": {"id": "bad", "kind": "duel", "sects": ["nope"], "days": 0, "enemy": "ghost", "requires": {"items": {"air": 1}}}}
	assert_eq(Sects.validate_missions(d).size(), 5, "kind, sect, days, enemy, item")
	d.sect_missions = {"hunt": {"id": "hunt", "kind": "hunt", "days": 1}}
	assert_eq(Sects.validate_missions(d).size(), 1, "hunts need an enemy")
	d.sect_missions = {"deep": {"id": "deep", "kind": "gather", "days": 1, "min_realm": "mortal", "min_stage": 1}}
	assert_eq(Sects.validate_missions(d).size(), 1, "mortals have a single stage")
	d.sect_missions["deep"]["min_realm"] = "qi_refining"
	assert_eq(Sects.validate_missions(d).size(), 0)
	d.sect_mission_loss_cooldown_days = -1
	assert_eq(Sects.validate_missions(d).size(), 1, "loss_cooldown_days must be >= 0")


func test_missions_offered_per_sect() -> void:
	assert_true(Sects.available_missions(new_character(), data()).is_empty(), "rogues get no missions")
	var azure := Sects.available_missions(_disciple("azure_cloud_sect"), data())
	var blood := Sects.available_missions(_disciple("blood_lotus_sect"), data())
	assert_true(azure.has("gather_spirit_herbs") and blood.has("gather_spirit_herbs"), "generic missions for everyone")
	assert_true(azure.has("drive_off_fog_antler_stag"))
	assert_false(blood.has("drive_off_fog_antler_stag"), "sect-specific missions")
	assert_true(Sects.check_mission(_disciple("blood_lotus_sect"), data(), "drive_off_fog_antler_stag") != "")


func test_mission_requirements() -> void:
	var c := _disciple()
	assert_true(Sects.check_mission(new_character(), data(), "gather_spirit_herbs").contains("sect"), "rogue")
	assert_true(Sects.check_mission(c, data(), "gather_spirit_herbs").contains("Spirit Herb"), "needs herbs")
	c.add_item("spirit_herb", 5)
	assert_eq(Sects.check_mission(c, data(), "gather_spirit_herbs"), "")
	assert_true(Sects.check_mission(c, data(), "purge_demonic_cultivator") != "", "rank too low")
	c.sect["rank"] = 1
	assert_true(Sects.check_mission(c, data(), "purge_demonic_cultivator") != "", "realm too low for a Foundation foe")
	c.realm_index = 2
	assert_true(Sects.check_mission(c, data(), "purge_demonic_cultivator") != "", "stage 0 Foundation is too raw for the demonic cultivator (QA-007g)")
	c.stage = 1
	assert_eq(Sects.check_mission(c, data(), "purge_demonic_cultivator"), "")
	c.stage = 0
	c.realm_index = 0
	assert_true(Sects.check_mission(c, data(), "cull_mist_wolves") != "", "realm too low")
	assert_true(Sects.check_mission(c, data(), "no_such_mission") != "")


func test_mission_min_stage() -> void:
	var c := _disciple("blood_lotus_sect")
	var stage := int(data().sect_missions["cull_mist_wolves"]["min_stage"])
	assert_gt(stage, 0, "the mist wolf hunt waits for a later layer")
	c.stage = stage - 1
	assert_true(Sects.check_mission(c, data(), "cull_mist_wolves").contains(data().realms[1].stage_label(stage)), "names the stage needed")
	c.stage = stage
	assert_eq(Sects.check_mission(c, data(), "cull_mist_wolves"), "")
	c.realm_index = 2
	c.stage = 0
	assert_true(Sects.check_mission(c, data(), "cull_mist_wolves").begins_with("Beneath you now"), "C-313: a Foundation disciple has outgrown the wolf hunt")


func test_mission_danger() -> void:
	var c := _disciple()
	assert_eq(Sects.mission_danger(c, data(), "gather_spirit_herbs"), "", "no fight")
	assert_eq(Sects.mission_danger(c, data(), "no_such_mission"), "")
	assert_eq(Sects.mission_danger(c, data(), "purge_demonic_cultivator"), "Deadly", "a Foundation foe for a Qi Refining disciple")
	assert_eq(Sects.mission_danger(c, data(), "escort_mortal_villagers"), "Weak")
	c.realm_index = 3
	assert_eq(Sects.mission_danger(c, data(), "purge_demonic_cultivator"), "Weak")


func test_complete_mission_hands_in_items_and_rewards() -> void:
	var c := _disciple()
	c.add_item("spirit_herb", 6)
	var stones := c.item_count("spirit_stone")
	var mission: Dictionary = data().sect_missions["gather_spirit_herbs"]
	var result := Sects.complete_mission(c, data(), "gather_spirit_herbs", {})
	assert_true(result["ok"])
	assert_eq(c.item_count("spirit_herb"), 1, "five herbs handed in")
	assert_eq(c.item_count("spirit_stone"), stones + int(mission["rewards"]["items"]["spirit_stone"]))
	assert_eq(int(c.sect["contribution"]), int(mission["contribution"]))
	assert_eq(int(result["days"]), int(mission["days"]))
	assert_eq(Sects.mission_cooldown_left(c, "gather_spirit_herbs"), int(mission["cooldown_days"]))
	c.add_item("spirit_herb", 10)
	assert_true(Sects.check_mission(c, data(), "gather_spirit_herbs").contains("not offered again"), "cooldown")
	c.age_days += int(mission["cooldown_days"])
	assert_eq(Sects.check_mission(c, data(), "gather_spirit_herbs"), "", "available after the cooldown")


func test_mission_contribution_promotes() -> void:
	var c := _disciple()
	c.sect["contribution"] = 490
	c.add_item("spirit_herb", 5)
	var d := GameData.load_from_dir()
	(d.sects[c.sect["id"]] as SectDef).ranks[1].erase("trial")
	(d.sects[c.sect["id"]] as SectDef).ranks[1].erase("by_contest")  # SECT-050: rank 1 is otherwise won at the contest
	assert_true(Sects.complete_mission(c, d, "gather_spirit_herbs", {})["promoted"])
	assert_eq(int(c.sect["rank"]), 1)


func test_mission_cooldowns_round_trip_in_saves() -> void:
	var c := _disciple()
	c.mission_cooldowns["gather_spirit_herbs"] = 1234
	var back := CharacterData.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	assert_eq(back.mission_cooldowns, {"gather_spirit_herbs": 1234})
	assert_true(CharacterData.from_dict({}).mission_cooldowns.is_empty(), "old saves load")


func test_game_state_take_missions() -> void:
	var gs: Node = _root().get_node("GameState")
	var clock: Node = _root().get_node("GameClock")
	var c := CharacterFactory.create("Disciple", gs.data, seeded_rng())
	gs.start_session(c)
	gs.take_mission("gather_spirit_herbs")
	assert_eq(clock.total_days, 0, "rogue: refused, no time passes")
	c.realm_index = 4  # strong enough to beat a mortal bandit every time
	c.alignment = 0
	gs.join_sect("azure_cloud_sect")
	assert_false(c.is_rogue())
	c.add_item("spirit_herb", 5)
	gs.take_mission("gather_spirit_herbs")
	assert_eq(c.item_count("spirit_herb"), 0)
	assert_eq(int(c.sect["contribution"]), int(gs.data.sect_missions["gather_spirit_herbs"]["contribution"]))
	var days: int = clock.total_days
	assert_eq(days, int(gs.data.sect_missions["gather_spirit_herbs"]["days"]))
	var contribution := int(c.sect["contribution"])
	var alignment := c.alignment
	c.realm_index = 1  # SIM-292: the stag mission is a Qi Refining errand (it was capped at Foundation, C-343)
	c.stage = 9  # a late Qi Refining disciple beats the stag
	for attr: String in ["strength", "constitution", "agility", "spirit"]:
		c.attributes[attr] = 60  # strong enough to beat the stag every time
	gs.take_mission("drive_off_fog_antler_stag")
	assert_gt(int(c.sect["contribution"]), contribution, "won the fight, mission done")
	assert_gt(c.alignment, alignment, "righteous mission")
	assert_gt(clock.total_days, days + int(gs.data.sect_missions["drive_off_fog_antler_stag"]["days"]) - 1, "fight + mission days")
	var saved: Dictionary = gs.to_save_dict()
	gs.load_save_dict(JSON.parse_string(JSON.stringify(saved)))
	assert_gt(Sects.mission_cooldown_left(gs.player, "drive_off_fog_antler_stag"), 0, "cooldown survives a save")
	gs.end_session()


## MISSION-001: a mission can be taken only where the board is: a region with a sect_hall place or the sect's home region.
func test_take_mission_needs_the_board() -> void:
	var gs: Node = _root().get_node("GameState")
	var halls: Array[String] = []
	for id: String in gs.data.regions:
		var places: Array = gs.data.regions[id].get("places", [])
		if places.any(func(p: Dictionary) -> bool: return p.get("type", "") == "sect_hall"):
			halls.append(id)
	assert_true(halls.has("qingshi_village"), "Qingshi has a hall")
	for region in ["misty_forest", "qingshi_village", "azure_peak", "withered_bone_marsh"]:
		var c := CharacterFactory.create("Disciple", gs.data, seeded_rng())
		gs.start_session(c)
		c.realm_index = 4
		c.alignment = 0
		gs.join_sect("azure_cloud_sect")
		gs.current_region = region
		c.add_item("spirit_herb", 5)
		gs.take_mission("gather_spirit_herbs")
		var taken: bool = int(c.sect["contribution"]) > 0
		assert_eq(taken, region != "misty_forest" and region != "withered_bone_marsh", "mission in %s" % region)
		if region == "misty_forest" or region == "withered_bone_marsh":
			assert_true(Sects.check_mission(c, gs.data, "gather_spirit_herbs", gs.world_flags, region).begins_with("The mission board is at a sect hall (nearest: "))
		gs.end_session()


## G-008f: every sect posts at least two Core Formation missions, and missions
## against late-Qi-Refining foes wait for a late-Qi-Refining disciple.
func test_mission_content_spans_realms() -> void:
	var d := data()
	var core := d.realm_index_of("core_formation")
	for sect_id in d.sects:
		var count := 0
		for m: Dictionary in d.sect_missions.values():
			var sects: Array = m.get("sects", [])
			if (sects.is_empty() or sects.has(sect_id)) and d.realm_index_of(String(m.get("min_realm", "mortal"))) == core:
				count += 1
		assert_true(count >= 2, "%s has %d Core Formation missions" % [sect_id, count])
	for m: Dictionary in d.sect_missions.values():
		if String(m.get("enemy", "")) in ["rogue_cultivator", "stone_ape"]:
			assert_true(int(m.get("min_stage", 0)) >= 6 or d.realm_index_of(String(m.get("min_realm", "mortal"))) > 1, "%s sends a fresh Qi Refining disciple to a late-Qi-Refining foe" % m["id"])


func test_item_missions_pay_at_least_the_items_cost() -> void:
	for id in data().sect_missions:
		var m: Dictionary = data().sect_missions[id]
		var cost := 0
		for item_id in m.get("requires", {}).get("items", {}):
			cost += int(data().items[item_id].get("price", 0)) * int(m["requires"]["items"][item_id])
		if cost == 0:
			continue
		# C-359: a member buys at the best reputation tier's price, so floor against that.
		var best_mult := 1.0
		for t: Dictionary in data().sect_reputation.get("tiers", []):
			best_mult = minf(best_mult, float(t.get("price_mult", 1.0)))
		var member_cost := int(round(cost * best_mult))
		var pay := int(m.get("rewards", {}).get("items", {}).get("spirit_stone", 0))
		assert_true(pay >= int(ceil(member_cost * 1.2)), "%s pays %d for items costing %d to a member" % [id, pay, member_cost])


## MISS-001: a lost mission fight cools the mission down.
func test_fail_mission_sets_cooldown_and_loss_day() -> void:
	var c := _disciple()
	c.age_days = 1000
	Sects.fail_mission(c, data(), "cull_mist_wolves")
	assert_eq(Sects.mission_cooldown_left(c, "cull_mist_wolves"), 7)
	assert_eq(Sects.last_loss_days_ago(c, "cull_mist_wolves"), 0)
	assert_eq(Sects.last_loss_days_ago(c, "gather_spirit_herbs"), -1)
	c.age_days += 2
	assert_eq(Sects.last_loss_days_ago(c, "cull_mist_wolves"), 2)
	c.mission_cooldowns["cull_mist_wolves"] = c.age_days + 30
	Sects.fail_mission(c, data(), "cull_mist_wolves")
	assert_eq(Sects.mission_cooldown_left(c, "cull_mist_wolves"), 30, "a longer cooldown is kept")


func test_loss_cooldown_reason_and_completion_clears_it() -> void:
	var c := _disciple()
	c.stage = 1
	Sects.fail_mission(c, data(), "cull_mist_wolves")
	assert_true(Sects.check_mission(c, data(), "cull_mist_wolves").begins_with("You fell to this mission recently"))
	c.mission_cooldowns["cull_mist_wolves"] = 0
	Sects.complete_mission(c, data(), "cull_mist_wolves", {})
	assert_false(c.mission_losses.has("cull_mist_wolves"))
	assert_true(Sects.check_mission(c, data(), "cull_mist_wolves").begins_with("This mission is not offered again"))


func test_zero_loss_cooldown_keeps_old_behaviour() -> void:
	var d := GameData.load_from_dir()
	d.sect_mission_loss_cooldown_days = 0
	var c := _disciple()
	Sects.fail_mission(c, d, "cull_mist_wolves")
	assert_eq(Sects.mission_cooldown_left(c, "cull_mist_wolves"), 0)


func test_mission_losses_round_trip_in_saves() -> void:
	var c := _disciple()
	c.mission_losses["cull_mist_wolves"] = 55
	var back := CharacterData.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	assert_eq(back.mission_losses, {"cull_mist_wolves": 55})
	assert_true(CharacterData.from_dict({}).mission_losses.is_empty(), "old saves load")


func test_game_state_lost_mission_cools_down() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Disciple", gs.data, seeded_rng())
	gs.start_session(c)
	c.realm_index = 1
	c.stage = 1
	gs.join_sect("azure_cloud_sect")
	var wolf: Dictionary = gs.data.enemies["mist_wolf"]
	wolf["hp"] = 1000000
	wolf["attack"] = 1000000
	gs.take_mission("cull_mist_wolves")
	assert_true(gs.player.mission_losses.has("cull_mist_wolves"), "recorded even after a respawn")
	assert_gt(Sects.mission_cooldown_left(gs.player, "cull_mist_wolves"), 0)
	gs.end_session()


## LOG-001: a fight mission opens with one line carrying both the mission and the foe.
func test_fight_mission_posts_one_opening_line() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Disciple", gs.data, seeded_rng())
	gs.start_session(c)
	c.realm_index = 1
	c.stage = 1
	gs.join_sect("azure_cloud_sect")
	var wolf: Dictionary = gs.data.enemies["mist_wolf"]
	wolf["hp"] = 1
	wolf["attack"] = 0
	var heard: Array[String] = []
	var cb := func(text: String, _cat: String) -> void: heard.append(text)
	EventBus.message_posted.connect(cb)
	gs.combat_report_shown = false  # LOG-003: with a report the intro is skipped
	gs.take_mission("cull_mist_wolves")
	EventBus.message_posted.disconnect(cb)
	var opening := heard.filter(func(t: String) -> bool: return t.contains("Sect mission:"))
	assert_eq(opening.size(), 1)
	assert_true(String(opening[0]).contains("You face"))
	gs.end_session()


## MISSION-002: a sect's own hall serves only its disciples; halls without a `sect` serve everyone.
func test_sect_halls_serve_their_own_disciples() -> void:
	var d := data()
	var azure := _disciple("azure_cloud_sect")
	var blood := _disciple("blood_lotus_sect")
	assert_false(Sects.hall_serves(new_character(), {}), "rogue")
	assert_true(Sects.hall_serves(azure, {}), "no sect = open")
	assert_true(Sects.hall_serves(azure, {"sect": "azure_cloud_sect"}))
	assert_false(Sects.hall_serves(blood, {"sect": "azure_cloud_sect"}))
	assert_eq(Sects.board_reason(blood, d, "withered_bone_marsh"), "", "Blood Lotus takes missions in the marsh")
	var reason := Sects.board_reason(azure, d, "withered_bone_marsh")
	assert_true(reason.begins_with("The mission board is at a sect hall (nearest: "), reason)
	assert_false(reason.contains("Blood Lotus Reed Hall"), reason)
	assert_eq(Sects.hall_name(d, "qingshi_village", azure), Sects.hall_name(d, "qingshi_village", blood), "open hall")
	assert_eq(Sects.hall_name(d, "azure_peak", blood), "")


func test_validation_rejects_unknown_hall_sect() -> void:
	var d := GameData.load_from_dir()
	assert_eq(d.load_errors.size(), 0)
	d.regions["qingshi_village"]["places"].append({"type": "sect_hall", "display_name": "X", "sect": "nope"})
	d.load_errors.clear()
	d._validate_world()
	assert_true("unknown sect 'nope'" in "\n".join(d.load_errors))


## C-313: a rank-0 disciple of every sect has a mission to take at every Qi Refining and Foundation stage.
func test_every_sect_has_a_mission_through_foundation() -> void:
	for sect_id: String in data().sects:
		for realm_id: String in ["qi_refining", "foundation_establishment"]:
			for stage in range(0, 4):
				var c := _disciple(sect_id)
				c.realm_index = data().realm_index_of(realm_id)
				c.stage = stage
				var found := false
				for id: String in Sects.available_missions(c, data()):
					var m: Dictionary = data().sect_missions[id]
					if Sects.mission_beneath(c, data(), m) or Sects.mission_rank_realm_reason(c, data(), m) != "":
						continue
					found = true
					break
				assert_true(found, "%s has a mission at %s stage %d" % [sect_id, realm_id, stage])


## C-313: the Foundation boards offer at least two missions of their own per sect.
func test_foundation_missions_per_sect() -> void:
	for sect_id: String in data().sects:
		var n := 0
		for m: Dictionary in data().sect_missions.values():
			if String(m.get("min_realm", "")) == "foundation_establishment" and m.get("sects", []) == [sect_id] and int(m.get("min_rank", 0)) == 0:
				n += 1
		assert_true(n >= 2, "%s has 2+ rank-0 Foundation missions" % sect_id)


## QA-213: mission_offered is the single-mission form of available_missions (check_mission relies on it).
func test_mission_offered_matches_available_missions() -> void:
	for sect_id: String in ["azure_cloud_sect", "myriad_treasure_pavilion"]:
		for realm in [1, 3]:
			var c := _disciple(sect_id)
			c.realm_index = realm
			var avail := Sects.available_missions(c, data(), {})
			for m: Dictionary in data().sect_missions.values():
				assert_eq(Sects.mission_offered(c, data(), m, {}), avail.has(String(m["id"])), "%s %s r%d" % [m["id"], sect_id, realm])
	var rogue := new_character()
	for m: Dictionary in data().sect_missions.values():
		assert_false(Sects.mission_offered(rogue, data(), m, {}), "rogues are offered nothing")


func test_new_disciples_have_enough_chores() -> void:
	# C-423: each first-year sect offers >= 4 rank-0 missions with no item or stage requirement.
	for sect_id in ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]:
		var n: int = 0
		for mid in Sects.available_missions(_disciple(sect_id), data()):
			var m: Dictionary = data().sect_missions[mid]
			if int(m.get("min_rank", 0)) == 0 and int(m.get("min_stage", 0)) == 0 \
					and not m.has("requires") and not m.has("requires_flag"):
				n += 1
		assert_true(n >= 4, "%s has %d free rank-0 chores" % [sect_id, n])


## SECT-047: a rank-1 member can always meet the monthly duty from the cheapest mission that needs no items or flag, done as
## often as its days and cooldown allow in one 30-day month.
func test_rank_one_duty_is_within_one_months_cheapest_missions() -> void:
	var d := GameData.new()
	for sect_id: String in d.sects:
		var duty := int((d.sects[sect_id] as SectDef).ranks[1].get("monthly_duty", 0))
		var cheapest := {}
		for id: String in d.sect_missions:
			var m: Dictionary = d.sect_missions[id]
			var sects: Array = m.get("sects", [])
			if int(m.get("min_rank", 0)) > 1 or (not sects.is_empty() and not sects.has(sect_id)):
				continue
			if m.has("requires") or m.has("requires_flag") or int(m.get("contribution", 0)) <= 0:
				continue
			if cheapest.is_empty() or int(m["contribution"]) < int(cheapest["contribution"]):
				cheapest = m
		assert_false(cheapest.is_empty(), "%s has no plain rank-1 mission" % sect_id)
		if cheapest.is_empty():
			continue
		var spacing := maxi(int(cheapest.get("days", 1)), int(cheapest.get("cooldown_days", 0)))
		var runs := (Calendar.DAYS_PER_MONTH - int(cheapest.get("days", 1))) / spacing + 1
		var month := runs * int(cheapest["contribution"])
		assert_true(duty <= month, "%s rank-1 duty %d exceeds a month of %s (%d)" % [sect_id, duty, cheapest["id"], month])


## SIM-292: the stag mission is a Qi Refining errand; a Foundation disciple is no longer sent after it.
func test_foundation_disciple_is_not_offered_the_stag_mission() -> void:
	var c := CharacterData.new()
	c.realm_index = data().realm_index_of("qi_refining")
	c.stage = 4
	assert_true(Sects.join(c, data(), "azure_cloud_sect")["ok"])
	assert_true(Sects.available_missions(c, data(), {}).has("drive_off_fog_antler_stag"), "Qi Refining still sees it")
	c.realm_index = data().realm_index_of("foundation_establishment")
	for _i in 200:
		assert_false(Sects.available_missions(c, data(), {}).has("drive_off_fog_antler_stag"), "Foundation does not")


## SIM-294: no mission is offered past its foe's realm.
func test_mission_never_offered_past_its_foe() -> void:
	assert_true(Sects.validate_missions(data()).is_empty(), str(Sects.validate_missions(data())))
	var d := GameData.new()
	d.realms = data().realms
	d.enemies = data().enemies
	d.sect_missions = {"fox": {"id": "fox", "kind": "hunt", "days": 1, "enemy": "mist_fox", "min_realm": "qi_refining", "max_realm": "foundation_establishment"}}
	var errors := Sects.validate_missions(d)
	assert_eq(errors.size(), 1, str(errors))
	assert_true(errors[0].contains("Sect mission 'fox' is offered up to foundation_establishment but its enemy 'mist_fox' is qi_refining"), errors[0])
	d.sect_missions["fox"]["max_realm"] = "qi_refining"
	assert_true(Sects.validate_missions(d).is_empty())
	var mortal_foe := ""
	for id: String in data().enemies:
		if String(data().enemies[id].get("realm", "mortal")) == "mortal":
			mortal_foe = id
			break
	d.sect_missions = {"chore": {"id": "chore", "kind": "hunt", "days": 1, "enemy": mortal_foe, "min_realm": "mortal", "max_realm": "qi_refining"}}
	assert_true(Sects.validate_missions(d).is_empty(), "a mortal foe may be offered up to Qi Refining")


func test_senior_call_rows_for_foundation() -> void:
	for sect_id in ["azure_cloud_sect", "blood_lotus_sect"]:
		var flags := {"sect_call_" + sect_id: true}
		var qr := _disciple(sect_id)
		qr.stage = 4
		var senior := _disciple(sect_id)
		senior.realm_index = 2
		var qr_id := SectFactions.call_mission_id(data(), sect_id, qr)
		var senior_id := SectFactions.call_mission_id(data(), sect_id, senior)
		assert_true(qr_id != senior_id)
		assert_true(senior_id.ends_with("_senior"), senior_id)
		var senior_offer := Sects.available_missions(senior, data(), flags)
		assert_eq(Sects.check_mission(qr, data(), qr_id, flags), "")
		assert_true(Sects.check_mission(qr, data(), senior_id, flags) != "", "a Qi Refining disciple is not ready for the senior call")
		assert_eq(Sects.check_mission(senior, data(), senior_id, flags), "")
		assert_false(senior_offer.has(qr_id), "beneath a Foundation disciple")
		assert_gt(int(data().sect_missions[senior_id]["contribution"]), int(data().sect_missions[qr_id]["contribution"]))


func test_sim298_stage_rule_and_stage_zero_tier() -> void:
	var d := GameData.new()
	d.realms = data().realms
	d.enemies = data().enemies
	d.sects = data().sects
	var fe := "foundation_establishment"
	d.sect_missions = {"m": {"id": "m", "kind": "hunt", "days": 1, "enemy": "bandit_chieftain", "min_realm": fe, "max_realm": fe, "min_stage": 0}}
	var errs := Sects.validate_missions(d)
	assert_eq(errs.size(), 1, str(errs))
	assert_true(errs[0].contains("sends stage 0 at a stage 2 foe"), errs[0])
	d.sect_missions["m"]["min_stage"] = 1
	assert_eq(Sects.validate_missions(d).size(), 0, "min_stage 1 passes")
	d.sect_missions = {"m": {"id": "m", "kind": "hunt", "days": 1, "enemy": "wild_boar", "min_realm": "qi_refining", "min_stage": 0}}
	assert_eq(Sects.validate_missions(d).size(), 0, "a foe below the min_realm is not touched")
	var c := _disciple("azure_cloud_sect")
	c.realm_index = data().realm_index_of(fe)
	c.stage = 0
	assert_eq(Sects.check_mission(c, data(), "turn_the_moon_ridge_elk"), "", "stage 0 gets its own tier")
	for id in ["cull_grey_fang_pack", "break_bandit_chieftain"]:
		assert_true(Sects.check_mission(c, data(), id) != "", id)
	c.stage = 1
	for id in ["cull_grey_fang_pack", "break_bandit_chieftain"]:
		assert_eq(Sects.check_mission(c, data(), id), "", id)
