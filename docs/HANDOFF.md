# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-27 19:10
- 9 landed since 13:10 (GFX-532, SIM-358, GFX-535 part, WU-821 parts 3-4, C-585, SIM-362, QA-307, WU-822, GFX-534).
  Reviewer last at df620b3f (filed nothing). Claimed at run time: GFX-533 (17:50), SIM-363 (18:05).
- SIM-362: first 90 days already <= 10-day stretches; the longest is the silent 10-day road to the sect (road chance caps
  at 0.4). New: SIM-366 (first long trip guarantees a road happening, spec) + C-587 (three Azure road happenings, spec).
- QA-307 follow-ups -> SIM-367 (crafters meet 0-1 of 8 craft happenings a year) and SIM-368 (unactionable card rows).
- World-ui: WU-823 (stray plates: Qingshi 'Hea..' root cause via a label dump, Yin Gathering, forest son), GFX-536 (title
  foreground in pack art), WU-824 (custom map tooltip + unopened screens), GFX-537 (ridge/forest Winter plates).
- SIM-358 follow-up (a grandchild never matched in 3300 days) not filed: late game, low priority. No render, no balance run.

## Planner 2026-12-27 13:10
- 12 landed since 07:10 (GFX-531, SIM-360, C-581, GFX-530, SIM-343, QA-310 part, SIM-359, WU-820, C-583, WU-819 parts
  1-2, WU-818, SIM-361). Reviewer last at 57946bb6 (filed nothing). Claimed at run time: SIM-362 (10:21), GFX-532 (12:35).
- SIM-360: a never-joining rogue holds ~5 stones for 90 days. New: SIM-363 (spec file, after SIM-362), C-586 (rogue
  beats at stages 0-2 that pay a little), SIM-365 (rogue first year), SIM-364 (sect first year, after SIM-362).
- World-ui: WU-821 (WU-819 parts 3-5 + renders), GFX-535 (title and creation rendered, pack art), WU-822 (screen
  leftovers + grandchild Teach reason), GFX-533 (marsh), GFX-534 (forest). Content: C-585 (Gong Shouzhi stories).
- SIM-358 also owns the family_years 3300 refresh (SIM-359); QA-317 owns QA-310's unrendered items. No render, no balance run.

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
