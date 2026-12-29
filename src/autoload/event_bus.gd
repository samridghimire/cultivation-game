extends Node
## Global signal hub. Gameplay systems emit here and UI listens, so neither
## needs a direct reference to the other.

## A line for the in-game message log. category: info, progress, warning, danger, karma, people.
signal message_posted(text: String, category: String)
## LOG-004: the newest log line was rewritten in place (a folded repeat); UIs refresh that row.
signal message_replaced(text: String, category: String)
## LOG-005: a row `from_end` places from the newest (0 = newest) was merged into a new newest row.
signal message_folded(text: String, category: String, id: int)
## Any player state changed; UI should refresh.
signal player_changed
signal session_started
## Extra line for the breakthrough banner (e.g. "Lifespan +80 years"), emitted just before breakthrough_attempted.
signal breakthrough_details(text: String)
signal breakthrough_attempted(success: bool, realm_name: String)
signal player_died(cause: String)
## The Creation Artifact saved the player from a violent death (respawned at anchor_id, "" = start region).
signal player_respawned(anchor_id: String, lives_left: int)
## The interactable the player would use by pressing interact ("" = none).
signal interaction_target_changed(display_name: String)
## Player asked to interact with `source` (an Interactable).
signal interaction_menu_requested(source: Node)
## The player chose to craft at a workshop; open the crafting screen for this profession id.
signal crafting_requested(prof_id: String)
## The player browses a merchant; open the ShopScreen with its stock filters and
## faction (sect id whose reputation sets the prices, "" = none). See merchant.gd.
signal shop_requested(merchant_name: String, max_price: int, stock_tags: Array, faction: String, buy_tags: Array)
## The player opened their sect's mission board (sect hall); show the MissionBoard.
signal mission_board_requested
signal sect_treasury_requested
## The sect hall wants the read-only sect balance-of-power window (WU-002).
## WU-608: the hall menu's "Sect overview" row; `source` is the hall, so B in the journal returns to its menu.
signal sect_overview_requested(source: Node)
signal sect_balance_requested
## Show gossip lines in a read-only window (WU-111).
signal gossip_requested(lines: PackedStringArray)
## An auction house place wants the AuctionScreen for `house_id` (AUC-001b).
signal auction_requested(house_id: String)
## The player wants to direct their children's training; show the ChildTrainingScreen.
signal child_training_requested
## The character sheet wants the FamilyScreen (FAM-010).
signal family_requested
## A modal UI (menu, character sheet) opened or closed; world input should pause.
signal ui_modal_changed(is_open: bool)
## The player travelled to another region; the world scene rebuilds itself.
signal region_changed(region_id: String)
## The visible roaming beasts of the current region changed (WILD-001).
signal roamers_changed
## Today's pickups in the current region changed (FORAGE-001).
signal forage_changed
## Emitted just before a fight is resolved, with the enemy def; the player is still
## in the state the fight starts from (QA-055: rated odds are read here, not after).
signal combat_started(enemy: Dictionary)
## A fight ended (GameState.fight). `log` is the full blow-by-blow.
signal combat_finished(enemy_name: String, victory: bool, log: PackedStringArray)
## WU-548: what a friendly spar changed (verdict, practice, favor), sent after the bout so its report can show a result block.
signal spar_resolved(lines: PackedStringArray)
## The player wants to attempt a breakthrough that brings a Heavenly
## Tribulation: show GameState.tribulation_preview() and let them confirm.
signal tribulation_prepare_requested
## A major breakthrough without a tribulation: show the breakthrough window (WU-134).
signal breakthrough_prepare_requested
## A tribulation was endured during a breakthrough (Tribulation.endure result).
## END-001: the player ascended; `summary` is Epilogue.summary. The end screen is END-002.
signal game_ended(summary: Dictionary)
signal tribulation_endured(realm_name: String, result: Dictionary)

## An explored encounter offers choices: render GameState.encounter_choices()
## and call GameState.choose_encounter(index).
signal encounter_choice_requested(encounter_id: String)
## Exploring sensed a lethal, Dangerous foe: answer with GameState.face_threat(fight_it).
signal threat_sensed(enemy_id: String)
## The pending encounter choice was made (its outcome was applied).
signal encounter_choice_resolved

## A conversation with an NPC started; render GameState.dialogue_view().
signal dialogue_requested(npc_id: String)
## The player wants to settle the quarrel `npc_id` is part of (WU-410); the HUD opens the QuarrelWindow.
signal quarrel_requested(npc_id: String)
## A pond asks for the fishing timing bar (WU-412); the HUD opens the CastBar.
signal cast_requested(table: Array, days: int, place_name: String)
## The conversation ended (after its effects and time were applied).
signal dialogue_ended(npc_id: String)

