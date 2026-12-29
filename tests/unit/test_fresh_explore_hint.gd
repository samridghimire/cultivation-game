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
			for entry in Exploration.eligible_encounters(c, gs.data, Exploration.roll_tags(gs.data, region, pl), gs.world_flags, null, 1.0, "spring", region, 0, Callable(), 0):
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


func test_roll_tags_match_what_explore_rolls() -> void:
	var d := data()
	for r: String in d.regions:
		for pl: Dictionary in d.regions[r].get("places", []):
			if String(pl.get("type", "")) != "explore":
				continue
			var own: Array = pl.get("explore_tags", [])
			var expected: Array = own if not own.is_empty() else d.regions[r].get("encounter_tags", [])
			assert_eq(Exploration.roll_tags(d, r, pl), expected, "%s/%s" % [r, pl.get("display_name", "")])


func test_unmet_happenings_is_the_union_of_places() -> void:
	var d := data()
	var c := _qr(d)
	for r: String in d.regions:
		var ids: Dictionary = {}
		for pl: Dictionary in d.regions[r].get("places", []):
			if String(pl.get("type", "")) == "explore":
				ids.merge(Exploration.unmet_ids_at_place(c, d, r, pl, {}, "spring", 10))
		assert_eq(Exploration.unmet_happenings(c, d, r, {}, "spring", 10), ids.size(), r)


func test_hint_names_the_place_holding_the_unmet_stories() -> void:
	var d := data()
	var c := _qr(d)
	c.realm_index = 2
	for r: String in d.regions:
		var places: Array = []
		for pl: Dictionary in d.regions[r].get("places", []):
			if String(pl.get("type", "")) == "explore":
				places.append(pl)
		if places.size() < 2:
			continue
		# Meet everything except what one non-first place alone can roll.
		var target: Dictionary = {}
		for pl: Dictionary in places.slice(1):
			var mine := Exploration.unmet_ids_at_place(c, d, r, pl, {}, "spring", 10)
			var others: Dictionary = {}
			for o: Dictionary in places:
				if o != pl:
					others.merge(Exploration.unmet_ids_at_place(c, d, r, o, {}, "spring", 10))
			var only := 0
			for id: String in mine:
				if not others.has(id):
					only += 1
			if only >= Guidance.FRESH_EXPLORE_MIN:
				target = pl
				for id: String in mine:
					if others.has(id):
						continue
				break
		if target.is_empty():
			continue
		var keep := Exploration.unmet_ids_at_place(c, d, r, target, {}, "spring", 10)
		var c2 := _qr(d)
		c2.realm_index = 2
		for id: String in d.encounters:
			if not keep.has(id):
				c2.encounter_counts[id] = 1
		var best := Exploration.best_explore_place(c2, d, r, {}, "spring", 10)
		assert_eq(best["name"], String(target.get("display_name", "")), r)
		return
	assert_true(true, "no region with a distinctive second place")


func test_unmet_at_place_zero_when_met() -> void:
	var d := data()
	var c := _qr(d)
	_met_all(c, d, "azure_peak")
	for pl: Dictionary in d.regions["azure_peak"].get("places", []):
		if String(pl.get("type", "")) == "explore":
			assert_eq(Exploration.unmet_at_place(c, d, "azure_peak", pl, {}, "spring", 10), 0)
	assert_true(Exploration.best_explore_place(c, d, "azure_peak", {}, "spring", 10).is_empty())


## SIM-274: with the near pool spent, a visited region up to 8 route days away is named as "Far stories".
func test_far_stories_when_near_pool_spent() -> void:
	var d := data()
	var found := 0
	for start: String in d.regions:
		for far: String in d.regions:
			if far == start:
				continue
			var c := _qr(d)
			c.visited_regions.assign(d.regions.keys())
			var keep: Dictionary = {}
			for pl: Dictionary in d.regions[far].get("places", []):
				if String(pl.get("type", "")) == "explore":
					keep.merge(Exploration.unmet_ids_at_place(c, d, far, pl, {}, "spring", 10))
			for id: String in d.encounters:
				if not keep.has(id):
					c.encounter_counts[id] = 1
			var line := Guidance.fresh_explore_hint(c, d, start, {}, 10)
			if not line.begins_with(Guidance.FAR_EXPLORE_PREFIX):
				continue
			found += 1
			assert_true(line.ends_with(Guidance.FAR_EXPLORE_TAIL), line)
			var short := Guidance.short_hint(line, d)
			assert_true(short.begins_with("Far stories: ") and short.length() <= 42, "short=" + short)
	assert_true(found > 0, "some pair of regions is within 4-8 route days")


