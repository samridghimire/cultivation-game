extends SceneTree
## Screenshots of every HUD screen for a mid-game character, for eyeballing
## layout at 1280x800 without a display (WU-021). Needs a GPU-less X server:
## xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 \
##     --resolution 1280x800 -s res://tests/sim/screenshot_screens.gd
## PNGs go to user://screenshots/screens/<name>.png (OUT_DIR). Never writes saves.
## SIM-192: the default mid-game character wears an Iron Sword and Iron Scale Armor with half its stage's qi; `-- --bare` restores the empty slots and 0 qi.
## GFX-343: `-- --fight-look=cave` (or ruins, reeds, river...) also sets the explore place's look for the encounter card (encounter_<id>_<look>.png).
## WU-720: `-- --injury=<id>` (default damaged_meridians) sets the injury of the treasury_cure_<size> shot (cure tag + cure-first sort).
## GFX-440: add `-- --season=Winter` to start the fight-region shots on that season.
## GFX-448: `-- --fight-enemy=<id>[,<id>]` shoots combat_report_foe_<id>.
## QA-209: `-- --fight-region=<id>[,<id>]` also shoots combat_report_<id> / encounter_<id> staged in those regions.
## WU-116: append `-- --first-hour` for a fresh character in Qingshi Village instead (creation,
## intro, Elder Mo, the merchant's shop, exploring, a lost fight, the day-1 journal). Check each PNG
## at 1280x800 and 1280x720 (--resolution 1280x720).
## WU-127: append `-- --style-shots` for the fighting-style surfaces (techniques hint, Buy tab rows,
## Elder Mo's fighting node, a lost fight with Iron Fist 1, the journal's practice hint).
## WU-132: append `-- --win-shots` for "from a style to a win" (HUD fair-fight and goal lines with the
## Merchant Sun's scroll mark, the journal's fights section, the mission board, an inheritance
## ground menu, the shop with a long manual row).
## WU-367: `--breakthrough-shots` also writes pill_rank_gate_peak/_outer (Inner Disciple at Foundation Peak: no "As Elder"; Outer Disciple at Qi Refining 9: "As Inner Disciple you could claim it").
## WU-145: append `-- --breakthrough-shots` for the breakthrough window of a Qi Refining 9th Layer player at
## full qi: (a) no pill, 120 stones, (b) holding a Foundation Establishment Pill, (c) pill and 3 failed
## attempts (lessons line). Check each PNG at 1280x800 and 1280x720.

## WU-163: append `-- --late-realms` for the journal and character sheet of a Foundation Establishment Peak
## and a Core Formation Early character (Foundation / Core Formation goals, tribulation line, strongest foe).

## WU-177: append `-- --death-shot` for the final-death screen of a veteran with a clan, children, a met
## rival with a bout record and a long life record (the epilogue at its longest).

## WU-182: append `-- --year-shot` for the year-in-review banner with four long lines (realm change,
## tribulation, inheritance, rival bouts).

## WU-234: `--year-shot` also shoots year_banner_orders (filled-and-lapsed orders line) and lapse_log (longest PROF-013 lapse text).

## WU-197: append `-- --banner-shot` for the HUD with a notice banner up, and the journal open under one.
## WU-204: `--banner-shot` also shoots the longest real arrival subtitle and the longest milestone name.

## WU-187: append `-- --respawn-shot` for the respawn screen after a 98%-odds loss to a long-named foe
## (the longest "still fell" lesson). `--year-shot` now has a four-line year with a respawn line.

## WU-342: append `-- --artifact-shot` for the Creation Artifact screen at one life (Lives & Anchors, recharge focused) and at three (main page).
## WU-184: append `-- --soul-shot` for a Soul Formation Early player: the journal's Soul Formation goals
## (with the Starfire Body row) and the HUD goal ladder.

## WU-226: append `-- --pill-shot` for a Body Integration Peak player at full qi: the breakthrough window with a Great Vehicle
## Pill plus a Flawless one (pill_a_window.png), and the HUD hint panel with no pill (pill_b_hint.png).

## WU-240: `--pill-shot` also writes tt_pill_a_window.png / tt_pill_b_hint.png for a Mahayana Peak player (Heavenly Tribulation Pills). The window fits at 1280x720 and 1280x800; the long hint is hidden by _fit_status_panel (too tall for the panel at both sizes), so the HUD shows no hint line there.
## WU-266: re-run after WU-257 at 1280x720 and 1280x800: tt_pill_b_hint now shows the hint in the HUD panel (wrapped, "> You are ready to break through ... ready shield talismans."), nothing clipped.

## WU-225: append `-- --inherit-shot` for a Body Integration Early player in Withered Bone Marsh at the Hollow of the
## Unbroken Body (C-136): the grounds menu and the journal's Opportunities with the realm trial next, then with the
## Constitution trial next and missed (inherit_menu*.png, inherit_journal*.png).

## WU-188: append `-- --void-shot` for a Void Refinement Early player: HUD goal ladder and the
## journal's Void Refinement goals.

## WU-193: append `-- --body-shot` for a Body Integration Early player: HUD goal ladder and the journal's
## Body Integration goals.

## WU-236: append `-- --tt-shot` for a Tribulation Transcendence Early player (WU-229's pattern): tt_hud, tt_journal, tt_journal_end.

## WU-242: append `-- --tt-foes` for a Tribulation Transcendence Early player facing Lightning-Tithe Sovereign: the
## sensed-threat prompt (tt_foe_prompt), the combat report after losing (tt_foe_report) and the message log (tt_foe_log).

## WU-229: append `-- --maha-shot` for a Mahayana Early player: HUD goal ladder and the journal's Mahayana goals.

## WU-216: append `-- --rankup-shot` for the message log after the crafts' rank-ups (the longest "You are now ..."
## plus rank_up_line pair across every craft and rank): the HUD log panel and the full log screen.

## WU-222: append `-- --goal-shot` for the journal's "Next steps" with a rank-1 crafter whose "Next recipe: ..." goal
## line (GUIDE-053) is the longest of any craft: goal_journal.png and goal_journal_end.png (scrolled to the bottom).

## WU-180: append `-- --debts-shot` for the journal with two grateful NPCs, a grudge holder at hunt
## strength and an inheritance three months from its deadline (Debts and grudges, Opportunities).

## WU-300: also encounter_check_[pass_|fail_]<size>.png (a test-only attribute-check encounter).
## WU-190: append `-- --encounter-shot` for the encounter window with tagged choices. No single encounter has an
## attribute gate, a profession gate and an enemy choice, so three real ones are shot (a gate met and a gate missed in
## each of the first two): village_field_quarrel (charisma), marsh_yin_ferryman (doctor, 5 choices, longest labels)
## and wild_wounded_disciple (enemy choice).
## WU-228: also the three Mahayana choice encounters, gates missed and met: encounter_maha_<id>_<missed|met>.png.
## WU-238: also the three Tribulation Transcendence choice encounters: encounter_tt_<id>_<missed|met>.png.
## WU-221: also the three crafter encounters (herb cache, old alchemist's notes, broken forge): encounter_crafter_<id>.png.

## WU-196: append `-- --renown-shot` for a Qi Refining player with Respected-bound renown in Qingshi Village (first title,
## halfway to the second): the arrival banner ("Known here: ...") and the journal page with the next-title line.

## WU-201: append `-- --craft-shots` for the crafting screen of each workshop craft (rank 0, first starter recipe
## selected, one ingredient short): craft_<profession>.png.
## WU-208: append `-- --workshop-shot` for the Village Workshop menu of a practised Alchemist with an open
## commission: workshop_menu.png and workshop_menu_odd_jobs.png (pay line), then workshop_journal_commissions.png
## (WU-214: the journal's Commissions section with its "Needs <item>: <where>." line).
## WU-233: also workshop_hint_estimate_<within|over> and workshop_journal_estimate_<within|over> (PROF-014 gathering estimate).

## WU-207: append `-- --rival-shot` for the journal's Household section with a met rival one realm ahead (the
## "Reach <realm> to stand a chance against <name>." line), then the bitter variant. Shoot at 1280x800 and 1280x720.
## WU-210: it then breaks through level with the rival (rival_caught_up_log / rival_caught_up_journal).
## WU-246: `-- --first-hour` also writes fh_<workshop|shop|journal_first_goals|journal_next_steps|journal_commissions|board>_<day1|month1>_<size>.png.
## WU-343: `--shop-shot` also writes shop_recharge_warning_<size>.png and shop_recharge_calm_<size>.png (one life: recharge warning; three: none).
## WU-318: `--shop-shot` also writes shop_hinted_item_<size>.png (the row the first hint names: gold "!", selected).
## WU-375: `--shop-shot` also writes shop_realm_tag_<size>.png (Pill Pavilion in fallen_star_market, QR3 with 500 stones: Cloud-Mist Qi Pill row tagged "[needs Foundation Establishment]", details give the full sentence).
## WU-314: `--shop-shot` also writes shop_buy_qi_worth_<size>.png (Buy tab, Qi Gathering Pill: "Worth about N days of meditation here each").
## WU-296: append `-- --inventory-shot` for inventory_qi_worth.png (Spirit Herb selected: "Worth about N of meditation here"); run once per --resolution.
## WU-273: append `-- --techniques-shot` for techniques_practice[_scale115].png (Iron Fist level 1 details, practice button focused); run once per --resolution. Checked at 1280x720 and 1280x800: nothing clipped, the action row wraps.
## WU-302: `--clinic-shot` writes clinic_one_<size>.png / clinic_two_<size>.png: the Village Clinic menu for a Qi Refining 3rd-layer
## character with Internal Injury, then with a second injury (Qi Deviation); the "Pay the doctor ... saves about" lines must fit or wrap unclipped.
## WU-295: `--bounty-shot` writes bounty_menu_<size>.png: the Fallen Star Market bounty board with the longest hunt label any realm sees (the hunt's description is shown for the focused entry).
## WU-370: `--hint-shot` also writes hud_busy_<size>.png (Azure Cloud Inner Disciple, Foundation Peak, one artifact life, injury, duty shortfall, order due soon, hopeless trial: lives line first, hint count within the setting, panel on screen).
## WU-352: `--hint-shot` also writes hint_qi_two_spots_<size>.png (Foundation Middle member ~120 days short: gather line names Cloud-Sea Cliff in Azure Peak against here, durations joined by "and").
## WU-359: `--hint-shot` also writes sheet_member_<size>.png (Azure Cloud Inner Disciple, 7400 lifetime contribution, 402 spent: the sheet reads "Contribution: 6998 to spend (lifetime 7400)").
## WU-355: `--hint-shot` also writes hint_duty_covers_/hint_duty_skips_<size>.png (Inner Disciple at duty 18/30, 3 days left: the line names the Herb Hall tithe "covers it", else "skips this month's stipend").
## WU-357: `--hint-shot` also writes hint_trial_no_style_<size>.png (Foundation Peak, no combat technique, trial open: advice says "learn a combat technique", never "practise").
## WU-356: `--hint-shot` also writes hint_missions_last_stage_<size>.png (Qi Refining last stage, missions too dangerous, style mastered: the mission line says break through).
## WU-353: `--hint-shot` also writes hint_practice_target_<size>.png (Inner Disciple, Foundation Peak, Iron Fist 2: trial advice says "to level N (now 2)").
## WU-369: `--help-shot` writes help_<topic>_<size>.png for every help page (long ones scroll in a focusable ScrollContainer).
## WU-367: `--hint-shot` also writes pill_rank_gate_/pill_rank_open_<size>.png (Foundation Peak Inner Disciple, 6998 contribution: no hint, goal or breakthrough text says "As Elder"; QR8 Outer Disciple: the Foundation pill line still says "As Inner Disciple you could claim it").
## WU-362: `--hint-shot` also writes sect_join_prompt_<size>.png (rogue QR3 at the Azure Cloud hall with the join prompt open: the description lists the membership perks and fits the viewport).
## WU-387: `--hint-shot` also writes hint_method_first_<size>.png (Azure Cloud Inner Disciple, Foundation Early, no method/armor, 1000 contribution: the first HUD hint starts "Your sect treasury hands out the").
## WU-389: `--hint-shot` also writes journal_core_pill_rank_<size>.png (Azure Cloud Inner Disciple, Foundation Peak, 717 stones, 4000 contribution: Goals ends "As Core Disciple you could claim it for N contribution.").
## WU-380: `--hint-shot` also writes journal_recipe_treasury_<size>.png (Azure Cloud Outer Disciple Alchemist, 500 contribution: Goals reads "Its scroll: claim it from your sect treasury for N contribution.").
## WU-383: `--hint-shot` also writes hint_heal_before_travel_<size>.png (injured Foundation rogue, Azure Peak clinic removed: the far-qi line opens "Heal first, then travel to Azure Peak (...), which has no healer:"; the capped HUD line keeps it; WU-384 asserts it within the first 120 chars).
## WU-381: `--hint-shot` also writes hint_thin_defence_budget_<size>.png (same rogue with the manual price + 10 stones: HUD line still starts with the manual; no armor named costs over 10).
## WU-378: `--hint-shot` also writes hint_thin_defence_local_<size>.png (Foundation rogue in Qingshi, no armor or body art, 1000 stones: the capped HUD line starts "Your defence is thin. Buy Manual: Stone Skin Tempering"; the journal's clan goal names the Waterfall Cave).
## WU-377: hint_rogue_join also asserts the capped HUD line keeps "members gather qi x".
## WU-376: `--hint-shot` also writes hint_injury_far_<size>.png (rogue at Misty Forest, internal injury, 5 stones: a hint names the nearest clinic, its trip and "(you have 5)").
## WU-373: `--hint-shot` also writes journal_rank_needs_<size>.png (Inner Disciple, Qi Refining 3, 40 contribution: Goals reads "Become Core Disciple: earn 3000 contribution (you have 40) and reach Foundation Establishment.").
## WU-366: `--hint-shot` also writes journal_clan_goal_<size>.png (rogue QR8, no abode, 120 stones: Goals reads "Found a clan: reach Foundation Establishment, claim an abode as its seat and gather 500 spirit stones (you have 120).").
## WU-398: `--hint-shot` also writes journal_core_pill_trial_/hint_sell_keeps_order_<size>.png (Deadly Core Disciple trial: the pill goal waits on it; an open Iron Sword order keeps its Iron Essence out of the sell sum); journal_explored_out scrolls to its line.
## WU-391: `--hint-shot` also writes journal_explored_out_/hint_goal_held_pill_/hint_order_urgent_<size>.png (explored-out Next steps line; held-pill odds in the Goal line; duty line then urgent order line).
## WU-374: `--hint-shot` also writes hint_order_doomed_<size>.png (rank-0 Alchemist, one order gathering cannot finish in time plus a meetable one: no hint leads with the doomed order, the journal still says "longer than the order has").
## WU-364: `--hint-shot` also writes journal_goals_realm_/journal_goals_rank_<size>.png (Foundation Early: realm goal names Cloud-Sea Cliff in Azure Peak; Foundation Peak with a hopeless Core Disciple trial: rank goal says "beyond you yet").
## WU-363: `--hint-shot` also writes hint_sect_method_<size>.png (Azure Cloud Inner Disciple, QR5, 1200 contribution: hint names the treasury method, both rates and the Learn-it sentence; short of the cost the sentence is gone).
## WU-361: `--hint-shot` also writes hint_body_art_target_<size>.png (Iron Fist at its typical level, Stone Skin Tempering 1: trial line says "practise Stone Skin Tempering to level N (now 1)", never "practise Iron Fist").
## WU-351: `--hint-shot` also writes hud_contribution_<size>.png (Azure Cloud Inner Disciple, 7773 contribution, 1296 stones).
## WU-365: `--hint-shot` also writes hint_rogue_join_<size>.png (rogue at Qi Refining 8, ~1400 stones: the hint says Azure Cloud Sect members gather qi x1.5 and the capped HUD line keeps "join Azure Cloud Sect").
## WU-350: `--hint-shot` also writes hint_abode_<size>.png (rogue, Qi Refining 5, 400 stones, no abode: journal Next steps names the Waterfall Cave and 300; the capped HUD line keeps the cave's name).
## WU-349: `--hint-shot` also writes hint_heal_treasury_<size>.png (Azure Cloud outer disciple, qi deviation, 5 stones, 300 contribution: HUD line names the Meridian Mending Pill from "your sect treasury", never the Village Clinic).
## WU-345: `--hint-shot` also writes hint_trial_peak_<size>.png (Inner Disciple at Foundation Peak, Iron Fist mastered, no body art or armor: a hint names Stone Skin Tempering, none says grow a stage).
## WU-336: `--hint-shot` also writes hint_thin_treasury_<size>.png (Foundation outer disciple, 100 contribution: thin-defence line names "your sect treasury"; capped HUD line keeps its opening).
## WU-331: `--hint-shot` also writes hint_clinic_short_<size>.png (qi deviation, 19 stones: the capped line keeps "Village Clinic treats it for" and "(you have 19)"; the clinic carries the gold marker).
## WU-297: `--hint-shot` also writes hint_npc_badge_<size>.png (first hint is a Qingshi NPC's pointers line, the NPC-only kind; the gold "!" sits before it).
## WU-289: `--hint-shot` also writes hint_road_marker_/hint_road_menu_/hint_badge_<size>.png (road-out "!", route line "The hint points this way.", clinic badge).
## WU-288: `--hint-shot` also writes hint_best_mission_[journal_]<size>.png ("The best pays N contribution: <mission> (<days>)" on the sect line).
## WU-309: `--hint-shot` also writes hint_long_sect_<size>.png (outer disciple, Qi Refining 1st layer, Escort on cooldown, no herbs; capped sect line keeps the mission name).
## WU-323: `--hint-shot` also writes hint_far_qi_<size>.png (WU-334: also asserts the world-map hint note; rogue, Foundation Early, no qi: "Travel to Azure Peak ..." leads; asserts the capped line, the hinted region and the road marker).
## WU-271: `--hint-shot` also writes hint_trial_[journal_]<size>.png (open sect trial odds, Fights you can win) and hint_sell_armor_[journal_]<size>.png ("Sell your ..." armor line).
## WU-258: `--hint-shot` also writes hint_armor_far_[journal_]<size>.png and hint_empty_fights_journal_<size>.png.
## WU-268: `--hint-shot` also writes hint_long_[journal_]<size>.png (Azure Cloud outer disciple, Qi Refining 1st layer, Iron Fist 1: practice days, far qi, stipend).
## WU-252: `--hint-shot` also writes hint_buy_ingredient_[poor_][journal_]<size>.png and hint_thin_defence_long_[journal_]<size>.png (longest thin-defence line); all fit at 1280x720 and 1280x800. With the injury the HUD panel drops the hint lines by design (_fit_status_panel), so the journal carries them.
## WU-243: `-- --hint-shot` also writes hint_thin_defence_<size>.png / hint_idle_crafter_<size>.png (HUD) and *_journal_<size>.png (Next steps); checked at 1280x720 and 1280x800, nothing clipped.

const CombatBalance := preload("res://tests/sim/combat_balance.gd")
const OUT_DIR := "user://screenshots/screens"
const SETTLE_FRAMES := 6

var world: Node = null
var hud: CanvasLayer = null
var shots: Array[Dictionary] = []  # {name, open: Callable, close: Callable}
var index := 0
var frames := 0
var started := false
var opened := false


func _start() -> void:
	root.get_node("Settings").set("persist", false)  # QA-232: a shot run never touches user://settings.cfg
	started = true
	var gs: Node = root.get_node("GameState")
	if OS.get_cmdline_user_args().has("--workshop-shot"):
		_start_workshop_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--shop-shot"):
		_start_shop_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--goal-shot"):
		_start_goal_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--rankup-shot"):
		_start_rankup_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--craft-shots"):
		_start_craft_shots(gs)
		return
	if OS.get_cmdline_user_args().has("--title") or OS.get_cmdline_user_args().has("--creation"):
		_start_first_screens(gs)
		return
	if OS.get_cmdline_user_args().has("--first-hour"):
		_start_first_hour(gs)
		return
	if OS.get_cmdline_user_args().has("--style-shots"):
		_start_style_shots(gs)
		return
	if OS.get_cmdline_user_args().has("--win-shots"):
		_start_win_shots(gs)
		return
	if OS.get_cmdline_user_args().has("--death-shot"):
		_start_death_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--year-shot"):
		_start_year_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--respawn-shot"):
		_start_respawn_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--artifact-shot"):
		_start_artifact_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--late-realms"):
		_start_late_realms(gs)
		return
	if OS.get_cmdline_user_args().has("--foes-shot"):
		_start_foes_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--debts-shot"):
		_start_debts_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--void-shot"):
		_start_void_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--body-shot"):
		_start_void_shot(gs, "body_integration", "body")
		return
	if OS.get_cmdline_user_args().has("--maha-shot"):
		_start_void_shot(gs, "mahayana", "maha")
		return
	if OS.get_cmdline_user_args().has("--tt-shot"):
		_start_void_shot(gs, "tribulation_transcendence", "tt")
		return
	if OS.get_cmdline_user_args().has("--tt-foes"):
		_start_tt_foes_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--inherit-shot"):
		_start_inherit_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--encounter-shot"):
		_start_encounter_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--rival-shot"):
		_start_rival_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--renown-shot"):
		_start_renown_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--banner-shot"):
		_start_banner_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--hint-shot"):
		_start_hint_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--bounty-shot"):
		_start_bounty_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--clinic-shot"):
		_start_clinic_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--map-shot"):
		_start_map_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--travel-shot"):
		_start_travel_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--techniques-shot"):
		_start_techniques_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--inventory-shot"):
		_start_inventory_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--help-shot"):
		_start_help_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--missions-shot"):
		_start_missions_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--soul-shot"):
		_start_soul_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--late-bag-shot"):
		_start_late_bag_shot(gs)
		return
	if OS.get_cmdline_user_args().has("--breakthrough-shots"):
		_start_breakthrough_shots(gs)
		return
	if OS.get_cmdline_user_args().has("--pill-shot"):
		_start_pill_shot(gs)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.realm_index = gs.data.realm_index_of("foundation_establishment")
	c.stage = 1
	c.age_days = 31 * Calendar.DAYS_PER_YEAR
	c.add_item("spirit_stone", 1800)
	var n := 0
	for item_id: String in gs.data.items:
		c.add_item(item_id, 2)
		n += 1
		if n >= 15:
			break
	# SIM-195: iron_fist and stone_skin at the typical Foundation level (the hints player held Lv 1-2 arts, see SIM-195-result.md), no demonic arts.
	var tech_lv := mini(5, CombatBalance.tech_level(gs.data, c.realm_index))
	for tech_id: String in CombatBalance.TECHNIQUES:
		if gs.data.techniques.has(tech_id):
			Techniques.learn(c, gs.data, tech_id)
			(c.techniques[tech_id] as Dictionary)["level"] = tech_lv
	gs.join_sect("azure_cloud_sect")
	# SIM-203: a Foundation member of this sect holds its treasury method (Azure Cloud Heart Sutra) as the main method.
	if gs.data.techniques.has("azure_cloud_heart_sutra") and Techniques.learn(c, gs.data, "azure_cloud_heart_sutra")["ok"]:
		Techniques.set_main_method(c, gs.data, "azure_cloud_heart_sutra")
	# SIM-192: a member at this stage owns a weapon and armour and holds some qi; `-- --bare` keeps the empty slots and 0 qi.
	if not OS.get_cmdline_user_args().has("--bare"):
		for gear_id: String in ["iron_sword", "iron_scale_armor"]:
			c.add_item(gear_id, 1)
			Equipment.equip(c, gs.data, gear_id)
		c.qi = gs.data.realms[c.realm_index].qi_required(c.stage) * 0.5
	# SIM-206: two pace marks 60 days apart at ~40 qi a day, so the sheet shows the recent-pace forecast.
	c.qi_earned_total = 2400.0
	c.qi_pace_marks = [[int(root.get_node("GameClock").total_days) - 60, 0.0]]
	for injury_id: String in gs.data.injuries:
		Injuries.inflict(c, gs.data, injury_id)
		break
	var spouse := Npcs.spawn(gs.npcs, gs.data, rng, {"gender": "female", "region": gs.current_region, "age_years": 28})
	Family.marry(c, spouse, "wife")
	for k in 2:
		var kid := Npcs.spawn(gs.npcs, gs.data, rng, {"age_years": 4 + k * 3, "region": gs.current_region, "surname": c.surname})  # WU-564: the father's surname, as Children.gd gives it
		kid.parents = [c.id, spouse.id] as Array[String]
		c.children.append(kid.id)
	_add_week_data(gs, c)
	for i in 30:
		root.get_node("EventBus").post("Message %d: a line of news that is long enough to wrap across the log panel." % i)
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	_build_shots(gs)


## GFX-048: `-- --title` / `-- --creation` shoot the main menu (title.png) and character creation (creation.png).
func _start_first_screens(gs: Node) -> void:
	var holder := Node.new()
	root.add_child(holder)
	var args := OS.get_cmdline_user_args()
	if args.has("--title"):
		shots.append({"name": "title", "open": func() -> void:
			holder.add_child(load("res://src/ui/main_menu.tscn").instantiate()), "close": func() -> void:
			holder.get_child(0).queue_free()})
	if args.has("--creation"):
		shots.append({"name": "creation", "open": func() -> void:
			(load("res://src/ui/character_creation.gd") as GDScript).set("fixed_seed", 7)
			holder.add_child(load("res://src/ui/character_creation.tscn").instantiate()), "close": func() -> void:
			holder.get_child(0).queue_free()})


## WU-116: the first hour of a fresh character, in the order a new player meets it.
func _start_first_hour(gs: Node) -> void:
	var creation: Control = load("res://src/ui/character_creation.tscn").instantiate()
	root.add_child(creation)
	shots.append({"name": "fh_creation", "open": func() -> void: pass, "close": func() -> void: pass})
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, rng, "male"))
	var end_talk := func() -> void:
		var guard := 0
		while gs.in_dialogue() and guard < 40:
			var view: Dictionary = gs.dialogue_view()
			var pick := 0
			for ch: Dictionary in view.get("choices", []):
				if not bool(ch.get("disabled", false)):
					pick = int(ch["index"])
					break
			gs.choose_dialogue(pick)
			guard += 1
		if hud != null:
			hud.get("_dialogue").close()
			hud.get("_banner").visible = false
	shots.append({"name": "fh_intro_dialogue", "open": func() -> void:
		creation.queue_free()
		world = load("res://src/world/world.tscn").instantiate()
		root.add_child(world)
		hud = world.get_node("HUD"), "close": end_talk})
	shots.append({"name": "fh_hud_after_intro", "open": end_talk, "close": func() -> void: pass})
	shots.append({"name": "fh_elder_mo", "open": func() -> void: gs.start_dialogue("elder_mo"), "close": end_talk})
	shots.append({"name": "fh_merchant_buy", "open": func() -> void: hud.get("_shop").open("Merchant Sun", 0, ["herb", "ore", "beast_material"]), "close": func() -> void: hud.get("_shop").close()})
	shots.append({"name": "fh_explore", "open": func() -> void: gs.explore(), "close": func() -> void:
		hud.get("_encounter").close()
		hud.get("_choice_menu").close()})
	shots.append({"name": "fh_lost_fight", "open": func() -> void:
		gs.fight("mist_wolf")
		hud.get("_combat_report").skip()
		hud.get("_banner").visible = false, "close": func() -> void:
		hud.get("_combat_report").close()
		hud.get("_respawn").close()})
	shots.append({"name": "fh_journal", "open": func() -> void: hud.get("_screens")["toggle_journal"].open(), "close": func() -> void: hud.get("_screens")["toggle_journal"].close()})
	# WU-246: the workshop menu, the Merchant Sun, the journal sections and the mission board as a fresh
	# Qingshi character sees them on day 1 and after the first month (named fh_<what>_<day1|month1>_<size>.png).
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	var clock: Node = root.get_node("GameClock")
	# The HUD only exists once fh_intro_dialogue has opened, so the screens are looked up on first use.
	var ui := {}
	var ensure := func() -> void:
		if ui.has("journal"):
			return
		ui["journal"] = hud.get("_screens")["toggle_journal"]
		ui["menu"] = hud.get("_choice_menu")
		ui["board"] = hud.get("_mission_board")
		ui["shop"] = hud.get("_shop")
		var stack: Array[Node] = [world]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			stack.append_array(node.get_children())
			if node.get_script() != null and String(node.get_script().resource_path).ends_with("workshop.gd"):
				ui["workshop"] = node
		assert(ui.has("workshop"), "no workshop in the starting region")
	var journal_at := func(heading: String) -> void:
		ensure.call()
		hud.get("_banner").visible = false
		ui["journal"].open()
		for _i in 4:
			await root.get_tree().process_frame
		# The journal is one RichTextLabel: scroll to the paragraph holding the section heading.
		var text: RichTextLabel = ui["journal"].get("_text")
		var lines := text.get_parsed_text().split("\n")
		var at := lines.find(heading)
		assert(at >= 0, "journal has no section " + heading)
		ui["journal"].get("_scroll").scroll_vertical = int(text.get_paragraph_offset(at))
	var month_start := func() -> void:
		clock.total_days = Calendar.DAYS_PER_MONTH
		# By month one the newcomer has taken up Alchemy at the village workshop and has an order posted.
		gs.player.professions["alchemist"] = {"rank": 0, "xp": 0.0}
		gs.call("_commissions_month", "alchemist")
		root.get_node("EventBus").player_changed.emit()
	for phase: String in ["day1", "month1"]:
		var tag := "%s_%s" % [phase, size_tag]
		shots.append({"name": "fh_workshop_%s" % tag, "open": func() -> void:
			ensure.call()
			if phase == "month1":
				month_start.call()
			hud.get("_banner").visible = false
			ui["menu"].open_for(ui["workshop"]), "close": func() -> void: ui["menu"].close()})
		shots.append({"name": "fh_shop_%s" % tag, "open": func() -> void:
			ensure.call()
			hud.get("_banner").visible = false
			ui["shop"].open("Merchant Sun", 0, ["herb", "ore", "equipment", "manual"])
			ui["shop"]._set_category("All"), "close": func() -> void: ui["shop"].close()})
		for heading: String in ["First goals", "Next steps", "Commissions"]:
			if heading == "Commissions" and phase == "day1":
				continue  # no order is posted until the first month
			shots.append({"name": "fh_journal_%s_%s" % [heading.to_lower().replace(" ", "_"), tag], "open": journal_at.bind(heading), "close": func() -> void: ui["journal"].close()})
		shots.append({"name": "fh_board_%s" % tag, "open": func() -> void:
			ensure.call()
			hud.get("_banner").visible = false
			ui["board"].open(), "close": func() -> void: ui["board"].close()})


