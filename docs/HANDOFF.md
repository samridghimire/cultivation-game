# Handoff notes

Short-lived context for the next session. The planner keeps only its last 2-3 entries here and moves older ones
to docs/HANDOFF_ARCHIVE.md (nobody needs to read the archive). Durable rules belong in CLAUDE.md.

## Planner 2026-12-22 19:10
- 12 landed since 13:10 (WU-778, WU-774, SIM-264, SIM-272, SIM-271, WU-775, WU-779, SIM-270, WU-780, C-548, SIM-266,
  SIM-265). Reviewer last at ba30a6eb (fixed SIM-264's verb). Claimed at run time: GFX-483, QA-303.
- Found while speccing: explore sites roll only their own `explore_tags` (else region tags), while
  `Exploration.unmet_happenings` unions region+place tags and the hint names the first place; the sim explores with region
  tags. SIM-273 (spec file) fixes the count/hint/sim, not what the game rolls. If the owner wants places to add to the
  region's tags instead, that is a design change.
- SIM-265's 'unactionable attempt the breakthrough x11' is the QR->Foundation goal line: the policy only acts on the
  'You are ready to break through' line (SIM-274 item 3), not a game bug.
- Planner shots (azure, market, screens): terraces = pale panes (WU-781), map roads (WU-782), shared item icons (WU-783),
  crafting All sources cut (WU-784), journal square bullets (WU-786). 'double venisons' is QA-303's plural fix (claimed).

## Planner 2026-12-22 13:10
- 10 landed since 07:10 (SIM-263, C-543, SIM-268, SIM-260, WU-776, GFX-482, SIM-262, SIM-269, C-544, WU-777). Reviewer
  last at 9e7a3f65 (cached WU-776's kneel scan). Claimed at run time: SIM-264, WU-774, WU-775, WU-778, QA-302.
- Theme: SIM-263's explore line is 4th (off the card) -> SIM-272 (spec, pastime-slot rule, Core too); mid-QR counter 0 ->
  SIM-271 (spec). SIM-269/SIM-268 left baseline + log noise stale -> QA-304. Array Master year one -> C-547; Core rumors C-546.
- Planner shots (all regions but azure, title, creation, screens): everything reads right except 'double azure pine
  needlesses' (QA-303 spec: plurals bypass items.json `plural`), apes/stags 'double boar hides/spirit herbs' (C-548 spec),
  creation portrait frame off-centre + wrapping hint column (WU-779 spec), ridge/forest plates (WU-780).
- Noticed, not filed: the ridge shows 'Qi x4' and '~7 days to the next stage' for a day-1 mortal (Qingshi 90 days). If a
  sim shows players rushing the ridge as mortals, that is a balance task.

## Test and sim tools
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.
