# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 5fb952c5

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-31 (reviewer): reviewed 7897caa5..d991d79b (SIM-399, C-598, GFX-562, GFX-561, SIM-404, SIM-393, WU-858;
  [PLAN]/[REVIEW] skipped). Main green; 6533 passed after my fixes. No BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-561's props are
  existing sprites.json ids); no SAVE_VERSION change (SIM-404's losses_by_foe has a from_dict default and is in the
  every-field save test).
  - Checked: SIM-404 records a loss only on a real defeat (not draw/escape/friendly) and keys it like wins_by_foe (every
    enemy has an id); the guidance tactic clause skips an unknown styled foe, so the style does not leak before a fight.
    C-598's renamed rumours keep the encounters' flags/gates (pinned by a test). GFX-561 validates scene_props ids/x and
    documents them in _doc. SIM-393's art line only shows for a known art with days left. SIM-399 is opt-in, baseline unchanged.
  - Fixed: WU-858's propose form submenu (_proposing) was not reset by on_menu_closed, so closing the menu with Esc/B and
    reopening it on the same NPC opened straight into "As your wife / Back"; now reset there (test added). GFX-562: a
    place plate whose lift would land on a person's body was left overlapping the other plate; it now hides, as the spec says.
  - Notes (not filed): an escaped or drawn fight shows the foe's style in the fight log but does not mark it known for
    SIM-404 (no style exists before C-601; the planner may want "fought" to include escapes). GFX-561, GFX-562 and WU-858
    renders were not taken by their workers and not re-viewed by me; GFX-562 did not do spec item 2 (plate below its building).
  - Filed: nothing.
- 2026-12-31 (reviewer, 2nd run): reviewed d991d79b..554ef609 (WU-857, WU-860, GFX-563, GFX-564, SIM-410, GFX-565;
  [PLAN]/[REVIEW] skipped). Main green (6544 + 1 new test of mine). No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-563 paves with the existing TilesetTemple court floor); no SAVE_VERSION change.
  - Checked: SIM-410's loss multipliers are validated (0.25-2.0, default 1.0), steady has none, so default fights and the
    baseline do not move; the stone loss floors to >= 0 and Press at 1.25 x defeat_stone_loss 0.2 never exceeds the purse;
    loss_cost/loss_cost_text and _outcome read the same multiplier. GFX-564 still draws the same rng values on straight
    boardwalks, so later scenery stays deterministic. GFX-565 records the home offset right before the layout passes and
    clamps places only (people yield). WU-857's cycle row consumes ui_left/right, is not a choice row, and refocuses
    itself after the rebuild (gamepad OK).
  - Fixed: WU-857's bounty-board Tactic row rated Bounties.offers()[0] (unsorted, and recomputed a second time) while the
    hunt rows are sorted by chance, so its "odds N in 100" matched no visible row (seen: 3 in 100 above a better top hunt).
    It now rates the top-listed hunt (rows carry their foe); test_board_tactic_row_rates_the_top_hunt.
  - Notes (not filed): SIM-410's advice says "halved" whatever the multiplier (true for Guard 0.5 today), and only when
    stones were lost. GFX-565 clamping can let two place plates overlap again after spread_labels (spec items 2/3 are
    worker follow-ups). WU-857/WU-860/GFX-564/GFX-565 renders were not taken by their workers and not re-viewed by me.
  - Filed: nothing.
- 2026-12-31 (reviewer, 3rd run): reviewed 554ef609..43f72750 (SIM-409, WU-859, WU-861, QA-323, GFX-566, GFX-567, SIM-411,
  SIM-413, SIM-412, GFX-568, C-603; [PLAN]/[REVIEW] skipped). Main green, 6565 passed. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (GFX-566 maps a tileset_camp region of the listed Ninja Adventure pack); no SAVE_VERSION change
  (CharacterData.fought_foes saved with a {} default).
  - Checked: SIM-411's Auto goes through stats_vs everywhere a fight is rated or resolved, and rating_key takes the enemy,
    so the win-chance cache splits by the resolved tactic; plain Combat.stats() reads auto as 1.0 (steady). loss_advice
    runs before fight_enemy records the loss, so an Auto loss to an unknown style is judged as the steady fight it was
    (no false "Guard halved your losses"). SIM-412's style_seen leaves style_known for the won/lost counts. SIM-409's
    style_by_element is validated (root ids, style ids). WU-859's Foes rows are focusable and the page grabs the first.
    C-603's blocked_by flags exist on the three FH encounters.
  - Notes (not filed): the Foes page runs win_chance_with per foe on first build (cached; could stall with many foes).
    C-603's chieftain/ghost board rumours show from FE stage 0 though both bounties need min_stage 2. WU-861's map tag only
    refreshes on _update_name. SIM-409/412 left the balance refresh to QA-329. Renders not re-viewed by me.
  - Fixed: enemies.json _doc ("absent = 1.0 and no floor" had drifted behind the SIM-409 text). Filed: nothing.
