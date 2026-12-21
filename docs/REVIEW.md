# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: a0917275

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
