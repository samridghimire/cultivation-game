class_name Exploration
extends RefCounted
## Pure rules for regions, travel and random encounters. Definitions live in
## data/regions.json and data/encounters.json. GameState calls these, applies
## time and fights, and emits events.

## How strongly Fortune shifts the odds of good vs bad encounters (per point
## above or below the average of 10).
const FORTUNE_WEIGHT_PER_POINT := 0.05
## Draws per gathering trip before the Fortune bonus.
const GATHER_ROLLS := 3
## Each past meeting divides a fading encounter's weight by 1 + count * DECAY, never below FLOOR (ENC-003).
const FRESHNESS_DECAY := 0.5
const FRESHNESS_FLOOR := 0.2


## Days the character has spent exploring a region (EXPL-001).
static func familiarity(c: CharacterData, region_id: String) -> int:
	return int(c.explore_days.get(region_id, 0))


static func add_explore_day(c: CharacterData, region_id: String) -> void:
	if region_id != "":
		c.explore_days[region_id] = familiarity(c, region_id) + 1


## The smallest `min_explores` above the current familiarity among encounters the region
## could hold for this character (realm and alignment only), or -1 (EXPL-001).
static func next_deep_path(c: CharacterData, data: GameData, region_id: String) -> int:
	var tags: Array = data.regions.get(region_id, {}).get("encounter_tags", [])
	var have := familiarity(c, region_id)
	var best := -1
	for e: Dictionary in data.encounters.values():
		if not e.has("min_explores") or not _shares_tag(e.get("tags", []), tags):
			continue
		var need := int(e["min_explores"])
		if need <= have or not realm_allows(c, data, e) or not alignment_allows(c, e) or not renown_allows(c, data, e, region_id):
			continue
		if best < 0 or need < best:
			best = need
	return best


## Encounter ids (data order) of deeper paths the character's days in the region have
## opened: `min_explores` reached, realm and alignment fit, `requires_flag` set and
## `blocked_by_flag` unset (GUIDE-016).
static func open_deep_paths(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int = -1) -> Array[String]:
	var out: Array[String] = []
	var tags: Array = data.regions.get(region_id, {}).get("encounter_tags", [])
	var have := familiarity(c, region_id)
	for e: Dictionary in data.encounters.values():
		if not e.has("min_explores") or not _shares_tag(e.get("tags", []), tags):
			continue
		if int(e["min_explores"]) > have or not realm_allows(c, data, e) or not alignment_allows(c, e) or not renown_allows(c, data, e, region_id):
			continue
		var needed: String = e.get("requires_flag", "")
		if needed != "" and not Effects.flag_active(flags, needed, today):
			continue
		var blocker: String = e.get("blocked_by_flag", "")
		if blocker != "" and Effects.flag_active(flags, blocker, today):
			continue
		out.append(String(e["id"]))
	return out


## The first open deep path that retires itself with a `blocked_by_flag` (met once), or {}.
static func deep_path_for(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int = -1) -> Dictionary:
	for id: String in open_deep_paths(c, data, region_id, flags, today):
		if String(data.encounters[id].get("blocked_by_flag", "")) != "":
			return data.encounters[id]
	return {}


## Whether the character has set foot in the region (TRAV-001).
static func visited(c: CharacterData, region_id: String) -> bool:
	return c.visited_regions.has(region_id)


## Records a region as visited. Returns true when it was new.
static func visit(c: CharacterData, region_id: String) -> bool:
	if region_id == "" or c.visited_regions.has(region_id):
		return false
	c.visited_regions.append(region_id)
	c.life_stats["regions_visited"] = c.visited_regions.size()
	return true


## Fills in the places a veteran of an older save has surely been (TRAV-003):
## the start region, the region of their abode, their sect's home region (every
## region with a sect hall when the sect names none), regions holding their
## bound anchors, and where their living spouses and children live.
static func backfill_visited(c: CharacterData, data: GameData, npcs: Dictionary) -> void:
	visit(c, data.start_region)
	if c.abode != "":
		visit(c, String(Abodes.get_def(data, c.abode).get("region", "")))
	var sect_home := Sects.home_region(data, String(c.sect.get("id", "")))
	if not c.is_rogue() and sect_home != "":
		visit(c, sect_home)
	elif not c.is_rogue():
		for region_id: String in data.regions:
			for place: Dictionary in data.regions[region_id].get("places", []):
				if place.get("type", "") == "sect_hall":
					visit(c, region_id)
	for anchor_id in c.anchors:
		if data.anchors.has(anchor_id):
			visit(c, CreationArtifact.anchor_region(data, anchor_id))
	for kin_id: String in c.spouses + c.children:
		var kin: CharacterData = npcs.get(kin_id)
		if kin != null and kin.alive:
			var home := Npcs.region_of(kin, data)
			if data.regions.has(home):
				visit(c, home)


