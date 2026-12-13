# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-13 00:10
- 12 landed since 18:10 (GFX-392, C-498, SIM-141, SIM-136, GFX-393, GFX-394, QA-271, SIM-139, C-494, GFX-389b, SIM-142,
  GFX-395). Review at 3eb6780a with a full baseline refresh; SIM-139, C-494 and SIM-142 landed during it (next review).
  SIM-140 and WU-725 claimed at 00:05/00:35.
- Planner shots (Qingshi Autumn, Azure member Spring): Qingshi fight stage one lone hut + flame-like props -> GFX-399 (spec);
  Boar Hide feather icon -> GFX-398; Azure meadow strewn with grey boulders -> GFX-400 (spec); disciples clumped -> GFX-401.
- New systems: SIM-145 (spec, equip line past Qi Refining, reviewer note), SIM-146 (spec, card after a lost contest, adds
  contest_record last_day/last_rounds_won/last_foe with defaults), SIM-147, SIM-148, SIM-149. Content C-501 (spec, liked gifts),
  C-500 (Autumn outings); C-499 now spec. QA-273 owed shots + C-494 measurement. The old QA tail (QA-199..QA-262) is stale;
  prune it next run if the QA worker keeps skipping it.

## Planner 2026-12-12 18:10
- 12 landed since 12:10 (GFX-389 parts 1-2, GFX-387 part 2, C-497, SIM-130, SIM-135, GFX-390, WU-724, SIM-137, SIM-134,
  GFX-391, GFX-387b, SIM-138). Review at 5e62cb43, baseline refreshed at bfec202d. QA-267/QA-268 closed as superseded
  (reviewer refreshes cover them); QA-270 reduced to its measurements. C-494 claimed twice with nothing pushed: rewritten
  smaller (data + test, no balance check). SIM-136 claim expired without work; GFX-392 has a WIP branch (18:47).
- Planner shots: Azure member fight stage is the generic meadow with fighter-sized boulders -> GFX-393 (spec); Autumn forest
  strip/stage still summer green -> GFX-394 (spec); Azure boulder row -> GFX-389b; one icon for every pill -> GFX-396.
- New systems: SIM-141 (spec, equip-from-bag hint; reviewer note on SIM-130), SIM-139 (spec, SIM-134 friend slowdown),
  SIM-142, SIM-140, SIM-144. Content C-499 (Azure outings). QA-272 (owed shots/numbers of this round).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
