extends SceneTree
## A new Alchemist's first six months (QA-100): a fresh character in Qingshi Village takes up
## Alchemist on day 1, then follows the top hint it can act on for 180 days: gather the herb the
## hint names, craft and sell what it can refine, fill an open commission, otherwise meditate.
## Compared with the curious first-hour newcomer (tests/sim/first_hour.gd) at the same days.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/crafter_start.gd -- [seeds] [days] [--orders] [--prof=<id>]
## QA-109: --prof=<id> follows another craft (blacksmith, talisman_master, array_master, beast_tamer; default alchemist).
## QA-108: while the top hint is GUIDE-054's "You are still a mortal" line the crafter meditates that step instead of gathering
## or crafting (--no-nudge restores the old policy for before/after runs); the medians report the realm at day 120.
## QA-117: when GUIDE-066's buy hint shows, the crafter buys the missing bought-only ingredient for one craft (--no-buy restores the old policy).
## QA-127: --no-jobs restores the old policy of never taking odd jobs.
## QA-111: for an open order still short of an ingredient no gather place here yields, the crafter walks one route to a
## neighbouring region that does, gathers enough for the order there and walks back (--walk; off by default, it lowers the crafter's stones).
## QA-130: --ledger prints, per seed and as medians, where the stones went and came from (buys and sales by item id and region,
## commission pay, odd-job pay) and how many crafted goods are still held at the end.
## QA-124: --buy-travel: when the buy hint names a market in another region and the crafter can pay, it walks there, buys and walks back;
## --region=<id> starts the crafter in another region (needs the sim's gather/market there); trips are counted in the report.
## QA-107: --orders prints every commission (roll day, item, count, reward, days allowed, whether each ingredient
## was available nearby at roll time) with its fate and why the sim did not fill it.

const FirstHour := preload("res://tests/sim/first_hour.gd")
const CHECKPOINTS: Array[int] = [30, 90, 120, 180, 365]
var REGION := "qingshi_village"  ## QA-124: --region=<id> starts the crafter elsewhere
var _buy_travel := false  ## QA-124 (--buy-travel)
var _buy_trips := 0  ## QA-124: walks to a far market this life
var _prof := "alchemist"  ## QA-109: --prof=<id>
const STUCK_WEEK_DAYS := 7

var _gs: Node
var _clock: Node
var _orders_mode := false
var _follow_nudge := true  ## QA-108
var _follow_buy := true  ## QA-117
var _buy_any := false  ## QA-130 (--buy-any)
var _ledger_mode := false  ## QA-130
var _first_job_mode := false  ## SIM-445 (--first-job)
var _first_job_day := -1  ## SIM-445: day (1 = first) of the first house call done this life, -1 = none
var _life_start := 0  ## SIM-445: clock day this life began
var _ledger := {}  ## QA-130: "kind:item@region" -> stones (negative = spent) for this life
var _follow_walk := false  ## QA-111 (--walk)
var _trips := 0  ## QA-111: walks to a neighbouring region this life
var _tracked: Array[Dictionary] = []  ## QA-107: orders seen so far, with their fate
var _sold := {}  ## QA-107: item id -> units the sim sold this life
var _crafted_out := {}  ## QA-107: item id -> units crafted this life
var _met := {}  ## QA-119: encounter id -> times met across all seeds
var _met_seeds := {}  ## QA-119: encounter id -> seeds that met it at least once
var _seed_met := {}  ## QA-119: encounter ids met in the current seed


## QA-127: when GUIDE-047's odd-jobs line shows, work the craft for 30 days (--no-jobs restores the old policy).
var _follow_jobs := true


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _median(values: Array) -> float:
	if values.is_empty():
		return -1.0
	var sorted := values.duplicate()
	sorted.sort()
	return float(sorted[sorted.size() / 2])


