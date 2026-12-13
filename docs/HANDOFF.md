# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-13 18:10
- 10 landed since 12:10 (GFX-404, SIM-153, GFX-407, SIM-154, GFX-408, GFX-409, C-503, SIM-155, GFX-411, GFX-410). Review at
  503c4cfa: green, nothing filed. SIM-147 and SIM-152 claimed at run time.
- Planner shots (Qingshi/market Autumn, forest/marsh Summer): orange-faced `Villager` sheet still in Qingshi, marsh mortal
  pool down to OldWoman after GFX-409, red hooded figures in market/marsh/forest -> GFX-412 (docs/specs/GFX-412.md); rust-red
  marsh trees read as coral -> GFX-413 (spec). Forest Summer and market look fine.
- New: SIM-158 (spec, SIM-153/154 tests and the substring match), SIM-159 (Core pill road, after SIM-157; SIM-157/156 now
  spec); WU-726 (spec, HUD arrow test + shot), GFX-414 (Winter leftovers), GFX-415 (fight stages per start); C-505 (spec,
  Blood Lotus NPC in the marsh), C-500 now spec; QA-278 (owed shots of this round).

## Planner 2026-12-13 12:10
- 12 landed since 06:10 (GFX-397, C-501, SIM-148, GFX-402, SIM-144, SIM-150, GFX-403, QA-275 part 1, GFX-401, GFX-405,
  SIM-151, C-502). Review at 33cc971c: green, nothing filed. SIM-147 and GFX-404 claimed at run time.
- Planner shots (Winter, misty_forest + qingshi_village): forest places still white puff rings -> GFX-407 (spec); Headman
  Zhou inside a white tree crown + Autumn orange trunks -> GFX-408 (spec); orange/red-faced villagers -> GFX-409.
- New: SIM-153 (spec, goal arrow follows the named foe, reviewer note), SIM-154 (spec, Foundation errand on the card),
  SIM-155 (road to Core); C-503 (spec, errands for Blood Lotus/Pavilion + contribution pay), C-504 (Summer marsh/market);
  GFX-410 (sect courts); QA-277 (owed measurements/shots, absorbs QA-275 parts 2-3). SIM-147 got the duty-line repeat.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
