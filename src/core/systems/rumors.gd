class_name Rumors
extends RefCounted
## Merchant gossip from data/rumors.json (RUMOR-001): lines told by "Hear rumors" that depend on
## the region, the player's realm and world flags. Deterministic: rotated by the day, no rng.


## Ids (sorted) of the rumors the character can hear in `region_id`.
static func eligible(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int = -1) -> Array[String]:
	var ids: Array[String] = []
	var season := Calendar.season_of(today) if today >= 0 else ""
	for r: Dictionary in data.rumors.values():
		if r.has("region") and String(r["region"]) != region_id:
			continue
		if season != "" and r.has("season") and not season_matches(r, season):
			continue
		if r.has("min_realm") and c.realm_index < data.realm_index_of(String(r["min_realm"])):
			continue
		if r.has("min_stage") and r.has("min_realm") and c.realm_index == data.realm_index_of(String(r["min_realm"])) and c.stage < int(r["min_stage"]):
			continue
		if r.has("sect") and String(c.sect.get("id", "")) != String(r["sect"]):
			continue
		if r.has("max_realm") and c.realm_index > data.realm_index_of(String(r["max_realm"])):  # REVIEW: was ignored
			continue
		if r.get("rogue_only", false) and not c.is_rogue():
			continue
		if r.has("requires_flag") and not flags.get(String(r["requires_flag"]), false):
			continue
		if r.has("blocked_by_flag") and flags.get(String(r["blocked_by_flag"]), false):
			continue
		if r.has("requires_quarrel_mark") and not Folk.has_mark(flags, String(r.get("region", region_id)), String(r["requires_quarrel_mark"]), today):
			continue
		if _place_found(c, data, flags, r, today):
			continue
		ids.append(String(r["id"]))
	ids.sort()
	return ids


## Whether a rumor's optional `season` (one name or a list, lowercase) includes `season` (any case).
static func season_matches(r: Dictionary, season: String) -> bool:
	var v: Variant = r.get("season", [])
	var names: Array = v if v is Array else [v]
	return names.has(season.to_lower())


## RUMOR-003: whether the place a rumor is about is already found or lost, so the
## gossip has gone quiet. `today` < 0 skips the inheritance deadline check.
static func _place_found(c: CharacterData, data: GameData, flags: Dictionary, r: Dictionary, today: int) -> bool:
	var inheritance_id := String(r.get("about_inheritance", ""))
	if inheritance_id != "":
		if Inheritances.is_claimed(inheritance_id, flags):
			return true
		var def: Dictionary = data.inheritances.get(inheritance_id, {})
		if today >= 0 and not def.is_empty() and Inheritances.is_lost(def, today, flags):
			return true
	var realm_id := String(r.get("about_secret_realm", ""))
	if realm_id != "" and (c.secret_realms.has(realm_id) or bool(flags.get(SecretRealms.lost_flag(realm_id), false))):
		return true
	return false


## Up to max_per_visit rumor texts, starting at day mod count and wrapping round.
static func lines(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, day: int) -> PackedStringArray:
	var out: PackedStringArray = []
	var ids := eligible(c, data, flags, region_id, day)
	if ids.is_empty():
		return out
	var count := mini(int(data.rumor_rules["max_per_visit"]), ids.size())
	var start := posmod(day, ids.size())
	for i in count:
		out.append(String(data.rumors[ids[(start + i) % ids.size()]]["text"]))
	return out