func _sum(values: Array) -> int:
	var total := 0
	for v: int in values:
		total += v
	return total


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	_orders_mode = args.has("--orders")
	_follow_nudge = not args.has("--no-nudge")
	_follow_buy = not args.has("--no-buy")
	_follow_jobs = not args.has("--no-jobs")
	_follow_walk = args.has("--walk")
	_ledger_mode = args.has("--ledger")
	_first_job_mode = args.has("--first-job")
	_buy_any = args.has("--buy-any")
	_buy_travel = args.has("--buy-travel")
	for a in args:
		if String(a).begins_with("--region="):
			REGION = String(a).substr(9)
		if String(a).begins_with("--prof="):
			_prof = String(a).substr(7)
	var nums: Array = []
	for a in args:
		if not String(a).begins_with("--"):
			nums.append(a)
	var seeds := int(nums[0]) if nums.size() > 0 else 10
	var days := int(nums[1]) if nums.size() > 1 else 180
	_gs = root.get_node("GameState")
	_clock = root.get_node("GameClock")
	print("Crafter start: new %s in Qingshi Village, %d seeds, %d days" % [_prof, seeds, days])
	print("  seed  d30  d90 d180  crafted  comm(got/del)  rank  renown  gather% craft% meditate%  stuck-wk (faded)  curious(d30/d90/d180)  realm d90 | d180 | d365 (curious)  cult-hint-steps")
	var cols := {"d30": [], "d90": [], "r120": [], "d180": [], "crafted": [], "got": [], "delivered": [], "rank": [], "renown": [], "gather": [], "craft": [], "meditate": [], "stuck": [], "faded": [], "c30": [], "c90": [], "c180": [], "d365": [], "hint": [], "post": [], "stuck_post": [], "rank_gap": [], "trips": [], "buy_trips": []}
	var ledger_rows: Array = []
	var first_jobs: Array = []
	for s in range(1, seeds + 1):
		var base: Dictionary = FirstHour.play(_gs, _clock, s, maxi(6, days / 30), true)
		var cur: Array = base["stones"]
		var r := _crafter(s, days)
		var total := float(maxi(1, r["gather_days"] + r["craft_days"] + r["meditate_days"]))
		var cur_realms: Array = base["realms"]
		var realm_cols := "%s | %s | %s (%s | %s | %s)" % [r["realm90"], r["realm180"], r["realm365"], _at(cur_realms, 2), _at(cur_realms, 5), _at(cur_realms, 11)]
		if _first_job_mode:
			print("    SIM-445 seed %d first finished craft job: day %d" % [s, r["first_job"]])
			first_jobs.append(r["first_job"])
		if _ledger_mode:
			_print_ledger(s, r)
			ledger_rows.append(r["ledger"])
		print("  %4d %4d %4d %4d  %7d  %5d/%-5d  %4d  %6d  %6d%% %5d%% %8d%%  %8d (%5d)  %d/%d/%d  %s  %d" % [s, r["d30"], r["d90"], r["d180"], r["crafted"], r["got"], r["delivered"], r["rank"], r["renown"],
			100 * r["gather_days"] / total, 100 * r["craft_days"] / total, 100 * r["meditate_days"] / total, r["stuck"], r["faded"], cur[0], cur[2], cur[5], realm_cols, r["cult_hint"]])
		for k in ["d30", "d90", "d180", "crafted", "got", "delivered", "rank", "renown", "stuck", "faded"]:
			cols[k].append(r[k])
		if int(r["crafted"]) == 0:
			print("    QA-122: seed %d never crafted: started with %d stones, cheapest in-rank recipe needs %d (paper at shop price plus its own stones)" % [s, r["start_stones"], r["cheapest"]])
		cols["trips"].append(r["trips"])
		cols["buy_trips"].append(r["buy_trips"])
		cols["gather"].append(100.0 * r["gather_days"] / total)
		cols["craft"].append(100.0 * r["craft_days"] / total)
		cols["meditate"].append(100.0 * r["meditate_days"] / total)
		cols["r120"].append(0 if r["realm120"] == "Mortal" else 1)
		cols["c30"].append(cur[0])
		cols["c90"].append(cur[2])
		cols["c180"].append(cur[5])
		cols["d365"].append(r["d365"])
		cols["hint"].append(r["cult_hint"])
		cols["post"].append(r["crafted_post"])
		cols["stuck_post"].append(r["stuck_post"])
	print("  medians: stones d30/d90/d180 %d/%d/%d (curious %d/%d/%d), crafted %d, commissions got %d delivered %d, rank %d, renown %d" % [_median(cols["d30"]), _median(cols["d90"]), _median(cols["d180"]),
		_median(cols["c30"]), _median(cols["c90"]), _median(cols["c180"]), _median(cols["crafted"]), _median(cols["got"]), _median(cols["delivered"]), _median(cols["rank"]), _median(cols["renown"])])
	print("  medians: days gathering %d%% / crafting %d%% / meditating %d%%; weeks stuck (no hint, nothing to craft, nothing to deliver) median %d, max %d; of those the craft-now hint had faded (rank %d) in %d%%" % [_median(cols["gather"]), _median(cols["craft"]), _median(cols["meditate"]), _median(cols["stuck"]), cols["stuck"].max(), Guidance.CRAFT_HINT_MAX_RANK, 100 * _sum(cols["faded"]) / maxi(1, _sum(cols["stuck"]))])
	if days > 180:
		print("  medians past day 180: stones d180 -> d365 %d -> %d, crafts in days 181-%d %d (%.1f a month), weeks stuck after d180 median %d max %d" % [_median(cols["d180"]), _median(cols["d365"]), days, _median(cols["post"]), _median(cols["post"]) / ((days - 180) / 30.0), _median(cols["stuck_post"]), cols["stuck_post"].max()])
	var never := 0
	for n: int in cols["crafted"]:
		never += 1 if n == 0 else 0
	print("  QA-111: order walks %s; trips to a neighbouring region per seed: median %d, max %d" % ["followed" if _follow_walk else "off", _median(cols["trips"]), cols["trips"].max()])
	if _buy_travel:
		print("  QA-124: buy trips to a far market per seed: median %d, max %d" % [_median(cols["buy_trips"]), cols["buy_trips"].max()])
	print("  QA-117: buy hint %s; seeds that never crafted: %d of %d" % ["followed" if _follow_buy else "ignored", never, seeds])
	if _first_job_mode:
		print("  SIM-445: %s first craft job, median day %d (-1 = never), worst %d" % [_prof, _median(first_jobs), first_jobs.max()])
	if _ledger_mode:
		_print_ledger_medians(ledger_rows)
	var met_ids: Array = _met.keys()
	met_ids.sort()
	for id: String in met_ids:
		print("  QA-119: encounter %s met %d times in %d of %d seeds" % [id, _met[id], _met_seeds.get(id, 0), seeds])
	if not _met.has("road_talisman_peddler"):
		print("  QA-119: encounter road_talisman_peddler met 0 times in 0 of %d seeds" % seeds)
	print("  QA-108: seeds past Mortal by day 120: %d of %d (nudge %s)" % [_sum(cols["r120"]), seeds, "followed" if _follow_nudge else "ignored"])
	print("  steps where the top hint is about cultivating or a breakthrough: median %d, max %d" % [_median(cols["hint"]), cols["hint"].max()])
	quit()


