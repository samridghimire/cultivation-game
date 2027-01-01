extends SceneTree
## SIM-028: a sect year in numbers. For each joinable start-region sect a fresh character joins on day 0 at the sect's home and
## the hints player (tests/sim/first_hour.gd, sect_report on) plays a year. Per sect and seed it prints the day the character
## reported at the hall, lectures attended, missions done, contribution earned, rank at day 120 and day 365 of the run, the months the
## monthly duty was met or short, and the stipend stones paid. A summary line per sect flags a first promotion later than
## day 120 or more than 3 duty-short months. Measures only; it changes no data.
## Days are counted from the day the character joined (a mortal cannot join before the first breakthrough, so "day 0" is that day); "reported" is days after joining.
## SIM-029: also prints, per seed, the day (after joining, checked at each month end) each SECT-035 goal row (report, lecture, mission, rank 1)
## was first seen done, or "never" with the hints player's top hint line at the end of the run.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/sect_year.gd -- [seeds] [days] [--sects=a,b,c] [--contest-odds] [--ladder-report] [--week-trace] [--no-contest] [--contest-tactics]

const FirstHour := preload("res://tests/sim/first_hour.gd")
const DEFAULT_SECTS: Array[String] = ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var seeds := int(args[0]) if args.size() > 0 and not args[0].begins_with("--") else 3
	var days := int(args[1]) if args.size() > 1 and not args[1].begins_with("--") else 730
	var sects: Array[String] = DEFAULT_SECTS.duplicate()
	for a in args:
		if a.begins_with("--sects="):
			sects.assign(a.substr(8).split(","))
	var gs: Node = root.get_node("GameState")
	var clock: Node = root.get_node("GameClock")
	var bus: Node = root.get_node("EventBus")
	FirstHour.hints_policy = true
	FirstHour.prepare_policy = not args.has("--no-prepare")  # SECT-053: --no-prepare = the old hints player
	FirstHour.sect_report = true
	FirstHour.trial_log = args.has("--trial-log")  # SIM-030: print each sect trial attempt
	var contest_odds := args.has("--contest-odds")  # SECT-043: print the contest foes' odds in the first contest month
	FirstHour.mission_report_on = args.has("--mission-report")  # SECT-041: why rank-0 missions were not taken, per sect
	var duty_report := args.has("--duty-report")  # SECT-047: months held, met and short per rank
	var ladder := args.has("--ladder-report")  # SIM-035: promotions, trial odds when contribution was ready, rank-2 months/duty, inner contests
	FirstHour.contest_tactics = args.has("--contest-tactics")  # SIM-425: best tactic before each contest bout
	FirstHour.enter_contests = not args.has("--no-contest")  # SIM-093: the hints player enters the contest by default
	var injury_rep := args.has("--injury-report")  # SIM-098: every injury taken, its cure price, the purse, the day it healed
	FirstHour.injury_report = injury_rep
	var injury_trace := args.has("--injury-trace")  # SIM-098: also print the weekly actions during each injury that lasted 60+ days
	var found_rep := args.has("--foundation-report")  # SIM-100: weeks per activity and region before/after Foundation
	var week_trace_rep := args.has("--week-trace")  # SIM-124: print every week (day, region, act, card line, top hint) up to day 400
	FirstHour.record_weeks = injury_trace or found_rep or week_trace_rep
	var month_rep := args.has("--month-report")  # SIM-101: per month at rank 1+: board, card lines, missions, away days, contribution per source
	var months := int(ceil(days / 30.0))
	for sect_id in sects:
		var def: SectDef = gs.data.sects.get(sect_id)
		if def == null:
			print("unknown sect %s" % sect_id)
			continue
		FirstHour.start_region = def.home_region
		FirstHour.join_sect_id = sect_id
		print("Sect year: %s (home %s), hints player, %d days" % [sect_id, def.home_region, days])
		print("  %-4s %8s %9s %9s %12s %9s %9s %11s %9s %7s" % ["seed", "reported", "lectures", "missions", "contribution", "rank@120", "rank@365", "duty met/short", "stipend", "joined"])
		FirstHour.mission_report.clear()
		FirstHour.mission_other_acts.clear()
		var first_promo: Array = []
		var rank1_days: Array = []  # SIM-093
		var short_months: Array = []
		for s in range(1, seeds + 1):
			FirstHour.sect_log.clear()
			var rec := {"start": -1, "reported": -1, "promos": [], "stipend": 0}
			var on_report := func(_id: String, _items: Dictionary) -> void:
				if rec["reported"] < 0:
					rec["reported"] = clock.total_days
			var on_promo := func(_id: String, rank: int) -> void:
				rec["promos"].append([clock.total_days, rank])
			var on_msg := func(text: String, _category: String) -> void:
				if text.begins_with("Your sect pays your monthly stipend"):
					var m := RegEx.create_from_string("(\\d+) [Ss]pirit [Ss]tone").search(text)
					if m != null:
						rec["stipend"] += int(m.get_string(1))
			bus.sect_reported.connect(on_report)
			bus.sect_promoted.connect(on_promo)
			bus.message_posted.connect(on_msg)
			var ladder_rec := {"ready": {}, "entries": [], "won": 0, "gates": {}, "bouts": []}  # SIM-035
			var contest_rec := {"days": [], "won": 0, "total": 0, "odds": []}  # SIM-093: contests entered, rounds, worst-round odds at entry
			var on_bout := func(_sid: String, info: Dictionary) -> void:
				contest_rec["total"] += 1
				if bool(info.get("won", false)):
					contest_rec["won"] += 1
				if int(info.get("round", 0)) == 1:
					contest_rec["days"].append(clock.total_days)
					contest_rec["odds"].append(roundi(Guidance.contest_odds(gs.player, gs.data, 0, gs.npcs) * 100.0))
					ladder_rec["entries"].append([clock.total_days, Sects.is_inner_contest(gs.player, gs.data)])
					ladder_rec["bouts"].append([clock.total_days, Sects.is_inner_contest(gs.player, gs.data), 0, 0])  # C-485: day, inner, rounds fought, rounds won
				if not ladder_rec["bouts"].is_empty():
					var cur: Array = ladder_rec["bouts"][-1]
					cur[2] += 1
					if bool(info.get("won", false)):
						cur[3] += 1
				if bool(info.get("won", false)):
					ladder_rec["won"] += 1
			bus.sect_contest_bout.connect(on_bout)
			var src := {"last": 0, "month": {}, "total": {}, "rank_src": {}}  # SIM-101
			var on_src := func(text: String, _category: String) -> void:
				var pc: CharacterData = gs.player
				if pc == null or pc.is_rogue():
					return
				var now := int(pc.sect.get("contribution", 0))
				var d: int = now - int(src["last"])
				src["last"] = now
				if d <= 0:
					return
				var k := _source_of(text)
				src["month"][k] = int(src["month"].get(k, 0)) + d
				src["total"][k] = int(src["total"].get(k, 0)) + d
				var rk := "r%d %s" % [int(pc.sect.get("rank", 0)), k]
				src["rank_src"][rk] = int(src["rank_src"].get(rk, 0)) + d
			if month_rep:
				bus.message_posted.connect(on_src)
			if args.has("--duty-trace"):  # SIM-104: why each duty-short month was short
				FirstHour.duty_probe_on = true
				FirstHour.duty_probe.clear()
				bus.message_posted.connect(func(text: String, _cat: String = "") -> void:
					if text.begins_with("You fell short of your sect duty"):
						print("    SHORT %s s%d day %d: %s" % [sect_id.substr(0, 6), s, clock.total_days, text.substr(0, 60)])
						for pr: Dictionary in FirstHour.duty_probe.slice(-4):
							if int(pr["day"]) >= clock.total_days - 32:
								print("        wk d%d left %d %d/%d at %s (home %d d) | %s" % [int(pr["day"]), int(pr["left"]), int(pr["progress"]), int(pr["duty"]), pr["region"], int(pr["home_days"]), pr["line"]])
					)
			var mrec := {"missions": 0, "days": 0}
			var rows: Dictionary = {}  # SIM-029: goal row index -> absolute day first seen done
			var day0: int = 0  # a new session restarts the clock at day 0
			var odds_done: Array = [false]
			var on_gate_day := func(_n: int) -> void:  # SECT-069: daily, so a promotion before the month end is still logged
				var gp: CharacterData = gs.player
				if gp == null or gp.is_rogue():
					return
				var gk := Sects.next_rank(gp, gs.data)
				if gk >= 0 and not ladder_rec["gates"].has(gk):
					var pr := GateOdds.probe(gp, gs.data)
					if not pr.is_empty():
						ladder_rec["gates"][gk] = [clock.total_days, pr["odds"], pr["realm"], pr["losses"], roundi(Sects.trial_lesson(gp, gs.data) * 100.0), pr["after"]]
			if ladder:
				clock.days_advanced.connect(on_gate_day)
			var hook := func(_month: int) -> void:
				var pc: CharacterData = gs.player
				if pc == null or pc.is_rogue():
					return
				if ladder:
					var nxt := Sects.next_rank(pc, gs.data)
					if nxt >= 0 and not ladder_rec["ready"].has(nxt) and Sects.contribution_balance(pc) >= int((gs.data.sects[pc.sect["id"]] as SectDef).ranks[nxt].get("contribution", 0)):
						var odds := -1
						if Sects.needs_trial(pc, gs.data):
							odds = roundi(Combat.win_chance(pc, gs.data, Sects.trial_foe(pc, gs.data)) * 100.0)
						ladder_rec["ready"][nxt] = [clock.total_days, odds]
				if contest_odds and not odds_done[0] and Calendar.month_of(clock.total_days) == int(Sects.contest_def(pc, gs.data).get("month", 0)):
					odds_done[0] = true  # SECT-043: the first contest month of the run
					print(_contest_line(gs, sect_id, s, clock.total_days))
				if month_rep:
					_print_month(gs, clock, sect_id, s, _month, src, mrec)
				var gl: Array[Dictionary] = Guidance.sect_goals(pc, gs.data, gs.world_flags, clock.total_days)
				for i in gl.size():
					if gl[i].has("key"):  # SECT-042: rank-1 rows are keyed by name
						if bool(gl[i]["done"]) and not rows.has(gl[i]["key"]):
							rows[gl[i]["key"]] = clock.total_days
					elif bool(gl[i]["done"]) and not rows.has(i):
						rows[i] = clock.total_days
			FirstHour.contribution_met_day = -1
			FirstHour.injury_log.clear()
			FirstHour.week_trace.clear()
			var out: Dictionary = FirstHour.play(gs, clock, s, months, false, hook)
			if injury_rep:
				_print_injuries(sect_id, s, days, injury_trace)
			if week_trace_rep:
				for w: Dictionary in FirstHour.week_trace:
					if int(w["day"]) <= 400:
						print("      wk d%d %s realm %d stones %s: %s | %s | top %s" % [int(w["day"]), w.get("region", "?"), int(w.get("realm", 0)), str(w.get("stones", "?")), w["acted"], String(w.get("line", "")).substr(0, 70), str(w.get("top", "")).substr(0, 160)])
			if found_rep:
				_print_foundation_weeks(sect_id, s, gs)
			var joined: int = int(out["sect_day"]) - day0 if int(out["sect_day"]) >= 0 else -1
			var unreported: bool = gs.player != null and Sects.needs_report(gs.player)
			if ladder:
				clock.days_advanced.disconnect(on_gate_day)
			bus.sect_reported.disconnect(on_report)
			bus.sect_promoted.disconnect(on_promo)
			bus.message_posted.disconnect(on_msg)
			bus.sect_contest_bout.disconnect(on_bout)
			if month_rep:
				bus.message_posted.disconnect(on_src)
				var ks: Array = (src["rank_src"] as Dictionary).keys()
				ks.sort()
				var parts_s: PackedStringArray = []
				for k: String in ks:
					parts_s.append("%s %d" % [k, int(src["rank_src"][k])])
				print("       contribution by rank and source (approx.): %s" % ", ".join(parts_s))
			var e: Dictionary = FirstHour.sect_log[-1] if not FirstHour.sect_log.is_empty() else {}
			var contribution := int(gs.player.sect.get("contribution", 0)) if gs.player != null and not gs.player.is_rogue() else -1
			var r120 := 0
			var r365 := 0
			var promo_day := -1
			for p: Array in rec["promos"]:
				var rel: int = int(p[0]) - day0
				if promo_day < 0:
					promo_day = rel
				if rel <= 120:
					r120 = int(p[1])
				if rel <= 365:
					r365 = int(p[1])
			var met: int = int(e.get("months", 0)) - int(e.get("skipped", 0))
			var short: int = int(e.get("skipped", 0))
			first_promo.append(promo_day)
			if FirstHour.mission_report_on:
				print("       rank-1 contribution first held on day %s (promotion day %d)" % [str(FirstHour.contribution_met_day - day0 - maxi(joined, 0)) if FirstHour.contribution_met_day >= 0 else "never", promo_day])
			short_months.append(short)
			if duty_report:
				_print_duty_report(gs, sect_id, s, e)
			if ladder:
				ladder_rec["losses"] = int(gs.player.sect.get("trial_losses", 0)) if gs.player != null and not gs.player.is_rogue() else 0
				_print_ladder(sect_id, s, rec, ladder_rec, e, maxi(joined, 0))
			var rank1 := -1
			for p: Array in rec["promos"]:
				if int(p[1]) == 1:
					rank1 = int(p[0]) - day0
			rank1_days.append(rank1 - maxi(joined, 0) if rank1 >= 0 else -1)
			print("       contests (SIM-093): joined d%d, entered on days %s, rounds won %d/%d, worst-round odds in 100 at entry %s, rank 1 %s" % [maxi(joined, 0), str(contest_rec["days"]), int(contest_rec["won"]), int(contest_rec["total"]), str(contest_rec["odds"]), ("on day %d after joining" % rank1_days[-1]) if rank1 >= 0 else "never"])
			var rep_day: int = maxi(0, int(rec["reported"]) - maxi(joined, 0)) if int(rec["reported"]) >= 0 else -1  # SECT-039: a start-day join reports before the first month-loop day
			print("  %-4d %8s %9d %9d %12d %9d %9d %11s %9d %7s" % [s, str(rep_day) if rep_day >= 0 else "never", int(e.get("lectures", 0)), int(e.get("missions", 0)), contribution, r120, r365, "%d/%d" % [met, short], int(rec["stipend"]), str(joined) + ("*" if unreported else "")])
			var top_hint := ""
			if gs.player != null and not gs.player.is_rogue():
				var hs: PackedStringArray = Guidance.hints(gs.player, gs.data, gs.hint_density(), 1, gs.npcs, gs.world_flags, gs.current_region, clock.total_days, gs.npc_favor)
				top_hint = hs[0] if hs.size() > 0 else ""
			var parts: Array[String] = []
			var labels: Array[String] = ["report", "lecture", "mission", "rank 1"]
			var glist: Array[Dictionary] = Guidance.sect_goals(gs.player, gs.data, gs.world_flags, clock.total_days) if gs.player != null else []
			for i in glist.size():
				if glist[i].has("key"):
					parts.append("%s %s" % [glist[i]["key"], str(int(rows[glist[i]["key"]]) - maxi(joined, 0)) if rows.has(glist[i]["key"]) else "never"])
					continue
				parts.append("%s %s" % [labels[i] if i < labels.size() else str(i), str(int(rows[i]) - maxi(joined, 0)) if rows.has(i) else "never"])
			print("       goal rows (day after joining, month-end check): %s%s" % [", ".join(parts), ("  | top hint: " + top_hint) if top_hint != "" else ""])
			gs.end_session()
		var late := 0
		var many_short := 0
		for i in first_promo.size():
			if int(first_promo[i]) < 0 or int(first_promo[i]) > 120:
				late += 1
			if int(short_months[i]) > 3:
				many_short += 1
		print("  first promotion after day 120 (or never): %d/%d seeds; duty short > 3 months: %d/%d seeds; first promotion days: %s" % [late, seeds, many_short, seeds, str(first_promo)])
		var won_days: Array = rank1_days.filter(func(d: int) -> bool: return d >= 0)
		won_days.sort()
		print("  rank 1 (contest champion): %d/%d seeds, median day after joining %s, days %s" % [won_days.size(), seeds, str(won_days[won_days.size() / 2]) if not won_days.is_empty() else "-", str(rank1_days)])
		if FirstHour.mission_report_on:
			_print_mission_report(sect_id, seeds)
		print("")
	quit(0)


