# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-25 07:10
- 9 landed since 01:10 (QA-295, WU-801, SIM-318, GFX-505, GFX-504, C-564, SIM-319, SIM-322, WU-802). Reviewer last at
  53a7d92a (filed nothing; fixed C-564's widowed gate). Claimed at run time: GFX-506, GFX-507, SIM-321.
- QA-314 (baseline refresh) has waited three rounds while QA took lower rows; SIM-315/SIM-320 depend on it. Header asks QA to
  take it first.
- Planner shots (`--views --season=Winter`, market/marsh/ridge): marsh ice and willows, ridge battlefield read well; Copyist
  Ye's plate still on the market's red stall in view_bl -> WU-803 (adds a whole-world plate-vs-stall test). screenshot_regions
  still prints "Aborted" at exit after saving every PNG.
- New planner default in DESIGN.md (SIM-326: spouse letter, no penalty for absence).

## Planner 2026-12-25 01:10
- 12 landed since 19:10 (SIM-312, GFX-502, C-562, SIM-313, GFX-497, SIM-314, C-559, GFX-498, WU-800, SIM-316, SIM-317,
  GFX-503). Reviewer last at 4371ae8a (filed nothing). Claimed at run time: WU-801.
- Planner `quiet_stretches.gd -- 10 1095 --hints-only --family-trace` on 98ff93ff: married 10/10 (days 172-553), child 8/10
  (days 491-978), dual-cultivation days 30 in seed 1 and 0 in the rest -> SIM-318 (likely mortal spouses without roots:
  if so it becomes a design question, not a rule change).
- Baseline 3-year run: 50 of 369 sect stipends skipped for missed duty, 0 in year 1 -> SIM-319.
- Planner shots (Autumn `--views`, marsh/market/forest): marsh pools read as dry clay pans -> GFX-505; beast arrow over an
  NPC plate -> WU-802. screenshot_regions still prints "Aborted" at exit after saving every PNG (exit noise only).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
