class_name Deeds
extends RefCounted
## Moral choices (helping, robbing, killing...). Definitions in data/deeds.json.


static func available(data: GameData, context: String, flags: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for deed: Dictionary in data.deeds.values():
		if deed.get("context", "") != context:
			continue
		var blocker: String = deed.get("blocked_by_flag", "")
		if blocker != "" and flags.get(blocker, false):
			continue
		result.append(deed)
	return result


## GUIDE-230: whether `deed` comes back after it is done: a `cooldown_days` deed that is not `once`,
## or one whose own `blocked_by_flag` is a flag its effects set for only `flag_days`. One-time deeds never repeat.
static func is_repeatable(deed: Dictionary) -> bool:
	if bool(deed.get("once", false)):
		return false
	if int(deed.get("cooldown_days", 0)) >= 1:
		return true
	var blocker := String(deed.get("blocked_by_flag", ""))
	var effects: Dictionary = deed.get("effects", {})
	return blocker != "" and int(effects.get("flag_days", 0)) >= 1 and Effects.flag_list(effects.get("set_flag", "")).has(blocker)


## Why `c` cannot perform `deed` right now, or "". Optional `requires`
## ({min_realm, min_alignment, max_alignment, flag}, like encounter choices),
## the deed's effects must be payable, and `cooldown_days` / `once` (see
## data/deeds.json) block repeats; `today` is the GameClock day.
static func check(c: CharacterData, data: GameData, deed: Dictionary, flags: Dictionary, today: int = 0) -> String:
	var id := String(deed.get("id", ""))
	if c.deed_days.has(id):
		if bool(deed.get("once", false)):
			return "You have already done this."
		var left := cooldown_left(c, deed, today)
		if left > 0:
			return "You did this recently. Try again in %d days." % left
	var prof_need := _profession_need(deed)
	if not prof_need.is_empty():
		var prof_id := String(prof_need["id"])
		if not data.professions.has(prof_id):
			return "Needs a profession."
		if not c.professions.has(prof_id):
			return "Needs %s." % String(data.professions[prof_id].name)
		var min_rank := int(prof_need.get("min_rank", 0))
		if Professions.rank_of(c, prof_id) < min_rank:
			return "Needs %s %s." % [String(data.profession_rank_names[clampi(min_rank, 0, Professions.max_rank(data))]), String(data.professions[prof_id].name)]
	var need := String(deed.get("requires", {}).get("sect", ""))
	if need != "":
		if c.is_rogue() or (need != "any" and String(c.sect["id"]) != need):
			return "Only disciples of the %s may do this." % String(data.sects[need].name) if data.sects.has(need) else "Only sect disciples may do this."
	var bring := _missing_items(c, data, deed)
	if bring != "":
		return bring
	return Exploration.check_choice(c, data, deed, flags, today)


## SIM-428: 'Bring 1 Bone-Setting Salve (have 0).' for the first of `requires.items` that `c` lacks, else "".
static func _missing_items(c: CharacterData, data: GameData, deed: Dictionary) -> String:
	var items: Dictionary = deed.get("requires", {}).get("items", {})
	for item_id: String in items:
		var need := int(items[item_id])
		var have := c.item_count(item_id)
		if have < need:
			var label := String(data.items.get(item_id, {}).get("name", item_id))
			return "Bring %d %s (have %d)." % [need, Text.plural(label, need), have]
	return ""


## SIM-400: `requires.profession` ({id, min_rank}) of `deed`, {} when it has none.
static func _profession_need(deed: Dictionary) -> Dictionary:
	var v: Variant = deed.get("requires", {}).get("profession", {})
	return v if v is Dictionary else {}


## SIM-400: false when `deed` needs a profession `c` has not taken up (the menu hides it then).
static func visible_to(c: CharacterData, deed: Dictionary) -> bool:
	var need := _profession_need(deed)
	return need.is_empty() or c.professions.has(String(need.get("id", "")))


## WU-876: the profession id of the first deed at `context` that hangs on a craft `c` practises and can do now
## (rank met, cooldown passed, every other requirement met), "" when there is none.
static func craft_offer(c: CharacterData, data: GameData, context: String, flags: Dictionary, today: int = 0) -> String:
	for deed in available(data, context, flags):
		var need := _profession_need(deed)
		if need.is_empty() or not visible_to(c, deed):
			continue
		if check(c, data, deed, flags, today) == "":
			return String(need.get("id", ""))
	return ""


const REGULAR_AFTER := 2  ## SIM-431: finished jobs for one giver before the 3rd pays extra
const REGULAR_BONUS := 0.2
## SIM-437: favor a named NPC giver gains per finished craft job.
const CRAFT_FAVOR := 3


## SIM-431: the giver context of a craft deed ("" for any deed that hangs on no profession).
static func craft_client_context(deed: Dictionary) -> String:
	return String(deed.get("context", "")) if not _profession_need(deed).is_empty() else ""


## SIM-437: the named NPC (an entry of data.npcs whose `deed_context` is the deed's context) a craft job is done for;
## "" for a non-craft deed and for place givers (boards, the headman's seat) that are no data.npcs entry.
static func craft_giver_npc(data: GameData, deed: Dictionary) -> String:
	var ctx := craft_client_context(deed)
	if ctx == "":
		return ""
	for npc_id: String in data.npcs:
		if String((data.npcs[npc_id] as Dictionary).get("deed_context", "")) == ctx:
			return npc_id
	return ""


## SIM-431: true once `c` has finished REGULAR_AFTER craft jobs for the giver `context`.
static func is_regular_client(c: CharacterData, context: String) -> bool:
	return int(c.craft_clients.get(context, 0)) >= REGULAR_AFTER


## SIM-426: every craft job `c` could take up across the world: one row per deed hanging on a craft `c` practises
## at a deed giver in any region, {deed_id, name, giver, region_id, region, profession, ready, days_left, reason}.
## Deeds above `c`'s craft rank are left out (not work for them yet). Ready first, then fewest days left, then region.
## SIM-436: with `from_region` set every row also carries `days_away` (0 in that region, else the route days, -1 when
## unreachable) and the order is: ready here, ready elsewhere by days_away, then waiting rows as before.
static func craft_jobs(c: CharacterData, data: GameData, flags: Dictionary, today: int, from_region: String = "") -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var seen: Dictionary = {}
	for region_id: String in data.regions:
		for giver: Dictionary in Earnings.deed_givers(data, region_id, flags, today):
			for deed in available(data, String(giver["context"]), flags):
				var need := _profession_need(deed)
				if need.is_empty() or not visible_to(c, deed):
					continue
				var prof_id := String(need.get("id", ""))
				if Professions.rank_of(c, prof_id) < int(need.get("min_rank", 0)):
					continue
				var key := "%s|%s|%s" % [region_id, String(giver["name"]), String(deed.get("id", ""))]
				if seen.has(key):
					continue
				seen[key] = true
				var reason := check(c, data, deed, flags, today)
				rows.append({"deed_id": String(deed.get("id", "")), "name": String(deed.get("name", "")), "giver": String(giver["name"]),
					"region_id": region_id, "region": Places.short_region_name(data, region_id), "profession": prof_id,
					"ready": reason == "", "days_left": cooldown_left(c, deed, today), "reason": reason,
					"needs": _missing_items(c, data, deed),
					"regular": is_regular_client(c, String(deed.get("context", "")))})
				if from_region != "":
					rows[rows.size() - 1]["days_away"] = 0 if region_id == from_region else Guidance.route_days(c, data, from_region, region_id)
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if bool(a["ready"]) != bool(b["ready"]):
			return bool(a["ready"])
		if from_region != "" and bool(a["ready"]):
			var da := int(a["days_away"])
			var db := int(b["days_away"])
			da = 9999 if da < 0 else da
			db = 9999 if db < 0 else db
			if da != db:
				return da < db
		if int(a["days_left"]) != int(b["days_left"]):
			return int(a["days_left"]) < int(b["days_left"])
		return String(a["region"]) < String(b["region"]))
	return rows


