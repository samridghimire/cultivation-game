extends Node
## Owns the live game session: static data, the player, world flags and RNG.
##
## Player actions live here as thin wrappers: call a pure system in
## src/core/systems, post messages, advance time, emit EventBus signals.
## Keep rules out of this file; put them in the systems so they stay testable.

const BREAKTHROUGH_DAYS := 7
## Dialogue id (data/dialogue/) for generated NPCs without their own file.
const GENERIC_DIALOGUE := "generic_cultivator"
## World flag set once the intro event (data/artifact.json intro_event) has played.
const INTRO_EVENT_FLAG := "intro_event_seen"

var data: GameData
var wake_for_dates := true  # SKIP-001: long meditation wakes for dated things (tests switch it off; in play the wake_for_events setting also applies, WU-538)
var player: CharacterData
## Persistent world facts, e.g. {"villager_dead": true}.
var world_flags: Dictionary = {}
var buy_hints: Dictionary = {}  # SHOP-004: region id -> Array of item ids its hints named, newest first (max BUY_HINTS_PER_REGION; saved)
const BUY_HINTS_PER_REGION := 4
## The merchant whose shop is open (set by ShopScreen.open), for its own discounts.
var shop_name := ""  # the seller of the open shop screen; "" when none is open (close_shop)
## Open auctions (Auctions): house_id -> {opening, lots}.
var auctions: Dictionary = {}
## The cultivator just beaten whose cultivation may still be devoured
## (Devouring, DEM-001); {} when none. Not saved: the chance passes with the
## combat report.
var devour_target: Dictionary = {}
## Why the last fight was lost (Combat.loss_advice), "" after a win; shown in the combat report.
var last_loss_advice: String = ""
## LOG-003: set by a UI that opens the combat report after every fight; the log then skips the mission fight intro
## ("Sect mission: X. You face the Y.") the report repeats. Headless sims leave it false and keep the intro.
var combat_report_shown: bool = false
## True when the last fight was a friendly spar (SPAR-001): the report reads like one.
var last_fight_friendly: bool = false
## LOG-006: Combat.summary of the last fight (2 lines when it was never in doubt, else empty); WU-536 shows it.
var last_fight_summary: Array[String] = []
## Reward notes of the last won fight ("+8 Spirit Stone"...), shown in the combat report.
var last_fight_spoils: PackedStringArray = PackedStringArray()
var last_fight_style_learned: String = ""  ## WU-866: the foe style id this fight revealed for the first time ("" = none)
var hunt_ally: Dictionary = {}  ## WILD-016: the village hunters' strike for the next fight ({} = none).
var last_fight_companion: String = ""  ## WU-413: name of the friend who fought beside you in the last fight ("" = none).
## Last fight's playback data from Combat.resolve: trace, player_max_hp, enemy_max_hp (WU-036).
var last_fight_playback: Dictionary = {}
## Active world events (WorldEvents, LW-001): [{id, region, start_day, end_day}].
var world_events: Array = []
## Id of the region (data/regions.json) the player is in.
var current_region := ""
## True when the last travel reached a region for the first time (TRAV-002).
var last_arrival_first_visit: bool = false
## Id of the road encounter the last travel produced, "" if none (WU-080).
var last_travel_road_encounter: String = ""
## WU-443: the last journey, for the road card (not saved).
var last_travel_from: String = ""
var last_travel_days: int = 0
var last_travel_snow: int = 0
## Live NPCs: id -> CharacterData (definitions in data/npcs.json).
var npcs: Dictionary = {}
## How much each NPC likes the player: id -> int.
var npc_favor: Dictionary = {}
## The latest festival contest result (FEST-006); session only.
var last_contest: Dictionary = {}
## The conversation in progress ("" = none) and its current node.
var dialogue_npc := ""
var dialogue_node := ""
## Dialogue id of the story event (a dialogue without an NPC) in progress.
var dialogue_event := ""
## Story event a fresh character opens with (data/artifact.json intro_event),
## started by the HUD once it is ready (start_pending_event).
var pending_event := ""
## Encounter id waiting for the player's choice (W-004c, "" = none). Like a
## conversation it is not saved: loading a save drops it.
var pending_encounter := ""
## ENC-011: the people the pending encounter names ({villager: npc id, elder: npc id}); not saved, like the encounter.
var pending_cast: Dictionary = {}
## True when the last explore day used a region discovery (TRAV-005).
var last_explore_discovery := false
## WU-501: the look of the explore place being explored ("" off a place), so an encounter card draws that place.
var last_explore_look := ""
var last_explore_deep_path := false
## True while a bounty's foe is fought, so the hunt does not lapse mid-fight (BOUNTY-001).
var _bounty_fight := false
## A lethal foe sensed while exploring, awaiting face_threat() (transient, not saved).
var pending_threat := ""
## WU-612: the news line a villager opens their dialogue with; the dialogue window reads it once (not saved).
var pending_greeting := ""
## Set when the Creation Artifact just respawned the player (ART-005) until
## they pick where to awaken: {cause, anchor_id, lives_left, qi_lost}. Not saved.
var pending_respawn: Dictionary = {}
## Recap lines of the save that was just loaded (WU-025); the HUD shows them once on its arrival card and clears them.
var load_recap: PackedStringArray = []
## WU-438: true after a new session until the HUD has shown the starting region's name card; a load never sets it. Not saved.
var arrival_banner_pending: bool = false
## New sessions start beside this anchor place: the awakening dream ends "You wake on Meditation Rock".
const INTRO_SPAWN_ANCHOR := "qingshi_rock"
## Anchor the world should place the player at after the next region load ("" = region spawn).
var spawn_anchor := ""
var rng := RandomNumberGenerator.new()
## The player's clan (FAM-005), null until founded.
var clan: ClanData = null
## NPC clans (FAM-009, data/clans.json): clan id -> ClanData. See NpcClans.
var npc_clans: Dictionary = {}
## GFX-213: the qi multiplier of the last cultivate() (drives the gathering motes).
var last_cultivate_density := 1.0
## Player numbers before the current long action (TimeSkip.snapshot), for the
## time-skip summary. Set by _start_time_skip(), read by _pass_time().
var _skip_before: Dictionary = {}
## GFX-221: {npc_id, name, verb} while a lend-a-hand day passes, so its card names the villager.
var _skip_lend: Dictionary = {}
var _skip_tea: Dictionary = {}
## WU-827: {name, result, notes} while a deed's days pass, so its card shows the payoff.
var _skip_deed: Dictionary = {}
## The last 5+ day action's digest {days, lines} (DAY-001); never saved, cleared when a new action starts.
var last_digest: Dictionary = {}
## Player hp at the end of the last fight_enemy() (carried between tournament bouts).
var last_fight_hp: int = -1


func _ready() -> void:
	StartupLaps.lap("before GameState")
	data = GameData.load_from_dir()
	StartupLaps.lap("GameData load+validate")
	for err in data.load_errors:
		push_error("Data error: " + err)
	GameClock.days_advanced.connect(_on_days_advanced)
	GameClock.year_changed.connect(_on_year_changed)
	EventBus.player_changed.connect(check_milestones)
	EventBus.player_changed.connect(check_friendships)
	EventBus.player_changed.connect(_announce_tier)
	EventBus.player_changed.connect(_check_sect_rank)
	EventBus.sect_joined.connect(func(_id: String) -> void: FolkNews.queue(player, data, npc_favor, "sect_join"))
	EventBus.sect_promoted.connect(func(_id: String, _rank: int) -> void: FolkNews.queue(player, data, npc_favor, "promotion"))
	EventBus.player_changed.connect(check_unlock_notices)
	EventBus.player_changed.connect(Platform.refresh_presence)
	EventBus.region_changed.connect(func(_id: String) -> void: Platform.refresh_presence())
	EventBus.region_changed.connect(func(_id: String) -> void: birthday_at_home())


func has_session() -> bool:
	return player != null


## SIM-414: a brand-new character starts on Auto tactics (loaded saves keep their own).
func start_new_game(character: CharacterData) -> void:
	if data.combat_tactics.has("auto"):
		character.combat_tactic = "auto"
	start_session(character)


func start_session(character: CharacterData) -> void:
	_practice_days = {}  # LOG-009
	_practice_month = -1
	_forecast_seen = {}
	player = character
	_announced_tier = Alignment.tier_name(player.alignment, data)
	_sync_announced_rank()
	CreationArtifact.ensure(player, data)
	_reset_artifact_line()
	world_flags = {}
	contest_run = {}
	buy_hints = {}  # SHOP-002: a new character inherits no remembered errands
	auctions = {}
	devour_target = {}
	world_events = []
	current_region = data.start_region
	last_arrival_first_visit = false
	Exploration.visit(player, current_region)
	npcs = {}
	npc_favor = {}
	clan = null
	dialogue_npc = ""
	pending_encounter = ""
	last_explore_look = ""
	pending_cast = {}
	pending_threat = ""
	pending_greeting = ""
	pending_respawn = {}
	load_recap = []
	arrival_banner_pending = true
	spawn_anchor = INTRO_SPAWN_ANCHOR  # the awakening ends on Meditation Rock (FH-011)
	dialogue_event = ""
	pending_event = String(data.artifact.get("intro_event", ""))
	Npcs.ensure_all(npcs, data, rng)
	FolkNews.remember_realms(player, data, npcs)  # FOLK-053
	Npcs.ensure_eligible(npcs, data, rng, Children.descendants(player, npcs))
	npc_clans = {}
	NpcClans.ensure(npc_clans, npcs, data, rng)
	Rivals.spawn(player, npcs, data, rng, data.start_region)
	world_flags["notice_rival"] = true  # a rival from the start is not news (GUIDE-008)
	for notice in Guidance.unlock_notices(player, data, world_flags, npcs, clan):
		world_flags["notice_" + String(notice["id"])] = true  # roads already open are not news
	GameClock.reset()
	_store_year_snapshot()
	_store_season_snapshot()
	_announced_tier = Alignment.tier_name(player.alignment, data)
	_sync_announced_rank()
	EventBus.clear_history()
	EventBus.session_started.emit()
	EventBus.post("%s sets out on the path of cultivation." % player.name, "progress")
	_post_arrival_line()
	EventBus.player_changed.emit()


func end_session() -> void:
	Platform.set_rich_presence("")
	EventBus.topic = ""
	player = null
	contest_run = {}
	world_flags = {}
	auctions = {}
	devour_target = {}
	world_events = []
	npcs = {}
	npc_favor = {}
	clan = null
	npc_clans = {}
	dialogue_npc = ""
	pending_encounter = ""
	last_explore_look = ""
	pending_cast = {}
	pending_threat = ""
	pending_respawn = {}
	load_recap = []
	arrival_banner_pending = false
	spawn_anchor = ""
	dialogue_event = ""
	pending_event = ""


# --- Actions -----------------------------------------------------------------

## `skip_title` heads the time-skip overlay ("In seclusion" at an abode).
func cultivate(days: int, location_density: float = 1.0, skip_title: String = "Meditating") -> void:
	EventBus.topic = "cultivation"
	pending_threat = ""
	if not _can_act():
		return
	if SpiritualRoots.cultivation_multiplier(player.spiritual_roots, data) <= 0.0:
		EventBus.post("Without a spiritual root, qi slips through you like water.", "warning")
		return
	if Cultivation.is_at_bottleneck(player, data):
		EventBus.post("You are at a bottleneck. More meditation will not help; attempt a breakthrough.", "warning")
		return
	# Weather is averaged over the days spent (RV-016); the span and the days to the bottleneck depend on each
	# other, so settle them in a few passes.
	var density := _cultivation_density(location_density, days)
	last_cultivate_density = density
	var needed := Cultivation.days_to_bottleneck(player, data, density)
	var asked := days
	for _pass in 6:
		if needed <= 0 or needed == days or (needed > days and days >= asked):
			break
		days = mini(needed, asked)
		density = _cultivation_density(location_density, days)
		needed = Cultivation.days_to_bottleneck(player, data, density)
	if needed > days and days < asked: # the passes kept flipping between two spans: take the longer, it reaches the bottleneck
		days = mini(needed, asked)
	var ends_early := days < asked
	var wake_text := ""
	if asked >= 7 and wake_for_dates and bool(Settings.get_value("wake_for_events")): # SKIP-001: a long meditation wakes for the day you'd hate to miss (the bottleneck wins when sooner)
		var wake := VillageCalendar.wake_day(data, npcs, npc_favor, world_events, current_region, GameClock.total_days, days, player, world_flags)
		if not wake.is_empty() and int(wake["day"]) - GameClock.total_days < days:
			days = int(wake["day"]) - GameClock.total_days
			density = _cultivation_density(location_density, days)
			ends_early = false
			var wt := String(wake["text"])
			wake_text = "You open your eyes: %s." % (wt.substr(0, 1).to_lower() + wt.substr(1)).trim_suffix(".").left(90)
			wake_text += _wake_tip()
	player.last_meditated_day = GameClock.total_days + days
	_start_time_skip()
	var result := Cultivation.cultivate(player, data, days, density)
	_post_foldable(days, "You cultivate for %s and gather %d qi (%s)." % [Calendar.format_duration(days), int(result["qi_gained"]), Cultivation.progress_text(player, data)])
	if result["stages_gained"] > 0:
		EventBus.post("Your cultivation rises to %s!" % Cultivation.realm_label(player, data), "progress")
	if result["at_bottleneck"]:
		EventBus.post("You have reached a bottleneck. Attempt a breakthrough to advance.", "warning")
	if ends_early:
		EventBus.post("Your qi reaches a bottleneck after %s; you end your seclusion." % Calendar.format_duration(days))
	elif wake_text != "":
		EventBus.post(wake_text)
	if skip_title == "In seclusion":
		LifeStats.add(player, "days_in_seclusion", days)
	_pass_time(days, skip_title)


## SKIP-002: a chore of `asked` (>= 7) days that something dated cuts short: `{days, text}` ("You open your eyes: ..."), or {}.
func _chore_wake(asked: int) -> Dictionary:
	if asked < 7 or not wake_for_dates or not bool(Settings.get_value("wake_for_events")):
		return {}
	var wake := VillageCalendar.wake_day(data, npcs, npc_favor, world_events, current_region, GameClock.total_days, asked, player, world_flags)
	if wake.is_empty() or int(wake["day"]) - GameClock.total_days >= asked:
		return {}
	var wt := String(wake["text"])
	return {"days": int(wake["day"]) - GameClock.total_days, "text": "You open your eyes: %s." % (wt.substr(0, 1).to_lower() + wt.substr(1)).trim_suffix(".").left(90) + _wake_tip()}


## SKIP-003 (WU-538): the one-time " (turn this off in Settings)" tip, for the first early wake of any kind per save.
func _wake_tip() -> String:
	if world_flags.get("wake_tip_shown", false):
		return ""
	world_flags["wake_tip_shown"] = true
	return " (turn this off in Settings)"


## SKIP-003: the player met this villager, so GUIDE-241's "who can teach you next" line skips them for 21 days.
func _note_teacher_seen(npc_id: String) -> void:
	Effects.apply(player, data, {"set_flag": Guidance.TEACH_HINT_FLAG + npc_id, "flag_days": Guidance.TEACH_HINT_DAYS}, world_flags, current_region, GameClock.total_days)