## SECT-043: one line of win chances (in 100) for each round of the player's sect contest, or why they cannot enter.
func _contest_line(gs: Node, sect_id: String, seed_n: int, day: int) -> String:
	var c: CharacterData = gs.player
	var head := "contest %s seed %d day %d rank %d realm %s" % [sect_id, seed_n, day, int(c.sect.get("rank", 0)), gs.data.realms[c.realm_index].name]
	var reason := Sects.check_contest(c, gs.data, day)
	var parts: PackedStringArray = []
	var i := 0
	while true:
		var r := Sects.contest_round(c, gs.data, i)
		if r.is_empty():
			break
		var foe := Sects.contest_opponent(c, gs.data, i, day)
		parts.append("r%d %s %d" % [i + 1, Sects.contest_foe_label(foe), roundi(Combat.win_chance(c, gs.data, foe) * 100.0)])
		i += 1
	return "%s: %s%s" % [head, ", ".join(parts), "" if reason == "" else " (cannot enter: %s)" % reason]


## SECT-041: one table per sect: for each rank-0 mission, weeks (all seeds) taken and not taken by reason.
## "other" = weeks the mission was ready (and rated fair enough) but the policy still did not take it.
func _print_mission_report(sect_id: String, seeds: int) -> void:
	print("  Rank-0 mission weeks, %s, %d seeds (a week = one hints-player step):" % [sect_id, seeds])
	print("    %-28s %6s %8s %9s %7s %7s %6s %5s %5s %6s" % ["mission", "taken", "cooldown", "loss_cool", "items", "realm", "away", "flag", "odds", "other"])
	for id: String in FirstHour.mission_report:
		var r: Dictionary = FirstHour.mission_report[id]
		var taken := int(r.get("taken", 0))
		var other := maxi(0, int(r.get("ready", 0)) - taken)
		print("    %-28s %6d %8d %9d %7d %7d %6d %5d %5d %6d" % [id, taken, int(r.get("cooldown", 0)), int(r.get("loss_cooldown", 0)), int(r.get("items", 0)), int(r.get("realm", 0)), int(r.get("away", 0)), int(r.get("flag", 0)), int(r.get("odds", 0)), other])
	var acts: Array = FirstHour.mission_other_acts.keys()
	acts.sort_custom(func(a: String, b: String) -> bool: return int(FirstHour.mission_other_acts[a]) > int(FirstHour.mission_other_acts[b]))
	print("    weeks a ready mission was passed over, by what the player did instead:")
	for k: String in acts.slice(0, 8):
		print("      %4d  %s" % [int(FirstHour.mission_other_acts[k]), k])


