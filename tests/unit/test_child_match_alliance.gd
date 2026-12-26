extends TestCase
## SIM-347: a match that binds a clan, courted candidates, the refusing child.

var _n := 0


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _setup(d: GameData) -> Array:
	var p := new_character()
	var npcs := {}
	var kid := Npcs.spawn(npcs, d, seeded_rng(3), {"age_years": 18, "region": "qingshi_village", "gender": "male"})
	p.children.append(kid.id)
	kid.parents = [p.id]
	return [p, kid, npcs]


func _cand(npcs: Dictionary, d: GameData, clans: Dictionary = {}, clan_id: String = "") -> CharacterData:
	_n += 1
	var c := Npcs.spawn(npcs, d, seeded_rng(40 + _n), {"age_years": 20, "region": "qingshi_village", "gender": "female"})
	if clan_id != "":
		(clans[clan_id] as ClanData).members[c.id] = "member"
	return c


func test_descendant_match_binds_clan() -> void:
	var d := data()
	var s := _setup(d)
	var npcs: Dictionary = s[2]
	var clans := {}
	NpcClans.ensure(clans, npcs, d, seeded_rng())
	var girl := _cand(npcs, d, clans, "zhao_clan")
	Family.marry(s[1], girl, "wife")
	var me: CharacterData = s[0]
	assert_eq(NpcClans.sync_alliances(clans, npcs, d, me, null).size(), 0, "old callers: no alliance")
	var before := NpcClans.relation(clans, d, "zhao_clan", NpcClans.PLAYER)
	var events := NpcClans.sync_alliances(clans, npcs, d, me, null, Children.descendants(me, npcs))
	assert_eq(events.size(), 1)
	assert_true(String(events[0]["text"]).contains("binds the Zhao Clan to your family"), events[0]["text"])
	assert_true((clans["zhao_clan"] as ClanData).allies.has(NpcClans.PLAYER))
	assert_eq(NpcClans.relation(clans, d, "zhao_clan", NpcClans.PLAYER), before + int(d.clan_relations["marriage"]))
	assert_eq(NpcClans.sync_alliances(clans, npcs, d, me, null, Children.descendants(me, npcs)).size(), 0, "once")


func test_courted_candidate_skipped_and_refused() -> void:
	var d := data()
	var s := _setup(d)
	var girl := _cand(s[2], d)
	var favor := {girl.id: 25}
	assert_false(Family.child_match_candidates(s[0], s[1], s[2], d, favor).has(girl.id))
	assert_eq(Family.check_child_match(s[0], s[1], girl, 0, 100, s[2], d, favor), "You are courting %s yourself." % girl.name)
	favor[girl.id] = 19
	assert_true(Family.child_match_candidates(s[0], s[1], s[2], d, favor).has(girl.id))
	assert_eq(Family.check_child_match(s[0], s[1], girl, 0, 100, s[2], d, favor), "")


func test_match_candidate_note() -> void:
	var d := data()
	var s := _setup(d)
	var clans := {}
	NpcClans.ensure(clans, s[2], d, seeded_rng())
	var free := _cand(s[2], d)
	var member := _cand(s[2], d, clans, "zhao_clan")
	assert_eq(Family.match_candidate_note(free.id, clans, d), "")
	assert_eq(Family.match_candidate_note(member.id, clans, d), "Zhao Clan, Neutral")


func test_clan_candidate_sorts_first_unless_hostile() -> void:
	var d := data()
	var s := _setup(d)
	var clans := {}
	NpcClans.ensure(clans, s[2], d, seeded_rng())
	var free := _cand(s[2], d)
	var member := _cand(s[2], d, clans, "zhao_clan")
	for c: CharacterData in [free, member]:
		c.realm_index = 1
		c.spiritual_roots = {}
	var list := Family.child_match_candidates(s[0], s[1], s[2], d, {}, clans)
	assert_true(list.find(member.id) < list.find(free.id), "clan candidate first")
	NpcClans.change_relation(clans, d, "zhao_clan", NpcClans.PLAYER, -50)
	list = Family.child_match_candidates(s[0], s[1], s[2], d, {}, clans)
	assert_true(list.find(member.id) > list.find(free.id) or not list.has(member.id) or list.find(free.id) < list.find(member.id), "hostile not preferred")


func test_hint_skips_refusing_child() -> void:
	var d := data()
	d.family["child_match"]["min_child_favor"] = 10
	var p := new_character()
	p.add_item("spirit_stone", 100)
	var npcs := {}
	var kid := Npcs.spawn(npcs, d, seeded_rng(3), {"age_years": 18, "region": "qingshi_village", "gender": "male"})
	kid.parents = [p.id]
	kid.spiritual_roots = {}
	kid.training = {"assignment": "busy"}
	p.children.append(kid.id)
	Npcs.spawn(npcs, d, seeded_rng(4), {"age_years": 20, "region": "qingshi_village", "gender": "female"})
	assert_eq(Guidance.child_training_hint(p, d, npcs, {}, 100, {kid.id: 9}), "")
	assert_true(Guidance.child_training_hint(p, d, npcs, {}, 100, {kid.id: 10}).contains("unmarried"))


func test_game_state_clan_match_posts_alliance_same_day() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male")
	gs.start_session(c)
	var kid := Npcs.spawn(gs.npcs, gs.data, seeded_rng(5), {"age_years": 18, "region": gs.current_region, "gender": "male"})
	c.children.append(kid.id)
	kid.parents = [c.id]
	var girl := Npcs.spawn(gs.npcs, gs.data, seeded_rng(6), {"age_years": 20, "region": gs.current_region, "gender": "female"})
	var clan_id: String = (gs.npc_clans.keys() as Array)[0]
	(gs.npc_clans[clan_id] as ClanData).members[girl.id] = "member"
	c.add_item("spirit_stone", 100)
	assert_true(gs.child_match_note(girl.id).begins_with((gs.npc_clans[clan_id] as ClanData).name))
	gs.arrange_child_match(kid.id, girl.id)
	assert_true(kid.spouses.has(girl.id))
	assert_true((gs.npc_clans[clan_id] as ClanData).allies.has(NpcClans.PLAYER))
	var wed := false
	var bound := false
	for m: Dictionary in _root().get_node("EventBus").history:
		var t := String(m["text"])
		wed = wed or t.contains("are wed")
		bound = bound or t.contains("binds the")
	assert_true(wed and bound, "wedding and alliance lines")