## The month-end realm label of the curious run at index i ("-" if it ended sooner).
func _at(labels: Array, i: int) -> String:
	return String(labels[i]) if i < labels.size() else "-"


## One seeded crafter life: the counters dict.
func _crafter(seed_value: int, days: int) -> Dictionary:
	_gs.rng.seed = seed_value
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var c := CharacterFactory.create("Crafter", _gs.data, rng)
	_gs.start_session(c)
	_gs.pending_event = ""
	c.professions[_prof] = {"rank": 0, "xp": 0.0}
	Alchemy.grant_rank_recipes(c, _gs.data)
	var start: int = _clock.total_days
	var start_stones := c.item_count("spirit_stone")
	_life_start = _clock.total_days
	_first_job_day = -1
	_trips = 0
	_buy_trips = 0
	if _gs.current_region != REGION:
		_gs.current_region = REGION
		Exploration.visit(c, REGION)
	_ledger.clear()
	var out := {"start_stones": start_stones, "cheapest": _cheapest_craft_cost(c), "d30": 0, "d90": 0, "d120": 0, "d180": 0, "crafted": 0, "got": 0, "delivered": 0, "rank": 0, "renown": 0, "gather_days": 0, "craft_days": 0, "meditate_days": 0, "stuck": 0, "faded": 0, "d365": 0, "realm90": "-", "realm120": "-", "realm180": "-", "realm365": "-", "cult_hint": 0, "crafted_post": 0, "stuck_post": 0}
	var checkpoints := CHECKPOINTS.duplicate()
	_tracked.clear()
	_sold.clear()
	_crafted_out.clear()
	_seed_met.clear()
	while c.alive and _clock.total_days - start < days:
		var before: int = _clock.total_days
		_clear_pending()
		if _top_hint_is_cultivation(c):
			out["cult_hint"] += 1
		var crafted_before := LifeStats.get_stat(c, "items_crafted")
		var kind := _act(c)
		if _orders_mode:
			_track_orders(c, seed_value, start)
		if _clock.total_days - start >= 180:
			out["crafted_post"] += LifeStats.get_stat(c, "items_crafted") - crafted_before
		if kind == "stuck":
			out["stuck"] += 1
			if _clock.total_days - start >= 180:
				out["stuck_post"] += 1
			if Professions.rank_of(c, _prof) >= Guidance.CRAFT_HINT_MAX_RANK:
				out["faded"] += 1
			kind = "meditate"
		if _clock.total_days == before:  # a free action (selling, delivering) used no time: meditate the week
			kind = "meditate"
			_idle_week(c)
		out[kind + "_days"] += _clock.total_days - before
		while not checkpoints.is_empty() and _clock.total_days - start >= checkpoints[0]:
			out["d%d" % checkpoints[0]] = c.item_count("spirit_stone")
			if checkpoints[0] >= 90:
				out["realm%d" % checkpoints[0]] = Cultivation.realm_label(c, _gs.data)
			checkpoints.pop_front()
	for id: String in _seed_met:
		_met_seeds[id] = int(_met_seeds.get(id, 0)) + 1
	out["crafted"] = LifeStats.get_stat(c, "items_crafted")
	out["delivered"] = LifeStats.get_stat(c, "commissions_done")
	out["got"] = out["delivered"] + c.commissions.size()
	out["rank"] = Professions.rank_of(c, _prof)
	out["renown"] = Renown.value(c, REGION)
	out["trips"] = _trips
	out["buy_trips"] = _buy_trips
	out["ledger"] = _ledger.duplicate()
	out["first_job"] = _first_job_day
	out["held"] = _held_goods(c)
	if _orders_mode:
		_track_orders(c, seed_value, start)
		for t in _tracked:
			if t["fate"] == "":
				t["fate"] = "open at end"
				t["why"] = _why(c, t)
			print(_order_line(t))
	return out