## WU-132: a character who knows one fighting style, in the village, then the screens around a win.
func _start_win_shots(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.add_item("spirit_stone", 300)
	c.age_days = 30 * Calendar.DAYS_PER_YEAR
	c.realm_index = 1
	c.stage = 1
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var end_talk := func() -> void:
		var guard := 0
		while gs.in_dialogue() and guard < 40:
			gs.choose_dialogue(0)
			guard += 1
		hud.get("_dialogue").close()
		hud.get("_banner").visible = false
	end_talk.call()
	var hide_banner := func() -> void: hud.get("_banner").visible = false
	shots.append({"name": "ws_hud_merchant_mark", "open": hide_banner, "close": func() -> void: pass})
	var journal: Control = hud.get("_screens")["toggle_journal"]
	var open_journal_end := func() -> void:
		journal.open()
		journal.get("_scroll").set_deferred("scroll_vertical", 100000)
	shots.append({"name": "ws_journal_no_style", "open": open_journal_end, "close": journal.close})
	shots.append({"name": "ws_hud_fair_fight", "open": func() -> void:
		Techniques.learn(c, gs.data, "iron_fist")
		root.get_node("EventBus").player_changed.emit()
		hide_banner.call(), "close": func() -> void: pass})
	shots.append({"name": "ws_journal_fair_fights", "open": open_journal_end, "close": journal.close})
	var board: Control = hud.get("_mission_board")
	shots.append({"name": "ws_mission_board", "open": func() -> void:
		gs.join_sect("azure_cloud_sect")
		hide_banner.call()
		board.open(), "close": board.close})
	var ground: Node = load("res://src/world/interactables/inheritance_grounds.gd").new()
	ground.display_name = "Founder's Old Well"
	var menu: Control = hud.get("_choice_menu")
	shots.append({"name": "ws_inheritance_menu", "open": func() -> void: menu.open_for(ground), "close": menu.close})
	var shop: Control = hud.get("_shop")
	shots.append({"name": "ws_shop_manual", "open": func() -> void:
		shop.open("Merchant Sun", 0, ["herb", "ore", "beast_material", "scripture", "manual"])
		shop._set_category("Manuals & Scrolls"), "close": shop.close})


## WU-145: the breakthrough window in three states.
func _start_breakthrough_shots(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.age_days = 30 * Calendar.DAYS_PER_YEAR
	c.realm_index = 1
	var realm: RealmDef = gs.data.realms[1]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	c.add_item("spirit_stone", 120)
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var win: Control = hud.get("_breakthrough")
	var hide_banner := func() -> void: hud.get("_banner").visible = false
	shots.append({"name": "bs_a_no_pill", "open": func() -> void:
		hide_banner.call()
		win.open(), "close": win.close})
	shots.append({"name": "bs_b_pill", "open": func() -> void:
		c.add_item("foundation_establishment_pill", 1)
		hide_banner.call()
		win.open(), "close": win.close})
	shots.append({"name": "bs_c_pill_lessons", "open": func() -> void:
		c.breakthrough_failures = 3
		hide_banner.call()
		win.open(), "close": win.close})
	# GFX-258: the stage mid-attempt, success flash and failure burst.
	for outcome in [true, false]:
		var ok: bool = outcome
		shots.append({"name": "bs_stage_success" if ok else "bs_stage_fail", "open": func() -> void:
			hide_banner.call()
			win.open()
			var st: BreakthroughStage = win.get("_stage")
			st.debug_set_phase(1.0 if ok else 1.1, ok), "close": win.close})
	# GFX-260: the realm card with the risen stage, and the failed-gate card.
	var card: Control = hud.get("_realm_card")
	shots.append({"name": "realm_card_staged", "open": func() -> void:
		hide_banner.call()
		card.call("open", "Foundation Establishment", gs.data.realms[2].description, "Lifespan +50 years", ["Alchemy is open to you."], "", PlayerLook.of(c, gs.data), 1), "close": card.close})
	shots.append({"name": "breakthrough_failed", "open": func() -> void:
		c.breakthrough_failures = 1  # QA-249: the real FOUND-003 lesson line, not a hard-coded one
		hide_banner.call()
		card.call("open_failed", "Foundation Establishment", ["Qi lost: 400 of 1000.", "Injury: Qi Deviation.", gs._failure_lesson_line()], PlayerLook.of(c, gs.data), 2), "close": card.close})
	# WU-400: the heart vision above the Attempt button.
	shots.append({"name": "breakthrough_vision", "open": func() -> void:
		c.add_item("spirit_stone", 0)
		c.heart_seen_realm = 0
		c.attributes["comprehension"] = 12
		hide_banner.call()
		win.open(), "close": win.close})
	# WU-333: an Azure Cloud Inner Disciple (rank 1) with 300 contribution is told to claim the pill, not buy it.
	var saved := {}
	shots.append({"name": "bs_d_sect_claim", "open": func() -> void:
		saved["sect"] = c.sect.duplicate()
		saved["inventory"] = c.inventory.duplicate()
		saved["failures"] = c.breakthrough_failures
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 300, "spent": 0}
		c.inventory = {}
		c.add_item("spirit_stone", 40)
		c.breakthrough_failures = 0
		hide_banner.call()
		win.open(), "close": func() -> void:
		var label: Label = win.get("_hint")
		var inside: bool = label.size.y > 0.0 and win.get_global_rect().encloses(label.get_global_rect())
		if not label.text.contains("Claim a Foundation Establishment Pill") or label.text.contains("stones") or not inside:
			push_error("WU-333: sect claim hint wrong or clipped (inside=%s, panel=%s, label=%s): %s" % [inside, win.get_global_rect(), label.get_global_rect(), label.text])
			quit(1)
		win.close()
		c.sect = saved["sect"]
		c.inventory = saved["inventory"]
		c.breakthrough_failures = saved["failures"]})
	# WU-757: a ~30-in-100 attempt with no pill shows the risk line plus SIM-238's patience line.
	var patience_saved := []
	shots.append({"name": "bs_e_patience", "open": func() -> void:
		patience_saved.append_array([c.breakthrough_bonus, c.inventory.duplicate(), c.breakthrough_pill])
		c.inventory = {}
		c.breakthrough_pill = ""
		c.breakthrough_bonus = -0.13
		hide_banner.call()
		win.open(), "close": func() -> void:
		var patience: String = Guidance.breakthrough_patience_line(c, gs.data)
		if not patience.begins_with("A long shot"):
			push_error("WU-757: no patience line in the shot: " + patience)
			quit(1)
		win.close()
		c.breakthrough_bonus = patience_saved[0]
		c.inventory = patience_saved[1]
		c.breakthrough_pill = patience_saved[2]})
	# WU-367: GUIDE-170's rank clause. (a) Azure Cloud Inner Disciple at Foundation Peak with 6998 contribution: the Core Forming
	# Pill is named but no text offers "As Elder" (the rank is out of reach before the breakthrough). (b) Outer Disciple at
	# Qi Refining 9th Layer: the Foundation pill line still says "As Inner Disciple you could claim it".
	var rank_saved := {}
	var rank_save := func() -> void:
		rank_saved["sect"] = c.sect.duplicate()
		rank_saved["inventory"] = c.inventory.duplicate()
		rank_saved["realm"] = c.realm_index
		rank_saved["stage"] = c.stage
		rank_saved["qi"] = c.qi
		rank_saved["failures"] = c.breakthrough_failures
	var rank_restore := func() -> void:
		win.close()
		c.sect = rank_saved["sect"]
		c.inventory = rank_saved["inventory"]
		c.realm_index = rank_saved["realm"]
		c.stage = rank_saved["stage"]
		c.qi = rank_saved["qi"]
		c.breakthrough_failures = rank_saved["failures"]
	shots.append({"name": "pill_rank_gate_peak", "open": func() -> void:
		rank_save.call()
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = gs.data.realms[c.realm_index].stage_count() - 1
		c.qi = gs.data.realms[c.realm_index].qi_required(c.stage)
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 6998, "spent": 0}
		c.inventory = {}
		c.add_item("spirit_stone", 40)
		c.breakthrough_failures = 0
		hide_banner.call()
		win.open()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		var texts: Array = [String((win.get("_hint") as Label).text), "\n".join(Guidance.goals(c, gs.data, gs.world_flags, gs.clan, 1.0, gs.current_region, int(root.get_node("GameClock").total_days))), "\n".join(Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor))]
		print("pill-rank-gate peak: ", texts)
		assert(String(texts[0]).contains("Core Forming Pill") or String(texts[1]).contains("Core Forming Pill"), "Core Forming Pill not named: " + str(texts))
		for t: String in texts:
			assert(not t.contains("As Elder"), "text offers the Elder rank: " + t), "close": rank_restore})
	shots.append({"name": "pill_rank_gate_outer", "open": func() -> void:
		rank_save.call()
		c.realm_index = 1
		c.stage = gs.data.realms[1].stage_count() - 1
		c.qi = gs.data.realms[1].qi_required(c.stage)
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 300, "spent": 0}
		c.inventory = {}
		c.add_item("spirit_stone", 40)
		c.breakthrough_failures = 0
		hide_banner.call()
		win.open()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		var hint_text: String = (win.get("_hint") as Label).text
		print("pill-rank-gate outer: ", hint_text)
		assert(hint_text.contains("As Inner Disciple you could claim it"), "outer disciple lacks the rank clause: " + hint_text), "close": rank_restore})


## WU-226: C-147's Great Vehicle Pills in the breakthrough window, and the HUD hint with no pill.
func _start_pill_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.age_days = 300 * Calendar.DAYS_PER_YEAR
	c.realm_index = gs.data.realm_index_of("body_integration")
	var realm: RealmDef = gs.data.realms[c.realm_index]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	c.inventory = {}
	root.get_node("Settings").call("set_value", "hud_hints", 3)
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var win: Control = hud.get("_breakthrough")
	var hint_text := func() -> String:
		return (hud.get("_hint") as Label).text
	shots.append({"name": "pill_a_window", "open": func() -> void:
		c.add_item("mahayana_pill", 1)
		c.add_item("flawless_mahayana_pill", 1)
		hud.get("_banner").visible = false
		win.open(), "close": win.close})
	shots.append({"name": "pill_b_hint", "open": func() -> void:
		c.inventory = {}
		root.get_node("EventBus").player_changed.emit()
		# WU-231: player_changed can raise a Milestone banner; hide it one frame later so the hint panel is clear.
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		print("pill-shot hint: ", hint_text.call())
		print("pill-shot saving: ", Guidance.pill_saving_goal(c, gs.data), " | source: ", Guidance.pill_source_goal(c, gs.data)), "close": func() -> void: pass})
	# WU-240: C-157's Heavenly Tribulation Pills for a Mahayana Peak player at full qi: the window with both, then the no-pill hint.
	var to_mahayana := func() -> void:
		c.realm_index = gs.data.realm_index_of("mahayana")
		var maha: RealmDef = gs.data.realms[c.realm_index]
		c.stage = maha.stage_count() - 1
		c.qi = maha.qi_required(c.stage)
		c.inventory = {}
	shots.append({"name": "tt_pill_a_window", "open": func() -> void:
		to_mahayana.call()
		c.add_item("tribulation_transcendence_pill", 1)
		c.add_item("flawless_tribulation_transcendence_pill", 1)
		hud.get("_banner").visible = false
		win.open(), "close": win.close})
	shots.append({"name": "tt_pill_b_hint", "open": func() -> void:
		to_mahayana.call()
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		print("tt-pill-shot hint visible=", (hud.get("_hint") as Label).visible, ": ", hint_text.call())
		print("tt-pill-shot saving: ", Guidance.pill_saving_goal(c, gs.data), " | source: ", Guidance.pill_source_goal(c, gs.data)), "close": func() -> void: pass})


## WU-201: the crafting screen for every workshop craft, a rank-0 player one ingredient short.
func _start_workshop_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	Commissions.roll(c, gs.data, rng, int(root.get_node("GameClock").total_days))
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var workshop: Node = null
	var stack: Array[Node] = [world]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children())
		if node.get_script() != null and String(node.get_script().resource_path).ends_with("workshop.gd"):
			workshop = node
	var menu: Control = hud.get("_choice_menu")
	shots.append({"name": "workshop_menu", "open": func() -> void:
		hud.get("_banner").visible = false
		menu.open_for(workshop), "close": menu.close})
	# Focus on "Odd jobs as Alchemist" so its pay description line shows.
	shots.append({"name": "workshop_menu_odd_jobs", "open": func() -> void:
		hud.get("_banner").visible = false
		menu.open_for(workshop)
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		for b: Node in menu.find_children("*", "Button", true, false):
			if (b as Button).text.begins_with("Odd jobs as"):
				(b as Button).grab_focus(), "close": menu.close})
	# WU-214: the journal's Commissions entries with GUIDE-052's "Needs <item>: <where>." (nothing in the pack).
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": "workshop_journal_commissions", "open": func() -> void:
		journal.open()
		journal.get("_scroll").set_deferred("scroll_vertical", 100000), "close": journal.close})
	# WU-224: the order button for the longest-named recipe output (word-boundary cut from WU-219).
	shots.append({"name": "workshop_menu_long_order", "open": func() -> void:
		var best: Dictionary = {}
		for rid: String in gs.data.recipes:
			var rec: Dictionary = gs.data.recipes[rid]
			var iname := String(gs.data.items[String(rec["output"]["item"])].name)
			if best.is_empty() or iname.length() > String(best["name"]).length():
				best = {"name": iname, "recipe": rec}
		var item_id := String(best["recipe"]["output"]["item"])
		var today := int(root.get_node("GameClock").total_days)
		var p: CharacterData = gs.player
		p.commissions.clear()
		p.commissions.append({"profession": String(best["recipe"].get("profession", "alchemist")), "recipe": String(best["recipe"]["id"]),
			"item": item_id, "count": 12, "reward": 1234, "xp": 150.0, "due_day": today + 40})
		print("WU-224 label: ", Commissions.short_label(p, gs.data, p.commissions[0], today))
		hud.get("_banner").visible = false
		menu.open_for(workshop), "close": menu.close})
	# WU-233: PROF-014's gathering estimate, the longest real due-soon line with and without "longer than the order has".
	var hint_label: Label = hud.get("_hint")
	for variant: Array in [["estimate_within", 14], ["estimate_over", 3]]:
		var order := _longest_estimate_order(gs, int(variant[1]))
		if order.is_empty():
			continue
		var vname := String(variant[0])
		shots.append({"name": "workshop_hint_" + vname, "open": func() -> void:
			var p: CharacterData = gs.player
			p.commissions.clear()
			p.commissions.append(order.duplicate())
			p.inventory.clear()
			p.add_item("spirit_stone", 9999)  # rich enough that the odd-jobs hint stands down
			p.realm_index = maxi(p.realm_index, 2)  # past the newcomer hints, which would outrank the order line
			_set_all_ranks(gs, 2)  # the herb hint fades at CRAFT_HINT_MAX_RANK (2), leaving the order line first
			root.get_node("Settings").call("set_value", "hud_hints", 3)
			hud.get("_banner").visible = false
			root.get_node("EventBus").player_changed.emit()
			print("WU-233 hint (%s): %s" % [vname, hint_label.text])
			assert(hint_label.text.contains("of gathering"), "estimate not in hint: " + hint_label.text), "close": func() -> void: pass})
		shots.append({"name": "workshop_journal_" + vname, "open": func() -> void:
			var p: CharacterData = gs.player
			p.commissions.clear()
			p.commissions.append(order.duplicate())
			p.inventory.clear()
			journal.open()
			journal.get("_scroll").set_deferred("scroll_vertical", 100000), "close": journal.close})


func _set_all_ranks(gs: Node, rank: int) -> void:
	for prof_id: String in gs.data.professions:
		gs.player.professions[prof_id] = {"rank": rank, "xp": 0.0}


## WU-233: the commission with the longest "Needs ..." line that carries a gathering estimate, due in `due_in` days
## (3 is shorter than any gathering time, so it reads "longer than the order has").
func _longest_estimate_order(gs: Node, due_in: int) -> Dictionary:
	var today := int(root.get_node("GameClock").total_days)
	var c: CharacterData = gs.player
	var saved: Array = c.commissions.duplicate(true)
	var saved_inv: Dictionary = c.inventory.duplicate(true)
	var saved_profs: Dictionary = c.professions.duplicate(true)
	_set_all_ranks(gs, 2)
	var best: Dictionary = {}
	var best_len := 0
	for rid: String in gs.data.recipes:
		var rec: Dictionary = gs.data.recipes[rid]
		var item_id := String(rec["output"]["item"])
		for count in range(1, 13):
			var entry := {"profession": String(rec.get("profession", "alchemist")), "recipe": rid, "item": item_id, "count": count,
				"reward": 1234, "xp": 150.0, "due_day": today + due_in}
			c.commissions.clear()
			c.commissions.append(entry)
			c.inventory.clear()
			var line := Commissions.due_soon_hint(c, gs.data, gs.current_region, today)
			if line.contains("of gathering") and line.contains("longer than the order has") == (due_in <= 3) and line.length() > best_len:
				best_len = line.length()
				best = entry
	c.commissions = saved
	c.inventory = saved_inv
	c.professions = saved_profs
	print("WU-233 longest (due in %d): %d chars %s" % [due_in, best_len, best.get("recipe", "none")])
	return best


## WU-216: the rank-up lines in the message log, longest title + line pair of any craft and rank.
func _start_rankup_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	var best_prof := ""
	var best_rank := 1
	var best_len := 0
	for prof_id: String in gs.data.professions:
		for r in range(1, Professions.max_rank(gs.data) + 1):
			c.professions[prof_id] = {"rank": r, "xp": 0.0}
			var text: String = "You are now %s! %s" % [Text.a(Professions.rank_title(c, gs.data, prof_id)), Professions.rank_up_line(c, gs.data, prof_id)]
			if text.length() > best_len:
				best_len = text.length()
				best_prof = prof_id
				best_rank = r
	c.professions.clear()
	print("longest rank-up: %s rank %d (%d chars)" % [best_prof, best_rank, best_len])
	c.professions[best_prof] = {"rank": best_rank, "xp": 0.0}
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	gs.call("_post_rank_up", best_prof)
	var log_screen: Control = hud.get("_screens")["toggle_message_log"]
	shots.append({"name": "rankup_hud", "open": func() -> void: hud.get("_banner").visible = false, "close": func() -> void: pass})
	shots.append({"name": "rankup_log", "open": func() -> void: log_screen.open(), "close": log_screen.close})


## WU-222: the journal's goals with the longest "Next recipe: ..." line of any craft at rank 1.
func _start_goal_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	var today := int(root.get_node("GameClock").total_days)
	var best_prof := ""
	var best_len := 0
	for prof_id: String in gs.data.professions:
		c.professions.clear()
		c.professions[prof_id] = {"rank": 1, "xp": 0.0}
		var line := Guidance.next_recipe_line(c, gs.data, prof_id, gs.current_region, today)
		if line.length() > best_len:
			best_len = line.length()
			best_prof = prof_id
	c.professions.clear()
	c.professions[best_prof] = {"rank": 1, "xp": 0.0}
	c.realm_index = 2  # past the first goals, so the "Goals" section shows
	print("longest next-recipe line: %s (%d chars): %s" % [best_prof, best_len, Guidance.next_recipe_line(c, gs.data, best_prof, gs.current_region, today)])
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": "goal_journal", "open": func() -> void:
		hud.get("_banner").visible = false
		journal.open(), "close": journal.close})
	# Scroll to the "Goals" heading so its "Next recipe: ..." line shows.
	shots.append({"name": "goal_journal_end", "open": func() -> void:
		hud.get("_banner").visible = false
		journal.open()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		for l: Node in journal.find_children("*", "Label", true, false):
			if (l as Label).text == "Goals":
				journal.get("_scroll").set_deferred("scroll_vertical", int((l as Label).position.y)), "close": journal.close})


func _start_craft_shots(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var screen: Control = hud.get("_crafting")
	for prof_id: String in ["alchemist", "blacksmith", "talisman_master", "array_master", "beast_tamer"]:
		shots.append({"name": "craft_" + prof_id, "open": func() -> void:
			hud.get("_banner").visible = false
			c.professions[prof_id] = {"rank": 0, "xp": 0.0}
			c.inventory = {}
			var ids := Alchemy.known_recipes(c, gs.data, prof_id)
			if not ids.is_empty():
				# Hold every ingredient but one so the "grows at" line shows.
				var ingredients: Dictionary = gs.data.recipes[ids[0]]["ingredients"]
				var keys := ingredients.keys()
				for k in keys.size() - 1:
					c.add_item(keys[k], int(ingredients[keys[k]]))
			screen.open(prof_id)
			if not ids.is_empty():
				screen.call("_select", ids[0]), "close": screen.close})


## WU-163: journal and character sheet for a Foundation Establishment Peak and a Core Formation Early character.
## WU-859: append `-- --foes-shot` for the journal's Foes page of a Qi Refining character (foes_journal.png).
func _start_foes_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.realm_index = 1
	c.wins_by_foe = {"wild_boar": 3, "mist_wolf": 2}
	c.losses_by_foe = {"mist_wolf": 1, "crag_goat": 1}
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": "foes_journal", "open": func() -> void:
		journal.open()
		journal.set_page("foes"), "close": journal.close})


func _start_late_realms(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.age_days = 45 * Calendar.DAYS_PER_YEAR
	c.add_item("spirit_stone", 900)
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	var sheet: Control = hud.get("_screens")["toggle_character_sheet"]
	var hide_banner := func() -> void: hud.get("_banner").visible = false
	LifeStats.add(c, "rival_bouts_won", 2)
	LifeStats.add(c, "rival_bouts_lost", 1)
	# WU-172: a met rival elsewhere, with a bout record and a grudge, so the sheet's longest line shows.
	var rival_region: String = "qingshi_village"
	for rid: String in gs.data.regions.keys():
		if rid != gs.current_region:
			rival_region = rid
			break
	var rival: CharacterData = Rivals.spawn(c, gs.npcs, gs.data, rng, rival_region)
	gs.world_flags[Rivals.FIRST_MEETING_FLAG] = true
	gs.world_flags[Rivals.BOUTS_WON_FLAG] = 2
	gs.world_flags[Rivals.BOUTS_LOST_FLAG] = 1
	gs.npc_favor[rival.id] = -3
	Karma.add_grudge(c, gs.data, rival.id, 5)  # below grudge_words[1]: the Rival line reads "a slight"
	# WU-183: one grateful NPC (gratitude 50, favor 0) and one grudge holder (grudge 20) for the People list.
	var extras: Array = []
	for nid: String in gs.npcs.keys():
		var other: CharacterData = gs.npcs[nid]
		if nid != rival.id and other.alive and not c.parents.has(nid) and not c.spouses.has(nid):
			extras.append(nid)
		if extras.size() == 2:
			break
	if extras.size() == 2:
		Karma.add_gratitude(c, gs.data, extras[0], 50)
		Karma.add_grudge(c, gs.data, extras[1], 20)
	for spec: Array in [["fe_peak", "foundation_establishment", -1], ["cf_early", "core_formation", 0]]:
		var realm_index: int = gs.data.realm_index_of(spec[1])
		var stage: int = int(spec[2])
		if stage < 0:
			stage = gs.data.realms[realm_index].stage_count() - 1
		var setup := func() -> void:
			gs.world_flags[Guidance.beat_realm_flag("foundation_establishment")] = true
			if spec[0] == "cf_early":
				gs.world_flags[Guidance.beat_realm_flag("core_formation")] = true
			c.realm_index = realm_index
			c.stage = stage
			c.qi = gs.data.realms[realm_index].qi_required(stage)
			rival.realm_index = realm_index
			rival.stage = stage
			hide_banner.call()
		shots.append({"name": "lr_%s_journal" % spec[0], "open": func() -> void:
			setup.call()
			journal.open(), "close": journal.close})
		shots.append({"name": "lr_%s_sheet" % spec[0], "open": func() -> void:
			setup.call()
			sheet.open(), "close": sheet.close})
		shots.append({"name": "lr_%s_sheet_end" % spec[0], "open": func() -> void:
			setup.call()
			sheet.open()
			sheet.get("_scroll").set_deferred("scroll_vertical", 100000), "close": sheet.close})


## WU-180: the journal's newest lines: Debts and grudges, and an inheritance close to its deadline.
func _start_debts_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	var clock: Node = root.get_node("GameClock")
	# village_founder_well has deadline_years 12: three months before it.
	clock.total_days = 12 * Calendar.DAYS_PER_YEAR - 3 * Calendar.DAYS_PER_MONTH
	c.age_days = 16 * Calendar.DAYS_PER_YEAR
	var names := ["Ayla the Herbalist", "Old Bo the Ferryman", "Han Wen of the Iron Hall"]
	for i in names.size():
		var npc := CharacterData.new()
		npc.id = "shot_npc_%d" % i
		npc.name = names[i]
		npc.home_region = gs.current_region
		gs.npcs[npc.id] = npc
	Karma.add_gratitude(c, gs.data, "shot_npc_0", 70)
	Karma.add_gratitude(c, gs.data, "shot_npc_1", 45)
	Karma.add_grudge(c, gs.data, "shot_npc_2", 60)
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": "debts_journal", "open": func() -> void: journal.open(), "close": journal.close})
	shots.append({"name": "debts_journal_end", "open": func() -> void:
		journal.open()
		journal.get("_scroll").set_deferred("scroll_vertical", 100000), "close": journal.close})


## WU-225: the Hollow of the Unbroken Body (marrow_throne_hollow) at its first trial, then at the missed Constitution gate.
func _start_inherit_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.age_days = 300 * Calendar.DAYS_PER_YEAR
	# WU-232: the second case is C-152's Mahayana Sutra Barge, with comprehension 28 missed.
	var cases: Array[Dictionary] = [
		{"id": "marrow_throne_hollow", "realm": "body_integration", "attr": "constitution", "tag": "Unbroken Body",
			"name": "Hollow of the Unbroken Body", "prefix": "inherit", "steps": [["", 0], ["_gate", 1]]},
		{"id": "great_vehicle_sutra_barge", "realm": "mahayana", "attr": "comprehension", "tag": "Sutra Barge",
			"name": "Sutra Barge of the Great Vehicle", "prefix": "inherit_maha", "steps": [["_gate", 1]]},
		# WU-241: C-158's Terrace of the Last Stair (Tribulation Transcendence, azure_peak).
		{"id": "last_stair_lightning_terrace", "realm": "tribulation_transcendence", "attr": "comprehension", "tag": "Last Stair",
			"name": "Terrace of the Last Stair", "prefix": "inherit_trib", "steps": [["", 0], ["_gate", 1]]},
	]
	var first_def: Dictionary = gs.data.inheritances[cases[0]["id"]]
	root.get_node("GameClock").total_days = Inheritances.appears_day(first_def) + 2 * Calendar.DAYS_PER_YEAR
	gs.current_region = String(first_def["region"])
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	var menu: Control = hud.get("_choice_menu")
	for case: Dictionary in cases:
		var id: String = case["id"]
		var def: Dictionary = gs.data.inheritances[id]
		var ground: Node = load("res://src/world/interactables/inheritance_grounds.gd").new()
		ground.display_name = case["name"]
		for step: Array in case["steps"]:
			var suffix: String = step[0]
			var cleared: int = step[1]
			var prefix: String = case["prefix"]
			shots.append({"name": prefix + "_menu" + suffix, "open": func() -> void:
				c.realm_index = gs.data.realm_index_of(case["realm"])
				c.stage = 0
				c.attributes[case["attr"]] = 10
				root.get_node("GameClock").total_days = Inheritances.appears_day(def) + 2 * Calendar.DAYS_PER_YEAR
				gs.current_region = String(def["region"])
				c.trial_progress[id] = cleared
				hud.get("_banner").visible = false
				menu.open_for(ground), "close": menu.close})
			shots.append({"name": prefix + "_journal" + suffix, "open": func() -> void:
				c.trial_progress[id] = cleared
				journal.open()
				journal.get("_scroll").set_deferred("scroll_vertical", 100000)
				var opps: Array[Dictionary] = []
				Guidance._opportunity_entries(opps, c, gs.data, gs.world_flags, root.get_node("GameClock").total_days, gs.current_region)
				for o: Dictionary in opps:
					if String(o.get("text", "")).contains(case["tag"]):
						print("inherit-shot journal: ", o.get("text", "")), "close": journal.close})


## WU-207: the journal with a met rival a realm ahead, calm and then bitter.
func _start_rival_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	var rival := CharacterData.new()
	rival.id = "shot_rival"
	rival.name = "Murong Xuanming of the Iron Hall"
	rival.home_region = gs.current_region
	rival.realm_index = c.realm_index + 1
	rival.alive = true
	gs.npcs[rival.id] = rival
	c.rival = rival.id
	gs.world_flags[Rivals.FIRST_MEETING_FLAG] = true
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": "rival_journal", "open": func() -> void:
		journal.open()
		journal.get("_scroll").set_deferred("scroll_vertical", 100000), "close": journal.close})
	shots.append({"name": "rival_journal_bitter", "open": func() -> void:
		Karma.add_grudge(c, gs.data, rival.id, 30)
		journal.open()
		journal.get("_scroll").set_deferred("scroll_vertical", 100000), "close": journal.close})
	# WU-210: a breakthrough brings you level with the rival (RIVAL-020 news in the message log).
	shots.append({"name": "rival_caught_up_log", "open": func() -> void:
		var old_realm := c.realm_index
		c.realm_index += 1
		gs.call("_check_rival_caught_up", old_realm)
		hud.get("_banner").visible = false, "close": func() -> void: pass})
	shots.append({"name": "rival_caught_up_journal", "open": func() -> void:
		journal.open()
		journal.get("_scroll").set_deferred("scroll_vertical", 100000), "close": journal.close})


