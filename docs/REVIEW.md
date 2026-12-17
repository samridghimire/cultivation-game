# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 74053324

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
