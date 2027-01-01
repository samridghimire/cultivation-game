extends RefCounted
## QA-016: a scripted newcomer in Qingshi Village, shared by the sim
## (tests/sim/simulate_first_hour.gd) and its guards (tests/unit/test_first_hour.gd).
## Plays through the same GameState calls the menus use.
## QA-222: one sim "month" is 30 days of cultivation PLUS the days its other actions take (travel, work, missions, crafting,
## waiting, retreats), measured at ~60 clock days per month for a curious seed. So every `day` figure the sims print (Foundation day,
## seal days, breakthrough days) is the game clock's `total_days`, and a 36-month run ends near day 2000, not 1080.

const CombatBalance := preload("res://tests/sim/combat_balance.gd")
const CHORES: Array[String] = ["chore_gather_herbs", "chore_widow_roof", "chore_drive_off_boar"]
const SPRING_DENSITY := 2.0  # Spirit Spring, see data/regions.json


## Starts a fresh session for `seed_value` and returns the counters dict.
## Keys: layer_day (layer number -> first day), sect_day, month_lines (Array of
## {category: count} per month), injuries, fights_won, fights_lost, fights_fled.
## QA-295: the DEFAULT policy is deliberately not a player: it ignores the HUD's 'Easy fight' line and posted bounties, so its
## 1 fight a year / 0 bounties / 0 road encounters are by design (a floor for pure meditation). The `curious` and `hints_policy`
## players are the ones that follow those lines and bounties (odds >= 70); read them for player-like first-hour numbers.
## `curious` adds the QA-029 policy each month (see _curious_month); the default
## newcomer only meditates and explores once. `month_hook(month)` (optional) runs
## after each month's actions. QA-044: `no_help` makes the curious player never ask for pointers or spar.
## QA-076: `wait_for_pill` > 0 makes a player at the Foundation bottleneck without a pill keep earning for up to that
## many days (out["waited_days"]) before attempting, as long as a merchant-sold pill exists to save for.
## QA-091: what the policy is doing now ("mission", "deed", "bounty" or "other"); the sims read it when a fight starts.
## GUIDE-307: --hint-rank: per tracked line prefix, days shown and how often it ranked 1st, 2nd, 3rd or lower in Guidance.hints.
static var hint_rank := false
static var hint_rank_log := {}
## SIM-163: items the hints player claimed from the sect treasury through the card's "Claim the <item> from the sect treasury" line.
static var treasury_claims: Array = []
## SIM-061: friend-request deliveries and far-gear trips the test player made.
static var friend_aid_log := {"delivered": 0}
static var gear_far_log := {"acted": 0}
## SIM-060: --hint-rank per seed: seed_card_log[seed] = {"lines": {key: [days shown, days at rank 1-2, days at rank 3+]}, "join": {rank needed: [first day, last day, days shown]}}.
static var seed_card_log := {}
## SIM-058: set while the card is re-read only to act on it, so the rank tally counts each week once.
static var rank_muted := false
static var friend_debug := false
static var _probe_last := -999
static func _gear_probe_due(day: int) -> bool:
	for t: int in [30, 90, 180]:
		if day >= t and _probe_last < t:
			_probe_last = t if day < t + 40 else _probe_last
			return day < t + 40
	if day < 30:
		_probe_last = -999
	return false
static var gear_probe := false  # SIM-286: print the first-gear state on days 30/90/180 while no gear is owned
static var hints_at: Array[int] = []  # SIM-046: print the full Next steps list on the first weekly sample at or after these days
static var hints_at_log: Array = []
static var hints_at_done := {}
static var hints_at_seed := 0
const HINT_RANK_PREFIXES: Array[String] = ["Home to Qingshi (", "Meditate beside ", "Write to ", "Congratulate ", "Sit with ", "Make a friend", "Become friends", "Grow closer", "Practise ", " can teach you ", "You know no fighting style", "Autumn outing to ", "Year-end gathering: attend", "Explore ", "Invite ", "Bring ", " needs a", "Buy a"]  # SIM-061: friend-request and first-gear lines; SIM-048: friend and practice lines added
static var fight_origin := "other"
## SIM-399: when true the sim player sets Combat.best_tactic as each fight starts (combat_started fires just before the roll).
static var use_tactics := false
static var tactic_log := {"fights": 0, "switched": 0}
static var _tactics_gs: Node = null
## QA-116: the curious player follows GUIDE-065's thin-defence hint (see _follow_defence_hint).
static var follow_defence := false
## QA-116: per seed, what following the hint did: {"trips": travels to another region, "armor": bought, "manual": bought}.
static var defence_log := {}
## QA-123: the curious player follows GUIDE-081's practice hint: while it speaks, practise that style to its next level.
static var practise_hint := false
## SIM-200: days spent practising by _follow_practice_hint in the last play() (reset by the caller).
static var practise_days := 0
## QA-123: day of the first win over a Mist Wolf in the last play() (-1 = none); read by tests/sim/simulate_practise.gd.
static var wolf_win_day := -1
## QA-136: the curious player attempts an open sect promotion trial when the hint's odds are >= TRIAL_MIN_ODDS
## (once a month, travelling to a sect hall if needed). `--no-trial` in simulate_first_hour.gd turns it off.
static var attempt_trials := true
## QA-128: a curious player treats injuries (owned items, then a clinic in the region) once a month; simulate_first_hour.gd's
## --no-heal turns it off. heal_log["healed"] counts treatments, ["stones"] the stones the clinic took.
static var heal_injuries := false
static var heal_log := {"healed": 0, "stones": 0}
## QA-181: in Qingshi a curious player works the village (see _village_month): rents the field and plants/harvests it, fishes the
## jetty, sells the catch and crops, shares tea with a visitor, settles a quarrel. village_log counts it: stones from the field and
## the fish (sold), rent paid, fishing days, harvests, teas, quarrels, favor. simulate_curious_years.gd's --village turns it on.
static var village := false
## QA-184: --tend (needs --village): after planting, stay in the village and water (clear/cloudy day) and nourish (qi allows) the field
## for as many days as the tended bonus needs (FieldPlots.care_needed); village_log["tend_days"] counts the days that took.
static var tend := false
static var village_log := {"field_stones": 0, "rent": 0, "harvests": 0, "crops": 0, "fish_stones": 0, "fish_days": 0, "teas": 0, "quarrels": 0, "meals": 0, "tend_days": 0, "forage_stones": 0, "forage_days": 0, "forage_picked": 0}
## QA-163: with injury_report on, play() logs every injury the player takes: injury_log entries are
## {seed, id, day, region, news (the danger line the HUD showed), days (healing time), qi_lost (cultivation days it costs
## if left alone), end (day it went, -1 still open), treated (it went well before its time)}.
static var injury_report := false
static var injury_log: Array[Dictionary] = []
## QA-162: with sect_report on, play() logs per seed what a sect member does with the sect: sect_log entries are
## {seed, joined (day or -1), away (days the month ended outside the sect's home region), months (sim months since
## joining), skipped (stipends withheld for missed duty), paid, missions, lectures}.
static var sect_report := false
## QA-173: read by simulate_curious_years.gd's --core-report (the attempt log already records every Core try); part of the memo key.
static var core_report := false
static var sect_log: Array[Dictionary] = []
## QA-171: with activity_report on, play() logs per seed the days spent per activity (read off the call stack of every
## clock advance) until Foundation, and the qi gained per meditation day. Part of the memo key.
static var activity_report := false
static var activity_log: Array[Dictionary] = []
## QA-229: with qi_probe on, play() logs for each meditation month in the first 6 that starts away from the bottleneck, uninjured
## and ends in the same stage: region, density asked, density the game used, sect bonus, measured vs expected qi per day.
## Part of the memo key.
static var qi_probe := false
static var qi_probe_log: Array[Dictionary] = []
## QA-138: a curious player takes the bout the spar hint names ("<Name> (<realm>) here would spar with you"), once a
## week while the hint speaks; simulate_first_hour.gd's --no-spar-hint turns it off. spar_log["bouts"] counts them,
## ["refused"] collects check_spar's text when the named partner refuses (a hint bug).
static var spar_hint := false
static var spar_log := {"bouts": 0, "refused": []}
## QA-220: the curious player chats once a day with the villager Guidance.style_teacher names when standing in their region
## (and gives one liked item when held); once a style is known, takes the weekly teacher bout Mentorship.teacher_bout_style
## names. simulate_first_hour.gd / simulate_curious_years.gd's --chat-teacher turn it on. out["teacher"] per seed:
## {style_day, source ("lesson" / "manual" / ""), bouts, mastered_day, chats}; days are the clock's (-1 = never).
static var chat_teacher := false
## QA-215: once a month the curious player does the elder's open season tasks that SeasonTasks places within SEASON_REACH_DAYS
## of where they stand (catch/gather at a place's table, hunt the village hunt's quarry or a site that can bring the foe up
## (only when the fight is rated 40%+, SEASON-024), enter the festival contest, sell a wanted good held), then walks home.
## simulate_curious_years.gd's --season-tasks turns it on (part of the memo key). season_task_log counts what was done.
static var season_tasks := false
## SIM-295: how many times the hints player worked the season tasks from a card line.
static var season_why_hint_trips := 0
## SECT-041: when on, each sim month records, per rank-0 mission the member's sect lists, why it was not taken that month
## (cooldown, loss_cooldown, items, realm, away, flag, odds, other) or that it was taken. Read by sect_year.gd --mission-report.
static var mission_report_on := false
static var mission_report: Dictionary = {}  # mission id -> {reason -> weeks}
static var mission_other_acts: Dictionary = {}  # acted kind (and its top line) -> weeks a ready mission was passed over for it
static var _mission_ready_week := false
static var contribution_met_day := -1  # first weekly step at which the next rank's contribution was held (rank 0)

## QA-174: at sect rank 1 take one mission a month, only while standing in a region with a sect hall (MISSION-001)
## and only when its foe is rated Even or better. simulate_curious_years.gd's --mission-monthly; part of the memo key.
static var mission_monthly := false
## QA-227: a sect member does the steward chore the duty hint names when the month's duty is unmet and remain
## (walking to the hall when it is <= 3 route days away); QA-228 also walks home at month start when the duty is projected short. simulate_curious_years.gd's --steward-chores; part of the memo key.
static var steward_chores := false
static var steward_max_days := 3  # --steward-days=N
const STEWARD_LAST_DAYS := 10
## QA-165: --heal-injuries goes beyond QA-128's treatment: when the injury line's cure is not here, claim a sect treasury
## item (contribution) or travel to a clinic one route away that the stones cover, treat, and walk home.
## heal_far_log: {"treated": cures taken, "trips": clinic journeys}. Part of the memo key.
static var heal_far := false
static var heal_far_log := {"treated": 0, "trips": 0}
## SEASON-025: matches SeasonTasks' audit (every year-1 task has a place within 6 route days).
const SEASON_REACH_DAYS := 6
## SEASON-025: why each season task last failed, keyed "<seed>|<season key>|<task id>" (read by simulate_curious_years.gd's report).
static var season_why := {}
static var season_seed := 0
## SEASON-025: the longest the policy waits at a closed stall for its market day.
const SEASON_STALL_WAIT_DAYS := 16
static var season_task_log := {"trips": 0, "catch_days": 0, "gather_days": 0, "hunts": 0, "contests": 0, "sold": 0, "bought": 0, "stall_waits": 0}
static var _teach_rec := {}
## SECT-047: dict[key] += n (default 1).
static func _bump(d: Dictionary, key: int, n: int = 1) -> void:
	d[key] = int(d.get(key, 0)) + n


## QA-141: missions rated below this are skipped, as a player reading the board's odds (WU-286) would;
## simulate_first_hour.gd's --blind-missions sets it to 0 (the old policy).
static var min_mission_odds := 0.4

## QA-134: take the mission the sect hint names (the best-paying one), up to 3 a month;
## simulate_first_hour.gd's --one-mission sets it false (one mission a month, first listed).
static var chase_best_mission := true
## QA-144: once a month, spend stones above the next realm pill's reserve (and 20 for the clinic) on the best qi per
## stone the current region's merchant sells, and use the pills (not at a bottleneck); simulate_first_hour.gd's
## --buy-qi sets it. qi_log counts "bought", "stones" spent, pills "used" and "qi" gained from them.
static var buy_qi := false
## QA-164: with buy_qi, when this region's merchants sell nothing worth buying, follow the qi-pill hint
## (Guidance.qi_pill_offer_near) to the region it names, buy there and walk home. `--buy-qi-travel` sets it.
static var buy_qi_travel := false
static var qi_trips := 0
## QA-234: per-seed qi-pill buyer log. qi_buys has one entry per purchase {seed, item, region, trip, bought, stones, qi};
## qi_trip_log one per trip made only to buy {seed, region, days}; qi_hint_far counts hints naming a far pill the buyer skipped.
static var qi_buys: Array[Dictionary] = []
static var qi_trip_log: Array[Dictionary] = []
static var qi_hint_far: Dictionary = {}
static var _qi_seed := 0
static var _qi_on_trip := false
## QA-140: follow the "Sell your ..." / armor hints: sell loot to the named merchant, walk to the smithy, buy and
## wear the armor, walk home. simulate_first_hour.gd turns it on for --curious (`--no-armor` restores the old policy of never selling or buying armor).
static var shop_armor := false
static var armor_log := {"day": -1, "sold": 0, "stones_from_sales": 0, "trips": 0}
## QA-146: bounties the board listed vs taken, by the bounty's region (ids counted once per seed).
static var bounty_log := {"offered": {}, "taken": {}}
static var qi_log := {"bought": 0, "stones": 0, "used": 0, "qi": 0}
## QA-148: once a month a sect member spends contribution: the next realm's pill (once), a body art (once), then
## the shop's best qi pills with the rest, keeping the pill's cost while it is still to claim.
static var spend_contribution := false
## QA-150: at most this many contribution qi pills a month (-1 = no cap; the pill claim and body art are unchanged).
static var qi_pill_cap := -1
static var contribution_log := {"pill_days": [], "pill": 0, "body": 0, "qi_items": 0, "qi_cost": 0, "qi_used": 0, "qi": 0}
const TRIAL_MIN_ODDS := 0.7
## SIM-030: the hints player takes the sect trial at these odds, and trains while they are lower.
const HINTS_TRIAL_ODDS := 0.6
## SIM-030: print every trial attempt the hints player makes (day, odds, won).
static var trial_log := false
## SIM-035/SIM-093: when true the hints player acts on the contest lines ("Outer contest opens today", "is open this month"): walks to the hall and enters.
## On by default since SECT-050 made the outer contest the only road to rank 1; sect_year.gd --no-contest restores the old player.
static var enter_contests := true
## SIM-032: weeks the hints player trained for the sect trial (monotonic across runs; quiet_stretches.gd counts a rise as something new).
static var trial_train_total := 0
## SIM-010: the "hints" player. Once a week (4 a month) it acts on the first Next-steps line it can act on (goal line, then the
## hints) through the same GameState calls the curious policy uses, else meditates the week. It replaces the month's 30-day
## meditation and the end-of-month explore. hints_log: {"acted": {action: count}, "idle_weeks": n, "weeks": n,
## "unmatched": {normalised line: times it sat above the line acted on, or was the whole list}}. Part of the memo key.
const HINT_MAX_TRIES := 3
## PERF-027: microseconds spent per Next-steps source (see _next_steps), printed by quiet_stretches.gd --profile.
static var step_usec: Dictionary = {}
static var hints_policy := false
## GUIDE-294: --friends tally, reset per seed by simulate_first_hour.gd: day of the first congratulation (-1 never) and shared meditations.
static var friend_tally := {"first_congrat": -1, "meds": 0}
## SECT-053: the hints player acts on the "Prepare for the <rank> trial" line (wear armor, eat a meal).
static var prepare_policy := true
## GUIDE-279: print each week's top 4 hint lines and the action taken, until the first win (first_hour_presses.gd --trace=<seed>).
static var trace_first_win := false
## SIM-229: --trace-breakthrough prints each hints-player breakthrough attempt (day, odds, stones, pill, failures, armour).
static var trace_breakthrough := false
static var trace_work := false  # SIM-248: print each sect mission taken (day, id, days it took, contribution) so a long grind can be traced
static var trace_work_counts: Dictionary = {}
static var trace_spar := false  # SIM-296: log each training spar (day, partner, contest odds before/after, favor gained)
static var trace_spar_rows: Array[Dictionary] = []
static var trace_family := false  # SIM-307: per seed, the first day of each family step (courtship tier, proposal ready, marriage, pregnancy, birth)
static var family_days: Dictionary = {}
static var trace_line := ""  # the hint line _act_on_hint is acting on (SIM-248 trace)
## SIM-243: --patient-breakthrough: at the Foundation gate with odds under 40 in 100 and no pill, the hints player keeps
## earning (and buys the pill via the pill line) instead of attempting; it attempts at 40+, with a pill, or after 240 days.
static var patient_breakthrough := false
const PATIENT_ODDS := 0.40
const PATIENT_CAP_DAYS := 240
## SIM-102: --trace-tier2=<seed> (first_hour_presses.gd): each week's top 4 lines and action until the first tier-2 friend.
static var trace_tier2 := false
## FOLK-042: --trace-friend=<seed>: one line per week from Close friend until Sworn friend (see _trace_friend_week).
static var trace_friend := false
## SIM-297: --friend-trace=<seed>: every week from day 0, the best friend's favor, where they live vs where the player is, the sect state and the action taken.
static var trace_friend_all := false
## GUIDE-280: when set, every hints week appends {day, acted, line, top} here (quiet_stretches.gd --weeks prints the longest stretch's weeks).
static var week_trace: Array = []
## SIM-106: --empty-stretches. One row per weekly step {day, novel: [what is new since last week], acted, line}.
static var empty_stretches := false
static var empty_log: Array[Dictionary] = []
static var _novelty_prev: Dictionary = {}
## SIM-104: --duty-trace: one record per week of a rank 1+ member (day, days left in the sect month, progress/duty, region, route days home, duty line).
static var duty_probe_on := false
static var duty_probe: Array = []
static var record_weeks := false
## SIM-071: weekly card checks of the lend line: {"shown": weeks a "lend X a hand" line showed, "refused": of those, weeks Folk.lend_check refused it}.
static var lend_log := {"shown": 0, "refused": 0}
## SIM-040: the first day and the number of home_call trips (reset by the --firsts runner).
static var home_trips := {"first": -1, "count": 0}
## SIM-065: total_days before which a home_call whose errands all failed is not tried again (a 20-day round trip for nothing).
static var home_call_cooldown := -1
## SIM-033: the hints player acts on the lecture / style-teacher line in the same week as a 1-day friend kindness (rogue_season.gd).
static var weekly_extras := false
## SIM-297: only the SIM-080 part of weekly_extras: after another action, a player still where the friend is adds the 1-day lend (the
## lend line sits below the card's mission/goal lines, which each take the week, so a sim that acts once a week never lent: close_friend 6/10).
static var friend_extras := false
## SIM-057: a player who reads the card also attends the year-end gathering, delves a fair secret realm floor and crafts once.
static var follow_card := false
static var mission_first := false  # SIM-389: the hints player works a card mission line before the friend passes
## SIM-130: stones a gearless rogue saves before the sim stops taking headman errands for them.
const GEAR_SAVING_STONES := 30
static var hints_log := {"acted": {}, "idle_weeks": 0, "weeks": 0, "unmatched": {}}
## QA-145: once a month, before meditating, move to the faster spot Guidance.far_qi_offer names when it saves >= 30 days
## net of the round trip, and stay there (the new region is home from then on).
static var far_qi := false
## QA-156: once a month a sect member buys the treasury's best qi-gathering method manual with contribution (keeping the
## Foundation pill's claim while it is still to claim), learns it and makes it the main method. sect_method_log["month"]
## holds the day of each purchase (one per seed that made one), ["tech"] the technique ids.
static var sect_method := false
static var sect_method_log := {"day": [], "tech": []}
## QA-152: before any purchase, recharge the artifact when lives <= Guidance.LOW_ARTIFACT_LIVES and the stones cover it.
static var recharge_first := false
## QA-152: take only what Guidance.best_mission names (no odds rule of our own).
static var hint_missions := false
## QA-158: never join a sect (the rogue path).
static var stay_rogue := false
## SIM-123: the demonic newcomer: takes the most demonic enabled encounter choice and joins only the Blood Lotus Sect.
static var demonic_path := false
## SIM-012: --start=<region_id> moves the newcomer there at day 0 (the creation screen only offers data.start_region, so
## this is a what-if), --join=<sect_id> joins that sect at day 0 when it takes a mortal, else at the first chance.
static var start_region := ""
## SIM-149: --realm=N lifts the newcomer to layer 0 of realm N with that realm's typical techniques and gear (0 = a normal start).
static var start_realm := 0
## SIM-266: --profession=<id> gives the newcomer that profession at rank 0 (and its starter recipes) at day 0.
static var start_profession := ""
static var join_sect_id := ""
## QA-212: with artifact_report on, play() unseals each Creation Artifact function the day it is ready (cheapest first, never feeds stones)
## and artifact_log (per seed: {open: {id: day}, foundation: day, energy: {source: total}}) records when.
static var artifact_report := false
static var artifact_log: Array[Dictionary] = []
## QA-155: once a month a sect member buys the cheapest body-art manual the treasury sells (keeping the Foundation
## pill's claim while it is still to claim) or a merchant here sells for stones, learns it and practises it 7 days a
## month. trial_report (implied by body_art) records per seed the day the art was learned and the Core Disciple trial
## odds the first month a trial is open: body_art_log[seed] = {"learned": day or -1, "odds": float, "month": int}.
static var body_art := false
## SIM-202: --season-hunt makes the hints player take the in-season roamer here (double spoils) every week its win chance is 0.7+.
static var season_hunt := false
static var trial_report := false
static var body_art_log := {}
static var far_qi_day := -1  # QA-151: day the current seed arrived at the far spot, -1 before
static var far_qi_log := {"moved": 0, "month": [], "road_days": []}
const FAR_QI_MIN_SAVED := 30
## SIM-017: the hints player's menu presses (see PRESS_COST) and the first day and press count of each milestone, for
## tests/sim/first_hour_presses.gd. {"presses": n, "first": {milestone: {"day": d, "presses": n}}}, reset by play().
static var press_log := {"presses": 0, "first": {}}
## Menu presses per hinted action: open the menu, choose the entry, confirm. Walking to another region adds TRAVEL_PRESSES.
const PRESS_COST := {"talk": 3, "use_item": 3, "buy_qi": 3, "heal": 3, "chore": 3, "fight": 3, "great_beast": 6, "spar": 3, "sect_home": 0, "home_call": 0, "sect_report": 3, "mission": 3, "sell": 3, "lend": 3, "teacher": 4, "fish": 3, "armor": 6, "treasury": 3, "study": 3, "unseal": 3, "travel": 0, "practise": 3, "forage": 2, "explore": 2, "bounty": 3, "cook": 3, "trial": 3, "buy": 2, "other": 3}
const TRAVEL_PRESSES := 3
const MILESTONES: Array[String] = ["first_stage", "first_win", "first_friend", "friend_tier2", "close_friend", "sworn_friend", "first_lesson", "first_friend_scene", "first_technique", "first_gear", "first_breakthrough", "sect_joined"]


## PERF-004: unit tests that only read a run's result share one run per (seed, months, curious, no_help, wait, flags).
## A run is deterministic for those inputs (every sim flag belongs in the key); tests that read the statics (wolf_win_day, the logs) or pass a hook call play().
static var _memo := {}


static func play_cached(gs: Node, clock: Node, seed_value: int, months: int, curious: bool = false, no_help: bool = false, wait_for_pill: int = 0) -> Dictionary:
	var key := [seed_value, months, curious, no_help, wait_for_pill, tend, follow_defence, practise_hint, attempt_trials, heal_injuries, heal_far, village, spar_hint, chat_teacher, season_tasks, mission_monthly, steward_chores, steward_max_days, min_mission_odds, chase_best_mission, buy_qi, buy_qi_travel, hints_policy, demonic_path, enter_contests, prepare_policy, start_region, start_realm, start_profession, join_sect_id, shop_armor, spend_contribution, qi_pill_cap, far_qi, recharge_first, hint_missions, spiteful, use_tactics, sect_method, stay_rogue, body_art, season_hunt, trial_report, sect_report, core_report, activity_report, qi_probe]
	if not _memo.has(key):
		_memo[key] = play(gs, clock, seed_value, months, curious, Callable(), no_help, wait_for_pill)
		gs.end_session()
	return _memo[key]


## SIM-399: combat_started handler; a no-op unless `use_tactics`. Rates every tactic against the foe about to be fought.
static func _pick_tactic(enemy: Dictionary) -> void:
	if not use_tactics or _tactics_gs == null or _tactics_gs.player == null:
		return
	var pc: CharacterData = _tactics_gs.player
	var best := Combat.best_tactic(pc, _tactics_gs.data, enemy)
	tactic_log["fights"] += 1
	if best != pc.combat_tactic:
		tactic_log["switched"] += 1
		pc.combat_tactic = best


static func play(gs: Node, clock: Node, seed_value: int, months: int, curious: bool = false, month_hook: Callable = Callable(), no_help: bool = false, wait_for_pill: int = 0) -> Dictionary:
	_qi_seed = seed_value
	season_seed = seed_value
	_delved.clear()
	gs.rng.seed = seed_value
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var c := CharacterFactory.create("Newcomer", gs.data, rng)
	var saves: Node = gs.get_node("/root/SaveManager")
	var autosave_was: bool = saves.autosave_enabled
	saves.autosave_enabled = false  # a sim month must not write the autosave slot (QA-137)
	if start_realm > 0:
		_lift_to_realm(c, gs.data, start_realm)
	gs.start_session(c)
	gs.pending_event = ""
	if start_profession != "" and gs.data.professions.has(start_profession):
		c.professions[start_profession] = {"rank": 0, "xp": 0.0}
		Alchemy.grant_rank_recipes(c, gs.data)
	if start_region != "" and gs.data.regions.has(start_region):
		gs.current_region = start_region
	if join_sect_id != "" and c.is_rogue() and Sects.accepting_sects(c, gs.data).has(join_sect_id):
		gs.join_sect(join_sect_id)
	var bus: Node = gs.get_node("/root/EventBus")
	bus.clear_history()
	_tactics_gs = gs
	if not bus.combat_started.is_connected(_pick_tactic):
		bus.combat_started.connect(_pick_tactic)
	var out := {"layer_day": {}, "sect_day": -1, "rank_day": -1, "month_lines": [], "injuries": 0, "player": c, "kinds": [], "kind_sets": [], "stones": [], "realms": [], "first_win_day": -1, "first_style_day": -1, "first_win_enemy": "", "breaks": [], "bottleneck_day": {}, "waited_days": 0, "road": [], "contribution": [], "bottleneck_stones": -1, "month_days": [], "foe_wins": []}
	bounty_log["seen"] = {}
	press_log = {"presses": 0, "first": {}}
	_teach_rec = {"style_day": -1, "source": "", "bouts": 0, "mastered_day": -1, "chats": 0}
	out["teacher"] = _teach_rec
	far_qi_day = -1
	var done := {"no_help": no_help}
	# QA-063: remember the foe of the first real (non-spar) win; the day comes from the fights_won stat.
	var fight := {"enemy": "", "first_enemy": ""}
	var on_start := func(enemy: Dictionary) -> void: fight["enemy"] = "" if enemy.get("spar", false) else String(enemy.get("id", enemy.get("name", "?")))
	wolf_win_day = -1
	armor_log["day"] = -1
	var on_end := func(_name: String, victory: bool, _log: PackedStringArray) -> void:
		if victory and fight["enemy"] != "" and fight["first_enemy"] == "":
			fight["first_enemy"] = fight["enemy"]
		if victory and fight["enemy"] == "mist_wolf" and wolf_win_day < 0:
			wolf_win_day = clock.total_days
	bus.combat_started.connect(on_start)
	bus.combat_finished.connect(on_end)
	var open_injuries := {}
	var on_msg := func(text: String, category: String) -> void:
		_injury_sync(gs, c, clock.total_days, open_injuries, seed_value, text if category == "danger" else "")
	if injury_report:
		bus.message_posted.connect(on_msg)
	var sect_entry := {"seed": seed_value, "joined": -1, "away": 0, "months": 0, "skipped": 0, "paid": 0, "missions": 0, "lectures": 0, "chores": 0, "chore_days": 0, "chore_walk_days": 0, "chore_trips": 0, "foundation_day": -1, "rank1_day": -1, "short": [], "earned": [], "rank_held": {}, "rank_met": {}, "rank_short": {}, "rank_earned": {}, "last_contribution": 0}
	var on_sect_msg := func(text: String, _category: String) -> void:
		if text.contains("this month's stipend is withheld"):
			sect_entry["skipped"] += 1
			_bump(sect_entry["rank_short"], int(c.sect.get("rank", 0)) if not c.is_rogue() else -1)  # SECT-047
			var short := RegEx.create_from_string("\\((\\d+)/(\\d+) contribution\\)").search(text)  # QA-170: earned/duty
			var rank_now := int(c.sect.get("rank", 0)) if not c.is_rogue() else -1
			sect_entry["short"].append([rank_now, int(short.get_string(1)), int(short.get_string(2))] if short != null else [rank_now, -1, -1])
			if skip_trace:  # SIM-319: one line per withheld stipend
				print("  SKIP seed %d day %d rank %d %s st%d at %s earned/duty %s" % [seed_value, clock.total_days, rank_now, String(gs.data.realms[c.realm_index].id), c.stage, String(gs.current_region), (short.get_string(1) + "/" + short.get_string(2)) if short != null else "?"])
		elif text.begins_with("Mission complete:") and not c.is_rogue():
			var key := "missions_rank%d" % int(c.sect.get("rank", 0))  # QA-170
			sect_entry[key] = int(sect_entry.get(key, 0)) + 1
		elif text.begins_with("Your sect pays your monthly stipend"):
			sect_entry["paid"] += 1
			_bump(sect_entry["rank_met"], int(c.sect.get("rank", 0)) if not c.is_rogue() else -1)  # SECT-047
	if sect_report:
		bus.message_posted.connect(on_sect_msg)
	var act := {"seed": seed_value, "days": {}, "foundation_days": {}, "med_qi": 0.0, "med_days": 0, "found": false}
	var on_days := func(days: int) -> void:
		var kind := _activity_of(get_stack())
		var tally: Dictionary = act["days"]
		tally[kind] = int(tally.get(kind, 0)) + days
	if activity_report:
		clock.days_advanced.connect(on_days)
	var art_rec := {"open": {}, "foundation": -1, "energy": {}}
	if artifact_report:
		artifact_log.append(art_rec)
		ArtifactFunctions.gain_observer = func(source: String, amount: int) -> void:
			var tally: Dictionary = art_rec["energy"]
			tally[source] = int(tally.get(source, 0)) + amount
	_note_opening(gs, c, "start", seed_value)
	_talk_to_elder_mo(gs)
	_note_opening(gs, c, "talked to Elder Mo (no teaching asked)", seed_value)
	for chore in CHORES:
		gs.perform_deed(chore)
		_note_opening(gs, c, chore, seed_value)
	_use_qi_items(gs, c)
	for month in months:
		if not c.alive:
			break
		bus.clear_history()  # the log is capped, which would hide a month's lines from the count
		var mark := 0
		var qi_density := SPRING_DENSITY
		if far_qi:
			qi_density = _move_for_qi(gs, c, clock, month, qi_density, out)
		var kinds_pre := {}
		var qi_before := c.qi
		var realm_before_med := c.realm_index
		var probe_ok := qi_probe and month < 6 and c.injuries.is_empty() and not Cultivation.is_at_bottleneck(c, gs.data)
		var probe_stage := c.stage
		var probe_day: int = clock.total_days
		var probe_region: String = gs.current_region
		var probe_expected := 0.0
		var probe_used := 0.0
		if probe_ok:
			probe_used = gs._cultivation_density(qi_density, Calendar.DAYS_PER_MONTH)
			probe_ok = Cultivation.days_to_bottleneck(c, gs.data, probe_used) > Calendar.DAYS_PER_MONTH
			probe_expected = Cultivation.qi_per_day(c, gs.data, qi_density * gs.region_qi_density(Calendar.DAYS_PER_MONTH) * Sects.cultivation_bonus(c, gs.data))
		_walk_home_for_duty(gs, c, done, kinds_pre, clock.total_days)
		if hints_policy:
			kinds_pre.merge(_hints_month(gs, c, done, clock.total_days, qi_density))
		else:
			gs.cultivate(Calendar.DAYS_PER_MONTH, qi_density)
		if probe_ok and c.alive and c.stage == probe_stage and c.realm_index == realm_before_med and clock.total_days > probe_day:
			qi_probe_log.append({"seed": seed_value, "month": month + 1, "region": probe_region, "sect": not c.is_rogue(), "asked": qi_density, "used": probe_used, "bonus": Sects.cultivation_bonus(c, gs.data), "days": clock.total_days - probe_day, "measured": (c.qi - qi_before) / float(clock.total_days - probe_day), "expected": probe_expected})
		if not c.alive:
			break
		if activity_report and not act["found"] and c.realm_index == realm_before_med:
			act["med_qi"] += maxf(0.0, c.qi - qi_before)  # a month that ends below its start (injury, pill) gathered nothing we can read
			act["med_days"] += Calendar.DAYS_PER_MONTH
		var broke := false
		# QA-066: log every breakthrough attempt (and the first day each realm's bottleneck was seen, month-granular).
		if Cultivation.is_at_bottleneck(c, gs.data) and not out["bottleneck_day"].has(c.realm_index):
			out["bottleneck_day"][c.realm_index] = clock.total_days
			if c.realm_index == 1 and out["bottleneck_stones"] < 0:
				out["bottleneck_stones"] = c.item_count("spirit_stone")  # QA-146
		if Cultivation.can_attempt_breakthrough(c, gs.data) and _keeps_saving_for_pill(gs, c, out, wait_for_pill):
			out["waited_days"] += Calendar.DAYS_PER_MONTH
		elif Cultivation.can_attempt_breakthrough(c, gs.data):
			var stones_now := c.item_count("spirit_stone")
			# QA-072: take a held breakthrough pill right before the attempt, as the breakthrough window's "Take" button does.
			for pill_id in Guidance.breakthrough_item_ids(c, gs.data):
				gs.use_item(pill_id)
			var attempt := {"day": clock.total_days, "from_realm": c.realm_index, "chance": Cultivation.breakthrough_chance(c, gs.data), "pill": c.breakthrough_pill != "", "stones": stones_now, "contribution": Sects.contribution_balance(c), "method": Techniques.method_rate(c, gs.data)}
			var injuries_before := c.injuries.size()
			var realm_before := c.realm_index
			gs.attempt_breakthrough()
			attempt["success"] = c.alive and c.realm_index > realm_before
			attempt["injury"] = c.injuries.size() > injuries_before
			out["breaks"].append(attempt)
			broke = true
		_use_qi_items(gs, c)
		if c.is_rogue() and out["sect_day"] < 0 and not stay_rogue:
			for sect_id: String in Sects.accepting_sects(c, gs.data):
				if join_sect_id != "" and sect_id != join_sect_id:
					continue  # SIM-012: --join waits for that sect
				gs.join_sect(sect_id)
				break
		if not c.is_rogue() and out["sect_day"] < 0:
			out["sect_day"] = clock.total_days
		if not c.is_rogue() and int(c.sect["rank"]) >= 1 and out["rank_day"] < 0:
			out["rank_day"] = clock.total_days  # QA-136: first day (month-granular) as Inner Disciple or above
		if c.realm_index == 1 and not out["layer_day"].has(c.stage + 1):
			for layer in range(1, c.stage + 2):
				if not out["layer_day"].has(layer):
					out["layer_day"][layer] = clock.total_days
		var kinds := {}
		out["contribution"].append(Sects.contribution_balance(c) if c.is_rogue() else int(c.sect.get("contribution", 0)))
		for b: Dictionary in Bounties.offers(c, gs.data, clock.total_days, gs.current_region):
			if not bounty_log["seen"].has(b["id"]):
				bounty_log["seen"][b["id"]] = true
				var offered: Dictionary = bounty_log["offered"]
				offered[String(b["region"])] = int(offered.get(String(b["region"]), 0)) + 1
		_note_first_win(out, c, clock, fight)
		if hints_policy:
			kinds = kinds_pre
			# SIM-033: the hints player learns a style from a teacher or a manual; note it at the month end the way a lesson is noted.
			if out["first_style_day"] < 0 and Techniques.knows_kind(c, gs.data, "combat"):
				out["first_style_day"] = clock.total_days
		elif not curious:
			_retry_chores(gs, c)
			_note_first_win(out, c, clock, fight)
		if curious:
			kinds = _curious_month(gs, c, done, clock.total_days)
			_note_teacher_style(gs, c)
			if done.has("style_month") and out["first_style_day"] < 0:
				out["first_style_day"] = clock.total_days
			_note_first_win(out, c, clock, fight)
		var home_region: String = gs.current_region
		if not hints_policy:
			gs.explore()
			if explore_observer.is_valid():
				explore_observer.call(home_region, 1)
		_note_first_win(out, c, clock, fight)
		var counts := {}
		for i in range(mark, bus.history.size()):
			var cat: String = bus.history[i]["category"]
			_note_road(gs, out, String(bus.history[i]["text"]))
			counts[cat] = int(counts.get(cat, 0)) + 1
		out["month_lines"].append(counts)
		out["kinds"].append(kinds.size())
		var with_break := kinds.duplicate()
		if broke:
			with_break["breakthrough"] = true
		out["kind_sets"].append(with_break)
		out["stones"].append(c.item_count("spirit_stone"))
		out["month_days"].append(clock.total_days)
		out["foe_wins"].append(c.wins_by_foe.duplicate())  # SIM-345: wins per foe id at each month end (--foe-table)
		out["realms"].append(Cultivation.realm_label(c, gs.data))
		if injury_report:
			_injury_sync(gs, c, clock.total_days, open_injuries, seed_value, "")
		if sect_report and not c.is_rogue():
			if sect_entry["joined"] < 0:
				sect_entry["joined"] = clock.total_days
			sect_entry["months"] += 1
			var rk := int(c.sect.get("rank", 0))  # SECT-047: months held and contribution earned per rank
			_bump(sect_entry["rank_held"], rk)
			var contrib_now := int(c.sect.get("contribution", 0))
			_bump(sect_entry["rank_earned"], rk, maxi(0, contrib_now - int(sect_entry["last_contribution"])))
			sect_entry["last_contribution"] = contrib_now
			if c.realm_index >= 2 and int(sect_entry["foundation_day"]) < 0:
				sect_entry["foundation_day"] = clock.total_days  # QA-227
			if gs.current_region != (gs.data.sects[c.sect["id"]] as SectDef).home_region:
				sect_entry["away"] += Calendar.DAYS_PER_MONTH
		if activity_report and not act["found"] and c.realm_index >= 2:
			act["found"] = true
			act["foundation_days"] = (act["days"] as Dictionary).duplicate()
			act["foundation_day"] = clock.total_days
		if artifact_report:
			_artifact_month(gs, c, clock.total_days, art_rec)
		if month_hook.is_valid():
			month_hook.call(month)
	if artifact_report:
		ArtifactFunctions.gain_observer = Callable()
	if activity_report:
		clock.days_advanced.disconnect(on_days)
		act["sect"] = "rogue" if c.is_rogue() else String(c.sect["id"])
		activity_log.append(act)
	if injury_report:
		bus.message_posted.disconnect(on_msg)
	if sect_report:
		bus.message_posted.disconnect(on_sect_msg)
		sect_entry["missions"] = LifeStats.get_stat(c, "missions_done")
		sect_entry["lectures"] = LifeStats.get_stat(c, "lectures_attended")
		sect_entry["chores"] = int(done.get("chores", 0))
		sect_entry["chore_days"] = int(done.get("chore_days", 0))  # QA-228
		sect_entry["chore_walk_days"] = int(done.get("chore_walk_days", 0))
		sect_entry["chore_trips"] = int(done.get("chore_trips", 0))
		sect_entry["rank1_day"] = int(out["rank_day"])
		sect_entry["end_day"] = clock.total_days
		sect_log.append(sect_entry)
	bus.combat_started.disconnect(on_start)
	bus.combat_finished.disconnect(on_end)
	out["style_month"] = int(done.get("style_month", -1))
	out["fair_log"] = done.get("fair_log", {"listed": [], "taken": [], "by_kind": {}})
	out["injuries"] = c.injuries.size()
	out["recharges"] = int(done.get("recharges", 0))
	out["no_hint_months"] = int(done.get("no_hint_months", 0))
	out["trials_won"] = int(done.get("trials_won", 0))
	out["trials_lost"] = int(done.get("trials_lost", 0))
	out["sect_rank"] = -1 if c.is_rogue() else int(c.sect["rank"])
	out["lives"] = c.artifact_lives
	out["fights_won"] = LifeStats.get_stat(c, "fights_won")
	out["fights_lost"] = LifeStats.get_stat(c, "fights_lost")
	out["fights_fled"] = LifeStats.get_stat(c, "threats_fled")
	saves.autosave_enabled = autosave_was
	return out


