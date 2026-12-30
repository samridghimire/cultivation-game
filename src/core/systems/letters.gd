class_name Letters
extends RefCounted
## LETTER-001: people who like you write between visits. Tunables live in
## data/family.json `letters`; a letter may invite you to visit, which the next
## chat with that person rewards once.


static func rules(data: GameData) -> Dictionary:
	return data.family.get("letters", {})


static func visit_flag(npc_id: String) -> String:
	return "letter_visit_" + npc_id


## SIM-300: the day the invitation arrived (absent on older saves).
static func visit_day_flag(npc_id: String) -> String:
	return "letter_visit_day_" + npc_id


## SIM-300: true while a letter's invitation is fresh enough for Guidance to name it. A flag with no day (older save) is
## not fresh, but take_visit_bonus still pays it.
static func visit_fresh(npc_id: String, data: GameData, flags: Dictionary, today: int) -> bool:
	if not flags.has(visit_flag(npc_id)) or not flags.has(visit_day_flag(npc_id)):
		return false
	return today - int(flags[visit_day_flag(npc_id)]) <= int(rules(data).get("visit_days", 60))


## The living NPC the player knows best who is not family and likes them enough
## to write (ties: lowest id, so the result is stable). "" when nobody does.
static func writer(c: CharacterData, npcs: Dictionary, favor: Dictionary, data: GameData) -> String:
	var min_favor := int(rules(data).get("min_favor", 0))
	var best := ""
	var best_favor := -1
	var ids: Array = favor.keys()
	ids.sort()
	for id: String in ids:
		var npc: CharacterData = npcs.get(id)
		if npc == null or not npc.alive:
			continue
		if c.spouses.has(id) or c.children.has(id) or c.parents.has(id):
			continue
		var f := int(favor[id])
		if f >= min_favor and f > best_favor:
			best = id
			best_favor = f
	return best


## A living spouse or child (12+) who is in a sect and so lives away, lowest id first; failing that a living parent. "" when none.
## Family living in `region_id` (the player's current region) are next door and do not write.
static func family_writer(c: CharacterData, npcs: Dictionary, data: GameData, region_id: String = "") -> String:
	var away: Array[String] = []
	for id: String in c.spouses + c.children:
		var npc: CharacterData = npcs.get(id)
		if npc != null and npc.alive and not npc.is_rogue() and (c.spouses.has(id) or npc.age_years() >= 12) and not _next_door(npc, data, region_id):
			away.append(id)
	if not away.is_empty():
		away.sort()
		return away[0]
	var parents: Array[String] = []
	for id: String in c.parents:
		var npc: CharacterData = npcs.get(id)
		if npc != null and npc.alive and not _next_door(npc, data, region_id):
			parents.append(id)
	parents.sort()
	return "" if parents.is_empty() else parents[0]


static func _next_door(npc: CharacterData, data: GameData, region_id: String) -> bool:
	return region_id != "" and Npcs.region_of(npc, data) == region_id


## "spouse", "child" or "parent": how `npc_id` is related to `c`.
static func relation(c: CharacterData, npc_id: String) -> String:
	if c.spouses.has(npc_id):
		return "spouse"
	if c.children.has(npc_id):
		return "child"
	return "parent"


## Rolls this month's letter: family first (`family_chance`), else a friend's. Applies its effects and returns
## {npc_id, text, notes}, or {} when nobody writes.
static func monthly(c: CharacterData, npcs: Dictionary, favor: Dictionary, data: GameData, rng: RandomNumberGenerator, flags: Dictionary, today: int = -1, region_id: String = "") -> Dictionary:
	var r := rules(data)
	if r.is_empty():
		return {}
	var family_chance := float(r.get("family_chance", 0.0))
	var family_id := family_writer(c, npcs, data, region_id) if family_chance > 0.0 else ""
	# Only roll when someone could write, so players with no kin away keep the shared rng stream.
	if family_id != "" and rng.randf() < family_chance:
		var sent := _write(c, npcs, favor, data, rng, flags, today, family_id, "family")
		if not sent.is_empty():
			return sent
	var id := writer(c, npcs, favor, data)
	if id == "" or rng.randf() >= float(r.get("monthly_chance", 0.0)):
		return {}
	return _write(c, npcs, favor, data, rng, flags, today, id, "friend")