## WU-184: a Soul Formation Early player, journal and HUD.
func _start_soul_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.age_days = 120 * Calendar.DAYS_PER_YEAR
	c.realm_index = gs.data.realm_index_of("soul_formation")
	c.stage = 0
	c.qi = gs.data.realms[c.realm_index].qi_required(0)
	for realm_id: String in ["foundation_establishment", "core_formation", "nascent_soul"]:
		gs.world_flags[Guidance.beat_realm_flag(realm_id)] = true
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": "soul_hud", "open": func() -> void: hud.get("_banner").visible = false, "close": func() -> void: pass})
	shots.append({"name": "soul_journal", "open": func() -> void: journal.open(), "close": journal.close})
	shots.append({"name": "soul_journal_end", "open": func() -> void:
		journal.open()
		journal.get("_scroll").set_deferred("scroll_vertical", 100000), "close": journal.close})


## GFX-552: append `-- --late-bag-shot` for a Nascent Soul player carrying the late-game herbs: late_bag.png (bag), late_shop_sell.png
## (shop Sell tab) and late_hud_nascent.png (HUD status card with a long realm/stage label, Nascent Soul Middle).
func _start_late_bag_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.age_days = 120 * Calendar.DAYS_PER_YEAR
	c.realm_index = gs.data.realm_index_of("nascent_soul")
	c.stage = 1
	c.inventory = {"spirit_stone": 900}
	for id: String in ["soul_infant_fruit", "lotus_seed_pod", "frostbell_herb", "thousand_year_lingzhi", "nine_leaf_soul_grass",
			"purple_cloud_mushroom", "earth_marrow_fungus", "flame_lotus", "autumn_bog_lily", "misty_fern", "cliff_edelweiss", "marsh_marigold", "spirit_herb"]:
		c.inventory[id] = 4
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var inv: Control = hud.get("_screens")["toggle_inventory"]
	var shop: Control = hud.get("_screens")["shop"] if hud.get("_screens").has("shop") else hud.get("_shop")
	shots.append({"name": "late_bag", "open": func() -> void: inv.open(), "close": inv.close})
	shots.append({"name": "late_shop_sell", "open": func() -> void:
		gs.current_region = "fallen_star_market"
		shop.open("Merchant Sun", 0, ["herb", "ore"])
		shop._set_tab(true), "close": shop.close})
	shots.append({"name": "late_hud_nascent", "open": func() -> void:
		hud.get("_banner").visible = false, "close": func() -> void: pass})


## WU-188: a Void Refinement Early player, journal and HUD.
func _start_void_shot(gs: Node, realm_id: String = "void_refinement", prefix: String = "void") -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.age_days = 300 * Calendar.DAYS_PER_YEAR
	c.realm_index = gs.data.realm_index_of(realm_id)
	c.stage = 0
	c.qi = gs.data.realms[c.realm_index].qi_required(0) if prefix == "void" else gs.data.realms[c.realm_index].qi_required(0) / 2
	for beat_id: String in ["foundation_establishment", "core_formation", "nascent_soul", "soul_formation", "void_refinement"]:
		gs.world_flags[Guidance.beat_realm_flag(realm_id)] = true
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": prefix + "_hud", "open": func() -> void: hud.get("_banner").visible = false, "close": func() -> void: pass})
	shots.append({"name": prefix + "_journal", "open": func() -> void: journal.open(), "close": journal.close})
	shots.append({"name": prefix + "_journal_end", "open": func() -> void:
		journal.open()
		journal.get("_scroll").set_deferred("scroll_vertical", 100000), "close": journal.close})


## WU-242: C-154's longest-named lethal foe at Tribulation Transcendence Early: threat prompt, lost fight, message log.
func _start_tt_foes_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.age_days = 300 * Calendar.DAYS_PER_YEAR
	c.realm_index = gs.data.realm_index_of("tribulation_transcendence")
	c.stage = 0
	var foe_id := "lightning_tithe_sovereign"
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var report: Control = hud.get("_combat_report")
	var log_screen: Control = hud.get("_screens")["toggle_message_log"]
	shots.append({"name": "tt_foe_prompt", "open": func() -> void:
		hud.get("_banner").visible = false
		hud.call("_on_threat_sensed", foe_id), "close": func() -> void:
		hud.get("_choice_menu").close()
		gs.pending_threat = ""})
	shots.append({"name": "tt_foe_report", "open": func() -> void:
		hud.get("_banner").visible = false
		gs.fight(foe_id)
		report.skip(), "close": func() -> void:
		report.close()
		hud.get("_respawn").close()})
	shots.append({"name": "tt_foe_log", "open": func() -> void:
		hud.get("_banner").visible = false
		log_screen.open(), "close": log_screen.close})


## WU-196: renown at the first title and halfway to the second, arrival banner and journal.
func _start_renown_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	var tiers: Array = gs.data.renown["tiers"]
	var first_min := int((tiers[1] as Dictionary)["min"])
	var second_min := int((tiers[2] as Dictionary)["min"])
	Renown.add(c, gs.data, gs.current_region, first_min + (second_min - first_min) / 2)
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": "renown_arrival", "open": func() -> void:
		hud.get("_banner").visible = true
		hud.call("_show_arrival", gs.current_region), "close": func() -> void: pass})
	shots.append({"name": "renown_journal", "open": func() -> void:
		hud.get("_banner").visible = false
		journal.open(), "close": journal.close})
	shots.append({"name": "renown_journal_end", "open": func() -> void:
		journal.open()
		journal.get("_scroll").set_deferred("scroll_vertical", 100000), "close": journal.close})


## WU-197: the HUD with a notice banner up (Goal line and hints visible), and a centred window under one.
func _start_banner_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var banner: Control = hud.get("_banner")
	var journal: Control = hud.get("_screens")["toggle_journal"]
	var show_banner := func() -> void:
		banner.set_held(false)
		banner._queue.clear()
		banner.finish_current()
		banner.announce("Realm: Qi Refining 2nd Layer", "Your qi runs deeper. New: the shop sells manuals.", Color(0.9, 0.78, 0.4), 60.0)
	shots.append({"name": "banner_hud", "open": show_banner, "close": func() -> void: pass})
	shots.append({"name": "banner_journal", "open": func() -> void:
		show_banner.call()
		journal.open(), "close": journal.close})
	# WU-204: the longest real arrival subtitle (top renown title everywhere) and the longest milestone name.
	var top_tiers: Array = gs.data.renown.get("tiers", [])
	var top_amount: int = int((top_tiers[top_tiers.size() - 1] as Dictionary)["min"]) if not top_tiers.is_empty() else 0
	var long_title := ""
	var long_sub := ""
	for region_id: String in gs.data.regions:
		Renown.add(c, gs.data, region_id, top_amount)
		var qi := Exploration.effective_density(gs.data, region_id, gs.world_flags, 0)
		var danger: String = load("res://src/ui/world_map_screen.gd").danger_name(gs.data, region_id)
		var sub: String = hud.get_script().arrival_subtitle(c, gs.data, region_id, qi, danger, true)
		var name := Exploration.region_name(gs.data, region_id)
		if name.length() + sub.length() > long_title.length() + long_sub.length():
			long_title = name
			long_sub = sub
	var long_milestone := ""
	for m: Dictionary in gs.data.milestones:
		if String(m.get("name", "")).length() > long_milestone.length():
			long_milestone = String(m["name"])
	print("banner-shot arrival: ", long_title, " | ", long_sub, " | milestone: ", long_milestone)
	shots.append({"name": "banner_arrival_long", "open": func() -> void:
		banner.set_held(false)
		banner._queue.clear()
		banner.finish_current()
		banner.announce(long_title, long_sub, Color(0.9, 0.78, 0.4), 60.0), "close": func() -> void: pass})
	shots.append({"name": "banner_milestone_long", "open": func() -> void:
		banner.set_held(false)
		banner._queue.clear()
		banner.finish_current()
		banner.announce("Milestone", long_milestone, Color(0.9, 0.78, 0.4), 60.0), "close": func() -> void: pass})


## WU-211: the HUD hint panel at its maximum setting with the longest crafter hints: the away-region
## herb hint (GUIDE-046/048) and the broke-crafter odd-jobs line (GUIDE-047).
## WU-220: also hint_mortal_nudge (GUIDE-054 "You are still a mortal" line, day 40, open order).
## WU-244: the Merchant Sun buy tab with an "(upgrade)" armor row and an affordable body-art manual.
func _start_shop_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.realm_index = gs.data.realm_index_of("foundation_establishment")
	c.equipment = {"armor": "boar_hide_jerkin"}
	c.inventory = {"spirit_stone": 400}
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var shop: Control = hud.get("_shop")
	shots.append({"name": "shop_upgrade_tag", "open": func() -> void:
		shop.open("Merchant Sun", 0, ["herb", "ore", "equipment", "manual"])
		shop._set_category("All"), "close": shop.close})
	# WU-263: Heavenforge Smithy in Fallen Star Market: affordable "(upgrade)" armor next to unmarked rows (worse or too dear).
	shots.append({"name": "shop_smithy_upgrade", "open": func() -> void:
		gs.current_region = "fallen_star_market"
		shop.open("Heavenforge Smithy", 0, ["equipment", "ore", "smithing"])
		shop._set_category("All"), "close": shop.close})
	# WU-260: a Qingshi merchant that sells no gear points at the smithy.
	shots.append({"name": "shop_gear_elsewhere", "open": func() -> void:
		gs.current_region = "qingshi_village"
		shop.open("Merchant Sun", 0, ["herb", "ore"])
		shop._set_category("All"), "close": shop.close})
	# WU-312: the Sell tab says a sect mission wants the Spirit Herbs.
	shots.append({"name": "shop_sell_wanted", "open": func() -> void:
		gs.current_region = "qingshi_village"
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
		c.inventory = {"spirit_herb": 3, "spirit_stone": 20}
		shop.open("Merchant Sun", 0, ["herb", "ore"])
		shop._set_tab(true)
		shop._select("spirit_herb"), "close": shop.close})
	# WU-314: the Buy tab says what a Qi Gathering Pill is worth in meditation.
	shots.append({"name": "shop_buy_qi_worth", "open": func() -> void:
		gs.current_region = "qingshi_village"
		c.realm_index = 0
		c.inventory = {"spirit_stone": 300}
		shop.open("Merchant Sun", 0, ["herb", "ore"])
		shop._set_tab(false)
		shop._select("qi_gathering_pill"), "close": shop.close})
	# WU-375: a Qi Refining buyer sees which pills are beyond their realm.
	shots.append({"name": "shop_realm_tag", "open": func() -> void:
		gs.current_region = "fallen_star_market"
		c.realm_index = 1
		c.stage = 2
		c.inventory = {"spirit_stone": 500}
		shop.open("Pill Pavilion", 0, [], "myriad_treasure_pavilion")
		shop._set_tab(false)
		shop._set_category("All")
		shop._select("cloud_mist_qi_pill")
		var row: Button = shop.get("_list").get_node_or_null("cloud_mist_qi_pill")
		if row == null or not row.text.contains("[needs Foundation Establishment]"):
			push_error("WU-375: realm tag missing from the Cloud-Mist row: %s" % (row.text if row else "no row"))
		if not (shop.get("_compare") as Label).text.contains("Only a cultivator of the Foundation Establishment realm"):
			push_error("WU-375: details lack the realm sentence")
		print("WU-375 row: ", row.text if row else "", " | ", ("fits" if shop.row_fits(row.text) else "TRIMMED") if row else ""), "close": shop.close})
	# WU-318: the Smithy's armor row the first hint names wears the gold "!" and is selected first.
	shots.append({"name": "shop_hinted_item", "open": func() -> void:
		gs.current_region = "fallen_star_market"
		c.inventory = {"spirit_stone": 400}
		hud.set("_hint_lines", PackedStringArray(["Heavenforge Smithy in Fallen Star Market sells Boar Hide Jerkin for 70 stones."]))
		shop.open("Heavenforge Smithy", 0, ["equipment", "ore", "smithing"])
		pass, "close": shop.close})
	# WU-343: at one artifact life a buy that leaves under the recharge price shows the warning; at three lives it is hidden.
	var saved: Dictionary = {}
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	var open_recharge := func(lives: int) -> void:
		saved["lives"] = c.artifact_lives  # filled in place: a lambda cannot reassign the outer variable
		saved["realm"] = c.realm_index
		saved["inventory"] = c.inventory.duplicate(true)
		gs.current_region = "qingshi_village"
		c.realm_index = gs.data.realm_index_of("qi_refining")
		c.stage = 2
		c.artifact_lives = lives
		c.inventory = {"spirit_stone": 120}
		shop.open("Merchant Sun", 0, ["herb", "ore"])
		shop._set_tab(false)
		shop._select("fox_spirit_pill")
	var restore_recharge := func() -> void:
		c.artifact_lives = int(saved["lives"])
		c.realm_index = int(saved["realm"])
		c.inventory = saved["inventory"]
		shop.close()
	shots.append({"name": "shop_recharge_warning_" + size_tag, "open": func() -> void:
		open_recharge.call(1)
		var price: int = shop.unit_price(c, gs.data, "fox_spirit_pill", false, shop.get("_faction"), gs.buy_multiplier())
		assert(price > 20 and price < 120, "price %d" % price)
		var warn: Label = shop.get("_recharge_warn")
		assert(warn.visible and warn.text.contains("recharging your Creation Artifact costs"), warn.text), "close": restore_recharge})
	shots.append({"name": "shop_recharge_calm_" + size_tag, "open": func() -> void:
		open_recharge.call(3)
		var warn: Label = shop.get("_recharge_warn")
		assert(not warn.visible and warn.text == "", warn.text), "close": restore_recharge})


func _start_inventory_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	gs.current_region = "qingshi_village"
	c.inventory = {"spirit_herb": 3, "spirit_stone": 20}
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 50}  # WU-308: the "Wanted by the sect" line
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var inv: Control = hud.get("_screens")["toggle_inventory"]
	shots.append({"name": "inventory_qi_worth", "open": func() -> void:
		inv.open()
		inv._select("spirit_herb"), "close": inv.close})


## WU-273: `--techniques-shot` writes techniques_practice.png and techniques_practice_scale115.png (UI scale 115%): a Qi Refining
## 1st-layer player in Qingshi Village with Iron Fist and Basic Breathing at level 1, the Techniques screen on Iron Fist's details.
## WU-279: add `-- --payoff` for techniques_payoff[_scale115].png (misty_forest, the "At level 2 you would beat ..." line).
## Run once per --resolution (1280x720, 1280x800); the file name has no size suffix, so copy it between runs.
func _start_techniques_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	gs.current_region = "qingshi_village"
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}, "basic_breathing": {"level": 1, "xp": 0.0}}
	var payoff := OS.get_cmdline_user_args().has("--payoff")
	if payoff:
		# WU-279: a Qi Refining fighter in misty_forest for whom Iron Fist level 2 flips a foe.
		gs.current_region = "misty_forest"
		c.realm_index = 1
		c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
		var found := false
		for stage in range(0, 9):
			c.stage = stage
			if not Guidance.practice_payoff(c, gs.data, "iron_fist", "misty_forest", int(root.get_node("GameClock").total_days)).is_empty():
				found = true
				break
		if not found:
			push_error("WU-279: no stage has a foe that Iron Fist level 2 turns around")
			quit(1)
			return
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var techs: Control = hud.get("_screens")["toggle_techniques"]
	var open_iron_fist := func() -> void:
		techs.open()
		techs._select("iron_fist")
		techs._focus_first_action.call_deferred()
	var prefix := "techniques_payoff" if payoff else "techniques_practice"
	shots.append({"name": prefix, "open": open_iron_fist, "close": techs.close})
	shots.append({"name": prefix + "_scale115", "open": func() -> void:
		root.content_scale_factor = 1.15
		open_iron_fist.call(), "close": func() -> void:
		techs.close()
		root.content_scale_factor = 1.0})


## WU-298: the character is at the 5th layer with Iron Fist 3 so the board shows a "(best pay)" row.
## WU-290: `--missions-shot` writes missions_list_<size>.png and missions_ranks_<size>.png: the mission board for an Azure Cloud
## outer disciple (Qi Refining 3rd layer, Iron Fist level 2) in Qingshi Village; list labels carry the odds, the Ranks tab the trial line.
## WU-369: `--help-shot` writes help_<topic>_<size>.png for Controls and every data/help.json page.
func _start_help_shot(gs: Node) -> void:
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_shot_rng())
	gs.start_session(c)
	gs.pending_event = ""
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	var help: Control = hud.call("_help_screen")
	for id: String in help.call("page_ids"):
		shots.append({"name": "help_%s_%s" % [id, size_tag], "open": func() -> void:
			help.open()
			help.show_page.call_deferred(id), "close": help.close})


func seeded_shot_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	return rng


## WU-750: closes the sect 'Promoted' card if a rank change in this shot opened it.
func _close_sect_card() -> void:
	var card: Variant = hud.get("_sect_card_n")
	if card != null and (card as Control).visible:
		card.close()


func _start_missions_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	gs.current_region = "qingshi_village"
	c.realm_index = 1
	c.stage = 4
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 50}
	c.techniques = {"iron_fist": {"level": 3, "xp": 0.0}}
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	var board: Control = hud.get("_mission_board")
	shots.append({"name": "missions_list_" + size_tag, "open": board.open, "close": board.close})
	# WU-310: a deliver mission with 1 of 3 Spirit Herbs held: "(1/3)" in the list, requirement line in red.
	shots.append({"name": "missions_deliver_" + size_tag, "open": func() -> void:
		c.inventory = {"spirit_herb": 1}
		board.open()
		board._selected = "herb_hall_tithe"
		board._show_details()
		var list_text: String = board.label_for(c, gs.data, "herb_hall_tithe", "", -1, "")
		assert(list_text.contains("(1/3)"), list_text)
		assert(board._requirements.get_combined_minimum_size().y > 0.0), "close": board.close})
	# WU-327: the shop tab with the Superior Qi Gathering Pill selected shows its worth line.
	shots.append({"name": "missions_shop_" + size_tag, "open": func() -> void:
		board.open()
		board._set_tab("shop")
		board._selected = "superior_qi_gathering_pill"
		board._show_details()
		assert(board._rewards.text.contains("of meditation"), board._rewards.text), "close": board.close})
	shots.append({"name": "missions_ranks_" + size_tag, "open": func() -> void:
		board.open()
		board._set_tab("rank")
		board._focus_selected.call_deferred(), "close": board.close})
	# WU-339: one artifact life left and a Cull the Mist Wolves rated below 90%: the board warns the fight could be the end
	# and the HUD sect line (GUIDE-148) does not steer the player to it.
	var saved: Dictionary = {}
	shots.append({"name": "missions_low_lives_" + size_tag, "open": func() -> void:
		saved["lives"] = c.artifact_lives  # filled in place: a lambda cannot reassign the outer variable
		saved["realm"] = c.realm_index
		saved["stage"] = c.stage
		saved["techniques"] = c.techniques.duplicate(true)
		saved["inventory"] = c.inventory.duplicate(true)
		c.artifact_lives = 1
		c.realm_index = 0
		c.stage = 2
		c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
		c.inventory = {}
		hud.get("_banner").visible = false
		root.get_node("EventBus").player_changed.emit()
		var wolves: Dictionary = gs.data.enemies[String(gs.data.sect_missions["cull_mist_wolves"]["enemy"])]
		var odds: float = Combat.win_chance(c, gs.data, wolves)
		assert(odds < 0.9, "wolves rated %.2f, not below 90%%" % odds)
		board.open()
		board._selected = "cull_mist_wolves"
		board._show_details()
		var warning: String = board.low_artifact_warning(c, gs.data, "cull_mist_wolves")
		assert(warning.contains("Losing this fight could be the end."), "no low-lives warning (odds %.2f): %s" % [odds, warning])
		assert((board._danger as Label).text.contains("Losing this fight could be the end."), (board._danger as Label).text)
		var hint: String = (hud.get("_hint") as Label).text
		assert(not hint.contains("Cull the Mist Wolves"), "HUD names the wolves: " + hint)
		print("missions-shot low lives: ", hint, " | ", (board._danger as Label).text), "close": func() -> void:
			board.close()
			c.artifact_lives = saved["lives"]
			c.realm_index = saved["realm"]
			c.stage = saved["stage"]
			c.techniques = saved["techniques"]
			c.inventory = saved["inventory"]})
	# WU-348: the treasury details say what the Azure Cloud Heart Sutra does for qi next to the current method.
	var saved_method: Dictionary = {}
	shots.append({"name": "treasury_method_" + size_tag, "open": func() -> void:
		saved_method["sect"] = c.sect.duplicate(true)
		saved_method["techniques"] = c.techniques.duplicate(true)
		saved_method["main"] = c.main_method
		saved_method["roots"] = c.spiritual_roots.duplicate()
		c.spiritual_roots = {}  # no affinity, so the listed x1.6 shows
		c.sect["rank"] = 1
		c.sect["contribution"] = 1000
		c.techniques.erase("azure_cloud_heart_sutra")
		c.main_method = ""
		hud.get("_banner").visible = false
		root.get_node("EventBus").player_changed.emit()
		board.open()
		board._set_tab("shop")
		board._select("manual_azure_cloud_heart")
		var details: String = (board._rewards as Label).text
		print("missions-shot treasury method: ", details)
		assert(details.contains("x1.6"), "no method note: " + details), "close": func() -> void:
			board.close()
			c.sect = saved_method["sect"]
			c.techniques = saved_method["techniques"]
			c.main_method = saved_method["main"]
			c.spiritual_roots = saved_method["roots"]})
	# WU-747: the treasury's greyed next-rank rows for a rank-0 and a rank-1 member (labels must not be cut at 1280x800).
	for rank_n: int in [0, 1]:
		var saved_rows: Dictionary = {}
		shots.append({"name": "treasury_next_rank%d_%s" % [rank_n, size_tag], "open": func() -> void:
			saved_rows["sect"] = c.sect.duplicate(true)
			c.sect["rank"] = rank_n
			c.sect["contribution"] = 1000
			hud.get("_banner").visible = false
			root.get_node("EventBus").player_changed.emit()
			board.open()
			board._set_tab("shop")
			await root.get_tree().process_frame
			_close_sect_card()  # WU-750: the rank change opens the 'Promoted' card; it must not cover the shot
			await root.get_tree().process_frame
			var rows: Array[String] = []
			var first_locked: Button = null
			for b in board.find_children("*", "Button", true, false):
				var t: String = (b as Button).text
				if t.contains("Rank "):
					if first_locked == null:
						first_locked = b
					rows.append(t + " | clipped=" + str((b as Button).clip_text) + " min_w=" + str(int((b as Button).get_minimum_size().x)) + " w=" + str(int((b as Button).size.x)))
			# WU-754: scroll the list so the locked next-rank rows are on screen in the shot.
			if first_locked != null:
				var sc: Node = first_locked.get_parent()
				while sc != null and not (sc is ScrollContainer):
					sc = sc.get_parent()
				if sc != null:
					(sc as ScrollContainer).scroll_vertical = 100000
					await root.get_tree().process_frame
			print("missions-shot treasury next-rank rows (rank %d): " % rank_n, rows), "close": func() -> void:
				board.close()
				c.sect = saved_rows["sect"]})
	# WU-720: an injured member sees "Cures your ..." under the matching treasury row, sorted first.
	var saved_cure: Dictionary = {}
	shots.append({"name": "treasury_cure_" + size_tag, "open": func() -> void:
		var injury := "damaged_meridians"
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with("--injury="):
				injury = arg.trim_prefix("--injury=")
		saved_cure["sect"] = c.sect.duplicate(true)
		saved_cure["injuries"] = c.injuries.duplicate()
		c.sect["rank"] = 1
		c.sect["contribution"] = 1000
		c.injuries = {injury: 20}
		hud.get("_banner").visible = false
		root.get_node("EventBus").player_changed.emit()
		board.open()
		board._set_tab("shop")
		await root.get_tree().process_frame
		_close_sect_card()
		await root.get_tree().process_frame
		var tags := board.find_children("CureTag_*", "Label", true, false)
		print("missions-shot treasury cure tags: ", tags.size())
		assert(tags.size() > 0, "no cure tag for injury " + injury), "close": func() -> void:
			board.close()
			c.sect = saved_cure["sect"]
			c.injuries = saved_cure["injuries"]})
	# WU-368: after claiming the Azure Cloud Heart Sutra the treasury offers "Learn it now", focused.
	var saved_learn: Dictionary = {}
	shots.append({"name": "treasury_learn_" + size_tag, "open": func() -> void:
		saved_learn["sect"] = c.sect.duplicate(true)
		saved_learn["techniques"] = c.techniques.duplicate(true)
		saved_learn["main"] = c.main_method
		saved_learn["inventory"] = c.inventory.duplicate(true)
		c.sect["rank"] = 1
		c.sect["contribution"] = 1000
		c.techniques.erase("azure_cloud_heart_sutra")
		c.main_method = ""
		c.inventory.erase("manual_azure_cloud_heart")
		hud.get("_banner").visible = false
		root.get_node("EventBus").player_changed.emit()
		board.open()
		board._set_tab("shop")
		board._select("manual_azure_cloud_heart")
		board._act()
		var offer: Button = board._offer_button
		assert(offer.visible and offer.text.begins_with("Learn"), "no learn button")
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		assert(offer.has_focus(), "the learn button is not focused (gamepad): " + str(offer.get_viewport().gui_get_focus_owner())), "close": func() -> void:
			board.close()
			c.sect = saved_learn["sect"]
			c.techniques = saved_learn["techniques"]
			c.main_method = saved_learn["main"]
			c.inventory = saved_learn["inventory"]})
	# WU-344: a bare QR 1st-layer newcomer can win Drive Off the Den Wolves (RV-015): not "Deadly", and the sect hint counts it ready (it does not name it: Escort pays more).
	var saved_den: Dictionary = {}
	shots.append({"name": "missions_den_wolf_" + size_tag, "open": func() -> void:
		saved_den["realm"] = c.realm_index
		saved_den["stage"] = c.stage
		saved_den["techniques"] = c.techniques.duplicate(true)
		saved_den["inventory"] = c.inventory.duplicate(true)
		saved_den["equipment"] = c.equipment.duplicate(true)
		c.realm_index = 1
		c.stage = 0
		c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
		c.inventory = {}
		c.equipment = {}
		hud.get("_banner").visible = false
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		board.open()
		board._selected = "drive_off_den_wolves"
		board._show_details()
		var row: String = board.label_for(c, gs.data, "drive_off_den_wolves", "", -1, "")
		var danger: String = (board._danger as Label).text
		var hint := " / ".join(Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor))  # the HUD shows the first; the journal lists them all
		print("missions-shot den wolf: ", row, " | ", danger, " | ", hint)
		assert(not row.contains("Deadly") and not danger.contains("Deadly"), "still deadly: %s | %s" % [row, danger])
		# The sect line names the best-paying mission (Escort Mortal Villagers, 60 vs 45), so the hunt shows as "one of 2 ready".
		# WU-754: the full hints list is cut at 12 lines and no longer reaches the mission line, so read the mission hint itself.
		var mission_line: String = Guidance._mission_hint(c, gs.data, gs.world_flags, "qingshi_village", 40)
		print("missions-shot den wolf mission hint: ", mission_line)
		assert(mission_line.contains("missions ready") and not mission_line.contains("too dangerous"), "the hunt is not counted ready: " + mission_line), "close": func() -> void:
			board.close()
			c.realm_index = saved_den["realm"]
			c.stage = saved_den["stage"]
			c.techniques = saved_den["techniques"]
			c.inventory = saved_den["inventory"]
			c.equipment = saved_den["equipment"]})


