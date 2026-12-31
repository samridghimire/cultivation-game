# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: e39c4fab

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-30 (reviewer, 4th run): reviewed 27e3c9c2..7897caa5 (SIM-394, WU-854, SIM-397, WU-850, GFX-560, SIM-398, C-599,
  SIM-400, WU-856, SIM-401, WU-855; [PLAN]/[REVIEW] skipped). Main green, 6524 passed (+1 test of mine). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (GFX-560 maps two TilesetTemple tiles of the listed Ninja Adventure pack); no
  SAVE_VERSION change.
  - Checked: SIM-397's tactic clause goes on one line per card; fair_fights' memo key holds c.to_dict(), so a tactic
    change re-rates. SIM-398's styles are validated (multipliers, counter id, enemy style id) and no foe has one yet, so
    the baseline does not move. WU-855's encounter row re-runs open() (children queue_freed, not freed, inside the
    pressed callback) and stays out of choice_buttons(); the sheet button is in the focusable action row. WU-854's
    fold row hides Take (no mission selected) and never folds the sect's call. SIM-401's Text.they/third read "they
    are" for unknown genders. SIM-400's other Deeds.available callers in guidance/earnings all gate on Deeds.check, which
    refuses a missing profession.
  - Fixed: SIM-400 hid profession-gated deeds only in Deeds.options (place menus); a named villager's errand menu
    (npc.gd, Deeds.available) would still list a Doctor's house call to everyone, failing on press. npc.gd now skips
    deeds that are not Deeds.visible_to the player; test in test_npc_acquaintance_menu.gd. Matters once C-602 lands.
  - Notes (not filed): WU-854/855/856 renders (walkthrough 24, tactic row) were not taken by their workers and not
    re-viewed by me; the encounter tactic row label ('... ◂▸') may be long at 720p. C-599 has no tell_ rumours (worker
    follow-up). The threat prompt and bounty rows have no tactic picker (WU-855 follow-up).
  - Filed: nothing.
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
