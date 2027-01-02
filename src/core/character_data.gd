class_name CharacterData
extends RefCounted
## The full state of one character (the player, and later NPCs). Plain data:
## all rules that change it live in src/core/systems.

var id := "player"
var name := ""
## Identity (FAM-001). gender is a key of data/names.json "given_names" ("" = unknown, e.g. old saves).
var gender := ""
var surname := ""
var given_name := ""
## FOLK-027: day of the year (0-based) the player is said to be born; -1 = unrolled (old saves hash the name).
var birthday: int = -1
## Family links: character ids (the player is "player", NPCs use their GameState.npcs id).
var parents: Array[String] = []
var children: Array[String] = []
var spouses: Array[String] = []
## Spouse id -> rank id of that marriage (data/family.json, e.g. "wife", "concubine", "dao_companion").
var spouse_ranks: Dictionary = {}
## Ongoing pregnancy (FAM-003): {} or {"partner": other parent id, "days_left": int}. See Children.
var pregnancy: Dictionary = {}
## The mother's spousal rank to the father at birth ("" = unknown or adopted); used for heir priority.
var birth_rank := ""
## Training assigned by a parent (FAM-004): {} or {"assignment": id, "profession": id}. See Training.
var training: Dictionary = {}
## "pointers:<npc_id>" / "spar:<npc_id>" -> GameClock day last done (MENTOR-001).
var npc_action_days: Dictionary = {}
## Bloodline id (data/bloodlines.json, "" = none) and whether it has awakened (FAM-007).
var bloodline := ""
var bloodline_awakened := false
## NPC behavior. Empty/negative values fall back to the data/npcs.json def (see Npcs).
var home_region := ""
var cultivates := false
## Fraction of days spent cultivating; < 0 = unset.
var diligence := -1.0
## Proud NPCs refuse to become concubines (named NPCs can also set it in data/npcs.json).
var proud := false
var age_days := 0
var alive := true
## END-001: the player ascended and the game is over.
var ascended := false
var ascended_day := -1
var cause_of_death := ""
## Days since this NPC died (Npcs.simulate counts on; Npcs.prune uses it).
var dead_days := 0
var attributes: Dictionary = {}  # attribute id -> int
var spiritual_roots: Dictionary = {}  # element id -> purity (int)
var realm_index := 0
var stage := 0
var qi := 0.0
## SIM-206: all qi ever gained, and up to 4 `[day, total]` marks ~30 days apart for the sheet's recent-pace forecast.
var qi_earned_total := 0.0
var qi_pace_marks: Array = []
## Bonus added to the next breakthrough attempt, then reset (e.g. from pills).
var breakthrough_bonus := 0.0
## Realm id of the breakthrough pill taken for the next attempt, "" if none (herbs don't set it).
var breakthrough_pill := ""
## HEART-001: one-shot bonus (or penalty) from the heart vision, reset by the attempt.
var heart_bonus := 0.0
## Realm index whose heart vision the player has faced this life (-1 = none).
var heart_seen_realm := -1
## Failed major breakthroughs since the last success (FOUND-003): each adds a small
## bonus to the next attempt (see realms.json failure_bonus).
var breakthrough_failures: int = 0
var alignment := 0
var professions: Dictionary = {}  # profession id -> {"rank": int, "xp": float}
## Empty = rogue cultivator. Otherwise {"id": String, "rank": int, "contribution": int, "spent": int (optional)}.
## contribution is lifetime earned (drives rank); spent is what went to the sect shop (Sects.contribution_balance).
var sect: Dictionary = {}
## SECT-043: the year of the last outer-sect contest entered (-1 = never); kept when the sect is left.
var last_contest_year: int = -1
## SECT-048: the contest record that outlives the sect: {best_round, last_year, sect (id of the last full win)}; {} = none.
var contest_record: Dictionary = {}
## SECT-052: {"outer": year, "inner": year} of the last contest entered per kind.
var contest_years: Dictionary = {}
var inventory: Dictionary = {}  # item id -> count
## Equipped artifacts: slot (Equipment.SLOTS) -> item id. Equipped items are not in inventory.
var equipment: Dictionary = {}
var techniques: Dictionary = {}  # technique id -> {"level": int, "xp": float}
## Active main cultivation method (a known "method" technique); "" = the starter method.
var main_method := ""
## GUIDE-317: the combat style that carried the player's last fight ("" = none yet); optional key, old saves load as "".
var last_style := ""
## Recipe ids learned from scrolls (data/recipes.json "starter" recipes are known without learning).
var known_recipes: Array[String] = []
var injuries: Dictionary = {}  # injury id -> days left to heal
## Temporary combat buffs: buff id -> {"name", "days", "mults": {stat: fraction}} (see Buffs).
var buffs: Dictionary = {}
## Dao insights: insight id -> {"level": int, "progress": float} (see Dao).
var dao: Dictionary = {}
## Combat talisman item ids burned automatically in fights (see CombatTalismans).
var readied_talismans: Array[String] = []
## Tamed spirit beast ids (data/beasts.json), BEAST-001.
var companions: Array[String] = []
## Growth xp per companion beast id (Beasts, BEAST-001d).
var companion_xp: Dictionary = {}
## Years of lifespan burned for power (forbidden arts, demonic pills); see Cultivation.lifespan_years.
var lifespan_spent_years := 0
## Years of lifespan gained from longevity pills and treasures.
var lifespan_bonus_years := 0
## Creation Artifact lives left (-1 = not yet initialised, see CreationArtifact.ensure).
var artifact_lives := -1
## Lives bought with spirit stones so far (raises the next recharge cost).
var artifact_recharges := 0
## Bound anchor ids (data/regions.json "anchor_id"), most recently bound last.
var anchors: Array[String] = []
## Item ids whose one-time binding cost has been paid (equip
## `alignment_on_first_equip`, LIFE-001g), so it is never charged twice.
var bound_artifacts: Array[String] = []
## Region ids the character has set foot in (TRAV-001), in order of arrival.
var visited_regions: Array[String] = []
## Seasons in which the player gathered a season-only herb (SEASON-003).
var seasonal_gathers: Array[String] = []
## SEASON-005: the village's seasonal tasks {season_key, progress: {task_id: n}, done}.
var season_tasks: Dictionary = {}
## SEASON-006: season keys whose three village tasks were finished (unique).
var seasons_completed: Array[String] = []
## Cultivators whose cultivation this character has devoured (Devouring, DEM-001).
var devoured := 0
## Id of the player's named rival NPC (Rivals, RIV-002), "" if none.
var rival := ""
## Claimed cave abode id (data/regions.json "abodes"), "" if none (Abodes).
var abode := ""
## Great-beast trophies hung on the home's wall, at most Trophies.MAX_HUNG (WILD-022).
var hung_trophies: Array[String] = []
## Items kept in the abode's storage chest: item id -> count.
var abode_storage: Dictionary = {}
## Item id of the array set up at the abode (items.json `array`), "" if none (G-006).
var abode_array := ""
## Times each random encounter was met: encounter id -> count (ENC-003, fades familiar sights).
var encounter_counts: Dictionary = {}
var encounter_last_day: Dictionary = {}  # ENC-010: encounter id -> total day last met
## Days spent exploring each region: region id -> days (EXPL-001, unlocks `min_explores` encounters).
var explore_days: Dictionary = {}
## Local renown: region id -> int (RENOWN-001).
var renown: Dictionary = {}
## The active bounty hunt {id, until_day} ({} = none) and the day each bounty can be taken again (BOUNTY-001).
var bounty: Dictionary = {}
var bounty_cooldowns: Dictionary = {}
## Creation Artifact energy fed from spirit stones and treasures (ArtifactFunctions).
var artifact_energy := 0
## Unlocked artifact function ids (data/artifact.json "functions").
var artifact_functions: Array[String] = []
## Items kept in the artifact's storage space: item id -> count. Never lost.
var artifact_storage: Dictionary = {}
## ART-009: enemy ids whose first defeat already fed the artifact (id -> true).
var artifact_won: Dictionary = {}
## ART-009: progress already credited to the artifact: {realm, stage, discoveries, floors}. Empty = not started.
var artifact_marks: Dictionary = {}
## ART-010: artifact whisper moments already spoken this life (moment -> true).
var artifact_spoke: Dictionary = {}
## ART-011: the last few things that fed the artifact: [{day, source, amount}], newest last.
var artifact_gains: Array = []
## Spirit garden plots in the inner world (SpiritGarden, ART-004): [{item, days_left}].
var garden: Array = []
## Rented village field plots (FieldPlots, FARM-001): place key -> {paid_until, crops: [{item, days_left}]}.
var field_plots: Dictionary = {}
## Sect mission id -> age_days when it may be taken again (Sects missions).
var mission_cooldowns: Dictionary = {}
## Sect mission id -> age_days of the last lost fight, cleared when it is completed (MISS-001).
var mission_losses: Dictionary = {}
## Open crafting orders (PROF-001, Commissions): [{profession, recipe, item, count, reward, xp, due_day}].
var commissions: Array = []
var life_stats: Dictionary = {}  # LifeStats key -> count
var wins_by_foe: Dictionary = {}  # GUIDE-240: enemy id -> fights won against it (saved)
var ring_watched_year: int = -1  # SIM-438: the year you last watched the outer disciples spar before the contest (saved)
var watched_foes: Array[String] = []  # SIM-430: enemy ids whose contest bouts you watched from the stands (saved)
var fought_foes: Dictionary = {}  # SIM-409: enemy id -> true after a draw or escape (saved)
var losses_by_foe: Dictionary = {}  # SIM-404: enemy id -> fights lost against it (saved)
var year_start_stats: Dictionary = {}  # life_stats at the last new year (YEAR-001)
var year_start_year: int = 0  # the year the snapshot was taken in (YEAR-002); 0 = unknown (old saves)
var last_meditated_day: int = -1  # GameClock day the last cultivation ended (GUIDE-057); -1 = never/unknown
var year_start_realm: String = ""  # realm label then; "" = no snapshot yet
var season_start_sets: int = -1  # seasons_completed.size() at the last season start; -1 = unknown (GUIDE-224)
var season_start_stats: Dictionary = {}  # life_stats at the last season start (SEASON-012)
var season_start_day: int = -1  # GameClock day of that snapshot; -1 = none yet (old saves)
var milestones: Array[String] = []  # earned Milestones ids
var craft_clients: Dictionary = {}  # SIM-431: giver context -> finished craft jobs
var deed_days: Dictionary = {}  # deed id -> GameClock day it was last done
## Inheritance id -> trial stages passed (W-006, Inheritances).
var trial_progress: Dictionary = {}
## Sect id -> reputation with that sect (Reputation system; missing = start value).
var reputation: Dictionary = {}
## Karma (RIV-001): NPC id -> how much that NPC hates / owes this character (0-100, see Karma).
var grudges: Dictionary = {}
var gratitude: Dictionary = {}
## Recent letters from friends (LETTER-001): "Name: text" lines, newest last.
var letters: Array[String] = []
## World day the newest letter arrived (GUIDE-018); -1 when unknown (older saves).
var letter_day: int = -1
## Open requests made in letters (LETTER-003): {npc_id, item, count, until, favor, effects}.
var letter_requests: Array[Dictionary] = []
## World day each generated villager last gave the player a gift (FOLK-002): npc id -> day.
var folk_gift_day: Dictionary = {}
## Highest friendship tier already celebrated per villager (FOLK-007): npc id -> tier index; seeded once on old saves.
var folk_tier_seen: Dictionary = {}
## FOLK-046: villagers with a pending reaction to your sect news: npc id -> "sect_join" | "promotion".
var folk_news: Dictionary = {}
## FOLK-050: friends' own news, npc_id -> {kind, realm, day, told}. See FolkNews.queue_own.
var friend_news: Dictionary = {}
## FOLK-053: npc_id -> realm_index last known to the player (see FolkNews.catch_up).
var friend_news_realm: Dictionary = {}
## FOLK-054: open requests from friends at their gate, npc_id -> {realm, item, day} (FriendAid).
var friend_aid: Dictionary = {}
## FOLK-056: thanks gifts waiting to be delivered, npc_id -> {gift, aid_item, day} (see FriendAid.queue_thanks).
var friend_thanks: Dictionary = {}
## FOLK-054 (NPCs): one-use breakthrough odds from the player's aid, and days spent waiting at the gate.
var aid_bonus: float = 0.0
var aid_wait: int = 0
var lessons_taught: Dictionary = {}  # FOLK-020: "<npc_id>:<index>" -> day
## Friend scenes already shown (FOLK-013) and the day the last one played.
var scenes_seen: Array[String] = []
var scene_day: int = -1
var folk_tiers_seeded: bool = false
## Fishing skill (FISH-003): one point per trip, two for a rare catch.
var fishing_xp: int = 0
## Angler's log (FISH-004): fish item id -> times caught.
var catch_log: Dictionary = {}
## Herb lore (GATHER-001): one point per gathering trip, two for a rare find.
var gather_xp: int = 0
## Herbalist's log (GATHER-002): herb item id -> units gathered.
var herb_log: Dictionary = {}
## Hunting log (WILD-004): enemy id -> map beasts of that kind beaten.
var hunt_log: Dictionary = {}
## Spoils each map-beast win dropped (WILD-005): enemy id -> {item id: count}.
var hunt_spoils: Dictionary = {}
## Great beasts slain (WILD-007): enemy id -> day of the first win (the trophy is given once).
var great_beasts: Dictionary = {}
## CAL-006: day (total days) -> label of the future days the player marked on the calendar.
var marked_days: Dictionary = {}
## Highest realm index a great beast kind was beaten in (GOAL-012): enemy id -> realm_index. Older saves have none.
var great_beast_realms: Dictionary = {}
## Market days on which the player sold a stall's wanted item (MARKET-009): place key -> days.
var market_regular: Dictionary = {}
## Home meals cooked (GOAL-006): meal id -> times cooked.
var cooked_meals: Dictionary = {}
## COOK-001: ids of taught home meals (recipes.json `taught`) the character has learned.
var known_dishes: Array[String] = []
## Forage pickups taken in a lifetime (FORAGE-005): drives the forager's eye tiers.
var forage_picks: int = 0
## World day each generated villager last came to visit and shared tea with the player (WORLD-007): npc id -> day.
var folk_visit_day: Dictionary = {}
## Friend asked to join today's fight (FOLK-005): {npc, day} ({} = none); and the day each was last asked.
var folk_companion: Dictionary = {}
var folk_companion_day: Dictionary = {}
## Friend's prices from letters (SHOP-001): region id -> {"mult": float, "until": int world day}.
var shop_deals: Dictionary = {}
## Secret realm id -> {"opening": int, "floor": int}: floors cleared in that opening (see SecretRealms).
var secret_realms: Dictionary = {}
## Secret realm ids whose inheritance this character received (once per life, W-005d).
var inheritances: Array[String] = []
## Body tempering stages reached (data/body_tempering.json, BodyTempering); 0 = untempered.
var body_stage := 0
## SIM-396: standing fight tactic id (enemies.json tactics); "steady" = the plain numbers.
var combat_tactic: String = "steady"