## QA-130: adds stones (negative when spent) to the ledger under kind, item and the current region.
func _note(kind: String, item: String, stones: int) -> void:
	var key := "%s:%s@%s" % [kind, item, _gs.current_region]
	_ledger[key] = int(_ledger.get(key, 0)) + stones


## QA-130: units held at the end of the crafter's recipe outputs (and great outputs), item id -> count.
func _held_goods(c: CharacterData) -> Dictionary:
	var held := {}
	for recipe_id: String in Alchemy.known_recipes(c, _gs.data, _prof):
		for id in [String(_gs.data.recipes[recipe_id]["output"]["item"]), String(_gs.data.recipes[recipe_id].get("great_output", {}).get("item", ""))]:
			if id != "" and c.item_count(id) > 0:
				held[id] = c.item_count(id)
	return held


func _ledger_total(ledger: Dictionary, kind: String) -> int:
	var total := 0
	for key: String in ledger:
		if key.begins_with(kind + ":"):
			total += int(ledger[key])
	return total


func _print_ledger(seed_value: int, r: Dictionary) -> void:
	var keys: Array = r["ledger"].keys()
	keys.sort()
	var parts: PackedStringArray = []
	for k: String in keys:
		parts.append("%s %+d" % [k, r["ledger"][k]])
	print("    QA-130 seed %d ledger: %s; held at end: %s" % [seed_value, ", ".join(parts), str(r["held"])])


func _print_ledger_medians(rows: Array) -> void:
	var cols := {"bought": [], "sold": [], "commission": [], "oddjob": [], "deed": [], "chores": []}
	for ledger: Dictionary in rows:
		for kind: String in ["bought", "sold", "commission", "oddjob", "deed"]:
			cols[kind].append(_ledger_total(ledger, kind))
		cols["chores"].append(_ledger_total(ledger, "oddjob") + _ledger_total(ledger, "chore") + _ledger_total(ledger, "deed"))  # SIM-390/406: odd jobs plus deed pay
	print("  QA-130 medians (stones): spent buying %d, earned selling %d, commission pay %d, odd-job pay %d, deed pay %d, chores %d" % [_median(cols["bought"]), _median(cols["sold"]), _median(cols["commission"]), _median(cols["oddjob"]), _median(cols["deed"]), _median(cols["chores"])])


