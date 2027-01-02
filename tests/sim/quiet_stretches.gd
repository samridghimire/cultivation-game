extends SceneTree
## QA-086: is the first year ever dull? Plays seeds 1-N for D days with the default and the curious
## first-hour policy and snapshots the player's state every time the clock moves. A day is "new" when
## something grew: realm/stage, technique levels, life stats (not the ones that grow with every
## meditation: days_in_seclusion, qi_gathered, stones_earned), distinct item ids held, milestones,
## encounter ids met, NPCs with favor > 0, regions visited, goals done on the active goal ladder.
## SIM-032: a week of training for the sect trial counts as new too (technique practice levels already did, WU-617).
## GUIDE-290: a favor tier crossing, a friend scene and a sect lecture also count as "something new" (each opens a card the player sees).
## A quiet stretch is the run of days between two new days. Time only passes in jumps (a month of
## meditation is one jump), so a jump with no change counts all its days as quiet.
## Prints per policy: median and max stretch, new-day counts per month (median over seeds) and the
## three longest stretches with the actions of the months they sit in.
## SIM-022: --breakdown also prints, per seed and as medians, the days and qi per activity (from the GameState action on
## the call stack) from day 0 to Foundation (or the end of the run) and the days stuck at the Qi Refining peak.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/quiet_stretches.gd -- [seeds] [days] [--profile] [--breakdown] [--trace-breakthrough] [--patient-breakthrough] [--trace-work] [--late-year] [--months=A-B] [--mission-trace] [--skip-trace] [--years] [--stay-rogue] [--trace-card] [--trace-hints] [--trace-fights]

const FirstHour := preload("res://tests/sim/first_hour.gd")
const SKIPPED_STATS: Array[String] = ["days_in_seclusion", "qi_gathered", "stones_earned"]
const BREAKDOWN_KINDS: Array[String] = ["cultivate", "travel", "fights", "chores/work", "lend/social", "crafting", "injured/resting", "practise", "breakthrough", "events/waiting"]
var _breakdown := false
var args_mid_qr := false
var args_craft := false
var args_trace_qi := false  # SIM-277
var _qi_rows: Array = []  # SIM-277: per seed, per month since Foundation
## SIM-271: --trace-encounters prints each encounter met (day, region, id, times met, met_ flag state).
var args_trace_encounters := false
## SIM-289: --trace-explore prints, per explore place, the fresh-stories days that met a new happening vs dry ones.
var args_trace_explore := false
## SIM-362: --trace-card prints, for every stretch of more than 7 quiet days, the day, region and the Next steps card
## (goal line + 2 hints, as the HUD shows them) at each clock jump inside it: why had the player nothing new to do?
var args_trace_card := false
## SIM-443: --trace-hints prints, on the first clock jump of each month (seeds 1-3), the Next steps card (goal + first two hints).
var args_trace_hints := false
## SIM-256: the C-539 and C-540 happenings (--mid-qr prints which each seed met).
const MID_QR_IDS: Array[String] = ["village_feud_judgement", "forest_moulting_serpent", "road_forged_manual_page", "waterfall_bottleneck_insight", "village_junior_pointers", "road_nesting_bird_herb", "qingshi_appraiser_test", "road_fallen_senior", "misty_forest_lost_pilgrim", "road_toll_collector_boar", "azure_cliff_rope_mender", "azure_junior_stance_drill", "azure_ledge_hawk_egg", "azure_pilgrim_tea_hut", "market_apprentice_bellows", "market_sealed_pill_bottle", "marsh_fever_doctor_call", "marsh_sunk_cache", "ridge_ruin_hidden_cellar", "ridge_ruin_inscribed_lintel"]
## SIM-266: the eight C-542 craft happenings (--craft prints which each seed met and how many it resolved with the craft choice).
const CRAFT_IDS: Array[String] = ["village_cracked_pill_cauldron", "village_broken_plough_share", "road_limping_peddler", "forest_woodcutter_haunt_post", "forest_ailing_charcoal_burner", "azure_chipped_sword_disciple", "marsh_stake_ring_boundary", "market_unfired_pill_furnace"]
## SIM-367: every one-off craft happening in the data (own met_ flag, a choice needing a profession), not just the eight of C-542.
func _craft_ids(data: GameData) -> Array[String]:
	var out: Array[String] = []
	for id: String in data.encounters:
		var e: Dictionary = data.encounters[id]
		if String(e.get("blocked_by_flag", "")) != "met_" + id:
			continue
		for ch: Dictionary in e.get("choices", []):
			if (ch.get("requires", {}) as Dictionary).has("min_profession"):
				out.append(id)
				break
	return out


var _breakdown_rows: Array[Dictionary] = []
## SIM-293: --late-year prints, per seed, the days spent per action (and the new days) in months 9-12 (days 241-360).
var args_late_year := false
## SIM-321: --years prints, for years 4-6 (days 1096-2190; run with days 2190), per seed the new days per month, the longest
## stretches ending in that year with their actions, the children and their ages; plus the per-year medians.
var args_years := false
var _year_rows: Array = []
## SIM-301: --months=A-B generalises --late-year (months A..B, 1-based; --late-year = 9-12).
var window_lo := 9
var window_hi := 12
## SIM-311: with --months, one "reach" line a month: unmet happenings within 3 route days, festivals, letters, missions offered.
## SIM-308: --only-seed=N plays just seed N of the first [seeds].
var only_seed := 0