## QA-171: name the activity behind a clock advance from the stack (frame 0 is the signal handler, 1 GameClock.advance,
## 2 GameState._pass_time, 3 the GameState action that spent the days).
static func _activity_of(stack: Array) -> String:
	if stack.size() < 4:
		return "other"
	var fn := String(stack[3].get("function", ""))
	if fn == "cultivate" or fn == "cultivate_in_seclusion":
		return "meditation"
	if fn == "travel":
		return "travel"
	if fn.contains("mission"):
		return "missions"
	if fn.contains("lecture"):
		return "lectures"
	if fn.contains("fight") or fn.contains("combat") or fn.contains("explore") or fn.contains("hunt") or fn.contains("spar") or fn.contains("bounty"):
		return "fights"
	if fn.contains("work") or fn.contains("craft") or fn.contains("brew") or fn.contains("forge") or fn.contains("deed") or fn.contains("chore") or fn.contains("steward") or fn.contains("gather") or fn.contains("harvest") or fn.contains("fish") or fn.contains("tend") or fn.contains("mine"):
		return "work"
	return "other:" + fn


## QA-212: unseal every function that is ready, cheapest first (the day is month-granular), and note the day Foundation is reached.
static func _artifact_month(gs: Node, c: CharacterData, day: int, rec: Dictionary) -> void:
	if int(rec["foundation"]) < 0 and c.realm_index >= 2:
		rec["foundation"] = day
	while c.alive:
		var ready := ArtifactFunctions.ready_to_unseal(c, gs.data, gs.world_flags)
		if ready.is_empty():
			return
		ready.sort_custom(func(a: String, b: String) -> bool:
			return int(ArtifactFunctions.get_def(gs.data, a).get("unlock", {}).get("energy", 0)) < int(ArtifactFunctions.get_def(gs.data, b).get("unlock", {}).get("energy", 0)))
		gs.unlock_artifact_function(ready[0])
		if not ArtifactFunctions.is_unlocked(c, ready[0]):
			return
		rec["open"][ready[0]] = day


## QA-118: remember the id of a road encounter ("On the road: <text>" in the log) so the sim can list them.
static func _note_road(gs: Node, out: Dictionary, text: String) -> void:
	if not text.begins_with("On the road: "):
		return
	var body := text.substr(13)
	for id: String in gs.data.encounters:
		var enc_text := String(gs.data.encounters[id].get("text", ""))
		if "road" in gs.data.encounters[id].get("tags", []) and enc_text != "" and body.begins_with(enc_text.substr(0, 40)):
			out["road"].append(id)
			return


## QA-076: true while the player is at the Qi Refining -> Foundation bottleneck with no pill and still has waiting days.
static func _keeps_saving_for_pill(gs: Node, c: CharacterData, out: Dictionary, wait_for_pill: int) -> bool:
	if wait_for_pill <= 0 or c.realm_index != 1 or int(out["waited_days"]) >= wait_for_pill:
		return false
	if c.breakthrough_pill != "" or not Guidance.breakthrough_item_ids(c, gs.data).is_empty():
		return false
	return not Guidance.next_realm_pill(c, gs.data).is_empty()


## QA-069: once a month in the village, an uninjured newcomer tries again any chore
## fight they lost at day 0 once the odds are at least "Even" (0.7).
static func _retry_chores(gs: Node, c: CharacterData) -> void:
	if not c.alive or gs.current_region != "qingshi_village" or not c.injuries.is_empty():
		return
	for chore in CHORES:
		var deed: Dictionary = gs.data.deeds.get(chore, {})
		var enemy_id := String(deed.get("enemy", ""))
		if enemy_id == "" or gs.world_flags.has(String(deed.get("blocked_by_flag", ""))):
			continue
		if Combat.win_chance(c, gs.data, gs.data.enemies[enemy_id]) >= 0.7:
			gs.perform_deed(chore)


static func _note_first_win(out: Dictionary, c: CharacterData, clock: Node, fight: Dictionary) -> void:
	if out["first_win_day"] < 0 and LifeStats.get_stat(c, "fights_won") >= 1:
		out["first_win_day"] = clock.total_days
		out["first_win_enemy"] = fight["first_enemy"]


## QA-082: the "explore" entries Fights you can win lists now, keyed by foe name -> rated chance, plus a
## sink that collects the fights the next explore_many meets ({name, won}). A listed foe met while
## exploring counts as "taken" (the player did not choose it, but it is the fight the list promised).
static func _explore_watched(gs: Node, c: CharacterData, today: int) -> Dictionary:
	var listed := {}
	for f: Dictionary in Guidance.fair_fights(c, gs.data, gs.world_flags, today, gs.current_region):
		if String(f["kind"]) == "explore":
			listed[String(f["enemy"])] = float(f["chance"])
	var seen := {"listed": listed, "met": [], "name": ""}
	var bus: Node = gs.get_node("/root/EventBus")
	var on_start := func(enemy: Dictionary) -> void: seen["name"] = String(enemy.get("name", ""))
	var on_end := func(_n: String, victory: bool, _log: PackedStringArray) -> void: seen["met"].append({"name": seen["name"], "won": victory})
	bus.combat_started.connect(on_start)
	bus.combat_finished.connect(on_end)
	seen["off"] = func() -> void:
		bus.combat_started.disconnect(on_start)
		bus.combat_finished.disconnect(on_end)
	return seen


static func _log_explore_fights(done: Dictionary, seen: Dictionary) -> void:
	seen["off"].call()
	seen.erase("off")  # QA-099: on_start captures `seen`, which held the lambda that captures on_start
	if not done.has("fair_log"):
		done["fair_log"] = {"listed": [], "taken": [], "by_kind": {}}
	for m: Dictionary in seen["met"]:
		if seen["listed"].has(m["name"]):
			done["fair_log"]["taken"].append({"kind": "explore", "chance": float(seen["listed"][m["name"]]), "won": m["won"]})


## QA-090: every sim exploration goes through here so a caller can watch it. `explore_observer`
## (optional, `func(region_id: String, days: int)`) runs after each explore_many.
static var explore_observer: Callable = Callable()


static func _explore(gs: Node) -> void:
	var region: String = gs.current_region
	var days: int = gs.explore_many(7)
	if explore_observer.is_valid():
		explore_observer.call(region, days)


## QA-092: a bitter rival spoils gathering in forest/marsh/mountain regions, so the curious player
## walks to the nearest such region (direct route) for the month's exploring. Returns the region to
## come back to ("" = no detour).
static func _bitter_detour(gs: Node, c: CharacterData) -> String:
	var rv := Rivals.rival_of(c, gs.npcs)
	if rv == null or Rivals.attitude(c, rv, int(gs.npc_favor.get(rv.id, 0)), gs.data) != "bitter":
		return ""
	var spoils_tags: Array = gs.data.encounters["rival_spoils_gathering"]["tags"]
	var tagged := func(region_id: String) -> bool:
		for t: String in gs.data.regions.get(region_id, {}).get("encounter_tags", []):
			if t in spoils_tags:
				return true
		return false
	if tagged.call(gs.current_region):
		return ""
	var home: String = gs.current_region
	var best := ""
	var best_days := 1 << 30
	for r: Dictionary in Exploration.routes(c, gs.data, home):
		if r["ok"] and tagged.call(r["to"]) and int(r["days"]) < best_days:
			best = String(r["to"])
			best_days = int(r["days"])
	if best == "":
		return ""
	gs.travel(best)
	return home if gs.current_region == best else ""


## QA-163: diff c.injuries against the open entries: new ids are logged (with the danger line that announced
## them), vanished ids are closed.
static func _injury_sync(gs: Node, c: CharacterData, day: int, open: Dictionary, seed_value: int, news: String) -> void:
	for id: String in c.injuries.keys():
		if open.has(id):
			continue
		var entry := {"seed": seed_value, "id": id, "day": day, "region": gs.current_region, "news": news, "days": int(c.injuries[id]), "qi_lost": Injuries.qi_days_lost_for(c, gs.data, id), "stones": c.item_count("spirit_stone"), "contribution": Sects.contribution_balance(c) if not c.is_rogue() else -1, "cost": Medicine.clinic_cost(c, gs.data, id), "mult": float(gs.data.injuries.get(id, {}).get("cultivation_mult", 1.0)), "end": -1, "treated": false, "how": "open"}
		open[id] = entry
		injury_log.append(entry)
	for id: String in open.keys():
		if news != "" and String(open[id]["news"]) == "" and news.begins_with(Injuries.injury_name(gs.data, id)):
			open[id]["news"] = news  # the combat/breakthrough line synced the injury first; the danger line follows
		if not c.injuries.has(id):
			var e: Dictionary = open[id]
			e["end"] = day
			e["treated"] = day - int(e["day"]) < int(e["days"]) - 2
			# SIM-109: how it ended: waited, a treasury claim (contribution fell), a purchase (stones fell: clinic or pill), else an owned item.
			var how := "waited"
			if e["treated"]:
				if c.is_rogue() or Sects.contribution_balance(c) >= int(e["contribution"]):
					how = "stones (clinic/pill)" if c.item_count("spirit_stone") < int(e["stones"]) else "owned item"
				else:
					how = "treasury"
			e["how"] = how
			open.erase(id)


## The extra things a curious player does in one month: explore weekly, one
## harmless deed, one sect mission, one chat (once), deliver orders. Returns the
## set of action kinds done.
static func _curious_month(gs: Node, c: CharacterData, done: Dictionary, today: int) -> Dictionary:
	var kinds := {}
	if recharge_first and c.alive and c.artifact_lives >= 0 and c.artifact_lives <= Guidance.LOW_ARTIFACT_LIVES:
		if CreationArtifact.check_recharge(c, gs.data) == "" and c.item_count("spirit_stone") >= CreationArtifact.recharge_cost(c, gs.data):
			gs.recharge_artifact()
	if heal_injuries and c.alive and not c.injuries.is_empty():
		var stones_before := c.item_count("spirit_stone")
		var log := {"healed": 0}
		_heal_before_fighting(gs, c, log)
		heal_log["healed"] += int(log["healed"])
		heal_log["stones"] += maxi(0, stones_before - c.item_count("spirit_stone"))
	if heal_far and c.alive and not c.injuries.is_empty():
		_heal_far(gs, c)
	if village and c.alive:
		_village_month(gs, c)
	if follow_defence:
		_follow_defence_hint(gs, c)
	if practise_hint:
		_follow_practice_hint(gs, c)
	if season_tasks and c.alive:
		_season_task_month(gs, c)
	var detour_home := _bitter_detour(gs, c)
	for week in 3:
		if not c.alive:
			return kinds
		_follow_spar_hint(gs, c, today + week * 7)
		if season_tasks and c.alive:
			if week > 0:
				_season_task_month(gs, c)  # SEASON-026: the pass runs weekly
			_season_festival_watch(gs, c)
		if chat_teacher and c.alive:
			_chat_teacher_week(gs, c)
		if not c.alive:
			return kinds
		var seen := _explore_watched(gs, c, today)
		_explore(gs)
		_log_explore_fights(done, seen)
		kinds["explore"] = true
		if gs.pending_encounter != "":
			gs.choose_encounter(encounter_choice(c, gs.data, gs.data.encounters[gs.pending_encounter], gs.world_flags, gs.npcs))
		if gs.pending_threat != "":
			gs.face_threat(false)
	if season_tasks and c.alive:
		_season_task_month(gs, c)  # SEASON-026: the fourth weekly pass
	if detour_home != "" and c.alive:
		gs.travel(detour_home)
	if not c.alive:
		return kinds
	_buy_breakthrough_pill(gs, c, done)
	if not c.alive:
		return kinds
	if buy_qi:
		_buy_qi_pills(gs, c)
	if spend_contribution and not c.is_rogue():
		_spend_contribution(gs, c)
	if sect_method and not c.is_rogue():
		_buy_sect_method(gs, c)
	if body_art or trial_report:
		_body_art_month(gs, c, today)
	if shop_armor:
		_shop_for_armor(gs, c)
	# SIM-339: the first day armor is worn, however it got there (this smithy trip, the Prepare line, the best-buy card).
	if armor_log["day"] < 0 and c.alive and String(c.equipment.get("armor", "")) != "":
		armor_log["day"] = gs.get_node("/root/GameClock").total_days
	var region: Dictionary = gs.data.regions.get(gs.current_region, {})
	for place: Dictionary in region.get("places", []):
		var ctx := String(place.get("deed_context", ""))
		if ctx == "" or kinds.has("deed"):
			continue
		for opt: Dictionary in Deeds.options(c, gs.data, ctx, gs.world_flags, today):
			var deed: Dictionary = opt["deed"]
			if opt["disabled"] or opt["lethal"] or done.has(deed["id"]) or deed.has("enemy") or int(deed.get("effects", {}).get("alignment", 0)) < 0:
				continue
			done[deed["id"]] = true
			gs.perform_deed(deed["id"])
			kinds["deed"] = true
			break
	# QA-067: what "Fights you can win" would list this month (empty list = a month of no suggestion).
	var fair := Guidance.fair_fights(c, gs.data, gs.world_flags, today, gs.current_region) if c.alive else ([] as Array[Dictionary])
	if not done.has("fair_log"):
		done["fair_log"] = {"listed": [], "taken": [], "by_kind": {}}
	done["fair_log"]["listed"].append(fair.size())
	for f: Dictionary in fair:
		var k := String(f.get("kind", ""))
		done["fair_log"]["by_kind"][k] = int(done["fair_log"]["by_kind"].get(k, 0)) + 1
	if mission_report_on and not c.is_rogue() and c.alive and int(c.sect.get("rank", 0)) == 0:
		_note_missions(gs, c)
	if not c.is_rogue() and c.alive and mission_monthly and int(c.sect.get("rank", 0)) <= 1:
		_take_monthly_mission(gs, c, done, kinds, fair, today)
	elif not c.is_rogue() and c.alive:
		if chase_best_mission:
			# QA-134: the hint names the best-paying mission ("The best pays N contribution"); take it, up to 3 a month.
			for _i in 3:
				var best := Guidance.best_mission(c, gs.data, gs.world_flags)
				if c.alive and best == "" and _i == 0:
					done["no_hint_months"] = int(done.get("no_hint_months", 0)) + 1  # QA-154
				if not c.alive or best == "" or not _mission_is_sane(gs, c, best, done, today):
					break
				_take_one_mission(gs, c, done, kinds, fair, best, today)
		else:
			for mission_id in Sects.available_missions(c, gs.data, gs.world_flags):
				if Sects.check_mission(c, gs.data, mission_id, gs.world_flags) != "" or not _mission_is_sane(gs, c, mission_id, done, today):
					continue
				_take_one_mission(gs, c, done, kinds, fair, mission_id, today)
				break
	if steward_chores and c.alive and not c.is_rogue():
		_do_steward_chores(gs, c, done, kinds, today)
	_attempt_open_trial(gs, c, done, kinds)
	_take_listed_deed(gs, c, done, fair, kinds, today)
	_take_listed_bounty(gs, c, done, fair, kinds)
	if not done.get("saving", false):
		if _recharge_with_spare_stones(gs, c):
			done["recharges"] = int(done.get("recharges", 0)) + 1
	_learn_fighting_style(gs, c, done, today)
	if not done.has("talk") and c.alive:
		for npc_id: String in gs.npcs:
			gs.start_dialogue(npc_id)
			if gs.in_dialogue():
				done["talk"] = true
				kinds["talk"] = true
				for choice: Dictionary in gs.dialogue_view().get("choices", []):
					if not choice.get("disabled", false):
						gs.choose_dialogue(int(choice["index"]))
						break
				if gs.in_dialogue():
					gs.end_dialogue()
				break
	for i in range(c.commissions.size() - 1, -1, -1):
		if c.alive and Commissions.check_deliver(c, gs.data, i) == "":
			gs.deliver_commission(i)
			kinds["commission"] = true
	if c.alive:
		_everything_month(gs, c, kinds, today, bool(done.get("no_help", false)))
	return kinds


## QA-227: the steward chore the duty hint names: while this month's duty is unmet and <= STEWARD_LAST_DAYS remain, do the
## best-paying chore of the home hall's steward (same deed the steward menu runs), walking there first when the hall is
## <= steward_max_days route days away. sect_log counts them via done["chores"] (read by play's report).
static func _do_steward_chores(gs: Node, c: CharacterData, done: Dictionary, kinds: Dictionary, today: int) -> void:
	var duty := Sects.monthly_duty(c, gs.data)
	if duty <= 0 or Sects.duty_progress(c) >= duty or bool(c.sect.get("duty_grace", false)):
		return
	var sect: SectDef = gs.data.sects[c.sect["id"]]
	var hall := sect.home_region
	var start: String = gs.current_region
	if start != hall:
		var d := Guidance.route_days(c, gs.data, start, hall)
		if d <= 0 or d > steward_max_days:
			return
		_walk_to(gs, c, hall)
	if c.alive and gs.current_region == hall:
		_run_chores(gs, c, duty, done, kinds, today)
	if c.alive and gs.current_region != start:
		_walk_to(gs, c, start)


## QA-228: do the steward's best-paying chore until this month's duty is met (or the sect month ends); done["chore_days"] counts the days.
static func _run_chores(gs: Node, c: CharacterData, duty: int, done: Dictionary, kinds: Dictionary, today: int) -> void:
	var hall := (gs.data.sects[c.sect["id"]] as SectDef).home_region
	var month_idx := c.age_days / Calendar.DAYS_PER_MONTH
	var progressed := true
	while progressed and c.alive and Sects.duty_progress(c) < duty and c.age_days / Calendar.DAYS_PER_MONTH == month_idx:
		progressed = false
		var best := {}
		var best_rate := 0.0
		for place: Dictionary in gs.data.regions.get(hall, {}).get("places", []):
			var ctx := String(place.get("deed_context", ""))
			if String(place.get("type", "")) != "deed_giver" or ctx == "":
				continue
			for opt: Dictionary in Deeds.options(c, gs.data, ctx, gs.world_flags, today):
				var deed: Dictionary = opt["deed"]
				var gain := int(deed.get("effects", {}).get("contribution", 0))
				if opt["disabled"] or not deed.get("requires", {}).has("sect") or gain <= 0:
					continue
				var rate := float(gain) / float(maxi(1, int(deed.get("days", 1))))
				if rate > best_rate:
					best_rate = rate
					best = deed
		if best.is_empty():
			break
		var before := c.age_days
		gs.perform_deed(String(best["id"]))
		done["chore_days"] = int(done.get("chore_days", 0)) + (c.age_days - before)
		done["chores"] = int(done.get("chores", 0)) + 1
		kinds["deed"] = true
		progressed = true


## QA-228: at the start of a sect month, when the duty is projected short (earned so far + the smallest mission on the board,
## if --mission-monthly is on, < the rank's duty), walk to the home hall, do chores until the duty is met or the month ends, and
## walk back to where the member stood. done["chore_walk_days"] counts the days spent walking, done["chore_trips"] the trips.
static func _walk_home_for_duty(gs: Node, c: CharacterData, done: Dictionary, kinds: Dictionary, today: int) -> void:
	if not steward_chores or not c.alive or c.is_rogue():
		return
	var duty := Sects.monthly_duty(c, gs.data)
	if duty <= 0 or bool(c.sect.get("duty_grace", false)):
		return
	var projected := Sects.duty_progress(c)
	if mission_monthly and int(c.sect.get("rank", 0)) <= 1:
		var least := 0
		for id: String in Sects.available_missions(c, gs.data, gs.world_flags):
			if Sects.check_mission(c, gs.data, id, gs.world_flags) == "":
				var gain := int(gs.data.sect_missions[id].get("contribution", 0))
				least = gain if least == 0 else mini(least, gain)
		projected += least
	if projected >= duty:
		return
	var hall := (gs.data.sects[c.sect["id"]] as SectDef).home_region
	var start: String = gs.current_region
	if start != hall:
		var d := Guidance.route_days(c, gs.data, start, hall)
		if d <= 0:
			return
		var before := c.age_days
		_walk_to(gs, c, hall)
		done["chore_walk_days"] = int(done.get("chore_walk_days", 0)) + (c.age_days - before)
	if c.alive and gs.current_region == hall:
		done["chore_trips"] = int(done.get("chore_trips", 0)) + 1
		_run_chores(gs, c, duty, done, kinds, today)
	if c.alive and gs.current_region != start:
		var before2 := c.age_days
		_walk_to(gs, c, start)
		done["chore_walk_days"] = int(done.get("chore_walk_days", 0)) + (c.age_days - before2)


static func _walk_to(gs: Node, c: CharacterData, target: String) -> void:
	for _hop in 8:
		if gs.current_region == target or not c.alive:
			return
		if hints_policy and not _delving:
			_delve_month(gs, c, false)  # SIM-079: a long road (97 days to claim a manual) must not eat the realm's window
			if gs.current_region == target or not c.alive:
				return
		if craft_debug:
			var st := get_stack()
			var who: Array[String] = []
			for fr in st.slice(1, 5):
				who.append("%s:%d" % [fr["function"], fr["line"]])
			print("walkdbg day %d %s -> %s via %s" % [_day(gs), gs.current_region, target, " < ".join(who)])
		var before: String = gs.current_region
		var next := Guidance.first_hop(c, gs.data, before, target)
		if next == "":
			return
		gs.travel(next)
		if gs.current_region == before:
			return


## QA-136: when the hint says "The trial for <rank> is open" and its odds are >= TRIAL_MIN_ODDS, walk to a sect hall
## (the current region's, else the first region with one), attempt the trial through GameState and walk home.
## done["trials_won"] / done["trials_lost"] count the outcomes.
static func _attempt_open_trial(gs: Node, c: CharacterData, done: Dictionary, kinds: Dictionary, min_odds: float = TRIAL_MIN_ODDS) -> void:
	if not attempt_trials or not c.alive or c.is_rogue() or not c.injuries.is_empty():
		return
	if Guidance.trial_odds(c, gs.data) < min_odds:
		return
	var home: String = gs.current_region
	var hall_region := ""
	for rid: String in ([home] + gs.data.regions.keys()):
		for place: Dictionary in gs.data.regions.get(rid, {}).get("places", []):
			if String(place.get("type", "")) == "sect_hall":
				hall_region = rid
				break
		if hall_region != "":
			break
	if hall_region == "":
		return
	if home != hall_region:
		gs.travel(hall_region)
		if gs.current_region != hall_region or not c.alive:
			return
	var rank_before := int(c.sect["rank"])
	gs.attempt_promotion_trial()
	var won := c.alive and not c.is_rogue() and int(c.sect["rank"]) > rank_before
	done["trials_won" if won else "trials_lost"] = int(done.get("trials_won" if won else "trials_lost", 0)) + 1
	kinds["trial"] = true
	if home != hall_region and c.alive:
		gs.travel(home)


## QA-072: from Qi Refining 7th Layer, when Guidance.next_realm_pill names a pill a merchant sells, stop optional
## spending (done["saving"]) once stones reach 60% of its price and buy it as soon as they cover it (travelling to
## the merchant's region and back). The pill is taken right before the attempt (see play).
## QA-145: see far_qi. Returns the density to meditate at this month: the offered spot's after a move, else `density`
## (the Spirit Spring while still in Qingshi; the best local spot once the player has moved).
static func _move_for_qi(gs: Node, c: CharacterData, clock: Node, month: int, density: float, out: Dictionary) -> float:
	if out.has("far_qi_region"):
		return float(Guidance.best_qi_in_region(c, gs.data, gs.current_region, gs.world_flags)["density"])
	var offer := Guidance.far_qi_offer(c, gs.data, gs.current_region, gs.world_flags, density)
	if offer.is_empty() or int(offer["away"]) <= 0 or int(offer["days_here"]) - int(offer["days_far"]) - 2 * int(offer["away"]) < FAR_QI_MIN_SAVED:
		return density
	var target := String(offer["region"])
	var start: int = clock.total_days
	for hop in 12:
		if gs.current_region == target or not c.alive:
			break
		var next := Guidance.first_hop(c, gs.data, gs.current_region, target)
		if next == "":
			break
		var before: String = gs.current_region
		gs.travel(next)
		if gs.current_region == before:
			break
	if gs.current_region != target:
		return density
	far_qi_log["moved"] += 1
	far_qi_log["month"].append(month + 1)
	far_qi_log["road_days"].append(clock.total_days - start)
	out["far_qi_region"] = target
	far_qi_day = clock.total_days
	return float(Guidance.best_qi_in_region(c, gs.data, target, gs.world_flags)["density"])


## SIM-243: true while the patient hints player holds off a long-shot major breakthrough (odds < 40 in 100, no pill held).
static func _patient_wait(gs: Node, c: CharacterData, done: Dictionary, day: int) -> bool:
	if not patient_breakthrough:
		return false
	if c.breakthrough_pill != "" or not Guidance.breakthrough_items(c, gs.data).is_empty():
		return false
	if Cultivation.breakthrough_chance(c, gs.data) >= PATIENT_ODDS:
		return false
	var since: int = done.get_or_add("patient_since", day)
	if day - since >= PATIENT_CAP_DAYS:
		if trace_breakthrough:
			print("BT patient cap reached day %d" % day)
		return false
	if trace_breakthrough and day == since:
		print("BT patient wait starts day %d odds %.2f stones %d" % [day, Cultivation.breakthrough_chance(c, gs.data), c.item_count("spirit_stone")])
	return true


static func _buy_breakthrough_pill(gs: Node, c: CharacterData, done: Dictionary) -> void:
	done["saving"] = false
	if c.realm_index != 1 or c.stage < 6 or c.breakthrough_pill != "" or not Guidance.breakthrough_items(c, gs.data).is_empty():
		return
	# QA-157: an Inner Disciple claims the pill from the sect treasury (GUIDE-132) instead of paying stones for it.
	if Guidance.sect_pill_claimable(c, gs.data):
		var claim_id := String(Guidance.sect_pill_entry(c, gs.data)["item_id"])
		if Sects.check_purchase(c, gs.data, claim_id) == "":
			gs.buy_with_contribution(claim_id)
			if c.item_count(claim_id) > 0:
				return
	var pill := Guidance.next_realm_pill(c, gs.data)
	if pill.is_empty():
		return
	var pill_id := String(pill["id"])
	var region_id := ""
	for rid: String in gs.data.regions:
		for place: Dictionary in gs.data.regions[rid].get("places", []):
			if String(place.get("type", "")) == "merchant" and Items.merchant_sells(gs.data, pill, place.get("stock_tags", []), int(place.get("max_price", 0))):
				region_id = rid
				break
		if region_id != "":
			break
	if region_id == "":
		return
	var price := Reputation.buy_price(c, gs.data, pill_id, "", gs.buy_multiplier())
	var stones := c.item_count("spirit_stone")
	done["saving"] = stones * 10 >= price * 6
	if stones < price:
		return
	var home: String = gs.current_region
	if home != region_id:
		_walk_to(gs, c, region_id)  # SIM-090: seed 4 stood in Azure Peak with 804 stones, where Qingshi is two hops, not one road
		if gs.current_region != region_id:
			return
	if c.alive:
		gs.buy_item(pill_id)
	if home != region_id and c.alive:
		_walk_to(gs, c, home)


## QA-140: see shop_armor. Gate and budget mirror Guidance.armor_hint: an unarmored Qi Refining fighter who knows a
## combat style. Stones plus what the local buyer pays for loot must cover armor sold in the nearest region that has
## one; sell here, travel there, buy, wear, travel back.
static func _shop_for_armor(gs: Node, c: CharacterData) -> void:
	if c.realm_index != 1 or c.stage < Guidance.ARMOR_HINT_MIN_STAGE or c.equipment.get("armor", "") != "" or not Techniques.knows_kind(c, gs.data, "combat"):
		return
	var home: String = gs.current_region
	var offer := Guidance.sell_offer(c, gs.data, home)
	var budget := c.item_count("spirit_stone") + int(offer.get("total", 0))
	var far := Guidance.nearest_selling(c, gs.data, home, func(r: String) -> String: return Guidance.affordable_armor(c, gs.data, r, budget))
	if far.is_empty():
		return
	var armor_id: String = far["result"]
	var region_id: String = far["region_id"]
	if c.item_count("spirit_stone") < Guidance.merchant_price(c, gs.data, region_id, armor_id) and not offer.is_empty():
		_sell_loot_here(gs, c, home)
	if c.item_count("spirit_stone") < Guidance.merchant_price(c, gs.data, region_id, armor_id):
		return
	if region_id != home:
		gs.travel(region_id)
		if gs.current_region != region_id:
			return
		armor_log["trips"] += 1
	if c.alive:
		gs.buy_item(armor_id)
		if c.item_count(armor_id) > 0:
			gs.equip_item(armor_id)
			if armor_log["day"] < 0:
				armor_log["day"] = gs.get_node("/root/GameClock").total_days
	if region_id != home and c.alive:
		gs.travel(home)


## QA-140: sells every sellable stack the best buyer in `region_id` takes (the Sell all button).
static func _sell_loot_here(gs: Node, c: CharacterData, region_id: String) -> void:
	var best_ids: Array = []
	var best_total := 0
	for place: Dictionary in gs.data.regions[region_id].get("places", []):
		if String(place.get("type", "")) != "merchant":
			continue
		var ids := Items.bulk_sell_ids(c, gs.data, place.get("stock_tags", []), place.get("buy_tags", []))
		var total := Items.bulk_sell_total(c, gs.data, ids)
		if total > best_total:
			best_total = total
			best_ids = ids
	if best_ids.is_empty():
		return
	armor_log["stones_from_sales"] += gs.sell_all(best_ids)
	armor_log["sold"] += 1


## QA-181: see village. Only in Qingshi (the one region with a field, a jetty and a visitor spot for a newcomer). Sells crops by
## kind (herb tag items the field grows) and fish at the merchant price (Items.sell, seasonal).
static func _village_month(gs: Node, c: CharacterData) -> void:
	if gs.current_region != "qingshi_village":
		return
	var region: Dictionary = gs.data.regions[gs.current_region]
	var field := FieldPlots.place_def(gs.data, gs.current_region)
	var fish_places: Array = []
	for place: Dictionary in region.get("places", []):
		if String(place.get("type", "")) == "fishing":
			fish_places.append(place)
	var today: int = gs.get_node("/root/GameClock").total_days
	if not field.is_empty():
		var key := FieldPlots.key(gs.current_region, field)
		var crops: Dictionary = {}
		for id: String in FieldPlots.plantable(field):
			crops[id] = true
		if FieldPlots.rented(c, key, today):
			gs.harvest_field()
			var got := 0
			for id: String in crops:
				got += c.item_count(id)
			if got > 0:
				village_log["harvests"] += 1
				village_log["crops"] += got
		# a plantable herb in the pack, and the rent in hand
		var seed_id := ""
		for id: String in crops:
			if c.item_count(id) > 0 and (seed_id == "" or int(gs.data.items[id].get("price", 0)) < int(gs.data.items[seed_id].get("price", 0))):
				seed_id = id
		if not FieldPlots.rented(c, key, today) and seed_id != "" and c.item_count("spirit_stone") >= int(field["rent"]):
			var s0 := c.item_count("spirit_stone")
			gs.rent_field()
			village_log["rent"] += s0 - c.item_count("spirit_stone")
		if FieldPlots.rented(c, key, today):
			for i in FieldPlots.plots_for(c, field, key):
				if c.item_count(seed_id) <= 0:
					break
				gs.plant_field(seed_id)
			if tend:
				_tend_field(gs, c, field, key, seed_id)
		for id: String in crops:
			# QA-189: keep `plots` seeds of the crop it plants, sell the surplus (and every other kind)
			var n := c.item_count(id)
			if id == seed_id:
				n -= FieldPlots.plots_for(c, field, key)
			if n > 0:
				var s1 := c.item_count("spirit_stone")
				gs.sell_item(id, n)
				village_log["field_stones"] += c.item_count("spirit_stone") - s1
	# QA-190: forage: pick every pickup standing here today (no time cost) and sell the finds
	var found: Dictionary = {}
	for n: Dictionary in gs.forage_here():
		if gs.pick_forage(int(n["slot"])):
			found[String(n["item"])] = true
			village_log["forage_picked"] += 1
	village_log["forage_days"] += 1
	for id: String in found:
		var sf := c.item_count("spirit_stone")
		gs.sell_item(id, c.item_count(id))
		village_log["forage_stones"] += c.item_count("spirit_stone") - sf
	# fish: two trips a month, one on a rain day when it rains
	for place: Dictionary in fish_places:
		for trip in 2:
			if not c.alive:
				return
			gs.fish(place.get("catch_table", []), int(place.get("gather_days", 2)), String(place.get("display_name", "")))
			village_log["fish_days"] += int(place.get("gather_days", 2))
		var fish_ids: Array = []
		for id: String in c.inventory.keys():
			if "fish" in gs.data.items.get(id, {}).get("tags", []):
				fish_ids.append(id)
		var s2 := c.item_count("spirit_stone")
		gs.sell_all(fish_ids)
		village_log["fish_stones"] += c.item_count("spirit_stone") - s2
		break
	var visitor: String = gs.visitor_today()
	if visitor != "" and gs.check_tea(visitor) == "":
		gs.share_tea(visitor)
		village_log["teas"] += 1
	var q := Folk.open_quarrel(gs.world_flags, gs.current_region, today)
	if not q.is_empty() and gs.check_quarrel(String(q["a"])) == "":
		if not gs.settle_quarrel(String(q["a"]), "mediate").is_empty():
			village_log["quarrels"] += 1


## QA-184: see tend. One day at a time: water on a clear or cloudy day, nourish when qi allows, then let the day pass.
static func _tend_field(gs: Node, c: CharacterData, field: Dictionary, key: String, crop_id: String) -> void:
	for day in FieldPlots.care_needed(field, crop_id):
		if not c.alive:
			return
		var before: int = int(c.field_plots[key].get("watered_day", -1)) + int(c.field_plots[key].get("nourished_day", -1))
		gs.water_field()
		gs.nourish_field()
		if int(c.field_plots[key].get("watered_day", -1)) + int(c.field_plots[key].get("nourished_day", -1)) == before:
			continue
		gs._pass_time(1)
		village_log["tend_days"] += 1


## QA-144: see buy_qi. The reserve is the next realm pill's price in the last three stages while none is held.
static func _buy_qi_pills(gs: Node, c: CharacterData) -> void:
	if not buy_qi_travel:
		_buy_qi_here(gs, c)
		return
	# QA-234: ask the hint first; the old order bought the local pill whenever one was on sale, so a far pill the hint named was never followed.
	var offer := Guidance.qi_pill_offer_near(c, gs.data, gs.current_region, gs.world_flags)
	if offer.is_empty() or not offer.has("region_id") or String(offer["region_id"]) == gs.current_region or not c.alive:
		_buy_qi_here(gs, c)
		return
	if c.item_count("spirit_stone") <= 20:
		return
	qi_hint_far[_qi_seed] = int(qi_hint_far.get(_qi_seed, 0)) + 1
	var home: String = gs.current_region
	var start_day: int = gs.get_node("/root/GameClock").total_days
	var target := String(offer["region_id"])
	for hop in 12:
		if gs.current_region == target or not c.alive:
			break
		var next := Guidance.first_hop(c, gs.data, gs.current_region, target)
		if next == "":
			break
		var before: String = gs.current_region
		gs.travel(next)
		if gs.current_region == before:
			break
	if gs.current_region != target:
		return
	qi_trips += 1
	_qi_on_trip = true
	_buy_qi_here(gs, c)
	_qi_on_trip = false
	for hop in 12:
		if gs.current_region == home or not c.alive:
			break
		var back := Guidance.first_hop(c, gs.data, gs.current_region, home)
		if back == "":
			break
		var before2: String = gs.current_region
		gs.travel(back)
		if gs.current_region == before2:
			break
	qi_trip_log.append({"seed": _qi_seed, "region": target, "days": int(gs.get_node("/root/GameClock").total_days) - start_day})


