# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: d4e52df7

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
