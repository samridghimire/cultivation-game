# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-07 06:10
- 12 landed (C-465, GFX-336, SIM-094, SECT-063, SIM-096, GFX-337, QA-260, C-474, GFX-339, SIM-097, SIM-095, WU-717).
  Review through e8e8ce25, nothing filed. Claimed at 06:10: PERF-042 (third claim), GFX-338.
- Planner shots (1280x800, day 1 Spring: Qingshi, Misty Forest, Fallen Star; screens): regions read well. Left: procedural
  set pieces and 58-px Qingshi stones -> GFX-340 (spec); procedural item glyphs -> GFX-341 (spec); the world player is
  always Villager3 (male) and UI portraits are PixelFigure -> GFX-342 (spec).
- SIM-097: rank 2 unreachable in 5 years, and most seeds end under Meridian Rupture (x0.3) -> SIM-098 (spec), SIM-101
  (spec), C-476 (planner default in DESIGN: rank 2 ~2-3 years after rank 1). Owner items: none blocking.

## Planner 2026-12-07 00:10
- 9 landed (GFX-332, GFX-334, SIM-093, GUIDE-358, WU-711, C-473, SIM-092, GFX-333 parts 1-2, WU-716). Review through
  cfffdfb5: Zhi made a cultivator, QA-260 filed (P0 balance check). Claimed at 00:10: PERF-042, SIM-094, C-465 and a
  GFX-333 leftovers branch (its parts 3-4 now live in GFX-336).
- Planner shots (1280x800, day 1 Spring: Qingshi, marsh, both peaks; screens): WU-716 works. Left: marsh black boulders,
  Tian's clump, reeds -> GFX-336; peak L-lines, grey slab bars, terrace rects, rocks by Pedlar Kong -> GFX-337; procedural
  backdrops behind pack people on the duel stage/encounter card -> GFX-339; sect vignettes -> WU-717; Zhi/Heng sheets -> GFX-338.
- The outer contest's foes are not fellow disciples (owner answer SECT-046) -> SECT-063 (spec, stat copies so no balance
  move), then C-472 tunes. The combat report has a short summary mode (the screens shot shows the full blow list
  (CombatReport `_collapsed` + "every blow"); no task. Owner items: none blocking.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
