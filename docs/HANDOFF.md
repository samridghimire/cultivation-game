# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-14 12:10
- 12 landed since 06:10 (SIM-152, C-506, GFX-420, QA-274, SIM-168, GFX-421, SIM-163, GFX-422, SIM-166, C-507, GFX-425,
  SIM-165). Review at c9030a07: green, nothing filed. GFX-406 and QA-279 claimed at run time (QA-279 since 09:11).
- QA worker still lands rarely: F-005d (owner's pacing answer, 9 days old) moved to systems with a spec note.
- Planner shots (Autumn: Qingshi, Azure Peak; screenshot_screens.gd): Qingshi, map, mission board, encounter fine. Azure
  Peak Autumn misfits -> GFX-426 (spec); bare first-technique goal at Azure Peak -> SIM-169 (spec). The screens shot's
  combat_report is staged lines (not a bug). Both shot scripts exit with "Aborted" (134) after saving: xvfb/ALSA only?
- New: SIM-169, SIM-170 (spec file), SIM-171, SIM-172; GFX-426 (spec file), GFX-427 (spec), GFX-428; C-508 (spec
  file), C-509 (spec), C-510. Owner question added: real CC0 sound from the pack's Audio folder (DESIGN.md).

## Planner 2026-12-14 06:10
- 10 landed since 00:10 (SIM-160, GFX-416, C-505, GFX-417, SIM-161, C-504, SIM-162, GFX-418, WU-726, GFX-419). Review at
  2f2a5995: green. SIM-152 (2nd claim, 06:06) and SIM-165 claimed at run time.
- **QA worker silent:** last QA commit 2026-12-13 10:24, no QA claim branch. QA-274 moved to systems and re-scoped: the
  hints player's Foundation day went 591 (6d8bcd32) -> 861 (f3e77589); bisect that window. Owner notified.
- Planner shots (Qingshi Summer, faces sheet): Qingshi/HUD/inventory/sheet fine; duplicate named faces -> GFX-420 (spec),
  fight-stage far village flat on the fighters' line -> GFX-421 (spec). Baseline's unactionable Foundation goals -> SIM-168.
- New: SIM-166 (spec, bounty row measured), SIM-167 (after SIM-152), SIM-168 (spec); GFX-422 (GFX-416/417 re-shots),
  GFX-425 (Myriad Peaks Ridge seasons); C-507 (spec, Foundation gift tastes); QA-279 (spec, plate-overlap test).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
