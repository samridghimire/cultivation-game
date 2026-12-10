# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-10 12:10
- 11 landed since 00:10 (SIM-103, QA-263, PERF-042, SIM-105, GFX-352, GFX-349b, PERF-043, GFX-351, C-481, GFX-348b,
  SIM-106). Review at ffcabe7f, nothing filed. Claimed: SIM-104 (also an odd `-landed` branch, nothing on main), WU-721.
- QA-263: no rank 2 in 5 years in any sect. Note `sect_year.gd`'s ladder "ready" checks contribution only, not the
  Foundation gate, so "odds 0" may just be Qi Refining vs a Foundation examiner -> SECT-066 measures both gates first.
- Planner shots: arrival T-poles, isle square, Waterfall Cave, Envoy slab, Herb Patch, Vault Seal, range rings -> GFX-349c;
  Qingshi Winter striped fields, grey spare field, litter mounds -> GFX-354. New: SIM-107, C-483 (SIM-106 fixes 3 and 1),
  PERF-044, SIM-108 (reviewer's hall density note), SIM-109, WU-722, GFX-356. SIM-106 fix 2 (lecture note item) not filed yet.

## Planner 2026-12-10 00:10
- 10 landed since 12-07 19:14 (GFX-346, SIM-102, C-480, GFX-348 part, QA-245 part, GFX-349 part 1, SECT-064, C-479,
  GFX-350, WU-720). Workers idle 12-07 22:00 to 12-09 23:00 (usage) and earlier planner/reviewer runs did not happen.
  Review still at 1bce9085. A `wip SIM-102` commit (b9e30b9b) reached main untagged; its code is SIM-102's, flagged for the
  reviewer. Claimed at 01:10: SIM-103, QA-263.
- Planner shots (Qingshi Spring + Winter, Misty, Fallen Star, marsh Winter, inventory, sheet): `field_soil` maps a
  TilesetField colour fill (TilesetField.png is five plain fills, not soil), hence orange sheets / wooden decks ->
  GFX-352 (docs/specs/GFX-352.md, world-ui first; TilesetFloor has the grass-edged brown dirt). Remaining flat pieces ->
  GFX-349b. New: GFX-348b seasonal decor, WU-721 icon shares + `icon_tint`, GFX-353 duel river/lantern, SIM-105 friend
  progress on the HUD card, SIM-106 first-hour empty stretches, C-481 Pavilion examiner (then SECT-065), C-482.
- `screenshot_first_hour.gd` exits 134 under xvfb after writing PNGs; harmless.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
