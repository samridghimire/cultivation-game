extends TestCase
## WU-720: the cure on the shelf: Items.cure_tag and the treasury's cure-first order.


func test_tag_only_with_matching_injury() -> void:
	var c := new_character()
	assert_eq(Items.cure_tag(c, data(), "meridian_rebuilding_pill"), "")
	c.injuries = {"damaged_meridians": 12}
	var tag := Items.cure_tag(c, data(), "meridian_rebuilding_pill")
	assert_true(tag.begins_with("Cures your Damaged Meridians"), tag)
	assert_true(tag.contains("left"), tag)
	assert_eq(Items.cure_tag(c, data(), "burn_salve"), "")
	assert_eq(Items.cure_tag(c, data(), "spirit_stone"), "")


func test_all_cure_names_longest() -> void:
	var c := new_character()
	c.injuries = {"scorched": 3, "broken_bones": 40}
	assert_true(Items.cure_tag(c, data(), "jade_marrow_pill").contains("Broken Bones"))


func test_cure_first_order() -> void:
	var c := new_character()
	c.injuries = {"damaged_meridians": 12}
	var ids: Array[String] = ["burn_salve", "meridian_rebuilding_pill", "bone_setting_salve"]
	var out := MissionBoard.cure_first(c, data(), ids)
	assert_eq(out[0], "meridian_rebuilding_pill")
	assert_eq(out.size(), 3)
	assert_eq(MissionBoard.cure_first(new_character(), data(), ids), ids)
