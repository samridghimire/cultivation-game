extends TestCase
## FOLK-035: lending a hand (Folk.lend_*, GameState.lend_a_hand, Guidance.make_friend_hint).


## FOLK-037: every villager just had tea, so the Grow closer hint falls through to gifts.
const TEA_RESTING := {"tea_elder_mo": 0, "tea_hunter_ma": 0}


func _npcs(d: GameData) -> Dictionary:
	var npcs := {}
	Npcs.ensure_all(npcs, d, seeded_rng(3))
	return npcs


func test_verb_falls_back() -> void:
	var d := data()
	assert_eq(Folk.lend_verb(d, "elder_mo"), "sorting scrolls")
	assert_eq(Folk.lend_verb(d, "nobody"), "with their chores")


func test_cooldown_and_cap() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var mo: CharacterData = npcs["elder_mo"]
	var flags := {"lend_elder_mo": 10}
	assert_eq(Folk.lend_check(c, mo, d, {}, 0, 0, "qingshi_village"), "")
	assert_eq(Folk.lend_check(c, mo, d, flags, 16, 0, "qingshi_village"), "Again in 1 day.")
	assert_eq(Folk.lend_check(c, mo, d, flags, 17, 0, "qingshi_village"), "")
	assert_true(Folk.lend_check(c, mo, d, {}, 0, 45, "qingshi_village").contains("glad of the help"))
	assert_true(Folk.lend_check(c, mo, d, {}, 0, 0, "misty_forest").contains("not here"))


func test_gain_and_yield() -> void:
	var d := data()
	var c := new_character()
	var base := Folk.lend_gain(c, d, 0)
	assert_true(base >= 4)
	assert_eq(Folk.lend_gain(c, d, 44), 1, "capped at max_favor")
	assert_true(Folk.lend_yield(d, "elder_mo").is_empty(), "read has no yield")
	d.npcs["elder_mo"]["activity"] = "hoe"
	assert_eq(String(Folk.lend_yield(d, "elder_mo")["item"]), "millet")
	d.npcs["elder_mo"]["activity"] = "read"


func test_first_bond_favor_below_friend_tier() -> void:
	var d := data()
	var c := new_character()
	var rules: Dictionary = d.family["lend_a_hand"]
	var old_bond: Variant = rules["first_bond_favor"]
	var bonus := Folk.lend_gain(c, d, 0) - int(old_bond)
	assert_eq(Folk.lend_gain(c, d, 30), int(old_bond) + bonus, "bond favor below the Friend tier")
	assert_eq(Folk.lend_gain(c, d, 39), mini(int(old_bond) + bonus, 45 - 39), "bond favor at 39 (capped)")
	assert_eq(Folk.lend_gain(c, d, 40), int(rules["favor"]) + bonus if int(rules["favor"]) + bonus <= 5 else 5, "normal favor at 40")
	rules.erase("first_bond_favor")
	assert_eq(Folk.lend_gain(c, d, 30), int(rules["favor"]) + bonus, "defaults to favor")
	rules["first_bond_favor"] = old_bond


func test_validation_rejects_bad_block() -> void:
	var d := data()
	var old: Dictionary = d.family["lend_a_hand"].duplicate(true)
	d.family["lend_a_hand"]["yields"]["hoe"]["item"] = "no_such_item"
	d.family["lend_a_hand"]["verbs"]["dance"] = "dancing"
	d.family["lend_a_hand"]["max_favor"] = 10
	d.load_errors.clear()
	d._validate()
	var text := "\n".join(d.load_errors)
	assert_true(text.contains("unknown item") and text.contains("unknown activity 'dance'") and text.contains("max_favor"))
	d.family["lend_a_hand"] = old
	d.load_errors.clear()


func test_make_friend_hint() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var hint := Guidance.make_friend_hint(c, d, npcs, {}, "qingshi_village", 0, {})
	assert_true(hint.begins_with("Make a friend: lend "), hint)
	var step2 := Guidance.make_friend_hint(c, d, npcs, {}, "qingshi_village", 0, {"elder_mo": 25})
	assert_true(step2.begins_with("Become friends: lend "), step2)
	assert_true(step2.ends_with("/40)."), step2)
	assert_eq(Guidance.make_friend_hint(c, d, npcs, {}, "qingshi_village", 0, {"elder_mo": 41}), "")


