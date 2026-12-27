extends TestCase
## FAM-009b: NPC clan relations (toward the player and each other), deeds
## against members, feuds, favor scaling and marriage alliances.


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _clans(npcs: Dictionary) -> Dictionary:
	var clans := {}
	NpcClans.ensure(clans, npcs, data(), seeded_rng())
	return clans


## A living non-head member of `clan`.
func _child_of(clan: ClanData) -> String:
	for member_id: String in clan.members:
		if member_id != clan.head and String(clan.members[member_id]) != "":
			return member_id
	return ""


func test_relations_data_is_valid() -> void:
	assert_eq(NpcClans._validate_relations(data()).size(), 0, str(NpcClans._validate_relations(data())))


func test_start_relations_and_standings() -> void:
	var clans := _clans({})
	assert_eq(NpcClans.relation(clans, data(), "zhao_clan", "mo_clan"), -30)
	assert_eq(NpcClans.relation(clans, data(), "mo_clan", "zhao_clan"), -30, "both ways")
	assert_eq(NpcClans.relation(clans, data(), "zhao_clan", NpcClans.PLAYER), 0)
	assert_eq(NpcClans.standing_name(data(), 0), "Neutral")
	assert_eq(NpcClans.standing_name(data(), -45), "Hostile")
	assert_eq(NpcClans.standing_name(data(), -100), "Blood feud")
	assert_eq(NpcClans.standing_name(data(), 60), "Honored")
	assert_eq(NpcClans.change_relation(clans, data(), "zhao_clan", NpcClans.PLAYER, 500), 100, "clamped to max")
	assert_eq(NpcClans.change_relation(clans, data(), "zhao_clan", NpcClans.PLAYER, -500), -100, "clamped to min")
	assert_true(NpcClans.rivalry_lines(clans, data()).has("The Mo Clan and the Yun Clan are Hostile."), str(NpcClans.rivalry_lines(clans, data())))


func test_deeds_shift_relations_and_killing_starts_a_feud() -> void:
	var npcs := {}
	var clans := _clans(npcs)
	var me := new_character()
	var zhao: ClanData = clans["zhao_clan"]
	var victim_id := _child_of(zhao)
	assert_eq(NpcClans.on_deed(clans, npcs, data(), me, "stranger", "kill"), {}, "non-members do not count")
	var gift := NpcClans.on_deed(clans, npcs, data(), me, victim_id, "gift")
	assert_eq(int(gift["change"]), 2)
	assert_false(gift["standing_changed"])
	(npcs[victim_id] as CharacterData).alive = false
	var kill := NpcClans.on_deed(clans, npcs, data(), me, victim_id, "kill")
	assert_eq(int(kill["value"]), -58)
	assert_eq(NpcClans.standing_name(data(), int(kill["value"])), "Hostile")
	assert_eq(int(kill["feud"]), 0)
	var rob := NpcClans.on_deed(clans, npcs, data(), me, zhao.head, "rob")
	assert_eq(NpcClans.standing_name(data(), int(rob["value"])), "Blood feud")
	assert_eq(int(rob["feud"]), zhao.members.size() - 1, "every living member swears the feud")
	assert_eq(Karma.grudge(me, victim_id), 0, "the dead hold no grudge")
	for member_id: String in zhao.members:
		if member_id != victim_id:
			assert_true(Karma.grudge(me, member_id) >= 30, "%s holds a grudge" % member_id)


func test_favor_scales_with_standing() -> void:
	var npcs := {}
	var clans := _clans(npcs)
	var member_id := (clans["zhao_clan"] as ClanData).head
	assert_eq(NpcClans.scaled_favor(clans, data(), member_id, 10, 50), 10, "Neutral")
	assert_eq(NpcClans.scaled_favor(clans, data(), "stranger", 10, 50), 10)
	NpcClans.change_relation(clans, data(), "zhao_clan", NpcClans.PLAYER, -45)
	assert_eq(NpcClans.scaled_favor(clans, data(), member_id, 10, 50), 5, "Hostile halves favor")
	NpcClans.change_relation(clans, data(), "zhao_clan", NpcClans.PLAYER, 105)
	assert_eq(NpcClans.scaled_favor(clans, data(), member_id, 10, 50), 15, "Honored")
	assert_eq(NpcClans.scaled_favor(clans, data(), member_id, 10, 12), 12, "never past the cap")
	assert_eq(NpcClans.scaled_favor(clans, data(), member_id, 10, 4), 10, "the base gain is kept")


