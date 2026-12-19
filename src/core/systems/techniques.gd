class_name Techniques
extends RefCounted
## Learning, practicing and the stat bonuses of techniques, and activating
## secret arts (techniques with an "activation") for a temporary buff.
## Known techniques are stored as CharacterData.techniques {id: {"level", "xp"}}.
## Methods (kind "method") are main cultivation methods: only the one in
## CharacterData.main_method is active (its qi_rate and bonuses apply); everyone
## else uses GameData.starter_method.


static func level(c: CharacterData, tech_id: String) -> int:
	return int(c.techniques.get(tech_id, {}).get("level", 0))


static func knows(c: CharacterData, tech_id: String) -> bool:
	return c.techniques.has(tech_id)


## Returns "" if `c` can learn the technique, otherwise the reason not.
## True when `c` knows any technique of `kind` ("combat", "method", ...).
static func knows_kind(c: CharacterData, data: GameData, kind: String) -> bool:
	for tech_id in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def != null and def.kind == kind:
			return true
	return false


## Level below which a known fighting style still raises fight odds noticeably (GUIDE-020).
const PRACTICE_LEVEL := 3


## The combat technique worth practising (GUIDE-020): the highest-level known one
## (ties: id ascending) when every known combat technique is below PRACTICE_LEVEL
## and unmastered, else "".
static func practice_target(c: CharacterData, data: GameData) -> String:
	var best := ""
	for tech_id: String in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or def.kind != "combat":
			continue
		if level(c, tech_id) >= PRACTICE_LEVEL or is_mastered(c, data, tech_id):
			return ""
		if best == "" or level(c, tech_id) > level(c, best) or (level(c, tech_id) == level(c, best) and tech_id < best):
			best = tech_id
	return best


## GUIDE-314: `practice_target`, else the known combat technique with the lowest level below its max (ties: the one
## learned first), so a disciple past the newcomer filter still has something to practise. "" when none is left.
static func practice_pick(c: CharacterData, data: GameData) -> String:
	var target := practice_target(c, data)
	if target != "":
		return target
	var best := ""
	for tech_id: String in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or def.kind != "combat" or is_mastered(c, data, tech_id):
			continue
		if best == "" or level(c, tech_id) < level(c, best):
			best = tech_id
		elif level(c, tech_id) == level(c, best) and tech_id == c.last_style:
			best = tech_id  # GUIDE-317: among equals, the style you fight with
	return best


## GUIDE-317: the known combat technique carrying the most attack (bonus x level; ties: id ascending), "" if none.
static func fighting_style(c: CharacterData, data: GameData) -> String:
	var best := ""
	var best_score := 0.0
	for tech_id: String in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or def.kind != "combat":
			continue
		var score := float(def.bonuses.get("attack", 0.0)) * level(c, tech_id)
		if score > best_score or (score == best_score and best != "" and score > 0.0 and tech_id < best):
			best = tech_id
			best_score = score
	return best


static func can_learn(c: CharacterData, data: GameData, tech_id: String) -> String:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null:
		return "There is no such technique."
	if knows(c, tech_id):
		return "You already know the %s." % def.name
	var min_index := data.realm_index_of(def.min_realm)
	if c.realm_index < min_index:
		return "The %s requires the %s realm." % [def.name, data.realms[min_index].name]
	return ""


## Returns {ok, reason}.
static func learn(c: CharacterData, data: GameData, tech_id: String) -> Dictionary:
	var reason := can_learn(c, data, tech_id)
	if reason != "":
		return {"ok": false, "reason": reason}
	c.techniques[tech_id] = {"level": 1, "xp": 0.0}
	# Your first real method replaces the starter at once.
	if data.techniques[tech_id].is_method() and main_method(c, data) == data.starter_method:
		c.main_method = tech_id
	return {"ok": true, "reason": ""}


## SIM-204: 3x the old 0.5 + comprehension / 20, so a starter art reaches Lv 3 (a Qi Refining player's typical level)
## in ~57 days at comprehension 10, about 11% of the ~511 days to Foundation (it was ~170 days, delaying Foundation 38%).
static func xp_per_day(c: CharacterData) -> float:
	return 3.0 * (0.5 + c.attribute("comprehension") / 20.0)


## Practice xp still needed for the next level (0 at max level or unknown).
static func xp_to_next(c: CharacterData, data: GameData, tech_id: String) -> float:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not knows(c, tech_id) or level(c, tech_id) >= def.max_level:
		return 0.0
	return def.xp_to_next(level(c, tech_id)) - float(c.techniques[tech_id]["xp"])


