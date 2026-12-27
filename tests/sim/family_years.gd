extends SceneTree
## SIM-348: the grown-child loop, measured. Per seed a married Qi Refining player of ~40 lives in Qingshi with two own
## children aged 15 (one apprenticed to a profession, one not; the unassigned one is set to Cultivation when the training line says so), favor 10 each. Each step meditates a week (rests when at the bottleneck); when the
## SIM-344 match line shows, the player arranges the first candidate's match if stones allow. Reports per seed the day
## each child came of age, the match day and candidate count, adult-help months and stones (SIM-346), the first
## grandchild's day, alliances formed (SIM-347) and any refusal. Measures only; it changes no rules.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/family_years.gd -- [seeds=10] [days=730] [--direct] [--trace-grandchild]
## --direct: the player arranges a match as soon as a child is of age and candidates exist, whether or not the hint line shows (measures the loop behind the line).

const START_REGION := "qingshi_village"
const START_STONES := 200
const CHILD_AGE := 15
## SIM-359: --trace-grandchild prints, once a month per living grandchild of 6+, the family line on the card, the training refusal, stones and regions.
static var trace_grandchild := false


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var seeds := int(args[0]) if args.size() > 0 else 10
	var days := int(args[1]) if args.size() > 1 else 730
	var rows: Array[Dictionary] = []
	for s in range(1, seeds + 1):
		trace_grandchild = args.has("--trace-grandchild")
		var row := run_seed(root.get_node("GameState"), root.get_node("GameClock"), root.get_node("EventBus"), s, days, args.has("--direct"))
		rows.append(row)
		print("seed %d: of age d%s/d%s, match line d%s, match d%s (%d candidates, %s), adult help %d months %d stones, grandchild d%s, alliances %d, refused %d" % [
			s, _d(row["age_a"]), _d(row["age_b"]), _d(row["line_day"]), _d(row["match_day"]), int(row["candidates"]), String(row["wed"]),
			int(row["help_months"]), int(row["help_stones"]), _d(row["grandchild_day"]), int(row["alliances"]), int(row["refused"])])
		print("  third generation: %d grandchildren, 6th d%s, 8th d%s, trained d%s, matched d%s" % [int(row["grandchildren"]), _d(row["g6_day"]), _d(row["g8_day"]), _d(row["g_trained_day"]), _d(row["g_match_day"])])
	print(summary(rows, seeds, days))
	quit(0)


static func _d(v: int) -> String:
	return "never" if v < 0 else str(v)


static func _median(values: Array) -> String:
	if values.is_empty():
		return "never"
	values.sort()
	return str(values[values.size() / 2])


static func _first_of_age(r: Dictionary) -> int:
	var a := int(r["age_a"])
	var b := int(r["age_b"])
	return b if a < 0 else (a if b < 0 else mini(a, b))


static func summary(rows: Array[Dictionary], seeds: int, days: int) -> String:
	var ages: Array = []
	var matches: Array = []
	var within60 := 0
	var lines := 0
	var grand := 0
	var helps: Array = []
	var stones: Array = []
	var gdays: Array = []
	var g_any := 0
	var g_counts: Array = []
	var g6: Array = []
	var g8: Array = []
	var g_trained := 0
	var g_match := 0
	for r in rows:
		if int(r["grandchildren"]) > 0:
			g_any += 1
		g_counts.append(int(r["grandchildren"]))
		if int(r["g6_day"]) >= 0:
			g6.append(int(r["g6_day"]))
		if int(r["g8_day"]) >= 0:
			g8.append(int(r["g8_day"]))
		if int(r["g_trained_day"]) >= 0:
			g_trained += 1
		if int(r["g_match_day"]) >= 0:
			g_match += 1
		ages.append(_first_of_age(r))
		if int(r["line_day"]) >= 0:
			lines += 1
		if int(r["match_day"]) >= 0:
			matches.append(int(r["match_day"]))
			if int(r["match_day"]) - _first_of_age(r) <= 60:
				within60 += 1
		if int(r["grandchild_day"]) >= 0:
			grand += 1
			gdays.append(int(r["grandchild_day"]))
		helps.append(int(r["help_months"]))
		stones.append(int(r["help_stones"]))
	return "SUMMARY (%d seeds, %d days): median day the first child came of age %s, median match day %s, match line seen %d/%d, matches within 60 days of age %d/%d, median adult-help months %s, median help stones %s, seeds with a grandchild %d/%d (median day %s); third generation: grandchildren median %s, 6th birthday seen %d/%d (median day %s), 8th %d/%d (median day %s), a grandchild trained %d/%d, a grandchild matched %d/%d" % [
		seeds, days, _median(ages), _median(matches), lines, seeds, within60, seeds, _median(helps), _median(stones), grand, seeds, _median(gdays), _median(g_counts), g6.size(), seeds, _median(g6), g8.size(), seeds, _median(g8), g_trained, seeds, g_match, seeds]


