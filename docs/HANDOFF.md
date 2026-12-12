# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-12 00:10
- 10 landed since 18:10 (GFX-374, GFX-375, C-483, GFX-378, SIM-126, SIM-125, GFX-377, SIM-124, GFX-379, GFX-380). Review at
  d4e52df7. Claimed: C-495, SIM-123, SIM-127. SIM-126 never ran a balance check -> folded into QA-268.
- Planner shots: Winter trees = white blobs on the pack's orange root band -> GFX-381 (spec); duel backdrop houses at fighter
  height, encounter strip posts -> GFX-382 (spec); shrine dark box/no roof, fence not around the field -> GFX-383 (spec);
  GFX-384 (portrait frame), GFX-385 (mountain seasons), GFX-386 (market's empty corner). Marsh Winter, HUD, journal fine.
- Rogue: SIM-129 (spec; friend lines vs explore goal, sims pass events), SIM-130 (spec; first gear: a 25-stone sword exists,
  the sim never buys), C-494 after SIM-129. Blood Lotus poor roots never reach rank 1: treated as intended per the owner's
  F-005d answer; SIM-131 makes the card say what raises the odds. New content: C-496 (outings), C-497 (Winter encounters).

## Planner 2026-12-11 18:10
- 12 landed since 13:10 (SIM-119, GFX-370, SIM-120, GFX-373, C-493, GFX-372, SIM-118, SIM-122, GFX-376, C-492, SIM-114,
  GFX-369) plus QA-20261211-1 (uid file). Review at 3a37b2f5. C-492/SIM-114 unrefreshed -> QA-268 (P0, spec).
- Planner shots: screens consistent after GFX-372, techniques fine; mission board red/dim rows and the dialogue portrait ->
  GFX-378 (spec). Spare field still striped -> GFX-375 (spec). Azure stone rows + ridge summer stains -> GFX-377 (spec);
  ridge cliffs -> GFX-379; Old Shrine gargoyle -> GFX-380. `screenshot_*.gd` aborts at exit (free RIDs) after saving all PNGs.
- New also: SIM-125 (spec, rogue goal names a place + sim does headman work), SIM-126 (spec, buy-a-gift friend line),
  SIM-127 (other sects' first months), SIM-128 (days 90-210), C-495 (spec, Winter Solstice in Qingshi), C-494 (Hunter Ma pace).
  C-483 unblocked.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
