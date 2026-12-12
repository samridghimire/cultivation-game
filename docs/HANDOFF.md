# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-12 12:10
- 11 landed since 06:10 (GFX-386, GFX-387 part 1, SIM-133, C-496, SIM-131, GFX-388, WU-723, QA-269 (1), SIM-129, GFX-384,
  SIM-123); the stalled SIM-129/SIM-123/C-496 all landed. Review at e5948c1d, baseline refreshed there; QA-269, SIM-129 and
  SIM-123 landed after it with no check -> QA-270 (top of qa, also their owed measurements). QA-269 row kept for (2)+(3).
- Planner shots as a Pavilion member: market fight on Qingshi's meadow -> GFX-390 (spec); HUD cuts "Junior Stew..." and
  orphans "sect chamber" -> WU-724 (spec); Envoy Hall bare plank square -> folded into GFX-387b; market ground is meadow
  grass -> GFX-392. Journal (WU-723 fold) and character sheet read well.
- Systems restocked: SIM-130/C-494 now ready (SIM-129 landed), SIM-135 (sim trains for the contest, spec), SIM-136 (days
  270-420, spec), SIM-137 (reviewer note: clause sees today/people), SIM-138 (rogue days 90-180). C-498 marsh/city outings.

## Planner 2026-12-12 06:10
- 8 landed since 00:10 (C-495, SIM-127, SIM-128, GFX-381, GFX-382, GFX-383, SIM-132, GFX-385). Review at 5d659e44, baseline
  refreshed. Stalled on tests: SIM-129 (2 runs), SIM-123 (2 runs), C-496 (1 run): rows now point at the branch work and say
  land the green part first. If they stall again, split them further (code+tests vs measurement/balance as a QA task).
- Planner shots as a Blood Lotus member in the marsh: meadow look -> GFX-387 (spec), sunny fight stage + stray bar -> GFX-388
  (spec), short lecture line cut at "(the" -> SIM-123 (4), Qingshi season tasks in the far journal -> WU-723.
- New: SIM-123 rewritten (spec, marsh-aware card), SIM-133 (spec, contest-wait card), SIM-134, GFX-389 (leftovers).

## Planner 2026-12-12 00:10
- 10 landed since 18:10 (GFX-374, GFX-375, C-483, GFX-378, SIM-126, SIM-125, GFX-377, SIM-124, GFX-379, GFX-380). Review at
  d4e52df7. Claimed: C-495, SIM-123, SIM-127. SIM-126 never ran a balance check -> folded into QA-268.
- Planner shots: Winter trees = white blobs on the pack's orange root band -> GFX-381 (spec); duel backdrop houses at fighter
  height, encounter strip posts -> GFX-382 (spec); shrine dark box/no roof, fence not around the field -> GFX-383 (spec);
  GFX-384 (portrait frame), GFX-385 (mountain seasons), GFX-386 (market's empty corner). Marsh Winter, HUD, journal fine.
- Rogue: SIM-129 (spec; friend lines vs explore goal, sims pass events), SIM-130 (spec; first gear: a 25-stone sword exists,
  the sim never buys), C-494 after SIM-129. Blood Lotus poor roots never reach rank 1: treated as intended per the owner's
  F-005d answer; SIM-131 makes the card say what raises the odds. New content: C-496 (outings), C-497 (Winter encounters).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
