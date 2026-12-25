extends TestCase
## SIM-326: a spouse who writes when the player has been away (Letters.spouse_letter / spouse_arrival).


func _setup() -> Dictionary:
	var c := new_character()
	var spouse := new_character(2)
	spouse.id = "spouse_1"
	spouse.name = "Lian"
	spouse.home_region = "qingshi_village"
	c.spouses.append(spouse.id)
	return {"c": c, "npcs": {spouse.id: spouse}, "favor": {spouse.id: 40}, "flags": {}}


func _letter(s: Dictionary, today: int, region: String = "withered_bone_marsh") -> Dictionary:
	return Letters.spouse_letter(s["c"], s["npcs"], s["favor"], data(), s["flags"], today, region)


func test_data_validates() -> void:
	assert_eq(Letters.validate(data()).size(), 0)
	var d := data()
	var saved: Dictionary = d.family["spouse_letter"].duplicate(true)
	d.family["spouse_letter"]["lines"] = ["one"]
	assert_eq(Letters.validate(d).size(), 1)
	d.family["spouse_letter"] = saved


func test_no_letter_before_away_days_one_after() -> void:
	var s := _setup()
	assert_true(_letter(s, 100).is_empty(), "first sight starts the clock")
	assert_true(_letter(s, 189).is_empty(), "89 days away")
	var got := _letter(s, 190)
	assert_false(got.is_empty(), "90 days away")
	assert_eq(got["npc_id"], "spouse_1")
	assert_true(String(got["text"]).contains("Lian"))


func test_cooldown() -> void:
	var s := _setup()
	_letter(s, 0)
	assert_false(_letter(s, 90).is_empty())
	assert_true(_letter(s, 200).is_empty(), "inside the 180-day cooldown")
	assert_false(_letter(s, 270).is_empty(), "cooldown over")


func test_widowed_or_in_spouse_region_gets_none() -> void:
	var s := _setup()
	_letter(s, 0)
	assert_true(_letter(s, 500, "qingshi_village").is_empty(), "same region: no letter, clock resets")
	assert_true(_letter(s, 560).is_empty(), "only 60 days since the clock reset")
	s["npcs"]["spouse_1"].alive = false
	assert_true(_letter(s, 900).is_empty(), "widowed")


func test_arrival_bonus_once_and_only_in_window() -> void:
	var s := _setup()
	_letter(s, 0)
	_letter(s, 90)
	var gain := Letters.spouse_arrival(s["c"], s["npcs"], s["favor"], data(), s["flags"], 100, "qingshi_village")
	assert_eq(gain, 3)
	assert_eq(int(s["favor"]["spouse_1"]), 43)
	assert_eq(Letters.spouse_arrival(s["c"], s["npcs"], s["favor"], data(), s["flags"], 101, "qingshi_village"), 0, "once")
	var late := _setup()
	_letter(late, 0)
	_letter(late, 90)
	assert_eq(Letters.spouse_arrival(late["c"], late["npcs"], late["favor"], data(), late["flags"], 125, "qingshi_village"), 0, "31 days later")
	var wrong := _setup()
	_letter(wrong, 0)
	_letter(wrong, 90)
	assert_eq(Letters.spouse_arrival(wrong["c"], wrong["npcs"], wrong["favor"], data(), wrong["flags"], 95, "withered_bone_marsh"), 0, "another region")


func test_letter_region_for_travel_button() -> void:
	var s := _setup()
	_letter(s, 0)
	_letter(s, 90)
	assert_eq(Letters.spouse_letter_region(data(), s["flags"], "spouse_1", 100), "qingshi_village")
	assert_eq(Letters.spouse_letter_region(data(), s["flags"], "other", 100), "")
	assert_eq(Letters.spouse_letter_region(data(), s["flags"], "spouse_1", 130), "")


func test_game_state_arrival_bonus() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Walker", gs.data, seeded_rng()))
	var spouse := new_character(2)
	spouse.id = "spouse_gs"
	spouse.name = "Lian"
	spouse.home_region = "qingshi_village"
	gs.npcs[spouse.id] = spouse
	gs.player.spouses.append(spouse.id)
	gs.npc_favor[spouse.id] = 10
	gs.current_region = "withered_bone_marsh"
	gs.world_flags[Letters.SPOUSE_PENDING_FLAG] = {"npc_id": spouse.id, "region": "qingshi_village", "day": GameClock.total_days}
	gs._set_region("qingshi_village", true)
	assert_eq(int(gs.npc_favor[spouse.id]), 13)
	gs.current_region = "withered_bone_marsh"
	gs._set_region("qingshi_village", true)
	assert_eq(int(gs.npc_favor[spouse.id]), 13, "no second bonus")
