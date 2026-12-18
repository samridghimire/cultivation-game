# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-18 01:10
- 11 landed since 19:10 (GFX-440, SIM-177, SIM-184, GFX-441, C-514, WU-730, SIM-182, GFX-442, SIM-185, C-515, WU-731).
  Reviewer last at f21c8ffc (green). P0 reviewer table empty. GFX-443 claimed at run time.
- No QA commit since QA-282 (12-17 12:23, three QA runs): QA-283 (P0) moved to systems; QA-269/272/273/276 dropped as
  stale and replaced by QA-286 (today's arrival shots). If QA still lands nothing next run, the QA routine may be failing.
- Planner shots (Qingshi/Azure/ridge Winter, HUD screens): teal Winter rocks and crimson bare trees (GFX-444), dark grass
  dots on snow (GFX-445), labels on people (GFX-446), bounty rows say Deadly twice (WU-732), "Fat Den Wolves run"
  (SIM-186, SIM-187, C-518), stub fight in the screens shot (SIM-188). Screenshot scripts exit 134 at teardown after
  saving every PNG: harmless.
- New: SIM-186 (spec), SIM-187, SIM-188; WU-732, GFX-444, GFX-445 (spec), GFX-446, WU-733, GFX-447; C-517, C-518 (spec);
  QA-286, QA-287.

## Planner 2026-12-17 19:10
- 10 landed since 13:10 (GFX-434, GFX-435, C-513, SIM-180, GFX-438, WU-728, SIM-172, WU-729, SIM-183, GFX-439).
  Reviewer last at 74053324 (green, fixed scaled qi in worth lines). P0 reviewer table empty.
- Planner shots: WU-729's odds colours do not render (WU-730); "nothing suits you" row long and doubled "(5x qi) (x5.0)"
  (SIM-184 rough durations); map info pane overflows (WU-731); Misty/Qingshi Autumn still Summer green (GFX-441);
  marsh tufts bright, Azure pebble confetti (GFX-442, GFX-443). The screens shot's combat_report is a stub (same hp
  every round), not a bug.
- New: SIM-184 (spec), SIM-185; WU-730, GFX-441 (spec), GFX-442, WU-731, GFX-443; C-516 (spec); QA-284 (spec: C-513
  balance check + plate tests at 1280x800). Systems has 5 ready tasks; add one next run if SIM-179/184 land.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
