extends SceneTree
## SIM-275: does a mortal who rushes a high-density mountain on day 1 get ahead? Runs the hints player (first_hour.gd) for D days
## starting in each region (default qingshi_village vs the --regions list) and prints, per region, the medians over seeds of:
## day of Qi Refining 1 (the first stage past mortal), day of Foundation, deaths and injuries, first technique day,
## spirit stones at the end. The start is a teleport on day 0 (FirstHour.start_region): the walk itself is a few days, so
## the table is a slight upper bound for the rusher.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/rush_mountain.gd -- [seeds] [days] [--regions=a,b,c]

const FirstHour := preload("res://tests/sim/first_hour.gd")


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


static func _median(values: Array) -> float:
	if values.is_empty():
		return -1.0
	var v := values.duplicate()
	v.sort()
	return float(v[v.size() / 2])


func _run() -> void:
	var seeds := 10
	var days := 365
	var regions: Array[String] = ["qingshi_village", "azure_peak", "myriad_peaks_ridge"]
	var pos := 0
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--regions="):
			regions.clear()
			for r in a.substr(10).split(","):
				regions.append(r)
		elif not a.begins_with("--"):
			if pos == 0:
				seeds = int(a)
			else:
				days = int(a)
			pos += 1
	var gs: Node = root.get_node("GameState")
	var clock: Node = root.get_node("GameClock")
	FirstHour.hints_policy = true
	print("Rush the mountain (hints player, seeds 1-%d, %d days)" % [seeds, days])
	print("region | day QR1 | day Foundation (never = -1) | Foundation by end | deaths | injuries | first technique day | stones at end (medians; counts over seeds)")
	for region in regions:
		FirstHour.start_region = "" if region == "qingshi_village" else region
		var qr1: Array = []
		var found: Array = []
		var tech: Array = []
		var stones: Array = []
		var injuries: Array = []
		var deaths := 0
		var reached := 0
		for s in range(1, seeds + 1):
			var rec := {"day0": -1, "qr1": -1, "found": -1, "tech": -1, "lives0": 0, "dead": false, "stones": 0, "injuries": 0, "lives": 0}
			var on_days := func(_n: int) -> void:
				var c: CharacterData = gs.player
				if c == null:
					return
				var today: int = clock.total_days
				if rec["day0"] < 0:
					rec["day0"] = today - _n
					rec["lives0"] = c.artifact_lives
				var rel: int = today - int(rec["day0"])
				if rel > days:
					return
				rec["dead"] = not c.alive
				rec["stones"] = c.item_count("spirit_stone")  # the last value inside the day window
				rec["injuries"] = c.injuries.size()
				rec["lives"] = c.artifact_lives
				if rec["qr1"] < 0 and c.realm_index >= 1:
					rec["qr1"] = rel
				if rec["found"] < 0 and c.realm_index >= 2:
					rec["found"] = rel
				if rec["tech"] < 0 and not c.techniques.is_empty():
					rec["tech"] = rel
			clock.days_advanced.connect(on_days)
			FirstHour.play(gs, clock, s, days / 20, false)  # a sim month is 30-60 clock days; the window above cuts at `days`
			clock.days_advanced.disconnect(on_days)
			if rec["qr1"] >= 0:
				qr1.append(rec["qr1"])
			if rec["found"] >= 0:
				found.append(rec["found"])
				reached += 1
			if rec["tech"] >= 0:
				tech.append(rec["tech"])
			stones.append(rec["stones"])
			injuries.append(rec["injuries"])
			deaths += (int(rec["lives0"]) - int(rec["lives"])) + (1 if rec["dead"] else 0)
			gs.end_session()
		print("%s | QR1 %.0f (%d/%d) | Foundation %.0f (%d/%d) | deaths %d | injuries %.1f | first technique %.0f (%d/%d) | stones %.0f" % [region, _median(qr1), qr1.size(), seeds, _median(found), reached, seeds, deaths, _median(injuries), _median(tech), tech.size(), seeds, _median(stones)])
	FirstHour.start_region = ""
	print("")
	quit(0)
