# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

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

## Planner 2026-12-05 12:10
- 10 landed (SIM-085, SIM-086, GFX-002, C-447, C-466, GFX-003, F-005e, GFX-004, GUIDE-354, END-001). Review through aba55c6d
  fixed two small things and filed QA-257 (balance after C-447/F-005e; I folded C-466/SIM-085/SIM-086's unrefreshed
  sections into it). Claimed at 12:10: SECT-050, NAME-001, GFX-005, GFX-317, WU-710, C-009b.
- Planner shots (1280x800, Qingshi day 1 Spring and Winter): the pack art reads well. Pack trees (48x48 at scale) cover the
  Village Outskirts exit and the crop field, Elder Mo's plate is missing in Spring -> GFX-322 (spec). The orange trunks
  under the blossom trees are the pack's own art, not a bad rect. The shot player is "Lin Feng" (NAME-001 renames it).
- New: GFX-319 Misty Forest pack art (spec), GFX-320 other regions' people + sect pools, GFX-321 facesets in talk,
  GFX-318 idle/strike frames, LIFE-002 arts add lifespan (spec, planner default in DESIGN.md), WORLD-008 stable villager
  haunts (spec), PERF-039 best-buy cache (spec), SIM-087 two years at the gate. END-002 spec'd (ready), F-005d ready.
- Owner items: none blocking; LIFE-002's numbers are a planner default.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
