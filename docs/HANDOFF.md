# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-21 01:10
- 11 landed since 19:10 (SIM-236, C-535, SIM-238, SIM-240, GFX-475, GFX-473, SIM-239, SIM-241, C-533, GFX-471, WU-757).
  Reviewer last at de84f596, nothing to fix. Claimed at run time: SIM-242, WU-756, QA-296.
- Undone halves: SIM-238 skipped its sim measurement -> SIM-243 (points at SIM-238.md parts 1-2); SIM-240 skipped items 3-4
  -> SIM-244 (docs/specs/SIM-244.md). SIM-239's fish forecast at 0.45/month accepted as close enough (no task).
- Planner shots (screenshot_regions, Winter first_hour): every non-Qingshi start shows 'Qingshi (10d): task, Peach-Blossom
  Bream' on day 1 (SIM-244); Azure terrace has two loose stair pieces and a faint edge (GFX-476); ridge flat (GFX-474);
  plates: Outskirts/diamond, Night Market roof, Ji far below his stall, Pill Pavilion over an NPC (WU-758). The winter
  'Peach Blossom Petal by the path' line is the shot script's day-0 message, not a forage bug (Foraging filters seasons):
  QA-297 cleans the shots up.
- Fewer world-ui rows than 6 ready (4 + WU-756 claimed): add one next run if GFX-476/WU-758 land.

## Planner 2026-12-20 19:10
- 11 landed since 13:10 (GFX-469, GFX-470, SIM-229, SIM-232, WU-754, WU-755, SIM-237, C-532, SIM-235, SIM-230, GFX-472).
  Reviewer last at 5b8d32a2, nothing to fix. Claimed at run time: SIM-236, GFX-471.
- SIM-229: not a hint-order bug; the hints sim attempts Foundation at 24-32 in 100 with no pill. SIM-238 (spec) measures a
  patient policy and adds a 'long shot' line naming the pill; kept as hint tuning (no owner question) because the spec lets
  the numbers decide. SIM-240 (spec): the contest goal held the HUD Goal line for x382 weeks in the 3-year sim.
- GFX-472's `stage_size_rule` substring bug: 'crow' in 'crown' -> broken_crown_crane / storm_crowned_ram_elder draw small;
  C-535 tags great beasts and fixes the match.
- Planner shots (Autumn first hour + screenshot_regions): first hour reads fine; Azure Peak and the Ridge read flat ->
  GFX-473 (spec, new `terrace` landmark) then GFX-474. Dropped QA-277/278/288/289/290 (stale owed-shot lists) to
  BACKLOG_DONE; QA now has fresh tasks QA-292..296.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