## WU-358: `--map-shot` also writes map_market_<size>.png (Fallen Star Market details, the longest Sells line).
## WU-253: `--map-shot` writes map_sells_<size>.png, the world map with Fallen Star Market selected (its "Sells:" line).
## WU-265: checked at 1280x720 and 1280x800: the full Sells line (all 8 merchants) shows above Places without scrolling; Places scrolls.
func _start_map_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var map: Control = hud.get("_screens")["toggle_map"]
	shots.append({"name": "map_sells", "open": func() -> void:
		gs.current_region = "fallen_star_market"
		map.open(), "close": map.close})
	# WU-358: the busiest details (most merchants) at both sizes, Fallen Star Market selected and visited.
	var map_size_tag := "%dx%d" % [root.size.x, root.size.y]
	shots.append({"name": "map_market_" + map_size_tag, "open": func() -> void:
		gs.current_region = "fallen_star_market"
		map.open()
		map._select("fallen_star_market")
		var details: String = (map.get("_shops") as Label).text
		print("map-shot market details: ", details)
		assert(details.contains(" · "), "no Sells line: " + details), "close": map.close})
	# WU-346: Misty Forest (visited) shows its unclaimed Waterfall Cave under the Sells line.
	shots.append({"name": "map_abode", "open": func() -> void:
		gs.current_region = "misty_forest"
		map.open()
		map._select("misty_forest")
		var shown: String = (map.get("_you") as Label).text
		assert(shown.contains("Cave abode: Waterfall Cave, 300 stones"), "no abode line: " + shown), "close": map.close})
	# WU-316: the far-armor hint (Qingshi, 200 stones, no armor) puts a gold "!" on Fallen Star Market and a note in its details.
	shots.append({"name": "map_hint", "open": func() -> void:
		hud.get("_banner").visible = false
		c.realm_index = 1
		c.stage = 7  # GUIDE-126: the pill goal reserves the Foundation pill price, so the qi pill offer stays quiet
		c.injuries.clear()
		c.sect = {}
		c.equipment.erase("armor")
		c.techniques = {"iron_fist": {"level": Techniques.PRACTICE_LEVEL, "xp": 0.0}}
		c.inventory = {"spirit_stone": 200}
		for deed: Dictionary in gs.data.deeds.values():
			if String(deed["id"]).begins_with("chore_") and String(deed.get("blocked_by_flag", "")) != "":
				gs.world_flags[String(deed["blocked_by_flag"])] = true
		c.last_meditated_day = 40
		root.get_node("GameClock").total_days = 40
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		print("map-shot hint: ", hud.call("first_hint"))
		map.open()
		map._select("fallen_star_market")
		assert(map.get("_hint_region") == "fallen_star_market", "map hint region: " + String(map.get("_hint_region")))
		assert((map.get("_hint_note") as Label).text == "Your hint points here.", "no hint note"), "close": map.close})


func _start_clinic_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	gs.current_region = "qingshi_village"
	c.realm_index = 1
	c.stage = 3
	c.add_item("spirit_stone", 300)
	c.injuries = {"internal_injury": 120}
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	hud.get("_banner").visible = false
	var clinic: Node = load("res://src/world/interactables/clinic.gd").new()
	clinic.display_name = "Village Clinic"
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	for case_name: String in ["one", "two"]:
		shots.append({"name": "clinic_%s_%s" % [case_name, size_tag], "open": func() -> void:
			c.injuries = {"internal_injury": 120}
			if case_name == "two":
				c.injuries["qi_deviation"] = 180
			hud.get("_choice_menu").open_for(clinic)
			await root.get_tree().process_frame
			await root.get_tree().process_frame
			var menu: Control = hud.get("_choice_menu")
			var vp := root.get_visible_rect()
			print("clinic-shot ", case_name, ": menu ", menu.get_global_rect(), " viewport ", vp, " inside ", vp.encloses(menu.get_global_rect()))
			for b: Node in menu.get("_buttons").get_children():
				var bb := b as Button
				print("  ", bb.size, " ", bb.text), "close": func() -> void: hud.get("_choice_menu").close()})


## WU-319: `--travel-shot` writes travel_road_<size>.png: the Qingshi road menu with the destination notes.
func _start_travel_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	gs.current_region = "qingshi_village"
	c.realm_index = 1
	c.stage = 3
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	hud.get("_banner").visible = false
	var road: Node = load("res://src/world/interactables/travel_point.gd").new()
	road.display_name = "Road"
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	# WU-326: Fallen Star Market has 4 roads; with every region visited the notes are at their longest.
	var busy: Node = load("res://src/world/interactables/travel_point.gd").new()
	busy.display_name = "Road"
	shots.append({"name": "travel_road_busy_" + size_tag, "open": func() -> void:
		gs.current_region = "fallen_star_market"
		for region_id: String in gs.data.regions:
			c.visited_regions.append(region_id)
		hud.get("_choice_menu").open_for(busy)
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		var menu: Control = hud.get("_choice_menu")
		print("travel-shot busy: menu ", menu.get_global_rect(), " inside ", root.get_visible_rect().encloses(menu.get_global_rect()))
		for o: Dictionary in busy.get_options():
			var note := String(o.get("description", "")).split("\n")[-1]
			print("  ", o["label"], " | ", note, " (", note.length(), ")")
			if note.length() > 90:
				push_error("travel note too long: " + note), "close": func() -> void:
			hud.get("_choice_menu").close()
			gs.current_region = "qingshi_village"})
	shots.append({"name": "travel_road_" + size_tag, "open": func() -> void:
		hud.get("_choice_menu").open_for(road)
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		var menu: Control = hud.get("_choice_menu")
		print("travel-shot: menu ", menu.get_global_rect(), " inside ", root.get_visible_rect().encloses(menu.get_global_rect()))
		for o: Dictionary in road.get_options():
			print("  ", o["label"], " | ", String(o.get("description", "")).replace("\n", " / ")), "close": func() -> void: hud.get("_choice_menu").close()})


func _start_bounty_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	gs.current_region = "fallen_star_market"
	var clock: Node = root.get_node("GameClock")
	clock.total_days = 40
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var board: Node = load("res://src/world/interactables/bounty_board.gd").new()
	board.display_name = "Hunters' Bounty Board"
	# The realm whose board carries the longest hunt label.
	var best_realm := 0
	var best_len := 0
	for ri in range(gs.data.realms.size()):
		c.realm_index = ri
		c.stage = 0
		for o: Dictionary in board.get_options():
			if String(o["label"]).length() > best_len:
				best_len = String(o["label"]).length()
				best_realm = ri
	c.realm_index = best_realm
	c.stage = 0
	hud.get("_banner").visible = false
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	shots.append({"name": "bounty_menu_" + size_tag, "open": func() -> void:
		hud.get("_choice_menu").open_for(board)
		await root.get_tree().process_frame
		var buttons: Array = hud.get("_choice_menu").get("_buttons").get_children()
		print("bounty-shot: realm ", best_realm, " label length ", best_len, " buttons ", buttons.size())
		for b: Node in buttons:
			print("  ", (b as Button).text), "close": func() -> void: hud.get("_choice_menu").close()})


