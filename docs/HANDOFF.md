# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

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

## Planner 2026-12-05 18:10
- 10 landed (QA-257, GFX-005, WU-710 part 1, NAME-001, LIFE-002, WORLD-008, END-002, GFX-320, C-467, PERF-039). Review
  through 61b3197f fixed END-002's blocking and GUIDE-354's duty gate in place; nothing filed. P0 reviewer table is empty.
  Claimed at 18:10: GFX-321, GFX-322, SECT-050 (third claim, a WIP branch exists), SIM-087. C-009b and GFX-317 claims lapsed.
- Planner shots (1280x800, day 1 Spring: Fallen Star, Azure Peak, Misty Forest): pack people everywhere, but GFX-320 used
  off-genre sheets (Caveman, Eskimo, Sultan, Knight, Gladiator, Camouflage) -> GFX-323 (spec: allowlist + stale cache).
  Misty Forest mixes placeholder clumps with pack pines (GFX-319). Fallen Star's card covers the NE stalls at 1280x800.
- New: GFX-323 (spec), PERF-040 (spec, hints() still 19-68 ms), LIFE-003 years-to-next-realm vs. years left, WU-712
  report before epilogue, WORLD-009 storm shelters, SECT-051 contest on the card, C-468 keepers' names. F-005d and WU-711 got notes.
- Owner items: none blocking. The import in a fresh container hangs after "loading_editor_layout" DONE: kill godot and go on.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
