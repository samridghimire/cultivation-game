extends TestCase
## RUMOR-001: merchant gossip from data/rumors.json.


func _rd(rows: Array, max_per_visit: int = 2) -> GameData:
	var d := GameData.load_from_dir()
	d.rumors.clear()
	for r: Dictionary in rows:
		d.rumors[r["id"]] = r
	d.rumor_rules["max_per_visit"] = max_per_visit
	return d


func _qi() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	return c


func test_region_and_realm_filters() -> void:
	var d := _rd([
		{"id": "a", "text": "A", "region": "qingshi_village"},
		{"id": "b", "text": "B", "min_realm": "foundation_establishment"},
		{"id": "c", "text": "C"},
	])
	assert_eq(Rumors.eligible(_qi(), d, {}, "qingshi_village") as Array, ["a", "c"])
	assert_eq(Rumors.eligible(_qi(), d, {}, "azure_peak") as Array, ["c"])
	var f := _qi()
	f.realm_index = 2
	assert_eq(Rumors.eligible(f, d, {}, "azure_peak") as Array, ["b", "c"])


func test_max_realm_and_rogue_only() -> void:
	var d := _rd([
		{"id": "a", "text": "A", "max_realm": "qi_refining"},
		{"id": "b", "text": "B", "rogue_only": true},
	])
	var qi := _qi()
	assert_true(qi.is_rogue())
	assert_eq(Rumors.eligible(qi, d, {}, "azure_peak") as Array, ["a", "b"])
	var f := _qi()
	f.realm_index = 2
	assert_eq(Rumors.eligible(f, d, {}, "azure_peak") as Array, ["b"])
	qi.sect = {"id": "azure_cloud_sect"}
	assert_false(qi.is_rogue())
	assert_eq(Rumors.eligible(qi, d, {}, "azure_peak") as Array, ["a"])


func test_flags() -> void:
	var d := _rd([
		{"id": "a", "text": "A", "requires_flag": "x"},
		{"id": "b", "text": "B", "blocked_by_flag": "y"},
	])
	assert_eq(Rumors.eligible(_qi(), d, {}, "") as Array, ["b"])
	assert_eq(Rumors.eligible(_qi(), d, {"x": true, "y": true}, "") as Array, ["a"])


func test_rotation_by_day() -> void:
	var d := _rd([{"id": "a", "text": "A"}, {"id": "b", "text": "B"}, {"id": "c", "text": "C"}])
	assert_eq(Rumors.lines(_qi(), d, {}, "", 0), PackedStringArray(["A", "B"]))
	assert_eq(Rumors.lines(_qi(), d, {}, "", 1), PackedStringArray(["B", "C"]))
	assert_eq(Rumors.lines(_qi(), d, {}, "", 2), PackedStringArray(["C", "A"]))


func test_empty_and_single() -> void:
	assert_eq(Rumors.lines(_qi(), _rd([]), {}, "", 5).size(), 0)
	assert_eq(Rumors.lines(_qi(), _rd([{"id": "a", "text": "A"}]), {}, "", 5), PackedStringArray(["A"]))


func test_validation() -> void:
	var d := _rd([{"id": "a", "text": "", "region": "nowhere", "min_realm": "nope", "max_realm": "nope", "rogue_only": 1}], 0)
	d.load_errors.clear()
	d._validate_rumors()
	assert_eq(d.load_errors.size(), 6, str(d.load_errors))
	var ok := GameData.load_from_dir()
	assert_eq(ok.load_errors.size(), 0, str(ok.load_errors))
	assert_gt(ok.rumors.size(), 2)


