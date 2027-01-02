# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: bc402046

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
- 2027-01-01 (reviewer, 4th run): reviewed 00d2fb65..add11c81 (C-610, SIM-423, GFX-573, WU-880, SIM-425, SIM-430, SIM-428,
  GFX-574, C-612, WU-884; [PLAN]/[REVIEW] skipped). Main green, 6670 passed after my fix. No BACKLOG/CHANGELOG edits by workers; no new binary assets;
  no SAVE_VERSION change (SIM-430's CharacterData.watched_foes is saved with a [] default, tested).
  - Checked: SIM-430 only watches after a won bout with a round left, dedupes, and style_known reads watched_foes.
    SIM-428 validates requires.items (known id, int >= 1), check() reports the first missing item, perform() consumes
    them only after check passes; its test restores the mutated deed. GFX-574's reed ring is seeded and cheap (world
    redraws on events, not per frame). WU-884's Duty label only applies to item-less deliver missions. C-612 is data +
    tests, C-610 data (odds listed in the commit), SIM-423/SIM-425 tests/sim only.
  - Fixed: WU-880 x SIM-428: a craft job that waits on items (days_left 0, not ready) showed "(in 0 days)" in the
    Journal's Craft work block; it now shows the need ("... - Bring 1 Bone-Setting Salve (have 0).") (test_craft_rows_item_need).
    No data deed uses requires.items yet (C-613), so no player saw it.
  - Notes (not filed): C-612 skipped the crafter d90 sim and balance.sh; SIM-431/planner should check Alchemist and
    Blacksmith pay at d90. WU-880/GFX-574 renders were taken by WU-884/GFX-574 workers, not re-viewed by me.
  - Filed: nothing.
- 2027-01-02 (reviewer): reviewed add11c81..aaf881b5 (QA-332, SIM-431, GFX-575, SIM-402, C-611, WU-882, SIM-436, WU-883,
  SIM-433, GFX-576; [PLAN]/[REVIEW] skipped). Main green, 6681 passed. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (WU-883/GFX-576 use existing pack sprites); no SAVE_VERSION change (SIM-431's CharacterData.craft_clients is saved
  with a {} default, tested in test_save_data and test_craft_jobs).
  - Checked: SIM-431 counts a client only after a successful perform and keys by giver context (each craft context lives
    in one region, so no cross-village sharing). SIM-436's from_region sort is a strict order (unreachable = 9999) and
    callers without it are unchanged. WU-883 reads craft_jobs once per map draw (my 01-01 note) and _show_details reuses
    the rows. WU-882's pips are cleared on every open path and the pulse respects reduce_motion. GFX-575 keeps
    MAX_DRAWN_ALPHA 0.4. SIM-402/SIM-433/C-611 are data + test updates with numbers in their commits.
  - Found: C-611's follow-up (Sects.contest_opponent overwrites foe.style with the display title, so contest foes fight
    style-less) is already filed by the planner as SIM-435 (P0, spec); not re-filed.
  - Notes (not filed): renders owed and not re-viewed: WU-882 between-bout pips, WU-883 map with a Doctor, GFX-576 marsh
    reeds. Deeds.craft_job_caption has no UI caller yet (WU-889). SIM-402 left tactics partly saturated (owner question).
    SIM-433 reports Array Master/Blacksmith ~54-63% of the Alchemist at d180 (planner call).
  - Filed: nothing.
- 2027-01-02 (reviewer, 2nd run): reviewed aaf881b5..bc402046 (SIM-437, GFX-577, QA-337, C-613, SIM-435, SIM-439,
  WU-887, WU-888, SIM-438, C-614, GFX-578, SIM-440, WU-892; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (C-614 icons tint existing ninja_adventure tiles); no SAVE_VERSION change
  (SIM-438's CharacterData.ring_watched_year is saved with a -1 default).
  - Checked: SIM-435 moves the display title to foe["title"] so contest foes keep their combat style; contest_run stores
    no foe dict. SIM-438 gates on the 14 days before the contest, once per contest year, and skips watched/plain foes
    (no contest is in month 1, so the window never crosses a year). SIM-439 only posts jobs that came off cooldown in
    the days just passed, outside the current region, with needs met. SIM-437 only finds data.npcs givers (the headman
    case is SIM-442). WU-888's style_line has the three states; WU-887's focused road redraws on selection.
    C-614/SIM-440 are data, sim-measured (Pavilion r1 power_mult 1.0 -> 1.4).
  - Fixed: SIM-438 put watch_ring between attend_year_end and its SECT-058 doc comment; moved the comment back.
    GFX-577's set_crowd_faded killed and restarted its 0.15 s tween on every re-spread call, even when already fading to
    the same target; it now leaves a running tween to that target alone.
  - Notes (not filed): SIM-440 reports balance.sh --check drift vs the baseline from earlier commits (planner to
    refresh); SIM-435/GFX-577/WU-888 renders were not taken by their workers; GFX-578 ledges still thin (worker
    follow-up).
  - Filed: nothing.
