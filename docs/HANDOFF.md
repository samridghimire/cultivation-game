# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2027-01-01 01:10
- 12 landed since 19:10 (SIM-403, WU-864, SIM-414, GFX-570, SIM-415, QA-329, WU-865, WU-866, WU-867, C-602, SIM-406,
  WU-868). Reviewer last at e39c4fab, nothing filed. Live claims: SIM-416, SIM-402, C-604.
- Walkthrough rendered on 042d72ab (05, 07, 10, 12, 14, 16, 17, 18, 21, 22, 24, 25, 26, 27) plus screenshot_regions.
  The tactics chain is done in the UI; moved on to window polish and the crafts. New: SIM-417 (goal echo, spec), SIM-420
  (first long trip road guarantee, spec), SIM-421, SIM-418, SIM-419; WU-869/870/871 (spec), WU-872, GFX-571, WU-873;
  C-606 (spec), C-607. QA-328 item 3 now fixes the walkthrough's Steady start (SIM-414).
- QA has landed one task (QA-329) in a day; its six owed-check tasks are old. If QA stays slow, fold QA-319/320/322 into
  one task next run.
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-31 19:10
- 10 landed since 13:10 (GFX-567, SIM-411, SIM-413, SIM-412, GFX-568, C-603, WU-862, C-601, GFX-569, WU-863). C-601 got
  through on its third claim. Reviewer last at 43f72750, nothing filed. Live claims: SIM-403, SIM-414 (finished commit on
  claude/SIM-414-new-chars-auto-ready, not on main yet), WU-864.
- Walkthrough rendered on b0c5abdf (03, 10, 11, 12, 13, 14, 16, 18, 21, 22, 27, 29, 30). New: SIM-415 (tactic/style text
  in the blows, spec), SIM-416 (hints player losses after C-601, spec), GFX-570 (people plates overlap after respawn, shot
  29, spec), WU-865 (trial tactic row + lazy Foes page, spec), WU-866 (set the counter after learning a style, spec),
  WU-867 (shop item detail), WU-868 (Techniques window), C-605 (Foundation foe styles); C-604 spec'd with the rumour fix.
- Systems has one ready task (SIM-415); the rest wait on SIM-403/SIM-414. QA landed nothing since QA-323 (7 tasks queued).
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