## Gather places whose table lists `item_id` with a `seasons` restriction (WU-075):
## [{place, region_name, seasons}] in data order.
static func seasonal_sources(data: GameData, item_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for region: Dictionary in data.regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") != "gather":
				continue
			for entry: Dictionary in place.get("gather_table", []):
				if String(entry.get("item", "")) != item_id or entry.get("seasons", []).is_empty():
					continue
				out.append({"place": String(place.get("display_name", "")), "region_name": String(region.get("name", "")), "seasons": entry["seasons"].duplicate()})
	return out


static func region_name(data: GameData, region_id: String) -> String:
	return data.regions.get(region_id, {}).get("name", region_id)


## A flavour line for a quiet exploring day (C-029): deterministic by day number,
## draws no randomness. "" when the region defines none.
static func quiet_line(data: GameData, region_id: String, day: int) -> String:
	var lines: Array = data.regions.get(region_id, {}).get("quiet_lines", [])
	if lines.is_empty():
		return ""
	return String(lines[posmod(day, lines.size())])


## QI-003: the one qi number shown for a region: base density, deed/season flags, world events and, with a
## character, the weather over `days` days from `day`. GameState.region_qi_density, the arrival card, travel
## notes, the map and the Today lines all go through it.
static func effective_density(data: GameData, region_id: String, flags: Dictionary, day: int, events: Array = [], c: CharacterData = null, days: int = 1) -> float:
	var v := qi_density(data, region_id, flags, day, c) * WorldEvents.qi_multiplier(data, events, region_id)
	if c != null:
		v *= Weather.mean_qi_mult(data, region_id, c, maxi(day, 0), days)
	return v


## QI-003: "1.05", "1.5", "2": at most 2 decimals, no trailing zeros. Callers write "Qi x" + this.
static func format_density(v: float) -> String:
	var s := String.num(snappedf(v, 0.01), 2)
	if s.contains("."):
		s = s.rstrip("0").trim_suffix(".")
	return s


## The region's qi density. `flags` (the world flags) applies the region's `qi_flags` deed bonuses (QI-001).
## SECT-064: with `c`, a sect member at their home hall gets max(region density, the sect's hall_qi_density).
static func qi_density(data: GameData, region_id: String, flags: Dictionary = {}, today: int = -1, c: CharacterData = null) -> float:
	var base := float(data.regions.get(region_id, {}).get("qi_density", 1.0))
	base = maxf(base, Sects.hall_density(data, c, region_id))
	return base * (1.0 + qi_flag_bonus(data, region_id, flags, today))


## Summed bonus of the region's `qi_flags` entries whose world flag is truthy.
static func qi_flag_bonus(data: GameData, region_id: String, flags: Dictionary, today: int = -1) -> float:
	var total := 0.0
	for entry: Dictionary in data.regions.get(region_id, {}).get("qi_flags", []):
		if _qi_flag_on(flags, String(entry.get("flag", "")), today):
			total += float(entry.get("bonus", 0.0))
	return total


## A qi_flags world flag is on. A timed flag ({"until": day}, e.g. SEASON-007's shrine incense) only counts when
## `today` is given: without a day it would count forever after it was set.
static func _qi_flag_on(flags: Dictionary, key: String, today: int) -> bool:
	if today < 0 and flags.get(key) is Dictionary:
		return false
	return Effects.flag_active(flags, key, today)


## The `text` of each active qi_flags entry (empty texts skipped), e.g. "the valley guardian's seed".
static func qi_flag_reasons(data: GameData, region_id: String, flags: Dictionary, today: int = -1, c: CharacterData = null) -> PackedStringArray:
	var out := PackedStringArray()
	if Sects.hall_density(data, c, region_id) > float(data.regions.get(region_id, {}).get("qi_density", 1.0)):
		out.append("sect chamber")
	for entry: Dictionary in data.regions.get(region_id, {}).get("qi_flags", []):
		if _qi_flag_on(flags, String(entry.get("flag", "")), today) and String(entry.get("text", "")) != "":
			out.append(String(entry["text"]))
	return out


## True if region_id is the region you are in or a direct route target of it.
## An empty region_id (a realm-wide matter) counts as nearby.
static func is_nearby(data: GameData, from_region: String, region_id: String) -> bool:
	if region_id == "" or region_id == from_region:
		return true
	for route: Dictionary in data.regions.get(from_region, {}).get("routes", []):
		if route.get("to", "") == region_id:
			return true
	return false


## The highest regions.json `travel_speed` entry the character's realm has
## reached, or {} (on foot).
static func _speed_entry(c: CharacterData, data: GameData) -> Dictionary:
	var best := {}
	for entry: Dictionary in data.travel_speed:
		if c.realm_index >= data.realm_index_of(entry["min_realm"]):
			best = entry
	return best


## Days a journey of `base_days` takes this character (TRAV-007), at least 1.
static func travel_days(c: CharacterData, data: GameData, base_days: int) -> int:
	var entry := _speed_entry(c, data)
	if entry.is_empty():
		return base_days
	return maxi(1, ceili(base_days * float(entry["mult"])))


## How the character travels ("on your flying sword"), "" on foot.
static func travel_how(c: CharacterData, data: GameData) -> String:
	return String(_speed_entry(c, data).get("how", ""))


## Routes out of a region, each {to, name, days, base_days, ok, reason}.
static func routes(c: CharacterData, data: GameData, region_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for route: Dictionary in data.regions.get(region_id, {}).get("routes", []):
		var check := check_travel(c, data, region_id, route["to"])
		result.append({"to": route["to"], "name": region_name(data, route["to"]), "days": check["days"] if check["ok"] else travel_days(c, data, int(route.get("days", 1))), "base_days": int(route.get("days", 1)), "ok": check["ok"], "reason": check["reason"]})
	return result


## Returns {ok, reason, days}.
static func check_travel(c: CharacterData, data: GameData, from_id: String, to_id: String) -> Dictionary:
	for route: Dictionary in data.regions.get(from_id, {}).get("routes", []):
		if route.get("to", "") != to_id:
			continue
		var min_realm: String = route.get("min_realm", "")
		if min_realm != "" and c.realm_index < data.realm_index_of(min_realm):
			var realm_name := data.realms[data.realm_index_of(min_realm)].name
			return {"ok": false, "reason": "The way to %s is too perilous before %s." % [region_name(data, to_id), realm_name], "days": 0}
		var base_days := int(route.get("days", 1))
		return {"ok": true, "reason": "", "days": travel_days(c, data, base_days), "base_days": base_days}
	return {"ok": false, "reason": "There is no road from here to %s." % region_name(data, to_id), "days": 0}


## True when `c`'s realm (and, inside min_realm, stage) fits the encounter's
## min_realm / min_stage / max_realm, and (rogue_only / sect_only) that a sectless wanderer / a sect member is meeting it.
static func realm_allows(c: CharacterData, data: GameData, e: Dictionary) -> bool:
	if e.get("rogue_only", false) and not c.is_rogue():
		return false
	if e.get("sect_only", false) and c.is_rogue():
		return false
	if e.has("sect") and String(c.sect.get("id", "")) != String(e["sect"]):  # REVIEW: a happening for one sect's disciples
		return false
	if e.get("married_only", false) and Family.living_spouses(c).is_empty():
		return false
	if e.get("parent_only", false) and c.children.is_empty():
		return false
	if e.has("min_realm"):
		var min_index := data.realm_index_of(e["min_realm"])
		if c.realm_index < min_index:
			return false
		if e.has("min_stage") and c.realm_index == min_index and c.stage < int(e["min_stage"]):
			return false
	if e.has("max_realm") and c.realm_index > data.realm_index_of(e["max_realm"]):
		return false
	return true


## True when the character's renown tier in `region_id` reaches the encounter's
## `min_renown` (RENOWN-002; 0 = the first titled tier, Known). Encounters without it always pass; with it, no known region fails.
static func renown_allows(c: CharacterData, data: GameData, e: Dictionary, region_id: String) -> bool:
	if not e.has("min_renown"):
		return true
	return region_id != "" and Renown.tier_index(data, Renown.value(c, region_id)) - 1 >= int(e["min_renown"])


## Something happens on the road (TRAV-006): after a journey of `days`, with
## probability min(max_chance, chance_per_day * days) a road encounter rolls.
## Draws nothing from rng when regions.json has no `road` block.
static func road_chance(data: GameData, days: int) -> float:
	if data.road.is_empty():
		return 0.0
	return minf(float(data.road["max_chance"]), float(data.road["chance_per_day"]) * days)


## "Roads are quiet" / "Roads see traffic" for a trip of `days` (WU-080).
static func road_note(data: GameData, days: int) -> String:
	if road_chance(data, days) >= 0.3:
		return "Roads see traffic: the road is long; things may happen on the way."
	return "Roads are quiet."


## SIM-366: the first journey of `first_long_trip_days` or more always meets something on the road (until one is met).
static func first_long_trip(data: GameData, days: int, flags: Dictionary) -> bool:
	if data.road.is_empty() or flags.get("road_first_long_met", false):
		return false
	return days >= int(data.road.get("first_long_trip_days", 0)) and int(data.road.get("first_long_trip_days", 0)) > 0


## `from_region` / `to_region` (TRAVEL-001) name the journey: an encounter with `road_regions` is only eligible when
## one of them is listed (and then weighs x2); its `weather` gate reads the destination's weather on `day`.
## Calls without regions (old sims) only see encounters without `road_regions`, which keeps their output stable.
static func road_encounter(c: CharacterData, data: GameData, days: int, flags: Dictionary, rng: RandomNumberGenerator, season: String, day: int = -1, from_region: String = "", to_region: String = "", guaranteed: bool = false) -> Dictionary:
	if data.road.is_empty():
		return {}
	if not guaranteed and rng.randf() >= road_chance(data, days):
		return {}
	var ok := func(e: Dictionary) -> bool:
		if Folk.uses(e):
			return false
		if e.has("road_regions") and not ((e["road_regions"] as Array).has(from_region) or (e["road_regions"] as Array).has(to_region)):
			return false
		if e.has("weather") and day >= 0 and to_region != "" and not (e["weather"] as Array).has(Weather.of(data, to_region, day)):
			return false
		return true
	var pool := eligible_encounters(c, data, data.road["encounter_tags"], flags, null, 1.0, season, "", 0, ok, day)
	if pool.is_empty() and guaranteed:
		# SIM-420: the first long trip must meet the road: fall back to the road pool without the
		# road_regions / weather gates (every other gate, flags and realm included, still applies).
		var plain := func(e: Dictionary) -> bool:
			return not Folk.uses(e)
		pool = eligible_encounters(c, data, data.road["encounter_tags"], flags, null, 1.0, season, "", 0, plain, day)
	var total := 0.0
	for entry in pool:
		if entry["encounter"].has("road_regions"):
			entry["weight"] = float(entry["weight"]) * 2.0
		total += float(entry["weight"])
	if total <= 0.0:
		return {}
	var roll := rng.randf() * total
	for entry in pool:
		roll -= float(entry["weight"])
		if roll < 0.0:
			return entry["encounter"]
	return pool.back()["encounter"]


## The region's first-exploration discovery (TRAV-005): its `discovery`
## encounter when not yet found (flag "discovered_<region>") and the character
## qualifies, else {}.
static func discovery_for(c: CharacterData, data: GameData, region_id: String, flags: Dictionary) -> Dictionary:
	var id := String(data.regions.get(region_id, {}).get("discovery", ""))
	if id == "" or flags.get("discovered_" + region_id, false) or not data.encounters.has(id):
		return {}
	var e: Dictionary = data.encounters[id]
	if not realm_allows(c, data, e) or not alignment_allows(c, e) or not renown_allows(c, data, e, region_id):
		return {}
	return e


## SIM-305: realm index (Foundation Establishment) from which enemy_in_reach applies.
const FOE_REACH_FROM_REALM := 2


## Encounters that can happen for a place with `tags`, each paired with its
## Fortune-adjusted weight: [{encounter, weight}]. `rival` is `c`'s living
## rival (Rivals) or null; encounters with a `rival` condition need one.
## `misfortune_scale` multiplies misfortune weights (a clan estate's ward).
## `rival_favor` is the rival's favor toward `c`, for `rival_attitude` encounters (RIVAL-010).
## `folk_ok` (ENC-011) says whether an encounter naming people can happen here (Folk.available); none = always.
## `day` is the total day (ENC-010): happenings still resting then are skipped; -1 ignores rests.
static func eligible_encounters(c: CharacterData, data: GameData, tags: Array, flags: Dictionary, rival: CharacterData = null, misfortune_scale: float = 1.0, season: String = "", region_id: String = "", rival_favor: int = 0, folk_ok: Callable = Callable(), day: int = -1) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var fortune_shift := (c.attribute("fortune") - 10) * FORTUNE_WEIGHT_PER_POINT
	var unfaded_total := 0.0
	for e: Dictionary in data.encounters.values():
		if not _shares_tag(e.get("tags", []), tags):
			continue
		if e.get("discovery_only", false):
			continue
		if not encounter_fits_region(e, region_id):
			continue
		if not in_season(e, season):
			continue
		if resting(c, data, e, day):
			continue
		if not weather_allows(data, e, region_id, day):
			continue
		if e.has("min_explores") and (region_id == "" or familiarity(c, region_id) < int(e["min_explores"])):
			continue
		if not realm_allows(c, data, e):
			continue
		if not alignment_allows(c, e):
			continue
		if not renown_allows(c, data, e, region_id):
			continue
		if not Rivals.allows(c, rival, String(e.get("rival", ""))):
			continue
		if e.has("rival_attitude") and (rival == null or not Rivals.attitudes_of(e).has(Rivals.attitude(c, rival, rival_favor, data))):
			continue
		if folk_ok.is_valid() and not folk_ok.call(e):
			continue
		var blocker: String = e.get("blocked_by_flag", "")
		if blocker != "" and Effects.flag_active(flags, blocker, day):
			continue
		var needed_flag: String = e.get("requires_flag", "")
		if needed_flag != "" and not Effects.flag_active(flags, needed_flag, day):
			continue
		if e.get("only_if_applicable", false) and Effects.check(c, data, e.get("effects", {})) != "":
			continue
		if not enemy_in_reach(c, data, e):
			continue
		var weight := float(e.get("weight", 1))
		match e.get("kind", "neutral"):
			"fortune":
				weight *= maxf(0.1, 1.0 + fortune_shift)
			"misfortune":
				weight *= maxf(0.1, 1.0 - fortune_shift) * misfortune_scale
		if craft_open(c, e):
			weight *= CRAFT_WEIGHT_BOOST
		if not _may_fight(e):
			unfaded_total += weight
		result.append({"encounter": e, "weight": weight * freshness(c, e)})
	_keep_non_fight_share(result, unfaded_total)
	return result


## SIM-305: a happening that forces a fight (a top-level `enemy`) is skipped, not rolled, when a Foundation-or-later
## cultivator would meet a foe of their own realm more than one stage above them: a new realm is not a death sentence.
## Choice enemies are the player's pick (odds shown) and are never filtered.
static func enemy_in_reach(c: CharacterData, data: GameData, e: Dictionary) -> bool:
	var enemy: Dictionary = data.enemies.get(String(e.get("enemy", "")), {})
	if enemy.is_empty() or c.realm_index < FOE_REACH_FROM_REALM:
		return true
	if maxi(0, data.realm_index_of(enemy.get("realm", "mortal"))) != c.realm_index:
		return true
	return int(enemy.get("stage", 0)) <= c.stage + 1


## SIM-306: an encounter with `regions` only rolls while exploring one of them (a call that names no region, as old
## tests and sims do, is not filtered); without `regions` it fits anywhere its tags match. The one filter rolls, plates, hints and counts all share.
static func encounter_fits_region(e: Dictionary, region_id: String) -> bool:
	if not e.has("regions"):
		return true
	return region_id == "" or (e["regions"] as Array).has(region_id)


## GUIDE-030: ids of the enemies of fight encounters exploring `region_id` can
## roll for `c` now (same filtering as roll_encounter, no rival), most likely
## first, without repeats.
static func eligible_fights(c: CharacterData, data: GameData, tags: Array, flags: Dictionary, season: String, region_id: String, day: int = -1) -> Array[String]:
	var pool := eligible_encounters(c, data, tags, flags, null, 1.0, season, region_id, 0, Callable(), day)
	pool.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["weight"]) > float(b["weight"]))
	var ids: Array[String] = []
	for entry in pool:
		var enemy_id := String(entry["encounter"].get("enemy", ""))
		if enemy_id != "" and data.enemies.has(enemy_id) and not ids.has(enemy_id):
			ids.append(enemy_id)
	return ids


