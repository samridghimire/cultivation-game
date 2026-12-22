# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-22 01:10
- 10 landed since 19:10 (WU-767, WU-768, C-540, SIM-259, WU-770, WU-769, SIM-261, WU-771, SIM-256, C-542). Reviewer last
  at 29180264, nothing to fix. Claimed at run time: SIM-254 (re-claimed 22:21), SIM-262 (22:06), GFX-478 (23:50), GFX-479.
- Theme: SIM-256 says the 20 mid-QR happenings go unmet (policy never explores) -> SIM-263 (spec docs/specs/SIM-263.md),
  WU-774, SIM-266, C-541 (now 12 rumors incl. 4 craft), SIM-265 years 2-3. Crafting card line SIM-264 after SIM-262.
- C-542 loosened test_first_hour's Foundation-pill assertion to a seed scan -> QA-301 asserts it on the odds directly.
- Planner shots (screens, first_hour default, regions): mission board columns fine (WU-770); marsh places don't read as
  their names (GFX-480 spec); Azure Peak flat meadow (GFX-481); beaten Sword Pavilion Warden stands upright (WU-773);
  market plates (WU-775). Regions script still aborts after the ridge (6 of 7+ regions); QA-297 owns region-shot truth.

## Planner 2026-12-21 19:10
- 9 landed since 13:10 (SIM-257, QA-298 item 4 only, SIM-255, WU-764, WU-766, SIM-258, C-539, WU-765, SIM-253). Reviewer
  last at 71a1413b, nothing to fix. Claimed at run time: SIM-254 (18:05), WU-767 (18:35), WU-768 (17:50).
- Theme: the hints player's top unactionable rows (after SIM-253): Stone Skin x53 + contest goal x23 -> SIM-259 (spec);
  die-before-Core x19 survives SIM-257 + Foundation-years goal x31 -> SIM-260 (after SIM-254); treasury teaser -> SIM-261.
  Professions: hints player crafts 1 day per seed -> SIM-262 (does a craft pay?) and C-542 (craft choices on the road).
- SIM-255: patient breakthrough now ~equal to default (591 vs 594 median); default left unchanged, not an owner question.
- Planner shots (first_hour default, screens): HUD, crafting (WU-765) and the tipped boar (WU-764) look right. Mission
  rows mix orders and cut odds (WU-770 spec); techniques list cuts a long name (WU-771); map is mostly empty parchment
  with 'Unexplored' boxes (GFX-479). Region shots not rendered this run.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
