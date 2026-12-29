class_name Effects
extends RefCounted
## Shared effect application used by items, deeds and (later) events/quests.
## Supported keys:
##   qi: float                  add qi (may advance stages)
##   alignment: int             shift alignment
##   items: {item_id: int}      add (or remove, if negative) items
##   breakthrough_bonus: float  bonus to next breakthrough attempt
##   breakthrough_realm: String realm id this breakthrough_bonus is meant for; refused
##                              for any other next realm, and while a bonus is already waiting
##   set_flag: String | [String]    set a world flag (or each flag of a list)
##   clear_flag: String | [String]  clear a world flag (or each flag of a list)
##   flag_days: int             (WEATHER-006, >= 1) with set_flag: the flags expire after that many days
##                              (stored as {"until": day}); read them with `flag_active`
##   learn_technique: String    learn a technique (see techniques.gd)
##   heal_injury: String        heal one injury id, or "all" (see injuries.gd)
##   burn_lifespan: int         spend years of lifespan (refused if it would kill outright)
##   extend_lifespan: int       gain years of lifespan
##   learn_recipe: String       learn a crafting recipe (see alchemy.gd)
##   practice_days: int         train your least-practised fighting style (else any technique) for
##                              that many days (1..30), no time passes (see techniques.gd)
##   profession_xp: {profession_id: int}  experience (1..500) in professions already taken up;
##                              others are skipped (see professions.gd)
##   dao_insight: String        gain one level of a Dao insight (see dao.gd), e.g. a sudden enlightenment
##   buff: {id, name, days, mults: {stat: fraction}}  temporary combat buff (see buffs.gd),
##                              e.g. from a talisman; re-using it refreshes the duration
##   reputation: {sect_id: int} change reputation with sects (see reputation.gd)
##   witnessed: bool            the alignment change was seen: every sect's reputation
##                              moves by alignment * its deed_scale (data/sects.json)
##   attributes: {attr_id: int} raise (or lower) attributes (data/attributes.json ids)
##   renown: int                local renown in the region the effects happen in (1..50, see renown.gd);
##                              needs a region_id passed to apply(), else it does nothing
##   contribution: int          sect contribution (1..500) for a sect member (Sects.add_contribution);
##                              a rogue gets nothing
##   contribution_sect: String  (SIM-161) only members of this sect (sects.json id) get `contribution`; needs
##                              `contribution`. Absent: any sect member gets it.
##   learn_dish: String         learn a taught home meal (recipes.json home_meals `taught`, see cooking.gd)
##   shorten_injury: int        ease every injury by this many days (1..60, Injuries.shorten); needs an injury
##   npc_favor: {npc id in data/npcs.json: int -20..20, non-zero}  (SIM-338) favor change with those named people; the dead are skipped.
##   spouse_favor / child_favor: int -20..20  (SIM-329) favor change with the main living spouse / youngest living child; nothing without one.
##   villager_favor / elder_favor: int  favor change with the person an encounter named ({villager} / {elder},
##                              see folk.gd, -20..20); applied by GameState, ignored by apply()
##   injury: String             (ENC-012) inflict this injury (data/injuries.json id, see injuries.gd)
##   bloodline: String          grant a bloodline (data/bloodlines.json) to someone who has
##                              none; it awakens at once if they are past its awaken_realm


