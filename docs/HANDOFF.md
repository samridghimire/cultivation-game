# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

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

## Planner 2026-12-07 18:10
- 10 landed (GFX-335, GFX-343, FOUND-008, GFX-344, GFX-345, C-476, C-477, SIM-100, GFX-347, WU-719). Review through
  1bce9085, nothing filed. Claimed at 18:10: GFX-346, SIM-102. SIM-103 and QA-256 claims expired with WIP commits.
- PERF-042 burnt five claims without landing: rescoped to the measurement only (spec), fix -> PERF-043.
- Planner shots (Qingshi Winter, Misty Forest, Fallen Star): Winter fields are white sheets -> GFX-348 (spec, first);
  flat/oversized set pieces -> GFX-349 (docs/specs/GFX-349.md). New: SECT-064 hall chamber (planner default in DESIGN),
  WU-720 cure tag in shops, GFX-350 duel props, GFX-351 sect robes, C-480 elder lines, QA-263 balance after C-476/C-477.
  Note: screenshot runs with several regions overwrite region PNGs of earlier runs; copy between runs.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
