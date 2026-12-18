# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: d1793dab

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
