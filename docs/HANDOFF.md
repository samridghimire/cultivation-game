# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2027-01-02 07:10
- 12 landed since 01:10 (SIM-439, SIM-435, C-613, QA-337, GFX-577, SIM-437, GFX-576, SIM-433, WU-883, SIM-436, WU-882,
  C-611). Reviewer last at aaf881b5, nothing filed. Live claims: WU-887, WU-888, WU-889.
- Walkthrough (29 s) + all regions on 666b04c7: shot 24 fixed (style line + pips read), marsh reads, ~10 plates at the
  crossroads. Azure Peak and Myriad Ridge look like lawns -> GFX-578 (spec file), GFX-579. Shot 13's fight card has an
  empty log gap -> WU-892. Shot 28's Journal gap is WU-889 (claimed).
- Systems was down to one task: added SIM-440 (contest odds after SIM-435, top, spec), SIM-442 (Headman Zhou as an NPC,
  spec file), SIM-445 (first craft job by day 7), SIM-443 (hint follower's empty months 9-12), SIM-441 (craft d180 parity,
  after C-609). Content: C-614 Doctor recipes (spec); C-609 now includes blacksmith. QA-335 rewritten to cut test.sh
  (workers report 40-45 min per run).
- Planner defaults 2027-01-02 07:10 added (SIM-442, SIM-441, C-614, SIM-440). Owner questions unchanged.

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

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