## SECT-047: per rank 1+, months held, duty met/short and mean contribution earned a month, against the rank's monthly_duty.
func _print_duty_report(gs: Node, sect_id: String, seed_n: int, e: Dictionary) -> void:
	var def: SectDef = gs.data.sects[sect_id]
	var ranks: Array = (e.get("rank_held", {}) as Dictionary).keys()
	ranks.sort()
	for rk: int in ranks:
		if rk < 1:
			continue
		var held := int(e["rank_held"][rk])
		print("       duty %s seed %d rank %d: held %d months, met %d, short %d, mean earned %.0f/month, duty %d" % [sect_id, seed_n, rk, held, int(e["rank_met"].get(rk, 0)), int(e["rank_short"].get(rk, 0)), float(e["rank_earned"].get(rk, 0)) / maxf(1.0, held), int(def.ranks[rk].get("monthly_duty", 0))])


## SIM-035: one line per run: day of each promotion (after joining), when each rank's contribution was ready (month-end check) with the
## trial odds that day (-1 = no trial), months held and duty met/short at rank 2, and the inner-sect contests entered with rounds won.
func _print_ladder(sect_id: String, seed_n: int, rec: Dictionary, lr: Dictionary, e: Dictionary, joined: int) -> void:
	var promos: PackedStringArray = []
	for p: Array in rec["promos"]:
		promos.append("r%d d%d" % [int(p[1]), int(p[0]) - 0 - joined])
	var ready: PackedStringArray = []
	for k: int in lr["ready"]:
		var rd: Array = lr["ready"][k]
		ready.append("r%d d%d odds %s" % [k, int(rd[0]) - joined, str(rd[1]) if int(rd[1]) >= 0 else "-"])
	for k: int in lr.get("gates", {}):
		var gd: Array = lr["gates"][k]
		ready.append("r%d BOTH gates d%d (%s) odds %s, losses then %d, lesson %d%%, odds after 1/2/3 losses %s" % [k, int(gd[0]) - joined, gd[2], str(gd[1]) if int(gd[1]) >= 0 else "-", int(gd[3]), int(gd[4]), "/".join(PackedStringArray((gd[5] as Array).map(func(v: Variant) -> String: return str(v))))])
	var inner := 0
	var outer := 0
	for en: Array in lr["entries"]:
		if bool(en[1]):
			inner += 1
		else:
			outer += 1
	# C-485: each inner contest after promotion: days after rank 2, rounds won of rounds fought
	var r2_day := -1
	for p: Array in rec["promos"]:
		if int(p[1]) == 2:
			r2_day = int(p[0])
	var inner_bits: PackedStringArray = []
	for b: Array in lr["bouts"]:
		if bool(b[1]) and r2_day >= 0:
			inner_bits.append("d+%d %d/%d" % [int(b[0]) - r2_day, int(b[3]), int(b[2])])
	print("       inner contests %s seed %d: rank 2 on day %d; entries after promotion [%s]" % [sect_id, seed_n, r2_day - joined, ", ".join(inner_bits)])
	print("       ladder %s seed %d: promos [%s]; ready [%s]; trial losses at end %d; rank 2 held %d months, duty met %d short %d; contests entered outer %d inner %d, rounds won %d" % [sect_id, seed_n, ", ".join(promos), ", ".join(ready), int(lr.get("losses", 0)), int(e.get("rank_held", {}).get(2, 0)), int(e.get("rank_met", {}).get(2, 0)), int(e.get("rank_short", {}).get(2, 0)), outer, inner, int(lr["won"])])


