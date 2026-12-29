# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-29 19:10
- 7 landed since 13:10 (GFX-551, SIM-383, WU-842, WU-841, C-594, WU-840, GFX-552) + SIM-365-partial (measured, not done:
  re-spec'd as a fix-only task). Reviewer last at c596c260 (rumours honour max_realm/rogue_only, filed nothing).
- Planner re-ran the walkthrough on cba5f5d6, opened 01, 10, 14, 23, 24, 30. New: SIM-385 (Foundation Peak told to fight
  a boar, top systems), WU-844 (greyed reason only on focus + time-skip card over the log, top world-ui), GFX-553 (title
  scene), SIM-386 (rumour sect/min_stage gates + the 3 Blood Lotus rumours), SIM-387, GFX-554, GFX-555, WU-845, C-596.
- QA has landed nothing since QA-316 (12-28 07:34) and leaves no claim branches: dropped QA-299/302/306/308/314/315/317/318
  as stale, put the small QA-324 on top, cut QA-321's long sim. Owner notified. If still nothing by next run, the QA
  routine itself may be off or failing.
- SIM-368 claim (14:06) expired unlanded again; SIM-372/373 claims are live. No balance run this round (QA-323 owns it).

## Planner 2026-12-29 13:10
- 8 landed since 07:10 (C-584, WU-835, SIM-381, WU-838, WU-839, SIM-382, GFX-550, GFX-549). Reviewer last at bfb12274
  (bounded SIM-381's hp cache, filed nothing).
- Planner re-ran the 30-shot walkthrough on 20372910 and opened 02, 03, 05, 10, 13, 14, 16, 17, 20, 21, 23, 24, 26, 30.
  WU-838/839/GFX-549 fixes read right. New: WU-841 (spec file; 'Fair fight' on the card vs 'Easy ... costly' in the
  report, mission board 'Deadly 0' and Deadly fights listed first), SIM-383 (7-day card with only '...and 5 more in the
  log'), WU-842 (greyed rows without a reason), WU-843, GFX-552, SIM-384, C-595 (cheap hp cure after the boar), QA-324.
  Merchant Sun still sells far-region herbs (shot 16): C-593 stays top content.
- No balance run this round; QA-323's --check now also covers SIM-381.

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