## Plays one seed; returns the report row (days are counted from the start, -1 = never).
static func run_seed(gs: Node, clock: Node, bus: Node, seed_value: int, days: int, direct: bool = false) -> Dictionary:
	gs.rng.seed = seed_value
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var c := CharacterFactory.create("Elder", gs.data, rng)
	c.age_days = 40 * Calendar.DAYS_PER_YEAR
	gs.start_session(c)
	gs.pending_event = ""
	gs.current_region = START_REGION
	c.add_item("spirit_stone", START_STONES)
	var wife := Npcs.spawn(gs.npcs, gs.data, rng, {"gender": "female", "age_years": 38, "region": START_REGION})
	Family.marry(c, wife, "wife")
	var kids: Array[CharacterData] = []
	for g in ["male", "female"]:
		var kid := Npcs.spawn(gs.npcs, gs.data, rng, {"gender": g, "age_years": CHILD_AGE, "region": START_REGION})
		kid.parents = [c.id, wife.id] as Array[String]
		c.children.append(kid.id)
		gs.npc_favor[kid.id] = 10
		kids.append(kid)
	gs.assign_training(kids[0].id, "profession", "alchemist")
	var row := {"age_a": -1, "age_b": -1, "match_day": -1, "candidates": 0, "wed": "none", "help_months": 0, "help_stones": 0,
		"grandchild_day": -1, "grandchildren": 0, "g6_day": -1, "g8_day": -1, "g_trained_day": -1, "g_match_day": -1, "alliances": 0, "refused": 0, "train_hint_shown": 0, "line_day": -1}
	var counts := {"now": 0, "help": 0, "stones": 0, "alliances": 0, "refused": 0}
	var on_post := func(text: String, _category: String) -> void:
		if text.contains("brings home"):
			counts["help"] += 1
			counts["stones"] += int(text.split(" brings home ")[1].split(" ")[0])
		elif text.begins_with("Your grandchild") and text.contains(" turns 6"):
			counts["g6"] = counts.get("g6", -1) if int(counts.get("g6", -1)) >= 0 else counts["now"]
		elif text.begins_with("Your grandchild") and text.contains(" turns 8"):
			counts["g8"] = counts.get("g8", -1) if int(counts.get("g8", -1)) >= 0 else counts["now"]
		elif text.contains("binds the"):
			counts["alliances"] += 1
		elif text.contains("Only your own") or text.contains("cannot be arranged"):
			counts["refused"] += 1
	bus.message_posted.connect(on_post)
	var start: int = clock.total_days
	while clock.total_days - start < days:
		var day: int = clock.total_days - start
		for i in 2:
			if int(row["age_a" if i == 0 else "age_b"]) < 0 and kids[i].age_years() >= int(gs.data.family.get("coming_of_age", 16)):
				row["age_a" if i == 0 else "age_b"] = day
		if int(row["match_day"]) < 0:
			var line := Guidance.child_training_hint(gs.player, gs.data, gs.npcs, gs.world_flags, clock.total_days)
			if line.contains("set them to"):  # the training line comes before the match line: a hint-following player takes it
				row["train_hint_shown"] += 1
				for kid in kids:
					if line.begins_with(kid.name):
						gs.assign_training(kid.id, "cultivate")
			if line.contains("arrange a match") and int(row["line_day"]) < 0:
				row["line_day"] = day
			if line.contains("arrange a match") or direct:
				for kid in kids:
					var cands := Family.child_match_candidates(gs.player, kid, gs.npcs, gs.data)
					if (direct or line.begins_with(kid.name)) and kid.age_years() >= int(gs.data.family.get("coming_of_age", 16)) and not cands.is_empty() and gs.player.item_count("spirit_stone") >= int(Family.child_match_rules(gs.data).get("gift_stones", 0)):
						row["candidates"] = cands.size()
						var before: int = gs.player.item_count("spirit_stone")
						gs.arrange_child_match(kid.id, cands[0])
						if not Family.living_spouses(kid, gs.npcs).is_empty():
							row["match_day"] = day
							row["wed"] = "paid %d" % (before - gs.player.item_count("spirit_stone"))
						break
		if int(row["grandchild_day"]) < 0 and Children.descendants(gs.player, gs.npcs).size() > gs.player.children.size():
			row["grandchild_day"] = day
		counts["now"] = day
		_third_generation(gs, row, day)
		var before_day: int = clock.total_days
		gs.cultivate(7)
		if clock.total_days == before_day:  # at the bottleneck: rest a week instead (the family loop is what is measured)
			gs._pass_time(7)
		if not gs.player.alive:
			break
	bus.message_posted.disconnect(on_post)
	row["g6_day"] = int(counts.get("g6", -1))
	row["g8_day"] = int(counts.get("g8", -1))
	row["grandchildren"] = Children.grandchild_ids(gs.player, gs.npcs).size()
	row["help_months"] = counts["help"]
	row["help_stones"] = counts["stones"]
	row["alliances"] = counts["alliances"]
	row["refused"] = counts["refused"]
	return row