func attribute(attr_id: String) -> int:
	return int(attributes.get(attr_id, 0))


@warning_ignore("integer_division")
func age_years() -> int:
	return age_days / Calendar.DAYS_PER_YEAR


func is_rogue() -> bool:
	return sect.is_empty()


func item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))


func add_item(item_id: String, amount: int) -> void:
	var total := item_count(item_id) + amount
	if total <= 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = total


func to_dict() -> Dictionary:
	return {
		"id": id,
		"name": name,
		"gender": gender,
		"surname": surname,
		"given_name": given_name,
		"birthday": birthday,
		"parents": parents.duplicate(),
		"children": children.duplicate(),
		"spouses": spouses.duplicate(),
		"spouse_ranks": spouse_ranks.duplicate(),
		"pregnancy": pregnancy.duplicate(),
		"birth_rank": birth_rank,
		"training": training.duplicate(),
		"npc_action_days": npc_action_days.duplicate(),
		"bloodline": bloodline,
		"bloodline_awakened": bloodline_awakened,
		"home_region": home_region,
		"cultivates": cultivates,
		"diligence": diligence,
		"proud": proud,
		"age_days": age_days,
		"alive": alive,
		"ascended": ascended,
		"ascended_day": ascended_day,
		"cause_of_death": cause_of_death,
		"dead_days": dead_days,
		"attributes": attributes.duplicate(),
		"spiritual_roots": spiritual_roots.duplicate(),
		"realm_index": realm_index,
		"stage": stage,
		"qi": qi,
		"qi_earned_total": qi_earned_total,
		"qi_pace_marks": qi_pace_marks.duplicate(true),
		"breakthrough_bonus": breakthrough_bonus,
		"breakthrough_pill": breakthrough_pill,
		"heart_bonus": heart_bonus,
		"heart_seen_realm": heart_seen_realm,
		"breakthrough_failures": breakthrough_failures,
		"alignment": alignment,
		"professions": professions.duplicate(true),
		"sect": sect.duplicate(),
		"last_contest_year": last_contest_year,
		"contest_record": contest_record.duplicate(true),
		"contest_years": contest_years.duplicate(),
		"inventory": inventory.duplicate(),
		"equipment": equipment.duplicate(),
		"techniques": techniques.duplicate(true),
		"main_method": main_method,
		"last_style": last_style,
		"known_recipes": known_recipes.duplicate(),
		"injuries": injuries.duplicate(),
		"buffs": buffs.duplicate(true),
		"dao": dao.duplicate(true),
		"readied_talismans": readied_talismans.duplicate(),
		"companions": companions.duplicate(),
		"companion_xp": companion_xp.duplicate(),
		"lifespan_spent_years": lifespan_spent_years,
		"lifespan_bonus_years": lifespan_bonus_years,
		"artifact_lives": artifact_lives,
		"artifact_recharges": artifact_recharges,
		"anchors": anchors.duplicate(),
		"artifact_energy": artifact_energy,
		"artifact_functions": artifact_functions.duplicate(),
		"artifact_storage": artifact_storage.duplicate(),
		"artifact_won": artifact_won.duplicate(),
		"artifact_marks": artifact_marks.duplicate(),
		"artifact_spoke": artifact_spoke.duplicate(),
		"artifact_gains": artifact_gains.duplicate(true),
		"garden": garden.duplicate(true),
		"field_plots": field_plots.duplicate(true),
		"mission_cooldowns": mission_cooldowns.duplicate(),
		"mission_losses": mission_losses.duplicate(),
		"deed_days": deed_days.duplicate(),
		"craft_clients": craft_clients.duplicate(),
		"life_stats": life_stats.duplicate(),
		"wins_by_foe": wins_by_foe.duplicate(),
		"losses_by_foe": losses_by_foe.duplicate(),
		"fought_foes": fought_foes.duplicate(),
		"watched_foes": watched_foes.duplicate(),
		"ring_watched_year": ring_watched_year,
		"year_start_stats": year_start_stats.duplicate(),
		"year_start_year": year_start_year,
		"last_meditated_day": last_meditated_day,
		"year_start_realm": year_start_realm,
		"season_start_stats": season_start_stats.duplicate(),
		"season_start_sets": season_start_sets,
		"season_start_day": season_start_day,
		"commissions": commissions.duplicate(true),
		"milestones": milestones.duplicate(),
		"trial_progress": trial_progress.duplicate(),
		"reputation": reputation.duplicate(),
		"bound_artifacts": bound_artifacts.duplicate(),
		"visited_regions": visited_regions.duplicate(),
		"seasonal_gathers": seasonal_gathers.duplicate(),
		"season_tasks": season_tasks.duplicate(true),
		"seasons_completed": seasons_completed.duplicate(),
		"devoured": devoured,
		"rival": rival,
		"abode": abode,
		"abode_storage": abode_storage.duplicate(),
		"hung_trophies": hung_trophies.duplicate(),
		"grudges": grudges.duplicate(),
		"gratitude": gratitude.duplicate(),
		"letters": letters.duplicate(),
		"letter_day": letter_day,
		"letter_requests": letter_requests.duplicate(true),
		"folk_gift_day": folk_gift_day.duplicate(),
		"fishing_xp": fishing_xp,
		"catch_log": catch_log.duplicate(),
		"hunt_log": hunt_log.duplicate(),
		"hunt_spoils": hunt_spoils.duplicate(true),
		"great_beasts": great_beasts.duplicate(),
		"marked_days": marked_days.duplicate(),
		"great_beast_realms": great_beast_realms.duplicate(),
		"market_regular": market_regular.duplicate(),
		"cooked_meals": cooked_meals.duplicate(),
		"known_dishes": known_dishes.duplicate(),
		"forage_picks": forage_picks,
		"gather_xp": gather_xp,
		"herb_log": herb_log.duplicate(),
		"folk_visit_day": folk_visit_day.duplicate(),
		"folk_tier_seen": folk_tier_seen.duplicate(),
		"folk_news": folk_news.duplicate(),
		"friend_news": friend_news.duplicate(true),
		"friend_news_realm": friend_news_realm.duplicate(),
		"friend_aid": friend_aid.duplicate(true),
		"friend_thanks": friend_thanks.duplicate(true),
		"aid_bonus": aid_bonus,
		"aid_wait": aid_wait,
		"lessons_taught": lessons_taught.duplicate(),
		"scenes_seen": scenes_seen.duplicate(),
		"scene_day": scene_day,
		"folk_tiers_seeded": folk_tiers_seeded,
		"folk_companion": folk_companion.duplicate(),
		"folk_companion_day": folk_companion_day.duplicate(),
		"shop_deals": shop_deals.duplicate(true),
		"secret_realms": secret_realms.duplicate(true),
		"inheritances": inheritances.duplicate(),
		"body_stage": body_stage,
		"combat_tactic": combat_tactic,
		"abode_array": abode_array,
		"encounter_counts": encounter_counts.duplicate(),
		"encounter_last_day": encounter_last_day.duplicate(),
		"explore_days": explore_days.duplicate(),
		"renown": renown.duplicate(),
		"bounty": bounty.duplicate(),
		"bounty_cooldowns": bounty_cooldowns.duplicate(),
	}


