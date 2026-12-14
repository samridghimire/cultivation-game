# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-14 00:10
- 10 landed since 18:10 (SIM-158, C-500, SIM-157, GFX-412, GFX-413, SIM-159, SIM-156, SIM-147, GFX-414, GFX-415). Review at
  75bb0e91: green; its C-503 note -> SIM-161 (spec). C-505 and WU-726 claimed at run time; SIM-152's claim is 6h old.
- Planner shots (Spring, four starts): Sunken Palace Gate pillars flesh-pink/lime (fleshy lumps), dark blots by the marsh
  boardwalk, a red-orange monster-like figure in the market street -> GFX-416 (spec); person-sized sunflowers over Qingshi
  and Misty Forest in Spring -> GFX-417 (spec). Qingshi reads well otherwise.
- New: SIM-160 (spec, bounty row on the money line), SIM-161 (spec, `contribution_sect`), SIM-162 (owed balance run of
  SIM-147/C-500 + rogue lend week), SIM-163 (sim claims from the treasury), SIM-165 (first-technique goal says where),
  SIM-164 blocked on (SIM-157); GFX-418 (fight-stage leftovers), GFX-419 (named faces sheet); C-506 (spec, Core errands).

## Planner 2026-12-13 18:10
- 10 landed since 12:10 (GFX-404, SIM-153, GFX-407, SIM-154, GFX-408, GFX-409, C-503, SIM-155, GFX-411, GFX-410). Review at
  503c4cfa: green, nothing filed. SIM-147 and SIM-152 claimed at run time.
- Planner shots (Qingshi/market Autumn, forest/marsh Summer): orange-faced `Villager` sheet still in Qingshi, marsh mortal
  pool down to OldWoman after GFX-409, red hooded figures in market/marsh/forest -> GFX-412 (docs/specs/GFX-412.md); rust-red
  marsh trees read as coral -> GFX-413 (spec). Forest Summer and market look fine.
- New: SIM-158 (spec, SIM-153/154 tests and the substring match), SIM-159 (Core pill road, after SIM-157; SIM-157/156 now
  spec); WU-726 (spec, HUD arrow test + shot), GFX-414 (Winter leftovers), GFX-415 (fight stages per start); C-505 (spec,
  Blood Lotus NPC in the marsh), C-500 now spec; QA-278 (owed shots of this round).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