## SIM-362: the card at each clock jump inside a quiet stretch of more than 7 days (new_days are days since day 0).
func _print_card_trace(seed_n: int, new_days: Array, rows: Array) -> void:
	var marks: Array = [0]
	marks.append_array(new_days)
	for i in range(marks.size()):
		var lo: int = int(marks[i])
		var hi: int = int(marks[i + 1]) if i + 1 < marks.size() else (int(rows[-1][0]) + 1 if not rows.is_empty() else lo)  # SIM-365: the last stretch runs to the end of the run
		if hi - lo <= 7:
			continue
		print("  card trace seed %d, quiet stretch days %d-%d (%d days):" % [seed_n, lo, hi, hi - lo])
		for r: Array in rows:
			if int(r[0]) >= lo and int(r[0]) < hi:
				print("    day %d at %s: %s" % [int(r[0]), r[1], " | ".join(PackedStringArray(r[2]))])


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var seeds := int(args[0]) if args.size() > 0 and not args[0].begins_with("--") else 10
	var days := int(args[1]) if args.size() > 1 and not args[1].begins_with("--") else 365
	for a in args:
		if a.begins_with("--days="):  # SIM-019: --days=N (default 365)
			days = int(a.substr(7))
		FirstHour.parse_start_arg(a)  # SIM-015: --start=<region_id> / --join=<sect_id>
	var hints_only := args.has("--hints-only")
	_breakdown = args.has("--breakdown")
	args_mid_qr = args.has("--mid-qr")
	args_craft = args.has("--craft")
	args_trace_qi = args.has("--trace-qi")
	args_trace_encounters = args.has("--trace-encounters")
	args_trace_explore = args.has("--trace-explore")
	args_trace_card = args.has("--trace-card")
	args_trace_hints = args.has("--trace-hints")
	args_late_year = args.has("--late-year")
	for a2 in args:
		if a2.begins_with("--only-seed="):
			only_seed = int(a2.substr(12))
		if a2.begins_with("--months="):
			var parts: PackedStringArray = a2.substr(9).split("-")
			window_lo = int(parts[0])
			window_hi = int(parts[1]) if parts.size() > 1 else window_lo
			args_late_year = true
	FirstHour.mission_trace = args.has("--mission-trace")  # SIM-308
	FirstHour.skip_trace = args.has("--skip-trace")  # SIM-319
	args_years = args.has("--years")  # SIM-321
	FirstHour.mission_trace_lo = window_lo
	FirstHour.mission_trace_hi = window_hi
	FirstHour.trace_breakthrough = args.has("--trace-breakthrough")
	FirstHour.trace_family = args.has("--family-trace")  # SIM-307
	FirstHour.trace_spar = args.has("--trace-spar")  # SIM-296: per seed, the training spars taken (odds before/after, favor)
	FirstHour.trace_work = args.has("--trace-work")  # SIM-248: per seed, the sect missions taken (count, days, contribution)
	FirstHour.patient_breakthrough = args.has("--patient-breakthrough")  # SIM-243
	FirstHour.record_weeks = args.has("--weeks")  # GUIDE-280: print the hint lines and action of each week of the longest stretch
	FirstHour.sect_report = true
	FirstHour.follow_card = not args.has("--no-friend-lines")  # SIM-374: the hints player acts on the card's friend lines (congratulate, spar, lend)
	FirstHour.friend_extras = not args.has("--no-friend-lines")
	FirstHour.mission_first = not args.has("--no-mission-first")  # SIM-389: opt out to measure the before
	FirstHour.stay_rogue = args.has("--stay-rogue")  # SIM-360: the hints player never joins a sect
	FirstHour.trial_log = args.has("--trial-log")  # SIM-030: print each sect trial attempt
	if args.has("--trace-fights"):
		root.get_node("EventBus").combat_started.connect(_on_trace_fight_start)
		root.get_node("EventBus").combat_finished.connect(_on_trace_fight_end)
	for policy in ["default", "curious", "hints"]:
		if hints_only and policy != "hints":
			continue
		FirstHour.hints_policy = policy == "hints"
		FirstHour.choice_log.clear()
		FirstHour.hints_log = {"acted": {}, "idle_weeks": 0, "weeks": 0, "unmatched": {}, "idle_lists": {}}
		FirstHour.step_usec = {}
		var started := Time.get_ticks_usec()
		Combat._sim_count = 0
		_policy(seeds, days, policy == "curious")
		if args.has("--profile"):  # PERF-027: where the wall time goes (hints policy: Next-steps sources, ms per seed)
			var parts := PackedStringArray()
			for k: String in FirstHour.step_usec:
				parts.append("%s %d" % [k, int(FirstHour.step_usec[k]) / 1000 / maxi(seeds, 1)])
			print("PROFILE %s: %d ms per seed in all; %d full win-chance ratings per seed; Next-steps sources (ms per seed): %s" % [policy, (Time.get_ticks_usec() - started) / 1000 / maxi(seeds, 1), Combat._sim_count / maxi(seeds, 1), ", ".join(parts)])
		if policy == "hints":
			_print_hints_log()
			if _breakdown:
				_print_breakdown()
	quit(0)


## SIM-416: --trace-fights prints one line per real fight: day, foe, style, tactic used, rated chance, the hint line acted on, result.
var _trace_fight_line := ""


func _on_trace_fight_start(enemy: Dictionary) -> void:
	if enemy.get("spar", false):
		return
	var gs: Node = root.get_node("GameState")
	_trace_fight_line = "day %d foe %s style %s tactic %s rated %.0f%% via '%s'" % [root.get_node("GameClock").total_days, String(enemy.get("id", "?")), String(enemy.get("style", "")), Combat.effective_tactic(gs.player, gs.data, enemy), Combat.win_chance(gs.player, gs.data, enemy) * 100.0, FirstHour.trace_line]


func _on_trace_fight_end(_name: String, victory: bool, _log: PackedStringArray) -> void:
	if _trace_fight_line != "":
		print("FIGHT ", _trace_fight_line, " -> ", "won" if victory else "LOST")
		_trace_fight_line = ""


