extends TestCase
## GUIDE-330: an open friend request stays on the Next steps card until it is done or expires.

const DAY := 1000


func _start() -> Dictionary:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Aider", gs.data, seeded_rng(5))
	gs.start_session(c)
	gs.current_region = "qingshi_village"
	var npc: CharacterData = gs.npcs["xiao_ling"]
	npc.realm_index = 1
	npc.stage = gs.data.realms[1].stage_count() - 1
	npc.qi = gs.data.realms[1].qi_required(npc.stage) + 1.0
	return {"gs": gs, "c": c, "npc": npc}


func _ask(c: CharacterData, item: String, day: int) -> void:
	c.friend_aid["xiao_ling"] = {"realm": 2, "item": item, "day": day}


func test_held_item_says_bring() -> void:
	var s := _start()
	var c: CharacterData = s["c"]
	var gs: Node = s["gs"]
	_ask(c, "qi_gathering_pill", DAY - 10)
	c.add_item("qi_gathering_pill", 1)
	var line := Guidance.friend_aid_hint(c, gs.data, gs.npcs, "qingshi_village", DAY)
	assert_true(line.begins_with("Bring Qi Gathering Pill to Xiao Ling"), line)
	assert_true(line.contains("(50 days left)"), line)
	gs.end_session()


func test_not_held_names_seller_and_price() -> void:
	var s := _start()
	var c: CharacterData = s["c"]
	var gs: Node = s["gs"]
	_ask(c, "qi_gathering_pill", DAY - 10)
	var seller := Guidance.merchant_place(gs.data, "qingshi_village", "qi_gathering_pill")
	assert_false(seller.is_empty(), "fixture: Qingshi sells the pill")
	var line := Guidance.friend_aid_hint(c, gs.data, gs.npcs, "qingshi_village", DAY)
	assert_true(line.contains("sold by the " + String(seller["display_name"])), line)
	assert_true(line.contains("15 stones"), line)
	assert_true(line.contains("50 days left"), line)
	gs.end_session()


func test_nowhere_to_buy_still_shows_days_left() -> void:
	var s := _start()
	var c: CharacterData = s["c"]
	var gs: Node = s["gs"]
	_ask(c, "nascent_soul_pill", DAY - 59)
	var line := Guidance.friend_aid_hint(c, gs.data, gs.npcs, "qingshi_village", DAY)
	assert_true(line.begins_with("Xiao Ling needs a"), line)
	assert_true(line.contains("1 day left"), line)
	gs.end_session()


func test_expired_done_or_same_day_shows_nothing() -> void:
	var s := _start()
	var c: CharacterData = s["c"]
	var gs: Node = s["gs"]
	_ask(c, "qi_gathering_pill", DAY - 61)
	assert_eq(Guidance.friend_aid_hint(c, gs.data, gs.npcs, "qingshi_village", DAY), "", "expired")
	_ask(c, "qi_gathering_pill", DAY)
	assert_eq(Guidance.friend_aid_hint(c, gs.data, gs.npcs, "qingshi_village", DAY), "", "the day of the ask has its own card")
	c.friend_aid.clear()
	assert_eq(Guidance.friend_aid_hint(c, gs.data, gs.npcs, "qingshi_village", DAY), "", "given")
	gs.end_session()


func test_line_ranks_in_the_first_four_hints() -> void:
	var s := _start()
	var c: CharacterData = s["c"]
	var gs: Node = s["gs"]
	_ask(c, "qi_gathering_pill", DAY - 10)
	var hints := Guidance.hints(c, gs.data, 1.0, 6, gs.npcs, gs.world_flags, "qingshi_village", DAY, gs.npc_favor)
	var at := -1
	for i in hints.size():
		if hints[i].contains("Xiao Ling") and hints[i].contains("Qi Gathering Pill"):
			at = i
	assert_true(at >= 0 and at <= 3, "request line within the first 4: %s" % [hints])
	gs.end_session()
