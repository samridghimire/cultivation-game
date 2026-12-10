extends SceneTree
## PERF-039: ms per `Guidance.hints` call for a Qi Refining 5 character with 400 stones in each of the first six regions.
## tools/godot.sh --headless --path . -s res://tests/sim/hint_cost.gd [-- --calls=200]
## PERF-042: `-- --cold` times every Guidance `*_hint`/`*_line`/`fair_fights` builder cold (memos cleared), per region, for QR5 and a Foundation sect member.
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
	if OS.get_cmdline_user_args().has("--cold"):
		_cold(gs, rng)
		return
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


## PERF-042: inclusive cold ms per builder. Arguments are bound by parameter name via script reflection; builders with
## other required parameters are listed as skipped.
func _cold(gs: Node, rng: RandomNumberGenerator) -> void:
	var c: CharacterData = gs.player
	c.inventory["spirit_stone"] = 400
	var builders: Array[Dictionary] = []
	var gscript: GDScript = Guidance
	for m: Dictionary in gscript.get_script_method_list():
		var n := String(m["name"])
		if n.begins_with("_") and not n.ends_with("_hint") and not n.ends_with("_line"):
			continue
		if not (n.ends_with("_hint") or n.ends_with("_line") or n == "fair_fights" or n.ends_with("_hint_rich")):
			continue
		builders.append(m)
	var ids: Array = gs.data.regions.keys()
	ids.sort()
	var cases: Array[Dictionary] = []
	for id: String in ids.slice(0, 6):
		cases.append({"label": id + " QR5", "region": id, "foundation": false})
	cases.append({"label": "qingshi_village Foundation sect", "region": "qingshi_village", "foundation": true})
	for k: Dictionary in cases:
		var ch: CharacterData = gs.player
		ch.realm_index = 2 if k["foundation"] else 1
		ch.stage = 5
		if k["foundation"]:
			var sect_ids: Array = gs.data.sects.keys()
			sect_ids.sort()
			if not sect_ids.is_empty():
				ch.sect = {"id": String(sect_ids[0]), "rank": 1, "contribution": 100, "spent": 0, "month_earned": 0, "reported": true}
		var flags := {"_today": 40, "_season": "Spring"}
		var times: Array[Array] = []
		var skipped := PackedStringArray()
		for m: Dictionary in builders:
			var params: Array = m["args"]
			var nreq := params.size() - (m["default_args"] as Array).size()
			var args: Array = []
			var ok := true
			for i in params.size():
				var pn := String((params[i] as Dictionary)["name"])
				var v: Variant
				match pn:
					"c": v = ch
					"data": v = gs.data
					"region_id", "region": v = k["region"]
					"flags": v = flags
					"today": v = 40
					"people", "favor": v = {}
					"density": v = 1.0
					_:
						if i < nreq:
							ok = false
						v = null
				if not ok:
					break
				if i >= nreq and v == null:
					break
				args.append(v)
			if not ok:
				skipped.append(String(m["name"]))
				continue
			Guidance.clear_memos()
			Combat._chance_cache.clear()
			var t0 := Time.get_ticks_usec()
			gscript.callv(String(m["name"]), args)
			times.append([String(m["name"]), float(Time.get_ticks_usec() - t0) / 1000.0])
		times.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
		print("== %s (%d builders timed, %d skipped)" % [k["label"], times.size(), skipped.size()])
		for i in mini(12, times.size()):
			print("  %-34s %8.3f ms" % [times[i][0], times[i][1]])