## GUIDE-341: no lend line while every candidate is cooling down, except "tomorrow" on the last day.
func test_make_friend_waits_for_cooldown() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var flags := {}
	for id: String in d.npcs:
		flags["lend_" + id] = 10  # lent today
	assert_eq(Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 10, {}), "")
	for id: String in d.npcs:
		flags["lend_" + id] = 4  # 6 days ago, cooldown 7
	var tomorrow := Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 10, {})
	assert_true(tomorrow.begins_with("Make a friend: lend ") and tomorrow.contains(" a hand tomorrow ("), tomorrow)
	# review: the "tomorrow" villager must be one only the cooldown blocks (here, not family, under the favor cap).
	var named := ""
	for id: String in d.npcs:
		if tomorrow.contains("lend %s a hand" % npcs[id].name):
			named = id
	assert_eq(Npcs.region_of(npcs[named], d), "qingshi_village", tomorrow)
	for id: String in d.npcs:
		flags["lend_" + id] = 4 if Npcs.region_of(npcs[id], d) != "qingshi_village" else 10
	assert_eq(Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 10, {}), "", "a villager elsewhere is never 'tomorrow'")
	for id: String in d.npcs:
		flags["lend_" + id] = 4
	for id: String in d.npcs:
		flags["lend_" + id] = 3  # 7 days ago
	var ready := Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 10, {})
	assert_true(ready.begins_with("Make a friend: lend ") and not ready.contains("tomorrow"), ready)


func test_make_friend_gift_form() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var flags := {}
	var liked := ""
	for item_id: String in d.items:
		if Family.gift_taste(d, "elder_mo", item_id) == 1 and Family.gift_value(d, item_id) > 0:
			liked = item_id
			break
	assert_true(liked != "", "elder_mo likes some item")
	c.add_item(liked, 1)
	var favor := {"elder_mo": 25}
	for id: String in d.npcs:
		flags["lend_" + id] = 0
	var gift := Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 0, favor)
	assert_true(gift.begins_with("Become friends: give "), gift)
	assert_true(gift.contains(String(d.items[liked].get("name", liked))), gift)
	var broke := new_character()
	broke.add_item("spirit_stone", -broke.item_count("spirit_stone"))
	assert_eq(Guidance.make_friend_hint(broke, d, npcs, flags, "qingshi_village", 0, favor), "")


func test_friend_line_in_first_four() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var lines := Guidance.hints(c, d, 1.0, 8, npcs, {}, "qingshi_village", 0, {})
	var idx := -1
	for i in lines.size():
		if lines[i].begins_with("Make a friend: lend "):
			idx = i
	assert_true(idx >= 0 and idx < 4, "friend line index %d in %s" % [idx, lines])


## GUIDE-279: before the first win an Easy fight line outranks the friend line; after a win the order is unchanged.
func test_easy_fight_before_friend_until_first_win() -> void:
	var c := new_character()
	var lines := PackedStringArray(["Goal: x", "Make a friend: lend Mo a hand (1 day).", "Easy fight: Boar (98 in 100)", "Cultivate."])
	var out := Guidance._fight_before_friend(lines, c)
	assert_eq(out[1], "Easy fight: Boar (98 in 100)")
	assert_eq(out[2], "Make a friend: lend Mo a hand (1 day).")
	LifeStats.add(c, "fights_won")
	var after := Guidance._fight_before_friend(lines, c)
	assert_eq(after[1], "Make a friend: lend Mo a hand (1 day).")
	assert_eq(after[2], "Easy fight: Boar (98 in 100)")


