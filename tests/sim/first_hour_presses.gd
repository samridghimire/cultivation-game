extends SceneTree
## SIM-017: the first hour measured in menu presses. The hints player (tests/sim/first_hour.gd) counts the presses of every
## action it takes (PRESS_COST: open + choose + confirm, plus travel); this prints, per milestone, the median and worst of N
## seeds for presses and in-game days. A milestone held at day 0 counts as 0. "never" = not reached in the run.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/first_hour_presses.gd -- [seeds] [months] [--trace=<seed>] [--empty-stretches] [--rogue] [--stones] [--week-trace]
## SIM-023: --start=<region_id> plays from that region; --starts=a,b,c prints one table per start (the baseline's "first hour in every start").
## (--trace: one seed, each week's top 4 hint lines and the action taken until its first win, first technique and first friend; every run prints each seed's first_win day.)

const FirstHour := preload("res://tests/sim/first_hour.gd")


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var seeds := int(args[0]) if args.size() > 0 and not args[0].begins_with("--") else 10
	var months := int(args[1]) if args.size() > 1 and not args[1].begins_with("--") else 12
	var gs: Node = root.get_node("GameState")
	var clock: Node = root.get_node("GameClock")
	FirstHour.hints_policy = true
	var trace_seed := -1
	var starts: Array = [""]
	FirstHour.empty_stretches = args.has("--empty-stretches")  # SIM-106
	FirstHour.record_weeks = args.has("--week-trace")  # SIM-162: print every week (day, region, act, card line, top hint)
	FirstHour.stay_rogue = args.has("--rogue")  # SIM-118: the hints player never joins a sect
	for a in args:
		if a.begins_with("--days="):
			var win := a.substr(7).split("-")
			stretch_from = int(win[0])
			stretch_to = int(win[1])
		if a.begins_with("--trace="):
			trace_seed = int(a.substr(8))
		if a.begins_with("--trace-friend="):
			trace_seed = int(a.substr(15))
			FirstHour.trace_friend = true
		if a.begins_with("--trace-tier2="):
			trace_seed = int(a.substr(14))
			FirstHour.trace_tier2 = true
		if a.begins_with("--starts="):
			starts = Array(a.substr(9).split(","))
		FirstHour.parse_start_arg(a)
	for st in starts:
		if st != "":
			FirstHour.start_region = st
		_measure(gs, clock, seeds, months, trace_seed)
	quit(0)


func _measure(gs: Node, clock: Node, seeds: int, months: int, trace_seed: int) -> void:
	var presses := {}
	var days := {}
	for m in FirstHour.MILESTONES:
		presses[m] = []
		days[m] = []
	for s in range(1, seeds + 1):
		FirstHour.hints_log = {"acted": {}, "idle_weeks": 0, "weeks": 0, "unmatched": {}}
		var start_day: int = clock.total_days
		if trace_seed >= 0 and s != trace_seed:
			continue
		FirstHour.trace_first_win = trace_seed >= 0 and not FirstHour.trace_friend and not FirstHour.trace_tier2
		var played: Dictionary = FirstHour.play(gs, clock, s, months)
		if OS.get_cmdline_user_args().has("--stones"):  # SIM-157: stones held at each month's end, to read a monthly income
			print("seed %d stones by month: %s" % [s, played.get("stones", [])])
		if OS.get_cmdline_user_args().has("--contribution"):  # SIM-163: contribution held at each month's end, and what the card's claim line took
			print("seed %d contribution by month: %s" % [s, played.get("contribution", [])])
			print("seed %d treasury claims: %s" % [s, FirstHour.treasury_claims])
		FirstHour.treasury_claims = []
		var first: Dictionary = FirstHour.press_log["first"]
		if first.has("first_win"):
			var fw := int(first["first_win"]["day"])
			print("seed %d first_win day %d" % [s, fw - start_day if start_day <= fw else fw])
		if first.has("first_stage"):  # SIM-099: per-seed first stage day, to find the slow seeds
			print("seed %d first_stage day %d" % [s, int(first["first_stage"]["day"]) - start_day if start_day <= int(first["first_stage"]["day"]) else int(first["first_stage"]["day"])])
		var t2 := "never"  # SIM-102: per-seed day of the first tier-2 friend, to find the late seeds
		if first.has("friend_tier2"):
			t2 = str(int(first["friend_tier2"]["day"]) - start_day if start_day <= int(first["friend_tier2"]["day"]) else int(first["friend_tier2"]["day"]))
		print("seed %d friend_tier2 day %s" % [s, t2])
		for m in FirstHour.MILESTONES:
			if first.has(m):
				presses[m].append(int(first[m]["presses"]))
				days[m].append(int(first[m]["day"]) - start_day if start_day <= int(first[m]["day"]) else int(first[m]["day"]))
		if FirstHour.record_weeks:
			for w: Dictionary in FirstHour.week_trace:
				print("      wk d%d %s: %s | %s | top %s" % [int(w["day"]), w.get("region", "?"), w["acted"], String(w.get("line", "")).substr(0, 70), str(w.get("top", "")).substr(0, 160)])
			FirstHour.week_trace.clear()
		if FirstHour.empty_stretches:
			_print_stretches(s)
		if FirstHour.empty_stretches:  # SIM-118, SIM-127, SIM-132 (every joiner): what the card said on the weeks the player had nothing to do
			for k: String in FirstHour.hints_log.get("idle_lists", {}):
				print("seed %d idle card x%d: %s" % [s, int(FirstHour.hints_log["idle_lists"][k]), k.substr(0, 400)])
		gs.end_session()
	print("first hour in presses (hints player, seeds 1-%d, %d months%s)" % [seeds, months, (", start " + FirstHour.start_region) if FirstHour.start_region != "" else ""])
	print("  %-20s %7s %14s %14s %14s %14s" % ["milestone", "reached", "presses med", "presses worst", "days med", "days worst"])
	for m in FirstHour.MILESTONES:
		var p: Array = presses[m]
		var d: Array = days[m]
		p.sort()
		d.sort()
		var reached := "%d/%d" % [p.size(), seeds]
		if p.is_empty():
			print("  %-20s %7s %14s %14s %14s %14s" % [m, reached, "never", "-", "never", "-"])
		else:
			print("  %-20s %7s %14d %14d %14d %14d" % [m, reached, p[p.size() / 2], p[-1], d[d.size() / 2], d[-1]])


## SIM-106/SIM-128: per seed, every stretch of 7+ days (days 1-90, or --days=A-B) with nothing new, and what the hints player did in it.
var stretch_from := 0
var stretch_to := 90


func _print_stretches(s: int) -> void:
	var rows: Array[Dictionary] = []
	var base := -1
	for r in FirstHour.empty_log:
		if base < 0:
			base = int(r["day"])
		var rel := int(r["day"]) - base
		if rel > stretch_to:
			break
		if rel < stretch_from:
			continue
		rows.append({"day": rel, "novel": r["novel"], "acted": r["acted"], "line": r["line"]})
	for st in FirstHour.empty_stretch_rows(rows):
		var acts: Array[String] = []
		for k in st["acts"]:
			acts.append("%s x%d" % [k, st["acts"][k]])
		var best := ""
		var best_n := 0
		for k in st["lines"]:
			if int(st["lines"][k]) > best_n:
				best_n = int(st["lines"][k])
				best = String(k)
		print("seed %d empty days %d-%d (%d): %s | line: %s" % [s, st["from"], st["to"], st["days"], ", ".join(acts), best])
	FirstHour.empty_log.clear()
	FirstHour._novelty_prev = {}