## QA-144: buys and uses pills from the current region's merchants; true if any were bought.
static func _buy_qi_here(gs: Node, c: CharacterData) -> bool:
	var reserve := 0
	if Guidance._pill_goal_applies(c, gs.data):
		reserve = Guidance.next_realm_pill_price(c, gs.data)
	var spare := c.item_count("spirit_stone") - reserve - 20
	if spare <= 0:
		return false
	# Qi stops at the bottleneck, so only pills that fit in the room left are worth buying.
	# SIM-018: room to the bottleneck over every stage left (the offer's own measure), not just the last stage's cost.
	var room := Cultivation.qi_to_bottleneck(c, gs.data)
	var best_id := ""
	var best_price := 0
	var best_rate := 0.0
	for p: Dictionary in gs.data.regions.get(gs.current_region, {}).get("places", []):
		if String(p.get("type", "")) != "merchant":
			continue
		for item_id: String in gs.data.items:
			var item: Dictionary = gs.data.items[item_id]
			var fx: Dictionary = item.get("effects", {})
			if int(fx.get("qi", 0)) <= 0 or float(fx["qi"]) > room or fx.has("burn_lifespan") or int(fx.get("alignment", 0)) < 0 or not Items.merchant_sells(gs.data, item, p.get("stock_tags", []), int(p.get("max_price", 0))):
				continue
			var price := Guidance.merchant_price(c, gs.data, gs.current_region, item_id)
			# SIM-018: only what the purse reaches and the character may use (the offer's own filters), else the best-rate pill hides the one the hint names.
			if price > spare or Items.realm_block(c, gs.data, item_id) != "":
				continue
			var rate := float(fx["qi"]) / price
			if rate > best_rate:
				best_rate = rate
				best_id = item_id
				best_price = price
	if best_id == "" or best_price > spare:
		return false
	var count := mini(spare / best_price, int(room / float(gs.data.items[best_id]["effects"]["qi"])))
	var stones_before := c.item_count("spirit_stone")
	var had := c.item_count(best_id)
	gs.buy_item(best_id, "", count)
	var bought := c.item_count(best_id) - had
	qi_log["bought"] += bought
	if bought > 0:
		qi_buys.append({"seed": _qi_seed, "item": best_id, "region": String(gs.current_region), "trip": _qi_on_trip, "bought": bought, "stones": stones_before - c.item_count("spirit_stone"), "qi": 0})
	qi_log["stones"] += stones_before - c.item_count("spirit_stone")
	for i in bought:
		if not c.alive or Cultivation.is_at_bottleneck(c, gs.data):
			break
		var qi_before := c.qi
		gs.use_item(best_id)
		if c.item_count(best_id) < had + bought - i:
			qi_log["used"] += 1
			qi_log["qi"] += maxi(0, c.qi - qi_before)
			if not qi_buys.is_empty():
				qi_buys[-1]["qi"] += maxi(0, c.qi - qi_before)
	return bought > 0


## QA-148: see spend_contribution.
static func _spend_contribution(gs: Node, c: CharacterData) -> void:
	var data: GameData = gs.data
	var log := contribution_log
	var pill := Guidance.next_realm_pill(c, data)
	var pill_cost := 0
	var pill_open := false  # the pill is sold here and still to claim in this realm
	if not pill.is_empty() and c.realm_index == 1 and c.breakthrough_pill == "" and Guidance.breakthrough_items(c, data).is_empty():
		var entry := Sects.shop_entry(c, data, String(pill["id"]))
		if not entry.is_empty():
			pill_open = true
			pill_cost = int(entry["contribution"])
			if Guidance._pill_goal_applies(c, data) and Sects.check_purchase(c, data, String(pill["id"])) == "":
				gs.buy_with_contribution(String(pill["id"]))
				if c.item_count(String(pill["id"])) > 0:
					log["pill"] += pill_cost
					log["pill_days"].append(gs.get_node("/root/GameClock").total_days)
					pill_open = false
					pill_cost = 0
	if not Techniques.knows_kind(c, data, "body"):
		for entry: Dictionary in Sects.shop_items(c, data):
			var tech_id := Items.manual_technique(data, String(entry["item_id"]))
			if tech_id == "" or data.techniques[tech_id].kind != "body" or Sects.check_purchase(c, data, String(entry["item_id"])) != "":
				continue
			if Sects.contribution_balance(c) - int(entry["contribution"]) < pill_cost:
				continue
			gs.buy_with_contribution(String(entry["item_id"]))
			gs.use_item(String(entry["item_id"]))
			if Techniques.knows_kind(c, data, "body"):
				log["body"] += int(entry["contribution"])
			break
	var realm: RealmDef = data.realms[c.realm_index]
	var room := realm.qi_required(realm.stage_count() - 1) - c.qi
	var best_id := ""
	var best_cost := 0
	var best_qi := 0
	var best_rate := 0.0
	for entry: Dictionary in Sects.shop_items(c, data):
		var item: Dictionary = data.items.get(String(entry["item_id"]), {})
		var fx: Dictionary = item.get("effects", {})
		if int(fx.get("qi", 0)) <= 0 or int(fx["qi"]) > room or fx.has("burn_lifespan") or int(fx.get("alignment", 0)) < 0:
			continue
		var rate := float(fx["qi"]) / int(entry["contribution"])
		if rate > best_rate and Sects.check_purchase(c, data, String(entry["item_id"])) == "":
			best_rate = rate
			best_id = String(entry["item_id"])
			best_cost = int(entry["contribution"])
			best_qi = int(fx["qi"])
	if best_id == "":
		return
	var count := mini((Sects.contribution_balance(c) - pill_cost) / best_cost, room / best_qi)
	if qi_pill_cap >= 0:
		count = mini(count, qi_pill_cap)
	for i in count:
		if not c.alive or Cultivation.is_at_bottleneck(c, data):
			break
		var had := c.item_count(best_id)
		gs.buy_with_contribution(best_id)
		if c.item_count(best_id) <= had:
			break
		log["qi_items"] += 1
		log["qi_cost"] += best_cost
		var qi_before := c.qi
		gs.use_item(best_id)
		if c.item_count(best_id) <= had:
			log["qi_used"] += 1
			log["qi"] += maxi(0, c.qi - qi_before)


## QA-155: see body_art. The reserve is the next realm pill's contribution price while it is still to claim.
static func _body_art_month(gs: Node, c: CharacterData, today: int) -> void:
	var data: GameData = gs.data
	var log: Dictionary = body_art_log.get(int(gs.rng.seed), {"learned": -1, "odds": -1.0, "month": -1})
	body_art_log[int(gs.rng.seed)] = log
	if body_art and c.alive and not c.is_rogue() and not Techniques.knows_kind(c, data, "body"):
		var reserve := 0
		var pill := Guidance.next_realm_pill(c, data)
		if not pill.is_empty() and c.realm_index == 1 and c.breakthrough_pill == "" and Guidance.breakthrough_items(c, data).is_empty():
			reserve = int(Sects.shop_entry(c, data, String(pill["id"])).get("contribution", 0))
		var bought := false
		for entry: Dictionary in Sects.shop_items(c, data):
			var item_id := String(entry["item_id"])
			var tech_id := Items.manual_technique(data, item_id)
			if tech_id == "" or data.techniques[tech_id].kind != "body" or Techniques.knows(c, tech_id) or not data.techniques[tech_id].activation.is_empty():
				continue
			if Sects.check_purchase(c, data, item_id) == "" and Sects.contribution_balance(c) - int(entry["contribution"]) >= reserve:
				gs.buy_with_contribution(item_id)
				gs.use_item(item_id)
				bought = true
				break
		if not bought:
			var manual := _cheapest_body_manual(gs, c, gs.current_region)
			if manual != "":
				gs.buy_item(manual)
				gs.use_item(manual)
		if Techniques.knows_kind(c, data, "body"):
			log["learned"] = today
	if body_art and c.alive:
		for tech_id: String in c.techniques:
			if data.techniques[tech_id].kind == "body" and not Techniques.is_mastered(c, data, tech_id):
				gs.practice_technique(tech_id, 7)
				break
	if c.alive and float(log["odds"]) < 0.0:
		var odds := Guidance.trial_odds(c, data)
		if odds >= 0.0:
			log["odds"] = odds
			log["month"] = today / Calendar.DAYS_PER_MONTH


## SIM-341: acts on the card's "Learn <Method> from <Place>[, <Region> (Nd)] (P stones): xR qi" line (a merchant's main method).
## Walks to the region, buys the manual, learns it and makes it the main method. Not the "Save for" line (stones short).
static func _follow_method_buy_hint(gs: Node, c: CharacterData, day: int) -> void:
	var line := Guidance.main_method_hint(c, gs.data, gs.current_region, gs.world_flags, day)
	if not line.begins_with("Learn ") or not line.contains(" stones): x") or line.contains(" treasury "):
		return
	for item_id: String in gs.data.items:
		var tech_id := Items.manual_technique(gs.data, item_id)
		if tech_id == "" or not line.begins_with("Learn %s from " % gs.data.techniques[tech_id].name):
			continue
		var target: String = gs.current_region
		for rid: String in gs.data.regions:
			if line.contains(", %s (" % Exploration.region_name(gs.data, rid)):
				target = rid
		if target != gs.current_region:
			_walk_to(gs, c, target)
		if gs.current_region != target:
			return
		gs.buy_item(item_id)
		if c.item_count(item_id) > 0:
			gs.use_item(item_id)
		if Techniques.knows(c, tech_id):
			gs.set_main_method(tech_id)
		return


## QA-156: see sect_method.
static func _buy_sect_method(gs: Node, c: CharacterData) -> void:
	var data: GameData = gs.data
	var reserve := 0
	var pill := Guidance.next_realm_pill(c, data)
	if not pill.is_empty() and c.realm_index == 1 and c.breakthrough_pill == "" and Guidance.breakthrough_items(c, data).is_empty():
		reserve = int(Sects.shop_entry(c, data, String(pill["id"])).get("contribution", 0))
	var current := Techniques.method_rate_of(c, data, Techniques.main_method(c, data))
	var best_item := ""
	var best_tech := ""
	var best_rate := current
	for entry: Dictionary in Sects.shop_items(c, data):
		var item_id := String(entry["item_id"])
		var tech_id := Items.manual_technique(data, item_id)
		if tech_id == "" or not data.techniques[tech_id].is_method() or Techniques.knows(c, tech_id):
			continue
		var rate := Techniques.method_rate_of(c, data, tech_id)
		if rate <= best_rate or Sects.check_purchase(c, data, item_id) != "" or Sects.contribution_balance(c) - int(entry["contribution"]) < reserve:
			continue
		best_rate = rate
		best_item = item_id
		best_tech = tech_id
	if best_item == "":
		return
	gs.buy_with_contribution(best_item)
	gs.use_item(best_item)
	if not Techniques.knows(c, best_tech):
		return
	gs.set_main_method(best_tech)
	sect_method_log["day"].append(gs.get_node("/root/GameClock").total_days)
	sect_method_log["tech"].append(best_tech)


## QA-075: once a month, does the open chore fight "Fights you can win" lists at >= 0.7 (the list only covers the
## current region's deed givers, so no travel is needed) and logs whether it was won.
static func _take_listed_deed(gs: Node, c: CharacterData, done: Dictionary, fair: Array[Dictionary], kinds: Dictionary, today: int) -> void:
	if not c.alive:
		return
	for f: Dictionary in fair:
		if String(f["kind"]) != "deed" or float(f["chance"]) < 0.7:
			continue
		for place: Dictionary in gs.data.regions.get(gs.current_region, {}).get("places", []):
			if String(place.get("type", "")) != "deed_giver" or String(place.get("deed_context", "")) == "":
				continue
			for deed in Deeds.available(gs.data, String(place["deed_context"]), gs.world_flags):
				if not String(f.get("label", f["text"])).begins_with("%s: %s" % [place.get("display_name", "Chore"), deed["name"]]) or Deeds.check(c, gs.data, deed, gs.world_flags, today) != "":
					continue
				var won_before := LifeStats.get_stat(c, "fights_won")
				fight_origin = "deed"
				gs.perform_deed(String(deed["id"]))
				fight_origin = "other"
				_fair_log(done)["taken"].append({"kind": "deed", "chance": float(f["chance"]), "won": LifeStats.get_stat(c, "fights_won") > won_before})
				kinds["deed_fight"] = true
				return


## SIM-018: the listed chore one short route away (<= FAR_DEED_MAX_DAYS, odds >= 0.7): travels there, does it, walks home.
## True when the deed was done. The travel days pass on the clock like any other trip.
const FAR_DEED_MAX_DAYS := 3


static func _take_far_deed(gs: Node, c: CharacterData, done: Dictionary, fair: Array[Dictionary], kinds: Dictionary, today: int) -> bool:
	if not c.alive:
		return false
	var home: String = gs.current_region
	for f: Dictionary in fair:
		if String(f["kind"]) != "deed" or float(f["chance"]) < 0.7 or int(f.get("days", 0)) < 1 or int(f["days"]) > FAR_DEED_MAX_DAYS:
			continue
		for route: Dictionary in gs.data.regions.get(home, {}).get("routes", []):
			var away := String(route.get("to", ""))
			if int(route.get("days", 1)) != int(f["days"]):
				continue
			for place: Dictionary in gs.data.regions.get(away, {}).get("places", []):
				if String(place.get("type", "")) != "deed_giver" or String(place.get("deed_context", "")) == "":
					continue
				for deed in Deeds.available(gs.data, String(place["deed_context"]), gs.world_flags):
					if not String(f.get("label", "")).begins_with("%s in " % place.get("display_name", "Chore")) or not String(f.get("label", "")).ends_with(": %s" % deed["name"]) or Deeds.check(c, gs.data, deed, gs.world_flags, today) != "":
						continue
					gs.travel(away)
					if gs.current_region != away:
						return false
					var won_before := LifeStats.get_stat(c, "fights_won")
					fight_origin = "deed"
					gs.perform_deed(String(deed["id"]))
					fight_origin = "other"
					_fair_log(done)["taken"].append({"kind": "deed", "chance": float(f["chance"]), "won": LifeStats.get_stat(c, "fights_won") > won_before})
					kinds["deed_fight"] = true
					if c.alive:
						_walk_to(gs, c, home)
					return true
	return false


## SIM-016: the fair-fight log in `done`, created on first use (the hints policy never reaches the curious player's setup).
static func _fair_log(done: Dictionary) -> Dictionary:
	if not done.has("fair_log"):
		done["fair_log"] = {"listed": [], "taken": [], "by_kind": {}}
	return done["fair_log"]


## QA-070: once a month, takes the listed bounty when "Fights you can win" rates it >= 0.7 and no hunt is
## active: travels to its region if needed, explores until it is claimed (or 30 days), then goes home.
static func _take_listed_bounty(gs: Node, c: CharacterData, done: Dictionary, fair: Array[Dictionary], kinds: Dictionary) -> void:
	if not c.alive or not c.bounty.is_empty():
		return
	var entry := {}
	for f: Dictionary in fair:
		if String(f["kind"]) == "bounty" and float(f["chance"]) >= 0.7:
			entry = f
			break
	if entry.is_empty():
		return
	var today: int = gs.get_node("/root/GameClock").total_days
	var picked := {}
	for b: Dictionary in Bounties.offers(c, gs.data, today, gs.current_region):
		if String(gs.data.enemies.get(String(b.get("enemy", "")), {}).get("name", "")) == String(entry["enemy"]) and Bounties.check_take(c, gs.data, String(b["id"]), today) == "":
			picked = b
			break
	if picked.is_empty():
		return
	_hunt_bounty(gs, c, done, kinds, picked, float(entry["chance"]))


## SIM-016: "Goal: Finish a bounty": the offer here with the best rated odds, taken when they are >= 0.7 (the board's rating).
static func _take_best_bounty(gs: Node, c: CharacterData, done: Dictionary, kinds: Dictionary, min_chance: float = 0.7) -> void:
	if not c.alive or not c.bounty.is_empty():
		return
	var today: int = gs.get_node("/root/GameClock").total_days
	var picked := {}
	var best := min_chance
	for b: Dictionary in Bounties.offers(c, gs.data, today, gs.current_region):
		var foe: Dictionary = gs.data.enemies.get(String(b.get("enemy", "")), {})
		if foe.is_empty() or Bounties.check_take(c, gs.data, String(b["id"]), today) != "":
			continue
		var chance := Combat.win_chance(c, gs.data, foe)
		if chance >= best:
			best = chance
			picked = b
	if not picked.is_empty():
		_hunt_bounty(gs, c, done, kinds, picked, best)


## Takes `picked`, travels to its region, explores until it is claimed (or 30 days), then goes home.
static func _hunt_bounty(gs: Node, c: CharacterData, done: Dictionary, kinds: Dictionary, picked: Dictionary, chance: float) -> void:
	var today: int = gs.get_node("/root/GameClock").total_days
	var home: String = gs.current_region
	var where := String(picked["region"])
	var taken: Dictionary = bounty_log["taken"]
	taken[where] = int(taken.get(where, 0)) + 1
	if where != home:
		gs.travel(where)
		if gs.current_region != where:
			return
	var claimed := [0]
	var on_claim := func(_n: String, _s: int) -> void: claimed[0] += 1
	var bus: Node = gs.get_node("/root/EventBus")
	bus.bounty_claimed.connect(on_claim)
	gs.take_bounty(String(picked["id"]))
	if c.bounty.is_empty():
		bus.bounty_claimed.disconnect(on_claim)
		return
	var start: int = today
	var foe: Dictionary = gs.data.enemies[String(picked["enemy"])]
	while c.alive and not c.bounty.is_empty() and gs.get_node("/root/GameClock").total_days - start < 30:
		if Combat.win_chance(c, gs.data, foe) < 0.5:
			break  # QA-126: injured since taking it; a player gives the hunt up and heals first
		_explore(gs)
		if gs.pending_encounter != "":
			gs.choose_encounter(encounter_choice(c, gs.data, gs.data.encounters[gs.pending_encounter], gs.world_flags, gs.npcs))
		if gs.pending_threat != "":
			gs.face_threat(false)
	bus.bounty_claimed.disconnect(on_claim)
	_fair_log(done)["taken"].append({"kind": "bounty", "chance": chance, "won": claimed[0] > 0})
	kinds["bounty"] = true
	if c.alive and gs.current_region != home:
		gs.travel(home)


## QA-062: once per life, buys and reads the cheapest combat-technique manual a merchant in the
## current region sells (as soon as the stones allow), then practices an unmastered technique
## for a block each month. `done["style_month"]` records the month it was learned.
static func _learn_fighting_style(gs: Node, c: CharacterData, done: Dictionary, today: int) -> void:
	if not c.alive:
		return
	if not done.has("style_month"):
		var manual := cheapest_combat_manual(gs, c) if not teacher_reachable(gs, c) else ""  # QA-224
		if manual != "" and not done.get("saving", false) and c.item_count("spirit_stone") >= int(gs.data.items[manual].get("price", 0)):
			gs.buy_item(manual)
			gs.use_item(manual)
			if c.item_count(manual) == 0:
				done["style_month"] = today / Calendar.DAYS_PER_MONTH
	for tech_id: String in c.techniques:
		var def: TechniqueDef = gs.data.techniques[tech_id]
		if (def.kind == "combat" or (follow_defence and def.kind == "body")) and not Techniques.is_mastered(c, gs.data, tech_id) and c.alive:
			gs.practice_technique(tech_id, 7)
			break


## QA-138: when a hint says "<Name> (...) here would spar with you", spar with that NPC.
static func _follow_spar_hint(gs: Node, c: CharacterData, today: int) -> void:
	if not spar_hint or not c.alive:
		return
	for h: String in Guidance.hints(c, gs.data, gs.hint_density(), 5, gs.npcs, gs.world_flags, gs.current_region, today, gs.npc_favor, false, gs.world_events):
		if not h.contains(" here would spar with you"):
			continue
		for npc_id: String in gs.npcs:
			var npc: CharacterData = gs.npcs[npc_id]
			if not h.begins_with("%s (" % npc.name):
				continue
			var reason: String = gs.check_spar(npc_id)
			if reason == "":
				gs.spar_with(npc_id)
				spar_log["bouts"] += 1
			else:
				spar_log["refused"].append(reason)
			return


## QA-220/QA-224: one week of the --chat-teacher policy (see chat_teacher). Records the first style's day and source, the weekly
## bout and the day it is mastered in _teach_rec. A named villager cannot be "chatted" with (Family.check_chat sends the player to
## the dialogue), so favor comes from gifts: the teacher Guidance.style_teacher names, within TEACHER_REACH_DAYS, is visited, given
## every liked item held (or bought here when the purse allows), and asked for the lesson once favor reaches its need.
static func _chat_teacher_week(gs: Node, c: CharacterData) -> void:
	if not Techniques.knows_kind(c, gs.data, "combat"):
		_visit_style_teacher(gs, c)
	else:
		for npc_id: String in gs.npcs:
			if Mentorship.teacher_bout_style(c, npc_id, gs.data, gs.world_flags) != "" and gs.check_spar(npc_id) == "":
				gs.spar_with(npc_id)
				_teach_rec["bouts"] += 1
				break
	_note_teacher_style(gs, c)


## True while a teacher's lesson is within reach, so the policy keeps its stones off the manual (QA-224).
static func teacher_reachable(gs: Node, c: CharacterData) -> bool:
	if not chat_teacher or Techniques.knows_kind(c, gs.data, "combat"):
		return false
	var teacher := Guidance.style_teacher(c, gs.npcs, gs.data, gs.current_region, gs.npc_favor, _day(gs))
	return not teacher.is_empty() and not bool(teacher.get("far", false)) and int(teacher.get("days", 99)) <= TEACHER_REACH_DAYS


const TEACHER_REACH_DAYS := 3


static func _visit_style_teacher(gs: Node, c: CharacterData, reach: int = TEACHER_REACH_DAYS, allow_far: bool = false) -> void:
	var teacher := Guidance.style_teacher(c, gs.npcs, gs.data, gs.current_region, gs.npc_favor, _day(gs))
	if teacher.is_empty() or (bool(teacher.get("far", false)) and not allow_far) or int(teacher["days"]) > reach:
		return
	var home: String = gs.current_region
	if gs.current_region != String(teacher["region_id"]) and not _go_to(gs, c, String(teacher["region_id"])):
		return
	var npc_id := String(teacher["npc_id"])
	_take_favor_errands(gs, c, npc_id)  # QA-231
	for day in 7:
		if not c.alive or Techniques.knows_kind(c, gs.data, "combat"):
			break
		if int(gs.npc_favor.get(npc_id, 0)) >= int(teacher["need"]):
			_ask_lesson(gs, npc_id)
			break
		var gave := false
		for liked: String in gs.data.npcs[npc_id].get("likes", []):
			if not gs.data.items.has(liked):
				continue
			if c.item_count(liked) == 0 and c.item_count("spirit_stone") >= int(gs.data.items[liked].get("price", 0)) + SPARE_STONES:
				gs.buy_item(liked)
			while c.item_count(liked) > 0 and int(gs.npc_favor.get(npc_id, 0)) < int(teacher["need"]):
				var before := int(gs.npc_favor.get(npc_id, 0))
				gs.give_gift(npc_id, liked)
				if int(gs.npc_favor.get(npc_id, 0)) == before and c.item_count(liked) > 0:
					break
				gave = true
				_teach_rec["chats"] += 1
		if not gave and int(gs.npc_favor.get(npc_id, 0)) < int(teacher["need"]):
			gave = _lend_for_favor_gap(gs, c, npc_id)  # SIM-114
		if not gave:
			break
	if c.alive and gs.current_region != home:
		_go_to(gs, c, home)


const SPARE_STONES := 5


## SIM-114: no liked gift raised the teacher's favor: a player lends them a hand (when Folk.lend_check allows it: the weekly
## cooldown, the favor cap). Counts the act in _teach_rec["favor_gap_acts"]. True when favor rose.
static func _lend_for_favor_gap(gs: Node, c: CharacterData, npc_id: String) -> bool:
	var npc: CharacterData = gs.npcs.get(npc_id)
	if npc == null or not c.alive:
		return false
	var favor_before := int(gs.npc_favor.get(npc_id, 0))
	if Folk.lend_check(c, npc, gs.data, gs.world_flags, _day(gs), favor_before, gs.current_region) != "":
		return false
	gs.lend_a_hand(npc_id)
	if int(gs.npc_favor.get(npc_id, 0)) <= favor_before:
		return false
	_teach_rec["favor_gap_acts"] = int(_teach_rec.get("favor_gap_acts", 0)) + 1
	return true


## QA-231: before gifting, takes every available deed of the teacher's errand context whose `favor` names him (C-380's snare line).
static func _take_favor_errands(gs: Node, c: CharacterData, npc_id: String) -> void:
	var context := String(gs.data.npcs[npc_id].get("deed_context", ""))
	if context == "":
		return
	for deed: Dictionary in Deeds.available(gs.data, context, gs.world_flags):
		if not c.alive or not (deed.get("favor", {}) as Dictionary).has(npc_id):
			continue
		if Deeds.check(c, gs.data, deed, gs.world_flags, _day(gs)) != "":
			continue
		gs.perform_deed(String(deed["id"]))
		_teach_rec["errands"] = int(_teach_rec.get("errands", 0)) + 1


## SIM-112: labels of the choices in `npc_id`'s dialogue that teach a technique, or lead to a node whose choice does.
static func _lesson_labels(gs: Node, npc_id: String) -> Array[String]:
	var out: Array[String] = []
	var did := String(gs.data.npcs[npc_id].get("dialogue", ""))
	if not gs.data.dialogues.has(did):
		return out
	var nodes: Dictionary = gs.data.dialogues[did].get("nodes", {})
	var teaching: Dictionary = {}
	for node_id: String in nodes:
		for ch: Dictionary in nodes[node_id].get("choices", []):
			if (ch.get("effects", {}) as Dictionary).has("learn_technique"):
				teaching[node_id] = true
				out.append(String(ch.get("label", "")))
	for node_id: String in nodes:
		for ch: Dictionary in nodes[node_id].get("choices", []):
			if teaching.has(String(ch.get("next", ""))):
				out.append(String(ch.get("label", "")))
	return out


## Opens the teacher's dialogue and takes the "Show me ..." choice, then whatever choice follows, until a style is learned.
static func _ask_lesson(gs: Node, npc_id: String) -> void:
	gs.start_dialogue(npc_id)
	var lesson_labels := _lesson_labels(gs, npc_id)  # SIM-112: the choice that leads to the style, whatever its wording
	for step in 3:
		if not gs.in_dialogue():
			return
		var pick := -1
		for choice: Dictionary in gs.dialogue_view().get("choices", []):
			if choice.get("disabled", false):
				continue
			if pick < 0 and not String(choice["label"]).begins_with("Later"):
				pick = int(choice["index"])
			if String(choice["label"]).begins_with("Show me") or lesson_labels.has(String(choice["label"])):
				pick = int(choice["index"])
				break
		if pick < 0:
			break
		gs.choose_dialogue(pick)
	if gs.in_dialogue():
		gs.end_dialogue()


## SIM-079: whether a player would walk to this secret realm and delve its first floor now: open, admits them, reachable inside
## its window (`walk` days to its region, -1 = unreachable), entry fee in hand, not injured, a floor-1 guardian they can beat,
## floor 1 not yet cleared this opening.
const DELVE_MIN_ODDS := 0.5
static func should_delve(c: CharacterData, data: GameData, realm_id: String, day: int, walk: int) -> bool:
	var def := SecretRealms.realm(data, realm_id)
	if def.is_empty() or walk < 0 or not c.alive or not c.injuries.is_empty():
		return false
	if not SecretRealms.is_open(def, day) or not SecretRealms.admits(c, data, def):
		return false
	if SecretRealms.floors_cleared(c, def, day) > 0 or SecretRealms.next_floor(c, def, day).is_empty():
		return false
	if SecretRealms.entry_item_needed(c, data, def, day) != "" or c.item_count("spirit_stone") < SecretRealms.entry_cost(c, def, day):
		return false
	var floor_def := SecretRealms.next_floor(c, def, day)
	var guardian := String(floor_def.get("guardian", ""))
	if guardian != "" and data.enemies.has(guardian) and Combat.win_chance(c, data, data.enemies[guardian]) < DELVE_MIN_ODDS:
		return false
	return walk + int(floor_def.get("days", 0)) < SecretRealms.days_until_close(def, day)


## SIM-079: once per opening, walk to an open secret realm in reach and delve its first floor through the HUD's action, then walk home.
static var delve_log: Array = []  # [{seed, realm, day, region, cleared, injured}]
static var _delved: Dictionary = {}
const DELVE_REALMS: Array[String] = ["verdant_remnant"]


static var _delving := false


static func _delve_month(gs: Node, c: CharacterData, return_home: bool = true) -> void:
	if _delving:
		return
	_delving = true
	var home: String = gs.current_region
	for realm_id: String in DELVE_REALMS:
		var def := SecretRealms.realm(gs.data, realm_id)
		var day := _day(gs)
		var key := "%d|%s|%d" % [season_seed, realm_id, SecretRealms.opening_index(def, day)]
		if _delved.has(key):
			continue
		var target := String(def.get("region", ""))
		var walk := 0 if target == gs.current_region else Guidance.route_days(c, gs.data, gs.current_region, target)
		if not should_delve(c, gs.data, realm_id, day, walk):
			continue
		_delved[key] = true
		if not _go_to(gs, c, target):
			continue
		gs.enter_secret_realm(realm_id)
		delve_log.append({"seed": season_seed, "realm": realm_id, "day": day, "region": target, "cleared": SecretRealms.floors_cleared(c, def, _day(gs)), "injured": not c.injuries.is_empty()})
	if return_home and c.alive and gs.current_region != home:  # SIM-082: a delve inside a walk goes on from the realm, not back to where the walk paused
		_go_to(gs, c, home)
	_delving = false


## QA-215: see season_tasks. Does each open task that can be reached, then returns to the region it started in.
static func _season_task_month(gs: Node, c: CharacterData, return_home: bool = true) -> void:
	var home: String = gs.current_region
	var today := _day(gs)
	for t: Dictionary in SeasonTasks.tasks_for(gs.data, today):
		if not c.alive:
			return
		if bool(c.season_tasks.get("done", false)) and String(c.season_tasks.get("season_key", "")) == SeasonTasks.season_key(today):
			break
		if _season_task_left(gs, c, t) <= 0:
			continue
		_season_tries = 0
		if hints_policy:
			_delve_month(gs, c)  # SIM-079: a long season walk must not eat the realm's window
		match String(t["kind"]):
			"catch", "gather":
				_season_gather(gs, c, t)
			"hunt":
				_season_hunt(gs, c, t)
			"contest":
				_season_contest(gs, c, t)
			"sell_wanted":
				_season_sell(gs, c, t)
	if return_home and c.alive and gs.current_region != home:
		_go_to(gs, c, home)


## SEASON-024: a player watches the calendar: when an open contest task's festival is on in reach and its days are not
## over before the walk there ends, go now and enter (then walk home).
static func _season_festival_watch(gs: Node, c: CharacterData, home_region: String = "") -> void:
	var home: String = gs.current_region if home_region == "" else home_region
	var today := _day(gs)
	_season_watch_next(gs, c, today)  # SIM-067: also when this season's set is done: the next one may open with a festival
	if bool(c.season_tasks.get("done", false)) and String(c.season_tasks.get("season_key", "")) == SeasonTasks.season_key(today):
		if c.alive and gs.current_region != home:
			_go_to(gs, c, home)
		return
	for t: Dictionary in SeasonTasks.tasks_for(gs.data, today):
		if String(t["kind"]) != "contest" or _season_task_left(gs, c, t) <= 0:
			continue
		for rid in _market_regions(gs, c):
			var inst := WorldEvents.instance_in(gs.world_events, String(t["target"]), rid)
			if inst.is_empty():
				continue
			var walk := 0 if rid == gs.current_region else Guidance.route_days(c, gs.data, gs.current_region, rid)
			if walk >= 0 and today + walk < int(inst.get("end_day", 0)):
				_season_contest(gs, c, t)
	if c.alive and gs.current_region != home:
		_go_to(gs, c, home)


## SEASON-026: places tried for the current task this week; a failed try moves on to the next place until SEASON_PLACES_PER_WEEK.
static var _season_tries := 0
const SEASON_PLACES_PER_WEEK := 2


## Counts a try; true when another place may be tried (the task is still open and the week's budget is not spent).
static func _season_more(gs: Node, c: CharacterData, t: Dictionary) -> bool:
	_season_tries += 1
	return c.alive and _season_tries < SEASON_PLACES_PER_WEEK and _season_task_left(gs, c, t) > 0


static func _season_why(gs: Node, t: Dictionary, reason: String) -> void:
	season_why["%d|%s|%s" % [season_seed, SeasonTasks.season_key(_day(gs)), String(t["id"])]] = reason


static func _season_task_left(gs: Node, c: CharacterData, t: Dictionary) -> int:
	var st: Dictionary = c.season_tasks
	if String(st.get("season_key", "")) != SeasonTasks.season_key(_day(gs)):
		return int(t["count"])
	return int(t["count"]) - int((st.get("progress", {}) as Dictionary).get(String(t["id"]), 0))


## Region ids within SEASON_REACH_DAYS of here (here first), nearest first.
static var craft_debug := false


static func _near_regions(gs: Node, c: CharacterData) -> Array[String]:
	var found: Array = []
	for rid: String in gs.data.regions:
		var d := 0 if rid == gs.current_region else Guidance.route_days(c, gs.data, gs.current_region, rid)
		if d >= 0 and d <= SEASON_REACH_DAYS:
			found.append([d, rid])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var out: Array[String] = []
	for f: Array in found:
		out.append(String(f[1]))
	return out


## SIM-067: the task's regions: those in reach, then the place SeasonTasks.where names when it is a longer walk (a player who lives
## at the sect walks home for the elder's task, as the card tells them to), up to SEASON_FAR_DAYS away.
const SEASON_FAR_DAYS := 12


static func _task_regions(gs: Node, c: CharacterData, t: Dictionary) -> Array[String]:
	var out := _near_regions(gs, c)
	var rid := SeasonTasks.where_region(t, c, gs.data, _day(gs))
	if rid != "" and not out.has(rid) and gs.data.regions.has(rid):
		var d := Guidance.route_days(c, gs.data, gs.current_region, rid)
		if d >= 0 and d <= SEASON_FAR_DAYS:
			out.append(rid)
	return out


## SIM-067: regions in reach plus the village (the elder's travelling stall), up to SEASON_FAR_DAYS away.
static func _market_regions(gs: Node, c: CharacterData) -> Array[String]:
	var out := _near_regions(gs, c)
	if not out.has("qingshi_village") and gs.data.regions.has("qingshi_village"):
		var d := Guidance.route_days(c, gs.data, gs.current_region, "qingshi_village")
		if d >= 0 and d <= SEASON_FAR_DAYS:
			out.append("qingshi_village")
	return out


static func _go_to(gs: Node, c: CharacterData, rid: String) -> bool:
	if gs.current_region != rid and c.alive:
		_walk_to(gs, c, rid)  # SIM-067: a multi-leg road (sect home to Qingshi) is walked leg by leg
	return c.alive and gs.current_region == rid


static func _season_gather(gs: Node, c: CharacterData, t: Dictionary) -> void:
	var kind := String(t["kind"])
	var season := Calendar.season_of(_day(gs))
	var why := "no place in reach"
	for rid in _task_regions(gs, c, t):
		if kind == "gather" and _season_forage(gs, c, t, rid, season):
			why = "too few lucky days"
			if _season_task_left(gs, c, t) <= 0 or not c.alive or not _season_more(gs, c, t):
				return
		for place: Dictionary in gs.data.regions[rid].get("places", []):
			var table: Array = place.get("catch_table", []) if kind == "catch" else place.get("gather_table", [])
			var hit := false
			for e: Dictionary in table:
				if String(e.get("item", "")) == String(t["target"]):
					if Exploration.in_season(e, season.to_lower()):
						hit = true
					elif why == "no place in reach":
						why = "out of season"
			if not hit or not _go_to(gs, c, rid):
				continue
			season_task_log["trips"] += 1
			_season_why(gs, t, "too few lucky days")
			for trip in 6:
				if not c.alive or _season_task_left(gs, c, t) <= 0:
					return
				var days := int(place.get("gather_days", 2))
				if kind == "catch":
					gs.fish(table, days, String(place.get("display_name", "")))
					season_task_log["catch_days"] += days
				else:
					gs.gather(table, days)
					season_task_log["gather_days"] += days
			if not _season_more(gs, c, t):
				return
	_season_why(gs, t, why)


## SEASON-027: a gather task whose item is only forage (the spring petals) is picked from the region's path pickups:
## go there and pick matching nodes, waiting a day at a time (up to SEASON_FORAGE_DAYS) for a node to show.
const SEASON_FORAGE_DAYS := 10
const SEASON_ROAM_DAYS := 8  # SIM-067
const SEASON_EXPLORE_ROUNDS := 16  # SIM-067: explore trips per week for a foe an explore site can bring up (was 3)


static func _season_forage(gs: Node, c: CharacterData, t: Dictionary, rid: String, season: String) -> bool:
	var forage: Dictionary = gs.data.regions[rid].get("forage", {})
	var listed := false
	for e: Dictionary in forage.get("items", []):
		if String(e.get("item", "")) == String(t["target"]) and Exploration.in_season(e, season.to_lower()):
			listed = true
	if not listed or not _go_to(gs, c, rid):
		return false
	season_task_log["trips"] += 1
	for day in SEASON_FORAGE_DAYS:
		if not c.alive or _season_task_left(gs, c, t) <= 0:
			break
		for n: Dictionary in gs.forage_here():
			if String(n["item"]) == String(t["target"]):
				gs.pick_forage(int(n["slot"]))
		if _season_task_left(gs, c, t) > 0:
			gs.cultivate(1)
			season_task_log["gather_days"] += 1
	return true


## SIM-043: --firsts-trace line for a hunt the hints player went on.
static func _trace_hunt(gs: Node, c: CharacterData, t: Dictionary, day: int) -> void:
	if record_weeks:
		week_trace.append({"day": day, "acted": "season_hunt", "line": "hunt %s (%d left)" % [String(t["target"]), _season_task_left(gs, c, t)], "top": ""})


## SIM-140: at home, hunt the open season hunt task whose foe is named `reason` ({beast}); "season_hunt" or "".
static func _home_hunt(gs: Node, c: CharacterData, reason: Dictionary) -> String:
	for t: Dictionary in SeasonTasks.tasks_for(gs.data, _day(gs)):
		if String(t["kind"]) != "hunt" or _season_task_left(gs, c, t) <= 0:
			continue
		if String(gs.data.enemies.get(String(t["target"]), {}).get("name", "")) != String(reason["beast"]):
			continue
		var hunts_before := int(season_task_log["hunts"])
		var back: String = gs.current_region
		_season_hunt(gs, c, t)
		if c.alive and gs.current_region != back:
			_walk_to(gs, c, back)
		return "season_hunt" if int(season_task_log["hunts"]) > hunts_before else ""
	return ""


static func _season_hunt(gs: Node, c: CharacterData, t: Dictionary) -> void:
	var target := String(t["target"])
	var enemy: Dictionary = gs.data.enemies.get(target, {})
	if enemy.is_empty() or Combat.win_chance(c, gs.data, enemy) < 0.4:
		_season_why(gs, t, "hunt odds under 40%")
		return
	_season_why(gs, t, "no place in reach")
	var season := Calendar.season_of(_day(gs)).to_lower()
	for rid in _task_regions(gs, c, t):
		var quarry := VillageHunt.quarry(gs.data, rid, _day(gs))
		var by_hunt := quarry == target
		var sites := Exploration.sites_with_foe(c, gs.data, rid, target, season, _day(gs))
		var roams := SeasonTasks.where_region(t, c, gs.data, _day(gs)) == rid  # SIM-067: the beast roams the region this season
		if not by_hunt and sites.is_empty() and not roams:
			continue
		if not _go_to(gs, c, rid):
			return
		_season_why(gs, t, "foe did not show")
		season_task_log["trips"] += 1
		if roams:
			for wait in SEASON_ROAM_DAYS:  # SIM-067: walk the paths a day at a time until the beast shows, then fight it
				if not c.alive or _season_task_left(gs, c, t) <= 0:
					return
				for r: Dictionary in gs.roamers_here():
					if String(r["enemy"]) == target:
						gs.engage_roamer(int(r["slot"]))
						season_task_log["hunts"] += 1
						break
				if _season_task_left(gs, c, t) > 0:
					gs.cultivate(1)
		if by_hunt and gs.village_hunt_quarry() == target:
			gs.join_village_hunt()
			season_task_log["hunts"] += 1
			if _season_task_left(gs, c, t) <= 0 or not c.alive:
				return
		if sites.is_empty():
			if _season_more(gs, c, t):
				continue
			return
		for round in SEASON_EXPLORE_ROUNDS:
			if not c.alive or _season_task_left(gs, c, t) <= 0:
				return
			_explore(gs)
			season_task_log["hunts"] += 1
			if gs.pending_encounter != "":
				gs.choose_encounter(encounter_choice(c, gs.data, gs.data.encounters[gs.pending_encounter], gs.world_flags, gs.npcs))
			if gs.pending_threat != "":
				gs.face_threat(false)
		if not _season_more(gs, c, t):
			return


