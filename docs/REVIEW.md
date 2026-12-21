# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 29180264

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
