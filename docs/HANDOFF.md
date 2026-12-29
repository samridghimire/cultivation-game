# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-29 07:10
- 8 landed since 01:10 (SIM-380, SIM-379, GFX-545, GFX-547, WU-836, WU-837, GFX-548, SIM-367 part 1). Reviewer last at
  2e6cc7d1 (added an encounter `sect` field for C-592 itself, filed nothing).
- Planner re-ran the 28-shot walkthrough on 7e26af9f and opened 03, 05, 12, 14, 21, 26, 27, 28. WU-837 (landed without a
  render) broke shot 05: the reward row label sits in an HBox with SHRINK_CENTER + autowrap, so it wraps per glyph -> WU-838
  top fix. Workers keep landing visual tasks unrendered (WU-837, GFX-548): the specs now say "render and open shot N".
  New: SIM-381 (Easy 96% but 8/50 hp left), WU-839 (sect hall menu), GFX-549 (HUD name cut), GFX-550, GFX-551, WU-840,
  SIM-382, QA-323 (balance --check owed since SIM-367/370/374/379).
- No balance run this round.

## Planner 2026-12-29 01:10
- 8 landed since 19:10 (WU-833, SIM-378, GFX-542, WU-834, SIM-370 part 1, SIM-374, C-592, GFX-544). Reviewer last at
  854ed375 (filed nothing). SIM-365's 18:06 claim expired unlanded (note added to its row).
- Planner re-ran the walkthrough on 091aeee8, opened 03, 05, 07, 08, 16, 18, 19. Good: dream strip, framed cards, bag/sheet,
  Elder Mo goal ticks off. GFX-544 shares Villager3 with the world sprite, but on the stage the hair reads grey (cause not
  found: shade, modulate or night tint) -> GFX-547, which also moves every other modal to card_style. New: SIM-379 (report at
  the hall + favor-tier 'new' marks), SIM-380 (item plurals, bottleneck pace line), WU-836 (shots 21-28), WU-837 (result card
  icons), GFX-548 (keycaps/pad glyphs), C-594 (rumours), QA-322.
- No balance run this round (C-592 is once-only sect happenings; SIM-370 changed card order, which moves sim RNG paths: the
  next baseline refresh should expect first-hour/sect-year drift from SIM-370 and SIM-374).

## Test and sim tools
- WU-810: every screenshot script needs `--fixed-fps 60` in its command (it draws only the 5 frames before each shot via `RenderingServer.render_loop_enabled`; remove that switch if the game gets GPU particles).
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
