extends TestCase
## WU-685: the journal's "Asked of you" rows (Guidance.asked_of_you) and section.

const DAY := 1000


func _start() -> Array:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Asker", gs.data, seeded_rng(5))
	gs.start_session(c)
	gs.current_region = "qingshi_village"
	c.friend_aid.clear()
	c.commissions.clear()
	return [gs, c]


func test_none_is_empty() -> void:
	var s := _start()
	assert_eq(Guidance.asked_of_you(s[1], s[0].data, s[0].npcs, "qingshi_village", DAY).size(), 0)


func test_friend_request_held_and_not_held() -> void:
	var s := _start()
	var gs: Node = s[0]
	var c: CharacterData = s[1]
	c.friend_aid["xiao_ling"] = {"realm": 2, "item": "qi_gathering_pill", "day": DAY - 10}
	c.inventory.erase("qi_gathering_pill")
	var rows := Guidance.asked_of_you(c, gs.data, gs.npcs, "qingshi_village", DAY)
	assert_eq(rows.size(), 1)
	assert_true(String(rows[0]["text"]).begins_with("Xiao Ling: Qi Gathering Pill ("), rows[0]["text"])
	assert_true(String(rows[0]["text"]).ends_with("days left)"), rows[0]["text"])
	assert_false(bool(rows[0]["held"]))
	c.add_item("qi_gathering_pill", 1)
	rows = Guidance.asked_of_you(c, gs.data, gs.npcs, "qingshi_village", DAY)
	assert_true(bool(rows[0]["held"]))
	assert_eq(String(rows[0]["sub"]), "")


func test_lapsed_request_skipped_and_commission_listed_soonest_first() -> void:
	var s := _start()
	var gs: Node = s[0]
	var c: CharacterData = s[1]
	c.friend_aid["xiao_ling"] = {"realm": 2, "item": "qi_gathering_pill", "day": DAY - 500}
	assert_eq(Guidance.asked_of_you(c, gs.data, gs.npcs, "qingshi_village", DAY).size(), 0)
	c.friend_aid["xiao_ling"] = {"realm": 2, "item": "qi_gathering_pill", "day": DAY - 10}
	c.commissions.append({"profession": "alchemist", "recipe": "", "item": "qi_gathering_pill", "count": 3, "reward": 50, "xp": 10, "due_day": DAY + 5})
	var rows := Guidance.asked_of_you(c, gs.data, gs.npcs, "qingshi_village", DAY)
	assert_eq(rows.size(), 2)
	assert_true(String(rows[0]["text"]).begins_with("Order: 3 "), rows[0]["text"])
	assert_true(String(rows[0]["text"]).contains("5 days left"))


func test_journal_shows_section_only_when_asked() -> void:
	var s := _start()
	var gs: Node = s[0]
	var c: CharacterData = s[1]
	var j := JournalScreen.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(j)
	j._build_today(PackedStringArray(["Fresh tracks in Y."]))
	assert_true(j._today.find_child("AskedHeader", true, false) == null)
	c.friend_aid["xiao_ling"] = {"realm": 2, "item": "qi_gathering_pill", "day": GameClock.total_days}
	j._build_today(PackedStringArray(["Fresh tracks in Y."]))
	assert_true(j._today.find_child("AskedHeader", true, false) != null)
	j.queue_free()
	assert_true(gs != null)
