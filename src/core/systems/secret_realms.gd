class_name SecretRealms
extends RefCounted
## Secret realms (W-005): pocket worlds from data/secret_realms.json that open
## for open_days every period_years, only admit cultivators within a realm
## range, and hold floors of guardians and treasures cleared one per entry.
## Progress (c.secret_realms) resets when the realm opens again.
## W-005d: a floor that would outlast the opening casts the delver out
## (expulsion_injury), and clearing the last floor can grant the realm's
## `inheritance` once per life (c.inheritances).


static func realm(data: GameData, realm_id: String) -> Dictionary:
	return data.secret_realms.get(realm_id, {})


static func _period_days(def: Dictionary) -> int:
	return maxi(1, int(def.get("period_years", 1)) * Calendar.DAYS_PER_YEAR)


static func _offset_days(def: Dictionary) -> int:
	return int(def.get("offset_years", 0)) * Calendar.DAYS_PER_YEAR + int(def.get("offset_days", 0))


## Which opening `total_days` falls in (0 = the first), or -1 before the first.
@warning_ignore("integer_division")
static func opening_index(def: Dictionary, total_days: int) -> int:
	var since := total_days - _offset_days(def)
	if since < 0:
		return -1
	return since / _period_days(def)


static func is_open(def: Dictionary, total_days: int) -> bool:
	var since := total_days - _offset_days(def)
	return since >= 0 and since % _period_days(def) < int(def.get("open_days", 0))


## Days until the realm opens (0 while open).
## True if any secret realm whose entrance is in `region_id` is open.
static func open_in_region(data: GameData, region_id: String, total_days: int) -> bool:
	for realm_id in in_region(data, region_id):
		if is_open(realm(data, realm_id), total_days):
			return true
	return false


## WU-487: the first day on or after `from_day` when a realm whose entrance is in `region_id` is open, or -1 if none (screenshots).
static func next_open_day_in_region(data: GameData, region_id: String, from_day: int) -> int:
	var best := -1
	for realm_id in in_region(data, region_id):
		var def := realm(data, realm_id)
		var day := from_day + days_until_open(def, from_day)
		if is_open(def, day) and (best < 0 or day < best):
			best = day
	return best


static func days_until_open(def: Dictionary, total_days: int) -> int:
	if is_open(def, total_days):
		return 0
	var since := total_days - _offset_days(def)
	if since < 0:
		return -since
	return _period_days(def) - since % _period_days(def)


## GUIDE-325: how many days ahead a realm that is about to open is named (rift label, coming-up line).
const NOTICE_DAYS := 14


## GFX-289: "N day(s)" for the rift label and the HUD line.
static func days_text(days: int) -> String:
	return "%d day%s" % [days, "" if days == 1 else "s"]


## GFX-289: the suffix on the entrance's world label: " (open 38 days)" while a realm here is open, " (opens in 9 days)"
## within NOTICE_DAYS days of a realm opening that admits `c`, else "".
static func label_suffix(c: CharacterData, data: GameData, region_id: String, total_days: int) -> String:
	var best_close := -1
	var best_open := -1
	for realm_id in in_region(data, region_id):
		var def := realm(data, realm_id)
		if is_open(def, total_days):
			best_close = maxi(best_close, days_until_close(def, total_days))
		elif c != null and admits(c, data, def):
			var d := days_until_open(def, total_days)
			if d <= NOTICE_DAYS and (best_open < 0 or d < best_open):
				best_open = d
	if best_close > 0:
		return " (open %s)" % days_text(best_close)
	if best_open > 0:
		return " (opens in %s)" % days_text(best_open)
	return ""


## Days left before an open realm closes (0 when closed).
static func days_until_close(def: Dictionary, total_days: int) -> int:
	if not is_open(def, total_days):
		return 0
	var since := total_days - _offset_days(def)
	return int(def.get("open_days", 0)) - since % _period_days(def)


## True if the realm is open on `to_day` and that opening began after `from_day`
## (it opened while time passed from `from_day` to `to_day`).
static func opened_between(def: Dictionary, from_day: int, to_day: int) -> bool:
	if not is_open(def, to_day):
		return false
	var start := _offset_days(def) + opening_index(def, to_day) * _period_days(def)
	return start > from_day


## True if `c`'s realm is inside the realm's min_realm..max_realm barrier.
static func admits(c: CharacterData, data: GameData, def: Dictionary) -> bool:
	var min_index := data.realm_index_of(String(def.get("min_realm", "mortal")))
	var max_index := data.realm_index_of(String(def.get("max_realm", "tribulation_transcendence")))
	return c.realm_index >= min_index and (max_index < 0 or c.realm_index <= max_index)


