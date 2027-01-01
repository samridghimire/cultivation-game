# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2027-01-01 13:10
- 11 landed since 07:10 (GFX-571, C-607, SIM-424, SIM-422, WU-873, QA-328, SIM-418, WU-875, GFX-572, WU-876, C-605).
  Reviewer last at 0ce423d9, fixed an autosave mid contest; nothing else filed. Live claims: SIM-419, WU-874.
- Walkthrough rendered on 03958812 (10, 13, 14, 22, 24, 26, 27). New from it: WU-877 (mission board + crafting round 3,
  docs/specs/WU-877.md), WU-878 (fight report recap). New chains: SIM-426 craft_jobs -> WU-880 (Journal) / WU-883 (map);
  SIM-427 contest stakes + WU-874 -> WU-882 (pips); C-610 styles the outer-contest foes before SIM-425; C-609 rank-3 jobs;
  GFX-573 renders the craft marker; QA-335 fuzz speed.
- Looked at real audio: the Ninja Adventure audio is not in our copy, itch.io is blocked by the proxy and the GitHub
  sample repo has only 4 tracks with no licence file, so no sound task yet (audio stays procedural).
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2027-01-01 07:10
- 10 landed since 01:10 (C-604, SIM-417, SIM-420, WU-869, SIM-421, C-606, SIM-416, WU-870, WU-871, WU-872). Reviewer last at
  5fb952c5, nothing filed. Live claims: SIM-418 (finished `[SIM-418]` commit on claude/SIM-418-doctor-keeps-earning-rebased,
  not on main), SIM-402 (WIP on claude/SIM-402-tactics-retry), GFX-571.
- Walkthrough rendered on 53a87e27 (05, 13, 16, 17, 18, 22, 24, 25, 26, 27) plus screenshot_regions (qingshi, misty, myriad).
  New: SIM-422 (contest one bout at a time, docs/specs/SIM-422.md) -> WU-874 (between-bout card) -> C-608 (crowd lines) and
  SIM-425 (does it matter, sim); SIM-424 (tactic row names Auto's pick, spec); SIM-423; WU-875 (windows round 2, spec);
  GFX-572 (Myriad court, spec); WU-876 (craft job marker, spec).
- QA: dropped QA-319/320/321/322/327 (stale owed checks); QA-328 cut to two harness fixes; new QA-330..334. If QA still
  lands under one task a day, merge QA-330/331 next run.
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