## SIM-010: what the hints player did, and the Next-steps lines it could not act on most often.
func _print_hints_log() -> void:
	var log: Dictionary = FirstHour.hints_log
	print("Hints player: %d weeks, %d meditated with nothing to act on (%d of them preparing for a beast); acted: %s" % [log["weeks"], log["idle_weeks"], int(log.get("prepare_weeks", 0)), str(log["acted"])])
	var rows: Array = []
	for k: String in log["unmatched"]:
		rows.append([k, int(log["unmatched"][k])])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1] or (a[1] == b[1] and a[0] < b[0]))
	for i in mini(5, rows.size()):
		print("  unactionable x%d: %s" % [rows[i][1], rows[i][0]])
	# SIM-253: the injury line is tracked on its own, whatever its rank, so a regression shows even below the top 5.
	var injury_rows := 0
	for r: Array in rows:
		if String(r[0]).begins_with("Treat your injuries"):
			injury_rows += int(r[1])
			print("    ", r)
	print("  unactionable injury rows (all 'Treat your injuries' lines): %d" % injury_rows)
	var acted_rows: Array = []
	for k: String in log.get("acted_lines", {}):
		acted_rows.append([k, int(log["acted_lines"][k])])
	acted_rows.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1] or (a[1] == b[1] and a[0] < b[0]))
	for i in mini(5, acted_rows.size()):
		print("  acted x%d: %s" % [acted_rows[i][1], acted_rows[i][0]])
	if OS.get_cmdline_user_args().has("--idle-dump"):
		var idle_rows: Array = []
		for k: String in log.get("idle_lists", {}):
			idle_rows.append([k, int(log["idle_lists"][k])])
		idle_rows.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1] or (a[1] == b[1] and a[0] < b[0]))
		for i in mini(15, idle_rows.size()):
			print("  idle x%d: %s" % [idle_rows[i][1], idle_rows[i][0]])
	print("")


## SIM-022: the spec's activity groups from the GameState function that spent the days.
func _bucket(kind: String, _gs: Node) -> String:
	var fn := kind.trim_prefix("other:")
	if kind == "meditation":
		return "cultivate"
	if kind == "travel":
		return "travel"
	if kind == "fights" or fn == "face_threat" or fn == "_die_violently":
		return "fights"
	if fn.contains("clinic") or fn.contains("rest") or fn.contains("heal") or fn.contains("treat") or fn.contains("recover"):
		return "injured/resting"
	if fn.contains("practice") or fn.contains("practise"):
		return "practise"
	if fn.contains("breakthrough"):
		return "breakthrough"
	if fn.contains("craft") or fn.contains("brew") or fn.contains("forge") or fn.contains("cook") or fn.contains("refine") or fn.contains("inscribe"):
		return "crafting"
	if fn.contains("lend") or fn.contains("gift") or fn.contains("dialogue") or fn.contains("lesson") or kind == "lectures":
		return "lend/social"
	if kind == "work" or kind == "missions" or fn.contains("chore") or fn.contains("sell") or fn.contains("buy"):
		return "chores/work"
	return "events/waiting"


func _print_breakdown() -> void:
	print("Time breakdown (SIM-022): hints player, day 0 to Foundation or end of run; days / qi gained per activity")
	var days_by: Dictionary = {}
	var qi_by: Dictionary = {}
	var peaks: Array = []
	var misc := {}
	for r: Dictionary in _breakdown_rows:
		var parts: Array[String] = []
		for k in BREAKDOWN_KINDS:
			parts.append("%s %d/%d" % [k, int(r["days"].get(k, 0)), roundi(float(r["qi"].get(k, 0.0)))])
			days_by[k] = days_by.get(k, []) + [int(r["days"].get(k, 0))]
			qi_by[k] = qi_by.get(k, []) + [roundi(float(r["qi"].get(k, 0.0)))]
		peaks.append(int(r["peak_days"]))
		if OS.get_cmdline_user_args().has("--breakdown-raw"):
			print("    raw: %s" % str(r["raw"]))
		print("  seed %2d: %s | days at QR peak %d" % [r["seed"], ", ".join(parts), r["peak_days"]])
	var med: Array[String] = []
	for k in BREAKDOWN_KINDS:
		med.append("%s %.0f/%.0f" % [k, _median(days_by.get(k, [])), _median(qi_by.get(k, []))])
	print("  medians (days/qi): %s; days at QR peak %.0f" % [", ".join(med), _median(peaks)])
	# SIM-099: the Foundation day (the breakdown's days summed) per seed; seeds that never got there are counted apart.
	var f_days: Array = []
	var per_seed: Array[String] = []  # SIM-171: seed order, "-" for a seed that never got there
	for r2: Dictionary in _breakdown_rows:
		if r2.has("foundation_day"):
			f_days.append(int(r2["foundation_day"]))
			per_seed.append(str(int(r2["foundation_day"])))
		else:
			per_seed.append("-")
	f_days.sort()
	if f_days.is_empty():
		print("  Foundation day: none of %d seeds reached it" % _breakdown_rows.size())
	else:
		print("  Foundation day (hints player): median %.0f, worst %d, reached %d/%d seeds" % [_median(f_days), f_days[-1], f_days.size(), _breakdown_rows.size()])
		# SIM-171: the median alone is knife-edge; the mean and the quartiles tell noise from a regression.
		var total: float = 0.0
		for d: int in f_days:
			total += float(d)
		print("  Foundation day spread: mean %.0f, p25 %d, p75 %d" % [total / float(f_days.size()), f_days[f_days.size() / 4], f_days[(f_days.size() * 3) / 4]])
	print("  Foundation day per seed: %s" % ", ".join(per_seed))
	print("")
	_breakdown_rows.clear()