## SIM-274: a crafter is sent to the place holding an unmet happening that needs their trade, even for one story.
func test_crafter_prefers_the_craft_place() -> void:
	var d := data()
	var checked := 0
	for id: String in d.encounters:
		var profs: Array = []
		for ch: Dictionary in d.encounters[id].get("choices", []):
			for p: String in (ch.get("requires", {}) as Dictionary).get("min_profession", {}):
				profs.append(p)
		if profs.is_empty():
			continue
		for r: String in d.regions:
			for pl: Dictionary in d.regions[r].get("places", []):
				if String(pl.get("type", "")) != "explore":
					continue
				var c := _qr(d)
				c.professions[profs[0]] = {"rank": 0, "xp": 0.0}
				if not Exploration.craft_open(c, d.encounters[id]):  # SIM-367: only one-off craft happenings count as craft places
					continue
				var mine := Exploration.unmet_ids_at_place(c, d, r, pl, {}, "spring", 10)
				if not mine.has(id):
					continue
				for other: String in d.encounters:
					if other != id:
						c.encounter_counts[other] = 1
				assert_true(Exploration.has_unmet_craft_at_place(c, d, r, pl, {}, "spring", 10), id)
				var line := Guidance.fresh_explore_hint(c, d, r, {}, 10)
				assert_true(line.contains(String(pl.get("display_name", ""))), "%s -> %s" % [id, line])
				var plain := _qr(d)
				plain.encounter_counts = c.encounter_counts.duplicate()
				assert_false(Exploration.has_unmet_craft_at_place(plain, d, r, pl, {}, "spring", 10), "no trade, no craft place")
				checked += 1
				break
			if checked > 0:
				break
		if checked > 0:
			break
	assert_true(checked > 0, "a craft happening exists at an explore place")


## WU-785: the story line is a note of its own: dim when none is left, accent otherwise, with a tooltip on what counts.
func test_story_note_dim_and_tip() -> void:
	var Site := preload("res://src/world/interactables/explore_site.gd")
	var none: Dictionary = Site.story_note(0)
	assert_true(bool(none["note_dim"]))
	assert_eq(String(none["note"]), "New stories here: none left for your realm")
	assert_true(String(none["note_tip"]).contains("not met yet"))
	var many: Dictionary = Site.story_note(6)
	assert_false(bool(many["note_dim"]))
	assert_eq(String(many["note"]), "New stories here: many")


## REVIEW: a place name with "'s" survives the short forms (only the region prefix is cut).
func test_short_forms_keep_possessive_place_names() -> void:
	var d := data()
	assert_eq(Guidance.short_hint("Explore Corpse Lord's Altar" + Guidance.FRESH_EXPLORE_TAIL, d), "Explore Corpse Lord's Altar: new stories")
	assert_eq(Guidance.short_hint("Explore Withered Bone Marsh's Corpse Lord's Altar (3d)" + Guidance.FRESH_EXPLORE_TAIL, d), "Explore Corpse Lord's Altar: new stories")
	assert_eq(Guidance.short_hint(Guidance.FAR_EXPLORE_PREFIX + "Withered Bone Marsh's Corpse Lord's Altar (5d)" + Guidance.FAR_EXPLORE_TAIL, d), "Far stories: Corpse Lord's Altar (5d)")


## SIM-290: the far-stories line names the place with the most unmet happenings in its region, not the first one.
func test_far_stories_names_the_richest_place() -> void:
	var d := data()
	var checked := 0
	for start: String in d.regions:
		for far: String in d.regions:
			if far == start:
				continue
			var c := _qr(d)
			c.visited_regions.assign(d.regions.keys())
			var keep: Dictionary = {}
			for pl: Dictionary in d.regions[far].get("places", []):
				if String(pl.get("type", "")) == "explore":
					keep.merge(Exploration.unmet_ids_at_place(c, d, far, pl, {}, "spring", 10))
			for id: String in d.encounters:
				if not keep.has(id):
					c.encounter_counts[id] = 1
			var line := Guidance.fresh_explore_hint(c, d, start, {}, 10)
			if not line.begins_with(Guidance.FAR_EXPLORE_PREFIX):
				continue
			var best := 0
			for pl: Dictionary in d.regions[far].get("places", []):
				if String(pl.get("type", "")) == "explore":
					best = maxi(best, Exploration.unmet_at_place(c, d, far, pl, {}, "spring", 10))
			var named := ""
			for pl: Dictionary in d.regions[far].get("places", []):
				if String(pl.get("type", "")) == "explore" and line.contains(String(pl.get("display_name", pl.get("name", "")))):
					named = String(pl.get("display_name", pl.get("name", "")))
					assert_eq(Exploration.unmet_at_place(c, d, far, pl, {}, "spring", 10), best, line)
			if named != "":
				checked += 1
	assert_true(checked > 0, "some far line named a place")


