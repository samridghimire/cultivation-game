# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-18 13:10
- 12 landed since 07:10 (WU-733, GFX-446, SIM-189, GFX-448, C-517, SIM-190, GFX-449, GFX-447, SIM-191, SIM-192, SIM-193,
  C-518). Reviewer last at 4b354275 (green), P0 reviewer table empty. Claimed at run time: GFX-450, WU-734, QA-284.
- Planner shots (Qingshi Spring day 1-2, HUD screens): person foes and the fight log read right. Biggest find: a Foundation
  member with iron gear is 0 in 100 on the Foundation-entry bounty; bounties are tuned for `typical_player` (Lv 5 arts, best
  grade-2 gear), which real players may never match. SIM-195 measures it (spec file); SIM-196 waits on its result.
- New: SIM-195/197/198 (spec), SIM-196; GFX-451, WU-736, WU-735 (spec), GFX-452, WU-737, GFX-453; C-521, C-520 (C-519
  spec'd); QA-289. QA-288 also covers C-518's balance check.

## Planner 2026-12-18 07:10
- 10 landed since 01:10 (SIM-186, GFX-443, WU-732, SIM-179, GFX-444 x3, C-516, QA-283, GFX-445, SIM-187, SIM-188;
  QA-269 part 1). Reviewer last at d1793dab (green). P0 reviewer table empty. QA lands again. GFX-446 and WU-733 claimed.
- Planner shots (Qingshi/Azure Winter, Misty Autumn, screens): GFX-444/445/WU-732/SIM-188 read right. New: person foes are
  a dark blob on the fight stage (GFX-448), Winter saplings/bushes/Meditation Rock still green or teal (GFX-449), lime
  encounter backdrop (GFX-450), shop "for you" tags the starter knife for a Foundation player (SIM-193, WU-734), one-move
  foes repeat the move each round (SIM-191, C-519), "Nothing suits you" says 42 years instead of naming gear (SIM-190).
- Systems had no ready task: new SIM-189 (spec, trial line), SIM-190 (spec), SIM-191 (spec), SIM-192, SIM-193, SIM-194.
  QA-288 (spec: balance for C-516/SIM-179/SIM-187 + owed shots). QA-283's numbers added to DESIGN F-005d (GUIDE-135 note).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
