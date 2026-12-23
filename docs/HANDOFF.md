# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-23 19:10
- 12 landed since 13:10 (GFX-485, QA-297, WU-789, WU-793, SIM-292, SIM-288, GFX-487, SIM-289, C-553, WU-794, SIM-290,
  SIM-291). Reviewer last at 20e0fdaa; it filed its baseline task as QA-308, an id already taken -> renumbered QA-309 (P0).
  Claimed at run time: GFX-486, WU-791.
- Planner shots (regions + screens): WU-793/WU-794 fixes show; Azure Peak still one copied rock, Beast Ridge three
  boulders (GFX-488); ridge court flat, no height (GFX-489). Region shots scale the whole map, so WU-797 adds camera views.
- SIM-288 reached 5/10 first gear -> planner default (DESIGN.md): a weapon in each sect's welcome (C-555). C-553 found
  its premise wrong (places already roll >= 8 a season) -> C-554 rewritten to seasonal-only counts. Three more missions
  send Foundation disciples at QR1 foes (patrol foxes, both war calls) -> SIM-294 with a load-time rule.
- SIM-293 no longer waits on QA-307 (it measures itself). QA-309 goes before QA-307.

## Planner 2026-12-23 13:10
- 10 landed since 07:10 (GFX-484, C-551, C-552, WU-790, SIM-285, SIM-286, SIM-284, C-546, WU-792, SIM-287). Reviewer last
  at 206d2f4f (wired SIM-281's all-dry line). Claimed at run time: WU-789 (two claim branches), GFX-485.
- Planner shots: WU-790's fixes are not in the real screens (season rows all hourglass; crafting long source block still
  there) -> WU-793 (test through GameState, not hand-made dicts). Azure's upper third a pale wash -> GFX-487. Clearing
  stumps orange -> GFX-486. Map chip on ridge plate + reviewer's row_kind note -> WU-794.
- SIM-286's question decided as a small planner default (DESIGN.md): Pedlar Feng sells the Iron Sword -> SIM-288.
  Baseline: Foundation year foes are 385/697 Fog-Antler Stag although every roamer pool caps it at qi_refining -> SIM-292
  (find the path). Beast Ridge acted x358 in 3 years -> SIM-289; C-553/C-554 fill seasons at the two sect mountains.
- QA-307 (the fresh-explore measurement) is still open and gates SIM-293.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
