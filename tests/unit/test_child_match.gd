extends TestCase
## SIM-342: a match for your grown child, and grandchildren.

var _n := 0


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


## [player, child, npcs]: the child is 18, unmarried, in `region`.
func _setup(gs_data: GameData) -> Array:
	var p := new_character()
	var npcs := {}
	var kid := Npcs.spawn(npcs, gs_data, seeded_rng(3), {"age_years": 18, "region": "qingshi_village", "gender": "male"})
	p.children.append(kid.id)
	kid.parents = [p.id]
	return [p, kid, npcs]


func _cand(npcs: Dictionary, d: GameData, opts: Dictionary = {}) -> CharacterData:
	_n += 1
	var o := {"age_years": 20, "region": "qingshi_village", "gender": "female"}
	o.merge(opts, true)
	return Npcs.spawn(npcs, d, seeded_rng(10 + _n), o)


func test_refusals() -> void:
	var d := data()
	var s := _setup(d)
	var p: CharacterData = s[0]
	var kid: CharacterData = s[1]
	var npcs: Dictionary = s[2]
	var girl := _cand(npcs, d)
	assert_eq(Family.check_child_match(p, kid, girl, 0, 100, npcs, d), "")
	assert_true(Family.check_child_match(p, girl, girl, 0, 100, npcs, d).begins_with("Only your own"))
	kid.alive = false
	assert_true(Family.check_child_match(p, kid, girl, 0, 100, npcs, d).contains("no longer living"))
	kid.alive = true
	kid.age_days = 10 * Calendar.DAYS_PER_YEAR
	assert_true(Family.check_child_match(p, kid, girl, 0, 100, npcs, d).contains("too young"))
	kid.age_days = 18 * Calendar.DAYS_PER_YEAR
	assert_true(Family.check_child_match(p, kid, girl, -5, 100, npcs, d).contains("will not hear"))
	assert_true(Family.check_child_match(p, kid, girl, 0, 5, npcs, d).contains("betrothal gift costs 30"))
	var boy := _cand(npcs, d, {"gender": "male"})
	assert_true(Family.check_child_match(p, kid, boy, 0, 100, npcs, d).contains("not a match"))
	var far := _cand(npcs, d, {"region": "withered_bone_marsh"})
	assert_true(Family.check_child_match(p, kid, far, 0, 100, npcs, d).contains("too far"))
	var sis := _cand(npcs, d)
	sis.parents = [p.id]
	assert_true(Family.check_child_match(p, kid, sis, 0, 100, npcs, d).contains("kin"))
	var wed := _cand(npcs, d)
	wed.spouses = ["x"]
	assert_true(Family.check_child_match(p, kid, wed, 0, 100, npcs, d).contains("cannot marry"))
	kid.spouses = [girl.id]
	girl.alive = true
	npcs[girl.id] = girl
	assert_true(Family.check_child_match(p, kid, _cand(npcs, d), 0, 100, npcs, d).contains("already married"))


func test_candidates_filtered_sorted_capped() -> void:
	var d := data()
	var s := _setup(d)
	var p: CharacterData = s[0]
	var kid: CharacterData = s[1]
	var npcs: Dictionary = s[2]
	var low := _cand(npcs, d)
	var high := _cand(npcs, d)
	high.realm_index = low.realm_index + 1
	var far := _cand(npcs, d, {"region": "withered_bone_marsh"})
	var boy := _cand(npcs, d, {"gender": "male"})
	var sis := _cand(npcs, d)
	sis.parents = [p.id]
	var list := Family.child_match_candidates(p, kid, npcs, d)
	assert_eq(list[0], high.id)
	assert_true(list.has(low.id))
	for bad in [far.id, boy.id, sis.id, kid.id]:
		assert_false(list.has(bad), bad)
	for i in 8:
		_cand(npcs, d)
	assert_eq(Family.child_match_candidates(p, kid, npcs, d).size(), int(d.family["child_match"]["max_candidates"]))


func test_arrange_marries() -> void:
	var d := data()
	var s := _setup(d)
	var kid: CharacterData = s[1]
	var girl := _cand(s[2], d)
	var r := Family.arrange_child_match(s[0], kid, girl, 0, 100, s[2], d)
	assert_true(r["ok"], r["reason"])
	assert_eq(int(r["stones"]), 30)
	assert_eq(int(r["days"]), 2)
	assert_true(kid.spouses.has(girl.id) and girl.spouses.has(kid.id))


func test_validation() -> void:
	var d := data()
	var saved: Dictionary = d.family["child_match"].duplicate()
	for bad in [{"gift_stones": -1}, {"days": 0}, {"max_candidates": 0}, {"min_child_favor": 101}]:
		var m := saved.duplicate()
		m.merge(bad, true)
		d.family["child_match"] = m
		assert_true(Family.validate(d).size() > 0, str(bad))
	d.family["child_match"] = saved
	assert_eq(Family.validate(d).size(), 0)