## A long action skipped time (UI-010). summary = TimeSkip.summarize():
## {title, days, lines}. The HUD shows it as a short skippable overlay.
signal time_skipped(days: int, summary: Dictionary)
## A new year began and the year just ended was summed up (YEAR-001).
signal year_reviewed(year: int, lines: PackedStringArray, start_year: int)
## A season ended and was summed up (SEASON-012): its name, year and up to 4 lines.
signal season_reviewed(season: String, year: int, lines: PackedStringArray)
## A season began (SEASON-013): its name, year and up to 3 kickoff lines.
signal season_began(season: String, year: int, lines: PackedStringArray)
## A milestone was just earned (GOAL-001).
signal milestone_reached(id: String, name: String)
## A festival began in the current region (WU-072); the HUD shows a banner.
signal festival_started(event_name: String, text: String)
## A festival contest was run (FEST-006): the result dictionary from FestivalContest.run.
signal contest_finished(result: Dictionary)
## A bounty was paid out (WU-082); the HUD shows a banner.
signal bounty_claimed(enemy_name: String, stones: int)
## A friend's letter arrived (WU-081); the HUD shows a banner.
signal letter_arrived(npc_name: String, text: String, npc_id: String)  ## WU-643: text + id feed the LetterCard
## WU-661: the sect's outing notice (the same text that goes to the message log); the HUD shows it as a letter.
signal sect_notice(text: String)
## WU-418: a villager reached a new friendship tier (banner with their portrait).
signal friendship_reached(npc_id: String, text: String)
## GFX-225: a villager crossed into friendship tier `tier` (index); the world plays hearts over them.
signal friend_tier_up(npc_id: String, tier: int)
## A secret realm is within its notice window (WU-114); the HUD shows a banner.
signal secret_realm_notice(realm_id: String)
## A renown tier was crossed in a region (WU-084); the HUD shows a banner.
signal renown_tier_reached(region_id: String, title: String)
## A region became fully known (EXPL-003, WU-090).
signal region_mastered(region_id: String)
## A newly available feature was announced (GUIDE-008, WU-042); the HUD shows a banner.
signal feature_unlocked(text: String)
## WU-462: the season's village tasks are all done (season name, reward text).
signal season_tasks_done(season: String, reward: String)
## WU-466: the village bounty board asks for the season's task card.
signal season_board_requested
## FOLK-013: a friend scene played (for a card).
signal friend_scene(npc_id: String, npc_name: String, text: String, gift_name: String, gift_id: String)
## WU-629: the player congratulated a friend on their own news (a face-to-face card).
signal friend_congratulated(npc_id: String, npc_name: String, text: String)
## GFX-092: an item was picked up or drawn by hand (egg, well water): the world floats "+1 <name>" above the player.
signal pickup_noted(item_id: String, amount: int)
## WU-486: a villager reacts with an emote bubble; kind is "love", "happy" or "sweat".
@warning_ignore("unused_signal")
signal npc_reaction(npc_id: String, kind: String)
## FOLK-021: a friend taught a lesson; effect_line is the effect notes joined by ", " (may be empty).
@warning_ignore("unused_signal")
signal lesson_taught(npc_id: String, npc_name: String, text: String, effect_line: String)
## FOLK-044: a Sworn friend tended your injuries on arrival (days_healed = days of healing taken off).
@warning_ignore("unused_signal")
signal friend_tended(npc_id: String, days_healed: int)
## FOLK-044: a Close friend left a gift on arrival (`line` is the posted log line).
@warning_ignore("unused_signal")
signal friend_gift_left(npc_id: String, item_id: String, count: int, line: String)
## Id of the notice being announced by `feature_unlocked` ("" when unknown); the HUD titles the banner by it (WU-409).
var last_notice_id: String = ""

## How many past messages the message log screen can show.
const HISTORY_LIMIT := 200

## Recent messages, oldest first: {text, category, day, topic} (day = GameClock.total_days).
var history: Array[Dictionary] = []
## Messages posted since boot (never trimmed, unlike history), so callers can count news.
var posted_count := 0
## LOG-007: id of the next history row (session-only, monotonically increasing, never saved).
var _next_id := 1


## Topic of the action under way ("combat", "cultivation", "family", "sect",
## "trade", "world" or ""): GameState sets it at the start of each action, and
## post() files messages under it unless given a topic (UI-002b).
var topic := ""
const TOPICS: Array[String] = ["combat", "cultivation", "family", "sect", "trade", "world"]


