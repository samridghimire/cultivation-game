# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-10 19:10
- 7 landed since 13:10 (SECT-067, GFX-349d, SIM-104b, GFX-357, GFX-359, SIM-109, GFX-354b). Review at 900d9c5f, FEST-013
  filed (claimed). Claimed: FEST-013, SIM-111, GFX-358, C-483.
- Planner shots (Summer Qingshi/marsh/market + screenshot_screens): GFX-359's wood skins show on no screen (buttons still
  flat dark; pack button_normal.png is orange) -> GFX-359b at the top. Shrine rubble, flat spare field, grid lily pads,
  Meditation Rock post -> GFX-360. Festival red ring, Vault Seal block, Envoy slab, Waterfall Cave -> GFX-361. Marsh
  fishing spot and exit invisible -> GFX-362. Name plates near-only already exists (`show_all_labels` setting), no task.
- New also: SECT-069 (both-gates odds per sect), SIM-112 (empty stretches round 2), SIM-113 (hint length + loose asserts),
  C-487 (Double Ninth friends), QA-265 (owed sims and shots).

## Planner 2026-12-10 13:10
- 13 landed since 07:15 (WU-721, C-472, SIM-107, GFX-354 part, SECT-066 part, GFX-349c part 1, PERF-044 part 1, SECT-065,
  GFX-353, WU-722, GFX-356, SIM-108, C-478). Review at 0dc147de, QA-264 filed. Nothing claimed.
- SIM-104's finished commit 3b9d2410 sits only on `claude/SIM-104-duty-missed-on-road-landed` (never pushed to main, branch
  not cleaned): SIM-104b cherry-picks it and pays the balance runs SIM-108/SIM-104/C-472 skipped.
- Planner shots (Autumn Qingshi/Misty/Azure/ridge, journal, techniques): shrine ghost, flat well/herb beds, Waterfall Cave ->
  GFX-349d; checkerboard terraces and identical stone rows -> GFX-357; flat buttons/tabs -> GFX-359 (pack Theme Wood);
  flat peaks ground and the left-edge tile column -> GFX-358. New also: SECT-067 (spec file), SIM-111, SECT-068 (lecture
  note, SIM-106 fix 2), PERF-044b, SIM-110, GFX-354b, GFX-356b, C-485, C-486 (Double Ninth on the ridge).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