## GUIDE-299: a friend living in Qingshi writes once per piece of fresh news while the player is elsewhere. Returns
## {npc_id, text, notes: [], request: false} or {}. Marks flag `home_news_<npc>_<news day>`.
static func home_news(c: CharacterData, npcs: Dictionary, data: GameData, flags: Dictionary, today: int, region_id: String) -> Dictionary:
	if c == null or today < 0 or region_id == "" or region_id == SeasonTasks.REGION:
		return {}
	for row: Dictionary in FolkNews.journal_rows(c, data, npcs, today):
		var id := String(row["npc_id"])
		if String(row["region"]) != SeasonTasks.REGION or not FolkNews.can_congratulate(c, data, id, today):
			continue
		var entry: Dictionary = c.friend_news[id]
		var flag := "home_news_%s_%d" % [id, int(entry.get("day", 0))]
		if flags.has(flag):
			continue
		flags[flag] = true
		var text := _home_news_text(data, id, String(row["name"]), entry)
		return {"npc_id": id, "text": text, "notes": [], "request": false}
	return {}


## SIM-326: the flag holding the day the player was last in the main spouse's region.
const SPOUSE_SEEN_FLAG := "spouse_seen_day"
const SPOUSE_LETTER_DAY_FLAG := "spouse_letter_day"
## {npc_id, region, day} of the latest unanswered spouse letter (until the player arrives or 30 days pass).
const SPOUSE_PENDING_FLAG := "spouse_letter_pending"


static func spouse_rules(data: GameData) -> Dictionary:
	return data.family.get("spouse_letter", {})


## The first living spouse, or "".
static func main_spouse(c: CharacterData, npcs: Dictionary) -> String:
	var living := Family.living_spouses(c, npcs)
	return "" if living.is_empty() else living[0]


## SIM-326: a married player away from the main spouse's region for `away_days` gets one letter from them
## (`cooldown_days` apart). Run monthly. Returns {npc_id, text, notes: [], request: false} or {}.
static func spouse_letter(c: CharacterData, npcs: Dictionary, favor: Dictionary, data: GameData, flags: Dictionary, today: int, region_id: String) -> Dictionary:
	var r := spouse_rules(data)
	if r.is_empty() or c == null or today < 0 or region_id == "":
		return {}
	var id := main_spouse(c, npcs)
	if id == "":
		return {}
	var spouse: CharacterData = npcs[id]
	var home := Npcs.region_of(spouse, data)
	if home == region_id or not flags.has(SPOUSE_SEEN_FLAG):
		flags[SPOUSE_SEEN_FLAG] = today
		return {}
	if today - int(flags[SPOUSE_SEEN_FLAG]) < int(r.get("away_days", 90)):
		return {}
	if today - int(flags.get(SPOUSE_LETTER_DAY_FLAG, -100000)) < int(r.get("cooldown_days", 180)):
		return {}
	var lines: Array = r.get("lines", [])
	if lines.is_empty():
		return {}
	var region_name := String(data.regions.get(home, {}).get("name", "home"))
	var text := String(lines[absi(("%s|spouse_letter|%d" % [id, today]).hash()) % lines.size()]).replace("{name}", spouse.name).replace("{region}", region_name)
	flags[SPOUSE_LETTER_DAY_FLAG] = today
	flags[SPOUSE_PENDING_FLAG] = {"npc_id": id, "region": home, "day": today}
	return {"npc_id": id, "text": text, "notes": [], "request": false}


## The region a spouse letter from `npc_id` calls the player to, or "" (no fresh pending letter from them).
static func spouse_letter_region(data: GameData, flags: Dictionary, npc_id: String, today: int) -> String:
	var pending: Variant = flags.get(SPOUSE_PENDING_FLAG)
	if not pending is Dictionary or String(pending.get("npc_id", "")) != npc_id:
		return ""
	if today - int(pending.get("day", 0)) > int(spouse_rules(data).get("arrive_days", 30)):
		return ""
	return String(pending.get("region", ""))