func test_fight_before_friend_in_hints_then_friend_at_index_two() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var lines := Guidance.hints(c, d, 1.0, 8, npcs, {}, "qingshi_village", 0, {})
	var f := -1
	var m := -1
	for i in lines.size():
		if f < 0 and lines[i].begins_with("Easy fight:"):
			f = i
		if m < 0 and lines[i].begins_with("Make a friend:"):
			m = i
	assert_true(m >= 0, str(lines))
	if f >= 0:
		assert_true(f < m, "fight before friend: %s" % [lines])
	LifeStats.add(c, "fights_won")
	var won := Guidance.hints(c, d, 1.0, 8, npcs, {}, "qingshi_village", 0, {})
	# GUIDE-313: the first season task of the year may lead (2nd), so the friend line sits 3rd or 4th.
	var at := -1
	for i in won.size():
		if won[i].begins_with("Make a friend:"):
			at = i
			break
	assert_true((at >= 2 and at <= 3) or won.size() < 3, str(won))


## C-404: validation of lend_lines.
func test_lend_lines_validation() -> void:
	var d := data()
	var mo: Array = d.npcs["elder_mo"]["lend_lines"]
	var ma: Array = d.npcs["hunter_ma"]["lend_lines"]
	d.npcs["elder_mo"]["lend_lines"] = ["a", "b", "c", "d"]
	d.npcs["hunter_ma"]["lend_lines"] = ["x".repeat(141)]
	d.load_errors.clear()
	d._validate()
	var text := "\n".join(d.load_errors)
	d.npcs["elder_mo"]["lend_lines"] = mo
	d.npcs["hunter_ma"]["lend_lines"] = ma
	d.load_errors.clear()
	assert_true(text.contains("'elder_mo' lend_lines needs 1-3"), text)
	assert_true(text.contains("'hunter_ma' lend_lines entries"), text)


func test_every_start_region_named_npc_has_two_lend_lines() -> void:
	var d := data()
	for id: String in d.npcs:
		var lines: Array = d.npcs[id].get("lend_lines", [])
		assert_eq(lines.size(), 2, id)


## C-404: the posted thank-you is one of the NPC's lines (with the player's name); no lines, only the lend message.
func test_lend_posts_a_thank_you_line() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var bus := root.get_node("EventBus")
	gs.start_session(new_character())
	gs.current_region = "qingshi_village"
	var lines: Array = gs.data.npcs["elder_mo"]["lend_lines"].duplicate()
	var mark: int = bus.posted_count
	gs.lend_a_hand("elder_mo")
	var texts: Array = []
	for row in bus.history:
		texts.append(String(row["text"]))
	var found := 0
	for line: String in lines:
		if texts.has(line.replace("{player}", gs.player.name)):
			found += 1
	assert_eq(found, 1, str(texts))
	gs.world_flags.erase("lend_elder_mo")
	gs.data.npcs["elder_mo"].erase("lend_lines")
	bus.history.clear()
	gs.lend_a_hand("elder_mo")
	var after: Array = []
	for row in bus.history:
		after.append(String(row["text"]))
	gs.data.npcs["elder_mo"]["lend_lines"] = lines
	gs.end_session()
	assert_true(after.any(func(t: String) -> bool: return t.contains("You spend the day")), str(after))
	for line: String in lines:
		assert_false(after.has(line.replace("{player}", "")), line)


func _liked_item(d: GameData, npc_id: String) -> String:
	for item_id: String in d.items:
		if Family.gift_taste(d, npc_id, item_id) == 1 and Family.gift_value(d, item_id) > 0:
			return item_id
	return ""