## Days of practice until the next level (0 at max level, unknown, or when no xp accrues).
static func days_to_next(c: CharacterData, data: GameData, tech_id: String) -> int:
	var need := xp_to_next(c, data, tech_id)
	var rate := xp_per_day(c)
	if need <= 0.0 or rate <= 0.0:
		return 0
	return ceili(need / rate)


## SIM-199: practice days from the art's current level and xp up to `target` (0 when already there, unknown, or no xp accrues).
static func days_to_level(c: CharacterData, data: GameData, tech_id: String, target: int) -> int:
	var def: TechniqueDef = data.techniques.get(tech_id)
	var rate := xp_per_day(c)
	if def == null or not knows(c, tech_id) or rate <= 0.0:
		return 0
	var lvl := level(c, tech_id)
	var goal := mini(target, def.max_level)
	if lvl >= goal:
		return 0
	var need := def.xp_to_next(lvl) - float(c.techniques[tech_id]["xp"])
	for l in range(lvl + 1, goal):
		need += def.xp_to_next(l)
	return ceili(maxf(need, 0.0) / rate)


## SIM-199: known fighting or body arts (no activation) at least 2 levels below what a typical player holds at this
## realm. Rows {id, level, target, days}, quickest catch-up first, ties by id.
static func lagging_arts(c: CharacterData, data: GameData) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for tech_id: String in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or (def.kind != "combat" and def.kind != "body") or not def.activation.is_empty():
			continue
		var target := typical_level(data, c.realm_index, tech_id)
		var lvl := level(c, tech_id)
		if lvl >= def.max_level or target - lvl < 2:
			continue
		var days := days_to_level(c, data, tech_id, target)
		if days <= 0:
			continue
		rows.append({"id": tech_id, "level": lvl, "target": target, "days": days})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["days"]) < int(b["days"]) or (int(a["days"]) == int(b["days"]) and String(a["id"]) < String(b["id"])))
	return rows


## WU-617: "Gold-Piercing Finger: level 3, about 12 days of practice to level 4" ("" when mastered or unknown).
static func progress_line(c: CharacterData, data: GameData, tech_id: String) -> String:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not knows(c, tech_id):
		return ""
	var lvl := level(c, tech_id)
	if lvl >= def.max_level:
		return "%s: level %d (mastered)" % [def.name, lvl]
	var days := days_to_next(c, data, tech_id)
	if days <= 0:
		return "%s: level %d" % [def.name, lvl]
	return "%s: level %d, about %d %s of practice to level %d" % [def.name, lvl, days, "day" if days == 1 else "days", lvl + 1]


## GUIDE-162: the level a typical player has practised an art to on reaching `realm_index` (1 + 2 per realm, capped
## at the art's max level); combat_balance's typical player uses the same curve.
static func typical_level(data: GameData, realm_index: int, tech_id: String) -> int:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null:
		return 1
	return mini(1 + 2 * realm_index, def.max_level)


## WU-348/GUIDE-166: true for a cultivation method `c` does not know whose qi rate beats their main method's and
## is not outgrown at their realm.
static func is_faster_method(c: CharacterData, data: GameData, tech_id: String) -> bool:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not def.is_method() or knows(c, tech_id):
		return false
	return not is_outgrown(c, data, tech_id) \
			and method_rate_of(c, data, tech_id) > method_rate_of(c, data, main_method(c, data))


static func is_mastered(c: CharacterData, data: GameData, tech_id: String) -> bool:
	var def: TechniqueDef = data.techniques.get(tech_id)
	return def != null and level(c, tech_id) >= def.max_level


## Practice for `days`. Returns {ok, reason, xp, levels_gained}.
static func practice(c: CharacterData, data: GameData, tech_id: String, days: int, mult: float = 1.0) -> Dictionary:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not knows(c, tech_id):
		return {"ok": false, "reason": "You do not know that technique.", "xp": 0.0, "levels_gained": 0}
	if is_mastered(c, data, tech_id):
		return {"ok": false, "reason": "You have already mastered the %s." % def.name, "xp": 0.0, "levels_gained": 0}
	var entry: Dictionary = c.techniques[tech_id]
	var gained := xp_per_day(c) * days * mult
	entry["xp"] = float(entry["xp"]) + gained
	var levels := 0
	while int(entry["level"]) < def.max_level and float(entry["xp"]) >= def.xp_to_next(int(entry["level"])):
		entry["xp"] = float(entry["xp"]) - def.xp_to_next(int(entry["level"]))
		entry["level"] = int(entry["level"]) + 1
		levels += 1
	if int(entry["level"]) >= def.max_level:
		entry["xp"] = 0.0
	return {"ok": true, "reason": "", "xp": gained, "levels_gained": levels}


