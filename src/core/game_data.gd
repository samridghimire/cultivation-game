class_name GameData
extends RefCounted
## All static game definitions, loaded from res://data/*.json.
## Gameplay code reads content from here and never hardcodes it, so new realms,
## sects, professions, items and deeds can be added by editing JSON only.

const DEFAULT_DIR := "res://data"

var realms: Array[RealmDef] = []
## realms.json heart_demon: {max_alignment, hp_fraction} (see Tribulation); {} = none.
var heart_demon: Dictionary = {}
## realms.json ascension (END-001): the final trial, see Tribulation.ascension_def; {} = none.
var ascension: Dictionary = {}
## realms.json tribulation_shield_scale (TRIB-001d): fraction of a shield talisman's
## combat value that holds against tribulation lightning.
var tribulation_shield_scale := 1.0
## realms.json failure_bonus / failure_bonus_max (FOUND-003): each failed breakthrough
## adds failure_bonus to the next attempt, up to failure_bonus_max.
var failure_bonus := 0.03
var failure_bonus_max := 0.09
var attributes: Array[Dictionary] = []
var root_elements: Array[Dictionary] = []
var root_grades: Array[Dictionary] = []
var root_purity_min := 20
var root_purity_max := 100
var alignment_min := -1000
var alignment_max := 1000
var alignment_tiers: Array[Dictionary] = []
var profession_rank_names: PackedStringArray = []
var professions: Dictionary = {}  # id -> ProfessionDef
var sects: Dictionary = {}  # id -> SectDef
## sects.json top-level "factions" rules (SectFactions, LW-002).
var sect_factions: Dictionary = {}
var lecture_mate: Dictionary = {}  ## SECT-054: sects.json lecture_mate {favor, line}
## SECT-046: examiner power lowered per lost promotion trial, and its cap.
var trial_lesson_per_loss := 0.06
var trial_lesson_max := 0.18
## sects.json top-level "reputation" rules (Reputation system).
var sect_reputation: Dictionary = {}
var items: Dictionary = {}  # id -> Dictionary
var gives_index: Dictionary = {}  # PERF-045: Items._gives_index (reward source -> item ids it gives)
var source_cache: Dictionary = {}  # PERF-006: item id -> Items._scan_sources lines (the content never changes after load)
var recipe_scrolls: Dictionary = {}  # recipe id -> first item id (data order) that teaches it
## items.json "restricted_tags": only merchants that stock these tags explicitly sell such items.
var restricted_item_tags: PackedStringArray = []
var deeds: Dictionary = {}  # id -> Dictionary
var regions: Dictionary = {}  # id -> Dictionary
var start_region := ""
var renown: Dictionary = {}  # regions.json "renown" block (Renown); {} = none
var travel_speed: Array = []  # TRAV-007: regions.json "travel_speed" (empty = everyone walks)
var weather_persist: float = Weather.DEFAULT_PERSIST  # WEATHER-001: regions.json "weather_persist"
var merchants: Dictionary = {}  # MARKET-011: items.json "merchants"
var seasonal_prices: Dictionary = {}  # MARKET-001: items.json "seasonal_prices"
var fishing_rules: Dictionary = {}  # FISH-006: regions.json "fishing"
var fishing_weather: Dictionary = {}  # FISH-001: regions.json "fishing_weather"
var herb_lore: Dictionary = {}  # GATHER-001: regions.json "herb_lore" (HerbLore); {} = none
var weather_effects: Dictionary = {}  # WEATHER-002: regions.json "weather_effects"
## ENC-014: encounters.json `figure` values (what the encounter strip draws).
const NAMED_NPC_MIN_YEARS_LEFT := 15  # SIM-377: a named person starts with at least this many years of lifespan left
const MAX_SCENE_PROPS := 4
const ENCOUNTER_SKIES: Array[String] = ["day", "dusk", "night", "moonlit", "starless", "storm"]  # WU-863: encounters.json scene_sky
const DRAWN_SCENE_PROPS: Array[String] = ["cart_tipped", "campfire"]  # GFX-569 campfire; GFX-566: scene_props ids drawn in code, not from a sprite  # GFX-561: encounters.json scene_props
const ENCOUNTER_FIGURES: Array = ["none", "beast", "robed", "villager", "child", "elder", "spirit", "treasure", "corpse"]
## GFX-106: valid items.json `icon` values (ItemIcon must have a glyph and body colour for each; a unit test checks).
const ITEM_ICON_KINDS: PackedStringArray = ["pill", "herb", "ore", "beast_material", "spirit_stone", "weapon", "armor", "accessory", "talisman", "manual", "scroll", "fish", "pouch", "food", "drink", "lantern", "incense", "charm", "kite", "thread", "trophy", "meat", "grain"]
var road: Dictionary = {}  # TRAV-006: regions.json "road" (empty = no road encounters)
var encounters: Dictionary = {}  # id -> Dictionary
## True for an int or a whole-number float (JSON numbers load as floats).
static func _is_whole(v: Variant) -> bool:
	return (typeof(v) == TYPE_INT) or (typeof(v) == TYPE_FLOAT and float(v) == floorf(float(v)))


var encounter_rest_days: int = 0  # encounters.json rest_days (ENC-010)
var encounter_sense_below_chance: float = 0.2  # encounters.json sense_below_chance (ENC-009)
## Bounties by id and the file's top-level numbers (data/bounties.json, Bounties).
var bounties: Dictionary = {}
## data/rumors.json (RUMOR-001): merchant gossip by id, and the file's `max_per_visit`.
var rumors: Dictionary = {}
var rumor_rules: Dictionary = {"max_per_visit": 2}
var bounty_config: Dictionary = {"hunt_chance": 0.3, "max_active": 1, "offers": 3}
var scenes: Array = []  # data/npcs.json "scenes" (FOLK-013)
var errands: Array = []  # data/npcs.json "errands" (journal reminders, GUIDE-003)
var npcs: Dictionary = {}  # id -> Dictionary (definitions; live NPCs are in GameState.npcs)
var names: Dictionary = {}  # data/names.json: {"surnames": [...], "given_names": {gender: [...]}}
var dialogues: Dictionary = {}  # id -> Dictionary, one per data/dialogue/*.json
var techniques: Dictionary = {}  # id -> TechniqueDef
## data/dao.json tunables (see Dao) and its insights by id.
var dao: Dictionary = {}
var dao_insights: Dictionary = {}  # id -> Dictionary
var technique_affinity_bonus := 0.5
var technique_mismatch_penalty := 0.5
## Cultivation methods (techniques.json): the method everyone uses until they set
## another, days it takes to switch, and the qi rate of a method past its max_realm.
var starter_method := ""
var method_switch_days := 7
var method_over_cap_rate := 1.0
var enemies: Dictionary = {}  # id -> Dictionary
var enemy_technique_level := 3
## Per realm index: flat {attack, defense, max_hp, speed} bonuses every enemy of
## that realm gets on top of realm power (scaled like technique bonuses). The
## last entry applies to higher realms. Stands in for the techniques and gear
## a same-realm player has (QA-007d).
var enemy_realm_training: Array = []
## Each side's attack in a fight is multiplied by a random form in
## [1 - spread, 1 + spread], so close fights are not foregone conclusions.
var combat_form_spread := 0.0
## SIM-396: fight tactics from enemies.json (id -> {name, attack, defense, speed, blurb, log_phrase}); steady is always there.
var combat_tactics: Dictionary = {"steady": {"name": "Steady", "attack": 1.0, "defense": 1.0, "speed": 1.0, "blurb": "", "log_phrase": ""}}
## SIM-398: foe styles from enemies.json (id -> {attack, defense, speed, hp multipliers, counter tactic id}).
var combat_styles: Dictionary = {}
## NPCFOE-001 (enemies.json person_foes): generated/named people fight stronger.
var person_foe_power_mult := 1.0
var person_foe_style_by_element: Dictionary = {}  # SIM-409
var person_foe_stage_floor := 0
## Fraction of spirit stones lost when beaten by a non-lethal enemy.
var defeat_stone_loss := 0.2
var injuries: Dictionary = {}  # id -> Dictionary
## Source name (e.g. "combat_defeat") -> {"chance": float, "table": [{"id", "weight"}]}.
var injury_sources: Dictionary = {}
var injury_fortune_step := 0.02
## Doctor tunables (see Medicine).
var medicine: Dictionary = {}
## Creation Artifact tunables (data/artifact.json, see CreationArtifact).
var artifact: Dictionary = {}
var family: Dictionary = {}  # data/family.json (Family system)
var bloodlines: Dictionary = {}  # id -> Dictionary (data/bloodlines.json)
var beasts: Dictionary = {}  # id -> Dictionary (data/beasts.json)
## data/beasts.json top-level rules (max_companions, tame, rank_scale, outgrown_scale).
var beast_rules: Dictionary = {}
## data/bloodlines.json top-level rules (inherit chances).
var bloodline_rules: Dictionary = {}
## Grudge/gratitude rules (data/karma.json, Karma). "acts" is keyed by id after loading.
var karma: Dictionary = {}
## data/clan_buildings.json (ClanEstate): top-level rules plus "buildings".
var clan_estate: Dictionary = {}
var clan_buildings: Dictionary = {}  # id -> Dictionary (data/clan_buildings.json)
var npc_clans: Dictionary = {}  # id -> Dictionary (data/clans.json, NpcClans)
var clan_relations: Dictionary = {}  # data/clans.json "relations" (FAM-009b)
## Anchor id -> {"region": String, "name": String}, from places with an anchor_id.
var anchors: Dictionary = {}
## Claimable cave abodes: abode id -> regions.json abode def plus "region" (Abodes).
var abodes: Dictionary = {}
var recipes: Dictionary = {}  # id -> Dictionary (data/recipes.json)
## recipes.json home_meals (FISH-002): cooked at a workshop or the Family Home by anyone, see Cooking.
var home_meals: Array = []
## data/season_tasks.json (SEASON-005), see SeasonTasks.
var season_tasks: Dictionary = {}
## data/almanac.json (CAL-010), see Almanac.
var almanac: Dictionary = {}
var material_value_cache: Dictionary = {}  # item id -> float, filled lazily by Items.material_value
## Alchemy tunables (see Alchemy).
var alchemy: Dictionary = {}
## recipes.json commissions block (PROF-001, Commissions); empty = none.
var commissions: Dictionary = {}
var sect_mission_loss_cooldown_days: int = 0  # data/sect_missions.json loss_cooldown_days (MISS-001)
var sect_missions: Dictionary = {}  # id -> Dictionary (data/sect_missions.json)
## Help screen pages, in order: [{id, title, body: [paragraph]}] (data/help.json).
var help_pages: Array = []
## Help page groups in display order: [{id, title}] (data/help.json); empty when the file has none.
var help_groups: Array = []
## Input action id -> display name for the help screen's Controls page.
var help_action_names: Dictionary = {}
## Milestones in file order (data/milestones.json, Milestones).
var milestones: Array = []
var secret_realms: Dictionary = {}  # id -> Dictionary (data/secret_realms.json, SecretRealms)
## data/secret_realms.json "rivals" rules (W-005f).
var secret_realm_rivals: Dictionary = {}
var auction_houses: Dictionary = {}  # id -> Dictionary (data/auctions.json, Auctions)
var inheritances: Dictionary = {}  # id -> Dictionary (data/inheritances.json, Inheritances)
## data/body_tempering.json: rules and ordered "stages" (BodyTempering).
var body_tempering: Dictionary = {}
## data/demonic_arts.json: demonic art rules, e.g. "devouring" (Devouring).
var demonic_arts: Dictionary = {}
var world_events: Dictionary = {}  # id -> Dictionary (data/world_events.json, WorldEvents)
## Problems found while loading. Empty when all data files are valid.
var load_errors: PackedStringArray = []


static func load_from_dir(dir: String = DEFAULT_DIR) -> GameData:
	var data := GameData.new()
	data._load(dir)
	return data


## A place's display name without its trailing map hint, for use in sentences:
## "Cloud-Sea Cliff (5x qi)" -> "Cloud-Sea Cliff", "Waterfall Cave (abode)" -> "Waterfall Cave".
static func plain_name(display_name: String) -> String:
	var cut := display_name.rfind(" (")
	return display_name.left(cut) if cut > 0 and display_name.ends_with(")") else display_name


## SIM-377: error text when a data NPC would start with fewer than NAMED_NPC_MIN_YEARS_LEFT years left
## (lifespan as Cultivation.lifespan_years: realm lifespan + constitution - 10). "" when fine or no age.
func npc_lifespan_error(npc: Dictionary) -> String:
	if not npc.has("age_years"):
		return ""
	var idx := realm_index_of(String(npc.get("realm", "mortal")))
	if idx < 0:
		return ""
	var con := int((npc.get("attributes", {}) as Dictionary).get("constitution", 10))
	var left: int = realms[idx].lifespan_years + con - 10 - int(npc["age_years"])
	if left < NAMED_NPC_MIN_YEARS_LEFT:
		return "NPC '%s' aged %d has only %d years of lifespan left (need %d; lower age_years)" % [npc.get("id", "?"), int(npc["age_years"]), left, NAMED_NPC_MIN_YEARS_LEFT]
	return ""


func realm_index_of(realm_id: String) -> int:
	for i in realms.size():
		if realms[i].id == realm_id:
			return i
	return -1


## The first scroll (data order) that teaches `recipe_id`, "" if none.
func scroll_for_recipe(recipe_id: String) -> String:
	return String(recipe_scrolls.get(recipe_id, ""))


func attribute_ids() -> PackedStringArray:
	var ids: PackedStringArray = []
	for a in attributes:
		ids.append(a["id"])
	return ids


