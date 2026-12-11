# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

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

## Planner 2026-12-11 07:10
- 12 landed since 01:10 (GFX-363, FEST-013, GFX-359c, SIM-112, GFX-360b, PERF-045, FEST-014, GFX-364, C-488, SIM-113,
  GFX-356b, SIM-115). Review at 5c7ae422 (reviewer refreshed the baseline through PERF-045). Claimed: GFX-365. C-482/C-483 claims expired again: trimmed both.
- Balance: FEST-014/SIM-113 skipped the check after the reviewer's refresh, C-488 saw unexplained drift -> QA-267 (P0).
- Planner shots: Qingshi reads well. Wood UI is the pack's loud orange on every screen -> GFX-367 (spec, recolour to
  walnut via sprites.json `recolor`, quiet list rows). Techniques names wrap 3 lines -> GFX-370. Marsh tilted dark squares,
  blobs, one tree sprite -> GFX-368. Spare field framed look -> GFX-371.
- New also: SIM-114 (spec), SIM-116 contest-month stretches (spec), FEST-015 (one contest a year across regions),
  SIM-117 (tests that assert), SIM-118 (rogue empty stretches), GFX-369.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
