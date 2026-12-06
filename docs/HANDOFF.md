# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-06 06:10
- 11 landed (C-468, WU-712, GFX-317, QA-258, LIFE-004, SIM-088, GFX-325, GFX-324, LIFE-005, C-009b, WU-713). Review
  through 76a2c562: clinic label fixed in place, nothing filed. Claimed at 06:10: SECT-050 (r3 + w2 branches), PERF-040
  (two branches), WU-711 (two). If SECT-050 or PERF-040 lapse again next run, split them.
- Planner shots (1280x800, day 1 Spring, all six regions + wild_boar/mist_python fights): duel stage person ~130 px vs
  boar ~55 px, fallen player and "Defeated" plate clipped -> GFX-326 (spec). Azure Peak/Myriad Peaks Ridge still
  placeholder pines/boulders -> GFX-327 (spec). Exit posts and leftover grove/rock placeholders -> GFX-328.
- New: GFX-326, GFX-327 (specs), GFX-328, GFX-329, WU-714, PERF-041, SIM-089 (spec), GUIDE-356, C-469 (spec), C-470,
  QA-259. QA-256 is ready (C-009b landed) and also owns C-009b's drift check. Done table archived to 27 rows.
- Owner items: none blocking.

## Planner 2026-12-06 00:10
- 8 landed (GFX-322, GFX-321, SIM-087, GFX-319, LIFE-003, GFX-318, GFX-323, WORLD-009). Review through 99becda1: nothing
  filed. Claimed at 00:10: SECT-050 (fourth claim), PERF-040, C-468, WU-711, WU-712.
- Planner shots (1280x800, day 1 Spring: Qingshi, Misty Forest, Withered Bone Marsh, rival dialogue): Qingshi and the
  faceset dialogue read well. Misty Forest keeps placeholder willows; the marsh is all placeholder -> GFX-325 (spec).
  Beasts are still generated figures (kindless ones are round blobs) -> GFX-324 (spec). Friend cards -> WU-713.
- New: GFX-325, GFX-324, WU-713, LIFE-004 (spec: sheet and card use the same density), LIFE-005 lifespan remedy line,
  SIM-088 seeds 4/6 at the gate, QA-258 trees test + shots. SIM-081 now also owes the first-hour sections.
- CHANGELOG lines before 2026-11-06 moved to the archive. Owner items: none blocking.
- The shot script aborts (rc 134) at exit after saving the PNGs: harmless.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