func test_grow_closer_bag_shop_and_off() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var liked := _liked_item(d, "elder_mo")
	assert_true(liked != "")
	# No Friend yet: no line. A Friend with nothing liked in reach: no line.
	assert_eq(Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", {"elder_mo": 30}), "")
	var favor := {"elder_mo": 45}
	var none := Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", favor, TEA_RESTING, 0)
	assert_true(none == "" or none.ends_with("/60)."), none)
	c.add_item(liked, 1)
	var line := Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", favor, TEA_RESTING, 0)
	assert_true(line.begins_with("Grow closer: give "), line)
	assert_true(line.contains(String(d.items[liked].get("name", liked))) and line.ends_with("(favor 45/60)."), line)
	# Someone Close already: no gift line (FOLK-042: tea for the Close friend under tea's cap, never a gift for the Friend).
	assert_false(Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", {"elder_mo": 45, _other_villager(d): 60}).begins_with("Grow closer: give "))
	assert_eq(Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", {"elder_mo": 45, _other_villager(d): 80}), "")


func test_grow_closer_names_highest_friend() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var other := _other_villager(d)
	for id: String in ["elder_mo", other]:
		var item := _liked_item(d, id)
		if item != "":
			c.add_item(item, 1)
	var line := Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", {"elder_mo": 42, other: 52}, TEA_RESTING, 0)
	if line != "":
		assert_true(line.contains(npcs[other].name) and line.ends_with("(favor 52/60)."), line)


func _other_villager(d: GameData) -> String:
	for id: String in d.npcs:
		if id != "elder_mo":
			return id
	return ""


## FOLK-037: call_on_check / call_on_gain.
func test_call_on_check_and_gain() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var mo: CharacterData = npcs["elder_mo"]
	assert_eq(Folk.call_on_check(c, mo, d, {}, 0, 40, "qingshi_village"), "")
	assert_true(Folk.call_on_check(c, mo, d, {}, 0, 39, "qingshi_village").contains("well enough"))
	assert_true(Folk.call_on_check(c, mo, d, {}, 0, 80, "qingshi_village").contains("always glad"))
	assert_true(Folk.call_on_check(c, mo, d, {}, 0, 50, "misty_forest").contains("not here"))
	c.parents.append("elder_mo")
	assert_true(Folk.call_on_check(c, mo, d, {}, 0, 50, "qingshi_village").contains("Family"))
	c.parents.clear()
	var flags := {"tea_elder_mo": 10}
	assert_eq(Folk.call_on_check(c, mo, d, flags, 13, 50, "qingshi_village"), "Again in 4 days.")
	assert_eq(Folk.call_on_check(c, mo, d, flags, 17, 50, "qingshi_village"), "")
	assert_eq(Folk.call_on_gain(c, d, 79), 1, "capped at max_favor")
	assert_true(Folk.call_on_gain(c, d, 40) >= 3)


## WU-588: the People card's next-step line.
func test_next_step_line() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var mo: CharacterData = npcs["elder_mo"]
	assert_eq(Folk.next_step(c, mo, d, {}, 0, 40, "qingshi_village"), "Tea ready (weekly)")
	assert_eq(Folk.next_step(c, mo, d, {"tea_elder_mo": 10}, 13, 40, "qingshi_village"), "Lend a hand today")
	var both := {"tea_elder_mo": 10, "lend_elder_mo": 10}
	assert_eq(Folk.next_step(c, mo, d, both, 13, 40, "qingshi_village"), "Tea again in 4 days", "tea and lend tie: tea")
	both["lend_elder_mo"] = 9
	assert_eq(Folk.next_step(c, mo, d, both, 13, 40, "qingshi_village"), "Lend a hand: %ss" % Calendar.weekday_name(16))
	var spent := {"tea_elder_mo": 0, "lend_elder_mo": 0}
	assert_eq(Folk.next_step(c, mo, d, spent, 1, 50, "qingshi_village"), "Tea again in 6 days", "tea returns before lend only on a tie")
	var capped := {"taste_elder_mo_moon_cake": 1}
	assert_eq(Folk.next_step(c, mo, d, capped, 0, 90, "qingshi_village"), "Sworn friend: tends your wounds once a season (ready)")
	assert_eq(Folk.next_step(c, mo, d, {}, 0, 85, "qingshi_village"), "Sworn friend: tends your wounds once a season (ready)")


func test_call_on_validation() -> void:
	var d := data()
	var old: Dictionary = d.family["folk_visits"]["call_on"].duplicate()
	d.family["folk_visits"]["call_on"]["max_favor"] = 10
	d.load_errors.clear()
	d._validate()
	assert_true("\n".join(d.load_errors).contains("max_favor"))
	d.family["folk_visits"]["call_on"] = old.duplicate()
	d.family["folk_visits"]["call_on"].erase("favor")
	d.load_errors.clear()
	d._validate()
	assert_true("\n".join(d.load_errors).contains("favor must be a number"))
	d.family["folk_visits"]["call_on"] = old
	d.load_errors.clear()
	d._validate()
	assert_true(d.load_errors.is_empty(), "\n".join(d.load_errors))


func test_grow_closer_prefers_tea_then_gift() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var liked := _liked_item(d, "elder_mo")
	var favor := {"elder_mo": 45}
	var line := Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", favor, {}, 100)
	assert_true(line.begins_with("Grow closer: share tea at ") and line.ends_with("(favor 45/60)."), line)
	c.add_item(liked, 1)
	line = Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", favor, {"tea_elder_mo": 99}, 100)
	assert_true(line.begins_with("Grow closer: give "), line)

## WU-585: the helping player never stands in a wall, a stall, a house or off the map beside any working villager.
func test_lend_spot_is_free_for_every_working_villager() -> void:
	var d := data()
	var checked := 0
	for id in d.npcs:
		var def: Dictionary = d.npcs[id]
		if String(def.get("activity", "")) == "" or not def.get("spots", {}).has("work"):
			continue
		var region: Dictionary = d.regions[String(def.get("region", ""))]
		var w: Array = def["spots"]["work"]
		var npc_pos := Vector2(float(w[0]), float(w[1]))
		var spot := Scenery.lend_spot(region, npc_pos, 40.0)
		var body := Rect2(spot - Vector2(14, 14), Vector2(28, 28))
		for r in Scenery.landmark_rects(region, true):
			assert_false(r.intersects(body), "%s: the lend spot %s is inside a solid landmark" % [id, spot])
		var sz: Array = region["map"]["size"]
		assert_true(Rect2(Vector2.ZERO, Vector2(float(sz[0]), float(sz[1]))).encloses(body), "%s: the lend spot %s is off the map" % [id, spot])
		assert_true(spot.distance_to(npc_pos) <= 80.1, "%s: the lend spot is beside the villager" % id)
		checked += 1
	assert_true(checked >= 12, "checked %d working villagers" % checked)


func test_lend_spot_steps_aside_for_a_wall() -> void:
	var region := {"map": {"size": [400, 400], "landmarks": [{"kind": "house", "pos": [160, 200], "size": [60, 60]}]}}
	assert_eq(Scenery.lend_spot(region, Vector2(200, 200), 40.0), Vector2(240, 200), "left is a house: stand right")
	var open := {"map": {"size": [400, 400], "landmarks": []}}
	assert_eq(Scenery.lend_spot(open, Vector2(200, 200), 40.0), Vector2(160, 200), "open ground: left")


## FOLK-040: a liked gift on the birthday goes past the gift cap, once; the hint names the birthday 14 days ahead.
func test_birthday_gift_cap_and_hint() -> void:
	var d := data()
	var npcs := _npcs(d)
	var mo: CharacterData = npcs["elder_mo"]
	var c := new_character()
	var liked := _liked_item(d, "elder_mo")
	c.add_item(liked, 3)
	var cap := Family.gift_cap(d, false)
	assert_eq(cap, int(d.family["acquaintance"]["gift_max_favor"]))
	assert_eq(Family.gift_cap(d, true), 90)
	assert_true(Family.check_gift(c, mo, 60, liked, d).contains("declines"), "refused without the birthday")
	assert_eq(Family.check_gift(c, mo, 60, liked, d, true), "")
	var r := Family.give_gift(c, mo, 85, liked, d, true)
	assert_true(r["ok"] and int(r["favor"]) <= 5, "capped at 90")
	var day := Folk.birthday_day(mo, d) + Calendar.DAYS_PER_YEAR
	var flags := {}
	assert_true(Folk.birthday_like(flags, mo, d, day, liked))
	assert_false(Folk.birthday_like(flags, mo, d, day + 1, liked), "only on the day")
	var sworn_min := int(d.family["folk_tiers"].back()["min"])
	var favor := {"elder_mo": 60}
	var line := Guidance.birthday_gift_hint(c, d, npcs, "qingshi_village", favor, flags, day - 14)
	assert_true(line.contains("birthday in 14 days"), line)
	assert_true(Guidance.short_hint(line).length() <= 42 and Guidance.short_hint(line).begins_with("Birthday: "), Guidance.short_hint(line))
	assert_eq(Guidance.birthday_gift_hint(c, d, npcs, "qingshi_village", favor, flags, day - 15), "", "15 days is too early")
	assert_eq(Guidance.birthday_gift_hint(c, d, npcs, "qingshi_village", {"elder_mo": 40}, flags, day - 3), "", "below the cap")
	assert_eq(Guidance.birthday_gift_hint(c, d, npcs, "qingshi_village", {"elder_mo": sworn_min}, flags, day - 3), "", "already sworn")
	assert_true(Guidance.birthday_gift_hint(c, d, npcs, "qingshi_village", favor, flags, day).contains("is today"))
	flags[Folk.BIRTHDAY_GIFT_PREFIX + "elder_mo"] = day / Calendar.DAYS_PER_YEAR
	assert_eq(Guidance.birthday_gift_hint(c, d, npcs, "qingshi_village", favor, flags, day), "", "off once given")


## FOLK-042: a Close friend under tea's cap still gets the tea line (80 is where tea stops); the birthday gift floor takes them on.
func test_close_friend_tea_hint_until_the_cap() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	var line := Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", {"elder_mo": 65}, {}, 100)
	assert_true(line.begins_with("Grow closer: share tea at ") and line.ends_with("(favor 65/80)."), line)
	assert_eq(Guidance.grow_closer_hint(c, d, npcs, "qingshi_village", {"elder_mo": 80}, {}, 100), "", "tea stops at the cap")


## WU-594: the road to Sworn friend on a Close friend's card.
func test_road_to_sworn_line() -> void:
	var d := data()
	var mo: CharacterData = _npcs(d)["elder_mo"]
	assert_eq(Folk.road_to_sworn(d, mo, 62), "Tea until favor 80, then a liked gift on their birthday")
	assert_true(Folk.road_to_sworn(d, mo, 80).begins_with("Only their birthday gift is left (Month "))
	assert_eq(Folk.road_to_sworn(d, mo, 85), "")
	assert_eq(Folk.road_to_sworn(d, mo, 40), "")
	assert_eq(Folk.next_step(new_character(), mo, d, {}, 1, 80, "qingshi_village"), Folk.road_to_sworn(d, mo, 80), "tea is capped at 80")


## WU-596: Sworn friend tend line, the likes clause and the dated birthday row.
func test_sworn_tend_and_likes_text() -> void:
	var d := data()
	var mo: CharacterData = _npcs(d)["elder_mo"]
	assert_eq(Folk.sworn_tend_line(d, mo, {}, 500, 90), "Sworn friend: tends your wounds once a season (ready)")
	assert_eq(Folk.sworn_tend_line(d, mo, {"tended_elder_mo": 500 - 90}, 500, 90), "Sworn friend: tends your wounds once a season (ready)")
	assert_eq(Folk.sworn_tend_line(d, mo, {"tended_elder_mo": 470}, 500, 90), "Sworn friend: tends your wounds once a season (in 60 days)")
	assert_eq(Folk.sworn_tend_line(d, mo, {}, 500, 80), "", "not sworn yet")
	assert_eq(Folk.road_likes_clause("Tea until favor 80, then a liked gift on their birthday", 0), Folk.LIKES_UNKNOWN_CLAUSE)
	assert_eq(Folk.road_likes_clause("Only their birthday gift is left (Month 1, Day 2)", 1), "", "a like is known")
	assert_eq(Folk.road_likes_clause("Tea ready (weekly)", 0), "")
	var e := {"birthday_text": "Month 10, Day 21", "birthday_in": 290, "birthday_gifted": false}
	assert_eq(Folk.birthday_card_line(e, false), "Birthday in 290 days")
	e["birthday_in"] = 10
	assert_eq(Folk.birthday_card_line(e, false), "Birthday in 10 days: a liked gift counts double")


## C-405: the pond fisher works the jetty; splitting wood with Hunter Ma yields firewood.
func test_pond_fisher_and_firewood() -> void:
	var d := data()
	assert_eq(String(Folk.lend_yield(d, "hunter_ma")["item"]), "firewood")
	assert_eq(int(Folk.lend_yield(d, "hunter_ma")["count"]), 1)
	var fisher: Dictionary = d.npcs["fisher_pei"]
	assert_eq(String(fisher["activity"]), "fish")
	var spot: Dictionary = Folk.spot_for(d, fisher, 3, "clear", [])
	assert_true(spot["why"] == "work" or spot["why"] == "rest" or spot["why"] == "market")
	var jetty := Vector2(680, 288)
	assert_true((fisher["spots"]["work"] as Array).size() == 2)
	var w := Vector2(float(fisher["spots"]["work"][0]), float(fisher["spots"]["work"][1]))
	assert_true(w.distance_to(jetty) < 80.0, "work spot is on the jetty")


## GUIDE-292: the gift line never offers the only pill held; with two it does.
func test_make_friend_gift_skips_a_single_pill() -> void:
	var d := data()
	var npcs := _npcs(d)
	var flags := {}
	for id: String in d.npcs:
		flags["lend_" + id] = 0
	var favor := {"elder_mo": 25}
	var c := new_character()
	c.inventory = {"qi_gathering_pill": 1}
	assert_true(Family.gift_taste(d, "elder_mo", "qi_gathering_pill") == 1, "Mo likes the pill")
	assert_eq(Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 0, favor), "")
	c.add_item("qi_gathering_pill", 1)
	var gift := Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 0, favor)
	assert_true(gift.begins_with("Become friends: give "), gift)


## FOLK-057: a gift line names someone in this region; far away, the local lend line leads (or nothing when all are resting).
func test_make_friend_gift_needs_them_here() -> void:
	var d := data()
	var npcs := _npcs(d)
	var flags := {}
	for id: String in d.npcs:
		flags["lend_" + id] = 0
	var favor := {"elder_mo": 25}
	var c := new_character()
	c.inventory = {"qi_gathering_pill": 2}
	assert_true(Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 0, favor).begins_with("Become friends: give "), "gift in Qingshi")
	assert_eq(Guidance.make_friend_hint(c, d, npcs, flags, "azure_peak", 0, favor), "", "no gift for Mo up at the sect, all resting")
	var local := Guidance.make_friend_hint(c, d, npcs, {}, "azure_peak", 0, favor)
	assert_true(local.begins_with("Become friends: lend "), local)
	assert_false(local.contains("Elder Mo"), local)