func test_marriage_alliances() -> void:
	var npcs := {}
	var clans := _clans(npcs)
	var me := new_character()
	me.gender = "male"
	var zhao: ClanData = clans["zhao_clan"]
	var mo: ClanData = clans["mo_clan"]
	assert_eq(NpcClans.sync_alliances(clans, npcs, data(), me, null).size(), 0, "no marriages yet")
	var bride: CharacterData = npcs[_child_of(zhao)]
	Family.marry(me, bride, "wife")
	var events := NpcClans.sync_alliances(clans, npcs, data(), me, null)
	assert_eq(events.size(), 1)
	assert_true(String(events[0]["text"]).contains("binds the Zhao Clan to your family"), events[0]["text"])
	assert_true(zhao.allies.has(NpcClans.PLAYER))
	assert_eq(NpcClans.relation(clans, data(), "zhao_clan", NpcClans.PLAYER), 30)
	assert_eq(NpcClans.standing_text(clans, data(), "zhao_clan"), "Friendly toward you, allied by marriage")
	assert_eq(NpcClans.sync_alliances(clans, npcs, data(), me, null).size(), 0, "an alliance forms once")

	var mo_child: CharacterData = npcs[_child_of(mo)]
	var zhao_head: CharacterData = npcs[zhao.head]
	zhao_head.spouses.append(mo_child.id)
	mo_child.spouses.append(zhao_head.id)
	events = NpcClans.sync_alliances(clans, npcs, data(), me, null)
	assert_eq(events.size(), 1, "one alliance, reported once")
	assert_true(zhao.allies.has("mo_clan") and mo.allies.has("zhao_clan"))
	assert_eq(NpcClans.relation(clans, data(), "zhao_clan", "mo_clan"), 0)
	assert_eq(NpcClans.relation(clans, data(), "mo_clan", "zhao_clan"), 0)
	assert_true(NpcClans.rivalry_lines(clans, data()).has("The Mo Clan and the Zhao Clan are Neutral, allied by marriage."), str(NpcClans.rivalry_lines(clans, data())))


func test_player_clan_marriages_bind_clans() -> void:
	var npcs := {}
	var clans := _clans(npcs)
	var player_clan := ClanData.new()
	var yun: ClanData = clans["yun_clan"]
	var yun_member: CharacterData = npcs[_child_of(yun)]
	var my_son := Npcs.spawn(npcs, data(), seeded_rng(9), {"age_years": 25})
	player_clan.members[my_son.id] = "core"
	my_son.spouses.append(yun_member.id)
	yun_member.spouses.append(my_son.id)
	var events := NpcClans.sync_alliances(clans, npcs, data(), new_character(), player_clan)
	assert_eq(events.size(), 1)
	assert_true(yun.allies.has(NpcClans.PLAYER))


func test_relations_save_round_trip() -> void:
	var clans := _clans({})
	NpcClans.change_relation(clans, data(), "zhao_clan", NpcClans.PLAYER, -20)
	(clans["zhao_clan"] as ClanData).allies.append("yun_clan")
	var copy := NpcClans.from_dict(JSON.parse_string(JSON.stringify(NpcClans.to_dict(clans))))
	assert_eq(NpcClans.relation(copy, data(), "zhao_clan", NpcClans.PLAYER), -20)
	assert_eq(NpcClans.relation(copy, data(), "zhao_clan", "mo_clan"), -30, "unsaved keys keep their start value")
	assert_eq((copy["zhao_clan"] as ClanData).allies, ["yun_clan"] as Array[String])
	var old := ClanData.from_dict({"name": "Old Clan", "head": "x"})
	assert_eq(old.relations, {})
	assert_eq(old.allies.size(), 0)


func test_game_state_clan_deeds_and_alliances() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male")
	gs.start_session(c)
	var zhao: ClanData = gs.npc_clans["zhao_clan"]
	var member_id := _child_of(zhao)
	c.add_item("qi_gathering_pill", 1)
	gs.give_gift(member_id, "qi_gathering_pill")
	assert_eq(NpcClans.relation(gs.npc_clans, gs.data, "zhao_clan", NpcClans.PLAYER), 2, "gifts warm the clan")

	NpcClans.change_relation(gs.npc_clans, gs.data, "zhao_clan", NpcClans.PLAYER, -47)  # Hostile
	var favor := int(gs.npc_favor.get(member_id, 0))
	gs.chat(member_id)
	assert_eq(int(gs.npc_favor[member_id]) - favor, roundi(Family.chat_gain(c, gs.data) * 0.5), "a hostile clan's members warm slowly")

	c.realm_index = 3  # far stronger, so the fight is certain
	var victim_id := _child_of(zhao)
	gs.hostile_act(victim_id, "kill")
	assert_false((gs.npcs[victim_id] as CharacterData).alive)
	assert_eq(NpcClans.standing_name(gs.data, NpcClans.relation(gs.npc_clans, gs.data, "zhao_clan", NpcClans.PLAYER)), "Blood feud")
	assert_true(Karma.grudge(c, zhao.head) >= 30, "the patriarch joins the feud")
	assert_true(EventBus.history.any(func(e: Dictionary) -> bool: return String(e["text"]).contains("swears a blood feud")))

	var yun: ClanData = gs.npc_clans["yun_clan"]
	var bride: CharacterData = gs.npcs[_child_of(yun)]
	Family.marry(c, bride, "wife")
	_root().get_node("GameClock").advance(1)
	assert_true(yun.allies.has(NpcClans.PLAYER), "the alliance forms as time passes")
	assert_true(EventBus.history.any(func(e: Dictionary) -> bool: return String(e["text"]).contains("binds the Yun Clan to your family")))
	var saved: Dictionary = JSON.parse_string(JSON.stringify(gs.to_save_dict()))
	gs.load_save_dict(saved)
	assert_true((gs.npc_clans["yun_clan"] as ClanData).allies.has(NpcClans.PLAYER), "alliances survive a save")
	gs.end_session()


