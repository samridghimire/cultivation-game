extends TestCase
## C-473: Hermit Zhi and Brother Heng stand in the world; their talk changes after the road encounter.


func _d() -> GameData:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data


func test_both_are_named_npcs_in_their_region() -> void:
	var d: GameData = _d()
	assert_eq(d.load_errors.size(), 0, str(d.load_errors))
	assert_eq(String(d.npcs["hermit_zhi"]["region"]), "azure_peak")
	assert_eq(String(d.npcs["brother_heng"]["region"]), "qingshi_village")
	assert_true(d.dialogues.has("hermit_zhi") and d.dialogues.has("brother_heng"))
	var asked := 0
	for e: Dictionary in d.errands:
		if String(e["npc"]) in ["hermit_zhi", "brother_heng"]:
			asked += 1
	assert_eq(asked, 2, "one favour each")


func test_entry_changes_after_encounter_flag() -> void:
	var d: GameData = _d()
	for pair: Array in [["hermit_zhi", "met_peak_hermit"], ["brother_heng", "heard_temple_bell"], ["brother_heng", "tested_well_with_monk"]]:
		var entries: Array = d.dialogues[pair[0]]["entries"]
		var found := false
		for e: Dictionary in entries:
			if String(e["node"]) == "met" and (e["if"] as Dictionary).get("flag", "") == pair[1]:
				found = true
		assert_true(found, "%s has a met entry for %s" % [pair[0], pair[1]])