## Message-log lines for realms that opened between the two days: always for
## realms in `region_id`, and as rumors for realms elsewhere that admit `c`.
static func opening_news(c: CharacterData, data: GameData, region_id: String, from_day: int, to_day: int) -> PackedStringArray:
	var lines: PackedStringArray = []
	var ids: Array = data.secret_realms.keys()
	ids.sort()
	for realm_id in ids:
		var def: Dictionary = data.secret_realms[realm_id]
		if not opened_between(def, from_day, to_day):
			continue
		var left := Calendar.format_duration(days_until_close(def, to_day))
		if String(def.get("region", "")) == region_id:
			lines.append("The %s has opened here! Its barrier holds for %s." % [def["name"], left])
		elif admits(c, data, def):
			lines.append("Rumors spread that the %s has opened in %s, for %s." % [def["name"], Exploration.region_name(data, String(def.get("region", ""))), left])
	return lines


## Default `notice_days`: how long before an opening word of it spreads.
const DEFAULT_NOTICE_DAYS := 30


## Lines for realms that admit `c` and whose opening came within their
## `notice_days` while time passed from `from_day` to `to_day`. A span that
## jumps past the whole opening gets no notice (opening_news covers it).
static func notice_news(c: CharacterData, data: GameData, from_day: int, to_day: int) -> PackedStringArray:
	var lines: PackedStringArray = []
	for realm_id in notice_realms(c, data, from_day, to_day):
		var def: Dictionary = data.secret_realms[realm_id]
		var cost := "%d spirit stones" % int(def.get("entry_stones", 0))
		var item_id := String(def.get("entry_item", ""))
		if item_id != "":
			cost += ", needs %s" % String(data.items.get(item_id, {}).get("name", item_id))
		lines.append("Word spreads that the %s in %s will open in about %s. (Entry: %s)" % [def["name"], Exploration.region_name(data, String(def.get("region", ""))), Calendar.format_duration(days_until_open(def, to_day)), cost])
	return lines


## Ids (sorted) of the realms notice_news would announce over the same span.
static func notice_realms(c: CharacterData, data: GameData, from_day: int, to_day: int) -> PackedStringArray:
	var ids: Array = data.secret_realms.keys()
	ids.sort()
	var out: PackedStringArray = []
	for realm_id in ids:
		var def: Dictionary = data.secret_realms[realm_id]
		var n := int(def.get("notice_days", DEFAULT_NOTICE_DAYS))
		if n <= 0 or is_open(def, to_day) or not admits(c, data, def):
			continue
		if days_until_open(def, from_day) > n and days_until_open(def, to_day) <= n:
			out.append(String(realm_id))
	return out


## `c`'s progress record for the current opening ({} = not entered yet).
static func _progress(c: CharacterData, def: Dictionary, total_days: int) -> Dictionary:
	var progress: Dictionary = c.secret_realms.get(String(def.get("id", "")), {})
	if progress.is_empty() or int(progress.get("opening", -1)) != opening_index(def, total_days):
		return {}
	return progress


## Floors `c` has cleared in the current opening.
static func floors_cleared(c: CharacterData, def: Dictionary, total_days: int) -> int:
	return int(_progress(c, def, total_days).get("floor", 0))


## Spirit stones to pay before the next floor: entry_stones, once per opening.
static func entry_cost(c: CharacterData, def: Dictionary, total_days: int) -> int:
	return int(def.get("entry_stones", 0)) if _progress(c, def, total_days).is_empty() else 0


## The name of the entry_item (REALM-002) `c` still lacks, "" when none is
## needed. Only the first entry of an opening asks for it.
static func entry_item_needed(c: CharacterData, data: GameData, def: Dictionary, total_days: int) -> String:
	var item_id := String(def.get("entry_item", ""))
	if item_id == "" or not _progress(c, def, total_days).is_empty() or c.item_count(item_id) > 0:
		return ""
	return String(data.items.get(item_id, {}).get("name", item_id))


## The floor `c` would face next ({} when every floor is cleared).
static func next_floor(c: CharacterData, def: Dictionary, total_days: int) -> Dictionary:
	var floors: Array = def.get("floors", [])
	var cleared := floors_cleared(c, def, total_days)
	return floors[cleared] if cleared < floors.size() else {}


