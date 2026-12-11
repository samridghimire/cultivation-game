class_name WorldEvents
extends RefCounted
## World events (LW-001): beast tides, tournaments, auction seasons, demonic
## incursions... defined in data/world_events.json. GameState keeps the active
## ones as [{id, region, start_day, end_day, done}] (saved) and calls expire() and
## roll() at every month boundary. While an event lasts, its region gets extra
## encounter tags, a merchant price multiplier and a qi density multiplier.


static func def_of(data: GameData, event_id: String) -> Dictionary:
	return data.world_events.get(event_id, {})


static func event_name(data: GameData, event_id: String) -> String:
	return String(def_of(data, event_id).get("name", event_id))


## Active event instances in `region_id`.
static func active_in(active: Array, region_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for instance: Dictionary in active:
		if String(instance.get("region", "")) == region_id:
			out.append(instance)
	return out


static func is_active(active: Array, event_id: String) -> bool:
	return active.any(func(i: Dictionary) -> bool: return String(i.get("id", "")) == event_id)


## Removes events that have ended by `total_days`. Returns the ended instances.
static func expire(active: Array, total_days: int) -> Array[Dictionary]:
	var ended: Array[Dictionary] = []
	for i in range(active.size() - 1, -1, -1):
		var instance: Dictionary = active[i]
		if int(instance.get("end_day", 0)) <= total_days:
			ended.push_front(instance)
			active.remove_at(i)
	return ended


## Monthly roll: each event not already under way may start in one of its
## regions. Appends to `active`; returns the started instances.
static func roll(data: GameData, active: Array, total_days: int, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var started: Array[Dictionary] = []
	for def: Dictionary in data.world_events.values():
		var event_id := String(def["id"])
		var regions: Array = def.get("regions", [])
		var festival := bool(def.get("festival", false))
		if regions.is_empty() or (is_active(active, event_id) and not festival):
			continue
		var months: Array = def.get("months", [])
		if not months.is_empty() and not months.any(func(m: Variant) -> bool: return int(m) == Calendar.month_of(total_days)):
			continue
		# Fixed-date events roll from their own seeded stream so they never shift the shared rng.
		var roller := rng
		if not months.is_empty():
			roller = RandomNumberGenerator.new()
			roller.seed = hash(event_id) + total_days
		if roller.randf() >= float(def.get("monthly_chance", 0.0)):
			continue
		# FEST-013: a festival is held in every listed region (same dates); other events pick one region.
		var held_in: Array = regions.duplicate() if festival else [regions[roller.randi_range(0, regions.size() - 1)]]
		var days := roller.randi_range(int(def.get("min_days", 1)), maxi(int(def.get("min_days", 1)), int(def.get("max_days", 1))))
		for region_id: Variant in held_in:
			if not instance_in(active, event_id, String(region_id)).is_empty():
				continue
			var instance := {"id": event_id, "region": String(region_id), "start_day": total_days, "end_day": total_days + days, "done": false, "activity_done": false}
			active.append(instance)
			started.append(instance)
	return started


## GUIDE-221: the fixed-date (`months`) events that the monthly roll starts on `total_days`, without touching `active`.
static func starting_on(data: GameData, active: Array, total_days: int) -> Array[Dictionary]:
	if Calendar.day_of(total_days) != 1:
		return []
	var out: Array[Dictionary] = []
	var copy: Array = active.duplicate(true)
	for inst: Dictionary in roll(data, copy, total_days, RandomNumberGenerator.new()):
		if not (def_of(data, String(inst["id"])).get("months", []) as Array).is_empty():
			out.append(inst)
	return out


## Extra encounter tags the active events add in `region_id`.
static func encounter_tags(data: GameData, active: Array, region_id: String) -> Array[String]:
	var tags: Array[String] = []
	for instance in active_in(active, region_id):
		for tag in def_of(data, instance["id"]).get("modifiers", {}).get("encounter_tags", []):
			if not tags.has(String(tag)):
				tags.append(String(tag))
	return tags


## Product of the active events' merchant price multipliers in `region_id`.
static func price_multiplier(data: GameData, active: Array, region_id: String) -> float:
	return _product(data, active, region_id, "price_mult")


## Product of the active events' qi density multipliers in `region_id`.
static func qi_multiplier(data: GameData, active: Array, region_id: String) -> float:
	return _product(data, active, region_id, "qi_density")


## How an event under way is named in the HUD and map: "Festival: <name>" for festivals, "<name>!" otherwise.
static func active_label(data: GameData, event_id: String) -> String:
	if is_festival(data, event_id):
		return "Festival: %s" % event_name(data, event_id)
	return "%s!" % event_name(data, event_id)


## Product of the active events' favor multipliers (festivals) in `region_id`.
static func favor_multiplier(data: GameData, active: Array, region_id: String) -> float:
	return _product(data, active, region_id, "favor_mult")


static func is_festival(data: GameData, event_id: String) -> bool:
	return bool(def_of(data, event_id).get("festival", false))


## `favor` scaled by the festival multiplier in `region_id` (rounded).
static func scaled_favor(data: GameData, active: Array, region_id: String, favor: int) -> int:
	return roundi(favor * favor_multiplier(data, active, region_id))


## Festival goods (FEST-002): the `shop_items` of the events active in `region_id`,
## in data order, without duplicates.
## With `stock_tags` (a merchant's stock_tags, FEST-004) only events whose stalls
## reach that merchant (`sold_by`) contribute; null = no filtering.
static func shop_items(data: GameData, active: Array, region_id: String, stock_tags: Variant = null) -> Array:
	var ids: Array = []
	for def: Dictionary in data.world_events.values():
		if instance_in(active, String(def["id"]), region_id).is_empty():
			continue
		if stock_tags != null and not sold_by(data, String(def["id"]), stock_tags as Array):
			continue
		for item_id: Variant in def.get("shop_items", []):
			if not ids.has(item_id):
				ids.append(item_id)
	return ids


## Item tags of the stalls that carry an event's festival goods (FEST-004).
const DEFAULT_STALL_TAGS: Array = ["herb"]


## Whether a merchant stocking `stock_tags` sells the event's festival goods: it has no
## stock_tags (sells everything) or one of them is in the event's `stall_tags`.
static func sold_by(data: GameData, event_id: String, stock_tags: Array) -> bool:
	if stock_tags.is_empty():
		return true
	for tag: Variant in def_of(data, event_id).get("stall_tags", DEFAULT_STALL_TAGS):
		if stock_tags.has(tag):
			return true
	return false


static func _product(data: GameData, active: Array, region_id: String, key: String) -> float:
	var mult := 1.0
	for instance in active_in(active, region_id):
		mult *= float(def_of(data, instance["id"]).get("modifiers", {}).get(key, 1.0))
	return mult


## The start or end log line of an instance ({region} filled in).
static func news(data: GameData, instance: Dictionary, starting: bool) -> String:
	var def := def_of(data, instance["id"])
	var text := String(def.get("start_text" if starting else "end_text", ""))
	if text == "":
		text = ("%s begins in {region}." if starting else "%s in {region} is over.") % def.get("name", instance["id"])
	return text.replace("{region}", Exploration.region_name(data, String(instance["region"])))


## "Beast Tide in Misty Forest (12 days left)" per active event, for the UI.
static func describe(data: GameData, active: Array, total_days: int) -> PackedStringArray:
	var lines: PackedStringArray = []
	for instance: Dictionary in active:
		lines.append("%s in %s (%s left)" % [event_name(data, instance["id"]), Exploration.region_name(data, String(instance["region"])), Calendar.format_duration(maxi(0, int(instance["end_day"]) - total_days))])
	return lines


## Gossip lines for a merchant's "Ask about rumors": every event under way
## (with where and how long), then `extra` lines (e.g. auction dates). The
## merchant only shrugs when there is neither an event nor an extra line.
static func rumors(data: GameData, active: Array, extra: PackedStringArray, total_days: int) -> PackedStringArray:
	var lines: PackedStringArray = []
	for instance: Dictionary in active:
		var def := def_of(data, instance["id"])
		lines.append("Rumor has it the %s in %s will last another %s. %s" % [def.get("name", instance["id"]), Exploration.region_name(data, String(instance["region"])), Calendar.format_duration(maxi(0, int(instance["end_day"]) - total_days)), def.get("description", "")])
	if lines.is_empty() and extra.is_empty():
		lines.append("The merchant shrugs: no beast tides, no wars, nothing worth gossiping about.")
	lines.append_array(extra)
	return lines


## The active instance of `event_id` in `region_id` ({} when none).
static func instance_in(active: Array, event_id: String, region_id: String) -> Dictionary:
	for instance: Dictionary in active:
		if String(instance.get("id", "")) == event_id and String(instance.get("region", "")) == region_id:
			return instance
	return {}


## "" if `c` can take part in the event's `kind` ("tournament" or "defence") in
## `region_id`, otherwise the reason they cannot (LW-003).
static func check_join(data: GameData, active: Array, c: CharacterData, event_id: String, kind: String, region_id: String) -> String:
	var def := def_of(data, event_id)
	if not def.has(kind):
		return "Nothing like that is going on."
	var instance := instance_in(active, event_id, region_id)
	if instance.is_empty():
		return "The %s is not happening here." % String(def.get("name", event_id))
	if bool(instance.get("done", false)):
		return "You have already taken part."
	if c.realm_index < 1:
		return "Only cultivators can take part."
	return ""


## A generated cultivator for `kind` round `round_index` (0-based), of `c`'s own
## realm and stage plus `round_index` stages, as a non-lethal sparring enemy.
static func opponent(data: GameData, event_id: String, kind: String, c: CharacterData, round_index: int, rng: RandomNumberGenerator) -> Dictionary:
	var def := def_of(data, event_id)
	var base: Dictionary = data.enemies[def["defence"]["enemy"]] if kind == "defence" else {"id": "tournament_rival", "description": "A cultivator fighting for the prize.", "tags": ["cultivator"]}
	var enemy := (base as Dictionary).duplicate(true)
	var gender := Names.roll_gender(data, rng)
	var title := Names.roll_full_name(data, gender, rng)
	enemy["name"] = title if kind == "tournament" else "%s, %s" % [title, base.get("name", "raider")]
	enemy["proper_name"] = kind == "tournament"
	enemy["realm"] = data.realms[c.realm_index].id
	enemy["stage"] = mini(c.stage + round_index, data.realms[c.realm_index].stage_count() - 1)
	enemy["lethal"] = false
	enemy["rewards"] = {}
	enemy["spar"] = kind == "tournament"
	for key in ["hp", "attack", "defense", "speed"]:
		enemy[key] = int(enemy.get(key, 0))
	return enemy


## Pays the tournament prize. Returns the notes to show.
static func pay_prize(data: GameData, c: CharacterData, event_id: String, flags: Dictionary, rng: RandomNumberGenerator) -> PackedStringArray:
	var prize: Dictionary = def_of(data, event_id)["tournament"].get("prize", {})
	var effects := {"items": (prize.get("items", {}) as Dictionary).duplicate()}
	var manuals: Array = prize.get("manuals", [])
	if not manuals.is_empty():
		var manual := String(manuals[rng.randi_range(0, manuals.size() - 1)])
		effects["items"][manual] = int(effects["items"].get(manual, 0)) + 1
	var notes := Effects.apply(c, data, effects, flags)
	var rep := int(prize.get("reputation", 0))
	if rep != 0 and not c.is_rogue():
		notes.append_array(Reputation.apply_changes(c, data, {String(c.sect["id"]): rep}))
	return notes


## The `activity` block of an event ({} when none): anyone may take part once per instance (FEST-003).
static func activity_of(data: GameData, event_id: String) -> Dictionary:
	return def_of(data, event_id).get("activity", {})


## "" if `c` can take part in the event's activity in `region_id`, otherwise the reason they cannot. No realm needed.
static func check_activity(data: GameData, active: Array, _c: CharacterData, event_id: String, region_id: String) -> String:
	var activity := activity_of(data, event_id)
	if activity.is_empty():
		return "Nothing like that is going on."
	var instance := instance_in(active, event_id, region_id)
	if instance.is_empty():
		return "The %s is not happening here." % String(activity.get("name", event_id))
	if bool(instance.get("activity_done", false)):
		return "You have already taken part this festival."
	return ""


## Takes part: marks the instance, applies `effects` and, when the bonus attribute reaches its `min`, the bonus text and effects.
## Returns {ok, reason, text, notes, days, bonus}.
static func do_activity(data: GameData, active: Array, c: CharacterData, event_id: String, region_id: String, flags: Dictionary) -> Dictionary:
	var reason := check_activity(data, active, c, event_id, region_id)
	if reason != "":
		return {"ok": false, "reason": reason, "text": "", "notes": PackedStringArray(), "days": 0, "bonus": false}
	var activity := activity_of(data, event_id)
	instance_in(active, event_id, region_id)["activity_done"] = true
	var text := String(activity["text"])
	var notes := Effects.apply(c, data, activity.get("effects", {}), flags)
	var got_bonus := false
	var bonus: Dictionary = activity.get("bonus", {})
	if not bonus.is_empty() and int(c.attributes.get(String(bonus["attribute"]), 0)) >= int(bonus["min"]):
		got_bonus = true
		text += " " + String(bonus["text"])
		notes.append_array(Effects.apply(c, data, bonus.get("effects", {}), flags))
	return {"ok": true, "reason": "", "text": text, "notes": notes, "days": int(activity.get("days", 0)), "bonus": got_bonus}


## GFX-097: the festival decoration looks `decor.look` may name (FestivalStall.LOOK_DRAW has the same keys).
const DECOR_LOOKS := ["boats", "drum", "kite", "lanterns", "moon"]


## Load errors for data/world_events.json.
static func validate(data: GameData) -> PackedStringArray:
	var errors: PackedStringArray = []
	for def: Dictionary in data.world_events.values():
		var id := String(def.get("id", ""))
		if def.get("festival", false) and not def.has("decor"):
			errors.append("Festival '%s' needs a decor" % id)
		if def.has("decor"):
			var decor: Variant = def["decor"]
			if not decor is Dictionary or not DECOR_LOOKS.has(String((decor as Dictionary).get("look", ""))):
				errors.append("World event '%s' decor.look must be one of %s" % [id, ", ".join(DECOR_LOOKS)])
			else:
				var cols: Variant = (decor as Dictionary).get("colors", [])
				if not cols is Array or (cols as Array).is_empty():
					errors.append("World event '%s' decor.colors must be a non-empty list" % id)
				else:
					for c in cols:
						if not (c is String and String(c).is_valid_html_color()):
							errors.append("World event '%s' decor color '%s' is not a hex colour" % [id, c])
		var chance := float(def.get("monthly_chance", -1.0))
		if chance < 0.0 or chance > 1.0:
			errors.append("World event '%s' monthly_chance must be in 0..1" % id)
		if int(def.get("min_days", 0)) < 1 or int(def.get("max_days", 0)) < int(def.get("min_days", 0)):
			errors.append("World event '%s' needs 1 <= min_days <= max_days" % id)
		var regions: Array = def.get("regions", [])
		if regions.is_empty():
			errors.append("World event '%s' needs regions" % id)
		for region in regions:
			if not data.regions.has(region):
				errors.append("World event '%s' has unknown region '%s'" % [id, region])
		var mods: Dictionary = def.get("modifiers", {})
		for key in mods:
			if not key in ["encounter_tags", "price_mult", "qi_density", "favor_mult"]:
				errors.append("World event '%s' has unknown modifier '%s'" % [id, key])
		for key in ["price_mult", "qi_density"]:
			if float(mods.get(key, 1.0)) <= 0.0:
				errors.append("World event '%s' %s must be > 0" % [id, key])
		if float(mods.get("favor_mult", 1.0)) < 1.0:
			errors.append("World event '%s' favor_mult must be >= 1.0" % id)
		if def.get("festival", false) and (not def.has("months") or (def["months"] as Array).is_empty()):
			errors.append("Festival '%s' needs fixed months (a monthly roll would draw the shared rng every month)" % id)  # SIM-122
		if def.has("months"):
			var months: Array = def["months"]
			if months.is_empty():
				errors.append("World event '%s' months must not be empty" % id)
			for month in months:
				if typeof(month) not in [TYPE_INT, TYPE_FLOAT] or int(month) < 1 or int(month) > 12:
					errors.append("World event '%s' has invalid month '%s'" % [id, str(month)])
		var stall_tags: Variant = def.get("stall_tags", [])
		if not (stall_tags is Array) or ((stall_tags as Array).is_empty() and def.has("stall_tags")):
			errors.append("World event '%s' stall_tags must be a non-empty list of strings" % id)
		else:
			for tag: Variant in stall_tags:
				if not (tag is String) or String(tag).is_empty():
					errors.append("World event '%s' stall_tags must be a non-empty list of strings" % id)
					break
		if def.has("guest_line"):
			var gl: Variant = def["guest_line"]
			if not (gl is String) or String(gl).is_empty() or not String(gl).contains("{names}"):
				errors.append("World event '%s' guest_line must be a non-empty string with {names}" % id)
		for item_id in def.get("shop_items", []):
			if not data.items.has(item_id) or int(data.items[item_id].get("price", 0)) <= 0:
				errors.append("World event '%s' shop_items needs a known item with a price: '%s'" % [id, item_id])
		var tournament: Dictionary = def.get("tournament", {})
		if def.has("tournament"):
			if int(tournament.get("rounds", 0)) < 1:
				errors.append("World event '%s' tournament needs rounds >= 1" % id)
			var prize: Dictionary = tournament.get("prize", {})
			for item_id in prize.get("items", {}):
				if not data.items.has(item_id):
					errors.append("World event '%s' prize has unknown item '%s'" % [id, item_id])
			for item_id in prize.get("manuals", []):
				if not data.items.has(item_id):
					errors.append("World event '%s' prize has unknown manual '%s'" % [id, item_id])
		if def.has("activity"):
			var activity: Dictionary = def["activity"]
			if String(activity.get("name", "")) == "" or String(activity.get("text", "")) == "":
				errors.append("World event '%s' activity needs a name and text" % id)
			if int(activity.get("days", -1)) < 0:
				errors.append("World event '%s' activity needs days >= 0" % id)
			if not activity.get("effects", null) is Dictionary:
				errors.append("World event '%s' activity needs effects" % id)
			if activity.has("bonus"):
				var bonus: Dictionary = activity["bonus"]
				if not data.attributes.any(func(a: Dictionary) -> bool: return String(a["id"]) == String(bonus.get("attribute", ""))):
					errors.append("World event '%s' activity bonus has unknown attribute '%s'" % [id, bonus.get("attribute", "")])
				if typeof(bonus.get("min")) not in [TYPE_INT, TYPE_FLOAT]:
					errors.append("World event '%s' activity bonus needs an int min" % id)
				if String(bonus.get("text", "")) == "" or not bonus.get("effects", null) is Dictionary:
					errors.append("World event '%s' activity bonus needs text and effects" % id)
		if def.has("defence"):
			if not data.enemies.has(String(def["defence"].get("enemy", ""))):
				errors.append("World event '%s' defence has unknown enemy" % id)
			if (def["defence"].get("effects", {}) as Dictionary).is_empty():
				errors.append("World event '%s' defence needs effects" % id)
	return errors