func test_hear_rumors_posts_region_rumor() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(new_character())
	gs.data.rumors = {
		"here": {"id": "here", "text": "Gossip here.", "region": gs.current_region},
		"there": {"id": "there", "text": "Gossip there.", "region": "azure_peak"},
	}
	var bus := (Engine.get_main_loop() as SceneTree).root.get_node("EventBus")
	var posted: Array = []
	var cb := func(text: String, _category: String) -> void: posted.append(text)
	bus.message_posted.connect(cb)
	var heard: PackedStringArray = gs.hear_rumors()
	bus.message_posted.disconnect(cb)
	assert_true(posted.has("Gossip here."), str(posted))
	assert_true(heard.has("Gossip here."), str(heard))
	assert_eq(heard.size(), posted.size())
	assert_false(posted.has("Gossip there."))
	gs.end_session()


func test_every_region_has_a_data_rumor() -> void:
	var d := GameData.load_from_dir()
	var covered := {}
	for r: Dictionary in d.rumors.values():
		covered[String(r.get("region", ""))] = true
	for region_id: String in d.regions:
		assert_true(covered.has(region_id), "%s has no rumor" % region_id)


func test_shrug_only_when_nothing_else() -> void:
	var d := _rd([])
	var none := PackedStringArray()
	assert_eq(WorldEvents.rumors(d, [], none, 0).size(), 1)
	assert_true(WorldEvents.rumors(d, [], none, 0)[0].contains("shrugs"))
	var one := WorldEvents.rumors(d, [], PackedStringArray(["Auction soon."]), 0)
	assert_eq(one as Array, ["Auction soon."])


func test_duplicate_rumor_id_reported() -> void:
	var d := _rd([])
	d.load_errors.clear()
	d._load_rumors({"rumors": [{"id": "x", "text": "A"}, {"id": "x", "text": "B"}]})
	assert_true(d.load_errors.has("rumors.json has a duplicate rumor id 'x'"), str(d.load_errors))


func test_rumor_about_inheritance_goes_quiet() -> void:
	var d := GameData.load_from_dir()
	var c := _qi()
	var deadline := int(d.inheritances["reed_hermit_hut"]["deadline_years"]) * Calendar.DAYS_PER_YEAR
	assert_true(Rumors.eligible(c, d, {}, "withered_bone_marsh", 0).has("coming_reed_hermit"))
	var claimed := {Inheritances.claimed_flag("reed_hermit_hut"): true}
	assert_false(Rumors.eligible(c, d, claimed, "withered_bone_marsh", 0).has("coming_reed_hermit"))
	assert_false(Rumors.eligible(c, d, {}, "withered_bone_marsh", deadline).has("coming_reed_hermit"))
	assert_true(Rumors.eligible(c, d, {}, "withered_bone_marsh", deadline - 1).has("coming_reed_hermit"))


func test_rumor_about_secret_realm_goes_quiet() -> void:
	var d := GameData.load_from_dir()
	var c := _qi()
	assert_true(Rumors.eligible(c, d, {}, "qingshi_village").has("coming_peach_grotto"))
	c.secret_realms["peach_blossom_grotto"] = {"opening": 0, "floor": 0}
	assert_false(Rumors.eligible(c, d, {}, "qingshi_village").has("coming_peach_grotto"))
	var c2 := _qi()
	var lost := {SecretRealms.lost_flag("peach_blossom_grotto"): true}
	assert_false(Rumors.eligible(c2, d, lost, "qingshi_village").has("coming_peach_grotto"))


func test_rumor_about_unknown_place_is_reported() -> void:
	var d := _rd([
		{"id": "a", "text": "A", "about_inheritance": "nope"},
		{"id": "b", "text": "B", "about_secret_realm": "nope"},
	])
	d.load_errors.clear()
	d._validate_rumors()
	assert_eq(d.load_errors.size(), 2, str(d.load_errors))


func test_sect_and_min_stage() -> void:
	var d := _rd([
		{"id": "a", "text": "A", "sect": "blood_lotus_sect"},
		{"id": "b", "text": "B", "min_realm": "qi_refining", "min_stage": 3},
		{"id": "c", "text": "C"},
	])
	var c := _qi()
	assert_eq(Rumors.eligible(c, d, {}, "azure_peak") as Array, ["c"])
	c.stage = 3
	assert_eq(Rumors.eligible(c, d, {}, "azure_peak") as Array, ["b", "c"])
	c.sect = {"id": "azure_cloud_sect"}
	assert_eq(Rumors.eligible(c, d, {}, "azure_peak") as Array, ["b", "c"])
	c.sect = {"id": "blood_lotus_sect"}
	assert_eq(Rumors.eligible(c, d, {}, "azure_peak") as Array, ["a", "b", "c"])


