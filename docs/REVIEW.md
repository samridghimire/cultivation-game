# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 00d2fb65

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
- 2027-01-01 (reviewer, 2nd run): reviewed 5fb952c5..0ce423d9 (C-606, SIM-416, WU-870, WU-871, WU-872, GFX-571, C-607,
  SIM-424, SIM-422, WU-873, QA-328; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets; 6628 passed after my fix; no SAVE_VERSION change (SIM-422's contest_run is an optional key with a {} default, no bump needed).
  - Checked: SIM-422 keeps enter_sect_contest's posts, signals and rng order (next_foe and next_chance are computed as
    before; "more" is the only new key); _contest_busy lets the bout's own fight_enemy/_pass_time act past the guard.
    SIM-424's short phrase is dropped before the injury part when the row passes 60 chars; the exploration loss caption
    gets it too (spec). WU-873's need line only replaces the caption for delivery rows; WU-872's double press only for
    qi-only items. C-606/C-607 are data + tests; GFX-571 a test pinning the market render; QA-328/SIM-416 harness only.
  - Fixed: SIM-422: fight_enemy passes the bout's days, so a bout crossing a month ran the monthly autosave with a
    half-run contest_run; loading that autosave refused every action ('The contest is still under way.') with no UI to
    go on. SaveManager.autosave now skips while contest_in_progress() (test_no_autosave_mid_contest).
  - Filed: a note on WU-874 (reopen the between-bout card when a manual save with a run loads).
  - Notes (not filed): WU-870/WU-873/C-607 renders were not taken by their workers and not re-viewed by me; C-607's
    reed-heron job hangs on marsh_captive (the worker explains why). SIM-423/SIM-419 own the craft pay checks.
- 2027-01-01 (reviewer, 3rd run): reviewed 0ce423d9..00d2fb65 (WU-875, SIM-418, GFX-572, WU-876, C-605, SIM-419, WU-874,
  QA-333, SIM-426, WU-877, SIM-427, WU-878; [PLAN]/[REVIEW] skipped). Main green, 6656 passed. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (WU-876 draws existing item icons, GFX-572 draws in code + the pack's decor_grass); no
  SAVE_VERSION change (WU-874 reuses SIM-422's saved contest_run; professions/realms gain optional validated fields).
  - Checked: WU-874 does my 12-31 note: HUD._ready (loads reload the scene) and a closed card with no pending moments
    reopen the between-bout card while contest_in_progress(); Esc/B asks before bowing out, focus lands on Next bout / No.
    SIM-427's banked prizes sum prizes[0..index) and rank_on_win is outer-only; stakes_line drops the rank clause first.
    SIM-426 skips rank-gated rows and dedupes giver/deed per region. WU-876's NPC "!" keeps priority over the craft
    bubble, refreshed on modal close and day change. WU-878's recap is read at combat_started (before hp moves) and
    the last frame clears the slash FX. WU-877's fold reveal never scrolls the focused row above the top.
  - Fixed: WU-874's two HUD tests returned early (no assert) if the first bout was lost; the seeded bout is won, so they
    now assert it. GFX-572 drew court_props before a paved terrace's floor, so props on a `paved` terrace would be paved
    over (only the court terrace has props today); props now draw after the floor.
  - Notes (not filed): craft_jobs_ready_in rescans every region per call (WU-883 should call craft_jobs once per map
    build). C-605 (elk 79 -> 90) and SIM-419 (deed pay/cooldowns) skipped balance.sh; SIM-419 reports Array Master
    ~138% and Doctor ~150% of the Alchemist at d90 (planner call). WU-874/876/878 and GFX-572 renders were not re-viewed.
  - Filed: nothing.
