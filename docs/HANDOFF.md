# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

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

## Planner 2026-12-21 13:10
- 14 landed since 07:10 (GFX-474, SIM-247, C-538, C-522, SIM-250, SIM-249, WU-762, QA-296, WU-759, SIM-251, WU-763,
  C-357, WU-761, SIM-252). Reviewer last at 45fc4084, nothing to fix. Nothing claimed at run time.
- Theme: the quiet middle of Qi Refining. Baseline 'New days per month' for the hints player is 1-3 in months 5-12;
  only 21 encounters have min_stage 3-7 (2 for `mountain`) -> C-539/C-540 (spec docs/specs/C-539.md), C-541 rumors,
  SIM-256 measures after. SIM-247's 'die before Core' x29 unactionable -> SIM-257 (spec).
- Planner shots (first_hour, screens, regions): boar 'Defeated' but upright (WU-764); crafting icons/ingredients/reason
  (WU-765); market: 'Night Market Stall' plate on the Envoy Hall's roof, Envoy plate up-left (WU-768). Sheet with Goal
  first looks fine. Region shots still show the Qingshi day-0 log line (QA-297). The regions script aborts after the
  sixth region (ridge saved, then 'Aborted'): seasons not rendered this run; not filed, check if QA-297 sees it.
- QA-296: test_plate_overlaps fails under salts a/b/c (plate over Hunter Ma) -> WU-766 at the top of world-ui.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