## Train the least-practised known unmastered combat technique for `days`
## (EFF-002); failing that, any known unmastered technique the same way.
## Ties go to the lowest id. Returns the technique id, "" if none.
static func train_best_combat_id(c: CharacterData, data: GameData, days: int) -> String:
	var pick := _least_trained(c, data, true)
	if pick == "":
		pick = _least_trained(c, data, false)
	if pick == "":
		return ""
	if not practice(c, data, pick, days)["ok"]:
		return ""
	return pick


static func _least_trained(c: CharacterData, data: GameData, combat_only: bool) -> String:
	var ids: Array = c.techniques.keys()
	ids.sort()
	var best := ""
	for tech_id: String in ids:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or is_mastered(c, data, tech_id):
			continue
		if combat_only and def.kind != "combat":
			continue
		if best == "" or level(c, tech_id) < level(c, best):
			best = tech_id
	return best


## How strongly a technique works for someone with these roots. Techniques
## without an element, and characters without roots data (enemies), get 1.0.
static func element_factor(def: TechniqueDef, roots: Dictionary, data: GameData) -> float:
	if def.element == "" or roots.is_empty():
		return 1.0
	if roots.has(def.element):
		return 1.0 + data.technique_affinity_bonus
	return 1.0 - data.technique_mismatch_penalty


## Total of one bonus key over `levels` ({tech_id: level}). `dao` (CharacterData.dao)
## strengthens techniques matching the character's Dao insights.
static func bonus_from(levels: Dictionary, roots: Dictionary, data: GameData, key: String, dao: Dictionary = {}) -> float:
	var total := 0.0
	for tech_id in levels:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null:
			continue
		total += float(def.bonuses.get(key, 0.0)) * int(levels[tech_id]) * element_factor(def, roots, data) * Dao.technique_multiplier(dao, data, def)
	return total


## Total of one bonus key (qi_mult, attack, defense, max_hp, speed) over everything `c` knows.
static func bonus(c: CharacterData, data: GameData, key: String) -> float:
	return bonus_from(levels_of(c, data), c.spiritual_roots, data, key, c.dao)


## Levels of every known technique that is in effect: all of them except
## methods other than the main one.
static func levels_of(c: CharacterData, data: GameData) -> Dictionary:
	var main := main_method(c, data)
	var out := {}
	for tech_id in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def != null and def.is_method() and tech_id != main:
			continue
		out[tech_id] = level(c, tech_id)
	return out


## Multiplier on qi gathered while cultivating: technique qi_mult bonuses times
## the main method's rate.
static func cultivation_multiplier(c: CharacterData, data: GameData) -> float:
	return (1.0 + bonus(c, data, "qi_mult")) * method_rate(c, data)


## The active main method id: CharacterData.main_method if `c` knows it and it
## is a method, otherwise the starter method ("" if the data has none).
static func main_method(c: CharacterData, data: GameData) -> String:
	var def: TechniqueDef = data.techniques.get(c.main_method)
	if def != null and def.is_method() and knows(c, c.main_method):
		return c.main_method
	return data.starter_method


## True if `c`'s realm is past the method's max_realm (it can teach them nothing more).
static func is_outgrown(c: CharacterData, data: GameData, tech_id: String) -> bool:
	var def: TechniqueDef = data.techniques.get(tech_id)
	return def != null and def.max_realm != "" and c.realm_index > data.realm_index_of(def.max_realm)


## Qi rate of a method for `c`: the extra over 1.0 is scaled by element affinity
## (element_factor); past its max_realm it falls to method_over_cap_rate.
static func method_rate_of(c: CharacterData, data: GameData, tech_id: String) -> float:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not def.is_method():
		return 1.0
	if is_outgrown(c, data, tech_id):
		return data.method_over_cap_rate
	return maxf(1.0 + (def.qi_rate - 1.0) * element_factor(def, c.spiritual_roots, data), 0.0)


## Qi rate of the active main method (1.0 without one).
static func method_rate(c: CharacterData, data: GameData) -> float:
	return method_rate_of(c, data, main_method(c, data))