static func _season_contest(gs: Node, c: CharacterData, t: Dictionary) -> void:
	var event_id := String(t["target"])
	_season_why(gs, t, "out of season")
	for rid in _task_regions(gs, c, t):
		if WorldEvents.instance_in(gs.world_events, event_id, rid).is_empty():
			continue
		if not _go_to(gs, c, rid):
			return
		_season_why(gs, t, "lost the contest")
		if gs.check_festival_contest(event_id) == "":
			gs.festival_contest(event_id)
			season_task_log["contests"] += 1
		if not _season_more(gs, c, t):
			return
	_season_wait_festival(gs, c, t)


## SEASON-027: a contest task of the season that starts within SEASON_FESTIVAL_WAIT days: wait for its festival now.
static func _season_watch_next(gs: Node, c: CharacterData, today: int) -> void:
	var next_start := (today / (3 * Calendar.DAYS_PER_MONTH) + 1) * 3 * Calendar.DAYS_PER_MONTH
	if next_start - today > SEASON_FESTIVAL_WAIT:
		return
	for t: Dictionary in SeasonTasks.tasks_for(gs.data, next_start):
		if String(t["kind"]) == "contest" and c.alive:
			_season_wait_festival(gs, c, t)


## SEASON-027: no festival is on yet: a player who knows the calendar (the festival's month is fixed, it opens on day 1 and
## runs 5-10 days) walks to its region and meditates there until it opens, if that is within SEASON_FESTIVAL_WAIT days.
const SEASON_FESTIVAL_WAIT := 31


static func _season_wait_festival(gs: Node, c: CharacterData, t: Dictionary) -> void:
	var event_id := String(t["target"])
	var def: Dictionary = gs.data.world_events.get(event_id, {})
	var months: Array = def.get("months", [])
	if months.is_empty() or not c.alive:
		return
	var today := _day(gs)
	var wait := -1
	for d in range(1, SEASON_FESTIVAL_WAIT + 1):
		if Calendar.day_of(today + d) == 1 and months.any(func(m: Variant) -> bool: return int(m) == Calendar.month_of(today + d)):
			wait = d
			break
	# A task of the coming season is entered on the festival's first day, which may be the season's first day.
	var same_season := wait >= 0 and SeasonTasks.season_key(today + wait) == SeasonTasks.season_key(today)
	if wait < 0 or (same_season and _season_task_left(gs, c, t) <= 0):
		return
	var regions: Array = def.get("regions", [])
	if wait < 0 or regions.is_empty():
		return
	var rid := String(regions[0])
	var walk := 0 if rid == gs.current_region else Guidance.route_days(c, gs.data, gs.current_region, rid)
	if walk < 0 or walk > SEASON_FAR_DAYS or not _go_to(gs, c, rid):  # SIM-067: a sect player walks home for the festival too
		return
	_season_why(gs, t, "festival not open yet")
	var left_days := maxi(0, wait - walk)
	while left_days > 0 and c.alive:
		var step := mini(left_days, 5)
		gs.cultivate(step)
		left_days -= step
	if c.alive and not WorldEvents.instance_in(gs.world_events, event_id, rid).is_empty() and gs.check_festival_contest(event_id) == "":
		gs.festival_contest(event_id)
		season_task_log["contests"] += 1
		_season_why(gs, t, "" if _season_task_left(gs, c, t) <= 0 else "lost the contest")


static func _season_sell(gs: Node, c: CharacterData, t: Dictionary) -> void:
	var why := "no place in reach"
	var waiting := {}  # nearest closed stall that wants goods: {rid, place, wait}
	for rid in _market_regions(gs, c):
		for place: Dictionary in gs.data.regions[rid].get("places", []):
			if not place.has("wanted"):
				continue
			var w := Places.wanted_today(place, _day(gs))
			if w.is_empty():
				var wait := Places.days_until_open(place, _day(gs))
				if wait > 0 and (waiting.is_empty() or wait < int(waiting["wait"])):
					waiting = {"rid": rid, "place": place, "wait": wait}
				why = "stall closed"
				continue
			if c.item_count(String(w["item"])) <= 0 and not _season_buy_wanted(gs, c, String(w["item"]), maxi(1, _season_task_left(gs, c, t))):
				why = "could not afford"
				continue
			if not _go_to(gs, c, rid):
				return
			gs.shop_name = String(place.get("display_name", ""))
			var before := _season_task_left(gs, c, t)
			gs.sell_item(String(w["item"]), mini(c.item_count(String(w["item"])), maxi(1, before)))
			gs.shop_name = ""
			season_task_log["sold"] += before - _season_task_left(gs, c, t)
			_season_why(gs, t, "" if _season_task_left(gs, c, t) <= 0 else "too few wanted goods")
			if not _season_more(gs, c, t):
				return
			continue
	_season_why(gs, t, why)
	# SEASON-025: nothing is wanted today: wait at the nearest stall for its open day, then sell what we can afford.
	if not waiting.is_empty() and int(waiting["wait"]) <= SEASON_STALL_WAIT_DAYS and _go_to(gs, c, String(waiting["rid"])):
		season_task_log["stall_waits"] += 1
		var left_days := maxi(0, Places.days_until_open(waiting["place"], _day(gs)))  # SIM-067: recount after the walk
		while left_days > 0 and c.alive:
			var step := mini(left_days, 5)
			gs.cultivate(step)
			left_days -= step
		if c.alive and not Places.wanted_today(waiting["place"], _day(gs)).is_empty():
			_season_sell(gs, c, t)


## SEASON-024: buy `count` of `item_id` in the nearest merchant within reach that sells it and that we can afford
## (the policy then walks to the stall). Returns whether we now hold at least one.
static func _season_buy_wanted(gs: Node, c: CharacterData, item_id: String, count: int) -> bool:
	var item: Dictionary = gs.data.items.get(item_id, {})
	if item.is_empty():
		return false
	var home: String = gs.current_region
	for rid in _near_regions(gs, c):
		for p: Dictionary in gs.data.regions[rid].get("places", []):
			if String(p.get("type", "")) != "merchant" or not Items.merchant_sells(gs.data, item, p.get("stock_tags", []), int(p.get("max_price", 0))):
				continue
			var price := Guidance.merchant_price(c, gs.data, rid, item_id)
			if price <= 0 or price * count > c.item_count("spirit_stone"):
				continue
			if not _go_to(gs, c, rid):
				return false
			gs.shop_name = String(p.get("display_name", ""))
			gs.buy_item(item_id, "", count)
			gs.shop_name = ""
			season_task_log["bought"] += c.item_count(item_id)
			return c.item_count(item_id) > 0
	if c.alive and gs.current_region != home:
		_go_to(gs, c, home)
	return false


## QA-220: first combat style known (and how) and the day it is mastered, from the clock.
static func _day(gs: Node) -> int:
	return int(gs.get_node("/root/GameClock").total_days)


static func _note_teacher_style(gs: Node, c: CharacterData) -> void:
	if not c.alive or _teach_rec.is_empty():
		return
	for tech_id: String in c.techniques:
		if (gs.data.techniques[tech_id] as TechniqueDef).kind != "combat":
			continue
		if int(_teach_rec["style_day"]) < 0:
			_teach_rec["style_day"] = _day(gs)
			_teach_rec["source"] = "lesson" if String(gs.world_flags.get(Mentorship.taught_by_key(tech_id), "self")) not in ["", "self"] else "manual"
		if int(_teach_rec["mastered_day"]) < 0 and Techniques.is_mastered(c, gs.data, tech_id):
			_teach_rec["mastered_day"] = _day(gs)
		break


## QA-220: median first-style day, source split, bouts and median mastery day over `runs`.
static func teacher_summary(runs: Array) -> String:
	var days: Array = []
	var masters: Array = []
	var sources := {"lesson": 0, "manual": 0, "": 0}
	var bouts := 0
	for r: Dictionary in runs:
		var t: Dictionary = r.get("teacher", {})
		if t.is_empty():
			continue
		if int(t["style_day"]) >= 0:
			days.append(int(t["style_day"]))
		if int(t["mastered_day"]) >= 0:
			masters.append(int(t["mastered_day"]))
		sources[String(t["source"])] += 1
		bouts += int(t["bouts"])
	days.sort()
	masters.sort()
	return "first style: median day %s (%d/%d seeds; lesson %d, manual %d), bouts %d, mastered: median day %s (%d seeds)" % [str(days[days.size() / 2]) if not days.is_empty() else "-", days.size(), runs.size(), sources["lesson"], sources["manual"], bouts, str(masters[masters.size() / 2]) if not masters.is_empty() else "-", masters.size()]


## QA-123: while Guidance.practice_hint speaks, practise its style until the next level (at most 60 days a month).
static func _follow_practice_hint(gs: Node, c: CharacterData) -> void:
	if not c.alive or Guidance.practice_hint(c, gs.data) == "":
		return
	var id := Techniques.practice_target(c, gs.data)
	var days := mini(Techniques.days_to_next(c, gs.data, id), 60)
	if id != "" and days > 0:
		practise_days += days
		gs.practice_technique(id, days)


## The cheapest manual of a plain combat technique (no lifespan cost) that a merchant in the
## player's region sells, or "" when there is none or the player already knows it.
static func cheapest_combat_manual(gs: Node, c: CharacterData) -> String:
	var region: Dictionary = gs.data.regions.get(gs.current_region, {})
	var best := ""
	for place: Dictionary in region.get("places", []):
		if String(place.get("type", "")) != "merchant":
			continue
		for tech: TechniqueDef in gs.data.techniques.values():
			if tech.kind != "combat" or tech.manual_item == "" or not tech.activation.is_empty() or Techniques.knows(c, tech.id):
				continue
			var item: Dictionary = gs.data.items.get(tech.manual_item, {})
			if item.is_empty() or not Items.merchant_sells(gs.data, item, place.get("stock_tags", []), int(place.get("max_price", 0))):
				continue
			if best == "" or int(item["price"]) < int(gs.data.items[best]["price"]):
				best = tech.manual_item
	return best


## SIM-333: the goal "Learn a fighting style: <merchant> (15 stones)" names a shop: a player who can pay walks there (the nearest
## affordable shop Guidance.style_source finds), buys the manual and studies it. True when a combat style is known afterwards.
static func _buy_style_manual(gs: Node, c: CharacterData) -> bool:
	var src := Guidance.style_source(c, gs.data, String(gs.current_region), gs.npcs, gs.npc_favor, gs.world_flags, _day(gs))
	if src.is_empty() or String(src["kind"]) != "shop":
		return false
	if gs.current_region != String(src["region_id"]) and not _go_to(gs, c, String(src["region_id"])):
		return false
	var manual_id := cheapest_combat_manual(gs, c)
	if manual_id != "" and c.item_count("spirit_stone") >= int(gs.data.items[manual_id].get("price", 0)):
		gs.buy_item(manual_id)
		if c.item_count(manual_id) > 0:
			gs.use_item(manual_id)
	return Techniques.knows_kind(c, gs.data, "combat")


## QA-048: the rest of what the menus offer, each tried once a month and only when the core
## check allows it: craft, profession work, gift, pointers/spar, lecture, secret realm, and
## (every 6th month) a trip to the nearest unvisited region and back.
static func _everything_month(gs: Node, c: CharacterData, kinds: Dictionary, today: int, no_help: bool = false) -> void:
	for recipe_id: String in gs.data.recipes:
		if c.alive and Alchemy.check(c, gs.data, recipe_id) == "":
			gs.refine(recipe_id)
			kinds["craft"] = true
			break
	if c.alive:
		for prof_id: String in c.professions:
			gs.work_profession(prof_id, 7)
			kinds["work"] = true
			break
	if c.alive:
		var best_id := ""
		# QA-060: befriend a teacher first. Gifts to "the highest-favor NPC" went to a stranger-turned-friend
		# and Elder Mo never reached the favor pointers need.
		for npc_id: String in gs.npcs:
			var npc: CharacterData = gs.npcs[npc_id]
			if not npc.alive or Npcs.region_of(npc, gs.data) != gs.current_region or not Mentorship.is_senior(c, npc):
				continue
			if best_id == "" or int(gs.npc_favor.get(npc_id, 0)) > int(gs.npc_favor.get(best_id, 0)):
				best_id = npc_id
		if best_id == "":
			for npc_id: String in gs.npcs:
				if gs.npcs[npc_id].alive and (best_id == "" or int(gs.npc_favor.get(npc_id, 0)) > int(gs.npc_favor.get(best_id, 0))):
					best_id = npc_id
		var cheapest := ""
		for item_id: String in c.inventory:
			if Family.gift_value(gs.data, item_id) > 0 and Family.check_gift(c, gs.npcs.get(best_id), int(gs.npc_favor.get(best_id, 0)), item_id, gs.data) == "":
				# QA-188: never hand over a disliked item; a liked one beats a cheaper neutral one.
				var taste := Family.gift_taste(gs.data, best_id, item_id)
				if taste < 0:
					continue
				var cheap_taste := Family.gift_taste(gs.data, best_id, cheapest) if cheapest != "" else -2
				if cheapest == "" or taste > cheap_taste or (taste == cheap_taste and int(gs.data.items[item_id].get("price", 0)) < int(gs.data.items[cheapest].get("price", 0))):
					cheapest = item_id
		if best_id != "" and cheapest != "":
			gs.give_gift(best_id, cheapest)
			kinds["gift"] = true
	# QA-087: cross hands with the rival when GUIDE-033 lists the bout as a fair fight.
	if c.alive and c.rival != "":
		for f: Dictionary in Guidance.fair_fights(c, gs.data, gs.world_flags, today, gs.current_region, gs.npcs, gs.npc_favor):
			if f["kind"] == "rival" and gs.check_spar(c.rival) == "":
				gs.spar_with(c.rival)
				kinds["spar"] = true
				break
		if spiteful and not kinds.has("spar") and gs.check_spar(c.rival) == "":
			var sparring: CharacterData = gs.npcs.get(c.rival)
			if sparring != null:
				_log_bout(c, gs.data, Mentorship.spar_enemy(sparring, gs.data, c), sparring, "spar")
			gs.spar_with(c.rival)
			kinds["spar"] = true
	if c.alive and not no_help:
		for npc_id: String in gs.npcs:
			if gs.check_pointers(npc_id) == "":
				gs.ask_pointers(npc_id)
				kinds["pointer"] = true
				break
			if npc_id != c.rival and gs.check_spar(npc_id) == "":
				gs.spar_with(npc_id)
				kinds["spar"] = true
				break
	if c.alive and not c.is_rogue() and Sects.check_lecture(c, gs.data, today) == "":
		gs.attend_lecture()
		kinds["lecture"] = true
	if c.alive:
		for realm_id: String in gs.data.secret_realms:
			if SecretRealms.check_enter(c, gs.data, realm_id, gs.current_region, today) != "":
				continue
			var floor_def := SecretRealms.next_floor(c, gs.data.secret_realms[realm_id], today)
			var guardian := String(floor_def.get("guardian", ""))
			if guardian != "" and Combat.win_chance(c, gs.data, gs.data.enemies[guardian]) < 0.6:
				continue  # retreat from a floor that is too dangerous
			gs.enter_secret_realm(realm_id)
			kinds["secret_realm"] = true
			break
	if c.alive and today / Calendar.DAYS_PER_MONTH % 6 == 5:
		var routes := Guidance.unexplored_routes(c, gs.data, gs.current_region)
		if not routes.is_empty():
			var home: String = gs.current_region
			gs.travel(String(routes[0]["to"]))
			if gs.current_region != home:
				_explore(gs)
				if gs.pending_encounter != "":
					gs.choose_encounter(encounter_choice(c, gs.data, gs.data.encounters[gs.pending_encounter], gs.world_flags, gs.npcs))
				if gs.pending_threat != "":
					gs.face_threat(false)
				kinds["travel"] = true
				if c.alive:
					gs.travel(home)


## SIM-214: rival_story.gd's `--spiteful` arm: takes every choice with `rival_grudge` and accepts every rival bout.
static var spiteful: bool = false
## SIM-222: one line per rival bout the spiteful arm takes: "kind odds player/rival" (odds in 100). rival_story.gd prints and clears it per seed.
static var bout_log: PackedStringArray = []


static func _log_bout(c: CharacterData, data: GameData, foe: Dictionary, rival: CharacterData, kind: String) -> void:
	var odds := roundi(Combat.win_chance(c, data, foe) * 100.0) if not foe.is_empty() else -1
	var rr := data.realms[rival.realm_index].id.substr(0, 2) + str(rival.stage)
	bout_log.append("%s %d%% %s%d/%s" % [kind, odds, data.realms[c.realm_index].id.substr(0, 2), c.stage, rr])


## QA-126: the first open choice that is not a fight rated below 50% (a player reads the
## odds on the choice before accepting a duel); 0 when every choice is a bad fight.
static func encounter_choice(c: CharacterData, data: GameData, encounter: Dictionary, flags: Dictionary, people: Dictionary) -> int:
	var idx := _pick_choice(c, data, encounter, flags, people)
	choice_log[String(encounter.get("id", ""))] = idx  # SIM-266: which choice index the policy took, per encounter id
	return idx


## SIM-266: encounter id -> the choice index the sim last took (quiet_stretches --craft reads it).
static var choice_log := {}


static func _pick_choice(c: CharacterData, data: GameData, encounter: Dictionary, flags: Dictionary, people: Dictionary) -> int:
	if spiteful:  # SIM-214: every choice with a rival_grudge (else a rival fight) is taken, whatever the odds
		var fight := -1
		for choice: Dictionary in Exploration.choices(c, data, encounter, flags, people):
			if choice["disabled"]:
				continue
			var def: Dictionary = encounter["choices"][int(choice["index"])]
			if int(def.get("rival_grudge", 0)) > 0:
				var rv0: CharacterData = people.get(c.rival)
				if def.get("fight_rival", false) and rv0 != null:
					_log_bout(c, data, Exploration.choice_foe(c, data, def, people), rv0, "duel")
				return int(choice["index"])
			if fight < 0 and def.get("fight_rival", false):
				fight = int(choice["index"])
		if fight >= 0:
			var rv: CharacterData = people.get(c.rival)
			if rv != null:
				_log_bout(c, data, Exploration.choice_foe(c, data, encounter["choices"][fight], people), rv, "duel")
			return fight
	if demonic_path:  # SIM-123: the most demonic choice that can be taken (alignment effect < 0), else the usual pick
		var worst := 0
		var pick := -1
		for choice: Dictionary in Exploration.choices(c, data, encounter, flags, people):
			if choice["disabled"]:
				continue
			var shift := int((encounter["choices"][int(choice["index"])].get("effects", {}) as Dictionary).get("alignment", 0))
			if shift < worst:
				worst = shift
				pick = int(choice["index"])
		if pick >= 0:
			return pick
	for choice: Dictionary in Exploration.choices(c, data, encounter, flags, people):
		if choice["disabled"]:
			continue
		if not choice["fight"] or choice["chance"] < 0.0 or choice["chance"] >= 0.5:
			return int(choice["index"])
	return 0


## QA-174: one mission this month, only where the board is (Sects.board_reason) and only if rated Even or better.
static func _take_monthly_mission(gs: Node, c: CharacterData, done: Dictionary, kinds: Dictionary, fair: Array[Dictionary], today: int) -> void:
	var best := Guidance.best_mission(c, gs.data, gs.world_flags)
	if best == "" or Sects.check_mission(c, gs.data, best, gs.world_flags, gs.current_region) != "":
		return
	if _mission_odds(gs, c, best) < Guidance.FAIR_FIGHT_MIN_CHANCE or not _mission_is_sane(gs, c, best, done, today):
		return
	_take_one_mission(gs, c, done, kinds, fair, best, today)


static func _bump_mission(mission_id: String, reason: String) -> void:
	var row: Dictionary = mission_report.get(mission_id, {})
	row[reason] = int(row.get(reason, 0)) + 1
	mission_report[mission_id] = row


## SECT-041: why each rank-0 mission the sect lists cannot (or was not) taken this month; "ready" months not taken become
## "other" in sect_year.gd (ready minus taken). The policy takes missions where it stands, so "away" counts only the board rule.
static func _note_missions(gs: Node, c: CharacterData) -> void:
	var next := Sects.next_rank(c, gs.data)
	if next >= 0 and contribution_met_day < 0 and Sects.contribution_balance(c) >= int((gs.data.sects[c.sect["id"]] as SectDef).ranks[next].get("contribution", 0)):
		contribution_met_day = gs.get_node("/root/GameClock").total_days
	if contribution_met_day >= 0:
		return  # only the weeks while the next rank's contribution is still to earn are a mission-pace question
	for id: String in gs.data.sect_missions:
		var m: Dictionary = gs.data.sect_missions[id]
		if int(m.get("min_rank", 0)) != 0:
			continue
		var sects: Array = m.get("sects", [])
		if not sects.is_empty() and not sects.has(c.sect["id"]):
			continue
		var reason := "ready"
		if not Sects.mission_offered(c, gs.data, m, gs.world_flags):
			reason = "flag"
		elif Sects.mission_rank_realm_reason(c, gs.data, m) != "":
			reason = "realm"
		elif Sects.mission_cooldown_left(c, id) > 0:
			reason = "loss_cooldown" if c.mission_losses.has(id) else "cooldown"
		elif Sects.check_mission(c, gs.data, id, gs.world_flags) != "":
			reason = "items"
		elif Sects.board_reason(c, gs.data, gs.current_region) != "":
			reason = "away"
		elif _mission_odds(gs, c, id) < min_mission_odds:
			reason = "odds"
		_bump_mission(id, reason)
		if reason == "ready":
			_mission_ready_week = true


## Takes one mission and logs its outcome. Missions need no travel (Sects.check_mission has no place rule).
## SIM-255: the rank goal's note names a rank-1 delivery mission whose items the player lacks. Gather each missing item (forage
## it where it grows in reach, else buy it from a merchant in reach if the purse allows), walk to the sect's home hall, and
## return the mission id once it is doable ("" if the items can't be had: a hunt waiting on its season stays a no-action).
const TIER_DELIVERY_REACH_DAYS := 12

static func _gather_for_tier_delivery(gs: Node, c: CharacterData, done: Dictionary) -> String:
	var data: GameData = gs.data
	var pick := ""
	for id: String in Sects.available_missions(c, data, gs.world_flags):
		var m: Dictionary = data.sect_missions[id]
		if int(m.get("min_rank", 0)) != 1 or data.realm_index_of(String(m.get("min_realm", "mortal"))) > c.realm_index:
			continue
		if String(m.get("enemy", "")) == "" and not m.get("requires", {}).get("items", {}).is_empty() and Sects.only_items_missing(c, data, id) and (pick == "" or id < pick):
			pick = id
	if pick == "":
		return ""
	var needed: Dictionary = data.sect_missions[pick]["requires"]["items"]
	var home: String = gs.current_region
	var regions: Array[String] = [home]
	for rid: String in data.regions:
		if rid != home:
			regions.append(rid)
	for item_id: String in needed:
		for rid: String in regions:
			if c.item_count(item_id) >= int(needed[item_id]) or not c.alive:
				break
			if rid != gs.current_region and Guidance.route_days(c, data, gs.current_region, rid) > TIER_DELIVERY_REACH_DAYS:
				continue
			var grows := false
			for n: Dictionary in gs.forage_today(rid):
				if String(n["item"]) == item_id:
					grows = true
			var price := Guidance.merchant_price(c, data, rid, item_id) if Guidance.merchant_selling(data, rid, item_id) != "" else 0
			var short := int(needed[item_id]) - c.item_count(item_id)
			if not grows and (price <= 0 or price * short > c.item_count("spirit_stone")):
				continue
			if rid != gs.current_region:
				_walk_to(gs, c, rid)
				if gs.current_region != rid:
					break
			if grows:
				for n: Dictionary in gs.forage_here():
					if String(n["item"]) == item_id and c.item_count(item_id) < int(needed[item_id]):
						gs.pick_forage(int(n["slot"]))
			if c.item_count(item_id) < int(needed[item_id]) and price > 0 and price * (int(needed[item_id]) - c.item_count(item_id)) <= c.item_count("spirit_stone"):
				gs.buy_item(item_id, "", int(needed[item_id]) - c.item_count(item_id))
	if not c.alive:
		return ""
	var hall := Sects.home_region(data, String(c.sect["id"]))
	if hall != "" and gs.current_region != hall:
		_walk_to(gs, c, hall)
	return pick if c.alive and Sects.check_mission(c, data, pick, gs.world_flags) == "" else ""


static func _take_one_mission(gs: Node, c: CharacterData, done: Dictionary, kinds: Dictionary, fair: Array[Dictionary], mission_id: String, today: int) -> void:
	var lost_before := LifeStats.get_stat(c, "fights_lost")
	var odds_before := _mission_odds(gs, c, mission_id)
	var won_before := LifeStats.get_stat(c, "fights_won")
	var label := "Sect mission: %s" % gs.data.sect_missions[mission_id]["name"]
	var listed_chance := -1.0
	for f: Dictionary in fair:
		if String(f["text"]).begins_with(label):
			listed_chance = float(f["chance"])
	fight_origin = "mission"
	var age_before := c.age_days
	var contrib_before := int(c.sect.get("contribution", 0))
	gs.take_mission(mission_id)
	fight_origin = "other"
	if trace_work:
		var why := trace_line.substr(0, 40) if trace_line != "" else "policy"
		trace_work_counts["why: " + why] = int(trace_work_counts.get("why: " + why, 0)) + 1
		var row: Dictionary = trace_work_counts.get(mission_id, {"n": 0, "days": 0, "contribution": 0})
		row["n"] = int(row["n"]) + 1
		row["days"] = int(row["days"]) + (c.age_days - age_before)
		row["contribution"] = int(row.get("contribution", 0)) + int(c.sect.get("contribution", 0)) - contrib_before
		trace_work_counts[mission_id] = row
	if mission_report_on and contribution_met_day < 0:
		_bump_mission(mission_id, "taken")
	if listed_chance >= 0.0:
		done["fair_log"]["taken"].append({"kind": "mission", "chance": listed_chance, "won": LifeStats.get_stat(c, "fights_won") > won_before})
	kinds["mission"] = true
	if LifeStats.get_stat(c, "fights_lost") > lost_before:
		if not done.has("lost_missions"):  # REVIEW: SIM-135's training branch reaches here before _mission_is_sane set it
			done["lost_missions"] = {}
		done["lost_missions"][mission_id] = {"day": today, "odds": odds_before}


## Rated win chance against the mission's foe (1.0 when it has none).
static func _mission_odds(gs: Node, c: CharacterData, mission_id: String) -> float:
	var enemy_id := String(gs.data.sect_missions.get(mission_id, {}).get("enemy", ""))
	if enemy_id == "" or not gs.data.enemies.has(enemy_id):
		return 1.0
	return Combat.win_chance(c, gs.data, gs.data.enemies[enemy_id])


## QA-054: a sensible player skips Deadly foes, a mission just lost until the odds rise
## 15 points (or 60 days pass), and Dangerous foes under 50% when the artifact has 2 lives or fewer.
static func _mission_is_sane(gs: Node, c: CharacterData, mission_id: String, done: Dictionary, today: int) -> bool:
	if not done.has("lost_missions"):
		done["lost_missions"] = {}
	if hint_missions:
		return true
	var danger := Sects.mission_danger(c, gs.data, mission_id)
	if danger == "Deadly":
		return false
	var odds := _mission_odds(gs, c, mission_id)
	if odds < min_mission_odds:
		return false
	var lost: Dictionary = done["lost_missions"].get(mission_id, {})
	if not lost.is_empty() and today - int(lost["day"]) < 60 and odds < float(lost["odds"]) + 0.15:
		return false
	if c.artifact_lives >= 0 and c.artifact_lives <= 1 and odds < 0.85:
		return false  # the last life: only near-certain fights
	# QA-091: under 50% only while the artifact still holds 3+ lives, whatever the danger label says.
	return not (odds < 0.5 and c.artifact_lives >= 0 and c.artifact_lives <= 2)


## QA-054: buys an artifact life once stones exceed twice its price.
static func _recharge_with_spare_stones(gs: Node, c: CharacterData) -> bool:
	if not c.alive or c.artifact_lives < 0:
		return false
	if CreationArtifact.check_recharge(c, gs.data) == "" and c.item_count("spirit_stone") > (1 if c.artifact_lives <= 1 else 2) * CreationArtifact.recharge_cost(c, gs.data):
		gs.recharge_artifact()
		return true
	return false


## SIM-149: puts `c` at layer 0 of `realm_index` with qi 0 and CombatBalance's typical techniques and gear.
static func _lift_to_realm(c: CharacterData, data: GameData, realm_index: int) -> void:
	var typical := CombatBalance.typical_player(data, realm_index, 0)
	c.realm_index = realm_index
	c.stage = 0
	c.qi = 0.0
	for tech_id: String in typical.techniques:
		c.techniques[tech_id] = typical.techniques[tech_id]
	for slot: String in typical.equipment:
		c.equipment[slot] = typical.equipment[slot]


## SIM-012: reads `--start=<region_id>` and `--join=<sect_id>` from a command line; returns true for an argument it consumed.
static func parse_start_arg(arg: String) -> bool:
	if arg.begins_with("--start="):
		start_region = arg.substr(8)
		return true
	if arg == "--path=demonic":
		demonic_path = true
		join_sect_id = "blood_lotus_sect"
		return true
	if arg.begins_with("--profession="):
		start_profession = arg.substr(13)
		return true
	if arg.begins_with("--realm="):
		start_realm = int(arg.substr(8))
		return true
	if arg.begins_with("--join="):
		join_sect_id = arg.substr(7)
		return true
	return false


## GUIDE-298: true when one of the game's top Next-steps lines asks to prepare or train for the sect trial. The sim used to
## train every week on its own while the trial advice read "Close", which cost ~70 days of practice with no line asking for it.
static func _game_asks_trial_prep(gs: Node, c: CharacterData, day: int) -> bool:
	for line: String in _next_steps(gs, c, day).slice(0, 5):
		if line.begins_with("Prepare for the") or line.begins_with("Before the contest:") or line.contains("trial") and line.contains("practi"):
			return true
	return false


## SIM-077: the scripted opening (talk, three chores) as rows {seed, day, step, top} for `--early`; filled only while record_weeks.
static var opening_log: Array = []


static func _note_opening(gs: Node, c: CharacterData, step: String, seed_value: int) -> void:
	if not record_weeks or not hints_policy:
		return
	var top: Array[String] = []
	for line: String in _next_steps(gs, c, gs.get_node("/root/GameClock").total_days).slice(0, 3):
		top.append(line.substr(0, 80))
	opening_log.append({"seed": seed_value, "day": gs.get_node("/root/GameClock").total_days, "step": step, "stones": c.item_count("spirit_stone"), "injured": not c.injuries.is_empty(), "top": top})


## SIM-308: --mission-trace prints, once a week inside the trace window (sim months lo..hi), the sect duty state and why each
## offered mission is or is not takable, plus whether Guidance names a duty or mission line.
static var mission_trace := false
## SIM-319: --skip-trace prints one SKIP line per stipend withheld for missed duty (seed, day, rank, realm, region, earned/duty).
static var skip_trace := false
static var mission_trace_lo := 0
static var mission_trace_hi := 0
static var mission_trace_seed := 0


static func _mission_trace_week(gs: Node, c: CharacterData, day: int) -> void:
	if not mission_trace or c.is_rogue():
		return
	var month := day / 30 + 1
	if month < mission_trace_lo or month > mission_trace_hi:
		return
	var rows := PackedStringArray()
	var ok_rows := PackedStringArray()
	for id: String in Sects.available_missions(c, gs.data, gs.world_flags):
		var why: String = Sects.check_mission(c, gs.data, id, gs.world_flags)
		if why == "" and Guidance._mission_too_dangerous(c, gs.data, id):
			why = "too dangerous"
		if why == "":
			ok_rows.append(id)
		rows.append("%s=%s" % [id, "ok" if why == "" else why.substr(0, 40)])
	var duty_line := Guidance.duty_hint(c, gs.data, gs.world_flags, gs.current_region, day) if Guidance.duty_line_due(c, gs.data, String(gs.current_region)) else ""
	var card := Guidance.hints(c, gs.data, gs.hint_density(), 5, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events)
	var mission_lines := PackedStringArray()
	for h: String in card:
		mission_lines.append(h.substr(0, 90))
	var promo := String(Sects.check_promotion(c, gs.data))
	print("  MT seed %d day %d rank %d %s st%d contrib %d duty %d/%d (%dd left) at %s | promotion: %s | needs_trial %s | ok rows: %s | duty line: %s | card: %s" % [mission_trace_seed, day, int(c.sect["rank"]), String(gs.data.realms[c.realm_index].id), c.stage, Sects.contribution_balance(c), Sects.duty_progress(c), Sects.monthly_duty(c, gs.data), Sects.duty_days_left(c), String(gs.current_region), promo.substr(0, 60), str(Sects.needs_trial(c, gs.data)), ",".join(ok_rows), duty_line.substr(0, 90), " // ".join(mission_lines)])


