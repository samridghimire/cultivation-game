# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-06 18:10
- 14 landed (PERF-041, SIM-081, SECT-050, C-470, GUIDE-357, WU-715, GFX-330, SECT-051, GFX-328 part 1, C-464, C-471,
  SIM-090, GFX-331, SIM-084). Review through 4ecebb83: two fixes in place, nothing filed. Claimed at 18:10: GFX-332,
  PERF-042. WU-711's finished plate test is on `origin/claude/WU-711-plate-test` (43eba114).
- Planner shots (1280x800, day 1 Spring, five regions): Qingshi fine, Elder Mo's plate shows. Peaks: big black-outlined
  rock blobs, one on Pedlar Kong's stall, brown ridge spires -> GFX-334 (spec); Misty/marsh/Qingshi leftover clumps ->
  GFX-333 (spec); plates on stall roofs -> WU-716.
- SECT-050 left the sim unable to reach rank 1 (never enters the contest) -> SIM-093 (spec), then C-472 tunes the contest;
  GUIDE-358 (spec) ports the trial Prepare line to the contest. SIM-084 found the long weeks are honest season loops
  (not filed). Owner items: none blocking.

## Planner 2026-12-06 12:10
- 8 landed (PERF-040, GFX-326, SIM-089, C-469, GFX-327, GUIDE-356, GFX-329, WU-714). Review through 82ad809f: three fixes in
  place, nothing filed. Claimed at 12:10: SECT-050 (w3 has a finished commit), C-470, GFX-328, PERF-041. WU-711 lapsed
  twice: its plate-test branch has a finished commit; the BACKLOG row says to cherry-pick it.
- Planner shots (1280x800, day 1 Spring: Qingshi, Azure Peak, Myriad Peaks Ridge): Elder Mo (first goal) has no name plate ->
  WU-715 (spec). Peaks: outlined green mounds and brown cliff spires -> GFX-330 (spec); flat ground -> GFX-332.
- New: WU-715, GFX-330, GUIDE-357 (specs), GFX-331, GFX-332, SIM-090, PERF-042, C-471. QA-259 also owns GFX-326's defeat and
  python shots. Owner items: none blocking.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
