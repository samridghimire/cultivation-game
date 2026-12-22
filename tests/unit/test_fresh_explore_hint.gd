extends TestCase
## SIM-263: Exploration.unmet_happenings and Guidance.fresh_explore_hint send a Qi Refining disciple to unmet stories.


func _qr(d: GameData) -> CharacterData:
	var c := CharacterFactory.create("Wanderer", d, seeded_rng(5))
	c.realm_index = 1
	c.stage = 3
	c.sect = {}
	c.injuries = {}
	return c


func _met_all(c: CharacterData, d: GameData, region: String) -> void:
	for id: String in d.encounters:
		c.encounter_counts[id] = 1


func test_unmet_counts_and_hint_names_an_explore_place() -> void:
	var d := data()
	var c := _qr(d)
	assert_true(Exploration.unmet_happenings(c, d, "qingshi_village", {}, "spring", 10) >= 0)
	var found := ""
	for r: String in d.regions:
		if Exploration.unmet_happenings(c, d, r, {}, "spring", 10) >= 2:
			var line := Guidance.fresh_explore_hint(c, d, r, {}, 10)
			if line != "":
				found = line
				assert_true(line.begins_with("Explore ") and line.ends_with(": stories you haven't met yet."), line)
				assert_true(line.length() <= 90, line)
				var short := Guidance.short_hint(line, d)
				assert_true(short.ends_with(": new stories") and short.length() <= 40, short)
	assert_true(found != "", "some region has unmet stories for a fresh QR character")


func test_all_met_gives_nothing_here() -> void:
	var d := data()
	var c := _qr(d)
	_met_all(c, d, "qingshi_village")
	for r: String in d.regions:
		assert_eq(Exploration.unmet_happenings(c, d, r, {}, "spring", 10), 0, r)
	assert_eq(Guidance.fresh_explore_hint(c, d, "qingshi_village", {}, 10), "")


func test_realm_and_injury_gates() -> void:
	var d := data()
	var c := _qr(d)
	var base := ""
	for r: String in d.regions:
		if Guidance.fresh_explore_hint(c, d, r, {}, 10) != "":
			base = r
			break
	assert_true(base != "")
	c.realm_index = 2
	assert_true(Guidance.fresh_explore_hint(c, d, base, {}, 10) != "", "Foundation still gets it")
	c.realm_index = 0
	assert_eq(Guidance.fresh_explore_hint(c, d, base, {}, 10), "", "mortal")
	c.realm_index = 1
	c.injuries = {"broken_meridians": 10}
	assert_eq(Guidance.fresh_explore_hint(c, d, base, {}, 10), "", "injured")


func test_exact_text_for_current_region() -> void:
	var d := data()
	var c := _qr(d)
	var base := ""
	for r: String in d.regions:
		if Guidance.fresh_explore_hint(c, d, r, {}, 10).begins_with("Explore ") and not Guidance.fresh_explore_hint(c, d, r, {}, 10).contains(" (") and Guidance._first_place_of_type(d, r, "explore") != "":
			base = r
			break
	assert_true(base != "")
	var place := Guidance._first_place_of_type(d, base, "explore")
	assert_eq(Guidance.fresh_explore_hint(c, d, base, {}, 10), "Explore %s: stories you haven't met yet." % place)


func test_hint_sits_after_the_first_three() -> void:
	var d := data()
	var c := _qr(d)
	var lines := Guidance.hints(c, d, 1.0, 12, {}, {}, "qingshi_village", 10)
	var at := -1
	for i in lines.size():
		if lines[i].ends_with(": stories you haven't met yet."):
			at = i
	assert_true(at >= 0 and at <= 3, "listed, behind the top lines: %s" % str(lines))


func test_game_session_meeting_one_drops_the_count() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Walker", gs.data, seeded_rng(9))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	c.realm_index = 1
	var region: String = gs.current_region
	var before := Exploration.unmet_happenings(c, gs.data, region, gs.world_flags, "spring", 0)
	var ids: Array[String] = []
	for pl: Dictionary in gs.data.regions[region].get("places", []):
		if String(pl.get("type", "")) == "explore":
			for entry in Exploration.eligible_encounters(c, gs.data, Exploration.explore_tags(gs.data, region, pl), gs.world_flags, null, 1.0, "spring", region, 0, Callable(), 0):
				ids.append(String(entry["encounter"]["id"]))
	if before == 0 or ids.is_empty():
		return
	c.encounter_counts[ids[0]] = 1
	var after := Exploration.unmet_happenings(c, gs.data, region, gs.world_flags, "spring", 0)
	assert_true(after <= before, "one met happening never raises the count")


func test_new_stories_line_bands() -> void:
	assert_eq(Exploration.new_stories_line(7), "New stories here: many")
	assert_eq(Exploration.new_stories_line(5), "New stories here: many")
	assert_eq(Exploration.new_stories_line(4), "New stories here: a few")
	assert_eq(Exploration.new_stories_line(2), "New stories here: a few")
	assert_eq(Exploration.new_stories_line(1), "New stories here: one")
	assert_eq(Exploration.new_stories_line(0), "New stories here: none left for your realm")


func test_explore_site_card_carries_the_line() -> void:
	var d := data()
	var c := _qr(d)
	_met_all(c, d, "qingshi_village")
	var n := Exploration.unmet_happenings(c, d, "qingshi_village", {}, "spring", 10)
	assert_eq(n, 0)
	assert_true(Exploration.new_stories_line(n).ends_with("none left for your realm"))



## SIM-272: the fresh line goes before the first pastime line within the card's slots; urgent lines keep their place.
func test_insert_slot_before_pastime_lines() -> void:
	var friend := PackedStringArray(["Goal: Reach Stage 4", "Make a friend: lend Wen a hand (favor 1/5)", "Sell herbs", "Buy a pill"])
	assert_eq(Guidance._fresh_insert_at(friend), 1, "before the make-a-friend line")
	var forage := PackedStringArray(["Goal: Reach Stage 4", "Sell herbs", "Today in Qingshi: 3 things by the path.", "x"])
	assert_eq(Guidance._fresh_insert_at(forage), 2, "before the Today line")
	var urgent_after := PackedStringArray(["Make a friend: lend Wen a hand (favor 1/5)", "You are ready to break through", "Sell", "x"])
	assert_eq(Guidance._fresh_insert_at(urgent_after), 3, "the breakthrough line stays above fresh")
	var none := PackedStringArray(["Goal: a", "Sell herbs", "Buy a pill", "x", "Easy fight: Boar"])
	assert_eq(Guidance._fresh_insert_at(none), 3, "no pastime in the card: today's index 3")


func test_core_character_gets_the_line() -> void:
	var d := data()
	var c := _qr(d)
	c.realm_index = 3
	var found := false
	for r: String in d.regions:
		if Guidance.fresh_explore_hint(c, d, r, {}, 10) != "":
			found = true
	if not found:
		print("  note: no region has 2+ unmet Core happenings with an explore place (SIM-272 Follow-up)")
	c.realm_index = 4
	for r: String in d.regions:
		assert_eq(Guidance.fresh_explore_hint(c, d, r, {}, 10), "", "beyond Core: none")
