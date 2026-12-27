extends TestCase
## FAM-004: training descendants (data/family.json "training", Training).


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


## A parent and their child (age `age`) in a people dictionary.
func _family(age: int = 12) -> Dictionary:
	var parent := new_character()
	parent.inventory = {"spirit_stone": 100}
	var child := new_character(99)
	child.id = "gen_child"
	child.name = "Lin Bao"
	child.age_days = age * Calendar.DAYS_PER_YEAR
	child.spiritual_roots = {"fire": 60}
	child.realm_index = 1  # Qi Refining layer 1: far from any bottleneck
	child.home_region = data().start_region
	parent.children.append(child.id)
	child.parents = [parent.id]
	return {"parent": parent, "child": child, "people": {child.id: child}}


func test_data_has_valid_training_rules() -> void:
	assert_eq(Training.validate(data()).size(), 0)
	for id in Training.assignments(data()):
		assert_true(Training.KINDS.has(String(Training.assignment(data(), id)["kind"])), id)


func test_only_own_living_children_old_enough_can_be_assigned() -> void:
	var f := _family()
	var parent: CharacterData = f["parent"]
	var child: CharacterData = f["child"]
	var stranger := new_character(5)
	stranger.id = "gen_stranger"
	assert_true(Training.check_assign(parent, stranger, "cultivate", "", data()).contains("own children"))
	assert_true(Training.check_assign(parent, child, "nonsense", "", data()) != "")
	assert_eq(Training.check_assign(parent, child, "cultivate", "", data()), "")
	child.age_days = 3 * Calendar.DAYS_PER_YEAR
	assert_true(Training.check_assign(parent, child, "cultivate", "", data()).contains("too young"))
	child.age_days = 12 * Calendar.DAYS_PER_YEAR
	child.spiritual_roots = {}
	assert_true(Training.check_assign(parent, child, "cultivate", "", data()).contains("roots"), "rootless")
	assert_true(Training.check_assign(parent, child, "profession", "", data()) != "", "needs a profession")
	assert_true(Training.check_assign(parent, child, "technique", "", data()).contains("Teach"), "no technique yet")
	child.alive = false
	assert_true(Training.check_assign(parent, child, "profession", "alchemist", data()).contains("passed away"))


func test_monthly_cultivation_training_costs_stones_and_adds_qi() -> void:
	var f := _family()
	var parent: CharacterData = f["parent"]
	var child: CharacterData = f["child"]
	assert_true(Training.assign(parent, child, "cultivate", "", data())["ok"])
	assert_eq(Training.current(child), "cultivate")
	var qi_before := child.qi + child.stage * 100000.0
	Training.advance(parent, f["people"], data(), 2)
	assert_eq(parent.item_count("spirit_stone"), 100 - 2 * Training.monthly_cost(data(), "cultivate"))
	assert_gt(child.qi + child.stage * 100000.0, qi_before, "child gained qi")


func test_unpaid_months_are_skipped_with_a_warning() -> void:
	var f := _family()
	var parent: CharacterData = f["parent"]
	var child: CharacterData = f["child"]
	parent.inventory = {}
	Training.assign(parent, child, "cultivate", "", data())
	var qi_before := child.qi
	var events := Training.advance(parent, f["people"], data(), 1)
	assert_eq(events.size(), 1)
	assert_eq(String(events[0]["category"]), "warning")
	assert_eq(child.qi, qi_before, "no training without pay")


func test_profession_training_ranks_up_the_child() -> void:
	var f := _family()
	var parent: CharacterData = f["parent"]
	var child: CharacterData = f["child"]
	parent.inventory = {"spirit_stone": 10000}
	assert_true(Training.assign(parent, child, "profession", "alchemist", data())["ok"])
	assert_eq(String(child.training["profession"]), "alchemist")
	var events := Training.advance(parent, f["people"], data(), 24)
	assert_gt(Professions.rank_of(child, "alchemist"), 0)
	assert_true(events.any(func(e: Dictionary) -> bool: return String(e["text"]).contains("Alchemist")), "rank-up reported")


