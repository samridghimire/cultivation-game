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
