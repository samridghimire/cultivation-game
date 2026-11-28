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


## C-438: a friend with outing_lines speaks in their own voice on a day out.
func test_explore_with_mate_own_line() -> void:
	var gs := _start()
	gs.invite_friend_to_sect("xiao_ling")
	var seen: Array = []
	var cb := func(text: String, _cat: String = "") -> void: seen.append(text)
	EventBus.message_posted.connect(cb)
	gs.explore_with_mate()
	EventBus.message_posted.disconnect(cb)
	var hit := false
	for t in seen:
		for l in gs.data.npcs["xiao_ling"]["outing_lines"]:
			var head := String(l).split("{place}")[0].replace("{player}", gs.player.name)
			if String(t).begins_with(head):
				hit = true
	assert_true(hit, "one of Xiao Ling's outing lines was posted: %s" % str(seen))
	gs.end_session()


func test_outing_line_pick_and_validation() -> void:
	var d := data()
	var def: Dictionary = d.npcs["hunter_ma"]
	var a := Folk.outing_line(def, 10, "Han", "Misty Forest")
	assert_true(a != "" and not a.contains("{"), a)
	assert_eq(a, Folk.outing_line(def, 10, "Han", "Misty Forest"), "stable pick")
	assert_eq(Folk.outing_line({"id": "x"}, 10, "Han", "Y"), "", "no lines, no pick")
	var old: Array = def["outing_lines"]
	def["outing_lines"] = ["a", "b", "c"]
	d.load_errors.clear()
	d._validate()
	assert_true("\n".join(d.load_errors).contains("'hunter_ma' outing_lines needs 1-2"), "\n".join(d.load_errors))
	def["outing_lines"] = ["x".repeat(141)]
	d.load_errors.clear()
	d._validate()
	assert_true("\n".join(d.load_errors).contains("'hunter_ma' outing_lines entries"), "\n".join(d.load_errors))
	def["outing_lines"] = old


## WU-663: the day out emits outing_finished with kind mate_day.
func test_explore_with_mate_emits_summary() -> void:
	var gs := _start()
	gs.invite_friend_to_sect("xiao_ling")
	var got: Array = []
	var cb := func(summary: Dictionary) -> void: got.append(summary)
	EventBus.outing_finished.connect(cb)
	gs.explore_with_mate()
	EventBus.outing_finished.disconnect(cb)
	assert_eq(got.size(), 1)
	assert_eq(String(got[0]["kind"]), "mate_day")
	assert_eq(String(got[0]["mate_id"]), "xiao_ling")
	assert_eq(int(got[0]["contribution"]), 0)
	assert_eq(int(got[0]["days"]), 1)


## RV-020 (review): an encounter card opened by the day out is not left pending back at the hall.
func test_explore_with_mate_leaves_nothing_pending() -> void:
	var gs := _start()
	gs.invite_friend_to_sect("xiao_ling")
	var dest := Folk.outing_dest(gs.player, gs.data, GameClock.total_days)
	var old: Variant = gs.data.regions[dest].get("discovery", null)
	gs.data.regions[dest]["discovery"] = "village_elders_dispute"
	gs.world_flags.erase("discovered_" + dest)
	gs.explore_with_mate()
	if old == null:
		gs.data.regions[dest].erase("discovery")
	else:
		gs.data.regions[dest]["discovery"] = old
	assert_eq(gs.current_region, HOME, "back at the hall")
	assert_eq(gs.pending_encounter, "")
	assert_eq(gs.pending_threat, "")
	assert_false(gs.in_dialogue())
	gs.end_session()