## QA-107: notes new orders in the pack and closes the ones that left it (delivered or lapsed).
func _track_orders(c: CharacterData, seed_value: int, start: int) -> void:
	var done := LifeStats.get_stat(c, "commissions_done")
	for order in c.commissions:
		var known := false
		for t in _tracked:
			if t["due"] == int(order["due_day"]) and t["recipe"] == String(order["recipe"]) and t["fate"] == "":
				known = true
		if known:
			continue
		var nearby := []
		var recipe: Dictionary = _gs.data.recipes[String(order["recipe"])]
		for ing: String in recipe["ingredients"]:
			if ing != "spirit_stone":
				nearby.append("%s:%s" % [ing, _where(c, ing)])
		_tracked.append({"seed": seed_value, "day": _clock.total_days - start, "item": String(order["item"]), "recipe": String(order["recipe"]), "count": int(order["count"]),
			"reward": int(order["reward"]), "allowed": int(order["due_day"]) - _clock.total_days, "due": int(order["due_day"]), "near": nearby,
			"sold0": int(_sold.get(String(order["item"]), 0)), "made0": int(_crafted_out.get(String(order["item"]), 0)), "fate": "", "why": "", "done0": done})
	for t in _tracked:
		if t["fate"] != "":
			continue
		var still := false
		for order in c.commissions:
			if t["due"] == int(order["due_day"]) and t["recipe"] == String(order["recipe"]):
				still = true
		if still:
			continue
		if done > int(t["done0"]) and _clock.total_days - start <= t["day"] + t["allowed"]:
			t["fate"] = "delivered d%d" % (_clock.total_days - start)
			t["done0"] = done
		else:
			t["fate"] = "lapsed d%d" % (_clock.total_days - start)
			t["why"] = _why(c, t)


## QA-107: the reason the sim did not fill an order, from what happened between its roll and now.
func _why(c: CharacterData, t: Dictionary) -> String:
	var item := String(t["item"])
	var made := int(_crafted_out.get(item, 0)) - int(t["made0"])
	var sold := int(_sold.get(item, 0)) - int(t["sold0"])
	var recipe: Dictionary = _gs.data.recipes[String(t["recipe"])]
	var per := maxi(1, int(recipe["output"].get("count", 1)))
	if made == 0:
		return "never crafted (needs %d crafts; allowed %d days)" % [ceili(float(t["count"]) / per), t["allowed"]]
	if sold > 0:
		return "crafted %d, sold %d (sim sold order goods)" % [made, sold]
	if made < int(t["count"]):
		return "crafted %d of %d, ran out of days" % [made, t["count"]]
	return "crafted %d, held %d but not delivered" % [made, c.item_count(item)]


## QA-107: where the crafter can get an ingredient: "here" (a gather place in the sim's region, with its per-gather chance),
## "nearby" (a neighbouring region or a merchant, which the sim never visits), or "nowhere".
func _where(c: CharacterData, item_id: String) -> String:
	for place: Dictionary in _gs.data.regions[REGION].get("places", []):
		if String(place.get("type", "")) != "gather":
			continue
		var total := 0.0
		var hit := 0.0
		for entry: Dictionary in Exploration.gather_table_for(c, _gs.data, place.get("gather_table", [])):
			total += float(entry.get("weight", 0))
			if String(entry.get("item", "")) == item_id:
				hit += float(entry.get("weight", 0))
		if hit > 0.0:
			return "here(%d%%/%dd)" % [roundi(100.0 * hit / total), int(place.get("gather_days", 1))]
	return "elsewhere" if Guidance.available_nearby(c, _gs.data, item_id, REGION) else "nowhere"


func _order_line(t: Dictionary) -> String:
	var market: int = int(t["count"]) * Items.sell_price(_gs.data, String(t["item"]))
	return "    order seed %d day %d: %dx %s reward %d (market %d), %d days, %s -> %s%s" % [t["seed"], t["day"], t["count"], t["item"], t["reward"], market, t["allowed"], " ".join(t["near"]), t["fate"], " (%s)" % t["why"] if t["why"] != "" else ""]


## QA-104: is the top hint here a meditation or breakthrough line?
func _top_hint_is_cultivation(c: CharacterData) -> bool:
	var hints: PackedStringArray = Guidance.hints(c, _gs.data, 1.0, 1, {}, _gs.world_flags, REGION, _clock.total_days)
	if hints.is_empty():
		return false
	var text := hints[0].to_lower()
	return text.contains("meditat") or text.contains("breakthrough") or text.contains("cultivat")


## QA-108: is the top hint GUIDE-054's "You are still a mortal" line?
func _top_hint_is_mortal_nudge(c: CharacterData) -> bool:
	var hints: PackedStringArray = Guidance.hints(c, _gs.data, 1.0, 1, {}, _gs.world_flags, REGION, _clock.total_days)
	return not hints.is_empty() and hints[0].begins_with("You are still a mortal")


## A week with nothing better to do: meditate, or at a bottleneck try the breakthrough and then walk about (exploring takes time).
func _idle_week(c: CharacterData) -> void:
	var before: int = _clock.total_days
	_gs.cultivate(STUCK_WEEK_DAYS, Guidance.best_qi_in_region(c, _gs.data, REGION, _gs.world_flags).get("density", 1.0))
	if _clock.total_days > before:
		return
	if Cultivation.can_attempt_breakthrough(c, _gs.data):
		_gs.attempt_breakthrough()
	if _clock.total_days == before and c.alive:
		_gs.explore()