## SIM-355: the third generation. When the training hint names a grandchild, assign the cheapest training offered
## (SIM-352's Training.assign with people); a grandchild of age is matched when the rules allow it.
static func _third_generation(gs: Node, row: Dictionary, day: int) -> void:
	var grand_ids := Children.grandchild_ids(gs.player, gs.npcs)
	if grand_ids.is_empty():
		return
	for gid in grand_ids:
		var g: CharacterData = gs.npcs.get(gid)
		if g == null or not g.alive:
			continue
		if trace_grandchild and g.age_years() >= 6 and day % 30 < 7 and int(row["g_trained_day"]) < 0:
			var today: int = gs.get_node("/root/GameClock").total_days
			var pick: Dictionary = Guidance._child_training_pick(gs.player, gs.data, gs.npcs, gs.npc_favor, gs.world_flags, today)
			var refusal := Training.check_assign(gs.player, g, "cultivate", "", gs.data, gs.npcs)
			print("  [trace d%d] grandchild %s age %d: card=%s | check_child='%s' check_assign(cultivate)='%s' | stones %d | child region %s, player region %s" % [
				day, g.name, g.age_years(), ("%s/%s: %s" % [pick["kind"], (pick["child"] as CharacterData).name, pick["line"]]) if not pick.is_empty() else "none",
				Training.check_child(gs.player, g, gs.npcs), refusal, gs.player.item_count("spirit_stone"), Npcs.region_of(g, gs.data), gs.current_region])
		if int(row["g_trained_day"]) < 0:
			var line := Guidance.child_training_hint(gs.player, gs.data, gs.npcs, gs.world_flags, gs.get_node("/root/GameClock").total_days)
			if line.contains(g.name) and line.contains("grandchild"):
				var best := ""
				var best_cost := 1 << 30
				for a in Training.assignments(gs.data):
					var prof := String(gs.data.professions.keys()[0]) if String(Training.assignment(gs.data, a).get("kind", "")) == "profession" else ""
					if Training.check_assign(gs.player, g, a, prof, gs.data, gs.npcs) == "" and Training.monthly_cost(gs.data, a) < best_cost:
						best = a
						best_cost = Training.monthly_cost(gs.data, a)
				if best != "":
					var prof2 := String(gs.data.professions.keys()[0]) if String(Training.assignment(gs.data, best).get("kind", "")) == "profession" else ""
					if Training.assign(gs.player, g, best, prof2, gs.data, gs.npcs)["ok"]:
						row["g_trained_day"] = day
		if int(row["g_match_day"]) < 0 and g.age_years() >= int(gs.data.family.get("coming_of_age", 16)):
			var cands := Family.child_match_candidates(gs.player, g, gs.npcs, gs.data)
			if not cands.is_empty():
				gs.arrange_child_match(g.id, cands[0])
				if not Family.living_spouses(g, gs.npcs).is_empty():
					row["g_match_day"] = day
