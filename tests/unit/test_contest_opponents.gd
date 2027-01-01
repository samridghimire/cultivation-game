extends TestCase
## SECT-063: the outer contest is fought against named fellow disciples (Sects.contest_opponent).

const OLD_FOES := {
	"azure_cloud_sect": ["drunk_bully_disciple", "village_boxer", "sect_senior_tester"],
	"blood_lotus_sect": ["drunk_bully_disciple", "caravan_raider", "blood_pit_gladiator"],
	"myriad_treasure_pavilion": ["drunk_bully_disciple", "pavilion_vault_guard"],
}


func _member(sect_id: String) -> Array:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	gs.pending_event = ""
	gs.player.alignment = 0
	gs.player.realm_index = maxi(gs.player.realm_index, 1)
	gs.join_sect(sect_id)
	gs.player.sect["reported"] = true
	return [gs, gs.player, gs.data]


func test_same_round_same_person_new_year_new_faces() -> void:
	var m := _member("azure_cloud_sect")
	var c: CharacterData = m[1]
	var d: GameData = m[2]
	var year := Calendar.DAYS_PER_YEAR
	var differs := false
	for i in 3:
		var a := Sects.contest_opponent(c, d, i, 10)
		assert_eq(String(a["name"]), String(Sects.contest_opponent(c, d, i, 11)["name"]))
		assert_true(bool(a["proper_name"]))
		if String(a["name"]) != String(Sects.contest_opponent(c, d, i, 10 + year)["name"]):
			differs = true
	assert_true(differs, "another year brings new faces")
	(m[0] as Node).end_session()


func test_names_are_clean_and_distinct_for_twenty_years() -> void:
	for sect_id: String in OLD_FOES:
		var m := _member(sect_id)
		var c: CharacterData = m[1]
		var d: GameData = m[2]
		var npc_names: Array[String] = []
		for npc: Dictionary in d.npcs.values():
			npc_names.append(String(npc.get("name", "")))
		for y in 20:
			var seen: Array[String] = []
			var i := 0
			while true:
				var foe := Sects.contest_opponent(c, d, i, y * Calendar.DAYS_PER_YEAR + 5)
				if foe.is_empty():
					break
				var n := String(foe["name"])
				assert_false(Names.is_reserved(d, n), n)
				assert_false(npc_names.has(n), n)
				assert_false(seen.has(n), "%s repeats in year %d" % [n, y])
				seen.append(n)
				i += 1
			assert_eq(i, OLD_FOES[sect_id].size())
		(m[0] as Node).end_session()


func test_stat_copies_keep_the_old_win_chances() -> void:
	for sect_id: String in OLD_FOES:
		var m := _member(sect_id)
		var c: CharacterData = m[1]
		var d: GameData = m[2]
		for i in (OLD_FOES[sect_id] as Array).size():
			var old := Sects.trial_opponent(d, String(OLD_FOES[sect_id][i]), float(Sects.contest_round(c, d, i)["power_mult"]))
			old.erase("style")  # C-601: the copies are plain stat blocks; the styled originals are not what they copy
			var now := Sects.contest_opponent(c, d, i, 0)
			# C-610: the styled copies may drift a few points from the old plain foes
			assert_true(absf(Combat.win_chance(c, d, now, 200) - Combat.win_chance(c, d, old, 200)) <= 0.05, "%s round %d" % [sect_id, i + 1])
		(m[0] as Node).end_session()


func test_new_foes_are_only_in_contest_blocks() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var d: GameData = gs.data
	var ids: Array[String] = []
	for sect_id: String in OLD_FOES:
		for f: String in (d.sects[sect_id] as SectDef).contest["foes"]:
			assert_false((OLD_FOES[sect_id] as Array).has(f), f)
			ids.append(f)
	for id in ids:
		for region in d.regions.values():
			assert_false(JSON.stringify(region).contains("\"%s\"" % id), id)
		assert_false(JSON.stringify(d.encounters).contains("\"%s\"" % id), id)
		assert_false(JSON.stringify(d.bounties).contains("\"%s\"" % id), id)


