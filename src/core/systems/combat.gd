class_name Combat
extends RefCounted
## Auto-resolved, turn-based duels between the player and an enemy from
## data/enemies.json. resolve() is pure (it never mutates the character);
## apply_outcome() then applies rewards or the price of defeat.
##
## Stats scale with realm power, so a realm gap is nearly impossible to
## overcome, while techniques, attributes and luck decide fights within a realm.

const MAX_ROUNDS := 30
## Each major realm multiplies base combat power by this.
const REALM_POWER_GROWTH := 3.0
## Each minor stage adds this fraction of the realm's base power.
const STAGE_POWER_STEP := 0.1
const BASE_HP := 30.0
const BASE_ATTACK := 8.0
const BASE_DEFENSE := 4.0
const BASE_SPEED := 10.0
const CRIT_MULTIPLIER := 1.5
const MAX_DODGE := 0.3


## The enemy's name for `count` of them ("2 Den Wolves"); enemies.json `plural` overrides the rule (QA-303).
static func enemy_plural(data: GameData, enemy_id: String, count: int) -> String:
	var enemy: Dictionary = data.enemies.get(enemy_id, {})
	if count != 1 and enemy.has("plural"):
		return String(enemy["plural"])
	return Text.plural(String(enemy.get("name", enemy_id)), count)


static func realm_power(realm_index: int, stage: int) -> float:
	return pow(REALM_POWER_GROWTH, realm_index) * (1.0 + stage * STAGE_POWER_STEP)


## Builds stats from realm power, attributes ({id: int}) and technique bonuses
## (flat per-level values, scaled by realm power except speed).
static func _build_stats(power: float, attrs: Dictionary, tech: Callable) -> Dictionary:
	var con := int(attrs.get("constitution", 10))
	var spi := int(attrs.get("spirit", 10))
	return {
		"max_hp": maxi(1, roundi(power * (BASE_HP + con * 2.0 + tech.call("max_hp")))),
		"attack": maxi(1, roundi(power * (BASE_ATTACK + spi * 0.4 + tech.call("attack")))),
		"defense": maxi(0, roundi(power * (BASE_DEFENSE + con * 0.2 + tech.call("defense")))),
		"speed": roundi(BASE_SPEED + tech.call("speed")),
		"crit": clampf(0.05 + (int(attrs.get("fortune", 10)) - 10) * 0.01, 0.0, 0.5),
	}


## Combat stats of a character: {max_hp, attack, defense, speed, crit}.
## Equipment adds flat bonuses first; an awakened bloodline, spirit beast
## companions (Beasts) and body tempering (BodyTempering) scale them up;
## injuries then scale down max_hp, attack and defense, and temporary buffs
## (Buffs) scale them up.
static func stats(c: CharacterData, data: GameData) -> Dictionary:
	var power := realm_power(c.realm_index, c.stage)
	var s := _build_stats(power, c.attributes, func(key: String) -> float: return Techniques.bonus(c, data, key))
	for key in Equipment.STAT_KEYS:
		s[key] = maxi(1 if key != "defense" else 0, s[key] + Equipment.bonus(c, data, key))
	for key in ["max_hp", "attack", "defense", "speed"]:
		var grow := Bloodlines.bonus(c, data, key) + Beasts.bonus(c, data, key) + BodyTempering.bonus(c, data, key)
		if grow != 0.0:
			s[key] = maxi(1, roundi(s[key] * (1.0 + grow)))
	var hurt := Injuries.combat_multiplier(c, data)
	if hurt < 1.0:
		for key in ["max_hp", "attack", "defense"]:
			s[key] = maxi(1, roundi(s[key] * hurt))
	for key in Buffs.STAT_KEYS:
		var mult := Buffs.multiplier(c, key)
		if mult != 1.0:
			s[key] = maxi(1, roundi(s[key] * mult))
	var tm := tactic_mults(c, data)  # SIM-396: the standing tactic, after every other bonus
	for key in ["attack", "defense", "speed"]:
		var tmult := float(tm.get(key, 1.0))
		if tmult != 1.0:
			s[key] = maxi(1 if key != "defense" else 0, roundi(s[key] * tmult))
	return s


## SIM-411: the tactic a fight against `enemy` actually uses: `auto` becomes the foe style's counter once that style
## is known, else steady; any other tactic is itself. With no enemy, auto reads as steady.
static func effective_tactic(c: CharacterData, data: GameData, enemy: Dictionary = {}) -> String:
	if c.combat_tactic != "auto":
		return c.combat_tactic
	var style := String(enemy.get("style", ""))
	if style != "" and style_seen(c, data, String(enemy.get("id", enemy.get("name", "")))):
		var counter := tactic_counter(style, data)
		if counter != "" and counter != "auto":
			return counter
	return "steady"


## SIM-411: stats() as fought against `enemy`, with an auto tactic resolved.
static func stats_vs(c: CharacterData, data: GameData, enemy: Dictionary = {}) -> Dictionary:
	var old := c.combat_tactic
	c.combat_tactic = effective_tactic(c, data, enemy)
	var s := stats(c, data)
	c.combat_tactic = old
	return s


## SIM-396: the character's tactic as {attack, defense, speed} multipliers (steady when the id is unknown).
static func tactic_mults(c: CharacterData, data: GameData) -> Dictionary:
	var t: Dictionary = data.combat_tactics.get(c.combat_tactic, data.combat_tactics.get("steady", {}))  # "auto" carries no multipliers: see stats_vs
	return {"attack": float(t.get("attack", 1.0)), "defense": float(t.get("defense", 1.0)), "speed": float(t.get("speed", 1.0))}


## SIM-410: the standing tactic's loss multiplier for `key` ("loss_stones_mult" or "loss_injury_mult"), default 1.0.
static func tactic_loss_mult(c: CharacterData, data: GameData, key: String, enemy: Dictionary = {}) -> float:
	var t: Dictionary = data.combat_tactics.get(effective_tactic(c, data, enemy), data.combat_tactics.get("steady", {}))
	return float(t.get(key, 1.0))


## WU-855: the tactic after `id` in the data order (steady, press, guard), wrapping; steady for an unknown id.
static func next_tactic(data: GameData, id: String) -> String:
	var ids: Array = data.combat_tactics.keys()
	var i := ids.find(id)
	return String(ids[(i + 1) % ids.size()]) if i >= 0 else "steady"


## WU-855: " (Press)" for a non-steady tactic of `c`, else "" (for odds lines).
static func tactic_suffix(c: CharacterData, data: GameData) -> String:
	if c.combat_tactic == "steady" or not data.combat_tactics.has(c.combat_tactic):
		return ""
	return " (%s)" % String(data.combat_tactics[c.combat_tactic].get("name", c.combat_tactic))


