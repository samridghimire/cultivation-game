class_name Children
extends RefCounted
## Children and inheritance (FAM-003), tuned by data/family.json "children".
## Married couples try for a child; on conception the carrying partner (the
## `carrier_gender` one) tracks the pregnancy on their own CharacterData, so
## several spouses can be pregnant at once. At birth a new NPC is created whose
## spiritual roots and attributes mix both parents' with random variation
## (rarely a genius). Children cannot cultivate before `cultivation_start_age`.


static func rules(data: GameData) -> Dictionary:
	return data.family.get("children", {})


static func is_pregnant(c: CharacterData) -> bool:
	return not c.pregnancy.is_empty()


## Of a couple, the partner who would carry the child (null if neither can).
static func carrier_of(a: CharacterData, b: CharacterData, data: GameData) -> CharacterData:
	var gender := String(rules(data).get("carrier_gender", ""))
	if a.gender == gender and b.gender != gender:
		return a
	if b.gender == gender and a.gender != gender:
		return b
	return null


static func cultivation_start_age(data: GameData) -> int:
	return int(rules(data).get("cultivation_start_age", 6))


## Ids of `c`'s children, grandchildren and so on (looked up in `people`).
static func descendants(c: CharacterData, people: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var queue: Array[String] = c.children.duplicate()
	while not queue.is_empty():
		var id: String = queue.pop_front()
		if out.has(id):
			continue
		out.append(id)
		var descendant: CharacterData = people.get(id)
		if descendant != null:
			queue.append_array(descendant.children)
	return out


## SIM-352: ids of `c`'s grandchildren (children of own children found in `people`).
static func grandchild_ids(c: CharacterData, people: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id in c.children:
		var kid: CharacterData = people.get(id)
		if kid != null:
			for gid in kid.children:
				if not out.has(gid):
					out.append(gid)
	return out


## SIM-352: own children first, then grandchildren.
static func kin_ids(c: CharacterData, people: Dictionary) -> Array[String]:
	var out: Array[String] = c.children.duplicate()
	out.append_array(grandchild_ids(c, people))
	return out


## SIM-352: true when `id` is a child of one of `c`'s children (and not itself an own child).
static func is_grandchild(c: CharacterData, id: String, people: Dictionary) -> bool:
	if people.is_empty() or c.children.has(id):
		return false
	return grandchild_ids(c, people).has(id)


## SIM-352: "Your grandchild " for a grandchild, else "" (post wording prefix).
static func kin_prefix(c: CharacterData, id: String) -> String:
	return "" if c.children.has(id) else "Your grandchild "


## Whether `c` is old enough to start cultivating.
static func can_cultivate_yet(c: CharacterData, data: GameData) -> bool:
	return c.age_years() >= cultivation_start_age(data)


## Why `c` and `spouse` cannot try for a child now, or "" if they can.
static func check_conception(c: CharacterData, spouse: CharacterData, data: GameData) -> String:
	if spouse == null or not spouse.alive:
		return "There is no one to start a family with."
	if not Family.is_married_to(c, spouse):
		return "Only married couples may try for a child."
	var carrier := carrier_of(c, spouse, data)
	if carrier == null:
		return "You and %s cannot have a child together. Perhaps adopt." % spouse.name
	if is_pregnant(carrier):
		return "%s already with child." % _subject(c, carrier)
	if carrier.age_years() > int(rules(data).get("max_mortal_carrier_age", 999)) and carrier.realm_index == 0:
		return "%s past the age of bearing children." % _subject(c, carrier)
	return ""


## Spend `conception_days` trying for a child. Returns {ok, reason, conceived, days}.
## On conception the carrier's pregnancy starts.
static func try_conceive(c: CharacterData, spouse: CharacterData, data: GameData, rng: RandomNumberGenerator) -> Dictionary:
	var reason := check_conception(c, spouse, data)
	if reason != "":
		return {"ok": false, "reason": reason, "conceived": false, "days": 0}
	var conceived := rng.randf() < float(rules(data).get("conception_chance", 0.0))
	if conceived:
		var carrier := carrier_of(c, spouse, data)
		var partner := spouse if carrier == c else c
		carrier.pregnancy = {"partner": partner.id, "days_left": int(rules(data).get("pregnancy_days", 300))}
	return {"ok": true, "reason": "", "conceived": conceived, "days": int(rules(data).get("conception_days", 30))}


## Advances `c`'s pregnancy by `days`. Returns true when the child is due.
static func advance_pregnancy(c: CharacterData, days: int) -> bool:
	if not is_pregnant(c):
		return false
	c.pregnancy["days_left"] = int(c.pregnancy.get("days_left", 0)) - days
	return int(c.pregnancy["days_left"]) <= 0


## Spiritual roots for a child of `mother` and `father`. Usually the child takes
## as many elements as one parent (randomly chosen) has, drawn from the
## parents' elements with purities near theirs; mutation_chance shifts the
## count by one and per element can swap in a new element; genius_chance gives
## a single high-purity Heavenly Root regardless of the parents.
static func inherit_roots(mother: CharacterData, father: CharacterData, data: GameData, rng: RandomNumberGenerator) -> Dictionary:
	var r := rules(data)
	var all_elements: Array = data.root_elements.map(func(e): return String(e["id"]))
	var pool: Array = []
	for parent: CharacterData in [mother, father]:
		for element in parent.spiritual_roots:
			if not pool.has(String(element)):
				pool.append(String(element))
	if rng.randf() < float(r.get("genius_chance", 0.0)):
		var source: Array = pool if not pool.is_empty() else all_elements
		var element: String = source[rng.randi_range(0, source.size() - 1)]
		return {element: rng.randi_range(int(r.get("genius_purity_min", 80)), data.root_purity_max)}
	var count := (mother if rng.randf() < 0.5 else father).spiritual_roots.size()
	var mutation := float(r.get("mutation_chance", 0.0))
	if rng.randf() < mutation:
		count += 1 if rng.randf() < 0.5 else -1
	count = clampi(count, 0, all_elements.size())
	_shuffle(pool, rng)
	var picked: Array = []
	for element in pool:
		if picked.size() >= count:
			break
		if rng.randf() < mutation:
			continue  # this parent element is lost; a new one may take its place
		picked.append(element)
	var others := all_elements.filter(func(e): return not picked.has(e))
	_shuffle(others, rng)
	while picked.size() < count and not others.is_empty():
		picked.append(others.pop_back())
	var variance := int(r.get("purity_variance", 0))
	var roots := {}
	for element in picked:
		var purity := _parent_purity(mother, father, element, data, rng) + rng.randi_range(-variance, variance)
		roots[element] = clampi(purity, data.root_purity_min, data.root_purity_max)
	return roots


## Attributes for a child: the parents' average plus or minus attribute_variance,
## clamped to data/attributes.json roll_min..roll_max widened by the variance.
static func inherit_attributes(mother: CharacterData, father: CharacterData, data: GameData, rng: RandomNumberGenerator) -> Dictionary:
	var variance := int(rules(data).get("attribute_variance", 0))
	var out := {}
	for attr in data.attributes:
		var attr_id := String(attr["id"])
		var average := roundi((mother.attribute(attr_id) + father.attribute(attr_id)) / 2.0)
		out[attr_id] = clampi(average + rng.randi_range(-variance, variance), maxi(1, int(attr["roll_min"]) - variance), int(attr["roll_max"]) + variance)
	return out


## The pregnant `mother` gives birth to `father`'s child: a new NPC in `npcs`
## (age 0, the father's surname unless he has none, inherited roots and
## attributes) linked to both parents. `birth_rank` records the mother's
## spousal rank, for heir priority. Clears the pregnancy and returns the child.
static func give_birth(mother: CharacterData, father: CharacterData, npcs: Dictionary, data: GameData, rng: RandomNumberGenerator, region: String) -> CharacterData:
	var surname := father.surname if father.surname != "" else mother.surname
	var child := Npcs.spawn(npcs, data, rng, {
		"surname": surname,
		"age_years": 0,
		"region": region,
		"roots": inherit_roots(mother, father, data, rng),
		"attributes": inherit_attributes(mother, father, data, rng),
		"alignment": 0,
		"cultivates": true,
	})
	child.age_days = 0
	child.parents = [mother.id, father.id]
	child.birth_rank = String(mother.spouse_ranks.get(father.id, ""))
	for parent: CharacterData in [mother, father]:
		if not parent.children.has(child.id):
			parent.children.append(child.id)
	# Rolled last so the roots/attribute rolls stay the same for a given seed.
	child.bloodline = Bloodlines.inherit(mother, father, data, rng)
	mother.pregnancy = {}
	return child


## Display lines for pregnancies in `c`'s family: `c`'s own and each living
## spouse's (looked up in `people`) where `c` is the other parent, e.g.
## "Mei Lin is with your child (3 months to the birth)".
static func describe_pregnancies(c: CharacterData, people: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if is_pregnant(c):
		var partner: CharacterData = people.get(String(c.pregnancy.get("partner", "")))
		var by := " by %s" % partner.name if partner != null else ""
		out.append("You are with child%s (%s)" % [by, _due_in(c)])
	for spouse_id in Family.living_spouses(c, people):
		var spouse: CharacterData = people.get(spouse_id)
		if spouse != null and is_pregnant(spouse) and String(spouse.pregnancy.get("partner", "")) == c.id:
			out.append("%s is with your child (%s)" % [spouse.name, _due_in(spouse)])
	return out


static func _due_in(carrier: CharacterData) -> String:
	var days := int(carrier.pregnancy.get("days_left", 0))
	return "due any day" if days <= 0 else "%s to the birth" % Calendar.format_duration(days)


## "You are" when `who` is `c`, else "<name> is".
static func _subject(c: CharacterData, who: CharacterData) -> String:
	return "You are" if who == c else who.name + " is"


static func _parent_purity(mother: CharacterData, father: CharacterData, element: String, data: GameData, rng: RandomNumberGenerator) -> int:
	var values: Array[int] = []
	for parent: CharacterData in [mother, father]:
		if parent.spiritual_roots.has(element):
			values.append(int(parent.spiritual_roots[element]))
	if values.is_empty():
		return rng.randi_range(data.root_purity_min, data.root_purity_max)
	var total := 0
	for v in values:
		total += v
	return roundi(float(total) / values.size())


## Fisher-Yates with our own rng so births are reproducible from a seed.
static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = a[i]
		a[i] = a[j]
		a[j] = tmp


## Load errors for data/family.json "children" (optional block).
static func validate(data: GameData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var r := rules(data)
	if r.is_empty():
		return errors
	if not Names.is_gender(data, String(r.get("carrier_gender", ""))):
		errors.append("family.json children.carrier_gender must be a names.json gender")
	if int(r.get("pregnancy_days", 0)) < 1 or int(r.get("conception_days", 0)) < 1:
		errors.append("family.json children needs pregnancy_days >= 1 and conception_days >= 1")
	for key in ["conception_chance", "mutation_chance", "genius_chance"]:
		var chance := float(r.get(key, 0.0))
		if chance < 0.0 or chance > 1.0:
			errors.append("family.json children.%s must be within 0..1" % key)
	if int(r.get("purity_variance", 0)) < 0 or int(r.get("attribute_variance", 0)) < 0 or int(r.get("cultivation_start_age", 0)) < 0:
		errors.append("family.json children variances and cultivation_start_age must be >= 0")
	var coming := int(data.family.get("coming_of_age", 16))  # SIM-331
	if coming < 1 or coming > 60:
		errors.append("family.json coming_of_age must be within 1..60")
	var letters = data.family.get("sect_child_letters", [])  # SIM-340
	if not (letters is Array) or letters.is_empty():
		errors.append("family.json sect_child_letters must be a non-empty list of lines")
	else:
		for line in letters:
			if not (line is String) or not String(line).contains("{child}"):
				errors.append("family.json sect_child_letters lines must be strings with a {child} placeholder")
	var gift = data.family.get("sect_child_gift", {})  # SIM-350
	if not gift.is_empty():
		var gst = gift.get("stones", [])
		if not (gst is Array) or gst.size() != 2 or int(gst[0]) < 0 or int(gst[1]) < int(gst[0]):
			errors.append("family.json sect_child_gift stones must be [min, max] with 0 <= min <= max")
		if int(gift.get("min_rank", 2)) < 1:
			errors.append("family.json sect_child_gift min_rank must be >= 1")
		var gchance := float(gift.get("item_chance", 0))
		if gchance < 0.0 or gchance > 1.0:
			errors.append("family.json sect_child_gift item_chance must be within 0..1")
		var by_sect: Dictionary = gift.get("items_by_sect", {})
		for sect_id in by_sect:
			if not data.sects.has(sect_id):
				errors.append("family.json sect_child_gift names unknown sect %s" % sect_id)
			for item_id in by_sect[sect_id]:
				if not data.items.has(item_id):
					errors.append("family.json sect_child_gift names unknown item %s" % item_id)
	var help = data.family.get("adult_child_help", {})  # SIM-346
	if not help.is_empty():
		var st = help.get("stones", [])
		if not (st is Array) or st.size() != 2 or int(st[0]) < 0 or int(st[1]) < int(st[0]):
			errors.append("family.json adult_child_help stones must be [min, max] with 0 <= min <= max")
		var chance := float(help.get("item_chance", 0))
		if chance < 0.0 or chance > 1.0:
			errors.append("family.json adult_child_help item_chance must be within 0..1")
		var by_prof: Dictionary = help.get("items_by_profession", {})
		for prof_id in by_prof:
			if not data.professions.has(prof_id):
				errors.append("family.json adult_child_help names unknown profession %s" % prof_id)
			for item_id in by_prof[prof_id]:
				if not data.items.has(item_id):
					errors.append("family.json adult_child_help names unknown item %s" % item_id)
	return errors


## SIM-331: the ages (years) at which a child's birthday is marked: cultivation start, teaching, coming of age.
static func milestone_ages(data: GameData) -> Array[int]:
	var ages: Array[int] = [cultivation_start_age(data), int(data.family.get("training", {}).get("teach_min_age", 8)), int(data.family.get("coming_of_age", 16))]
	return ages


const NOTES_KEPT := 10


## SIM-331/SIM-335: remembers a milestone for the journal (world_flags["child_notes"], newest last, 10 kept) as {day, text}.
static func note_milestone(flags: Dictionary, line: String, day: int = -1) -> void:
	var notes: Array = flags.get("child_notes", [])
	notes.append({"day": day, "text": line})
	while notes.size() > NOTES_KEPT:
		notes.pop_front()
	flags["child_notes"] = notes


## SIM-335: the stored notes as {day, text} (newest last); old saves hold plain strings, read as day -1.
static func notes(flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in flags.get("child_notes", []):
		if n is Dictionary:
			out.append({"day": int(n.get("day", -1)), "text": String(n.get("text", ""))})
		else:
			out.append({"day": -1, "text": String(n)})
	return out


## SIM-336: the coming-of-age sentence about a sect: the child's own, or the first sect that would take them.
static func _sect_note(kid: CharacterData, data: GameData) -> String:
	if not kid.is_rogue():
		return " A disciple of the %s." % (data.sects[kid.sect["id"]] as SectDef).name
	var ids: Array = data.sects.keys()
	ids.sort()
	for id: String in ids:
		if Sects.check_join(kid, data, id)["ok"]:
			return " The %s would take them (Family screen [F])." % (data.sects[id] as SectDef).name
	return ""


## SIM-331: lines for the milestone ages the living children of `c` reach when `days` more days pass, once per child and
## age (stamped in `flags` as child_milestone_<id>_<age>). Dead children post nothing.
@warning_ignore("integer_division")
static func milestone_lines(c: CharacterData, people: Dictionary, data: GameData, days: int, flags: Dictionary, today: int = -1) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var teach := int(data.family.get("training", {}).get("teach_min_age", 8))
	for id in kin_ids(c, people):  # SIM-352: grandchildren too
		var kid: CharacterData = people.get(id)
		if kid == null or not kid.alive:
			continue
		var pre := kin_prefix(c, id)
		var kname := kid.name if pre == "" else pre + kid.name
		var was_years := kid.age_days / Calendar.DAYS_PER_YEAR
		var now_years := (kid.age_days + days) / Calendar.DAYS_PER_YEAR
		for age in milestone_ages(data):
			var key := "child_milestone_%s_%d" % [id, age]
			if was_years >= age or now_years < age or flags.has(key):
				continue
			flags[key] = true
			var offset := age * Calendar.DAYS_PER_YEAR - kid.age_days  # days after the step starts
			var on_day := -1 if today < 0 else today + offset
			var is_today := today < 0 or offset >= days  # the birthday is the step's last (current) day
			var text: String
			if age == cultivation_start_age(data):
				text = "%s turns %d%s: old enough to start cultivating (Family screen [F])." % [kname, age, " today" if is_today else ""]
			elif age == teach:
				text = "%s turns %d: old enough to be taught a technique." % [kname, age]
			else:
				text = "%s turns %d and comes of age." % [kname, age]
				text += _sect_note(kid, data)
			out.append({"day": on_day, "text": text})
	return out


## SIM-340: remembers the day `child` joined a sect and the rank/realm they held, so letters can name what changed.
static func record_sect_join(flags: Dictionary, child: CharacterData, today: int) -> void:
	flags["sect_join_%s" % child.id] = today
	flags["sect_letter_%s" % child.id] = {"n": 0, "rank": int(child.sect.get("rank", 0)), "realm": child.realm_index}


## SIM-340: one letter per year since the join day for each living child still in a sect. Names the rank and realm, and
## what was gained since the last letter. Returns [{day, text}]; stamps the state in `flags`. Dead or sect-less children send nothing.
static func sect_letters(c: CharacterData, people: Dictionary, data: GameData, flags: Dictionary, today: int, rng: RandomNumberGenerator = null) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var lines: Array = data.family.get("sect_child_letters", [])
	for id in kin_ids(c, people):  # SIM-357: grandchildren too
		var kid: CharacterData = people.get(id)
		if kid == null or not kid.alive or kid.is_rogue() or not data.sects.has(String(kid.sect["id"])):
			continue
		var joined := int(flags.get("sect_join_%s" % id, -1))
		if joined < 0:  # joined before SIM-340 (older save): start counting from today
			record_sect_join(flags, kid, today)
			continue
		if lines.is_empty():
			continue
		var state: Dictionary = flags.get("sect_letter_%s" % id, {"n": 0, "rank": int(kid.sect["rank"]), "realm": kid.realm_index})
		var years := (today - joined) / Calendar.DAYS_PER_YEAR
		if years <= int(state["n"]):
			continue
		var sect: SectDef = data.sects[kid.sect["id"]]
		var rank := int(kid.sect["rank"])
		var text := "%s%s writes from the %s: now %s, %s." % [kin_prefix(c, id), kid.name, sect.name, sect.rank_name(rank), data.realms[kid.realm_index].name]
		var gains: Array[String] = []
		if rank > int(state["rank"]):
			gains.append("passed the trial to become %s" % Text.a(sect.rank_name(rank)))
		if kid.realm_index > int(state["realm"]):
			gains.append("broke through to %s" % data.realms[kid.realm_index].name)
		if not gains.is_empty():
			var gained := Text.join_and(gains)
			text += " " + gained.substr(0, 1).to_upper() + gained.substr(1) + "."
		text += " " + String(lines[(years + absi(String(id).hash())) % lines.size()]).replace("{child}", kid.name)
		state["n"] = years
		state["rank"] = rank
		state["realm"] = kid.realm_index
		flags["sect_letter_%s" % id] = state
		var gift := sect_child_gift(kid, sect, data, rng)  # SIM-350
		if int(gift["stones"]) > 0:
			text += " With it: %d spirit stones%s." % [int(gift["stones"]), " (and %s)" % Text.a(data.items[gift["item"]].name) if String(gift["item"]) != "" else ""]
		out.append({"day": today, "text": text, "stones": int(gift["stones"]), "item": String(gift["item"])})
	return out


## SIM-350: the gift a sect child sends with a yearly letter: {stones, item}. Nothing unless family.json `sect_child_gift`
## exists, `rng` is given and the child is at sect rank >= min_rank or at Foundation Establishment or above.
static func sect_child_gift(kid: CharacterData, sect: SectDef, data: GameData, rng: RandomNumberGenerator) -> Dictionary:
	var none := {"stones": 0, "item": ""}
	var rules: Dictionary = data.family.get("sect_child_gift", {})
	if rules.is_empty() or rng == null:
		return none
	var foundation := -1
	for i in data.realms.size():
		if data.realms[i].id == "foundation_establishment":
			foundation = i
	if int(kid.sect["rank"]) < int(rules.get("min_rank", 2)) and not (foundation >= 0 and kid.realm_index >= foundation):
		return none
	var range_: Array = rules["stones"]
	var stones := rng.randi_range(int(range_[0]), int(range_[1]))
	var item := ""
	var pool: Array = rules.get("items_by_sect", {}).get(String(sect.id), [])
	if not pool.is_empty() and rng.randf() < float(rules.get("item_chance", 0)):
		item = String(pool[rng.randi_range(0, pool.size() - 1)])
	return {"stones": stones, "item": item}


## SIM-346: the profession a grown child works at ("" if none): the assigned apprenticeship, else the one with most xp.
static func work_profession(kid: CharacterData, data: GameData) -> String:
	var assigned := String(kid.training.get("profession", ""))
	if assigned != "" and data.professions.has(assigned):
		return assigned
	var best := ""
	var best_xp := 0.0
	for prof_id in kid.professions:
		var xp := float(kid.professions[prof_id].get("xp", 0)) + float(kid.professions[prof_id].get("rank", 0)) * 1000.0
		if data.professions.has(prof_id) and xp > best_xp:
			best = prof_id
			best_xp = xp
	return best


## SIM-346: once a month each grown own child who works a profession, is not in a sect, lives where the family home stands
## (the region of a living spouse with a house; else `region`, the player's own) and holds favor >= 0 brings home
## a few spirit stones, sometimes an item. Returns [{child_id, stones, item, text}] (not yet paid; the caller adds them) and
## stamps the month in `flags`. `favor` is the player's npc_favor.
static func adult_help(c: CharacterData, people: Dictionary, data: GameData, rng: RandomNumberGenerator, flags: Dictionary, today: int, favor: Dictionary = {}, region: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rules: Dictionary = data.family.get("adult_child_help", {})
	if rules.is_empty():
		return out
	var month := today / Calendar.DAYS_PER_MONTH
	var homes: Array[String] = []
	for sid in c.spouses:  # the family home stands where a living spouse lives
		var spouse: CharacterData = people.get(sid)
		var r := Npcs.region_of(spouse, data) if spouse != null and spouse.alive else ""
		if r != "" and data.regions.get(r, {}).has("family_home") and not homes.has(r):
			homes.append(r)
	for id in kin_ids(c, people):  # SIM-352: grandchildren too
		var kid: CharacterData = people.get(id)
		if kid == null or not kid.alive or not kid.is_rogue() or kid.age_years() < int(data.family.get("coming_of_age", 16)):
			continue
		if int(favor.get(id, 0)) < 0 or int(flags.get("adult_help_%s" % id, -1)) >= month:
			continue
		var prof_id := work_profession(kid, data)
		if prof_id == "":
			continue
		var kid_region := Npcs.region_of(kid, data)
		if not (homes.has(kid_region) if not homes.is_empty() else kid_region == region):
			continue
		flags["adult_help_%s" % id] = month
		var stones_range: Array = rules["stones"]
		var stones := rng.randi_range(int(stones_range[0]), int(stones_range[1]))
		var item := ""
		var pool: Array = rules.get("items_by_profession", {}).get(prof_id, [])
		if not pool.is_empty() and rng.randf() < float(rules.get("item_chance", 0)):
			item = String(pool[rng.randi_range(0, pool.size() - 1)])
		var text := "%s%s brings home %d spirit stones from the %s work" % [kin_prefix(c, id), kid.name, stones, data.professions[prof_id].name.to_lower()]
		if item != "":
			text += ", and a %s" % data.items[item].name
		out.append({"child_id": id, "stones": stones, "item": item, "text": text + "."})
	return out
