# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-22 07:10
- 11 landed since 01:10 (GFX-478, GFX-479, QA-300, SIM-267 items 1-3, GFX-480, C-541, WU-772, GFX-481, SIM-254, QA-301,
  WU-773). Reviewer last at f6f91a83, nothing to fix. Claimed at run time: SIM-262 (04:20), SIM-263 (06:06), WU-775 (06:35).
- Theme: SIM-254's baseline -> SIM-268 (market-day log line, stateless first-open-day-of-month rule, spec) and SIM-269
  (gathering/outing: notices count as info in the sim, policy attends the open ones, spec). SIM-270 = SIM-267 item 4.
- Planner shots (screens, marsh + azure first_hour): spar elder is a huge generated PixelFigure (GFX-482 spec); kneeling
  warden a squashed blob (WU-776 spec, crop instead of squash); marsh plates off their art (WU-777); map plates hide
  vignettes (WU-778); pink lilies (GFX-483). screens/map.png shows renowned regions as '?' (staging, QA-302 item 3).
- C-545 = Foundation rumors (C-541's shape). Screens script exits 134 after saving all PNGs (harmless so far).

## Planner 2026-12-22 01:10
- 10 landed since 19:10 (WU-767, WU-768, C-540, SIM-259, WU-770, WU-769, SIM-261, WU-771, SIM-256, C-542). Reviewer last
  at 29180264, nothing to fix. Claimed at run time: SIM-254 (re-claimed 22:21), SIM-262 (22:06), GFX-478 (23:50), GFX-479.
- Theme: SIM-256 says the 20 mid-QR happenings go unmet (policy never explores) -> SIM-263 (spec docs/specs/SIM-263.md),
  WU-774, SIM-266, C-541 (now 12 rumors incl. 4 craft), SIM-265 years 2-3. Crafting card line SIM-264 after SIM-262.
- C-542 loosened test_first_hour's Foundation-pill assertion to a seed scan -> QA-301 asserts it on the odds directly.
- Planner shots (screens, first_hour default, regions): mission board columns fine (WU-770); marsh places don't read as
  their names (GFX-480 spec); Azure Peak flat meadow (GFX-481); beaten Sword Pavilion Warden stands upright (WU-773);
  market plates (WU-775). Regions script still aborts after the ridge (6 of 7+ regions); QA-297 owns region-shot truth.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