func test_game_state_arrange_and_grandchild() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male")
	gs.start_session(c)
	var kid := Npcs.spawn(gs.npcs, gs.data, seeded_rng(5), {"age_years": 18, "region": gs.current_region, "gender": "male"})
	c.children.append(kid.id)
	kid.parents = [c.id]
	var girl := Npcs.spawn(gs.npcs, gs.data, seeded_rng(6), {"age_years": 20, "region": gs.current_region, "gender": "female"})
	c.add_item("spirit_stone", 100)
	var held := c.item_count("spirit_stone")
	var day: int = _root().get_node("GameClock").total_days
	gs.arrange_child_match(kid.id, girl.id)
	assert_eq(c.item_count("spirit_stone"), held - 30)
	assert_true(kid.spouses.has(girl.id))
	assert_true(gs.npc_favor.has(girl.id))
	assert_eq(_root().get_node("GameClock").total_days - day, 2)
	var texts: Array = []
	for m: Dictionary in _root().get_node("EventBus").history:
		texts.append(String(m["text"]))
	assert_true(texts.any(func(t: String) -> bool: return t.contains("are wed")))
	assert_true(Children.notes(gs.world_flags).any(func(n: Dictionary) -> bool: return String(n["text"]).contains("married")))
	# A grandchild: the couple's pregnancy falls due.
	var mother: CharacterData = girl if girl.gender == String(Children.rules(gs.data).get("carrier_gender", "")) else kid
	var father: CharacterData = kid if mother == girl else girl
	mother.pregnancy = {"partner": father.id, "days_left": 1}
	gs._pass_time(2)
	assert_eq(mother.children.size(), 1)
	var grand: CharacterData = gs.npcs[mother.children[0]]
	assert_true(grand.parents.has(kid.id) and grand.parents.has(girl.id))
	assert_true(Children.descendants(c, gs.npcs).has(grand.id))
	var found := false
	for m: Dictionary in _root().get_node("EventBus").history:
		if String(m["text"]).begins_with("Your grandchild %s is born" % grand.name):
			found = true
	assert_true(found, "grandchild message")


## SIM-349: a grandchild can be matched; a great-nephew (child of a sibling's child) cannot.
func _grand_setup(d: GameData) -> Array:
	var s := _setup(d)
	var p: CharacterData = s[0]
	var kid: CharacterData = s[1]
	var npcs: Dictionary = s[2]
	var grand := Npcs.spawn(npcs, d, seeded_rng(30), {"age_years": 18, "region": "qingshi_village", "gender": "male"})
	grand.parents = [kid.id]
	kid.children.append(grand.id)
	return [p, kid, npcs, grand]


func test_grandchild_allowed_and_great_nephew_refused() -> void:
	var d := data()
	var s := _grand_setup(d)
	var p: CharacterData = s[0]
	var npcs: Dictionary = s[2]
	var grand: CharacterData = s[3]
	var girl := _cand(npcs, d)
	assert_eq(Family.check_child_match(p, grand, girl, 0, 100, npcs, d), "")
	assert_true(Family.child_match_candidates(p, grand, npcs, d).has(girl.id))
	var r := Family.arrange_child_match(p, grand, girl, 0, 100, npcs, d)
	assert_true(r["ok"])
	assert_true(grand.spouses.has(girl.id))
	# A stranger's child, and a great-grandchild, are refused.
	var other := Npcs.spawn(npcs, d, seeded_rng(31), {"age_years": 18, "region": "qingshi_village", "gender": "male"})
	assert_eq(Family.check_child_match(p, other, _cand(npcs, d), 0, 100, npcs, d), "Only your own children and grandchildren.")
	var great := Npcs.spawn(npcs, d, seeded_rng(32), {"age_years": 18, "region": "qingshi_village", "gender": "male"})
	great.parents = [grand.id]
	grand.children.append(great.id)
	assert_eq(Family.check_child_match(p, great, _cand(npcs, d), 0, 100, npcs, d), "Only your own children and grandchildren.")


func test_hint_names_own_children_before_grandchildren() -> void:
	var d := data()
	var s := _grand_setup(d)
	var p: CharacterData = s[0]
	var kid: CharacterData = s[1]
	var npcs: Dictionary = s[2]
	var grand: CharacterData = s[3]
	_cand(npcs, d)
	_cand(npcs, d)
	var pick := Guidance._child_match_pick(p, d, npcs)
	assert_eq(pick["child"], kid)
	assert_false(String(pick["line"]).contains("your grandchild"))
	kid.spouses = ["wed"]
	var spouse := _cand(npcs, d)
	kid.spouses = [spouse.id]
	pick = Guidance._child_match_pick(p, d, npcs)
	assert_eq(pick["child"], grand)
	assert_true(String(pick["line"]).begins_with("%s, your grandchild, is of age" % grand.name))


func test_great_grandchild_birth_line() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male")
	gs.start_session(c)
	var kid := Npcs.spawn(gs.npcs, gs.data, seeded_rng(5), {"age_years": 40, "region": gs.current_region, "gender": "male"})
	var grand := Npcs.spawn(gs.npcs, gs.data, seeded_rng(6), {"age_years": 20, "region": gs.current_region, "gender": "female"})
	var baby := Npcs.spawn(gs.npcs, gs.data, seeded_rng(7), {"age_years": 0, "region": gs.current_region, "gender": "male"})
	c.children.append(kid.id)
	kid.children.append(grand.id)
	grand.children.append(baby.id)
	baby.parents = [grand.id]
	assert_true(String(gs._grandchild_line(grand, baby)).begins_with("Your great-grandchild %s is born" % baby.name))
	baby.parents = [kid.id]
	assert_true(String(gs._grandchild_line(kid, baby)).begins_with("Your grandchild %s is born" % baby.name))