## Answers whatever blocks actions (an encounter, or a threat the crafter slips away from).
func _clear_pending() -> void:
	if _gs.pending_encounter != "":
		var id: String = _gs.pending_encounter
		_met[id] = int(_met.get(id, 0)) + 1
		_seed_met[id] = true
		_gs.choose_encounter(0)
	if _gs.pending_threat != "":
		_gs.face_threat(false)


## QA-122: stones the cheapest in-rank recipe costs (its own stones plus other ingredients at shop price), ignoring what is held.
func _cheapest_craft_cost(c: CharacterData) -> int:
	var best := -1
	for recipe_id: String in Alchemy.known_recipes(c, _gs.data, _prof):
		var recipe: Dictionary = _gs.data.recipes[recipe_id]
		if int(recipe.get("min_rank", 0)) > Professions.rank_of(c, _prof):
			continue
		var cost := 0
		for ing: String in recipe["ingredients"]:
			var n := int(recipe["ingredients"][ing])
			cost += n if ing == "spirit_stone" else Reputation.buy_price(c, _gs.data, ing, "", 1.0) * n
		best = cost if best < 0 else mini(best, cost)
	return best


## One decision: returns "gather", "craft", "meditate" or "stuck" (nothing to act on).
func _act(c: CharacterData) -> String:
	_deliver_open(c)
	if _follow_nudge and _top_hint_is_mortal_nudge(c):
		_idle_week(c)
		return "meditate"
	if _follow_nudge and c.realm_index == 0 and Cultivation.can_attempt_breakthrough(c, _gs.data):  # the nudge's next line: step into Qi Refining
		_gs.attempt_breakthrough()
		return "meditate"
	if _follow_buy and Guidance.buy_ingredient_hint(c, _gs.data, REGION) != "":
		_buy_for_hint(c)
	if _follow_jobs and _take_house_call(c):  # SIM-418: any open house call whose cooldown has passed, poor or not (--no-jobs turns it off)
		return "meditate"
	var recipe_id := _best_craftable(c)
	if recipe_id == "" and _follow_jobs and _has_odd_jobs_hint(c):
		var stones := c.item_count("spirit_stone")
		_gs.work_profession(_prof, 30)
		_note("oddjob", _prof, c.item_count("spirit_stone") - stones)
		return "meditate"
	if recipe_id != "":
		var out_item := String(_gs.data.recipes[recipe_id]["output"]["item"])
		var had := c.item_count(out_item)
		_gs.refine(recipe_id)
		_crafted_out[out_item] = int(_crafted_out.get(out_item, 0)) + maxi(0, c.item_count(out_item) - had)
		_deliver_open(c)
		_sell_surplus(c)
		return "craft"
	if _follow_walk and _walk_for_order(c):
		return "gather"
	if _gather_for_order(c) or _gather_hinted(c):
		return "gather"
	return "stuck" if Guidance.herb_here_hint(c, _gs.data, REGION) == "" else "meditate"


## SIM-406: performs the best paid deed here whose `requires.profession` is the followed craft (a Doctor's house call) and is open now.
## The pay lands in the ledger as "deed". False when none is open.
func _take_house_call(c: CharacterData) -> bool:
	var best := ""
	var best_stones := 0
	for giver: Dictionary in Earnings.deed_givers(_gs.data, _gs.current_region, _gs.world_flags, _clock.total_days):
		for opt: Dictionary in Deeds.options(c, _gs.data, String(giver["context"]), _gs.world_flags, _clock.total_days):
			var deed: Dictionary = opt["deed"]
			var need: Variant = deed.get("requires", {}).get("profession", null)
			if opt["disabled"] or not need is Dictionary or String(need.get("id", "")) != _prof:
				continue
			var stones := int(deed.get("effects", {}).get("items", {}).get("spirit_stone", 0))
			if stones > best_stones:
				best_stones = stones
				best = String(deed["id"])
	if best == "":
		return false
	var had := c.item_count("spirit_stone")
	_gs.perform_deed(best)
	_note("deed", best, c.item_count("spirit_stone") - had)
	if _first_job_day < 0:
		_first_job_day = _clock.total_days - _life_start + 1
	return true


