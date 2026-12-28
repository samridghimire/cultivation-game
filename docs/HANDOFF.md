# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-28 13:10
- 10 landed since 07:10 (SIM-371, QA-316, GFX-539, WU-827, WU-828, C-589, SIM-376, GFX-540, SIM-375, C-590). Reviewer last
  at adf562b2 (filed nothing). Claimed at run time: SIM-365, GFX-541, WU-829. SIM-367/368/370 claims expired unlanded.
- Planner re-ran WU-826's walkthrough on 3cdb2efa and opened all 12 shots. Two real bugs -> top fixes: SIM-377 (data NPC
  elder_gong is a mortal aged 78 > lifespan 70, dies on day 3 of every new game, killing C-583/C-585's stories; no
  validation of NPC ages) and WU-830 (creation pre-fills 'Han Li', a reserved famous protagonist, CLAUDE.md rule 9).
  Shots 05/06 (WU-827, SIM-375) read well. New: WU-831 (8 more walkthrough moments, spec file), WU-832 (trial card perk
  wall -> rows), WU-833 (blank band over the opening dream), GFX-543 (FX renders, element colour, snow), C-591/C-592
  (demonic road and first season), QA-321.
- `tools/balance.sh --check` on 3cdb2efa: only RNG-path shifts from C-589's new market road happenings (curious-player
  lines/month +0.1, road encounter ids, 3-year seeds 1/6/9 reach Foundation at other months, seed 1 fails it 5 times);
  no rule moved. SIM-376's rogue numbers matched its own refresh. Baseline refreshed from the check's diff (`[PLAN] baseline`).

## Planner 2026-12-28 07:10
- 6 landed since 01:10 (SIM-369, WU-823 parts 1-2, C-588, GFX-538, WU-825, WU-826). Reviewer last at f234a822 (filed
  nothing). Claimed at run time: SIM-365, SIM-367 (failed try on `claude/wip-sim367-unlanded`), SIM-371, GFX-539, QA-316.
- WU-826's walkthrough (tests/sim/screenshot_walkthrough.gd, 12 shots of a new game) is the best first-hour check we have:
  its flaws became WU-827 (chore result card + banner + meditation gains, spec), WU-828 (journal order, Azure arrival,
  dream plates, spec), GFX-541 (breakthrough window in pack art), SIM-375 (meditation 'days left' line, spec), C-590
  (result lines for 11 chores). GFX-542 puts the HUD cards in the pack's unused Ui/Theme Wood frame (after GFX-541).
- WU-829: forest daughter's plate (WU-823 part 3). QA-320: SIM-369 rogue trace, C-588 reach, GFX-538/WU-825 renders.
- `tools/balance.sh --check` on dcb32a1b: SIM-369 lifted the stay-rogue d90 earnings to 105 (target 90) but the hints
  rogue now only does headman errands and buys qi pills: first friend never (was d36), no exploring, all seeds identical,
  quiet stretches longer -> SIM-376 (top of systems). Also C-588's bog_leech_swarm row, a bounty-sim RNG shift and a
  tie reorder in the combat table. Baseline refreshed from the check's diff (`[PLAN]` commit).

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