## SIM-010: one sim month of the hints player: four weekly steps (see hints_policy). Returns the kinds of action taken.
static func _hints_month(gs: Node, c: CharacterData, done: Dictionary, today: int, density: float) -> Dictionary:
	var kinds := {}
	for week in 4:
		if not c.alive:
			break
		var day: int = gs.get_node("/root/GameClock").total_days
		_mission_trace_week(gs, c, day)
		var week_start_day := day  # SIM-077
		# FOLK-042: a player sees a friend's birthday line the day it appears (14 days ahead), not on a weekly step: wait for it.
		if hints_policy and c.alive and Guidance.birthday_gift_hint(c, gs.data, gs.npcs, gs.current_region, gs.npc_favor, gs.world_flags, day) == "":
			for k in range(1, 7):
				if Guidance.birthday_gift_hint(c, gs.data, gs.npcs, gs.current_region, gs.npc_favor, gs.world_flags, day + k) != "":
					gs.cultivate(k, gs.hint_density())
					day = gs.get_node("/root/GameClock").total_days
					break
		# SIM-200: the opt-in practise / body-art policies (off by default) run once a month for the hints player too.
		if week == 0 and c.alive:
			if practise_hint:
				_follow_practice_hint(gs, c)
			if body_art:
				_body_art_month(gs, c, day)
			# SIM-283: the card says "Set <Method> as your main method": the hints player does it (the switch takes days).
			if hints_policy and Guidance.main_method_hint(c, gs.data, gs.current_region, gs.world_flags, day).begins_with("Set "):
				var best_id := ""
				for tech_id: String in c.techniques:
					var tdef: TechniqueDef = gs.data.techniques.get(tech_id)
					if tdef != null and tdef.is_method() and tech_id != Techniques.main_method(c, gs.data) and Techniques.method_rate_of(c, gs.data, tech_id) > maxf(Techniques.method_rate_of(c, gs.data, best_id) if best_id != "" else 0.0, Techniques.method_rate(c, gs.data) + 0.001):
						best_id = tech_id
				if best_id != "":
					gs.set_main_method(best_id)
			# SIM-341: the card says "Learn <Method> from <Place>, <Region> (Nd) (P stones): xR qi": walk there, buy, learn, set it.
			if hints_policy:
				_follow_method_buy_hint(gs, c, day)
			day = gs.get_node("/root/GameClock").total_days
		if season_hunt and c.alive:
			_season_roamer_week(gs, c)
		# SIM-079: the delve comes before the season/friend passes, which can take 90+ days and eat the realm's 60-day window.
		if hints_policy and c.alive and not c.techniques.is_empty():
			_delve_month(gs, c)
			day = gs.get_node("/root/GameClock").total_days
		# SIM-086: the pill line ("Claim ... you can claim it now" / "Buy ...") is on the card: take it, as the player would.
		var pill_flags: Dictionary = gs.world_flags.duplicate()
		pill_flags["_today"] = day
		if c.alive and Guidance.pill_buy_line(c, gs.data, gs.current_region, pill_flags) != "":
			_buy_breakthrough_pill(gs, c, done)
		# SIM-088: at Qi Refining 7+ a player who can break through does (the card's top line says so); and with the stage's qi
		# within 30 days a player sits and finishes it (traces: seed 4 waited 82 days at full qi, seed 6 worked or walked 30-60 days a layer
		# with under 100 qi to go, as the sect-duty and practice lines are always on the card).
		if c.alive and c.realm_index == 1 and c.stage >= 6 and c.injuries.is_empty():
			if Cultivation.can_attempt_breakthrough(c, gs.data) and _patient_wait(gs, c, done, day):
				pass  # SIM-243: a long shot without the pill; the week goes to the earning lines below
			elif Cultivation.can_attempt_breakthrough(c, gs.data):
				for pill_id in Guidance.breakthrough_item_ids(c, gs.data):
					gs.use_item(pill_id)
				if trace_breakthrough:  # SIM-229
					print("BT day %d stage %d chance %.2f stones %d pill %s fails %d armour %s" % [day, c.stage, Cultivation.breakthrough_chance(c, gs.data), c.item_count("spirit_stone"), c.breakthrough_pill, c.breakthrough_failures, str(c.equipment.get("armor", ""))])
				gs.attempt_breakthrough()
				kinds["breakthrough"] = true
				hints_log["weeks"] += 1
				continue
			var gate_days: int = Cultivation.days_to_next_stage(c, gs.data, density)
			if gate_days > 0 and gate_days <= 30:
				gs.cultivate(mini(7, maxi(1, gate_days)), density)
				kinds["meditate"] = true
				hints_log["weeks"] += 1
				continue
		var region_before: String = gs.current_region
		hints_log["weeks"] += 1
		if duty_probe_on and not c.is_rogue() and int(c.sect.get("rank", 0)) >= 1 and Sects.monthly_duty(c, gs.data) > 0:  # SIM-104
			var hall_id: String = (gs.data.sects[c.sect["id"]] as SectDef).home_region
			duty_probe.append({"day": day, "left": Sects.duty_days_left(c), "progress": Sects.duty_progress(c), "duty": Sects.monthly_duty(c, gs.data), "region": String(gs.current_region), "home_days": 0 if gs.current_region == hall_id else Guidance.route_days(c, gs.data, String(gs.current_region), hall_id), "line": Guidance.duty_hint(c, gs.data, gs.world_flags, String(gs.current_region), day).substr(0, 110)})
		var acted := ""
		var acted_line := ""
		var skipped: Array[String] = []
		var tries: Dictionary = done.get_or_add("hint_tries", {})
		# SIM-379: the card leads with 'Report at the <hall>' while a new disciple owes a report; the friend lines below
		# (lend/court) used to win every week, so the report stayed on the card for 20+ days at the sect's home.
		if hints_policy and c.alive and not c.is_rogue() and Sects.needs_report(c):
			var report_region := Sects.home_region(gs.data, String(c.sect["id"]))
			if report_region != "":
				_walk_to(gs, c, report_region)
				if gs.current_region == report_region and Sects.needs_report(c):
					gs.report_to_sect()
				if not Sects.needs_report(c):
					acted = "sect_report"
					acted_line = "(card) sect_report"
		# SIM-382, SIM-384: anyone (crafter or not) reads "Explore <place>: new stories" as the place with a happening for their trade (SIM-367 ranks those
		# first) and goes every fortnight; behind the friend lend/court weeks below it fired 7 times in 5 alchemist-years.
		if acted == "" and hints_policy and c.alive and c.injuries.is_empty() and day - int(done.get("last_fresh_day", -999)) >= 7:
			var craft_lines: Array[String] = _next_steps(gs, c, day)
			for ranked_line: String in Guidance.hints(c, gs.data, gs.hint_density(), 5, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events):
				craft_lines.append(ranked_line)  # below the card: a player opens the Journal's Today tab (as the fortnightly stories pass does)
			for line: String in craft_lines:
				if is_fresh_explore_line(line):
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
						done["last_fresh_day"] = day
					break
		# SIM-373: the card's first goal 'Learn your first technique: ask <teacher> (free)' is a one-visit errand a player takes the
		# week it shows; behind the friend lines it sat on the card for a whole year in demonic seeds (no technique, 0 Gui lessons).
		if acted == "" and hints_policy and c.alive and c.injuries.is_empty() and c.techniques.is_empty():
			for goal_line: String in _next_steps(gs, c, day):
				if goal_line.begins_with("Goal: Learn your first technique: ask ") or goal_line.begins_with("Goal: Learn your first technique: buy "):
					acted = _act_on_hint(gs, c, done, goal_line, day)
					if acted != "":
						acted_line = goal_line
					break
		# SIM-389: a disciple whose card says 'Goal: Finish a sect mission' or 'Mission: <name>' works it before visiting friends (SIM-373's
		# trace: weeks of 'Sit with <NPC>' while the mission stayed on the card). A Deadly or unrated fight is skipped so the sim cannot loop.
		if acted == "" and hints_policy and mission_first and c.alive and not c.is_rogue() and c.injuries.is_empty():
			acted = _act_on_mission_line(gs, c, done, day)
			if acted != "":
				acted_line = "(card) " + acted
		if acted == "" and follow_card and c.alive:
			acted = _follow_friend_line(gs, c, done, day)  # SIM-058
			if acted != "":
				acted_line = "(card) " + acted
		# SIM-369: a never-joining rogue holding the price of its savings goal (Guidance.rogue_savings_goal) walks to the seller (<= 3 route
		# days), buys it (the existing _go_to / buy_item / equip_item / use_item paths) and wears or uses it.
		if acted == "" and stay_rogue and c.is_rogue() and c.alive and c.injuries.is_empty():
			var goal := Guidance.rogue_savings_goal(c, gs.data, gs.current_region, gs.world_flags, day)
			if not goal.is_empty() and c.item_count("spirit_stone") >= int(goal["price"]) and _go_to(gs, c, String(goal["region_id"])):
				var goal_id := String(goal["id"])
				gs.buy_item(goal_id)
				if c.item_count(goal_id) > 0:
					if Equipment.slot_of(gs.data, goal_id) != "":
						gs.equip_item(goal_id)
					else:
						gs.use_item(goal_id)
					gs.world_flags["rogue_goal_day_" + goal_id] = day  # SIM-376: a bought consumable rests as a goal
					acted = "goal_buy"
					acted_line = "(goal) " + String(goal["name"])
					done.get_or_add("goal_buys", []).append({"day": day, "item": goal_id})
		# SIM-363: a never-joining rogue under Guidance.ROGUE_EARN_STONES takes the card's earning line (the headman's errand, or the
		# best gather / fishing / craft row) the week it shows, instead of leaving the purse at ~5 stones for 90 days.
		if acted == "" and stay_rogue and c.is_rogue() and c.alive and c.injuries.is_empty() and Guidance.rogue_should_earn(c, gs.data, gs.current_region, gs.world_flags, day):
			for line: String in Guidance.hints(c, gs.data, gs.hint_density(), 16, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events):
				if line.begins_with("Headman Zhou has work today: ") or line.begins_with("Short on stones: ") or line.begins_with("Saving for "):
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
					break
		# SIM-077: the card puts "Learn your first technique" first from day 0; a player does it before spending 9-24 days on season tasks.
		# SIM-087: at Qi Refining 7+ with the next stage more than 30 days of qi off, a player meditates instead of walking the season
		# and festival lines (traces showed 600-1000 days on QR7-9, half of them travel and work).
		var gate_short: bool = c.realm_index == 1 and c.stage >= 6 and Cultivation.days_to_next_stage(c, gs.data, density) > 30
		if season_tasks and hints_policy and c.alive and not c.techniques.is_empty() and not gate_short:
			# SIM-062: the hints player's weekly step never ran the season-task pass (only _curious_month did), so the
			# --firsts table showed no season task in any seed.
			var season_home: String = gs.current_region  # SIM-082: one round trip for the week's task walk and festival, not two
			var season_start := day
			_season_task_month(gs, c, false)
			_season_festival_watch(gs, c, season_home)
			day = gs.get_node("/root/GameClock").total_days
			if record_weeks and day - season_start >= 14:  # SIM-084: the long "first_craft"/"lecture" steps were this walk, named by the card line that followed
				week_trace.append({"day": day, "acted": "season_walk", "line": "season task walk %d days from %s" % [day - season_start, season_home], "top": "", "region": String(gs.current_region)})
		if mission_report_on and c.alive and not c.is_rogue() and int(c.sect.get("rank", 0)) == 0:
			_mission_ready_week = false
			_note_missions(gs, c)  # SECT-041: one reading per weekly step of the hints player
		# SECT-036: a member whose contribution is met takes the rank trial when it rates at least 50 in 100, else keeps training.
		if hints_policy and sect_report and c.alive and not c.is_rogue() and Sects.needs_trial(c, gs.data) and Sects.check_promotion(c, gs.data) == "":
			var foe := Sects.trial_foe(c, gs.data)
			var odds := Combat.win_chance(c, gs.data, foe)
			if not done.has("trial_odds_shown"):
				done["trial_odds_shown"] = true
				print("  [SECT-036] day %d: trial odds %d in 100" % [day, roundi(odds * 100.0)])
			if odds >= HINTS_TRIAL_ODDS:
				var trials_before := int(done.get("trials_won", 0))
				_attempt_open_trial(gs, c, done, kinds, 0.0)
				if kinds.has("trial"):
					acted = "trial"
					acted_line = "Sect rank trial"
					if trial_log:
						print("  [SIM-030] day %d: trial attempt at %d in 100 -> %s" % [day, roundi(odds * 100.0), "won" if int(done.get("trials_won", 0)) > trials_before else "lost"])
			elif c.alive and c.injuries.is_empty() and Sects.trial_advice(c, gs.data).begins_with("Close") and _game_asks_trial_prep(gs, c, day):
				# SIM-030: a person with the trial card open trains until the odds are fair: the best combat style, else meditation.
				var style := Techniques.practice_target(c, gs.data)
				if style != "":
					gs.practice_technique(style, 7)
				else:
					gs.cultivate(7, density)
				acted = "train"
				acted_line = "Train for the sect trial"
				done["trial_train_weeks"] = int(done.get("trial_train_weeks", 0)) + 1
				trial_train_total += 1
		if acted == "" and follow_card and c.alive:
			acted = _follow_card(gs, c, day, done)
			if acted != "":
				acted_line = "(card) " + acted
		var steps: Array[String] = []
		if acted == "":
			steps = _next_steps(gs, c, day)
		if record_weeks:
			for line: String in steps:  # SIM-071 (checked before the week acts: acting starts the cooldown)
				if not (line.begins_with("Make a friend: lend ") or line.begins_with("Become friends: lend ")) or line.contains(" tomorrow"):
					continue
				for lend_id: String in gs.data.npcs:
					var lend_npc: CharacterData = gs.npcs.get(lend_id)
					if lend_npc != null and _lend_names(line, lend_npc.name):
						lend_log["shown"] = int(lend_log["shown"]) + 1
						if Folk.lend_check(c, lend_npc, gs.data, gs.world_flags, day, int(gs.npc_favor.get(lend_id, 0)), gs.current_region) != "":
							lend_log["refused"] = int(lend_log["refused"]) + 1
						break
		if gear_probe and c.equipment.is_empty() and _gear_probe_due(day):
			var price := 0
			for iid: String in ["wooden_practice_sword", "padded_jacket"]:
				var pl := Guidance.merchant_place(gs.data, "qingshi_village", iid)
				if not pl.is_empty():
					price = int(Guidance._place_price(c, gs.data, "qingshi_village", iid, pl, "Spring")) if price == 0 else mini(price, int(Guidance._place_price(c, gs.data, "qingshi_village", iid, pl, "Spring")))
			print("GEARPROBE day %d region %s rogue %s stones %d cheapest_qingshi %d first_gear [%s] starter [%s]" % [day, gs.current_region, str(c.is_rogue()), c.item_count("spirit_stone"), price, Guidance.first_gear_hint(c, gs.data, gs.current_region, gs.world_flags, day, gs.npcs, gs.npc_favor), Guidance.starter_gear_hint(c, gs.data, gs.current_region, gs.world_flags, day, gs.npcs, gs.npc_favor)])
		# SIM-130: a rogue with no gear who is saving for the smithy's cheapest piece runs the headman's errands for stones (the line
		# sits below the visible card; a player standing in Qingshi sees it on the headman's menu).
		# SIM-288: a sect member with no weapon takes the same "Buy a <weapon> at <seller>" line (the sect mountain's pedlar).
		if acted == "" and (stay_rogue or not c.is_rogue()) and c.alive and c.equipment.is_empty():
			for line: String in Guidance.hints(c, gs.data, gs.hint_density(), 12, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events):
				var gear_id := _gear_id_in_line(gs, line)
				if gear_id != "" and _buy_gear(gs, c, gear_id):
					acted = "first_gear"
					acted_line = line
					break
				if stay_rogue and line.begins_with("Headman Zhou has work today: ") and c.item_count("spirit_stone") < GEAR_SAVING_STONES:
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
					break
		# SIM-333: the first style and the month's lecture are one-off errands a player takes the week the card names them; the
		# courtship and fresh-stories lines above and below took those weeks in rogue seeds 5, 7, 8, 9 and 10 (style at day 110-124).
		if acted == "" and c.alive and c.injuries.is_empty():
			for line: String in steps:
				if line.begins_with("Goal: Learn a fighting style") and not Techniques.knows_kind(c, gs.data, "combat"):
					acted = _act_on_hint(gs, c, done, line, day)
				elif (line.begins_with("Lecture at ") or (line.begins_with("Goal: Attend ") and line.contains("lecture"))) and not c.is_rogue():
					acted = _act_on_hint(gs, c, done, line, day)
				if acted != "":
					acted_line = line
					break
		# SIM-307: a named courtship line is a life event a player takes the week it shows (walk to them, court or propose).
		if acted == "" and c.alive and c.injuries.is_empty():
			for line: String in steps:
				if line.begins_with("Court ") or line.begins_with("Propose to ") or line.begins_with("Get to know ") or line.begins_with("You could try for a child with ") or line.begins_with("Teach ") or line.contains(" is old enough to train: set them to "):
					# SIM-332: courting and getting to know someone is a week of walking and talking; a player does it every few weeks, not
					# every week, so the style teacher, the report and the lecture keep their weeks (rogue first season: style 4/10 seeds, was 10/10).
					var wooing: bool = line.begins_with("Court ") or line.begins_with("Get to know ")
					if wooing and day - int(done.get("last_court_day", -999)) < 28:
						continue
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
						if wooing:
							done["last_court_day"] = day
					break
		# SIM-147: an "Unseal <power> in the artifact" line costs no stones and no days, and the weekly spar / practise lines
		# below take the whole week when they fire, so it stayed on the card for 70+ days (56 weekly repeats in 2 seeds). A player takes it at once.
		if acted == "":
			for line: String in steps:
				if line.begins_with("Unseal "):
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
					break
		# SIM-042: the practice line sits mid-list behind errands the sim always takes first (case (a): it never practised, so
		# no style ever levelled). A player who reads it practises that style, at most once a week (SIM-132: was 3 weeks, which left the sim idle for a month with the line on the card), from day 120 on, after the early
		# friend and sect errands (practising from day 15 delayed the first Friend by ~55 days).
		if acted == "" and day >= 120 and day - int(done.get("last_practise_day", -999)) >= 14:
			for line: String in steps:
				if _is_practise_line(line):
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
						done["last_practise_day"] = day
						break
		# GUIDE-306: a first-spar line ("<Name> (...) here would spar with you") sits behind errands the sim always takes first;
		# a player who reads it spars once, from day 120 on, once a week at most.
		if acted == "" and day >= 120 and day - int(done.get("last_spar_day", -999)) >= 7:
			for line: String in steps:
				if line.contains(" here would spar with you") or line.begins_with("Spar with "):
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
						done["last_spar_day"] = day
					break
		# SIM-142: a practise line acted on in the last 14 days stays on top of the card (levels take weeks): the sim works the
		# lines below it first and practises again only when they give nothing, instead of repeating it every week.
		# SIM-224: a recurring board-mission goal tops the card every week and breaks the loop, so the treasury's method offer
		# below it was never reached (seed 6: 8,480 contribution against a 700 price, 300+ days). The offer is a one-time claim a
		# player takes as soon as the card shows it: take it before the weekly goals.
		if acted == "":
			for line: String in steps:
				if _is_method_offer_line(line) and int(tries.get(line, 0)) < HINT_MAX_TRIES:
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
						tries[line] = int(tries.get(line, 0)) + 1
					break
		# SIM-310: a cheap cure on the card is taken at once, as a player would (a 'Goal: ... meditate' line tops the card and
		# the injury line two rows down waited 50+ days in seed 7 while a clinic 20 stones away treated it). A line that only says
		# to rest changes nothing (meditating heals), so it keeps its place.
		if acted == "" and c.alive and not c.injuries.is_empty():
			for line: String in steps:
				# SIM-332: a cure the purse cannot pay ("(you have N)") is only a rest; taking it each week kept the outer disciple off the
				# missions that earn the stones (azure seed 1 rested days 90-160 and never won the contest).
				var unaffordable: bool = Guidance.heal_source(c, gs.data, gs.current_region, gs.world_flags).contains(" (you have ")
				if line.begins_with("Treat your injuries") and not line.contains("rest or meditate") and not unaffordable and int(tries.get(line, 0)) < HINT_MAX_TRIES:
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
					break
		# SIM-263: a reader who sees "stories you haven't met yet" goes exploring, at most once a fortnight (it costs a day).
		# SIM-308: a due sect duty line (first on the card) goes before the fortnightly stories trip.
		var duty_first: bool = not steps.is_empty() and steps[0].begins_with("Your sect duty")
		if acted == "" and not duty_first and day - int(done.get("last_fresh_day", -999)) >= 7:
			var fresh_lines: Array[String] = steps.duplicate()
			for ranked_line: String in Guidance.hints(c, gs.data, gs.hint_density(), 5, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events):
				fresh_lines.append(ranked_line)  # the 4th hint is below the card; a player opens the Journal's Today tab
			for line: String in fresh_lines:
				if is_fresh_explore_line(line):
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
						done["last_fresh_day"] = day
					break
		# SIM-318: the spouse's "Cultivate with" line sits below the goal line (third on a 3-line card), so the goal's meditate step
		# took the week every time (dual days 0 in 9/10 seeds). A player who reads it spends the month with their spouse, at most
		# once a month, unless a sect duty line leads the card.
		if acted == "" and not duty_first and day - int(done.get("last_dual_day", -999)) >= Calendar.DAYS_PER_MONTH:
			for line: String in steps:
				if line.begins_with("Cultivate with "):
					acted = _act_on_hint(gs, c, done, line, day)
					if acted != "":
						acted_line = line
						done["last_dual_day"] = day
					break
		var practise_deferred := ""
		var goal_deferred := ""
		var practised_recently := day - int(done.get("last_practise_day", -999)) < 14
		for line: String in steps:
			if acted != "":
				break
			if practised_recently and practise_deferred == "" and _is_practise_line(line):
				practise_deferred = line
				continue
			# SIM-178: a sect member's reach goal ("meditate, about 92 years") is first on the card and its ETA changes weekly, so it never
			# retires and the board mission under it was never read. A member who sees a sect mission line works that first and
			# meditates the week only when the mission gives nothing.
			if goal_deferred == "" and not c.is_rogue() and _is_reach_goal_line(line) and (_has_sect_mission_line(steps) or _has_named_errand_line(steps)):
				goal_deferred = line
				continue
			# A line acted on HINT_MAX_TRIES times that is still there is one the policy cannot finish: a player moves on.
			if int(tries.get(line, 0)) < HINT_MAX_TRIES:
				acted = _act_on_hint(gs, c, done, line, day)
				if friend_debug and (line.begins_with("Congratulate ") or line.begins_with("Meditate beside ") or line.begins_with("Invite ") or line.begins_with("Write to ")):
					print("  [SIM-058] day %d (main loop) %s -> %s" % [day, line.substr(0, 90), acted if acted != "" else "no action"])
			if acted != "":
				acted_line = line
				if _is_practise_line(line):
					done["last_practise_day"] = day
				if counts_as_try(line, acted) and acted != "lend" and acted != "friend_meditate" and acted != "lecture" and acted != "mission" and acted != "meditate_goal":  # SIM-260: the "about N years of meditation" goal keeps its text for months; a week of meditation is progress, not a futile try (it used to retire after HINT_MAX_TRIES and sit unactionable);  # SIM-179: a board mission line recurs by name every month, so taking it must not retire it;  # SIM-136: an attended lecture drops its line, and the same "(N days left)" text recurs monthly, so it must not retire; SIM-128: a sit repeats every cooldown; SIM-102: a lend that raised favor is progress, not a futile try (the card line reads the same each week, so 3 lends used to retire it at favor ~21 of 40)
					tries[line] = int(tries.get(line, 0)) + 1
				break
			skipped.append(line)
		if acted == "" and goal_deferred != "":
			acted = _act_on_hint(gs, c, done, goal_deferred, day)
			if acted != "":
				acted_line = goal_deferred
		if acted == "" and practise_deferred != "":
			acted = _act_on_hint(gs, c, done, practise_deferred, day)
			if acted != "":
				acted_line = practise_deferred
				done["last_practise_day"] = day
		if acted == "":
			# GUIDE-275: a great beast that is not for now: the player cultivates the week (raising the odds the line rates).
			for line in skipped:
				if line.begins_with("Goal: Beat a great beast"):
					acted = _prepare_week(gs, c)
					acted_line = line
					break
			if acted != "":
				skipped.erase(acted_line)
		for line in skipped:
			if is_informational(c, gs.data, gs.world_flags, line):
				continue
			if acted == "contest" and is_contest_goal_clause(line):  # SIM-225: the sim acted on the contest this week
				continue
			if is_contest_goal_clause(line) and not line.contains("; until then: "):
				continue  # SIM-259: a contest goal with no training step has nothing to press (inside 30 days the odds/prep lines carry the advice); the sim moved on to the next card line
			var key := RegEx.create_from_string("\\d+").sub(line, "N", true)
			key = key.substr(0, 70)
			# SIM-368: a cure the purse cannot pay ends in "Or rest" (SIM-098): the player rests anyway, so the line is not unactionable.
			# An affordable cure on the card goes with the week's action (a mission took the week first and the cure waited, SIM-310): treat now.
			if line.begins_with("Treat your injuries") and c.alive and not c.injuries.is_empty() and not line.contains("rest or meditate"):
				if Guidance.heal_source(c, gs.data, gs.current_region, gs.world_flags).contains(" (you have "):
					continue
				var cure := {"healed": 0}
				_heal_before_fighting(gs, c, cure)
				if int(cure["healed"]) > 0:
					hints_log["acted"]["heal"] = int(hints_log["acted"].get("heal", 0)) + 1
					continue
			hints_log["unmatched"][key] = int(hints_log["unmatched"].get(key, 0)) + 1
		if record_weeks:
			var top: Array[String] = []
			for line: String in _next_steps(gs, c, day).slice(0, 5):
				top.append(line.substr(0, 80))
			var defence := Guidance.thin_defence_hint(c, gs.data, String(gs.current_region), gs.world_flags)  # SIM-078: the thin-defence line as the card shows it here
			var goal_rank := -1  # SIM-078: where the Foundation goal "Learn a body art and wear armor" sits in the card (-1 = absent)
			var all_steps := _next_steps(gs, c, day)
			for i in all_steps.size():
				if all_steps[i].begins_with("Goal: ") and (all_steps[i].contains("Learn a body art and wear armor") or all_steps[i].contains("from your sect treasury") or all_steps[i].contains(" here (")):
					goal_rank = i
					break
			var life_trace := _lifespan_trace(gs, c, day)
			if life_trace != "":
				print("  [SIM-260] %s" % life_trace)
			var earn_lines: Array[String] = []  # SIM-363: the earning lines anywhere in the card's hints, to see whether a broke player is told how to earn
			for el: String in all_steps:
				if el.begins_with("Short on stones") or el.begins_with("Short of stones") or el.begins_with("Low on stones") or el.begins_with("Headman Zhou has work"):
					earn_lines.append(el.substr(0, 90))
			week_trace.append({"day": day, "acted": acted if acted != "" else "(idle)", "line": acted_line.substr(0, 80), "top": top, "earn": earn_lines, "region": String(gs.current_region), "stones": c.item_count("spirit_stone"), "start_day": week_start_day, "defence": defence, "goal_rank": goal_rank, "body": Techniques.knows_kind(c, gs.data, "body"), "armor": String(c.equipment.get("armor", "")) != "", "realm": c.realm_index, "buy": String(Guidance.best_buy_offer(c, gs.data, String(gs.current_region), {"_today": day}).get("name", "")), "life": life_trace})  # SIM-085  # SIM-260
		if empty_stretches:
			note_novelty(gs, c, day, acted, acted_line)
		if trace_first_win and (LifeStats.get_stat(c, "fights_won") < 1 or c.techniques.is_empty() or not press_log["first"].has("first_friend") or not press_log["first"].has("first_stage")):  # GUIDE-281/282: traced on to the first technique and the first friend
			var shown: Array[String] = []
			for line: String in _next_steps(gs, c, day).slice(0, 4):
				shown.append(line.substr(0, 90))
			print("  day %3d | acted %-9s on %s\n           top4: %s" % [day, acted if acted != "" else "(idle)", acted_line.substr(0, 70), "\n                 ".join(shown)])
		if trace_tier2 and not press_log["first"].has("friend_tier2"):
			var shown2: Array[String] = []
			for line2: String in _next_steps(gs, c, day).slice(0, 4):
				shown2.append(line2.substr(0, 90))
			var fav := ""
			for nid: String in gs.npc_favor:
				if int(gs.npc_favor[nid]) >= 20:
					fav += "%s %d, " % [nid, int(gs.npc_favor[nid])]
			print("  day %3d | %s | acted %-9s on %s | favors %s\n           top4: %s" % [day, String(gs.current_region), acted if acted != "" else "(idle)", acted_line.substr(0, 70), fav, "\n                 ".join(shown2)])
		if trace_family:
			_sample_family(gs, c, day)
		if trace_friend:
			_trace_friend_week(gs, c, day, acted, acted_line)
		if trace_friend_all:
			_trace_friend_all_week(gs, c, day, acted, acted_line)
		if acted == "prepare":
			# GUIDE-277: a week spent cultivating for a beast is a week with nothing else to do: idle, and counted apart.
			hints_log["idle_weeks"] += 1
			hints_log["prepare_weeks"] = int(hints_log.get("prepare_weeks", 0)) + 1
		if acted == "":
			hints_log["idle_weeks"] += 1
			# GUIDE-272: what the Next-steps card said on an idle week (normalised), for --idle-dump.
			var idle_key := " || ".join(skipped).replace("\n", " ")
			idle_key = RegEx.create_from_string("\\d+").sub(idle_key, "N", true).substr(0, 700)
			if idle_key == "":
				idle_key = "(no lines)"
			(hints_log.get_or_add("idle_lists", {}) as Dictionary)[idle_key] = int((hints_log["idle_lists"] as Dictionary).get(idle_key, 0)) + 1
			if mission_trace and day / 30 + 1 >= mission_trace_lo and day / 30 + 1 <= mission_trace_hi:
				print("  MT idle day %d: skipped %s" % [day, idle_key.substr(0, 300)])
			if c.alive:
				gs.cultivate(7, density)
			kinds["meditate"] = true
		else:
			if mission_trace and day / 30 + 1 >= mission_trace_lo and day / 30 + 1 <= mission_trace_hi:
				print("  MT acted day %d: %s -> %s" % [day, acted_line.substr(0, 70), acted])
			hints_log["acted"][acted] = int(hints_log["acted"].get(acted, 0)) + 1
			# SIM-011: per-line tally of lines acted on (the unmatched tally above counts the lines it could not act on).
			var acted_key := RegEx.create_from_string("\\d+").sub(acted_line, "N", true).substr(0, 70)
			(hints_log.get_or_add("acted_lines", {}) as Dictionary)[acted_key] = int((hints_log["acted_lines"] as Dictionary).get(acted_key, 0)) + 1
			kinds[acted] = true
			press_log["presses"] = int(press_log["presses"]) + int(PRESS_COST.get(acted, 3)) + (TRAVEL_PRESSES if gs.current_region != region_before else 0)
			# SIM-033: a 1-day kindness leaves days in the week: a player also attends the lecture or works toward a style lesson.
			# GUIDE-297: a member who finished a mission or report at the hall also reads its lecture line (second in the list).
			var at_hall: bool = not c.is_rogue() and gs.current_region == Sects.home_region(gs.data, String(c.sect["id"]))
			if weekly_extras and c.alive and (acted == "lend" or acted == "tea" or (at_hall and (acted == "mission" or acted == "sect_report"))):
				var extras: Array[String] = []
				for extra: String in steps:
					if extra.begins_with("Lecture at ") or extra.contains("can teach you") or extra.begins_with("Season task") or extra.begins_with("Season task for Qingshi"):
						extras.append(extra)
				if acted == "lend" or acted == "tea":
					extras.append_array(hidden_errands)
				for extra: String in extras:
					var extra_kind := _act_on_hint(gs, c, done, extra, gs.get_node("/root/GameClock").total_days)
					if extra_kind != "":
						kinds[extra_kind] = true
						break
			# SIM-080: the make-a-friend line (rank 3-6, so the card hides it; the sim reads it from the ranked hints) is a 1-day errand: a player who just did
			# something else this week and is still where the villager is adds the lend before the week ends.
			if (weekly_extras or friend_extras) and c.alive and acted != "lend" and acted != "tea" and gs.get_node("/root/GameClock").total_days - day <= 5:
				var friend_lines: Array[String] = []
				friend_lines.append_array(steps)
				friend_lines.append_array(hidden_errands)
				for extra: String in friend_lines:
					if extra.begins_with("Make a friend: lend ") or extra.begins_with("Become friends: lend "):
						var friend_kind := _act_on_hint(gs, c, done, extra, gs.get_node("/root/GameClock").total_days)
						if friend_kind != "":
							kinds[friend_kind] = true
						break
			# An action that took less than the week leaves the rest of it to meditation.
			var left: int = 7 - (gs.get_node("/root/GameClock").total_days - day)
			if left > 0 and c.alive:
				gs.cultivate(left, density)
		if mission_report_on and _mission_ready_week and acted != "mission":
			var k := "%s | %s" % [acted if acted != "" else "(idle)", RegEx.create_from_string("\\d+").sub(acted_line, "N", true).substr(0, 60)]
			mission_other_acts[k] = int(mission_other_acts.get(k, 0)) + 1
		_mission_ready_week = false
		note_milestones(gs, c)
	return kinds


## SIM-058: a friend line that ranks 1-2 on the card is acted on first (congratulate, meditate beside, a day out, the invite).
static func _follow_friend_line(gs: Node, c: CharacterData, done: Dictionary, day: int) -> String:
	if not c.injuries.is_empty():
		return ""
	var card_top: Array = Guidance.hints(c, gs.data, gs.hint_density(), 12, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events).slice(0, 2)  # the ranked hints, as --hint-rank counts them
	for line: String in card_top:
		if line.begins_with("Equip the "):  # SIM-141: a bag piece the card says to put on
			var equip_id := _equip_id_in_line(gs, line)
			if equip_id != "" and Equipment.check_equip(c, gs.data, equip_id) == "":
				gs.equip_item(equip_id)
				return "equip_gear"
			continue
		if line.begins_with("Buy a ") or line.begins_with("Buy an "):  # GUIDE-329: a first weapon or armour the card names
			var gear_id := _gear_id_in_line(gs, line)
			if gear_id != "" and _buy_gear(gs, c, gear_id):
				return "first_gear"
			continue
		if line.begins_with("Bring ") or line.contains(" needs a ") or line.contains(" needs an "):  # SIM-061: GUIDE-330's friend-request line
			var aided := _act_on_friend_request(gs, c, done, line)
			if aided != "":
				return aided
			continue
		if line.begins_with("Court ") or line.begins_with("Propose to ") or line.begins_with("Get to know ") or line.begins_with("Congratulate ") or line.begins_with("Grow closer") or line.begins_with("Autumn outing to ") or line.begins_with("Year-end gathering: attend") or line.begins_with("Write to ") or line.begins_with("Meditate beside ") or line.begins_with("Sit with ") or line.begins_with("Invite ") or (line.begins_with("Explore ") and line.contains(" with ")) or line.contains(" here would spar with you") or line.begins_with("Make a friend: lend ") or line.begins_with("Become friends: lend "):  # SIM-374: spar and lend lines too
			var did := _act_on_hint(gs, c, done, line, day)
			if line.begins_with("Get to know "): print("  [SIM-313] day %d: %s -> %s" % [day, line, did])
			if friend_debug:
				print("  [SIM-058] day %d: %s -> %s" % [day, line.substr(0, 90), did if did != "" else "no action"])
			if did != "":
				return "friend_" + did
	return ""


## SIM-061: acts on GUIDE-330's friend-request line: deliver when held, else buy where it is sold (here, or in another
## region when the route fits the days left), then deliver. Returns "friend_aid" or "" (no action).
static func _act_on_friend_request(gs: Node, c: CharacterData, done: Dictionary, line: String) -> String:
	var today: int = gs.get_node("/root/GameClock").total_days
	var life := int(FriendAid.rules(gs.data).get("expire_days", 60))
	for id: String in c.friend_aid:
		var npc: CharacterData = gs.npcs.get(id)
		if npc == null or not (line.begins_with("%s needs a" % npc.name) or line.contains(" to %s in " % npc.name)):
			continue
		var item_id := String(c.friend_aid[id].get("item", ""))
		var left := life - (today - int(c.friend_aid[id].get("day", 0)))
		var home: String = gs.current_region
		var dest := Npcs.region_of(npc, gs.data)
		if c.item_count(item_id) == 0:
			if done.get("saving", false):
				return ""
			var shop := ""
			var best := 1000
			for rid: String in gs.data.regions:
				var d := 0 if rid == home else Guidance.route_days(c, gs.data, home, rid)
				if d >= 0 and d < best and d <= left and Guidance.merchant_selling(gs.data, rid, item_id) != "":
					best = d
					shop = rid
			if shop == "" or c.item_count("spirit_stone") < int(gs.data.items[item_id].get("price", 0)):
				return ""
			if _go_to(gs, c, shop):
				gs.buy_item(item_id)
		if c.item_count(item_id) > 0 and c.alive:
			_walk_to(gs, c, dest)
			gs.give_friend_aid(id)
		if c.alive and gs.current_region != home:
			_walk_to(gs, c, home)
		if not c.friend_aid.has(id):
			friend_aid_log["delivered"] += 1
			return "friend_aid"
		return ""
	return ""


## SIM-130: walks to the seller of `gear_id` (here, else the nearest within 2 days), buys and equips it, walks home.
## True when the piece ended up equipped.
static func _buy_gear(gs: Node, c: CharacterData, gear_id: String) -> bool:
	if c.item_count("spirit_stone") < int(gs.data.items[gear_id].get("price", 0)):
		return false
	var home: String = gs.current_region
	var shop := home  # SIM-061: the seller here, else the nearest one within 2 days
	if Guidance.merchant_selling(gs.data, home, gear_id) == "":
		shop = ""
		var best_days := 3
		for rid: String in gs.data.regions:
			var d := Guidance.route_days(c, gs.data, home, rid)
			if d >= 0 and d < best_days and Guidance.merchant_selling(gs.data, rid, gear_id) != "":
				best_days = d
				shop = rid
	if shop == "":
		return false
	if _go_to(gs, c, shop):
		gs.buy_item(gear_id)
		if c.item_count(gear_id) > 0:
			gs.equip_item(gear_id)
	if c.alive and gs.current_region != home:
		_walk_to(gs, c, home)
	if c.item_count(gear_id) == 0 and not c.equipment.is_empty():
		gear_far_log["acted"] += 0 if shop == home else 1
		return true
	return false


## SIM-141: the item id of the "Equip the <name> from your bag" line, "" when none matches.
static func _equip_id_in_line(gs: Node, line: String) -> String:
	for id: String in gs.data.items:
		if Equipment.slot_of(gs.data, id) != "" and line.begins_with("Equip the %s from your bag" % String(gs.data.items[id].get("name", id))):
			return id
	return ""


## GUIDE-329: the item id of the "Buy a <name> at ..." line, "" when none matches.
static func _gear_id_in_line(gs: Node, line: String) -> String:
	for id: String in gs.data.items:
		if Equipment.slot_of(gs.data, id) != "" and line.begins_with("Buy %s at " % Text.a(String(gs.data.items[id].get("name", id)))):
			return id
	return ""


## SIM-057: acts on the card lines the line dispatch has no action for. Returns the action's name or "".
static func _follow_card(gs: Node, c: CharacterData, day: int, done: Dictionary) -> String:
	var today: int = gs.get_node("/root/GameClock").total_days
	# Year-end gathering: stay at the hall in the week before, attend when open.
	if not c.is_rogue():
		var d := Sects.days_until_year_end(c, gs.data, today)
		var hall := Sects.home_region(gs.data, String(c.sect["id"]))
		if d >= 0 and d <= 7 and hall != "":
			_walk_to(gs, c, hall)
			if gs.current_region == hall:
				if d == 0 and Sects.check_year_end(c, gs.data, today, hall) == "":
					gs.attend_year_end()
					return "year_end"
				if d > 0:
					gs.cultivate(7, gs.hint_density())
					return "year_end_wait"
	# Secret realm: a floor rated >= 40 in 100, at most once a day per realm.
	if c.injuries.is_empty():
		for realm_id: String in gs.data.secret_realms:
			var def: Dictionary = gs.data.secret_realms[realm_id]
			if not SecretRealms.is_open(def, today) or not SecretRealms.admits(c, gs.data, def):
				continue
			var key := "realm_%s_%d" % [realm_id, today]
			if done.has(key):
				continue
			var floor_def := SecretRealms.next_floor(c, def, today)
			if floor_def.is_empty():
				continue
			var guardian := String(floor_def.get("guardian", ""))
			if guardian != "" and Combat.win_chance(c, gs.data, gs.data.enemies[guardian]) < 0.4:
				continue
			var home: String = gs.current_region
			_walk_to(gs, c, String(def.get("region", "")))
			if SecretRealms.check_enter(c, gs.data, realm_id, gs.current_region, today) == "":
				done[key] = true
				gs.enter_secret_realm(realm_id)
				if home != gs.current_region and c.alive:
					_walk_to(gs, c, home)
				return "secret_realm"
			if home != gs.current_region and c.alive:
				_walk_to(gs, c, home)
	# First craft: gather the first missing ingredient of a known in-rank recipe, then craft once.
	if LifeStats.get_stat(c, "items_crafted") == 0:
		for recipe_id: String in Guidance.craftable_now(c, gs.data):
			gs.refine(recipe_id)
			return "first_craft"
		for prof_id: String in gs.data.professions:
			if not c.professions.has(prof_id):
				continue
			for recipe_id: String in Alchemy.known_recipes(c, gs.data, prof_id):
				var recipe: Dictionary = gs.data.recipes[recipe_id]
				if int(recipe.get("min_rank", 0)) > Professions.rank_of(c, prof_id):
					continue
				for ing: String in recipe["ingredients"]:
					if ing == "spirit_stone" or c.item_count(ing) >= int(recipe["ingredients"][ing]):
						continue
					var season := Calendar.season_of(today)
					for rid in _near_regions(gs, c):
						for place: Dictionary in gs.data.regions[rid].get("places", []):
							for e: Dictionary in place.get("gather_table", []):
								if String(e.get("item", "")) == ing and Exploration.in_season(e, season.to_lower()) and _go_to(gs, c, rid):
									if craft_debug:
										print("craftdbg day %d at %s: %s needs %s x%d (have %d) -> %s/%s | card: %s" % [_day(gs), gs.current_region, recipe_id, ing, int(recipe["ingredients"][ing]), c.item_count(ing), rid, place.get("name", "?"), Guidance.first_craft_gather_hint(c, gs.data, String(gs.current_region), _day(gs))])
									for _t in 4:
										if c.item_count(ing) >= int(recipe["ingredients"][ing]) or not c.alive:
											break
										gs.gather(place.get("gather_table", []), int(place.get("gather_days", 2)))
									return "first_craft_gather"
	return ""


## SIM-106: what is new this week against last week: an item kind, a friend tier, a technique, a fight won, a place, a season task or a breakthrough.
static func note_novelty(gs: Node, c: CharacterData, day: int, acted: String, acted_line: String) -> void:
	var tiers := 0
	for npc_id: String in gs.npc_favor:
		tiers += Folk.tier_index(gs.data, int(gs.npc_favor[npc_id])) + 1
	var sig := {"item kind": c.inventory.size(), "friend tier": tiers, "technique": c.techniques.size(), "fight won": LifeStats.get_stat(c, "fights_won") > 0,
		"place": c.visited_regions.size(), "season task": int(bool(c.season_tasks.get("done", false))), "breakthrough": c.realm_index * 100 + c.stage,
		"sect step": _sect_steps(c), "outing": LifeStats.get_stat(c, "encounters")}  # SIM-129: an explore outing counts  # SIM-116: a mission, lecture or contest round is progress a player sees
	var novel: Array[String] = []
	if not _novelty_prev.is_empty():
		for k: String in sig:
			if sig[k] != _novelty_prev[k] and (k != "item kind" or int(sig[k]) > int(_novelty_prev[k])):
				novel.append(k)
	_novelty_prev = sig
	empty_log.append({"day": day, "novel": novel, "acted": acted if acted != "" else "(idle)", "line": acted_line.substr(0, 70)})