## SIM-311: one line of the new-thing sources in reach now: unmet happenings within 3 route days, festivals running
## in those regions, unread letters, missions offered. SIM-317: plus rumour leads (a rumour about an unclaimed inheritance or
## an unentered secret realm, told in a region within 3 route days) and great beasts in reach (a pick for the player's realm
## that is not yet slain); both are derived from existing data, no new state.
static func _in_reach(gs: Node, clock: Node) -> String:
	var pc: CharacterData = gs.player
	var happenings := {}
	var festivals: Array[String] = []
	var leads := {}
	var beasts: Array[String] = []
	var season: String = Calendar.season_of(int(clock.total_days))
	for rid: String in gs.data.regions:
		var d: int = Guidance.route_days(pc, gs.data, gs.current_region, rid)
		if d < 0 or d > 3:
			continue
		for place: Dictionary in gs.data.regions[rid].get("places", []):
			if String(place.get("type", "")) != "explore":
				continue
			for entry in Exploration.eligible_encounters(pc, gs.data, Exploration.roll_tags(gs.data, rid, place), gs.world_flags, null, 1.0, season, rid, 0, Callable(), int(clock.total_days)):
				var id := String(entry["encounter"].get("id", ""))
				if id != "" and not pc.encounter_counts.has(id):
					happenings[id] = true
		for rum_id: String in Rumors.eligible(pc, gs.data, gs.world_flags, rid, int(clock.total_days)):
			var rum: Dictionary = gs.data.rumors[rum_id]
			if rum.has("about_inheritance") or rum.has("about_secret_realm"):
				leads[rum_id] = true
		var great := Wildlife.great_enemy_for(pc, gs.data, rid)
		if great != "" and not pc.great_beasts.has(great):
			beasts.append(great)
		for inst: Dictionary in WorldEvents.active_in(gs.world_events, rid):
			if WorldEvents.is_festival(gs.data, String(inst.get("id", ""))):
				festivals.append(String(inst.get("id", "")))
	var happen_ids: Array = happenings.keys()
	happen_ids.sort()
	var missions: Array[String] = Sects.available_missions(pc, gs.data, gs.world_flags)
	var lead_ids: Array = leads.keys()
	lead_ids.sort()
	return "happenings %d %s; festivals %d %s; letters %d; missions %d %s; rumour leads %d %s; great beasts %d %s" % [happen_ids.size(), str(happen_ids.slice(0, 3)), festivals.size(), str(festivals.slice(0, 3)), pc.letters.size(), missions.size(), str(missions.slice(0, 3)), lead_ids.size(), str(lead_ids.slice(0, 3)), beasts.size(), str(beasts.slice(0, 3))]


static func _median(values: Array) -> float:
	if values.is_empty():
		return -1.0
	var v := values.duplicate()
	v.sort()
	return float(v[v.size() / 2])


## Numeric view of the player; every entry only ever grows in a healthy life.
static func snapshot(gs: Node) -> Dictionary:
	var c: CharacterData = gs.player
	var s := {"stage": c.realm_index * 100 + c.stage, "milestones": c.milestones.size(), "encounters_met": c.encounter_counts.size(), "regions": c.visited_regions.size(), "items": c.inventory.size()}
	var levels := 0
	for t: String in c.techniques:
		levels += int(c.techniques[t].get("level", 1))
	s["techniques"] = c.techniques.size() * 100 + levels
	for k: String in c.life_stats:
		if not SKIPPED_STATS.has(k):
			s["stat_" + k] = int(c.life_stats[k])
	var friends := 0
	for npc_id: String in gs.npc_favor:
		if int(gs.npc_favor[npc_id]) > 0:
			friends += 1
	s["friends"] = friends
	# GUIDE-290: a favor tier crossing, a friend scene and a sect lecture each open a card the player sees.
	var tiers := 0
	for npc_id: String in gs.npc_favor:
		tiers += Folk.tier_index(gs.data, int(gs.npc_favor[npc_id]))
	s["favor_tiers"] = tiers
	s["friend_scenes"] = c.scenes_seen.size()
	s["trial_training"] = FirstHour.trial_train_total  # SIM-032: a week of trial training is a visible step toward the rank
	s["lecture_month"] = int(c.sect.get("lecture_month", -1)) + 1
	var done := 0
	for g: Dictionary in Guidance.active_goal_ladder(c, gs.data, gs.world_flags):
		if g.get("done", false):
			done += 1
	s["goals"] = done
	return s


static func grew(before: Dictionary, now: Dictionary) -> bool:
	for k: String in now:
		if int(now[k]) > int(before.get(k, 0)):
			return true
	return false


