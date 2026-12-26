extends TestCase
## SIM-346: a grown child at home lends a hand once a month.

const REGION := "qingshi_village"


func _setup() -> Array:
	var d := data()
	var c := new_character()
	var kid := CharacterData.new()
	kid.id = "kid"
	kid.name = "Kid"
	kid.age_days = 20 * Calendar.DAYS_PER_YEAR
	kid.home_region = REGION
	kid.training = {"assignment": "profession", "profession": "alchemist"}
	c.children.append("kid")
	return [d, c, {"kid": kid}, kid]


func _help(s: Array, flags: Dictionary, day: int, favor: Dictionary = {}) -> Array[Dictionary]:
	return Children.adult_help(s[1], s[2], s[0], seeded_rng(), flags, day, favor, REGION)


func test_given_once_a_month() -> void:
	var s := _setup()
	var flags := {}
	var out := _help(s, flags, 100)
	assert_eq(out.size(), 1, "helps")
	assert_true(int(out[0]["stones"]) >= 3 and int(out[0]["stones"]) <= 8, "stone range")
	assert_true(String(out[0]["text"]).contains("Kid brings home"), "text")
	assert_eq(_help(s, flags, 110).size(), 0, "same month")
	assert_eq(_help(s, flags, 100 + Calendar.DAYS_PER_MONTH).size(), 1, "next month")


func test_age_gated() -> void:
	var s := _setup()
	s[3].age_days = 10 * Calendar.DAYS_PER_YEAR
	assert_eq(_help(s, {}, 100).size(), 0)


func test_sect_child_skipped() -> void:
	var s := _setup()
	Sects.npc_join(s[3], s[0], String(s[0].sects.keys()[0]))
	assert_eq(_help(s, {}, 100).size(), 0)


func test_away_from_home_skipped() -> void:
	var s := _setup()
	s[3].home_region = "withered_bone_marsh"
	assert_eq(_help(s, {}, 100).size(), 0)


func test_low_favor_skipped() -> void:
	var s := _setup()
	assert_eq(_help(s, {}, 100, {"kid": -1}).size(), 0)


func test_no_profession_skipped() -> void:
	var s := _setup()
	s[3].training = {}
	assert_eq(_help(s, {}, 100).size(), 0)


func test_validation() -> void:
	var d := data()
	assert_eq(Children.validate(d).size(), 0, "shipped data valid")
	var saved: Dictionary = d.family["adult_child_help"]
	d.family["adult_child_help"] = {"stones": [5, 2], "item_chance": 2.0, "items_by_profession": {"nope": ["no_item"]}}
	assert_true(Children.validate(d).size() >= 4, "bad values")
	d.family["adult_child_help"] = saved


func test_game_state_pays_and_posts() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Integration", gs.data, seeded_rng(4242))
	gs.start_session(c)
	var kid := CharacterData.new()
	kid.id = "kid_help"
	kid.name = "Kid"
	kid.age_days = 20 * Calendar.DAYS_PER_YEAR
	kid.home_region = gs.current_region
	kid.training = {"assignment": "profession", "profession": "alchemist"}
	gs.npcs["kid_help"] = kid
	c.children.append("kid_help")
	var before := c.item_count("spirit_stone")
	gs._on_days_advanced(1)
	assert_true(c.item_count("spirit_stone") >= before + 3, "stones arrive")