func _start_hint_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.inventory = {}
	root.get_node("Settings").call("set_value", "hud_hints", 3)
	var clock: Node = root.get_node("GameClock")
	# Find the longest away-region herb hint over every region and season.
	var best := ""
	var best_region := ""
	var best_day := 0
	for region_id: String in gs.data.regions:
		for day in range(0, 4 * Calendar.DAYS_PER_MONTH * 3, Calendar.DAYS_PER_MONTH):
			var text := Guidance.herb_here_hint(c, gs.data, region_id, day)
			if text.contains("a short walk away") and text.length() > best.length():
				best = text
				best_region = region_id
				best_day = day
	assert(best != "", "no away-region herb hint found in data")
	print("hint-shot: ", best_region, " day ", best_day, ": ", best)
	clock.total_days = best_day
	gs.current_region = best_region
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var hint_text := func() -> String:
		return (hud.get("_hint") as Label).text
	var had_style: Array = [false]  # WU-337: a known fighting style keeps the newcomer line off the HUD; undone on close
	var give_style := func() -> void:
		had_style[0] = c.techniques.has("iron_fist")
		if not had_style[0]:
			c.techniques["iron_fist"] = {"level": 99, "xp": 0.0}  # mastered: no practice pointer either
	var drop_style := func() -> void:
		if not had_style[0]:
			c.techniques.erase("iron_fist")
	shots.append({"name": "hint_herb_away", "open": func() -> void:
		hud.get("_banner").visible = false
		give_style.call()
		c.inventory = {"spirit_stone": 14}  # GUIDE-126: no spare stones, so the qi pill offer does not lead
		root.get_node("EventBus").player_changed.emit()
		assert(String(hint_text.call()).contains("a short walk away"), "away hint not on screen; hint: " + String(hint_text.call())), "close": drop_style})
	# Broke crafter: no stones, nothing craftable, so the odd-jobs line fires (longest region name wins).
	# The herb hint fades at rank CRAFT_HINT_MAX_RANK (GUIDE-049), which is when this line shows. WU-215: checked on screen;
	# the line reads "Short of stones? Odd jobs as X at the <workshop> pay about N a month." and fits at 1280x720 and 1280x800.
	var broke_region := ""
	var ranks_before: Dictionary = {}
	for prof_id: String in c.professions:
		ranks_before[prof_id] = int(c.professions[prof_id]["rank"])
		c.professions[prof_id]["rank"] = Guidance.CRAFT_HINT_MAX_RANK
	for region_id: String in gs.data.regions:
		var listed: PackedStringArray = Guidance.hints(c, gs.data, gs.hint_density(), 5, gs.npcs, gs.world_flags, region_id, best_day, gs.npc_favor)
		var line := ""
		for h: String in listed:
			if h.begins_with("Short of stones?"):
				line = h
		if line != "" and (broke_region == "" or Guidance.workshop_place(gs.data, region_id).length() > Guidance.workshop_place(gs.data, broke_region).length()):
			broke_region = region_id
	for prof_id: String in ranks_before:
		c.professions[prof_id]["rank"] = ranks_before[prof_id]
	assert(broke_region != "", "no odd-jobs hint found in data")
	shots.append({"name": "hint_broke_crafter", "open": func() -> void:
		hud.get("_banner").visible = false
		give_style.call()
		c.inventory = {}
		for prof_id: String in c.professions:
			c.professions[prof_id]["rank"] = Guidance.CRAFT_HINT_MAX_RANK
		gs.current_region = broke_region
		root.get_node("EventBus").player_changed.emit()
		assert(String(hint_text.call()).contains("Short of stones?"), "odd-jobs hint not on screen: " + String(hint_text.call()))
		print("hint-shot broke: ", hint_text.call()), "close": drop_style})
	# WU-338: GUIDE-147's low-lives line leads at one life with stones for the recharge; no "with spare stones" line competes.
	var lives_before: Array = [c.artifact_lives]
	shots.append({"name": "hint_low_lives_%dx%d" % [root.size.x, root.size.y], "open": func() -> void:
		hud.get("_banner").visible = false
		give_style.call()
		lives_before[0] = c.artifact_lives
		c.artifact_lives = 1
		c.realm_index = 0
		c.stage = 2
		c.inventory = {"spirit_stone": 110}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		assert(String(hint_text.call()).trim_prefix("> ").begins_with("Your Creation Artifact holds 1 life"), "low-lives hint not first: " + String(hint_text.call()))
		assert(not String(hint_text.call()).contains("with spare stones"), "spare-stones line still shown: " + String(hint_text.call()))
		print("hint-shot low lives: ", hint_text.call()), "close": func() -> void:
			c.artifact_lives = lives_before[0]
			drop_style.call()})
	# WU-220: GUIDE-054's Mortal nudge on day 40 in Qingshi with an open order and herbs still to gather, so the
	# panel holds the nudge plus the crafter hints (shows the rank-0 Alchemist; nothing in the pack).
	shots.append({"name": "hint_mortal_nudge", "open": func() -> void:
		hud.get("_banner").visible = false
		c.realm_index = 0
		c.inventory = {}
		for prof_id: String in c.professions:
			c.professions[prof_id]["rank"] = 0
		clock.total_days = 40
		gs.current_region = "qingshi_village"
		gs.call("_commissions_month", "alchemist")
		root.get_node("EventBus").player_changed.emit()
		var text: String = hint_text.call()
		assert(text.contains("You are still a mortal"), "mortal nudge not on screen: " + text)
		print("hint-shot mortal (", c.commissions.size(), " orders): ", text), "close": func() -> void: pass})
	# WU-243: GUIDE-065's thin-defence line (Foundation, no body art, no armor, injured) and GUIDE-057's idle-crafter
	# line (Qi Refining Alchemist idle 40 days), each in the HUD hint panel and the journal's Next steps.
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	var journal: Control = hud.get("_screens")["toggle_journal"]
	var setup_thin := func() -> void:
		hud.get("_banner").visible = false
		c.realm_index = 2
		c.stage = 0
		c.equipment.erase("armor")
		c.techniques.clear()
		c.injuries.clear()
		for injury_id: String in gs.data.injuries:
			Injuries.inflict(c, gs.data, injury_id)
			break
		clock.total_days = 40
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
	var setup_idle := func() -> void:
		hud.get("_banner").visible = false
		c.realm_index = 1
		c.stage = 0
		c.injuries.clear()
		for prof_id: String in c.professions:
			c.professions[prof_id]["rank"] = 0
		c.last_meditated_day = 0
		clock.total_days = 40
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
	# WU-252: GUIDE-066's buy-ingredient line (Array Master in Qingshi, no paper; 20 stones, then none for the odd-jobs
	# suffix) and GUIDE-068's longest thin-defence line (no armor, no body art, injured, 500 stones so both "where"
	# sentences show; the region with the longest line wins).
	var setup_buy := func(stones: int) -> void:
		hud.get("_banner").visible = false
		c.realm_index = 1
		c.stage = 0
		c.injuries.clear()
		c.professions.clear()
		c.professions["array_master"] = {"rank": 0, "xp": 0.0}
		c.inventory = {"spirit_stone": stones, "spirit_herb": 2} if stones > 0 else {"spirit_herb": 2}
		c.last_meditated_day = 40
		clock.total_days = 40
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
	var thin_region := "qingshi_village"
	var thin_len := 0
	c.realm_index = 2
	c.equipment.erase("armor")
	c.techniques.clear()
	c.inventory = {"spirit_stone": 500}
	for region_id: String in gs.data.regions:
		var l := Guidance.thin_defence_hint(c, gs.data, region_id).length()
		if l > thin_len:
			thin_len = l
			thin_region = region_id
	print("hint-shot longest thin-defence region: ", thin_region, " (", thin_len, " chars)")
	var setup_thin_long := func() -> void:
		setup_thin.call()
		c.inventory = {"spirit_stone": 500}
		gs.current_region = thin_region
		root.get_node("EventBus").player_changed.emit()
	for case: Array in [["hint_buy_ingredient_", func() -> void: setup_buy.call(20), "needs Blank Talisman Paper"], ["hint_buy_ingredient_poor_", func() -> void: setup_buy.call(0), "needs Blank Talisman Paper"], ["hint_thin_defence_long_", setup_thin_long, "Your defence is thin"]]:
		var setup: Callable = case[1]
		var needle: String = case[2]
		shots.append({"name": case[0] + size_tag, "open": func() -> void:
			setup.call()
			assert(String(hint_text.call()).contains(needle), "hint not on screen: " + String(hint_text.call()))
			print("hint-shot ", needle, ": ", hint_text.call()), "close": func() -> void: pass})
		shots.append({"name": case[0] + "journal_" + size_tag, "open": func() -> void:
			setup.call()
			_show_journal(journal, "Next steps"), "close": journal.close})
	# WU-258: GUIDE-074's empty "Fights you can win" note (journal) and GUIDE-075's far-armor line (HUD and Next steps)
	# for a Qi Refining fighter in Qingshi with no armor, 200 stones and nothing fair to fight.
	var setup_armor_far := func() -> void:
		hud.get("_banner").visible = false
		c.realm_index = 1
		c.stage = 5
		c.injuries.clear()
		c.equipment.erase("armor")
		c.techniques = {"iron_fist": {"level": Techniques.PRACTICE_LEVEL, "xp": 0.0}}
		c.inventory = {"spirit_stone": 200}
		c.last_meditated_day = 40
		clock.total_days = 40
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
	shots.append({"name": "hint_armor_far_" + size_tag, "open": func() -> void:
		setup_armor_far.call()
		print("hint-shot armor far: ", hint_text.call())
		# Qingshi's chore line ranks above the armor line, so the HUD shows the chore; the journal lists both.
		var listed: PackedStringArray = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		assert("\n".join(listed).contains("Armor keeps you standing"), "armor hint missing: " + "\n".join(listed)), "close": func() -> void: pass})
	shots.append({"name": "hint_armor_far_journal_" + size_tag, "open": func() -> void:
		setup_armor_far.call()
		_show_journal(journal, "Next steps"), "close": journal.close})
	# The first (realm, stage, region) where an armorless fighter has no fair fight; Qi Refining preferred.
	var empty_realm := 2
	var empty_stage := 0
	var empty_region := "qingshi_village"
	var found_empty := false
	var probe: CharacterData = CharacterData.from_dict(c.to_dict())
	probe.equipment.erase("armor")
	probe.techniques = {"iron_fist": {"level": Techniques.PRACTICE_LEVEL, "xp": 0.0}}
	for realm_try: int in [1, 2]:
		for stage_try in range(0, 9):
			for region_id: String in gs.data.regions:
				if found_empty:
					break
				probe.realm_index = realm_try
				probe.stage = stage_try
				if Guidance.fair_fights(probe, gs.data, gs.world_flags, 40, region_id, gs.npcs, gs.npc_favor).is_empty():
					empty_realm = realm_try
					empty_stage = stage_try
					empty_region = region_id
					found_empty = true
	print("hint-shot empty fights: realm ", empty_realm, " stage ", empty_stage, " ", empty_region, " found ", found_empty)
	shots.append({"name": "hint_empty_fights_journal_" + size_tag, "open": func() -> void:
		setup_armor_far.call()
		c.realm_index = empty_realm
		c.stage = empty_stage
		gs.current_region = empty_region
		await _show_journal(journal, "Fights you can win")
		for _i in 3:
			await root.get_tree().process_frame
		var rich: RichTextLabel = journal.get("_text")
		var parsed := rich.get_parsed_text()
		var at := parsed.find("Fights you can win")
		assert(at >= 0, "journal has no Fights you can win section")
		var scroll: ScrollContainer = journal.get("_scroll")
		scroll.scroll_vertical = int(rich.get_paragraph_offset(parsed.substr(0, at).count("\n")))
		print("hint-shot journal scrolled to ", scroll.scroll_vertical), "close": journal.close})
	for case: Array in [["hint_thin_defence_", setup_thin, "Your defence is thin"], ["hint_idle_crafter_", setup_idle, "Meditate at "]]:
		var setup: Callable = case[1]
		var needle: String = case[2]
		shots.append({"name": case[0] + size_tag, "open": func() -> void:
			setup.call()
			assert(String(hint_text.call()).contains(needle), "hint not on screen: " + String(hint_text.call()))
			print("hint-shot ", needle, ": ", hint_text.call()), "close": func() -> void: pass})
		shots.append({"name": case[0] + "journal_" + size_tag, "open": func() -> void:
			setup.call()
			_show_journal(journal, "Next steps"), "close": journal.close})
	# WU-268: the longer GUIDE-081/083/084 hints for an Azure Cloud outer disciple, Qi Refining 1st layer, Iron Fist
	# level 1, meditating at the Spirit Spring: practice days, "(N days away)" better qi and the sect rank's stipend.
	var long_region := "qingshi_village"
	var long_len := 0
	c.realm_index = 1
	c.stage = 3
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 50}
	for region_id: String in gs.data.regions:
		var qi_line: String = Guidance._better_qi_hint(c, gs.data, region_id, gs.world_flags)
		if qi_line.contains(" away)") and qi_line.length() > long_len:
			long_len = qi_line.length()
			long_region = region_id
	print("hint-shot far-qi region: ", long_region, " (", long_len, " chars)")
	var setup_long := func() -> void:
		hud.get("_banner").visible = false
		c.realm_index = 1
		c.stage = 3  # WU-301: a slow stage, so GUIDE-113 merges the faster spot into the Gather line
		for attr: String in c.attributes:
			c.attributes[attr] = 10  # WU-301: an earlier case weakened them to 4, which hides the far-qi line
		c.injuries.clear()
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 50}
		c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
		c.inventory = {"spirit_stone": 10}
		c.last_meditated_day = 40
		clock.total_days = 40
		gs.current_region = long_region
		root.get_node("EventBus").player_changed.emit()
	shots.append({"name": "hint_long_" + size_tag, "open": func() -> void:
		setup_long.call()
		print("hint-shot long: ", hint_text.call()), "close": func() -> void: pass})
	shots.append({"name": "hint_long_journal_" + size_tag, "open": func() -> void:
		setup_long.call()
		print("hint-shot long list: ", "\n".join(Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, long_region, 40, gs.npc_favor)))
		# WU-313: the capped line keeps the far meditation place's name (no region has a "(N days away)" better-qi line today, so far_line is usually "").
		var far_place := String(Guidance.best_qi_reachable(c, gs.data, long_region, gs.world_flags)["name"])
		var far_line := ""
		for h: String in Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, long_region, 40, gs.npc_favor):
			if h.contains(far_place):
				far_line = h
		print("hint-shot far-qi capped: ", hud.call("cap_hint", far_line))
		if far_line != "":
			assert(hud.call("cap_hint", far_line).contains(far_place), "capped far-qi line lost '" + far_place + "': " + hud.call("cap_hint", far_line))
		await _show_journal(journal, "Next steps")
		for _i in 3:
			await root.get_tree().process_frame
		var long_rich: RichTextLabel = journal.get("_text")
		var long_parsed := long_rich.get_parsed_text()
		# GUIDE-113 merges the standalone line into the "Gather N more qi" line (": about <T> at <place> ...")
		# when the trip pays off, and drops it when it does not; the shot must show one of the two.
		var long_at := long_parsed.find("Meditation at")
		if long_at < 0:
			long_at = long_parsed.find(": about ")
		assert(long_at >= 0, "journal has no far-qi line")
		var long_scroll: ScrollContainer = journal.get("_scroll")
		long_scroll.scroll_vertical = maxi(0, int(long_rich.get_paragraph_offset(long_parsed.substr(0, long_at).count("\n"))) - 160), "close": journal.close})
	# WU-271: GUIDE-085/087's open sect trial (odds line in the HUD/journal, "Sect trial: Inner Disciple" under
	# Fights you can win) and GUIDE-088's "Sell your ..." armor line. Both in qingshi_village.
	var loot_item := func(tag: String) -> String:
		for id: String in gs.data.items:
			if Items.has_tag(gs.data, id, [tag]) and Items.sell_price(gs.data, id) > 0:
				return id
		return ""
	var setup_trial := func() -> void:
		hud.get("_banner").visible = false
		c.realm_index = 2
		c.stage = 0
		c.injuries.clear()
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 500}
		gs.world_flags[Guidance.ELDER_MO_FLAG] = true
		for attr: String in c.attributes:
			c.attributes[attr] = 4  # a weak disciple, so the trial is a close fight and "Fights you can win" lists it
		c.techniques = {}
		c.inventory = {"spirit_stone": 10}
		c.equipment = {}
		c.last_meditated_day = 40
		clock.total_days = 40
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
	var setup_sell := func() -> void:
		hud.get("_banner").visible = false
		c.realm_index = 1
		c.stage = Guidance.ARMOR_HINT_MIN_STAGE
		c.injuries.clear()
		c.sect = {}
		gs.world_flags[Guidance.ELDER_MO_FLAG] = true
		c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
		c.inventory = {"spirit_stone": 10, loot_item.call("ore"): 100, loot_item.call("beast_material"): 100}
		c.equipment = {}
		c.last_meditated_day = 40
		clock.total_days = 40
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
	# WU-288: GUIDE-102's "The best pays N contribution: <mission> (<days>)" on the merged sect line (Azure Cloud outer disciple, Qi Refining 3rd layer).
	var setup_best := func() -> void:
		hud.get("_banner").visible = false
		c.realm_index = 1
		c.stage = 4  # WU-301: two ready missions (as in --missions-shot) so the line says "The best pays", not "It pays"
		c.injuries.clear()
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
		c.techniques = {"iron_fist": {"level": 3, "xp": 0.0}}
		for attr: String in c.attributes:
			c.attributes[attr] = 10  # the trial case above weakened them to 4
		c.inventory = {"spirit_stone": 10}
		c.last_meditated_day = 40
		clock.total_days = 40
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
	for case: Array in [["hint_trial_", setup_trial, "you face the", "Next steps"], ["hint_trial_fights_", setup_trial, "Sect trial", "Fights you can win"], ["hint_sell_armor_", setup_sell, "Sell your", "Next steps"], ["hint_best_mission_", setup_best, "The best pays", "Next steps"]]:
		var setup: Callable = case[1]
		var needle: String = case[2]
		var heading: String = case[3]
		if case[0] != "hint_trial_fights_" and case[0] != "hint_trial_":  # the trial line is below the HUD's top hints
			shots.append({"name": case[0] + size_tag, "open": func() -> void:
				setup.call()
				print("hint-shot ", needle, " HUD: ", hint_text.call()), "close": func() -> void: pass})
		shots.append({"name": case[0] + "journal_" + size_tag, "open": func() -> void:
			setup.call()
			print("hint-shot ", needle, " list: ", "\n".join(Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)))
			if case[0] == "hint_sell_armor_":  # WU-313: the capped line still names the price
				for h: String in Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor):
					if h.contains("Sell your"):
						print("hint-shot sell-armor capped: ", hud.call("cap_hint", h))
						assert(hud.call("cap_hint", h).contains("stones"), "capped sell line lost its price: " + hud.call("cap_hint", h))
			await _show_journal(journal, heading)
			for _i in 3:
				await root.get_tree().process_frame
			var rich: RichTextLabel = journal.get("_text")
			var parsed := rich.get_parsed_text()
			var at := parsed.find(needle if heading == "Next steps" else heading)
			assert(at >= 0, "journal has no " + needle + " line")
			var scroll: ScrollContainer = journal.get("_scroll")
			scroll.scroll_vertical = maxi(0, int(rich.get_paragraph_offset(parsed.substr(0, at).count("\n"))) - 120), "close": journal.close})

	# WU-289: WU-283's gold "!" on the road out and the "The hint points this way." route line (far armor line), and
	# WU-284's "!" on the HUD hint line plus the world badge on the Village Clinic (injury line).
	var setup_road := func() -> void:
		# The backdrop world was built for the herb-hint region; these shots need Qingshi's places on screen.
		world.free()
		gs.current_region = "qingshi_village"
		world = load("res://src/world/world.tscn").instantiate()
		root.add_child(world)
		hud = world.get_node("HUD")
		hud.get("_banner").visible = false
		c.realm_index = 1
		c.stage = 6  # GUIDE-126: the pill goal reserves the Foundation pill price, so the qi pill offer stays quiet
		c.injuries.clear()
		c.sect = {}
		c.equipment.erase("armor")
		c.techniques = {"iron_fist": {"level": Techniques.PRACTICE_LEVEL, "xp": 0.0}}
		c.inventory = {"spirit_stone": 200}
		# Headman Zhou's chore line would outrank the armor line in Qingshi; mark the chores as done.
		for deed: Dictionary in gs.data.deeds.values():
			if String(deed["id"]).begins_with("chore_") and String(deed.get("blocked_by_flag", "")) != "":
				gs.world_flags[String(deed["blocked_by_flag"])] = true
		c.last_meditated_day = 40
		clock.total_days = 40
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
	var travel_node := func() -> Node:
		for n: Node in world.get_children():
			if n.get_script() != null and String(n.get_script().resource_path).ends_with("travel_point.gd"):
				return n
		return null
	shots.append({"name": "hint_road_marker_" + size_tag, "open": func() -> void:
		setup_road.call()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false  # player_changed can raise a Milestone banner
		print("hint-shot road: ", hint_text.call()), "close": func() -> void: pass})
	shots.append({"name": "hint_road_menu_" + size_tag, "open": func() -> void:
		setup_road.call()
		await root.get_tree().process_frame
		var tp: Node = travel_node.call()
		assert(tp != null, "no travel point in the world")
		root.get_node("EventBus").interaction_menu_requested.emit(tp)
		await root.get_tree().process_frame
		var found := false
		for o: Dictionary in tp.call("get_options"):
			if String(o.get("description", "")).begins_with("The hint points this way."):
				found = true
		assert(found, "no route carries the hint note; hint: " + String(hint_text.call()))
		# The note shows under the menu when its route is focused (the first route is Misty Forest).
		var routes: Array = hud.get("_choice_menu").get("_buttons").get_children()
		(routes[1] as Button).grab_focus()
		await root.get_tree().process_frame
		var shown: String = hud.get("_choice_menu").get("_description").text
		assert(shown.begins_with("The hint points this way."), "focused route shows: " + shown), "close": func() -> void: hud.get("_choice_menu").close()})
	shots.append({"name": "hint_badge_" + size_tag, "open": func() -> void:
		setup_road.call()
		c.injuries = {"internal_injury": 30}
		c.inventory = {"spirit_stone": 50}
		root.get_node("EventBus").player_changed.emit()
		world.get_node("Player").position = Vector2(900, 260)  # below the Village Clinic, which sits at the map's top edge
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		print("hint-shot badge: ", hint_text.call())
		assert(String(hint_text.call()).replace("\n", " ").contains("Village Clinic treats it"), "clinic line lost its source: " + String(hint_text.call())), "close": func() -> void: pass})

	shots.append({"name": "hint_npc_badge_" + size_tag, "open": func() -> void:
		setup_road.call()
		c.realm_index = 1
		c.stage = 0
		c.inventory = {}
		c.sect = {}
		c.realm_index = 2
		c.equipment["armor"] = "boar_hide_jerkin"
		c.professions.clear()
		c.known_recipes.clear()
		for region_id: String in gs.data.regions:
			Exploration.visit(c, region_id)
		c.techniques = {"iron_fist": {"level": Techniques.PRACTICE_LEVEL + 3, "xp": 0.0}, "stone_skin": {"level": Techniques.PRACTICE_LEVEL + 3, "xp": 0.0}}
		for deed: Dictionary in gs.data.deeds.values():
			if String(deed["id"]).begins_with("chore_") and String(deed.get("blocked_by_flag", "")) != "":
				gs.world_flags[String(deed["blocked_by_flag"])] = true
		# The spar line sits below the qi, breakthrough and sect hints, so it is never first for a character that can
		# also meditate; the pointers line (also NPC-only) is, so this case shows that one. Elder Mo is in Qingshi.
		for npc: CharacterData in Npcs.in_region(gs.npcs, gs.data, "qingshi_village"):
			gs.npc_favor[npc.id] = 100
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var first: String = hud.call("first_hint")
		print("hint-shot npc badge: ", first)
		assert(first.contains("here could point out flaws"), "first hint is not the NPC pointers line: " + first)
		assert((hud.get("_hint_badge") as Label).visible, "no gold badge on the NPC hint"), "close": func() -> void: pass})

	# WU-323: a rogue at Foundation Early with no qi in Qingshi gets "Travel to Azure Peak ..."; the capped HUD line keeps
	# the trip, the road marker (WU-283) and the map note (WU-316) point at Azure Peak.
	shots.append({"name": "hint_far_qi_" + size_tag, "open": func() -> void:
		setup_road.call()
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = 0
		c.qi = 0.0
		for attr: String in c.attributes:
			c.attributes[attr] = 1  # a bare newcomer: the fight missions are all too dangerous
		c.sect = {}
		c.inventory = {}
		c.equipment["armor"] = "boar_hide_jerkin"  # no thin-defence line ahead of the qi line
		c.techniques = {"stone_skin": {"level": 99, "xp": 0.0}, "iron_fist": {"level": 99, "xp": 0.0}}  # mastered: no pointers or style lines ahead of the qi line
		c.attributes["comprehension"] = 1  # a slow cultivator, so the far spot saves over a month (FAR_QI_LEAD_DAYS)
		c.injuries.clear()
		for region_id: String in gs.data.regions:
			Exploration.visit(c, region_id)
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var first: String = hud.call("first_hint")
		print("hint-shot far qi: ", first)
		assert(first.contains("Travel to Azure Peak"), "first hint is not the Travel line: " + first)
		assert(String(hud.call("cap_hint", first)).contains("Travel to Azure Peak"), "capped line lost the trip: " + String(hud.call("cap_hint", first)))
		assert(Guidance.hinted_region(gs.data, first, "qingshi_village") == "azure_peak", "hinted region (the map mark and note) is not Azure Peak")
		var tp: Node = travel_node.call()
		assert(tp != null and String(tp.get("hint_region")) == "azure_peak", "road marker does not point at Azure Peak")
		# WU-334: the world map's hint note, read through a run-time load (a parse-time WorldMapScreen reference fails under -s).
		var map_script: GDScript = load("res://src/ui/world_map_screen.gd")
		assert(map_script.hint_note(gs.data, first, "qingshi_village", "azure_peak") == "Your hint points here.", "world map does not mark Azure Peak")
		assert(map_script.hint_note(gs.data, first, "qingshi_village", "qingshi_village") == "", "world map marks the current region"), "close": func() -> void: pass})

	# WU-352: GUIDE-163. An Azure Cloud member at Foundation Middle in Qingshi, ~120 days of meditation short of the next stage: the gather
	# line names Cloud-Sea Cliff in Azure Peak against "here", with durations joined by "and".
	var two_saved: Array = []
	shots.append({"name": "hint_qi_two_spots_" + size_tag, "open": func() -> void:
		setup_road.call()
		two_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.inventory.duplicate(), c.mission_cooldowns.duplicate(), c.attributes.duplicate()])
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = 1
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500, "spent": 0}
		c.equipment["armor"] = "boar_hide_jerkin"
		c.techniques = {"stone_skin": {"level": 99, "xp": 0.0}, "iron_fist": {"level": 99, "xp": 0.0}}
		c.inventory = {}
		c.mission_cooldowns = {}
		c.attributes["comprehension"] = 1  # a slow cultivator, so the far spot saves over a month (FAR_QI_LEAD_DAYS)
		c.injuries.clear()
		for region_id: String in gs.data.regions:
			Exploration.visit(c, region_id)
		# Far enough from the next stage that the far spot saves over FAR_QI_LEAD_DAYS even after the 10-day trip: ~120 days here.
		var here_density := float(Guidance.best_qi_in_region(c, gs.data, "qingshi_village", gs.world_flags)["density"])
		c.qi = maxf(0.0, Cultivation.qi_required(c, gs.data) - 120.0 * Cultivation.qi_per_day(c, gs.data, here_density))
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var gather := ""
		for h: String in Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor):
			if h.contains("Cloud-Sea Cliff"):
				gather = h
		print("hint-shot qi two spots: ", gather, "\n", "\n".join(Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)))
		assert(gather != "", "no hint names Cloud-Sea Cliff")
		# This line names the far spot and then "here" without a place name; "Spirit Spring" only appears in the Travel line (see Follow-ups).
		assert(gather.contains("Azure Peak") and gather.contains("here."), "gather line lacks Azure Peak / here: " + gather)
		var dur := RegEx.create_from_string("\\d+ (?:months?|years?|days?) and \\d+ (?:months?|days?)")
		assert(dur.search(gather) != null, "no 'X and Y' duration in: " + gather)
		var capped: String = hud.call("cap_hint", gather)
		assert(capped.contains("Cloud-Sea Cliff"), "capped line lost Cloud-Sea Cliff: " + capped), "close": func() -> void:
			c.realm_index = two_saved[0]
			c.stage = two_saved[1]
			c.sect = two_saved[2]
			c.techniques = two_saved[3]
			c.equipment = two_saved[4]
			c.inventory = two_saved[5]
			c.mission_cooldowns = two_saved[6]
			c.attributes = two_saved[7]
			two_saved.clear()})

	# WU-309: an Azure Cloud outer disciple at Qi Refining 1st layer with Escort Mortal Villagers on cooldown and no herbs:
	# the capped HUD sect line keeps the mission name and the journal's Next steps shows the full line.
	shots.append({"name": "hint_long_sect_" + size_tag, "open": func() -> void:
		setup_long.call()
		c.realm_index = 1
		c.stage = 0
		c.qi = 0.0
		c.inventory = {}
		c.mission_cooldowns = {"escort_mortal_villagers": c.age_days + 30, "drive_off_den_wolves": c.age_days + 30}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var sect_line := ""
		for h: String in Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor):
			if h.contains("Gather Spirit Herbs") or h.contains("Escort Mortal Villagers"):
				sect_line = h
				break
		print("hint-shot long sect: ", sect_line)
		assert(sect_line != "", "no sect mission hint")
		var capped: String = hud.call("cap_hint", sect_line)
		assert(capped.contains("Gather Spirit Herbs") or capped.contains("Escort Mortal Villagers"), "capped sect line lost the mission name: " + capped)
		assert(sect_line.length() > capped.length() or sect_line == capped, "the journal line (uncapped) is shorter than the capped HUD line"), "close": func() -> void: pass})

	# WU-332: an Inner Disciple at Qi Refining 7th layer with 1290 contribution, one Spirit Herb and Gather Spirit Herbs ready:
	# no "Use your Spirit Herb" HUD line (GUIDE-140), and the journal's Next steps names the Core Disciple rank and its realm (GUIDE-141).
	shots.append({"name": "hint_sect_herbs_" + size_tag, "open": func() -> void:
		setup_long.call()
		c.realm_index = 1
		c.stage = 6
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 1290, "spent": 0}
		c.inventory = {"spirit_herb": 1}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		var dump := "\n".join(lines)
		print("hint-shot sect herbs: ", dump)
		var rank_line := ""
		var first_sect := ""
		for h: String in lines:
			assert(not h.begins_with("Use your Spirit Herb"), "herb line still shown:\n" + dump)
			if rank_line == "" and h.contains("Core Disciple") and h.contains("Foundation Establishment"):
				rank_line = h
			if first_sect == "" and h.begins_with("The best pays"):
				first_sect = h
		assert(rank_line != "", "no Core Disciple / Foundation Establishment line:\n" + dump)
		assert(first_sect != "", "no sect mission line:\n" + dump)
		var mission_name: String = first_sect.get_slice(" contribution: ", 1).get_slice(" (", 0)
		var capped: String = hud.call("cap_hint", first_sect)
		assert(mission_name != "" and capped.contains(mission_name), "capped sect line lost its mission '" + mission_name + "': " + capped + "\n" + dump)
		# Fetch the journal here, not through the show_journal lambda: its captures can be freed by the time a queued shot runs (WU-335).
		var herbs_journal: Control = hud.get("_screens")["toggle_journal"]
		herbs_journal.open()
		for _i in 4:
			await root.get_tree().process_frame
		var parsed: String = (herbs_journal.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains("Core Disciple") and parsed.contains("Foundation Establishment"), "journal Next steps lacks the rank line:\n" + dump), "close": func() -> void: (hud.get("_screens")["toggle_journal"] as Control).close()})

	# WU-331: a QR1 character with a qi deviation, 19 stones and no healing items: the capped HUD line keeps the clinic price
	# and what you hold, and the Village Clinic carries the gold hint marker.
	shots.append({"name": "hint_clinic_short_" + size_tag, "open": func() -> void:
		setup_road.call()
		c.realm_index = 1
		c.stage = 0
		c.sect = {}
		c.injuries = {"qi_deviation": 100}  # full severity: the clinic wants more than the 19 stones held
		c.inventory = {"spirit_stone": 19}
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var first: String = hud.call("first_hint")
		print("hint-shot clinic short: ", first)
		var capped: String = hud.call("cap_hint", first)
		assert(capped.contains("Village Clinic treats it for") and capped.contains("(you have 19)"), "capped clinic line lost its price: " + capped + "\nfull: " + first)
		var marked := false
		for n: Node in world.get_children():
			if "hinted" in n and String(n.get("display_name")).contains("Clinic") and n.get("hinted"):
				marked = true
		assert(marked, "the Village Clinic has no gold hint marker; first hint: " + first), "close": func() -> void: c.injuries.clear()})

	# WU-349: GUIDE-161's heal source. An Azure Cloud outer disciple with a qi deviation, 5 stones and 300 contribution: the HUD
	# hint names the Meridian Mending Pill from the sect treasury and never sends them to the (unaffordable) Village Clinic.
	var heal_saved: Array = []
	shots.append({"name": "hint_heal_treasury_" + size_tag, "open": func() -> void:
		setup_road.call()
		heal_saved.append_array([c.sect.duplicate(), c.inventory.duplicate(), c.injuries.duplicate(true)])
		c.realm_index = 1
		c.stage = 5
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 300, "spent": 0}
		c.injuries = {"qi_deviation": 100}
		c.inventory = {"spirit_stone": 5}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var first: String = hud.call("first_hint")
		var shown: String = (hud.get("_hint") as Label).text
		print("hint-shot heal treasury: ", first, " | HUD: ", shown)
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		var dump := "\n".join(lines)
		assert(first.contains("Meridian Mending Pill") and first.contains("your sect treasury"), "first hint lacks the treasury pill:\n" + first + "\n" + dump)
		var capped: String = hud.call("cap_hint", first)
		assert(capped.contains("Meridian Mending Pill") and capped.contains("your sect treasury"), "capped line lost the treasury pill: " + capped)
		for h: String in lines:
			assert(not h.contains("Village Clinic"), "a hint names the Village Clinic:\n" + dump)
		assert(not shown.contains("Village Clinic"), "HUD names the Village Clinic: " + shown), "close": func() -> void:
			c.sect = heal_saved[0]
			c.inventory = heal_saved[1]
			c.injuries = heal_saved[2]
			heal_saved.clear()})

	# WU-376: GUIDE-183. A rogue at Misty Forest (no clinic) with an internal injury and 5 stones: the injury hint names the nearest
	# clinic, its trip and "(you have 5)".
	var far_saved: Array = []
	shots.append({"name": "hint_injury_far_" + size_tag, "open": func() -> void:
		setup_road.call()
		far_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.injuries.duplicate(true)])
		c.realm_index = 1
		c.stage = 5
		c.sect = {}
		c.injuries = {"internal_injury": 100}
		c.inventory = {"spirit_stone": 5}
		gs.current_region = "misty_forest"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "misty_forest", 40, gs.npc_favor)
		var dump := "\n".join(lines)
		var inj_line := ""
		for h: String in lines:
			if h.contains("(you have 5)") and (h.contains("Clinic") or h.contains("Physician")):
				inj_line = h
				break
		print("hint-shot injury far: ", inj_line, " | HUD: ", (hud.get("_hint") as Label).text)
		assert(inj_line != "", "no hint names a far clinic with (you have 5):\n" + dump)
		assert(inj_line.contains("day"), "the far clinic line gives no trip duration: " + inj_line)
		var capped: String = hud.call("cap_hint", inj_line)
		print("hint-shot injury far capped: ", capped), "close": func() -> void:
			c.realm_index = far_saved[0]
			c.stage = far_saved[1]
			c.sect = far_saved[2]
			c.inventory = far_saved[3]
			c.injuries = far_saved[4]
			far_saved.clear()})

	# WU-383: GUIDE-187. An injured Foundation rogue in Qingshi whose far-qi Travel line points at Azure Peak with its clinic taken out
	# (it has one since C-254): the line opens "Heal first, then travel to Azure Peak"; print whether the capped HUD line keeps it.
	var heal_first_saved: Array = []
	var heal_first_places: Array = []
	shots.append({"name": "hint_heal_before_travel_" + size_tag, "open": func() -> void:
		setup_road.call()
		heal_first_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.injuries.duplicate(true)])
		c.realm_index = 2
		c.stage = 0
		c.qi = 0.0
		c.sect = {}
		c.injuries = {"internal_injury": 100}
		c.inventory = {"spirit_stone": 5}
		var places: Array = gs.data.regions["azure_peak"]["places"]
		heal_first_places.append_array(places)
		places.assign(heal_first_places.filter(func(p: Dictionary) -> bool: return String(p.get("type", "")) != "clinic"))
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 1.0, 20, gs.npcs, gs.world_flags, "qingshi_village", clock.total_days, gs.npc_favor)
		var travel := ""
		for h: String in lines:
			if h.begins_with("Heal first, then travel to Azure Peak ("):
				travel = h
				break
		print("hint-shot heal first: ", travel, " | HUD: ", (hud.get("_hint") as Label).text)
		assert(travel.contains("which has no healer:"), "far-qi line lacks the heal-first warning:\n" + "\n".join(lines))
		var capped: String = hud.call("cap_hint", travel)
		print("hint-shot heal first capped keeps warning: ", capped.contains("Heal first"), " | ", capped)
		# WU-384: the capped HUD line (first 120 chars) keeps the warning that now leads the line.
		assert(capped.substr(0, 120).contains("Heal first, then travel to"), "capped HUD line lost the heal-first warning: " + capped)
		print("hint-shot heal first full line length: ", travel.length()), "close": func() -> void:
			(gs.data.regions["azure_peak"]["places"] as Array).assign(heal_first_places)
			c.realm_index = heal_first_saved[0]
			c.stage = heal_first_saved[1]
			c.sect = heal_first_saved[2]
			c.inventory = heal_first_saved[3]
			c.injuries = heal_first_saved[4]
			heal_first_saved.clear()
			heal_first_places.clear()})

	# WU-365: GUIDE-175. A rogue at Qi Refining 8 with ~1400 stones: the sect hint names what Azure Cloud Sect gives its
	# members; the capped HUD line keeps the sect's name.
	var rogue_saved: Array = []
	shots.append({"name": "hint_rogue_join_" + size_tag, "open": func() -> void:
		setup_road.call()
		rogue_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.injuries.duplicate(true)])
		c.realm_index = gs.data.realm_index_of("qi_refining")
		c.stage = 7
		c.sect = {}
		c.injuries = {}
		c.inventory = {"spirit_stone": 1400}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		var dump := "\n".join(lines)
		var join_line := ""
		for h: String in lines:
			if h.to_lower().contains("join azure cloud sect"):
				join_line = h
				break
		print("hint-shot rogue join: ", join_line)
		assert(join_line.contains("members gather qi x1.5"), "no perks sentence in the join hint:\n" + dump)
		var capped: String = hud.call("cap_hint", join_line)
		assert(capped.to_lower().contains("join azure cloud sect"), "capped HUD line lost the join: " + capped)
		# WU-377: GUIDE-182. The perks lead the sentence, so the capped HUD line (first 120 chars) keeps them.
		assert(capped.contains("members gather qi x"), "capped HUD line lost the perks: " + capped)
		print("hint-shot rogue join capped: ", capped), "close": func() -> void:
			c.realm_index = rogue_saved[0]
			c.stage = rogue_saved[1]
			c.sect = rogue_saved[2]
			c.inventory = rogue_saved[3]
			c.injuries = rogue_saved[4]
			rogue_saved.clear()})

	# WU-362: the sect hall's join prompt lists what membership gives; the description must fit inside the menu.
	var join_saved: Array = []
	var join_hall: Node = load("res://src/world/interactables/sect_hall.gd").new()
	shots.append({"name": "sect_join_prompt_" + size_tag, "open": func() -> void:
		join_saved.append_array([c.realm_index, c.stage, c.sect.duplicate()])
		c.realm_index = gs.data.realm_index_of("qi_refining")
		c.stage = 2
		c.sect = {}
		join_hall.call("_ask", "join:azure_cloud_sect")
		hud.get("_choice_menu").open_for(join_hall)
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		var menu: Control = hud.get("_choice_menu")
		var vp := root.get_visible_rect()
		var text: String = join_hall.confirm_text(c, gs.data, "join:azure_cloud_sect")
		print("sect-join-shot: ", text)
		assert(text.contains("Members gather qi x"), "no perks in the join prompt: " + text)
		assert(vp.encloses(menu.get_global_rect()), "join prompt menu leaves the viewport"), "close": func() -> void:
			hud.get("_choice_menu").close()
			c.realm_index = join_saved[0]
			c.stage = join_saved[1]
			c.sect = join_saved[2]
			join_saved.clear()})

	# WU-350: GUIDE-153's abode hint. A rogue at Qi Refining 5 with 400 stones and no abode: the journal's Next steps names the
	# Waterfall Cave and its 300-stone price, and the capped HUD line keeps the cave's name.
	var abode_saved: Array = []
	shots.append({"name": "hint_abode_" + size_tag, "open": func() -> void:
		setup_road.call()
		abode_saved.append_array([c.sect.duplicate(), c.inventory.duplicate(), c.abode, c.injuries.duplicate(true)])
		c.realm_index = 1
		c.stage = 5
		c.sect = {}
		c.abode = ""
		c.injuries = {}
		c.inventory = {"spirit_stone": 400}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		var dump := "\n".join(lines)
		var abode_line := ""
		for h: String in lines:
			if h.contains("Waterfall Cave"):
				abode_line = h
				break
		print("hint-shot abode: ", abode_line)
		assert(abode_line != "" and abode_line.contains("300"), "no abode line naming the Waterfall Cave and 300:\n" + dump)
		var capped: String = hud.call("cap_hint", abode_line)
		assert(capped.contains("Waterfall Cave"), "capped abode line lost the cave: " + capped)
		var abode_journal: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(abode_journal, "Next steps")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (abode_journal.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains("Waterfall Cave") and parsed.contains("300"), "journal Next steps lacks the abode line:\n" + parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.sect = abode_saved[0]
			c.inventory = abode_saved[1]
			c.abode = abode_saved[2]
			c.injuries = abode_saved[3]
			abode_saved.clear()})

	# WU-336: an Azure Cloud outer disciple at Foundation Early with no armor, no body art and 100 contribution: the thin-defence line
	# names the sect treasury (GUIDE-144); the capped HUD line still leads with the defence warning, the journal's Next steps has the treasury.
	shots.append({"name": "hint_thin_treasury_" + size_tag, "open": func() -> void:
		setup_long.call()
		c.realm_index = 2
		c.stage = 0
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 100, "spent": 0}
		c.equipment.erase("armor")
		c.techniques.clear()
		c.inventory = {}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		var dump := "\n".join(lines)
		print("hint-shot thin treasury: ", dump)
		var thin := ""
		for h: String in lines:
			if h.begins_with("Your defence is thin"):
				thin = h
				break
		assert(thin != "", "no thin-defence line:\n" + dump)
		assert(thin.contains("your sect treasury"), "thin-defence line lacks the treasury:\n" + dump)
		var capped: String = hud.call("cap_hint", thin)
		assert(capped.begins_with("Your defence is thin."), "capped line lost its opening: " + capped)
		var treasury_journal: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(treasury_journal, "Next steps")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (treasury_journal.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains("your sect treasury"), "journal Next steps lacks the treasury:\n" + dump), "close": func() -> void: (hud.get("_screens")["toggle_journal"] as Control).close()})

	# WU-351: an Azure Cloud Inner Disciple with 7773 contribution and 1296 stones: the HUD status shows both on the currency line.
	var contrib_saved: Array = []
	shots.append({"name": "hud_contribution_" + size_tag, "open": func() -> void:
		setup_long.call()
		contrib_saved.append_array([c.sect.duplicate(), c.inventory.duplicate()])
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 7773, "spent": 0}
		c.inventory["spirit_stone"] = 1296
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		var status_text: String = (hud.get("_currency") as Label).text
		assert(status_text.contains("Spirit Stones: 1296   Contribution: 7773"), "HUD lacks the contribution:\n" + status_text), "close": func() -> void:
			c.sect = contrib_saved[0]
			c.inventory = contrib_saved[1]
			contrib_saved.clear()
			root.get_node("EventBus").player_changed.emit()})

	# WU-345: GUIDE-152's Inner Disciple at Foundation Peak with Iron Fist mastered, no body art or armor: the trial advice
	# names Stone Skin Tempering, and no HUD line tells them to grow a stage.
	var peak_saved: Array = []
	shots.append({"name": "hint_trial_peak_" + size_tag, "open": func() -> void:
		setup_long.call()
		peak_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.inventory.duplicate()])
		c.realm_index = Guidance.THIN_DEFENCE_REALM
		c.stage = gs.data.realms[Guidance.THIN_DEFENCE_REALM].stage_count() - 1
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500, "spent": 0}
		c.techniques = {"iron_fist": {"level": gs.data.techniques["iron_fist"].max_level, "xp": 0.0}}
		c.equipment = {}
		c.inventory = {}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		var dump := "\n".join(lines)
		print("hint-shot trial peak: ", dump)
		var named := false
		for h: String in lines:
			assert(not h.contains("grow a stage"), "a hint says grow a stage at the last stage:\n" + dump)
			if h.contains("Stone Skin Tempering"):
				named = true
		assert(named, "no hint names Stone Skin Tempering:\n" + dump)
		var shown: String = (hud.get("_hint") as Label).text
		assert(not shown.contains("grow a stage"), "HUD says grow a stage: " + shown), "close": func() -> void:
			c.realm_index = peak_saved[0]
			c.stage = peak_saved[1]
			c.sect = peak_saved[2]
			c.techniques = peak_saved[3]
			c.equipment = peak_saved[4]
			c.inventory = peak_saved[5]})

	# WU-353: GUIDE-162's practice target. An Azure Cloud Inner Disciple at Foundation Peak with Iron Fist at level 2,
	# Stone Skin Tempering learned and armor worn, at the recruitment hall: the trial advice names the level to reach.
	var prac_saved: Array = []
	shots.append({"name": "hint_practice_target_" + size_tag, "open": func() -> void:
		setup_long.call()
		prac_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.inventory.duplicate(), c.mission_cooldowns.duplicate(), c.attributes.duplicate()])
		c.realm_index = 2
		c.stage = gs.data.realms[2].stage_count() - 1
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500, "spent": 0}
		c.techniques = {"iron_fist": {"level": 2, "xp": 0.0}, "stone_skin": {"level": 1, "xp": 0.0}}
		c.equipment = {"armor": "boar_hide_jerkin"}
		c.inventory = {}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var target: int = Techniques.typical_level(gs.data, c.realm_index, "iron_fist")
		var want := "to level %d (now 2)" % target
		var trial: String = Guidance._sect_hint(c, gs.data, "qingshi_village")
		assert(trial.contains(want), "trial line lacks '" + want + "':\n" + trial)
		print("hint-shot practice target: ", trial)
		# WU-360: GUIDE-169 puts the advice before the odds, so the 120-char HUD cap keeps the lever.
		var capped: String = hud.call("cap_hint", trial)
		assert(capped.contains("Core Disciple") and capped.contains(" trial "), "capped line lost its opening: " + capped)
		assert(capped.contains("Iron Fist"), "capped HUD trial line lost 'Iron Fist': " + capped)
		var prac_journal: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(prac_journal, "Next steps")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (prac_journal.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains(want), "journal Next steps lacks '" + want + "':\n" + parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = prac_saved[0]
			c.stage = prac_saved[1]
			c.sect = prac_saved[2]
			c.techniques = prac_saved[3]
			c.equipment = prac_saved[4]
			c.inventory = prac_saved[5]
			c.mission_cooldowns = prac_saved[6]
			prac_saved.clear()})

	# WU-361: GUIDE-164's body-art target. As hint_practice_target, but Iron Fist is already at the typical level, so the
	# lever is Stone Skin Tempering (level 1): the trial line says "practise Stone Skin Tempering to level N (now 1)".
	var body_saved: Array = []
	shots.append({"name": "hint_body_art_target_" + size_tag, "open": func() -> void:
		setup_long.call()
		body_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.inventory.duplicate(), c.mission_cooldowns.duplicate()])
		c.realm_index = 2
		c.stage = gs.data.realms[2].stage_count() - 1
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500, "spent": 0}
		var fist_level: int = Techniques.typical_level(gs.data, c.realm_index, "iron_fist")
		c.techniques = {"iron_fist": {"level": fist_level, "xp": 0.0}, "stone_skin": {"level": 1, "xp": 0.0}}
		c.equipment = {"armor": "boar_hide_jerkin"}
		c.inventory = {}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var skin_target: int = Techniques.typical_level(gs.data, c.realm_index, "stone_skin")
		var body_want := "practise Stone Skin Tempering to level %d (now 1)" % skin_target
		var body_trial: String = Guidance._sect_hint(c, gs.data, "qingshi_village")
		assert(body_trial.contains(body_want), "trial line lacks '" + body_want + "':\n" + body_trial)
		assert(not body_trial.contains("practise Iron Fist"), "trial line practises Iron Fist:\n" + body_trial)
		print("hint-shot body art target: ", body_trial)
		var body_journal: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(body_journal, "Next steps")
		for _i in 3:
			await root.get_tree().process_frame
		var body_parsed: String = (body_journal.get("_text") as RichTextLabel).get_parsed_text()
		assert(body_parsed.contains(body_want), "journal Next steps lacks '" + body_want + "':\n" + body_parsed)
		assert(not body_parsed.contains("practise Iron Fist"), "journal practises Iron Fist:\n" + body_parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = body_saved[0]
			c.stage = body_saved[1]
			c.sect = body_saved[2]
			c.techniques = body_saved[3]
			c.equipment = body_saved[4]
			c.inventory = body_saved[5]
			c.mission_cooldowns = body_saved[6]
			body_saved.clear()})

	# WU-363: GUIDE-158's treasury method hint. An Azure Cloud Inner Disciple at Qi Refining 5 whose main method is the starter
	# one, with 1200 contribution: the hint list names the treasury's method with both rates and where to learn it; the capped HUD
	# line keeps its opening. Under the cost the "Learn it" sentence is gone.
	var method_saved: Array = []
	shots.append({"name": "hint_sect_method_" + size_tag, "open": func() -> void:
		setup_long.call()
		method_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.inventory.duplicate(), c.main_method])
		c.realm_index = gs.data.realm_index_of("qi_refining")
		c.stage = 4
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 1200, "spent": 0}
		c.inventory = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var offer: Dictionary = Guidance.sect_method_offer(c, gs.data)
		assert(not offer.is_empty(), "no sect method offer for the Inner Disciple with 1200 contribution")
		var tech_name: String = gs.data.techniques[offer["tech_id"]].name
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		var dump := "\n".join(lines)
		var found := ""
		for h: String in lines:
			if h.contains("Your sect treasury hands out the " + tech_name):
				found = h
		assert(found != "", "no sect method hint:\n" + dump)
		assert(found.count(" x") >= 2, "hint lacks both rates: " + found)
		assert(found.contains("Claim it at the sect treasury"), "hint lacks the learn sentence: " + found)
		var capped: String = hud.call("cap_hint", found)
		assert(capped.contains("sect treasury hands out") and capped.contains("(qi x") and capped.contains(", yours x"), "capped line lost its rates: " + capped)
		print("hint-shot sect method: ", found, " | capped: ", capped)
		c.sect["contribution"] = int(offer["cost"]) - 1
		var poor: String = Guidance.sect_method_hint(c, gs.data)
		assert(not poor.contains("Learn it"), "short of the cost still says Learn it: " + poor)
		c.sect["contribution"] = 1200
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame, "close": func() -> void:
			c.realm_index = method_saved[0]
			c.stage = method_saved[1]
			c.sect = method_saved[2]
			c.techniques = method_saved[3]
			c.inventory = method_saved[4]
			c.main_method = method_saved[5]
			method_saved.clear()})

	# WU-370: the busiest HUD. An Azure Cloud Inner Disciple at Foundation Peak in Qingshi with one artifact life, an injury,
	# a duty shortfall, an open order due soon and a hopeless Core Disciple trial: the hint panel keeps the lives line first,
	# shows at most the configured number of lines and stays on screen.
	var busy_saved: Array = []
	shots.append({"name": "hud_busy_" + size_tag, "open": func() -> void:
		setup_long.call()
		busy_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.inventory.duplicate(), c.mission_cooldowns.duplicate(), c.artifact_lives, c.injuries.duplicate(), c.commissions.duplicate(true), c.age_days])
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = gs.data.realms[c.realm_index].stage_count() - 1
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500, "spent": 0, "month_earned": 0}
		c.techniques = {}
		c.equipment = {}
		c.inventory = {"spirit_stone": 120}
		c.mission_cooldowns = {}
		c.artifact_lives = 1
		c.injuries = {"qi_deviation": 100}
		c.age_days = c.age_days - c.age_days % Calendar.DAYS_PER_MONTH + Calendar.DAYS_PER_MONTH - 3
		c.commissions = []
		gs.current_region = "qingshi_village"
		gs.call("_commissions_month", "alchemist")
		for order: Dictionary in c.commissions:
			order["due_day"] = clock.total_days + 4
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var full: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", clock.total_days, gs.npc_favor)
		print("hint-shot busy (", full.size(), " hints): ", "\n".join(full))
		var shown: Array = (hud.get("_hint_lines") as PackedStringArray).duplicate()
		assert(not shown.is_empty(), "busy HUD shows no hint")
		assert(String(shown[0]).begins_with("Your Creation Artifact"), "lives line not first: " + String(shown[0]))
		var hint_label: Label = hud.get("_hint")
		var panel: Control = hud.get("_status_panel")
		var visible_lines := hint_label.text.split("\n").size() if hint_label.visible else 0
		assert(visible_lines <= int(root.get_node("Settings").call("get_value", "hud_hints")), "more hint lines than the setting allows: " + hint_label.text)
		# WU-252: with an injury _fit_status_panel drops the hint lines by design (the journal carries them); the panel must still fit.
		var view: Vector2 = hud.get_viewport().get_visible_rect().size
		assert(panel.get_global_rect().end.y <= view.y, "status panel runs off screen: " + str(panel.get_global_rect()))
		print("hint-shot busy: ", visible_lines, " visible hint lines, panel ", panel.get_global_rect()), "close": func() -> void:
			c.realm_index = busy_saved[0]
			c.stage = busy_saved[1]
			c.sect = busy_saved[2]
			c.techniques = busy_saved[3]
			c.equipment = busy_saved[4]
			c.inventory = busy_saved[5]
			c.mission_cooldowns = busy_saved[6]
			c.artifact_lives = busy_saved[7]
			c.injuries = busy_saved[8]
			c.commissions = busy_saved[9]
			c.age_days = busy_saved[10]
			busy_saved.clear()
			root.get_node("EventBus").player_changed.emit()})

	# WU-364: GUIDE-168's faster-spot clause and GUIDE-171's hopeless-trial wording, read from the journal's Goals section.
	# (a) Azure Cloud Inner Disciple at Foundation Early in qingshi_village; (b) Foundation Peak Inner Disciple, bare of techniques,
	# the Core Disciple trial open and hopeless.
	var goals_saved: Array = []
	var goals_save := func() -> void:
		goals_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.inventory.duplicate(), c.mission_cooldowns.duplicate()])
	var goals_restore := func() -> void:
		(hud.get("_screens")["toggle_journal"] as Control).close()
		c.realm_index = goals_saved[0]
		c.stage = goals_saved[1]
		c.sect = goals_saved[2]
		c.techniques = goals_saved[3]
		c.equipment = goals_saved[4]
		c.inventory = goals_saved[5]
		c.mission_cooldowns = goals_saved[6]
		goals_saved.clear()
	shots.append({"name": "journal_goals_realm_" + size_tag, "open": func() -> void:
		setup_long.call()
		goals_save.call()
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = 0
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 0, "spent": 0}
		c.techniques = {}
		c.inventory = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var gj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(gj, "Goals")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (gj.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains(" at Cloud-Sea Cliff in Azure Peak)"), "journal realm goal lacks the faster-spot clause:\n" + parsed), "close": goals_restore})
	shots.append({"name": "journal_goals_rank_" + size_tag, "open": func() -> void:
		setup_long.call()
		goals_save.call()
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = gs.data.realms[c.realm_index].stage_count() - 1
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500, "spent": 0}
		c.techniques = {}
		c.equipment = {}
		c.inventory = {}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var rank_line := ""
		for l: String in Guidance.goals(c, gs.data, gs.world_flags, gs.clan, 1.0, gs.current_region, int(root.get_node("GameClock").total_days)):
			if l.begins_with("Become "):
				rank_line = l
		assert(rank_line.contains("is beyond you yet"), "rank goal not hopeless: " + rank_line)
		var gj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(gj, "Goals")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (gj.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains("is beyond you yet"), "journal rank goal lacks 'is beyond you yet':\n" + parsed)
		assert(not parsed.contains("you can seek promotion"), "journal invites the hopeless trial:\n" + parsed), "close": goals_restore})

	# WU-366: GUIDE-176. A rogue at Qi Refining 8 with no abode and 120 stones: the journal's Goals section lists all three clan needs.
	var clan_saved: Array = []
	shots.append({"name": "journal_clan_goal_" + size_tag, "open": func() -> void:
		setup_long.call()
		clan_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.abode, gs.clan, c.life_stats.duplicate(), c.techniques.duplicate(true)])
		# Goals only show once the First goals ladder is done: a style learned, a fight won, five encounters.
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))
		c.life_stats["encounters"] = maxi(5, int(c.life_stats.get("encounters", 0)))
		c.realm_index = 1
		c.stage = 7
		c.qi = 0.0
		c.sect = {}
		c.abode = ""
		c.inventory = {"spirit_stone": 120}
		gs.clan = null
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var want_head := "Found a clan: reach Foundation Establishment, claim an abode as its seat ("
		var want_tail := ") and gather 500 spirit stones (you have 120)."
		var clan_line := ""
		for l: String in Guidance.goals(c, gs.data, gs.world_flags, gs.clan, 1.0, gs.current_region, int(root.get_node("GameClock").total_days)):
			if l.begins_with("Found a clan"):
				clan_line = l
		assert(clan_line.begins_with(want_head) and clan_line.ends_with(want_tail), "clan goal line wrong: " + clan_line)
		var cj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(cj, "Goals")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (cj.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains(want_head), "journal lacks the clan goal:\n" + parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = clan_saved[0]
			c.stage = clan_saved[1]
			c.sect = clan_saved[2]
			c.inventory = clan_saved[3]
			c.abode = clan_saved[4]
			gs.clan = clan_saved[5]
			c.life_stats = clan_saved[6]
			c.techniques = clan_saved[7]
			clan_saved.clear()})

	# WU-380: GUIDE-189. An Azure Cloud Outer Disciple Alchemist with 500 contribution whose next recipe is Meridian Mending Pill:
	# the journal's Goals section says its scroll can be claimed from the sect treasury.
	var recipe_saved: Array = []
	shots.append({"name": "journal_recipe_treasury_" + size_tag, "open": func() -> void:
		setup_long.call()
		recipe_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.professions.duplicate(true), c.known_recipes.duplicate(), c.life_stats.duplicate()])
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))
		c.life_stats["encounters"] = maxi(5, int(c.life_stats.get("encounters", 0)))
		c.realm_index = 1
		c.stage = 3
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 500, "spent": 0}
		c.inventory = {}
		c.professions = {"alchemist": {"rank": 1, "xp": 0.0}}
		c.known_recipes.clear()
		for rid: String in gs.data.recipes:
			var r: Dictionary = gs.data.recipes[rid]
			if String(r.get("profession", "")) == "alchemist" and int(r.get("min_rank", 0)) < 1:
				c.known_recipes.append(rid)
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var cost := int(Sects.shop_entry(c, gs.data, "recipe_meridian_mending_pill")["contribution"])
		var want := "Its scroll: claim it from your sect treasury for %d contribution." % cost
		var recipe_line := ""
		for l: String in Guidance.goals(c, gs.data, gs.world_flags, gs.clan, 1.0, gs.current_region, int(root.get_node("GameClock").total_days)):
			if l.begins_with("Next recipe: Meridian Mending Pill"):
				recipe_line = l
		assert(recipe_line.ends_with(want), "recipe goal line wrong: " + recipe_line)
		var rj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(rj, "Goals")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (rj.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains(want), "journal lacks the treasury scroll clause:\n" + parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = recipe_saved[0]
			c.stage = recipe_saved[1]
			c.sect = recipe_saved[2]
			c.inventory = recipe_saved[3]
			c.professions = recipe_saved[4]
			c.known_recipes = recipe_saved[5]
			c.life_stats = recipe_saved[6]
			recipe_saved.clear()})

	# WU-389: C-260. An Azure Cloud Inner Disciple at Foundation Peak short of the Core Forming Pill's stones: the journal's pill
	# goal ends by saying a Core Disciple could claim it from the treasury (cost read from data).
	var core_pill_saved: Array = []
	shots.append({"name": "journal_core_pill_rank_" + size_tag, "open": func() -> void:
		setup_long.call()
		core_pill_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.breakthrough_pill, c.life_stats.duplicate()])
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))
		c.life_stats["encounters"] = maxi(5, int(c.life_stats.get("encounters", 0)))
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = gs.data.realms[c.realm_index].stage_count() - 1
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 4000, "spent": 0}
		c.inventory = {"spirit_stone": 717}
		c.breakthrough_pill = ""
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var cost := int(Sects.shop_entry(c, gs.data, "core_forming_pill")["contribution"])
		# GUIDE-197: a hopeless rank trial adds ", once you can pass the rank's trial" after the cost, so match the clause itself.
		var want := "As Core Disciple you could claim it for %d contribution" % cost
		var pill_line := ""
		for l: String in Guidance.goals(c, gs.data, gs.world_flags, gs.clan, 1.0, gs.current_region, int(root.get_node("GameClock").total_days)):
			if l.contains(want):
				pill_line = l
		print("hint-shot core pill goal: ", pill_line)
		assert(pill_line != "", "no goal line carries the rank clause")
		var pj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(pj, "Goals")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (pj.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains(want), "journal lacks the Core pill rank clause:\n" + parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = core_pill_saved[0]
			c.stage = core_pill_saved[1]
			c.sect = core_pill_saved[2]
			c.inventory = core_pill_saved[3]
			c.breakthrough_pill = core_pill_saved[4]
			c.life_stats = core_pill_saved[5]
			core_pill_saved.clear()})

	# WU-398 (b): GUIDE-197. A Foundation Peak Inner Disciple whose Core Disciple trial is Deadly (no style, no armor):
	# the Core Forming Pill goal says the claim waits until they can pass the rank's trial.
	var core_trial_saved: Array = []
	shots.append({"name": "journal_core_pill_trial_" + size_tag, "open": func() -> void:
		setup_long.call()
		core_trial_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.breakthrough_pill, c.life_stats.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate()])
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))
		c.life_stats["encounters"] = maxi(5, int(c.life_stats.get("encounters", 0)))
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = gs.data.realms[c.realm_index].stage_count() - 1
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 4000, "spent": 0}
		c.inventory = {"spirit_stone": 717}
		c.breakthrough_pill = ""
		c.techniques = {}
		c.equipment = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var trial_line := ""
		for l: String in Guidance.goals(c, gs.data, gs.world_flags, gs.clan, 1.0, gs.current_region, int(root.get_node("GameClock").total_days)):
			if l.contains("As Core Disciple you could claim it for"):
				trial_line = l
		print("hint-shot core pill trial goal: ", trial_line)
		assert(trial_line.ends_with("once you can pass the rank's trial."), "pill goal ignores the hopeless trial: " + trial_line)
		var tj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(tj, "Goals")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (tj.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains("once you can pass the rank's trial"), "journal lacks the trial clause:\n" + parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = core_trial_saved[0]
			c.stage = core_trial_saved[1]
			c.sect = core_trial_saved[2]
			c.inventory = core_trial_saved[3]
			c.breakthrough_pill = core_trial_saved[4]
			c.life_stats = core_trial_saved[5]
			c.techniques = core_trial_saved[6]
			c.equipment = core_trial_saved[7]
			core_trial_saved.clear()})

	# WU-398 (c): GUIDE-200. A Blacksmith with an open Iron Sword order holding Iron Essence: the sell offer's sum leaves the
	# ore the order still needs out (selling everything would pay more).
	var keeps_saved: Array = []
	shots.append({"name": "hint_sell_keeps_order_" + size_tag, "open": func() -> void:
		setup_long.call()
		keeps_saved.append_array([c.professions.duplicate(true), c.commissions.duplicate(true), c.inventory.duplicate(), c.sect.duplicate()])
		var today: int = int(root.get_node("GameClock").total_days)
		c.professions["blacksmith"] = {"rank": 0, "xp": 0.0}
		c.sect = {}
		c.inventory = {"iron_essence": 20, "cold_iron": 20, "spirit_herb": 10}  # QA-180: a kept id is left out whole, so a second ore must remain to sell
		c.commissions = []
		gs.current_region = "qingshi_village"
		var free_offer := Guidance.sell_offer(c, gs.data, "qingshi_village", gs.world_flags)
		c.commissions = [{"profession": "blacksmith", "item": "iron_sword", "count": 1, "reward": 30, "xp": 5.0, "due_day": today + 10, "recipe": "iron_sword"}]
		var kept_offer := Guidance.sell_offer(c, gs.data, "qingshi_village", gs.world_flags)
		var keep := Guidance.sell_keep(c, gs.data, gs.world_flags)
		print("hint-shot sell keeps order: free ", free_offer, " kept ", kept_offer, " keep ", keep)
		assert(int(keep.get("iron_essence", 0)) >= 2, "setup: the order does not keep Iron Essence: " + str(keep))
		assert(not free_offer.is_empty(), "setup: nothing sells without the order")
		assert(not kept_offer.is_empty() and int(kept_offer["total"]) < int(free_offer["total"]), "the sell sum still counts the ore the order needs, or nothing else sells: " + str(kept_offer))
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var kj: Control = hud.get("_screens")["toggle_journal"]
		var sell_line := "Sell your ore to the Merchant Sun here (about %d stones) first." % int(kept_offer["total"])
		kj.open()
		await _scroll_to_text(kj, sell_line)
		var kparsed: String = (kj.get("_text") as RichTextLabel).get_parsed_text()
		assert(kparsed.contains(sell_line), "journal lacks the sell hint:\n" + kparsed)
		print("hint-shot sell keeps order: journal shows the sell hint (", kept_offer["total"], " stones)"), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.professions = keeps_saved[0]
			c.commissions = keeps_saved[1]
			c.inventory = keeps_saved[2]
			c.sect = keeps_saved[3]
			keeps_saved.clear()})

	# WU-378: GUIDE-185 + GUIDE-186. A Foundation rogue in Qingshi with no armor or body art and 1000 stones: the capped HUD line
	# leads with the body manual sold here; the journal's clan goal names the Waterfall Cave.
	var thin_local_saved: Array = []
	shots.append({"name": "hint_thin_defence_local_" + size_tag, "open": func() -> void:
		setup_long.call()
		thin_local_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.abode, gs.clan, c.life_stats.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.injuries.duplicate(true)])
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))
		c.life_stats["encounters"] = maxi(5, int(c.life_stats.get("encounters", 0)))
		c.realm_index = 2
		c.stage = 0
		c.qi = 0.0
		c.sect = {}
		c.abode = ""
		c.techniques.clear()
		c.equipment.erase("armor")
		c.injuries.clear()
		c.inventory = {"spirit_stone": 1000}
		gs.clan = null
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", clock.total_days, gs.npc_favor)
		var thin_line := ""
		for h: String in lines:
			if h.contains("Your defence is thin"):
				thin_line = h
				break
		var want := "Your defence is thin. Buy Manual: Stone Skin Tempering"
		print("hint-shot thin local: ", thin_line, " | HUD: ", (hud.get("_hint") as Label).text)
		assert(thin_line.begins_with(want), "thin-defence line wrong:\n" + "\n".join(lines))
		var capped: String = hud.call("cap_hint", thin_line)
		assert(capped.begins_with(want), "capped line lost the manual: " + capped)
		assert(String((hud.get("_hint") as Label).text).replace("\n", " ").contains(want), "HUD hint lacks the manual: " + (hud.get("_hint") as Label).text)
		var cj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(cj, "Goals")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (cj.get("_text") as RichTextLabel).get_parsed_text()
		print("hint-shot thin local journal: ", parsed.substr(0, 700))
		assert(parsed.contains("Waterfall Cave"), "journal clan goal lacks the Waterfall Cave:\n" + parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = thin_local_saved[0]
			c.stage = thin_local_saved[1]
			c.sect = thin_local_saved[2]
			c.inventory = thin_local_saved[3]
			c.abode = thin_local_saved[4]
			gs.clan = thin_local_saved[5]
			c.life_stats = thin_local_saved[6]
			c.techniques = thin_local_saved[7]
			c.equipment = thin_local_saved[8]
			c.injuries = thin_local_saved[9]
			thin_local_saved.clear()})

	# WU-381: GUIDE-188. Same character as WU-378 but holding only the manual price + 10 stones: the capped HUD line still leads with
	# the manual, and the full hint names no armor costing more than the 10 stones left over.
	var thin_budget_saved: Array = []
	shots.append({"name": "hint_thin_defence_budget_" + size_tag, "open": func() -> void:
		setup_long.call()
		thin_budget_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.abode, gs.clan, c.life_stats.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.injuries.duplicate(true)])
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))
		c.life_stats["encounters"] = maxi(5, int(c.life_stats.get("encounters", 0)))
		c.realm_index = 2
		c.stage = 0
		c.qi = 0.0
		c.sect = {}
		c.abode = ""
		c.techniques.clear()
		c.equipment.erase("armor")
		c.injuries.clear()
		c.inventory = {"spirit_stone": 0}
		gs.clan = null
		gs.current_region = "qingshi_village"
		var manual: Dictionary = Guidance._body_manual_merchant(c, gs.data, "qingshi_village")
		var price: int = Guidance.merchant_price(c, gs.data, "qingshi_village", String(manual["item_id"]))
		c.inventory = {"spirit_stone": price + 10}
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", clock.total_days, gs.npc_favor)
		var thin_line := ""
		for h: String in lines:
			if h.contains("Your defence is thin"):
				thin_line = h
				break
		var want := "Your defence is thin. Buy Manual: Stone Skin Tempering"
		print("hint-shot thin budget (", price + 10, " stones): ", thin_line, " | HUD: ", (hud.get("_hint") as Label).text)
		assert(thin_line.begins_with(want), "thin-defence line wrong:\n" + "\n".join(lines))
		assert(String((hud.get("_hint") as Label).text).replace("\n", " ").contains(want), "HUD hint lacks the manual: " + (hud.get("_hint") as Label).text)
		var re := RegEx.new()
		re.compile("sells [^.]*? for (\\d+) stones")
		var armor_seen := 0
		for m in re.search_all(thin_line.substr(maxi(0, thin_line.find("and learn it.")))):
			if not m.get_string().contains("Manual"):
				armor_seen += 1
				assert(int(m.get_string(1)) <= 10, "armor over the 10 stones left: " + thin_line)
		print("hint-shot thin budget: armor mentions after the manual = ", armor_seen), "close": func() -> void:
			c.realm_index = thin_budget_saved[0]
			c.stage = thin_budget_saved[1]
			c.sect = thin_budget_saved[2]
			c.inventory = thin_budget_saved[3]
			c.abode = thin_budget_saved[4]
			gs.clan = thin_budget_saved[5]
			c.life_stats = thin_budget_saved[6]
			c.techniques = thin_budget_saved[7]
			c.equipment = thin_budget_saved[8]
			c.injuries = thin_budget_saved[9]
			thin_budget_saved.clear()})

	# WU-387: GUIDE-196. Azure Cloud Inner Disciple, Foundation Early, no method or armor or body art, 1000 contribution: the treasury's
	# method leads the HUD hints; the log says whether the thin-defence line is still shown at the default hint count.
	var method_first_saved: Array = []
	shots.append({"name": "hint_method_first_" + size_tag, "open": func() -> void:
		setup_long.call()
		method_first_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.abode, gs.clan, c.life_stats.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.injuries.duplicate(true), c.main_method, c.breakthrough_pill])
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))
		c.life_stats["encounters"] = maxi(5, int(c.life_stats.get("encounters", 0)))
		c.realm_index = 2
		c.stage = 0
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 1000, "spent": 0}
		c.abode = ""
		c.techniques.clear()
		c.main_method = ""
		c.breakthrough_pill = "core_forming_pill"  # 1000 contribution cannot cover both the 700 manual and the 3200 pill reserve, so hold the pill
		c.equipment.erase("armor")
		c.injuries.clear()
		gs.clan = null
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		print("hint-shot method first offer: ", Guidance.sect_method_offer(c, gs.data), " leads=", Guidance._method_offer_leads(c, gs.data))
		var hud_text: String = (hud.get("_hint") as Label).text
		var want := "Your sect treasury hands out the"
		print("hint-shot method first: HUD: ", hud_text)
		assert(hud_text.trim_prefix("> ").begins_with(want), "HUD hint does not lead with the treasury method: " + hud_text)
		var shown: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", clock.total_days, gs.npc_favor)
		var thin_shown := false
		for h: String in shown:
			thin_shown = thin_shown or h.contains("Your defence is thin")
		print("hint-shot method first: thin-defence line among the ", shown.size(), " shown hints = ", thin_shown), "close": func() -> void:
			c.realm_index = method_first_saved[0]
			c.stage = method_first_saved[1]
			c.sect = method_first_saved[2]
			c.inventory = method_first_saved[3]
			c.abode = method_first_saved[4]
			gs.clan = method_first_saved[5]
			c.life_stats = method_first_saved[6]
			c.techniques = method_first_saved[7]
			c.equipment = method_first_saved[8]
			c.injuries = method_first_saved[9]
			c.main_method = method_first_saved[10]
			c.breakthrough_pill = method_first_saved[11]
			method_first_saved.clear()})

	# WU-373: GUIDE-181. The spec's Outer Disciple has only the contribution need (Inner asks no realm), so use an Inner Disciple at
	# Qi Refining 3 with 40 contribution: the Core Disciple goal joins both needs with "and" and names the rank once.
	var needs_saved: Array = []
	shots.append({"name": "journal_rank_needs_" + size_tag, "open": func() -> void:
		setup_long.call()
		needs_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.life_stats.duplicate()])
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))  # Goals show once the First goals ladder is done
		c.realm_index = 1
		c.stage = 2
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 40, "spent": 0}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var want := "Become Core Disciple: earn 3000 contribution (you have 40) and reach Foundation Establishment."
		var rank_line := ""
		for l: String in Guidance.goals(c, gs.data, gs.world_flags, gs.clan, 1.0, gs.current_region, int(root.get_node("GameClock").total_days)):
			if l.begins_with("Become "):
				rank_line = l
		assert(rank_line == want, "rank goal wrong: " + rank_line)
		var nj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(nj, "Goals")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (nj.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains(want), "journal lacks the rank goal:\n" + parsed)
		var goals_part: String = parsed.split("Goals")[1].split("Next steps")[0]
		assert(goals_part.count("Core Disciple") == 1, "rank named " + str(goals_part.count("Core Disciple")) + " times in Goals:\n" + goals_part), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = needs_saved[0]
			c.stage = needs_saved[1]
			c.sect = needs_saved[2]
			c.life_stats = needs_saved[3]
			needs_saved.clear()})

	# WU-356: GUIDE-160. An Azure Cloud member at Qi Refining's last stage with no combat style left to practise and every
	# ready mission too dangerous: the mission line says to break through, never to grow a stage.
	var last_saved: Array = []
	var last_foes: Dictionary = {}
	shots.append({"name": "hint_missions_last_stage_" + size_tag, "open": func() -> void:
		setup_long.call()
		last_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.inventory.duplicate(), c.mission_cooldowns.duplicate(), c.attributes.duplicate()])
		var qr: int = gs.data.realm_index_of("qi_refining")
		c.realm_index = qr
		c.stage = gs.data.realms[qr].stage_count() - 1
		c.qi = 0.0
		for attr: String in c.attributes:
			c.attributes[attr] = 1  # a bare newcomer: the fight missions are all too dangerous
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
		c.techniques = {}
		# The two bandit/wolf missions are still beatable by a bare QR9 body: give them a Foundation foe for this shot.
		for mid: String in ["escort_mortal_villagers", "drive_off_den_wolves"]:
			last_foes[mid] = gs.data.sect_missions[mid]["enemy"]
			gs.data.sect_missions[mid]["enemy"] = "demonic_cultivator"
		c.equipment = {}
		c.inventory = {}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var line: String = Guidance._mission_hint(c, gs.data, gs.world_flags, "qingshi_village", int(root.get_node("GameClock").total_days))
		print("hint-shot missions last stage: ", line)
		assert(line.contains("break through to"), "mission line lacks the breakthrough:\n" + line)
		assert(not line.contains("grow a stage"), "mission line says grow a stage:\n" + line)
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		for h: String in lines:
			assert(not h.contains("grow a stage"), "a hint says grow a stage at the last stage:\n" + "\n".join(lines)), "close": func() -> void:
			c.realm_index = last_saved[0]
			c.stage = last_saved[1]
			c.sect = last_saved[2]
			c.techniques = last_saved[3]
			c.equipment = last_saved[4]
			c.inventory = last_saved[5]
			c.mission_cooldowns = last_saved[6]
			c.attributes = last_saved[7]
			for mid: String in last_foes:
				gs.data.sect_missions[mid]["enemy"] = last_foes[mid]
			last_foes.clear()
			last_saved.clear()})

	# WU-367: GUIDE-170. The pill's rank clause never names a rank (Elder) whose realm gate you cannot reach before the
	# breakthrough; a QR8 Outer Disciple still hears "As Inner Disciple you could claim it".
	var gate_saved: Array = []
	var gate_save := func() -> void:
		gate_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.inventory.duplicate(), c.mission_cooldowns.duplicate()])
	var gate_restore := func() -> void:
		(hud.get("_screens")["toggle_journal"] as Control).close()
		(hud.get("_breakthrough") as Control).close()
		c.realm_index = gate_saved[0]
		c.stage = gate_saved[1]
		c.sect = gate_saved[2]
		c.techniques = gate_saved[3]
		c.inventory = gate_saved[4]
		c.mission_cooldowns = gate_saved[5]
		gate_saved.clear()
	shots.append({"name": "pill_rank_gate_" + size_tag, "open": func() -> void:
		setup_long.call()
		gate_save.call()
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = gs.data.realms[c.realm_index].stage_count() - 1
		c.qi = gs.data.realms[c.realm_index].qi_required(c.stage)
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 6998, "spent": 0}
		c.inventory = {}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var entry: Dictionary = Guidance.sect_pill_entry(c, gs.data)
		assert(String(entry.get("name", "")).contains("Core Forming"), "setup: the pill is not the Core Forming Pill: " + str(entry))
		var texts: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		texts.append_array(Guidance.goals(c, gs.data, gs.world_flags, gs.clan, 1.0, gs.current_region, int(root.get_node("GameClock").total_days)))
		for t: String in texts:
			assert(not t.contains("As Elder"), "text names the unreachable Elder rank:\n" + t)
		var bw: Control = hud.get("_breakthrough")
		bw.open()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		var win_text: String = (bw.get("_hint") as Label).text
		print("hint-shot pill rank gate window: ", win_text)
		assert(win_text.contains("Core Forming Pill"), "window does not name the Core Forming Pill: " + win_text)
		assert(not win_text.contains("As Elder"), "window names Elder: " + win_text)
		bw.close()
		var gj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(gj, "Goals")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (gj.get("_text") as RichTextLabel).get_parsed_text()
		assert(not parsed.contains("As Elder"), "journal names Elder:\n" + parsed), "close": gate_restore})
	shots.append({"name": "pill_rank_open_" + size_tag, "open": func() -> void:
		setup_long.call()
		gate_save.call()
		c.realm_index = gs.data.realm_index_of("qi_refining")
		c.stage = gs.data.realms[c.realm_index].stage_count() - 1
		c.qi = gs.data.realms[c.realm_index].qi_required(c.stage)
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 300, "spent": 0}
		c.inventory = {}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		# The journal's pill goal starts at Foundation, so the Qi Refining rank clause is read from the breakthrough window.
		var bw: Control = hud.get("_breakthrough")
		bw.open()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		var win_text: String = (bw.get("_hint") as Label).text
		print("hint-shot pill rank open window: ", win_text)
		assert(win_text.contains("As Inner Disciple you could claim it"), "window lost the rank clause: " + win_text), "close": gate_restore})

	# WU-374: GUIDE-177. A rank-0 Alchemist with one order that gathering cannot finish in time and a second that can be
	# met: no hint leads with the doomed order's "Order due in", the journal still lists it as "longer than the order has".
	var doomed_saved: Array = []
	shots.append({"name": "hint_order_doomed_" + size_tag, "open": func() -> void:
		setup_long.call()
		doomed_saved.append_array([c.professions.duplicate(true), c.commissions.duplicate(true), c.inventory.duplicate(), c.sect.duplicate()])
		var today: int = int(root.get_node("GameClock").total_days)
		c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
		# Village and market herb sellers stock every herb here, so no real ingredient is gather-only: make Dew Grass unsellable
		# for this shot so no merchant "sells" it, and hold the Spirit Herb so Dew Grass is the short ingredient.
		doomed_saved.append(gs.data.items["dew_grass"]["price"])
		gs.data.items["dew_grass"]["price"] = 0
		c.inventory = {"spirit_herb": 40}
		c.sect = {}
		var doomed := {"profession": "alchemist", "item": "qi_gathering_pill", "count": 30, "reward": 10, "xp": 5.0, "due_day": today + 6, "recipe": "qi_gathering_pill"}
		var meetable := {"profession": "alchemist", "item": "qi_gathering_pill", "count": 3, "reward": 10, "xp": 5.0, "due_day": today + 14, "recipe": "qi_gathering_pill"}
		c.commissions = [doomed, meetable]
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var doomed_line: String = Commissions.missing_line(c, gs.data, doomed, "qingshi_village", today)
		print("hint-shot doomed order: ", doomed_line)
		assert(doomed_line.contains("longer than the order has"), "setup: the doomed order is not doomed: " + doomed_line)
		assert(Commissions.can_meet_in_time(c, gs.data, meetable, "qingshi_village", today), "setup: the second order cannot be met")
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", 40, gs.npc_favor)
		for h: String in lines:
			assert(not h.begins_with("Order due in 6 days"), "a hint leads with the doomed order:\n" + "\n".join(lines))
		var due_hint: String = Commissions.due_soon_hint(c, gs.data, "qingshi_village", today)
		assert(due_hint == "" or not due_hint.begins_with("Order due in 6 days"), "due_soon_hint picked the doomed order: " + due_hint)
		var dj: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(dj, "Next steps")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (dj.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains("longer than the order has"), "journal lost the doomed order:\n" + parsed), "close": func() -> void:
			c.professions = doomed_saved[0]
			c.commissions = doomed_saved[1]
			c.inventory = doomed_saved[2]
			c.sect = doomed_saved[3]
			gs.data.items["dew_grass"]["price"] = doomed_saved[4]
			doomed_saved.clear()})

	# WU-391 (a): GUIDE-191. A Foundation Early rogue who has met everything in Qingshi: the journal's Next steps says
	# "You know Qingshi Village through and through".
	var explored_saved: Array = []
	shots.append({"name": "journal_explored_out_" + size_tag, "open": func() -> void:
		setup_long.call()
		explored_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.encounter_counts.duplicate(), gs.world_flags.duplicate(), c.life_stats.duplicate(), c.explore_days.duplicate()])
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))
		c.life_stats["encounters"] = maxi(5, int(c.life_stats.get("encounters", 0)))
		c.realm_index = gs.data.realm_index_of("foundation_establishment")
		c.stage = 0
		c.qi = 0.0
		c.sect = {}
		var tags: Array = gs.data.regions["qingshi_village"].get("encounter_tags", [])
		for e: Dictionary in gs.data.encounters.values():
			if e.get("tags", []).any(func(t: Variant) -> bool: return tags.has(t)):
				Exploration.note_met(c, e)
				if String(e.get("blocked_by_flag", "")) != "":
					gs.world_flags[e["blocked_by_flag"]] = true
		if String(gs.data.regions["qingshi_village"].get("discovery", "")) != "":
			gs.world_flags["discovered_qingshi_village"] = true
		c.explore_days["qingshi_village"] = 100000
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		assert(Exploration.mastered(c, gs.data, "qingshi_village", gs.world_flags), "setup: Qingshi is not mastered")
		var ej: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(ej, "Next steps")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (ej.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains("through and through"), "Next steps lacks the explored-out line:\n" + parsed)
		await _scroll_to_text(ej, "through and through")
		print("hint-shot explored-out line scrolled into view"), "settle": 20, "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = explored_saved[0]
			c.stage = explored_saved[1]
			c.sect = explored_saved[2]
			c.encounter_counts = explored_saved[3]
			gs.world_flags = explored_saved[4]
			c.life_stats = explored_saved[5]
			c.explore_days = explored_saved[6]
			explored_saved.clear()})

	# WU-391 (b): GUIDE-192. A rogue at the top of Qi Refining holding a Foundation Establishment Pill: the HUD Goal line
	# gives the odds "with your Foundation Establishment Pill" (or, if the HUD cap cuts it, the journal line does).
	var held_saved: Array = []
	shots.append({"name": "hint_goal_held_pill_" + size_tag, "open": func() -> void:
		setup_long.call()
		held_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.inventory.duplicate(), c.breakthrough_pill, c.life_stats.duplicate()])
		c.life_stats["fights_won"] = maxi(1, int(c.life_stats.get("fights_won", 0)))
		c.life_stats["encounters"] = maxi(5, int(c.life_stats.get("encounters", 0)))
		c.realm_index = 1
		c.stage = gs.data.realms[1].stage_count() - 1
		c.qi = 0.0
		c.sect = {}
		c.breakthrough_pill = ""
		c.inventory = {"foundation_establishment_pill": 1}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var want := "with your Foundation Establishment Pill"
		var goal_label: Label = hud.get("_goal")
		print("hint-shot held pill HUD goal: ", goal_label.text)
		var joined := "\n".join(Guidance.goals(c, gs.data, gs.world_flags, gs.clan, 1.0, gs.current_region, int(root.get_node("GameClock").total_days)))
		print("hint-shot held pill: HUD line has the clause: ", goal_label.text.contains(want))
		assert(goal_label.text.contains(want) or joined.contains(want), "neither the HUD goal nor the journal goals carry the held-pill clause:\n" + joined), "close": func() -> void:
			c.realm_index = held_saved[0]
			c.stage = held_saved[1]
			c.sect = held_saved[2]
			c.inventory = held_saved[3]
			c.breakthrough_pill = held_saved[4]
			c.life_stats = held_saved[5]
			held_saved.clear()
			root.get_node("EventBus").player_changed.emit()})

	# WU-391 (c): GUIDE-194. An Azure Cloud Inner Disciple Alchemist (Outer ranks owe no duty) with the duty reminder showing and a Qi Gathering Pill
	# order due in 2 days: the duty line comes first, the order line right after it.
	var urgent_saved: Array = []
	shots.append({"name": "hint_order_urgent_" + size_tag, "open": func() -> void:
		setup_long.call()
		urgent_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.professions.duplicate(true), c.commissions.duplicate(true), c.inventory.duplicate(), c.age_days, c.known_recipes.duplicate()])
		var today: int = int(root.get_node("GameClock").total_days)
		c.realm_index = 1
		c.stage = 4
		c.qi = 0.0
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 500, "spent": 0, "month_earned": 0}
		c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
		if not c.known_recipes.has("qi_gathering_pill"):
			c.known_recipes.append("qi_gathering_pill")
		c.inventory = {"spirit_herb": 40, "dew_grass": 40}
		c.age_days = c.age_days - c.age_days % Calendar.DAYS_PER_MONTH + Calendar.DAYS_PER_MONTH - 4
		c.commissions = [{"profession": "alchemist", "item": "qi_gathering_pill", "count": 3, "reward": 10, "xp": 5.0, "due_day": today + 2, "recipe": "qi_gathering_pill"}]
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var lines: Array = Guidance.hints(c, gs.data, 3, 12, gs.npcs, gs.world_flags, "qingshi_village", today, gs.npc_favor)
		print("hint-shot urgent order hints: ", "\n".join(lines))
		var duty_i := -1
		var order_i := -1
		for i in lines.size():
			var h: String = lines[i]
			if duty_i < 0 and h == Guidance.duty_hint(c, gs.data, gs.world_flags):
				duty_i = i
			if order_i < 0 and h.begins_with("Order due in"):
				order_i = i
		assert(duty_i >= 0, "no duty line among the hints:\n" + "\n".join(lines))
		assert(order_i == duty_i + 1, "the order line does not follow the duty line:\n" + "\n".join(lines)), "close": func() -> void:
			c.realm_index = urgent_saved[0]
			c.stage = urgent_saved[1]
			c.sect = urgent_saved[2]
			c.professions = urgent_saved[3]
			c.commissions = urgent_saved[4]
			c.inventory = urgent_saved[5]
			c.age_days = urgent_saved[6]
			c.known_recipes = urgent_saved[7]
			urgent_saved.clear()
			root.get_node("EventBus").player_changed.emit()})

	# WU-357: GUIDE-159. A bare Foundation Peak Azure Cloud member who knows no combat technique, with a hopeless
	# promotion trial open: the trial advice says to learn a combat technique, never to practise.
	var nostyle_saved: Array = []
	shots.append({"name": "hint_trial_no_style_" + size_tag, "open": func() -> void:
		setup_long.call()
		nostyle_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.equipment.duplicate(), c.inventory.duplicate(), c.mission_cooldowns.duplicate(), c.attributes.duplicate()])
		c.realm_index = 2
		c.stage = gs.data.realms[2].stage_count() - 1
		c.qi = 0.0
		for attr: String in c.attributes:
			c.attributes[attr] = 1
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500, "spent": 0}
		c.techniques = {"stone_skin": {"level": 1, "xp": 0.0}}  # a body art and armor, so the thin-defence advice steps aside
		c.equipment = {"armor": "boar_hide_jerkin"}
		c.inventory = {}
		c.mission_cooldowns = {}
		gs.current_region = "qingshi_village"
		root.get_node("EventBus").player_changed.emit()
		await root.get_tree().process_frame
		await root.get_tree().process_frame
		hud.get("_banner").visible = false
		var trial: String = Guidance._sect_hint(c, gs.data, "qingshi_village")
		print("hint-shot trial no style: ", trial)
		assert(trial.contains("learn a combat technique"), "trial line lacks 'learn a combat technique':\n" + trial)
		assert(not trial.contains("practise"), "trial line says practise with no style known:\n" + trial)
		var capped: String = hud.call("cap_hint", trial)
		# As in hint_practice_target: the 120-char HUD cap cuts the advice off after the odds clause; the opening stays.
		assert(capped.contains("Core Disciple") and capped.contains(" trial "), "capped line lost its opening: " + capped)
		var ns_journal: Control = hud.get("_screens")["toggle_journal"]
		await _show_journal(ns_journal, "Next steps")
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (ns_journal.get("_text") as RichTextLabel).get_parsed_text()
		assert(parsed.contains("learn a combat technique"), "journal lacks 'learn a combat technique':\n" + parsed)
		assert(not parsed.contains("practise"), "journal says practise with no style known:\n" + parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_journal"] as Control).close()
			c.realm_index = nostyle_saved[0]
			c.stage = nostyle_saved[1]
			c.sect = nostyle_saved[2]
			c.techniques = nostyle_saved[3]
			c.equipment = nostyle_saved[4]
			c.inventory = nostyle_saved[5]
			c.mission_cooldowns = nostyle_saved[6]
			c.attributes = nostyle_saved[7]
			nostyle_saved.clear()})

	# WU-355: GUIDE-167. An Inner Disciple at 18/30 duty with 3 days left: with 3 spirit herbs the HUD duty line names the
	# Herb Hall tithe and "covers it"; with nothing that fits, it says missing the duty skips this month's stipend.
	var duty_saved: Array = []
	for duty_case: String in ["covers", "skips"]:
		shots.append({"name": "hint_duty_%s_%s" % [duty_case, size_tag], "open": func() -> void:
			setup_long.call()
			duty_saved.append_array([c.realm_index, c.stage, c.sect.duplicate(), c.techniques.duplicate(true), c.inventory.duplicate(), c.mission_cooldowns.duplicate(), c.attributes.duplicate(), c.age_days])
			c.realm_index = 1
			c.stage = 3
			c.age_days = 30 * 40 + 27  # 3 days left in the sect month
			c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 600, "spent": 0, "month_earned": 18}
			c.inventory = {"spirit_stone": 10, "spirit_herb": 3} if duty_case == "covers" else {"spirit_stone": 10}
			c.mission_cooldowns = {}
			if duty_case == "skips":
				c.mission_cooldowns = {}
				for mid: String in gs.data.sect_missions:
					c.mission_cooldowns[mid] = int(root.get_node("GameClock").total_days) + 100
			gs.current_region = "qingshi_village"
			root.get_node("EventBus").player_changed.emit()
			await root.get_tree().process_frame
			await root.get_tree().process_frame
			hud.get("_banner").visible = false
			var line: String = Guidance.duty_hint(c, gs.data, gs.world_flags)
			print("hint-shot duty ", duty_case, ": ", line)
			assert(line.contains("18 / 30"), "duty line lacks the progress: " + line)
			if duty_case == "covers":
				assert(line.contains("covers it") and line.contains("Tithe to the Herb Hall"), "duty line lacks the covering mission:\n" + line)
			else:
				assert(line.contains("skips this month's stipend") and not line.contains("covers it"), "duty line lacks the stipend warning:\n" + line)
			var capped: String = hud.call("cap_hint", line)
			assert(capped.begins_with("Your sect duty is 18 / 30"), "capped duty line lost its opening: " + capped), "close": func() -> void:
				c.realm_index = duty_saved[0]
				c.stage = duty_saved[1]
				c.sect = duty_saved[2]
				c.techniques = duty_saved[3]
				c.inventory = duty_saved[4]
				c.mission_cooldowns = duty_saved[5]
				c.attributes = duty_saved[6]
				c.age_days = duty_saved[7]
				duty_saved.clear()})

	# WU-359: WU-354. The character sheet of an Azure Cloud Inner Disciple with 6998 contribution to spend (7400 lifetime).
	var sheet_saved: Array = []
	shots.append({"name": "sheet_member_" + size_tag, "open": func() -> void:
		hud.get("_banner").visible = false
		sheet_saved.append(c.sect.duplicate())
		c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 7400, "spent": 402}
		var member_sheet: Control = hud.get("_screens")["toggle_character_sheet"]
		member_sheet.open()
		for _i in 3:
			await root.get_tree().process_frame
		var parsed: String = (member_sheet.get("_text") as RichTextLabel).get_parsed_text()
		print("hint-shot sheet member: ", parsed.count("\n"), " lines")
		assert(parsed.contains("Contribution: 6998 to spend (lifetime 7400)"), "sheet lacks the contribution line:\n" + parsed), "close": func() -> void:
			(hud.get("_screens")["toggle_character_sheet"] as Control).close()
			c.sect = sheet_saved[0]
			sheet_saved.clear()})