## WILD-022: hang a great-beast trophy from the pack on the wall of your home in this region (no time passes).
func hang_trophy(item_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var result := Trophies.hang(player, npcs, data, current_region, item_id)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
	else:
		EventBus.post("You hang the %s on the wall of your home." % data.items[item_id]["name"], "progress")
	EventBus.player_changed.emit()


## WILD-022: take a hung trophy back into the pack.
func take_down_trophy(item_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var result := Trophies.take_down(player, npcs, data, current_region, item_id)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
	else:
		EventBus.post("You take the %s down from the wall." % data.items[item_id]["name"])
	EventBus.player_changed.emit()


## Claim a cave abode in the current region for spirit stones. Its anchor is
## bound right away if the artifact has a free anchor slot.
func claim_abode(abode_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := Abodes.claim(player, data, abode_id, current_region)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	if result["previous"] != "":
		EventBus.post("You leave %s behind." % Abodes.abode_name(data, result["previous"]))
	if result["array_returned"] != "":
		EventBus.post("You pack up your %s." % data.items.get(result["array_returned"], {}).get("name", result["array_returned"]))
	EventBus.post("You pay %d spirit stones and claim %s as your abode." % [result["cost"], Abodes.abode_name(data, abode_id)], "progress")
	if Clans.move_seat(clan, abode_id, data):
		EventBus.post("The %s moves its seat to %s." % [clan.name, Abodes.abode_name(data, abode_id)], "progress")
	var anchor_id := String(result["anchor_id"])
	if anchor_id != "" and not player.anchors.has(anchor_id) and player.anchors.size() < CreationArtifact.anchor_slots(player, data):
		bind_anchor(anchor_id)
	EventBus.player_changed.emit()


## Cultivate in seclusion at the player's abode (must be in its region).
func cultivate_in_seclusion(days: int) -> void:
	EventBus.topic = "cultivation"
	pending_threat = ""
	if not _can_act():
		return
	var density := Abodes.seclusion_density(player, data, current_region)
	if density <= 0.0:
		EventBus.post("You have no abode here to seclude yourself in.", "warning")
		return
	cultivate(days, density * ClanEstate.seat_qi_multiplier(clan, data, player.abode), "In seclusion")


## Set up an array (items.json `array`) at the player's abode; takes a day.
func place_abode_array(item_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := Abodes.place_array(player, data, current_region, item_id)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	if result["replaced"] != "":
		EventBus.post("You pack up the %s." % data.items.get(result["replaced"], {}).get("name", result["replaced"]))
	EventBus.post("You plant the %s around %s; qi density there rises by %d%%." % [data.items[item_id].get("name", item_id), Abodes.abode_name(data, player.abode), roundi(Abodes.array_bonus(player, data) * 100.0)], "progress")
	_pass_time(1)


## Pack up the array at the player's abode into the inventory.
func remove_abode_array() -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := Abodes.remove_array(player, data, current_region)
	if result["ok"]:
		EventBus.post("You pack up the %s." % data.items.get(result["item"], {}).get("name", result["item"]))
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


func store_in_abode(item_id: String, quantity: int = 1) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := Abodes.store(player, data, current_region, item_id, quantity)
	if result["ok"]:
		EventBus.post("You put %d %s in your abode's chest." % [quantity, Items.item_plural(data, item_id, quantity)])
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


func retrieve_from_abode(item_id: String, quantity: int = 1) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := Abodes.retrieve(player, data, current_region, item_id, quantity)
	if result["ok"]:
		EventBus.post("You take %d %s from your abode's chest." % [quantity, Items.item_plural(data, item_id, quantity)])
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## HEART-001: the heart vision due before the next major breakthrough ({} = none). No time passes.
func heart_vision() -> Dictionary:
	return HeartVision.vision(player, data, npcs)


## Faces choice `index` of heart_vision(): posts what happens and the change to the odds.
func face_heart_vision(index: int) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := HeartVision.choose(player, data, index, rng)
	if result.is_empty():
		return
	var bonus := float(result["bonus"])
	var note := "no change to your odds"
	if bonus > 0.0:
		note = "+%d%% to break through" % roundi(bonus * 100)
	elif bonus < 0.0:
		note = "%d%% to break through" % roundi(bonus * 100)
	EventBus.post("%s (%s)." % [result["text"], note], "cultivation")
	EventBus.player_changed.emit()


func attempt_breakthrough() -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	if Cultivation.can_attempt_ascension(player, data):
		attempt_ascension()
		return
	if not Cultivation.can_attempt_breakthrough(player, data):
		EventBus.post("You are not ready to break through.", "warning")
		return
	# Only a surpassing this attempt causes reaches the realm card, not one the monthly check made.
	last_surpassed_rival = ""
	var old_realm_index := player.realm_index
	var lifespan_before := Cultivation.lifespan_years(player, data)
	var qi_rate_before := Cultivation.qi_per_day(player, data)
	var qi_before := player.qi
	var result := Cultivation.attempt_breakthrough(player, data, rng)
	_report_tribulation(result)
	if result["died"]:
		EventBus.breakthrough_attempted.emit(false, result["realm_name"])
		_die_violently("The final bolt of the %s tribulation tears through you. Your body turns to ash." % result["realm_name"])
		return
	LifeStats.add(player, "breakthroughs" if result["success"] else "breakthroughs_failed")
	if result["success"]:
		EventBus.post("Breakthrough! You have entered the %s realm." % result["realm_name"], "progress")
		_artifact_whisper("first_breakthrough")
		Folk.record_news(world_flags, "breakthrough", String(result["realm_name"]), current_region, GameClock.total_days)
		if player.realm_index >= 2:
			FolkNews.queue(player, data, npc_favor, "breakthrough")  # FOLK-047: a major realm, not a stage
		var lifespan_gain := Cultivation.lifespan_years(player, data) - lifespan_before
		if lifespan_gain > 0:
			EventBus.post("Your lifespan grows to %d years (+%d)." % [Cultivation.lifespan_years(player, data), lifespan_gain], "progress")
			EventBus.breakthrough_details.emit("Lifespan +%d years" % lifespan_gain)
		var qi_ratio := Cultivation.qi_per_day(player, data) / maxf(qi_rate_before, 0.0001)
		if qi_ratio >= 1.5:
			EventBus.post("Your qi gathers %s times faster." % String.num(qi_ratio, 1), "progress")
		var told := Family.breakthrough_news(player, data, npcs, npc_favor)
		if not told.is_empty():
			EventBus.post("Word of your %s breakthrough spreads: %d %s who know you think better of you." % [result["realm_name"], told.size(), "person" if told.size() == 1 else "people"], "progress")
		if Bloodlines.update(player, data):
			EventBus.post("Your blood boils and sings: your %s awakens!" % Bloodlines.bloodline_name(data, player.bloodline), "progress")
		_check_rival_surpassed()
		_check_rival_caught_up(old_realm_index)
	else:
		if result["tribulation"].is_empty():
			EventBus.post("Your breakthrough to %s failed (%d%% chance). Your qi scatters." % [result["realm_name"], int(result["chance"] * 100)], "danger")
		else:
			EventBus.post("Your breakthrough to %s fails in the tribulation. Your qi scatters." % result["realm_name"], "danger")
		if result["injury"] != "":
			EventBus.post("You suffer %s." % Injuries.injury_name(data, result["injury"]), "danger")
			EventBus.post(Guidance.injury_news(player, data, result["injury"], current_region, world_flags), "danger")
		var lesson := _failure_lesson_line()
		if lesson != "":
			EventBus.post(lesson, "info")
		# GFX-260: the failed-gate card's lines (qi lost, injury, lessons).
		var card_lines: Array[String] = ["Qi lost: %d of %d." % [roundi(qi_before - player.qi), roundi(qi_before)]]
		if result["injury"] != "":
			card_lines.append("Injury: %s." % Injuries.injury_name(data, result["injury"]))
		if lesson != "":
			card_lines.append(lesson)
		EventBus.breakthrough_details.emit("\n".join(card_lines))
		var tip := Guidance.pill_source_hint(player, data)
		EventBus.post(tip if tip != "" else "Fortune, Dao insights and pills raise your odds.", "info")
	EventBus.breakthrough_attempted.emit(result["success"], result["realm_name"])
	_pass_time(BREAKTHROUGH_DAYS)
	if result["success"]:
		SaveManager.autosave()


## END-001: the final trial. The waves, then the roll; success ends the game.
func attempt_ascension() -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	if not Cultivation.can_attempt_ascension(player, data):
		EventBus.post("You are not ready to ascend.", "warning")
		return
	var result := Cultivation.attempt_ascension(player, data, rng)
	_report_tribulation(result)
	if result["died"]:
		EventBus.breakthrough_attempted.emit(false, result["realm_name"])
		_die_violently("The last bolt of the ascension tribulation tears through you. Your body turns to ash.")
		return
	LifeStats.add(player, "breakthroughs" if result["success"] else "breakthroughs_failed")
	EventBus.breakthrough_attempted.emit(result["success"], result["realm_name"])
	if result["success"]:
		player.ascended_day = GameClock.total_days
		EventBus.post("The heavens open. You ascend and leave the mortal world behind.", "progress")
		SaveManager.autosave()
		EventBus.game_ended.emit(Epilogue.summary(player, data, npcs, clan))
		return
	EventBus.post("Your ascension fails (%d%% chance). Your qi scatters." % int(result["chance"] * 100), "danger")
	if result["injury"] != "":
		EventBus.post("You suffer %s." % Injuries.injury_name(data, result["injury"]), "danger")
	_pass_time(BREAKTHROUGH_DAYS)


## What a failed attempt taught, from the same terms as Cultivation.chance_breakdown.
func _failure_lesson_line() -> String:
	if data.failure_bonus <= 0.0:
		return ""
	var earned := data.failure_bonus * player.breakthrough_failures
	var shown := minf(earned, data.failure_bonus_max)
	if earned - data.failure_bonus >= data.failure_bonus_max:
		return "The lessons stay with you: your lessons are already worth all they can teach (+%d percent)." % roundi(shown * 100.0)
	return "The lessons stay with you: +%d percent on your next attempt." % roundi(shown * 100.0)


## Name of the rival surpassed by the latest breakthrough; the HUD's realm card takes it (WU-148).
var last_surpassed_rival: String = ""


## Marks the rival as surpassed (once) after a breakthrough past their realm.
func _check_rival_surpassed() -> void:
	if not world_flags.get(Rivals.FIRST_MEETING_FLAG, false) or world_flags.get(Rivals.SURPASSED_FLAG, false):
		return
	var rival := Rivals.rival_of(player, npcs)
	if Rivals.surpassed(player, rival):
		world_flags[Rivals.SURPASSED_FLAG] = true
		Rivals.spur(rival, data)
		last_surpassed_rival = rival.name
		EventBus.post("You have surpassed %s. Whatever %s once said of you, no one repeats it now." % [rival.name, Text.they(rival.gender)], "progress")
		check_milestones()


## RIVAL-020: news the day a breakthrough brings you level with a rival who was ahead; once per realm.
func _check_rival_caught_up(old_realm_index: int) -> void:
	if not world_flags.get(Rivals.FIRST_MEETING_FLAG, false):
		return
	if int(world_flags.get("rival_caught_up_realm", -1)) == player.realm_index:
		return
	var rival := Rivals.rival_of(player, npcs)
	if Rivals.caught_up(player, rival, old_realm_index):
		world_flags["rival_caught_up_realm"] = player.realm_index
		EventBus.post(Rivals.caught_up_line(rival), "progress")


## Expected tribulation for breaking into the next realm (Tribulation.preview),
## for a "prepare" warning before attempting a breakthrough.
func tribulation_preview() -> Dictionary:
	return Tribulation.preview(player, data, player.realm_index + 1)


func _report_tribulation(result: Dictionary) -> void:
	var trib: Dictionary = result["tribulation"]
	if trib.is_empty():
		return
	EventBus.tribulation_endured.emit(result["realm_name"], trib)
	EventBus.post("Heaven answers your breakthrough: tribulation clouds gather over the %s threshold!" % result["realm_name"], "danger")
	if not trib["talismans_used"].is_empty():
		EventBus.post("You burn %s to shield yourself." % ", ".join(trib["talismans_used"]), "info")
	for i in trib["waves"].size():
		var wave: Dictionary = trib["waves"][i]
		var what := "Your heart demon rises" if wave["kind"] == "heart_demon" else "Lightning wave %d strikes" % (i + 1)
		EventBus.post("%s: %d damage (%d/%d left)." % [what, wave["damage"], wave["hp_left"], trib["max_hp"]], "danger")
	if trib["survived"]:
		LifeStats.add(player, "tribulations_survived")
		EventBus.post("You endure the tribulation and are reforged by its lightning.", "progress")
	elif not trib["died"]:
		EventBus.post("You are struck down before the tribulation ends.", "danger")


func work_profession(prof_id: String, days: int) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var wake := _chore_wake(days)  # SKIP-002
	if not wake.is_empty():
		days = int(wake["days"])
	_start_time_skip()
	var result := Professions.work(player, data, prof_id, days)
	var def: ProfessionDef = data.professions[prof_id]
	EventBus.post("You work as %s for %s: +%d xp, +%d spirit stones." % [Text.a(def.name), Calendar.format_duration(days), int(result["xp"]), result["income"]])
	if result["ranks_gained"] > 0:
		_post_rank_up(prof_id, int(result["ranks_gained"]))
	if not player.is_rogue():
		var contribution := int(result["xp"] / (1.0 if Sects.is_favored_profession(player, data, prof_id) else 2.0))
		if Sects.add_contribution(player, data, contribution):
			_post_promotion()
	if not wake.is_empty():
		EventBus.post(String(wake["text"]).replace("You open your eyes", "You put down your tools"))
	_pass_time(days, "Working as %s" % Text.a(def.name))


## A newcomer's first craft also brings their first order (PROF-007), so they need
## not wait for the month end; open orders are capped per profession. `only_prof`
## limits that early roll to the new craft (no early orders for the others).
func _commissions_month(only_prof: String = "") -> void:
	EventBus.topic = "trade"
	for order in Commissions.roll(player, data, rng, GameClock.total_days, only_prof, current_region):
		var days := Commissions.days_left(order, GameClock.total_days)
		EventBus.post("A buyer at the workshop orders %d %s for %d spirit stones (%d days)." % [
			int(order["count"]), Items.item_plural(data, String(order["item"]), int(order["count"])), int(order["reward"]), days], "progress")
	EventBus.topic = "world"


## Fills open crafting order `index` (PROF-001). Takes no time.
func deliver_commission(index: int) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var result := Commissions.deliver(player, data, index)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	var item_name := Items.item_plural(data, String(result["item"]), int(result["count"]))
	EventBus.post("You deliver %d %s: +%d spirit stones, +%d xp." % [int(result["count"]), item_name, int(result["stones"]), int(result["xp"])], "progress")
	var prof_id: String = result["profession"]
	if result["ranks_gained"] > 0:
		_post_rank_up(prof_id, int(result["ranks_gained"]))
	if not player.is_rogue():
		var contribution := int(result["xp"] / (1.0 if Sects.is_favored_profession(player, data, prof_id) else 2.0))
		if Sects.add_contribution(player, data, contribution):
			_post_promotion()
	_gain_renown("commission")
	EventBus.player_changed.emit()


## SECT-031: the one promotion log line (`prefix` leads it) plus the sect_promoted signal.
func _post_promotion(prefix: String = "") -> void:
	EventBus.post("%sYour sect promotes you to %s." % [prefix, Sects.describe(player, data)], "progress")
	_sync_announced_rank()
	EventBus.sect_promoted.emit(String(player.sect["id"]), int(player.sect["rank"]))


## RV-SECT031: [sect_id, rank] the player last saw announced; [] outside a sect.
var _announced_rank: Array = []


func _sync_announced_rank() -> void:
	if player != null and not player.sect.is_empty():
		_announced_rank = [String(player.sect["id"]), int(player.sect["rank"])]
	else:
		_announced_rank = []


## Any effects dict can promote (deeds, dialogue, letters...); announce those once too.
func _check_sect_rank() -> void:
	if player == null:
		return
	if player.sect.is_empty():
		_announced_rank = []
		return
	var id := String(player.sect["id"])
	var rank := int(player.sect["rank"])
	if _announced_rank.size() == 2 and _announced_rank[0] == id and rank > int(_announced_rank[1]):
		_announced_rank = [id, rank]
		EventBus.sect_promoted.emit(id, rank)
	else:
		_sync_announced_rank()


func join_sect(sect_id: String) -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var result := Sects.join(player, data, sect_id)
	if result["ok"]:
		EventBus.post("You are accepted into the %s." % data.sects[sect_id].name, "progress")
		Rivals.follow_into_sect(Rivals.rival_of(player, npcs), sect_id, data, rng)  # SECT-044
		_sync_announced_rank()
		# SECT-037: a sect's home region is known once you belong, and standing in it says so now.
		var home := Sects.home_region(data, sect_id)
		if home != "":
			Exploration.visit(player, home)
		_post_sect_home_arrival()
		EventBus.sect_joined.emit(sect_id)
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


func report_to_sect() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var result := Sects.report(player, data, current_region)
	if result["ok"]:
		EventBus.post(String(result["line"]), "dialogue")
		last_report_line = String(result["line"])
		var names: PackedStringArray = []
		for item_id: String in result["items"]:
			names.append("%d %s" % [int(result["items"][item_id]), data.items[item_id].name] if data.items.has(item_id) else item_id)
		if not names.is_empty():
			EventBus.post("Received: %s" % ", ".join(names), "progress")
		EventBus.sect_reported.emit(String(player.sect["id"]), result["items"])
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


func leave_sect() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var old_id := Sects.leave(player)
	if old_id != "":
		var rep := Reputation.on_leave(player, data, old_id)
		var suffix := " (reputation %+d)" % rep if rep != 0 else ""
		EventBus.post("You leave the %s and walk the path alone.%s" % [data.sects[old_id].name, suffix], "warning")
	EventBus.player_changed.emit()


func perform_deed(deed_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var deed: Dictionary = data.deeds.get(deed_id, {})
	var reason := Deeds.check(player, data, deed, world_flags, GameClock.total_days) if not deed.is_empty() else "Unknown deed."
	if reason != "":
		EventBus.post(reason, "warning")
		return
	var enemy_id := String(deed.get("enemy", ""))
	if enemy_id != "":
		EventBus.post("%s: first you must fight." % deed["name"], "danger")
		if not fight_enemy(data.enemies[enemy_id]):
			if _can_act():
				EventBus.post("Beaten, you abandon the attempt.", "warning")
				_pass_time(int(deed.get("days", 0)))
			return
	if _skip_before.is_empty():
		_start_time_skip()
	var result := Deeds.perform(player, data, deed_id, world_flags, GameClock.total_days)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		_skip_before = {}
		return
	LifeStats.add(player, "deeds_done")
	for dead_name in Npcs.bury_deed_victims(npcs, data, world_flags):  # SIM-354
		EventBus.post("%s is dead." % dead_name, "warning")
	var favor_notes := _deed_favor(deed)
	if not favor_notes.is_empty():
		result["notes"].append_array(favor_notes)
	var friend := _craft_favor(deed)  # SIM-437
	if friend != "":
		result["notes"].append("%s thinks better of you" % friend)
	if float((deed.get("effects", {}) as Dictionary).get("alignment", 0)) > 0.0:
		_gain_renown("righteous_deed")
	EventBus.post("%s. (%s)" % [deed["name"], ", ".join(result["notes"])], "karma")
	if String(deed.get("result", "")) != "":
		EventBus.post(String(deed["result"]), "world")
	var deed_alignment := float((deed.get("effects", {}) as Dictionary).get("alignment", 0))
	if deed_alignment > 0.0:
		_artifact_whisper("first_righteous_deed")
	elif deed_alignment < 0.0:
		_artifact_whisper("first_demonic_act")
	_skip_deed = {"name": String(deed["name"]), "result": String(deed.get("result", "")), "notes": result["notes"]}
	# REVIEW: an instant deed (donate, rob: 0 days) keeps its log lines only, no "... 0 days" card
	_pass_time(result["days"], String(deed["name"]) if int(result["days"]) > 0 else "")


## SIM-437: finishing craft work for a named NPC giver raises their favor by CRAFT_FAVOR; returns their name when it rose.
func _craft_favor(deed: Dictionary) -> String:
	var npc_id := Deeds.craft_giver_npc(data, deed)
	var npc: CharacterData = npcs.get(npc_id) if npc_id != "" else null
	if npc == null:
		return ""
	var before := int(npc_favor.get(npc_id, 0))
	var after := clampi(before + Deeds.CRAFT_FAVOR, -100, 100)
	if after == before:
		return ""
	npc_favor[npc_id] = after
	return npc.name


## C-380: a deed's `favor` {npc_id: delta} changes named villagers' favor; the notes say whom.
func _deed_favor(deed: Dictionary) -> PackedStringArray:
	var notes: PackedStringArray = []
	var favor: Dictionary = deed.get("favor", {})
	for npc_id: String in favor:
		var npc: CharacterData = npcs.get(npc_id)
		if npc == null:
			continue
		var delta := int(favor[npc_id])
		npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + delta, -100, 100)
		notes.append("%s thinks %s of you" % [npc.name, "better" if delta > 0 else "worse"])
	return notes


## Buys one item; `faction` is the sect the merchant belongs to (prices follow reputation).
func buy_item(item_id: String, faction: String = "", quantity: int = 1) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var result := Items.buy(player, data, item_id, quantity, faction, buy_multiplier(item_id), price_season())
	if result["ok"]:
		var item_name: String = data.items[item_id]["name"]
		var what := Text.a(item_name) if quantity == 1 else "%d %s" % [quantity, item_name]
		EventBus.post("You buy %s for %d spirit stones." % [what, result["stones"]])
		var worn_slot := Items.equip_if_empty(player, data, item_id)  # SIM-299
		if worn_slot != "":
			EventBus.post("You %s the %s." % ["belt on" if worn_slot == "weapon" else "put on", item_name], "info")
		var errands: Array = Array(buy_hints.get(current_region, []))
		if errands.has(item_id):  # SHOP-002: you got what you came for (only that one)
			errands.erase(item_id)
			if errands.is_empty():
				buy_hints.erase(current_region)
			else:
				buy_hints[current_region] = errands
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


func use_item(item_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	if Equipment.is_equipment(data, item_id):
		equip_item(item_id)
		return
	var result := Items.use(player, data, item_id, world_flags)
	if result["ok"]:
		EventBus.post("You use %s. (%s)" % [Text.a(String(data.items[item_id]["name"])), ", ".join(result["notes"])], "progress")
		var burned := int(data.items[item_id].get("effects", {}).get("burn_lifespan", 0))
		if burned > 0:
			EventBus.post("You feel %d years of life drain away. %d years remain." % [burned, Cultivation.years_left(player, data)], "danger")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Equip a weapon/armor from the inventory (takes no time).
func equip_item(item_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var reason := Equipment.check_equip(player, data, item_id)
	if reason != "":
		EventBus.post(reason, "warning")
	else:
		var previous := Equipment.equip(player, data, item_id)
		var text := "You equip the %s (%s)." % [data.items[item_id]["name"], Equipment.describe_stats(data, item_id)]
		if previous != "":
			text += " The %s goes back into your pack." % data.items[previous]["name"]
		EventBus.post(text, "progress")
		var shift := Equipment.bind_artifact(player, data, item_id)
		if shift != 0:
			EventBus.post("The %s drinks a drop of your blood and binds itself to you. Your heart shifts: alignment %+d (%s)." % [data.items[item_id]["name"], shift, Alignment.tier_name(player.alignment, data)], "karma")
		if Equipment.item_drain(data, item_id) > 0:
			EventBus.post("It thirsts for your life. %d years remain to you." % Cultivation.years_left(player, data), "danger")
	EventBus.player_changed.emit()


func unequip(slot: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var item_id := Equipment.unequip(player, slot)
	if item_id != "":
		EventBus.post("You put away the %s." % data.items[item_id]["name"], "info")
	EventBus.player_changed.emit()


## The days a journey along `route` ({"days": base days}) spends now: the character's
## travel speed plus the snow day (WU-403). `travel` and both travel labels use this.
func journey_days(route: Dictionary) -> int:
	return Exploration.travel_days(player, data, int(route.get("days", 1))) + Weather.travel_extra_days(data, current_region, GameClock.total_days)


func travel(region_id: String) -> void:
	EventBus.topic = "world"
	pending_threat = ""
	if not _can_act():
		return
	var check := Exploration.check_travel(player, data, current_region, region_id)
	if not check["ok"]:
		EventBus.post(check["reason"], "warning")
		return
	_start_time_skip()
	last_travel_road_encounter = ""
	var snow_days := Weather.travel_extra_days(data, current_region, GameClock.total_days)
	if snow_days > 0:
		check["days"] = journey_days({"days": check["base_days"]})
		EventBus.post("Snow slows the road: +%d %s." % [snow_days, "day" if snow_days == 1 else "days"], "info")
	last_travel_from = current_region
	last_travel_days = int(check["days"])
	last_travel_snow = snow_days
	_set_region(region_id, true)
	last_arrival_first_visit = Exploration.visit(player, region_id)
	world_flags["notice_road_" + region_id] = true  # you are already here (TRAV-001)
	var how := Exploration.travel_how(player, data)
	EventBus.post("After %s %s you arrive at %s." % [Calendar.format_duration(check["days"]), how if how != "" else "on the road", Exploration.region_name(data, region_id)], "progress")
	var first_sight: String = String(data.regions.get(region_id, {}).get("first_visit", ""))
	if last_arrival_first_visit and first_sight != "":
		EventBus.post(first_sight, "info")
	_warn_beasts(region_id, GameClock.total_days + int(check["days"]))  # the season you arrive in
	_pass_time(check["days"], "Travelling to %s" % Exploration.region_name(data, region_id))
	var first_long := Exploration.first_long_trip(data, int(check["days"]), world_flags)
	if _road_ambush():
		if first_long:
			world_flags["road_first_long_met"] = true  # SIM-366: an ambush counts
	elif _can_act():
		var road := Exploration.road_encounter(player, data, int(check["days"]), world_flags, rng, Calendar.season_of(GameClock.total_days), GameClock.total_days, last_travel_from, region_id, first_long)
		if not road.is_empty():
			if first_long:
				world_flags["road_first_long_met"] = true
			last_travel_road_encounter = String(road.get("id", ""))
			# Not an exploration find: the encounter window must not title it a discovery.
			last_explore_discovery = false
			last_explore_deep_path = false
			_meet_encounter(road, "On the road: ")
	_post_arrival_line()
	EventBus.region_changed.emit(region_id)
	SaveManager.autosave()


## GUIDE-237: once a season per region, say so when its ordinary beasts would kill or maim the player.
func _warn_beasts(region_id: String, day: int) -> void:
	var beasts := Wildlife.region_threat(player, data, region_id, day)
	if not Wildlife.is_grave(String(beasts["label"])):
		return
	var key := "warned_" + region_id
	var season_no := day / Calendar.DAYS_PER_YEAR * 4 + (day % Calendar.DAYS_PER_YEAR) * 4 / Calendar.DAYS_PER_YEAR
	if int(world_flags.get(key, -1)) == season_no:
		return
	world_flags[key] = season_no
	var verb := "would kill you" if beasts["label"] == "Deadly" else "could kill you"
	EventBus.post("The beasts of %s %s. Keep to the roads and the places." % [Exploration.region_name(data, region_id), verb], "danger")


## CAL-010: the Today card's almanac line for the journal ("" without a player).
func almanac_lines() -> PackedStringArray:
	var out := PackedStringArray()
	if player == null:
		return out
	out.append(Almanac.line(today_omen(), Almanac.salt_of(player), GameClock.total_days))
	var tomorrow := Almanac.tomorrow_line(today_omen(1))
	if tomorrow != "":
		out.append(tomorrow)
	return out


## CAL-010: today's almanac omen ({} without a player).
func today_omen(day_offset: int = 0) -> Dictionary:
	if player == null:
		return {}
	return Almanac.omen_for(data, GameClock.total_days + day_offset, Almanac.salt_of(player))


## TODAY-001: what today holds here (festival, great beast, market, forage, reminders, season's end).
func today_lines() -> PackedStringArray:
	if player == null:
		return PackedStringArray()
	var lines := Guidance.today_lines(player, data, world_flags, world_events, GameClock.total_days, current_region, npcs, npc_favor)
	var seal := ArtifactFunctions.next_seal_line(player, data, world_flags)
	if seal != "" and player.artifact_energy >= 1:
		lines.append(seal)
	return lines


## WU-504: the friends' lines of today_lines (birthday today, lesson waiting) for the journal's People card.
func people_today_lines() -> PackedStringArray:
	if player == null:
		return PackedStringArray()
	return Guidance.people_today_lines(player, data, world_events, GameClock.total_days, current_region, npcs, npc_favor, world_flags)


## WU-504: the top 3 earning rows here, as text lines.
func earning_lines_here() -> PackedStringArray:
	if player == null:
		return PackedStringArray()
	var out := Earnings.lines(Earnings.rows_with_far(player, data, world_flags, current_region, GameClock.total_days, 2 if not Earnings.far_row(player, data, world_flags, current_region, GameClock.total_days).is_empty() else 3))
	out.append_array(Earnings.lines(Earnings.one_time_rows(player, data, world_flags, current_region, GameClock.total_days), data))
	return out


## GUIDE-209: one log line for what is notable here today; the HUD shows it for that day.
func _post_arrival_line() -> void:
	var day := GameClock.total_days
	# TODAY-002: once per day and region (the line was posted again by any second caller).
	if int(world_flags.get("arrival_day", -1)) == day and String(world_flags.get("arrival_region", "")) == current_region:
		return
	var line := Guidance.arrival_line(player, data, current_region, day, world_flags, Weather.of(data, current_region, day), world_events)
	world_flags["arrival_day"] = day
	world_flags["arrival_region"] = current_region
	world_flags["arrival_line"] = line
	_note_home_lines()
	if line != "":
		EventBus.post(line, "travel")
	_post_sect_home_arrival()
	receive_drop_by_gifts()
	receive_sworn_tending()
	# WILD-013 / TODAY-002: the in-season line once a season per region.
	var season_line := Wildlife.season_clause(data, current_region, day)
	var season_key := "%d-%s" % [Calendar.year_of(day), Calendar.season_of(day)]
	var seen: Dictionary = world_flags.get("season_line_seen", {})
	if season_line != "" and String(seen.get(current_region, "")) != season_key:
		seen[current_region] = season_key
		world_flags["season_line_seen"] = seen
		if not line.contains(season_line):  # WU-464: the arrival line may already say it
			EventBus.post(season_line, "travel")


## GUIDE-304: every real region change goes through here, so leaving Qingshi by any road is noted (WU-644).
func _set_region(region_id: String, travelled: bool = false) -> void:
	if current_region == SeasonTasks.REGION and region_id != SeasonTasks.REGION:
		world_flags["home_left_day"] = GameClock.total_days
	if region_id == SeasonTasks.REGION and current_region != SeasonTasks.REGION and player != null and travelled:
		# GUIDE-320: remember the trip home, so the card does not call you back for the same season.
		world_flags["home_call_season"] = SeasonTasks.season_key(GameClock.total_days)
		world_flags["home_call_arrived"] = GameClock.total_days
	if player != null and region_id != current_region and data != null:
		var warmth := Letters.spouse_arrival(player, npcs, npc_favor, data, world_flags, GameClock.total_days, region_id)  # SIM-326
		if warmth > 0:
			EventBus.post("%s is glad you came home. (favor +%d)" % [npcs[Letters.main_spouse(player, npcs)].name, warmth], "progress")
	current_region = region_id


## WU-644: on coming home to Qingshi after a long absence, keep what waits there for today's arrival banner.
func _note_home_lines() -> void:
	world_flags.erase("home_lines")
	if current_region != SeasonTasks.REGION or not world_flags.has("home_left_day"):
		return
	var away := GameClock.total_days - int(world_flags["home_left_day"])
	world_flags.erase("home_left_day")
	var lines := Guidance.home_waiting_lines(player, data, npcs, GameClock.total_days, away)
	if away >= Guidance.HOME_AWAY_MIN_DAYS:  # C-433: a friend's welcome leads the banner
		var welcome := Folk.welcome_home_line(data, npc_favor, player.name, GameClock.total_days, away, npcs)
		if welcome != "":
			lines.insert(0, welcome)
	lines = Guidance.home_arrival_lines(player, data, GameClock.total_days, lines)  # WU-678: the season task leads
	if not lines.is_empty():
		world_flags["home_lines"] = Array(lines).slice(0, Guidance.HOME_LINES_MAX)


## WU-607: once per sect, the first arrival at a member's sect home says where the hall stands.
func _post_sect_home_arrival() -> void:
	if player.is_rogue():
		return
	var key := "sect_home_seen_%s" % player.sect["id"]
	if world_flags.get(key, false):
		return
	var text := Sects.home_arrival_line(player, data, current_region)
	if text == "":
		return
	world_flags[key] = true
	EventBus.post(text, "travel")


## FOLK-041: named Close friends who live in this region may leave something from their work (once a month each).
## Rng-free (stable hashes), so it never shifts the shared rng.
func receive_drop_by_gifts() -> void:
	var min_favor := int(Folk.visit_rules(data).get("drop_by", {}).get("min_favor", 60))
	for id: String in npcs:
		var npc: CharacterData = npcs[id]
		if not data.npcs.has(id) or int(npc_favor.get(id, 0)) < min_favor or Npcs.region_of(npc, data) != current_region:
			continue
		var gift := Folk.drop_by_gift(player, npc, data, world_flags, GameClock.total_days, int(npc_favor.get(id, 0)))
		if gift.is_empty() or not data.items.has(String(gift["item"])):
			continue
		player.add_item(String(gift["item"]), int(gift["count"]))
		# REVIEW: the shared lines say "left this for you"; name what "this" is.
		var count := int(gift["count"])
		var what := String(data.items[gift["item"]].get("name", gift["item"])) + (" x%d" % count if count > 1 else "")
		var gift_line := ("%s (%s)" % [String(gift["line"]), what]).strip_edges()
		EventBus.post(gift_line, "progress")
		EventBus.friend_gift_left.emit(id, String(gift["item"]), count, gift_line)


## WU-599: the line of the latest friend tending (read by the HUD when friend_tended fires).
var last_tend_line: String = ""
var last_report_line: String = ""  ## WU-604: the steward's line from the last hall report


## FOLK-043: a Sworn friend who lives where you arrive tends your injuries (once per 90 days each).
func receive_sworn_tending() -> void:
	if player.injuries.is_empty():
		return
	var min_favor := int(Folk.visit_rules(data).get("tend", {}).get("min_favor", 85))
	for id: String in npcs:
		var npc: CharacterData = npcs[id]
		if not data.npcs.has(id) or int(npc_favor.get(id, 0)) < min_favor or Npcs.region_of(npc, data) != current_region:
			continue
		var res := Folk.tend_injury(player, npc, data, world_flags, GameClock.total_days, int(npc_favor.get(id, 0)))
		if res.is_empty():
			continue
		var text := String(res["line"])
		EventBus.post(("%s (%d days of healing)" % [text, int(res["days_healed"])]).strip_edges(), "progress")
		last_tend_line = text  # WU-599: the card shows the friend's line
		EventBus.friend_tended.emit(id, int(res["days_healed"]))
		if player.injuries.is_empty():
			break


## After a journey, an NPC with a strong grudge may ambush the player, and a
## grateful one may come to help (Karma, RIV-003).
func _road_ambush() -> bool:
	if not _can_act():
		return false
	var hunter_id := Karma.roll_hunter(player, npcs, data, rng, 1.0 - ClanEstate.ward(clan, data, current_region))
	if hunter_id == "":
		return false
	var hunter: CharacterData = npcs[hunter_id]
	EventBus.post("%s has hunted you down on the road. Your old grudge (%s) will be settled with blood!" % [hunter.name, Karma.grudge_word(Karma.grudge(player, hunter_id), data)], "danger")
	var ally_id := Karma.roll_ally(player, npcs, data, rng, hunter_id)
	if ally_id != "":
		EventBus.post("%s, who owes you a debt, rushes to fight at your side!" % npcs[ally_id].name, "progress")
	var won := fight_enemy(Karma.npc_enemy(hunter, data, player))
	Karma.after_hunt(player, data, hunter_id, won)
	if ally_id != "":
		player.buffs.erase("ally_aid")
	return true


## Explore a place tagged with `tags` (defaults to the region's encounter tags).
func explore(tags: Array = [], look: String = "") -> void:
	last_explore_look = look
	_explore_once(tags, false)
	_clear_explore_look()


## Explore for up to `max_days` days (1..30), one day at a time, stopping as
## soon as anything happens that needs the player (an encounter, a choice, a
## sensed threat, a fight, death). Returns the days spent. Quiet days are
## summed up in one line at the end (FH-025).
func explore_many(max_days: int, tags: Array = [], look: String = "") -> int:
	EventBus.topic = "world"
	last_explore_look = look
	var limit := clampi(max_days, 1, 30)
	var days := 0
	var quiet_days := 0
	while days < limit and _can_act():
		var result := _explore_once(tags, true)
		days += 1
		if result["event"] != "nothing":
			break
		quiet_days += 1
	if quiet_days > 0 and _can_act():
		EventBus.post(("You explore for %s and find nothing of note. %s" % [Calendar.format_duration(quiet_days), Exploration.quiet_line(data, current_region, GameClock.total_days)]).strip_edges())
	_clear_explore_look()
	return days


## The look only matters while an encounter card of this exploration is pending.
func _clear_explore_look() -> void:
	if pending_encounter == "":
		last_explore_look = ""


## SIM-324: the Folk.available gate the explore roll uses, so counts and plates agree with what can roll.
func folk_ok_callable(region_id: String = "") -> Callable:
	var rid := region_id if region_id != "" else current_region
	return func(e: Dictionary) -> bool: return Folk.available(e, npcs, data, player, rid)


## SIM-324: unmet story ids `place` of the current region can roll for the player now (widow/bereaved aware).
func unmet_ids_at_place(place: Dictionary) -> Dictionary:
	return Exploration.unmet_ids_at_place(player, data, current_region, place, world_flags, Calendar.season_of(GameClock.total_days), GameClock.total_days, folk_ok_callable())


## What exploring here (or a place with `tags`) might bring, as one line.
func explore_outlook(tags: Array = []) -> String:
	if tags.is_empty():  # keep in step with Exploration.roll_tags
		tags = data.regions.get(current_region, {}).get("encounter_tags", [])
	tags = tags + WorldEvents.encounter_tags(data, world_events, current_region)
	var outlook := Exploration.outlook(player, data, tags, world_flags, Calendar.season_of(GameClock.total_days), current_region, GameClock.total_days, folk_ok_callable())
	var line := Guidance.outlook_plain(outlook) if Guidance.outlook_is_plain(player) else Guidance.outlook_text(outlook)
	if Exploration.mastered(player, data, current_region, world_flags, GameClock.total_days):
		line = (line + " You know every path here.").strip_edges()
	return line


## Once per region (world flag mastered_<region>): notes that the current region is now mastered.
func _check_mastery() -> void:
	var flag := "mastered_" + current_region
	if current_region == "" or world_flags.get(flag, false) or not Exploration.mastered(player, data, current_region, world_flags, GameClock.total_days):
		return
	world_flags[flag] = true
	LifeStats.add(player, "regions_mastered")
	EventBus.post("You know %s like the lines of your own palm." % Exploration.region_name(data, current_region), "progress")
	EventBus.region_mastered.emit(current_region)


## One day of exploring. Returns {event: "nothing"|"fight"|"choice"|"threat"|"story"}.
## `quiet` skips the per-day "find nothing" line (explore_many sums it up).
func _explore_once(tags: Array, quiet: bool) -> Dictionary:
	var result := _explore_day(tags, quiet)
	_check_mastery()
	return result


func _explore_day(tags: Array, quiet: bool) -> Dictionary:
	EventBus.topic = "world"
	if not _can_act():
		return {"event": "nothing"}
	var tags_in := tags.duplicate()
	if tags.is_empty():
		tags = data.regions.get(current_region, {}).get("encounter_tags", [])
	tags = tags + WorldEvents.encounter_tags(data, world_events, current_region)
	if Weather.of(data, current_region, GameClock.total_days) == "storm":
		if not quiet:  # explore_many would repeat it every storm day
			EventBus.post("A storm rolls over the sky; lightning walks the horizon.", "warning")
		_storm_strike()
	if Wildlife.tracks_today(data, current_region, GameClock.total_days, player.realm_index, player) \
			and int(world_flags.get("tracks_day_" + current_region, -1)) != GameClock.total_days:
		world_flags["tracks_day_" + current_region] = GameClock.total_days
		EventBus.post(Wildlife.TRACKS_LINE, "world")
	var encounter := Exploration.discovery_for(player, data, current_region, world_flags)
	Exploration.add_explore_day(player, current_region)
	last_explore_discovery = not encounter.is_empty()
	last_explore_deep_path = false
	if encounter.is_empty():
		encounter = Exploration.deep_path_for(player, data, current_region, world_flags, GameClock.total_days)
		last_explore_deep_path = not encounter.is_empty()
	if encounter.is_empty():
		var hunted := Bounties.hunt_roll(player, data, current_region, GameClock.total_days, rng)
		if hunted != "":
			return _hunt_bounty_foe(hunted)
		encounter = Exploration.roll_encounter(player, data, tags, world_flags, rng, _rival_for_roll(), 1.0 - ClanEstate.ward(clan, data, current_region), Calendar.season_of(GameClock.total_days), current_region, int(npc_favor.get(player.rival, 0)), folk_ok_callable(), GameClock.total_days)
		if String(encounter.get("rival", "")) != "" or encounter.has("rival_attitude"):
			Rivals.note_encounter(data, world_flags, GameClock.total_days)
	else:
		# Only the discovery itself marks the region discovered; a deeper path must not
		# use up a discovery the player has not met yet.
		if last_explore_discovery:
			world_flags["discovered_" + current_region] = true
			LifeStats.sync_discoveries(player, world_flags)
		_gain_renown("discovery" if last_explore_discovery else "deep_path")
	if encounter.is_empty():
		Exploration.note_explore(world_flags, Exploration.place_for_explore(data, current_region, tags_in, last_explore_look), false, GameClock.total_days)
		if not quiet:
			EventBus.post(("You search the area but find nothing. %s" % Exploration.quiet_line(data, current_region, GameClock.total_days)).strip_edges())
		_pass_time(1)
		return {"event": "nothing"}
	Exploration.note_explore(world_flags, Exploration.place_for_explore(data, current_region, tags_in, last_explore_look), int(player.encounter_counts.get(String(encounter.get("id", "")), 0)) == 0, GameClock.total_days)
	return _meet_encounter(encounter, explore_prefix(encounter, last_explore_discovery, last_explore_deep_path))


## WILD-015: the bait item the player could set on today's trail, "" when it is not a tracks day, the trail is
## already baited, or they hold none.
func bait_offer() -> String:
	if not _can_act() or not Wildlife.tracks_today(data, current_region, GameClock.total_days, player.realm_index, player):
		return ""
	if int(world_flags.get(Wildlife.bait_flag(current_region), -1)) == GameClock.total_days + 1:
		return ""
	return Wildlife.bait_item(player, data, current_region)


## WILD-015: spend one bait item and a day to bait the trail; the great beast walks weakened tomorrow (the day it comes).
func set_bait() -> bool:
	EventBus.topic = "world"
	var item_id := bait_offer()
	if item_id == "":
		EventBus.post("There is nothing to bait a trail with here, or no trail to bait.", "warning")
		return false
	player.add_item(item_id, -1)
	world_flags[Wildlife.bait_flag(current_region)] = GameClock.total_days + 1
	EventBus.post("You set %s on the trail and wait for dusk." % Text.a(String(data.items[item_id]["name"]).to_lower()), "world")
	_pass_time(1)
	EventBus.player_changed.emit()
	return true


## WEATHER-005: what a day of exploring in a storm may bring (lightning, or a lightning-struck branch).
func _storm_strike() -> void:
	var r := Weather.storm_explore(data, "storm", player, rng)
	match String(r["event"]):
		"lightning":
			if String(r["dao"]) != "":
				Dao.add_progress(player, data, String(r["dao"]), float(data.dao.get("seclusion_mult", 2.0)) * Weather.dao_mult(data, "storm", String(r["dao"])), rng)
				EventBus.post("Lightning finds you, and you find something in it.", "progress")
			elif String(r["injury"]) != "" and Injuries.inflict(player, data, String(r["injury"])):
				EventBus.post("Lightning finds you: you are left with %s." % Injuries.injury_name(data, String(r["injury"])), "danger")
			else:
				EventBus.post("Lightning cracks down beside you and leaves your hair standing on end.", "warning")
		"thunderwood":
			player.add_item("lightning_struck_wood", 1)
			EventBus.post("A bolt splits an old tree nearby; you pick up a piece of Lightning-struck Wood.", "info")


## The rival an encounter roll may use: none while the rival is keeping quiet (RIVAL-021).
func _rival_for_roll() -> CharacterData:
	if not Rivals.encounter_ready(data, world_flags, GameClock.total_days):
		return null
	return Rivals.rival_of(player, npcs)


## Message prefix for an encounter met while exploring.
static func explore_prefix(encounter: Dictionary, discovery: bool, deep_path: bool) -> String:
	if discovery:
		return "A discovery: "
	if deep_path:
		return "A hidden path: "
	if encounter.has("min_renown"):
		return "Your name is known here: "
	return ""


## Play out an encounter that happened (exploring or on the road): effects,
## time, rival consequences, then a choice or a fight. `prefix` heads the text.
func _meet_encounter(encounter: Dictionary, prefix: String = "") -> Dictionary:
	LifeStats.add(player, "encounters")
	Exploration.note_met(player, encounter, GameClock.total_days)
	pending_cast = Folk.pick(encounter, npcs, data, player, current_region, npc_favor, rng)
	var renown_before := Renown.value(player, current_region)
	var result := Exploration.resolve(player, data, encounter, world_flags, current_region)
	_effect_renown_banner(renown_before)
	result["notes"].append_array(_folk_favor(encounter.get("effects", {})))
	var text := rival_text(String(encounter.get("text", "")))
	if not result["notes"].is_empty():
		text += " (%s)" % ", ".join(result["notes"])
	text = prefix + text
	EventBus.post(text, "danger" if result["enemy"] != "" else "info")
	pending_encounter = ""
	pending_threat = ""
	_pass_time(result["days"])
	if not _can_act():
		return {"event": "story"}
	_rival_consequences(encounter)
	if not _can_act():
		return {"event": "story"}
	if encounter.has("choices"):
		pending_encounter = String(encounter["id"])
		EventBus.encounter_choice_requested.emit(pending_encounter)
		return {"event": "choice"}
	if result["enemy"] == "":
		return {"event": "story"}
	_resolve_explore_enemy(result["enemy"])
	return {"event": "threat" if pending_threat != "" else "fight"}


## The trail of the bounty's foe turns up while exploring (BOUNTY-001): a chosen fight, so a Dangerous foe is
## fought directly; a Deadly one is out of reach and the bounty stays open.
func _hunt_bounty_foe(enemy_id: String) -> Dictionary:
	var enemy_name := String(data.enemies[enemy_id].get("name", enemy_id))
	EventBus.post("You pick up the trail of the %s from your bounty." % enemy_name, "danger")
	pending_encounter = ""
	pending_threat = ""
	# The day passes after the hunt and the hunted bounty is paid even if it lapsed during the
	# fight, so a trail found on the bounty's last day can still be claimed.
	if Exploration.should_evade(player, data, enemy_id):
		EventBus.post("The %s is far beyond you. You lose the trail." % enemy_name, "warning")
		_pass_time(1)
		return {"event": "nothing"}
	_fight_bounty(enemy_id)
	if _can_act():
		_pass_time(1)
	return {"event": "fight"}


## Fight the active bounty's foe and pay the bounty on a win (BOUNTY-001, WILD-003). The hunt is paid
## even if it lapsed during the fight. Returns true if the player won and is still alive.
## `spoils` (when given) receives what the fight itself dropped, before the bounty pay (WILD-005 hunt log).
func _fight_bounty(enemy_id: String, spoils: Dictionary = {}) -> bool:
	var enemy_name := String(data.enemies[enemy_id].get("name", enemy_id))
	var bounty_id := String(player.bounty.get("id", ""))
	var before := player.inventory.duplicate()
	_bounty_fight = true
	var won := fight(enemy_id)
	_bounty_fight = false
	if won:
		spoils.merge(Wildlife.inventory_gain(before, player.inventory), true)
	if won and _can_act():
		_pay_bounty(bounty_id, enemy_name)
	return won


## Pay the active bounty `bounty_id` for a beaten quarry (shared by the bounty fight and WILD-008's great beast).
## `lead` starts the single message ("The Great Wild Boar was your quarry."); empty gives the plain line.
func _pay_bounty(bounty_id: String, enemy_name: String, lead: String = "") -> void:
	var bounty_region := String(Bounties.def_of(data, bounty_id).get("region", current_region))
	var paid := Bounties.complete(player, data, GameClock.total_days, bounty_id)
	# FOLK-034; a great beast (lead != "") already left the greater great_beast / great_trail news.
	if int(paid["stones"]) > 0 and lead == "":
		Folk.record_news(world_flags, "bounty", enemy_name, bounty_region, GameClock.total_days)
	var stones := int(paid["stones"])
	var bonus_line := " Your name earned you %d more." % int(paid["bonus"]) if int(paid["bonus"]) > 0 else ""
	EventBus.post("%sBounty claimed: %d spirit stones.%s" % [(lead + " ") if lead != "" else "", stones, bonus_line], "progress")
	EventBus.bounty_claimed.emit(enemy_name, stones)
	_gain_renown("bounty")
	EventBus.player_changed.emit()


## Take a bounty from a board. Takes no time.
func take_bounty(bounty_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var reason := Bounties.check_take(player, data, bounty_id, GameClock.total_days)
	if reason != "":
		EventBus.post(reason, "warning")
	else:
		Bounties.take(player, data, bounty_id, GameClock.total_days)
		var b := Bounties.def_of(data, bounty_id)
		EventBus.post("You take the bounty: %s (%d days)" % [b["text"], int(b["days"])], "info")
		EventBus.roamers_changed.emit()  # the quarry shows at once (WU-426)
	EventBus.player_changed.emit()


func abandon_bounty() -> void:
	EventBus.topic = "world"
	if not _can_act() or player.bounty.is_empty():
		return
	Bounties.abandon(player, data, GameClock.total_days)
	EventBus.post("You give up the hunt.", "info")
	EventBus.roamers_changed.emit()  # the hunted beast leaves the map (WILD-003)
	EventBus.player_changed.emit()


## A foe met while exploring: Deadly lethal foes are evaded, Dangerous lethal
## foes are sensed first and the player chooses (face_threat), the rest fight.
func _resolve_explore_enemy(enemy_id: String) -> void:
	var enemy: Dictionary = data.enemies[enemy_id]
	if Exploration.should_evade(player, data, enemy_id):
		EventBus.post("You sense overwhelming killing intent and slip away before the %s notices you." % enemy["name"], "warning")
		return
	if Exploration.should_offer_flee(player, data, enemy_id):
		pending_threat = enemy_id
		var intent := "hungry for a kill" if bool(enemy.get("lethal", false)) else "far stronger than you"
		EventBus.post("You sense a %s nearby, %s (%s, %d%% to win)." % [enemy["name"], intent, Combat.danger_label(player, data, enemy), roundi(Combat.win_chance(player, data, enemy) * 100.0)], "danger")
		EventBus.threat_sensed.emit(enemy_id)
		return
	_explore_fight(enemy_id)


## SEASON-021: a fight met while exploring; a win counts for a season hunt task.
func _explore_fight(enemy_id: String) -> bool:
	var won := fight(enemy_id)
	if won:
		_season_note("hunt", enemy_id, 1)
	return won


## FIGHT-002: the description under "Fight it" on the threat prompt: "Why: <reason>" when the odds are poor (< 35%)
## or great (>= 90%), then the final-death warning for a lethal foe.
func threat_fight_description(enemy_id: String) -> String:
	var enemy: Dictionary = data.enemies[enemy_id]
	var parts: PackedStringArray = []
	var chance := Combat.win_chance(player, data, enemy)
	if chance < 0.35 or chance >= 0.9:
		var why := Combat.odds_reason(player, data, enemy)
		if why != "":
			parts.append("Why: " + why)
	if bool(enemy.get("lethal", false)):
		var warn := Warnings.final_death_warning(player)
		if warn != "":
			parts.append(warn)
	return " ".join(parts)


## Answer a sensed threat: fight it, or slip away (one day).
func face_threat(fight_it: bool) -> void:
	if pending_threat == "" or not _can_act():
		push_warning("face_threat called with no pending threat")
		return
	var enemy_id := pending_threat
	pending_threat = ""
	if fight_it:
		_explore_fight(enemy_id)
		return
	LifeStats.add(player, "threats_fled")
	EventBus.post("You slip away before it finds you.")
	_pass_time(1)


var _delve_rival: String = ""  ## WU-679: the rival met on this delve, for the delve card


## Delve one floor deeper into an open secret realm in the current region
## (data/secret_realms.json): pay the entry cost once per opening, beat the
## floor's guardian, then claim one of its treasures. Losing drives you out,
## and so does a realm that closes before the floor is done (W-005d). Clearing
## the last floor grants the realm's inheritance once per life.
func enter_secret_realm(realm_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var today: int = GameClock.total_days
	var reason := SecretRealms.check_enter(player, data, realm_id, current_region, today)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var def := SecretRealms.realm(data, realm_id)
	var cost := SecretRealms.pay_entry(player, def, today)
	if cost > 0:
		EventBus.post("You pour %d spirit stones into the barrier of the %s and slip inside." % [cost, def["name"]], "info")
	_delve_rival = ""  # before any _emit_delve, so a "closed" card never carries the last delve's rival
	var floor_def := SecretRealms.next_floor(player, def, today)
	EventBus.post("%s: %s" % [floor_def.get("name", ""), floor_def.get("text", "")], "info")
	_artifact_whisper("first_secret_realm")
	if SecretRealms.closes_mid_floor(player, def, today):
		var expelled := SecretRealms.expel(player, data, def, today)
		var hurt := " (%s)" % Injuries.injury_name(data, expelled["injury"]) if expelled["injury"] != "" else ""
		EventBus.post("The %s shudders and begins to close. Its barrier hurls you out before you can claim the %s.%s" % [def["name"], floor_def.get("name", ""), hurt], "danger")
		_emit_delve(def, floor_def, "closed", "", false, {}, 0, String(expelled["injury"]))
		_pass_time(expelled["days"])
		return
	if SecretRealms.roll_rival(data, rng) and not _contest_realm_rival(def, floor_def):
		return
	var guardian := String(floor_def.get("guardian", ""))
	if guardian != "" and not fight_enemy(data.enemies[guardian]):
		if _can_act():
			EventBus.post("You are driven out of the %s." % def["name"], "warning")
			_emit_delve(def, floor_def, "expelled", guardian, false, {}, 0, "")
		return
	var items_before: Dictionary = player.inventory.duplicate()
	var qi_before := player.qi
	var result := SecretRealms.claim_floor(player, data, realm_id, today, world_flags, rng)
	var notes: PackedStringArray = result["notes"]
	EventBus.post("You claim the treasure of the %s. (%s)" % [result["floor_name"], ", ".join(notes)], "progress")
	if result["last"]:
		EventBus.post("You have plundered every floor of the %s." % def["name"], "progress")
		_receive_inheritance(realm_id)
	var gained: Dictionary = {}
	for iid: Variant in player.inventory:
		var more := int(player.inventory[iid]) - int(items_before.get(iid, 0))
		if more > 0:
			gained[iid] = more
	_emit_delve(def, floor_def, "claimed", guardian, guardian != "", gained, int(player.qi - qi_before), "", bool(result["last"]))
	_pass_time(result["days"])


## WU-677: tells the delve card how a floor went (EventBus.secret_realm_floor).
func _emit_delve(def: Dictionary, floor_def: Dictionary, outcome: String, guardian: String, won: bool, items: Dictionary, qi_gain: int, injury_id: String, cleared_all: bool = false) -> void:
	var floors: Array = def.get("floors", [])
	var upcoming := SecretRealms.next_floor(player, def, GameClock.total_days)
	var look := "rift"
	for place: Dictionary in data.regions.get(String(def.get("region", "")), {}).get("places", []):
		if String(place.get("type", "")) == "secret_realm":
			look = String(place.get("look", "rift"))
			break
	var report := {
		"realm_id": String(def.get("id", "")), "realm_name": String(def.get("name", "")), "look": look,
		"floor_index": floors.find(floor_def) + 1, "floor_count": floors.size(),
		"floor_name": String(floor_def.get("name", "")), "floor_text": String(floor_def.get("text", "")),
		"outcome": outcome, "guardian_id": guardian, "won": won, "items": items, "qi": qi_gain,
		"injury": Injuries.injury_name(data, injury_id) if injury_id != "" else "", "cleared_all": cleared_all,
		"next": {"name": String(upcoming.get("name", "")), "guardian_id": String(upcoming.get("guardian", ""))} if not upcoming.is_empty() else {},
		"rival": _delve_rival, "days_left": SecretRealms.days_until_close(def, GameClock.total_days),
	}
	EventBus.secret_realm_floor.emit(report)


## A rival cultivator contests the floor (W-005f): beat them and spare them
## (gratitude; rob or kill them later from their menu), or lose the floor.
## Returns true if the delve goes on.
func _contest_realm_rival(def: Dictionary, floor_def: Dictionary = {}) -> bool:
	var rival := SecretRealms.spawn_rival(npcs, data, def, rng)
	EventBus.post("%s, a %s cultivator, is here for the same treasure and attacks!" % [rival.name, Cultivation.realm_label(rival, data)], "danger")
	if not fight_enemy(Karma.npc_enemy(rival, data, player)):
		if _can_act():
			EventBus.post("%s claims the floor's treasure and leaves you in the dust." % rival.name, "warning")
			_delve_rival = rival.name
			_emit_delve(def, floor_def, "rival_lost", "", false, {}, 0, "")
		return false
	_delve_rival = rival.name
	var gratitude := int(data.secret_realm_rivals.get("spare_gratitude", 0))
	if gratitude > 0:
		Karma.add_gratitude(player, data, rival.id, gratitude)
	EventBus.post("You let the beaten %s go. They will remember your mercy, and you may meet again in %s." % [rival.name, Exploration.region_name(data, String(def.get("region", "")))], "karma")
	return _can_act()


func _receive_inheritance(realm_id: String) -> void:
	var legacy: Dictionary = SecretRealms.realm(data, realm_id).get("inheritance", {})
	if legacy.is_empty() or SecretRealms.has_inherited(player, realm_id):
		return
	var reason := SecretRealms.check_inheritance(player, data, realm_id, world_flags)
	if reason != "":
		EventBus.post(reason, "warning")
		return
	var notes := SecretRealms.claim_inheritance(player, data, realm_id, world_flags)
	EventBus.post("%s: %s (%s)" % [legacy.get("name", ""), legacy.get("text", ""), ", ".join(notes)], "progress")


## Attempt the next trial of an inheritance ground in the current region
## (data/inheritances.json): realm/attribute/alignment tests pass at once if
## met, fight trials must be won (losing is never lethal). Passing the last
## trial claims the inheritance; no one else can claim it after you.
func attempt_inheritance(inheritance_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var reason := Inheritances.check_attempt(player, data, inheritance_id, current_region, GameClock.total_days, world_flags)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var def := Inheritances.inheritance(data, inheritance_id)
	var stage := Inheritances.next_stage(player, def)
	EventBus.post("%s: %s" % [stage.get("name", ""), stage.get("text", "")], "info")
	var enemy := Inheritances.stage_enemy(data, stage)
	if not enemy.is_empty() and not fight_enemy(enemy):
		if _can_act():
			EventBus.post("You fail the trial of the %s. You may try again." % def["name"], "warning")
		return
	var result := Inheritances.pass_stage(player, data, inheritance_id, world_flags)
	if result["last"]:
		EventBus.post("You claim the %s! (%s)" % [def["name"], ", ".join(result["notes"])], "progress")
	else:
		EventBus.post("You pass the %s." % Inheritances.stage_title(String(result["stage_name"])), "progress")
	_pass_time(result["days"])


## The pending encounter's choices for the UI: [{index, label, disabled, reason, chance, lethal}]
## ([] when no encounter is waiting).
func encounter_choices() -> Array[Dictionary]:
	if pending_encounter == "" or not _can_act():
		return []
	return Exploration.choices(player, data, data.encounters.get(pending_encounter, {}), world_flags, npcs, GameClock.total_days)


## Pick choice `index` of the pending encounter: applies its outcome, passes
## its days and starts its fight, if any (a chosen fight is never evaded).
func choose_encounter(index: int) -> void:
	EventBus.topic = "world"
	if pending_encounter == "" or not _can_act():
		return
	var encounter: Dictionary = data.encounters.get(pending_encounter, {})
	var renown_before := Renown.value(player, current_region)
	var result := Exploration.resolve_choice(player, data, encounter, index, world_flags, current_region, rng, GameClock.total_days)
	_effect_renown_banner(renown_before)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	pending_encounter = ""
	pending_threat = ""
	last_explore_look = ""
	var picked: Dictionary = encounter["choices"][index]
	if result["failed"]:
		picked = picked["on_fail"]
	result["notes"].append_array(_folk_favor(picked.get("effects", {})))
	var text := rival_text(String(result["text"]))
	if not result["notes"].is_empty():
		text += " (%s)" % ", ".join(result["notes"])
	if String(result.get("verdict", "")) != "":
		text = (String(result["verdict"]) + " " + text).strip_edges()
	if text != "":
		EventBus.post(text, "danger" if result["enemy"] != "" else "karma" if result["karma"] else "info")
	EventBus.encounter_choice_resolved.emit()
	_check_mastery()
	_pass_time(result["days"])
	var choice: Dictionary = encounter["choices"][index]
	if result["failed"]:
		choice = choice["on_fail"]
	if _can_act():
		_rival_consequences(choice)
	if result["enemy"] != "" and _can_act():
		if _explore_fight(result["enemy"]):
			_grateful_npc(choice)
			_add_renown(int(choice.get("renown", 0)))
	elif _can_act():
		_grateful_npc(choice)
		_add_renown(int(choice.get("renown", 0)))


## RIV-001f: a choice with grateful_npc spawns the person it helped in the
## current region, owing the player that much gratitude (after a won fight
## when the choice has one).
func _grateful_npc(choice: Dictionary) -> void:
	var def: Dictionary = choice.get("grateful_npc", {})
	if def.is_empty():
		return
	var ages: Array = def.get("age_years", [18, 40])
	var opts := {"region": current_region, "age_years": rng.randi_range(int(ages[0]), int(ages[1])), "realm": String(def.get("realm", "mortal"))}
	if def.has("gender"):
		opts["gender"] = String(def["gender"])
	var npc := Npcs.spawn(npcs, data, rng, opts)
	npc_favor[npc.id] = int(def.get("favor", 0))
	Karma.add_gratitude(player, data, npc.id, int(def.get("amount", 0)))
	EventBus.post("%s will not forget what you did. (They owe you a debt.)" % npc.name, "karma")


## Encounter text with the rival's name and realm filled in (Rivals.fill).
func rival_text(text: String) -> String:
	return Folk.fill(Rivals.fill(text, Rivals.rival_of(player, npcs), data), pending_cast, npcs)


## ENC-011: applies the villager_favor / elder_favor of `effects` to the people the encounter named; the notes say whom.
func _folk_favor(effects: Dictionary) -> PackedStringArray:
	var notes: PackedStringArray = []
	var changes := Folk.favor_changes(effects, pending_cast)
	var family_changes := Family.family_favor_changes(effects, player, data, npcs, npc_favor)
	for fid: String in family_changes:
		changes[fid] = int(changes.get(fid, 0)) + int(family_changes[fid])
	var named_changes := Folk.named_favor_changes(effects, npcs)  # SIM-338
	for nid: String in named_changes:
		changes[nid] = int(changes.get(nid, 0)) + int(named_changes[nid])
	for npc_id: String in changes:
		var npc: CharacterData = npcs.get(npc_id)
		if npc == null:
			continue
		var delta := int(changes[npc_id])
		npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + delta, -100, 100)
		notes.append("%s thinks %s of you" % [npc.name, "better" if delta > 0 else "worse"])
	return notes


## RIVAL-013: the living, met rival's attitude toward the player; "" without one.
func _rival_attitude() -> String:
	var rival := Rivals.rival_of(player, npcs)
	if rival == null or not world_flags.get(Rivals.FIRST_MEETING_FLAG, false):
		return ""
	return Rivals.attitude(player, rival, int(npc_favor.get(rival.id, 0)), data)


## RIVAL-013: posts the line for an attitude move since `before` (see _rival_attitude).
func _post_attitude_change(before: String) -> void:
	var rival := Rivals.rival_of(player, npcs)
	if rival == null:
		return
	var line := Rivals.attitude_change_line(rival.name, before, _rival_attitude())
	if line != "":
		EventBus.post(line, "world")


## Applies an encounter's (or choice's) rival fields: rival_grudge and
## rival_favor change the rival's ledger and favor, fight_rival starts a
## non-lethal fight with the rival (RIV-002).
func _rival_consequences(entry: Dictionary) -> void:
	var rival := Rivals.rival_of(player, npcs)
	if rival == null:
		return
	var before := _rival_attitude()
	var grudge := int(entry.get("rival_grudge", 0))
	if grudge > 0:
		Karma.add_grudge(player, data, rival.id, grudge)
	var favor := int(entry.get("rival_favor", 0))
	if favor != 0:
		npc_favor[rival.id] = clampi(int(npc_favor.get(rival.id, 0)) + favor, -100, 100)
	_post_attitude_change(before)
	if bool(entry.get("fight_rival", false)):
		# RIVAL-022: a friendly invitation is a spar (no stones lost, no death), not a duel.
		if bool(entry.get("spar", false)):
			# RIVAL-023: the same cooldown the NPC menu's spar sets, so the loss advice is true.
			player.npc_action_days["spar:" + rival.id] = GameClock.total_days
			fight_enemy(Mentorship.spar_enemy(rival, data, player))
		else:
			fight_enemy(Karma.npc_enemy(rival, data, player))


## Leave the pending encounter without choosing (the UI offers this only when
## every choice is locked).
func dismiss_encounter() -> void:
	EventBus.topic = "world"
	if pending_encounter == "":
		return
	pending_encounter = ""
	pending_threat = ""
	last_explore_look = ""
	EventBus.post("You leave the matter be and walk away.")
	EventBus.encounter_choice_resolved.emit()
	EventBus.player_changed.emit()


## Gather materials from a place's gathering table (see Exploration.gather).
func gather(table: Array, days: int) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var wake := _chore_wake(days)  # SKIP-002
	var asked_days := days
	if not wake.is_empty():
		days = int(wake["days"])
	var season := Calendar.season_of(GameClock.total_days)
	var rolled: Array = []
	var base := Exploration.gather_table_for(player, data, table, season)
	var found := Exploration.gather(player, HerbLore.skill_table(data.herb_lore, base, player.gather_xp), rng, rolled, float(days) / float(asked_days))
	HerbLore.bonus_units(data.herb_lore, found, player.gather_xp, rng)
	Exploration.note_seasonal_gather(player, rolled, season)
	var kind_today := Weather.of(data, current_region, GameClock.total_days)
	var stormed := Weather.herb_penalty(data, kind_today, found)
	var thrived: Array[String] = Weather.herb_bonus(data, kind_today, found, rng)
	for item_id in thrived:
		found[item_id] = int(found[item_id]) + 1
	var tipped := Folk.tip_bonus(data, world_flags, GameClock.total_days, current_region, Exploration.gather_table_for(player, data, table, season))
	for item_id in tipped:
		found[item_id] = int(found.get(item_id, 0)) + int(tipped[item_id])
	var terrace := SeasonTasks.gather_bonus(player, data, current_region)  # SEASON-015
	if terrace > 0.0 and not found.is_empty() and rng.randf() < terrace:
		var top := SeasonTasks.top_unit_item(found)
		found[top] = int(found[top]) + 1
	var almanac_bonus := Almanac.gather_bonus(today_omen())  # CAL-010: no rng draw on a plain day
	if almanac_bonus > 0.0 and not found.is_empty() and rng.randf() < almanac_bonus:
		var lucky := SeasonTasks.top_unit_item(found)
		found[lucky] = int(found[lucky]) + 1
	var notes: PackedStringArray = []
	for item_id in found:
		player.add_item(item_id, found[item_id])
		notes.append("+%d %s" % [found[item_id], Items.item_plural(data, item_id, found[item_id])])
		_season_note("gather", String(item_id), int(found[item_id]))
	var first_finds: PackedStringArray = []
	for item_id in found:
		if data.items.get(item_id, {}).get("tags", []).has("herb") and HerbLore.record_find(player, item_id, int(found[item_id])):
			first_finds.append(String(data.items[item_id]["name"]))
	var old_rank := HerbLore.rank_name(data.herb_lore, player.gather_xp)
	player.gather_xp += HerbLore.xp_gain(data.herb_lore, base, found) + HerbLore.FIRST_FIND_XP * first_finds.size()
	if HerbLore.rank_name(data.herb_lore, player.gather_xp) != old_rank:
		EventBus.post("Your herb lore has improved: %s." % HerbLore.rank_name(data.herb_lore, player.gather_xp), "progress")
	if notes.is_empty():
		EventBus.post("You search for %s but find nothing worth taking." % Calendar.format_duration(days))
	else:
		EventBus.post("You gather for %s. (%s)" % [Calendar.format_duration(days), ", ".join(notes)], "progress")
	if not wake.is_empty():
		EventBus.post(String(wake["text"]).replace("You open your eyes", "You straighten up from the herbs"))
	for herb_name in first_finds:
		EventBus.post("First find: %s!" % herb_name, "progress")
	for item_id in tipped:
		var tip: Dictionary = Folk.active_tip(world_flags, GameClock.total_days)
		var friend: CharacterData = npcs.get(String(tip.get("npc_id", "")))
		EventBus.post("%s's tip was good: +%d %s." % [friend.name if friend != null else "Your friend", tipped[item_id], Items.item_plural(data, item_id, tipped[item_id])], "info")
	if not stormed.is_empty():
		EventBus.post("The storm batters the herbs: each stack yields less.", "info")
	for item_id in thrived:
		EventBus.post("The rain has the herbs thriving: +1 %s." % Items.item_plural(data, item_id, 1), "info")
	if Exploration.locked_gather_count(player, data, table) > 0:
		EventBus.post("You sense rarer treasures here, but your cultivation is too shallow to find them.")
	_pass_time(days)


## The friend's tip in force, for the UI: "" or "Tip: Spirit Grass in Misty Forest (4 days left)".
func active_tip_text() -> String:
	var tip := Folk.active_tip(world_flags, GameClock.total_days)
	if tip.is_empty():
		return ""
	var left := int(tip["until"]) - GameClock.total_days
	return "Tip: %s in %s (%s left)" % [data.items.get(String(tip["item"]), {}).get("name", tip["item"]), data.regions.get(String(tip["region"]), {}).get("name", tip["region"]), Calendar.format_duration(left + 1)]


## Fish a pond's catch table (FISH-001): like gather, but the weather moves the chance of a catch.
## `quality` (0..1, FISH-003) is how well the cast went; 0.5 is an ordinary one.
func fish(table: Array, days: int, place_name: String = "", quality: float = 0.5) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var season := Calendar.season_of(GameClock.total_days)
	var weather_kind := Weather.of(data, current_region, GameClock.total_days)
	if Fishing.too_wild(weather_kind):
		EventBus.post(Fishing.STORM_REFUSAL, "warning")
		return
	var iced := Fishing.is_iced(data, current_region, season)
	var mult := Weather.fishing_multiplier(data, weather_kind) * (1.0 + SeasonTasks.fish_bonus(player, data, current_region)) * Almanac.fishing_mult(today_omen())
	var base := Exploration.gather_table_for(player, data, Fishing.filter_flags(Fishing.filter_ice(Fishing.filter_weather(table, weather_kind), iced), world_flags), season)
	var usable := Weather.scale_catch(Fishing.skill_table(base, quality, player.fishing_xp), mult)
	var found: Dictionary = {}
	var slipped := Fishing.got_away(quality, rng)
	if not slipped:
		found = Exploration.gather(player, usable, rng)
		for i in Fishing.extra_draws(data, weather_kind):
			var more := Exploration.gather(player, usable, rng)
			for id: String in more:
				found[id] = int(found.get(id, 0)) + int(more[id])
		for i in Fishing.bonus_draws(player.fishing_xp, rng):
			var bonus := Exploration.gather(player, usable, rng)
			for id: String in bonus:
				found[id] = int(found.get(id, 0)) + int(bonus[id])
		var trophy := Fishing.trophy_in(base, found)
		if trophy != "" and not Fishing.trophy_allowed(quality, player.fishing_xp):
			# Only the trophy draw comes to nothing; the trip's other fish are still caught.
			found.erase(trophy)
			if quality >= 0.5:
				EventBus.post("Something huge takes the bait and snaps the line.")
	base = Fishing.filter_trophy(base, quality, player.fishing_xp)
	var beginner := ""
	if found.is_empty() and player.catch_log.is_empty():
		var pick := Fishing.beginner_catch(base, data)
		if pick != "":
			found[pick] = 1
			beginner = String(data.items[pick]["name"])
			EventBus.post((Fishing.BEGINNER_SLIPPED if slipped else Fishing.BEGINNER_LUCK) % beginner, "progress")
	if slipped and beginner == "":
		EventBus.post(Fishing.GOT_AWAY)
	var old_rank := Fishing.rank_name(player.fishing_xp)
	player.fishing_xp += Fishing.xp_gain(base, found)
	var notes: PackedStringArray = []
	var first_catches: PackedStringArray = []
	var trophy_caught := ""
	for item_id in found:
		player.add_item(item_id, found[item_id])
		notes.append("+%d %s" % [found[item_id], Items.item_plural(data, item_id, found[item_id])])
		_season_note("catch", String(item_id), int(found[item_id]))
		if data.items.get(item_id, {}).get("tags", []).has("fish") and Fishing.record_catch(player, item_id, int(found[item_id])):
			first_catches.append(String(data.items[item_id]["name"]))
			player.fishing_xp += Fishing.FIRST_CATCH_XP
			if Fishing.trophy_in(base, {item_id: 1}) != "":
				trophy_caught = String(data.items[item_id]["name"])
	var where := " at the %s" % place_name if place_name != "" else ""
	if iced:
		EventBus.post("You chop a hole in the ice%s." % (" at the %s" % place_name if place_name != "" else ""))
	if notes.is_empty():
		EventBus.post("You fish for %s%s but nothing bites." % [Calendar.format_duration(days), where])
	else:
		EventBus.post("You fish for %s%s: %s." % [Calendar.format_duration(days), where, ", ".join(notes)], "progress")
	for fish_name in first_catches:
		EventBus.post("First catch: %s!" % fish_name, "progress")
	if trophy_caught != "":
		EventBus.post("Pond legend: you landed the %s!" % trophy_caught, "progress")
	# After the first-catch bonus, so a rank reached through it is announced too.
	if Fishing.rank_name(player.fishing_xp) != old_rank:
		var perk := Fishing.rank_perk(player.fishing_xp)
		EventBus.post("Your fishing has improved: %s.%s" % [Fishing.rank_name(player.fishing_xp), " " + perk if perk != "" else ""], "progress")
	_pass_time(days)


## FISH-002: cook a home meal (data/recipes.json home_meals) from ingredients in the pack.
func cook_meal(meal_id: String) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var first_time := int(player.cooked_meals.get(meal_id, 0)) == 0
	var result := Cooking.cook(player, data, meal_id)
	if not result["ok"]:
		EventBus.post(String(result["reason"]), "warning")
		return
	if first_time:
		Folk.record_dish_cooked(world_flags, player, data, meal_id, GameClock.total_days)  # COOK-003
	EventBus.post("You cook %s: +%d %s." % [Cooking.meal(data, meal_id)["name"], result["count"], Items.item_plural(data, String(result["item"]), int(result["count"]))], "progress")
	EventBus.player_changed.emit()
	_pass_time(int(result["days"]))


## MARKET-008: the open shop's wanted item today: {item, mult, left} (left = units still bought at the bonus), or {}.
func market_wanted() -> Dictionary:
	if shop_name == "":
		return {}
	var place := ShopDiscounts.place_named(data, current_region, shop_name)
	var w := Places.wanted_today(place, GameClock.total_days)
	if w.is_empty():
		return {}
	w["left"] = maxi(0, Places.WANTED_CAP - _wanted_sold_today())
	return w


## MARKET-009: units of the wanted item sold at the open shop today (one {day, sold} entry per stall, overwritten each day).
func _wanted_sold_today() -> int:
	var e: Variant = (world_flags.get("market_wanted_sold", {}) as Dictionary).get(Places.place_key(shop_name), {})
	if e is Dictionary and int((e as Dictionary).get("day", -1)) == GameClock.total_days:
		return int((e as Dictionary).get("sold", 0))
	return 0


## MARKET-009: true once the player has sold the named stall's wanted item on enough market days.
func is_market_regular(stall_name: String) -> bool:
	if player == null:
		return false
	var place := ShopDiscounts.place_named(data, current_region, stall_name)
	return Places.is_regular(place, int(player.market_regular.get(Places.place_key(stall_name), 0)))


func sell_item(item_id: String, quantity: int = 1) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var bonus_units := 0
	var bonus_mult := 1.0
	var want := market_wanted()
	if not want.is_empty() and String(want["item"]) == item_id:
		bonus_units = mini(quantity, int(want["left"]))
		bonus_mult = float(want["mult"])
	if player.item_count(item_id) < quantity:
		EventBus.post("You do not have enough.", "warning")
		EventBus.player_changed.emit()
		return
	var result := _sell_flooded(item_id, quantity - bonus_units) if quantity > bonus_units else {"ok": true, "reason": "", "stones": 0}
	if result["ok"] and bonus_units > 0:
		var bonus := Items.sell(player, data, item_id, bonus_units, price_season(), bonus_mult, Almanac.sell_mult(today_omen()))
		result["ok"] = bonus["ok"]
		result["reason"] = bonus["reason"]
		result["stones"] = int(result["stones"]) + int(bonus["stones"])
		if bonus["ok"]:
			_record_wanted_sale(bonus_units)
			_season_note("sell_wanted", "", bonus_units)
	if result["ok"]:
		EventBus.post("You sell %d %s for %d spirit stones." % [quantity, Items.item_plural(data, item_id, quantity), result["stones"]])
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## MARKET-011: units of `item_id` sold to the open shop that still count as a glut ("<shop>|<item>" -> {day, count}).
func _flood_key(item_id: String) -> String:
	return "%s|%s" % [Places.place_key(shop_name), item_id]


func _flood_units(item_id: String) -> int:
	if shop_name == "":
		return 0
	return Items.flood_count((world_flags.get("market_sold", {}) as Dictionary).get(_flood_key(item_id), {}), GameClock.total_days)


## MARKET-011: factor on the open shop's sell price for the next unit of `item_id` (1.0 when not flooded).
func market_flood_mult(item_id: String) -> float:
	return Items.flood_mult(data, _flood_units(item_id))


## MARKET-011: sells `quantity` units one at a time, each at the flood factor of the units sold before it.
func _sell_flooded(item_id: String, quantity: int) -> Dictionary:
	var total := {"ok": true, "reason": "", "stones": 0}
	if shop_name == "":
		return Items.sell(player, data, item_id, quantity, price_season(), 1.0, Almanac.sell_mult(today_omen()))
	var tally: Dictionary = world_flags.get("market_sold", {})
	var today := GameClock.total_days
	var count := _flood_units(item_id)
	for i in quantity:
		var r := Items.sell(player, data, item_id, 1, price_season(), Items.flood_mult(data, count), Almanac.sell_mult(today_omen()))
		if not r["ok"]:
			total["ok"] = i > 0
			total["reason"] = r["reason"]
			break
		total["stones"] = int(total["stones"]) + int(r["stones"])
		count += 1
	if int(total["stones"]) > 0:
		tally[_flood_key(item_id)] = {"day": today, "count": count}
		Items.flood_prune(tally, today)
		world_flags["market_sold"] = tally
	return total


## MARKET-009: tally wanted units sold today; the first sale of a market day counts toward being a regular.
func _record_wanted_sale(units: int) -> void:
	var key := Places.place_key(shop_name)
	var was_sold := _wanted_sold_today()
	var tally: Dictionary = world_flags.get("market_wanted_sold", {})
	tally[key] = {"day": GameClock.total_days, "sold": was_sold + units}
	world_flags["market_wanted_sold"] = tally
	if was_sold > 0:
		return
	var place := ShopDiscounts.place_named(data, current_region, shop_name)
	var days := int(player.market_regular.get(key, 0)) + 1
	player.market_regular[key] = days
	if days == Places.regular_after(place):
		EventBus.post("%s now treats you as a regular: cheaper wares and one more on the table each market day." % shop_name, "progress")


## Sells every full stack in `ids` (see Items.bulk_sell_ids) with one message.
## Returns the stones earned.
func sell_all(ids: Array) -> int:
	EventBus.topic = "trade"
	if not _can_act():
		return 0
	var sold := 0
	var stones := 0
	for id in ids:
		var count := player.item_count(id)
		var result := _sell_flooded(id, count)
		if result["ok"]:
			sold += count
			stones += int(result["stones"])
	if sold > 0:
		EventBus.post("You sell %d %s for %d spirit stones." % [sold, "item" if sold == 1 else "items", stones])
	else:
		EventBus.post("You have nothing to sell.", "warning")
	EventBus.player_changed.emit()
	return stones


# --- Dialogue ----------------------------------------------------------------
# A dialogue window (or the NPC's own menu) calls start_dialogue, renders
# dialogue_view() and calls choose_dialogue until dialogue_ended fires.

func start_dialogue(npc_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var dialogue := _npc_dialogue(npc_id)
	var npc: CharacterData = npcs.get(npc_id)
	if dialogue.is_empty() or npc == null or not npc.alive:
		return
	var node := Dialogue.entry_node(dialogue, _dialogue_ctx(npc_id))
	if node == "":
		return
	dialogue_npc = npc_id
	dialogue_event = ""
	dialogue_node = node
	if not world_flags.has(Guidance.MET_FLAG + npc_id):
		world_flags[Guidance.MET_FLAG + npc_id] = GameClock.total_days  # GUIDE-270
	pending_greeting = ""
	_greet_renowned(npc_id, true)
	_friend_scene(npc_id)
	_named_remembers(npc_id)
	_note_teacher_seen(npc_id)
	_teacher_remarks(npc_id)
	_teach_lessons(npc_id)
	var visit := Letters.take_visit_bonus(npc_id, data, world_flags)  # SIM-287: a named person's invitation is honoured by talking to them too (chat() refuses them)
	if visit > 0:
		npc_favor[npc_id] = mini(100, int(npc_favor.get(npc_id, 0)) + visit)
		EventBus.post("%s is glad you came when invited. (%s)" % [npc.name, _favor_text(npc_id)], "progress")
	EventBus.dialogue_requested.emit(npc_id)


## FOLK-020: a close named villager teaches one lasting lesson (at most one per NPC per day), once.
func _teach_lessons(npc_id: String) -> void:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null or not npc.alive or player == null:
		return
	if Npcs.region_of(npc, data) != current_region:  # FOLK-021: taught only where the teacher stands
		return
	var today := GameClock.total_days
	if Folk.taught_today(npc_id, player.lessons_taught, today):
		return
	var due := Folk.due_lessons(data, npc_id, Folk.tier_index(data, int(npc_favor.get(npc_id, 0))), player.lessons_taught)
	if due.is_empty():
		return
	var lesson: Dictionary = due[0]["lesson"]
	var known_before: Array = player.techniques.keys()
	var notes := Effects.apply(player, data, lesson.get("effects", {}), world_flags, current_region, today)
	_note_taught_by(npc_id, known_before)
	player.lessons_taught[String(due[0]["key"])] = today
	_note_teacher_seen(npc_id)
	EventBus.post("%s: \"%s\"" % [npc.name, Folk.lesson_line(lesson, npc.name, player.name)], "people")
	for note in notes:
		EventBus.post(note, "progress")
	EventBus.lesson_taught.emit(npc_id, String(npc.name), Folk.lesson_line(lesson, npc.name, player.name), ", ".join(notes))
	EventBus.npc_reaction.emit(npc_id, "happy")  # WU-486
	EventBus.player_changed.emit()


## FOLK-020: lessons of a named villager for the UI: [{tier_name, taught, text_if_taught}].
func lessons_for(npc_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var npc: CharacterData = npcs.get(npc_id)
	var lessons := Folk.lessons_of(data, npc_id)
	for i in lessons.size():
		var taught := player != null and player.lessons_taught.has("%s:%d" % [npc_id, i])
		result.append({"tier_name": String(data.family["folk_tiers"][int(lessons[i]["tier"])]["name"]), "taught": taught,
			"text_if_taught": Folk.lesson_line(lessons[i], npc.name if npc != null else npc_id, player.name if player != null else "") if taught else ""})
	return result


## FOLK-019: a named villager opening their dialogue says at most one remembered line: the gift
## memory if due (consumed), else the village news once per NPC per news item.
func _named_remembers(npc_id: String) -> void:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null:
		return
	var remembered := Folk.gift_memory_line(world_flags, npc_id, data, GameClock.total_days, true)
	if remembered != "":
		EventBus.post("%s: \"%s\"" % [npc.name, remembered], "info")
		return
	if _dish_noticed(npc_id) or _family_birthday_words(npc_id) or _player_birthday_words(npc_id) or _festival_memory(npc_id) or _festival_words(npc_id):  # FOLK-027, FOLK-026, FOLK-025
		return
	var news: Variant = world_flags.get("village_news")
	if not (news is Dictionary):
		return
	var key := "news_told_" + npc_id
	if world_flags.has(key) and int(world_flags[key]) == int(news.get("day", -1)):
		return
	var line := Folk.news_line(npc, world_flags, data, current_region, GameClock.total_days, true)
	if line == "":
		return
	world_flags[key] = int(news.get("day", -1))
	EventBus.post("%s: \"%s\"" % [npc.name, line.replace("{player}", player.name)], "info")


## FOLK-026: a friend who went to a festival with you recalls it on their first chat within 10 days (+2 favor, once).
func _festival_memory(npc_id: String) -> bool:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null:
		return false
	var line := Folk.festival_memory_line(npc, data, world_flags, GameClock.total_days, true)
	if line == "":
		return false
	npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + Folk.FESTIVAL_MEMORY_FAVOR, -100, 100)
	EventBus.post("%s: \"%s\"" % [npc.name, line.replace("{player}", player.name)], "info")
	return true


## COOK-003: the friend who taught a dish remarks on it the first time they see you after you cooked it (+3 favor, once per dish).
func _dish_noticed(npc_id: String) -> bool:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null or player == null:
		return false
	var found := Folk.dish_noticed(npc, data, world_flags, GameClock.total_days, true)
	if found.is_empty():
		return false
	npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + Folk.DISH_NOTICED_FAVOR, -100, 100)
	EventBus.post("%s: \"%s\"" % [npc.name, String(found["line"])], "info")
	return true


## CAL-009: a spouse or child chatting on their own birthday: a family line, +3 favor, once a year.
func _family_birthday_words(npc_id: String) -> bool:
	var npc: CharacterData = npcs.get(npc_id)
	var line := Folk.family_birthday_line(npc, player, data, GameClock.total_days, world_flags, true)
	if line == "":
		return false
	npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + Folk.FAMILY_BIRTHDAY_FAVOR, -100, 100)
	EventBus.post("%s: \"%s\"" % [npc.name, line], "people")
	return true


## FOLK-027: on your birthday a villager you know wishes you well (+2 favor once a year), and family gives a dish.
func _player_birthday_words(npc_id: String) -> bool:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null:
		return false
	var told := false
	var line := Folk.player_birthday_line(npc, player, data, GameClock.total_days, int(npc_favor.get(npc_id, 0)), world_flags, true)
	if line != "":
		npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + Folk.PLAYER_BIRTHDAY_FAVOR, -100, 100)
		EventBus.post("%s: \"%s\"" % [npc.name, line], "info")
		told = true
		var gift := Folk.player_birthday_gift_of(npc_id, data)  # FOLK-030
		if not gift.is_empty() and Folk.player_birthday_own_line(npc_id, data):
			player.add_item(String(gift["item"]), int(gift["count"]))
			EventBus.post("%s gives you %d %s." % [npc.name, int(gift["count"]), Items.item_plural(data, String(gift["item"]), int(gift["count"]))], "info")
			EventBus.player_changed.emit()
	if player.spouses.has(npc_id) or player.children.has(npc_id):
		var dish := Folk.player_birthday_gift(player, data, GameClock.total_days, world_flags, true)
		if dish != "":
			player.add_item(dish, 1)
			EventBus.post("%s brings you %s for your birthday." % [npc.name, String(data.items[dish]["name"])], "people")
			EventBus.player_changed.emit()
			told = true
	return told


## FOLK-025: a villager chatting while a festival runs in their region says their festival line, once per festival per year.
func _festival_words(npc_id: String) -> bool:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null:
		return false
	var region := String(data.npcs.get(npc_id, {}).get("region", current_region))
	var said := Folk.festival_line(npc, data, world_events, region, GameClock.total_days, world_flags)
	if said.is_empty():
		return false
	Folk.mark_festival_told(world_flags, npc_id, String(said["event"]), GameClock.total_days)
	EventBus.post("%s: \"%s\"" % [npc.name, String(said["line"]).replace("{player}", player.name)], "info")
	return true


## Start a story event: a dialogue file (data/dialogue/) not bound to an NPC.
## `once_flag` (optional) is a world flag set when it starts; an event whose
## flag is already set does not start. Returns true if it started.
func start_event(dialogue_id: String, once_flag: String = "") -> bool:
	EventBus.topic = "world"
	if not _can_act() or in_dialogue() or not data.dialogues.has(dialogue_id):
		return false
	if once_flag != "" and world_flags.get(once_flag, false):
		return false
	var node := Dialogue.entry_node(data.dialogues[dialogue_id], _dialogue_ctx(""))
	if node == "":
		return false
	if once_flag != "":
		world_flags[once_flag] = true
	dialogue_npc = ""
	dialogue_event = dialogue_id
	dialogue_node = node
	EventBus.dialogue_requested.emit("")
	return true


## Starts the pending intro event of a fresh character, once (world flag
## INTRO_EVENT_FLAG). Called by the HUD when it is ready to show it.
func start_pending_event() -> void:
	var event_id := pending_event
	pending_event = ""
	if event_id != "":
		start_event(event_id, INTRO_EVENT_FLAG)


## True while a conversation or story event is in progress.
func in_dialogue() -> bool:
	return dialogue_npc != "" or dialogue_event != ""


## The current node: {id, speaker, text, choices: [{index, label, disabled,
## reason}]}, or {} when no conversation is in progress.
func dialogue_view() -> Dictionary:
	if not in_dialogue():
		return {}
	return Dialogue.view(_current_dialogue(), dialogue_node, _dialogue_ctx(dialogue_npc))


## Picks choice `index` (from dialogue_view) of the current node. Emits
## dialogue_ended once effects and time are applied if the conversation is over.
func choose_dialogue(index: int) -> void:
	EventBus.topic = "world"
	if not in_dialogue() or not _can_act():
		return
	var npc_id := dialogue_npc
	var known_before: Array = player.techniques.keys()
	var result := Dialogue.choose(_current_dialogue(), dialogue_node, index, _dialogue_ctx(npc_id))
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		return
	_note_taught_by(npc_id, known_before)
	if result["favor"] != 0 and npc_id != "":
		var before := _rival_attitude()
		npc_favor[npc_id] = int(npc_favor.get(npc_id, 0)) + result["favor"]
		_post_attitude_change(before)
	if not result["notes"].is_empty():
		EventBus.post("(%s)" % ", ".join(result["notes"]), "karma")
	dialogue_node = result["next"]
	_pass_time(result["days"])
	if dialogue_node == "" or not _can_act():
		end_dialogue()
	else:
		EventBus.player_changed.emit()


func end_dialogue() -> void:
	var npc_id := dialogue_npc
	dialogue_npc = ""
	dialogue_node = ""
	dialogue_event = ""
	EventBus.dialogue_ended.emit(npc_id)
	EventBus.player_changed.emit()


## True if talking to `npc_id` would open a conversation file.
func has_dialogue(npc_id: String) -> bool:
	return not _npc_dialogue(npc_id).is_empty()


## A named NPC's own dialogue file; generated adults (no def) fall back to
## GENERIC_DIALOGUE, children have nothing to say.
func _npc_dialogue(npc_id: String) -> Dictionary:
	if data.npcs.has(npc_id):
		return data.dialogues.get(data.npcs[npc_id].get("dialogue", ""), {})
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null or npc.age_years() < int(data.family.get("adult_age", 16)):
		return {}
	return data.dialogues.get(GENERIC_DIALOGUE, {})


## The dialogue file in progress: the story event's, else the NPC's.
func _current_dialogue() -> Dictionary:
	if dialogue_event != "":
		return data.dialogues.get(dialogue_event, {})
	return _npc_dialogue(dialogue_npc)


func _dialogue_ctx(npc_id: String) -> Dictionary:
	return {"player": player, "npc": npcs.get(npc_id), "data": data, "flags": world_flags, "favor": int(npc_favor.get(npc_id, 0)), "today": GameClock.total_days, "rival": Rivals.rival_of(player, npcs)}


## FOLK-038: the "(favor N; M to ...)" text for `npc_id`: courtship steps only when they could be courted.
func _favor_text(npc_id: String) -> String:
	return Family.favor_progress_for(player, npcs.get(npc_id), int(npc_favor.get(npc_id, 0)), data, npcs)


## Spend time courting an NPC (needs some favor first); raises their favor.
func court(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var result := Family.court(player, npcs.get(npc_id), int(npc_favor.get(npc_id, 0)), data, npcs)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	var courted := NpcClans.scaled_favor(npc_clans, data, npc_id, int(result["favor"]), int(result["favor"]))
	var before := _rival_attitude()
	npc_favor[npc_id] = int(npc_favor.get(npc_id, 0)) + courted
	EventBus.post("You spend days in %s's company. They warm to you. (%s)" % [npcs[npc_id].name, _favor_text(npc_id)], "progress")
	_post_attitude_change(before)
	_pass_time(result["days"])


## FOLK-013: when you talk to a villager and a friend scene is due (one a day), play it once.
func _friend_scene(npc_id: String) -> void:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null or player.scene_day == GameClock.total_days:
		return
	var scene := Folk.scene_due(player, data, npc_id, int(npc_favor.get(npc_id, 0)), npc, current_region, Weather.of(data, current_region, GameClock.total_days))
	if scene.is_empty():
		return
	Folk.mark_scene(player, String(scene["id"]), GameClock.total_days)
	var text := String(scene["text"]).replace("{name}", String(npc.name))
	EventBus.post(text, "people")
	var gift_name := ""
	var gift_id := ""
	if scene.has("gift"):
		gift_id = String(scene["gift"])
		player.add_item(String(scene["gift"]), 1)
		gift_name = String(data.items[String(scene["gift"])].name)
		EventBus.post("%s gives you %s." % [npc.name, gift_name], "people")
	EventBus.friend_scene.emit(npc_id, String(npc.name), text, gift_name, gift_id)
	EventBus.npc_reaction.emit(npc_id, "happy")  # WU-486


## WORLD-003: what a neighbour says in passing today given your favor with them ("" if nothing).
func greeting_for(npc_id: String) -> String:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null:
		return ""
	var news := FolkNews.take(player, data, npc_id, npcs)  # FOLK-046
	if news == "":
		news = FolkNews.take_own(player, data, npc_id, GameClock.total_days)  # FOLK-050
	if news != "":
		return news
	var mate := FriendInvite.sect_mate_greeting(player, data, world_flags, npc, GameClock.total_days)  # C-430
	if mate != "":
		return mate.replace("{player}", player.name)
	var line := Folk.greeting(npc, int(npc_favor.get(npc_id, 0)), GameClock.total_days, data, world_flags, Weather.of(data, current_region, GameClock.total_days), current_region, rng, Almanac.salt_of(player)).replace("{player}", player.name)
	if line.contains("{partner}"):
		line = line.replace("{partner}", String(npcs[npc.spouses.back()].name) if not npc.spouses.is_empty() and npcs.has(npc.spouses.back()) else "my beloved")
	if line.contains("{child}"):
		line = line.replace("{child}", String(npcs[npc.children.back()].name) if not npc.children.is_empty() and npcs.has(npc.children.back()) else "the little one")
	return line


## FOLK-017: where named villager `npc_id` stands today ({pos, why}, Folk.spot_for with today's weather).
func npc_spot(npc_id: String) -> Dictionary:
	var def: Dictionary = data.npcs.get(npc_id, {})
	if def.is_empty():
		return {"pos": Vector2.ZERO, "why": "home"}
	var moved: CharacterData = npcs.get(npc_id)
	if moved != null and moved.home_region != "" and moved.home_region != String(def.get("region", "")):  # FOLK-055: a friend living at their sect
		var hall := Sects.home_hall(data, String(moved.sect.get("id", "")))
		var size: Array = data.regions.get(moved.home_region, {}).get("map", {}).get("size", [1600, 1000])
		var pos: Array = hall.get("pos", [size[0] / 2, size[1] / 2])
		return {"pos": Vector2(float(pos[0]), float(pos[1]) + 40.0), "why": "home"}
	return Folk.spot_for(data, def, GameClock.total_days, Weather.of(data, String(def.get("region", "")), GameClock.total_days), world_events)


## WORLD-007: the generated villager dropping by today ("" = nobody). The world places them and the Look line reports it.
func visitor_today() -> String:
	if player == null:
		return ""
	var region: Dictionary = data.regions.get(current_region, {})
	if Npcs.visit_place_of(region, FamilyHome.has_home(player, npcs, data, current_region)).is_empty():
		return ""
	var weather := Weather.of(data, current_region, GameClock.total_days)
	return Folk.visitor(npcs, npc_favor, data, player, current_region, GameClock.total_days, weather, player.folk_visit_day)


## WORLD-007: where today's visitor stands ({} for anyone else).
func visit_place_for(npc_id: String) -> Dictionary:
	if npc_id == "" or npc_id != visitor_today():
		return {}
	return Npcs.visit_place_of(data.regions.get(current_region, {}), FamilyHome.has_home(player, npcs, data, current_region))


## FOLK-006: where villagers made friends by your mediation stand today (npc id -> place; empty when no mark).
func together_places() -> Dictionary:
	if player == null:
		return {}
	var day := GameClock.total_days
	return Folk.together_places(npcs, world_flags, current_region, data.regions.get(current_region, {}), day, Weather.of(data, current_region, day))


## WORLD-007: why you cannot share tea with `npc_id` now ("" when you can).
func check_tea(npc_id: String) -> String:
	if npc_id == "" or npc_id != visitor_today():
		return "There is nobody here to share tea with."
	if int(player.folk_visit_day.get(npc_id, -1)) == GameClock.total_days:
		return "You have already shared tea today."
	return ""


## WORLD-007: share tea with today's visitor: favor (ignoring the chat cap) and maybe a gathering tip.
func share_tea(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var reason := check_tea(npc_id)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var rules := Folk.visit_rules(data)
	var npc: CharacterData = npcs[npc_id]
	npc_favor[npc_id] = mini(100, int(npc_favor.get(npc_id, 0)) + int(rules["tea_favor"]))
	player.folk_visit_day[npc_id] = GameClock.total_days
	var neighbours: Array = []
	for route: Dictionary in data.regions.get(current_region, {}).get("routes", []):
		neighbours.append(String(route.get("to", "")))
	var season := Calendar.season_of(GameClock.total_days)
	var tip := Folk.roll_tip(player, data, world_flags, current_region, neighbours, int(npc_favor[npc_id]), npc_id, GameClock.total_days, season, rng, float(rules.get("tip_chance", 0.0)))
	EventBus.post(Folk.tea_line(data, String(npc.name), _favor_text(npc_id), GameClock.total_days, season, not tip.is_empty()), "progress")
	if not tip.is_empty():
		EventBus.post(Folk.tip_line(data, tip, String(npc.name), GameClock.total_days, Weather.of(data, current_region, GameClock.total_days)), "info")
	EventBus.player_changed.emit()


## FOLK-005: why `npc_id` cannot be asked to come exploring ("" when they can).
func check_companion(npc_id: String) -> String:
	return Folk.check_invite(player, npcs.get(npc_id), int(npc_favor.get(npc_id, 0)), data, current_region, GameClock.total_days)


## FOLK-005: ask a friend to join today's fight (no time passes).
func invite_companion(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var reason := check_companion(npc_id)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	Folk.invite(player, npc_id, GameClock.total_days)
	EventBus.post("%s agrees to come exploring with you today." % npcs[npc_id].name, "progress")
	EventBus.player_changed.emit()


## FOLK-004: why the quarrel `npc_id` is part of cannot be settled now ("" when it can).
func check_quarrel(npc_id: String) -> String:
	return Folk.check_settle(npcs, data, world_flags, current_region, npc_id, GameClock.total_days)


## FOLK-004: the open quarrel `npc_id` is in ({} when none).
func quarrel_of(npc_id: String) -> Dictionary:
	if player == null:
		return {}
	var q := Folk.open_quarrel(world_flags, current_region, GameClock.total_days)
	return q if Folk.quarrel_other(q, npc_id) != "" else {}


## FOLK-004: settle the open quarrel of this region with `choice` (Folk.QUARREL_CHOICES): favor with both, maybe
## alignment and stones. Clears the quarrel. `npc_id` is the villager you came through.
func settle_quarrel(npc_id: String, choice: String) -> Dictionary:
	EventBus.topic = "family"
	if not _can_act():
		return {}
	var reason := check_quarrel(npc_id)
	if reason != "" or not Folk.QUARREL_CHOICES.has(choice):
		EventBus.post(reason if reason != "" else "You cannot settle it that way.", "warning")
		EventBus.player_changed.emit()
		return {}
	var q := Folk.open_quarrel(world_flags, current_region, GameClock.total_days)
	var result := Folk.settle(player, data, q, choice, rng)
	var notes: PackedStringArray = []
	for id: String in result["favor"]:
		var delta := int(result["favor"][id])
		npc_favor[id] = clampi(int(npc_favor.get(id, 0)) + delta, -100, 100)
		if delta != 0:
			notes.append("%s %s" % [npcs[id].name, "%+d" % delta])
	if int(result["alignment"]) != 0:
		Alignment.shift(player, data, int(result["alignment"]))
	if int(result["stones"]) > 0:
		player.add_item("spirit_stone", int(result["stones"]))
		notes.append("+%d spirit stones" % int(result["stones"]))
	world_flags.erase(Folk.quarrel_flag(current_region))
	if bool(result["ok"]):
		Folk.record_mark(data, world_flags, current_region, q, choice, GameClock.total_days)
	var a: String = npcs[q["a"]].name
	var b: String = npcs[q["b"]].name
	var line := ""
	match choice:
		"mediate":
			line = "You hear out both sides and %s." % ("find a settlement they can both live with" if result["ok"] else "only make both of them sulk")
		"side_a":
			line = "You take %s's side against %s." % [a, b]
		"side_b":
			line = "You take %s's side against %s." % [b, a]
		_:
			line = "You offer to keep quiet about the matter, for a price."
	EventBus.post("%s (%s)" % [line, ", ".join(notes)], "progress")
	EventBus.player_changed.emit()
	return result


## WORLD-005: why `npc_id`'s wedding cannot be attended now ("" when it can).
func check_celebration(npc_id: String) -> String:
	if not npcs.has(npc_id):
		return "There is no wedding to attend."
	return Folk.check_attend(world_flags, npc_id, GameClock.total_days)


## WORLD-005: attend the wedding of `npc_id` and their spouse: favor with both, a nudge of alignment, a day.
func attend_celebration(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var reason := check_celebration(npc_id)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var npc: CharacterData = npcs[npc_id]
	var partner_id := ""
	if Folk.celebration_kind(world_flags, npc_id) == Folk.WEDDING:
		for spouse_id in npc.spouses:
			if npcs.has(spouse_id):
				partner_id = String(spouse_id)
				break
	var result := Folk.attend(world_flags, npc_id, partner_id, GameClock.total_days, data)
	var cap := int(data.family.get("acquaintance", {}).get("gift_max_favor", 100))
	var names: Array[String] = []
	for id: String in [npc_id, partner_id]:
		if id == "":
			continue
		var favor := int(npc_favor.get(id, 0))
		npc_favor[id] = favor + clampi(int(result["favor"]), 0, maxi(0, cap - favor))
		names.append(npcs[id].name)
	Alignment.shift(player, data, int(result["alignment"]))
	EventBus.post(String(result["text"]).replace("{names}", " and ".join(names)), "progress")
	_pass_time(int(result["days"]))

## FOLK-002: a friendly villager hands over a small gift when you are greeted (once per cooldown).
## The world calls this once per greeting; `greeting_for` itself only draws from `rng` (FOLK-033 omen talk).
func receive_greeting_gift(npc_id: String) -> void:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null:
		return
	var gift := Folk.gift(player, npc, int(npc_favor.get(npc.id, 0)), GameClock.total_days, data)
	if gift.is_empty():
		return
	player.add_item(String(gift["item"]), int(gift["count"]))
	player.folk_gift_day[npc.id] = GameClock.total_days
	EventBus.post(String(gift["text"]), "progress")


## WORLD-005/006: the celebration a family event in the current region opens: {kind, ids}, kind "" for none.
## A wedding opens for the pair, a birth (full-month feast) for the mother and her spouses, a death
## (funeral) for the dead one's relatives who live here. The player's own family has its own flow.
func _celebration_for(event: Dictionary) -> Dictionary:
	var none := {"kind": "", "ids": []}
	var id := String(event.get("npc_id", ""))
	if not npcs.has(id):
		return none
	var npc: CharacterData = npcs[id]
	if Npcs.region_of(npc, data) != current_region:
		return none
	match String(event.get("kind", "")):
		"marriage":
			return {"kind": Folk.WEDDING, "ids": [id, event["other_id"]]}
		"birth":
			if player.children.has(id) or player.spouses.has(id):
				return none
			var ids: Array = [id]
			for spouse_id in npc.spouses:
				if npcs.has(spouse_id) and npcs[spouse_id].alive and not player.spouses.has(spouse_id):
					ids.append(String(spouse_id))
			return {"kind": "full_month", "ids": ids}
		"death":
			var mourners := Folk.mourners(npcs, data, npc, current_region, player)
			if not mourners.is_empty():
				return {"kind": "funeral", "ids": mourners}
	return none


## Pass a few days chatting with an NPC who has no dialogue file; raises favor
## up to data/family.json acquaintance.chat_max_favor (enough to court).
func chat(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var favor := int(npc_favor.get(npc_id, 0))
	var result := Family.chat(player, npcs.get(npc_id), favor, data)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	var cap := int(data.family.get("acquaintance", {}).get("chat_max_favor", 0))
	var festival := WorldEvents.favor_multiplier(data, world_events, current_region) > 1.0
	var base := NpcClans.scaled_favor(npc_clans, data, npc_id, WorldEvents.scaled_favor(data, world_events, current_region, int(result["favor"])), cap - favor)
	var gain: int = base + Karma.favor_bonus(player, data, npc_id, base, cap - favor - base)
	var before := _rival_attitude()
	npc_favor[npc_id] = favor + gain
	EventBus.post("You pass some time talking with %s. (%s)" % [npcs[npc_id].name, _favor_text(npc_id)] + (" The festival warms the mood." if festival else ""))
	_post_attitude_change(before)
	_greet_renowned(npc_id)
	_friend_scene(npc_id)
	_note_teacher_seen(npc_id)
	_teach_lessons(npc_id)
	var wall_line := Trophies.comment(player, npcs, data, world_flags, current_region, GameClock.total_days)  # WILD-022
	if wall_line != "":
		EventBus.post("%s: %s" % [npcs[npc_id].name, wall_line], "info")
	var remembered := Folk.gift_memory_line(world_flags, npc_id, data, GameClock.total_days, true)  # FOLK-018
	if remembered != "":
		EventBus.post("%s: \"%s\"" % [npcs[npc_id].name, remembered], "info")
	elif _dish_noticed(npc_id):  # COOK-003
		pass
	elif _family_birthday_words(npc_id):  # CAL-009
		pass
	elif _player_birthday_words(npc_id):  # FOLK-027
		pass
	elif not _festival_memory(npc_id):  # FOLK-026
		_festival_words(npc_id)  # FOLK-025 (generated villagers; named ones go through start_dialogue)
	var hint := Family.taste_hint(data, npc_id, npcs[npc_id].name)
	if hint != "" and int(npc_favor[npc_id]) >= Family.taste_hint_favor(data) and not world_flags.has("taste_told_" + npc_id):
		world_flags["taste_told_" + npc_id] = true
		EventBus.post(hint, "info")
	var visit := Letters.take_visit_bonus(npc_id, data, world_flags)
	if visit > 0:
		npc_favor[npc_id] = mini(100, int(npc_favor[npc_id]) + visit)
		EventBus.post("%s is glad you came when invited. (%s)" % [npcs[npc_id].name, _favor_text(npc_id)], "progress")
	if not data.npcs.has(npc_id) and not (player.parents.has(npc_id) or player.children.has(npc_id) or player.spouses.has(npc_id)):
		var neighbours: Array = []
		for route: Dictionary in data.regions.get(current_region, {}).get("routes", []):
			neighbours.append(String(route.get("to", "")))
		var tip := Folk.roll_tip(player, data, world_flags, current_region, neighbours, int(npc_favor[npc_id]), npc_id, GameClock.total_days, Calendar.season_of(GameClock.total_days), rng)
		if not tip.is_empty():
			EventBus.post(Folk.tip_line(data, tip, String(npcs[npc_id].name), GameClock.total_days, Weather.of(data, current_region, GameClock.total_days)), "info")
	_pass_time(result["days"])


## FOLK-035: spend a day helping a named villager with their work for favor (once a week each).
func lend_a_hand(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var npc: CharacterData = npcs.get(npc_id)
	var favor := int(npc_favor.get(npc_id, 0))
	var reason := Folk.lend_check(player, npc, data, world_flags, GameClock.total_days, favor, current_region)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var cap := int(data.family.get("lend_a_hand", {}).get("max_favor", 0))
	var festival := WorldEvents.favor_multiplier(data, world_events, current_region) > 1.0
	var base := NpcClans.scaled_favor(npc_clans, data, npc_id, WorldEvents.scaled_favor(data, world_events, current_region, Folk.lend_gain(player, data, favor)), cap - favor)
	var gain: int = base + Karma.favor_bonus(player, data, npc_id, base, cap - favor - base)
	world_flags["lend_" + npc_id] = GameClock.total_days
	var before := _rival_attitude()
	npc_favor[npc_id] = favor + gain
	var line := "You spend the day with %s, %s. (%s)" % [npc.name, Folk.lend_verb(data, npc_id), _favor_text(npc_id)]
	var yielded := Folk.lend_yield(data, npc_id)
	if not yielded.is_empty() and data.items.has(String(yielded.get("item", ""))):
		player.add_item(String(yielded["item"]), int(yielded.get("count", 1)))
		line += " They send you off with %s." % String(data.items[yielded["item"]].get("name", yielded["item"]))
	EventBus.post(line + (" The festival warms the mood." if festival else ""))
	var thanks: Array = data.npcs.get(npc_id, {}).get("lend_lines", [])  # C-404: a stable pick by day, so the shared rng stream (and every seeded sim) is untouched
	if not thanks.is_empty():
		EventBus.post(String(thanks[hash("%s/%d" % [npc_id, GameClock.total_days]) % thanks.size()]).replace("{player}", player.name))
	_post_attitude_change(before)
	_friend_scene(npc_id)
	_note_teacher_seen(npc_id)
	_teach_lessons(npc_id)
	_start_time_skip()
	_skip_lend = {"npc_id": npc_id, "name": npc.name, "verb": Folk.lend_verb(data, npc_id)}
	_pass_time(int(data.family.get("lend_a_hand", {}).get("days", 1)), "Helping")


## FOLK-037: call on a Friend for tea (once a week, 1 day, favor up to call_on.max_favor). No rng draw.
func call_on(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var npc: CharacterData = npcs.get(npc_id)
	var favor := int(npc_favor.get(npc_id, 0))
	var reason := Folk.call_on_check(player, npc, data, world_flags, GameClock.total_days, favor, current_region)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var rules := Folk.call_on_rules(data)
	var cap := int(rules.get("max_favor", 0))
	var base := NpcClans.scaled_favor(npc_clans, data, npc_id, WorldEvents.scaled_favor(data, world_events, current_region, Folk.call_on_gain(player, data, favor)), cap - favor)
	var gain: int = base + Karma.favor_bonus(player, data, npc_id, base, cap - favor - base)
	world_flags["tea_" + npc_id] = GameClock.total_days
	var before := _rival_attitude()
	npc_favor[npc_id] = favor + gain
	var season := Calendar.season_of(GameClock.total_days)
	EventBus.post(Folk.tea_line(data, String(npc.name), _favor_text(npc_id), GameClock.total_days, season, false), "progress")
	_post_attitude_change(before)
	var call_text := Folk.call_line(data.npcs.get(npc_id, {}), GameClock.total_days, player.name)  # C-406
	if call_text != "":
		EventBus.post(call_text)
	_friend_scene(npc_id)
	_note_teacher_seen(npc_id)
	_teach_lessons(npc_id)
	_start_time_skip()
	_skip_tea = {"npc_id": npc_id, "name": npc.name}
	_pass_time(int(rules.get("days", 1)), "Tea")


## FOLK-054: true while `npc_id` waits at their gate and you hold the item they asked for.
func can_give_aid(npc_id: String) -> bool:
	return player != null and npcs.has(npc_id) and FriendAid.give_block(player, data, npcs[npc_id], GameClock.total_days) == ""


## WU-637: the first greeting after a friend asks for aid opens a card (once per ask); false when nothing opened.
func request_friend_aid_card(npc_id: String) -> bool:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null or not _can_act() or EventBus.friend_aid_card.get_connections().is_empty() \
			or not FriendAid.card_pending(player, data, npc, world_flags, GameClock.total_days):
		return false
	world_flags["friend_aid_card_" + npc_id] = int(player.friend_aid[npc_id].get("day", 0))
	var item_id := String(player.friend_aid[npc_id].get("item", ""))
	EventBus.friend_aid_card.emit(npc_id, npc.name, String(data.items.get(item_id, {}).get("name", item_id)), player.item_count(item_id) > 0)
	return true


## FOLK-054: give a friend the item they asked for; no time passes. Favor now, better breakthrough odds later.
func give_friend_aid(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act() or not npcs.has(npc_id):
		return
	var npc: CharacterData = npcs[npc_id]
	var block := FriendAid.give_block(player, data, npc, GameClock.total_days)
	if block != "":
		EventBus.post(block, "warning")
		return
	var item_name := String(data.items.get(String(player.friend_aid[npc_id]["item"]), {}).get("name", "the item"))
	var gain := FriendAid.give(player, data, npc, GameClock.total_days)
	npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + gain, 0, 100)
	EventBus.post("You give %s the %s. %s bows deeply. (%s)" % [npc.name, item_name, npc.name, _favor_text(npc_id)], "progress")
	EventBus.npc_reaction.emit(npc_id, "happy")
	EventBus.player_changed.emit()


## FOLK-056: delivers thanks gifts that are due (you are in the friend's region, or a week has passed).
func _deliver_friend_thanks() -> void:
	FriendAid.prune_thanks(player, npcs)  # FOLK-058
	for id in FriendAid.thanks_due(player, data, npcs, current_region, GameClock.total_days):
		var npc: CharacterData = npcs[id]
		var got := FriendAid.deliver_thanks(player, data, id)
		if String(got["gift"]) == "":
			continue
		npc_favor[id] = clampi(int(npc_favor.get(id, 0)) + int(got["favor"]), 0, 100)
		var aid_name := String(data.items.get(String(got["aid_item"]), {}).get("name", "help"))
		var gift_name := String(data.items.get(String(got["gift"]), {}).get("name", got["gift"]))
		EventBus.post("%s sends thanks for the %s: %s." % [npc.name, aid_name, gift_name], "people")
		EventBus.friend_thanks.emit(id, npc.name, String(got["gift"]))


## FOLK-055: true when "Invite <name> to the <sect>" should show for `npc_id`.
func can_invite_friend(npc_id: String) -> bool:
	return player != null and npcs.has(npc_id) and FriendInvite.offered(player, data, world_flags, npcs[npc_id], int(npc_favor.get(npc_id, 0)))


## FOLK-055: invite a friend into your sect; no time passes. They move to the sect's home region, or say why not.
func invite_friend_to_sect(npc_id: String) -> void:
	EventBus.topic = "sect"
	if not _can_act() or not can_invite_friend(npc_id):
		return
	var npc: CharacterData = npcs[npc_id]
	var result := FriendInvite.invite(player, data, world_flags, npc, int(npc_favor.get(npc_id, 0)))
	if not result["ok"]:
		EventBus.post(String(result["reason"]), "dialogue")
		return
	npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + int(result["favor"]), 0, 100)
	var sect_name := String(data.sects[String(player.sect["id"])].name)
	var home := Sects.home_region(data, String(player.sect["id"]))
	var where := " and sets out for %s" % String(data.regions.get(home, {}).get("name", home)) if home != "" and home != current_region else ""
	EventBus.post("%s joins the %s as an outer disciple%s. (%s)" % [npc.name, sect_name, where, _favor_text(npc_id)], "progress")
	EventBus.npc_reaction.emit(npc_id, "happy")
	EventBus.player_changed.emit()


## FOLK-050: true while `npc_id`'s own news can still be congratulated.
func can_congratulate(npc_id: String) -> bool:
	return player != null and FolkNews.can_congratulate(player, data, npc_id, GameClock.total_days)


## FOLK-050: congratulate a friend on their own news: no time passes, favor once.
func congratulate(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act() or not npcs.has(npc_id):
		return
	var gain := FolkNews.congratulate(player, data, npc_id, GameClock.total_days)
	if gain <= 0:
		return
	npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + gain, 0, 100)
	EventBus.post("You congratulate %s. %s beams. (%s)" % [npcs[npc_id].name, npcs[npc_id].name, _favor_text(npc_id)], "progress")
	EventBus.npc_reaction.emit(npc_id, "happy")
	EventBus.friend_congratulated.emit(npc_id, String(npcs[npc_id].name), _congrats_reply(npc_id))
	EventBus.player_changed.emit()


## FOLK-059: congratulate a friend who is in another region by letter: no time passes, a little less favor.
func send_congratulations(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act() or not npcs.has(npc_id):
		return
	var npc: CharacterData = npcs[npc_id]
	if Npcs.region_of(npc, data) == current_region:
		EventBus.post("%s is here: congratulate %s in person." % [npc.name, Text.them(npc.gender)], "family")
		return
	var gain := FolkNews.congratulate_by_letter(player, data, npc_id, GameClock.total_days)
	if gain <= 0:
		return
	npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + gain, 0, 100)
	EventBus.post("You send a note of congratulations to %s. (%s)" % [npc.name, _favor_text(npc_id)], "progress", "", false, npc_id)
	var thanks: Array = data.npcs.get(npc_id, {}).get("letter_thanks_lines", [])  # C-435: their reply, stable pick (never rng)
	if not thanks.is_empty():
		var line := String(thanks[absi(("%s|letter_thanks|%d" % [npc_id, GameClock.total_days]).hash()) % thanks.size()])
		EventBus.post("%s: \"%s\"" % [npc.name, line.replace("{player}", player.name)], "progress", "", false, npc_id)
	EventBus.player_changed.emit()


## C-425: the friend's own thanks (stable pick by npc and day, no rng), else the generic sentence.
func _congrats_reply(npc_id: String) -> String:
	var pool: Array = data.npcs.get(npc_id, {}).get("congrats_reply", [])
	if pool.is_empty():
		return "\"Thank you, %s. Your good word means a great deal to me.\"" % player.name
	var line := String(pool[absi(("%s|congrats|%d" % [npc_id, GameClock.total_days]).hash()) % pool.size()])
	return "\"%s\"" % line.replace("{player}", player.name)


## NEWS-002: a renowned player is greeted by name, at most once per NPC per 30 days. Family never.
func _greet_renowned(npc_id: String, opens_dialogue: bool = false) -> void:
	var news := FolkNews.take(player, data, npc_id, npcs)  # FOLK-046: a friend's reaction replaces the greeting, once
	if news == "":
		news = FolkNews.take_own(player, data, npc_id, GameClock.total_days)  # FOLK-050
	if news != "":
		EventBus.post("%s: %s" % [String(npcs[npc_id].name), news], "people")
		if opens_dialogue:
			pending_greeting = news  # WU-612: the dialogue's opening line
		return
	if player.parents.has(npc_id) or player.children.has(npc_id) or player.spouses.has(npc_id):
		return
	var key := "greeted_" + npc_id
	if world_flags.has(key) and GameClock.total_days - int(world_flags[key]) < 30:
		return
	var line := Renown.greeting(player, data, current_region, String(npcs[npc_id].name), GameClock.total_days)
	if line == "":
		return
	world_flags[key] = GameClock.total_days
	EventBus.post(line, "progress")


## Ask a stronger NPC for pointers on one of your techniques (MENTOR-001).
func check_pointers(npc_id: String) -> String:
	return Mentorship.check_pointers(player, npcs.get(npc_id), int(npc_favor.get(npc_id, 0)), data, GameClock.total_days, current_region, world_flags)


func ask_pointers(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var result := Mentorship.give_pointers(player, npcs.get(npc_id), int(npc_favor.get(npc_id, 0)), data, GameClock.total_days)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	var text := Mentorship.pointer_line(data, npcs[npc_id].name, result["tech_name"], GameClock.total_days)
	if result["shared"]:
		text += " You both know this art; the advice cuts deep."
	if int(result["levels_gained"]) > 0:
		text += " %s reaches level %d." % [result["tech_name"], Techniques.level(player, result["tech_id"])]
		_teacher_pride(result["tech_id"], Techniques.level(player, result["tech_id"]) - int(result["levels_gained"]))  # REVIEW: pointers level styles too
	EventBus.post(text, "progress")
	_pass_time(result["days"])


## A friendly spar with an NPC within a realm of you (SPAR-001): no stones lost,
## no injury, practice for your combat techniques; a win earns a little favor.
func check_spar(npc_id: String) -> String:
	return Mentorship.check_spar(player, npcs.get(npc_id), int(npc_favor.get(npc_id, 0)), data, GameClock.total_days, world_flags)


func spar_with(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var reason := check_spar(npc_id)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var npc: CharacterData = npcs[npc_id]
	var style := Mentorship.teacher_bout_style(player, npc_id, data, world_flags)
	var won := fight_enemy(Mentorship.spar_enemy(npc, data, player, world_flags))
	if not _can_act():
		return
	var levels_before: Dictionary = {}
	for tid: String in player.techniques:
		levels_before[tid] = Techniques.level(player, tid)
	var result := Mentorship.after_spar(player, npc, data, won, GameClock.total_days, style)
	var before := _rival_attitude()
	for tid: String in levels_before:
		_teacher_pride(tid, int(levels_before[tid]), false)
	if int(result["favor"]) > 0:
		npc_favor[npc_id] = mini(100, int(npc_favor.get(npc_id, 0)) + int(result["favor"]))
	var opening := "%s accepts your challenge." if npc_id == player.rival else "You spar with %s."
	var text := "%s %s" % [opening % npc.name, "You win the bout." if won else "They win the bout."]
	if style != "":
		var style_name: String = (data.techniques[style] as TechniqueDef).name
		text = "You trade blows with %s until your %s sits right. (+%d days practice)" % [npc.name, style_name, int(Mentorship.teacher_bout_terms(data)["practice_days"])]
		for line in result["levels"]:
			text += " %s." % line
	elif not (result["practiced"] as PackedStringArray).is_empty():
		text += " Your %s grow sharper." % " and ".join(result["practiced"])
	if style == "":
		for line in result["levels"]:
			text += " %s." % line
	var grad_line := ""
	if style != "" and Techniques.is_mastered(player, data, style):
		var grad := _graduate(npc_id, style)
		if grad != "":
			text += " " + grad
			grad_line = grad
	EventBus.post(text, "progress")
	var own_spar := Folk.spar_line(data.npcs.get(npc_id, {}), GameClock.total_days, player.name)  # C-440
	if own_spar != "":
		EventBus.post(own_spar, "progress")
	var spar_terms_days := int(Mentorship.teacher_bout_terms(data)["practice_days"]) if style != "" else int(Mentorship.spar_terms(data)["practice_days"])
	var bout_levels: PackedStringArray = result["levels"]
	EventBus.spar_resolved.emit(Mentorship.spar_result_lines(npc.name, won, result["practiced"], spar_terms_days, int(result["favor"]), bout_levels, grad_line))
	if npc_id == player.rival:
		var key := "rival_bouts_won" if won else "rival_bouts_lost"
		LifeStats.add(player, key)
		world_flags[key] = int(world_flags.get(key, 0)) + 1
		if won and int(world_flags[key]) == 1:
			EventBus.post("You best %s in a bout for the first time." % npc.name, "progress")
	_post_attitude_change(before)
	# The bout itself took a day; the spar rule's `days` is the whole visit.
	_pass_time(maxi(0, int(result["days"]) - 1))
	EventBus.player_changed.emit()


## Give one item to an NPC; favor scales with its price, up to
## data/family.json acquaintance.gift_max_favor.
func give_gift(npc_id: String, item_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var favor := int(npc_favor.get(npc_id, 0))
	var birthday_like := Folk.birthday_like(world_flags, npcs.get(npc_id), data, GameClock.total_days, item_id)  # FOLK-040
	var result := Family.give_gift(player, npcs.get(npc_id), favor, item_id, data, birthday_like, Family.festivals_for(data, world_events, npc_id))
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	var cap := Family.gift_cap(data, birthday_like)
	var festival := WorldEvents.favor_multiplier(data, world_events, current_region) > 1.0
	var taste := int(result["taste"])
	var gain := int(result["favor"])
	var birthday_gift := false
	if taste >= 0:
		gain *= Folk.gift_multiplier(world_flags, npc_id, GameClock.total_days, data, true)
		var cake := Folk.birthday_gift_multiplier(world_flags, npcs[npc_id], data, GameClock.total_days, true)
		gain *= cake
		birthday_gift = cake > 1
		if cake > 1 and taste > 0 and data.npcs.has(npc_id):  # FOLK-022
			var thanks: Array = data.family.get("folk_greetings", {}).get("birthday_thanks", [])
			if not thanks.is_empty():
				var item_label: String = String(data.items[item_id].get("name", item_id)).to_lower()
				EventBus.post(String(thanks[absi(hash(npc_id + str(GameClock.total_days))) % thanks.size()]).replace("{name}", npcs[npc_id].name).replace("{item}", item_label), "progress")
		var base := NpcClans.scaled_favor(npc_clans, data, npc_id, WorldEvents.scaled_favor(data, world_events, current_region, gain), cap - favor)
		gain = base + Karma.favor_bonus(player, data, npc_id, base, cap - favor - base)
		if birthday_gift and taste > 0 and birthday_like:
			gain = maxi(gain, Family.birthday_min_gain(data))  # FOLK-042
		gain = mini(gain + Almanac.gift_favor(today_omen()), maxi(0, cap - favor))  # CAL-010
	var before := _rival_attitude()
	npc_favor[npc_id] = clampi(favor + gain, 0, 100)
	if taste > 0:  # FOLK-050: a liked gift while their news is pending also congratulates
		var news_gain := FolkNews.congratulate(player, data, npc_id, GameClock.total_days)  # clears the news either way
		npc_favor[npc_id] = clampi(int(npc_favor[npc_id]) + mini(news_gain, maxi(0, cap - int(npc_favor[npc_id]))), 0, 100)  # FOLK-051: stays under the gift cap
	if taste >= 0:
		Karma.on_kindness(player, data, npc_id, "gift")
	Folk.record_gift(world_flags, npc_id, item_id, GameClock.total_days, taste)  # FOLK-018
	var item_name: String = data.items[item_id].get("name", item_id)
	var accept_line := "%s accepts your %s. (%s)" % [npcs[npc_id].name, item_name, _favor_text(npc_id)] + (" The festival warms the mood." if festival and taste >= 0 else "")
	if taste > 0:  # LOG-004: one line, not two
		accept_line += " %s is delighted." % npcs[npc_id].name
	EventBus.post(accept_line, "progress" if taste > 0 else "info")
	if taste != 0:
		# FEST-014: a festival-only like is not remembered as a year-round "(liked)" in the gift menu.
		var lasting := Family.gift_taste(data, npc_id, item_id)
		if lasting != 0:
			world_flags["taste_%s_%s" % [npc_id, item_id]] = lasting
		if taste < 0:
			EventBus.post("%s frowns at the %s." % [npcs[npc_id].name, item_name.to_lower()], "warning")
	_post_attitude_change(before)
	EventBus.npc_reaction.emit(npc_id, Folk.gift_reaction(taste, birthday_gift))  # WU-486
	if taste >= 0:
		_clan_deed(npc_id, "gift")  # a disliked gift (taken even at the favor cap) earns no clan kindness
	_pass_time(result["days"])


## Pick the player's gender once, for old saves where it is unknown ("").
func choose_gender(gender: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var reason := Names.check_choose_gender(player, data, gender)
	if reason != "":
		EventBus.post(reason, "warning")
		return
	player.gender = gender
	EventBus.post("You are %s." % gender, "info")
	EventBus.player_changed.emit()


## Propose marriage to an NPC, offering spousal `rank` (data/family.json).
func propose(npc_id: String, rank: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var result := Family.propose(player, npcs.get(npc_id), int(npc_favor.get(npc_id, 0)), rank, data, npcs)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	EventBus.post("%s accepts your proposal and becomes your %s." % [npcs[npc_id].name, Family.rank_name(data, player.gender, rank).to_lower()], "progress")
	FolkNews.queue(player, data, npc_favor, "wedding")  # FOLK-047
	_pass_time(result["days"])


## Commit a hostile act (data/karma.json: humiliate, rob, kill) against an NPC.
## Acts with "fight" make you beat them first. The victim and their kin hold a grudge.
func hostile_act(npc_id: String, act_id: String) -> void:
	EventBus.topic = "combat"
	if not _can_act():
		return
	var npc: CharacterData = npcs.get(npc_id)
	var reason := Karma.check_act(player, npc, act_id, data)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var act := Karma.act(data, act_id)
	var won := true
	if bool(act.get("fight", false)):
		EventBus.post("You turn on %s." % npc.name, "danger")
		won = fight_enemy(Karma.npc_enemy(npc, data, player))
		if not _can_act():
			return
	var before := _rival_attitude()
	var result := Karma.commit(player, npc, act_id, won, npcs, data, rng)
	npc_favor[npc_id] = int(npc_favor.get(npc_id, 0)) + int(result["favor"])
	var notes: PackedStringArray = result["notes"]
	var suffix := " (%s)" % ", ".join(notes) if not notes.is_empty() else ""
	if not won:
		EventBus.post("%s drives you off.%s" % [npc.name, suffix], "warning")
	else:
		EventBus.post(Karma.act_sentence(npc, act_id, result, data) + suffix, "danger" if not npc.alive else "warning")
	_post_attitude_change(before)
	_clan_deed(npc_id, act_id)
	_pass_time(result["days"])


## FAM-009b: a deed toward an NPC clan member (a karma act or a kindness)
## shifts the clan's relation to the player; a blood feud sets its members
## hunting the player.
func _clan_deed(npc_id: String, deed: String) -> void:
	var result := NpcClans.on_deed(npc_clans, npcs, data, player, npc_id, deed)
	if result.is_empty():
		return
	var clan_name: String = (npc_clans[result["clan_id"]] as ClanData).name
	var change := int(result["change"])
	var standing := NpcClans.standing_name(data, int(result["value"]))
	if change < 0:
		EventBus.post("The %s will remember this. (Relations %+d: %s)" % [clan_name, change, standing], "karma")
	elif change > 0 and result["standing_changed"]:
		EventBus.post("Your kindness to its members warms the %s toward you. (Now %s)" % [clan_name, standing], "karma")
	if int(result["feud"]) > 0:
		EventBus.post("The %s swears a blood feud against you! Its members will hunt you." % clan_name, "danger")


## Posts "Your path has shifted" once when the alignment tier differs from the
## last one announced (the first call only remembers the tier).
var _announced_tier: String = ""

func _announce_tier() -> void:
	if player == null:
		return
	var tier := Alignment.tier_name(player.alignment, data)
	if _announced_tier != "" and tier != _announced_tier:
		EventBus.post("Your path has shifted: you are now %s." % tier, "karma")
	_announced_tier = tier


## Pay spirit stones to clear an NPC's grudge against you (Karma.amends_cost).
func make_amends(npc_id: String) -> void:
	EventBus.topic = "combat"
	if not _can_act():
		return
	var result := Karma.make_amends(player, npcs.get(npc_id), data)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
	else:
		EventBus.post("You offer %s %d spirit stones and an apology. The grudge is settled." % [npcs[npc_id].name, result["cost"]], "progress")
	EventBus.player_changed.emit()


## WU-635: the entry point of the "Meditate with" menu row: a staged card first when the HUD is listening.
func request_friend_meditation(npc_id: String, location_density: float = 1.0) -> void:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null or not _can_act() or EventBus.friend_meditation_requested.get_connections().is_empty() \
			or Folk.meditation_block(player, data, npc, int(npc_favor.get(npc_id, 0)), world_flags, current_region, GameClock.total_days) != "":
		meditate_with_friend(npc_id, location_density)
		return
	EventBus.friend_meditation_requested.emit(npc_id, npc.name, location_density)


## FOLK-052: sit beside a friend at a meditation spot (family.json friend_meditation; see Folk.meditation_block).
func meditate_with_friend(npc_id: String, location_density: float = 1.0) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null:
		return
	var reason := Folk.meditation_block(player, data, npc, int(npc_favor.get(npc_id, 0)), world_flags, current_region, GameClock.total_days)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var rules := Folk.meditation_rules(data)
	world_flags["friend_med_" + npc_id] = GameClock.total_days
	npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + int(rules.get("favor", 2)), 0, 100)
	EventBus.post("You and %s sit together in quiet cultivation. (%s)" % [npc.name, _favor_text(npc_id)])
	EventBus.npc_reaction.emit(npc_id, "happy")
	cultivate(int(rules.get("days", 7)), location_density * float(rules.get("qi_mult", 1.1)), "Meditating with %s" % npc.name)


## Cultivate together with a spouse who is in the current region: both gain
## qi with the dual cultivation bonus (data/family.json) and favor rises.
func dual_cultivate(spouse_id: String, days: int, location_density: float = 1.0) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var spouse: CharacterData = npcs.get(spouse_id)
	if spouse != null and spouse.alive and Npcs.region_of(spouse, data) != current_region:
		EventBus.post("%s is not here." % spouse.name, "warning")
		EventBus.player_changed.emit()
		return
	var density := _cultivation_density(location_density, days)
	_start_time_skip()
	var result := Family.dual_cultivate(player, spouse, data, days, density)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	player.last_meditated_day = GameClock.total_days + days
	npc_favor[spouse_id] = Family.add_spouse_favor(data, int(npc_favor.get(spouse_id, 0)), result["favor"])
	EventBus.post("You and %s cultivate together for %s. You gather %d qi; %s %s %d." % [spouse.name, Calendar.format_duration(days), int(result["qi_gained"]), Text.they(spouse.gender), Text.third("gather", "gathers", spouse.gender), int(result["spouse_qi"])])
	if result["stages_gained"] > 0:
		EventBus.post("Your cultivation rises to %s!" % Cultivation.realm_label(player, data), "progress")
	if result["spouse_stages"] > 0:
		EventBus.post("%s rises to %s." % [spouse.name, Cultivation.realm_label(spouse, data)], "progress")
	if result["at_bottleneck"]:
		EventBus.post("You have reached a bottleneck. Attempt a breakthrough to advance.", "warning")
	_pass_time(days, "Cultivating with %s" % spouse.name)


## Spend time with a spouse in the current region trying for a child
## (data/family.json "children"). On conception the carrier's pregnancy begins;
## the birth happens as time passes (see _advance_pregnancies).
func try_for_child(spouse_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var spouse: CharacterData = npcs.get(spouse_id)
	if spouse != null and spouse.alive and Npcs.region_of(spouse, data) != current_region:
		EventBus.post("%s is not here." % spouse.name, "warning")
		EventBus.player_changed.emit()
		return
	var result := Children.try_conceive(player, spouse, data, rng)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	if result["conceived"]:
		var carrier := "You are" if Children.is_pregnant(player) else spouse.name + " is"
		EventBus.post("Heaven smiles on your union: %s with child!" % carrier, "progress")
	else:
		EventBus.post("You and %s spend %s together, but no child is conceived yet." % [spouse.name, Calendar.format_duration(result["days"])])
	_pass_time(result["days"])


## Found the player's clan (data/family.json "clan"): the player becomes its
## Patriarch/Matriarch and their spouses and descendants join.
func found_clan() -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var result := Clans.found(player, clan, npcs, data, GameClock.total_days)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	clan = result["clan"]
	EventBus.post("You found the %s and become its %s. %d members gather under your banner." % [clan.name, Clans.rank_name(data, Clans.head_rank(data), player.gender), clan.members.size()], "progress")
	if clan.seat != "":
		EventBus.post("%s becomes the seat of the %s." % [Clans.seat_name(clan, data), clan.name])
	_pass_time(result["days"])


## Recruit an NPC in the current region as a clan retainer.
func recruit_to_clan(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var npc: CharacterData = npcs.get(npc_id)
	if npc != null and npc.alive and Npcs.region_of(npc, data) != current_region:
		EventBus.post("%s is not here." % npc.name, "warning")
		EventBus.player_changed.emit()
		return
	var result := Clans.recruit(player, clan, npc, int(npc_favor.get(npc_id, 0)), data)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	EventBus.post("%s swears allegiance to the %s." % [npc.name, clan.name], "progress")
	_pass_time(result["days"])


## Give a clan member a rank (data/family.json clan.ranks). Takes no time.
func set_clan_rank(member_id: String, rank_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var member: CharacterData = npcs.get(member_id)
	var result := Clans.promote(clan, member, rank_id, data)
	if result["ok"]:
		EventBus.post("%s is now %s of the %s." % [member.name, Text.a(Clans.rank_name(data, rank_id, member.gender)), clan.name], "progress")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Start building (or upgrading) a clan estate building (data/clan_buildings.json),
## paid from the clan treasury. The builders work while the world moves on;
## giving the order takes no time.
func build_clan_building(building_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var result := ClanEstate.start_build(player, clan, building_id, data)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
	else:
		var what := ClanEstate.building_name(data, building_id)
		if int(result["level"]) > 1:
			what += " (level %d)" % int(result["level"])
		EventBus.post("The %s spends %d spirit stones to raise the %s. It will take %s." % [clan.name, result["cost"], what, Calendar.format_duration(result["days"])], "progress")
	EventBus.player_changed.emit()


## Clan estate over `days` days / `months` month boundaries: construction
## progress, then monthly income, reputation and herb harvests.
func _advance_estate(days: int, months: int) -> void:
	var built := ClanEstate.advance_construction(clan, days)
	if not built.is_empty():
		EventBus.post("The %s's %s is complete (level %d)." % [clan.name, ClanEstate.building_name(data, built["building"]), built["level"]], "progress")
	var yields := ClanEstate.apply_months(clan, player, data, months)
	var herbs: Dictionary = yields["herbs"]
	if not herbs.is_empty():
		var parts: PackedStringArray = []
		for item_id in herbs:
			parts.append("%d %s" % [herbs[item_id], Items.item_plural(data, item_id, herbs[item_id])])
		EventBus.post("Your clan's spirit fields send you %s." % ", ".join(parts))


## Spend time at the Family Home in the current region (FAM-011): the family
## living here grows fonder of the player.
func visit_family_home() -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var result := FamilyHome.visit(player, npcs, npc_favor, data, current_region)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	var names: PackedStringArray = []
	for id in result["gains"]:
		names.append(npcs[id].name)
	EventBus.post("You spend %s at home with %s. The house is warm with laughter." % [Calendar.format_duration(result["days"]), Text.join_and(names)], "progress")
	_pass_time(result["days"], "At home with your family")


## Bring the player's spouses and minor children to live at the Family Home in
## the current region (FAM-011).
func move_household_here() -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var result := FamilyHome.move_household(player, npcs, data, current_region)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	var names: PackedStringArray = []
	for id in result["moved"]:
		names.append(npcs[id].name)
	EventBus.post("%s %s to the family home in %s." % [Text.join_and(names), "moves" if names.size() == 1 else "move", Exploration.region_name(data, current_region)], "progress")
	_pass_time(result["days"])


## Send one of the player's children to a sect as a disciple (FAM-009c).
func send_child_to_sect(child_id: String, sect_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var child: CharacterData = npcs.get(child_id)
	var result := Sects.send_child(player, child, data, sect_id, npcs)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	Children.record_sect_join(world_flags, child, GameClock.total_days)  # SIM-340
	if player.children.has(child_id):
		EventBus.post("You escort %s to the %s. %s is now %s." % [child.name, (data.sects[sect_id] as SectDef).name, child.name, Sects.member_text(child, data)], "progress")
	else:  # SIM-357
		EventBus.post("Your grandchild %s joins the %s. %s is now %s." % [child.name, (data.sects[sect_id] as SectDef).name, child.name, Sects.member_text(child, data)], "progress")
	_pass_time(result["days"])


## SIM-342: arrange a match between one of your grown children and a candidate.
func arrange_child_match(child_id: String, npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var child: CharacterData = npcs.get(child_id)
	var candidate: CharacterData = npcs.get(npc_id)
	var result := Family.arrange_child_match(player, child, candidate, int(npc_favor.get(child_id, 0)), player.item_count("spirit_stone"), npcs, data, npc_favor)
	if not result["ok"]:
		EventBus.post(result["reason"], "info")
		EventBus.player_changed.emit()
		return
	player.add_item("spirit_stone", -int(result["stones"]))
	if not npc_favor.has(npc_id):
		npc_favor[npc_id] = 10
	var line := "%s and %s are wed. The betrothal gift cost %d spirit stones." % [child.name, candidate.name, int(result["stones"])]
	EventBus.post(line, "family")
	Children.note_milestone(world_flags, "%s married %s." % [child.name, candidate.name], GameClock.total_days)
	for event in NpcClans.sync_alliances(npc_clans, npcs, data, player, clan, Children.descendants(player, npcs)):  # SIM-347
		EventBus.post(event["text"], "progress" if event["ally"] == NpcClans.PLAYER else "info", "family")
	EventBus.player_changed.emit()
	_pass_time(int(result["days"]))


## SIM-347: "<Clan>, <standing>" for a match candidate in an NPC clan, else "".
func child_match_note(npc_id: String) -> String:
	return Family.match_candidate_note(npc_id, npc_clans, data)


## SIM-342: "Your grandchild X is born to A and B." for a birth in the player's line; "" if not a grandchild.
func _grandchild_line(mother: CharacterData, baby: CharacterData) -> String:
	if baby == null:
		return ""
	var kin := "Your grandchild"  # SIM-349: a baby of a grandchild's couple is a great-grandchild
	for pid in baby.parents:
		if Family.grandparent_generation(player, pid, npcs) == 2:
			kin = "Your great-grandchild"
	var other := ""
	for sid in baby.parents:
		if sid != mother.id and npcs.has(sid):
			other = (npcs[sid] as CharacterData).name
	if other == "":
		return "%s %s is born to %s." % [kin, baby.name, mother.name]
	return "%s %s is born to %s and %s." % [kin, baby.name, mother.name, other]


## Call one of the player's children home from their sect. Takes no time.
func recall_child_from_sect(child_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var child: CharacterData = npcs.get(child_id)
	if child == null or not (player.children.has(child_id) or Children.is_grandchild(player, child_id, npcs)) or child.is_rogue():
		EventBus.post("They are not in a sect.", "warning")
		EventBus.player_changed.emit()
		return
	var sect_name := (data.sects[child.sect["id"]] as SectDef).name if data.sects.has(String(child.sect["id"])) else "sect"
	Sects.leave(child)
	EventBus.post("%s leaves the %s and returns home." % [child.name, sect_name])
	EventBus.player_changed.emit()


## Name one of the player's descendants in the clan as its heir (Young
## Master/Mistress). Takes no time.
func designate_heir(person_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var person: CharacterData = npcs.get(person_id)
	var result := Clans.designate_heir(player, clan, person, npcs)
	if result["ok"]:
		EventBus.post("You name %s heir of the %s, its %s." % [person.name, clan.name, Clans.heir_title(data, person.gender)], "progress")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Move spirit stones into the clan treasury. Takes no time.
func deposit_to_clan(amount: int) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var result := Clans.deposit(player, clan, amount)
	if result["ok"]:
		EventBus.post("You deposit %d spirit stones. The %s treasury holds %d." % [amount, clan.name, clan.treasury])
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Adopt an orphaned child NPC in the current region (data/family.json "adoption").
func adopt(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var child: CharacterData = npcs.get(npc_id)
	if child != null and child.alive and Npcs.region_of(child, data) != current_region:
		EventBus.post("%s is not here." % child.name, "warning")
		EventBus.player_changed.emit()
		return
	var result := Adoption.adopt(player, child, npcs, data)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	_welcome_adopted(child, result)


## Adopt a foundling from an orphanage or temple in the current region, for a
## donation (Adoption.foundling_donation).
func adopt_foundling() -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var result := Adoption.adopt_foundling(player, npcs, data, rng, current_region)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	EventBus.post("You donate %d spirit stones to the caretakers." % result["donation"])
	_welcome_adopted(result["child"], result)


func _welcome_adopted(child: CharacterData, result: Dictionary) -> void:
	npc_favor[child.id] = maxi(int(npc_favor.get(child.id, 0)), int(result["favor"]))
	EventBus.post("You take in %s, a %d-year-old %s with %s, as your own." % [child.name, child.age_years(), "boy" if child.gender == "male" else "girl", SpiritualRoots.describe(child.spiritual_roots, data)], "progress")
	_pass_time(result["days"])


## Give one of your children a monthly training assignment (data/family.json
## "training"), paid in spirit stones each month. Takes no time.
func assign_training(child_id: String, assignment_id: String, profession: String = "") -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var child: CharacterData = npcs.get(child_id)
	var result := Training.assign(player, child, assignment_id, profession, data, npcs)
	if result["ok"]:
		var what := Training.assignment_name(data, assignment_id)
		if profession != "" and child.training.has("profession"):
			what += " (%s)" % data.professions[profession].name
		EventBus.post("%s will train: %s, %d spirit stones a month." % [child.name, what, Training.monthly_cost(data, assignment_id)])
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Stop paying for a child's training. Takes no time.
func clear_training(child_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var child: CharacterData = npcs.get(child_id)
	var reason := Training.check_child(player, child, npcs)
	if reason != "":
		EventBus.post(reason, "warning")
	elif Training.current(child) != "":
		Training.clear(child)
		EventBus.post("%s's training is stopped." % child.name)
	EventBus.player_changed.emit()


## Teach a child in the current region a technique you know.
func teach_technique(child_id: String, tech_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var child: CharacterData = npcs.get(child_id)
	if not _child_is_here(child):
		return
	var result := Training.teach(player, child, tech_id, data, npcs)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	EventBus.post("You teach %s the %s." % [child.name, data.techniques[tech_id].name], "progress")
	_pass_time(result["days"])


## Give a child in the current region a pill (any usable item) to take at once. Takes no time.
func give_to_child(child_id: String, item_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var child: CharacterData = npcs.get(child_id)
	if not _child_is_here(child):
		return
	var result := Training.give(player, child, item_id, data, world_flags, npcs)
	if result["ok"]:
		EventBus.post("%s takes the %s. (%s)" % [child.name, data.items[item_id]["name"], ", ".join(result["notes"])], "progress")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


func learn_technique(tech_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def != null and def.manual_item != "" and player.item_count(def.manual_item) > 0:
		use_item(def.manual_item)
		return
	EventBus.post("You have no manual for that technique.", "warning")


## LOG-004: the last foldable summary line (text, day, posted_count after it); not saved.
var _fold_prev: Dictionary = {}


## Posts a practice/cultivate summary, or folds it into the previous one when nothing else was posted since (LogFold).
func _post_foldable(days: int, text: String) -> void:
	var today := GameClock.total_days
	if not _fold_prev.is_empty():
		var idx := EventBus.last_non_dawn_index()  # LOG-005: dawn lines in between do not break the fold
		if idx >= 0 and String(EventBus.history[idx]["text"]) == String(_fold_prev["text"]):
			var merged := LogFold.fold(String(_fold_prev["text"]), int(_fold_prev["day"]), text, today)
			if merged != "":
				if idx == EventBus.history.size() - 1:
					EventBus.replace_last(merged)
				else:
					EventBus.fold_row(idx, merged)
				_fold_prev = {"text": merged, "day": today + days}
				return
	EventBus.post(text)
	_fold_prev = {"text": text, "day": today + days}  # the day this action ends


## LOG-009: posts the folded practice line once the calendar month has turned.
func _flush_practice_month() -> void:
	if _practice_days.is_empty() or GameClock.total_days / Calendar.DAYS_PER_MONTH <= _practice_month:
		return
	var levels: Dictionary = {}  # SIM-218: the level clause rides on the monthly line
	for tid: String in data.techniques:
		var tdef: TechniqueDef = data.techniques[tid]
		if _practice_days.has(tdef.name) and Techniques.knows(player, tid):
			var mastered := Techniques.is_mastered(player, data, tid)
			levels[tdef.name] = {"level": Techniques.level(player, tid), "days_to_next": 0 if mastered else Techniques.days_to_next(player, data, tid)}
	EventBus.post(LogFold.practice_month_line(_practice_days, levels))
	_practice_days = {}
	_practice_month = -1


## TEACH-003: villagers who taught `tech_id` take pride when it rises above `old_level` (monthly cap, remark on the next talk).
func _teacher_pride(tech_id: String, old_level: int, post_graduation: bool = true) -> void:
	var new_level := Techniques.level(player, tech_id)
	if new_level <= old_level:
		return
	var mastered := Techniques.is_mastered(player, data, tech_id)
	var terms := Mentorship.teacher_pride_terms(data)
	for npc_id: String in data.npcs:
		var npc: CharacterData = npcs.get(npc_id)
		if npc == null or not npc.alive:
			continue
		if not Mentorship.pride_applies(world_flags, npc_id, tech_id):
			continue
		var gain := Mentorship.teacher_pride(player, data, npc_id, tech_id, old_level, new_level)
		if gain <= 0 and not Mentorship.taught_styles(npc_id, data).has(tech_id):
			continue
		if mastered and post_graduation:
			var grad := _graduate(npc_id, tech_id)
			if grad != "":
				EventBus.post(grad, "progress")
		var key := Mentorship.pride_month_key(npc_id, GameClock.total_days)
		var used := int(world_flags.get(key, 0))
		var grant := clampi(mini(gain, int(terms["max_per_month"]) - used), 0, 100)
		if grant > 0:
			world_flags[key] = used + grant
			npc_favor[npc_id] = mini(100, int(npc_favor.get(npc_id, 0)) + grant)
		world_flags[Mentorship.pride_note_key(npc_id)] = tech_id


## TEACH-004: a teacher learns you mastered what they taught (once): flag, favor gift and the line; "" if already done.
func _graduate(npc_id: String, tech_id: String) -> String:
	var flag := Mentorship.graduation_flag(npc_id, tech_id)
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null or not npc.alive or world_flags.get(flag, false) or not Mentorship.pride_applies(world_flags, npc_id, tech_id):
		return ""
	if not Mentorship.taught_styles(npc_id, data).has(tech_id):
		return ""
	world_flags[flag] = true
	npc_favor[npc_id] = mini(100, int(npc_favor.get(npc_id, 0)) + int(Mentorship.teacher_bout_terms(data)["graduation_favor"]))
	var tech_name: String = (data.techniques[tech_id] as TechniqueDef).name
	return "Word reaches %s that you have mastered %s. %s" % [npc.name, tech_name, Mentorship.graduation_line(data, npc_id, npc.name, tech_name, npc.gender)]


## TEACH-004: remember who taught each style learned from a villager just now (`known_before` = styles known before).
func _note_taught_by(npc_id: String, known_before: Array) -> void:
	if npc_id == "" or player == null:
		return
	for tid: String in player.techniques:
		if not known_before.has(tid) and Mentorship.taught_styles(npc_id, data).has(tid):
			world_flags[Mentorship.taught_by_key(tid)] = npc_id


## TEACH-003: the teacher remarks once on a style level you gained since you last talked.
func _teacher_remarks(npc_id: String) -> void:
	var key := Mentorship.pride_note_key(npc_id)
	if not world_flags.has(key):
		return
	var tech_id := String(world_flags[key])
	world_flags.erase(key)
	if player == null or not data.techniques.has(tech_id) or not Techniques.knows(player, tech_id):
		return
	EventBus.post(Mentorship.pride_line(npcs[npc_id].name, (data.techniques[tech_id] as TechniqueDef).name, Techniques.level(player, tech_id)), "progress")


func practice_technique(tech_id: String, days: int) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	_start_time_skip()
	var old_level := Techniques.level(player, tech_id)
	var result := Techniques.practice(player, data, tech_id, days, Almanac.practice_mult(today_omen()))
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		return
	_teacher_pride(tech_id, old_level)
	var def: TechniqueDef = data.techniques[tech_id]
	if result["levels_gained"] > 0:  # LOG-009: a new mastery tier keeps its own line
		_post_foldable(days, "You practice the %s for %s." % [def.name, Calendar.format_duration(days)])
	else:
		if _practice_month < 0:
			_practice_month = GameClock.total_days / Calendar.DAYS_PER_MONTH
		_practice_days[def.name] = int(_practice_days.get(def.name, 0)) + days
	if result["levels_gained"] > 0:
		var mastered := " (mastered)" if Techniques.is_mastered(player, data, tech_id) else ""
		EventBus.post("Your %s reaches level %d%s!" % [def.name, Techniques.level(player, tech_id), mastered], "progress")
		var new_level := Techniques.level(player, tech_id)
		EventBus.technique_leveled.emit(tech_id, new_level, Techniques.describe_bonuses_at(player, data, tech_id, old_level), Techniques.describe_bonuses_at(player, data, tech_id, new_level))
	# SIM-218: the per-session level line is folded into the monthly practice line; a level-up keeps its own line above.
	var insights := Dao.on_practice(player, data, tech_id, days, rng)
	for insight_id in insights:
		EventBus.post("Practicing the %s, you comprehend the %s more deeply (level %d)!" % [def.name, Dao.def_of(data, insight_id)["name"], Dao.level(player, insight_id)], "progress")
	_pass_time(days, "Practicing the %s" % def.name)


## Contemplate a Dao insight you have already glimpsed, in seclusion, for `days`.
func contemplate_dao(insight_id: String, days: int) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	_start_time_skip()
	var result := Dao.contemplate(player, data, insight_id, days, rng, Weather.mean_dao_mult(data, current_region, insight_id, GameClock.total_days, days))
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		return
	var insight := Dao.def_of(data, insight_id)
	EventBus.post("You sit in seclusion for %s, contemplating the %s." % [Calendar.format_duration(days), insight["name"]])
	if result["levels"] > 0:
		EventBus.post("Enlightenment! Your %s reaches level %d." % [insight["name"], Dao.level(player, insight_id)], "progress")
	_pass_time(days, "Contemplating the %s" % insight["name"])


## Temper your body to its next stage (BodyTempering): consumes the stage's
## items and days, and may injure you.
func temper_body() -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := BodyTempering.temper(player, data, rng)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	EventBus.post("You spend %s tempering your body. You attain %s! (%s)" % [Calendar.format_duration(result["days"]), result["name"], BodyTempering.describe_bonuses(player, data)], "progress")
	if result["injury"] != "":
		EventBus.post("The tempering leaves you with %s." % Injuries.injury_name(data, result["injury"]), "danger")
		EventBus.post(Guidance.injury_news(player, data, result["injury"], current_region, world_flags), "danger")
	_pass_time(result["days"])


## Make a known cultivation method your main method. Re-circulating your qi takes
## techniques.json method_switch_days.
func set_main_method(tech_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := Techniques.set_main_method(player, data, tech_id)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		return
	var def: TechniqueDef = data.techniques[tech_id]
	EventBus.post("You spend %s re-circulating your qi along the paths of the %s: %s." % [Calendar.format_duration(result["days"]), def.name, Techniques.describe_method(player, data, tech_id)], "progress")
	if result["days"] > 0:
		_pass_time(result["days"])
	else:
		EventBus.player_changed.emit()


## SIM-396: pick the standing fight tactic. No time passes; unknown ids are refused.
func set_combat_tactic(id: String) -> bool:
	if not data.combat_tactics.has(id):
		return false
	player.combat_tactic = id
	var t: Dictionary = data.combat_tactics[id]
	EventBus.post("Tactic: %s. %s" % [t.get("name", id), t.get("blurb", "")], "info")
	EventBus.player_changed.emit()
	return true


## Activate a secret art: burn its lifespan cost for a temporary combat buff. Takes no time.
func activate_technique(tech_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := Techniques.activate(player, data, tech_id)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		return
	var def: TechniqueDef = data.techniques[tech_id]
	var cost := " Your life burns: -%d years of lifespan." % result["years"] if result["years"] > 0 else ""
	EventBus.post("You ignite the %s for %s!%s" % [def.name, Calendar.format_duration(result["days"]), cost], "danger")
	EventBus.player_changed.emit()


## Treat one of your own injuries with your Doctor skill.
func treat_own_injury(injury_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := Medicine.treat_self(player, data, injury_id)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		return
	var injury_name := Injuries.injury_name(data, injury_id)
	if result["healed"]:
		EventBus.post("You treat your %s. It is fully healed." % injury_name, "progress")
	else:
		EventBus.post("You treat your %s: %d days of healing. (%s left)" % [injury_name, result["days_healed"], Calendar.format_duration(player.injuries[injury_id])])
	if result["ranks_gained"] > 0:
		_post_rank_up(Medicine.DOCTOR, int(result["ranks_gained"]))
	_pass_time(result["days"])


## Pay a clinic to heal an injury fully.
func visit_clinic(injury_id: String) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var result := Medicine.visit_clinic(player, data, injury_id)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	EventBus.post("The doctor heals your %s for %d spirit stones." % [Injuries.injury_name(data, injury_id), result["cost"]], "progress")
	_pass_time(result["days"])


## Treat an injured NPC's worst injury: Doctor xp, alignment and their favor.
func treat_npc(npc_id: String) -> void:
	EventBus.topic = "family"
	if not _can_act():
		return
	var patient: CharacterData = npcs.get(npc_id)
	var result := Medicine.treat_npc(player, patient, data)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	var treated := NpcClans.scaled_favor(npc_clans, data, npc_id, int(result["favor"]), int(result["favor"]))
	var before := _rival_attitude()
	npc_favor[npc_id] = int(npc_favor.get(npc_id, 0)) + treated
	_post_attitude_change(before)
	var injury_name := Injuries.injury_name(data, result["injury"])
	var outcome := "it is fully healed" if result["healed"] else "%s left" % Calendar.format_duration(patient.injuries[result["injury"]])
	var owed := Karma.on_kindness(player, data, npc_id, "treat_npc")
	var debt := ", %s %s you" % [Text.they(patient.gender), Text.third("owe", "owes", patient.gender)] if owed > 0 else ""
	var gains: Array[String] = []  # QA-316: no "+0 favor" / "alignment +0" in the line
	if treated != 0:
		gains.append("%+d favor" % treated)
	if int(result["alignment"]) != 0:
		gains.append("alignment %+d" % int(result["alignment"]))
	gains.append("now %s%s" % [Alignment.tier_name(player.alignment, data), debt])
	EventBus.post("You treat %s's %s: %s. (%s)" % [patient.name, injury_name, outcome, ", ".join(gains)], "karma")
	_clan_deed(npc_id, "treat_npc")
	if result["ranks_gained"] > 0:
		_post_rank_up(Medicine.DOCTOR, int(result["ranks_gained"]))
	_pass_time(result["days"])


## Work as a doctor: treat village patients for income, Doctor xp and alignment.
func treat_patients(days: int) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	_start_time_skip()
	var result := Medicine.treat_patients(player, data, days)
	EventBus.post("You treat patients for %s: +%d xp, +%d spirit stones, alignment %+d, now %s." % [Calendar.format_duration(days), int(result["xp"]), result["income"], result["alignment"], Alignment.tier_name(player.alignment, data)], "karma")
	if result["ranks_gained"] > 0:
		_post_rank_up(Medicine.DOCTOR, int(result["ranks_gained"]))
	_gain_renown("patients")
	_pass_time(days, "Treating patients")


## Crafting messages per profession (GameState.refine).
const CRAFT_FLAVOR := {
	"alchemist": {"verb": "refine", "great": "Pill fragrance fills the room!", "fail": "The cauldron cracks and your herbs turn to ash."},
	"blacksmith": {"verb": "forge", "great": "The blade sings as it leaves the forge!", "fail": "The metal cracks under the hammer and the ore is ruined."},
	"talisman_master": {"verb": "inscribe", "great": "The runes blaze with golden light!", "fail": "Your brush slips; the talisman flares and burns to ash."},
	"array_master": {"verb": "refine", "great": "The array flags hum in perfect resonance!", "fail": "A rune line breaks and the array materials crumble to dust."},
	"beast_tamer": {"verb": "mix", "great": "The feed smells so rich that every beast in the street turns its head!", "fail": "The mixture curdles into a reeking mess no beast will touch."},
}


## Refine one batch of a recipe from data/recipes.json. Failure burns the ingredients.
func refine(recipe_id: String) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var prof_id: String = data.recipes[recipe_id]["profession"]
	var had_profession := player.professions.has(prof_id)
	var result := Alchemy.refine(player, data, recipe_id, rng)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	var recipe_name: String = data.recipes[recipe_id].get("name", recipe_id)
	if result["success"]:
		LifeStats.add(player, "items_crafted", int(result["count"]))
	var flavor: Dictionary = CRAFT_FLAVOR.get(prof_id, CRAFT_FLAVOR["alchemist"])
	if result["great"]:
		EventBus.post("%s A great success: %s yields +%d %s, +%d xp." % [flavor["great"], recipe_name, result["count"], Items.item_plural(data, String(result["item"]), int(result["count"])), int(result["xp"])], "progress")
	elif result["success"]:
		EventBus.post("You %s %s: +%d %s, +%d xp." % [flavor["verb"], recipe_name, result["count"], Items.item_plural(data, String(result["item"]), int(result["count"])), int(result["xp"])], "progress")
	else:
		EventBus.post("%s %s failed (+%d xp)." % [flavor["fail"], recipe_name, int(result["xp"])], "warning")
	if result["ranks_gained"] > 0:
		_post_rank_up(prof_id, int(result["ranks_gained"]))
	if not player.is_rogue():
		var contribution := int(result["xp"] / (1.0 if Sects.is_favored_profession(player, data, prof_id) else 2.0))
		if Sects.add_contribution(player, data, contribution):
			_post_promotion()
	if not had_profession and player.professions.has(prof_id):
		_commissions_month(prof_id)
	_pass_time(result["days"])


## Craft `times` batches in a row, stopping when one is no longer possible
## (missing ingredients, rank) or the character dies.
func refine_batch(recipe_id: String, times: int) -> void:
	EventBus.topic = "trade"
	for i in times:
		if not _can_act() or Alchemy.check(player, data, recipe_id) != "":
			break
		refine(recipe_id)


## Take a sect mission (data/sect_missions.json): beat its enemy if it has
## one (losing fails the mission), then hand in items, earn contribution and
## rewards, and spend the mission's days.
func take_mission(mission_id: String) -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var reason := Sects.check_mission(player, data, mission_id, world_flags, current_region)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var mission: Dictionary = data.sect_missions[mission_id]
	var enemy_id := String(mission.get("enemy", ""))
	if enemy_id != "":
		if fight_enemy(data.enemies[enemy_id], -1, "Sect mission: %s. " % mission["name"]):
			_season_note("hunt", enemy_id, 1)
		else:
			Sects.fail_mission(player, data, mission_id)
			var days := data.sect_mission_loss_cooldown_days
			var tail := " The sect will not send you again for %d days." % days if days > 0 else ""
			if _can_act():
				EventBus.post("You fail the mission: %s.%s" % [mission["name"], tail], "warning")
			return
	_start_time_skip()
	var result := Sects.complete_mission(player, data, mission_id, world_flags)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	LifeStats.add(player, "missions_done")
	if int(mission.get("min_rank", 0)) >= 1:
		LifeStats.add(player, "rank_missions_done")  # SECT-042
	var notes: PackedStringArray = result["notes"]
	notes.insert(0, "+%d contribution" % result["contribution"])
	EventBus.post("Mission complete: %s. (%s)" % [mission["name"], ", ".join(notes)], "progress")
	if result["promoted"]:
		_post_promotion()
	_pass_time(result["days"], "On a sect mission")


## WU-609: the hall/board entry for the trial: asks the HUD for the trial card (it calls
## attempt_promotion_trial on "Step into the arena"). Posts the reason instead when no trial can be attempted.
func offer_promotion_trial() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var reason := Sects.check_promotion(player, data)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	EventBus.promotion_trial_offered.emit(String(player.sect["id"]))


## Fight your sect's promotion trial (sects.json rank `trial`) for the next
## rank. A sparring match: losing can injure you but never kills or robs you.
func attempt_promotion_trial() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var reason := Sects.check_promotion(player, data)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	var sect: SectDef = data.sects[player.sect["id"]]
	var rank_name := sect.rank_name(Sects.next_rank(player, data))
	var enemy := Sects.trial_foe(player, data)
	EventBus.post("You step into the trial arena to earn the rank of %s." % rank_name)
	if fight_enemy(enemy):
		Sects.pass_trial(player, data)
		_post_promotion("You pass the trial. ")
		EventBus.player_changed.emit()
	elif _can_act():
		var lesson_before := Sects.trial_lesson(player, data)
		Sects.note_trial_loss(player)  # SECT-046
		var lesson := Sects.trial_lesson(player, data)
		var lesson_line := "You know the examiner's forms as well as you can."
		if lesson > lesson_before:
			lesson_line = "You learned the examiner's forms: next time they fight %d%% weaker." % roundi(lesson * 100.0)
		EventBus.post("You fail the trial for %s. %s %s You may try again." % [rank_name, Sects.trial_advice(player, data), lesson_line], "warning")
		EventBus.promotion_trial_lost.emit(String(player.sect["id"]), {
			"examiner": String(enemy.get("name", "The examiner")), "rank": rank_name,
			"advice": Sects.trial_advice(player, data), "injuries": Injuries.describe(player, data),
			"chance": Combat.win_chance(player, data, Sects.trial_foe(player, data)), "lesson": lesson, "learned": lesson > lesson_before})


## WU-611: the hall entry for the contest: asks the HUD for the contest card (it calls enter_sect_contest on
## "Enter the contest"). Posts the reason instead when it cannot be entered.
func offer_sect_contest() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var reason := Sects.check_contest(player, data, GameClock.total_days)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	EventBus.sect_contest_offered.emit(String(player.sect["id"]))


## SECT-038: enter the yearly outer-sect contest: never-lethal bouts against the listed foes in order until a loss;
## each round won pays its prize. Once per year.
func enter_sect_contest() -> void:
	if begin_sect_contest():
		while contest_in_progress():
			fight_contest_bout()


## SIM-422: session state of a contest under way ({} when none): index, won, kind, beaten_by.
var contest_run: Dictionary = {}
var _contest_busy: bool = false  # true while a bout or the closing runs, so _can_act lets them act


func contest_in_progress() -> bool:
	return not contest_run.is_empty()


## SIM-422: enter the contest (checks, entry post); the bouts follow via fight_contest_bout().
func begin_sect_contest() -> bool:
	EventBus.topic = "sect"
	if not _can_act():
		return false
	var reason := Sects.check_contest(player, data, GameClock.total_days)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return false
	var contest_kind := Sects.contest_kind(player, data)
	Sects.enter_contest(player, data, GameClock.total_days)
	var sect: SectDef = data.sects[player.sect["id"]]
	EventBus.post("You enter the %s's %s." % [sect.name, Sects.contest_name(player, data)])
	contest_run = {"index": 0, "won": 0, "kind": contest_kind, "beaten_by": ""}
	return true


## SIM-422: fight the next round with the current tactic. Returns the emitted bout info ({} with no run);
## adds "more" (another round follows). The run closes after a loss or the last round.
func fight_contest_bout() -> Dictionary:
	if contest_run.is_empty():
		return {}
	EventBus.topic = "sect"
	_contest_busy = true
	var index := int(contest_run["index"])
	var round_def := Sects.contest_round(player, data, index)
	if round_def.is_empty():
		_finish_sect_contest()
		_contest_busy = false
		return {}
	var rounds := int(Sects.contest_def(player, data).get("rounds", 0))
	var foe := _contest_foe(index, round_def)
	var info: Dictionary = {}
	if not fight_enemy(foe):
		contest_run["beaten_by"] = Sects.contest_foe_short(foe)  # SIM-146: the foe who ended the run
		info = {"round": index + 1, "rounds": rounds, "won": false,
			"foe": String(foe.get("name", "your foe")), "foe_label": Sects.contest_foe_label(foe), "prize": {}, "next_foe": "", "rival": foe.has("person"), "foe_person": (Rivals.rival_of(player, npcs).id if foe.has("person") and Rivals.rival_of(player, npcs) != null else ""), "more": false}
		EventBus.sect_contest_bout.emit(String(player.sect["id"]), info)
		if foe.has("person"):
			_note_contest_rival(false)
		_finish_sect_contest()
		_contest_busy = false
		return info
	contest_run["won"] = int(contest_run["won"]) + 1
	var prize: Dictionary = round_def["prize"]
	var promoted := Sects.pay_contest_prize(player, data, prize)
	var next_def := Sects.contest_round(player, data, index + 1)
	var next_foe := _contest_foe(index + 1, next_def) if not next_def.is_empty() else {}
	info = {"round": index + 1, "rounds": rounds, "won": true,
		"foe": String(foe.get("name", "your foe")), "foe_label": Sects.contest_foe_label(foe), "prize": prize, "next_foe": String(next_foe.get("name", "")), "next_foe_label": Sects.contest_foe_label(next_foe),
		"rival": foe.has("person"), "foe_person": (Rivals.rival_of(player, npcs).id if foe.has("person") and Rivals.rival_of(player, npcs) != null else ""), "next_rival": next_foe.has("person"),
		"next_chance": Combat.win_chance(player, data, next_foe) if not next_foe.is_empty() else 0.0, "more": not next_def.is_empty()}
	EventBus.sect_contest_bout.emit(String(player.sect["id"]), info)
	EventBus.post("Round %d won against %s. (+%d contribution, +%d spirit stones)" % [index + 1, Sects.contest_foe_label(foe) if foe.has("name") else "your foe", int(prize.get("contribution", 0)), int(prize.get("spirit_stones", 0))], "progress")
	if promoted:
		_post_promotion()  # RV-SECT038: a prize that crosses a rank threshold is announced like a mission's
	if foe.has("person"):
		_note_contest_rival(true)
	contest_run["index"] = index + 1
	if next_def.is_empty():
		_finish_sect_contest()
	else:
		_watch_next_contest_foe()
	_contest_busy = false
	return info


## SIM-430: after a won bout you watch the next foe fight from the stands; its style counts as seen.
func _watch_next_contest_foe() -> void:
	var id := Sects.watch_next_foe(player, data, contest_run, GameClock.total_days)
	if id == "":
		return
	var foe := Sects.contest_opponent(player, data, int(contest_run["index"]), GameClock.total_days)
	if String(foe.get("style", "")) == "" or String(data.enemies.get(id, {}).get("style", "")) == "":
		return
	var line := "From the stands you watched %s fight: %s." % [Sects.contest_foe_short(foe), Combat.style_clause(player, data, data.enemies[id])]
	EventBus.post(line.substr(0, 120), "info")


## WU-874: the foe of the bout that comes next in the run under way ({} with no run or no round left).
func contest_next_foe() -> Dictionary:
	if contest_run.is_empty():
		return {}
	var index := int(contest_run["index"])
	var round_def := Sects.contest_round(player, data, index)
	return _contest_foe(index, round_def) if not round_def.is_empty() else {}


## WU-874: the between-bout card's info for a run under way (after a load or a reopened HUD): the same keys a won bout
## emits, with "resumed" set and no prize ({} with no run).
func contest_between_info() -> Dictionary:
	var next_foe := contest_next_foe()
	if next_foe.is_empty():
		return {}
	var rounds := int(Sects.contest_def(player, data).get("rounds", 0))
	return {"round": int(contest_run["index"]), "rounds": rounds, "won": true, "resumed": true, "foe": "", "prize": {},
		"next_foe": String(next_foe.get("name", "")), "next_foe_label": Sects.contest_foe_label(next_foe), "next_rival": next_foe.has("person"),
		"next_chance": Combat.win_chance(player, data, next_foe), "more": true}


## SIM-422: leave the contest between bouts; the rounds won so far count, never as champion.
func withdraw_from_sect_contest() -> void:
	if contest_run.is_empty():
		return
	EventBus.topic = "sect"
	_contest_busy = true
	_finish_sect_contest(true)
	_contest_busy = false


func _finish_sect_contest(withdrew: bool = false) -> void:
	var won := int(contest_run.get("won", 0))
	var contest_kind := String(contest_run.get("kind", "outer"))
	var beaten_by := String(contest_run.get("beaten_by", ""))
	contest_run = {}
	var champion := Sects.record_contest(player, data, won, int(Sects.contest_def(player, data).get("rounds", 0)), GameClock.total_days, contest_kind, beaten_by)
	if champion:
		FolkNews.queue(player, data, npc_favor, "contest")  # FOLK-049: friends cheer a champion
		if contest_kind == "outer" and Sects.promote_by_contest(player, data):  # SECT-050
			var won_sect: SectDef = data.sects[player.sect["id"]]
			EventBus.post("Champion of the outer-sect contest: you are now %s of %s." % [won_sect.rank_name(int(player.sect["rank"])), won_sect.name], "progress")
			_sync_announced_rank()
			EventBus.sect_promoted.emit(String(player.sect["id"]), int(player.sect["rank"]))
	if won == 0 and not withdrew:
		EventBus.post("You fall in the first round of the contest. Next year, perhaps.", "warning")
	elif champion:
		EventBus.post("You win every round of the contest!", "progress")
	elif withdrew:
		EventBus.post("You bow out after %d round%s. The contest is over for this year." % [won, "" if won == 1 else "s"], "warning")
	else:
		EventBus.post("You are beaten after %d round%s. The contest is over for this year." % [won, "" if won == 1 else "s"], "warning")
	EventBus.player_changed.emit()


## SECT-044: the foe of contest round `index`: your rival in the last round when they share your sect
## (Rivals.contest_rival), else the listed foe.
func _contest_foe(index: int, round_def: Dictionary) -> Dictionary:
	var rounds := int(Sects.contest_def(player, data).get("rounds", 0))
	var rival := Rivals.rival_of(player, npcs)
	if index == rounds - 1 and Rivals.contest_rival(player, rival, data):
		var foe := Karma.npc_enemy(rival, data, player)
		foe["spar"] = true
		return foe
	return Sects.contest_opponent(player, data, index, GameClock.total_days)


## SECT-044: the rival's remark and ledger nudge after the contest bout against them.
func _note_contest_rival(you_won: bool) -> void:
	var rival := Rivals.rival_of(player, npcs)
	if rival == null:
		return
	var key := "rival_bouts_won" if you_won else "rival_bouts_lost"
	LifeStats.add(player, key)
	world_flags[key] = int(world_flags.get(key, 0)) + 1
	EventBus.post(Rivals.contest_line(rival, you_won), "dialogue")
	_rival_consequences({"rival_grudge": 3} if you_won else {"rival_favor": 3})


## Buy an item from your sect's contribution shop (sects.json `shop`).
## Spending contribution never lowers your rank. Takes no time.
func buy_with_contribution(item_id: String) -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var entry := Sects.shop_entry(player, data, item_id)
	var result := Sects.buy_with_contribution(player, data, item_id)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
	else:
		if int(entry.get("min_rank", 0)) >= 1:
			LifeStats.add(player, "perk_buys")  # SECT-042: a rank-gated treasury item
		EventBus.post("The sect treasury grants you %s for %d contribution. (%d contribution left)" % [data.items[item_id].get("name", item_id), result["cost"], Sects.contribution_balance(player)], "progress")
	EventBus.player_changed.emit()


## SECT-055: join the sect's autumn outing (sects.json `outing`): travel out, one exploration roll there, and home.
func join_outing() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var reason := Sects.check_outing(player, data, GameClock.total_days, current_region)
	if reason != "":
		EventBus.post(reason, "warning")
		return
	var def := Sects.outing_def(player, data)
	var dest := Sects.outing_region(player, data, GameClock.total_days)
	var home := current_region
	var total := maxi(1, Sects.outing_days(player, data, home, dest))
	var items_before: Dictionary = player.inventory.duplicate()
	var contribution_before := Sects.contribution_balance(player)
	var favor_gain := 0
	var foes_before := LifeStats.get_stat(player, "fights_won")
	_start_time_skip()
	var skip_start := _skip_before  # the exploring day clears it; one summary spans the whole trip (SECT-057)
	var pay := Sects.take_outing(player, data, GameClock.total_days)
	var place := Exploration.region_name(data, dest)
	EventBus.post("You set out with the sect's disciples for %s." % place, "progress")
	var mate_id := Sects.lecture_mate(player, data, npcs, world_flags)
	if mate_id != "":
		var favor_before := int(npc_favor.get(mate_id, 0))
		npc_favor[mate_id] = clampi(favor_before + int(def.get("favor", 0)), 0, 100)
		favor_gain = int(npc_favor[mate_id]) - favor_before
		var own_line := Folk.outing_line(data.npcs.get(mate_id, {}), GameClock.total_days, player.name, place)  # C-438
		EventBus.post(own_line if own_line != "" else "%s walks the road beside you and shares the sect's rice cakes." % npcs[mate_id].name, "progress", "", false, mate_id)
	_set_region(dest)
	Exploration.visit(player, dest)
	_explore_day([], false)
	if _can_act():
		_leave_nothing_pending("The disciples hurry you past it and the road goes on.")  # RV-020
		_set_region(home)
		_skip_before = skip_start
		_pass_time(maxi(0, total - 1), "The sect outing to %s" % place, total)
		EventBus.post("You return to the hall from %s. (+%d contribution)" % [place, pay], "progress")
		var gained: Dictionary = {}
		for item_id: String in player.inventory:
			var diff := int(player.inventory[item_id]) - int(items_before.get(item_id, 0))
			if diff > 0:
				gained[item_id] = diff
		var foes_after := LifeStats.get_stat(player, "fights_won")
		EventBus.outing_finished.emit({"region": dest, "days": total, "items": gained, "foes_won": maxi(0, foes_after - foes_before),
			"contribution": Sects.contribution_balance(player) - contribution_before, "mate_id": mate_id, "favor": favor_gain})
	EventBus.player_changed.emit()
	SaveManager.autosave()


## SIM-438: watch the outer disciples spar before the contest (1 day): the round-1 foe's style becomes known.
func watch_ring() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var reason := Sects.check_watch_ring(player, data, GameClock.total_days)
	if reason != "":
		EventBus.post(reason, "warning")
		return
	var foe := Sects.watch_ring(player, data, GameClock.total_days)
	var line := "You watch %s spar: %s." % [Sects.contest_foe_short(foe), Combat.style_clause(player, data, foe)]
	EventBus.post(line.substr(0, 120), "progress")
	_pass_time(1, "Watching the ring", 1)


## SECT-058: attend the sect's year-end gathering at the home hall (sects.json `year_end`): contribution, favor with
## every sect-mate friend present, one day.
func attend_year_end() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var reason := Sects.check_year_end(player, data, GameClock.total_days, current_region)
	if reason != "":
		EventBus.post(reason, "warning")
		return
	var def := Sects.year_end_def(player, data)
	var pay := Sects.take_year_end(player, data, GameClock.total_days)
	EventBus.post("%s (+%d contribution)" % [String(def.get("text", "")), pay], "progress")
	var gain := int(def.get("favor", 0))
	var seen: Array = []
	for g in Sects.year_end_guests(player, data, npcs, world_flags):
		var id := String(g["id"])
		npc_favor[id] = clampi(int(npc_favor.get(id, 0)) + gain, 0, 100)
		var ye_line := Folk.year_end_line(data.npcs.get(id, {}), GameClock.total_days, player.name)  # C-443
		var own_line := ye_line if ye_line != "" else FriendInvite.sect_mate_greeting(player, data, world_flags, npcs[id], GameClock.total_days)
		var guest_line: String = own_line if own_line != "" else "%s raises a cup to you and the year." % g["name"]
		EventBus.post(guest_line, "progress", "", false, id)
		seen.append({"id": id, "name": String(g["name"]), "line": guest_line})
	_pass_time(int(def.get("days", 1)), "The year-end gathering", int(def.get("days", 1)))
	EventBus.year_end_attended.emit({"text": String(def.get("text", "")), "contribution": pay, "guests": seen})
	EventBus.player_changed.emit()
	SaveManager.autosave()


## RV-020: a trip that rolls one exploration day and then returns home clears whatever card, threat or story the roll
## opened (posting `line`), so it is never answered back at the hall.
func _leave_nothing_pending(line: String) -> void:
	if pending_encounter == "" and pending_threat == "" and not in_dialogue():
		return
	pending_encounter = ""
	pending_threat = ""
	if in_dialogue():
		end_dialogue()
	EventBus.post(line, "info")


## FOLK-061: explore the outing region for a day with a sect-mate friend fighting beside you (once per cooldown).
func explore_with_mate() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var mate_id := Folk.outing_mate(player, data, npcs, world_flags, current_region, GameClock.total_days)
	if mate_id == "":
		var wait := Folk.outing_wait(player, data, GameClock.total_days)
		EventBus.post("No sect-mate can come exploring with you now." if wait <= 0 else "You explored with a sect-mate lately; ask again in %d days." % wait, "warning")
		return
	var dest := Folk.outing_dest(player, data, GameClock.total_days)
	var total := Folk.outing_trip_days(player, data, GameClock.total_days)  # SECT-057
	var home := current_region
	var mate: CharacterData = npcs[mate_id]
	_start_time_skip()
	var skip_start := _skip_before
	Folk.start_outing(player, mate_id, GameClock.total_days)
	var gain := int(Folk.outing_rules(data).get("favor", 0))
	npc_favor[mate_id] = clampi(int(npc_favor.get(mate_id, 0)) + gain, 0, 100)
	var place := Exploration.region_name(data, dest)
	EventBus.post("You and %s head out to %s together. (+%d favor)" % [mate.name, place, gain], "progress", "", false, mate_id)
	var own_line := Folk.outing_line(data.npcs.get(mate_id, {}), GameClock.total_days, player.name, place)  # C-438
	if own_line != "":
		EventBus.post(own_line, "progress", "", false, mate_id)
	var before := player.inventory.duplicate()
	var foes_before := LifeStats.get_stat(player, "fights_won")
	_set_region(dest)
	Exploration.visit(player, dest)
	_explore_day([], false)
	if _can_act():
		_leave_nothing_pending("%s tugs your sleeve: time to head back to the hall." % mate.name)  # RV-020 (review)
		_set_region(home)
		if total > 1:
			_skip_before = skip_start
			_pass_time(total - 1, "The day out to %s" % place, total)
		var loot: PackedStringArray = []
		for id: String in player.inventory:
			var n := int(player.inventory[id]) - int(before.get(id, 0))
			if n > 0 and id != "spirit_stone":
				loot.append("%d %s" % [n, Items.item_plural(data, id, n)])
		if not loot.is_empty():
			EventBus.post("%s helps carry the haul: %s." % [mate.name, ", ".join(loot)], "progress", "", false, mate_id)
		EventBus.post("You return to the hall with %s." % mate.name, "progress")
		var gained: Dictionary = {}  # WU-663
		for id: String in player.inventory:
			var diff := int(player.inventory[id]) - int(before.get(id, 0))
			if diff > 0:
				gained[id] = diff
		EventBus.outing_finished.emit({"kind": "mate_day", "region": dest, "days": total, "items": gained, "contribution": 0,
			"foes_won": maxi(0, LifeStats.get_stat(player, "fights_won") - foes_before), "mate_id": mate_id, "favor": gain})
	EventBus.player_changed.emit()
	SaveManager.autosave()


## Attend the sect elder's monthly lecture (sects.json `lecture`): qi, maybe a Dao glimpse.
func attend_lecture() -> void:
	EventBus.topic = "sect"
	if not _can_act():
		return
	var reason := Sects.check_lecture(player, data, GameClock.total_days)
	if reason != "":
		EventBus.post(reason, "warning")
		return
	_start_time_skip()
	var result := Sects.attend_lecture(player, data, rng, GameClock.total_days, _cultivation_density(1.0))
	var scene: String = result["line"] if result["line"] != "" else "You attend %s." % result["name"]
	if bool(result.get("qi_capped", false)):
		EventBus.post("%s Your qi is at a bottleneck; the words settle in your mind instead." % scene, "progress")
	elif float(result["qi"]) > 0.04:
		EventBus.post("%s (+%s qi)" % [scene, Text.qi_amount(float(result["qi"]))], "progress")
	else:
		EventBus.post(scene, "progress")
	if String(result.get("gift_item", "")) != "":  # SECT-068
		EventBus.post("%s (+1 %s)" % [result["gift_line"], data.items[result["gift_item"]]["name"]], "progress")
	var insight_name := ""
	if result["insight_id"] != "":
		var insight: Dictionary = Dao.def_of(data, result["insight_id"])
		insight_name = String(insight.get("name", "Dao"))
		EventBus.post("A line of the lecture clicks: you glimpse the %s." % insight.get("name", "Dao"), "progress")
	var mate_id := Sects.lecture_mate(player, data, npcs, world_flags)
	if mate_id != "":  # SECT-054
		var mate_favor := int(npc_favor.get(mate_id, 0))
		npc_favor[mate_id] = clampi(mate_favor + int(data.lecture_mate.get("favor", 0)), 0, 100)  # a sect-mate is already past the chat/gift caps
		var elder := String(Sects.lecture_def(player, data).get("elder", "the elder"))
		var mate_lines: Array = data.npcs.get(mate_id, {}).get("lecture_mate_lines", [])  # C-432: their own voice, stable pick (never rng)
		var mate_line := String(data.lecture_mate.get("line", ""))
		if not mate_lines.is_empty():
			mate_line = String(mate_lines[hash("%s/%d" % [mate_id, GameClock.total_days]) % mate_lines.size()])
		EventBus.post(mate_line.replace("{name}", npcs[mate_id].name).replace("{elder}", elder), "progress", "", false, mate_id)
		EventBus.lecture_mate.emit(mate_id)
	_pass_time(int(result["days"]), "Attending a lecture")
	var lecture_result: Dictionary = result.duplicate()
	lecture_result["insight_name"] = insight_name
	EventBus.sect_lecture_attended.emit(String(player.sect.get("id", "")), lecture_result)
	EventBus.player_changed.emit()


## The lots of `house_id`'s open auction ([] when none is being held).
func auction_lots(house_id: String) -> Array:
	return Auctions.current_lots(auctions, data, house_id, GameClock.total_days, rng.seed)


## Why a bid of `amount` on lot `lot_index` would be refused ("" = allowed).
func check_bid(house_id: String, lot_index: int, amount: int) -> String:
	if not _can_act():
		return "You cannot act."
	return Auctions.check_bid(player, data, auctions, house_id, lot_index, amount, current_region, GameClock.total_days, rng.seed)


## Place one sealed bid on an auction lot (data/auctions.json). Beating the
## hidden NPC maximum wins the lot; otherwise a rival takes it. Takes no time.
func bid(house_id: String, lot_index: int, amount: int) -> void:
	EventBus.topic = "trade"
	if not _can_act():
		return
	var result := Auctions.bid(player, data, auctions, house_id, lot_index, amount, current_region, GameClock.total_days, rng.seed)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
	else:
		var item_name: String = data.items[result["item"]].get("name", result["item"])
		var lot_name := item_name if result["count"] == 1 else "%d %s" % [result["count"], item_name]
		if result["won"]:
			EventBus.post("The hammer falls: you win %s for %d spirit stones." % [lot_name, result["price"]], "progress")
		else:
			EventBus.post("A rival bidder outbids you and takes %s for %d spirit stones." % [lot_name, result["price"]], "warning")
	EventBus.player_changed.emit()


## The density cultivate() and dual_cultivate() use at a spot of `location_density`.
func _cultivation_density(location_density: float, days: int = 1) -> float:
	return location_density * region_qi_density(days) * Sects.cultivation_bonus(player, data)


## Days of meditation at a spot of `location_density` until the next stage (-1 = at the bottleneck).
func days_to_next_stage(location_density: float = 1.0) -> int:
	return Cultivation.days_to_next_stage(player, data, _cultivation_density(location_density))


## Preview line for cultivating `days` at a spot of `location_density` (same density as cultivate()).
func meditation_preview(days: int, location_density: float = 1.0) -> String:
	return Guidance.meditation_preview(player, data, days, _cultivation_density(location_density))


## Qi density where the player stands, with the sect cultivation bonus (for hints and the journal).
func hint_density() -> float:
	return region_qi_density() * Sects.cultivation_bonus(player, data)


## CAL-001: dated things in the next `span` days (market days, birthdays, festivals, seasons). No time passes.
func upcoming_days(span: int = 30) -> Array[Dictionary]:
	return VillageCalendar.upcoming(data, npcs, npc_favor, world_events, current_region, GameClock.total_days, span, player, world_flags)


## CAL-006: mark a future day with a label the calendar shows that day (no time passes).
func mark_day(day: int, label: String) -> bool:
	EventBus.topic = "world"
	var today := GameClock.total_days
	VillageCalendar.prune_marks(player, today)
	var reason := VillageCalendar.check_mark(player, upcoming_days(maxi(1, day - today + 1)), today, day, label)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return false
	player.marked_days[day] = label
	EventBus.post("You mark the day: %s." % label, "progress")
	EventBus.player_changed.emit()
	return true


func unmark_day(day: int) -> void:
	if player.marked_days.erase(day):
		EventBus.player_changed.emit()


## FOLK-009: who you know in the current region (Folk.people_entries).
func people_entries() -> Array[Dictionary]:
	var rows := Folk.people_entries(npcs, data, current_region, npc_favor, world_flags, GameClock.total_days)
	for e in rows:  # WU-588: the next thing that grows each friendship (read-only)
		var friend: CharacterData = npcs.get(String(e["id"]))
		e["realm_line"] = Folk.people_realm_line(friend, data)  # WU-634
		e["has_news"] = FolkNews.has_own(player, data, String(e["id"]), GameClock.total_days)
		e["next_step"] = Folk.next_step(player, npcs.get(String(e["id"])), data, world_flags, GameClock.total_days, int(e["favor"]), current_region)
	return rows


## Journal entries for the current session (Guidance.journal); no side effects.
func journal_entries() -> Array[Dictionary]:
	return Guidance.journal(player, data, world_flags, GameClock.total_days, current_region, hint_density(), npcs, world_events, clan, npc_favor)


## Qi density of the current region, including active world events (LW-001) and today's weather for the player's root (WEATHER-003).
## With `days` > 1 the weather factor is the mean over those days (RV-016).
func region_qi_density(days: int = 1) -> float:
	return Exploration.effective_density(data, current_region, world_flags, GameClock.total_days, world_events, player, days)


## Merchant price multiplier of the current region's active world events.
## The season shop prices follow (MARKET-001).
func price_season() -> String:
	return Calendar.season_of(GameClock.total_days).to_lower()


func market_multiplier() -> float:
	return WorldEvents.price_multiplier(data, world_events, current_region)


## SHOP-002: remembers the item a hint sends you to buy in another region.
func note_buy_hint(hint: String) -> void:
	if not Guidance.is_buy_hint(hint):  # SHOP-005
		return
	var region := Guidance.hinted_region(data, hint, current_region)
	if region == "":
		return
	var named := Guidance.hinted_item_ids(data, hint)
	if named.is_empty():
		return
	var list: Array = Array(buy_hints.get(region, []))
	# Keep the hint's own order (longest name first) at the front, ahead of older errands.
	for i in range(named.size() - 1, -1, -1):
		list.erase(named[i])
		list.push_front(named[i])
	buy_hints[region] = list.slice(0, BUY_HINTS_PER_REGION)


## MARKET-003: the shop screen closed; a later buy must not use the seller's stale discount.
func close_shop() -> void:
	shop_name = ""


## Buy-side multiplier: world events, local renown and a friend's price. Sell prices use market_multiplier() only.
## With `item_id`, the open shop's own discount for that item applies too (ShopDiscounts, WEATHER-006).
func buy_multiplier(item_id: String = "") -> float:
	var mult := market_multiplier() * Renown.buy_multiplier(player, data, current_region) * Letters.deal_multiplier(player, current_region, GameClock.total_days)
	if item_id != "":
		mult *= ShopDiscounts.discount_mult(data, current_region, shop_name, item_id, world_flags, GameClock.total_days)
		if shop_name != "" and is_market_regular(shop_name):  # MARKET-009
			var stall := ShopDiscounts.place_named(data, current_region, shop_name)
			if Places.rotating_picks(stall, GameClock.total_days, true).has(item_id):
				mult *= 1.0 - Places.regular_discount(stall)
	return mult


## Local renown for a source (RENOWN-001); announces a new title.
func _gain_renown(source: String) -> void:
	_announce_renown(Renown.gain(player, data, current_region, source))


## Local renown by amount (RENOWN-004, encounter choices).
func _add_renown(amount: int) -> void:
	_announce_renown(Renown.add(player, data, current_region, amount), false)


## ENC-006: an encounter's `renown` effect is applied in Effects (core), which cannot emit signals;
## raise the title banner here when it crossed a tier.
func _effect_renown_banner(before: int) -> void:
	var title := String(Renown.tier(data, Renown.value(player, current_region)).get("title", ""))
	if title != "" and title != String(Renown.tier(data, before).get("title", "")):
		EventBus.renown_tier_reached.emit(current_region, title)


## `quiet_gain` false also says so when a gain crosses no tier (RENOWN-005).
func _announce_renown(result: Dictionary, quiet_gain: bool = true) -> void:
	if int(result["gained"]) <= 0:
		return
	player.life_stats["best_renown"] = maxi(LifeStats.get_stat(player, "best_renown"), Renown.best(player))
	if String(result["new_tier"]) != "":
		if bool(result.get("first_title", false)):
			LifeStats.add(player, "renown_titles")
		EventBus.post("Your name is %s in %s now." % [String(result["new_tier"]).to_lower(), data.regions[current_region].get("name", current_region)], "progress")
		EventBus.renown_tier_reached.emit(current_region, String(result["new_tier"]))
	elif not quiet_gain:
		EventBus.post("Word of it spreads through %s (renown +%d)." % [data.regions[current_region].get("name", current_region), int(result["gained"])], "progress")


## Hear the market gossip: world events under way and when the next auction
## opens (LW-001b). Takes no time. Posts the lines and returns them (WU-111).
func hear_rumors() -> PackedStringArray:
	EventBus.topic = "world"
	if not _can_act():
		return PackedStringArray()
	var extra := auction_rumors()
	extra.append_array(SectFactions.rumors(data, npcs))
	for text in Guidance.discovery_rumors(player, data, world_flags, current_region):
		if not (data.regions[current_region].get("discovery_rumor", "") == text):
			extra.append(text)
			break
	extra.append_array(Rumors.lines(player, data, world_flags, current_region, GameClock.total_days))
	var lines: PackedStringArray = []
	for line in WorldEvents.rumors(data, world_events, extra, GameClock.total_days):
		EventBus.post(line)
		lines.append(line)
	return lines


## "The Fallen Star Auction House holds its next auction in 3 weeks." per house.
func auction_rumors() -> PackedStringArray:
	var lines: PackedStringArray = []
	for def: Dictionary in data.auction_houses.values():
		if Auctions.is_open(def, GameClock.total_days):
			lines.append("The %s is holding an auction right now." % def.get("name", def["id"]))
		else:
			lines.append("The %s holds its next auction in %s." % [def.get("name", def["id"]), Calendar.format_duration(Auctions.days_until_open(def, GameClock.total_days))])
	return lines


## NPC sects recruit rogue NPCs at a month boundary (LW-002). The player's
## spouses and descendants are never recruited; news only about people the
## player knows.
func _sect_factions_month() -> void:
	var reserved := {}
	for id in player.spouses + Children.descendants(player, npcs):
		reserved[id] = true
	for event in SectFactions.recruit(data, npcs, rng, reserved):
		if Npcs.is_newsworthy(String(event["npc_id"]), player, npc_favor):
			EventBus.post(event["text"], event["category"])
	var fallen := false
	for event in SectFactions.clash(data, npcs, rng):
		fallen = fallen or not event["dead_ids"].is_empty()
		var own_sect := "" if player.is_rogue() else String(player.sect["id"])
		if own_sect != "" and (own_sect == event["winner"] or own_sect == event["loser"]):
			EventBus.post(event["text"], event["category"])
			var call_line := SectFactions.start_call(data, player, world_flags, own_sect, GameClock.total_days)
			if call_line != "":
				EventBus.post(call_line, "warning")
			continue
		for npc_id: String in event["dead_ids"]:
			if Npcs.is_newsworthy(npc_id, player, npc_favor):
				EventBus.post("News arrives: %s %s." % [npcs[npc_id].name, npcs[npc_id].cause_of_death], "info")
	if fallen:
		Npcs.ensure_eligible(npcs, data, rng, Children.descendants(player, npcs))  # a fallen candidate is replaced


## Sects strongest first as {id, name, strength, members} (LW-002).
func sect_standings() -> Array[Dictionary]:
	return SectFactions.standings(data, npcs)


## Festival goods the merchants of the current region sell right now (FEST-002).
## `stock_tags` is the merchant's (null = every festival good in the region, FEST-004).
func festival_stock(stock_tags: Variant = null) -> Array:
	return WorldEvents.shop_items(data, world_events, current_region, stock_tags)


## Expire and roll world events at a month boundary, posting the news.
func _world_events_month() -> void:
	_expire_world_events()
	for started in WorldEvents.roll(data, world_events, GameClock.total_days, rng):
		if Exploration.is_nearby(data, current_region, String(started.get("region", ""))):
			EventBus.post(WorldEvents.news(data, started, true), "warning")
		if String(started.get("region", "")) == current_region and WorldEvents.is_festival(data, String(started["id"])):
			EventBus.festival_started.emit(WorldEvents.event_name(data, String(started["id"])), WorldEvents.news(data, started, true))


## Expire world events whose end_day has passed (checked every day, so an ended event
## can't be joined until the month rolls over), posting the news.
func _expire_world_events() -> void:
	## News of far-off events is dropped; "Hear rumors" still lists active ones.
	for ended in WorldEvents.expire(world_events, GameClock.total_days):
		if Exploration.is_nearby(data, current_region, String(ended.get("region", ""))):
			EventBus.post(WorldEvents.news(data, ended, false), "info")
	_expire_sect_calls()


## Sect calls (LW-002b) lapse; tells the player when their own sect's call is answered by others.
func _expire_sect_calls() -> void:
	var lapsed := SectFactions.expire_calls(world_flags, GameClock.total_days)
	if not player.is_rogue() and lapsed.has(String(player.sect["id"])):
		EventBus.post("The sect's call has been answered by others.", "info", "sect")


## Enter the bracket of the tournament under way here (LW-003): `rounds` spars in
## a row against generated cultivators of your own realm and stage, with no healing between bouts. Losing one ends your run;
## winning all pays the prize. Once per event.
func enter_tournament(event_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var reason := WorldEvents.check_join(data, world_events, player, event_id, "tournament", current_region)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	WorldEvents.instance_in(world_events, event_id, current_region)["done"] = true
	var rounds := int(WorldEvents.def_of(data, event_id)["tournament"]["rounds"])
	EventBus.post("You sign your name on the tournament roll. %d bouts stand between you and the prize." % rounds)
	var hp := -1  # no healing between bouts: each starts with what the last left
	for round_index in rounds:
		var rival := WorldEvents.opponent(data, event_id, "tournament", player, round_index, rng)
		EventBus.post("Bout %d of %d: %s steps into the ring." % [round_index + 1, rounds, rival["name"]])
		var won := fight_enemy(rival, hp)
		hp = last_fight_hp
		if not won:
			if _can_act():
				EventBus.post("You are knocked out of the tournament in bout %d." % (round_index + 1), "warning")
			return
	for note in WorldEvents.pay_prize(data, player, event_id, world_flags, rng):
		EventBus.post(note, "progress")
	LifeStats.add(player, "tournaments_won")
	EventBus.post("You win the tournament! The sects applaud the new champion.", "progress")
	EventBus.player_changed.emit()


## Beat a raider of the incursion under way here (LW-003) for the event's
## `defence` effects. Once per event.
func defend_against_incursion(event_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var reason := WorldEvents.check_join(data, world_events, player, event_id, "defence", current_region)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return
	WorldEvents.instance_in(world_events, event_id, current_region)["done"] = true
	var raider := WorldEvents.opponent(data, event_id, "defence", player, 0, rng)
	EventBus.post("You rush to the defence against %s." % raider["name"])
	if fight_enemy(raider):
		LifeStats.add(player, "incursions_repelled")
		for note in Effects.apply(player, data, WorldEvents.def_of(data, event_id)["defence"]["effects"], world_flags):
			EventBus.post(note, "progress")
		EventBus.post("The raiders fall back. The people of %s thank you." % Exploration.region_name(data, current_region), "progress")
		EventBus.player_changed.emit()
	elif _can_act():
		EventBus.post("The raider drives you off.", "warning")


## The active event in this region that has an activity, or "" (first in data order).
## `stock_tags` of the asking merchant limit it to festivals whose stalls it fits (FEST-005); [] = any.
func festival_activity_here(stock_tags: Array = []) -> String:
	for def: Dictionary in data.world_events.values():
		var event_id := String(def["id"])
		if not WorldEvents.sold_by(data, event_id, stock_tags):
			continue
		if def.has("activity") and not WorldEvents.instance_in(world_events, event_id, current_region).is_empty():
			return event_id
	return ""


func check_festival_activity(event_id: String) -> String:
	return WorldEvents.check_activity(data, world_events, player, event_id, current_region)


## Take part in a festival's activity (FEST-003): open to anyone, once per festival.
func festival_activity(event_id: String) -> void:
	EventBus.topic = "world"
	if not _can_act():
		return
	var result := WorldEvents.do_activity(data, world_events, player, event_id, current_region, world_flags)
	if not bool(result["ok"]):
		EventBus.post(String(result["reason"]), "warning")
		EventBus.player_changed.emit()
		return
	var notes := PackedStringArray(result["notes"])
	EventBus.post(String(result["text"]) + ((" (%s)" % ", ".join(notes)) if not notes.is_empty() else ""), "progress")
	if int(result["days"]) > 0:
		_pass_time(int(result["days"]))
	LifeStats.add(player, "festival_activities")
	EventBus.player_changed.emit()


## The active event in this region that has a contest, or "" (first in data order) (FEST-006).
func festival_contest_here() -> String:
	for def: Dictionary in data.world_events.values():
		var event_id := String(def["id"])
		if def.has("contest") and not WorldEvents.instance_in(world_events, event_id, current_region).is_empty():
			return event_id
	return ""


func check_festival_contest(event_id: String) -> String:
	return FestivalContest.check(data, world_events, player, event_id, current_region, world_flags, Calendar.year_of(GameClock.total_days))


## The contest the place with `tags` can be practised for today, or "" (FEST-008).
func practice_offer(tags: Array) -> String:
	return FestivalContest.practice_event_for(data, tags, GameClock.total_days)


func check_practice(event_id: String) -> String:
	return FestivalContest.check_practice(data, event_id, GameClock.total_days, world_flags)


## Practise for a coming festival contest (FEST-008): 1 day, +2 to the contest roll, max +6.
func practise_for_contest(event_id: String) -> bool:
	EventBus.topic = "world"
	if not _can_act():
		return false
	var reason := check_practice(event_id)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return false
	var bonus := FestivalContest.practise(data, event_id, GameClock.total_days, world_flags)
	EventBus.post("You spend the day practising for the %s (+%d to your roll)." % [String(FestivalContest.contest_of(data, event_id)["name"]), bonus], "progress")
	_pass_time(1)
	EventBus.player_changed.emit()
	return true


## Enter a festival's contest (FEST-006): once a year, takes no time. Rivals are villagers of the region.
func festival_contest(event_id: String) -> Dictionary:
	EventBus.topic = "world"
	if not _can_act():
		return {}
	var reason := check_festival_contest(event_id)
	if reason != "":
		EventBus.post(reason, "warning")
		EventBus.player_changed.emit()
		return {}
	var contest := FestivalContest.contest_of(data, event_id)
	var year := Calendar.year_of(GameClock.total_days)
	var champ_name := FestivalContest.champion_rival(world_flags, event_id, year)
	var rivals: Array[CharacterData] = []
	var invite := FestivalContest.invitation(data, npcs, npc_favor, GameClock.total_days)
	var invited: CharacterData = invite["npc"] if not invite.is_empty() and String(invite["event_id"]) == event_id else null
	for npc in Folk.candidates(npcs, data, player, current_region):
		if invited != null and npc.id == invited.id:
			continue  # FEST-011: the invited friend comes as your guest, not as an entrant
		if npc.name == champ_name:
			rivals.push_front(npc)  # last year's champion always enters
		else:
			rivals.append(npc)
	if rivals.size() > int(contest["rivals"]):
		rivals.resize(int(contest["rivals"]))
	if champ_name != "" and (rivals.is_empty() or rivals[0].name != champ_name):
		champ_name = ""  # not in this village any more
	# FEST-009: your rival came down for the festival.
	var rival := Rivals.rival_of(player, npcs)
	var rival_name := ""
	var rival_id := ""
	if Rivals.enters_festival(player, rival, world_flags):
		rivals.erase(rival)
		var at := 1 if champ_name != "" and not rivals.is_empty() else 0
		rivals.insert(at, rival)
		if rivals.size() > int(contest["rivals"]):
			rivals.resize(int(contest["rivals"]))
		rival_name = rival.name if rivals.has(rival) else ""
		rival_id = rival.id if rivals.has(rival) else ""
	var practice := FestivalContest.practice_bonus(world_flags, event_id, year)
	var cheerers := FestivalContest.cheerers(npcs, data, npc_favor, current_region, rivals)  # FOLK-012: entrants compete, not cheer
	var result := FestivalContest.run(data, player, event_id, rivals, rng, champ_name, practice, rival_name, year, cheerers.size(), rival_id)
	var cheer_names: Array = []
	for n in cheerers:
		cheer_names.append(n.name)
	result["cheerers"] = cheer_names  # WU-463
	var companion: CharacterData = invite["npc"] if not invite.is_empty() and String(invite["event_id"]) == event_id and current_region == String(data.world_events[event_id].get("regions", [""])[0]) else null
	world_flags[FestivalContest.flag_key(event_id, year)] = true
	if int(result["place"]) == 1:
		Folk.record_news(world_flags, "contest_win", String(data.world_events[event_id].get("name", event_id)), current_region, GameClock.total_days)
	_season_note("contest", event_id, 1)
	EventBus.post(String(contest["text"]), "world")
	if champ_name != "":
		EventBus.post("%s: %s" % [champ_name, String(contest.get("champion_greeting", "")).replace("{player}", player.name)], "world")
	EventBus.post("%s You place %s of %d.%s" % [String(result["text"]), FestivalContest.ordinal(int(result["place"])), int(result["total"]), (" Your practice told (+%d)." % practice) if practice > 0 else ""], "world")
	if not cheerers.is_empty():
		EventBus.post(FestivalContest.cheer_line(cheerers), "world")
	if companion != null:
		Folk.note_festival_company(world_flags, companion.id, event_id, GameClock.total_days)  # FOLK-026
		npc_favor[companion.id] = clampi(int(npc_favor.get(companion.id, 0)) + FestivalContest.COMPANY_FAVOR, -100, 100)
		var company := FestivalContest.company_line(data, companion.name, year)
		if company != "":
			EventBus.post(company, "world")
	var prize: Dictionary = result["prize"]
	for item_id: String in prize.get("items", {}):
		player.add_item(item_id, int(prize["items"][item_id]))
		EventBus.post("Prize: %d x %s." % [int(prize["items"][item_id]), data.items[item_id].name], "progress")
	var favor := int(prize.get("favor_all", 0))
	if favor > 0:
		for npc in Npcs.in_region(npcs, data, current_region):
			if npc.id != player.id:
				npc_favor[npc.id] = clampi(int(npc_favor.get(npc.id, 0)) + favor, -100, 100)
	if int(prize.get("renown", 0)) > 0:
		Renown.add(player, data, current_region, int(prize["renown"]))
	if rival_name != "":
		var above := true
		for sc: Dictionary in result["scores"]:
			if bool(sc.get("rival", false)):
				above = false
				break
			if bool(sc["you"]):
				break
		Rivals.note_festival(world_flags, above)
		var rline := Rivals.festival_line(data, rival, above, year)
		if rline != "":
			EventBus.post(rline, "world")
			result["rival_remark"] = rline  # WU-463
	var streak := FestivalContest.record(world_flags, event_id, year, result)
	if streak == FestivalContest.MASTER_STREAK:
		EventBus.post("Three years running: the %s is yours." % String(contest["name"]), "progress")
	last_contest = result
	EventBus.contest_finished.emit(result)
	EventBus.player_changed.emit()
	return result


## Today's visible roaming beasts in the current region (WILD-001): [{slot, enemy}].
func roamers_here() -> Array[Dictionary]:
	var out := Wildlife.roamers(data, current_region, GameClock.total_days, player.realm_index, world_flags)
	var great := Wildlife.great_roamer(player, data, current_region, GameClock.total_days, world_flags)
	var hunted := Wildlife.bounty_roamer(player, data, current_region, GameClock.total_days, world_flags)
	# A great beast that is also the bounty quarry shows once (the great entry wins).
	if not hunted.is_empty() and not (not great.is_empty() and great["enemy"] == hunted["enemy"]):
		out.append(hunted)
	if not great.is_empty():
		out.append(great)
	return out


## Today's visible pickups in the current region (FORAGE-001): [{slot, item, amount}].
func forage_here() -> Array[Dictionary]:
	return Foraging.nodes(data, current_region, GameClock.total_days, player.realm_index, world_flags, Foraging.tier_for(player.forage_picks))


## Unpicked forage today in any region (FORAGE-002). The current region matches `forage_here`.
func forage_today(region_id: String) -> Array[Dictionary]:
	return Foraging.unpicked(data, region_id, GameClock.total_days, player.realm_index, world_flags, Foraging.tier_for(player.forage_picks))


## CRIT-001: today's unpicked hen eggs here, [{index, pos, item}].
func eggs_here() -> Array[Dictionary]:
	var entries: Array = data.regions.get(current_region, {}).get("map", {}).get("ambient_critters", [])
	return Critters.eggs_left(current_region, entries, GameClock.total_days, world_flags, Calendar.season_of(GameClock.total_days).to_lower())


## CRIT-002: why the hens here cannot be fed today ("" = they can).
func feed_hens_refusal() -> String:
	var entries: Array = data.regions.get(current_region, {}).get("map", {}).get("ambient_critters", [])
	return Critters.feed_refusal(data, player, entries, world_flags, current_region, GameClock.total_days)


## CRIT-002: scatter one grain item for the hens, once a day. Tomorrow's egg roll is sure and may give more. No time.
func feed_hens() -> bool:
	if not _can_act():
		return false
	var why := feed_hens_refusal()
	if why != "":
		EventBus.post(why, "warning")
		return false
	var entries: Array = data.regions.get(current_region, {}).get("map", {}).get("ambient_critters", [])
	var grain := Critters.grain_item(data, player, String(Critters.feed_of(entries).get("item_tag", "")))
	player.add_item(grain, -1)
	world_flags[Critters.fed_flag(current_region)] = GameClock.total_days
	EventBus.post("You scatter a handful of %s; the hens crowd round, clucking." % String(data.items.get(grain, {}).get("name", "grain")).to_lower(), "world")
	EventBus.player_changed.emit()
	return true


## CRIT-001: pick up the egg of ambient critter `index`. Takes no time; it is gone until the next day.
func pick_egg(index: int) -> bool:
	if not _can_act():
		return false
	for e in eggs_here():
		if int(e["index"]) != index:
			continue
		var item_id := String(e["item"])
		var count := int(e.get("count", 1))
		player.add_item(item_id, count)
		Critters.mark_egg(world_flags, current_region, index, GameClock.total_days)
		EventBus.post("You pick up %s from the grass." % ("a " + String(data.items.get(item_id, {}).get("name", item_id)).to_lower() if count == 1 else "%d %s" % [count, String(data.items.get(item_id, {}).get("plural", item_id)).to_lower()]), "world")
		EventBus.pickup_noted.emit(item_id, count)
		EventBus.forage_changed.emit()
		EventBus.player_changed.emit()
		return true
	return false


## Pick up the forage in `slot`. Takes no time (a stoop, not an action).
func pick_forage(slot: int) -> bool:
	if not _can_act():
		return false
	for n in forage_here():
		if int(n["slot"]) != slot:
			continue
		var item_id := String(n["item"])
		var amount := int(n["amount"])
		player.add_item(item_id, amount)
		Foraging.mark_picked(world_flags, current_region, slot, GameClock.total_days)
		if data.items.get(item_id, {}).get("tags", []).has("herb"):
			player.gather_xp += 1
			HerbLore.record_find(player, item_id, amount)
		LifeStats.add(player, "foraged")
		_season_note("gather", item_id, amount)
		var tier_before := Foraging.tier_for(player.forage_picks)
		player.forage_picks += 1
		var tier_line := Foraging.tier_line(Foraging.tier_for(player.forage_picks)) if Foraging.tier_for(player.forage_picks) > tier_before else ""
		var find_text := "You pick %d %s by the path." % [amount, Items.item_plural(data, item_id, amount)]
		var find_note := Guidance.find_note(data, item_id, current_region, player)
		if find_note != "":
			find_text += " " + find_note + "."
		EventBus.post(find_text, "world")
		if tier_line != "":
			EventBus.post(tier_line, "world")
		EventBus.forage_changed.emit()
		EventBus.player_changed.emit()
		return true
	return false


## The enemy of the active bounty when its beast roams the current region today, else "" (WILD-003).
func bounty_roamer_enemy() -> String:
	return String(Wildlife.bounty_roamer(player, data, current_region, GameClock.total_days, world_flags).get("enemy", ""))


## How the roamer in `slot` reacts to you (flees/wary/bold), "" for no such slot (WILD-002).
func roamer_temper(slot: int) -> String:
	for r in roamers_here():
		if int(r["slot"]) == slot:
			return Wildlife.temper(player, data, String(r["enemy"]), String(r.get("temper", "")))
	return ""


## Pick a fight with the roamer in `slot`. The beast leaves for the day whether you win or lose.
## `charged`: a bold beast reached you first.
func engage_roamer(slot: int, charged: bool = false) -> bool:
	EventBus.topic = "combat"
	if not _can_act():
		return false
	for r in roamers_here():
		if int(r["slot"]) != slot:
			continue
		if charged:
			EventBus.post("The %s charges you!" % Wildlife.display_name(data, String(r["enemy"]), slot == Wildlife.GREAT_SLOT), "combat")
		var region := current_region
		var before := player.inventory.duplicate()
		var spoils := {}
		var bounty := slot == Wildlife.BOUNTY_SLOT
		var great := slot == Wildlife.GREAT_SLOT
		# WILD-008: a great beast that is also the active bounty's quarry settles the bounty too.
		var bounty_id := ""
		if great and String(Wildlife.bounty_roamer(player, data, region, GameClock.total_days, world_flags).get("enemy", "")) == String(r["enemy"]):
			bounty_id = String(player.bounty.get("id", ""))
		var baited := great and int(world_flags.get(Wildlife.bait_flag(region), -1)) == GameClock.total_days
		if baited:
			world_flags.erase(Wildlife.bait_flag(region))
			EventBus.post("The bait was taken: the %s limps on the trail." % Wildlife.display_name(data, String(r["enemy"]), true), "world")
		var won := false
		if bounty:
			won = _fight_bounty(String(r["enemy"]), spoils)
		elif baited:
			won = fight_enemy(Wildlife.weakened(data.enemies[String(r["enemy"])], Wildlife.bait_weaken(data, region)))
		else:
			won = fight(String(r["enemy"]))
		if won:
			Wildlife.record_hunt(player, String(r["enemy"]))
			_season_note("hunt", String(r["enemy"]), 1)
			# The bounty's pay is not the beast's spoils (REVIEW of WILD-005).
			if not bounty:
				spoils = Wildlife.inventory_gain(before, player.inventory)
			if not great and not bounty and Wildlife.in_season_now(data, region, String(r["enemy"]), GameClock.total_days):
				# WILD-013: an in-season beast's spoils roll twice.
				for item_id: String in spoils:
					player.add_item(item_id, int(spoils[item_id]))
					spoils[item_id] = int(spoils[item_id]) * 2
				if not spoils.is_empty():
					EventBus.post("In season, the %s's spoils come twice over." % Wildlife.display_name(data, String(r["enemy"]), false), "progress")
			if great:
				# WILD-006: a great beast's normal spoils, twice over.
				for item_id: String in spoils:
					player.add_item(item_id, int(spoils[item_id]))
					spoils[item_id] = int(spoils[item_id]) * 2
				LifeStats.add(player, "great_beasts")
				_artifact_whisper("first_great_beast")
				Folk.record_news(world_flags, "great_beast", Wildlife.display_name(data, String(r["enemy"]), true), region, GameClock.total_days)
				_gain_renown("great_beast")  # WILD-010: the hunter is known (the beast walks and falls once a day)
				var first_win := not player.great_beasts.has(String(r["enemy"]))
				var trophy := Wildlife.record_great(player, data, String(r["enemy"]), region, GameClock.total_days)
				var trail_line := Wildlife.finish_trail(data, world_flags, region, String(r["enemy"]), first_win)
				if trail_line != "":
					# WILD-021: the end of the trail; the village hears of it (replaces the plain great-beast news).
					EventBus.post(trail_line, "world")
					Folk.record_news(world_flags, "great_trail", Wildlife.display_name(data, String(r["enemy"]), true), region, GameClock.total_days)
				if trophy != "":
					player.add_item(trophy, 1)
					EventBus.post("You take the %s as a token of the hunt." % String(data.items[trophy]["name"]).to_lower(), "progress")
				if not spoils.is_empty():
					EventBus.post("The %s's spoils come twice over." % Wildlife.display_name(data, String(r["enemy"]), true), "progress")
				if bounty_id != "" and _can_act():
					_pay_bounty(bounty_id, String(data.enemies[String(r["enemy"])]["name"]), "The %s was your quarry." % Wildlife.display_name(data, String(r["enemy"]), true))
					Wildlife.mark_down(world_flags, region, Wildlife.BOUNTY_SLOT, GameClock.total_days)
			Wildlife.record_spoils(player, String(r["enemy"]), spoils)
		# The fight may have taken days: the beast is gone for the day you come back to.
		Wildlife.mark_down(world_flags, region, slot, GameClock.total_days)
		EventBus.roamers_changed.emit()
		return won
	EventBus.post("There is no such beast about.", "warning")
	return false


## SEASON-007: light incense at the restored shrine (takes no time).
func offer_incense() -> bool:
	var why := SeasonTasks.can_offer_incense(player, data, world_flags, GameClock.total_days)
	if why != "":
		EventBus.post(why, "warning")
		return false
	EventBus.post(SeasonTasks.offer_incense(player, data, world_flags, GameClock.total_days), "progress")
	EventBus.player_changed.emit()
	return true


## SEASON-008: draw the day's water from the restored village well (takes no time).
func draw_well_water() -> bool:
	var why := SeasonTasks.can_draw(player, data, world_flags, GameClock.total_days)
	if why != "":
		EventBus.post(why, "warning")
		return false
	var water := String(SeasonTasks.daily_project(data).get("daily", {}).get("item", ""))
	EventBus.post(SeasonTasks.draw_daily(player, data, world_flags, GameClock.total_days), "progress")
	EventBus.pickup_noted.emit(water, 1)
	EventBus.player_changed.emit()
	return true


## SEASON-005: counts progress on the season's village tasks, posts the lines and pays the reward once.
func _season_note(kind: String, target: String, n: int) -> void:
	var day := GameClock.total_days
	var was_done := bool(player.season_tasks.get("done", false)) and String(player.season_tasks.get("season_key", "")) == SeasonTasks.season_key(day)
	var stage_before := SeasonTasks.restoration_stage(player, data)
	var done_before := player.seasons_completed.size()
	var lines := SeasonTasks.note(player, data, kind, target, n, day)
	for flag in SeasonTasks.restoration_flags(player, data):
		world_flags[flag] = true
	for line in lines:
		EventBus.post(line, "progress")
	if not lines.is_empty():
		EventBus.player_changed.emit()  # GFX-081: the shrine redraws at its new stage
	if was_done or lines.is_empty() or not bool(player.season_tasks.get("done", false)):
		return
	var reached := SeasonTasks.stage_reached(data, player.seasons_completed.size()) if player.seasons_completed.size() > done_before else {}
	if not reached.is_empty() and int(reached["index"]) > 0:
		var proj: Dictionary = reached["project"]
		Folk.record_news(world_flags, "project_stage", String(proj["name"]), String(proj.get("region", SeasonTasks.REGION)), day, String(proj["id"]))
		var flag := "project_done_" + String(proj["id"])
		if bool(reached["final"]) and String(proj.get("done_line", "")) != "" and not world_flags.has(flag):
			EventBus.post(String(proj["done_line"]), "people")
			world_flags[flag] = true
	elif SeasonTasks.restoration_stage(player, data) > stage_before:
		Folk.record_news(world_flags, "shrine_stage", "the old shrine", SeasonTasks.REGION, day)
	else:
		Folk.record_news(world_flags, "season_done", SeasonTasks.season_name(day).to_lower(), SeasonTasks.REGION, day)
	var reward: Dictionary = SeasonTasks.def(data, day).get("payout", {})
	if int(reward.get("stones", 0)) > 0:
		player.add_item("spirit_stone", int(reward["stones"]))
	if String(reward.get("item", "")) != "":
		player.add_item(String(reward["item"]), 1)
	if int(reward.get("renown", 0)) > 0:
		Renown.add(player, data, SeasonTasks.REGION, int(reward["renown"]))
	var favor := int(reward.get("favor_all", 0))
	if favor > 0:
		for npc in Npcs.in_region(npcs, data, SeasonTasks.REGION):
			if npc.id != player.id:
				npc_favor[npc.id] = clampi(int(npc_favor.get(npc.id, 0)) + favor, -100, 100)
	EventBus.season_tasks_done.emit(SeasonTasks.season_name(day), SeasonTasks.reward_text(data, day))


## SEASON-005: this season's village tasks as [{text, n, count, done}] (for the journal).
func season_tasks() -> Array[Dictionary]:
	return SeasonTasks.list(player, data, GameClock.total_days)


## WU-462: "" or the season's reward text once all tasks are done (for the journal), by today's season.
func season_reward_line() -> String:
	var tasks := season_tasks()
	if tasks.is_empty() or tasks.any(func(t: Dictionary) -> bool: return not bool(t["done"])):
		return ""
	return "The village thanks you for the %s: %s." % [SeasonTasks.season_name(GameClock.total_days), SeasonTasks.reward_text(data, GameClock.total_days)]


## WILD-016: the beast of the village hunt posted here today, "" when none is.
func village_hunt_quarry() -> String:
	if not _can_act() or not VillageHunt.active(data, current_region, GameClock.total_days, world_flags):
		return ""
	return VillageHunt.quarry(data, current_region, GameClock.total_days)


## WILD-016: join the village hunt (once a season): fight the in-season beast with the hunters beside you,
## its spoils twice over, +1 favor with every villager of the region.
func join_village_hunt() -> bool:
	EventBus.topic = "combat"
	var enemy_id := village_hunt_quarry()
	if enemy_id == "":
		EventBus.post("No hunt leaves from here today.", "warning")
		return false
	var region := current_region
	var day0 := GameClock.total_days
	var hunter := VillageHunt.hunter_of(npcs, data, region)
	EventBus.post(VillageHunt.notice(data, region, day0, npcs), "world")
	var before := player.inventory.duplicate()
	hunt_ally = VillageHunt.ally(player, data, float(VillageHunt.def(data, region)["bonus"]))
	var won := fight(enemy_id)
	hunt_ally = {}
	# The season's hunt is spent win or lose, and it takes its posted days (the fight's own time counts).
	VillageHunt.mark_done(world_flags, day0)
	if not _can_act():
		return false
	var extra := int(VillageHunt.def(data, region)["days"]) - (GameClock.total_days - day0)
	if extra > 0:
		_pass_time(extra)
	if won:
		Wildlife.record_hunt(player, enemy_id)
		Folk.record_news(world_flags, "village_hunt", String(data.enemies[enemy_id]["name"]).to_lower(), region, GameClock.total_days)
		_season_note("hunt", enemy_id, 1)
		var spoils := Wildlife.inventory_gain(before, player.inventory)
		for item_id: String in spoils:
			var n := int(spoils[item_id])
			player.add_item(item_id, n)
			spoils[item_id] = n * 2
			last_fight_spoils.append("+%d %s (the hunters' share)" % [n, Items.item_plural(data, String(item_id), n)])
		Wildlife.record_spoils(player, enemy_id, spoils)
		if not spoils.is_empty():
			EventBus.post("Shared with the hunters, the %s's spoils come twice over." % String(data.enemies[enemy_id]["name"]).to_lower(), "progress")
		for npc_id: String in npcs:
			if npcs[npc_id].alive and npcs[npc_id].home_region == region:
				var gain := 1 + (2 if hunter != null and npc_id == hunter.id else 0)
				npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + gain, -100, 100)
		EventBus.post("A share of the meat goes to the village. People remember it.", "world")
	else:
		EventBus.post("The beast breaks away; the hunters carry you home. The next hunt rides out next season.", "danger")
	EventBus.player_changed.emit()
	return won


## Fight an enemy from data/enemies.json.
func fight(enemy_id: String) -> bool:
	EventBus.topic = "combat"
	if not data.enemies.has(enemy_id):
		push_error("Unknown enemy '%s'" % enemy_id)
		return false
	return fight_enemy(data.enemies[enemy_id])


## Ready a combat talisman so it is burned automatically in the next fights.
func ready_talisman(item_id: String) -> void:
	EventBus.topic = "combat"
	if not _can_act():
		return
	var reason := CombatTalismans.ready_talisman(player, data, item_id)
	if reason != "":
		EventBus.post(reason, "warning")
	else:
		EventBus.post("You tuck %s into your sleeve, ready for battle." % Text.a(String(data.items[item_id].get("name", item_id))))
	EventBus.player_changed.emit()


func unready_talisman(item_id: String) -> void:
	EventBus.topic = "combat"
	if not _can_act():
		return
	if CombatTalismans.unready_talisman(player, item_id):
		EventBus.post("You put the %s away." % data.items.get(item_id, {}).get("name", item_id))
	EventBus.player_changed.emit()


## Fight any enemy dictionary in the enemies.json format. Returns true if the
## player won and is still alive.
func fight_enemy(enemy: Dictionary, start_hp: int = -1, prefix: String = "") -> bool:
	EventBus.topic = "combat"
	if not _can_act():
		return false
	devour_target = {}
	last_fight_spoils = PackedStringArray()
	last_fight_style_learned = ""
	var style_known_before := Combat.style_known(player, String(enemy.get("id", enemy.get("name", ""))))
	last_fight_companion = ""
	var allies: Array = []
	var companion_id := ""
	if not enemy.get("spar", false):
		var ally_id := Karma.strike_ally(player, npcs, data, current_region, String(enemy.get("id", "")))
		if ally_id != "":
			allies.append(Karma.ally_strike(player, npcs, data, ally_id))
		var aid_id := NpcClans.alliance_striker(npc_clans, npcs, data, current_region, world_flags, GameClock.total_days, String(enemy.get("id", "")), [ally_id, Folk.companion_today(player, GameClock.total_days)])
		if aid_id != "":
			var aid := NpcClans.alliance_strike(npc_clans, npcs, data, world_flags, GameClock.total_days, aid_id)
			if not aid.is_empty():
				allies.append(aid)
				EventBus.post(String(aid["text"]), "progress")
		companion_id = Folk.companion_today(player, GameClock.total_days)
		if companion_id != "" and npcs.has(companion_id) and npcs[companion_id].alive:
			allies.append(Folk.companion_strike(npcs, data, companion_id))
			last_fight_companion = npcs[companion_id].name
			EventBus.post("%s joins the fight at your side." % npcs[companion_id].name, "progress")
		else:
			companion_id = ""
		if not hunt_ally.is_empty():
			allies.append(hunt_ally)
	# win_chance rates a full-HP fight without allies; a wounded bout or an ally
	# strike makes that figure wrong, so the respawn lesson leaves it out then.
	var pre_odds := Combat.win_chance(player, data, enemy) if start_hp < 0 and allies.is_empty() else -1.0
	EventBus.combat_started.emit(enemy)
	var result := Combat.resolve(player, data, enemy, rng, allies, start_hp)
	if bool(result["victory"]):
		player.last_style = Techniques.fighting_style(player, data)
	last_fight_hp = int(result["player_hp"])
	last_fight_summary = Combat.summary(result, Combat.foe_name(enemy), pre_odds) if pre_odds >= 0.0 and not bool(enemy.get("friendly", false)) else ([] as Array[String])
	last_fight_playback = {"trace": result["trace"], "player_max": result["player_max_hp"], "enemy_max": result["enemy_max_hp"]}
	# The full blow-by-blow goes out with combat_finished; the log gets a summary.
	var lines: PackedStringArray = result["log"]
	if not (combat_report_shown and prefix != ""):
		EventBus.post(prefix + lines[0], "danger")
	var outcome := Combat.apply_outcome(player, data, enemy, result, world_flags, rng)
	if companion_id != "":
		var delta := Folk.finish_companion(player, npcs, npc_favor, data, rng, companion_id, bool(result["victory"]))
		EventBus.post("%s %s. (favor %+d)" % [npcs[companion_id].name, "is glad of the fight you won together" if delta >= 0 else "is hurt in the fight you lost", delta], "info")
	var rounds := int(result["rounds"])
	var summary := "%d/%d hp left" % [result["player_hp"], result["player_max_hp"]]
	if rounds == 0:
		summary = "defeated before it could strike, " + summary
	else:
		summary = "%d %s, %s" % [rounds, "round" if rounds == 1 else "rounds", summary]
	if not outcome["notes"].is_empty():
		summary += "; " + ", ".join(outcome["notes"])
	EventBus.post("%s (%s)" % [lines[-1], summary], "progress" if result["victory"] else "danger")
	if result["victory"]:
		var worth := {}
		for item_id in enemy.get("rewards", {}).get("items", {}):
			var price := Items.sell_price(data, String(item_id), price_season())
			if price > 0 and int(enemy["rewards"]["items"][item_id]) > 0:
				var count := int(enemy["rewards"]["items"][item_id])
				worth["+%d %s" % [count, Items.item_plural(data, String(item_id), count)]] = {"price": price, "count": count}
		for note in outcome["notes"]:
			if not String(note).begins_with("Burned:"):
				if worth.has(String(note)):
					last_fight_spoils.append("%s (sells for %d%s)" % [note, worth[note]["price"], " each" if int(worth[note]["count"]) > 1 else ""])
				else:
					last_fight_spoils.append(note)
		var stir_day := GameClock.total_days
		if _artifact_spoils_day != stir_day and not bool(enemy.get("friendly", false)):
			var stir := ArtifactFunctions.spoils_hint(player, data, enemy.get("rewards", {}).get("items", {}), world_flags)
			if stir != "":
				_artifact_spoils_day = stir_day
				last_fight_spoils.append(stir)
	var advice := Combat.loss_advice(player, data, enemy, result, outcome)
	if advice != "" and not result["victory"] and not bool(enemy.get("friendly", false)):
		advice += Guidance.fairer_fight_note(Guidance.fair_fights(player, data, world_flags, GameClock.total_days, current_region, npcs, npc_favor), String(enemy.get("name", "")))
	last_fight_friendly = bool(enemy.get("friendly", false))
	if last_fight_friendly:
		var days := int(data.family.get("mentorship", {}).get("spar", {}).get("cooldown_days", 0))
		advice = "" if result["victory"] else "No harm done. You can spar again in %d %s." % [days, "day" if days == 1 else "days"]
		last_fight_spoils = PackedStringArray()
	last_loss_advice = advice
	if advice != "" and not outcome["died"]:
		EventBus.post(advice, "danger")
	if result["victory"] and not outcome["died"] and Devouring.is_devourable(data, enemy):
		devour_target = enemy
	if not enemy.get("spar", false):
		LifeStats.add(player, "fights_won" if result["victory"] else "fights_lost")
		if result["victory"] and not bool(enemy.get("friendly", false)):
			var foe_key := String(enemy.get("id", enemy.get("name", "")))
			player.wins_by_foe[foe_key] = int(player.wins_by_foe.get(foe_key, 0)) + 1
		if not result["victory"] and not result.get("draw", false) and not result.get("escaped", false) and not bool(enemy.get("friendly", false)):
			var lost_key := String(enemy.get("id", enemy.get("name", "")))  # SIM-404
			player.losses_by_foe[lost_key] = int(player.losses_by_foe.get(lost_key, 0)) + 1
		if not result["victory"] and (result.get("draw", false) or result.get("escaped", false)) and not bool(enemy.get("friendly", false)):
			player.fought_foes[String(enemy.get("id", enemy.get("name", "")))] = true  # SIM-409
		if String(enemy.get("style", "")) != "" and not style_known_before and not bool(enemy.get("friendly", false)) \
				and Combat.style_known(player, String(enemy.get("id", enemy.get("name", "")))):
			if data.combat_styles.has(String(enemy["style"])):  # SIM-435
				last_fight_style_learned = String(enemy["style"])  # WU-866: the fight window offers the counter
		if result["victory"] and not bool(enemy.get("friendly", false)) and String(enemy.get("realm", "")) != "":
			world_flags[Guidance.beat_realm_flag(String(enemy["realm"]))] = true
	EventBus.combat_finished.emit(enemy.get("name", "enemy"), result["victory"], result["log"])
	var drained := 0 if outcome["died"] or bool(enemy.get("friendly", false)) else Equipment.drain_after_fight(player, data)
	if drained > 0:
		EventBus.post("Your weapon drinks %d %s of your life. %d years remain." % [drained, "year" if drained == 1 else "years", Cultivation.years_left(player, data)], "danger")
		if player.age_years() >= Cultivation.lifespan_years(player, data):
			_kill("Your weapon drinks the last of your years. You wither and die of old age at %d." % player.age_years())
			EventBus.player_changed.emit()
			return false
	if outcome["died"]:
		var fight_info := {"enemy_id": String(enemy.get("id", "")), "enemy_name": String(enemy.get("name", "enemy"))}
		if pre_odds >= 0.0:
			fight_info["win_chance"] = pre_odds
		_die_violently(outcome["cause"], fight_info)
		return false
	if result["victory"]:
		_try_tame(String(enemy.get("id", "")))
		if not enemy.get("spar", false) and not bool(enemy.get("friendly", false)):
			_artifact_pending += ArtifactFunctions.drink_first_win(player, data, String(enemy.get("id", "")), GameClock.total_days)
	_pass_time(outcome["days"])
	return bool(result["victory"]) and _can_act()


## Devour the cultivation of the cultivator just beaten (devour_target):
## qi, a big alignment drop and a chance of a heart demon (Devouring).
func devour() -> void:
	EventBus.topic = "combat"
	if not _can_act() or devour_target.is_empty():
		return
	var enemy := devour_target
	devour_target = {}
	var result := Devouring.devour(player, data, enemy, rng)
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	EventBus.post("You press your palm to the fallen %s's dantian and drink their cultivation dry: +%s qi. (Alignment %+d, now %s)" % [enemy.get("name", "cultivator"), Text.qi_amount(float(result["qi"])), result["alignment"], Alignment.tier_name(player.alignment, data)], "karma")
	_artifact_whisper("first_demonic_act")
	if result["stages"] > 0:
		EventBus.post("Your cultivation rises to %s!" % Cultivation.realm_label(player, data), "progress")
	if result["injury"] != "":
		EventBus.post("Their dying will takes root in your heart: you suffer %s." % Injuries.injury_name(data, result["injury"]), "danger")
	_pass_time(result["days"])


## A Beast Tamer who defeats a tameable beast tries to tame it (Beasts.try_tame).
func _try_tame(enemy_id: String) -> void:
	var tame := Beasts.try_tame(player, data, enemy_id, rng)
	if not tame["attempted"]:
		return
	var beast_name := Beasts.beast_name(data, tame["beast"])
	if tame["tamed"]:
		EventBus.post("The beaten %s lowers its head and accepts you as its master. It follows you now." % beast_name, "progress")
	else:
		EventBus.post("You try to tame the %s, but it tears free and flees." % beast_name)
	if tame["ranks_gained"] > 0:
		_post_rank_up(Beasts.PROFESSION, int(tame["ranks_gained"]))
	EventBus.player_changed.emit()


## Feed companion `beast_id` the best beast food you carry (BEAST-001d). Takes no time.
func feed_companion(beast_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var item_id := Beasts.best_food(player, data)
	var result := Beasts.feed(player, data, beast_id, item_id) if item_id != "" else {"ok": false, "reason": "You carry nothing your %s would eat." % Beasts.beast_name(data, beast_id)}
	if not result["ok"]:
		EventBus.post(result["reason"], "warning")
	else:
		EventBus.post("Your %s gobbles down %s. (+%d growth)" % [Beasts.beast_name(data, beast_id), Text.a(String(data.items[item_id].get("name", item_id))), result["xp"]])
		if result["levels"] > 0:
			EventBus.post("Your %s grows stronger: level %d!" % [Beasts.beast_name(data, beast_id), Beasts.level(player, data, beast_id)], "progress")
	EventBus.player_changed.emit()


## Release spirit beast companion `index` back to the wild.
func release_companion(index: int) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var released := Beasts.release(player, data, index)
	if released == "":
		EventBus.post("You have no such companion.", "warning")
	else:
		EventBus.post("You set your %s free. It looks back once before vanishing into the wild." % released)
	EventBus.player_changed.emit()


## Bind the Creation Artifact to an anchor place (data/regions.json "anchor_id").
func bind_anchor(anchor_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := CreationArtifact.bind_anchor(player, data, anchor_id)
	if result["ok"]:
		EventBus.post("The Creation Artifact hums as you bind its anchor to %s. You will return here if you fall." % CreationArtifact.anchor_name(data, anchor_id), "progress")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


func unbind_anchor(anchor_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	if CreationArtifact.unbind_anchor(player, anchor_id):
		EventBus.post("You release the anchor at %s." % CreationArtifact.anchor_name(data, anchor_id))
	EventBus.player_changed.emit()


## Feed spirit stones to the Creation Artifact for one more life.
func recharge_artifact() -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := CreationArtifact.recharge(player, data)
	if result["ok"]:
		EventBus.post("The artifact drinks %d spirit stones. Lives: %d." % [result["cost"], player.artifact_lives], "artifact")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Cultivate inside the artifact's Inner World for `days` of world time: the
## dilated inner days count for cultivation and age the body (InnerWorld).
func enter_inner_world(days: int) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	_start_time_skip()
	var result := InnerWorld.cultivate(player, data, days, Sects.cultivation_bonus(player, data))
	if not result["ok"]:
		_skip_before = {}
		EventBus.post(result["reason"], "warning")
		EventBus.player_changed.emit()
		return
	player.last_meditated_day = GameClock.total_days + days
	EventBus.post("You spend %s in the inner world while %s pass outside, and gather %d qi." % [Calendar.format_duration(result["inner_days"]), Calendar.format_duration(days), int(result["qi_gained"])], "progress")
	if result["stages_gained"] > 0:
		EventBus.post("Your cultivation rises to %s!" % Cultivation.realm_label(player, data), "progress")
	if result["at_bottleneck"]:
		EventBus.post("You have reached a bottleneck. Attempt a breakthrough to advance.", "warning")
	_pass_time(days, "In the inner world")


## Plant one carried herb in the artifact's spirit garden (ART-004). Takes no time.
func plant_in_garden(item_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := SpiritGarden.plant(player, data, item_id)
	if result["ok"]:
		EventBus.post("You plant %s in the spirit garden." % Text.a(String(data.items[item_id].get("name", item_id))))
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Harvest every ready plot of the spirit garden. Takes no time.
func harvest_garden() -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var gained := SpiritGarden.harvest(player, data, rng)
	if gained.is_empty():
		EventBus.post("Nothing in the spirit garden is ready yet.", "warning")
	else:
		var parts: PackedStringArray = []
		for item_id in gained:
			parts.append("%d %s" % [gained[item_id], Items.item_plural(data, item_id, gained[item_id])])
		EventBus.post("You harvest the spirit garden: %s." % ", ".join(parts), "progress")
	EventBus.player_changed.emit()


## Rent the region's field plot (FARM-001). Takes no time.
func rent_field() -> void:
	EventBus.topic = "trade"
	var place := FieldPlots.place_def(data, current_region)
	if not _can_act() or place.is_empty():
		return
	var result := FieldPlots.rent(player, current_region, place, GameClock.total_days)
	if result["ok"]:
		EventBus.post("You rent %s for %s (%d spirit stones)." % [place["display_name"], Calendar.format_duration(int(place["rent_days"])), int(place["rent"])], "trade")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Plant one carried herb in the region's rented field. Takes no time.
func plant_field(item_id: String) -> void:
	EventBus.topic = "trade"
	var place := FieldPlots.place_def(data, current_region)
	if not _can_act() or place.is_empty():
		return
	var result := FieldPlots.plant(player, data, place, FieldPlots.key(current_region, place), item_id, GameClock.total_days)
	if result["ok"]:
		EventBus.post("You plant %s in %s." % [Text.a(String(data.items[item_id].get("name", item_id))), place["display_name"]], "progress")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Water the region's field by hand (FARM-002): tomorrow counts as a rain day for its crops. Takes no time.
func water_field() -> void:
	EventBus.topic = "trade"
	var place := FieldPlots.place_def(data, current_region)
	if not _can_act() or place.is_empty():
		return
	var weather := Weather.of(data, current_region, GameClock.total_days)
	var result := FieldPlots.water(player, place, FieldPlots.key(current_region, place), GameClock.total_days, weather)
	EventBus.post("You carry water to %s." % place["display_name"] if result["ok"] else result["reason"], "progress" if result["ok"] else "warning")
	EventBus.player_changed.emit()


## Press qi into the region's field (FARM-004): its crops grow 2 days at once. Takes no time.
func nourish_field() -> void:
	EventBus.topic = "trade"
	var place := FieldPlots.place_def(data, current_region)
	if not _can_act() or place.is_empty():
		return
	var result := FieldPlots.nourish(player, data, place, FieldPlots.key(current_region, place), GameClock.total_days)
	if result["ok"]:
		var name: String = data.items.get(result["item"], {}).get("name", result["item"])
		var left := int(result["days_left"])
		EventBus.post("You press qi into the soil; the %s stirs (%s)." % [name, "ready now" if left <= 0 else "ready in %s" % Calendar.format_duration(left)], "progress")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Pay to enlarge the region's field once (FARM-002). Takes no time.
func expand_field() -> void:
	EventBus.topic = "trade"
	var place := FieldPlots.place_def(data, current_region)
	if not _can_act() or place.is_empty():
		return
	var result := FieldPlots.expand(player, place, FieldPlots.key(current_region, place), GameClock.total_days)
	if result["ok"]:
		EventBus.post("You pay %d spirit stones to clear more ground: %s now has %d plots." % [int(place["expand_cost"]), place["display_name"], int(place["max_plots"])], "trade")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Harvest every ripe crop in the region's field. Takes no time.
func harvest_field() -> void:
	EventBus.topic = "trade"
	var place := FieldPlots.place_def(data, current_region)
	if not _can_act() or place.is_empty():
		return
	var result := FieldPlots.harvest(player, place, FieldPlots.key(current_region, place), rng)
	if result["ok"]:
		var parts: PackedStringArray = []
		for item_id in result["items"]:
			var tended_note := ", well tended, +%d" % int(place.get("tended_bonus", FieldPlots.DEFAULT_TENDED_BONUS)) if (result["tended"] as Dictionary).has(item_id) else ""
			parts.append("%d %s%s" % [result["items"][item_id], Items.item_plural(data, item_id, result["items"][item_id]), tended_note])
		LifeStats.add(player, "harvests", int(result.get("crops", 0)))
		EventBus.post("You harvest %s: %s." % [place["display_name"], ", ".join(parts)], "progress")
		if not (result["orphaned"] as Array).is_empty():
			EventBus.post("Some of the crop was an odd, forgotten strain; you salvage a single herb of it.", "info")
	else:
		EventBus.post("Nothing in the field is ready yet.", "warning")
	EventBus.player_changed.emit()


## Feed items (spirit stones, treasures) to the Creation Artifact for energy.
func feed_artifact(item_id: String, quantity: int = 1) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := ArtifactFunctions.feed(player, data, item_id, quantity, GameClock.total_days)
	if result["ok"]:
		EventBus.post("The artifact devours %d %s. (+%d energy, %d total)" % [quantity, Items.item_plural(data, item_id, quantity), result["energy"], player.artifact_energy], "artifact")
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Spend artifact energy to unseal a function (data/artifact.json "functions").
func unlock_artifact_function(function_id: String) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := ArtifactFunctions.unlock(player, data, function_id, world_flags)
	if result["ok"]:
		var def := ArtifactFunctions.get_def(data, function_id)
		EventBus.post("A seal on the Creation Artifact shatters: %s. %s" % [def.get("name", function_id), def.get("description", "")], "progress")
		if String(def.get("flavor", "")) != "":
			EventBus.post(String(def["flavor"]))
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Move items into the artifact's storage space (kept even through death).
func store_in_artifact(item_id: String, quantity: int = 1) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := ArtifactFunctions.store(player, data, item_id, quantity)
	if result["ok"]:
		EventBus.post("You tuck %d %s away inside the artifact." % [quantity, Items.item_plural(data, item_id, quantity)])
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


## Take items back out of the artifact's storage space.
func retrieve_from_artifact(item_id: String, quantity: int = 1) -> void:
	EventBus.topic = "cultivation"
	if not _can_act():
		return
	var result := ArtifactFunctions.retrieve(player, item_id, quantity)
	if result["ok"]:
		EventBus.post("You draw %d %s out of the artifact." % [quantity, Items.item_plural(data, item_id, quantity)])
	else:
		EventBus.post(result["reason"], "warning")
	EventBus.player_changed.emit()


# --- Save data ---------------------------------------------------------------

func to_save_dict() -> Dictionary:
	return {
		"player": player.to_dict(),
		"world_flags": world_flags.duplicate(),
		"contest_run": contest_run.duplicate(),  # SIM-422: optional, {} when none
		"auctions": auctions.duplicate(true),
		"world_events": world_events.duplicate(true),
		"region": current_region,
		"npcs": Npcs.to_dict(npcs),
		"npc_favor": npc_favor.duplicate(),
		"clan": clan.to_dict() if clan != null else {},
		"npc_clans": NpcClans.to_dict(npc_clans),
		"clock": GameClock.to_dict(),
		"buy_hints": buy_hints.duplicate(true),  # SHOP-004
		# 64-bit ints do not survive JSON floats, so store them as strings.
		"rng_seed": str(rng.seed),
		"rng_state": str(rng.state),
	}


## SHOP-004: sanitised `buy_hints` from a save (region id -> up to BUY_HINTS_PER_REGION known item ids).
func _load_buy_hints(raw: Variant) -> Dictionary:
	var out := {}
	if not raw is Dictionary:
		return out
	for region: Variant in raw:
		if not data.regions.has(String(region)) or not raw[region] is Array:
			continue
		var list: Array = []
		for item: Variant in raw[region]:
			if data.items.has(String(item)) and not list.has(String(item)) and list.size() < BUY_HINTS_PER_REGION:
				list.append(String(item))
		if not list.is_empty():
			out[String(region)] = list
	return out


func load_save_dict(d: Dictionary) -> void:
	_practice_days = {}  # LOG-009
	_practice_month = -1
	_forecast_seen = {}
	player = CharacterData.from_dict(d.get("player", {}))
	_announced_tier = Alignment.tier_name(player.alignment, data)
	_sync_announced_rank()
	if not d.get("player", {}).has("known_recipes"):
		Alchemy.grant_rank_recipes(player, data)  # saves from before recipe learning
	CreationArtifact.ensure(player, data)
	_reset_artifact_line()
	buy_hints = _load_buy_hints(d.get("buy_hints", {}))  # SHOP-004: optional key, old saves load with {}
	world_flags = d.get("world_flags", {})
	contest_run = d.get("contest_run", {})
	Effects.migrate_legacy_timed(world_flags, int(d.get("clock", {}).get("total_days", 0)))
	auctions = d.get("auctions", {})
	world_events = []
	for instance in d.get("world_events", []):
		if instance is Dictionary and data.world_events.has(String(instance.get("id", ""))):
			world_events.append({"id": String(instance["id"]), "region": String(instance.get("region", "")), "start_day": int(instance.get("start_day", 0)), "end_day": int(instance.get("end_day", 0)), "done": bool(instance.get("done", false)), "activity_done": bool(instance.get("activity_done", false))})
	current_region = d.get("region", data.start_region)
	last_arrival_first_visit = false
	npcs = Npcs.from_dict(d.get("npcs", {}))
	Npcs.ensure_all(npcs, data, rng)
	Npcs.bury_deed_victims(npcs, data, world_flags)  # SIM-354: older saves with villager_dead (pre-C-576 Tian is new and alive)
	FolkNews.remember_realms(player, data, npcs)  # FOLK-053: old saves start from the current realms
	Npcs.ensure_eligible(npcs, data, rng, Children.descendants(player, npcs))
	npc_favor = {}
	for npc_id in d.get("npc_favor", {}):
		npc_favor[npc_id] = int(d["npc_favor"][npc_id])
	var saved_clan: Dictionary = d.get("clan", {})
	clan = ClanData.from_dict(saved_clan) if not saved_clan.is_empty() else null
	if clan != null and clan.seat == "":
		Clans.move_seat(clan, player.abode, data)
	npc_clans = NpcClans.from_dict(d.get("npc_clans", {}))
	if player.visited_regions.is_empty():
		Exploration.visit(player, current_region)  # older saves (TRAV-001)
		Exploration.backfill_visited(player, data, npcs)  # and their other haunts (TRAV-003)
	# A save from before GUIDE-008 has no notice flags: mark what it already
	# qualifies for as seen, quietly, so loading never floods the log (RV-010).
	if not world_flags.keys().any(func(k: Variant) -> bool: return String(k).begins_with("notice_")):
		for notice in Guidance.unlock_notices(player, data, world_flags, npcs, clan):
			world_flags["notice_" + String(notice["id"])] = true
	NpcClans.ensure(npc_clans, npcs, data, rng)  # older saves gain the clans
	if player.rival == "" or not npcs.has(player.rival):
		Rivals.spawn(player, npcs, data, rng, data.start_region)  # older saves gain a rival
	dialogue_npc = ""
	dialogue_node = ""
	dialogue_event = ""
	pending_event = ""  # a loaded game never replays the intro event
	pending_encounter = ""
	last_explore_look = ""
	pending_cast = {}
	pending_threat = ""
	if not data.regions.has(current_region):
		current_region = data.start_region
	GameClock.from_dict(d.get("clock", {}))
	EventBus.clear_history()
	load_recap = Guidance.recap(player, data, world_flags, GameClock.total_days, current_region, hint_density(), npcs, world_events, clan)
	for line in load_recap:
		EventBus.post(line, "info")
	rng.seed = String(d.get("rng_seed", "0")).to_int()
	rng.state = String(d.get("rng_state", "0")).to_int()
	# Milestones reached before this save (or before GOAL-001) are awarded silently, so
	# loading never re-announces them; every earned one is re-synced to Steam (idempotent).
	Wildlife.backfill_trails(player, data, world_flags)  # pre-WILD-021 saves
	LifeStats.backfill(player, data, world_flags)
	Milestones.award(player, data, world_flags, clan, GameClock.total_days)
	for id in player.milestones:
		Platform.unlock_achievement(String(id))
	EventBus.session_started.emit()
	EventBus.player_changed.emit()


# --- Internals ---------------------------------------------------------------

func letter_request(npc_id: String) -> Dictionary:
	return Letters.open_request(player, npc_id, GameClock.total_days)


## SIM-401: the gender of NPC `npc_id` ("" when unknown).
func _gender_of(npc_id: String) -> String:
	var n: CharacterData = npcs.get(npc_id)
	return n.gender if n != null else ""


func check_letter_request(npc_id: String) -> String:
	var npc: CharacterData = npcs.get(npc_id)
	if npc == null or not npc.alive:
		return "They are gone."
	var npc_region := Npcs.region_of(npc, data)
	if npc_region != current_region:
		return "%s %s in %s; give it to %s in person." % [Text.they(npc.gender).capitalize(), Text.third("are", "is", npc.gender), String(data.regions.get(npc_region, {}).get("name", npc_region)), Text.them(npc.gender)]
	return Letters.check_answer(player, data, npc_id, GameClock.total_days)


## Gives a letter's asked-for items to the NPC in person (LETTER-003). Takes no time.
func answer_letter_request(npc_id: String) -> void:
	if not _can_act() or check_letter_request(npc_id) != "":
		return
	var req := letter_request(npc_id)
	var item_name := Letters._item_name(data, String(req["item"]))
	var result := Letters.answer(player, data, npc_id, GameClock.total_days, world_flags)
	if not result["ok"]:
		return
	var before := _rival_attitude()
	npc_favor[npc_id] = clampi(int(npc_favor.get(npc_id, 0)) + int(result["favor"]), 0, 100)
	_post_attitude_change(before)
	var notes: PackedStringArray = [_favor_text(npc_id)]
	notes.append_array(result["notes"])
	if Folk.is_folk_source(String(req.get("source", "letter"))):
		EventBus.post("You give %s %d %s. (%s)" % [npcs[npc_id].name, int(req["count"]), Items.item_plural(data, String(req["item"]), int(req["count"])), ", ".join(notes)], "progress")
	else:
		EventBus.post("You give %s the %s %s asked for. (%s)" % [npcs[npc_id].name, item_name, Text.they(npcs[npc_id].gender), ", ".join(notes)], "progress")
	EventBus.player_changed.emit()


func _can_act() -> bool:
	if not contest_run.is_empty() and not _contest_busy:  # SIM-422: only next bout / withdraw mid-contest
		EventBus.post("The contest is still under way.", "warning")
		return false
	if player != null and player.ascended:
		EventBus.post("You have ascended.", "warning")
		return false
	return player != null and player.alive


## Advance the clock. A non-empty `skip_title` (e.g. "Meditating") also emits
## EventBus.time_skipped with a summary against _start_time_skip()'s snapshot.
func _pass_time(days: int, skip_title: String = "", summary_days: int = -1) -> void:
	var posted_before := EventBus.posted_count
	var age_before := player.age_days if player != null else 0
	last_digest = {}
	GameClock.advance(days)
	_artifact_wakes()
	_flush_practice_month()
	_post_season_digest()
	_record_festival_seen()
	_post_season_ending()
	_post_reminders()
	_record_digest(days, EventBus.posted_count - posted_before)
	if player != null and _month_of(player.age_days) > _month_of(age_before):
		SaveManager.autosave()
	if skip_title != "" and _can_act() and not _skip_before.is_empty():
		var shown_days := summary_days if summary_days > 0 else days  # SECT-057: a trip's summary spans all its days
		var summary := TimeSkip.summarize(skip_title, shown_days, _skip_before, TimeSkip.snapshot(player),
				Cultivation.realm_label(player, data), EventBus.posted_count - posted_before,
				TimeSkip.progress_line(player, data, last_cultivate_density) if TimeSkipOverlay.QI_TITLES.has(skip_title) else "")
		if not _skip_lend.is_empty():
			summary = TimeSkip.lend_summary(summary, String(_skip_lend["name"]), String(_skip_lend["verb"]), String(_skip_lend["npc_id"]))
		if not _skip_tea.is_empty():
			summary = TimeSkip.tea_summary(summary, String(_skip_tea["name"]), String(_skip_tea["npc_id"]))
		if not _skip_deed.is_empty():
			summary = TimeSkip.deed_summary(summary, String(_skip_deed["name"]), String(_skip_deed["result"]), _skip_deed["notes"], data)
		EventBus.time_skipped.emit(shown_days, summary)
	_skip_deed = {}
	_skip_lend = {}
	_skip_tea = {}
	_skip_before = {}
	EventBus.player_changed.emit()


## ART-009: the artifact drinks the player's growth. LOG-007: no weekly energy line; a rise adds "The artifact
## drinks deep" to its progress line, else one "grows warmer" line per 25 energy crossed, 30 days apart, and one hum per newly unsealable function.
func _artifact_wakes(extra: int = 0) -> void:
	if player == null or not player.alive:
		return
	var rose := player.realm_index != int(player.artifact_marks.get("realm", player.realm_index)) \
			or player.stage != int(player.artifact_marks.get("stage", player.stage))
	var drunk := ArtifactFunctions.drink_progress(player, data, GameClock.total_days)
	_artifact_pending += extra + drunk
	var today := GameClock.total_days
	if _artifact_pending > 0:
		# LOG-007: a stage/realm rise carries the drink on its own progress line; otherwise only a crossing line.
		var last := EventBus.history[-1] if not EventBus.history.is_empty() else {}
		if rose and drunk > 0 and String(last.get("text", "")).begins_with("Your cultivation rises to") \
				and String(last.get("category", "")) == "progress":
			EventBus.replace_last("%s The artifact drinks deep (+%d)." % [String(last["text"]), _artifact_pending], "progress")
			_artifact_pending = 0
		else:
			var line := ArtifactFunctions.energy_line(player.artifact_energy - _artifact_pending, player.artifact_energy, _artifact_line_day, today)
			if line != "":
				_artifact_line_day = today
				EventBus.post(line, "artifact")
				_artifact_pending = 0
	for function_id in ArtifactFunctions.ready_to_unseal(player, data, world_flags):
		var flag := "artifact_hum_" + function_id
		if not world_flags.get(flag, false):
			world_flags[flag] = true
			EventBus.post("The artifact hums: %s can be unsealed (O)." % ArtifactFunctions.function_name(data, function_id), "artifact")
			_artifact_whisper("ready_to_unseal")


## ART-010: the artifact speaks once per moment per life, in its own log category.
func _artifact_whisper(moment: String) -> void:
	var line := ArtifactWhispers.speak(player, data, moment, rng)
	if line != "":
		EventBus.post(line, "artifact")


var _artifact_pending := 0
var _artifact_line_day := -1
var _artifact_spoils_day := -1


## ART-009: a new or loaded session starts with no folded energy gains from the previous one.
func _reset_artifact_line() -> void:
	_artifact_pending = 0
	_artifact_line_day = -1
	_artifact_spoils_day = -1


## SEASON-001: on the first pass into a new season post its name and a short digest, once per season (world flag).
@warning_ignore("integer_division")
func _post_season_digest() -> void:
	if player == null or not player.alive:
		return
	var today := GameClock.total_days
	var idx := today / (Calendar.DAYS_PER_MONTH * 3)
	if not world_flags.has("season_digest_idx"):
		world_flags["season_digest_idx"] = idx  # a fresh game or an older save: no backlog
		return
	if idx <= int(world_flags["season_digest_idx"]):
		return
	world_flags["season_digest_idx"] = idx
	EventBus.post("%s begins." % Calendar.season_of(today), "world")
	for line in Guidance.season_digest(player, data, world_flags, today, current_region):
		if not _forecast_worth_posting(line):
			continue
		EventBus.post(line, "world")


## LOG-004: a "Expect mostly <w> weather in <Region>." line reaches the log only when it differs from the last forecast
## posted for that region or is rain/snow/storm; any other line passes. Records the forecast it lets through.
func _forecast_worth_posting(line: String) -> bool:
	if not line.begins_with(Guidance.FORECAST_PREFIX):
		return true
	var key := "forecast_%s" % current_region
	var kind := Guidance.forecast_kind(line)
	var changed := String(world_flags.get(key, "")) != kind
	world_flags[key] = kind
	return changed or Guidance.is_bad_weather(kind)


## SEASON-004: ending a day in the region of an active festival counts as having seen it this year.
func _record_festival_seen() -> void:
	if player == null:
		return
	for inst: Dictionary in world_events:
		var eid := String(inst.get("id", ""))
		if WorldEvents.is_festival(data, eid) and String(inst.get("region", "")) == current_region:
			world_flags[Guidance.seen_key(eid)] = Calendar.year_of(GameClock.total_days)


## SEASON-003: within three days of a season's end post what leaves with it, once per season (world flag).
@warning_ignore("integer_division")
func _post_season_ending() -> void:
	if player == null or not player.alive:
		return
	var today := GameClock.total_days
	var idx := today / (Calendar.DAYS_PER_MONTH * 3)
	if int(world_flags.get("season_ending_idx", -1)) >= idx:
		return
	var line := Guidance.season_ending(player, data, today, world_flags, current_region)
	if line == "":
		return
	world_flags["season_ending_idx"] = idx
	EventBus.post(line, "world")


## CAL-003: once per day reached, tell the player what happens tomorrow (not saved).
var _last_reminder_day := -1
## LOG-009: boost kind -> day it was last forecast in the log (not saved).
var _forecast_seen: Dictionary = {}
## LOG-009: practice days per style name this calendar month, folded into one line at month end (not saved).
var _practice_days: Dictionary = {}
var _practice_month := -1


func _post_reminders() -> void:
	if player == null or not player.alive:
		return
	var today := GameClock.total_days
	if today == _last_reminder_day:
		return
	_last_reminder_day = today
	VillageCalendar.prune_marks(player, today)
	var omen := today_omen()
	var omen_line := ""
	if Almanac.worth_logging(omen, player, data, today) and not Almanac.forecast_told(_forecast_seen, omen, today):  # SIM-211
		omen_line = Almanac.line(omen, Almanac.salt_of(player), today)  # CAL-011
	# LOG-003: tomorrow's omen only reaches the log when an open season task depends on it (Today and the journal show it anyway).
	var tomorrow := today_omen(1)
	if not Almanac.matters_for_tasks(tomorrow, player, data, today + 1, current_region) or Almanac.same_omen(omen, tomorrow):  # LOG-008
		tomorrow = {}
	if not tomorrow.is_empty():  # LOG-009: one forecast per boost kind per week (SIM-211)
		var fkey := Almanac.boost_key(tomorrow)
		if Almanac.forecast_recent(_forecast_seen, fkey, today):
			tomorrow = {}
		else:
			_forecast_seen[fkey] = today
	var reminders := VillageCalendar.reminders(data, npcs, npc_favor, world_events, current_region, today, player, world_flags, tomorrow, {}, true)
	for e in VillageCalendar.dawn_lines(VillageCalendar.mark_lines(player, today), omen_line, reminders):  # LOG-001
		EventBus.post(String(e["text"]), String(e["category"]), "", true)
	var market_today := VillageCalendar.market_today_log_line(data, current_region, today, player)  # SIM-252
	if market_today != "":
		EventBus.post(market_today, "world", "", true)


## Folds the posts made during a 5+ day action into last_digest (DAY-001).
func _record_digest(days: int, posted: int) -> void:
	if days < DayDigest.MIN_DAYS or posted <= 0:
		return
	var entries: Array[Dictionary] = []
	var hist := EventBus.history
	for i in range(maxi(0, hist.size() - posted), hist.size()):
		entries.append({"text": hist[i]["text"], "category": hist[i]["category"]})
	var lines := DayDigest.summarize(entries, days)
	if not lines.is_empty():
		last_digest = {"days": days, "lines": lines}


@warning_ignore("integer_division")
static func _month_of(age_days: int) -> int:
	return age_days / Calendar.DAYS_PER_MONTH


## Posts the rank-up line, then what the new rank opens (PROF-008). `ranks_gained` is how many
## ranks the action just added, so a jump over a rank names the recipes of every rank it passed (PROF-010).
func _post_rank_up(prof_id: String, ranks_gained: int = 1) -> void:
	EventBus.post("You are now %s!" % Text.a(Professions.rank_title(player, data, prof_id)), "progress")
	var extra := Professions.rank_up_line(player, data, prof_id, Professions.rank_of(player, prof_id) - ranks_gained)
	if extra != "":
		EventBus.post(extra, "progress")


## Remember the player's numbers before a long action (see _pass_time).
func _start_time_skip() -> void:
	_skip_before = TimeSkip.snapshot(player)


## Awards and announces any newly reached milestones (GOAL-001). Runs on player_changed.
func check_milestones() -> void:
	if player == null:
		return
	for def in Milestones.award(player, data, world_flags, clan, GameClock.total_days):
		EventBus.post("Milestone: %s. %s" % [def["name"], def.get("description", "")], "progress")
		Platform.unlock_achievement(String(def["id"]))
		EventBus.milestone_reached.emit(String(def["id"]), String(def["name"]))


## FOLK-007: the generated villagers whose favor you track, minus your family.
func _friend_ids() -> Array:
	var ids: Array = []
	for id: String in npc_favor:
		var c: CharacterData = npcs.get(id)
		if c == null or data.npcs.has(id) or player.spouses.has(id) or player.children.has(id) or player.parents.has(id):
			continue
		ids.append(id)
	ids.sort()
	return ids


## FOLK-007: a one-time line and small gift the first time a villager's favor reaches each friendship tier.
func check_friendships() -> void:
	if player == null or data.family.get("folk_tiers", []).is_empty():
		return
	var ids := _friend_ids()
	if not player.folk_tiers_seeded:
		# Old save (or first check): record current tiers silently so nothing bursts out.
		for id: String in ids:
			player.folk_tier_seen[id] = maxi(int(player.folk_tier_seen.get(id, -1)), Folk.tier_index(data, int(npc_favor.get(id, 0))))
		player.folk_tiers_seeded = true
		return
	for id: String in data.npcs:
		if not Folk.lessons_of(data, id).is_empty():
			_teach_lessons(id)
	for hit in Folk.new_tiers(data, player.folk_tier_seen, npc_favor, ids):
		var tier: Dictionary = data.family["folk_tiers"][int(hit["tier"])]
		var npc: CharacterData = npcs[hit["id"]]
		player.folk_tier_seen[hit["id"]] = int(hit["tier"])
		EventBus.friend_tier_up.emit(String(hit["id"]), int(hit["tier"]))  # GFX-225
		if tier.has("line"):
			EventBus.post(String(tier["line"]).replace("{name}", npc.name), "social")
			EventBus.friendship_reached.emit(String(hit["id"]), "%s: %s" % [npc.name, String(tier["name"])])
		if tier.has("gift"):
			player.add_item(String(tier["gift"]["item"]), int(tier["gift"]["count"]))
	_check_named_tiers()


## WU-589: named villagers (data/npcs.json) cross friendship tiers too: hearts and the "<name>: <tier>" banner,
## no parcel or line (those are for generated villagers). A villager first seen here is recorded silently.
func _check_named_tiers() -> void:
	var tiers: Array = data.family.get("folk_tiers", [])
	for id: String in data.npcs:
		var c: CharacterData = npcs.get(id)
		if c == null or not npc_favor.has(id) or player.spouses.has(id) or player.children.has(id) or player.parents.has(id):
			continue
		var t := Folk.tier_index(data, int(npc_favor[id]))
		if not player.folk_tier_seen.has(id):
			player.folk_tier_seen[id] = t
		elif t > int(player.folk_tier_seen[id]):
			player.folk_tier_seen[id] = t
			EventBus.friend_tier_up.emit(id, t)
			EventBus.friendship_reached.emit(id, "%s: %s" % [c.name, String(tiers[t]["name"])])


## WU-418: number of friendship tiers (hearts shown in the villager menu).
func friendship_tier_count() -> int:
	return data.family.get("folk_tiers", []).size()


## WU-418: filled hearts for a villager: tier index + 1 (0 below the first tier).
func friendship_hearts(npc_id: String) -> int:
	return Folk.tier_index(data, int(npc_favor.get(npc_id, 0))) + 1


## FOLK-007: "Friend", "Close friend"... for the UI; "" when below the first tier.
func friendship_label(npc_id: String) -> String:
	return Folk.tier_name(data, int(npc_favor.get(npc_id, 0)))


## Announces each newly available feature once (GUIDE-008). Runs on player_changed.
func check_unlock_notices() -> void:
	if player == null:
		return
	for notice in Guidance.unlock_notices(player, data, world_flags, npcs, clan):
		world_flags["notice_" + String(notice["id"])] = true
		EventBus.post(String(notice["text"]), "progress")
		EventBus.last_notice_id = String(notice["id"])
		EventBus.feature_unlocked.emit(String(notice["text"]))
		EventBus.last_notice_id = ""


func _store_year_snapshot() -> void:
	player.year_start_stats = player.life_stats.duplicate()
	player.year_start_realm = Cultivation.realm_label(player, data)
	player.year_start_year = Calendar.year_of(GameClock.total_days)


## Sums up the year that just ended (YEAR-001). A save from before the snapshot
## existed only stores one.
func _on_year_changed(year: int) -> void:
	if not _can_act():
		return
	if player.year_start_realm != "":
		var lines := LifeStats.year_summary(player.year_start_stats, player.life_stats, player.year_start_realm, Cultivation.realm_label(player, data))
		var rival_line := Rivals.year_line(player, Rivals.rival_of(player, npcs), world_flags)
		if rival_line != "":
			lines.append(rival_line)  # last, so it never pushes out the realm line
		for line in lines:
			EventBus.post(line, "progress", "life")
		EventBus.year_reviewed.emit(year, lines, player.year_start_year)
	_store_year_snapshot()


## SEASON-012: remembers life_stats at the start of a season.
func _store_season_snapshot() -> void:
	player.season_start_stats = player.life_stats.duplicate()
	player.season_start_day = GameClock.total_days
	player.season_start_sets = player.seasons_completed.size()


## SEASON-012: looks back when a season ends. Only the last season ended is reviewed after a long skip.
func _review_season_if_changed() -> void:
	var now := GameClock.total_days
	if player.season_start_day < 0:
		_store_season_snapshot()
		return
	var ended_day := player.season_start_day
	if Calendar.season_of(ended_day) == Calendar.season_of(now) and Calendar.year_of(ended_day) == Calendar.year_of(now):
		return
	# the season that ended last: the one before today's
	var last_ended := now - Calendar.day_of(now) - (Calendar.month_of(now) - 1) % 3 * Calendar.DAYS_PER_MONTH - 1
	var extras := {}  # WU-534: the coming festival rides on the kickoff ("Coming up"), named once
	var tasks := SeasonTasks.tasks_for(data, last_ended)
	if not tasks.is_empty() and String(player.season_tasks.get("season_key", "")) == SeasonTasks.season_key(last_ended):
		var progress: Dictionary = player.season_tasks.get("progress", {})
		var done := 0
		for t: Dictionary in tasks:
			if int(progress.get(String(t["id"]), 0)) >= int(t["count"]):
				done += 1
		extras["tasks_done"] = done
		extras["tasks_total"] = tasks.size()
	elif not tasks.is_empty():
		extras["tasks_done"] = 0
		extras["tasks_total"] = tasks.size()
	extras["project_line"] = SeasonTasks.project_recap_line(data, player.season_start_sets, player.seasons_completed.size())
	var recap_rng := RandomNumberGenerator.new()  # own stream: wording must not shift GameState.rng
	recap_rng.seed = hash([now, rng.seed])
	var lines := LifeStats.season_summary(player.season_start_stats, player.life_stats, extras, data, recap_rng)
	for line in lines:
		EventBus.post(line, "progress")
	var new_year := Calendar.year_of(now) != Calendar.year_of(last_ended)
	if not new_year:
		EventBus.season_reviewed.emit(Calendar.season_of(last_ended), Calendar.year_of(last_ended), lines)
	_store_season_snapshot()
	_announce_season_start(now)


## SEASON-013: after the recap, the new season's kickoff lines.
func _announce_season_start(now: int) -> void:
	var lines := SeasonTasks.kickoff_lines(data, now, current_region)
	if lines.is_empty():
		return
	EventBus.season_began.emit(Calendar.season_of(now), Calendar.year_of(now), lines)


func _on_days_advanced(days: int) -> void:
	if not _can_act():
		return
	_review_season_if_changed()
	Guidance.note_court_watch(world_flags, npc_favor, GameClock.total_days)  # SIM-322
	Guidance.note_child_hint(player, data, npcs, world_flags, GameClock.total_days, npc_favor)  # SIM-325
	var outing_notice := Sects.outing_line(player, data, GameClock.total_days)  # SECT-055: once a year
	if outing_notice != "" and int(world_flags.get("outing_noted_year", -1)) != Calendar.year_of(GameClock.total_days):
		world_flags["outing_noted_year"] = Calendar.year_of(GameClock.total_days)
		EventBus.post("A notice from the sect: " + outing_notice, "info", "sect")
		EventBus.sect_notice.emit(outing_notice)
	var year_end_notice := Sects.year_end_line(player, data, GameClock.total_days)  # SECT-058
	if year_end_notice != "" and int(world_flags.get("year_end_noted_year", -1)) != Calendar.year_of(GameClock.total_days):
		world_flags["year_end_noted_year"] = Calendar.year_of(GameClock.total_days)
		EventBus.post("A notice from the sect: " + year_end_notice, "info", "sect")
		EventBus.sect_notice.emit(year_end_notice)
	for call_row in Deeds.regular_calls_due(player, data, world_flags, GameClock.total_days - days, GameClock.total_days, current_region):  # SIM-439
		EventBus.post(String(call_row["text"]), "info", "world")
	var action_topic := EventBus.topic
	EventBus.topic = "cultivation"
	var age_before := player.age_days
	player.age_days += days
	var spouse_favor := Family.spouse_favor_gain(data, age_before, player.age_days)
	if spouse_favor > 0:
		for spouse_id in player.spouses:
			var spouse: CharacterData = npcs.get(spouse_id)
			if spouse != null and spouse.alive:
				npc_favor[spouse_id] = Family.add_spouse_favor(data, int(npc_favor.get(spouse_id, 0)), spouse_favor)
	Karma.decay(player, data, Karma.decay_amount(data, age_before, player.age_days))
	var drift := Bloodlines.drift_amount(player, data, age_before, player.age_days)
	if drift != 0:
		Alignment.shift(player, data, drift)
		EventBus.post("The %s in your veins stirs; your heart shifts (alignment %+d)." % [Bloodlines.bloodline_name(data, player.bloodline), drift], "karma")
	for injury_id in Injuries.pass_days(player, days):
		EventBus.post("Your %s has healed." % Injuries.injury_name(data, injury_id), "progress")
	var lapsed_bounty := "" if _bounty_fight else Bounties.expire(player, data, GameClock.total_days)
	if lapsed_bounty != "":
		var lapsed_enemy: String = Bounties.def_of(data, lapsed_bounty).get("enemy", "")
		EventBus.post("Your bounty on the %s has lapsed." % data.enemies.get(lapsed_enemy, {}).get("name", lapsed_enemy), "info")
	for buff_name in Buffs.pass_days(player, days):
		EventBus.post("The power of your %s fades." % buff_name)
	var weather_of := func(region_id: String, day: int) -> String: return Weather.of(data, region_id, day)
	for ready in FieldPlots.advance(player, data, days, GameClock.total_days, weather_of):
		var ready_region := ready.get_slice(":", 0)
		var ready_item := ready.substr(ready_region.length() + 1)
		EventBus.post("Your %s in %s is ready." % [data.items.get(ready_item, {}).get("name", ready_item), FieldPlots.place_def(data, ready_region).get("display_name", "the field")], "progress")
	for item_id in SpiritGarden.advance(player, data, days):
		EventBus.post("The %s in your spirit garden is ready to harvest." % data.items.get(item_id, {}).get("name", item_id), "progress")
	var season_line := Exploration.season_news(player, data, GameClock.total_days - days, GameClock.total_days)
	if season_line != "":
		EventBus.post(season_line, "info")
	EventBus.topic = "family"
	# NPCs the player knows (favor) or married never marry off-screen.
	var reserved := npc_favor.duplicate()
	for spouse_id in player.spouses:
		reserved[spouse_id] = true
	for milestone in Children.milestone_lines(player, npcs, data, days, world_flags, GameClock.total_days - days):  # SIM-331: the children are aged by Npcs.simulate below
		EventBus.post(String(milestone["text"]), "family")
		Children.note_milestone(world_flags, String(milestone["text"]), int(milestone["day"]))
	var line_ids := {}  # SIM-342: the player's descendants, exempt from the population cap
	for descendant_id in Children.descendants(player, npcs):
		line_ids[descendant_id] = true
	for event in Npcs.simulate(npcs, data, days, rng, reserved, world_flags, FriendAid.hold_ids(npcs, data, npc_favor, world_flags, GameClock.total_days), line_ids):
		var grand: CharacterData = npcs.get(String(event.get("child_id", ""))) if String(event.get("kind", "")) == "birth" else null
		if grand != null and not player.children.has(grand.id) and (grand.parents.any(func(pid: String) -> bool: return line_ids.has(pid))):
			var line := _grandchild_line(npcs[String(event["npc_id"])], grand)
			if line != "":
				EventBus.post(line, "family")
				Children.note_milestone(world_flags, line, GameClock.total_days)
				continue
		if String(event.get("kind", "")) == "aid_thanks":  # FOLK-056
			FriendAid.queue_thanks(player, data, npcs[String(event["npc_id"])], String(event.get("aid_item", "")), rng, GameClock.total_days)
			continue
		if String(event.get("kind", "")) == "aid_ask":  # FOLK-054
			var asker: CharacterData = npcs[String(event["npc_id"])]
			var wanted := FriendAid.open_ask(player, data, asker, world_flags, GameClock.total_days)
			if wanted != "":
				EventBus.post("%s stands at the gate of %s and needs a %s. Give it to %s within %d days." % [asker.name, String(event.get("realm", "a new realm")), String(data.items.get(wanted, {}).get("name", wanted)), Text.them(asker.gender), int(FriendAid.rules(data).get("expire_days", 60))], "info")
			continue
		var party := _celebration_for(event)
		if party["kind"] != "":
			Folk.start_celebration(world_flags, party["ids"], GameClock.total_days, data, party["kind"])
			var news := Folk.celebration_news(data, party["kind"], GameClock.total_days)
			EventBus.post(news.replace("{region}", data.regions.get(current_region, {}).get("name", current_region)).replace("{text}", event["text"]), "info")
			continue
		if event.has("kind") and ["qi_start", "breakthrough"].has(String(event["kind"])) and FolkNews.queue_own(player, data, npc_favor, npcs.get(String(event["npc_id"])), String(event["kind"]), String(event.get("realm", "")), GameClock.total_days):
			var friend_name := String(npcs[String(event["npc_id"])].name)  # FOLK-050
			player.friend_news_realm[String(event["npc_id"])] = npcs[String(event["npc_id"])].realm_index  # FOLK-053
			EventBus.friend_rose.emit(String(event["npc_id"]), String(event["kind"]), String(event.get("realm", "")))  # GFX-262
			EventBus.post(("%s has begun Qi Refining." if event["kind"] == "qi_start" else "%s has broken through.") % friend_name + " Visit to congratulate %s." % friend_name, "info", "", false, String(event["npc_id"]))
			continue
		# News about generated strangers is noise; only report people the player knows.
		if not Npcs.is_newsworthy(String(event["npc_id"]), player, npc_favor):
			continue
		EventBus.post(event["text"], event["category"])
	for rose_id in FolkNews.catch_up(player, data, npc_favor, npcs, GameClock.total_days):  # FOLK-053
		var rose: CharacterData = npcs[rose_id]
		var rose_kind := String(player.friend_news[rose_id].get("kind", "breakthrough"))
		var rose_realm := String(player.friend_news[rose_id].get("realm", ""))
		EventBus.friend_rose.emit(rose_id, rose_kind, rose_realm)
		EventBus.post(("%s has begun Qi Refining." if rose_kind == "qi_start" else "%s has broken through.") % rose.name + " Visit to congratulate %s." % rose.name, "info")
	FolkNews.prune_own(player, data, GameClock.total_days)
	FriendAid.prune(player, data, npcs, GameClock.total_days)  # FOLK-054
	_deliver_friend_thanks()  # FOLK-056
	EventBus.topic = "family"
	for letter in Children.sect_letters(player, npcs, data, world_flags, GameClock.total_days, rng):  # SIM-340
		if int(letter.get("stones", 0)) > 0:  # SIM-350
			player.add_item("spirit_stone", int(letter["stones"]))
		if String(letter.get("item", "")) != "":
			player.add_item(String(letter["item"]), 1)
		EventBus.post(String(letter["text"]), "family")
		Children.note_milestone(world_flags, String(letter["text"]), int(letter["day"]))
	for help in Children.adult_help(player, npcs, data, rng, world_flags, GameClock.total_days, npc_favor, current_region):  # SIM-346
		player.add_item("spirit_stone", int(help["stones"]))
		if String(help["item"]) != "":
			player.add_item(String(help["item"]), 1)
		EventBus.post(String(help["text"]), "family")
	Guidance.note_trial_prep(player, data, GameClock.total_days, world_flags)  # SECT-053
	Guidance.note_contest_prep(player, data, GameClock.total_days, current_region, world_flags, npcs)  # GUIDE-358
	_rival_news()
	# Marriages, deaths and moves all thin the pool, so top it up every pass (a load tops it up too).
	Npcs.ensure_eligible(npcs, data, rng, Children.descendants(player, npcs))
	for event in NpcClans.simulate(npc_clans, npcs, data):
		EventBus.post(event["text"], event["category"])
	for event in NpcClans.sync_alliances(npc_clans, npcs, data, player, clan, Children.descendants(player, npcs)):
		EventBus.post(event["text"], "progress" if event["ally"] == NpcClans.PLAYER else "info", "family")
	for gift in NpcClans.allied_gifts(npc_clans, data, world_flags, GameClock.total_days, rng):  # SIM-351
		player.add_item("spirit_stone", int(gift["stones"]))
		if String(gift["item"]) != "":
			player.add_item(String(gift["item"]), 1)
		EventBus.post(String(gift["text"]), "progress", "family")
	@warning_ignore("integer_division")
	if player.age_years() > age_before / Calendar.DAYS_PER_YEAR:
		_prune_dead_npcs()
	_advance_pregnancies(days)
	birthday_at_home()  # FOLK-028
	for legacy: Dictionary in data.inheritances.values():
		if Inheritances.lost_between(legacy, GameClock.total_days - days, GameClock.total_days, world_flags):
			if Inheritances.player_knew(player, legacy):
				LifeStats.add(player, "inheritances_lost")
			EventBus.post(String(legacy.get("rival_news", "Word spreads that someone has claimed the %s." % legacy["name"])), "info")
	@warning_ignore("integer_division")
	var months := player.age_days / Calendar.DAYS_PER_MONTH - age_before / Calendar.DAYS_PER_MONTH
	Cultivation.note_pace_mark(player, GameClock.total_days)  # SIM-206
	if months > 0:
		Folk.expire_celebrations(world_flags, GameClock.total_days)
		Mentorship.prune_pride_keys(world_flags, GameClock.total_days)
	for i in months:
		EventBus.topic = "sect"
		_sect_month_end()
		EventBus.topic = "world"
		_world_events_month()
		_sect_factions_month()
		_commissions_month()
		_artifact_wakes(ArtifactFunctions.drink_month(player, data, GameClock.total_days))  # ART-015
	EventBus.topic = "world"
	_expire_world_events()
	if not player.commissions.is_empty():
		EventBus.topic = "trade"
		for warning in Commissions.lapse_warnings(player, data, GameClock.total_days - days, GameClock.total_days):
			EventBus.post(warning, "info")
		for lapsed in Commissions.expire(player, GameClock.total_days):
			EventBus.post(Commissions.lapse_text(player, data, lapsed), "info")
			LifeStats.add(player, "commissions_lapsed")
		EventBus.topic = "world"
	if months > 0 or Calendar.DAYS_PER_MONTH - age_before % Calendar.DAYS_PER_MONTH > Sects.DUTY_REMINDER_DAYS:
		if Sects.duty_days_left(player) <= Sects.DUTY_REMINDER_DAYS:
			var reminder := Sects.duty_reminder(player, data)
			if reminder != "":
				EventBus.post(reminder, "warning", "sect")
	EventBus.topic = "family"
	for event in Training.advance(player, npcs, data, months, ClanEstate.training_multiplier(clan, data), world_flags):
		EventBus.post(event["text"], event["category"])
	for repaid in Karma.repay_debts(player, npcs, data, months, rng, world_flags):
		EventBus.post("%s repays a debt of gratitude. (%s)" % [npcs[repaid["npc_id"]].name, ", ".join(repaid["notes"])], "progress")
	var wall_renown := Trophies.monthly_renown(player, npcs, data, months)  # WILD-022
	if wall_renown > 0:
		var wall_region := Trophies.home_region(player, npcs, data)
		var before_region := current_region
		current_region = wall_region
		_announce_renown(Renown.add(player, data, wall_region, wall_renown))
		current_region = before_region
	for i in months:
		var letter := Letters.monthly(player, npcs, npc_favor, data, rng, world_flags, GameClock.total_days, current_region)
		if letter.is_empty():
			letter = Letters.home_news(player, npcs, data, world_flags, GameClock.total_days, current_region)  # GUIDE-299
		if letter.is_empty():
			letter = Letters.spouse_letter(player, npcs, npc_favor, data, world_flags, GameClock.total_days, current_region)  # SIM-326
		if not letter.is_empty():
			var line := "A letter from %s: %s" % [npcs[letter["npc_id"]].name, letter["text"]]
			Letters.remember(player, data, line, GameClock.total_days)
			EventBus.letter_arrived.emit(npcs[letter["npc_id"]].name, String(letter["text"]), String(letter["npc_id"]))
			EventBus.post(line + (" (%s)" % ", ".join(letter["notes"]) if not letter["notes"].is_empty() else "") + (" They hope you will bring it when you pass." if letter["request"] else ""), "progress", "", false, String(letter["npc_id"]))
	EventBus.topic = "world"
	for i in months:
		var asked := Folk.monthly_request(player, npcs, data, rng, current_region, npc_favor, GameClock.total_days, world_flags)
		if not asked.is_empty():
			EventBus.post(String(asked["text"]) + " (Give it to %s in person within %d days.)" % [Text.them(_gender_of(String(asked.get("npc_id", "")))), int(Folk.request_rules(data).get("days", 20))], "info")
		var small_id := FolkNews.roll_small_news(player, data, npc_favor, npcs, rng, GameClock.total_days)  # FOLK-062
		if small_id != "":
			EventBus.post("%s has news. Visit or write to congratulate %s." % [npcs[small_id].name, npcs[small_id].name], "info", "", false, small_id)
		var quarrel := Folk.monthly_quarrel(player, npcs, data, rng, current_region, GameClock.total_days, world_flags)
		if not quarrel.is_empty():
			EventBus.post(Folk.quarrel_text(quarrel, npcs, data) + " (Either of them would welcome a word from you.)", "info")
	for req in player.letter_requests.duplicate():
		var asker: CharacterData = npcs.get(req["npc_id"])
		if asker == null or not asker.alive:
			player.letter_requests.erase(req)
	Letters.expire_deals(player, GameClock.total_days)
	EventBus.topic = "family"
	for gone in Letters.expire_requests(player, GameClock.total_days):
		if not Folk.is_folk_source(String(gone.get("source", "letter"))):
			EventBus.post("%s no longer waits for your answer." % npcs[gone["npc_id"]].name, "normal")
	if clan != null:
		_advance_estate(days, months)
		for joined in Clans.sync_family(player, clan, npcs, data):
			EventBus.post("%s joins the %s." % [joined, clan.name], "progress")
	EventBus.topic = "world"
	for line in SecretRealms.opening_news(player, data, current_region, GameClock.total_days - days, GameClock.total_days):
		EventBus.post(line, "progress")
	for line in SecretRealms.notice_news(player, data, GameClock.total_days - days, GameClock.total_days):
		EventBus.post(line, "progress")
	for notice_id in SecretRealms.notice_realms(player, data, GameClock.total_days - days, GameClock.total_days):
		EventBus.secret_realm_notice.emit(notice_id)
	for def: Dictionary in data.secret_realms.values():
		if SecretRealms.closed_between(def, GameClock.total_days - days, GameClock.total_days):
			var cleared := SecretRealms.cleared_last_opening(player, def, GameClock.total_days)
			if SecretRealms.rival_claims_inheritance(player, data, String(def["id"]), cleared, world_flags, rng):
				EventBus.post("Word spreads that a rival emerged from the %s carrying the %s. That legacy is gone for good." % [def["name"], def["inheritance"].get("name", "inheritance")], "warning")
	EventBus.topic = action_topic
	_maybe_rival_meeting()
	if player.age_years() >= Cultivation.lifespan_years(player, data):
		_kill("Your lifespan is exhausted. You die of old age at %d." % player.age_years())


## FOLK-028: on your birthday, family at your Family Home sets out the dish as you enter or wake there; without
## family, a Close friend (2+ needed) brings a small gift in the morning. Once a year each; no time passes.
func birthday_at_home() -> void:
	if player == null or not Folk.player_birthday_today(player, data, GameClock.total_days):
		return
	var topic := EventBus.topic
	EventBus.topic = "people"
	if FamilyHome.has_home(player, npcs, data, current_region):
		var dish := Folk.player_birthday_gift(player, data, GameClock.total_days, world_flags, true)
		if dish != "":
			var who: CharacterData = FamilyHome.at_home(player, npcs, data, current_region)[0]
			var dish_name := String(data.items[dish]["name"])
			player.add_item(dish, 1)
			EventBus.post(Folk.birthday_home_line(data, who.name, dish_name, GameClock.total_days), "people")
			EventBus.player_changed.emit()
	else:
		var gift := Folk.birthday_friend_gift(player, npcs, npc_favor, data, GameClock.total_days, world_flags, true)
		if not gift.is_empty():
			player.add_item(String(gift["item"]), 1)
			EventBus.post("%s leaves %s for your birthday, with a note: \"Many happy returns.\"" % [npcs[gift["npc_id"]].name, String(data.items[gift["item"]]["name"])], "people")
			EventBus.player_changed.emit()
	EventBus.topic = topic


## RIVAL-005: word of the rival's breakthroughs once you have met them.
func _rival_news() -> void:
	if player.alive and Rivals.successor_due(world_flags, GameClock.total_days):
		var heir := Rivals.spawn(player, npcs, data, rng, current_region if current_region != "" else data.start_region)
		for flag in [Rivals.SUCCESSOR_DAY_FLAG, Rivals.FIRST_MEETING_FLAG, Rivals.SEEN_REALM_FLAG, Rivals.SURPASSED_FLAG, "rival_death_news", Rivals.BOUTS_WON_FLAG, Rivals.BOUTS_LOST_FLAG, Rivals.CONTESTS_FLAG]:
			world_flags.erase(flag)
		world_flags[Rivals.MEETING_FROM_FLAG] = GameClock.total_days
		EventBus.post(Rivals.successor_line(heir, String(world_flags.get("rival_predecessor", "your old rival"))), "world")
		world_flags.erase("rival_predecessor")
	if not world_flags.get(Rivals.FIRST_MEETING_FLAG, false):
		return
	if not world_flags.get("rival_death_news", false):
		var dead: CharacterData = npcs.get(player.rival)
		if dead != null and not dead.alive:
			var death_line := Rivals.death_news(player, dead)
			if death_line != "":
				EventBus.post(death_line, "info")
				if Rivals.successor_delay(data) > 0:
					world_flags[Rivals.SUCCESSOR_DAY_FLAG] = GameClock.total_days + Rivals.successor_delay(data)
					world_flags["rival_predecessor"] = dead.name
			world_flags["rival_death_news"] = true
	var rival := Rivals.rival_of(player, npcs)
	if rival == null:
		return
	if not world_flags.has(Rivals.SEEN_REALM_FLAG):
		world_flags[Rivals.SEEN_REALM_FLAG] = rival.realm_index
	else:
		var line := Rivals.news(player, rival, int(world_flags[Rivals.SEEN_REALM_FLAG]), data)
		if line != "":
			EventBus.post(line, "info")
			world_flags[Rivals.SEEN_REALM_FLAG] = rival.realm_index
	if world_flags.get(Rivals.SURPASSED_FLAG, false) and Rivals.overtook(player, rival):
		world_flags.erase(Rivals.SURPASSED_FLAG)
		EventBus.post("%s has overtaken you again." % rival.name, "warning")
	_check_rival_surpassed()


## RIVAL-003: the rival's first meeting plays once around day 10, never over
## another dialogue, a fight, a pending choice or a respawn (the check simply runs
## again at the next day advance). A time-skip summary being prepared (_skip_before)
## also waits: the dialogue would close that overlay.
func _maybe_rival_meeting() -> void:
	if not _can_act() or in_dialogue() or not _skip_before.is_empty() or pending_encounter != "" or pending_threat != "" or not pending_respawn.is_empty():
		return
	if Rivals.first_meeting_due(player, npcs, data, world_flags, GameClock.total_days):
		var rival := Rivals.rival_of(player, npcs)
		if rival != null:
			world_flags[Rivals.SEEN_REALM_FLAG] = rival.realm_index
		start_event(Rivals.FIRST_MEETING_EVENT, Rivals.FIRST_MEETING_FLAG)


## Forgets generated NPCs long dead whom the player has no tie to, so saves
## do not grow forever (FAM-013b, family.json npc_families.prune_dead_years).
func _prune_dead_npcs() -> void:
	var years := int(NpcFamilies.rules(data).get("prune_dead_years", 0))
	if years <= 0:
		return
	var keep := npc_favor.duplicate()
	for id in player.parents + player.children + player.spouses:
		keep[id] = true
	for id in player.grudges.keys() + player.gratitude.keys():
		keep[id] = true
	keep[player.rival] = true
	if clan != null:
		keep[clan.heir] = true
		for id in clan.members:
			keep[id] = true
	for id in Children.descendants(player, npcs):
		keep[id] = true
	Npcs.prune(npcs, keep, years * Calendar.DAYS_PER_YEAR)


## Pays the sect stipend for the month that just ended (if the duty was met).
func _sect_month_end() -> void:
	var duty := Sects.monthly_duty(player, data)
	var earned := Sects.duty_progress(player)
	var result := Sects.month_end(player, data)
	if result["paid"]:
		var parts: PackedStringArray = []
		if result["stones"] > 0:
			parts.append("%d spirit stones" % result["stones"])
		for item_id in result["items"]:
			parts.append("%d %s" % [result["items"][item_id], Items.item_plural(data, item_id, result["items"][item_id])])
		EventBus.post("Your sect pays your monthly stipend: %s." % ", ".join(parts), "progress")
	elif result["skipped"]:
		EventBus.post("You fell short of your sect duty (%d/%d contribution), so this month's stipend is withheld." % [earned, duty], "warning")
	if result["promoted"]:
		_post_promotion()


## Pregnancies of the player and of spouses carrying the player's child
## progress; due ones give birth. A spouse carrying an NPC's child (e.g. a
## widow's late husband's) is left to NpcFamilies, which already advances it.
func _advance_pregnancies(days: int) -> void:
	var expecting: Array[CharacterData] = [player]
	for spouse_id in player.spouses:
		var spouse: CharacterData = npcs.get(spouse_id)
		if spouse != null and spouse.alive and String(spouse.pregnancy.get("partner", "")) == player.id:
			expecting.append(spouse)
	for mother in expecting:
		if not Children.advance_pregnancy(mother, days):
			continue
		var father_id := String(mother.pregnancy.get("partner", ""))
		var father: CharacterData = player if father_id == player.id else npcs.get(father_id)
		if father == null:
			mother.pregnancy = {}
			continue
		var region := current_region if mother == player else Npcs.region_of(mother, data)
		var child := Children.give_birth(mother, father, npcs, data, rng, region)
		var mother_name := "you" if mother == player else mother.name
		EventBus.post("A child is born to %s: %s, a %s with %s." % [mother_name, child.name, "son" if child.gender == "male" else "daughter", SpiritualRoots.describe(child.spiritual_roots, data)], "progress")


## Whether `child` (a living NPC) is in the current region; posts a warning if not.
func _child_is_here(child: CharacterData) -> bool:
	if child != null and child.alive and Npcs.region_of(child, data) != current_region:
		EventBus.post("%s is not here." % child.name, "warning")
		EventBus.player_changed.emit()
		return false
	return true


## A death by violence: the Creation Artifact respawns the player if it has a
## life left; otherwise death is final. (Old age always goes straight to _kill.)
func _die_violently(cause: String, fight: Dictionary = {}) -> void:
	if not CreationArtifact.can_respawn(player):
		_kill(cause + " The Creation Artifact has no lives left to pull your soul back.")
		EventBus.player_changed.emit()
		return
	var result := CreationArtifact.respawn(player, data)
	EventBus.post(cause, "danger")
	var place := CreationArtifact.anchor_name(data, result["anchor_id"]) if result["anchor_id"] != "" else Exploration.region_name(data, result["region"])
	EventBus.post("The Creation Artifact pulls your soul back. You awaken at %s, %d qi lost. (%d lives left)" % [place, int(result["qi_lost"]), result["lives_left"]], "warning")
	var moved: bool = result["region"] != current_region
	_set_region(result["region"])
	last_arrival_first_visit = false
	pending_respawn = {"cause": cause, "anchor_id": result["anchor_id"], "lives_left": result["lives_left"], "qi_lost": result["qi_lost"]}
	pending_respawn.merge(fight)
	if moved:
		spawn_anchor = result["anchor_id"]
	LifeStats.add(player, "respawns")
	_artifact_whisper("first_respawn")
	if player.artifact_lives == 1:
		_artifact_whisper("low_lives")
	EventBus.player_respawned.emit(result["anchor_id"], result["lives_left"])
	_pass_time(result["days"])
	if moved:
		_note_home_lines()
		EventBus.region_changed.emit(current_region)


## After a respawn, awaken at `anchor_id` (any bound anchor, or "" for the
## start region when none are bound) instead of the default respawn point.
## Reloads the region so the player stands at the chosen anchor.
func choose_respawn_anchor(anchor_id: String) -> void:
	EventBus.topic = "cultivation"
	if pending_respawn.is_empty() or not _can_act():
		return
	var valid := CreationArtifact.respawn_choices(player, data).any(func(choice: Dictionary) -> bool: return choice["anchor_id"] == anchor_id)
	if not valid:
		push_error("Not a respawn choice: '%s'" % anchor_id)
		return
	if anchor_id != String(pending_respawn["anchor_id"]):
		var place := CreationArtifact.anchor_name(data, anchor_id) if anchor_id != "" else Exploration.region_name(data, data.start_region)
		EventBus.post("You let the artifact carry your soul to %s instead." % place, "warning")
	pending_respawn = {}
	_set_region(CreationArtifact.anchor_region(data, anchor_id))
	last_arrival_first_visit = false
	spawn_anchor = anchor_id
	_note_home_lines()
	EventBus.player_changed.emit()
	EventBus.region_changed.emit(current_region)


func _kill(cause: String) -> void:
	player.alive = false
	player.cause_of_death = cause
	EventBus.post(cause, "danger")
	EventBus.player_died.emit(cause)
	SaveManager.record_final_death()
