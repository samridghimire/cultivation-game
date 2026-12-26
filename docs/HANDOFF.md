# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-26 19:10
- 12 landed since 13:10 (WU-812, SIM-347, SIM-348, WU-813, WU-811 part 1, SIM-349, SIM-350, C-576, GFX-524 part 1,
  SIM-351, GFX-525, SIM-345). Reviewer last at 42fa36e4 (filed nothing). Claimed at run time: WU-814 (18:35), GFX-524
  (16:35, its part 1 landed; leftovers are GFX-527). GFX-523 and SIM-343 claims expired without landing.
- SIM-341's finished commit a93a62fb never reached main; saved as docs/specs/SIM-341.patch (applies to 4a225cf0).
- Planner render `screenshot_first_hour.gd -- --region=fallen_star_market` on 4a225cf0 (cold, right after import): reads
  well; `Aborted` (134) at quit -> WU-816. No balance refresh (SIM-341's re-land refreshes its own sections).
- New: SIM-353 (spec file), SIM-354 (spec), SIM-355; WU-815 (spec), GFX-527 (spec), GFX-528, WU-816; C-578 (spec), C-579;
  QA-318 (spec). QA reordered (one QA landing in four days).

## Planner 2026-12-26 13:10
- 9 landed since 07:10 (SIM-342, C-572, GFX-519, SIM-344, WU-810, GFX-521, SIM-346, C-574, GFX-522 partial).
  Reviewer last at 9d407764 (filed nothing). Claimed at run time: SIM-341 (done on its branch), SIM-343, SIM-345, GFX-523, WU-812.
- Planner render `screenshot_first_hour.gd -- --region=qingshi_village` on 888d7177: looks good; still `Aborted` (134) at
  quit, banner stuck 3 s, empty log strip bottom-left -> WU-813 (spec). No balance refresh this round (no sim-moving landings).
- New: SIM-347 (spec file), SIM-348 (spec), SIM-349, SIM-350, SIM-351, SIM-352; WU-813 (spec), GFX-524 (spec), GFX-525,
  WU-814, GFX-526; C-576 (spec), C-577. DESIGN planner default: a match binds a clan.

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