## WU-190: the encounter window on real encounters with attribute, profession and enemy choices.
func _start_encounter_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.attributes["charisma"] = 5  # misses the charisma 12 gate
	c.realm_index = gs.data.realm_index_of("core_formation")
	c.stage = 0
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var enc: Control = hud.get("_encounter")
	for enc_id: String in ["village_field_quarrel", "marsh_yin_ferryman", "wild_wounded_disciple"]:
		shots.append({"name": "encounter_" + enc_id, "open": func() -> void:
			hud.get("_banner").visible = false
			gs.pending_encounter = enc_id
			enc.open(), "close": enc.close})
	# WU-217: the Body Integration choice encounters (C-129), gates missed (low attributes, alignment 0 so the
	# arbiter's min_alignment 20 and max_alignment 10 gates split) and then met.
	for gate_met: bool in [false, true]:
		for enc_id: String in ["wild_body_of_a_drowned_god", "mountain_arbiter_of_one_body", "ruins_bone_court_petition"]:
			shots.append({"name": "encounter_bi_%s_%s" % [enc_id, "met" if gate_met else "missed"], "open": func() -> void:
				hud.get("_banner").visible = false
				c.realm_index = gs.data.realm_index_of("body_integration")
				c.attributes["constitution"] = 60 if gate_met else 5
				c.attributes["spirit"] = 60 if gate_met else 5
				c.alignment = 30 if gate_met else 0
				gs.pending_encounter = enc_id
				enc.open(), "close": enc.close})
	# WU-228: C-149's three Mahayana choice encounters, attribute and alignment gates missed (alignment 0 misses the
	# ancestor's max_alignment -100 seat) and met (alignment -150). The vow lamp has the longest choice label.
	for gate_met: bool in [false, true]:
		for enc_id: String in ["wild_lamp_of_ten_thousand_vows", "mountain_ferryman_of_the_last_river", "ruins_ancestor_who_would_not_ascend"]:
			shots.append({"name": "encounter_maha_%s_%s" % [enc_id, "met" if gate_met else "missed"], "open": func() -> void:
				hud.get("_banner").visible = false
				c.realm_index = gs.data.realm_index_of("mahayana")
				c.attributes["spirit"] = 80 if gate_met else 5
				c.attributes["comprehension"] = 80 if gate_met else 5
				c.alignment = -150 if gate_met else 0
				gs.pending_encounter = enc_id
				enc.open(), "close": enc.close})
	# WU-238: C-155's Tribulation Transcendence choice encounters, gates missed (spirit 5, alignment 0 misses the
	# cairn's and the elder's max_alignment -100, no stones for the paid choices) and met (spirit 80, alignment -150, stones).
	for gate_met: bool in [false, true]:
		for enc_id: String in ["wild_bell_of_the_last_lightning", "mountain_cairn_of_the_failed_ascension", "ruins_elder_waiting_for_the_sky"]:
			shots.append({"name": "encounter_tt_%s_%s" % [enc_id, "met" if gate_met else "missed"], "open": func() -> void:
				hud.get("_banner").visible = false
				c.realm_index = gs.data.realm_index_of("tribulation_transcendence")
				c.attributes["spirit"] = 80 if gate_met else 5
				c.alignment = -150 if gate_met else 0
				c.inventory.erase("spirit_stone")
				if gate_met:
					c.add_item("spirit_stone", 600000)
				gs.pending_encounter = enc_id
				enc.open(), "close": enc.close})
	# WU-221: C-143's crafter encounters. The player has no profession, so the broken forge's blacksmith choice
	# shows its gate missed; the old alchemist's notes choice is gated on comprehension 12 (met via 60).
	for enc_id: String in ["forest_abandoned_herb_cache", "forest_old_alchemists_notes", "village_broken_forge"]:
		shots.append({"name": "encounter_crafter_" + enc_id, "open": func() -> void:
			hud.get("_banner").visible = false
			c.realm_index = gs.data.realm_index_of("qi_refining")
			c.attributes["comprehension"] = 5
			gs.pending_encounter = enc_id
			enc.open(), "close": enc.close})

	# WU-250: C-166's road encounters at both Steam Deck sizes: the choice window and the result line the HUD log
	# shows after the first choice. The peddler's "Buy a bundle" costs 8 stones: shot with 20 and with 7 (disabled).
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	var road_cases: Array = [["road_talisman_peddler", 20, ""], ["road_talisman_peddler", 7, "_poor"],
			["road_milestone_carver", 20, ""], ["road_rain_shelter", 20, ""]]
	for case: Array in road_cases:
		var enc_id: String = case[0]
		var stones: int = case[1]
		var stem := "encounter_%s%s_%s" % [enc_id, case[2], size_tag]
		var stage := func() -> void:
			hud.get("_banner").visible = false
			c.realm_index = gs.data.realm_index_of("qi_refining")
			c.stage = 0
			c.inventory.erase("spirit_stone")
			c.add_item("spirit_stone", stones)
			gs.pending_encounter = enc_id
		shots.append({"name": stem, "open": func() -> void:
			stage.call()
			enc.open(), "close": enc.close})
		if case[2] == "":
			shots.append({"name": stem + "_result", "open": func() -> void:
				stage.call()
				gs.choose_encounter(0)
				assert(gs.pending_encounter == "", "road choice did not resolve: " + enc_id)
				print("road result ", enc_id, ": ", root.get_node("/root/EventBus").history[-1]["text"])
				if enc_id == "road_milestone_carver":
					# WU-255: ENC-006's renown note reaches the HUD log in the same result.
					var recent := ""
					for entry: Dictionary in root.get_node("/root/EventBus").history.slice(-4):
						recent += String(entry["text"]) + "\n"
					assert(recent.contains("+5 renown"), "no renown note in the log: " + recent)
				root.get_node("/root/EventBus").player_changed.emit()
				_clear_result_popups(gs), "close": func() -> void: pass})

	# WU-276: C-178's two first-hour fighting encounters: the choice window with the attribute-tagged choice
	# (gate met via 12 constitution / comprehension, so the tag is shown), and the HUD log after the training choice.
	for enc_id: String in ["village_boxing_yard", "forest_hunter_wolf_lunge"]:
		var fstage := func() -> void:
			hud.get("_banner").visible = false
			c.realm_index = gs.data.realm_index_of("qi_refining")
			c.stage = 0
			c.attributes["constitution"] = 12
			c.attributes["comprehension"] = 12
			gs.world_flags[Rivals.FIRST_MEETING_FLAG] = true
			c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
			gs.pending_encounter = enc_id
		var fstem := "encounter_%s_%s" % [enc_id, size_tag]
		shots.append({"name": fstem, "open": func() -> void:
			fstage.call()
			enc.open(), "close": enc.close})
		shots.append({"name": fstem + "_result", "open": func() -> void:
			fstage.call()
			gs.choose_encounter(0)
			assert(gs.pending_encounter == "", "fighting choice did not resolve: " + enc_id)
			var recent := ""
			for entry: Dictionary in root.get_node("/root/EventBus").history.slice(-3):
				recent += String(entry["text"]) + "\n"
			assert(recent.contains("Iron Fist"), "no Iron Fist line in the log: " + recent)
			print("fight result ", enc_id, ": ", recent)
			root.get_node("/root/EventBus").player_changed.emit()
			_clear_result_popups(gs), "close": func() -> void: pass})

	# WU-300: a test-only attribute-check encounter (no shipped one yet, C-206): the odds suffix, then a pass and a fail result.
	gs.data.encounters["shot_check"] = {"id": "shot_check", "name": "Rope Bridge", "tags": ["x"], "weight": 1, "kind": "neutral", "days": 0,
		"text": "A frayed rope bridge sways over a gorge.", "choices": [
			{"label": "Leap across", "text": "You land safely.", "days": 1, "effects": {"qi": 5},
				"check": {"attribute": "comprehension", "target": 20},
				"on_fail": {"text": "You slip and scrape your palms.", "days": 1, "effects": {"qi": 1}}},
			{"label": "Walk around"}]}
	for outcome: String in ["", "pass", "fail"]:
		var cstem := "encounter_check_%s%s" % [outcome + "_" if outcome != "" else "", size_tag]
		shots.append({"name": cstem, "open": func() -> void:
			hud.get("_banner").visible = false
			c.attributes["comprehension"] = 99 if outcome == "pass" else 12 if outcome == "" else 1
			gs.pending_encounter = "shot_check"
			if outcome == "":
				enc.open()
				return
			# pass: chance 0.9 (seed until a pass); fail: chance 0.1 (seed until a fail)
			var want_fail := outcome == "fail"
			for s in 200:
				gs.rng.seed = s
				var probe := RandomNumberGenerator.new()
				probe.seed = s
				if (probe.randf() >= Exploration.check_chance(c, gs.data.encounters["shot_check"]["choices"][0])) == want_fail:
					break
			gs.choose_encounter(0)
			root.get_node("/root/EventBus").player_changed.emit()
			_clear_result_popups(gs), "close": func() -> void:
				if outcome == "":
					enc.close()})