func _load(dir: String) -> void:
	var realm_file := _read(dir, "realms.json")
	for r in realm_file.get("realms", []):
		realms.append(RealmDef.from_dict(r))
	heart_demon = realm_file.get("heart_demon", {})
	ascension = realm_file.get("ascension", {})
	tribulation_shield_scale = float(realm_file.get("tribulation_shield_scale", 1.0))
	failure_bonus = float(realm_file.get("failure_bonus", 0.03))
	failure_bonus_max = float(realm_file.get("failure_bonus_max", 0.09))

	attributes.assign(_read(dir, "attributes.json").get("attributes", []))

	var roots := _read(dir, "spiritual_roots.json")
	root_elements.assign(roots.get("elements", []))
	root_grades.assign(roots.get("grades", []))
	root_purity_min = int(roots.get("purity_min", root_purity_min))
	root_purity_max = int(roots.get("purity_max", root_purity_max))

	var align := _read(dir, "alignment.json")
	alignment_min = int(align.get("min", alignment_min))
	alignment_max = int(align.get("max", alignment_max))
	alignment_tiers.assign(align.get("tiers", []))
	alignment_tiers.sort_custom(func(a, b): return a["min"] < b["min"])

	var prof := _read(dir, "professions.json")
	profession_rank_names = PackedStringArray(prof.get("rank_names", []))
	for p in prof.get("professions", []):
		var def := ProfessionDef.from_dict(p)
		professions[def.id] = def

	var sect_file := _read(dir, "sects.json")
	sect_reputation = sect_file.get("reputation", {})
	sect_factions = sect_file.get("factions", {})
	lecture_mate = sect_file.get("lecture_mate", {})
	var lessons: Dictionary = sect_file.get("trial_lessons", {})
	trial_lesson_per_loss = float(lessons.get("per_loss", 0.06))
	trial_lesson_max = float(lessons.get("max", 0.18))
	for s in sect_file.get("sects", []):
		var def := SectDef.from_dict(s)
		sects[def.id] = def

	var item_file := _read(dir, "items.json")
	restricted_item_tags = PackedStringArray(item_file.get("restricted_tags", []))
	seasonal_prices = item_file.get("seasonal_prices", {})
	Items.validate_seasonal_prices(seasonal_prices, load_errors)
	merchants = item_file.get("merchants", {})
	Items.validate_merchants(merchants, load_errors)
	for item in item_file.get("items", []):
		items[item["id"]] = item
		var taught: String = String(item.get("effects", {}).get("learn_recipe", ""))
		if taught != "" and not recipe_scrolls.has(taught):
			recipe_scrolls[taught] = item["id"]

	var mission_file := _read(dir, "sect_missions.json")
	sect_mission_loss_cooldown_days = int(mission_file.get("loss_cooldown_days", 0))
	for mission in mission_file.get("missions", []):
		sect_missions[mission["id"]] = mission

	for deed in _read(dir, "deeds.json").get("deeds", []):
		deeds[deed["id"]] = deed

	var world := _read(dir, "regions.json")
	start_region = world.get("start_region", "")
	renown = world.get("renown", {})
	road = world.get("road", {})
	weather_persist = float(world.get("weather_persist", Weather.DEFAULT_PERSIST))
	if weather_persist < 0.0 or weather_persist > 1.0:
		load_errors.append("weather_persist must be 0..1")
	weather_effects = world.get("weather_effects", {})
	Weather.validate_effects(weather_effects, load_errors)
	herb_lore = world.get("herb_lore", {})
	HerbLore.validate(herb_lore, load_errors)
	fishing_weather = world.get("fishing_weather", {})
	Weather.validate_fishing(fishing_weather, load_errors)
	fishing_rules = world.get("fishing", {})
	Fishing.validate_rules(fishing_rules, load_errors)
	travel_speed = world.get("travel_speed", [])
	for region in world.get("regions", []):
		regions[region["id"]] = region
		for place: Dictionary in region.get("places", []):
			var anchor_id: String = place.get("anchor_id", "")
			if anchor_id == "":
				continue
			if anchors.has(anchor_id):
				load_errors.append("Duplicate anchor_id '%s'" % anchor_id)
			anchors[anchor_id] = {"region": region["id"], "name": plain_name(String(place.get("display_name", anchor_id)))}
		for abode: Dictionary in region.get("abodes", []):
			if abodes.has(abode.get("id", "")):
				load_errors.append("Duplicate abode id '%s'" % abode.get("id", ""))
			abodes[String(abode.get("id", ""))] = abode.merged({"region": region["id"]})
			var abode_anchor: String = abode.get("anchor_id", "")
			if abode_anchor == "":
				continue
			if anchors.has(abode_anchor):
				load_errors.append("Duplicate anchor_id '%s'" % abode_anchor)
			anchors[abode_anchor] = {"region": region["id"], "name": plain_name(String(abode.get("display_name", abode_anchor)))}

	artifact = _read(dir, "artifact.json")

	var encounter_file := _read(dir, "encounters.json")
	var rest_raw: Variant = encounter_file.get("rest_days", 0)
	if _is_whole(rest_raw) and int(rest_raw) >= 0:
		encounter_rest_days = int(rest_raw)
	else:
		load_errors.append("encounters.json rest_days must be an int >= 0")
	encounter_sense_below_chance = float(encounter_file.get("sense_below_chance", 0.2))
	var sprite_ids: Dictionary = {}  # GFX-561: read lazily for the scene_props check
	for encounter in encounter_file.get("encounters", []):
		encounters[encounter["id"]] = encounter
		if encounter.has("scene") and not (encounter["scene"] is String and (PlaceLooks.EXPLORE_LOOKS.has(String(encounter["scene"])) or PlaceLooks.ENCOUNTER_SCENES.has(String(encounter["scene"])) or encounter["scene"] == PlaceLooks.VILLAGE_SCENE)):
			load_errors.append("encounter %s: scene %s is not one of %s, %s or village" % [encounter["id"], encounter["scene"], PlaceLooks.EXPLORE_LOOKS, PlaceLooks.ENCOUNTER_SCENES])
		if encounter.has("scene_sky") and not ENCOUNTER_SKIES.has(String(encounter["scene_sky"])):
			load_errors.append("encounter %s: scene_sky %s is not one of %s" % [encounter["id"], encounter["scene_sky"], ENCOUNTER_SKIES])
		if encounter.has("scene_props"):
			if sprite_ids.is_empty():
				var sprite_file := _read(dir, "sprites.json")
				sprite_ids = (sprite_file.get("sprites", {}) as Dictionary) if sprite_file.get("sprites") is Dictionary else {}
			var props: Variant = encounter["scene_props"]
			if not (props is Array) or (props as Array).size() > MAX_SCENE_PROPS:
				load_errors.append("encounter %s: scene_props must be a list of at most %d" % [encounter["id"], MAX_SCENE_PROPS])
			else:
				for prop: Variant in props:
					if not (prop is Dictionary) or not (sprite_ids.has(String((prop as Dictionary).get("id", ""))) or String((prop as Dictionary).get("id", "")) in DRAWN_SCENE_PROPS):
						load_errors.append("encounter %s: scene_props entry %s has no known sprite id" % [encounter["id"], prop])
					elif (prop as Dictionary).has("x") and not (float(prop["x"]) >= 0.0 and float(prop["x"]) <= 1.0):
						load_errors.append("encounter %s: scene_props x must be 0-1" % encounter["id"])
		if encounter.has("figure") and not (encounter["figure"] is String and String(encounter["figure"]) in ENCOUNTER_FIGURES):
			load_errors.append("encounter %s: figure %s is not one of %s" % [encounter["id"], encounter["figure"], ENCOUNTER_FIGURES])

	var bounty_file := _read(dir, "bounties.json")
	for key: String in bounty_config:
		if bounty_file.has(key):
			bounty_config[key] = bounty_file[key]
	for bounty in bounty_file.get("bounties", []):
		bounties[String(bounty.get("id", ""))] = bounty

	var rumor_file := _read(dir, "rumors.json")
	rumor_rules["max_per_visit"] = rumor_file.get("max_per_visit", rumor_rules["max_per_visit"])
	_load_rumors(rumor_file)

	var npc_file := _read(dir, "npcs.json")
	for npc in npc_file.get("npcs", []):
		npcs[npc["id"]] = npc
	errands = npc_file.get("errands", [])
	scenes = npc_file.get("scenes", [])

	names = _read(dir, "names.json")
	family = _read(dir, "family.json")
	bloodline_rules = _read(dir, "bloodlines.json")
	for bloodline in bloodline_rules.get("bloodlines", []):
		bloodlines[bloodline["id"]] = bloodline
	karma = _read(dir, "karma.json")
	season_tasks = _read(dir, "season_tasks.json")
	almanac = _read(dir, "almanac.json")
	var karma_acts := {}
	for act in karma.get("acts", []):
		karma_acts[act["id"]] = act
	karma["acts"] = karma_acts
	clan_estate = _read(dir, "clan_buildings.json")
	for building in clan_estate.get("buildings", []):
		clan_buildings[building["id"]] = building
	var clans_file := _read(dir, "clans.json")
	for npc_clan in clans_file.get("clans", []):
		npc_clans[npc_clan["id"]] = npc_clan
	clan_relations = clans_file.get("relations", {})
	beast_rules = _read(dir, "beasts.json")
	for beast in beast_rules.get("beasts", []):
		beasts[beast["id"]] = beast

	var dialogue_dir := dir.path_join("dialogue")
	for file_name in DirAccess.get_files_at(dialogue_dir):
		if file_name.ends_with(".json"):
			var dialogue := _read(dialogue_dir, file_name)
			dialogues[dialogue.get("id", file_name.get_basename())] = dialogue

	var tech := _read(dir, "techniques.json")
	technique_affinity_bonus = float(tech.get("element_affinity_bonus", technique_affinity_bonus))
	technique_mismatch_penalty = float(tech.get("element_mismatch_penalty", technique_mismatch_penalty))
	starter_method = tech.get("starter_method", starter_method)
	method_switch_days = int(tech.get("method_switch_days", method_switch_days))
	method_over_cap_rate = float(tech.get("method_over_cap_rate", method_over_cap_rate))
	for t in tech.get("techniques", []):
		var def := TechniqueDef.from_dict(t)
		techniques[def.id] = def

	dao = _read(dir, "dao.json")
	for insight: Dictionary in dao.get("insights", []):
		dao_insights[insight["id"]] = insight

	var foes := _read(dir, "enemies.json")
	enemy_technique_level = int(foes.get("enemy_technique_level", enemy_technique_level))
	enemy_realm_training = foes.get("realm_training", [])
	combat_form_spread = float(foes.get("form_spread", combat_form_spread))
	if foes.has("tactics"):
		combat_tactics = foes["tactics"]
	combat_styles = foes.get("styles", {})
	var person_foes: Dictionary = foes.get("person_foes", {})
	person_foe_power_mult = float(person_foes.get("power_mult", 1.0))
	person_foe_stage_floor = int(person_foes.get("stage_floor", 0))
	person_foe_style_by_element = person_foes.get("style_by_element", {})
	defeat_stone_loss = float(foes.get("defeat_stone_loss", defeat_stone_loss))
	for enemy in foes.get("enemies", []):
		enemies[enemy["id"]] = enemy

	var hurt := _read(dir, "injuries.json")
	injury_fortune_step = float(hurt.get("fortune_step", injury_fortune_step))
	injury_sources = hurt.get("sources", {})
	medicine = hurt.get("medicine", {})
	for injury in hurt.get("injuries", []):
		injuries[injury["id"]] = injury

	var crafting := _read(dir, "recipes.json")
	alchemy = crafting.get("alchemy", {})
	commissions = crafting.get("commissions", {})
	home_meals = crafting.get("home_meals", [])
	for recipe in crafting.get("recipes", []):
		recipes[recipe["id"]] = recipe

	var help := _read(dir, "help.json")
	help_pages = help.get("pages", [])
	help_groups = help.get("groups", [])
	help_action_names = help.get("action_names", {})

	milestones = _read(dir, "milestones.json").get("milestones", [])

	var secret_file := _read(dir, "secret_realms.json")
	secret_realm_rivals = secret_file.get("rivals", {})
	for secret_realm in secret_file.get("realms", []):
		secret_realms[secret_realm["id"]] = secret_realm
	for auction_house in _read(dir, "auctions.json").get("houses", []):
		auction_houses[auction_house["id"]] = auction_house
	for legacy in _read(dir, "inheritances.json").get("inheritances", []):
		inheritances[legacy["id"]] = legacy
	body_tempering = _read(dir, "body_tempering.json")
	demonic_arts = _read(dir, "demonic_arts.json")
	for world_event in _read(dir, "world_events.json").get("events", []):
		world_events[world_event["id"]] = world_event
	_validate()


