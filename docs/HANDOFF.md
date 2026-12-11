# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-11 18:10
- 12 landed since 13:10 (SIM-119, GFX-370, SIM-120, GFX-373, C-493, GFX-372, SIM-118, SIM-122, GFX-376, C-492, SIM-114,
  GFX-369) plus QA-20261211-1 (uid file). Review at 3a37b2f5. C-492/SIM-114 unrefreshed -> QA-268 (P0, spec).
- Planner shots: screens consistent after GFX-372, techniques fine; mission board red/dim rows and the dialogue portrait ->
  GFX-378 (spec). Spare field still striped -> GFX-375 (spec). Azure stone rows + ridge summer stains -> GFX-377 (spec);
  ridge cliffs -> GFX-379; Old Shrine gargoyle -> GFX-380. `screenshot_*.gd` aborts at exit (free RIDs) after saving all PNGs.
- New also: SIM-125 (spec, rogue goal names a place + sim does headman work), SIM-126 (spec, buy-a-gift friend line),
  SIM-127 (other sects' first months), SIM-128 (days 90-210), C-495 (spec, Winter Solstice in Qingshi), C-494 (Hunter Ma pace).
  C-483 unblocked.

## Planner 2026-12-11 13:10
- 12 landed since 07:10 (C-490, GFX-365, SIM-116, GFX-367, GFX-368, FEST-015, SIM-117, GFX-366, GFX-371, C-482 with
  C-487, SIM-110). Review at 92ee8274. Claimed: SIM-114 (WIP branch), GFX-370, C-483 (waits on SIM-114: sim lending policy).
- QA-267 extended with SIM-110 (card change, no balance run) and C-482.
- Planner shots: list rows navy on brown, plank walls on crafting/mission board -> GFX-372 (spec). Ridge = stained meadow,
  stamped pines, Azure Peak rows of 4 identical stones -> GFX-373 (spec); ridge landmarks wrong -> GFX-376 (spec).
  Spare field still a striped board -> GFX-375. Misty Forest reads well.
- New also: SIM-119 (spec, idle days 65-86), SIM-120 (spec, festival likes on the card), SIM-122 (review guards),
  SIM-123 (demonic first months), SIM-124 (ladder re-measure), GFX-374 (winter marsh/market), C-492 (spec, Mid-Autumn in
  Qingshi), C-493 (spec, NPC thanks/festival-memory lines). NPC audit: 19/24 NPCs lack thanks_line.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