func test_teaching_and_technique_drills() -> void:
	var f := _family()
	var parent: CharacterData = f["parent"]
	var child: CharacterData = f["child"]
	assert_true(Training.check_teach(parent, child, "basic_breathing", data()).contains("You do not know"))
	Techniques.learn(parent, data(), "basic_breathing")
	var result := Training.teach(parent, child, "basic_breathing", data())
	assert_true(result["ok"], str(result["reason"]))
	assert_gt(int(result["days"]), 0)
	assert_true(Techniques.knows(child, "basic_breathing"))
	assert_true(Training.check_teach(parent, child, "basic_breathing", data()).contains("already"))
	child.age_days = 5 * Calendar.DAYS_PER_YEAR
	child.techniques = {}
	assert_true(Training.check_teach(parent, child, "basic_breathing", data()).contains("too young"))
	child.age_days = 12 * Calendar.DAYS_PER_YEAR
	Training.teach(parent, child, "basic_breathing", data())
	assert_true(Training.assign(parent, child, "technique", "", data())["ok"])
	parent.inventory = {"spirit_stone": 1000}
	Training.advance(parent, f["people"], data(), 6)
	assert_gt(Techniques.level(child, "basic_breathing"), 1, "drills level the technique")


func test_giving_a_pill_to_a_child() -> void:
	var f := _family()
	var parent: CharacterData = f["parent"]
	var child: CharacterData = f["child"]
	assert_true(Training.check_give(parent, child, "qi_gathering_pill", data()).contains("none left"))
	parent.add_item("qi_gathering_pill", 1)
	var qi_before := child.qi + child.stage * 100000.0
	var result := Training.give(parent, child, "qi_gathering_pill", data(), {})
	assert_true(result["ok"], str(result["reason"]))
	assert_eq(parent.item_count("qi_gathering_pill"), 0)
	assert_eq(child.item_count("qi_gathering_pill"), 0, "used at once, not stored")
	assert_gt(child.qi + child.stage * 100000.0, qi_before)


func test_qi_pills_are_not_wasted_on_children_who_cannot_cultivate() -> void:
	var f := _family()
	var parent: CharacterData = f["parent"]
	var child: CharacterData = f["child"]
	parent.add_item("qi_gathering_pill", 1)
	child.spiritual_roots = {}
	assert_true(Training.check_give(parent, child, "qi_gathering_pill", data()).contains("spiritual roots"))
	assert_false(Training.give(parent, child, "qi_gathering_pill", data(), {})["ok"])
	assert_eq(parent.item_count("qi_gathering_pill"), 1, "the pill is kept")
	child.spiritual_roots = {"fire": 60}
	child.age_days = (Children.cultivation_start_age(data()) - 1) * Calendar.DAYS_PER_YEAR
	assert_true(Training.check_give(parent, child, "qi_gathering_pill", data()).contains("too young"))
	parent.add_item("bone_setting_salve", 1)
	child.injuries = {"broken_bones": 30}
	assert_eq(Training.check_give(parent, child, "bone_setting_salve", data()), "", "healing pills still work for any child")


func test_training_survives_save_round_trip() -> void:
	var f := _family()
	Training.assign(f["parent"], f["child"], "profession", "doctor", data())
	var copy := CharacterData.from_dict(JSON.parse_string(JSON.stringify((f["child"] as CharacterData).to_dict())))
	assert_eq(copy.training, {"assignment": "profession", "profession": "doctor"})
	assert_eq(CharacterData.from_dict({}).training, {}, "old saves have no training")


func test_game_state_training_actions() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male")
	gs.start_session(c)
	var child := Npcs.spawn(gs.npcs, gs.data, seeded_rng(3), {"age_years": 10, "region": gs.current_region, "roots": {"water": 50}})
	child.parents = [c.id]
	c.children.append(child.id)
	c.inventory["spirit_stone"] = 50
	c.add_item("qi_gathering_pill", 1)
	Techniques.learn(c, gs.data, "basic_breathing")
	var clock: Node = _root().get_node("GameClock")
	var days: int = clock.total_days
	gs.assign_training(child.id, "cultivate")
	assert_eq(Training.current(child), "cultivate")
	assert_eq(clock.total_days, days, "assigning takes no time")
	gs.give_to_child(child.id, "qi_gathering_pill")
	assert_eq(c.item_count("qi_gathering_pill"), 0)
	gs.teach_technique(child.id, "basic_breathing")
	assert_true(Techniques.knows(child, "basic_breathing"))
	assert_gt(clock.total_days, days, "teaching takes time")
	var stones: int = c.item_count("spirit_stone")
	clock.advance(Calendar.DAYS_PER_MONTH * 2)
	assert_eq(c.item_count("spirit_stone"), stones - 2 * Training.monthly_cost(gs.data, "cultivate"), "paid monthly")
	var saved: Dictionary = gs.to_save_dict()
	gs.load_save_dict(JSON.parse_string(JSON.stringify(saved)))
	assert_eq(Training.current(gs.npcs[child.id]), "cultivate", "assignment survives a save")
	gs.clear_training(child.id)
	assert_eq(Training.current(gs.npcs[child.id]), "")
	gs.npcs[child.id].home_region = "nowhere"
	gs.teach_technique(child.id, "basic_breathing")
	gs.end_session()