## SIM-116: sect milestones done so far (missions, lectures, contest rounds and wins, rank); a rise is something new.
static func _sect_steps(c: CharacterData) -> int:
	return LifeStats.get_stat(c, "missions_done") + LifeStats.get_stat(c, "lectures_attended") + LifeStats.get_stat(c, "contest_rounds_won") \
		+ LifeStats.get_stat(c, "contest_wins") + int(c.sect.get("rank", 0)) * 10


## SIM-106: stretches of 7+ days with nothing new, as {from, to, days, acts: {action: weeks}, lines: {line: weeks}}.
## SIM-220: a treatment ("heal", "heal_far") is not a failed attempt at a line the policy cannot finish. Each failed Foundation
## breakthrough brings a fresh injury under the same "Treat your injuries: claim ..." text; counting its cures retired the line after
## HINT_MAX_TRIES, so seed 9 (practise arm) stayed at x0.5 qi for ~600 days and never reached Foundation.
static func counts_as_try(line: String, acted: String) -> bool:
	return not (line.begins_with("Treat your injuries") and (acted == "heal" or acted == "heal_far"))


## SIM-132: the card's short form is "Practise <style> on" (cut at SHORT_HINT_CHARS), the long one "... on the Techniques screen: ...";
## the sim only matched the long form, so it sat idle for weeks with the practise line on the card.
static func _is_practise_line(line: String) -> bool:
	return (line.begins_with("Practise ") and (line.contains(" on the Techniques") or line.ends_with(" on"))) or art_lag_art_name(line) != ""


## SIM-259: the art named by the art-lag line "Your Stone Skin Tempering is Lv 1; a Foundation cultivator usually holds Lv 3 ...", else "".
static func art_lag_art_name(line: String) -> String:
	var sm := RegEx.create_from_string("^Practise (.+) \\(Lv \\d+/\\d+\\)$").search(line)  # the card's short form
	if sm != null:
		return sm.get_string(1)
	if not line.begins_with("Your ") or not line.contains(" usually holds Lv "):
		return ""
	var end := line.find(" is Lv ")
	return line.substr(5, end - 5) if end > 5 else ""


## SIM-138: the far season task's short card form "Land a Lotus Bass: Misty Forest (3d)" (SIM-138: the sim only matched the
## long "Season task: ..." form, so a rogue sat idle with this line on the card). Returns the task text's head ("Land a Lotus Bass") or "".
static func far_season_task_head(line: String) -> String:
	if line.begins_with("Season") or line.begins_with("Goal:"):
		return ""
	var m := RegEx.create_from_string("^([A-Z][^:]+?): [A-Z][A-Za-z ]+(?:, [A-Z][A-Za-z ]+)? \\(\\d+d\\)$").search(line)
	return m.get_string(1) if m != null else ""


## SIM-138: true when the task text `text` is the one the short far line head names.
static func far_task_matches(text: String, head: String) -> bool:
	return head != "" and (text == head or text.begins_with(head + " ") or text.begins_with(head + "."))


## SIM-140: the home line, long ("Home to Qingshi (10d): hunt 3 Wild Boar (fair); ...") or short ("Home (10d): hunt 3 Wild Boar").
## Returns {days, reasons: Array[String]} or {} when the line is not a home line.
static func home_call_parts(line: String) -> Dictionary:
	var m := RegEx.create_from_string("^Home(?: to Qingshi)? \\((\\d+)d\\): (.+)$").search(line)
	if m == null:
		return {}
	var reasons: Array[String] = []
	for part: String in m.get_string(2).split("; "):
		reasons.append(part)
	return {"days": int(m.get_string(1)), "reasons": reasons}


## SIM-140: the beast a home line's hunt reason names ("hunt 3 Wild Boar (fair)" -> {count: 3, beast: "Wild Boar"}), else {}.
static func home_hunt_reason(parts: Dictionary) -> Dictionary:
	for reason: String in parts.get("reasons", []):
		var m := RegEx.create_from_string("^hunt (\\d+) ([A-Z][A-Za-z' -]*?)(?: \\(.*)?$").search(reason)
		if m != null:
			return {"count": int(m.get_string(1)), "beast": m.get_string(2)}
	return {}


## SIM-140: the friend an invite-flow line names: "Invite <Name> to your sect", "Invite <Name> into the ...", or the waiting
## form "<Name> would join [the <sect>] once ..."; "" for any other line.
static func invite_line_name(line: String) -> String:
	var m := RegEx.create_from_string("^Invite (.+?) (?:to your sect|into the )").search(line)
	if m != null:
		return m.get_string(1)
	var w := RegEx.create_from_string("^(.+?) would join ").search(line)
	return w.get_string(1) if w != null and not line.begins_with("Grow closer") else ""


## SIM-260: when the "At this pace you die before" line shows, the numbers behind it (day, realm/stage, age, years left, nominal and recent pace in years to the next realm); "" otherwise.
static func _lifespan_trace(gs: Node, c: CharacterData, day: int) -> String:
	var line := Guidance.lifespan_pace_hint(c, gs.data, gs.hint_density(), String(gs.current_region), day)
	if line == "":
		return ""
	var nominal := Cultivation.years_to_next_realm(c, gs.data, maxf(gs.hint_density(), Cultivation.pace_density(c, gs.data, String(gs.current_region))))
	return "day %d, realm %d stage %d, age %d, %d yrs left, nominal %.1f yrs, recent %.1f yrs (%s)" % [day, c.realm_index, c.stage, c.age_years(), Cultivation.years_left(c, gs.data), nominal, Cultivation.years_to_next_realm_recent(c, gs.data, day), line]


## SIM-134: the realm goal "Goal: Reach <realm>[: about N of meditation, then a breakthrough (N percent).]" (short or long form).
## The trial ("for the"), rank ("to become"), attempt-now and gather-qi forms are other advice.
## SIM-178: true when the card holds a board-mission line ("Sect mission: <name> ...") or the rank goal ("Goal: Rank 2 ...: N/M contribution, ~D of missions", cut short on the card).
static func _has_sect_mission_line(card: Array) -> bool:
	for line: String in card:
		if line.begins_with("Sect mission: ") or line.begins_with("Goal: Rank "):
			return true
	return false


## SIM-320: a long meditation goal ("about 94 years") sits first on a Foundation card for months while the lecture and the
## get-to-know line under it were never read (seed 2: 176 quiet days, 22 weeks of meditate_goal). A player reads them first;
## the goal still gets the week when neither gives anything.
static func _has_named_errand_line(card: Array) -> bool:
	for line: String in card:
		if line.begins_with("Lecture at ") or line.begins_with("Get to know "):
			return true
	return false


static func _is_reach_goal_line(line: String) -> bool:
	if not line.begins_with("Goal: Reach "):
		return false
	for other: String in [" for the ", " to become ", "attempt the breakthrough", "gather qi"]:
		if line.contains(other):
			return false
	return true


## SIM-139: the week plan for a card holding the realm goal line: {"friend": the first actionable friend line on the card or "",
## "med_days": days to meditate after acting on it (7 alone, at most 6 with a friend line)}.
static func goal_week_plan(card: Array) -> Dictionary:
	for line: String in card:  # SIM-302: a sit-together week IS the meditation (+10% qi, +2 favor): it comes before the 1-day tea or lend, which wait for the weeks the sit is on cooldown
		if line.begins_with("Sit with ") or line.begins_with("Meditate beside "):
			return {"friend": line, "med_days": 6}
	for line: String in card:
		for prefix: String in ["Make a friend: lend ", "Become friends: lend ", "Grow closer", "Congratulate ", "Write to "]:
			if line.begins_with(prefix):
				return {"friend": line, "med_days": 6}
	return {"friend": "", "med_days": 7}


## SIM-146: the training clause of a "Lost the ... Next one in <Month> (~N days): <clause>." / "Next contest in <Month>:
## <clause>" line, capitalised; any other line comes back unchanged.
static func after_clause(line: String) -> String:
	var clause := ""
	if line.contains("; until then: "):  # SIM-216: the contest goal's own training step
		clause = line.substr(line.find("; until then: ") + 14)
	elif line.begins_with("Lost the ") and line.contains("): "):
		clause = line.substr(line.find("): ") + 3).trim_suffix(".")
	elif line.begins_with("Next contest in ") and line.contains(": "):
		clause = line.substr(line.find(": ") + 2)
	else:
		return line
	return clause.substr(0, 1).to_upper() + clause.substr(1)


## SIM-135: the three contest-training lines (SIM-133) as the card shows them, long or short (cut at SHORT_HINT_CHARS).
## The mission's name sits between "Sect mission: " / "Mission: " and " (+"; "" when the line is not a mission line.
static func training_mission_name(line: String) -> String:
	var from_goal := line.contains("; until then: ")  # SIM-216: the goal's step carries no "(+N ...)" tail
	line = after_clause(line)
	var rest := ""
	if line.begins_with("Sect mission: "):
		rest = line.trim_prefix("Sect mission: ")
	elif line.begins_with("Mission: "):
		rest = line.trim_prefix("Mission: ")
	else:
		return ""
	var at := rest.find(" (+")
	if at < 0 and from_goal:
		return rest
	return rest.substr(0, at) if at > 0 else ""


## SIM-296: the worst contest round's win chance for the player now (0 when the sect has no contest foes).
static func _contest_odds(gs: Node, c: CharacterData, day: int) -> float:
	var worst := Guidance._worst_contest_round(c, gs.data, maxi(day, 0), gs.npcs)
	return float(worst.get("odds", 0.0))


## "Spar with <Name> here to train for the contest" (or its cut form) -> "<Name>", else "".
static func training_spar_name(line: String) -> String:
	line = after_clause(line)
	if not line.begins_with("Spar with "):
		return ""
	var rest := line.trim_prefix("Spar with ")
	var at := rest.find(" here")
	return rest.substr(0, at) if at > 0 else ""


## "Train for the contest: meditate at <place>[ in <region>]" -> {place, region} (either may be cut short), else {}.
static func training_meditate_target(line: String) -> Dictionary:
	line = after_clause(line)
	var head := "Train for the contest: meditate at "
	if not line.begins_with(head):
		return {}
	var rest := line.trim_prefix(head)
	var at := rest.find(" in ")
	if at < 0:
		return {"place": rest, "region": ""}
	return {"place": rest.substr(0, at), "region": rest.substr(at + 4)}


## "Floor N of the <realm>: ..." (the fair-odds form, not "... is beyond you") -> realm id, else "".
static func floor_line_realm(line: String, data: GameData) -> String:
	if not line.begins_with("Floor ") or line.contains(" is beyond you"):
		return ""
	var of_at := line.find(" of the ")
	var colon := line.find(": ")
	if of_at < 0 or colon < of_at:
		return ""
	var realm_name := line.substr(of_at + " of the ".length(), colon - of_at - " of the ".length())
	for realm_id: String in data.secret_realms:
		if String(data.secret_realms[realm_id].get("name", "")) == realm_name:
			return realm_id
	return ""


static func empty_stretch_rows(rows: Array[Dictionary], min_days: int = 7) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var start := -1
	var acts := {}
	var lines := {}
	var last := -1
	for r in rows:
		var day := int(r["day"])
		# SIM-140: a week is idle only when the card had no new line and the sim took no act.
		if (r["novel"] as Array).is_empty() and String(r["acted"]) == "(idle)":
			if start < 0:
				start = last if last >= 0 else day
				acts = {}
				lines = {}
			acts[r["acted"]] = int(acts.get(r["acted"], 0)) + 1
			var key := RegEx.create_from_string("\\d+").sub(String(r["line"]), "N", true)
			lines[key] = int(lines.get(key, 0)) + 1
		else:
			if start >= 0 and last - start >= min_days:
				out.append({"from": start, "to": last, "days": last - start, "acts": acts, "lines": lines})
			start = -1
		last = day
	if start >= 0 and last - start >= min_days:
		out.append({"from": start, "to": last, "days": last - start, "acts": acts, "lines": lines})
	return out


## SIM-119: true when a lend line names `npc_name`; the short card form drops "a hand" ("Become friends: lend Bai Qingwu 26/40"), so match the name, not the full phrase.
static func _lend_names(line: String, npc_name: String) -> bool:
	for prefix: String in ["Make a friend: lend %s", "Become friends: lend %s"]:
		var head: String = prefix % npc_name
		if line.begins_with(head) and (line.length() == head.length() or not line[head.length()].to_lower() != line[head.length()].to_upper()):
			return true
	return false


## SIM-017: records the day and press count of each milestone the first time it holds.
static func note_milestones(gs: Node, c: CharacterData) -> void:
	var first: Dictionary = press_log["first"]
	var held := {"first_stage": c.realm_index * 100 + c.stage > 0, "first_win": LifeStats.get_stat(c, "fights_won") > 0,
		"first_technique": not c.techniques.is_empty(), "first_gear": not c.equipment.is_empty(), "first_breakthrough": c.realm_index >= 1, "sect_joined": not c.is_rogue(), "first_friend": false, "friend_tier2": false, "close_friend": false, "sworn_friend": false,
		"first_lesson": not c.lessons_taught.is_empty(), "first_friend_scene": not c.scenes_seen.is_empty()}  # SIM-024: first FOLK-020 lesson taught / first FOLK-013 scene shown
	for npc_id: String in gs.npc_favor:
		var tier := Folk.tier_index(gs.data, int(gs.npc_favor[npc_id]))
		held["first_friend"] = held["first_friend"] or tier >= 0  # the first tier (Acquaintance)
		held["friend_tier2"] = held["friend_tier2"] or tier >= 1  # the second (Friend)
		held["close_friend"] = held["close_friend"] or tier >= 2  # FOLK-037: the third (Close friend)
		held["sworn_friend"] = held["sworn_friend"] or tier >= 3  # FOLK-039: the last (Sworn friend)
	for m: String in MILESTONES:
		if held[m] and not first.has(m):
			first[m] = {"day": gs.get_node("/root/GameClock").total_days, "presses": int(press_log["presses"])}


## SIM-014: where an easy-fight line says to start: "bounty", "mission", "explore" or "" (GUIDE-269 trailing clause).
static func easy_fight_start(line: String) -> String:
	if line.contains("(Bounty Board") or line.contains("(Hunters' Bounty Board"):
		return "bounty"
	if line.contains("(mission board"):
		return "mission"
	if line.contains("(explore "):
		return "explore"
	return ""


## SIM-013: "Easy fight: <text>" with exactly one prefix (the fight text may already carry it).
static func with_easy_fight_prefix(text: String) -> String:
	return "Easy fight: " + text.trim_prefix("Easy fight: ")


## SECT-041: the mission line a rank-0 member chasing the next rank's contribution acts on first ("" when none applies).
static func _promotion_mission_line(gs: Node, c: CharacterData) -> String:
	if not hints_policy or not sect_report or c.is_rogue():
		return ""
	if int(c.sect.get("rank", 0)) != 0:
		# SIM-101: from rank 1 the player does a ready mission only when the card shows "Goal: Rank n ..." (the line says how long it takes).
		var card := visible_lines(gs, c, int(gs.get_node("/root/GameClock").total_days))
		var shows_goal := false
		for l in card:
			if l.begins_with("Goal: Rank"):
				shows_goal = true
		if not shows_goal:
			return ""
	var rank := Sects.next_rank(c, gs.data)
	if rank < 0:
		return ""
	var need := int((gs.data.sects[c.sect["id"]] as SectDef).ranks[rank].get("contribution", 0))
	if Sects.contribution_balance(c) >= need:
		return ""
	var best := Guidance.best_mission(c, gs.data, gs.world_flags)
	if best == "" or Sects.check_mission(c, gs.data, best, gs.world_flags, gs.current_region) != "":
		return ""
	return "Sect mission ready: %s (%d contribution to the next rank)" % [gs.data.sect_missions[best].get("name", best), need - Sects.contribution_balance(c)]


## SIM-312: a member waiting on a contest or realm gate with the contribution met takes the board mission the card's
## "Take <mission> (...)" line names. Same "Sect mission ready" wording as _promotion_mission_line so the sim acts on it.
static func _contest_wait_mission_line(gs: Node, c: CharacterData, day: int) -> String:
	if not hints_policy or c.is_rogue():
		return ""
	var line := Guidance.contest_wait_mission_hint(c, gs.data, gs.world_flags, String(gs.current_region), day)
	if line == "":
		return ""
	var shown := false
	for l in visible_lines(gs, c, day):
		if l == line:
			shown = true
	var best := Guidance.best_mission(c, gs.data, gs.world_flags)
	if not shown or best == "" or Sects.check_mission(c, gs.data, best, gs.world_flags, gs.current_region) != "":
		return ""
	return "Sect mission ready: %s (contribution while the rank waits)" % gs.data.sect_missions[best].get("name", best)


## SECT-047: the duty hint's own line when it names a covering mission ("... <mission> (N contribution, D) covers it."), else "".
static func _duty_mission_line(gs: Node, c: CharacterData, day: int) -> String:
	if not hints_policy or not sect_report or c.is_rogue() or int(c.sect.get("rank", 0)) < 1:
		return ""
	# SIM-104: the sim steps a week at a time, so a card that shows the line at 7 days left is read at 8 or 1: look one step ahead.
	if not Guidance.duty_line_due(c, gs.data, String(gs.current_region)) and Sects.duty_days_left(c) > Sects.DUTY_REMINDER_DAYS + 7:
		return ""
	var line := Guidance.duty_hint(c, gs.data, gs.world_flags, gs.current_region, day)
	return line if line.contains("covers it.") or line.contains("pays part of it.") else ""


## SIM-048: hint lines 3-5 that are 1-day errands; the only hidden lines the hints policy reads (after a 1-day action).
static var hidden_errands: Array[String] = []


## SIM-048: what the HUD's Next steps card shows with default settings (hud_hints = 2), top first, mirroring hud.gd's
## `_refresh`: the goal line, the hunt line, the season one-left line near the village, then the first 2 hints.
static func visible_lines(gs: Node, c: CharacterData, day: int) -> PackedStringArray:
	return Guidance.visible_next_steps(c, gs.data, gs.clan, gs.hint_density(), gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, gs.season_tasks(), 2, gs.world_events)


## SIM-389: takes the sect mission the card's first mission line names (a 'Mission: <name>' line, or the goal's 'Finish a sect mission'
## by Guidance.best_mission). Walks to the sect hall first; skips a Deadly or unrated fight. Returns "mission" or "".
static func _act_on_mission_line(gs: Node, c: CharacterData, done: Dictionary, day: int) -> String:
	var card: Array[String] = _next_steps(gs, c, day)
	for ranked_line: String in Guidance.hints(c, gs.data, gs.hint_density(), 5, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events):
		card.append(ranked_line)
	var pick := ""
	for line: String in card:
		if line.begins_with("Goal: Finish a sect mission"):
			pick = Guidance.best_mission(c, gs.data, gs.world_flags)
			break
		if line.begins_with("Mission: ") or line.begins_with("Sect mission: "):
			var want := line.trim_prefix("Sect mission: ").trim_prefix("Mission: ")
			var at := want.find(" (+")
			if at > 0:
				want = want.substr(0, at)
			for id: String in Sects.available_missions(c, gs.data, gs.world_flags):
				var mname := String(gs.data.sect_missions[id]["name"])
				if mname == want or mname.begins_with(want):
					pick = id
			break
	if pick == "":
		return ""
	if String(gs.data.sect_missions[pick].get("enemy", "")) != "" and Sects.mission_danger(c, gs.data, pick) in ["Deadly", ""]:
		return ""
	var home := Sects.home_region(gs.data, String(c.sect["id"]))
	if home != "" and gs.current_region != home:
		_walk_to(gs, c, home)
	if not c.alive or Sects.check_mission(c, gs.data, pick, gs.world_flags, gs.current_region) != "":
		return ""
	_take_one_mission(gs, c, done, {}, [] as Array[Dictionary], pick, day)
	return "mission"


## SIM-010: what the HUD's Next steps card lists (see visible_lines), with the sect rank/duty/contest lines first.
static func _next_steps(gs: Node, c: CharacterData, day: int) -> Array[String]:
	var lines: Array[String] = []
	var t0 := Time.get_ticks_usec()
	var t1 := t0
	# SECT-041: a rank-0 member still earning the next rank's contribution does a ready mission before the weekly kindness (an
	# action takes the sim's whole week step; a player does both): the line is the hint's own wording, so Guidance still names it.
	var sect_mission := _promotion_mission_line(gs, c)
	if sect_mission != "":
		lines.insert(0, sect_mission)
	# SECT-047: a rank 1+ member with the month's duty unmet and the reminder showing does the mission the duty line names
	# before the weekly kindness: a player reads that line and a missed duty costs the stipend.
	var duty_line := _duty_mission_line(gs, c, day)
	if duty_line != "":
		lines.insert(0, duty_line)
	elif sect_mission == "":
		var wait_line := _contest_wait_mission_line(gs, c, day)  # SIM-312
		if wait_line != "":
			lines.insert(0, wait_line)
	# SIM-035: a member whose sect contest is open this month (and who is not away from the hall too long) goes and enters it.
	if enter_contests and not c.is_rogue() and Sects.contest_open(c, gs.data, day):
		lines.insert(0, Guidance._contest_hint(c, gs.data, day))
	# SIM-048: exactly what the HUD's Next steps card shows (goal, hunt, season line, first 2 hints), nothing it hides.
	var t2 := Time.get_ticks_usec()
	for shown: String in visible_lines(gs, c, day):
		lines.append(shown)
	var t3 := Time.get_ticks_usec()
	var ranked := Guidance.hints(c, gs.data, gs.hint_density(), 5, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events)
	# SIM-048: hint lines 3-5 are hidden; only the 1-day errands among them are read (see weekly_extras).
	hidden_errands.clear()
	for h: String in ranked.slice(2):
		if h.begins_with("Make a friend: lend ") or h.begins_with("Become friends: lend ") or h.begins_with("Grow closer: share tea at ") or h.contains(" here would spar with you") or h.begins_with("Chat with "):
			hidden_errands.append(h)
	for target: int in hints_at:
		if day >= target and not hints_at_done.has(target):
			hints_at_done[target] = true
			hints_at_log.append({"seed": hints_at_seed, "target": target, "day": day, "lines": Guidance.hints(c, gs.data, gs.hint_density(), 12, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events)})
	if hint_rank and not rank_muted:
		for prefix: String in HINT_RANK_PREFIXES:
			for i in ranked.size():
				if ranked[i].begins_with(prefix) or (prefix == " can teach you " and ranked[i].contains(" can teach you ")) or (prefix == "Invite " and ranked[i].contains(" would join")) or (prefix == " needs a" and ranked[i].contains(" needs a")):  # GUIDE-312: waiting line counts
					var row: Array = hint_rank_log.get_or_add(prefix, [0, 0, 0, 0])
					row[0] += 1
					row[mini(i, 2) + 1] += 1
					break
	if hint_rank and not rank_muted:
		_log_seed_card(ranked, day)
	var t4 := Time.get_ticks_usec()
	for pair: Array in [["make_friend_hint", t1 - t0], ["hud_goal_text", t2 - t1], ["fair_fights", t3 - t2], ["hints", t4 - t3]]:
		step_usec[pair[0]] = int(step_usec.get(pair[0], 0)) + int(pair[1])
	return lines


## SIM-060: counts each ranked line (key = its first words, digits dropped) for the current seed, and the "would join once you are rank N" stretch.
static func _log_seed_card(ranked: Array, day: int) -> void:
	var entry: Dictionary = seed_card_log.get_or_add(hints_at_seed, {"lines": {}, "join": {}})
	var seen := {}
	for i in ranked.size():
		var line: String = ranked[i]
		var key := ""
		for ch in line:
			if ch >= "0" and ch <= "9":
				continue
			key += ch
			if key.length() >= 28:
				break
		if seen.has(key):
			continue
		seen[key] = true
		var row: Array = entry["lines"].get_or_add(key, [0, 0, 0])
		row[0] += 1
		row[1 if i < 2 else 2] += 1
		var at := line.find(" would join")
		var rk := line.find("once you are rank ")
		if at >= 0 and rk >= 0:
			var need := line.substr(rk + 18)
			var j: Array = entry["join"].get_or_add(need, [day, day, 0])
			j[1] = day
			j[2] += 1


## SIM-026: lines that only inform (the almanac's fishing omen with no fishing goal open): a player reads them and moves on.
## SIM-225: a goal clause about the outer-sect contest ("Goal: ... contest ..." / "Win the outer-sect contest in March (in N days)").
static func is_contest_goal_clause(line: String) -> bool:
	return line.begins_with("Win the outer-sect contest") or (line.begins_with("Goal:") and line.to_lower().contains("contest"))


static func is_informational(c: CharacterData, data: GameData, flags: Dictionary, line: String) -> bool:
	if line.begins_with("The hall posts a year-end gathering") or line.begins_with("The hall posts an autumn outing"):
		return true  # SIM-269: "posts ... in N days" is an announcement, not a step; the open lines carry the action
	return line.begins_with("Good for fishing") and bool(Guidance.first_goals(c, data, flags)[3]["done"])


## SIM-026: parses "Your <X> needs <items>: the <Seller> [in <Region> (Nd...)] sells them for N stones each."
## Returns {item_id, region_id ("" = where you stand), price} or {} when the line is not that shape.
static func parse_needs_line(data: GameData, line: String) -> Dictionary:
	var a := line.find(" needs ")
	var b := line.find(": the ", a)
	var e := line.find(" sells them for ", b)
	if a < 0 or b < 0 or e < 0:
		return {}
	var plural := line.substr(a + 7, b - a - 7)
	var item_id := ""
	for id: String in data.items:
		if Items.item_plural(data, id, 2) == plural:
			item_id = id
			break
	if item_id == "":
		return {}
	var seller := line.substr(b + 6, e - b - 6)
	var region_id := ""
	for rid: String in data.regions:
		if seller.contains(" in %s (" % Exploration.region_name(data, rid)):
			region_id = rid
			break
	var price := int(line.substr(e + 16).get_slice(" ", 0))
	return {"item_id": item_id, "region_id": region_id, "price": price}


## SIM-026: buys what a craft line says is missing (up to 5, as many as the stones allow); a seller beyond 3 days or
## too few stones marks the line handled for 30 days.
static func _buy_needed_items(gs: Node, c: CharacterData, done: Dictionary, line: String, day: int) -> String:
	var skips: Dictionary = done.get_or_add("buy_skip", {})
	if int(skips.get(line, -1)) > day:
		return ""
	var info := parse_needs_line(gs.data, line)
	if info.is_empty():
		return ""
	var item_id := String(info["item_id"])
	var price := int(info["price"])
	var target := String(info["region_id"])
	if target != "" and target != gs.current_region:
		var days := int(Guidance.route_days(c, gs.data, gs.current_region, target))
		if days < 0 or days > 3:
			skips[line] = day + 30
			return ""
	if price <= 0 or c.item_count("spirit_stone") < price:
		skips[line] = day + 30
		return ""
	if target != "":
		_walk_to(gs, c, target)
		if gs.current_region != target:
			return ""
	var held := c.item_count(item_id)
	var want := mini(5, c.item_count("spirit_stone") / price)
	for _i in want:
		gs.buy_item(item_id)
	if c.item_count(item_id) > held:
		return "buy"
	skips[line] = day + 30
	return ""


## REVIEW: the paying-craft line in another profession's verb ("Forge 3 ... (sells ~N, ...)", "Inscribe ...: +N net").
static func _is_paying_craft_line(line: String) -> bool:
	for verb: String in Guidance.CRAFT_VERBS.values():
		if line.begins_with(verb + " ") and (line.contains("(sells ~") or line.ends_with(" net")):
			return true
	return false


## SIM-264: acts on "Refine 3 <items> at <workshop> (...)" / "Refine <items>: +N net": finds the paying recipe by output
## name, buys missing ingredients where the current region sells them, crafts up to 3 batches at the workshop region.
static func _refine_paying(gs: Node, c: CharacterData, line: String) -> String:
	var recipe_id := ""
	for rid: String in gs.data.recipes:
		var out_item := String(gs.data.recipes[rid]["output"]["item"])
		if Alchemy.knows(c, gs.data, rid) and (line.contains(Items.item_plural(gs.data, out_item, 3)) or line.contains(Items.item_plural(gs.data, out_item, 2)) or line.contains(Items.item_plural(gs.data, out_item, 1))):
			recipe_id = rid
			break
	if recipe_id == "":
		return ""
	var recipe: Dictionary = gs.data.recipes[recipe_id]
	var batches := maxi(1, Guidance.craft_batches(c, gs.data, gs.current_region, recipe_id, -1))  # SIM-276
	for ing: String in recipe["ingredients"]:
		if ing == "spirit_stone":
			continue
		var want := int(recipe["ingredients"][ing]) * batches - c.item_count(ing)
		for _i in maxi(0, want):
			if Guidance.merchant_selling(gs.data, gs.current_region, ing, -1) == "":
				break
			gs.buy_item(ing)
	var shop := ""
	var order: Array = [gs.current_region]
	order.append_array(gs.data.regions.keys())
	for rid: String in order:
		for place: Dictionary in gs.data.regions.get(rid, {}).get("places", []):
			if shop == "" and String(place.get("type", "")) == "workshop":
				shop = rid
	if shop != "":
		_walk_to(gs, c, shop)
	var made := LifeStats.get_stat(c, "items_crafted")
	for _i in batches:
		if Alchemy.check(c, gs.data, recipe_id) != "":
			break
		gs.refine(recipe_id)
	return "craft" if LifeStats.get_stat(c, "items_crafted") > made else ""


## GUIDE-303: the region a "Goal: <stage> in about <time> at <place> (xN)" line names (a region or one of its places), else "".
static func _goal_region(data: GameData, line: String) -> String:
	var at := line.rfind(" at ")
	var open := line.rfind(" (x")
	if at < 0:
		return ""
	# SIM-184: a place whose name already ends in "(5x qi)" carries no " (xN)" suffix.
	var place := line.substr(at + 4, open - at - 4) if open > at else line.substr(at + 4)
	for id: String in data.regions:
		var region: Dictionary = data.regions[id]
		if String(region.get("name", "")) == place:
			return id
		for pl: Dictionary in region.get("places", []):
			if String(pl.get("display_name", pl.get("name", ""))) == place:
				return id
	return ""


## SIM-175: parses a first-technique goal that names another region ("... ask Aunt Lin (free) in Withered Bone Marsh (12d)",
## "... buy Cloud-Parting Palm at the Pedlar Kong in Azure Peak (9d)") into {verb, who, item_name, region_id}; {} for any other line.
static func parse_far_first_technique(data: GameData, line: String) -> Dictionary:
	var marker := "Learn your first technique: "
	if not line.contains(marker) or not line.ends_with("d)"):
		return {}
	var body := line.get_slice(marker, 1)
	var cut := body.rfind(" (")
	if cut < 0:
		return {}
	body = body.substr(0, cut)
	var at := body.rfind(" in ")
	if at < 0:
		return {}
	var region_name := body.substr(at + 4)
	var action := body.substr(0, at)
	var region_id := ""
	for id: String in data.regions:
		if String(data.regions[id].get("name", id)) == region_name:
			region_id = id
	if region_id == "":
		return {}
	if action.begins_with("ask ") and action.ends_with(" (free)"):
		return {"verb": "ask", "who": action.trim_prefix("ask ").trim_suffix(" (free)"), "item_name": "", "region_id": region_id}
	if action.begins_with("buy ") and action.contains(" at the "):
		return {"verb": "buy", "who": action.get_slice(" at the ", 1), "item_name": action.trim_prefix("buy ").get_slice(" at the ", 0), "region_id": region_id}
	return {}


## SIM-224: the SIM-205 treasury method offer ("Your sect treasury hands out the ... Claim it at the sect treasury") or its read line.
static func _is_method_offer_line(line: String) -> bool:
	return (line.begins_with("Your sect treasury hands out the ") and line.contains("Claim it at the sect treasury")) or (line.begins_with("You hold the ") and line.contains(" manual: learn it")) or line.begins_with("Claim: ") or line.begins_with("Learn method: ")


## SIM-010: acts on one Next-steps line when a known action fits it; returns the action's name, "" when none did anything.
## SIM-289: per explore place, how many "stories you haven't met yet" days met a never-met happening and how many were dry (quiet_stretches --trace-explore).
static var fresh_explore_log: Dictionary = {}


static func _met_total(c: CharacterData) -> int:
	var n := 0
	for id: String in c.encounter_counts:
		n += 1 if int(c.encounter_counts[id]) > 0 else 0
	return n


static func _note_fresh_explore(place_name: String, met_new: bool) -> void:
	var row: Array = fresh_explore_log.get(place_name, [0, 0])
	row[0 if met_new else 1] = int(row[0 if met_new else 1]) + 1
	fresh_explore_log[place_name] = row


## SIM-263: the fresh-stories line, in its long form or the card's short form.
static func is_fresh_explore_line(line: String) -> bool:
	if line.begins_with(Guidance.FAR_EXPLORE_PREFIX) and line.ends_with(Guidance.FAR_EXPLORE_TAIL):  # SIM-274
		return true
	return line.begins_with("Explore ") and (line.ends_with(Guidance.FRESH_EXPLORE_TAIL) or line.ends_with(": new stories"))


## SIM-287: SIM-278's second goal line as {verb: "learn"|"travel", region_id, technique_id}, else {}.
## "Learn <Technique> at <Where> (N stones)." names a technique and a region (Where may be 'Place, Region (Nd)'); "Travel to <Region> (Nd): safe at your realm now."
static func parse_unlock_goal(data: GameData, line: String) -> Dictionary:
	if line.contains("Travel to ") and line.contains(": safe at your realm now"):
		var tail := line.get_slice("Travel to ", 1)
		for rid: String in data.regions:
			if tail.begins_with(Exploration.region_name(data, rid) + " ("):
				return {"verb": "travel", "region_id": rid, "technique_id": ""}
		return {}
	if line.contains("Learn ") and line.contains(" at ") and line.contains(" stones)."):
		var body := line.get_slice("Learn ", 1)
		var tech_name := body.get_slice(" at ", 0)
		var where := body.substr(tech_name.length() + 4)
		for tid: String in data.techniques:
			if data.techniques[tid].name != tech_name:
				continue
			for rid: String in data.regions:
				if where.contains(Exploration.region_name(data, rid)):
					return {"verb": "learn", "region_id": rid, "technique_id": tid}
	return {}


## SIM-327: the card line asks for an abode claim: the goal row "Goal: Claim a cave abode (...)" or `_abode_hint`'s "Claim <abode> in ...".
static func _is_abode_claim_line(gs: Node, c: CharacterData, line: String) -> bool:
	if c.abode != "":
		return false
	if line.begins_with("Goal: Claim a cave abode"):
		return true
	var pick := Guidance._abode_pick(c, gs.data)
	return pick != "" and line.begins_with("Claim " + Abodes.abode_name(gs.data, pick) + " in ")


## SIM-327: claim the abode `Guidance._abode_pick` names. Not affordable: the player is saving (counted, no futile try).
static func _try_claim_abode(gs: Node, c: CharacterData, _done: Dictionary, day: int) -> String:
	var pick := Guidance._abode_pick(c, gs.data)
	if pick == "":
		return ""
	var def: Dictionary = gs.data.abodes[pick]
	if c.item_count("spirit_stone") < int(def.get("cost", 0)):
		family_days["abode_saving"] = int(family_days.get("abode_saving", 0)) + 1
		return ""
	var rid := String(def.get("region", ""))
	if not _go_to(gs, c, rid):
		return "travel" if c.alive and gs.current_region != rid else ""
	gs.claim_abode(pick)
	if c.abode == pick:
		family_days["abode_claim_day"] = day
		return "claim_abode"
	return ""