## WU-282: the encounter result shots show only the result and the HUD log, so whatever a day advance queued over
## it (the rival's first meeting, a day-event dialogue, a combat report) is cleared before the shot is taken.
func _clear_result_popups(gs: Node) -> void:
	gs.pending_event = ""
	if gs.in_dialogue():
		gs.end_dialogue()
	for node_name: String in ["_dialogue", "_combat_report", "_encounter"]:
		var popup: Control = hud.get(node_name)
		if popup != null and popup.visible:
			popup.close()
	hud.get("_banner").visible = false


## WU-177: the final-death screen with every epilogue line present.
func _start_year_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var banner: Control = hud.get("_banner")
	var lines := LifeStats.year_summary({}, {"tribulations_survived": 1, "respawns": 1, "rival_bouts_won": 2,
			"rival_bouts_lost": 1}, "Foundation Establishment Peak", "Core Formation Early")
	shots.append({"name": "year_banner", "open": func() -> void:
		banner.set_held(false)
		banner._queue.clear()
		banner.finish_current()
		banner.announce("%s of your journey" % LifeStats.review_title(10, 14), "\n".join(lines), Color(0.9, 0.78, 0.4), 60.0),
		"close": func() -> void: pass})
	# WU-200: the newest lines (realm change, lost inheritance, name spread, rank-up) in the four-line cap.
	var newest := LifeStats.year_summary({}, {"inheritances_lost": 2, "renown_titles": 3, "profession_ranks": 2,
			"items_crafted": 5, "stones_earned": 120}, "Qi Refining Peak", "Foundation Establishment Early")
	shots.append({"name": "year_banner_newest", "open": func() -> void:
		banner.set_held(false)
		banner._queue.clear()
		banner.finish_current()
		banner.announce("%s of your journey" % LifeStats.review_title(3, 21), "\n".join(newest), Color(0.9, 0.78, 0.4), 60.0),
		"close": func() -> void: pass})
	# WU-213: YEAR-010's rival line appended last (as GameState._on_year_changed does) to the longest real lines.
	var rival := CharacterData.new()
	rival.id = "shot_rival"
	rival.name = "Murong Xuanming of the Iron Hall"
	rival.home_region = gs.current_region
	rival.realm_index = c.realm_index + 3
	rival.alive = true
	gs.npcs[rival.id] = rival
	c.rival = rival.id
	var flags := {Rivals.FIRST_MEETING_FLAG: true, Rivals.BOUTS_WON_FLAG: 12, Rivals.BOUTS_LOST_FLAG: 17}
	var with_rival := LifeStats.year_summary({}, {"tribulations_survived": 1, "respawns": 1, "rival_bouts_won": 2,
			"rival_bouts_lost": 1, "inheritances_lost": 2, "renown_titles": 3, "items_crafted": 5, "stones_earned": 120},
			"Foundation Establishment Peak", "Core Formation Early")
	with_rival.append(Rivals.year_line(c, rival, flags))
	print("year lines with rival: ", with_rival)
	shots.append({"name": "year_banner_rival", "open": func() -> void:
		banner.set_held(false)
		banner._queue.clear()
		banner.finish_current()
		banner.announce("%s of your journey" % LifeStats.review_title(10, 14), "\n".join(with_rival), Color(0.9, 0.78, 0.4), 60.0),
		"close": func() -> void: pass})
	# WU-234: a filled-and-lapsed orders line (YEAR-011) as the fourth of four long lines.
	var with_orders := LifeStats.year_summary({}, {"items_crafted": 14, "profession_ranks": 2, "profession_stones": 340,
			"commissions_done": 12, "commissions_lapsed": 11, "stones_earned": 120}, "", "")
	print("year lines with orders: ", with_orders)
	shots.append({"name": "year_banner_orders", "open": func() -> void:
		banner.set_held(false)
		banner._queue.clear()
		banner.finish_current()
		banner.announce("%s of your journey" % LifeStats.review_title(10, 14), "\n".join(with_orders), Color(0.9, 0.78, 0.4), 60.0),
		"close": func() -> void: pass})
	# WU-234: PROF-013's longest lapse text (the order's item and the shortfall are the longest real ones), in the message log.
	var best_text := ""
	for rid: String in gs.data.recipes:
		var out: Dictionary = gs.data.recipes[rid]["output"]
		var order := {"item": String(out["item"]), "count": 12, "profession": String(gs.data.recipes[rid].get("profession", ""))}
		c.inventory.clear()
		var text: String = Commissions.lapse_text(c, gs.data, order)
		if text.length() > best_text.length():
			best_text = text
	print("longest lapse text (%d chars): %s" % [best_text.length(), best_text])
	for i in 3:
		root.get_node("EventBus").post(best_text, "info")
	var log_screen: Control = hud.get("_screens")["toggle_message_log"]
	shots.append({"name": "lapse_log", "open": func() -> void:
		banner.visible = false
		log_screen.open(), "close": log_screen.close})