## Returns "" if the effects can be applied, otherwise a reason they cannot.
static func check(c: CharacterData, data: GameData, effects: Dictionary) -> String:
	var item_changes: Dictionary = effects.get("items", {})
	for item_id in item_changes:
		var delta := int(item_changes[item_id])
		if delta < 0 and c.item_count(item_id) < -delta:
			return "You need %d %s." % [-delta, Items.item_plural(data, item_id, -delta)]
	if effects.has("breakthrough_realm"):
		var realm_reason := _check_breakthrough_realm(c, data, String(effects["breakthrough_realm"]))
		if realm_reason != "":
			return realm_reason
	if effects.has("burn_lifespan") and int(effects["burn_lifespan"]) >= Cultivation.years_left(c, data):
		return "Burning %d years of life would kill you." % int(effects["burn_lifespan"])
	if effects.has("heal_injury") and not _has_healable(c, effects["heal_injury"]):
		return "You have no injury that this would heal."
	if effects.has("shorten_injury") and not effects.has("buff") and not Injuries.has_any(c):
		return "You have no injury that this would ease."
	if effects.has("bloodline") and c.bloodline != "":
		return "Your blood already carries the %s." % Bloodlines.bloodline_name(data, c.bloodline)
	if effects.has("profession_xp"):
		var xp_block: Dictionary = effects["profession_xp"]
		var taken := false
		for prof_id: Variant in xp_block:
			if c.professions.has(String(prof_id)):
				taken = true
		if not taken and not xp_block.is_empty():
			var first_id := String(xp_block.keys()[0])
			return "You have not taken up %s." % String(data.professions[first_id].name if data.professions.has(first_id) else first_id)
	if effects.has("learn_technique"):
		var reason := Techniques.can_learn(c, data, effects["learn_technique"])
		if reason != "":
			return reason
	if effects.has("learn_recipe"):
		var reason := Alchemy.can_learn(c, data, effects["learn_recipe"])
		if reason != "":
			return reason
	if effects.has("learn_dish") and Cooking.is_known(c, data, String(effects["learn_dish"])):
		return "You already know how to cook %s." % String(Cooking.meal(data, String(effects["learn_dish"])).get("name", effects["learn_dish"]))
	return ""


static func _check_breakthrough_realm(c: CharacterData, data: GameData, realm_id: String) -> String:
	var target := ""
	if c.realm_index + 1 < data.realms.size():
		target = data.realms[c.realm_index + 1].id
	if target != realm_id:
		var idx := data.realm_index_of(realm_id)
		var realm_name := data.realms[idx].name if idx >= 0 else realm_id
		return "This pill is meant for the breakthrough into %s." % realm_name
	if c.breakthrough_pill != "":
		return "A breakthrough boost already steadies you; one pill per attempt."
	return ""