static func _act_on_hint(gs: Node, c: CharacterData, done: Dictionary, line: String, day: int) -> String:
	trace_line = line
	var kinds := {}
	var stones_before := c.item_count("spirit_stone")
	var day_before: int = gs.get_node("/root/GameClock").total_days
	var inv_before := c.inventory.size()
	var far := parse_far_first_technique(gs.data, line)
	if not far.is_empty() and gs.current_region != String(far["region_id"]):
		# SIM-175: the goal names another region's teacher or seller: travel first, the next week's line is the local form.
		_walk_to(gs, c, String(far["region_id"]))
		return "travel" if gs.current_region == String(far["region_id"]) else ""
	if line.begins_with("Goal: Learn your first technique: buy "):
		# GUIDE-275: the goal names a manual a merchant here sells and the stones are in hand.
		var manual := cheapest_combat_manual(gs, c)
		if manual == "" or c.item_count("spirit_stone") < int(gs.data.items[manual].get("price", 0)):
			return ""
		gs.buy_item(manual)
		gs.use_item(manual)
		return "manual" if not c.techniques.is_empty() else ""
	if line.begins_with("Goal: Learn your first technique: ") and line.contains(", earn "):
		# GUIDE-275: too poor for the manual: sell what a stall pays for, else take the nearest fair fight for the stones.
		_sell_loot_here(gs, c, gs.current_region)
		if c.item_count("spirit_stone") > stones_before:
			return "sell"
		return _act_on_hint(gs, c, done, "Easy fight: earn the stones", day)
	if line == "Goal: Learn your first technique" and start_region != "" and gs.current_region != start_region:
		# GUIDE-275: away from a start whose merchant sells a combat manual: walk home to it and buy (the next week's line names the price).
		var home_manual := Guidance.first_combat_manual(c, gs.data, start_region)
		if not home_manual.is_empty() and String(home_manual["merchant"]) != "":
			if c.item_count("spirit_stone") >= int(home_manual["price"]):
				_walk_to(gs, c, start_region)
				return "travel" if gs.current_region == start_region else ""
			# Too poor for it: earn the stones where you stand (a sale, else the nearest fair fight).
			_sell_loot_here(gs, c, gs.current_region)
			if c.item_count("spirit_stone") > stones_before:
				return "sell"
			return _act_on_hint(gs, c, done, "Easy fight: earn the stones", day)
	if (line.begins_with("Prepare for the ") or line.begins_with("Before the contest:") or line.begins_with("Outer contest in ") and line.contains("your odds") and line.count(": ") > 1) and prepare_policy:  # GUIDE-358
		# SECT-053: act on the Prepare line where the player stands: wear armor (buying the best affordable one sold here), eat a buff food.
		var did := ""
		if line.contains("Wear armor") and String(c.equipment.get("armor", "")) == "":
			var armor_id := Guidance.affordable_armor(c, gs.data, gs.current_region)
			if armor_id != "" and c.item_count(armor_id) == 0:
				gs.buy_item(armor_id)
			if armor_id != "" and c.item_count(armor_id) > 0:
				gs.equip_item(armor_id)
				did = "armor"
		if (line.contains("Eat a meal") or line.contains("Buy a ")) and c.buffs.is_empty():
			var food := ""
			for item_id: Variant in c.inventory:
				if int(c.inventory[item_id]) > 0 and Sects._item_has_buff(gs.data, String(item_id)):
					food = String(item_id)
			if food == "":
				var offer := Sects.buff_food_offer(c, gs.data, gs.current_region)
				for item_id: String in gs.data.items:
					if offer.begins_with("Buy a %s at" % String(gs.data.items[item_id]["name"])) and Sects._item_has_buff(gs.data, item_id):
						gs.buy_item(item_id)
						food = item_id if c.item_count(item_id) > 0 else ""
			if food != "":
				gs.use_item(food)
				did = "meal"
		return did
	if line.begins_with("Headman Zhou has work today: "):
		# SIM-125: the same call the headman's menu makes: the deed the line names, taken at Qingshi.
		for deed: Dictionary in Deeds.available(gs.data, "headman", gs.world_flags):
			if line.contains(String(deed["name"])):
				_walk_to(gs, c, "qingshi_village")
				if gs.current_region != "qingshi_village":
					return ""
				var before_day := _day(gs)
				gs.perform_deed(String(deed["id"]))
				return "headman" if _day(gs) > before_day else ""
		return ""
	var unlock := parse_unlock_goal(gs.data, line)
	if not unlock.is_empty():
		# SIM-287: SIM-278's second goal line. "Travel to <Region>": go and explore one day. "Learn <Tech> at <Where> (N stones)": go, buy the manual if the purse covers it, learn it.
		var rid := String(unlock["region_id"])
		if gs.current_region != rid:
			_walk_to(gs, c, rid)
		if gs.current_region != rid:
			return ""
		if String(unlock["verb"]) == "learn":
			var tech_id := String(unlock["technique_id"])
			var manual: String = gs.data.techniques[tech_id].manual_item
			if c.item_count(manual) == 0 and c.item_count("spirit_stone") >= Guidance.merchant_price(c, gs.data, rid, manual):
				gs.buy_item(manual)
			if c.item_count(manual) > 0:
				gs.learn_technique(tech_id)
			return "learn_goal" if c.techniques.has(tech_id) else ("travel" if gs.get_node("/root/GameClock").total_days > day_before else "")
		for place: Dictionary in gs.data.regions[rid].get("places", []):
			if String(place.get("type", "")) == "explore":
				gs.explore(place.get("explore_tags", []) as Array, String(place.get("look", "")))
				if gs.pending_encounter != "":
					gs.choose_encounter(encounter_choice(c, gs.data, gs.data.encounters[gs.pending_encounter], gs.world_flags, gs.npcs))
				break
		return "travel_goal" if gs.get_node("/root/GameClock").total_days > day_before else ""
	if is_fresh_explore_line(line):
		# SIM-263: "Explore <Place>: ..." or "Explore <Region>'s <Place> (Nd): ..."; travel first, then one explore day.
		for rid: String in gs.data.regions:
			for place: Dictionary in gs.data.regions[rid].get("places", []):
				if String(place.get("type", "")) == "explore" and line.contains(String(place.get("display_name", "\u0001"))):
					if rid != gs.current_region:
						_walk_to(gs, c, rid)
					if gs.current_region != rid:
						return ""
					var met_before := _met_total(c)
					gs.explore(place.get("explore_tags", []) as Array, String(place.get("look", "")))
					if gs.pending_encounter != "":  # SIM-271: resolve the choice card (it was left pending, so no met_ flag was ever set)
						gs.choose_encounter(encounter_choice(c, gs.data, gs.data.encounters[gs.pending_encounter], gs.world_flags, gs.npcs))
					_note_fresh_explore("%s (%s)" % [String(place.get("display_name", "")), Calendar.season_of(gs.get_node("/root/GameClock").total_days)], _met_total(c) > met_before)  # SIM-289
					return "explore_fresh" if gs.get_node("/root/GameClock").total_days > day_before else ""
		return ""
	if c.abode != "" and line.begins_with("Cultivate in seclusion at "):
		# SIM-327: a week of seclusion at the abode (walk there first).
		var abode_rid := String(gs.data.abodes[c.abode].get("region", ""))
		if not _go_to(gs, c, abode_rid):
			return "travel" if c.alive and gs.current_region != abode_rid else ""
		var before_days: int = gs.get_node("/root/GameClock").total_days
		gs.cultivate_in_seclusion(7)
		family_days["abode_seclusion_days"] = int(family_days.get("abode_seclusion_days", 0)) + gs.get_node("/root/GameClock").total_days - before_days
		return "meditate_goal" if gs.get_node("/root/GameClock").total_days > before_days else ""
	if _is_abode_claim_line(gs, c, line):
		# SIM-327: the goal row or the card's claim line names the abode; walk there and claim it once the stones are in hand.
		return _try_claim_abode(gs, c, done, day)
	if line.begins_with("Goal: Explore the wilds as a rogue:"):
		# SIM-125: travel to the first named explore place's region and explore once.
		for rid: String in gs.data.regions:
			for place: Dictionary in gs.data.regions[rid].get("places", []):
				if String(place.get("type", "")) == "explore" and line.contains(String(place.get("display_name", ""))):
					_walk_to(gs, c, rid)
					if gs.current_region != rid:
						return ""
					var enc_before := LifeStats.get_stat(c, "encounters")
					gs.explore(place.get("explore_tags", []) as Array, String(place.get("look", "")))
					return "explore_goal" if LifeStats.get_stat(c, "encounters") > enc_before else ""
		return ""
	if (line.begins_with("You are ready to break through") or (line.begins_with("Goal: Reach ") and line.contains(": attempt the breakthrough"))) and Cultivation.can_attempt_breakthrough(c, gs.data):  # SIM-274: the goal line says the same
		# GUIDE-275: the line says to attempt it; a player does (pills first, as the breakthrough window's Take button does).
		for pill_id in Guidance.breakthrough_item_ids(c, gs.data):
			gs.use_item(pill_id)
		if trace_first_win:  # SIM-099: the odds behind a slow first stage
			print("  breakthrough attempt: chance %.2f %s, failures so far %d" % [Cultivation.breakthrough_chance(c, gs.data), str(Cultivation.chance_breakdown(c, gs.data)), c.breakthrough_failures])
		gs.attempt_breakthrough()
		return "breakthrough"
	if line.contains("Elder Mo") and (line.begins_with("Ask ") or line.begins_with("Goal: Talk") or line.contains("teaches a breathing")) or line == "Goal: Learn your first technique":
		_walk_to(gs, c, "qingshi_village")
		if gs.current_region != "qingshi_village":
			return ""
		var before := c.techniques.size()
		var flag_before: bool = gs.world_flags.get(Guidance.ELDER_MO_FLAG, false)
		_talk_to_elder_mo(gs, "teach me how to cultivate")
		var changed: bool = c.techniques.size() != before or bool(gs.world_flags.get(Guidance.ELDER_MO_FLAG, false)) != flag_before
		return "talk" if changed else ""
	if line.contains("Learn your first technique: ask "):
		# GUIDE-286: the goal names the local teacher; open their dialogue and take the teaching choice.
		var who := line.get_slice("ask ", 1).get_slice(" (free)", 0)
		for id: String in gs.data.npcs:
			if String(gs.data.npcs[id].get("name", "")) == who and String(gs.data.npcs[id].get("region", "")) == gs.current_region:
				var known := c.techniques.size()
				_talk_to_elder_mo(gs, "teach", id)
				return "talk" if c.techniques.size() != known else ""
	if line.begins_with("Make a friend: lend ") or line.begins_with("Become friends: lend "):
		# SIM-021: the line names the villager; lend them a hand (1 day) once the weekly cooldown allows.
		for id: String in gs.data.npcs:
			var npc: CharacterData = gs.npcs.get(id)
			if npc != null and _lend_names(line, npc.name):
				var favor_before := int(gs.npc_favor.get(id, 0))
				gs.lend_a_hand(id)
				return "lend" if int(gs.npc_favor.get(id, 0)) > favor_before else ""
		return ""
	if line.begins_with("Become friends: give ") and line.contains(" they like (favor "):
		# SIM-033: "give <Name> the <Item> they like": the villager is here, the item held; give it.
		for id: String in gs.data.npcs:
			var npc: CharacterData = gs.npcs.get(id)
			if npc == null or not line.begins_with("Become friends: give %s the " % npc.name):
				continue
			for item_id: String in c.inventory:
				if line.contains("the %s they like" % String(gs.data.items[item_id].get("name", item_id))):
					var favor_before := int(gs.npc_favor.get(id, 0))
					if String(gs.data.npcs[id].get("region", "")) == gs.current_region:
						gs.give_gift(id, item_id)
					return "gift" if int(gs.npc_favor.get(id, 0)) > favor_before else ""
		return ""
	if line.begins_with("Become friends: buy ") and line.contains(", who likes it (favor "):
		# SIM-126: buy the named liked item here, then give it to the villager in the same step.
		for id: String in gs.data.npcs:
			var npc: CharacterData = gs.npcs.get(id)
			if npc == null or not line.contains(" for %s, who likes it" % npc.name):
				continue
			for item_id: String in gs.data.items:
				if not line.begins_with("Become friends: buy %s at " % String(gs.data.items[item_id].get("name", item_id))):
					continue
				var favor_before := int(gs.npc_favor.get(id, 0))
				if c.item_count(item_id) < 1:
					gs.buy_item(item_id)
				if c.item_count(item_id) >= 1 and String(gs.data.npcs[id].get("region", "")) == gs.current_region:
					gs.give_gift(id, item_id)
				return "buy_gift" if int(gs.npc_favor.get(id, 0)) > favor_before else ""
		return ""
	if line.begins_with("Grow closer: ") and (line.contains("'s birthday in ") or line.contains("'s birthday is today")):
		# FOLK-040: buy the liked item when it is on sale here, walk to the villager and give it on the day.
		for id: String in gs.data.npcs:
			var npc: CharacterData = gs.npcs.get(id)
			if npc == null or not line.begins_with("Grow closer: %s's birthday" % npc.name):
				continue
			var liked := ""
			for item_id: String in gs.data.items:
				if Family.gift_taste(gs.data, id, item_id) == 1 and Family.gift_value(gs.data, item_id) > 0 and line.contains(String(gs.data.items[item_id].get("name", item_id))):
					liked = item_id
					break
			if liked == "":
				return ""
			if c.item_count(liked) < 1:
				var before_stones := c.item_count("spirit_stone")
				gs.buy_item(liked)
				return "buy_gift" if c.item_count("spirit_stone") < before_stones else ""
			var to_b := Folk.days_to_birthday(npc, gs.data, day)
			if to_b >= 0 and to_b <= 14:
				var home := Npcs.region_of(npc, gs.data)
				if gs.current_region != home:
					_walk_to(gs, c, home)
				# FOLK-042: the line shows 14 days ahead, so the player waits beside the friend for the day (the weekly step used to miss it).
				var wait: int = Folk.days_to_birthday(npc, gs.data, gs.get_node("/root/GameClock").total_days)
				if gs.current_region == home and wait > 0 and wait <= 14 and c.alive:
					gs.cultivate(wait, gs.hint_density())
				if gs.current_region == home and Folk.days_to_birthday(npc, gs.data, gs.get_node("/root/GameClock").total_days) == 0:
					var favor_before := int(gs.npc_favor.get(id, 0))
					gs.give_gift(id, liked)
					return "birthday_gift" if int(gs.npc_favor.get(id, 0)) > favor_before else ""
			return ""
		return ""
	if line.begins_with("You could try for a child with "):
		for sid: String in c.spouses:
			var spouse: CharacterData = gs.npcs.get(sid)
			if spouse == null or not line.contains("with " + spouse.name):
				continue
			var shome := Npcs.region_of(spouse, gs.data)
			if shome != "" and gs.current_region != shome:
				_walk_to(gs, c, shome)
			if gs.current_region != shome or not c.alive:
				return ""
			gs.try_for_child(sid)
			return "child_try"
		return ""
	if line.begins_with("Get to know "):
		# SIM-313: chat with the named candidate (and lend a hand), walking only when they are a short trip away.
		for id: String in gs.npcs:
			var npc: CharacterData = gs.npcs[id]
			if not line.begins_with("Get to know %s" % npc.name):
				continue
			var home := Npcs.region_of(npc, gs.data)
			if home != "" and gs.current_region != home:
				if Guidance.route_days(c, gs.data, gs.current_region, home) > 3:
					return ""
				_walk_to(gs, c, home)
			if gs.current_region != home or not c.alive:
				return ""
			var favor_before := int(gs.npc_favor.get(id, 0))
			gs.chat(id)
			if c.alive:
				gs.lend_a_hand(id)
			return "get_to_know" if int(gs.npc_favor.get(id, 0)) > favor_before else ""
		return ""
	if line.begins_with("Court ") or line.begins_with("Propose to "):
		# SIM-307: walk to the named person (the line names a region when they are away), then court or propose.
		for id: String in gs.npc_favor:
			var npc: CharacterData = gs.npcs.get(id)
			if npc == null or not (line.begins_with("Court %s" % npc.name) or line.begins_with("Propose to %s" % npc.name)):
				continue
			var home := Npcs.region_of(npc, gs.data)
			if home != "" and gs.current_region != home:
				_walk_to(gs, c, home)
			if gs.current_region != home or not c.alive:
				return ""
			if line.begins_with("Propose to "):
				for rank: String in Family.ranks(gs.data, c.gender):
					if Family.check_proposal(c, npc, int(gs.npc_favor.get(id, 0)), rank, gs.data, gs.npcs) == "":
						gs.propose(id, rank)
						return "propose" if not c.spouses.is_empty() else ""
				return ""
			var favor_before := int(gs.npc_favor.get(id, 0))
			gs.court(id)
			return "court" if int(gs.npc_favor.get(id, 0)) > favor_before else ""
		return ""
	if line.begins_with("Grow closer: share tea at "):
		# FOLK-037: the line names the villager; call on them for tea.
		for id: String in gs.data.npcs:
			var npc: CharacterData = gs.npcs.get(id)
			if npc != null and line.begins_with("Grow closer: share tea at %s's" % npc.name):
				var favor_before := int(gs.npc_favor.get(id, 0))
				gs.call_on(id)
				return "tea" if int(gs.npc_favor.get(id, 0)) > favor_before else ""
		return ""
	var home_parts := home_call_parts(line)
	if not home_parts.is_empty():
		# SIM-040: walk home, do the errands the Qingshi lines name (congratulate, season task), then walk back to the hall.
		# SIM-140: the short "Home (Nd): ..." form too, a hunt reason ("hunt N <beast>") works the open hunt task, and a rogue returns to where it set out.
		var hall_home: String = gs.current_region if c.is_rogue() else Sects.home_region(gs.data, String(c.sect["id"]))
		var hunt_reason := home_hunt_reason(home_parts)
		if gs.get_node("/root/GameClock").total_days < home_call_cooldown and gs.current_region != SeasonTasks.REGION:
			return ""
		_walk_to(gs, c, SeasonTasks.REGION)
		if gs.current_region != SeasonTasks.REGION:
			return ""
		home_trips["first"] = int(home_trips["first"]) if int(home_trips["first"]) >= 0 else day
		home_trips["count"] = int(home_trips["count"]) + 1
		var here_day: int = gs.get_node("/root/GameClock").total_days
		# GUIDE-320: stay in 7-day blocks (at most 28 days) while a Season task / Congratulate line is in the top 5.
		var stayed := 0
		while c.alive and stayed <= 28:
			here_day = gs.get_node("/root/GameClock").total_days
			var errand_line := ""
			for errand: String in _next_steps(gs, c, here_day).slice(0, 5):
				if errand.begins_with("Congratulate ") or errand.begins_with("Season task") or errand.begins_with("Season task for Qingshi"):
					errand_line = errand
					break
			var errand_res := "" if errand_line == "" else _act_on_hint(gs, c, done, errand_line, here_day)
			if errand_res == "" and not hunt_reason.is_empty() and stayed == 0:
				errand_res = _home_hunt(gs, c, hunt_reason)
			if errand_res == "" and stayed == 0:
				errand_res = _home_invite(gs, home_parts)  # SIM-287: "<Name> invited you to visit": chat with them at Qingshi
			if record_weeks:  # SIM-065: what the home trip did at Qingshi
				print("  home_call day %d in %s: errand '%s' -> '%s'" % [here_day, gs.current_region, errand_line.substr(0, 70), errand_res])
			if errand_res == "":
				if stayed == 0:
					home_call_cooldown = here_day + 45  # SIM-065: the trip did nothing; do not repeat it for 45 days
				break
			stayed += 7
		if c.alive and hall_home != "" and gs.current_region != hall_home:
			_walk_to(gs, c, hall_home)
		return "home_call"
	if line.begins_with("Goal: ") and line.contains(" in about ") and line.contains(" at ") and c.alive:
		# GUIDE-303: the stage goal (GUIDE-301) names a place: go there, meditate in 7-day blocks until the stage changes
		# or 30 days pass, then walk back to the sect hall.
		var goal_home: String = gs.current_region
		var goal_region := _goal_region(gs.data, line)
		if goal_region == "":
			return ""
		if goal_region != gs.current_region:
			_walk_to(gs, c, goal_region)
			if gs.current_region != goal_region:
				return ""
		var stage_before := c.stage
		var realm_before := c.realm_index
		var spent := 0
		while spent < 30 and c.alive and c.stage == stage_before and c.realm_index == realm_before:
			gs.cultivate(7, gs.hint_density())
			spent += 7
		var hall_back := Sects.home_region(gs.data, String(c.sect["id"])) if not c.is_rogue() else goal_home
		if c.alive and hall_back != "" and gs.current_region != hall_back:
			_walk_to(gs, c, hall_back)
		return "stage_goal"
	if line.begins_with("Season task") or line.begins_with("Season task for Qingshi"):
		# GUIDE-296: the line names an open catch/gather task a Qingshi place serves; work at it for the week.
		for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
			# GUIDE-300's hunt line drops the text's final "." (catch/gather lines keep it): match without it.
			if (line.begins_with("Season task: %s" % String(t["text"]).trim_suffix(".")) or line.begins_with("Season task for Qingshi: %s" % String(t["text"]).trim_suffix("."))) and _season_task_left(gs, c, t) > 0:
				_season_tries = 0
				if String(t["kind"]) == "hunt":
					# SIM-043: GUIDE-300's hunt line (shown at >= 40 in 100 or "too strong"): go to the foe's region, fight, walk back to the hall.
					if line.contains("too strong for now"):
						return ""
					var hunt_home: String = gs.current_region
					var hunts_before := int(season_task_log["hunts"])
					_season_hunt(gs, c, t)
					if int(season_task_log["hunts"]) == hunts_before:
						return ""
					_trace_hunt(gs, c, t, day)
					var hunt_back := Sects.home_region(gs.data, String(c.sect["id"])) if not c.is_rogue() else hunt_home
					if c.alive and hunt_back != "" and gs.current_region != hunt_back:
						_walk_to(gs, c, hunt_back)
					return "season_hunt"
				_season_gather(gs, c, t)
				return "season_task"
		return ""
	if line.begins_with("Season (Qingshi): ") or line.begins_with("Season: "):
		# SIM-258: the compact away form ("Season (Qingshi): Land an Ice Perch 0/1", GUIDE-308) was matched by no branch, so
		# the policy ignored a catch/gather task whenever it stood outside Qingshi. Work the matching open task as the long form does.
		var compact_rest := line.substr(line.find(": ") + 2)
		for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
			if String(t["kind"]) != "hunt" and compact_rest.begins_with(String(t["text"]).trim_suffix(".")) and _season_task_left(gs, c, t) > 0:
				_season_tries = 0
				_season_gather(gs, c, t)
				return "season_task"
	var far_head := far_season_task_head(line)
	if far_head != "":
		# SIM-138: the short far-task form; work the matching open task as the long form does.
		for t: Dictionary in SeasonTasks.tasks_for(gs.data, day):
			if far_task_matches(String(t["text"]), far_head) and String(t["kind"]) != "hunt" and _season_task_left(gs, c, t) > 0:
				_season_tries = 0
				_season_gather(gs, c, t)
				return "season_task"
	if line.begins_with("Congratulate "):
		# GUIDE-294: the line names the friend in this region; congratulate them.
		for id: String in gs.data.npcs:
			var npc: CharacterData = gs.npcs.get(id)
			if npc != null and (line == "Congratulate %s" % npc.name or line.begins_with("Congratulate %s on " % npc.name)) and gs.can_congratulate(id):  # SIM-058: the short card line has no " on ..."
				gs.congratulate(id)
				if friend_tally["first_congrat"] < 0:
					friend_tally["first_congrat"] = day
				return "congratulate"
		return ""
	if line.begins_with("Write to ") and line.contains(": congratulations"):
		# FOLK-059: congratulate a friend in another region by letter.
		for id: String in gs.data.npcs:
			var npc: CharacterData = gs.npcs.get(id)
			if npc != null and line.begins_with("Write to %s: congratulations" % npc.name) and gs.can_congratulate(id):
				gs.send_congratulations(id)
				if friend_tally["first_congrat"] < 0:
					friend_tally["first_congrat"] = day
				return "congratulate"
		return ""
	if line.contains(" could join the "):
		# SIM-336: send the child to the sect the line names.
		var pick := Guidance._child_sect_pick(c, gs.data, gs.npcs)
		if not pick.is_empty() and line == String(pick["line"]):
			gs.send_child_to_sect((pick["child"] as CharacterData).id, String(pick["sect_id"]))
			if not (pick["child"] as CharacterData).is_rogue():
				if not family_days.has("child_sect_day"):
					family_days["child_sect_day"] = gs.get_node("/root/GameClock").total_days
				family_days["child_sect"] = int(family_days.get("child_sect", 0)) + 1
				return "send_child_sect"
		return ""
	if line.begins_with("Teach ") or line.contains(" is old enough to train: set them to "):
		# SIM-325: train or teach the child the line names (walk to them to teach).
		for cid: String in Children.kin_ids(c, gs.npcs):  # SIM-352: grandchildren too
			var child: CharacterData = gs.npcs.get(cid)
			if child == null or not (line.begins_with(child.name) or line.contains(" " + child.name)):
				continue
			if line.begins_with("Teach "):
				var chome := Npcs.region_of(child, gs.data)
				if chome != "" and gs.current_region != chome:
					_walk_to(gs, c, chome)
				if gs.current_region != chome or not c.alive:
					return ""
				for tech_id: String in c.techniques:
					if Training.check_teach(c, child, tech_id, gs.data, gs.npcs) == "":
						gs.teach_technique(cid, tech_id)
						family_days["child_taught"] = int(family_days.get("child_taught", 0)) + 1
						return "teach_child"
				return ""
			for aid in Training.assignments(gs.data):
				if line.contains("set them to %s (" % Training.assignment_name(gs.data, aid)):
					gs.assign_training(cid, aid)
					family_days["child_trained"] = int(family_days.get("child_trained", 0)) + 1
					return "train_child" if Training.current(child) == aid else ""
		return ""
	if line.begins_with("Cultivate with "):
		# SIM-314: walk to the spouse's region if needed, then cultivate together for the month.
		for id: String in c.spouses:  # SIM-318: a spouse may be a generated person who is not in data.npcs
			var spouse: CharacterData = gs.npcs.get(id)
			if spouse != null and (line.begins_with("Cultivate with %s at " % spouse.name) or line == "Cultivate with %s" % spouse.name or line == "Cultivate with %s, try for a child" % spouse.name) and c.spouses.has(id):
				var home := Npcs.region_of(spouse, gs.data)
				if home != "" and home != gs.current_region:
					_walk_to(gs, c, home)  # SIM-337: a spouse two roads away (Azure Peak to Qingshi) needs the whole route, not one hop
				var before := c.qi + c.stage * 1000000.0
				gs.dual_cultivate(id, Calendar.DAYS_PER_MONTH, gs.hint_density())
				if c.qi + c.stage * 1000000.0 == before:
					return ""
				family_days["dual_days"] = int(family_days.get("dual_days", 0)) + Calendar.DAYS_PER_MONTH
				# SIM-323: the same line offers a child; take it when none was tried in the last 60 days.
				var today: int = gs.get_node("/root/GameClock").total_days
				if line.contains("try for a child") and c.alive and today - int(done.get("last_child_try_day", -999)) >= 60:
					done["last_child_try_day"] = today
					gs.try_for_child(id)
				return "dual_cultivate"
		return ""
	if line.begins_with("Meditate beside ") or line.begins_with("Sit with "):
		# GUIDE-294: take the "Meditate with <friend>" option the line names. SIM-127: the short card form is "Sit with <name>".
		for id: String in gs.data.npcs:
			var npc: CharacterData = gs.npcs.get(id)
			if npc != null and (line.begins_with("Meditate beside %s at " % npc.name) or line == "Sit with %s" % npc.name) \
					and Folk.meditation_block(c, gs.data, npc, int(gs.npc_favor.get(id, 0)), gs.world_flags, gs.current_region, day) == "":
				gs.meditate_with_friend(id, gs.hint_density())
				friend_tally["meds"] = int(friend_tally["meds"]) + 1
				return "friend_meditate"
		return ""
	if line.begins_with("Use your"):
		_use_qi_items(gs, c)
		return "use_item" if c.inventory.size() != inv_before or c.item_count("spirit_stone") != stones_before else ""
	if line.begins_with("Buy ") and line.contains("spare stones"):
		var okq := _buy_qi_here(gs, c)
		return "buy_qi" if okq else ""
	if line.begins_with("Rest with ") and line.contains("a sworn friend tends") and not c.injuries.is_empty():
		# FOLK-044: walk to the named friend's region; arriving runs the tend.
		for id: String in gs.data.npcs:
			var npc: CharacterData = gs.npcs.get(id)
			if npc != null and line.begins_with("Rest with %s in " % npc.name):
				var home := Npcs.region_of(npc, gs.data)
				if home != "" and home != gs.current_region:
					var hurt := c.injuries.duplicate()
					gs.travel(home)
					return "sworn_tend" if c.injuries != hurt else ""
		return ""
	if line.begins_with("Earn ") and line.contains("stones for the clinic") and not c.injuries.is_empty():
		# SIM-109: do the named earner (fish / errands / gather) until the clinic is affordable, then treat.
		var earned := ""
		var low := line.to_lower()
		if low.contains("fish"):
			earned = _act_on_hint(gs, c, done, "Goal: Catch a fish", day)
		elif low.contains("errand") or low.contains("chore"):
			for chore in CHORES:
				if not done.has(chore):
					done[chore] = true
					gs.perform_deed(chore)
					earned = "chore"
		else:
			for n: Dictionary in gs.forage_here():
				if gs.pick_forage(int(n["slot"])):
					earned = "forage"
			if earned != "":
				_sell_loot_here(gs, c, gs.current_region)
		if c.alive and not c.injuries.is_empty():
			var cure := {"healed": 0}
			_heal_before_fighting(gs, c, cure)
			if int(cure["healed"]) == 0:
				_heal_far(gs, c)
		return earned
	if line.begins_with("Treat your injuries") and not c.injuries.is_empty():
		var log := {"healed": 0}
		_heal_before_fighting(gs, c, log)
		if int(log["healed"]) > 0:
			return "heal"
		# SIM-089: no healer here: walk to a clinic one route away the stones cover (QA-165), treat, walk back.
		var hurt_before := c.injuries.size()
		var stones_far := c.item_count("spirit_stone")
		_heal_far(gs, c)
		if c.injuries.size() < hurt_before:
			return "heal_far"
		if c.item_count("spirit_stone") < stones_far:
			return "heal_far"
		# SIM-253: the hint reaches the policy cut short, so the 'Or rest' tail (SIM-098) is read from the heal source: a clinic the purse cannot pay leaves the free cure.
		var can_rest := line.contains("rest or meditate") or Guidance.heal_source(c, gs.data, gs.current_region, gs.world_flags).contains(" (you have ")
		if not c.injuries.is_empty() and not can_rest:
			return ""  # SIM-094: the cure is out of reach (stones short): do the next line instead of idling a week on it
		# GUIDE-275: no healer in reach and the line says to rest: meditate through it (the days heal it as they pass).
		if can_rest and c.alive:
			gs.cultivate(mini(7, Injuries.days_to_heal(c)), gs.hint_density())
			return "rest"
		return ""
	if line.contains("paid work") or line.begins_with("Headman Zhou"):
		var got := false
		for chore in CHORES:
			if not done.has(chore):
				done[chore] = true
				gs.perform_deed(chore)
				got = true
		return "chore" if got else ""
	if line.begins_with("Your sect duty") and (line.contains("covers it.") or line.contains("pays part of it.")) and not c.is_rogue():
		# SECT-047: take the covering mission the duty line names.
		for id: String in Sects.available_missions(c, gs.data, gs.world_flags):
			if line.contains("%s (" % String(gs.data.sect_missions[id]["name"])) and Sects.check_mission(c, gs.data, id, gs.world_flags) == "":
				_take_one_mission(gs, c, done, kinds, [] as Array[Dictionary], id, day)
				return "mission"
		return ""
	if line.begins_with("Your sect duty") and not c.is_rogue():
		# SIM-291: no covering mission is named (stipend or steward-chore variant): take the best sane mission anyway.
		var duty_pick := Guidance.best_mission(c, gs.data, gs.world_flags)
		if duty_pick != "" and _mission_is_sane(gs, c, duty_pick, done, day):
			_take_one_mission(gs, c, done, kinds, [] as Array[Dictionary], duty_pick, day)
			return "mission"
		return ""
	if line.begins_with("Easy fight") or line.contains("Fights you can win"):
		var fair := Guidance.fair_fights(c, gs.data, gs.world_flags, day, gs.current_region, gs.npcs, gs.npc_favor)
		_take_listed_deed(gs, c, done, fair, kinds, day)
		# SIM-016: start where the line says (GUIDE-269): the bounty board or the mission board.
		var start := easy_fight_start(line)
		if kinds.is_empty() and start == "bounty":
			_take_listed_bounty(gs, c, done, fair, kinds)
		elif kinds.is_empty() and start == "mission" and not c.is_rogue():
			var pick := Guidance.best_mission(c, gs.data, gs.world_flags)
			if pick != "" and _mission_is_sane(gs, c, pick, done, day):
				_take_one_mission(gs, c, done, kinds, [] as Array[Dictionary], pick, day)
		# SIM-018: a chore listed "N days away" (N <= 3): travel there, do it, come home.
		if kinds.is_empty() and _take_far_deed(gs, c, done, fair, kinds, day):
			return "fight"
		if not kinds.is_empty():
			return "fight"
		var won: int = LifeStats.get_stat(c, "fights_won")
		_explore(gs)
		return "fight" if LifeStats.get_stat(c, "fights_won") > won else ""
	if line.contains("would spar with you") or (line.begins_with("Spar with ") and training_spar_name(line) == ""):
		var spar_before := int(spar_log["bouts"])
		var was := spar_hint
		spar_hint = true
		_follow_spar_hint(gs, c, day)
		spar_hint = was
		return "spar" if int(spar_log["bouts"]) > spar_before else ""
	# GUIDE-289: a new disciple walks to the hall and reports (the welcome items count as something new).
	if (line.begins_with("Report at the") or line.begins_with("Goal: Report at the")) and not c.is_rogue():
		var hall_region := Sects.home_region(gs.data, String(c.sect["id"]))
		if hall_region != "":
			_walk_to(gs, c, hall_region)
			if gs.current_region == hall_region and Sects.needs_report(c):
				gs.report_to_sect()
		return "sect_report" if not Sects.needs_report(c) else ""
	# GUIDE-272: before the generic mission branch (the line says "your sect's own missions").
	if line.begins_with("Your sect's home") and not c.is_rogue():
		var home := Sects.home_region(gs.data, String(c.sect["id"]))
		if home != "":
			_walk_to(gs, c, home)
		return "sect_home" if home != "" and gs.get_node("/root/GameClock").total_days != day_before else ""
	# SIM-135: the contest-training lines (SIM-133) and an open secret realm's next floor.
	if not c.is_rogue() and training_mission_name(line) != "":
		var want := training_mission_name(line)
		for id: String in Sects.available_missions(c, gs.data, gs.world_flags):
			var mname := String(gs.data.sect_missions[id]["name"])
			if (mname == want or mname.begins_with(want)) and Sects.check_mission(c, gs.data, id, gs.world_flags) == "":
				_take_one_mission(gs, c, done, kinds, [] as Array[Dictionary], id, day)
				return "mission"
		return ""
	if training_spar_name(line) != "":
		var spar_name := training_spar_name(line)
		for npc_id: String in gs.npcs:
			var partner: CharacterData = gs.npcs[npc_id]
			if partner.name == spar_name and gs.check_spar(npc_id) == "":
				var odds_before := _contest_odds(gs, c, day) if trace_spar else 0.0
				var favor_before := int(gs.npc_favor.get(npc_id, 0))
				gs.spar_with(npc_id)
				spar_log["bouts"] += 1
				if trace_spar:
					trace_spar_rows.append({"day": day, "partner": spar_name, "before": odds_before, "after": _contest_odds(gs, c, day), "favor": int(gs.npc_favor.get(npc_id, 0)) - favor_before})
				return "spar"
		return ""
	var train_at := training_meditate_target(line)
	if not train_at.is_empty():
		var train_region := ""
		if String(train_at["region"]) == "":
			train_region = gs.current_region
		else:
			for rid: String in gs.data.regions:
				if String(gs.data.regions[rid].get("name", "")).begins_with(String(train_at["region"])):
					train_region = rid
					break
		if train_region == "":
			return ""
		_walk_to(gs, c, train_region)
		if gs.current_region != train_region or not c.alive:
			return ""
		gs.cultivate(7, gs.hint_density())
		return "train"
	var floor_realm := floor_line_realm(line, gs.data)
	if floor_realm != "" and day - int(done.get("last_delve_day", -999)) >= 7:
		var floor_def := SecretRealms.realm(gs.data, floor_realm)
		var floor_target := String(floor_def.get("region", ""))
		var floor_next := SecretRealms.next_floor(c, floor_def, day)
		var floor_walk := 0 if floor_target == gs.current_region else Guidance.route_days(c, gs.data, gs.current_region, floor_target)
		if floor_walk >= 0 and not floor_next.is_empty() and c.item_count("spirit_stone") >= SecretRealms.entry_cost(c, floor_def, day) and floor_walk + int(floor_next.get("days", 0)) < SecretRealms.days_until_close(floor_def, day):
			var floors_before := SecretRealms.floors_cleared(c, floor_def, day)
			var home_region: String = gs.current_region
			if _go_to(gs, c, floor_target):
				gs.enter_secret_realm(floor_realm)
				done["last_delve_day"] = day
				if c.alive and gs.current_region != home_region:
					_go_to(gs, c, home_region)
				return "delve" if SecretRealms.floors_cleared(c, floor_def, _day(gs)) != floors_before or gs.get_node("/root/GameClock").total_days != day_before else ""
		return ""
	if (line.contains("mission") or line.begins_with("Goal: Rank ") or (line.begins_with("Rank ") and line.contains(" pays "))) and not c.is_rogue():  # SIM-227  # SIM-178: the rank goal is a mission line (it ends "of missions", cut short on the card)
		var best := Guidance.best_mission(c, gs.data, gs.world_flags)
		if line.begins_with("Goal: Finish a mission for"):
			# SIM-248: only a tier mission (min_rank >= 1) finishes this goal; rank-0 missions kept seed 4 grinding 500 days without ever counting.
			best = ""
			for id: String in Sects.available_missions(c, gs.data, gs.world_flags):
				if int(gs.data.sect_missions[id].get("min_rank", 0)) >= 1 and Sects.check_mission(c, gs.data, id, gs.world_flags) == "":
					best = id
					break
			# SIM-255: a note naming a delivery's items ('...needs 6 Marsh Cress') is acted on: gather or buy them, then take it.
			if best == "":
				best = _gather_for_tier_delivery(gs, c, done)
		if best != "" and _mission_is_sane(gs, c, best, done, day):
			var fair2: Array[Dictionary] = []
			_take_one_mission(gs, c, done, kinds, fair2, best, day)
			return "mission"
		return ""
	if line.begins_with("Sell your"):
		_sell_loot_here(gs, c, gs.current_region)
		return "sell" if c.item_count("spirit_stone") > stones_before else ""
	if (line.begins_with("Buy the ") or line.contains(", or buy the ")) and not Techniques.knows_kind(c, gs.data, "combat"):
		# GUIDE-324: a player who can pay buys the manual sold here and studies it; otherwise courts the teacher below.
		var manual_id := cheapest_combat_manual(gs, c)
		if manual_id != "" and c.item_count("spirit_stone") >= int(gs.data.items[manual_id].get("price", 0)):
			gs.buy_item(manual_id)
			if c.item_count(manual_id) > 0:
				gs.use_item(manual_id)
			if Techniques.knows_kind(c, gs.data, "combat"):
				return "manual"
	if line.begins_with("Goal: Learn a fighting style") and not Techniques.knows_kind(c, gs.data, "combat") and _buy_style_manual(gs, c):
		return "manual"  # SIM-333
	if line.contains("can teach you") or line.begins_with("Goal: Learn a fighting style"):
		# SIM-011: a player who reads the hint walks to the teacher, runs his favor errand, gifts, and asks for the lesson.
		var favor_before: Dictionary = gs.npc_favor.duplicate()
		_visit_style_teacher(gs, c, HINT_TEACHER_REACH_DAYS, true)
		if Techniques.knows_kind(c, gs.data, "combat") or gs.npc_favor != favor_before or gs.get_node("/root/GameClock").total_days != day_before:
			return "teacher"
	if line.begins_with("Goal: Catch a fish"):
		# SIM-014: the village jetty, with the table and days its own menu passes.
		_walk_to(gs, c, "qingshi_village")
		if gs.current_region != "qingshi_village":
			return ""
		var caught_before := c.catch_log.size()
		for p: Dictionary in gs.data.regions["qingshi_village"].get("places", []):
			if String(p.get("type", "")) == "fishing":
				gs.fish(p.get("catch_table", []), int(p.get("gather_days", 2)), String(p.get("display_name", "")))
				break
		return "fish" if c.catch_log.size() != caught_before or gs.get_node("/root/GameClock").total_days != day_before else ""
	if line.begins_with("Armor keeps you standing") or line.begins_with("Your defence is thin") or line.begins_with("Goal: Learn a body art") or line.begins_with("Goal: Claim Manual") or (line.begins_with("Goal: Buy ") and line.contains(" here (")):  # SIM-078: the Goal row names the source
		# SIM-014: sell the loot the line names here, then buy and equip the armor as the defence follow-up does.
		_sell_loot_here(gs, c, gs.current_region)
		var armor_before: String = String(c.equipment.get("armor", ""))
		_follow_defence_hint(gs, c)
		if String(c.equipment.get("armor", "")) == armor_before:
			_buy_armor_trip(gs, c)
		if line.contains("from your sect treasury") or line.begins_with("Goal: Claim Manual"):  # SIM-078: the thin-defence line leads with the treasury claim; take it too
			var body_claim := Guidance._body_manual_treasury(c, gs.data)
			if not body_claim.is_empty():
				gs.buy_with_contribution(String(body_claim["item_id"]))
				gs.use_item(String(body_claim["item_id"]))
				if Techniques.knows_kind(c, gs.data, "body"):
					return "treasury"
		return "armor" if String(c.equipment.get("armor", "")) != armor_before else ""
	if line.begins_with("Your Creation Artifact "):
		# SIM-295: "holds N life ... Recharge it for N spirit stones" / "is empty": recharge when the purse covers it, else sell loot here and try again.
		if c.artifact_lives < 0:
			return ""
		if CreationArtifact.check_recharge(c, gs.data) == "" and c.item_count("spirit_stone") < CreationArtifact.recharge_cost(c, gs.data):
			_sell_loot_here(gs, c, gs.current_region)
		if CreationArtifact.check_recharge(c, gs.data) == "" and c.item_count("spirit_stone") >= CreationArtifact.recharge_cost(c, gs.data):
			gs.recharge_artifact()
			done["recharges"] = int(done.get("recharges", 0)) + 1
			return "recharge"
		return ""
	if (line.contains(" task here: ") or line.contains(" tasks ") and line.contains("/")) and not line.begins_with("Goal: "):
		# SIM-295: "<Season> task here: ..." / "<Season> tasks N/N: ...": the player works the open season tasks the elder's board names (travel, fish, hunt, sell to the buyer), then walks home.
		season_why_hint_trips += 1
		_season_task_month(gs, c)
		return "season_task" if _day(gs) > day_before else ""
	if line.begins_with("Before Foundation: "):
		# SIM-225: the armour line (SIM-201/SIM-223). "buy" -> sell loot and shop; "save for ... short N; <step>" -> take the earning
		# step the line names (errands / gathering / fishing / a sect mission), then buy when the purse now reaches.
		var armour_was: String = String(c.equipment.get("armor", ""))
		var got_step := ""
		if line.contains("; errands for"):
			for chore in CHORES:
				if not done.has(chore):
					done[chore] = true
					gs.perform_deed(chore)
					got_step = "chore"
		elif line.contains("; gathering pays"):
			for n: Dictionary in gs.forage_here():
				if gs.pick_forage(int(n["slot"])):
					got_step = "forage"
		elif line.contains("; fishing pays"):
			got_step = _act_on_hint(gs, c, done, "Goal: Catch a fish", day)
		elif line.contains("; a sect mission pays") and not c.is_rogue():
			var mpick := Guidance.best_mission(c, gs.data, gs.world_flags)
			if mpick != "" and _mission_is_sane(gs, c, mpick, done, day):
				_take_one_mission(gs, c, done, kinds, [] as Array[Dictionary], mpick, day)
				got_step = "mission"
		_sell_loot_here(gs, c, gs.current_region)
		_follow_defence_hint(gs, c)
		if String(c.equipment.get("armor", "")) == armour_was:
			_buy_armor_trip(gs, c)
		if String(c.equipment.get("armor", "")) != armour_was:
			return "armor"
		return got_step
	if line.begins_with("Goal: Finish a bounty"):
		# SIM-016: the board here; the offer with the best rated odds when they are >= 0.7.
		_take_best_bounty(gs, c, done, kinds)
		return "bounty" if kinds.has("bounty") else ""
	if line.begins_with("Save for ") and line.contains("the bounty board"):
		# SIM-166: the pill saving line (SIM-159) names the board as income: take the best bounty here when rated >= 0.5.
		_take_best_bounty(gs, c, done, kinds, 0.5)
		return "bounty" if kinds.has("bounty") else ""
	if line.begins_with("Goal: Cook a meal"):
		# SIM-016: the workshop is in the village; cook the cheapest dish the pack (or the stalls here) can fill.
		_walk_to(gs, c, "qingshi_village")
		return "cook" if gs.current_region == "qingshi_village" and _cook_cheapest(gs, c) else ""
	if line.begins_with("Goal: Beat a great beast"):
		return _hunt_great_beast(gs, c, day)
	if line.begins_with("Goal: Walk to "):
		# QA-237: the goal names the first hop out of the village; the player travels there.
		_walk_to(gs, c, "misty_forest")
		return "travel" if gs.get_node("/root/GameClock").total_days != day_before else ""
	if _is_reach_goal_line(line):
		# SIM-134: "Goal: Reach <realm>: about N of meditation..." (short form "Goal: Reach <realm>"): a week of meditation, the step
		# the line names; the sim used to skip it and spent weeks on the practise line below, so the qi never came.
		# SIM-139: a friend line on the same card goes first (it usually takes a day), then the rest of the week is meditation (at most 6 days).
		var card: Array = Guidance.hints(c, gs.data, gs.hint_density(), 12, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events)
		var plan := goal_week_plan(card)
		var friend_line := String(plan["friend"])
		if friend_line != "":
			var friend_act := _act_on_hint(gs, c, done, friend_line, day)
			if trace_friend_all:
				print("  [goal week] day %d friend line [%s] -> [%s]" % [day, friend_line.substr(0, 60), friend_act])
			if friend_act == "":
				plan = {"friend": "", "med_days": 7}
			elif friend_act == "friend_meditate":  # SIM-302: the week of sitting beside a friend still leaves the 1-day tea (its own cooldown) before the next week
				for extra: String in card:
					if extra.begins_with("Grow closer"):
						_act_on_hint(gs, c, done, extra, gs.get_node("/root/GameClock").total_days)
						break
		var spent: int = gs.get_node("/root/GameClock").total_days - day_before
		# QA-274: a friend act that took no day leaves the whole week to meditation (the cap of 6 only pays for a day the act spent).
		var week_days: int = int(plan["med_days"]) if spent > 0 or friend_line == "" else 7
		var med_days: int = mini(week_days, maxi(7 - spent, 0))
		if med_days > 0:
			gs.cultivate(med_days, gs.hint_density())
		return "meditate_goal" if gs.get_node("/root/GameClock").total_days != day_before else ""
	if _is_practise_line(line):
		var practise_id := Techniques.practice_pick(c, gs.data)
		var lag_name := art_lag_art_name(line)
		if lag_name != "":
			for tid: String in c.techniques:
				if gs.data.techniques.has(tid) and String(gs.data.techniques[tid].name) == lag_name:
					practise_id = tid
		if practise_id == "":
			return ""
		gs.practice_technique(practise_id, 7)
		return "practise" if gs.get_node("/root/GameClock").total_days != day_before else ""
	if (line.begins_with("The trial for ") or (line.begins_with("The ") and line.contains(" trial is too hard"))) and not c.is_rogue():
		# SIM-025: take an open trial when its odds are Even or better (the same rule as the curious policy).
		var tk := {}
		var td := {}
		_attempt_open_trial(gs, c, td, tk)
		return "trial" if not tk.is_empty() else ""
	if line.begins_with("You have what ") and line.contains(" needs: craft it at ") or line.begins_with("You know a recipe: craft it"):
		# SIM-025: craft the recipe the line names (or the first craftable one) once at the workshop region.
		var recipe_id := ""
		for rid: String in Guidance.craftable_now(c, gs.data):
			if line.contains(String(gs.data.recipes[rid].get("name", rid))) or recipe_id == "":
				recipe_id = rid
				if line.contains(String(gs.data.recipes[rid].get("name", rid))):
					break
		if recipe_id == "":
			return ""
		var shop := ""
		var order: Array = [gs.current_region]
		order.append_array(gs.data.regions.keys())
		for rid: String in order:
			for place: Dictionary in gs.data.regions.get(rid, {}).get("places", []):
				if shop == "" and String(place.get("type", "")) == "workshop":
					shop = rid
		if shop != "":
			_walk_to(gs, c, shop)
		var made := LifeStats.get_stat(c, "items_crafted")
		gs.refine(recipe_id)
		return "craft" if LifeStats.get_stat(c, "items_crafted") > made else ""
	if line.begins_with("Refine ") or _is_paying_craft_line(line):
		# SIM-264: the paying-craft line: buy what the recipe lacks here, walk to the workshop, craft up to 3 batches.
		return _refine_paying(gs, c, line)
	if line.begins_with("Your ") and line.contains(" needs ") and line.contains(" sells them for "):
		# SIM-026: the craft line names the missing item and its seller; walk there when it is near and buy what is missing.
		return _buy_needed_items(gs, c, done, line, day)
	if line.begins_with("Good for fishing") and not Guidance.first_goals(c, gs.data, gs.world_flags)[3]["done"]:
		return _act_on_hint(gs, c, done, "Goal: Catch a fish", day)
	if _is_method_offer_line(line):
		# SIM-205: claim the treasury's faster method, read it and make it the main method.
		var offer := Guidance.sect_method_offer(c, gs.data)
		if offer.is_empty():
			return ""
		var m_id := String(offer["item_id"])
		if c.item_count(m_id) == 0:
			gs.buy_with_contribution(m_id)
			if c.item_count(m_id) > 0:
				treasury_claims.append({"day": gs.get_node("/root/GameClock").total_days, "item": m_id})
		if c.item_count(m_id) > 0:
			gs.use_item(m_id)
		if Techniques.knows(c, String(offer["tech_id"])):
			gs.set_main_method(String(offer["tech_id"]))
			return "treasury"
		return ""
	if line.begins_with("Claim the ") and line.contains(" from the sect treasury") and not c.is_rogue():
		# SIM-163: the SIM-156 claim line names the item; claim it through the call the treasury screen uses.
		for entry: Dictionary in Sects.shop_items(c, gs.data):
			var claim_id := String(entry["item_id"])
			if line.begins_with("Claim the %s from" % String(gs.data.items[claim_id].get("name", claim_id))):
				var owned := c.item_count(claim_id)
				gs.buy_with_contribution(claim_id)
				if c.item_count(claim_id) > owned:
					treasury_claims.append({"day": gs.get_node("/root/GameClock").total_days, "item": claim_id})
					return "treasury"
				return ""
		return ""
	if line.begins_with("Your sect treasury sells ") or line.contains("from your sect treasury"):
		var claim := Guidance._body_manual_treasury(c, gs.data)
		if claim.is_empty():
			return ""
		var held := c.item_count(String(claim["item_id"]))
		gs.buy_with_contribution(String(claim["item_id"]))
		return "treasury" if c.item_count(String(claim["item_id"])) > held else ""
	if line.begins_with("Study ") and line.contains(" from your bag"):
		# GUIDE-288: read the body-art manual the treasury hint points at.
		for item_id: String in c.inventory.keys():
			if Items.manual_technique(gs.data, item_id) != "" and line.contains(String(gs.data.items[item_id]["name"])):
				var known := c.techniques.size()
				gs.use_item(item_id)
				return "study" if c.techniques.size() > known else ""
		return ""
	if line.begins_with("Year-end gathering: attend") and not c.is_rogue():
		# SIM-269: walk to the home hall and attend, as the outing line does.
		var ye_hall := Sects.home_region(gs.data, String(c.sect["id"]))
		if ye_hall != "" and gs.current_region != ye_hall:
			_walk_to(gs, c, ye_hall)
		var ye_today: int = gs.get_node("/root/GameClock").total_days
		if gs.current_region == ye_hall and Sects.check_year_end(c, gs.data, ye_today, gs.current_region) == "":
			gs.attend_year_end()
			return "year_end"
		return ""
	if line.begins_with("Autumn outing to ") and not c.is_rogue():
		# SECT-056/SIM-050: the hall line; join when the game says it is allowed here, else walk to the hall first.
		var outing_hall := Sects.home_region(gs.data, String(c.sect["id"]))
		if outing_hall != "" and gs.current_region != outing_hall:
			_walk_to(gs, c, outing_hall)
		if gs.current_region == outing_hall and Sects.check_outing(c, gs.data, gs.get_node("/root/GameClock").total_days, gs.current_region) == "":
			gs.join_outing()
			return "outing"
		return ""
	if invite_line_name(line) != "" and not c.is_rogue():
		# GUIDE-311: walk to the friend the line names and invite them into the sect.
		# SIM-140: the short form and the "<Name> would join ..." line (acts only once the game offers the invite).
		var invitee := invite_line_name(line)
		for npc_id: String in gs.npcs:
			var friend: CharacterData = gs.npcs[npc_id]
			if friend.name == invitee and gs.can_invite_friend(npc_id):
				var where := Npcs.region_of(friend, gs.data)
				if where != "" and gs.current_region != where:
					_walk_to(gs, c, where)
				if gs.current_region == where:
					gs.invite_friend_to_sect(npc_id)
				return "invite" if bool(gs.world_flags.get(FriendInvite.flag_key(npc_id), false)) else ""
		return ""
	if line.begins_with("Explore ") and line.contains(" with ") and not c.is_rogue():
		# FOLK-061/SIM-050: a day out with the sect-mate friend the line names.
		if Folk.outing_mate(c, gs.data, gs.npcs, gs.world_flags, gs.current_region, gs.get_node("/root/GameClock").total_days) != "":
			gs.explore_with_mate()
			return "mate_outing"
		return ""
	if line.begins_with("Unseal "):
		var ready := ArtifactFunctions.ready_to_unseal(c, gs.data, gs.world_flags)
		if not ready.is_empty():
			gs.unlock_artifact_function(ready[0])
			return "unseal" if ArtifactFunctions.is_unlocked(c, ready[0]) else ""
		return ""
	if line.begins_with("You have never been to "):
		# GUIDE-280: the hint names the nearest region never visited; the player travels there like the map's Travel button.
		var unseen := Guidance.hinted_region(gs.data, line, gs.current_region)
		if unseen == "":
			return ""
		_walk_to(gs, c, unseen)
		return "travel" if gs.current_region == unseen else ""
	if line.begins_with("Goal: Visit "):
		# SIM-013: the goal names a place (the market); the player travels there like the map's Travel button.
		var visit := "fallen_star_market" if line.contains("Fallen Star") else ""
		if visit == "":
			return ""
		_walk_to(gs, c, visit)
		return "travel" if gs.get_node("/root/GameClock").total_days != day_before or gs.current_region == visit else ""
	if line.contains("by the path") or line.begins_with("Goal: Pick something"):
		# SIM-013: pick what lies by the path here (the same action as the Pick button); explore when nothing grows here today.
		var picked := false
		for n: Dictionary in gs.forage_here():
			if gs.pick_forage(int(n["slot"])):
				picked = true
		if picked:
			return "forage"
		# SIM-365: nothing grows here today: the goal names the Qingshi roads, so go where the card says it grows (near by).
		if line.begins_with("Goal: ") and line.contains("Qingshi") and gs.current_region != "qingshi_village" \
				and Guidance.route_days(c, gs.data, gs.current_region, "qingshi_village") <= 3 and not gs.forage_today("qingshi_village").is_empty():
			_walk_to(gs, c, "qingshi_village")
			for n: Dictionary in gs.forage_here():
				if gs.pick_forage(int(n["slot"])):
					picked = true
			if picked:
				return "forage"
		if line.begins_with("Goal: "):
			_explore(gs)
			return "explore"
		return ""
	if line.begins_with("Goal: ") and line.contains("Learn a fighting"):
		var seen := _explore_watched(gs, c, day)
		_explore(gs)
		_log_explore_fights(done, seen)
		return "explore"
	if line.contains("trial") and line.contains("open"):
		_attempt_open_trial(gs, c, done, kinds)
		return "trial" if kinds.has("trial") else ""
	# SIM-020: lines a player reads and acts on that the policy ignored: sell what a stall would pay for, attend the elder's
	# lecture at the hall, and meditate when the next stage is a few days of qi away.
	if line.contains("would pay about") or line.begins_with("Good for trade"):
		_sell_loot_here(gs, c, gs.current_region)
		return "sell" if c.item_count("spirit_stone") > stones_before else ""
	# SECT-036: SECT-034 reworded the line ("Lecture: <name>: open this month"); decide by the rule, not the wording.
	if (line.begins_with("Lecture:") or line.begins_with("Lecture at ") or line.contains("lectures this month") or line.begins_with("Goal: Attend ") and line.contains("lecture")) and not c.is_rogue():
		var hall := Sects.home_region(gs.data, String(c.sect["id"]))
		if hall != "":
			_walk_to(gs, c, hall)
		if Sects.check_lecture(c, gs.data, day) == "":
			gs.attend_lecture()
			return "lecture"
		return ""
	if enter_contests and (line.contains("is open this month; enter at ") or line.begins_with("Outer contest opens today: enter ")) and not c.is_rogue():
		var hall2 := Sects.home_region(gs.data, String(c.sect["id"]))
		if hall2 != "":
			_walk_to(gs, c, hall2)
		if Sects.check_contest(c, gs.data, gs.get_node("/root/GameClock").total_days) == "":
			if contest_trace:
				_print_contest_trace(gs, c, "before")
			var won_before := LifeStats.get_stat(c, "contest_rounds_won")
			if contest_tactics:
				_contest_with_tactics(gs, c)
			else:
				gs.enter_sect_contest()
			if contest_trace:
				print("CONTEST_TRACE result seed_day %d rounds_won %d champion_total %d" % [gs.get_node("/root/GameClock").total_days, LifeStats.get_stat(c, "contest_rounds_won") - won_before, LifeStats.get_stat(c, "contest_wins")])
			return "contest"
		return ""
	if (line.begins_with("Gather ") and line.contains(" more qi to reach the next stage") or line.begins_with("Cultivate to ") or line.begins_with("Goal: Cultivate to ")) and c.alive:  # SIM-304
		gs.cultivate(7, gs.hint_density())
		return "meditate"
	return "" if gs.get_node("/root/GameClock").total_days == day_before else "other"