## QA-127: is GUIDE-047's odd-jobs line among the hints?
func _has_odd_jobs_hint(c: CharacterData) -> bool:
	for h in Guidance.hints(c, _gs.data, 1.0, 8, {}, _gs.world_flags, REGION, _clock.total_days):
		if String(h).begins_with("Short of stones? Odd jobs") or String(h).begins_with("House call:"):  # SIM-406: SIM-400's house-call line
			return true
	return false


## QA-117: follows GUIDE-066's buy hint: buys what the first in-rank recipe lacks (QA-130: of the followed craft only, not every profession the character holds;
## --buy-any restores buying for all of them) (bought-only, sold in this region) for one craft, stones allowing.
func _buy_for_hint(c: CharacterData) -> void:
	for prof_id: String in _gs.data.professions:
		if not c.professions.has(prof_id) or (prof_id != _prof and not _buy_any):
			continue
		for recipe_id: String in Alchemy.known_recipes(c, _gs.data, prof_id):
			var recipe: Dictionary = _gs.data.recipes[recipe_id]
			if int(recipe.get("min_rank", 0)) > Professions.rank_of(c, prof_id):
				continue
			var need := {}
			var market := ""  ## QA-124: the far region that sells the paper ("" = this one)
			for ing: String in recipe["ingredients"]:
				var short: int = int(recipe["ingredients"][ing]) - c.item_count(ing)
				if ing != "spirit_stone" and short > 0:
					if Guidance.merchant_selling(_gs.data, REGION, ing) == "":
						if not _buy_travel:
							need.clear()
							break
						var far := Guidance.nearest_selling(c, _gs.data, REGION, func(r: String) -> String: return Guidance.merchant_selling(_gs.data, r, ing))
						if far.is_empty() or (market != "" and market != String(far["region_id"])):
							need.clear()
							break
						market = String(far["region_id"])
					need[ing] = short
			if need.is_empty():
				continue
			var cost := int(recipe["ingredients"].get("spirit_stone", 0))  # QA-122: the recipe's own stones come on top of the paper
			for ing: String in need:
				cost += Reputation.buy_price(c, _gs.data, ing, "", _gs.buy_multiplier()) * int(need[ing])
			if c.item_count("spirit_stone") < cost:
				continue
			if market != "":
				_gs.travel(market)
				if _gs.current_region != market:
					return
				_buy_trips += 1
			for ing: String in need:
				var stones := c.item_count("spirit_stone")
				_gs.buy_item(ing, "", need[ing])
				_note("bought", ing, c.item_count("spirit_stone") - stones)
			if market != "":
				_gs.travel(REGION)
			return


func _deliver_open(c: CharacterData) -> void:
	for i in range(c.commissions.size() - 1, -1, -1):
		if Commissions.check_deliver(c, _gs.data, i) == "":
			var stones := c.item_count("spirit_stone")
			var item := String(c.commissions[i]["item"])
			_gs.deliver_commission(i)
			_note("commission", item, c.item_count("spirit_stone") - stones)


## Sells crafted output no open commission still wants.
func _sell_surplus(c: CharacterData) -> void:
	var wanted := {}
	for order in c.commissions:
		wanted[String(order["item"])] = true
	for recipe_id: String in Alchemy.known_recipes(c, _gs.data, _prof):
		var item_id := String(_gs.data.recipes[recipe_id]["output"]["item"])
		var great := String(_gs.data.recipes[recipe_id].get("great_output", {}).get("item", ""))
		for id in [item_id, great]:
			if id != "" and not wanted.has(id) and c.item_count(id) > 0:
				_sold[id] = int(_sold.get(id, 0)) + c.item_count(id)
				var stones := c.item_count("spirit_stone")
				_gs.sell_item(id, c.item_count(id))
				_note("sold", id, c.item_count("spirit_stone") - stones)


## The craftable recipe that leaves the most stones (output value minus ingredients bought at shop price), preferring one an open order wants.
func _best_craftable(c: CharacterData) -> String:
	var best := ""
	var best_score := -1.0e9
	for recipe_id: String in Guidance.craftable_now(c, _gs.data):
		if Professions.rank_of(c, String(_gs.data.recipes[recipe_id]["profession"])) < 0:
			continue
		var recipe: Dictionary = _gs.data.recipes[recipe_id]
		var score := float(int(recipe["output"].get("count", 1)) * Items.sell_price(_gs.data, String(recipe["output"]["item"])))
		for order in c.commissions:
			if String(order["recipe"]) == recipe_id:
				score += float(order["reward"])
		if score > best_score:
			best_score = score
			best = recipe_id
	return best


