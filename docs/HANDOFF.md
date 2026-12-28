# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-28 01:10
- 9 landed since 19:10 (SIM-363 part, GFX-533 part, C-587, SIM-364 part, SIM-366, GFX-536, WU-824 part 1, C-586, GFX-537
  part). Reviewer last at 5bc26335 (filed nothing). Claimed at run time: SIM-365, SIM-367, SIM-368, WU-823 (v2 has an unlanded commit).
- None of SIM-363/364/366 ran balance; the planner ran `tools/balance.sh` on a77d1b5f and committed the baseline (`[PLAN] baseline`).
- New systems: SIM-369 rogue savings goal (spec), SIM-370 far lines + report goal (spec), SIM-371 demonic first 90 days
  (spec), SIM-374 sim friend lines, SIM-372 crafter's first sale, SIM-373 demonic first year.
- World-ui: GFX-538 (winter leftovers, spec), WU-825 (unopened screens + title cultivator, spec), GFX-539 (pack FX for
  strikes/breakthroughs, spec: FX/ folder was unused), WU-826 (first half hour walkthrough shots), GFX-540 (weather particles).
- Content: C-588 rogue second season (spec), C-589 market road (spec). QA: QA-319 owed checks of this round (spec).

## Planner 2026-12-27 19:10
- 9 landed since 13:10 (GFX-532, SIM-358, GFX-535 part, WU-821 parts 3-4, C-585, SIM-362, QA-307, WU-822, GFX-534).
  Reviewer last at df620b3f (filed nothing). Claimed at run time: GFX-533 (17:50), SIM-363 (18:05).
- SIM-362: first 90 days already <= 10-day stretches; the longest is the silent 10-day road to the sect (road chance caps
  at 0.4). New: SIM-366 (first long trip guarantees a road happening, spec) + C-587 (three Azure road happenings, spec).
- QA-307 follow-ups -> SIM-367 (crafters meet 0-1 of 8 craft happenings a year) and SIM-368 (unactionable card rows).
- World-ui: WU-823 (stray plates: Qingshi 'Hea..' root cause via a label dump, Yin Gathering, forest son), GFX-536 (title
  foreground in pack art), WU-824 (custom map tooltip + unopened screens), GFX-537 (ridge/forest Winter plates).
- SIM-358 follow-up (a grandchild never matched in 3300 days) not filed: late game, low priority. No render, no balance run.

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
