# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-04 18:10
- 10 landed (GFX-311, WU-703, QA-254, GUIDE-348 part 1, GUIDE-349, WU-705 part 1, GFX-312, SIM-082, GUIDE-350, C-459).
  Review through 0df291c3 fixed WU-703's last pass in place; nothing filed. A "WIP WU-703" commit reached main (header note added).
  Claimed at 18:10: SIM-076, SIM-083, WU-706, GFX-313.
- Planner shots (1280x720, day 1, Autumn): Qingshi card "Land a Maple Roach at Misty Pond Jetty" has no region/trip next to
  Qingshi's own jetty -> GUIDE-352 (spec); unbuilt jetty posts are black squares -> GFX-314 (with GFX-312's dead trees).
  Misty Forest fine apart from WU-707's unnamed figures.
- New: GUIDE-351 (docs/specs/GUIDE-351.md: style line with place/price, practise gate, GUIDE-350 tip, GUIDE-349 length test),
  SIM-085 (does anyone spend; best-buy line), SIM-084, WU-708 (docs/specs/WU-708.md: lost delve card + WU-705/GUIDE-350 shots),
  WU-709 (WU-703's owed plate shots), GFX-315 (Fallen Star Market seasons), C-462 ({villager} pronouns), QA-255 (bounty hunter bisect).
- Owner items unchanged: GFX-002 pack, F-005d/C-009 (C-447)/SECT-046, END-001.

## Planner 2026-12-04 12:10
- 8 landed (SIM-078, WU-704, C-454, PERF-037, SIM-079, WU-702, SIM-080, C-458). Review through 6585e02a: nothing filed.
  Claimed at 12:10: GUIDE-348, SIM-076, WU-703, GFX-311.
- Planner shots (1280x720, day 1, Spring): Qingshi first screen has the player spawned on Hunter Ma, his faded plate across
  the Bounty Board label -> WU-706 (spec). Misty Forest reads well; its home line lacks the item (GUIDE-348 owns it).
- New: GUIDE-349 (friend line gets a card slot until the first Friend; planner default in DESIGN.md), GUIDE-350 (open-realm
  line rates floor 1), SIM-082 (97-day walk), SIM-083 (odds calibration), WU-705 (bigger duel figures, delve loss card,
  shop scroll), PERF-038 (status panel lazy), C-460/C-461 (a third deep villager in the forest and the marsh), QA-254
  (refresh first-hour baseline after SIM-079/080; QA has landed nothing since 11-30, so it is short and on top).
- Owner items unchanged: GFX-002 pack, F-005d/C-009 (C-447)/SECT-046, END-001.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