## GUIDE-349: nobody here can be helped: the make-friend line names the far villager with region and trip.
func test_make_friend_names_far_villager() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	c.add_item("spirit_stone", -c.item_count("spirit_stone"))  # SIM-126: broke, so no buy line
	var favor := {}
	var far_id := ""
	for id: String in d.npcs:
		if Npcs.region_of(npcs[id], d) != "qingshi_village" and Guidance.route_days(c, d, "qingshi_village", Npcs.region_of(npcs[id], d)) > 0:
			far_id = id
			break
	assert_true(far_id != "", "a reachable villager outside Qingshi")
	var far_region := Npcs.region_of(npcs[far_id], d)
	# stand in a region with nobody to help: use the far villager's neighbour-less check via a bogus empty region
	favor["elder_mo"] = 25
	favor[far_id] = 39
	var flags := {}
	for id: String in d.npcs:
		if Npcs.region_of(npcs[id], d) == "qingshi_village":
			flags["lend_" + id] = 0  # cooling down locally
	var line := Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 1, favor)
	assert_true(line.begins_with("Become friends: %s in " % npcs[far_id].name), line)
	assert_true(line.contains("favor 39/40") and line.contains("d)"), line)
	assert_true(far_region != "")


## SIM-126: lending blocked, bag empty: the card names a liked gift the region's merchant sells (and can be afforded).
func test_make_friend_buy_gift_form() -> void:
	var d := data()
	var npcs := _npcs(d)
	var flags := {}
	for id: String in d.npcs:
		flags["lend_" + id] = 0  # lent today: lending is blocked
	var favor := {"elder_mo": 25}
	var who := ""
	var item := ""
	for id: String in d.npcs:
		if Npcs.region_of(npcs[id], d) != "qingshi_village":
			continue
		for item_id: String in d.items:
			if Family.gift_taste(d, id, item_id) == 1 and Family.gift_value(d, item_id) > 0 and not Guidance.merchant_place(d, "qingshi_village", item_id).is_empty():
				who = id
				item = item_id
				break
		if who != "":
			break
	assert_true(who != "", "a Qingshi villager likes something the Qingshi merchant sells")
	favor = {who: 25}
	var c := new_character()
	c.add_item("spirit_stone", 500)
	var price := Guidance._place_price(c, d, "qingshi_village", item, Guidance.merchant_place(d, "qingshi_village", item))
	var line := Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 0, favor)
	var full := "Become friends: buy %s at %s (%d stones) for %s, who likes it (favor 25/40)." % [d.items[item].name, Guidance.merchant_place(d, "qingshi_village", item).display_name, price, npcs[who].name]
	var plain := "Become friends: buy %s for %s (favor 25/40)." % [d.items[item].name, npcs[who].name]
	# Over 84 characters the card drops the reason, then the shop.
	assert_true(line == full or (full.length() > 84 and line.begins_with("Become friends: buy %s" % d.items[item].name) and line.contains(" for %s (favor 25/40)" % npcs[who].name)), line)
	assert_true(plain.length() > 0)
	assert_true(Guidance.short_hint(line, d).length() <= Guidance.SHORT_HINT_CHARS + 6, Guidance.short_hint(line, d))
	assert_true(Guidance.short_hint(line, d).contains("25/"), Guidance.short_hint(line, d))
	# The item in the bag: the old give line.
	c.add_item(item, 1)
	assert_true(Guidance.make_friend_hint(c, d, npcs, flags, "qingshi_village", 0, favor).begins_with("Become friends: give "))
	# Can't afford it: no buy line.
	var poor := new_character()
	poor.add_item("spirit_stone", -poor.item_count("spirit_stone"))
	assert_false(Guidance.make_friend_hint(poor, d, npcs, flags, "qingshi_village", 0, favor).begins_with("Become friends: buy "))