## SIM-100: weeks the hints player spent per activity and per region (before Foundation: realm index < 2), the first week in
## Foundation, and the qi multiplier of the sect/hall where the player stood. Needs FirstHour.record_weeks.
func _print_foundation_weeks(sect_id: String, seed_value: int, gs: Node) -> void:
	var acts: Dictionary = {}
	var regions: Dictionary = {}
	var first_found := -1
	var pre := 0
	for w: Dictionary in FirstHour.week_trace:
		if int(w.get("realm", 0)) >= 2:
			if first_found < 0:
				first_found = int(w["day"])
			continue
		pre += 1
		acts[w["acted"]] = int(acts.get(w["acted"], 0)) + 1
		regions[w.get("region", "?")] = int(regions.get(w.get("region", "?"), 0)) + 1
	var fmt := func(d: Dictionary) -> String:
		var ks: Array = d.keys()
		ks.sort_custom(func(a: Variant, b: Variant) -> bool: return int(d[a]) > int(d[b]))
		var parts: PackedStringArray = []
		for k: Variant in ks:
			parts.append("%s %d" % [str(k), int(d[k])])
		return ", ".join(parts)
	var c: CharacterData = gs.player
	print("    foundation %s s%d: first Foundation week day %s; %d weeks before it | acts: %s | regions: %s | end realm %d stage %d qi %d (%d to bottleneck), roots x%.2f, injury x%.2f, technique x%.2f, qi/day %.1f (hall density %.2f, sect x%.1f)" % [sect_id, seed_value, str(first_found) if first_found >= 0 else "never", pre, fmt.call(acts), fmt.call(regions), c.realm_index, c.stage, int(c.qi), int(Cultivation.qi_to_bottleneck(c, gs.data)), SpiritualRoots.cultivation_multiplier(c.spiritual_roots, gs.data), Injuries.cultivation_multiplier(c, gs.data), Techniques.cultivation_multiplier(c, gs.data), Cultivation.qi_per_day(c, gs.data), Exploration.qi_density(gs.data, String(gs.current_region), gs.world_flags, -1, c), Sects.cultivation_bonus(c, gs.data)])