## Whether familiar sights of this encounter fade: a plain, repeatable-by-chance event
## (no enemy, not a one-shot, not conditional, not marked `repeatable`).
static func fades(e: Dictionary) -> bool:
	return not _may_fight(e) and String(e.get("blocked_by_flag", "")) == "" \
		and not e.get("only_if_applicable", false) and not e.get("discovery_only", false) \
		and not e.get("repeatable", false)


## True when the encounter starts a fight itself or offers one as a choice.
static func _may_fight(e: Dictionary) -> bool:
	if String(e.get("enemy", "")) != "":
		return true
	for choice: Dictionary in e.get("choices", []):
		if String(choice.get("enemy", "")) != "":
			return true
	return false


## 1.0 for encounters that do not fade, else 1 / (1 + DECAY * times met), at least FLOOR.
static func freshness(c: CharacterData, e: Dictionary) -> float:
	if not fades(e):
		return 1.0
	return maxf(FRESHNESS_FLOOR, 1.0 / (1.0 + FRESHNESS_DECAY * int(c.encounter_counts.get(String(e.get("id", "")), 0))))


## ENC-013: false when `e` lists `weather` kinds and `Weather.of` for `region_id` on `day` is none of
## them. Ignored with no region or day < 0, like `resting`.
static func weather_allows(data: GameData, e: Dictionary, region_id: String, day: int) -> bool:
	if day < 0 or region_id == "" or not e.has("weather"):
		return true
	return (e["weather"] as Array).has(Weather.of(data, region_id, day))


## ENC-010: true while a fading happening `c` met before is still resting, i.e. fewer than its
## `rest_days` (per encounter, else the top-level default) have passed since `encounter_last_day`.
## ENC-013: a repeatable happening rests only when it sets `rest_days` itself.
static func resting(c: CharacterData, data: GameData, e: Dictionary, day: int) -> bool:
	if day < 0 or not (fades(e) or e.has("rest_days")):
		return false
	var id := String(e.get("id", ""))
	if not c.encounter_last_day.has(id):
		return false
	var rest := int(e.get("rest_days", data.encounter_rest_days))
	return rest > 0 and day - int(c.encounter_last_day[id]) < rest


## Counts one meeting of `e` (called when an encounter happens).
static func note_met(c: CharacterData, e: Dictionary, day: int = -1) -> void:
	var id := String(e.get("id", ""))
	if id != "":
		if day >= 0:
			c.encounter_last_day[id] = day
		c.encounter_counts[id] = int(c.encounter_counts.get(id, 0)) + 1
		c.life_stats["happenings_seen"] = c.encounter_counts.size()


