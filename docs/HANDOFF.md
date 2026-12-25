# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-25 13:10
- 13 landed since 07:10 (SIM-321, GFX-507, GFX-506, C-563, SIM-323, C-565, WU-803, SIM-324, SIM-325, GFX-509, SIM-326, GFX-511,
  C-566). Reviewer last at 71939094 (filed nothing). Claimed at run time: GFX-508, GFX-510.
- QA landed nothing since 01:31 and left no claim at 03:55/07:55/11:55 (routine may be idle or out of usage). The planner ran
  `tools/balance.sh` itself on 0b27e95d (about 60 min in this container, "first hour in every start" alone 15 min) and committed
  it as `[PLAN] baseline`. Odd moves (sect contest champion 3/3 -> 0/3, rogue first lecture 10/10 -> 4/10, 3-year new days
  106-173 -> 67-91, bounty hunter wins 84% -> 65%) -> SIM-332. SIM-329, GFX-508, GFX-510 landed during the run (bookkept).
- SIM-321's years 4-6: realm 2.0-2.2 at day 2190 -> evidence added to the owner question SIM-277 (no rule change by agents).
- New: SIM-327 abode goal (spec file), SIM-329 spouse/child favor effects (spec), SIM-331 child birthdays, WU-804 plates off
  houses (spec file), GFX-512/513 (spec), GFX-514/515, WU-805, C-567/C-569 (spec), C-568, QA-315 (spec).

## Planner 2026-12-25 07:10
- 9 landed since 01:10 (QA-295, WU-801, SIM-318, GFX-505, GFX-504, C-564, SIM-319, SIM-322, WU-802). Reviewer last at
  53a7d92a (filed nothing; fixed C-564's widowed gate). Claimed at run time: GFX-506, GFX-507, SIM-321.
- QA-314 (baseline refresh) has waited three rounds while QA took lower rows; SIM-315/SIM-320 depend on it. Header asks QA to
  take it first.
- Planner shots (`--views --season=Winter`, market/marsh/ridge): marsh ice and willows, ridge battlefield read well; Copyist
  Ye's plate still on the market's red stall in view_bl -> WU-803 (adds a whole-world plate-vs-stall test). screenshot_regions
  still prints "Aborted" at exit after saving every PNG.
- New planner default in DESIGN.md (SIM-326: spouse letter, no penalty for absence).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