func _policy(seeds: int, days: int, curious: bool) -> void:
	var gs: Node = root.get_node("GameState")
	var clock: Node = root.get_node("GameClock")
	var months := int(ceil(days / 30.0))
	var all_stretches: Array = []
	var per_month: Array = []
	for i in months:
		per_month.append([])
	var worst: Array = []
	var realms: Array = []
	var medians: Array = []
	var maxes: Array = []
	print("Quiet stretches, %s policy, %d seeds, %d days" % ["hints" if FirstHour.hints_policy else ("curious" if curious else "default"), seeds, days])
	for s in range(1, seeds + 1):
		if only_seed > 0 and s != only_seed:  # SIM-308
			continue
		var log := {"checkpoints": {}, "day0": -1, "last_new": 0, "last": {}, "stretches": [], "new_days": []}
		var on_days := func(n: int) -> void:
			if gs.player == null or not gs.player.alive:
				return
			var today: int = clock.total_days
			var now := snapshot(gs)
			if log["day0"] < 0:
				log["day0"] = today - n
				log["last_new"] = 0
				log["last"] = now
				return
			var rel: int = today - int(log["day0"])
			for cp in [365, 730, 1095, 1460, 1825, 2190]:
				if rel >= cp and cp <= days and not (log["checkpoints"] as Dictionary).has(cp):
					log["checkpoints"][cp] = "%d.%d" % [gs.player.realm_index, gs.player.stage]
			if rel > days:
				return
			if grew(log["last"], now):
				log["stretches"].append({"start": log["last_new"], "end": rel})
				log["new_days"].append(rel)
				log["last_new"] = rel
			log["last"] = now
		var row := {"seed": s, "days": {}, "qi": {}, "peak_days": 0, "done": false, "raw": {}}
		var last_qi := [gs.player.qi if gs.player != null else 0.0]
		var on_breakdown := func(n: int) -> void:
			if _breakdown and gs.player != null and not bool(row["done"]):
				var raw := String(FirstHour._activity_of(get_stack()))
				var kind := _bucket(raw, gs)
				row["raw"][raw] = int(row["raw"].get(raw, 0)) + n
				row["days"][kind] = int(row["days"].get(kind, 0)) + n
				row["qi"][kind] = float(row["qi"].get(kind, 0.0)) + maxf(0.0, gs.player.qi - float(last_qi[0]))
				if gs.player.realm_index == 1 and Cultivation.is_at_bottleneck(gs.player, gs.data):
					row["peak_days"] += n
				last_qi[0] = gs.player.qi
				if gs.player.realm_index >= 2 and not bool(row["done"]):
					row["foundation_day"] = int(row["days"].values().reduce(func(a: int, b: int) -> int: return a + b, 0))  # SIM-099: days to Foundation = the breakdown's total
				if gs.player.realm_index >= 2 or (int(log["day0"]) >= 0 and int(clock.total_days) - int(log["day0"]) >= days):
					row["done"] = true
		var seen_counts := {}
		var trace_lines: Array[String] = []
		var on_trace := func(_n: int) -> void:
			if not args_trace_encounters or gs.player == null:
				return
			for id: String in gs.player.encounter_counts:
				if int(gs.player.encounter_counts[id]) != int(seen_counts.get(id, 0)):
					seen_counts[id] = int(gs.player.encounter_counts[id])
					trace_lines.append("    day %d  %s  %s  (met %d, flag met_%s %s)" % [clock.total_days, gs.current_region, id, seen_counts[id], id, "set" if gs.world_flags.has("met_" + id) else "not set"])
		clock.days_advanced.connect(on_days)
		clock.days_advanced.connect(on_breakdown)
		# SIM-277: after Foundation, per 30-day month: days meditating vs other, qi gained, spot density, method, qi still needed.
		var qi_mark := [-1, 0.0, 0.0]  # [foundation start day, last qi, last required]
		var qi_months := {}
		var on_trace_qi := func(n: int) -> void:
			if not args_trace_qi or gs.player == null or gs.player.realm_index < 2:
				return
			var pc: CharacterData = gs.player
			if int(qi_mark[0]) < 0:
				qi_mark[0] = int(clock.total_days)
				qi_mark[1] = pc.qi
				return
			var m: int = (int(clock.total_days) - int(qi_mark[0])) / 30
			var rec: Dictionary = qi_months.get(m, {"med": 0, "other": 0, "qi": 0.0, "dens": 0.0, "method": "", "need": 0.0, "stage": 0})
			var raw := String(FirstHour._activity_of(get_stack()))
			if raw == "meditation":
				rec["med"] = int(rec["med"]) + n
				rec["dens"] = gs.region_qi_density(1)
			else:
				rec["other"] = int(rec["other"]) + n
			rec["qi"] = float(rec["qi"]) + maxf(0.0, pc.qi - float(qi_mark[1]))
			rec["method"] = pc.main_method
			rec["need"] = Cultivation.qi_to_bottleneck(pc, gs.data)
			rec["stage"] = pc.stage
			qi_mark[1] = pc.qi
			qi_months[m] = rec
		var injury_weeks := {}  # SIM-310: week index -> injury row
		var late_days := {}  # SIM-293: raw activity -> days, months 9-12
		var on_late := func(n: int) -> void:
			if not args_late_year or gs.player == null or int(log["day0"]) < 0:
				return
			var rel_day: int = int(clock.total_days) - int(log["day0"])
			if rel_day > (window_lo - 1) * 30 and rel_day <= window_hi * 30:
				var raw_a := String(FirstHour._activity_of(get_stack()))
				late_days[raw_a] = int(late_days.get(raw_a, 0)) + n
				# SIM-310: per-week injury column (ids, days to heal, heal source, stones, route days to the named healer).
				var wk: int = (rel_day - 1) / 7
				if not gs.player.injuries.is_empty() and not injury_weeks.has(wk):
					var src := Guidance.heal_source(gs.player, gs.data, gs.current_region, gs.world_flags)
					injury_weeks[wk] = "    inj day %d (%s): %s, heals in %d d, stones %d, source: %s" % [rel_day, gs.current_region, ",".join(gs.player.injuries.keys()), Injuries.days_to_heal(gs.player), gs.player.item_count("spirit_stone"), src if src != "" else "-"]
		var reach_lines: Array[String] = []  # SIM-311: once per window, what was in reach but untaken
		var reach_done := [-1]
		var on_reach := func(_n: int) -> void:
			if not args_late_year or gs.player == null or int(log["day0"]) < 0:
				return
			var rel: int = int(clock.total_days) - int(log["day0"])
			var wk_i: int = (rel - 1) / 30
			if rel <= (window_lo - 1) * 30 or rel > window_hi * 30 or int(reach_done[0]) == wk_i:
				return
			reach_done[0] = wk_i
			reach_lines.append("    reach day %d: %s" % [rel, _in_reach(gs, clock)])
		var card_rows: Array = []  # SIM-362: [day, region, card lines] per clock jump
		var on_card := func(_n: int) -> void:
			if not args_trace_card or gs.player == null or int(log["day0"]) < 0:
				return
			var rel_c: int = int(clock.total_days) - int(log["day0"])
			card_rows.append([rel_c, gs.current_region, Array(FirstHour.visible_lines(gs, gs.player, int(clock.total_days)))])
		var hint_month := [-1]  # SIM-443
		var on_hints := func(_n: int) -> void:
			if not args_trace_hints or s > 3 or gs.player == null or int(log["day0"]) < 0:
				return
			var rel_h: int = int(clock.total_days) - int(log["day0"])
			var mo: int = rel_h / 30
			if mo == int(hint_month[0]):
				return
			hint_month[0] = mo
			print("  hints seed %d day %d (month %d) %s: %s" % [s, rel_h, mo + 1, gs.current_region, " | ".join(FirstHour.visible_lines(gs, gs.player, int(clock.total_days)))])
			if mo >= 7:  # months 8-12: the whole ranked list, to see what is ready but not shown
				var all_h := Guidance.hints(gs.player, gs.data, gs.hint_density(), 8, gs.npcs, gs.world_flags, gs.current_region, int(clock.total_days), gs.npc_favor, true, gs.world_events)
				print("    all hints: %s" % " | ".join(all_h))
		clock.days_advanced.connect(on_hints)
		clock.days_advanced.connect(on_card)
		clock.days_advanced.connect(on_trace)
		clock.days_advanced.connect(on_trace_qi)
		clock.days_advanced.connect(on_late)
		clock.days_advanced.connect(on_reach)
		FirstHour.fresh_explore_log = {}
		FirstHour.mission_trace_seed = s
		var out: Dictionary = FirstHour.play(gs, clock, s, months, curious)
		if args_trace_explore:
			print("  fresh-explore days seed %d (place: new/dry): %s" % [s, str(FirstHour.fresh_explore_log)])
		clock.days_advanced.disconnect(on_days)
		clock.days_advanced.disconnect(on_breakdown)
		clock.days_advanced.disconnect(on_hints)
		clock.days_advanced.disconnect(on_card)
		clock.days_advanced.disconnect(on_trace)
		clock.days_advanced.disconnect(on_trace_qi)
		clock.days_advanced.disconnect(on_late)
		clock.days_advanced.disconnect(on_reach)
		if args_late_year:
			for rl in reach_lines:
				print(rl)
			var late_new := 0
			for d: int in log["new_days"]:
				if d > (window_lo - 1) * 30 and d <= window_hi * 30:
					late_new += 1
			for wk_key: int in injury_weeks:
				print(injury_weeks[wk_key])
			print("  late year seed %d: %d new days in months %d-%d; days per action: %s" % [s, late_new, window_lo, window_hi, JSON.stringify(late_days)])
		on_trace.call(0)
		if args_trace_card:
			_print_card_trace(s, log["new_days"], card_rows)
		if args_trace_qi:
			_qi_rows.append(qi_months)
		if args_trace_encounters:
			print("  encounter trace seed %d (%d met):" % [s, trace_lines.size()])
			for l: String in trace_lines:
				print(l)
		if _breakdown:  # SIM-327: the abode claim day and the seclusion days after it
			print("  abode seed %d: claimed day %s, seclusion days %d, weeks saving for it %d" % [s, str(FirstHour.family_days.get("abode_claim_day", "-")), int(FirstHour.family_days.get("abode_seclusion_days", 0)), int(FirstHour.family_days.get("abode_saving", 0))])
			if not FirstHour.trace_family:
				FirstHour.family_days.clear()
		_breakdown_rows.append(row)
		if args_mid_qr:  # SIM-256: which of the C-539/C-540 mid-Qi-Refining encounters this seed met
			var met: Array[String] = []
			for f: String in gs.world_flags:
				if f.begins_with("met_") and MID_QR_IDS.has(f.substr(4)):
					met.append(f.substr(4))
			print("  mid-QR encounters met, seed %d (%d of %d): %s  [sect %s]" % [s, met.size(), MID_QR_IDS.size(), ", ".join(met), String(gs.player.sect.get("id", "rogue")) if gs.player != null else "-"])
		if args_craft:  # SIM-266: craft happenings met, and how many of those took the craft choice (profession_xp effect = the craft choice)
			var met_c: Array[String] = []
			var crafted_c := 0
			for f: String in gs.world_flags:
				if f.begins_with("met_") and _craft_ids(gs.data).has(f.substr(4)):
					met_c.append(f.substr(4))
			for id: String in met_c:
				var def: Dictionary = gs.data.encounters[id]
				var picked: int = int(FirstHour.choice_log.get(id, -1))
				if picked >= 0 and (def["choices"][picked].get("requires", {}) as Dictionary).has("min_profession"):
					crafted_c += 1
			print("  craft happenings met, seed %d (%d of %d, %d via the craft choice): %s" % [s, met_c.size(), _craft_ids(gs.data).size(), crafted_c, ", ".join(met_c)])
		if FirstHour.trace_spar:
			_print_spar_trace(s)
		if FirstHour.trace_family:
			print("  family seed %d: courtable %s, proposable %s, married %s, pregnant %s, child %s, dual-cultivation days %d, spouse letters %d, spouse favor %d, married samples: offered %d / bottleneck %d / rootless %d / no region %d / other %d; offered line on card: top %d / below %d / absent %d" % [s, FirstHour.family_days.get("courtable", "-"), FirstHour.family_days.get("proposable", "-"), FirstHour.family_days.get("married", "-"), FirstHour.family_days.get("pregnant", "-"), FirstHour.family_days.get("child", "-"), int(FirstHour.family_days.get("dual_days", 0)), int(FirstHour.family_days.get("spouse_letters", 0)), _best_spouse_favor(gs), int(FirstHour.family_days.get("dual_offered_samples", 0)), int(FirstHour.family_days.get("dual_bottleneck_samples", 0)), int(FirstHour.family_days.get("dual_rootless_samples", 0)), int(FirstHour.family_days.get("dual_no_region_samples", 0)), int(FirstHour.family_days.get("dual_none_samples", 0)), int(FirstHour.family_days.get("dual_card_top", 0)), int(FirstHour.family_days.get("dual_card_below", 0)), int(FirstHour.family_days.get("dual_card_absent", 0))])
			print("  family seed %d: children sent to a sect: %d (day %s)" % [s, int(FirstHour.family_days.get("child_sect", 0)), str(FirstHour.family_days.get("child_sect_day", "-"))])
			FirstHour.family_days.clear()
		if FirstHour.trace_work:
			print("  work trace seed %d: %s" % [s, JSON.stringify(FirstHour.trace_work_counts)])
			FirstHour.trace_work_counts.clear()
			var pc: CharacterData = gs.player
			if pc != null:
				print("  work trace seed %d end: realm %d stage %d, qi %.0f, sect %s rank %d contribution %d spent %d, stones %d, region %s" % [s, pc.realm_index, pc.stage, pc.qi, String(pc.sect.get("id", "rogue")), int(pc.sect.get("rank", 0)), int(pc.sect.get("contribution", 0)), int(pc.sect.get("spent", 0)), pc.item_count("spirit_stone"), gs.current_region])
		if FirstHour.record_weeks and FirstHour.hints_policy:
			_print_longest_weeks(log, s)
		FirstHour.week_trace.clear()
		var end_day: int = mini(days, clock.total_days - int(log["day0"])) if log["day0"] >= 0 else 0
		if end_day > int(log["last_new"]):
			log["stretches"].append({"start": log["last_new"], "end": end_day})
		var lengths: Array = []
		for st: Dictionary in log["stretches"]:
			var length: int = st["end"] - st["start"]
			lengths.append(length)
			all_stretches.append(length)
			st["seed"] = s
			st["length"] = length
			st["kinds"] = _kinds_between(out, int(st["start"]), int(st["end"]))
			worst.append(st)
		var counts: Array = []
		counts.resize(months)
		counts.fill(0)
		for d: int in log["new_days"]:
			var m := clampi((d - 1) / 30, 0, months - 1)
			counts[m] += 1
		for m in months:
			per_month[m].append(counts[m])
		medians.append(_median(lengths))
		maxes.append(lengths.max() if not lengths.is_empty() else 0)
		print("  seed %2d: %3d new days, longest stretch %3d days" % [s, log["new_days"].size(), int(maxes[-1])])
		var realm_now: String = "%d.%d" % [gs.player.realm_index, gs.player.stage] if gs.player != null else "?"
		realms.append(realm_now)
		if days > 365:
			print("  seed %2d realm.stage at day: %s" % [s, str(log["checkpoints"])])
		if args_years:
			_year_rows.append(_year_row(gs, s, log, out))
		gs.end_session()
	if args_years and FirstHour.hints_policy:
		_print_years()
	if FirstHour.hints_policy and not FirstHour.sect_log.is_empty():
		var ms := 0
		var sk := 0
		var joined_days: Array[int] = []
		for e: Dictionary in FirstHour.sect_log:
			ms += int(e.get("months", 0))
			sk += int(e.get("skipped", 0))
			joined_days.append(int(e.get("joined", -1)))
		print("SIM-371 sect joined (first month end it was a member, -1 = never): %s" % str(joined_days))
		print("SIM-015 sect: %d sect months over %d seeds, %d stipends skipped for missed duty (duty met %d months); realms at end: %s" % [ms, seeds, sk, ms - sk, str(realms)])
	elif FirstHour.hints_policy:
		print("SIM-015 realms at end: %s" % str(realms))
	if args_trace_qi and FirstHour.hints_policy:
		_print_qi_table()
	print("Stretch (days between new things): median %.0f, max %d; median of per-seed medians %.0f, of per-seed maxes %.0f" % [_median(all_stretches), all_stretches.max() if not all_stretches.is_empty() else 0, _median(medians), _median(maxes)])
	var line := PackedStringArray()
	for m in months:
		line.append(str(int(_median(per_month[m]))))
	print("New days per month (median over seeds): %s" % " ".join(line))
	worst.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["length"] > b["length"] or (a["length"] == b["length"] and a["seed"] < b["seed"]))
	for i in mini(3, worst.size()):
		var w: Dictionary = worst[i]
		print("  longest %d: seed %d, days %d-%d (%d days), months %s, actions: %s" % [i + 1, w["seed"], w["start"], w["end"], w["length"], str(w["months"] if w.has("months") else _month_range(w)), w["kinds"]])
	print("")