## SIM-396: win_chance with `tactic` set on the character for the rating; the tactic is restored afterwards.
static func win_chance_with(c: CharacterData, data: GameData, enemy: Dictionary, tactic: String, samples: int = RATING_SAMPLES) -> float:
	var old := c.combat_tactic
	c.combat_tactic = tactic
	var chance := win_chance(c, data, enemy, samples)
	c.combat_tactic = old
	return chance


## SIM-396: the tactic with the best win chance against `enemy`. Ties go to steady, then guard. A quick pass first;
## the full sample count only when two tactics are within 0.05.
static func best_tactic(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	var order: Array = []
	for tid in ["steady", "guard", "press"]:
		if data.combat_tactics.has(tid):
			order.append(tid)
	for tid in data.combat_tactics:
		if not order.has(tid) and tid != "auto":  # SIM-411: auto is a chooser, not a fighting stance
			order.append(tid)
	var chances := {}
	for tid in order:
		chances[tid] = win_chance_with(c, data, enemy, tid, QUICK_SAMPLES)
	if _top_two_close(chances):
		for tid in order:
			chances[tid] = win_chance_with(c, data, enemy, tid, RATING_SAMPLES)
	var best: String = order[0]
	for tid in order:
		if float(chances[tid]) > float(chances[best]) + 0.0001:
			best = tid
	return best


static func _top_two_close(chances: Dictionary) -> bool:
	var vals: Array = chances.values()
	vals.sort()
	vals.reverse()
	return vals.size() >= 2 and float(vals[0]) - float(vals[1]) < 0.05


## Combat stats of an enemy definition. The flat hp/attack/defense/speed in
## the enemy data are added after scaling; power_mult (0.5-1.5) scales the
## scaled hp/attack/defense first.
static func enemy_stats(enemy: Dictionary, data: GameData) -> Dictionary:
	var realm_index := maxi(0, data.realm_index_of(enemy.get("realm", "mortal")))
	var power := realm_power(realm_index, int(enemy.get("stage", 0)))
	var levels := {}
	for tech_id in enemy.get("techniques", []):
		levels[tech_id] = data.enemy_technique_level
	var training := realm_training(data, realm_index)
	var s := _build_stats(power, {}, func(key: String) -> float: return Techniques.bonus_from(levels, {}, data, key) + float(training.get(key, 0.0)))
	var mult := float(enemy.get("power_mult", 1.0))
	if mult != 1.0:
		s["max_hp"] = maxi(1, roundi(s["max_hp"] * mult))
		s["attack"] = maxi(1, roundi(s["attack"] * mult))
		s["defense"] = maxi(0, roundi(s["defense"] * mult))
	if bool(enemy.get("person", false)) and data.person_foe_power_mult != 1.0:  # NPCFOE-001: gear and pills
		s["max_hp"] = maxi(1, roundi(s["max_hp"] * data.person_foe_power_mult))
		s["attack"] = maxi(1, roundi(s["attack"] * data.person_foe_power_mult))
		s["defense"] = maxi(0, roundi(s["defense"] * data.person_foe_power_mult))
	var style: Dictionary = data.combat_styles.get(String(enemy.get("style", "")), {})  # SIM-398
	if not style.is_empty():
		s["max_hp"] = maxi(1, roundi(s["max_hp"] * float(style.get("hp", 1.0))))
		s["attack"] = maxi(1, roundi(s["attack"] * float(style.get("attack", 1.0))))
		s["defense"] = maxi(0, roundi(s["defense"] * float(style.get("defense", 1.0))))
		s["speed"] = roundi(s["speed"] * float(style.get("speed", 1.0)))
	s["max_hp"] = maxi(1, s["max_hp"] + int(enemy.get("hp", 0)))
	s["attack"] = maxi(1, s["attack"] + int(enemy.get("attack", 0)))
	s["defense"] = maxi(0, s["defense"] + int(enemy.get("defense", 0)))
	s["speed"] = s["speed"] + int(enemy.get("speed", 0))
	var weaken := clampf(float(enemy.get("weaken", 0.0)), 0.0, 0.9)  # WILD-015: a baited beast
	if weaken > 0.0:
		s["max_hp"] = maxi(1, roundi(s["max_hp"] * (1.0 - weaken)))
		s["attack"] = maxi(1, roundi(s["attack"] * (1.0 - weaken)))
	return s


## SIM-398: the tactic that answers a foe style ("" for no or unknown style).
static func tactic_counter(style: String, data: GameData) -> String:
	return String(data.combat_styles.get(style, {}).get("counter", ""))


## SIM-404: true once the player has fought (won or lost) or watched (SIM-430) `enemy_id`, so its style is no secret.
static func style_known(c: CharacterData, enemy_id: String) -> bool:
	return c.wins_by_foe.has(enemy_id) or c.losses_by_foe.has(enemy_id) or c.fought_foes.has(enemy_id) or c.watched_foes.has(enemy_id)


## SIM-412: a foe's style counts as seen once you fought it or the unsealed Appraising Eye reads it.
static func style_seen(c: CharacterData, data: GameData, enemy_id: String) -> bool:
	return style_known(c, enemy_id) or (Appraisal.is_available(c) and Appraisal.check(c, data) == "")


## WU-862: the clause as a sentence for a description: " Fights like a brute: Guard counters it." ("" without a style).
static func style_sentence(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	var clause := style_clause(c, data, enemy)
	if clause == "":
		return ""
	return " " + clause.substr(0, 1).to_upper() + clause.substr(1) + "."


## SIM-404: "" for a plain foe; "fights like a brute: Guard counters it" once the foe is known;
## "style unknown until you fight it" before that.
static func style_clause(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	var style := String(enemy.get("style", ""))
	if style == "":
		return ""
	var enemy_id := String(enemy.get("id", enemy.get("name", "")))
	if not style_seen(c, data, enemy_id):
		return "style unknown until you fight it"
	var counter := tactic_counter(style, data)
	var clause := "fights like %s" % style_phrase(style)
	if not style_known(c, enemy_id):
		clause = "the Eye reads it: " + clause  # SIM-412
	if counter != "":
		clause += ": %s counters it" % String(data.combat_tactics.get(counter, {}).get("name", counter))
	return clause


## SIM-398: "brute" -> "a brute" (the style id as the fight text names it).
static func style_phrase(style: String) -> String:
	return Text.a(style)


## The enemies.json realm_training entry for `realm_index` (the last entry
## covers higher realms; {} when there is none).
static func realm_training(data: GameData, realm_index: int) -> Dictionary:
	if data.enemy_realm_training.is_empty():
		return {}
	return data.enemy_realm_training[mini(realm_index, data.enemy_realm_training.size() - 1)]


## A side's fighting form for one fight: an attack multiplier in
## [1 - form_spread, 1 + form_spread].
static func roll_form(data: GameData, rng: RandomNumberGenerator) -> float:
	if data.combat_form_spread <= 0.0:
		return 1.0
	return rng.randf_range(1.0 - data.combat_form_spread, 1.0 + data.combat_form_spread)


## Damage before randomness. Defense reduces damage proportionally, so it
## never makes an attacker completely harmless.
static func base_damage(attack: float, defense: float) -> float:
	return maxf(1.0, attack * attack / (attack + defense))


static func dodge_chance(defender_speed: int, attacker_speed: int) -> float:
	return clampf((defender_speed - attacker_speed) * 0.02, 0.0, MAX_DODGE)


## A hit below this share of the target's max hp is "a glancing blow"; below
## BLOW_SOLID plain; below BLOW_CRUSHING "a solid blow"; otherwise "a crushing blow".
const BLOW_GLANCING := 0.08
const BLOW_SOLID := 0.20
const BLOW_CRUSHING := 0.35
const BLOW_WORD_GLANCING := "glancing blow"
const BLOW_WORD_SOLID := "solid blow"
const BLOW_WORD_CRUSHING := "crushing blow"


## ": a crushing blow" for a hit of `damage` against `max_hp` (plain hits give "").
## Never touches an rng.
static func blow_phrase(damage: int, max_hp: int) -> String:
	var share := float(damage) / float(maxi(1, max_hp))
	if share < BLOW_GLANCING:
		return ": a " + BLOW_WORD_GLANCING
	if share < BLOW_SOLID:
		return ""
	if share < BLOW_CRUSHING:
		return ": a " + BLOW_WORD_SOLID
	return ": a " + BLOW_WORD_CRUSHING


## C-455: the line that ends a won fight; enemies.json `defeat_line` ({foe} = capitalised name) or the plain fallback.
## C-524: `defeat_lines` (2-4 variants) wins when present; one is picked by a hash of the day and the foe id (no rng).
static func defeat_line(enemy: Dictionary, foe_cap: String, day: int = 0) -> String:
	var line: String = String(enemy.get("defeat_line", ""))
	var variants: Variant = enemy.get("defeat_lines", [])
	if variants is Array and not (variants as Array).is_empty():
		var arr: Array = variants
		line = String(arr[posmod(day * 7 + hash(String(enemy.get("id", ""))), arr.size())])
	if line == "":
		return "%s collapses." % foe_cap
	return line.replace("{foe}", foe_cap)


## SIM-415/421: the longest fight-log line a tactic flourish may make.
const MAX_LOG_LINE := 120


## SIM-421: how a loss multiplier reads: 0.5 'halved', 0.75 'cut by a quarter', 1.25 'a quarter worse', else 'x0.8'.
static func loss_mult_phrase(mult: float) -> String:
	if is_equal_approx(mult, 0.5):
		return "halved"
	if is_equal_approx(mult, 0.75):
		return "cut by a quarter"
	if is_equal_approx(mult, 1.25):
		return "a quarter worse"
	return "x%s" % str(snappedf(mult, 0.01))


## SIM-424: the short form of a loss multiplier for the tactic row: 'halved', '+25%', '-25%', 'x0.8', '' for 1.0.
static func loss_mult_short(mult: float) -> String:
	if is_equal_approx(mult, 1.0):
		return ""
	if is_equal_approx(mult, 0.5):
		return "halved"
	if is_equal_approx(mult, 1.25):
		return "+25%"
	if is_equal_approx(mult, 0.75):
		return "-25%"
	return "x%s" % str(snappedf(mult, 0.01))


## SIM-415: the tactic's flavour phrase for a fight round (index only, never the rng); "" off-rounds or when none.
static func _tactic_phrase(tactic: Dictionary, key: String, rounds: int, glue: String) -> String:
	var arr: Variant = tactic.get(key, [])
	if rounds % 3 != 1 or not (arr is Array) or (arr as Array).is_empty():
		return ""
	return glue + String((arr as Array)[(rounds / 3) % (arr as Array).size()])


const STRIKE_VERBS: Dictionary = {
	"wolf|fox|dog|leopard|tiger|wildcat|alpha": ["bites you", "lunges at your throat"],
	"boar|rhino|ram|tusker|elk|stag|goat": ["gores you", "charges you"],
	"ape|bear": ["pounds you", "swipes at you"],
	"snake|eel|python|serpent|caiman": ["strikes at you", "coils around you"],
	"crow|crane|hawk|eagle|roc|condor|peng": ["rakes you with its talons", "dives at you"],
	"beast": ["lunges at you", "mauls you"],
	"person": ["strikes you", "slashes at you"],
}

## Fights to the end. Returns {victory, draw, escaped, rounds, log, player_hp,
## player_max_hp, enemy_hp, enemy_max_hp, talismans_used}. Readied combat
## talismans (CombatTalismans) strike first, shield the player, or turn a
## defeat into an escape. Does not modify `c`.
## `allies`: [{name, damage}] opening blows from grateful NPCs (RIV-001f).
static func resolve(c: CharacterData, data: GameData, enemy: Dictionary, rng: RandomNumberGenerator, allies: Array = [], start_hp: int = -1, quiet: bool = false, pre_p: Dictionary = {}, pre_e: Dictionary = {}) -> Dictionary:
	var p := stats_vs(c, data, enemy) if pre_p.is_empty() else pre_p.duplicate()
	var e := enemy_stats(enemy, data) if pre_e.is_empty() else pre_e.duplicate()
	var foe := foe_name(enemy)
	var foe_cap := foe.left(1).to_upper() + foe.substr(1)
	var player_hp: int = p["max_hp"] if start_hp < 0 else clampi(start_hp, 1, p["max_hp"])
	var enemy_hp: int = e["max_hp"]
	var lines: PackedStringArray = []
	var trace: Array = []
	var player_moves := _attack_technique_names(Techniques.levels_of(c, data).keys(), data)
	var enemy_moves := _attack_technique_names(enemy.get("techniques", []), data)
	var player_first: bool = p["speed"] >= e["speed"]
	var player_form := roll_form(data, rng)
	var enemy_form := roll_form(data, rng)
	p["attack"] = maxi(1, roundi(p["attack"] * player_form))
	e["attack"] = maxi(1, roundi(e["attack"] * enemy_form))
	if not quiet:
		var eff_tactic := effective_tactic(c, data, enemy)
		var phrase := String(data.combat_tactics.get(eff_tactic, {}).get("log_phrase", ""))
		if phrase != "" and c.combat_tactic == "auto":
			phrase += " (auto)"
		lines.append("You face %s%s. (You: %d hp, %d atk. Foe: %d hp, %d atk.)" % [foe, (", " + phrase) if phrase != "" else "", player_hp, p["attack"], enemy_hp, e["attack"]])
	if not quiet and data.combat_styles.has(String(enemy.get("style", ""))):
		lines.append("%s fights like %s." % [foe_cap, style_phrase(String(enemy["style"]))])
		var countered := String(data.combat_styles[String(enemy["style"])].get("countered_line", ""))  # SIM-415
		if countered != "" and effective_tactic(c, data, enemy) == tactic_counter(String(enemy["style"]), data):
			lines.append(countered)
	if player_form - enemy_form >= data.combat_form_spread and data.combat_form_spread > 0.0:
		if not quiet:
			lines.append("Your qi flows smoothly today; %s seems off balance." % foe)
	elif enemy_form - player_form >= data.combat_form_spread and data.combat_form_spread > 0.0:
		if not quiet:
			lines.append("Your qi feels sluggish, and %s fights with fury." % foe)
	var used: Array[String] = []
	var shield := 0
	# A friendly spar is free (RV-014): no readied talisman is burnt in it.
	var friendly := bool(enemy.get("friendly", false))
	var no_talismans: Array[String] = []
	for item_id in (no_talismans if friendly else CombatTalismans.available(c, data, "shield")):
		used.append(item_id)
		shield += CombatTalismans.amount(data, item_id)
		if not quiet:
			lines.append("You burn %s: a barrier of qi surrounds you. (%d shield)" % [Text.a(_item_name(data, item_id)), CombatTalismans.amount(data, item_id)])
		while not quiet and trace.size() < lines.size():
			trace.append([player_hp, maxi(enemy_hp, 0)])
	for item_id in (no_talismans if friendly else CombatTalismans.available(c, data, "strike")):
		if enemy_hp <= 0:
			break
		used.append(item_id)
		enemy_hp -= CombatTalismans.amount(data, item_id)
		if not quiet:
			lines.append("You hurl %s for %d. (%s: %d hp)" % [Text.a(_item_name(data, item_id)), CombatTalismans.amount(data, item_id), foe_cap, maxi(enemy_hp, 0)])
		while not quiet and trace.size() < lines.size():
			trace.append([player_hp, maxi(enemy_hp, 0)])
	# Grateful allies (RIV-001f, Karma.ally_strike) open with their own blows.
	for ally: Dictionary in allies:
		if enemy_hp <= 0:
			break
		enemy_hp -= int(ally["damage"])
		if not quiet:
			lines.append("%s, who owes you a debt, strikes %s for %d. (%s: %d hp)" % [ally["name"], foe, int(ally["damage"]), foe_cap, maxi(enemy_hp, 0)])
		while not quiet and trace.size() < lines.size():
			trace.append([player_hp, maxi(enemy_hp, 0)])
	while not quiet and trace.size() < lines.size():
		trace.append([player_hp, maxi(enemy_hp, 0)])
	var tactic_def: Dictionary = {} if quiet else data.combat_tactics.get(effective_tactic(c, data, enemy), {})
	var rounds := 0
	var best_blow := {"damage": 0, "word": ""}
	while rounds < MAX_ROUNDS and player_hp > 0 and enemy_hp > 0:
		rounds += 1
		for player_turn in ([true, false] if player_first else [false, true]):
			if player_hp <= 0 or enemy_hp <= 0:
				break
			var atk: Dictionary = p if player_turn else e
			var def: Dictionary = e if player_turn else p
			var hit := _strike(atk, def, rng)
			if player_turn:
				enemy_hp -= hit["damage"]
				if not quiet and not hit["dodged"] and int(hit["damage"]) > int(best_blow["damage"]):
					best_blow = {"damage": int(hit["damage"]), "word": blow_phrase(int(hit["damage"]), int(e["max_hp"])).trim_prefix(": ")}
				if hit["dodged"]:
					if not quiet:
						lines.append("%s evades your strike." % foe_cap)
				else:
					var move := "" if player_moves.is_empty() else " with " + player_moves[(rounds - 1) % player_moves.size()]
					if not quiet:
						var strike_line := "You strike%s%s%s%s for %d. (%s: %d hp)" % [move, " critically" if hit["crit"] else "", blow_phrase(int(hit["damage"]), int(e["max_hp"])), _tactic_phrase(tactic_def, "strike_phrases", rounds, ", "), hit["damage"], foe_cap, maxi(enemy_hp, 0)]
						if strike_line.length() > MAX_LOG_LINE:  # SIM-421: drop the flourish, as the ward phrase does
							strike_line = "You strike%s%s%s for %d. (%s: %d hp)" % [move, " critically" if hit["crit"] else "", blow_phrase(int(hit["damage"]), int(e["max_hp"])), hit["damage"], foe_cap, maxi(enemy_hp, 0)]
						lines.append(strike_line)
			else:
				var absorbed := mini(shield, int(hit["damage"]))
				shield -= absorbed
				player_hp -= int(hit["damage"]) - absorbed
				if absorbed > 0 and absorbed == int(hit["damage"]):
					if not quiet:
						lines.append("Your barrier absorbs %s's attack. (%d shield left)" % [foe, shield])
				elif hit["dodged"]:
					if not quiet:
						lines.append("You evade %s's attack." % foe)
				else:
					if not quiet:
						var named := not enemy_moves.is_empty() and (rounds == 1 or bool(hit["crit"]) or rounds % 3 == 0)
						var how: String = "attacks with " + enemy_moves[(rounds - 1) % enemy_moves.size()] if named else strike_verb(enemy, rounds)
						var foe_line := "%s %s%s%s for %d. (You: %d hp)" % [foe_cap, how, " critically" if hit["crit"] else "", blow_phrase(int(hit["damage"]), int(p["max_hp"])), hit["damage"], maxi(player_hp, 0)]
						var ward := _tactic_phrase(tactic_def, "ward_phrases", rounds, "; ")
						lines.append(foe_line + ward if foe_line.length() + ward.length() <= MAX_LOG_LINE else foe_line)  # SIM-415: keep lines <= 120 chars
			if not quiet:
				trace.append([maxi(player_hp, 0), maxi(enemy_hp, 0)])
	var victory := enemy_hp <= 0
	var draw := not victory and player_hp > 0
	var escapes: Array[String] = no_talismans if friendly else CombatTalismans.available(c, data, "escape")
	var escaped := not victory and not draw and not escapes.is_empty()
	if victory:
		if bool(enemy.get("spar", false)) or (bool(enemy.get("proper_name", false)) and not bool(enemy.get("lethal", false))):
			if not quiet:
				lines.append("%s yields." % foe_cap)
		else:
			if not quiet:
				lines.append(defeat_line(enemy, foe_cap, c.age_days))
	elif draw:
		if not quiet:
			lines.append("Neither side can finish the fight. You disengage.")
	elif escaped:
		used.append(escapes[0])
		player_hp = 1
		if not quiet:
			lines.append("On the brink of death you burn %s and flee from %s!" % [Text.a(_item_name(data, escapes[0])), foe])
	else:
		if not quiet:
			lines.append("You fall." if bool(enemy.get("lethal", false)) else "You are beaten down.")
	while not quiet and trace.size() < lines.size():
		trace.append([maxi(player_hp, 0), maxi(enemy_hp, 0)])
	return {
		"victory": victory,
		"draw": draw,
		"escaped": escaped,
		"rounds": rounds,
		"log": lines,
		"trace": trace,
		"player_hp": maxi(player_hp, 0),
		"player_max_hp": p["max_hp"],
		"enemy_hp": maxi(enemy_hp, 0),
		"enemy_max_hp": e["max_hp"],
		"talismans_used": used,
		"best_blow": best_blow,
	}


## LOG-006: a two-line report for a fight that was never in doubt (rated >= 0.9 and won, or
## <= 0.1 and lost or escaped), else []. Pure; `rated` is the win chance the caller already rated.
static func summary(result: Dictionary, foe: String, rated: float) -> Array[String]:
	var out: Array[String] = []
	var won := bool(result.get("victory", false))
	var lost := not won and not bool(result.get("draw", false))
	if not ((won and rated >= 0.9) or (lost and rated <= 0.1)):
		return out
	var rounds := int(result.get("rounds", 0))
	var hp_lost := maxi(0, int(result.get("player_max_hp", 0)) - int(result.get("player_hp", 0)))
	var unit := "exchange" if rounds == 1 else "exchanges"
	if won:
		out.append("You beat %s in %d %s, losing %d hp." % [foe, rounds, unit, hp_lost])
	elif bool(result.get("escaped", false)):
		out.append("You were beaten by %s in %d %s and fled with your life." % [foe, rounds, unit])
	else:
		out.append("You fell to %s in %d %s." % [foe, rounds, unit])
	var best: Dictionary = result.get("best_blow", {})
	if int(best.get("damage", 0)) > 0:
		var word := String(best.get("word", ""))
		out.append("Your best blow: %s for %d." % ["a blow" if word == "" else word, int(best["damage"])])
	return out


## How the fight log names `enemy`: "the Mist Wolf", or just "Xue Yao" for a
## person (enemy "proper_name": true, e.g. Karma.npc_enemy).
static func foe_name(enemy: Dictionary) -> String:
	var enemy_name := String(enemy.get("name", "enemy"))
	return enemy_name if bool(enemy.get("proper_name", false)) else "the " + enemy_name


## SIM-191: the verb phrase for a foe's plain strike on `round_no` ("slashes at you"). Picks from the
## enemy's `strike_verbs`, else from STRIKE_VERBS by id keyword and "beast" tag, by a hash of
## (enemy id, round). Text only: never touches an rng.
static func strike_verb(enemy: Dictionary, round_no: int) -> String:
	var verbs: Array = []
	var own: Variant = enemy.get("strike_verbs", [])
	if own is Array and not (own as Array).is_empty():
		verbs = own
	else:
		var id := String(enemy.get("id", ""))
		var beast: bool = "beast" in enemy.get("tags", [])
		var key := "person"
		if beast:
			key = "beast"
			for k: String in STRIKE_VERBS:
				for word: String in String(k).split("|"):
					if id.contains(word):
						key = k
		verbs = STRIKE_VERBS[key]
	var h: int = absi((String(enemy.get("id", "")) + ":" + str(round_no)).hash())
	return String(verbs[h % verbs.size()])


## Names of the techniques in `ids` that add attack, for the fight log. Never
## touches an rng.
static func _attack_technique_names(ids: Array, data: GameData) -> Array[String]:
	var out: Array[String] = []
	for tech_id in ids:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def != null and float(def.bonuses.get("attack", 0.0)) > 0.0:
			out.append(def.name)
	return out


static func _item_name(data: GameData, item_id: String) -> String:
	return String(data.items.get(item_id, {}).get("name", item_id))


## One attack. Returns {damage, crit, dodged}.
static func _strike(atk: Dictionary, def: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	if rng.randf() < dodge_chance(def["speed"], atk["speed"]):
		return {"damage": 0, "crit": false, "dodged": true}
	var dmg := base_damage(atk["attack"], def["defense"]) * rng.randf_range(0.6, 1.4)
	var crit := rng.randf() < float(atk["crit"])
	if crit:
		dmg *= CRIT_MULTIPLIER
	return {"damage": maxi(1, roundi(dmg)), "crit": crit, "dodged": false}


## Applies the result of resolve(). Burned talismans are consumed. Victory
## grants the enemy's rewards; an escape or draw costs nothing more; a lethal
## defeat kills; any other defeat costs spirit stones and may injure
## ("combat_defeat" in injuries.json). Returns {notes, died, cause, days,
## injury}. Marking the character dead is left to the caller.
static func apply_outcome(c: CharacterData, data: GameData, enemy: Dictionary, result: Dictionary, flags: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var enemy_name: String = enemy.get("name", "enemy")
	var burned := CombatTalismans.consume(c, data, result.get("talismans_used", []))
	var outcome := _outcome(c, data, enemy, enemy_name, result, flags, rng)
	if not burned.is_empty():
		var notes: PackedStringArray = ["Burned: %s" % ", ".join(burned)]
		notes.append_array(outcome["notes"])
		outcome["notes"] = notes
	return outcome


static func _outcome(c: CharacterData, data: GameData, enemy: Dictionary, enemy_name: String, result: Dictionary, flags: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	if result["victory"]:
		return {"notes": Effects.apply(c, data, enemy.get("rewards", {}), flags), "died": false, "cause": "", "days": 1, "injury": ""}
	if result["draw"] or result.get("escaped", false):
		return {"notes": PackedStringArray(), "died": false, "cause": "", "days": 1, "injury": ""}
	if enemy.get("lethal", false):
		return {"notes": PackedStringArray(), "died": true, "cause": "You were slain by %s at age %d." % [enemy_name if bool(enemy.get("proper_name", false)) else Text.a(enemy_name), c.age_years()], "days": 0, "injury": ""}
	# A sparring match (enemy "spar", e.g. a sect promotion trial) takes no stones.
	var lost := defeat_stones_lost(c, data, enemy)
	var notes: PackedStringArray = []
	if lost > 0:
		c.add_item("spirit_stone", -lost)
		notes.append("-%d Spirit Stone" % lost)
	# A friendly spar (SPAR-001) never injures.
	var injury := "" if enemy.get("friendly", false) else Injuries.roll(c, data, "combat_defeat", rng, tactic_loss_mult(c, data, "loss_injury_mult", enemy))
	if injury != "":
		notes.append("Injured: %s" % Injuries.injury_name(data, injury))
	return {"notes": notes, "died": false, "cause": "", "days": 1, "injury": injury}


## Spirit stones a defeat by `enemy` takes from `c` (0 for a spar). The one place the rule lives (apply and preview).
static func defeat_stones_lost(c: CharacterData, data: GameData, enemy: Dictionary) -> int:
	if enemy.get("spar", false):
		return 0
	return maxi(0, int(floor(c.item_count("spirit_stone") * data.defeat_stone_loss * tactic_loss_mult(c, data, "loss_stones_mult", enemy))))


## SIM-235: what losing to `enemy` would cost, read from the same rules `_outcome` applies:
## {stones, injury (the heaviest-weight combat_defeat entry `c`'s realm can roll, or ""), days}.
static func loss_cost(c: CharacterData, data: GameData, enemy: Dictionary) -> Dictionary:
	var injury := ""
	if not enemy.get("friendly", false) and Injuries.chance(c, data, "combat_defeat", tactic_loss_mult(c, data, "loss_injury_mult", enemy)) > 0.0:
		injury = String(Injuries.likeliest(data, c, "combat_defeat").get("id", ""))
	var days := int(data.injuries.get(injury, {}).get("heal_days", 0)) if injury != "" else 0
	return {"stones": defeat_stones_lost(c, data, enemy), "injury": injury, "days": days}


## SIM-235: "a loss: -3 stones, injured ~60 days" for a lost duel against `enemy`; "" when a loss costs nothing.
static func loss_cost_text(c: CharacterData, data: GameData, enemy: Dictionary, with_mult: bool = true) -> String:
	var cost := loss_cost(c, data, enemy)
	var parts: PackedStringArray = []
	if int(cost["stones"]) > 0:
		parts.append("-%d %s" % [cost["stones"], "stone" if int(cost["stones"]) == 1 else "stones"])
	if int(cost["days"]) > 0:
		var pct := roundi(Injuries.chance(c, data, "combat_defeat", tactic_loss_mult(c, data, "loss_injury_mult", enemy)) * 100)  # SIM-241: the real chance, not the worst case
		parts.append("%sinjured ~%d days" % ["" if pct >= 100 else "%d in 100 " % maxi(pct, 1), cost["days"]])
	if parts.is_empty():
		return ""
	var text := "a loss: " + ", ".join(parts)
	if with_mult and int(cost["stones"]) > 0:  # SIM-424: what the tactic does to the stone loss
		var short := loss_mult_short(tactic_loss_mult(c, data, "loss_stones_mult", enemy))
		if short != "":
			text += " (%s)" % short
	return text


## SIM-413: the tactic row text for a fight against `enemy`: 'Tactic: Guard · 84 in 100 · a loss: -3 stones'. The loss part
## is dropped for a spar or friendly bout; a lethal foe says '· a loss may kill you'. Kept to 60 chars (the injury part goes first).
static func tactic_row_label(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	var t: Dictionary = data.combat_tactics.get(c.combat_tactic, {})  # the row names the chosen tactic (Auto stays Auto)
	var tname := String(t.get("name", c.combat_tactic))
	if c.combat_tactic == "auto":  # SIM-424: say what Auto picked against this foe
		var picked := effective_tactic(c, data, enemy)
		if picked != "steady":
			tname += " (%s)" % String(data.combat_tactics.get(picked, {}).get("name", picked))
	var head := "Tactic: %s \u00b7 %d in 100" % [tname, roundi(win_chance(c, data, enemy) * 100.0)]
	if bool(enemy.get("lethal", false)):
		return head + " \u00b7 a loss may kill you"
	if bool(enemy.get("spar", false)) or bool(enemy.get("friendly", false)):
		return head
	var loss := loss_cost_text(c, data, enemy)
	if loss == "":
		return head
	if (head + " \u00b7 " + loss).length() > 60:
		loss = loss_cost_text(c, data, enemy, false)  # drop the short phrase first
	if (head + " \u00b7 " + loss).length() > 60:
		loss = loss.get_slice(", ", 0)
		if loss.contains("injured"):
			return head
	return head + " \u00b7 " + loss


## FIGHT-002: "far", "hits", "scratch" or "" - the biggest gap between the player and `enemy`.
static func odds_kind(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	var p := stats_vs(c, data, enemy)
	var e := enemy_stats(enemy, data)
	var enemy_realm := maxi(0, data.realm_index_of(enemy.get("realm", "mortal")))
	var enemy_stage := int(enemy.get("stage", 0))
	if enemy_realm > c.realm_index or (enemy_realm == c.realm_index and enemy_stage >= c.stage + 3):
		return "far"
	if base_damage(e["attack"], p["defense"]) >= 0.25 * p["max_hp"]:
		return "hits"
	if base_damage(p["attack"], e["defense"]) < 0.1 * e["max_hp"]:
		return "scratch"
	return ""


## FIGHT-002: a short clause (<= 48 chars, no foe name) on why the odds are what they are: "Far above you (Qi Refining,
## 6th Layer)", "It hits harder than you can take", "You barely scratch it", "Well below you" (a Weak foe whose realm is
## below yours), or "" when none applies.
static func odds_reason(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	var kind := odds_kind(c, data, enemy)
	if kind == "far":
		var enemy_realm := maxi(0, data.realm_index_of(enemy.get("realm", "mortal")))
		var label: String = data.realms[enemy_realm].stage_label(int(enemy.get("stage", 0)))
		var text := "Far above you (%s)" % label
		if text.length() > 48:
			text = "Far above you (%s)" % data.realms[enemy_realm].name
		return text
	if kind == "hits":
		return "It hits harder than you can take"
	if kind == "scratch":
		return "You barely scratch it"
	var enemy_realm2 := maxi(0, data.realm_index_of(enemy.get("realm", "mortal")))
	if enemy_realm2 < c.realm_index and win_chance(c, data, enemy) >= 0.9:
		return "Well below you"
	return ""


## One or two sentences on why a fight was lost ("" after a victory, draw or
## escape): the biggest gap between the two sides, plus a nudge toward unreadied
## combat talismans the player carries.
static func loss_advice(c: CharacterData, data: GameData, enemy: Dictionary, result: Dictionary, outcome: Dictionary = {}) -> String:
	if result.get("victory", false) or result.get("draw", false) or result.get("escaped", false):
		return ""
	var foe := foe_name(enemy)
	var foe_cap := foe.left(1).to_upper() + foe.substr(1)
	var advice: String
	var kind := odds_kind(c, data, enemy)
	var style := String(enemy.get("style", ""))  # SIM-398
	var counter := tactic_counter(style, data)
	var prefix := ""
	if counter != "" and effective_tactic(c, data, enemy) != counter:
		prefix = "It fights like %s: try %s. " % [style_phrase(style), String(data.combat_tactics.get(counter, {}).get("name", counter))]
	if kind == "far":
		advice = "%s is far above you; grow stronger before facing it again." % foe_cap
	elif kind == "hits":
		advice = "%s hits too hard for your defense: armor or a defense technique (Stone Skin) would help." % foe_cap
	elif kind == "scratch":
		advice = "You barely scratch %s: a better weapon or training your attack technique would help." % foe
	else:
		advice = "%s was the stronger fighter today; practice your techniques and come back." % foe_cap
	if not Techniques.knows_kind(c, data, "combat"):
		if Techniques.knows_kind(c, data, "body"):
			advice += " You know no striking technique yet; a fighting-style manual would help."
		else:
			advice += " You know no fighting style yet; a technique manual would help."
	else:
		var practise := Techniques.practice_target(c, data)
		if practise != "":
			advice += " Practising %s would raise your odds." % data.techniques[practise].name
	for item_id in c.inventory:
		if c.item_count(item_id) > 0 and CombatTalismans.is_combat_talisman(data, item_id) and not c.readied_talismans.has(item_id):
			advice += " Readied talismans can turn a fight."
			break
	# SIM-410/413: say so when a tactic changed what the loss took, reading the multiplier.
	var stones_mult := tactic_loss_mult(c, data, "loss_stones_mult", enemy)
	var injury_mult := tactic_loss_mult(c, data, "loss_injury_mult", enemy)
	var mult := stones_mult
	var applied := false
	if not enemy.get("spar", false):
		for note in outcome.get("notes", []):
			if String(note).ends_with("Spirit Stone"):
				applied = true
	if not applied and injury_mult != 1.0:
		for note in outcome.get("notes", []):
			if String(note).begins_with("Injured:"):
				applied = true
				mult = injury_mult
	if applied and mult != 1.0:
		var tname := String(data.combat_tactics.get(effective_tactic(c, data, enemy), {}).get("name", c.combat_tactic))
		advice += " (%s: losses %s.)" % [tname, loss_mult_phrase(mult)]
	return prefix + advice


## Cache of win_chance results (PERF-001), keyed by fight_fingerprint + enemy + samples.
static var _chance_cache: Dictionary = {}
## SIM-381: mean hp fraction left over the winning samples of a full rating, under the same key as _chance_cache.
static var _hp_cache: Dictionary = {}
## How many fight simulations win_chance has actually run (tests watch this).
static var _sim_count: int = 0
const CHANCE_CACHE_MAX := 256


## Everything about `c` that changes a fight's stats or outcome, as a string key.
static func fight_fingerprint(c: CharacterData) -> String:
	var tech_ids: Array = c.techniques.keys()
	tech_ids.sort()
	var techs: Array = []
	for id in tech_ids:
		techs.append("%s:%d" % [id, int(c.techniques[id].get("level", 0))])
	var talismans: Array = []
	for id in c.readied_talismans:
		talismans.append("%s:%d" % [id, c.item_count(id)])
	return "|".join([
		str(c.realm_index), str(c.stage), str(c.attributes), ",".join(techs), c.main_method, str(c.dao),
		str(c.spiritual_roots), str(c.equipment), str(c.bound_artifacts), str(c.alignment),
		_buff_key(c), _injury_key(c), ",".join(talismans), str(c.companions), str(c.companion_xp),
		c.bloodline, str(c.bloodline_awakened), str(c.body_stage),
	])


## PERF-029: what a quiet fight reads of `c`: its combat stats (rounded to 0.01) and the readied talismans that can
## fire (kind and strength come from the item id). Technique names only colour the log, so two players that differ
## only in a stat-neutral field (a technique level that moves no stat, alignment, dao...) share a key and a rating.
static func rating_key(c: CharacterData, data: GameData, enemy: Dictionary = {}) -> String:
	var s := stats_vs(c, data, enemy)
	var parts: Array = []
	for key in ["max_hp", "attack", "defense", "speed", "crit"]:
		parts.append("%s=%s" % [key, snappedf(float(s.get(key, 0)), 0.01)])
	for kind in ["shield", "strike", "escape"]:
		for item_id in CombatTalismans.available(c, data, kind):
			parts.append(item_id)
	return ",".join(PackedStringArray(parts))


## PERF-028: a fight only reads each buff's stat multipliers (Buffs.multiplier), not its days left, so the key holds those:
## a buff ticking down a day must not look like a new fighter.
static func _buff_key(c: CharacterData) -> String:
	if c.buffs.is_empty():
		return ""
	var parts: Array = []
	for key in Buffs.STAT_KEYS:
		parts.append("%s=%s" % [key, Buffs.multiplier(c, key)])
	return ",".join(parts)


## PERF-028: injuries act by id (Injuries.combat_multiplier), not by days left.
static func _injury_key(c: CharacterData) -> String:
	var ids: Array = c.injuries.keys()
	ids.sort()
	return ",".join(PackedStringArray(ids))


## Sample count behind every player-facing fight rating.
const RATING_SAMPLES := 120
## GUIDE-259: fights in the quick first stage of a hint-only rating.
const QUICK_SAMPLES := 40

## Estimated chance (0..1) that `c` beats `enemy`, by simulating fights with
## a private fixed-seed rng (so it is stable and never touches game rng).
## Results are memoised per fight_fingerprint, so repeated ratings are free.
static func win_chance(c: CharacterData, data: GameData, enemy: Dictionary, samples: int = RATING_SAMPLES) -> float:
	var key := "%d|%d|%s|%s" % [data.get_instance_id(), samples, str(enemy), rating_key(c, data, enemy)]
	if _chance_cache.has(key):
		return _chance_cache[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var wins := 0
	var hp_sum := 0.0
	var pre_p := stats_vs(c, data, enemy)
	var pre_e := enemy_stats(enemy, data)
	for i in samples:
		var r := resolve(c, data, enemy, rng, [], -1, true, pre_p, pre_e)
		if r["victory"]:
			wins += 1
			hp_sum += _hp_fraction(r)
	_sim_count += 1
	var chance := float(wins) / samples
	_store_rating(key, chance, hp_sum / wins if wins > 0 else 0.0)
	return chance


## GUIDE-255: win_chance, but gives up early once `floor` can no longer be reached. Returns the same chance as
## win_chance when it is >= `floor` (same rng stream, same samples; the result is cached), and a value < `floor`
## otherwise (the exact one if cached, else -1.0, not cached). Proof: wins <= samples - losses, so once
## (samples - losses) / samples < floor the final chance is < floor whatever the remaining fights do.
## GUIDE-259: with `quick_margin` > 0 it also gives up after the first QUICK_SAMPLES fights (the same rng stream, so
## a prefix of the full rating) when their win rate lies more than `quick_margin` below `floor_chance`.
static func win_chance_at_least(c: CharacterData, data: GameData, enemy: Dictionary, floor_chance: float, samples: int = RATING_SAMPLES, quick_margin: float = 0.0) -> float:
	var key := "%d|%d|%s|%s" % [data.get_instance_id(), samples, str(enemy), rating_key(c, data, enemy)]
	if _chance_cache.has(key):
		return _chance_cache[key]
	# PERF-028: a rejection is deterministic for these exact arguments, so it is remembered too (same -1.0 as the run gives).
	var miss_key := "%s|<%s|%s" % [key, floor_chance, quick_margin]
	if _chance_cache.has(miss_key):
		return -1.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var wins := 0
	var pre_p := stats_vs(c, data, enemy)
	var pre_e := enemy_stats(enemy, data)
	var hp_sum := 0.0
	for i in samples:
		var r := resolve(c, data, enemy, rng, [], -1, true, pre_p, pre_e)
		if r["victory"]:
			wins += 1
			hp_sum += _hp_fraction(r)
		elif float(samples - (i + 1 - wins)) / samples < floor_chance:
			_remember_miss(miss_key)
			return -1.0
		if quick_margin > 0.0 and i + 1 == QUICK_SAMPLES and float(wins) / QUICK_SAMPLES < floor_chance - quick_margin:
			_remember_miss(miss_key)
			return -1.0
	_sim_count += 1
	var chance := float(wins) / samples
	_store_rating(key, chance, hp_sum / wins if wins > 0 else 0.0)
	return chance


## SIM-381: a winning fight's hp left as a fraction of max hp.
static func _hp_fraction(r: Dictionary) -> float:
	return float(r["player_hp"]) / maxf(1.0, float(r["player_max_hp"]))


## SIM-381: remembers a full rating's chance and mean hp left under `key`.
static func _store_rating(key: String, chance: float, hp_left: float) -> void:
	if _chance_cache.size() >= CHANCE_CACHE_MAX:
		_chance_cache.clear()
		_hp_cache.clear()
	_chance_cache[key] = chance
	_hp_cache[key] = hp_left


## SIM-381: mean player_hp / player_max_hp over the winning samples of win_chance's fixed-seed simulation
## (0.0 if no wins). Shares win_chance's cache key, so a rated fight costs no extra sims.
static func expected_hp_left(c: CharacterData, data: GameData, enemy: Dictionary, samples: int = RATING_SAMPLES) -> float:
	var key := "%d|%d|%s|%s" % [data.get_instance_id(), samples, str(enemy), rating_key(c, data, enemy)]
	if not _hp_cache.has(key):
		_chance_cache.erase(key)
		win_chance(c, data, enemy, samples)
	return float(_hp_cache.get(key, 0.0))


## SIM-381: a win that leaves less than this share of max hp is "costly".
const COSTLY_HP_LEFT := 0.5
## SIM-381: the cost clause only follows an Easy rating (win chance >= 0.9).
const COSTLY_MIN_CHANCE := 0.9


## SIM-381: "" when the expected hp left is >= COSTLY_HP_LEFT, else "close: you would finish near N of M hp" (N to 5).
static func odds_cost_clause(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	if win_chance(c, data, enemy) < COSTLY_MIN_CHANCE:  # only an "Easy" rating needs the warning
		return ""
	var left := expected_hp_left(c, data, enemy)
	if left >= COSTLY_HP_LEFT:
		return ""
	return cost_clause_for(left, int(stats(c, data)["max_hp"]))


## SIM-381: the clause for a known hp-left fraction and max hp ('' when not costly).
static func cost_clause_for(hp_left: float, max_hp: int) -> String:
	if hp_left >= COSTLY_HP_LEFT:
		return ""
	return "close: you would finish near %d of %d hp" % [maxi(5, roundi(hp_left * max_hp / 5.0) * 5), max_hp]  # SIM-395


## PERF-028: remembers that a bounded rating gave up (value unused; the key carries the arguments).
static func _remember_miss(miss_key: String) -> void:
	if _chance_cache.size() >= CHANCE_CACHE_MAX:
		_chance_cache.clear()
		_hp_cache.clear()  # SIM-381 review: keep the hp cache bounded with the chance cache
	_chance_cache[miss_key] = -1.0


## GUIDE-259: win_chance for a caller that only wants fights with a chance in [low, high): the first QUICK_SAMPLES
## fights (a prefix of the full rating's rng stream) decide whether the full rating runs. Returns the exact full-rating
## chance when the quick win rate lies within `margin` of the band, else -1.0 (not cached; the exact one if cached).
static func win_chance_in_band(c: CharacterData, data: GameData, enemy: Dictionary, low: float, high: float, margin: float) -> float:
	var key := "%d|%d|%s|%s" % [data.get_instance_id(), RATING_SAMPLES, str(enemy), rating_key(c, data, enemy)]
	if _chance_cache.has(key):
		return _chance_cache[key]
	var miss_key := "%s|band%s|%s|%s" % [key, low, high, margin]  # PERF-028: see win_chance_at_least
	if _chance_cache.has(miss_key):
		return -1.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var pre_p := stats_vs(c, data, enemy)
	var pre_e := enemy_stats(enemy, data)
	var wins := 0
	var hp_sum := 0.0
	for i in QUICK_SAMPLES:
		var r := resolve(c, data, enemy, rng, [], -1, true, pre_p, pre_e)
		if r["victory"]:
			wins += 1
			hp_sum += _hp_fraction(r)
	var quick := float(wins) / QUICK_SAMPLES
	if quick < low - margin or quick >= high + margin:
		_remember_miss(miss_key)
		return -1.0
	for i in range(QUICK_SAMPLES, RATING_SAMPLES):
		var r := resolve(c, data, enemy, rng, [], -1, true, pre_p, pre_e)
		if r["victory"]:
			wins += 1
			hp_sum += _hp_fraction(r)
	_sim_count += 1
	var chance := float(wins) / RATING_SAMPLES
	_store_rating(key, chance, hp_sum / wins if wins > 0 else 0.0)
	return chance


## Danger rating for menus and encounter evasion, from win_chance()
## (Weak/Even/Risky/Dangerous/Deadly).
static func danger_label(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	return label_for_chance(win_chance(c, data, enemy))


## WU-841: the one rating word for a fight: odds_word. SIM-395: a fight starts at full hp (only tournament bouts carry hp),
## so a cost clause no longer downgrades Easy; only a bout that `carries_hp` reads "Fair" when it is costly.
static func odds_label_for(chance: float, cost: String, carries_hp: bool = false) -> String:
	var w := odds_word(chance)
	return "Fair" if carries_hp and w == "Easy" and cost != "" else w


## WU-841: odds_label_for the fight of `c` against `enemy` (the word the card, report and windows all use).
static func odds_label(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	return odds_label_for(win_chance(c, data, enemy), odds_cost_clause(c, data, enemy))


## WU-584: the word for your odds ("Easy" where the threat rank says "Weak"), used wherever a win chance is shown.
static func odds_word(chance: float) -> String:
	var w := label_for_chance(chance)
	return "Easy" if w == "Weak" else w


## The rating for a win chance: Weak >= 90%, Even >= 70%, Risky >= 50%, Dangerous >= 15%, else Deadly.
static func label_for_chance(chance: float) -> String:
	if chance >= 0.9:
		return "Weak"
	if chance >= 0.7:
		return "Even"
	if chance >= 0.5:
		return "Risky"
	if chance >= 0.15:
		return "Dangerous"
	return "Deadly"
