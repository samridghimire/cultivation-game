# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-07 18:10
- 10 landed (GFX-335, GFX-343, FOUND-008, GFX-344, GFX-345, C-476, C-477, SIM-100, GFX-347, WU-719). Review through
  1bce9085, nothing filed. Claimed at 18:10: GFX-346, SIM-102. SIM-103 and QA-256 claims expired with WIP commits.
- PERF-042 burnt five claims without landing: rescoped to the measurement only (spec), fix -> PERF-043.
- Planner shots (Qingshi Winter, Misty Forest, Fallen Star): Winter fields are white sheets -> GFX-348 (spec, first);
  flat/oversized set pieces -> GFX-349 (docs/specs/GFX-349.md). New: SECT-064 hall chamber (planner default in DESIGN),
  WU-720 cure tag in shops, GFX-350 duel props, GFX-351 sect robes, C-480 elder lines, QA-263 balance after C-476/C-477.
  Note: screenshot runs with several regions overwrite region PNGs of earlier runs; copy between runs.

## Planner 2026-12-07 12:10
- 11 landed (GFX-338, GFX-341, SIM-098, GFX-342, GFX-340, QA-261, WU-718, SIM-101, C-475, C-457, SIM-099). Review through
  a06198bd, nothing filed. Claimed at 12:10: GFX-343, GFX-335, QA-256, PERF-042 (fourth claim).
- Planner shots (1280x800, day 1 Spring, female: Qingshi, marsh, Azure Peak; screens): the woman, stumps and pack icons read
  well. Left: one stone door for all six inheritance sites, stump for every meditation spot -> GFX-344 (spec); marsh boulders,
  Azure grey bars, Crystal Vein, Sunken Palace Gate arch, tall arrival post -> GFX-345 (spec); Qingshi's procedural fields,
  herb slope and shrine -> GFX-347; seasonal pass -> GFX-348. I could not find what draws the arrival post (not PlaceArt._gate).
- New planner defaults in DESIGN (FOUND-008 first gate forgives; C-477 shorter breakthrough injuries + sect cure pill; C-476
  lowers rank-2 contribution). Owner items: none blocking.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