## SIM-326: arriving in the spouse's region within `arrive_days` of the letter adds `favor` once. Returns the gain.
static func spouse_arrival(c: CharacterData, npcs: Dictionary, favor: Dictionary, data: GameData, flags: Dictionary, today: int, region_id: String) -> int:
	var r := spouse_rules(data)
	var id := main_spouse(c, npcs) if c != null else ""
	if r.is_empty() or id == "":
		return 0
	if Npcs.region_of(npcs[id], data) != region_id:
		return 0
	flags[SPOUSE_SEEN_FLAG] = today
	var region := spouse_letter_region(data, flags, id, today)
	flags.erase(SPOUSE_PENDING_FLAG)
	if region != region_id:
		return 0
	var gain := clampi(int(r.get("favor", 0)), 0, maxi(0, int(data.family.get("dual_cultivation", {}).get("max_favor", 100)) - int(favor.get(id, 0))))
	favor[id] = int(favor.get(id, 0)) + gain
	return gain


## The text of `id`'s home-news letter for their friend_news `entry` (stable per entry, no rng).
static func _home_news_text(data: GameData, id: String, name: String, entry: Dictionary) -> String:
	var news := "I began Qi Refining." if String(entry.get("kind", "")) == "qi_start" else "I broke through to %s." % String(entry.get("realm", "a new realm"))
	var small: Dictionary = FolkNews.small_kinds(data).get(String(entry.get("kind", "")), {})  # FOLK-062
	if not small.is_empty():
		news = String(small.get("news", news))
	var region := String(data.regions.get(SeasonTasks.REGION, {}).get("name", "home"))
	var own: Array = data.npcs.get(id, {}).get("home_news_lines", [])  # C-429
	var text := String(rules(data).get("home_news_text", "{name} writes from {region}: \"{news} Come by when the sect lets you go.\"")).replace("{name}", name).replace("{region}", region).replace("{news}", news)
	if not own.is_empty():
		text = String(own[hash("%s_%d" % [id, int(entry.get("day", 0))]) % own.size()]).replace("{region}", region).replace("{news}", news)
	return text


## WU-652: true when `text` is the home-news letter `npc_id` writes for their current news (so the letter card can
## offer the road home).
static func is_home_news(c: CharacterData, data: GameData, npcs: Dictionary, npc_id: String, text: String) -> bool:
	if c == null or not c.friend_news.has(npc_id) or not npcs.has(npc_id):
		return false
	return _home_news_text(data, npc_id, String(npcs[npc_id].name), c.friend_news[npc_id]) == text