## QA-269 (SIM-126): the liked gift is sold only by an open festival stall: the line names the stall and its price.
func test_make_friend_buy_gift_festival_stall_only() -> void:
	var d := GameData.load_from_dir()  # fresh copy: the test edits one villager's festival likes
	var npcs := _npcs(d)
	var who := "swordsman_yun"
	var item := "sweet_rice_ball"
	d.npcs[who]["festival_likes"] = {"qingming_festival": [item]}
	var day := 400
	var events: Array = [{"id": "qingming_festival", "region": "azure_peak", "start_day": day, "end_day": day + 5, "done": false}]
	var flags := {"_events": events, "_today": day}
	for id: String in d.npcs:
		flags["lend_" + id] = day  # lent today: lending is blocked
	assert_true(Guidance.merchant_place(d, "azure_peak", item).is_empty(), "no regular merchant sells it on the peak")
	assert_eq(Guidance._festival_stall_for(d, flags, "azure_peak", item), "Qingming Offering Stall")
	var c := new_character()
	c.add_item("spirit_stone", 500)
	var price := Guidance._place_price(c, d, "azure_peak", item, {})
	var line := Guidance.make_friend_hint(c, d, npcs, flags, "azure_peak", day, {who: 25})
	var full := "Become friends: buy Sweet Rice Ball at Qingming Offering Stall (%d stones) for %s, who likes it (favor 25/40)." % [price, npcs[who].name]
	if full.length() > 84:
		full = "Become friends: buy Sweet Rice Ball at Qingming Offering Stall (%d stones) for %s (favor 25/40)." % [price, npcs[who].name]
	if full.length() > 84:
		full = "Become friends: buy Sweet Rice Ball for %s (favor 25/40)." % npcs[who].name
	assert_eq(line, full)
	# The festival is over: the stall is closed, so no buy line.
	flags["_today"] = day + 30
	assert_false(Guidance.make_friend_hint(c, d, npcs, flags, "azure_peak", day + 30, {who: 25}).begins_with("Become friends: buy Sweet"))


## QA-269: a closed festival stall is not "the merchant" for a gift (merchant_place skips festival_only stalls).
func test_merchant_place_skips_festival_stalls() -> void:
	var d := data()
	assert_true(Guidance.merchant_place(d, "azure_peak", "sweet_rice_ball").is_empty(), "closed stalls are not merchants")
