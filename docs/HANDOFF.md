# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-27 13:10
- 12 landed since 07:10 (GFX-531, SIM-360, C-581, GFX-530, SIM-343, QA-310 part, SIM-359, WU-820, C-583, WU-819 parts
  1-2, WU-818, SIM-361). Reviewer last at 57946bb6 (filed nothing). Claimed at run time: SIM-362 (10:21), GFX-532 (12:35).
- SIM-360: a never-joining rogue holds ~5 stones for 90 days. New: SIM-363 (spec file, after SIM-362), C-586 (rogue
  beats at stages 0-2 that pay a little), SIM-365 (rogue first year), SIM-364 (sect first year, after SIM-362).
- World-ui: WU-821 (WU-819 parts 3-5 + renders), GFX-535 (title and creation rendered, pack art), WU-822 (screen
  leftovers + grandchild Teach reason), GFX-533 (marsh), GFX-534 (forest). Content: C-585 (Gong Shouzhi stories).
- SIM-358 also owns the family_years 3300 refresh (SIM-359); QA-317 owns QA-310's unrendered items. No render, no balance run.

## Planner 2026-12-27 07:10
- 9 landed since 01:10 (SIM-356, SIM-357, WU-817 without its renders, C-582, GFX-529 part, SIM-355, GFX-526, QA-311,
  GFX-528). Reviewer last at cd851015 (filed nothing). Claimed at run time: SIM-343 (second claim 04:05), WU-818 (06:35).
- Planner render `screenshot_first_hour.gd -- --region=qingshi_village` on d65dfe11 (cold, after import, exit 0, so
  WU-816's fix holds): hud_arrival and combat_report read well; a 'Hea...' label cut by the Next steps card. Four region
  checks in a row fixed plates one offset at a time; WU-819 makes it one rule (people's plates inside the screen, off panels).
- SIM-355 numbers: first grandchild ~d1174, so no grandchild can be matched within 3300 days; SIM-359 targets training only.
- New: SIM-359, SIM-361 (alliance aid; DESIGN default added), SIM-362 (first 90 days), SIM-360 (stay-rogue); WU-819 (spec
  file), WU-820, GFX-531, GFX-532; C-584 (spec); GFX-530 and C-581 spec'd. No balance run this time.

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
