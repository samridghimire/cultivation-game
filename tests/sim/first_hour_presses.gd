extends SceneTree
## SIM-017: the first hour measured in menu presses. The hints player (tests/sim/first_hour.gd) counts the presses of every
## action it takes (PRESS_COST: open + choose + confirm, plus travel); this prints, per milestone, the median and worst of N
## seeds for presses and in-game days. A milestone held at day 0 counts as 0. "never" = not reached in the run.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/first_hour_presses.gd -- [seeds] [months] [--trace=<seed>] [--empty-stretches] [--rogue] [--stones] [--week-trace] [--foundation-snapshot] [--practise] [--body-art] [--pelts] [--season-hunt]
## SIM-200: --practise makes the hints player follow the practise hint (FirstHour.practise_hint); --body-art makes it learn a body art
## (FirstHour.body_art). With either flag the SNAP line also shows the main method, its qi rate and the days spent practising.
## SIM-023: --start=<region_id> plays from that region; --starts=a,b,c prints one table per start (the baseline's "first hour in every start").
## SIM-316: `--trace=<seed> --week-trace` runs just that seed and prints every week (seed 6's heavy mission/fight time is its Rank 2 goal, not a loop).
## (--trace: one seed, each week's top 4 hint lines and the action taken until its first win, first technique and first friend; every run prints each seed's first_win day.)

const FirstHour := preload("res://tests/sim/first_hour.gd")
const CombatBalance := preload("res://tests/sim/combat_balance.gd")


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var seeds := int(args[0]) if args.size() > 0 and not args[0].begins_with("--") else 10
	var months := int(args[1]) if args.size() > 1 and not args[1].begins_with("--") else 12
	var gs: Node = root.get_node("GameState")
	var clock: Node = root.get_node("GameClock")
	FirstHour.hints_policy = not args.has("--curious")  # SIM-345: --curious runs the curious newcomer instead of the hints player
	FirstHour.friend_extras = not args.has("--no-friend-extras")  # SIM-297
	FirstHour.gear_probe = args.has("--gear-probe")  # SIM-286
	var trace_seed := -1
	var starts: Array = [""]
	FirstHour.empty_stretches = args.has("--empty-stretches")  # SIM-106
	FirstHour.record_weeks = args.has("--week-trace")  # SIM-162: print every week (day, region, act, card line, top hint)
	FirstHour.injury_report = args.has("--foundation-snapshot")  # SIM-209: SNAP_ROAD counts the injuries per seed
	FirstHour.contest_trace = args.has("--contest-trace")  # SIM-228: per-contest round odds and result
	FirstHour.practise_hint = args.has("--practise")  # SIM-200
	FirstHour.body_art = args.has("--body-art")  # SIM-200
	FirstHour.season_hunt = args.has("--season-hunt")  # SIM-202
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
		if a.begins_with("--friend-trace="):  # SIM-297
			trace_seed = int(a.substr(15))
			FirstHour.trace_friend_all = true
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
		FirstHour.trace_first_win = trace_seed >= 0 and not FirstHour.trace_friend and not FirstHour.trace_friend_all and not FirstHour.trace_tier2
		var snap := {"done": false}
		FirstHour.practise_days = 0
		var hook := Callable()
		if OS.get_cmdline_user_args().has("--foundation-snapshot"):
			hook = func(_month: int) -> void: _foundation_hook(gs, clock, s, snap)
		var played: Dictionary = FirstHour.play(gs, clock, s, months, OS.get_cmdline_user_args().has("--curious"), hook)
		if hook.is_valid() and not snap["done"]:  # SIM-195: never reached Foundation
			var pc: CharacterData = gs.player
			print("SNAP seed %d never reached Foundation: realm %d stage %d on day %d" % [s, pc.realm_index, pc.stage, clock.total_days])
		if OS.get_cmdline_user_args().has("--pelts"):  # SIM-194: fights, injuries and stones at the end of the run, to compare two commits
			var pc2: CharacterData = gs.player
			var stones_by_month: Array = played.get("stones", [])
			print("PELTS seed %d: alive %s, fights won %d lost %d fled %d, injuries %d, stones %d, pelts held %d" % [s, pc2.alive, int(played.get("fights_won", 0)), int(played.get("fights_lost", 0)), int(played.get("fights_fled", 0)), int(played.get("injuries", 0)), int(stones_by_month[-1]) if not stones_by_month.is_empty() else -1, _pelt_count(pc2)])
		if OS.get_cmdline_user_args().has("--stones"):  # SIM-157: stones held at each month's end, to read a monthly income
			print("seed %d stones by month: %s" % [s, played.get("stones", [])])
		if OS.get_cmdline_user_args().has("--foe-table"):  # SIM-345: wins per foe id, per quarter, from the monthly wins_by_foe snapshots
			_print_foe_table(s, played.get("foe_wins", []))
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


