extends TestCase
## GUIDE-351: the first-style line names a place and a price the player can pay, or is absent.


func _mortal(stones: int) -> CharacterData:
	var c := new_character()
	c.realm_index = 0
	c.stage = 0
	c.techniques = {}
	c.inventory = {}
	if stones > 0:
		c.inventory["spirit_stone"] = stones
	return c


func test_shop_source_names_merchant_and_price_from_data() -> void:
	var c := _mortal(500)
	var found := 0
	for region_id: String in data().regions:
		var src := Guidance.style_source(c, data(), region_id)
		if src.is_empty() or String(src["kind"]) != "shop":
			continue
		found += 1
		var tech: TechniqueDef = data().techniques[src["style_id"]]
		assert_eq(int(src["price"]), int(data().items[tech.manual_item]["price"]))
		var line := Guidance.style_source_line(src, data(), region_id)
		assert_true(line.contains(String(src["style_name"])), line)
		assert_true(line.contains("%d stones" % int(src["price"])), line)
		assert_true(line.length() <= 84, line)
		if int(src["days"]) > 0:
			assert_true(line.contains("%dd)" % int(src["days"])), line)
	assert_true(found > 0, "some region has a reachable style shop")


func test_unaffordable_shop_is_not_offered() -> void:
	var c := _mortal(0)
	for region_id: String in data().regions:
		assert_true(String(Guidance.style_source(c, data(), region_id).get("kind", "")) != "shop", region_id)


func test_owned_manual_reads_from_bag() -> void:
	var c := _mortal(0)
	var tech: TechniqueDef = data().techniques["iron_fist"]
	c.inventory[tech.manual_item] = 1
	var src := Guidance.style_source(c, data(), "qingshi_village")
	assert_eq(String(src["kind"]), "owned")
	assert_eq(Guidance.style_source_line(src, data(), "qingshi_village"), "Read your Iron Fist manual (bag)")


func test_practice_hint_blank_for_unknown_art() -> void:
	var c := _mortal(0)
	assert_eq(Guidance.practice_hint(c, data(), "qingshi_village", 10, {}, true), "")


## GUIDE-353: an unpayable style gives no line at all, not the old "No style: ..." wording.
func test_unpayable_style_has_no_line_anywhere_on_the_card() -> void:
	var c := _mortal(10)
	for region_id: String in data().regions:
		if not Guidance.style_source(c, data(), region_id).is_empty():
			continue
		assert_eq(Guidance.fighting_hint(c, data(), region_id, {}, {}), "", region_id)
		for line in Guidance.hints(c, data(), 1.0, 8, {}, {}, region_id, 10):
			assert_false(line.contains("No style") or line.contains("No fighting style") or line.contains("no fighting style"), region_id + ": " + line)


## GUIDE-354 part 2: the generic technique tip repeats "Goal: Learn your first technique" and is dropped under it.
func test_technique_tip_dropped_under_its_goal() -> void:
	var hints := PackedStringArray(["Home (10d): x", Guidance.TECHNIQUE_HINT, "Learn a technique from a manual", "Buy Iron Fist manual: Stall"])
	var kept := Guidance.drop_goal_echoes("Goal: Learn your first technique: ask Hua Qingyi (free)", hints)
	assert_eq(kept.size(), 2)
	assert_eq(kept[1], "Buy Iron Fist manual: Stall")
	assert_eq(Guidance.drop_goal_echoes("Goal: Reach Qi Refining", hints).size(), 4)


## GUIDE-354 part 3: no "practise" line in the last days of a season with a season task due, nor on the sect duty month's last days.
func test_practice_hint_waits_for_a_free_day() -> void:
	var c := _mortal(0)
	c.techniques = {"basic_breathing": 1}
	var season_start := 0
	assert_false(Guidance.dated_line_due(c, data(), "qingshi_village", -1))
	assert_false(Guidance.dated_line_due(c, data(), "qingshi_village", season_start + 2))
	# A sect member in the last days of the duty month, duty still owed, has a dated line due.
	c.sect = {"id": "azure_cloud_sect", "rank": 0}
	c.age_days = Calendar.DAYS_PER_MONTH * 2 - 2
	assert_false(Guidance.dated_line_due(c, data(), "qingshi_village", 10), "[REVIEW] outer disciples owe no duty")
	c.sect["rank"] = 1
	assert_true(Guidance.dated_line_due(c, data(), "qingshi_village", 10))
	assert_eq(Guidance.practice_hint(c, data(), "qingshi_village", 10, {}), "")
	# [REVIEW] a duty already met shows no dated line, so it frees the day.
	c.sect["month_earned"] = Sects.monthly_duty(c, data())
	assert_false(Guidance.dated_line_due(c, data(), "qingshi_village", 10))


## GUIDE-354 part 4: a prep tip naming a teacher drops "(Teacher)" first.
func test_tip_forms_drop_teacher_first() -> void:
	var forms := Guidance._tip_forms("learn Iron Fist (Hunter Ma) first")
	assert_eq(forms[0], "learn Iron Fist (Hunter Ma) first")
	assert_eq(forms[1], "learn Iron Fist first")
	assert_eq(Guidance._tip_forms("eat Stew first").size(), 1)


## GUIDE-354 part 5: the far friend line stays within the card's 84 characters for every region.
func test_far_friend_line_length_every_region() -> void:
	var d := data()
	var npcs := {}
	Npcs.ensure_all(npcs, d, seeded_rng(3))
	var c := new_character()
	var flags := {}
	var favor := {}
	for id: String in d.npcs:
		flags["lend_" + id] = 10
		favor[id] = 25
	for region_id: String in d.regions:
		var line := Guidance.make_friend_hint(c, d, npcs, flags, region_id, 10, favor)
		assert_true(line.length() <= 84, "%s: %s" % [region_id, line])
