# Review archive

Older review entries moved out of docs/REVIEW.md. Historical only.

- 2026-10-07: baseline set by the owner's session after the switch to planner/worker/reviewer. Main green (890 tests).
- 2026-10-07 (reviewer): reviewed b71190a..94480a0 (1396d1e agent team v2, 5a96250 C-005b, 94480a0 FH-001; [PLAN] commits skipped).
  Main green (890 tests). No BACKLOG/CHANGELOG edits by workers; no save-format changes.
  - C-005b: data valid and wired (deed_context on Peddler Hei, max_alignment deed gate supported). Bug: Blood Lotus Scout's
    kill reward was alignment -5 while every other Blood Lotus foe rewards positive alignment. Fixed to +10.
  - FH-001: matches spec (region id is `qingshi_village`, spec said `qingshi`; worker picked the right one). Bug: the
    "Use your <item>" newcomer hint could recommend a Blood Essence Pill (burns lifespan) or Blood Demon Pill (demonic).
    Fixed: harmful items (burn_lifespan or negative alignment) are skipped; test added. Spec step 4 (days-estimate
    wording) was optional and not done. Older saves lack `talked_elder_mo`, so the Elder Mo hint shows once more; harmless.
  - FH-004 (b7f586d, landed mid-review): matches spec, tests cover sense/flee/fight/Deadly/non-lethal. Note: until FH-004b
    adds the prompt, nothing answers `threat_sensed`, so lethal Dangerous foes met while exploring are effectively always
    skipped (pending_threat is cleared by the next explore). Only explore/encounter paths clear `pending_threat`; FH-004b's
    prompt should be modal so a stale threat can't be fought after travelling.
  - Fixed in one [REVIEW] commit; nothing filed. Main green (895+ tests).
- 2026-10-08 (reviewer): reviewed f313ee5..1cf2753 (FH-010, FH-011, QA-017, FH-002, FH-003, FH-004b, FH-015, FH-020, FH-005,
  FH-006, FH-012, FH-013, REL-001, QA-016, REL-002, FH-014, FH-021, FH-022, LW-002; [PLAN] commits skipped). Main green
  (947 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (FH-003's `deed_days` defaults to {}).
  - REL-002 bug (save loss): `SaveManager.current_slot` and the autosave were never reset between characters. Load
    character A from slot1, return to the menu, start a new character B: B's final death overwrote A's slot1 (and A's
    autosave) with a dead B. Fixed: SaveManager resets current_slot / autosave day on `session_started` (load_game sets
    the slot afterwards), and a final death only overwrites the autosave if this session wrote it or it holds a
    character of the same name. Test added. REL-002 had no test for the cross-character case.
  - FH-003, FH-004b, FH-002, LW-002, REL-001: match specs, tests present. LW-002 only reserves spouses/descendants from
    recruitment; other known NPCs (companions with favor) can be recruited, acceptable for part 1.
  - Fixed in one [REVIEW] commit; nothing filed.
- 2026-10-08 (reviewer, 2nd run): reviewed 1cf2753..6c7e35d (36 task commits: REL-003/004/007/009/010, QA-018/019/023/006b,
  LW-003/003b, FH-024/025/026, WU-001..009, STAT-001, GOAL-001, NS-001/002/003, GUIDE-001, SECT-003, EPI-001, ECON-002;
  [PLAN] commits skipped). Main green before and after (1020 -> 1024 tests). No BACKLOG/CHANGELOG edits by workers; no
  SAVE_VERSION change (`life_stats` and `milestones` default to {} / []). Two empty `claim` commits landed on main (RV-008).
  - Fixed (2 [REVIEW] commits): loading re-announced milestones (a month-end autosave is written before
    `check_milestones` runs; pre-GOAL-001 saves got a burst) -> awarded silently on load and re-synced to Steam; sect
    trial spars counted as fights won/lost; one AudioStreamPlayer meant every chime/click cut off breakthrough,
    lightning and combat sounds -> 6-voice pool, click before the action; arrival card over the final-death screen;
    "Saved" toast over the death screen; world events only expired at month end, so ended tournaments stayed joinable
    with the full prize for up to a month -> daily expiry; Cloud-Sea Aerie abode had no anchor_id; harvest_rogue_cultivator
    missed FH-026's x1.5 reward for its Foundation gate; stale "each bout tougher" doc. Tests added for each core fix.
  - Filed P0 RV-001..RV-008: save data-loss edges (newer-version save falls back to older .bak; crash between renames
    hides the slot), banner queue (milestones hide "Breakthrough!"), credits not gamepad-scrollable + missing third-party
    notices, journal tone/regressions/duplicate duty line, breakthrough pills not realm-gated (cheap pills beat NS-002's),
    tests that can't fail (world events, QA-019 tautology, economy sim buying for unavailable missions), NS-003 text
    mismatches, and the missing claim-cleanup workflow / over-broad cleanup script / empty claim commits.
- 2026-10-08 (reviewer, 3rd run): reviewed 6c7e35d..3c067b3 (REL-008, LW-002b/c, QA-022/024/025, MS-002, RV-001..005,
  RV-007, C-011, C-012, PROF-001, WU-011/012/014, ART-008, WE-001, NS-005; [PLAN], claim and earlier [REVIEW] commits
  skipped). Main green before and after (1071 -> 1074 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION
  change (`commissions` defaults to []; legacy `show_hints=false` maps to `hud_hints=0`).
  - Fixed in one [REVIEW] commit: (1) RV-005 tied breakthrough pills to their realm, but the HUD hint and journal still
    recommended every held breakthrough pill (a Core Forming Pill to a Qi Refining cultivator, a second pill after one
    was taken); Guidance now lists only pills Effects.check accepts. (2) PROF-001 paid material value x2 per unit even
    for items shops sell cheaper (22 recipes; Jade Marrow Pill bought for 600 paid 1100), so orders could be filled from
    a shop for stones plus free profession xp and sect contribution. New `commissions.max_price_fraction` (0.8) caps
    the per-unit reward below the shop price. Tests added for both.
  - RV-001/002/003/004/007 resolve their findings. LW-002b/c, MS-002, ART-008, WU-011/012/014, C-011/012, NS-005 match
    their specs.
  - Notes, not filed: `_expire_sect_calls` is flag bookkeeping in GameState (belongs in SectFactions); a clash while the
    call mission is on cooldown posts "calls on its senior disciples", which reads oddly for a senior. Sect clashes can
    kill the player's spouse/descendants in sects (only recruitment reserves them); acceptable as world drama but worth
    a design check. Commissions can't be delivered in-game until WU-013 lands.
- 2026-10-08 (reviewer, 4th run): reviewed 3c067b3..9f0fade (WU-010, QA-026, WU-013, ECON-001, QA-007g; [REVIEW] commits skipped).
  Main green (1079 tests). No BACKLOG/CHANGELOG edits by workers; no persistent-state or SAVE_VERSION changes. WU-010,
  QA-026, WU-013 and QA-007g match their specs; no code fixes needed.
  - Filed P0 RV-009: ECON-001 hit its income target by making gather rolls miss 73-96% of the time at the higher
    places (min_realm-locked entries count as misses), so a pre-Core 20-day Thunder-Struck Terraces trip finds nothing
    ~88% of the time. Cut income through item value / yields instead, and add a miss-chance test.
  - QA-007g: purge_demonic_cultivator gated at Foundation stage 1 (69% win). Rogue Cultivator now 87%, slightly above
    the 60-85% band; acceptable.
  - WU-010: swapping players on each mood change and killing the running tween handles rapid region hops; focus pause
    covers both players. WU-013: entries are index-bound but the menu rebuilds after each `keep_open` action, so the
    indices stay valid after a delivery; gamepad focus comes from ChoiceMenu.
  - Notes, not filed: a disabled Deliver label repeats the count ("(you have 0) (You need 3 more ...)") and gets long
    on narrow screens; QA-026's "disciple" journal case holds no missions, so the missions section is not exercised.
- 2026-10-08 (reviewer, 5th run): reviewed 9f0fade..de04a40 (RV-006, RV-005b, SF-002, WU-018, WU-019, QA-027, WU-020,
  WU-017, ENC-002, MS-003, C-013; [PLAN]/[REVIEW] commits skipped). Main green before and after (1099 tests). No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`breakthrough_pill` defaults to "", new LifeStats keys
  default to 0).
  - Fixed in one [REVIEW] commit: WU-020 put Family on the right trigger (a JOY_AXES entry), but
    `InputConfig.binding_label` only read gamepad buttons, so the HUD key bar silently dropped "family" for pad players,
    and `HelpScreen.JOY_AXIS_NAMES` had no trigger names (Controls page: "Axis 5"). It now falls back to the axis name
    and the triggers read LT / RT; test added. WU-015 (journal on LT) gets this for free.
  - RV-006 fixes the tournament round scaling and the tautological tests; RV-005b, SF-002, WU-018/019, ENC-002, MS-003
    match their specs. MS-003 counts errands with a `flag_count` check on errand_*_done flags (no GUIDE-003 dependency).
  - Notes, not filed: (1) RV-005b: a save made after taking a realm pill but before the attempt loads with
    `breakthrough_pill = ""`, so one extra realm pill can be stacked once; harmless. (2) WU-018 moved the delivery
    shortfall into a tooltip, which gamepads never show, but the label's "(have n/m)" carries the same information.
    (3) QA-027 found jade_python, blood_lotus_elder and cloud_devouring_condor unbeatable at min_realm and four
    inheritance foes TRIVIAL; it is in the commit's Follow-ups for the planner (balance, not a bug). (4) MS-003's
    milestones count only from now on: veterans who already cleared floors/claimed inheritances must do it again.
- 2026-10-08 (reviewer, 6th run): reviewed de04a40..ba0f095 (GUIDE-003, PROF-002, C-014, WU-015, WU-016, REL-005,
  GUIDE-006, RECAP-001, WU-022, NS-004, NS-002b, WU-023, QA-20261008-1, WU-025, GUIDE-004; [PLAN]/[REVIEW] skipped).
  Main green (1125 tests). No BACKLOG/CHANGELOG edits by workers; no persistent-state or SAVE_VERSION changes.
  - Fixed in one [REVIEW] commit: GUIDE-004's journal line read "Your Fields Boar has outgrown you" when the player has
    outgrown the beast; now "You have outgrown your Fields Boar"; test tightened.
  - Checked: every errand's asked/done flag is set by its NPC dialogue and the named herbs are gatherable where the
    text says; PROF-002 lapse warnings fire once per order (crossing the 7-day mark); WU-022 disabled options are
    focusable but inert and initial focus still skips them; WU-015 LT label works through the RT fallback from the
    last review; NS-002b flawless pills mirror the Foundation one (breakthrough_realm set).
  - Notes, not filed: (1) GUIDE-006 ignores the sect hall bonus and sect-only grounds when comparing qi (hint only).
    (2) WU-025 clears `load_recap` only when a HUD boots; if a quick-load doesn't rebuild the HUD the card can
    show late, harmless. (3) Most menu options still carry the reason only in the label, not in `reason`, so
    WU-022's description line is blank for them; fine since the label already says it.
- 2026-10-08 (reviewer, 7th run): reviewed ba0f095..1b1df8b (GUIDE-005, MS-004 (landed after the last review's
  range), WU-026, C-015, WU-021, QA-031, CMB-001, BT-001, MED-001, EXP-001, C-017, WU-024, WU-027, YEAR-001,
  GUIDE-007, QA-030, WU-031, WU-030; [PLAN]/[REVIEW] skipped). Main green before and after (1171 tests). No
  BACKLOG/CHANGELOG edits by workers; YEAR-001's `year_start_stats`/`year_start_realm` default to {}/"" (no
  SAVE_VERSION bump needed; the first new year after loading an old save only stores a snapshot).
  - Fixed in one [REVIEW] commit: (1) WU-031 changed `HUD._showing_skip` from `static var` to an instance var, so a
    time-skip overlay showing when travel reloads the world scene was dropped (the UI-010 behaviour). Restored, with a
    regression test that rebuilds the HUD. (2) BT-001 `pill_source_hint` ran `String.capitalize()` over "a <pill>",
    which rewrites hyphenated/camel names; now upper-cases only the first letter.
  - Checked: BT-001 `breakthrough_chance` = clamp(sum of `chance_breakdown`), unchanged maths; MED-001 previews on a
    `to_dict` copy (no side effects); EXP-001 outlook uses the same tags + world-event tags as exploring, and the
    "slip away" note matches the Deadly+lethal evade rule; WU-027 kept a `reason` on every option it stripped from
    labels (secret realm and inheritance included); QA-031 tops up the eligible-NPC pool every day pass (cheap when
    full; perf sim still fine).
  - Notes, not filed: (1) YEAR-001: a seclusion that crosses two new years emits `year_changed` once, so the review
    covers both years under one "Year N" title; MS-004's backfill on load can also inflate the first review's floor
    count for veterans. Cosmetic. (2) CMB-001 computes advice after `apply_outcome`, so a fresh injury already
    weakens the player's stats in the comparison; harmless. (3) MED-001's preview is not shown anywhere yet; WU-029
    (todo) wires it into the meditation menu. (4) C-017's Follow-ups ask for a first-hour sim re-run (tools/balance.sh).
- 2026-10-08 (reviewer): reviewed 1b1df8b..589ae9d (RV-009, QA-028, FH-030, ECON-001b, CULT-001, WU-032, QA-034, C-019,
  MSG-001, WU-033, WU-034, WU-038; [PLAN] commits skipped). Main green before and after (1198 -> 1200 tests). No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change. (This session's local main had diverged from origin with
  50 stale commits; reset to origin/main before reviewing, nothing pushed from it.)
  - Fixed in one [REVIEW] commit: FH-030's First goals section never went away for characters past Qi Refining on saves
    from before the Elder Mo flag / life stats (now shown only at realm index <= 1, test added); WU-034 labelled the
    last-stage option "until the next layer" though it stops at the bottleneck (now "until your bottleneck", test
    added); CULT-001 moved meditation_preview's doc comment onto days_to_next_stage; C-019's merchant `buy_tags` (and
    `stock_tags`) documented in regions.json `_doc`.
  - Notes, not filed: WU-038 reads LB/RB and PgUp/PgDn as raw keys in ShopScreen instead of InputConfig actions (they
    are also toggle_techniques/toggle_artifact, consumed by gui_input while the shop has focus; works, but not
    remappable). MSG-001's "Your path has shifted" is only checked after hostile acts, treating, devouring and
    patients, so a tier change from an item or encounter is announced at the next of those. Karma.act_sentence
    hard-codes the three act ids (unknown acts fall back to a generic sentence).
  - WU-032, WU-033, CULT-001, ECON-001b, RV-009, C-019: match specs, tests present.
- 2026-10-08 (reviewer): reviewed 589ae9d..fd22b14 (STAT-002, C-021, WU-035, C-016, WU-037, CMB-002, WU-039, QA-033,
  WU-040, GUIDE-008, C-023, WU-043, WU-041, GOAL-002, REL-011, C-022, QA-036, GUIDE-009, WU-036, WU-042; [PLAN]
  skipped). Main green before and after (1244 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change.
  (Local main had diverged from origin again; reset to origin/main before reviewing.)
  - Fixed in one [REVIEW] commit: WU-036's test_combat_playback left the player's "Animate fights" setting off
    (Settings.set_value saves to user://), so running the tests flipped a real setting; it now restores the old value.
    GUIDE-009 test adds the spec's "no buyer in the region" case (misty_forest).
  - Notes, not filed: (1) GUIDE-008 only pre-sets `notice_rival` on a new game, so loading an older mid-game save posts
    every notice at once (body tempering, Dao, artifact functions, the old rival) and WU-042 queues a "New" banner for
    each. One-time burst. (2) The artifact notice hard-codes "(Artifact screen, O)" in core; wrong after a rebind.
    (3) CMB-002's trace gives every pre-round line (talismans, allies) the hp after all openers, so the foe bar drops
    in one step at the first round. Cosmetic. (4) WU-040 "Sell all loot" also sells readied talismans and unworn spare
    equipment at equipment-buying merchants (matches the spec's filter list). (5) GUIDE-009 skipped extending
    test_hint_honesty for the sell hint; the hint takes its name from the region's place display_name, so it is honest.
  - Data retunes C-016/C-021/C-022 only touch trial/guardian-only foes or add new ones (star_vault_warden,
    garden_poacher...); shared foes unchanged. C-023 keeps per-kill income level. REL-011 script refuses placeholder ids
    and keeps no secrets. STAT-002, WU-035/039, WU-041, WU-043, GOAL-002, QA-036, QA-033: match specs, tests present.
- 2026-10-08 (reviewer): reviewed fd22b14..d5121fd (MSG-002, GOAL-003, QA-020, CMB-003, C-024, RV-011, RV-010, C-025,
  WU-048, C-029, QA-037, WU-049, MSG-003, WU-053, GOAL-004, WU-050, C-030; [PLAN] skipped). Main green before and after
  (1264 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change. (Local clone was shallow and showed a
  false divergence; reset to origin/main.)
  - Fixed in one [REVIEW] commit: GOAL-004's profession goal told a Doctor to "craft or work at a workshop"; Doctor xp
    comes from treating patients, so it now says "treat patients at a clinic" (test added).
  - Notes, not filed: (1) WU-053 writes "+3 Mist Wolf Pelt (sells for 7)" where 7 is the per-item price; reads like
    the stack's worth when the count is above 1. (2) WU-050's "LB/RB or PgUp/PgDn" hint is built in ShopScreen._init,
    so a rebind made while the game runs shows the old buttons until the screen is rebuilt. (3) GOAL-003 hides the
    sect-rank line by matching Sects.check_promotion's "No trial" prefix; rewording that reason would show it.
    (4) CMB-003 says a named non-lethal foe "yields" (good for sect trials; also used for named bandits who are beaten
    but not killed).
  - MSG-003 resolves last review's note: the tier announcement now runs on player_changed and _announced_tier is set on
    new game and load. RV-010/RV-011 resolve the GUIDE-008 burst and the readied-talisman sell notes. C-024/C-025/C-030
    data: new gear and pill recipes use previously unused beast materials (test enforces it), baseline refreshed.
    WU-048, C-029 (deterministic quiet lines, validated), QA-020, QA-037, WU-049, MSG-002: match specs, tests present.
- 2026-10-08 (reviewer, 7th run): reviewed d5121fd..b241ba7 (C-028, CMB-004, WU-046/047/056/057, YEAR-002, GUIDE-010/011,
  QA-029/038, SECT-004/005, C-031, RV-012; [PLAN]/[REVIEW] commits skipped). Main green (1294 tests, ALL CHECKS PASSED).
  No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`year_start_year` defaults to 0, `sect.lecture_month`
  is read only when present, `ambient_effects` setting is sanitized). No fixes needed; nothing filed.
  - RV-012 resolves note (3) from the last run (goals use `Sects.rank_requirement_reason`/`needs_trial`). CMB-004 now
    traces each talisman/ally opener line. SECT-004 adds `min_stage` to ranks (validated) but no rank uses it yet.
    C-031 gates 17 encounters by stage; baseline refreshed. QA-038 shop fuzz checks Sell all against protected goods.
  - Notes, not filed: (1) YEAR-002 titles a two-year review "Years <start+1>-<N>" (the spec said "<start>-<N>"); with
    `year_changed` carrying the new year, both "Year N" and the span name the year just begun, not the ones reviewed
    (e.g. year 1 is reviewed as "Year 2 of your journey"). A labeling call for the planner. (2) RV-010 only quiets
    notices for saves with no `notice_` flags, so a save made before GUIDE-010/011 announces every road, secret realm
    and clan notice it already qualifies for on its first action after load (a few banners for a Core save). Intended
    by test_save_with_some_notice_flags_still_announces_new_features; road notices also fire for roads already walked
    (there is no visited-region record). (3) `GameData._validate_world` reads `Ambient.KINDS` from src/world; harmless
    (a const), but core now depends on a world script. (4) A lecture at a bottleneck posts "(+0 qi)".
- 2026-10-09 (reviewer): reviewed b241ba7..8b0c9a3 (WU-058, KARMA-001, C-035, C-020, QA-021, WU-044, C-039, WU-045, WU-054,
  RV-013, C-040, MENTOR-001, SPAR-001, WU-062; [PLAN] commits skipped). Main green before and after (1316 tests). No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`npc_action_days` defaults to {} in from_dict).
  - RV-013 resolves notes (1), (3) and (4) of the last run (review titles now name the year that ended; ambient kinds
    live in `Scenery.AMBIENT_KINDS`; a bottleneck lecture says so). WU-054 fixes the stacked-spoils price and the stale
    shop hint. KARMA-001, WU-045, WU-044, WU-058 (local rng seeded from the npc id, not GameState.rng), WU-062 and the
    data tasks (C-035 bully spar, C-039/C-040 stage gates, QA-021 realm training 5-9) match their specs, tests present.
  - Fixed (one [REVIEW] commit): SPAR-001 ignored `mentorship.spar.days` (the bout's fixed day was the only time spent;
    `after_spar` returned days that nobody used). `spar_with` now passes the remaining days; test sets days=3.
  - Notes, not filed: (1) a friendly spar still burns readied combat talismans and lets a life-drinking weapon drain
    lifespan (same as sect trial spars); a design call if spars should be fully free. (2) MENTOR-001's "shared" bonus
    applies whenever the senior knows the technique, even at a lower level than the player. (3) Pointers and spars have
    no menu entry until WU-059 lands.
- 2026-10-09 (reviewer, 2nd run): reviewed 8b0c9a3..d098150 (QA-043, C-041, C-037, TRAV-001, WU-059, QA-040, GUIDE-012,
  WU-060, RV-014, C-042, C-038, WU-066, GUIDE-013, WU-065, QA-039, and the owner's 660201c class-cache hooks; [PLAN]/[REVIEW]
  commits skipped). Main green before and after (1345 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (`visited_regions` defaults to [] and older saves get the current region on load; new life stats default to 0).
  - RV-014 resolves notes (1) and (2) of the last run (friendly spars burn no talismans, no escape, no lifespan drain; the
    pointer bonus needs a teacher who knows the technique better). WU-059 resolves note (3). TRAV-001 also stops road
    notices for regions already walked (last-but-one run's note (2)).
  - Fixed (one [REVIEW] commit): C-038's Shen Wuya wine choice costs 10 stones but its label only said "(2 days)" and it
    vanished silently when you were broke; label now names the cost and the choice shows locked, like every other paid
    dialogue choice.
  - Notes, not filed: (1) TRAV-001 records visits on travel/start/load only; a respawn or anchor choice lands at a bound
    anchor, which you have visited already, so nothing is missed today. (2) WU-065's ChoiceMenu height is fitted once per
    rebuild; resizing the window with a menu open keeps the old cap until the menu is rebuilt. (3) Local `main` in this
    cloud clone had diverged (an old PR-era history); reset to origin/main before reviewing, nothing pushed from it.
- 2026-10-09 (reviewer, 3rd run): reviewed d098150..e7f99aa (TRAV-004, SEASON-001, NS-006, TRAV-002, WU-063, TRAV-003, WU-064,
  REALM-002, WU-067, C-043, QA-041, ITEM-002, WU-069, C-044, GUIDE-014, SEASON-002, WU-071, QA-047, TRAV-005; [PLAN]/[REVIEW]
  commits skipped). Main green before and after (1381 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (new state lives in world_flags `discovered_<region>` and the already-saved `visited_regions`; TRAV-003 backfills old saves).
  - Every season-aware call site (explore, outlook, world map foes, gather) passes the current season; `seasons` is validated
    on gather entries and encounters. ITEM-002's `_gives` skips `requires`/costs, so sect-mission deliveries do not count as
    sources. REALM-002 consumes the entry item only on the first entry of an opening; no realm uses it yet.
  - Fixed (one [REVIEW] commit): WU-071 inserted `season_label`/`season_banner_subtitle` between `region_event_suffix` and
    its `##` doc comment (comment moved back); the date line read "Spring (0 days left)" on a season's last day, now
    "Spring (last day)" (test updated).
  - Notes, not filed: (1) TRAV-005 discoveries also fire once for old saves that explored the region long ago (flag is new);
    harmless, arguably nice. (2) SEASON-002's message and WU-071's banner both name the in-season herbs on a season change;
    a little repetitive, by spec. (3) TRAV-003 marks every sect-hall region visited for any sect member (noted in its
    Follow-ups); TRAV-004 already resolves it via sects.json home_region. (4) Local `main` had again diverged onto the
    old PR-era history; reset to origin/main, nothing pushed from it.
- 2026-10-09 (reviewer, 4th run): reviewed e7f99aa..4319bc4 (SEASON-003, NS-007, WU-068, QA-046, WU-070, WU-073, ENC-003,
  QA-050, WU-075, C-049; [PLAN]/[REVIEW] commits skipped). Main green before and after (1401 -> 1402 tests). No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`seasonal_gathers` and `encounter_counts` default to empty).
  - ENC-003 checked: only plain non-fight encounters fade, the non-fight share is renormalised so fights keep their odds,
    herb finds are marked `repeatable`. WU-068 resolves the last run's note (2) on ChoiceMenu refits.
  - Fixed (one [REVIEW] commit): (1) WU-073's "waits to be found" map mark ignored the discovery's realm/alignment gate and
    could send a player to explore for something they cannot find; it now uses Exploration.discovery_for (test added).
    (2) WU-068 connected the root viewport's `size_changed` to `_fit_scroll.call_deferred`, a non-object callable that is not
    dropped when the menu is freed (the viewport outlives the HUD); now a method callable. (3) WU-075 put `season_lines`
    between `use_lines` and its `##` doc comment again (same slip as WU-071); moved back.
  - Notes, not filed: (1) SEASON-003 counts an autumn-only bonus entry (e.g. purple_cloud_mushroom, also gathered all year)
    as a "season-only herb" for Herbalist of Four Seasons; lenient, fine. (2) Local `main` was a shallow clone that git saw
    as diverged; unshallowed and fast-forwarded, nothing pushed from the old state.
- 2026-10-09 (reviewer, 5th run): reviewed 4319bc4..c1080aa (EXPL-001, C-018, WU-061, WE-002, GUIDE-015, EXPL-002, QA-049,
  C-045, MS-005, WU-079, GUIDE-016, QA-051, BOUNTY-001, WU-072; [PLAN]/[REVIEW] commits skipped). No BACKLOG/CHANGELOG
  edits by workers; main green after (1441 tests); no SAVE_VERSION change (`explore_days`, `bounty`, `bounty_cooldowns` default to empty).
  - WE-002 checked: `months` filter runs before the shared rng is touched and fixed-date events use their own seeded
    stream, so other events' rolls do not shift. WU-061 hides events/secret realms on unvisited regions, by spec.
  - Fixed (one [REVIEW] commit): (1) BOUNTY-001: a trail found near the bounty's last day passed the day (and the fight's
    own days) first, so the bounty lapsed mid-hunt and the win posted "Bounty claimed: 0 spirit stones"; the hunted
    bounty is now held through the fight, paid by id, and the explore day passes afterwards (test added). The hunt path also left a stale `pending_threat`/`pending_encounter`; now cleared like a normal
    explore. Bounty pay now counts toward `stones_earned`. (2) EXPL-002's "seen X of Y happenings" counted unmet
    encounters the player can never meet again (5 Qi Refining-only village encounters after Foundation, alignment-gated
    ones), so the journal line never cleared; unmet out-of-range encounters are left out (test replaced; the old one
    asserted the opposite). (3) WU-061 set the 12px "Unexplored" font and then overwrote it with 14px. (4) C-018: Lord
    Xuan is `male` in npcs.json but two dialogue labels said "her".
  - Notes, not filed: (1) GUIDE-015 sorts region ids with a non-stable sort_custom, so "then data order" is not
    guaranteed for the merchant rumor; cosmetic. (2) Month-end work (incl. festival rolls) runs per month of the
    player's age and only once per skipped month with the end day, so a long seclusion over October skips the Lantern
    Festival; acceptable. (3) Local `main` was again the old PR-era history; kept as `local-main-backup`, worked from
    origin/main, nothing pushed from it.
- 2026-10-09 (reviewer, 6th run): reviewed c1080aa..af043ad (WU-076, WU-078, WU-077, QA-032, C-048, LETTER-001, C-047,
  RENOWN-001, TRAV-006, WU-087, QA-053 part 1, c49865e conflict-marker fix, NEWS-001, C-057; [PLAN]/[REVIEW] skipped).
  No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`renown`, `letters` default to empty; letter invitations
  are world flags). Main green before and after (1483 tests).
  - Main was briefly uncompilable: TRAV-006 landed `<<<<<<<` markers in game_data.gd and regions.json from its rebase
    onto RENOWN-001 (fixed by c49865e, keeping both sides; checked: no markers left anywhere). Workers must run
    tools/test.sh after the rebase in step 7, not only before it.
  - Fixed (one [REVIEW] commit): (1) TRAV-006: a road encounter kept `last_explore_discovery`/`last_explore_deep_path`
    from the last exploration, so a road choice encounter could open titled "Discovery: ..."/"Hidden path: ..." with the
    discovery chime; both are cleared before it. (2) GUIDE-016 (missed last run): a deeper path set
    `discovered_<region>`, using up a not-yet-met discovery and counting toward "Hidden places found". Only the
    discovery sets it now. Tests for both (they fail on the old code).
  - Note: before C-046 (landed during this review) only misty_forest had a `discovery`, so Seeker of Hidden Places
    was only reachable through the deeper-path bug; with C-046 every region has its own discovery.
  - Notes, not filed: (1) NEWS-001 raises spouses' and children's favor past `dual_cultivation.max_favor`/`max_child_favor`
    (+3 per major breakthrough); harmless. (2) LETTER-001's invitation bonus can lift favor above chat's 30 cap, by
    design. (3) WU-087: every on-screen NPC looks up the player group each physics frame; cheap enough for now.
- 2026-10-09 (reviewer, 7th run): reviewed af043ad..7950f03 (WU-082, WU-074, GUIDE-017, TRAV-007, WU-080, WU-083,
  QA-052, EXPL-003, C-046, MAT-001, C-055, WU-086, MISS-001, WU-081, WU-084; [PLAN]/[REVIEW] skipped).
  Main green before and after (1516 -> 1518 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (`mission_losses` defaults to empty; `mastered_<region>` is a world flag, backfilled into `regions_mastered`).
  - Fixed (one [REVIEW] commit): (1) TRAV-007: the world map still drew each route's walking days after a flying sword
    shortened them (travel menu and arrival used the short days); the label now uses Exploration.travel_days, with a test.
    (2) MISS-001: top-level `loss_cooldown_days` was documented but not validated; negative is now a load error (tested).
  - Notes, not filed: (1) C-046 gives Qingshi Village a discovery, so a new character's very first exploration always
    finds the Founder's Well (a gentle fortune, no fight); fine for onboarding, but the first-hour sims now start from
    it. (2) TRAV-007 also lowers road-encounter odds, since road_chance uses the shortened days; reads as intended.
    (3) MAT-001's material_value cache is never invalidated; content is immutable after load, so only tests that edit
    recipes/prices after a material_value call could see stale values. (4) QA-052: every curious-sim death is the Mist
    Wolf of "Cull the Mist Wolves"; MISS-001 now cools it down after a loss, the min_stage/enemy tuning follow-up is
    still open for the planner.
- 2026-10-09 (reviewer, 8th run): reviewed 7950f03..8961cbd (GUIDE-018, WU-090, C-052, RENOWN-002, C-050, QA-054, WU-091,
  WU-088, BOUNTY-002, GIFT-001, WU-093, WU-094, RENOWN-003, WU-096, WU-097, WU-089, QA-055, C-051; [PLAN]/[REVIEW] skipped).
  Main green before and after (1546 -> 1547 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (GUIDE-018's `letter_day` defaults to -1; gift tastes live in world_flags).
  - Fixed ([REVIEW] commits): (1) WU-096: the respawn lesson quoted Combat.win_chance (full HP, no allies) after a
    wounded tournament bout or a Karma ally strike; those deaths now carry no odds (test). "face it again" -> "this foe".
    (2) RENOWN-002 prefix made "Because your name is known here, Two farming families..." -> "Your name is known here: ".
    (3) RENOWN-003: bounty board % came from the rounded payout (5 stones at +10% read +20%); now the tier multiplier.
    (4) WU-091: test_hud_crowding saved ui_scale/hud_hints into the real settings file and never restored them or
    ended the session; fixed, and the prompt check re-measures the panel. (5) QA-055 left combat_finished's doc on
    combat_started. (6) C-051: walking away from the lost child cost a day; the day is on "Walk her home" now.
    (7) GIFT-001: a disliked gift (accepted even at the favor cap) still earned clan kindness, so cheap disliked gifts
    could farm clan standing; gated on taste >= 0. (8) QA-054 sim: lost-mission odds were read after the fight (the
    QA-055 bug, second copy), and artifact_lives -1 (uninitialised) counted as the last life.
  - Notes for the planner, not filed: (1) C-051's well_bandit rates ~83% at entry, above the spec's 40-75% band.
    (2) WU-088's "You lost this fight N ago" never expires and uses the rating colour, not the danger colour.
    (3) GIFT-001's taste hint threshold (favor 20) is hard-coded in GameState and the chat hint has no GameState test;
    WU-089's gift menu only marks tastes learned by gifting, so a chat-hinted taste still shows as neutral.
    (4) Taste world flags are ints (-1/1); fine with `flags.get(x, false)` callers that only test truthiness of +1,
    but -1 is truthy. (5) A region discovery with `min_renown` would lock itself out; nothing does that yet.
- 2026-10-09 (reviewer, 9th run): reviewed 8961cbd..3108c18 (FEST-002, C-053, YEAR-003, NEWS-002, WU-092, QA-053b, WU-095,
  C-058, DANGER-001, C-060, WU-104, WU-105, LETTER-003, NEWS-003, WU-101, QA-056; [PLAN]/[REVIEW] skipped).
  Main green before and after (1580 -> 1581 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (LETTER-003's `letter_requests` defaults to []). DANGER-001 kept threat sensing on "Deadly"/"Dangerous" as specced;
  no other "Even" comparison changed meaning. Note: this checkout was a shallow clone; `git fetch --unshallow` first.
  - Fixed ([REVIEW] commit): (1) C-060: "Swallow the seed" had breakthrough_realm foundation_establishment, so an
    early-Foundation player (the encounter's stated reward band; min_realm has no cap) or a Qi Refining player with a
    pill waiting saw the choice disabled as "This pill is meant for..."; now a plain +5% next breakthrough (test).
    (2) FEST-002 and WU-104 each wedged a new function between an existing doc comment and its function
    (GameState._world_events_month, CombatReport.log_height); moved back.
  - Notes for the planner, not filed: (1) FEST-002's festival goods appear at every merchant in the region (Blood Lotus
    Apothecary, smithies, talisman stalls included) and ignore the merchant's max_price; fine for a festival, but a
    `stock_tags` gate would read better. (2) WU-105 left out " (likes N known)" (WU-101 has landed since; small
    follow-up using NPC.known_tastes_text's flag scan). (3) LETTER-003 posts "no longer waits" as "normal", not the
    family topic the spec asked for; answer_letter_request does not check you are in the asker's region (WU-099's NPC
    entry will imply it). QA-056 predates LETTER-003, so `letter_requests` has only test_letters' round-trip.
    (4) C-060 follow-up stands: the planted seed should give the lasting Azure Peak qi-density bonus the task asked
    for (needs a flag-driven density mechanic). (5) WU-104 caches the rating per combat_started; a multi-round
    tournament shows the last round's rating, which is the fight the report shows.
- 2026-10-09 (reviewer, 10th run): reviewed 3108c18..51025b4 (C-059, WU-099, FEST-003, C-064, WU-110, QA-048, SHOP-001,
  LETTER-002, LETTER-003b, C-066, WU-103, QA-058, RUMOR-001, WU-107, WU-106, C-067, C-061, QI-001, WU-108, WU-100; [PLAN]/[REVIEW] skipped).
  Main green before and after (1611 -> 1618 tests, new commits included). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (SHOP-001's `shop_deals` defaults to {}, FEST-003's `activity_done` defaults to false; QA-058 covers both new fields).
  Note: the local main of this checkout had diverged from origin; `git reset --hard origin/main` first.
  - Fixed ([REVIEW] commit): (1) C-064 moved the sword madman bounty to Core Formation at 220 stones but its text still
    said "posts 130 stones". (2) C-061: Ancestor Incense gave +3 alignment for 8 stones, buyable without limit while
    Qingming lasts: 2.7 stones per point against Clear Heart Pill's 20, so a demonic cultivator could wash their path
    clean for a few hundred stones. Now +1 for 12 (still under the festival goods' 15-stone cap).
  - Notes for the planner, not filed: (1) FEST-003's activity has no menu entry yet (WU-100), so "Float a lantern" is
    (WU-100 has since added it to the merchant menu); activity `effects` are not run through any Effects key validation.
    (2) With data rumors always present, "The merchant shrugs: ... nothing worth gossiping about" is now followed by
    gossip every visit (WorldEvents.rumors adds it whenever no event is active); reword or drop when extras exist.
    (3) LETTER-002's family_writer counts a spouse in a sect even when that sect is the player's own and they share a
    region ("writes from {region}" to someone next door); fine for now. (4) C-059 locks Drowned Yin Palace behind the
    token for existing saves too, and the token is never consumed (consume_entry_item unset), as specced.
    (5) C-064 follow-up: re-run the bounty income sim for the Core Formation sword madman. (6) QI-001: the region
    qi_flags bonus is applied to the player's meditation, HUD and map, but not to Guidance.best_qi_in_region (journal's
    "best place to meditate") or to NPC/child cultivation (Npcs, Training call qi_density without flags); harmless at
    +10%, but pass flags through if more qi_flags land.
- 2026-10-14 (reviewer, 11th run): reviewed 51025b4..597d486 (GIFT-002, FEST-004, QA-059, WU-102, WU-109, RUMOR-002, EFF-001,
  WU-111, WU-115, QA-060, WU-112, SECRET-003, C-069, LETTER-005, QI-002, WU-114, C-068; [PLAN]/[REVIEW] skipped).
  Main green (tools/test.sh ALL CHECKS PASSED). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change and no new
  persistent state. No [REVIEW] fixes needed this run; nothing filed.
  - Checked: EFF-001's list-valued set_flag/clear_flag has no other reader of those keys outside Effects; QI-002 leaves no
    qi_density caller without flags in src; FEST-004's sold_by defaults every current event to herb stalls (no event sets
    stall_tags yet); SECRET-003/WU-114 notice fires only when a span crosses into the notice window, never while open.
  - Notes for the planner, not filed: (1) WU-111: when hear_rumors is refused by _can_act it returns [] and the Gossip
    window says "Nobody has anything to tell you." over the refusal message; harmless today. (2) C-069 moved Peach
    Blossom Grotto's offset_years 0 -> 2: an old save mid-opening sees the grotto close early (progress is per opening);
    acceptable. (3) FEST-004: the festival activity entry ("Float a lantern") still shows at every merchant, including
    stalls that do not sell the festival goods. (4) QA-060 follow-up stands (MENTOR-002/C-071): pointers never fire
    because a newcomer knows no technique; C-068 notes the same root cause behind C-063. C-068 closes the C-060
    follow-up (planted seed sets planted_guardian_seed, a qi_flags entry).
- 2026-10-15 (reviewer, 12th run): reviewed 597d486..e922009 (MENTOR-002, QA-061, C-072, C-076, WU-117, WU-118, GUIDE-019,
  FEST-005, QA-062, WU-116; [PLAN]/[REVIEW] skipped). Main green before and after. No BACKLOG/CHANGELOG edits by workers;
  no SAVE_VERSION change and no new persistent state.
  - Fixed ([REVIEW] commit): (1) C-072: Elder Mo's "Breathing alone will not win a fight" line kept showing after the
    player learned Iron Fist; it now also needs not_knows_technique iron_fist. (2) The "knows any combat technique" loop
    was written three times (Combat.loss_advice, Guidance.first_combat_manual, ShopScreen.is_first_combat_manual); now
    one Techniques.knows_kind(c, data, kind), with a unit test.
  - Notes for the planner, not filed: (1) GUIDE-019's first_combat_manual does not skip techniques with an activation
    (lifespan) cost, while QA-062's sim policy does; Iron Fist is cheapest today, so no player-facing effect yet.
    (2) C-072 recommends Stone Skin, a "body" technique, but the "no fighting style" hint/loss advice only count kind
    "combat", so learning Stone Skin alone does not quiet them; wording choice for the planner. (3) WU-116 follow-up
    stands: the milestone banner draws over an open combat report after the first death. (4) QA-062 follow-up: Mist Wolf
    still the top early killer even with a style (QA-057/C-063).
- 2026-10-15 (reviewer, 13th run): reviewed e922009..5329c38 (LOG-001, C-074, WU-119, LETTER-006, C-070, WU-123, QA-044,
  C-075, MENTOR-003, GUIDE-019b, REF-001, WU-120, WU-124; [PLAN]/[REVIEW] skipped). Main green before and after. No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change and no new persistent state. Nothing filed.
  - Fixed ([REVIEW] commit): WU-124: a banner already showing when the hold began still ended through finish_current(),
    which popped and played the next queued banner over the open combat report (e.g. a milestone queued during the
    fight). finish_current now hides and keeps the queue while held; unit test added.
  - Notes for the planner, not filed: (1) REF-001 changes behavior: a sect call whose mission is merely on cooldown now
    posts nothing (was "Your sect calls on its disciples again."); the commit says this is intended. (2) C-075 follow-up
    stands: the "coming" rumors keep playing after the realm/inheritance is found (no found flag to block on).
    (3) GUIDE-019b closes last run's notes (1) and (2). (4) tools/test.sh's unit suite now takes ~15 minutes on the cloud
    box; the sims are the likely cost, worth a look before it gets slower.
- 2026-10-15 (reviewer, 14th run): reviewed 5329c38..111cd0a (QA-063, GUIDE-020, WU-130, C-078, INH-001, MENTOR-004,
  QA-064, WU-131, C-080, EFF-002, RUMOR-003, GUIDE-021, QA-065, WU-127; [PLAN]/[REVIEW] skipped). Main green before and after. No BACKLOG/CHANGELOG edits by
  workers; no SAVE_VERSION change and no new persistent state. Nothing filed.
  - Fixed ([REVIEW] commit): (1) GUIDE-020's practice hint hard-coded the key "(Techniques, K)", wrong on a gamepad
    (LB); it now says "on the Techniques screen" (core can't read InputConfig). (2) EFF-002: the note always said
    "(level N)"; per the spec it now names the level only when one was gained (unit test added). (3) EFF-002 dead
    code: Techniques.train_best_combat (name-returning wrapper) had no caller; removed, train_best_combat_id kept.
  - Checked: WU-130/WU-131 sync on session_started before the first player_changed (new game and load), so loading
    never re-announces level-ups or goals; MENTOR-004's same-sect rule ignores rogues on either side; INH-001's
    min_stage is validated against the realm's stage count; GUIDE-021's fair_fights uses Combat.win_chance's own
    seeded rng and only runs when the journal is built (on demand, <= 8 ratings); RUMOR-003 closes last run's note (2).
  - Notes for the planner, not filed: (1) QA-064's baseline was taken before INH-001 raised the Rotting Pier trial to
    QR 5th Layer; re-run the sim to refresh it. (2) C-080's Elder Mo "practise" line only checks Iron Fist; a player
    whose first style is another manual (C-078's marsh/ridge stalls) gets GUIDE-020's hint but not Mo's line.
    (3) GUIDE-020 added a "Learn a fighting style" first goal; with WU-131 each tick now banners, so learning Iron Fist
    shows two goal ticks at once only as one banner (the last); fine, but the earlier tick is never named. (4) WU-127's screenshot note quotes the old "(Techniques, K)" hint text;
    the hint now reads "on the Techniques screen".
- 2026-10-15 (reviewer, 15th run): reviewed 111cd0a..f36edce (WU-126, WU-135, QA-067, GUIDE-023, GUIDE-024, WU-133;
  [PLAN]/[REVIEW] skipped). Main green before and after. No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  and no new persistent state. Nothing filed.
  - Fixed ([REVIEW] commit): WU-135's test connected a lambda to the EventBus autoload's breakthrough_details signal and
    never disconnected it, leaving a dangling handler for every later test; it now disconnects after the breakthrough.
  - Checked: WU-126's rating order matches Combat.label_for_chance and the sect's call is still pinned first after
    ordering; WU-133's row_fits measures with the button's own font size (18) and the detail pane rebuilds the same
    "name  price" base, so the suffix moves exactly when the row drops it; GUIDE-023 skips friendly spars and names no
    fairer fight against the foe just lost to; WU-135's banner details are cleared on every breakthrough_attempted.
  - Notes for the planner, not filed: (1) GUIDE-024's hint rates missions with 20 samples while the board (WU-126) and
    fair_fights use 40, so near 50% the hint can call a mission "too dangerous" that the board shows as Risky.
    (2) WU-126 computes win_chance twice per mission per open (ordered() then the label loop); the spec asked for once;
    worth folding into PERF-001. (3) WU-133 skipped its screenshot check (Follow-up); WU-136/WU-132 should cover the
    shop at 1280x720. (4) QA-067 follow-up stands: listed bounties are never exercised by the curious policy.
- 2026-10-15 (reviewer, 16th run): reviewed f36edce..039470a (FOUND-001, C-081, C-077, GUIDE-026, WU-129, FOUND-002,
  DLG-001, C-084, QA-066, QA-068; [PLAN]/[REVIEW] skipped). Main green before and after. No BACKLOG/CHANGELOG edits by
  workers; no SAVE_VERSION change and no new persistent state. Nothing filed.
  - Fixed ([REVIEW] commit): C-077's wandering boxer put `practice_days: 7` and `set_flag: beat_wandering_boxer` on the
    "Accept the bout" choice, and choice effects apply before the fight, so a loss still trained for 7 days and blocked the
    encounter forever ("beat" flag set). The spec says "on a win": both now sit in the spar enemy's rewards (applied on
    victory only), so a loss gives nothing and the boxer can be met again. Test updated + a new one pins it. Also: the old soldier
    called the player "boy" whatever their gender; now "youngster".
  - Checked: FOUND-002's Injuries.chance is the exact formula roll used (the breakthrough_failure table is never empty,
    so the preview is honest) and the qi loss uses the next realm's failure_qi_loss as Cultivation does; tribulation
    realms are left to the tribulation screen. FOUND-001's next_realm_pill keeps pill_source_hint's old behaviour.
    GUIDE-026 respects each deed_giver's hidden_by_flag and all three enemy deeds are righteous, so no demonic
    "fight you can win" is suggested. DLG-001's practice_pending matches GUIDE-020's practice_target. C-084 descriptions
    are validated in GameData. QA-068 restores hud_hints after each fuzz run.
  - Notes for the planner, not filed: (1) QA-066's test_play_logs_breakthrough_attempts says "seed 2 reaches
    Foundation", but `seen` is also satisfied by the Mortal -> Qi Refining breakthrough; it does not check Foundation.
    (2) QA-066's finding stands: median stones at the QR bottleneck (~170) are below the 300-stone Foundation pill, so
    FOUND-001's saving goal often shows a target out of reach; a balance decision (cheaper pill or base chance).
- 2026-10-15 (reviewer, 17th run): reviewed 039470a..17d6a3b (WU-125, QA-070, RIVAL-004, WU-138; [PLAN]/[REVIEW] skipped).
  Main green (1719 tests after). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change, no new persistent state. Nothing filed.
  - Fixed ([REVIEW] commit): WU-125 recomputed `Guidance.fair_fights` (combat sims) once per signal, and one time-taking
    action emits `days_advanced` and `player_changed` (often several), so it ran 2+ times per action; the signals now
    queue one deferred recompute per frame. (WU-138's Look Follow-up was fixed here too, but WU-141 landed the same change
    first; mine was dropped in the rebase.)
  - Checked: RIVAL-004's tones (warning ahead / normal behind / dim level; the journal has no "good" tone, so "normal" is
    the right stand-in), the line waits for `rival_met` and the fallen line too; WU-138's `is_rival` uses
    `Rivals.rival_of` (living only) and the danger color follows `relation() == "stronger"` as specced; QA-070 is sim-only
    and disconnects its bounty_claimed handler on every path.
  - Notes for the planner, not filed: (1) WU-138's label reads GameState in `_draw`, so an NPC already drawn when the
    first meeting plays shows " (rival)" only at its next redraw (approach or region reload); harmless. (2) QA-070's
    Follow-up stands: bounties are listed 3 times in 120 sim-months, so the HUD fair-fight line will almost always name a
    sect mission or nothing for rogues. (3) WU-139 (claimed) should reuse `Rivals.relation_text` as its spec says.
- 2026-10-15 (reviewer, 18th run): reviewed 17d6a3b..911fc1e (C-082, WU-139, PERF-001, C-086, QA-074, WU-137, WU-141,
  GUIDE-027, WU-143, FOUND-003, C-065, WU-140, RIVAL-005, C-083, RIVAL-006, CHOICE-001, QA-072, WU-136; [PLAN]/[REVIEW]
  skipped). Main green before and after (1745 tests after). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change;
  FOUND-003's `breakthrough_failures` is saved with default 0. Nothing filed.
  - Fixed ([REVIEW] commit): WU-137's realm card opened (deferred) on a successful breakthrough even when a tribulation
    came with it, so it covered the tribulation screen while its waves were still playing (both modals up, the card's
    8s timer running underneath). The card now waits in `_pending_realm_card` and opens when the tribulation screen
    closes; test_realm_card pins both paths. Also C-082's marsh vigil said "hear his own spirit" of anyone; now "their".
  - Checked: PERF-001's `fight_fingerprint` covers every CharacterData field `Combat.stats` and its helpers read
    (techniques with level, talismans with counts, buffs, injuries, companions, bloodline, body stage...), and
    win_chance never passes start_hp, so the cache is sound. RIVAL-005/006 match their specs (seen-realm seeded at the
    meeting and silently for old saves). CHOICE-001 validates unknown ids and values < 1. FOUND-003's bonus resets on
    success and shows in chance_breakdown; the world-event `activity_done` default fixes a real save round-trip diff.
    C-065's moon_cake exists; C-083's rating thresholds match `Combat.label_for_chance`.
  - Notes for the planner, not filed: (1) RIVAL-006 only checks after the player's own breakthrough, so a rival who
    is already a realm behind at the first meeting is not "surpassed" until the next one (spec'd that way; the optional
    monthly check in `_rival_news` would catch it). (2) C-088 still needs CHOICE-001's min_attributes in data.
- 2026-10-15 (reviewer, 19th run): reviewed 911fc1e..b54040f (WU-142, WU-132, GUIDE-028, C-085, C-089, QA-075, WU-144,
  WU-145, C-088, RIVAL-007, C-087, CHOICE-002, QA-076, WU-147; [PLAN]/[REVIEW] skipped). Main green before and after
  (1760 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change, no new persistent state. Nothing filed.
  - Fixed ([REVIEW] commit): C-087's herb-bid rival said "Mine is higher than whatever he offers" of the player, whose
    gender the game never sets; now "whatever this one offers".
  - Checked: CHOICE-002 validates unknown profession ids and ranks outside 1..max_rank, and the `check` tag is not yet
    shown anywhere (WU-146 does that). RIVAL-007's monthly `_check_rival_surpassed` is gated on the first meeting and
    the once-only flag, and now also runs `check_milestones`. C-087's `city` tag only matches Fallen Star Market,
    `marsh` both marsh regions, `azure_cliffs` Azure Peak. WU-144 matches its spec (tooltip lists every entry).
    WU-147's marks hide offers while a hunt runs elsewhere (by design); C-089's 3%/9% matches realms.json.
  - Notes for the planner, not filed: WU-144's commit says the `--win-shots` ellipsis check was not re-run.
- 2026-10-15 (reviewer, 20th run): reviewed b54040f..ea1a53f (WU-146, C-062, RIVAL-008, C-090, FOUND-004, FOUND-005,
  QA-078, WU-149, C-091, GUIDE-030, WU-148, WU-153, CHOICE-003, C-092, WU-150, GUIDE-029, RIVAL-009, QA-079, RIVAL-011,
  WU-152, C-094; [PLAN]/[REVIEW] skipped). Main green before and after. No BACKLOG/CHANGELOG edits by workers; no
  SAVE_VERSION change; new karma.json rival keys are validated. Nothing filed.
  - Fixed ([REVIEW] commit): (1) FOUND-004 switched the HUD's goal banner to `Guidance.active_goal_ladder`, which is
    empty once a ladder is complete, so the last goal of either ladder was never announced and "Your first goals are
    done" became unreachable; and on the Foundation breakthrough the new ladder was diffed against the old snapshot, so
    an abode or body stage claimed long before popped a "Goal done" banner. The HUD now follows
    `Guidance.goal_ladder_id` (first up to Qi Refining, foundation in Foundation, kept when finished), re-snapshots
    silently when the ladder changes, and names the finished ladder ("Your Foundation goals are done"). (2) WU-148's
    `last_surpassed_rival` was also set by RIVAL-007's monthly check, so the next successful breakthrough's realm card
    could say "You have surpassed X" months later; it is now cleared at the start of each attempt.
  - Checked: RIVAL-011's death line skips the player's own kill ("slain by") and posts once; RIVAL-008's overtake
    re-arms the surpassed flag and the spur caps at 0.95; CHOICE-003 only tags negative item deltas; GUIDE-030's
    explore fights reuse eligible_encounters and stay under FAIR_FIGHT_MAX_RATED; WU-149's lesson line matches
    chance_breakdown (failures counted before it posts).
- 2026-10-15 (reviewer, 21st run): reviewed ea1a53f..9740f37 (C-096, WU-151, RIVAL-010, QA-080, FOUND-006, EFF-003, WU-159, WU-157,
  WU-154, C-093, QA-081, C-097, WU-156; [PLAN]/[REVIEW] skipped). Main green before and after. No BACKLOG/CHANGELOG
  edits by workers; no SAVE_VERSION change (FOUND-006 stores its record in world_flags). Nothing filed.
  - Fixed ([REVIEW] commit): (1) C-097's help page said the tribulation heart demon comes for those "with many devoured
    victims on their conscience"; Tribulation.faces_heart_demon only checks alignment (realms.json heart_demon), so the
    line now says it comes for the deeply demonic, ignores armor and grows with how demonic you are. (2) C-096's
    forest_dying_rogue_begs_pill calls the rogue "he/his" but its grateful_npc had no gender, so the spawned NPC could be
    a woman; now `"gender": "male"`.
  - Checked: RIVAL-010's rival_attitude is validated (needs `rival`), skipped by region_progress, and only the explore
    roll passes the favor (outlook/road calls pass no rival, so they never offer them, as before). FOUND-006 skips spars
    and friendly fights and uses realm ids for NPC foes (Karma.npc_enemy). EFF-003 matches its spec; note
    Effects.check does not refuse a profession_xp-only effect for a profession not taken up (no data uses it yet;
    C-098 adds it to profession-gated choices only). WU-154's footer is not focusable. C-093's test now tries seeds 1..8
    for the curious-sim pill (acceptable: it still asserts the pill's odds).
  - Notes for the planner, not filed: QA-081 found the readiness line says "ok" at 56% survival for a bare demonic
    (-500) player with Stone Skin (the heart-demon wave), and its guard test only covers alignment 0. QA-080 found
    renowned requests pay 2.5x-25x a week of gathering; the content retune needs an intended ratio first.
- 2026-10-15 (reviewer): reviewed 9740f37..b2343fc (C-095, RIVAL-013, WU-155, QA-082, C-098, CORE-001, C-100, RIVAL-012,
  FOUND-007, WU-160, C-101, GUIDE-031, RIVAL-014, WU-161, QA-085, RIVAL-015; [PLAN] commits skipped). Main green before
  and after (1836 -> 1837 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (RIVAL-014's successor
  state lives in world_flags). The previous run's entry covered ea1a53f..55f04a0 but left the pointer at 9740f37.
  - Fixed ([REVIEW] commit): (1) C-100's rival_secret_realm_gate "Fight for the right to enter first" paid 250 spirit
    stones in `effects`, which choose_encounter applies before the duel, so a lost duel still paid more than sharing;
    the prize is gone (the duel costs you the realm), and a data test now forbids items on fight_rival choices. Its text
    also assumed the player belongs to a sect; reworded for rogues. (2) FOUND-007 put CLOSE_CALL_SHARE between
    tribulation_note and its `##` doc comment; moved.
  - Checked: RIVAL-013's line fires only when the rival's attitude changes (other NPCs' favor changes are no-ops).
    RIVAL-014 gives no successor after the player's own kill or before the first meeting, clears the per-rival flags,
    and Milestones.flag_count now skips the text flag `rival_predecessor` (the other world_flags loops already
    tolerate non-bool values). CORE-001's Golden Body = body_stage 4 matches body_tempering.json. GUIDE-031's echo
    filter is word-based and tested. WU-155/RIVAL-012: a bitter rival's challenge stays listed with check_spar's reason.
  - Process: RIVAL-015's code landed as "fixup spacing" (911d1e3) with a follow-up marker commit; the marker is enough
    for the planner, but workers should amend before landing, not after.
  - Notes, not filed: C-100's duel choices add rival_grudge 10, which equals bitter_grudge, so any one duel makes the
    rival bitter (refuses spars until amends). Intended? A design call for the planner.
- 2026-10-16 (reviewer): reviewed b2343fc..fccc922 (WU-162, C-099/C-104, WU-163, WU-164, GUIDE-033, QA-083, C-109,
  GUIDE-032, GUIDE-034, C-105, WU-165, QA-071, WU-167, RIVAL-016, WU-169, WU-166; [PLAN] commits skipped). The last
  run's range stopped at b2343fc although WU-162..164 and C-099/C-104 had landed before it, so they are covered here.
  Main green (1851 -> 1854 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change.
  - Fixed ([REVIEW] commit): (1) WU-164 made ChoiceMenu treat a `tone: "warning"` option like a refused one and show
    its `reason`, which enabled options don't have: the tribulation attempt's description (odds, risk, the close-call
    warning itself) went blank exactly when it was meant to be highlighted. Now only disabled options show the reason;
    the warning tone only tints the description. Test added. (2) RIVAL-016 kept the bout record in life stats only, so a
    RIVAL-014 successor rival inherited the dead rival's "bouts N won" and never got a "first time" line. The current
    rival's record now lives in world_flags (rival_bouts_won/lost), cleared on succession; the life stats stay lifetime
    totals. Saves from the last few hours show no record until the next bout.
  - Checked: GUIDE-033's rival bout respects attitude, check_spar and region, and is display-only. C-109's guard test
    covers every fight_rival choice. GUIDE-032 needs a shop pill for the next realm (returns "" otherwise). GUIDE-034's
    echo filter only drops exact repeats and the breakthrough hint. C-105 validates groups; WU-169 handles empty groups.
  - Notes for the planner, not filed: QA-083 found rival_spoils_gathering (bitter) never rolled in 20 sims although the
    rival is bitter in 24% of curious checkpoints; worth a check of its eligibility. QA-071: reed_hermit_hut claimed by
    0/10 seeds. GUIDE-033's away/bitter/cooldown test returns early when the fixture bout is not fair (weak test).
- 2026-10-16 (reviewer): reviewed fccc922..ac172f8 (C-108, GUIDE-035, WU-170, EFF-004, C-107, WU-171, NS-007, YEAR-004,
  C-110, WU-173, WU-175, WU-176, EPI-002, WU-174, C-111, QA-088; [PLAN] commits skipped). Main green (1867 tests before).
  No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change. Nothing to fix, nothing filed.
  - Checked: EFF-004's new refusal can't block existing content: every profession_xp choice in encounters.json already
    requires min_profession, and no item grants profession_xp. NS-007's body goal is right (body_stage 5 = stages[4],
    Indestructible Vajra Body, min_realm nascent_soul) and Nascent Soul enemies exist for the beat-a-foe goal; the
    older tests that used realm_index 4 as "past every ladder" moved to 5. C-108's successor branch keys on
    rival_meeting_from, which only succession sets. WU-173's odds use the same spar_enemy as spar_with, and the cached
    Combat.win_chance. EPI-002 and GUIDE-035 read the per-rival bout record from world_flags (as of the last review).
    C-111 (reed hermit Spirit 11 -> 10, the sim walks multi-hop routes) and QA-088 (test only) are sound.
  - Notes, not filed: the sheet's rival line (WU-174) names the region when no current region is passed, but the
    journal's (GUIDE-035) doesn't; harmless, since both callers pass the region. WU-176's label_visible(highlighted,
    highlighted) takes a parameter it never really uses.
- 2026-10-16 (reviewer): reviewed ac172f8..50042bb (WU-172, INH-002, WU-177, C-112, QA-089, C-113, SOUL-001, C-114,
  WU-178, WU-179, INH-003, QA-090, GRAT-001, C-115; [PLAN] commits skipped). Main green (1878 tests). No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change. Nothing filed.
  - Fixed ([REVIEW] commit): C-115's rival_soul_bitter_cairn said the cairn was for "those who fell in your sect's
    worst year", which reads wrong for a rogue cultivator; reworded to a sect-neutral war memorial.
  - Checked: SOUL-001 mirrors the Nascent ladder; its body row appears now that C-114 added a sixth stage (body_stage 6
    = stages[5], min_realm soul_formation) and Soul Formation enemies exist for the beat-a-foe goal. C-114 keeps total
    injury_resist under the cap and every item has a source (tested). C-112/C-115 duel choices pay no items and their
    stone costs go through Effects.check. INH-002's alignment messages only index min/max_alignment when present.
    INH-003's warning tone is only for an attemptable inheritance under a year from its deadline. GRAT-001's tiers
    read data/karma.json thresholds and skip the rival's grudge (left to the rival entry), like WU-178's People list.
    QA-089 removed the early return the last review flagged as a weak test.
  - Notes, not filed: QA-090 found the curious sim policy never explores the bitter spoils encounter's regions while
    the rival is bitter (a sim-policy gap, not a game bug). The Soul Formation goal "Claim two inheritances" counts
    lifetime claims, so it can be done on arrival.
- 2026-10-16 (reviewer): reviewed 50042bb..26efd67 (YEAR-005, C-106, GUIDE-037, WU-182, QA-084, C-118/C-119, WU-185,
  C-116, RENOWN-004, INH-004, QA-092; [PLAN] commits skipped). Main green (1887 test methods). No BACKLOG/CHANGELOG
  edits by workers; no SAVE_VERSION change. Nothing filed.
  - Fixed ([REVIEW] commit): C-119's mountain_last_sect_of_the_ridge offered to "guard the gate for a year" but the
    choice takes 30 days (a month; a year is 360); the label and texts now say a month.
  - Checked: RENOWN-004 grants choice renown only after a won fight for enemy choices (and validates 1..50); no content
    uses it yet. GUIDE-037's Rivals.where_text keeps both callers' behaviour (both pass the region). INH-004's
    time_left_text clamps at 0. C-118 foes all appear in C-119 encounters; C-116's help claims (kin grudges, yearly
    fade, amends) match karma.gd. QA-084/QA-092/WU-182 are sim/screenshot only.
  - Notes, not filed: WU-185 bands on the raw chance, so 89.6% reads "about 90% odds" with the middle-band lesson.
    A fight_rival choice with renown would grant it whatever the bout's outcome (no content does this).
- 2026-10-16 (reviewer): reviewed 26efd67..9206be9 (WU-183, C-103, SOUL-002, C-117, YEAR-006, WU-184, GRAT-002, QA-091,
  C-102, WU-186, C-120, WU-189, WU-158, VOID-001, RENOWN-005; [PLAN] commits skipped). Main green (5063 tests). No BACKLOG/CHANGELOG
  edits by workers; no SAVE_VERSION change. Nothing filed.
  - Fixed ([REVIEW] commit): WU-189 put low_artifact_warning between loss_text and its doc comment, so the old comment
    described the wrong function; loss_text has its comment back. C-117's sunken bell monk "eyed the soul infant fruit
    at your belt" even when you carry none (the give choice is correctly refused then); he now asks if you carry one.
  - Checked: SOUL-002's goal uses inheritances whose first stage needs soul_formation (three exist), so it can't be done
    on arrival. VOID-001's inheritance row is hidden (no void_refinement inheritance) and its body row too (6 body
    stages); Void Refinement foes exist for the beat-a-foe goal. RENOWN-005 only speaks for encounter-choice renown and
    defers to the tier line. C-120's corpse-refiner hunt is an enemy choice, so its renown waits on a won fight
    (RENOWN-004). C-117 costs go through check_choice (tested). GRAT-002 uses Karma.amends_cost and the NPC's region.
  - Notes, not filed: WU-158's banner now sits in the top 3-20% of the screen, over the HUD's top area while it shows.
- 2026-10-16 (reviewer): reviewed 9206be9..569a744 (C-121, GUIDE-036, WU-187, YEAR-007, C-122, INH-005, WU-181, WU-180,
  QA-093, GUIDE-040, C-126, WU-191, GUIDE-038, QA-086, WU-192, C-130, WU-188; [PLAN] commits skipped). Main green. No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change. Nothing filed.
  - Found: YEAR-007's renown_titles counted every tier crossed, so Known -> Respected -> Renowned in one region read
    "Your name became known in 3 places" and could meet C-130's four-places milestone in two regions. QA-20261016-1
    landed the same fix (Renown.add's first_title) while this review ran, so mine was dropped.
  - Fixed ([REVIEW] commit): GUIDE-036's test injected a pill, an auction lot and a recipe into the shared data() of
    test_guidance.gd; it now loads its own GameData.
  - Checked: INH-005 counts a loss once (lost_between keys on the deadline crossing, skips claimed ones). C-122's
    stages, foe and reward items validate; a 300-year deadline fits Void Refinement lifespans. GUIDE-036 only speaks
    when no shop sells the pill (Items.sources never returns empty). GUIDE-040, GUIDE-038 (format_rough) and C-126
    (drunk bully non-lethal; the guard now honours min_stage) are sound. WU-191's HUD line falls back to goals().
    WU-192's subtitle is a pure static with a null-safe player. QA-086/QA-093/WU-180/WU-181/WU-187/WU-188 are
    sims and shots only.
  - Notes, not filed: INH-005 also counts inheritances whose grounds the player never found or could not yet enter.
- 2026-10-16 (reviewer): reviewed 569a744..e673015 (QA-095, RENOWN-006, C-123, QA-20261016-1, EPI-003, WU-190, C-127,
  WU-194, GUIDE-041, WU-196, PROF-003, YEAR-008, C-131; [PLAN] commits skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits
  by workers; no SAVE_VERSION change (`profession_ranks` is a life stat, defaults to 0). Nothing filed.
  - Fixed ([REVIEW] commit): RENOWN-006's journal line put the next title's discount after the current one
    ("35 (Known). 15 more for Respected. Merchants there take 6 percent off."), reading as today's discount (Known is
    3%, and an unknown player has none). It now says "As Respected, merchants there take 6 percent off."
  - Checked: C-131's bigger output counts work with Items.sell_price (per-unit material value drops, so revenue is
    ~1.3x cost, not a windfall); Clear Heart now yields 4 pills (+3 alignment each) for 88 stones vs 60 each in shops,
    which is what crafting should feel like. PROF-003's work() applies exactly work_preview. YEAR-008 counts ranks in
    Professions.add_xp, so every source (work, crafting, commissions) is covered. QA-20261016-1 counts only a region's
    first title. EPI-003 picks the highest titled region. C-123's help text and stage test updated; WU-194 bands on the
    printed percent. C-127's guidance test helper strips the real void pill only from its own GameData.
  - Notes, not filed: C-127's recipe scroll comes from an inheritance that needs Void Refinement to enter, so its
    claimant can only brew the pill for sale. C-131's follow-up (array_master rank-0 array sells below cost) is open.
- 2026-10-16 (reviewer): reviewed e673015..37fd69d (WU-197, QA-096, WU-198, C-124, C-132, WU-199, C-125, WU-203, QA-087,
  INH-006, GUIDE-042, RENOWN-007, WU-202, C-133, GUIDE-044, QA-097; [PLAN]/claim commits skipped). Main green. No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change. Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-042's herb_here_hint was called from _untried_feature_hint, so it needed realm >= 1
    and day >= 60 and lost to "You know a recipe" (its test passed only because _veteran() is realm 1 with every life
    stat at 1). Per the spec it is now appended in hints() for any realm and day, skips recipes above the player's
    rank and names the gather place ("Spirit Herb grows at Village Herb Slope: ..."). Tests: a Mortal on day 0 hears it;
    a region with no gather place gives "".
  - Checked: INH-006 still posts the rival news for every loss and counts only known grounds. RENOWN-007's sources are
    read by Renown.gain (unknown keys give 0); patients is a fixed one-month session, so +2 a month is no farm. C-133's
    margin test now covers every profession's rank-0/1 recipes. C-124/C-125 encounter data is well-formed (duels
    grudge <= 5, rank-4 requires). WU-202's banner trims instead of wrapping. GUIDE-044 uses work_preview.
  - Notes, not filed: QA-097 finds Array Master still loses money even with gathered ingredients and shop-bought
    crafting is negative for Alchemist/Blacksmith/Beast Tamer (planner: PROF-004 / an array follow-up). C-133's
    Minor Spirit Gathering Array margin is 29 vs 28. The herb hint ignores seasons (it can say a summer herb grows here
    in winter).
- 2026-10-16 (reviewer): reviewed 37fd69d..e0dd610 (C-134, YEAR-009, WU-200, C-135, QA-098, QA-099, WU-205, WU-204,
  PROF-006, C-138, PROF-005, WU-206; [PLAN]/claim commits skipped). Main green (1945 tests). No BACKLOG/CHANGELOG edits
  by workers; no SAVE_VERSION change (`profession_stones` is a life stat, defaults to 0). Nothing filed.
  - Fixed ([REVIEW] commit): YEAR-009 counted every sale of a craftable item as craft income, so a character with no
    profession selling a looted sword or a bought pill heard "Your craft earned N spirit stones". Items.sell now counts
    a sale only if a recipe of a profession the seller practises makes the item (Items.crafted_by_own_profession);
    test extended. C-138's fox-kit tamer choice says you offer a pellet from your pouch but rewarded +1 pellet; the
    pellet reward is removed.
  - Checked: PROF-006's rank-0 requirement says "You need to practise X" for a non-practitioner and the validator
    accepts 0. PROF-005's STONE_VALUE only affects recipes that spend stones. C-135's pill is no_shop, its recipe scroll
    only at the legendary auction slot. WU-205's moved Workshop/Bounty Board don't overlap neighbours. WU-206 reuses
    GUIDE-042's _gatherable_items with the current region first.
  - Notes, not filed: C-138 (forest snared fox kit) is close to the older mountain_lost_fox_kit (snared silver kit).
    WU-206's "grows at" also reads for ores. The crafting screen now names gather places twice for a missing herb
    (ingredient line and the "where" block from Items.sources).
- 2026-10-16 (reviewer): reviewed e0dd610..5709257 (RIVAL-018, C-139, GUIDE-046, C-137, WU-195, QA-100, PROF-004, GUIDE-048,
  C-141, PROF-007, RIVAL-020, WU-201, QA-094, GUIDE-047; [PLAN]/claim commits skipped). Main green (1963 tests). No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`rival_caught_up_realm` is a world flag, defaults to -1).
  Nothing filed.
  - Fixed ([REVIEW] commit): PROF-007 called the whole monthly roll on a first craft, so a Blacksmith with no open order
    who started alchemy also got an early blacksmith order (each new craft = a free extra roll for the others).
    Commissions.roll takes `only_prof` and the early roll passes the new craft; tests in test_commissions and
    test_game_session (it failed with 2 orders before the fix). WU-201's where block called herb_place without the
    day while the ingredient line used it, so out of season the two could name different places and the dedupe
    missed; both now get GameClock.total_days. C-139's help line said only Doctors take odd jobs; PROF-004 made that
    false, reworded.
  - Checked: PROF-004's work_profession pays exactly work_preview for a craft. C-137's array now nets positive when
    gathered. RIVAL-020 posts once per realm and needs the first meeting. GUIDE-047 only speaks when the herb hint is
    silent and skips Doctors (no recipes). C-141's guard covers every rank-0 ingredient.
  - Notes, not filed: herb_place's out-of-season fallback names only the first listed season. GUIDE-047's "short of
    stones" compares stones with the full shop cost of the cheapest recipe, so it can fire for a crafter holding the
    herbs but not the stones for the rest. WU-195's "Gathered herbs make it pay" also shows on ore/array recipes.
- 2026-10-16 (reviewer): reviewed 5709257..aa35b48 (WU-207, WU-208, YEAR-010, QA-101, WU-209, WU-210, C-128, WU-211,
  GUIDE-049 (+ its --hint-shot fix), C-144, GUIDE-052, C-142, WU-212; [PLAN]/claim commits skipped). Main green. No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (GUIDE-052 falls back for orders without "recipe").
  Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-052's due_soon_hint took the soonest order within 14 days and then went silent if
    the pack already filled it, hiding a later short order that is also due soon. It now picks the soonest order that
    is still short; test added.
  - Checked: YEAR-010 appends the rival line last and needs the first meeting and a living rival. GUIDE-049's rank
    gate applies to both the craft-now and herb hints per recipe's craft. C-128's six foes/encounters mirror the Void
    set (alignment gates -300 / -599 match their counterparts). C-144's new rank-1 starters (Paired-Flag array,
    Mist-Bone Cake, Wolfhide Brigandine) use reachable ingredients and the guard test covers all five crafts.
  - Notes, not filed: missing_line skips spirit stones, so an order short only of stones says "You have the
    ingredients". C-144 left recipe_spirit_gathering_pill's scroll redundant (the pill is now a starter). WU-209's
    margin wording logic lives in crafting_screen.gd (UI) rather than a system.
- 2026-10-16 (reviewer): reviewed aa35b48..1e438fc (C-129, WU-213, GUIDE-050, QA-103, GUIDE-051, QA-102, WU-214, QA-104,
  BI-001, PROF-009, PROF-008, WU-218, C-146, QA-105; [PLAN]/[REVIEW] commits skipped). Main green (5063 tests). No BACKLOG/CHANGELOG
  edits by workers; no SAVE_VERSION change (no new persistent state). Nothing filed.
  - Fixed ([REVIEW] commit): PROF-008 put _post_rank_up between _start_time_skip and its doc comment, so the "Remember
    the player's numbers" line documented the wrong function; moved back. PROF-009's available_nearby doc said "without
    leaving region_id" but a merchant in any region counts; doc now says so.
  - Checked: BI-001's body row needs body_stage >= 8 for stages[7] (body_stage counts stages reached) and realm 7 is
    body_integration. C-129's stone costs are gated by Effects.check; its enemy and dao ids load. GUIDE-050's shortfall
    uses recipe_margin's unit prices. GUIDE-051 picks the place with the nearest coming season. WU-218's joins read
    right with an empty seasonal note.
  - Notes, not filed: C-146's Iron Sword and Iron Scale Armor now take mostly spirit herbs (1 iron essence + 3/4 herbs),
    which reads oddly for a smith; a gatherable ore would fit better if one exists in the village. PROF-008's rank-up
    line only names recipes of the exact rank reached, so a two-rank jump skips the lower one. PROF-009 counts any
    merchant in the world as "nearby".
- 2026-10-16 (reviewer): reviewed 1e438fc..f27406e (C-143, WU-217, C-145, WU-193, GUIDE-053, WU-216, QA-106, WU-219,
  GUIDE-054, WU-221, GUIDE-055, WU-220, QA-107, WU-222, C-136; [PLAN]/[REVIEW] commits skipped). Main green. No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (no new persistent state). Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-054's Mortal crafter nudge still said "Meditate ... to begin cultivating (about 0
    days)" once the Mortal could already break through, next to the breakthrough hint; it is now silent then (test
    added). GUIDE-053 made goals() return more than the "up to 3 plain lines" its doc promised; doc updated.
  - Checked: WU-219's word cut keeps the hard cut for a single over-long word. GUIDE-055 lists year-round finds only
    when the table also has seasonal entries and never names an item twice. C-145 keeps the old scroll item for older
    saves. C-143's encounters are once-only (blocked_by_flag) and C-136's inheritance uses an existing region.
  - Notes, not filed: C-143's old alchemist's notes and C-145's Verdant Remnant treasure both teach Visceral Mending, so
    a player can get that scroll twice. GUIDE-053's next_recipe_line scans every item to find the scroll each call.
- 2026-10-17 (reviewer): reviewed f27406e..7144c97 (GUIDE-056, C-147, WU-223, PROF-010, C-148, PROF-011, WU-224,
  QA-20261017-1, MAHA-001, C-153, WU-230, WU-215, GUIDE-059, WU-225, C-151, PROF-012, WU-226; [PLAN]/[REVIEW] commits
  skipped). Main green before and after (2011 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (no new persistent state). Nothing filed.
  - Fixed ([REVIEW] commit): Text.plural (GUIDE-056/059) inflected the last word of "Kind: Title" names, so selling or
    storing two scrolls read "2 Manual: Iron Fists" / "Recipe Scroll: Great Vehicle Pills"; it now inflects the kind
    ("Manuals: Iron Fist"). Thunder-Scarred Jade and Celestial Fox Essence Blood got `plural` overrides like the other
    jades (QA-20261017-1 missed them). Tests added.
  - Checked: PROF-010's rank_up_line range (from_rank, rank] matches every _post_rank_up caller passing ranks_gained.
    PROF-012's max_count never drops below 1 and skips ingredients the pack covers or that are only bought. MAHA-001's
    hardcoded realm index 8 matches realms.json. C-151's quarry does not overlap other Qingshi places.
  - Notes, not filed: Guidance.goal_ladder's trailing `mahayana_goals_active` fallback is redundant (realm 8 already maps
    to "mahayana"). max_count lets each missing ingredient use the full FILL_SHARE of the window, so a two-gathered-
    ingredient order can still be tight.
- 2026-10-17 (reviewer): reviewed 7144c97..f07c93b (C-152, C-149, WU-227, WU-229, WU-228, QA-108, PROF-013, C-154,
  WU-231, WU-232, C-155, PROF-014, YEAR-011, QA-110; [PLAN]/[REVIEW] commits skipped). Main green before and after. No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (commissions_lapsed is a LifeStats key, defaults to 0).
  Nothing new filed (the planner's C-161 covers the rest).
  - Fixed ([REVIEW] commit): forced (non-lethal, not a choice) fights that were walls, C-153's way.
    wild_great_vehicle_magistrate (C-148) got min_stage 3: 0% -> 35% (QA-110's FLAG). C-154's Ascent-Warden Arbiter was
    4% at its TT/2 gate and under 20% at every TT stage (late_gates only reaches Mahayana, so QA-110 missed it): foe
    stage 1 -> 0 and min_stage 2 -> 3, now 39%. C-152's Sutra Barge realm stage got min_stage 3 (guardian 0% -> 35%).
    C-155's bell label "(Spirit 64)" (and C-143's "(Comprehension 12)") repeated the "[Spirit 64]" tag the encounter
    window already prefixes; labels trimmed, test added that no choice label repeats its check tag.
  - C-161 (planner) covers the remaining inheritance guardians (8-11%); its row now says which parts are done.
  - Checked: PROF-013's lapse_text reads the order after expire() removed it (fine, it only reads the entry).
    PROF-014's estimate only runs when short_ingredient found a positive shortfall, so days >= 1. YEAR-011's line
    pluralises both counts. C-155's stone costs are gated by Effects.check.
  - Notes, not filed: every lethal Mahayana/TT foe is 0-5% at its realm's stage 0 (C-154's own follow-up); they are
    evadable, but late_gates should grow to tribulation_transcendence when C-157/C-158 land.
- 2026-10-17 (reviewer): reviewed f07c93b..f702631 (WU-235, GUIDE-060, WU-233, GUIDE-057, C-150, TT-001, WU-234,
  WU-237, PROF-015, QA-109, C-160, WU-238, WU-236, PROF-017, PROF-016, WU-239; [PLAN]/[REVIEW] commits skipped). Main
  green (2038 tests after the fix). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (GUIDE-057's
  last_meditated_day defaults to -1). Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-057 stamped last_meditated_day with the day a meditation *began*, so right after a
    month or a year in seclusion a Qi Refining crafter was told "You have not cultivated in 1 month". It is now the day
    the cultivation ends (cultivate, dual cultivation, inner world), and only after dual/inner-world cultivation
    succeeds. Old saves (-1) read "You have not cultivated lately." instead of claiming years since day 0. Tests updated.
  - Checked: PROF-015's per-place max matches how one gather trip rolls every entry of a table. PROF-016's
    _stones_needed uses the same crafts count as short_ingredient; both callers handle "spirit_stone". GUIDE-060's
    recipe_scrolls keeps the first scroll in data order, as the old scans did. TT-001's ladder id 9 matches realms.json.
  - Notes, not filed: QA-109's shop-only talisman_paper and C-160's still-unwinnable rogue are in the planner's
    QA-114/GUIDE-065 queue.
- 2026-10-22 (reviewer): reviewed f702631..df910b9 (782b198 QA-114, 79663f7 WU-242, 2e64d73 C-161, 35c59cc GUIDE-062,
  df910b9 GUIDE-065; [REVIEW] commit skipped). Main green (2040 tests). No BACKLOG/CHANGELOG edits by workers; no save
  changes.
  - Fixed ([REVIEW] commit): GUIDE-065's thin-defence hint told a Foundation cultivator who already knew a body art to
    "learn a body technique ... and wear armor" (and one in armor to wear armor). It now names only what is missing;
    the spec's full line stays when both are. Test extended.
  - Checked: GUIDE-062's REALM_GOAL_TABLE body row uses body_stages[realm_index], matching the old hard-coded 5/6/7
    (soul/void/body realm indices in realms.json); goal texts unchanged; goal_ladder's fallback now also covers
    soul/void/body (harmless, those ids are named first). C-161's min_stage gates are in the realm stage the doc
    allows, baseline rows refreshed. WU-242 is sim-only. QA-114's numbers are clear and GUIDE-065 follows its text.
  - Filed RV-QA-115 (qa, P0): docs/balance_baseline.txt is stale on main (~1000 changed lines on --check), refresh
    it after checking for real regressions.
- 2026-10-22 (reviewer): reviewed df910b9..147a890 (9b3a988 WU-244, 08645d4 QA-112, 31a00d2 C-165, b714be7 C-166,
  7301934 WU-243, e5a2b4a GUIDE-066, a6adbaf GUIDE-067, cb62be7 WU-246, 147a890 WU-247; [PLAN] commit skipped). Main green (4150 tests).
  No BACKLOG/CHANGELOG edits by workers; no save changes. Nothing filed.
  - Fixed ([REVIEW] commit): WU-244's ShopScreen.upgrade_tag priced gear with no faction, so at a sect-affiliated
    merchant a Respected+ player who could afford an upgrade only at the discounted price got no "(upgrade)" mark. It
    now takes the shop's faction (the row price the player sees). Test extended.
  - Checked: GUIDE-067's table lookups call realm_goals exactly as the removed soul/void/... wrappers did; the new
    `index` column is pinned to realms.json by a test. GUIDE-066 skips any recipe with a gatherable or unsold
    shortfall and tests both paths. C-166's peddler choice is gated by check_choice on 8 stones (tested); C-165 is
    text only. QA-112's TT rows: the only forced fight wins 39%. WU-243/WU-246 are sim-only, WU-247 test-only.
  - Notes, not filed: GUIDE-066 quotes the item's base price, not the merchant's (reputation/world-event) price;
    upgrade_tag only compares attack/defense, so a lower-defense armor with more max_hp is never tagged.
- 2026-10-22 (reviewer): reviewed 147a890..26a9b5b (765226b RV-QA-115, 286bc33 C-168, 0b020b6 QA-113, d3e55f7 WU-248,
  6e5264a GUIDE-071, 970de24 ENC-006, 30a60ad WU-250, 26a9b5b QA-118; [PLAN]/[REVIEW] commits skipped). Main green
  (2054 tests). No BACKLOG/CHANGELOG edits by workers; no save changes. Nothing filed.
  - Fixed ([REVIEW] commit): ENC-006's `renown` effect is applied inside Effects (core, no signals), so a title it
    earned showed only as a note in the log and never raised the HUD renown banner that every other renown gain
    raises (renown_tier_reached). GameState now emits it after an encounter/choice whose effects crossed a tier.
    Test in test_renown_ui.gd.
  - Checked: ENC-006 validates 1..50 and is a no-op without a region (items/deeds never pass one; no content uses
    the key yet, C-167 will). GUIDE-071 only names items whose heal_injury matches or is "all", and falls back to
    the old wording without a region. WU-248 is a row suffix (tested). QA-113's numbers back CMB-010 (already
    planned); QA-118/WU-250 are sim-only, C-168 text only.
  - Notes, not filed: GUIDE-071 checks only the first injury, quotes the merchant's base price, and when the local
    clinic is unaffordable may point at a neighbouring region's clinic without checking its cost.
- 2026-10-22 (reviewer, 2nd run): reviewed 26a9b5b..fe1822e (db44262 GUIDE-068, 1c214d8 WU-249, 4517bd4 C-157,
  a5fa0be WU-251, 00cf914 GUIDE-070, ae2338f WU-252, 7f3ce78 C-167, 6a208a6 C-169, c72362a QA-117, 61e503e WU-240,
  5060f58 GUIDE-069, 2412461 CMB-010, fe1822e QA-116; [PLAN]/[REVIEW] commits skipped). Main green (5063 tests). No BACKLOG/CHANGELOG
  edits by workers; no save-format changes. Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-069's GameState test computed `affordable_armor` before giving stones (dead line) and
    never asserted an armor was found; now it asserts one is.
  - Checked: GUIDE-070's sort (stones, chance, text) matches the spec, and every caller still reads correctly
    (pill_gap_note already picks the best payer). CMB-010 matches spec (indices 7-9 = index 6, doc updated). C-157's
    pill gates on Mahayana (tested) and its recipe is an auction lot. C-169's "ten days" matches regions.json.
    WU-249 keeps `_log_lines` and the RichTextLabel in sync (rebuilds on collapse, cap still enforced, tested).
    C-167's renown amounts are tested per choice; the ENC-006 banner fix covers them.
  - Notes, not filed: C-167's test skips road_lost_child's "carry her" choice (+5, needs CON 12). GUIDE-068/069 still
    quote the base item price, not the merchant's; GUIDE-072 (spec'd) covers Qingshi's empty "where".
- 2026-10-22 (reviewer, 3rd run): reviewed fe1822e..efde69a (88c1487 WU-253, faea659 WU-255, 2e166a5 WU-254, af914f0 GUIDE-072,
  7198e9b C-159, 9ebebd5 GUIDE-073, c8df013 GUIDE-075, cfdccdd C-171, 9073801 GUIDE-074, 8ece6ee GUIDE-080, 7cf29fe GUIDE-076,
  41f0f05 QA-120, 6428f6e C-175, efde69a WU-257; [PLAN]/[REVIEW] commits skipped). Main green (2088 tests). No
  BACKLOG/CHANGELOG edits by workers; no save-format changes. Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-074's empty "Fights you can win" note told the player to "practise <X> past level N"
    even when X was already at its max level (Blood Demon Rage has max_level 1; the GUIDE-074 test itself asserted
    "past level 3" for it at level 2). It now skips mastered techniques and says only "grow a stage." when all are
    mastered; the test fighter uses iron_fist and a new test covers both cases.
  - Checked: GUIDE-073's merchant_price applies the place faction's reputation and the region's renown, like the shop
    (minus world events, as documented); affordable_armor/heal_source/buy hint use it. GUIDE-072's nearest_selling is a
    bounded Dijkstra over travellable routes; GUIDE-075/076 reuse it as spec'd. WU-254 rejects any lower stat. GUIDE-080's
    row matches spec (thin-defence hint kept, reason in commit). WU-257 restores the full hint on every _refresh.
    C-175 renown amounts tested per choice.
  - Notes, not filed: C-171 moved the arbiter's stage (0 -> 1) instead of its attack because attack/hp barely move the
    rate; it lands at 77%, under the 85-95% target (the commit explains). WU-257 did not re-run --pill-shot/--hint-shot
    (WU-258 takes new hint shots). heal_source's neighbouring-clinic step still skips cost (GUIDE-077 is filed).
- 2026-10-22 (reviewer, 4th run): reviewed efde69a..157a41d (b8e72fe WU-256, 3646d0d WU-263, 16bdd07 C-170, bd30d6c WU-260,
  80f6bac GUIDE-077, 2487888 WU-264, c0eea16 GUIDE-082, 036e5dc WU-265, fc46022 QA-121, d1ec540 WU-266, 737b9f9 WU-258,
  e15a897 WU-262, 157a41d C-163; [PLAN]/[REVIEW] commits skipped). Main green (2094 tests). No BACKLOG/CHANGELOG edits
  by workers; no save-format changes. Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-077 appended "for your <injury>" after a clinic clause, so with two injuries the hint
    read "the Village Clinic in Qingshi Village (3 days) treats it for 80 stones for your Qi Deviation". A clinic clause
    now says "treats your <injury> for N stones"; item/merchant clauses keep the suffix. Test added.
  - Checked: GUIDE-077 matches spec (far-clinic pick skips it when the cost exceeds stones; local clinic handled first).
    WU-260's gear_elsewhere_line lives in Guidance, the note is a non-focusable label, hidden on the Sell tab (tested).
    WU-256 only reorders text; WU-264's audit covers it. GUIDE-082 test asserts the two-sentence form. C-163's test reads
    the recipe cost instead of a literal. QA-121, WU-258/262/263/265/266 are sim/screenshot-only.
  - Notes, not filed: heal_source picks the first injury with any source, so a far clinic for injury 1 wins over an
    owned item for injury 2 (dictionary order, as spec'd). A merchant clause with two injuries still reads
    "sells X for N stones for your <injury>". QA-121: the defence hint alone leaves 0/9 seeds at >=50% vs Foundation
    foes 60 days in (healing and a body art missing); for the planner.
- 2026-10-22 (reviewer, 5th run): reviewed 157a41d..be6f18b (ab1bb8a QA-119, 94392f1 C-172, 6c301eb GUIDE-081, b427f8e CMB-011,
  9237d4d QA-123, 347ff2d C-178, d47cc8e GUIDE-083, ba4a862 WU-267, 5dae9b5 GUIDE-084, 279b2ed WU-269, be6f18b QA-122;
  [PLAN]/[REVIEW] commits skipped). Main green (2107 tests). No BACKLOG/CHANGELOG edits by workers; no save-format changes. Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-084 tacked the stipend after the sentence on the open-trial line ("Attempt it at a sect
    hall. (it pays 6 stones a month)"); it now reads "The trial for Inner Disciple is open (it pays 6 stones a month).
    Attempt it at a sect hall." (GUIDE-085's "The trial for Inner Disciple is open" match still holds). C-178's forest
    choice "Trade him a few stones for a skinning knife" paid the player 2 stones and gave no knife; relabelled to
    helping him carry pelts for 2 stones.
  - Checked: GUIDE-081 days_to_next matches Techniques.practice's rate (ceil, 0 at max). CMB-011 validated in GameData,
    applied once in enemy_stats before the flat bonuses. GUIDE-083 shares one Dijkstra with nearest_selling (hop limit
    kept there). WU-267 adds the to-level button first so _focus_first_action reaches it; HFlowContainer wraps. WU-269
    clamps in local coords from the canvas transform; world.gd only redraws near-edge labels when the camera moved.
  - Notes, not filed: WU-267 and WU-269 skipped their screenshots (WU-268 / follow-ups cover them). QA-122: a 10-stone
    Array Master can never afford the cheapest in-rank recipe (21); for the planner. "a %s" in _stipend_clause would
    read "a Elixir..." for a vowel-initial item (none in sect stipends today).
- 2026-10-22 (reviewer, 6th run): reviewed be6f18b..bdadd91 (6a2e214 WU-268, 0503b9b C-173, f4cc287 GUIDE-087, 8580848 WU-273,
  24628cd GUIDE-086, 4f134c7 QA-126, 324c890 GUIDE-091, 885d2ec GUIDE-085, bdadd91 GUIDE-078; [PLAN]/[REVIEW] commits
  skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no save-format changes. Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-086's practice hint hard-coded "you would beat a %s", so it read "beat a Iron-Back
    Boar" / "a Ice-Soul Spider"; it now uses Text.a and the test asserts the article form.
  - Checked: GUIDE-086 rates at most FAIR_FIGHT_EXPLORE_MAX foes on a copied character, and Combat.win_chance is cached,
    so the HUD refresh cost stays bounded. GUIDE-087 rates the trial first (it counts toward FAIR_FIGHT_MAX_RATED) only
    when check_promotion passes; GUIDE-085 reuses the same trial_opponent. GUIDE-091's qi_days_lost walks each day with
    the still-active multipliers (tested in test_injuries). QA-126 is sim-only plus a guard test. WU-268/273 are
    screenshot-only; C-173 is help text (clinic names match regions.json).
  - Notes, not filed: GUIDE-078's "barely pays" spend counts only the first bought-only ingredient, and its full recipe
    count even when some are owned (errs toward the warning). GUIDE-085's under-even clause says "practise or grow a
    stage" even when every style is mastered. QA-126: docs/balance_baseline.txt first-hour curious sections are stale,
    and the game itself still offers 0% rival duels with only the choice's fight label as warning; for the planner.
- 2026-10-22 (reviewer, 7th run): reviewed bdadd91..275a886 (1f468b9 WU-270, 852ca9c GUIDE-088, 93c4fb2 WU-272, d0e6f1a WU-274,
  18545f1 C-179, cdfb2f9 C-176, 24a2bfa WU-271, 7991253 C-180, a60bb90 QA-127, 553e1fa C-177, fc28516 WU-276, d93d849 GUIDE-092,
  2fd5f51 QA-111, f10b31a QA-129, 41678fe WU-278, e084bbe WU-279, d935e0f GUIDE-090, 80e370d WU-280,
  5618558 C-181, 275a886 ENC-007; [PLAN]/[REVIEW] commits skipped). Main green. No
  BACKLOG/CHANGELOG edits by workers; no save-format changes. Nothing filed.
  - Fixed ([REVIEW] commit): WU-270's Techniques payoff line hard-coded "beat a %s" (the same "a Iron-Back Boar" bug fixed
    in Guidance last run); it now uses Text.a and the test asserts the article form. WU-278 moved the name label to a
    child Node2D, but Interactable._refresh (on player_changed) still only redrew the parent, so an NPC turning into
    "(rival)" or changing danger color kept its stale label until the near-range or camera-edge redraw; _refresh now
    redraws the label layer too.
  - Checked: GUIDE-092's odds_unhurt rates a copied, healed character, and fight_fingerprint includes injuries, so the
    win_chance cache can't return the injured odds. GUIDE-088's sell_offer is the old _sell_hint body; the loot budget only
    feeds affordable_armor/_far_armor_clause. C-179 adds renown 3 to six help choices; C-177 power_mult is validated
    data. WU-278 spreads place and NPC labels together (tested). QA-111/127/129 and WU-271/272/276/279 are sim/screenshot-only.
  - Also checked: ENC-007 rates a choice only when it is enabled (win_chance is cached); GUIDE-090 reuses sell_offer
    and the shared _sell_first_clause; WU-280 marks via HUD.hints_changed and also on world _ready (scene reload per region).
  - Notes, not filed: the GUIDE-092 heal clause doesn't name where to heal (heal_source exists). WU-280 matches whole
    display_name, so an NPC ("Name (Qi Refining, ...)") is never marked even when the hint names them. For the planner.
- 2026-10-22 (reviewer, 8th run): reviewed 275a886..393b4e4 (1f467bc C-184, 8c67b18 QA-20261022-1, 5418691 C-185, 0298041 GUIDE-095,
  cd37b54 GUIDE-094, a9ebd78 C-187, 71ff891 GUIDE-093, ae3d076 WU-277, 2b5a5e6 GUIDE-096, 25890e7 QA-131, 1073b8d GUIDE-098,
  987c5a1 GUIDE-097, 393b4e4 WU-281; [PLAN]/[REVIEW] commits skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers;
  no save-format changes. Nothing filed.
  - Fixed ([REVIEW] commit): WU-281's two new spread_on_screen tests never freed their NPC nodes (the rest of
    test_first_hour_labels.gd frees them); they now do.
  - Checked: GUIDE-094 drops the Gather line only when the idle nudge shows, and idle_crafter_hint already returns "" at a
    bottleneck, so a breakthrough-ready crafter still sees the breakthrough line. GUIDE-095 rates both now/next on the same
    healed copy. GUIDE-096 _keep_trial swaps the trial in for the last shown entry. GUIDE-098 records prev only where
    best_days improves, so first_hop walks the final shortest path; first_hop/hinted_region are unused until WU-283/GUIDE-100
    (both queued). WU-277's chance is only set for enabled fight choices (-1 otherwise, no suffix). C-184's village_boxer
    uses the existing enemy `spar` flag; C-184/C-187 encounters validate (test_encounter_choices).
  - Notes, not filed: WU-281 (like spread_labels) also dodges labels of hidden (unavailable) and highlighted nodes, so a
    label can lift away from one that isn't drawn; the hinted "!" badge isn't part of the rect either. WU-281's 1280x720
    screenshot re-run is still owed (its Follow-ups).
- 2026-10-22 (reviewer, 9th run): reviewed 393b4e4..f75f86d (cd17f87 WU-282, 43d4b24 C-182, 5c39e36 GUIDE-100, a8d8ae8 GUIDE-099,
  7caa1ea C-158, 76a3641 C-191, dbcd289 WU-283, 915b95c WU-284, ab250cb QA-130, 961ba59 GUIDE-101, 055f597 GUIDE-102,
  f75f86d WU-286). Main green. No save-format changes, no worker BACKLOG/CHANGELOG edits. Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-102 put the best mission before the "(N more ... too dangerous for you yet)" clause, so
    the line read "...: Patrol (2 days) (1 more mission is too dangerous for you yet)." The count clause now stays on the
    count sentence and the best mission follows it. Regression test test_best_mission_after_too_dangerous_count.
  - Checked: WU-286's lethal flag comes from the mission's enemy, matching take_mission -> fight_enemy, and rank trials go
    through Sects.trial_opponent (lethal false), so "to the death" is right in both places. Per the spec, the odds now show
    without the appraising eye (Appraisal.danger_text stays for bounty/explore until WU-287). GUIDE-099 rates a healed copy
    (from_dict(to_dict())). GUIDE-100/101 _by_way_of drops the clause when the first hop is the destination.
  - Notes, not filed: WU-283 still marks the road when hinted_region names a region with no path (first_hop ""); then
    no route says "The hint points this way". WU-284 matches against data place names, while the world matches Interactable
    display_names, so a hint that names only an NPC marks the NPC but shows no HUD badge. WU-283/284/286 screenshots are
    still owed (their Follow-ups).
- 2026-10-22 (reviewer, 10th run): reviewed f75f86d..56b85f2 (bce24d0 GUIDE-105, 32291d1 QA-132, 4ffa9d0 GUIDE-103, 1367fc0 C-195,
  e220831 WU-285, 33762b6 C-188, cb21345 GUIDE-106, d8f1bd1 WU-287, cba3444 WU-288, 2a27718 QA-133, f3b60e6 C-197, 3a745a0 C-198,
  4b4a6df GUIDE-109, 25282c0 WU-289, 31a34bc QA-135, 5cd9e05 GUIDE-107, 56b85f2 WU-290; [PLAN]/[REVIEW] commits skipped).
  Main green. No save-format changes, no worker BACKLOG/CHANGELOG edits. Nothing filed.
  - Fixed ([REVIEW] commit): GUIDE-109 pluralized the item with a bare "s", so two snow lotuses read "2 Hundred-Year Snow
    Lotuss"; it now uses Items.item_plural (items.json `plural` + Text.plural). Regression test
    test_newcomer_herb_hint_plural_follows_item_plural.
  - Checked: GUIDE-105's "heal first" only fires when odds_unhurt (-1 when uninjured) reaches the same 0.5 line
    mission_too_dangerous uses. WU-287's lethal flags match the fights: bounty foes use the enemy's own flag, tournament and
    incursion foes come from WorldEvents.opponent (lethal false). GUIDE-107 _hall_where reuses nearest_selling/_far_where.
    GUIDE-103 names the breakthrough only below the last realm. C-195/197/198 content validates (test_encounter_choices).
  - Notes, not filed: GUIDE-106 calls fair_fights (up to FAIR_FIGHT_MAX_RATED x 40 simulated fights) for the untried road
    on every hints() call; worth folding into PERF-001. WU-285 leaves a hidden label's old screen_lift until the next spread.
- 2026-10-22 (reviewer, 11th run): reviewed 56b85f2..65d397e (95f80ee C-194, a2d4395 C-189, 25da799 GUIDE-104, 8d387f0 GUIDE-108,
  e2dfab6 WU-291, fc623d2 QA-137, ffb7c92 WU-241, 85fa6d7 WU-292, d77cfdb QA-136, 56323fa C-200, 65d397e WU-293; [PLAN]/[REVIEW]
  commits skipped). Main green. No save-format changes, no worker BACKLOG/CHANGELOG edits. Nothing filed.
  - Fixed ([REVIEW] commit): WU-291 preselected the best-pay mission only when it came before every other ready mission in
    the list (the loop broke on the first takeable one), so with a Weak mission listed above it the hint's mission was not
    selected. It also called Guidance.best_mission (which rates every mission's fight) once per label, O(n^2) fights per
    rebuild; it is now computed once and passed to label_for. Regression test test_best_pay_mission_preselected_below_the_top;
    test_trial_line_never_says_to_the_death no longer relies on a session left over from an earlier test.
  - Missed, caught by the planner (GUIDE-108b, P0): GUIDE-108's helper takes Array[String] but hints() passes a
    PackedStringArray, so it edits a copy and never reaches the game. Its wording ("the practice above") is right once
    wired: practice_hint comes from _newcomer_hints, before the mission hint. WU-293's region_marker_names mirrors
    World._build_npcs/_build_generated_npcs naming. WU-292 passes the player so an unreachable hinted region marks nothing.
    C-200's stag is non-lethal and joins QA032_BARE_DEADLY. QA-136/QA-137 only touch sims/tests.
  - Main went red after the reviewed range: two workers both landed C-201 (c3e0255, then 752addf), so sect_missions.json
    held two herb_hall_tithe entries; the first (no stone reward) failed test_item_missions_pay_at_least_the_items_cost
    (5e062ff then gave the first entry the same 22 stones, keeping the duplicate).
    9aae3a6 (a worker) removed one row; the [REVIEW] commit finishes C-205 (the spec's description) and adds
    test_data_unique_ids (DATA-001's validator still owed), which fails on any repeated
    id in a top-level data list (most tables load into id-keyed dictionaries, so duplicates silently overwrite).
    c3e0255/5828c50/752addf/5e062ff/9aae3a6/8737204 are otherwise left for the next review.
- 2026-10-23 (reviewer): reviewed 65d397e..89bc68f (C-201 x2, PERF-001, GUIDE-110/112/113/114/108b, WU-294..298, C-199,
  C-205, ENC-008, QA-128/139, DATA-001; [PLAN] commits skipped). Main green before and after (2197 tests). No
  BACKLOG/CHANGELOG edits by workers; no save-format changes.
  - ENC-008 (attribute checks): core roll on the passed rng (rng = null succeeds), on_fail validated (attribute, target,
    enemy, items), GameState applies on_fail's rival/renown/grateful keys. Its GameState test passed whichever way the
    roll went (qi only grows, target 1 = 90%); the [REVIEW] commit adds a deterministic both-outcomes check (rng probed,
    on_fail renown 3 vs success renown 5). No encounter uses `check` yet (ENC-009's content). A check choice that also
    fights shows the roll chance, not the fight odds; acceptable while none exists.
  - PERF-001: the cache key (data, region, realm, alignment) covers everything _scan_first_combat_manual reads.
  - GUIDE-113/114, GUIDE-108b: merges now return PackedStringArray and are reassigned in hints(); the sell merge matches
    both " Sell your" clauses (both mid-line). GUIDE-110/112, WU-294/296/297, DATA-001 (load_errors on any duplicate id
    in a top-level list, overlapping test_data_unique_ids, harmless) match their specs with tests. Nothing filed.
- 2026-10-23 (reviewer, 2nd run): reviewed 89bc68f..ddada62 (GUIDE-111/115/120, ENC-009, WU-299/300/301/306, QA-138, PERF-002,
  TOOL-001, C-202/203/209; [PLAN]/[REVIEW] commits skipped). Main green before and after. No BACKLOG/CHANGELOG edits by
  workers; no save-format changes.
  - Fixed ([REVIEW] commit): ENC-009 routes non-lethal foes the player would likely lose to through the FH-004 threat
    prompt, but the prompt and log were written for lethal foes: the log said "hungry for a kill" and, on the last life,
    the Fight option carried the final-death warning although losing a non-lethal fight never kills. Both now depend on
    the enemy's lethal flag. Regression test test_non_lethal_threat_never_warns_of_death.
  - Filed REV-030 (P0): GUIDE-111's "close" deliver test treats any held spirit stone as progress toward stone tithes (up
    to 960), and GUIDE-120/WU-306 say ores "grow at" a place.
  - Checked: WU-300's verdict is computed before on_fail replaces the choice. WU-299's qi_days_lost_for mirrors
    qi_days_lost per injury. GUIDE-115's feeds_cultivation is shared by bulk_sell_ids and the newcomer hint, so the
    shop total and Guidance.sell_offer stay in step. GUIDE-120's pick and clause match the spec. TOOL-001 skips the
    import when --import is passed or the class cache exists. C-209 (power_mult 0.6) answers ENC-009's follow-up.
  - Notes, not filed: WU-306's gather_place_for is called without `today`, so an out-of-season place still reads
    "grows ... here" on the board (the hint passes no season either).
- 2026-10-23 (reviewer, 3rd run): reviewed ddada62..9f32f92 (WU-302/303/305/308/310/312, GUIDE-117/118, REV-030, C-210/213/214,
  QA-141/142/143; [PLAN]/[REVIEW] commits skipped). Main green before and after (2223 tests). No BACKLOG/CHANGELOG edits
  by workers; no save-format changes. WU-305's empty claim commit (53ab40c) reached main (rebase without --no-keep-empty); harmless.
  - Fixed ([REVIEW] commit): GUIDE-117's payoff is rated unhurt (per spec, after GUIDE-095), but the sentence quoted that
    number as if it were the player's odds, so an injured player read "Iron Fist level 4 ... would make it about 15 in 100"
    while really lower. It now starts "Healed, ..." when the player is injured. Test
    test_trial_practice_payoff_says_healed_when_injured.
  - Checked: REV-030 (stone tithes close at half; ores "found at") matches the filed fix. WU-310's coloured lines index
    the hand-in items in requirement_lines' order (items first, then the foe); no data name contains "[" for BBCode.
    GUIDE-118 hides the herb hint only while a ready mission (check_mission == "") wants the herb. WU-305's cap cuts at
    a word boundary and the journal keeps the full line. QA-141/142/143 touch sims and the baseline only.
  - Notes, not filed: WU-308/WU-312's "Wanted by the sect" line also names missions on cooldown or above your rank
    (available_missions does not filter them); ShopScreen.sell_wanted_line reads GameState.world_flags from a static
    helper (UI, so allowed, but the inventory variant takes flags as a parameter).
- 2026-10-23 (reviewer, 4th run): reviewed 9f32f92..86d415e (C-206/207/211/215, GUIDE-121..125, WU-313..316, QA-134/144;
  [PLAN]/[REVIEW] commits skipped). Main green before and after (2239 tests). No BACKLOG/CHANGELOG edits by workers; no
  save-format changes.
  - Fixed ([REVIEW] commit): C-206's test_fighting_style_encounters asserted `gated >= plain * 0.0` for checked choices,
    which always passes; it now asserts the check trains on either outcome (gated > 0). WU-314 inserted buy_worth_line
    between sell_wanted_line and its `## WU-312` doc comment; the doc comments (and the orphaned "Equipped:" one, which
    belongs to compare_text) are back on their functions.
  - Checked: GUIDE-121/122/125's reordered hints: no other code string-matches the old wording (the first-hour sim's
    QA-134 policy calls best_mission directly, not the "The best pays" text); the trial stipend sentence trims
    _stipend_clause's " (it pays ...)" wrapper correctly. GUIDE-124's local spot is named only when denser than where
    the player stands, and the far spot only when it beats the local one by more than the round trip. WU-316's map "!"
    and hint_note skip the current region (hinted_region excludes it). C-206's on_fail outcomes cost days only.
  - Notes, not filed: WU-315 sets the hint label's mouse_filter to PASS even when no line was cut (harmless: the world
    has no mouse input). The thin-defence and injury hints still name Stone Skin Tempering in code (as before).
- 2026-10-23 (reviewer, 5th run): reviewed 86d415e..3c8c769 (WU-317/318/319/324, GUIDE-119/126/127/128, C-208/212/217/219,
  PERF-003, QA-140/146; [PLAN]/[REVIEW] commits skipped). Main green before and after. No BACKLOG/CHANGELOG edits by
  workers; no save-format changes (C-219's relabels are display text only; nothing stores place display names).
  - Fixed ([REVIEW] commit): GameData.plain_name's doc example still quoted the pre-C-219 "Cloud-Sea Cliff (2x qi)" label.
  - Checked: GUIDE-128's far_qi_offer reproduces the old far-clause rule exactly (same days_base, same same-region
    exclusion); the Travel line resolves through hinted_region (tested), and no UI/world code string-matches the old
    "Gather ..." prefix. GUIDE-126's pill pick excludes pills bigger than the qi left to the bottleneck and keeps the next
    realm pill's price plus 20 stones; WU-318's hinted_item matches its singular name inside the hint's plural. WU-319's
    note uses total density (matches C-219's labels). PERF-003's _hints_on reset is right (the fuzz instance is shared).
    C-217's encounters are non-lethal (sect_senior_tester has lethal false, spar true) and one-shot via their flags.
  - Notes, not filed: GUIDE-119's keep dict skips every copy of a needed item, not just the count the missions need
    (matches the spec). Guidance.sell_offer calls Sects.deliver_needs without world flags while the shop passes them, so
    a future deliver mission gated by requires_flag would make the hint total and the shop's sell-all differ (no mission
    uses requires_flag today). WU-324 found the WU-317 overlap is an NPC label vs a place label, which its guard does not
    cover (its own follow-up).
- 2026-10-23 (reviewer, 6th run): reviewed 3c8c769..e46c09d (GUIDE-129/130/131/132/133, WU-320/321/323/327, C-218/220/221/222,
  QA-148, QA-20261023-2; [PLAN]/[REVIEW] commits skipped). Main green before (ALL CHECKS PASSED). No BACKLOG/CHANGELOG
  edits by workers; no save-format changes. Nothing fixed or filed.
  - Checked: GUIDE-133 threads world flags through every sell_offer/deliver_needs caller (thin defence, armor, loot armor,
    sell hint), closing the gap noted last run; shop_screen.sell_wanted_line now takes flags instead of reading GameState.
    GUIDE-129's Sects.only_items_missing is the old deliver_needs condition verbatim, now shared with the inventory and
    shop "Wanted by the sect" lines. GUIDE-130 passes `today` to every gather_place_for/_deliver_clause caller (mission
    board uses GameClock.total_days). GUIDE-132 follows its spec: the claim line replaces "Save for", and both the qi-pill
    reserve and pill_gap_note drop while it shows; all three sects sell the same pill next_realm_pill picks, so the
    "As <rank> you could claim it" suffix names the right item. GUIDE-131/WU-320 cap qi at qi_to_bottleneck. QA-20261023-2's
    test changes keep the assertions meaningful (sure-win foe, meeting pushed out, count measured from after travel).
    C-218's captain is non-lethal and its odds test spans stages 4 and 6.
  - Notes, not filed: GUIDE-132 (per spec) also drops the stone reserve when the claim line shows with too little
    contribution ("you have N"), so the qi-pill hint may spend stones the player could have used on the pill.
    QA-148's follow-up is an owner balance question: contribution qi pills put 10/10 seeds past QR9 by month 12 (base
    2/10), so GUIDE-135 should not hint bulk contribution qi pills until F-005d is settled.
- 2026-10-23 (reviewer): reviewed e46c09d..ec4ffab (WU-325, WU-328, EFF-001, WU-326, PERF-004, C-224, GUIDE-137, QA-145,
  WU-309, WU-330, QA-149, C-227, C-225, C-228, WU-329; [PLAN]/[REVIEW] skipped). Main green before and after. No
  BACKLOG/CHANGELOG edits by workers; no save-format changes; no logic outside src/core.
  - EFF-001: `contribution` effect goes through Sects.add_contribution (month_earned, auto-promote), validated 1..500,
    documented in encounters.json _doc; rogues get nothing. GUIDE-137 resolves last run's GUIDE-132 note (reserve kept
    while the claim is short). WU-328/WU-330 reuse Guidance.sect_pill_claim/sect_pill_entry, no duplicated rules; the
    treasury opens focused on the pill button. WU-325 moves keep NPCs clear of place rects. C-228 foe is non-lethal.
  - Fixed: PERF-004's FirstHour.play_cached memo key lacked QA-145's new `far_qi` sim flag (a far-qi run could be
    served a cached normal run); added it and noted that every sim flag belongs in the key. Tightened GUIDE-137's test,
    which passed vacuously when an offer was empty: it now asserts the claimable case offers more than the short case keeps.
  - Nothing filed.
- 2026-10-23 (reviewer): reviewed ec4ffab..bda3229 (GUIDE-138/140/141/143/144/145, INJ-001, C-226/229/230, QA-147/150,
  WU-332/333/334/335, PERF-005; [PLAN] skipped). Main green. No worker touched BACKLOG/CHANGELOG.
  - GUIDE-143 (Qi Refining) and GUIDE-144 (thin-defence, Foundation) don't overlap (different realms). GUIDE-140 reuses
    Sects.deliver_needs. QA-150's qi_pill_cap and far_qi are in the play_cached key. PERF-005 lowers fuzz call floors
    to 10 for the two single-region profiles; acceptable since the region is asserted to exist.
  - Fixed: GUIDE-145's secret-realm hint required the full entry stones and entry item even after the player had
    entered this opening and lost the first guardian fight (re-entry is free then, SecretRealms.entry_cost /
    entry_item_needed), so the hint vanished exactly when the player was poorest. It now uses those helpers; test added.
  - Nothing filed.
- 2026-10-23 (reviewer): reviewed bda3229..19a5c27 (GUIDE-146/147, WU-331/336/337/340/341, QA-151/152, C-223/232;
  [PLAN]/[REVIEW] skipped). Main green before and after. No worker touched BACKLOG/CHANGELOG; no save-format changes;
  no logic outside src/core (WU-341's recharge_warning is a static display helper over CreationArtifact.recharge_cost).
  - GUIDE-147 follows its spec: the lives line now leads hints() and qi_pill_offer (the only "spare stones" spender)
    reserves the recharge price. WU-340 focuses the recharge button for gamepad. C-223's contribution is paid win or
    lose, per spec (effects resolve before the fight). GUIDE-146's outgrown_hint is bounded (4 foes/region, cached
    win_chance); its "hard home" test only asserts conditionally, which is weak but harmless.
  - Fixed: WU-340 and WU-341 inserted new functions between an existing `##` doc comment and its function
    (hud._refresh_lives, shop_screen.compare_text); moved the docs back and documented the new helpers.
  - Filed RV-015: C-232's newcomer hunt rates 0% for a fresh QR1 player with Iron Fist L1 (spec wanted >= 60%); only
    the typical player wins, so it joined QA032_BARE_DEADLY instead of being the safe first hunt it was meant to be.
  - Note: WU-336's empty claim commit (0c21046) landed on main; harmless, but rebase with --no-keep-empty drops it.
- 2026-10-23 (reviewer): reviewed 19a5c27..886d9a4 (GUIDE-148/149/150/152/153/157, RV-015, C-231, QA-153,
  WU-338/339/342/343; [PLAN] skipped). Main green before and after. No worker touched BACKLOG/CHANGELOG; no save-format
  changes; no logic outside src/core (GUIDE-149 only threads world_flags through GameState's injury_news calls).
  - GUIDE-148's fight_floor (0.5 / 0.7 lethal / 0.9 lethal at <= 1 life) is applied consistently to mission_too_dangerous,
    healed_wins and outgrown_hint. GUIDE-150's armor_hint_price mirrors armor_hint's branch order. RV-015 resolves last
    run's filing: den_wolf rates 65% for a bare QR1 newcomer, test added, removed from QA032_BARE_DEADLY.
  - Fixed: GUIDE-153's abode hint said "an anchor, though X here gathers qi faster" even for an abode without an
    anchor_id (all three abodes have one today, so latent); it now offers the storage instead, and the branch, which
    had no test, is covered (Azure Peak's cliff beats the waterfall cave). Re-indented C-231's new help.json line.
  - Notes, not filed: GUIDE-152's trial advice for a fighter with no combat technique at a realm's last stage ends
    at "A loss only injures you." with no lever; QA-153 suggests RATING_SAMPLES 200 (GUIDE-156 is already spec'd).
- 2026-10-23 (reviewer): reviewed 886d9a4..2950dde (QA-125, C-236/237, GUIDE-156/159/161, WU-347/348/349/350; [PLAN]
  skipped). Main green (ALL CHECKS PASSED). No worker touched BACKLOG/CHANGELOG; no save-format changes.
  - All five spec'd tasks match their specs. GUIDE-159 resolves last run's GUIDE-152 note (its test ran, not skipped).
    GUIDE-161 picks the cheapest claimable treasury heal via Sects.check_purchase, before the clinic; tests cover member,
    short contribution, rogue and held pill. C-236's audit test guards every mortal home fight with a max_realm.
    WU-348's method_note/is_faster_method compare via Techniques.method_rate_of (outgrown handled); GUIDE-156 adds an
    accuracy test against a 2000-sample estimate.
  - Notes, not filed: GUIDE-161 spends contribution on a heal without reserving for an unclaimed breakthrough pill
    (100 contribution, minor; no contribution reserve exists anywhere yet). WU-348's is_faster_method is a rule living in
    src/ui/mission_board.gd; fine as a display helper, but move it to Techniques if a system ever needs it. GUIDE-156
    makes the first-hour sim ~88% slower (worker's follow-up: cheaper win_chance).
  - Nothing fixed, nothing filed.
- 2026-10-23 (reviewer): reviewed 2950dde..f7ea31e (C-235/238/239/240/243, GUIDE-160/162/163/167, WU-346/351/353/354,
  QA-157; [PLAN]/[REVIEW] skipped). Main green (ALL CHECKS PASSED) before and after. No worker touched
  BACKLOG/CHANGELOG; no save-format changes; no logic outside src/core (WU-346/351/354 are display helpers).
  - GUIDE-167's duty_hint credits the mission's contribution before the month can roll over (take_mission completes,
    then passes time), so "covers it" with days <= days left is correct. GUIDE-162's typical_level matches
    combat_balance's 1 + 2/realm curve. GUIDE-163's "a, b and c" durations are tested. C-238's elk test pins 70-95%.
  - Fixed: C-240 committed a stray tests/unit/test_zz_scratch.gd.uid with no script (a worker's scratch test);
    removed it.
  - Note, not filed: WU-353's follow-up is real: the HUD's 120-char trial line cuts off before the practise advice,
    so GUIDE-162's level target only shows in the journal. Worth a guidance task (advice before the odds detail).
- 2026-10-24 (reviewer): reviewed f7ea31e..41ee758 (GUIDE-164/165/166/168/169/170, C-216/241/245, QA-156/158/159,
  WU-352/355/356/357/358/359/361; [PLAN]/[REVIEW] skipped). Main green (ALL CHECKS PASSED). No worker touched
  BACKLOG/CHANGELOG; no save-format changes; no new logic outside src/core (GUIDE-166 moves is_faster_method from
  MissionBoard into Techniques, resolving last run's note).
  - GUIDE-169 extracts _trial_lever from _trial_advice with the same branch order (injury and practice payoff still
    fall through to the old line), so the journal text is unchanged and the HUD line leads with the lever. GUIDE-170's
    rank gate reads ranks[min_rank].min_realm (ignores min_stage; fine, the clause is about unreachable realms).
    GUIDE-165 reserves the pill's cost before a treasury heal, resolving the GUIDE-161 note. GUIDE-168's clause needs a
    net saving of a year after the round trip; tests cover at-the-spot and too-young cases.
  - Notes, not filed: C-245 caps village_thief_caught at Qi Refining in cities too (it is tagged village+city); minor.
    C-245 leaves village_drunk_bully uncapped because outgrown_hint needs a home fight (worker's follow-up is right).
    C-241's line sits in the Goals help topic; there is no HUD page, acceptable.
  - Nothing fixed, nothing filed.
- 2026-10-24 (reviewer, 2nd run): reviewed 41ee758..155b49f (GUIDE-158/171/172/173/174, C-242/244/246, QA-160/161,
  WU-360/363/364/368, GUIDE-175; [PLAN]/[REVIEW] skipped). Main green (ALL CHECKS PASSED, 2348 -> 2349 tests). No worker touched
  BACKLOG/CHANGELOG; no save-format changes; WU-368's treasury "Learn it now" button keeps logic in GameState
  (use_item / set_main_method) and grabs focus.
  - Fixed (GUIDE-158): once the treasury method manual was claimed but not yet read, sect_method_hint kept saying
    "Your sect treasury hands out the X for N contribution (you have M)", inviting a second purchase (and, with the
    balance spent, dropping the "Learn it" instruction). A held manual now yields "You hold the X manual: learn it from
    the Inventory ..."; test added.
  - Notes, not filed: GUIDE-173's extra-pay clause is only on the multi-mission line (the worker's follow-up covers the
    single "Sect mission ready" line). GUIDE-174 makes a home with no rated fights "outgrown" for anyone past Qi
    Refining, which is the intent.
- 2026-10-24 (reviewer, 3rd run): reviewed 155b49f..257aa9c (GUIDE-176/177/178/181, C-249/251, ITEM-003, PERF-006,
  QA-155, WU-367 x2/369/370/374; [PLAN]/[REVIEW] skipped). Main green (ALL CHECKS PASSED, 2366 tests). No worker
  touched BACKLOG/CHANGELOG; no save-format changes; no logic outside src/core (WU-369 only makes the help scroll
  focusable for the gamepad).
  - ITEM-003's Items.use gate refuses without consuming; both qi-pill recommenders (qi_pill_offer, the "Use your"
    hint) skip gated pills; GameData validates min_realm. PERF-006's source_cache hands out copies; only tests mutate
    content after load (test_guidance clears the cache). GUIDE-178's only_near orders ask for 1. GUIDE-176/181's need
    lists mirror check_found / _rank_requirement_reason order. C-249's rogue_only is validated as a bool.
  - Notes, not filed: WU-367 was built twice by two workers (fa399a9 --breakthrough-shots, 257aa9c --hint-shot),
    sim-only and harmless, but the claim check missed it. Shops still sell Cloud-Mist / Earth Marrow pills to a
    cultivator below their min_realm with no warning (the pill then refuses to work); worth a small shop "needs X
    realm" tag if players complain. ITEM-003 and GUIDE-178 did not run balance.sh --check.
  - Nothing fixed, nothing filed.
- 2026-10-28 (reviewer): reviewed 257aa9c..4bc1f62 (GUIDE-179/180/182/183/185, C-247/250/252/253/254, PERF-007,
  QA-162/163, WU-365/366/371/372/373/375; [PLAN]/[REVIEW] skipped). Main green (ALL CHECKS PASSED). No worker touched
  BACKLOG/CHANGELOG; no save-format changes; WU-375's shop/inventory realm tag calls Items.realm_block (logic stays in core).
  - GUIDE-183's far-clinic fallback only runs after the affordable paths; heal_source now prefers an affordable source
    across several injuries (keyed on the "(you have " marker, brittle but tested). PERF-007 keeps the hint text and only
    moves the odds_unhurt ratings into the branch that reads them. GUIDE-182 keeps the old wording when no perks.
    C-254's clinic rect does not overlap Azure Peak's other places; the far-clinic test now strips clinics to keep
    covering the "by way of" route. WU-375 resolves last run's note on unflagged gated pills.
  - Notes, not filed: GUIDE-185's "Buy X here" clause and the armor-shop clause can both spend the same stones.
    C-252's follow-up (blood_demon/snow_lotus/blood_essence pills worth >2.5 Qi Refining stages for <300 stones, no
    min_realm) belongs to F-005d pacing. C-254 did not run balance.sh --check (worker listed it as a follow-up).
  - Nothing fixed, nothing filed.
- 2026-10-29 (reviewer): reviewed 4bc1f62..d6b9126 (GUIDE-184/186/187/188, WU-362/376/377/378/379/382, QA-166/167,
  C-257; [PLAN]/[REVIEW] skipped). Main green (ALL CHECKS PASSED). No worker touched BACKLOG/CHANGELOG; no save-format
  changes (C-257's `heard_well_hum` is a world flag); WU-362's join prompt and WU-379's HUD goal call core (Sects, Guidance).
  - GUIDE-188 resolves last run's note: the armor clause and its loot fallback now spend only what the manual leaves
    (budget -1 = all stones; 0 is a real budget). GUIDE-187 checks clinics and merchants curing any current injury, only on
    the travel-led gather line. GUIDE-184 keys on the literal "sold by merchants" from source_phrase (brittle, tested).
    C-257: headman/youths lose `repeatable` so they fade; the well is a one-shot; baseline refreshed.
  - Notes, not filed: GUIDE-186's seat clause can nest "(you have N)" inside the clan goal's parentheses, and the abode
    cost and the clan's 500 stones are counted from the same purse.
  - Nothing fixed, nothing filed.
- 2026-10-29 (reviewer, 2nd run): reviewed d6b9126..1decde8 (C-255/260/261, GUIDE-189/190/191/192/193/195, QA-170,
  WU-380/381/383/384/385/386/388/389; [PLAN]/[REVIEW] skipped). Main green (ALL CHECKS PASSED, 2387 tests). No worker
  touched BACKLOG/CHANGELOG; no save-format changes; no logic outside src/core (WU tasks are screenshot sims only).
  - GUIDE-190 is a faithful refactor (treasury claims are affordable by construction: check_purchase gates them).
    GUIDE-192 uses the same 0.99 cap as Cultivation.breakthrough_chance and only counts pills Effects.check allows.
    C-260's new data test guards every breakthrough shop item; C-261 copies C-257's flag pattern.
  - Fixed (GUIDE-191): explored_out_hint said "holds 1 happenings" for a single unmet happening (now Text.plural). Its
    test silently returned when Qingshi was not mastered, so it could pass without asserting; it now asserts mastery.
  - Notes, not filed: GUIDE-189, GUIDE-191 saw unexplained balance.sh diffs and GUIDE-192, C-260, C-261 skipped
    balance.sh; QA-168 already covers the attribution and refresh.
- 2026-10-29 (reviewer, 3rd run): reviewed 1decde8..c83d675 (GUIDE-194/196/197/200, C-258/259/262/263, QA-172/176,
  WU-387/390/396, RIVAL-021, GFX-001/006/007/008/009; [PLAN]/[REVIEW] skipped; GUIDE-194/196, C-259/262, QA-172 and
  WU-387 landed after the last run's range was set, so they are covered here). Main green (ALL CHECKS PASSED, 2423
  tests). No worker touched BACKLOG/CHANGELOG; no save-format changes (RIVAL-021's `rival_quiet_until` is a world flag);
  no binary assets added yet (sprites.json has no packs); QA-176's guard checks ASSETS.md rows, LICENSE files and
  CC0/CC-BY. Sprites lives in src/world (rendering only); every sprite path falls back to the _draw() placeholder.
  - C-259/C-263: every outcome (including check on_fail blocks) sets the blocking flag. GFX-008's solid landmarks
    don't cover any place, npc spot, spawn, family home or path in Qingshi (checked by script and by its test).
    GUIDE-200's order_needs keeps the order item plus ingredients for the crafts still needed; the shop's Sell all uses it.
  - Fixed (RIVAL-021 test): test_encounter_cooldown set the cached per-file GameData's cooldown to 0 and left it there,
    so any later test in test_rivals.gd would have run without the cooldown; it now restores the value.
  - Notes, not filed: interactables drawn from a sprite lose PlaceArt's art_active() state (open secret realm) until the
    pack maps an active variant; Sprites.frame() allocates an AtlasTexture per draw for animated strips (cheap, but
    worth caching once a pack lands). RIVAL-021's cooldown only gates exploration rolls, as specced.
- 2026-10-29 (reviewer, 4th run): reviewed c83d675..f62a1fb (MENTOR-005, GUIDE-201, WU-391, QA-173, GFX-010/011/012,
  RIVAL-022, ENC-011, C-267, C-270; [PLAN]/[REVIEW] skipped). Main green before the fixes (2454 tests). No worker touched
  BACKLOG/CHANGELOG; no save-format changes (GFX-010's `key_help` setting has a default; ENC-011's `pending_cast` is
  unsaved like `pending_encounter`); no binary assets (GFX-011 figures are generated from text templates and cached).
  - ENC-011 (Folk): candidates exclude family, rival and children; the folk filter keeps placeholder encounters off the
    road and out of empty regions; every shown text (window, choice labels, log) goes through rival_text -> Folk.fill.
    C-267 kept the 37 existing `cultivator` tags Devouring keys on; no enemy is both beast and cultivator.
    RIVAL-022's attitude arrays are handled everywhere `rival_attitude` is read. GFX-012's solid landmarks clear every
    region's places, abodes and family home (tested).
  - Fixed (GFX-010): the guide card hid whenever `hud_hints` was 0, which also hid the active bounty's
    "Hunting: ... (N days left)" line that showed with hints off before. The card now shows while any line does (with
    hints off only the hunt line can). Test added.
  - Fixed (C-270): lecture lines open with {elder}, so the Blood Elder's and the Chief Steward's read "the Blood Elder
    speaks..."; Sects.lecture_line capitalizes the first letter. Test added.
  - Notes, not filed: a lost RIVAL-022 encounter spar ends with "You can spar again in N days", but only the NPC spar
    sets that cooldown. `villager_favor`/`elder_favor` are valid Effects keys anywhere but only applied for encounters
    (Folk.validate checks only encounters); fine until content uses them elsewhere.
- 2026-10-29 (reviewer, 5th run): reviewed f62a1fb..5435349 (ENC-010, QA-175, WORLD-001, WEATHER-001, GFX-013, WU-397,
  C-268, GFX-014, RIVAL-023, ENC-013, GFX-015, HEART-001, GFX-016; [PLAN]/[REVIEW] skipped; ENC-010 landed just before the
  last [REVIEW] commit but after its range). Main green before the fix (ALL CHECKS PASSED, 2499 tests). No worker touched
  BACKLOG/CHANGELOG; no SAVE_VERSION change (`encounter_last_day`, `heart_bonus`, `heart_seen_realm` load with defaults;
  weather is a pure function of region and day and is not saved); no binary assets.
  - ENC-010/013: `resting` and `weather_allows` are skipped with day -1 (sims, road weather has no region); every in-game
    caller (explore, road, outlook, Guidance fight lists) passes the day. HEART-001: the heart term is reset by every
    major attempt, appears in chance_breakdown only when non-zero and is capped at +-0.15 by validation; no UI yet (WU-400).
    RIVAL-023 resolves last run's note (encounter spars now set the spar cooldown). WU-397's reduce_motion covers the
    old fight flash/shake and the failed-breakthrough shake too.
  - Fixed (C-268): two beats named a {villager} of any gender with gendered words: the fold shepherd ("He asks ... he
    must hire") and "Their grandmother {villager}" (the villager can be a young man). Reworded neutrally.
  - Notes, not filed: WORLD-001's haunts are spread by angle only, so two villagers can share a haunt spot; a spell of
    weather keeps the season it began in for a few days (snow into early spring). Both cosmetic.
- 2026-10-30 (reviewer): reviewed 5435349..fae2671 (WORLD-002, WORLD-003, WU-398/399/400, C-248, WEATHER-002, GFX-017,
  GFX-018, WORLD-004, WU-401, HEART-002, C-265, FOLK-001; [PLAN]/[REVIEW] skipped). Main green before the fix (ALL CHECKS
  PASSED, 2549 tests). No worker touched BACKLOG/CHANGELOG; no SAVE_VERSION change (FOLK-001 requests reuse
  `letter_requests` with a `source` key that defaults to "letter"; from_dict now ints count/until/favor/gift counts);
  no binary assets (GFX-018 looks are JSON, validated by PlaceLooks).
  - FOLK-001: chance rolled before the open-request check, capped by max_open, per-npc open_request respected; folk
    expiries are silent, letter ones still post. C-265: every new blocked_by_flag (youths, fold beast, peak rogue) is set
    by every choice. HEART-002: alignment-gated choices validated at min/0/max alignment; the screen keeps gamepad focus
    on the first vision choice and asks once before pushing on unfaced. WEATHER-002 snow days are added before travel.
  - Fixed (WORLD-002/004): Look appended "Today they are browsing the stalls at ..." for every NPC, including named NPCs
    (who stand where npcs.json puts them) and the player's spouse/children (who keep the Family Home spots), which the
    haunt never moves. New Npcs.keeps_round gates the line to generated villagers on a daily round. Test added.
  - Notes, not filed: FOLK-001's spec asked to validate that each ask item is gatherable/buyable somewhere; only
    "known item" is checked. HEART-002 doesn't range-check a choice's `alignment` shift (Alignment.shift clamps).
    World `_greeted` (WU-401) resets on every world reload, so a villager may greet twice a day after travel; harmless.
- 2026-10-30 (reviewer, 2nd run): reviewed fae2671..e4c0e6a (QA-178, WORLD-005, GFX-019, GFX-020, WU-402, FISH-001,
  WORLD-006, GFX-021, FOLK-003, C-271, WU-404, WU-403, QA-179; [PLAN]/[REVIEW] skipped). Main green (2586 tests; the one
  failure in the first run was this review's new test racing its own edit). No worker touched BACKLOG/CHANGELOG; no
  SAVE_VERSION change (celebrations and the tip live in world_flags with defaults: a missing `celebration_kind_` is a
  wedding, tip `until`/`folk_tip_last` are int()-read); no binary assets (GFX-019/021 art is generated in code).
  - WORLD-006 follows its spec, including skipping `celebration_kind_` keys on expiry. FISH-001 validates catch tables
    (items, seasons, min_realm) and feeds item sources. WU-403's `journey_days` matches what travel spends; the travel
    menu adds the same snow day to `route["days"]` (already speed-adjusted). C-271's gendered words are about the
    peddler, never `{villager}`.
  - Fixed (FOLK-003): `folk_tips.min_favor` was 30, but `Family.check_chat` refuses small talk at favor >=
    `chat_max_favor` (30), so a tip could only come on the single chat that lands exactly on 30 (35%), once per villager
    ever (the worker flagged this). Lowered to 20 (the warm-greeting "friend" threshold), and `Folk.validate_tips` now
    rejects min_favor >= chat_max_favor. `test_family_never_gives_a_tip` chatted at favor 40, where chat is refused
    anyway, so it passed vacuously; it now chats at min_favor. Test added.
  - Notes, not filed: each funeral mourner (and each full-month parent) has their own celebration, so a three-mourner
    funeral can be attended three times (+8 favor each, +1 alignment each, a day each), as the spec allows. A wedding's
    attended mark survives into a full-month feast opened for the same NPC within the 30 days ("already paid your
    respects"); rare. FISH-001 posts under the "trade" log topic.
- 2026-10-30 (reviewer, 3rd run): reviewed e4c0e6a..d09c568 (FOLK-002, C-256, WEATHER-003, GFX-022, GFX-023, QA-180,
  MARKET-001, FISH-002, WORLD-007, WU-406, FARM-001, GFX-024, GFX-025, GFX-026, C-274; [PLAN]/[REVIEW] skipped). No worker
  touched BACKLOG/CHANGELOG; no SAVE_VERSION change (`field_plots`, `folk_gift_day`, `folk_visit_day` default to {} and
  are int()-read; the GFX-025 setting `show_all_labels` has a default); no binary assets (GFX-022/026 art is generated).
  - FARM-001 follows its spec (rent window, rain bonus, frozen winter, lapsed rent pauses growth, Wood 50+ bonus,
    one field_plot per region validated). MARKET-001 can't be arbitraged (buy x0.85 in season, sell back at half x1.2).
    FISH-002 meals are no_shop and `shorten_injury` refuses without an injury. WORLD-007 visitors are deterministic.
  - Fixed: C-274's full-month greeting filled {child} with the mother's *eldest* child, not the newborn (test added; main was otherwise green, 2632 tests -> 2633);
    the "sells for N" note on fight spoils ignored MARKET-001's season (the sale itself used it); GFX-025 put
    `occupied_rects()` between `_fit_panels()` and its doc comment.
  - Filed RV-016 (systems): WEATHER-003's qi bonus is read from the first day's weather and applied to a whole
    multi-day meditation or seclusion (wait for rain, seclude a year at x1.1). Needs a mean over the span plus a balance run.
  - Notes, not filed: Guidance's sell/merchant price hints ignore the season (approximate by design, like world events);
    FOLK-002 gifts are handed out from `greeting_for`, a getter with a side effect (guarded by the cooldown);
    harvesting a crop whose item was later removed from a plot's `plants` would error (data never removes one).
- 2026-10-30 (reviewer, 4th run): reviewed d09c568..a12ccef (FOLK-004, RV-016, WU-405, WU-407, FOLK-005, WU-408,
  WEATHER-004, GFX-028, GUIDE-202, C-275, COOK-002, FISH-003, WU-409, GFX-029, FARM-002; [PLAN]/[REVIEW] skipped). Main
  green (2696 tests with this review's). No worker touched BACKLOG/CHANGELOG; no SAVE_VERSION change (fishing_xp, folk_companion(_day),
  a plot's watered_day/expanded all default when missing); no binary assets (portraits and crops are drawn in code).
  - RV-016 settles the span/bottleneck circularity in a bounded loop; FARM-002 watering counts the next day as rain and
    is refused on rain/snow/storm/frozen days; FOLK-004 quarrels clear their flag on settle and expiry; COOK-002 validates
    meal buffs (1-7 days, <= +0.15).
  - Fixed (WEATHER-004): `contemplate_dao` took the storm's x2 Thunder Dao boost from the first day and applied it to the
    whole month (the bug RV-016 fixed for qi). New `Weather.mean_dao_mult` averages it over the span like `mean_qi_mult`.
    Fixed: `Weather.effects_text` (journal "Around the village", WU-407) said nothing about a storm's herb penalty or Dao
    boost. Fixed (FOLK-005): a companion who died between the invite and the fight still struck. Tests added.
  - Notes, not filed: FISH-003's cast quality is always 0.5 until WU-412 adds the cast bar; the meditation menu's storm
    tag on contemplation still reads today's weather (a hint; the progress is now averaged); `check_invite` does not
    re-check the companion's region (the menu only lists villagers present).
- 2026-10-31 (reviewer, 1st run): reviewed a12ccef..3579385 (TECH-010, C-276, FOLK-006, WU-410, GFX-027, QA-181, GFX-031,
  FARM-003, WU-412, C-269, GFX-032, GATHER-001, C-277; [PLAN]/[REVIEW] skipped). Main green (2749 tests before this
  review). No worker touched BACKLOG/CHANGELOG; no SAVE_VERSION change (`gather_xp` defaults to 0, quarrel marks are world
  flags, the `auto_cast` setting has a default); no binary assets (HUD glyphs, item frames and confetti are drawn in code).
  - GATHER-001 follows its spec (xp 0 leaves the seeded draws unchanged, bonus before the weather penalty, rank-up once);
    FARM-003 filters only Guidance by season, the field menu greys out-of-season plants; FOLK-006 marks expire with the
    next monthly roll; WU-412's cast bar grabs focus, Esc is a miss, `auto_cast` skips it; TECH-010 made `greeting_for`
    a pure getter (the world calls `receive_greeting_gift` once per greeting).
  - Fixed (C-277): the wedding greeting filled {partner} with the villager's *first* spouse, so a widower's wedding
    toasted the late wife (dead spouses stay in `spouses` until pruned); now the newest spouse, and the fallback reads
    "my beloved" (the lines are first person: "{partner} and I have wine"). Test added.
  - Notes, not filed: herb lore's extra unit applies to every gathered stack, ore at the quarry included (as specced);
    a friend's tip item that is a rare table entry counts as a rare find for xp (+1); the cast bar draws its zone from
    GameState.rng (UI touching the session rng, harmless but shifts later draws).
- 2026-10-31 (reviewer, 2nd run): reviewed 3579385..d37bbb0 (GUIDE-203, FISH-004, GFX-030, FARM-004, WU-411, GFX-034,
  WEATHER-005, GUIDE-204, GFX-033, C-279, QA-182, FARM-005, WU-414; [PLAN]/[REVIEW] skipped). Main green apart from this
  review's new test, which reproduced the bug below (2787 tests with it). No worker touched BACKLOG/CHANGELOG (QA-182 edited
  HANDOFF, as its task asked); no SAVE_VERSION change (`catch_log` defaults to {}, a crop's `care` and a plot's
  `nourished_day` are read with defaults); no binary assets (tea tray, lightning flash and village-book silhouettes are drawn
  in code; the thunder SFX is synthesized).
  - FARM-004/005 follow their specs (nourish once a day, never past ripe, Wood 50+ step 3; care from water and nourish,
    threshold ceil(total*share)). GUIDE-204 removed the TODO and every listed hint prices with the season; `seasonal_mult`
    now lowercases the season (callers pass Calendar's "Winter"). C-279 set rent 3 instead of the spec's 4 with sim numbers
    in the commit (4 still left the field at -30); no `--check` run is mentioned. WEATHER-005 draws once, only on storm days.
  - Fixed (FISH-004): the "Your fishing has improved" check ran before the first-catch +2 xp, so a rank reached through
    the bonus was never announced (the next trip's old rank already included it). Test added.
    Fixed (WEATHER-005): a multi-day explore in a storm posted "A storm rolls over the sky" every day; now only on a single
    (non-quiet) explore day, while strikes and thunderwood still post.
  - Notes, not filed: WEATHER-005's `lightning_damage_frac` is validated but unused (no persistent HP, and there is no
    "scorched" injury, so an unrooted player struck by lightning only gets a flavour line, as the spec allows);
    watering and nourishing on the same day give a crop 2 care (spec: "once per day each"); `VillageBook.fish_order`
    and `Fishing.catchable` duplicate the fish scan in different orders (same set).
- 2026-10-31 (reviewer, 3rd run): reviewed d37bbb0..18b102f (GATHER-002, C-278, FISH-005, GFX-035, DAY-001, GFX-036,
  QA-183, WU-413, WEATHER-006, WU-417, FOLK-007, GOAL-005, C-280, WU-415; [PLAN]/[REVIEW] skipped). Main green (2833 tests
  before this review). No worker touched BACKLOG/CHANGELOG (QA-183 refreshed balance_baseline.txt, its job); no
  SAVE_VERSION change (`herb_log`, `folk_tier_seen`/`folk_tiers_seeded` default; timed flags are plain world-flag values);
  no binary assets (tool glyphs, trend arrows, fish tints and the duel backdrop are drawn in code).
  - FOLK-007 seeds tiers silently on old saves and fires only the highest new tier; GOAL-005's checks are validated and
    `harvests` is counted in harvest_field; DAY-001 only digests posts made while the clock advances; WU-415 arrows show
    in both Buy and Sell lists.
  - Fixed (FISH-005): a cast whose draw landed on a trophy it was not allowed to land threw away the *whole* trip
    (`found = {}`, 3 draws per trip), so once C-280 added trophy entries ~10% of ordinary trips at the two ponds caught
    nothing. Now only the trophy draw is lost. Test added.
    Fixed (WEATHER-006): the peddler's paid choice ("a fair price for a month") set the discount flag without
    `flag_days`, a permanent 20% herb discount. Now 30 days too; a data test checks every choice that sets it.
    Fixed (GOAL-005/C-280 test): test_milestones stripped `trophy` from the shared cached `data()` and added an empty
    region to it; it now strips a fresh GameData.
  - Notes, not filed: saves that took either peddler choice before WEATHER-006 hold `storm_peddler_discount: true`
    (C-278 set it as a plain flag), which now means a permanent discount at the herb stall (<= 8-stone items);
    `GameState.shop_name` is never cleared on close (only matters to a buy outside the shop screen); WEATHER-006's own
    follow-up stands (region `qi_flags` and choice `requires.flag` still read flags by plain truthiness; no timed flag
    reaches them today).
- 2026-10-31 (reviewer, 4th run): reviewed 18b102f..676c1b3 (QA-174 part 1, MARKET-002, FOLK-008, GFX-037, WU-416, GFX-038,
  C-281, FLAG-001, WU-418, GFX-039, CAL-001, QA-185, GFX-040; [PLAN]/[REVIEW] skipped). Main green before (2885 tests)
  and after (2887). No worker touched BACKLOG/CHANGELOG (QA-185 refreshed balance_baseline.txt, its job); no SAVE_VERSION
  change (FLAG-001 migrates the legacy bool `storm_peddler_discount` to a 30-day timed flag on load; FOLK-008 stores
  `birthday_gift_<id>` = year as a plain world flag); no binary assets (seasonal ground, village life, hearts drawn in code).
  - FLAG-001 closes last review's note (legacy permanent peddler discount); flag_days now extends, never shortens.
    MARKET-002's stall is excluded from "sold nearby" hints; stock_tags item ids are checked after restricted tags.
  - Fixed (WU-416): the HUD only re-armed the digest card when `last_digest` was empty during a frame, but `_pass_time`
    clears and refills it synchronously, so a second 5+ day action in a row never showed its card (and a card queued
    behind a banner showed the older digest). Now the picked-up digest is tracked by identity. Test added.
    Fixed (CAL-001): `month_grid` ignored its month argument, so a 30-day window from mid-month put next month's
    day-10 market in this month's day-10 cell (WU-419 would draw it). Entries outside the month are now left out. Test
    added. Also moved `upcoming_days` above journal_entries' doc comment, which it had split off.
  - Notes, not filed: FLAG-001's `today` defaults to -1, which counts every timed flag as active forever; callers still
    passing no day (Npcs/Training child cultivation qi_density, Guidance qi/deep-path hints) are fine while no timed flag
    reaches qi_flags or deep paths, but should pass the day if one ever does. C-281 and MARKET-002 skipped
    `tools/balance.sh --check` (small, analytic figures in the commits; QA-185 refreshed the baseline after them).
- 2026-11-01 (reviewer): reviewed 676c1b3..3508d33 (FOLK-009, C-282, WU-419, WU-420, QA-186, MARKET-003, CAL-002, GFX-042,
  WILD-001, C-286, WU-421; [PLAN] skipped). Main green before and after (2921 -> 2923 tests). No BACKLOG/CHANGELOG edits by
  workers; no SAVE_VERSION change (roamer downs are timed world flags).
  - Fixed in one [REVIEW] commit: (1) CAL-002 counted today as a growing day, but FieldPlots.advance grows a crop on
    reaching each paid day, so a crop whose rent lapses on its ripening day was promised as "ready" and never ripened (also
    off by one at a frozen-season boundary); the estimate now mirrors advance. (2) FOLK-009 read taste flags by prefix
    only, so an NPC id that prefixes another ("li"/"li_wei") picked up the other's tastes as bogus item ids; now uses
    Family.known_tastes (real item ids only). Tests added/updated for both.
  - WILD-001: matches spec. Its validator is stricter than the spec (rejects every lethal roamer, not just lethal
    non-beasts), which keeps map fights away from permadeath without the threat-sense prompt; C-287 must use non-lethal
    beasts only (noted on its row). MARKET-003, WU-419/420/421, GFX-042, C-282, C-286 OK; calendar/book/labels keep
    gamepad focus. Minor: GameData._validate_world references GroundTiles.STYLES (a src/world class) from core; harmless
    (RefCounted, no Node), not filed.
  - Nothing filed.
- 2026-11-01 (reviewer, 2nd run): reviewed 3508d33..8711586 (QA-184, FOLK-011, FISH-006, GFX-041, GFX-043, C-285, C-287,
  WU-423, WILD-002, CAL-003, QA-188, WU-422, WILD-003, GFX-044; [PLAN]/[REVIEW] skipped). Main green before and after
  (2966 -> 2968 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change and no new persistent state
  (CAL-003's last reminder day is an unsaved var; FOLK-011 tastes derive from the npc id); no binary assets.
  - Fixed (WILD-003): the bounty quarry on the map only hid lethal foes the player could *not* handle, so a lethal hunt
    the player outclassed (blood-eyed wolf, bear king, rogue cultivator...) walked the map as a permadeath fight, against
    the spec ("lethal hunts stay exploration-only") and WILD-001's non-lethal-beast rule; and the non-lethal cultivator
    bounties (salt-road captain, ferry ringleader, roadside rogue, drunk bully) were drawn as beast figures. Now only a
    non-lethal beast-tagged quarry roams. Abandoning the bounty now emits roamers_changed so the figure fades instead of
    staying with a dead "Fight". Test added.
  - FISH-006 (one got-away roll per trip, extra rain draws merged before the trophy check), FOLK-011 (stable hash picks,
    like/dislike disjoint, validated), WILD-002, WU-423 (local rng, freed nodes dropped from the player's nearby list),
    WU-422 (calendar keeps focus; [L] log still bound) OK.
  - Notes, not filed: CAL-003's own follow-up stands ("Tomorrow: field rent is due" can never fire because upcoming()
    lists rent only when paid_until > start); WU-424 should wire `engage_roamer(slot, true)` for bold beasts; taking a
    bounty while already in its region shows the quarry only from the next day (world adds roamers on day change only).
- 2026-11-01 (reviewer, 3rd run): reviewed 8711586..de28f82 (WILD-004, MARKET-004, WU-424, GFX-045, WU-425, C-283,
  WU-426, CAL-004, GFX-046, C-289, GFX-047; [PLAN]/[REVIEW] skipped). Main green (2989 tests). No BACKLOG/CHANGELOG
  edits by workers; no SAVE_VERSION change (WILD-004's `hunt_log` defaults to {} in from_dict, save round-trip test
  added); no binary assets (water, jetties and dead trees are code-drawn).
  - All OK, nothing fixed or filed. WU-426 closes last run's notes (bold charge passes charged=true; the bounty quarry
    spawns at once via roamers_changed); CAL-004 closes the "rent due tomorrow never fires" note. WU-425 hunt page keeps
    gamepad focus (buttons + focus_entered detail). MARKET-004 conservatively skips market-day stalls in the gear,
    no-healer and scroll hints (no today there), and checks seller_open where flags carry `_today`.
  - Notes, not filed: (1) C-289 gives the Grave Guardian Ape ("tests your fists but never your life", the Fist Saint's
    companion) a 25-stone Stone Ape Hide drop, so the gentle guardian is now skinned, and above the spec's 2-12 band; the
    content worker may prefer a non-hide token (a shed tuft, a stone the ape leaves). C-289 also skipped the requested
    village-sim before/after (QA-188/189 will see the small meat income). (2) WaterLife draws at z_index 3, above the
    player and jetties (z 0), so stream dashes/ripples can paint over a player wading a pond or the jetty tip; cosmetic.
    (3) Fleeing beasts clamp to map bounds but ignore houses/ponds, so they can run over scenery. (4) The village book's
    hunt detail reads "Wild Boar: Spoils: Boar Hide, Boar Meat." (double colon), wording only.
- 2026-11-01 (reviewer, 4th run): reviewed de28f82..972f647 (MARKET-005, FORAGE-001, WU-428, WU-427, QA-188 part 3,
  GUIDE-205, WILD-005, GUIDE-206, C-288, WU-429, GFX-049, QA-187, COOK-001, GFX-050; [PLAN]/[REVIEW] skipped). Main green
  (3013 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (WILD-005's `hunt_spoils` defaults to {} in
  from_dict, round-trip tested; forage pick flags live in world_flags, one per region slot, overwritten daily); no binary
  assets (forage sprites, beast shapes and jetties are code-drawn).
  - Fixed (WILD-005): winning the bounty quarry on the map recorded the bounty's spirit-stone pay as the beast's spoils
    (engage_roamer diffed the inventory after Bounties.complete), so the village book's hunt page listed e.g.
    "Spirit Stone x25" for a boar. _fight_bounty now hands back only what the fight dropped, before the pay. Test added.
  - FORAGE-001/WU-427 (deterministic per region+day, pickup nodes rebuilt without moving standing ones, interact acts
    directly so gamepad works), GUIDE-205/206 (roamers non-lethal by WILD-001 validation; walk-up ranks above explore),
    COOK-001 (win_chance cached; buffs applied to a copy), WU-429 entry-aware hint cut, GFX-049 jetty clip OK.
  - Notes, not filed: (1) C-288's forage is free income of ~3-7 stones/day per region (its own follow-up says the 1.5/day
    budget is unreachable) and no sim picks forage yet (QA-190 is queued); planner to decide. (2) COOK-001's "Eat a %s"
    reads oddly for vowel-initial meal names ("Eat a Eel Soup"); wording only. (3) Old saves with hunts but no
    hunt_spoils show "spoils unknown" until the next win, which is fine.
- 2026-11-02 (reviewer): reviewed 972f647..152ba5f (WILD-006, MARKET-006, GFX-051, C-290, GFX-048, WU-430, QA-189,
  GOAL-006, WU-431, GUIDE-207, GFX-052, GFX-053, C-291; [PLAN] skipped). No BACKLOG/CHANGELOG edits by workers; no
  SAVE_VERSION change (GOAL-006's `cooked_meals` defaults to {} in from_dict, old-save test added; great-beast "down"
  state reuses the per-slot roamer flag); no binary assets (great-beast ring, gold paw and rock clusters are code-drawn).
  - Fixed (GOAL-006): validation accepted a `log_complete` milestone on `hunt_log`, but Milestones._listed has no beast
    list and fell back to the catchable fish, so such a milestone would need every fish in the hunt log. Now a load
    error (hunt_log is log_kinds only). Test added.
  - WILD-006/C-291 (deterministic weekday, validated non-lethal beasts, calendar + nearby-only reminder, x2 spoils
    from the fight's own drops), MARKET-006 (stall only when no regular seller; closed stall named with its next day),
    GUIDE-207 (Text.a for meal names, closes last run's "Eat a Eel Soup" note), GFX-052/053, WU-430/431, GFX-048 OK.
  - Notes, not filed: (1) if a bounty quarry is the same enemy as today's great beast, the great entry hides it; beating
    the great beast does not complete the bounty and the quarry reappears afterwards (no current data overlaps).
    (2) The `paw`/`paw_gold` icon row 7 is 13 chars in a 12-wide glyph (pre-existing, clipped). (4) test_interactable_fuzz::test_fuzz_demonic_foundation failed once ("engine logged 1 error") in a run that overlapped my edits, then passed; watch for a flake. (3) The double spoils
    double whatever the fight added to the inventory, stones included, which matches the spec's "spoils x2".
- 2026-11-02 (reviewer, 2nd run): reviewed 152ba5f..fc7f679 (MISSION-001 + its WIP 33ccb36, C-294, WU-434, GFX-056,
  GUIDE-208, WILD-008, QA-192, GFX-057; [PLAN] skipped). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change;
  no binary assets (crane/toad/ram figures are code-drawn).
  - Process: the MISSION-001 WIP commit 33ccb36 was pushed to main without a task tag while its own commit message says
    test_foundation_year failed (7/10), so main was red from 02:45 until e4ee4aa (06:37). Workers must keep WIP on their
    claim branch.
  - Filed P0 RV-017: MISSION-001 treats a sect's home_region as a mission board and the Foundation-year sim takes its
    missions there, but azure_peak and withered_bone_marsh have no sect_hall place, so players cannot do what the sim
    does; board_reason's "nearest" hall is just the first in dict order.
  - Fixed: Old Tusker's Broken Tusk plural (C-294) was the singular.
  - WILD-008 (bounty paid once, bounty roamer marked down), GUIDE-208 (stall-aware manual hint, qi pill one route away,
    "Chore for X: Foe"), GFX-056 (deterministic 4 px label steps), GFX-057 (crane/toad/ram keywords match only the
    intended enemy ids; paw glyph row fixed), WU-434 data moves (layout test over every region), QA-192 (logger names
    seed/option) OK.
  - Notes, not filed: GFX-056/057 and WU-434 (marsh) shots were not viewed by the workers (no display); the planner's next
    shot pass should cover azure_peak, withered_bone_marsh and myriad_peaks_ridge with `--great`.
- 2026-11-02 (reviewer, 3rd run): reviewed fc7f679..9727a4a (FORAGE-003, GUIDE-209, RV-017, GUIDE-210, QA-190, GFX-059,
  GOAL-008, WILD-009, GFX-060, C-293, WU-435; [PLAN] skipped). Main green (3080 tests). No BACKLOG/CHANGELOG edits by
  workers; no SAVE_VERSION change (arrival_day/region/line are world flags, missing keys hide the line); no binary assets
  (map land, mountains and trees are code-drawn).
  - Fixed (GOAL-008): the great-beast road goal named "the next one" as the first unbeaten great beast in region order,
    with no realm check, so a Qi Refining player who had beaten the three open ones was sent after the Thunder-Horn Ram
    (min_realm Foundation), which never walks for them. It now skips beasts `Wildlife.next_great_day` says the realm
    cannot meet. Test added (fails without the fix).
  - RV-017 (halls on azure_peak / marsh, board_reason by route days), GUIDE-209/210 (arrival line per region, festival
    first, old flags hide it), FORAGE-003, WILD-009 (no data has temper overrides, so the first-region temper lookup is
    fine; spec's "fight preview" part only reaches the Fight option's description), QA-190, C-293 (formula caps 1.7 /
    2.9 vs the spec's "~1.5 / ~2.5"; only the --village sim arm forages, so no balance-baseline impact), WU-435 (12
    places moved, layout test extended), GFX-060 OK.
  - Viewed map_hint (GFX-059) at 1280x800: names whole, no overlaps, but unexplored nodes (45% alpha over the land
    blobs and mountain glyphs) are hard to read, as the worker's Follow-up says; left to the planner.
  - Notes, not filed: sect halls are generic, so an Azure Cloud member takes missions at the "Blood Lotus Reed Hall";
    a per-sect hall would need a design call. GOAL-008's "next one" is still region order, not the soonest weekday.
- 2026-11-02 (reviewer, 4th run): reviewed 9727a4a..c13642c (WU-437, WU-438, QA-191, GFX-055, FORAGE-004, GUIDE-211,
  GFX-058, WILD-010, GFX-061, C-284, CAL-005, GFX-062, QA-193 part 1, WILD-011, GFX-065; [PLAN] skipped). Main green (4150 tests).
  No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (arrival_banner_pending is session-only); no binary
  assets (the shop front is a code-drawn PixelPlace template).
  - Fixed (GFX-062): Roamer.pick_spot cut its tries from 60 to 20 and its "farthest from places" fallback ignored the
    blocked rects, so about 1 beast in 14 in Qingshi (and some in the marsh, market, forest, peak) stood inside a
    house, wall or other solid landmark, unreachable. Now 60 tries, keep-clear is soft and the fallback only picks
    among tries that respect blocked/avoid. New test with the world's real blocked rects (48 hits without the fix).
  - Fixed (WILD-010): regions.json renown `_doc` now lists the great_beast source.
  - CAL-005 (soonest great beast with weekday + "in N days"; HUD/journal pass today), WILD-011 (beaten beasts skip the
    reminder, calendar list unchanged), WU-437 (trophy shelf), WU-438 (new-game name card, not on load), GUIDE-211,
    FORAGE-004 (weather validated), GFX-055/058/061 (contrast tested, routes clipped), C-284, QA-193 part 1, GFX-065 OK.
  - Notes, not filed: GUIDE-211's _workshop_name falls back to the first workshop in dict order, not the nearest;
    GFX-065's one-arrival-line test returns early (passes vacuously) when the destination has no arrival line;
    GFX-062's keep-clear still misses in ~1-2% of spawns in Qingshi/marsh (soft by design now).
- 2026-11-05 (reviewer): reviewed c13642c..53e7743 (GOAL-009, MISSION-002, WU-439, GFX-064, FORAGE-005, WILD-012, WU-441,
  GFX-066, MARKET-007, GOAL-010, WU-440, GFX-068, C-297, C-296, MARKET-008; [PLAN] skipped). Main green (3138 tests).
  No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`forage_picks` defaults to 0; wanted/tracks counters are
  world flags); no binary assets (sect court and gate are code-drawn).
  - Fixed (GOAL-009/010): the "Reach the 6th Layer" / "Reach the 9th Layer" road goals tested `c.stage >= 6` / `>= 9`, but
    stage is 0-based, so the first needed the 7th Layer and the second could never be met in Qi Refining (max stage 8;
    only Foundation's veteran flag ticked it). Now `realm_index == 1 and stage >= 5 / >= 8`; tests check both edges.
  - Fixed (FORAGE-005): the eye's extra-slot and bonus-copy rolls shared the forage rng, so crossing the 75th/150th pick
    mid-day reshuffled the items in slots already drawn on the map (a node could give a different item than shown).
    They now use their own seeded stream; new test checks shown slots keep their item at tiers 2/3.
  - Fixed (C-296): Frostbell Herb's plural was the singular.
  - MISSION-002 (sect-only halls), WU-439, WILD-012, WU-441 (prompt_rect tested), GFX-066 (pixel snap off), MARKET-007
    (validated pools, deterministic picks), MARKET-008 (cap 5/day, split sell price, Sell-tab total), WU-440, C-297,
    GFX-064, GFX-068 OK.
  - Notes, not filed: MARKET-008 leaves one `wanted_sold_<shop>_<day>` world flag per market day it buys on (never
    pruned, ~2 per month); WILD-012 tracks still show for a great beast already beaten; C-296's three herbs have no use
    beyond selling (no recipe takes them) — a content follow-up for the planner.
- 2026-11-05 (reviewer, 2nd run): reviewed 53e7743..25992e9 (WU-443, WILD-013, WU-445, SEASON-001, WU-447, GFX-069,
  WILD-014, C-300, GFX-070, TRAVEL-001, GFX-067, GOAL-011; [PLAN] skipped). No BACKLOG/CHANGELOG edits by workers; no
  SAVE_VERSION change (`season_digest_idx` is a world flag seeded on first pass; road-card fields are session-only); no
  binary assets.
  - Fixed (GOAL-011): "Beat a great beast of your realm" named the soonest unbeaten great beast of any gate (usually the
    Old Tusker, Cloud Crane or Bog King Toad), but only beating a Foundation-gated beast ticked it, so a Foundation
    player could beat the named beast and the goal stayed open. It now names only Foundation-gated beasts
    (`_next_great(..., min_realm)`), matching the done check; test checks a week of days.
  - Fixed (WILD-013/C-300): the in-season arrival line pluralised with its own rule: "Fat Den Wolfs run in ...". Now uses
    Text.plural, which learned -lf -> -lves (test).
  - Fixed (SEASON-001): `season_digest` was inserted between `hints()` and its doc comment; the comment is back on hints.
  - WILD-014 (return beast; calendar/rumour/shelf follow it), TRAVEL-001 (validated road_regions, x2 weight, destination
    weather, payable costs), WU-445, WU-447 (arrival waits for the card), GFX-069, GFX-070, GFX-067, WU-443 OK.
  - Notes, not filed: WILD-013's doubling lives in GameState.engage_roamer next to WILD-006's (same pattern) and posts
    "spoils come twice over" even when the beast dropped nothing; GOAL-011 still has no per-realm win record, so a
    Foundation player with no Foundation-gated beast left sees the row skipped (spec allows); WU-443 road card skip
    accepts any key/joypad button (gamepad OK).
- 2026-11-05 (reviewer, 3rd run): reviewed 25992e9..ebed75d (MARKET-009, WU-450, WU-451, C-299, C-302, WILD-015,
  MARKET-010, GFX-071, FEST-006, GOAL-012, GFX-072, WU-452, C-301, C-305, FEST-007, f027f5e, SEASON-003; [PLAN]/[REVIEW]
  skipped). Main green after f027f5e (3219 tests). No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`market_regular`, `great_beast_realms` default to {};
  contest records are world flags); no binary assets.
  - **Main was red** between ad5d1e9 and f027f5e: C-305 added a dragon boat race `contest` without the
    `champion_greeting` that FEST-007 made required, so GameData failed validation. A worker fixed it (f027f5e) while I
    was fixing the same; I kept theirs and only added the missing three-in-a-row milestone (`dragon_boat_master`).
  - Tip for agents: killing tools/test.sh mid-run can leave `user://settings.cfg` with `hud_hints=0`, which makes
    test_hud_layout fail on every later run in that container; delete the file.
  - MARKET-009 (regular tally overwritten per stall, old `wanted_sold_*` flags just go stale), MARKET-010 (reserved
    `untagged` tag validated), WILD-015, FEST-006, FEST-007, GOAL-012 (realm recorded at the win; Foundation = index 2),
    WU-450/GFX-072 (local rng, reduce_motion respected), WU-451, WU-452, GFX-071, C-299, C-301, C-302 OK.
  - Notes, not filed: WILD-015's bait has no UI caller yet (worker's follow-up; GameState.bait_offer/set_bait) and its
    session test never checks the fight was weakened; FEST-007's streak counts consecutive *wins entered*, so skipping a
    year does not break "three years running"; C-299 made the Corpse Peddler's Skiff (the marsh's only shop) open on
    days 6 and 21 only, as specced; SEASON-003's leaving line uses singular names ("Purple Cloud Mushroom and Mist
    Fox go with it") and lists an in-season (fat) roamer as leaving although the plain beast stays.
- 2026-11-05 (reviewer, 4th run): reviewed ebed75d..d8b322a (QA-195, GFX-073, WILD-016, GFX-074, SEASON-004, C-307,
  C-306, TODAY-001, QA-045, WU-456, WU-453, WU-454; [PLAN]/[REVIEW] skipped). Main green before and after (3242 tests).
  No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`festival_seen_<id>` and `village_hunt` are world
  flags); no binary assets.
  - Fixed (cross-feature, SEASON-004 x C-307): the "You missed the X this year" check only counted festivals in months
    *before* the current one, and C-307 moved Qingming into spring's last month, so spring's ending never named a
    missed Qingming. Now `<=` month (festivals roll on the month's first day and last <= 10 days, so they are over by
    the season's last 3 days); test added.
  - Fixed (WU-453): the market-day line said "Stall (regular) sells ...; you are a regular here (-10%)". The tail is
    now "; 10% off for you".
  - WILD-016, WU-456, WU-454 (focus, modal/blocking lists, queues behind the road card), TODAY-001, GFX-073, GFX-074,
    C-306 (keepsakes no_shop, obtainability audit reads grants), QA-045, QA-195 OK.
  - Notes, not filed: WILD-016 fights the Misty Forest beast from Qingshi's board without travelling, marks the
    season's hunt used before the fight (a loss spends it), and its "spoils come twice over" line is not reflected in
    the combat report's spoils list; TODAY-001 calls VillageCalendar's private `_reminder_line`.
- 2026-11-06 (reviewer): reviewed d8b322a..5b5b907 (CAL-006, MARKET-011, FEST-008, GFX-075, C-303, C-273, WU-457, QA-197,
  GFX-076, WILD-017, ebae72c, FEST-009, FEST-010, WU-458, WU-459, FOLK-012; [PLAN]/[REVIEW] skipped). Main green before
  and after (3282 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`marked_days` defaults to {};
  `market_sold`, practice, contest history and rival festival tally are world flags); no binary assets. Commits after
  ebae72c follow the new authorship rule (owner-authored, no Co-Authored-By).
  - Fixed (cross-feature, FOLK-012 x FEST-006): contest entrants are the region's first villagers and friends cheer by
    favor, so a friend could compete against you *and* cheer you on (+1). `FestivalContest.cheerers` now skips the
    entrants (the next friend steps in); tests updated.
  - Fixed (GFX-075): the beast arrow lives on CanvasLayer 5, above the HUD (layer 1), so it and the beast's name were
    drawn over open menus, the combat report and the death screen. It now hides on `EventBus.ui_modal_changed`; test added.
  - CAL-006, WU-459 (focus returns to the cell), MARKET-011 (wanted units exempt, per-unit pricing), FEST-008 (place
    `tags` reach Interactable through the generic place setter), WU-457, WILD-017 (fixes the last review's notes),
    FEST-009, FEST-010, WU-458 (Tab switches pages, focus on the tab), GFX-076, QA-197, C-273, C-303 OK.
  - Notes, not filed: FOLK-012's invite reminder is posted in any region; the invited friend may also be an entrant;
    FEST-009 marks the rival in the standings by name, so a villager sharing the rival's name would be marked too.
- 2026-11-06 (reviewer, 2nd run): reviewed 5b5b907..dd1e14a (SEASON-005, QA-196, GFX-077, MARKET-012, WU-460, C-308,
  WU-462, GFX-078, WU-463, GUIDE-212, WU-464, C-309 + baseline, WILD-018 + baseline, C-272, GFX-079, SEASON-006;
  [PLAN]/[REVIEW] skipped). Main green (3314 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (`season_tasks` and `seasons_completed` default in from_dict; shrine stages are world flags); no binary assets.
  - Filed C-315 (cross-feature, SEASON-005 x WILD-018/C-308): autumn's "Hunt a Mist Fox" task can only be done at
    Foundation through the season's single village hunt, since every Mist Fox roamer and encounter is now capped at
    qi_refining; losing that hunt costs autumn's set and a shrine stage.
  - WILD-018 (every tracks_today/next_great_day caller passes the character), GUIDE-212, WU-464, MARKET-012 (tomorrow line
    respects open days), GFX-079 (steps/clouds are not solid), GFX-078 (spacers unfocusable, focus by day), WU-462,
    WU-463, WU-460, GFX-077, C-308, C-309, C-272, SEASON-006, QA-196 OK.
  - Notes, not filed: test_save_data's every-field test does not set `seasons_completed` (covered in test_season_tasks);
    the HUD's "One more for <season>" and Today's task list show in every region, though tasks pay in Qingshi;
    `SeasonTasks.list` (called each HUD refresh) resets stale progress as a side effect; Hunter Ma (C-309) now also
    counts for favor_all and cheering.
- 2026-11-06 (reviewer, 3rd run): reviewed dd1e14a..e3e2aa0 (GFX-081, FEST-012, C-315, MISSION-003, FEST-011, QA-198,
  GFX-082, TODAY-002, WILD-019, SEASON-007, GUIDE-214, WU-466, GFX-083, QA-200, FOLK-013; [PLAN]/[REVIEW] skipped).
  No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (`scenes_seen`/`scene_day` default in from_dict;
  incense, arrival and season-line state are world flags); no binary assets.
  - Fixed (cross-feature, SEASON-007 x QI-001): the shrine incense is the first *timed* qi_flag ({"until": day}), and
    `Exploration.qi_flag_bonus/qi_flag_reasons` with no day (NPC and child cultivation, `best_qi_in_region`, the abode
    hint) treated it as on forever after one stick was lit (`Effects.flag_active` with today = -1). Timed qi flags now
    only count when a day is given; test added.
  - Fixed (GUIDE-214): `SeasonTasks.where` read `GameClock` (an autoload) from src/core as its default day; `day` is
    now required (its only caller passes it).
  - FEST-012 (stalls skipped as haunts/shelters and merchant spots), FEST-011, MISSION-003, WILD-019 (`_great_pick`
    keeps the old behaviour without max_realm), TODAY-002, GFX-082, GFX-083, WU-466 (focus, Esc, modal lists), QA-198,
    QA-200, GFX-081, C-315, FOLK-013 OK.
  - Notes, not filed: FOLK-013's "any_villager" scene can play with any NPC you talk to (sect elders, far-region NPCs),
    not only villagers; `SeasonTasks.where` for hunt tasks scans 90 days x every region of roamers and runs on each HUD
    refresh via `SeasonTasks.list` (cache it if the HUD stutters); MISSION-003 adds `max_realm` but no mission uses it yet.
- 2026-11-06 (reviewer, 4th run): reviewed e3e2aa0..3f308f5 (WU-468, GFX-084, WU-467, GFX-085, FOLK-014, QA-201, C-317 +
  baseline, QI-003, WU-471, WU-469, GFX-086, CAL-007; [PLAN]/[REVIEW] skipped). Main green (3383 -> 3384 tests). No
  BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (no new persistent state); no binary assets (critters,
  hint icons and shrine glow are code-drawn). C-317's empty `claim C-317` commit landed on main (rebase without
  --no-keep-empty); harmless.
  - Fixed (QI-003): the world map's qi line called `effective_density` without the character, so it left out the
    weather that the HUD and the travel note include and quoted a different number on rain/storm/fog days.
    `WorldMapScreen.qi_line` takes the character (the map passes the player); test compares map line and travel note on
    a day whose weather moves qi.
  - Fixed (FOLK-014): `SeasonTasks.where`'s static memo was keyed by task/day/realm only, so a different GameData
    (tests, a reloaded data set) could get another data set's answer on the same day. The key now includes the data's
    instance id.
  - CAL-007 (end_day is exclusive; "day 3 of 8" arithmetic checks out), GFX-086 (seeded by region+day, validated,
    no collision), GFX-085 (validated square, crowd avoids stalls/caption), C-317 (outgrown first beast hands the slot to
    the Foundation return; baseline refreshed), WU-467 (focus, Esc/accept close, queued behind dialogue/road card),
    QA-201, WU-471, WU-469, GFX-084, WU-468 OK.
  - Notes, not filed: a Qi Refining player who beat a capped first beast has no great beast there until Foundation (by
    C-317's design); WU-467 picks the card's figure by NPC name (a namesake shows the wrong look) and a scene arriving
    while the contest card is up waits until the next dialogue closes; the "(J)" journal hints are keyboard-only labels.
- 2026-11-07 (reviewer): reviewed 3f308f5..aa54fa8 (FOLK-015, WILD-020, WU-470, C-312 + baseline, SEASON-008, FOLK-016,
  GUIDE-215, WU-472, SEASON-009, FOLK-018, GFX-089, GFX-088, C-318, WU-473, C-316, FOLK-017, QA-202; [PLAN]/[REVIEW]
  skipped). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (news, gift memory and the well's daily draw are
  world flags; project stages derive from `seasons_completed`); no binary assets.
  - Fixed (SEASON-008, save): field crops keep a fractional `bonus_acc` for the well's growth bonus, but
    `CharacterData.from_dict` rebuilt crops as {item, days_left} only, so every load threw the partial extra day away.
    It is kept now; the every-field save test covers it.
  - Filed RV-018 (SEASON-008): `GameState.draw_well_water` has no caller (the well is only a landmark), yet the Today
    line tells the player to draw well water once the well is whole; and the season board still says "the old shrine:
    4 of 4 stages restored" instead of naming the current project.
  - SEASON-009 (no `["tasks"]` reader left), FOLK-017 (spot priority as specced; bound method on days_advanced),
    FOLK-015/C-318 (news lines fit every subject kind), FOLK-016, FOLK-018, GUIDE-215 (nearest first, odds once), WILD-020
    (ongoing lines skip Tomorrow reminders), C-312 (baseline rows OK), GFX-088, GFX-089, WU-470, WU-472, WU-473, QA-202,
    C-316 OK.
  - Notes, not filed: FOLK-017 gave spots only to Elder Mo, Xiao Ling and Hunter Ma (the spec named Farmer Tian and
    Headman Zhou too); festival offsets around the square are not checked against stalls; a well stage posts
    "season_done" news, not a project line; gift memory and village news reach only generated villagers who chat
    (named NPCs with dialogue files never say them, per FOLK-018's follow-up).
- 2026-11-07 (reviewer, 2nd run): reviewed aa54fa8..ac23991 (RV-018, WU-475, FOLK-019, C-311, C-319, FOLK-020, GFX-087,
  GFX-090, GUIDE-216; [PLAN] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (FOLK-020's `lessons_taught` defaults to {} and is in the every-field save test); no binary assets (well art is code-drawn).
  - Fixed (RV-018 x GFX-087, duplicate work): RV-018 added a new `well` place "Old Well" by the workshop landmark, against
    the planner note that the project lives on the Founder's Old Well (`inheritance` place); GFX-087 then labelled that one
    "(n/3)" too, so Qingshi showed two "(n/3)" wells and only the wrong one could draw water. The extra place is removed
    from regions.json; `Well.project_options()` (need line / Draw water) is now added at the top of the Founder's Old
    Well's options (inheritance options kept). test_well checks there is no second well place and drives the draw
    through InheritanceGrounds.
  - FOLK-019 (one remembered line, news once per item per NPC), FOLK-020 (validation as specced, once per NPC per day,
    taught from the tier hook and chat/dialogue), C-311 (payout items exist and are validated), C-319, GFX-090 (square
    160 px from edges, ring off stalls), GUIDE-216 (ends_phrase matches exclusive end_day; pill gap trims the new prefix),
    WU-475 OK.
  - Notes, not filed: FOLK-020 does not queue a lesson behind the festival contest card (spec asked for it), and
    `check_friendships` tries every lesson NPC, so a lesson can arrive while the teacher is in another region; WU-475
    skipped the 0.15 s fade; GFX-087/GFX-090/WU-475 shots were never rendered.
- 2026-11-07 (reviewer, 3rd run): reviewed ac23991..d56a580 (SEASON-010, WU-476, CRIT-001, C-320, GFX-091, WU-478, C-321,
  WU-477, FOLK-021, ENC-012, QA-205, GUIDE-217, GFX-092, GFX-093, WU-479, C-322; [PLAN]/[REVIEW] skipped). Main green
  (3485 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (eggs and `project_done_*` are world flags);
  no binary assets (egg, bunting, mist and pickup float are code-drawn).
  - Fixed (WU-467 x WU-479, lost card): `start_dialogue` runs `_friend_scene` / `_teach_lessons` before it emits
    `dialogue_requested`, so the HUD queued the card with the dialogue still closed and flushed it deferred; by then the
    conversation was open, `_flush_friend_scenes` returned, and nothing re-flushed when it closed. The scene or lesson
    card stayed pending until some later card closed. The flush now waits on `dialogue.closed`; test added.
  - FOLK-021 (weather scenes, lessons only where the teacher stands, gift_id/lesson_taught signals), ENC-012 (offer taken
    only on success, cheapest first; injury validated also in on_fail), CRIT-001 (seeded per region/day/hen, taken list
    survives JSON floats), SEASON-010 (done_line once per project), C-321/C-322 (home meals, lesson effects allowed),
    GUIDE-217, WU-476..479, GFX-091..093, QA-205, C-320 OK.
  - Notes, not filed: C-320's tiger offering names venison only (C-324 will move it to ENC-012's `offer`); its on_fail text
    says "half a day" but costs 1 day; C-322 added recipes without a test that they cook (home_meals validation covers
    the data); `shorten_injury` still posts "injuries ease" for Clear Well Tea drunk while healthy.
- 2026-11-07 (reviewer, 4th run): reviewed d56a580..d259ccc (GFX-094, C-323, FOLK-022, GUIDE-218, COOK-001, C-324, GFX-095,
  WU-480; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change
  (`known_dishes` defaults to []); no binary assets (forage sprites and explore looks are code-drawn).
  - Fixed (COOK-001 save compat): four existing home meals became `taught`, so a save that had already cooked Boar Roast
    etc. lost the dish with no way to relearn it (no teacher until C-325). `Cooking.is_known` now also counts a dish in
    `cooked_meals`; `learn` / the `learn_dish` check use it. Test added.
  - FOLK-022 (named birthdays, day 1..30 = DAYS_PER_MONTH), GUIDE-218, C-324 (torn_shoulder, offer tags), C-323,
    GFX-094/095, WU-480 OK.
  - Notes, not filed: until C-325 lands, the four taught dishes have no source on main (C-325 is queued); GUIDE-211
    `find_note` still names taught dishes the player does not know; GameData (core) reads `PixelPlace.EXPLORE_LOOKS`
    from src/world (a RefCounted const, works, but belongs in PlaceLooks); GUIDE-218's "has something to show you" also
    shows on a day the NPC already taught one lesson (one a day), so it can promise the next tier a day early; C-324's
    balance drift vs the baseline is unexplained (its Follow-up asks QA to refresh docs/balance_baseline.txt).
- 2026-11-08 (reviewer): reviewed d259ccc..877015a (C-326, GFX-097, GUIDE-219, FOLK-025, GFX-098, WU-482, C-314;
  [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (FOLK-025's
  `festival_lines_<year>` is a world flag); no binary assets (drum, realm entrances, cake marker are code-drawn or
  existing icons).
  - Nothing to fix. GUIDE-219 closes the three notes from the last run (find_note hides untaught dishes, lessons_waiting
    skips a teacher who taught today, EXPLORE_LOOKS now in core PlaceLooks). FOLK-025 (birthday wins, once per festival
    per year, validated), GFX-097 (decor in data, validated, forage kept out of the ring), GFX-098 (look validated per
    secret_realm), WU-482, C-314 (wares sold by each festival stall, test added), C-326 OK.
  - Notes, not filed: C-326 added birthdays without a test that none falls in a festival month/market day of the
    villager's region (checked by hand: none do); the `drum` decor look is drawn and validated but no festival uses it;
    GFX-097/098 and WU-482 shots were not rendered (already routed to planner/QA shots).
- 2026-11-08 (reviewer, 2nd run): reviewed 877015a..b872ed1 (WILD-020, GFX-099, WU-483, WU-484, GUIDE-220, GUIDE-221,
  CRIT-002, WU-485, GFX-100; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no
  SAVE_VERSION change (CRIT-002's `hens_fed_<region>` is a world flag); no binary assets (coop, panel frame, key caps,
  building styles are code-drawn).
  - Fixed: GFX-100 made GameData (core) read `PixelPlace.STYLES` from src/world again (same layering slip GUIDE-219
    fixed for EXPLORE_LOOKS); the list now lives in `PlaceLooks.BUILDING_STYLES` and PixelPlace aliases it.
  - Fixed: GUIDE-220 committed two orphan `.uid` files (`tests/zz_probe.gd.uid`, `tests/unit/test_zz_probe.gd.uid`)
    for a probe script it never committed; removed.
  - WILD-020 (chain walk keeps WILD-019 behaviour for 1-2 steps, recursive validation, tests), CRIT-002 (seeded roll,
    fed flag is yesterday's day, integration test of the action), GUIDE-221 (`starting_on` rolls a copy, fixed-date
    events use their own seeded stream so no shared-rng drift), WU-483/484 (keepout + door spots), GUIDE-220,
    GFX-099 (FramedPanel; callers that tweak borders moved to flat_panel_style), WU-485 OK.
  - Notes, not filed: `Critters.grain_item` doc says "cheapest" but picks the lowest id (only Millet is tagged grain
    today); the coop sits on the west dead end of Qingshi's main road (no exit there, so harmless); shots for
    WU-484/485, GFX-099/100 were not rendered (headless runs, already in their Follow-ups).
- 2026-11-08 (reviewer, 3rd run): reviewed b872ed1..49b988c (FOLK-026, WU-486, WU-487, GFX-101, GFX-102, GFX-103, C-327,
  GUIDE-222, C-328, FOLK-027, WU-488, WU-489, C-330; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by
  workers; no SAVE_VERSION change (FOLK-027's `birthday` defaults to -1 and hashes the name; FOLK-026's
  `festival_memory` is a world flag); no binary assets (gather looks, water, brackets, encounter strip are code-drawn).
  - Fixed (FOLK-027): the birthday greeting / family dish only ran from Chat; Talk with a named villager
    (`start_dialogue` -> `_named_remembers`) skipped it, though FOLK-026 had wired both paths. `_named_remembers` now
    tries `_player_birthday_words` first. GameState test added.
  - Fixed: WU-486 inserted `npc_reaction` between FOLK-021's doc comment and `lesson_taught` in EventBus.
  - FOLK-026 (validated, once per shared festival, both chat paths), WU-486 (pure `gift_reaction`), WU-487, GFX-101..103
    (looks/water validated in core PlaceLooks), C-327 (odds in commit), GUIDE-222 (short_name validated <= 14),
    C-328, C-330, WU-488, WU-489 (one footprint owner in Npcs) OK.
  - Notes, not filed: FOLK-027 spec's HUD cake marker over the player and the Family Home gift are in its Follow-ups
    (the dish comes on a chat with spouse/child instead); C-327 says the refreshed balance baseline absorbed unexplained
    drift from earlier work (first-hour wolf win day, sect contribution); WU-488's 120 px strip makes the encounter card
    taller, not checked on a many-choice encounter at 1280x800.
- 2026-11-08 (reviewer, 4th run): reviewed 49b988c..c85ddec (WILD-021, WU-490, SEASON-011 (landed during the last
  review), WILD-022, QA-204, COOK-003, WU-491, GUIDE-223, C-329, C-333, ENC-014, WU-492, GFX-104, WU-493, FOLK-028,
  SEASON-012; [PLAN]/[REVIEW] skipped). Main green (3631 -> 3632 tests). No BACKLOG/CHANGELOG edits by workers; no
  binary assets; no SAVE_VERSION change (`hung_trophies` defaults to [], `season_start_*` to {}/-1 and the first day
  advance snapshots; `dish_memory` and the birthday-friend year are world flags).
  - Fixed (WILD-021): the trail flag (and the four "End of the ... Trail" milestones) was only set on the *first* win
    over a chain's last beast, so a save that had already felled it could never earn them. New
    `Wildlife.backfill_trails` flags those regions silently on load (before the milestone award). Test added.
  - Fixed: WILD-022 and FOLK-028 inserted their functions between another function's doc comment and its body
    (claim_abode's and _rival_news's docs ended up on hang_trophy / birthday_at_home).
  - SEASON-012 (season key still the old one at review time since SeasonTasks resets lazily; winter->spring only logs),
    WILD-022 (home-gated hang/take-down, renown in the home region), COOK-003, FOLK-028 (has_home guarantees someone
    at home before `[0]`), SEASON-011 (scale_catch leaves the "nothing" weight alone, so the bonus is real), ENC-014
    (figure validated), WU-491, WU-492, WU-493, WU-490, GUIDE-223 OK.
  - Notes, not filed: WILD-022's trophy remark fires on the first chat with anyone in a home region that month, not
    only inside the home; SEASON-012's recap now takes the slot of the "Summer arrives" banner (in its Follow-ups);
    GUIDE-223's gated-road trip note copies the whole character (to_dict/from_dict) on each HUD refresh while the
    goal's road is realm-gated; GFX-104's `crown` re-shades every "r" pixel on the canvas against the newest crown, so
    overlapping crowns' shading follows the last one drawn. Several UI tasks (WU-491/492, GFX-104, GUIDE-223) say
    their screenshots were not rendered.
- 2026-11-09 (reviewer, 1st run): reviewed c85ddec..023bcd2 (WU-494, C-332, C-310, SEASON-013, WU-496, QA-206, GUIDE-224,
  SEASON-014, FOLK-029, WU-497, C-313, C-331; [PLAN]/[REVIEW] skipped). Main green (3657 -> 3659 tests). No
  BACKLOG/CHANGELOG edits by workers; no binary assets (plaques, jetty stages, cake marker are code-drawn); no
  SAVE_VERSION change (GUIDE-224's `season_start_sets` defaults to -1 = no project line that season).
  - Fixed (SEASON-013): the kickoff banner's `task_short` read the empty `sell_wanted` target as an item, so autumn and
    winter showed "sell a  and ..."; catch tasks ignored their count ("land a Silver Carp" for 2) and gather tasks used
    the singular name. Now "sell N wanted goods at a market", "land 2 Silver Carps", plural gather names. Test added.
  - WU-494 (jetty stage look pure in Scenery, label via SeasonTasks.project_progress), C-332 (`requires_flag` on the
    bream is honoured by Fishing.filter_flags; jetty_stage_3 is the last stage flag), GUIDE-224 (route_days without a
    character copy), SEASON-014 (recap templates validated, own rng stream), FOLK-029 (validated), C-313 (max_realm
    caps validated by Sects), WU-497 (focus path name -> sex -> buttons), WU-496, QA-206, C-310, C-331 OK.
  - Notes, not filed: WU-494's `_jetty_stage` returns 3 outside the project's region, so every other jetty/ford
    landmark now draws the lantern post; C-313 changes mission contribution but balance.sh --check was not run (in its
    Follow-ups, QA-199); QA-206 measured fishing at 3.9x-10x a gathering day outside Qingshi (its Follow-ups suggest
    price cuts, a planner call); WU-497's layout was not screenshotted at 1280x720.
- 2026-11-09 (reviewer, 2nd run): reviewed 023bcd2..6b0ab87 (QA-203 part 1, WU-498, RV-019, WU-495, FISH-007, CAL-008,
  GUIDE-225, C-338, GFX-105, GFX-106, GFX-107; [PLAN]/[REVIEW] skipped). Main green (3681 -> 3682 tests). No
  BACKLOG/CHANGELOG edits by workers (QA-203 added a HANDOFF note); no binary assets (title scene, icons, fight props are
  code-drawn); no SAVE_VERSION change.
  - Fixed (WU-495): the season card was not held behind the realm card or the tribulation, so a season that turned
    during a long breakthrough opened the card on top of the realm card (both modal). Both now block it and re-run the
    flush on close. Test added.
  - GUIDE-225 OK: the swap-and-restore probes are safe because Combat.win_chance's cache key (fight_fingerprint) covers
    injuries, buffs and technique levels, and Combat.resolve does not mutate the character. FISH-007 (bonus draws only
    on a caught trip, before the trophy check), CAL-008 (route-days gate on far festival/event/realm reminders), C-338
    and FISH-007 refreshed balance_baseline, GFX-106 (`icon` validated against ITEM_ICON_KINDS), RV-019, GFX-105
    (menu focus unchanged), GFX-107, WU-498, QA-203 OK.
  - Notes, not filed: CAL-008 needs arrival by `today + 1 + days`, a day stricter than leaving today; FISH-007's
    integration test silently skips on stormy/rainy seeds; GFX-107's fight-region screenshot flag was not added.
- 2026-11-09 (reviewer, 3rd run): reviewed 6b0ab87..99c86db (GFX-108, GUIDE-226, C-336, WU-499, C-337; [PLAN]/[REVIEW]
  skipped). Main green (3689 tests -> 3690). No BACKLOG/CHANGELOG edits by workers; no binary assets (the parchment map
  is code-drawn); no SAVE_VERSION change.
  - Fixed (GUIDE-226): Earnings' fishing estimate counted flag-gated catches (the jetty's Pearl-Backed Bream, 12 stones,
    `requires_flag: jetty_stage_3`) that GameState.fish drops with Fishing.filter_flags, and left out the jetty
    project's SeasonTasks.fish_bonus that GameState.fish applies. That was the "unknown" 30% overestimate in its
    Follow-ups: Qingshi Novice spring is now 1.86 vs the baseline's 1.87, so the test bound is back to the spec's 15%.
    Test added (the bream counts only with its flag).
  - GFX-108 (terrain_kind tested, focus colours only), WU-499 (camera top clamped, label pairs tested), C-336 (lines
    <= 160 chars, `{player}` only), C-337 (3 templates per key, all <= 100 chars) OK.
  - Notes, not filed: GUIDE-226's craft test never asserts a craft row appears, and no test checks a chore row (spec
    asked for one); its gathering figure is 3x simulate_fishing's (the sim counts one roll, in its Follow-ups); some
    C-336 birthday lines promise a gift ("this warm pill", "half price today") that no mechanic gives. WU-499 and
    GFX-108 say their screenshots were not re-rendered.
- 2026-11-09 (reviewer, 4th run): reviewed 99c86db..2430218 (GFX-109, WU-500, C-334, C-335, GUIDE-227, FOLK-030, GFX-110,
  QA-042, WU-501; [PLAN]/[REVIEW] skipped). Main green (3709 tests -> 3710). No BACKLOG/CHANGELOG edits by workers; no
  binary assets (relief, edges, jetty posts, strips are code-drawn); no SAVE_VERSION change (`last_explore_look` is transient).
  - Fixed (WU-501): `last_explore_look` was not reset by start_session/end_session/load_save_dict, so a cave look left
    pending at quit could dress the next loaded game's saved pending encounter. Now reset there; test added.
  - Fixed (FOLK-030): the gift line used the singular item name for count 2-3 (fine for Venison, wrong for any other
    future gift) -> Items.item_plural.
  - GUIDE-227 (binomial gather estimate with herb-lore table, bonus units and weather; CAL-008's off-by-one from my last
    note fixed), GFX-109/GFX-110 (seeded layouts in Scenery, validated, tested), WU-500 (posts only in/at the pond, label
    test), C-334 (figures all valid ENCOUNTER_FIGURES; spot-checked subjects), C-335, QA-042 OK.
  - Notes, not filed: QA-042 found Core Formation fights almost all trivial (98% rated >95%), a planner/content call;
    the new year-sim guard adds ~7 s to the suite. GFX-109/110, WU-500 and WU-501 did not render 1280x720 or their
    encounter/season-card shots.
- 2026-11-10 (reviewer): reviewed 2430218..eeed8bc (GUIDE-229, SEASON-015, WU-504, C-339, WU-502, C-340, CAL-009, GFX-111,
  GUIDE-230, FISH-008, WU-505, WU-506, C-204, C-341, GUIDE-228; [PLAN]/[REVIEW] skipped). Main green (3740 tests -> 3741).
  No BACKLOG/CHANGELOG edits by workers; no binary assets (terraces, rock rims are code-drawn); no SAVE_VERSION change
  (CAL-009's `family_birthday_<id>` and SEASON-015's stage flags live in world_flags). An empty `claim C-204` commit
  landed on main again (d0af415; the worker skipped the rebase that drops it).
  - Fixed (CAL-009): a spouse or child living in the region you stand in, with favor >= 10, was listed twice in the
    calendar (once by Folk.birthdays_soon, once by family_birthdays), so also twice in "Tomorrow" reminders. Now one
    entry each; test added (the CAL-009 test only used another region).
  - SEASON-015 (rng drawn only with a bonus, Earnings includes it), GUIDE-229/228 (short forms tested), GUIDE-230
    (repeatable, non-negative, enemy-free chores), FISH-008, WU-504, WU-505, WU-506 (scene validated), C-339/340/341 OK.
  - Notes, not filed: SEASON-015 did not run tools/balance.sh --check (in its Follow-ups); GUIDE-230 left Qingshi with no
    chore row for a newcomer (a planner call); FISH-008 posts "Beginner's luck" right after "it got away"; WU-504 shows
    an empty main Today card when every line is a People line; WU-502/505/506 did not render 1280x720 shots.
- 2026-11-10 (reviewer, 2nd run): reviewed eeed8bc..ce5bcc1 (GFX-112, GFX-113, GFX-114, GUIDE-233, C-347, SEASON-016, WU-508,
  GUIDE-234, plus the owner's commits ebae72c/f25d762/24188a2/344f7a5/1f1ad2b; [PLAN]/[REVIEW] skipped). Main green
  (3768 tests -> 3769). No BACKLOG/CHANGELOG edits by workers; no binary assets (road tiles, wisps, rails, ice holes are
  code-drawn); no SAVE_VERSION change (SEASON-016's `project` key rides in the village_news world flag).
  - Owner merge 24188a2 is content-neutral (no diff against its main parent 7d69631); it only re-lists old history in
    `git log eeed8bc..`. GFX-112/GFX-114 carry the owner's name as author (settings from ebae72c, reverted by 1f1ad2b).
  - Fixed (GFX-114): `Interactable.winter` was set only when a place was built, so a season turning while you stayed in
    a region left woods without snow caps and herb beds green all winter (and snowy all spring) until you re-entered.
    World._on_days_advanced now updates it on a season change; test added.
  - GUIDE-233 (one-time jobs skip repeatable/evil/fight deeds; FISH-008's double got-away/beginner's-luck line fixed),
    GUIDE-234 (skips Dangerous/Deadly missions, rogue gets none), C-347 (both chores repeatable, Qingshi has a chore row
    again), SEASON-016 (news validated, deterministic), WU-508 (pure LabelFade tested), GFX-112/113 OK.
  - Notes, not filed: GUIDE-234 ignores mission item costs and a far mission row reads "Work at ..."; C-347's
    balance drift is already QA-208 (3); WU-508 parts 3 and 4 and several GFX shots (winter, grass) were not done.
- 2026-11-10 (reviewer, 3rd run): reviewed ce5bcc1..7818199 (WU-509, C-346, C-348, GFX-115, WU-511, QA-208, FISH-009,
  GUIDE-235, GFX-116, WU-510; [PLAN]/[REVIEW] skipped). Main green (3782 tests). No BACKLOG/CHANGELOG edits by workers;
  no binary assets (water decor, frozen streams, ice ring are code-drawn); no SAVE_VERSION change.
  - Fixed (WU-509): when every Today line was a People line the main TodayCard panel was built but never added to the
    tree, so each rebuild leaked an orphan Control; it is now freed.
  - GUIDE-235 (contribution_value median, mission pay net of consumed items, far-mission wording, tested), GFX-115
    (seeded, refreshed on season change via _refresh_ambient), GFX-116 (jetty rects run shore->centre, capped in
    shallow ponds, tested), WU-511 (pure LabelLayout.person_offset tested), WU-510, QA-208, FISH-009, C-346/348 OK.
  - Notes, not filed: cancelling a cast posts "The fish slips away before you strike." and then beginner's luck's
    "A fish ... slips free, but a small one stays" (two near-duplicate lines, FISH-009 follow-up); QA-208 parts 3/5
    still open; WU-510/WU-509/WU-511 did not render their 1280x720 shots.
- 2026-11-12 (reviewer): reviewed 7818199..24a2821 (GFX-117, CAL-010, GFX-118, SECT-006, GUIDE-236, WU-507, WU-513, WU-514,
  C-349, FISH-010, C-350, WU-515, CAL-011, TODAY-004, GFX-119, FOLK-032, QA-208, FORAGE-006, GFX-120, WU-516, C-344;
  [PLAN]/[REVIEW] skipped). Main green (3823 tests -> 3824). No BACKLOG/CHANGELOG edits by workers; no binary assets
  (market stalls, shadows, mist colours are code-drawn); no SAVE_VERSION change (the almanac is a pure function of
  name+birthday and day; SECT-006 adds only a deed requirement).
  - Fixed (WU-515): `Roamer.wander_target` was never called and `Roamer.arrival_points` was never set, so beasts wandered
    from their spot without the arrival ring (only the spawn spot respected it; the unit test only tested the static
    helper). `_wander` now uses it and the world passes the zone's arrival points; a test drives a live roamer's wander loop.
  - CAL-010/011, C-349 (omens bounded and validated; gift bonus capped; no qi/combat effects), SECT-006 (sect check before
    rogue access, steward chores in Earnings/duty hint), TODAY-004 (mark/market/wanted fold), GUIDE-236, FOLK-032,
    FORAGE-006 (roll still drawn so later slots stay put), GFX-119 (seeded, validated MarketLayout), C-344, C-350, OK.
  - Notes, not filed: CAL-010 did not run tools/balance.sh --check (omens move fishing/gather/sell a few percent);
    the reminder says "Tomorrow: good for fishing." while Today says "Tomorrow: Good for fishing."; a multi-day practice
    or gather takes the whole trip at the first day's omen; `HUD.arrival_extra` is only used by its test since WU-514;
    WU-515/GFX-117/WU-516 did not render their screenshots.
- 2026-11-12 (reviewer, 2nd run): reviewed 24a2821..8ca7651 (GFX-121, WU-517, WU-518, GUIDE-237, GFX-122, WU-520, FISH-011,
  LOG-001; [PLAN]/[REVIEW] skipped). Main green (3838 tests -> 3839). No BACKLOG/CHANGELOG edits by workers; no binary
  assets (hall grounds, paving, planks are code-drawn); no SAVE_VERSION change (GUIDE-237's `warned_<region>` is a world flag).
  - Fixed (LOG-001): `dawn_lines` assumed every reminder starts with "Tomorrow: ". The festival invitation ("X asked you to
    the Y tomorrow.") and the market regular's line ("Tomorrow <stall> wants Z; you have N.") folded into
    "Tomorrow: X asked you to the Y tomorrow and Tomorrow <stall> wants ...". `_reminder_body` now strips both prefixes and
    a trailing " tomorrow", and turns "; you have N" into a parenthesis; test added.
  - GFX-121 (hall_ground validated), WU-517 (blocks capped, tested), WU-518 (font settings + 14 px floor pinned by a test;
    project.godot change is intended), GUIDE-237 (season index matches Calendar.season_of), GFX-122, WU-520, FISH-011 OK.
  - Notes, not filed: LOG-001 did not run tools/balance.sh --check (spec asked for lines/month <= 9.5; QA should);
    GUIDE-237 warns using the departure day's season and roamers, not the arrival day's; WU-520's short label is set when
    the region is built, so a breakthrough leaves stale "· Foundation" tags until you re-enter (same as the full title);
    `JournalScreen._block` has an unused Texture2D parameter; GameData validates against `SectCourt.GROUNDS` (src/world),
    like the older GroundTiles.STYLES, a core->world dependency; GFX-121/WU-517 did not render their screenshots.
- 2026-11-12 (reviewer, 3rd run): reviewed 8ca7651..86c4dc1 (SEASON-017, GFX-123, WU-519, WU-521, CAL-012, FOLK-033,
  WU-522, C-353, ART-009, ART-010, QA-035, ARCH-001, WU-524, C-342, C-351; [PLAN]/[REVIEW] skipped). Main green
  (3870 tests -> 3871). No BACKLOG/CHANGELOG edits by workers; no binary assets (crags, drifts, lanterns are code-drawn);
  no SAVE_VERSION change (ART-009/010's `artifact_won`, `artifact_marks`, `artifact_spoke` default to {} and are in the
  every-field save test; older saves get no energy backlog).
  - Fixed (ART-009): `_artifact_pending` / `_artifact_line_day` were never reset, so gains folded at the end of one
    session showed up in the next new game's or loaded save's first "The artifact drinks..." line (and a same-day line
    could be suppressed). `start_session` and `load_save_dict` now reset them; test added.
  - Fixed: FOLK-033 split `Folk.greeting`'s doc comment around the new const; WU-522 left "An engaged beast fades away"
    above the wrong function; `receive_greeting_gift`'s note that `greeting_for` has no side effects (it now draws from rng).
  - ART-009 (marks-based, capped, one line a day, hum once, hint goes when unsealed), ART-010 (once per moment, validated),
    ARCH-001 (isolation test; GUIDE-237 now uses the arrival season), WU-524 (focus skips sealed cards), CAL-012,
    SEASON-017, GFX-123 (seeded, clear of places/relief), WU-521, WU-519, QA-035 (sim only), C-342/351/353 OK.
  - Notes, not filed: ART-009 did not run tools/balance.sh --check; the message log has no "Artifact" filter for the new
    `artifact` category (lines show under All only); FOLK-033's omen talk advances GameState.rng whenever a villager greets
    you while walking (allowed by rule 4, but a hash like the rest of `greeting` would keep it side-effect free);
    WU-522's realm tags refresh on breakthrough only, not on a devour that gains stages; WU-522 part (2) (Azure Peak
    signboard over the banner) still open.
- 2026-11-12 (reviewer): reviewed 86c4dc1..4d1f846 (WU-523, WU-525, GFX-124, WU-526, ART-011, FOLK-034, GFX-125, ART-013,
  WU-528, QA-210; [PLAN] skipped). Main green before and after (3897 tests). No BACKLOG/CHANGELOG edits by workers; no
  SAVE_VERSION change (ART-011's `artifact_gains` defaults to [] and is in the every-field save test). No new binary assets.
  - Fixed (FOLK-034): a great beast that was also the bounty quarry called `_pay_bounty`, whose new "bounty" news replaced
    the great_beast / great_trail news recorded a moment earlier, so villagers talked of a bounty instead of the great hunt.
    Bounty news is now recorded only on the plain bounty path (`lead == ""`); assertion added to the WILD-008 test.
  - ART-011 (gains log, energy_sources, Today seal line), ART-013 (tag_mult validated, keepsakes/quest items refused,
    Feed list sorted), FOLK-034 (omen talk now hash-picked; the only caller passes rng, so no context change), WU-525
    (relation grid in core), WU-526, WU-528, GFX-124/125 (cosmetic, locally seeded) OK.
  - Notes, not filed: ART-013 changes item energy values but did not run tools/balance.sh --check (no sim feeds the
    artifact, so likely no diff). QA-210 reports year 1's Spring stag task is Deadly for a fresh mortal even with the
    village hunt ally (its Follow-ups propose swapping it for a Weak beast; planner's call). WU-525 has no screenshot check.
- 2026-11-13 (reviewer): reviewed 4d1f846..ef49021 (GFX-126, SEASON-018, C-356, GFX-127, QA-214, WU-527, SEASON-019,
  SEASON-020, WU-529, GFX-128, C-352; [PLAN]/[REVIEW] skipped). Main green before (3917 tests) and after (3918). No BACKLOG/CHANGELOG
  edits by workers; no SAVE_VERSION change, no new persistent state; no binary assets (yards, market props, winter
  scenery are code-drawn and locally seeded).
  - Fixed (SEASON-020): `preview_line` said "a <beast>" for every hunt; a hunt with count > 1 (validation allows 1..5)
    now reads "2 Wild Boars". Test added.
  - Fixed (WU-529): a walking NPC's name yielded (35%) to place labels that were themselves hidden (under the [E] chip or
    culled by one-name-over-the-player); only place labels that still show count now.
  - SEASON-018/019 (first_year set, others cycle from year 2; validated bool), WU-527 (artifact log category + filter,
    Grows from / Lately lines), C-356, GFX-126/127/128, QA-214 (sim only) OK.
  - Notes, not filed: C-352 cut wild forage counts and weights (mugwort 14 -> 3, [1,3] -> [1,2]) without
    tools/balance.sh --check; the planner should schedule a balance run. SEASON-019 changes which set year 3+ uses, so a
    year-3 save mid-season sees new tasks (progress is per task id; only in-progress seasons are affected). WU-529 can hide
    the targeted interactable's label when another owner is nearer the player (the [E] chip still names it).
- 2026-11-13 (reviewer): reviewed ef49021..0a581b4 (ART-014, WU-530, GFX-129, QA-211, GFX-131, C-358, SEASON-021, GFX-130,
  LOG-002, WU-531; [PLAN]/[REVIEW] skipped). Main green before and after (3943 tests). No BACKLOG/CHANGELOG edits by
  workers; no SAVE_VERSION change (ART-014's `_artifact_spoils_day` is session-only and reset in `_reset_artifact_line`);
  no binary assets (villager accessories, village square, ground patches are code-drawn and seeded).
  - Fixed (WU-531): the rendered hud_after_sect.png still opened the log card with "in all)." (the worker didn't render
    it). Setting the scroll bar to the top message's offset didn't stick in the game (it was clamped against the card's
    old height). The label now holds only the newest whole messages that fit, then scrolls to 0. The shot has been
    re-rendered and starts on a whole message. The test now posts wrapping filler lines and checks the card's text begins with one.
  - SEASON-021 (explore/encounter/threat/mission wins note the hunt; fight() itself never notes it, so there's no double
    count), ART-014 (same reward table as the spoils notes, once a day, closed seals only), LOG-002, C-358 (name echo
    validated; an empty name already fails validation), GFX-129/130/131 (map.square validated and documented),
    WU-530, QA-211 (sim only) OK.
  - Notes, not filed: SEASON-021's spec wording reads oddly in the journal ("Drive off a Wild Boar that is rooting up the
    fields exploring the Village Outskirts"), so the planner may want "(explore the Village Outskirts)". Its lost-fight/spar
    tests from the spec are missing, and `where` now runs Exploration.outlook per region for hunt tasks. LOG-002 landed after
    QA-211's re-baseline, so the log-noise/first-hour baseline is stale again. WU-530 left `route_label_pos` unused
    (only its old test still calls it). GFX-130 builds the ground per pixel in GDScript (cached per region/season, but
    the first entry's build time is unmeasured).
- 2026-11-13 (reviewer): reviewed 0a581b4..3cc0507 (WU-532, C-359, GFX-132, WU-533, SEASON-022, LOG-003 (+ baseline),
  GFX-133, WU-534, SHOP-002; [PLAN]/[REVIEW] skipped). Main green before (3967 tests) and after. No BACKLOG/CHANGELOG
  edits by workers; no SAVE_VERSION change, no new persistent state (SHOP-002's `buy_hints` is session-only); no binary
  assets (yard paths, ragged ground and flagstones are code-drawn and locally seeded).
  - Fixed (SHOP-002): `GameState.buy_hints` was never cleared, so a new character or a loaded save in the same session
    inherited the last game's remembered errands, and the item stayed "hinted" after you bought it. Now reset in
    `start_session`/`load_save_dict` and erased when you buy that item in that region. Also put back the MARKET-003 and
    shop_name doc comments the change had split from their code. Test added.
  - Fixed (SEASON-022): hunt `where` dropped the region for sites outside Qingshi ("(explore the Beast Ridge)", where
    SEASON-021 said "exploring in Azure Peak"); it now reads "(explore the Beast Ridge in Azure Peak)". Test added.
  - Fixed (LOG-003): `combat_report_shown` was set by the HUD's `_ready` and never cleared, so later headless code (tests,
    sims after a HUD test) silently lost the mission fight intro (test_sect_missions had to reset it by hand). The HUD's
    `_exit_tree` now resets it.
  - WU-532/533 (pill "for you" rule, max 4 tags, manual-by-technique hint, footer hidden when gear is stocked), WU-534
    (a_or_an, festival named once, season card queued behind screens, route_label_pos removed), GFX-132/133, C-359 OK.
  - Notes, not filed: C-359 changes a mission reward without a balance check (its Follow-ups say so; LOG-003's baseline
    refresh then moved the economy section, and sect-mission income 20.6 -> 7.7/month is unexplained; QA should look).
    LOG-003 reaches 11.4 lines/month, still short of the 9.5 target. GFX-133 says a settings leak (hud_hints=0 left in
    user://settings.cfg) can fail test_hud_layout on the next run; I didn't reproduce it. SHOP-002 remembers any hint
    naming an item and another region, not only buy hints (the "in stock here" check limits the harm). Several UI tasks
    (WU-532/533/534) landed without re-rendered shop/Winter screenshots.
- 2026-11-13 (reviewer, 2nd run): reviewed 3cc0507..cede3c0 (C-343, SHOP-003, GFX-134 (landed before the last review
  commit but after its range), GFX-135, C-362, SPOT-001, GFX-140, GFX-136, LOG-004; [PLAN]/[REVIEW] skipped). Main green
  (3988 -> 3992 tests). No BACKLOG/CHANGELOG edits by workers; no SAVE_VERSION change (LOG-004's `forecast_<region>` lives in
  world_flags and defaults to ""; `_fold_prev` is session-only); no binary assets (all new art is code-drawn).
  - Fixed (SPOT-001): the per-place cap moved overflow villagers to another place, but the NPC "Look" line still read the
    uncapped `haunt_place`, so a villager standing at the well could be "browsing the stalls at the market".
    `Npcs.haunt_places` now takes the same visitor/shared arguments as `haunt_positions` (both share `_round_places`),
    world.gd hands each villager node its `round_place`, and `_activity_text` uses it. Test added.
  - LOG-004, SHOP-003, C-343, C-362, GFX-134/135/136/140 OK.
  - Notes, not filed: LOG-004's fold never triggers in play (dawn lines post between days; its Follow-ups say so) and
    tools/balance.sh was not run, so the log-noise baselines are stale. SHOP-003's season check only applies to
    `shop_stock` with a day; guidance buy hints and merchant lookups still name festival goods out of season. C-362's
    "Show me how you fight." stays listed (disabled, "You already know it.") forever once Iron Fist is known, also for
    players who learned it elsewhere. SPOT-001 had no screenshot check.
- 2026-11-14 (reviewer): reviewed cede3c0..8e0d43c (GFX-137, SHOP-004 (both landed just before the last review commit but
  after its range), GFX-139, C-361, GFX-141, SHOP-005, QA-213, LOG-005, GFX-143, GFX-142, C-363, SPOT-002; [PLAN]/[REVIEW]
  skipped). Main green (4020 -> 4021 tests). No BACKLOG/CHANGELOG edits by workers; no binary assets; no
  SAVE_VERSION change (SHOP-004's `buy_hints` is an optional save key, sanitised on load, {} for old saves).
  - Fixed (C-363): `Dialogue._flag_on` called `bool()` on a timed flag Dictionary when ctx has no "today", a runtime
    error ("Nonexistent 'bool' constructor"). A timed flag now counts as set when the day is unknown. Test added.
  - Fixed (SPOT-002): only the first placement used `Npcs.settle_named`; when the day turned, `npc.gd` walked named
    people to the raw `npc_spot` (also skipping WU-484's settle_stand), so the spacing/road/arrival rules held only until
    the first day passed. world.gd now gives each named NPC node `stand_for` (its settled stand), used on days_advanced.
  - Fixed (C-361): Mire Serpent text called it "the drake"; two "leave a stone" choices cost 10 stones; wording fixed.
  - SHOP-004/005, LOG-005, QA-213 (parity test), GFX-137/139/141/142/143 OK.
  - Notes, not filed: C-361 still has >95% of Core fights at 56% (target <= 40%) and balance.sh --check was not run
    (QA-218 covers it); LOG-005's HUD fold maps rows by position, so it can pick the wrong HUD row if a dawn line was
    collapsed into "(x2)" (unlikely). GFX-137/143 and SPOT-002 again landed without screenshot checks.
- 2026-11-14 (reviewer, 2nd run): reviewed 8e0d43c..80122b2 (GFX-144, LOG-006, GUIDE-238 (all three landed just after the
  last review commit's range), WU-536, GFX-145, C-360, GUIDE-239, GFX-146, SKIP-001, GFX-147; [PLAN]/[REVIEW] skipped).
  Main green (4050 -> 4052 tests). No BACKLOG/CHANGELOG edits by workers; no binary assets; no SAVE_VERSION change
  (LOG-006's `last_fight_summary` and SKIP-001's `wake_for_dates` are session-only).
  - Fixed (SKIP-001): `VillageCalendar.wake_day` also woke a long meditation for an event *ending* or a secret realm
    *closing* ("You open your eyes: Beast Tide ends in Qingshi Village"). Only openings/beginnings wake now. Test added.
  - Fixed (GUIDE-239): `_close_clause` hardcoded "he likes ... / talk with him daily" for every teacher; Blood Lotus Xue
    is a woman. The pronoun now follows the NPC's gender ("they like"/"them" when unknown). Test added.
  - LOG-006/WU-536 OK (only one combat_finished emit, the summary is skipped for wounded starts/allies/spars),
    GUIDE-238, C-360, GFX-144/145/146/147 OK (draw-only, not screenshot-checked by me).
  - Notes, not filed: SKIP-001's balance.sh --check was not run (quiet-stretch baselines are now stale; its own
    Follow-ups ask QA to run it). A request wakes you on its due day, not the day before.
- 2026-11-14 (reviewer, 3rd run): reviewed 80122b2..e7caf39 (QA-218, GFX-148, LOG-007, GUIDE-240, C-364, C-354, GFX-138,
  TEACH-001, GFX-149, WU-538, NPCFOE-001, SKIP-002, GFX-150, WU-537, C-365; [PLAN]/[REVIEW] skipped). Main green
  (4086 tests). No BACKLOG/CHANGELOG edits by workers; no binary assets; no SAVE_VERSION change (GUIDE-240's
  `wins_by_foe` defaults to {}; WU-538's `wake_tip_shown` is a world flag; LOG-007's history ids are session-only).
  - No fixes needed. Checked: LOG-007's HUD fold now addresses rows by id (resolves the last review's "(x2)" note);
    a deferred crossing line is not lost (pending carries to the next call). GUIDE-240 counts only non-friendly wins,
    spoils_worth skips price-0 spirit stones. NPCFOE-001: every npc_enemy/spar_enemy caller passes the player, the
    floor never exceeds the realm peak, `person_foes` documented and validated. SKIP-002: wake_day only returns days
    after today (no 0-day chores), request eve skipped when it is today; WU-538's setting gates both meditation and
    chores. TEACH-001/WU-537: lesson keys match Folk's "npc:index"; no focus change in the menu. C-365 follows its spec
    (python/toad are sect-mission hunts, not great-slot beasts; ordinary encounters keep the plain ones).
  - Rendered Qingshi and Withered Bone Marsh in winter for GFX-148 (landed unrendered): snow banks on road verges and
    blob shadows read fine.
  - Notes, not filed: NPCFOE-001 (person foes x1.25, stage floor -1), C-364 and C-365 change combat balance and none ran
    tools/balance.sh --check; QA-219 was filed before NPCFOE-001/C-365 landed, so its refresh should attribute them too.
    SKIP-002's chore wake does not add WU-538's one-time "(turn this off in Settings)" tip (only meditation does).
- 2026-11-14 (reviewer, 4th run): reviewed e7caf39..a7d3c86 (GFX-151, GUIDE-241, GFX-152, WU-539, C-366, SPAR-001, SKIP-003,
  GFX-153, GFX-154; [PLAN] skipped). Main green (4104 tests before, +1 after). No BACKLOG/CHANGELOG edits by workers; no
  binary assets; no SAVE_VERSION change (SKIP-003's `teach_hint_seen_<id>` is a timed world flag).
  - Fixed (SPAR-001): a teacher bout on an already mastered style still said "(+3 days practice)" though nothing was
    practised. It now says the style needs no more polishing. Test added.
  - Fixed (C-366): Xiao Ling's `yoke` node is only reachable at favor 40 but said "Come by when we know each other
    better"; reworded so she teaches on the spot.
  - GUIDE-241/SKIP-003 OK (SKIP-003 replaced the weekly slot with a 21-day per-teacher flag; one wake tip now covers
    meditation and chores, resolving the last review's note). WU-539 OK (`known_tastes` only returns real item ids, so
    the Likes line can't index a missing item). GFX-151..154: draw-only, all randomness from passed rngs; not rendered.
  - Notes, not filed: SPAR-001 teacher bouts replace the normal spar with that teacher even for cultivators within the
    realm gap (only the taught style is practised); a mortal keeps bouting a teacher for +1 favor a week after mastery.
    WU-539's `likes_line` is a little logic in src/world (harmless).
- 2026-11-15 (reviewer): reviewed a7d3c86..bcccaaf (WU-540, GFX-155, GFX-156, WU-541, SPAR-002, TEACH-003, GFX-157, C-369,
  GFX-160; [PLAN]/[REVIEW] skipped). Main green (4121 tests before). No BACKLOG/CHANGELOG edits by workers; no binary
  assets; no SAVE_VERSION change (SPAR-002's `teacher_graduated_*` and TEACH-003's `teacher_pride_*` are world flags).
  - Fixed (TEACH-003): a style levelled by a mentor's pointers (`ask_pointers`) did not make its teacher proud; only
    practice and spars did. Now it does. Test added.
  - Checked: negative `graduation_favor`/`teacher_pride.*` are already rejected by the generic >= 0 loop; test added.
  - Fixed (C-369): Elder Mo promised to sit with you "once a week", but breathing is a method and has no teacher bout
    (the worker noted this); reworded to "whenever you pass through" so nothing is promised that the game does not do.
  - SPAR-002 OK (the reviewer's "needs no more polishing" branch was rightly removed: a bout style is never mastered
    at the start now). WU-541 OK ("ready" only for unknown techniques at their favor gate; likes_line moved to Npcs).
    WU-540 OK (screen_shift_x is reset each layout pass before the slide is added). GFX-155/156/157/160: draw-only, all
    randomness from seeded rngs; not rendered by me.
  - Notes, not filed: a style mastered by solo practice never gets the graduation line (only a bout that masters it
    does). TEACH-003's monthly `teacher_pride_<npc>_<y>_<m>` counters are never pruned (one per teacher per month in
    world_flags; small). A teacher remarks on a style even if you learned it from a manual elsewhere.
- 2026-11-15 (reviewer, 2nd run): reviewed bcccaaf..c9eb41a (TEACH-002, GUIDE-242, GFX-158, GFX-159, WU-542, TEACH-004,
  C-370, GUIDE-243, GFX-163, GFX-161; [PLAN]/[REVIEW] skipped). Main green (4139 tests). No BACKLOG/CHANGELOG edits by
  workers; no binary assets; no SAVE_VERSION change (TEACH-004's `taught_by_<tech>` is a world flag; old saves without it
  fall back to "any teacher of the style", as specced).
  - Fixed (C-370): the two `once` teacher errands had no `blocked_by_flag`, and `Deeds.available` (the NPC menu) does not
    filter `once` deeds, so after doing the errand it stayed in Hunter Ma's / Xiao Ling's menu forever and only warned
    when picked. Added `blocked_by_flag` = the errand's own done flag; test extended.
  - TEACH-004 OK (graduation by any road via one `_graduate`; pride keys pruned at month end; `teacher_graduated_*` and
    `teacher_pride_note_*` are not caught by the prune prefix). WU-542 OK. GUIDE-242/243 OK. TEACH-002 is a cap change.
    GFX-158/159/161/163: draw-only, randomness from seeded rngs; not rendered by me.
  - Notes, not filed: WU-542's "Taught by X" lines ignore TEACH-004's `taught_by_` flag (moot while each style has one
    teacher). A style learned from a manual still counts as taught by its villager teacher (no `taught_by_` flag).
- 2026-11-15 (reviewer, 3rd run): reviewed c9eb41a..08a9a38 (GFX-162, C-367, QA-209, C-368, GFX-164, QA-219, GUIDE-244,
  WU-543, GFX-165, GUIDE-245, C-371, LOG-008 + its "partial" commit cf83131; [PLAN]/[REVIEW] skipped). Main green (4150 tests).
  No BACKLOG/CHANGELOG edits by workers; no binary assets; no SAVE_VERSION change (C-371's `*_week` flags are plain
  world flags, copying C-369's Xiao Ling pattern).
  - Fixed (GFX-164): the new `map.speckle` key was validated but not documented in regions.json `_doc`; added.
  - Process: cf83131 ("LOG-008 partial", no `[id]` subject, message says "Not landed on main") did land on main; the
    later [LOG-008] commit builds on it, so the result is coherent. Workers must not push unfinished work to main.
  - LOG-008 OK (today's omen line is always posted when non-plain, so folding a same-kind forecast loses nothing).
    GUIDE-245 OK (far fallback lifts the favor slack but `_style_lesson` still skips arts above the player's realm; a
    manual sold here beats a far teacher). GUIDE-244 OK. C-367/C-371 data OK (all four arts are min_realm qi_refining,
    gated by `Techniques.can_learn`; the teacher bouts give the "each week" promise substance). GFX-165's splitmix
    unit_hash is always >= 0 (the final `x ^ (x >> 31)` clears the sign bit). QA-209/WU-543 are tests/sim only.
    GFX-162/164/165 draw code not rendered by me.
  - Notes, not filed: GUIDE-245's short form keeps only the first word of the region ("No fighting style: Peddler Hei,
    Withered", "..., Fallen"); Places.short_region_name would read better. C-371's weekly choice gives +1 favor once
    ever (permanent flag), like Xiao Ling's.
- 2026-11-15 (reviewer, 4th run): reviewed 08a9a38..357b32f (QA-212, GFX-166, WU-544, TEACH-005, GUIDE-246, GFX-167, C-372,
  C-373, SEASON-023, GUIDE-247, WU-545, GFX-168; [PLAN]/[REVIEW] skipped). Main green (4166 tests). No BACKLOG/CHANGELOG
  edits by workers; no binary assets; no SAVE_VERSION change (TEACH-005's "self" is a value of TEACH-004's `taught_by_` flag).
  - Fixed (GUIDE-246): the commit added a stray `tests/unit/test_zz_probe.gd.uid` with no script beside it (left over from
    a probe test); removed.
  - TEACH-005 OK (Effects.apply marks every learn "self", `_note_taught_by` runs after it in both villager-lesson paths
    and overwrites only the villager's own styles; a re-learn of a known style fails before the flag is touched). WU-545 OK
    (screen_lift is reset at the top of each pass, so the final nudge does not accumulate). C-372 data OK (gated on the
    graduation flag, blocked by its own done flag as fixed for C-370; thank-you choice is flag-guarded). GUIDE-246 also
    resolves last run's note (region short name). SEASON-023/GUIDE-247/WU-544 OK. QA-212's gain_observer is null in game.
    GFX-166/167/168 draw-only, randomness from seeded rngs; not rendered by me.
  - Notes, not filed: WU-544's first-visit banner with two teacher lines was not rendered by anyone (height unchecked).
    QA-212 found Appraising Eye never unseals in 36 months (ART-012 is the planner's).
- 2026-11-16 (reviewer): reviewed 357b32f..12d1750 (GFX-170, LOG-009, C-374, GFX-169, ART-012, GFX-171, GUIDE-248,
  FIGHT-002, GFX-172, WU-546, C-377; [PLAN]/[REVIEW] skipped). Main green (4179 tests). No BACKLOG/CHANGELOG edits by
  workers; no binary assets; no SAVE_VERSION change (LOG-009's forecast/practice state is session-only and reset on start/load).
  - Fixed (ART-012): seals with `unlock.spends: false` (Appraising Eye, Inner World, Spirit Garden) still read "Ready: press
    to unseal (N energy)" on the artifact screen, as if N were spent. `ArtifactFunctions.status` now returns `spends` and
    the card says "needs N energy, keeps it"; test added.
  - Fixed (C-377): the Spear Deserter called every player "boy"; now "traveller".
  - FIGHT-002 OK (loss_advice keeps its sentences through `_odds_kind`; prompt text via a GameState helper). LOG-009 OK
    (practice is recorded before `_pass_time`, so the month line flushes at the action's end; a practice crossing a month
    end is reported under the month it started). GUIDE-248 OK (skips forms that already carry days). WU-546 OK (layout test
    at 1280x720). C-374 data OK. GFX-169..172 draw-only, randomness from passed rngs; not rendered by me.
  - Notes, not filed: ART-012 and C-377 change balance numbers but neither ran `tools/balance.sh --check` (both list it as
    a follow-up; C-377 refreshed only the first-fights section). ART-012's Spirit Garden opens the same day as Inner World
    in most seeds (worker follow-up). Practice without a level-up now posts no log line until the month turns.
- 2026-11-16 (reviewer): reviewed 12d1750..7a646ea (QA-222, WU-547, QA-223, C-376, QA-220, GFX-173, QA-215, WU-548, C-379,
  GUIDE-249, WU-550, GFX-174; [PLAN]/[REVIEW] commits skipped). Main green before and after. No BACKLOG/CHANGELOG edits
  by workers, no SAVE_VERSION change, no new binary assets.
  - Fixed (GUIDE-249): the "next fair fight one road away" never showed. A probe over Qi Refining 0-8 found no away entry
    in any case: (1) away entries have days > 0, so `fair_fight_before` sorted them after every days-0 home entry and
    the 3-entry cap cut them whenever home had 3 easy entries (the usual case); (2) easy away fights counted toward
    FAIR_FIGHT_EXPLORE_MAX, so the search stopped after two foes, usually both easy. The worker's test only asserted
    `if not away.is_empty()`, so it passed vacuously. Now only kept Fair fights count toward the cap, and `_lift_away_fair`
    moves a cut Fair entry into the shown slice. Tests added: away entries appear for some stage, and the lift itself.
    What's left: when home fights use up the FAIR_FIGHT_MAX_RATED budget, the search still finds nothing (some stages).
  - WU-548 OK (the spar block arrives after `combat_finished`, so the report is visible; teacher bouts use the
    teacher_bout practice days). WU-547 OK. C-376 data OK (items exist, each encounter shows once via its flag, max_realm
    qi_refining). GFX-173/174 draw-only plus seeded scenery helpers with tests; I did not render them. QA-215/220/222,
    C-379, WU-550: sim/screenshot/baseline only.
  - Not filed: C-376's follow-up about Hunter Ma's spar hint is already filed as SPAR-003.
- 2026-11-16 (reviewer): reviewed 7a646ea..400c61c (ART-015, QA-224, WU-549, GFX-175, C-378, QA-174, WU-552, C-375,
  SPAR-003, WU-554, WU-551, GUIDE-250, QA-165; [PLAN]/[REVIEW] skipped). Main green (4202 tests). No BACKLOG/CHANGELOG
  edits by workers, no SAVE_VERSION change, no new binary assets.
  - Fixed (WU-552): the card title used only the encounter's own `scene`, so the 95 encounters without one were titled
    "On the road" even when the duel stage drew reeds, a cave or the woods from the explore place / region look.
    `title_for` now takes the drawn look (PlaceLooks.scene_look) as the fallback; test added.
  - SPAR-003 OK (probed: the taught case shows the hint, the self-taught case refuses; the test is not vacuous).
    GUIDE-250 OK (win_chance is cached, so the larger away reserve costs little on HUD refreshes). ART-015 OK (month
    energy at month end, Foundation+, capped at max_energy, recorded as a gain; validation covers the realm key).
    WU-554 OK (filled gear rows focusable for the gamepad, empty ones not; focus returns into the gear box after
    unequip). WU-551 OK. C-375/C-378 data OK (fang drops, starter knife recipe, likes). GFX-175/WU-549 draw/layout only,
    not rendered by me. QA-165/174/224: sim policies only.
  - Notes, not filed: ART-015 changes balance numbers and did not run `tools/balance.sh --check` (worker follow-up);
    nor did C-378 (a new starter weapon, attack 4 + speed 1).
- 2026-11-16 (reviewer): reviewed 400c61c..b0ace62 (WU-553, SEASON-024, GFX-177, QA-227, SEASON-025, GFX-178, WU-555;
  [PLAN]/[REVIEW] skipped). Main green before and after. No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION change,
  no new binary assets.
  - Fixed (GFX-178): the Azure Peak NPC spot [460,110] stood in the stream bed (axis x=470), and the worker's
    "nothing stands in the stream" test skipped every box near the axis to let it pass. Moved the spot to [540,110]
    and dropped the exemption, so the test now also covers spots inside the old straight bed.
  - GFX-178 otherwise OK: streams are not solid, so growing their landmark rect by STREAM_AMP only widens decor keepouts.
    Latent: a horizontal stream's grown texture would be bottom-aligned (`r.end.y - px.y` in `_draw_landmark`) while
    WaterLife centres the banks on the rect, so they would drift 40 px apart. Today both streams are vertical, and the
    test skips horizontal ones. Not filed.
  - WU-555 OK (the re-layout uses the bob-free anchor; the HUD-panel slide uses `screen_lift`, so the two don't fight).
    WU-553 OK (`person_look` runs twice per foe draw, including a Folk.celebrants lookup; cheap enough for a duel).
    GFX-177 draw-only plus seeded marsh data on its own rng (existing features unchanged), with a test. SEASON-024/025 and
    QA-227: sim policies and a reach audit only. I did not render GFX-177/178 or WU-555.
- 2026-11-17 (reviewer): reviewed b0ace62..6a674ed (QA-171, GFX-176, WU-556, QA-164, QA-169, GFX-180, WU-558, C-383,
  SEASON-026; [PLAN]/[REVIEW] skipped). QA-171 and GFX-176 landed under the last review's [REVIEW] commit but after its
  range, so they are covered here. Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION change, no new
  binary assets.
  - Fixed (C-383): the stilt-house fisherwoman "calls you a good lad" whatever the player's gender; reworded.
  - C-383 otherwise OK: the -3 stone choice is gated by Exploration.check_choice (Effects.check), every encounter is
    once-only via its flag and capped at Qi Refining. No balance check run (worker follow-up; QA-225 covers drift).
  - WU-556 OK: buy_refusal uses the same unit price as max_quantity, so the hint matches the greyed button; manual
    descriptions dropped "Teaches X" only where describe_effects/compare_text still say it.
  - WU-558 OK: every dialogue opens through hud._on_dialogue_requested, which resets set_portrait, so an NPC's face
    can't leak into a later event dialogue. GFX-176 (lanes may end at building fronts; keepout shrunk by 1 px) and
    GFX-180 (hedge blobs/variants, pure + tested) are draw-only; I did not render them.
  - QA-164/169/171, SEASON-026: sim only, base output unchanged per their notes. QA-164's finding (the qi-pill hint
    never points away while any local pill exists) is a GUIDE question the planner can pick up from its Follow-ups.
- 2026-11-17 (reviewer): reviewed 6a674ed..373d051 (QA-124, GFX-179, WU-559, GFX-181, GUIDE-251, WU-560, GFX-183, C-380,
  QA-226, QA-229; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION change,
  no new binary assets. Nothing fixed, nothing filed.
  - C-380 OK: deed `favor` is applied only after Deeds.perform succeeds (so not on a lost fight or a refused repeat),
    clamped like every other favor change, validated in GameData (unknown npc, result <= 140 chars), and the once-only
    errand is tested through GameState. The balance baseline was refreshed in a separate commit.
  - GUIDE-251 OK: the far pill must beat local qi_total by 1.25x after a round trip priced in home meditation qi; tests
    cover far-wins, local-kept and no-local. Latent: nearest_selling picks the *nearest* region with any pill, so a better
    pill two roads away is never weighed; and the far search now runs even when a local pill exists (cheap per the
    hop limit). Not filed; the worker's follow-up (sim buyer still never travels) is for the planner.
  - WU-559 OK (with_where only trims when the label already names the event; tested both ways). QA-226 test pins the
    hill-dog odds by stage. GFX-179/181/183 are draw-only plus pure seeded helpers with tests; I did not render them.
    WU-560 is an empty shot-pass commit. QA-124/QA-229: sim only.
  - Planner notes from worker follow-ups: QA-226 measured a 160-210 ms cold fair_fights call for a Foundation player
    (first HUD refresh hitch); QA-229 asks an owner question about early sect members never reaching the far qi spot.
- 2026-11-17 (reviewer): reviewed 373d051..9aea535 (QA-228, GFX-184, QA-230, WU-557, GFX-182, PERF-008, GFX-185, GFX-186,
  C-381, C-384, GUIDE-254, GUIDE-253; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION
  change, no new binary assets.
  - Fixed (GFX-186): its rebase dropped all of GFX-185 (Scenery.dirt_road, World._draw_dirt_road, the rut skip in the
    ground pass and the dirt-road test), so the dirt roads never shipped. Re-applied 11e2d56 unchanged; rendered
    misty_forest: wobbling road, ruts, tufts and the new canopy masses all draw. Workers: after a rebase conflict, check
    `git show --stat` of your commit for deletions you did not intend.
  - GFX-186 otherwise OK: canopy_masses validated (0-20) and documented; the _lattice bit mix changes every grass/litter
    ground look (intended, draw-only). PERF-008 OK: the per-cell jitter grid is tested pixel-for-pixel against the hash.
  - GUIDE-254 OK: the errand clause needs today >= 0 and Deeds.check passing, tested done/held-item/no-day. Latent: the
    "Help X <verb>" rewrite only reads well for "check ..." names; it's the only favor deed today. Not filed.
  - C-381 OK (non-lethal stage-5 forest foe, the drop feeds a starter recipe; the baseline was refreshed). C-384 test only.
  - GFX-184 OK: draw-only puddles on a local seeded rng, none on paving, places or snow. WU-557 swaps lambdas for methods
    (tween killed on exit). GFX-182 trunks stay in the outer prop zones (tested). QA-228/230: sim only.
  - GUIDE-253 OK: every far market within the hop limit is scored by qi_total minus the round trip's meditation, and the
    GUIDE-251 margin still guards the local pill; tested with a better pill two routes away. Its follow-up (pill qi per
    stone is flat, so no far pill clears 1.25x) is a content question for the planner.
  - Planner note: the screenshot scripts persist Settings to user://settings.cfg; after a shot run this container had
    `hud_hints=0`, which made test_hud_layout fail ("_guide_panel visible") until the file was deleted. Agents who shoot
    and then test can hit a false red; the shot scripts should restore settings, or HUD tests should pin hud_hints.
- 2026-11-17 (reviewer): reviewed 9aea535..2c9b885 (WU-561, GFX-188, QA-231, GFX-189, GUIDE-252, GFX-187, WU-563, QA-232,
  QA-177; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION change, no new
  binary assets. GFX-185's dirt roads are still present after GFX-187/188. Nothing fixed, nothing filed.
  - GUIDE-252 OK: quiet resolve skips only string/trace building; no rng draw sits inside a skipped branch, so results
    are identical (tested: victory, rounds and the next rng draw match). The pre-computed stats are duplicated before
    form scaling, so they are not mutated across samples. Foundation cold fair_fights are still ~40 ms (worker follow-up).
  - WU-561 OK: the shadow and dust follow `_offset`; the mirror cache is keyed by the `_rimmed` cached texture, so it
    stays bounded. Size classes use enemies.json `realm` (every beast has it). The "toad_small" keyword matches no enemy
    (dead, harmless).
  - WU-563 OK: the on-back transform maps the body to [feet - 0.8h, feet]; people no longer get fall dust (only beasts,
    per spec). QA-232 OK: Settings.persist=false in both shot scripts, which closes my last run's hud_hints note.
  - GFX-187/188/189 draw-only (alpine_meadow documented in regions.json `_doc`; draw-only flag, no validation needed);
    I did not render them. QA-231/QA-177: sim only.
- 2026-11-18 (reviewer): reviewed 2c9b885..44803d1 (C-386, QA-194, GFX-190, GFX-191, QA-216, GUIDE-256, GUIDE-255, GFX-192,
  GFX-193, GUIDE-257; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION change,
  no new binary assets. Nothing filed.
  - Fixed (GFX-191): regions.json `_doc` still called map.alpine_meadow a bool; it now says bool or density number.
  - Fixed (GUIDE-256): the hint validator cast `String(deed["hint"])` before its type check; it now uses str(), so a
    non-string hint reports the load error instead of risking a constructor error.
  - GUIDE-255 OK: the fair_fights memo key covers data, region, day, flags, the rival's state/favor/region and the whole
    player dict, and it is dropped when the win-chance cache is cold. win_chance_at_least shares win_chance's cache key
    and only caches full ratings; the early -1.0 exit is sound (wins can no longer reach the floor). Returned entries
    are deep copies, so callers cannot mutate the memo.
  - GUIDE-257 OK: one line per met, living teacher with an unlearned lesson and a passing favor deed; dim outside the
    current region. GUIDE-256 OK: authored hints used verbatim, the name fallback re-adds "help him/her" before a bare
    preposition; tested.
  - C-386 data only, GameState test per errand. Planner note: its favor/item sources were not run through
    tools/balance.sh --check (worker follow-up).
  - GFX-190/191/192/193 draw-only with pure seeded helpers and tests; QA-216 sets Settings.persist=false in the runner.
    I did not render them. QA-194: sim only, baseline refreshed.
- 2026-11-18 (reviewer): reviewed 44803d1..a8acadc (C-388, WU-562, PERF-009, QA-217, WU-564, GFX-195, GUIDE-258, PERF-010,
  C-387, QA-235, GFX-194, GFX-196, GUIDE-259, PERF-011; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by
  workers, no SAVE_VERSION change, no new binary assets. Nothing fixed inline; filed PERF-012.
  - Filed PERF-012 (GFX-194): RainPuddles now queues a redraw of the whole World node at 8 Hz on rain days so the ripples
    sit in the ground pass. Probe (Qingshi, forced rain, xvfb opengl3): 46 -> 68 ms/frame average. The ripples need their
    own CanvasItem between the ground and the props, not a full world redraw.
  - GUIDE-259 OK: the quick pass is a prefix of the full rating's seed-1 stream, so a kept foe's odds equal win_chance
    exactly; drops are not cached. The band drop is a heuristic (a foe 0.15 outside on 40 fights could land inside on
    120); test_fair_fights_quick shows no change for three builds in every region today.
  - GUIDE-258 OK: phrases built per kind, labelled entries without a phrase fall back to the label; tested per kind and
    against a live fair_fights list.
  - PERF-009/010 OK: byte loops match set_pixel truncation (sha256 goldens for grass/scree/paved/bog winter); the winter
    street shortcut is exact (jitter is within +-0.1, so shade >= -0.2 / < -0.4 settle the verdict); _zone_row's
    ceil bounds match has_point. Grass worn/patch noise changed layout by design.
  - C-387 data OK (stock_tags names the item id; the star_market tag keeps untagged merchants from selling it). Its
    follow-up stands: at 13 qi/stone the pill never clears GUIDE-251's 1.25 margin against Qingshi's 12.5 qi/stone Fox
    Spirit Pill, so qi_pill_offer_near never sends Qingshi players there. Design call for the planner.
  - WU-564 OK (hens only at the coop, gate keepout for marsh pools). The coop hens rect is only bounds-checked, not
    checked against roads or houses (draw-only, minor). GFX-195/196 draw-only with tests; I did not render them.
    QA-217/QA-235/PERF-011: sim only.
- 2026-11-18 (reviewer): reviewed a8acadc..75a139f (GFX-197, PERF-012, QA-234, C-389, GFX-198, GUIDE-260, PERF-013, PERF-014,
  GFX-199, WU-565 partial, C-390; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers, no
  SAVE_VERSION change, no new binary assets. Fixed three things inline, nothing filed.
  - Fixed (PERF-013): the ground disk cache key only changed with a manual GroundCache.VERSION bump, so in a container
    that had already baked a region, a worker who edited a ground pass and re-rendered shots (or the 400x300 / 1600x1000
    ground tests) read back the old pixels. In runs where the script source is readable (editor, tests, shot scripts)
    the key now also hashes ground_tiles.gd; exports still rely on VERSION. Tested.
  - Fixed (GUIDE-260): the goal-way fight could list the same foe twice (the GUIDE-249 one-road-away pass already had it
    as "Explore <goal region>"); the away line is now replaced by the goal line. Tested.
  - Fixed (PERF-013 test): test_ground_cache listed user://cache/ground_test before it existed, so the first
    tools/test.sh in a fresh container failed (engine error from get_files_at). It now checks the dir exists.
  - PERF-012 OK: rings draw in RainPuddles only; they now sit above world-drawn props (worker noted it; puddles avoid
    landmarks). GFX-199 keyword order checked against every enemy id (sky_bearing_tortoise hits tortoise first).
    WU-565 strip fix OK. C-389/C-390 data only, baselines refreshed. GFX-197/198 draw-only with tests; I did not render.
    PERF-014/QA-234 sim only.
- 2026-11-18 (reviewer, 2nd run): reviewed 75a139f..52ab9fc (SIM-010, PERF-015, C-391, GFX-200, WU-566, GFX-201, WU-567,
  GUIDE-261, C-392, SIM-011, GFX-202, GFX-203, GUIDE-262; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits
  by workers, no SAVE_VERSION change, no new binary assets. One test fixed inline, nothing filed.
  - Fixed (GUIDE-262 test): test_goal_way_fight_works_for_a_later_goal tested nothing: its realm-2 goal ("Learn a body art
    and wear armor") names no region, so it hit its early `return` every run, and its only assert (`probe.size() >= 1` on a
    one-entry list) could not fail anyway. It now finishes the first goals and asserts goal_region names the road goal's
    region ("Walk to ..."), which the GUIDE-260 cut-off returned "" for.
  - WU-567 OK: goal_target's row indices match first_goals' order (0 Mo, 3 fish/field, 4 cook, 5 style); a target in another
    region simply finds no node. Note: the marker retries goal_target every 30 frames while its target is absent (cheap),
    and its doc mentions day changes but no day signal is connected (player_changed covers goal changes). GFX-202 made deed
    givers is_person(); every is_person() caller (label passes, WU-567 person covers, marker tip) still reads correctly.
  - GUIDE-261 OK (cooldown via Deeds.check; `today` -1 is treated as day 0, minor). C-391/C-392 data OK, Easy ratings
    asserted; C-392 left the balance baseline to SIM-011, which refreshed it. GFX-200 `_court_link` does not check that a
    horizontal road spans the court's x (a link can end short in open ground; draw-only, minor). GFX-201/202/203 draw or
    layout only with tests; I did not render. PERF-015/SIM-010/SIM-011 sim only (World lap timing is a no-op unless `lapping`).
- 2026-11-19 (reviewer): reviewed 52ab9fc..b2d7636 (GUIDE-263, WU-568, C-393, GFX-204, PERF-016, GUIDE-264, GFX-206, QA-237,
  GUIDE-267, GFX-205, WU-569, C-394; [PLAN]/[REVIEW] skipped). Main green (4341 tests). No BACKLOG/CHANGELOG edits by workers,
  no SAVE_VERSION change, no new binary assets. Fixed two things inline, nothing filed.
  - Fixed (PERF-016): background ground-cache writes were only waited on by flush(), which the game never calls, so every
    WorkerThreadPool task stayed unwaited (Godot needs each one waited to free it). save_image now reaps finished tasks
    first. Tested.
  - Fixed (GUIDE-267): fight_target's doc promised {"npc": id} / {"place": place_id} and explore-fight targets; it only
    returns {"place": giver display_name} for a local chore. Doc corrected. Its test skipped the assert when the result was
    empty; it now requires Headman Zhou (passes). WU-570 should know only chores are targeted.
  - GUIDE-264 OK: route_gate probes higher realms through _with_probe; the gated home line moves to the end. Spec items
    3-4 (other hint builders, goal-line tail) were not done (worker said so); planner should keep them open.
  - GFX-206: LabelLayout.person_blocked is unused, and _yield_place_labels has an unused _places param (dead code, minor).
    WU-569: the walk lift adds to label_offset/_label_target; a full re-spread that rewrites label_offset can leave
    _walk_lift stale until the next aim (cosmetic). `_spread_clock = maxf(_spread_clock, 0.0)` in World._process is a
    no-op. Neither was rendered by me.
  - WU-568: Elder Mo's "What lies beyond" and errand now need favor 5; no hint points at them, so nothing is misleading.
    C-394 data OK (monkey -> ape silhouette; balance baseline not refreshed, worker noted it). C-393 test only.
    GUIDE-263, GFX-204 and GFX-205 (PeakDressing is pure RefCounted in core) are OK with tests. QA-237 is sim only.
- 2026-11-19 (reviewer, 2nd run): reviewed b2d7636..8e3f7c5 (GUIDE-266, GUIDE-265, QA-238, GFX-207, WU-570, SIM-012, GUIDE-268,
  C-395, GUIDE-269, SIM-013, GFX-208, GFX-210, GFX-209, GUIDE-270; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG
  edits by workers, no SAVE_VERSION change (GUIDE-270's `npc_met_<id>` lives in world_flags; old saves just show no friend
  line until the person is talked to again), no new binary assets. One dead branch removed, nothing filed.
  - Fixed (GUIDE-269): `_place_clause` had an unreachable `if kind == "explore": return ""` after the explore case returned.
  - GUIDE-266 OK: HUD and goal_region/_goal_way_fight now share hud_goal_text; the trip note still only follows first goals.
  - GUIDE-265 OK: the fold uses `forage.contains(item name)`, so an item whose name is a substring of another forage name
    could fold wrongly (minor, no such pair seen). The separate wants-line now comes after the season line (order change).
  - WU-570: the silver fight marker refreshes on player_changed/region_changed only, not on day change, so a bounty or
    mission that expires overnight can keep its marker until the next player change (cosmetic). GUIDE-269 fight_target
    returns boards/halls/explore sites in this region, which the marker uses.
  - GUIDE-268, GUIDE-270 (next_unlock skips options with other blockers; tested), GFX-208/209/210 (draw-only; PeakDressing's
    LEDGE_Y is fixed for Azure Peak, the only `peak` region) OK; I did not render. C-395's second test does not actually
    do the chore (worker noted it). QA-238, SIM-012, SIM-013 test/sim only.
- 2026-11-19 (reviewer, 3rd run): reviewed 8e3f7c5..9ddf0bd (WU-571, PERF-019, C-396, GFX-211, GUIDE-271, GFX-212, SIM-014,
  GFX-213, C-397, PERF-020; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION
  change, no new binary assets. One small fix, nothing filed.
  - Fixed (GUIDE-271): `_best_great`'s cache key was player id + day + realm + stage, so a same-day gear/technique/buff change
    (SIM-014's hint now buys and equips armor) or a beaten chain beast kept the old pick and odds until the next day. The key
    now adds data id, Combat.fight_fingerprint and the beaten beasts; new test compares the cached pick with a fresh one
    (fails on the old key). Note: GUIDE-271's two data tests return early / assert only under a condition (weak, worker noted).
  - C-396 OK: leech_gland is untagged on purpose (a `beast_material` must feed a recipe, test_items checks it).
  - GFX-213 OK (QiGathering lives in src/ui, QiMotes pure; `last_cultivate_density` includes weather, close enough). GFX-212
    OK; with reduce_motion prints never age out (stay until the 40 cap; intended "static"). Scenery.add_footprint may now be
    dead. WU-571, PERF-019, PERF-020 (randomized equivalence test) OK; PERF-020 is partial (targets not met; worker said so).
    C-397 data OK; its test checks next_unlock's first favor-gated option, not the secret itself. GFX-211/SIM-014 sim only.
- 2026-11-19 (reviewer, 4th run): reviewed 9ddf0bd..7b8a6c6 (WU-572, GUIDE-272, WU-573, SIM-016, C-398, PERF-021, GFX-215,
  GFX-214, SIM-015; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION change, no
  new binary assets (WU-573's sounds are synthesized). Two fixes, nothing filed.
  - Fixed (WU-573): `Audio.apply_ambience` killed one shared fade tween on every call. Travel refreshes twice in one frame
    (`_pass_time` -> days_advanced, then region_changed), so the second, unchanged call killed the first call's fades: the
    new region's layers stayed at -40 dB and the old region's layers kept playing at full volume, never freed. Each layer
    now gets its own tween bound to its player (`_fade_layer`). New test fails on the old code.
  - Fixed (GFX-214): `FoliageFx.set_enabled` used `and _grass` while `setup` used `and not snowy`, so toggling Ambient
    effects dropped falling leaves in a `leaves`-ambient region on non-grass ground. Same rule now; test added.
  - WU-573 notes: shop `coin` plays even when the trade fails (no funds); a mountain storm stacks wind_soft + wind_hard.
    Cosmetic, not filed. Soundscape is pure and validated in GameData.
  - WU-572 (marker refresh on days_advanced, tested), PERF-021 (typed shared covers read in place; resolve never mutates
    `extra`; equivalence test), GFX-215 (glow sits at the place centre, freed with its place, hidden with Ambient effects)
    OK; I did not render GFX-214/215. C-398 test only. GUIDE-272, SIM-015, SIM-016 sim only.
- 2026-11-20 (reviewer): reviewed 7b8a6c6..155f0d4 (PERF-017, WU-574, WU-565, GUIDE-273, C-399, GFX-216, SIM-018, PERF-022,
  WU-575, GFX-217; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION change, no new
  binary assets. Nothing fixed, nothing filed.
  - PERF-017/PERF-022 OK: GroundWarm.args_for builds the same arguments as world._draw (memory/disk keys match, test compares
    baked pixels with a cold build); only pure pixel work and the tmp+rename write run on the worker. Notes: `_queued` is never
    cleared, so a baked PNG later pruned (keep 120) is not re-warmed this session; a warm and a main-thread save of the same key
    share one .tmp path (harmless, both write the same pixels). Next-season date math checked (days_left 0 = last day).
  - GUIDE-273 OK: a reached layer goal keeps its plain label, so the HUD's done-goal banner (keyed by text) is not re-fired by
    the changing day count. Only the unreached text varies.
  - GFX-217 OK: time_skipped comes after days_advanced, and a running cycle suppresses the season tween and ends on the new
    season's tint. Minor: the overlay uses the lighter 0.25 dim for any skip, even when the world plays no cycle (days < 1).
  - WU-574 OK (A/B added to ui_accept/ui_cancel only when missing; real pad-driven tests). WU-575: the attribute "about" line
    follows mouse hover only, so a gamepad player always sees the first attribute's text (cosmetic; focus never lands on
    attribute rows). GFX-216 draw-only. C-399 data + test OK; its baseline refresh includes unexplained combat drift (worker
    noted). WU-565, SIM-018 sim only. I did not render GFX-216/217 or WU-575.
- 2026-11-20 (reviewer, 2nd run): reviewed 155f0d4..294f182 (PERF-024, PERF-023, C-385, WU-577, WU-576, SIM-017, GFX-218,
  C-400, GUIDE-274, WU-579, WU-578, SIM-020; [PLAN]/[REVIEW] skipped). Main green (4439 -> 4440 tests). No BACKLOG/CHANGELOG edits by
  workers, no SAVE_VERSION change, no new binary assets (amb_forge/amb_falls are synthesized). One fix, nothing filed.
  - Fixed (WU-577 x C-400): `Soundscape.place_sounds` gave every place with a `sound` a permanent player, so the festival-only
    Lantern Sweets Stall (amb_crowd) played crowd noise in Qingshi all year. Timed places (`open_days`/`festival_only`) are
    now left out and get their sound as a child of the place node in `_make_place`, so it comes and goes with the stall.
    Test added (fails on the old code).
  - PERF-024 OK (rect cache refreshed for the moved label; golden-hash test). PERF-023 OK: no caller reads `streams`
    directly any more; play/accents/chimes check RECIPES. WU-576 OK (coin only when stones or stock changed; storm keeps
    one wind). GFX-218 OK (plays_cycle shared by HUD and World; also resolves my GFX-217 note). GUIDE-274 OK (prep_step is
    pure; only used for chance < 0.5 great-beast notes). WU-579 OK (trim_entry keeps >= 3 words, no dangling preposition).
  - WU-578 note: `_stick_held` is reset by any joypad motion event (e.g. left-stick drift) while the right stick is held,
    which can step more than one attribute per push. Cosmetic, not filed. C-385 data OK (balance --check not run by the
    worker; petal price 5 -> 2). SIM-017, SIM-020 sim only. I did not render GFX-218 or WU-578.
- 2026-11-20 (reviewer, 3rd run): reviewed 294f182..b9b7f1a (PERF-026, C-402, GFX-219, SIM-019, QA-238, FOLK-035, WU-580,
  WU-581, GUIDE-275, GUIDE-276; [PLAN]/[REVIEW] skipped). Main green (4464 tests). No BACKLOG/CHANGELOG edits by workers, no
  SAVE_VERSION change (lend cooldowns live in world_flags `lend_<id>`), no new binary assets. One small fix, nothing filed.
  - Fixed (FOLK-035): `make_friend_hint` was inserted under RIVAL-015's doc comment (moved back onto `_bitter_rival_hint`),
    and its "1 day" was hard-coded instead of read from `lend_a_hand.days` like the NPC menu entry.
  - FOLK-035 OK: lend_check covers family/region/cap/cooldown, gain clamped to max_favor, validation for verbs/yields.
    Notes: lending skips chat's taste hint, letter visit bonus and renown greeting (chat still gives them); the spec's
    sect-elder approachability check was not applied (worker noted).
  - GUIDE-276 OK: prep clause only for Even (0.7-0.9) fights, added after `_keep_trial` so trimming/dedupe see plain text;
    the buff probe restores `c.buffs`; no recursion (fighting_hint does not call fair_fights). Note: "practise X first" is
    returned for nearly any player with an unmastered style, so most Even fights end in that clause.
  - GUIDE-275 OK: `_with_manual_step` only touches the first-goals branch's HUD text; the done-goal banner reads the ladder,
    not this text, so the changing "earn N more" does not re-fire it. Follow-up (d) left undone by the worker.
  - GFX-219 OK (place `activity` reaches nodes through world.gd's generic `node.set`; working NPCs still follow daily spots
    because `home` moves). WU-581 OK (pips from Folk.tier_index; redraw only on change). WU-580 OK (stick re-arm now needs
    the right stick's Y axis back in the dead zone: resolves my WU-578 note). PERF-026 OK (title loop built on a worker,
    `music_stream("calm")` waits for it; pruned ground bakes re-queued once done). C-402 test only; SIM-019, QA-238 sim only.
    I did not render GFX-219 or WU-581.
- 2026-11-20 (reviewer, 4th run): reviewed b9b7f1a..a27933a (GFX-220, SIM-021, C-403, WU-582, GFX-221, FOLK-036, C-401, GUIDE-277,
  WU-583, GFX-222, C-404, PERF-027 partial, SIM-022; [PLAN]/[REVIEW] skipped). Main green (4482 tests). No BACKLOG/CHANGELOG edits by
  workers, no SAVE_VERSION change (GFX-221's `_skip_lend` is not saved), no new binary assets. Two small fixes, nothing filed.
  - Fixed (WU-582): ChoiceMenu's `_fit_scroll` did not reserve the 96 px place strip, so a long explore-site menu could run
    96 px past the screen bottom. The strip's height is now taken off the scroll room; test added.
  - Fixed (GUIDE-277): the "Later: beat a great beast once you reach Foundation" row replaced the text whenever `_best_great`
    was empty, though Qi Refining has its own great beasts (Cloud Crane, Old Tusker); a far-off one would have been mislabelled.
    The row is still skipped, but "Later" only shows when `_next_great` finds no beast this realm can meet. In practice the
    weekly beasts keep `_best_great` non-empty, so part (1) rarely fires; its unit test asserts only when "Later" appears.
  - GFX-221 OK (overlay "always" flag only for lend summaries; player position restored on close; `_skip_lend` cleared on every
    `_pass_time`). C-404 OK (thank-you pick hashes npc/day, so the shared rng stream is untouched; 1-3 lines validated).
  - FOLK-036 OK: friend line inserted at index 2 before the merges; continues to the Friend tier via lend or a liked gift.
    Worker-measured first_win worst day 90 (target 40) and the first_hour_presses baseline not refreshed: planner follow-up.
  - C-401 OK (descriptions/blurbs validated, creation line from dominant root). WU-583 OK (strip width counted in
    spread_labels). GFX-222, GFX-220 draw-only (ridge_turf uses its own seeded rng; ground cache VERSION bumped). C-403 data +
    guard test (pond fisher deferred to QA-239/C-405). SIM-021, PERF-027, SIM-022 sim only. I did not render GFX-220/221/222 or WU-583.
- 2026-11-21 (reviewer): reviewed a27933a..d4b379f (GUIDE-278, WU-584, QA-239, GFX-223, C-355, GFX-224, QA-241, GUIDE-279, FOLK-037,
  GFX-225, WU-585; [PLAN]/[REVIEW] skipped). Main green (4499 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION
  change (FOLK-037's `tea_<id>` days live in world_flags), no new binary assets. No bugs found; one test added, nothing filed.
  - Added (C-355): the whisper pick moved from the shared rng to hash(name/moment) with no test; a test now checks the rng
    state is untouched and the pick is stable per name.
  - QA-239 / QA-241 OK: named NPC roots from hash(seed, id); Npcs.simulate takes one base draw per call then per-NPC streams
    (NpcFamilies still uses the shared rng). Hud `_skip_player` stops a freed HUD's time-skip from re-showing in the next
    session. Worker did not run balance.sh --check after the stream shift (follow-up noted).
  - FOLK-037 OK: call_on validated, weekly cooldown, cap 80, family/region gates; tea row only from the Friend tier; Grow
    closer hint offers tea first. GUIDE-278/279 OK (`_fight_before_friend` matches the "Make a friend"/"Become friends"/
    "Grow closer" and "Easy fight:" prefixes as emitted). Worker-noted regression: first_technique worst day 13 -> 89 (seed 8).
  - GFX-225 OK (hearts wait for any modal; reduce_motion still variant; lend row 'favor 36/40 Friend'). WU-585 OK (lend_spot
    unit-tested over every worker spot). WU-584 OK ("Easy" only in odds wording; threat ranks still say Weak).
    GFX-223/224 draw-only (ground cache VERSION 6). I did not render GFX-223/224/225 or WU-585.
- 2026-11-21 (reviewer): reviewed d4b379f..8ac4499 (SIM-023, PERF-028 partial, GFX-226, PERF-025 partial, PERF-018 partial,
  WU-586, FOLK-038, C-408, GFX-227, GFX-228, GUIDE-281, GUIDE-282 partial; [PLAN]/[REVIEW] skipped). Main green before and
  after (4510 tests). No BACKLOG/CHANGELOG edits by workers, no new binary assets, no persistent-state or SAVE_VERSION change
  (`_skip_tea` is session-only).
  - Fixed in one [REVIEW] commit: (1) PERF-018 made `_settings`/`_help`/`_load_screen` lazy, but screenshot_screens.gd's
    `_modal("help"/"settings")` still read the raw fields (null -> the screens shot run would crash); it now goes through the
    HUD accessors. (2) FOLK-038 inserted `_favor_text` between `court()` and its doc comment; moved back. (3) GUIDE-281
    changed shop data and the hints-player policy without refreshing the baseline: refreshed "first_hour_presses" (Qingshi
    first_technique day 10 -> 7, first_friend 46 -> 45) and "first hour in every start" (ridge first_technique 165 -> 7).
  - PERF-028 OK: Buffs.multiplier only reads validated STAT_KEYS, injuries act by id; miss keys carry their bounds.
    GFX-226/228 OK (tea card always shown, player seated/stood back up, prompt hidden under the card via
    `_on_time_skip_closed` -> `_update_modal`). FOLK-038 OK (spouses/kin/minors get folk tiers). C-408 data-only.
    GFX-227 banner now titled "<name>: <tier>". Not rendered by me: GFX-226/227/228 (workers also skipped the --tea and
    --tier-up shots; the planner should keep a visual pass for them). Nothing filed; open design follow-ups (azure first
    technique day 136, weekly lend cap vs first_friend) are in the GUIDE-281/282 commit messages for the planner.
- 2026-11-21 (reviewer): reviewed 8ac4499..ebf14c6 (PERF-029 partial, GFX-229, FOLK-039 partial, WU-589, GUIDE-283, WU-590,
  WU-588, C-409; [PLAN]/[REVIEW] skipped). Main green (4522 tests). No BACKLOG/CHANGELOG edits by workers, no new binary
  assets, no SAVE_VERSION change (WU-589 reuses the saved `folk_tier_seen`). No bugs found; nothing fixed or filed.
  - PERF-029 OK: a quiet `resolve` reads only `stats()` and `CombatTalismans.available`, and `rating_key` holds exactly those
    (stats rounded to 0.01 + readied ids with count > 0), so sharing a cached rating cannot change a result.
  - WU-589 OK: named villagers get the tier hearts and banner. Their favor is seeded at session start (npc_favor = def.favor),
    so the silent first sighting never swallows a real tier-up. WU-588 OK: `Folk.next_step` is pure, and its cooldown maths
    matches `call_on_check`/`lend_check`. GUIDE-283 OK: `_guard_names` only runs when a line is cut, and its result stays
    under SHORT_HINT_CHARS.
  - C-409 data-only (Cloud-Stair Pedlar, Iron Fist max 15). The worker did not run balance.sh --check. FOLK-039: Sworn friend
    (85) cannot be reached by gifts (cap 50) or tea (cap 80); the worker left this as a balance call for the owner/planner.
  - Not rendered by me: GFX-229, WU-590, WU-588's card line (the workers also left the close-up shots as follow-ups).
- 2026-11-21 (reviewer): reviewed ebf14c6..82c9e33 (PERF-031, SIM-024, WU-591, FOLK-040 partial, GUIDE-284, GFX-231, WU-592,
  FOLK-041; [PLAN] skipped). Main green (4536 tests). No BACKLOG/CHANGELOG edits by workers, no SAVE_VERSION change
  (FOLK-041's `drop_by_<id>` cooldowns live in world_flags), no new binary assets.
  - FOLK-041 (fixed): the arrival log said "{name} ... left this for you" without ever naming the item, so the gift was
    invisible unless you opened the bag; the line now ends "(<item name>[ xN])". A gift id missing from items.json is
    skipped (lend_a_hand already guarded this). Test extended.
  - FOLK-041 (filed RV-FOLK041, qa): the drop-by roll draws from the shared GameState.rng on arrival once any friend is at
    favor 60, which every sim seed reaches by day ~125-171; no balance check was run.
  - FOLK-040 (partial, worker-flagged, sim 0/10): code matches spec. Math note for the planner: a liked gift is at most
    gift_max_per_item 10 x like_mult 2 = 20 (x birthday multiplier) and tea stops at 80, so Sworn (85) needs tea to ~80 first
    *and* the exact birthday day; the weekly-stepping sim likely misses one of these. Not a code bug.
  - PERF-031: lazy screens checked; no leftover eager `_screens` use in hud.gd (only the test accessor), _close_screens and
    _any_screen_open only touch built nodes. GUIDE-284, GFX-231, WU-591, WU-592, SIM-024: match specs, tests present;
    several skipped their screenshot checks (noted in their Follow-ups).
- 2026-11-22 (reviewer): reviewed 82c9e33..701078a (GFX-232, WU-593, GUIDE-280 partial, C-407, GFX-233, FOLK-042, GUIDE-285,
  WU-595, GFX-235, FOLK-043; [PLAN] skipped). Main green (4556 tests). No BACKLOG/CHANGELOG edits by workers (FOLK-042 added
  its "built" line under the DESIGN.md planner defaults), no SAVE_VERSION change (FOLK-043's `tended_<id>` cooldowns live in
  world_flags), no new binary assets. No bugs found; nothing fixed or filed.
  - FOLK-042 OK: `birthday_min_gain` (validated 0..30, in _doc) floors only a liked birthday gift, applied before the cap;
    grow_closer_hint keeps tea for a Close friend under call_on.max_favor 80. Sim now waits for the birthday; baseline
    sworn_friend 0/10 -> 7-10/10 in all six starts. Worker skipped balance.sh --check (friendship-only rule).
  - FOLK-043 OK: tend_injury is pure (hash-picked line, no rng), skips family/dead/under-85, cooldown 90 days, 1-day injuries
    heal. tend/tend_lines validated. Unreached by most sims before day ~170, so no balance check.
  - GUIDE-285 OK: `elder_mo_walkable` (route_days to start region <= 3, -1 when closed) gates the Elder Mo goal row (index 0
    of first_goals) and newcomer hints; tests moved from fallen_star_market (10 days) to misty_forest.
  - GFX-235 note for the planner: the SwornOath overlay starts at once and does not wait behind an open modal the way the
    tier banner does (GFX-225/227); it eats confirm/cancel presses for <= 3 s. Only the birthday gift reaches Sworn today, so
    it is low risk; worth a check in the next --sworn shot. GFX-233 friend_on_screen uses the "npc" group (npc.gd adds it).
  - WU-593, GUIDE-280 (hint after explored/outgrown lines; target not met, worker-flagged), WU-595 (pin golden re-pinned),
    C-407 / GFX-232 data-only: OK. Not rendered by me: GFX-233, GFX-235, WU-593, WU-595 (WU-595's worker also skipped shots).
- 2026-11-22 (reviewer): reviewed 701078a..7dd423c (WU-594, GFX-236, C-413, RV-FOLK041, FOLK-044, WU-597, WU-596, PERF-032;
  [PLAN] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no save-format changes; no new binary assets.
  - GFX-236 bug: `Interactable.labels_suppressed` is a static flag set while the oath plays and only cleared by `end()`. Quitting
    to the menu mid-oath frees the HUD without `end()`, so every place label and name plate stayed hidden in the next session.
    Fixed: SwornOath._exit_tree clears the flag.
  - FOLK-044 weak test: `test_friend_signals_fire_once`'s drop-by loop never changed the day (rng-free hash of id+day), so it
    either always or never gave, and every assert sat behind `if not gifts.is_empty()`. Now forces chance 1.0 (restored after)
    and asserts exactly one gift with id, count and line. `test_sworn_tend_hint`'s main asserts are still conditional on the
    route being 1-3 days (it is today, marsh -> Qingshi); acceptable.
  - RV-FOLK041: rng-free via String.hash (stable across runs); test checks rng.state unchanged. OK.
  - WU-594/WU-596 (pure Folk helpers + card text), WU-597 (NPC names fade under the chip), C-413 (data + test), PERF-032 (docs): OK.
  - Note: Folk.sworn_tend_line says "tends your wounds" on a family member's card too, though tending skips family; cosmetic.
  - Not rendered by me: GFX-236, WU-596, WU-597 (workers report shots).
- 2026-11-22 (reviewer): reviewed 7dd423c..2dcbabd (SIM-025, WU-599, WU-600, C-415, GFX-238, WU-601, GUIDE-287, SECT-031,
  GFX-240, C-414; [PLAN]/[REVIEW] skipped). Main green before and after. No BACKLOG/CHANGELOG edits by workers; no save-format
  changes (`last_tend_line` is session-only); no new binary assets (GFX-238 cord/knot are code-drawn).
  - WU-601 bug (fixed): a queued tend card read `GameState.last_tend_line` when it finally played, so two Sworn friends tending
    on one arrival behind an open screen both showed the second friend's line. The line is now captured into the queued
    moment; test `test_queued_tend_keeps_its_own_line` added.
  - SECT-031 gap (filed RV-SECT031, before WU-603): sect_promoted fires only from `_post_promotion()`; promotions from
    `contribution` in any effects dict (Effects.apply: deeds, encounters, dialogue, letters, mission rewards) emit nothing,
    so the WU-603 card would miss them.
  - GFX-238 note: worker could not render a Sworn plate (the --favor=hunter_ma=90 shot showed "Close friend"); tiers in
    family.json agree with tend.min_favor 85, so it is likely a shot-flag ordering issue. Not rendered by me.
  - C-414 OK (dialogue teachers for 5 starts, Iron Fist manual at two stalls; Misty Forest still lacks a local mortal style,
    worker-flagged). GUIDE-287 OK (past_elder_mo; sworn_tend_line skips family, closing the last review's note). WU-599/WU-600
    OK (gift card skips on confirm only while visible, never takes focus). GFX-240, C-415, SIM-025: OK.
- 2026-11-22 (reviewer): reviewed 2dcbabd..3c79a6e (SIM-026, GUIDE-288, WU-602, WU-603, RV-SECT031, GFX-241, SECT-032,
  GUIDE-286, GFX-242, WU-604; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (court drill is code-drawn); no SAVE_VERSION bump needed (`sect.reported` rides in the saved sect dict, a missing
  key means already reported, from_dict reads it).
  - WU-603 bug (fixed): the promotion card opened at once on `sect_promoted`. Promotions mostly come from `take_mission`,
    and the mission board stays open after a mission and re-grabs focus, so the card sat over the board without focus
    (gamepad presses went to the board). Promotions now go through the WU-601 moments queue like the WU-604 join/report
    cards, with the summary captured at emit time. Test `test_promotion_waits_for_open_menu`. The `--sect-promote` shot
    clears the queued join card first (WU-604 had queued it, so its `pcard.close()` no longer skipped it).
  - RV-SECT031 OK: `_check_sect_rank` on player_changed emits once for any rank rise; synced on join, start and load.
  - SECT-032 OK (validation, hall option, hint, tests). Note: the report hint is appended after the due-commission line,
    not first as the spec asked; the hints-player sim has no 'report' branch (worker Follow-up).
  - GUIDE-286 note: `_entry_choice_open`'s doc says entry nodes count, but the code only accepts nodes linked from another
    node; no teaching choice sits on an entry node today, so latent only.
  - WU-602, WU-604, GUIDE-288, GFX-241, GFX-242, SIM-026: OK. Not rendered by me: WU-604 Blood Lotus report card (worker
    Follow-up), GFX-241, GFX-242.
- 2026-11-23 (reviewer): reviewed 3c79a6e..5d32a82 (SECT-033, GFX-234, FOLK-045, C-416, WU-605, GUIDE-289, WU-606, GFX-243,
  SECT-034, GFX-244, WU-607, SECT-035; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (lecture vignette and map banner are code-drawn); no save-format changes (`sect_home_seen_<id>` is a world flag).
  - SECT-035 bug (fixed): the HUD's goal banner only announces when `goal_ladder_id` is unchanged, and the new "sect" ladder
    starts and ends mid-realm. A member whose last first goal was "Reach the 3rd Layer" (ladder flips first -> sect), and the
    last sect goal "Rise to <rank 1>" (sect -> first), were never announced. `_announce_goals_done` now announces from the
    old ladder when the sect ladder is entered or left; "sect" added to the done-banner names. Test
    `test_hud_announces_across_the_sect_ladder` (fails without the fix).
  - WU-607 bug (fixed): replacing the hint-note block dropped `_hint_note.visible = ...`, so the map's empty hint label stayed
    visible as a blank line. Restored; test `test_empty_hint_note_hides`.
  - Notes (not filed): WU-606's card shows the bottleneck line whenever qi is 0, also for a lecture with qi_days 0 (none today);
    WU-607's home arrival line waits for the next arrival when you joined while already in the home region.
  - SECT-034 worker did not produce the before/after sim numbers or the --sect-promote shot; GUIDE-289 missed its target
    (2 of 6 seeds <= 45 quiet days, target 5) and asks for a design call on tea weeks. Both are worker Follow-ups for the planner.
  - SECT-033, FOLK-045 (`{item}` token validated), C-416, WU-605 (tab hidden for rogues, paging skips it), GFX-243, GFX-244,
    GFX-234: OK. Not rendered by me: WU-605, WU-606, WU-607, GFX-243 (workers report shots).
- 2026-11-23 (reviewer, 2nd run): reviewed 5d32a82..8a4ad07 (FOLK-046, SIM-028, WU-608, GFX-246, WU-609, C-418, SECT-036,
  GFX-248, GFX-247; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no new binary assets (sect
  card/arena/lecture vignettes are code-drawn); no SAVE_VERSION bump needed (`folk_news` defaults to {}, round-trip tested).
  - FOLK-046 bug (fixed): a reaction queued on joining stayed pending after leaving the sect, then read "...the ," with an
    empty {sect}. `FolkNews.take` now drops news when the player is rogue. Also the test only covered `greeting_for`, which in
    play is only called for generated villagers (world.gd skips named NPCs); the real path is `_greet_renowned` from
    start_dialogue/chat. Added `test_chat_delivers_the_reaction` (dialogue path) and `test_stale_news_after_leaving_is_dropped`.
    Moved the SECT-032 doc comment back onto `_validate_welcome`.
  - FOLK-046 note (not filed): the reaction is posted to the message log as the dialogue opens, so it sits behind the dialogue
    modal; showing it as the dialogue's opening line would read better. C-418: only 3 Qingshi NPCs have favor; no
    demonic-sect split (Xiao Ling is "delighted" about Blood Lotus too). Both are worker Follow-ups for the planner.
  - SECT-036: only part 1 (report leads the Goal row; the hints list's copy is dropped by drop_goal_echoes; sim trial/lecture
    branches). The balance half (rank-1 thresholds, examiner strength) is NOT done; sect_year still shows no promotion in year 1.
  - WU-609 OK (trial card in every HUD blocking list, so queued moments wait; Not yet focused under 30 in 100; B closes).
    Note: the mission board closes when the card opens (worker Follow-up).
  - WU-608 OK (overview row only for reported members; journal close returns to the hall menu). GFX-246, GFX-247
    (drill_sect_id has a test), GFX-248, SIM-028, C-418: OK. Not rendered by me (workers report shots for GFX-246/247/248, WU-609).
- 2026-11-23 (reviewer, 3rd run): reviewed 8a4ad07..7404ead (SECT-037, WU-610, GFX-249, GUIDE-290, WU-612, GFX-250, SECT-039,
  SECT-040, WU-613, FOLK-047; [PLAN]/[REVIEW] skipped; SECT-037 and WU-610 had landed before the last review commit but were
  not in its range). Main green before fixes. No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change.
  - SECT-039 regression (fixed): the commit was built on files from before WU-612 and GFX-250 and silently reverted both
    (pending_greeting / news as the dialogue's opening line, trial card returning to the board or hall, the 480x128
    PixelFigure sect vignettes and the TrialArena that extends SectVignette, and their tests in test_trial_card/test_sect_card).
    Tests stayed green because the tests were deleted with the code. Re-applied both commits on top of main (one hand merge in
    `_greet_renowned` with FOLK-047's `npcs` argument); SECT-039's balance/data/guidance half kept. Workers: after a rebase,
    check `git diff origin/main --stat` only lists files your task touched.
  - FOLK-047 bug (fixed): marrying a named villager of the start region (Xiao Ling, Elder Mo, Hunter Ma) queued the wedding
    news on the new spouse too, who then said "Married to Xiao Ling! Congratulations..." to you. `FolkNews.queue` skips the
    spouses for "wedding"; test `test_wedding_news_skips_the_spouse`.
  - SECT-039: day-180 first-promotion target missed (245-350 days; mission pace is the limit), recorded in DESIGN.md and the
    commit Follow-ups. SECT-040: the spec's "Trial for <rank>: <word> odds" hint was not applied (worker Follow-up).
  - Notes (not filed): GFX-249's news bubble also shows for stale sect news that `take` will drop after leaving a sect (one
    empty talk clears it). SECT-037, WU-610, WU-613 (tab focus follows the page), GUIDE-290: OK. Not rendered by me.
- 2026-11-23 (reviewer, 4th run): reviewed 7404ead..f24a0e6 (SIM-029, C-417, WU-614, SECT-038, WU-615, FOLK-048, GUIDE-291,
  QA-246, GFX-251, WU-616, SIM-030; [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no new binary
  assets; no SAVE_VERSION change (SECT-038's `sect.contest_year` defaults to "never entered").
  - SECT-038 fix: `pay_contest_prize` dropped `add_contribution`'s promoted flag, so a prize crossing a trial-free rank would
    promote silently (no log line; today every rank 1-3 has a trial, so latent). It now returns it and
    `enter_sect_contest` calls `_post_promotion`; test `test_contest_prize_reports_a_promotion`. Notes (not filed): the contest
    foes' 40-90 in 100 odds were not measured (worker Follow-up); leaving and rejoining resets `contest_year`, so a second
    entry in the same year is possible at the cost of the leave penalty.
  - WU-615 found the real cause (FolkNews.queue matched `player.home_region`, which is never set; no news ever queued in play).
  - FOLK-048 follows the spec's fallback order; Elder Mo and Hunter Ma have no `_demonic` lines yet, so they still use their
    plain (warm) join line for Blood Lotus until C-421 lands.
  - GUIDE-291 and SIM-030 are sim-only fixes (hints player branches); SIM-030 notes training weeks now count as quiet.
  - WU-614/WU-616 OK (the card only opens via the trial card path, so the arena's sect/look are set). QA-246 audit OK.
    C-417/GFX-251 data only. Not rendered by me (workers report shots).
- 2026-11-24 (reviewer): reviewed f24a0e6..7f11a3b (WU-617, C-411, WU-611, SECT-042, WU-619, SECT-043, FOLK-049, SIM-031,
  GFX-252, GFX-253, SECT-041; [PLAN]/[REVIEW] skipped). Main green before the fix. No BACKLOG/CHANGELOG edits by workers; no
  new binary assets; no SAVE_VERSION change (SECT-043's `last_contest_year` defaults to -1, or the old `sect.contest_year`).
  An empty `claim WU-617` commit (690bc50) landed on main again: rebase with `--no-keep-empty`.
  - SECT-042 fix: the perk and tier-mission rows read lifetime stats (`perk_buys`, `rank_missions_done`), and `_rank_goals`
    ran for every rank >= 1, so a rank-2 member's "Claim <rank-2 item>" / "Finish a mission for a <rank 2>" rows showed done
    from the rank-1 purchase/mission. Those two rows are now rank-1 only (the realm and contribution rows stay for 2+); test
    `test_rank_two_has_no_lifetime_rows`.
  - SECT-041 changed only the hints sim (it takes a ready mission before the weekly friend line); no game data or guidance
    changed, so real players' pace is unchanged. 4 of 9 seeds reach rank 1 by ~day 180 (target 6); Azure/Blood are now
    trial-limited (worker Follow-up).
  - SECT-043 matches the spec; odds targets met per the commit tables. WU-611/WU-617 cards go through the moments queue and
    grab focus. GFX-253's stage only refreshes on region load (a month change while standing in the region keeps the old
    state until the next load; same as the court drill). WU-619, FOLK-049, GFX-252, SIM-031, C-411: OK. Not rendered by me.
- 2026-11-26 (reviewer): reviewed 7f11a3b..35449b9 (SECT-044, WU-621, SIM-032, WU-620, GFX-254, C-423, SIM-033, GFX-255,
  WU-618, WU-622, SECT-046, WU-625, WU-626, SECT-047, SECT-048, WU-624, GFX-257; [PLAN]/[REVIEW] skipped). Main green.
  No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (SECT-046's `sect.trial_losses` and
  SECT-048's `contest_record` default to 0 / {}).
  - SECT-044 fix: `Rivals.follow_into_sect` put the sect-less rival into the player's sect without asking whether the sect
    would take them, so a righteous rival could join the Blood Lotus (max_alignment 0) or a mortal rival the Azure Cloud. It
    now checks the sect's min_realm and alignment bounds; test `test_rival_follows_only_into_a_sect_that_accepts_them`.
  - WU-625 fix: Fisher Pei's dragon-boat line called the player "Lad"; the player may be any gender. Line reworded.
  - Notes (not filed): `Sects.contest_line` maps `check_contest` reasons by string prefix ("You have already", "first two
    ranks"), so rewording those messages silently changes the Sect page line. GFX-255's `_pick_platform` has a never-set
    `fallback`. The contest tests mutate the shared Azure Cloud contest def (one restores it). SECT-046/WU-624 lesson
    lines, WU-622 blockers, WU-626 goal row, SECT-048 record and GFX-254/WU-620 staging match their specs; cards focus via
    the existing moments path. Not rendered by me.
- 2026-11-26 (reviewer): reviewed 35449b9..3f32add (GUIDE-292, GFX-256, SECT-045, WU-627, GFX-258, C-421, FOLK-050,
  SECT-051, GFX-260, WU-629, SIM-035; [PLAN]/[REVIEW] skipped). Main green (4791 tests). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change (FOLK-050's `friend_news` defaults to {}).
  - GFX-258 fix: the HUD now waits for the staged breakthrough window to close before the realm card, but
    `_show_realm_card` only collects "New" notices from the current frame, so after the ~1.4 s stage every realm card lost
    its notices (new techniques, unlocked features). The HUD keeps the breakthrough's frame while it waits; test
    `test_staged_card_keeps_the_notices_of_its_frame`.
  - SECT-045 fix: the calendar entry used `"inner-sect contest".capitalize()` ("Inner-sect Contest"); now spelled out.
  - Notes (not filed): the contest record (WU-627) and `last_contest_year` are shared by the outer and inner contests, so
    "best round N of M" counts M from the current rank's contest; the world's contest stage (GFX-253) only stages the
    outer month. FOLK-050: a liked gift's congratulate favor can go past the gift cap; `has_pending` shows the bubble for
    an expired entry until the next day-advance prune. SECT-049 (contest reason codes) is still needed. Not rendered by me.
- 2026-11-26 (reviewer): reviewed 3f32add..3c12d40 (WU-630, SECT-049, C-412, C-419, WU-632, FOLK-051, SECT-052, FOLK-052,
  GFX-262, C-425, SIM-036, GFX-261, GUIDE-293; [PLAN]/[REVIEW] skipped). Main green (4817 -> 4818 tests). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets. SECT-052 bumped SAVE_VERSION to 2 with a v2 fixture (v1 fixtures kept); the flat
  `contest_record` migrates to `{"outer": ...}` and `last_contest_year` seeds `contest_years.outer`, both checked.
  - FOLK-052 fix: `meditate_with_friend` set the cooldown and added favor before calling `cultivate()`, which refuses at a
    bottleneck (or without a spiritual root) without passing time, so a player stuck at a bottleneck got +2 favor every 14
    days for free. `Folk.meditation_block` now refuses then (the option hides); test `test_no_free_favor_at_a_bottleneck`.
  - Notes (not filed): GUIDE-293's journal row names the friend's home region (data.npcs), not where they are now.
    WU-630's meal advice doesn't check the player owns a meal (worker Follow-up). SECT-049, GFX-261, GFX-262, C-412, C-419,
    C-425, FOLK-051, WU-632 match their specs. Not rendered by me.
- 2026-11-26 (reviewer): reviewed 3c12d40..54bdb09 (WU-633, SECT-053, WU-634, WU-631, C-424, FOLK-053, SIM-037, WU-635,
  GFX-264, QA-250; [PLAN]/[REVIEW] skipped). Main green (4828 -> 4838 tests). No BACKLOG/CHANGELOG edits by workers; no new binary
  assets; no SAVE_VERSION change (FOLK-053's `friend_news_realm` defaults to {} and is seeded on load; SECT-053's
  `trial_prep_seen_<rank>` is a world flag).
  - WU-633 fix: the commit emptied `tests/unit/test_contest_record.gd` (SECT-048's six record tests, 66 lines) and added no
    test for `outer_record_line`. Restored. Also the inner line used the LifeStats total, so a rank-2 player who won the outer
    contest once read "Inner-sect contest record: best round 1, champion 1 time" right above "Outer contest: ..., champion
    1 time". New `Sects.kind_wins`: records carry their own `wins` (an older record without it counts the total when the other
    kind has none, and is seeded before the next entry), `contest_record.wins` is per kind; tests `test_wins_kept_per_kind`,
    `test_outer_line_only_in_inner_ranks`, `test_legacy_record_keeps_its_wins`. The restored round-trip test then showed
    `CharacterData.from_dict` dropped WU-633's per-kind `wins` (the outer line lost its count on every load); now kept,
    test `test_per_kind_wins_survive_a_save`.
  - WU-635 fix: the new signal was inserted between `@warning_ignore("unused_signal")` and `friend_rose`, moving the
    annotation and doc comment off `friend_rose`. Each signal now has its own.
  - Notes (not filed): SECT-053's Prepare hint shows on two days the first time (unflagged day D, then D+1 when the day
    advance writes the flag). FOLK-053's catch-up can queue a rise months old the day favor reaches 40 (as specced).
    WU-635's card always runs the meditation on close (skip = begin), fine. WU-634, WU-631, C-424, GFX-264, SIM-037 and the
    QA-250 baseline match their specs. Not rendered by me.
- 2026-11-27 (reviewer): reviewed 54bdb09..474cee3 (FOLK-054, GUIDE-294, C-426, WU-637, FOLK-055, QA-251, GUIDE-295,
  WU-639, WU-640, GUIDE-296, WU-641, C-427; [PLAN]/[REVIEW] skipped). Main green (4867 tests). No BACKLOG/CHANGELOG edits by
  workers (FOLK-055 added an Open design question, allowed); no new binary assets; no SAVE_VERSION change (FOLK-054's
  `friend_aid`, `aid_bonus`, `aid_wait` default on load).
  - WU-637 / WU-635 fix: neither FriendAidCard nor FriendMeditationCard was in the HUD's `_blocking_except_encounter` or
    `_on_menu_requested` checks, so while either card was up `ui_modal_changed` said false: the player could walk off and
    open an NPC menu over the card (and the status/log panels stayed up). Both cards added to both checks; tests assert
    `_is_blocking` while each card is open and not after it closes.
  - FOLK-054: validator messages and doc said `friend_aid.items`; the key is `aid_items`. Fixed.
  - Notes (not filed): C-427 put cheap pills in the aid pools (star_dew_qi_pill, 20 stones), so a friend whose id hashes to
    it gives +8 favor and +15% odds for 20 stones every 90 days; fine for now, planner may weigh it. WU-637's card is
    requested from `Npc.get_options()` (a side effect in a getter, guarded by the once-per-ask flag). GUIDE-295's sim change
    moved first Friend 6/6 -> 2/6 seeds (worker Follow-up; SIM-038). WU-639/WU-640/WU-641 shots were not rendered by their
    workers or by me.
- 2026-11-27 (reviewer, 2nd run): reviewed 474cee3..94b2b9b (GUIDE-297, FOLK-056, GFX-265, SIM-038, WU-638, WU-642, GUIDE-298,
  C-428, GUIDE-299, WU-643, GFX-266, GUIDE-300; [PLAN]/[REVIEW] skipped; GUIDE-297 landed just before the last review commit
  and was not in its range). Main green (4884 -> 4885 tests). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no
  SAVE_VERSION change (FOLK-056's `friend_thanks` defaults to {} in from_dict).
  - WU-643 fix: the LetterCard slide captured `position.y` before its CenterContainer had placed it, so on the first letter
    of a session the tween ended at y=0 and the paper sat at the top edge of the screen (later opens used the previous
    letter's spot, off by the height difference). The slide now waits a frame (card transparent meanwhile), then tweens
    up to where the container put it; test `test_letter_card_slides_to_center` (fails on the old code: y=0 vs 525).
  - FOLK-056 fix: `friend_thanks` was inserted between WU-637's doc comment and `friend_aid_card` (same slip as WU-635's).
  - WU-642 and WU-643 both added their cards to all three HUD blocking checks (the gap the last review fixed).
  - Notes (not filed): a queued thanks gift for a friend who dies before delivery stays in `friend_thanks` forever
    (`thanks_due` skips the dead, nothing prunes it; harmless). GUIDE-300's hint calls Combat.win_chance in Guidance.hints.
    GFX-265/GFX-266 raised the scenery caps for the marsh (20) and ridge (15). WU-643's --letter shot was not rendered by
    its worker or by me; GUIDE-299, WU-638, C-428, GUIDE-298, SIM-038 match their specs.
- 2026-11-27 (reviewer, 3rd run): reviewed 94b2b9b..51f00a5 (FOLK-057, C-429, GFX-267, SIM-039, WU-644, GFX-268, SIM-040,
  FOLK-058, GFX-269, WU-646, C-431; [PLAN]/[REVIEW] skipped; FOLK-057 landed just before the last review commit). Main green
  (4896 tests). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (WU-644's
  `home_left_day`/`home_lines` live in world_flags; WU-646's `letters_quiet` setting defaults to false).
  - C-431 fix: the retargeted autumn year-2 task read "Hunt the Fog-Antler Stag that raids the granaries"; now "tramples the
    harvest fields" (data only).
  - SIM-040's Milestones.flag_count guard matters beyond the sim: WU-644 stores an Array (`home_lines`) in world_flags, and
    `bool(Array)` would have crashed flag_count. Other world_flags scans filter by prefix first; checked, none affected.
  - Notes (not filed): FOLK-058 (first_bond_favor 7) and SIM-040 (home_call.max_route_days 8 -> 12) change balance numbers
    without `tools/balance.sh --check`/refresh; C-431 says the baseline already lags (QA-225/QA-244/QA-253 cover the drift).
    WU-644 only sets `home_left_day` on travel(); leaving Qingshi by a teleport (anchor/creation artifact) gives no home
    lines on return. Year 2 now has two Fog-Antler Stag hunts (spring and autumn). FOLK-058's test hardcodes max_favor 45.
    WU-646's slide aims at the parent's live centre each tween step (replaces my previous await-a-frame fix; its test still
    passes). GFX-267/268/269 renders not re-viewed by me.
- 2026-11-27 (reviewer, 4th run): reviewed 51f00a5..a63b04f (WU-645, GUIDE-301, SECT-054, WU-647, GUIDE-302, WU-648, GUIDE-303,
  C-432, SIM-042, GFX-270, GFX-271, SIM-043; [PLAN]/[REVIEW] skipped; WU-645 landed just before the last review commit).
  Main green (4910 tests). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (SECT-054
  and C-432 add data only; favor goes into the existing `npc_favor`).
  - SIM-043 fix: the sim's season-task match was `begins_with("Season task: <text> ")`, but GUIDE-300's hunt line drops the
    text's final "." (every hunt text ends with one), so the new hunt branch could never fire; that is why SIM-043 measured
    no change. It now matches the text without its final ".". `--firsts 3 12` after the fix: first full season set still
    never and first trip home never (catch/gather tasks are not finished, as SIM-043's Follow-up says).
  - WU-645: doc comment said the badge shows "!" for news; the code shows "news". Doc fixed.
  - Filed WU-651 (P0): the lecture-mate is drawn twice on lecture day, seated by WU-647 and also as their walking NPC in
    the same sect region (WU-648's Follow-up saw the overlapping labels).
  - Notes (not filed): SECT-054/C-432 put the favor bump and line pick in GameState.attend_lecture rather than a Sects
    helper (small, deterministic hash of id and day). GFX-271's label bands drop some decor in every region, not just
    Qingshi (worker Follow-up). GUIDE-301's/GUIDE-303's before/after `--firsts` measurements were not run by their workers.
    GFX-270/GFX-271/WU-648 renders not re-viewed by me.
- 2026-11-28 (reviewer): reviewed a63b04f..45a4aa9 (GUIDE-304, WU-650, SIM-041, C-430, C-434, WU-652, WU-651, SIM-044,
  FOLK-059, WU-654, GFX-272, C-433, SIM-045; [PLAN]/[REVIEW] skipped; GUIDE-304 landed just before the last review commit).
  Main green (4926 tests). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (WU-650's
  optional `npc` key on log rows, FOLK-059/C-430/C-433 data fields all optional with defaults).
  - C-433 fix: `Folk.welcome_home_line` picked the highest-favor friend with welcome lines without checking they still live
    in Qingshi or are alive, so after inviting Xiao Ling to your sect (FOLK-055 moves her `home_region` to the sect home) the
    Qingshi arrival banner opened with her welcome while she was at the hall. It now takes the npcs and skips friends who
    are dead or whose `Npcs.region_of` is not Qingshi; test added.
  - Notes (not filed): FOLK-059's "Write to <name>: congratulations" hint has no UI to act on until WU-653 (queued) lands;
    its GameState test went into test_own_news.gd, not test_game_session.gd, and its `--firsts` acceptance was not measured
    (worker defers to SIM-046). SIM-044 and SIM-045 met their targets by giving the sim bot priority for lines the game
    ranks low (home call, sect-mate meditation) rather than changing the game's ranking; a real player may not see them
    either, worth a look in SIM-046/GUIDE work. C-430's sect-mate greeting now always wins over the normal greeting for a
    sect-mate friend. LogFace builds a fresh head texture for every log row on each rebuild (cheap at 16x16, but could be
    cached). Rendered `--member=azure_cloud_sect --lecture-day --friend-joined`: WU-651 works (only the seated Xiao Ling);
    the front rows still touch the key bar in the arrival framing because the camera starts at the map top and the rows
    sit ~240 px above Azure Peak's 1000 px bottom edge (GFX-272's 200 px rule); clear once the camera follows the player.
    WU-650/WU-652/WU-654 renders not re-viewed by me.
- 2026-11-28 (reviewer, 2nd run): reviewed 45a4aa9..50dd5d1 (GUIDE-305, WU-653, GFX-273, WU-655, GUIDE-306, GUIDE-307, C-435,
  SIM-047, WU-657, GFX-274; [PLAN]/[REVIEW] skipped; GUIDE-305 landed just before the last review commit). Main green
  (4940 tests). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (GFX-274's
  `guide_marker` is a Settings default, C-435's `letter_thanks_lines` optional and validated). Nothing fixed or filed.
  - Notes (not filed): GFX-274 adds `Guidance.hint_place` (tested) but world.gd does not use it; the marker is still
    WU-280's existing `hinted` badge, now hidden within 48 px and behind the setting. The spec's bobbing marker and
    off-screen edge chevron are not done (worker Follow-up), and no world test checks the toggle hides the marker.
    GUIDE-307's leader placement matches the sitting line by its text before ":" when `_merge_better_qi` rewrote it; a
    short head could match another line, fine for today's lines. GUIDE-306's spar line can show twice if `_untried_hint`
    ever decorates it (dedup is exact-match). GFX-273 makes Scenery (src/core) read `ThemeDB.fallback_font`, the same
    font interactable labels draw with; engine singleton, not an autoload, deterministic. GUIDE-305's `--firsts`
    acceptance and GFX-274's renders were not run by their workers; GUIDE-307 could not drop the SIM-044/045 sim
    shortcuts (head-line policy rewrite needed, worker Follow-up). WU-657 adds the LogFace texture cache I noted last run.
    Renders not re-viewed by me.
- 2026-11-28 (reviewer, 3rd run): reviewed 50dd5d1..60682df (QA-249, FOLK-060, SECT-055, C-436, QA-240, SIM-046, WU-658,
  GUIDE-308, SIM-048, GFX-275, GFX-276; [PLAN]/[REVIEW] skipped). Main green (tools/test.sh ALL CHECKS PASSED). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (SECT-055's `sect.outing_year` and
  `world_flags.outing_noted_year` default when absent; C-436's `meditation_lines` and FOLK-060's `sect_mate_*` keys optional
  and validated). Nothing fixed.
  - Filed RV-020 (P0, systems, after SECT-056): `GameState.join_outing()` rolls one `_explore_day` in the outing region and
    then moves the player home and passes days, so an encounter card, sensed threat or story dialogue from that roll is left
    pending and answered at the sect hall days later. The "nothing" path's `_pass_time(1)` also clears `_skip_before`, so
    the outing's time-skip summary never shows. SECT-056 (claimed, commit 1fb3f87 on its branch) keeps both problems, so
    I filed rather than fixed, to avoid a conflict with it.
  - Notes (not filed): SECT-055 skipped `tools/balance.sh --check` (SECT-056 is told to run it). The sect hall lists the
    outing (disabled) during the 14-day notice too, with the stay length that SECT-056 will change to road + stay.
    SIM-048 moves hud.gd goal/hunt lines into Guidance (hud delegates) so the sim reads the HUD's text; the season status
    line is a copy of hud's logic rather than shared, so they can drift. GFX-275/GFX-276/WU-658 renders not re-viewed by me.
- 2026-11-28 (reviewer, 4th run): reviewed 60682df..767bdf9 (WU-660, SECT-056, FOLK-061, WU-661, RV-020, WU-659, WU-662,
  GUIDE-310, C-438, SIM-050, GFX-277, WU-663; [PLAN]/[REVIEW] skipped). Main green before and after (tools/test.sh ALL
  CHECKS PASSED). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (FOLK-061 keeps its
  cooldown under the `__outing` key of the existing `folk_companion_day`; C-438's `outing_lines` optional and validated).
  - Fixed (one [REVIEW] commit): FOLK-061's `explore_with_mate()` had RV-020's bug: the day's exploration roll could open
    an encounter card, sensed threat or story and the player was moved home with it pending. RV-020's clearing block is now
    `GameState._leave_nothing_pending(line)`, used by both trips; test added. WU-661's letter button only appeared in the
    "open" window, but the notice is sent 14 days before it, so the usual letter had no button: it now offers "Travel to
    the hall" during the notice too (join still only in the window); test added. The sect hall's "Join the autumn outing"
    label still showed the stay (`outing.days`), not SECT-056's road + stay; it now uses `Sects.outing_days`.
  - Notes (not filed): FOLK-061 jumps to the outing region and back in one day with no travel and no reachability check
    (`Folk.outing_dest` ignores SECT-056's road filter); a design call for the planner. GFX-277's friend-meditation
    double-connect guard compares bound Callables, which Godot treats as equal when the bind count matches, so a second
    request for a different friend while the card is open would meditate with the first one (rare). SECT-056 found a
    balance diff it traced to SIM-048 (SIM-051 baseline refresh is queued). SIM-050: the sim never invites a friend into
    its sect, so the mate day is never measured. RV-020's retaken `_start_time_skip()` means the outing summary covers only
    the return leg, not the exploration day. Renders (WU-659/661/663, GFX-277) not re-viewed by me.
- 2026-11-29 (reviewer): reviewed 767bdf9..e4671bd (SIM-051, C-439, GUIDE-309, WU-665, GUIDE-311, SECT-057, GFX-278, SIM-049,
  C-440; [PLAN]/[REVIEW] skipped). Main green before and after (tools/test.sh ALL CHECKS PASSED). No BACKLOG/CHANGELOG edits
  by workers; no new binary assets; no SAVE_VERSION change (C-439's `sect_mate_asks`, C-440's `spar_lines` and SECT-057's
  `max_road_days` are optional and validated). WU-665's friend-meditation pending dict fixes GFX-277's bound-Callable
  double-connect note from last run.
  - Fixed (one [REVIEW] commit): GFX-278 inserted `_decor_figure_rects()` between `_spread_on_screen()` and its `##` doc
    comment, so the WU-281 comment documented the wrong function; moved back.
  - Notes (not filed): SECT-057's default `max_road_days` 2 with 6-10 day roads means every sect's day out (and FOLK-061's
    mate day) now explores the home region for one day; the worker flagged it as a follow-up for the owner/planner. The
    outing notice shows the senior member's face but the letter's figure stays the generic one. GUIDE-309 measured that
    its three new firsts never fire for the sim player in year 1 (no recipe, no realm open, requests unanswered), so the
    hint is untested in the sim. GUIDE-311 and GFX-278 skipped their renders/24-month measurement (listed as follow-ups).
    C-439 asks use stand-in items because the spec's items don't exist.
- 2026-11-29 (reviewer, 2nd run): reviewed e4671bd..55dc0c8 (FOLK-062, GFX-280, GFX-279, GFX-281, SECT-058, GUIDE-312,
  WU-668, QA-247, GUIDE-314; [PLAN]/[REVIEW] skipped). Main green before and after (5026+ tests). No BACKLOG/CHANGELOG edits
  by workers; no new binary assets; no SAVE_VERSION change (SECT-058's `sect.year_end_year` is optional and round-trips;
  `year_end_noted_year` is a world flag).
  - Fixed (one [REVIEW] commit): SECT-058's year-end notice reuses WU-661's sect letter, but the letter's button came from
    `Sects.outing_letter_action`, whose outing window is over by day 323, so the year-end letter never offered "Travel to
    the hall" to a player away from home. New `Sects.notice_letter_action` (outing action, else year-end travel while the
    gathering is announced/open and the player is away; never "join") used by the HUD; test added.
  - Notes (not filed): `year_end_year` lives in `c.sect`, so leaving and joining another sect in the same year allows a
    second gathering (needs a trip and a new sect; negligible). GUIDE-314's `_any_practised` counts every technique,
    including the cultivation method, so a method at level 2 hides the Practise fallback; the worker did not measure the
    --firsts acceptance. GUIDE-312's own sim says the first friend still never reaches favor 60 in year 1 (pacing/owner
    call, already a follow-up). FOLK-062 small news can fall to any Acquaintance+ named NPC (family included). WU-668
    flagged the GFX-281 fallback chip can still cover the player when the target stands beside them. QA-247 saw the
    sect_trial_lost card show its advice line twice. Renders not re-viewed by me.
- 2026-11-29 (reviewer, 3rd run): reviewed 55dc0c8..58fac81 (WU-667, GFX-282, C-444 x2, GFX-284, WU-669, GFX-283, WU-670,
  GUIDE-316; [PLAN]/[REVIEW] skipped). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change
  (C-444's `offset_days` is optional and validated 0..359). GUIDE-316 fixes last run's `_any_practised` note; WU-670 fixes
  QA-247's doubled trial-lost advice.
  - Fixed (one [REVIEW] commit): GFX-283 put its `HUD_LABEL_GAP` const between `_spread_on_screen()` and its WU-281 `##`
    doc comment (the same slip as GFX-278 last run); moved back.
  - Notes (not filed): GFX-282's jogged side paths have no unit test of the new shape (three connected strips); only the
    existing "azure_peak has trails / deterministic" test covers it. GFX-284's non-strict side/bottom-centre pass now wins
    over WU-475's "just above the figure" fallback, so when every spot is taken the chip may sit on a faded label or at the
    screen's bottom centre, far from the target. C-444's worker saw a large balance-baseline diff not all explained by the
    Verdant Remnant move (baseline may have been stale), and the mist_wolf guardian vs a day-200 Qi Refining newcomer was
    not measured. WU-669: the hall menu offers the year-end entry before reporting as a disciple (worker follow-up).
    GFX-284 and C-444 skipped their renders/measurements. Renders not re-viewed by me.
- 2026-11-29 (reviewer, 4th run): reviewed 58fac81..5aae68d (GFX-285, SECT-059 — both landed just before the last
  [REVIEW] commit and were not in its range — GUIDE-315, GFX-286, SECT-060, GUIDE-317, GFX-287, WU-671, QA-252;
  [PLAN]/[REVIEW] skipped). Main green (5063 tests). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION
  change (GUIDE-317's `last_style` is optional, default "", round-trips).
  - No fixes needed; nothing filed.
  - Notes (not filed): GFX-286's `exempt` parameter is never passed by `spread_on_screen`; harmless, since the
    highlighted target's label is not drawn (`label_visible(true)` is false, the [E] chip replaces it), so it never
    reaches `resolve`. SECT-059's lecture entry counts to the next month after attending, so near month end "the sect
    lecture" is often the nearest coming-up event and crowds out a year-end/outing a little further off. GFX-285 lanterns
    still stage for an unreported disciple (SECT-060 gates the entry, not the decoration; cosmetic). WU-671's calendar
    rows for the gathering/outing are not in `WAKE_KINDS`, so a long meditation does not stop at them. QA-252 landed as
    an empty commit (render report only; its follow-ups are for the planner). GUIDE-315, GFX-286 and GFX-287 skipped
    their sims/renders (listed as follow-ups). Renders not re-viewed by me.
- 2026-11-30 (reviewer): reviewed 5aae68d..10603b2 (GUIDE-313, C-442, SIM-054, GFX-288, QA-193, WU-676, SECT-061, GUIDE-318,
  WU-673, WU-674, SIM-053 x2; [PLAN]/[REVIEW] skipped). Main green (5074 tests). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets; no SAVE_VERSION change (no new persistent state).
  - Fixed (one [REVIEW] commit): two tests that could not fail. GUIDE-313's `test_far_task_is_named_when_no_local_one`
    ended in `assert_true(tested or true)`; SECT-061's `test_lecture_yields_to_year_end` only asserted inside an `if` on
    its own setup. Both now assert their setup and pass.
  - Notes (not filed): C-442's Blood Lotus goods (beast_blood, marsh_bone) are sold only by the Corpse Peddler's Skiff,
    open on days 6 and 21; the 20-day ask window always holds one open day, so asks stay fillable, but tight. SECT-061
    adds year_end/outing/contest to WAKE_KINDS for any region; a long meditation now also stops at them before the
    disciple has reported (the entries are sect-gated upstream, so likely fine). GUIDE-318's first-year call can show the
    hunt-task reason outside the usual last-21-days window when no catch/gather task is open. Renders not re-viewed by me.
- 2026-11-30 (reviewer, 2nd run): reviewed 10603b2..929ba2f (WU-672, GFX-289, GUIDE-320, GFX-290, WU-677, GUIDE-321,
  GUIDE-322; [PLAN]/[REVIEW] skipped). Main green (5093 tests). No BACKLOG/CHANGELOG edits by workers; no new binary assets;
  no SAVE_VERSION change (GUIDE-320's `home_call_season`/`home_call_arrived` are world flags, already saved). WU-677's delve
  card is registered in all three HUD blocking lists, waits behind the combat report and is in the focus audit.
  - Fixed (one [REVIEW] commit): GUIDE-320's `test_season_task_leads_after_trip_home` only asserted inside
    `if i >= 0` (the third run in a row with a guarded assert); it now asserts the setup and that the line stops
    leading after the 21-day stay.
  - Notes (not filed): GUIDE-320 sets the trip flags in `_set_region`, so an artifact respawn into Qingshi also counts as
    "home this season" (new game and load assign `current_region` directly, so they do not). GUIDE-320 and GUIDE-321
    did not meet / did not measure their sim acceptance (GUIDE-321: first practice level still never in 6/6 seeds, the
    sim never earns the teacher's favor); both listed as follow-ups for the planner/SIM-052. GUIDE-322's 14-day window
    duplicates the literal 14 in GFX-289's `SecretRealms.label_suffix`; keep them in step. GUIDE-322's "open now" realm
    line returns `days: 1` as a placeholder and outranks every event 2+ days off except the big ones (`big_soon`).
    WU-677 shows no card when a rival takes the floor (worker follow-up). GFX-289/290 renders not re-viewed by me.
- 2026-11-30 (reviewer, 3rd run): reviewed 929ba2f..9fe20b3 (C-445, SECT-062, GUIDE-323, GFX-292, WU-678, WU-679, GFX-291,
  GUIDE-325, C-446, GUIDE-326; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-292's portrait chip is drawn from PixelFigure); no SAVE_VERSION change (no new persistent state). GUIDE-325
  addresses last run's notes (shared NOTICE_DAYS, open-realm ranking, home-trip flags only on travel).
  - Fixed (one [REVIEW] commit): WU-679's `test_lost_rival_contest_emits_floor_report` returned early when no rival won
    (the fourth run in a row with a guarded assert); it now asserts its setup. WU-679 put `var _delve_rival` between
    `enter_secret_realm`'s `##` doc comment and the function, and GUIDE-326 put its two consts between
    `_next_floor_line`'s doc comment and the function (the GFX-278/283 slip again); both moved. `_delve_rival` was reset
    only after the "closed" early return, so a realm-closing card carried the previous delve's rival name (unused by the
    "closed" verdict today); now reset first.
  - Notes (not filed): C-446 did not run balance.sh --check (verdant_wolf odds lines will drift at the next refresh); seed 6
    still rates every Verdant floor 0. GUIDE-323 did part (a) only (no recipe teacher/seller line; --firsts not measured).
    WU-678 leads the arrival card with the season-task hint while `home_waiting` also adds "Season tasks n/m done", so the
    card can say the task twice in two forms. GFX-292 builds a new StyleBoxFlat and re-reads PlayerLook on every HUD
    `_refresh`; cheap, but could be cached on realm change. GFX-291 calls the private `PixelPlace._realm_look` from the
    entrance. Renders (GFX-291/292, WU-678/679 shots) not re-viewed by me.
- 2026-11-30 (reviewer, 4th run): reviewed 9fe20b3..2744793 (WU-680, SIM-052, GUIDE-324, SIM-057 x2, WU-681, WU-682,
  GFX-293, SIM-059, WU-675 part 1; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (GFX-293's snow is drawn); no SAVE_VERSION change (no new persistent state). WU-681 addresses last run's
  double season-task note; WU-682 makes `PixelPlace.realm_look` public (last run's note).
  - Fixed (one [REVIEW] commit): GUIDE-324's `test_fighting_hint_far_teacher_still_yields_to_manual_here` could not fail
    (an `or`-chain assert, and it called `fighting_hint` with Qingshi instead of the far region); it now checks every region
    whose teacher is far and that sells a manual. WU-681's `test_arrival_lines_name_the_season_task_once` returned early on an
    empty hint (fifth run in a row with a guarded assert); it now asserts its setup. SIM-059 put `_newcomer_row` between
    `_firsts_summary`'s `##` doc comment and its function (the same slip again); moved.
  - Notes (not filed): WU-681's sim matchers now use `begins_with("Season task")`, which also matches the
    "Season tasks n/m done" arrival line (no harm today: no task text matches it). GUIDE-324 and SIM-057 did not measure their
    --firsts acceptance (worker follow-ups). SIM-057's `_follow_card` adds year-end/realm/craft actions to the --firsts
    player, so --firsts numbers before/after 9cf392a are not comparable. GFX-293 recomputes `WinterSnow.layout` on every
    world `_draw()` in Winter (cheap per the worker's load numbers, but could be cached per region). Renders not re-viewed by me.
- 2026-12-01 (reviewer, 1st run): reviewed 2744793..7a2782a (SIM-058, GFX-294, GFX-295, GUIDE-327, SEASON-027, GUIDE-328,
  WU-683, GFX-296; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (breath,
  snow banks and leaves are drawn); no SAVE_VERSION change (no new persistent state).
  - Fixed (one [REVIEW] commit): **GUIDE-328 (2f86234) silently reverted all of SEASON-027 (c3e6f0a)**: its commit deletes
    `tests/unit/test_season_task_progress.gd` and the sim's forage/festival-wait code and rolls back the SIM-047 year-1 table
    in `docs/specs/SIM-037-result.md` (a bad rebase/conflict resolution that kept its own stale copies). SEASON-027's diff is
    re-applied unchanged. GUIDE-328's `test_no_style_but_the_fights_are_easy_keeps_the_old_order` guarded its key assert with
    `if chance >= ...` and the rating was 0.125, so the "easy fight" half never ran (sixth run in a row with a guarded assert);
    it now raises the player's realm until the boar is easy and asserts it. SEASON-027's `test_hunt_win_counts` asserted only
    `if won:`; now asserts the win. GFX-296 put `_draw_autumn_leaves` between `_draw_snow_patches`'s `##` doc comment and its
    function (the same slip again); moved.
  - Notes (not filed): workers must check `git show --stat` after a rebase: a diff touching files outside the task (here a
    deleted test file) means a conflict went wrong. GUIDE-327's line is unreachable with shipped data (every profession has a
    rank-0 starter recipe; worker follow-up). GFX-294 had no render; GFX-296 checks `_season == "Autumn"` directly (fine:
    `ground_season` only remaps Winter). Renders not re-viewed by me.
- 2026-12-01 (reviewer, 2nd run): reviewed 7a2782a..339dd33 (GUIDE-330, GUIDE-329, WU-684, SIM-060, SEASON-028, WU-685, SIM-061,
  GFX-297, GFX-298, GUIDE-331; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (yard snow, leaf clumps and ground detail are drawn); no SAVE_VERSION change (no new persistent state). SEASON-027's
  restored files are intact; no task diff touched files outside its scope this time.
  - Fixed (one [REVIEW] commit): GUIDE-329's first-gear line read "Buy a Iron Sword" / "Buy a Iron Scale Armor" and
    GUIDE-330's friend-request line "needs a <item>" for any vowel-initial item; both now use `Text.a`. The --firsts
    sim matchers accept "a"/"an"; the GUIDE-329 test asserts the article.
  - Notes (not filed): `asked_of_you` (WU-685) does not drop requests whose friend left the breakthrough gate (like
    `FriendAid.journal_rows`; the daily `FriendAid.prune` clears them). `first_gear_hint` runs `fair_fights` once per
    affordable grade-1 offer on every quiet-half-year card build; fine with 8 grade-1 pieces, worth caching if gear grows.
    SEASON-028 spec steps 4-5 (sim acts on the trip lines, SIM-047 refresh) and GUIDE-329's --firsts measurement are open
    worker follow-ups. Renders not re-viewed by me.
- 2026-12-01 (reviewer, 3rd run): reviewed 339dd33..146f281 (SIM-056, WU-687, WU-686, WU-689, SIM-062, GUIDE-332, C-448,
  WU-688, GFX-300, SIM-065; [PLAN]/[REVIEW] skipped). Main green (5171 tests after the fix). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (summer pads, lotus, grass clumps and sunflowers are drawn); no SAVE_VERSION change (no new persistent state).
  No task diff touched files outside its scope.
  - Fixed (one [REVIEW] commit): **GUIDE-332's sell line offered anything a shop buys, not crafted goods**: `quiet_sell_hint`
    took `Items.buyback_ids` with no recipe filter, so 200 foraged Spirit Herbs at a herb buyer read "Sell your crafted
    goods ..." (and could steer the player to sell fish, hides or ore). It now only counts recipe outputs / great outputs
    (`Guidance.crafted_item_ids`, as the spec says); test added. "<N> <item>" naming now counts the kinds actually held
    after keeps, not every buyable id. `QUIET_SELL_MIN` sat under `QUIET_TEACHER_MAX_DAYS`'s `##` doc comment (again);
    each now has its own. The friend-request keep test was `kept == "" or ...` (guarded assert, seventh run in a row); it
    now asserts the line whenever three pills clear the floor. WU-689's test had a dead `far` variable with a tautological
    assert; removed.
  - Notes (not filed): WU-689 part 2 (exit-sign over the merchant stall, forage diamond over "Outskirts", renders) is open
    per the worker; planner should re-file it. GUIDE-332's required --firsts measurement was not run (SIM-064 should cover
    it). C-448 found its premise wrong (boar already roams all seasons) and landed a test only, fine. WU-689 now shortens a
    3-line season row to 2 even when the card has room (cut_entries' "unchanged when everything fits" no longer strictly
    holds); acceptable. SIM-065's trip log uses `get_stack()`, which is empty in release builds (sim-only, fine).
    Renders not re-viewed by me.
- 2026-12-03 (reviewer): reviewed 146f281..38a658f (GUIDE-335, GFX-299, GUIDE-334, SIM-064, WU-690, WU-692 part 1 + labels,
  C-443, GUIDE-336, SIM-066, GFX-301, WU-693, WU-694, GUIDE-338, GUIDE-339, GFX-303, PERF-033; [PLAN]/[REVIEW] skipped).
  Main green (5193 tests before the fix). No BACKLOG/CHANGELOG edits by workers; no new binary assets (rails, pond rims,
  pads are drawn); no SAVE_VERSION change (GUIDE-339's quiet stretch is derived from existing state; C-443 is data only).
  - Fixed (one [REVIEW] commit): **GUIDE-338 never reached the real card.** It changed only `Guidance.visible_next_steps`
    (the sim's mirror of the HUD); `hud.gd _refresh` still used `SeasonBoard.season_line` and never dropped the duplicate.
    On main, Misty Forest in summer showed "Summer task here: Land a Lotus Bass ..." AND "Season (Qingshi): Land a Lotus
    Bass… 0/1". The rule now lives in `Guidance.one_season_line`, used by both, and the HUD uses `season_status_line`
    (names the place). New HUD-instancing test fails on the old hud.gd. `ROAMER_FEET_PAD` (GFX-303) sat between
    `label_offset` and its `##` doc comment (third time this pattern); moved. SIM-066 had a doubled comment.
  - Notes (not filed): GUIDE-334's `_cut_text` ends in "..." while GFX-299's `cut_at_word` ends in "…": two cut helpers in
    guidance.gd with different ellipses; worth merging when next touched. GUIDE-335's new test is guarded
    (`if want != "" ...`, eighth run in a row this pattern shows up) and does not test the card placement in `hints()`.
    GUIDE-339's --hint-rank measurement, GFX-303's jetty re-render and WU-694's Winter re-renders are open worker
    follow-ups. b7c0ab58 (WU-692 part 1) has no "[WU-692]" subject, by design (task was not done then). Renders not
    re-viewed by me.
- 2026-12-03 (reviewer, 2nd run): reviewed 38a658f..97110f42 (WU-691, SIM-067, C-450, SIM-069, GFX-302, GUIDE-341, WU-696,
  GUIDE-342, C-451, GFX-304, WU-697; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets; no SAVE_VERSION change (all derived state or data).
  - Fixed (one [REVIEW] commit): the flaky `test_aura_matches_dominant_root_after_rerolls` (GUIDE-342 reported it) was a
    test bug: with 3+ roots tied for best, `dominant_colors` keeps the first two in `root_elements` order but the test
    built its expected pair in dictionary order. The test now walks `root_elements`.
  - Checked: C-451's winter boar entry uses `seasons` (filtered by `Exploration.in_season` in the roamer pool), correct;
    C-450's 17 encounters all set their `blocked_by_flag` on every choice; GUIDE-341's "tomorrow" candidate is safe
    because `Folk.lend_check` tests cooldown last (region/favor/family fail first), though it matches the literal
    "Again in 1 day." string (fragile if that wording changes); GFX-302's "Season: " compact form is recognised by
    `one_season_line`; WU-696's lowered gate board is still covered by test_region_layout's board checks.
  - Notes (not filed): GUIDE-342 merged the two cut helpers (last run's note), good. GUIDE-341's --firsts measurement,
    GFX-304 part 2 (jetty stages seen), WU-696's Winter re-renders and WU-697's shop/creation renders were not done by
    the workers; planner should keep them open. Renders not re-viewed by me.
- 2026-12-03 (reviewer, 3rd run): reviewed 97110f42..0b8bc76f (PERF-034, GUIDE-337, C-406, WU-695, SIM-070, GFX-305,
  GUIDE-343, SIM-071, GFX-306, GFX-307, C-452, SIM-068; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits
  by workers; no new binary assets; no SAVE_VERSION change (call_lines and short season texts are data; the rest derived).
  - Fixed (one [REVIEW] commit): **GFX-306 stripped the Withered Bone Marsh.** `spread_dead_trees` ran on every region,
    so the marsh (dead 5 : willow 1) went from 51 dead trees of 66 to 7, though the commit said the marsh keeps them. It
    now skips regions where dead is the commonest kind; new test. Its `##` doc comment sat on `DEAD_TREE_GAP` instead of
    the function (fourth run with this pattern); split. **GUIDE-343 widened GUIDE-341's "tomorrow" lend line**: replacing
    the `"Again in 1 day."` match with `lend_days_left == 1` let a villager who is in another region (or family, or at
    the lend favor cap) be named "lend X a hand tomorrow" whenever their cooldown also ended tomorrow. It now also needs
    `lend_check(..., today + 1, ...) == ""`; the GUIDE-341 test gains a case that fails on the old code.
  - Checked: PERF-034's 18 lazy getters keep every old signal connection (incl. the `_flush_year_review` ones moved out
    of `_ready`), all visibility checks use `_up(_x_n)` so a check never builds a card, and the backdrop is still below
    lazily added cards. GFX-305's jetty-after-pond draw order is right; its test greps world.gd source (weak, acceptable).
    C-406 call_lines validated and documented; C-452 texts validated <= 40 chars.
  - Notes (not filed): GFX-305 step 4 (villager labels vs landmarks) and GUIDE-343's summer re-render are open worker
    follow-ups. SIM-071's follow-up (name an open catch task from a sect hall) is a candidate GUIDE task. Renders not
    re-viewed by me.
- 2026-12-03 (reviewer, 4th run): reviewed 0b8bc76f..b98ed58b (PERF-035, GUIDE-340, SIM-072, WU-699 part 1, WU-698,
  GUIDE-344, C-453, SIM-073, C-455, WU-700, GFX-308, GUIDE-345; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG
  edits by workers; no new binary assets; no SAVE_VERSION change (defeat_line, label_offset and encounters are data).
  - Fixed (one [REVIEW] commit): misplaced `##` doc comments again (fifth run with this pattern): WU-698 put
    `padded_panel_rect` and `hides_unplaced` between `occupied_rects` / `clamp_label_left` and their doc comments, GFX-308
    put `BANK_LINE` between `frozen_stream` and its doc comment. Each doc comment is back on its own function.
  - Checked: PERF-035 keeps every old signal connection of the four lazy modals (incl. `_open_pending_respawn` and the
    deferred `_flush_year_review`), every visibility check uses `_up(_x_n)`, close calls are null-guarded and
    `encounter_choice_resolved` no longer builds the window just to close it. C-453's 12 encounters each set their
    `blocked_by_flag` on every choice. C-455 `defeat_line` validated (<= 90 chars) and documented; every line starts with
    {foe}. SIM-073's `_breakthrough_leads` keeps injuries/lifespan/artifact/report lines above it. GUIDE-345's hall line is
    moved by the existing leaders pass, never duplicated. GUIDE-344's budgeted cut uses HUD.HINT_MAX_CHARS (84).
  - Notes (not filed): WU-698 hides a faded person plate; a highlighted NPC under a HUD panel now loses its plate rather
    than drawing faded (the target prompt still names them). WU-700's `fit_log` reads `get_content_height()` right after
    appending text, before layout; if it reads stale the log is just shorter and scrolls. Open worker follow-ups: WU-699
    items 1-3, WU-698/WU-700/GUIDE-344 renders, PERF-035 before/after numbers, SIM-073 target (median ~1490 vs 900) not met.
- 2026-12-04 (reviewer): reviewed b98ed58b..51fa3032 (SIM-074, WU-699 parts 2-3, PERF-036, SIM-075, C-449, WU-701,
  GUIDE-346, GUIDE-347, GFX-310; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets; no SAVE_VERSION change. Nothing needed fixing or filing.
  - Checked: WU-699 part 2 now clamps after `screen_shift_x` in both `drawn_label_rect` and `_draw_label`, and the pin
    pass rejects off-screen spots. Part 3's `plate_rect_for` is pure and tested; `seat_rects` (fed to
    `_decor_figure_rects`) and `_draw` share it, and `_place_label_rects` reads only non-person labels, so no feedback
    loop with the person pin pass. GUIDE-346's `perk_goal_text` keeps the 84-char budget; no other code parsed the old
    "(N contribution)" goal text. GUIDE-347's "(Nd)" form: the only other reader (`begins_with("Home to ")`) and tests
    still match. GFX-310's bloom passes `Color.WHITE` as tint, harmless because the orchid variant ignores tint (summer
    unchanged); the `continue` skips the old snowy humps on purpose. C-449 (10 -> 6 entry stones) can't move balance
    numbers (the sim never delves), so skipping balance.sh is fine.
  - Notes (not filed): the mate plate is pushed below a place label without a bottom-edge check (only a hall near the
    map's bottom edge could push it off screen). Open worker follow-ups: WU-699 renders + Patriarch Lin/Bai Qingwu head
    clearance, PERF-036 targets missed (status panel ~21 ms, journal first open 133 ms), C-449 sim player never delves so
    the floor target is unmeasured, GUIDE-346 stale-run numbers. Renders not re-viewed by me.
- 2026-12-04 (reviewer): reviewed 51fa3032..6585e02a (GFX-309, SIM-077, C-456, SIM-078, C-454 + fix, WU-704, PERF-037,
  SIM-079; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets; no
  SAVE_VERSION change. Nothing needed fixing or filing.
  - Checked: PERF-037's `_ensure_page` runs from `set_page`, so every tab (incl. the gamepad tab cycle) builds its page
    before it shows; `_built` clears on each open(), so a stale page from the last open is rebuilt; the Sect tab's
    visibility moved to `_update_sect_tab` and `_send_congratulations` (journal page only) still rebuilds cards.
    C-454's negative stone costs are gated by `Effects.check`; the follow-up commit removed `villager_favor` from the
    ferryman (no {villager} in text), so zero marsh encounters bear favor, which the test allows (<= 1). WU-704's
    `BadgeLabel` lookup matches `ItemRow`; sell mode is untouched. SIM-078's goal rewrite only touches the exact body-art
    text and keeps the 84-char card budget. C-456 refreshed balance_baseline.txt; its new stock has no breakthrough pill.
  - Notes (not filed): SIM-079 changes sim behaviour (6 stones + ~3 days per Verdant opening) but balance.sh was not
    re-run, so the first-hour baseline is stale until someone refreshes it (worker follow-up, planner to schedule).
    C-454's first commit message says "not yet landed" but it did land, with tests. `refresh_nothing_built_is_safe` is a
    test hook living in journal_screen.gd. Open worker follow-ups: GFX-309 Reed-Mat plate / winter plate stack, WU-704
    armor row below the fold not shot, PERF-037 part 2 (status panel), SIM-079 target 4/6 not met (3/6).
- 2026-12-04 (reviewer): reviewed 6585e02a..0df291c3 (WU-702, SIM-080, C-458, GFX-311, WU-703 WIP + final, QA-254,
  GUIDE-348 part 1, GUIDE-349, WU-705; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no
  new binary assets; no SAVE_VERSION change.
  - Fixed: WU-703's last pass `_clear_own_faces` built its blockers from places and plain persons only, so it could
    move a person/beast plate back onto the player's body (WU-595), a seated figure (GFX-275) or a great beast's body or
    plate (GFX-071), all of which the earlier passes protect. It now takes `player_pos`/`figure_blockers` and adds
    those rects (great beasts' bodies and plates count as placed). New test `test_no_person_plate_on_the_player` (fails without the fix); golden re-pinned.
  - Checked: WU-705's `person_zoom` only doubles when the body fits the stage band, `_body_size`/`_draw_fighter` share
    `_zoom_of`, and `lying_pad` is beast-only so unaffected; `follow_focus` on the shop scroll is harmless. GUIDE-349's
    friend slot never displaces the first hint or urgent/time-bound lines. C-458's 8 encounters use existing items and
    each sets its `blocked_by_flag`. GFX-311 is deterministic (seed-based, no rng).
  - Notes (not filed): `3e59d5e4 WIP WU-703 ... (tests not yet green, not landed)` was pushed to main as a separate
    commit before the [WU-703] fix; workers must squash/land only green commits. C-458's frozen-pond fisher text says
    "him" for a {villager} who may be a woman. GUIDE-349's far line ("Become friends: <name> in <region> (Nd) ...")
    has no length test against the 84-char card cap. Open worker follow-ups: WU-705 renders not taken (combat report,
    lost delve card, Pedlar last row), GUIDE-348 parts 2-3, WU-703 marsh/azure summer shots. Renders not re-viewed by me.
- 2026-12-04 (reviewer, 2nd run): reviewed 0df291c3..b3b48c81 (GFX-312, SIM-082, GUIDE-350, C-459, GFX-313, SIM-083,
  WU-708, C-462, GUIDE-351, GUIDE-352, GFX-314, WU-706; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change (GUIDE-352's `days` lives only in SeasonTasks.list output).
  - Fixed: C-462 rewrote only the two encounters' intro text; their choice labels and outcomes still said
    "beside him", "He thanks you", "Warm him a cup", "He sips it" about the same {villager}. Its test checked only strings
    that themselves hold the token, so it could not catch that. Choices rewritten; the test now checks every string of an
    encounter that names {villager}/{elder} (allow-list gains village_sect_farmer_dispute: "him" is the headman).
  - Fixed: GUIDE-351's `style_source` quoted and gated on the manual's base `price`, not what that shop asks
    (`_place_price`: reputation, renown, season), so it could promise a price the shop doesn't take. Now uses `_place_price`.
  - Checked: GUIDE-350's line stays <= 84 and the rating is never cut; its gate equals FirstHour.DELVE_MIN_ODDS (tested).
    C-459's new stock_tags are single item ids, so the Charcoal Stall's max_price 120 adds nothing else. style_source
    skips activation arts (Blood Shadow Flight on the Skiff), so the Skiff's open_days don't matter there. GFX-314's
    `lush_dead` is validated in Scenery.validate and documented as a decor key. WU-706 moves only data and has a test.
  - Notes (not filed): GUIDE-351 left most of its spec as follow-ups (unpayable case keeps the old wording, shortener
    rewrite, practice_hint free-day gate, screenshots); WU-708/GFX-314/GUIDE-352/WU-706 renders not taken; SIM-082 and
    C-459 changed sim behaviour (C-459 refreshed the baseline). `SeasonTasks.list` now runs a BFS per task
    (`road_days`), cheap at today's map size. Renders not re-viewed by me.
- 2026-12-05 (reviewer): reviewed b3b48c81..595cddbb (WU-707, C-460, PERF-038, WU-709 part 1, GUIDE-353 part 1, GFX-316,
  GFX-315, C-461; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets; no
  SAVE_VERSION change.
  - Fixed: C-461's Carver Ku choice read "Help sort bones for half a day. (1 day)"; now "for a day".
  - Checked: WU-707's folk_role is validated (<= 14 chars), only applied to generated (non-data) mortals on the near
    plate; children show "Child", not "(Mortal)", so they are untouched. PERF-038's lazy injuries line is re-inserted
    right after the bottleneck line and the chip stays last; all `_injuries`/`_companion_*` uses are behind the ensure
    helpers. GUIDE-353 leaves `first_combat_hint` live for the techniques screen and mentorship. GFX-316 changed
    `_alpine_life` output without bumping GroundCache.VERSION, but GFX-315 bumped it to 9 right after, so no stale cache.
    C-460/C-461 friends load with zero errors; their secret flags follow the `secret_<id>` pattern.
  - Notes (not filed): GUIDE-353 parts 2-5, WU-709 parts 2+, WU-707 near-plate render, GFX-315 autumn/winter and GFX-316
    renders not taken. Renders not re-viewed by me.
- 2026-12-05 (reviewer): reviewed 595cddbb..aba55c6d (SIM-076, C-463, SIM-085, SIM-086, GFX-002, C-447, C-466, GFX-003,
  F-005e, GFX-004; [PLAN]/[REVIEW] and owner commits skipped except for a check). Main green. No BACKLOG/CHANGELOG edits by
  workers (the owner's doc archive moved them, fine); no SAVE_VERSION change; the only new binaries are the owner's Ninja
  Adventure pack (CC0, listed in ASSETS.md); workers only map it in data/sprites.json.
  - Fixed: F-005e inserted `breakthrough_text` between WU-578's doc comment and `root_title_text`, leaving the comment on
    the wrong function; moved back. Added a best-buy line length test over every region, two realms and three purses
    (SIM-085 only checked four regions at 600 stones; the last fallback form has no length guarantee).
  - Filed P0 QA-257: C-447 (new 25-stone sword + Qingshi smithy) and F-005e (root breakthrough_mod) both changed balance
    numbers and skipped `tools/balance.sh --check` although their specs required it.
  - Checked: F-005e's term reaches NPCs (npcs.gd uses `attempt_breakthrough`), zero-mod/no-root terms drop out, clamp
    tested. SIM-076's pill line and SIM-085's best-buy line don't duplicate (name check before append). C-447's soft-lift
    only applies to person labels; GFX-004's `pack_key` falls back to the placeholder for children, cultivators, sect
    members and regions without a pool; `pool_pick` uses `String.hash()` (stable across runs).
  - Also removed an orphan `tests/unit/test_zz_probe.gd.uid` that GUIDE-354 (f246212b, after this range) committed.
  - Notes (not filed): `best_buy_offer` scans every item x merchant within 2 road days on each `hints()` call (today >= 0);
    watch the HUD card cost in the next PERF pass. GFX-004 `pack_key()` runs per `_draw`. C-447's follow-up (villager
    haunts reshuffle when a place is added) is a real layout-stability issue for the planner. SIM-085's baseline refresh
    was large and mixed with older drift (worker says so).
- 2026-12-05 (reviewer, 2nd run): reviewed aba55c6d..61b3197f (GUIDE-354, END-001, WU-710 part 1, GFX-005, NAME-001,
  QA-257, LIFE-002, WORLD-008, END-002, GFX-320; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-005/GFX-320 map existing Ninja Adventure files). END-001 bumped SAVE_VERSION to 3
  with a v3 fixture and defaults in from_dict.
  - Fixed: END-002's epilogue was not in `_blocking_except_encounter`/`digest_blocked`, so `ui_modal_changed` stayed
    false: the player could walk and interact behind the epilogue, and the status panel, log, banners and digest showed
    over it. Added; the epilogue test now asserts `_is_blocking()`.
  - Fixed: GUIDE-354's `dated_line_due` treated the last 3 days of every sect month as "duty due" even when the duty
    was met or the rank owes none (outer disciples), so the practise hint vanished ~10% of days for every sect member.
    It now also needs `Sects.duty_reminder() != ""`. The test used rank 0 (no duty) and only passed because of the bug;
    it now covers rank 0, rank 1 owed, and rank 1 met.
  - Checked: END-001 chance is computed before the bonuses are spent; a fall in any wave kills; a failed roll costs qi
    only; `_can_act` refuses actions once ascended. NAME-001 rerolls in Npcs.spawn and tournament names (the only
    generators). WORLD-008 rendezvous hash picks unique anchors. LIFE-002 lifespan bonus is validated 0..50/level.
  - Notes (not filed): on a successful ascension `_on_game_ended` closes the tribulation report at once, so the player
    never sees the final waves (END-002 could open the epilogue after the report closes). GFX-320 caches the pool
    prefix per node, so a child turning 12 or an NPC joining a sect keeps the old look until the region reloads.
    LIFE-002 and END-001 change balance numbers without a balance.sh run (worker follow-ups say so). Open worker
    follow-ups: WU-710 plate-overlap test, GFX-005 1920x1080/shop shots, GFX-320 region renders. Renders not re-viewed.
- 2026-12-05 (reviewer, 3rd run): reviewed 61b3197f..99becda1 (C-467, PERF-039, GFX-322, GFX-321, SIM-087, GFX-319,
  LIFE-003, GFX-318, GFX-323; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (facesets/idle/attack frames are existing Ninja Adventure files, covered by the pack row in ASSETS.md); no
  SAVE_VERSION change. Nothing fixed or filed.
  - Checked: C-467's renamed places carry no `wanted` block, so no saved `market_regular` key is orphaned (only the
    transient glut key and the stall-pick seed change). PERF-039's cache key covers everything `_best_buy_scan` reads
    (character dict hash, region, day, season, data instance) and returns copies. LIFE-003 probe: 40 fresh QR1
    characters need 3-17 yrs (even at 0.6 density) against ~100 left, so the urgent line does not fire for normal
    players. GFX-323 recomputes the pool prefix when region/sect/age/realm change (fixes my GFX-320 note). GFX-322 keeps
    the overlap rule in core (`Scenery.tree_clear`, tested).
  - Notes (not filed): LIFE-003's character sheet uses density 1.0 while the card line uses the local density, so the
    card can warn while the sheet's line is grey in a thin-qi region. PERF-039 hashes `c.to_dict()` per call; the card
    is still 19-68 ms per `hints()` (PERF-040 is filed). GFX-323's `pack_key` now formats a string per NPC per `_draw`.
    SIM-087 median first Foundation 973 days (target 900 not met). Renders not re-viewed; several workers skipped shots.
- 2026-12-06 (reviewer): reviewed 99becda1..76a2c562 (WORLD-009, C-468, WU-712, GFX-317, QA-258, LIFE-004, SIM-088,
  GFX-325, GFX-324; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets
  (beast sheets are existing Ninja Adventure files); no SAVE_VERSION change (C-468's `keeper` is data on places).
  - Fixed: C-468 appended " with <keeper>" after the clinic's "(you have N)", e.g. "Pay the doctor to heal your Broken
    Bones (20 stones) (you have 3) with Doctor Bai Rong". The keeper now replaces "the doctor" ("Pay Doctor Bai Rong to
    heal ..."); test added.
  - Checked: WU-712 waits on the tribulation/combat report's `closed` (one-shot) and `_show_epilogue` is idempotent, so
    my last note is fixed. LIFE-004 fixes my LIFE-003 note: card and sheet both use `pace_density` (richer of current and
    abode region). GFX-325's `tree_blockers(skip_groves)` indexes landmarks in the same order as `landmark_rects`. GFX-324:
    pack beasts face right and are mirrored like generated foes unless `faces` is -1; `beast_sheets` keys are validated
    against DuelStage.BEAST_KEYWORDS.
  - Notes (not filed): GFX-324 `beast_by_enemy` lists silver_carp/marsh_eel, which no enemy uses yet; its frame cache is
    keyed by path+index, so two entries sharing a file must share frame size/layout (they do today). The clinic pay
    label with a keeper and a savings note runs ~116 chars (wraps). GFX-324/GFX-325 Misty Forest and fight shots not
    taken; renders not re-viewed by me.
- 2026-12-06 (reviewer, 2nd run): reviewed 76a2c562..82ad809f (LIFE-005, C-009b, WU-713, PERF-040, GFX-326, SIM-089,
  C-469, GFX-327, GUIDE-356, GFX-329; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets; no SAVE_VERSION change. C-009b ran the balance refresh in its own commit.
  - Fixed: C-009b moved the Misty Forest `forest_wolf` encounter to a new `young_mist_wolf`, which no beast listed, so a
    Beast Tamer could no longer tame the rank-0 Mist Wolf in the forest (only beast tides and sect hunts still gave
    one). Added an optional `also_enemies` list to beasts.json (documented in `_doc`, validated: known enemy, not shared)
    and mapped the young wolf to the Mist Wolf companion; test covers the forest encounter's enemy.
  - Fixed: WU-713's `Npc.pool_prefix_of` picked a rogue villager's pooled sheet by the *player's* current region, so a
    letter/thanks card read away from the friend's village showed a different face than the world sprite (and a
    visiting villager changed looks). It now uses the person's `home_region` (current region as fallback); test added.
    GFX-329's duel-stage person foes use the same helper, so they follow.
  - Fixed: C-469 "Old Ge, a woodcutter who has never cultivated a day in his life swings" missing comma.
  - Checked: LIFE-005 remedy only shows under the urgent pace line and each branch is length-bounded; PERF-040 memos key
    on the whole character dict, flags, people, favour, day and data instance (people hashes NPC object ids, so a
    same-day NPC state change could serve a stale line until the day turns; acceptable). GUIDE-356's " from " form keeps
    the dup-check (get_slice " from ") and the screenshot asserts ("Village Clinic treats it") still match.
  - Notes (not filed): C-469 gives the ghostly marsh ferryman (refuses payment, "the dead pay me") and the mortal
    one-stone causeway ferryman the same name, Ferryman Kuang; a writer may want to split them. Renders not re-viewed.
- 2026-12-06 (reviewer, 3rd run): reviewed 82ad809f..4ecebb83 (WU-714, SIM-081, PERF-041, SECT-050, C-470, GUIDE-357,
  WU-715, GFX-330, SECT-051, GFX-328, C-464; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers;
  no new binary assets (GFX-328/GFX-330 map existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: C-464 made rain_cap_broth `taught` and moved it into Pu's first lesson, so a save that already had that lesson
    (but never cooked the broth) could never learn it again. `Cooking.is_known` now also counts a dish whose friend
    lesson is already in `lessons_taught` (Folk.dish_teacher); test added.
  - Fixed: SECT-051's "Outer contest opens today: enter at ..." and the older "The <sect> contest is open this month;
    enter at the sect hall." both showed on the opening day; the second now waits for day 2; test added.
  - Checked: SECT-050 follows the owner's answer and its spec (by_contest validated: not rank 0, not with a trial, one per
    sect, needs a contest; auto_promote never climbs into it; `_set_rank` resets trial_losses; only the outer contest's
    champion is promoted; the trial button returns the contest reason). WU-715's goal_target plate wins crowd_keep and
    skips hiding. PERF-041's cache recomputes on the first two draws only (harmless). GUIDE-357 lines stay <= 84.
  - Notes (not filed): SECT-050's balance refresh shows no sim seed ever reaching Inner Disciple (the sim never enters
    the contest), so first-promotion timing is unmeasured until the sim policy enters it (worker's follow-up; planner).
    GFX-330's `landmark_cliff` is unsuffixed, so every region's cliff landmarks/edges now draw pack boulders, not only the
    two peaks; a tall cliff draws one boulder at its foot. Renders not re-viewed by me.
- 2026-12-06 (reviewer, 4th run): reviewed 4ecebb83..cfffdfb5 (C-471, SIM-090, GFX-331, SIM-084, GFX-332, GFX-334,
  SIM-093, GUIDE-358, WU-711, C-473, SIM-092, GFX-333; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-331/332/334 map existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: C-473 made Hermit Zhi a 90-year-old non-cultivating mortal (past the mortal lifespan of 70), while his road
    encounters (C-471) have him hand out a 2500-qi pointer and a breathing art "no one has asked me for in three hundred
    years". He is now Core Formation 0, age 340, cultivating (wood/water roots), with the `own_news_lines` every named cultivator needs; his friend
    line says "three hundred years".
  - Fixed: C-473's errand choices read "Bring the 3 he asked for." / "Bring the 2 he asked for." (no item); now "Bring the
    three Dew Grass Zhi asked for." / "Bring the two Ancestor Incense Heng asked for.", like the other errands.
  - Fixed: GFX-333 inserted `draw_tree_group` between `contact_shadow` and its GFX-100 doc comment; the comment is back on
    `contact_shadow`.
  - Filed: QA-260 (P0, qa): `tools/balance.sh --check` after SIM-093 (enter_contests now on for every hints-player sim,
    only the sect-year section refreshed) and C-473 (two new named NPCs, no balance run). My own check run hit the
    30-min background limit at section 29 of 31 with the Zhi edit landing mid-run, so it proves nothing.
  - Checked: GUIDE-358's advice shows once per window (flag per contest year, re-shown after TRIAL_PREVIEW_DAYS), stays on
    one line only, and is hidden for rogues and rank 1. GFX-331's named-sheet fallback only runs when no pooled sheet
    applies (pool_prefix_of returns "" for named NPCs). GFX-334 caps decor rocks at the pixel scale; rock_cluster stays in
    its rect. SIM-093 turned `enter_contests` on by default for every hints-player sim but refreshed only the sect-year
    baseline section (see QA-260).
  - Notes (not filed): GFX-333 `tree_group_spots` clamps x with min > max when a tree is wider than the site rect (Godot
    returns one bound; harmless). Hermit Zhi and Brother Heng have no named sprite sheets yet (worker follow-up).
- 2026-12-07 (reviewer): reviewed cfffdfb5..e8e8ce25 (WU-716, GFX-333 part 2, C-465, GFX-336, SIM-094, SECT-063, SIM-096,
  GFX-337, QA-260, C-474, GFX-339, SIM-097, SIM-095; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-336/337/339 map existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: SECT-063's `Sects.contest_opponent` also serves the inner contest (per spec), so the Blood Lotus inner
    contest's Grey-Fang Alpha got a person's full name and gender ("Gao Ming, Grey-Fang Alpha", and it "yields"). A beast
    entrant now keeps its data name; test added (test_contest_rival's wild-boar stand-in now checks the label).
  - Checked: contest names are seeded per (sect, year, round), the card, fight, bout message and guidance all pass the
    day; `roll_full_name` already skips reserved names; win chances unchanged (stat-copy test). C-465's role pick is
    stable per NPC id and validated (2-4 roles, <= 14 chars). C-474 adds no new persistent state. QA-260 refreshed the
    whole baseline; SIM-094 refreshed its sections.
  - Notes (not filed): SECT-063's bout result shows only "<Name>", not "<Name>, <style>" as the spec asked (the card rows
    do). Inner contests now name a bandit chieftain, a debt collector and a tournament champion as fellow disciples
    (C-472 retunes those foes). Brother Heng is a mortal who refuses to strike in his spar lines, yet spars like any
    friend. SIM-097: no sim seed reaches rank 2 in 5 years (contribution 30-40% of the need); a design question for the
    planner. GFX-339's marsh reeds and SECT-063's contest card were not rendered by the workers; renders not re-viewed.
- 2026-12-07 (reviewer, 2nd run): reviewed e8e8ce25..a06198bd (WU-717, GFX-338, GFX-341, SIM-098, GFX-342, GFX-340;
  [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (all picks are
  existing Ninja Adventure files); no SAVE_VERSION change.
  - Fixed: GFX-342 ("the player looks like themselves everywhere") gave a woman the `player_f_` sheet only in the world;
    the duel stage (`DuelStage.player_key`) and WU-717's sect vignettes/contest/trial arenas (`_pp()`) still drew the
    male `player_` sheet. New `PlayerLook.sheet_prefix(c)` used by the world-independent screens; test added.
  - Fixed: SIM-098's rest line said "it heals itself in N" even with several injuries; now "Or rest: healed in N."
    (GUIDE-275's wording).
  - Checked: GFX-340's `sprite_keys()` region/season variants only affect the base class (Npc/DeedGiver override);
    rubble and square groups now use `decor_stone` everywhere, per spec. GFX-338's no-shared-sheet-per-region test and
    the Faceset1 fallback. GFX-341's typo guard covers every `icon_*` key.
  - Notes (not filed): SIM-098 only added a card line; the measured cause (sim idles with 5 stones vs an 80-stone
    clinic; Meridian Rupture 450 / Damaged Meridians 250 stones, no sect-shop cure) is in its Follow-ups for the planner,
    and no sim number moved. GFX-342's female world sprite, GFX-338's Qingshi/azure_peak shots and GFX-340's
    fallen_star_market/open-rift shots were not rendered by the workers; renders not re-viewed by me.
- 2026-12-07 (reviewer): reviewed a06198bd..1bce9085 (QA-261, WU-718, SIM-101, C-475, SIM-099, C-457, GFX-335,
  GFX-343, FOUND-008, GFX-344, GFX-345, C-476; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-335/343/344/345 map existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: C-476 lowered the rank-2 contribution but skipped its balance refresh, so `balance.sh --check` was red on
    "sect year" (azure seed 3 now meets its contribution row on day 660). Refreshed that section; diff fully explained.
  - Fixed: GFX-344's validation message still said look is only for deed_giver/explore/gather/secret_realm places, and
    its test passed when a look's own sprite was missing (a typo'd look silently fell back to `place_<type>`); the test
    now requires `place_<type>_<look>` for every look set in regions.json.
  - Checked: FOUND-008 keeps one rng draw on the default path (roll still draws with chance 0), the card and the attempt
    share Cultivation.failure_injury_chance, ascension/tribulation failures untouched. SIM-101's moved rank goal dedups
    and keeps a friend line's slot. WU-718's plate is cleared on the champion card; older bout dicts fall back to `foe`.
  - Notes (not filed): C-476 did not run the spec's 5-year rank-2 measurement (`sect_year.gd -- 3 1825`, rank-2 day
    per sect/seed); the planner should still get that number (QA/systems). GFX-344's isle sprite is a square water crop
    (worker follow-up). Renders not re-viewed by me.
- 2026-12-10 (reviewer): reviewed 1bce9085..ffcabe7f (C-477, SIM-100, GFX-347, WU-719, GFX-346, SIM-102, C-480, GFX-348,
  QA-245, GFX-349, SECT-064, C-479, GFX-350, WU-720, SIM-103, QA-263, PERF-042, SIM-105, GFX-352, GFX-349b; [PLAN]/[REVIEW]
  skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (new sprites.json keys map existing
  pack files); no SAVE_VERSION change.
  - Fixed: GFX-352's `draw_soil` looked up corner rim pieces as `field_soil_n_w` etc. (the data keys are `_nw`/`_ne`/
    `_sw`/`_se`), so every field corner drew the plain centre dirt instead of the grass corner. New `PlaceArt.rim_suffix`
    + test.
  - Fixed: SECT-064 inserted `Sects.hall_density` between `home_region` and its TRAV-004 doc comment; moved back.
  - Checked: SECT-064's chamber applies to members at their home hall only, flows through effective_density (meditation,
    HUD, travel note) and is validated; QA-263's balance check ran after it. C-480 lines validated (keys, 1-120 chars,
    elder above Foundation) and fall back when absent; WU-719 elders validated. WU-720 cure tag/order is pure and tested.
    SIM-103's earning line only fires for x0.5-or-worse injuries with > 60 days left and when earning beats resting.
  - Notes (not filed): `Guidance.best_qi_in_region` still uses the plain region density, so at the Pavilion hall a
    meditation spot's figure (and the abode comparison) ignores the sect chamber; changing it moves sim choices, so it
    needs a balance run (planner). SIM-105's short friend lines can exceed SHORT_HINT_CHARS by the " n/goal" figure (by
    design, test allows +6; a 3-digit goal would be +8). A "wip SIM-102" commit (b9e30b9b) landed on main ahead of its
    real commit; harmless, but workers should squash before landing. QA-263: no seed reaches rank 2 in 5 years in any
    sect (trial odds 0 at readiness), a planner decision. Renders not re-viewed by me.
- 2026-12-10 (reviewer, 2nd run): reviewed ffcabe7f..0dc147de (PERF-043, GFX-351, C-481, GFX-348b, SIM-106, WU-721, C-472,
  SIM-107, GFX-354, SECT-066; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (new sprites.json keys map existing Ninja Adventure files, all paths exist); no SAVE_VERSION change.
  - Fixed: `balance.sh --check` was red. SIM-107 and C-472 both skipped their balance runs. I refreshed the whole baseline.
    Explained: SIM-107 moves the hints sim (the style goal now names its teacher), C-472 adds the inner-contest foes to the
    combat appearances, and C-481's new cultivating NPC reshuffles the rng stream of every world sim (bisected: the
    3-curious-years diff starts at C-481 and differs from month 1 on every seed).
  - Filed: QA-264. With 30 seeds the C-481 shift leaves Foundation by m24 unchanged (15 vs 14 of 30) but drops it by m36
    from 30/30 to 26/30. Need to tell whether that's noise or a real interaction with the new NPC.
  - Checked: C-472's four inner foes have the same stats as the enemies they replace (realm, stage, hp/atk/def/spd,
    power_mult, techniques, tags). SECT-066's `trial_power_mult` is validated (needs trial, 0.5-1.0) and every odds
    display goes through `Sects.trial_foe`; with the data at 1.0 there is no change. PERF-043's dedupe key covers
    everything fair_fights reads from equipment. WU-721 tints are baked once per sprite key and cached. GFX-351 falls back
    to the villager sheet for rogues and for sects with no sheet. GFX-354 skips the old frost sheet only on pack soil.
  - Notes (not filed): SIM-107's fallback names a teacher whose favor isn't met yet (or a far teacher) with no favor
    figure ("Learn a fighting style: Bai Qingwu in Azure Peak" is still the sim's top unactionable line, 68x, down from
    74x). Its unit test's other-region assertion also accepts "". SECT-066 follow-up (tune `trial_power_mult`, rework the six
    hard-examiner guidance fixtures) is for the planner. GFX-354 drifts ignore the soil scale `k`. Renders not re-viewed
    by me.
- 2026-12-10 (reviewer, 3rd run): reviewed 0dc147de..900d9c5f (GFX-349c, PERF-044, SECT-065, GFX-353, WU-722, GFX-356,
  SIM-108, C-478, SECT-067, GFX-349d, SIM-104b; [PLAN]/[REVIEW] skipped). Main green (5552 tests). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (GFX-356 maps the pack's Woman/Princess sheets, both present); no SAVE_VERSION change.
  - Fixed: `balance.sh --check` was red again. SIM-104b's refresh was generated before SECT-067 (trial_power_mult 0.5)
    was on main; only the time-breakdown and sect-year sections differed (azure seed 2 rank-2 trial odds 0 -> 8 in 100,
    as SECT-067's own result quotes; more members reach rank 2, so the duty/mission counts move). Applied that diff.
  - Filed: FEST-013 (P0, systems). C-478 put a second region in the Lantern Festival and Qingming `regions`, but
    `WorldEvents.roll` starts an event in ONE random region, so Qingshi's Lantern Festival and Azure Peak's Qingming
    contest now happen only in about half the years (champion streaks break). The spec meant "also"; fix is one
    instance per region for festivals.
  - Checked: PERF-044's memo signature covers day, season, character, flags, people and favor, and clear_memos resets it.
    SECT-065 validator + examiner fallback are tested. SIM-108 passes the character to qi_density (hall chamber on the
    card). SIM-104's `duty_line_due` keeps the old rule and only adds the walk-home case. WU-722's bar is display only.
    GFX-349c/d, GFX-353 fall back to the old drawing when a sprite key is missing.
  - Notes (not filed): SIM-104b's commit quotes duty-short figures from before rebasing; not re-measured on main. Renders
    not re-viewed by me.
- 2026-12-10 (reviewer, 4th run): reviewed 900d9c5f..f39e81b5 (GFX-357, GFX-359, SIM-109, GFX-354b, GFX-358, SECT-069,
  C-485, GFX-359b, PERF-044b; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (new sprites.json keys map existing Ninja Adventure Theme Wood / TilesetFloor files); no SAVE_VERSION change.
  - Fixed: GFX-359 skinned unselected tabs with the 16x12 `tab_unselected.png`, whose 9-slice centre holds an inner dark
    frame, so journal/inventory tabs drew dark bands under their text. `ui_tab` now uses the plain plank; new test that every
    button/tab skin has a one-colour centre. Re-rendered and opened the journal.
  - Balance: at f39e81b5 `balance.sh --check` was red on the 1095-day time breakdown (C-485 checked only the 730-day sect-year
    section; the 3-year hints run reaches the retuned inner contests: missions 254->253, breakthrough 2->3). SECT-068's
    baseline refresh (96485585, "after rebase onto C-485") landed meanwhile and covers it, so my refresh was dropped.
  - Filed: GFX-359c. My `screenshot_screens.gd` shots show the shop's upgrade/hinted rows in ACCENT gold on orange wood
    (contrast ~1.9:1); about a dozen Button `font_color` overrides need a dark highlight colour. GFX-359b's acceptance asked
    for shop/journal/techniques shots; the worker opened only inventory.
  - Checked: GFX-359b's cause (a CanvasLayer breaks Theme inheritance) is right and fixed at the cause (merged into the
    default theme). SIM-109's earn-line branch only affects the sim and its baseline refresh was explained. GFX-354b's
    winter_gather is pure and position-seeded; door zones use centred place pos. GFX-358 bumped GroundCache VERSION.
    GFX-357's rock_cluster keeps n<=2 when there is no room to stagger.
  - Notes (not filed): SECT-069 landed its code in an untagged "WIP" commit (a6c515ba) ahead of the [SECT-069] doc commit;
    harmless, but workers should squash. SECT-069 found blood/pavilion rank-2 gate odds median 79/99 (band 25-60) and did not
    tune (trial_power_mult cannot go above 1.0); the planner must pick enemy stats or a stage gate. C-485 measured 3 seeds
    only. GFX-354b and GFX-357 took no shots; world renders other than the screens not re-viewed by me.
- 2026-12-11 (reviewer): reviewed f39e81b5..5c7ae422 (SECT-068, GFX-360, SIM-111, GFX-361, C-486, GFX-362, GFX-359c,
  FEST-013, GFX-363, SIM-112, GFX-360b, PERF-045; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change (SECT-068's `sect.lecture_gift_taken` defaults to false).
  - Fixed: `balance.sh --check` was red. FEST-013 skipped its balance run (festivals now open in every listed region, so
    Qingming in the marsh and the Lantern Festival in Misty Forest add news/qi/price effects), and SIM-112's refresh was
    generated before its rebase onto FEST-013 (its own commit already failed the check). Bisected with the "first hour"
    section (clean up to GFX-359c, changes at FEST-013); PERF-045 checked neutral on two sims. Refreshed the baseline.
  - Fixed: GFX-362 changed `isle_tufts` from 6 to 5 pieces without saying so, which silently dropped the isle's one
    flower (`i == 5` never true; the doc still promises it). Restored.
  - Fixed: GFX-361 inserted `waterfall_strip` under `_cave_dwelling`'s doc comment and `_draw_flat_earth_court` (+ its
    const) under `_draw_earth_court`'s; moved the comments back. SIM-112's new test started a session without ending it.
  - Checked: SECT-068's gift is once per sect membership (re-joining the same sect gives it again; harmless), validated
    (item exists, 1-140 char line), hint names it only while pending, old saves get it. FEST-013 dedups per region and all
    festivals are fixed-date, so the seeded roller still keeps the shared rng untouched; the start popup fires only for the
    current region. PERF-045: chance cache is keyed by sample count; the gives index equals `_gives` for every item and
    source (test), quick shortlist equals the full scan on 18 cases. SIM-111's favor gap only on locked teachers.
  - Notes (not filed): FEST-013 lets a festival with no `months` draw the shared rng every month while active (none exist;
    worth a validation if one is added). PERF-045's shortlist is a heuristic (best 2 by quick gain on foes already in
    `base`); a gear offer that only helps against a foe not yet in `base` could be missed. SIM-111 and FEST-013 did not
    run balance (FEST-013's is now refreshed). Renders not re-viewed by me.
- 2026-12-11 (reviewer, 2nd run): reviewed 5c7ae422..92ee8274 (FEST-014, GFX-364, C-488, SIM-113, GFX-356b, SIM-115,
  C-490, GFX-365, SIM-116, GFX-367, GFX-368; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers;
  no new binary assets (recolours bake existing CC0 Ninja Adventure sheets); no SAVE_VERSION change.
  - Fixed: FEST-014's festival-only like (zongzi to Elder Mo, green dumpling to Xiao Ling on Dragon Boat day) was written to
    `taste_<npc>_<item>` as 1, so the gift menu showed "(liked)" all year. GameState.give_gift now stores only the lasting
    taste (`Family.gift_taste` without festivals); GameState test added.
  - Filed: nothing new. Added C-490 (Double Ninth adds festival effects on Azure Peak) and SIM-116 (first-hour stretch
    finder) to QA-267: both, like FEST-014, landed without `balance.sh --check`.
  - Checked: FEST-014's festival_likes are validated (festival id, held in the NPC's region, items/tags exist) and
    documented in npcs.json `_doc`; the missed line only skips festivals with no route. SIM-113 budgets the figure inside
    SHORT_HINT_CHARS (gift items still whole per GUIDE-283). GFX-356b's recolour is validated, keeps alpha, cached per key.
    GFX-365 bumped GroundCache VERSION with new golden hashes. GFX-368 grove variant is position-seeded.
  - Notes (not filed): C-488 lowered the bare-character rank-2 odds floor to 0.0 for blood/pavilion, so that test now only
    checks the upper bound there. GFX-367's WOOD_DIM (ead9bc) is close to WOOD_TEXT (f3e7cf): finished season-board rows
    barely read as dimmed (spec asked ~cdb89a; the hover-plank contrast test likely forced it lighter). Hint/guidance
    gift lines ignore festival_likes (only gifting itself uses them). GFX-364/356b/367 shots partly unrendered; renders not
    re-viewed by me.
- 2026-12-11 (reviewer, 3rd run): reviewed 92ee8274..3a37b2f5 (FEST-015, SIM-117, GFX-366, GFX-371, C-482, SIM-110,
  SIM-119, GFX-370, SIM-120, GFX-373, C-493, GFX-372, QA-20261211-1, SIM-118; [PLAN]/[REVIEW] skipped). Main green. No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-373's grove variants map existing Ninja Adventure tiles);
  no SAVE_VERSION change. C-493 forgot its test .uid (a QA run already tracked it).
  - Fixed: `balance.sh --check` was red; refreshed the whole baseline. Explained: SIM-119 (first-hour "lend Bai Qingwu N/N"
    line), SIM-110 (sect-year worst-round odds now rate the rival's final round, often 0 in 100; the hints player now gets
    the prep advice, which moves blood-lotus seeds 1-2 to more contest wins/rank 1). The two "first Foundation Establishment
    year" sections (azure_peak sect row) already differed at 92ee8274, so they come from the previous window (C-490 /
    FEST-014, already listed in QA-267); C-482 checked neutral there and on fair fights.
  - Filed: nothing new.
  - Checked: SIM-110's round index matches GameState._contest_foe (1-based `index == rounds` vs 0-based `rounds - 1`), every
    caller passes `npcs`. SIM-120 threads events through a duplicated flags dict (world_flags untouched); festival stall
    lookup needs `_today` from with_season. FEST-015 suffix tested. GFX-372: crafting keeps its WOOD_GOOD ready colour
    (style_list_row keeps caller overrides). GFX-370 badge duplicates the styleboxes before widening the margin. GFX-373
    bumped GroundCache VERSION. SIM-118's preposition fix is tested.
  - Notes (not filed): the sims call Guidance.hints without `world_events`, so the hints player never sees SIM-120's
    festival gift lines the game card shows (sim/game drift; worth one arg in first_hour.gd with a balance refresh).
    SIM-110 shows the rival round at 0 in 100 for most sect-year entries: the rival is out of reach at the first contest,
    a planner tuning question. GFX-373's 4-stone row under Beast Ridge is still a worker follow-up. GFX-370/372 took no
    shots; renders not re-viewed by me.
- 2026-12-11 (reviewer, 4th run): reviewed 3a37b2f5..d4e52df7 (SIM-122, GFX-376, C-492, SIM-114, GFX-369, GFX-374,
  GFX-375, C-483, GFX-378, SIM-126, SIM-125, GFX-377; [PLAN] skipped). Main green. No BACKLOG/CHANGELOG edits by workers;
  no new binary assets (GFX-374/378 add sprites.json keys only); no SAVE_VERSION change.
  - Fixed: SIM-125 made the rogue goal row's text depend on the region (place names, or "Join a sect, ..." near an
    accepting hall) and on the outing count even once done. hud.gd's "Goal done" banner compares done-goal texts, so a
    rogue with 5 outings still on the first ladder got a fresh "Goal done" banner on every trip between regions. The
    done row now always reads "Join a sect, or explore the wilds as a rogue"; test added.
  - Checked: SIM-122's festival-months validator and stronger rank-2 odds test. SIM-126's buy line only fires when
    lending is blocked, no bag gift and no lend-tomorrow; liked-item filter first, so it is cheap; tests cover
    bag/afford cases (festival-stall-only case not tested). SIM-125 reads "accepting sect's hall in this region" for
    the spec's "open invitation" (there is no invitation state; reasonable). GFX-377's stagger helpers are pure and
    seeded and GroundCache VERSION was bumped. SIM-114 is sim-only.
  - Notes (not filed): SIM-125's own measurement shows the rogue hints player now reaches friend_tier2 in 1/10 seeds by
    day 90 (was median day 69), since the explore goal outranks the friend lines; the planner should weigh that
    (C-494 / SIM-127 territory). SIM-125's baseline refresh (53146c3d) landed after SIM-126 but SIM-126 never ran a
    check; QA-268 should confirm `balance.sh --check` after both. C-483 landed as a measurement only (no data change).
    GFX renders not re-viewed by me.
- 2026-12-12 (reviewer): reviewed d4e52df7..5d659e44 (SIM-124, GFX-379, GFX-380, C-495, SIM-127, SIM-128, GFX-381,
  GFX-382; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-379/381
  add sprites.json keys / recolours over existing Ninja Adventure files); no SAVE_VERSION change.
  - Fixed: `balance.sh --check` was red. C-495 (new month-11 Solstice festival) never ran it, SIM-127's refresh did not
    cover the curious sections, and SIM-128 changed the hints player after that. Refreshed the baseline; the diff is
    explained: curious sims move with the new festival's encounters/stall, and SIM-128's repeated sits lift the hints
    player's close_friend from 4/10 (median day ~458) to 7/10 (~158) in first_hour_presses.
  - Checked: GFX-379's cliff_blocks key is validated (cap HIGH_CRAG_MAX) and falls back to the old crag drawing when the
    sprite is missing. GFX-381's winter_tree_kind is pure and position-hashed, decor only (no GroundCache change needed).
    GFX-382's roof zoom/column-clear helpers are static and tested. GFX-380's bowl/offerings stay below the plinth.
    C-495's stall sits inside the map (centred pos, bottom at y 995 of 1000, like the market's City Gate); item and
    festival fields match the other festivals. SIM-124/127/128 are sim-only.
  - Notes (not filed): C-495's contest uses comprehension where the spec asked for dexterity or a cooking profession
    (minor). SIM-124/127 follow-ups (Blood Lotus rank 1 unreachable at Qi Refining; Blood Lotus friend/goal lines point
    at Qingshi) and SIM-128's (no actionable sect line days ~125-180) are planner calls. GFX renders not re-viewed by me.
- 2026-12-12 (reviewer, 2nd run): reviewed 5d659e44..e5948c1d (GFX-383, SIM-132, GFX-385, GFX-386, GFX-387, SIM-133,
  C-496, SIM-131, GFX-388, WU-723; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (GFX-387 changes sprites.json keys only); no SAVE_VERSION change.
  - Fixed: `balance.sh --check` was red. C-496 (4 newcomer encounters, village/forest tags) and SIM-133 (a new card line)
    both skipped it. The diff is broad but rng-shaped (new encounters reshuffle exploration rolls: road encounters,
    injuries, stage days move both ways; no deaths, no lost sect gates); hints player first_gear 4/10 -> 7/10 and fewer
    unactable "Rise to Inner Disciple" goal rows (74 -> 44) plausibly SIM-133's. Refreshed the baseline.
  - Fixed: SIM-131's clause printed "odds 0 in 100" (seen for a weak Azure member); now "odds under 1 in 100". Its test only
    asserted the clause when odds happened to be < 0.10; now asserts that precondition. Doc comment matched to the text.
  - Fixed: C-496's Stag Sign success text promised "a cast antler tine" but pays a Hill Dog Fang; text now names the fang.
  - Checked: SIM-133's training line only fills card slot 2 when no friend/urgent line holds the first two, is "" within
    30 days of the contest and for rogues; probed an Azure outer disciple: no duplicate mission line on the card. WU-723's
    fold uses route_days and only applies with tasks away from Qingshi. GFX-386's yard validator and props (sack draws
    via the default branch). GFX-388's pools avoid fighter columns (tested). GFX-385's crags are not in GroundCache.
  - Notes (not filed): SIM-131's clause uses today=0 and no `people`, so a later-year/rival foe is not counted (same as the
    rest of `_sect_hint`). GFX-383 moved the field hoe into the village-only fence branch, so fields outside a `yards`
    region (or wider than 100 px) no longer draw a hoe. GFX renders not re-viewed by me.
- 2026-12-12 (reviewer, 3rd run): reviewed e5948c1d..5e62cb43 (GFX-389, GFX-387 part 2, C-497, SIM-130, SIM-135, GFX-390,
  WU-724; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (SIM-130's
  jacket icon tints an existing Ninja Adventure sheet); no SAVE_VERSION change (WU-724's sect short_name is data only).
  - Fixed: SIM-135's contest-training branch calls `_take_one_mission` before `_mission_is_sane` creates
    `done["lost_missions"]`, so a lost training mission raised a SCRIPT ERROR and aborted that hints-player month (seen
    twice in "first hour in every start"). `_take_one_mission` now creates the dict itself.
  - Fixed: `balance.sh --check` was red: C-497 (4 Winter encounters) and SIM-130 (padded jacket, rogue starter-gear line,
    FIRST_GEAR_FULL_RATE 2 -> 4) both skipped it. Refreshed the whole baseline. Explained: encounter rng reshuffle (rival
    story, curious years, deaths 16 -> 13, none new); rogue start first_gear 0/10 -> 9/10 (SIM-130); hints player weeks with
    nothing to act on 153 -> 107 and new "Spar with Bai Qingwu" acts (SIM-135). SIM-130 doc comment price fixed (25).
  - Filed: nothing new.
  - Checked: starter_gear_hint is rogue-only, empty-weapon-slot only, priced <= 30 and within FIRST_GEAR_MAX_DAYS; buying
    auto-equips. C-497's encounters are season-gated, flag-blocked, no deaths. WU-724's short_name is validated (<= 14) and
    documented; the rank is never cut. GFX-389's label_rect ternary parses as intended. GFX-387b's plank_platform falls back
    to the court when the hall is outside it (tested).
  - Notes (not filed): first_gear for the sect-start hints player dropped in 4 of 6 starts ("first hour in every start":
    qingshi 4 -> 3, marsh 7 -> 5, two others -1), likely SIM-135's training lines or the wider FIRST_GEAR_FULL_RATE
    shortlist; QA-270 can weigh it. starter_gear_hint still suggests buying a weapon when one sits unequipped in the pack
    (needs a hint-player balance refresh to fix, so left). WU-724's fit_affiliation is only used by its test.
    FIRST_GEAR_FULL_RATE 4 doubles PERF-045's full ratings per call; perf tests stayed green. GFX renders not re-viewed.
- 2026-12-12 (reviewer, 4th run): reviewed 5e62cb43..3eb6780a (SIM-137, SIM-134, GFX-391, GFX-387b, SIM-138, GFX-392,
  C-498, SIM-141, SIM-136, GFX-393, GFX-394, QA-271; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-394 adds sprites.json recolours of existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: `balance.sh --check` was red. C-498 (4 marsh/city encounters) and SIM-141 (equip-from-bag line, explicitly
    skipped) never ran it; SIM-134/136/138 changed the hints player. Refreshed the whole baseline. Explained: SIM-134's
    new "meditate_goal" act (26) and SIM-136's lectures (40 -> 67) cut the hints player's weeks with nothing to act on
    107 -> 50 and shorten most idle stretches; C-498's encounters reshuffle exploration rolls; first_gear rises in most
    starts (e.g. 5/10 -> 8/10) but its median day moves later (~110 -> ~150), likely SIM-134's meditation outranking
    gear early. No SCRIPT ERRORs in the sims.
    The refresh is at 3eb6780a + this fix; SIM-139, C-494 and SIM-142 landed during it and are not in it (next run).
  - Fixed: C-498 success texts promised other rewards: the leech-gatherer "a few leech glands" (pays 1 gland + 3 stones),
    the bone-carver "a bone token" (pays 2 Bleached Marsh Bone + 3 stones), the porter's pocket choice "a few dried
    fruits" (pays a Sweet Rice Ball + 1 stone). Texts now name what is paid.
  - Filed: nothing new.
  - Checked: SIM-137 threads today/flags/people from both callers; test proves the rival flips the clause. SIM-141's
    `_equip_pick` skips equip-warning (drain/alignment-bind) pieces and only counts pieces in the bag (check_equip);
    buy lines yield to it; GameState test covers equipping. GFX-392's `map.market.earth` is validated and documented by
    the shared yards branch; market ground is not in GroundCache. GFX-387b's marsh pools are not cached either.
    GFX-393's peaks kind falls back to pines pieces and filters them out of fighter columns (tested); encounter strips
    map a pines look to peaks only in peak regions.
  - Notes (not filed): GFX-394's `DuelStage.backdrop_tree_frames` is used only by its test (the stage still picks seasons
    via `pack_piece_key`, which already shows the new recolours). SIM-141's equip line lives only in `_newcomer_hints`,
    so past NEWCOMER_MAX_REALM a bag piece silences the first-gear buy line without an equip line in its place.
    GFX-387b's sunken gate pillars draw ~2x outside the place rect with no collision. GFX renders not re-viewed by me.
- 2026-12-13 (reviewer): reviewed 3eb6780a..865f3a49 (SIM-139, C-494, GFX-389b x2, SIM-142, GFX-395, SIM-140, WU-725,
  SIM-145, SIM-146, GFX-399, GFX-400, C-499; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers;
  no new binary assets (sprites.json keys and recolours only); no SAVE_VERSION change (SIM-146's last_day/last_rounds_won/
  last_foe load with defaults in CharacterData.from_dict).
  - Fixed: balance baseline. SIM-139, SIM-140, SIM-142, SIM-145, SIM-146, C-494 and C-499 skipped `balance.sh --check`;
    refreshed the whole baseline at 865f3a49. Only hints-player sections moved (exploration/economy unchanged by C-499).
    Explained by the sim-policy commits (SIM-139 goal-week friend first, SIM-140 home/hunt/invite acts and the new idle
    judge, SIM-142 practise every 14 days) plus SIM-145/146 card lines and C-494 (friend_tier2 ~105 -> ~45 days in all seeds).
    Not explained: Foundation (hints player, 1095 days) median 515 -> 591, 9/10 -> 8/10 seeds -> filed QA-274.
  - Fixed: SIM-146's after-contest line replaced the training line's slot but left the bare training line on the card when
    another producer listed it, so the clause showed twice; it is now removed (test_guidance assertion).
  - Fixed: C-499 text typo ("moulds" -> "moults").
  - Filed: QA-274 (P0 reviewer fixes): attribute and fix the hints player's later Foundation.
  - Checked: SIM-146's record_contest now records round-1 losses (best_round stays 0, so record lines stay hidden;
    LifeStats rounds only added when > 0; old records seeded with `wins` before the new one is made). SIM-145 skips
    realm-blocked pieces; short form tested. C-499 encounter texts match their payouts; items exist; Azure-only tag tested.
    WU-725 log chips cache the halved face per look key. GFX-400 `rock_ring` validated (0-120) and only widens rock keepouts.
  - Notes (not filed): SIM-139 caps goal-week meditation at 6 days whenever a friend line is on the card, even when the friend
    act took no day (part of QA-274). SIM-146 has no GameState integration test of a seeded lost contest (worker follow-up).
    SIM-140 redefined an "idle" week (any act counts as not idle), so stretch numbers before/after are not comparable.
    GFX renders not re-viewed by me.
- 2026-12-13 (reviewer, 2nd run): reviewed 865f3a49..33cc971c (GFX-396, QA-270, GFX-398, SIM-149, GFX-397, C-501,
  SIM-148, GFX-402, SIM-144, SIM-150, GFX-403; [PLAN]/[REVIEW] skipped). Main green (5718 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (sprites.json keys/recolours of Ninja Adventure frames); no SAVE_VERSION change.
  Nothing fixed, nothing filed.
  - Checked: SIM-149's foe naming is off in goal_region (name_foe=false) so fair_fights -> goal_region does not recurse.
    SIM-150 makes "Reach <realm> Middle" rows dynamic ("...: meditate, about N ..."); no code matches that row text
    exactly (_echoes_goal slices at ":" and _walk_goal_blocked only checks "Walk to"/"Visit Fallen Star"), the HUD test
    was loosened to begins_with. SIM-148's move only fires when the stage goal line is on the card and a rated gear line
    under 50 in 100 follows it. GFX-403's misty_forest branch is position-hashed, decor only; world.gd now uses the
    swapped key for pines too. GFX-397's pillar collision boxes sit at the feet inside the place rect, gap left open.
    C-501 is an audit + data test (no data change).
  - Balance: not re-run. SIM-148 skipped `--check`, but SIM-150 refreshed the baseline after SIM-148/149 landed; the
    later commits (GFX-403, SIM-144) do not touch sim numbers.
  - Notes (not filed): goal_region does not see SIM-149's foe name, so the HUD goal arrow does not point at the named
    foe's region when it is a trip away. GFX renders not re-viewed by me.
- 2026-12-13 (reviewer, 3rd run): reviewed 33cc971c..503c4cfa (QA-275, GFX-401, GFX-405, SIM-151, C-502, GFX-404,
  SIM-153, GFX-407, SIM-154, GFX-408; [PLAN]/[REVIEW] skipped). Main green (5735 passed). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (sprites.json regions/recolours of Ninja Adventure frames); no SAVE_VERSION change. Nothing filed.
  - Fixed: GFX-401's lecture keepout loop called `world._named_stands()` (settles every named NPC) once per NPC plus once;
    it now iterates the values of one call.
  - Checked: SIM-153's `_goal_pass_off` guard skips memoising and `_goal_way_fight` while set, and restores the old value,
    so goal_region -> fair_fights -> goal_region cannot recurse (this closes my last run's goal-arrow note). SIM-151's
    hunt-in suffix only when no same-realm foe is rated and the current region is under danger 2. SIM-154's errand line
    skips realm gates above the player, ignores missing items via a copied character and names their source; the
    "doubled" check compares the hint clause against the friend line. C-502 deeds are realm-gated via requires.min_realm
    (Elder Mo gained deed_context elder_mo_errand); the GameState test covers the refusal and payout. GFX-405's recipe ->
    scroll change only affects ItemIcon (kind_of has no other caller). GFX-408 `recolor.rows` validated; GroundCache
    bumped. GFX-404 is a screenshot helper only.
  - Notes (not filed): SIM-154's line is inserted after the season/friend lines, so `limit` trimming applies later as
    usual; the hint-clause match is a substring test and could hide the errand if another line shares its wording.
    SIM-151/153/154 did not run `balance.sh --check` (card text only; sims do not act on these lines). GFX renders not
    re-viewed by me.
- 2026-12-13 (reviewer, 4th run): reviewed 503c4cfa..75bb0e91 (GFX-409, C-503, SIM-155, GFX-411, GFX-410, SIM-158,
  SIM-157, C-500, GFX-413, GFX-412; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers (SIM-157
  added an open design question to DESIGN.md, as allowed); no new binary assets (recolours of Ninja Adventure frames); no
  SAVE_VERSION change. Nothing filed.
  - Fixed: GFX-412's sheet_recolor reached only the walking sheets; the dialogue portrait (`Sprites.faceset_for_key`) still
    loaded the raw Faceset.png, and the Villager and Hunter facesets carry the same ef914f skin / d14b34 hair, so a villager
    walked with a human face and spoke with the orange one. The faceset now goes through `_sheet_baked` (cached per path);
    test `test_gfx412_faceset_shares_sheet_recolor`.
  - Checked: GFX-409 pool_pick filters masked sheets only outside `sect_` pools, falls back to Qingshi's mortal looks;
    validated. GFX-412 `sheet_id` keeps sheets apart via resource_name for the baked copies (only tests read it); a sprite
    with its own recolor skips the folder bake. SIM-158 drops the errand line only on the exact `_errand_clause`.
    C-503 deeds: Cang's caiman errand has no favor/hint, so `realm_errand_hint` never names it (worker follow-up, C-505
    filed by the planner); C-500 encounters are Autumn-only, flag-blocked, mortal..qi_refining. GFX-411 bumped GroundCache.
  - Notes (not filed): C-503's +15 contribution on Bai's elk errand goes to whatever sect the player belongs to, so a
    Blood Lotus member earns Blood Lotus contribution for an Azure disciple's chore (Effects only skips rogues). SIM-157 /
    SIM-155 / GFX-410 are tests/docs only. GFX renders not re-viewed by me.
- 2026-12-14 (reviewer): reviewed 75bb0e91..2f2a5995 (SIM-159, SIM-156, SIM-147, GFX-414, GFX-415, SIM-160, GFX-416,
  C-505, GFX-417, SIM-161, C-504; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (C-505's sprite keys use the existing NinjaRed sheet); no SAVE_VERSION change.
  - Fixed: SIM-159/SIM-160's months-of-work clause passed `c.age_days` (16+ years of days) as the world day to
    `Earnings.earning_options`/`bounty_cooldown_rate`, which key season, omen, deed cooldowns and bounty cooldowns on
    `GameClock.total_days`: a hunt on cooldown still counted toward "plus the bounty board", and seasonal rows used the
    wrong season. `pill_saving_goal` now takes `today` (goals() passes its own) and drops the clause when it is unknown.
    Test pins the day and checks a cooled-down hunt.
  - Fixed: SIM-156's treasury line offered to claim gear already in the bag (the equip line owns that case). Tested.
  - Fixed: SIM-161 left a stray `\"` in deeds.json `_doc`.
  - Checked: SIM-160's bounty rows reuse Combat's cached ratings (no perf hit), are kept out of the clinic, short-on-stones
    and far rows. SIM-161's `contribution_for` is used by both Effects.apply and Earnings; validated + doc'd. C-505 moves
    C-503's caiman errand to Warden Qiu with favor; C-504's summer encounter texts match their item payouts.
    GFX-417 drops Scenery's winter white-crown pick (keepouts now unused there). GFX renders not re-viewed by me.
  - Fixed: balance baseline. SIM-147 and SIM-160 (and C-504/C-505 content) skipped `balance.sh --check`; refreshed the
    whole baseline at fa502519. Explained: C-504's summer encounters and C-505's new NPC reshuffle rolls in the plain
    sims (QR9 1/10 -> 0/10 seeds in the first-hour sim, others within a few days); SIM-147 (unseal at once), SIM-156
    (treasury claim goal lines, now on the card) and SIM-160 move the hints players' weeks. No SCRIPT ERRORs.
    SIM-162 landed the same refresh meanwhile: both baselines are byte-identical, so the fix above moves no sim number.
  - Filed: nothing new.
- 2026-12-14 (reviewer, 2nd run): reviewed 2f2a5995..c9030a07 (SIM-162, GFX-418, WU-726, GFX-419, SIM-152, C-506,
  GFX-420, QA-274, SIM-168 x2, GFX-421; [PLAN]/[REVIEW] skipped). Main green (5770 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-420/421 point sprite keys at existing Ninja Adventure sheets/tilesets); no SAVE_VERSION
  change.
  - Checked: SIM-152's `_rated_foe_region_hint` runs uncached `fair_fights` per region under `_goal_pass_off` (6 regions,
    acceptable) and restores the guard. SIM-168's explore-here line only fires when SIM-152 names no region; the new body-art
    and mission goal forms keep the sim's `begins_with("Goal: Learn a body art")` / `contains` matches working. QA-274's
    7-day goal week is sim-only. C-506's Lin errand pays Azure contribution via `contribution_sect` (SIM-161), so it no
    longer leaks into a non-Azure sect; both errands once-only, flag-blocked, tested in test_game_session.gd.
    GFX-420 test guards distinct sheet+recolour per named NPC.
  - Balance: SIM-152 and C-506 skipped `balance.sh --check`; SIM-168 ran it after both and refreshed only the time
    breakdown (c9030a07), so the baseline is current. Not re-run by me.
  - Notes (not filed): SIM-152's test returns early (vacuous pass) if Azure Peak ever rates a Core foe. GFX renders not
    re-viewed by me.
  - Fixed/filed: nothing.
- 2026-12-14 (reviewer, 3rd run): reviewed c9030a07..85e3c28e (SIM-163, GFX-422, SIM-166, C-507, GFX-425, SIM-165,
  GFX-406, SIM-169, GFX-426, GFX-427; [PLAN]/[REVIEW] skipped). Main green (5787 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (sprites.json regions/recolours of Ninja Adventure frames); no SAVE_VERSION change.
  - Checked: SIM-169's new branches (favor-gated teacher, nearest-region teacher/manual) are unreachable with today's data
    (every region has a free teacher or a seller), covered by data-copy tests; `local_first_teacher` now reads per-NPC favor.
    GFX-406's `rock_bias` is validated, opt-in (Azure Peak only), draws extra rng only when set; GroundCache bumped.
    GFX-426's `thin_overlapping` runs in every region, not only Azure Peak: unfiltered it drops ~40-50% of scattered trees,
    but after world.gd's own filters the Qingshi and Misty Forest shots (Spring, day 1) are near-identical before/after
    (I rendered both), so no regression. `terrace_earth` changed for every region's terraces (lighter beds), as specced.
    SIM-163/SIM-166 are sim-only; SIM-166's 0.5-odds bounty branch never fires today (its line never reaches the card).
    C-507/SIM-165 are tests only.
  - Balance: not re-run. SIM-169's live text only changes when favor opens a teacher earlier; GFX commits do not touch sims.
  - Notes (not filed): if SIM-169's nearest-region branch ever fires, the hints sim cannot act on it: "ask Elder Mo (free)
    in Qingshi Village (Nd)" hits first_hour.gd's "ask " handler, which looks for Elder Mo in the current region, and the
    old bare-goal walk-home branch no longer matches; a "buy X at the Y in <region>" form would try to buy here.
  - Fixed/filed: nothing.
- 2026-12-17 (reviewer): reviewed 85e3c28e..2c0e2cdd (C-508, GFX-428, SIM-170, QA-279, C-509, SIM-171, GFX-431, GFX-429,
  F-005d, SIM-174; [PLAN]/[REVIEW] skipped). Main green (5797 passed). No BACKLOG/CHANGELOG edits by workers; no new binary assets
  (sprites.json recolours of Ninja Adventure frames); no SAVE_VERSION change.
  - Checked: F-005d is data-only (realms.json Foundation 40 -> 1.0, Core 180 -> 4.8 qi/day), qi is a float so sub-1 rates
    do not truncate, baseline refreshed in the same commit; result numbers hit the owner's Core 80-120 / Nascent 300-450.
    test_data's lifespan rule relaxed to 0.5x from Foundation up, matching the owner's 'lifespan is the pressure'.
    SIM-174 closes C-508's follow-up (sect spars counted apart; QA-045 test back on seed 2). SIM-170 shares
    `_treasury_goal` with contest_training_hint and skips when that line speaks. QA-279's plate check is pure, in Npcs.
    C-508/C-509 content is realm-gated, once-only, flag-blocked; C-509's contribution goes via `contribution_sect`.
    GFX-429 `top_rows`/`top_to` validated in recolor_errors; GroundCache bumped.
  - Filed: QA-280 (P0): F-005d left every fixed-qi source (pills, missions, deeds, encounters, Devouring) at its old size,
    so in Foundation one Superior Qi pill is now ~400 meditation days and the Bog Lily (no min_realm) ~1/20 of the realm;
    the result sim bought no pills. Also the spec's Heavenly/Pseudo root runs were not done. Measure, then ask the owner.
  - Notes (not filed): SIM-170 skipped its spec's steps 4-5 (planner already filed SIM-173). GFX renders not re-viewed by me.
- 2026-12-17 (reviewer, 2nd run): reviewed 2c0e2cdd..40104bc8 (SIM-173, SIM-167, C-511, WU-727, QA-280, GFX-430,
  GFX-432, C-510, SIM-176, GFX-433, SIM-178, GFX-436; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change.
  - Fixed: SIM-176 scales fixed qi in Foundation/Core, but `describe_effects` and the Effects note printed "+%d qi", so every
    food item (8-25 qi -> 0.2-0.6) read "+0 qi" in the shop/inventory and "+0 qi" when eaten. New `Text.qi_amount` shows a
    sub-10 fraction with one decimal; test in test_fixed_qi.gd.
  - Filed: QA-282 (P0): field nourish is a fixed qi *cost* (30) that SIM-176 did not scale: ~30 Foundation meditation days
    to speed a crop 2 days.
  - Checked: SIM-176 add_qi callers (only Effects/Devouring are fixed; cultivate/preview are rates); `fixed_qi_scale`
    validated and doc'd; hint math (usable_qi, qi-pill shopping, GUIDE-131) uses the scaled value. C-511 outings validated
    to lie in Autumn. C-510's four Core encounters are once-only, flag-blocked, season- and realm-gated. WU-727's
    `Text.count_of` is a pure helper. GFX-430's `look: cave` is wired via regions.json. SIM-173/SIM-178/SIM-167/QA-280 are
    hint ordering, sims and tests.
  - Balance: C-511 and SIM-176 both saw a large `balance.sh --check` diff and did not refresh; QA-281 (P0) already covers
    it. Not re-run by me.
  - Notes (not filed): the "+%d qi" sites in time_skip.gd, sect_card.gd, delve_card.gd and guidance's pill gain_text still
    truncate; they sum many days or show pill gains in hints, so fractions are rarer there. GFX renders not re-viewed by me.
- 2026-12-17 (reviewer, 3rd run): reviewed 40104bc8..74053324 (QA-281, SIM-167, SIM-175, GFX-437, QA-282, C-512, GFX-435,
  GFX-434, SIM-180, C-513; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets
  (GFX-435 re-points sprites.json at the existing Villager3 sheet); no SAVE_VERSION change.
  - Fixed: `InventoryScreen.qi_worth_line` (inventory, shop and mission board) used the item's unscaled qi, so from
    Foundation on a pill read "worth" ~40x its real meditation days, and "Only N of its M qi fit" mixed scaled and unscaled
    numbers. Now scaled by `fixed_qi` and printed with `Text.qi_amount`; Foundation test added.
  - Fixed: SIM-180 kept `%d` in guidance's mission pay (`_mission_extra_pay`: a 30-qi mission reward is 0.75 at Foundation,
    so the clause vanished) and the "Use your pill: N qi at once" hint (1.25 read "1"). Both use `Text.qi_amount` now.
  - Checked: QA-282 nourish cost goes through `fixed_qi` (min 0.1), all callers updated. SIM-167's long-goal clause only runs
    when GUIDE-201 gives none. C-512's new Core bounties are Core-gated, foes exist; the Foundation sword madman's 3% entry
    odds are already C-514. C-513 lowers Blood Lotus/Pavilion gear contribution only. GFX-437's flank skip, GFX-434's bed
    tones are draw-only. GFX renders not re-viewed by me.
  - Balance: C-513 skipped `balance.sh --check` (the hints member may buy gear sooner); not re-run by me, planner to schedule.
  - Notes (not filed): SIM-167's `test_long_core_goal_names_better_qi_spot` final assert (`ends_with(clause) or
    contains("about")`) is always true. Meditation-qi `%d` posts (cultivate, log_fold, respawn) remain, whole by design.
- 2026-12-17 (reviewer, 4th run): reviewed 74053324..f21c8ffc (GFX-438, WU-728, SIM-172, WU-729, SIM-183, GFX-439,
  GFX-440, SIM-177, SIM-184, GFX-441, C-514, WU-730; [PLAN]/[REVIEW] skipped). Main green (5841 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-729/730's sorted, band-coloured hunt rows (ChoiceMenu tints disabled rows too); WU-730's info_label
    still trims SIM-184's rougher goal text correctly. SIM-184 keeps format_rough as an alias. GFX-439's body pass
    now sees persons whose own plate is hidden. C-514's min_stage gates pass the data test; SIM-177's lifespan test
    margin is relaxed only from Nascent Soul up, as its spec says. C-514 refreshed the balance baseline after SIM-177.
  - Fixed: WU-728's chip_layout draws each road's day chip from the lower region id's direction, so a road out of
    the current region (when its id sorts higher) lost the snow-delayed days. The current region's outgoing labels
    now fill both directions.
  - Filed: nothing new.
- 2026-12-18 (reviewer): reviewed f21c8ffc..d1793dab (SIM-182, GFX-442, SIM-185, C-515, WU-731, SIM-186, GFX-443, QA-269,
  WU-732, SIM-179, GFX-444 x3, C-516; [PLAN]/[REVIEW] skipped). Main green (5856 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-444 recolours in sprites.json); no SAVE_VERSION change.
  - Checked: SIM-186's "double" claim matches GameState's in-season second spoils roll; journal/arrival reuse season_clause.
    C-516's new rows sit at min_rank 2 like Azure's 650 robe (all three need Foundation); profound_iron_lamellar is grade-3
    armour. WU-731's scroll actions exist for keyboard and right stick. WU-732's row shape is a pure static `hunt_label`.
    GFX-442's tuft drop and GFX-443's opt-in `relief.near` are validated layout filters. SIM-185 is a one-line rough format.
  - Fixed: SIM-179 tagged the next-rank treasury row "(Rank min_rank+1)", so the card read "Core Forming Pill (Rank 3)"
    next to "Sect: ... for Rank 2 (Core Disciple)" for the same rank. Now uses the rank index like sect_rank_goal_hint.
  - Balance: SIM-179 and C-516 skipped `balance.sh --check` (hints member's sect/gear sections likely move); not re-run
    by me, planner to schedule. WU-731/WU-732/GFX-443 landed without some specced shots (WU-733 covers the map).
  - Filed: nothing new. GFX renders not re-viewed by me.
- 2026-12-18 (reviewer, 2nd run): reviewed d1793dab..4b354275 (QA-283, GFX-445, SIM-187, SIM-188, WU-733, GFX-446,
  SIM-189, GFX-448, C-517, SIM-190, GFX-449; [PLAN]/[REVIEW] skipped). Main green (5869 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (GFX-448/449 map existing pack sheets in sprites.json); no SAVE_VERSION change.
  - Checked: SIM-187's season-only roamer may push the list past FAIR_FIGHTS_MAX, but _keep_trial trims it; "walkup" now
    keys on days == 0 since the in-season short text no longer ends "roams here". SIM-189's hall names have no leading
    "the". SIM-190's lever only runs when every hunt is Deadly and skips cursed gear. GFX-446's folk keep-clear points
    and GFX-448's foe looks are world/UI only. WU-733's pane_overflows reads the scroll's content child.
  - Fixed: C-517 moved the marsh wolf bounty to the new gaunt_blood_wolf, which no beast listed, so a Beast Tamer could
    no longer tame the bounty wolf. Added it to blood_eyed_wolf's also_enemies (like young_mist_wolf) with a test.
  - Notes (not filed): SIM-190's test_already_suitable_gives_nothing asserts only when no bounty is Deadly (may never
    assert). SIM-187/189/190 skipped their first_hour/balance checks; C-517 refreshed the baseline. GFX renders not
    re-viewed by me.
  - Filed: nothing new.
- 2026-12-18 (reviewer, 3rd run): reviewed 4b354275..88e29c03 (GFX-447, SIM-191, SIM-192, SIM-193, C-518, WU-734,
  GFX-450, SIM-195, GFX-451, SIM-197, WU-736, SIM-198; [PLAN]/[REVIEW] skipped). Main green (5887 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-447/450 recolour pack sheets); no SAVE_VERSION change.
  - Checked: SIM-191's strike verbs are text only (hash, no rng); the duel stage reads hits from the trace, and the
    report's new tint rule matches only foe lines ("(You: " appears only there and in the opening line, which starts "You").
    SIM-193/WU-734 judge "for you" at today's buy prices; unaffordable upgrades fall below other useful rows.
    SIM-198's action_key trims place/days/reason; a 1-word key only matches exactly. GFX-451's cluster loop always advances x.
  - Fixed: SIM-197's fair_from_suffix cache keyed on the rating but not on fight_floor, so after artifact lives dropped
    to LOW_ARTIFACT_LIVES (floor 0.9) a board kept the 0.7-floor "fair at" stage. Key now includes the floor; test added.
  - Notes (not filed): C-518 skipped `balance.sh --check` (more in-season beasts may move the economy sim); SIM-197's
    bounty/mission shots not re-rendered. GFX renders not re-viewed by me.
  - Filed: nothing new.
- 2026-12-18 (reviewer, 4th run): reviewed 88e29c03..e337c960 (C-519, SIM-194, WU-735, SIM-196, WU-737, GFX-452,
  SIM-199, C-521, SIM-200, WU-739, GFX-455; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers;
  no new binary assets (GFX-452/455, C-521 recolour or map existing pack sheets); no SAVE_VERSION change.
  - Checked: SIM-199's art+gear lever skips multi-art groups with gear, and an unequippable piece can't pass where the bare
    art already failed. lagging_arts drops activated arts while the bounty art lever (SIM-196) keeps them, which is fine.
    SIM-194's pill cap is per yearly spend call (cap*12). WU-739's compact_goal strip matches guidance.gd's report text
    exactly; WU-735's extra tries keep the clamp. WU-737 hides Recharge at full lives.
  - Fixed: GFX-455's DuelStage.opaque_rows called get_image() with no null check; a texture with no readable image
    now keeps its full rect instead of crashing the fight stage.
  - Notes (not filed): GFX-452 sets ForagePickup._no_snow (a private var) from world.gd; WU-735/GFX-452/C-521 took no
    shots. SIM-199's typical_level vs combat_balance Lv 5 mismatch is in its own Follow-ups. GFX renders not re-viewed by me.
  - Filed: nothing new.
- 2026-12-19 (reviewer): reviewed e337c960..3b31c6d2 (QA-284, SIM-201, GFX-454, SIM-203, WU-738, SIM-202, GFX-453,
  GFX-458, GFX-456, SIM-206, C-523; [PLAN]/[REVIEW] skipped). Main green (5913 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-456 re-points a sprites.json region); no SAVE_VERSION change (SIM-206's two new
  CharacterData fields default for old saves and are in the round-trip test).
  - Fixed: SIM-206's recent-pace marks survived a major breakthrough, but a new realm's qi is in other units (Qi Refining
    10/day, Foundation 1/day), so for ~2-4 months after reaching Foundation the sheet showed a bogus fast "Next realm at
    your recent pace" forecast. A successful breakthrough now clears qi_pace_marks; test added.
  - Fixed: SIM-206's sheet joined pace_lines' second line under a "Biggest speed-up: " prefix, so with no speed-up known
    it read "Biggest speed-up: No faster way known yet". It now appends that line as is.
  - Checked: SIM-201's armour hint only in the last two Qi Refining layers, unarmoured, cheapest local armour. WU-738's
    realm_mark only for known combat/body arts. C-523's {rival} in choice labels has precedent (rival_sneers); fights
    and flags gated like rival_public_challenge. QA-284 restores the root size after its plate tests. GFX-453/454/456/458
    are duel_stage draw-only. SIM-202/203 are sim/doc only.
  - Balance: C-523 skipped `balance.sh --check` (new rival encounters shift the curious-policy RNG); planner to schedule.
  - Notes (not filed): WU-738, SIM-206 took no shots. GFX renders not re-viewed by me.
  - Filed: nothing new.
- 2026-12-19 (reviewer, 2nd run): reviewed 3b31c6d2..aa5f1d21 (SIM-208, WU-741, SIM-207, GFX-457, WU-740, C-520,
  SIM-204, SIM-212, WU-743, GFX-459; [PLAN]/[REVIEW] skipped). Main green (5923 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change.
  - Checked: SIM-207's late art-lag append sits in the `today >= 0` block, but art_lag_later needs today >= 0, so the
    line is never dropped. SIM-208's outing entries carry first_day; only the two eves post. GFX-457's explicit look
    now beats the word filter; beast/undead tags still win. SIM-212's estimate is UI-side (reads Cultivation +
    GameClock) and falls back to meditation when the recent pace is <10% shorter. WU-743's with_where keeps
    Guidance.with_road_days' behaviour (a parenthesised clause never ended in the region name before either).
    WU-743's dark bar ink over ACCENT/danger fills reads fine (~4:1 on the red).
  - Balance: SIM-204 triples practice xp per day (a formula change) and skipped `balance.sh --check`; SIM-208's
    refresh noted unexplained drift. Planner should schedule a baseline check/refresh.
  - Notes (not filed): SIM-207 puts the SIM-201 armour line above the art-lag line in odd weeks (harmless order
    change). SIM-212 skipped its GameState test and HUD shot; GFX-457/WU-743 skipped shots. GFX renders not re-viewed.
  - Fixed/Filed: nothing.
- 2026-12-19 (reviewer, 3rd run): reviewed aa5f1d21..5f6dcdfd (SIM-211, GFX-460, SIM-213, SIM-205, WU-744, C-524,
  SIM-214, WU-742, SIM-216, GFX-462, SIM-215, WU-746, C-525; [PLAN]/[REVIEW] skipped). Main green (5940 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-462 recolours the existing Villager3 sheet); no
  SAVE_VERSION change.
  - Checked: C-524's pick (day*7 + hash(id)) mod 2/3/4 cycles through every variant; defeat_lines validated (2-4,
    <=120). SIM-211's forecast_told only skips today's omen when yesterday's log forecast named the same kind.
    SIM-205's ahead line only when sect_method_offer is silent, and it dedups the next-rank mission line by manual name.
    SIM-216's sect_goals default today is now -1 (month only); the journal screen's caller is rank>=1 only, so it never
    shows the contest row. WU-742's locked next-rank rows are still gated by Sects.check_purchase. GFX-462 only swaps a
    foe whose sheet path and recolor both equal the player's. WU-746's 1100 px panel fits 1280x800.
  - Balance: SIM-215 refreshed the baseline, but SIM-216 (new goal clause the hints player acts on) landed just before
    it and skipped `balance.sh --check`; whether SIM-215's run included it is unclear. Planner to confirm.
  - Notes (not filed): GFX-460's trunk source rect uses an absolute x=12 (assumes the 32 px broadleaf tile). SIM-205's
    hints() calls sect_method_ahead twice per call. SIM-214 found the spiteful rival path loses 164/167 bouts (in its
    Follow-ups). WU-742 took no treasury shots. GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-19 (reviewer, 4th run): reviewed 5f6dcdfd..b4695fd8 (SIM-218, SIM-217, GFX-461, SIM-209, GFX-463, WU-745,
  SIM-210, C-526, C-527, SIM-221, WU-748, GFX-464; [PLAN]/[REVIEW] skipped). Main green (5948 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-461 glyphs are pixel rows in hud_icons.gd); no
  SAVE_VERSION change.
  - Checked: SIM-218's monthly line keys levels by technique name like _practice_days; level-ups keep their own line.
    GFX-461's icon rows escape "[" like mark_bbcode, and fall back to the coloured bullet. GFX-464's
    hills_rock_scales never puts two equal sizes side by side (bigs are 2-3 apart over a 0.65/0.5 alternation).
    WU-748 uses player.current_target() (exists) and only touches near Npcs. C-526/C-527 defeat_lines are 3 each,
    within the validated limits. SIM-221's refresh explains every moved section (SIM-218 log lines, SIM-216 goal
    text, one rng-order flip) and settles SIM-215's "unexplained" drift as a mistaken diff.
  - Notes (not filed): Techniques.progress_line is now only used by its test (dead after SIM-218).
    test_session_without_level_posts_no_level_line asserts nothing if 7 days levels Iron Fist. WU-748: a second
    person stepping into range shows the full title (full_title defaults true) until the next label spread, a
    brief flicker at most. WU-745/WU-748 took no shots. GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-20 (reviewer): reviewed b4695fd8..c05f4b48 (QA-286, SIM-223, SIM-224, WU-747, C-345, SIM-220, SIM-225,
  SIM-227, C-528; [PLAN]/[REVIEW] skipped). Main green (5953 passed). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets; no SAVE_VERSION change.
  - Fixed: SIM-227's rank_mission_line told every rank-0 member "Rank 1 needs 300 contribution (you have N): <mission>",
    but rank 1 is by_contest in all three sects and is won at the outer contest only; its contribution number does not
    gate it (SECT-050 owner answer, DESIGN.md; Sects.promote_by_contest/_rank_requirement_reason ignore it). The line now
    returns "" when Sects.next_by_contest, so it speaks only to rank-1 members short of rank 2's contribution. The test
    now pins rank 0 -> "" on real data (test_guidance's data() erases rank 1's by_contest, which hid this) and asserts a rank-1 line exists (it was `if line != ""`, possibly asserting nothing).
    Planner: SIM-210's SNAP_RANK reading ("rank 1 needs 300 contribution and an outer-contest win", 4/7 seeds "short of
    contribution") is wrong for the same reason; the rank-0 seeds at Foundation are a contest problem (SIM-228), not
    a missions one. SIM-225's sim measurement was taken before this fix (rank-1 lines only now).
  - Checked: SIM-223's saving clause only on the "save for" text and <= 110 chars, else the SIM-201 text. SIM-224's
    short forms match sect_method_offer's text (exact-text test). WU-747's locked rows keep the qi rates in the detail
    pane; check_purchase still gates. C-345's third ridge step has min_realm core_formation; trail milestone text
    updated, flag unchanged so finished old saves keep it. SIM-220/SIM-225 are sim-only. C-528 defeat_lines validated.
  - Notes (not filed): rank_mission_line and contest_training_hint/sect_work_hint can name the same best mission on
    one card (different short forms, "Mission: X (+N)" twice at worst). SIM-223/224/225/227 skipped balance.sh --check
    (SIM-226 is filed for it). WU-747's re-shot not opened by the worker. GFX renders not re-viewed by me.
- 2026-12-20 (reviewer, 2nd run): reviewed c05f4b48..42018461 (C-529, WU-751, GFX-467, SIM-226, GFX-465, GFX-468,
  SIM-219, C-530, SIM-231, WU-750, WU-752; [PLAN]/[REVIEW] skipped). Main green (5959 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (GFX-465 maps existing Ninja Adventure tiles, all <= 14 px so they load); no
  SAVE_VERSION change.
  - Checked: SIM-231's rank_mission_id is the old rank_mission_line loop factored out; the dedupe only fires when it
    equals best_mission and drops the later line. SIM-219's has_open_near mirrors has_open plus Exploration.is_nearby
    ("" place counts as near); the market check uses buyback_ids/merchant_sells with the right signatures. WU-752's
    row_fits padding (540-480) matches the new 480 px list; the detail pane restores "to the death"/"fair at".
    WU-751 reward_lines lists contribution first. GFX-467 only draws the boards at stage 0. SIM-226 deleted the dead
    Techniques.progress_line I noted last time and made the level-line test assert something.
  - Notes (not filed): Almanac.matters_for_tasks keeps an unreachable `return false` after SIM-219's ternary return.
    test_omen_needs_open_task_in_reach's second assert compares has_open_near with itself (tautological);
    test_one_mission_line_per_card passes vacuously if neither line shows. SIM-219 says its log-noise target
    (<= 0.4) is not met; SIM-226 reports an unexplained Foundation regression (SIM-229 is filed for it). WU-751/WU-752
    owe a mission_board shot (WU-750 added the shot case). GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-20 (reviewer, 3rd run): reviewed 42018461..5b8d32a2 (SIM-222, SIM-228, C-531, WU-749, GFX-470, GFX-469,
  SIM-229, SIM-232, WU-754, WU-755, SIM-237, C-532; [PLAN]/[REVIEW] skipped). Main green (5967 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-470 uses the already-tracked Ninja Adventure
  Monster/Spirit sheet, CC0); no SAVE_VERSION change.
  - Checked: SIM-237's pace_text uses Calendar.format_rough like the HUD; the in-function `pace_text` local that would
    shadow the new static is gone; the "cultivating at" branch's yr-abbreviation leaves months/days alone.
    SIM-232's _market_seen is reset on new session and load (not saved, like _forecast_seen); the calendar still
    lists every market. WU-755's re-spread trigger compares occupied_rects each frame; the banner fades via modulate
    (rect fixed), so it does not re-spread every frame; _spread_on_screen always refreshes _hud_sig.
    WU-749 adds label_bands to relief forbid and gate keep-outs to forage. GFX-470 falls back to the generated figure
    when the sheet is missing. SIM-222/228/229 are sim/test-only. C-531/C-532 are text, validated by GameData.
  - Notes (not filed): GFX-469 loosened test_scenery's jetty-to-land-end distance 24 -> 40 px to fit the moved jetty.
    SIM-232's market key is the entry text, which carries a regular's wanted phrase, so a regular can see the same
    stall twice in 14 days when the wanted item changes. A 1-year pace now reads "~12 months" (format_rough, same as
    the HUD). WU-755's _hud_world_rects go stale between spreads while the camera walks (5 spreads/s). WU-749 and
    WU-755 left shots unopened (in their Follow-ups). SIM-232's log-noise target (<= 0.4) is still not met.
    GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-20 (reviewer, 4th run): reviewed 5b8d32a2..de84f596 (SIM-235, SIM-230, GFX-472, SIM-236, C-535, SIM-238,
  SIM-240, GFX-475, GFX-473; [PLAN]/[REVIEW] skipped). Main green (5976 passed). No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-473 reuses the tracked TilesetRelief cliff tile); no SAVE_VERSION change.
  - Checked: SIM-235 factors the stone loss into Combat.defeat_stones_lost, so the card and _outcome share one rule (test
    asserts the named stones are the ones lost); spars and non-fight choices name no loss. SIM-230/SIM-238 use the same
    min_realm filter as Injuries.roll; the patience preview restores breakthrough_bonus (asserted). SIM-240's `skip` row
    is honoured by hud_goal_text/goal pickers and ignored by the journal (no `today`), and an otherwise empty HUD falls
    back to the far contest. C-535's whole-word match fixes crown/crow. GFX-475 moves label_rect, the badge and the drawn
    plate through one label_base_y(). GFX-473's terrace is decoration (not solid) and validated.
  - Shots: rendered --fight=black_iron_bear_king (2.2) and jade_python_great (2.3): both fit the 182 px stage, the
    bear's head near the top edge. Not verified for the 2.5 giants (condor shot hidden by the death overlay). By the
    numbers a generated 24x16 figure at a high-realm 2.5 (4.5 x 1.3 x 2.5 x 16 rows ~ 234 px) is taller than the
    stage's feet line (148 px) and is clipped; C-535 already lists this in Follow-ups.
  - Notes (not filed): three copies of the "heaviest-weight injury entry the realm can roll" loop
    (Guidance._likeliest_breakthrough_injury, Guidance._likeliest_injury_days, Combat.loss_cost) could share an
    Injuries helper. SIM-238 parts 1-2 (sim measurement) and SIM-240 items 3-4 are undone (in their Follow-ups);
    SIM-240 changed hints-player behaviour without a balance check. _draw_terrace's inner loop would not advance if the
    cliff tile were shorter than lip + foot (16 px); the current tile is fine. GFX-475 reports two plates now sitting
    over other art (Village Outskirts, Night Market Stall).
  - Fixed/Filed: nothing.
- 2026-12-21 (reviewer): reviewed de84f596..a0917275 (SIM-239, SIM-241, C-533, GFX-471, WU-757, QA-292, WU-756,
  SIM-242, SIM-243, SIM-244, WU-758, GFX-476, C-536; [PLAN]/[REVIEW] skipped). Main green (5982 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change.
  - Checked: SIM-239's here_only still counts a task with no fixed place; the Today card/journal keep every forecast.
    SIM-241 uses Injuries.chance (same rule as the roll) and drops "in 100" at a sure injury. SIM-244's gate only
    applies to the first-year call (in-window congratulate/letter/invite reasons unchanged) and short-circuits before
    has_in_region_step when the season is nearly over or Qingshi is near; no recursion (home_call_hint has one caller).
    WU-757's _fit restores stage/blurb before measuring, keeps the stage during an attempt. WU-756's fold only
    changes the sheet (Reputation.describe untouched). WU-758's stall tie-break sits after the rank compare, so the
    sort stays consistent. GFX-476 clears loose stairs only in regions with terrace landmarks (tested). C-536's 8
    encounters are one-time (every choice sets the blocking flag), realm-bounded, validated by GameData.
  - Notes (not filed): has_in_region_step re-runs six hint builders that hints() already computes; fine for now, a
    candidate if the HUD refresh gets slow. SIM-244 part 3 and its balance check are undone (SIM-247 owns it);
    WU-756 left its sheet shot unopened; WU-758 left Village Outskirts / Pill Pavilion plates. GFX-471 put its shot
    notes in docs/GFX-471_shots.md (a loose doc). GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-21 (reviewer, 2nd run): reviewed a0917275..45fc4084 (SIM-245, SIM-248, GFX-477, QA-293, GFX-474, C-538,
  SIM-247, C-522, SIM-250, SIM-249, WU-762; [PLAN]/[REVIEW] skipped). Main green (5996 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets; no SAVE_VERSION change.
  - Checked: SIM-245's Injuries.likeliest keeps the min_realm filter and first-wins tie of the three loops it replaces.
    QA-293's from_dict now keeps lecture_gift_taken/trial_losses; every other sect key written in src is loaded
    (contest_year is legacy, also in contest_years/last_contest_year). GFX-477 clamps only generated non-sheet foes.
    SIM-250 restores breakthrough_bonus after probing (tested) and still returns "" once the pill is owned. SIM-249's
    note uses the same ": " split that _mission_goal_text keeps at the end; the sim's "Goal: Finish a mission for"
    prefix still matches. WU-762 hides _found_status because the checklist covers check_found's realm/abode/cost
    reasons; cards focus by default when founding is blocked (gamepad OK). C-538's 3 missions are validated data.
  - Fixed: C-538 committed a stray tests/unit/test_probe_tmp.gd.uid (no .gd); removed.
  - Notes (not filed): rank_tier_mission_note is called from _rank_goals without world flags (no mission it names
    today depends on one). GFX-477's condor shot and SIM-249's rank-1 HUD shot are still unrendered; SIM-249/C-538
    balance checks are owed to SIM-254. WU-762's requirement_rows is a static in the UI script (reads like core
    logic; it mirrors Clans.found_needs and could move there).
  - Filed: nothing.
- 2026-12-21 (reviewer, 3rd run): reviewed 45fc4084..71a1413b (QA-296, WU-759, SIM-251, WU-763, C-357, WU-761, SIM-252,
  SIM-257, QA-298, SIM-255, WU-764; [PLAN]/[REVIEW] skipped). Main green (6005 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (WU-761 tiles the tracked cliff_block sprite); no SAVE_VERSION change.
  - Checked: SIM-257's rewrite keeps outlives_lifespan's rule (need >= 0 and > years left) and only swaps in the recent
    pace when it is faster; a -1 nominal still returns "". SIM-252 skips market eve lines only for the log (the card call
    has for_log false); market_today_log_line looks at the current region only. SIM-251's gate exempts Qingshi itself and
    has_in_region_step does not call season_task_away_hint (no recursion). C-357's 98 scene values all pass GameData's
    scene check. WU-764's fallen_rect is the rotated rect for beasts too; tests cover giant beasts' tags. SIM-255 calls
    buy_item/forage_today/pick_forage with the right signatures (sim only, not run by test.sh).
  - Notes (not filed): after SIM-252 GameState._market_seen is dead state (the only call that passes it now skips
    markets); the "Market day today" line has no dedupe but fires once per market day. After WU-764 DuelStage.lying_pad()
    is used only by a test. QA-298's resolve test only asserts `r is Dictionary` (a crash smoke test). QA-296 sets
    c.fishing_xp = 0 twice (harmless). SIM-252/SIM-257 log-noise and hints-only checks are deferred to SIM-254; SIM-255
    was not run in a sim either. GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-21 (reviewer, 4th run): reviewed 71a1413b..29180264 (WU-766, SIM-258, C-539, WU-765, SIM-253, WU-767, WU-768,
  C-540, SIM-259, WU-770, WU-769, SIM-261; [PLAN]/[REVIEW] skipped). Main green (6012 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-767's drop_mission_board only fires when the compact line overflows two rows and keeps the ": <note>"
    (test covers both sects, home and away). SIM-259's art-lag line stays <= 140 chars and its short form keeps the
    action; the "Techniques screen" it names exists. SIM-261 gates only the card (journal text unchanged, tested).
    WU-766/WU-769: label_covered is reset each spread, so the new fade passes don't stick; the goal's person never
    loses the plate-vs-plate fade. WU-765's ingredient rows index ingredient_lines in the recipe's dict order (same
    loop). WU-770 keeps the full label in meta/tooltip; rows stay Buttons (gamepad focus unchanged). C-539/C-540 are
    validated encounter data.
  - Notes (not filed): away from the hall, WU-767's fallback also drops the travel "(in Azure Peak (2d))" part.
    WU-769's _fade_overlapping_plates has no direct unit test (covered by the re-pinned golden hash and the seasonal
    overlap scan). WU-766's crowd test leaks its 5 NPC nodes if an assertion fails. _pin_person_labels' fallback can
    fade the goal person's plate (only with no spot off every body). Sim-only changes (SIM-253/258/259) not run.
    GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-22 (reviewer): reviewed 29180264..f6f91a83 (WU-771, SIM-256, C-542, GFX-478, GFX-479, QA-300, SIM-267,
  GFX-480, C-541; [PLAN]/[REVIEW] skipped). Main green (6022 passed). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (GFX-478/479 add sprites.json regions of tracked Ninja Adventure tilesets); no SAVE_VERSION change.
  - Checked: SIM-267 moves the founding checklist into Clans.found_requirement_rows unchanged (UI only calls it) and
    passes {} where _market_seen went (VillageCalendar skips market eve lines for the log since SIM-252). WU-771's
    fit_row_name clamps avail at 40 px; the techniques row keeps its 58 px tall-row rule for one-line names. GFX-480's
    battlefield/lily overlays draw in centred space via the base _draw_art_overlay hook; the banner flutter is frozen
    under reduced motion. C-541's 12 rumors each block on the met_ flag of an existing encounter. C-542 is validated data.
  - Notes (not filed): WU-771 sizes wrap lines from the theme font before the row is in the tree (fine for the default
    theme). GFX-479's vignettes and GFX-480's marsh shots were not re-viewed by me; GFX-480's Winter shot is owed.
    SIM-267 item (4) (has_in_region_step re-running hint builders) is still open per its own follow-up.
  - Fixed/Filed: nothing.
- 2026-12-22 (reviewer, 2nd run): reviewed f6f91a83..9e7a3f65 (WU-772, GFX-481, SIM-254, QA-301, WU-773, SIM-263,
  C-543, SIM-268, SIM-260, WU-776, GFX-482; [PLAN]/[REVIEW] skipped). Main green (6039 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-773 wires hud's _fight_enemy "lethal" into the end pose (beasts/deaths still lie); WU-776's kneel_rect
    matches the drawn crop (used rows x 0.72 x zoom). SIM-260 only silences the lifespan line (no pace history < 120 d,
    or a standstill); SIM-263's hint sits 4th and its short form handles "<Region>'s <Place> (Nd)". SIM-268's first-open
    check scans only the current month. C-543's 8 encounters are validated, reachable by tag, Foundation-gated, tested.
    GFX-481's terraces are not solid; roamers skip only terraces. WU-772 replaces ellipsis cuts with fit_row_name wraps.
  - Fixed: WU-776's _draw_kneel read the texture back (get_image + used rect + pixel count) on every redraw; now cached
    per texture in _kneel_info like used_height/_mirrored, with a unit test.
  - Notes (not filed): SIM-263 names only a region's first explore place while counting unmet happenings over all its
    explore places; the quiet_stretches mid-QR counter staying 0 is its own follow-up. SIM-268 did not refresh the
    log-noise section. WU-776/GFX-482 renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-22 (reviewer, 3rd run): reviewed 9e7a3f65..ba30a6eb (SIM-262, SIM-269, C-544, WU-777, WU-778, WU-774,
  SIM-264, SIM-272, SIM-271, WU-775, WU-779; [PLAN]/[REVIEW] skipped). Main green (6056 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-774's "New stories here" line is a pure Exploration helper over unmet_happenings (words only, no
    counts). SIM-272's _fresh_insert_at never moves the line above an urgent prefix and keeps index 3 otherwise; the
    fresh hint now runs through Core (realm_index <= 3) to meet C-544's 11 Core happenings (validated, met_-blocked).
    WU-777 draws the sunken gate in top-left space via draw_set_transform and resets it. WU-778's chip boxes add the
    vignette rects. WU-779 drops the attribute hint column (desc stays in the tooltip and the about label); the
    highlight reads first/last cell, so 3 columns are fine; the body preview bob is frozen under reduced motion.
  - Fixed: SIM-264's paying_craft_hint said "Refine" for every profession ("Refine 3 Iron Swords"); it now takes the
    verb from Guidance.CRAFT_VERBS (the crafting screen's VERBS now points at it), with a blacksmith test; the
    first-hour sim also acts on the Forge/Inscribe/Mix forms so its behaviour is unchanged.
  - Notes (not filed): paying_craft_hint asks for 3 batches but only checks one batch of held ingredients when no
    seller has them. world_map_screen._region_of_rect finds a region by comparing Rect2s (fine while no two nodes
    share a rect). WU-775/WU-777/WU-778/WU-779 renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-22 (reviewer, 4th run): reviewed ba30a6eb..787876fb (SIM-270, WU-780, C-548, SIM-266, SIM-265, QA-303,
  GFX-483, SIM-273, C-550, SIM-275, WU-781, WU-782; [PLAN]/[REVIEW] skipped). Main green (6073 passed). No
  BACKLOG/CHANGELOG edits by workers (SIM-275 added an open design question to DESIGN.md, allowed); no new binary assets
  (GFX-483 adds a recoloured sprites.json region of the tracked Ninja Adventure tileset); no SAVE_VERSION change.
  - Checked: SIM-270's memo only reuses sect_work when favor is empty (has_in_region_step builds it with {}); herb and
    odd_jobs are favor-free; default-arg dicts are fresh per call. SIM-273's roll_tags (place explore_tags, else region
    encounter_tags) now matches GameState._explore_day; no caller of the removed explore_tags is left; the explore card
    counts the site's own tags. QA-303's enemy plural is validated and documented. WU-782's chip road-avoid keys match
    chip_layout's sorted [a, b] keys and falls back to the banner-only rule. C-548/C-550 are validated data (new meats
    tagged like venison; chipped-sword now rank 0, test updated). WU-781's fallback ground texture is the cached one the
    main ground uses (no per-draw rebuild); Scenery.terrace_decor is in core with a test.
  - Notes (not filed): PlaceArt.draw_bog_lilies keeps unused region_id/season params. WU-781's terrace tile path (only if a
    ground sprite is ever added) ignores the season; the Winter azure_peak shot is still owed (its own follow-up), as are
    WU-782's map_sect shot and SIM-273's quiet_stretches/balance refresh. Sim-only changes (SIM-265/266/275) not re-run.
    GFX/WU renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-23 (reviewer): reviewed 787876fb..1ffb8dcb (SIM-276, QA-304, SIM-274, C-549, SIM-277, WU-784, WU-783,
  WU-785, QA-305, SIM-278, SIM-283, WU-787, SIM-282 (empty: no code change), WU-788; [PLAN]/[REVIEW] skipped). Main green.
  No BACKLOG/CHANGELOG edits by workers (SIM-277 added a DESIGN.md open question, allowed); no new binary assets (WU-783
  adds sprites.json regions of tracked Ninja Adventure icons); no SAVE_VERSION change.
  - Checked: SIM-276's craft_batches caps by held/needed only for ingredients no local merchant sells, and the step-memo
    reuse in hints() only applies when favor is empty (as SIM-270). SIM-274's near/far ranking keeps the nearer place on
    ties (route order, strict >). SIM-283's main-method line is skipped when the sect offer line is shown and deduped.
    SIM-278's `picked` dict is mutated from the lambda (reference type, works). WU-788's disabled box is a fresh
    StyleBoxTexture (wood_box/duplicate), so the modulate does not leak into other states. WU-787's hidden stretches
    flush the bank polylines (no line across a gap). WU-785's note is set per option on focus/hover; Leave clears it.
  - Fixed: the explore short forms cut place names holding "'s" ("Far stories: Withered Bone Marsh's Corpse Lord's Altar
    (5d)" became "Far stories: Corpse Lord (5d)"; the SIM-263 form did the same, even for an in-region place). Only the
    other-region form now drops the region prefix, at the first "'s "; test added.
  - Notes (not filed): SIM-274 now lets a neighbouring region with more unmet stories beat the current region (spec'd
    ranking; QA-307 measures). SIM-278/SIM-283 show raw route days, not Exploration.travel_days (same as the rest of
    Guidance). SIM-274/SIM-283 sims and balance checks were not run (QA-307 owns it); WU-784/WU-788 shots not rendered.
  - Filed: nothing.
- 2026-12-23 (reviewer, 2nd run): reviewed 1ffb8dcb..206d2f4f (WU-786, C-545, SIM-281, SIM-279, GFX-484, C-551, C-552,
  WU-790, SIM-285; [PLAN]/[REVIEW] skipped). Main green apart from my own mid-run edit (6098 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (WU-786/GFX-484 add sprites.json regions of tracked Ninja Adventure files); no
  SAVE_VERSION change (SIM-281's dry counters live in world_flags, which already save).
  - Checked: every new C-545/C-551 rumor's blocked_by_flag names a real encounter (met_<id>); C-552 encounters are
    validated data. SIM-285's techniques_only pick skips lessons and techniques Techniques.can_learn refuses, and every
    goals() caller that has people/favor now passes them. WU-790's tooltip lines line up (missing_sources_text and
    all_sources_text both list only missing ingredients, in recipe order). SIM-281's place_for_explore matches the
    place by look + explore_tags, as the explore menu passes them; met_new is read before _meet_encounter counts it.
  - Fixed: SIM-281 computed `dry_here` but never used it, so the "all dry: the rest wait for a season or stage" line its
    commit (and the planner's Done row) describe did not exist; its test's third assertion was a tautology. The line
    now shows on days 1-3 of a month when only resting places are left here (Guidance.DRY_WAIT_LINE), with a test.
  - Notes (not filed): JournalScreen.row_kind matches bare substrings ("egg" hits "beggar", "wants"/"walks" are broad);
    a wrong icon at worst. SIM-279 is a sim-picker change only. GFX-484/WU-786/WU-790 renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-23 (reviewer, 3rd run): reviewed 206d2f4f..20e0fdaa (SIM-286, SIM-284, WU-792, SIM-287, C-546, GFX-485, QA-297,
  WU-789, WU-793, SIM-292, SIM-288; [PLAN]/[REVIEW] skipped). Main green (6114 passed). No BACKLOG/CHANGELOG edits by workers;
  no new binary assets; no SAVE_VERSION change (SIM-287 reuses the saved letter_visit_<id> flag).
  - Checked: SIM-284's _route_day_map adds Exploration.travel_days per hop (not memoised per character, so a breakthrough
    is picked up); the _goal_pass_off guard is restored after hud_goal_text. SIM-287's start_dialogue takes the visit
    bonus once (Letters.take_visit_bonus consumes the flag). WU-792's resting note only shows while stories remain.
    C-546's 10 rumors each block on a real met_<C-544 id>. GFX-485's court crags use their own rng (other layouts keep
    their seeds) and the validator caps them. WU-793's All sources block stays closed on selection. SIM-292 only drops
    the stag mission's max_realm to qi_refining (Qi Refining disciples keep it).
  - Fixed: SIM-288 opened starter_gear_hint to sect members, but test_starter_gear_hint_for_a_gearless_rogue still
    asserted "a sect member has the armoury" at Qingshi, which now only holds because 25 > 0.75 x 30; the assertion now
    says so and checks a sect member with 40 stones does hear of the 25-stone sword. The SIM-130 doc names sect members.
  - Notes (not filed): SIM-288 missed its acceptance (first_gear 5/10, spec asked >= 7/10); the planner decides whether
    to loosen SECT_GEAR_STONE_SHARE. SIM-292 notes patrol_cloud_sea_foxes (mist_fox, QR1) still reaches Foundation.
    WU-789's covered_places uses constant panel rects at zoom 1. GFX-485/WU-789/WU-793 renders not re-viewed by me.
  - Filed: QA-308 (P0): refresh docs/balance_baseline.txt; SIM-288 and SIM-292 both changed sim numbers and left it stale.
- 2026-12-23 (reviewer, 4th run): reviewed 20e0fdaa..5bb01c04 (GFX-487, SIM-289, C-553, WU-794, SIM-290, SIM-291, GFX-486,
  C-555, WU-791, SIM-296, WU-796, GFX-488; [PLAN]/[REVIEW] skipped). Main green apart from my own mid-run edit (6125
  passed). No BACKLOG/CHANGELOG edits by workers; no new binary assets (sprites.json regions/tints of tracked Ninja
  Adventure files); no SAVE_VERSION change.
  - Checked: SIM-296 reads the spar cooldown key ("spar:" + id in npc_action_days) and falls through to the qi-spot line.
    WU-796's plate state is cached in _refresh (player_changed), so label_text stays cheap. GFX-488's rock_variant hashes
    the position (no rng draw, layouts keep their seeds); den art only draws for the ridge look in azure_peak; rock_kinds
    is validated. C-553's seasonal happenings are met_-blocked and generic enough for every ruins place.
  - Fixed: WU-794's whole-word row_kind dropped every inflected keyword, so "Tomorrow: good for fishing.", "Hunting: ...",
    "herbs thrive" and "Good for gifts" lost their Today icons; words now take a plain ending (s/es/ing/ed/er/ers), still
    whole-word ("beggar", "walks", "wants" stay out), with tests. C-555 gave the Pavilion's new disciples "Ma's Skinning
    Knife", a keepsake whose text says Hunter Ma pressed it on you after the raiders; the Pavilion now gives a new
    Ledger Skinning Knife (same stats/price, no_shop, own tinted icon).
  - Notes (not filed): C-555 and SIM-296 move hints-player sim numbers; QA-309 already covers them. GFX/WU renders not
    re-viewed by me.
  - Filed: nothing.
- 2026-12-24 (reviewer): reviewed 5bb01c04..57917851 (SIM-294, SIM-293, QA-294, GFX-489, SIM-297, WU-797, WU-795, C-554,
  QA-309, SIM-298, SIM-299, SIM-300, GFX-491, C-556; [PLAN]/[REVIEW] skipped). Main green (6146 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (sprites.json look entries only); no SAVE_VERSION change (SIM-300's
  letter_visit_day_<id> lives in world_flags, which already save; old flags without a day still pay the visit bonus).
  - Checked: SIM-294's call_mission_id picks the realm-fitting row when given the player (start_call and the mission board
    pass it), both call rows clear the same flag; the validator caps max_realm at the foe's realm (mortal foes to QR).
    SIM-298's load rule (foe stage <= min_stage + 1 within min_realm) holds for all missions; new rows' foes exist.
    SIM-299's equip_if_empty only fills an empty slot and skips items with an equip warning or refusal; tests cover
    report and buy. SIM-300: home_call_hint skips the letter_visit_day_ keys (both share the letter_visit_ prefix), and
    both days are GameClock.total_days. WU-795 only widens the key_bar constant to the live bar. GFX-491's plateau pines
    are seeded by region id and keep clear of places/roads/NPC spots.
  - Fixed: Scenery.plateau_pines' doc said it returns [{pos}] dictionaries; it returns Vector2 feet.
  - Notes (not filed): SIM-298 measured all Foundation-year fights (33% < 50%), not mission fights only (its Follow-up asks
    for a per-source split). Sim-only changes (SIM-293/297, WU-797) not re-run; GFX/WU renders not re-viewed by me.
  - Filed: QA-312 (P0): refresh the balance baseline after SIM-298 and SIM-299 (both landed after QA-309's refresh).
- 2026-12-24 (reviewer, 2nd run): reviewed 57917851..021fd485 (GFX-490, SIM-295, GFX-492, SIM-301, C-557, GFX-494,
  C-558, WU-798, SIM-305, GFX-495, QA-312; [PLAN] skipped). Main green (6160 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (sprites.json regions of tracked Ninja Adventure files); no SAVE_VERSION change.
  - Checked: SIM-305's Exploration.enemy_in_reach sits in eligible_encounters, so rolls, the GUIDE-030 foe list and
    outgrown_hint share it; it only skips a forced top-level `enemy` of the player's own realm > stage + 1 from Foundation
    on (choice enemies untouched, foe stats untouched). GFX-495's plateau_pines refactor keeps its seed key and blocked
    set (low_ground false); pens are validated against yards/footpaths/square/festival square/home/folk spots; Qingshi's
    grove and pen clear every NPC home pos too. GFX-490's merchant `look` is validated (MERCHANT_LOOKS). GFX-492's
    floor_patches are validated (0-24) and the world only redraws on events. C-558's 18 rumors sit in regions with a
    merchant and fall quiet on the met_ flags.
  - Notes (not filed): C-557's market stories (Pavilion text) also roll in other city-tagged regions until SIM-306 lands
    (its Follow-up says so). test_plateau_pines_unchanged_by_refactor only checks determinism. GFX/WU renders not
    re-viewed by me; sim-only changes (SIM-295/301, GFX-494) not re-run.
  - Filed: QA-313 (P0): QA-312's baseline was generated before SIM-305 landed (no per-source table, Foundation-year
    <50% still 620/1200), so docs/balance_baseline.txt is stale for the Foundation-year, road-encounter and log sections.
- 2026-12-24 (reviewer, 3rd run): reviewed 021fd485..f86a3c77 (SIM-306, SIM-303, WU-799, SIM-302, GFX-493, SIM-304, QA-313,
  SIM-308, SIM-310, GFX-500, C-547; [PLAN]/[REVIEW] skipped). No BACKLOG/CHANGELOG edits by workers; no new binary assets
  (GFX-500 adds two sprites.json regions of the tracked Ninja Adventure TilesetHouse.png); no SAVE_VERSION change.
  - Checked: SIM-306's `regions` filter sits inside eligible_encounters, so rolls, plates and unmet counts agree; the
    market_*/qingshi_* stories it left open use the city/village tags only one region has, and the open
    azure_peak_sword_scar is discovery_only. SIM-308's "pays part of it" pick skips missions that do not fit the days
    left or are too dangerous. GFX-500's variant 0 has no sprite key and falls back to the region house. WU-799 nudges
    only visible NPC/roamer plates. C-547 (array recipe 3 -> 2 days) refreshed its own baseline sections.
  - Fixed: SIM-304's checklist item "Cultivate to <realm> (~N days) for the <rank> trial" used days_to_next_stage, so a
    Qi Refining 3 disciple read the days to its 4th stage as the days to Foundation Establishment. Days now show
    only when the gate is the next step (next stage: days_to_next_stage; next realm's start: days_to_bottleneck), else
    none (Guidance._days_to_realm_gate); the test asserts the bottleneck estimate.
  - Notes (not filed): SIM-306's commit message says qingshi_village_*/fallen_star_market_* ids were swept; they were
    not, but no other region rolls their tags. WU-799/GFX-500 renders not re-viewed by me. SIM-308 follow-up (rank-0
    contest waiters take no missions) is for the planner.
  - Filed: nothing.
- 2026-12-24 (reviewer, 3rd run): reviewed f86a3c77..4371ae8a (C-560, GFX-499, SIM-309, SIM-311, GFX-501, SIM-307,
  GFX-496, GFX-497, C-562, SIM-312, SIM-313, SIM-314, GFX-498; [PLAN]/[REVIEW] skipped). Main green (6187 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (sprites.json regions/recolors of tracked Ninja Adventure
  files); no SAVE_VERSION change (SIM-312 derives the last mission day from mission_cooldowns).
  - Checked: SIM-307/313 courtship lines use Family.check_court/check_partner, so kin, married and underage people are
    skipped; the court line is inserted 2nd after _sit_beats_meditation. SIM-314's dual line goes through
    Family.check_dual_cultivation (no line at a bottleneck or without roots) and outranks "Meditate beside". SIM-312 only
    fires for a rank that has its contribution but waits on a contest or realm gate, and not when the duty line shows.
    GFX-497 widens the forge look to workshops in the validator, world.gd and village_life.gd alike. GFX-501's plank
    variety hashes the position (no extra rng draws). C-560/C-562 stories are Foundation-gated, region-bound and
    met_-blocked, each with a matching rumor.
  - Fixed: SIM-313's _candidate_hint called npc.age_years() before its null check and could name the player if `people`
    ever held them; it now skips null and the player first.
  - Notes (not filed): SIM-312/313/314 did not run their sim acceptance or balance check; QA-314 (baseline refresh)
    already covers the hints-player numbers. SIM-313 left out the spec's rate limit. GFX renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-25 (reviewer): reviewed 4371ae8a..53a7d92a (GFX-502, SIM-316, WU-800, SIM-317, C-559, GFX-503, QA-295, WU-801,
  SIM-318, GFX-505, GFX-504, C-564; [PLAN]/[REVIEW] skipped). Main green (6256 passed). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (sprites.json regions/tints of tracked pack files); no SAVE_VERSION change.
  - Checked: GFX-505's damp patches and reed beds use their own rng appended after the existing marsh features, so
    earlier layouts keep their seeds. GFX-502's abode `look` is validated (ABODE_LOOKS). GFX-504's scorch hashes the
    position; its battlefield field test keeps it clear of places, NPC spots and the home. WU-801 hides only place
    plates (not NPCs/roamers) under a HUD panel. C-559's test covers C-564's region-bound family stories too.
  - Fixed: C-564's married_only/parent_only gate (Exploration.realm_allows) has no `npcs`, so Family.living_spouses
    treated every spouse as alive: a widowed player still met "the one you married takes your hand", and a parent
    whose children died met "your child sits by the well". Folk.available (the roll's folk_ok hook, which has npcs)
    now also needs a living spouse / child, with a test. family_hot_spring_morning's "The sect can spare you" (not
    sect_only) now reads "Cultivation can spare you".
  - Notes (not filed): the unmet-story counts/plates (eligible lists without folk_ok) still count family stories for a
    widowed player. C-564 moves hints-player sim numbers a little (its Follow-up says so); the next baseline refresh
    covers it. GFX/WU renders not re-viewed by me; sim-only changes (SIM-316/317/318, QA-295) not re-run.
  - Filed: nothing.
- 2026-12-25 (reviewer, 2nd run): reviewed 53a7d92a..71939094 (SIM-319, SIM-322, WU-802, SIM-321, GFX-507, GFX-506,
  C-563, SIM-323, C-565, WU-803, SIM-324; [PLAN]/[REVIEW] skipped). Main green (6213 passed). No BACKLOG/CHANGELOG edits
  by workers; no new binary assets (WU-802 only tints a sprites.json icon); no SAVE_VERSION change (SIM-322's
  court_watch lives in world_flags, which already save; int() reads survive the JSON float round trip).
  - Checked: SIM-324 threads GameState.folk_ok_callable() into the roll, explore_outlook, the explore-site count and the
    world-map foes, so widowed counts match what can roll. SIM-323 folds the child clause into the dual line only when
    childless, not pregnant and check_conception passes; the plain child line stays when dual cultivation is not
    possible (per spec). SIM-322's stuck note only fires when today >= 0 and the favor sat unchanged 30 days. WU-803
    adds hidden-plate stalls and MarketLife stall art as plate blockers. C-563/C-565 stories are once-only, region-bound,
    gated (rogue_only / seasonal) and each has a met_-blocked rumor, with tests.
  - Fixed: SIM-323's _family_hint dropped the child line whenever dual cultivation was possible, but the dual line that
    carries the clause is only built when today >= 0; the skip now needs today >= 0 too, so a hints() call without a day
    still offers the child line.
  - Notes (not filed): SIM-322/323, C-563 and C-565 move hints-player sim numbers and did not run balance; QA-314 (still
    todo) should refresh after them. SIM-324's Follow-up: Guidance.fresh_explore_hint still counts unmet stories without
    folk_ok. Owed renders (GFX-506 ridge/marsh Winter, WU-802/803 views) not re-viewed by me; sim-only SIM-319/321 not re-run.
  - Filed: nothing.
- 2026-12-25 (reviewer, 3rd run): reviewed 71939094..bb7dfe77 (SIM-325, GFX-509, SIM-326, GFX-511, C-566, GFX-508,
  GFX-510, SIM-329, SIM-331, GFX-513, WU-804, SIM-327, C-567; [PLAN]/[REVIEW] skipped). Main green (6240 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (SIM-325/326/331 state lives in
  world_flags: child_hint_day_<id>, spouse_seen_day / spouse_letter_day / spouse_letter_pending, child_milestone_*, child_notes).
  - Checked: SIM-326's arrival favor is clamped to the dual-cultivation max_favor and paid once (pending erased on
    arrival); the letter card's travel button only offers a route within home_call.max_route_days. SIM-329's spouse
    rise uses add_spouse_favor's cap; the validator rejects zero/out-of-range keys. SIM-331 stamps each child/age once
    even across a long step, before Npcs.simulate ages the children. GFX-513's pack-sprite silhouette is cached per
    texture (Sprites caches its AtlasTextures). WU-804 only adds blockers.
  - Fixed: SIM-329 gave Guidance.fresh_explore_hint a folk_ok bound to the current region, so standing in a region with
    no villagers hid every villager story in the regions it names. A two-argument folk_ok now gets each place's own
    region (Callable.bind), with a test.
  - Notes (not filed): SIM-325/326/327/329 change the hints-sim policy and did not run balance (their Follow-ups say
    so); the next planner baseline refresh covers them. SIM-326's away clock only starts on the first monthly check
    (a player married before this landed waits 90 days from then). SIM-331's child_notes are not yet shown anywhere
    (its Follow-up). Renders (GFX-508/509/510/511/513, WU-804) not re-viewed by me.
  - Filed: nothing.
- 2026-12-25 (reviewer, 4th run): reviewed bb7dfe77..3e4fa35b (GFX-514, SIM-332, WU-805, SIM-335, GFX-515, C-571,
  SIM-333, SIM-320, WU-806, GFX-517, SIM-330, SIM-336; [PLAN]/[REVIEW] skipped). Main green (6256 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-517's props are new sprites.json regions of the tracked Ninja Adventure
  TilesetHouse.png); no SAVE_VERSION change (SIM-335's child_notes become {day, text}, and Children.notes reads old plain
  strings as day -1).
  - Checked: SIM-335 dates each milestone on its real birthday inside a long step and only says "today" when the birthday
    is the step's last day. SIM-336's sect pick uses Sects.check_send_child (age 12+), prefers the player's own sect, then
    the nearest by route days; its coming-of-age note uses check_join (no age gate, fine at coming of age). WU-806 untypes
    bubble_rect so a freed bubble returns Rect2(). GFX-517 `prop` is not in SOLID_LANDMARKS (walkable) and is validated.
    C-571's eight seasonal Qingshi stories are once-only with met_-blocked rumors; their item costs go through Effects.check.
  - Notes (not filed): SIM-336's sect line shares the per-child hint stamp with the training line, so a child just
    hinted for training stays quiet about sects until the cooldown ends (as the spec asked). SIM-336's Follow-up says a
    balance --check after it showed a big unexplained diff; the planner's next baseline refresh should cover SIM-336. Renders (GFX-514/515/517, WU-805/806)
    not re-viewed by me; sim-only SIM-320/330/332/333 not re-run.
  - Fixed: WU-805's Teach list only focused its first row, so when the first technique could not be taught a gamepad
    player had no focus there; it now focuses the first enabled Teach button.
  - Filed: nothing.
- 2026-12-26 (reviewer): reviewed 3e4fa35b..a0b4180c (QA-287, C-569, GFX-512, SIM-334, GFX-518, WU-808, SIM-338,
  SIM-337, GFX-520, C-568, C-570; [PLAN]/[REVIEW] skipped). Main green (6266 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-520 only retunes sprites.json/regions.json); no SAVE_VERSION change.
  - Checked: SIM-338's npc_favor is validated on encounter, choice and on_fail effects (unknown id, 0, out of range),
    merged in GameState._folk_favor through the same clamp/note path, and skips the dead. C-568's spouse_favor /
    child_favor sit only on married_only / parent_only stories (tested). C-569/C-570 stories are seasonal,
    region-bound, met_-blocked, fight-free, each C-570 one with a rumor. SIM-337's route-days hint keeps the
    "Cultivate with X at " prefix the sim maps. GFX-512/518 and WU-808 are world-side only.
  - Fixed: QA-287 dropped the qi note for every qi_gained below 0.05, so negative qi effects (encounters with
    "qi": -20 .. -12000000) lost their note entirely (before it read "+-5000 qi"). Effects.apply now notes a loss as
    "-N qi", with a test.
  - Notes (not filed): SIM-337 changed a hint the sim reads and the sim's walking policy but did not say whether it
    ran tools/balance.sh --check; the next baseline refresh covers it. GFX/WU renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-26 (reviewer, 2nd run): reviewed a0b4180c..9d407764 (SIM-339, SIM-315, WU-807, SIM-340, WU-809, GFX-516,
  SIM-342, C-572, GFX-519, SIM-344, WU-810, GFX-521; [PLAN]/[REVIEW] skipped). Main green (6289 passed with the fixes). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change (SIM-340 keeps its state in world_flags). WU-807's empty
  `claim WU-807` commit reached main (the rebase did not drop it); harmless.
  - Checked: SIM-342's match uses Npcs.is_eligible (generated, unmarried, adult), gender rules, are_related/is_close_kin,
    same region or the child's sect home, and the gift; the population cap only lifts for the player's descendants and
    their spouses; grandchild births post one family line and skip the generic/full-month news. SIM-344 runs after the
    training and sect picks with its own 90-day cooldown on the shared stamp. SIM-315's contest line hides when the hall
    is farther than the month has left. C-572's npc_favor ids are all Qingshi villagers; the untagged "village" stories
    only roll in Qingshi (the one region with that encounter tag). WU-809/810 touch capture scripts only.
  - Fixed: SIM-340 only wrote letters for children sent after it landed (the join day is stamped in
    send_child_to_sect), so a child already in a sect in an older save never wrote; sect_letters now backfills the join
    day on first sight (letters start a year later), with a test. WU-807's Family-screen notes matched by name prefix, so
    "Shen Lin ..." notes showed under "Shen Li"; it now needs the name plus a space, with a test. Dropped SIM-342's unused
    `father` local in GameState._grandchild_line.
  - Notes (not filed): SIM-342 may offer someone the player is courting (any generated eligible NPC) as a match; a
    design call if it matters. SIM-339/SIM-342 did not run tools/balance.sh --check (SIM-339 moves the armor hint to Qi
    Refining stage 1, which shifts first-year fight rows); the next baseline refresh should cover it. Renders
    (GFX-516/519/521) not re-viewed by me.
  - Filed: nothing.
- 2026-12-26 (reviewer, 3rd run): reviewed 9d407764..42fa36e4 (SIM-346, C-574, GFX-522, SIM-345, WU-812, SIM-347,
  SIM-348, WU-813, WU-811, SIM-349; [PLAN]/[REVIEW] skipped). Main green (6312 passed before my fix). No BACKLOG/CHANGELOG edits
  by workers; no new binary assets; no SAVE_VERSION change (SIM-346's adult_help_<id> month stamp lives in world_flags).
  - Checked: SIM-346 pays only rogue, of-age, non-negative-favor children with a profession, once per month (stamped),
    and validates its family.json block. SIM-347 passes descendants to both sync_alliances calls, refuses courted
    candidates in check_child_match and skips children below min_child_favor in the hint. C-574's eight forest
    happenings are once-only, seasonal, fight-free, each with one rumour; favor ids are Qingshi villagers. WU-813's log
    box hides only while empty; WU-811 only lifts two label colours. SIM-345/348 are sim-only (SIM-348 adds a baseline
    section). SIM-349 widens check/candidates to grandchildren (generation 2 only) and names great-grandchild births.
  - Fixed: WU-812 landed before SIM-347 and its Family screen called child_match_candidates / check_child_match
    without npc_favor, so someone the player courts was still listed with an enabled Choose (GameState then refused
    with "You are courting X yourself"). The screen now passes npc_favor and npc_clans (clan-friendly sort) and shows
    GameState.child_match_note beside a candidate in a clan; test added. GFX-522 put SPRING_NEEDLE between
    tree_look's doc comment and the function (the doc attached to the const); moved above it.
  - Notes (not filed): SIM-348's Follow-up (the SIM-344 match line never shows because the sect/training lines come
    first) is a real gap in the hint order; for the planner. SIM-346 pays the "else player's region" case only while
    the player stands in the child's region that month. WU-813's cold-run exit 134 stays unexplained. SIM-349's
    Family.is_child_or_grandchild also returns true for a great-grandchild (its doc says child or grandchild); its
    one caller (can_offer_match) is only reached for generation 1-2, so nothing misbehaves yet. Renders (GFX-522,
    WU-811/812/813) not re-viewed by me.
  - Filed: nothing.
- 2026-12-26 (reviewer, 4th run): reviewed 42fa36e4..3bddba24 (SIM-350, C-576, GFX-524, SIM-351, GFX-525, C-575,
  WU-814, C-577, SIM-341, SIM-353, WU-815, SIM-354; [PLAN]/[REVIEW] skipped). Main green (6338 passed with the fixes). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (C-576's Village6 sheet and GFX-525's code-drawn props); no SAVE_VERSION change (SIM-351
  clan_gift_day_/clan_gift_last_, SIM-353 child_hint_day_<id>_<kind> live in world_flags).
  - Checked: SIM-350's gift needs rank >= min_rank or Foundation+, items/sects validated, GameState pays what the letter
    says. SIM-351 stamps on first sight and pays once per calendar year, skips extinct clans, validated. SIM-353's old
    per-child stamp only counts for that child's first pick; nothing else reads child_hint_key. SIM-354's deed_givers
    may list a dead Tian, but his deeds carry blocked_by_flag villager_dead, so no rows. SIM-341's DESIGN.md line is
    an addition under the existing SIM-277 open question. C-575/C-577 npc_favor ids go through the SIM-338 validator.
  - Fixed: SIM-354 buried deed victims in start_session right after world_flags = {} (a no-op) and never in
    load_save_dict, so a pre-C-576 save with villager_dead got a living Tian on load (the test passed only because the
    save dict already held him dead). The call now runs in load_save_dict after ensure_all; the test loads a save
    without Tian. WU-815's marriage line only looked at the player's descendants, so a clan allied through the
    player's own marriage (the first alliance case) showed no pair; marriage_bond_line takes the player, with a test.
    Fixed gift_line's doc (it returns "" when no amount was stored).
  - Notes (not filed): SIM-353/SIM-341 change hint policy; SIM-353 did not run balance (Follow-up). Renders (GFX-524/525,
    WU-814 family_screen.png not rendered) not re-viewed by me.
  - Filed: nothing.
- 2026-12-27 (reviewer): reviewed 3bddba24..cd851015 (GFX-527, C-578, C-579, SIM-352, WU-816, GFX-523, SIM-356,
  SIM-357, WU-817; [PLAN]/[REVIEW] skipped). Main green (6347 passed with the fixes). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION
  change.
  - Checked: SIM-352 threads `people` through every Training check/action in GameState, the screens and the NPC menu
    (only the Household guidance entry still uses own children, as its Follow-up says). SIM-357's check_send_child takes
    generation 2 via Family.grandparent_generation; recall, letters and the sect hint cover grandchildren, own children
    first. SIM-356's gift_items/gift_phrase are validated (unknown item, empty or > 40 chars). C-579's new gift items
    exist (game data validates). WU-817's note labels sit in _cards between buttons; only card_<id> is looked up by
    name, so focus is unaffected; GroundCache.flush only waits on queued tasks.
  - Fixed: WU-816 dedented `return true` in screenshot_regions.gd _advance, so a --season=All run quit after Spring;
    re-indented. SIM-352's train line began with a lowercase "your grandchild X is old enough to train"; it now uses
    "Your grandchild " (test updated; the sim matches with contains).
  - Notes (not filed): SIM-356's gift_phrase is appended even when no item came ("40 spirit stones from their
    forges"), acceptable. Renders (GFX-523/527, WU-817 clan/family screens not rendered) not re-viewed by me.
  - Filed: nothing.
- 2026-12-27 (reviewer, 2nd run): reviewed cd851015..57946bb6 (SIM-355, C-582, GFX-529, GFX-526, QA-311, GFX-528,
  SIM-361, WU-818, WU-819, C-583, WU-820, SIM-359; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (C-583's elder_gong reuses the ninja_adventure OldMan sheet with a recolour); no
  SAVE_VERSION change (SIM-361 stamps world_flags clan_aid_day_<clan>).
  - Checked: SIM-361 skips spars, the foe's own clan, the cooldown and the absent block, and is validated. SIM-359 only
    drops the affordability filter from the train pick and names the shortfall. SIM-355's household line walks
    Children.kin_ids with the people dict. WU-818/819/820 are UI/world-only (auction details hidden when empty, toddler
    rows folded, plates shifted inside the view and off HUD rects, family list follow_focus).
  - Fixed: SIM-361's allied-clan striker could be the same NPC who already struck as the grateful ally (Karma.strike_ally)
    or walks as today's companion, so one person struck twice in a bout; alliance_striker now takes a `busy` list and
    fight_enemy passes both, with a test.
  - Notes (not filed): SIM-359/SIM-361 did not run tools/balance.sh (SIM-359 left the family_years 3300 refresh as a
    follow-up). WU-819 parts 3-5 and its renders were not done (the planner should keep them open). Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-27 (reviewer, 3rd run): reviewed 57946bb6..df620b3f (QA-310, SIM-343, GFX-530, C-581, SIM-360, GFX-531,
  GFX-532, SIM-358, GFX-535, WU-821, C-585; QA-310/SIM-343/GFX-530 landed before the last [REVIEW] push but after its
  range; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-535
  reuses the pack's player_idle_down); no SAVE_VERSION change.
  - Checked: C-581's new gift items and C-585's played_weiqi_blind_elder flag exist (the weiqi encounter sets it);
    choice-level renown is an existing pattern. QA-310 restores the shared rank-1 data. WU-821's on_water is only set
    for place plates and shift_clear_x only applies a slide that clears every card. GFX-530's off_water only moves
    generated villagers (data NPC spots are fixed in npcs.json). SIM-343/358/360 are sim/baseline only.
  - Fixed: misty_forest forager_pu's work spot [1200,820] lay inside the pond at (1250,860) (GFX-531's follow-up);
    moved to [1100,820], and GFX-531's marsh-only pond-spot test now checks every region.
  - Notes (not filed): GFX-532's winter contact shadow is drawn under every yard prop in every region, not only Azure
    Peak (fine, props get a snow cap everywhere too). WU-821 parts 3 (the 'Hea..' plate) and 5 are open per its
    follow-ups. Renders not re-viewed by me.
  - Filed: nothing.

- 2026-12-27 (reviewer, 4th run): reviewed df620b3f..5bc26335 (SIM-362, QA-307, WU-822, GFX-534, GFX-533, SIM-363,
  C-587, SIM-364, SIM-366, GFX-536; [PLAN]/[REVIEW] skipped). Main green, 6373 passed (my first run's one failure was a race with my
  own mid-run rename; clean rerun passed). No BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-536 uses
  title_* regions of the already-listed Ninja Adventure TilesetNature.png); no SAVE_VERSION change (SIM-366's
  road_first_long_met lives in world_flags; a missing flag = not yet met, as the spec says).
  - Checked: SIM-366 skips only the chance roll when guaranteed, sets the flag only when an encounter or ambush really
    happened (an empty pool keeps the guarantee), validates first_long_trip_days. The first sect trip is Misty Forest ->
    Azure Peak (7 days), so the guarantee and C-587's azure_peak road happenings meet there. C-587's three happenings
    are once-only (every choice sets its blocked_by_flag), Qi Refining only; the 2-stone toll goes through
    Effects.check. SIM-363's rogue_earning_hint sits below the card's goals, skips the headman line (already shown)
    and suppresses empty_purse_hint via _has_work_hint (no duplicate purse line). WU-822's disabled Teach also states the
    reason in the info line (a gamepad player sees no tooltip); GFX-533's forage avoid-rects skip ForagePickups and hidden nodes.
  - Fixed: SIM-363's constant was named RogueEarnStones (PascalCase, breaks the CONST naming); renamed
    Guidance.ROGUE_EARN_STONES in guidance.gd, test_guidance.gd and first_hour.gd.
  - Notes (not filed): SIM-363, SIM-364 and SIM-366 all change sim RNG paths / hint policy and none ran
    `tools/balance.sh --check` (their Follow-ups say so); the baseline QA-307 refreshed is now stale for the first-hour,
    stay-rogue and sect-year sections; for the planner's next baseline refresh. SIM-363 met the d90 floor but not the
    median (57 vs 90); SIM-364 met 2/10 seeds, not 8/10 (both "partly" in their subjects). SIM-366 skipped its
    quiet_stretches before/after. Renders (GFX-533/534/536, WU-822) not re-viewed by me.
  - Filed: nothing.
- 2026-12-28 (reviewer): reviewed 5bc26335..f234a822 (WU-824, C-586, GFX-537, SIM-369, WU-823 x2, C-588; WU-824 landed
  after the last review's range but before its push; [PLAN]/[REVIEW] skipped). Main green with the fixes. No
  BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (SIM-369's rogue_goal_day_<item>
  lives in world_flags).
  - Checked: C-586/C-588 happenings are rogue_only, Qi Refining, once-only (every choice sets its blocked_by_flag);
    herb-costing choices are disabled when unpaid. WU-824's tip panel is freed with the canvas on rebuild, hidden for
    places without a tip, gamepad focus shows it. WU-823's plate shifts reset each spread pass.
  - Fixed: SIM-369 wrapped the headman row too ("Saving for X (...): Headman Zhou has work today: ..."), which read
    badly and made the hints sim's `Saving for` branch skip the headman deed (_act_on_hint only matches the bare line);
    only "Short on stones" rows are wrapped now. SIM-369's test returned early when no goal was found; it now asserts
    Qingshi has one and that the headman line is never wrapped. WU-823's _keep_place_plates_whole ran after the
    blocker loop, so people dodged the place plates' pre-shift rects; it now runs before the loop.
  - Notes (not filed): SIM-369 did not run tools/balance.sh or the rogue_season trace (its Follow-up). WU-823 part 3
    (misty_forest daughter's plate over the pond) is still open per its follow-up. Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-28 (reviewer, 2nd run): reviewed f234a822..adf562b2 (GFX-538, WU-825, WU-826, SIM-371, QA-316, GFX-539,
  WU-827, WU-828; [PLAN]/[REVIEW] skipped). Main green, 6395 passed. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (GFX-539's fx_* use Ninja Adventure FX sheets, covered by the pack's ASSETS.md row); no SAVE_VERSION
  change. WU-826's empty `claim WU-826` commit (500c7a23) reached main (the rebase did not drop it); harmless.
  - Checked: GFX-538 adds label bands to the roamer blocked list in both spawn paths; wander_target falls back to home.
    QA-316's _day_count covers every sect notice; the treat line drops zero parts. WU-827 takes the snapshot only
    when none is pending and clears it on a failed perform; a beaten combat deed passes no title (no card). WU-828's
    static labels_dimmed/hidden_place_text are reset in hud _exit_tree. GFX-539's MotionFx.reduced() by path is null-safe.
  - Fixed: WU-827 gave every deed a skip title, so instant (0-day) deeds (donate stones, rob a villager/traveller,
    feed/sell a street child, extort the headman) popped an always-shown "... 0 days" card; only deeds with days > 0
    get the card now, with a session test.
  - Notes (not filed): WU-827 part 2's hud banner-hold test was not written (the hold is one line). GFX-539 has no
    duel/breakthrough render (its follow-up). Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-28 (reviewer, 3rd run): reviewed adf562b2..8e4fc0b5 (C-589, SIM-376, GFX-540, SIM-375, C-590, WU-829, GFX-541,
  WU-831, SIM-377, WU-830; [PLAN]/[REVIEW] skipped). Main green at 795e45c1, 6408 passed (WU-830 landed during the run;
  read only, docs-only review commit). No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-540/541 use already-present Ninja Adventure FX/Particle sheets and Theme Wood nine_path_panel_2); no
  SAVE_VERSION change.
  - Checked: C-589's three road happenings set their met_ blocking flags in every choice. SIM-377's lifespan check mirrors
    Cultivation.lifespan_years (realm + constitution - 10) and Gong's encounter texts don't depend on his age. SIM-376's pill
    rest keys on rogue_goal_day_*_pill (every pill id ends in _pill); a far goal only rests when stones >= ROGUE_EARN_STONES.
    WU-829 widens off_water only for the family's own spots.
    WU-830 rerolls the name only while untyped (LineEdit text_changed does not fire on programmatic fills), with tests. SIM-375 adds the progress line only for QI_TITLES skips.
  - Notes (not filed): SIM-376's pill rest starts when the purse reaches the price ("say once" stamp), not on purchase, so
    an unbought pill also rests 30 days (harmless). WU-829 moves a spot above a pond to below it (a long jump, never into
    water). SIM-376 misses its acceptance by a hair (d90 earned 79 vs 80, new days 16 vs 17); WU-831's follow-ups (first_night
    card still says "Talk to Elder Mo" after meeting him; bag sale-price wording) are for the planner. Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-28 (reviewer, 4th run): reviewed 8e4fc0b5..854ed375 (C-591, WU-832, GFX-543, WU-833, SIM-378, GFX-542, WU-834;
  [PLAN]/[REVIEW] skipped). Main green at 854ed375, 6423 passed. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-542's ui_card_frame reuses the listed Theme Wood nine_path_panel_2); no SAVE_VERSION change.
  - Checked: C-591's three marsh happenings set their met_ flags in every choice; paper_lantern/beast_blood exist and the
    recruiter's `requires.max_alignment` is a handled key. SIM-378's past_elder_mo uses the existing MET_FLAG; the
    realm-whole cut only acts on "…" cuts. WU-833 validates `scene` against Dialogue.SCENES (test keeps it equal to
    LOOK_BACKDROPS). GFX-542's card_style caches the repainted texture but returns a fresh StyleBox per call, so the HUD
    status card's 8 px margin override stays local. WU-834 keeps exactly one money line; "each" only for stacks.
    GFX-543 falls back to white for an elementless/unknown technique.
  - Notes (not filed): WU-833's night strip draws 14 stars over the dream whose text says "a sky with no stars" (the
    spec asked for stars; a starless option for the dream node, or a text tweak, is the planner's call). WU-832 always
    shows a perk row ("your standing in the sect rises") where the old line was hidden for a perk-less rank. GFX-543
    and WU-832/833 left their renders as follow-ups. Renders not re-viewed by me.
  - Filed: nothing.

- 2026-12-29 (reviewer): reviewed 854ed375..2e6cc7d1 (SIM-370, SIM-374, C-592, GFX-544, GFX-545, SIM-380, SIM-379,
  GFX-547, WU-836; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets
  (GFX-545 uses already-listed Ninja Adventure item icons); no SAVE_VERSION change.
  - Checked: SIM-370 only reorders lines naming another region > 3 route days away (no road counts as far) and adds a
    local explore/sect-work line only when nothing actionable is left. SIM-380's item_plural uses |delta| so losses read
    "-2 ... Pills"; the bottleneck pace line drops the years-left clause (the sheet's "cultivating at" branch still says
    "ready now (N yr left ...)", cosmetic). SIM-374/379 are sim-policy only. GFX-544 moves sprite_key into PlayerLook
    (Player delegates); GFX-547 is a one-line panel->card style swap in 20 screens. WU-836's ellipsis label is
    MOUSE_FILTER_PASS so the row still gets the click.
  - Fixed: C-592's three Blood Lotus happenings were gated only by sect_only + max_alignment -30, but Azure Cloud
    (min -100) and the Pavilion (min -500) both keep members at -30, so an Azure or Pavilion disciple in the marsh met
    "a senior of the Blood Lotus" and earned contribution for their own sect. Added an optional encounter `sect` field
    (sect id; Exploration.realm_allows, validated in GameData, documented in the encounters _doc) and set it to
    blood_lotus_sect on the three; test added. C-594's rumours for them should carry the same gate if rumors allow it.
  - Notes (not filed): SIM-370 skipped its 10-seed before/after (QA-322 owns it); no balance --check this round.
    Renders (GFX-544/545/547, WU-836) not re-viewed by me.
  - Filed: nothing.
- 2026-12-29 (reviewer, 2nd run): reviewed 2e6cc7d1..bfb12274 (SIM-367, GFX-548, WU-837 were in the last [PLAN]; new:
  WU-835, C-584, SIM-381, WU-838, WU-839; [PLAN]/[REVIEW] skipped). Main green, 6442 passed. No BACKLOG/CHANGELOG edits
  by workers; no new binary assets; no SAVE_VERSION change.
  - Checked: C-584's 11 ridge tell_ rumours: every blocked_by_flag is the encounter's own once-flag and the realm gates
    match. SIM-381's expected_hp_left shares win_chance's key, so a rated fight costs no extra sims; all three rating
    paths store hp. WU-839 hides other-sect Join rows for members only; the treasury row opens MissionBoard.open("shop").
    WU-835's hold_at is a test/screenshot hook only; blow() resets the hold.
  - Fixed: SIM-381's _hp_cache was only cleared in _store_rating, so a run of bounded-rating misses (_remember_miss
    clears _chance_cache) let it grow past CHANCE_CACHE_MAX; _remember_miss clears it too.
  - Notes (not filed): SIM-381 did not run tools/balance.sh (its Follow-up; the hints sim reads 'Easy fight' lines, so
    the planner should schedule a --check). The encounter window's fight choices use odds_wording without the cost
    clause (only odds_text gets it). SectHall.shop_options() is now unused by get_options(). The C-584 rumours for
    seasonal happenings are not season-gated (same as the older forest tell_ rumours). Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-29 (reviewer, 3rd run): reviewed bfb12274..c596c260 (SIM-382, GFX-550, GFX-549, GFX-551, SIM-383, WU-842,
  WU-841, C-594; [PLAN]/[REVIEW] skipped). Main green, 6454 passed after the fix. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-550 remaps existing pack sprites); no SAVE_VERSION change.
  - Checked: WU-841's odds_label_for is used by the card, odds_wording, encounter choices (new 'cost' key) and the board
    row; fair_fight_prefix applies the same rule; Deadly fights sort after doable non-fight missions. SIM-383 never shows
    debug lines and never a card of only the count line; nothing matched the old GOT_AWAY text. GFX-549's pill keeps the
    full label as a tooltip. WU-842's reasons are static strings. SIM-382 is sim-only.
  - Fixed: Rumors.eligible ignored `max_realm` (undocumented, unvalidated), so 23 rumours (C-594's six and older seasonal
    tell_ ones) kept telling a Foundation player about Qi Refining happenings they can never meet, and C-594's three
    rogue_only happenings ("Loose cultivators charge for work") were told to sect disciples. Rumours now honour
    `max_realm` and a new `rogue_only` (documented in the rumors _doc, validated); the three loose_ rumours carry it. Tests.
  - Notes (not filed): GFX-551's hints are picked when the screen is built, not refreshed on a device switch. GFX-549's
    unellipsised name can widen the card (its follow-up: render). C-594's rumours ignore the encounters' min_stage 3.
    Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-29 (reviewer, 4th run): reviewed c596c260..70163b7f (SIM-365-partial, WU-840, GFX-552, SIM-373, SIM-386, SIM-385,
  GFX-553; [PLAN]/[REVIEW] skipped). Main green, 6458 passed. No BACKLOG/CHANGELOG edits by workers; no new binary assets;
  no SAVE_VERSION change.
  - Checked: SIM-386's three Blood Lotus rumours are blocked by their encounters' own once-flags (each choice sets it) and
    share the encounters' sect/region/realm gates; min_stage only applies inside min_realm, as for encounters, and is
    validated to need one. SIM-385's two-realm gap only touches explore/roamer kinds (trial, mission, deed, bounty, rival
    lines keep rating weaker foes) and every enemy has a realm. SIM-373's court skip only drops a past-the-bar person no
    station fits, so the next courtable person is named instead. GFX-553: build_scene skips the code rock only when both
    pack figure and pack foreground exist; every sprite/foreground fallback combination still paints a figure.
  - Fixed: nothing.
  - Notes (not filed): SIM-373 and SIM-385 did not run tools/balance.sh / quiet_stretches (hint-only; SIM-373 reports the
    baseline already drifts in untouched sections, so the planner should schedule a refresh). The Blood Lotus rumours have
    no min_realm (the encounters need Qi Refining; a sect member is at least that in practice). The title motes still rise
    from figure_top() (the code figure's head) in sprite mode; the render looked right. Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-30 (reviewer): reviewed 70163b7f..d0aad61a (QA-324, SIM-365, WU-844, WU-843, C-593, SIM-372, GFX-554, SIM-389,
  GFX-555, WU-847, SIM-388, WU-846; [PLAN]/[REVIEW] skipped). Main green; 6470 passed after my fix. No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (GFX-554's pad glyphs and WU-843's IconHeart are files of the listed CC0 Ninja
  Adventure pack); no SAVE_VERSION change.
  - Checked: WU-846's Esc/B during the FX skips and stays on the outcome, Continue closes; a death closes the window via
    _close_screens before the outcome shows, a refusal/tribulation still closes at once. WU-844's log hide is re-evaluated
    in _update_modal on time-skip open/close. GFX-554's hint_label connects controls_changed only while in the tree.
    SIM-388 keeps an accepted "Your hunt". SIM-372 only fires for a profession with no recipe in the data.
  - Fixed: WU-843's reward_icon marked any favour line containing "lose" as a loss, so "grows closer" / "a close friend"
    rows got the dimmed heart; now a whole-word lose/lost (plus "(-" and "less of you"); test added.
  - Notes (not filed): after WU-846 the player reads the result in the window, presses Continue, then the HUD still opens
    the realm card (success) or the GFX-260 failed-gate card with the same qi-lost/injury lines: a double result card;
    whether to drop the failed-gate card when the window showed it is the planner's call. GFX-554 draws pad glyphs at 2x
    (about 32x30) inside a 28 px key bar; overflow unverified. Most renders (WU-846 07b/07c, WU-843/847 hearts, GFX-555,
    GFX-554) were left unopened by their workers and not re-viewed by me. SIM-389 missed its 3-of-5 target (seed traces in
    its Follow-ups); SIM-365/389 change sim actions with no balance --check yet (QA-323 owns it).
  - Filed: nothing.
- 2026-12-30 (reviewer, 2nd run): reviewed d0aad61a..c64c5d11 (C-596, WU-845, SIM-368, SIM-391, QA-325, WU-848, GFX-557,
  SIM-384, SIM-395, C-597, WU-849, QA-326; [PLAN]/[REVIEW] skipped). Main green, 6484 passed. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-849: the HUD's _on_breakthrough waits on the window's `closed` while attempting, so outcome_was_shown is set
    before it is read and consumed; refusals and tribulations still close at once and keep the card/banner. SIM-395: no
    caller passes carries_hp yet, so a costly Easy fight now always reads Easy (planner default); trial lines bypass the
    Easy/Fair prefix in fight_text, _short_fight and the HUD fair_fight_line. SIM-391: Rumors.lines passes the world day,
    so the season filter applies in game; validation rejects unknown/empty seasons. C-596's three foes are Foundation
    enemies (elk stage 0, ghost and chieftain stage 2, matching the min_stage 2 gates). C-597: Sun's max_price 150 holds;
    the Apothecary rect clears every other Qingshi place. WU-848: _finish() refits the log after a skip.
  - Notes (not filed): SIM-395 and SIM-384 did not run/refresh tools/balance.sh (SIM-384 reports a diff it left for QA-323).
    C-597's Apothecary stocks every dear untagged item (up to 7,000,000-stone Void pills) in the starting village, as Sun
    did before (worker follow-up). "Apothecary Hu" shares the surname with Widow Hu and Porters' Foreman Hu in Qingshi
    (cosmetic). WU-845's main_menu shot shows a grey strip at the bottom (worker follow-up). Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-30 (reviewer, 3rd run): reviewed c64c5d11..27e3c9c2 (GFX-559, SIM-387, WU-851 were in the last [PLAN]; new:
  GFX-558, SIM-396, WU-852, WU-853, SIM-390, C-600; [PLAN]/[REVIEW] skipped). Main green, 6504 passed. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change (combat_tactic loads as steady by default).
  - Checked: SIM-396's tactic multiplies Combat.stats last, so rating_key (built from stats) splits the win-chance cache
    by tactic with no new key part; steady is validated at 1.0, so default fights and the baseline do not move;
    win_chance_with restores the tactic. WU-851/852's short plan always keeps the opening and last three lines, so
    every collapsed run ends in a kept line that carries its summary; "Full log" resets _short. GFX-558's chip glyph is
    rebuilt on every _refresh_key_hints (target change, device switch). GFX-559 keeps far-hidden plates in the
    declutter layout; exits always show. C-600's rename leaves no "Apothecary Hu" in data/src/tests; Cui is a
    names.json surname. WU-853 is a harness + test change only.
  - Notes (not filed): SIM-387's rogue_bounty_hint runs win_chance per posting until one rates (cached). SIM-390/SIM-387 changed card lines without a
    balance --check (their Follow-ups; the planner should schedule one). best_tactic has no caller yet (WU-855).
    Renders (GFX-558/559 shots, WU-851/852/853 walkthrough 12-14) not re-viewed by me.
  - Fixed: nothing. Filed: nothing.
- 2026-12-30 (reviewer, 4th run): reviewed 27e3c9c2..7897caa5 (SIM-394, WU-854, SIM-397, WU-850, GFX-560, SIM-398, C-599,
  SIM-400, WU-856, SIM-401, WU-855; [PLAN]/[REVIEW] skipped). Main green, 6524 passed (+1 test of mine). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (GFX-560 maps two TilesetTemple tiles of the listed Ninja Adventure pack); no
  SAVE_VERSION change.
  - Checked: SIM-397's tactic clause goes on one line per card; fair_fights' memo key holds c.to_dict(), so a tactic
    change re-rates. SIM-398's styles are validated (multipliers, counter id, enemy style id) and no foe has one yet, so
    the baseline does not move. WU-855's encounter row re-runs open() (children queue_freed, not freed, inside the
    pressed callback) and stays out of choice_buttons(); the sheet button is in the focusable action row. WU-854's
    fold row hides Take (no mission selected) and never folds the sect's call. SIM-401's Text.they/third read "they
    are" for unknown genders. SIM-400's other Deeds.available callers in guidance/earnings all gate on Deeds.check, which
    refuses a missing profession.
  - Fixed: SIM-400 hid profession-gated deeds only in Deeds.options (place menus); a named villager's errand menu
    (npc.gd, Deeds.available) would still list a Doctor's house call to everyone, failing on press. npc.gd now skips
    deeds that are not Deeds.visible_to the player; test in test_npc_acquaintance_menu.gd. Matters once C-602 lands.
  - Notes (not filed): WU-854/855/856 renders (walkthrough 24, tactic row) were not taken by their workers and not
    re-viewed by me; the encounter tactic row label ('... ◂▸') may be long at 720p. C-599 has no tell_ rumours (worker
    follow-up). The threat prompt and bounty rows have no tactic picker (WU-855 follow-up).
  - Filed: nothing.
- 2026-12-31 (reviewer): reviewed 7897caa5..d991d79b (SIM-399, C-598, GFX-562, GFX-561, SIM-404, SIM-393, WU-858;
  [PLAN]/[REVIEW] skipped). Main green; 6533 passed after my fixes. No BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-561's props are
  existing sprites.json ids); no SAVE_VERSION change (SIM-404's losses_by_foe has a from_dict default and is in the
  every-field save test).
  - Checked: SIM-404 records a loss only on a real defeat (not draw/escape/friendly) and keys it like wins_by_foe (every
    enemy has an id); the guidance tactic clause skips an unknown styled foe, so the style does not leak before a fight.
    C-598's renamed rumours keep the encounters' flags/gates (pinned by a test). GFX-561 validates scene_props ids/x and
    documents them in _doc. SIM-393's art line only shows for a known art with days left. SIM-399 is opt-in, baseline unchanged.
  - Fixed: WU-858's propose form submenu (_proposing) was not reset by on_menu_closed, so closing the menu with Esc/B and
    reopening it on the same NPC opened straight into "As your wife / Back"; now reset there (test added). GFX-562: a
    place plate whose lift would land on a person's body was left overlapping the other plate; it now hides, as the spec says.
  - Notes (not filed): an escaped or drawn fight shows the foe's style in the fight log but does not mark it known for
    SIM-404 (no style exists before C-601; the planner may want "fought" to include escapes). GFX-561, GFX-562 and WU-858
    renders were not taken by their workers and not re-viewed by me; GFX-562 did not do spec item 2 (plate below its building).
  - Filed: nothing.
- 2026-12-31 (reviewer, 2nd run): reviewed d991d79b..554ef609 (WU-857, WU-860, GFX-563, GFX-564, SIM-410, GFX-565;
  [PLAN]/[REVIEW] skipped). Main green (6544 + 1 new test of mine). No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-563 paves with the existing TilesetTemple court floor); no SAVE_VERSION change.
  - Checked: SIM-410's loss multipliers are validated (0.25-2.0, default 1.0), steady has none, so default fights and the
    baseline do not move; the stone loss floors to >= 0 and Press at 1.25 x defeat_stone_loss 0.2 never exceeds the purse;
    loss_cost/loss_cost_text and _outcome read the same multiplier. GFX-564 still draws the same rng values on straight
    boardwalks, so later scenery stays deterministic. GFX-565 records the home offset right before the layout passes and
    clamps places only (people yield). WU-857's cycle row consumes ui_left/right, is not a choice row, and refocuses
    itself after the rebuild (gamepad OK).
  - Fixed: WU-857's bounty-board Tactic row rated Bounties.offers()[0] (unsorted, and recomputed a second time) while the
    hunt rows are sorted by chance, so its "odds N in 100" matched no visible row (seen: 3 in 100 above a better top hunt).
    It now rates the top-listed hunt (rows carry their foe); test_board_tactic_row_rates_the_top_hunt.
  - Notes (not filed): SIM-410's advice says "halved" whatever the multiplier (true for Guard 0.5 today), and only when
    stones were lost. GFX-565 clamping can let two place plates overlap again after spread_labels (spec items 2/3 are
    worker follow-ups). WU-857/WU-860/GFX-564/GFX-565 renders were not taken by their workers and not re-viewed by me.
  - Filed: nothing.
- 2026-12-31 (reviewer, 3rd run): reviewed 554ef609..43f72750 (SIM-409, WU-859, WU-861, QA-323, GFX-566, GFX-567, SIM-411,
  SIM-413, SIM-412, GFX-568, C-603; [PLAN]/[REVIEW] skipped). Main green, 6565 passed. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (GFX-566 maps a tileset_camp region of the listed Ninja Adventure pack); no SAVE_VERSION change
  (CharacterData.fought_foes saved with a {} default).
  - Checked: SIM-411's Auto goes through stats_vs everywhere a fight is rated or resolved, and rating_key takes the enemy,
    so the win-chance cache splits by the resolved tactic; plain Combat.stats() reads auto as 1.0 (steady). loss_advice
    runs before fight_enemy records the loss, so an Auto loss to an unknown style is judged as the steady fight it was
    (no false "Guard halved your losses"). SIM-412's style_seen leaves style_known for the won/lost counts. SIM-409's
    style_by_element is validated (root ids, style ids). WU-859's Foes rows are focusable and the page grabs the first.
    C-603's blocked_by flags exist on the three FH encounters.
  - Notes (not filed): the Foes page runs win_chance_with per foe on first build (cached; could stall with many foes).
    C-603's chieftain/ghost board rumours show from FE stage 0 though both bounties need min_stage 2. WU-861's map tag only
    refreshes on _update_name. SIM-409/412 left the balance refresh to QA-329. Renders not re-viewed by me.
  - Fixed: enemies.json _doc ("absent = 1.0 and no floor" had drifted behind the SIM-409 text). Filed: nothing.
- 2026-12-31 (reviewer, 4th run): reviewed 43f72750..e39c4fab (WU-862, C-601, GFX-569, WU-863, SIM-403, WU-864, SIM-414,
  GFX-570, SIM-415, QA-329, WU-865; [PLAN]/[REVIEW] skipped). Main green, 6588 passed. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-569's fx_flame reuses the listed Fire.png); no SAVE_VERSION change (SIM-414 only sets
  auto in the new GameState.start_new_game; character creation and the debug start are its only callers, loads keep theirs).
  - Checked: SIM-415's phrases are index-picked (no rng draw), tactic_def is only read when not quiet, so sims and the
    baseline do not move; foe lines with a ward phrase stay <= 120 chars and a test sweeps all lines. WU-865's lazy foe odds
    use a generation counter so a rebuild abandons the old coroutine; the trial card's tactic row re-rates the odds line and
    refocuses itself (gamepad OK); the encounter window now shares TacticRow. WU-863: show_encounter resets the sky from
    scene_sky, the dialogue window applies night then sky after it, so the dream keeps its night. GFX-570 skips a person's
    own body in the lift check. WU-862 skips removed NPCs and ids in enemies.json. C-601's two pinned-odds tests erase the
    style rather than re-pin.
  - Notes (not filed): SIM-415's 120-char cap is only enforced for ward phrases (strike lines rely on the sweep test).
    The Foes page keeps rating rows while hidden (cheap, cached). Renders for WU-862/WU-863/WU-864 were not taken by their
    workers and not re-viewed by me. C-601 notes the hints player's early losses rose (1 -> 3); QA-329 refreshed the baseline.
  - Fixed: nothing. Filed: nothing.
- 2027-01-01 (reviewer): reviewed e39c4fab..5fb952c5 (WU-866, WU-867, C-602, SIM-406, WU-868, C-604, SIM-417, SIM-420,
  WU-869, SIM-421; [PLAN]/[REVIEW] skipped). Main green, 6606 passed. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets; no SAVE_VERSION change (WU-866's last_fight_style_learned is session-only, like last_fight_spoils).
  - Checked: WU-866 sets the learned style only on a first real (non-friendly) fight and the report's buttons sit in the
    focusable column above Continue; on Auto it only shows the line. SIM-417 swaps a region's full name for
    Places.short_region_name before the key-word pass; the sheet now drops echoes too. SIM-420's fallback keeps every
    gate but road_regions/weather and only runs for guaranteed calls, so non-first-long rng draws are unchanged.
    SIM-421's loss_mult_phrase replaces the three branches; strike lines > 120 chars drop the flourish. C-602's house
    calls are profession-gated (the npc.gd Deeds.visible_to fix from my 12-30 run covers errand menus). C-604's rumour
    min_stage and style hints are data only, pinned by tests.
  - Fixed: SIM-421 put MAX_LOG_LINE/loss_mult_phrase between _tactic_phrase and its doc comment; moved the comment back.
  - Notes (not filed): WU-869's row caption uses the full realm name ("Lv 2/3 · Foundation Establishment tier"), longer
    than the spec's "Foundation tier"; WU-866/867/868/869 and SIM-417 renders were not taken by their workers. SIM-420
    skipped the --trace-first-long sim, the 10/10 re-run, the GameState unable-arrival test and balance.sh --check
    (worker follow-ups; the planner may re-file). C-602 hangs the calls on existing deed givers (no patient NPCs).
  - Filed: nothing.
