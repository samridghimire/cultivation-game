extends TestCase
## SIM-338: the `npc_favor` effects key (favor with named villagers from data/npcs.json).


func _npc(people: Dictionary, id: String, alive: bool = true) -> void:
	var n := CharacterData.new()
	n.id = id
	n.name = id
	n.alive = alive
	people[id] = n


func test_helper_skips_dead_and_unknown() -> void:
	var people := {}
	_npc(people, "elder_mo")
	_npc(people, "hunter_ma", false)
	var out := Folk.named_favor_changes({"npc_favor": {"elder_mo": 4, "hunter_ma": 3, "ghost": 2}}, people)
	assert_eq(out.size(), 1)
	assert_eq(int(out["elder_mo"]), 4)
	assert_true(Folk.named_favor_changes({"qi": 3}, people).is_empty())


func _errors_with(value: Variant) -> PackedStringArray:
	var d := data()
	var key := String(d.encounters.keys()[0])
	var saved: Variant = d.encounters[key].get("effects", {}).duplicate(true)
	d.encounters[key]["effects"] = {"npc_favor": value}
	var errs := Folk.validate(d)
	d.encounters[key]["effects"] = saved
	return errs


func _mentions(errs: PackedStringArray) -> bool:
	for e in errs:
		if e.contains("npc_favor"):
			return true
	return false


func test_validator() -> void:
	assert_false(_mentions(_errors_with({"elder_mo": 4})))
	assert_true(_mentions(_errors_with({"nobody_here": 4})), "unknown id")
	assert_true(_mentions(_errors_with({"elder_mo": 0})), "zero")
	assert_true(_mentions(_errors_with({"elder_mo": 25})), "out of range")
	assert_true(_mentions(_errors_with(5)), "not a dict")


func test_game_state_applies_npc_favor() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var c := CharacterFactory.create("Folk", gs.data, seeded_rng(5))
	gs.start_session(c)
	assert_true(gs.npcs.has("elder_mo"), "named npcs are live")
	var before := int(gs.npc_favor.get("elder_mo", 0))
	var notes: PackedStringArray = gs._folk_favor({"npc_favor": {"elder_mo": 4}})
	assert_eq(int(gs.npc_favor["elder_mo"]), before + 4)
	assert_eq(notes.size(), 1)
	assert_true(notes[0].contains("thinks better of you"))
	gs.end_session()
