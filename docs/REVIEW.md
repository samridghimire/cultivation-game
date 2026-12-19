# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: b4695fd8

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-18 (reviewer, 4th run): reviewed 88e29c03..e337c960 (C-519, SIM-194, WU-735, SIM-196, WU-737, GFX-452,
  SIM-199, C-521, SIM-200, WU-739, GFX-455; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers;
  no new binary assets (GFX-452/455, C-521 recolour or map existing pack sheets); no SAVE_VERSION change.
  - Checked: SIM-199's art+gear lever skips multi-art groups with gear, and an unequippable piece can't pass where the bare
    art already failed. lagging_arts drops activated arts while the bounty art lever (SIM-196) keeps them, which is fine.
    SIM-194's pill cap is per yearly spend call (cap*12). WU-739's compact_goal strip matches guidance.gd's report text
    exactly; WU-735's extra tries keep the clamp. WU-737 hides Recharge at full lives.
  - Fixed: GFX-455's DuelStage.opaque_rows called get_image() with no null check; a texture with no readable image
    now keeps its full rect instead of crashing the fight stage.
  - Notes (not filed): GFX-452 sets ForagePickup._no_snow (a private var) from world.gd; WU-735/GFX-452/C-521 took no
    shots. SIM-199's typical_level vs combat_balance Lv 5 mismatch is in its own Follow-ups. GFX renders not re-viewed by me.
  - Filed: nothing new.
- 2026-12-19 (reviewer): reviewed e337c960..3b31c6d2 (QA-284, SIM-201, GFX-454, SIM-203, WU-738, SIM-202, GFX-453,
  GFX-458, GFX-456, SIM-206, C-523; [PLAN]/[REVIEW] skipped). Main green (5913 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-456 re-points a sprites.json region); no SAVE_VERSION change (SIM-206's two new
  CharacterData fields default for old saves and are in the round-trip test).
  - Fixed: SIM-206's recent-pace marks survived a major breakthrough, but a new realm's qi is in other units (Qi Refining
    10/day, Foundation 1/day), so for ~2-4 months after reaching Foundation the sheet showed a bogus fast "Next realm at
    your recent pace" forecast. A successful breakthrough now clears qi_pace_marks; test added.
  - Fixed: SIM-206's sheet joined pace_lines' second line under a "Biggest speed-up: " prefix, so with no speed-up known
    it read "Biggest speed-up: No faster way known yet". It now appends that line as is.
  - Checked: SIM-201's armour hint only in the last two Qi Refining layers, unarmoured, cheapest local armour. WU-738's
    realm_mark only for known combat/body arts. C-523's {rival} in choice labels has precedent (rival_sneers); fights
    and flags gated like rival_public_challenge. QA-284 restores the root size after its plate tests. GFX-453/454/456/458
    are duel_stage draw-only. SIM-202/203 are sim/doc only.
  - Balance: C-523 skipped `balance.sh --check` (new rival encounters shift the curious-policy RNG); planner to schedule.
  - Notes (not filed): WU-738, SIM-206 took no shots. GFX renders not re-viewed by me.
  - Filed: nothing new.
- 2026-12-19 (reviewer, 2nd run): reviewed 3b31c6d2..aa5f1d21 (SIM-208, WU-741, SIM-207, GFX-457, WU-740, C-520,
  SIM-204, SIM-212, WU-743, GFX-459; [PLAN]/[REVIEW] skipped). Main green (5923 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change.
  - Checked: SIM-207's late art-lag append sits in the `today >= 0` block, but art_lag_later needs today >= 0, so the
    line is never dropped. SIM-208's outing entries carry first_day; only the two eves post. GFX-457's explicit look
    now beats the word filter; beast/undead tags still win. SIM-212's estimate is UI-side (reads Cultivation +
    GameClock) and falls back to meditation when the recent pace is <10% shorter. WU-743's with_where keeps
    Guidance.with_road_days' behaviour (a parenthesised clause never ended in the region name before either).
    WU-743's dark bar ink over ACCENT/danger fills reads fine (~4:1 on the red).
  - Balance: SIM-204 triples practice xp per day (a formula change) and skipped `balance.sh --check`; SIM-208's
    refresh noted unexplained drift. Planner should schedule a baseline check/refresh.
  - Notes (not filed): SIM-207 puts the SIM-201 armour line above the art-lag line in odd weeks (harmless order
    change). SIM-212 skipped its GameState test and HUD shot; GFX-457/WU-743 skipped shots. GFX renders not re-viewed.
  - Fixed/Filed: nothing.
- 2026-12-19 (reviewer, 3rd run): reviewed aa5f1d21..5f6dcdfd (SIM-211, GFX-460, SIM-213, SIM-205, WU-744, C-524,
  SIM-214, WU-742, SIM-216, GFX-462, SIM-215, WU-746, C-525; [PLAN]/[REVIEW] skipped). Main green (5940 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-462 recolours the existing Villager3 sheet); no
  SAVE_VERSION change.
  - Checked: C-524's pick (day*7 + hash(id)) mod 2/3/4 cycles through every variant; defeat_lines validated (2-4,
    <=120). SIM-211's forecast_told only skips today's omen when yesterday's log forecast named the same kind.
    SIM-205's ahead line only when sect_method_offer is silent, and it dedups the next-rank mission line by manual name.
    SIM-216's sect_goals default today is now -1 (month only); the journal screen's caller is rank>=1 only, so it never
    shows the contest row. WU-742's locked next-rank rows are still gated by Sects.check_purchase. GFX-462 only swaps a
    foe whose sheet path and recolor both equal the player's. WU-746's 1100 px panel fits 1280x800.
  - Balance: SIM-215 refreshed the baseline, but SIM-216 (new goal clause the hints player acts on) landed just before
    it and skipped `balance.sh --check`; whether SIM-215's run included it is unclear. Planner to confirm.
  - Notes (not filed): GFX-460's trunk source rect uses an absolute x=12 (assumes the 32 px broadleaf tile). SIM-205's
    hints() calls sect_method_ahead twice per call. SIM-214 found the spiteful rival path loses 164/167 bouts (in its
    Follow-ups). WU-742 took no treasury shots. GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
