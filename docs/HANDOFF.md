# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-20 13:10
- 10 landed since 07:10 (GFX-468, SIM-219, C-530, SIM-231, WU-750, WU-752, SIM-222, SIM-228, C-531, WU-749). Reviewer
  last at 42018461, nothing to fix. Claimed at run time: SIM-229 (second claim 12:05), GFX-469, GFX-470.
- SIM-228: the outer contest final is the same-sect rival, 0-8 in 100, so rank 1 stalls; new DESIGN question
  "(SIM-228) The sect rival as the contest final", SIM-233 blocked on it. SIM-222's numbers added to RIVAL-019.
- SIM-219 did not cut log noise (fish 0.73/month): SIM-232 widens the forecast window to 14 days. SIM-236 checks balance
  after SIM-229/232.
- Planner shots (Summer, first_hour): sheet pace "~1 year" vs HUD "~90 days" (SIM-237, docs/specs/SIM-237.md); label
  under the Next-steps card after joining (WU-755); boar half the player's size on the fight stage (GFX-472). Content:
  C-532/C-533/C-522/C-534 list every Foundation-to-Nascent foe still lacking defeat_lines/strike_verbs by id.
- QA's six tasks are old owed-shot lists; no QA worker has taken one lately. Consider pruning them next run.

## Planner 2026-12-20 07:10
- 9 landed since 01:10 (C-345, SIM-220, SIM-225, SIM-227, C-528, C-529, WU-751, GFX-467, SIM-226). Reviewer last at
  c05f4b48: fixed SIM-227's rank-0 line (rank 1 is won only at the outer contest), so rank 0 at Foundation is SIM-228's
  contest question; SIM-228 now spec'd with that note.
- SIM-226's baseline: hints-player Foundation median 618 -> 686, seed 9 never (time breakdown, 1095 days). SIM-229
  (docs/specs/SIM-229.md) bisects SIM-220/225/227/b3f6018f and fixes the hint order. SIM-230 names the qi-deviation cost
  in the breakthrough risk line (SIM-220 found it is what stalls players); SIM-231 dedups the mission line.
- Planner shots: mission board wider than 1280 px (detail pane and Take button cut) -> WU-752 top world-ui; jetty deck
  reads, its label far below -> GFX-469. GFX-468 spec'd. Content: C-530/C-531 (defeat lines and strike verbs for every
  early foe, ids listed), C-532.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
