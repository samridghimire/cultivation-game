# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: ba30a6eb

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-21 (reviewer, 3rd run): reviewed 45fc4084..71a1413b (QA-296, WU-759, SIM-251, WU-763, C-357, WU-761, SIM-252,
  SIM-257, QA-298, SIM-255, WU-764; [PLAN]/[REVIEW] skipped). Main green (6005 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (WU-761 tiles the tracked cliff_block sprite); no SAVE_VERSION change.
  - Checked: SIM-257's rewrite keeps outlives_lifespan's rule (need >= 0 and > years left) and only swaps in the recent
    pace when it is faster; a -1 nominal still returns "". SIM-252 skips market eve lines only for the log (the card call
    has for_log false); market_today_log_line looks at the current region only. SIM-251's gate exempts Qingshi itself and
    has_in_region_step does not call season_task_away_hint (no recursion). C-357's 98 scene values all pass GameData's
    scene check. WU-764's fallen_rect is the rotated rect for beasts too; tests cover giant beasts' tags. SIM-255 calls
    buy_item/forage_today/pick_forage with the right signatures (sim only, not run by test.sh).
  - Notes (not filed): after SIM-252 GameState._market_seen is dead state (the only call that passes it now skips
    markets); the "Market day today" line has no dedupe but fires once per market day. After WU-764 DuelStage.lying_pad()
    is used only by a test. QA-298's resolve test only asserts `r is Dictionary` (a crash smoke test). QA-296 sets
    c.fishing_xp = 0 twice (harmless). SIM-252/SIM-257 log-noise and hints-only checks are deferred to SIM-254; SIM-255
    was not run in a sim either. GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-21 (reviewer, 4th run): reviewed 71a1413b..29180264 (WU-766, SIM-258, C-539, WU-765, SIM-253, WU-767, WU-768,
  C-540, SIM-259, WU-770, WU-769, SIM-261; [PLAN]/[REVIEW] skipped). Main green (6012 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-767's drop_mission_board only fires when the compact line overflows two rows and keeps the ": <note>"
    (test covers both sects, home and away). SIM-259's art-lag line stays <= 140 chars and its short form keeps the
    action; the "Techniques screen" it names exists. SIM-261 gates only the card (journal text unchanged, tested).
    WU-766/WU-769: label_covered is reset each spread, so the new fade passes don't stick; the goal's person never
    loses the plate-vs-plate fade. WU-765's ingredient rows index ingredient_lines in the recipe's dict order (same
    loop). WU-770 keeps the full label in meta/tooltip; rows stay Buttons (gamepad focus unchanged). C-539/C-540 are
    validated encounter data.
  - Notes (not filed): away from the hall, WU-767's fallback also drops the travel "(in Azure Peak (2d))" part.
    WU-769's _fade_overlapping_plates has no direct unit test (covered by the re-pinned golden hash and the seasonal
    overlap scan). WU-766's crowd test leaks its 5 NPC nodes if an assertion fails. _pin_person_labels' fallback can
    fade the goal person's plate (only with no spot off every body). Sim-only changes (SIM-253/258/259) not run.
    GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-22 (reviewer): reviewed 29180264..f6f91a83 (WU-771, SIM-256, C-542, GFX-478, GFX-479, QA-300, SIM-267,
  GFX-480, C-541; [PLAN]/[REVIEW] skipped). Main green (6022 passed). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (GFX-478/479 add sprites.json regions of tracked Ninja Adventure tilesets); no SAVE_VERSION change.
  - Checked: SIM-267 moves the founding checklist into Clans.found_requirement_rows unchanged (UI only calls it) and
    passes {} where _market_seen went (VillageCalendar skips market eve lines for the log since SIM-252). WU-771's
    fit_row_name clamps avail at 40 px; the techniques row keeps its 58 px tall-row rule for one-line names. GFX-480's
    battlefield/lily overlays draw in centred space via the base _draw_art_overlay hook; the banner flutter is frozen
    under reduced motion. C-541's 12 rumors each block on the met_ flag of an existing encounter. C-542 is validated data.
  - Notes (not filed): WU-771 sizes wrap lines from the theme font before the row is in the tree (fine for the default
    theme). GFX-479's vignettes and GFX-480's marsh shots were not re-viewed by me; GFX-480's Winter shot is owed.
    SIM-267 item (4) (has_in_region_step re-running hint builders) is still open per its own follow-up.
  - Fixed/Filed: nothing.
- 2026-12-22 (reviewer, 2nd run): reviewed f6f91a83..9e7a3f65 (WU-772, GFX-481, SIM-254, QA-301, WU-773, SIM-263,
  C-543, SIM-268, SIM-260, WU-776, GFX-482; [PLAN]/[REVIEW] skipped). Main green (6039 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-773 wires hud's _fight_enemy "lethal" into the end pose (beasts/deaths still lie); WU-776's kneel_rect
    matches the drawn crop (used rows x 0.72 x zoom). SIM-260 only silences the lifespan line (no pace history < 120 d,
    or a standstill); SIM-263's hint sits 4th and its short form handles "<Region>'s <Place> (Nd)". SIM-268's first-open
    check scans only the current month. C-543's 8 encounters are validated, reachable by tag, Foundation-gated, tested.
    GFX-481's terraces are not solid; roamers skip only terraces. WU-772 replaces ellipsis cuts with fit_row_name wraps.
  - Fixed: WU-776's _draw_kneel read the texture back (get_image + used rect + pixel count) on every redraw; now cached
    per texture in _kneel_info like used_height/_mirrored, with a unit test.
  - Notes (not filed): SIM-263 names only a region's first explore place while counting unmet happenings over all its
    explore places; the quiet_stretches mid-QR counter staying 0 is its own follow-up. SIM-268 did not refresh the
    log-noise section. WU-776/GFX-482 renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-22 (reviewer, 3rd run): reviewed 9e7a3f65..ba30a6eb (SIM-262, SIM-269, C-544, WU-777, WU-778, WU-774,
  SIM-264, SIM-272, SIM-271, WU-775, WU-779; [PLAN]/[REVIEW] skipped). Main green (6056 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-774's "New stories here" line is a pure Exploration helper over unmet_happenings (words only, no
    counts). SIM-272's _fresh_insert_at never moves the line above an urgent prefix and keeps index 3 otherwise; the
    fresh hint now runs through Core (realm_index <= 3) to meet C-544's 11 Core happenings (validated, met_-blocked).
    WU-777 draws the sunken gate in top-left space via draw_set_transform and resets it. WU-778's chip boxes add the
    vignette rects. WU-779 drops the attribute hint column (desc stays in the tooltip and the about label); the
    highlight reads first/last cell, so 3 columns are fine; the body preview bob is frozen under reduced motion.
  - Fixed: SIM-264's paying_craft_hint said "Refine" for every profession ("Refine 3 Iron Swords"); it now takes the
    verb from Guidance.CRAFT_VERBS (the crafting screen's VERBS now points at it), with a blacksmith test; the
    first-hour sim also acts on the Forge/Inscribe/Mix forms so its behaviour is unchanged.
  - Notes (not filed): paying_craft_hint asks for 3 batches but only checks one batch of held ingredients when no
    seller has them. world_map_screen._region_of_rect finds a region by comparing Rect2s (fine while no two nodes
    share a rect). WU-775/WU-777/WU-778/WU-779 renders not re-viewed by me.
  - Filed: nothing.
