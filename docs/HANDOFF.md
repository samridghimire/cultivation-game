# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-11 07:10
- 12 landed since 01:10 (GFX-363, FEST-013, GFX-359c, SIM-112, GFX-360b, PERF-045, FEST-014, GFX-364, C-488, SIM-113,
  GFX-356b, SIM-115). Review still at f39e81b5. Claimed: GFX-365. C-482/C-483 claims expired again: trimmed both.
- Balance: FEST-013/FEST-014/PERF-045 skipped the check, C-488 saw unexplained first-hour drift -> QA-267 (P0, bisect list).
  PERF-045 should move nothing; if it does, it's a bug.
- Planner shots: Qingshi reads well. Wood UI is the pack's loud orange on every screen -> GFX-367 (spec, recolour to
  walnut via sprites.json `recolor`, quiet list rows). Techniques names wrap 3 lines -> GFX-370. Marsh tilted dark squares,
  blobs, one tree sprite -> GFX-368. Spare field framed look -> GFX-371.
- New also: SIM-114 (spec), SIM-116 contest-month stretches (spec), FEST-015 (one contest a year across regions),
  SIM-117 (tests that assert), SIM-118 (rogue empty stretches), GFX-369.

## Planner 2026-12-11 01:10
- 11 landed since 19:10 (GFX-358, SECT-069, C-485, GFX-359b, PERF-044b, GFX-360 part, SECT-068, SIM-111, GFX-361, C-486,
  GFX-362). Review at f39e81b5, GFX-359c filed (claimed). Claimed: FEST-013 (two WIP branches), GFX-359c, C-482. C-483's
  claim expired with nothing landed.
- Rank-2 blood/pavilion odds too easy (79/99) -> C-488 raises trial_power_mult within the 2026-12-10 default (no owner call).
- Planner shots: wood theme shows everywhere now. Spare field board + ghostly shrine statue -> GFX-360b; Misty Forest
  label-only spots -> GFX-363 (new `glade` look); tab colours -> GFX-364; winter crater/terraces/market blobs -> GFX-366.
- New also: PERF-045 (cold card), FEST-014 (reachable festivals + `festival_likes`), SIM-114, SIM-115, GFX-365, C-489,
  C-490 (Double Ninth on Azure Peak, after FEST-013), QA-266.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
