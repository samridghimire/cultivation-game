# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-30 13:10
- 8 landed since 07:10 (SIM-384, SIM-395, C-597, WU-849, QA-326, GFX-559, SIM-387, WU-851). Reviewer last at c64c5d11,
  filed nothing. Live claims: SIM-393, SIM-394, GFX-558, WU-850, C-598.
- Planner rendered the walkthrough on 95a8639a (opened 03, 09, 10, 12, 14, 16, 18, 24) and the marsh. Shot 14 still shows
  all 13 swings despite WU-851 -> WU-852 (top world-ui). Shot 12 has a ghost frame the size of the breakthrough window
  behind the encounter -> WU-853. Shot 24: five Deadly rows lead the mission board -> WU-854.
- New planner default (DESIGN.md): fight tactics Press/Steady/Guard (SIM-396 spec in docs/specs, then SIM-397/398/399,
  WU-855, C-601). Steady = today's numbers so nothing moves until C-601 gives foes styles.
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-30 07:10
- 13 landed since 01:10 (GFX-554, SIM-389, GFX-555, WU-847, SIM-388, WU-846, C-596, WU-845, SIM-368, SIM-391, QA-325,
  WU-848, GFX-557). C-595 dropped: hp is fresh at every fight (C-596's worker found it), so SIM-381's 'costly' clause is
  wrong too -> SIM-395 (planner default in DESIGN.md, top systems). Reviewer last at d0aad61a, filed nothing; its note on the
  double breakthrough result became WU-849 (top world-ui).
- Planner rendered the walkthrough on 9476d0a9 (opened 01, 08, 09, 13, 14, 26, 28, 30) and screenshot_regions (market, marsh,
  ridge). New: GFX-559 (labels near the player only), WU-851 (fight log collapses plain swings), SIM-393, SIM-394, GFX-558,
  WU-850, GFX-560, C-598, C-599, QA-326. The shot-30 sect trial line is the player's own promotion: kept, reworded in SIM-395.
- Live claim at 07:10: SIM-384. Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