## SIM-321: one seed's years 4-6: new days per month, stretches ending in each year, children (name-free: id, age in years).
func _year_row(gs: Node, seed_n: int, log: Dictionary, out: Dictionary) -> Dictionary:
	var per_month: Array = []
	per_month.resize(36)
	per_month.fill(0)
	for d: int in log["new_days"]:
		if d > 1095 and d <= 2190:
			per_month[mini((d - 1096) / 30, 35)] += 1
	var stretches: Array = []
	for st: Dictionary in log["stretches"]:
		if int(st["end"]) > 1095:
			var e: Dictionary = st.duplicate()
			e["length"] = int(st["end"]) - int(st["start"])
			e["kinds"] = _kinds_between(out, int(st["start"]), int(st["end"]))
			stretches.append(e)
	stretches.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["length"] > b["length"])
	var kids: Array[String] = []
	if gs.player != null:
		for cid: String in gs.player.children:
			var kid: Variant = gs.npcs.get(cid)
			kids.append("%d" % (int(kid.age_days) / 360) if kid != null else "?")
	return {"seed": seed_n, "months": per_month, "stretches": stretches, "cp": log["checkpoints"], "kids": kids}


func _print_years() -> void:
	print("Years four to six (SIM-321), hints player, %d seeds" % _year_rows.size())
	for r: Dictionary in _year_rows:
		var m: Array = r["months"]
		var y: PackedStringArray = []
		for yi in 3:
			y.append(" ".join((m.slice(yi * 12, yi * 12 + 12) as Array).map(func(v: int) -> String: return str(v))))
		var longest: PackedStringArray = []
		for i in mini(3, (r["stretches"] as Array).size()):
			var st: Dictionary = r["stretches"][i]
			longest.append("%d-%d (%d d: %s)" % [st["start"], st["end"], st["length"], st["kinds"]])
		print("  seed %2d new days/month y4 [%s] y5 [%s] y6 [%s]" % [r["seed"], y[0], y[1], y[2]])
		print("          realm.stage %s; children aged (years) [%s]; longest: %s" % [str(r["cp"]), ",".join(r["kids"]), "; ".join(longest)])
	var med: PackedStringArray = []
	for yi in 3:
		var tot: Array = []
		for r2: Dictionary in _year_rows:
			tot.append(int((r2["months"] as Array).slice(yi * 12, yi * 12 + 12).reduce(func(a: int, b: int) -> int: return a + b, 0)))
		med.append("y%d %.0f" % [yi + 4, _median(tot)])
	print("  median new days per year: %s" % ", ".join(med))


