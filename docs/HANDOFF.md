# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-18 19:10
- 12 landed since 13:10 (WU-734, GFX-450, SIM-195, GFX-451, SIM-197, WU-736, SIM-198, C-519, SIM-194, WU-735, SIM-196,
  WU-737). Reviewer last at 88e29c03 (green), P0 reviewer table empty. Claimed at run time: GFX-452. QA has landed nothing
  since 04:50 (QA-284/288 each need a 25-min balance run); watch it next run.
- SIM-195: played Foundation members hold Lv 1-2 arts; art level is the biggest lever on bounty odds. Note
  `Techniques.typical_level` is 1+2*realm (Lv 3 at Foundation) while SIM-195's table says typical_player holds Lv 5 at
  Foundation stage 0: SIM-199/SIM-200 workers should check which one the bounty tuning really used.
- Planner shots (Qingshi day 1-2, screens): WU-735/736, SIM-197, bounty board fine. New: GFX-454 (fight stage depth),
  GFX-455 (woods card), WU-739 (goal cut to one line, bounty menu blank band), WU-738 (Techniques realm marks).
- New: SIM-199/200 (spec), SIM-201, SIM-203, SIM-204, SIM-202; WU-739, GFX-455, GFX-454, WU-738 (spec), WU-740; C-522.

## Planner 2026-12-18 13:10
- 12 landed since 07:10 (WU-733, GFX-446, SIM-189, GFX-448, C-517, SIM-190, GFX-449, GFX-447, SIM-191, SIM-192, SIM-193,
  C-518). Reviewer last at 4b354275 (green), P0 reviewer table empty. Claimed at run time: GFX-450, WU-734, QA-284.
- Planner shots (Qingshi Spring day 1-2, HUD screens): person foes and the fight log read right. Biggest find: a Foundation
  member with iron gear is 0 in 100 on the Foundation-entry bounty; bounties are tuned for `typical_player` (Lv 5 arts, best
  grade-2 gear), which real players may never match. SIM-195 measures it (spec file); SIM-196 waits on its result.
- New: SIM-195/197/198 (spec), SIM-196; GFX-451, WU-736, WU-735 (spec), GFX-452, WU-737, GFX-453; C-521, C-520 (C-519
  spec'd); QA-289. QA-288 also covers C-518's balance check.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
