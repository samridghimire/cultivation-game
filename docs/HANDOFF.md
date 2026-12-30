# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-30 07:10
- 13 landed since 01:10 (GFX-554, SIM-389, GFX-555, WU-847, SIM-388, WU-846, C-596, WU-845, SIM-368, SIM-391, QA-325,
  WU-848, GFX-557). C-595 dropped: hp is fresh at every fight (C-596's worker found it), so SIM-381's 'costly' clause is
  wrong too -> SIM-395 (planner default in DESIGN.md, top systems). Reviewer last at d0aad61a, filed nothing; its note on the
  double breakthrough result became WU-849 (top world-ui).
- Planner rendered the walkthrough on 9476d0a9 (opened 01, 08, 09, 13, 14, 26, 28, 30) and screenshot_regions (market, marsh,
  ridge). New: GFX-559 (labels near the player only), WU-851 (fight log collapses plain swings), SIM-393, SIM-394, GFX-558,
  WU-850, GFX-560, C-598, C-599, QA-326. The shot-30 sect trial line is the player's own promotion: kept, reworded in SIM-395.
- Live claim at 07:10: SIM-384. Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-30 01:10
- 10 landed since 19:10 (SIM-373, SIM-386, SIM-385, GFX-553, QA-324, SIM-365, WU-844, WU-843, C-593, SIM-372). Reviewer
  last at 70163b7f (filed nothing). QA is alive again (QA-324 landed); QA-323's balance refresh is now top QA.
- Planner re-ran the walkthrough on 56b333d4, opened 01, 05, 08, 09, 13, 23, 28, 30. WU-844 reads right (23, 30). New:
  SIM-388 (shot 30 boar line survived SIM-385: other kind, top systems), WU-846 (breakthrough window shows no result, top
  world-ui), WU-847, WU-848 (fight window empty block, shot 13), GFX-557 (title pavilion floats), SIM-389-391, C-597
  (new planner default in DESIGN.md: Sun caps at 150), QA-325 (layout guard test).
- Inner disciples see the outer-sect contest row: by design (Sects.contest_check: first two ranks), not filed.
- Live claims at 01:10: SIM-368, GFX-554, GFX-555. Owner questions unchanged.

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