## SIM-098: one line per injury the run took: day, kind, clinic price, stones and contribution held then, days it lasted, and
## the qi-days it cost (days under a cultivation multiplier < 1, weighted by the loss).
func _print_injuries(sect_id: String, seed_value: int, run_days: int, trace: bool = false) -> void:
	var lost := 0.0
	for e: Dictionary in FirstHour.injury_log:
		var end_day: int = int(e["end"]) if int(e["end"]) >= 0 else run_days
		lost += float(e["qi_lost"])
		print("    injury %s s%d %-18s d%-5d cost %-4d stones %-5d contrib %-5d lasted %s/%d x%.2f, %d days at x0.5 or worse, ended: %s" % [sect_id, seed_value, e["id"], e["day"], e["cost"], e["stones"], e["contribution"], str(end_day - int(e["day"])) if int(e["end"]) >= 0 else "open", e["days"], float(e["mult"]), (end_day - int(e["day"])) if float(e["mult"]) <= 0.5 else 0, e["how"]])
		if trace and int(e["days"]) >= 60 and end_day - int(e["day"]) >= 60:
			for w: Dictionary in FirstHour.week_trace:
				if int(w["day"]) >= int(e["day"]) and int(w["day"]) <= end_day:
					print("      wk d%d %s stones %s: %s | %s | top %s" % [int(w["day"]), w.get("region", "?"), str(w.get("stones", "?")), w["acted"], String(w.get("line", "")).substr(0, 70), str(w.get("top", "")).substr(0, 260)])
	print("    injury total %s s%d: %d injuries, qi-days lost if untreated %d" % [sect_id, seed_value, FirstHour.injury_log.size(), int(lost)])




