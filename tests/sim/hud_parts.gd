extends SceneTree
## PERF-036: which HUD part costs what? Times each eagerly built part of the HUD (median of N builds) and the first open()
## of the lazily built journal, map and calendar screens.
## tools/godot.sh --headless --path . -s res://tests/sim/hud_parts.gd [-- --runs=7]

var frames := 0


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 3:
		_run()
		quit()
	return false


func _ms(t0: int) -> float:
	return float(Time.get_ticks_usec() - t0) / 1000.0


func _median(a: Array[float]) -> float:
	var b := a.duplicate()
	b.sort()
	return b[b.size() / 2]


func _time(label: String, maker: Callable, runs: int) -> void:
	var xs: Array[float] = []
	for i in runs:
		var t0 := Time.get_ticks_usec()
		var n: Node = maker.call()
		root.add_child(n)
		xs.append(_ms(t0))
		root.remove_child(n)
		n.free()
	print("%-22s %7.2f ms" % [label, _median(xs)])


func _run() -> void:
	var gs: Node = root.get_node("GameState")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	gs.start_session(load("res://src/core/systems/character_factory.gd").create("Lin Feng", gs.data, rng, "male"))
	var runs := 7
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--runs="):
			runs = maxi(1, int(arg.substr(7)))
	print("== eager HUD parts (build + add_child, median of %d) ==" % runs)
	_time("whole HUD", func() -> Node: return load("res://src/ui/hud.tscn").instantiate(), runs)
	_time("ChoiceMenu", func() -> Node: return load("res://src/ui/choice_menu.gd").new(), runs)
	_time("ThreatPrompt", func() -> Node: return load("res://src/ui/threat_prompt.gd").new(), runs)
	_time("QuarrelWindow", func() -> Node: return load("res://src/ui/quarrel_window.gd").new(), runs)
	_time("CastBar", func() -> Node: return load("res://src/ui/cast_bar.gd").new(), runs)
	_time("Banner", func() -> Node: return load("res://src/ui/banner.gd").new(), runs)
	_time("DigestCard", func() -> Node: return load("res://src/ui/digest_card.gd").new(), runs)
	_time("SaveToast", func() -> Node: return load("res://src/ui/save_toast.gd").new(), runs)
	_time("TimeSkipOverlay", func() -> Node: return load("res://src/ui/time_skip_overlay.gd").new(), runs)
	_time("GiftLeftCard", func() -> Node: return load("res://src/ui/gift_left_card.gd").new(), runs)
	_time("SwornOath", func() -> Node: return load("res://src/ui/sworn_oath.gd").new(), runs)
	print("== HUD status panel (PERF-038; _build_status_panel only, median of %d) ==" % runs)
	var xs: Array[float] = []
	for i in runs:
		var h: Node = load("res://src/ui/hud.gd").new()
		root.add_child(h)
		var t0 := Time.get_ticks_usec()
		h.call("_build_status_panel")
		xs.append(_ms(t0))
		root.remove_child(h)
		h.free()
	print("%-22s %7.2f ms" % ["status panel", _median(xs)])
	print("== first open() of lazy screens (ms; > 50 = hitch) ==")
	_time("JournalScreen", func() -> Node: return _opened(load("res://src/ui/journal_screen.gd").new()), 1)
	_time("WorldMapScreen", func() -> Node: return _opened(load("res://src/ui/world_map_screen.gd").new()), 1)
	_time("CalendarScreen", func() -> Node: return _opened(load("res://src/ui/calendar_screen.gd").new()), 1)


func _opened(n: Control) -> Control:
	root.add_child(n)
	n.open()
	root.remove_child(n)
	return n
