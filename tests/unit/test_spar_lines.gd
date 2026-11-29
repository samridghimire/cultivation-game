extends TestCase
## C-440: friends speak a line about the bout after a spar.


func _start() -> Node:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var p := new_character()
	p.realm_index = 3
	p.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	gs.start_session(p)
	return gs


func _spar(gs: Node, id: String) -> Array:
	var seen: Array = []
	var cb := func(text: String, _cat: String = "") -> void: seen.append(text)
	EventBus.message_posted.connect(cb)
	gs.spar_with(id)
	EventBus.message_posted.disconnect(cb)
	return seen


func _add_friend(gs: Node, id: String) -> void:
	var npc := CharacterFactory.create("Sparring Friend", gs.data, seeded_rng(9))
	npc.id = id
	npc.age_days = 30 * Calendar.DAYS_PER_YEAR
	npc.realm_index = 4
	gs.npcs[id] = npc
	gs.npc_favor[id] = 15


func test_friend_with_spar_lines_speaks() -> void:
	var gs := _start()
	_add_friend(gs, "xiao_ling")
	assert_true(gs.data.npcs["xiao_ling"].has("spar_lines"))
	var seen := _spar(gs, "xiao_ling")
	var hit := false
	for t in seen:
		for l in gs.data.npcs["xiao_ling"]["spar_lines"]:
			if String(t) == String(l).replace("{player}", gs.player.name):
				hit = true
	assert_true(hit, "one of Xiao Ling's spar lines was posted: %s" % str(seen))
	gs.end_session()


func test_friend_without_spar_lines_is_silent() -> void:
	var gs := _start()
	_add_friend(gs, "friend")
	var seen := _spar(gs, "friend")
	for t in seen:
		for npc_id: String in gs.data.npcs:
			for l in gs.data.npcs[npc_id].get("spar_lines", []):
				assert_true(String(t) != String(l).replace("{player}", gs.player.name), "no spoken line: %s" % t)
	gs.end_session()


func test_spar_line_pick_and_validation() -> void:
	var d := data()
	var def: Dictionary = d.npcs["hunter_ma"]
	var a := Folk.spar_line(def, 10, "Han")
	assert_true(a != "" and not a.contains("{"), a)
	assert_eq(a, Folk.spar_line(def, 10, "Han"), "stable pick")
	assert_eq(Folk.spar_line({"id": "x"}, 10, "Han"), "", "no lines, no pick")
	var old: Array = def["spar_lines"]
	def["spar_lines"] = ["a", "b", "c"]
	d.load_errors.clear()
	d._validate()
	assert_true("\n".join(d.load_errors).contains("'hunter_ma' spar_lines needs 1-2"), "\n".join(d.load_errors))
	def["spar_lines"] = ["x".repeat(141)]
	d.load_errors.clear()
	d._validate()
	assert_true("\n".join(d.load_errors).contains("'hunter_ma' spar_lines entries"), "\n".join(d.load_errors))
	def["spar_lines"] = old
