# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-12 18:10
- 12 landed since 12:10 (GFX-389 parts 1-2, GFX-387 part 2, C-497, SIM-130, SIM-135, GFX-390, WU-724, SIM-137, SIM-134,
  GFX-391, GFX-387b, SIM-138). Review at 5e62cb43, baseline refreshed at bfec202d. QA-267/QA-268 closed as superseded
  (reviewer refreshes cover them); QA-270 reduced to its measurements. C-494 claimed twice with nothing pushed: rewritten
  smaller (data + test, no balance check). SIM-136 claim expired without work; GFX-392 has a WIP branch (18:47).
- Planner shots: Azure member fight stage is the generic meadow with fighter-sized boulders -> GFX-393 (spec); Autumn forest
  strip/stage still summer green -> GFX-394 (spec); Azure boulder row -> GFX-389b; one icon for every pill -> GFX-396.
- New systems: SIM-141 (spec, equip-from-bag hint; reviewer note on SIM-130), SIM-139 (spec, SIM-134 friend slowdown),
  SIM-142, SIM-140, SIM-144. Content C-499 (Azure outings). QA-272 (owed shots/numbers of this round).

## Planner 2026-12-12 12:10
- 11 landed since 06:10 (GFX-386, GFX-387 part 1, SIM-133, C-496, SIM-131, GFX-388, WU-723, QA-269 (1), SIM-129, GFX-384,
  SIM-123); the stalled SIM-129/SIM-123/C-496 all landed. Review at e5948c1d, baseline refreshed there; QA-269, SIM-129 and
  SIM-123 landed after it with no check -> QA-270 (top of qa, also their owed measurements). QA-269 row kept for (2)+(3).
- Planner shots as a Pavilion member: market fight on Qingshi's meadow -> GFX-390 (spec); HUD cuts "Junior Stew..." and
  orphans "sect chamber" -> WU-724 (spec); Envoy Hall bare plank square -> folded into GFX-387b; market ground is meadow
  grass -> GFX-392. Journal (WU-723 fold) and character sheet read well.
- Systems restocked: SIM-130/C-494 now ready (SIM-129 landed), SIM-135 (sim trains for the contest, spec), SIM-136 (days
  270-420, spec), SIM-137 (reviewer note: clause sees today/people), SIM-138 (rogue days 90-180). C-498 marsh/city outings.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