static func from_dict(d: Dictionary) -> CharacterData:
	var c := CharacterData.new()
	c.id = d.get("id", "player")
	c.name = d.get("name", "")
	c.gender = String(d.get("gender", ""))
	c.surname = String(d.get("surname", ""))
	c.given_name = String(d.get("given_name", ""))
	c.birthday = int(d.get("birthday", -1))
	c.parents = _strings(d.get("parents", []))
	c.children = _strings(d.get("children", []))
	c.spouses = _strings(d.get("spouses", []))
	var saved_ranks: Dictionary = d.get("spouse_ranks", {})
	for spouse_id in saved_ranks:
		c.spouse_ranks[String(spouse_id)] = String(saved_ranks[spouse_id])
	var saved_pregnancy: Dictionary = d.get("pregnancy", {})
	if not saved_pregnancy.is_empty():
		c.pregnancy = {"partner": String(saved_pregnancy.get("partner", "")), "days_left": int(saved_pregnancy.get("days_left", 0))}
	c.birth_rank = String(d.get("birth_rank", ""))
	var saved_training: Dictionary = d.get("training", {})
	for key in saved_training:
		c.training[String(key)] = String(saved_training[key])
	var saved_actions: Dictionary = d.get("npc_action_days", {})
	for key in saved_actions:
		c.npc_action_days[String(key)] = int(saved_actions[key])
	c.bloodline = String(d.get("bloodline", ""))
	c.bloodline_awakened = bool(d.get("bloodline_awakened", false))
	c.home_region = String(d.get("home_region", ""))
	c.cultivates = bool(d.get("cultivates", false))
	c.diligence = float(d.get("diligence", -1.0))
	c.proud = bool(d.get("proud", false))
	c.age_days = int(d.get("age_days", 0))
	c.alive = bool(d.get("alive", true))
	c.ascended = bool(d.get("ascended", false))
	c.ascended_day = int(d.get("ascended_day", -1))
	c.cause_of_death = d.get("cause_of_death", "")
	c.dead_days = int(d.get("dead_days", 0))
	c.attributes = _int_values(d.get("attributes", {}))
	c.spiritual_roots = _int_values(d.get("spiritual_roots", {}))
	c.realm_index = int(d.get("realm_index", 0))
	c.stage = int(d.get("stage", 0))
	c.qi = float(d.get("qi", 0))
	c.qi_earned_total = float(d.get("qi_earned_total", 0.0))
	for mark: Variant in d.get("qi_pace_marks", []):
		if mark is Array and (mark as Array).size() == 2:
			c.qi_pace_marks.append([int(mark[0]), float(mark[1])])
	c.breakthrough_bonus = float(d.get("breakthrough_bonus", 0))
	c.breakthrough_pill = String(d.get("breakthrough_pill", ""))
	c.heart_bonus = float(d.get("heart_bonus", 0.0))
	c.heart_seen_realm = int(d.get("heart_seen_realm", -1))
	c.breakthrough_failures = int(d.get("breakthrough_failures", 0))
	c.alignment = int(d.get("alignment", 0))
	var profs: Dictionary = d.get("professions", {})
	for prof_id in profs:
		c.professions[prof_id] = {"rank": int(profs[prof_id].get("rank", 0)), "xp": float(profs[prof_id].get("xp", 0))}
	var s: Dictionary = d.get("sect", {})
	c.last_contest_year = int(d.get("last_contest_year", int(s.get("contest_year", -1))))
	var cr: Dictionary = d.get("contest_record", {})
	if cr.has("best_round"):
		cr = {"outer": cr}  # SECT-052: an old flat record was the outer contest's
	for kind: String in ["outer", "inner"]:
		if cr.get(kind) is Dictionary:
			var r: Dictionary = cr[kind]
			c.contest_record[kind] = {"best_round": int(r.get("best_round", 0)), "last_year": int(r.get("last_year", -1)), "sect": String(r.get("sect", ""))}
			if r.has("last_day"):  # SIM-146: the latest contest's day, rounds won and beating foe (absent in older saves: -1, 0, "")
				c.contest_record[kind]["last_day"] = int(r["last_day"])
				c.contest_record[kind]["last_rounds_won"] = int(r.get("last_rounds_won", 0))
				c.contest_record[kind]["last_foe"] = String(r.get("last_foe", ""))
			if r.has("wins"):  # WU-633: per-kind wins (absent in older saves, see Sects.kind_wins)
				c.contest_record[kind]["wins"] = int(r["wins"])
	var cy: Dictionary = d.get("contest_years", {})
	for kind: String in cy:
		c.contest_years[kind] = int(cy[kind])
	if not d.has("contest_years") and c.last_contest_year >= 0:
		c.contest_years["outer"] = c.last_contest_year
	if not s.is_empty():
		c.sect = {"id": String(s.get("id", "")), "rank": int(s.get("rank", 0)), "contribution": int(s.get("contribution", 0))}
		if s.has("spent"):
			c.sect["spent"] = int(s["spent"])
		if s.has("month_earned"):
			c.sect["month_earned"] = int(s["month_earned"])
		if s.has("lecture_month"):
			c.sect["lecture_month"] = int(s["lecture_month"])
		if s.has("outing_year"):
			c.sect["outing_year"] = int(s["outing_year"])
		if s.has("year_end_year"):
			c.sect["year_end_year"] = int(s["year_end_year"])
		if s.has("reported"):
			c.sect["reported"] = bool(s["reported"])
		if s.has("duty_grace"):
			c.sect["duty_grace"] = bool(s["duty_grace"])
		if s.has("lecture_gift_taken"):  # QA-293: was dropped on load, so the first-lecture gift could be taken again
			c.sect["lecture_gift_taken"] = bool(s["lecture_gift_taken"])
		if s.has("trial_losses"):  # QA-293: the lessons from lost promotion trials
			c.sect["trial_losses"] = int(s["trial_losses"])
	c.inventory = _int_values(d.get("inventory", {}))
	c.injuries = _int_values(d.get("injuries", {}))
	var equipped: Dictionary = d.get("equipment", {})
	for slot in equipped:
		c.equipment[String(slot)] = String(equipped[slot])
	var saved_buffs: Dictionary = d.get("buffs", {})
	for buff_id in saved_buffs:
		var b: Dictionary = saved_buffs[buff_id]
		Buffs.add(c, String(buff_id), String(b.get("name", buff_id)), int(b.get("days", 0)), b.get("mults", {}))
	c.readied_talismans = _strings(d.get("readied_talismans", []))
	c.companions = _strings(d.get("companions", []))
	c.companion_xp = _int_values(d.get("companion_xp", {}))
	c.lifespan_spent_years = int(d.get("lifespan_spent_years", 0))
	c.lifespan_bonus_years = int(d.get("lifespan_bonus_years", 0))
	c.artifact_lives = int(d.get("artifact_lives", -1))
	c.artifact_recharges = int(d.get("artifact_recharges", 0))
	c.artifact_energy = int(d.get("artifact_energy", 0))
	c.artifact_functions = _strings(d.get("artifact_functions", []))
	c.artifact_storage = _int_values(d.get("artifact_storage", {}))
	c.artifact_won = (d.get("artifact_won", {}) as Dictionary).duplicate() if d.get("artifact_won", {}) is Dictionary else {}
	c.artifact_marks = _int_values(d.get("artifact_marks", {}))
	if d.get("artifact_gains", []) is Array:
		for g: Variant in d.get("artifact_gains", []):
			if g is Dictionary:
				c.artifact_gains.append({"day": int(g.get("day", 0)), "source": String(g.get("source", "")), "amount": int(g.get("amount", 0))})
	c.artifact_spoke = (d.get("artifact_spoke", {}) as Dictionary).duplicate() if d.get("artifact_spoke", {}) is Dictionary else {}
	for plot in d.get("garden", []):
		if plot is Dictionary:
			c.garden.append({"item": String(plot.get("item", "")), "days_left": int(plot.get("days_left", 0))})
	for plot_key in d.get("field_plots", {}):
		var saved: Variant = d["field_plots"][plot_key]
		if saved is Dictionary:
			var crops: Array = []
			for crop in saved.get("crops", []):
				if crop is Dictionary:
					var saved_crop := {"item": String(crop.get("item", "")), "days_left": int(crop.get("days_left", 0))}
					if crop.has("bonus_acc"):
						saved_crop["bonus_acc"] = float(crop["bonus_acc"])  # SEASON-008: the well's partial extra growing day
					crops.append(saved_crop)
			var entry := {"paid_until": int(saved.get("paid_until", 0)), "crops": crops}
			if saved.has("watered_day"):
				entry["watered_day"] = int(saved["watered_day"])
			if saved.has("expanded"):
				entry["expanded"] = bool(saved["expanded"])
			c.field_plots[String(plot_key)] = entry
	c.mission_cooldowns = _int_values(d.get("mission_cooldowns", {}))
	c.mission_losses = _int_values(d.get("mission_losses", {}))
	c.deed_days = _int_values(d.get("deed_days", {}))
	c.craft_clients = _int_values(d.get("craft_clients", {}))
	c.life_stats = _int_values(d.get("life_stats", {}))
	c.wins_by_foe = _int_values(d.get("wins_by_foe", {}))
	c.losses_by_foe = _int_values(d.get("losses_by_foe", {}))
	c.fought_foes = d.get("fought_foes", {}).duplicate()
	c.ring_watched_year = int(d.get("ring_watched_year", -1))
	c.watched_foes.clear()
	for w: Variant in d.get("watched_foes", []):
		c.watched_foes.append(String(w))
	c.year_start_stats = _int_values(d.get("year_start_stats", {}))
	c.year_start_year = int(d.get("year_start_year", 0))
	c.last_meditated_day = int(d.get("last_meditated_day", -1))
	c.year_start_realm = String(d.get("year_start_realm", ""))
	c.season_start_stats = _int_values(d.get("season_start_stats", {}))
	c.season_start_sets = int(d.get("season_start_sets", -1))
	c.season_start_day = int(d.get("season_start_day", -1))
	for order in d.get("commissions", []):
		if order is Dictionary:
			c.commissions.append({"profession": String(order.get("profession", "")), "recipe": String(order.get("recipe", "")),
				"item": String(order.get("item", "")), "count": int(order.get("count", 1)), "reward": int(order.get("reward", 1)),
				"xp": float(order.get("xp", 0.0)), "due_day": int(order.get("due_day", 0))})
	c.milestones = _strings(d.get("milestones", []))
	c.trial_progress = _int_values(d.get("trial_progress", {}))
	c.reputation = _int_values(d.get("reputation", {}))
	for item_id in d.get("bound_artifacts", []):
		c.bound_artifacts.append(String(item_id))
	for region_id in d.get("visited_regions", []):
		c.visited_regions.append(String(region_id))
	for season in d.get("seasonal_gathers", []):
		c.seasonal_gathers.append(String(season))
	for sk in d.get("seasons_completed", []):
		if not c.seasons_completed.has(String(sk)):
			c.seasons_completed.append(String(sk))
	var st: Variant = d.get("season_tasks", {})
	if st is Dictionary and not (st as Dictionary).is_empty():
		c.season_tasks = {"season_key": String(st.get("season_key", "")), "progress": _int_values(st.get("progress", {})), "done": bool(st.get("done", false))}
	c.devoured = int(d.get("devoured", 0))
	c.rival = String(d.get("rival", ""))
	c.abode = String(d.get("abode", ""))
	c.abode_storage = _int_values(d.get("abode_storage", {}))
	for t: Variant in d.get("hung_trophies", []):
		c.hung_trophies.append(String(t))
	c.grudges = _int_values(d.get("grudges", {}))
	c.gratitude = _int_values(d.get("gratitude", {}))
	for letter in d.get("letters", []):
		c.letters.append(String(letter))
	c.letter_day = int(d.get("letter_day", -1))
	c.folk_gift_day = _int_values(d.get("folk_gift_day", {}))
	c.fishing_xp = int(d.get("fishing_xp", 0))
	c.catch_log = _int_values(d.get("catch_log", {}))
	c.hunt_log = _int_values(d.get("hunt_log", {}))
	c.cooked_meals = _int_values(d.get("cooked_meals", {}))
	for dish: Variant in d.get("known_dishes", []):
		c.known_dishes.append(String(dish))
	c.forage_picks = int(d.get("forage_picks", 0))
	c.great_beasts = _int_values(d.get("great_beasts", {}))
	var saved_marks: Dictionary = d.get("marked_days", {})
	for k in saved_marks:
		c.marked_days[int(k)] = String(saved_marks[k])
	c.great_beast_realms = _int_values(d.get("great_beast_realms", {}))
	c.market_regular = _int_values(d.get("market_regular", {}))
	var hs: Variant = d.get("hunt_spoils", {})
	if hs is Dictionary:
		for k: Variant in hs:
			if hs[k] is Dictionary:
				c.hunt_spoils[String(k)] = _int_values(hs[k])
	c.gather_xp = int(d.get("gather_xp", 0))
	c.herb_log = _int_values(d.get("herb_log", {}))
	c.folk_visit_day = _int_values(d.get("folk_visit_day", {}))
	c.folk_tier_seen = _int_values(d.get("folk_tier_seen", {}))
	c.folk_news = _str_values(d.get("folk_news", {}))
	var fn: Variant = d.get("friend_news", {})
	if fn is Dictionary:  # FOLK-050: JSON turns the day into a float
		for id: String in fn:
			var e: Dictionary = fn[id]
			c.friend_news[id] = {"kind": String(e.get("kind", "")), "realm": String(e.get("realm", "")), "day": int(e.get("day", 0)), "told": bool(e.get("told", false))}
	c.friend_news_realm = _int_values(d.get("friend_news_realm", {}))
	var fa: Variant = d.get("friend_aid", {})
	if fa is Dictionary:
		for id: String in fa:
			var ae: Dictionary = fa[id]
			c.friend_aid[id] = {"realm": int(ae.get("realm", 0)), "item": String(ae.get("item", "")), "day": int(ae.get("day", 0))}
	var ft: Variant = d.get("friend_thanks", {})
	if ft is Dictionary:
		for id: String in ft:
			var te: Dictionary = ft[id]
			c.friend_thanks[id] = {"gift": String(te.get("gift", "")), "aid_item": String(te.get("aid_item", "")), "day": int(te.get("day", 0))}
	c.aid_bonus = float(d.get("aid_bonus", 0.0))
	c.aid_wait = int(d.get("aid_wait", 0))
	c.lessons_taught = _int_values(d.get("lessons_taught", {}))
	for sid in d.get("scenes_seen", []):
		c.scenes_seen.append(String(sid))
	c.scene_day = int(d.get("scene_day", -1))
	c.folk_tiers_seeded = bool(d.get("folk_tiers_seeded", false))
	var companion: Dictionary = d.get("folk_companion", {})
	if not companion.is_empty():
		c.folk_companion = {"npc": String(companion.get("npc", "")), "day": int(companion.get("day", -1))}
	c.folk_companion_day = _int_values(d.get("folk_companion_day", {}))
	for req in d.get("letter_requests", []):
		var entry: Dictionary = (req as Dictionary).duplicate(true)
		for key: String in ["count", "until", "favor"]:
			if entry.has(key):
				entry[key] = int(entry[key])
		var gifts: Dictionary = entry.get("effects", {}).get("items", {})
		for item_id: String in gifts:
			gifts[item_id] = int(gifts[item_id])
		c.letter_requests.append(entry)
	for region_id: String in d.get("shop_deals", {}):
		var deal: Dictionary = d["shop_deals"][region_id]
		c.shop_deals[region_id] = {"mult": float(deal["mult"]), "until": int(deal["until"])}
	c.body_stage = int(d.get("body_stage", 0))
	c.combat_tactic = String(d.get("combat_tactic", "steady"))
	var delves: Dictionary = d.get("secret_realms", {})
	for realm_id in delves:
		c.secret_realms[String(realm_id)] = {"opening": int(delves[realm_id].get("opening", -1)), "floor": int(delves[realm_id].get("floor", 0))}
	for realm_id in d.get("inheritances", []):
		c.inheritances.append(String(realm_id))
	c.abode_array = String(d.get("abode_array", ""))
	for enc_id in d.get("encounter_counts", {}):
		c.encounter_counts[String(enc_id)] = int(d["encounter_counts"][enc_id])
	for enc_id in d.get("encounter_last_day", {}):
		c.encounter_last_day[String(enc_id)] = int(d["encounter_last_day"][enc_id])
	for region_id in d.get("renown", {}):
		c.renown[String(region_id)] = int(d["renown"][region_id])
	for region_id in d.get("explore_days", {}):
		c.explore_days[String(region_id)] = int(d["explore_days"][region_id])
	var saved_bounty: Variant = d.get("bounty", {})
	if saved_bounty is Dictionary and not (saved_bounty as Dictionary).is_empty():
		c.bounty = {"id": String(saved_bounty.get("id", "")), "until_day": int(saved_bounty.get("until_day", 0))}
	for bounty_id in d.get("bounty_cooldowns", {}):
		c.bounty_cooldowns[String(bounty_id)] = int(d["bounty_cooldowns"][bounty_id])
	for anchor_id in d.get("anchors", []):
		c.anchors.append(String(anchor_id))
	for recipe_id in d.get("known_recipes", []):
		c.known_recipes.append(String(recipe_id))
	var saved_dao: Dictionary = d.get("dao", {})
	for insight_id in saved_dao:
		c.dao[String(insight_id)] = {"level": int(saved_dao[insight_id].get("level", 0)), "progress": float(saved_dao[insight_id].get("progress", 0))}
	c.main_method = String(d.get("main_method", ""))
	c.last_style = String(d.get("last_style", ""))
	var techs: Dictionary = d.get("techniques", {})
	for tech_id in techs:
		c.techniques[tech_id] = {"level": int(techs[tech_id].get("level", 1)), "xp": float(techs[tech_id].get("xp", 0))}
	return c


static func _strings(a: Array) -> Array[String]:
	var out: Array[String] = []
	for v in a:
		out.append(String(v))
	return out


static func _str_values(d: Dictionary) -> Dictionary:
	var out := {}
	for key in d:
		out[String(key)] = String(d[key])
	return out


## JSON turns every number into a float; restore ints for integer maps.
static func _int_values(d: Dictionary) -> Dictionary:
	var out := {}
	for key in d:
		out[key] = int(d[key])
	return out