## SIM-194: pelts and hides held (items whose id contains "pelt" or "hide").
func _pelt_count(c: CharacterData) -> int:
	var n := 0
	for id: String in c.inventory:
		if id.contains("pelt") or id.contains("hide"):
			n += c.item_count(id)
	return n


## SIM-195: --foundation-snapshot. When the hints player first reaches Foundation Establishment, prints one SNAP line (day, sect, gear,
## arts, attributes, derived stats, stones, win chance against every Foundation bounty foe and the roadside rogue), then the same for
## Balance.typical_player and one-part-at-a-time swaps (gear only, arts only, attributes only), and ends the seed (the character is
## marked dead so the sim stops at the month's end).
func _foundation_hook(gs: Node, clock: Node, s: int, snap: Dictionary) -> void:
	var c: CharacterData = gs.player
	var data: GameData = gs.data
	var fe := -1
	for i in data.realms.size():
		if (data.realms[i] as RealmDef).id == "foundation_establishment":
			fe = i
	if snap["done"] or fe < 0 or c.realm_index < fe:
		return
	snap["done"] = true
	var foes: Array[String] = []
	for b: Dictionary in data.bounties.values():
		var e: Dictionary = data.enemies.get(String(b["enemy"]), {})
		if String(b.get("min_realm", "")) == "foundation_establishment" and not foes.has(String(b["enemy"])) and not e.is_empty():
			foes.append(String(b["enemy"]))
	if not foes.has("roadside_rogue_cultivator"):
		foes.append("roadside_rogue_cultivator")
	var mm := Techniques.main_method(c, data)
	var mm_line := "" if not (OS.get_cmdline_user_args().has("--practise") or OS.get_cmdline_user_args().has("--body-art")) else " method %s rate %.2f practise_days %d" % [mm, Techniques.method_rate_of(c, data, mm), FirstHour.practise_days]
	print("SNAP seed %d day %d sect %s stage %d stones %d%s" % [s, clock.total_days, "rogue" if c.is_rogue() else String(c.sect.get("id", "")), c.stage, c.item_count("spirit_stone"), mm_line])
	# SIM-203: the sect treasury's method offer (and the sect rank / contribution that gate it) at Foundation.
	var offer := Guidance.sect_method_offer(c, data)
	var offer_txt := "none" if offer.is_empty() else "%s rate %.2f cost %d held %s" % [offer["tech_id"], float(offer["rate"]), int(offer["cost"]), str(offer.get("held", false))]
	# SIM-209: deaths (artifact respawns), injuries taken and the armour worn on the way to Foundation.
	var inj_n := 0
	for e: Dictionary in FirstHour.injury_log:
		if int(e["seed"]) == s:
			inj_n += 1
	print("SNAP_ROAD seed %d armor %s deaths %d injuries %d fights_lost %d" % [s, String(c.equipment.get("armor", "-")), LifeStats.get_stat(c, "respawns"), inj_n, LifeStats.get_stat(c, "fights_lost")])
	# SIM-210: why rank 0 at Foundation: lifetime contribution (the balance line above is net of shop spending), missions, the contest.
	if not c.is_rogue():
		var nr := Sects.next_rank(c, data)
		var rk: Dictionary = (data.sects[c.sect["id"]] as SectDef).ranks[nr] if nr >= 0 and nr < (data.sects[c.sect["id"]] as SectDef).ranks.size() else {}
		print("SNAP_RANK seed %d rank %d lifetime_contribution %d missions %d contest_wins %d contest_rounds %d contest_odds %.0f next_needs contribution %d by_contest %s need \"%s\"" % [s, int(c.sect["rank"]), int(c.sect.get("contribution", 0)), LifeStats.get_stat(c, "missions_done"), LifeStats.get_stat(c, "contest_wins"), LifeStats.get_stat(c, "contest_rounds_won"), Guidance.contest_odds(c, data, clock.total_days, gs.npcs) * 100.0, int(rk.get("contribution", 0)), str(bool(rk.get("by_contest", false))), Sects.contest_need(c, data, clock.total_days)])
	print("SNAP_METHOD seed %d main %s rate %.2f rank %d contribution %d offer %s" % [s, mm, Techniques.method_rate_of(c, data, mm), -1 if c.is_rogue() else int(c.sect["rank"]), 0 if c.is_rogue() else Sects.contribution_balance(c), offer_txt])
	_snap_line("played", c, data, foes)
	var typ := CombatBalance.typical_player(data, fe, c.stage)
	_snap_line("typical", typ, data, foes)
	var gear := CharacterData.from_dict(c.to_dict())
	gear.equipment = typ.equipment.duplicate()
	_snap_line("played+typ gear", gear, data, foes)
	var arts := CharacterData.from_dict(c.to_dict())
	arts.techniques = typ.techniques.duplicate(true)
	_snap_line("played+typ arts", arts, data, foes)
	var attrs := CharacterData.from_dict(c.to_dict())
	attrs.attributes = typ.attributes.duplicate()
	_snap_line("played+typ attrs", attrs, data, foes)
	c.alive = false