## Returns "" if `c` can make `tech_id` their main method, otherwise the reason not.
static func check_set_main(c: CharacterData, data: GameData, tech_id: String) -> String:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not def.is_method():
		return "That is not a cultivation method."
	if tech_id != data.starter_method and not knows(c, tech_id):
		return "You do not know the %s." % def.name
	if main_method(c, data) == tech_id:
		return "The %s is already your main method." % def.name
	return ""


## Switches the main method. Returns {ok, reason, days} (days the switch takes).
static func set_main_method(c: CharacterData, data: GameData, tech_id: String) -> Dictionary:
	var reason := check_set_main(c, data, tech_id)
	if reason != "":
		return {"ok": false, "reason": reason, "days": 0}
	c.main_method = "" if tech_id == data.starter_method else tech_id
	return {"ok": true, "reason": "", "days": data.method_switch_days}


## e.g. "x1.45 cultivation speed (Qi Refining - Foundation Establishment)".
static func describe_method(c: CharacterData, data: GameData, tech_id: String) -> String:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not def.is_method():
		return ""
	var text := "x%.2f cultivation speed" % method_rate_of(c, data, tech_id)
	if def.max_realm != "":
		var cap: String = data.realms[data.realm_index_of(def.max_realm)].name
		text += " (outgrown past %s)" % cap if is_outgrown(c, data, tech_id) else " (up to %s)" % cap
	return text


## e.g. "+12% cultivation speed, +6 attack" at the character's current level
## (or level 1 if the technique is not known yet).
static func describe_bonuses(c: CharacterData, data: GameData, tech_id: String) -> String:
	return describe_bonuses_at(c, data, tech_id, maxi(level(c, tech_id), 1))


## WU-617: the same text at an explicit `lvl` (before/after a level-up).
static func describe_bonuses_at(c: CharacterData, data: GameData, tech_id: String, lvl: int) -> String:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null:
		return ""
	var factor := element_factor(def, c.spiritual_roots, data) * Dao.technique_multiplier(c.dao, data, def)
	var parts: PackedStringArray = []
	for key in TechniqueDef.BONUS_KEYS:
		if not def.bonuses.has(key):
			continue
		var value: float = def.bonuses[key] * lvl * factor
		if key == "qi_mult":
			parts.append("%+d%% cultivation speed" % roundi(value * 100))
		else:
			parts.append("%+d %s" % [roundi(value), key.replace("max_hp", "health")])
	return ", ".join(parts)


## Returns "" if `c` can activate `tech_id` now, otherwise the reason not.
## Burning the last years of life is refused, as with burn_lifespan items.
static func can_activate(c: CharacterData, data: GameData, tech_id: String) -> String:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not knows(c, tech_id):
		return "You do not know that technique."
	if def.activation.is_empty():
		return "The %s cannot be activated." % def.name
	var cost := int(def.activation.get("lifespan_cost", 0))
	if cost > 0 and cost >= Cultivation.years_left(c, data):
		return "Burning %d years of life would kill you." % cost
	return ""


## Activates a secret art: burns its lifespan cost and applies its buff
## (refreshing it if already active). Returns {ok, reason, years, days}.
static func activate(c: CharacterData, data: GameData, tech_id: String) -> Dictionary:
	var reason := can_activate(c, data, tech_id)
	if reason != "":
		return {"ok": false, "reason": reason, "years": 0, "days": 0}
	var def: TechniqueDef = data.techniques[tech_id]
	var years := int(def.activation.get("lifespan_cost", 0))
	var days := int(def.activation.get("days", 1))
	Cultivation.burn_lifespan(c, years)
	Buffs.add(c, tech_id, def.name, days, def.activation.get("buff", {}))
	return {"ok": true, "reason": "", "years": years, "days": days}


## Cost and effect shown before activating, e.g. "Burns 10 years of lifespan
## (54 left): +80% attack, +30% speed for 1 month." "" if not activatable.
static func describe_activation(c: CharacterData, data: GameData, tech_id: String) -> String:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or def.activation.is_empty():
		return ""
	var effect := "%s for %s" % [Buffs.describe_mults(def.activation.get("buff", {})), Calendar.format_duration(int(def.activation.get("days", 1)))]
	var cost := int(def.activation.get("lifespan_cost", 0))
	if cost <= 0:
		return effect + "."
	return "Burns %d years of lifespan (%d left): %s." % [cost, Cultivation.years_left(c, data), effect]
