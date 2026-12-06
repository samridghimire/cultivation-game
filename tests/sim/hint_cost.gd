extends SceneTree
## PERF-039: ms per `Guidance.hints` call for a Qi Refining 5 character with 400 stones in each of the first six regions.
## tools/godot.sh --headless --path . -s res://tests/sim/hint_cost.gd [-- --calls=200]
## Writes no saves.

var started := false
var frames := 0


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 3 and not started:
		started = true
		_run()
		quit()
	return false


func _run() -> void:
	var gs: Node = root.get_node("GameState")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, rng, "male"))
	var calls := 200
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--calls="):
			calls = maxi(1, int(arg.substr(8)))
	var c: CharacterData = gs.player
	c.realm_index = 1
	c.stage = 5
	c.inventory["spirit_stone"] = 400
	var ids: Array = gs.data.regions.keys()
	ids.sort()
	for id: String in ids.slice(0, 6):
		# PERF-040: the first call misses the card builders' memos (the cost after a day, a purchase or a move); the rest hit.
		var t0 := Time.get_ticks_usec()
		Guidance.hints(c, gs.data, 1.0, 5, {}, {"_today": 40, "_season": "Spring"}, id, 40)
		var cold := float(Time.get_ticks_usec() - t0) / 1000.0
		t0 = Time.get_ticks_usec()
		for i in calls:
			Guidance.hints(c, gs.data, 1.0, 5, {}, {"_today": 40, "_season": "Spring"}, id, 40)
		print("%-26s cold %.3f ms, repeat %.3f ms/call" % [id, cold, float(Time.get_ticks_usec() - t0) / 1000.0 / calls])