## How much of a region's happenings the character has seen (EXPL-002): {met, total} over
## encounters sharing a tag with the region that are not flag-gated, rival or discovery-only;
## unmet ones outside the character's realm or alignment range are left out (a Foundation
## cultivator can no longer meet a Qi Refining-only happening). Met = ever met, or retired
## by its `blocked_by_flag`.
static func region_progress(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> Dictionary:
	var tags: Array = data.regions.get(region_id, {}).get("encounter_tags", [])
	var met := 0
	var total := 0
	for e: Dictionary in data.encounters.values():
		if not _shares_tag(e.get("tags", []), tags):
			continue
		if String(e.get("requires_flag", "")) != "" or String(e.get("rival", "")) != "" or e.has("rival_attitude") or e.get("discovery_only", false):
			continue
		var blocker := String(e.get("blocked_by_flag", ""))
		var seen: bool = int(c.encounter_counts.get(String(e.get("id", "")), 0)) > 0 or (blocker != "" and flags.get(blocker, false))
		# Unseen happenings the character can no longer (or cannot yet) meet are left out.
		if not seen and (not realm_allows(c, data, e) or not alignment_allows(c, e) or not renown_allows(c, data, e, region_id)):
			continue
		total += 1
		if seen:
			met += 1
	return {"met": met, "total": total}


## True when the character knows a region completely (EXPL-003): every happening they can
## meet is met (`region_progress`), its discovery (if any) is found, and no deep path that
## retires itself is still waiting. Realm-gated encounters can make this false again.
static func mastered(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int = -1) -> bool:
	var progress := region_progress(c, data, region_id, flags)
	if int(progress["total"]) <= 0 or int(progress["met"]) < int(progress["total"]):
		return false
	if String(data.regions.get(region_id, {}).get("discovery", "")) != "" and not flags.get("discovered_" + region_id, false):
		return false
	if next_deep_path(c, data, region_id) != -1:
		return false
	for id in open_deep_paths(c, data, region_id, flags, today):
		if String(data.encounters[id].get("blocked_by_flag", "")) != "":
			return false
	return true


## Rescales the non-fight entries so their total weight is `before` (what it was without fading):
## fresh encounters take the share familiar ones gave up; the fight share is unchanged.
static func _keep_non_fight_share(pool: Array[Dictionary], before: float) -> void:
	var after := 0.0
	for entry in pool:
		var e: Dictionary = entry["encounter"]
		if _may_fight(e):
			continue
		after += entry["weight"]
	if after <= 0.0:
		return
	var k := before / after
	for entry in pool:
		if not _may_fight(entry["encounter"]):
			entry["weight"] = float(entry["weight"]) * k


## What exploring a place with `tags` might bring, from the eligible encounters (no rival):
## {fight, choice, fortune, misfortune, other: shares 0..1 summing to 1,
## foes: [{name, danger, lethal}] most dangerous first, at most 4}. Encounters with an
## enemy count as `fight`, those with choices as `choice`, the rest by their kind.
static func outlook(c: CharacterData, data: GameData, tags: Array, flags: Dictionary, season: String = "", region_id: String = "", day: int = -1, folk_ok: Callable = Callable()) -> Dictionary:
	var sums := {"fight": 0.0, "choice": 0.0, "fortune": 0.0, "misfortune": 0.0, "other": 0.0}
	var foes: Array[Dictionary] = []
	var seen := {}
	var total := 0.0
	for entry in eligible_encounters(c, data, tags, flags, null, 1.0, season, region_id, 0, folk_ok, day):
		var e: Dictionary = entry["encounter"]
		var weight: float = entry["weight"]
		var bucket := "other"
		if String(e.get("enemy", "")) != "":
			bucket = "fight"
			var enemy_id := String(e["enemy"])
			if not seen.has(enemy_id) and data.enemies.has(enemy_id):
				seen[enemy_id] = true
				var enemy: Dictionary = data.enemies[enemy_id]
				foes.append({"id": enemy_id, "name": String(enemy.get("name", enemy_id)), "danger": Combat.danger_label(c, data, enemy), "chance": Combat.win_chance(c, data, enemy), "reason": Combat.odds_reason(c, data, enemy), "lethal": bool(enemy.get("lethal", false))})
		elif e.has("choices"):
			bucket = "choice"
		elif e.get("kind", "neutral") in ["fortune", "misfortune"]:
			bucket = String(e["kind"])
		sums[bucket] += weight
		total += weight
	var out := {"foes": []}
	for key: String in sums:
		out[key] = sums[key] / total if total > 0.0 else (1.0 if key == "other" else 0.0)
	var rank := {"Deadly": 0, "Dangerous": 1, "Risky": 2, "Even": 3, "Weak": 4}
	foes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return rank.get(a["danger"], 5) < rank.get(b["danger"], 5))
	out["foes"] = foes.slice(0, 4)
	return out


## SEASON-022: the region's explore sites (place dicts, data order) whose encounter pool holds a fight against
## `enemy_id` for `c`. Looks at every eligible encounter, not the 4-foe `outlook` summary. Pure.
static func sites_with_foe(c: CharacterData, data: GameData, region_id: String, enemy_id: String, season: String = "", day: int = -1, folk_ok: Callable = Callable()) -> Array:
	var out: Array = []
	var region: Dictionary = data.regions.get(region_id, {})
	for pl: Dictionary in region.get("places", []):
		if String(pl.get("type", "")) != "explore":
			continue
		for entry in eligible_encounters(c, data, roll_tags(data, region_id, pl), {}, null, 1.0, season, region_id, 0, folk_ok, day):
			if String(entry["encounter"].get("enemy", "")) == enemy_id:
				out.append(pl)
				break
	return out


## SIM-273: the base tags exploring `place` in `region_id` rolls: the place's own `explore_tags`, else the region's
## `encounter_tags`. Keep in step with `GameState._explore_day` (world-event tags are added there, not counted here).
static func roll_tags(data: GameData, region_id: String, place: Dictionary = {}) -> Array:
	var own: Array = place.get("explore_tags", [])
	if not own.is_empty():
		return own.duplicate()
	return (data.regions.get(region_id, {}).get("encounter_tags", []) as Array).duplicate()


## SIM-273: ids of the encounters at `place` that `c` has never met and that are not fight-only (a fight with a plain
## choice counts). Each id once. Pure.
static func unmet_ids_at_place(c: CharacterData, data: GameData, region_id: String, place: Dictionary, flags: Dictionary, season: String = "", day: int = -1, folk_ok: Callable = Callable()) -> Dictionary:
	var seen: Dictionary = {}
	for entry in eligible_encounters(c, data, roll_tags(data, region_id, place), flags, null, 1.0, season, region_id, 0, folk_ok, day):
		var e: Dictionary = entry["encounter"]
		var id := String(e.get("id", ""))
		if id == "" or seen.has(id) or int(c.encounter_counts.get(id, 0)) > 0:
			continue
		if _may_fight(e) and (e.get("choices", []) as Array).is_empty():
			continue
		seen[id] = true
	return seen


## SIM-273: how many such unmet encounters `place` can roll.
static func unmet_at_place(c: CharacterData, data: GameData, region_id: String, place: Dictionary, flags: Dictionary, season: String = "", day: int = -1, folk_ok: Callable = Callable()) -> int:
	return unmet_ids_at_place(c, data, region_id, place, flags, season, day, folk_ok).size()


## SIM-263: how many distinct unmet encounters the explore places of `region_id` can roll for `c`. Pure.
static func unmet_happenings(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, season: String = "", day: int = -1, folk_ok: Callable = Callable()) -> int:
	var seen: Dictionary = {}
	for pl: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(pl.get("type", "")) == "explore":
			seen.merge(unmet_ids_at_place(c, data, region_id, pl, flags, season, day, folk_ok))
	return seen.size()


## SIM-274: true when `place` holds an unmet encounter with a choice that needs a profession `c` holds
## (`requires.min_profession`), i.e. a craft happening this character can answer with their trade. Pure.
static func has_unmet_craft_at_place(c: CharacterData, data: GameData, region_id: String, place: Dictionary, flags: Dictionary, season: String = "", day: int = -1, folk_ok: Callable = Callable()) -> bool:
	if c.professions.is_empty():
		return false
	# SIM-367: only the one-off craft happenings (gated by their own met_ flag) whose craft choice the character's rank opens,
	# and only when they hold a fair share of the place's rolls (35 stories at Beast Ridge made every place look like a craft place).
	var total := 0.0
	var craft_w := 0.0
	for entry in eligible_encounters(c, data, roll_tags(data, region_id, place), flags, null, 1.0, season, region_id, 0, folk_ok, day):
		var e: Dictionary = entry["encounter"]
		total += float(entry["weight"])
		if int(c.encounter_counts.get(String(e.get("id", "")), 0)) == 0 and craft_open(c, e):
			craft_w += float(entry["weight"])
	return total > 0.0 and craft_w / total >= CRAFT_PLACE_MIN_SHARE


const CRAFT_PLACE_MIN_SHARE := 0.08
## SIM-367: a one-off craft happening (own met_ flag) whose craft choice the character's trade rank opens rolls this much
## heavier: at weight 1 among ~50 it was met by 0 of 10 crafters in a year (~2% of a place's rolls).
const CRAFT_WEIGHT_BOOST := 10.0


## SIM-367: true when `e` is a one-off craft happening with a choice needing a profession `c` holds at the required rank. Pure.
static func craft_open(c: CharacterData, e: Dictionary) -> bool:
	if c.professions.is_empty() or String(e.get("blocked_by_flag", "")) != "met_" + String(e.get("id", "")):
		return false
	for ch: Dictionary in e.get("choices", []):
		var req: Dictionary = (ch.get("requires", {}) as Dictionary).get("min_profession", {})
		for prof: String in req:
			if c.professions.has(prof) and int((c.professions[prof] as Dictionary).get("rank", 0)) >= int(req[prof]):
				return true
	return false