## SIM-351: an allied clan sends a New Year gift once a year; others never.
func test_allied_clan_gift() -> void:
	var npcs := {}
	var clans := _clans(npcs)
	var flags := {}
	var rng := seeded_rng()
	var day := Calendar.DAYS_PER_YEAR * 3 + 5
	assert_eq(NpcClans.allied_gifts(clans, data(), flags, day, rng).size(), 0, "no ally, no gift")
	assert_false(flags.has("clan_gift_day_zhao_clan"), "non-allied clans are not stamped")
	var zhao: ClanData = clans["zhao_clan"]
	zhao.allies.append(NpcClans.PLAYER)
	assert_eq(NpcClans.allied_gifts(clans, data(), flags, day, rng).size(), 0, "first sight only stamps")
	assert_eq(int(flags["clan_gift_day_zhao_clan"]), day)
	assert_eq(NpcClans.allied_gifts(clans, data(), flags, day + 30, rng).size(), 0, "same year")
	var gifts := NpcClans.allied_gifts(clans, data(), flags, Calendar.DAYS_PER_YEAR * 4, rng)
	assert_eq(gifts.size(), 1)
	assert_true(String(gifts[0]["text"]).begins_with("The Zhao Clan sends a New Year gift: "), gifts[0]["text"])
	assert_true(int(gifts[0]["stones"]) >= 15 and int(gifts[0]["stones"]) <= 40)
	assert_eq(NpcClans.allied_gifts(clans, data(), flags, Calendar.DAYS_PER_YEAR * 4 + 10, rng).size(), 0, "once a year")
	assert_eq(NpcClans.allied_gifts(clans, data(), flags, Calendar.DAYS_PER_YEAR * 5, rng).size(), 1, "next year again")
	zhao.head = ""
	assert_eq(NpcClans.allied_gifts(clans, data(), flags, Calendar.DAYS_PER_YEAR * 6, rng).size(), 0, "extinct clans send nothing")


func test_alliance_gift_validation() -> void:
	var d := data()
	var saved: Dictionary = d.clan_relations.duplicate(true)
	d.clan_relations["alliance_gift"] = {"stones": [0, 5], "item_chance": 2.0, "items": ["nope"]}
	assert_eq(NpcClans._validate_relations(d).size(), 3, str(NpcClans._validate_relations(d)))
	d.clan_relations.erase("alliance_gift")
	assert_eq(NpcClans._validate_relations(d).size(), 0)
	d.clan_relations = saved


## SIM-356: an allied clan with gift_items gifts from its own trade and names it; one without uses the shared pool.
func test_allied_gift_own_trade() -> void:
	var d := data()
	var saved: Dictionary = d.clan_relations.duplicate(true)
	d.clan_relations["alliance_gift"]["item_chance"] = 1.0
	var npcs := {}
	var clans := _clans(npcs)
	var hu: ClanData = clans["hu_clan"]
	hu.allies.append(NpcClans.PLAYER)
	var own: Array = d.npc_clans["hu_clan"]["gift_items"]
	var flags := {"clan_gift_day_hu_clan": 0}
	var rng := seeded_rng()
	for year in range(1, 15):
		var gifts := NpcClans.allied_gifts(clans, d, flags, Calendar.DAYS_PER_YEAR * year, rng)
		assert_eq(gifts.size(), 1)
		assert_true(own.has(gifts[0]["item"]), "Hu gifts come from its own list: %s" % gifts[0]["item"])
		assert_true(String(gifts[0]["text"]).ends_with(" from their hunts."), gifts[0]["text"])
	var shared: Array = d.clan_relations["alliance_gift"]["items"]
	var saved_clan: Dictionary = d.npc_clans["hu_clan"].duplicate(true)
	d.npc_clans["hu_clan"].erase("gift_items")
	d.npc_clans["hu_clan"].erase("gift_phrase")
	flags["clan_gift_day_hu_clan"] = 0
	var plain := NpcClans.allied_gifts(clans, d, flags, Calendar.DAYS_PER_YEAR * 20, rng)
	assert_true(shared.has(plain[0]["item"]), "no gift_items: the shared pool")
	assert_true(String(plain[0]["text"]).ends_with("."))
	assert_false(String(plain[0]["text"]).contains("from their hunts"))
	d.npc_clans["hu_clan"] = saved_clan
	d.clan_relations = saved