## SIM-425: when true the contest is fought bout by bout and the player picks Combat.best_tactic against each next foe
## (off: one tactic for the whole contest, as enter_sect_contest does).
static var contest_tactics := false


static func _contest_with_tactics(gs: Node, c: CharacterData) -> void:
	if not gs.begin_sect_contest():
		return
	while gs.contest_in_progress():
		var idx := int(gs.contest_run["index"])
		var round_def := Sects.contest_round(c, gs.data, idx)
		if not round_def.is_empty():
			var best := Combat.best_tactic(c, gs.data, gs._contest_foe(idx, round_def))
			if best != c.combat_tactic:
				c.combat_tactic = best
		gs.fight_contest_bout()


## SIM-228: when true, every contest entry prints each round's foe, its realm/stage and the player's win odds (CONTEST_TRACE lines).
static var contest_trace := false


static func _print_contest_trace(gs: Node, c: CharacterData, tag: String) -> void:
	var day: int = gs.get_node("/root/GameClock").total_days
	var parts: Array[String] = []
	var i := 0
	while not Sects.contest_round(c, gs.data, i).is_empty():
		var foe: Dictionary = gs._contest_foe(i, Sects.contest_round(c, gs.data, i))  # the foe the contest really fields (the rival in the last round)
		parts.append("r%d %s%s %s/%d odds %.0f" % [i + 1, "RIVAL " if foe.has("person") else "", String(foe.get("style", foe.get("name", "?"))), String(foe.get("realm", "?")), int(foe.get("stage", 0)), Combat.win_chance(c, gs.data, foe) * 100.0])
		i += 1
	print("CONTEST_TRACE %s day %d player %d/%d shown_odds %.0f: %s" % [tag, day, c.realm_index, c.stage, Guidance.contest_odds(c, gs.data, day, gs.npcs) * 100.0, " | ".join(parts)])


const HINT_TEACHER_REACH_DAYS := 30
## SIM-019: the Foundation road goal's beast is only walked to when it rates at least this and arrives within GREAT_WAIT_DAYS.
const GREAT_MIN_ODDS := 0.7
const GREAT_WAIT_DAYS := 30


## SIM-019: acts on the great-beast road goal on its weekday: skips (like a player) when the fight rates under GREAT_MIN_ODDS or the
## beast's day is too far; else waits, travels so as to arrive that day, fights it and walks home. "great_beast" when it was fought.
## GUIDE-275: the beast is not for now (too weak, too far in days or the road): a player does not stand idle but cultivates the
## week, which is what raises the odds the goal line rates. "prepare" when the week was spent.
static func _prepare_week(gs: Node, c: CharacterData) -> String:
	if not c.alive:
		return ""
	gs.cultivate(7, gs.hint_density())
	return "prepare"


static func _hunt_great_beast(gs: Node, c: CharacterData, day: int) -> String:
	var clock: Node = gs.get_node("/root/GameClock")
	var next := Guidance._next_great(c, gs.data, day, "", true)
	var rid: String = next["region"]
	if rid == "" or int(next["day"]) - day > GREAT_WAIT_DAYS:
		return ""
	var enemy_id := Wildlife.active_great_enemy(c, gs.data, rid)
	if not gs.data.enemies.has(enemy_id) or Combat.win_chance(c, gs.data, gs.data.enemies[enemy_id]) < GREAT_MIN_ODDS:
		return ""
	var home: String = gs.current_region
	var route := Guidance.route_days(c, gs.data, home, rid) if home != rid else 0
	if route < 0 or route > int(next["day"]) - day:
		return ""
	var target: int = int(next["day"])
	while c.alive and clock.total_days < target - route:
		gs.cultivate(mini(7, target - route - clock.total_days), gs.hint_density())
	if not c.alive:
		return ""
	if home != rid:
		gs.travel(rid)
		if gs.current_region != rid:
			return ""
	if gs.pending_encounter != "":
		gs.choose_encounter(encounter_choice(c, gs.data, gs.data.encounters[gs.pending_encounter], gs.world_flags, gs.npcs))
	if gs.pending_threat != "":
		gs.face_threat(false)
	if c.alive and clock.total_days < target:
		gs.cultivate(target - clock.total_days, gs.hint_density())
	var won := false
	if c.alive:
		for r: Dictionary in gs.roamers_here():
			if int(r["slot"]) == Wildlife.GREAT_SLOT:
				var held := c.great_beasts.size()
				gs.engage_roamer(Wildlife.GREAT_SLOT)
				won = c.great_beasts.size() > held
	if c.alive and gs.current_region != home:
		gs.travel(home)
	return "great_beast" if won else "fight"


## SIM-016: cooks the cheapest known home meal the pack covers, buying missing ingredients from a merchant here. True when cooked.
static func _cook_cheapest(gs: Node, c: CharacterData) -> bool:
	var data: GameData = gs.data
	var best := ""
	var best_cost := 1 << 30
	for m: Dictionary in Cooking.known_meals(c, data):
		var cost := 0
		var ok := true
		var ingredients: Dictionary = m["ingredients"]
		for item_id: Variant in ingredients:
			var missing := maxi(0, int(ingredients[item_id]) - c.item_count(String(item_id)))
			if missing > 0:
				if Guidance.merchant_selling(data, gs.current_region, String(item_id)) == "":
					ok = false
					break
				cost += missing * Guidance.merchant_price(c, data, gs.current_region, String(item_id))
		if ok and cost <= c.item_count("spirit_stone") and cost < best_cost:
			best = String(m["id"])
			best_cost = cost
	if best == "":
		return false
	for item_id: Variant in Cooking.meal(data, best)["ingredients"]:
		var need := int(Cooking.meal(data, best)["ingredients"][item_id]) - c.item_count(String(item_id))
		for _i in maxi(0, need):
			gs.buy_item(String(item_id))
	var before := int(c.cooked_meals.get(best, 0))
	gs.cook_meal(best)
	return int(c.cooked_meals.get(best, 0)) > before


## SIM-016: walks to the nearest region whose merchants sell armor the purse reaches, buys and wears it, and walks home.
static func _buy_armor_trip(gs: Node, c: CharacterData) -> void:
	var data: GameData = gs.data
	var home: String = gs.current_region
	var targets: Array[String] = [home]
	for rid: String in data.regions:
		if rid != home:
			targets.append(rid)
	for rid: String in targets:
		var armor := Guidance.affordable_armor(c, data, rid)
		if armor == "" or not c.alive:
			continue
		if rid != gs.current_region:
			if Guidance.route_days(c, data, home, rid) <= 0:
				continue
			_walk_to(gs, c, rid)
			if gs.current_region != rid:
				break
		gs.buy_item(armor)
		gs.equip_item(armor)
		break
	if c.alive and gs.current_region != home:
		_walk_to(gs, c, home)


## SIM-287: a home line's "<Name> invited you to visit" reason: chat with that person here (clears `letter_visit_<id>`).
static func _home_invite(gs: Node, parts: Dictionary) -> String:
	for reason: String in parts.get("reasons", []):
		if not reason.ends_with(" invited you to visit"):
			continue
		var who := reason.trim_suffix(" invited you to visit")
		for id: String in gs.npcs:
			if gs.npcs[id].name == who and gs.npcs[id].alive and Npcs.region_of(gs.npcs[id], gs.data) == gs.current_region:
				var before: bool = gs.world_flags.has(Letters.visit_flag(id))
				if String(gs.data.npcs.get(id, {}).get("dialogue", "")) != "":
					_talk_to_elder_mo(gs, "", id)  # a named person speaks through their dialogue (chat() refuses them)
				else:
					gs.chat(id)
				return "invite" if before and not gs.world_flags.has(Letters.visit_flag(id)) else ("talk_invite" if before else "")
	return ""


static func _talk_to_elder_mo(gs: Node, prefer: String = "", npc_id: String = "elder_mo") -> void:
	gs.start_dialogue(npc_id)
	var guard := 0
	while gs.in_dialogue() and guard < 20:
		var view: Dictionary = gs.dialogue_view()
		var pick := -1
		for choice: Dictionary in view.get("choices", []):
			if not choice.get("disabled", false) and String(choice.get("label", "")).begins_with("I am new"):
				pick = int(choice["index"])
			if prefer != "" and not choice.get("disabled", false) and (String(choice.get("label", "")).to_lower().contains(prefer) or (npc_id != "elder_mo" and (String(choice.get("label", "")).contains("(Learn ") or String(choice.get("label", "")).contains("Would you show me")))):  # SIM-279: Sage Wen's "Would you show me?" opens his lesson
				pick = int(choice["index"])
				break
		if pick < 0:
			for choice: Dictionary in view.get("choices", []):
				if not choice.get("disabled", false):
					pick = int(choice["index"])
					break
		if pick < 0:
			break
		gs.choose_dialogue(pick)
		guard += 1
	if gs.in_dialogue():
		gs.end_dialogue()


static func _use_qi_items(gs: Node, c: CharacterData) -> void:
	for item_id: String in c.inventory.keys():
		var def: Dictionary = gs.data.items.get(item_id, {})
		if def.get("effects", {}).has("qi"):
			for i in int(c.inventory.get(item_id, 0)):
				gs.use_item(item_id)


## QA-116: while Guidance.thin_defence_hint speaks, heal injuries (items, then a clinic here), then buy the cheapest
## body-technique manual and the best armor the purse reaches (this region's merchants, else the nearest region that
## sells them: one trip, then home), learn and equip them. Counts go to defence_log[seed].
static func _follow_defence_hint(gs: Node, c: CharacterData) -> void:
	var data: GameData = gs.data
	if not c.alive or Guidance.thin_defence_hint(c, data) == "":
		return
	var log: Dictionary = defence_log.get(int(gs.rng.seed), {"trips": 0, "armor": 0, "manual": 0, "healed": 0})
	defence_log[int(gs.rng.seed)] = log
	_heal_before_fighting(gs, c, log)
	var home: String = gs.current_region
	var targets: Array[String] = [home]
	for rid: String in data.regions:
		if rid != home:
			targets.append(rid)
	for rid: String in targets:
		if not c.alive or Guidance.thin_defence_hint(c, data) == "":
			break
		var wants_armor: bool = c.equipment.get("armor", "") == "" and Guidance.affordable_armor(c, data, rid) != ""
		var wants_manual: bool = not Techniques.knows_kind(c, data, "body") and _cheapest_body_manual(gs, c, rid) != ""
		if not wants_armor and not wants_manual:
			continue
		if rid != gs.current_region:
			gs.travel(rid)
			if gs.current_region != rid:
				continue
			log["trips"] += 1
		var manual: String = _cheapest_body_manual(gs, c, rid) if not Techniques.knows_kind(c, data, "body") else ""
		if manual != "" and c.alive:
			gs.buy_item(manual)
			gs.use_item(manual)
			if Techniques.knows_kind(c, data, "body"):
				log["manual"] += 1
		var armor: String = Guidance.affordable_armor(c, data, rid) if c.equipment.get("armor", "") == "" else ""
		if armor != "" and c.alive:
			gs.buy_item(armor)
			gs.equip_item(armor)
			if c.equipment.get("armor", "") == armor:
				log["armor"] += 1
		break
	if gs.current_region != home and c.alive:
		gs.travel(home)
	if not Techniques.knows_kind(c, data, "body") and c.alive:
		for entry: Dictionary in Sects.shop_items(c, data):
			var tech_id := Items.manual_technique(data, String(entry["item_id"]))
			if tech_id != "" and data.techniques[tech_id].kind == "body" and Sects.contribution_balance(c) >= int(entry["contribution"]):
				gs.buy_with_contribution(String(entry["item_id"]))
				gs.use_item(String(entry["item_id"]))
				log["manual"] += 1
				break


static func _cheapest_body_manual(gs: Node, c: CharacterData, region_id: String) -> String:
	var data: GameData = gs.data
	var best := ""
	for item_id: String in data.items:
		var tech_id := Items.manual_technique(data, item_id)
		if tech_id == "" or data.techniques[tech_id].kind != "body" or Techniques.knows(c, tech_id) or not data.techniques[tech_id].activation.is_empty():
			continue
		var price := int(data.items[item_id].get("price", 0))
		if price > c.item_count("spirit_stone") or Guidance.merchant_selling(data, region_id, item_id) == "":
			continue
		if best == "" or price < int(data.items[best].get("price", 0)):
			best = item_id
	return best


static func _heal_before_fighting(gs: Node, c: CharacterData, log: Dictionary) -> void:
	var data: GameData = gs.data
	for injury_id: String in c.injuries.keys():
		if not c.alive:
			return
		var healed := false
		for item_id: String in c.inventory.keys():
			if c.item_count(item_id) > 0 and Guidance._heals(data, item_id, injury_id):
				gs.use_item(item_id)
				healed = true
				break
		if not healed:
			for p: Dictionary in data.regions.get(gs.current_region, {}).get("places", []):
				if String(p.get("type", "")) == "clinic" and Medicine.clinic_cost(c, data, injury_id) <= c.item_count("spirit_stone"):
					gs.visit_clinic(injury_id)
					healed = true
					break
		if healed:
			log["healed"] += 1


## QA-165: for each open injury still left after the here-and-now treatment: claim a treasury cure, else go to a clinic
## one route away when the stones cover it, treat, and walk back.
static func _heal_far(gs: Node, c: CharacterData) -> void:
	var data: GameData = gs.data
	for injury_id: String in c.injuries.keys():
		if not c.alive or not c.injuries.has(injury_id):
			continue
		var claim := Guidance._heal_treasury(c, data, injury_id)
		if not claim.is_empty():
			gs.buy_with_contribution(String(claim["item_id"]))
			if c.item_count(String(claim["item_id"])) > 0:
				gs.use_item(String(claim["item_id"]))
				heal_far_log["treated"] += 1
				continue
		var cost := Medicine.clinic_cost(c, data, injury_id)
		if cost > c.item_count("spirit_stone"):
			continue
		var home: String = gs.current_region
		var target := ""
		for rid: String in data.regions:
			if rid == home or Guidance.route_days(c, data, home, rid) <= 0 or Guidance.first_hop(c, data, home, rid) != rid:
				continue
			for p: Dictionary in data.regions[rid].get("places", []):
				if String(p.get("type", "")) == "clinic":
					target = rid
			if target != "":
				break
		if target == "":
			continue
		gs.travel(target)
		if gs.current_region != target:
			continue
		heal_far_log["trips"] += 1
		gs.visit_clinic(injury_id)
		if not c.injuries.has(injury_id):
			heal_far_log["treated"] += 1
		gs.travel(home)


## FOLK-042: the weeks after Close friend: best friend, favor, days to birthday, liked item in the bag, top hints, action taken.
static func _trace_friend_week(gs: Node, c: CharacterData, day: int, acted: String, acted_line: String) -> void:
	var best := ""
	for id: String in gs.npc_favor:
		if best == "" or int(gs.npc_favor[id]) > int(gs.npc_favor[best]):
			best = id
	if best == "" or int(gs.npc_favor[best]) < 60 or Folk.tier_index(gs.data, int(gs.npc_favor[best])) >= 3:
		return
	var npc: CharacterData = gs.npcs.get(best)
	var liked := "-"
	for item_id: String in gs.data.items:
		if Family.gift_taste(gs.data, best, item_id) == 1 and c.item_count(item_id) > 0:
			liked = item_id
			break
	var top: Array[String] = []
	for line: String in _next_steps(gs, c, day).slice(0, 5):
		top.append(line.substr(0, 60))
	print("  day %4d | %s favor %d | birthday in %d | liked in bag %s | acted %s (%s)\n           top5: %s" % [day, best, int(gs.npc_favor[best]), Folk.days_to_birthday(npc, gs.data, day) if npc != null else -1, liked, acted if acted != "" else "(idle)", acted_line.substr(0, 50), " | ".join(top)])


## SIM-297: one line per week of the best friend so far (favor, tier, their region vs the player's, sect state, action).
static func _trace_friend_all_week(gs: Node, c: CharacterData, day: int, acted: String, acted_line: String) -> void:
	var best := ""
	for id: String in gs.npc_favor:
		if best == "" or int(gs.npc_favor[best]) < int(gs.npc_favor[id]):
			best = id
	if best == "":
		return
	var npc: CharacterData = gs.npcs.get(best)
	var why := Folk.lend_check(c, npc, gs.data, gs.world_flags, day, int(gs.npc_favor[best]), gs.current_region) if npc != null else "?"
	var lend_line := ""
	for line: String in _next_steps(gs, c, day):
		if line.contains("lend ") or line.begins_with("Become friends") or line.begins_with("Make a friend"):
			lend_line = line.substr(0, 60)
			break
	var sit_line := ""  # SIM-302: the sit-together line (+2 favor per 14 days, the only gain past the gift and lend caps) and whether the card showed it
	for line: String in _next_steps(gs, c, day):
		if line.begins_with("Sit with ") or line.begins_with("Meditate beside "):
			sit_line = line.substr(0, 50)
			break
	var sit_raw := Guidance.friend_meditation_hint(c, gs.data, gs.npcs, gs.npc_favor, gs.world_flags, gs.current_region, day)
	var sit_rank := -1
	var ranked: Array = Guidance.hints(c, gs.data, gs.hint_density(), 12, gs.npcs, gs.world_flags, gs.current_region, day, gs.npc_favor, false, gs.world_events)
	for i in ranked.size():
		if String(ranked[i]).begins_with("Meditate beside ") or String(ranked[i]).begins_with("Sit with "):
			sit_rank = i
	print("  sit raw [%s] ranked at %d of %d" % [sit_raw.substr(0, 50), sit_rank, ranked.size()])
	print("  lend_check [%s] line [%s] sit [%s] block [%s] sits so far %d" % [why, lend_line, sit_line, Folk.meditation_block(c, gs.data, npc, int(gs.npc_favor[best]), gs.world_flags, gs.current_region, day).substr(0, 40) if npc != null else "?", int(friend_tally["meds"])])
	print("  day %4d | %s favor %d tier %d | npc at %s, player at %s | rogue %s | acted %s (%s)" % [day, best, int(gs.npc_favor[best]), Folk.tier_index(gs.data, int(gs.npc_favor[best])), (npc.home_region if npc != null else "?"), String(gs.current_region), str(c.is_rogue()), acted if acted != "" else "(idle)", acted_line.substr(0, 50)])


## SIM-202: fights every in-season roamer standing here whose win chance is 0.7 or better (once each: engage_roamer downs the slot).
static func _season_roamer_week(gs: Node, c: CharacterData) -> void:
	var day: int = gs.get_node("/root/GameClock").total_days
	for r: Dictionary in gs.roamers_here():
		if not c.alive:
			return
		var id := String(r["enemy"])
		if int(r["slot"]) >= Wildlife.BOUNTY_SLOT or not gs.data.enemies.has(id) or not Wildlife.in_season_now(gs.data, gs.current_region, id, day):
			continue
		if Combat.win_chance(c, gs.data, gs.data.enemies[id]) >= 0.7:
			gs.engage_roamer(int(r["slot"]))


## SIM-307: records the first day each family step is reached (once per step per seed).
static func _sample_family(gs: Node, c: CharacterData, day: int) -> void:
	var rules: Dictionary = gs.data.family
	var court_min := int(rules.get("courtship", {}).get("min_favor", 20))
	var propose_min := int(rules.get("proposal", {}).get("min_favor", 60))
	var letter_day: int = int(gs.world_flags.get(Letters.SPOUSE_LETTER_DAY_FLAG, -1))  # SIM-326: count each spouse letter once
	if letter_day >= 0 and letter_day != int(family_days.get("spouse_letter_last", -1)):
		family_days["spouse_letter_last"] = letter_day
		family_days["spouse_letters"] = int(family_days.get("spouse_letters", 0)) + 1
	for npc_id: String in gs.npc_favor:
		var npc: CharacterData = gs.npcs.get(npc_id)
		var fav := int(gs.npc_favor[npc_id])
		if npc == null or not npc.alive or fav < court_min:
			continue
		if Family.check_court(c, npc, fav, gs.data, gs.npcs) != "":
			continue
		if not family_days.has("courtable"):
			family_days["courtable"] = day
		if fav >= propose_min and not family_days.has("proposable"):
			for rank: String in Family.ranks(gs.data, c.gender):
				if Family.check_proposal(c, npc, fav, rank, gs.data, gs.npcs) == "":
					family_days["proposable"] = day
					break
	if not c.spouses.is_empty() and not family_days.has("married"):
		family_days["married"] = day
	var carrying := Children.is_pregnant(c)
	for sid: String in c.spouses:
		if gs.npcs.has(sid) and Children.is_pregnant(gs.npcs[sid]):
			carrying = true
	if carrying and not family_days.has("pregnant"):
		family_days["pregnant"] = day
	if not c.children.is_empty() and not family_days.has("child"):
		family_days["child"] = day
	# SIM-318: why the dual-cultivation line is or is not offered on a sampled married day.
	if not c.spouses.is_empty():
		var key := "dual_none"
		for sid: String in Family.living_spouses(c, gs.npcs):
			var why := Family.check_dual_cultivation(c, gs.npcs[sid], gs.data)
			if why == "":
				key = "dual_offered" if Npcs.region_of(gs.npcs[sid], gs.data) != "" else "dual_no_region"
				break
			key = "dual_bottleneck" if why.begins_with("You are at a bottleneck") else ("dual_rootless" if why.contains("no spiritual root") else "dual_none")
		family_days[key + "_samples"] = int(family_days.get(key + "_samples", 0)) + 1
		if key == "dual_offered":
			var at := -1
			var card := _next_steps(gs, c, day)
			for i in card.size():
				if card[i].begins_with("Cultivate with "):
					at = i
					break
			var ck := "dual_card_absent" if at < 0 else ("dual_card_top" if at == 0 else "dual_card_below")
			family_days[ck] = int(family_days.get(ck, 0)) + 1
