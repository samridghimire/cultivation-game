# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-31 13:10
- 8 landed since 07:10 (GFX-564, SIM-410, GFX-565, SIM-409, WU-859, WU-861, QA-323, GFX-566). Reviewer last at 554ef609,
  fixed the bounty-board tactic row. Live claims: C-601 (11:25, second try), SIM-411, GFX-567; C-602's claim expired.
- Systems and world-ui had no unblocked task left besides claims. New: SIM-413 (loss cost on the tactic row, spec),
  SIM-412 (Appraising Eye reads styles, spec), SIM-414 (Auto default); WU-862 (rivals on Foes page + board styles, spec),
  GFX-568 (plate home under sprite, spec), GFX-569, WU-863, WU-864; QA-329 (baseline after SIM-409 + 0/10 road happenings).
- Walkthrough rendered on 6c96f42a (03, 12, 13, 14, 18, 21, 26, 30). The tactics chain still hangs on C-601: if its
  second claim also expires, split it into two content tasks (Mortal + Qi Refining foes first).
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-31 07:10
- 8 landed since 01:10 (GFX-562, GFX-561, SIM-404, SIM-393, WU-858, WU-857, WU-860, GFX-563). Reviewer last at d991d79b,
  fixed WU-858's submenu reset and GFX-562's lift. Live claims: C-601 (03:25, near expiry), GFX-564.
- Planner rendered the walkthrough on bbe03c22 (03, 12, 18, 21, 24, 28, 30). 21 reads as a sect; 28 one Propose row; 24
  centred. 12 has props but no cart (GFX-566). 30: place plates pushed off their own sprites, apothecary plate on the
  bounty board (GFX-565, top world-ui).
- Systems were all gated on C-601: SIM-409 freed (no C-601 dependency) and spec'd; new SIM-410 (loss cost by tactic) and
  SIM-411 (Auto tactic), planner defaults in DESIGN.md. QA landed nothing for 24h: QA-323 trimmed to the baseline refresh.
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
