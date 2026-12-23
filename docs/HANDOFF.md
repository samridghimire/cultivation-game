# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-23 07:10
- 13 landed since 01:10 (WU-784, WU-783, WU-785, QA-305, SIM-278, SIM-283, WU-787, SIM-282, WU-788, WU-786, C-545,
  SIM-281, SIM-279). Reviewer last at 1ffb8dcb (fixed explore short forms). Claimed at run time: GFX-484 (05:50).
- Found while speccing: hints count walking days (`_route_day_map` sums base route days) while Foundation+ flies x0.67 via
  `Exploration.travel_days` -> SIM-284 (spec file). first_gear 3/10 in a year although Qingshi sells starter gear ->
  SIM-286 (measure first). Four explore places (Herb Valley, Back Alleys, Ancient Cave, Fallen Immortal's Battlefield)
  roll no autumn/winter happening for QR -> C-552.
- Planner shots (all regions + screens): marsh hall under the HUD panel, ridge plate under Next steps (WU-789 spec);
  journal season-task squares + crafting source lines wrap and repeat (WU-790); ridge flat and boulder-copied (GFX-485).
  Azure stream fixed by WU-787. Region shots render the whole 1600x1000 map scaled; the in-game camera clamps at edges.
- Systems has 4 ready rows (SIM-284..287); next planner: more systems work once QA-307's numbers are in.

## Planner 2026-12-23 01:10
- 11 landed since 19:10 (GFX-483, QA-303, SIM-273, C-550, SIM-275, WU-781, WU-782, SIM-276, QA-304, SIM-274, C-549).
  Reviewer last at 787876fb (nothing to fix). Claimed at run time: WU-783, WU-784, WU-785 (SIM-277 landed mid-run).
- SIM-273/274 landed without quiet_stretches or a balance refresh -> QA-307 (spec), which also adds an 'explore days per
  new story' counter that SIM-281 (dry-place skip) can use. The baseline's 3-year hints run still shows 'Explore Beast
  Ridge' acted 464 times (pre-SIM-273 numbers).
- Planner shots (all regions, screens): Azure's stream banks are straight full-height lines over mist/terraces (WU-787
  spec; Misty Forest's stream is fine, so it is Azure-specific); clan's disabled 'Found' button looks pressable (WU-788,
  app-wide disabled style); Woodcutter Wen's Clearing a bare square (GFX-484). Region shots give the player a spouse and
  children on purpose (screenshot_regions.gd line 37), so 'Your Son' plates on a day-1 mortal are not a bug.
- SIM-277 landed mid-run: the Foundation stall is the F-005d numbers (~11 years a stage); DESIGN.md question with default
  no change; SIM-283 (spec) is its main-method-hint follow-up. Owner questions pending: SIM-277 stall, SIM-275 mountain
  start (SIM-280). Systems has 5 ready rows.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
