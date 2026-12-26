# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-26 07:10
- 13 landed since 01:10 (GFX-518, WU-808, SIM-338, SIM-337, GFX-520, C-568, C-570, WU-809, SIM-340, WU-807, SIM-339,
  SIM-315, GFX-516). Reviewer last at a0b4180c (filed nothing). Claimed at run time: GFX-519; QA-311's claim is 01:24 (expired).
- Planner render `screenshot_first_hour.gd -- --region=qingshi_village` on 6ef3e912: GFX-520's props read quietly. One of
  two runs ended `Aborted` (exit 134), with tools/balance.sh running in another worktree -> WU-810 (also render_loop speedup).
- Planner ran `tools/balance.sh` on 6ef3e912 for SIM-337/339/315 and C-568/570; see the `[PLAN] baseline` commit.
- New: SIM-342 (spec file), SIM-343, SIM-344, SIM-345, SIM-346; WU-810 (spec), GFX-522, GFX-523, WU-811, WU-812; C-574, C-575;
  QA-317. DESIGN.md planner defaults 2026-12-26 (arranged matches, a grown child's help).

## Planner 2026-12-26 01:10
- 11 landed since 19:10 (C-571, SIM-333, SIM-320, WU-806, GFX-517, SIM-330, SIM-336, QA-287, C-569, GFX-512, SIM-334).
  Reviewer last at 3e4fa35b (filed nothing). Claimed at run time: GFX-518, WU-808. QA is back (QA-287).
- Planner render `screenshot_first_hour.gd -- --region=qingshi_village` on a75dae9f: GFX-517 props saturated orange, hay
  sacks peach domes, a trio on Xiao Ling's plate -> GFX-520 (spec file); the run ends `Aborted` (exit 134) after
  character_sheet.png (a balance run was going in parallel) -> WU-809 (spec file).
- Planner ran `tools/balance.sh` on a75dae9f (background) for SIM-320/333/336, C-569/571, QA-287; see the `[PLAN] baseline` commit.
- New: SIM-337/SIM-338 (spec files), SIM-339 armor (curious sim 0/10 wears armor), SIM-340, SIM-341, GFX-520/WU-809 (spec
  files), GFX-521, C-572, QA-316; C-568/C-570 spec'd; QA-311 moved up; SIM-330's abode evidence on SIM-157 in DESIGN.md.

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