func _snap_line(label: String, c: CharacterData, data: GameData, foes: Array[String]) -> void:
	var st := Combat.stats(c, data)
	var asum := 0
	for k in c.attributes:
		asum += int(c.attributes[k])
	var arts: Array[String] = []
	for t in c.techniques:
		arts.append("%s:%d" % [t, int((c.techniques[t] as Dictionary).get("level", 1))])
	var odds: Array[String] = []
	for f in foes:
		odds.append("%s %d" % [f, roundi(Combat.win_chance(c, data, data.enemies[f]) * 100.0)])
	print("SNAP   %-18s attrs %d hp %d atk %d def %d | gear %s/%s | arts %s | odds %s" % [label, asum, st["max_hp"], st["attack"], st["defense"], c.equipment.get("weapon", "-"), c.equipment.get("armor", "-"), ",".join(arts), "; ".join(odds)])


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


## SIM-345: "seed N foe wins: Q1 wild_boar 5, ... | Q2 ..." from the cumulative per-month wins_by_foe snapshots.
static func _print_foe_table(seed_value: int, snaps: Array) -> void:
	var parts: Array[String] = []
	var prev := {}
	for q in range(0, snaps.size(), 3):
		var last: Dictionary = snaps[mini(q + 2, snaps.size() - 1)]
		var row: Array[String] = []
		var ids: Array = last.keys()
		ids.sort()
		for id in ids:
			var n := int(last[id]) - int(prev.get(id, 0))
			if n > 0:
				row.append("%s %d" % [id, n])
		parts.append("Q%d %s" % [q / 3 + 1, ", ".join(row) if not row.is_empty() else "-"])
		prev = last
	print("seed %d foe wins: %s" % [seed_value, " | ".join(parts)])
