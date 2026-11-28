extends TestCase
## FOLK-061: exploring a day with a sect-mate friend.

const HOME := "fallen_star_market"


func _start() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var p := new_character()
	p.realm_index = 1
	p.sect = {"id": "myriad_treasure_pavilion", "rank": 1, "contribution": 300}
	gs.start_session(p)
	gs.current_region = HOME
	gs.npc_favor["xiao_ling"] = 60
	gs.npcs["xiao_ling"].realm_index = 1
	gs.npcs["xiao_ling"].alignment = 0
	return gs


func test_validate_and_rules() -> void:
	assert_eq(Folk.validate_outing(data()).size(), 0)
	assert_true(not Folk.outing_rules(data()).is_empty())


func test_no_mate_no_hint() -> void:
	var gs := _start()
	assert_eq(Folk.outing_mate(gs.player, gs.data, gs.npcs, gs.world_flags, HOME, 100), "")
	assert_eq(Folk.outing_hint(gs.player, gs.data, gs.npcs, gs.world_flags, HOME, 100), "")


func test_hint_cooldown_and_non_sect_friend() -> void:
	var gs := _start()
	gs.invite_friend_to_sect("xiao_ling")
	var hint := Folk.outing_hint(gs.player, gs.data, gs.npcs, gs.world_flags, HOME, 100)
	assert_true(hint.begins_with("Explore ") and hint.ends_with(" with Xiao Ling"), hint)
	assert_eq(Folk.outing_hint(gs.player, gs.data, gs.npcs, gs.world_flags, "misty_forest", 100), "", "only at the hall")
	Folk.start_outing(gs.player, "xiao_ling", 100)
	assert_eq(Folk.outing_mate(gs.player, gs.data, gs.npcs, gs.world_flags, HOME, 150), "", "cooldown")
	assert_eq(Folk.outing_mate(gs.player, gs.data, gs.npcs, gs.world_flags, HOME, 190), "xiao_ling")
	assert_eq(Folk.companion_today(gs.player, 100), "xiao_ling", "fights beside you that day only")
	assert_eq(Folk.companion_today(gs.player, 101), "")
	var rogue := new_character()
	assert_eq(Folk.outing_mate(rogue, gs.data, gs.npcs, gs.world_flags, HOME, 100), "")


func test_explore_with_mate_action() -> void:
	var gs := _start()
	gs.invite_friend_to_sect("xiao_ling")
	var day0: int = GameClock.total_days
	var favor0: int = gs.npc_favor["xiao_ling"]
	gs.explore_with_mate()
	assert_eq(gs.npc_favor["xiao_ling"], favor0 + 3)
	assert_true(GameClock.total_days > day0, "a day passed")
	assert_true(Folk.outing_wait(gs.player, gs.data, GameClock.total_days) > 0)
	var days1: int = GameClock.total_days
	gs.explore_with_mate()
	assert_eq(GameClock.total_days, days1, "cooldown refuses a second outing")
