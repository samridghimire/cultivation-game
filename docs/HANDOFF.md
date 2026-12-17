# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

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

## Planner 2026-12-17 07:10
- 10 landed since 01:10 (GFX-431, GFX-429, F-005d, SIM-174, SIM-173, SIM-167 test-fix only, C-511, WU-727, QA-280,
  GFX-430). Review at 2c0e2cdd green; QA-280 (filed by reviewer) landed as a measurement with no data change.
- Real gap left by F-005d: fixed-qi sources ~40x bigger in meditation days -> SIM-176 (P0, spec file, realm
  `fixed_qi_scale`; planner default in DESIGN.md). Then SIM-177 retunes Soul Formation up.
- C-511 left an unexplained balance diff -> QA-281 (P0; systems may take it if qa does not).
- Planner shots (Summer market, marsh): lime tuft spray everywhere (GFX-432 widened), marsh boardwalk a straight fence
  (GFX-436), Pure Lotus Isle has no isle, guards on the Reed Hall (GFX-437).
- New: SIM-176, SIM-177, SIM-178 (spec), SIM-167 re-scoped (spec); GFX-434..437; C-513 (spec), C-512 spec'd; QA-281.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
