# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-19 13:10
- 11 landed since 07:10 (SIM-204, C-520, WU-740, SIM-212, WU-743, GFX-459, SIM-211, GFX-460, SIM-213, SIM-205, WU-744).
  Reviewer last at aa5f1d21 (green, no fixes). Claimed at run time: SIM-214, WU-742, C-524.
- The reviewer's balance check (SIM-204 3x practice, SIM-211 almanac) went to systems as SIM-215 (top): the QA worker has
  landed only QA-284 in 3 days, so balance runs the reviewer asks for go to systems now. QA rows left as they are.
- Planner shots (first_hour default, screens): GFX-459/WU-743/WU-744 read right. New: male sect robes are masked ninja
  sheets that match neither the portrait nor the player, and the Azure player and Sword Pavilion Warden look alike on the
  stage (GFX-462, spec file); Techniques list truncates long names (WU-746); woods encounter card is a hedge of identical
  lime trees (GFX-463 with WU-740's leftovers).
- New: SIM-215 (spec), SIM-216 (spec file, contest goal), SIM-218 (spec, one practice log line), SIM-217; GFX-462 (spec
  file), WU-746 (spec), GFX-463, WU-745; C-526.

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

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