## SIM-277: median over seeds, per month since Foundation (6-month rows): qi/day over all days, meditation days of 30, spot density, qi still needed to the bottleneck.
func _print_qi_table() -> void:
	print("Foundation trace (SIM-277), medians over %d seeds that reached Foundation; month = 30 days since Foundation" % _qi_rows.size())
	print("  month  seeds  qi/day  med_days  other_days  density  qi_to_bottleneck  stage  methods")
	var top := 0
	for r: Dictionary in _qi_rows:
		for m: int in r:
			top = maxi(top, m)
	for m in range(0, top + 1, 3):
		var qd: Array = []
		var md: Array = []
		var od: Array = []
		var dn: Array = []
		var nd: Array = []
		var sg: Array = []
		var me := {}
		for r: Dictionary in _qi_rows:
			if not r.has(m):
				continue
			var rec: Dictionary = r[m]
			qd.append(float(rec["qi"]) / 30.0)
			md.append(int(rec["med"]))
			od.append(int(rec["other"]))
			if int(rec["med"]) > 0:
				dn.append(float(rec["dens"]))
			nd.append(float(rec["need"]))
			sg.append(int(rec["stage"]))
			me[String(rec["method"])] = int(me.get(String(rec["method"]), 0)) + 1
		if qd.is_empty():
			continue
		print("  %5d  %5d  %6.1f  %8.0f  %10.0f  %7.2f  %16.0f  %5.0f  %s" % [m, qd.size(), _median(qd), _median(md), _median(od), _median(dn) if not dn.is_empty() else 0.0, _median(nd), _median(sg), str(me)])


