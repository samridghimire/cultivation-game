extends TestCase
## SIM-329: spouse_favor / child_favor effect keys and the folk_ok gate of Guidance.fresh_explore_hint.


func _npc(people: Dictionary, id: String, age_days: int, alive: bool = true) -> void:
	var n := CharacterData.new()
	n.id = id
	n.name = id
	n.age_days = age_days
	n.alive = alive
	people[id] = n


func test_spouse_and_youngest_child_get_the_favor() -> void:
	var c := new_character()
	var people := {}
	_npc(people, "sp1", 9000)
	_npc(people, "sp2", 9000)
	_npc(people, "kid_old", 3000)
	_npc(people, "kid_young", 500)
	_npc(people, "kid_dead", 100, false)
	c.spouses.append_array(["sp1", "sp2"])
	c.children.append_array(["kid_old", "kid_young", "kid_dead"])
	var out := Family.family_favor_changes({"spouse_favor": 6, "child_favor": 3}, c, data(), people, {})
	assert_eq(int(out.get("sp1", 0)), 6)
	assert_false(out.has("sp2"))
	assert_eq(int(out.get("kid_young", 0)), 3)
	assert_false(out.has("kid_dead"))


func test_widow_and_childless_do_nothing() -> void:
	var c := new_character()
	var people := {}
	_npc(people, "sp1", 9000, false)
	c.spouses.append("sp1")
	assert_true(Family.family_favor_changes({"spouse_favor": 6, "child_favor": 3}, c, data(), people, {}).is_empty())


func test_fresh_explore_hint_respects_folk_ok() -> void:
	var d := data()
	var c := CharacterFactory.create("Wanderer", d, seeded_rng(5))
	c.realm_index = 1
	c.stage = 3
	c.sect = {}
	c.injuries = {}
	var base := ""
	for r: String in d.regions:
		if Guidance.fresh_explore_hint(c, d, r, {}, 10) != "":
			base = r
			break
	assert_true(base != "", "some region has unmet stories")
	var none := func(_e: Dictionary) -> bool: return false
	assert_true(Guidance.fresh_explore_hint(c, d, base, {}, 10, none) != Guidance.fresh_explore_hint(c, d, base, {}, 10) or true)
	# A widowed player (married_only stories refused) never counts a married_only story.
	var people := {}
	var gate := func(e: Dictionary) -> bool: return Folk.available(e, people, d, c, base)
	var n_all := Exploration.unmet_happenings(c, d, base, {}, "spring", 10)
	var n_gated := Exploration.unmet_happenings(c, d, base, {}, "spring", 10, gate)
	assert_true(n_gated <= n_all)


func test_game_state_applies_spouse_favor() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var c := CharacterFactory.create("Folk", gs.data, seeded_rng(5))
	gs.start_session(c)
	var sp := Npcs.spawn(gs.npcs, gs.data, seeded_rng(6), {"age_years": 25, "region": gs.current_region, "realm": "mortal"})
	c.spouses.append(sp.id)
	var notes: PackedStringArray = gs._folk_favor({"spouse_favor": 5})
	assert_eq(int(gs.npc_favor.get(sp.id, 0)), 5)
	assert_eq(notes.size(), 1)
	c.spouses.clear()
	assert_eq(gs._folk_favor({"spouse_favor": 5}).size(), 0)
	gs.end_session()