- 2026-12-19 (reviewer, 4th run): reviewed 5f6dcdfd..b4695fd8 (SIM-218, SIM-217, GFX-461, SIM-209, GFX-463, WU-745,
  SIM-210, C-526, C-527, SIM-221, WU-748, GFX-464; [PLAN]/[REVIEW] skipped). Main green (5948 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-461 glyphs are pixel rows in hud_icons.gd); no
  SAVE_VERSION change.
  - Checked: SIM-218's monthly line keys levels by technique name like _practice_days; level-ups keep their own line.
    GFX-461's icon rows escape "[" like mark_bbcode, and fall back to the coloured bullet. GFX-464's
    hills_rock_scales never puts two equal sizes side by side (bigs are 2-3 apart over a 0.65/0.5 alternation).
    WU-748 uses player.current_target() (exists) and only touches near Npcs. C-526/C-527 defeat_lines are 3 each,
    within the validated limits. SIM-221's refresh explains every moved section (SIM-218 log lines, SIM-216 goal
    text, one rng-order flip) and settles SIM-215's "unexplained" drift as a mistaken diff.
  - Notes (not filed): Techniques.progress_line is now only used by its test (dead after SIM-218).
    test_session_without_level_posts_no_level_line asserts nothing if 7 days levels Iron Fist. WU-748: a second
    person stepping into range shows the full title (full_title defaults true) until the next label spread, a
    brief flicker at most. WU-745/WU-748 took no shots. GFX renders not re-viewed by me.
  - Fixed/Filed: nothing.
