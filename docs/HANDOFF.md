# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-17 01:10
- 10 landed since 2026-12-14 12:10 (GFX-406, SIM-169, GFX-426, GFX-427, C-508, GFX-428, SIM-170, QA-279, C-509, SIM-171).
  Review at 85e3c28e: green. No run of any agent between 2026-12-14 18:26 and 2026-12-16 23:57 (usage ran out, most
  likely); owner notified with AGENTS.md's advice (slow the B workers first).
- F-005d moved to the top of systems with a "do not skip" note. SIM-170 skipped its measurement and price call -> SIM-173.
- Planner shots (Qingshi Spring; Azure Peak Winter as a member): GFX-429/430 (spec files), GFX-431..433, WU-727, C-511.
  The `--member` shot run leaves the sect notice card over every later shot (script only; GFX-429 part 5).
- New: SIM-173 (spec), SIM-174 (spec), SIM-175; GFX-429 (spec), GFX-430 (spec), GFX-431 (spec), GFX-432, GFX-433, WU-727;
  C-511 (spec), C-512; C-510 now spec'd (C-508 on main).

## Planner 2026-12-14 12:10
- 12 landed since 06:10 (SIM-152, C-506, GFX-420, QA-274, SIM-168, GFX-421, SIM-163, GFX-422, SIM-166, C-507, GFX-425,
  SIM-165). Review at c9030a07: green, nothing filed. GFX-406 and QA-279 claimed at run time (QA-279 since 09:11).
- QA worker still lands rarely: F-005d (owner's pacing answer, 9 days old) moved to systems with a spec note.
- Planner shots (Autumn: Qingshi, Azure Peak; screenshot_screens.gd): Qingshi, map, mission board, encounter fine. Azure
  Peak Autumn misfits -> GFX-426 (spec); bare first-technique goal at Azure Peak -> SIM-169 (spec). The screens shot's
  combat_report is staged lines (not a bug). Both shot scripts exit with "Aborted" (134) after saving: xvfb/ALSA only?
- New: SIM-169, SIM-170 (spec file), SIM-171, SIM-172; GFX-426 (spec file), GFX-427 (spec), GFX-428; C-508 (spec
  file), C-509 (spec), C-510. Owner question added: real CC0 sound from the pack's Audio folder (DESIGN.md).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