## FAM-004c: the NPC menu of your own child offers teaching and pills.
func test_child_npc_menu_teaches_and_gives() -> void:
	var gs := _root().get_node("GameState")
	var c := new_character()
	gs.start_session(c)
	var child := Npcs.spawn(gs.npcs, gs.data, seeded_rng(4), {"age_years": 12, "region": gs.current_region, "realm": "qi_refining", "roots": {"fire": 60}})
	c.children.append(child.id)
	child.parents = [c.id] as Array[String]
	Techniques.learn(c, gs.data, "basic_breathing")
	c.add_item("qi_gathering_pill", 2)
	var npc: Node = load("res://src/world/interactables/npc.gd").new()
	npc.npc_id = child.id
	var labels: Array = npc.get_options().map(func(o: Dictionary) -> String: return o["label"])
	assert_true(labels.has("Teach %s a technique" % child.name), str(labels))
	assert_true(labels.has("Give %s a pill" % child.name), str(labels))
	var find := func(prefix: String) -> Dictionary:
		for o: Dictionary in npc.get_options():
			if String(o["label"]).begins_with(prefix):
				return o
		return {}
	(find.call("Teach %s" % child.name)["action"] as Callable).call()
	var teach: Dictionary = find.call("Teach the Basic Breathing Method")
	assert_false(teach.is_empty() or teach["disabled"], str(teach))
	(teach["action"] as Callable).call()
	assert_true(Techniques.knows(child, "basic_breathing"))
	assert_true(find.call("Teach the Basic Breathing Method")["disabled"], "already taught")
	(find.call("Back")["action"] as Callable).call()
	(find.call("Give %s" % child.name)["action"] as Callable).call()
	var give: Dictionary = find.call("Give Qi Gathering Pill")
	assert_false(give.is_empty() or give["disabled"], str(give))
	(give["action"] as Callable).call()
	assert_eq(c.item_count("qi_gathering_pill"), 1)
	npc.on_menu_closed()
	var stranger := Npcs.spawn(gs.npcs, gs.data, seeded_rng(5), {"age_years": 12, "region": gs.current_region})
	npc.npc_id = stranger.id
	labels = npc.get_options().map(func(o: Dictionary) -> String: return o["label"])
	assert_false(labels.any(func(l: String) -> bool: return l.begins_with("Teach ")), "only your own children")
	npc.free()
	gs.end_session()


## SIM-325: the training hint.
func _hint(f: Dictionary, today: int, flags: Dictionary = {}) -> String:
	return Guidance.child_training_hint(f["parent"], data(), f["people"], flags, today)


func test_training_hint_names_cheapest_assignment() -> void:
	var f := _family(7)
	var line := _hint(f, 100)
	assert_true(line.contains("Lin Bao is old enough to train: set them to Cultivation (5 stones a month)"), line)
	assert_true(line.ends_with("[F]."), line)


func test_training_hint_quiet_when_assigned_young_dead_or_poor() -> void:
	var f := _family(7)
	var parent: CharacterData = f["parent"]
	var child: CharacterData = f["child"]
	child.age_days = 5 * Calendar.DAYS_PER_YEAR
	assert_eq(_hint(f, 100), "", "too young")
	child.age_days = 7 * Calendar.DAYS_PER_YEAR
	parent.inventory = {"spirit_stone": 2}
	assert_true(_hint(f, 100).contains("you hold 2"), "unaffordable: shown with the shortfall (SIM-359)")
	parent.inventory = {"spirit_stone": 100}
	child.alive = false
	assert_eq(_hint(f, 100), "", "dead child")
	child.alive = true
	Training.assign(parent, child, "cultivate", "", data())
	assert_eq(_hint(f, 100), "", "already assigned")


