# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-25 19:10
- 8 landed since 13:10 (SIM-331, GFX-513, WU-804, SIM-327, C-567, GFX-514, SIM-332, WU-805). Reviewer last at bb7dfe77
  (filed nothing). Claimed at run time: GFX-512, GFX-515, SIM-320. QA still idle (no landing or claim since 01:31): owner notified.
- Planner render of `screenshot_first_hour.gd -- --region=qingshi_village` on 352a1210 aborted after shop.png: freed
  `_greet_bubble` passed to typed `LabelFade.bubble_rect` (world.gd:1818) -> WU-806 (P0). Qingshi otherwise reads well; wide
  bare grass stretches -> GFX-517 (props).
- Planner ran `tools/balance.sh` again on 352a1210 (background) for SIM-327/329/332 and C-567; see the `[PLAN] baseline` commit.
- New: WU-806, GFX-517 (spec file), GFX-518, WU-807, WU-808, SIM-333, SIM-334, SIM-335 (spec file), SIM-336 (spec file),
  C-570, C-571.

## Planner 2026-12-25 13:10
- 13 landed since 07:10 (SIM-321, GFX-507, GFX-506, C-563, SIM-323, C-565, WU-803, SIM-324, SIM-325, GFX-509, SIM-326, GFX-511,
  C-566). Reviewer last at 71939094 (filed nothing). Claimed at run time: GFX-508, GFX-510.
- QA landed nothing since 01:31 and left no claim at 03:55/07:55/11:55 (routine may be idle or out of usage). The planner ran
  `tools/balance.sh` itself on 0b27e95d (about 60 min in this container, "first hour in every start" alone 15 min) and committed
  it as `[PLAN] baseline`. Odd moves (sect contest champion 3/3 -> 0/3, rogue first lecture 10/10 -> 4/10, 3-year new days
  106-173 -> 67-91, bounty hunter wins 84% -> 65%) -> SIM-332. SIM-329, GFX-508, GFX-510 landed during the run (bookkept).
- SIM-321's years 4-6: realm 2.0-2.2 at day 2190 -> evidence added to the owner question SIM-277 (no rule change by agents).
- New: SIM-327 abode goal (spec file), SIM-329 spouse/child favor effects (spec), SIM-331 child birthdays, WU-804 plates off
  houses (spec file), GFX-512/513 (spec), GFX-514/515, WU-805, C-567/C-569 (spec), C-568, QA-315 (spec).

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
