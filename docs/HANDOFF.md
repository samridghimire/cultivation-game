# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-24 13:10
- 13 landed since 07:10 (SIM-301, C-557, GFX-494, C-558, WU-798, SIM-305, GFX-495, QA-312, SIM-306, SIM-303, WU-799,
  SIM-302, GFX-493). Reviewer last at 021fd485, filed QA-313 (widened: SIM-306, per-month log lines). Claimed at run time:
  GFX-496, SIM-304, C-547.
- Azure's Foundation stage-0 mission rows: turn_the_moon_ridge_elk, answer_azure_call_senior (flag-gated) and the
  realm-open deliveries; yet SIM-301's seeds 6/7/9 took 0 missions in months 27-31 -> SIM-308 traces why.
- GFX-494 found Cloud-Piercing Grotto and Waterfall Cave are abodes, not regions; C-557's market_* need no regions tag
  (Fallen Star Market is the only `city` region).
- SIM-305's balance check died at the 30-minute background cap: the BACKLOG header now tells workers to run it with a
  2-hour timeout.

## Planner 2026-12-24 07:10
- 11 landed since 01:10 (C-554, QA-309, SIM-298, SIM-299, SIM-300, GFX-491, C-556, GFX-490, SIM-295, GFX-492, plus
  WU-795 just before). Reviewer last at 57917851, filed QA-312 (widened: SIM-300 breakdown + first_gear). Claimed at run
  time: SIM-301, GFX-493, GFX-494, QA-311; other claim branches point at landed tasks.
- Planner shots (Winter `--views`): Qingshi south-east still open snow with an empty fence frame -> GFX-495 (decor knobs
  outside the landmark cap, avoiding footpaths/folk spots, which broke GFX-490's attempt); NPC plates on doors -> WU-799.
  Misty Forest Winter fine.
- C-554/C-556 both found the "0-1 seasonal per place" premise false; C-557 rewritten without it. Their region-named
  stories roll anywhere with the tag -> SIM-306 (`regions` filter). Rumours for the 18 new stories -> C-558.
- Baseline first_hour_presses shows identical first_win/first_stage/sect_joined days in all 10 seeds (like QA-311's rogue
  run); worth a look once QA-311 lands.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