func test_blood_lotus_rumours_data() -> void:
	var d := GameData.load_from_dir()
	assert_eq(d.load_errors.size(), 0)
	for id in ["tell_bloodlotus_first_leech_pool", "tell_bloodlotus_first_cell_whisper", "tell_bloodlotus_first_shared_hunt"]:
		assert_eq(String(d.rumors[id]["sect"]), "blood_lotus_sect")
	var c := _qi()
	c.sect = {"id": "azure_cloud_sect"}
	assert_false("tell_bloodlotus_first_leech_pool" in Rumors.eligible(c, d, {}, "withered_bone_marsh"))
	c.sect = {"id": "blood_lotus_sect"}
	assert_true("tell_bloodlotus_first_leech_pool" in Rumors.eligible(c, d, {}, "withered_bone_marsh"))
	assert_false("tell_marsh_loose_bounty_tip" in Rumors.eligible(c, d, {}, "withered_bone_marsh"))


func test_season_filter() -> void:
	var d := _rd([
		{"id": "w", "text": "W", "season": "winter"},
		{"id": "sa", "text": "SA", "season": ["summer", "autumn"]},
		{"id": "any", "text": "A"},
	])
	var winter_day := 10 * Calendar.DAYS_PER_MONTH  # month 11
	var summer_day := 4 * Calendar.DAYS_PER_MONTH  # month 5
	assert_eq(Calendar.season_of(winter_day), "Winter")
	assert_eq(Calendar.season_of(summer_day), "Summer")
	assert_eq(Rumors.eligible(_qi(), d, {}, "azure_peak", winter_day) as Array, ["any", "w"])
	assert_eq(Rumors.eligible(_qi(), d, {}, "azure_peak", summer_day) as Array, ["any", "sa"])
	assert_eq(Rumors.eligible(_qi(), d, {}, "azure_peak") as Array, ["any", "sa", "w"])


func test_unknown_season_rejected() -> void:
	var d := GameData.load_from_dir()
	d.load_errors.clear()
	d.rumors["bad"] = {"id": "bad", "text": "x", "season": "Monsoon"}
	d._validate_rumors()
	assert_true(", ".join(d.load_errors).contains("Monsoon"))


func test_blood_lotus_rumours_match_encounters() -> void:
	var d := GameData.load_from_dir()
	for id in ["leech_pool", "cell_whisper", "shared_hunt"]:
		var enc: Dictionary = d.encounters.get("bloodlotus_first_" + id, {})
		assert_false(enc.is_empty(), id)
		var r: Dictionary = d.rumors["tell_bloodlotus_first_" + id]
		assert_eq(String(r["blocked_by_flag"]), String(enc["blocked_by_flag"]), "flag " + id)
		assert_eq(String(r["max_realm"]), String(enc["max_realm"]), "realm " + id)
		assert_eq(String(r["sect"]), String(enc["sect"]), "sect " + id)
		assert_eq(r["region"], (enc["regions"] as Array)[0], "region " + id)


func test_tell_rumor_seasons_match_encounter() -> void:
	var d := GameData.load_from_dir()
	var checked := 0
	for id: String in d.rumors:
		if not id.begins_with("tell_"):
			continue
		var enc: Dictionary = d.encounters.get(id.substr(5), {})
		if enc.is_empty():
			continue
		checked += 1
		var rs: Variant = d.rumors[id].get("season", [])
		var got: Array = rs if rs is Array else [rs]
		assert_eq(got, enc.get("seasons", []), "season of %s" % id)
	assert_true(checked > 50)