static func _write(c: CharacterData, npcs: Dictionary, favor: Dictionary, data: GameData, rng: RandomNumberGenerator, flags: Dictionary, today: int, id: String, from: String) -> Dictionary:
	var r := rules(data)
	var npc_favor := int(favor.get(id, 0))
	var how := relation(c, id) if from == "family" else ""
	var kinds: Array = []
	var total := 0
	for kind: Dictionary in r.get("kinds", []):
		if String(kind.get("from", "friend")) != from:
			continue
		if from == "family" and String(kind.get("relation", how)) != how:
			continue
		if npc_favor >= int(kind.get("min_favor", 0)):
			kinds.append(kind)
			total += int(kind.get("weight", 1))
	if total <= 0:
		return {}
	var roll := rng.randi_range(1, total)
	for kind: Dictionary in kinds:
		roll -= int(kind.get("weight", 1))
		if roll > 0:
			continue
		var npc: CharacterData = npcs[id]
		var region: Dictionary = data.regions.get(Npcs.region_of(npc, data), {})
		var text := String(kind.get("text", "")).replace("{name}", npc.name).replace("{region}", String(region.get("name", "their home")))
		var notes := Effects.apply(c, data, kind.get("effects", {}), flags)
		var gain := _family_favor_gain(kind, how, int(favor.get(id, 0)), data) if from == "family" else 0
		if gain > 0:
			favor[id] = int(favor.get(id, 0)) + gain
			notes.append("%s warms to you" % npc.name)
		if kind.get("visit", false):
			flags[visit_flag(id)] = true
			flags[visit_day_flag(id)] = _today(c, today)  # SIM-300: a new letter resets the invitation's window
		var deal: Dictionary = kind.get("deal", {})
		if not deal.is_empty():
			var deal_region := Npcs.region_of(npc, data)
			c.shop_deals[deal_region] = {"mult": float(deal["mult"]), "until": _today(c, today) + int(deal["days"])}
			notes.append("a friend's price in %s for %d days" % [String(region.get("name", "their home")), int(deal["days"])])
		var asked := false
		var request: Dictionary = kind.get("request", {})
		if not request.is_empty() and open_request(c, id, _today(c, today)).is_empty():
			c.letter_requests.append({"npc_id": id, "item": String(request["item"]), "count": int(request.get("count", 1)), "until": _today(c, today) + int(request.get("days", 1)), "favor": int(request.get("favor", 0)), "effects": (request.get("effects", {}) as Dictionary).duplicate(true)})
			asked = true
		return {"npc_id": id, "text": text, "notes": notes, "request": asked}
	return {}


## Favor a family letter kind's `favor` adds for a `how` (spouse/child) writer, capped like FamilyHome visits
## (spouse: dual_cultivation.max_favor, child: home.max_child_favor). Parents gain nothing.
static func _family_favor_gain(kind: Dictionary, how: String, current: int, data: GameData) -> int:
	var cap := 0
	if how == "spouse":
		cap = int(data.family.get("dual_cultivation", {}).get("max_favor", 100))
	elif how == "child":
		cap = int(data.family.get("home", {}).get("max_child_favor", 100))
	return clampi(int(kind.get("favor", 0)), 0, maxi(0, cap - current))


static func _today(c: CharacterData, today: int) -> int:
	return today if today >= 0 else c.age_days


## Buy-price multiplier of a friend's price in `region_id` (1.0 when none or expired).
static func deal_multiplier(c: CharacterData, region_id: String, today: int) -> float:
	var deal: Dictionary = c.shop_deals.get(region_id, {})
	if deal.is_empty() or int(deal["until"]) < today:
		return 1.0
	return float(deal["mult"])


## Forgets expired friend's prices.
static func expire_deals(c: CharacterData, today: int) -> void:
	for region_id: String in c.shop_deals.keys():
		if int(c.shop_deals[region_id]["until"]) < today:
			c.shop_deals.erase(region_id)


## The open, unexpired request from `npc_id`, or {}.
static func open_request(c: CharacterData, npc_id: String, today: int) -> Dictionary:
	for req in c.letter_requests:
		if req["npc_id"] == npc_id and int(req["until"]) >= today:
			return req
	return {}


static func _item_name(data: GameData, item_id: String) -> String:
	return String(data.items.get(item_id, {}).get("name", item_id))


## "" or why the request cannot be answered.
static func check_answer(c: CharacterData, data: GameData, npc_id: String, today: int) -> String:
	var req := open_request(c, npc_id, today)
	if req.is_empty():
		return "They have not asked you for anything."
	var have := c.item_count(String(req["item"]))
	if have < int(req["count"]):
		return "They asked for %d %s; you have %d." % [int(req["count"]), Items.item_plural(data, String(req["item"]), int(req["count"])), have]
	return ""


## Hands over the items: {ok, reason, favor, notes}. GameState applies the favor.
static func answer(c: CharacterData, data: GameData, npc_id: String, today: int, flags: Dictionary) -> Dictionary:
	var reason := check_answer(c, data, npc_id, today)
	if reason != "":
		return {"ok": false, "reason": reason, "favor": 0, "notes": PackedStringArray()}
	var req := open_request(c, npc_id, today)
	c.add_item(String(req["item"]), -int(req["count"]))
	c.letter_requests.erase(req)
	var notes := Effects.apply(c, data, req.get("effects", {}), flags)
	return {"ok": true, "reason": "", "favor": int(req["favor"]), "notes": notes}