## Applies effects. `flags` is the world flag dictionary (mutated by set_flag).
## Returns a list of human-readable outcome strings.
static func apply(c: CharacterData, data: GameData, effects: Dictionary, flags: Dictionary, region_id: String = "", today: int = -1) -> PackedStringArray:
	var notes: PackedStringArray = []
	if effects.has("renown") and region_id != "":
		var region_name := String(data.regions[region_id].get("name", region_id)) if data.regions.has(region_id) else region_id
		var gain := Renown.add(c, data, region_id, int(effects["renown"]))
		if int(gain["gained"]) > 0:
			notes.append("+%d renown in %s" % [int(gain["gained"]), region_name])
			c.life_stats["best_renown"] = maxi(LifeStats.get_stat(c, "best_renown"), Renown.best(c))
			if String(gain["new_tier"]) != "":
				if bool(gain["first_title"]):
					LifeStats.add(c, "renown_titles")
				notes.append("Your name is %s in %s now" % [String(gain["new_tier"]).to_lower(), region_name])
	if contribution_for(c, effects) > 0:
		var gained := contribution_for(c, effects)
		var promoted := Sects.add_contribution(c, data, gained)
		notes.append("+%d sect contribution" % gained)
		if promoted:
			notes.append("Your sect promotes you to %s" % Sects.describe(c, data))
	if effects.has("alignment"):
		var delta := int(effects["alignment"])
		Alignment.shift(c, data, delta)
		notes.append("Alignment %+d, now %s" % [delta, Alignment.tier_name(c.alignment, data)])
		if effects.get("witnessed", false):
			notes.append_array(Reputation.on_witnessed(c, data, delta))
	if effects.has("reputation"):
		notes.append_array(Reputation.apply_changes(c, data, effects["reputation"]))
	if effects.has("items"):
		for item_id in effects["items"]:
			var delta := int(effects["items"][item_id])
			c.add_item(item_id, delta)
			if item_id == "spirit_stone":
				LifeStats.record_stones(c, delta)
			notes.append("%+d %s" % [delta, Items.item_plural(data, String(item_id), absi(delta))])
	if effects.has("qi"):
		var result := Cultivation.add_qi(c, data, Cultivation.fixed_qi(c, data, float(effects["qi"])))
		LifeStats.add(c, "qi_gathered", int(result["qi_gained"]))
		var gained := float(result["qi_gained"])
		if gained >= 0.05:  # QA-287: a capped peak stage gains nothing, no "+0 qi"
			notes.append("+%s qi" % Text.qi_amount(gained))
		elif gained <= -0.05:  # a qi loss (negative qi effect) is still noted
			notes.append("-%s qi" % Text.qi_amount(-gained))
	if effects.has("burn_lifespan") and Cultivation.burn_lifespan(c, int(effects["burn_lifespan"])):
		notes.append("-%d years of lifespan" % int(effects["burn_lifespan"]))
	if effects.has("extend_lifespan") and Cultivation.extend_lifespan(c, int(effects["extend_lifespan"])):
		notes.append("+%d years of lifespan" % int(effects["extend_lifespan"]))
	if effects.has("breakthrough_bonus"):
		c.breakthrough_bonus += float(effects["breakthrough_bonus"])
		if effects.has("breakthrough_realm"):
			c.breakthrough_pill = String(effects["breakthrough_realm"])
		notes.append("Next breakthrough +%d%%" % int(float(effects["breakthrough_bonus"]) * 100))
	if effects.has("learn_technique") and Techniques.learn(c, data, effects["learn_technique"])["ok"]:
		notes.append("Learned %s" % data.techniques[effects["learn_technique"]].name)
		# TEACH-005: any learn path is "self taught" until a villager's lesson claims it (GameState._note_taught_by).
		flags[Mentorship.taught_by_key(String(effects["learn_technique"]))] = Mentorship.SELF_TAUGHT
	if effects.has("learn_recipe") and Alchemy.learn(c, data, effects["learn_recipe"]):
		notes.append("Learned the %s recipe" % data.recipes[effects["learn_recipe"]].get("name", effects["learn_recipe"]))
	if effects.has("learn_dish") and Cooking.learn(c, data, String(effects["learn_dish"])):
		notes.append("Learned to cook %s" % String(Cooking.meal(data, String(effects["learn_dish"])).get("name", effects["learn_dish"])))
	if effects.has("practice_days"):
		var levels_before: Dictionary = {}
		for tech_id: String in c.techniques:
			levels_before[tech_id] = Techniques.level(c, tech_id)
		var trained_id := Techniques.train_best_combat_id(c, data, int(effects["practice_days"]))
		if trained_id != "":
			var note := "Your %s improves" % data.techniques[trained_id].name
			if Techniques.level(c, trained_id) > int(levels_before[trained_id]):
				note += " (level %d)" % Techniques.level(c, trained_id)
			notes.append(note)
	if effects.has("profession_xp"):
		for prof_id: Variant in effects["profession_xp"]:
			if not c.professions.has(String(prof_id)):
				continue
			var amount := int(effects["profession_xp"][prof_id])
			var gained := Professions.add_xp(c, data, String(prof_id), float(amount))
			var note := "+%d %s experience" % [amount, data.professions[String(prof_id)].name]
			if gained > 0:
				note += " (now %s)" % Professions.rank_title(c, data, String(prof_id))
			notes.append(note)
	if effects.has("heal_injury"):
		for injury_id in Injuries.heal(c, effects["heal_injury"]):
			notes.append("%s healed" % Injuries.injury_name(data, injury_id))
	if effects.has("shorten_injury"):
		var days := int(effects["shorten_injury"])
		var was_injured := Injuries.has_any(c)
		Injuries.shorten(c, days)
		if was_injured:
			notes.append("injuries ease by %d %s" % [days, "day" if days == 1 else "days"])
	if effects.has("injury") and Injuries.inflict(c, data, String(effects["injury"])):
		notes.append(Injuries.injury_name(data, String(effects["injury"])))
	if effects.has("dao_insight") and Dao.gain_levels(c, data, effects["dao_insight"]) > 0:
		notes.append("Insight into the %s (level %d)" % [Dao.def_of(data, effects["dao_insight"])["name"], Dao.level(c, effects["dao_insight"])])
	if effects.has("buff"):
		var note := Buffs.add_from_effect(c, effects["buff"])
		if note != "":
			notes.append(note)
	if effects.has("bloodline") and Bloodlines.grant(c, data, String(effects["bloodline"])):
		notes.append("Your blood now carries the %s%s" % [Bloodlines.bloodline_name(data, c.bloodline), ", and it awakens" if c.bloodline_awakened else ""])
	var attribute_changes: Dictionary = effects.get("attributes", {})
	for attr_id in attribute_changes:
		var delta := int(attribute_changes[attr_id])
		c.attributes[attr_id] = c.attribute(attr_id) + delta
		notes.append("%s %+d" % [String(attr_id).capitalize(), delta])
	var timed := effects.has("flag_days") and today >= 0
	for flag in flag_list(effects.get("set_flag", "")):
		if not timed:
			flags[flag] = true
			continue
		var until := today + int(effects["flag_days"])
		var old: Variant = flags.get(flag, false)
		if old is Dictionary:
			until = maxi(until, int((old as Dictionary).get("until", 0)))  # extend, never shorten
		elif old is bool and old and flag_active(flags, flag, today):
			continue  # already permanent
		flags[flag] = {"until": until}
	for flag in flag_list(effects.get("clear_flag", "")):
		flags.erase(flag)
	return notes