func test_clan_gift_items_validation() -> void:
	var d := data()
	var saved: Dictionary = d.npc_clans["hu_clan"].duplicate(true)
	d.npc_clans["hu_clan"]["gift_items"] = ["nope"]
	d.npc_clans["hu_clan"]["gift_phrase"] = ""
	assert_eq(NpcClans.validate(d).size(), 2, str(NpcClans.validate(d)))
	d.npc_clans["hu_clan"]["gift_items"] = ["boar_hide"]
	d.npc_clans["hu_clan"]["gift_phrase"] = "x".repeat(41)
	assert_eq(NpcClans.validate(d).size(), 1)
	d.npc_clans["hu_clan"] = saved
	assert_eq(NpcClans.validate(d).size(), 0)


## SIM-361: an allied clan's adult in the fight's region strikes once per cooldown; never against their own clan.
func test_alliance_striker() -> void:
	var npcs := {}
	var clans := _clans(npcs)
	var flags := {}
	var day := 1000
	assert_eq(NpcClans.alliance_striker(clans, npcs, data(), "qingshi_village", flags, day), "", "no ally, no striker")
	var zhao: ClanData = clans["zhao_clan"]
	zhao.allies.append(NpcClans.PLAYER)
	var plain := NpcClans.alliance_striker(clans, npcs, data(), "qingshi_village", flags, day)
	assert_true(plain != "" and zhao.members.has(plain), "an adult of the allied clan in the region")
	assert_eq(NpcClans.alliance_striker(clans, npcs, data(), "azure_peak", flags, day), "", "none outside the region")
	assert_eq(NpcClans.alliance_striker(clans, npcs, data(), "qingshi_village", flags, day, zhao.head), "", "none against their own clan")
	# An in-law (wed to someone outside every NPC clan) comes first.
	var inlaw_id := _child_of(zhao)
	var spouse := new_character()
	spouse.id = "stray_spouse"
	npcs[spouse.id] = spouse
	(npcs[inlaw_id] as CharacterData).spouses.append(spouse.id)
	assert_eq(NpcClans.alliance_striker(clans, npcs, data(), "qingshi_village", flags, day), inlaw_id, "the in-law first")
	var other := NpcClans.alliance_striker(clans, npcs, data(), "qingshi_village", flags, day, "", [inlaw_id])
	assert_true(other != "" and other != inlaw_id, "one already at your side is not picked twice")
	var strike := NpcClans.alliance_strike(clans, npcs, data(), flags, day, inlaw_id)
	assert_true(int(strike["damage"]) >= 1)
	assert_true(String(strike["text"]).ends_with("of the Zhao clan strikes for you."), strike["text"])
	assert_eq(int(flags["clan_aid_day_zhao_clan"]), day)
	assert_eq(NpcClans.alliance_striker(clans, npcs, data(), "qingshi_village", flags, day + 10), "", "on cooldown")
	assert_true(NpcClans.alliance_striker(clans, npcs, data(), "qingshi_village", flags, day + 180) != "", "ready again")
	var off := data()
	var saved: Dictionary = off.clan_relations["alliance_aid"]
	off.clan_relations.erase("alliance_aid")
	assert_eq(NpcClans.alliance_striker(clans, npcs, off, "qingshi_village", {}, day), "", "no block, feature off")
	off.clan_relations["alliance_aid"] = {"cooldown_days": 0, "blows": 0}
	assert_true(NpcClans._validate_relations(off).size() > 0, "validated")
	off.clan_relations["alliance_aid"] = saved


func test_game_state_allied_clan_joins_fight() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male")
	gs.start_session(c)
	var zhao: ClanData = gs.npc_clans["zhao_clan"]
	zhao.allies.append(NpcClans.PLAYER)
	gs.current_region = "qingshi_village"
	c.realm_index = 3
	var foe: Dictionary = gs.data.enemies[gs.data.enemies.keys()[0]]
	gs.fight_enemy(foe)
	assert_true(gs.world_flags.has("clan_aid_day_zhao_clan"), "the ally joined")
	assert_true(EventBus.history.any(func(e: Dictionary) -> bool: return String(e["text"]).contains("clan strikes for you")))
