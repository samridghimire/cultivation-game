extends SceneTree
## QA-293: a long hints-policy game saves and loads back the same. Plays the first_hour.gd hints player for N sim months
## (default 36, about 3+ years) per seed; every 6 months it saves through SaveManager, loads the slot back and compares
## to_save_dict() before and after (deep, JSON-normalised) plus the Next steps hints list. Then loads every fixture in
## tests/fixtures/saves/ and plays 30 days on each. Exit code 1 on any difference.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/simulate_long_save.gd -- [seeds=3] [months=36]

const FirstHour := preload("res://tests/sim/first_hour.gd")
const SLOT := "qa293_long"

var _diffs: Array[String] = []
var _failures := 0


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var seeds := int(args[0]) if args.size() > 0 else 3
	var months := int(args[1]) if args.size() > 1 else 36
	var gs: Node = root.get_node("GameState")
	var clock: Node = root.get_node("GameClock")
	var sm: Node = root.get_node("SaveManager")
	FirstHour.hints_policy = true
	for s in range(1, seeds + 1):
		var hook := func(month: int) -> void:
			if month % 6 != 0:
				return
			_round_trip(gs, sm, "seed %d month %d day %d" % [s, month, clock.total_days])
		FirstHour.play(gs, clock, s, months, true, hook)
		gs.end_session()
	_fixtures(gs, clock, sm)
	sm.delete_save(SLOT)
	print("Done: %d problems." % _failures)
	quit(1 if _failures > 0 else 0)


func _hints(gs: Node) -> PackedStringArray:
	return Guidance.hints(gs.player, gs.data, gs.hint_density(), 7, gs.npcs, gs.world_flags, gs.current_region, root.get_node("GameClock").total_days, gs.npc_favor, true, gs.world_events)


func _round_trip(gs: Node, sm: Node, label: String) -> void:
	var before := _norm(gs.to_save_dict())
	var hints_before := _hints(gs)
	if not sm.save_game(SLOT):
		_failures += 1
		print("  %s: save_game failed" % label)
		return
	if not sm.load_game(SLOT):
		_failures += 1
		print("  %s: load_game failed" % label)
		return
	var after := _norm(gs.to_save_dict())
	_diffs.clear()
	_compare(before, after, "")
	var hints_after := _hints(gs)
	if not _diffs.is_empty():
		_failures += 1
		print("  %s: DIFFERS, first: %s" % [label, _diffs[0]])
	elif hints_before != hints_after:
		_failures += 1
		print("  %s: Next steps differ: %s -> %s" % [label, str(hints_before), str(hints_after)])
	else:
		print("  %s: ok" % label)


func _fixtures(gs: Node, clock: Node, sm: Node) -> void:
	var dir := DirAccess.open("res://tests/fixtures/saves")
	if dir == null:
		return
	for f in dir.get_files():
		if not f.ends_with(".json"):
			continue
		var text := FileAccess.get_file_as_string("res://tests/fixtures/saves/" + f)
		var payload = JSON.parse_string(text)
		if not (payload is Dictionary):
			continue
		sm.delete_save(SLOT)
		var out := FileAccess.open(sm.save_path(SLOT), FileAccess.WRITE)
		out.store_string(text)
		out.close()
		if not sm.load_game(SLOT):
			_failures += 1
			print("  fixture %s: load failed" % f)
			continue
		if not gs.player.alive:
			print("  fixture %s: loaded (dead character), skipped play" % f)
			continue
		for i in 30:
			clock.advance(1)
		print("  fixture %s: loaded and played 30 days" % f)
		gs.end_session()


func _norm(d: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(d))


func _compare(a: Variant, b: Variant, path: String) -> void:
	if not _diffs.is_empty():
		return
	if a is Dictionary and b is Dictionary:
		for k in a:
			if not b.has(k):
				_diffs.append("%s/%s missing after load" % [path, k])
				return
			_compare(a[k], b[k], "%s/%s" % [path, k])
		for k in b:
			if not a.has(k):
				_diffs.append("%s/%s appeared after load" % [path, k])
				return
	elif a is Array and b is Array:
		if a.size() != b.size():
			_diffs.append("%s size %d -> %d" % [path, a.size(), b.size()])
			return
		for i in a.size():
			_compare(a[i], b[i], "%s[%d]" % [path, i])
	elif typeof(a) != typeof(b) or a != b:
		_diffs.append("%s: %s -> %s" % [path, str(a).left(60), str(b).left(60)])
