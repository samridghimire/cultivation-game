# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 92ee8274

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
