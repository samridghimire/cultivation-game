# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-20 01:10
- 12 landed since 19:10 (GFX-463, WU-745, SIM-210, C-526, C-527, SIM-221, WU-748, GFX-464, QA-286, SIM-223, SIM-224,
  WU-747). Reviewer last at b4695fd8 (green, no fixes). Claimed at run time: SIM-220 (stall short of Foundation).
- SIM-210: rank 1 needs 300 contribution AND an outer-contest win; the hints player does 1-2 missions before Foundation
  (SIM-227 names a doable mission toward the rank) and seeds 1/4 lose the contest final (SIM-228 measures).
- SIM-223/224 skipped the balance check; SIM-225 makes the sim act on the armour saving line and fixes the could-not-act
  classifier, SIM-226 runs the check after them (plus the reviewer's dead-code/weak-test notes).
- Planner shots: WU-745 Renown shows, WU-748 fine. New: GFX-467 pond jetty (six stumps in pale squares), WU-751 mission
  rows show pay, GFX-468 far houses on the fight stage, WU-749 QA-286's label overlaps, WU-750 owed shots; C-528/C-529.

## Planner 2026-12-19 19:10
- 12 landed since 13:10 (C-524, SIM-214, WU-742, SIM-216, GFX-462, SIM-215, WU-746, C-525, SIM-218, SIM-217, GFX-461,
  SIM-209). Reviewer last at 5f6dcdfd (green, no fixes). Claimed at run time: SIM-210, GFX-463, WU-745.
- Biggest finding is SIM-215's: with --practise, seed 9 sits at Qi Refining stage 8 on day 1417 (never Foundation). SIM-220
  (spec) is top systems; suspect the art-lag hint keeping the practise policy busy. SIM-221 then runs the balance check the
  reviewer asked for (SIM-216 + log-text commits) and bisects SIM-215's unexplained combat drift.
- SIM-209: armour at Foundation 3/10 because the hints player holds ~35 stones (SIM-223 armour saving line). The Foundation
  income question (SIM-164) stays the owner's.
- Planner shots (first_hour default, screens): GFX-462 (blue robe, own face), GFX-461 map icons, WU-746 names read right.
  New: GFX-464 Outskirts rocks (spec), WU-748 one realm plate at a time (spec). Woods card hedge is GFX-463 (claimed).
- New: SIM-220/221/223 (spec), SIM-219, SIM-222, SIM-224; GFX-464/WU-748 (spec), WU-747, GFX-465; C-527.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
