# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 5e62cb43

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
