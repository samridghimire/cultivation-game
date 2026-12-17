extends TestCase
## SIM-079: the test player's delve rule (FirstHour.should_delve).

const FirstHour := preload("res://tests/sim/first_hour.gd")
const REALM := "verdant_remnant"


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _setup() -> Array:
	var gs := _gs()
	var c := new_character(41)
	gs.start_session(c)
	c.realm_index = gs.data.realm_index_of("qi_refining")
	c.add_item("spirit_stone", 50)
	c.stage = 8  # strong enough to beat the floor-1 guardian
	var def := SecretRealms.realm(gs.data, REALM)
	var day := int(def.get("offset_years", 0)) * Calendar.DAYS_PER_YEAR + int(def.get("offset_days", 0)) + 2
	return [c, day]


func test_delves_when_open_reachable_and_paid() -> void:
	var s := _setup()
	assert_true(FirstHour.should_delve(s[0], _gs().data, REALM, s[1], 3))


func test_not_when_floor_one_guardian_is_too_strong() -> void:
	var s := _setup()
	var c: CharacterData = s[0]
	c.stage = 0
	var odds := Combat.win_chance(c, _gs().data, _gs().data.enemies["verdant_wolf"])
	assert_true(odds < FirstHour.DELVE_MIN_ODDS, "a stage-1 newcomer is the underdog (%.2f)" % odds)
	assert_false(FirstHour.should_delve(c, _gs().data, REALM, s[1], 3))


func test_not_when_unreachable_poor_injured_or_too_late() -> void:
	var s := _setup()
	var c: CharacterData = s[0]
	var d: int = s[1]
	var data: GameData = _gs().data
	assert_false(FirstHour.should_delve(c, data, REALM, d, -1), "unreachable")
	var def := SecretRealms.realm(data, REALM)
	assert_false(FirstHour.should_delve(c, data, REALM, d, int(def["open_days"])), "walk outlasts the window")
	assert_false(FirstHour.should_delve(c, data, REALM, d - 10, 3), "sealed")
	c.add_item("spirit_stone", -c.item_count("spirit_stone"))
	assert_false(FirstHour.should_delve(c, data, REALM, d, 3), "no entry fee")
	c.add_item("spirit_stone", 50)
	c.realm_index = data.realm_index_of("foundation_establishment")
	assert_false(FirstHour.should_delve(c, data, REALM, d, 3), "above the realm's range")


func test_far_first_technique_line_parses() -> void:
	var data: GameData = _gs().data
	var ask := FirstHour.parse_far_first_technique(data, "Goal: Learn your first technique: ask Aunt Lin (free) in Qingshi Village (12d)")
	assert_eq(ask.get("verb"), "ask")
	assert_eq(ask.get("who"), "Aunt Lin")
	assert_eq(ask.get("region_id"), "qingshi_village")
	var buy := FirstHour.parse_far_first_technique(data, "Goal: Learn your first technique: buy Cloud-Parting Palm at the Pedlar Kong in Qingshi Village (9d)")
	assert_eq(buy.get("verb"), "buy")
	assert_eq(buy.get("item_name"), "Cloud-Parting Palm")
	assert_eq(buy.get("who"), "Pedlar Kong")
	assert_true(FirstHour.parse_far_first_technique(data, "Goal: Learn your first technique: ask Elder Mo (free)").is_empty())
	assert_true(FirstHour.parse_far_first_technique(data, "Goal: Reach Core (3d)").is_empty())