## GUIDE-280: the weeks of the seed's longest quiet stretch: the day, the action the hints player took and the top hint lines.
func _print_longest_weeks(log: Dictionary, seed_n: int) -> void:
	var best := {"start": 0, "end": 0}
	for st: Dictionary in log["stretches"]:
		if int(st["end"]) - int(st["start"]) > int(best["end"]) - int(best["start"]):
			best = st
	print("  seed %d longest stretch days %d-%d, week by week (action | line acted on):" % [seed_n, best["start"], best["end"]])
	var first_week := true
	for w: Dictionary in FirstHour.week_trace:
		var rel: int = int(w["day"]) - int(log["day0"])
		if rel < int(best["start"]) - 6 or rel > int(best["end"]):
			continue
		print("    day %4d | %-9s | %s" % [rel, w["acted"], w["line"]])
		if String(w.get("life", "")) != "":
			print("        lifespan line: %s" % w["life"])  # SIM-260
		if first_week:
			for l: String in w["top"]:
				print("        shown: %s" % l)
			first_week = false


static func _month_range(st: Dictionary) -> String:
	return "%d-%d" % [int(st["start"]) / 30 + 1, maxi(int(st["start"]), int(st["end"]) - 1) / 30 + 1]


## Actions of the months a stretch touches: every month meditates and explores; the curious policy adds more.
static func _kinds_between(out: Dictionary, start_day: int, end_day: int) -> String:
	var seen := {"meditate": true, "explore": true}
	var first := start_day / 30
	var last := maxi(start_day, end_day - 1) / 30
	for m in range(first, last + 1):
		if m < out["kind_sets"].size():
			for k: String in out["kind_sets"][m]:
				seen[k] = true
	return ",".join(seen.keys())


## SIM-296: one line per seed: training spars, odds gained in total and by the 1st/5th/10th spar of a month, favor gained.
## SIM-314: the highest favor among the player's spouses (0 when unmarried).
func _best_spouse_favor(gs: Node) -> int:
	var best := 0
	if gs.player != null:
		for sid: String in gs.player.spouses:
			best = maxi(best, int(gs.npc_favor.get(sid, 0)))
	return best


func _print_spar_trace(seed_value: int) -> void:
	var rows := FirstHour.trace_spar_rows
	var gained := 0.0
	var favor := 0
	var by_nth := {1: 0.0, 5: 0.0, 10: 0.0}
	var month_key := -1
	var nth := 0
	for r: Dictionary in rows:
		var m := int(r["day"]) / 30
		nth = nth + 1 if m == month_key else 1
		month_key = m
		var g := float(r["after"]) - float(r["before"])
		gained += g
		favor += int(r["favor"])
		if by_nth.has(nth):
			by_nth[nth] = float(by_nth[nth]) + g
	print("  spar trace seed %d: %d spars, odds gained %.4f (1st-of-month %.4f, 5th %.4f, 10th %.4f), favor +%d, days %s" % [seed_value, rows.size(), gained, by_nth[1], by_nth[5], by_nth[10], favor, ",".join(rows.map(func(r: Dictionary) -> String: return str(r["day"])))])
	FirstHour.trace_spar_rows.clear()