## WEATHER-006: whether world flag `key` counts today. A plain truthy value always does; a timed flag
## ({"until": day}) only while `today < until`. Missing or false = not active.
static func flag_active(flags: Dictionary, key: String, today: int) -> bool:
	var value: Variant = flags.get(key, false)
	if value is Dictionary:
		return today < int((value as Dictionary).get("until", 0))
	return bool(value)


## Legacy plain-`true` flags that became timed (flag -> days); load turns them into {"until": today + days}.
const TIMED_FLAGS_LEGACY := {"storm_peddler_discount": 30}


## Rewrites legacy bool flags named in TIMED_FLAGS_LEGACY as timed flags starting `today`.
static func migrate_legacy_timed(flags: Dictionary, today: int) -> void:
	for key: String in TIMED_FLAGS_LEGACY:
		if flags.get(key, null) is bool and bool(flags[key]):
			flags[key] = {"until": today + int(TIMED_FLAGS_LEGACY[key])}


## A set_flag/clear_flag value (a String or an Array of Strings) as a list.
static func flag_list(value: Variant) -> PackedStringArray:
	var out: PackedStringArray = []
	if value is Array:
		for flag: Variant in value:
			out.append(String(flag))
	elif String(value) != "":
		out.append(String(value))
	return out


const KEYS: Array[String] = [
	"qi", "alignment", "items", "breakthrough_bonus", "breakthrough_realm", "set_flag", "clear_flag", "flag_days",
	"learn_technique", "heal_injury", "burn_lifespan", "extend_lifespan", "learn_recipe", "dao_insight",
	"buff", "reputation", "witnessed", "attributes", "bloodline", "practice_days",
	"profession_xp", "renown", "contribution", "contribution_sect", "villager_favor", "elder_favor", "spouse_favor", "child_favor", "npc_favor", "shorten_injury", "injury", "learn_dish",
]


## SIM-161: the sect contribution `effects` pays `c`: 0 for a rogue, and for a member of a sect other than `contribution_sect`.
static func contribution_for(c: CharacterData, effects: Dictionary) -> int:
	if not effects.has("contribution") or c.is_rogue():
		return 0
	var only := String(effects.get("contribution_sect", ""))
	if only != "" and String(c.sect["id"]) != only:
		return 0
	return int(effects["contribution"])


