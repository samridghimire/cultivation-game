# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-27 07:10
- 9 landed since 01:10 (SIM-356, SIM-357, WU-817 without its renders, C-582, GFX-529 part, SIM-355, GFX-526, QA-311,
  GFX-528). Reviewer last at cd851015 (filed nothing). Claimed at run time: SIM-343 (second claim 04:05), WU-818 (06:35).
- Planner render `screenshot_first_hour.gd -- --region=qingshi_village` on d65dfe11 (cold, after import, exit 0, so
  WU-816's fix holds): hud_arrival and combat_report read well; a 'Hea...' label cut by the Next steps card. Four region
  checks in a row fixed plates one offset at a time; WU-819 makes it one rule (people's plates inside the screen, off panels).
- SIM-355 numbers: first grandchild ~d1174, so no grandchild can be matched within 3300 days; SIM-359 targets training only.
- New: SIM-359, SIM-361 (alliance aid; DESIGN default added), SIM-362 (first 90 days), SIM-360 (stay-rogue); WU-819 (spec
  file), WU-820, GFX-531, GFX-532; C-584 (spec); GFX-530 and C-581 spec'd. No balance run this time.

## Planner 2026-12-27 01:10
- 13 landed since 19:10 (C-575, WU-814, C-577, SIM-341, SIM-353, WU-815, SIM-354, GFX-527 part 1, C-578 question only,
  C-579, SIM-352, WU-816, GFX-523 part 1). Reviewer last at 3bddba24 (filed nothing). Claimed at run time: SIM-343
  (22:20). GFX-526's claim expired with part (b) finished on its branch (667d2c16, unlanded): the row says cherry-pick it.
- QA-311 and QA-307 moved to the systems role (systems workers run ~20 times a day, QA ~6 and lands rarely).
- New: SIM-357 (spec file), SIM-356 (spec file), SIM-358 (baseline drift); SIM-355 spec'd; WU-817 (spec file), GFX-529
  (spec), GFX-528 spec'd, GFX-530, WU-818; C-582 (spec), C-583 (spec), C-581; C-580 blocked on the new C-578 question.
- Planner balance check: `tools/balance.sh --check` on 97a3eb87 (~52 min) moved most sections; the baseline is refreshed
  from it (second [PLAN] commit). SIM-353 explains the family sections (match line 0/10 -> 10/10); the rest (curious
  years QR9 791 -> 703, Foundation by m24 5/10 -> 4/10, Treasure Pavilion rank 1 0/3 -> 2/3) is SIM-358's to attribute.

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