## SIM-281: consecutive explores at a place that met nothing new before it counts as dry, and for how many days it is skipped.
const DRY_AFTER := 3
const DRY_SKIP_DAYS := 30


static func dry_key(place: Dictionary) -> String:
	return Places.place_key(String(place.get("display_name", place.get("name", ""))))


## SIM-281: the explore place of `region_id` a day of exploring with `tags` and `look` was spent at, {} if none matches.
static func place_for_explore(data: GameData, region_id: String, tags: Array, look: String) -> Dictionary:
	for pl: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(pl.get("type", "")) == "explore" and String(pl.get("look", "")) == look and (pl.get("explore_tags", []) as Array) == tags:
			return pl
	return {}


## SIM-281: records one explore day at `place`: `met_new` resets its dry run, otherwise the run grows and, from DRY_AFTER on, stamps the day it went dry.
static func note_explore(flags: Dictionary, place: Dictionary, met_new: bool, day: int) -> void:
	if place.is_empty():
		return
	var key := dry_key(place)
	if met_new:
		flags["explore_dry_" + key] = 0
		return
	var n := int(flags.get("explore_dry_" + key, 0)) + 1
	flags["explore_dry_" + key] = n
	if n >= DRY_AFTER:
		flags["explore_dry_day_" + key] = day


## SIM-281: true while `place` is resting after DRY_AFTER dry explores in a row (DRY_SKIP_DAYS from the day it went dry).
static func is_dry(flags: Dictionary, place: Dictionary, day: int) -> bool:
	var key := dry_key(place)
	return int(flags.get("explore_dry_" + key, 0)) >= DRY_AFTER and day - int(flags.get("explore_dry_day_" + key, -999)) < DRY_SKIP_DAYS


## WU-792: days until a resting place opens again (0 when it is not resting).
static func dry_days_left(flags: Dictionary, place: Dictionary, day: int) -> int:
	if not is_dry(flags, place, day):
		return 0
	return DRY_SKIP_DAYS - (day - int(flags.get("explore_dry_day_" + dry_key(place), -999)))


## WU-792: the story note's words while a place rests (stories remain).
const RESTING_TIP := "You have explored here several times without meeting anything new. Stories that need a season, a stage or luck will come back."


static func resting_line(days_left: int) -> String:
	return "Quiet here for now: come back in about %d day%s" % [days_left, "" if days_left == 1 else "s"]


## SIM-273: the region's explore place with the most unmet encounters: {"name", "unmet"}, {} when none has any.
static func best_explore_place(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, season: String = "", day: int = -1) -> Dictionary:
	var best: Dictionary = {}
	for pl: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(pl.get("type", "")) != "explore":
			continue
		var n := unmet_at_place(c, data, region_id, pl, flags, season, day)
		if n > 0 and day >= 0 and is_dry(flags, pl, day):  # SIM-281
			continue
		if n > 0 and (best.is_empty() or n > int(best["unmet"])):
			best = {"name": String(pl.get("display_name", pl.get("name", ""))), "unmet": n}
	return best


## WU-785: what the "New stories here" line counts (its tooltip).
const NEW_STORIES_TIP := "Happenings at this place you have not met yet; fights without a choice do not count. More open as your realm grows."


## WU-774: the explore card's "anything new here?" line, from `unmet_happenings`. Words only, never ids or exact counts.
static func new_stories_line(unmet: int) -> String:
	if unmet >= 5:
		return "New stories here: many"
	if unmet >= 2:
		return "New stories here: a few"
	if unmet == 1:
		return "New stories here: one"
	return "New stories here: none left for your realm"


## Picks a weighted random encounter, or {} if none are eligible.
static func roll_encounter(c: CharacterData, data: GameData, tags: Array, flags: Dictionary, rng: RandomNumberGenerator, rival: CharacterData = null, misfortune_scale: float = 1.0, season: String = "", region_id: String = "", rival_favor: int = 0, folk_ok: Callable = Callable(), day: int = -1) -> Dictionary:
	var pool := eligible_encounters(c, data, tags, flags, rival, misfortune_scale, season, region_id, rival_favor, folk_ok, day)
	var total := 0.0
	for entry in pool:
		total += entry["weight"]
	if total <= 0.0:
		return {}
	var roll := rng.randf() * total
	for entry in pool:
		roll -= entry["weight"]
		if roll < 0.0:
			return entry["encounter"]
	return pool.back()["encounter"]


## Applies an encounter's non-combat part. Returns {ok, reason, notes, days, enemy}.
## `enemy` is an enemy id the caller must fight ("" = none).
static func resolve(c: CharacterData, data: GameData, encounter: Dictionary, flags: Dictionary, region_id: String = "") -> Dictionary:
	var effects: Dictionary = encounter.get("effects", {})
	var notes: PackedStringArray = []
	# Losses the player cannot cover (e.g. a pickpocket finding an empty
	# pouch) are clamped instead of refusing the encounter.
	effects = _clamp_losses(c, effects)
	if not effects.is_empty():
		notes = Effects.apply(c, data, effects, flags, region_id)
	return {"ok": true, "reason": "", "notes": notes, "days": int(encounter.get("days", 0)), "enemy": encounter.get("enemy", "")}


## Whether `c`'s alignment is within `entry`'s optional `min_alignment` /
## `max_alignment` (inclusive), e.g. righteous enforcers only hunt the wicked.
static func alignment_allows(c: CharacterData, entry: Dictionary) -> bool:
	if entry.has("min_alignment") and c.alignment < int(entry["min_alignment"]):
		return false
	if entry.has("max_alignment") and c.alignment > int(entry["max_alignment"]):
		return false
	return true


# --- Choices (W-004c) ----------------------------------------------------------

## Why `c` cannot pick `choice` (an entry of an encounter's `choices`), or ""
## if they can. `requires`: {min_realm, min_alignment, max_alignment, flag};
## the choice's effects must also be payable (e.g. items it costs).
static func check_choice(c: CharacterData, data: GameData, choice: Dictionary, flags: Dictionary, today: int = -1) -> String:
	var req: Dictionary = choice.get("requires", {})
	if req.has("min_realm") and c.realm_index < data.realm_index_of(req["min_realm"]):
		return "Only a cultivator of %s or above could do that." % data.realms[data.realm_index_of(req["min_realm"])].name
	if req.has("min_alignment") and c.alignment < int(req["min_alignment"]):
		return "Your heart is too dark for that."
	if req.has("max_alignment") and c.alignment > int(req["max_alignment"]):
		return "You are too soft-hearted for that."
	if req.has("flag") and not Effects.flag_active(flags, String(req["flag"]), today):
		return "You lack the knowledge for that."
	var offer: Dictionary = choice.get("offer", {})
	if not offer.is_empty() and offer_stacks(c, data, offer).size() == 0:
		return "You carry nothing to offer (%s)." % String(offer["tag"])
	var min_attrs: Dictionary = req.get("min_attributes", {})
	for attr_id: String in min_attrs:
		if c.attribute(attr_id) < int(min_attrs[attr_id]):
			return "You need %s %d for that." % [_attribute_name(data, attr_id), int(min_attrs[attr_id])]
	var min_profs: Dictionary = req.get("min_profession", {})
	for prof_id: String in min_profs:
		var rank := int(min_profs[prof_id])
		if not data.professions.has(prof_id):
			continue
		if not c.professions.has(prof_id):
			return "You need to practise %s for that." % data.professions[prof_id].name
		if Professions.rank_of(c, prof_id) < rank:
			return "You need to be %s %s for that." % [Text.a(data.profession_rank_names[clampi(rank, 0, Professions.max_rank(data))]), data.professions[prof_id].name]
	return Effects.check(c, data, choice.get("effects", {}))


## ENC-012: the items a choice's `offer` {tag, count} would take, cheapest first (price, then id):
## [{id, count}]. Empty when the player does not hold `count` items with that tag.
static func offer_stacks(c: CharacterData, data: GameData, offer: Dictionary) -> Array[Dictionary]:
	var need := int(offer.get("count", 1))
	var held: Array[Dictionary] = []
	var total := 0
	for item_id: String in c.inventory:
		var n := c.item_count(item_id)
		if n > 0 and (data.items.get(item_id, {}).get("tags", []) as Array).has(String(offer.get("tag", ""))):
			held.append({"id": item_id, "count": n, "price": int(data.items[item_id].get("price", 0))})
			total += n
	var out: Array[Dictionary] = []
	if total < need:
		return out
	held.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["price"]) < int(b["price"]) or (int(a["price"]) == int(b["price"]) and String(a["id"]) < String(b["id"])))
	for h in held:
		if need <= 0:
			break
		var take := mini(int(h["count"]), need)
		out.append({"id": h["id"], "count": take})
		need -= take
	return out


