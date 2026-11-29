extends TestCase
## GUIDE-311: Next steps names a friend the sect would take ("Invite <name> into the <sect>").


func _root() -> Node:
	return Engine.get_main_loop().root


func _start() -> Node:
	var gs := _root().get_node("GameState")
	var p := new_character()
	p.realm_index = 1
	p.sect = {"id": "myriad_treasure_pavilion", "rank": 1, "contribution": 300}
	gs.start_session(p)
	gs.current_region = "qingshi_village"
	gs.npc_favor["xiao_ling"] = 60
	gs.npcs["xiao_ling"].realm_index = 1
	gs.npcs["xiao_ling"].alignment = 0
	return gs


func _line(gs: Node, region: String = "qingshi_village") -> String:
	return Guidance.friend_invite_hint(gs.player, gs.data, gs.npcs, gs.npc_favor, gs.world_flags, region)


func test_line_when_offered_and_accepted() -> void:
	var gs := _start()
	var line := _line(gs)
	assert_true(line.begins_with("Invite Xiao Ling into the ") and line.contains(": you would train together"), line)
	assert_eq(Guidance.short_hint(line, gs.data), "Invite Xiao Ling to your sect")


func test_line_names_region_when_elsewhere() -> void:
	var gs := _start()
	assert_true(_line(gs, "withered_bone_marsh").contains(" in Qingshi"), _line(gs, "withered_bone_marsh"))


func test_no_line_when_sect_declines() -> void:
	var gs := _start()
	gs.npcs["xiao_ling"].realm_index = 0
	assert_true(FriendInvite.decline_reason(gs.player, gs.data, gs.npcs["xiao_ling"]) != "")
	assert_true(not _line(gs).begins_with("Invite"), "GUIDE-312: a waiting line, never the invite")


func test_no_line_for_rogue_low_rank_or_low_favor() -> void:
	var gs := _start()
	gs.npc_favor["xiao_ling"] = 10
	assert_eq(_line(gs), "")
	gs.npc_favor["xiao_ling"] = 60
	gs.player.sect["rank"] = 0
	assert_true(not _line(gs).begins_with("Invite"), "GUIDE-312: waiting line instead")
	gs.player.sect = {}
	assert_eq(_line(gs), "")


func test_line_gone_after_inviting() -> void:
	var gs := _start()
	gs.invite_friend_to_sect("xiao_ling")
	assert_eq(_line(gs), "")
	var mates := FriendInvite.sect_mates(gs.player, gs.npcs, gs.data, gs.world_flags)
	assert_eq(mates.size(), 1)
	assert_eq(String(mates[0]["id"]), "xiao_ling")


func test_short_forms_with_names_are_distinct() -> void:
	var d := data()
	var lines := PackedStringArray([
		"Bai Qingwu (Foundation Establishment) here would spar with you: a friendly bout trains your techniques.",
		"Bai Qingwu (Foundation Establishment) here could point out flaws in your Basic Breathing Method.",
		"Invite Bai Qingwu into the Myriad Treasure Pavilion in Qingshi Village: you would train together",
	])
	var seen := {}
	for l in lines:
		var s := Guidance.short_hint(l, d)
		assert_true(not seen.has(s), "duplicate short form: " + s)
		assert_true(not s.ends_with(") here"), s)
		seen[s] = true


## GUIDE-315: the friend the sect would take is the one to grow closer to
func _closer(gs: Node) -> String:
	return Guidance.grow_closer_hint(gs.player, gs.data, gs.npcs, "qingshi_village", gs.npc_favor, gs.world_flags, 400)


func test_candidate_chosen_with_suffix() -> void:
	var gs := _start()
	gs.npc_favor["xiao_ling"] = 42
	var other := "elder_mo"
	gs.npc_favor[other] = 44
	gs.npcs[other].sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 0}  # already in a sect: cannot join
	assert_eq(FriendInvite.invite_candidate(gs.player, gs.data, gs.world_flags, gs.npcs, gs.npc_favor), "xiao_ling")
	var line := _closer(gs)
	assert_true(line.begins_with("Grow closer: share tea at Xiao Ling's (favor 42/60)"), line)
	assert_true(line.ends_with(" so they would join your sect.") and line.length() <= 96, line)
	assert_eq(Guidance.friend_invite_hint(gs.player, gs.data, gs.npcs, gs.npc_favor, gs.world_flags, "qingshi_village", 400), "", "no second line about the same friend")


func test_no_candidate_when_rank_low_or_favor_enough() -> void:
	var gs := _start()
	gs.npc_favor["xiao_ling"] = 42
	gs.player.sect["rank"] = 0
	assert_eq(FriendInvite.invite_candidate(gs.player, gs.data, gs.world_flags, gs.npcs, gs.npc_favor), "")
	assert_false(_closer(gs).contains("join your sect"))
	gs.player.sect["rank"] = 1
	gs.npc_favor["xiao_ling"] = 60
	assert_eq(FriendInvite.invite_candidate(gs.player, gs.data, gs.world_flags, gs.npcs, gs.npc_favor), "")