## WU-342: the artifact screen at one life lands on Lives & Anchors with "recharge" focused; at three lives it opens on the main page.
func _start_artifact_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.realm_index = 0
	c.stage = 2
	c.inventory = {"spirit_stone": 120}
	# WU-527: a few recent gains for the "Lately" line.
	ArtifactFunctions.record_gain(c, "stage", 15, 3)
	ArtifactFunctions.record_gain(c, "stage", 15, 9)
	ArtifactFunctions.record_gain(c, "stage", 15, 12)
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var screen: Control = hud.get("_screens")["toggle_artifact"]
	var size_tag := "%dx%d" % [root.size.x, root.size.y]
	var lives_before: Array = [c.artifact_lives]
	for lives: int in [1, 3]:
		shots.append({"name": ("artifact_low_lives_%s" if lives == 1 else "artifact_lives3_%s") % size_tag, "open": func() -> void:
			hud.get("_banner").visible = false
			lives_before[0] = c.artifact_lives
			c.artifact_lives = lives
			screen.open(), "close": func() -> void:
			var focus: Control = root.get_viewport().gui_get_focus_owner()
			assert(screen.page() == screen.get("PAGE_ANCHORS" if lives == 1 else "PAGE_MAIN"), "wrong artifact page at %d lives: %s" % [lives, screen.page()])
			if lives == 1:
				assert(focus != null and focus.name == &"recharge", "recharge not focused at one life: " + str(focus))
			print("artifact-shot lives %d page %s focus %s" % [lives, screen.page(), focus])
			screen.close()
			c.artifact_lives = lives_before[0]})


## WU-187: the respawn screen with the longest lesson (98% odds) and the longest enemy name.
func _start_respawn_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	shots.append({"name": "respawn_still_fell", "open": func() -> void:
		hud.get("_banner").visible = false
		gs.pending_respawn = {"cause": "Cut down by a Drunk Bully Disciple in a fight you were sure to win.",
				"anchor_id": "qingshi_village", "lives_left": 1, "qi_lost": 340.0,
				"enemy_name": "Drunk Bully Disciple", "win_chance": 0.98}
		hud.get("_respawn").open(), "close": func() -> void:
		hud.get("_respawn").visible = false})


func _start_death_shot(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.realm_index = gs.data.realm_index_of("core_formation")
	c.age_days = 300 * Calendar.DAYS_PER_YEAR
	gs.join_sect("azure_cloud_sect")
	for i in 3:
		c.children.append("child_%d" % i)
	gs.clan = ClanData.new()
	gs.clan.name = "Lin Clan of the Azure Mountain"
	for i in 6:
		gs.clan.members["m%d" % i] = {}
	for key: String in ["rival_bouts_won", "rival_bouts_lost", "regions_visited", "breakthroughs", "beasts_slain",
			"herbs_gathered", "pills_brewed", "gifts_given", "missions_done", "fights_won"]:
		LifeStats.add(c, key, 12)
	# WU-198: the epilogue's fame line ("Known as <top title> in <region>"), at the top renown tier.
	var top_tier: Dictionary = (gs.data.renown["tiers"] as Array).back()
	Renown.add(c, gs.data, "myriad_peaks_ridge", int(top_tier["min"]))
	var rival: CharacterData = Rivals.spawn(c, gs.npcs, gs.data, rng, "qingshi_village")
	rival.name = "Murong Xuanming Zhaoyang"
	gs.world_flags[Rivals.FIRST_MEETING_FLAG] = true
	gs.world_flags[Rivals.BOUTS_WON_FLAG] = 7
	gs.world_flags[Rivals.BOUTS_LOST_FLAG] = 11
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	shots.append({"name": "death_final", "open": func() -> void:
		hud.get("_banner").visible = false
		hud._on_player_died("Struck down by a heavenly tribulation lightning bolt while attempting to break through."), "close": func() -> void:
		hud.get("_death_screen").visible = false})


## WU-127: the fighting-style surfaces for a fresh character, then for one who has just learned Iron Fist.
func _start_style_shots(gs: Node) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	gs.start_session(c)
	gs.pending_event = ""
	c.add_item("spirit_stone", 200)
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")
	var end_talk := func() -> void:
		var guard := 0
		while gs.in_dialogue() and guard < 40:
			gs.choose_dialogue(0)
			guard += 1
		hud.get("_dialogue").close()
		hud.get("_banner").visible = false
	end_talk.call()
	var techs: Control = hud.get("_screens")["toggle_techniques"]
	var open_manual_shop := func() -> void:
		var shop: Control = hud.get("_shop")
		shop.open("Merchant Sun", 0, ["herb", "ore", "beast_material", "scripture", "manual"])
		shop._set_category("Manuals & Scrolls")
	shots.append({"name": "ss_techniques_hint", "open": techs.open, "close": techs.close})
	shots.append({"name": "ss_shop_buy", "open": open_manual_shop, "close": func() -> void: hud.get("_shop").close()})
	shots.append({"name": "ss_elder_mo_fighting", "open": func() -> void:
		Techniques.learn(c, gs.data, "basic_breathing")
		gs.start_dialogue("elder_mo")
		# One frame later, so the dialogue window is open before the choice is made.
		root.get_tree().process_frame.connect(func() -> void:
			for ch: Dictionary in gs.dialogue_view().get("choices", []):
				if String(ch.get("label", "")).begins_with("Breathing alone"):
					gs.choose_dialogue(int(ch["index"]))
					hud.get("_dialogue").open()
					break, CONNECT_ONE_SHOT), "close": end_talk})
	shots.append({"name": "ss_lost_fight_iron_fist_1", "open": func() -> void:
		Techniques.learn(c, gs.data, "iron_fist")
		gs.fight("mist_wolf")
		hud.get("_combat_report").skip()
		hud.get("_banner").visible = false, "close": func() -> void:
		hud.get("_combat_report").close()
		hud.get("_respawn").close()})
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": "ss_journal_practice_hint", "open": func() -> void:
		hud.get("_banner").visible = false
		journal.open(), "close": journal.close})


## WU-093: data for the blocks added this week: letters, renown, a mastered region,
## an active bounty and festival, and a lost mission.
func _add_week_data(gs: Node, c: CharacterData) -> void:
	for line: String in ["Wei Lan writes: the harvest was good and the village asks after you.",
			"Elder Murong writes: come to the sect hall when the moon is full; there is a matter to discuss at length.",
			"Old friend Zhao writes from the Misty Forest about a wolf pack that has grown bold."]:
		Letters.remember(c, gs.data, line, root.get_node("GameClock").total_days)
	c.renown["qingshi_village"] = 60
	c.renown["misty_forest"] = 110
	gs.world_flags["mastered_" + gs.current_region] = true
	var offers := Bounties.offers(c, gs.data, root.get_node("GameClock").total_days)
	if not offers.is_empty():
		Bounties.take(c, gs.data, String(offers[0]["id"]), root.get_node("GameClock").total_days)
	for event_id: String in gs.data.world_events:
		if event_id == "lantern_festival":
			gs.world_events.append({"id": event_id, "region": gs.current_region, "start_day": root.get_node("GameClock").total_days, "end_day": root.get_node("GameClock").total_days + 6, "done": false})
			break
	for mission_id: String in Sects.available_missions(c, gs.data):
		c.mission_losses[mission_id] = c.age_days - 3
		break


func _screen(label: String, action: String) -> void:
	var s: Control = hud.get("_screens")[action]
	shots.append({"name": label, "open": s.open, "close": s.close})


func _modal(label: String, field: String, args: Array = []) -> void:
	# PERF-018: Settings/Help/Load are built on first use, so go through the HUD's lazy accessors
	var lazy := {"_settings": "_settings_screen", "_help": "_help_screen", "_load_screen": "_load_screen_node"}
	var s: Control = hud.call(lazy[field]) if lazy.has(field) else hud.get(field)
	var opener := Callable(s, "open").bindv(args)
	if field == "_settings" or field == "_help":
		# WU-825: like the real flow (HUD._open_settings), the pause menu hides while Settings/Help are up.
		opener = func() -> void:
			var pm: Variant = hud.get("_pause_menu_n")
			if pm != null:
				(pm as Control).visible = false
			s.open()
	shots.append({"name": label, "open": opener, "close": s.close})


func _build_shots(gs: Node) -> void:
	for action: String in ["toggle_character_sheet", "toggle_inventory", "toggle_techniques", "toggle_artifact",
			"toggle_map", "toggle_message_log", "toggle_clan", "toggle_journal", "toggle_family"]:
		if hud.get("_screens").has(action):
			_screen(action.trim_prefix("toggle_"), action)
	_modal("crafting", "_crafting", [gs.data.professions.keys()[0]])
	_modal("shop", "_shop", ["Everything Stall", 0, ["herb", "ore", "equipment", "talisman", "scripture"]])
	_modal("mission_board", "_mission_board")
	_modal("auction", "_auction", [gs.data.auction_houses.keys()[0]])
	_modal("sect_balance", "_sect_balance")
	_modal("help", "_help")
	_modal("settings", "_settings")
	_modal("pause", "_pause_menu")
	_modal("child_training", "_child_training")
	for enc_id: String in gs.data.encounters:
		if gs.data.encounters[enc_id].has("choices"):
			shots.append({"name": "encounter", "open": func() -> void:
				gs.pending_encounter = enc_id
				hud.get("_encounter").open(), "close": hud.get("_encounter").close})
			break
	var report: Control = hud.get("_combat_report")
	var lines := PackedStringArray()
	var fight := _real_fight(gs)
	shots.append({"name": "combat_report", "open": func() -> void:
		if fight.is_empty():
			report.show_fight("Stone Ape", false, lines)
		else:
			var res: Dictionary = fight["result"]
			var foe: Dictionary = fight["enemy"]
			report.lethal = bool(foe.get("lethal", false))  # WU-773
			report.show_fight(Combat.foe_name(foe).trim_prefix("the ").capitalize(), bool(res["victory"]), res["log"], "", PackedStringArray(), res["trace"],
					int(res["player_max_hp"]), int(res["enemy_max_hp"]), false, (report.get_script() as GDScript).call("rating_line", gs.player, gs.data, foe), str(foe.get("id", "")), foe.get("tags", []))
			report.skip(), "close": report.close})
	_build_fight_region_shots(gs, report, lines)
	var board: Node = load("res://src/world/interactables/bounty_board.gd").new()
	board.display_name = "Qingshi Bounty Board"
	var board_menu: Control = hud.get("_choice_menu")
	shots.append({"name": "bounty_board_menu", "open": func() -> void: board_menu.open_for(board), "close": board_menu.close})
	_build_deck_shots(gs)
	_build_effect_shots(gs)
	_build_letter_shots(gs)
	_build_unshot_screens(gs)  # WU-845
	var menu_source := _find_menu_source()
	if menu_source != null:
		var menu: Control = hud.get("_choice_menu")
		shots.append({"name": "choice_menu", "open": func() -> void: menu.open_for(menu_source), "close": menu.close})


## WU-845: the calendar, the load-game screen (two saves), the village book and the main menu, which had no shot.
func _build_unshot_screens(gs: Node) -> void:
	_screen("calendar", "open_calendar")
	var sm: Node = root.get_node("SaveManager")
	var load_screen: Control = hud.call("_load_screen_node")
	shots.append({"name": "load_game", "open": func() -> void:
		sm.call("save_game", "shot_slot_a")
		sm.call("save_game", "shot_slot_b")
		load_screen.open(), "close": func() -> void:
		load_screen.close()
		sm.call("delete_save", "shot_slot_a")
		sm.call("delete_save", "shot_slot_b")})
	var book: Control = hud.get("_village_book")
	shots.append({"name": "village_book", "open": book.open, "close": book.close})
	# WU-850: a CanvasLayer ignores the root canvas transform an earlier shot's camera/shake left behind
	# (a plain Node holder shifted the menu up 32 px and showed the clear colour as a grey strip).
	var holder := CanvasLayer.new()
	root.add_child(holder)
	shots.append({"name": "main_menu", "open": func() -> void:
		# the title shows alone: no world, HUD labels or leftover pause menu behind it
		world.visible = false
		hud.visible = false
		holder.add_child(load("res://src/ui/main_menu.tscn").instantiate()), "close": func() -> void:
		holder.get_child(0).queue_free()
		world.visible = true
		hud.visible = true})


## SIM-188: a real seeded `Combat.resolve` for the screens shot: the first enemy (in file order) the screens
## character beats at 0.5-0.9 odds, preferring its own realm; re-seeded until it is a win. {} if none fits.
func _real_fight(gs: Node) -> Dictionary:
	var pick: Dictionary = {}
	for pass_idx in 2:
		for id: String in gs.data.enemies:
			var foe: Dictionary = gs.data.enemies[id]
			if pass_idx == 0 and String(foe.get("realm", "")) != gs.data.realms[gs.player.realm_index].id:
				continue
			var odds := Combat.win_chance(gs.player, gs.data, foe)
			if odds >= 0.5 and odds <= 0.9:
				pick = foe
				break
		if not pick.is_empty():
			break
	if pick.is_empty():
		push_warning("SIM-188: no foe at 0.5-0.9 odds; combat_report falls back to the stub")
		return {}
	for seed_value in range(1, 200):
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var res := Combat.resolve(gs.player, gs.data, pick, rng)
		if bool(res["victory"]):
			return {"enemy": pick, "result": res}
	return {}


## QA-209: `-- --fight-region=a,b` stages the combat report and an encounter card in each region, so
## DuelStage.backdrop_layers draws that region's ridge/near/props: combat_report_<id>.png, encounter_<id>.png.
func _build_fight_region_shots(gs: Node, report: Control, _lines: PackedStringArray) -> void:
	var ids := PackedStringArray()
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--fight-region="):
			ids = arg.trim_prefix("--fight-region=").split(",", false)
	for arg: String in OS.get_cmdline_user_args():  # GFX-440: `--season=Winter` starts the fight shots on that season's first day
		if arg.begins_with("--season="):
			var sidx := ["Spring", "Summer", "Autumn", "Winter"].find(arg.substr(9).capitalize())
			if sidx >= 0:
				root.get_node("GameClock").total_days = sidx * 3 * Calendar.DAYS_PER_MONTH
	for arg: String in OS.get_cmdline_user_args():  # GFX-448: `--fight-enemy=a,b` shoots combat_report_foe_<id> with that foe on the stage
		if arg.begins_with("--fight-enemy="):
			for eid: String in arg.trim_prefix("--fight-enemy=").split(",", false):
				if not gs.data.enemies.has(eid):
					push_error("--fight-enemy: unknown enemy " + eid)
					continue
				var foe_def: Dictionary = gs.data.enemies[eid]
				var foe_name := String(foe_def.get("name", eid)).capitalize()
				shots.append({"name": "combat_report_foe_" + eid, "open": func() -> void:
					var ls := PackedStringArray()
					var tr: Array = []
					for i in 6:
						ls.append("Round %d: you strike %s for 12." % [i + 1, foe_name])
						tr.append([100 - i * 5, 88 - i * 12])
					report.show_fight(foe_name, false, ls, "", PackedStringArray(), tr, 100, 100, false, "", eid, foe_def.get("tags", [])), "close": report.close})
	var fight_look := ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--fight-look="):
			fight_look = arg.trim_prefix("--fight-look=")
	var short_lines := PackedStringArray()
	var trace: Array = []
	for i in 6:  # a trace gives the fight its duel stage and bars
		short_lines.append("Round %d: you strike the Stone Ape for 12. (Stone Ape: %d hp)" % [i + 1, 88 - i * 12])
		trace.append([100 - i * 5, 88 - i * 12])
	var enc_id := ""
	for id: String in gs.data.encounters:
		if gs.data.encounters[id].has("choices") and (fight_look == "" or String(gs.data.encounters[id].get("scene", "")) == ""):
			enc_id = id  # GFX-343: with --fight-look the card must have no scene of its own
			break
	for rid: String in ids:
		if not gs.data.regions.has(rid):
			push_error("--fight-region: unknown region " + rid)
			continue
		var home: String = gs.current_region
		shots.append({"name": "combat_report_" + rid, "open": func() -> void:
			gs.current_region = rid
			gs.pending_encounter = ""  # GFX-440: a pending card would draw over the stage
			var guard := 0
			while gs.in_dialogue() and guard < 40:  # the season jump can start the rival's first meeting
				gs.choose_dialogue(0)
				guard += 1
			hud.get("_dialogue").close()
			hud.get("_season_card").close()
			report.show_fight("Stone Ape", false, short_lines, "", PackedStringArray(), trace, 100, 100), "close": func() -> void:
			report.close()
			gs.current_region = home})
		if enc_id != "":
			shots.append({"name": "encounter_" + rid + ("_" + fight_look if fight_look != "" else ""), "open": func() -> void:
				gs.current_region = rid
				gs.last_explore_look = fight_look
				report.skip()
				report.close()
				gs.pending_encounter = enc_id
				hud.get("_encounter").open(), "close": func() -> void:
				hud.get("_encounter").close()
				gs.current_region = home})


## WU-065: the newest menus at UI scale 115% (long names on purpose): a senior
## NPC with pointer and spar entries, the sect hall with the lecture entry, the
## journal's Opportunities and the report after a spar.
func _build_deck_shots(gs: Node) -> void:
	var menu: Control = hud.get("_choice_menu")
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var player: CharacterData = gs.player
	var long_id := ""
	for tech_id: String in player.techniques:
		long_id = tech_id
		break
	if long_id != "":
		(gs.data.techniques[long_id] as TechniqueDef).name = "Nine Heavens Thunder-Swallowing Celestial Dragon Palm"
	var senior := Npcs.spawn(gs.npcs, gs.data, rng, {"age_years": 60, "region": gs.current_region})
	senior.name = "Elder Murong Zhongshan-Baiyun"
	senior.realm_index = player.realm_index + 1
	senior.stage = 1
	if long_id != "":
		senior.techniques[long_id] = {"level": 5}
	gs.npc_favor[senior.id] = 90
	var npc: Node = load("res://src/world/interactables/npc.gd").new()
	npc.npc_id = senior.id
	npc.display_name = senior.name
	var hall: Node = load("res://src/world/interactables/sect_hall.gd").new()
	hall.display_name = "Azure Cloud Sect Hall"
	var scale_up := func() -> void: root.content_scale_factor = 1.15
	var scale_back := func() -> void: root.content_scale_factor = 1.0
	for source: Node in [npc, hall]:
		var name_ := "deck_npc_menu" if source == npc else "deck_sect_hall_menu"
		shots.append({"name": name_, "open": func() -> void:
			scale_up.call()
			menu.open_for(source), "close": func() -> void:
			menu.close()
			scale_back.call()})
	var journal: Control = hud.get("_screens")["toggle_journal"]
	shots.append({"name": "deck_journal", "open": func() -> void:
		scale_up.call()
		journal.open(), "close": func() -> void:
		journal.close()
		scale_back.call()})
	var report: Control = hud.get("_combat_report")
	var lines := PackedStringArray(["Round 1: you trade palm strikes with Elder Murong Zhongshan-Baiyun.", "Round 2: the elder holds back and nods."])
	shots.append({"name": "deck_spar_report", "open": func() -> void:
		scale_up.call()
		var spar_foe: Dictionary = Mentorship.spar_enemy(senior, gs.data, player)  # QA-305: the real elder figure, as hud passes it
		report.show_fight(senior.name, true, lines, "", PackedStringArray(), [[40, 30], [40, 22]], 40, 30, true, "", str(spar_foe.get("id", "")), spar_foe.get("tags", []))  # WU-548: bars and a result block
		report.show_spar_result(Mentorship.spar_result_lines(senior.name, true, PackedStringArray(["Iron Fist"]), 3, 2))
		report.skip(), "close": func() -> void:
		report.close()
		scale_back.call()})


## WU-112: the shop with a friend's price, the merchant menu at a festival, the
## People list with a request and the gossip window.
func _build_letter_shots(gs: Node) -> void:
	var c: CharacterData = gs.player
	var today: int = root.get_node("GameClock").total_days
	c.shop_deals[gs.current_region] = {"mult": 0.8, "until": today + 12}
	var shop: Control = hud.get("_shop")
	shots.append({"name": "shop_friend_price", "open": Callable(shop, "open").bindv(["Everything Stall", 0, ["herb", "ore", "equipment", "talisman", "scripture"]]), "close": shop.close})
	var merchant: Node = load("res://src/world/interactables/merchant.gd").new()
	merchant.display_name = "Lantern Festival Stall"
	var menu: Control = hud.get("_choice_menu")
	shots.append({"name": "merchant_festival_menu", "open": func() -> void: menu.open_for(merchant), "close": menu.close})
	var friend_id := ""
	for npc_id: String in gs.npcs:
		friend_id = npc_id
		if gs.npcs[npc_id].name.begins_with("Elder Murong"):
			break
	if friend_id != "":
		c.letter_requests.append({"npc_id": friend_id, "item": "spirit_stone", "count": 5, "until": today + 9, "favor": 10, "effects": {}})
	var sheet: Control = hud.get("_screens")["toggle_character_sheet"]
	shots.append({"name": "people_list_request", "open": func() -> void:
		sheet.open()
		sheet.get("_scroll").set_deferred("scroll_vertical", 100000), "close": sheet.close})
	var gossip: Control = hud.get("_gossip")
	var lines := PackedStringArray(["A merchant whispers that the Lantern Festival draws near.", "They say a secret realm stirs beyond the Misty Forest, and the sect elders are uneasy about it."])
	shots.append({"name": "gossip_window", "open": Callable(gossip, "open").bindv([lines]), "close": gossip.close})


## WU-069: the breakthrough effects half a second in and the first-visit arrival card.
func _build_effect_shots(gs: Node) -> void:
	var player_node: Node = world.get_node_or_null("Player")
	if player_node != null and player_node.has_method("celebrate"):
		for ok: bool in [true, false]:
			shots.append({"name": "effect_celebrate_%s" % ("success" if ok else "failure"), "open": func() -> void:
				player_node.celebrate(ok)
				player_node.set("_celebrate_left", player_node.CELEBRATE_SECONDS - 0.5), "close": func() -> void:
				player_node.set("_celebrate_left", 0.0)})
	if hud.has_method("_on_arrival"):
		shots.append({"name": "effect_arrival_card", "open": func() -> void:
			gs.last_arrival_first_visit = true
			hud._on_arrival(gs.current_region), "close": func() -> void:
			gs.last_arrival_first_visit = false})


func _find_menu_source() -> Node:
	var best: Node = null
	var stack: Array[Node] = [world]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children())
		if node is Node2D and node.has_method("menu_options") and "display_name" in node:
			if best == null or node.menu_options().size() > best.menu_options().size():
				best = node
	return best


## WU-335: opens the journal and scrolls to a heading. A member method, not a lambda: queued shots outlive lambda captures.
func _show_journal(journal: Control, heading: String) -> void:
	journal.open()
	await root.get_tree().process_frame
	await root.get_tree().process_frame
	for l: Node in journal.find_children("*", "Label", true, false):
		if (l as Label).text == heading:
			journal.get("_scroll").set_deferred("scroll_vertical", int((l as Label).position.y))


## Scrolls an open journal so the line holding `needle` (in its "_text" RichTextLabel) is at the top of the view.
func _scroll_to_text(journal: Control, needle: String) -> void:
	await root.get_tree().process_frame
	var rt: RichTextLabel = journal.get("_text")
	var at := rt.get_parsed_text().find(needle)
	if at < 0:
		return
	var y := int(rt.global_position.y - (journal.get("_scroll") as Control).global_position.y + rt.get_line_offset(rt.get_character_line(at)))
	print("hint-shot scroll to ", needle, ": y=", y, " max=", (journal.get("_scroll") as ScrollContainer).get_v_scroll_bar().max_value)
	(journal.get("_scroll") as ScrollContainer).scroll_vertical = maxi(0, y - 40)
	await root.get_tree().process_frame
	await root.get_tree().process_frame


## WU-523: drops showing and queued banners so no ribbon or tint from an earlier shot leaks in.
func _clear_banners() -> void:
	var banner: Control = hud.get("_banner")
	if banner == null:
		return
	(banner.get("_queue") as Array).clear()
	banner.call("finish_current")
	banner.visible = false


func _process(_d: float) -> bool:
	if not started:
		# WU-810: no GPU, so most time goes to drawing frames nobody saves. Draw only the 5 frames before a capture.
		# Needs `--fixed-fps 60` (each frame = 1/60 s of game time, drawn or not). Remove if the game gets GPU particles:
		# frame_post_draw, GPU particles, shader TIME and VisibleOnScreen notifiers only advance on drawn frames.
		RenderingServer.render_loop_enabled = false
		_start()
		return false
	if index >= shots.size():
		RenderingServer.render_loop_enabled = true
		GroundCache.flush()  # WU-816: finish background bakes before quit
		return true
	var shot: Dictionary = shots[index]
	if not opened:
		if hud != null:
			_clear_banners()  # WU-523: a shot shows only its own screen
		(shot["open"] as Callable).call()
		if hud != null:
			hud.call("_update_modal")
			_clear_banners()  # WU-496: as the game does, so the backdrop and name-card dismissal happen
		opened = true
		frames = 0
		return false
	frames += 1
	RenderingServer.render_loop_enabled = frames >= int(shot.get("settle", SETTLE_FRAMES)) - 5
	if frames == int(shot.get("settle", SETTLE_FRAMES)):
		DirAccess.make_dir_recursive_absolute(OUT_DIR)
		var file := "%s/%s.png" % [OUT_DIR, shot["name"]]
		root.get_viewport().get_texture().get_image().save_png(file)
		RenderingServer.render_loop_enabled = false
		print("saved %s" % ProjectSettings.globalize_path(file))
		(shot["close"] as Callable).call()
		opened = false
		index += 1
	return false