## Short tag naming what a choice checks or costs ("Comprehension 12", "Doctor, Apprentice",
## "Virtuous", "30 stones", "2 Healing Pill"), or "".
static func check_tag(data: GameData, choice: Dictionary) -> String:
	var req: Dictionary = choice.get("requires", {})
	var parts: PackedStringArray = []
	var min_attrs: Dictionary = req.get("min_attributes", {})
	for attr_id: String in min_attrs:
		parts.append("%s %d" % [_attribute_name(data, attr_id), int(min_attrs[attr_id])])
	var min_profs: Dictionary = req.get("min_profession", {})
	for prof_id: String in min_profs:
		var rank := clampi(int(min_profs[prof_id]), 0, Professions.max_rank(data))
		var prof_name: String = data.professions[prof_id].name if data.professions.has(prof_id) else prof_id
		parts.append("%s, %s" % [prof_name, data.profession_rank_names[rank]])
	if req.has("min_alignment"):
		parts.append(Alignment.tier_name(int(req["min_alignment"]), data))
	if req.has("max_alignment"):
		parts.append(Alignment.tier_name(int(req["max_alignment"]), data))
	var offer: Dictionary = choice.get("offer", {})
	if not offer.is_empty():
		parts.append("%d %s" % [int(offer["count"]), String(offer["tag"])])
	var items: Dictionary = choice.get("effects", {}).get("items", {})
	for item_id: String in items:
		var delta := int(items[item_id])
		if delta >= 0:
			continue
		if item_id == "spirit_stone":
			parts.append("%d stones" % -delta)
		else:
			parts.append("%d %s" % [-delta, Items.item_plural(data, item_id, -delta)])
	return ", ".join(parts)


static func _attribute_name(data: GameData, attr_id: String) -> String:
	for a: Dictionary in data.attributes:
		if String(a.get("id", "")) == attr_id:
			return String(a.get("name", attr_id))
	return attr_id


## The choices of `encounter` for `c`: [{index, label, disabled, reason, fight, check}].
static func choices(c: CharacterData, data: GameData, encounter: Dictionary, flags: Dictionary, people: Dictionary = {}, today: int = -1) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var list: Array = encounter.get("choices", [])
	for i in list.size():
		var reason := check_choice(c, data, list[i], flags, today)
		var foe := choice_foe(c, data, list[i], people)
		var chance := -1.0
		var loss := ""
		var cost := ""
		if reason == "" and not foe.is_empty():
			chance = Combat.win_chance(c, data, foe)
			cost = Combat.odds_cost_clause(c, data, foe)  # WU-841
			if bool(list[i].get("fight_rival", false)) and not bool(list[i].get("spar", false)):
				loss = Combat.loss_cost_text(c, data, foe)  # SIM-235
		out.append({"index": i, "label": String(list[i].get("label", "")), "disabled": reason != "", "reason": reason, "fight": list[i].has("enemy") or bool(list[i].get("fight_rival", false)), "check": check_tag(data, list[i]), "chance": chance, "lethal": bool(foe.get("lethal", false)), "loss": loss, "cost": cost, "foe": foe})
		if list[i].has("check"):
			out[i]["chance"] = check_chance(c, list[i])
			out[i]["roll"] = true
	return out


## ENC-008: the chance an attribute `check` {attribute, target} choice succeeds, clamped 0.1..0.9; -1.0 when the choice has no check.
static func check_chance(c: CharacterData, choice: Dictionary) -> float:
	var check: Dictionary = choice.get("check", {})
	if check.is_empty():
		return -1.0
	return clampf(float(c.attribute(String(check["attribute"]))) / float(check["target"]), 0.1, 0.9)


## The foe a choice fights ({} when none): the player's rival (needs `people`) or its enemy id.
static func choice_foe(c: CharacterData, data: GameData, choice: Dictionary, people: Dictionary) -> Dictionary:
	if bool(choice.get("fight_rival", false)):
		var rival := Rivals.rival_of(c, people)
		return Karma.npc_enemy(rival, data, c) if rival != null else {}
	var id := String(choice.get("enemy", ""))
	if data.enemies.has(id):
		return data.enemies[id]
	return {}


## Applies choice `index` of `encounter`. Returns {ok, reason, text, notes,
## days, enemy, karma}; `enemy` is an enemy id the caller must fight ("" = none)
## and `karma` is true when the choice shifted alignment. A choice with a
## `check` rolls `rng` (no rng = the check succeeds); on failure its `on_fail`
## block is applied instead and `failed` is true.
static func resolve_choice(c: CharacterData, data: GameData, encounter: Dictionary, index: int, flags: Dictionary, region_id: String = "", rng: RandomNumberGenerator = null, today: int = -1) -> Dictionary:
	var list: Array = encounter.get("choices", [])
	if index < 0 or index >= list.size():
		return {"ok": false, "reason": "That is not a choice here.", "text": "", "notes": PackedStringArray(), "days": 0, "enemy": "", "karma": false}
	var choice: Dictionary = list[index]
	var reason := check_choice(c, data, choice, flags, today)
	if reason != "":
		return {"ok": false, "reason": reason, "text": "", "notes": PackedStringArray(), "days": 0, "enemy": "", "karma": false}
	var original := choice
	var failed := choice.has("check") and rng != null and rng.randf() >= check_chance(c, choice)
	var verdict := check_verdict(choice, failed)
	if failed:
		choice = choice["on_fail"]
	var effects: Dictionary = choice.get("effects", {})
	var notes := Effects.apply(c, data, effects, flags, region_id, today) if not effects.is_empty() else PackedStringArray()
	var text := String(choice.get("text", ""))
	if not failed and original.has("offer"):  # ENC-012: the offering is taken
		var given: PackedStringArray = []
		for stack in offer_stacks(c, data, original["offer"]):
			c.add_item(String(stack["id"]), -int(stack["count"]))
			given.append("%d %s" % [int(stack["count"]), Items.item_plural(data, String(stack["id"]), int(stack["count"]))])
		text = (text + " " if text != "" else "") + "You leave %s." % ", ".join(given)
	return {"ok": true, "reason": "", "text": text, "notes": notes, "days": int(choice.get("days", 0)), "enemy": String(choice.get("enemy", "")), "karma": effects.has("alignment"), "failed": failed, "verdict": verdict}


## WU-300: the line saying whether an attribute `check` choice passed ("Your Comprehension carried it." /
## "It was beyond you."); "" for a choice without a check.
static func check_verdict(choice: Dictionary, failed: bool) -> String:
	if not choice.has("check"):
		return ""
	if failed:
		return "It was beyond you."
	return "Your %s carried it." % String(choice["check"].get("attribute", "")).capitalize()


