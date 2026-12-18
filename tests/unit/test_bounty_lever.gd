extends TestCase
## SIM-190: Guidance.bounty_lever names the shop gear that would put a bounty in reach.


func _member(stones: int, weapon: String = "", armor: String = "") -> CharacterData:
	var c := new_character(41)
	c.realm_index = 1
	c.stage = 1
	c.add_item("spirit_stone", stones)
	if weapon != "":
		c.equipment["weapon"] = weapon
	if armor != "":
		c.equipment["armor"] = armor
	return c


func _probe(stones: int) -> Dictionary:
	# Finds a stage where the board is all out of reach bare-handed but a shop item would help.
	var d := data()
	for stage in range(1, 8):
		var c := _member(stones)
		c.stage = stage
		var lever := Guidance.bounty_lever(c, d, "qingshi_village", 0)
		if lever != "":
			return {"stage": stage, "lever": lever}
	return {}


func test_names_item_shop_and_odds() -> void:
	var hit := _probe(500)
	assert_false(hit.is_empty(), "some stage gets a lever")
	var lever: String = hit["lever"]
	assert_true(lever.contains("Village Smithy"), lever)
	assert_true(lever.contains("puts the") and lever.ends_with(" in 100"), lever)
	var pct := int(lever.get_slice(" at ", 1).get_slice(" ", 0))
	assert_true(pct >= 45 and pct % 5 == 0, lever)


func test_too_poor_gives_nothing() -> void:
	var hit := _probe(500)
	assert_false(hit.is_empty())
	var c := _member(0)
	c.stage = int(hit["stage"])
	assert_eq(Guidance.bounty_lever(c, data(), "qingshi_village", 0), "")


func test_already_suitable_gives_nothing() -> void:
	var c := _member(500, "cold_iron_saber", "azure_guard_robe")
	c.realm_index = 1
	c.stage = 6
	var d := data()
	var any_deadly := false
	for b: Dictionary in Bounties.offers(c, d, 0, "qingshi_village"):
		any_deadly = any_deadly or Combat.win_chance(c, d, d.enemies[String(b["enemy"])]) < 0.45
	if not any_deadly:
		assert_eq(Guidance.bounty_lever(c, d, "qingshi_village", 0), "")


func test_info_label_uses_lever() -> void:
	var B: GDScript = load("res://src/world/interactables/bounty_board.gd")
	assert_eq(B.info_label("whatever", "An Iron Sword (Village Smithy, 41 stones) puts the Salt Road Captain at 55 in 100"), "Nothing here suits you yet. An Iron Sword (Village Smithy, 41 stones) puts the Salt Road Captain at 55 in 100")
	assert_eq(B.info_label("", ""), "Nothing here suits you yet. Grow stronger first")


## SIM-196: with no gear that helps (no stones), an under-trained body art is named as the lever.
func test_names_art_to_train() -> void:
	var d := data()
	var found := ""
	for stage in range(1, 10):
		for realm in [1, 2]:
			var c := _member(0)
			c.realm_index = realm
			c.stage = stage
			c.techniques["stone_skin"] = {"level": 1, "xp": 0.0}
			c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
			var lever := Guidance.bounty_lever(c, d, "qingshi_village", 0)
			if lever.begins_with("Training "):
				found = lever
	assert_false(found.is_empty(), "some stage gets an art lever")
	assert_true(found.contains(" to Lv ") and found.ends_with(" in 100"), found)
	var pct := int(found.get_slice(" at ", 1).get_slice(" ", 0))
	assert_true(pct >= 45 and pct % 5 == 0, found)
