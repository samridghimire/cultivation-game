# Backlog done archive

Tasks finished before 2026-10-07, moved out of docs/BACKLOG.md by the planner to keep the work queue short. The CHANGELOG has
the player-facing summary of each. Newer finished tasks are listed in BACKLOG.md "Done" until the planner archives them.

## Finished 2026-10-07 to 2027-01-02 (moved from BACKLOG.md, newest first)
| id | role | task |
|---|---|---|
| WU-873 | world-ui | Delivery mission rows get the item icon, 'need N Item' and a green-when-enough 'have N'; Rewards get icon + count. Planner render 13:10 (shot 24): the need text collapses on icon rows and stones show twice -> WU-877. |
| SIM-422 | systems | GameState.begin_sect_contest / fight_contest_bout / withdraw_from_sect_contest / contest_in_progress with a saved contest_run; enter_sect_contest loops them (same posts and rng). Reviewer: autosave skips a running contest. UI -> WU-874. |
| SIM-424 | systems | The tactic row names what Auto picked and the loss multiplier of the tactic in use (short phrase dropped past 60 chars). |
| C-607 | content | Beast Tamer jobs: bt_stubborn_ox (headman), bt_raiding_fox (woodcutter), bt_reed_herons (marsh_captive, rank 1), bt_spirit_mules (porter_foreman, rank 2); pay matched to C-606. Sim pay -> SIM-423. |
| GFX-571 | world-ui | Fallen Star Market render: no shown person plates overlap or sit on a building; regression test pins it. |
| WU-872 | world-ui | Qi-only items with under half their qi fitting read 'Use anyway (qi wasted)' and need a second press; detail turns warning-coloured. Planner render 07:10 (shot 17): reads. |
| WU-871 | world-ui | Contest entry card gets the shared TacticRow (re-rates the first bout). Bouts all fight before any card shows -> SIM-422 + WU-874. |
| WU-870 | world-ui | Treasury rows: 32 px icon, name, '15 contrib.' column; 64 px detail icon; Buy names the shortfall. Planner render 07:10 (shot 25): reads. |
| SIM-416 | systems | --trace-fights for simulate_first_hour.gd and quiet_stretches.gd; hints player now loses 0 fights in the first 6 months (the C-601 '3 lost' is gone after SIM-403/414). No tuning needed. |
| C-606 | content | Six craft-gated deeds: tm_granary_wards, tm_sleepless_child, tm_market_warehouse, am_rain_terrace, am_wolf_boundary, am_cracked_node; test_craft_work_deeds.gd. Sim pay check -> SIM-419. |
| SIM-421 | systems | Combat.loss_mult_phrase words the loss multiplier (halved / cut by a quarter / ...); strike lines over 120 chars drop the flourish. loss_cost_text unchanged (60-char budget). |
| WU-869 | world-ui | Mission list scroll follows focus; crafting output card 72 px, no repeated name; shop quantity 'x1'; technique caption 'Lv 1/5 · <realm> tier'. Planner render 07:10: 16/24 read; 26 icon still clips, 27 uses the long realm name -> WU-875. |
| SIM-420 | systems | A guaranteed first-long trip falls back to the road pool without road_regions/weather gates; the flag survives an unable arrival. Trace + 10/10 re-run owed -> QA-331. |
| SIM-417 | systems | drop_goal_echoes matches a region's short name ('Qingshi Village' goal vs 'Qingshi' hint); HUD, Next steps and the sheet drop echoes. Planner render 07:10 (shot 05): no echo. |
| C-604 | content | 41 styled foes' descriptions gain a physical tell (no style words); board_* rumours' min_stage pinned to their bounties'; test_enemy_text.gd. |
| WU-868 | world-ui | Techniques window: one-line row captions, Now/Next level bonuses and 'Lv N of M' in the detail. Planner render 01:10: shot 27 reads; caption wording -> WU-869. |
| SIM-406 | systems | crafter_start sim Doctor takes house calls; festering cut 8->10, fevered child 10->12 stones: Doctor d90 46 vs Alchemist 63. Calls never repeat in the sim -> SIM-418. |
| C-602 | content | Five Doctor house calls (hc_*, rank 0/0/0/1/2) on the headman, woodcutter Bai and Porters' Foreman Hu; test_doctor_house_calls. Other crafts -> C-606, C-607. |
| WU-867 | world-ui | Shop detail: 64px icon beside the name, 'You have N   Sells back for N'. Planner render 01:10: shot 16 reads; 'you have' twice -> WU-869. |
| WU-866 | world-ui | Fight report: 'It fights like a brute: Guard counters it.' with Use Guard / Use Auto after the first real fight with a styled foe. Planner render 01:10: shot 14 shows it. |
| WU-865 | world-ui | Trial card gets the shared TacticRow (odds re-rate); the Foes page rates odds three rows a frame. Contest skipped -> WU-871. |
| QA-329 | qa | Baseline refreshed after SIM-409/SIM-399/SIM-414; road encounters 0/10 is the explore-only default policy (no code change); curious first-long 6/10 -> SIM-420. |
| SIM-415 | systems | Press/Guard strike and ward phrases every third round, countered_line per style; text only. 120-char cap for strike lines -> SIM-421. |
| GFX-570 | world-ui | Overlapping person plates: the later lifts up to 12 px, else hides; only nearest/exit/goal plates pinned. Market plates -> GFX-571. |
| SIM-414 | systems | GameState.start_new_game sets combat_tactic auto; saves keep theirs; sims stay steady. Walkthrough harness still Steady -> QA-328 (3). |
| WU-864 | world-ui | Alchemy/Forge output card: 64px icon, name, description, 'You have N', effect; great-success dim line. Planner render 01:10: icon clips, name twice -> WU-869. |
| SIM-403 | systems | combat_balance --styles table (brute counter +10 on 7/14, swift 0/17, armored 9/12); first-hour sim fights with tactics by default (QR3 median 255 -> 173). |
| WU-863 | world-ui | encounters.json `scene_sky` (day/dusk/night/moonlit/starless/storm), validated; EncounterScene draws dusk, moon, starless night and storm; dialogue nodes take a sky (intro dream starless); 20 encounters set one. Planner render 19:10 shot 03: the dream strip is starless. |
| GFX-569 | world-ui | Scene prop 'campfire': pack Fire.png frames over a code-drawn stone ring, flickers unless reduce_motion; road_caravan_fire and road_rogue_campfire. |
| C-601 | content | 47 early foes get a style (15 brute, 19 swift, 13 armored); wild_boar/mountain_bandit/young_mist_wolf softened so first-hour odds hold; test_foe_styles.gd; baseline refreshed. Hints player's early losses rose (1 -> 3) -> SIM-416. |
| WU-862 | world-ui | Foes page 'People' section (rivals/duellists: record, style clause, odds now); bounty board hunts and the threat prompt end with the style sentence. |
| C-603 | content | Six Qingshi Foundation rumours: three tell_village_fh_* gated by each encounter's flag, three board_* for the C-596 bounties. Board rumours ignore the bounties' min_stage -> C-604 item 3. |
| GFX-568 | world-ui | Sprite places centre their plate 4 px below the sprite (label_offset still wins); a person standing inside a place's sprite keeps their plate above their head. |
| SIM-412 | systems | Combat.style_seen = style_known or the unsealed Appraising Eye; Auto, style_clause, roamer tag and guidance use it ('the Eye reads it: ...'). |
| SIM-413 | systems | Combat.tactic_row_label 'Tactic: Guard · 84 in 100 · a loss: -3 stones' (spar: no loss part; lethal: 'a loss may kill you'); choice menu and encounter window share it; loss_advice names the real multiplier. |
| SIM-411 | systems | Auto tactic: Combat.effective_tactic resolves to the known style's counter, else steady; stats, rating key, loss multipliers and advice use it; best_tactic skips auto. |
| GFX-567 | world-ui | Azure Peak: five stone lanterns line the Mountain Path (map.high.lawn_lanterns), at most three ledge-foot boulders. Planner render 19:10 shot 21: reads. |
| GFX-566 | world-ui | scene_props accepts code-drawn `cart_tipped` (GameData.DRAWN_SCENE_PROPS) on four cart happenings; prop_tent on two camp happenings. Planner render 13:10 (shot 12): a tipped cart beside the farmer. Flame -> GFX-569. |
| QA-323 | qa | Baseline refreshed on 44d5da37 (before SIM-409/SIM-410); per-section causes by suspect list. SIM-409's rival styles -> QA-329. |
| WU-861 | world-ui | A roamer's fight option names 'won N, lost M' and its style clause once fought ('style unknown' before); map label gets a 1-letter style tag. Bounty quarry -> WU-862. |
| WU-859 | world-ui | Journal 'Foes' tab: one row per foe fought under realm headers, 'won N, lost M', style clause, odds now. Person foes skipped -> WU-862. |
| SIM-409 | systems | enemies.json person_foes.style_by_element; Karma.npc_enemy gives rivals a style from their strongest root; CharacterData.fought_foes (saved) counts draws and escapes. Baseline diff -> QA-329. |
| GFX-565 | world-ui | Interactable.keep_place_plates_home: a place plate moves at most 12 px from home. Planner render 13:10 (shot 30): the apothecary plate no longer sits on the bounty board. Spec items 2/3 -> GFX-568. |
| SIM-410 | systems | Tactic loss_stones_mult / loss_injury_mult (guard 0.5/0.5, press 1.25/1.25) in defeat outcome and loss preview; advice notes Guard. 'Halved' wording -> SIM-413. |
| GFX-564 | world-ui | Vertical bog boardwalks keep constant width and offset (test_marsh_north_boardwalk_is_straight). Spring/winter render -> QA-329. |
| QA-319 | qa | Dropped by the planner 2027-01-01 07:10: stale owed checks from 2026-12-28..30 (QA landed one task a day); the checks still worth doing moved into QA-330/QA-331. |
| QA-320 | qa | Dropped by the planner 2027-01-01 07:10: stale owed checks from 2026-12-28..30 (QA landed one task a day); the checks still worth doing moved into QA-330/QA-331. |
| QA-321 | qa | Dropped by the planner 2027-01-01 07:10: stale owed checks from 2026-12-28..30 (QA landed one task a day); the checks still worth doing moved into QA-330/QA-331. |
| QA-322 | qa | Dropped by the planner 2027-01-01 07:10: stale owed checks from 2026-12-28..30 (QA landed one task a day); the checks still worth doing moved into QA-330/QA-331. |
| QA-327 | qa | Dropped by the planner 2027-01-01 07:10: stale owed checks from 2026-12-28..30 (QA landed one task a day); the checks still worth doing moved into QA-330/QA-331. |
| GFX-563 | world-ui | Azure Peak's two hall terraces paved (terrace `paved` flag, TilesetTemple); Frost Ledge is a tight stone ledge with ice; fewer lawn boulders. Planner render 07:10 (shot 21): reads as a sect. Rest -> GFX-567. |
| WU-860 | world-ui | One-line mission rows centred; digest bullets hang-indent, pinned by a test. Planner render 07:10 (24, 30): both read right. |
| WU-857 | world-ui | ChoiceMenu cycle rows; 'Tactic: X (odds N in 100)' on the threat prompt and the bounty board. Renders owed -> QA-328 (4). |
| WU-858 | world-ui | Family.proposal_ranks/propose_reason: one 'Propose to X...' row, greyed with 'needs favor N/M' or a wife/concubine submenu. Reviewer fixed the submenu reset. Planner render 07:10 (shot 28): one row, reads right. |
| SIM-393 | systems | contest_training_hint: 'Train for the contest: <art> (N days)' when nothing else applies. Demonic 5 seeds x 365 days: longest quiet stretch <= 24 days on every seed. |
| SIM-404 | systems | CharacterData.losses_by_foe (saved); Combat.style_known/style_clause; the odds line names a known foe's style and counter; the tactic clause stays quiet for unknown styled foes. Escapes/draws -> SIM-409; Foes page -> WU-859. |
| GFX-561 | world-ui | encounters.json `scene_props` (validated sprite ids, x) drawn between ground and figure; ten encounters carry pack props. Planner render 07:10 (shot 12): sacks and barrels, no cart -> GFX-566. |
| GFX-562 | world-ui | LabelFade.separate_plates lifts an overlapping place plate up to 12 px, else hides it. Planner render 07:10 (shot 30): plates no longer overlap, but the apothecary and board plates sit on the wrong sprites -> GFX-565. |
| C-598 | content | The three Blood Lotus tell_ rumours renamed tell_bloodlotus_first_* to match their C-592 encounters; the SIM-391 season test covers them; gates pinned by a test. |
| SIM-399 | systems | first_hour.gd --tactics (Combat.best_tactic before each fight). 5 seeds, 6 months: lost 1 -> 0 median, QR3 day 200 -> 189, first Mist Wolf win 331 -> 284. Kept opt-in; default + per-style table -> SIM-403. |
| WU-855 | world-ui | Sheet 'Tactic: X' button with blurb; fight odds line names a non-steady tactic; encounter fight choices get a cycling 'Tactic: X (odds N in 100)' row. Threat prompt and bounty board -> WU-857. Planner render 01:10: shot 18 reads. |
| SIM-401 | systems | Text.they/them/third; named-NPC strings in family, friend_invite, mentorship, letters, rivals and game_state read she/he. |
| WU-856 | world-ui | Mission rows: one-line title with ellipsis, first unmet need as a dim caption. Planner render 01:10 (shot 24) reads; one-line rows sit low -> WU-860. |
| SIM-400 | systems | Deeds `requires.profession` {id, min_rank}: hidden without it, greyed below rank; odd-jobs hint names a house call first. Reviewer fixed npc.gd's errand menu. Deeds -> C-602. |
| C-599 | content | Three once-only Qingshi Foundation happenings (family begs protection, headman's field blessing, childhood friend returns). Rumours -> C-603. |
| SIM-398 | systems | enemies.json styles brute/swift/armored (optional per enemy), Combat.tactic_counter, loss_advice clause, one style line in the fight log. No foe styled yet -> C-601. |
| WU-850 | world-ui | main_menu shot strip was the harness (holder now a CanvasLayer); ChoiceMenu portrait sits beside the name/hearts header. Planner render 01:10: shot 28 reads. |
| GFX-560 | world-ui | Ridge court paved edge to edge (TilesetTemple, cracked variant); marsh boardwalk joint is one landing (Scenery.boardwalk_landings). North marsh walk -> GFX-564. |
| SIM-397 | systems | Guidance._add_tactic_clause: a below-Easy, non-Deadly card fight line gets '(Guard: 84 in 100)' when Combat.best_tactic beats the player's tactic by 10+ points; once per card; the HUD short line too. |
| WU-854 | world-ui | Deadly fight missions fold into one 'Beyond your strength (N)' row at the bottom; greyed rows show their first unmet need inline. Planner render 19:10: shot 24 needs wrap mid-title -> WU-856; fold row unrendered -> QA-328. |
| SIM-394 | systems | Text.their(gender): the proposal refusal and lend-a-hand verb say her/his. Planner render 19:10: shot 28 reads 'with her chores'. Other strings -> SIM-401. |
| C-600 | content | Village Apothecary max_price 5000 (no item lost its only seller); keeper renamed Apothecary Cui. Data test. |
| SIM-390 | systems | A recipe-less Doctor below its saving target hears the best-paying job within 3 route days; crafter_start --ledger gains a chores column. Ledger runs -> QA-328; Doctor deeds -> SIM-400/C-602. |
| WU-853 | world-ui | The ghost frame was the walkthrough harness (it closed the breakthrough window without Continue); harness presses Continue; test_encounter_has_no_ghost_frame. Planner render 19:10: shot 12 clean. |
| WU-852 | world-ui | is_plain_exchange treats blow words as routine, so real fight logs collapse; test from a real boar fight. Planner render 19:10: shot 14 still full because the harness expands summarised fights -> QA-328. |
| SIM-396 | systems | Fight tactics: enemies.json `tactics` (shipped press 1.2/0.8, guard 0.9/2.0), CharacterData.combat_tactic (default steady), Combat.win_chance_with/best_tactic, GameState.set_combat_tactic, opening line names a non-steady tactic. Picker -> WU-855; tuning -> SIM-402. |
| GFX-558 | world-ui | Pad glyphs at the largest integer scale that fits the key bar; the interact chip shows the pack button sprite on pad; walkthrough --pad. Pad renders -> QA-328. |
| WU-851 | world-ui | CombatReport.short_plan: plain exchange runs collapse into 'N exchanges: ...' with a 'Full log' button. Planner render 13:10: shot 14 still shows all 13 swings -> WU-852. |
| SIM-387 | systems | Guidance.rogue_bounty_hint: a sect-less player on a card under 3 lines gets the first bounty rated at the floor or better. quiet_stretches --stay-rogue -> QA-327; --check -> QA-323. |
| GFX-559 | world-ui | Place names full within 6 tiles, fade by 8; exits and hinted places always show; the existing show_all_labels setting restores the old look. Renders -> QA-327. |
| QA-326 | qa | Layout guard covers the fight window (full log, spoils, advice), the sect hall menu and a friend menu; no layout bug found. |
| WU-849 | world-ui | The breakthrough window holds the surpassed-rival line and New notices; the HUD skips the realm/failed-gate card when the window showed it. Planner render 13:10: shot 09 shows one result. Ghost frame in shot 12 -> WU-853. |
| C-597 | content | Sun max_price 150; a new Qingshi Village Apothecary stocks the 38 dear untagged items. Stocks 7,000,000-stone pills, keeper's surname clashes -> C-600. |
| SIM-395 | systems | Combat.odds_label_for(carries_hp): the cost clause only downgrades where hp carries ('close: you would finish near N of M hp'); sect trial lines read 'Sect trial for <rank>'. --check -> QA-323. |
| SIM-384 | systems | The hints sim takes the weekly explore line for everyone; longest quiet stretch 20-23 days (was 16-28). Baseline diff -> QA-323. |
| GFX-557 | world-ui | The title pavilion crowns a middle-range peak (PAVILION_RANGE), wall in that range's colour. Planner render 07:10 (shot 01): it stands on the crest; accepted. |
| WU-848 | world-ui | The fight log starts at four rows and grows with each line. Planner render 07:10 (shots 13/14): reads right. |
| QA-325 | qa | tests/unit/test_walkthrough_layout.gd: breakthrough window, headman menu, chore/days-pass card fit 1280x800 with no clipped label. Fight window, sect hall and friend menus -> QA-326. |
| SIM-391 | systems | Optional rumors.json `season` (validated, honoured by Rumors.eligible), set on every seasonal tell_ rumour. The bloodlotus_* rumours match no encounter id -> C-598. |
| SIM-368 | systems | Verdict (a): the hints sim now treats an affordable local cure it skipped; unactionable injury rows 2 -> 0 over 10 seeds x 365 days. |
| WU-845 | world-ui | screenshot_screens.gd shoots calendar, load game (two saves), village book and main menu; all fit at 1280x800. Main-menu grey strip under the backdrop (harness only?) -> WU-850. |
| C-596 | content | Three Foundation bounties at the Qingshi board (Moon-Ridge Elk 100, bandit chieftain 115, drowned shade 120). |
| WU-846 | world-ui | The breakthrough window replaces the chance list with the outcome (realm, lifespan, qi cap / fail, qi lost) and one Continue. Planner render 07:10 (08/09): reads right. Double result card after it -> WU-849 (top). |
| SIM-388 | systems | _rate_fight drops deed and bounty fights two realms below the player (an accepted hunt stays). Planner render 07:10 (shot 30): the boar line is gone; the card now leads with the sect trial as 'Easy fight' -> SIM-395. |
| WU-847 | world-ui | Family and clan screens show the heart row (HudIcons.favor_row) with the favour number. |
| GFX-555 | world-ui | card_style content margin = border + 4 (14); HUD guide card 344 wide. Planner render 07:10 (26, 28, 30): text clear of the frame. |
| SIM-389 | systems | The hints sim works its sect mission before friend lines; Blood Lotus longest stretch 81/28/76/80/33 -> 40/27/33/40/42 (target 3 of 5 <= 30 not met). Contest goal step -> SIM-393. |
| GFX-554 | world-ui | UIStyle.hint_label follows controls_changed; the hint bar draws pack pad glyphs (pad_*). Interact chip and the 2x glyph in a 28 px bar -> GFX-558. |
| C-595 | content | Dropped 2026-12-30 07:10 (planner): premise wrong. Player hp is fresh at every fight (only tournament bouts carry it), so an hp remedy does nothing. The 'costly' odds clause it relied on -> SIM-395. |
| SIM-372 | systems | A recipe-less profession (Doctor) hears the odd-jobs line below 30 stones: Doctor d90 stones 10 -> 29, stuck weeks 12 -> 1. Past 30 stones + chore ledger -> SIM-390. |
| C-593 | content | Premise out of date: Sun sells no herb/ore/beast material; a data test pins his village stock. His untagged shelf still sells Core-tier pills -> C-597. |
| WU-843 | world-ui | Favour rows on the deed result card show the pack heart (dimmed for a loss). Family/clan Favor lines, render 28 -> WU-847. |
| WU-844 | world-ui | ChoiceMenu.row_label appends (reason) to a disabled row; the log fades under the days-pass card. Planner render 01:10: shots 23 and 30 read right. |
| SIM-365 | systems | Guidance._faster_spot for rogues (1.3x within 3 route days or 20+ days saved); the test rogue walks home and forages: longest stretch 58/32/32 -> 28/28/14. Balance check -> QA-323. |
| QA-324 | qa | SectHall.shop_options deleted; first_fight shot titled; rumours have no season field -> SIM-391. Shot 09 opened by the planner 01:10 -> WU-846. |
| GFX-553 | world-ui | Title: the pack cultivator stands on the grass at 2x, the pavilion gets a retaining wall. Planner render 01:10: whole figure, reads as the chibi subject; accepted. |
| SIM-385 | systems | explore/roamer fight lines skip foes two realms below. Planner render 01:10: shot 30 still says "Easy fight: Wild Boar · 100%" (another kind) -> SIM-388 (top). |
| SIM-386 | systems | Rumours honour optional `sect` and `min_stage`; three Blood Lotus tell_ rumours; min_stage 3 on the loose-cultivator ones. |
| SIM-373 | systems | The sim takes the first-technique goal first; no "Court X: 0 more" when no station fits. Target (6/10 seeds <= 14 days) not met: friend lines beat the mission goal -> SIM-389. |
| GFX-552 | world-ui | screenshot_screens.gd --late-bag-shot (Nascent Soul, twelve late herbs): bag, shop Sell tab and HUD card read; no code fix needed. |
| WU-840 | world-ui | village_book and the main-menu plaque use card_style(); settings rows clear the frame border. card_style content margin vs border -> GFX-555; missing screens shots -> WU-845. |
| C-594 | content | Six tell_ rumours (corpse ferry, lantern hag, Blood Lotus recruiter, three loose-cultivator jobs). Reviewer: rumours now honour max_realm and rogue_only. Sect gate for the C-592 three, min_stage -> SIM-386. |
| WU-841 | world-ui | Combat.odds_label: a costly Easy fight reads Fair on the card, report, encounter window and board; 'Deadly' without '0'; Deadly fights sort after doable missions. Planner render 19:10: shots 14 and 24 agree. |
| WU-842 | world-ui | Greyed info rows carry a reason; the fuzz test fails on a disabled row with neither reason nor parenthetical. Planner render 19:10: the reason only shows on focus, the contest row reads bare (shot 23) -> WU-844. |
| SIM-383 | systems | Time-skip card fills free slots with the first uncategorized entries (deduped, cut at 90 chars); never only the count line; GOT_AWAY 'then slips the hook'. Planner render 19:10: shot 30 card names what happened; it covers the log -> WU-844. |
| GFX-551 | world-ui | InputConfig.hint(keyboard, pad) picks the last-used device's text in shop, scroll footers, calendar, creation, credits. Pack pad glyphs, refresh on device switch -> GFX-554. |
| GFX-549 | world-ui | RealmDef.stage_short pill (full label as tooltip); name never ellipsised, pill wraps under it (HFlowContainer). Planner render 13:10: shot 30 whole. Card width -> GFX-552. |
| GFX-550 | world-ui | Nine late-game herbs get their own tinted pack icons (data/sprites.json). Unrendered -> GFX-552. |
| SIM-382 | systems | Verdict (a): the hints sim's crafter takes the explore line weekly before friend lines; alchemist craft happenings by d365 median 0 -> 3. Everyone else -> SIM-384. |
| WU-839 | world-ui | Sect hall: one 'Sect treasury (N contribution)' row, no other-sect Join rows for members, 'duty done'. Planner render 13:10: shot 23 fits; greyed contest row without reason -> WU-842. |
| WU-838 | world-ui | Result card reward rows on one line (no per-glyph wrap), 2x icons. Planner render 13:10: shot 05 reads across. Favour heart -> WU-843. |
| SIM-381 | systems | Combat.expected_hp_left + odds_cost_clause: Easy ratings add 'costly: expect to end near N of M hp'; Guidance calls a costly win 'Fair fight'. Card/report mismatch -> WU-841; --check -> QA-323. |
| WU-835 | world-ui | DuelStage.hold_at test hook; walkthrough first_fight shows the element slash; shots 07b breakthrough aura, 07c fail smoke. Staging title, 09 smoke -> QA-324. |
| C-584 | content | 11 ridge tell_ rumours for the C-582 happenings and six more, gated by realm and each encounter's once-flag. Season gate -> QA-324. |
| SIM-367 | systems | Part 1: Exploration.craft_open + x10 weight for open one-off craft happenings, craft places up to 14 route days, quiet_stretches --craft counts all 22; alchemist 0/0/1 of 22 met (target >= 3 not met) -> SIM-382; balance check -> QA-323. |
| GFX-548 | world-ui | UIStyle.key_cap_style: raised keyboard caps, round amber pad caps, amber edge on the interact prompt. Pad render, pack glyphs, hint lines -> GFX-551. |
| WU-837 | world-ui | Result card hides the bar when done, item/stone icon per reward row, word-cut title. Planner render 07:10 (shot 05): the reward text runs one letter per line -> WU-838 (top fix). |
| WU-836 | world-ui | Walkthrough shots 21-28 (sect hall, missions, treasury, crafting, techniques, friend, revive, winter); techniques row ellipsis. Hall menu, duty wording -> WU-839; HUD name cut -> GFX-549. |
| GFX-547 | world-ui | card_style() on 20 more windows (dialogue, encounter, choice, report, crafting, techniques, family, clan, settings, ...); the stage figure's grey hair is the sprite's own colour. village_book, plaque, renders -> WU-840. |
| SIM-379 | systems | The hints sim reports at the hall before friend lines: 'Report at' on the card at azure_peak 20+ days -> 1 row per seed; longest stretches 20/25/18/21/23. |
| SIM-380 | systems | Item plurals in deed/loot/spoils notes (Items.item_plural); the bottleneck pace line says 'ready to break through (N%)' without years left. |
| GFX-545 | world-ui | Own tinted pack icons for 12 early herbs (planner opened walkthrough 14: reads well). Late herbs -> GFX-550. |
| GFX-544 | world-ui | PlayerLook.sprite_key shared by Player and the breakthrough stage (sex/sect sheet). Planner re-render 01:10: same Villager3 sprite, but the hair reads grey on the stage -> GFX-547. |
| C-592 | content | Three once-only Blood Lotus first-season happenings in the marsh (leech pool, Reed Hall captive, rival's hunt), sect_only, max_alignment -30. Who meets them, tell rumours -> QA-322, C-594. |
| SIM-374 | systems | quiet_stretches' hints player acts on spar, lend-a-hand, congratulate and court lines (`--no-friend-lines` opts out); seeds 1/3/5 longest stretch 13/19/20 -> 21/37/25 (honest, friend walks are long). Favor-tier 'new' marks -> SIM-379. |
| SIM-370 | systems | Part 1: Guidance._far_lines_last puts person lines >3 route days away below local ones, adds a local explore/sect-work line when only idle lines are left. Before/after, 'Report at' at azure_peak -> SIM-379. |
| WU-834 | world-ui | Bag: one money line per item ('Sells for N each at ...' / 'no merchant buys it'); Attributes in the sheet's left column, above the fold (planner opened walkthrough 15/16: read well). |
| GFX-542 | world-ui | UIStyle.card_style(): nine_path_panel_2 border at 2x for HUD status/Next steps/log cards, bag, sheet, shop, journal, trial card, breakthrough panel. Other modals -> GFX-547. |
| SIM-378 | systems | past_elder_mo also true on npc_met_elder_mo or Basic Breathing known; HUD short hint never cuts a realm name (planner walkthrough 18: 'Goal: Learn your first technique'). |
| WU-833 | world-ui | A speakerless dialogue node hides the speaker row; node field `scene` (+ `night`) draws an EncounterScene strip; the dream shows the village at night (planner opened walkthrough 03: reads well). |
| GFX-543 | world-ui | DuelStage.element tints the slash with the striking technique's element colour; pack snow flakes tinted grey-blue. Renders and flags -> WU-835. |
| QA-299 | qa | Dropped 2026-12-29 19:10 (planner): owed renders/traces of older rounds, superseded by the planner's walkthrough re-runs and later QA tasks; QA had landed nothing for 36h under the long queue. |
| QA-302 | qa | Dropped 2026-12-29 19:10 (planner): owed renders/traces of older rounds, superseded by the planner's walkthrough re-runs and later QA tasks; QA had landed nothing for 36h under the long queue. |
| QA-306 | qa | Dropped 2026-12-29 19:10 (planner): owed renders/traces of older rounds, superseded by the planner's walkthrough re-runs and later QA tasks; QA had landed nothing for 36h under the long queue. |
| QA-308 | qa | Dropped 2026-12-29 19:10 (planner): owed renders/traces of older rounds, superseded by the planner's walkthrough re-runs and later QA tasks; QA had landed nothing for 36h under the long queue. |
| QA-314 | qa | Dropped 2026-12-29 19:10 (planner): owed renders/traces of older rounds, superseded by the planner's walkthrough re-runs and later QA tasks; QA had landed nothing for 36h under the long queue. |
| QA-315 | qa | Dropped 2026-12-29 19:10 (planner): owed renders/traces of older rounds, superseded by the planner's walkthrough re-runs and later QA tasks; QA had landed nothing for 36h under the long queue. |
| QA-317 | qa | Dropped 2026-12-29 19:10 (planner): owed renders/traces of older rounds, superseded by the planner's walkthrough re-runs and later QA tasks; QA had landed nothing for 36h under the long queue. |
| QA-318 | qa | Dropped 2026-12-29 19:10 (planner): owed renders/traces of older rounds, superseded by the planner's walkthrough re-runs and later QA tasks; QA had landed nothing for 36h under the long queue. |
| WU-832 | world-ui | Trial card and journal ladder show a rank's rewards as Stipend / Duty / Treasury rows (3 wares, '+N more'); planner opened walkthrough 20: reads well. Row icons: small, no task. |
| C-591 | content | Three once-only marsh road happenings: the corpse ferry, the Blood Lotus recruiter, the lantern hag. Fuzz lines -> QA-321. |
| WU-830 | world-ui | Creation pre-fills a generated, non-reserved name; Reroll Fate and a sex change reroll it unless typed (planner opened walkthrough 02). |
| SIM-377 | systems | GameData rejects a data NPC within 15 years of their lifespan; Gong 78 -> 55, Pei, Ku, Heng lowered; fixed '1 days' in a sect duty line. |
| WU-831 | world-ui | Walkthrough shots 11-18 (fight, report, fishing, shop, bag, sheet, teacher, night); fixed '1 spirit stones' and '~0 days' pace line. Elder Mo goal -> SIM-378; bag, sheet -> WU-834; fight staging -> WU-835. |
| GFX-541 | world-ui | Breakthrough window: pack wood plank title, Theme Wood frame (`ui_stage_frame`), full-width stage, pack player sprite. Figure's look, realm card -> GFX-544. |
| WU-829 | world-ui | Family stand spots keep a plate's reach clear of ponds (unit test). Render -> QA-317. |
| C-590 | content | Result lines for the 11 chores that had none (herbs, boar, roof, odd jobs, firewood, deadfall, crates, stalls, ledgers, lanterns, water). |
| SIM-375 | systems | TimeSkip.progress_line: the meditation/seclusion card adds 'about N more days at this spot' (planner opened walkthrough 06: reads well). |
| GFX-540 | world-ui | Rain, snow, autumn leaves, spring petals and rain splashes from the pack's FX/Particle sheets (fx_rain, fx_rain_floor, fx_leaf, fx_leaf_pink, fx_snow); code squares as fallback. White snow on pale ground -> GFX-543. |
| SIM-376 | systems | A bought qi-pill goal rests 30 days, a far goal rests on odd days: stay-rogue first friend never -> d44 (10/10), seeds differ, d90 earned 77-89 (median 79, target 80), new days median 16 (target 17). Balance check -> planner 13:10. |
| C-589 | content | Three once-only Fallen Star Market road happenings: the salt caravan, the bone reader, the stone swap. Who meets them -> QA-321. |
| WU-828 | world-ui | Journal Today moves a card below the fold instead of cutting it; plates hide behind a dialogue's dim backdrop. Azure gate stele repeats the banner's name (scenery): dropped. |
| WU-827 | world-ui | TimeSkip.deed_summary: a deed of 1+ days shows a result card (result line, stones, items, favour); the time-skip overlay holds Milestone banners. Reviewer: no card for 0-day deeds. Banner-hold test -> QA-321. |
| GFX-539 | world-ui | Pack FX: slash over the struck figure (heavy variant), aura on a breakthrough, smoke on a failure; reduced motion holds a frame. Renders, element colour -> GFX-543. |
| QA-316 | qa | Core Formation fuzz profile; every fuzz message checked for doubled words, '1 days', empty parens, '+0', snake_case; fixed 'in 1 days' sect notices and '+0 favor'. Card-line sweep at Qi Refining -> QA-321. |
| SIM-371 | systems | Demonic newcomer's 90 days measured: longest stretch <=12 in 9/10, Blood Lotus joined 10/10 by d60, no righteous-only line. Report goal from Qingshi, marsh road line -> SIM-373/SIM-374. |
| WU-826 | world-ui | tests/sim/screenshot_walkthrough.gd shoots 12 moments of a new game; creation hides the title cultivator behind the panel. Chore result card, meditation gains, milestone banner -> WU-827; journal order, Azure arrival, dream plates -> WU-828; breakthrough look -> GFX-541. |
| WU-825 | world-ui | Title cultivator at 2x with the qi motes at his head; screens shot hides the pause menu behind Settings/Help; map, clan, family, gossip fit. bounty/sect_balance shots -> QA-320. |
| GFX-538 | world-ui | Forest Winter stall plate on open snow with a snow cap; roamers avoid water and place plates; first-hour shots settle 14 frames. Marsh/ridge Winter renders -> QA-320. |
| C-588 | content | Three rogue-only stage-3+ happenings: cloth-run escort (market), leech-swarm bounty tip (marsh), apothecary herb contract (forest). Who meets them -> QA-320. |
| WU-823 | world-ui | Place plates follow people's rule (clear of HUD cards, inside the screen): marsh 'Yin Gathering' whole; Qingshi 'Hea..' was a stale layout (14 settle frames); `--dump-labels`. Forest daughter's plate -> WU-829. |
| SIM-369 | systems | Guidance.rogue_savings_goal (gear, qi pill, manual within 3 route days): 'Saving for ...' and 'You can afford ...' lines; the hints rogue buys the goal. Reviewer kept the headman line unwrapped. Trace -> QA-320. |
| GFX-537 | world-ui | Ridge Winter: Cairn Keeper Dun's stand spot moved onto open ground. Wen Qing's stale plate, forest Winter stall -> GFX-538; Lin Longyuan is a generated visitor (dropped). |
| C-586 | content | Three rogue-only happenings at Qi Refining stage 0+: a charcoal burner's hauling, a herb buyer, Hunter Ma's deer. Which seeds meet them -> QA-319. |
| WU-824 | world-ui | Part 1: the map's place tooltip is a custom panel beside the focused or hovered place, clamped inside the map. Unopened screens, map.png -> WU-825. |
| GFX-536 | world-ui | Title foreground in pack art (rock, pines, grass, dusk modulate), code pines as fallback. Small cultivator -> WU-825. |
| SIM-366 | systems | road.first_long_trip_days 5: the first trip of 5+ days always meets a road happening (road_first_long_met). Before/after -> QA-319. |
| SIM-364 | systems | Partly: the hints sim takes 'new stories' trips weekly; longest first-year stretch median 23 -> 20, 2/10 seeds <= 14. Far lines, report goal -> SIM-370; friend lines -> SIM-374. |
| C-587 | content | Three Azure Peak road happenings: the applicants, the toll bridge, the fallen disciple's sword. |
| GFX-533 | world-ui | Marsh Winter far place plates stay dark; forage spots avoid people's plates. Roamer at Family Home, after shot -> GFX-538. |
| SIM-363 | systems | Partly: the hints rogue takes the earning line under 20 stones (Guidance.rogue_earning_hint); d90 earned 46-63, median 57 < 90. Savings goal -> SIM-369. |
| GFX-534 | world-ui | Forest pond spots and right-edge plates already fine; screenshot_regions.gd waits 14 frames after a camera jump so plates re-spread (Yun's plate whole). Winter Charcoal Burner's Stall -> GFX-537. |
| WU-822 | world-ui | Help Calendar label one line, Controls bottom margin; mission list a whole number of rows; a grandchild under teaching age shows a disabled Teach with the reason. Map tooltip and unopened shots -> WU-824. |
| QA-307 | systems | Fresh-explore rounds measured (1.05 explore days per new happening, Beast Ridge the main fresh place); 7 of 8 craft happenings never met by crafters -> SIM-367; unactionable card rows -> SIM-368; baseline refreshed. |
| SIM-362 | systems | quiet_stretches `--trace-card`; the hints policy already keeps every first-90-day stretch <= 10 days (the road to the sect). Quiet road -> SIM-366, C-587. |
| C-585 | content | Gong Shouzhi's rematch, grandson and winter board happenings at the market, a tell rumour for the grandson. |
| WU-821 | world-ui | A place plate mostly over water draws on a dark backing; a stuck person plate slides clear of a HUD card (parts 3 partial, 4). Hea.. plate, son's plate on the pond, Yin Gathering -> WU-823. |
| GFX-535 | world-ui | Title and creation rendered (screenshot_screens.gd --title --creation); the title cultivator is the pack's player sprite. Foreground tiles -> GFX-536. |
| SIM-358 | systems | Curious-years drift attributed to RNG-path shifts (C-572, SIM-350), no rule regressed; family_years 3300: a grandchild trained 5/10, never matched. |
| GFX-532 | world-ui | Azure Peak Winter yard props get a contact shadow on snow. Ridge plates on a fir/road, Wen Qing at the edge -> GFX-537. |
| GFX-531 | world-ui | Marsh Autumn/Winter at player zoom: Old Monster Gui's rain spot moved off the pond; test_no_marsh_spot_in_a_pond. Pale Winter plates, Carver Ku, roamer by Family Home, rack snow -> GFX-533. |
| SIM-360 | systems | `--stay-rogue` in rogue_season/quiet_stretches: a never-joining hints rogue holds ~5 stones at d30/60/90 (about 0.1 a day), first fair win d23, longest quiet stretch 9-16 days. Earning gap -> SIM-363. |
| C-581 | content | Per-clan gift_items and gift_phrase polished to fit each clan's trade. |
| GFX-530 | world-ui | Misty Forest Spring/Autumn at player zoom: Npcs.off_water moves a family stand spot out of a pond. Son's plate on the pond, right-edge plates, Summer/Winter -> GFX-534. |
| SIM-343 | systems | Foundation goals measured: the sim missed the 'Goal: Cultivate to ...' form (sim fix); Foundation median 607 -> 588, 10/10. Remaining rows (Get to know x4, contest x3) small: no task. |
| QA-310 | qa | Trial card open() focus test for a sect member (item 2); the digest card has no buttons. Items 1 and 3 (renders) -> QA-317. |
| SIM-359 | systems | The grandchild train line shows when unaffordable and names the shortfall; `--trace-grandchild` in family_years. Baseline refresh of family_years -> SIM-358. |
| WU-820 | world-ui | Family screen rendered with three generations: the list scrolls to the focused row; --family setup has a training-age grandchild and a grandson in a sect. Teach reason for a 7-year-old -> WU-822. |
| C-583 | content | Named weiqi elder Gong Shouzhi (elder_gong) at Fallen Star Market with lines, birthday and npc_favor in the weiqi story. More stories -> C-585. |
| WU-819 | world-ui | Parts 1-2: LabelFade.shift_inside keeps people's plates inside the screen, HUD panel rects block plates (unit tests). Parts 3-5 and renders -> WU-821. |
| WU-818 | world-ui | 14 HUD screens opened at 1280x800: empty auction hall hides its bid column, a toddler's training list folds to one line. Help, map, mission board leftovers -> WU-822. |
| SIM-361 | systems | An allied NPC clan's adult in the fight's region strikes once per 180 days (relations.alliance_aid), in-law first, never against their own clan or in spars; reviewer: never the ally or companion already fighting. |
| GFX-528 | world-ui | Azure Peak Beast Ridge plate moved below the ridge art (off the arrival banner); ridge battlefield plate shifted inside the screen. Wen Qing cut at the right edge -> WU-819; azure Winter view_br, training-yard props in Winter -> GFX-532. |
| QA-311 | systems | The rogue season sim is seeded already: identical early days are the hints player's scripted opening (sect joined on day 24 by intent); documented in the sim header. A never-joining rogue -> SIM-360. |
| SIM-355 | systems | Household guidance names grandchildren; family_years reports the third generation (3300 days: grandchild 10/10, a grandchild trained 2/10, matched 0/10). Third generation barely used -> SIM-359. |
| GFX-526 | world-ui | Market trodden ground reads as worn grass (cherry-picked part b); barrels, crates and a hay sack moved off the dirt strip. Marsh water plates, "Yin G..." cut by the card -> WU-819; marsh Winter racks view_bl -> GFX-531. |
| C-582 | content | Five once-only ridge happenings with Xuan Moying (3) and Ye Zhuoran (2), kind and cold choices with npc_favor. Rumours -> C-584. |
| GFX-529 | world-ui | Market Winter: Envoy Hall plate off its roof; Misty Forest Shimmering Rift plate moved to the bank. Hua Qingyi under the banner, family plate on the pond -> WU-819; Zhuge Shu is a generated name (dropped); Spring misty view_c -> GFX-530. |
| WU-817 | world-ui | Allied clan pair and gift lines sit under each clan's row; GroundCache.flush() on window close, quit to menu and main-menu Quit. Family/clan screens not rendered -> WU-820. |
| SIM-357 | systems | Sects.check_send_child/send_child take people: send a grandchild to a sect; sect hint, coming-of-age note, letters, recall and Family-screen buttons cover grandchildren. |
| SIM-356 | systems | Optional per-clan `gift_items`/`gift_phrase` in data/clans.json (NpcClans.allied_gifts, shared pool fallback), validated. Lists to polish -> C-581. |
| GFX-523 | world-ui | Misty Forest Autumn views rendered (tl/tr/bl/br/c, tr not opened); Charcoal Burner's Stall plate moved off the rift beam. view_tr, Shimmering Rift plate over the river -> GFX-529. |
| WU-816 | world-ui | Cold-run abort found: ground bakes on worker threads still running at quit; capture scripts call GroundCache.flush(); cold runs exit 0. The game's own quit -> WU-817. |
| SIM-352 | systems | Training check/assign/teach/give take people; grandchildren trained, taught and paid for, named in hints, milestones and adult help; buttons on the Family, training and NPC screens. Household guidance -> SIM-355. |
| C-579 | content | Three fitting items per sect child gift, seven in the clan alliance pool. Per-clan gift schema -> SIM-356, C-581. |
| C-578 | content | No merchant lies within 4 route days of Azure Peak and Qingshi: DESIGN.md open question added, no data change. If approved -> C-580 (blocked). |
| GFX-527 | world-ui | Aerie Winter checked (fine); market crater plate moved to the snow rim; `--focus=` matches abode ids. Envoy Hall and Hua Qingyi plates, market Winter views, Zhuge Shu -> GFX-529; azure_peak Winter view_br -> GFX-528. |
| SIM-354 | systems | A kill deed kills the living named npc with that deed_context (Farmer Tian); reviewer moved the old-save burial into load_save_dict. |
| WU-815 | world-ui | Clan screen lists the wed pair and the last New Year gift per allied clan; reviewer added the player's own marriage. Lines under each row -> WU-817. |
| SIM-353 | systems | Family hint lines stamp per child and kind, so an ignored line steps aside for the next. Owed sim numbers -> SIM-355. |
| SIM-341 | systems | Re-landed from the saved patch: merchant method line for a sect member with nothing to claim, element manuals tagged scripture, the hints sim buys a method. |
| C-577 | content | npc_favor on 7 marsh and 6 ridge stories, stand-ins named. Ridge great elders -> C-582. |
| WU-814 | world-ui | Grandchildren rows and the married line (spouse's clan) on the Family screen. Render -> WU-817. |
| C-575 | content | npc_favor on 8 market and 7 Azure Peak stories, stand-ins named. Weiqi elder -> C-583. |
| GFX-525 | world-ui | Generated drying_rack, weapon_rack, practice_post and drum props: 3 marsh jars became racks, Azure Cloud Hall's yard got 5; placement tested. Winter racks and the unopened views -> GFX-526, QA-318. |
| SIM-351 | systems | An allied NPC clan sends a New Year gift once a year (clans.json `relations.alliance_gift`, stamp `clan_gift_day_<clan>`); no passive decay exists, so the Friendly floor is moot. Clan-screen line -> WU-815. |
| GFX-524 | world-ui | Ridge Spring scree gets Spring-only bloom clumps (Summer hash unchanged, GroundCache 25) (part 1). Aerie/market/frost ledge in Winter -> GFX-527. |
| C-576 | content | Named `farmer_tian` (Tian Gen) with favor, birthday, lines, two scenes; gives the villager deeds via deed_context (regions.json deed_giver removed); npc_favor on six field stories. Kill deed leaves him alive -> SIM-354. |
| SIM-350 | systems | A sect child at rank >= 2 (or Foundation+) sends 5-12 stones and sometimes an item with the yearly letter (family.json `sect_child_gift`). More item variety -> C-579. |
| SIM-349 | systems | Matches for grandchildren ('Only your own children and grandchildren.'), the hint names own children first, great-grandchild births announced. |
| WU-811 | world-ui | Winter: the Next steps card header and goal line lifted to ~5:1 contrast on snow (test_hud_card_contrast); plates, key bar, log fine (part 1). Zhuge Shu's Winter plate -> GFX-527. |
| WU-813 | world-ui | The banner holds 3.6 s by design: the capture wait is 4500 ms (no warning); the log card's box is transparent while empty. Cold-run exit 134 unexplained -> WU-816. |
| SIM-348 | systems | `tests/sim/family_years.gd` (+ unit test, balance sections): hint policy 0/10 matches (the sect line hides the match line -> SIM-353); `--direct` 10/10 matches, 20 months of adult help, grandchild 3/10, alliance 6/10. |
| SIM-347 | systems | Descendants' marriages bind NPC clans to the player; the match list skips courted people and prefers friendly clans, with a clan note; alliance line on the wedding day. |
| WU-812 | world-ui | Family screen: Arrange a match (disabled with a reason), candidate list with Choose/Cancel and gamepad focus, Married to / Grandchildren lines. Not rendered -> QA-318. |
| SIM-345 | systems | `first_hour_presses.gd --foe-table/--curious`: no boar farming on main (Weak foes 19% of wins after month 3; Mist Wolf wins from Q2); no rule change. |
| GFX-522 | world-ui | Ridge Spring pines/bamboo/firs get a fresh new-growth tint, Spring scree moss 0.3 (partial). Spring flowers, Aerie Winter cap, market Winter misfits, snow -> GFX-524. |
| C-574 | content | Eight once-only seasonal `forest_year_*` happenings in Misty Forest (four mortal, four Foundation), each with a rumour; Xiao Ling and Hunter Ma gain npc_favor. |
| SIM-346 | systems | `Children.adult_help`: a grown own child with a profession, not in a sect, at the family home region, favor >= 0 brings 3-8 stones a month (sometimes an item); family.json `adult_child_help`. Uses FamilyHome regions already. |
| GFX-521 | world-ui | Muted props: 12 in fallen_star_market, 7 jars/barrels in the marsh, 7 on the Azure Cloud Hall terrace; placement test. Marsh rack/net, training ground, 15 views unopened -> GFX-525. |
| WU-810 | world-ui | Capture scripts draw only the 5 frames before each shot (`render_loop_enabled`, needs `--fixed-fps 60`). Planner 13:10 still sees `Aborted` at quit and the Qingshi banner stuck 3 s -> WU-813. |
| SIM-344 | systems | `Guidance._child_match_pick`: '<Name> is of age and unmarried: arrange a match on the Family screen [F] (N candidates in <region>, gift G stones)', 90-day per-child quiet. Favor refusal -> SIM-347. |
| GFX-519 | world-ui | Frost gather places stand on a grey stone ledge with a frost rim in every season; plate under its art (label_offset y 90); test_frost_ledge_plate. |
| C-572 | content | npc_favor (+2..+6 kind, -2..-4 cold) on the eight qingshi_year_* and seven older Qingshi stories; generic neighbours rewritten to named villagers. Farmer Tian as named folk -> C-576. |
| SIM-342 | systems | `Family.check_child_match`/`child_match_candidates`/`arrange_child_match` (30-stone gift), grandchild births announced with a dated note; the population cap no longer blocks the player's line. Screen -> WU-812; clan alliance and courting exclusion -> SIM-347. |
| GFX-516 | world-ui | Family Home roof snow cap 2 px thicker; the marsh Family Home moved 55 px off the boardwalk. Ridge Spring trees, Aerie cap, market Winter plate/views not rendered -> GFX-522. |
| SIM-315 | systems | The elk goal names where and when the beast roams instead of 'explore here'; the sect contest line names the hall and hides when the walk outlasts the month. Not re-measured -> SIM-343. |
| SIM-339 | systems | The curious sim's armor metric counts armor however it was got; ARMOR_HINT_MIN_STAGE 3 -> 1: first armor day 329 -> 89 (10/10). Planner baseline refresh 07:10 covers it. |
| WU-807 | world-ui | Child rows on the Family screen show their last two dated milestone notes (dim) and a Came of age tag at 16+. Second row's note needs a scroll to shoot -> WU-810. |
| SIM-340 | systems | A yearly letter from each living child in a sect (rank, realm, gains, a family.json `sect_child_letters` line); join day and letter state in world_flags. |
| WU-809 | world-ui | screenshot_first_hour.gd removes the world and waits two frames before quitting; test_greeting_bubble_freed. Planner 07:10 still sees `Aborted` (exit 134) -> WU-810. |
| C-570 | content | Eight once-only Fallen Star Market happenings, two per season, four mortal/Qi Refining and four Foundation+, each with a rumour; test_market_year. |
| C-568 | content | spouse_favor (+2..+5) on seven warm married stories, child_favor on three parent stories (family_first_wooden_sword's qi swapped for child_favor). |
| GFX-520 | world-ui | Qingshi's prop wood muted to browns, hay sack straw-tan at 44 px, 13 props (max 4 a vignette), none within 24 px of an NPC spot (tested). Planner render 07:10: reads quietly. |
| SIM-337 | systems | Cause: the hints sim walked to a far spouse in one travel hop; it now walks the whole route, and the hint names the route days. Seed 3 child by day 878 (was never); 10/10 conceive. |
| SIM-338 | systems | New effects key `npc_favor {npc id: +-20}`, validated in Folk.validate, merged in GameState._folk_favor (dead/unknown skipped); test_npc_favor.gd. |
| WU-808 | world-ui | `--season=` applies after `--day=`; on snow the player's outline is dark brown and the ring deeper gold (outline_color test). HUD contrast on snow, Zhuge Shu plate -> WU-811. |
| GFX-518 | world-ui | Place plates treat tree crowns as blockers; NPC plates keep off ponds unless standing at them (fishers). Misty Forest Autumn renders not done -> GFX-523. |
| SIM-334 | systems | Measurement plus `simulate_bounty.gd --fight-trace`: new days 94-155 come from the family rounds (lend/social 10-43 days a seed) and practice; the bounty hunter's 65% is the Iron-Back Boar's designed odds (27 won / 21 lost); no rule change. |
| GFX-512 | world-ui | Ridge and marsh Winter views rendered (homes clear, snow caps); marsh pools keep their dark rim under the Autumn mist. Ridge roof vs snow, marsh home by the boardwalk -> GFX-516 (3). |
| C-569 | content | Six once-only `married_only` seasonal `marriage_*` happenings, one per region, all four seasons. Favor on them -> C-568. |
| QA-287 | qa | FUZZ_LOG sweep (default, veteran Foundation, demonic Foundation, every region): 26 '+0 qi' notes dropped in Effects.apply. Core profile and card sweep -> QA-316. |
| SIM-336 | systems | `Guidance._child_sect_pick` names a sect for a child of 12+ (own sect first, then nearest by route), the coming-of-age post names it, the hints sim sends the child. Letters from that child -> SIM-340. |
| SIM-330 | systems | Years 4-6: 28-31 new days a year, stage 2.0-2.3 at day 2190, children 9/10 (seed 3 never conceives -> SIM-337), abode 0/10 (2500 stones vs 38-180 held: evidence on SIM-157). |
| GFX-517 | world-ui | `prop` landmark kind (8 TilesetHouse ids, walkable, plate blockers), 19 props in six Qingshi vignettes. Planner render: loud orange, Xiao Ling's plate covered -> GFX-520; other regions -> GFX-521. |
| WU-806 | world-ui | `LabelFade.bubble_rect` takes an untyped bubble; the world drops a freed `_greet_bubble`. Owed renders and world test -> WU-809. |
| SIM-320 | systems | The hints sim defers a reach goal while a lecture or get-to-know line is on the card: worst 1095-day stretch 176 -> 73 days (all seeds <= 73). |
| SIM-333 | systems | The hints sim takes the style goal via the shop and the lecture line first: first style 7/10 -> 10/10, lecture 5/10 -> 10/10 by day 180; `rogue_season.gd --week-trace`. |
| C-571 | content | Eight once-only seasonal `qingshi_year_*` happenings (two per season) for mortals and Qi Refining, each with a rumour. Named-villager favor -> SIM-338, C-572. |
| GFX-515 | world-ui | Azure Peak rendered in all four seasons; Spring scree ground greener (SCREE_SPRING_EXTRA 0.2). Frost Ledge plate/ice leftovers -> GFX-519. |
| SIM-335 | systems | Dated child_notes ({day, text}), the exact birthday day inside long steps, a journal 'Family' section. Family screen -> WU-807. |
| WU-805 | world-ui | Family screen child rows: Assign/Change training, Teach (8+) with known techniques, 'Not yet cultivating'; family_shot_setup gains a 9-year-old. family.png not rendered -> WU-806. |
| SIM-332 | systems | Sim policy: the cheap-cure hook skips an unaffordable physician (azure contest champion 0/3 -> 2/3); courting at most once per 28 days (rogue first report 4/10 -> 10/10). Rogue seeds 7/8/10, bounty win rate -> SIM-333. |
| GFX-514 | world-ui | `World.tree_crown_rects` join the NPC/beast plate blockers (Misty Forest). Autumn views, Family Home place plate on crowns, Ye Zixuan plate over the pond -> GFX-518. |
| C-567 | content | Eight once-only seasonal Foundation happenings at Azure Peak (two per season), each with a rumour, no fights. |
| SIM-327 | systems | The Foundation abode goal names the abode, place, distance and price; the hints sim walks there and claims it; `--breakdown` prints claim day, seclusion days, saving weeks. 2190-day acceptance -> SIM-330. |
| WU-804 | world-ui | `LabelFade.building_rect` and `World.house_art_rects` join the NPC plate blockers in all six regions. Elder Mo/Hunter Ma/Jetty renders -> WU-806. |
| GFX-513 | world-ui | The player's pack sprite gets the pale silhouette outline and a stronger gold ground ring (hud_arrival.png). Winter render (--day overrides --season) and the Zhuge Shu plate -> WU-808. |
| SIM-331 | systems | A family message the day a living child turns 6, 8 or 16 (family.json `coming_of_age`), stamped once per child/age; notes kept in world_flags child_notes. Journal lines -> SIM-335; coming of age -> SIM-336. |
| SIM-329 | systems | `spouse_favor`/`child_favor` encounter effects (main living spouse, youngest living child), validated; fresh_explore_hint takes folk_ok. Content -> C-568. |
| GFX-510 | world-ui | Cloud-Sea Aerie is generated art: a taller crag on a ledge with a nest and prayer flags, Winter snow cap. Spring ridge misfits -> GFX-516. |
| GFX-508 | world-ui | The Family Home and abodes are built with the Winter flag, so roofs wear snow from day one. Forest plates on tree crowns -> GFX-514; market leftovers -> GFX-516. |
| C-566 | content | Six once-only `parent_only` happenings, one per region, none a fight. No favor effect key for a spouse/child -> SIM-329. |
| GFX-511 | world-ui | Qingshi rendered in all four seasons (20 views): Old Quarry Tailings and Blossom Crack plates moved under their art. NPC plates on house art, Jetty plate -> WU-804. |
| SIM-326 | systems | A spouse letter after 90+ days away (data/family.json `spouse_letter`, 180-day cooldown, no penalty) with "Travel home"; +3 favor on arriving within 30 days. |
| GFX-509 | world-ui | On fog days a FogWater layer redraws the marsh pools' dark rim and fill over the fog; green scum flecks on ponds. Autumn mist bands -> GFX-512. |
| SIM-325 | systems | `Guidance.child_training_hint` names a child at cultivation age without an assignment, or a technique to teach at 8+; 30-day quiet. Staged-children sim check -> QA-315. |
| SIM-324 | systems | Exploration's counters/outlook/site lists take an optional `folk_ok`; widowed players are not counted family stories. fresh_explore_hint -> SIM-329. |
| WU-803 | world-ui | Deed givers join the plate declutter; market stall art blocks plates; plates slide sideways when no lift clears. Owed renders -> QA-315. |
| C-565 | content | Eight once-only seasonal happenings at Misty Forest and Herb Valley (two per season), none a fight, each with a rumour. |
| SIM-323 | systems | The "Cultivate with" line adds "you could also try for a child"; the sim tries every 60 days: child by day 1095 in 9/10 (was 0/10). Seed 9 dual days 1230 -> 480 -> SIM-320. |
| C-563 | content | Six once-only `rogue_only` Foundation happenings at Qingshi, Misty Forest and the ridge, five without a fight. |
| GFX-506 | world-ui | Family Home one step bigger in all six regions (Azure's moved off the Cloud Hall); thicker Winter snow on the cave mouth. Ridge/marsh Winter not rendered -> GFX-512. |
| GFX-507 | world-ui | Fallen Star's Clinic (gourd sign, drying herbs, mortar) and Artisan Quarter workshop (crates, logs, workbench) read apart. |
| SIM-321 | systems | `quiet_stretches --years` (years 4-6): median 14-15 new days a year, realm 2.0-2.2 at day 2190. Abode goal unactionable -> SIM-327; seed 3's stretches -> SIM-320; pacing -> DESIGN SIM-277. |
| WU-802 | world-ui | The world feeds on-screen name plate rects to BeastArrow, whose label slides off them; boar_hide_jerkin icon dark brown. Not rendered -> WU-803. |
| SIM-322 | systems | The Get-to-know line sits right below make-a-friend before a first Friend and names the quickest step once favor has not moved for 30 days (`court_watch`). Family-trace owed -> SIM-323. |
| SIM-319 | systems | Already met on main: 0 of 369 sect stipends skipped over 10 seeds x 1095 days (baseline's 50 predates SIM-308/312). `--skip-trace` added. Stale baseline line -> QA-314. |
| C-564 | content | `married_only`/`parent_only` encounter fields and 8 once-only family happenings. Reviewer: Folk.available now needs a living spouse/child; counts still count them -> SIM-324. |
| GFX-504 | world-ui | Ridge: Anvil scorch and split flagstones, a weapons-and-banner field at the Fallen Immortal's Battlefield, Sundered Peak/Thunder Tarn plates on their art, stone-grey Aerie. Spring + bigger crag -> GFX-510. |
| GFX-505 | world-ui | Marsh pools dark murky green (ice in Winter), seeded damp patches and reed beds, the slender willow tinted dull. Autumn fog washes them out -> GFX-509. |
| SIM-318 | systems | Cause in the sim (spouse line third on the card; generated spouses not found); sim takes the Cultivate-with line monthly: dual days > 0 in 8/10. Seeds 3/8 never conceive -> SIM-323. |
| WU-801 | world-ui | Copyist Ye moved off the stall art; a place plate under a HUD panel hides. Planner Winter view_bl 07:10: Ye's plate still on the red stall -> WU-803. |
| QA-295 | qa | Comment only: the default first-hour policy is deliberately a meditation-only floor; curious/hints players follow fights and bounties. |
| GFX-503 | world-ui | The Family Home: a 46x32 house one size up from the cottages, chimney, lantern, washing line, fenced yard, Winter snow cap. Still small beside the sect hall; ridge/Azure not re-rendered -> GFX-506. |
| C-559 | content | `regions` on 22 more happenings that name Qingshi, Misty Forest or Fallen Star, and three Ridge ones; a few rewritten generically to stay open. |
| SIM-317 | systems | `--months` reach lists rumour leads (inheritance/secret-realm rumours within 3 route days) and great beasts not yet slain; every seed sees 1-2 leads in months 27-31. |
| WU-800 | world-ui | Armour icons use the pack's robes and cuirasses instead of the lumpy Armor*.png pads; `screenshot_item_icons.gd --kind=<slot>`. Two orange-brown jerkins -> WU-802. |
| SIM-316 | systems | Seed 6 is a legit outlier (8 weeks of sect missions, 29 fight days, Foundation day 731), no loop or exploit; `--trace=<seed> --week-trace` documented. |
| GFX-502 | world-ui | Cloud-Sea Cliff a rock ledge with a sitting stone and mist; abodes take `look` (Cloud-Piercing Grotto a cave mouth); Frost Ledge plate on the ice. Thin Winter cap on the cave -> GFX-506. |
| GFX-498 | world-ui | Misty Forest dead trees use the pack's bare tree; willows are the tall slender pack tree tinted per region; Qingshi bamboo frosted in Winter. Marsh willow still round -> GFX-505. |
| SIM-314 | systems | `Guidance.dual_cultivation_hint` ("Cultivate with <spouse> at <spot>: +N% qi") replaces a top meditation line; sim acts on it; `--family-trace` counts dual days. Planner run: 0 dual days in 9/10 -> SIM-318. |
| SIM-313 | systems | "Get to know X: favor F, courting opens at 20" names a candidate; proposal text fixed; married 5-6/10 -> 10/10 by day ~485. Rate limit not added -> SIM-322. |
| SIM-312 | systems | `Guidance.contest_wait_mission_hint`: a member waiting on a contest or realm gate is named a mission toward a treasury item when none was taken in 14 days. Acceptance run -> QA-314. |
| C-562 | content | Eight once-only Foundation happenings, four at the marsh and four at the market, six without a fight, each with a rumour; test_sect_foundation_stories. |
| GFX-497 | world-ui | Thunder-Scorched Anvil draws as a forge (workshops take `look: forge`); Cloud-Sea Aerie a crag spire; two pine clumps in the empty south-west. Scorch, battlefield, plates, spire tint -> GFX-504. |
| GFX-496 | world-ui | Azure Peak: Crystal Vein moved off the cliff wall with a label_offset. Cloud-Sea Cliff, Winter grotto, Frost Ledge plate -> GFX-502. |
| SIM-307 | systems | `--family-trace`: married 0/10 -> 6/10 (days 172-476) once Guidance names who to court/propose to (2nd on the card). Seeds 3/5/7/9 never reach favor 20 -> SIM-313; dual cultivation never hinted -> SIM-314. |
| GFX-501 | world-ui | Marsh boardwalk planks vary by a position hash (shorter, shade, dark and snapped boards). Bog Pond Shore plate already clear. |
| SIM-311 | systems | `--months` prints a monthly reach line: seeds 7/9 have 52-66 unmet happenings, 15-16 missions, 8-10 letters in reach, so quiet months are not for lack of sources. |
| SIM-309 | systems | The free "Meditate beside <friend>" line replaces a top meditation line or ranks 2nd. Re-run without the sim-only sit-first -> QA-314. |
| GFX-499 | world-ui | Rented Cultivation Room is a tiled-roof house; place plates stay within 40 px of their building; NPC plates nudged off stalls. Copyist Ye still grazes a stall in Winter -> WU-801. |
| C-560 | content | Eight once-only Foundation happenings at Azure Peak (azure_foundation_*), five without a fight, with rumours. Baseline -> QA-314; other sects -> C-562. |
| C-547 | content | Minor spirit gathering array 3 -> 2 days: Array Master gathered 0.72 -> 1.57 stones/day. Own baseline sections refreshed. |
| SIM-310 | systems | The hints sim takes a cheap cure on the card at once (seed 7 heals in ~4 days, was 55+); `--months` per-week injury row. Guidance was right. |
| GFX-500 | world-ui | Landmark `house_variant` (orange/sand/red tile): Qingshi's four houses show three looks. Family Home look + Winter render -> GFX-503. |
| SIM-308 | systems | `--mission-trace`; duty_hint names a mission that "pays part of" the duty. Seed 6 months 27-31: 0 -> 19 mission days. Rank-0 contest waiters (seeds 7/9) -> SIM-312. |
| QA-313 | qa | Baseline refreshed after SIM-305 (Foundation-year <50%: 120-258 -> 6-19 of ~840; Core year 69 -> 0). first_gear 9/10. |
| SIM-304 | systems | Rank goal ends ", opens at <realm>"; checklist "Cultivate to <realm> (~N days)" (reviewer: days to the realm gate). Breakdown re-run -> QA-314. |
| GFX-493 | world-ui | Fallen Star Market's Heavenforge Smithy draws as a forge (was a copy of the Pill Pavilion). Waterfall Cave is an abode, read fine. Room look, Bounty Board plate, Copyist Ye's plate -> GFX-499. |
| SIM-302 | systems | Cause: the hints sim's goal week took 'Grow closer: tea' over 'Meditate beside'; sim takes the sit first. sworn_friend 4/10 -> 8/10, close 8/10. Card ranking -> SIM-309. |
| WU-799 | world-ui | `LabelFade.nudge_clear`: NPC name plates lift (then lower) off place plates and door rects, up to 40 px. Planner shot 13:10: Qingshi doors clear; market stall -> GFX-499. |
| SIM-303 | systems | `log_noise --category/--top`: 615 danger lines were 10 seeds x 12 months; 2.9 a player-month, under the aim. No rule change. Per-month averages in the baseline -> QA-313. |
| SIM-306 | systems | Encounters get optional `regions` (`Exploration.encounter_fits_region` inside eligible_encounters); 151 place-prefixed happenings tagged. Text-named ones -> C-559; baseline -> QA-313. |
| QA-312 | qa | Baseline refreshed after SIM-298/299/300: first_gear 10/10, Foundation-year tables explained (taken before SIM-305 -> QA-313). |
| GFX-495 | world-ui | `map.decor.tree_clumps` + `map.decor.pens` (one placer, `Scenery.clump_trees`); Qingshi bamboo grove and hen pen. Winter bamboo -> GFX-498. |
| SIM-305 | systems | Foundation-year fights by source; `Exploration.enemy_in_reach` skips forced same-realm foes > stage + 1 from Foundation on. Default fights < 50%: 34% -> 1%. Baseline -> QA-313. |
| WU-798 | world-ui | The last 49 items get pack icons with family tints; `--fallback` lists 0. Armour reads as lumps -> WU-800. |
| C-558 | content | 18 rumours point at the Azure, ridge and marsh seasonal happenings, quiet once met; test_seasonal_rumors. |
| GFX-494 | world-ui | screenshot_regions skips non-region ids (Cloud-Piercing Grotto is an abode); marsh views read well. Polish -> GFX-501. |
| C-557 | content | Six once-only seasonal happenings in the Pavilion's voice at Fallen Star Market (only city region, so no regions tag needed). |
| SIM-301 | systems | `quiet_stretches --months=A-B`. Months 27-31: seeds 1/6/7/9 meditate 109-135 of ~150 days; no mission/duty line, injury line ignored -> SIM-308, SIM-310, C-560, SIM-311. |
| GFX-492 | world-ui | Misty Forest at player zoom: three-tier pack firs, moss and leaf-litter patches, the jetty stops at mid-pond (the stream already bends). Planner Winter shot 07:10 fine; dead/willow sprites -> GFX-498. |
| SIM-295 | systems | Hints sim acts on the artifact-recharge and season-task lines (x27, x8, x6, x5 -> 0; idle weeks 3 -> 0). Realm-gated rank lines -> SIM-304. |
| GFX-490 | world-ui | Village Smithy draws as a forge (`look: forge`: anvil, furnace glow, smoke); a tall side-on gate draws as a paifang. South-east still empty (landmark cap) -> GFX-495. |
| C-556 | content | Six once-only marsh seasonal happenings (Drowned Battlefield, Black Reed Shallows); test_marsh_season_places. Region-only filter -> SIM-306; rumours -> C-558. |
| GFX-491 | world-ui | `map.high.plateau_clumps` (seeded pines clear of places/roads/NPC spots); three Azure clumps, snowy in Winter; darker Winter court flags on the ridge. |
| SIM-300 | systems | `letter_visit_day_<id>`: the home-call hint names an invite only within `letters.visit_days` (60); legacy flags still pay. Breakdown check -> QA-312. |
| SIM-299 | systems | `Items.equip_if_empty`: welcome and bought weapons/armour are worn into an empty slot. first_gear + baseline -> QA-312. |
| SIM-298 | systems | Load rule: foe stage <= min_stage + 1 within the mission's realm; five missions to min_stage 1; a stage-0 mission per sect. All Foundation-year fights <50%: 38% -> 33% -> SIM-305. |
| QA-309 | qa | Baseline refreshed after SIM-288/SIM-292 (hints-player and Foundation-year sections explained). first_gear not pasted -> QA-312. |
| C-554 | content | Six once-only ridge seasonal happenings; every ridge place has >= 1 per season. Shared tags also roll them at Azure -> SIM-306. |
| WU-795 | world-ui | test_hud_clear_places reads the live key bar width instead of a constant. |
| WU-797 | world-ui | `screenshot_regions.gd --views`: five in-game-camera shots per region at real zoom with the HUD. Planner used it 01:10 -> GFX-490, GFX-492..494. |
| SIM-297 | systems | No close friend: the hints sim acted once a week and never lent; `FirstHour.friend_extras` (`--friend-trace`): close_friend 6/10 -> 8/10, first_lesson 6 -> 8. Sworn friend 5/10 -> SIM-302; baseline -> QA-309. |
| GFX-489 | world-ui | Thunder-Struck Terraces paved with gappy flags, scorch marks and a split stone; `map.high.cliff_bands` cliff faces. Court at player zoom + pale winter flags -> GFX-491. |
| QA-294 | qa | Gamepad audit: contest, season and trial (lost) cards pass. Digest + trial open() -> QA-310. |
| SIM-293 | systems | Months 9-12 new days 2,3,4,3 (median 3): target already met, no Guidance change; `--late-year` flag. In-reach sources -> SIM-301. |
| SIM-294 | systems | Load-time rule: a mission's max_realm fits its enemy; fox patrol and war calls cap at QR; Foundation war calls added; the Foundation-year sim skips Dangerous missions. Stage-0 tier -> SIM-298. |
| GFX-488 | world-ui | Beast Ridge den, trampled earth and bones; Azure rocks from 4 pack kinds; scree on terraces. Plateau pine clumps -> GFX-491. |
| WU-796 | world-ui | Explore plates: accent while stories remain, dim when none, '(resting)' while rested. Shots -> QA-310. |
| SIM-296 | systems | `--trace-spar`: a training spar never moves the contest odds; the spar line shows once a month per partner (86 -> 43 spars a year). Baseline -> QA-309. |
| WU-791 | world-ui | 174 manuals/scrolls/pills/herbs/fish get family-tinted icons (`tint_family`); 223 -> 49 on shared kind icons. Last 49 -> WU-798. |
| C-555 | content | Sect welcome bundles hold a weapon (Azure practice sword, Lotus fang knife, Pavilion Ledger Skinning Knife after the reviewer). first_gear -> QA-309; equip into an empty slot -> SIM-299. |
| GFX-486 | world-ui | Woodcutter Wen's stumps use the pack's brown stump; wood tint on logs; snow caps in Winter. |
| SIM-291 | systems | Hints sim takes `Guidance.best_mission` on the stipend/chore duty lines (x6 gone); medians unchanged, no refresh. Last five unactionable rows -> SIM-295. |
| SIM-290 | systems | Both fixes were already in Guidance (SIM-274 ranking, SIM-276 batches); tests added. |
| WU-794 | world-ui | Journal `row_kind` by whole word; map day chips search up to 84 px off crowded roads (7d chip off the ridge plate). Planner shot 19:10 fine. |
| C-553 | content | Every Azure place already rolled >= 8 a season; added 6 once-only seasonal happenings (Beast Ridge autumn/winter x4, Ancient Cave spring/summer x2) and a per-season test. C-554 rewritten the same way. |
| SIM-289 | systems | `quiet_stretches --trace-explore`: Beast Ridge 344 new / 28 dry in 3 years (92% new); the line is honest, no change. |
| GFX-487 | world-ui | Azure upper third: cloud-sea fade thinned (`map.high.cloud_sea`), pines on the plateau, court crags, Beast Ridge its own stacked rocks. Planner shot 19:10: still copied rocks, no den -> GFX-488. |
| SIM-288 | systems | Pedlar Feng sells the Iron Sword; `starter_gear_hint` serves sect members (<= 0.75 x stones, <= 80). first_gear 3 -> 5/10 (asked 7) -> C-555; baseline not refreshed -> QA-309. |
| SIM-292 | systems | All 386 stag fights came from the drive_off_fog_antler_stag mission; its max_realm -> qi_refining (>95% fights 690 -> 316). Three more QR-foe missions reach Foundation -> SIM-294; baseline -> QA-309. |
| WU-793 | world-ui | Season rows get their kind (from SeasonTasks.list); All sources block stays closed. Planner shots 19:10 read right. |
| WU-789 | world-ui | `HUD.covered_places` + test_hud_clear_places; six top-right places moved clear of Next steps. Live panel rects -> WU-795. |
| QA-297 | qa | screenshot_regions posts each region's own arrival line; staged family fits a 40-year-old. first_hour --region path -> WU-797. |
| GFX-485 | world-ui | `map.high.court_crags`; ridge rocks halved, more ledges and pines. Planner shot 19:10: court still flat, no height -> GFX-489. |
| SIM-287 | systems | Hints sim acts on the Qingshi invite, 'Learn X at Y' and 'Travel to R: safe' lines. Game fix: a named villager's letter invitation is now paid on start_dialogue (it could never be redeemed). Last unactionable rows -> SIM-291. |
| C-546 | content | Ten rumors point at the Core happenings (one per C-544 encounter), quiet once met. |
| WU-792 | world-ui | Explore card says 'Quiet here for now: come back in about N days' while a place rests (`Exploration.dry_days_left/resting_line`); --explore-resting shot opened. |
| SIM-284 | systems | Hint/goal '(Nd)' uses `Exploration.travel_days` (flying speed); a goal-text recursion fixed; baseline refreshed. |
| SIM-286 | systems | Measurement (--gear-probe): 7/10 hints players live at Azure Peak from day ~27, out of the 2-day gear radius from Qingshi's smithy; Pedlar Feng's armour misses the 0.6 budget share. Planner default: the pedlar sells a sword -> SIM-288. |
| SIM-285 | systems | Foundation goal names a teacher (`_next_teacher_pick`) before the shop manual. |
| WU-790 | world-ui | Journal season rows by kind icon; crafting one clipped line per source. Planner shots 13:10: all three season rows wear the same hourglass and the long source block still shows -> WU-793. |
| C-552 | content | Eight autumn/winter happenings at Herb Valley, Back Alleys, Ancient Cave and Fallen Immortal's Battlefield. |
| C-551 | content | Twelve rumors point at the craft happenings. |
| GFX-484 | world-ui | Woodcutter Wen's Clearing: trodden earth, stumps, log piles, chopping block; map marsh reeds x2 over the fog. Planner shot 13:10: reeds read; stumps look like orange pumpkins, no winter cap -> GFX-486. |
| SIM-279 | systems | The hints sim takes Sage Wen's "Would you show me?" lesson: a ridge start learns a first technique 10/10 (day 10). Sim only. |
| SIM-281 | systems | Explore places rest 30 days after 3 dry explores (`Exploration.note_explore/is_dry`); the hint skips them, all-dry says the rest wait for a season or stage. Card note -> WU-792; numbers -> QA-307. |
| C-545 | content | Ten rumors point at Foundation happenings (Azure x5, ridge x2, marsh x2...), quiet once met. C-543/C-550 craft rumors -> C-551. |
| WU-786 | world-ui | Journal Today rows get 14 px pack icons by kind (`JournalScreen.row_kind/row_icon`). Planner shot 07:10: season-task rows still square bullets -> WU-790. |
| WU-788 | world-ui | Disabled buttons: darkened plank, 45% text, same size; reason in the tooltip. Shots -> QA-308. |
| SIM-282 | systems | No code: the four unactionable lines are gone on current main. New top rows: the Qingshi invite line x21 -> SIM-287; sect duty x8 (SECT-030). |
| WU-787 | world-ui | Azure stream banks and flow dashes hidden under terraces and cloud bands (`Scenery.stream_hidden`). Planner shot 07:10 fine. |
| SIM-283 | systems | `Guidance.main_method_hint`: set a faster known method as main, or learn the sect/shop method; hints policy sets it. Numbers -> QA-307. |
| SIM-278 | systems | `Guidance.realm_unlock_goal`: a second goal line (a fitting manual a visited merchant sells, else a region now safe) when the realm is a year+ away. Teacher branch -> SIM-285; sim handlers -> SIM-287. |
| QA-305 | qa | deck_spar_report passes the real elder; spar and combat report shots read right. |
| WU-785 | world-ui | Explore card story line is its own note: accent for many/a few/one, dim for none left, tooltip. None-left shot -> QA-308. |
| WU-783 | world-ui | 71 more items get their own pack icon; `screenshot_item_icons.gd` contact sheet. ~220 still share kind icons -> WU-791. |
| WU-784 | world-ui | Crafting: All sources pinned under scrolling details; source hints one line + tooltip. Planner shot 07:10: sources still wrap and repeat -> WU-790. |
| SIM-277 | systems | `quiet_stretches --trace-qi`: Foundation stage 1 needs 20000 qi at ~5 qi/day (~11 years a stage); meditating every day adds ~30%; 9/10 seeds hold no main method. Cause is a number -> DESIGN.md question (SIM-277); main-method hint -> SIM-283. |
| C-549 | content | Ten Foundation happenings at the sect mountains and the marsh (Beast Ridge x4, Ancient Cave x2, Sundered Peak Trail x2, marsh x2), each with a costing choice. Rumors -> C-545. |
| SIM-274 | systems | Fresh-explore hint ranks places (a held craft's unmet happening first); 'Far stories: <Region>'s <Place> (Nd)' up to 8 route days when nothing near is left. quiet_stretches/balance not run -> QA-307. |
| QA-304 | qa | Baseline refreshed after the market-line, gathering, craft-card and fresh-explore rounds; market line 1.47 -> 0.83/month, nothing over 1/month. |
| SIM-276 | systems | `Guidance.craft_batches` (0..3 from pack + local shops); the craft card says 'Refine <n>' and skips at 0. |
| WU-782 | world-ui | Map roads draw under vignettes/plates; gated roads thin faint dashes with a padlock; chips avoid other roads. map_sect shot -> QA-306. |
| WU-781 | world-ui | Azure terraces are the region ground lightened, slope bands and tufts (`Scenery.terrace_decor`); Pedlar Feng moved. Winter shot -> QA-302. Planner shot 01:10: stream banks straight -> WU-787. |
| SIM-275 | systems | `tests/sim/rush_mountain.gd`: a ridge start reaches Foundation in 8/10 seeds (day 251) vs Qingshi 3/10 (day 349); Azure no gain. Open design question added; density cap -> SIM-280 (blocked); ridge start learns no technique -> SIM-279. |
| C-550 | content | Chipped-sword happening needs blacksmith rank 0 (reward a step down); three new Azure craft happenings (doctor, alchemist, talisman). |
| SIM-273 | systems | `Exploration.roll_tags/unmet_at_place/best_explore_place`: hint, explore card and sim count each place's real roll tags. quiet_stretches/balance not run -> QA-307. |
| QA-303 | qa | Plurals go through `Items.item_plural` / new `Combat.enemy_plural` (enemies.json optional `plural`); guard test_plurals.gd. |
| GFX-483 | world-ui | Corpse-Lily Bog lilies a pale recolour with a highlight glow; marsh map vignette gets reeds. Reeds small under the fog -> GFX-484. |
| WU-778 | world-ui | Map region plates one line (22 px), unexplored '? Name' at 60% alpha; day chips avoid vignettes. map_sect shot -> QA-306; 7d chip on a crossing -> WU-782. |
| WU-774 | world-ui | Explore card line 'New stories here: many / a few / one / none left for your realm' (`Exploration.new_stories_line`). Dim + tooltip -> WU-785. |
| SIM-264 | systems | `Guidance.paying_craft_hint` 'Refine 3 <item> at <workshop> (sells ~N, ingredients ~M)' for a >= 1.3x margin recipe; hints policy crafts. Reviewer: verb per profession. Batch check -> SIM-276. |
| SIM-272 | systems | Fresh-explore line inserted before the first pastime line (on the HUD card), runs through Core. |
| SIM-271 | systems | Hints policy resolves the fresh-explore choice card (met_ flags set); mid-QR met 0-2 of 20 per seed; `--trace-encounters`. |
| WU-775 | world-ui | Pill Pavilion, Clinic, Family Home plates on their own buildings (Hua, Qian moved). Winter shot -> QA-306. |
| WU-779 | world-ui | Creation: even 2 px portrait frame, attribute hint column gone, walk-sprite preview under the portrait. |
| SIM-270 | systems | `has_in_region_step` takes the `hints()` memo; no behaviour change. Unused memo entries -> SIM-276. |
| WU-780 | world-ui | Pedlar Kong's stall and Lan Zhiyuan moved off plates; Sundered Peak Trail / Shimmering Rift plates under their art. |
| C-548 | content | In-season stag/python/ape/goat give venison, python meat, ape meat, goat meat first; goat_pine_stew meal. |
| SIM-266 | systems | 0 craft choices taken in 10 seeds x alchemist/blacksmith/doctor: the player explores where craft happenings aren't. `--profession`, `--craft`. -> SIM-274, C-550. |
| SIM-265 | systems | Years 2-3: median ~4 new days/month, longest stretch 161 d; 65 of 84 stage>=1 encounters never met. -> SIM-273 (place-tag bug), SIM-274, SIM-277, SIM-278, C-549. |
| WU-777 | world-ui | Marsh: Sunken Palace Gate art drawn centred under its plate; Scroll Seller Ji's stall moved east off the Drowned Battlefield plate. Planner shot 13:10 fine. |
| C-544 | content | Ten Core Formation happenings, one per region (+ Qingshi homecoming). Rumors -> C-546; card pointer -> SIM-272. |
| SIM-269 | systems | Hints sim counts gathering/outing notices as info and attends the open year-end gathering; those rows gone. Baseline not refreshed -> QA-304. |
| SIM-262 | systems | Crafting pays when gathered (alchemist 1.46/day vs odd jobs 0.71), loses when bought; crafter start ~585 stones by d365. Array Master below odd jobs -> C-547. |
| GFX-482 | world-ui | An NPC foe with no sheet wears the robed-cultivator sheet; generated person figures capped at PERSON_DRAW_H x1.15. Shot with the real elder -> QA-305. |
| WU-776 | world-ui | Kneel = top 72% of the art rows on the feet line with a knee bar; reviewer cached the texture scan. Planner shot 13:10 fine. |
| SIM-260 | systems | 'Die before Core' quiet under 120 days of pace history or a standstill; the meditation-years goal no longer retired by the policy. Baseline refreshed. |
| SIM-268 | systems | Market-day log line only when the pack holds something the stall buys, or on its first open day of the month. Log-noise paste -> QA-304. |
| C-543 | content | Eight Foundation happenings with a rank-2 profession choice (azure x2, ridge x2, marsh x2, market, forest). Rumors -> C-545. |
| SIM-263 | systems | `Exploration.unmet_happenings` + `Guidance.fresh_explore_hint` (4th hint); hints policy explores on it; months 5-12 new days 2 -> 3. Card slot -> SIM-272; counter 0 -> SIM-271. |
| WU-773 | world-ui | A person beaten in a non-lethal fight kneels (70% height, leaned back, 70% dim); beasts and deaths lie. Reads as a blob in the planner shot -> WU-776. |
| QA-301 | qa | Pill test asserts the odds delta directly; azure cliff resolve test checks text and flag per choice; crowd test frees its nodes. Salts a/b/c green. |
| SIM-254 | systems | Baseline refreshed after the rank-goal/treasury/log round. Hints Foundation median 462, 10/10. Market-day log line now top repeated -> SIM-268; gathering/outing unactionable -> SIM-269. |
| GFX-481 | world-ui | Azure Peak: high northern terrace with stairs, mid terrace under the Hermit Forge, lip pines. Planner shot 07:10 fine. |
| WU-772 | world-ui | Inventory, family, mission name column, sheet gear wrap via `fit_row_name`; map buttons unclipped; `test_no_cut_names.gd`. |
| C-541 | content | 12 rumors, each pointing at a mid-QR or craft happening and quiet once it is met. |
| GFX-480 | world-ui | Marsh: Sunken Palace Gate pond and lintel, Drowned Battlefield spears and banner, Corpse-Lily Bog lilies. Plates -> WU-777, lily colour -> GFX-483. |
| SIM-267 | systems | `_market_seen` and `lying_pad()` removed; founding checklist in `Clans.found_requirement_rows`. Item 4 -> SIM-270. |
| QA-300 | qa | Giants win/lie inside the stage at --realm=7; rival_contest shot saved; sheet sect row right. 'Unknown to:' unchecked -> QA-302. |
| GFX-479 | world-ui | World map regions are pack-sprite vignettes; unexplored ones fogged with '?'. Plates cover them -> WU-778. |
| GFX-478 | world-ui | Cliff scene tiles a flat strata slice (`cliff_wall`) for a sheer face. |
| C-542 | content | Eight craft happenings (alchemist x2, blacksmith x2, doctor x2, talisman, array) with a plain choice each; min_stage 2-3. Rumors -> C-541. |
| SIM-256 | systems | `quiet_stretches --mid-qr`: 9/10 hints seeds met none of the 20 new mid-QR happenings; months 5-12 still ~2 new days. Cause: nothing sends the player exploring -> SIM-263. |
| WU-771 | world-ui | `UIStyle.fit_row_name` wraps long names (Techniques, shop). Other lists, sheet gear, map buttons -> WU-772. |
| SIM-261 | systems | Treasury teaser on the card only once the member holds >= half its cost; journal keeps it. |
| WU-769 | world-ui | `_fade_overlapping_plates`: no plate over a plate or place name under salts a-e and default. |
| WU-770 | world-ui | Mission rows: name / odds / pay columns; `UIStyle.check_mark` ticks in crafting and the clan checklist. Planner shot 01:10 fine. |
| SIM-259 | systems | Art-lag line ends 'Practise it on the Techniques screen'; the hints policy practises it; Stone Skin and contest rows gone. Baseline -> SIM-254. |
| C-540 | content | Ten mid-QR happenings for Azure Peak (4), the marsh, the market and the ridge. |
| WU-768 | world-ui | Night Market Stall plate under its own stall, Envoy Hall plate over its hall (footprint test). |
| WU-767 | world-ui | Rank-1 tier-mission goal drops ' at the <Hall> mission board' before cutting, fits 2 rows (test). |
| SIM-253 | systems | Hints player rests through an injury whose clinic it can't pay (reads `Guidance.heal_source`); injury rows 17 -> 5. Stone Skin row 28 -> 53 -> SIM-259. |
| WU-765 | world-ui | Crafting: 36 px ItemRow slots, one icon row per ingredient (have/short), reason above Refine. Planner shot 19:10 fine. Tick glyphs -> WU-770. |
| C-539 | content | Ten mid-QR (min_stage 3-7) encounters for Qingshi, Misty Forest and the road; 9 choice events. Rumors -> C-541. |
| SIM-258 | systems | Hints policy works the compact 'Season (Qingshi): ...' line (data was fine); Ice Perch row gone. |
| WU-766 | world-ui | No villager plate across another person's body (cheapest off-body spot, else fade). Salt a plate-over-plate (Fisher Pei x Zhao Tianyu) -> WU-769. |
| WU-764 | world-ui | Beaten beasts tip onto their side, dimmed to 55%; tag/rect follow the rotated bounds. Planner shot 19:10 fine. |
| SIM-255 | systems | Hints policy gathers/buys for a tier delivery (`_gather_for_tier_delivery`); no measurable change. Patient vs default ~equal (591 vs 594). |
| QA-298 | qa | Item 4 only: the eight azure_cliffs encounters roll and resolve (test). Items 1-3 (giant shots, sheet, rival_contest) -> QA-300. |
| SIM-257 | systems | Lifespan warning and remedy use the faster of nominal and recent pace (one rule with the sheet). Row still x19 in SIM-253's run -> SIM-260. |
| SIM-252 | systems | Dawn log posts 'Market day today at X.' only on the day, in the stall's region, when you can trade; Today card keeps every reminder. Log-noise paste -> SIM-254. |
| WU-761 | world-ui | `cliff` encounter scene (crags, rock face, lit ledge, cloud band) on three Azure cliff encounters. Sheer-face tile -> GFX-478. |
| C-357 | content | `scene` set on the last 97 encounters (none left unset). Owed encounter renders -> QA-299. |
| WU-763 | world-ui | Sheet's Next steps: Goal line first, 'Today in <region>' dropped past QR1, 4 rows. Planner shot 13:10 fine. |
| SIM-251 | systems | `Guidance.far_season_call_ok` gates the far 'Season task for Qingshi' bullet like SIM-244's home call. |
| WU-759 | world-ui | Village Outskirts moved off Merchant Sun's stall; Pill Pavilion and Envoy Hall plates moved. Envoy/Night Market plates on the wrong building -> WU-768. |
| QA-296 | qa | Two salt-dependent tests fixed (fishing doubling, karma repay). test_plate_overlaps fails under salts a/b/c -> WU-766. |
| WU-762 | world-ui | Clan screen: DONE/NEED founding checklist with the gap, focusable clan cards with attitude badge, relations in a detail pane. Tick glyphs -> WU-765. |
| SIM-249 | systems | `Guidance.rank_tier_mission_note`: the rank goal names the best tier mission and its gap. Sim gathering -> SIM-255; rank-1 HUD shot -> WU-767. |
| SIM-250 | systems | Patience line quotes the treasury pill in contribution for sect members (rank-gated variant below min_rank). Re-measure -> SIM-255. |
| C-522 | content | `strike_verbs` for 22 Core-to-Nascent foes. |
| C-538 | content | A doable Inner Disciple mission per sect: patrol_cloud_sea_foxes, marsh_cress_tithe, appraisal_paper_stock (test_inner_missions.gd). |
| SIM-247 | systems | Baseline refreshed; only combat sections moved (attributed to SIM-248/244 by inference). Hints Foundation median 690, 10/10. 'die before Core' x29 -> SIM-257. |
| GFX-474 | world-ui | Myriad Peaks Ridge: two terraces (Thunder-Struck Terraces on top, Patriarch's Last Seat on the middle ledge), stair gaps, winter snow lip. |
| QA-293 | qa | `simulate_long_save.gd`: 36 months, seeds 1-3, save/load every 6 months: `sect.lecture_gift_taken` and `sect.trial_losses` were dropped by from_dict (fixed, tested). HUD Today-row compare not done. |
| GFX-477 | world-ui | Generated beasts clamped to the stage headroom (`DuelStage.clamp_to_headroom`). Owed shots -> QA-298. |
| SIM-248 | systems | Seed 4's 500 chores days: the rank goal's tier mission never counted rank-0 missions; the sim now answers it only with a doable tier mission. Hints player reaches Foundation 10/10. Card naming the mission's needs -> SIM-249. |
| SIM-245 | systems | `Injuries.likeliest(data, c, source)` replaces three copies of the heaviest-injury loop. |
| C-536 | content | 8 `azure_cliffs` encounters (5 Qi Refining, 3 Foundation). 'cliff' scene missing -> WU-761. |
| GFX-476 | world-ui | No loose stair pieces in terrace regions; brighter plateau top and lip. Shots opened. |
| WU-758 | world-ui | Stall plates rank first in the spread: Night Market and Ji plates under their counters. Outskirts, Pill Pavilion, Envoy Hall -> WU-759. |
| SIM-244 | systems | First-year far season-task home call only in the season's last 20 days, near Qingshi, or with nothing to do here. Part 3 -> SIM-253; 'Season:' bullet still on far starts -> SIM-251. |
| SIM-243 | systems | `--patient-breakthrough` measured: slower (median 465 -> 574), no more seeds; pill never in reach on stones. Treasury pill -> SIM-250. |
| SIM-242 | systems | Baseline refreshed; contest/treasury teasers gone from unactionable top 5. Market-day reminder noise -> SIM-252. |
| WU-756 | world-ui | Sheet folds every Unknown (0) sect into one 'Unknown to: ...' line. Planner shot fine. |
| QA-292 | qa | Owed shots (Misty jetty, rival duel card, screens run, Qingshi jetty) fine; `--encounter=rival_contest` saved nothing -> QA-298. |
| WU-757 | world-ui | Breakthrough screen: odds in accent colour; a short viewport hides the art, then the blurb, so risk/patience lines and Attempt stay on screen; `--breakthrough-shot` adds bs_e_patience. |
| GFX-471 | world-ui | Owed world shots (goat, ape, Ji vs Drowned Battlefield, combat report Autumn/Winter, Outskirts card) fine (docs/GFX-471_shots.md). Ji's plate far below his stall -> WU-758; woods strip card -> QA-292. |
| C-533 | content | `strike_verbs` for 26 Foundation foes. |
| SIM-241 | systems | Rival duel loss clause gives the injury chance ('70 in 100 injured ~60 days') via `Injuries.chance`; clause dropped at 0. |
| SIM-239 | systems | Omen forecasts reach the log only for an open season task in your own region; Today card unchanged. Fish 0.45/month (accepted). Baseline -> SIM-242. |
| GFX-473 | world-ui | `terrace` landmark kind (plateau, TilesetRelief cliff face, stair gaps); Azure Cloud Hall on a terrace. Loose stairs, faint edge -> GFX-476. |
| GFX-475 | world-ui | `Interactable.label_base_y()`: stall plates hang under the counter. Outskirts and Night Market plates -> WU-758. |
| SIM-240 | systems | Far contest (> 30 days) and far rank teasers leave the HUD card (journal keeps them). Items 3-4 -> SIM-244; balance -> SIM-242. |
| SIM-238 | systems | `Guidance.breakthrough_patience_line` ('A long shot at 24 in 100. A ... Pill (300 stones, you have 79) would make it 49.') on the breakthrough screen and meditation detail. Measurement -> SIM-243. |
| C-535 | content | `great_beast` tag on 13 beasts, whole-word size match (crown != crow), `stage_scale` calls for pythons, toads, rocs. Giants clip -> GFX-477. |
| SIM-236 | systems | Baseline refreshed after SIM-229..237: hints-player Foundation median 686, 8/10 (seed 9 never). |
| GFX-472 | world-ui | Fight-stage beasts sized by kind (small x1.0, medium x1.4, great x1.9) plus optional `stage_scale`. 'crow' matches 'crown' -> C-535. |
| SIM-230 | systems | Breakthrough risk line names the likeliest injury and its qi cost ('likeliest Qi Deviation (half qi, 180 days)'). |
| SIM-235 | systems | Rival duel choices end with the price of a loss (stones, injury days); table in SIM-195-result. Worst-case clause -> SIM-241. |
| C-532 | content | `defeat_lines` for 28 Foundation foes. |
| SIM-237 | systems | Sheet's pace line uses the HUD's rough format ('Qi Refining at this pace: ~3 months'). Planner shot fine. |
| WU-755 | world-ui | Labels re-spread when a HUD panel grows; a label still under a panel fades to 35%. Planner shots fine. |
| WU-754 | world-ui | Screens shot script runs to the end (den-wolf assert, treasury scroll). |
| SIM-232 | systems | Forecast window 14 days, market reminder per stall: fish 0.73 -> 0.60/month, target 0.4 not met -> SIM-239. |
| SIM-229 | systems | Foundation bisect: SIM-225 moved seeds 1/9; the sim attempts at 24-32 in 100 without the pill and fails 7x -> SIM-238. |
| GFX-469 | world-ui | Village Pond Jetty place on the deck's water end, plate just under it. Misty jetty, mended planks -> QA-292. |
| GFX-470 | world-ui | Encounter spirits drawn from the pack's spirit sheet with a glow. Planner shot fine. |
| WU-749 | world-ui | Blood Lotus hall label off the HUD plate, no forage on the gate board, Scroll Seller Ji label off the dead pine. Azure summer goat plate, Ji plate by the Drowned Battlefield -> GFX-471. |
| C-531 | content | `strike_verbs` for 39 mortal and Qi Refining foes (every early foe now has them). |
| SIM-228 | systems | The outer contest final is the same-sect rival (odds 0-8 in 100); SNAP_RANK odds bug fixed; `--contest-trace`. Owner question (SIM-228) -> SIM-233 blocked. |
| SIM-222 | systems | Rival bout log: 110/112 lost at shown odds 0-6 (rival 1-2 realms ahead); the card already shows odds. Loss cost -> SIM-235; owner question RIVAL-019. |
| WU-752 | world-ui | Mission board fits 1280x800 (480 px list, ellipsis rows, full text in the detail pane). Owed shot -> WU-754. |
| WU-750 | world-ui | Missions shot closes the Promoted card; treasury, Winter woods and map_sect shots checked. Shot-script abort and treasury fold -> WU-754. |
| SIM-231 | systems | One mission line per Next-steps card. |
| C-530 | content | `defeat_lines` for 22 Qi Refining foes (every early foe now has them). |
| SIM-219 | systems | Omen forecasts only for an open task in reach; market-day reminder only when you can trade. Log noise unchanged (fish 0.73) -> SIM-232. |
| GFX-468 | world-ui | Fight stage's far houses: raised horizon band, haze strip, bluer tint. Summer planner shot fine; Autumn and strip cards -> GFX-471. |
| GFX-465 | world-ui | Map marks for letter, family and anchor use pack tiles (others stay glyphs: no clear <=16 px pack icon). --map-sect shot -> WU-750. |
| SIM-226 | systems | Baseline refreshed after SIM-220/224/225/227, C-345, C-526-529; dead progress_line removed. Hints-player Foundation median 618 -> 686, seed 9 never -> SIM-229. |
| GFX-467 | world-ui | Unmended pond jetty: weathered boards with a gap, ripples instead of pale squares. Rod stand, label, plank tiles -> GFX-469. |
| WU-751 | world-ui | Mission rows end with their pay ('+210'); Rewards list contribution first. Planner shot: pay reads, but the board overflows 1280 px -> WU-752. |
| C-529 | content | `defeat_lines` for twelve more early beasts and people. |
| C-528 | content | `defeat_lines` for twelve people foes (testers, contenders, raiders, bandit lord). |
| SIM-227 | systems | `Guidance.rank_mission_line` names the best doable mission toward the next rank (reviewer: silent at rank 0, rank 1 is won at the contest). Measurement -> SIM-228. |
| SIM-225 | systems | The hints player follows the armour saving line (armour at Foundation 3/10 -> 7/10); contest goal not tallied as skipped. |
| SIM-220 | systems | Sim: curing a qi deviation is not a failed try; seed 9 (practise) reaches Foundation day 880 (was never). Pill nudge -> SIM-229. |
| C-345 | content | Storm-Crowned Ram Elder: a Core Formation great beast ends Myriad Peaks Ridge's trail (54% for a typical Core Early player). |
| WU-747 | world-ui | Treasury's locked next-rank rows read "Name (cost) - Rank N"; rank name and rates in the detail pane. Promoted card left open in shots -> WU-750. |
| SIM-224 | systems | Short forms 'Claim: <Manual> (700)' etc.; the hints player claims the method offer (seed 6 rate 1.00 -> 1.90). Balance -> SIM-226. |
| SIM-223 | systems | `Guidance.armour_saving_line`: short by N, with the best local earning step. Sim policy + armour re-run -> SIM-225. |
| QA-286 | world-ui | Every sect arrival in every season shot (docs/QA-286_shots.md). Five label overlaps -> WU-749. |
| GFX-464 | world-ui | Outskirts card rocks grounded, two sizes, foot shadow (`hills_rock_scales`). |
| WU-748 | world-ui | Only the interact target (else the nearest person) shows the realm suffix on its plate. Planner shot fine. |
| SIM-221 | systems | Balance check: moved sections explained (SIM-218, SIM-216 text); SIM-215's combat drift was a mistaken diff. Classifier -> SIM-225. |
| C-527 | content | `defeat_lines` for ten Core Formation foes. Balance -> SIM-226. |
| C-526 | content | `defeat_lines` for ten Foundation foes. Balance -> SIM-226. |
| QA-288 | qa | Dropped by the planner 2026-12-20 19:10: an owed-shot list from 2026-12-18/19, superseded by later planner and worker shots (fresh list: QA-292). |
| QA-289 | qa | Dropped by the planner 2026-12-20 19:10: an owed-shot list from 2026-12-18/19, superseded by later planner and worker shots (fresh list: QA-292). |
| QA-290 | qa | Dropped by the planner 2026-12-20 19:10: an owed-shot list from 2026-12-18/19, superseded by later planner and worker shots (fresh list: QA-292). |
| QA-278 | qa | Dropped by the planner 2026-12-20 19:10: an owed-shot list from 2026-12-18/19, superseded by later planner and worker shots (fresh list: QA-292). |
| QA-277 | qa | Dropped by the planner 2026-12-20 19:10: an owed-shot list from 2026-12-18/19, superseded by later planner and worker shots (fresh list: QA-292). |
| SIM-210 | systems | SNAP_RANK: rank 1 needs 300 contribution and an outer-contest win; 4/7 rank-0 seeds short of contribution, 3 lose the final -> SIM-227, SIM-228. |
| WU-745 | world-ui | Sheet's right-column gaps tightened; Renown header shows at 1280x800 (planner shot). |
| GFX-463 | world-ui | Cave pool without the green frame, whole mounds, woods trees of varied height. Winter woods shot -> WU-750. |
| SIM-209 | systems | Foundation snapshot: armour 3/10, sect method 0/10, deaths 0. Armour unaffordable (median 35 stones) -> SIM-223; seed 6 skips the sutra -> SIM-224. |
| GFX-461 | world-ui | World-map marks are 12 px icons (max 5 per region, then +N), also in the info pane. Pack icons -> GFX-465. |
| SIM-217 | systems | GameState test pins the HUD's 'at your pace' stage line. Owed shot -> WU-747. |
| SIM-218 | systems | One monthly practice line with the level clause; no per-session level line. Balance check -> SIM-221. |
| C-525 | content | `defeat_lines` for ten more Qi Refining foes. Balance -> SIM-221. |
| WU-746 | world-ui | Techniques list widens to fit names (clamped 46%), small font before the ellipsis. |
| SIM-215 | systems | Baseline refreshed after SIM-204/211/205; practise delay ~15% and seed 9 stuck -> SIM-220; 'Tomorrow:' lines -> SIM-219; combat drift -> SIM-221. |
| GFX-462 | world-ui | Male sect members wear the player's own sheet with a sect robe; no foe in the player's look on the stage. |
| SIM-216 | systems | Rank-0 goal names the contest days left and a training step. Balance -> SIM-221. |
| WU-742 | world-ui | Treasury lists next-rank rows greyed with 'Rank N (Name)'. Shots -> WU-747. |
| SIM-214 | systems | rival_story.gd --spiteful: bitter 46%, spoils encounter met 8; bouts lost 164/167 -> SIM-222. |
| C-524 | content | `defeat_lines` hook (2-4, hash-picked) and lines for the eight most-met foes. |
| WU-744 | world-ui | The character sheet shows "[PgUp/PgDn] or right stick: scroll" while its right column overflows. Header gaps -> WU-745. |
| SIM-205 | systems | A rank-0 member hears which faster treasury method the next rank unlocks; the hints player claims methods. 0/9 seeds hold one at Foundation (rank 0) -> SIM-210. |
| SIM-213 | systems | The bounty lever's art+gear line pinned by an exact-text test on a purpose-made bounty; the branch stays. |
| GFX-460 | world-ui | Fight stage's far tree trunk narrowed; Summer/Autumn and the Pavilion/demonic/Azure foes checked. Same-look player and foe -> GFX-462. |
| SIM-211 | systems | Forecasts once a week per boost kind; today's omen line skipped when forecast or irrelevant. Balance check -> SIM-215. |
| GFX-459 | world-ui | Strip cards: no stray stump blocks, a dirt trail and signpost on the Outskirts card, whole boulders, pink/yellow Spring flecks. Planner shot fine. |
| WU-743 | world-ui | Dark hp bar text over the fill, white over the empty part; "Hunt a Wild Boar (explore the Village Outskirts)." Planner shots fine. |
| SIM-212 | systems | The HUD's stage line says "... at your pace" when the recent pace is 10%+ shorter. GameState test and shot -> SIM-217. |
| SIM-204 | systems | Practice xp per day x3: a starter art reaches Lv 3 in ~57 days (was ~170). Balance check -> SIM-215. |
| C-520 | content | `strike_verbs` for the next twenty foes (Foundation to Core). |
| WU-740 | world-ui | Every explore card in Spring and Winter: map-dark grass on forest and marsh cards, ruin walls stand on the horizon. Cave pool frame, Azure wall -> GFX-463. |
| GFX-457 | world-ui | An explicit `foe_look_by_enemy` beats the id word filter: golden_abacus_guardian (Pavilion look), ghost_banner_lord (rogue_cultivator). Shots + Azure pallor -> GFX-460. |
| SIM-207 | systems | Art-lag hint leads Next steps only in even weeks, below season/friend lines in odd weeks. Art+gear lever exact-text test -> SIM-213. |
| WU-741 | world-ui | Fight report hp bars read "176 / 200" (`CombatReport.bar_text`); ChoiceMenu hides the rule above the hidden info row. Planner shots fine; bar text contrast -> WU-743. |
| SIM-208 | systems | Autumn outing reminder posts only on the eve of the window and of its last day. Almanac already gated; still 13.2 almanac posts a month -> SIM-211. Baseline refreshed (also absorbs C-523). |
| C-523 | content | Three proud-rival encounters (shows an art, servant's letter, buys your pill), met 6-14 times in 10 seeds. Bitter path never met by the sims -> SIM-214. |
| SIM-206 | systems | `qi_earned_total` + monthly `qi_pace_marks`; the sheet shows "Next realm at your recent pace: ~11 years (224 years left)". Reviewer: marks cleared on breakthrough. HUD line -> SIM-212. |
| GFX-456 | world-ui | Qingshi fight stage: far houses at twice the zoom read as houses, tree grounded, fewer flecks, Winter tree green with snow. Summer/Autumn + root flare -> GFX-460. |
| GFX-458 | world-ui | Woods card: soil rows cut with a shadow strip, dark forest mass behind (no white slits), smaller darker back row. Stray brown blocks -> GFX-459. |
| GFX-453 | world-ui | Explore-strip props stay whole inside the frame; the trail card takes the map's darker grass. Other regions -> WU-740; empty card, top-edge boulders -> GFX-459. |
| SIM-202 | systems | Owner numbers: a 4-a-month treasury pill cap row (F-005d-result.md, GUIDE-135 sentence); `--season-hunt` policy: stones 442 -> 704 by month 12. |
| WU-738 | world-ui | Techniques rows say "Lv 2 of 3 for <realm>" (amber) when an art lags; detail pane adds days to the typical level. Lagging-art shot -> QA-290. |
| SIM-203 | systems | Measured: 8/10 Azure seeds rank 0 at Foundation (method needs rank 1); screens character holds the Azure Cloud Heart Sutra. -> SIM-205, SIM-210. |
| GFX-454 | world-ui | Qingshi fight stage: a broadleaf tree between house clusters, near tufts and a fence, fewer dots. Houses still tiny, Winter tree teal -> GFX-456. |
| SIM-201 | systems | Next steps in the last two Qi Refining layers with no armour: "Before Foundation: save for an Iron Scale Armor (80 stones here; you have 37)." Effect -> SIM-209. |
| QA-284 | qa | Balance baseline refreshed at current main (C-518 and later); the two older plate tests run at 1280x800. Curious seed 1/10 QR3 shift -> QA-290. |
| GFX-455 | world-ui | Woods card pines stand on the horizon, scaled into the strip, dark grass line; Summer canopies darker. Soil band and depth -> GFX-458. |
| WU-739 | world-ui | The HUD goal wraps to two lines whole; ChoiceMenu hides an empty info row. Separator band left -> WU-741. |
| SIM-200 | systems | `--practise`/`--body-art` snapshot flags: practising reaches Lv 3 in ~170 days but delays Foundation 38%; 7-8/10 seeds unarmoured at Foundation. |
| C-521 | content | 17 late person foes mapped in `foe_look_by_enemy`; data test that person foes resolve a sheet. Word-filter bypass -> GFX-457. |
| SIM-199 | systems | `Techniques.lagging_arts`/`days_to_level`, `Guidance.art_lag_hint` in Next steps; bounty art lever shows days and art+gear. Rotation and test -> SIM-207. |
| GFX-452 | world-ui | Winter forage pickups frosted dark green with snow (no-cyan test); NinjaDark bandit look darker. Shots -> QA-290; NinjaBlue -> GFX-457. |
| WU-737 | world-ui | Sheet's artifact recharge disabled with "(you have N)" when short and hidden when not needed; shop nit. |
| SIM-196 | systems | `bounty_lever` names the art to train to the realm's typical level when no gear helps. Art+gear and days -> SIM-199. |
| WU-735 | world-ui | The [E] chip finds a spot clear of landmarks (Meditation Rock no longer hidden). Planner shot 19:10 fine. |
| SIM-194 | systems | Measured: SIM-187's season beast changes nothing in 10 seeds; QA-283 3-seed Core median 99/93/85, a 2-a-month pill cap gives 98. Cap row/season-hunt policy -> SIM-202. |
| C-519 | content | `strike_verbs` for the 20 foes met first. Next twenty -> C-520. |
| SIM-198 | systems | Next steps never repeat the goal as a bullet. Goal still one truncated line -> WU-739. |
| WU-736 | world-ui | No place label on a person by the Qingshi pond. Planner shots 19:10 (day 1-2) fine. |
| SIM-197 | systems | Deadly bounty and mission rows say when they turn fair ("fair at <stage>"). |
| GFX-451 | world-ui | Qingshi fight stage draws house clusters, not a row of sheds. Tree, scale and near layer -> GFX-454. |
| SIM-195 | systems | `--foundation-snapshot`: played members hold Lv 1-2 arts; art levels are the biggest lever (rogue 2 -> 63 in 100). Screens character fixed (Lv 5 arts). -> SIM-199, SIM-200, WU-738. |
| GFX-450 | world-ui | Encounter backdrops in the map's darker greens. Summer pines -> GFX-455. |
| WU-734 | world-ui | The shop list leads with the "for you" row at today's prices. |
| C-518 | content | Every wild region has an in-season fat beast each season (Azure, marsh, ridge filled); wild entry cap 9 -> 12. Balance -> QA-288. |
| SIM-193 | systems | `Equipment.best_for_you`: one best affordable upgrade per slot is "for you"; shop order puts it first. Discounted prices -> WU-737. |
| SIM-192 | systems | The screens character wears Iron Sword + Iron Scale Armor with half its qi (`--bare` keeps the old one). Still all Deadly -> SIM-195. |
| SIM-191 | systems | One-move foes name their art on round 1, crits and every third round; other rounds use strike verbs. Per-foe verbs -> C-519. |
| GFX-447 | world-ui | Winter marsh fight-stage reeds pale to straw-grey; market/ridge Summer tufts checked fine. |
| GFX-449 | world-ui | Winter bushes frosted dark green; Meditation Rock grey with a snow top in Winter. Winter forage pickups -> GFX-452. |
| SIM-190 | systems | `Guidance.bounty_lever`: when every bounty is Deadly, name the cheapest shop gear that lifts one to 45+. Did not show in the 13:10 shot -> SIM-195, QA-289. |
| C-517 | content | Gaunt blood-eyed wolf (45% at entry) and fading yin ghost (50%) bounty variants; rewards at 80%. Baseline refreshed. |
| GFX-448 | world-ui | Person foes wear pack figures on the fight stage (`foe_sheets`, `foe_look_by_enemy/_by_tag`). Pale bandit look -> GFX-452; coverage -> C-521. |
| SIM-189 | systems | The sect card names the rank trial and its odds ("win the <rank> trial at the <Hall> (N in 100)"). Week-trace -> QA-289. |
| GFX-446 | world-ui | Plate sweep in all four seasons; roaming beasts keep clear of named people's posts. Pond labels on people -> WU-736. |
| WU-733 | world-ui | World map scroll hint only when the info pane overflows; map_sect shot checked. Plain map.png -> QA-289. |
| SIM-188 | systems | The screens shot's combat_report is a real seeded fight (rounds alternate, hp falls). |
| SIM-187 | systems | An in-season roamer you beat 70+ in 100 leads the "Easy fight" line with "double <spoils> this <season>". Pelt/balance check -> SIM-194, QA-288. |
| GFX-445 | world-ui | Autumn tufts straw/olive, Winter pale frost; optional per-region `grass_tint_autumn/_winter`; GroundCache 24. Planner shots fine; re-shots -> QA-288. |
| QA-283 | systems | `simulate_life.gd` member rows: 1400 contribution a year puts the median Core age at 73 (rogue-like 96); pills 2-4% of qi before Nascent. 3 seeds + pill cap -> SIM-194; owner note on GUIDE-135. |
| C-516 | content | Grade-3 first sect gear: Blood Lotus Crimson Lotus Saber (700), Pavilion profound iron lamellar (650). Balance -> QA-288. |
| GFX-444 | world-ui | Winter rocks, stones, mounds and crags grey under snow caps; Winter dead/bare trees grey-brown; tests for no cyan rocks, no red trees. |
| SIM-179 | systems | A member whose rank rows are all paid is pointed at the cheapest next-rank treasury row; "Sect: reach <realm> for Rank n". Contribution rises past month 7 in all 3 seeds. Trial line -> SIM-189; balance -> QA-288. |
| WU-732 | world-ui | One bounty row shape: "[Tag] Foe · Region (N days) · stones (+N%) · N in 100"; Deadly said once. Planner shot fine. |
| GFX-443 | world-ui | Azure Peak meadow: fewer ledges/boulders kept near cliffs and stream (`map.relief.near`), fewer decor rocks. Winter re-shot -> QA-288. |
| SIM-186 | systems | Season clause: "Den Wolves are fat this winter in Myriad Peaks Ridge: double mist wolf pelts." |
| QA-269 | qa | Part 1 landed as a test (friend line names a festival-stall-only gift); the rest was dropped earlier for QA-286. |
| WU-731 | world-ui | World map info pane scrolls (right stick / PgUp/PgDn) and resets on select. Shots and empty band -> WU-733. |
| C-515 | content | Storm wildcat roams Misty Forest from Core Formation (weight 3). |
| SIM-185 | systems | Core audit: 0/288 idle weeks for rogue and Azure member; Core stage goal uses rough durations. |
| GFX-442 | world-ui | Darker marsh and Qingshi tufts, `Scenery.drop_tufts_on_beds`, neutral Misty root flares. Market/ridge re-shots -> GFX-447. |
| SIM-182 | systems | Exact-text tests for the Core goal abode and qi-pill branches; Core week trace in SIM-149-result.md. |
| WU-730 | world-ui | ChoiceMenu tints disabled rows by band; Deadly hunts get a [Deadly] tag; short info row. Double "Deadly" -> WU-732. |
| C-514 | content | Every bounty gated by `min_stage` so a typical player at its first stage wins 35-64%. blood_eyed_wolf and drowned_yin_ghost have no stage in band -> C-517. |
| GFX-441 | world-ui | Misty Forest Autumn trees amber/olive-gold; Qingshi Autumn round tree russet; test: no green in Autumn canopies. Autumn grass -> GFX-445. |
| SIM-184 | systems | `Calendar.format_duration_rough` for the stage goal; no doubled "(x5.0)" after a "(5x qi)" place. |
| SIM-177 | systems | Nascent Soul and up retuned so each realm takes 17-30% of its lifespan cap (F-005d-result.md). Balance confirm -> QA-284. |
| GFX-440 | world-ui | Winter marsh boardwalk pilings get dark posts, an ice rim and a snow cap; fight-region shots take `--season`. Paler Winter marsh stage reeds -> GFX-447. |
| QA-272 | qa | Dropped 2026-12-18: stale owed shots and measurements at old commits; current shots -> QA-286. |
| QA-273 | qa | Dropped 2026-12-18: stale owed shots and measurements at old commits; current shots -> QA-286. |
| QA-276 | qa | Dropped 2026-12-18: stale owed shots; current shots -> QA-286. |
| GFX-439 | world-ui | The body pass counts every visible person; generated villagers step off place-label rects (`Npcs.figure_under_label`); new 1280x800 sweep test. Older plate tests at the 128 px viewport -> QA-284. |
| SIM-183 | systems | `Guidance.pace_lines`: the sheet says "longer than your N years left" plus the biggest speed-up (or "No faster way known yet"). |
| WU-729 | world-ui | Hunts sorted best odds first, rows coloured by odds band (Deadly dimmed), an info row when all are Deadly. Planner shot: colours not visible, info row long and doubled -> WU-730, SIM-184. |
| SIM-172 | systems | Idle week gone after SIM-176: both seeds meditate toward Foundation Middle; exact-text test for the Core road line; no game change. |
| WU-728 | world-ui | Map shop rows list only shops open today (festival stalls marked), day chips slide clear of region boxes (`chip_layout`). Planner shot: chips clear; info pane overflows -> WU-731. |
| GFX-438 | world-ui | Grass clumps and per-region `grass_tint` in every region; Misty root flares brown; GroundCache 22. Marsh tufts and red-brown flares -> GFX-442. |
| C-513 | content | Blood Lotus/Pavilion grade-4 treasury gear 1450-1600 contribution (about 0.6-0.8 per stone). Balance check -> QA-284; first-tier gear rows -> C-516. |
| SIM-180 | systems | Time-skip, lecture card, delve card, Devour, pill offer use `Text.qi_amount`; lecture/Devour carry float qi. |
| GFX-434 | world-ui | Qingshi's Herb Slope terraces: flat seasonal beds with dark risers. Tufts over the beds -> GFX-442. |
| GFX-435 | world-ui | Shen Wuya wears the Villager3 merchant sheet. |
| C-512 | content | Sword madman bounty Foundation-only (100); new Core bounties: mire serpent (marsh, 360), storm wildcat (Misty Forest, 350), both ~62-65% at entry. Madman 3% at Foundation entry -> C-514; Misty Forest Core explore foe -> C-515. |
| QA-282 | systems | Field nourish qi cost scales with `fixed_qi_scale` (Foundation/Core no longer pay ~30 meditation days). |
| GFX-437 | world-ui | Pure Lotus Isle is a water ring with pads and a bloom; the court drill flank never stands on the Reed Hall. |
| SIM-175 | systems | The hints sim parses SIM-169's far first-technique forms and walks to the named region first. |
| SIM-167 | systems | A meditation goal over 5 years names one speed-up (qi spot, method, abode, qi pill). Abode/pill exact-text tests and trace -> SIM-182. |
| QA-281 | qa | Baseline refreshed (stale since SIM-173); diffs explained as F-005d pacing, C-511 outings and per-seed noise; no regression. |
| GFX-436 | world-ui | The marsh boardwalk bends, has broken spans with water showing and a third plank tone; GroundCache 21. Faint Winter pilings -> GFX-440. |
| SIM-178 | systems | The hints sim works a shown mission/rank line before the reach goal: Azure contribution a year 70 -> 610-1375. Plateau at month 6-7 -> SIM-179. |
| GFX-433 | world-ui | Winter fight backdrop pines recoloured frosted dark green (no lime). Other regions' Winter stages -> GFX-440. |
| SIM-176 | systems | Realm `fixed_qi_scale` (Foundation 0.025, Core 0.0267) scales every fixed qi gain/cost; hints use the scaled value. Owed life/sect numbers -> QA-283; "+%d qi" leftovers -> SIM-180. |
| C-510 | content | Four Core-gated once-only seasonal encounters (ridge Spring, Azure Summer, market Autumn, ridge Winter). |
| GFX-432 | world-ui | Qingshi grass in seeded clumps (`map.decor.grass_clump`), Spring/Summer tufts darker; GroundCache 20. Other regions still spray lime tufts -> GFX-438. |
| GFX-430 | world-ui | Orchid Terraces: flat seasonal beds with dark risers; Cloud-Sword Cave a cliff-block mouth. Qingshi Herb Slope terraces -> GFX-434. |
| QA-280 | systems | Heavenly Core 40 / Nascent 104, Pseudo Core 146 (20/100 old-age deaths); a stones-on-pills life is ~7% faster. The sect-contribution pill player was not modelled -> SIM-176. |
| WU-727 | world-ui | "~1 year (57 years left)"; `Text.count_of` plurals on the sheet, shop, journal, mission board, techniques, map, commissions. |
| C-511 | content | Sect outings now lie in Autumn (Azure/Pavilion days 185-235, Blood Sea 215-265); `Sects.validate_outings`. Baseline diff -> QA-281. |
| SIM-173 | systems | The mission-board work line takes the card's second slot; members hold 255-820 contribution after a year. Seed 3 never works -> SIM-178; Blood Lotus gear prices -> C-513. |
| SIM-174 | systems | The Foundation-year sim counts sect spars apart; every rated fight ends won, lost or fled. |
| F-005d | systems | Foundation base qi 40 -> 1.0, Core 180 -> 4.8: Core at ~99, Nascent ~309 (owner's caps). Fixed-qi sources -> SIM-176; Soul Formation up -> SIM-177. |
| GFX-429 | world-ui | Azure/Ridge Winter pines dark frosted green, rocks keep a thin cap, landmark pines capped; shot script hides stale sect notices. |
| GFX-431 | world-ui | Hermit Zhi is a white-haired teal-robed old man; Hua Qingyi kept. Shen Wuya -> GFX-435. |
| SIM-171 | systems | Time breakdown prints mean, p25/p75 and per-seed Foundation days; baseline and SIM-118-result say to watch the mean. |
| C-509 | content | Core errands from Warden Qiu (a mire serpent; Blood Lotus contribution) and Broker Qian (2 star-silver; Pavilion contribution), once-only. |
| QA-279 | qa | Generated mortals keep off named NPCs' plates (`Npcs.body_under_plate`), so a new named NPC cannot break test_plate_overlaps. |
| SIM-170 | systems | Card line "Sect mission: <name> (+N contribution; <item> at <cost>, you have <balance>)" for a Foundation member short of a treasury row. Measurement, price call, contest test -> SIM-173. |
| GFX-428 | world-ui | Fight-stage far roofs at 0.75x; snow caps on Winter far pines. GFX-420's owed named-face re-shots -> GFX-431. |
| C-508 | content | Eight Foundation-gated seasonal encounters, two per season, in Azure Peak, the ridge, Misty Forest and the marsh. Uncounted fight in the Foundation-year sim -> SIM-174. |
| GFX-427 | world-ui | Ridge Winter boulders keep a thin cap; the lime sapling turns gold; Misty Forest's Winter willow is bare. Small capped rocks, Misty landmark pine tops -> GFX-429. |
| GFX-426 | world-ui | Azure Peak Autumn: amber pines, stacked trees thinned (`Scenery.thin_overlapping`), grey-brown bare tree, lighter terraces. Winter puffs -> GFX-429; terraces -> GFX-430. |
| SIM-169 | systems | A favor-gated first teacher is named with the favor asked; with no teacher or seller the goal names the nearest region's. Sim handling of that form -> SIM-175. |
| GFX-406 | world-ui | Azure Peak's rocks lean toward cliffs and the stream (`map.decor.rock_bias`); GroundCache 18. Owed arrival check -> GFX-430. |
| SIM-165 | systems | Measured: the day-1 goal already names the free teacher in the market and marsh starts; exact-text test added. Azure Peak at favor 0 still bare (planner shot) -> SIM-169. |
| GFX-425 | world-ui | Myriad Peaks Ridge Autumn pines gold/amber instead of lime (test: no green pixels); four seasons and fight stages shot. Lime sapling, Winter boulder puffs -> GFX-427. |
| C-507 | content | C-501 gift audit extended to the ten Foundation NPCs (Azure Peak, the ridge, Warden Qiu): all already like something near and cheap; no data change. |
| SIM-166 | systems | Bounty probe `tests/sim/bounty_income.gd`: a Foundation rogue earns 2.3-3.4 stones a day from bounties; the card estimate is 0.6-1.0x (within 2x), no game change. The rogue idles after the fight goal -> SIM-172. |
| GFX-422 | world-ui | Misty Forest place flowers and Winter sprigs at 1x; the market's "red-orange figure" was two brokers' face tone, recoloured. Waterfall Cave snow blob, Herb Patch -> GFX-427. |
| SIM-163 | systems | The sim claims from the treasury (`buy_with_contribution`); `--contribution` trace: a Foundation member holds 70-255 contribution and earns ~15 a year, so no gear row is ever affordable -> SIM-170. |
| SIM-168 | systems | Foundation goals name something: the fight goal in a hunt region names the foe and odds, "an Inner Disciple" at the mission board, the body-art goal names seller and price. Time breakdown refreshed (c9030a07). |
| GFX-421 | world-ui | Fight stages: far roofs on a back line at half size, hazed, house + red-tiled hall; Winter Misty Forest far trees dark frosted green. Roof size, snow caps -> GFX-428. |
| QA-274 | systems | Bisected 591 -> 861 to C-505 (an NPC reshuffles the sect seeds' rng: noise); sim goal week keeps 7 days when the friend act took none; Foundation day median back to 621, 9/10. Knife-edge median -> SIM-171. |
| GFX-420 | world-ui | Hua Qingyi, Hermit Zhi, Sage Wen and Ye Zhuoran get their own sheets; OldMan2 not pink; faces sheet has the ridge; test guards distinct looks. Re-shots -> GFX-428. |
| C-506 | content | Core Formation errands: Patriarch Lin's gale hawk (2 Azure Crystal + 40 Azure contribution) and Sage Wen's thunder char (jade + flags); once-only, tested. |
| SIM-152 | systems | At Core Formation in a danger-2+ region with no foe rated, the fight goal names the nearest region that rates one (docs/specs/SIM-149-result.md "SIM-152"). Next gap -> SIM-167. |
| GFX-419 | world-ui | `--faces-sheet` shot; Peddler Hei, OldMan2, Hermit Gu, Yun Feng recoloured. Duplicate looks, sect folk and Myriad Peaks Ridge -> GFX-420. |
| WU-726 | world-ui | Integration test: the road marker points toward the named foe's region and clears on arrival; `--goal-foe` shot. |
| GFX-418 | world-ui | Forest stage trunk grey-brown, Qingshi far roofs muted, market street gets crates and barrels. Winter forest far trees and far-roof depth -> GFX-421. |
| SIM-162 | systems | Baseline refreshed (37 commits of drift); `--week-trace`; the rogue's lend week is cooldown 7 same-region, the long gaps are season-task/travel weeks. |
| C-504 | content | Four Summer-only newcomer encounters in the marsh and the market. Reviewer refreshed the baseline. |
| SIM-161 | systems | Deed field `contribution_sect` (validated, Effects.contribution_for); Bai's elk errand pays only Azure members; Earnings uses the same rule. |
| GFX-417 | world-ui | Spring daisies / Summer red flowers per region at 1x; Misty Forest Winter round trees bare. Other regions' shots -> GFX-422. |
| C-505 | content | Warden Qiu (Blood Lotus, Foundation) by the Reed Hall; the caiman errand moves to him with favor 12. Plate-overlap test fragility -> QA-279. |
| GFX-416 | world-ui | Sunken Palace Gate pillars grey/olive stone; marsh mud blots drawn as soft ovals. Re-shots and the market figure -> GFX-422. |
| SIM-160 | systems | The money line gets a bounty row ("Hunt the <foe> for the bounty board: about N stones a day", hunts rated >= 50 in 100); the months clause adds the board when it pays > 0.5/day. Rogue before/after -> SIM-166. |
| GFX-415 | world-ui | Summer fight stages shot in all four starts; the marsh stage's dead trees and reeds recoloured ashen/dull. Forest 'cat' prop, Qingshi roofs, market foe side -> GFX-418. |
| GFX-414 | world-ui | Misty Forest Winter pines dark with snow tops, Herb Valley sprigs, wall/road drifts ragged with a blue-grey edge. Round snow-blob trees, sprig size -> GFX-417. |
| SIM-147 | systems | The sim takes the free Unseal line at once (card repeats 56 -> 14); duty line already leaves once met. Balance run, rogue lend week -> SIM-162. |
| SIM-156 | systems | A sect member sees "Claim the <gear> from the sect treasury (N contribution): ..." for claimable gear that beats theirs, else a missing manual; breakthrough pill reserve kept. Contribution trace -> SIM-163. |
| SIM-159 | systems | The Core pill saving line says how many months of the best pay here the missing stones are. Bounty fights as income -> SIM-160. |
| GFX-412 | world-ui | `sheet_recolor` per sheet: Villager/Hunter and others lose orange skin and red hair; marsh, forest and Azure mortal pools refilled (>= 3 looks). Reviewer baked it into portraits too. Named-face audit -> GFX-419. |
| GFX-413 | world-ui | Withered Bone Marsh trees recoloured ashen grey-brown; willows use a drooping olive frame. Spring shot -> GFX-416. |
| C-500 | content | Four Autumn-only newcomer encounters (persimmon cart, kite, chestnuts, mushroom ring). Balance run -> SIM-162. |
| SIM-157 | systems | A Foundation rogue measured: ~0 stones/month in the sim, best pay Zhou 4.5/day, bounties <= ~4/day; no prices changed; design question (SIM-157) in DESIGN.md. |
| SIM-158 | systems | Goal-region tests for the Foundation foe goal; the errand line is dropped only on the exact errand clause. |
| GFX-410 | world-ui | Generated sect folk keep off named stands in all three sect courts (Blood Lotus and Pavilion halls checked). |
| GFX-411 | world-ui | Qingshi Winter drifts: no dot pairs, seeded long shapes with a blue-grey lower edge. Road-bank/wall drifts -> GFX-414. |
| SIM-155 | systems | At Foundation Late/peak the card names the Core Formation pill, its source and the odds without it. 3000-stone price vs rogue income -> SIM-157/SIM-159. |
| C-503 | content | Foundation errands for Blood Lotus (on Overseer Cang's place, no favor) and Broker Qian (debt collector, star-silver + 40 stones); Bai's errand pays contribution. Marsh Blood Lotus NPC -> C-505. |
| GFX-409 | world-ui | Generated mortals never draw masked, red or orange-skinned sheets (`masked_sheets`). Villager sheet, thin pools, named faces -> GFX-412. |
| GFX-408 | world-ui | Qingshi trees keep off named NPCs; Autumn trunks recoloured below the crown (`recolor.rows`). Shots -> QA-278. |
| SIM-154 | systems | A Foundation errand (C-502) gets its own card line naming the giver and the item source. Substring match -> SIM-158. |
| GFX-407 | world-ui | Misty Forest Winter places without white puff rings. Herb Valley sprigs, big snow pines -> GFX-414. |
| SIM-153 | systems | The HUD goal arrow follows the foe the "Win a fight" goal names (best rated foe's region, else the hunt-in region). Tests -> SIM-158, HUD assert -> WU-726. |
| GFX-404 | world-ui | `--family` shot flag renders the family screen (spouse, two children, a parent). |
| C-502 | content | Foundation errands: Elder Mo's tea herbs (3 Qi Condensing Grass -> Cloud-Mist Qi Pill) and Bai Qingwu's elk on the terraces (-> 2 Nine-Leaf Soul Grass), gated by `requires.min_realm`. Contribution pay and two more sects -> C-503; on the card -> SIM-154. |
| SIM-151 | systems | Blood Lotus and Pavilion at Foundation measured (no 7+ day stretch); a bare 'Win a fight' goal names where to hunt (": hunt in <region> (Nd)"). Duty line repeating at N / N -> SIM-147; goal arrow -> SIM-153. |
| GFX-405 | world-ui | Own icons for scale, quill and tail; recipes are rolled scrolls, manuals bound books (ItemIcon.frame_key audit test). Shots -> QA-277. |
| GFX-401 | world-ui | Azure Peak's lecture scene keeps off named NPCs' stands and plates (seats >= 28 px). Generated-folk picker and the other sects -> GFX-410. |
| QA-275 | qa | Part 1: GameState test for a lost contest (day, rounds, foe, card line, save round-trip). Parts 2-3 -> QA-277. |
| GFX-403 | world-ui | Misty Forest in Winter: bare crowns and dark pines instead of white puffs (position-hashed). Place art and remaining puffs -> GFX-407. |
| SIM-150 | systems | Every "Reach <realm> Middle" goal says meditate, about N at ordinary qi, plus the faster-spot clause; baseline refreshed. Rogue re-trace -> QA-277. |
| SIM-144 | systems | Pavilion seed 3 traced: slow roots plus a fair trade, no game gap (docs/specs/SIM-127-result.md). |
| GFX-402 | world-ui | Qingshi peach trunks brown; the forest stage's orange 'stump' replaced. Autumn crowns sharing the trunk colour -> GFX-408. |
| SIM-148 | systems | With a rated fight under 50 in 100 the gear line goes above the meditate goal. Before/after measurement -> QA-277. |
| C-501 | content | Gift-taste audit test: every befriendable newcomer NPC in the four starts likes something cheap and near (no data change needed). |
| GFX-397 | world-ui | The Sunken Palace Gate drawn from Ninja Adventure stone pieces, inside its place rect, with collision at the pillars' feet. Cart: no pack cart. Gate shot -> QA-277. |
| SIM-149 | systems | `--realm=N` for the hints player; a year at Foundation measured (docs/specs/SIM-149-result.md). The Foundation 'Win a fight' goal names the best rated foe and odds. Rogue idle at 'Reach ... Middle' -> SIM-150. |
| GFX-398 | world-ui | Boar Hide and other materials get their own pack icons. python_scale, iron_quill, fox_spirit_tail still share the feather -> GFX-405. |
| GFX-396 | world-ui | One icon per kind of pill (qi, healing, breakthrough, ...). Manuals vs scrolls -> GFX-405; shop/inventory shots -> QA-276. |
| QA-270 | qa | SIM-129 and SIM-123 measurements written (docs only). Marsh-start SIM-123 run -> QA-275. |
| C-499 | content | Azure Peak outings: new Azure-only newcomer encounters (items and stones). Reviewer refreshed the baseline and fixed a typo. |
| GFX-400 | world-ui | Azure Peak meadow thinned of boulders; rocks kept off roads and places (`rock_ring`). Slope/bank bias -> GFX-406; arrival shots -> QA-276. |
| GFX-399 | world-ui | Qingshi fight stage in Autumn: 3-6 far roofs in free gaps, plain brown fence pickets, ochre hedge (snow line in Winter). Forest-stage 'stump' -> GFX-402. |
| SIM-146 | systems | After a lost contest the card says what next (contest_record last_day/last_rounds_won/last_foe with defaults). Reviewer removed a duplicate training line. Integration test -> QA-275. |
| SIM-145 | systems | The equip-from-bag line works at every realm and skips realm-blocked pieces. |
| WU-725 | world-ui | Pack faces on the family screen and message-log rows (halved face cached per look). Shots -> QA-276 / GFX-404. |
| SIM-140 | systems | The sim acts on the home/hunt and invite card forms; an idle week is now one with no act. Measurement -> QA-275. |
| GFX-395 | world-ui | Marsh pools get a broken rim of reed tufts and mud lumps; reeds tawny in Autumn, snowy in Winter. Gate pillar art -> GFX-397; Autumn/Winter shots -> QA-273. |
| SIM-142 | systems | Sim defers a practise line acted on in the last 14 days; rogue seeds 6, 7 no longer idle 42-49 days (target 8/10 not met). Seeds 4/10 -> SIM-140; 14-day lend -> SIM-147. |
| GFX-389b | world-ui | Leftovers: Winter landmark pines, Azure boulder rows, hoe in both field branches, marsh and market floors. |
| C-494 | content | Hunter Ma also likes Sword Oil (6 stones, Merchant Sun, year-round). friend_tier2 measurement -> QA-273; every villager -> C-501. |
| SIM-139 | systems | The sim's meditate act yields to friend lines. Pavilion seed 3 first stage 48 -> 61 -> SIM-144. |
| QA-271 | qa | Quick first-gear line equals the full scan with two extra forest encounters (test-local); weak Blood Lotus reach clause pinned. |
| GFX-394 | world-ui | Backdrop trees follow the season (Autumn russet, Spring fresh, Winter half-snow pines). Qingshi Autumn stage floor/props -> GFX-399. |
| GFX-393 | world-ui | Azure Peak and Myriad Peaks Ridge fight on a "peaks" backdrop: hazed peaks, cloud band, stone-flag floor. Spring/ridge shots -> QA-273. |
| SIM-136 | systems | The sim keeps attending the monthly lecture: days 270-420 longest idle 73 -> 41 days. Lost-contest card line -> SIM-146; repeating lines -> SIM-147. |
| SIM-141 | systems | Guidance.equip_hint names the best bag piece per slot; buy lines yield to it. Past Qi Refining it is silent -> SIM-145. |
| C-498 | content | Four marsh/city newcomer encounters (leech gatherer, bone carver, porter, short-change seller). Reviewer refreshed the baseline and fixed the texts. |
| GFX-392 | world-ui | Market: packed-earth patches before every stall, data foot paths, a handcart in the yard. Cart sprite -> GFX-397; Winter/Autumn shots -> QA-273. |
| SIM-138 | systems | The sim works the short far season-task line: rogue seeds 1,2,3,8,9 idle 7-18 days (was 49). Practise line stuck on top, 14-day lends -> SIM-142. |
| GFX-387b | world-ui | Marsh: five wide murky pools, Sunken Palace Gate a half-sunk ruin, Envoy Hall court trimmed to a flagstone forecourt. Reed rims, pillar art, seasons -> GFX-395. |
| GFX-391 | world-ui | Every card frames pack faces at integer scale (chips 1x, boxes 2x). Family screen and log rows -> WU-725. |
| SIM-134 | systems | The sim meditates a week for the card's "Goal: Reach" line: Pavilion seed 3 first stage day 66 -> 48. friend_tier2 slowed (median 58 -> 93) -> SIM-139; seed 3 pace -> SIM-144. |
| SIM-137 | systems | The out-of-reach clause gets today, flags and people, so later-year foes and the rival round count. |
| WU-724 | world-ui | Sects get a short_name for the HUD status line; the rank is never cut; qi reasons ride on the Qi chip. Shots -> QA-272. |
| GFX-390 | world-ui | Fallen Star Market fights: flagstone street floor, hazed city wall, lantern string, awnings at the edges. Greenish floor, Winter -> GFX-389b. |
| SIM-135 | systems | The sim acts on the contest-training mission/spar/meditate lines and the secret-realm floor line. Reviewer fixed a lost-mission crash. Home-hunt and invite lines -> SIM-140. |
| SIM-130 | systems | A gearless rogue sees "Buy a Wooden Practice Sword ... (25 stones)"; Padded Jacket at the smithy; rogue first_gear 0/10 -> 9/10 (day 7). Buy-while-one-is-in-the-bag -> SIM-141; result doc -> QA-272. |
| C-497 | content | Four Winter-only newcomer encounters: snowbound mugwort, a fox kit, a frozen reed cutter, an ice-fishing hole. |
| GFX-389 | world-ui | Parts 1-2: shrine label above its roof; duel-stage fences under 45% of a fighter and out of the fighter columns. Parts 3-6 -> GFX-389b. |
| QA-268 | qa | Superseded (planner 2026-12-12 18:10): the reviewer refreshed and explained the whole baseline at 8170b2e1, 8bbd5a5a and bfec202d. |
| QA-267 | qa | Superseded (planner 2026-12-12 18:10): same; the old windows are covered by the reviewer's refreshes. |
| SIM-123 | systems | A Blood Lotus member's first goals and friend line point at the marsh; short hints drop an unclosed "(". Measurement and balance -> QA-270. |
| GFX-384 | world-ui | One 9-slice face frame scaled with the face, also on the character sheet. Re-shoots -> QA-269 (3); other screens -> GFX-391. |
| SIM-129 | systems | The rogue's explore goal yields to the friend line for 7 days after an outing; sims pass world events to the hints. Measurement and balance -> QA-270. |
| WU-723 | world-ui | Far from Qingshi the Today page folds home season tasks into one dim line. Planner shot 12:10 (Pavilion member): reads well. |
| GFX-388 | world-ui | Marsh fight stage: overcast sky, mist, mud floor, murky pools between the columns, dead trees at the edges. Bright ground under reeds -> GFX-389. |
| SIM-131 | systems | The outer-contest goal line says what the foes are and the fastest qi source when odds < 10 in 100. Reviewer: "under 1 in 100"; today/people -> SIM-137; tests -> QA-271. |
| C-496 | content | Four newcomer encounters (snare line, mugwort bank, hollow oak, stag sign). Reviewer refreshed the baseline and fixed the Stag Sign text. Fragile test -> QA-271. |
| SIM-133 | systems | Contest-training line in card slot 2 months before the contest (mission toward a treasury item / spar / qi spot). Sim acting on it -> SIM-135. |
| GFX-387 | world-ui | Part 1: marsh trees dark olive, sunflowers dull crimson bog flowers. Ponds, gate, hall square -> GFX-387b. |
| GFX-386 | world-ui | Market Winter grey squares gone, stray field removed, a data-driven yard (crates, barrels, sack, tea table). Cart, trodden ground -> GFX-392. |
| GFX-385 | world-ui | Ridge cliff blocks in a north-edge band (Scenery.cliff_band); drift stone rows mix two sizes. Azure relief boulders, terrace dusting -> GFX-389. |
| SIM-132 | systems | Sim reads the short "Practise <style> on" line; practise throttle 21 -> 7 days; idle card printed. Contest-wait card, recruit line -> SIM-133. |
| GFX-383 | world-ui | Shrine light stone, statue-wide plinth, small roof at stages 0-2; spare field fenced on three sides, hoe on the post. Label hides roof -> GFX-389. |
| GFX-382 | world-ui | Qingshi duel backdrop: far roofs small and hazed, fighter columns clear, thin trunks, none on the encounter strip. Fence props -> GFX-389; marsh stage -> GFX-388. |
| GFX-381 | world-ui | Winter: half-snow pines, dark-umber root band, about half the round trees bare. Pale orange pixels -> GFX-389. |
| QA-264 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-265 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-266 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-262 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-256 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-259 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-255 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-248 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-243 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-244 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-242 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-236 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-225 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-253 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-207 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-237 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-221 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| QA-199 | qa | Closed (planner 2026-12-13 06:10): stale; its windows were superseded by the reviewer's whole-baseline refreshes (latest 865f3a49) and later GFX reworks. |
| SIM-128 | systems | Sim acts on the short "Sit with" line and repeats sits; `--days=A-B`. Contest-wait stretches, injury line -> SIM-133. |
| SIM-127 | systems | `--sect=` measured for Blood Lotus and Pavilion; sim reads "Meditate beside". Blood Lotus card -> SIM-123; Pavilion seed 3 -> SIM-134. |
| C-495 | content | Winter Solstice in Qingshi (month 11): Hearth Dumpling Stall, winter dumplings, ladle keepsake, two encounters, lines. Balance refreshed by the reviewer. |
| GFX-380 | world-ui | Old Shrine: two-step plinth, incense bowl, offering stones, rubble to the sides. Planner shot 12-12: dark box, no roof -> GFX-383. |
| GFX-379 | world-ui | The ridge's first 3 crags are pack cliff blocks (`map.high.cliff_blocks`); split rock dusted in Winter. Other seasons, north edge -> GFX-385. |
| SIM-124 | systems | Ladder re-measured (SIM-110-result.md): azure s1, pavilion s3 reach rank 1; sim matches the short practice line; `--week-trace`. Poor-roots Blood Lotus -> SIM-131. |
| GFX-377 | world-ui | Stone rows staggered (ridge front stones, decor rock groups, drifts); ridge turf blotches a faint wash; GroundCache 14. Leftovers and seasons -> GFX-385. |
| SIM-125 | systems | The rogue goal names where to explore; the sim explores and runs headman errands; baseline refreshed. Reviewer: done goal keeps one text. friend_tier2 1/10 -> SIM-129; gear -> SIM-130. |
| SIM-126 | systems | The friend line names a liked gift the merchant or an open festival stall sells. No balance check -> QA-268; festival-stall test -> QA-269. |
| GFX-378 | world-ui | Row text colours reach 4.5:1 (tested), dim mission rows, dialogue face in the pack FacesetBox. Frame scale, sheet portrait, re-shots -> GFX-384. |
| C-483 | content | Measured on main after SIM-114: friend_tier2 9/10, median day 52; no data change. Seed 3 and Bai Qingwu -> QA-269. |
| GFX-375 | world-ui | Spare field: short uneven furrows, clods, weed tufts, a leaning hoe. Fence around it and hoe on a post -> GFX-383. |
| GFX-374 | world-ui | Winter marsh groves snow-capped or bare; market shaded earth takes more snow. Market grey squares -> GFX-386; Azure stones -> GFX-385. |
| GFX-369 | world-ui | Misty Forest spots keep reading in Autumn and Winter. Herb Valley winter pale rock -> GFX-374. |
| SIM-114 | systems | The hints player lends a hand when the card names a favor gap. Owed measurement and balance -> QA-268. |
| C-492 | content | Mid-Autumn also in Qingshi: Moon Cake Stall, five villagers' lines, festival_likes. Balance -> QA-268. |
| GFX-376 | world-ui | Patriarch's Last Seat a stone seat on a dais, pavilion and other ridge landmarks redrawn. Terrace snow, other seasons -> GFX-379. |
| SIM-122 | systems | Validator rejects festivals without months; first-gear shortlist and review guards tested. |
| SIM-118 | systems | `--rogue` flag and docs/specs/SIM-118-result.md; season status wording. Headman errands, rogue goal, first gear -> SIM-125; Hunter Ma pace -> C-494. |
| GFX-372 | world-ui | One list-row look on the wood panels (inventory, shop, techniques, crafting, mission board). Planner shot 18:10: consistent; contrast of red/dim rows -> GFX-378. |
| C-493 | content | thanks_line / festival_memory_line for the friends who lacked them; Azure Peak festival_likes. |
| GFX-373 | world-ui | Ridge: stone rows broken, grove variants, greyer ground. Azure 4-stone rows, stains, outcrops -> GFX-377/GFX-379. |
| SIM-120 | systems | Festival gifts on the card; names an open festival stall when only it sells the liked item. Lend-form gift -> SIM-126. |
| GFX-370 | world-ui | Techniques: wider list, one-line rows with level badge, section counts. Planner shot 18:10: reads well. |
| SIM-119 | systems | The hints player reads the short lend line in the quiet weeks (friend_tier2 0/10 -> 6/10). Seeds 8 (days 67-81) and 2 (52-63) left -> SIM-128. |
| SIM-110 | systems | Contest odds and preview rate the rival's final round (people dict), so the hints player prepares. Ladder re-measure -> SIM-124; balance -> QA-267. |
| C-482 | content | festival_likes for the marsh, forest and ridge friends (incl. C-487's Double Ninth likes). C-483's shortfall is the sim's lending policy -> after SIM-114. |
| C-487 | content | Landed inside C-482: Double Ninth festival_likes for Ye, Xuan, Saint Lan and Wen. |
| GFX-371 | world-ui | Spare field plain earth with furrows (no rim), square flagstone ring skipped under the pack tree, statue plinth box gone. Still a striped board -> GFX-375. |
| GFX-366 | world-ui | Winter crater snow bowl with rim stones, market winter earth (GroundCache 12), frozen orchid terraces. Stone rows -> GFX-373; market blobs and Summer -> GFX-374. |
| SIM-117 | systems | Six guidance tests assert exact lines (two intentional empties asserted). Unreachable guard at ~1816 -> SIM-119. |
| FEST-015 | systems | One contest per festival a year was already enforced; the calendar says "entered this year"; test Qingshi then Misty Forest. |
| GFX-368 | world-ui | Marsh: the dark squares were the Bog King's tracks (now webbed prints); mixed dead-tree groves; clean Reed Hall rim. Winter mud and tree -> GFX-374. |
| GFX-367 | world-ui | Walnut recolour of button/tab skins, cream WOOD_* text, `style_list_row` for shop/techniques/inventory. Navy rows, WOOD_DIM, other screens -> GFX-372. |
| SIM-116 | systems | Stretch finder counts sect steps (missions, lectures, contest rounds): contest-month stretches gone. Idle days 65-86 -> SIM-119. |
| GFX-365 | world-ui | Market pale ellipses were FriendAuras drawn off the feet, now centred; pack gravel as a second scree ground (GroundCache 11). Stronger gravel -> GFX-373. |
| C-490 | content | Double Ninth also on Azure Peak: festival square, climb text, lines for the five peak NPCs. Balance -> QA-267. |
| SIM-115 | systems | No code change needed (SIM-108 already passes the member's density); test: a Pavilion member at the hall gets the 2.2 chamber figure. |
| GFX-356b | world-ui | sprites.json `recolor {from, to}` bakes a recoloured copy; Blood Lotus women wear the Woman sheet in red. Shots -> QA-267. |
| SIM-113 | systems | The favor figure counts inside SHORT_HINT_CHARS; long names cut at a word. Tests that accept "" -> SIM-117. |
| C-488 | content | Blood Son trial_power_mult 0.65, Senior Steward 0.6: rank-2 gate odds blood 43, pavilion 57/36/19. Unexplained first-hour drift -> QA-267. |
| GFX-364 | world-ui | Journal, inventory and shop tabs go through UIStyle.style_tab. Planner screen shots: orange walls -> GFX-367; techniques layout -> GFX-370. |
| FEST-014 | systems | Missed-festival line skips unreachable festivals; npcs.json `festival_likes` (Elder Mo, Xiao Ling). Balance -> QA-267. |
| PERF-045 | systems | First gear quick-rates probes, fully rates the best 2; item-source index. Fallen Star cold card 448 -> 157 ms. Balance -> QA-267. |
| GFX-360b | world-ui | Spare field a 3x3 soil bed with grass rim, shrine statue dark on a plinth, at most 2 pebbles by a tree. Frame look, pink-tree stones -> GFX-371. |
| SIM-112 | systems | Hints sim finds the teaching choice whatever its wording: style learned 10/10 (was 5), friend_tier2 6/10. Contest-month stretches -> SIM-116. |
| GFX-359c | world-ui | WOOD_HIGHLIGHT/GOOD/DIM text colours (>= 4.5:1 on the planks) for coloured button text. Planner shots: palette too loud -> GFX-367. |
| FEST-013 | systems | Festivals start one instance per listed region (same dates); non-festivals keep one random region. One contest a year per festival -> FEST-015 checks it. |
| GFX-363 | world-ui | Deep Woods undergrowth, trail and signpost; Herb Valley `glade` look; Mossy Clearing moss and flower ring. Autumn/Winter -> GFX-369. |
| GFX-362 | world-ui | Bog Pond Shore gets a mooring post with flag at the jetty; Rotting Boardwalk exit draws planks to the map edge; every fishing place touches water. Winter marsh shots -> QA-266. |
| C-486 | content | Double Ninth at Myriad Peaks Ridge (month 9): wine, cake, dogwood stalls, a climb, two encounters, ridge friends' lines. Missed-festival line for players who can't reach the ridge -> FEST-014; Azure Peak too -> C-490. |
| GFX-361 | world-ui | Festival red/gold arcs gone; Envoy Hall court packed earth; Vault Seal a carved rune stone; Waterfall Cave falling-water strip. Pale ellipses at the market -> GFX-365; festival/waterfall shots -> QA-266. |
| SIM-111 | systems | A locked teacher shows its favor gap (favor 12/20); usable sources rank first; other-region test asserts the line. Sim policy + balance run -> SIM-114. |
| SECT-068 | systems | First lecture in each sect hands out a one-time lesson note (`lecture.first_gift`); the lecture hint names it. Baseline refreshed. |
| GFX-360 | world-ui | Part: shrine rubble now grey stones and a fallen post, spare field furrows, lily pads not on a grid, fewer stones at the square tree. Rest -> GFX-360b. |
| PERF-044b | systems | Cold tables in PERF-042-result.md: Fallen Star cold card 448 ms (target < 300 missed). Fixes -> PERF-045. |
| GFX-359b | world-ui | Cause: the HUD CanvasLayer broke Theme inheritance; `UIStyle.install_default_theme()` merges the wood theme into ThemeDB. Reviewer: tabs use the plain plank. Text contrast -> GFX-359c; other screens -> GFX-364. |
| C-485 | content | Inner-contest power_mults retuned (~0.5-0.7); 4 of 6 rank-2 seeds win an inner contest within two years. More seeds and later rounds -> C-489. |
| SECT-069 | systems | Daily gate-odds probe (`tests/sim/gate_odds.gd`); median rank-2 odds at both gates: azure 30, blood 79, pavilion 99 (SECT-066-result.md). Tuning -> C-488. |
| GFX-358 | world-ui | Azure Peak and the ridge mix seeded rocky-dirt patches into the scree ground; left/right cliff edges vary. Summer/Winter shots -> QA-266. |
| GFX-349d | world-ui | Herb beds on earth with tufts, cave abodes as pack cave mouths, Old Well a stone ring, shrine statue opaque, Envoy court earth. Waterfall piece and leftovers -> GFX-361; shots -> QA-265. |
| SECT-067 | systems | `trial_power_mult` 0.5 on all three rank-2 examiners: 6/6 seeds that make rank 1 make rank 2 in 5 years. Per-sect band and both-gates odds -> SECT-069. |
| GFX-357 | world-ui | Stone groups stagger (never 3 in a line), terrace risers get small ledge stones, Cloud-Sword Cave a pack cave mound. Shots -> QA-265. |
| SIM-104b | systems | Landed SIM-104's duty-on-the-road fix (duty line when route home + 1 >= days left) and refreshed the whole baseline. Re-measure -> QA-265. |
| GFX-359 | world-ui | Wood 9-slice skins for buttons, tabs and scrollbar. Planner shots: not visible on any rendered screen -> GFX-359b. |
| SIM-109 | systems | Hints sim earns the clinic money before treating; `--injury-report` adds multiplier and outcomes. Tables owed -> QA-265. |
| GFX-354b | world-ui | Winter tufts/flowers halved, only beside trees, stones or the map edge, none near paths or doors; drifts follow soil scale. Shots -> QA-265. |
| C-478 | content | Qingming also at the Withered Bone Marsh, the Lantern Festival also in the Misty Forest; Lan and Pu lantern lines. Gift lines -> C-482; ridge festival -> C-486. |
| SIM-108 | systems | `best_qi_in_region` uses the member's effective density, so the hall chamber shows on the card. Balance run skipped -> SIM-104b. |
| GFX-356 | world-ui | Female sect robes: Azure (Woman sheet), Pavilion (Princess sheet); Blood Lotus keeps the male red sheet -> GFX-356b; shots -> QA-262. |
| WU-722 | world-ui | Village book friend cards show "Acquaintance -> Friend 21/40" and a bar (Folk.favor_progress). Shot -> QA-262. |
| GFX-353 | world-ui | Duel stage river in pack water tiles (icy in Winter), pool tinted; lantern stays procedural (no pack lamp). |
| SECT-065 | systems | Validator rejects a sect whose hall elder is also its examiner unless `one_elder`; missing examiner falls back to the hall elder. |
| PERF-044 | systems | Part 1: `_untried_hint` gated and memoised (miss == scan == hit test). Cold tables and combat-hint dedupe -> PERF-044b. |
| GFX-349c | world-ui | Part 1: arrival signpost beside the name plate, Pure Lotus Isle earth blob with tufts, Vault Seal stone tablet, no range rings. Cave, Envoy slab, Herb Patch -> GFX-349d. |
| SECT-066 | systems | `--ladder-report` with both gates: examiner rated 0 at Foundation Early in every sect (SECT-066-result.md); `trial_power_mult` per rank (data 1.0). Tuning -> SECT-067; rank-1 misses -> SIM-110. |
| GFX-354 | world-ui | Qingshi Winter: short seeded field drifts, the spare field on brown earth. Winter decor clustering -> GFX-354b. |
| SIM-107 | systems | "Goal: Learn a fighting style" names the nearest usable source (teacher or manual, days, price) or the stones short; sim walks there. Locked-teacher figure -> SIM-111. |
| C-472 | content | Inner contest rounds are sect-styled stat copies (same stats). Inner contest tuning -> C-485. |
| WU-721 | world-ui | Three foods remapped to distinct pack icons, 20 shares get a baked `icon_tint`; no two icons share texture+region+tint. |
| SIM-106 | systems | `first_hour_presses.gd --empty-stretches`; 26 stretches in 10 seeds (SIM-106-result.md). Fixes -> SIM-107 (style teacher), C-483 (first friend), lecture note later. |
| GFX-348b | world-ui | Autumn/winter tufts, flowers and snow mounds for six regions; every decor key has a _winter variant or reason. Mounds read as litter -> GFX-354. |
| C-481 | content | Tao Huaijin (Core, Pavilion Appraiser) is the Pavilion examiner with trial/contest lines; Shen Wuya stays hall elder. Validation -> SECT-065. |
| GFX-351 | world-ui | Members walk in their sect's pack sheet (Azure blue, Blood Lotus red, Pavilion yellow) on world, stage and cards. Women's sheets -> GFX-356; shots -> GFX-356. |
| PERF-043 | systems | first_gear_hint rates each distinct stat block once (`Combat.rating_key`). Before/after ms, `_untried_hint` -> PERF-044. |
| GFX-349b | world-ui | Rift stone ring, Crystal Vein boulders with gems, Herb Patch earth rim. Arrival posts, isle, Waterfall Cave, Envoy slab -> GFX-349c. |
| GFX-352 | world-ui | Fields on TilesetFloor dirt with grass rim (reviewer fixed corner keys), pack crops, rail fence. Winter bars, spare field -> GFX-354; rented-plot shot -> QA-262. |
| SIM-105 | systems | Short friend lines keep the n/goal favor; home call names the region. Favor on the friend page -> WU-722. |
| PERF-042 | systems | `hint_cost.gd --cold`; cold card 35-432 ms (PERF-042-result.md), first_gear_hint chain -> PERF-043. |
| QA-263 | qa | Sect-year refreshed (C-477); no seed reaches rank 2 in 5 years, trial odds 0 at readiness (QA-263-result.md) -> SECT-066; injury report -> SIM-109. |
| SIM-103 | systems | `Guidance.cure_earning_hint`: "Earn N stones for the clinic: ..." for slowing injuries. Sim policy and injury report -> SIM-109. |
| WU-720 | world-ui | `Items.cure_tag`: treasury/shop rows that cure your injury sort first with a green "Cures your <injury>" line. Shot -> QA-262. |
| GFX-350 | world-ui | Duel stage stump, fence (TilesetVillageAbandoned) and pool (TilesetWater) props in pack art. River, lantern, pool tint -> GFX-353. |
| C-479 | content | Defeat lines for the 64 remaining foes (Core+, Nascent Soul+, trial puppets, spar bouts). |
| SECT-064 | systems | `hall_qi_density` per sect (Pavilion 2.2) for members at their hall; Pavilion first Foundation ~day 1000. Baseline refresh -> QA-263. |
| GFX-349 | world-ui | Part 1: Herb Patch pack tufts, Mossy Clearing small stone, Crater Vault Seal carved slab. Items 4-7 and new flat pieces -> GFX-349b. |
| QA-245 | qa | Lost-trial shot uses the real odds; Inner Disciple perks card shot. Hall/digest/journal shots -> QA-262. |
| GFX-348 | world-ui | Winter field soil keeps its earth under a cool tint; snowy decor stones in six regions. Fields read as decks -> GFX-352; seasonal decor and shots -> GFX-348b. |
| C-480 | content | Per-sect `elder_lines` on sect, trial and contest cards; Pavilion elders are Shen Wuya (Core). Separate examiner -> C-481, SECT-065. |
| SIM-102 | systems | A lend that raises favor no longer retires the sim's card line: tier-2 friend 10/10 seeds in all three starts (worst ~145 days). Visible progress -> SIM-105. |
| GFX-346 | world-ui | 32-px icon area (16-px pack icons at 2x), dimmed pack gear silhouettes in empty slots. Shared food icons -> WU-721. |
| WU-719 | world-ui | Join/report cards draw the sect's hall elder, the trial card the examiner, the contest the examiner as judge (sects.json `elders`). Card shots -> QA-262; elder lines -> C-480. |
| GFX-347 | world-ui | Qingshi fields, Tian's plot and Herb Slope on pack soil (snow in Winter), shrine altar is the pack guardian statue. Winter fields read as white paper -> GFX-348; shrine roof, lit-stage shot -> QA-262. |
| SIM-100 | systems | Pavilion hall is x1.32 qi vs Azure x3.75 (SIM-100-result.md); `--foundation-report`. Hall chamber -> SECT-064 (planner default). |
| C-477 | content | Meridian cure pills in all three sect treasuries (150/200 contribution) and the Star-Dew stall; heal 240/200 days. Balance and treasury shot -> QA-263. |
| C-476 | content | Rank 2 contribution x0.667 (azure 2000, blood 1650, pavilion 2350); reviewer refreshed sect year. 5-year rank-2 day -> QA-263. |
| GFX-345 | world-ui | Marsh stones at village size, peak terraces/ledges as pack stones, sect gate crossbeam. Crystal Vein, arrival post -> GFX-349. |
| GFX-344 | world-ui | Optional `look` on inheritance/meditation places with 13 pack sprites (reviewer: look test strict). Isle crop -> GFX-349; other shots -> QA-262. |
| FOUND-008 | systems | Qi Refining failure costs 15% qi and never injures (`failure_injury_chance`); worst first-hour QR1 day 46 -> 38. |
| GFX-343 | world-ui | Cave mound and ruins wall backdrops from the pack; `--fight-look` shot flag. River and props -> GFX-350. |
| GFX-335 | world-ui | Peaks: autumn pines and winter snow-capped boulders. Unsnowed decor stones/terraces, ridge/market shots -> GFX-348. |
| SIM-099 | systems | Misty's slow first stage is breakthrough luck (0.79 Pseudo-Root roll, 30-day retries); Foundation median 607 / worst 1000 printed. Gentler first gate -> FOUND-008. |
| C-457 | content | 42 more defeat lines (Qingshi to the ridge); 65 foes still without, Core+ and trial foes -> C-479. |
| C-475 | content | Every friend field filled for ten NPCs; Heng spars by blocking and teaching. Festivals outside three regions -> C-478. |
| SIM-101 | systems | Rank 1+ card lists the rank goal second and the sim does the best mission: Azure 5y contribution ~1000 -> 3000-3600 (SIM-101-result.md). Earn rate ~700-1000/yr -> C-476; duty-short months -> SIM-104. |
| WU-718 | world-ui | Contest arena name plate under the foe; bout results say "<Name>, <style>". Elder sheets in vignettes -> WU-719. |
| QA-261 | qa | test_decor_keepout: decor clear of places, paths and exits in six regions (all seasons); Qingshi square stones halved. |
| GFX-340 | world-ui | Pack stumps/cave/stone door/cleft/rift/seal/gate/pavilion for set pieces; village-size decor stones. One sprite per kind -> GFX-344; marsh boulders -> GFX-345; fallen star/open-rift shots -> QA-262. |
| GFX-342 | world-ui | Female pack sheet `player_f_*` and gendered pack faces on the sheet, creation, friend card and HUD chip (reviewer: duel stage and sect cards too). Shots owed -> QA-262. |
| SIM-098 | systems | Injury report in sect_year; "Or rest: healed in N." when the clinic is unaffordable. Sim earning the cure -> SIM-103; cure prices -> C-477. |
| GFX-341 | world-ui | Pack icons for the 11 missing icon kinds and 55 items; typo guard test. |
| GFX-338 | world-ui | Twelve named NPCs get their own pack sheet and face; no two share a sheet in a region. |
| WU-717 | world-ui | Sect vignettes, contest and trial arenas draw the pack player and sect disciple sheets at integer zoom. foe_name label -> WU-718; elder sheets, kneel pose noted. |
| SIM-095 | systems | Foundation sections match the baseline; hints median ~807 days (worst 1024), curious 1543 (SIM-095-result.md). Median print -> SIM-099. |
| SIM-097 | systems | No seed reaches sect rank 2 in 5 years: contribution 30-40% of the need, 7-28 missions (SIM-097-result.md). -> SIM-101, C-476, SIM-098 (injuries), SIM-100 (Pavilion Foundation). |
| GFX-339 | world-ui | Duel/encounter backdrops draw pack pines, reeds, crags, hills, roofs and props (haze-tinted, integer zoom). Marsh reeds shot, cave/ruin tiles -> GFX-343. |
| C-474 | content | Hermit Zhi and Brother Heng get every friend field and two lessons each (test_zhi_heng_friends). Heng spar lines -> C-475. |
| QA-260 | qa | Whole balance baseline refreshed after SIM-093 and C-473; moves explained (contest days, two new NPCs shift seeded rng). |
| GFX-337 | world-ui | Peaks: ghost L-trails and ledge bars gone, pack stones/tufts on terraces, decor rocks keep clear of stalls. Clearance test -> QA-261. |
| SIM-096 | systems | A Qi Refining disciple is never pointed at Myriad Peaks Ridge (test); seed 4 idle weeks are 5x-qi meditation, no better line. |
| SECT-063 | systems | Outer contest rounds are named fellow disciples (seeded per sect/year/round), stat copies, odds unchanged (reviewer: beasts keep their name). Bout "<Name>, <style>" -> WU-718. |
| SIM-094 | systems | Sim no longer idles on an unaffordable cure: Qingshi first stage worst 155 -> 69, marsh first friend worst 516 -> 62. Misty worst stage, tier-2 friends -> SIM-099, SIM-102. |
| GFX-336 | world-ui | Qingshi square: pack round tree and stones; marsh reeds use a pack tuft, dark mud patches lightened. Stones now too big -> GFX-340; placement test -> QA-261. |
| C-465 | content | `folk_role` may be a list of 2-4 trades; six regions list theirs (Farmer/Fisher/Weaver ...). |
| GFX-333 | world-ui | Parts 1-2: Deep Woods/Herb Valley draw seeded pack trees; quarry tailings draw pack stones. Marsh boulders, Tian's clump, reeds -> GFX-336; signpost stays 2x. |
| WU-716 | world-ui | Plates avoid place art (soft blocker); test: no plate covers >25% of place art, six regions. Confirmed in planner shots. |
| SIM-092 | systems | Seed 4 is slow from the weakest roots, not a thin region (SIM-092-result.md). pace_region and idle weeks -> SIM-096. |
| C-473 | content | Hermit Zhi (Azure Peak) and Brother Heng (Qingshi) in person, flag-aware dialogue, one errand each (reviewer: Zhi a Core cultivator). Friend fields -> C-474; sheets -> GFX-338. |
| WU-711 | world-ui | Plate-overlap test (WU-703 pass with long plates, six regions). Seasonal peaks shots -> GFX-335. |
| GUIDE-358 | systems | `contest_preview` + "Before the contest:" advice once per window; sim prepares. |
| SIM-093 | systems | Sim enters the contest; rank 1 median after joining: azure 393, blood 489 (1/3), pavilion 572 (1/3). Tuning -> C-472; rank 2 -> SIM-097; balance -> QA-260. |
| GFX-334 | world-ui | Crags/boulders as seeded pack-rock clusters at pixel scale, decor rocks capped, ridge outcrops replace spires. Stall clearance -> GFX-337. |
| GFX-332 | world-ui | Pack grass/flower decals on both peaks (Spring-Autumn). L-lines -> GFX-337; snow decals -> GFX-335. |
| SIM-084 | systems | Long sim weeks are season-task loops (31-84 d, gather far, festival at home), not back-and-forth; `season_walk` trace entries. Not filed: honest loop. |
| GFX-331 | world-ui | Named NPC sheets get `npc_<id>_attack/idle_<dir>`; the duel stage uses them. Named spar shot -> QA-259. |
| SIM-090 | systems | Sim walks hop by hop to buy the Foundation pill; first attempt median 718 -> 758 (pill trip). Seed 4 slow to QR7 -> SIM-092. |
| C-471 | content | Ghost ferryman is Ferryman Hui, mortal stays Kuang; Hermit Zhi, Brother Heng named. In person -> C-473. |
| C-464 | content | Pu teaches rain_cap_broth (reviewer: saves with the lesson already taught still know it). |
| GFX-328 | world-ui | Part 1: exits draw the pack wooden signpost. Parts 2-4 and a bigger sign -> GFX-333. |
| SECT-051 | systems | Ladder names the contest month, 20-day odds line, opening-day line (reviewer: one contest line that day). Prep advice -> GUIDE-358. |
| GFX-330 | world-ui | Peaks' crags, drift stones, cliff strips, edge pines from TilesetNature. Blobs, spires, other cliffs -> GFX-334; Autumn/Winter -> GFX-335. |
| WU-715 | world-ui | `goal_target` plate always drawn; Elder Mo's plate confirmed in the planner shot 18:10. |
| GUIDE-357 | systems | The qi pill buy line and the lifespan-manual remedy line name the keeper. |
| C-470 | content | Marsh Eel (QR, 0.8) roams the marsh; unused carp sprite id dropped; baseline rows. |
| SECT-050 | systems | Rank 1 is `by_contest` in all three sects; examiner foe removed. Sim never enters -> SIM-093; contest tuning -> C-472. |
| PERF-041 | world-ui | `pack_key` caches per-direction keys and compares look inputs field by field (not measured). |
| SIM-081 | systems | First-hour sections refreshed; medians unchanged. Worst first stage and late friend -> SIM-094; Foundation sections -> SIM-095. |
| WU-714 | world-ui | Spawn rect test covers Herb Slope, Meditation Rock, bounty board, recruitment hall, Headman Zhou at 1280x800/720; nothing moved. Elder Mo -> WU-715. |
| GFX-329 | world-ui | Pooled villager foes draw their pack sheet and strike frame on the duel stage. Named-NPC strike column and rest frame -> GFX-331. |
| GUIDE-356 | systems | Best-buy line and clinic heal line name the keeper (`Guidance.place_with_keeper`). Pill and remedy lines -> GUIDE-357. |
| GFX-327 | world-ui | Azure Peak and Myriad Peaks Ridge trees, groves and boulders from TilesetNature, four seasons. Cliffs, mounds, Autumn frost -> GFX-330. |
| C-469 | content | Named the recurring speaking folk in 16 encounters (Granny Shan, Ferryman Kuang, Old Ge ...). Ghost/mortal ferryman split and the rest -> C-471. |
| SIM-089 | systems | Sim heals far when the clinic here fails; seed 4 injury stretch gone. Seed 4 Foundation wait at 33% odds -> SIM-090. |
| GFX-326 | world-ui | Duel stage: people at one integer zoom, beasts sized from it, fallen bodies and Defeated plate inside the stage. Defeat/python shots -> QA-259. |
| PERF-040 | systems | Memos on qi_pill_offer_near, first_gear_hint, fighting_hint: repeat hints() 4-6 ms (was 18-85). Cold miss -> PERF-042. |
| WU-713 | world-ui | Pack facesets on the friend scene, thanks, letter, aid and meditation cards (`PortraitBox`, `Npc.face_for_id`). Shots -> QA-259. |
| C-009b | content | Young Mist Wolf (0.8) in forest_wolf, Mist Fox 0.7, Spear Deserter 0.75: QR3 first fights wolf 6% -> 53%, fox 1% -> 69%; baseline refreshed. Drift check -> QA-256. |
| LIFE-005 | systems | `lifespan_remedy`: a second card line under the urgent pace line naming one remedy (richer region, lifespan art, manual, longevity pill). |
| GFX-324 | world-ui | `beast_sheets`/`beast_by_enemy`: roamers and duel beasts from the pack. Duel scale -> GFX-326; person foes' strike frame -> GFX-329; unused carp/eel ids -> C-470; shots -> QA-259. |
| GFX-325 | world-ui | Marsh bare trees, dead groves and rocks from the pack; Misty Forest willows; `Scenery.grove_clear`. Reeds/bushes and the other placeholders -> GFX-328. |
| SIM-088 | systems | Hints player attempts the breakthrough and finishes the last layer's qi at QR7+: first Foundation median 973 -> 846 days (target met). Seed 4 injury stretch -> SIM-089. |
| LIFE-004 | systems | `Cultivation.pace_density/pace_region`: sheet and card both assume the richer of current and abode region. |
| QA-258 | qa | World test: no kept pack tree over a place, exit, landmark or path in Qingshi and Misty Forest, every season. Shots -> QA-259. |
| GFX-317 | world-ui | Qingshi at 1280x800 in four seasons: no day-1 named place under a HUD card; rect test. Herb Slope/Elder Mo -> WU-714. |
| WU-712 | world-ui | On ascension the epilogue waits for the tribulation/combat report to close. |
| C-468 | content | `keeper` names on every stall, shop and clinic (reviewer: the clinic label names the keeper). Encounter speakers -> C-469. |
| WORLD-009 | systems | Storm shelter picks use the rendezvous hash too. |
| GFX-323 | world-ui | `npc_allowed_sheets` allowlist (validated); all region and sect pools re-picked from it; look cache keyed on region/sect/adult. Beasts -> GFX-324. |
| GFX-318 | world-ui | `player_idle_<dir>` at rest and `player_attack_<dir>` in the duel lunge. People foes' strike frames -> GFX-324. |
| LIFE-003 | systems | `Cultivation.years_to_next_realm`/`outlives_lifespan`, sheet pace line, urgent card line. Density mismatch + length test -> LIFE-004. |
| GFX-319 | world-ui | Misty Forest trees, groves and rocks from TilesetNature by season. Willows, grove clearance -> GFX-325. |
| SIM-087 | systems | Sim skips season/festival walks at QR7+ when qi-short; first Foundation median 1149 -> 973 days (target 900). Seeds 4/6 -> SIM-088. |
| GFX-321 | world-ui | Facesets (scale 2) in the dialogue window and choice menu; `Sprites.faceset_for`. Friend cards -> WU-713. |
| GFX-322 | world-ui | `Scenery.tree_blockers/tree_clear` drop pack trees over places, exits, landmarks, paths; Meditation Rock label moved. World test + shots -> QA-258. |
| C-467 | content | Fourteen people on the map got personal names, role kept (Merchant Sun, Pedlar Feng, Clerk Han ...). Keepers and encounter folk -> C-468. |
| PERF-039 | systems | One-entry cache for the card's best-buy scan; hints() 23-68 ms after (was 27-94). The rest -> PERF-040. |
| GFX-320 | world-ui | Pack pools for the five other regions and the three sects; named sheets for Misty Forest and Azure Peak. Off-genre sheets and stale look cache -> GFX-323. |
| END-002 | world-ui | The epilogue screen on ascension and on loading an ascended save (reviewer: it now blocks the world). Report first -> WU-712. |
| WORLD-008 | systems | Villager haunts picked by rendezvous hash: a new place moves only the villagers who now prefer it. Storm shelters -> WORLD-009. |
| LIFE-002 | systems | Technique `lifespan_years` (0..50/level): body arts +1 yr/level, Evergreen Pine Breathing +3/level; the sheet shows it. Balance -> F-005d. |
| QA-257 | qa | Baseline refreshed after C-447 and F-005e (17 sections; root mod costs the Human-root sim ~10 points at Foundation). Seeds 1/9 short of Foundation -> F-005d. |
| NAME-001 | systems | `reserved_full_names` in data/names.json; generated and tournament names reroll famous protagonists. |
| WU-710 | world-ui | `--near-folk` shot flag; six regions rendered, no plate overlaps seen. Plate-overlap test -> WU-711. |
| GFX-005 | world-ui | Pack 9-slice panels (UIStyle.panel_style) and item icons by type and per item. Shop/1080p shots -> WU-711; pack font stays off (planner default). |
| END-001 | systems | Ascension ends the game (core): realms.json `ascension`, waves through Tribulation, `ascended` saved, `Epilogue.summary`, `EventBus.game_ended`. Screen -> END-002. |
| GUIDE-354 | systems | No card line twice: goal repeat dropped, practise gate, prep clause trimmed, far friend line length test. |
| GFX-004 | world-ui | Qingshi's people from the pack (`npc_pools`, named sheets). Other regions and sect robes -> GFX-320; facesets -> GFX-321. |
| F-005e | systems | Root grade `breakthrough_mod` (Heavenly +0.10 .. Pseudo -0.10) in every breakthrough chance; creation shows it (reviewer: doc comment moved). Balance -> QA-257. |
| GFX-003 | world-ui | Qingshi trees, rocks and cottages by season from the pack (`Sprites.for_place`). Overlaps -> GFX-322; Misty Forest -> GFX-319. |
| C-466 | content | Realm lifespans per the owner (Foundation 250, Core 800, Nascent Soul 3000 .. Tribulation 100000). Drift -> QA-257. |
| C-447 | content | Village Smithy in Qingshi with a 25-stone Wooden Practice Sword. Balance -> QA-257; haunt reshuffle -> WORLD-008. |
| GFX-002 | world-ui | The player from a Ninja Adventure sheet (`frame_axis: "y"`, pack credit). Idle, strike frames, robe band -> GFX-318. |
| SIM-086 | systems | The hints test player takes the pill line it is shown. Qi-short near the gate -> SIM-087. |
| SIM-085 | systems | `--stones` sim table and the best-buy card line (reviewer: length test over every region). Mixed baseline refresh -> QA-257. |
| C-463 | content | folk_role for every region (Farmer, Hawker, Herb Picker, Reed-Cutter, Stonecutter). Per-villager roles -> C-465. |
| SIM-076 | systems | Buy line: from Qi Refining 7 the card names the nearest merchant selling the Foundation pill (place, days, price) when the purse covers it. Sim side -> SIM-086. |
| C-461 | content | Carver Ku, a third deep friend in the marsh (reviewer: help-choice wording). Render -> WU-711. |
| GFX-315 | world-ui | Fallen Star Market earth gets seasonal grass tufts and flowers (GroundCache v9). Street trees -> dropped for pack art. |
| GFX-316 | world-ui | Myriad Peaks Ridge: dead tree in leaf in spring/summer, scree flower clumps and autumn moss. Renders not taken. |
| GUIDE-353 | systems | Part 1: no style line when no style is reachable and payable (old wording gone from the card). Parts 2-5 -> GUIDE-354. |
| WU-709 | world-ui | Part 1: marsh Scroll Seller stall moved below the boardwalk rail; azure/qingshi/misty shots checked. Rest -> WU-711. |
| PERF-038 | world-ui | Injuries line and companion chip built on first use; status panel 3.6-4.7 ms (target already met). Guide panel cost -> noted. |
| C-460 | content | Forager Pu, a third deep friend in Misty Forest (lines, birthday, lessons, likes, secret, two scenes). Lesson dish -> C-464. |
| C-462 | content | {villager} encounter text has no guessed he/him/his; test checks every string of such an encounter (reviewer finished the choice lines). |
| WU-707 | world-ui | Regions may set `folk_role`; Misty Forest's generated villagers read "Name (Forager)" up close. Other regions -> C-463, shot -> WU-709. |
| GFX-313 | world-ui | Myriad Peaks Ridge by season; green-month scree tinted toward moss (`GroundTiles.scree_moss_amount`). Dead tree, flowers -> GFX-316. |
| WU-706 | world-ui | Hunter Ma's day spots moved off the spawn, left of the Bounty Board; test keeps every Qingshi NPC 64 px from the spawn on day 1. |
| GFX-314 | world-ui | Misty Forest dead trees in leaf in spring/summer (`decor.lush_dead`), fuller snowy crowns; unbuilt jetty posts are weathered stumps. Renders -> WU-709. |
| WU-708 | world-ui | A lost delve card's title is in the danger colour. Other shots -> WU-709. |
| SIM-083 | systems | `tests/sim/odds_calibration.gd`: 60 rated-vs-real rows, one off by 11 (noise); the HUD rating tracks real fights, no fix needed. |
| GUIDE-352 | systems | A far season task names its region and road days on every card form (`SeasonTasks.road_days`). Renders -> WU-709. |
| GUIDE-351 | systems | `style_source`: the no-style line names a held manual, a teacher, or an affordable shop within 2 days with price; style named in the fight tip (reviewer: uses the shop's real price). Rest -> GUIDE-353. |
| C-459 | content | Charcoal Burner's Stall (forest) and Corpse Peddler's Skiff (marsh) sell 40-90 stone pills, armor and a manual; baseline refreshed. Spending check -> SIM-085. |
| GUIDE-350 | systems | The open-realm line names floor 1's guardian and rating; below the delve gate it gives the quickest tip. Render + style name in the tip -> WU-708, GUIDE-351. |
| SIM-082 | systems | `--trips` lists every leg, `--window-trace`; the sim's delve and season walks no longer double back (longest step 114 -> 77 days, Foundation attempt median 1179). Seeds 2/4/6 -> SIM-084. |
| GFX-312 | world-ui | Misty Forest by season; spring tint scales with ground darkness (`GroundTiles.spring_tint_amount`). Dead trees -> GFX-314. |
| WU-705 | world-ui | Part 1: duel figures x2 when they fit the band, shop list follows focus, `--shop-last`. Shots + lost delve card -> WU-708. |
| GUIDE-349 | systems | Until a first Friend the make-a-friend line takes the card's last free hint slot; names the far villager with region and trip. Length test -> GUIDE-351. |
| GUIDE-348 | systems | Part 1: the trip-home line keeps the season item when cut. Parts 2-3 (style line, practise gate) -> GUIDE-351. |
| QA-254 | qa | First-hour baseline refreshed after SIM-079/SIM-080, every moved line explained. Bounty-hunter drop -> QA-255. |
| WU-703 | world-ui | One last plate pass (`_clear_own_faces`): a plate never covers its owner or another plate (reviewer: nor the player, seated figures, great beasts). Other shots -> WU-709. |
| GFX-311 | world-ui | Marsh ponds tinted by season; about half the bare trees keep amber twigs in autumn. |
| SIM-080 | systems | `--friend-trace`; the sim takes the 1-day lend errand after week actions: first Friend median 1147 -> 123 days. Card slot + seed 4 -> GUIDE-349. |
| SIM-079 | systems | The sim delves Verdant Remnant floor 1 (`should_delve`): cleared in 3/6 seeds. Baseline -> QA-254; 97-day walk -> SIM-082; odds -> SIM-083, GUIDE-350. |
| SIM-078 | systems | Body-art goal names the treasury claim or a merchant; the sim follows it (`--body-trace`). Trips legs -> SIM-082. |
| PERF-037 | world-ui | JournalScreen builds only the Today page on open, other pages on first show. Status panel -> PERF-038. |
| WU-704 | world-ui | `--shop=<place>` shot; Cloud-Stair Pedlar rendered; unaffordable prices grey. Armor row below the fold -> WU-705. |
| WU-702 | world-ui | `--combat-lose` shot; the defeated player's tag in the loss colour. Delve loss card, small figures -> WU-705. |
| C-458 | content | 8 once-only seasonal Misty Forest encounters, 2 per season. |
| C-454 | content | 8 once-only seasonal marsh encounters, 2 per season (ferryman's villager_favor dropped). |
| SIM-077 | systems | The sim's season pass waits for the first technique: first technique median day 27 -> 10. First season task 17 -> 20, first friend ~1420 days -> SIM-080/SIM-081. |
| C-456 | content | Cloud-Stair Pedlar sells a qi pill, Iron Scale Armor and Stone Skin manual (max 120); sim learns a style at Azure Peak. Practise-line + first friend -> GUIDE-348, SIM-080; other regions -> C-459. |
| GFX-309 | world-ui | Marsh by season rendered; Bog Pond Shore plate below the jetty. Scroll Seller plate, winter stack -> WU-703; pond hue + autumn trees -> GFX-311. |
| GFX-310 | world-ui | Azure Peak gate has crossbeams and a roof ridge; Orchid Terraces change by season. |
| WU-699 | world-ui | Parts 1-3: jetty plate on the bank, shifted plates clamped, sect-mate plate in the hall clamped. Azure right-edge stack + renders -> WU-703. |
| GUIDE-347 | systems | Home line reads "Home to Qingshi (3d): Spring task: <item>". Planner shot: Azure Peak Winter still drops the item -> GUIDE-348. |
| GUIDE-346 | systems | Treasury goal shows the balance (64/200), names the mission place under half, "Claim X now" when full. Stale-run numbers -> SIM-080. |
| WU-701 | world-ui | First screen at 1280x800 did not reproduce on main; log panel pinned in HUD.occupied_rects by a test. |
| C-449 | content | Verdant Remnant entry 10 -> 6 stones. Sim never delves, so floor target unmeasured -> SIM-079. |
| SIM-075 | systems | Longest stretch now ends on any activity: 63-94 days over seeds 1-6 (firsts-only 307-443 printed beside it). |
| PERF-036 | world-ui | Warm switch HUD phase 23-31 ms (target 20 missed); hud_parts.gd times the parts; journal first open 133 ms -> PERF-037. |
| GUIDE-345 | systems | A sect member at their hall with 20+ days of the season left (Qingshi in reach) sees the season-task line after duties and breakthroughs. |
| SIM-074 | systems | `--early` week trace; first technique median day 27 (target 24); seed 6 idles 190 days at Azure Peak with 400-540 stones and nothing to buy -> GUIDE-346, C-456, SIM-077. |
| GFX-308 | world-ui | Azure Peak by season: spring grass greener, the frozen Cloud-Stream keeps a dark bank line. Gate post and Orchid Terraces -> GFX-310. |
| WU-700 | world-ui | Combat report log fits its text (no empty band); the beaten beast lies on its side. Qingshi and lost-fight renders -> WU-702. |
| C-455 | content | Optional `defeat_line` for 35 foes of Qingshi, Misty Forest, Azure Peak and the marsh. Other regions' foes -> C-457. |
| SIM-073 | systems | `--foundation-trace`; a breakthrough you can attempt ranks below the urgent block. Seeds 2/5 earlier; median ~1490 (target 900) -> SIM-076. |
| C-453 | content | 12 once-only seasonal mountain encounters (3 per season), small rewards. |
| GUIDE-344 | systems | The home line's season item fits the card's 84-char budget; a season reason needs the season to outlast the road. Planner shot: Misty Forest Spring still reads "Spring task" with no item -> GUIDE-347. |
| WU-698 | world-ui | Unplaced person plates hidden, HUD panel rects grown 8 px. Planner shot Qingshi Spring 1280x800: Hunter Ma's plate still drawn faded under the player -> WU-701. |
| SIM-072 | systems | `--stale` flag: a standing "Goal: Claim Manual ... (200 contribution)" heads the card 40+ days -> GUIDE-346. |
| C-441 | content | Dropped: C-406 found every named Qingshi NPC with lend_lines already has welcome_home and home_news lines. |
| GUIDE-340 | systems | No core code moves a friend out of their home region; pinned with a test. Seed 1 still repeats idle home trips -> GUIDE-344. |
| PERF-035 | world-ui | Dialogue, encounter, combat report and pause menu built on first use (numbers unmeasured -> PERF-036). |
| SIM-068 | systems | First hour re-measured: presses unchanged; first technique 24 -> 27, first Foundation attempt 797 -> 1484 (SIM-067 walks) -> SIM-073/SIM-074. |
| C-452 | content | Season task texts are verb + count + item (<= 32 chars); validation rejects > 40. |
| GFX-307 | world-ui | Gold diamonds are Creation Artifact anchor markers; offset capped near the art; F1 Exploring explains them. |
| GFX-306 | world-ui | Scenery.spread_dead_trees: no clump of bare trees in the summer forest. |
| SIM-071 | systems | Winter perch 3/6 = sect members at Azure Peak; lend line 0 refused (weekly sampler can't see it). -> GUIDE-345. |
| GUIDE-343 | systems | season_task_short keeps the fish and drops the repeated place; one lend-days count. |
| GFX-305 | world-ui | Jetty landmarks drawn after the pond (the four stages now look different); --no-labels shot flag; winter shots looked at. |
| SIM-070 | systems | Quiet stretches still 111-187 days (meditation inside fell to 24-62); measure counts firsts only -> SIM-075. |
| WU-695 | world-ui | Year-end letter and card fit at both sizes for three sects; --reported needed (label follow-ups -> WU-699). |
| C-406 | content | call_lines (2 each) on all 19 named NPCs, posted after the tea line. |
| GUIDE-337 | systems | The thin-defence line names a far market's body manual only when you can learn it and pay for it. |
| PERF-034 | world-ui | 18 rare HUD cards built on first use; warm-switch HUD phase 39-55 -> 22-29 ms (rest -> PERF-035). |
| WU-697 | world-ui | Shop header: season prices on their own line, stones right-aligned; creation hints wrap to two lines (renders -> GFX-305). |
| GFX-304 | world-ui | Part 1: Fisher Pei stands on the pond bank; no villager haunt inside a pond (jetty stages unseen -> GFX-305). |
| C-451 | content | Misty Pond Jetty bites Ice Perch in winter; winter boar weight in Misty Forest 5 -> 8 of 14 (winter_perch 3/6 -> SIM-071). |
| GUIDE-342 | systems | One count and one ellipsis ("…") on the season line; the two cut helpers merged. |
| WU-696 | world-ui | Name plates clamped 8 px inside the screen with their marks; villager labels off realm entrances; gate board below the post. |
| GUIDE-341 | systems | No lend line while the weekly cooldown runs; "lend X a hand tomorrow" when it ends tomorrow (measure -> SIM-071). |
| GFX-302 | world-ui | Spring and summer beyond the village rendered; long season items drop their "for ..." tail (forest card -> GUIDE-343, bare trees -> GFX-306). |
| WU-694 | world-ui | `--season-tasks` shots are in season; the "<Season> task here" line reaches the real card; label clamp margin 8 px. |
| GUIDE-338 | systems | One season line on the card (`Guidance.one_season_line`, shared by HUD and sim); it names the place. |
| GUIDE-339 | systems | In a quiet meditating stretch the best company line is lifted to rank 2. |
| GFX-303 | world-ui | Beast labels avoid ponds and their own figure; shot script gains --crop/--zoom. |
| PERF-033 | world-ui | Villager label clearing on region switch is cheaper (npc haunts 18-24 -> 12-15 ms); warm switch still 50-70 ms. |
| WU-691 | world-ui | First ten minutes rendered at 1280x720; season line no longer ends on an article. |
| SIM-067 | systems | The hints player walks to season-task places and fights roamers; year-1 tasks 3/6 or better. |
| SIM-069 | systems | Seed 4's working year traced (docs/specs/SIM-037-result.md). |
| C-450 | content | 17 once-only seasonal village/forest encounters for Qi Refining. |
| GUIDE-336 | systems | A catch/gather season task done in another region reads "<Season> task here" there; no trip home for it. |
| SIM-066 | systems | The congratulate line leads the card on arrival in the friend's region, so home trips for it land. |
| SIM-064 | systems | Year two re-measured: year-2 season task 4/6 (met); no 90-day dead stretch 0/6 (missed; -> GUIDE-339, SIM-069). |
| WU-692 | world-ui | The card's season line keeps its place (full text); place labels stay off merchant stalls. |
| WU-693 | world-ui | `SeasonMarkers.names_for` marks catch/gather places one road from Qingshi (Misty Pond Jetty in summer). |
| GFX-301 | world-ui | Larger summer pads clear of the jetty and labels; winter snow rim on the real bank; stronger name plates; jetty rail at stages 2-3. |
| WU-690 | world-ui | WinterSnow, GroundDetail and AutumnLeaves layouts cached per region+season; warm switch still 56-95 ms (-> PERF-033). |
| C-443 | content | Each sect's year-end gathering in its own voice; ten sect-mates bring their own `year_end_lines`. |
| GUIDE-334 | systems | A long season task is cut at a word so the set payout and the (n/m) progress still fit 150 chars; arrival card count line tested. |
| GFX-299 | world-ui | azure_peak, misty_forest and the marsh in Winter and Autumn looked at; season lines cut at a word (`Guidance.cut_at_word`). |
| GUIDE-335 | systems | The next-floor line of an open, delved realm leads the card; --floor-trace measures the window. |
| SIM-065 | systems | --trips lists every 5+ day trip in year 2; a home_call that did nothing waits 45 days (sim). |
| GFX-300 | world-ui | Summer touches: lotus pads and flowers on ponds, tall grass by fences, sunflowers by houses, a sun-bleached road. |
| WU-688 | world-ui | `--focus=jetty --near` uses the data rect; jetty, Meditation Rock label and winter breath anchor looked at. |
| C-448 | content | Test only: the Misty Forest wild boar already roams in every season (`in_season` is the fat-beast marker); low autumn/winter hunts are a sim-player gap (-> SIM-067). |
| GUIDE-332 | systems | After the first craft and realm the quiet slot offers a style teacher, selling crafted goods, or a friend's company. |
| SIM-062 | systems | The hints test player runs the season-task pass weekly; "first winter season task" counts only this winter. |
| WU-689 | world-ui | Part 1: `HudScript.shorten_season_line` keeps the place when the card shortens a season line (part 2 and the real-card path -> WU-692). |
| C-437 | content | Superseded by C-448 (planner 2026-12-01 12:10): the worker's Den Wolf swap (de59967) fails on current main, the Den Wolf is Deadly for a newcomer (test_year_one_tasks), and SIM-047 shows the real blocker is that no Wild Boar roams near Qingshi in autumn and winter. |
| WU-687 | world-ui | --journal-today shot at 1280x720/800: the Today page fits and scrolls; no fixes needed. |
| GFX-298 | world-ui | Autumn leaf clumps under canopies and fences; small ground detail (tufts, pebbles, flowers, stalks) on open grass. |
| WU-686 | world-ui | The jetty sits on the pond shore; a place label over a villager drops below its place; the [E] chip avoids villager labels (renders -> WU-688). |
| GFX-297 | world-ui | Winter road banks have gaps and no bright edge line; yards are snow-dusted (breath anchor, azure_peak -> WU-688, GFX-299). |
| WU-685 | world-ui | The journal's Today page lists open friend requests and crafting orders under "Asked of you". |
| GUIDE-331 | systems | The season task line says what the set pays when 1 task or <= 20 days are left (truncation -> GUIDE-334). |
| SIM-056 | systems | Year 2 measured: 100+ day meditation stretches, no season task recorded (-> SIM-062), no crafted item sold, second floor rare (-> GUIDE-332, GUIDE-335). |
| SIM-060 | systems | --hint-rank prints each seed's top 10 card lines; the style-teacher, tea and lend lines never rank 1-2 (-> GUIDE-332). |
| SIM-061 | systems | The --firsts test player delivers friend requests and travels for first gear; neither line shows in year 1 (friend asks are bottleneck-gated; first gear waits on C-447). |
| SEASON-028 | systems | Away from Qingshi, an open catch/gather season task or a contest whose festival is near is named with the road days home (sim steps -> SIM-062). |
| WU-684 | world-ui | The [E] chip and winter rendered at 1280x720/800; the arrival banner no longer overlaps the status card (Jetty chip over Fisher Pei's label -> WU-686). |
| GUIDE-329 | systems | A player with an empty weapon/armour slot hears of a grade-1 piece sold within 2 days, with the fight odds before and after (none near Qingshi -> C-447, blocked). |
| GUIDE-330 | systems | An open friend's request stays on the Next steps card each day with where to get the item and days left. |
| GFX-296 | world-ui | Leaf litter under autumn trees and leaf drifts at fences and road edges (subtle -> GFX-298). |
| WU-683 | world-ui | Journal season tasks: "n of m done, d days left", done rows dimmed, the row the card names highlighted (render -> WU-687). |
| GUIDE-328 | systems | A Qi Refining player with no fighting style facing a hard season hunt, bounty or trial sees the style line second. |
| SEASON-027 | systems | Every season-task kind is tested to count; sim fixes bring year-1 spring and summer sets to 5/6 seeds (autumn/winter -> C-437, SEASON-028). |
| GUIDE-327 | systems | A crafter with no in-rank recipe hears of the nearest recipe seller or teacher (unreachable with shipped data). |
| GFX-295 | world-ui | Winter road banks ragged and continuous, snow patches varied and clustered, dimmed labels keep their plate. |
| GFX-294 | world-ui | Winter breath puffs, brighter winter windows, chimney smoke only in Autumn/Winter. |
| WU-675 | world-ui | Labels and the prompt looked at (1280x720): no place label cut or hidden; the [E] chip near a target still unrendered (-> WU-684). |
| SIM-058 | systems | The --firsts test player acts on friend lines: congratulation, shared meditation and a friend joining the sect now happen in 3-5 of 6 seeds. |
| SIM-059 | systems | --newcomer-report: no seed has a style, gear or talisman on day 200; seed 6 was injured, seed 4 cultivates slowly (weak roots). |
| GFX-293 | world-ui | Winter snow drifts against houses, fences and roads, snow patches and frosted pond rims (WinterSnow.layout). |
| WU-682 | world-ui | Home-task, delve and sect status cards looked at; the delve band draws the realm's entrance art. |
| WU-681 | world-ui | One season-task line on the card and the arrival card: 'Season task (n/m this winter): ...'. |
| SIM-057 | systems | The --firsts test player attends the year-end gathering, delves fair floors, crafts and works season tasks; year-end now day ~340 in 6/6. |
| GUIDE-324 | systems | A far style teacher also offers the manual sold in the region; the manual leads when affordable. |
| WU-680 | world-ui | Shot pass: Blood Lotus year-end, marsh rift and contest-month journal looked at; azure_peak load times measured (no region over budget). |
| SIM-052 | systems | Winter measured: year-end gathering and winter season task never in 6/6 seeds because the sim player has no action for them (-> SIM-057); winter dead stretches over 30 days in every seed. |
| GUIDE-326 | systems | The coming-up line names the next floor of a delved, still-open realm with its odds and days left. |
| C-446 | content | Garden Wolf power_mult 0.55 -> 0.75: floor 1 is a real fight (53-78 in 3 seeds). |
| GUIDE-325 | systems | Shared NOTICE_DAYS for the rift label and coming-up line; open realms rank by days left; home-trip flags only on travel arrival. |
| GFX-291 | world-ui | Each secret realm look gets its own light tint and motif; the delve card band draws the same light. |
| WU-679 | world-ui | A rival who takes the floor gets a delve card ("<Rival> claims the floor before you", try again tomorrow). |
| WU-678 | world-ui | The Qingshi arrival card leads with the open season task; --home-task shot flag. |
| GFX-292 | world-ui | Status card: portrait chip, realm-tinted pill, realm-tinted qi bar that pulses when full, age on the date row. |
| GUIDE-323 | systems | While no craft has been made, the quiet line names where to gather the first missing ingredient of a known recipe (part a). |
| SECT-062 | systems | The sect-ask line names where the errand goods are gathered or sold, with the seller's next open day. |
| C-445 | content | Verdant Remnant floor 1 is a weaker Verdant Wolf (0.55, non-lethal); floors 2/3 get realm-only foes; floor 1 now >= 40 in 6/6 seeds on day 200. |
| GUIDE-322 | systems | The coming-up line names a secret realm that admits you within 14 days, or that is open now with no floor cleared. |
| GUIDE-321 | systems | A first-year disciple with no fighting style is pointed to a teacher or manual instead of an empty "Practise" line. |
| WU-677 | world-ui | DelveCard: floor text, guardian duel end pose, loot, qi or injury and the next guardian with odds after each delve. |
| GFX-290 | world-ui | Year-end lantern posts inset inside the court and off other places. |
| GUIDE-320 | systems | One trip home per season; the Season task line leads the card for 21 days after arriving in Qingshi. |
| GFX-289 | world-ui | An open rift shows a light column and motes, its label shows days left, and the HUD rift line sits on its own line. |
| WU-672 | world-ui | Shot pass: azure_peak, misty_forest realm-open, journal-sect and contest cards looked at; `--day=<n>` shot flag. |
| GUIDE-319 | systems | tests/unit/test_card_order.gd pins the Next steps order; the invite candidate's "Grow closer" now ranks above the sect-mate sitting line. |
| SIM-053 | systems | First year measured after GUIDE-318: the home call makes the test player travel 100-205 days a year with 0/18 season tasks (-> GUIDE-320). |
| WU-674 | world-ui | The lecture mat and seats avoid other places; the --lecture-day and --friend-realm shots frame the lecture and the friend. |
| WU-673 | world-ui | Season leaf markers are larger and pulse; the --season-tasks shot shows the season line. |
| GUIDE-318 | systems | With no season task done this year, the home-call line names the first open catch/gather task all season. |
| SECT-061 | systems | The coming-up line names the lecture only when nothing bigger is near; the gathering, outing and contest wake a long meditation. |
| WU-676 | world-ui | The calendar legend and captions name the year-end gathering clearly and put the important event first. |
| QA-193 | qa | Village forage re-measured after C-293 (1.63 stones/day) and the armor-loot sales swing explained as rng. |
| GFX-288 | world-ui | Year-end lanterns enlarged with a warm halo; rendered in every sect hall. |
| SIM-054 | systems | Day-200 odds against the Verdant Remnant guardians: floor 1 fair in only 1 of 6 seeds (-> C-445). |
| C-442 | content | Sect errand goods (sword oil, beast blood, marsh bone, ledger paper) sold where each sect lives; asks use them. |
| GUIDE-313 | systems | Until the first season task of the year is done the Season task line ranks 2nd, and a task no Qingshi place serves names the nearest region that does. |
| QA-252 | world-ui | Render pass of the friend aid/thanks, season tasks, friend realm and lecture-day cards (report only; follow-ups -> WU-673/WU-674). |
| WU-671 | world-ui | The calendar lists the year-end gathering and autumn outing; the Coming-up line carries the calendar key and opens on that day. |
| GFX-287 | world-ui | The [E] chip tries beside the label and just above the target before the bottom-centre spot, and never lands on a figure. |
| GUIDE-317 | systems | The Practise line prefers the fighting style you last won a fight with (CharacterData.last_style). |
| SECT-060 | systems | The year-end gathering waits until a new disciple has reported to the hall (entry, card line and coming-up line). |
| GFX-286 | world-ui | A place label the edge clamp cannot fit on screen is hidden or lifted above its art instead of printing half off the bottom. |
| GUIDE-315 | systems | "Grow closer" targets the friend whose only missing condition for joining your sect is favor, and says so. |
| SECT-059 | systems | Next steps name what is coming within 60 days (gathering, outing, contest, lecture, season set, birthday, secret realm) when the card is quiet. |
| GFX-285 | world-ui | Red lanterns and the friend guests in the hall courtyard while the year-end gathering is open. |
| GUIDE-316 | systems | The Practise line counts only fighting styles; a cultivation method no longer hides it. |
| WU-670 | world-ui | The trial-lost card shows its advice once; contest cards checked at 1280x800. |
| GFX-283 | world-ui | World labels keep a gap off every HUD panel. |
| WU-669 | world-ui | The year-end gathering card (text, contribution, each friend present) and its shots. |
| C-444 | content | Verdant Remnant first opens on days 200-260 of year 1 (new optional offset_days). |
| GFX-284 | world-ui | The [E] prompt falls back beside the label or to the bottom centre, never on you or your follower. |
| GFX-282 | world-ui | Scree side paths bend in a short jog from the road to the door. |
| SECT-058 | systems | Each sect holds a one-day year-end gathering at its home hall (contribution, favor with sect-mate friends present). |
| GUIDE-312 | systems | Next steps say what the friend who would join your sect is still waiting for. |
| GUIDE-314 | systems | Every disciple gets a "Practise" line until a fighting style reaches level 2. |
| GFX-281 | world-ui | The [E] prompt chip avoids the player and the friend walking behind. |
| WU-668 | world-ui | The notice letter shows the writer's figure; the companion shot walks round a corner. |
| QA-247 | world-ui | Shot flags --practice-level and --reported; new sect cards rendered and checked. |
| WU-667 | world-ui | Gamepad focus audit of the outing, notice letter and friend cards. |
| GFX-279 | world-ui | Azure Peak and the ridge get outcrops, alpine grass, flowers and side paths. |
| GFX-280 | world-ui | A friend who comes along walks behind you in the world. |
| FOLK-062 | systems | Friends at Acquaintance+ have small monthly news (a technique, a harvest, a rank) you can congratulate. |
| C-440 | content | Friends say a line of their own after a spar. |
| SIM-049 | systems | First year measured with the HUD-following test player: no friend joins, no season task, no craft or practice level. |
| GFX-278 | world-ui | Person labels keep off every other person, contest and drill figures included. |
| SECT-057 | systems | The day out with a sect-mate only goes to places within 2 road days (else the home region) and costs the road both ways. |
| GUIDE-311 | systems | Next steps say "Invite <name> to your sect" when a friend would be accepted. |
| WU-665 | world-ui | The second friend-meditation request is kept, the outing notice shows the senior sect member, and outing card items have gamepad captions. |
| GUIDE-309 | systems | Next steps suggest a craft or an open secret realm in the quiet months; the sim measures first craft, realm and request. |
| C-439 | content | Each sect has its own favors a sect-mate friend may ask (Azure Cloud, Blood Lotus, Pavilion). |
| SIM-051 | systems | docs/balance_baseline.txt refreshed on main (folds QA-253). |
| WU-663 | world-ui | The day out with a sect-mate gets the outing card ("A day in <region> with <name>"). |
| GFX-277 | world-ui | The outing party (disciples, packs, pennant) waits at the gate while the outing window is open. |
| SIM-050 | systems | Short hints keep their verb ("Spar with <name>"); the test player acts on spar, outing and day-out lines. First spar 6/6 by day 124. |
| C-438 | content | Ten sect-mate friends speak their own line on the outing and the day out. |
| GUIDE-310 | systems | Once the lecture is routine, a never-done friend/spar/home/practice line takes its card slot. |
| WU-662 | world-ui | Shot pass on markers and labels (no fixes; Follow-ups became GFX-278). |
| RV-020 | systems | The outing clears any encounter, threat or story its exploration roll opened before returning. |
| WU-659 | world-ui | Outing summary card: region, days, items, foes, contribution, the sect-mate's face and line. |
| WU-661 | world-ui | The outing notice opens as a letter with "Join the outing" or "Travel to the hall". |
| FOLK-061 | systems | Once per 90 days a sect-mate friend at the hall explores the next outing region with you for a day (+3 favor, fights beside you); Next steps line and hall entry. |
| SECT-056 | systems | The outing's days are the real road both ways plus the stay; unreachable regions skipped; `EventBus.outing_finished(summary)`. |
| WU-660 | world-ui | Focusing a journal row's button scrolls the whole row into view (friend news whole at 1280x720). |
| GFX-276 | world-ui | Winter snow caps every roof kind in every building style, sect halls with gold ridges included; eave drips. |
| GFX-275 | world-ui | Seated lecture figures and the mate's name strip block place labels (LabelLayout.resolve). |
| SIM-048 | systems | The hints test player acts only on `Guidance.visible_next_steps` (the HUD card); goal/hunt/season lines moved into Guidance and shared with the HUD. |
| GUIDE-308 | systems | Away from Qingshi, an open catch/gather season task served by a place here shows as "Season task for Qingshi: ... at the <place>". |
| WU-658 | world-ui | GoalMarker falls back to a jade bobbing marker over the place the first Next steps line names; edge arrow above the key bar. |
| SIM-046 | systems | `--hints-at=D,D` for `--firsts` prints the full Next steps list on those days; third first-year measurement in SIM-037-result.md. |
| QA-240 | world-ui | The default shot run's combat_report no longer shows the Azure Cloud join card; exit 134 at teardown is an engine/xvfb crash, not project code. |
| C-436 | content | `meditation_lines` on 18 named friends, picked by Folk.meditation_line, shown on the seated-together card. |
| QA-253 | qa | Folded into SIM-051 (never picked up by QA). |
| SECT-055 | systems | A yearly 5-day sect outing for outer disciples (sects.json `outing`): notice 14 days ahead, Next steps line, hall entry, one exploration roll, +15 contribution, favor for a sect-mate friend. |
| FOLK-060 | systems | A sect-mate friend at the hall may make the month's request from family.json `sect_mate_asks` (sect_mate_chance 0.5), source "sect_mate". |
| QA-249 | world-ui | Morning cards (bs_*, realm stage, failed breakthrough, own news, sect trial, contest journal) rendered at 1280x800/720: nothing clipped. |
| GFX-274 | world-ui | "Guide marker" setting and Guidance.hint_place; the first-hint badge hides within 48 px. Bobbing marker and edge arrow left for WU-658. |
| WU-657 | world-ui | LogFace caches head textures by npc id + look hash; journal friend-news rows and the friend-news letter show the face. |
| SIM-047 | systems | Season task hint names contest and sell_wanted tasks; --firsts prints a per-task season table; blockers recorded for C-437. |
| C-435 | content | Ten friends reply to a congratulatory letter in their own voice (`letter_thanks_lines`). |
| GUIDE-307 | systems | Home call, sect-mate sitting line and a nearly closed Write-to line rank right after the urgent block; --hint-rank in the sim. |
| GUIDE-306 | systems | First-spar line moved into the friends block: first spar never -> day 128-309 in 6/6 seeds. |
| WU-655 | world-ui | Morning shot pass at 1280x800/720; --friend-news-far flag; tiered hall roofs snow on every tier. |
| GFX-273 | world-ui | Scenery.label_bands measures labels with the real label font. |
| WU-653 | world-ui | Each "Friends' news" journal row for a friend in another region has a "Send congratulations" button. |
| GUIDE-305 | systems | After the first stage goal, Next steps name the next sect rank as the second half-year's goal (sect_rank_goal_hint). |
| SIM-045 | systems | The hints sim takes the "Meditate beside" sect-mate line after a 1-day errand: first shared meditation 0/6 -> 5/6 (days 201-212). |
| C-433 | content | Named Qingshi friends greet you home in their own voice (welcome_home_lines); reviewer: only friends still living in Qingshi. |
| GFX-272 | world-ui | Lecture rows within 200 px of the map's bottom edge move beside the hall; the mate's label clears the mat. |
| WU-654 | world-ui | The log faces rendered and checked at 1280x800/720. |
| FOLK-059 | systems | A friend's news can be answered by letter from another region for 2 favor (send_congratulations, "Write to" hint). |
| SIM-044 | systems | The hints sim takes a season "Home to Qingshi" line before the weekly errands: first trip home 2/6 -> 6/6 (days 82-90); full season set still 0/6. |
| WU-651 | world-ui | A sect-mate seated at the lecture is drawn once: their walking NPC is hidden while the scene is staged. |
| WU-652 | world-ui | A home-news letter has a "Travel home (N days)" button. |
| C-434 | content | lecture_mate_lines for the remaining named friends who can join a sect. |
| C-430 | content | Friends who joined your sect greet you with sect_mate_lines. |
| SIM-041 | systems | --firsts re-measured: first Friend 117 (was 151), practice level 234 (was never); trip home 2/6 only after day 350; congratulation, full season set, shared meditation never; 80-97 day dead stretch at days ~220-358. |
| WU-650 | world-ui | EventBus.post takes an optional npc_id; the HUD log and the message log show that villager's small face. |
| GUIDE-304 | systems | Leaving Qingshi by any road (travel, respawn, anchor) notes home_left_day; the home season line shows days left. |
| SIM-043 | systems | The hints sim hunts the season's beast (reviewer fixed the line match); no change: no hunt task reached fair odds with catch/gather done. |
| GFX-271 | world-ui | Decor keeps clear of place-label bands (Scenery.label_bands); the season leaf marker floats above the name label. |
| GFX-270 | world-ui | Hip roofs carry snow in snowy regions in winter. |
| SIM-042 | systems | The sim never practised (line shown but never acted on); sim branch added: first practice level 6/6, median day 234. |
| C-432 | content | lecture_mate_lines for ten friends: a sect-mate at the lecture speaks in their own voice. |
| GUIDE-303 | systems | The home call sits right after the sect block and breakthrough line; the sim follows GUIDE-301's qi goal. |
| WU-648 | world-ui | Lecture mat and rows move beside the hall when the front rows would sit within 72 px of the map's bottom edge. |
| GUIDE-302 | systems | The home call also names an open hunt season task rated 40+ in 100 (Guidance.open_hunt_rating). |
| WU-647 | world-ui | A sect-mate friend who attends sits in the lecture's front row with their name label. |
| SECT-054 | systems | A living friend in your sect attends the monthly lecture beside you: +3 favor and a line (Sects.lecture_mate). |
| GUIDE-301 | systems | Next steps show a qi goal ("Goal: Qi Refining Nth Layer in about N days at <place>") when the next layer is 30+ days away. |
| WU-645 | world-ui | The world map badges Qingshi while you are away and says what waits there. |
| C-431 | content | Year-one hunt tasks retargeted to foes a first-year cultivator can beat. |
| WU-646 | world-ui | The letter card rendered and centred; a "keep letters quiet" setting. |
| GFX-269 | world-ui | Qingshi's ground, trees and roofs turn in autumn and winter. |
| FOLK-058 | systems | Lending a hand lifts favor to first_bond_favor (7) below Friend; dead friends' queued thanks pruned. |
| SIM-040 | systems | Sim goes home on "Home to Qingshi (" ; home_call.max_route_days 8 -> 12; new firsts rows; trip home 1/6, line ranks too low. |
| GFX-268 | world-ui | Fallen Star Market: the Crater Vault Seal moved clear of the Envoy Hall strip. |
| WU-644 | world-ui | Back in Qingshi after 30+ days away, the arrival banner says what waits there. |
| SIM-039 | systems | --firsts re-measured: practice loop gone, first Friend 6/6 (~day 150); congratulation, full season set 0/6; the sim never goes home. |
| GFX-267 | world-ui | Myriad Treasure's Envoy Hall gets its sect court and gate; a lantern moved clear of the gate board. |
| C-429 | content | Qingshi villagers' home-news letters in their own voice. |
| FOLK-057 | systems | The "Become friends" gift line only names someone in this region, so the hall's lend-a-hand line shows; first Friend 6/6 seeds. |
| GUIDE-300 | systems | The season-task line shows an open hunt task with its odds and the days left in the season. |
| GFX-266 | world-ui | Azure Peak's steward moved clear of the edge; Myriad Peaks Ridge ground lifted and given pines. |
| WU-643 | world-ui | A friend's letter opens a parchment card with the writer, the text and any request. |
| GUIDE-299 | systems | Next steps call a sect disciple home to Qingshi when home has news; one-time home-news letters. |
| C-428 | content | Friend aid and thanks gifts priced to fit the help (no 20-stone Foundation aid). |
| GUIDE-298 | systems | The sim no longer trains for the trial every week; the practice-loop dead stretch is gone. |
| WU-642 | world-ui | A friend's thanks gift opens a card with the gift and their line. |
| WU-638 | world-ui | The Sect page lists the sect-mates you know. |
| SIM-038 | systems | --firsts re-measured: technique day 15, lecture day 48, Acquaintance day 16; Friend, congratulation, shared meditation, season set still never; days 68-200 dead. |
| GFX-265 | world-ui | Four other start regions rendered; the marsh fixed (workbench clear of the sign, NPC spot moved, a new bog pool). |
| FOLK-056 | systems | A friend whose aided breakthrough succeeds sends a thanks gift (friend_aid.thanks_items, +3 favor); EventBus.friend_thanks. |
| GUIDE-297 | systems | The open lecture line stays in the first 2 at or near the hall; first lecture median day 48 (13-16 days after joining). |
| C-427 | content | friend_aid.aid_items: three items per target realm (Foundation and Core), from 20 to 3000 stones. |
| WU-641 | world-ui | Lecture day at the hall: the elder on a mat, seated disciples, a bell, "Lecture today" on arrival; --lecture-day shot flag. |
| GUIDE-296 | systems | Guidance.season_task_hint: an open catch/gather season task served in Qingshi shows 4th in Next steps; first single task day 24 in 6/6. |
| WU-640 | world-ui | RiseColumn and ConfettiPuff honour reduce_motion; a name label dims over a place label unless you stand near it; --reduce-motion flag. |
| WU-639 | world-ui | Dim leaf markers over the Qingshi place serving each open season task; HUD "Spring tasks n/m" line; --season-tasks shot flag. |
| GUIDE-295 | systems | Sim gap: --firsts turns on weekly_extras so the hints player follows the style line; first technique day 15 in 6/6 seeds. |
| FOLK-055 | systems | Invite a sect-less cultivating friend (favor 60+) into your sect (rank 1+); they move to its home region as an outer disciple. |
| WU-637 | world-ui | FriendAidCard: the first greeting after a friend asks for aid shows both figures, the item and "I have it" / "Later". |
| QA-251 | qa | test_zz_contest_data_guard checks the shared contest defs equal a fresh load after the contest tests. |
| C-426 | content | Friends outside Qingshi (Lan, Hei, Yun, Bai, Qian, Hua, Gu) get their own congrats replies and breakthrough/wedding news lines. |
| GUIDE-294 | systems | Next steps name congratulating a friend with fresh news and meditating beside a cultivating friend; the hints sim acts on both (6/6 seeds meditate together). |
| FOLK-054 | systems | A Friend (favor 40+) at a realm bottleneck asks once for an aid item (family.json friend_aid.aid_items); giving it adds favor and a one-use breakthrough bonus. |
| QA-250 | qa | Balance baseline regenerated on bd2052c (1691 lines in 26 of 38 sections; causes listed per section, not bisected). |
| GFX-264 | world-ui | FriendAura: a soft root-coloured glow under named villagers at Qi Refining+, a rim at Foundation+; --friend-realm shot flag. |
| WU-635 | world-ui | Meditate with a friend opens FriendMeditationCard (both seated under a night sky) before the time skip; --friend-meditation shot flag. |
| SIM-037 | systems | --firsts in simulate_first_hour.gd and docs/specs/SIM-037-result.md: five firsts never happen in 6 months; dead stretches days 0-45 and 60-90. |
| FOLK-053 | systems | Friends' missed realm news is caught up the day favor reaches 40 (friend_news_realm saved); 1 queued and congratulated in 6/6 seeds (was 0). |
| C-424 | content | own_news_lines (qi_start, breakthrough) for all 17 cultivating named NPCs, in their own voices. |
| WU-631 | world-ui | Place labels dim to 35% under a greeting bubble (LabelFade.covered_alpha). |
| WU-634 | world-ui | Village book cards show a cultivating friend's realm and a 'Has news' star while their news is fresh. |
| SECT-053 | systems | Trial prep advises a meal only when you hold, know or can buy one, shows on the first day and weekly; the sect_year sim prepares armor and a meal. |
| WU-633 | world-ui | The Sect page shows an outer contest record line for rank-2+ players beside the inner one. |
| GUIDE-293 | systems | Friends' fresh own news is listed under the journal's Opportunities with days left. |
| GFX-261 | world-ui | Inner-contest months stage a gold-trimmed platform with elder spectators beside the hall (Sects.staged_contest). |
| SIM-036 | systems | No change: Xiao Ling begins Qi Refining by day 365 in 6/6 seeds (but her news is never queued: FOLK-053). |
| C-425 | content | Elder Mo, Xiao Ling, Hunter Ma and Fisher Pei answer congratulations in their own words (congrats_reply). |
| GFX-262 | world-ui | A friend's breakthrough plays a light column over their figure when they stand in your region (EventBus.friend_rose). |
| FOLK-052 | systems | Meditate beside a Qi Refining friend at favor 40+: 7 days, +10% qi, +2 favor, every 14 days; refused at a bottleneck (reviewer fix). |
| SECT-052 | systems | Outer and inner contests keep separate entry years and records (SAVE_VERSION 2, v2 fixture). |
| FOLK-051 | systems | Expired own news shows no bubble; congratulate favor respects the gift cap; tests/sim/own_news.gd measures friends rising. |
| WU-632 | world-ui | The breakthrough window centres its stage and scrolls its body (fit_height), so it fits at 1280x720. |
| C-419 | content | Qingshi friends say their own line when you break through or marry (news_lines breakthrough/wedding). |
| WU-627 | world-ui | The journal Sect page shows a muted contest record (best round, champion count) once the player has entered a contest. |
| GFX-258 | world-ui | The breakthrough window gets a BreakthroughStage header (seated player, night sky, root-coloured qi motes, heart-vision ghost) and a skippable ~1.4 s success flash or failure burst. |
| C-421 | content | Elder Mo, Xiao Ling, Hunter Ma and Fisher Pei react to a demonic sect join, demonic promotion and contest wins (news_lines contest/contest_demonic). |
| FOLK-050 | systems | Named friends who begin Qi Refining or break through off screen queue their own news (saved friend_news): log line, bubble, their own line, one-time Congratulate (+3 favor). |
| SECT-051 | systems | From half the rank contribution while odds < 50, a weekly "Prepare for the <rank> trial (now <word>, N in 100)" hint and a TrialPreview row on the Sect page. |
| GFX-260 | world-ui | The realm card gets a risen BreakthroughStage pose; a failed gate opens a staged Breakthrough Failed card (qi lost, injury, lessons). |
| WU-629 | world-ui | A friend's own news shows a rising-star bubble; Congratulate is listed first and opens a face-to-face FriendSceneCard. |
| SIM-035 | systems | sect_year --ladder-report over 730 days: no run reaches rank 2 or an inner contest; rank-2 contribution ready only on day 636-666 in 3/9 runs with trial odds 0. |
| WU-630 | world-ui | The trial card lists up to two Prepare rows (main gap, armor, meal) sharing one Prepare tag with the Sect page preview. |
| SECT-049 | systems | Sects.contest_check returns reason codes; contest_line switches on them; contest tests edit a copy of the shared def. |
| C-412 | content | Four more taught home meals from Peddler Hei, Hermit Gu, Broker Shen and Sage Wen, each with a teaching line and a liker. |
| SECT-045 | systems | Ranks 2+ have their own yearly inner-sect contest (optional `inner_contest` block: own month, Foundation-level foes, ~3x prizes). |
| GFX-256 | world-ui | Winning every contest round adds a champion card: the player alone on the platform, banners, cheering crowd, petals, prize total. |
| GUIDE-292 | systems | An open lecture within reach ranks second in the hints; first rogue lecture 4/10 seeds (day 174) -> 10/10 (day 103). |
| GFX-257 | world-ui | Sect page goals draw pixel tick boxes; the duplicate "Earn N contribution" row is dropped. |
| WU-624 | world-ui | The lost-trial card names the lesson learned; the trial card shows "Lessons from N tries: examiner -X%". |
| SECT-048 | systems | Contest record: life stats, a Sect Champion milestone, `contest_record` on the character and an epilogue line. |
| SECT-047 | systems | `sect_year.gd --duty-report`; the rank-1 duty shortfall was the sim (it skipped the covering mission): Pavilion 6/6 short -> 0/6. |
| WU-626 | world-ui | The HUD goal row keeps the whole compacted goal whenever two rows hold it. |
| WU-625 | world-ui | Fisher Pei at the Village Pond Jetty (C-405's data); villager stands follow a tested label-clearance rule. |
| SECT-046 | systems | Each lost promotion trial makes that examiner 6% weaker next time (cap 18%, reset at promotion); 6/9 first promotions by day 180 not met (odds gap). |
| SIM-034 | systems | No change needed: hints-only quiet stretches over 1095 days are at most 57 days (target <= 90), measured in SECT-045's run. |
| WU-622 | world-ui | Sect page: the duty line turns green when met; not-ready missions grouped by their first blocker. |
| WU-618 | world-ui | Sect page: a "Rise to <next rank>" panel lists the next rank's goals, done or not; `--sect-rank` works on the journal shot. |
| GFX-255 | world-ui | The contest stage stands on the court or open ground beside the hall, clear of labels; refreshes when the month turns. |
| SIM-033 | systems | Rogue lecture hint names the hall; sim fixes: first style 0/10 -> 10/10 (day 23), lecture 0/10 -> 4/10 (day 174). |
| C-423 | content | Two free rank-0 chores per first-year sect (each sect has >= 4). |
| GFX-254 | world-ui | ContestArena on the contest card: platform, banners, spectators, you vs the round's foe, won/lost poses. |
| SIM-032 | systems | quiet_stretches counts trial-training weeks as new; longest stretches unchanged (seed 4: 109 days). |
| C-411 | content | Friend scenes at favor 40/60 for the eight Azure Peak and ridge friends; three cheap gifts. |
| WU-611 | world-ui | The sect contest card: round ladder, prizes and first-bout odds; each bout tells its result on a card. |
| SECT-042 | systems | Rank-1 goal rows (perk, tier mission, realm, next contribution) read from sects.json (review: lifetime rows rank-1 only). |
| WU-619 | world-ui | Lecture, monthly duty and the contest month on the calendar, with a dawn reminder on contest day. |
| SECT-043 | systems | Contest odds measured and tuned per round (power_mults); leaving and rejoining cannot enter twice a year. |
| FOLK-049 | systems | Winning every contest round queues "contest" friend news (demonic fallback). |
| SIM-031 | systems | rogue_season.gd: the rogue's first 180 days measured (no style, no lecture in any seed). |
| GFX-252 | world-ui | Rank trim (silver/gold/jade) on the player sprite; --sect-rank shot flag. |
| GFX-253 | world-ui | A contest stage (platform, banners, sparring disciples) at the sect hall during the contest month. |
| SECT-041 | systems | Sim takes ready missions before the friend line; 4/9 seeds at rank 1 by day ~180, now trial-limited. |
| SECT-044 | systems | The player's rival fights the contest's last round when in the same sect; win or lose moves grudge/favor. |
| WU-621 | world-ui | The Sect page's This month panel shows the contest: month, open now, or why barred. |
| WU-620 | world-ui | The contest card names your rival in the final round; landed 5408efb alongside GFX-254. |
| SECT-038 | systems | Yearly outer-sect contest: bouts in order until a loss, each win pays contribution and stones (review: prize promotions announced). |
| WU-615 | world-ui | Friend news really queues in play (start-region fallback); Xiao Ling opens her talk with it. |
| FOLK-048 | systems | Demonic sect news uses <kind>_demonic lines; has_pending follows the rogue rule. |
| GUIDE-291 | systems | Hints player acts on "Learn your first technique: ask <teacher> (free)" (sim fix; 0 unactionable weeks). |
| QA-246 | qa | Audit: e937e6f reverted nothing else; WU-612 and GFX-250 are on main. |
| GFX-251 | world-ui | Charcoal Burner's Stall moved to the road verge east of the bridge, label clear. |
| WU-616 | world-ui | Lost trial card names the real next rank and says lost; arena shows the player kneeling. |
| SIM-030 | systems | Hints player trains while the trial is Close and attempts it at >= 60 in 100; --trial-log. |
| WU-617 | world-ui | Practice sessions show level and days to the next; a level-up opens a small card. |
| GFX-249 | world-ui | A villager with pending news shows a red banner bubble until you talk to them; --news shot flag. |
| GUIDE-290 | systems | quiet_stretches.gd counts favor tiers, friend scenes and lectures as new (longest stretches unchanged: not a missing hint). |
| WU-612 | world-ui | The trial card returns to the board or hall menu; a friend's news is the dialogue's opening line. |
| GFX-250 | world-ui | SectVignette and TrialArena at 2x with PixelFigure people and per-sect props. |
| SECT-039 | systems | Lectures lead hints in the hall region, rank-1 contribution 300/250/300, rank-0 missions x1.5, softer rank-1 examiners (first promotion day 245-350). |
| SECT-040 | systems | Sects.trial_advice names the biggest gap; used in the lost-trial log, the card and guidance. |
| WU-613 | world-ui | Journal Sect page: tab focus follows the page, ready missions under Missions, one Treasury block. |
| FOLK-047 | systems | FolkNews breakthrough (Foundation and up) and wedding kinds with {realm}/{spouse}. |
| SIM-029 | systems | sect_year.gd prints the day each sect goal row completes; every row completes in every seed. |
| C-417 | content | Misty Forest Charcoal Burner's Stall sells Manual: Iron Fist and food; every start region has a local style. |
| WU-614 | world-ui | A lost promotion trial opens a TrialCard result mode (examiner, what you lacked, injury, odds now). |
| WU-610 | world-ui | The journal Sect page shows a rank progress bar, the trial foe, priced treasury rows and the first ready missions. |
| SECT-037 | systems | Joining marks the sect home explored, the home arrival line posts at join, the bottleneck line only when qi was capped. |
| GFX-247 | world-ui | Lin and Gui work spots clear of plates, --member shot flag, the Pavilion court drills (drill_sect_id). |
| GFX-248 | world-ui | The lecture card hall drawn at 2x with PixelFigure elder, disciples and player. |
| SECT-036 | systems | Part 1: the report line leads the Goal row for an unreported member; hints player lecture/trial branches (balance half -> SECT-039). |
| C-418 | content | Elder Mo, Xiao Ling and Hunter Ma have their own sect_join/promotion news lines. |
| WU-609 | world-ui | The rank trial opens a TrialCard: examiner, odds in words and N in 100, never-lethal line, perks; Not yet focused under 30 in 100. |
| GFX-246 | world-ui | Join, report and promotion sect cards open with a code-drawn vignette in the sect colour (SectVignette). |
| WU-608 | world-ui | The hall menu opens with a "Sect overview" row (journal Sect page, B back to the hall); month-end stipend posts become one digest row. |
| SIM-028 | systems | `tests/sim/sect_year.gd` + balance "sect year" section: no sect reaches rank 1 in year 1, report ~200 days late, 0 lectures (-> SECT-036). |
| FOLK-046 | systems | Friends (favor >= 40) in the start region react once to your sect join or promotion (FolkNews, `folk_news`, npcs.json `news_lines`). |
| SECT-035 | systems | A "sect" goal ladder (report, lecture, mission, rank 1) for members before Foundation, with a Sect goals block and the hall focus marker. |
| WU-607 | world-ui | Sect banner on the map at the home region, "Home of"/"Report at" in the details, one home arrival line; `--map-sect=`. |
| GFX-244 | world-ui | Blossom Crack label below its sprite, Hunter Ma's work spot clears the bounty board (Azure/marsh plates -> GFX-247). |
| SECT-034 | systems | Promotion summary names perks and the trial foe; lecture "open this month (Nd left)"; report hint leads; chore giver name shrinks by words. |
| GFX-243 | world-ui | Court drills flank the hall where the south band is shallow (Azure 2+4, Blood Lotus 4 flanking); the Pavilion's hall has no sect key (-> GFX-247). |
| WU-606 | world-ui | The monthly lecture is a moment: SectCard lecture mode with a hall vignette, the elder's line, qi or bottleneck, insight; `--sect-lecture=`. |
| GUIDE-289 | systems | The hints player reports at the hall; longest quiet stretch 79 -> 54 days (2 of 6 seeds <= 45; tea weeks remain, -> GUIDE-290). |
| WU-605 | world-ui | A Sect tab in the journal for members: banner header, This month card, rank ladder; `--journal-sect`. |
| PERF-030 | systems | Dropped (FOLK-046 run): profile_labels mean ~0.14 ms is already inside budget; a partial re-resolve risks layout changes. |
| GFX-234 | world-ui | Market and Qingshi close-ups rendered (market arrival, lend Hua, Qingshi labels, Old Monster Gui's scene); nothing to fix; `--friend-scene=<id>[,<favor>]`. |
| C-416 | content | Gifts for the last three: Hua likes Talisman Paper, Xue Cicada Shell, Lin Azure Pine Needle; every villager with drop_by_lines can give something. |
| FOLK-045 | systems | Drop-by gifts prefer the friend's work yield (rng-free); optional `{item}` token in drop_by lines, validated. |
| SECT-033 | systems | `Sects.ladder` and `Sects.month_status`: the sect at a glance as data (no UI). Lecture says "today" while unattended -> SECT-034. |
| WU-604 | world-ui | Sect cards queue as moments; a welcome card after reporting (steward line, items with icons, 4 hall services from `Guidance.hall_services`). Blood Lotus card rendered by the planner: fits. |
| GFX-242 | world-ui | Azure Peak plates clear: Lin by the forge, Bai east of the court, physician label nudged. "ask Qiu" names a steward off screen -> SECT-034. |
| GUIDE-286 | systems | Outside Qingshi the first-technique goal names the local teacher ("ask <Name> (free)"); the hints player takes it. Presses not measured -> QA-244. |
| SECT-032 | systems | Reporting at the hall: `welcome` per sect, `Sects.needs_report/report`, `GameState.report_to_sect`, `sect_reported`, hall option and hint. Sim has no report branch -> SECT-034. |
| GFX-241 | world-ui | Disciples drill on the sect court (`court_drill`, CourtDrill node, none in rain/festival). Azure one row; marsh/Pavilion courts too small -> GFX-243. |
| RV-SECT031 | systems | Every sect promotion (deeds, dialogue, letters, missions) emits `sect_promoted` once, via GameState's announced rank. |
| WU-603 | world-ui | A promotion card (rank, new perks, next rank); the reviewer queued it behind the mission board. "Next rank: a trial awaits" names no foe -> SECT-034. |
| GUIDE-287 | systems | A sect member or Qi Refining player no longer reads "Talk to Elder Mo" (past_elder_mo); sworn_tend_line skips family. |
| WU-601 | world-ui | The oath, tend and gift-left moments queue (FIFO) behind open screens and play one at a time. |
| GFX-238 | world-ui | Sworn friends get a red cord on the People card and a red knot before their world name; not rendered (shot flag shows Close friend) -> QA-243. |
| SECT-031 | systems | EventBus.sect_joined/sect_promoted, one _post_promotion(), Guidance.sect_welcome, Sects.promotion_summary; effects-driven promotions miss the signal -> RV-SECT031. |
| WU-602 | world-ui | Joining a sect shows a centred card: banner, rank, home, duty, perks, first step; opens over the hall menu -> WU-604. |
| C-414 | content | Five start regions get a dialogue first teacher; marsh and market stalls sell the Iron Fist manual; Misty Forest still has no local style -> C-417. |
| SIM-026 | systems | The hints player buys what a craft needs from a seller within 3 days; baseline not refreshed -> QA-244. |
| GFX-240 | world-ui | Qingshi jetty label moved off the pond (label_offset), Hooded Stranger nudged, the [E] chip avoids other places' sprites. |
| GUIDE-288 | systems | An owned treasury manual says "Study it from your bag"; the sim reads it; seed 1 longest stretch 63 days. |
| WU-594 | world-ui | A Close friend's People card names the road to Sworn friend: tea until favor 80, then the birthday gift (with its date). |
| FOLK-043 | systems | A Sworn friend in the region you arrive in halves your injuries once per 90 days (stable-hash line, no rng). |
| GFX-235 | world-ui | Reaching Sworn friend plays a 3 s staged oath (incense burner, bows, smoke, card); figures are flat blocks -> GFX-236. |
| WU-595 | world-ui | The goal chevron sits above the marked person's name plate; names keep off the player; [E] prompt vs place label not fixed -> WU-597. |
| GUIDE-285 | systems | Elder Mo goals and hints show only when Qingshi is within 3 days; other starts get their next reachable goal; no local first-method teacher outside Qingshi -> C-414. |
| FOLK-042 | systems | Cause found (sim missed the 14-day birthday window, birthday line ranked low, cheap liked gift too small); birthday_min_gain 10 rule; Sworn friend now reached in 7-10/10 seeds of every start (median day 178-431). |
| GFX-233 | world-ui | The tier-up shot shows the tier-up (banner, hearts); the banner icon pulses when the friend is off screen; --tier-up-far flag. |
| C-407 | content | Every start-region villager likes something buyable or gatherable nearby (Saint Lan gains Cliff Edelweiss). |
| GUIDE-280 | systems | Partial: quiet_stretches --weeks names the pattern (5-month peak cultivation, one weekly line repeated) and a 'You have never been to X' hint; longest stretches unchanged -> SIM-025. |
| WU-593 | world-ui | People cards count down to a friend's birthday ('Birthday in N days: a liked gift counts double'); the calendar day notes the double gift. |
| FOLK-040 | systems | Partial: the first liked birthday gift goes past the gift cap to favor 90, with a birthday hint the sim follows; Sworn friend still 0/10 -> FOLK-042. |
| WU-591 | world-ui | Name labels avoid the full 40 px sprite, so names sit above heads in every start (checked on the ridge and Azure Peak). |
| GFX-231 | world-ui | Rising hearts at 2x with a pop; tea pair seated a table apart; tier-up shot still shows the wrong banner -> GFX-233. |
| WU-592 | world-ui | People cards wrap every line inside the card; lesson line shortened to "Has a lesson for you". |
| GUIDE-284 | systems | Elder Mo lines get whole short forms, the dangling-word guard grows, "(opens at Core Formation)" kept whole; unreachable ridge goal -> GUIDE-285. |
| SIM-024 | systems | Six-start friendship table (close_friend, sworn_friend, first_lesson, first_friend_scene); sworn never, no friend scenes on ridge/Azure. |
| FOLK-041 | systems | Close friends in your region may leave a gift once a month (their yield or a cheap like) with a line; rng use -> RV-FOLK041. |
| PERF-031 | world-ui | All HUD modals build on first use, none on travel; timings not measured (-> QA-242). |
| GFX-232 | world-ui | Withered Bone Marsh's lower-left gets bog pools and dead trees; market/lend/friend-scene shots -> GFX-234. |
| GFX-230 | world-ui | The other five starts looked at: marsh, ridge and Azure Peak decor made fuller (data only); labels on benches -> WU-591, marsh lower-left -> GFX-232. |
| C-410 | content | Friend scenes at favor 40 and 60 for seven forest, marsh and market villagers, with three cheap local gifts. |
| C-409 | content | A Cloud-Stair Pedlar on Azure Peak sells the Iron Fist manual for 15: first technique median day 136 -> 7. |
| WU-588 | world-ui | People cards show what to do next with each person (Folk.next_step): tea, lend, likes, next tier. |
| WU-590 | world-ui | Place labels also avoid named villagers' and the player's bodies (move up/down, else fade). |
| GUIDE-283 | systems | Grow closer and tea hints get short forms; the short-hint fallback never ends inside a name or on a dangling word. |
| WU-589 | world-ui | Tea and tier-up shots staged right; named villagers (Elder Mo, Hunter Ma) now cross friendship tiers with hearts and a banner. |
| FOLK-039 | systems | Partial: sworn_friend milestone in the hints sim; 0/10 seeds reach it (gifts cap at 50, tea at 80) -> FOLK-040. |
| GFX-229 | world-ui | Work-prop vignettes drawn at 1.5x the figure's pixel scale (WorkProps.prop_scale). |
| WU-586 | world-ui | Next steps that never clip: investigated, nothing clipped in the --tea shot; regression test that the cut matches the label's real wrapping. |
| FOLK-038 | systems | Favor that names the next friendship step: Family.favor_progress_for names the next folk tier for villagers who cannot be courted. |
| GFX-227 | world-ui | A tier-up you can't miss: 7x6 pixel hearts rise above the name strip, a "<name>: <tier>" banner with the hearts icon. |
| GUIDE-281 | systems | A first technique on the ridge start: the Pedlar sells a 15-stone Iron Fist manual, the sim buys it before lending; ridge first_technique 165 -> 7. Azure still day 136 -> C-409. |
| GFX-228 | world-ui | Tea, seated: both figures sit, a 14x6 table with two cups and cushions, the interact prompt hides under any time-skip card. Shot not looked at -> WU-589. |
| C-408 | content | Something at every tier: tier-2 and tier-3 lessons for the 13 start-region villagers who had none. |
| GUIDE-282 | systems | Partial: --trace runs to the first friend; the cause is the weekly lend cap (5 lends = 35 days). Planner default: keep the cap (DESIGN.md). |
| WU-587 | world-ui | People before places: a place label that overlaps a villager's name row moves or fades. The label still covers the sprite's head -> WU-590. |
| PERF-029 | systems | Partial: fight ratings keyed by the fighter's combat stats (Combat.rating_key); timing not measured -> QA-243. |
| PERF-018 | world-ui | Partial: Settings/Help/Load screens built on first use; warm switch HUD part ~80 -> 68 ms. The rest -> PERF-031. |
| PERF-025 | systems | Partial: label spread checks membership by hash (O(n^2) -> O(n)). Rect cache and partial re-resolve -> PERF-030. |
| GFX-226 | world-ui | Tea, shown: a "Tea with {name}" card, the pair beside the villager with a low table and a steaming cup; --tea=<id> shot flag. |
| PERF-028 | systems | Partial: fight fingerprints key buffs/injuries by what a fight reads, bounded ratings remember rejections; hints ~13 s per long sim seed unchanged, the real cut moves to PERF-029. |
| SIM-023 | systems | first_hour_presses --start/--starts and a "first hour in every start" baseline: ridge/azure learn a technique at day 165/136, marsh's first friend at day 50. |
| WU-585 | world-ui | Lending a hand in every start: Scenery.lend_spot picks a free side, the card rises above a pair in the lower half. |
| GFX-225 | world-ui | A tier-up you see: hearts rise over the villager after any card closes, the new pip flashes, lend row names the next tier; --tier-up shot flag. |
| FOLK-037 | systems | Tea with a friend: once a Friend, share tea weekly (1 day, +3 favor up to 80); Close friend 10/10 sim seeds by day ~125. |
| GUIDE-279 | systems | The Easy fight line comes before the make-friend line until the first win; first_win worst day 90 -> 9; --trace=<seed>. |
| QA-241 | qa | Seeded tests that don't leak: a freed HUD's time-skip no longer re-shows in the next session; Npcs.simulate rolls per-NPC streams. |
| GFX-224 | world-ui | Villager work props as small vignettes (stump and split logs, furrows, dust puff, water, reading table, basket). |
| C-355 | content | The artifact's whispers: 3 dry lines per moment, picked by name and moment, not the shared rng. |
| GFX-223 | world-ui | Boulders with a firmer contact shadow and a lit top edge, like the ridge crags. |
| QA-239 | qa | Named NPCs roll their roots from their own stream (world seed + id), so adding a villager no longer reshuffles others; per-NPC streams in Npcs.simulate left to QA-241. |
| WU-584 | world-ui | One word for odds: the report says "Your odds before the fight: Easy", explore foes "Easy for you, 99%" or "threat: Weak". |
| GUIDE-278 | systems | "Grow closer" hint once a villager is a Friend and none is a Close friend: a liked gift in the bag or on sale here. |
| SIM-022 | systems | quiet_stretches --breakdown: days and qi per activity to Foundation; cultivate 466 days, chores+missions 206, travel 78 (0 qi); 1 of 4 seeds reaches Foundation by day 1095. |
| PERF-027 | systems | Partial: quiet_stretches --profile: Next-steps build ~9 s of a ~14 s seed, fair_fights ~22 ms per call; the speedup moves to PERF-028. |
| C-404 | content | Every named villager thanks you in their own voice after a lent hand (lend_lines, stable pick, no rng draw). |
| GFX-222 | world-ui | --explore=all renders every place's strip; caves, reeds and ruins now stand on stone, mud and dust floors. |
| WU-583 | world-ui | Villager label is one strip (name, heart pips, marker) that spread_labels keeps clear; --favor= shot flag. |
| GUIDE-277 | systems | Qi Refining players are no longer shown a great-beast goal they can't meet; far easy fights give way to near ones; prepare weeks count as idle in the sim. |
| C-401 | content | Element descriptions and root-grade blurbs; character creation says what your dominant element is good at. |
| FOLK-036 | systems | The make-friend line is 3rd in the hint list and continues to "Become friends" (lend or a liked gift) until a Friend; first Friend median day 76. |
| GFX-221 | world-ui | Lending a hand shows a "Helping {name}" card with the player beside the villager at their work. |
| WU-582 | world-ui | Explore-site menus open with a scene strip of the place (ChoiceMenu shows it for any source with menu_scene_look). |
| C-403 | content | Ten more named villagers work (chop, hawk, read, sweep, hoe): every start region has >= 2 at work. Pond fisher not done (QA-239, C-405). |
| SIM-021 | systems | Hints sim lends a hand: first Acquaintance day 328 -> 41; Friend tier still never; the line is 7th of 5 visible (FOLK-036). |
| GFX-220 | world-ui | Myriad Peaks Ridge: no stray melt blob, olive alpine turf, warmer road, crags with contact shadow and lit edge. |
| GUIDE-276 | systems | Even fights (0.7-0.9) carry a short prep clause in the journal and HUD. |
| GUIDE-275 | systems | Ridge start: the first manual is named away from home, closed road goals skipped, injuries say when healed; idle weeks 171 -> 7. |
| WU-581 | world-ui | Villagers at a friendship tier show 1-3 heart pips after their name, and a speech dot for a lesson to talk about. |
| WU-580 | world-ui | Goal row fitted to two lines with a word-boundary ellipsis; character-creation stick re-arms properly. |
| FOLK-035 | systems | Lend a hand: once a week per named villager, +4 favor (to 45), 1 day, small yield; "Make a friend" hint. |
| QA-238 | qa | --skip-dusk works with a single --region (parts 1 and 3 moved to QA-240). |
| SIM-019 | systems | quiet_stretches --days=N; the hints player fights the Foundation great beast; 1 of 4 seeds reaches Foundation in 3 years. |
| GFX-219 | world-ui | Villagers at their work: optional activity (sweep/hoe/fish/read/hawk/chop/sit) with a 2-frame prop; 16 villagers tagged. |
| C-402 | content | Every repeatable newcomer chore rated >= 0.96 for a day-7 newcomer; test_newcomer_chores.gd keeps it so. |
| PERF-026 | systems | Title music synthesized on a worker thread; GroundWarm re-bakes pruned files (measurements still need a display). |
| SIM-020 | systems | Hints sim acts on sell, lecture and meditate lines; marsh start idle weeks 5 -> 0. |
| WU-578 | world-ui | Creation names the root by element count, the right stick steps attributes; title clouds fade, smooth sky bands, a redrawn seated cultivator. |
| WU-579 | world-ui | Next-steps hints trim at a word boundary with an ellipsis, never on a bare preposition; full text as tooltip. |
| GUIDE-274 | systems | Guidance.prep_step names the best next step for a fight under 0.7; great-beast notes carry it. |
| C-400 | content | Forges, waters and crowds tagged with sound in every region (max 4 per region). |
| GFX-218 | world-ui | Bluer moonlit nights, a warmer dusk; workshop, clinic, hall, shrine and stall lanterns glow; the skip card dims only while a cycle plays. |
| SIM-017 | systems | Hints sim counts menu presses per milestone (first_hour_presses.gd, baseline section). |
| WU-576 | world-ui | Failed trades play no coin, storms keep one wind layer, the journal header has a Calendar button. |
| GFX-216 | world-ui | Title screen: soft wrapping pixel clouds, pines clear of the menu, a seated cultivator with rising motes, breathing pavilion glow. |
| WU-575 | world-ui | Character creation: aligned attribute grid with trimmed hints and an about line, root-coloured aura behind the portrait. |
| GFX-217 | world-ui | Multi-day skips play 1-3 dusk-night-dawn cycles on the world tint; lanterns and windows glow (NightGlow). |
| WU-577 | world-ui | Optional `sound` on places and landmarks: positional amb_water/forge/falls/crowd/wind loops (3 places tagged). |
| SIM-018 | systems | Hints sim: qi-pill buying uses qi to bottleneck and skips unaffordable pills, far chores travelled to; idle weeks 20 -> 0 (marsh 25 -> 5). |
| PERF-022 | systems | GroundWarm also bakes next season's ground when the season ends within 7 days. |
| PERF-024 | systems | Partial: label pin pass builds its obstacle rects once (rest -> PERF-025). |
| PERF-023 | systems | StartupLaps (--profile-startup) and lazy SFX synthesis (136 ms -> 0 at launch). |
| GUIDE-273 | systems | Layer goals name their first step (meditate, about N days). |
| C-399 | content | Rank-0 home meals for every early region from local ingredients (+ test). |
| C-385 | content | Season tasks finishable: Qingshi spring petal forage, summer grass weight, autumn_moon -> 2 Village Mugwort. |
| WU-573 | world-ui | Region/weather/season ambience beds and accents, step/meditate/coin/rustle/splash sounds, Ambience volume (review: per-layer fade tweens). |
| GFX-215 | world-ui | Meditation places and abodes with qi_density > 1 show rising motes and a breathing ground ring. |
| GFX-214 | world-ui | Grass puffs (petals in spring) while walking; falling leaves in autumn/leaves regions (pool of 40; review: toggle keeps leaves). |
| WU-574 | world-ui | Gamepad test drives every HUD screen and Qingshi menu; A/B added to ui_accept/ui_cancel when missing. |
| WU-565 | world-ui | Shot pass: Qingshi/Azure Peak Winter, Qingshi/Misty Forest Summer clean; --shop-manual flag (rest moved to QA-207). |
| SIM-016 | systems | Hints sim acts on bounties, easy-fight starts, cooking and armor; idle weeks 34 -> 20 of 520. |
| PERF-021 | systems | Partial: one shared cover list for label spreading (rest in PERF-024). |
| SIM-015 | systems | Hints sim in a sect (--hints-only/--start/--join): duty met 130/130, disciple lines all acted on. |
| PERF-017 | systems | Neighbour regions' ground baked on a worker thread 2 s after load; a first visit reads the cache. |
| C-398 | content | Test: an Easy fight exists on each of the 7 days after the region's chore, every early region and season (no gaps). |
| GFX-211 | world-ui | --fight=<id>[,...] shots of every first foe; Azure Peak winter cascades draw as frozen icefalls. |
| GFX-212 | world-ui | Footprints: snow prints, rain ripples, road dust behind the player (cap 40; reduce_motion static). |
| GFX-213 | world-ui | Meditation seats the player, draws root-coloured qi motes and a tick glow; --meditate shot flag. |
| WU-572 | world-ui | Goal and easy-fight markers also refresh on day change. |
| GUIDE-271 | systems | Great-beast road goal carries odds, picks the best beast, HUD skips it while Deadly (cache key fixed by review). |
| SIM-014 | systems | Partial: hints player fishes and buys/equips armor; FirstHour.easy_fight_start helper (rest -> SIM-016). |
| C-396 | content | Each first-fight foe drops one item that feeds a local loop (gift, recipe or ingredient). |
| C-397 | content | 17 early NPCs get a once-only first secret at favor 8-12: a scene, a small gift and a place tip. |
| PERF-020 | systems | Partial: crowd_keep/separate without per-label allocations (Qingshi 2.06 -> 1.85 ms); rest -> PERF-021. |
| GUIDE-272 | systems | Partial: hints sim --idle-dump, skips skipped goal rows, sect-home branch reachable; idle weeks 68 -> 34 (rest -> SIM-016). |
| PERF-019 | systems | Label work per frame cut ~6x walking (cached text sizes, cover lists built once, re-spread every 0.2 s); profile_labels.gd. |
| WU-571 | world-ui | Easy-fight HUD line fits one row; build-time lift counted as walk lift; dead label code removed. |
| GUIDE-270 | systems | Dialogue.next_unlock and a Today line naming who will say more as a friend; npc_met_<id> flag. |
| GFX-209 | world-ui | Fallen foes lie on their shadow in the duel stage. |
| GFX-210 | world-ui | Azure Peak rock ledge, stream cascades and boulders in the arrival view. |
| GFX-208 | world-ui | A named villager's label is pinned in a band around their body. |
| SIM-013 | systems | Hints player visits Fallen Star and picks by the path; no doubled "Easy fight:" prefix. |
| GUIDE-269 | systems | Every easy-fight line names where to start it (Bounty Board, mission board, explore site). |
| C-395 | content | test_easy_fights: an Easy fight in every early region every season (no gaps found). |
| GUIDE-268 | systems | Goal trip notes and abode hints say the realm a gated road opens at. |
| SIM-012 | systems | --start/--join flags for the hints sim (runs not done -> SIM-015). |
| WU-570 | world-ui | Silver marker and edge arrow over the easy fight when the goal has no target here. |
| GFX-204 | world-ui | Own dog and drake beast rows, goat -> ram, sharper bear ears, bigger rhino horn. |
| PERF-016 | systems | Ground cache PNG encoded and written on a worker thread (tmp + rename), GroundCache.flush(). |
| GUIDE-264 | systems | A sect home behind a realm-gated road says when the road opens and drops below actionable hints (route_gate). |
| GFX-206 | world-ui | Person labels lift at most 16 px or fall below the feet; place labels yield; arrival banner blocks labels. |
| QA-237 | qa | Hints sim travels, practises and claims from the treasury: idle weeks 304 -> 50 of 520. |
| GUIDE-267 | systems | Easy fight line names the chore giver ("ask Qiu"); Guidance.fight_target. |
| GFX-205 | world-ui | Azure Peak dressing: cliff faces, terraces, stairs, wind-bent pines, mist rows (draw-only). |
| WU-569 | world-ui | Labels near the player re-aim and ease aside as you walk. |
| C-394 | content | Woodcutter Bai's Thicket Monkey Troop chore: Misty Forest's easy first fight. |
| GUIDE-266 | systems | Guidance.hud_goal_text: one goal text for the HUD, goal_region and the goal-way fight. |
| GUIDE-265 | systems | A stall's wanted item that is by the path folds into the forage line. |
| QA-238 | qa | Data tests: every teacher likes something cheap or near; chore fights are non-lethal and pay 6-12. |
| GFX-207 | world-ui | Own DuelStage shapes for goat, leech swarm, crow flock and monkey troop. |
| GFX-201 | world-ui | Player ground ring and rim; labels lift off the player at region build. |
| WU-567 | world-ui | Gold goal marker over the current goal's person/place with an edge arrow. |
| GUIDE-261 | systems | Headman Zhou's work line names a chore only when one is open. |
| C-392 | content | Easy chore fights in Azure Peak, Bone Marsh and Myriad Ridge (goat, leeches, crows). |
| SIM-011 | systems | The hints sim player acts on the sect-home, unseal and teacher lines; per-line tally. |
| GFX-202 | world-ui | Labels never touch: deed givers count as persons, overlap tests per region. |
| GFX-203 | world-ui | No yellow smudges on the ridge and Azure Peak ground. |
| GUIDE-262 | systems | The goal-way fight works for any goal that names a region. |
| GUIDE-263 | systems | Newcomer odds in plain words. |
| WU-568 | world-ui | Lighter first menus: creation, Elder Mo's dialogue and Explore. |
| C-393 | content | Every teacher's favor road has a cheap, reachable liked gift. |
| WU-566 | world-ui | Shot pass of the first five minutes; findings -> WU-567, WU-568, GUIDE-263. |
| GFX-200 | world-ui | Fallen Star Market: city earth with grit, hall forecourts linked to streets, gutters and potted trees. |
| SIM-010 | systems | A `hints` sim policy that follows the Next-steps lines; 5 unactable lines -> SIM-011, GUIDE-261. |
| PERF-015 | systems | region_load_times --full: every warm region switch under 100 ms; HUD _ready ~60 ms is the biggest part. |
| C-391 | content | Fallen Star's Porters' Foreman pays 10 stones to chase stray dogs: an easy first fight in the market. |
| C-390 | content | Item-asking sect missions pay ~1.4x the items' price (missions with stipends 2.27x work). |
| GFX-199 | world-ui | Own beast shapes for bear, rhino, tortoise and spider; tusker, porcupine and peng keywords. |
| PERF-014 | systems | profile_saves sim: 10-year autosave ~41 ms, load 91 ms; no change needed. |
| PERF-013 | systems | Ground textures baked to a disk cache: second visits 3-5 ms. |
| GUIDE-260 | systems | A first fight on the way to the goal's region is listed first (within 2 extra travel days). |
| GFX-198 | world-ui | Ridge scree from 12 tiles (no dotted grid), no edge blob, dithered winter kerbs, clean Meteor Crater bowl. |
| C-389 | content | Misty Forest, Bone Marsh and the Ridge forage their own seasonal plants (13 new herbs). |
| QA-234 | systems | The sim buyer asks the far-pill hint first; it never names a far pill from Qingshi (as decided). |
| PERF-012 | world-ui | Rain ripple rings draw in the RainPuddles node: no whole-world redraw 8 times a second. |
| GFX-197 | world-ui | Map day chips placed clear of banners, mark pips fit under banners, coloured legend bullets. |
| PERF-011 | systems | profile_days `--realm`; no day over 60 ms for QR1 or Foundation (worst 15.5 ms). |
| GUIDE-259 | systems | Two-stage fair-fight rating: Foundation 3 cold fair_fights ~50 -> ~32 ms, shown odds unchanged. |
| GFX-196 | world-ui | Own silhouettes for wolf, boar, tiger, deer and fox; `--fight=<enemy_id>` shot flag. |
| GFX-194 | world-ui | Puddle ripples in the ground pass; rain rings on ponds, streams and bog pools. |
| QA-235 | qa | Every region in every season rendered; ridge grid and market winter snow -> GFX-198. |
| C-387 | content | Star-Dew Qi Pill (260 qi, 20 stones) sold only at the Fallen Star Market. |
| PERF-010 | systems | Partial: shade grid built per lattice row (byte-identical); the rest -> PERF-013. |
| GUIDE-258 | systems | The lost-fight card's "A fairer fight" line is built from the entry's parts. |
| GFX-195 | world-ui | Ridge snow blobs: hashed cluster rims, flat snow with a shadow edge, fewer on the ridge. |
| WU-564 | world-ui | Partial: hens at the coop, a clear marsh gate, label z test; the shots -> WU-565. |
| QA-217 | systems | Sect-mission income drop bisected to C-356 and C-359 data changes (not rng drift). |
| PERF-009 | systems | Region ground passes run on raw bytes with integer hashes; worst cold region 1668 -> 586 ms. |
| WU-562 | world-ui | Partial shot pass: the Hunters' Bounty Board label no longer slides onto its board; the rest -> WU-565. |
| C-388 | content | Village happenings rest longer between repeats (boar, lost coin, pickpocket medians 14 -> 6). |
| GUIDE-257 | systems | Journal Errands lists every open teacher favor errand with its region, days and favor. |
| GFX-193 | world-ui | Grass patch tint quantised to 2x2 clusters with a dithered border: no soft smudges. |
| GFX-192 | world-ui | World map: land washes, a seeded river, paper-banner region labels and dashed roads. |
| GUIDE-255 | systems | fair_fights memoised per state; win_chance_at_least stops early; warm refresh 0.5 ms. |
| GUIDE-256 | systems | Optional deed `hint` phrases for teacher errands; fixed "help with on her..." and the contest journal line. |
| QA-216 | qa | The test runner keeps Settings in memory only (Settings.persist=false). |
| GFX-191 | world-ui | Ridge snow drifts only in Winter; the ridge gets a sparse cold alpine meadow (map.alpine_meadow density). |
| GFX-190 | world-ui | Rain puddles sit on their own layer above paths and below props; rain drips from the eaves and wets building bases. |
| C-386 | content | Five more teachers (Xiao Ling, Peddler Hei, Bai Qingwu, Ye Zhuoran, Broker Qian) get a once-only favor errand. |
| QA-194 | systems | The combat sim rates level-free roamers at their region's entry realm. |
| QA-177 | systems | Repeat report after C-265/C-271/C-268: boar, lost coin and pickpocket still met 13-19 times in 36 months (C-388). |
| QA-232 | qa | Screenshot scripts keep Settings in memory only (Settings.persist); screenshot_screens SCRIPT ERRORs 19 -> 0. |
| WU-563 | world-ui | A beaten beast rolls onto its back with a dust puff; shadow and plate follow. |
| GFX-187 | world-ui | Azure Peak gets alpine meadow ground life; the dark blob under the signpost is gone. |
| GUIDE-252 | systems | Partial: quiet Combat.resolve and precomputed stats make cold fair_fights 3x faster (Foundation still ~40 ms; GUIDE-255). |
| GFX-189 | world-ui | Winter woods sites draw as a grove of snowy pines and bare trees; no darkened crowns. |
| QA-231 | systems | The --chat-teacher sim takes the teacher's favor errand first: first style median day 104 -> 21. |
| GFX-188 | world-ui | Qingshi dwellings get seeded doorstep props: drying racks by season, a sleeping cat, hens. |
| WU-561 | world-ui | The beaten foe's shadow lies under its body and beasts are scaled to the stage. |
| GUIDE-253 | systems | The qi-pill hint scores every market within reach by qi minus the round trip; pill qi per stone is flat, so none wins yet. |
| GUIDE-254 | systems | The no-fighting-style hint names the teacher's favor errand while it is open. |
| C-384 | content | Every away-from-home teacher has buyable/gatherable likes each season (tested). |
| C-381 | content | Quill-Back Porcupine (Misty Forest, 5th layer) and the Quill-Stitched Jerkin recipe; baseline refreshed. |
| GFX-186 | world-ui | Misty Forest gets seeded canopy masses with undergrowth; the vertical tint bands are gone. |
| GFX-185 | world-ui | Dirt roads have a wandering verge and bed, broken wheel ruts, verge tufts and lanes that join the road (restored by the reviewer). |
| PERF-008 | systems | tests/sim/region_load_times.gd times every region; paved winter ground 5.4 s -> 1.6 s; all regions still over 250 ms. |
| GFX-182 | world-ui | Encounter woods scenes use the scene's own props (no village fence/lantern), tall edge trunks and leaf litter. |
| WU-557 | world-ui | Shot pass of the river, rain and spar screens; the shot scripts' tweens are killed on exit. |
| QA-230 | systems | Seed 8 opens its Core Disciple trial late because of its rolls, not a rule; no fix needed. |
| GFX-184 | world-ui | Rain days darken the ground and leave seeded sky-tinted puddles with ripples on paths and yards; half stay the next day. |
| QA-228 | systems | `--steward-chores` walks home when the duty is projected short: duty share unchanged (~54%), Foundation +329 days. |
| QA-229 | systems | `--qi-probe`: measured qi/day matches expected within 5%; early sect members just never leave Qingshi for the far spot. |
| QA-226 | qa | Hill dog odds pinned by stage (layer 1 ~7%, layer 3 45%); the Well-below-you reason is tested. |
| C-380 | content | Hunter Ma's once-only snare-line errand (day 0, +12 favor) and a deed `favor` key; errand + two liked gifts reach his lesson. |
| GFX-183 | world-ui | Broadleaf trees get a visible trunk, overlapping lit lobes, seeded size/lean, a trunk-following shadow and autumn leaf litter. |
| WU-560 | world-ui | Shot pass of WU-556/558, GFX-179/180; no defects (shop teaches line and greyed Buy states still unseen). |
| GUIDE-251 | systems | The qi-pill hint prefers a far pill when its qi after the round trip beats the local pill by 1.25x. |
| GFX-181 | world-ui | Village grass gets tuft clumps, lone tufts and a season detail; worn yards get ragged edges, pebbles and a tuft fringe. |
| WU-559 | world-ui | Explore odds say Mostly/Sometimes/Rarely quiet; season tasks and the inventory/auction price lines read right. |
| GFX-179 | world-ui | Every crag, ledge and boulder cluster on scree gets a downhill pebble fan and a contact shadow; random fans dropped. |
| QA-124 | systems | Crafter sim `--buy-travel` and `--region=`: from Misty Forest a talisman master crafts only by walking to the far market (0 -> 42 crafts). |
| SEASON-026 | systems | Season-task sim tries weekly and a second place: year-1 sets finished 1 -> 4 of 24. |
| C-383 | content | Nine once-only season encounters for newcomers in forest, mountain, marsh and village gaps. |
| WU-558 | world-ui | Event dialogues show the speaker's pixel portrait (rival or named NPC) per node; `--dialogue=<id>` shot flag. |
| GFX-180 | world-ui | Hedge map edges become a layered woodland edge: 2-4 blob rows, small trees, flowering shrubs and rocks, by region tree colour and season. |
| QA-169 | systems | `--trial-combo` (body art + armor + practised style): Core Disciple trial median 6 -> 31 in 100; the body art lifts the low seeds. |
| QA-164 | systems | `--buy-qi-travel`: the qi-pill buyer never travels because the hint only names a far pill when none is sold locally; arm table refreshed. |
| WU-556 | world-ui | Shop manual pane shows one teaches line; a greyed Buy says the shortfall; the sheet says Son/Daughter of the <surname> family. |
| GFX-176 | world-ui | Every market stall gets a cobbled lane to a street, court or building front; test checks each stall has one. |
| QA-171 | systems | `--activity-report`: days per activity until Foundation; missions (~210 days) explain the sect arm's ~264-day gap to the far-qi rogue. |
| WU-555 | world-ui | A moving NPC or roamer re-lays its name label against the place labels once it has moved 6 px (eased, throttled). |
| GFX-178 | world-ui | Streams meander (40 px, 320-520 px wavelength) with a breathing bed, pebbles, riffles and reeds; straight at bridges and places. |
| SEASON-025 | systems | Season-task sim waits for the wanted stall's market day, reach 6 days, `--season-report` failure reasons (year 1: 2 of 24 finished). |
| QA-227 | systems | `--steward-chores` sim policy and Inner Disciple/Foundation columns; policy almost never fires (far-qi members are 7 route days from the hall). |
| GFX-177 | world-ui | The marsh gets reed fringes, floating leaves, mist wisps, wet peat sheen and boardwalk posts, by season. |
| SEASON-024 | systems | `--season-tasks` sim plays festivals, buys and sells wanted goods, hunts at 40%+; an audit test finds every year-1 task within reach (sim still finished 2 of 24 cells). |
| WU-553 | world-ui | The duel stage draws a spar partner from their own world look; `--spar=<npc_id>` shot flag. |
| QA-165 | systems | `--heal-injuries` sim policy: healing costs the far-qi rogue ~140 days, about half its lead survives. |
| GUIDE-250 | systems | The away fair-fight search gets a reserve of 8 ratings and skips hopeless foes; `Combat.odds_kind` is public. |
| WU-551 | world-ui | Technique rows get kind icons and practice bars; the detail pane shows practice to the next level. |
| WU-554 | world-ui | Gear strip on the character sheet (icon, name, stats per slot; press to unequip). |
| SPAR-003 | systems | Guidance passes world flags to the spar and pointer checks, so the spar hint matches the spar action. |
| C-375 | content | Maple Carp at the Qingshi jetty in autumn; Xiao Ling likes it; every villager has 2 rain-free autumn likes. |
| WU-552 | world-ui | Encounter cards titled from name or scene + season; a river encounter scene on nine ford/river encounters. |
| QA-174 | systems | `--mission-monthly` sect policy; one mission a month does not meet the rank-1 duty in the sim. |
| C-378 | content | Hill Dog Fang loot, Fang Hunting Knife recipe, Hunter Ma likes the fang. |
| GFX-175 | world-ui | Alpine ground variety and seasonal touches on Myriad Peaks Ridge. |
| GFX-173 | world-ui | Ridge and Azure terrace gather sites draw as bowed contour steps that follow the hill, with scorched and misty variants. |
| QA-215 | systems | `--season-tasks` sim policy and `--focus=<id>` shot flag; the sim finished 1 of 6 year 1-2 season sets. |
| WU-548 | world-ui | Friendly spars show the duel stage, HP bars and a result block; the loser kneels. |
| C-379 | content | First-fights sim covers Qi Refining 1-7: the Fog Antler Stag, Mist Wolf and Mist Fox give fair fights for the middle layers. |
| GUIDE-249 | systems | Next steps names a fair fight one road away when home has only easy ones (reviewer fixed the cap and search). |
| WU-550 | world-ui | `--threat=` and `--encounter=` shot flags; all season encounters and three threat prompts rendered. |
| GFX-174 | world-ui | The Fallen Star Market has flagstone courts, cobbled stall lanes and edge-only packed earth. |
| ART-015 | systems | Month-end artifact energy from Foundation; the Spirit Garden opens about 200 days after the Inner World. |
| QA-224 | systems | The `--chat-teacher` sim policy gifts its way to a lesson: first style median day 104, all by lesson. |
| WU-549 | world-ui | Every map name gets the soft plate, with a 12 px minimum gap between labels on a row. |
| GUIDE-248 | systems | Far short hints for buying, selling, gathering and season tasks carry their route days. |
| FIGHT-002 | systems | The threat prompt and journal say why the odds are what they are (far above you, hits too hard, barely scratch, well below you). |
| GFX-171 | world-ui | The Meteor Crater Field is a bowl with a raised rim, slope rings, an umber floor and rim flags. |
| GFX-172 | world-ui | Ridge and Azure Peak roads have wandering edges and irregular flagstones. |
| WU-546 | world-ui | `--first-visit` shot flag; the slim arrival banner wraps between the status and Next-steps cards. |
| WU-547 | world-ui | A beaten beast lies on its side with stiff legs; the Defeated tag sits on its body. |
| C-377 | content | Feral Hill Dog and Spear Deserter: fair fights near home at Qi Refining 2-3. |
| C-376 | content | Eight season-gated newcomer encounters, two per season. |
| QA-223 | qa | Baseline refresh after LOG-009 and the label pass. |
| GFX-169 | world-ui | Autumn fights stand on ochre-olive ground with leaf drifts; spring has blossoms. |
| QA-220 | systems | `--chat-teacher` sim policy (first style median day 45, all by manual: the policy never reached a teacher). |
| QA-222 | systems | Sim days vs months explained: a sim month is 30 cultivation days plus action days. |
| ART-012 | systems | Seals open on time: progress energy stage 20 / realm 60, optional `unlock.spends`; Appraising Eye ~day 676, Inner World at Foundation. |
| WU-544 | world-ui | First arrival in a region names who teaches there; the world map tooltip lists teachers for visited regions. |
| TEACH-005 | systems | Styles learned from manuals, shops or sects are self-taught; teacher bouts, pride and graduation follow the real teacher. |
| GUIDE-246 | systems | The far-teacher short hint is whole on the card with the region short name and route days. |
| GFX-167 | world-ui | Ridge terraces are staggered bands with risers, drifts are mounds, the scree trail wobbles. |
| C-372 | content | Peddler Hei, Bai Qingwu, Ye Zhuoran and Broker Qian each give a one-time errand after you master their art. |
| C-373 | content | The four regional teachers each like at least two things a newcomer can get in their region. |
| SEASON-023 | systems | Season-task lines name the place and region and a stall that wants goods today. |
| GUIDE-247 | systems | The easy/fair fight hint from another region carries the route days. |
| WU-545 | world-ui | Villager and roamer labels nudge off place names or fade (LabelLayout.separate). |
| GFX-168 | world-ui | The market avenue stops at the crater; snow bowl neutral, scorched earth with a soot rim. |
| GFX-170 | world-ui | Azure Peak road is a mossy stone path with grass-tuft verges and lighter speckle. |
| LOG-009 | systems | Same-kind forecasts skip 2 days; practice without a new tier folds into one month-end line. |
| C-374 | content | Qingshi villagers have reachable likes in all four seasons (Xiao Ling likes ice perch in winter). |
| GUIDE-244 | systems | The Today chip keeps the whole first name; the arrival line is shortened with short_today_item. |
| GUIDE-245 | systems | No-style hint falls back to the nearest teacher at any distance ("... (12 days away)") and notes realm-gated arts here. |
| GFX-164 | world-ui | Myriad Peaks Ridge: wandering slope bands, a third of the speckle (map.speckle), a darker wobbling trail verge. |
| WU-543 | world-ui | `--friend=<id> --region=` keeps the region; `--flag=` and `--realm=` shot flags. |
| QA-219 | qa | First-hour and log-noise baseline refreshed after quiet stretches, teachers and Hunter Ma. |
| QA-212 | systems | `--artifact-report`: day each seal opens, Foundation day and energy by source per seed. |
| LOG-008 | systems | Tomorrow's omen forecast is folded when today has the same omen or boost kind. |
| GFX-165 | world-ui | Winter crater as one snow bowl; DuelStage.unit_hash uses a splitmix finaliser. |
| GFX-166 | world-ui | Ridge terraces as earth bands, ledges with a lit edge and foot stones, flat irregular pebbles. |
| C-368 | content | Every Qingshi villager has likes a newcomer can get in spring/summer; teachers two. |
| C-371 | content | Regional teachers get graduation lines and two after-lesson dialogue nodes. |
| QA-209 | world-ui | `screenshot_screens.gd --fight-region=a,b` renders combat_report_<id>/encounter_<id> staged in each region; shot-pass notes in HANDOFF. |
| C-367 | content | Peddler Hei, Disciple Bai, Ye Zhuoran and Broker Qian each teach one art through dialogue. |
| GFX-162 | world-ui | The crater ring draws under the avenue (snow ring in winter); marsh pilings are uneven, some lean; reed tufts in three shapes. |
| GFX-161 | world-ui | Fight and encounter backdrops follow the season (snow, autumn ochre) and the woods strip has two rows of pines with clearings. |
| GFX-163 | world-ui | Trees cast flat ground-tinted ellipse shadows sized by kind instead of grey discs. |
| GUIDE-243 | systems | The HUD Today chip names the first thing in full plus +N (Guidance.short_today_item); GUIDE-244 found it still cut in play. |
| C-370 | content | Hunter Ma and Xiao Ling each have a one-time errand with a keepsake once you graduate from their style. |
| TEACH-004 | systems | Graduation comes by any road, monthly pride keys are pruned, and pride goes only to the villager who taught the style. |
| WU-542 | world-ui | The villager card and the Arts screen show each taught style's practice-day state and who taught it. |
| GFX-159 | world-ui | The ridge ground has slate slope bands, half the speckle, dark-footed scree, lichen clumps and shale plates. |
| GFX-158 | world-ui | Winter paved markets keep dark swept streets with snow along the kerbs; earth lots get uneven snow with bare patches. |
| GUIDE-242 | systems | Next steps names the villager in this region whose weekly teacher bout is allowed today. |
| TEACH-002 | systems | A villager can teach up to 3 lessons (tiers strictly ascending). |
| GFX-160 | world-ui | Terraces are wide wobbling bands fading into the hillside with staggered crop tufts, no dark rim. |
| C-369 | content | Xiao Ling and Elder Mo have two after-lesson dialogue nodes each. |
| GFX-157 | world-ui | Fight backdrops: hazed far ridge of overlapping arcs, tiered pines with a darker front row, lit roof walls, Defeated tag on a plate. |
| TEACH-003 | systems | Levelling a style a living villager taught earns them favor (2/level, 4/month) and a remark on the next talk. |
| SPAR-002 | systems | A mastered style ends teacher bouts; the bout that masters it brings the graduation line and a one-time favor gift. |
| WU-541 | world-ui | Ready lessons read "ready" in gold on the Teaches lines; Talk reads "Talk (lesson ready)". |
| GFX-156 | world-ui | The marsh main road is a raised bed with a wobbling edge, a ragged mud verge and puddles, boards inside the bed. |
| GFX-155 | world-ui | The Fallen Star Market keeps paving to its streets; packed earth between them has loose flags, straw, cart ruts and kerbs. |
| WU-540 | world-ui | Covered person labels slide sideways; named villagers never stand on a hall stair. |
| GFX-154 | world-ui | Azure court is warm mid grey with four flag tones and faint joints; terrace bands overlap with earthen risers and planted rows. |
| GFX-153 | world-ui | Seasonal ridge snow drifts, polygon crags with a lit facet and snow cap, scree stepping stones visible on dark beds. |
| SKIP-003 | systems | One wake tip for meditation, gathering and work; the teacher hint hides 21 days after meeting that teacher. |
| SPAR-001 | systems | A villager who taught you a style spars with you weekly even while both are mortal (practice for that style, +1 favor on a win). |
| C-366 | content | Xiao Ling teaches Stone Skin at favor 40 through a dialogue choice (5 days). |
| WU-539 | world-ui | Named villagers' menus show Favor N with tier hearts, learned likes and locked-lesson progress; no empty band under Leave. |
| GFX-152 | world-ui | North-south marsh boardwalk narrowed, winter board gaps are dark ice with snow caps, the Reed Hall platform is long boards. |
| C-354 | content | Every almanac omen has three village greetings about the day. |
| GFX-138 | world-ui | Qingshi SE/SW houses get footpaths, a fuller square ring, ragged market scorch, spread crates, crater fence south runs. |
| TEACH-001 | systems | Npcs.teachings lists what a villager can teach and the favor each needs. |
| GFX-149 | world-ui | Scree roads are wandering grit trails with stepping stones, not flagstone grids. |
| WU-538 | world-ui | Settings toggle "Wake from long meditation for festivals and hunts" (default on) plus a one-time tip. |
| NPCFOE-001 | systems | Generated rival cultivators fight at x1.25 stats and no lower than one stage below you (enemies.json person_foes). |
| SKIP-002 | systems | Gathering and work of 7+ days stop at the wake day, paid pro rata; requests wake you the day before. |
| GFX-150 | world-ui | Stepped ledge silhouettes, puffy wisps, arced terraces, tonal ridge ground patches. |
| C-365 | content | Elder python and toad variants for sect hunts: Core odds 0.54/0.36 at Early, spoils +1. |
| WU-537 | world-ui | The villager menu shows a "Teaches:" block (up to 3, known greyed, locked show the favor/tier). |
| GFX-151 | world-ui | The Azure court has worn flags of varied widths, a processional strip, moss and cracks, and a deep tread stair. |
| GUIDE-241 | systems | Once you know a style, a weekly Next-steps line names the nearest villager with something new to teach. |
| C-364 | content | Core wilds retuned: the Core-year >95% bucket shrinks (50-95% now 48%); generated rival cultivators and two great beasts remain too easy. |
| GUIDE-240 | systems | After 3 wins against the hinted easy foe, the HUD fight line suggests a fair fight instead (wins_by_foe in LifeStats). |
| LOG-007 | systems | The weekly artifact energy line is gone; artifact gains ride on the progress line that caused them. |
| GFX-148 | world-ui | Ragged winter snow banks on road verges, blob contact shadows, a Reed Hall jetty, wheel tracks kept on narrow roads. |
| QA-218 | qa | Balance baseline refreshed after Hunter Ma and the quieter log: curious first style median day 45; first-hour 11.0 log lines/month. |
| GFX-147 | world-ui | Terraces draw as stepped ragged bands with crop rows; the Azure Cloud Hall court gets a kerb, snow edge and corner lanterns. |
| SKIP-001 | systems | A 7+ day meditation wakes early for a festival, hunted great beast, ripe crop, rent, request or secret realm opening. |
| GFX-146 | world-ui | The marsh boardwalk is a narrower wobbling walkway on pilings with mud verges and missing boards over murky water. |
| GUIDE-239 | systems | On day 1 the fighting hint names Hunter Ma (any favor gap in the current region) and how to win his favor. |
| C-360 | content | Short `eve` texts for the almanac omens the evening forecast line uses. |
| GFX-145 | world-ui | Myriad Peaks Ridge: tapered rock-band ledges, polygon boulders, ragged drifts, scree pebble clusters, puff-shaped wisps. |
| WU-536 | world-ui | The combat report shows the 2-line summary for easy fights with a "Show every blow" button. |
| GUIDE-238 | systems | The no-fighting-style hint names a villager who can teach one (here or one route away, favor within 10) and what they like; the manual hint adds "(N more stones)". |
| LOG-006 | systems | Combat.summary: a 2-line outcome + best blow for fights rated >= 90% won or <= 10% lost (GameState.last_fight_summary). |
| GFX-144 | world-ui | Groves with region-fitting undergrowth (map.decor.undergrowth_kinds) in Qingshi, Azure Peak, the marsh and Myriad Peaks Ridge. |
| SPOT-002 | systems | Named NPCs keep off road crossings, the arrival point and entrances, and 40 px from each other (Npcs.settle_named). |
| C-363 | content | Hunter Ma hides his lesson once Iron Fist is known (choice hide_if) and offers a repeatable "Spar with me." (+1 favor a week). |
| GFX-142 | world-ui | Lobed pond shores, ragged banks and snow drifts on ice, blob bases instead of plates, a notched Reed Hall platform. |
| GFX-143 | world-ui | Rented field plots drawn as ragged tilled fields with furrows, a wattle border and crops by stage and season. |
| LOG-005 | systems | Practice/cultivate rows fold across dawn lines; the great-beast eve reminder only when you hunt that beast. |
| QA-213 | qa | Economy sim twice as fast (Sects.mission_offered), output byte-identical. |
| SHOP-005 | systems | No hint or seller lookup names festival goods out of season (Items.in_season); only buy hints are remembered. |
| C-361 | content | Seven Core Formation encounters and three Core foes (storm wildcat, gale hawk, mire serpent) on the ridge, in the deep bog and on Azure Peak. |
| GFX-141 | world-ui | Roads with two wandering wheel tracks, footprints and ragged verges; an old-boards bog boardwalk. |
| GFX-139 | world-ui | Misty Forest trees grow in 7 seeded groves with glades, ferns, bushes, mushrooms and fallen logs. |
| SHOP-004 | systems | Buy hints skip out-of-season festival goods; buy_hints keeps 4 items per region and is saved. |
| GFX-137 | world-ui | Ragged PixelPlace.blob replaces ellipse plates under the herb patch, quarry, bog pool and abode base. |
| LOG-004 | systems | Back-to-back practice/cultivate lines fold into one row; gift delight joins the accept line; forecasts only on change or bad weather; great-beast eves only when near. |
| GFX-136 | world-ui | Withered Bone Marsh: murky ragged pools, mud patches, dead trees, half-sunk bones; Reed Hall on a stilted plank platform. |
| GFX-140 | world-ui | Tilled fields: ragged edges, furrow rows, seasonal crops, snow in winter troughs; scarecrow in Qingshi. |
| SPOT-001 | systems | At most 2 villagers per haunt place, overflow to the nearest free place; generated villagers keep clear of entrances. |
| C-362 | content | Hunter Ma teaches the Iron Fist for free (5-day lesson) once his favor reaches 15. |
| GFX-135 | world-ui | Ponds with ragged seeded shores, banks, shallows, reeds and stones; frozen ponds crack; streams meander. |
| GFX-134 | world-ui | Fallen Star Market: paved avenue from the City Gate, scorched ring with star shards and a rope fence round the crater, crate clusters. |
| SHOP-003 | systems | Optional item `festival` field: untagged merchants sell festival goods from 30 days before through the festival. |
| C-343 | content | max_realm foundation on 40 low-tier encounters and 19 sect missions; Core fights rated >95% 98% -> 55%. |
| SHOP-002 | systems | GameState.buy_hints: a shop in the region a hint named lists that item first (reviewer: reset per session and on purchase). |
| WU-534 | world-ui | a/an in the season kickoff, each coming festival named once, season card queued behind open screens. |
| GFX-133 | world-ui | Scenery.ragged_outline: ragged Qingshi square, patches and yards, flagstone ring round the tree, winter fills match the snow. |
| LOG-003 | systems | Tomorrow's omen only when an open season task needs it; no mission fight intro under a combat report; 12.1 -> 11.4 lines/month. |
| SEASON-022 | systems | Hunt `where` reads "(explore X in Region)" via SeasonTasks.with_where; sites_with_foe scans every foe. |
| WU-533 | world-ui | "(for you)" only for real needs (max 4), a technique hint puts its manual on top, no-gear footer only without gear. |
| GFX-132 | world-ui | Every Qingshi house gets a yard prop; footpaths take the shortest unblocked route (houses 3/4 still without one). |
| C-359 | content | procure_azure_crystal pays like an honest errand above the member price; reward floor test follows it. |
| WU-532 | world-ui | Items.useful_now / shop_order: hinted item, learnable manuals, realm pills and upgrades first, tagged "(for you)". |
| WU-531 | world-ui | HUD log card holds only whole messages (HUD.fit_messages); the reviewer fixed the scroll so the shot starts whole. |
| LOG-002 | systems | "The artifact drinks the change in you" posts at most weekly; gains fold into the next line. |
| GFX-130 | world-ui | Soft light/dark ground patches, clover/moss blobs, worn earth round places, patchy winter snow. |
| SEASON-021 | systems | Explore, threat, encounter and sect-mission wins count for the season hunt; SeasonTasks.where names the explore place. |
| C-358 | content | found_feather no_shop; almanac texts no longer open with their omen's name (validated). |
| GFX-131 | world-ui | Qingshi's roads read as walked dirt; map.square + Scenery.village_square (big tree, benches, lantern); tree groves. |
| QA-211 | qa | Log/first-hour re-baseline; --log-templates in log_noise.gd; first hour 12.1 lines/month (target 9.5). |
| GFX-129 | world-ui | Role accessories and robe colours for villagers (PixelFigure.accessories_for). |
| WU-530 | world-ui | Map day labels slide clear of region boxes, unexplored regions get a dotted border, journal and map share UIStyle.block. |
| ART-014 | systems | A won fight whose spoils the artifact likes adds one "The artifact stirs" line while a seal is closed, once a day. |
| C-352 | content | forage.signature for Misty Forest, marsh, Azure Peak (new Azure Pine Needles), ridge, market; Mugwort cut outside Qingshi. |
| GFX-128 | world-ui | Frost glints on snow, wooden-rimmed winter planters, market street snow caps no longer rungs. |
| WU-529 | world-ui | Only the nearest owner's name shows over the player; walking NPC names yield to shown place labels. |
| SEASON-020 | systems | SeasonTasks.preview_line: next season's asks in the last 7 days, in Today. |
| SEASON-019 | systems | Year 1 uses the first_year set; later years cycle the others; a third set per season. |
| QA-214 | qa | --season-report in simulate_curious_years: the curious policy never does season tasks (0 of 6 seeds). |
| GFX-127 | world-ui | Scenery.village_yards: footpaths, packed-earth yards, seeded props, varied roofs in Qingshi. |
| C-356 | content | Sect mission pay retuned (gather_spirit_herbs 36, procure_azure_crystal 84); economy baseline refreshed. |
| WU-527 | world-ui | Artifact screen "Grows from" and "Lately" lines; Artifact filter in the message log. |
| WU-526 | world-ui | Market pennants draw inside the stall, the sect gate signboard slides clear of landmarks, far realm tags refresh on any stage change. |
| GFX-124 | world-ui | Dirt roads drawn as walked earth (ruts, stones, worn edges). |
| GFX-125 | world-ui | Marsh pools, reeds, lily pads and standing water under trees; ice and snow-capped reeds in winter. |
| WU-528 | world-ui | World Map side panel in short headed blocks (Today, You here, Shops, Places) with caps. |
| GFX-126 | world-ui | Fallen Star Market streets, cobbles, herb planters, stall props and a scorched ring round the crater. |
| ART-011 | systems | artifact_gains log (last 6, saved), gain_text/energy_sources/next_seal_line, Today artifact line. |
| FOLK-034 | systems | Omen talk hash-picked (no rng draw); village news for bounties and village hunts. |
| ART-013 | systems | energy.tag_mult: beast materials 2x, trophies/ore/blood arts 1.5x, keepsakes refused; Feed list sorted by energy. |
| SEASON-018 | systems | Year 1 hunt tasks ask for the Weak wild boar; test pins no year-1 hunt above Dangerous. |
| QA-210 | qa | test_first_spring.gd: year-1 Spring catch/forage reachable; stag was Deadly (fixed by SEASON-018). |
| WU-521 | world-ui | Stronger mist bands (capped so labels stay readable) and brighter market lanterns. |
| CAL-012 | systems | On an omen day Next steps says what it is good for and where. |
| FOLK-033 | systems | Villagers sometimes mention the day's omen (optional almanac.json talk lines). |
| WU-522 | world-ui | Person labels never sit on their own figure; far NPC realm tags refresh on breakthrough. |
| C-353 | content | Fallen Star Market gets an Auction Ledger Copyist and a Lantern-Hanger job (best repeatable 3 stones/day). |
| ART-009 | systems | The artifact gains energy from stages, realms, first wins, discoveries and secret realm floors; hum + hint when a seal can break. |
| ART-010 | systems | The artifact whispers once per life at 8 moments (data/artifact.json whispers, new log category artifact). |
| QA-035 | qa | Economy sim: disciples take a sect mission every month one is ready; mission vs work stones per profession. |
| ARCH-001 | systems | src/core no longer uses src/world classes (PlaceLooks), pinned by test_core_isolation; arrival warnings use the arrival season. |
| WU-524 | world-ui | The artifact screen: life pips, an energy bar toward the cheapest seal, four power cards, feed/anchor buttons. |
| C-342 | content | 288 more encounters get a scene picture from their region (village, ridge, ruins, woods, reeds, trail, cave). |
| C-351 | content | Every almanac omen has 3 text variants in the village-almanac voice. |
| WU-523 | world-ui | Banners (milestones, new friends) wait until every modal screen is closed. |
| WU-525 | world-ui | The clan screen shows an n x n clan relation grid with coloured standings instead of pair sentences. |
| WU-519 | world-ui | Test audit of every fixed-width HUD line (status, hunt, key strip): all fit or end in an ellipsis. |
| GFX-123 | world-ui | Myriad Peaks Ridge gets crags and wind-streaked snow drifts (map.high crags/drifts); Azure Peak gets crags. |
| SEASON-017 | systems | Dangerous/Deadly season hunt tasks say how: join the village hunt on Day N, or come back stronger. |
| LOG-001 | systems | Dawn folds marks, omen and reminders into at most 3 log lines (VillageCalendar.dawn_lines). |
| FISH-011 | systems | Fishing.is_iced: winter ice-fishing drops weather fish, Today says "ice-fishing at", the trip chops a hole. |
| WU-520 | world-ui | Far NPC labels show the name only (plus a realm tag for stronger cultivators); the full title up close. |
| GFX-122 | world-ui | Paved roads without near-black holes (Scenery.paving_shade); winter boardwalk planks stay brown. |
| GUIDE-237 | systems | Wildlife.region_threat: the travel menu names Dangerous/Deadly beasts; one danger warning per region per season on arrival. |
| WU-518 | world-ui | Crisp small text: subpixel positioning off, normal hinting, and a 14 px floor on UIStyle.label. |
| WU-517 | world-ui | Today card in three headed blocks (Here today, The season's tasks, Around the village), 5 rows each with '+N more'. |
| GFX-121 | world-ui | `hall_ground` on sect halls (stone, planks or terrace): the marsh hall on a stilted boardwalk, Azure Cloud Hall on a pale stone terrace. |
| C-344 | content | Eight Core Formation encounters on Myriad Peaks Ridge (elder's test, rival duel, lightning vein, core-devourer's bargain...). |
| WU-516 | world-ui | The stats panel's region name gets the width it needs; only a name that cannot fit trims with an ellipsis. |
| GFX-120 | world-ui | Mist bands turn blue-grey on snow (`--fog` shot flag); every fishing place stands at its jetty's land end. |
| FORAGE-006 | systems | Optional `forage.signature` takes forage slot 0 when in season; Guidance lists it first (data in C-352). |
| QA-208 | qa | Balance baseline refreshed, drift explained per commit (parts 3 and 5); log noise 8.6 -> 11.6 lines/month. |
| FOLK-032 | systems | Generated villagers keep 64 px from travel places and the arrival point and stand 28 px apart. |
| GFX-119 | world-ui | Fallen Star Market's `map.market`: awning stalls, handcarts, lantern strings and shoppers walking stall to stall. |
| TODAY-004 | systems | 'Tomorrow: <Name>.'; market day, market line and wanted line fold into one; omen text may be an array. |
| CAL-011 | systems | Dawn posts the day's omen (category almanac); the calendar reminders end with tomorrow's omen. |
| WU-515 | world-ui | Roamer spots keep 260 px from every travel place and the spawn; wander targets never enter the ring (reviewer wired the live roamer). |
| C-350 | content | Repeatable paid errands in Misty Forest (Woodcutter Bai) and Fallen Star Market (Porters' Foreman). |
| FISH-010 | systems | CastBar posts only the quality line; GameState.fish alone posts slip lines (one fishing story in the log). |
| C-349 | content | Six more almanac omens (fishing, gathering, trade, gifts, practice). |
| WU-514 | world-ui | The arrival banner keeps only Qi and danger; today's line is said once (log and Next steps). |
| WU-513 | world-ui | Almanac line under the Today date header; omen glyphs, legend and name on the calendar. |
| WU-507 | world-ui | Stats panel: region name on its own row with a coloured Qi chip, ellipsis on the sect line. |
| GUIDE-236 | systems | Guidance.sect_home_hint: a new disciple is told where their sect's home hall is and what is there. |
| SECT-006 | systems | Steward chores at your own sect hall (spec docs/specs/SECT-006.md). |
| GFX-118 | world-ui | Misty Forest mist bands stronger (map.mist), summer trees in leaf. |
| CAL-010 | systems | Almanac (data/almanac.json, Almanac system): a daily omen boosts fishing, gathering, gifts, selling or practice; shown in the journal. |
| GFX-117 | world-ui | Ground shadows under every figure and a player outline/ring so you stand out in the crowd. |
| WU-510 | world-ui | Slimmer arrival banner that leaves the village visible. |
| GFX-116 | world-ui | Winter streams freeze, jetties run out over the water, the ridge gets map.high. |
| GUIDE-235 | systems | Sects.contribution_value: honest mission pay net of consumed items; cleaner Earning lines. |
| FISH-009 | systems | Regression test: a fresh character's first Qingshi trip always lands a fish (core was already right). |
| WU-511 | world-ui | LabelLayout.person_offset: NPC names never sit on place names; stats panel alpha. |
| C-348 | content | Project news lines for the well, jetty and terraces; three more family birthday lines. |
| GFX-115 | world-ui | Scenery.water_decor: drifting glints, lily pads on clear ponds, reed tufts on murky ones, stream banks and pebbles by bridges. |
| C-346 | content | A guest_line for each of the four festivals in its own mood. |
| WU-509 | world-ui | The Today tab skips a main card that only has People lines; the date heading moves to the first card with lines. |
| GUIDE-234 | systems | Earnings: a sect mission row for a disciple at a hall (stones a day, contribution; Dangerous+ skipped). |
| WU-508 | world-ui | Labels over the player's body fade to 35% (LabelFade.alpha_for); a place label under the [E] chip hides. Parts 3-4 -> WU-511. |
| SEASON-016 | systems | Optional season_tasks.json project `news` lines, used 70% of the time for that project's stage news; the jetty ships 2. |
| C-347 | content | Repeatable headman errands in Qingshi: chore_odd_jobs (2 days, 9 stones, weekly), chore_haul_water (1 day, 4 stones). |
| GUIDE-233 | systems | Earnings.one_time_rows: up to 2 "Once:" headman jobs on the Earning card; one beginner's-luck line after "got away". |
| GFX-114 | world-ui | Winter look: snow-blue tree shadows, snow-capped woods sites, dormant herb beds, ice holes at frozen jetties. |
| GFX-113 | world-ui | Azure Peak map.high: lanterned stone stairs, railed hall court, cloud wisps, a cloud-sea band, leaning pines. |
| GFX-112 | world-ui | Roads drawn per ground (Scenery.path_tiles): slabs on scree/paved, planks on murky bog, a muddy track with puddles, rutted grass; snowy edges in winter. |
| GUIDE-232 | systems | Earnings.far_row: one neighbouring-region row when it pays 1.5x after the round trip; the journal and empty-purse hint name it. |
| FOLK-031 | systems | People card festival-guest line: friends who cheer (max 3 names) and last year's champion; optional world_events.json guest_line. |
| GUIDE-228 | systems | HUD short form of the meal-before-a-fight hint ("Eat Eel Congee: 55 -> 63"). |
| C-341 | content | Herb Slope Terraces stage texts, done_line and done_text in the village's voice; Herbalist Lan likes spirit_herb. |
| C-204 | content | Talisman Master income checked (d365 471 vs 512/373/314): no change needed. |
| WU-506 | world-ui | encounters.json scene and regions.json map.wild_look; PlaceLooks.scene_look; the strip draws the right place (10 scenes set). |
| WU-505 | world-ui | BeastArrow.clamp_marker keeps the beast pointer off HUD panels; strict label test covers all six regions. |
| FISH-008 | systems | A first fishing trip that comes home empty lands one common fish (Fishing.beginner_catch). |
| GUIDE-230 | systems | Earnings chore rows only from repeatable, non-negative, enemy-free deeds (Deeds.is_repeatable); one festival line on its first day. |
| GFX-111 | world-ui | Cliff rims, cliff landmarks and relief ledges drawn as jagged shaded rock (Scenery.jagged_outline). |
| CAL-009 | systems | Calendar and Today list your own, your spouse's and children's birthdays; a birthday chat with family gives +3 favor (family_birthday_lines). |
| C-340 | content | player_birthday_gift for Herbalist Lan, Hua Qingyi, Ye Zhuoran and Bai Qingwu (new found_feather); no more promises of missing mechanics. |
| WU-502 | world-ui | The Herb Slope terraces are drawn by stage (--terraces=N). |
| GFX-109 | world-ui | Myriad Peaks Ridge and Azure Peak get code-drawn relief: lit rock ledges, boulder clusters, snow drifts (map.relief). |
| WU-500 | world-ui | Qingshi jetty posts stand only in or at the pond; strict label-vs-footprint test fixes 8 Qingshi pairs. |
| C-334 | content | encounters.json `figure` set on ~260 encounters with a clear subject. |
| C-335 | content | 10 trophy_comment lines and wall-fit descriptions for all 11 great-beast trophies. |
| GUIDE-227 | systems | Far reminders keep events you can still reach; Earnings gathering row models herb lore, bonus units and weather; missing chore/craft tests. |
| FOLK-030 | systems | Optional npcs.json player_birthday_gift given with the villager's birthday line once a year (Hunter Ma: 2 venison). |
| GFX-110 | world-ui | Map margins use the region's ground fading to dark; regions.json map.edge (hedge, treeline, wall, cliff, reeds) on all six regions; --edge shot flag. |
| QA-042 | qa | First Core Formation year sim (realm 3) in balance.sh plus a loose guard; fights there are almost all trivial (-> C-343). |
| WU-501 | world-ui | Season card strip in the season's own colours; encounter strip draws the explored place's look (GameState.last_explore_look). |
| GUIDE-229 | systems | Guidance.empty_purse_hint names the best Earnings row when stones run short. |
| SEASON-015 | systems | Fourth Qingshi project: the Herb Slope Terraces (3 stages, +10% chance of an extra herb unit each). |
| WU-504 | world-ui | Journal Today tab gets "Earning here" and "People today" cards (Guidance.people_today_lines). |
| C-339 | content | items.json icon on 32 items (lanterns, food, drink, charms, scrolls). |
| RV-019 | world-ui | screenshot_screens.gd runs again in --first-hour/--title/--creation; the Qingshi jetty sits on the pond. |
| WU-495 | world-ui | One season card (strip, Looking back, Coming up) replaces the recap and kickoff banners; waits for the realm card. |
| FISH-007 | systems | Fishing rank gives bonus draws on a caught trip (Fishing.bonus_draws), so rank shows in income. |
| CAL-008 | systems | Far festival/event/realm reminders carry the travel time or are dropped when you cannot arrive in time. |
| GUIDE-225 | systems | Hints probe with swap-and-restore instead of deep-copying the character. |
| C-338 | content | Fishing prices and weights cut so a Novice earns about 1.5-2.5x a gathering day. |
| GFX-105 | world-ui | A code-drawn pixel title scene behind the main menu. |
| GFX-106 | world-ui | Item icons by kind (items.json `icon`, ITEM_ICON_KINDS): food, drink, lantern, charm, trophy and more. |
| GFX-107 | world-ui | Fight backdrops: far ridge, near layer and foreground props per region (DuelStage.backdrop_layers). |
| GFX-108 | world-ui | The world map is a parchment map with terrain per region. |
| GUIDE-226 | systems | Earnings.earning_options: stones per day for the best chore, gathering, fishing and craft here; journal "Earning here". |
| C-336 | content | player_birthday_line for every named Qingshi villager and every named villager with a birthday. |
| WU-499 | world-ui | Blossom Crack, Old Shrine and the Old Well labels clear their neighbours; no empty band above the map. |
| C-337 | content | Season recap templates: 3 per key plus quiet lines, in the village chronicle voice. |
| WU-498 | world-ui | The Wandering Merchant moved off the pond corner; Qingshi's pond, jetty and rock labels no longer overlap. |
| QA-203 | qa | Part 1 of the shot pass: `--hud-panel` crops right at 1280x720, the multi-region run clears the log per region (rest -> QA-207). |
| C-331 | content | Every dish-teaching villager has a `taught_dish_line` in their own voice. |
| C-313 | content | Two Foundation missions per sect hall; the Qi Refining missions they replace stop at Qi Refining. |
| WU-497 | world-ui | Character creation in two columns: framed pixel portrait, element bars, talent badge, attribute bars. |
| FOLK-029 | systems | Optional npcs.json `player_birthday_line`: a villager's own words on your birthday. |
| SEASON-014 | systems | The season recap's lines live in data/season_tasks.json `recap` (templates, own rng stream). |
| GUIDE-224 | systems | `route_days(..., ignore_realm_gates)` replaces a character copy per HUD refresh; the recap names the village project stage. |
| WU-496 | world-ui | screenshot_screens.gd opens screens through the HUD's modal path; `--trophies` check. |
| SEASON-013 | systems | A season kickoff banner: village tasks, festivals and in-season beasts/forage of your region. |
| QA-206 | qa | tests/sim/simulate_fishing.gd and a fishing balance section (Novice/Angler/Old Hand, jetty 0 and 3, vs gathering). |
| C-310 | content | 3 win and 3 lose lines per festival contest; rival festival lines grown to 6+6. |
| COOK-003 | systems | Cooking a dish a friend taught you: that friend's next chat within 14 days says their taught_dish_line (+3 favor, once per dish). |
| WU-491 | world-ui | The region name card is dismissed when a HUD modal opens; the combat report rating uses the HUD's wording and odds; 4+ choice encounters use a 72 px strip. |
| GUIDE-223 | systems | Short forms for the HUD fair-fight and hunt lines; whole-phrase Today shortening; realm-gated trip days. |
| C-329 | content | trail_done_text for the four great-beast trails, real names for the great_trail milestones, 6 news.great_trail lines. |
| C-333 | content | folk_greetings.player_birthday grown to 10 lines (no per-NPC field existed -> FOLK-029). |
| ENC-014 | systems | Optional encounters.json figure (none/beast/robed/villager/child/elder/spirit/treasure/corpse), read before the tag guess; 12 examples. |
| WU-492 | world-ui | Crafting window: nearest two sources per missing ingredient (+N more), All sources toggle, scrolling detail with pinned buttons. Planner shot: fits 1280x800. |
| GFX-104 | world-ui | Explore woods draw five shaded crowns with trunks and a path; herb woods add sprigs. Planner shot: reads as woods. |
| WU-493 | world-ui | Family screen: framed 5x portrait, list-row figure icons with realm/age, died-at-age lines, empty-family line. |
| FOLK-028 | systems | On your birthday the family dish waits when you enter or wake at the Family Home; without family a Close friend leaves a small gift. |
| SEASON-012 | systems | Season recap (LifeStats.season_summary, season_start_stats snapshot, HUD banner): village tasks, project, up to 3 activity lines. |
| WU-494 | world-ui | Hung trophies draw as plaques on the home's wall; the pond jetty builds up by stage; a cake marker over the player on their birthday; --jetty=N. |
| C-332 | content | Jetty stage texts in the village's voice; the Pearl-Backed Bream bites at the Qingshi pond once the jetty is whole; Hunter Ma likes it. |
| QA-204 | qa | Clean balance baseline: every drifting section explained and refreshed; `--check` is trustworthy again. |
| WILD-022 | systems | Hang up to 3 great-beast trophies at your home (Trophies, trophy_menu): +1 renown a month each in that region; visitors remark on them (family.json trophy_comment). |
| SEASON-011 | systems | After the well, finished season sets repair Qingshi's Village Pond Jetty in 3 stages (+5% catch each); the whole jetty unlocks a gated pond fish. |
| WU-490 | world-ui | The hen coop is a pixel coop (Sprites key `coop`); hens gather and peck by it on a fed day. |
| WILD-021 | systems | Beating the last great beast of a region's trail sets great_trail_done_<region>, posts trail_done_text and earns a great_trail_<region> deed. |
| C-330 | content | festival_memory_line for every villager who can invite you to a festival, 6 more festival_memory greetings. |
| WU-489 | world-ui | The message log hides until its first line; crossroads labels in Qingshi no longer touch. |
| WU-488 | world-ui | The encounter card opens with a 600x120 scene strip (region backdrop, player, a beast/robed/treasure figure from the encounter's tags and id words). |
| FOLK-027 | systems | A rolled player birthday (age still counts at New Year): friends greet you that day (+2 favor once a year), family gives you a dish; sheet shows "Born:". |
| C-328 | content | festival_lines for every named villager in a festival region, 8 more folk_greetings.festival lines. |
| GUIDE-222 | systems | regions.json short_name; Guidance.short_goal shortens the HUD goal line; short_hint has fight-line short forms (the HUD fair-fight line itself still unshortened, see GUIDE-223). |
| C-327 | content | Middle steps on the Misty Forest, Azure Peak and Marsh great-beast trails. |
| GFX-103 | world-ui | Region signposts fit the full name (wider board, smaller font, two lines); regions.json map.water clear/murky/icy ponds. |
| GFX-102 | world-ui | Gather sites take a regions.json look (patch, rubble, crater, crystal, frost, terrace, bog). |
| GFX-101 | world-ui | The player has a light outline and darker shadow; the target highlight is four gold corner brackets. |
| WU-484 | world-ui | Generated villagers and walkers keep off building footprints and the gate (Npcs.place_keepout/settle_stand); named shopkeepers stand at their door. |
| WU-485 | world-ui | Painted camera margins on all four sides (World.margin_rects); festival caption no longer covers the [E] chip; choice menus fit their content. |
| GFX-100 | world-ui | regions.json map.building_style (thatch/tile/stone/stilt/log) recolours and reshapes buildings per region; contact shadows. Planner shots 12:10: Azure tile and marsh log/stilt read well. |
| WU-486 | world-ui | Emote bubbles (love/happy/sweat) over villagers on gifts, friend scenes and lessons; ! bubble for waiting lessons (Folk.gift_reaction, EmoteBubble). |
| WU-487 | world-ui | screenshot_first_hour.gd --realm-open; SecretRealms.next_open_day_in_region; open clefts and gates read as open. |
| GUIDE-220 | systems | Guidance.short_hint / hints(short=true) squeeze HUD Next steps to 42 chars; journal keeps full text. |
| GUIDE-221 | systems | Today lists what an open festival stall sells and announces tomorrow's fixed-date festival; calendar entries list up to 4 wares. |
| CRIT-002 | systems | Village Hen Coop (coop place type): Scatter grain once a day so tomorrow's hens lay surely (hen lays.feed data). |
| FOLK-026 | systems | A Close friend who came to a festival contest as your guest recalls it on the first chat within 10 days (+2 favor once). |
| WU-483 | world-ui | Walking villagers' stops keep 40 px off travel points and 24 px off place rects (Npcs.nudge_stop); labels on a building move below the figure. Planner shots: the marsh gate and roof cases remain -> WU-484. |
| GFX-099 | world-ui | UIStyle.panel_style() is a code-drawn FramedPanel (gold outer line, inner line, corner brackets); bars get a fill outline; key bar draws key caps. |
| WILD-020 | systems | Great-beast `return` nests to any depth (Wildlife.great_chain); _great_pick walks the first unbeaten step; rumor, trophy and village book follow the chain. |
| C-314 | content | Festival stalls sell 4-6 wares each (11 new items: charms, kites, cakes, lanterns, soups); four villagers like some of them. |
| WU-482 | world-ui | Cake marker over a friend on their birthday, "- birthday today" on the [E] chip, Cook menu hints "???" taught dishes, People cards turn the birthday gold within 7 days; --birthday= shot flag. |
| GFX-098 | world-ui | Secret-realm entrances take a regions.json look (rift, cleft, seal, gate, tomb, pavilion) with closed and open templates; PlaceLooks.REALM_LOOKS. |
| FOLK-025 | systems | Villagers say a festival line once per festival per year (npcs.json festival_lines, family.json folk_greetings.festival); birthdays win. |
| GUIDE-219 | systems | find_note skips untaught dishes; lessons_waiting skips a friend who taught today; EXPLORE_LOOKS moved to core PlaceLooks. |
| C-326 | content | Birthdays and birthday_lines for the 15 other named villagers, 5 more birthday_thanks lines, a catfish like for Old Monster Gui. |
| GFX-097 | world-ui | Festival bunting at 2x with pennants, 6-8 poles, red/gold ground cloth; festival looks in data/world_events.json `decor`; no forage in the ring; bottom camera band painted. |
| GFX-096 | world-ui | Field landmarks follow the season (sprouts, tall rows, golden rows, snowy furrows); the rented field draws tilled beds (Scenery.field_look). |
| GFX-094 | world-ui | Forage pickups are 16x16 sprites at PX=2 (sprig, mushrooms, ore, sack) with a shadow; items.json forage_tint. |
| C-323 | content | Elder Mo, Xiao Ling and Hunter Ma get festival spots just outside the festival ring. |
| FOLK-022 | systems | Named NPCs take an optional birthday {month, day} and birthday_line; liked gifts that day post a birthday_thanks line. |
| GUIDE-218 | systems | Today lists a named friend's birthday and a waiting lesson with where they stand; the journal lists waiting lessons. |
| COOK-001 | systems | Taught home meals (recipes.json taught), CharacterData.known_dishes, learn_dish effect; Cook lists only known dishes. |
| C-324 | content | The tiger's failed back-away gives the torn_shoulder injury; its offering and the fevered child's take tag offers. |
| GFX-095 | world-ui | Explore places take a regions.json look (cave, woods, ruins, reeds, ridge, trail) drawn by PixelPlace templates. |
| WU-480 | world-ui | People cards grow to fit; a reached, untaught lesson reads "Talk to <name> to learn something". |
| WU-481 | world-ui | Place labels outrank villager and beast labels; NPC spots validated 40+ px from signposts. |
| C-325 | content | Xiao Ling, Hunter Ma and Herbalist Lan teach the four taught dishes through learn_dish lessons. |
| GFX-091 | world-ui | Misty regions (map.mist >= 0.5) draw 3-5 soft mist bands that drift sideways (MistBands), still under reduce_motion. |
| WU-478 | world-ui | The [E] chip follows its target every tick; festival crowd figures keep 28 px clear of the player. |
| C-321 | content | Real FOLK-020 lessons for Elder Mo, Xiao Ling (cooked dishes), Hunter Ma, Herbalist Lan and Hua Qingyi. |
| WU-477 | world-ui | Village book people cards show "Taught you: <effect>" or "At <tier>: ???" per lesson. |
| FOLK-021 | systems | Friend scenes may need a weather; lessons only where the teacher stands; friend_scene carries gift_id; new lesson_taught signal. |
| ENC-012 | systems | Effects key `injury`; encounter choice `offer {tag,count}` (disabled without goods, takes the cheapest). |
| QA-205 | qa | SeasonTasks.project_index replaces Well.project_index; tools/test.sh compiles every tests/sim/*.gd with --check-only. |
| GUIDE-217 | systems | Today lists "Hen's Egg by the coop (N left)"; the festival line uses ends_phrase on its last two days. |
| GFX-092 | world-ui | Friend card gift row shows the item icon; eggs and well water float "+1 <name>" above the player. |
| GFX-093 | world-ui | Festival poles with bunting ring the square (lanterns glow at night festivals), plus a festival look (boats/drum, willow/kite); FestivalDecor.layout. |
| WU-479 | world-ui | A lesson shows on the friend scene card with the teacher's portrait and a gold "You learned: ..." line, queued like friend scenes. |
| C-322 | content | Four Well Water / Hen's Egg dishes and six more project_stage news lines. |
| C-320 | content | Mist-Crowned Tiger: fight, back away (spirit check; a failure costs a day and Shaken Nerves) or leave 2 venison for forest renown. |
| CRIT-001 | systems | Qingshi's hens may leave a Hen's Egg by the coop each day (Critters.eggs_today, egg_pickup place, per-day world flag). |
| WU-476 | world-ui | The friend scene card shows the villager's figure at 5x in a framed portrait beside the text. |
| SEASON-010 | systems | Each Founder's Old Well stage posts a project_stage news line; villagers greet you about it. |
| GUIDE-216 | systems | Journal fight lines use the Easy/Fair prefix with odds once; event and festival lines say "ends today" / "last day tomorrow". |
| GFX-090 | world-ui | Qingshi's festival square moved to [660, 800]; villagers and crowd stand on a ring off stalls and landmarks; validated 160 px from map edges. |
| GFX-087 | world-ui | The Founder's Old Well is drawn by project stage (weeds, rope and bucket, roof, ribbon), labelled (n/3) until whole; --well=N shot flag. |
| FOLK-020 | systems | Named villagers can teach one lasting lesson per friendship tier (npcs.json lessons, Folk.due_lessons, GameState.lessons_for). |
| C-319 | content | Work, market, rain and rest spots for the 15 other named NPCs in five regions, 40 px clear of places and landmarks. |
| C-311 | content | Season task set 1 audited; a second 3-task set per season and a keepsake payout per season (lantern, realgar wine, moon cake, osmanthus wine). |
| FOLK-019 | systems | Named NPCs with dialogue say one remembered line when it opens: gift memory, else village news once per item. |
| WU-475 | world-ui | Crowds show at most 3 nearby labels (LabelLayout.crowd_keep); the [E] chip falls back to just above the figure. |
| RV-018 | world-ui | Draw water on the Founder's Old Well once whole (need line before); the season board names the current village project. |
| WU-474 | world-ui | The interact prompt is a compact chip beside its target (also when the label is hidden); the fallback is text-sized. |
| QA-202 | qa | src/ui EventBus/GameClock lambda connects became bound methods; the signal audit builds and frees the HUD twice. |
| FOLK-017 | systems | Named villagers get daily spots (work, market, rain, festival, rest weekday) via Folk.spot_for; they walk there on a new day. |
| C-316 | content | Friend and close-friend scenes for Elder Mo, Xiao Ling and Hunter Ma, plus 4 any-villager scenes, gifts on most. |
| WU-473 | world-ui | Combat report floats damage numbers (gold on solid/critical, grey on glancing) and a technique banner per blow. |
| C-318 | content | Six village news lines per kind (contest_win, great_beast, shrine_stage, season_done, breakthrough). |
| GFX-088 | world-ui | Hens run from the player and drift back, ducks paddle away, butterflies rise (Critters pure helpers, CritterLayer). |
| GFX-089 | world-ui | Misty Forest: darker bluer ground, 120 mostly-pine trees, mist all year, new map.decor.edge_belt. |
| FOLK-018 | systems | World flag gift_memory keeps each villager's last gift; the next chat within 30 days says a line; village book shows it. |
| SEASON-009 | systems | Season tasks may be `sets`; SeasonTasks.tasks_for picks sets[(year-1) % n]. |
| WU-472 | world-ui | The key-hint bar fades while the player stands behind it; camera limits let the player scroll clear of the HUD. |
| GUIDE-215 | systems | Next steps: nearest fight first with route days, away chores rated, odds once, festival end worded as last day. |
| FOLK-016 | systems | EventBus.friend_scene carries npc id and gift name; the card shows "They give you X."; waits for the contest card. |
| SEASON-008 | systems | After the shrine, finished season sets restore the Founder's Old Well in 3 stages (+5% crops each); whole well gives Well Water daily. |
| C-312 | content | Foundation roamers in the marsh and ridge (Grey-Fang Alpha, Moon-Ridge Elk, Mire-Scale Caiman, Mist-Shrouded Leopard). |
| WU-470 | world-ui | Calendar day number and icons on one row so labels fit; every festival day tinted with a band, the name on day 1. |
| WILD-020 | systems | Wild regions list in-season forage and fat beasts from the window start on the calendar and Today. |
| FOLK-015 | systems | The newest deed is village news for 7 days (world flag village_news); villagers greet you with it. |
| CAL-008 | systems | A running festival marks every one of its days on the calendar (festival_day entries); Today says day n of N. |
| GFX-086 | world-ui | Hens, ducks and butterflies in Qingshi (`map.ambient_critters`, Critters + CritterLayer), by season, seeded per day. |
| WU-469 | world-ui | Season board: drawn check boxes, the place on a dim second line only when the text lacks it, modal sized to content; shop notes under the title. |
| WU-471 | world-ui | Next steps lines get a kind icon (goal, fight, today, season, other); `--hud-panel` shot. |
| QI-003 | systems | Exploration.effective_density + format_density: one qi number in the HUD, arrival card, travel note, map and abode hints. |
| C-317 | content | First great beasts capped at Qi Refining; their returns and the crane/ram retuned as Foundation fights; baseline refreshed. |
| QA-201 | qa | No lambda connects to EventBus/GameClock in src/world; test_signal_audit scans src/world. |
| FOLK-014 | systems | any_villager scenes only for living sect-less villagers of the region; SeasonTasks.where memoized per day; "people" log category. |
| GFX-085 | world-ui | Qingshi has a festival square: the contest stall and its crowd gather there, clear of every place; mortal villagers drop "(Mortal)". |
| WU-467 | world-ui | A friend scene card (figure, name, text, focused Close), queued behind dialogue and road cards. |
| GFX-084 | world-ui | Shrine incense smoke and a warm altar glow only while the incense burns; a restored stage in view plays a confetti puff; `--incense` shot. |
| WU-468 | world-ui | Next steps lines capped at ~2 wrapped lines, cut at a clause; the Today line shows only its first item. |
| FOLK-013 | systems | Friend scenes: optional npcs.json `scenes`, one a day on talking to a friend at the right tier, some with a gift; EventBus.friend_scene. |
| QA-200 | qa | Tests that change Settings fail unless they restore them; settings.cfg checked after the run; `--calendar-month=N` shot. |
| GFX-083 | world-ui | One decoration per festival (boat prow and drum, lanterns, moon disc, willow and kite), festive trim on festival_only stalls; `--festival-stall=` shot. |
| WU-466 | world-ui | Qingshi's bounty board opens a Village tasks modal (tasks, where, reward, shrine stage). |
| GUIDE-214 | systems | SeasonTasks.where names the place for each season task; journal, board and HUD use it. |
| SEASON-007 | systems | Light 1 Village Mugwort a day at the restored shrine for +5% qi in Qingshi that day (timed qi flag); Today line. |
| WILD-019 | systems | Optional `max_realm` on great beasts and their returns; Wildlife.great_enemy_for picks the slot's beast for a character. |
| TODAY-002 | systems | The arrival line posts once per day and region and names the pickups; the in-season line once a season per region. |
| GFX-082 | world-ui | Grass variants within 3% luminance (no blocky ground); decor kept 40 px off gates and travel places; Azure pine moved off the gate. |
| QA-198 | qa | Screenshot flags --festival, --contest, --practice, --regular, --journal; marked calendar days reach Today. |
| FEST-011 | systems | Invitation reminder only near the festival; the invited friend is not a contest entrant; the rival is marked by id. |
| MISSION-003 | systems | Optional `max_realm` on sect missions (skipped and refused above it), validated. |
| C-315 | content | An autumn-only Mist Fox roams Misty Forest for Foundation players; test: every season hunt target roams for Qi Refining and Foundation. |
| FEST-012 | systems | Merchant places may be `festival_only`; four festival stalls (Dragon Boat, Lantern, Qingming, Mid-Autumn); Today and calendar say so. |
| GFX-081 | world-ui | The Old Shrine in Qingshi drawn in five stages from rubble to painted and lit, label (n/4); `--shrine=N` shot. |
| SEASON-006 | systems | Each finished season set restores one stage of Qingshi's shrine; four stages give +5% qi in Qingshi. |
| GFX-079 | world-ui | Azure Peak: grey-green ground, `map.scree_density`, stone steps to the hall, a cloud band, 30 trees and boulder groups. |
| C-272 | content | Heart visions for Soul Formation, Void Refinement, Body Integration, Mahayana and Tribulation Transcendence. |
| WILD-018 | systems | Roamer `max_realm`, return beasts' own `min_realm`, Mist-Shrouded Leopard for Foundation; Foundation <50% fights 29 -> 195 (C-312 (3)). |
| C-309 | content | Spring and summer in-season beasts in Misty Forest and Hunter Ma, so the village hunt runs every season. |
| WU-464 | world-ui | Same-day identical log lines fold into one row with (xN); the arrival season sentence is not repeated. |
| GUIDE-212 | systems | Even fights sort before easy ones and the HUD says "Easy fight" for the latter. |
| WU-463 | world-ui | Contest card names who cheered and marks the rival; keepsakes get their own glyphs, unowned ones greyed. |
| GFX-078 | world-ui | Calendar in 7 columns under a weekday header, day number, 20 px icons and a label per cell, grouped Next line, hunt glyph. |
| WU-462 | world-ui | Season tasks on the journal Today page, a HUD line when one is left, and a banner when the set is done. |
| C-308 | content | Foundation twins of weak Qi-Refining fights (leopard, alpha, chieftain, corpse puppets), two sensed Dangerous foes; >95% rated fights 90% -> 75%. |
| WU-460 | world-ui | Village book Festivals page: one card per contest festival with last placing, champion, streak and keepsake. |
| MARKET-012 | systems | A regular hears a stall's wanted item the day before an open day (reminders, Today, calendar). |
| GFX-077 | world-ui | Great roamers draw at 1.6x with a wide shadow and a danger aura ring; label and hit box follow. |
| QA-196 | qa | Combat scan counts great-return beasts; full balance --check rerun and baseline refreshed with explained diffs. |
| SEASON-005 | systems | data/season_tasks.json: three village tasks per season (catch, gather, hunt, contest, sell_wanted) with a reward. |
| FOLK-012 | systems | Friends of the region cheer in a contest (+1 each, max 3); a Close friend invites you the day before. |
| WU-459 | world-ui | Calendar: Enter/A on a future day picks a label to mark; red seal, Marked line, Unmark. |
| WU-458 | world-ui | Journal opens on a Today page: date, weekday, weather and one icon row per today line. |
| FEST-010 | systems | Contest results kept per festival (last 10 years); history and history_lines; win/lose text lists. |
| FEST-009 | systems | The met, living rival within one realm enters every festival contest, remarks on it, festival tally kept. |
| WILD-017 | systems | The village hunt takes its posted days, doubles spoils, a loss ends the season's hunt; on the calendar and Today; a hunter NPC leads it. |
| GFX-076 | world-ui | Gate: two 64 px posts, a lifted roof and a hanging name board; decor and villagers keep clear; grotto moved off the Azure court. |
| QA-197 | qa | Screenshot scripts run to the end (--great shot last, road card waits for its line). |
| WU-457 | world-ui | On a festival day whose contest you have not entered, the stall says '<contest> today' and up to 4 villagers stand round it. |
| C-273 | content | Neighbourly asks 7 -> 18: region-bound and seasonal, items from each region's own tables. |
| C-303 | content | Ten more road encounters: market and ridge routes, spring/winter, fog/snow, a sect-only and a rogue-only Foundation pair. |
| CAL-006 | systems | Mark up to 5 future days with a calendar label (GameState.mark_day/unmark_day); a reminder the day before and on the day. UI: WU-459. |
| GFX-075 | world-ui | An edge arrow points at an off-screen great beast, tinted by danger, with its name; clear of the HUD panels. |
| MARKET-011 | systems | Selling one item to one merchant more than 5 times in 7 days lowers its price 10% per extra unit (floor 50%), recovering daily; shown on the shop row. |
| FEST-008 | systems | In the 7 days before a contest, the festival's practice place offers a 1-day practice: +2 per day to that year's roll, max +6. |
| WU-454 | world-ui | A contest podium card after each festival contest: standings with You marked, prize and win/lose text, gamepad focus, queued behind the road card. |
| WU-453 | world-ui | The shop title says what a regular gets (or how many market days to go); the journal market line marks the stall (regular). Landed from the -ready branch. |
| WU-456 | world-ui | The explore site offers 'Set bait on the trail' on a great beast's tracks day (disabled with the bait names when none is held). |
| QA-045 | qa | Foundation year sim records rated odds and adds --threats=fight: 91% of Foundation fights are rated >95%, so the first Foundation year is too easy -> C-308. |
| TODAY-001 | systems | Guidance.today_lines / GameState.today_lines: what today holds (festival, great beast, market, wanted item, in-season beasts, forage, reminders, season end). |
| C-306 | content | Each contest pays 1st/2nd/3rd: a keepsake for 1st, favor with the village, renown for the winner. |
| C-307 | content | Qingming moves to month 3 so spring has a festival. |
| SEASON-004 | systems | The season-ending line uses plurals, thins fat roamers instead of dropping them, and names missed festivals. |
| GFX-074 | world-ui | The mountain gate stands 250 px in with its board on the map side, clear of the exit label; the marsh court has dark flagstones, steps, lanterns and reeds. Still reads as one pole: GFX-076. |
| WILD-016 | systems | The village hunt: on the first market day of a season with an in-season beast, Qingshi's board offers a joint hunt (hunters' strike, double spoils, +1 favor with the villagers). Fixes and all-year hunts: WILD-017, C-309. |
| QA-195 | qa | GOAL-011 integration test (HUD goal text Middle, then great beast). Balance part moved to QA-196. |
| GFX-073 | world-ui | World labels are clamped inside the visible screen, clear of the HUD panels. |
| C-305 | content | A Dragon Boat Festival in Qingshi (month 5) with a boat race contest. |
| C-301 | content | Bog King Toad, Cloud Crane and Thunder-Horn Ram come back angrier as return beasts with their own trophies. |
| C-302 | content | Rain Cap, Fogbloom and Frostbell each go into a recipe. |
| SEASON-003 | systems | Three days before a season ends, one line names what leaves with it. |
| WILD-015 | systems | Bait a great beast's trail on its tracks day (GameState.bait_offer/set_bait); it walks weakened. No UI yet (WU-456). |
| FEST-007 | systems | Last year's contest champion is named on the calendar, enters again, and three wins in a row earn a milestone. |
| GOAL-012 | systems | Great-beast wins remember the realm they were won in; road goals use it and point at return beasts. |
| FEST-006 | systems | Each festival has a once-a-year contest against the region's villagers: placing, prizes, favor, renown. |
| WU-452 | world-ui | A road encounter opens after the road card finishes, not under it. |
| GFX-072 | world-ui | Great-beast prints walk as a close, dark trail you can follow. |
| GFX-071 | world-ui | The mountain gate spans the road, the Azure court leaves the Grotto free, the Great Cloud Crane is visible. |
| MARKET-010 | systems | The Night Market Stall sells its untagged wares again besides the rotating picks (reserved `untagged` tag). |
| C-299 | content | Rotating and wanted pools for the Night Market Stall and the Corpse Peddler's Skiff (open days 6 and 21). |
| WU-451 | world-ui | The trophy shelf shows a second slot for a return beast; the road goal names the active great beast. |
| WU-450 | world-ui | A trail of great-beast prints (hoof, three-toed, webbed, paw) on its tracks day and its own day. |
| MARKET-009 | systems | Selling a stall's wanted item on 3 market days makes you a regular: 10% off its rotating wares and one extra pick. |
| GOAL-011 | systems | Four Foundation road goals (Middle, a great beast of the realm, a Core Forming Pill source, Peak then attempt). |
| GFX-067 | world-ui | Smithy chimney with furnace mouth and smoke; the map's "!" marker has a backing. |
| TRAVEL-001 | systems | Road encounters take `road_regions` (x2 weight) and read the destination's weather; six route encounters. |
| GFX-070 | world-ui | Sect court extends south with a paler walk and shadow; the gate is a roofed arch with a hanging name board. |
| C-300 | content | `in_season` on beasts in Misty Forest, Azure Peak, the marsh and the Ridge; validated against `seasons`, max 2 per region. |
| WILD-014 | systems | Great defs take a `return` beast: after the first win the slot spawns it on the same weekday with its own trophy (Scarred Old Tusker). |
| GFX-069 | world-ui | Great beasts rank after the target in the label spread; [E] chip and highlight box are blockers; re-spread every 0.25 s on movement. |
| WU-447 | world-ui | RoadCard emits `finished`; the arrival banner waits for it; the card names the road encounter. |
| SEASON-001 | systems | `Guidance.season_digest`: forage, roamers, festivals and weather posted once on a season's first day. |
| WU-445 | world-ui | Rotating stalls open today get bunting and a sparkle; map detail and shop title name the new wares. |
| WILD-013 | systems | Roamer entries take `in_season`: spoils roll twice in those seasons and the arrival line says so (mist fox autumn, mist python summer). |
| WU-443 | world-ui | A road card on travel: fade, "From -> To · N days" with a filling dotted line; any key skips; reduce_motion cuts. |
| MARKET-008 | systems | A rotating stall may want one pool item each market day and buys it at x mult (max 5 a day); Sell tab and journal say so. |
| C-296 | content | Weather finds: Rain Cap Mushroom (Qingshi, rain), Fogbloom Moss (marsh, fog), Frostbell Herb (Ridge, snow). |
| C-297 | content | Every great beast has a nameless hunter's rumour, shown in the village book and the great-beast road goal. |
| GFX-068 | world-ui | Azure Peak: calmer scree; sect halls get a flagstone court with steps and lanterns; a gate with a name board (also the marsh). |
| WU-440 | world-ui | HUD date line, calendar detail and calendar cells name the weekday. |
| GOAL-010 | systems | Three more road goals: the 9th Layer, a Foundation pill (where to get it), attempt Foundation (review: 0-based stage fixed). |
| MARKET-007 | systems | Merchant places take `rotating_stock`; Qingshi's market stall picks 3 of 12 new wares each market day. |
| GFX-066 | world-ui | Crisp text at 1280x720/1080p: 2D pixel snapping off (it dropped glyphs at fractional stretch); a test pins it. |
| WU-441 | world-ui | Elder Mo clear of the arrival card; the interact prompt is a chip above its target; labels keep off the key strip. |
| WILD-012 | systems | Tracks the day before a great beast walks: a once-a-day explore line and a half-alpha paw on the map. |
| GFX-061 | world-ui | World map nodes get an opaque backing; road lines are clipped at node edges and no longer cross names. |
| GFX-062 | world-ui | Calmer bog ground; roamers and great beasts spawn 90 px clear of places and NPC homes (review: never inside solid landmarks). |
| GFX-065 | world-ui | First-hour set viewed at 800/720; `--arrival-card` shot; one arrival line per region shot; wider key strip. |
| WU-439 | world-ui | Unexplored map nodes show a lure line (great beast / ruins / danger); the road-goal region gets a gold mark. |
| GFX-064 | world-ui | Shops >= 110 px are buildings (compact shop for 110-119 px); smithy chimney, scroll sign; flagstones show through snow. |
| CAL-005 | systems | Named 7-day week (Calendar.weekday_name); the great-beast road goal names the soonest beast and its weekday. |
| WILD-011 | systems | Great-beast "Tomorrow:" reminders skip beasts already beaten (nearness rule was in place). |
| MISSION-002 | systems | Sect halls take an optional `sect`; Azure Cloud and Blood Lotus halls serve only their own disciples. |
| GOAL-009 | systems | Three more road goals: join a sect or stay free, first mission or bounty, 6th Layer. |
| FORAGE-005 | systems | forage_picks; at 25/75/150 picks a message, +1 pickup on half the full days, an 8% extra copy (spec values overshot the cap). |
| C-284 | content | Every named NPC has >= 2 likes incl. a cheap village gift; Elder Mo dislikes demonic, Xiao Ling blood arts. |
| WILD-010 | systems | renown.sources.great_beast (15) on a great-beast win, once a day. |
| GFX-058 | world-ui | Merchants >= 120 px draw a two-storey shop front; market rocks 12 -> 3, two garden beds; winter/rain viewed. |
| GUIDE-211 | systems | Guidance.find_note: the forage pick line says what the find is used in and what it sells for. |
| FORAGE-004 | systems | Forage entries take an optional `weather`; Misty Forest's rain-only Purple Cloud Mushroom. |
| GFX-055 | world-ui | Forced-weather shots fixed; rain streaks 2x8 and a grey rain tint; snowy winter furrows. |
| QA-191 | qa | Balance baseline refreshed after the mission board gate (sect runs walk to halls). |
| WU-438 | world-ui | Region name card holds ~2 s with the arrival line under it; a new game opens with it, a load does not. |
| WU-437 | world-ui | Hunts page Trophies row: won great beasts show the trophy, unwon ones ??? with region and walk day. |
| WU-435 | world-ui | Fair-fight line 'Fair fight: <short> (<rating>, N in 100)' wraps instead of being cut; 12 place labels moved clear of the cards. |
| C-293 | content | Forage counts 1-2 (Qingshi) / 1-3 (wilds), cheap herbs weighted up; 'Village Mugwort' -> 'Mugwort'; value-per-day test. |
| GFX-060 | world-ui | --great saves a close-up of each great beast; Thunder-Horn Ram warm umber, toad greener. |
| WILD-009 | systems | Wildlife.quarry_notes: after 3 hunts the Fight option lists usual spoils and temper. |
| GOAL-008 | systems | Guidance.road_goals: Misty Forest, Fallen Star Market, a great beast, a bounty, a hidden discovery. |
| GFX-059 | world-ui | World map: marsh map_pos, name-sized nodes, route labels placed clear, code-drawn land, glyph row. |
| QA-190 | qa | Village sim picks and sells forage: 3.2 stones per visit-day (before C-293) vs fishing 1.38. |
| GUIDE-210 | systems | Arrival line only in its own region (arrival_region flag) and names a festival first. |
| RV-017 | world-ui | Sect halls in Azure Peak and Withered Bone Marsh; Sects.board_reason names the nearest hall; every sect home region has a hall. |
| WU-433 | world-ui | Leaf glyph on world-map nodes with forage today; "By the path today:" line in the region detail. |
| C-292 | content | Roamer item drops priced 2-12 stones (ape leaves Boar Hide; wolf pelt and fox tail 12); test_roamer_spoils.gd. |
| GUIDE-209 | systems | Guidance.arrival_line (great beast, open stall, forage count, rain-fish) posted on arrival and shown as the day's top hint. |
| FORAGE-003 | systems | Calendar `forage` entries for seasonal forage in visited regions; picked herbs go into the herb log. |
| GFX-057 | world-ui | Crane, toad and ram figures for the great beasts; label "Great Cloud Crane (Deadly)"; paw glyph row fixed. |
| QA-192 | qa | Fuzz test logs the seed, kind and option when the engine logs an error (flake did not reproduce in 20 runs). |
| WILD-008 | systems | Beating a great beast that is the bounty quarry pays the bounty too; Wildlife.display_name ("Great <name>"). |
| GUIDE-208 | systems | Buy hints name market-day stalls; qi-pill hint looks one route away; "Chore for X: Foe" lines. |
| GFX-056 | world-ui | LabelLayout.offsets: place and NPC labels pushed apart deterministically; no two place labels overlap in any region. |
| WU-434 | world-ui | test_nothing_under_hud_cards_on_arrival over every region; Qingshi pond and many places moved into view. |
| C-294 | content | Four great-beast trophies (tusk, crown plume, throat pearl, horn coil) set as roamers.great.trophy. |
| MISSION-001 | systems | Missions only at a sect hall or the sect's home region; the Foundation-year sim takes them there. |
| GOAL-007 | systems | Three newcomer goals after the first technique (forage, a fish or harvest, a meal), each naming where; veterans see them done. |
| GFX-054 | world-ui | Fallen Star Market: flagstones only along streets and a plaza, packed earth elsewhere, tree clusters, street lanterns, places moved off the arrival HUD cards. |
| WILD-007 | systems | Optional great.trophy; Wildlife.record_great stores the first-win day and gives the trophy once per beast kind; Hunts page marks great beasts. |
| WU-432 | world-ui | UIStyle.theme() styles LineEdit, SpinBox, OptionButton, CheckBox, HSlider and scrollbars on the root; bolder hoe glyph. |
| FORAGE-002 | systems | Foraging.unpicked/summary and GameState.forage_today(region_id). |
| C-291 | content | Great beasts: Old Tusker, Cloud Crane, Bog-King Toad, Thunder-Horn Ram, weekdays so linked regions never share a day. |
| GFX-053 | world-ui | Calmer scree with frost/moss patches, map.decor.rock_clusters, decor kept 12 px off paths. |
| GFX-052 | world-ui | Far labels keep an opaque fill and outline; paved and scree maps draw a plate behind labels. |
| WU-431 | world-ui | WaterLife skips jetty rects (no highlights or ripples on planks); pond-drawable test. The missing pond was the HUD card covering it -> WU-434. |
| GUIDE-207 | systems | Trial and chore fair-fight lines say where; Text.a for meal names (part 2 moved to GUIDE-208). |
| GOAL-006 | systems | Milestones First Find, Forager, Home Cook, Rain Angler, Beast Hunter II; cooked_meals log. |
| QA-189 | qa | The village sim sells its surplus crop: tending now pays ~2x fishing per day spent. |
| WU-430 | world-ui | Great beasts at 1.5x with a gold ring and name; gold paw and detail on the world map; calendar glyph; --great shots. |
| GFX-048 | world-ui | Creation uses the night-mountain backdrop, a coloured root verdict, even 160x44 buttons; --title/--creation shots. |
| GFX-051 | world-ui | Coin and paw glyphs on world map nodes; one stream layer; --rain shot mode. |
| C-290 | content | The Grave Guardian Ape leaves a Guardian's River Stone instead of a hide. |
| MARKET-006 | systems | Heal-source and qi-pill hints include sole-seller market stalls with their next market day; merchant_price counts stalls. |
| WILD-006 | systems | A great beast walks each region one day in seven (slot 101), x2 spoils, calendar entry and a reminder the day before. |
| GFX-050 | world-ui | Fox, deer and ape beast shapes with fitting furs. |
| COOK-001 | systems | Guidance.meal_before_fight names the buff meal that lifts the odds most, with before -> after numbers. |
| QA-187 | qa | Screenshot tool: --region=a,b lists and --companion shots; all regions viewed. |
| GFX-049 | world-ui | Jetties stop short of roads, vertical jetties are walkways, no blots under dead trees, forage pickups 4x with a ground disc. |
| WU-429 | world-ui | Next steps card cuts whole entries; water under figures; fleeing beasts avoid scenery; hunt detail wording. |
| C-288 | content | Forage tables for all six regions with seasonal and realm-gated entries. |
| GUIDE-206 | systems | Fair-fight entries carry a short where-label; the HUD line uses it; a roamer here ranks above exploring. |
| WILD-005 | systems | CharacterData.hunt_spoils records real drops per beast; Wildlife.spoils_of; the Hunts page uses it. |
| WU-426 | world-ui | A bold beast's charge opens a menu whose Fight passes charged=true; the bounty quarry spawns at once; beasts keep their distance. |
| GFX-046 | world-ui | Jetties run from the pond rim into the water; marsh landmarks are dead trees + a willow (30 decor trees); a quieter bog. |
| WU-427 | world-ui | Forage pickups drawn on the map by tag with a sparkle; interact picks directly with a "+N Item" float. |
| GFX-047 | world-ui | Streams scroll downstream, pond highlights shimmer, rain rings on ponds; static with reduce_motion. |
| WU-428 | world-ui | World map nodes show today's weather, an open stall ($) and roaming beasts (w); detail panel has a "Today:" line. |
| CAL-004 | systems | Rent due-day reminder fires; request reminder names the items; an unloaded asker reads "A neighbour". |
| MARKET-005 | systems | Gear/scroll hints name a sole-seller stall's next market day; fish hints read rain-only fish and prefer today's weather. |
| FORAGE-001 | systems | regions.json `forage`, Foraging.nodes/validate, GameState.forage_here/pick_forage, forage_changed, foraged stat. |
| GUIDE-205 | systems | Fair-fight hints name a winnable beast roaming here today or one region away. |
| C-289 | content | Boar meat, venison, python meat from roamers; Boar Roast and Venison Herb Broth home meals; NPC likes. |
| QA-188 | qa | Balance baseline refreshed after the village data changes (part 3): drift explained by rng shift; fishing 1.33 stones/day. |
| WU-423 | world-ui | Beasts drawn in the wild: roamer figures wander near seeded spots, Fight / Leave with the threat in the name. |
| WU-422 | world-ui | Calendar icons per entry kind with a legend, "Next:" on empty days, season-tinted title, [Y] cal on the key strip. |
| GFX-044 | world-ui | Soft round mist and edge-faded fog, `map.mist` per region (Misty Forest 0.45), readable dead trees and bog reeds. |
| GFX-045 | world-ui | Ponds with rims, mud ring, reeds and highlight; stream banks and stones; a `jetty` landmark kind under fishing places. |
| WU-424 | world-ui | Roamers follow their temper: flees run, wary face you, bold charge with a ! and open their menu once a day. |
| WU-425 | world-ui | Village book Hunts page: hunted beasts with counts and spoils, unhunted ones as ???. |
| WILD-002 | systems | `Wildlife.temper` (flees/wary/bold, regions.json override), `GameState.roamer_temper`, charge line on engage. |
| CAL-003 | systems | "Tomorrow:" reminders (max 3) posted once a day from VillageCalendar.reminders; the digest lists them last. |
| WILD-003 | systems | The active bounty's (non-lethal beast) quarry roams the map as slot 100 and pays through `_fight_bounty`. |
| WILD-004 | systems | `hunt_log`, beasts_hunted life stat, `Wildlife.log_summary/huntable`, Beast Hunter milestone at 10. |
| MARKET-004 | systems | Gear, heal and qi-pill seller hints skip market stalls unless they are open today. |
| C-285 | content | Qingshi field rent 3 -> 2 and crop yields +1: untended field nets +34 over 480 days (was -18). |
| C-287 | content | Roamers for Misty Forest, Azure Peak, Withered Bone Marsh and Myriad Peaks Ridge (non-lethal beasts, seasonal entries). |
| C-283 | content | A rain-only fish at each of the five fishing places, one NPC likes each, Loach Porridge home meal; rain added to Azure Peak. |
| GFX-043 | world-ui | Winter that reads as snow: lighter tint, whiter ground, snow caps on fences/wells, frozen cracked ponds, snow-day footprints. |
| GFX-041 | world-ui | Per-region tree kinds (round/pine/willow/dead/bamboo) via `map.decor.tree_kinds`, blossoms and clusters; `--region=` shot flag. |
| FISH-006 | systems | Catch entries take `weather`; rain gives an extra draw, storms refuse casting; hint on pond, cast bar and journal. |
| FOLK-011 | systems | Generated villagers get likes/dislikes from `folk_tastes` pools by a stable hash; gifts, hints and the people page use them. |
| QA-184 | qa | `--tend` village arm: tended field 0.79 gross stones per tending day vs fishing 1.10; untended nets -8 (C-285 acts on it). |
| WU-421 | world-ui | LabelLayout.resolve ranks and nudges overlapping world labels, fades the rest; HUD rects block labels. |
| C-286 | content | Fishing at Bog Pond Shore, Cloud-Stream Ford and Thunder Tarn Ledge; 9 new fish with realm-gated trophies. |
| WILD-001 | systems | Wildlife system: regions.json `roamers`, deterministic daily roamers, `roamers_here`/`engage_roamer`, `roamers_changed`. |
| GFX-042 | world-ui | `map.ground_style` paved/scree/bog (+ litter) ground and paved streets; stripes/squares traced to fog sheets and mist quads. |
| CAL-002 | systems | VillageCalendar.upcoming adds the player's field, rent, request, secret realm and event dates. |
| MARKET-003 | systems | Sold-at lines and buy hints name market days; closed stalls are not pointed at as sellers; close_shop clears shop_name. |
| GFX-038 | world-ui | Duel stage clipped to its frame; far hills drawn as upper arcs; forced weather honoured. |
| WU-418 | world-ui | HudIcons.hearts; villager menu header with friendship label and heart row; Look line; journal "Friends:" line (Folk.friends_line); tier-up banner with portrait; `--friend` shot. |
| GFX-039 | world-ui | Seasonal ground: spring flowers, autumn ochre and leaves, winter snow ground and trodden paths; `map.no_snow`. |
| WU-419 | world-ui | CalendarScreen (Y, and from the journal): month grid with market icons, day detail, LB/RB months; `--calendar` shot. |
| GFX-040 | world-ui | VillageLife node: chimney smoke, pond ripples and a jumping fish (not on frozen ponds), a bird flock on clear days; off with reduce_motion. |
| WU-420 | world-ui | Village book "People" page (Tab cycles pages): a card per known villager with portrait, hearts, tier, birthday countdown and liked-item icons. |
| FLAG-001 | systems | Every flag reader honours timed flags; the legacy permanent storm peddler discount migrates to a 30-day timed flag. |
| CAL-001 | systems | VillageCalendar.upcoming/month_grid: market days, known birthdays, festivals, season starts; GameState.upcoming_days. |
| FOLK-009 | systems | Folk.people_entries for the people page (favor tier, tastes known, birthday). |
| C-281 | content | Seasonal fish at both ponds (spring bream, winter perch, autumn roach, summer bass, autumn trophy eel). |
| C-282 | content | Mild `scorched` injury from storm lightning while exploring. |
| QA-185 | qa | balance_baseline.txt refreshed; `tools/balance.sh --check` green again. |
| QA-186 | qa | Field, autumn and spring-shop shots viewed; village sim: fishing ~1.10 stones/day, rented field nets -8 over 480 days. |
| WU-416 | world-ui | DigestCard shows `last_digest` after a 5+ day action above the log; queues behind banners/modals; `--digest` shot. |
| GFX-037 | world-ui | Seasonal trees (blossom, autumn leaves, bare snowy winter), snow caps on roofs, icy pond rim, seasonal crop rows; `--season=` shot flag. |
| FOLK-008 | systems | Generated villagers have a stable birthday: greeting line, double first gift once a year, journal line 7 days ahead. |
| MARKET-002 | systems | Places may carry `open_days`; the Travelling Market Stall in Qingshi opens on days 10 and 25; journal hints the next market day. |
| QA-174 | qa | Part 1: test pins that `take_mission` has no region gate in core (only the world UI gates it). Part 2 stays open. |
| WU-415 | world-ui | Shop title shows the season; Buy/Sell rows get up/down price arrows; Dear/Cheap in <season> in tooltip and detail. |
| C-280 | content | Trophy fish: Gold-Scaled Carp (Qingshi jetty) and Ghostwhisker Eel (Misty Pond, autumn), liked by four NPCs. |
| GOAL-005 | systems | Milestone checks `log_kinds`, `log_complete`, `trophy`; harvests life stat; six village milestones. |
| FOLK-007 | systems | Friendship tiers for generated villagers (family.json `folk_tiers`) with a one-time line and gift per tier. |
| WU-417 | world-ui | Village book Fish/Herbs pages, Open village book button on the sheet, per-fish tinted icons. |
| WEATHER-006 | systems | Timed world flags (`flag_days`, `Effects.flag_active`); the stranded peddler's 30-day herb discount; storm greetings. |
| WU-413 | world-ui | Status-card chip names today's invited friend; the fight report says who fights beside you; field tool icons, "Dry, water it today." |
| QA-183 | qa | Crafter baseline now 5 seeds per craft; herb lore did not make crafters poorer (rng-sequence noise). |
| GFX-036 | world-ui | Fallen beasts lie on their back, per-region backdrop skylines with haze and clouds, `World.force_weather` keeps `--storm` shots stormy. |
| WU-411 | world-ui | A visiting friend stands by a pixel tea tray ("has come to see how you are"); greeting_bubble shot fixed, new visitor shot. |
| DAY-001 | systems | `DayDigest` folds a 5+ day action's posts into at most 5 lines in `GameState.last_digest`. |
| GFX-035 | world-ui | Duel stage: seasonal sky, a region silhouette layer (pines, roofs, reeds, hills), region grass with tufts, ~40% taller. |
| FISH-005 | systems | Trophy catch_table entries need a clean strike and fishing xp 10+; near misses snap the line; first trophy posts a Pond legend line. |
| C-278 | content | Three storm-only happenings (lost flock, lightning-split tree with Thunder Dao insight, stranded peddler) and three storm tip lines. |
| GATHER-002 | systems | Herb log (`CharacterData.herb_log`): first find of a kind posts "First find" and +2 gather xp; journal lines. |
| WU-414 | world-ui | VillageBook modal from the journal: fish grid, caught ones framed with counts, unknown ones as ??? silhouettes; `--book` shot. |
| FARM-005 | systems | Crops count care days; enough watering/nourishing yields `tended_bonus` more (regions.json tended_share/tended_bonus). |
| QA-182 | qa | Screenshot flags combine; `--quarrel`, `--cast`; shop shot is the ShopScreen; every village screen viewed, nothing to fix. |
| C-279 | content | Qingshi jetty carp weight 5 -> 3, field rent 6 -> 3: fishing 1.42 -> 0.99 stones/day, field net -132 -> +24 a year. |
| GFX-033 | world-ui | Storm plan (dark tint, heavy rain, lightning flash and thunder, off with reduce_motion), sturdier crops, fallen fighters with a Defeated tag. |
| GUIDE-204 | systems | Armor/manual/pill/heal hints quote the seasonal price; journal sells-high line; `seasonal_mult` ignores season case (prices were always off-season before). |
| WEATHER-005 | systems | Exploring on a storm day: 8% lightning (Thunder Dao progress with the insight or metal 50+), 5% Lightning-struck Wood. |
| GFX-034 | world-ui | Character sheet: styled qi and root bars, a Path card, flush Next steps, a Village crafts card with fishing and herb lore bars. |
| FARM-004 | systems | Nourish a growing field with qi (30 qi, +2 days, +3 with Wood 50+), once a day, field menu entry. |
| GFX-030 | world-ui | Character sheet and journal sections are headed cards; journal goals use a pixel checkbox. |
| FISH-004 | systems | Angler's log: catch_log, first catch +2 fishing xp, journal "Fish caught: N of M" and a missing-fish hint. |
| GUIDE-203 | systems | Journal hints a buff dish before an Even-or-harder foe; buy-ingredient hints use the season's price. |
| C-277 | content | Wedding greetings name the partner; tea visits get 5 lines (4 seasonal) and 3 tip-with-tea lines. |
| GATHER-001 | systems | Herb lore: gather_xp, ranks Novice..Herb Sage, extra-unit chance and rarer finds; journal and sheet line. |
| GFX-032 | world-ui | Shared ItemRow: framed icon slots, count and price badges, a 48 px icon in the inventory detail pane. |
| C-269 | content | Four Foundation-realm Qingshi happenings (two sect_only), new sect_only encounter field. |
| WU-412 | world-ui | Fishing is a timing bar (CastBar); auto_cast skips it, reduce_motion halves the marker speed. |
| FARM-003 | systems | Field plants can be seasonal (peach blossom spring, mugwort not winter); out-of-season plants greyed in the menu. |
| GFX-031 | world-ui | HUD: styled qi bar with a trough, soul-lamp lives, stone icon, season and weather icons. |
| QA-181 | qa | `--village` sim arm: fishing ~1.43 stones/day (2.9x Doctor), field net negative at rent 6, village median 405 vs 296 stones. |
| GFX-027 | world-ui | Ribbon and bow on the stall nearest the lanterns, a confetti puff when you attend, lanterns at the Family Home for family celebrations. |
| WU-410 | world-ui | QuarrelWindow: topic, both portraits, four choices with check tags, result before closing. |
| FOLK-006 | systems | Settled quarrels leave a 30-day mark: mediated pair seen together, the side you opposed greets you coldly, extortion starts a rumor. |
| C-276 | content | Qingshi field grows 6 plants (mugwort, peach blossom petal, purple cloud mushroom added); plantable items say so. |
| TECH-010 | systems | Pure `greeting_for` plus `GameState.receive_greeting_gift`; harvest of an orphaned crop pays 1 herb. |
| FARM-002 | systems | Misty Forest field (2 plots), watering by hand on dry days, enlarging a field once. |
| GFX-029 | world-ui | Field plots drawn by state and growth stage, ripe crop in its icon tint, frost tint; "ready in N days". |
| WU-409 | world-ui | Banners on a dark ribbon titled by kind, queued banners hold 1 s, ChoiceMenu description reserve trimmed. |
| FISH-003 | systems | Fishing xp and ranks, rare-catch odds by skill and cast quality, got-away roll, `Fishing.zone_width` for WU-412. |
| COOK-002 | systems | Dishes carry buffs (Fish Stew defense, Eel Congee attack, new Herb Porridge health), cooking at the Family Home, generated descriptions. |
| C-275 | content | folk_tips grows to 10 lines, with seasonal and weather object lines. |
| GFX-028 | world-ui | Duel stage 130 px with region ground, shadows, five beast kinds, light rim, names over hp bars. |
| GUIDE-202 | systems | `Weather.forecast`; journal Around the village gets crop, cook, tomorrow's weather and visitor lines; HUD shows tomorrow. |
| WEATHER-004 | systems | Summer storms in Qingshi and Myriad Peaks: fewer herbs, poor fishing, metal qi and Thunder Dao boosts. |
| WU-408 | world-ui | Framed speaker portraits in DialogueWindow and NPC/deed-giver ChoiceMenus. |
| FOLK-005 | systems | Invite a cultivator friend (favor 60+) to explore: they strike in that day's next fight. |
| RV-016 | systems | Weather qi bonus averaged over the days cultivated (`Weather.mean_qi_mult`, up to 365 days) in cultivate/dual cultivation; baseline refreshed. |
| WU-406 | world-ui | The hint bullet lives in an HBox beside the autowrapped label, so edge-space trimming can no longer swallow it; geometry test. |
| GFX-024 | world-ui | Character sheet left column: framed 4x portrait, name, age, realm, qi bar, root grade and five element bars. |
| GFX-025 | world-ui | Place names fade with distance (1.0 within 220 px, 0.35 at 420), lift out from under HUD panels; "Show all place names" setting. |
| GFX-026 | world-ui | Grass with four deterministic 16 px variants, ragged path edges, wall/cliff/stream as PixelLandmark kinds. |
| WU-407 | world-ui | Journal section "Around the village" (`Guidance.village_lines`: weather, tip, requests, celebrations, best catch); tip site gets the gold "!". |
| WU-405 | world-ui | Generated pixel jetty (planks, float, reeds); the fishing option notes the weather. |
| MARKET-001 | systems | items.json `seasonal_prices`: seasonal herbs buy/sell x0.85 in season, x1.2 outside; shops and inventory pass the season. |
| FISH-002 | systems | Home meals (recipes.json `home_meals`, Cooking): Fish Stew, Eel Congee at any workshop; `shorten_injury` effect; villagers ask for Silver Carp. |
| WORLD-007 | systems | Friends drop by: family.json `folk_visits`, deterministic `Folk.visitor`, tea for favor and a tip; `folk_visit_day` saved. |
| FARM-001 | systems | Farmer Tian's Spare Field: rent, plant, harvest (`FieldPlots`, `CharacterData.field_plots`); rain faster, winter frozen, Wood 50+ bonus. |
| FOLK-004 | systems | Village quarrels (family.json `folk_quarrels`, `Folk.monthly_quarrel`): mediate, side with one, or demand payment. |
| C-274 | content | Three news variants per celebration type and celebration greetings while a villager's celebration is open. |
| QA-180 | qa | The sell-keeps-order hint shot gives the smith a sellable ore, so the hint line shows. |
| GFX-023 | world-ui | Weddings hang red pixel lanterns near the celebrating villager (white for funerals, swaying unless reduce_motion); celebrants wear a sash; `--celebration` shot. |
| GFX-022 | world-ui | PixelPlace nature kinds (meditation ring, herb patch, cave mouth, stele, abode, rift, camp) and PixelLandmark house/well/stall/pine/lantern/pond/field/fence. |
| WEATHER-003 | systems | regions.json `qi_element` per weather kind: a root with that element at 50+ cultivates faster that day (`Weather.qi_mult`, `effect_note(.., "meditate")`); baseline refreshed. |
| FOLK-002 | systems | Villagers at favor 40+ hand over a small gift when they greet you, once per 45 days (`folk_gifts`, `CharacterData.folk_gift_day`). |
| C-256 | content | Rank-0 work pays 0.30-0.39 of the best crafting margin per day in every craft: no change (docs/specs/C-256-result.md). |
| QA-179 | qa | Balance baseline re-checked after the village-life batch; tiny log-line and one-seed drifts refreshed, nothing unexplained. |
| WU-403 | world-ui | Gather options note the weather; `GameState.journey_days` (snow day included) drives the travel menu and world map labels. |
| WU-404 | world-ui | `HUD.hint_indent()` spaces for the hint bullet (still overlaps in the 12:20 shot: WU-406); shots open through `_update_modal`; `shop` shot. |
| C-271 | content | Harvest festival autumn-only; six seasonal/weather happenings (planting, flood, hunt drive, snow traveller, fog patch, meteors). |
| FOLK-003 | systems | Chatting with a friend (favor 20+ after the review fix) may give a 10-day gathering tip: +2 of an in-season item in the region (`folk_tips`). |
| GFX-021 | world-ui | PixelPlace: nine village building kinds as generated outlined pixel art at `Sprites.scale()`; vector PlaceArt stays the fallback. |
| WORLD-006 | systems | Full-month feasts for births and funerals for deaths in your region open celebrations you can attend (types in family.json; old saves default to wedding). |
| FISH-001 | systems | Fishing place type with `catch_table` and `fishing_weather`; ponds in Qingshi and Misty Forest; three fish sold to the Wandering Merchant. |
| WU-402 | world-ui | Villagers with an open folk request show the gold "!" and a full-alpha name; the greeting asks for the item; the answer reads "Give 3 Spirit Grass". |
| GFX-020 | world-ui | The fallen foe stays on the duel stage (lying down, darkened), empty hp bars stay visible, crisper rain streaks; `--fight=beast|cultivator` shots. |
| GFX-019 | world-ui | `ItemIcon`: generated 12x12 glyphs per item kind (tinted pills/herbs) in inventory, shop and crafting rows; `icon_<id>`/`icon_<kind>` sprite keys override. |
| WORLD-005 | systems | Folk celebrations (family.json `celebrations`): a wedding in your region opens 30 days to attend (+6 favor to both, alignment +1) and a double first gift. |
| QA-178 | qa | `--hint-shot` asserts match the current HUD (contribution label, wrapped hints, clinic line); all hints were right. |
| FOLK-001 | systems | Monthly folk requests (family.json `folk_requests`) stored as LETTER-003 requests with source "folk"; silent expiry. |
| C-265 | content | Rest days on five repeating village beats; fold beast, hopeful youths and peak rogue retire after one meeting. |
| HEART-002 | systems | Heart vision choices gain min/max_alignment and an alignment shift; each vision has a demonic-only and a righteous-only choice. |
| WU-401 | world-ui | A generated villager near you shows a 3 s greeting bubble once a day (WORLD-003 lines). |
| WORLD-004 | systems | Rain and snow move villagers from outdoor haunts to sheltered places; `haunt_positions` keeps them >= 28 px apart. |
| GFX-018 | world-ui | Deed-giver places draw PixelFigure people from an optional regions.json `look`; Bandit Camp is a tent and fire; Farmer Tian. |
| GFX-017 | world-ui | Opaque panels, a dim backdrop and a hidden interact prompt behind modals; the log card fits its lines. |
| WEATHER-002 | systems | Rain: gathered herbs may come with one extra; snow adds a day to journeys (regions.json `weather_effects`). |
|---|---|---|
| C-415 | content | Every start-region villager has their own two lines for tending a Sworn friend (Bai Qingwu: care, not gifts). |
| WU-600 | world-ui | A friend's drop-by gift raises a queued bottom-centre 'From <Name>' card with the item icon and their line. |
| WU-599 | world-ui | A Sworn friend tending you plays the tea-card pattern: both seated, their line, 'N days of healing'. |
| SIM-025 | systems | The hints player crafts and takes open trials; longest stretches 53/42/75/100 -> 63/42/61/65 days. |
| PERF-032 | systems | Hints measured at 2.5 s per long seed (was 3.3 s): no cache needed; fair_fights (1.4 s) is next. |
| WU-596 | world-ui | People cards say how: unknown likes read 'give a gift to learn', the birthday row is not repeated, Sworn cards name the tend use. |
| WU-597 | world-ui | A name under the [E] prompt chip fades to 35%; place labels already hid under it. |
| FOLK-044 | systems | friend_tended / friend_gift_left signals, a sworn_tend_hint after the injury line, and the hints player walks to the friend. |
| C-413 | content | 17 start-region villagers have their own drop-by gift lines (3 never fire: no cheap like -> C-416). |
| RV-FOLK041 | systems | Drop-by gifts roll from stable hashes of npc id and day, never the shared rng. |
| GFX-236 | world-ui | The Sworn oath plays where the friend stands with the real figures, a burner between them, labels hidden. |
| WORLD-003 | systems | `Folk.greeting`: warm/cool passing lines by favor from family.json `folk_greetings`; `GameState.greeting_for`. |
| WU-400 | world-ui | The breakthrough window shows the heart vision, its choices with check tags, the outcome and refreshed odds; asks once before pushing on. |
| WU-398 | world-ui | `--hint-shot` repairs: core pill rank clause, trial and sell-keeps-order shots, explored-out scroll; four older asserts still trip -> QA-178. |
| WU-399 | world-ui | Rain, snow, fog and cloudy tint in the world scene from `Weather.of`; `--weather=<kind>` for region shots. |
| WORLD-002 | systems | `Npcs.haunt_place` + `activity_line`: a villager's Look text says what they are doing today. |
| C-248 | content | Help: the sect page names the rogue join hint; the rival page mentions the friendly spar. |
| GFX-016 | world-ui | Slimmer status card (merged lines), Next steps capped at 5 lines, one-line key strip with a backing, cards fade near the player. |
| HEART-001 | systems | `HeartVision`: optional heart vision per major realm (Foundation, Core, Nascent Soul) with checked choices and a one-shot `heart_bonus` in the odds. |
| GFX-015 | world-ui | Generated villagers' names fade in near the player; every map label gets a dark outline. |
| ENC-013 | systems | Encounter `weather` gate; `rest_days` now also rests repeatable happenings. |
| RIVAL-023 | systems | The encounter spar sets the same spar cooldown as the NPC-menu spar. |
| GFX-014 | world-ui | Duel stage fighters are PixelFigure people and a generated pixel quadruped for beasts; banners wait for the fight report. |
| C-268 | content | Eight village/city beats name a `{villager}` and give `villager_favor` on the kind choice. |
| WU-397 | world-ui | Heavy hits shake the duel stage, breakthroughs shake the camera, death gets a red vignette; `reduce_motion` setting turns all motion off. |
| GFX-013 | world-ui | Sprite hooks for the map border, festival stalls and the 9-sliced highlight ring; Sprites.frame caches its AtlasTexture. |
| WEATHER-001 | systems | `Weather.of(data, region, day)`: deterministic daily weather per region and season; the HUD date line shows it (cosmetic). |
| WORLD-001 | systems | `Npcs.haunt()`: villagers keep a daily round between 2-3 haunts of their region. |
| QA-175 | qa | `--repeat-report`: lost coin 16x (49x rogue), beast at the fold 16x, boar 12x, pickpocket 12x in 36 months -> C-265 (after ENC-013). |
| ENC-010 | systems | Fading happenings rest 120 days (per-encounter `rest_days`) after being met; balance baseline refreshed. |
| C-270 | content | Lectures read like scenes: 9 month-indexed lines per sect with `{elder}`/`{topic}`. |
| GFX-012 | world-ui | Walls, cliffs, streams with bridges, lanterns, pines and stalls in every region. |
| GFX-011 | world-ui | `PixelFigure`: generated 16x20 pixel people (3-frame walk, hair styles, child variant) for the player and NPCs. |
| C-267 | content | 35 animal/monster enemies tagged `beast` for the duel stage. |
| ENC-011 | systems | `{villager}`/`{elder}` in happenings name living locals; `villager_favor`/`elder_favor` effects (Folk). Content in C-268. |
| RIVAL-022 | systems | Friendly rivals invite a non-injuring spar instead of a duel (`rival_spar_friendly`); balance baseline refreshed. |
| GFX-010 | world-ui | Compact HUD: status card top-left, Next steps card top-right, key strip bottom-right (`key_help`), short fading log. |
| QA-173 | qa | `--core-report`: base sect players stall at Foundation Peak (0/10 reach Core in 60 months); with the sect method 10/10 do. Numbers under F-005d; no retune. |
| WU-391 | world-ui | Screenshot batch for the 2026-10-29 guidance (journal_core_pill_rank assert fails on main, explored-out line below the fold -> WU-398). |
| GUIDE-201 | systems | The realm goal says how long Core takes with the claimable sect method. |
| MENTOR-005 | systems | Ten pointer lines from a master, picked by day. |
| GFX-008 | world-ui | Qingshi landmarks: 4 houses, 2 fields, pond, fence, well (`map.landmarks`, houses and well solid). |
| GUIDE-197 | systems | Goals tell the truth about the next step: faster spot, Core pill behind a hopeless trial, no mission push on a rich member (shot -> WU-398). |
| QA-176 | qa | Asset licence guard test (ASSETS.md row, LICENSE file, CC0/CC-BY only) before the first pack lands. |
| GUIDE-200 | systems | The sell hint and Sell all keep what open orders need (shot not added -> WU-398). |
| WU-396 | world-ui | A duel stage above the fight report bars (no enemy has a "beast" tag yet -> C-267; no reduce-motion setting -> WU-397). |
| GFX-007 | world-ui | Generated 16x16 pixel ground and path tiles per region until the pack lands. |
| RIVAL-021 | systems | Rival encounters rest between meetings (`rival_quiet_until`); balance baseline refreshed. |
| C-258 | content | Help: next-recipe, clan-abode and explored-out hints. |
| GFX-009 | world-ui | Integer pixel zoom at every window size (1280x800 and 1080p shots not viewed in the cloud run). |
| GFX-006 | world-ui | Sprite hooks for ground, paths, decor and NPCs (`Sprites.first`); map border, festival stalls and the highlight ring still have none -> GFX-013. |
| C-263 | content | The Granary Blessing happens once. |
| WU-390 | world-ui | Road unlock notice reads "(the road from <Region> takes N days)" instead of a distance from a region you are not in. |
| GFX-001 | world-ui | Pixel-art pipeline: data/sprites.json + `Sprites` loader; player, place art and credits use it, `_draw()` fallback; no assets. |
| QA-168 | qa | Balance baseline refreshed after GUIDE-189..196 and C-259/260/261; every diff explained (RNG streams, hint-following sims). |
| WU-387 | world-ui | hint_method_first shot: the treasury method leads the capped HUD hints; the thin-defence line still shows. |
| C-262 | content | Help: the breakthrough page says where a Core Forming Pill comes from. |
| C-259 | content | Four once-only Foundation happenings for Misty Forest and Fallen Star Market (balance.sh skipped). |
| GUIDE-194 | systems | An order due within 3 days takes a hint slot right after the sect duty. |
| QA-172 | qa | HUD Goal line test: the region-aware faster-spot clause appears only with region and day. |
| GUIDE-196 | systems | A claimable sect method that nearly doubles qi leads the thin-defence line (balance.sh skipped). |
| WU-388 | world-ui | First-hour explore_menu re-render: footer reads "Often quiet 14%." and fits. |
| C-261 | content | "A Name for the Newborn" happens once (named_a_newborn flag). |
| WU-384 | world-ui | hint_heal_before_travel shot: the capped HUD line keeps "Heal first, then travel to". |
| WU-389 | world-ui | journal_core_pill_rank shot: Goals say a Core Disciple could claim the Core Forming Pill for 3200. |
| C-260 | content | Sect Core Forming Pill claimable from Core Disciple (rank 2) in every sect, with a data test. |
| GUIDE-195 | systems | Explore footer writes the quiet share like the others ("Often quiet 14%."). |
| WU-386 | world-ui | First-hour journal/inventory/character shots wait out the milestone banner. |
| GUIDE-193 | systems | The heal-first warning leads the far-qi travel line so the capped HUD keeps it. |
| GUIDE-192 | systems | The realm goal's odds include a breakthrough pill held but not taken. |
| GUIDE-191 | systems | Explored-out hint names the nearest region with unmet happenings (review: plural fix, test asserts mastery). |
| QA-170 | qa | --sect-report: skipped stipends are rank-1 months with no mission (sim policy, not a bug) -> QA-174. |
| WU-385 | world-ui | First-hour hud_after_sect shot: a new Outer Disciple's HUD fits (arrival-log oddity -> WU-390). |
| WU-380 | world-ui | journal_recipe_treasury shot: Goals say the next recipe's scroll is claimed from the sect treasury. |
| GUIDE-190 | systems | heal_source prefers a usable cure from a structural affordable flag (text unchanged). |
| GUIDE-189 | systems | The next-recipe line says "claim it from your sect treasury for N contribution" (balance.sh early-fights diff -> QA-168). |
| WU-383 | world-ui | hint_heal_before_travel shot: the capped HUD line cuts the "Heal first" warning -> GUIDE-193. |
| WU-381 | world-ui | hint_thin_defence_budget shot: manual-first HUD line, no armor over the stones left. |
| C-255 | content | Help: the injuries page names the far clinic; the combat page mentions the body-art hint. |
| C-257 | content | Qingshi Foundation beats fade: the well hums once; headman and youths no longer repeat. |
| WU-382 | world-ui | First-hour screenshot re-audit: no layout fixes needed (footer separators -> GUIDE-195; no hud_after_sect shot -> WU-385). |
| WU-378 | world-ui | hint_thin_defence_local shot: manual-first line and Waterfall Cave clan goal. |
| QA-166 | qa | A due-soon order line shows with 3 days left; in hud_busy it lost to the hint limit -> GUIDE-194. |
| GUIDE-188 | systems | The thin-defence armor budget leaves out the manual the line just told you to buy. |
| WU-379 | world-ui | The HUD Goal line passes region and day to Guidance.goals (weak test -> QA-172). |
| QA-167 | qa | The doomed-order hint test really runs (fails when GUIDE-177 is reverted). |
| GUIDE-187 | systems | The far-qi travel line warns an injured player when the destination has no healer. |
| WU-377 | world-ui | hint_rogue_join: the capped HUD line keeps "members gather qi x1.5". |
| WU-376 | world-ui | `--hint-shot` hint_injury_far (Misty Forest; Azure Peak now has a clinic): far clinic, trip and "(you have 5)" fit. |
| GUIDE-184 | systems | The next-recipe line names the merchant selling the scroll, where and for how much. |
| WU-362 | world-ui | The sect hall's join prompt says what membership gives (`sect_join_prompt` shot). |
| GUIDE-186 | systems | The clan goal names the abode to claim (`_abode_pick`, "(you have S)" when short). |
| C-252 | content | Qi-item audit: no realm-named pill lacks `min_realm`; 3 cheap potent pills -> F-005d note. Help: potent pills need their realm. |
| GUIDE-185 | systems | The thin-defence line leads with "Buy <manual> from the <merchant> here for N stones" (both clauses can spend the same stones -> GUIDE-188). |
| WU-371 | world-ui | treasury_learn shot rendered: the Learn button is focused and does not clip. |
| GUIDE-182 | systems | The rogue's sect hint leads with the best sect and its perks. |
| C-254 | content | Cliffside Hermit Physician: a clinic at Azure Peak. |
| GUIDE-183 | systems | The injury line names a far clinic even when you cannot afford it ("(you have S)", sell-first clause). |
| WU-372 | world-ui | hint_sect_method shot asserts both rates in the capped HUD line. |
| PERF-007 | systems | The mission hint rates unhurt odds only in the branch that reads them (the 5 cold ratings are all used). |
| WU-375 | world-ui | Shops and the inventory flag pills above the player's realm ("[needs Foundation Establishment]"). |
| QA-162 | qa | `--sect-report`: sect+far-qi Foundation median 1013 d vs rogue+far-qi 708 (base 1817); travel costs members nothing; 41% of stipends skipped -> QA-170/171. |
| GUIDE-180 | systems | The single-mission line names the extra pay. |
| WU-373 | world-ui | `--hint-shot` journal_rank_needs: the rank goal joins both needs with "and". |
| ITEM-003 | systems | Realm-gated pills: item `min_realm` (Cloud-Mist needs Foundation, Earth Marrow Core Formation); hints skip gated pills. |
| GUIDE-178 | systems | Alchemy orders prefer ingredients from your own region; a neighbour's ingredient is asked for 1 at a time. |
| GUIDE-181 | systems | The rank goal lists every unmet need at once (`Sects.rank_needs`). |
| GUIDE-179 | systems | The sect method hint leads with the rates ("(qi x1.6, yours x1.2)"). |
| PERF-006 | systems | Items.sources memoised per GameData: warm journal 87.6 -> 7.9 ms. |
| WU-374 | world-ui | `--hint-shot` hint_order_doomed: a doomed order takes no hint slot, the journal lists it. |
| WU-369 | world-ui | `--help-shot` mode; the help body scroll is focusable for the gamepad. |
| WU-370 | world-ui | `--hint-shot` hud_busy: the busiest HUD still fits (due-soon order line missing -> QA-166). |
| WU-367 | world-ui | No "As Elder" before the realm gate; built twice (--breakthrough-shots and --hint-shot). |
| WU-365 | world-ui | `--hint-shot` hint_rogue_join (capped line cuts the perks -> GUIDE-182). |
| WU-366 | world-ui | `--hint-shot` journal_clan_goal: the clan goal wraps cleanly. |
| C-251 | content | Help: clan goal lists founding needs; unmeetable orders drop out of hints. |
| C-253 | content | Three once-only Foundation rogue beats (cave-swap board, wandering master, shared night watch). |
| C-250 | content | Help: Goals topic names the faraway-spot and hopeless-trial goal lines. |
| C-247 | content | Help: the treasury method hint waits until you can spare the contribution. |
| QA-163 | qa | `--injury-report`: far-qi injuries go untreated (no healer at Azure Peak, sim ignores hints, hint silent ~15/50) -> GUIDE-183, GUIDE-187, C-254, QA-165. |
| QA-155 | qa | `--body-art`: the art lifts Core Disciple trial odds median 10 -> 41 in 100, not over 50 -> QA-169. |
| WU-368 | world-ui | Sect treasury: "Learn <tech> now" after claiming a manual, then "Set as your main method" (pngs unrendered -> WU-371). |
| WU-364 | world-ui | `--hint-shot` journal_goals realm/rank: both goal lines wrap cleanly. |
| WU-363 | world-ui | `--hint-shot` hint_sect_method: HUD cap cuts the rate comparison (-> GUIDE-179). |
| QA-161 | qa | Rogue arms: Foundation median 673 d with far qi (10/10), 1142 buy-qi, 1295 plain (3/10); sect base 1632 (-> QA-162..164). |
| QA-160 | qa | Balance baseline refreshed (all diffs explained); balance.sh step in the worker loop. |
| C-249 | content | `rogue_only` encounter field + three once-only Qi Refining rogue beats (breath-walker, river barter, recruiter). |
| C-246 | content | Help: the practice hint names your body art when the style is trained far enough. |
| C-244 | content | Audit: 6 of 7 rank-0/1 alchemy recipes need ingredients Qingshi lacks; no data field (-> GUIDE-178). |
| GUIDE-177 | systems | `Commissions.can_meet_in_time`: a gather-only order that can't be met in time leaves the hints. |
| GUIDE-176 | systems | `Clans.found_needs`: the clan goal lists realm, abode and stones at once. |
| GUIDE-175 | systems | `Sects.membership_perks`/`membership_line`: the rogue sect hint says what members get. |
| GUIDE-174 | systems | Drunk bully capped at Qi Refining; `outgrown_hint` treats an empty home as outgrown. |
| GUIDE-173 | systems | The best-mission line adds "and N spirit stones" / "and N qi". |
| GUIDE-172 | systems | The trial advice skips the treasury source when the thin-defence hint already names that manual. |
| WU-360 | world-ui | hint_practice_target also asserts the capped HUD trial line names Iron Fist. |
| GUIDE-171 | systems | The rank goal says the trial is "beyond you yet" instead of "you can seek promotion" when odds are below 20 in 100. |
| C-242 | content | Help: the duty hint names a covering mission; missing duty only skips the stipend. |
| GUIDE-158 | systems | `Guidance.sect_method_hint`: the treasury's faster method, keeping the breakthrough pill's contribution. |
| C-241 | content | Help (Goals topic): members see contribution next to their spirit stones. |
| GUIDE-169 | systems | The trial line opens "The <rank> trial is too hard for now: <lever> first." (`_trial_lever`), so the HUD cap keeps the advice. |
| WU-361 | world-ui | `--hint-shot` hint_body_art_target: "practise Stone Skin Tempering to level N", never Iron Fist. |
| GUIDE-170 | systems | The pill rank clause never names a rank whose min_realm is above yours. |
| C-245 | content | Capped old boxer, widow's thief, chore swap and harvest festival at Qi Refining; drunk bully kept (-> GUIDE-174). |
| QA-159 | qa | `profile_days.gd --hints`: cold hints 70-77 ms (5 ratings), warm 4 ms; journal warm ~63 ms with 0 ratings (-> PERF-006/007). |
| WU-359 | world-ui | `--hint-shot` sheet_member: "Contribution: 6998 to spend (lifetime 7400)" fits. |
| WU-355 | world-ui | `--hint-shot` hint_duty: covering mission named, else the skipped stipend. |
| GUIDE-168 | systems | The realm goal names a faster qi spot when it saves a year net of the trip. |
| QA-158 | qa | Curious sim `--rogue`: Foundation by m36 3/10 vs 10/10 in a sect; no final deaths; 22-29 month stretches with nothing new. |
| WU-352 | world-ui | `--hint-shot` hint_qi_two_spots: the far-spot line joins durations with "and". |
| WU-358 | world-ui | `--map-shot` map_market: the 8-merchant Sells line fits; details scroll; no layout change needed. |
| WU-357 | world-ui | `--hint-shot` hint_trial_no_style: "learn a combat technique", never "practise". |
| GUIDE-165 | systems | The treasury heal hint keeps the Foundation pill claim's contribution in reserve. |
| WU-356 | world-ui | `--hint-shot` hint_missions_last_stage: at QR9 the mission line says to break through first. |
| QA-156 | qa | Sim `--sect-method`: claiming the x1.6 treasury method (~day 900) brings the Foundation median only ~8% sooner; GUIDE-158 unblocked. |
| GUIDE-166 | systems | `Techniques.is_faster_method` replaces `MissionBoard.is_faster_method` (no behaviour change). |
| C-216 | content | Help: the world map lists a visited region's merchant goods and claimable abode. |
| GUIDE-164 | systems | Practice advice names the body art's target level when the combat style is already at its typical level. |
| C-243 | content | Help: from Foundation the practice hint names the typical level ("to level N (now M)"). |
| C-238 | content | Moon-Ridge Elk (Foundation stage 0, non-lethal, typical player 79%) for the fold's "Keep watch". |
| WU-354 | world-ui | Character sheet: "Contribution: M to spend (lifetime L)" for members. |
| C-240 | content | Three one-shot Foundation encounters in Qingshi (newborn, the Peak rogue's plea, the humming well); beggar child stops at Qi Refining. |
| WU-353 | world-ui | `--hint-shot` hint_practice_target: journal trial line names "practise Iron Fist to level 5 (now 2)"; HUD cap cuts it (-> GUIDE-169). |
| WU-351 | world-ui | HUD status shows "Spirit Stones: N   Contribution: M" for members (`HUD.currency_line`). |
| GUIDE-167 | systems | The sect duty reminder names the mission that covers it, or that missing it skips the stipend. |
| GUIDE-163 | systems | Durations join with "and" ("1 month and 21 days", "1 year, 2 months and 3 days"). |
| QA-157 | qa | Curious sim claims the Foundation pill with contribution when it can; baselines refreshed. |
| WU-311 | world-ui | Closed as a duplicate: WU-253 already shows "Sells: <merchant>: <goods>" on the world map (WU-346's worker). |
| WU-346 | world-ui | World map details for a visited region name an unclaimed cave abode, its price and qi. |
| GUIDE-162 | systems | From Foundation, practise advice names the typical level ("practise Iron Fist to level 5 (now 2)"); `Techniques.typical_level`. |
| GUIDE-160 | systems | The missions-too-dangerous line at a realm's last stage ends "break through to <next realm> first." |
| C-239 | content | Help: the sect treasury hands out the sect's own method; its row compares qi rates. |
| C-235 | content | Help: hopeless trials point at the treasury body art; the abode hint names place, price and qi. |
| GUIDE-156 | systems | RATING_SAMPLES 40 -> 120 (200 made the sim 2.7x slower); ratings within 5 points of 2000 samples. |
| WU-350 | world-ui | `--hint-shot` hint_abode: journal and capped HUD line name the Waterfall Cave and its price. |
| WU-349 | world-ui | `--hint-shot` hint_heal_treasury: the HUD names the treasury Meridian Mending Pill, never the clinic. |
| WU-348 | world-ui | Treasury and shop method rows show qi xN through <realm> vs yours, tagged "(faster qi)". |
| GUIDE-161 | systems | The injury hint names the cheapest claimable sect-treasury heal before the clinic. |
| C-237 | content | The hopeful youths' sect-hall choice also gives renown 1, so it pays a rogue too. |
| GUIDE-159 | systems | Trial advice for a fighter with no combat technique says learn one (naming the first manual). |
| WU-347 | world-ui | `--hint-shot` long-sect case repaired (den wolf mission put on cooldown); the full run passes. |
| C-236 | content | village_boar and city_alley_thugs stop at Qi Refining; audit test guards mortal home fights. |
| QA-125 | qa | Foundation entry gap, one lever at a time: practised techniques +55..68 points, gear second; Stone Skin L1 alone does nothing. |
| RV-015 | content | den_wolf power_mult 0.5, attack -1: a bare QR1 newcomer rates 65% on Drive Off the Den Wolves. |
| GUIDE-152 | systems | Trial advice at a last stage names the missing body art or armor instead of "grow a stage". |
| GUIDE-157 | systems | The thin-defence line leads with the treasury body art when contribution pays for it. |
| GUIDE-153 | systems | The abode hint names the abode, its price, travel days and whether it gathers qi faster. |
| GUIDE-154 | systems | The rank goal appends the trial foe and its odds. |
| GUIDE-155 | systems | The pill-saving goal adds what selling materials here would bring. |
| C-231 | content | Help: the one-life recharge hint and the fights-to-the-death rule. |
| C-233 | content | village_lost_coin stops at Qi Refining; three repeatable Foundation village encounters. |
| C-234 | content | Audit: forest_herbs stops at Foundation; test that no small-change repeatable lacks max_realm. |
| WU-339 | world-ui | `--missions-shot` missions_low_lives: Cull the Mist Wolves warns it could be the end. |
| WU-342 | world-ui | `--artifact-shot`: one life opens Lives & Anchors with recharge focused. |
| WU-343 | world-ui | `--shop-shot` recharge warning at one life, none at three. |
| WU-344 | world-ui | `--missions-shot` den wolf hunt is Weak (98%) for a bare newcomer. |
| WU-345 | world-ui | `--hint-shot` hint_trial_peak: Stone Skin Tempering named, no "grow a stage". |
| QA-154 | qa | Hinted missions after GUIDE-148/RV-015: 0/20 final deaths, 16 lethal losses vs base 15. |
| QA-153 | qa | `--rating-check`: rated odds are honest by band (gaps <= 4.3 points); 40 samples err 2.1 points on average, 9-11 on Mist Wolf matchups. |
| GUIDE-149 | systems | The unaffordable-clinic clause adds the sell-loot clause when selling covers the gap. |
| GUIDE-150 | systems | `qi_pill_offer` reserves the price of the armor the armor line names (`armor_hint_price`). |
| GUIDE-148 | systems | `Guidance.fight_floor`: 0.5 non-lethal, 0.7 lethal, 0.9 lethal at low lives; missions, healed_wins and outgrown_hint use it. |
| WU-338 | world-ui | `--hint-shot` hint_low_lives: the lives line leads, no spare-stones line. |
| C-223 | content | The Senior's Test pays 15 contribution to sect members, win or lose. |
| WU-341 | world-ui | `ShopScreen.recharge_warning`: a buy that leaves less than the recharge price at low lives is flagged. |
| C-232 | content | `drive_off_den_wolves`: a non-lethal first hunt (typical player 85%; bare newcomer 0%, see RV-015). |
| QA-152 | qa | `--deaths/--recharge/--hint-missions`: 0/20 final deaths by m12 (base), 1/20 with hint missions; lethal losses are Mist Wolf missions, median rated 72%. |
| WU-340 | world-ui | Gold "!" beside Lives when the lives line leads; the artifact screen opens on Lives & Anchors with recharge focused at low lives. |
| WU-337 | world-ui | Repaired the two failing `--hint-shot` asserts (mastered Iron Fist on the shot character, undone on close). |
| GUIDE-147 | systems | At low lives the recharge line leads `hints()` and `qi_pill_offer` keeps the recharge price. |
| QA-151 | qa | Far-qi trip: 78% of post-move fights >= 95%, no extra injuries or deaths; worth about one Foundation stage at m24/m36. |
| WU-336 | world-ui | `--hint-shot` hint_thin_treasury: the thin-defence line names the sect treasury, capped line keeps its opening. |
| WU-331 | world-ui | `--hint-shot` hint_clinic_short: capped clinic line keeps price and "(you have 19)", clinic gold marker. |
| GUIDE-146 | systems | `Guidance.outgrown_hint`: when every home fight is >= 95%, name a 40-85% fight one route away. |
| PERF-005 | systems | Single-region fuzz profiles walk only their region (secret-realm 14.7 -> 4.8 s, promotion trial 18.1 -> 4.5 s). |
| C-230 | content | Help: the secret realm hint names where, the cost and how long it is open. |
| WU-334 | world-ui | `--hint-shot` far-qi case asserts the world-map hint mark (run-time load of the map script). |
| WU-335 | world-ui | `--hint-shot`: `show_journal` lambda becomes the member method `_show_journal`. |
| QA-147 | qa | First-hour sim `--odds-bands`: no month is stably "always easy" in year one; Misty Forest rogue 8% at m12. |
| WU-333 | world-ui | `--breakthrough-shots` bs_d_sect_claim: the window says "Claim a Foundation Establishment Pill". |
| GUIDE-145 | systems | The secret-realm hint names where it is, entry cost and days open (reviewer: free re-entry kept). |
| WU-332 | world-ui | `--hint-shot` hint_sect_herbs: no "Use your Spirit Herb", Core Disciple rank line, mission name kept. |
| GUIDE-144 | systems | The thin-defence line names the sect treasury first when it can pay for the body art. |
| C-226 | content | Help: injuries heal with time; the hint names the clinic price. |
| C-229 | content | Help: the sect treasury sells body arts. |
| INJ-001 | systems | `Guidance.injury_news`: a new injury's multipliers, duration and heal source as a second danger line. |
| GUIDE-138 | systems | The injury hint names an unaffordable clinic's price "(you have N)". |
| QA-150 | qa | `--qi-pill-cap=N`: cap 2/month keeps QR9 within 15% of base, cap 4 within 30%; uncapped 10/10 seeds at QR9. |
| GUIDE-143 | systems | Hint: the sect treasury sells a body art you can buy now (`Guidance.treasury_body_art_hint`). |
| GUIDE-141 | systems | The rank line says when the next rank also needs a realm ("... and reach Foundation Establishment"). |
| GUIDE-140 | systems | The Use-your-herb hint leaves partial stacks a sect deliver mission needs (`Sects.deliver_needs`). |
| WU-329 | world-ui | `--hint-shot` herb-away and road cases set up for today's hint order; both pass at 720/800. |
| C-228 | content | Black Ferry Ringleader bounty in Qingshi for QR 8th-9th layers (50%/53% with Iron Fist L5, 70 stones). |
| C-225 | content | No injury retune: QA-149 shows first-breakthrough injuries are rare (1 seed in 20). |
| C-227 | content | Help: a sect disciple can claim the breakthrough pill for contribution. |
| QA-149 | qa | First-hour sim `--injury-origins`: 3/20 seeds hurt in 120 days (1 by breakthrough, 2 by fights). |
| WU-330 | world-ui | The breakthrough window names the sect pill claim (`Guidance.sect_pill_rank_clause`). |
| WU-309 | world-ui | `--hint-shot` long sect case: the capped sect line keeps the mission name. |
| QA-145 | qa | First-hour sim `--far-qi`: following the far-qi offer brings QR9 median day 872 -> 568, Foundation in 6/10 seeds by m12. |
| GUIDE-137 | systems | The qi-pill hint keeps the stone reserve while the sect pill claim is not yet affordable. |
| C-224 | content | Help: the sect treasury sells the Foundation Establishment Pill from Inner Disciple. |
| PERF-004 | systems | First-hour tests share sim runs (test_first_hour.gd 41 s -> 21 s). |
| WU-326 | world-ui | `--travel-shot` busy-region case: Fallen Star Market road notes stay within 90 characters. |
| EFF-001 | systems | A `contribution` effect key for sect members (rogues get nothing). |
| WU-328 | world-ui | The sect treasury opens on, and marks, the breakthrough pill the claim goal names. |
| WU-325 | world-ui | Guard test: no NPC label overlaps a place label; moved five npc spots/NPCs. |
| C-222 | content | Help: each road names the qi and places at its far end. |
| WU-323 | world-ui | `--hint-shot` far-qi case: the Travel line leads, capped, with road marker and map region. |
| QA-148 | qa | First-hour sim `--spend-contribution`: contribution qi pills put 10/10 seeds past QR9 by m12 (base 2/10); owner call (F-005d). |
| GUIDE-133 | systems | `Guidance.sell_offer` passes world flags to `deliver_needs`. |
| GUIDE-132 | systems | The goals point an Inner Disciple at the breakthrough pill in the sect treasury (`sect_pill_claim`). |
| WU-327 | world-ui | The sect treasury details say what a qi pill is worth (`MissionBoard.shop_detail_lines`). |
| C-221 | content | Help: qi differs by region, the hint says when to travel. |
| C-220 | content | Help: spare stones buy qi pills, keeping enough for the breakthrough pill. |
| QA-20261023-2 | qa | Three seed-sensitive tests made deterministic under TEST_SEED_SALT. |
| GUIDE-130 | systems | Out-of-season herbs no longer read "grows here" on the board and in deliver hints. |
| WU-320 | world-ui | The qi worth line says when only part of a pill's qi fits before the breakthrough. |
| WU-321 | world-ui | The meditation spot names the faster spot elsewhere (`far_qi_offer` line). |
| GUIDE-129 | systems | "Wanted by the sect" lines name only missions blocked just by items (`Sects.only_items_missing`). |
| C-218 | content | Salt-Road Captain bounty in Qingshi for the QR 5th-7th layers (57% at QR5, 90% at QR7 with Iron Fist L3). |
| GUIDE-131 | systems | The Use-your hint counts only qi that fits before the bottleneck (`Guidance.usable_qi`). |
| GUIDE-128 | systems | The Gather line leads with the trip when a far spot saves 30+ days (`Guidance.far_qi_offer`). |
| WU-324 | world-ui | Guard: no two place labels overlap in any region (none did; the WU-317 overlap is an NPC label). |
| QA-146 | qa | First-hour sim prints contribution (m12 median 1346), stage at m12, bottleneck stones and bounties. |
| C-217 | content | Two Qingshi encounters for the QR 5th-7th layers (The Cart in the Ford, The Senior's Test). |
| WU-319 | world-ui | Each road says the qi at the other end and, once visited, what is there (`TravelPoint.destination_note`). |
| GUIDE-126 | systems | Hint: spare stones buy qi pills, keeping the next realm pill's price (`Guidance.qi_pill_offer`). |
| GUIDE-119 | systems | Sell all loot keeps what your sect's deliver missions need (`Sects.deliver_needs`). |
| PERF-003 | systems | Fuzz tests no longer inherit HUD hints (fuzz 299 s -> 158 s, test.sh 9m16); runner prints slowest files. |
| C-219 | content | Meditation labels state the total qi (Cloud-Sea Cliff 5x, Heaven-Facing Ledge 8x, Yin Gathering Altar 2.9x). |
| QA-140 | qa | Curious sim sells loot and buys armor where the hint points: armor barely changes first-year fights (GEAR-001). |
| C-212 | content | Help: the clinic says how many days of cultivation each treatment saves. |
| GUIDE-127 | systems | Headline guard: every canonical hint's action ends before `HEADLINE_CHARS` (`test_hint_actions_fit_headline`). |
| C-208 | content | Help: the mission board marks the best-pay mission. |
| WU-317 | world-ui | First-hour pngs re-audit: nothing clipped; only transient prompt/toast overlaps (no code change). |
| WU-318 | world-ui | The shop selects and marks the item the HUD's first hint names. |
| GUIDE-125 | systems | Idle, practise and thin-defence hints lead with the action. |
| WU-315 | world-ui | A capped HUD hint shows its full text as a tooltip on hover. |
| QA-144 | qa | `--buy-qi`: spare stones on qi pills bring QR3 16% and QR9 13% sooner (GUIDE-126 next). |
| WU-314 | world-ui | The shop's Buy tab says what a qi item is worth in meditation. |
| C-215 | content | Help: mission board requirement colours and the shop's sell warning. |
| WU-316 | world-ui | The world map marks the region the HUD's first hint points to (gold "!"). |
| C-211 | content | Help: chance choices and what a failed attempt costs. |
| WU-313 | world-ui | `--hint-shot` asserts the capped clinic and sell-armor lines keep their action. |
| GUIDE-124 | systems | The Gather line names the better meditation spot in the region you stand in. |
| QA-134 | qa | Curious sim takes the mission the sect hint names (`--one-mission`): more fights, no faster Inner Disciple. |
| GUIDE-123 | systems | Spar practice matches the hint's practice_days (no code change needed beyond the test). |
| GUIDE-121 | systems | Sect and trial hints lead with the action; `Guidance.HEADLINE_CHARS`. |
| GUIDE-122 | systems | Injury, gather and armor hints lead with the action (only their tails are cut now). |
| C-207 | content | Help: a slow stage's hint names a better meditation spot. |
| C-206 | content | Runaway mule, Old Alchemist's Notes and the wolf-lunge test are chance checks; failure costs days, never life. |
| WU-310 | world-ui | Mission board requirement lines in colour (met green, unmet red); `--missions-shot` deliver case. |
| QA-143 | qa | `--long-hints` tallies hint lines over the HUD cap (sect, trial, armor, injury, gather lines lost their action). |
| WU-312 | world-ui | The shop's Sell tab says when a sect mission wants the item. |
| GUIDE-118 | systems | The use-your-herb hint leaves the herbs a ready sect mission wants. |
| C-214 | content | Help: deliver missions show held counts; the Inventory marks wanted items. |
| C-213 | content | Help: a long hint ends with "… (J)"; press J for the whole line. |
| QA-142 | qa | Balance baseline refreshed: stale, not nondeterministic (curious QR3 200 -> 213, QR9 606 -> 689). |
| REV-030 | systems | Stone tithes are not "close" below half; ores read "found at". |
| WU-303 | world-ui | Sell-all confirmation lists the cultivation items it keeps. |
| QA-141 | qa | Curious sim skips missions under 40 in 100 (`--blind-missions`): injuries halved, ~2 fewer Inner Disciple promotions. |
| GUIDE-117 | systems | The open-trial clause says what one more level of the best unmastered style would do (`Guidance.trial_practice_payoff`). |
| WU-308 | world-ui | Inventory details: "Wanted by the sect: <mission> (N for C contribution)" (`InventoryScreen.wanted_by_sect_line`). |
| WU-305 | world-ui | HUD hint lines are capped at 120 characters with "… (J)"; the journal keeps the full text (the cap hides the action: GUIDE-121/122). |
| C-210 | content | Help: deliver missions show in your hints with how many you hold. |
| WU-302 | world-ui | `--clinic-shot`: the clinic menu with one and two injuries fits at 720/800. |
| GUIDE-120 | systems | The deliver clause names the mission with the fewest missing units you cannot gather here, and where a missing item grows. |
| GUIDE-115 | systems | Sell all loot keeps what feeds your cultivation (`Items.feeds_cultivation`). |
| WU-306 | world-ui | Mission board: deliver missions read "<name> (x/y)" and requirement lines say where the item grows (`Guidance.gather_place_for`). |
| C-209 | content | The drunk bully fights like a drunk (`power_mult` 0.6): 0% -> 78% for a QR 2nd-4th layer newcomer with Iron Fist L1/L2. |
| TOOL-001 | systems | `tools/godot.sh` imports the project on first run, so sims work in a fresh container. |
| WU-301 | world-ui | `--hint-shot` passes again (best-pays and far-qi cases set up for today's hints). |
| QA-138 | qa | Curious sim spars when the hint names a partner (`--no-spar-hint`): 10 bouts, no faster first year (spar gain vs hint: GUIDE-123). |
| WU-300 | world-ui | Check choices' results say whether the check passed (`Exploration.check_verdict`); `--encounter-shot` check cases. |
| PERF-002 | systems | `tests/sim/profile_days.gd`: a simulated year is ~1.1 s (NPC `_live` ~63%), no single cost to cut; no code change (next: PERF-003). |
| C-203 | content | Help: what a friendly spar is worth. |
| GUIDE-108b | systems | One practise advice reaches the game: `_merge_practise_advice` returns the PackedStringArray. |
| C-205 | content | The single herb_hall_tithe row has the spec's description (finished by the reviewer, dd14454). |
| DATA-001 | systems | GameData reports duplicate ids per data file (`_check_unique_ids`). |
| GUIDE-110 | systems | A safe mission on cooldown reads "ready again in N days", not "too dangerous". |
| GUIDE-112 | systems | The spar hint says what a bout is worth (`Mentorship.spar_terms`). |
| GUIDE-111 | systems | Deliver missions you are close to are named with "you have x of y" (pick: GUIDE-120). |
| GUIDE-113 | systems | A slow stage names the faster meditation spot in the same line, only when the trip pays. |
| GUIDE-114 | systems | One sell advice, not two (`_merge_sell_advice`). |
| ENC-008 | systems | Encounter choices may carry a chance `check` with an `on_fail` outcome (content: C-206; UI: WU-300). |
| ENC-009 | systems | Non-lethal forced fights below `sense_below_chance` (0.2) are sensed, with a choice to slip away. |
| WU-294 | world-ui | A label hidden after a spread drops its screen lift. |
| WU-295 | world-ui | `--bounty-shot`: Fallen Star Market bounty board fits at 720/800. |
| WU-296 | world-ui | Inventory details show what a qi item is worth in days of meditation. |
| WU-297 | world-ui | `--hint-shot` NPC badge case; the badge matches NPCs named by realm (the WU-288 case fails: WU-301). |
| WU-298 | world-ui | `--missions-shot` shows a "(best pay)" mission at 720/800. |
| WU-299 | world-ui | The clinic says how much cultivation each treatment saves (`Injuries.qi_days_lost_for`; shot: WU-302). |
| C-202 | content | Help: a resting mission's hint says when it is ready. |
| QA-139 | qa | The 2 in 100 drunk-bully fight is data, not a bug (no power_mult: C-209); `--forced` tally in the first-hour sim. |
| QA-128 | qa | Curious sim heals (items, then clinic; `--no-heal`): 8 treatments, Inner Disciple median day 692 vs 746. |
| C-201 | content | Tithe to the Herb Hall: an Azure Cloud deliver mission for 3 Spirit Herbs (35 contribution, 22 stones); it landed twice (duplicate id: C-205, DATA-001). | 
| PERF-001 | systems | NPC menus: `Guidance.first_combat_manual` memoised by (data, region, realm, alignment); mentor options ~300 ms -> < 1 ms. | 
| C-199 | content | Help: eat qi herbs and pills from the Inventory. | 
| WU-293 | world-ui | The HUD hint badge also shows when the first hint names only an NPC (`Interactable.region_marker_names`; shot: WU-297). | 
| C-200 | content | Drive Off the Fog-Antler Stag: an Azure Cloud hunt mission from the QR 5th layer (57/80% at the 5th layer with Iron Fist L2/L3). | 
| QA-136 | qa | Curious sim attempts open sect trials at >= 70% odds (`--no-trial`): Inner Disciple within a year in 2/10 seeds; most trials open at Even/Weak odds. | 
| WU-292 | world-ui | The road wears the hint marker only when a route leads toward the hinted region. | 
| WU-241 | world-ui | `--inherit-shot` adds the Terrace of the Last Stair; menu and journal fit at 720/800. | 
| QA-137 | qa | Sim and old-age test loops skip the monthly autosave: the slowest tests 1.5-3 s faster each; test.sh ~7 min (next: PERF-002). | 
| WU-291 | world-ui | The mission board marks the hint's best mission "(best pay)" and selects it first (`MissionBoard.label_for`; shot: WU-298). | 
| GUIDE-108 | systems | One practise advice, not two (helper only: it does not reach the game, GUIDE-108b). | 
| GUIDE-104 | systems | Open sect trial at 0 in 100: no change (QA-133: the injury, already explained by GUIDE-092). |
| C-189 | content | Help: missions and bounties show your odds; "to the death" can kill. |
| C-194 | content | Help: Next steps hints name the best-paying ready mission. |
| WU-290 | world-ui | `--missions-shot`: mission board list and Ranks tab at 1280x720/800; odds labels fit. |
| GUIDE-107 | systems | Sect hints name the hall and where it is (`_hall_where`). |
| QA-135 | qa | Crafter baselines refreshed after QA-130 (Talisman d365 592 stones, Array 176; C-204 reviews Talisman income). |
| WU-289 | world-ui | `--hint-shot` road marker, route note and clinic badge cases at 720/800; fit. |
| GUIDE-109 | systems | The use-your-herb hint says how much qi and how many days of meditation it is worth. |
| C-198 | content | Two QR 7th layer+ encounters: an elder's carriage, a hunted spirit fox. |
| C-197 | content | The Mist Python (QR 7th layer+): enemy, Misty Forest bounty and encounter. |
| QA-133 | qa | The open trial's 0 in 100 at QR 9th layer was Broken Bones; GUIDE-092 already says so. |
| WU-288 | world-ui | `--hint-shot` best-mission sect line: wraps in the journal at 720/800. |
| WU-287 | world-ui | Bounty board and tournament entries show odds (`UIStyle.odds_text`; Fallen Star Market shot: WU-295). |
| GUIDE-106 | systems | The unexplored-road hint says how far and whether you can win there. |
| C-188 | content | Help: the road out wears the gold marker when the first hint names another region. |
| WU-285 | world-ui | spread_on_screen skips undrawn labels; drawn_label_rect includes the hinted "!" badge (the 1280x720 re-shoot moved to WU-289). |
| C-195 | content | A first-year forest bounty: the Fog-Antler Stag (QR 5th layer+, new non-lethal foe, 54/74% at the 5th layer with Iron Fist L2/L3). |
| GUIDE-103 | systems | At a realm's last layer the qi lines speak of "the Foundation Establishment breakthrough" (Guidance._next_step_name). |
| QA-132 | qa | Fuzz test calls each option once (labels with digits masked): fuzz file ~275 s -> ~148 s, more options reached. |
| GUIDE-105 | systems | The too-dangerous missions line says heal first / grow a stage first / practise <style> first. |
| WU-286 | world-ui | Mission board Defeat/trial/list lines show odds like encounter choices (UIStyle.odds_text). |
| GUIDE-102 | systems | The sect hint names the best ready mission ("The best pays N contribution: <mission>"); Guidance.best_mission. |
| GUIDE-101 | systems | The far-clinic clause names the way ("by way of ..."). |
| QA-130 | qa | Talisman Master's empty purse was a crafter-sim policy bug (bought other crafts' ingredients); fixed, d365 stones 0 -> 376. |
| WU-284 | world-ui | The HUD's first hint wears the gold "!" when it names a place in the region. |
| WU-283 | world-ui | The road out wears the hint marker when the first hint names another region; the route toward it says "The hint points this way." |
| C-191 | content | Two road encounters for the middle QR layers: a caravan guard job (new non-lethal caravan_raider) and a fallen rogue's satchel. |
| C-186 | content | Closed by the planner, no change: QA-130 found a sim policy cause, not data. |
| C-158 | content | Terrace of the Last Stair: a Tribulation Transcendence inheritance in Azure Peak (arbiter 44% at the gate). |
| GUIDE-099 | systems | The empty Fights-you-can-win note says "heal your injuries first" when healing would open a fight. |
| GUIDE-100 | systems | Far-shop lines say "by way of <region>" when the route is not direct (`Guidance._far_where`). |
| C-182 | content | Help: encounter fight choices show odds; rival duels never kill. |
| WU-282 | world-ui | `--encounter-shot` result cases clear queued popups first. |
| WU-281 | world-ui | Labels pushed together by the screen-edge clamp stop overlapping (`Interactable.spread_on_screen`; 720 re-shoot: WU-285). |
| GUIDE-097 | systems | The trial clause says "grow a stage first" when every combat style is mastered. |
| GUIDE-098 | systems | `Guidance.first_hop` and `hinted_region`: which road the hint points down. |
| QA-131 | qa | Crafter baselines refreshed (Talisman Master crafts 46 -> 61, d365 purse 79 -> 0). |
| GUIDE-096 | systems | An open sect trial is always kept in Fights you can win. |
| WU-277 | world-ui | Encounter fight choices show odds (`EncounterWindow.fight_suffix`). |
| GUIDE-093 | systems | The stipend clause says "an" before a vowel. |
| C-187 | content | Misty Forest encounters: spilled herb basket, snared wolf cub (QR 3rd layer+). |
| GUIDE-094 | systems | The idle-cultivation hint replaces the "Gather N more qi" line. |
| GUIDE-095 | systems | The practice payoff is rated unhurt. |
| C-185 | content | Help explains the gold "!" marker. |
| QA-20261022-1 | qa | Mentor menu tests find the spar entry by NPC name (self-filed fix; slow fuzz test: QA-132). |
| C-184 | content | Qingshi encounters: an outer disciple's chore swap, an old boxer's spar (QR 3rd layer+). |
| ENC-007 | systems | Encounter choices carry `chance`/`lethal` (`Exploration.choice_foe`, rival fights via `people`). |
| GUIDE-092 | systems | The trial hint says "Your injuries hold you back: healed, you would win about N in 100" (`Guidance.odds_unhurt`). |
| GUIDE-090 | systems | The thin-defence hint counts what your loot would sell for. |
| WU-280 | world-ui | A gold "!" marks the place the HUD's first hint names (`Interactable.hinted_names`, `HUD.first_hint`). |
| WU-279 | world-ui | `--techniques-shot --payoff` pngs: the "At level 2 you would beat ..." line fits at 720/800. |
| WU-278 | world-ui | Labels draw on a z_index 10 layer; places and NPCs spread together (well/NPC overlap at the screen edge left: WU-281). |
| WU-276 | world-ui | `--encounter-shot` covers `village_boxing_yard` and `forest_hunter_wolf_lunge` (popup over the log: WU-282). |
| WU-271 | world-ui | `--hint-shot` cases for the open sect trial and the "Sell your ..." armor line. |
| C-181 | content | Help: injuries slow cultivation and weaken you in fights (also C-183). |
| C-183 | content | Help: when a fight looks hopeless, check whether healing first would win it (landed with C-181). |
| C-180 | content | Help: a promotion trial is a spar that can injure but never kills. |
| C-177 | content | Ascent-Warden Arbiter `power_mult` 0.95: late gate 77% -> 87%. |
| QA-129 | qa | First-hour curious baseline refreshed: QR3 day 239 -> 200, fights lost 4 -> 3. |
| QA-127 | qa | Crafter sim takes odd jobs when the hint says so: no Array seed stays stuck; Talisman purse still ~0 from d180 (QA-130). |
| QA-111 | qa | Crafter sim `--walk` for order herbs: walking does not raise the delivered share (trips cost more than orders pay). |
| GUIDE-089 | systems | The open-trial stipend sits inside the sentence (fixed by review a616a41; no worker commit). |
| C-176 | content | Help: a fighting style's first levels come quickly; the "Practice to level N" button. |
| C-179 | content | Six helping choices in Fallen Star Market and Azure Peak give renown 3. |
| WU-274 | world-ui | Focus audit for the Techniques screen: no gaps. |
| WU-272 | world-ui | First-hour pngs re-run: edge labels whole; the well label overlaps an NPC and "Sect" hides behind the workshop (WU-278). |
| GUIDE-088 | systems | The armor hint counts what your loot would sell for (`sell_offer`, `budget`). |
| WU-270 | world-ui | Techniques details show "At level N you would beat a <foe> ..." (pngs: WU-279). |
| GUIDE-078 | systems | The buy-ingredient hint warns when buying makes the craft barely pay. |
| GUIDE-085 | systems | The open sect-trial hint gives your odds (`Guidance.trial_odds`). |
| GUIDE-091 | systems | The injury hint says how much cultivation waiting costs (`Injuries.qi_days_lost`). |
| QA-126 | qa | First-year 0% fights came from the sim accepting rival duels and hopeless bounty hunts blind (67 -> 4); encounter odds on screen: ENC-007/WU-277. |
| GUIDE-086 | systems | The practice hint names the fight the next level opens (`Guidance.practice_payoff`). |
| WU-273 | world-ui | --techniques-shot case; Practice button visible and focused at 720/800 and 115%. |
| GUIDE-087 | systems | "Fights you can win" lists an open sect trial (kind "trial"). |
| C-173 | content | Help's Injuries and Healing page names the clinics and salves. |
| WU-268 | world-ui | --hint-shot hint_long: practice days, far-qi distance and stipend lines wrap at 720/800 (the open-trial wording: GUIDE-089). |
| QA-122 | qa | Crafter sim buys only when it can also pay the recipe's stones; Array seeds 4/5 never craft on a 10-stone purse (QA-127). |
| WU-269 | world-ui | World labels are clamped inside the visible screen (pngs not re-run: WU-272). |
| GUIDE-084 | systems | The sect-rank hint says what the next rank pays. |
| WU-267 | world-ui | Techniques screen: "Practice to level N (X days)" button; the mastery line shows the days (pngs: WU-273). |
| GUIDE-083 | systems | The better-qi hint says how far the spot is (Guidance.route_days). |
| C-178 | content | Two first-hour encounters that train your fighting style (boxing yard, hunter's wolf lunge). |
| QA-123 | qa | --practise sim: Iron Fist level 3 by month 3, but ~70 days later QR3 and no earlier Mist Wolf win. |
| CMB-011 | systems | Optional per-enemy `power_mult` (0.5-1.5) scales hp/attack/defense; validated; no enemy uses it yet (C-177). |
| GUIDE-081 | systems | The practice hint says how many days the next level takes (`Techniques.days_to_next`). |
| C-172 | content | Help explains an empty "Fights you can win" and that paying fights are listed first. |
| QA-119 | qa | Crafter sim counts road encounters: an in-village crafter meets none (road_talisman_peddler 0/10 seeds); QA-124 puts it on the road. |
| C-163 | content | Minor Spirit Gathering Array 6 -> 3 stones: never-crafted Array seeds 4 -> 2 of 10. |
| WU-262 | world-ui | First-hour screenshots at 720/800: nothing clipped in windows; the combat report no longer covers later shots (world-edge labels: WU-269). |
| WU-258 | world-ui | --hint-shot: empty fair-fights note and far-armor line fit in HUD and journal. |
| WU-266 | world-ui | tt_pill_b_hint after WU-257: the HUD shows the wrapped pill hint at 720/800; no code change. |
| QA-121 | qa | Foundation +60 days: 0/9 seeds rated >=50% vs their foes even with --defence (injuries, no body art); QA-125 follows heal + body art. |
| WU-265 | world-ui | World map: the Sells line is above the fold at 720/800; no UI change. |
| GUIDE-082 | systems | The far-market armor hint reads as two sentences. |
| WU-264 | world-ui | Focus audit: the world map keeps focus and its details follow the region; no bug. |
| GUIDE-077 | systems | The injury hint looks past the first injury and checks a far clinic's cost. |
| WU-260 | world-ui | The shop says where weapons and armor are sold when it sells none (`gear_elsewhere_line`). |
| C-170 | content | Help says helping travellers and villagers raises renown. |
| WU-263 | world-ui | --shop-shot: Heavenforge Smithy "(upgrade)" tags fit at 1280x720/800; no UI change. |
| WU-256 | world-ui | The world map puts "Sells:" above "Places:" (pngs not re-run: WU-265). |
| WU-257 | world-ui | The HUD keeps a short hint (first sentence + "(J)") instead of hiding them all (pngs not re-run: WU-258/WU-266). |
| C-175 | content | Helping choices of four Qingshi/Misty Forest encounters give renown 3. |
| QA-120 | qa | Late realms after CMB-010: no foe crossed wall -> free; late forced arbiters 48-79%; rival baseline refreshed. |
| GUIDE-076 | systems | The buy-ingredient hint names the nearest market that sells the bought-only ingredient. |
| GUIDE-080 | systems | The Foundation goal ladder asks for a body art and armor. |
| GUIDE-074 | systems | An empty "Fights you can win" says why (thin defence, or practise your style). |
| C-171 | content | Ascent-Warden Arbiter forced fight 96% -> 77% (stage 1; finer knob: CMB-011). |
| GUIDE-075 | systems | The armor hint names the nearest market that sells armor (shared _far_armor_clause). |
| GUIDE-073 | systems | Hints quote the price the shop will charge (sect reputation and renown applied). |
| GUIDE-072 | systems | The thin-defence hint points to the nearest market (Guidance.nearest_selling, 2 hops) when this region sells no armor or body manual. |
| C-159 | content | Help says crafting orders fit what you can gather nearby, and Old Quarry Tailings yields iron. |
| C-164 | content | No change needed: gathered Talisman income is already 2.02/day, bought 0.19 (C-159's check). |
| WU-254 | world-ui | The shop's "(upgrade)" mark weighs every equip stat (none lower, one higher). |
| WU-255 | world-ui | --encounter-shot: the carver's helping choice shows "+5 renown" in the HUD log; fits. |
| WU-253 | world-ui | The world map's region details say what each merchant sells (Guidance.merchant_goods/market_lines). |
| QA-116 | qa | Curious sim follows the thin-defence hint (--defence): rogue at Foundation won 2/8 -> 13/23; 9/9 seeds travelled for gear. |
| CMB-010 | systems | Late realms' Peak is winnable again (Body Integration/Mahayana/TT Peak 49/34/20% -> 76/76/78%). |
| GUIDE-069 | systems | A Qi Refining fighter (stage 3+) with no armor hears about an affordable one sold here. |
| WU-240 | world-ui | --pill-shot: the Heavenly Tribulation Pill window and no-pill hint (the hint is too tall for the HUD; WU-257). |
| QA-117 | qa | Crafter sim follows the buy hint: Talisman never-crafted 2 -> 0/10; Array still 4/10 (purse, C-163). |
| C-169 | content | Help says Qingshi sells no gear and Fallen Star Market (ten days) does. |
| C-167 | content | Road encounters' helping choices raise renown (carver 5, cart 3, lost child 3/5). |
| WU-252 | world-ui | --hint-shot: buy-ingredient and longest thin-defence lines fit (HUD hides hints while injured; WU-257). |
| GUIDE-070 | systems | "Fights you can win" lists paying fights first (bounties listed 2 -> 12). |
| RV-QA-115 | qa | Balance baseline refreshed (small RNG drift only; no flagged rows). |
| C-168 | content | Help says where bought-only ingredients (talisman paper) come from. |
| QA-113 | qa | Peak curve sim: late realms fall off (Body Integration Peak 49%, Mahayana 34%, TT 20%); proposal -> CMB-010. |
| WU-248 | world-ui | Body-art manual rows in the shop say "(defence)". |
| GUIDE-071 | systems | The injury hint says where to heal (owned item, clinic here, merchant, nearby clinic). |
| ENC-006 | systems | Encounter effect `renown` raises local renown in the current region. |
| WU-250 | world-ui | --encounter-shot covers C-166's road encounters; nothing clipped. |
| QA-118 | qa | Road encounters fire for the curious player (27/30 seeds in 36 months); the plain policy never travels. |
| GUIDE-068 | systems | The thin-defence hint names a merchant's armor and a body-art manual source; Qingshi sells no armor. |
| WU-249 | world-ui | Repeated HUD log lines collapse into one with (xN). |
| C-157 | content | Heavenly Tribulation Pill: Tribulation Transcendence breakthrough pill, recipe and auction scroll. |
| WU-251 | world-ui | Focus audit for the road talisman peddler. |
| QA-112 | qa | Late gates sim covers Tribulation Transcendence (only forced TT fight wins 39%; five lethal hunters 0-1%, all slippable). |
| WU-244 | world-ui | The shop marks upgrades: "(upgrade)" on affordable better gear, accent colour on body-art manuals at Foundation+. |
| C-165 | content | Help explains defence at Foundation (body art, armor, heal first). |
| C-166 | content | Three road encounters in the first hours: talisman peddler, milestone carver, rain shelter. |
| WU-243 | world-ui | --hint-shot: the thin-defence and idle-crafter lines fit the HUD and journal (no UI change needed). |
| GUIDE-066 | systems | A crafter out of a bought-only ingredient hears where to buy it (Guidance.buy_ingredient_hint, merchant_selling). |
| GUIDE-067 | systems | goal_ladder_id and goal_ladder read the late ladders from REALM_GOAL_TABLE. |
| WU-246 | world-ui | --first-hour adds workshop, shop, journal and mission board on day 1 and month 1 at Steam Deck sizes; all fit. |
| WU-247 | world-ui | Focus audit: the shop upgrade row buys with ui_accept; an empty crafting screen keeps focus. |
| C-156 | content | The Verdant Remnant gives the Blood Demon Pill scroll instead of a second Visceral Mending one. |
| GUIDE-065 | systems | A thin-defence Foundation cultivator hears about body arts and armor (names only what is missing). |
| GUIDE-062 | systems | One generic realm goal ladder (REALM_GOAL_TABLE) for soul/void/body/mahayana/tribulation. |
| C-161 | content | Three late inheritance guardians wait a stage (win% at the gate 8-11 -> 31-42). |
| WU-242 | world-ui | --tt-foes: the Lightning-Tithe Sovereign threat prompt, lost fight and log fit. |
| QA-114 | qa | Foundation entry gap: the curious player lacks a body art, armor and healing (rogue 0% vs typical 82%). |
| WU-239 | world-ui | Focus audit: Tribulation bell with its gate missed and the Door Ajar grounds menu. |
| PROF-016 | systems | An order short only of spirit stones says so. |
| PROF-017 | systems | Crafting margin wording moves to Alchemy.margin_line. |
| WU-236 | world-ui | --tt-shot: TT goals on screen; the HUD goal line wraps. |
| WU-238 | world-ui | --encounter-shot: the three TT choice encounters fit. |
| C-160 | content | Roadside rogue waits a stage and is rarer (35 -> 12 fights; still 0 wins, rated 5%). |
| QA-109 | qa | crafter_start --prof=<id> and a "crafter crafts" baseline section for every craft. |
| PROF-015 | systems | An order with two gathered ingredients fits the window (Exploration.best_gather_place). |
| WU-237 | world-ui | Inheritance stage names drop the doubled "the" (Inheritances.stage_title). |
| WU-234 | world-ui | --year-shot: the orders line and the longest lapse text fit. |
| TT-001 | systems | Goals at Tribulation Transcendence. |
| C-150 | content | Crafted goods keep markup 1.3 (1.6/1.8/2.0 all break the income guards; recorded in the _doc). |
| GUIDE-057 | systems | A Qi Refining crafter who stops meditating hears about it (last_meditated_day). |
| WU-233 | world-ui | --workshop-shot: the gathering estimate fits the HUD hint and journal Commissions. |
| GUIDE-060 | systems | One recipe-scroll lookup built at load (GameData.scroll_for_recipe). |
| WU-235 | world-ui | Focus audit for the Old Quarry Tailings, Sutra Barge grounds and a Mahayana encounter. |
| QA-110 | qa | late_gates sim covers Soul Formation to Mahayana and inheritance guardians; flags forced fights under 20%. |
| YEAR-011 | systems | The year in review counts crafting orders filled and lapsed. |
| PROF-014 | systems | An open order says how long its short ingredient takes to gather. |
| C-155 | content | Three Tribulation Transcendence choice encounters: bell, cairn, elder waiting for the sky. |
| WU-232 | world-ui | --inherit-shot adds the Mahayana Sutra Barge (menu and journal fit). |
| WU-231 | world-ui | --pill-shot hides the milestone banner over the hint panel. |
| C-154 | content | Six Tribulation Transcendence foes with their fight encounters. |
| PROF-013 | systems | A lapsed order says what you were short (Commissions.short_ingredient, lapse_text). |
| QA-108 | qa | crafter_start sim follows the Mortal nudge: Qi Refining by day 120 in 10/10 seeds. |
| WU-228 | world-ui | --encounter-shot: the three Mahayana choice encounters fit. |
| WU-229 | world-ui | --maha-shot: the Mahayana goal ladder fits the HUD and journal. |
| PROF-011 | systems | "Nearby" means nearby: an order's merchant counts only in the region or one route away. |
| C-152 | content | A Mahayana inheritance: Sutra Barge of the Great Vehicle (Myriad Peaks Ridge). |
| C-149 | content | Three Mahayana choice encounters: vow lamp, last-river ferryman, the ancestor who would not ascend. |
| WU-227 | world-ui | --gather-note: the Old Quarry Tailings place and menu fit at 1280x720 and 1280x800. |
| WU-226 | world-ui | --pill-shot: the Great Vehicle Pill breakthrough window and no-pill hint fit. |
| PROF-012 | systems | An order's count fits the time it takes to gather it (Exploration.gather_rate, Commissions.max_count). |
| C-151 | content | Old Quarry Tailings in Qingshi yields iron; Iron Sword/Armor back on ore (gathered Blacksmith 1.13 -> 1.84/day). |
| WU-225 | world-ui | --inherit-shot: the Hollow of the Unbroken Body menu and journal Opportunities line fit. |
| GUIDE-059 | systems | Item counts are pluralised in the message log and order texts. |
| WU-215 | world-ui | --hint-shot: the broke-crafter odd-jobs line fits. |
| WU-230 | world-ui | Plural item names in the shop sell-all summary, sect stipend line and map letter mark. |
| C-153 | content | Late hunters you cannot slip away from meet you a stage later (win% 3-31 -> 31-56). |
| MAHA-001 | systems | Goals at Mahayana. |
| QA-20261017-1 | qa | Mass-noun items keep their name in the plural ("3 Cold Iron"); 12 items.json plural overrides. |
| WU-224 | world-ui | --workshop-shot: the longest order label cuts at a whole word and fits. |
| C-148 | content | Six Mahayana foes, each with a fight encounter. |
| PROF-010 | systems | A two-rank jump names every recipe it opens. |
| WU-223 | world-ui | --gather-note: the Village Herb Slope note wraps inside the menu in every season. |
| C-147 | content | Great Vehicle Pill, a Mahayana breakthrough pill (Alchemist rank 10; scroll at the Fallen Star auction). |
| GUIDE-056 | systems | Item names are pluralised in requirement reasons (Text.plural, items.json `plural`). |
| C-136 | content | A Body Integration inheritance: Hollow of the Unbroken Body. |
| WU-222 | world-ui | --goal-shot: the journal's "Next recipe" goal line fits. |
| QA-107 | qa | Crafter sim --orders: orders lapse because one ingredient is rare or a region away, not the reward or the sim's policy. |
| WU-220 | world-ui | --hint-shot: the Mortal nudge fits the HUD hint panel. |
| GUIDE-055 | systems | A gather site's note also lists what grows there all year. |
| WU-221 | world-ui | --encounter-shot: C-143's three crafter encounters fit. |
| GUIDE-054 | systems | A Mortal crafter hears that they have not begun cultivating. |
| WU-219 | world-ui | The workshop order label cuts at a word boundary. |
| QA-106 | qa | Late-realm fight gates table: three non-lethal hunters can't be slipped and win 3-31% at their gate. |
| WU-216 | world-ui | --rankup-shot: a craft's rank-up lines fit the message log. |
| GUIDE-051 | systems | herb_place's out-of-season fallback names the next season the herb grows in. |
| QA-102 | qa | Crafter-start sim follows the order line: a hint-following Alchemist ends month 6 with 241 stones vs the curious 69; orders rarely delivered. |
| WU-214 | world-ui | --workshop-shot: the journal Commissions section with the "Needs <item>: <where>." line fits. |
| QA-104 | qa | A crafter's first year: keeps earning (463 stones at d365) but is still Mortal in 8/10 seeds; no hint ever says meditate. |
| BI-001 | systems | Goals at Body Integration. |
| PROF-009 | systems | Orders prefer something you can gather or buy nearby. |
| PROF-008 | systems | A craft's rank-up says what it opens. |
| WU-218 | world-ui | A new crafter's first hour on screen (--crafter) and two wording fixes. |
| C-146 | content | Blacksmith and Array Master crafting beats odd jobs when gathered. |
| QA-105 | qa | --breakdown for the profession income sim: crafting days and the crafted sell cap are why gathering beats crafting. |
| C-143 | content | Three first-year crafter encounters: herb cache, old alchemist's notes, broken forge. |
| WU-217 | world-ui | --encounter-shot: the Body Integration choice encounters fit, gates missed and met. |
| C-145 | content | The redundant Spirit Gathering Pill scroll is no longer handed out. |
| WU-193 | world-ui | --body-shot: the Body Integration goal ladder fits at 1280x800 and 1280x720. |
| GUIDE-053 | systems | The journal's profession goal names the next recipe to learn. |
| QA-103 | qa | The curious QR9 slowdown (476 -> 577 days) came from QA-087's sim-policy change, not the game; QR9 in 12 months is one seed. |
| GUIDE-050 | systems | The odd-jobs hint counts only the stones you still lack (Alchemy.shortfall_cost). |
| WU-213 | world-ui | --year-shot: the year review with the rival line fits at 1280x720 and 1280x800. |
| C-129 | content | Three Body Integration choice encounters (drowned god, one-body arbiter, bone court petition). |
| WU-212 | world-ui | Focus audit: workshop with odd jobs and an order, crafting after the last ingredient, herb gather site. |
| C-142 | content | The crafting help says gathering or filling orders is what makes an early craft pay. |
| GUIDE-052 | systems | An open order says what you are missing and where it grows (journal and HUD). |
| C-144 | content | Every craft has a rank-1 recipe within reach of Qingshi (array, beast tamer, blacksmith starters; Spirit Gathering Pill is a starter). |
| GUIDE-049 | systems | The crafter hints fade at rank 2, not after 5 crafts: a new Alchemist ends month 6 with 262 stones (was 56). |
| WU-211 | world-ui | --hint-shot: the HUD hint panel with the longest crafter hints fits at 1280x800 and 1280x720. |
| C-128 | content | Six Body Integration foes, each with a fight encounter. |
| WU-210 | world-ui | --rival-shot: the caught-up notice and the journal Household line fit. |
| WU-209 | world-ui | Workshop "1 recipe" label; honest "Gathered materials" margin hint. |
| QA-101 | qa | Profession income sim has an odd-jobs row: odd jobs 0.78-1.10/day beat gathered Blacksmith (0.51) and Array Master (0.60) crafting. |
| YEAR-010 | systems | The year in review says where your rival stands. |
| GUIDE-048 | systems | The herb hint and the crafting screen respect seasons and name the region. |
| PROF-007 | systems | A new crafter's first order comes the day they start (only for the new craft, review fix). |
| RIVAL-020 | systems | Catching up with your rival is news (once per realm). |
| GUIDE-047 | systems | A broke crafter hears about odd jobs in their own craft. |
| WU-195 | world-ui | The workshop says what work pays; the crafting screen says what a recipe costs and sells for. |
| PROF-004 | world-ui | Crafters can take odd jobs in their own craft at the workshop. |
| WU-201 | world-ui | --craft-shots for every craft; one place per missing ingredient, "found at" for non-herbs. |
| WU-207 | world-ui | --rival-shot: the journal's rival reach lines fit at 1280x800 and 1280x720. |
| WU-208 | world-ui | --workshop-shot: a practised Alchemist with an open order and odd jobs fits at 1280x720. |
| C-137 | content | The Minor Spirit Gathering Array pays when gathered (0.60 stones/day, was -0.18). |
| C-141 | content | Guard test: every rank-0 recipe ingredient is within reach of Qingshi (no data change needed). |
| C-140 | content | The professions help page names a crafter's odd jobs (done by review 4e412f5). |
| QA-094 | qa | Balance baseline refreshed; curious QR9 median slowed 476 -> 577 days (QA-103). |
| QA-100 | qa | Crafter-start sim: a new Alchemist is ahead at day 30-90 but stops earning at ~day 60 once the herb hint fades. |
| GUIDE-046 | systems | The herb hint looks one region further (regions a short walk away). |
| C-139 | content | Help pages catch up with odd jobs, gathered herbs, the "Used in" line and craft renown. |
| RIVAL-018 | systems | The journal says which realm to reach before challenging a rival who is far ahead. |
| WU-206 | world-ui | The crafting screen names where a missing herb grows (Guidance.herb_place). |
| PROF-005 | systems | Material value counts the spirit stones a recipe spends (1 per stone). |
| C-138 | content | A Beast Tamer choice in the first hours: The Snared Fox Kit. |
| PROF-006 | systems | A choice can ask only that you practise a craft (min_profession rank 0); C-134's choices open to Apprentices. |
| WU-204 | world-ui | Banner shots with the longest real arrival subtitle and milestone. |
| WU-205 | world-ui | Workshop and Bounty Board no longer hide under the HUD at the village spawn view. |
| QA-099 | qa | The sims no longer leak a resource at exit. |
| QA-098 | qa | The sims buy Void Refinement and Body Integration pills. |
| C-135 | content | Body-Void Union Pill: a Body Integration breakthrough pill. |
| WU-200 | world-ui | Year-review shot with the newest lines (realm change, lost inheritance, name spread, crafts). |
| YEAR-009 | systems | The year in review says what your craft earned (work, commissions, crafted sales). |
| C-134 | content | Three first-hours encounters with blacksmith, talisman/array and alchemist (Spirit 12, a fight) choices. |
| QA-097 | qa | Profession income sim crafts instead of working: bought ingredients lose money, gathered Alchemist 1.52/day, Array Master -0.18. |
| GUIDE-044 | systems | The newcomer's workshop hint names the Doctor's monthly pay. |
| C-133 | content | Every profession's first recipes pay (Minor Spirit Gathering Array costs 28, sells 29). |
| WU-202 | world-ui | The notice banner's subtitle stays one line (ellipsis past 960 px). |
| RENOWN-007 | systems | A delivered commission (+5) or a patients session (+2) spreads your name. |
| GUIDE-042 | systems | A crafter hears where the herbs for their recipes grow in the region. |
| INH-006 | systems | The year in review only mourns inheritances you knew about. |
| QA-087 | qa | Rival sim challenges only listed bouts: 7 won, 0 lost; first win in 1/10 seeds in 36 months. |
| WU-203 | world-ui | A gather site says which of your recipes its herbs feed ("Used in: ..."). |
| C-125 | content | Rank-4 blacksmith, talisman and array master choices at Nascent Soul. |
| WU-199 | world-ui | Place labels already stay inside the map (WU-160 clamp); closed as not needed. |
| C-132 | content | Odd jobs pay three times as much (Doctor 15 a month at rank 0); professions now pay 0.78-1.10 stones/day. |
| C-124 | content | Three once-only Void Refinement rival encounters (friendly, proud, bitter), each with a duel and a peaceful way out. |
| WU-198 | world-ui | The epilogue's "Known as Renowned in ..." line fits at 1280x800 and 1280x720. |
| QA-096 | qa | Curious sim --trace=<seed>: seed 7 no longer stalls (QR7 at month 13, Foundation at month 28). |
| WU-197 | world-ui | --banner-shot: the notice banner sits clear of the HUD vitals, Goal line and hints. |
| C-131 | content | An Alchemist's first four pills sell for 1.2-1.3x their herb cost. |
| YEAR-008 | systems | The year in review says your profession grew a rank. |
| PROF-003 | systems | Professions.work_preview and Alchemy.recipe_margin: what work and a craft pay. |
| WU-196 | world-ui | --renown-shot: arrival banner and journal renown lines fit at 1280x800 and 1280x720. |
| GUIDE-041 | systems | "Try something new" hints start in the third month (day 60) instead of day 180. |
| WU-194 | world-ui | The death lesson bands on the rounded odds it prints. |
| C-127 | content | Void Piercing Pill: a Void Refinement breakthrough pill, recipe from the Space Folder inheritance. |
| WU-190 | world-ui | --encounter-shot: encounter windows with attribute, profession and enemy choices fit. |
| EPI-003 | systems | The epilogue names your fame ("Known as <title> in <region>"). |
| QA-20261016-1 | qa | Renown titles count places, not tiers climbed (one town can no longer earn Known Across the Land). |
| C-123 | content | Voidwalker Body: a seventh body tempering stage for Void Refinement. |
| RENOWN-006 | systems | The journal says how close your next renown title is. |
| QA-095 | qa | Curious sim buys a life at 1x recharge cost at <= 1 life: no seed ends early in 36 months (final deaths 2 -> 0). |
| WU-188 | world-ui | Void Refinement ladder shot (--void-shot): HUD goal line and journal fit at 1280x800 and 1280x720. |
| C-130 | content | Milestones "A Name Spoken" (1 renown title) and "Known Across the Land" (4). |
| WU-192 | world-ui | The arrival banner says "Known here: <title>" where your name has a title. |
| QA-086 | qa | Quiet-stretch sim: a meditate-and-explore newcomer goes up to 60 days with nothing new (median 7); curious median 2, max 34. |
| GUIDE-038 | systems | Long waits read in months or years ("about 24 years"), not thousands of days. |
| WU-191 | world-ui | The HUD Goal line follows the realm's goal ladder. |
| C-126 | content | The Drunk Bully is non-lethal: losing to him leaves you beaten, not dead. |
| GUIDE-040 | systems | The low-lives hint is honest about the stones you hold and an empty artifact. |
| QA-093 | qa | Profession income sim: professions pay 0.26-0.37 stones/day vs 2.24 for gathering; crafting from bought herbs loses money. |
| WU-180 | world-ui | Journal shot with debts, a grudge and an inheritance deadline: fits at 1280x800 and 1280x720. |
| WU-181 | world-ui | The first-hour combat shot uses a real seeded fight (Victory: Wild Boar, Rated: Weak). |
| INH-005 | systems | The year in review remembers an inheritance lost to rivals. |
| C-122 | content | A Void Refinement inheritance: Door Ajar of the Space Folder. |
| GUIDE-036 | systems | A "Save for" goal names a source (a recipe or an auction) for a breakthrough pill no shop sells. |
| VOID-001 | systems | Void Refinement goal ladder in the journal and HUD. |
| RENOWN-005 | systems | Renown from an encounter choice posts "Word of it spreads through X (renown +N)". |
| GRAT-002 | systems | The journal's grudge line names the amends cost and where to make them. |
| YEAR-007 | systems | The year in review says in how many places your name became known. |
| WU-158 | world-ui | Newest windows checked at 1280x720; the notice banner moved to the top fifth so it no longer covers window titles. |
| WU-187 | world-ui | Shots of the respawn screen (98% odds, long foe name) and a four-line year review; both fit at 1280x800 and 1280x720. |
| WU-189 | world-ui | The mission board warns when a risky lethal fight meets a nearly empty Creation Artifact. |
| WU-184 | world-ui | Soul Formation shot: HUD and journal goal ladder fit at 1280x720 and 800. |
| WU-186 | world-ui | Focus audit: journal debts/inheritance/Soul Formation lines, sheet People list, inheritance grounds menu. |
| C-102 | content | Renowned requests retuned to about a week of the best ordinary income (1.5-2.2x a sect mission). |
| C-120 | content | Renown on four honourable encounter choices. |
| C-121 | content | One help page, "Debts and Grudges", replaces two overlapping ones. |
| QA-091 | qa | Curious-years sim prints a per-foe table, fight origins and artifact lives; deaths are volume, not rating mismatches. |
| YEAR-006 | systems | The year in review says when the Creation Artifact pulled you back from death. |
| C-117 | content | Three once-only Nascent Soul encounters where you give up a fruit or stones for a Dao insight, practice or renown. |
| SOUL-002 | systems | The Soul Formation inheritance goal names a Soul Formation inheritance (not "claim two", done on arrival). |
| C-103 | content | Rank-3 profession choices at Core Formation (beast tamer truce, alchemist crater pill, doctor ferryman). |
| WU-183 | world-ui | `--late-realms` sheet shot with "(owes you)", "(holds a grudge)" and a rival "a slight": fits at 1280x800/720, no fix. |
| QA-092 | qa | The curious sim walks to forest/marsh/mountain while its rival is bitter: rival_spoils_gathering met 0 -> 3 seeds. |
| INH-004 | systems | Inheritance status text uses the "N months left before rivals arrive" wording. |
| RENOWN-004 | systems | Encounter choices may carry `renown` 1..50 (validated), granted after the choice (after a won fight for enemy choices). |
| C-116 | content | Help page "Debts and Grudges" (overlaps the older "Karma, Grudges and Debts": C-121). |
| WU-185 | world-ui | The respawn screen's lesson depends on the odds: "still fell" at >= 90%, "either way" at 50-90%, "grow stronger" below. |
| C-119 | content | Ten Void Refinement encounters: 6 fights, 3 once-only alignment forks, 1 dao fortune (landed with C-118). |
| C-118 | content | Six Void Refinement foes; sim entry 2-42%, peak 54-98%. |
| WU-182 | world-ui | Year-in-review banner shot with four long lines fits at 1280x800/720. |
| QA-084 | qa | renowned_pay.gd compares each renowned request with a week of gathering, profession work and sect missions; C-102 gets the numbers. |
| GUIDE-037 | systems | `Rivals.where_text`: one rule for naming the rival's region on the sheet and in the journal. |
| C-106 | content | Three once-only Core Formation encounters where you give up a salve, stones or a lotus seed for a lasting gain. |
| YEAR-005 | systems | The year in review leads with survived tribulations and claimed inheritances. |
| C-115 | content | Three once-only Soul Formation rival encounters, one per attitude (reviewer reworded the bitter cairn). |
| GRAT-001 | systems | Journal "Debts and grudges": who owes you (gifts, allies in their region) and who may ambush you. |
| QA-090 | qa | The curious sim never explores the bitter-spoils regions while the rival is bitter (0 days); the encounter is fine. |
| INH-003 | systems | Opportunities lines say how long an inheritance waits ("3 months left", warning under a year). |
| WU-179 | world-ui | The sheet's rival line reads in words ("a slight"), no raw favor/grudge numbers. |
| WU-178 | world-ui | The sheet's People list shows "(owes you)" and "(holds a grudge)", even at favor 0. |
| C-114 | content | Starfire Body: a sixth body tempering stage for Soul Formation. |
| SOUL-001 | systems | Soul Formation goal ladder in journal and HUD. |
| C-113 | content | Help on inheritance trials. |
| QA-089 | qa | GUIDE-033's rival bout tests build a fair bout for certain and can no longer skip. |
| C-112 | content | Three once-only Nascent Soul rival encounters, one per attitude, each with a duel and a peaceful choice. |
| WU-177 | world-ui | `--death-shot`: the final-death screen with clan, children, a met rival and 8 life-record lines fits at 1280x800 and 1280x720. |
| INH-002 | systems | A failed attribute trial says "needs N, you have M". |
| WU-172 | world-ui | `--late-realms` meets a rival in another region with a bout record; the Rival line wraps without clipping. |
| QA-088 | qa | Regression test: the three rival-attitude encounters are eligible in their regions (8-13% of the pool); QA-083's 0 is the sim's doing. |
| C-111 | content | Silence of the Reeds Spirit 11 -> 10; the inheritance sim walks multi-hop routes. Reed hermit claimed 0/10 -> 4/10. |
| WU-174 | world-ui | The sheet's rival line names the rival's region when it is not yours. |
| EPI-002 | systems | The epilogue names your rival, their realm, whether they fell, and the bout record. |
| WU-176 | world-ui | The current interact target no longer draws its own label under the prompt. |
| WU-175 | world-ui | First-hour shots re-checked against WU-157: 3 items fixed, edge labels and the staged combat report remain (HANDOFF). |
| WU-173 | world-ui | The spar / rival challenge option shows its odds ("Even, 52 in 100"). |
| C-110 | content | Milestones Crossed Hands (1 bout won) and A Worthy Rival (10). |
| YEAR-004 | systems | The year in review counts bouts with your rival. |
| NS-007 | systems | Nascent Soul goal ladder (Middle stage, a Nascent Soul foe, an inheritance, Vajra Body) in journal and HUD. |
| WU-171 | world-ui | Focus audit: title separator menu, tinted option, disabled rival challenge, tagged encounter window; no fixes needed. |
| RIVAL-017 | systems | Done by the reviewer (07e4932): the bout record lives in world_flags per current rival and is cleared on succession. |
| C-107 | content | Help: a rival answers any challenge unless bitter, the bout record, successors. |
| EFF-004 | systems | `Effects.check` refuses `profession_xp` for a profession not taken up. |
| WU-170 | world-ui | `--late-realms` shots reach the sheet's later lines (life record, strongest foe); Rival section not met in the shot (WU-172). |
| GUIDE-035 | systems | The journal's rival line names the rival's region when it is not yours. |
| C-108 | content | A successor rival's first meeting (flag `rival_meeting_from`): the newcomer means to take the fallen rival's place. |
| WU-166 | world-ui | The sheet's rival line ends with the bout record. |
| WU-169 | world-ui | Help list shows group headers. |
| RIVAL-016 | systems | LifeStats `rival_bouts_won/lost`, a first-win line, `Rivals.bout_record_text` on the journal rival line. |
| WU-167 | world-ui | Sheet Next steps shows 3 hints plus "More in the Journal". |
| QA-071 | qa | Early-inheritances baseline refreshed: reed_hermit_hut claimed 0/10 (Silence of the Reeds blocks, C-111). |
| WU-165 | world-ui | HUD status/log panels fade to 0.35 over the player and nearby place labels. |
| C-105 | content | Help pages in six groups (`groups` + per-page `group`, validated). |
| GUIDE-034 | systems | Journal Next steps skips hints that repeat a Goals line. |
| GUIDE-032 | systems | "Save for" pill goal in the last three stages of any realm (Qi Refining keeps 6+). |
| C-109 | content | Rival duel choices add rival_grudge 5 (not 10); guard test against one duel making the rival bitter. |
| QA-083 | qa | Rival sim prints attitudes: default policy 100% proud; curious 50/26/24; rival_spoils_gathering never met (QA-088). |
| GUIDE-033 | systems | `fair_fights` lists the rival bout (kind "rival") when fair, in region, not bitter. |
| WU-164 | world-ui | Tribulation attempt option tinted for "close" / "would not survive"; tribulation screen uses CLOSE_CALL_SHARE. | 
| WU-163 | world-ui | `--late-realms` shots (Foundation Peak, Core Early) fit at 1280x800/720; duplicates noted (GUIDE-034, WU-170). | 
| C-099 | content | Help page "Rival Moods". | 
| C-104 | content | Help page "Goals". | 
| WU-162 | world-ui | NPC menu test: a bitter rival's Challenge entry is disabled with RIVAL-012's reason (no code change). | 
| RIVAL-015 | systems | Hint: a bitter rival will not cross hands, make amends (cost). Code landed as 911d1e3 "fixup spacing". | 
| QA-085 | qa | tests/sim/first_fights_truth.gd: the boar is rated 100%, wins 100%; the WU-157 defeat shot was staged. No foe off by >15 points. | 
| WU-161 | world-ui | ChoiceMenu: separator under the title so it never reads as an option. | 
| RIVAL-014 | systems | A successor rival 180 days after your rival dies (not by your hand); first meeting replays; `flag_count` ignores text flags. | 
| GUIDE-031 | systems | `Guidance.drop_goal_echoes`: HUD hints that repeat the goal are dropped; first goal names Qingshi Village. | 
| C-101 | content | Three once-only Foundation give-up encounters (cliff pill, array recipe stones, marsh crystal). | 
| WU-160 | world-ui | `Interactable.clamp_labels` keeps place labels inside the map's left/right edges (HUD overlap: WU-165). | 
| FOUND-007 | systems | `Guidance.CLOSE_CALL_SHARE` 0.9: the readiness line says "close" (bare + Stone Skin at -500 no longer reads ok). | 
| RIVAL-012 | systems | `check_spar` skips the favor check for your rival; a bitter rival refuses ("They want a real fight."). | 
| C-100 | content | Three Core Formation rival encounters (boast, secret realm gate, tribulation question). | 
| CORE-001 | systems | Journal "Core Formation goals" ladder (Middle, a Core foe, a secret realm floor, Golden Body). | 
| C-098 | content | `profession_xp` on all seven profession-gated choices (15 at rank 1, 30 at rank 2); data test. | 
| QA-082 | qa | Fair-fights sim counts explore entries: 101 listed, 24 taken, 100% won; no follow-ups. | 
| WU-155 | world-ui | The rival's menu reads "Challenge your rival X to a bout"; "X accepts your challenge." (bitter-rival test waits for RIVAL-012, see WU-162). |
| RIVAL-013 | systems | `Rivals.attitude_change_line`, posted after gifts, chats, spars, karma acts, letters and rival encounter choices. |
| C-095 | content | Rank-2 profession choices on three Foundation encounters (array master, talisman master, blacksmith). |
| WU-157 | world-ui | First-hour screenshots: all fit at 1280x800; findings in HANDOFF (edge labels, Goal/hint repeat, explore header). |
| WU-159 | world-ui | Sheet: "Strongest foe beaten: <realm>" from the beat_realm flags. |
| WU-156 | world-ui | Test: the longest tagged choice fits at 1280x800 and 1280x720; no layout change needed. |
| C-097 | content | Tribulation help page explains the readiness line. |
| QA-081 | qa | tests/sim/readiness_truth.gd + guard test: the verdict matches survival except bare+Stone Skin at alignment -500 (says ok, 56%). |
| C-093 | content | rival_shares_insight / rival_spoils_gathering / rival_public_challenge by attitude. |
| WU-154 | world-ui | Encounter window footer explains bracketed tags and names the Help key. |
| EFF-003 | systems | `profession_xp` effect (trains professions already taken up; validated 1..500). |
| FOUND-006 | systems | `beat_realm_<id>` world flags; Foundation goal "Win a fight against a Foundation foe". |
| QA-080 | qa | tests/sim/renowned_pay.gd: renowned requests pay 2.5-25x a week of gathering (village dispute 1.5x). |
| RIVAL-010 | systems | Encounters can require `rival_attitude` (friendly/bitter/proud); the roll passes the rival's favor. |
| WU-151 | world-ui | The rival's attitude on the sheet and in Look; their label turns warning-colored while bitter. |
| C-096 | content | Three once-only Qi Refining encounters (forest, village, marsh) with choices that cost items. |
| C-094 | content | Help page "Choices and Checks". |
| WU-152 | world-ui | Focus audit: encounter with check/locked/all-locked choices, world map with a bounty, breakthrough window with lessons; no fixes needed. |
| RIVAL-011 | systems | One news line when your rival dies (none for your own kill). |
| QA-079 | qa | Every balance baseline section refreshed on 5992328; no regression flags. |
| RIVAL-009 | systems | `Rivals.attitude`: bitter (grudge >= `bitter_grudge`), friendly (favor >= `friendly_favor`) or proud; journal wording. |
| GUIDE-029 | systems | `Guidance.pill_gap_note`: under the Save-for goal, which fair fights pay toward the Foundation pill. |
| WU-150 | world-ui | The HUD fair-fight line drops its percent when it would not fit (checked by font measurement). |
| C-092 | content | Rival follow-ups: sparring reward, rival help page. |
| CHOICE-003 | systems | Choice tags also name alignment requirements and item costs. |
| WU-153 | world-ui | Tribulation readiness on the breakthrough attempt option. |
| WU-148 | world-ui | The realm card names the rival a breakthrough just passed (reviewer: cleared per attempt). |
| GUIDE-030 | systems | `fair_fights` rates up to 2 exploration foes of the region when fewer than 3 fights were found (kind "explore"). |
| C-091 | content | Attribute checks (Spirit, Fortune, Charisma, Constitution 12) on four first-year encounters. |
| WU-149 | world-ui | A failed major breakthrough posts the lesson it taught you. |
| QA-078 | qa | tests/sim/rival_story.gd; fix: a mortal rival counted as "surpassed" on day 15. Now surpassed in 3/10 default runs (median day 648). |
| FOUND-005 | systems | `Guidance.tribulation_note`: on the last stage before a tribulation, waves, likely damage vs hp, and whether you would survive. |
| FOUND-004 | systems | Journal "Foundation goals" ladder; the HUD goal banner follows both ladders (reviewer fixed the last-goal announcement). |
| C-090 | content | Rank-1 profession choices on four encounters (doctor, blacksmith, alchemist, beast tamer). |
| RIVAL-008 | systems | Surpassing spurs the rival's diligence (`spurred_diligence` 0.1, cap 0.95); overtaking you again clears `rival_surpassed`. |
| C-062 | content | Four `min_renown` requests: caravan escort, duel judge, marsh corpse refiner, ridge beast truce; data test per region. |
| WU-146 | world-ui | Encounter choices read "[Comprehension 12] ..." from the `check` tag. |
| WU-147 | world-ui | World map marks your bounty hunt, else up to 2 takeable offers per region. |
| QA-076 | qa | `--wait-for-pill=N`: waiting up to 120 days closes the pill gap for every short seed; 1/9 attempts under 50%. |
| QA-077 | qa | Answered in QA-076's commit: bounties still listed 3 times in 120 months (GUIDE-028 did not raise it). |
| QA-073 | qa | Not needed: unit suite already 408 s (QA-068 + PERF-001), under the 420 s goal. |
| CHOICE-002 | systems | `requires.min_profession`, validation, `check` tag on `Exploration.choices`. |
| C-087 | content | Three Foundation rival encounters (herb bid, rival cornered by a wolf, terrace challenge). |
| RIVAL-007 | systems | Monthly `_rival_news` also checks for surpassing a rival already behind. |
| C-088 | content | "Answer better than {rival}" at the sect lecture (Comprehension 12). |
| WU-145 | world-ui | `--breakthrough-shots`: everything fits at 1280x720; 720p button test added. |
| WU-144 | world-ui | HUD line "Fair fight: <enemy> (<rating> <pct>)", full entries in the tooltip (720p shot not re-run: WU-150). |
| QA-075 | qa | Curious sim does chore fights rated >= 70%: deeds listed 1, taken 1, won 1. |
| C-089 | content | Help: "Your Rival" page and the lessons of failed breakthroughs. |
| C-085 | content | Guard test: every region with a Qi Refining fight has a Qi Refining bounty; new ridge stone ape bounty. |
| GUIDE-028 | systems | `fair_fights` rates every local/nearby takeable bounty, not just the first. |
| WU-132 | world-ui | `--win-shots` screenshot pass: nothing clipped at 1280x800/720; HUD fair-fight line ellipsizes (WU-144). |
| WU-142 | world-ui | Breakthrough window shows stones held against the pill price. |
| WU-136 | world-ui | Focus audit: breakthrough window, mission board, realm card, shop list; no fixes, test added. |
| QA-072 | qa | Curious sim saves for and takes the Foundation pill: pill share 0% -> 42%, attempts under 50% 10/15 -> 5/14; 3 seeds still 130-190 short (QA-076). |
| CHOICE-001 | systems | Encounter choices take `requires.min_attributes`. |
| RIVAL-006 | systems | `Rivals.surpassed`, `rival_surpassed` flag, one-time line, surpass_the_rival milestone. |
| C-083 | content | Help pages: style practice, fair fights, inheritance trials. |
| RIVAL-005 | systems | Word of the rival's major breakthroughs (`rival_seen_realm`). |
| WU-140 | world-ui | Breakthrough window shows the next realm's description (`realm_blurb`). |
| C-065 | content | Festival activities for Qingming (grave sweeping) and Mid-Autumn (moon viewing). |
| FOUND-003 | systems | Failed major breakthroughs add `failure_bonus` 0.03 (cap 0.09), reset on success; `breakthrough_failures` saved. |
| WU-143 | world-ui | World map mark "Your rival: <name> (<relation>)". |
| GUIDE-027 | systems | `Combat.RATING_SAMPLES` (40) everywhere; mission hint agrees with the board. |
| WU-141 | world-ui | Look at your rival says where you stand. |
| WU-137 | world-ui | `RealmCard` at a major breakthrough (waits for the tribulation screen: reviewer fix). |
| QA-074 | qa | QA-066 test filters attempts to Qi Refining -> Foundation. |
| C-086 | content | Three first-year rival encounters (herb seller's pill, wounded rival in Misty Forest, sect lecture). |
| PERF-001 | systems | `Combat.win_chance` memoised by `fight_fingerprint`, cleared at 256 entries; hint builders not timed. |
| WU-139 | world-ui | The sheet's rival line appears only after the first meeting, worded by `Rivals.relation_text`. |
| C-082 | content | Three once-only Qi Refining encounters raise Constitution, Spirit or Comprehension by 1. |
| WU-138 | world-ui | NPC label " (rival)" after the meeting (danger color while a realm ahead); Look says "Your rival.". |
| RIVAL-004 | systems | `Rivals.relation_text`; journal "Rival: <name>, <realm> (<relation>)" after the meeting, or "(fallen)". |
| QA-070 | qa | Curious sim takes bounties rated >= 70%: 3 listed in 120 months, all won; deeds listed 12, taken 0 (GUIDE-028, QA-075). |
| WU-125 | world-ui | HUD "Fair fight:" status line, cached, dropped first by the layout fit. |
| DLG-001 | systems | Dialogue condition `practice_pending`; Elder Mo's practise line for any fighting style. |
| GUIDE-026 | systems | `fair_fights` rates open chore fights (kind "deed"). |
| FOUND-002 | systems | `Injuries.chance`; `Guidance.breakthrough_risk_text` on the meditation attempt option. |
| RIVAL-003 | systems | `Rivals.first_meeting_due`, `rival_first_meeting` story event around day 10, `{rival}` in dialogue, `rival_met` flag. |
| WU-129 | world-ui | Inheritance attempt label names the next trial's need (`trial_note`). |
| WU-134 | world-ui | Breakthrough window: chance terms, risk, Take <pill>, pill source, Attempt / Not yet. |
| C-063 | content | Rank-0 fight missions >= 81% at their gate for a typical player (guard test; no data change). |
| C-077 | content | Four first-year encounters that train your technique; wandering boxer spar 70% at entry. |
| C-084 | content | A `description` for every realm (validated, < 220 chars). |
| QA-066 | qa | Foundation breakthrough sim: 45 days at the bottleneck, 2 attempts, 11/16 under 50%, no pill bought (300 vs ~170 stones). |
| QA-068 | qa | Per-test timing and "Slowest tests"; fuzz files run without HUD hints; unit suite 971 s -> 531 s. |
| QA-069 | qa | Default newcomer retries an open chore at >= 70%; seed 10 now wins on day 141. |
| QA-057 | qa | Not needed: C-063 changed no data, and QA-062 already re-ran the curious sim. |
| WU-126 | world-ui | `MissionBoard.ordered`: takeable fights by rating first, then other takeable missions, unavailable last. |
| WU-135 | world-ui | Breakthrough posts the lifespan and qi-rate gain; banner subtitle "Lifespan +N years" (`EventBus.breakthrough_details`). |
| QA-067 | qa | Fair-fights sim: median 1 listed fight a month; listed fights won 83/88 (94%) vs 98% rated. Bounties untested (QA-070). |
| GUIDE-023 | systems | `Guidance.fairer_fight_note`: loss advice names a fairer fight. |
| GUIDE-024 | systems | Mission hint counts a fight mission as ready only at >= 50% and says how many are too dangerous. |
| WU-133 | world-ui | Shop list ~60% of the panel; "(fighting style)" moves to the detail pane when a row would not fit (`ShopScreen.row_fits`). |
| FOUND-001 | systems | "Save for a <pill>" journal goal from Qi Refining 7th Layer; `Guidance.next_realm_pill`. |
| C-081 | content | Marsh corpse puppet bounty (Qi Refining 6th Layer, 40 stones, 69% at the gate). |
| C-079 | content | Not needed: grave guardian ape 49% and well bandit 77% at layer 1 (measured during C-081). |
| GUIDE-021 | systems | `Guidance.fair_fights` and the journal's "Fights you can win". |
| QA-065 | qa | `--trace`/`--seed` in simulate_first_hour; seed 10 lost the boar chore once and the default policy never retries (QA-069). |
| WU-127 | world-ui | `--style-shots` screenshot pass; shop rows ellipsize with a tooltip (wider list: WU-133). |
| RUMOR-003 | systems | Rumors take `about_inheritance` / `about_secret_realm` and go quiet once found, entered or past. |
| EFF-002 | systems | `practice_days` effect via `Techniques.train_best_combat`. |
| C-080 | content | Elder Mo's "practise" node; new dialogue condition `max_technique_level`. |
| WU-131 | world-ui | "Goal done" banner when a first goal ticks off. |
| QA-064 | qa | tests/sim/early_inheritances.gd: founder well 10/10 claimed, sword mound 6, fist saint 4, reed hut 0 (attribute trials block: C-082). |
| MENTOR-004 | systems | `same_sect_min_favor` (5) on pointers and spars from your own sect's seniors. |
| INH-001 | systems | Realm trials take `min_stage`; the Rotting Pier needs Qi Refining 5th Layer. |
| C-078 | content | A first fighting style for sale in every region with a merchant (marsh: Cloud-Parting Palm; ridge: Burning Cinder Fist). |
| WU-130 | world-ui | Banner when a technique levels up. |
| GUIDE-020 | systems | `Guidance.practice_hint`, `Techniques.practice_target`, a "Learn a fighting style" first goal, a practise nudge in loss advice. |
| QA-063 | qa | first_win_day/first_style_day in the first-hour sim: median first win day 14 (the headman's boar), curious first style day 39. |
| WU-124 | world-ui | `Banner.set_held`: banners queue while the combat report, respawn, tribulation or death screen is open. |
| WU-120 | world-ui | `Merchant.shows_manual_mark`: scroll mark over the merchant selling your first fighting style. |
| REF-001 | systems | `SectFactions.start_call` owns the sect-call flags; a call mission on cooldown posts nothing. |
| GUIDE-019b | systems | `first_combat_manual` skips lifespan-burning arts; body-art wording in the hint and loss advice. |
| MENTOR-003 | systems | Pointer refusals name the first fighting style, chats/gifts and a known like. |
| C-075 | content | Five rumors hint at the upcoming secret realms and inheritances (cannot hide yet: RUMOR-003). |
| QA-044 | qa | Pointers/spars add ~1 technique level and 2 wins by month 12, nothing by month 6 (MENTOR-004). |
| WU-123 | world-ui | Focus audit of gossip, friend's-price shop, notice banner, People request: no fixes needed. |
| C-070 | content | Help pages: gossip, friend's price, festival activities, qi-rich regions, first fighting style, secret-realm word, letters. |
| LETTER-006 | systems | Family letter kinds take `favor`; spouse and child letters give +2, capped. |
| QA-062 | qa | Curious sim buys and practises the first combat manual: pointers 0 -> 169 successful months, deaths 23 -> 22. |
| WU-119 | world-ui | Techniques screen shows the first-fighting-style hint while no combat technique is known. |
| C-074 | content | Hut of the Reed Hermit: Qi Refining inheritance in Withered Bone Marsh, year 3 (Drowned Reed Step). |
| LOG-001 | systems | A mission fight posts one "Sect mission: X. You face ..." line. |
| WU-116 | world-ui | First-hour screenshot pass (`--first-hour`), nothing clipped at 1280x800/720. |
| FEST-005 | systems | `festival_activity_here(stock_tags)`: festival activity only at fitting stalls. |
| GUIDE-019 | systems | `Guidance.first_combat_manual/first_combat_hint`; loss advice says when no fighting style is known. |
| WU-118 | world-ui | Shop rows say (fighting style)/(known); compare text names the technique; first manual in accent. |
| WU-117 | world-ui | No gossip window when hear_rumors refuses. |
| C-076 | content | Bounty pay: sword madman 220 -> 100, drunk bully 30 -> 20. |
| C-072 | content | Elder Mo's 'fighting' node points to Iron Fist at the Wandering Merchant and Stone Skin at the Azure Cloud shop. |
| QA-061 | qa | Bounty income sim for the drunk bully and Core sword madman: both pay well over gathering. |
| GIFT-002 | systems | Taste-hint favor in data/family.json, taste flags compared as ints, chat-hint test. |
| FEST-004 | systems | Festival goods only at merchants whose stock_tags meet the event's `stall_tags` (`WorldEvents.sold_by`). |
| QA-059 | qa | Log-noise sim: ~25 lines/month, no template over 4/month, no topic over 60/month. |
| WU-102 | world-ui | Shop header and map show a friend's price and days left. |
| WU-109 | world-ui | Map info and HUD region line name the active qi_flags reasons. |
| RUMOR-002 | systems | Shrug only without gossip, duplicate rumor ids reported, journal festival line says ask a merchant. |
| EFF-001 | systems | `Effects.validate`, set_flag/clear_flag lists, test walks every data effect block. |
| WU-111 | world-ui | Read-only Gossip window for merchant rumors; `hear_rumors` returns its lines. |
| WU-115 | world-ui | People list: "(asked for X, N days left)". |
| QA-060 | qa | pointer_reasons sim; gift policy fix; pointers blocked by favor 20 and no technique known. |
| WU-112 | world-ui | Screenshot pass; shop title wraps. |
| SECRET-003 | systems | `notice_days` and `SecretRealms.notice_news`: word a month before a realm opens. |
| C-069 | content | Peach Blossom Grotto opens in year 2; Mound of the Rusted Sword inheritance (year 2, Metal Edge Sword Art). |
| LETTER-005 | systems | Family living in the player's region do not write. |
| QI-002 | systems | qi_flags passed to best_qi_in_region, NPC and child cultivation. |
| WU-114 | world-ui | Notice banner + chime and "(opens in N days)" on the map. |
| C-068 | content | Planting the guardian's seed sets planted_guardian_seed (+10% Azure Peak qi). |
| MENTOR-002 | systems | Pointers min_favor 20 -> 10; "no technique" reason says find a manual. C-071 closed with it. |
| WU-100 | world-ui | Merchant menu "Float a lantern (festival)" while a festival activity runs here. |
| WU-108 | world-ui | Gift list marks the item from a told taste hint. |
| QI-001 | systems | Region `qi_flags`: deeds (the planted guardian seed) raise a region's qi density; meditation, HUD and map use it. |
| C-061 | content | Festival goods for Qingming and Mid-Autumn (Ancestor Incense toned down by the reviewer). |
| C-067 | content | Twelve rumors in data/rumors.json, every region, three realm-gated. |
| WU-106 | world-ui | "(likes N known)" on the sheet's People list (`Family.known_tastes`). |
| WU-107 | world-ui | Mission board's lost-fight line fades with the cooldown. |
| RUMOR-001 | systems | data/rumors.json and `Rumors.lines`: merchant gossip from data, gated by region, realm and flags. |
| QA-058 | qa | Save checks for letter requests and friend's prices. |
| WU-103 | world-ui | Focus audit: bounty board, letter answer, festival, gift tastes, people list. |
| C-066 | content | Four more letter kinds that ask for something. |
| LETTER-003b | systems | Request expiry under the family topic; letters answered only in the asker's region. |
| LETTER-002 | systems | Spouses and children away (and parents) write home (`from: family`). |
| SHOP-001 | systems | A merchant friend's letter gives a price cut in their region for a while (`shop_deals`). |
| QA-048 | qa | Curious sim tries crafting, work, gifts, spars, lectures, secret realms, travel; pointers never fire, months 13-36 bring nothing new. |
| WU-110 | world-ui | World map "Letter:" mark where an asker lives. |
| C-064 | content | Second Qingshi bounty; sword madman and rhino bounties gated higher. |
| FEST-003 | systems | Festival `activity` anyone can join once per festival (Lantern Festival), with an attribute bonus. |
| WU-099 | world-ui | NPC menu "Give <item> (they asked in a letter)", with the reason when you lack it. |
| C-059 | content | Yin King Gate Token: the Drowned Yin Palace needs it (marsh ferryman encounter or an auction lot). Rumor part moved to RUMOR-001/C-067. |
| QA-056 | qa | Save round-trip and fixture checks for renown, bounties, tastes, letters and festivals. |
| WU-101 | world-ui | "Look" names the gift tastes you have learned and the told hint. |
| NEWS-003 | systems | Named NPCs with dialogue files greet the renowned (shared 30-day flag with chat). |
| LETTER-003 | systems | Letter requests (`letters.kinds[].request`, `CharacterData.letter_requests`), answered in person, journal lines, expiry. |
| WU-105 | world-ui | "People you know" on the character sheet (top 6 by favor, family and dead excluded). |
| WU-104 | world-ui | The combat report opens with "Rated: ... before the fight." (not for spars). |
| C-060 | content | Misty Forest's second deep path: the old valley guardian and its seed (plant or swallow). |
| DANGER-001 | systems | "Risky" rating (50-70%) between Even and Dangerous, amber, help page and mission board text. |
| C-058 | content | Gift tastes (likes/dislikes) for every named NPC. |
| WU-095 | world-ui | "Lives N" on the HUD, warning at 1, "Final life" at 0. |
| QA-053b | qa | Bounty-hunter economy sim (Misty Forest bounty sized right) and refreshed combat/economy baselines. |
| WU-092 | world-ui | Bounty board hunts say "(here)" or "(N days away)". |
| NEWS-002 | systems | Renowned players are greeted when chatting (regions.json `renown.greetings`, once per NPC per 30 days, never family). |
| YEAR-003 | systems | Year review line for hidden places found, bounties claimed and regions mastered. |
| C-053 | content | Eight more letter kinds (rival, lecture elder, pill request, merchant, wedding, mourning, Dao hint, road tea). |
| FEST-002 | systems | Festival `shop_items` sold by the region's merchants (Moon Cake, Paper Lantern), marked "(festival)". |
| C-051 | content | Eight road encounters across the realms (fights 63-83% at entry). |
| QA-055 | qa | Rated odds match 500 real fights; the Mist Wolf deaths were genuine 30-43% losses. `EventBus.combat_started`. |
| WU-089 | world-ui | Gift list marks liked/disliked items and sorts liked first. |
| WU-097 | world-ui | Festival awnings beside merchants while a festival runs. |
| WU-096 | world-ui | Respawn screen names the pre-fight odds of the fatal fight and the recharge price. |
| RENOWN-003 | systems | Renown tiers raise bounty pay ("+N% for your name"). |
| WU-094 | world-ui | "A request for the renowned" window title and message prefix. |
| WU-093 | world-ui | Screenshot pass over journal, sheet, map, bounty board, shop, mission board; nothing to fix. |
| GIFT-001 | systems | npcs.json likes/dislikes: liked gifts worth more, disliked cost favor; taste flags and a chat hint. |
| BOUNTY-002 | systems | Boards list local, then neighbouring, then other hunts. |
| WU-088 | world-ui | Mission board says "You lost this fight N days ago." |
| WU-091 | world-ui | HUD status panel drops low-priority lines to clear the log; layout test at 100% and 115%. |
| QA-054 | qa | Curious sim avoids lost and Dangerous missions and recharges the artifact: early-ending seeds 10 -> 0, deaths 40 -> 20. |
| MISS-001 | systems | A lost mission fight cools the mission down 7 days (`loss_cooldown_days`), recorded in `mission_losses`, and says so. |
| RENOWN-002 | systems | Encounters may carry `min_renown`; two renowned requests (land dispute, wolf den). |
| GUIDE-018 | systems | Load recap names the hunt, the newest letter and the best renown title. |
| MAT-001 | systems | `Items.material_value` memoised per item. |
| WU-086 | world-ui | Warnings.final_death_warning on fights that could end the life; lives line says death is final at 0. |
| WU-081 | world-ui | Journal Letters section and a letter banner. |
| WU-084 | world-ui | Renown on the sheet, map, shop header, and a tier banner. |
| WU-090 | world-ui | Map says "Mastered"; region_mastered banner. |
| C-046 | content | A discovery in every region (Founder's Well, Buried Stall, Sword Scar, Lantern Cairn, Fallen Beast King). |
| C-052 | content | 11 bounties, every region posts at least one. |
| C-055 | content | Help pages: region familiarity, herb seasons, bounties, festivals. |
| C-050 | content | Data test: every discovery has a rumor that does not name it. |
| EXPL-003 | systems | `Exploration.mastered`: a fully known region is mastered (flag, message, Master of Many Lands milestone). |
| QA-052 | qa | Curious-sim death log: all 40 deaths in 10 seeds are the Mist Wolf cull mission, retried at 18-35% odds. |
| WU-083 | world-ui | Crafting screen lists ready recipes first with "(ready)". |
| WU-080 | world-ui | Arrival card waits for a road encounter; travel options say whether roads are quiet or busy. |
| TRAV-007 | systems | regions.json `travel_speed`: flying sword / riding the wind shortens journeys from Foundation. |
| GUIDE-017 | systems | `Guidance.craftable_now` / `workshop_place`: journal and HUD name a recipe you can craft now. |
| WU-074 | world-ui | World map: explored days, seen N of M happenings, when deeper paths open. |
| WU-082 | world-ui | Hunt line on the HUD, quarry note on Explore, "Bounty claimed" banner. |
| C-057 | content | Sunken Sword Tomb needs a map fragment (dying explorer encounter, auction lot). |
| NEWS-001 | systems | Major breakthroughs raise favor of known NPCs and own-sect reputation (family.json `breakthrough_news`). |
| QA-053 | qa | Part 1: `SaveManager.autosave_enabled`, sims never write autosaves (parts 2-3 still open as QA-053b). |
| WU-087 | world-ui | NPC labels lift apart, realm suffix only up close, prompt backdrop, inventory/fight log shrink to content. |
| TRAV-006 | systems | regions.json `road` block; `Exploration.road_encounter`; caravan fire and overturned cart. |
| RENOWN-001 | systems | Local renown per region: titles, buy discount, journal line, milestone. |
| C-047 | content | Qingming and Mid-Autumn festivals, festival_spring/autumn/winter encounters. |
| LETTER-001 | systems | Monthly letters from the best-liked NPC (gift, news, visit invitation); `CharacterData.letters`. |
| C-048 | content | A deeper path for every region (15-30 explore days). |
| QA-032 | qa | Rank-0/1 hunts and sect calls at min_stage 1: typical player wins 60-95% (test). |
| WU-077 | world-ui | tests/sim/screenshot_first_hour.gd: first-hour screens at 1280x800; nothing needed fixing. |
| WU-078 | world-ui | Explore options show days explored and when a deeper path opens; "Hidden path: <name>" window title. |
| WU-076 | world-ui | `bounty_board` place in Qingshi Village and Fallen Star Market: Hunt options with danger text, Abandon. |
| WU-072 | world-ui | Festival banner and chime, "Festival: <name>" on the HUD and map, "(festival: favor x2)" on Chat/Give gift. |
| BOUNTY-001 | systems | data/bounties.json (3), `Bounties`, take/abandon, the quarry's trail while exploring, Bounty Hunter milestone. |
| QA-051 | qa | Every recipe scroll has a known source (test); the bog lily scroll was already sold. |
| GUIDE-016 | systems | `open_deep_paths`/`deep_path_for`: an opened deeper path is announced and found on the next explore. |
| WU-079 | world-ui | Focus audit: encounter/discovery window, Controls page, log topic filter, sheet with a companion. |
| MS-005 | systems | `discoveries` life stat and the Seeker of Hidden Places milestone. |
| C-045 | content | Grade 5-6 weapons and armor with recipes and manuals from late foes or the smithy. |
| QA-049 | qa | tools/balance.sh economy 8 -> 2 min, `--section`, per-section timing (sims still write saves: QA-053). |
| EXPL-002 | systems | `Exploration.region_progress`, journal "seen N of M happenings", Wanderer of Many Roads milestone. |
| GUIDE-015 | systems | Region `discovery_rumor`; journal "Rumor:" line and merchant gossip until discovered. |
| WE-002 | systems | Festivals: world events with fixed `months`, `festival`, `favor_mult`; Lantern Festival in Qingshi. |
| WU-061 | world-ui | World map dims unvisited regions ("Unexplored"); travel says "(never visited)". |
| C-018 | content | Soul Formation people on Myriad Peaks Ridge (Xuan Moying, Lan Zhiyuan, Wen Qingxu) with errands. |
| EXPL-001 | systems | `explore_days`, encounter `min_explores`, `Exploration.familiarity/next_deep_path`; Misty Forest hidden valley. |
| C-049 | content | Myriad Peaks Ridge spring/winter herbs, autumn bog lily + Bog Lily Qi Pill, an autumn ridge fortune. |
| WU-075 | world-ui | Inventory "Richest in <Season> at <Place>" lines (`Exploration.seasonal_sources`). |
| QA-050 | qa | Discoveries survive save/load, old fixtures get the shrine once, realm-gated discoveries wait. |
| ENC-003 | systems | Met non-fight encounters fade (`encounter_counts`, `repeatable`); fight share unchanged. |
| WU-073 | world-ui | World map "Something here waits to be found" mark (gate-aware after the review). |
| WU-070 | world-ui | "Discovery: <name>" window title, chime and log prefix. |
| QA-046 | qa | Balance baseline refreshed; drift explained, no surprises (balance.sh ~9 min). |
| WU-068 | world-ui | ChoiceMenu refits on window resize and UI scale changes. |
| NS-007 | content | Soul Formation inheritance trials fight Soul Formation foes (entry 10-21%, peak 76-92%). |
| SEASON-003 | systems | `seasonal_gathers`, `seasons_gathered` stat, Herbalist of Four Seasons milestone. |
| TRAV-004 | systems | Sect `home_region` (validated), `Sects.home_region`; backfill visits only the home region. |
| TRAV-005 | systems | Region `discovery` / encounter `discovery_only`; Misty Forest hollow shrine on the first explore. |
| QA-047 | qa | First-visit lines survive save/load; old fixture backfills visited regions. No bugs found. |
| WU-071 | world-ui | HUD date line "(N days left)" near a season's end; season banner names in-season herbs. |
| SEASON-002 | systems | `Exploration.seasonal_highlights` / `season_news`; season-change line; journal "In season" lines. |
| GUIDE-014 | systems | `Guidance.unexplored_routes`; journal "Unexplored:" lines and a hint from day 10. |
| C-044 | content | Season-only herbs (summer forest, autumn bog, winter Frost Ledge) and two seasonal fortunes. |
| WU-069 | world-ui | Captures of the breakthrough effects and first-visit arrival card; no tuning needed. |
| ITEM-002 | systems | `Items.has_known_source` shares one scan with `sources`; every manual and pill has a source. |
| QA-041 | qa | Three curious years sim (`simulate_curious_years.gd`): median 2 kinds a month from month 7. |
| C-043 | content | First-visit lines for the other five regions; data test that every region has one. |
| WU-067 | world-ui | Gather sites name in-season and out-of-season herbs (`Exploration.seasonal_entries`). |
| REALM-002 | systems | Secret realm `entry_item` / `consume_entry_item`; journal "(needs <item>)". |
| WU-064 | world-ui | Arrival card says "First visit" and holds longer. |
| GUIDE-012 | systems | Pointers and spars in hints, the untried list and journal Opportunities. |
| WU-060 | world-ui | Season tint check: 6 regions x 4 seasons captured, no change needed. |
| RV-014 | systems | Friendly spars burn no talismans and drain no lifespan; pointers "share" only with a better teacher. |
| C-042 | content | Fight the corpse refiner's puppets in the marsh captive encounter (69% at entry). |
| C-038 | content | Bai Qingwu (Azure Peak) and Shen Wuya (Fallen Star Market) with errands. |
| WU-066 | world-ui | Spar report titled "Friendly spar", no loss advice or spoils. |
| GUIDE-013 | systems | Lecture in journal and hints, `lectures_attended`, Attentive Disciple milestone. |
| WU-065 | world-ui | Deck pass on the newest menus; ChoiceMenu button list scrolls. |
| QA-039 | qa | First Foundation year sim and guard (107/120 runs spend no life). |
| SEASON-001 | systems | Seasonal gather entries and encounters (`seasons`), season-aware exploration. |
| NS-006 | content | Soul Formation pack: 6 enemies, 10 encounters. |
| TRAV-002 | systems | `first_visit` region text, `last_arrival_first_visit`; Misty Forest written. |
| WU-063 | world-ui | Breakthrough effect: gold ring and rays, or a red ring and a stumble. |
| TRAV-003 | systems | `Exploration.backfill_visited` for saves without visited regions. |
| QA-040 | qa | Pointers and spar audit: cooldowns across save/load, dead NPCs, favor caps, no stones/injury on a spar loss. | |
| WU-059 | world-ui | NPC menu: "Ask <name> for pointers" and "Spar with <name>", refusals as disabled reasons. | |
| TRAV-001 | systems | `visited_regions`, `Exploration.visit/visited`, regions_visited stat, Far Traveller milestone. | |
| C-037 | content | Five Foundation choice encounters (righteous / demonic / walk away). | |
| C-041 | content | Help pages for the lecture, seasons, stage-gated ranks and "New" notices. | |
| QA-043 | qa | Veteran in the combat sim only uses obtainable technique manuals; ratings unchanged. | |
| WU-062 | world-ui | Season-change banner and chime. | |
| SPAR-001 | systems | Friendly spars (no stones, no injury, technique practice, favor on a win). | |
| MENTOR-001 | systems | Pointers from a senior NPC (`data/family.json` mentorship, `npc_action_days`). | |
| C-040 | content | Azure Cloud Elder and Pavilion Senior Steward ranks need Middle Stage; trials 65-68% at the gate. | |
| RV-013 | systems | Year reviews name the year that ended; bottleneck lecture line; `Scenery.AMBIENT_KINDS`. | |
| WU-054 | world-ui | "sells for N each" on stacked spoils; shop quantity hint refreshes. | |
| WU-045 | world-ui | Inventory says which merchants buy loot and what it is used in. | |
| C-039 | content | Three Foundation stage-0 foes in the starter regions (69-72% at entry). | |
| WU-044 | world-ui | The current goal on the HUD. | |
| QA-021 | qa | `realm_training` for realms 5-9; veteran one realm up < 10% through Soul Formation. |
| QA-029 | qa | Curious-player first-hour sim (`first_hour.gd` curious policy, baseline section). |
| SECT-004 | systems | Sect ranks can need a stage (`min_stage`, validated); no rank uses it yet. |
| SECT-005 | systems | The elder's monthly lecture at the sect hall (qi, Dao insight chance). |
| WU-056 | world-ui | Seasons you can see (`Calendar.season_of` / `season_tint`). |
| C-031 | content | 17 Foundation/Core exploration fights gated by stage; baseline refreshed. |
| QA-038 | qa | Shop fuzz: every merchant, tab, category and Sell all; no bugs found. |
| RV-012 | systems | `Sects.needs_trial` / `rank_requirement_reason`; no string matching in goals. |
| GUIDE-011 | systems | "New" notices for what a breakthrough or rank opens (roads, secret realms, clan, promotion). |
| WU-057 | world-ui | Ambient particles by region and season (`map.ambient`, Settings toggle). |
| WU-058 | world-ui | NPCs idle-bob and wander a little. |
| KARMA-001 | systems | Hostile-act sentences from data/karma.json. |
| C-035 | content | Sect-region choice encounters for Qi Refining newcomers. |
| C-020 | content | Help pages for beasts, tempering, Dao, artifact powers, clans and adoption. |
| GUIDE-010 | systems | "New roads open" notice when a gated travel route opens. |
| RV-010 | systems | Old saves seed feature notices silently; the artifact notice names no key. |
| RV-011 | systems | "Sell all loot" keeps readied combat talismans. |
| MSG-003 | systems | "Your path has shifted" after any alignment change (checked on player_changed). |
| GOAL-004 | systems | Profession goal in the journal Goals section (Doctors: treat patients, reviewer fix). |
| CMB-004 | systems | Combat trace steps with each opener line. |
| YEAR-002 | systems | A seclusion across two new years reviews both ("Years A-N"; `year_start_year`). |
| WU-046 | world-ui | Hit sounds by blow weight. |
| WU-047 | world-ui | Combat report line colors. |
| WU-048 | world-ui | Main menu "Continue: <name>, <realm>, age N". |
| WU-049 | world-ui | "Sell all loot" previews what it sells. |
| WU-050 | world-ui | Shop quantity-step keys through InputConfig. |
| WU-053 | world-ui | Spoils line says what each item sells for. |
| C-024 | content | Fair Foundation rank trials, tournament ring and vengeful brother. |
| C-025 | content | Recipes for the unused beast materials; baseline refreshed. |
| C-028 | content | Help pages for fights, selling loot and journal goals. |
| C-029 | content | Quiet exploring days have texture (regions.json `quiet_lines`). |
| C-030 | content | Milestones for stones earned, qi gathered and encounters. |
| QA-037 | qa | Combat text audit test (every enemy, talisman and ally lines); no bugs found. |
| CMB-003 | systems | Blows described by weight (glancing / solid / crushing); finishing lines by outcome. |
| CMB-002 | systems | Attack techniques named in combat log lines; per-line `trace` of [player_hp, enemy_hp]. |
| WU-039 | world-ui | Shop category tabs. |
| QA-033 | qa | Fuzz profiles: open secret realm window, pending sect promotion trial; nothing found. |
| WU-040 | world-ui | "Sell all loot" in the shop (`Items.bulk_sell_ids`, `GameState.sell_all`). |
| GUIDE-008 | systems | `Guidance.unlock_notices` (body tempering, Dao, artifact functions, rival), posted once. |
| C-023 | content | 8 beast materials dropped by 10 beasts, 4 buyers, 3 recipes; income per kill level. |
| WU-043 | world-ui | Spoils line in the combat report. |
| WU-041 | world-ui | HUD "~N days to the next layer here". |
| GOAL-002 | systems | Journal breakthrough odds, "To raise them" and "Prepare" pill lines. |
| REL-011 | qa | tools/steam/ vdf templates, tools/steam_upload.sh, docs/RELEASE.md. |
| C-022 | content | Qi Refining sect rank trials 45-52% at entry. |
| QA-036 | qa | Household hint honesty; `Training.has_options` fixes the rootless-child lie. |
| GUIDE-009 | systems | Sell hint naming the best merchant and the stones it would pay. |
| WU-036 | world-ui | Combat playback: hp bars, line-by-line reveal, Skip, "Animate fights" setting. |
| WU-042 | world-ui | "New" banner for feature notices (`EventBus.feature_unlocked`). |
| MSG-002 | systems | Reputation notes name the tier; devoured qi counts as qi gathered. |
| GOAL-003 | systems | `Guidance.goals`: Goals journal section after the first goals. |
| QA-020 | qa | Focus audit and Deck layout cover the screens added since QA-013; no fixes needed. |
| FH-030 | systems | Honest newcomer hints (sect hint for Mortals, Elder Mo's free breathing lesson); First goals journal section. |
| CULT-001 | systems | `Cultivation.days_to_next_stage` / `progress_text`; meditation lines end with qi progress. |
| MSG-001 | systems | Grudge words, one-sentence hostile acts, favor thresholds, alignment tier names, contribution left. |
| STAT-002 | systems | `stones_earned` / `qi_gathered` life stats; year summary and epilogue lines. |
| WU-032 | world-ui | Confirms for sect join/leave, artifact feeds and risky item use/equip (`Items.use_warning`, `Equipment.equip_warning`). |
| WU-033 | world-ui | `Items.describe_effects` in core, covering every effect key. |
| WU-034 | world-ui | "Meditate until the next layer" at meditation spots and abodes. |
| WU-035 | world-ui | Inventory category tabs (`Items.category`). |
| WU-037 | world-ui | Help on F1 / H (keyboard only). |
| WU-038 | world-ui | Shop quantity Max and steps of 10. |
| ECON-001b | content | Sect stipends cut ~60%; long newcomer item errands; sim prints income per mission. |
| C-019 | content | Qingshi fixes: Elder Mo's directions, fewer empty days, no mortal bandit fight, merchant `buy_tags`. |
| C-021 | content | Weaker guardians for the first secret realm floors and trials (all >= 42% at entry). |
| C-016 | content | Beatable Core forced fights (Blood Lotus trial 49%, new star_vault_warden). |
| QA-034 | qa | Hint honesty audit test; no lies found. |
| RV-009 | content | Gather rolls find something >= 54% again; income cut through rarer valuable finds and single-unit yields. |
| QA-028 | qa | Journal coverage with a busy sect disciple; no bugs found. |
| WU-029 | world-ui | Meditation/abode menu descriptions (preview, breakthrough odds, pill hint). |
| WU-028 | world-ui | HUD panels hide behind modals; character sheet button row. |
| WU-030 | world-ui | Explore outlook descriptions; current region foes on the world map. |
| WU-031 | world-ui | Yearly recap banner card and Settings toggle. |
| QA-030 | qa | Interactable fuzz pass with a mid-game family head; placeholder check on all passes. |
| GUIDE-007 | systems | "Try something new" hint (explore, craft a known recipe, open secret realm). |
| YEAR-001 | systems | `LifeStats.year_summary`, year snapshot on CharacterData, `EventBus.year_reviewed`. |
| WU-027 | world-ui | ChoiceMenu description/reason line; reasons moved out of labels. |
| WU-024 | world-ui | Loss advice in the combat report; help page line. |
| C-017 | content | Seven first-hour village/forest choice encounters. |
| EXP-001 | systems | `Exploration.outlook`, `Guidance.outlook_text`, `GameState.explore_outlook`. |
| MED-001 | systems | `Cultivation.preview`, `Guidance.meditation_preview`, `GameState.meditation_preview`. |
| BT-001 | systems | `Cultivation.chance_breakdown`, `Guidance.chance_text` / `pill_source_hint`, tip after a failed breakthrough. |
| CMB-001 | systems | `Combat.loss_advice` posted after a lost fight. |
| QA-031 | qa | 50-year save round-trip soak sim; world events and the eligible-NPC pool are stable across save/load. |
| WU-021 | world-ui | tests/sim/screenshot_screens.gd (21 screens); opaque modal panels. |
| C-015 | content | Fair forced fights where they appear (rogue/stone-ape missions, enforcer, blood merchant vault). |
| WU-026 | world-ui | UI Scale fit test at 115%; shop names clipped. |
| GUIDE-005 | systems | Outgrown cultivation method warning (hint + journal). |
| MS-004 | systems | `LifeStats.backfill` for veterans' secret realm / inheritance milestones. |
| GUIDE-004 | systems | Journal Household section; joinable events in other regions. |
| WU-025 | world-ui | Recap lines on the arrival card after a load. |
| WU-023 | world-ui | NPC name labels keep clear of places. |
| NS-002b | content | Flawless Soul Infant / Spirit Severing pills; Soul Formation recipe in the Chaos Alchemist reward. |
| NS-004 | content | Patriarch Lin, Old Monster Gui and Ye Zhuoran with favor rewards and errands. |
| WU-022 | world-ui | ChoiceMenu description line shows disabled options' reasons; disabled options focusable. |
| RECAP-001 | systems | `Guidance.recap` posted on load. |
| GUIDE-006 | systems | Hint toward a reachable meditation spot >= 1.5x better. |
| RV-006 | qa | Tournament/newcomer tests that can fail; tournament bouts scale by round; economy sim skips unavailable missions. |
| RV-005b | systems | `CharacterData.breakthrough_pill`: a herb's bonus no longer blocks the realm pill. |
| SF-002 | systems | `SectFactions.expire_calls`; "calls on its disciples again" for cooldowns. |
| WU-018 | world-ui | `Commissions.short_label`; shortfall moved to the option's reason. |
| WU-019 | world-ui | The sect's call first on the mission board with days left (`SectFactions.call_days_left`). |
| QA-027 | qa | Combat sim rates secret realm, inheritance, world event and sect trial fights; every enemy appears. |
| WU-020 | world-ui | Family screen on F / right trigger. |
| WU-017 | world-ui | Places moved out from behind the HUD panels in all six regions. |
| ENC-002 | systems | Encounter `min_stage`; the combat sim rates fights at their real gate. |
| MS-003 | systems | Four milestones for skipped features; `flag_count` check type; new LifeStats keys. |
| C-013 | content | Six help pages (commissions, favors, world events, sect's call, journal, appraisal). |
| GUIDE-003 | systems | Journal Opportunities and Errands; `errands` list in data/npcs.json. |
| PROF-002 | systems | Commission delivery hint and 7-day lapse warning. |
| C-014 | content | Qi Refining cliff encounters gated by `min_stage` (each >= 40% at its gate). |
| WU-015 | world-ui | Journal on the left trigger; LT/RT on the pad key bar. |
| WU-016 | world-ui | Character sheet Adventures section. |
| REL-005 | qa | Windows/Linux export presets and tools/export.sh. |
| QA-007f | content | Superseded by C-015 (Foundation/Core encounters are no longer 100% on entry since QA-007g/ENC-002). |
| QA-007g | content | Purge-the-demonic-cultivator mission gated at Foundation stage 1; named foes re-checked on the curve. |
| ECON-001 | content | Gathering income cut so profession work is within 0.5-1.6x of gathering (miss rates fixed by RV-009). |
| WU-013 | world-ui | Deliver entries for commissions in the workshop menu; help line. |
| QA-026 | qa | Milestone emit-once, bounded progress and clean journal text tests. |
| WU-010 | world-ui | Music crossfade on mood change. |
| NS-005 | content | Three late methods (to Mahayana / Tribulation Transcendence) from Soul Formation inheritance grounds. |
| C-011 | content | Five favor errands for named NPCs. |
| WU-014 | world-ui | HUD hint count setting (0-3). |
| WE-001 | systems | Tournament / incursion life stats and two milestones. |
| WU-011 | world-ui | World map marks joinable events in the current region. |
| QA-024 | qa | tools/balance.sh and docs/balance_baseline.txt. |
| ART-008 | systems | Appraisal shows win odds on danger labels. |
| WU-012 | world-ui | Rival line on the character sheet. |
| QA-025 | qa | Combat sim "on appearance" column; forced Nascent Soul fights >= 15% for the veteran. |
| RV-004 | world-ui | Journal tone colors, peak-realm line, pill/sect lines, duty dedupe. |
| LW-002c | systems | Sect's call lapses after 30 days; juniors told it's for seniors. |
| PROF-001 | systems | Crafting commissions (core, journal section, saved). |
| RV-005 | systems | Breakthrough pills tied to their realm, one per attempt. |
| C-012 | content | Workshops in three more regions; beast tide defence fight. |
| RV-007 | content | NS-003 text mismatches fixed; thunder_patriarch_puppet enemy. |
| RV-001 | systems | Save data-loss edges: newer saves kept, copied backups, presence cleared. |
| RV-008 | planner | Hourly cleanup-claims workflow added; cleanup script only deletes stale claim branches; `--force-rebase` documented. |
| RV-003 | world-ui | Credits scroll with the gamepad and list third-party license notices. |
| RV-002 | world-ui | Banner queue: milestone banners no longer hide "Breakthrough!". |
| QA-022 | qa | First-hour sim prints fights won/lost/fled; tighter log-volume and first-year-losses guards. |
| MS-002 | systems | Milestone progress ("Battle-Hardened (4/25)") on the sheet and in the journal. |
| LW-002b | systems | Righteous and demonic sects clash monthly; the player's sect posts a call mission. |
| REL-008 | world-ui | Procedural ambient music per mood on a Music bus. |
| ECON-002 | content | Sect item missions pay at least 1.2x their hand-in items (14 missions raised, guard test). |
| WU-005 | world-ui | HUD "(you can enter)" for joinable world events; rival danger on explore-site event entries. |
| WU-008 | world-ui | Title screen painted backdrop (ink-wash ridges, mist, moon). |
| REL-010 | systems | Autosave on suspend / focus loss, rate-limited. |
| EPI-001 | systems | `LifeStats.epilogue` lines for the final-death screen. |
| QA-023 | qa | Saves from a newer build refused; bad-file robustness tests. |
| WU-006 | world-ui | Milestones section on the character sheet and a milestone banner. |
| SECT-003 | systems | Sect duty reminders in the last 7 days of the month. |
| GUIDE-001 | systems | `Guidance.journal` sectioned "what can I do now?" entries. |
| WU-009 | world-ui | No arrival card while the respawn screen is up. |
| NS-003 | content | Myriad Peaks Ridge, a sixth region for Core Formation+. |
| FH-026 | content | Rank-1 rogue and stone ape missions gated to Foundation Establishment. |
| WU-004 | world-ui | Life record and epilogue on the final-death screen. |
| WU-007 | world-ui | Journal screen (J / pause menu). |
| QA-006b | qa | Economy sim with crafting, gathering, missions, gear and clinics; Core Forming Pill affordable at the Foundation peak in ~2/3 of lives. |
| FH-024 | content | Newcomer-safe sect missions: rank-0 Mist Wolf and rogue missions gated to Even/Weak, with a guard test. |
| FH-025 | systems | Explore for a week: `explore_many` stops when something happens; quiet days summed in one line. |
| WU-001 | world-ui | Save feedback toast (Saved / Autosaved). |
| STAT-001 | systems | Life record (`LifeStats` on CharacterData) on the character sheet. |
| WU-002 | world-ui | Sect hall "Balance of power" window and the sect rank line on the sheet. |
| QA-019 | qa | Newcomer path test from Elder Mo to the first mission; no bugs found. |
| REL-007 | systems | Atomic saves with a .bak fallback; damaged slots listed. |
| WU-003 | world-ui | Arrival card with qi density and danger on travel. |
| NS-001 | content | Nascent Soul pack part 1: 8 enemies, 15 encounters. |
| NS-002 | content | Soul Infant and Spirit Severing pills, recipes, herbs and scroll sources. |
| GOAL-001 | systems | Milestones (16 in data/milestones.json), saved and posted. |
| REL-009 | systems | Platform autoload: Steam achievements/rich presence stubs wired to milestones. |
| LW-003b | systems | Tournament bouts carry hp from bout to bout. |
| LW-003 | systems | Joinable world events: sect tournament bracket and demonic incursion defence. |
| FH-003 | systems | Deed cooldowns (`cooldown_days`, `once`, CharacterData.deed_days). |
| FH-004b | world-ui | Threat prompt: slip away or fight a sensed Dangerous foe. |
| FH-015 | world-ui | Companion Release button; no "0 rounds" in combat summaries. |
| FH-020 | content | Qingshi economy: Village Herb Slope, Village Herb Seller, a newcomer mission per sect. |
| FH-005 | systems | Far-off world event news dropped from the log (Exploration.is_nearby). |
| FH-006 | systems | Unique generated NPC names. |
| FH-012 | world-ui | Key hints built from InputConfig bindings, keyboard/gamepad aware. |
| FH-013 | world-ui | Character creation shows talent vs average; Reroll focuses Begin. |
| REL-001 | systems | Autosave slot (travel, breakthrough, monthly, window close) with a setting. |
| QA-016 | qa | First-hour guard sim and tests. |
| REL-002 | systems | Final death stays final (fallen slots can't be loaded). |
| FH-014 | world-ui | Crafting screen lists where missing ingredients come from (Items.sources). |
| FH-021 | content | Newcomer fight fixes, damaged_meridians gated, one-time story encounters. |
| FH-022 | content | Ten help pages for the first hours. |
| LW-002 | systems | NPC sects as living factions, part 1 (strength + recruitment). |
| REL-004 | world-ui | Procedural SFX autoload with SFX/Master buses. |
| REL-003 | world-ui | Credits screen with the Godot license. |
| QA-018 | qa | Veteran loadout per realm in the combat sim; late-realm guards. |
| FH-002 | systems | Seclusion and meditation stop at a bottleneck instead of wasting the rest of the span. |
| QA-017 | qa | Exploit audit test for deeds and repeatable choice encounters (known offenders listed until FH-003). |
| FH-011 | world-ui | New games start beside Meditation Rock and the wake text points to Elder Mo. |
| FH-010 | world-ui | Menu clarity: sect join reasons, Court/Propose hidden at low favor, anchor bind/release guards, "to the death" fight labels. |
| FH-004 | systems | Dangerous lethal foes are sensed and offered (pending_threat, threat_sensed, face_threat). |
| FH-001 | systems | Newcomer hints first (Elder Mo, qi pills, chores, techniques, sects); HUD shows two hints. |
| C-005b | content | Withered Bone Marsh follow-ups: three marsh foes with realm-gated encounters, a marsh_captive deed context (free/sell/ransom) and Peddler Hei with dialogue. |

## Finished before 2026-10-07

| id | role | task |
|---|---|---|
| FAM-002i | world-ui | NPC menu entries for befriending (src/world/interactables/npc.gd get_options): "Chat with <name>" (GameState.chat, Family.check_chat reason on the disabled entry; hidden for NPCs with a dialogue file) and "Give a gift" opening an item picker of carried items with Family.gift_value shown (GameState.give_gift, Family.check_gift reasons). Generated NPCs and named NPCs alike. Add a menu test. |
| FAM-002d | world-ui | NPC menu entries (src/world/interactables/npc.gd get_options): "Court <name>" (GameState.court) once favor allows, and "Propose as <rank>" per Family.ranks(player gender) with Family.check_proposal reasons shown on disabled entries. Works for both def NPCs and generated NPCs (FAM-002f). Add a scene/menu test. |
| G-004b | world-ui | Show equipped weapon/armor with Equipment.describe_stats on the character sheet with Unequip buttons (GameState.unequip), and equip stats + an "Equip" label instead of "Use" for equipment in the inventory screen (GameState.equip_item). |
| FAM-003c | world-ui | "Try for a child with <spouse>" entry (GameState.try_for_child, Children.check_conception reason shown when unavailable) next to dual cultivation, and pregnancy (days left) + children by name on the character sheet. |
| G-005d | world-ui | Ready/unready combat talismans (items with a `combat` block) from the inventory screen via GameState.ready_talisman/unready_talisman, show the readied list (max CombatTalismans.MAX_READIED) and the talisman kind/power (CombatTalismans.amount) in item details. Done: "Ready for battle"/"Put away" button with CombatTalismans.check_ready reasons, a readied summary line (n/3) at the top, "(readied)" in the list, kind/power in the details; a help line. |
| G-007b | world-ui | Clinic: new `clinic` place type (interactable in src/world/interactables, registered like workshop) with options "Treat patients (1 month)" (GameState.treat_patients), "Treat your <injury>" per injury (treat_own_injury), "Pay doctor (N stones)" (visit_clinic, Medicine.clinic_cost). Add one clinic place to qingshi_village and fallen_star_market in regions.json. |
| W-004g | content | More choice-encounter chains (W-004e follow-up): multi-step follow-ups (e.g. the avenging kin's sect sends an elder at Foundation Establishment if you kill him; the repaid traveller later vouches for you at his sect), choice encounters for city/village moral moments (the pickpocket caught red-handed: hand over / extort / let go) and the unused `requires.flag` lock (an option only open to someone who knows a secret). Done: vengeful_brother (kin revenge foe, sets slew_vengeful_brother when beaten) -> wounded_traveller_sect_elder at Foundation (new vengeful_sect_elder); wounded_traveller_vouches (+80 Azure Cloud reputation at Foundation); city_pickpocket_caught (guards/extort/let go) -> pickpocket_shares_secret -> city_red_door with a `requires.flag` choice (thieves' market pill). |
| W-004h | content | Alignment-gated encounters (W-004f `min_alignment`/`max_alignment` on encounters): a Blood Lotus recruiter who only approaches demonic-leaning players (max_alignment around -400, offers a join/blood-pill choice), a righteous sect elder who only seeks out virtuous ones (min_alignment 200+), and review which existing hunters (e.g. demonic ambushers) should shun or target one side. Pure data. Done: wild_blood_lotus_recruiter (max_alignment -400: lotus token = +150 Blood Lotus / -50 Azure Cloud reputation, or a Blood Demon Pill), village_righteous_elder (min_alignment 200: breakthrough guidance, a +150 Azure Cloud letter, or a Clear Heart Pill); Blood Lotus executioner/elder spare Evil/Demonic players (min_alignment -599), the righteous sect patrol shuns them (min_alignment -199). Demonic ambushers still prey on everyone. |
| G-008b | world-ui | Mission board in the sect hall: list Sects.available_missions for the player's sect with kind, days, required items (have/need), enemy danger (Combat.danger_label), contribution/rewards and cooldown (Sects.mission_cooldown_left); disabled entries show Sects.check_mission reasons; "Take mission" calls GameState.take_mission. Gamepad-friendly. |
| G-008c | systems | Sect contribution shop: sects.json per-sect `shop` [{item_id, contribution, min_rank}] (technique manuals, pills, recipe scrolls), Sects.shop_items/check_purchase, GameState.buy_with_contribution(item_id); spending contribution never demotes (track spent separately from earned). Plus a sect-hall menu entry listing the shop (small UI, or split to world-ui if large). Done: sects.json `shop` (validated), SectDef.shop, Sects.contribution_balance/shop_items/shop_entry/check_purchase/buy_with_contribution, CharacterData.sect["spent"] (optional, old saves = 0), GameState.buy_with_contribution, "Claim <item>" entries in the sect hall; starter stock for all 3 sects. |
| QA-007e | world-ui | Mission board (G-008b): show Sects.mission_danger(player, data, id) (Weak/Even/Dangerous/Deadly, colored) next to each mission with a fight, since missions are always fought and a Deadly foe is not evaded. min_stage refusals already come through Sects.check_mission. Done: "[Deadly]" etc. after each fight mission in the list, the button text colored by UIStyle.danger_color, and a colored "Danger:" line in the details warning that Dangerous/Deadly mission foes are always fought. |
| G-008e | world-ui | Contribution shop tab on the MissionBoard (src/ui/mission_board.gd): list Sects.shop_items with cost/min rank, disabled entries show Sects.check_purchase reasons, "Buy" calls GameState.buy_with_contribution. Depends on G-008c. |
| G-008d | content | Sect missions and shops content: 6+ missions per sect in data/sect_missions.json fitting each sect's alignment (Azure Cloud righteous patrols, Blood Lotus raids/sacrifices, Myriad Treasure Pavilion trade runs), and each sect's contribution shop stock. Depends on G-008 (schema) and G-008c. | Done: 17 new missions (Azure Cloud now offers 10, Blood Lotus 11, Pavilion 11, incl. the 3 shared ones) from Qi Refining to Core Formation: Azure patrols, fever relief, array upkeep, Jade Python hunt; Blood Lotus press-gangs, blood pool feeding, silencing talebearers, soul offerings; Pavilion herb/sword orders, stolen consignments, star silver escorts, auction consignments. Shops gained rank 2-3 stock (Core Forming Pill at rank 3, sect-flavoured equipment and manuals). |
| G-008f | content | Mission content follow-ups: once QA-007c (`min_stage`) lands, give the rogue_cultivator/stone_ape missions (harvest_rogue_cultivator, silence_a_talebearer, recover_stolen_consignment, subdue_stone_ape, drain_stone_ape_marrow; 1% win at QR entry, 98-100% at peak) a late-Qi-Refining min_stage; once C-002 enemies land, swap in fitting foes (a real righteous disciple for Blood Lotus raids, Foundation/Core beasts for Pavilion escorts) and add 2 Core Formation missions per sect. Also give these missions explicit cross-sect `reputation` rewards like G-009c did for the older ones (e.g. silence_a_talebearer and press_gang_bandits cost Azure Cloud reputation, slay_jade_python earns Pavilion reputation). Done (tuned with the new tests/sim/simulate_stage_rates.gd): rogue_cultivator missions min_stage 6 (~64%), stone_ape missions 7 (~53%); new ambush_azure_patrol (Blood Lotus vs a real Azure Cloud enforcer), escort_beast_cages (Pavilion vs iron_horn_rhino) and 2 Core Formation missions per sect (seal_ghost_king, purge_blood_lotus_elder; tear_bear_kings_heart, milk_poison_toad; escort_roc_feather, supply_dragonblood_gold); cross-sect reputation on 11 older missions. |
| ART-002b | world-ui | Artifact functions UI (can be the first tab of ART-005's artifact screen): ArtifactFunctions.describe lines, "Feed spirit stones (x10/x100)" and feed-an-item picker with ArtifactFunctions.energy_value (GameState.feed_artifact), "Unseal <function>" with check_unlock reasons (GameState.unlock_artifact_function), and a Storage Space panel moving items between inventory and storage (GameState.store_in_artifact/retrieve_from_artifact). Gamepad focus. |
| ART-005 | world-ui | Artifact UI: an artifact screen (functions, locked/unlocked with conditions, energy, anchors list with bind/unbind), a respawn screen on death ("The artifact pulls your soul back...", choose an anchor), and anchor markers in the world. Gamepad friendly. Build incrementally: anchors + respawn screen now, functions once ART-002 lands. |
| G-010b | world-ui | Abode interactable built from regions.json region `abodes` (pos/size/color/display_name; add an `abode` place script or build them in world.gd): "Claim (N stones)" with Abodes.check_claim reason (GameState.claim_abode), and for the owner "Cultivate in seclusion (1 month)" (cultivate_in_seclusion), a storage chest screen moving items in/out (store_in_abode/retrieve_from_abode, Abodes.storage_slots), and "Bind anchor" if its anchor_id is not bound. Show the owned abode on the character sheet. Depends on G-010 (done). |
| ART-005b | world-ui | Artifact screen (HUD modal, new input action with keyboard + gamepad bindings): lives/recharge, bound anchors with "make respawn point"/release (GameState.bind_anchor/unbind_anchor) usable from anywhere, and, once ART-002 lands, functions locked/unlocked with conditions and artifact energy (feed_artifact). Gamepad friendly. Done: the screen (O / RB) already had energy, feeding and unsealing (ART-002b); added a "Lives & anchors" page: lives line on the main page, Recharge (CreationArtifact.check_recharge reasons), and per bound anchor "Make respawn point"/"Release" from anywhere. |
| G-006 | systems | Arrays: Array Master profession recipes that produce array flags/discs; placing an array at your abode (or later clan estate) boosts qi density there (data-driven `array` block in items.json). Depends on G-010. Done: items.json `array` {qi_density_bonus} (validated in Abodes.validate), CharacterData.abode_array (save-compatible), Abodes.array_def/array_bonus/check_place_array/place_array/remove_array (one array per abode; swapping or moving packs the old one back into the inventory), seclusion density x (1 + bonus); GameState.place_abode_array (1 day)/remove_abode_array; Minor Spirit Gathering Array (starter, +20%) and Five-Element Qi Gathering Array (rank 2, +50%, manual at the talisman stall via a new `formation` tag); Array Refining in the workshop crafting screen. |
| G-006b | world-ui | Abode array entries (alongside G-010b's abode options): "Set up <array>" per carried `array` item (GameState.place_abode_array, Abodes.check_place_array reason), "Pack up <array>" (remove_abode_array), and the abode's qi density incl. the array bonus (Abodes.seclusion_density) in the abode description. Depends on G-010b. Done: "Set up the <array> (+N% qi density)[, replacing ...]" per carried array with check_place_array reasons, "Pack up the <array>", and the seclusion entry shows qi density including the array. |
| G-006c | content | More arrays: 2-3 higher-grade gathering arrays (Foundation/Core materials, +80-150%) with manuals as loot or sect shop stock, and array materials (array flags, formation jade) in gather tables or a formation stall. Done: Nine Palaces (+80%, Array Master rank 3, manual 900 at the talisman stall), Heaven-and-Earth Spirit (+120%, rank 4, manual in the Azure Cloud shop at rank 3) and Myriad Star (+150%, rank 5, manual in the Pavilion shop at rank 3) gathering arrays; new materials Formation Flags (formation stall) and Formation Jade (Azure Peak Crystal Vein from Foundation, Pavilion shop). |
| G-007d | world-ui | NPC menu entry "Treat <name>'s <injury>" (GameState.treat_npc, Medicine.check_treat_npc reason on a disabled entry; injury = Medicine.worst_injury) for def and generated NPCs, and show an NPC's injuries in the "Look" description (Injuries.describe-style lines). Depends on G-007c (done). |
| G-009b | world-ui | Show sect reputation (Reputation.describe: tier name + value per sect) on the character sheet, and the reputation price change at faction merchants (merchant `faction`, e.g. "(Honored price)" next to the buy label when Reputation.price_multiplier != 1). Depends on G-009 (done). |
| G-009c | content | Reputation content: mark public moral encounter choices `"witnessed": true` (encounters.json effects), give sect missions explicit `reputation` rewards where fitting (e.g. raids hurt Azure Cloud reputation), and add a Blood Lotus-affiliated merchant (`faction`) in a demonic-leaning place. Depends on G-009 (done). | Done: witnessed on public deeds/encounters (beggar child, thief caught, selling the street child, the bandit raid); explicit cross-sect `reputation` on the Azure escort/purge and Blood Lotus harvest missions; Blood Lotus Apothecary (faction blood_lotus_sect, max_alignment 0) in Fallen Star Market selling the new `blood_art` items (blood pills, their recipe, Blood Shadow Flight), which general stores no longer carry. Reputation on G-008d missions is in G-008e. |
| LIFE-001g | systems | Optional follow-up to LIFE-001f: an alignment hit (data-driven, e.g. items.json equip `alignment_on_first_equip`) the first time an evil artifact is equipped, tracked per item in CharacterData (save-compatible). Done: items.json equip `alignment_on_first_equip` (validated against the alignment range), CharacterData.bound_artifacts (save-compatible, old saves empty), Equipment.first_equip_alignment/is_bound/bind_artifact (charged once per item, even after unequipping), the cost shown by Equipment.describe_stats, and a karma message from GameState.equip_item. The three lifespan-drinking artifacts cost -120/-120/-250 alignment to bind. |
| G-005c | content | Talisman content: a talisman stall (`stock_tags: ["talisman"]`) in the market town, higher-rank talisman recipes taught by scrolls (learn_recipe), talismans as encounter loot, and buff talismans for higher realms. Optionally pills using the new `buff` effect (LIFE-001d). | Done: Vermilion Script Talisman Stall in Fallen Star Market (`stock_tags: ["talisman", "inscription"]`), Gold-Thread Talisman Paper, 7 rank 3-5 talismans taught by manuals (Vajra Diamond, Thunder God, Ghost Shadow buffs; Five Thunder strike and Black Tortoise shield at grade 3; Heaven-Splitting Sword strike at grade 4, loot-only manual; demonic Blood Sacrifice talisman, -5 alignment per use, manual at the Night Market), talisman pouch / thunder altar / sword testament encounters. Buff pills left for later. |
| G-005e | systems | Crafted-goods buyback: merchants pay at most material cost per unit x recipes.json alchemy.crafted_sell_markup (1.3) for recipe outputs, still capped at half price (Items.sell_price/material_value). Rank 0 Golden Bell resale now nets ~2.5 stones/day instead of ~9.5. |
| G-004d | content | Forged gear resale: Azure Guard Robe, Profound Iron spear/lamellar, Star River Sword and Vermilion Dragon-Scale Armor sell back below their material cost even at half price (e.g. star river: 1270 stones of materials, buyback 1100). Raise their prices or trim their ingredients so a smith can at least break even; check with Items.sell_price/material_value (G-005e). Done: prices raised (Azure Guard Robe 800, Profound Iron Spear 750 / Lamellar 900, Star River Sword 2600, Vermilion Dragon-Scale Armor 3200) so half price covers the materials; guarded by test_forged_gear_sells_back_for_at_least_its_materials. |
| F-005c | qa | Extend the balance sim's "sensible cultivator" with real-play help (moving to higher-density spots/regions as realms allow, breakthrough pills bought with profession income, sect density bonus) and re-check late-realm (Void Refinement+) old-age deaths and whether progression is now too fast for heavenly-root characters. |
| G-011 | systems | Sect ranks with real duties: sects.json ranks gain optional `min_realm`, `trial` (an enemy id from enemies.json the disciple must defeat to be promoted) and `stipend` ({spirit_stones, items} paid monthly while you hold the rank). Promotion stops being automatic for ranks with a trial: Sects.check_promotion(c, data) reasons, GameState.attempt_promotion_trial() (real Combat fight, defeat injures but never kills: non-lethal), monthly stipend in GameState's month tick with a log line. Inner disciples and up also have a `monthly_duty` contribution quota; missing it skips the next stipend (no demotion). Document fields in sects.json `_doc`, validate in GameData, tests + GameState integration test. |
| G-011b | world-ui | Sect hall: show your rank, next rank's requirements (contribution, realm, trial enemy with Combat.danger_label), duty progress this month and stipend; "Attempt promotion trial" entry with Sects.check_promotion reasons. Depends on G-011. Done: a "Rank" tab on the mission board (every rank with requirements incl. the trial foe's danger, stipend, monthly duty, your duty progress, "Attempt promotion trial" with Sects.check_promotion reasons) and an "Attempt the trial for <rank>" entry in the sect hall. |
| G-011c | content | Sect rank content: a trial enemy per rank for each of the three sects (Azure Cloud sword trial, Blood Lotus blood-pit duel, Myriad Treasure appraisal-guard), stipends and duty quotas tuned to profession income. Depends on G-011. Done: nine sparring trial foes (Azure Cloud sword examiner / Sword Pavilion warden / Grand Elder's sword shadow; Blood Lotus blood-pit gladiator / champion / ancestor's puppet; Pavilion vault guard / treasure guardian / Golden Abacus guardian), tuned with simulate_stage_rates to ~50-65% at QR 5 / Foundation 2 / Core 2; top-rank stipends gain items. Stipend sizes left as they were (no economy sim change). |
| AUC-001 | systems | Auctions: data/auctions.json (auction house places, every N days, lot tables of rare items with base price and rarity weights, NPC bidder count). Auctions.generate_lots(rng, ...) and a deterministic bidding rule (NPC max bids rolled from rng around the base price; GameState.bid(lot_index, amount) wins if above the NPC max, pays, else the lot goes to an NPC). Current lots stored in GameState world state (save-compatible). Tests. |
| AUC-001b | world-ui | Auction house interactable (new place type, one in Fallen Star Market via regions.json): shows the next auction date or the current lots with rarity, a bid amount selector (gamepad: left/right steps) and the result. Depends on AUC-001. Done: `auction` place type (auction_house.gd, house_id validated) in Fallen Star Market; AuctionScreen HUD modal (EventBus.auction_requested): next auction date when closed, rarity-colored lots with sold state, item details, a left/right bid stepper (5% of the opening bid) and "Place sealed bid" with GameState.check_bid reasons. Place art falls back to a box (VIS-004). |
| QA-015 | qa | Interactable option fuzz test: in a seeded session, for every region in regions.json build the region's interactables, collect get_options() and invoke every enabled option's callable (skip ones that open modal UI); assert no errors, time never goes backwards and the player state stays valid (HP <= max, no negative stones/items). Run it from tools/test.sh. Fix small bugs, file tasks for big ones. Best run after the P0 PRs merge. Done: tests/unit/test_interactable_fuzz.gd (mortal, righteous disciple and demonic Foundation profiles, ~2500 option calls across every region, sub-menus followed, save/load at the end). Found: "the" before NPC names in fight logs, orphan "(spoils)" log lines and "1 rounds", map hints like "(2x qi)" inside sentences; all fixed. |
| UI-007 | world-ui | Shop screen: replace the merchant's long choice-menu list with a HUD modal (src/ui/shop_screen.gd, registered via hud._add_screen, opened from merchant.gd get_options as one "Browse wares" entry). Two tabs, Buy (merchant stock as now: price, `max_price`, `stock_tags`) and Sell (Items.sell_price), item details via Items.describe / Equipment.describe_stats (compare with what you have equipped), a quantity stepper (left/right on gamepad) calling GameState.buy_item/sell_item N times, and the spirit stone total. Keep the old entries reachable from tests or replace their tests. Done: ShopScreen (Buy/Sell tabs, details, equipment comparison, quantity stepper with left/right), merchants open it from one "Browse wares" entry (alignment refusals stay a disabled entry), faction merchants show the reputation price note and charge Reputation.buy_price, restricted tags respected via Items.shop_stock (merchant_sells). |
| UI-008 | world-ui | World map screen (M / gamepad Back): every region placed by regions.json `map_pos` (auto-layout fallback), roads with days (red = realm-gated), current region highlighted; focused region shows qi density, danger, places and roads/realm-gate reasons. Information only. |
| UI-008b | world-ui | World map follow-ups: mark regions with your sect, family home, abode and artifact anchors; show secret realms (W-005) and world events (LW-001) once they land; optionally "Travel here" for direct routes from the current region. Done: WorldMapScreen.region_marks (sect hall for members, abode, living spouses/children, artifact anchors with the respawn point, secret realms with open/close timing, world events with time left), colored dots under each region node with a legend, and the marks listed in the details; region qi density includes world events. "Travel here" left out (travel stays at gates). |
| UI-009 | world-ui | "Next steps" hints: src/core/systems/guidance.gd (Guidance.hints, unit-tested) builds up to 5 hints (lifespan, injuries, pregnancy, qi/breakthrough odds and held pills, low artifact lives, sect joining/rank, profession, technique); shown on the character sheet and as a HUD line toggled by the new `show_hints` setting. |
| UI-009b | world-ui | Extend Guidance.hints as systems land: sect missions available / cooldowns (G-008), courtship candidates and try-for-child (FAM-002/003), tribulation warning (TRIB-001), Dao comprehension (DAO-001), abode seclusion (G-010). One hint per system, still plain strings from system queries. Done: sect missions ready (count), promotion trial open, Heavenly Tribulation (and heart demon) warning on the breakthrough hint, first deepenable Dao insight, abode seclusion (or claim an abode), court someone / try for a child (Guidance.hints takes `people`); the character sheet shows 6 hints. |
| UI-010 | world-ui | *Ready.* Time-skip feedback: meditation, profession work, travel and missions currently jump days silently. Add a short skippable overlay ("Meditating... 30 days", a progress bar over ~0.6s, then a summary of qi gained / stones earned / news count) driven by EventBus signals GameState already emits (add one `time_skipped(days, summary)` signal if needed). Input locked while it shows; any button skips. Respect a "Fast time skips" toggle in settings. |
| UI-010b | world-ui | *Ready.* Time-skip overlay for the remaining long actions: pass a title to GameState._pass_time (with _start_time_skip() before the action) in practice_technique ("Practicing <technique>"), contemplate_dao ("Contemplating the <insight>"), treat_patients ("Treating patients") and cultivate_in_seclusion ("In seclusion" instead of "Meditating"); extend tests/unit/test_time_skip.gd. Mention "Fast time skips" in data/help.json. Done: "Practicing the <technique>", "Contemplating the <insight>", "Treating patients" and "In seclusion" (GameState.cultivate takes a skip_title); help line about Fast time skips. |
| FAM-003b | systems | Adoption: GameState.adopt(npc_id) for an orphaned/unrelated child NPC (or a generated foundling at an orphanage/temple), links parents/children with birth_rank "" (adopted), favor/alignment rules in data/family.json; lets female players and couples without a carrier grow a family. Done: Adoption system (adopt orphans with no living parents up to max_age, foundlings for a donation; adopter appended to parents, birth_rank "", surname taken, alignment + starting favor, max_adopted), GameState.adopt(npc_id) / adopt_foundling(). |
| FAM-003e | world-ui | Adoption UI: an "Orphanage"/temple place (regions.json, e.g. in Qingshi Village) with "Adopt a foundling (N stones)" (GameState.adopt_foundling, Adoption.check_foundling reason when disabled), and an "Adopt <name>" NPC menu entry for orphaned children (Adoption.check_adoption). Depends on FAM-003b. |
| FAM-004 | systems | Training descendants: monthly training assignment for each child/disciple (cultivate, profession, study technique), teaching techniques the player knows, spending pills/stones on them; progress reported in the message log. CharacterData.training (save-compatible), Npcs.simulate honors it. |
| FAM-004b | world-ui | Child training screen (ChildTrainingScreen, opened by "Train children" on the character sheet): per living child, age/realm/roots, current assignment, one "Assign" button per Training.assignments entry (one per profession for apprenticeships) with Training.check_assign reasons on disabled entries, and "Stop training" (GameState.assign_training/clear_training). |
| FAM-004c | world-ui | NPC menu for your own child in the region (src/world/interactables/npc.gd get_options): "Teach <technique>" per technique the player knows (GameState.teach_technique, Training.check_teach reasons on disabled entries) and "Give <item>" per usable carried item (GameState.give_to_child, Training.check_give). Split from FAM-004b. Done: "Teach <child> a technique" and "Give <child> a pill" open in-menu pickers (one entry per known technique / usable carried item, Training.check_teach / check_give reasons) on your own children only. |
| FAM-005 | systems | Found a clan: requirements in data/family.json `clan` (default: Foundation Establishment, spirit stones, a claimed estate place). Player becomes Patriarch/Matriarch; clan has a name (player surname), members (family, spouses, recruited retainers), ranks (Patriarch, Elder, Core, Outer), treasury, reputation. New ClanData (src/core) saved in GameState.to_save_dict. GameState.found_clan / recruit / promote / deposit. |
| FAM-005b | world-ui | Surface clan founding: a "Found the <Surname> Clan" option at an estate/abode place with Clans.check_found reasons, and a first version of the clan screen (members, ranks, treasury, promote/recruit). Depends on FAM-005. Grows into FAM-010. Done: ClanScreen HUD modal on [G] / right shoulder (found with reasons, treasury deposits, members by rank with rank changes, recruit people in the current region). Abode entry → FAM-005d. |
| FAM-005d | world-ui | Once G-010b (abode place) and FAM-005c (clan seat) are on main: add "Found the <Surname> Clan" to the owned abode's menu (opens the ClanScreen or calls GameState.found_clan with Clans.check_found reasons), and show the clan seat in ClanScreen's summary line. Depends on G-010b, FAM-005c. Done: "Found the <Surname> Clan here (cost)" on the owned abode (GameState.found_clan, Clans.check_found reasons; hidden once you lead a clan) and a "Seat:" line in the ClanScreen summary. |
| FAM-006 | systems | Clan estate: buildings in data/clan_buildings.json (ancestral hall, spirit field, alchemy room, protective array, library) with costs, build time and monthly effects (income, qi density, herb yield, training speed). Depends on FAM-005. Done: ClanEstate (one project at a time paid from the clan treasury, finishes after build_days of world time; 3 levels per building, level 3 needs a Core Formation head); monthly income/reputation to the clan, herbs to the head's inventory, +qi density for seclusion at the head's abode, faster children's training; ClanData.buildings/construction (save-compatible); GameState.build_clan_building. |
| FAM-006c | systems | Estate effects tied to the clan seat: once FAM-005c (clan seat) is on main, apply the protective array's qi_density at the clan seat abode (not whichever abode the head holds) and let a protective_array level reduce the chance of hostile encounters/raids there once raids exist (RIV-001/FAM-009). Done: ClanEstate.seat_qi_multiplier (the qi bonus only when secluding at the clan seat abode) and a new `ward` building effect (protective array 25/45/65%, capped at 90%): misfortune encounters while exploring the seat's region and RIV-003 road ambushes on arriving there are scaled by 1 - ward. |
| FAM-006b | world-ui | Estate view: list buildings with build/upgrade actions and monthly effects (clan screen tab), and draw built buildings as placeholder shapes at the estate place. Depends on FAM-006. API: ClanEstate.building_ids/level/max_level/level_def (cost, build_days)/describe_effects/check_build, clan.construction (days_left), GameState.build_clan_building. Done: an Estate section in the clan screen list (building, level n/max, [building] while under construction) with details (description, current and next level effects, cost/days/realm), a Build/Upgrade button with ClanEstate.check_build reasons, the construction status in the summary, and small huts (taller per level) drawn beside the clan seat abode. |
| FAM-003d | systems | NPC couples (married generated NPCs, e.g. eligible NPCs who marry each other off-screen) have children during Npcs.simulate using Children.try_conceive/give_birth, with a population cap in data/family.json. Feeds FAM-013. Done: NpcFamilies (data/family.json `npc_families`: marriage_chance_per_year, attempt_chance_per_month, max_children, soft population_cap), run at the end of Npcs.simulate; unrelated eligible generated NPCs in a region marry (never ones the player knows), NPC couples conceive/give birth; GameState refills courtship candidates after marriages and reports family news about known NPCs and the player's children. A 100-year run plateaus around the cap (~1.3x with candidate refills). |
| FAM-007 | systems | Bloodlines: rare inheritable bloodline traits (data/bloodlines.json, e.g. Azure Dragon, Vermilion Phoenix) that can awaken at a realm and grant bonuses; inheritance odds through generations. |
| FAM-007b | world-ui | Show bloodlines (Bloodlines.describe) on the character sheet for the player and in the family list for spouses/children, and in Npcs.describe/"Look" for NPCs whose bloodline the player could know (awakened ones). Depends on FAM-007. |
| FAM-007d | systems | Bloodline attribute bonuses: bloodlines.json `bonuses` keys for attributes (e.g. charisma for the Nine-Tailed Fox, fortune for the Qilin, comprehension for the Golden Crow) applied while awakened, plus an optional `alignment_drift` (Blood Asura bearers slowly slide demonic). Validate in Bloodlines.validate, add tests. Then give FAM-007c's bloodlines those bonuses (content). Done: attribute ids as bloodline bonus keys (whole points, added once on awakening; validated), `alignment_drift` per year (validated, applied to the player at each birthday with a log line), shown on the character sheet; content: Nine-Tailed Fox +3 charisma, Qilin +3 fortune, Golden Crow +3 comprehension, Black Tortoise +2 constitution, Vermilion Phoenix +2 spirit, Blood Asura -12 alignment a year. Bloodlines that awakened in older saves do not get the points retroactively. |
| FAM-008 | systems | Clan succession for NPC clans and heir designation: the Patriarch designates an heir (default: eldest child of the main wife); used by NPC clans when their patriarch dies and by the player's clan for an appointed Young Master/Mistress title. (The player does NOT permadie; see ART-001.) Depends on FAM-005. Done: data/family.json clan.heir (birth_rank_order, titles); Clans.default_heir (main wife's children first, then eldest; adopted last), Clans.designate_heir/check_designate (any living descendant who is a member), Clans.heir (falls back when the designated heir dies), Clans.succeed (heir, else highest-ranked then eldest member, for NPC clans in FAM-009); ClanData.heir (save-compatible); GameState.designate_heir. |
| FAM-008b | world-ui | Surface clan heirs: on the clan screen (FAM-005b/FAM-010) show the current heir with Clans.heir_title, and a "Name as heir" action per descendant member (GameState.designate_heir, Clans.check_designate reasons on disabled entries). Depends on FAM-008. Done: the clan screen summary names the heir (Clans.heir, Clans.heir_title), the heir is marked in the member list, and descendant members get "Name as <title>" (GameState.designate_heir, Clans.check_designate reasons). |
| FAM-009 | systems | NPC clans, part 1 (split from the original FAM-009): data/clans.json clans (Zhao of Qingshi Village, Mo of Fallen Star Market, Yun of Azure Peak) founded at game start (and on loading older saves) as generated families sharing the clan surname; members follow the head's family; Clans.succeed passes leadership to the heir when the head dies, a line can end. NpcClans, GameState.npc_clans (saved). Depends on FAM-008. |
| FAM-009b | systems | Clan relations: per NPC clan favor toward the player's clan and each other (ClanData or a relations map, save-compatible), changed by deeds against members (killing/robbing a member: feud; helping/gifting: favor); marriage alliances when the player or a player-clan member marries an NPC clan member (favor bonus, alliance flag). Depends on FAM-009. Done: clans.json "relations" (start values between clans, acts/kindness deltas, marriage bonus, standings Blood feud…Honored with favor_scale and a feud grudge). ClanData.relations/allies (saved). Robbing/killing/humiliating members lowers the clan's standing (a blood feud makes every member hold a grudge, so they hunt you); gifts and healing raise it; standing scales favor with members; marriages to the player, the player's clan or another clan form alliances (+30). Shown in Look text and on the clan screen. |
| FAM-009c | systems | Clan + sect dual membership: NPC clan members (and the player's children) can join sects (a per-NPC `sect` field honored by Npcs, rolled for some clan youths at founding), with Npcs.describe showing both. Depends on FAM-009. Done: NPCs use CharacterData.sect {id, rank} (rank from realm via Sects.npc_rank, promoted on breakthrough with news); sect members cultivate with the sect bonus in Npcs.simulate; clan youths (age 12+) join an accepting sect with family.json sect_entry.clan_youth_chance at founding (clans founded in older saves keep theirs rogue); the player can send children (12+, Sects.check_send_child) to a sect or recall them from the family screen; Npcs.describe shows the sect next to the clan membership. |
| FAM-009d | world-ui | Show NPC clans: the clan name and rank (Clans.rank_name, heir title) in the NPC menu header / "Look" text for clan members (NpcClans.clan_of on GameState.npc_clans), and a short clan list (name, region, head, members) on the world map or clan screen. Depends on FAM-009. Done: NpcClans.membership_text ("Patriarch of the Zhao Clan", heir title for the heir, rank otherwise) appended to the NPC Look text, and NpcClans.summary_lines (name, region, head, member count, extinct lines) listed on the clan screen (founding view and a "Clans of the realm" section). |
| FAM-010 | world-ui | Family tree & clan screen (HUD modal, gamepad-friendly): spouses, children with realm/age/roots, clan members, ranks, treasury, estate buildings; actions to assign training (FAM-004). Build incrementally on FAM-005b. Done: FamilyScreen ("Family tree" on the character sheet): parents/spouses/children/grandchildren by generation (departed dimmed), per relative realm, age, roots, bloodline, home, favor, clan rank/heir and training, with "Training..." and "Name as heir" actions. Clan treasury/estate stay on the clan screen. |
| FAM-011 | world-ui | Family home place type in regions where family members live (spouses/children appear there as NPCs); adoption entry at a temple/orphanage once FAM-003b lands. Done: FamilyHome system + family_home place (regions.json "family_home" per region, family.json "home"): a house appears in every region where a living spouse or child lives, with the family at the NPC spots nearest it; "Spend 1 week with your family" (+favor), "Bring your household here" (spouses and minor children move in) and "Family tree". Adoption already lives at the orphanage/temple (FAM-003b). |
| FAM-012b | content | Family content part 2: bloodline definitions (data/bloodlines.json once FAM-007 lands), clan building definitions (data/clan_buildings.json once FAM-006 lands), and data/family.json tuning after FAM-013's generational sim. Per-region eligible-NPC realms already exist (family.json eligible_npcs.realms_by_danger). Done: bloodlines (8) and the first 5 buildings had landed with FAM-007/FAM-006; this adds 3 clan buildings (Spirit Ore Vein: ores; Guest Pavilion: income + reputation; Martial Training Grounds: training speed + ward) and 2 NPC clans (Hu Clan, beast hunters of the Misty Forest; Yin Clan, Foundation corpse refiners of the Withered Bone Marsh) with start relations. family.json tuning waits on the FAM-013 design question (population cap / mortal children). |
| FAM-013 | qa | Generational sim (tests/sim/simulate_generations.gd). Found and fixed: every off-screen marriage spawned fresh courtship candidates, so the population grew without limit (861 alive at year 300 against a cap of 300) and births stopped for good after about year 50. Marriages now stop at the population cap too. After the fix, seeds 1 and 2 over 300 years: about 310 alive, 380 total, NPC save about 340 KB, 3 to 4 generations; NPCs born in the sim average Core Formation by year 300 and the best reach Void Refinement. Births come in waves (none in years 50 to 150) because cultivator NPCs rarely die; see the FAM-013 question in DESIGN.md. Follow-up: FAM-013b. |
| FAM-013b | systems | Generated NPCs with no living family the player knows, dead for 50+ years, can be pruned from the NPC table so saves do not grow forever (about 70 dead per 300 years today; no ids reused, Npcs.next_id stays monotonic); keep anyone in player.parents/children/spouses or npc_favor. Measure with tests/sim/simulate_generations.gd. Done: CharacterData.dead_days (saved), Npcs.prune (generated, dead >= family.json npc_families.prune_dead_years = 50, not kept by the player's family/rival/ledgers/favor/clan, no living known relative; the highest id stays so Npcs.next_id never reuses one; pruned spouses leave spouse lists), run yearly by GameState and the generational sim. 300-year sim: 323 NPCs / 401 kB, flat, instead of 515 / 643 kB and growing. |
| ART-003a | systems | Artifact function **Appraisal**: a query API that reveals hidden stats once the function is unsealed. Done: data/artifact.json function `appraisal` (Appraising Eye, Qi Refining + 400 energy, `talent_tiers` naming a cultivation multiplier), Appraisal.is_available/check/talent_name/talent_label/describe_npc (realm, root, talent, age and years left, attributes, alignment tier)/describe_item (equipment grade and stats, combat talisman kind/power, worth), validated through ArtifactFunctions.validate. Everything returns [] while sealed. |
| ART-003b | systems | Artifact function **Inner world**: a pocket realm the player enters to cultivate at high qi density with time dilation (N world days per M inner days), data-driven in data/artifact.json (`inner_world`: qi_density, dilation, max days per entry, realm/energy unlock). GameState.enter_inner_world(days) spends world time, cultivates for the dilated days and reports it. Depends on ART-003a (done). Done: artifact.json `inner_world` (Foundation + 1500 energy; qi density 1.5, dilation 2, 60 world days per entry), InnerWorld system (the body ages by the inner days; refused at a bottleneck or when the quickened time would end your life), GameState.enter_inner_world (time-skip summary "In the inner world"), an artifact screen button. |
| ART-003c | world-ui | Surface appraisal: Appraisal.describe_npc lines in the NPC "Look" option / NPC menu header, and Appraisal.describe_item lines in the inventory and merchant item details (nothing shown while the function is sealed; Appraisal.check gives the reason). Fold into ART-002b's artifact screen if that lands first. Depends on ART-003a (done). Done: once the appraising eye is unsealed, NPC Look posts an "Appraisal:" line (realm, root, talent, lifespan, attributes, heart) and the inventory and shop item details add "Appraisal: ..." lines (grade, talisman power, array bonus, worth); nothing while sealed. |
| ART-003d | world-ui | Show arrays and other appraisal extras: once G-006 is on main, add the array qi-density line to Appraisal.describe_item (Abodes.array_def) with a test. Done: Appraisal.describe_item adds "Gathering array: +N% qi density in seclusion at your abode" (also shown in the inventory details). |
| ART-004 | systems | Artifact function: **Spirit garden** inside the inner world; plant herbs (G-003 herbs) that grow at accelerated speed and can be harvested. Depends on ART-003. Done: artifact.json `spirit_garden` (needs the Inner World unsealed: new unlock `function` condition; 800 energy; 4 plots; 9 plantable herbs from spirit herb (20 days) to thousand-year lingzhi (720 days), each yielding several copies), SpiritGarden system (plots grow on inner-world time, CharacterData.garden saved), GameState.plant_in_garden/harvest_garden with a ready notice, a Spirit Garden page on the artifact screen. |
| ART-006b | systems | Story events without an NPC: let Dialogue/GameState run a dialogue file that is not bound to an NPC (e.g. GameState.start_event(dialogue_id), npc ctx optional, speaker from the node), and fire a configurable `intro_event` from data/artifact.json once for a new character (world flag so it never repeats; old saves skip it). Tests. |
| ART-006c | content | Artifact intro and flavor: data/dialogue/artifact_awakening.json (the mortal finds the artifact; choices flavored righteous/neutral/ambitious, small attribute or flag effects) and flavor text per artifact function in data/artifact.json. Keep the maker/origin vague. Depends on ART-006b and ART-002. Done: the awakening asks "what will you do with a life that does not end where it should?" with righteous (alignment +20, Charisma +1), neutral (Fortune +1) and ambitious (alignment -20, Comprehension +1) answers, each setting an intro_path_* world flag and getting its own reply; pulling away from the seal gets its own line. New Effects key `attributes`. Every artifact function has a `flavor` line posted when its seal breaks. |
| CM-001b | world-ui | Techniques screen: show methods (kind "method") separately, mark the main method (Techniques.main_method; the starter method is not in CharacterData.techniques, show it anyway), "Set as main method" action (GameState.set_main_method, Techniques.check_set_main reasons, takes techniques.json method_switch_days) with Techniques.describe_method (rate, cap, "outgrown"). Depends on CM-001 (done). Done: methods listed in their own section (main first, starter always shown), "(main)" marker, rate/cap and main-only bonuses via TechniquesScreen.method_text, "Set as main method (N days)". |
| CM-001d | content | Methods past Nascent Soul: once Nascent Soul+ content exists, add the next rung (e.g. a sect's secret canon for Core Elders, an ancient inheritance in a W-005 secret realm) so CM-001c's Nascent Soul-capped methods are not the end of the road. Done: 4 methods capped at Void Refinement (min Core Formation): sect Elder canons in each contribution shop at the top rank (Azure Sky Primordial Canon x2.1 water, 9000; Blood Sea Sovereign Scripture x2.3 fire, 8500; Celestial Ledger Canon x2.0 metal, 9500) and the any-root Netherwater Yin King Canon (x2.4) in the Drowned Yin Palace inheritance. Rungs past Void Refinement wait for content at those realms. |
| TRIB-001 | systems | Heavenly Tribulations: data/realms.json `tribulation` block on major breakthroughs (Core Formation and up by default): N lightning waves with damage scaled by realm; survive via HP/defense, talismans, pills, arrays; failure injures, and the last wave can kill via GameState._die_violently (artifact respawn). Demonic alignment adds an extra heart-demon wave. See DESIGN.md open question for defaults. |
| TRIB-001b | world-ui | Tribulation sequence: a banner/screen showing each wave, damage taken and survival, plus a "prepare" warning before attempting a breakthrough that triggers a tribulation. Depends on TRIB-001. Done: TribulationScreen (prepare warning from the meditation spot with expected damage vs health + shields; wave-by-wave sequence with a falling health bar and lightning flash, respawn screen waits for it). |
| C-003b | content | Scripture Pavilion: a merchant in fallen_star_market with `stock_tags: ["scripture"]`, tag the sold technique manuals `scripture` so they leave the general stores, and add 2-3 more mid-price manuals. | Done: Ten Thousand Scrolls Pavilion in Fallen Star Market; 8 manuals tagged scripture (method/cultivation manuals and QR/Foundation arts); starter manuals (Basic Breathing, Iron Fist, Stone Skin) stay untagged so the Qingshi Wandering Merchant still sells them, and the demonic Blood Shadow Flight stays at the Night Market. New manuals: Rippling Moon Sword (water, 380), Mountain-Splitting Fist (earth, 360), Gold-Piercing Finger (metal, 480). Sect-shop seeding stays with G-008d. |
| TRIB-001c | content | Tribulation preparation content: high-grade shield talismans and defense/max_hp buff pills or talismans meant for tribulations. | Done: Nine Heavens Lightning-Warding Talisman (shield grade 4, 800 at the talisman stall, recipe manual 600, rank 4), Heaven-Screening Umbrella Talisman (shield grade 5, loot/craft only, rank 5 manual from the Core Formation `ruins_tribulation_crater` choice encounter: bury / take / demonic strip-and-refine), Thunder-Tempering Body Pill (def +50%, hp +30%, 500), righteous Buddha's Light Heart-Guarding Pill (+3 alignment, 650), demonic Blood Shroud Pill (hp +80%, -5 alignment, Shadow Curio Den), all with alchemy/talisman recipes; a city fortune drops a ward from Foundation on. No `tribulation` effect key needed yet; revisit after QA-010's retune (TRIB-001d). |
| TRIB-001d | qa | After QA-010 lands, re-check TRIB-001c prices/power against the retuned tribulations: a grade 4 ward (945 shield) nearly nullifies the Core Formation tribulation; it should matter but not trivialize Nascent Soul+. Adjust items.json power/price only. Done: shields now hold against lightning at realms.json tribulation_shield_scale (0.25) of their combat value, or their own combat.tribulation (Lightning-Warding Talisman 0.35, Heaven-Screening Umbrella 0.5, new wards 1.0), and only the strongest readied ward counts and burns (no stacking). Prepared survival at alignment 0 went from ~100% to 95-96% at Core Formation and Nascent Soul (typical ~89%). Done together with QA-010b. |
| QA-010b | content | Tribulation shields beyond Core Formation (QA-010 sim): a readied shield takes Core Formation survival from ~89% to ~100%, but the best buyable shield barely helps from Soul Formation up (prepared = typical at 87%). Add grade 5-9 shield talismans (or tribulation-only wards) whose absorption keeps pace with the realm, then re-run tests/sim/simulate_tribulation.gd. Overlaps TRIB-001c. Done: buyable grade 5-9 tribulation wards (Soul-Sheltering Thunder Ward 2500 ... Heaven-Defying Tribulation Ward 200000; power 10-11, combat.tribulation 1.0, weak in fights), each with a talisman recipe (rank 5-9) and a manual at the talisman stall. simulate_tribulation.gd: prepared = typical + 6-8 points at every realm (95-96% vs 87-90%); guarded in test_tribulation_balance.gd. |
| DAO-001b | world-ui | Surface Dao insights: a "Dao insights" section on the character sheet (Dao.describe, progress vs Dao.progress_needed), and "Contemplate the <insight> (1 month)" entries at meditation spots for insights with level >= 1 (GameState.contemplate_dao, Dao.check_contemplate reasons on disabled entries). Depends on DAO-001 (done). |
| DAO-001c | content | Dao content: insights for more paths, rare encounters and ruins treasures granting them, and technique lists so forbidden arts and C-003 techniques have a matching Dao. | Done: 5 new insights in data/dao.json (Thunder: Five Thunders Palm; Wind: movement/vine arts; Space: rare, +3% breakthroughs; demonic Slaughter: blood/corpse/soul arts, +15% but no breakthrough help; righteous Vajra: Golden Bell, Immovable Mountain, Cloud-Parting Palm), Sword Dao now also covers Nine Frost Sword Intent. 9 one-time glimpse encounters so every insight (old and new) can be found: thunder peak, falling leaf, broken teleport array, slaughter field (choice: drink the killing intent / chant the dead to rest / leave), temple bell, undying furnace, waterfall stone, sleeping mountain, old woodcutter. Items: Slaughter Stele Rubbing (demonic, Shadow Curio Den) and Thunder-Scarred Jade (Sunken Sword Tomb treasure). Test: every insight is granted somewhere and strengthens at least one art. |
| W-005b | world-ui | Secret realm entrance: in regions with SecretRealms.in_region entries, show an entrance place/option listing each realm with SecretRealms.status_text, "Delve into floor N" calling GameState.enter_secret_realm (SecretRealms.check_enter reason on disabled entries, guardian danger via Combat.danger_label, entry cost), and a HUD/message cue when a realm in the current region opens. Depends on W-005. |
| W-005c | content | More secret realms: one per region (incl. Fallen Star Market and new regions) spanning Qi Refining to Nascent Soul, 3-5 floors each, signature treasures (technique manuals, recipe scrolls, rare herbs, lifespan treasures) and floor flavor text; follow data/secret_realms.json `_doc`. Depends on W-005. Done: Peach Blossom Grotto (Qingshi, Qi Refining, every 3 years, 3 floors, a lifespan peach), Fallen Star Vault (Fallen Star Market, Foundation-Core, every 8 years, 4 floors, Starfall Sword Intent inheritance) and Drowned Yin Palace (Withered Bone Marsh, Core-Nascent Soul, every 12 years, 5 floors, the Yin King's Testament: Dao of Space + 30 years), each with an entrance place; every region now has a realm. The world map details now scroll (the longer region notes overflowed a Steam Deck screen). |
| W-005d | systems | Secret realm depth, part 1: a floor that would outlast the opening casts the delver out with no treasure (secret_realms.json `expulsion_injury`, SecretRealms.closes_mid_floor/expel, status_text warns), and an optional realm `inheritance` {name, text, min_comprehension, effects} granted once per life on clearing the last floor (CharacterData.inheritances, SecretRealms.check_inheritance/claim_inheritance). Verdant Remnant teaches the Verdant Spring Method, Sunken Sword Tomb the Nine Frost Sword Intent + Sword Dao. Rivals split to W-005f. |
| W-005f | systems | Secret realm rivals: generated NPC cultivators of the realm's range competing inside an opening (a chance per floor to meet one, fought via Karma.npc_enemy; beating/robbing them creates grudges through Karma, sparing them gratitude), and a rival may claim the inheritance first (world flag) if the player has not finished by the closing. Depends on W-005d. Done: secret_realms.json `rivals` (30% per floor, 25% inheritance claim, 15 gratitude for sparing); a rival cultivator of the realm's range (a generated NPC living in the region afterwards) contests a floor before its guardian: losing (non-lethal) forfeits the floor, winning spares them for gratitude (rob or kill them later from their NPC menu: Karma grudges); when an opening closes before the player cleared the last floor, a rival may claim the inheritance for good (world flag, SecretRealms.check_inheritance refuses, a news line). |
| W-005e | world-ui | Secret realm polish: a distinct placeholder look for `secret_realm` places (swirling rift drawn in _draw, brighter while a realm is open) and a HUD region-line suffix "(Secret realm open)" while a realm in the current region is open. W-005c content gets entrances by adding a `secret_realm` place to its region. Done: the rift brightens while a realm in the region is open (Interactable.art_active, SecretRealms.open_in_region) and the HUD region line shows "(Secret realm open)". |
| RIV-001d | world-ui | Surface karma: NPC menu entries "Humiliate / Rob / Kill <name>" (GameState.hostile_act, Karma.check_act reasons on disabled entries, Combat.danger_label of Karma.npc_enemy for fights) and "Make amends (N stones)" (GameState.make_amends, Karma.check_amends); Karma.describe lines (grudges, gratitude) on the character sheet. Depends on RIV-001. |
| RIV-001e | systems | Gratitude sources: treating an NPC (treat_npc) and gifts earn gratitude (karma.json `gratitude.sources`, Karma.on_kindness); grateful NPCs give a chat/gift favor bonus (Karma.favor_bonus, still under the acquaintance caps) and each month may repay the debt with spirit stones scaled by their realm plus a weighted gift (Karma.repay_debts, logged in GameState's month tick). Fight help and encounter gratitude split to RIV-001f. |
| RIV-001f | systems | Gratitude, part 2: choice encounters can name an NPC to owe you (an Effects key, e.g. `gratitude: {npc_tag/id, amount}`, or a generated NPC spawned by the encounter), and a deeply grateful NPC (karma.json threshold) in the current region may join a fight as an ally strike once per debt, or teach a technique hint. Depends on RIV-001e. Done: encounter choices take `grateful_npc` {amount, realm, age_years, gender, favor} (spawned in the current region owing gratitude; after a won fight if the choice has one): new Wounded Disciple (wild), Drowning Child (village) and Cornered Merchant (city) encounters, and the refugee escort. karma.json gratitude.ally_strike: the most grateful adult NPC (60+) living in the current region opens any non-sparring fight with 3x their attack, spending 40 gratitude. The technique-hint reward is left for later. |
| W-006 | systems | Inheritance grounds: data/inheritances.json (Grave of the Wandering Fist Saint in Misty Forest, demonic Altar of the Corpse Lord in the Bone Marsh), Inheritances (appears/deadline schedule, realm/attribute/alignment/fight trials in order, non-lethal fights, reward on the last stage, world flag so only one claimant, rival news at the deadline), CharacterData.trial_progress, GameState.attempt_inheritance(id). |
| W-006b | world-ui | Inheritance grounds place: in regions with Inheritances.in_region entries, an entrance option per inheritance showing Inheritances.status_text and "Attempt the <stage name>" (GameState.attempt_inheritance, Inheritances.check_attempt reason on the disabled entry, Combat.danger_label of Inheritances.stage_enemy for fight stages). Depends on W-006. Done: `inheritance` place type (inheritance_grounds.gd) listing each discovered inheritance in the region with Inheritances.status_text and "Attempt the <trial> (needs X / fight: foe, danger / a test of the heart, days)" with check_attempt reasons; undiscovered grounds stay hidden; a place in every region. |
| W-006c | content | More inheritance grounds (data/inheritances.json `_doc`): one per region incl. Azure Peak and Fallen Star Market, Core Formation+ legacies with later deadlines, righteous and demonic flavors, rewards from CM-001c methods / DAO-001c insights. Depends on W-006. Done: Well of the Village Founder (Qingshi, Qi Refining, kind hearts), Cave of the Cloud-Sword Immortal (Azure Peak, Core Formation, righteous: Azure Heaven Sword Canon + Sword Dao) and Vault of the Blood Merchant King (Fallen Star Market, Core Formation, demonic: Soul-Rending Finger + Dao of Slaughter); every region now has one. |
| RIV-001b | world-ui | Karma in NPC "Look" text: Npcs.describe/the Look entry mentions whether the NPC holds a grudge against you or owes you (strength in words: resentful/hateful/sworn enemy, grateful/indebted). The character sheet "Grudges & Debts" section already landed with RIV-001d. Depends on RIV-001. |
| RIV-002 | systems | Named rival: at character creation (or first sect join) spawn a rival generated NPC of the player's age with good roots who cultivates faster than average in Npcs.simulate and is tagged `rival`; random encounters gain `rival` entries (insults, contests, ambushes) gated by relative realm, creating grudges/favor via RIV-001. Depends on RIV-001. Done: Rivals system + karma.json `rival` (one 75-95 purity root, diligence 0.75: Foundation ~5 years after 16, Core by ~25 years, far ahead of ordinary NPCs), spawned at game start in the start region (old saves gain one), CharacterData.rival, rival breakthroughs make the news; encounters.json `rival` condition (any/stronger/equal/weaker) with {rival}/{rival_realm} text and rival_grudge/rival_favor/fight_rival fields (validated); 5 rival encounters (sneers, contest, ambush, news, reconciliation). |
| RIV-003 | systems | Enemies hunt you: NPCs with a strong grudge (and their kin/sect) may ambush the player while travelling (Exploration route event, chance scaled by grudge and realm gap), and grateful NPCs may send gifts or aid; log lines explain why. Depends on RIV-001. Done: karma.json `hunt` rules; after each journey the living NPC with the strongest grudge (>= 40) may ambush you (grudge x 0.3%, max 35%, x0.25 per realm they are below you; kin grudges from RIV-001 count), a non-lethal fight that lowers their grudge either way; the most grateful NPC (>= 50) may join you (50%, an attack/defense buff for the fight, costs gratitude). Monthly gift repayment already existed (RIV-001e). |
| BEAST-001 | systems | Spirit beasts (roadmap item 7): data/beasts.json (species, element, realm, growth, combat stats, diet items). Beast Tamer profession (exists in professions.json) can tame a defeated `beast` enemy with a chance from rank + Spirit (GameState.tame_beast after a won fight, or a taming encounter choice). One active companion (CharacterData.beasts, save-compatible) adds its stats to Combat as an ally strike each round; beasts gain levels from feeding. Tests. |
| BEAST-001b | world-ui | Beast companion UI: companion on the character sheet (species, level, stats, hunger), "Feed" and "Set as active companion" actions, a "Try to tame" option on the combat report after defeating a beast, and the companion drawn following the player (placeholder _draw shape). Depends on BEAST-001. Done: a "Spirit Beasts" section on the character sheet (species, level, current bonuses) with "Feed <beast> (<best carried food>)" buttons, and the companion drawn trotting behind the player. Taming stays automatic after a win (DESIGN.md BEAST-001 question); with max_companions 1 there is no "active companion" choice yet; no hunger meter. |
| BEAST-001c | content | Spirit beast content: 8+ tameable beasts across regions (Mist Fox, Iron-Back Boar, Azure Crane, Blood-Eyed Wolf for demonic tamers…), beast feed items and a Beast Tamer recipe or two (taming collar, beast growth pill), stall stock in the market. Depends on BEAST-001. Done: 7 more tameable beasts (14 in all): new foes Mist Fox (forest), Iron-Back Boar (village/forest), Azure Crane (mountain) and Blood-Eyed Wolf (marsh, Foundation) with encounters (tuned with simulate_stage_rates), plus Iron-Horn Rhino, Ice Soul Spider and Black Iron Bear King; Spirit Beast Pellet (25 growth) and Beast Marrow Pill (120) as beast food, mixed by Beast Tamers at the workshop (new "Beast Feed Mixing" craft, both recipes known from the start) and sold by untagged merchants. No taming collar (no system hook for tame chance items). |
| DEM-001 | systems | *Ready.* Devouring (smallest demonic-art version, no separate tree; see DESIGN.md open question): after defeating a cultivator enemy (enemies.json tag `cultivator`) the player may "Devour their cultivation" (GameState.devour) for qi scaled by the enemy realm, a big alignment drop, a deed, and a chance of a heart-demon injury (injuries.json). Rules in data/alignment.json or a new data/demonic_arts.json. Pair with a "Devour" button on the combat report (small UI in the same task, or split). Done: data/demonic_arts.json `devouring` (qi = 0.6 x the enemy realm's qi at its stage, alignment -100, heart demon chance 25% +5% per victim, max 75%), Devouring system, enemies.json `tags: ["cultivator"]` on 9 human foes, new `heart_demon` injury, CharacterData.devoured (saved), GameState.devour/devour_target, a "Devour their cultivation" button on the combat report, count on the character sheet, help line. |
| BODY-001 | systems | Body cultivation (roadmap item 7, smallest version; runs alongside qi cultivation, not instead of it): data/body_tempering.json stages (Copper Skin, Iron Bone, Jade Marrow, Golden Body…) each with a days cost, required items (herbs/ores/pills) and bonuses (max HP, defense, injury resistance) applied in Combat.stats; GameState.temper_body() with an injury risk scaled by Constitution. CharacterData.body_stage (save-compatible). Done: data/body_tempering.json (5 stages, Copper Skin to Indestructible Vajra Body, realm gated from Iron Bone on), BodyTempering system, CharacterData.body_stage (old saves = 0), stat fractions in Combat.stats, injury resistance in Injuries.roll, GameState.temper_body. Injured sessions still reach the stage; no tempering while injured. |
| BODY-001b | world-ui | Body tempering surfaced: "Temper your body" entry at meditation spots (and the abode once G-010 lands) with stage, cost, have/need items and injury risk; body stage on the character sheet. Depends on BODY-001. Done (with BODY-001): meditation spot entry and a Body line on the character sheet; the abode entry waits for G-010b (BODY-001c). |
| BODY-001c | world-ui | "Temper your body" at the owned abode too, once G-010b (abode place) is on main: reuse meditation_spot.gd _temper_option. Done: the owned abode's menu reuses MeditationSpot._temper_option. |
| LW-001 | systems | *Ready.* World events (roadmap item 8, first pass): data/world_events.json (beast tide, sect tournament, auction season, demonic incursion) with monthly chance, duration, affected regions and modifiers (extra encounter tags, merchant price multipliers, qi density). WorldEvents.roll(rng, ...), active events in GameState world state (save-compatible), start/end log lines, Exploration and Items read the modifiers. Tests. Done: data/world_events.json (beast tide, sect tournament, auction season, demonic incursion, spirit qi tide), WorldEvents (roll/expire/encounter_tags/price_multiplier/qi_multiplier/news/describe/validate), GameState.world_events (saved; rolled at each month boundary with start/end news), region_qi_density()/market_multiplier() used by cultivation, the HUD, the character sheet and merchants; 11 event encounters and two refereed tournament foes (enemies.json `spar`). |
| LW-001b | world-ui | Show active world events: a HUD line or region-name suffix ("Beast Tide!") and a "Rumors" option at merchants/inns describing current and upcoming events. Depends on LW-001. Done: HUD region line suffix ("Beast Tide!") and "Ask about rumors" at every merchant (GameState.hear_rumors: events under way with time left, plus when each auction house next opens). Events roll randomly, so "upcoming" means auctions only. |
| C-009 | content | *Ready.* First hour in Qingshi Village (playability): a village-elder or Elder Mo dialogue branch that points a fresh mortal at meditating, the sect recruiters, professions and the workshop; 3 starter deeds for mortals/Qi Refining 1-3 (fetch herbs, drive off a wild boar, help a widow) with small stone/pill rewards; check every early encounter is survivable at Qi Refining 1 with starting gear (use Combat.danger_label). Data + dialogue only. Done: Elder Mo's "Where should I begin?" branch (meditation spots, workshop trades, sects, clinic, chores), Headman Zhou in Qingshi with 3 one-time chores (herbs, the boar, Widow Chen's roof) paying stones and Qi Gathering Pills, and test_first_hour.gd guarding that no lethal fight a newcomer can't evade and no forced fight can kill. Found: a newcomer cannot win any QR fight for weeks (DESIGN.md open question C-009). |
| C-010 | content | *Ready.* Medicine content: 6+ injuries in data/injuries.json for Foundation and Core Formation (meridian rupture, qi deviation, soul scar, demonic qi corrosion) with severity/heal days, matching salves/pills in items.json and alchemy recipes taught by scrolls, and clinic-friendly prices, so the Doctor profession has a higher-realm loop. Follow injuries.json `_doc`. Done: 7 injuries (meridian rupture, cracked dantian, spirit burn, soul scar, demonic qi corrosion, golden core fissure, sundered body) in the breakthrough/tribulation/combat-defeat tables behind a new per-entry `min_realm` (validated; Injuries.roll skips entries above the victim's realm), one cure each (priced at or below the clinic cost), alchemy recipes (ranks 3-5) and recipe scrolls sold by untagged merchants. |
| QA-004 | qa | Obtainability audit test (tests/unit/test_obtainability.gd): every item is reachable via merchant stock (stock_tags/max_price), gather tables, positive `items` grants in encounters/deeds/enemies/sect missions/dialogue, the starting inventory, or a known recipe with obtainable ingredients; every recipe is a starter or taught by an obtainable item. ALLOWLIST (id -> task id) lists intentional exceptions. |
| QA-006 | qa | Economy sim tests/sim/simulate_economy.gd (work 1 month in N, violent deaths per century, breakthrough pills, artifact recharges). Findings (40 lives/profession, work 1 in 4): Foundation pill (300) affordable at the first attempt for 60-85% of lives, Core Forming Pill (3000) for only 10-30%; with recharge cost doubling forever, every life eventually runs out of artifact lives (3 deaths/century: all lives end for good by ~age 400; 1/century: ~age 1400; 0.5/century: ~age 3100). See ART-007 and DESIGN.md open question. |
| QA-007b | content | Re-gate encounters by the QA-007 combat sim (tests/sim/simulate_combat.gd): Rogue Cultivator (QR 4) and Stone Ape (QR 7) only appear from Foundation Establishment, where a typical player wins 100%; move them (or new same-realm foes) to qi_refining so they are fought at their own realm (they are lethal, so a Deadly foe is still evaded). Likewise every Foundation/Core encounter is 100% for a geared player entering that realm: use later stages or add tougher foes. Re-run the sim and paste the before/after in the PR. | Done (part 1): Rogue Cultivator (wild_rogue) and Stone Ape (mountain_ape) encounters open at Qi Refining (evaded as Deadly on entry, 98-100% at the peak), plus a guard test that no enemy is first met above its own realm. The Foundation/Core part is split into QA-007d. |
| QA-007c | | Sect missions: optional `min_stage` (validated) and Sects.mission_danger(c, data, id); Harvest a Rogue Cultivator now needs Qi Refining 5th Layer (typical player wins ~68%, was 1% at 1st Layer). |
| QA-008 | | Gamepad/focus audit (tests/unit/test_focus_audit.gd): every HUD modal (character sheet, inventory, techniques, crafting, combat report, choice menu, pause, settings, load) gets focus inside itself and closes on ui_cancel; the test runner now awaits async tests. All screens passed, no fixes needed. |
| QA-009 | qa | Review recently merged code (G-005b combat talismans, FAM-003 children, FAM-002c eligible NPCs) for correctness and missing tests; fix small bugs, file tasks for larger ones. Done: used-up readied combat talismans kept their slot forever, so after three kinds ran out no new kind could be readied (and no UI lists 0-count items to unready); CombatTalismans now ignores and drops them on readying. Children/eligible NPCs reviewed, no bugs found. |
| UI-003b | world-ui | Help from the main menu too (a "Help" button opening HelpScreen before a session exists; it only needs GameState.data), and remappable bindings later: show a "Rebind" hint once settings support it. |
| UI-003c | world-ui | Remappable controls: a "Controls" tab in SettingsScreen listing InputConfig actions (keyboard + gamepad) with "Rebind" (press a key/button to assign, conflicts swap), saved to user://settings and applied by InputConfig at startup; the HelpScreen Controls page then shows a "Rebind in Settings" hint. Split from UI-003b. Done: InputConfig keeps current `keys`/`joy_buttons` (KEYS/JOY_BUTTONS stay the defaults), loads/saves rebinds in user://controls.cfg, rebound() swaps conflicts, rebind_key/rebind_joy/reset_controls rebuild the InputMap; a Controls page in SettingsScreen ("Controls...") lists every action with its first key and pad button, press to rebind (Esc cancels a key rebind), Reset Controls; the HelpScreen shows current bindings and a "Rebind in Settings > Controls" hint. |
| UI-002b | world-ui | Topic filters for the message log (UI-002): add an optional `topic` arg to EventBus.post (combat, cultivation, family, sect, world, trade; history entries store it) and tag the GameState posts, then add topic filter buttons next to the severity filters in MessageLogScreen. Seed the HUD log from EventBus.history so it survives a scene reload. Done: EventBus.topic (set at the start of 83 GameState actions; _on_days_advanced files its news under cultivation/family/sect/world) and an optional topic argument to post(); history entries store it; a topic filter row (All topics / Combat / Cultivation / Family / Sect / Trade / World) under the severity filters, combinable; the HUD log is seeded from EventBus.history so it survives a world reload. |
| QA-012 | qa | Cross-reference validation: make GameData._validate (or a data test) check every id reference across data files (recipe ingredients/outputs, mission items/enemies, encounter loot/enemies/flags, merchant stock tags with at least one item, dialogue reward items, npc_spots/places) and fail with a clear message. Fix any broken reference found. Done: tests/unit/test_data_references.gd walks every data file (items, enemies, techniques, recipes, injuries, realms, Dao, bloodlines, professions, regions, sects, dialogues, stock tags, flags read but never set); no broken references today. |
| QA-013 | qa | Steam Deck layout check: a scene test that sets the window to 1280x800 at UI scale 1.0 and opens every HUD screen (inventory, techniques, character sheet, crafting, pause, load, settings, combat report, plus any merged since), asserting each screen's rect fits the viewport and long lists are inside a ScrollContainer. Fix overflowing screens (small) or file tasks. Done: tests/unit/test_steam_deck_layout.gd opens every HUD screen at 1280x800 with a late-game character; the character sheet overflowed (≈3000 px) and now scrolls (PgUp/PgDn, right stick). |
| QA-014 | qa | *Ready.* Long-session performance: a headless sim (tests/sim/simulate_world.gd) advancing a session 200 years with NPC spawning and monthly Npcs.simulate, reporting NPC count, save-file size (GameState.to_save_dict JSON length) and ms per simulated month every 20 years; flag anything that grows without bound and propose caps in data. Done: tests/sim/simulate_world.gd (a real GameState session, monthly GameClock.advance, Mahayana player). Seed 1, 200 years: NPCs settle at ~300 alive / ~340 total, the save at ~420-460 kB and ~15 ms per simulated month, all flat after year 40 (FAM-013b pruning holds the NPC table; the message log is capped at EventBus.HISTORY_LIMIT). No caps needed now. |
| QA-20261004-1 | | Main was red: test_dao contemplate test rolled on the shared GameState.rng (95% capped check), so new tests elsewhere shifted it into a failure. Seeded the rng in the test. |
| FAM-002i | | NPC menu: "Chat with <name>" for NPCs without dialogue and "Give <name> a gift" opening an in-menu picker of carried items with the favor each is worth; disabled entries show Family.check_chat/check_gift reasons. |
| QA-20261004-3 | | NPCs killed by the player (RIV-001 Karma kill) or by a heavenly tribulation stayed pregnant forever (only old-age deaths cleared it, QA-005). Every NPC death now goes through Npcs.die, which ends the pregnancy; the news line / kill note say the unborn child is lost. Tests. |
| UI-003b | | Help from the title screen: a "Help" button on the main menu opens HelpScreen (controls + guide pages) before any session exists; closing returns focus to the button. Rebinding split to UI-003c. |
| RIV-001b | | Karma in the NPC "Look" text: every NPC (named ones too) has a Look entry that adds how much they hate or owe you, in words from karma.json `attitudes` tiers (Karma.attitude, validated). The sheet "Grudges & Debts" section is part of RIV-001d. |
| RIV-001d | | Karma in the NPC menu: "Turn hostile..." reveals Humiliate/Rob/Kill entries (fight danger label, alignment cost, Karma.check_act reasons), "Make amends (N stones)" while a grudge is held; "Grudges & Debts" section on the character sheet (Karma.describe). |
| BEAST-001 | | Spirit beast companions: data/beasts.json (7 beasts tied to enemies, Beast Tamer min ranks, stat bonuses), Beasts system (tame chance by Beast Tamer rank after a victory, +tamer xp, companion bonuses scaled by rank and faded once outgrown, release, validation), CharacterData.companions (save-compatible), Combat.stats bonus, GameState taming on victory + release_companion. UI → BEAST-001b, growth → BEAST-001d. |
| FAM-005b | | Clan screen ([G] / right shoulder): found the clan with Clans.check_found reasons, treasury deposits, members by rank with rank changes, recruit retainers in the current region. |
| QA-010 | | Tribulation balance: tests/sim/simulate_tribulation.gd (+ tribulation_balance.gd) reports survive/fail/die per realm, profile (bare, typical, prepared, npc) and alignment. Tribulations were trivial (typical 100% everywhere); retuned realms.json strength so a typical player survives ~87-90%, heart_demon hp_fraction 0.3 -> 0.12 (~60% at -1000), and added per-realm `npc_strength` (Npcs and the life sim) so NPCs keep ~85-90% survival. Guard tests in test_tribulation_balance.gd. Design question in DESIGN.md. |
| W-004f | | Encounter-level `min_alignment`/`max_alignment` (inclusive, Exploration.alignment_allows), validated (whole numbers on the alignment axis, min <= max, also for choice requires); the Azure Cloud Enforcer only hunts players at alignment -200 or below. |
| FAM-003f | | Kinship guard: already covered by QA-20261003-3 (Family.check_partner refuses close kin via Family.is_close_kin, with tests). |
| CM-001c | | Method content: 10 main methods. Entry tier for every element (Ember Heart, Still Lake, Iron Marrow, Deep Loam; 300 stones, x1.3, capped at Foundation); sect methods for contribution (Azure Cloud Heart Sutra, Golden Abacus Method, Blood Lotus Rebirth Scripture; x1.5-1.7, capped at Core Formation); inheritances from choice encounters (the hermit's Mountain-and-Sea Breathing Art; Nine Heavens Thunder Scripture via a lightning trial or burned lifespan; the demonic Myriad Corpse Devouring Canon: take or burn; x1.55-2.1, up to Nascent Soul). |
| FAM-007c | | Bloodline content: Qilin, Nine-Tailed Fox, Golden Crow and Blood Asura bloodlines; Yun Feng (White Tiger) and Xue Yao (Blood Asura) carry bloodlines; 4% of generated courtship candidates carry one (family.json eligible_npcs.bloodline_chance, weighted by rarity); new `bloodline` effect key grants one to the bloodless (dying qilin: tend or drink; Asura blood pool: bathe or seal; the fox spirit's tribulation: guard or ambush, for Celestial Fox Essence Blood). |
| W-004e | | Split moral encounters became choice encounters: 11 take/destroy pairs (manuals, evil artifacts, alchemist legacies, Spear Saint's grave) are one encounter each with a walk-away option, the blood peddler offers buy/seize/walk away, and the wounded traveller (help/rob/walk away) unlocks the grateful traveller's repayment or his kin's revenge fight. |
| FAM-005c | | Clan seat: data/family.json clan `requires_abode` (founding needs a claimed abode, Clans.check_found), ClanData.seat/seat_region (save-compatible; old clans adopt the player's abode on load), claiming a new abode moves the seat (Clans.move_seat, Clans.seat_name). |
| QA-007d | | Combat tension: enemies.json `realm_training` (per-realm attack/defense/max_hp every enemy gets, standing in for a player's techniques and gear) and `form_spread` (per-fight attack form roll, 0.25), enemy_technique_level 3 -> 1, Mist Wolf stage 1 -> 0 / speed 4 -> 2. A typical player now beats a plain same-stage foe 80-90% (was 100%) and still ~0% one realm up; guarded by test_combat_balance. |
| DEED-001 | | Deed requirements and fights: deeds.json optional `requires` (min_realm/min_alignment/max_alignment/flag, Deeds.check, disabled with a reason in the deed_giver menu) and `enemy` beaten before the effects apply (GameState.perform_deed; danger shown in the menu). Freeing the bandit captives means beating the new Bandit Lord (QR 2, non-lethal); extorting him needs Qi Refining. Deeds.validate replaces the inline deed checks. |
| GATHER-001 | | Realm-gated gathering: optional `min_realm` per regions.json gather_table entry (validated); below it the entry counts as nothing found (Exploration.gather_table_for) and gathering hints at rarer treasures. Cloud-Sea Orchid Terraces gate Nine-Leaf Soul Grass (Foundation), Earth Marrow Fungus and the new Golden Core Lotus Seed entry (Core Formation). |
| G-010b | | Abode place built from regions.json `abodes` (src/world/interactables/abode.gd): Claim with Abodes.check_claim reason; owner gets seclusion (1 month), a storage chest picker and the artifact anchor entries; owned abodes outlined in gold and listed on the character sheet. |
| ART-002b | | Creation Artifact screen (O / right shoulder): energy and functions, feed 10/100 stones or any carried item, unseal functions with reasons, Storage Space page moving items in/out. |
| QA-003 | | Save fixtures: tests/fixtures/saves/v1_oldest.json (F-000 format) and v1_current.json, test_save_fixtures.gd (defaults for missing fields, no field dropped, load + play + round trip); CLAUDE.md rule to add a fixture per SAVE_VERSION bump. |
| W-005 | | Secret realms first pass: data/secret_realms.json (Verdant Remnant, Sunken Sword Tomb), SecretRealms (opening schedule, realm caps, entry fee, floors with guardians and weighted treasures), CharacterData.secret_realms, GameState.enter_secret_realm. |
| BEAST-001d | | systems | done | Companion growth: feed companions spirit stones/beast cores or herbs (beasts.json `food`) to raise a per-companion level (CharacterData.companions becomes [{beast, level, name}] with a save migration from plain ids) that offsets outgrown_scale, and let a companion be named. Depends on BEAST-001. Done: beasts.json `growth` (max level 6, 100 xp a level, each level offsets half a realm of outgrowing) and `food` (herbs, stones, ginseng, lingzhi -> xp), CharacterData.companion_xp (saved, kept beside the plain id list so no migration was needed), Beasts.level/food_xp/best_food/check_feed/feed, GameState.feed_companion. Naming companions is left out (needs a text-entry UI). |
| VIS-001 | | world-ui | done | Player avatar placeholder art: robed cultivator facing the walking direction with a walking bob; robe color from the sect (sects.json `robe_color`), sash color from the alignment tier, pulsing qi aura rings that grow with the realm (src/world/player_look.gd, tested). |
| VIS-002 | | world-ui | done | Region scenery: deterministic trees, rocks, grass tufts and flowers seeded from the region id and drawn under the places, avoiding paths, places, npc_spots and spawn; per-region regions.json `map.decor` (counts + colors, documented and validated). Pure placement in src/core/systems/scenery.gd with unit tests. |
| VIS-002b | | world-ui | done | Scenery follow-up: keep decorations clear of regions.json `abodes` (drawn by G-010b) and give Withered Bone Marsh its own decor. |
| VIS-003 | | world-ui | done | Place art: each place type drawn distinctly instead of a plain rectangle (stone-ringed qi pool, striped market stall, workshop with furnace, two-tier sect hall, paifang gate, herb patch, cave mouth, robed figures for NPCs and deed givers) in src/world/place_art.gd, plus a pulsing outline on the current interaction target. |
| VIS-004 | | world-ui | done | Place art for place types added after VIS-003 (clinic, abode, secret realm entrance...; anything PlaceArt.KINDS lacks falls back to a plain box) and a distinct look for artifact anchor places. Done: PlaceArt for clinic (gourd sign), orphanage (temple), secret_realm (swirling rift), auction (bannered hall), inheritance (rune stele) and abode (curtained cave dwelling; abodes now pass art_kind "abode"); artifact anchor places sit on a faint golden ring; a test draws every kind and checks every regions.json place type has art. |
| VIS-005 | | world-ui | done | Layout pass from real screenshots (tests/sim/screenshot_regions.gd under xvfb): 14 spread-out npc_spots per region instead of 6 (generated NPCs crowded the spawn point and covered the temple and the headman), the auction house moved off an NPC spot, Headman Zhou moved north by the old well; tests/unit/test_region_layout.gd guards overlapping places and spots on places. |
| RIV-001 | | Grudges and gratitude core: data/karma.json, Karma (ledgers, kin grudges, decay, amends), CharacterData.grudges/gratitude, GameState.hostile_act (humiliate/rob/kill NPCs) and make_amends. |
| C-005 | | Fifth region: Withered Bone Marsh (yin qi 1.8, danger 2, demonic lean; routes from Misty Forest/Fallen Star Market at Qi Refining), 2 anchors, bog gathering, herb/ore buyer, 12 marsh encounters with righteous and demonic options. |
| C-001 | | Generic dialogue for generated adult NPCs (data/dialogue/generic_cultivator.json via GameState.GENERIC_DIALOGUE fallback): chat, gifts, spar, guard, rumors, extortion/tribute, a cold greeting once soured; favor capped so talk reaches courtship but not proposals. |
| ART-006 | | Two artifact anchors per region: Spirit Spring, Herb Valley, Back Alleys and Ancient Cave are now anchor places (intro event/flavor split to ART-006b/c). |
| UI-006 | | HUD cues: the age line turns orange/red with "(N years left)" when 15%/5% (or 3 years) of the lifespan is left; at a bottleneck the qi bar turns gold with "Bottleneck! Attempt a breakthrough at a meditation spot (N% chance)". |
| UI-003 | | Help screen (pause menu > Help): Controls page generated from InputConfig (keyboard + gamepad), plus guide pages from data/help.json (GameData.help_pages, validated). |
| UI-002 | | Message log history screen (L / Select): last 200 messages grouped by date with category filters (EventBus.history), right-stick/PgUp-PgDn scrolling; cleared on new/loaded sessions. |
| DAO-001 | | Dao insights: data/dao.json (6 insights), CharacterData.dao, Dao system (levels, Comprehension checks, technique and breakthrough bonuses), dao_insight effect key + 2 encounters, insight progress from practice, GameState.contemplate_dao. |
| TRIB-001b | | Tribulation screen: a "prepare" warning before a tribulation breakthrough (waves, heart demon, expected damage vs health + shield talismans) and a wave-by-wave sequence with a health bar and outcome (EventBus.tribulation_endured). |
| CM-001b | | Techniques screen shows cultivation methods in their own section: main method marked, rate/realm cap, "Set as main method" (takes method_switch_days). |
| W-003b | | Dialogue window: HUD modal (DialogueWindow) renders GameState.dialogue_view(), locked choices show their reason, gamepad focus, Esc ends the talk. |
| LIFE-001f | | Evil artifacts can be bought: items.json `restricted_tags` (demonic) are only sold by merchants that stock that tag, merchant `min_alignment`/`max_alignment` gate (Items.merchant_sells/check_merchant), Shadow Curio Den in Fallen Star Market for the wicked, prices for the 3 lifespan-drain artifacts. |
| G-007c | | NPCs get hurt (injuries.json `npc_mishap`, monthly for adults) and heal over time; Medicine.treat_npc / GameState.treat_npc heal their worst injury for Doctor xp, alignment and favor. |
| G-009 | | Sect reputation: Reputation system, CharacterData.reputation, witnessed deeds move reputation per sect deed_scale, min_join gating, faction merchant price tiers, mission and leave-sect reputation. |
| G-010 | | Cave abodes: regions.json region `abodes` (cost, min_realm, qi_density, storage_slots, anchor_id), Abodes system, CharacterData.abode/abode_storage, GameState.claim_abode (auto-binds the anchor if a slot is free)/cultivate_in_seclusion/store_in_abode/retrieve_from_abode. Waterfall Cave (Misty Forest) and Cloud-Piercing Grotto (Azure Peak). UI → G-010b. |
| ART-002 | | Artifact functions framework: data/artifact.json `energy` + `functions` (realm/energy/flag unlocks), ArtifactFunctions, GameState.feed_artifact/unlock_artifact_function, first function Storage Space (store_in_artifact/retrieve_from_artifact, kept through death). UI → ART-002b. |
| FAM-002h | | Befriending NPCs without dialogue: GameState.chat (favor up to the courtship threshold, Charisma-scaled) and GameState.give_gift (favor from item price, capped below proposal), rules in data/family.json `acquaintance` (UI → FAM-002i). |
| QA-005 | | Family edge cases (tests/unit/test_family_edge_cases.gd): a pregnant NPC who dies now loses the pregnancy and the news says so (it used to stay pregnant forever, silently); posthumous births, respawn while pregnant and save/load mid-pregnancy verified. Divorce does not exist yet, so it isn't covered. |
| QA-002 | | End-to-end life test (tests/unit/test_full_life.gd): Qi Refining, sect, profession, alchemy, gear, artifact respawn, courtship, marriage, a child, save/load round trip. Favor with generated NPCs is still seeded by hand (FAM-002h). |
| QA-20261003-7 | | The player's own adult children and grandchildren counted as courtship candidates in Npcs.ensure_eligible, so a home region with grown kin of each gender stopped spawning real candidates. ensure_eligible takes an exclude list; GameState passes Children.descendants(player). Test in test_eligible_npcs.gd. |
| QA-20261003-6 | | Training.give let the player hand a qi or breakthrough pill to a rootless or too-young child, consuming it for qi they can never use; Training.check_give now refuses with a reason (healing pills still work for any child). Test in test_training.gd. |
| QA-20261003-2 | | News about the player's generated children/parents (e.g. a child dying of old age) was dropped as stranger noise; Npcs.is_newsworthy + tests. |
| C-006 | | 3 named NPCs with dialogue: Hua Qingyi (wandering alchemist, Fallen Star Market), Xue Yao (Blood Lotus disciple, Misty Forest), Hermit Gu (dying retired Azure Cloud elder, Azure Peak), with righteous/neutral/demonic branches and favor-gated rewards. |
| C-007 | | Higher-grade herbs and ores: 6 Foundation/Core herbs + 2 ores, Cloud-Sea Orchid Terraces (Azure Peak) and Meteor Crater Field (Fallen Star Market) gather sites, 6 realm-gated herb encounters, 3 alchemy recipes (Cloud-Mist Qi, Soul Nourishing, Earth Marrow Essence pills) with scrolls. |
| C-008 | | Deeds expansion: 12 deeds in 4 new contexts with deed givers (Hooded Stranger well-poisoner in Qingshi, Wounded Sect Disciple in Misty Forest, Street Child in Fallen Star Market, Bandit Camp on Azure Peak), each with righteous/neutral/demonic options; test that every deed context has a giver and both moral sides. |
| QA-007 | | Combat balance sim (tests/sim/simulate_combat.gd + combat_balance.gd): typical/bare player win rates vs every enemy where it first appears; guard test that no forced fight is unbeatable; fixed Purge a Demonic Cultivator opening at Qi Refining (0% win, lethal). |
| G-007b | | Clinic place type (Village Clinic, Hall of Gentle Hands Clinic): treat patients, treat own injuries, pay the doctor. |
| W-004d | | Encounter choice window (EncounterWindow): choices with lock reasons, gamepad focus, "Walk away" (GameState.dismiss_encounter) when every choice is locked. |
| FAM-012 | | Name pools: names.json grown to 126 surnames (incl. compound clan names like Zhuge, Dugu, Nangong) and 258 given names (131 male, 127 female). Rest split to FAM-012b. |
| C-003 | | Techniques expansion: 13 combat/body techniques (Qi Refining, Foundation, Core Formation; all 5 elements plus 3 demonic arts) with manuals sold in shops or found through 12 exploration encounters, each demonic find paired with a righteous alternative. |
| C-002 | | Enemies expansion: 12 Foundation/Core Formation enemies (beasts dropping herbs/ores, sword madman, Blood Lotus executioner/elder, a non-lethal righteous enforcer whose defeat costs alignment, corpse puppet, ghost king) in 12 realm-gated encounters. |
| FAM-004 | | Training descendants: data/family.json `training` assignments (cultivate/profession/technique) paid monthly in spirit stones, Training system, CharacterData.training, GameState.assign_training/clear_training/teach_technique/give_to_child. UI → FAM-004b. |
| FAM-005 | | Found a clan: data/family.json `clan` (min realm, cost, ranks Patriarch/Matriarch > Elder > Core > Outer, recruit rules), ClanData saved in GameState, Clans system, GameState.found_clan/recruit_to_clan/set_clan_rank/deposit_to_clan; spouses and descendants join automatically. Estate requirement → FAM-005c, UI → FAM-005b. |
| FAM-007 | | Bloodlines: data/bloodlines.json (Azure Dragon, Vermilion Phoenix, White Tiger, Black Tortoise), inherited at birth (one/both-parent odds, rare spontaneous), dormant until awaken_realm, then qi/breakthrough/combat bonuses; CharacterData.bloodline(_awakened), npcs.json `bloodline`. UI → FAM-007b, content → FAM-007c. |
| G-008b | | Sect mission board (MissionBoard screen from the sect hall): kind, days, hand-in items have/need, enemy danger, rewards, cooldowns, check_mission reasons, Take mission. |
| UI-LEAK-001 | | UIStyle.panel_style() replaces the leaked temporary PanelContainer in every HUD screen; tests/unit/test_ui_style.gd checks screens leave no orphan nodes. |
| QA-20261003-5 | | A widowed NPC still pregnant by her late husband who married the player had her pregnancy advanced twice per day (NpcFamilies + GameState._advance_pregnancies); GameState now only advances spouses carrying the player's child. tests/unit/test_widow_pregnancy.gd. |
| ART-005 | | Respawn screen: after an artifact respawn the player chooses which bound anchor to awaken at (CreationArtifact.respawn_choices, GameState.pending_respawn/choose_respawn_anchor) and appears beside it; anchor places show a diamond marker (bound / respawn point). Artifact screen split to ART-005b. |
| QA-20261003-3 | | Close kin (parent/child, grandparent/grandchild, half-siblings) can't court or marry (Family.is_close_kin); the player could marry their own grown child. |
| F-005c | | Balance sim "real" profile (best reachable spot, sect bonus, alchemist income, breakthrough pills) and Heavenly Root breakdown; findings → F-005d. |
| QA-20261003-4 | | Guard tests: every CharacterData field is in to_dict() and survives a JSON save (catches fields new agents forget to save). |
| CM-001 | | Cultivation methods: techniques.json `kind: "method"` (qi_rate, max_realm cap, element affinity), one active CharacterData.main_method, starter_method at x1.0, GameState.set_main_method; Verdant Spring Method as the first method. |
| TRIB-001 | | Heavenly Tribulations: realms.json `tribulation` (Core Formation+) lightning waves resisted by defense/HP, shield talismans absorb, heart-demon wave for demonic cultivators; failure injures, the final wave kills (artifact respawn); NPCs can perish too. |
| G-004c | | Higher-grade equipment: Profound Iron / Dragon-Blood Gold ores, 4 new forge recipes with manuals, Heavenforge Smithy in Fallen Star Market, equipment encounters. |
| LIFE-001e | | Evil artifacts obtainable: Blood-Drinker Saber (wild), Corpse-Silk Burial Armor and Myriad Souls Banner (ruins), once per life, each with a righteous destroy alternative. |
| FAM-002f | | Generated NPCs placed in the world: regions.json `npc_spots`, Npcs.generated_in_region/spot_positions/world_title/describe, gender colors, "Look" option. |
| FAM-002e | | Dual cultivation entries at meditation spots for living spouses in the region (Family.spouses_in_region), with bonus % and disabled reasons. |
| FAM-001b | | Family on the character sheet: Family.describe_links (spouses with rank, children, parents, deceased), gender/family header, one-time gender picker (GameState.choose_gender). |
| W-004c | | Encounter choices: encounters.json `choices` and `requires_flag`, Exploration.check_choice/choices/resolve_choice, GameState.encounter_choices/choose_encounter. |
| G-008 | | Sect missions part 1: data/sect_missions.json, Sects.available_missions/check_mission/complete_mission, CharacterData.mission_cooldowns, GameState.take_mission. |
| FAM-002g | | Widowed spouses: dead spouses stay in family history but free their rank slot (Family.living_spouses/is_living, `people` param); widowed NPCs can remarry. |
| G-002g | | Crafting screen polish: x5 batch crafting (GameState.refine_batch), carried recipe scrolls listed with a Study button (Alchemy.scroll_recipes). |
| G-005b | | Combat talismans: strike/shield/escape talismans readied for fights (CombatTalismans), GameState.ready_talisman/unready_talisman. |
| FAM-003 | | Children part 1: conception, per-carrier pregnancy, birth with inherited roots/attributes, birth_rank, GameState.try_for_child. |
| LIFE-001d | | 3 more forbidden secret arts (Blood Shadow Flight, Ten-Thousand Bones Armor, Heaven-Devouring Burst) with manuals and righteous sealing alternatives. |
| FAM-002c | | Eligible generated NPCs per region (Npcs.ensure_eligible), proud flag. |
| FAM-002b | | Dual cultivation (Family.dual_multiplier, GameState.dual_cultivate), spouse favor over time. |
| QA-20261003-1 | | Evil-weapon drain in fight_enemy fixed for violent death; integration tests. Widowed-spouse observation → FAM-002g. |
| G-002b | | Generic CraftingScreen for alchemy/forge/talismans from the workshop. |
| G-005 | | Talismans part 1: inscribing, `buff` effect key, Blank Talisman Paper, 4 buff talismans. |
| F-005b | | Lifespan balance: realms.json tuning, Cultivation.expected_realm_years, lifespan-gain data rule. |
| G-002f | | Core Forming recipe scroll as Foundation+ ruins loot (3 alignment variants). |
| FAM-002 | | Courtship and marriage core (data/family.json, Family, GameState.court/propose). |
| LIFE-001c | | Evil artifact weapons: `lifespan_drain` equip key, Blood-Drinker Saber (not yet obtainable → LIFE-001e). |
| ART-001b | | Artifact lives/anchors/recharge on the character sheet. |
| F-005 | | Balance sim script tests/sim/simulate_life.gd. |
| G-004 | | Blacksmithing core: Equipment, weapon/armor slots, 4 forge recipes. |
| FAM-001 | | Character identity (gender, names, family links) and generated NPCs (Names, Npcs.spawn). |
| G-002d | | 6 more alchemy recipes and pills with scrolls. |
| LIFE-001b | | Temporary combat buffs (Buffs) and the Blood Demon Rage secret art. |
| G-002e | | Pill quality: great successes yield higher-grade pills. |
| G-002c | | Recipe learning from scrolls (learn_recipe effect). |
| G-002 | | Alchemy crafting core (data/recipes.json, Alchemy, GameState.refine). |
| LIFE-001 | | Lifespan as a resource: burn/extend lifespan, effect keys, Blood Essence Burning Pill, Longevity Pill. |
| ART-001 | | Creation Artifact respawn core: lives, anchors, recharge, GameState._die_violently. |
| G-001b | | Injuries on the character sheet and a HUD indicator. |
| G-001 | | Injuries from breakthroughs and defeats (data/injuries.json, Injuries). |
| G-007 | | Doctor/Medicine core: treat own injuries, clinic, treat patients (UI → G-007b). |
| W-004b | | 22 more encounters (now 42+): alignment fortunes, realm-gated foes, NPC cameos. |
| F-001 | | GameState integration tests for sect, shop, items, professions. |
| F-002 | | Pause menu on Esc. |
| F-003 | | Breakthrough banner feedback. |
| F-004 | | Multiple save slots with metadata. |
| F-004b | | Load screen in main menu and pause menu. |
| F-006 | | Settings: window mode, UI scale, volume buses. |
| G-003 | | Herbs/ores (12 items, tags herb/ore), gather place type + gathering spots, Herb & Ore Stall that buys back at half price. |
| W-001 | | Regions and travel: 4 data-driven regions (data/regions.json), world scene built per region, routes with days and realm gates (Exploration). |
| W-004 | | Random encounters (data/encounters.json): tags, realm gates, Fortune-weighted, deadly lethal foes are evaded, combat via GameState.fight. |
| W-002 | | NPC model: 5 named NPCs (data/npcs.json) age, cultivate monthly, break through and die; saved in GameState.npcs with per-NPC favor. |
| W-003 | | Dialogue rules + data (src/core/systems/dialogue.gd, data/dialogue/*.json): entry conditions, hidden/locked choices, effects, favor, time. Inline choice-menu fallback. |
| F-000 | | Project foundation: data-driven core systems, autoloads, village slice, save/load, tests, tooling. |
| QA-011 | qa | Superseded by QA-019 (the P0 UI it was to review merged long ago; QA-015 fuzz covers every menu). |