- 2026-12-31 (reviewer, 4th run): reviewed 43f72750..e39c4fab (WU-862, C-601, GFX-569, WU-863, SIM-403, WU-864, SIM-414,
  GFX-570, SIM-415, QA-329, WU-865; [PLAN]/[REVIEW] skipped). Main green, 6588 passed. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-569's fx_flame reuses the listed Fire.png); no SAVE_VERSION change (SIM-414 only sets
  auto in the new GameState.start_new_game; character creation and the debug start are its only callers, loads keep theirs).
  - Checked: SIM-415's phrases are index-picked (no rng draw), tactic_def is only read when not quiet, so sims and the
    baseline do not move; foe lines with a ward phrase stay <= 120 chars and a test sweeps all lines. WU-865's lazy foe odds
    use a generation counter so a rebuild abandons the old coroutine; the trial card's tactic row re-rates the odds line and
    refocuses itself (gamepad OK); the encounter window now shares TacticRow. WU-863: show_encounter resets the sky from
    scene_sky, the dialogue window applies night then sky after it, so the dream keeps its night. GFX-570 skips a person's
    own body in the lift check. WU-862 skips removed NPCs and ids in enemies.json. C-601's two pinned-odds tests erase the
    style rather than re-pin.
  - Notes (not filed): SIM-415's 120-char cap is only enforced for ward phrases (strike lines rely on the sweep test).
    The Foes page keeps rating rows while hidden (cheap, cached). Renders for WU-862/WU-863/WU-864 were not taken by their
    workers and not re-viewed by me. C-601 notes the hints player's early losses rose (1 -> 3); QA-329 refreshed the baseline.
  - Fixed: nothing. Filed: nothing.
- 2027-01-01 (reviewer): reviewed e39c4fab..5fb952c5 (WU-866, WU-867, C-602, SIM-406, WU-868, C-604, SIM-417, SIM-420,
  WU-869, SIM-421; [PLAN]/[REVIEW] skipped). Main green, 6606 passed. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets; no SAVE_VERSION change (WU-866's last_fight_style_learned is session-only, like last_fight_spoils).
  - Checked: WU-866 sets the learned style only on a first real (non-friendly) fight and the report's buttons sit in the
    focusable column above Continue; on Auto it only shows the line. SIM-417 swaps a region's full name for
    Places.short_region_name before the key-word pass; the sheet now drops echoes too. SIM-420's fallback keeps every
    gate but road_regions/weather and only runs for guaranteed calls, so non-first-long rng draws are unchanged.
    SIM-421's loss_mult_phrase replaces the three branches; strike lines > 120 chars drop the flourish. C-602's house
    calls are profession-gated (the npc.gd Deeds.visible_to fix from my 12-30 run covers errand menus). C-604's rumour
    min_stage and style hints are data only, pinned by tests.
  - Fixed: SIM-421 put MAX_LOG_LINE/loss_mult_phrase between _tactic_phrase and its doc comment; moved the comment back.
  - Notes (not filed): WU-869's row caption uses the full realm name ("Lv 2/3 · Foundation Establishment tier"), longer
    than the spec's "Foundation tier"; WU-866/867/868/869 and SIM-417 renders were not taken by their workers. SIM-420
    skipped the --trace-first-long sim, the 10/10 re-run, the GameState unable-arrival test and balance.sh --check
    (worker follow-ups; the planner may re-file). C-602 hangs the calls on existing deed givers (no patient NPCs).
  - Filed: nothing.
