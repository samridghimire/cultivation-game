# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-19 07:10
- 9 landed since 01:10 (GFX-453, GFX-458, GFX-456, SIM-206, C-523, SIM-208, WU-741, SIM-207, GFX-457). Reviewer last at
  3b31c6d2 (green), P0 reviewer table empty. Claimed at run time: SIM-204, SIM-205, WU-740, C-520.
- Rival story: the curious policy already turns the rival friendly 77% of checkpoints and meets rival_shares_insight 12
  times, so the "proud 100%" was the default policy only; the bitter path is what no sim reaches (SIM-214).
- SIM-208's baseline refresh also absorbed C-523's skipped balance run; QA-290 step (3) confirms C-523 explains the
  hints-player first-hour moves.
- Planner shots (Qingshi day 1-3, HUD screens): GFX-456/458, WU-741, SIM-206 read right. New: GFX-459 (stray brown blocks,
  confetti, empty Outskirts card), WU-743 (bar text contrast, "Boar. (explore ...)" join), GFX-461 (map mark dots), WU-744
  (sheet scroll hint), SIM-212 (HUD stage line at the real pace), SIM-211 (almanac 13 posts a month).
- New: SIM-211/212 (spec), SIM-213, SIM-214; GFX-459, WU-743, GFX-460 (spec), GFX-461, WU-744; C-525.

## Planner 2026-12-19 01:10
- 12 landed since 19:10 (GFX-452, SIM-199, C-521, SIM-200, WU-739, GFX-455, QA-284, SIM-201, GFX-454, SIM-203, WU-738,
  SIM-202). Reviewer last at e337c960 (green), P0 reviewer table empty. Claimed at run time: SIM-204, GFX-453, C-520.
- The SIM-199 "typical_level vs combat_balance Lv 5" worry is a non-issue: both use 1+2*realm_index (Foundation is index 2,
  so Lv 5); WU-738's "Lv 2 of 3" example is a Qi Refining character. Noted on SIM-204.
- Planner shots (Qingshi day 1-3, HUD screens): goal wraps whole (WU-739), woods card grounded (GFX-455), Techniques and bounty
  board fine. New: GFX-456 (stage houses read as boars), GFX-458 (woods card soil band, white poles, no depth), WU-741 (hp
  numbers, separator band), SIM-206 (sheet's "~906 years" forecast for a healthy member). Baseline read: rival proud 100% and
  one encounter only (C-523), outing reminder spam (SIM-208), repeated defeat lines (C-524).
- New: SIM-205/206 (spec files), SIM-207..210; GFX-456 (spec file), GFX-458 (spec), WU-741, GFX-457, WU-742; C-523, C-524;
  QA-290. QA-288 reduced to its shots (QA-284 did the balance run).
- The default screenshot_first_hour run still prints "Aborted" after its last shot (old QA-238/240 family); all PNGs save.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