## SIM-101: classify the message that followed a contribution gain (the gain is booked on the first message posted after it).
func _source_of(text: String) -> String:
	if text.begins_with("Mission complete"):
		return "mission"
	var t := text.to_lower()
	if t.contains("lecture"):
		return "lecture"
	if t.contains("chore") or t.contains("steward"):
		return "chore"
	if t.contains("outing"):
		return "outing"
	if t.contains("gathering") or t.contains("year-end"):
		return "yearend"
	if t.contains("prize") or t.contains("contest"):
		return "contest"
	return "other"


## SIM-101: one line per month: rank, missions on the board, the card's duty / rank-goal lines (index in the visible card, -1 = hidden),
## missions taken this month, days away from the hall, contribution earned this month by source.
func _print_month(gs: Node, clock: Node, sect_id: String, seed_n: int, month: int, src: Dictionary, mrec: Dictionary) -> void:
	var c: CharacterData = gs.player
	var rank := int(c.sect.get("rank", 0))
	var board := Sects.available_missions(c, gs.data, gs.world_flags).size()
	var vis: PackedStringArray = Guidance.visible_next_steps(c, gs.data, gs.clan, gs.hint_density(), gs.npcs, gs.world_flags, gs.current_region, clock.total_days, gs.npc_favor, gs.season_tasks())
	var duty_i := -1
	var goal_i := -1
	for i in vis.size():
		if duty_i < 0 and vis[i].begins_with("Your sect duty"):
			duty_i = i
		if goal_i < 0 and vis[i].begins_with("Goal: Rank"):
			goal_i = i
	var taken: int = LifeStats.get_stat(c, "missions_done") - int(mrec["missions"])
	mrec["missions"] = LifeStats.get_stat(c, "missions_done")
	var def: SectDef = gs.data.sects[c.sect["id"]]
	var away: bool = gs.current_region != def.home_region
	var by: PackedStringArray = []
	for k: String in (src["month"] as Dictionary):
		by.append("%s %d" % [k, int(src["month"][k])])
	src["month"] = {}
	if OS.get_cmdline_user_args().has("--month-lines") and rank >= 1:
		for i in vis.size():
			print("        card %d: %s" % [i, vis[i].substr(0, 150)])
		var all: PackedStringArray = Guidance.hints(c, gs.data, gs.hint_density(), 12, gs.npcs, gs.world_flags, gs.current_region, clock.total_days, gs.npc_favor)
		for i in all.size():
			if all[i].begins_with("Goal: Rank") or all[i].begins_with("Your sect duty"):
				print("        hint #%d: %s" % [i, all[i].substr(0, 150)])
	print("    m%-3d %s s%d rank %d board %d card(duty %d, goal %d) taken %d away %s duty %d/%d earned: %s" % [month, sect_id.substr(0, 6), seed_n, rank, board, duty_i, goal_i, taken, "yes" if away else "no", Sects.duty_progress(c), Sects.monthly_duty(c, gs.data), ", ".join(by)])