## Load errors for encounter `choices`, `requires_flag` and alignment bounds.
static func validate_choices(data: GameData) -> PackedStringArray:
	var errors: PackedStringArray = []
	for e: Dictionary in data.encounters.values():
		if e.has("requires_flag") and String(e["requires_flag"]) == "":
			errors.append("Encounter '%s' has an empty requires_flag" % e["id"])
		errors.append_array(_validate_alignment_bounds(data, e, "Encounter '%s'" % e["id"]))
		if not e.has("choices"):
			continue
		var list: Array = e["choices"]
		if list.size() < 2:
			errors.append("Encounter '%s' needs at least 2 choices" % e["id"])
		if e.has("enemy"):
			errors.append("Encounter '%s' with choices must put its enemy in a choice" % e["id"])
		for choice: Dictionary in list:
			var label := String(choice.get("label", ""))
			if label == "":
				errors.append("Encounter '%s' has a choice without a label" % e["id"])
			if choice.has("enemy") and not data.enemies.has(choice["enemy"]):
				errors.append("Encounter '%s' choice '%s' has unknown enemy '%s'" % [e["id"], label, choice["enemy"]])
			for item_id in choice.get("effects", {}).get("items", {}):
				if not data.items.has(item_id):
					errors.append("Encounter '%s' choice '%s' references unknown item '%s'" % [e["id"], label, item_id])
			if choice.get("effects") is Dictionary and (choice["effects"] as Dictionary).has("injury"):
				errors.append_array(Effects.validate(data, {"injury": choice["effects"]["injury"]}, "Encounter '%s' choice '%s'" % [e["id"], label]))
			var req: Dictionary = choice.get("requires", {})
			if req.has("min_realm") and data.realm_index_of(String(req["min_realm"])) < 0:
				errors.append("Encounter '%s' choice '%s' has unknown min_realm '%s'" % [e["id"], label, req["min_realm"]])
			errors.append_array(_validate_alignment_bounds(data, req, "Encounter '%s' choice '%s'" % [e["id"], label]))
			var min_attrs: Dictionary = req.get("min_attributes", {})
			for attr_id: String in min_attrs:
				if not data.attribute_ids().has(attr_id):
					errors.append("Encounter '%s' choice '%s' min_attributes has unknown attribute '%s'" % [e["id"], label, attr_id])
				if not (min_attrs[attr_id] is int or min_attrs[attr_id] is float) or int(min_attrs[attr_id]) < 1:
					errors.append("Encounter '%s' choice '%s' min_attributes '%s' needs a whole number >= 1" % [e["id"], label, attr_id])
			var min_profs: Dictionary = req.get("min_profession", {})
			for prof_id: String in min_profs:
				if not data.professions.has(prof_id):
					errors.append("Encounter '%s' choice '%s' min_profession has unknown profession '%s'" % [e["id"], label, prof_id])
				if not (min_profs[prof_id] is int or min_profs[prof_id] is float) or int(min_profs[prof_id]) < 0 or int(min_profs[prof_id]) > Professions.max_rank(data):
					errors.append("Encounter '%s' choice '%s' min_profession '%s' needs a rank from 0 to %d" % [e["id"], label, prof_id, Professions.max_rank(data)])
			if choice.has("offer"):
				var offer: Variant = choice["offer"]
				var tag_used := false
				if offer is Dictionary:
					for item: Dictionary in data.items.values():
						if (item.get("tags", []) as Array).has(String(offer.get("tag", ""))):
							tag_used = true
				if not tag_used:
					errors.append("Encounter '%s' choice '%s' offer needs a tag that some item has" % [e["id"], label])
				if not (offer is Dictionary and (offer.get("count") is int or offer.get("count") is float) and int(offer["count"]) >= 1 and int(offer["count"]) <= 10):
					errors.append("Encounter '%s' choice '%s' offer count must be 1..10" % [e["id"], label])
			if int(choice.get("days", 0)) < 0:
				errors.append("Encounter '%s' choice '%s' needs days >= 0" % [e["id"], label])
			if choice.has("renown"):
				var rn: Variant = choice["renown"]
				if (typeof(rn) != TYPE_INT and typeof(rn) != TYPE_FLOAT) or float(rn) != int(rn) or int(rn) < 1 or int(rn) > 50:
					errors.append("Encounter '%s' choice '%s' renown must be 1..50" % [e["id"], label])
			if choice.has("check"):
				var check: Variant = choice["check"]
				if not (check is Dictionary and data.attribute_ids().has(String(check.get("attribute", "")))):
					errors.append("Encounter '%s' choice '%s' check needs a known attribute" % [e["id"], label])
				elif not ((check.get("target") is int or check.get("target") is float) and float(check["target"]) > 0.0):
					errors.append("Encounter '%s' choice '%s' check needs target > 0" % [e["id"], label])
				if not choice.get("on_fail") is Dictionary:
					errors.append("Encounter '%s' choice '%s' has a check but no on_fail" % [e["id"], label])
				else:
					var fail_enemy := String(choice["on_fail"].get("enemy", ""))
					if fail_enemy != "" and not data.enemies.has(fail_enemy):
						errors.append("Encounter '%s' choice '%s' on_fail has unknown enemy '%s'" % [e["id"], label, fail_enemy])
					errors.append_array(Effects.validate(data, choice["on_fail"].get("effects", {}), "Encounter '%s' choice '%s' on_fail" % [e["id"], label]))
					for item_id in choice["on_fail"].get("effects", {}).get("items", {}):
						if not data.items.has(item_id):
							errors.append("Encounter '%s' choice '%s' on_fail references unknown item '%s'" % [e["id"], label, item_id])
			elif choice.has("on_fail"):
				errors.append("Encounter '%s' choice '%s' has on_fail without a check" % [e["id"], label])
			if choice.has("grateful_npc"):
				errors.append_array(_validate_grateful(data, choice["grateful_npc"], "Encounter '%s' choice '%s'" % [e["id"], label]))
	return errors


## Load errors for a choice's grateful_npc (RIV-001f).
static func _validate_grateful(data: GameData, def: Dictionary, where: String) -> PackedStringArray:
	var errors: PackedStringArray = []
	if int(def.get("amount", 0)) <= 0:
		errors.append("%s grateful_npc needs amount > 0" % where)
	if data.realm_index_of(String(def.get("realm", "mortal"))) < 0:
		errors.append("%s grateful_npc has unknown realm '%s'" % [where, def.get("realm", "")])
	var ages: Array = def.get("age_years", [18, 40])
	if ages.size() != 2 or int(ages[0]) < 0 or int(ages[0]) > int(ages[1]):
		errors.append("%s grateful_npc age_years must be [min, max]" % where)
	if def.has("gender") and not Names.is_gender(data, String(def["gender"])):
		errors.append("%s grateful_npc has unknown gender '%s'" % [where, def["gender"]])
	return errors


## Seasons an entry's optional `seasons` list may name (lowercase; Calendar.season_of gives them capitalized).
const SEASON_NAMES: Array[String] = ["spring", "summer", "autumn", "winter"]


## Whether a gather entry or encounter with an optional `seasons` list is
## available in `season` (any Calendar.season_of name, any case). "" = ignore seasons.
static func in_season(entry: Dictionary, season: String) -> bool:
	if season == "" or not entry.has("seasons"):
		return true
	return (entry["seasons"] as Array).has(season.to_lower())


## Splits a gather table's seasonal entries by `season` (SEASON-001):
## {"in": [entry...], "out": [entry...]}. Entries without `seasons` are in neither.
static func seasonal_entries(table: Array, season: String) -> Dictionary:
	var result := {"in": [], "out": []}
	for entry: Dictionary in table:
		if not entry.has("seasons"):
			continue
		result["in" if in_season(entry, season) else "out"].append(entry)
	return result


