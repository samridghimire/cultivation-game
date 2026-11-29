extends TestCase
## SECT-058: the sect's year-end gathering.


func _disciple(sect_id: String = "azure_cloud_sect") -> CharacterData:
	var c := new_character()
	c.spiritual_roots = {"fire": 80}
	c.realm_index = 1
	Sects.join(c, data(), sect_id)
	return c


func test_rogue_and_phases() -> void:
	var rogue := new_character()
	assert_eq(Sects.year_end_phase(rogue, data(), 335), "")
	assert_true(Sects.check_year_end(rogue, data(), 335, "azure_peak") != "")
	assert_eq(Sects.year_end_line(rogue, data(), 335), "")
	var c := _disciple()
	var o := Sects.year_end_def(c, data())
	assert_eq(Sects.year_end_phase(c, data(), 100), "wait")
	assert_eq(Sects.year_end_phase(c, data(), int(o["day_min"]) - 3), "notice")
	assert_eq(Sects.year_end_phase(c, data(), int(o["day_min"])), "open")
	assert_eq(Sects.year_end_phase(c, data(), int(o["day_max"]) + 1), "done")
	assert_true(Sects.year_end_line(c, data(), int(o["day_min"]) - 3).contains("in 3 days"))


func test_once_a_year_and_home_hall_only() -> void:
	var c := _disciple()
	assert_true(Sects.check_year_end(c, data(), 335, "qingshi_village") != "")
	assert_eq(Sects.check_year_end(c, data(), 335, "azure_peak"), "")
	var pay := Sects.take_year_end(c, data(), 335)
	assert_eq(pay, int(Sects.year_end_def(c, data())["contribution"]))
	assert_true(Sects.check_year_end(c, data(), 336, "azure_peak") != "")
	assert_eq(Sects.check_year_end(c, data(), 335 + Calendar.DAYS_PER_YEAR, "azure_peak"), "")


func test_save_roundtrip_keeps_year_end_year() -> void:
	var c := _disciple()
	Sects.take_year_end(c, data(), 335)
	var back := CharacterData.from_dict(c.to_dict())
	assert_eq(int(back.sect["year_end_year"]), int(c.sect["year_end_year"]))
	var old := c.to_dict()
	(old["sect"] as Dictionary).erase("year_end_year")
	assert_false(CharacterData.from_dict(old).sect.has("year_end_year"))


func test_data_validates() -> void:
	assert_eq(Sects.validate_year_ends(data()).size(), 0)
	for sect_id: String in data().sects:
		assert_false((data().sects[sect_id] as SectDef).year_end.is_empty(), sect_id)