## Problems with an effects block from data: unknown keys and unknown ids.
## `where` names the block in each message.
static func validate(data: GameData, effects: Dictionary, where: String) -> PackedStringArray:
	var errors: PackedStringArray = []
	for key: Variant in effects:
		if not KEYS.has(String(key)):
			errors.append("%s: unknown effect key '%s'" % [where, key])
	for item_id: Variant in effects.get("items", {}):
		if not data.items.has(String(item_id)):
			errors.append("%s: unknown item '%s'" % [where, item_id])
	if effects.has("learn_technique") and not data.techniques.has(String(effects["learn_technique"])):
		errors.append("%s: unknown technique '%s'" % [where, effects["learn_technique"]])
	if effects.has("learn_recipe") and not data.recipes.has(String(effects["learn_recipe"])):
		errors.append("%s: unknown recipe '%s'" % [where, effects["learn_recipe"]])
	if effects.has("learn_dish"):
		var dish := Cooking.meal(data, String(effects["learn_dish"]))
		if dish.is_empty() or not bool(dish.get("taught", false)):
			errors.append("%s: learn_dish '%s' is not a taught home meal" % [where, effects["learn_dish"]])
	if effects.has("heal_injury"):
		var injury := String(effects["heal_injury"])
		if injury != "all" and not data.injuries.has(injury):
			errors.append("%s: unknown injury '%s'" % [where, injury])
	if effects.has("shorten_injury") and (not (effects["shorten_injury"] is int or effects["shorten_injury"] is float) or int(effects["shorten_injury"]) < 1 or int(effects["shorten_injury"]) > 60):
		errors.append("%s: shorten_injury must be a number of days 1..60" % where)
	if effects.has("injury") and not data.injuries.has(String(effects["injury"])):
		errors.append("%s: unknown injury '%s'" % [where, effects["injury"]])
	if effects.has("dao_insight") and not data.dao_insights.has(String(effects["dao_insight"])):
		errors.append("%s: unknown dao insight '%s'" % [where, effects["dao_insight"]])
	if effects.has("bloodline") and not data.bloodlines.has(String(effects["bloodline"])):
		errors.append("%s: unknown bloodline '%s'" % [where, effects["bloodline"]])
	if effects.has("breakthrough_realm") and data.realm_index_of(String(effects["breakthrough_realm"])) < 0:
		errors.append("%s: unknown realm '%s'" % [where, effects["breakthrough_realm"]])
	for sect_id: Variant in effects.get("reputation", {}):
		if not data.sects.has(String(sect_id)):
			errors.append("%s: unknown sect '%s' in reputation" % [where, sect_id])
	var attribute_ids: Array[String] = []
	for attr: Dictionary in data.attributes:
		attribute_ids.append(String(attr.get("id", "")))
	for attr_id: Variant in effects.get("attributes", {}):
		if not attribute_ids.has(String(attr_id)):
			errors.append("%s: unknown attribute '%s'" % [where, attr_id])
	if effects.has("practice_days"):
		var days: Variant = effects["practice_days"]
		if not (days is int or (days is float and days == floorf(days))) or int(days) < 1 or int(days) > 30:
			errors.append("%s: practice_days must be an int 1..30" % where)
	if effects.has("profession_xp"):
		var xp_block: Variant = effects["profession_xp"]
		if not xp_block is Dictionary:
			errors.append("%s: profession_xp must be an int 1..500" % where)
		else:
			for prof_id: Variant in xp_block:
				if not data.professions.has(String(prof_id)):
					errors.append("%s: unknown profession '%s' in profession_xp" % [where, prof_id])
				var amount: Variant = xp_block[prof_id]
				if not (amount is int or (amount is float and amount == floorf(amount))) or int(amount) < 1 or int(amount) > 500:
					errors.append("%s: profession_xp must be an int 1..500" % where)
	if effects.has("renown"):
		var renown: Variant = effects["renown"]
		if not (renown is int or (renown is float and renown == floorf(renown))) or int(renown) < 1 or int(renown) > 50:
			errors.append("%s: renown must be an int 1..50" % where)
	if effects.has("contribution"):
		var contribution: Variant = effects["contribution"]
		if not (contribution is int or (contribution is float and contribution == floorf(contribution))) or int(contribution) < 1 or int(contribution) > 500:
			errors.append("%s: contribution must be an int 1..500" % where)
	if effects.has("contribution_sect"):
		if not effects.has("contribution"):
			errors.append("%s: contribution_sect needs contribution" % where)
		if not data.sects.has(String(effects["contribution_sect"])):
			errors.append("%s: unknown sect '%s' in contribution_sect" % [where, effects["contribution_sect"]])
	if effects.has("flag_days"):
		var days: Variant = effects["flag_days"]
		if not (days is int or (days is float and days == floorf(days))) or int(days) < 1 or not effects.has("set_flag"):
			errors.append("%s: flag_days must be an int >= 1 and needs set_flag" % where)
	for key in ["set_flag", "clear_flag"]:
		if not effects.has(key):
			continue
		var value: Variant = effects[key]
		var names: Array = value if value is Array else [value]
		var ok := not names.is_empty()
		for flag: Variant in names:
			if not (flag is String) or String(flag) == "":
				ok = false
		if not ok:
			errors.append("%s: %s must be a non-empty String or an Array of non-empty Strings" % [where, key])
	return errors


static func _has_healable(c: CharacterData, injury_id: String) -> bool:
	return c.injuries.has(injury_id) or (injury_id == "all" and Injuries.has_any(c))