## Season-only herbs a gather place offers in `season` (SEASON-002), in data
## order: [{item, item_name, place, region, region_name}], one per item+place.
static func seasonal_highlights(data: GameData, season: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if season == "":
		return out
	for region: Dictionary in data.regions.values():
		var seen := {}
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") != "gather":
				continue
			for entry: Dictionary in place.get("gather_table", []):
				var item_id := String(entry.get("item", ""))
				if item_id == "" or not entry.has("seasons") or not in_season(entry, season):
					continue
				var key := item_id + "|" + String(place.get("display_name", ""))
				if seen.has(key):
					continue
				seen[key] = true
				out.append({
					"item": item_id,
					"item_name": String(data.items.get(item_id, {}).get("name", item_id)),
					"place": String(place.get("display_name", "")),
					"region": String(region["id"]),
					"region_name": String(region.get("name", region["id"])),
				})
	return out


## The "season has come" line for a time jump from day `from_day` to `to_day`
## (SEASON-002): "" unless the season changed and has highlights. Up to 3,
## visited regions first, then data order. Only the final season is reported.
static func season_news(c: CharacterData, data: GameData, from_day: int, to_day: int) -> String:
	if from_day < 0 or Calendar.season_of(from_day) == Calendar.season_of(to_day):
		return ""
	var season := Calendar.season_of(to_day)
	var all := seasonal_highlights(data, season)
	var picked: Array[Dictionary] = all.filter(func(h: Dictionary) -> bool: return visited(c, h["region"]))
	for h in all:
		if not picked.has(h):
			picked.append(h)
	var parts: Array[String] = []
	for h in picked.slice(0, 3):
		parts.append("%s at %s (%s)" % [h["item_name"], h["place"], h["region_name"]])
	if parts.is_empty():
		return ""
	return "%s has come. In season now: %s." % [season, "; ".join(parts)]


## One-line note for a gather place's menu: "Grows here: Morning Dew Grass. In season:
## Spirit Herb. Out of season: Frost Lotus (winter)." "Grows here" lists the year-round
## finds (GUIDE-055; an item that is also seasonal is named in the seasonal part only).
## Empty when the table has no seasonal entries.
static func seasonal_note(table: Array, season: String, data: GameData) -> String:
	var split := seasonal_entries(table, season)
	var parts: Array[String] = []
	var seasonal_names: Array[String] = []
	for key in ["in", "out"]:
		var names: Array[String] = []
		for entry: Dictionary in split[key]:
			var item_id := String(entry.get("item", ""))
			if item_id == "":
				continue
			var label := String(data.items[item_id].get("name", item_id)) if data.items.has(item_id) else item_id
			seasonal_names.append(label)
			if key == "out":
				label += " (%s)" % ", ".join(entry["seasons"])
			if not names.has(label):
				names.append(label)
		if not names.is_empty():
			parts.append("%s: %s" % ["In season" if key == "in" else "Out of season", ", ".join(names)])
	if parts.is_empty():
		return ""
	var always: Array[String] = []
	for entry: Dictionary in table:
		var item_id := String(entry.get("item", ""))
		if item_id == "" or entry.has("seasons"):
			continue
		var label := String(data.items[item_id].get("name", item_id)) if data.items.has(item_id) else item_id
		if not always.has(label) and not seasonal_names.has(label):
			always.append(label)
	if not always.is_empty():
		parts.push_front("Grows here: %s" % ", ".join(always))
	return ". ".join(parts)


## The gathering table `c` can actually draw from: entries whose optional
## `min_realm` is above the character's realm become "nothing found" (same
## weight), so the odds of the common finds stay the same. Entries outside
## their `seasons` (when `season` is given) are left out.
static func gather_table_for(c: CharacterData, data: GameData, table: Array, season: String = "") -> Array:
	var result: Array = []
	for entry: Dictionary in table:
		if not in_season(entry, season):
			continue
		if _gather_entry_locked(c, data, entry):
			result.append({"item": "", "weight": entry.get("weight", 1)})
		else:
			result.append(entry)
	return result


## Expected units of `item_id` per gather day at the best gather place in `region_id` for `c`
## (PROF-012): GATHER_ROLLS rolls per gather, each hitting an entry by weight, (min+max)/2 units,
## divided by the place's gather_days. Seasonal entries count only in `season` ("" = all year).
## 0.0 when no gather place there yields it. Ignores Fortune's extra rolls (a conservative rate).
static func gather_rate(c: CharacterData, data: GameData, item_id: String, region_id: String, season: String = "") -> float:
	return _best_gather(c, data, item_id, region_id, season)["rate"]


## The place id in `region_id` that `gather_rate` picks for `item_id` ("" when none yields it).
static func best_gather_place(c: CharacterData, data: GameData, item_id: String, region_id: String, season: String = "") -> String:
	return _best_gather(c, data, item_id, region_id, season)["place"]


static func _best_gather(c: CharacterData, data: GameData, item_id: String, region_id: String, season: String) -> Dictionary:
	var best := 0.0
	var best_place := ""
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(place.get("type", "")) != "gather":
			continue
		var table := gather_table_for(c, data, place.get("gather_table", []), season)
		var total := 0.0
		var units := 0.0
		for entry: Dictionary in table:
			var w := float(entry.get("weight", 1))
			total += w
			if String(entry.get("item", "")) == item_id:
				units += w * (float(entry.get("min", 1)) + float(entry.get("max", 1))) / 2.0
		if total <= 0.0 or units <= 0.0:
			continue
		var rate := float(GATHER_ROLLS) * units / total / float(maxi(1, int(place.get("gather_days", 1))))
		if rate > best:
			best = rate
			best_place = String(place.get("id", ""))
	return {"rate": best, "place": best_place}


## Number of gathering entries at `table` hidden from `c` by their min_realm.
static func locked_gather_count(c: CharacterData, data: GameData, table: Array) -> int:
	var count := 0
	for entry: Dictionary in table:
		if _gather_entry_locked(c, data, entry):
			count += 1
	return count


static func _gather_entry_locked(c: CharacterData, data: GameData, entry: Dictionary) -> bool:
	var min_realm: String = entry.get("min_realm", "")
	return min_realm != "" and String(entry.get("item", "")) != "" and c.realm_index < data.realm_index_of(min_realm)


## Draws from a gathering table [{item, weight, min, max}] ("" item = nothing).
## Ignores `min_realm`: filter with gather_table_for first.
## Rolls GATHER_ROLLS times, plus one more per 5 Fortune above 10.
## Returns {item_id: count}.
@warning_ignore("integer_division")
static func gather(c: CharacterData, table: Array, rng: RandomNumberGenerator, rolled: Array = [], done_frac: float = 1.0) -> Dictionary:
	var found := {}
	var total := 0.0
	for entry: Dictionary in table:
		total += float(entry.get("weight", 1))
	if total <= 0.0:
		return found
	var rolls := GATHER_ROLLS + maxi(0, (c.attribute("fortune") - 10) / 5)
	if done_frac < 1.0:  # SKIP-002: a trip cut short rolls pro rata, rounded down, at least one when half was done
		rolls = int(floor(rolls * done_frac))
		if done_frac >= 0.5:
			rolls = maxi(1, rolls)
	for i in rolls:
		var roll := rng.randf() * total
		for entry: Dictionary in table:
			roll -= float(entry.get("weight", 1))
			if roll < 0.0:
				var item_id: String = entry.get("item", "")
				if item_id != "":
					rolled.append(entry)
					var count := rng.randi_range(int(entry.get("min", 1)), int(entry.get("max", 1)))
					found[item_id] = int(found.get(item_id, 0)) + count
				break
	return found


## Records `season` in c.seasonal_gathers (SEASON-003) when any entry in `rolled`
## (the entries Exploration.gather rolled) is season-only. True if newly recorded.
static func note_seasonal_gather(c: CharacterData, rolled: Array, season: String) -> bool:
	season = season.to_lower()
	if season == "" or c.seasonal_gathers.has(season):
		return false
	for entry: Dictionary in rolled:
		if not (entry.get("seasons", []) as Array).is_empty():
			c.seasonal_gathers.append(season)
			c.life_stats["seasons_gathered"] = c.seasonal_gathers.size()
			return true
	return false


## True if the player should sense `enemy_id` coming and avoid the fight:
## lethal foes rated Deadly are never forced on the player by exploring.
static func should_evade(c: CharacterData, data: GameData, enemy_id: String) -> bool:
	var enemy: Dictionary = data.enemies.get(enemy_id, {})
	return bool(enemy.get("lethal", false)) and Combat.danger_label(c, data, enemy) == "Deadly"


## True if a lethal foe rated Dangerous (not Deadly) is met: the player is
## told and chooses whether to fight or flee instead of being forced. ENC-009: so is a non-lethal foe
## the player would beat with less than encounters.json `sense_below_chance`.
static func should_offer_flee(c: CharacterData, data: GameData, enemy_id: String) -> bool:
	var enemy: Dictionary = data.enemies.get(enemy_id, {})
	if bool(enemy.get("lethal", false)):
		return Combat.danger_label(c, data, enemy) == "Dangerous"
	return not enemy.is_empty() and Combat.win_chance(c, data, enemy) < data.encounter_sense_below_chance


static func _clamp_losses(c: CharacterData, effects: Dictionary) -> Dictionary:
	if not effects.has("items"):
		return effects
	var clamped := effects.duplicate(true)
	var item_changes: Dictionary = clamped["items"]
	for item_id in item_changes.keys():
		var delta := int(item_changes[item_id])
		if delta < 0:
			delta = -mini(-delta, c.item_count(item_id))
		if delta == 0:
			item_changes.erase(item_id)
		else:
			item_changes[item_id] = delta
	if item_changes.is_empty():
		clamped.erase("items")
	return clamped


## Load errors for optional `min_alignment`/`max_alignment` in `entry`: whole
## numbers on the alignment axis, min <= max. `what` prefixes each message.
static func _validate_alignment_bounds(data: GameData, entry: Dictionary, what: String) -> PackedStringArray:
	var errors: PackedStringArray = []
	var lo := data.alignment_min
	var hi := data.alignment_max
	for key in ["min_alignment", "max_alignment"]:
		if not entry.has(key):
			continue
		var value: Variant = entry[key]
		if not (value is int or value is float) or float(value) != floorf(float(value)) or int(value) < lo or int(value) > hi:
			errors.append("%s has %s '%s' outside %d..%d" % [what, key, value, lo, hi])
	if entry.has("min_alignment") and entry.has("max_alignment") and int(entry["min_alignment"]) > int(entry["max_alignment"]):
		errors.append("%s has min_alignment above max_alignment" % what)
	return errors


static func _shares_tag(a: Array, b: Array) -> bool:
	for tag in a:
		if b.has(tag):
			return true
	return false