## Drops requests past their deadline (no penalty); returns the dropped requests.
static func expire_requests(c: CharacterData, today: int) -> Array[Dictionary]:
	var gone: Array[Dictionary] = []
	for req in c.letter_requests.duplicate():
		if int(req["until"]) < today:
			c.letter_requests.erase(req)
			gone.append(req)
	return gone


## "<Name> asked for 1 Qi Gathering Pill in a letter (N days left; give it in person in <Region>)." per open request.
static func request_lines(c: CharacterData, data: GameData, npcs: Dictionary, today: int) -> Array[String]:
	var out: Array[String] = []
	for req in c.letter_requests:
		var npc: CharacterData = npcs.get(req["npc_id"])
		if npc == null or not npc.alive or int(req["until"]) < today:
			continue
		var region: Dictionary = data.regions.get(Npcs.region_of(npc, data), {})
		if Folk.is_folk_source(String(req.get("source", "letter"))):
			out.append("%s asked you for %d %s (%d days left; %s %s in %s)." % [npc.name, int(req["count"]), Items.item_plural(data, String(req["item"]), int(req["count"])), int(req["until"]) - today, Text.they(npc.gender), Text.third("are", "is", npc.gender), String(region.get("name", "their home"))])
			continue
		out.append("%s asked for %d %s in a letter (%d days left; give it in person in %s)." % [npc.name, int(req["count"]), _item_name(data, String(req["item"])), int(req["until"]) - today, String(region.get("name", "their home"))])
	return out