func test_teach_hint_when_child_old_enough() -> void:
	var f := _family(9)
	var parent: CharacterData = f["parent"]
	Techniques.learn(parent, data(), "basic_breathing")
	var line := _hint(f, 100)
	assert_true(line.begins_with("Teach Lin Bao "), line)
	assert_true(line.ends_with("(30 days)"), line)
	Training.teach(parent, f["child"], "basic_breathing", data())
	assert_true(_hint(f, 100).contains("old enough to train"), "falls back to training once taught")


func test_training_hint_cooldown() -> void:
	var f := _family(7)
	var flags := {}
	assert_true(_hint(f, 100, flags) != "", "shown before a stamp")
	Guidance.note_child_hint(f["parent"], data(), f["people"], flags, 100)
	assert_eq(int(flags["child_hint_day_gen_child_train"]), 100)
	assert_true(_hint(f, 105, flags) != "", "still shown early")
	assert_eq(_hint(f, 115, flags), "", "quiet after the window")
	Guidance.note_child_hint(f["parent"], data(), f["people"], flags, 120)
	assert_eq(int(flags["child_hint_day_gen_child_train"]), 100, "no re-stamp inside the cooldown")
	Guidance.note_child_hint(f["parent"], data(), f["people"], flags, 131)
	assert_eq(int(flags["child_hint_day_gen_child_train"]), 131)
	assert_true(_hint(f, 131, flags) != "")


## SIM-336: the sect line for a grown rogue child.
func _sect_family(age: int) -> Dictionary:
	var f := _family(age)
	Training.assign(f["parent"], f["child"], "cultivate", "", data())  # no training line competes
	return f


func test_sect_hint_names_nearest_sect() -> void:
	var f := _sect_family(13)
	var line := _hint(f, 100)
	assert_true(line.begins_with("Lin Bao (13) could join the "), line)
	assert_true(line.ends_with("send them from the Family screen [F]."), line)
	var pick := Guidance._child_sect_pick(f["parent"], data(), f["people"])
	assert_eq(Sects.check_send_child(f["parent"], f["child"], data(), String(pick["sect_id"])), "")


func test_sect_hint_prefers_the_parents_sect() -> void:
	var f := _sect_family(13)
	var parent: CharacterData = f["parent"]
	var ids: Array = data().sects.keys()
	ids.sort()
	for id: String in ids:
		if Sects.check_send_child(parent, f["child"], data(), id) == "" and Sects.join(parent, data(), id)["ok"]:
			var pick := Guidance._child_sect_pick(parent, data(), f["people"])
			assert_eq(String(pick.get("sect_id", "")), id)
			return
	assert_true(false, "no sect takes the test child")


func test_sect_hint_quiet_cases() -> void:
	var f := _sect_family(10)
	assert_eq(_hint(f, 100), "", "too young")
	var g := _sect_family(13)
	(g["child"] as CharacterData).spiritual_roots = {}
	assert_eq(_hint(g, 100), "", "no roots")
	var h := _sect_family(13)
	var ids: Array = data().sects.keys()
	ids.sort()
	for id: String in ids:
		if Sects.check_send_child(h["parent"], h["child"], data(), id) == "":
			Sects.npc_join(h["child"], data(), id)
			break
	assert_eq(_hint(h, 100), "", "already in a sect")


func test_training_line_wins_over_the_sect_line() -> void:
	var f := _family(13)
	assert_true(_hint(f, 100).contains("old enough to train"), _hint(f, 100))


func test_sect_hint_shares_the_quiet_window() -> void:
	var f := _sect_family(13)
	var flags := {}
	assert_true(_hint(f, 0, flags) != "")
	Guidance.note_child_hint(f["parent"], data(), f["people"], flags, 0)
	assert_true(_hint(f, 5, flags) != "")
	assert_eq(_hint(f, 10, flags), "")
	Guidance.note_child_hint(f["parent"], data(), f["people"], flags, 30)
	assert_true(_hint(f, 30, flags) != "", "back after the cooldown")


