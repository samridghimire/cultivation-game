# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 5c7ae422

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