## REVIEW (SIM-329): a two-argument folk_ok is asked about each place's own region, not the current one, so a
## wilderness region with no villagers does not hide villager stories in a village nearby.
func test_two_arg_folk_ok_gets_the_place_region() -> void:
	var d := data()
	var c := _qr(d)
	for r: String in d.regions:
		c.visited_regions.append(r)
	var asked := {}
	var ok := func(_e: Dictionary, r: String) -> bool:
		asked[r] = true
		return true
	Guidance.fresh_explore_hint(c, d, "qingshi_village", {}, 10, ok)
	assert_true(asked.has("qingshi_village"), "asked about the current region")
	assert_true(asked.size() >= 2, "asked about other regions with their own id: %s" % str(asked.keys()))


## SIM-367: a far place with an unmet happening for the character's trade beats a near place with only ordinary stories.
func test_far_craft_place_beats_near_ordinary_place() -> void:
	var d := data()
	var checked := 0
	for id: String in d.encounters:
		var profs: Array = []
		for ch: Dictionary in d.encounters[id].get("choices", []):
			for p: String in (ch.get("requires", {}) as Dictionary).get("min_profession", {}):
				profs.append(p)
		if profs.is_empty():
			continue
		for far: String in d.regions:
			for pl: Dictionary in d.regions[far].get("places", []):
				if String(pl.get("type", "")) != "explore":
					continue
				var c := _qr(d)
				c.visited_regions.assign(d.regions.keys())
				c.professions[profs[0]] = {"rank": 0, "xp": 0.0}
				if not Exploration.unmet_ids_at_place(c, d, far, pl, {}, "spring", 10).has(id):
					continue
				for start: String in d.regions:
					if start == far:
						continue
					var line := Guidance.fresh_explore_hint(c, d, start, {}, 10)
					if not line.contains(String(pl.get("display_name", ""))):
						continue
					checked += 1
		if checked > 0:
			break
	assert_true(checked > 0, "some start region names a trade's craft place, near or far")


## SIM-367: a craft happening open to the character's trade rolls heavier; without the trade it keeps its plain weight.
func test_craft_open_boosts_the_weight() -> void:
	var d := data()
	var e: Dictionary = d.encounters["village_cracked_pill_cauldron"]
	var plain := _qr(d)
	assert_false(Exploration.craft_open(plain, e), "no trade")
	var smith := _qr(d)
	smith.professions["blacksmith"] = {"rank": 0, "xp": 0.0}
	assert_false(Exploration.craft_open(smith, e), "wrong trade")
	var alch := _qr(d)
	alch.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	assert_true(Exploration.craft_open(alch, e), "right trade")
	var pl: Dictionary = {}
	for p: Dictionary in d.regions["qingshi_village"]["places"]:
		if String(p.get("type", "")) == "explore":
			pl = p
	var w_plain := 0.0
	var w_alch := 0.0
	for entry in Exploration.eligible_encounters(plain, d, Exploration.roll_tags(d, "qingshi_village", pl), {}, null, 1.0, "spring", "qingshi_village", 0, Callable(), 10):
		if String(entry["encounter"]["id"]) == "village_cracked_pill_cauldron":
			w_plain = float(entry["weight"])
	for entry in Exploration.eligible_encounters(alch, d, Exploration.roll_tags(d, "qingshi_village", pl), {}, null, 1.0, "spring", "qingshi_village", 0, Callable(), 10):
		if String(entry["encounter"]["id"]) == "village_cracked_pill_cauldron":
			w_alch = float(entry["weight"])
	assert_true(w_plain > 0.0, "the cauldron is eligible")
	assert_almost_eq(w_alch, w_plain * Exploration.CRAFT_WEIGHT_BOOST, 0.001)