func test_sending_the_child_clears_the_line() -> void:
	var f := _sect_family(13)
	var pick := Guidance._child_sect_pick(f["parent"], data(), f["people"])
	assert_true(Sects.send_child(f["parent"], f["child"], data(), String(pick["sect_id"]))["ok"])
	assert_eq(_hint(f, 100), "")


func test_coming_of_age_names_a_sect() -> void:
	var c := new_character()
	var people := {}
	var kid := new_character(98)
	kid.id = "kid16"
	kid.name = "Mei"
	kid.age_days = 16 * Calendar.DAYS_PER_YEAR - 2
	kid.spiritual_roots = {"fire": 60}
	kid.realm_index = 1
	people["kid16"] = kid
	c.children.append("kid16")
	var lines := Children.milestone_lines(c, people, data(), 5, {}, 100)
	assert_true(String(lines[0]["text"]).contains("would take them"), String(lines[0]["text"]))
	var kid2 := new_character(97)
	kid2.id = "kid2"
	kid2.name = "Ren"
	kid2.age_days = kid.age_days
	people["kid2"] = kid2
	c.children.append("kid2")
	var ids: Array = data().sects.keys()
	ids.sort()
	Sects.npc_join(kid2, data(), String(ids[0]))
	var l2 := Children.milestone_lines(c, people, data(), 5, {}, 100)
	var found := false
	for l in l2:
		if String(l["text"]).begins_with("Ren") and String(l["text"]).contains("A disciple of the"):
			found = true
	assert_true(found)


## SIM-352: a parent, their grown child and the child's own child (age `age`), all in one people dictionary.
func _three_gen(age: int = 12) -> Dictionary:
	var f := _family(30)
	var kid: CharacterData = f["child"]
	var grand := new_character(98)
	grand.id = "gen_grand"
	grand.name = "Lin Mei"
	grand.age_days = age * Calendar.DAYS_PER_YEAR
	grand.spiritual_roots = {"fire": 60}
	grand.realm_index = 1
	grand.home_region = data().start_region
	grand.parents = [kid.id]
	kid.children.append(grand.id)
	f["grand"] = grand
	f["people"][grand.id] = grand
	return f


func test_grandchild_can_be_assigned_and_taught() -> void:
	var f := _three_gen()
	var parent: CharacterData = f["parent"]
	var grand: CharacterData = f["grand"]
	var people: Dictionary = f["people"]
	assert_true(Training.check_assign(parent, grand, "cultivate", "", data()).contains("own children and grandchildren"), "no people given")
	assert_eq(Training.check_assign(parent, grand, "cultivate", "", data(), people), "")
	assert_true(Training.assign(parent, grand, "cultivate", "", data(), people)["ok"])
	assert_true(Training.has_options(parent, grand, data(), people))
	Techniques.learn(parent, data(), "basic_breathing")
	assert_true(Training.teach(parent, grand, "basic_breathing", data(), people)["ok"])
	assert_eq(Training.check_give(parent, grand, "qi_gathering_pill", data(), people).contains("own children"), false)
	var stranger := new_character(5)
	stranger.id = "gen_stranger"
	assert_true(Training.check_assign(parent, stranger, "cultivate", "", data(), people).contains("own children and grandchildren"))
	grand.alive = false
	assert_true(Training.check_assign(parent, grand, "cultivate", "", data(), people).contains("passed away"))


func test_grandchild_training_is_paid_monthly() -> void:
	var f := _three_gen()
	var parent: CharacterData = f["parent"]
	var grand: CharacterData = f["grand"]
	Training.assign(parent, grand, "cultivate", "", data(), f["people"])
	var before := parent.item_count("spirit_stone")
	Training.advance(parent, f["people"], data(), 2)
	assert_eq(before - parent.item_count("spirit_stone"), 2 * Training.monthly_cost(data(), "cultivate"))


func test_training_hint_names_a_grandchild_after_the_children() -> void:
	var f := _three_gen(7)
	var kid: CharacterData = f["child"]
	Training.assign(f["parent"], kid, "cultivate", "", data(), f["people"])  # the own child is handled
	kid.techniques = {}
	var line := _hint(f, 100)
	assert_true(line.contains("Your grandchild Lin Mei is old enough to train"), line)
	var own := _three_gen(7)
	assert_true(_hint(own, 100).contains("Lin Bao"), "an unhandled own child comes first")