## Open requests whose asker lives in `region_id`: [{name, count, item, days_left}] (WU-110).
static func requests_in_region(c: CharacterData, data: GameData, npcs: Dictionary, region_id: String, today: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for req in c.letter_requests:
		var npc: CharacterData = npcs.get(req["npc_id"])
		if npc == null or not npc.alive or int(req["until"]) < today or Npcs.region_of(npc, data) != region_id:
			continue
		out.append({"name": npc.name, "count": int(req["count"]), "item": _item_name(data, String(req["item"])), "item_id": String(req["item"]), "days_left": int(req["until"]) - today})
	return out


## Extra favor for a chat with `npc_id` after an invitation; consumes it.
static func take_visit_bonus(npc_id: String, data: GameData, flags: Dictionary) -> int:
	if not flags.has(visit_flag(npc_id)):
		return 0
	flags.erase(visit_flag(npc_id))
	flags.erase(visit_day_flag(npc_id))
	return int(rules(data).get("visit_favor", 0))


## Remembers a letter (newest last), keeping data's `max_kept`.
static func remember(c: CharacterData, data: GameData, line: String, today: int = -1) -> void:
	c.letters.append(line)
	c.letter_day = today
	var keep := maxi(1, int(rules(data).get("max_kept", 10)))
	while c.letters.size() > keep:
		c.letters.pop_front()


## "<Name>'s letter waits: <first 60 chars>..." for a letter that arrived within `within_days` of `today`, else "" (GUIDE-018).
static func recent_line(c: CharacterData, today: int, within_days: int = 30) -> String:
	if c.letters.is_empty() or c.letter_day < 0 or today - c.letter_day > within_days:
		return ""
	var body := c.letters[c.letters.size() - 1].trim_prefix("A letter from ")
	var colon := body.find(":")
	var who := body.substr(0, colon) if colon > 0 else "A friend"
	var text := body.substr(colon + 1).strip_edges() if colon > 0 else body
	if text.length() > 60:
		text = text.substr(0, 60) + "..."
	return "%s's letter waits: %s" % [who, text]


## Journal lines for the last `limit` letters, newest first, without the "A letter from " prefix (WU-081).
static func journal_lines(c: CharacterData, limit: int = 5) -> Array[String]:
	var out: Array[String] = []
	for i in range(c.letters.size() - 1, -1, -1):
		if out.size() >= limit:
			break
		out.append(c.letters[i].trim_prefix("A letter from "))
	return out


static func validate(data: GameData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var r := rules(data)
	if r.is_empty():
		return errors
	var chance := float(r.get("monthly_chance", 0.0))
	if chance < 0.0 or chance > 1.0:
		errors.append("family.json letters.monthly_chance must be 0..1")
	if r.has("home_news_text") and not String(r["home_news_text"]).contains("{name}"):
		errors.append("family.json letters.home_news_text must contain {name}")
	if int(r.get("min_favor", 0)) > 100:
		errors.append("family.json letters.min_favor must be <= 100")
	var family_chance := float(r.get("family_chance", 0.0))
	if family_chance < 0.0 or family_chance > 1.0:
		errors.append("family.json letters.family_chance must be 0..1")
	if int(r.get("visit_favor", 0)) < 0 or int(r.get("max_kept", 1)) < 1:
		errors.append("family.json letters.visit_favor must be >= 0 and max_kept >= 1")
	var sl := spouse_rules(data)
	if not sl.is_empty():
		var sl_lines: Variant = sl.get("lines")
		if int(sl.get("away_days", 0)) < 1 or int(sl.get("cooldown_days", 0)) < 1 or int(sl.get("arrive_days", 30)) < 1 or int(sl.get("favor", -1)) < 0 or not sl_lines is Array or sl_lines.size() < 3:
			errors.append("family.json spouse_letter needs away_days >= 1, cooldown_days >= 1, favor >= 0 and 3+ lines")
	var visit_days := int(r.get("visit_days", 60))
	if visit_days < 7 or visit_days > 365:
		errors.append("family.json letters.visit_days must be 7..365")
	if not (r.get("kinds") is Array) or r["kinds"].is_empty():
		errors.append("family.json letters.kinds must be a non-empty list")
		return errors
	for kind: Dictionary in r["kinds"]:
		if not kind.has("id") or String(kind.get("text", "")) == "" or int(kind.get("weight", 0)) <= 0:
			errors.append("family.json letters kind %s needs id, text and weight > 0" % kind.get("id", "?"))
		if not String(kind.get("from", "friend")) in ["friend", "family"]:
			errors.append("family.json letters kind %s has an unknown from (friend or family)" % kind.get("id", "?"))
		if int(kind.get("favor", 0)) < 0 or (kind.has("favor") and String(kind.get("from", "friend")) != "family"):
			errors.append("family.json letters kind %s favor must be >= 0 and only on a family letter" % kind.get("id", "?"))
		if kind.has("relation") and (String(kind.get("from", "friend")) != "family" or not String(kind["relation"]) in ["spouse", "child", "parent"]):
			errors.append("family.json letters kind %s relation must be spouse, child or parent on a family letter" % kind.get("id", "?"))
		var request: Dictionary = kind.get("request", {})
		if not request.is_empty():
			if (not data.items.is_empty() and not data.items.has(String(request.get("item", "")))) or int(request.get("count", 0)) < 1 or int(request.get("days", 0)) < 1 or int(request.get("favor", -1)) < 0:
				errors.append("family.json letters kind %s has an invalid request (item, count >= 1, days >= 1, favor >= 0)" % kind.get("id", "?"))
		var deal: Dictionary = kind.get("deal", {})
		if not deal.is_empty() and (float(deal.get("mult", 0.0)) < 0.5 or float(deal.get("mult", 0.0)) > 1.0 or int(deal.get("days", 0)) < 1):
			errors.append("family.json letters kind %s has an invalid deal (mult 0.5..1, days >= 1)" % kind.get("id", "?"))
		var effects: Dictionary = kind.get("effects", {})
		for item_id in effects.get("items", {}):
			if not data.items.is_empty() and not data.items.has(item_id):
				errors.append("family.json letters kind %s gives unknown item %s" % [kind.get("id", "?"), item_id])
	return errors