## Why `c` cannot delve into `realm_id` from `region_id` now ("" = allowed).
static func check_enter(c: CharacterData, data: GameData, realm_id: String, region_id: String, total_days: int) -> String:
	var def := realm(data, realm_id)
	if def.is_empty():
		return "Unknown secret realm."
	if String(def.get("region", "")) != region_id:
		return "The entrance to the %s is not here." % def["name"]
	if not is_open(def, total_days):
		return "The %s is sealed. It opens in %s." % [def["name"], Calendar.format_duration(days_until_open(def, total_days))]
	var min_index := data.realm_index_of(String(def.get("min_realm", "mortal")))
	var max_index := data.realm_index_of(String(def.get("max_realm", "tribulation_transcendence")))
	if c.realm_index < min_index:
		return "The barrier of the %s repels anyone below %s." % [def["name"], data.realms[min_index].name]
	if max_index >= 0 and c.realm_index > max_index:
		return "The barrier of the %s rejects cultivators above %s." % [def["name"], data.realms[max_index].name]
	if next_floor(c, def, total_days).is_empty():
		return "You have plundered every floor of the %s. It must close and reopen first." % def["name"]
	var need := entry_item_needed(c, data, def, total_days)
	if need != "":
		return "You need %s to find the way in." % need
	var cost := entry_cost(c, def, total_days)
	if c.item_count("spirit_stone") < cost:
		return "Opening a way into the %s takes %d spirit stones." % [def["name"], cost]
	return ""


## Pays the entry cost (if any) of the next floor. Call after check_enter.
static func pay_entry(c: CharacterData, def: Dictionary, total_days: int) -> int:
	var cost := entry_cost(c, def, total_days)
	c.add_item("spirit_stone", -cost)
	var item_id := String(def.get("entry_item", ""))
	if item_id != "" and bool(def.get("consume_entry_item", false)) and _progress(c, def, total_days).is_empty():
		c.add_item(item_id, -1)
	if _progress(c, def, total_days).is_empty():
		# Record the opening so a lost guardian fight does not charge again.
		c.secret_realms[String(def["id"])] = {"opening": opening_index(def, total_days), "floor": 0}
	return cost


