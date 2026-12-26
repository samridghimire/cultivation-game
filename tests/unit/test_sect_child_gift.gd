extends TestCase
## SIM-350: a sect child at rank >= min_rank or Foundation sends a gift with the yearly letter.


func _setup() -> Array:
	var d := data()
	var c := new_character()
	var kid := CharacterData.new()
	kid.id = "kid"
	kid.name = "Kid"
	kid.age_days = 14 * Calendar.DAYS_PER_YEAR
	Sects.npc_join(kid, d, String(d.sects.keys()[0]))
	c.children.append("kid")
	return [d, c, {"kid": kid}, kid]


func _letter(s: Array) -> Array[Dictionary]:
	return Children.sect_letters(s[1], s[2], s[0], {"sect_join_kid": 0}, Calendar.DAYS_PER_YEAR, seeded_rng())


func test_rank_one_gets_no_gift() -> void:
	var s := _setup()
	s[3].sect["rank"] = 1
	var out := _letter(s)
	assert_eq(out.size(), 1)
	assert_eq(int(out[0]["stones"]), 0)
	assert_false(String(out[0]["text"]).contains("With it"))


func test_rank_two_gets_gift() -> void:
	var s := _setup()
	s[3].sect["rank"] = 2
	var out := _letter(s)
	assert_true(int(out[0]["stones"]) >= 5 and int(out[0]["stones"]) <= 12)
	assert_true(String(out[0]["text"]).contains(" With it: %d spirit stones" % int(out[0]["stones"])))


func test_foundation_at_rank_zero_gets_gift() -> void:
	var s := _setup()
	s[3].sect["rank"] = 0
	s[3].realm_index = 2
	assert_true(int(_letter(s)[0]["stones"]) > 0)


func test_no_block_no_gift() -> void:
	var s := _setup()
	s[3].sect["rank"] = 3
	s[0].family.erase("sect_child_gift")
	assert_eq(int(_letter(s)[0]["stones"]), 0)


func test_validation_errors() -> void:
	var d := data()
	d.family["sect_child_gift"] = {"min_rank": 0, "stones": [9, 2], "item_chance": 2, "items_by_sect": {"nope": ["nothing"]}}
	var errs := "\n".join(Children.validate(d))
	assert_true(errs.contains("stones"))
	assert_true(errs.contains("min_rank"))
	assert_true(errs.contains("item_chance"))
	assert_true(errs.contains("unknown sect"))
	assert_true(errs.contains("unknown item"))


func test_game_state_letter_pays_stones() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Integration", gs.data, seeded_rng(4243))
	gs.start_session(c)
	var kid := CharacterData.new()
	kid.id = "kid_gift"
	kid.name = "Kid"
	kid.age_days = 14 * Calendar.DAYS_PER_YEAR
	Sects.npc_join(kid, gs.data, String(gs.data.sects.keys()[0]))
	kid.sect["rank"] = 3
	gs.npcs["kid_gift"] = kid
	c.children.append("kid_gift")
	GameClock.total_days = 2 * Calendar.DAYS_PER_YEAR
	gs.world_flags["sect_join_kid_gift"] = Calendar.DAYS_PER_YEAR
	var before := c.item_count("spirit_stone")
	gs._on_days_advanced(1)
	assert_true(c.item_count("spirit_stone") >= before + 5, "stones arrive with the letter")
