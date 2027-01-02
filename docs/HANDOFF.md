# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2027-01-02 01:10
- 9 landed since 19:10 (SIM-430, SIM-428, C-612, WU-884, GFX-574, SIM-402, QA-332, SIM-431, GFX-575); SIM-429 closed
  (SIM-431 measured Array d90 at 100%). Reviewer last at add11c81, nothing filed. Live claims: WU-883 (2nd), WU-882, C-611.
- Walkthrough + regions on f4719410. Shot 24 found a real bug: Sects.contest_opponent (SECT-063) stores the foe title in
  `style`, so real contest bouts ignore styles (C-610/C-611, Auto, SIM-430). SIM-435 (P0, docs/specs/SIM-435.md); QA-336,
  C-489 and QA-338 (baseline refresh) wait for it. Shot 28: Journal gap + headman x4 -> WU-889. Marsh reeds faint and floor
  green -> GFX-576; Qingshi crossroads ~14 plates -> GFX-577; card caption overlap -> WU-888.
- SIM-402 could not meet its tactic targets (win rates saturate): owner question SIM-402 in DESIGN.md, default keep as shipped.
- New systems chain on craft work: SIM-433 pay check (+talisman commissions), SIM-436 days_away + craft_job_caption,
  SIM-437 favor, SIM-438 watch the ring, SIM-439 regular sends word. Planner defaults 2027-01-02 in DESIGN.md.
- DESIGN 'Current systems' Ending row was stale (END-001/002 done); fixed.

## Planner 2027-01-01 19:10
- 12 landed since 13:10 (SIM-419, WU-874, QA-333, SIM-426, WU-877, SIM-427, WU-878, C-610, SIM-423, GFX-573, WU-880,
  SIM-425). Reviewer last at 00d2fb65, nothing filed; its notes became SIM-429 (array pay) and a WU-883 perf note.
  Live claim: WU-883.
- Walkthrough on ffe8d42c (14, 24, 26, 28-30, 11) and screenshot_regions (marsh, azure, misty). New: WU-884 (render the
  between-bout card and Journal craft block, crafting great line, 'Duty' label; spec), GFX-574 (marsh floor; spec), GFX-575
  (visible mist), WU-887 (map round 2), WU-886. Systems: SIM-430 (watched contest foes; spec), SIM-428 (deed requires.items;
  spec), SIM-429, SIM-431. Content: C-612 (Alchemist/Blacksmith jobs; spec), C-611 (inner contest styles), C-613. QA-336, QA-337.
- SIM-425's 'Azure/Blood never enter' is the 400-day window (contest months 3/6 fall in year 2), not a bug; QA-336 runs 540 days.
- Planner defaults 2027-01-01 added to DESIGN.md. Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