## Follows GUIDE-052's order line: gathers here the first ingredient an open order still lacks. False if none.
func _gather_for_order(c: CharacterData) -> bool:
	for order in c.commissions:
		var line := Commissions.missing_line(c, _gs.data, order, REGION, _clock.total_days)
		if not line.begins_with("Needs "):
			continue
		for id: String in _gs.data.items:
			if line.begins_with("Needs %s" % String(_gs.data.items[id].get("name", ""))) and _gather_item(c, id):
				return true
	return false


## QA-111: an open order short of an ingredient no place here yields: walks one route to a region that yields it,
## gathers up to what the order needs (at most 12 gathers, never past the deadline) and walks home. False if no trip was made.
func _walk_for_order(c: CharacterData) -> bool:
	for order in c.commissions:
		var id := _short_elsewhere(c, order)
		if id == "":
			continue
		for route: Dictionary in Exploration.routes(c, _gs.data, REGION):
			if not route["ok"] or not _yields(c, String(route["to"]), id):
				continue
			var left := Commissions.days_left(order, _clock.total_days)
			if 2 * int(route["days"]) >= left:
				continue
			var dest := String(route["to"])
			_gs.travel(dest)
			if _gs.current_region != dest:
				return false
			_trips += 1
			var recipe: Dictionary = _gs.data.recipes[String(order["recipe"])]
			var per := maxi(1, int(recipe["output"].get("count", 1)))
			var want := int(recipe["ingredients"][id]) * ceili(float(int(order["count"]) - c.item_count(String(order["item"]))) / per)
			var gathers := 0
			while c.alive and c.item_count(id) < want and gathers < 12 and _clock.total_days + int(route["days"]) < int(order["due_day"]):
				_gather_item(c, id, dest)
				gathers += 1
			_gs.travel(REGION)
			return true
	return false


## The first ingredient the order still lacks that no gather place in the sim's region yields ("" if none).
func _short_elsewhere(c: CharacterData, order: Dictionary) -> String:
	if Commissions.short_ingredient(c, _gs.data, order) == "":
		return ""
	var recipe: Dictionary = _gs.data.recipes[String(order["recipe"])]
	var per := maxi(1, int(recipe["output"].get("count", 1)))
	var crafts := ceili(float(int(order["count"]) - c.item_count(String(order["item"]))) / per)
	for id: String in recipe["ingredients"]:
		if id != "spirit_stone" and c.item_count(id) < int(recipe["ingredients"][id]) * crafts and not _yields(c, REGION, id):
			return id
	return ""


func _yields(c: CharacterData, region_id: String, item_id: String) -> bool:
	for place: Dictionary in _gs.data.regions[region_id].get("places", []):
		if String(place.get("type", "")) != "gather":
			continue
		for entry: Dictionary in Exploration.gather_table_for(c, _gs.data, place.get("gather_table", [])):
			if String(entry.get("item", "")) == item_id:
				return true
	return false


## Gathers at the place in `region_id` (default: the sim's own) that yields item_id. False if there is none.
func _gather_item(_c: CharacterData, item_id: String, region_id: String = REGION) -> bool:
	for place: Dictionary in _gs.data.regions[region_id].get("places", []):
		if String(place.get("type", "")) != "gather":
			continue
		for entry: Dictionary in Exploration.gather_table_for(_c, _gs.data, place.get("gather_table", [])):
			if String(entry.get("item", "")) == item_id:
				_gs.gather(place["gather_table"], maxi(1, int(place.get("gather_days", 1))))
				return true
	return false


## Follows the GUIDE-042 hint: gathers at the place here that yields the first short ingredient. False if there is no hint.
func _gather_hinted(c: CharacterData) -> bool:
	if Guidance.herb_here_hint(c, _gs.data, REGION) == "":
		return false
	for recipe_id: String in _gs.data.recipes:
		var recipe: Dictionary = _gs.data.recipes[recipe_id]
		if String(recipe["profession"]) != _prof or not Alchemy.knows(c, _gs.data, recipe_id) or int(recipe.get("min_rank", 0)) > Professions.rank_of(c, _prof):
			continue
		for item_id: String in recipe["ingredients"]:
			if c.item_count(item_id) >= int(recipe["ingredients"][item_id]):
				continue
			for place: Dictionary in _gs.data.regions[REGION].get("places", []):
				if String(place.get("type", "")) != "gather":
					continue
				for entry: Dictionary in Exploration.gather_table_for(c, _gs.data, place.get("gather_table", [])):
					if String(entry.get("item", "")) == item_id:
						_gs.gather(place["gather_table"], maxi(1, int(place.get("gather_days", 1))))
						return true
	return false