## SIM-436: one shared wording for a `craft_jobs` row: 'ready', 'ready · 10 days away', 'in 3 days' or the need text.
static func craft_job_caption(row: Dictionary) -> String:
	var needs := String(row.get("needs", ""))
	if needs != "":
		return needs
	if bool(row.get("ready", false)):
		var away := int(row.get("days_away", 0))
		if away > 0:
			return "ready · %d %s away" % [away, "day" if away == 1 else "days"]
		return "ready"
	var d := int(row.get("days_left", 0))
	if d > 0:
		return "in %d %s" % [d, "day" if d == 1 else "days"]
	return String(row.get("reason", "not ready"))


## SIM-439: regular clients whose craft job came off cooldown in (day_before, today]: one row per job,
## {deed_id, giver, region_id, region, text}. Skips jobs in `here_region` (the bubble already shows), jobs whose
## `needs` are unmet, and anything not ready today. No rng.
static func regular_calls_due(c: CharacterData, data: GameData, flags: Dictionary, day_before: int, today: int, here_region: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Dictionary in craft_jobs(c, data, flags, today):
		if not bool(row["regular"]) or not bool(row["ready"]) or String(row["needs"]) != "":
			continue
		if String(row["region_id"]) == here_region:
			continue
		var deed: Dictionary = data.deeds.get(String(row["deed_id"]), {})
		var id := String(row["deed_id"])
		var cooldown := int(deed.get("cooldown_days", 0))
		if cooldown <= 0 or bool(deed.get("once", false)) or not c.deed_days.has(id):
			continue
		var ready_day := int(c.deed_days[id]) + cooldown
		if ready_day <= day_before or ready_day > today:
			continue
		out.append({"deed_id": id, "giver": String(row["giver"]), "region_id": String(row["region_id"]), "region": String(row["region"]),
			"text": "%s in %s has work for a %s again: %s." % [String(row["giver"]), String(row["region"]),
				(data.professions[String(row["profession"])] as ProfessionDef).name, String(row["name"])]})
	return out


## SIM-426: how many of `craft_jobs` are ready to do in `region_id` (for the map).
static func craft_jobs_ready_in(c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String) -> int:
	var n := 0
	for row: Dictionary in craft_jobs(c, data, flags, today):
		if bool(row["ready"]) and String(row["region_id"]) == region_id:
			n += 1
	return n


## Days until `deed` can be repeated (0 when ready, once-only or no cooldown).
static func cooldown_left(c: CharacterData, deed: Dictionary, today: int) -> int:
	var id := String(deed.get("id", ""))
	var cooldown := int(deed.get("cooldown_days", 0))
	if not c.deed_days.has(id) or cooldown <= 0 or bool(deed.get("once", false)):
		return 0
	return maxi(0, int(c.deed_days[id]) + cooldown - today)


## The deeds offered at `context` for `c`:
## [{deed, disabled, reason, danger, lethal}]; `danger` is Combat.danger_label of the
## deed's `enemy` ("" if the deed has no fight).
static func options(c: CharacterData, data: GameData, context: String, flags: Dictionary, today: int = 0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for deed in available(data, context, flags):
		if not visible_to(c, deed):
			continue
		var reason := check(c, data, deed, flags, today)
		var enemy_id := String(deed.get("enemy", ""))
		var danger := Appraisal.danger_text(c, data, data.enemies[enemy_id]) if data.enemies.has(enemy_id) else ""
		var lethal := data.enemies.has(enemy_id) and bool(data.enemies[enemy_id].get("lethal", false))
		out.append({"deed": deed, "disabled": reason != "", "reason": reason, "danger": danger, "lethal": lethal})
	return out


## Load errors for deeds.json.
static func validate(data: GameData) -> PackedStringArray:
	var errors: PackedStringArray = []
	for deed: Dictionary in data.deeds.values():
		for item_id in deed.get("effects", {}).get("items", {}):
			if not data.items.has(item_id):
				errors.append("Deed '%s' references unknown item '%s'" % [deed["id"], item_id])
		if deed.has("enemy") and not data.enemies.has(String(deed["enemy"])):
			errors.append("Deed '%s' references unknown enemy '%s'" % [deed["id"], deed["enemy"]])
		if deed.has("cooldown_days") and int(deed["cooldown_days"]) < 1:
			errors.append("Deed '%s' needs cooldown_days >= 1" % deed["id"])
		var req: Dictionary = deed.get("requires", {})
		for key in req:
			if not key in ["min_realm", "min_alignment", "max_alignment", "flag", "sect", "profession", "items"]:
				errors.append("Deed '%s' has unknown requirement '%s'" % [deed["id"], key])
		if req.has("sect") and String(req["sect"]) != "any" and not data.sects.has(String(req["sect"])):
			errors.append("Deed '%s' has unknown sect '%s'" % [deed["id"], req["sect"]])
		if req.has("profession"):
			var pr: Variant = req["profession"]
			if not pr is Dictionary or not data.professions.has(String(pr.get("id", ""))):
				errors.append("Deed '%s' has unknown profession requirement" % deed["id"])
			elif int(pr.get("min_rank", 0)) < 0 or int(pr.get("min_rank", 0)) > Professions.max_rank(data):
				errors.append("Deed '%s' has a bad profession min_rank" % deed["id"])
		if req.has("items"):
			var ri: Variant = req["items"]
			if not ri is Dictionary or (ri as Dictionary).is_empty():
				errors.append("Deed '%s' requires.items must be a non-empty dictionary" % deed["id"])
			else:
				for item_id: String in ri:
					if not data.items.has(item_id):
						errors.append("Deed '%s' requires unknown item '%s'" % [deed["id"], item_id])
					elif typeof(ri[item_id]) not in [TYPE_INT, TYPE_FLOAT] or int(ri[item_id]) < 1 or float(ri[item_id]) != float(int(ri[item_id])):
						errors.append("Deed '%s' requires.items count for '%s' must be an int >= 1" % [deed["id"], item_id])
		if req.has("min_realm") and data.realm_index_of(String(req["min_realm"])) < 0:
			errors.append("Deed '%s' has unknown min_realm '%s'" % [deed["id"], req["min_realm"]])
	return errors


## Applies the deed's effects. The caller fights the deed's `enemy` first
## (and only calls this on a win). Returns {ok, reason, notes, days}.
static func perform(c: CharacterData, data: GameData, deed_id: String, flags: Dictionary, today: int = 0) -> Dictionary:
	var deed: Dictionary = data.deeds.get(deed_id, {})
	if deed.is_empty():
		return {"ok": false, "reason": "Unknown deed.", "notes": PackedStringArray(), "days": 0}
	var effects: Dictionary = deed.get("effects", {})
	var reason := check(c, data, deed, flags, today)
	if reason != "":
		return {"ok": false, "reason": reason, "notes": PackedStringArray(), "days": 0}
	var bring: Dictionary = deed.get("requires", {}).get("items", {})
	for item_id: String in bring:  # SIM-428: the crafted thing is handed over
		c.add_item(item_id, -int(bring[item_id]))
	var notes := Effects.apply(c, data, effects, flags)
	var client := craft_client_context(deed)  # SIM-431: a regular client pays a little more
	if client != "":
		var base := int((effects.get("items", {}) as Dictionary).get("spirit_stone", 0))
		if base > 0 and is_regular_client(c, client):
			var extra := maxi(1, roundi(base * REGULAR_BONUS))
			c.add_item("spirit_stone", extra)
			notes.append("a regular client: +%d stones" % extra)
		c.craft_clients[client] = int(c.craft_clients.get(client, 0)) + 1
	if deed.has("cooldown_days") or bool(deed.get("once", false)):
		c.deed_days[deed_id] = today
	return {"ok": true, "reason": "", "notes": notes, "days": int(deed.get("days", 0))}
