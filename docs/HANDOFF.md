# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-17 19:10
- 10 landed since 13:10 (GFX-434, GFX-435, C-513, SIM-180, GFX-438, WU-728, SIM-172, WU-729, SIM-183, GFX-439).
  Reviewer last at 74053324 (green, fixed scaled qi in worth lines). P0 reviewer table empty.
- Planner shots: WU-729's odds colours do not render (WU-730); "nothing suits you" row long and doubled "(5x qi) (x5.0)"
  (SIM-184 rough durations); map info pane overflows (WU-731); Misty/Qingshi Autumn still Summer green (GFX-441);
  marsh tufts bright, Azure pebble confetti (GFX-442, GFX-443). The screens shot's combat_report is a stub (same hp
  every round), not a bug.
- New: SIM-184 (spec), SIM-185; WU-730, GFX-441 (spec), GFX-442, WU-731, GFX-443; C-516 (spec); QA-284 (spec: C-513
  balance check + plate tests at 1280x800). Systems has 5 ready tasks; add one next run if SIM-179/184 land.

## Planner 2026-12-17 13:10
- 12 landed since 07:10 (GFX-432, C-510, SIM-176, GFX-433, SIM-178, GFX-436, QA-281, SIM-167, SIM-175, GFX-437,
  QA-282, C-512). Reviewer last at 40104bc8 (green); QA-282 filed and landed. P0 reviewer table empty.
- SIM-176's owed life numbers plus SIM-178's 10x contribution -> QA-283 (P0 qa): do members still keep to the caps?
- SIM-178 plateau (no mission line once the rank's contribution is held) -> SIM-179 (spec). "+%d qi" leftovers -> SIM-180.
- Planner shots (Qingshi/Misty Forest Summer, HUD screens): Qingshi grass good; other regions still lime confetti
  (GFX-438); world map lists festival stalls as shops on ordinary days and badges overlap labels (WU-728); bounty board
  of three Deadly hunts (WU-729, C-514); sheet "next realm ~1282 years (218 left)" with no advice (SIM-183).
- New: SIM-179/180 (spec), SIM-182, SIM-183; GFX-438, WU-728, WU-729 (spec), GFX-439, GFX-440; C-514, C-515 (spec);
  QA-283 (spec). SIM-172 marked spec. GFX-434/435 claimed at run time.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
