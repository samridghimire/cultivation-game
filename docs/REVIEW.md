# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 5b8d32a2

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