## Claims the next floor after its guardian (if any) is beaten: draws one
## treasure, records progress. Returns {floor_name, notes, days, last}.
static func claim_floor(c: CharacterData, data: GameData, realm_id: String, total_days: int, flags: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var def := realm(data, realm_id)
	var floor_def := next_floor(c, def, total_days)
	var notes: PackedStringArray = []
	var treasure := _draw(floor_def.get("treasures", []), rng)
	if not treasure.is_empty():
		notes = Effects.apply(c, data, treasure.get("effects", {}), flags)
	var cleared := floors_cleared(c, def, total_days) + 1
	c.secret_realms[realm_id] = {"opening": opening_index(def, total_days), "floor": cleared}
	LifeStats.add(c, "realm_floors_cleared")
	return {"floor_name": String(floor_def.get("name", "")), "notes": notes, "days": int(floor_def.get("days", 1)), "last": cleared >= (def.get("floors", []) as Array).size()}


## Whether the next floor would outlast the current opening, so the closing
## realm casts `c` out before they can claim it.
static func closes_mid_floor(c: CharacterData, def: Dictionary, total_days: int) -> bool:
	var floor_def := next_floor(c, def, total_days)
	return is_open(def, total_days) and not floor_def.is_empty() and int(floor_def.get("days", 1)) > days_until_close(def, total_days)


## Casts `c` out of a realm closing mid-floor: inflicts its expulsion_injury
## (if any). Returns {days: days spent until it closes, injury: id or ""}.
static func expel(c: CharacterData, data: GameData, def: Dictionary, total_days: int) -> Dictionary:
	var injury := String(def.get("expulsion_injury", ""))
	if injury != "" and not Injuries.inflict(c, data, injury):
		injury = ""
	return {"days": days_until_close(def, total_days), "injury": injury}


static func has_inherited(c: CharacterData, realm_id: String) -> bool:
	return c.inheritances.has(realm_id)


## Why `c` cannot receive the inheritance of `realm_id` now ("" = can).
## `flags` (world flags) tell whether a rival claimed it first (W-005f).
static func check_inheritance(c: CharacterData, data: GameData, realm_id: String, flags: Dictionary = {}) -> String:
	var def := realm(data, realm_id)
	var legacy: Dictionary = def.get("inheritance", {})
	if legacy.is_empty():
		return "The %s holds no inheritance." % def.get("name", realm_id)
	if has_inherited(c, realm_id):
		return "You already carry the %s." % legacy.get("name", "inheritance")
	if flags.get(lost_flag(realm_id), false):
		return "A rival claimed the %s long ago." % legacy.get("name", "inheritance")
	var needed := int(legacy.get("min_comprehension", 0))
	if c.attribute("comprehension") < needed:
		return "The %s is beyond your comprehension (needs %d)." % [legacy.get("name", "inheritance"), needed]
	return Effects.check(c, data, legacy.get("effects", {}))


## Grants the inheritance of `realm_id` (once per life). Call after
## check_inheritance. Returns the effect notes.
static func claim_inheritance(c: CharacterData, data: GameData, realm_id: String, flags: Dictionary) -> PackedStringArray:
	var legacy: Dictionary = realm(data, realm_id).get("inheritance", {})
	c.inheritances.append(realm_id)
	LifeStats.add(c, "inheritances_claimed")
	return Effects.apply(c, data, legacy.get("effects", {}), flags)


# --- Rivals (W-005f) ------------------------------------------------------------

## World flag set when a rival claims `realm_id`'s inheritance for good.
static func lost_flag(realm_id: String) -> String:
	return "secret_realm_lost_" + realm_id


## Whether a rival cultivator contests the floor `c` is entering.
static func roll_rival(data: GameData, rng: RandomNumberGenerator) -> bool:
	return rng.randf() < float(data.secret_realm_rivals.get("chance_per_floor", 0.0))


## Spawns a rival cultivator of `def`'s realm range who lives in its region.
static func spawn_rival(people: Dictionary, data: GameData, def: Dictionary, rng: RandomNumberGenerator) -> CharacterData:
	var low := maxi(1, data.realm_index_of(String(def.get("min_realm", "qi_refining"))))
	var high := maxi(low, data.realm_index_of(String(def.get("max_realm", "qi_refining"))))
	var realm_index := rng.randi_range(low, high)
	var r: RealmDef = data.realms[realm_index]
	return Npcs.spawn(people, data, rng, {"realm": r.id, "stage": rng.randi_range(0, r.stage_count() - 1), "age_years": rng.randi_range(20, 60 + 20 * realm_index), "region": String(def.get("region", ""))})


## True if an opening of `def` closed while time passed from `from_day` to `to_day`.
static func closed_between(def: Dictionary, from_day: int, to_day: int) -> bool:
	if to_day <= from_day:
		return false
	var index := opening_index(def, to_day)
	# The opening that ended last: the current one if closed, else the one before.
	if is_open(def, to_day):
		index -= 1
	if index < 0:
		return false
	var close_day := _offset_days(def) + index * _period_days(def) + int(def.get("open_days", 0))
	return close_day > from_day and close_day <= to_day


## Whether `c` cleared every floor of the opening that ended by `to_day`.
static func cleared_last_opening(c: CharacterData, def: Dictionary, to_day: int) -> bool:
	var index := opening_index(def, to_day) - (1 if is_open(def, to_day) else 0)
	var progress: Dictionary = c.secret_realms.get(String(def.get("id", "")), {})
	return int(progress.get("opening", -1)) == index and int(progress.get("floor", 0)) >= (def.get("floors", []) as Array).size()


## Once an opening closes with `c` short of the last floor, a rival may claim
## the inheritance for good. Returns true (and sets the lost flag) if one did.
static func rival_claims_inheritance(c: CharacterData, data: GameData, realm_id: String, cleared_all: bool, flags: Dictionary, rng: RandomNumberGenerator) -> bool:
	var def := realm(data, realm_id)
	if (def.get("inheritance", {}) as Dictionary).is_empty() or cleared_all or has_inherited(c, realm_id) or flags.get(lost_flag(realm_id), false):
		return false
	if rng.randf() >= float(data.secret_realm_rivals.get("inheritance_claim_chance", 0.0)):
		return false
	flags[lost_flag(realm_id)] = true
	return true


static func _draw(table: Array, rng: RandomNumberGenerator) -> Dictionary:
	var total := 0
	for entry: Dictionary in table:
		total += maxi(0, int(entry.get("weight", 1)))
	if total <= 0:
		return {}
	var roll := rng.randi_range(1, total)
	for entry: Dictionary in table:
		roll -= maxi(0, int(entry.get("weight", 1)))
		if roll <= 0:
			return entry
	return {}


## One line for menus: "Open (12 days left), floor 2/3" or "Sealed, opens in 3 years".
static func status_text(c: CharacterData, data: GameData, realm_id: String, total_days: int) -> String:
	var def := realm(data, realm_id)
	if not is_open(def, total_days):
		return "Sealed, opens in %s" % Calendar.format_duration(days_until_open(def, total_days))
	var floors: int = (def.get("floors", []) as Array).size()
	var text := "Open (%s left), %d/%d floors cleared" % [Calendar.format_duration(days_until_close(def, total_days)), floors_cleared(c, def, total_days), floors]
	if closes_mid_floor(c, def, total_days):
		text += ", closing before the next floor ends"
	return text


## Character-sheet lines (WU-016): "Name: 2/3 floors (this opening)" for realms
## entered in the current opening, "Name: inheritance claimed" for claimed ones.
static func progress_lines(c: CharacterData, data: GameData, total_days: int) -> Array[String]:
	var out: Array[String] = []
	for id: String in data.secret_realms:
		var def: Dictionary = data.secret_realms[id]
		if has_inherited(c, id):
			out.append("%s: inheritance claimed" % def.get("name", id))
		elif not _progress(c, def, total_days).is_empty():
			out.append("%s: %d/%d floors (this opening)" % [def.get("name", id), floors_cleared(c, def, total_days), (def.get("floors", []) as Array).size()])
	return out


## Secret realm ids whose entrance is in `region_id`, sorted.
static func in_region(data: GameData, region_id: String) -> Array[String]:
	var out: Array[String] = []
	for def: Dictionary in data.secret_realms.values():
		if String(def.get("region", "")) == region_id:
			out.append(String(def["id"]))
	out.sort()
	return out


static func validate(data: GameData) -> PackedStringArray:
	var errors: PackedStringArray = []
	for def: Dictionary in data.secret_realms.values():
		var id := String(def.get("id", "?"))
		if not data.regions.has(String(def.get("region", ""))):
			errors.append("Secret realm '%s' has unknown region '%s'" % [id, def.get("region", "")])
		for key in ["min_realm", "max_realm"]:
			if def.has(key) and data.realm_index_of(String(def[key])) < 0:
				errors.append("Secret realm '%s' has unknown %s '%s'" % [id, key, def[key]])
		if int(def.get("open_days", 0)) <= 0 or int(def.get("open_days", 0)) >= _period_days(def):
			errors.append("Secret realm '%s' needs 0 < open_days < period_years in days" % id)
		var floors: Array = def.get("floors", [])
		if floors.is_empty():
			errors.append("Secret realm '%s' has no floors" % id)
		for floor_def: Dictionary in floors:
			var guardian := String(floor_def.get("guardian", ""))
			if guardian != "" and not data.enemies.has(guardian):
				errors.append("Secret realm '%s' floor '%s' has unknown guardian '%s'" % [id, floor_def.get("name", "?"), guardian])
			if int(floor_def.get("days", 1)) >= int(def.get("open_days", 0)):
				errors.append("Secret realm '%s' floor '%s' takes longer than the realm stays open" % [id, floor_def.get("name", "?")])
			for treasure: Dictionary in floor_def.get("treasures", []):
				for item_id in treasure.get("effects", {}).get("items", {}):
					if not data.items.has(item_id):
						errors.append("Secret realm '%s' treasure has unknown item '%s'" % [id, item_id])
		if def.has("notice_days") and (not (def["notice_days"] is int or def["notice_days"] is float) or int(def["notice_days"]) < 0):
			errors.append("Secret realm '%s' notice_days must be a number >= 0" % id)
		var entry_item := String(def.get("entry_item", ""))
		if entry_item != "" and not data.items.has(entry_item):
			errors.append("Secret realm '%s' has unknown entry_item '%s'" % [id, entry_item])
		if def.has("consume_entry_item") and not def["consume_entry_item"] is bool:
			errors.append("Secret realm '%s' consume_entry_item must be true or false" % id)
		var expulsion := String(def.get("expulsion_injury", ""))
		if expulsion != "" and not data.injuries.has(expulsion):
			errors.append("Secret realm '%s' has unknown expulsion_injury '%s'" % [id, expulsion])
		var legacy: Dictionary = def.get("inheritance", {})
		if not legacy.is_empty():
			if String(legacy.get("name", "")) == "" or (legacy.get("effects", {}) as Dictionary).is_empty():
				errors.append("Secret realm '%s' inheritance needs a name and effects" % id)
			var tech := String(legacy.get("effects", {}).get("learn_technique", ""))
			if tech != "" and not data.techniques.has(tech):
				errors.append("Secret realm '%s' inheritance teaches unknown technique '%s'" % [id, tech])
			for item_id in legacy.get("effects", {}).get("items", {}):
				if not data.items.has(item_id):
					errors.append("Secret realm '%s' inheritance has unknown item '%s'" % [id, item_id])
	return errors