func test_labels_and_card_row() -> void:
	var m := _member("azure_cloud_sect")
	var c: CharacterData = m[1]
	var d: GameData = m[2]
	var foe := Sects.contest_opponent(c, d, 0, 40)
	assert_eq(Sects.contest_foe_label(foe), "%s, Azure Cloud Outer Disciple" % foe["name"])
	assert_eq(Sects.contest_foe_short(foe), String(foe["name"]))
	var lines := SectContestCard.ladder_lines(c, d, 0, null, 40)
	assert_true(lines[0].begins_with("Round 1: %s" % Sects.contest_foe_label(foe)), lines[0])
	(m[0] as Node).end_session()


func test_bout_message_names_the_person() -> void:
	var m := _member("azure_cloud_sect")
	var gs: Node = m[0]
	var d: GameData = m[2]
	var clock := (Engine.get_main_loop() as SceneTree).root.get_node("GameClock")
	clock.total_days = (int(d.sects["azure_cloud_sect"].contest["month"]) - 1) * Calendar.DAYS_PER_MONTH
	var first_foe := Sects.contest_opponent(gs.player, d, 0, clock.total_days)
	var first := String(first_foe["name"])
	var seen: Array[String] = []
	var grab := func(text: String, _cat: String) -> void: seen.append(text)
	EventBus.message_posted.connect(grab)
	gs.enter_sect_contest()
	EventBus.message_posted.disconnect(grab)
	var hit := seen.filter(func(t: String) -> bool: return t.contains(first))
	assert_false(hit.is_empty(), "round 1 names %s: %s" % [first, seen])
	gs.end_session()


## REVIEW: a beast entrant (the Blood Lotus inner contest's Grey-Fang Alpha) keeps its own name, no person's name.
func test_beast_entrant_keeps_its_name() -> void:
	var m := _member("blood_lotus_sect")
	var c: CharacterData = m[1]
	var d: GameData = m[2]
	c.sect["rank"] = 2
	assert_true(Sects.is_inner_contest(c, d))
	var found := false
	for i in 3:
		var foe := Sects.contest_opponent(c, d, i, 40)
		if (foe.get("tags", []) as Array).has("beast"):
			found = true
			assert_eq(String(foe["name"]), String(d.enemies[String(Sects.contest_round(c, d, i)["foe"])]["name"]))
			assert_false(bool(foe.get("proper_name", false)))
			assert_eq(Sects.contest_foe_label(foe), String(foe["name"]))
	assert_true(found, "the blood lotus inner contest has a beast round")
	(m[0] as Node).end_session()


func test_arena_plate_matches_card_row() -> void:
	var m := _member("azure_cloud_sect")
	var c: CharacterData = m[1]
	var d: GameData = m[2]
	var card := SectContestCard.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(card)
	var today := (int(d.sects["azure_cloud_sect"].contest["month"]) - 1) * Calendar.DAYS_PER_MONTH
	assert_true(card.open(c, d, today), "contest open: %s" % Sects.check_contest(c, d, today))
	var foe := Sects.contest_opponent(c, d, 0, today)
	assert_eq(card.arena().foe_name, Sects.contest_foe_label(foe))
	assert_true(SectContestCard.ladder_lines(c, d, 0, null, today)[0].contains(card.arena().foe_name))
	card.open_result("Azure", {"round": 1, "rounds": 3, "won": true, "foe": "Gao", "foe_label": "Gao, Azure Sword Style", "prize": {}, "next_foe": ""})
	assert_eq(card.arena().foe_name, "Gao, Azure Sword Style")
	assert_true(card.all_text().contains("You defeat Gao, Azure Sword Style."))
	assert_true(SectContestCard.result_text({"won": false, "round": 1, "foe": "Gao", "foe_label": "Gao, Azure Sword Style"}).begins_with("Gao, Azure Sword Style beats"))
	card.open_champion("Azure", {}, false)
	assert_eq(card.arena().foe_name, "")
	card.free()
	(m[0] as Node).end_session()