func post(text: String, category: String = "info", topic_override: String = "", dawn: bool = false, npc_id: String = "") -> void:
	posted_count += 1
	var row := {"text": text, "category": category, "day": GameClock.total_days, "topic": topic_override if topic_override != "" else topic, "id": _next_id}
	_next_id += 1
	if npc_id != "":
		row["npc"] = npc_id  # WU-650: the log row shows this villager's face
	if dawn:
		row["dawn"] = true  # LOG-005: a day-start line; a practice summary may fold across it
	history.append(row)
	if history.size() > HISTORY_LIMIT:
		history = history.slice(history.size() - HISTORY_LIMIT)
	message_posted.emit(text, category)


## LOG-004: rewrite the newest history entry instead of appending (false when there is none).
func replace_last(text: String, category: String = "info") -> bool:
	if history.is_empty():
		return false
	history[-1]["text"] = text
	history[-1]["category"] = category
	history[-1]["day"] = GameClock.total_days
	message_replaced.emit(text, category)
	return true


## LOG-005: index of the newest non-dawn row with only dawn rows after it, within the last `window` rows; -1 if none.
func last_non_dawn_index(window: int = 4) -> int:
	var i := history.size() - 1
	var seen := 0
	while i >= 0 and seen < window:
		if not bool(history[i].get("dawn", false)):
			return i
		i -= 1
		seen += 1
	return -1


## LOG-005: move row `index` to the newest position with new text (dawn rows after it stay in place).
func fold_row(index: int, text: String, category: String = "info") -> void:
	var row: Dictionary = history[index]
	history.remove_at(index)
	row["text"] = text
	row["category"] = category
	row["day"] = GameClock.total_days
	history.append(row)
	message_folded.emit(text, category, int(row.get("id", -1)))


## Forget past messages (a new or loaded session starts with an empty log).
func clear_history() -> void:
	history.clear()
	topic = ""


## SECT-031: joining a sect, and each promotion (after the log line).
@warning_ignore("unused_signal")
signal sect_joined(sect_id: String)
## SECT-032: the new disciple reported at the hall; items is {item_id: count} (may be empty).
signal sect_reported(sect_id: String, items: Dictionary)
@warning_ignore("unused_signal")
signal sect_promoted(sect_id: String, rank: int)
## WU-609: the hall or mission board asks the HUD to stage the promotion trial card.
@warning_ignore("unused_signal")
signal promotion_trial_offered(sect_id: String)
## WU-614: a promotion trial was lost; `info` has examiner, advice, injuries (PackedStringArray) and chance (float).
signal promotion_trial_lost(sect_id: String, info: Dictionary)
## WU-617: a technique rose to `level` through practice; `before`/`after` are Techniques.describe_bonuses_at texts.
signal technique_leveled(tech_id: String, level: int, before: String, after: String)
## WU-611: the hall asks the HUD to stage the outer-sect contest card.
@warning_ignore("unused_signal")
signal sect_contest_offered(sect_id: String)
## WU-611: one contest bout finished; `info` has round, rounds, won, foe, prize, next_foe, next_chance.
@warning_ignore("unused_signal")
signal sect_contest_bout(sect_id: String, info: Dictionary)
## WU-606: emitted after a sect lecture's time passes; `result` is Sects.attend_lecture's dict plus `insight_name` ("" when none).
signal sect_lecture_attended(sect_id: String, result: Dictionary)
## SECT-054: a sect-mate friend attended the lecture beside the player (favor already applied).
@warning_ignore("unused_signal")
signal lecture_mate(npc_id: String)


## WU-635: the HUD stages a short card, then calls GameState.meditate_with_friend (no listener: it runs at once).
@warning_ignore("unused_signal")
signal friend_meditation_requested(npc_id: String, npc_name: String, location_density: float)
## FOLK-056: a friend you aided sent a thank-you gift; the HUD shows it on a card (WU-642).
@warning_ignore("unused_signal")
signal friend_thanks(npc_id: String, npc_name: String, item_id: String)
## WU-637: a friend's open request for aid, on a card the first time you greet them.
@warning_ignore("unused_signal")
signal friend_aid_card(npc_id: String, npc_name: String, item_name: String, held: bool)
## GFX-262: a friend's own news (FolkNews.queue_own) was queued; `kind` is "qi_start" or "breakthrough". The region plays a light column if they stand in it.
@warning_ignore("unused_signal")
signal friend_rose(npc_id: String, kind: String, realm: String)


## SECT-056: the sect outing ended. {region, days, items: {id: n}, foes_won, contribution, mate_id, favor}.
@warning_ignore("unused_signal")
signal outing_finished(summary: Dictionary)
## WU-677: a delve floor ended (claimed, expelled or closed); see GameState._emit_delve for the keys.
@warning_ignore("unused_signal")
signal secret_realm_floor(result: Dictionary)
## WU-669: {text, contribution, guests: [{id, name, line}]} after the sect's year-end gathering.
signal year_end_attended(summary: Dictionary)