func test_training_line_shown_to_a_poor_player_with_the_shortfall() -> void:  # SIM-359
	var f := _three_gen(7)
	var kid: CharacterData = f["child"]
	Training.assign(f["parent"], kid, "cultivate", "", data(), f["people"])
	kid.techniques = {}
	var parent: CharacterData = f["parent"]
	parent.inventory.clear()
	parent.add_item("spirit_stone", 2)
	var line := _hint(f, 100)
	assert_true(line.contains("Your grandchild Lin Mei is old enough to train"), line)
	assert_true(line.contains("you hold 2"), line)
	parent.add_item("spirit_stone", 50)
	line = _hint(f, 100)
	assert_true(line.contains("Lin Mei is old enough to train") and not line.contains("you hold"), "an affordable line has no shortfall: " + line)


func test_grandchild_milestones_and_help_wording() -> void:
	var f := _three_gen(5)
	var grand: CharacterData = f["grand"]
	grand.age_days = 6 * Calendar.DAYS_PER_YEAR - 5
	var flags := {}
	var lines := Children.milestone_lines(f["parent"], f["people"], data(), 10, flags, 200)
	var found := false
	for l: Dictionary in lines:
		if String(l["text"]).begins_with("Your grandchild Lin Mei turns 6"):
			found = true
	assert_true(found, str(lines))


## SIM-357: grandchildren can be sent to a sect.
func test_check_send_child_accepts_a_grandchild() -> void:
	var f := _three_gen(13)
	var parent: CharacterData = f["parent"]
	var grand: CharacterData = f["grand"]
	var people: Dictionary = f["people"]
	assert_true(Sects.check_send_child(parent, grand, data(), "azure_cloud_sect").begins_with("Only your own"), "no people given")
	assert_eq(Sects.check_send_child(parent, grand, data(), "azure_cloud_sect", people), "")
	var stranger := new_character(5)
	stranger.id = "gen_stranger"
	people[stranger.id] = stranger
	assert_true(Sects.check_send_child(parent, stranger, data(), "azure_cloud_sect", people).begins_with("Only your own"))
	grand.age_days = 10 * Calendar.DAYS_PER_YEAR
	assert_true(Sects.check_send_child(parent, grand, data(), "azure_cloud_sect", people).contains("too young"))
	grand.age_days = 13 * Calendar.DAYS_PER_YEAR
	grand.alive = false
	assert_true(Sects.check_send_child(parent, grand, data(), "azure_cloud_sect", people).begins_with("Only your own"))


func test_sect_hint_names_a_grandchild_but_prefers_the_own_child() -> void:
	var f := _three_gen(13)
	var kid: CharacterData = f["child"]
	kid.spiritual_roots = {}  # the own child is not eligible: only the grandchild
	var pick := Guidance._child_sect_pick(f["parent"], data(), f["people"])
	assert_true(String(pick["line"]).begins_with("Lin Mei, your grandchild (13) could join the "), String(pick["line"]))
	assert_eq(Sects.check_send_child(f["parent"], f["grand"], data(), String(pick["sect_id"]), f["people"]), "")
	kid.spiritual_roots = {"fire": 60}
	var both := Guidance._child_sect_pick(f["parent"], data(), f["people"])
	assert_true(String(both["line"]).begins_with("Lin Bao ("), String(both["line"]))


func test_household_line_names_a_grandchild() -> void:
	var f := _three_gen(7)
	var parent: CharacterData = f["parent"]
	var people: Dictionary = f["people"]
	Training.assign(parent, f["child"], "cultivate", "", data(), people)  # the own child is handled
	var lines := Guidance.journal(parent, data(), {}, 0, "qingshi_village", 1.0, people, []).filter(func(e: Dictionary) -> bool: return e["section"] == "Household")
	assert_true(lines.any(func(e: Dictionary) -> bool: return String(e["text"]).contains("Lin Mei") and String(e["text"]).contains("your grandchild") and String(e["text"]).contains("can be trained or taught now")), str(lines))
	Training.assign(parent, f["grand"], "cultivate", "", data(), people)
	lines = Guidance.journal(parent, data(), {}, 0, "qingshi_village", 1.0, people, []).filter(func(e: Dictionary) -> bool: return e["section"] == "Household")
	assert_false(lines.any(func(e: Dictionary) -> bool: return String(e["text"]).contains("Lin Mei")), "assigned: hidden")