func _read(dir: String, file_name: String) -> Dictionary:
	var path := dir.path_join(file_name)
	if not FileAccess.file_exists(path):
		load_errors.append("Missing data file: %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		load_errors.append("Invalid JSON (expected an object): %s" % path)
		return {}
	for key: String in parsed:
		if parsed[key] is Array:
			_check_unique_ids(parsed[key], file_name)
	return parsed


## Reports "duplicate id '<id>' in <file>" for every id that appears twice in `rows`, because id-keyed tables
## would silently let the second row replace the first.
func _check_unique_ids(rows: Array, file: String) -> void:
	var seen := {}
	for row: Variant in rows:
		if not row is Dictionary or not row.has("id"):
			continue
		var id := String(row["id"])
		if seen.has(id):
			load_errors.append("duplicate id '%s' in %s" % [id, file])
		seen[id] = true


## Cross-reference checks so broken content fails loudly in tests.
func _validate() -> void:
	for realm_id: String in secret_realms:
		var od := int(secret_realms[realm_id].get("offset_days", 0))
		if od < 0 or od > 359:
			load_errors.append("secret realm %s: offset_days %d must be 0..359" % [realm_id, od])
	for sid: String in sects:  # SECT-066: trial_power_mult per rank
		for rk: Dictionary in (sects[sid] as SectDef).ranks:
			if rk.has("trial_power_mult"):
				var tpm := float(rk["trial_power_mult"])
				if not rk.has("trial") or tpm < 0.5 or tpm > 1.0:
					load_errors.append("sect '%s' rank '%s' trial_power_mult needs a trial and 0.5-1.0" % [sid, rk.get("name", "?")])
	if trial_lesson_per_loss < 0.0 or trial_lesson_per_loss > trial_lesson_max or trial_lesson_max > 0.5:
		load_errors.append("sects.json trial_lessons needs 0 <= per_loss <= max <= 0.5")
	var mate_line := String(lecture_mate.get("line", ""))
	if int(lecture_mate.get("favor", 0)) < 1 or int(lecture_mate.get("favor", 0)) > 10 or mate_line == "" or mate_line.length() > 160 or not mate_line.contains("{name}"):
		load_errors.append("sects.json lecture_mate needs favor 1..10 and a line (<= 160 chars) with {name}")
	if realms.is_empty():
		load_errors.append("No realms defined")
	if failure_bonus < 0.0 or failure_bonus > failure_bonus_max or failure_bonus_max > 0.5:
		load_errors.append("realms.json needs 0 <= failure_bonus <= failure_bonus_max <= 0.5")
	if not ascension.is_empty():
		var asc_chance := float(ascension.get("chance", 0.0))
		if asc_chance < 0.01 or asc_chance > 0.99:
			load_errors.append("realms.json ascension chance must be 0.01..0.99")
		if String(ascension.get("description", "")).length() > 120:
			load_errors.append("realms.json ascension description must be <= 120 chars")
	for realm in realms:
		if realm.fixed_qi_scale <= 0.0 or realm.fixed_qi_scale > 1.0:
			load_errors.append("Realm '%s': fixed_qi_scale must be > 0 and <= 1" % realm.id)
		if realm.failure_injury_chance > 1.0 or (realm.failure_injury_chance < 0.0 and realm.failure_injury_chance != -1.0):
			load_errors.append("Realm '%s': failure_injury_chance must be 0..1" % realm.id)
		if realm.description.strip_edges() == "":
			load_errors.append("Realm '%s' has no description" % realm.id)
		if realm.short_name.length() > 14:
			load_errors.append("Realm '%s': short_name must be at most 14 characters" % realm.id)
	for deed_id: String in deeds:  # C-380: favor {npc: int}, result <= 140 chars
		var deed: Dictionary = deeds[deed_id]
		for npc_id: String in (deed.get("favor", {}) as Dictionary):
			if not npcs.has(npc_id):
				load_errors.append("Deed '%s': favor names unknown npc '%s'" % [deed_id, npc_id])
		if deed.has("hint"):  # GUIDE-256
			if not deed.has("favor"):
				load_errors.append("Deed '%s': hint only on deeds with favor" % deed_id)
			var hint_len := str(deed["hint"]).length()
			if typeof(deed["hint"]) != TYPE_STRING or hint_len < 1 or hint_len > 40:
				load_errors.append("Deed '%s': hint must be 1..40 characters" % deed_id)
		if String(deed.get("result", "")).length() > 140:
			load_errors.append("Deed '%s': result is over 140 characters" % deed_id)
	load_errors.append_array(Tribulation.validate(self))
	load_errors.append_array(HeartVision.validate(self))
	load_errors.append_array(Dao.validate(self))
	var attr_ids := attribute_ids()
	for def: ProfessionDef in professions.values():
		if not attr_ids.has(def.primary_attribute):
			load_errors.append("Profession '%s' has unknown primary_attribute '%s'" % [def.id, def.primary_attribute])
		if def.icon_item != "" and not items.has(def.icon_item):
			load_errors.append("Profession '%s' has unknown icon_item '%s'" % [def.id, def.icon_item])
	for def: SectDef in sects.values():
		if realm_index_of(def.min_realm) < 0:
			load_errors.append("Sect '%s' has unknown min_realm '%s'" % [def.id, def.min_realm])
		if def.ranks.is_empty():
			load_errors.append("Sect '%s' has no ranks" % def.id)
		if def.short_name.length() > 14:
			load_errors.append("Sect '%s' short_name is longer than 14 chars" % def.id)
		if def.robe_color != "" and not Color.html_is_valid(def.robe_color):
			load_errors.append("Sect '%s' has an invalid robe_color '%s'" % [def.id, def.robe_color])
		if not def.court_drill.is_empty():
			var cnt := int(def.court_drill.get("count", 0))
			if cnt < 2 or cnt > 6:
				load_errors.append("Sect '%s' court_drill.count %d is not 2-6" % [def.id, cnt])
			if not ["sword", "fist", "ledger"].has(String(def.court_drill.get("form", ""))):
				load_errors.append("Sect '%s' has unknown court_drill.form" % def.id)
		if def.home_region != "" and not regions.has(def.home_region):
			load_errors.append("Sect '%s' has unknown home_region '%s'" % [def.id, def.home_region])
		if def.hall_qi_density != 0.0 and (def.hall_qi_density < 1.0 or def.hall_qi_density > 5.0 or def.home_region == ""):
			load_errors.append("Sect '%s' hall_qi_density needs a value 1.0-5.0 and a home_region" % def.id)
		for prof_id in def.favored_professions:
			if not professions.has(prof_id):
				load_errors.append("Sect '%s' favors unknown profession '%s'" % [def.id, prof_id])
	for def: SectDef in sects.values():
		_validate_welcome(def)
	load_errors.append_array(Deeds.validate(self))
	_validate_world()
	_validate_folk_news()
	_validate_friend_aid()
	_validate_friend_invite()
	_validate_home_call()
	_validate_combat()
	_validate_artifact()
	_validate_recipes()
	load_errors.append_array(SeasonTasks.validate(self))
	load_errors.append_array(Almanac.validate(self))
	_validate_help()
	_validate_milestones()
	_validate_bounties()
	_validate_rumors()
	load_errors.append_array(Equipment.validate(self))
	load_errors.append_array(CombatTalismans.validate(self))
	load_errors.append_array(Family.validate(self))
	load_errors.append_array(Abodes.validate(self))
	load_errors.append_array(ArtifactFunctions.validate(self))
	load_errors.append_array(ArtifactWhispers.validate(self))
	load_errors.append_array(Karma.validate(self))
	load_errors.append_array(SecretRealms.validate(self))
	load_errors.append_array(Inheritances.validate(self))
	load_errors.append_array(Children.validate(self))
	load_errors.append_array(NpcFamilies.validate(self))
	load_errors.append_array(Training.validate(self))
	load_errors.append_array(Clans.validate(self))
	load_errors.append_array(ClanEstate.validate(self))
	load_errors.append_array(NpcClans.validate(self))
	load_errors.append_array(FamilyHome.validate(self))
	load_errors.append_array(Trophies.validate(self))
	load_errors.append_array(Bloodlines.validate(self))
	load_errors.append_array(Beasts.validate(self))
	load_errors.append_array(Sects.validate_missions(self))
	load_errors.append_array(Reputation.validate(self))
	load_errors.append_array(Exploration.validate_choices(self))
	load_errors.append_array(Scenery.validate(self))
	load_errors.append_array(Wildlife.validate(self))
	load_errors.append_array(VillageHunt.validate(self))
	load_errors.append_array(Foraging.validate(self))
	load_errors.append_array(Adoption.validate(self))
	load_errors.append_array(Sects.validate_shops(self))
	load_errors.append_array(Sects.validate_ranks(self))
	load_errors.append_array(Sects.validate_lectures(self))
	load_errors.append_array(Sects.validate_outings(self))
	load_errors.append_array(Sects.validate_year_ends(self))  # SECT-058
	load_errors.append_array(Sects.validate_elders(self))  # WU-719
	load_errors.append_array(Sects.validate_contests(self))
	load_errors.append_array(SectFactions.validate(self))
	load_errors.append_array(Auctions.validate(self))
	load_errors.append_array(BodyTempering.validate(self))
	load_errors.append_array(Devouring.validate(self))
	load_errors.append_array(WorldEvents.validate(self))
	load_errors.append_array(FestivalContest.validate(self))
	load_errors.append_array(Rivals.validate(self))
	load_errors.append_array(Folk.validate(self))
	for item: Dictionary in items.values():
		if (item.get("tags", []) as Array).has("untagged"):
			load_errors.append("Item '%s': 'untagged' is a reserved stock tag" % item["id"])
		var festival_problem := Items.festival_problem(self, item)
		if festival_problem != "":
			load_errors.append(festival_problem)
		if item.has("icon") and not (item["icon"] is String and ITEM_ICON_KINDS.has(item["icon"])):
			load_errors.append("Item '%s': icon must be one of %s" % [item["id"], ", ".join(ITEM_ICON_KINDS)])
		if item.has("forage_tint") and not (item["forage_tint"] is String and Color.html_is_valid(item["forage_tint"])):
			load_errors.append("Item '%s': forage_tint must be a hex colour like '#8fb6c8'" % item["id"])
		if item.get("effects", {}).has("buff"):
			for error in Buffs.validate_effect(item["effects"]["buff"]):
				load_errors.append("Item '%s': %s" % [item["id"], error])
		var fx: Dictionary = item.get("effects", {})
		if fx.has("breakthrough_realm"):
			if not fx.has("breakthrough_bonus"):
				load_errors.append("Item '%s': breakthrough_realm needs breakthrough_bonus" % item["id"])
			if realm_index_of(String(fx["breakthrough_realm"])) < 1:
				load_errors.append("Item '%s': unknown breakthrough_realm '%s'" % [item["id"], fx["breakthrough_realm"]])
		if item.has("min_realm"):
			if not item.get("usable", false):
				load_errors.append("Item '%s': min_realm needs a usable item" % item["id"])
			if typeof(item["min_realm"]) != TYPE_STRING or realm_index_of(String(item["min_realm"])) < 0:
				load_errors.append("Item '%s': unknown min_realm '%s'" % [item["id"], item["min_realm"]])
		for key in ["burn_lifespan", "extend_lifespan"]:
			if item.get("effects", {}).has(key) and int(item["effects"][key]) <= 0:
				load_errors.append("Item '%s' needs a positive %s" % [item["id"], key])
	var counts := {}
	for g in root_grades:
		counts[int(g["element_count"])] = true
	for n in range(1, root_elements.size() + 1):
		if not counts.has(n):
			load_errors.append("No spiritual root grade for element_count %d" % n)
	for e in root_elements:
		var d := String(e.get("description", ""))
		if d.strip_edges() == "" or d.length() > 90:
			load_errors.append("Spiritual root element '%s' needs a description of 1-90 chars" % e.get("id", "?"))
	for g in root_grades:
		var b := String(g.get("blurb", ""))
		if b.strip_edges() == "" or b.length() > 90:
			load_errors.append("Spiritual root grade '%s' needs a blurb of 1-90 chars" % g.get("name", "?"))
		var bm := float(g.get("breakthrough_mod", 0.0))
		if bm < -0.3 or bm > 0.3:
			load_errors.append("Spiritual root grade '%s' breakthrough_mod must be within -0.3..0.3" % g.get("name", "?"))


## Load errors for an optional `seasons` list (SEASON-001) on a gather entry or encounter.
func _validate_seasons(entry: Dictionary, label: String) -> void:
	if not entry.has("seasons"):
		return
	var seasons: Variant = entry["seasons"]
	if not (seasons is Array) or (seasons as Array).is_empty():
		load_errors.append("%s has `seasons` that is not a non-empty list" % label)
		return
	for season: Variant in seasons:
		if not (season is String) or not Exploration.SEASON_NAMES.has(season):
			load_errors.append("%s has unknown season '%s'" % [label, season])


func _validate_world() -> void:
	Renown.validate(renown, load_errors)
	if not regions.has(start_region):
		load_errors.append("start_region '%s' is not a region" % start_region)
	if not road.is_empty():
		for key: String in ["chance_per_day", "max_chance"]:
			var v: Variant = road.get(key)
			if not (v is float or v is int) or float(v) < 0.0 or float(v) > 1.0:
				load_errors.append("road.%s must be a number in 0..1" % key)
		var long_days: Variant = road.get("first_long_trip_days", 0)
		if not (long_days is int or (long_days is float and float(long_days) == floorf(long_days))) or int(long_days) < 0:
			load_errors.append("road.first_long_trip_days must be a non-negative int")
		var road_tags: Variant = road.get("encounter_tags")
		if not (road_tags is Array) or (road_tags as Array).is_empty():
			load_errors.append("road.encounter_tags must be a non-empty array")
	var last_speed_realm := -1
	for entry: Variant in travel_speed:
		if not (entry is Dictionary):
			load_errors.append("travel_speed entries must be objects")
			continue
		var speed: Dictionary = entry
		var speed_realm := realm_index_of(String(speed.get("min_realm", "")))
		if speed_realm < 0:
			load_errors.append("travel_speed has unknown min_realm '%s'" % speed.get("min_realm", ""))
		elif speed_realm <= last_speed_realm:
			load_errors.append("travel_speed min_realm must be strictly rising (at '%s')" % speed["min_realm"])
		else:
			last_speed_realm = speed_realm
		var mult: Variant = speed.get("mult")
		if not (mult is float or mult is int) or float(mult) <= 0.0 or float(mult) > 1.0:
			load_errors.append("travel_speed mult must be a number in (0, 1]")
		if String(speed.get("how", "")).strip_edges() == "":
			load_errors.append("travel_speed entries need a non-empty 'how'")
	var place_types := ["meditation", "merchant", "sect_hall", "workshop", "clinic", "orphanage", "deed_giver", "explore", "travel", "gather", "fishing", "field_plot", "secret_realm", "auction", "inheritance", "bounty_board", "shrine", "well", "coop"]
	for region: Dictionary in regions.values():
		for route: Dictionary in region.get("routes", []):
			if not regions.has(route.get("to", "")):
				load_errors.append("Region '%s' has a route to unknown region '%s'" % [region["id"], route.get("to", "")])
			if route.has("min_realm") and realm_index_of(route["min_realm"]) < 0:
				load_errors.append("Region '%s' route has unknown min_realm '%s'" % [region["id"], route["min_realm"]])
		if region.has("qi_flags"):
			var qf: Variant = region["qi_flags"]
			if not qf is Array:
				load_errors.append("Region '%s' qi_flags must be an array" % region["id"])
			else:
				for entry: Variant in qf:
					if not (entry is Dictionary and String(entry.get("flag", "")).strip_edges() != "" and (entry.get("bonus", 0) is float or entry.get("bonus", 0) is int) and float(entry["bonus"]) > 0.0 and float(entry["bonus"]) <= 0.5):
						load_errors.append("Region '%s' qi_flags entries need a flag and a bonus in (0, 0.5]" % region["id"])
		if region.has("quiet_lines"):
			var quiet: Variant = region["quiet_lines"]
			if not (quiet is Array and (quiet as Array).all(func(v): return v is String and (v as String).strip_edges() != "")):
				load_errors.append("Region '%s' quiet_lines must be an array of non-empty strings" % region["id"])
		if region.has("discovery") and not (encounters.has(String(region["discovery"])) and encounters[String(region["discovery"])].get("discovery_only", false)):
			load_errors.append("Region '%s' discovery '%s' must be a discovery_only encounter" % [region["id"], region["discovery"]])
		if region.has("discovery_rumor") and not (region.has("discovery") and region["discovery_rumor"] is String and (region["discovery_rumor"] as String).strip_edges() != ""):
			load_errors.append("Region '%s' discovery_rumor must be a non-empty string and needs a discovery" % region["id"])
		if region.has("folk_role"):
			var fr: Variant = region["folk_role"]
			var roles: Array = fr if fr is Array else [fr]
			var fr_ok: bool = not (fr is Array) or (roles.size() >= 2 and roles.size() <= 4)
			for r: Variant in roles:
				if not (r is String and (r as String).strip_edges() != "" and (r as String).length() <= 14):
					fr_ok = false
			if not fr_ok:
				load_errors.append("Region '%s' folk_role must be a non-empty string of at most 14 characters, or a list of 2-4 of them" % region["id"])
		if region.has("short_name") and not (region["short_name"] is String and (region["short_name"] as String).strip_edges() != "" and (region["short_name"] as String).length() <= 14):
			load_errors.append("Region '%s' short_name must be a non-empty string of at most 14 characters" % region["id"])
		if region.has("first_visit") and not (region["first_visit"] is String and (region["first_visit"] as String).strip_edges() != ""):
			load_errors.append("Region '%s' first_visit must be a non-empty string" % region["id"])
		if region.has("map_pos"):
			var map_pos: Variant = region["map_pos"]
			if not (map_pos is Array and (map_pos as Array).size() == 2 and (map_pos as Array).all(func(v): return (v is float or v is int) and v >= 0.0 and v <= 1.0)):
				load_errors.append("Region '%s' map_pos must be [x, y] with values in 0..1" % region["id"])
		if region.get("map", {}).has("no_snow") and not region["map"]["no_snow"] is bool:
			load_errors.append("Region '%s' map.no_snow must be true or false" % region["id"])
		if region.get("map", {}).has("building_style") and not PlaceLooks.BUILDING_STYLES.has(region["map"]["building_style"]):
			load_errors.append("Region '%s' map.building_style must be one of %s" % [region["id"], PlaceLooks.BUILDING_STYLES])
		if region.get("map", {}).has("ground_style") and not PlaceLooks.GROUND_STYLES.has(region["map"]["ground_style"]):
			load_errors.append("Region '%s' map.ground_style must be one of %s" % [region["id"], PlaceLooks.GROUND_STYLES])
		if region.get("map", {}).has("mist"):
			var mist: Variant = region["map"]["mist"]
			if not ((mist is float or mist is int) and float(mist) >= 0.0 and float(mist) <= 1.0):
				load_errors.append("Region '%s' map.mist must be a number from 0 to 1" % region["id"])
		for err in Soundscape.validate(region):  # WU-573
			load_errors.append(err)
		for err in Critters.validate(region, items):  # GFX-086
			load_errors.append(err)
		var ambient: Variant = region.get("map", {}).get("ambient", {})
		if not ambient is Dictionary:
			load_errors.append("Region '%s' map.ambient must be an object" % region["id"])
		else:
			for key: String in ambient:
				if not ["spring", "summer", "autumn", "winter", "any"].has(key):
					load_errors.append("Region '%s' map.ambient has unknown season '%s'" % [region["id"], key])
				elif not Scenery.AMBIENT_KINDS.has(String(ambient[key])):
					load_errors.append("Region '%s' map.ambient kind '%s' is not one of %s" % [region["id"], ambient[key], ", ".join(Scenery.AMBIENT_KINDS)])
		var weather: Variant = region.get("weather", {})
		if not weather is Dictionary:
			load_errors.append("Region '%s' weather must be an object" % region["id"])
		else:
			for key: String in weather:
				if not ["spring", "summer", "autumn", "winter", "any"].has(key):
					load_errors.append("Region '%s' weather has unknown season '%s'" % [region["id"], key])
				elif not weather[key] is Dictionary:
					load_errors.append("Region '%s' weather.%s must be an object" % [region["id"], key])
				else:
					for kind: String in weather[key]:
						var w: Variant = weather[key][kind]
						if not Weather.KINDS.has(kind):
							load_errors.append("Region '%s' weather kind '%s' is not one of %s" % [region["id"], kind, ", ".join(Weather.KINDS)])
						elif not ((w is float or w is int) and w > 0):
							load_errors.append("Region '%s' weather.%s.%s weight must be > 0" % [region["id"], key, kind])
		load_errors.append_array(FieldPlots.validate(self, String(region["id"]), region))
		if region.has("festival_square"):
			load_errors.append_array(_festival_square_errors(region))
		for spot in region.get("npc_spots", []):
			if not (spot is Array and (spot as Array).size() == 2):
				load_errors.append("Region '%s' has an npc_spot that is not [x, y]: %s" % [region["id"], spot])
		load_errors.append_array(signpost_clearance_errors(region))
		if region.get("map", {}).has("wild_look") and not PlaceLooks.EXPLORE_LOOKS.has(String(region["map"]["wild_look"])):
			load_errors.append("Region '%s': unknown map.wild_look '%s' (use %s)" % [region["id"], region["map"]["wild_look"], ", ".join(PlaceLooks.EXPLORE_LOOKS)])
		if region.get("map", {}).has("water") and not PlaceLooks.WATER_KINDS.has(String(region["map"]["water"])):
			load_errors.append("Region '%s': unknown map.water '%s' (use %s)" % [region["id"], region["map"]["water"], ", ".join(PlaceLooks.WATER_KINDS)])
		for place: Dictionary in region.get("places", []):
			if place.has("look"):
				var who := "Region '%s' place '%s'" % [region["id"], place.get("display_name", "")]
				if place.get("type", "") == "explore":
					if not PlaceLooks.EXPLORE_LOOKS.has(String(place["look"])):
						load_errors.append("%s: unknown explore look '%s' (use %s)" % [who, place["look"], ", ".join(PlaceLooks.EXPLORE_LOOKS)])
				elif place.get("type", "") == "gather":
					if not PlaceLooks.GATHER_LOOKS.has(String(place["look"])):
						load_errors.append("%s: unknown gather look '%s' (use %s)" % [who, place["look"], ", ".join(PlaceLooks.GATHER_LOOKS)])
				elif place.get("type", "") == "secret_realm":
					if not PlaceLooks.REALM_LOOKS.has(String(place["look"])):
						load_errors.append("%s: unknown secret_realm look '%s' (use %s)" % [who, place["look"], ", ".join(PlaceLooks.REALM_LOOKS)])
				elif ["merchant", "workshop"].has(place.get("type", "")):  # GFX-497: a workshop may be a forge too
					if not PlaceLooks.MERCHANT_LOOKS.has(String(place["look"])):  # GFX-490
						load_errors.append("%s: unknown merchant look '%s' (use %s)" % [who, place["look"], ", ".join(PlaceLooks.MERCHANT_LOOKS)])
				elif ["inheritance", "meditation"].has(place.get("type", "")):
					if not (place["look"] is String and not String(place["look"]).is_empty() and PlaceLooks.is_sprite_look(String(place["look"]))):
						load_errors.append("%s: %s look must be a non-empty lowercase word ([a-z_])" % [who, place["type"]])
				else:
					if place.get("type", "") != "deed_giver":
						load_errors.append("%s: look is only for deed_giver, merchant, workshop, explore, gather, secret_realm, inheritance and meditation places" % who)
					load_errors.append_array(PlaceLooks.errors(place["look"], who))
			if place.has("activity") and not PlaceLooks.ACTIVITIES.has(String(place["activity"])):
				load_errors.append("Region '%s' place '%s': unknown activity '%s' (use %s)" % [region["id"], place.get("display_name", ""), place["activity"], ", ".join(PlaceLooks.ACTIVITIES)])
			if place.get("type", "") == "fishing" and (place.get("catch_table", []) as Array).is_empty():
				load_errors.append("Region '%s' fishing place '%s' needs a catch_table" % [region["id"], place.get("display_name", "")])
			load_errors.append_array(Fishing.validate_table(self, place.get("catch_table", []), "Region '%s' fishing place '%s'" % [region["id"], place.get("display_name", "")]))
			load_errors.append_array(Fishing.validate_weather(place.get("catch_table", []), "Region '%s' fishing place '%s'" % [region["id"], place.get("display_name", "")]))
			for entry: Dictionary in place.get("catch_table", []):
				_validate_seasons(entry, "Region '%s' catch entry '%s'" % [region["id"], entry.get("item", "")])
				if entry.get("item", "") != "" and not items.has(entry["item"]):
					load_errors.append("Region '%s' catches unknown item '%s'" % [region["id"], entry["item"]])
				if entry.has("min_realm") and realm_index_of(String(entry["min_realm"])) < 0:
					load_errors.append("Region '%s' catch entry '%s' has unknown min_realm '%s'" % [region["id"], entry.get("item", ""), entry["min_realm"]])
			for entry: Dictionary in place.get("gather_table", []):
				_validate_seasons(entry, "Region '%s' gather entry '%s'" % [region["id"], entry.get("item", "")])
				if entry.get("item", "") != "" and not items.has(entry["item"]):
					load_errors.append("Region '%s' gathers unknown item '%s'" % [region["id"], entry["item"]])
				if entry.has("min_realm") and realm_index_of(String(entry["min_realm"])) < 0:
					load_errors.append("Region '%s' gather entry '%s' has unknown min_realm '%s'" % [region["id"], entry.get("item", ""), entry["min_realm"]])
			if place.has("open_days"):
				for problem in Places.validate(place["open_days"], "Region '%s' place '%s'" % [region["id"], place.get("display_name", "")]):
					load_errors.append(problem)
			if place.has("festival_only"):
				if place.get("type", "") != "merchant":
					load_errors.append("Region '%s' place '%s' festival_only is for merchants" % [region["id"], place.get("display_name", "")])
				load_errors.append_array(Places.validate_festival_only(place["festival_only"], String(region["id"]), self, "Region '%s' place '%s'" % [region["id"], place.get("display_name", "")]))
			if place.has("rotating_stock"):
				for problem in Places.validate_rotating(place["rotating_stock"], place, items, restricted_item_tags, "Region '%s' place '%s'" % [region["id"], place.get("display_name", "")]):
					load_errors.append(problem)
			if place.has("wanted"):
				for problem in Places.validate_wanted(place["wanted"], place, items, "Region '%s' place '%s'" % [region["id"], place.get("display_name", "")]):
					load_errors.append(problem)
			if place.has("discount_flag"):
				for problem in ShopDiscounts.validate(place["discount_flag"], "Region '%s' place '%s'" % [region["id"], place.get("display_name", "")]):
					load_errors.append(problem)
			if not place_types.has(place.get("type", "")):
				load_errors.append("Region '%s' has a place of unknown type '%s'" % [region["id"], place.get("type", "")])
			if place.has("hall_ground") and not (place.get("type", "") == "sect_hall" and PlaceLooks.HALL_GROUNDS.has(String(place["hall_ground"]))):
				load_errors.append("Region '%s' place '%s': hall_ground is only for a sect_hall and must be one of %s" % [region["id"], place.get("display_name", ""), PlaceLooks.HALL_GROUNDS])
			if place.get("type", "") == "auction" and not auction_houses.has(String(place.get("house_id", ""))):
				load_errors.append("Region '%s' auction place has unknown house_id '%s'" % [region["id"], place.get("house_id", "")])
			if place.has("sect") and not sects.has(String(place["sect"])):
				load_errors.append("Region '%s' place has unknown sect '%s'" % [region["id"], place["sect"]])
			if place.has("faction") and not sects.has(place["faction"]):
				load_errors.append("Region '%s' place has unknown faction '%s'" % [region["id"], place["faction"]])
	var discoveries := {}
	for region: Dictionary in regions.values():
		if region.has("discovery"):
			discoveries[String(region["discovery"])] = true
	if encounter_sense_below_chance < 0.0 or encounter_sense_below_chance > 1.0:
		load_errors.append("encounters.json sense_below_chance %s is outside 0..1" % encounter_sense_below_chance)
	for e: Dictionary in encounters.values():
		if e.get("discovery_only", false) and not discoveries.has(String(e["id"])):
			load_errors.append("Encounter '%s' is discovery_only but is no region's discovery" % e["id"])
	for e: Dictionary in encounters.values():
		_validate_seasons(e, "Encounter '%s'" % e["id"])
		if e.has("repeatable") and typeof(e["repeatable"]) != TYPE_BOOL:
			load_errors.append("Encounter '%s' repeatable must be a bool" % e["id"])
		if e.has("rest_days") and not (_is_whole(e["rest_days"]) and int(e["rest_days"]) >= 0):
			load_errors.append("Encounter '%s' rest_days must be an int >= 0" % e["id"])
		if e.has("weather"):
			var kinds: Variant = e["weather"]
			if not (kinds is Array) or (kinds as Array).is_empty():
				load_errors.append("Encounter '%s' has `weather` that is not a non-empty list" % e["id"])
			else:
				for kind: Variant in kinds:
					if not (kind is String) or not Weather.KINDS.has(kind):
						load_errors.append("Encounter '%s' has unknown weather '%s'" % [e["id"], kind])
		if e.has("road_regions"):
			var rr: Variant = e["road_regions"]
			if not (rr is Array) or (rr as Array).is_empty() or not (e.get("tags", []) as Array).has("road"):
				load_errors.append("Encounter '%s' road_regions must be a non-empty list and needs the `road` tag" % e["id"])
			else:
				for rid: Variant in rr:
					if not (rid is String) or not regions.has(rid):
						load_errors.append("Encounter '%s' road_regions names unknown region '%s'" % [e["id"], rid])
		if e.has("regions"):
			var er: Variant = e["regions"]
			if not (er is Array) or (er as Array).is_empty():
				load_errors.append("Encounter '%s' regions must be a non-empty list of region ids" % e["id"])
			else:
				for rid: Variant in er:
					if not (rid is String) or not regions.has(rid):
						load_errors.append("Encounter '%s' regions names unknown region '%s'" % [e["id"], rid])
		for flag_key: String in ["married_only", "parent_only"]:
			if e.has(flag_key) and typeof(e[flag_key]) != TYPE_BOOL:
				load_errors.append("Encounter '%s' %s must be a bool" % [e["id"], flag_key])
		if e.has("rogue_only") and typeof(e["rogue_only"]) != TYPE_BOOL:
			load_errors.append("Encounter '%s' rogue_only must be a bool" % e["id"])
		if e.has("sect_only") and typeof(e["sect_only"]) != TYPE_BOOL:
			load_errors.append("Encounter '%s' sect_only must be a bool" % e["id"])
		if e.has("sect") and (not (e["sect"] is String) or not sects.has(String(e["sect"])) or e.get("rogue_only", false) == true):
			load_errors.append("Encounter '%s' sect must be a sect id (and not rogue_only)" % e["id"])
		if e.get("rogue_only", false) == true and e.get("sect_only", false) == true:
			load_errors.append("Encounter '%s' cannot be both rogue_only and sect_only" % e["id"])
		if e.has("min_explores") and (typeof(e["min_explores"]) != TYPE_INT and typeof(e["min_explores"]) != TYPE_FLOAT or int(e["min_explores"]) < 1 or float(e["min_explores"]) != int(e["min_explores"])):
			load_errors.append("Encounter '%s' min_explores must be an int >= 1" % e["id"])
		if e.has("min_renown"):
			var tier_count: int = (renown.get("tiers", []) as Array).size()
			var need = e["min_renown"]
			if (typeof(need) != TYPE_INT and typeof(need) != TYPE_FLOAT) or float(need) != int(need) or int(need) < 0 or int(need) >= tier_count - 1:
				load_errors.append("Encounter '%s' min_renown must be an int titled-tier index 0..%d" % [e["id"], tier_count - 2])
		for key in ["min_realm", "max_realm"]:
			if e.has(key) and realm_index_of(e[key]) < 0:
				load_errors.append("Encounter '%s' has unknown %s '%s'" % [e["id"], key, e[key]])
		if e.has("min_stage"):
			if not e.has("min_realm") or realm_index_of(e["min_realm"]) < 0:
				load_errors.append("Encounter '%s' has min_stage without min_realm" % e["id"])
			elif int(e["min_stage"]) < 0 or int(e["min_stage"]) >= realms[realm_index_of(e["min_realm"])].stage_count():
				load_errors.append("Encounter '%s' has min_stage %d outside its min_realm's stages" % [e["id"], int(e["min_stage"])])
		for item_id in e.get("effects", {}).get("items", {}):
			if not items.has(item_id):
				load_errors.append("Encounter '%s' references unknown item '%s'" % [e["id"], item_id])
		if e.has("enemy") and not enemies.has(e["enemy"]):
			load_errors.append("Encounter '%s' references unknown enemy '%s'" % [e["id"], e["enemy"]])
	if (names.get("surnames", []) as Array).is_empty():
		load_errors.append("names.json has no surnames")
	for reserved in names.get("reserved_full_names", []):
		if not reserved is String or (reserved as String).split(" ").size() < 2:
			load_errors.append("names.json reserved_full_names entry '%s' must be 'Surname Given'" % reserved)
	var given: Dictionary = names.get("given_names", {})
	if given.is_empty():
		load_errors.append("names.json has no given_names")
	for gender in given:
		if (given[gender] as Array).is_empty():
			load_errors.append("names.json has no given names for gender '%s'" % gender)
	for npc: Dictionary in npcs.values():
		if npc.has("gender") and not given.has(npc["gender"]):
			load_errors.append("NPC '%s' has unknown gender '%s'" % [npc["id"], npc["gender"]])
		if not regions.has(npc.get("region", "")):
			load_errors.append("NPC '%s' is in unknown region '%s'" % [npc["id"], npc.get("region", "")])
		if realm_index_of(npc.get("realm", "mortal")) < 0:
			load_errors.append("NPC '%s' has unknown realm '%s'" % [npc["id"], npc.get("realm", "")])
		var life_err := npc_lifespan_error(npc)
		if life_err != "":
			load_errors.append(life_err)
		load_errors.append_array(Folk.validate_spots(npc, self))
		if npc.has("activity") and not PlaceLooks.ACTIVITIES.has(String(npc["activity"])):
			load_errors.append("NPC '%s' has unknown activity '%s' (use %s)" % [npc["id"], npc["activity"], ", ".join(PlaceLooks.ACTIVITIES)])
		if npc.has("birthday"):
			var bd: Variant = npc["birthday"]
			if not (bd is Dictionary) or not (bd.get("month") is int or bd.get("month") is float) or not (bd.get("day") is int or bd.get("day") is float) \
					or int(bd["month"]) < 1 or int(bd["month"]) > 12 or int(bd["day"]) < 1 or int(bd["day"]) > 30:
				load_errors.append("NPC '%s' birthday must be {month 1..12, day 1..30}" % npc["id"])
		if npc.has("lend_lines"):
			var ll: Variant = npc["lend_lines"]
			if not (ll is Array) or (ll as Array).is_empty() or (ll as Array).size() > 3:
				load_errors.append("NPC '%s' lend_lines needs 1-3 strings" % npc["id"])
			else:
				for l in ll:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' lend_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("call_lines"):  # C-406
			var cl: Variant = npc["call_lines"]
			if not (cl is Array) or (cl as Array).is_empty() or (cl as Array).size() > 3:
				load_errors.append("NPC '%s' call_lines needs 1-3 strings" % npc["id"])
			else:
				for l in cl:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' call_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("welcome_home_lines"):  # C-433
			var wh: Variant = npc["welcome_home_lines"]
			if not (wh is Array) or (wh as Array).is_empty() or (wh as Array).size() > 2:
				load_errors.append("NPC '%s' welcome_home_lines needs 1-2 strings" % npc["id"])
			else:
				for l in wh:
					if not l is String or String(l) == "" or String(l).length() > 120:
						load_errors.append("NPC '%s' welcome_home_lines entries must be strings of 1-120 chars" % npc["id"])
		if npc.has("meditation_lines"):  # C-436
			var ml: Variant = npc["meditation_lines"]
			if not (ml is Array) or (ml as Array).is_empty() or (ml as Array).size() > 2:
				load_errors.append("NPC '%s' meditation_lines needs 1-2 strings" % npc["id"])
			else:
				for l in ml:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' meditation_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("spar_lines"):  # C-440
			var sl: Variant = npc["spar_lines"]
			if not (sl is Array) or (sl as Array).is_empty() or (sl as Array).size() > 2:
				load_errors.append("NPC '%s' spar_lines needs 1-2 strings" % npc["id"])
			else:
				for l in sl:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' spar_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("outing_lines"):  # C-438
			var ol: Variant = npc["outing_lines"]
			if not (ol is Array) or (ol as Array).is_empty() or (ol as Array).size() > 2:
				load_errors.append("NPC '%s' outing_lines needs 1-2 strings" % npc["id"])
			else:
				for l in ol:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' outing_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("year_end_lines"):  # C-443
			var yl: Variant = npc["year_end_lines"]
			if not (yl is Array) or (yl as Array).is_empty() or (yl as Array).size() > 2:
				load_errors.append("NPC '%s' year_end_lines needs 1-2 strings" % npc["id"])
			else:
				for l in yl:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' year_end_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("lecture_mate_lines"):  # C-432
			var lm: Variant = npc["lecture_mate_lines"]
			if not (lm is Array) or (lm as Array).is_empty() or (lm as Array).size() > 2:
				load_errors.append("NPC '%s' lecture_mate_lines needs 1-2 strings" % npc["id"])
			else:
				for l in lm:
					if not l is String or String(l) == "" or String(l).length() > 160:
						load_errors.append("NPC '%s' lecture_mate_lines entries must be strings of 1-160 chars" % npc["id"])
		if npc.has("sect_mate_lines"):  # C-430
			var sm: Variant = npc["sect_mate_lines"]
			if not (sm is Array) or (sm as Array).size() < 2 or (sm as Array).size() > 3:
				load_errors.append("NPC '%s' sect_mate_lines needs 2-3 strings" % npc["id"])
			else:
				for l in sm:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' sect_mate_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("home_news_lines"):  # C-429
			var hn: Variant = npc["home_news_lines"]
			if not (hn is Array) or (hn as Array).is_empty() or (hn as Array).size() > 2:
				load_errors.append("NPC '%s' home_news_lines needs 1-2 strings" % npc["id"])
			else:
				for l in hn:
					if not l is String or String(l) == "" or String(l).length() > 160 or String(l).contains("{player}"):
						load_errors.append("NPC '%s' home_news_lines entries must be 1-160 chars without {player}" % npc["id"])
		if npc.has("letter_thanks_lines"):  # C-435
			var lt: Variant = npc["letter_thanks_lines"]
			if not (lt is Array) or (lt as Array).is_empty() or (lt as Array).size() > 2:
				load_errors.append("NPC '%s' letter_thanks_lines needs 1-2 strings" % npc["id"])
			else:
				for l in lt:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' letter_thanks_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("congrats_reply"):  # C-425
			var cr: Variant = npc["congrats_reply"]
			if not (cr is Array) or (cr as Array).is_empty() or (cr as Array).size() > 2:
				load_errors.append("NPC '%s' congrats_reply needs 1-2 strings" % npc["id"])
			else:
				for l in cr:
					if not l is String or String(l) == "" or String(l).length() > 120:
						load_errors.append("NPC '%s' congrats_reply entries must be strings of 1-120 chars" % npc["id"])
		if npc.has("drop_by_lines"):
			var dl: Variant = npc["drop_by_lines"]
			if not (dl is Array) or (dl as Array).is_empty() or (dl as Array).size() > 3:
				load_errors.append("NPC '%s' drop_by_lines needs 1-3 strings" % npc["id"])
			else:
				for l in dl:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' drop_by_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("news_lines"):  # FOLK-046
			var nl: Variant = npc["news_lines"]
			if not nl is Dictionary:
				load_errors.append("NPC '%s' news_lines must be an object" % npc["id"])
			else:
				for k in nl:
					if not ["sect_join", "promotion", "breakthrough", "wedding", "sect_join_demonic", "promotion_demonic", "contest", "contest_demonic"].has(String(k)) or not nl[k] is Array or (nl[k] as Array).is_empty() or (nl[k] as Array).size() > 3:
						load_errors.append("NPC '%s' news_lines.%s needs 1-3 strings under sect_join/promotion/breakthrough/wedding/sect_join_demonic/promotion_demonic/contest/contest_demonic" % [npc["id"], k])
					else:
						for l in nl[k]:
							if not l is String or String(l) == "" or String(l).length() > 160:
								load_errors.append("NPC '%s' news_lines entries must be strings of 1-160 chars" % npc["id"])
		if npc.has("tend_lines"):
			var tl: Variant = npc["tend_lines"]
			if not (tl is Array) or (tl as Array).is_empty() or (tl as Array).size() > 3:
				load_errors.append("NPC '%s' tend_lines needs 1-3 strings" % npc["id"])
			else:
				for l in tl:
					if not l is String or String(l) == "" or String(l).length() > 140:
						load_errors.append("NPC '%s' tend_lines entries must be strings of 1-140 chars" % npc["id"])
		if npc.has("graduation_line") and (not npc["graduation_line"] is String or String(npc["graduation_line"]) == "" or String(npc["graduation_line"]).length() > 160):
			load_errors.append("NPC '%s' graduation_line must be a string of 1..160 characters" % npc["id"])
		if npc.has("birthday_line") and (not npc["birthday_line"] is String or String(npc["birthday_line"]) == "" or String(npc["birthday_line"]).length() > 160):
			load_errors.append("NPC '%s' birthday_line must be a string of 1..160 characters" % npc["id"])
		if npc.has("player_birthday_line") and (not npc["player_birthday_line"] is String or String(npc["player_birthday_line"]) == "" or String(npc["player_birthday_line"]).length() > 160):
			load_errors.append("NPC '%s' player_birthday_line must be a string of 1..160 characters" % npc["id"])
		if npc.has("hunter") and not npc["hunter"] is bool:
			load_errors.append("NPC '%s' hunter must be a bool" % npc["id"])
		if npc.has("dialogue") and not dialogues.has(npc["dialogue"]):
			load_errors.append("NPC '%s' has unknown dialogue '%s'" % [npc["id"], npc["dialogue"]])
	for errand: Dictionary in errands:
		if not npcs.has(String(errand.get("npc", ""))):
			load_errors.append("Errand has unknown npc '%s'" % errand.get("npc", ""))
		for key in ["asked_flag", "done_flag", "text"]:
			if String(errand.get(key, "")) == "":
				load_errors.append("Errand of '%s' has no %s" % [errand.get("npc", ""), key])
	var med: Dictionary = family.get("friend_meditation", {})  # FOLK-052
	if med.is_empty():
		load_errors.append("family.friend_meditation is required")
	else:
		if int(med.get("min_favor", -1)) < 0 or int(med.get("min_favor", -1)) > 100:
			load_errors.append("friend_meditation.min_favor must be 0..100")
		for key in ["days", "cooldown_days"]:
			if int(med.get(key, 0)) < 1:
				load_errors.append("friend_meditation.%s must be >= 1" % key)
		if float(med.get("qi_mult", 0.0)) < 1.0:
			load_errors.append("friend_meditation.qi_mult must be >= 1")
		if int(med.get("favor", -1)) < 0:
			load_errors.append("friend_meditation.favor must be >= 0")
	var lend: Dictionary = family.get("lend_a_hand", {})  # FOLK-035
	if not lend.is_empty():
		for key in ["days", "cooldown_days"]:
			if int(lend.get(key, 0)) < 1:
				load_errors.append("lend_a_hand.%s must be >= 1" % key)
		if int(lend.get("favor", -1)) < 0:
			load_errors.append("lend_a_hand.favor must be >= 0")
		if lend.has("first_bond_favor") and (int(lend["first_bond_favor"]) < 1 or int(lend["first_bond_favor"]) > 20):
			load_errors.append("lend_a_hand.first_bond_favor must be 1..20")
		if int(lend.get("max_favor", 0)) <= int(family.get("acquaintance", {}).get("chat_max_favor", 0)):
			load_errors.append("lend_a_hand.max_favor must exceed acquaintance.chat_max_favor")
		for verb_key: String in lend.get("verbs", {}):
			if verb_key != "" and not PlaceLooks.ACTIVITIES.has(verb_key):
				load_errors.append("lend_a_hand.verbs has unknown activity '%s'" % verb_key)
		for yield_key: String in lend.get("yields", {}):
			if not items.has(String(lend["yields"][yield_key].get("item", ""))):
				load_errors.append("lend_a_hand.yields '%s' has unknown item" % yield_key)
	var scene_ids := {}
	var tier_mins: Array = []
	for tier: Dictionary in family.get("folk_tiers", []):
		tier_mins.append(int(tier["min"]))
	for scene: Dictionary in scenes:
		var sid := String(scene.get("id", ""))
		if sid == "" or scene_ids.has(sid):
			load_errors.append("Scene '%s' has a missing or duplicate id" % sid)
		scene_ids[sid] = true
		var who := String(scene.get("npc", ""))
		if who != "any_villager" and not npcs.has(who):
			load_errors.append("Scene '%s' has unknown npc '%s'" % [sid, who])
		if not tier_mins.has(int(scene.get("min_favor", -1))):
			load_errors.append("Scene '%s' min_favor must be a folk_tiers min" % sid)
		if String(scene.get("text", "")) == "":
			load_errors.append("Scene '%s' has no text" % sid)
		if scene.has("weather"):
			var kinds: Variant = scene["weather"]
			if not kinds is Array or (kinds as Array).is_empty():
				load_errors.append("Scene '%s' weather must be a non-empty array" % sid)
			else:
				for kind: Variant in kinds:
					if not Weather.KINDS.has(String(kind)):
						load_errors.append("Scene '%s' has unknown weather '%s'" % [sid, kind])
		if scene.has("gift") and not items.has(String(scene["gift"])):
			load_errors.append("Scene '%s' has unknown gift '%s'" % [sid, scene["gift"]])
	load_errors.append_array(Folk.validate_lessons(self))
	for dialogue: Dictionary in dialogues.values():
		load_errors.append_array(Dialogue.validate(dialogue, self))


func _validate_combat() -> void:
	if combat_form_spread < 0.0 or combat_form_spread >= 1.0:
		load_errors.append("enemies.json form_spread must be in [0, 1)")
	if not combat_tactics.has("steady"):
		load_errors.append("enemies.json tactics must include steady")
	for tid in combat_tactics:
		var t: Dictionary = combat_tactics[tid]
		if String(t.get("name", "")).is_empty():
			load_errors.append("enemies.json tactic '%s' needs a name" % tid)
		if tid == "auto":  # SIM-411
			for key in ["attack", "defense", "speed", "loss_stones_mult", "loss_injury_mult"]:
				if t.has(key):
					load_errors.append("enemies.json tactic auto must not have %s" % key)
		for key in ["attack", "defense", "speed"]:
			var v := float(t.get(key, 1.0))
			if v < 0.5 or v > 2.0:
				load_errors.append("enemies.json tactic '%s' %s must be in [0.5, 2.0]" % [tid, key])
			if tid == "steady" and v != 1.0:
				load_errors.append("enemies.json tactic steady must keep %s at 1.0" % key)
		for key in ["loss_stones_mult", "loss_injury_mult"]:
			var lv := float(t.get(key, 1.0))
			if lv < 0.25 or lv > 2.0:
				load_errors.append("enemies.json tactic '%s' %s must be in [0.25, 2.0]" % [tid, key])
		if String(t.get("blurb", "")).length() > 60:
			load_errors.append("enemies.json tactic '%s' blurb is over 60 chars" % tid)
		if String(t.get("log_phrase", "")).length() > 30:
			load_errors.append("enemies.json tactic '%s' log_phrase is over 30 chars" % tid)
		for pkey in ["strike_phrases", "ward_phrases"]:  # SIM-415
			if not t.has(pkey):
				continue
			var plist: Variant = t[pkey]
			if not (plist is Array) or (plist as Array).is_empty() or (plist as Array).size() > 3:
				load_errors.append("enemies.json tactic '%s' %s must be an array of 1-3 strings" % [tid, pkey])
				continue
			for ph in plist:
				if not (ph is String) or String(ph).is_empty() or String(ph).length() > 40:
					load_errors.append("enemies.json tactic '%s' %s entries must be non-empty strings of <= 40 chars" % [tid, pkey])
	for sid in combat_styles:
		var st: Dictionary = combat_styles[sid]
		for key in ["attack", "defense", "speed", "hp"]:
			var sv := float(st.get(key, 1.0))
			if sv < 0.5 or sv > 2.0:
				load_errors.append("enemies.json style '%s' %s must be in [0.5, 2.0]" % [sid, key])
		if not combat_tactics.has(String(st.get("counter", ""))):
			load_errors.append("enemies.json style '%s' counter must be a tactic id" % sid)
		if st.has("countered_line"):  # SIM-415
			var cl: Variant = st["countered_line"]
			if not (cl is String) or String(cl).is_empty() or String(cl).length() > 100:
				load_errors.append("enemies.json style '%s' countered_line must be a non-empty string of <= 100 chars" % sid)
	if person_foe_power_mult < 1.0 or person_foe_power_mult > 2.0:
		load_errors.append("enemies.json person_foes power_mult must be in [1.0, 2.0]")
	for el in person_foe_style_by_element:  # SIM-409
		if not root_elements.any(func(e): return e["id"] == String(el)):
			load_errors.append("enemies.json person_foes style_by_element key '%s' is not a root element" % el)
		if not combat_styles.has(String(person_foe_style_by_element[el])):
			load_errors.append("enemies.json person_foes style_by_element '%s' is not a style id" % el)
	if person_foe_stage_floor < -3 or person_foe_stage_floor > 0:
		load_errors.append("enemies.json person_foes stage_floor must be in [-3, 0]")
	for entry in enemy_realm_training:
		if not entry is Dictionary:
			load_errors.append("enemies.json realm_training entries must be objects")
			continue
		for key in entry:
			if not key in ["attack", "defense", "max_hp", "speed"]:
				load_errors.append("enemies.json realm_training has unknown stat '%s'" % key)
	var element_ids: Array = root_elements.map(func(e): return e["id"])
	for def: TechniqueDef in techniques.values():
		if realm_index_of(def.min_realm) < 0:
			load_errors.append("Technique '%s' has unknown min_realm '%s'" % [def.id, def.min_realm])
		if def.element != "" and not element_ids.has(def.element):
			load_errors.append("Technique '%s' has unknown element '%s'" % [def.id, def.element])
		if def.manual_item != "" and not items.has(def.manual_item):
			load_errors.append("Technique '%s' has unknown manual_item '%s'" % [def.id, def.manual_item])
		for key in def.bonuses:
			if not TechniqueDef.BONUS_KEYS.has(key):
				load_errors.append("Technique '%s' has unknown bonus '%s'" % [def.id, key])
		if def.bonuses.has("lifespan_years") and (def.bonuses["lifespan_years"] < 0.0 or def.bonuses["lifespan_years"] > 50.0):
			load_errors.append("Technique '%s' lifespan_years must be 0..50 per level" % def.id)
		if def.is_method():
			if def.qi_rate <= 0.0:
				load_errors.append("Method '%s' needs qi_rate > 0" % def.id)
			if def.max_realm != "" and realm_index_of(def.max_realm) < realm_index_of(def.min_realm):
				load_errors.append("Method '%s' has unknown or too-low max_realm '%s'" % [def.id, def.max_realm])
		if not def.activation.is_empty():
			if int(def.activation.get("days", 0)) <= 0:
				load_errors.append("Technique '%s' activation needs days > 0" % def.id)
			if int(def.activation.get("lifespan_cost", 0)) < 0:
				load_errors.append("Technique '%s' activation has a negative lifespan_cost" % def.id)
			var buff: Dictionary = def.activation.get("buff", {})
			if buff.is_empty():
				load_errors.append("Technique '%s' activation has no buff" % def.id)
			for key in buff:
				if not Buffs.STAT_KEYS.has(key):
					load_errors.append("Technique '%s' activation buffs unknown stat '%s'" % [def.id, key])
	if starter_method != "":
		var starter: TechniqueDef = techniques.get(starter_method)
		if starter == null or not starter.is_method():
			load_errors.append("starter_method '%s' is not a method in techniques.json" % starter_method)
		elif starter.min_realm != "mortal" or starter.max_realm != "":
			load_errors.append("starter_method '%s' must be usable from mortal with no max_realm" % starter_method)
	if method_switch_days < 0 or method_over_cap_rate <= 0.0:
		load_errors.append("techniques.json method_switch_days must be >= 0 and method_over_cap_rate > 0")
	for enemy: Dictionary in enemies.values():
		if enemy.has("plural") and (not enemy["plural"] is String or String(enemy["plural"]) == ""):
			load_errors.append("Enemy '%s' plural must be a non-empty string" % enemy.get("id", "?"))
	for item: Dictionary in items.values():
		if item.has("plural") and (not item["plural"] is String or String(item["plural"]) == ""):
			load_errors.append("Item '%s' plural must be a non-empty string" % item["id"])
		var tech_id: String = item.get("effects", {}).get("learn_technique", "")
		if tech_id != "" and not techniques.has(tech_id):
			load_errors.append("Item '%s' teaches unknown technique '%s'" % [item["id"], tech_id])
	for source in injury_sources:
		for entry in injury_sources[source].get("table", []):
			if not injuries.has(entry.get("id", "")):
				load_errors.append("Injury source '%s' references unknown injury '%s'" % [source, entry.get("id", "")])
			if entry.has("min_realm") and realm_index_of(String(entry["min_realm"])) < 0:
				load_errors.append("Injury source '%s' entry '%s' has unknown min_realm '%s'" % [source, entry.get("id", ""), entry["min_realm"]])
	for injury: Dictionary in injuries.values():
		if int(injury.get("heal_days", 0)) <= 0:
			load_errors.append("Injury '%s' needs heal_days > 0" % injury["id"])
		if int(injury.get("treatment_cost", 0)) <= 0:
			load_errors.append("Injury '%s' needs treatment_cost > 0" % injury["id"])
	for item: Dictionary in items.values():
		var injury_id: String = item.get("effects", {}).get("heal_injury", "")
		if injury_id != "" and injury_id != "all" and not injuries.has(injury_id):
			load_errors.append("Item '%s' heals unknown injury '%s'" % [item["id"], injury_id])
	for enemy: Dictionary in enemies.values():
		if realm_index_of(enemy.get("realm", "")) < 0:
			load_errors.append("Enemy '%s' has unknown realm '%s'" % [enemy["id"], enemy.get("realm", "")])
		if enemy.has("defeat_line") and (not (enemy["defeat_line"] is String) or String(enemy["defeat_line"]).length() > 90):
			load_errors.append("enemies.json %s: defeat_line must be a string of at most 90 characters" % enemy["id"])
		if enemy.has("defeat_lines"):
			var dl: Variant = enemy["defeat_lines"]
			var dl_ok: bool = dl is Array and (dl as Array).size() >= 2 and (dl as Array).size() <= 4
			if dl_ok:
				for dl_line: Variant in dl:
					if not (dl_line is String) or String(dl_line) == "" or String(dl_line).length() > 120:
						dl_ok = false
			if not dl_ok:
				load_errors.append("enemies.json %s: defeat_lines must be 2-4 non-empty strings of at most 120 characters" % enemy["id"])
		if enemy.has("tags"):
			var tag_list: Variant = enemy["tags"]
			if not (tag_list is Array):
				load_errors.append("enemies.json %s: tags must be a list" % enemy["id"])
			else:
				for tag: Variant in tag_list:
					if not (tag is String) or String(tag) == "":
						load_errors.append("enemies.json %s: tags must be non-empty strings" % enemy["id"])
		if enemy.has("stage_scale"):
			var ss: Variant = enemy["stage_scale"]
			if (typeof(ss) != TYPE_INT and typeof(ss) != TYPE_FLOAT) or float(ss) < 0.6 or float(ss) > 2.5:
				load_errors.append("enemies.json %s: stage_scale must be a number from 0.6 to 2.5" % enemy["id"])
		if enemy.has("strike_verbs"):
			var sv: Variant = enemy["strike_verbs"]
			if not (sv is Array) or (sv as Array).is_empty():
				load_errors.append("enemies.json %s: strike_verbs must be a non-empty list" % enemy["id"])
			else:
				for verb: Variant in sv:
					if not (verb is String) or String(verb) == "" or String(verb).length() > 40:
						load_errors.append("enemies.json %s: strike_verbs must be non-empty strings of at most 40 characters" % enemy["id"])
		if enemy.has("style") and not combat_styles.has(String(enemy["style"])):
			load_errors.append("enemies.json %s: unknown style '%s'" % [enemy["id"], enemy["style"]])
		if enemy.has("power_mult"):
			var pm: Variant = enemy["power_mult"]
			if (typeof(pm) != TYPE_INT and typeof(pm) != TYPE_FLOAT) or float(pm) < 0.5 or float(pm) > 1.5:
				load_errors.append("enemies.json %s: power_mult must be a number in [0.5, 1.5]" % enemy["id"])
		for tech_id in enemy.get("techniques", []):
			if not techniques.has(tech_id):
				load_errors.append("Enemy '%s' knows unknown technique '%s'" % [enemy["id"], tech_id])
		for item_id in enemy.get("rewards", {}).get("items", {}):
			if not items.has(item_id):
				load_errors.append("Enemy '%s' rewards unknown item '%s'" % [enemy["id"], item_id])


func _validate_bounties() -> void:
	for key in ["hunt_chance", "max_active", "offers"]:
		if typeof(bounty_config[key]) != TYPE_INT and typeof(bounty_config[key]) != TYPE_FLOAT:
			load_errors.append("bounties.json %s must be a number" % key)
	for b: Dictionary in bounties.values():
		var label := "Bounty '%s'" % b.get("id", "")
		if String(b.get("id", "")) == "":
			load_errors.append("A bounty has no id")
		if not enemies.has(String(b.get("enemy", ""))):
			load_errors.append("%s has unknown enemy '%s'" % [label, b.get("enemy", "")])
		if not regions.has(String(b.get("region", ""))):
			load_errors.append("%s has unknown region '%s'" % [label, b.get("region", "")])
		for key in ["min_realm", "max_realm"]:
			if b.has(key) and realm_index_of(String(b[key])) < 0:
				load_errors.append("%s has unknown %s '%s'" % [label, key, b[key]])
		if b.has("min_stage") and (not b.has("min_realm") or typeof(b["min_stage"]) not in [TYPE_INT, TYPE_FLOAT] or int(b["min_stage"]) < 0):
			load_errors.append("%s min_stage must be an int >= 0 and needs min_realm" % label)
		if typeof(b.get("reward_stones")) not in [TYPE_INT, TYPE_FLOAT] or int(b["reward_stones"]) <= 0:
			load_errors.append("%s reward_stones must be > 0" % label)
		if typeof(b.get("days")) not in [TYPE_INT, TYPE_FLOAT] or int(b["days"]) < 7:
			load_errors.append("%s days must be >= 7" % label)
		if typeof(b.get("cooldown_days")) not in [TYPE_INT, TYPE_FLOAT] or int(b["cooldown_days"]) < 0:
			load_errors.append("%s cooldown_days must be >= 0" % label)
		if String(b.get("text", "")) == "":
			load_errors.append("%s needs text" % label)


## Reads rumors.json's rumors into `rumors`, reporting duplicate ids.
func _load_rumors(rumor_file: Dictionary) -> void:
	for rumor in rumor_file.get("rumors", []):
		var id := String(rumor.get("id", ""))
		if rumors.has(id):
			load_errors.append("rumors.json has a duplicate rumor id '%s'" % id)
		rumors[id] = rumor


func _validate_rumors() -> void:
	if typeof(rumor_rules["max_per_visit"]) not in [TYPE_INT, TYPE_FLOAT] or int(rumor_rules["max_per_visit"]) < 1:
		load_errors.append("rumors.json max_per_visit must be >= 1")
	for r: Dictionary in rumors.values():
		var label := "rumors.json rumor '%s'" % r.get("id", "")
		if String(r.get("id", "")) == "":
			load_errors.append("rumors.json has a rumor with no id")
		if String(r.get("text", "")) == "":
			load_errors.append("%s needs text" % label)
		if r.has("region") and not regions.has(String(r["region"])):
			load_errors.append("%s has unknown region '%s'" % [label, r["region"]])
		for key in ["min_realm", "max_realm"]:
			if r.has(key) and realm_index_of(String(r[key])) < 0:
				load_errors.append("%s has unknown %s '%s'" % [label, key, r[key]])
		if r.has("sect") and not sects.has(String(r["sect"])):
			load_errors.append("%s has unknown sect '%s'" % [label, r["sect"]])
		if r.has("min_stage") and (not r["min_stage"] is int and not r["min_stage"] is float or not r.has("min_realm")):
			load_errors.append("%s min_stage needs a number and a min_realm" % label)
		if r.has("season"):
			var rs: Variant = r["season"]
			var names: Array = rs if rs is Array else [rs]
			if names.is_empty():
				load_errors.append("%s has an empty season list" % label)
			for n: Variant in names:
				if not (n is String) or not Exploration.SEASON_NAMES.has(n):
					load_errors.append("%s has unknown season '%s'" % [label, n])
		if r.has("rogue_only") and not r["rogue_only"] is bool:
			load_errors.append("%s rogue_only must be a bool" % label)
		if r.has("about_inheritance") and not inheritances.has(String(r["about_inheritance"])):
			load_errors.append("%s has unknown about_inheritance '%s'" % [label, r["about_inheritance"]])
		if r.has("about_secret_realm") and not secret_realms.has(String(r["about_secret_realm"])):
			load_errors.append("%s has unknown about_secret_realm '%s'" % [label, r["about_secret_realm"]])


func milestone_def(id: String) -> Dictionary:
	for def in milestones:
		if def["id"] == id:
			return def
	return {}


func _validate_milestones() -> void:
	var ids := {}
	for def in milestones:
		if not def is Dictionary or String(def.get("id", "")) == "" or String(def.get("name", "")) == "" or not def.get("check") is Dictionary:
			load_errors.append("milestones.json entry needs id, name and a check object: %s" % [def])
			continue
		var id := String(def["id"])
		if ids.has(id):
			load_errors.append("milestones.json has a duplicate id '%s'" % id)
		ids[id] = true
		var check: Dictionary = def["check"]
		var type := String(check.get("type", ""))
		if not Milestones.CHECK_TYPES.has(type):
			load_errors.append("Milestone '%s' has unknown check type '%s'" % [id, type])
		elif type == "realm":
			var realm_id := String(check.get("realm", ""))
			if realm_index_of(realm_id) < 0:
				load_errors.append("Milestone '%s' names unknown realm '%s'" % [id, realm_id])
			elif int(check.get("stage", 0)) < 0 or int(check.get("stage", 0)) >= realms[realm_index_of(realm_id)].stage_count():
				load_errors.append("Milestone '%s' stage is out of range" % id)
		elif type == "life_stat" and not LifeStats.KEYS.has(String(check.get("stat", ""))):
			load_errors.append("Milestone '%s' names unknown life stat '%s'" % [id, check.get("stat", "")])
		elif type == "flag_count" and String(check.get("prefix", "")) + String(check.get("suffix", "")) == "":
			load_errors.append("Milestone '%s' flag_count check needs a prefix or suffix" % id)
		elif (type == "log_kinds" or type == "log_complete") and not ["catch_log", "herb_log", "hunt_log", "cooked_meals"].has(String(check.get("log", ""))):
			load_errors.append("Milestone '%s' %s check needs log catch_log, herb_log, hunt_log or cooked_meals" % [id, type])
		elif type == "log_complete" and String(check.get("log", "")) == "hunt_log":
			# REVIEW of GOAL-006: Milestones._listed has no "every beast" list, so hunt_log is log_kinds only.
			load_errors.append("Milestone '%s' log_complete cannot use hunt_log (use log_kinds)" % id)
		elif type == "log_kinds" and int(check.get("min", 0)) < 1:
			load_errors.append("Milestone '%s' log_kinds check needs min >= 1" % id)
		elif type == "flag" and String(check.get("flag", "")) == "":
			load_errors.append("Milestone '%s' flag check needs a flag" % id)


func _validate_help() -> void:
	var ids := {}
	var group_ids := {}
	for group in help_groups:
		if not group is Dictionary or String(group.get("id", "")) == "" or String(group.get("title", "")) == "":
			load_errors.append("help.json group needs an id and a title: %s" % [group])
			continue
		if group_ids.has(group["id"]):
			load_errors.append("help.json has a duplicate group id '%s'" % group["id"])
		group_ids[group["id"]] = true
	for page in help_pages:
		if not page is Dictionary or String(page.get("id", "")) == "" or String(page.get("title", "")) == "":
			load_errors.append("help.json page needs an id and a title: %s" % [page])
			continue
		if ids.has(page["id"]):
			load_errors.append("help.json has a duplicate page id '%s'" % page["id"])
		ids[page["id"]] = true
		if not help_groups.is_empty() and not group_ids.has(page.get("group", "")):
			load_errors.append("help.json page '%s' needs a group naming a listed group id" % page["id"])
		var body: Variant = page.get("body", [])
		if not body is Array or (body as Array).is_empty() or (body as Array).any(func(p): return not p is String):
			load_errors.append("help.json page '%s' needs a non-empty body of strings" % page["id"])
	for action in help_action_names:
		if not help_action_names[action] is String:
			load_errors.append("help.json action_names['%s'] must be a string" % action)


func _validate_artifact() -> void:
	if int(artifact.get("starting_lives", 0)) < 0 or int(artifact.get("max_lives", 0)) < int(artifact.get("starting_lives", 0)):
		load_errors.append("artifact.json needs 0 <= starting_lives <= max_lives")
	var intro: String = artifact.get("intro_event", "")
	if intro != "" and not dialogues.has(intro):
		load_errors.append("artifact.json intro_event '%s' is not a dialogue" % intro)
	var start: String = artifact.get("start_anchor", "")
	if start != "" and not anchors.has(start):
		load_errors.append("artifact.json start_anchor '%s' is not an anchor" % start)
	for realm_id in artifact.get("anchor_slots", {}):
		if realm_index_of(realm_id) < 0:
			load_errors.append("artifact.json anchor_slots has unknown realm '%s'" % realm_id)
	var progress: Variant = artifact.get("energy", {}).get("progress", {})
	if not progress is Dictionary:
		load_errors.append("artifact.json energy.progress must be an object")
		return
	for kind in progress:
		if kind == "month_cultivated_min_realm":
			if realm_index_of(String(progress[kind])) < 0:
				load_errors.append("artifact.json energy.progress month_cultivated_min_realm '%s' is not a realm" % progress[kind])
		elif not ["stage", "realm", "first_win", "discovery", "secret_realm_floor", "month_cultivated"].has(String(kind)):
			load_errors.append("artifact.json energy.progress has unknown key '%s'" % kind)
		elif not (progress[kind] is int or progress[kind] is float) or int(progress[kind]) < 0 or float(progress[kind]) != floorf(float(progress[kind])):
			load_errors.append("artifact.json energy.progress '%s' must be a non-negative integer" % kind)


func _validate_commissions() -> void:
	if commissions.is_empty():
		return
	var per: Variant = commissions.get("per_profession")
	if not (per is int or per is float) or int(per) < 1:
		load_errors.append("recipes.json commissions.per_profession must be an integer >= 1")
	var count: Variant = commissions.get("count")
	if not (count is Array) or count.size() != 2 or not (count[0] is float or count[0] is int) or not (count[1] is float or count[1] is int) \
			or int(count[0]) < 1 or int(count[0]) > int(count[1]):
		load_errors.append("recipes.json commissions.count must be [min, max] with 1 <= min <= max")
	var mult: Variant = commissions.get("reward_mult")
	if not (mult is float or mult is int) or float(mult) < 1.0:
		load_errors.append("recipes.json commissions.reward_mult must be a number >= 1")
	var xp_fraction: Variant = commissions.get("xp_fraction")
	if not (xp_fraction is float or xp_fraction is int) or float(xp_fraction) < 0.0:
		load_errors.append("recipes.json commissions.xp_fraction must be a number >= 0")
	var days: Variant = commissions.get("days")
	if not (days is float or days is int) or int(days) < 1:
		load_errors.append("recipes.json commissions.days must be an integer >= 1")
	if commissions.has("max_price_fraction"):
		var fraction: Variant = commissions["max_price_fraction"]
		if not (fraction is float or fraction is int) or float(fraction) <= 0.0 or float(fraction) > 1.0:
			load_errors.append("recipes.json commissions.max_price_fraction must be a number in (0, 1]")


func _validate_home_meals() -> void:
	var seen := {}
	for meal: Dictionary in home_meals:
		var id := String(meal.get("id", ""))
		if id == "" or seen.has(id) or String(meal.get("name", "")) == "":
			load_errors.append("recipes.json home_meals needs a unique id and a name (got '%s')" % id)
		seen[id] = true
		if int(meal.get("days", 0)) < 1:
			load_errors.append("Home meal '%s' needs days >= 1" % id)
		var ingredients: Dictionary = meal.get("ingredients", {})
		if ingredients.is_empty():
			load_errors.append("Home meal '%s' has no ingredients" % id)
		for item_id: Variant in ingredients:
			if not items.has(String(item_id)) or int(ingredients[item_id]) < 1:
				load_errors.append("Home meal '%s' has a bad ingredient '%s'" % [id, item_id])
		var output: Dictionary = meal.get("output", {})
		if not items.has(String(output.get("item", ""))) or int(output.get("count", 0)) < 1:
			load_errors.append("Home meal '%s' has a bad output" % id)
			continue
		var buff: Dictionary = items[String(output["item"])].get("effects", {}).get("buff", {})
		if buff.is_empty():
			continue
		var days := int(buff.get("days", 0))
		if days < 1 or days > 7:
			load_errors.append("Home meal '%s' buff must last 1-7 days" % id)
		var mults: Dictionary = buff.get("mults", {})
		for stat: Variant in mults:
			if float(mults[stat]) > 0.15:
				load_errors.append("Home meal '%s' buff %s is above +0.15" % [id, stat])


func _validate_recipes() -> void:
	var markup: Variant = alchemy.get("crafted_sell_markup", 1.3)
	if not (markup is float or markup is int) or float(markup) < 1.0:
		load_errors.append("recipes.json alchemy.crafted_sell_markup must be a number >= 1")
	_validate_commissions()
	_validate_home_meals()
	for recipe: Dictionary in recipes.values():
		var id: String = recipe["id"]
		if not professions.has(recipe.get("profession", "")):
			load_errors.append("Recipe '%s' has unknown profession '%s'" % [id, recipe.get("profession", "")])
		var min_rank := int(recipe.get("min_rank", 0))
		if min_rank < 0 or min_rank >= profession_rank_names.size():
			load_errors.append("Recipe '%s' has invalid min_rank %d" % [id, min_rank])
		if int(recipe.get("days", 0)) <= 0:
			load_errors.append("Recipe '%s' needs days > 0" % id)
		var ingredients: Dictionary = recipe.get("ingredients", {})
		if ingredients.is_empty():
			load_errors.append("Recipe '%s' has no ingredients" % id)
		for item_id in ingredients:
			if not items.has(item_id):
				load_errors.append("Recipe '%s' uses unknown item '%s'" % [id, item_id])
			if int(ingredients[item_id]) <= 0:
				load_errors.append("Recipe '%s' needs a positive count of '%s'" % [id, item_id])
		var output: Dictionary = recipe.get("output", {})
		if not items.has(output.get("item", "")):
			load_errors.append("Recipe '%s' outputs unknown item '%s'" % [id, output.get("item", "")])
		if int(output.get("count", 1)) <= 0:
			load_errors.append("Recipe '%s' needs output count > 0" % id)
		if recipe.has("great_output"):
			var great: Dictionary = recipe["great_output"]
			if not items.has(great.get("item", "")):
				load_errors.append("Recipe '%s' great_output is unknown item '%s'" % [id, great.get("item", "")])
			if int(great.get("count", 1)) <= 0:
				load_errors.append("Recipe '%s' needs great_output count > 0" % id)
		if recipe.has("starter") and typeof(recipe["starter"]) != TYPE_BOOL:
			load_errors.append("Recipe '%s' starter must be true or false" % id)
	for item: Dictionary in items.values():
		var recipe_id: String = item.get("effects", {}).get("learn_recipe", "")
		if recipe_id != "" and not recipes.has(recipe_id):
			load_errors.append("Item '%s' teaches unknown recipe '%s'" % [item["id"], recipe_id])


## WU-481: minimum distance from a travel signpost to any npc_spot.
const SIGNPOST_CLEAR := 40.0


## WU-481: npc_spots (and the npc spots of NPCs living in the region, checked by the caller) must be >= SIGNPOST_CLEAR from every travel place.
static func signpost_clearance_errors(region: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	for spot: Variant in region.get("npc_spots", []):
		if not (spot is Array and (spot as Array).size() == 2):
			continue
		var sp := Vector2(float(spot[0]), float(spot[1]))
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") != "travel":
				continue
			var pp: Array = place.get("pos", [0, 0])
			if sp.distance_to(Vector2(float(pp[0]), float(pp[1]))) < SIGNPOST_CLEAR:
				errors.append("Region '%s' npc_spot %s is within %d px of signpost '%s'" % [region["id"], spot, int(SIGNPOST_CLEAR), place.get("display_name", "")])
	return errors


## GFX-085: a region's festival_square must be [x, y] inside the map, 160 px clear of the map edges and 80 px clear of every place.
static func _festival_square_errors(region: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var sq: Variant = region["festival_square"]
	var rid := String(region["id"])
	if not (sq is Array and (sq as Array).size() == 2 and ((sq as Array)[0] is float or (sq as Array)[0] is int) and ((sq as Array)[1] is float or (sq as Array)[1] is int)):
		errors.append("Region '%s' festival_square must be [x, y]" % rid)
		return errors
	var pos := Vector2(float(sq[0]), float(sq[1]))
	var size: Array = region.get("map", {}).get("size", [1600, 1000])
	if pos.x < 0.0 or pos.y < 0.0 or pos.x > float(size[0]) or pos.y > float(size[1]):
		errors.append("Region '%s' festival_square is outside the map" % rid)
	elif pos.x < 160.0 or pos.y < 160.0 or pos.x > float(size[0]) - 160.0 or pos.y > float(size[1]) - 160.0:
		errors.append("Region '%s' festival_square is within 160 px of the map edge" % rid)
	for place: Dictionary in region.get("places", []):
		var pp: Array = place.get("pos", [0, 0])
		if pos.distance_to(Vector2(float(pp[0]), float(pp[1]))) < 80.0:
			errors.append("Region '%s' festival_square is within 80 px of '%s'" % [rid, place.get("display_name", "")])
	return errors


## FOLK-046: family.folk_news {min_favor, lines {sect_join, promotion, breakthrough, wedding, contest (FOLK-049)} plus optional *_demonic}: each pool 1+ strings of 1-160 chars.
## GUIDE-299: family.home_call {max_route_days >= 1, season_days_left >= 1} (optional).
func _validate_home_call() -> void:
	var cfg: Dictionary = family.get("home_call", {})
	if cfg.is_empty():
		return
	if int(cfg.get("max_route_days", 0)) < 1 or int(cfg.get("season_days_left", 0)) < 1:
		load_errors.append("family.home_call needs max_route_days >= 1 and season_days_left >= 1")


## FOLK-055: family.friend_invite {min_favor 0..100, min_player_rank >= 0, favor >= 0}.
func _validate_friend_invite() -> void:
	var cfg: Dictionary = family.get("friend_invite", {})
	if cfg.is_empty():
		load_errors.append("family.friend_invite is required")
		return
	if int(cfg.get("min_favor", -1)) < 0 or int(cfg.get("min_favor", -1)) > 100:
		load_errors.append("family.friend_invite.min_favor must be 0..100")
	if int(cfg.get("min_player_rank", -1)) < 0 or int(cfg.get("favor", -1)) < 0:
		load_errors.append("family.friend_invite needs min_player_rank >= 0 and favor >= 0")


## FOLK-054: family.friend_aid {min_favor 0..100, cooldown_days >= 1, expire_days >= 1, favor >= 0, odds_bonus 0..0.5, aid_items {"<realm index>": [item ids]}}.
func _validate_friend_aid() -> void:
	var cfg: Dictionary = family.get("friend_aid", {})
	if cfg.is_empty():
		load_errors.append("family.friend_aid is required")
		return
	if int(cfg.get("min_favor", -1)) < 0 or int(cfg.get("min_favor", -1)) > 100:
		load_errors.append("family.friend_aid.min_favor must be 0..100")
	if int(cfg.get("cooldown_days", 0)) < 1 or int(cfg.get("expire_days", 0)) < 1 or int(cfg.get("favor", -1)) < 0:
		load_errors.append("family.friend_aid needs cooldown_days >= 1, expire_days >= 1, favor >= 0")
	var odds := float(cfg.get("odds_bonus", -1.0))
	if odds < 0.0 or odds > 0.5:
		load_errors.append("family.friend_aid.odds_bonus must be 0..0.5")
	if int(cfg.get("thanks_days", 0)) < 1 or int(cfg.get("thanks_favor", -1)) < 0:
		load_errors.append("family.friend_aid needs thanks_days >= 1 and thanks_favor >= 0")
	var thanks: Variant = cfg.get("thanks_items", {})
	if not thanks is Dictionary:
		load_errors.append("family.friend_aid.thanks_items must be a dictionary")
	else:
		for key: String in thanks:
			var tpool: Variant = thanks[key]
			if not key.is_valid_int() or int(key) < 2 or int(key) >= realms.size() or not tpool is Array or (tpool as Array).is_empty():
				load_errors.append("family.friend_aid.thanks_items.%s needs a realm index of 2 or more and items" % key)
				continue
			for item_id: Variant in tpool:
				if not items.has(String(item_id)):
					load_errors.append("family.friend_aid.thanks_items.%s: unknown item '%s'" % [key, item_id])
	var by_realm: Variant = cfg.get("aid_items", {})
	if not by_realm is Dictionary or (by_realm as Dictionary).is_empty():
		load_errors.append("family.friend_aid.aid_items needs at least one realm")
		return
	for key: String in by_realm:
		if not key.is_valid_int() or int(key) < 2 or int(key) >= realms.size():
			load_errors.append("family.friend_aid.aid_items key '%s' must be a realm index of 2 or more" % key)
		var pool: Variant = by_realm[key]
		if not pool is Array or (pool as Array).is_empty():
			load_errors.append("family.friend_aid.aid_items.%s needs at least one item" % key)
			continue
		for item_id: Variant in pool:
			if not items.has(String(item_id)):
				load_errors.append("family.friend_aid.aid_items.%s: unknown item '%s'" % [key, item_id])


func _validate_folk_news() -> void:
	var cfg: Dictionary = family.get("folk_news", {})
	if cfg.is_empty():
		return
	var mf: int = int(cfg.get("min_favor", -1))
	if mf < -100 or mf > 100:
		load_errors.append("family.folk_news.min_favor must be -100..100")
	for kind in ["sect_join", "promotion", "breakthrough", "wedding", "contest"]:
		var pool: Variant = cfg.get("lines", {}).get(kind, [])
		if not pool is Array or (pool as Array).is_empty():
			load_errors.append("family.folk_news.lines.%s needs at least one line" % kind)
			continue
		for l in pool:
			if not l is String or String(l) == "" or String(l).length() > 160:
				load_errors.append("family.folk_news.lines.%s entries must be strings of 1-160 chars" % kind)
	for key in ["own_days", "congratulate_favor"]:  # FOLK-050
		if cfg.has(key) and (not (cfg[key] is int or cfg[key] is float) or int(cfg[key]) <= 0):
			load_errors.append("family.folk_news.%s must be an int > 0" % key)
	if cfg.has("letter_favor") and (not (cfg["letter_favor"] is int or cfg["letter_favor"] is float) or int(cfg["letter_favor"]) < 0 or int(cfg["letter_favor"]) > 10):  # FOLK-059
		load_errors.append("family.folk_news.letter_favor must be an int 0-10")
	_validate_own_lines(cfg.get("own_fallback", {}), "family.folk_news.own_fallback", true)
	var small: Variant = cfg.get("small_news", {})  # FOLK-062
	if not small is Dictionary:
		load_errors.append("family.folk_news.small_news must be an object")
	elif not (small as Dictionary).is_empty():
		var sn: Dictionary = small
		if float(sn.get("chance", -1.0)) < 0.0 or float(sn.get("chance", 2.0)) > 1.0:
			load_errors.append("family.folk_news.small_news.chance must be 0..1")
		if int(sn.get("min_tier", 0)) < 0 or int(sn.get("min_tier", 0)) >= family.get("folk_tiers", []).size():
			load_errors.append("family.folk_news.small_news.min_tier must index folk_tiers")
		if not sn.get("kinds", null) is Dictionary or (sn["kinds"] as Dictionary).is_empty():
			load_errors.append("family.folk_news.small_news.kinds must be a non-empty object")
		else:
			for kind: String in sn["kinds"]:
				var row: Variant = sn["kinds"][kind]
				if not row is Dictionary or String(row.get("what", "")) == "" or String(row.get("news", "")) == "":
					load_errors.append("family.folk_news.small_news.kinds.%s needs what and news" % kind)
					continue
				var ls: Variant = row.get("lines", [])
				if not ls is Array or (ls as Array).is_empty() or (ls as Array).size() > 3:
					load_errors.append("family.folk_news.small_news.kinds.%s.lines needs 1-3 lines" % kind)
	for id: String in npcs:
		var tl: Variant = npcs[id].get("thanks_line", "")  # WU-642
		if not tl is String or String(tl).length() > 120:
			load_errors.append("npcs.%s.thanks_line must be a string of at most 120 chars" % id)
		_validate_own_lines(npcs[id].get("own_news_lines", {}), "npcs.%s.own_news_lines" % id, false)
	for kind in ["sect_join_demonic", "promotion_demonic", "contest_demonic"]:  # FOLK-048: optional wary lines for a demonic sect
		var dpool: Variant = cfg.get("lines", {}).get(kind, [])
		if not dpool is Array:
			load_errors.append("family.folk_news.lines.%s must be an array" % kind)
			continue
		for l in dpool:
			if not l is String or String(l) == "" or String(l).length() > 160:
				load_errors.append("family.folk_news.lines.%s entries must be strings of 1-160 chars" % kind)


## FOLK-050: own-news lines: keys qi_start / breakthrough, 1-3 strings of 1-140 chars (`required` = both keys present).
func _validate_own_lines(lines: Variant, label: String, required: bool) -> void:
	if not lines is Dictionary:
		load_errors.append("%s must be an object" % label)
		return
	if required:
		for k in ["qi_start", "breakthrough"]:
			if not (lines as Dictionary).has(k):
				load_errors.append("%s needs %s" % [label, k])
	for k: String in lines:
		if k != "qi_start" and k != "breakthrough":
			load_errors.append("%s: unknown key %s" % [label, k])
			continue
		var pool: Variant = lines[k]
		if not pool is Array or (pool as Array).is_empty() or (pool as Array).size() > 3:
			load_errors.append("%s.%s needs 1-3 lines" % [label, k])
			continue
		for l in pool:
			if not l is String or String(l) == "" or String(l).length() > 140:
				load_errors.append("%s.%s entries must be strings of 1-140 chars" % [label, k])


## SECT-032: a sect's optional `welcome` {line, items}: non-empty line <= 160 chars, 1-3 known items of 1-5 each, worth <= 60 stones.
func _validate_welcome(def: SectDef) -> void:
	if def.welcome.is_empty():
		return
	var line := String(def.welcome.get("line", ""))
	if line == "" or line.length() > 160:
		load_errors.append("Sect '%s' welcome line must be 1-160 characters" % def.id)
	var items: Dictionary = def.welcome.get("items", {})
	if items.size() > 3:
		load_errors.append("Sect '%s' welcome has more than 3 item kinds" % def.id)
	var value := 0
	for item_id: String in items:
		if not self.items.has(item_id):
			load_errors.append("Sect '%s' welcome has unknown item '%s'" % [def.id, item_id])
			continue
		var n := int(items[item_id])
		if n < 1 or n > 5:
			load_errors.append("Sect '%s' welcome item '%s' count must be 1-5" % [def.id, item_id])
		value += int(self.items[item_id].get("price", 0)) * n
	if value > 60:
		load_errors.append("Sect '%s' welcome items are worth %d stones (max 60)" % [def.id, value])
