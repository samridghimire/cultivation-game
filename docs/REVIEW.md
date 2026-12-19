# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: aa5f1d21

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-18 (reviewer, 2nd run): reviewed d1793dab..4b354275 (QA-283, GFX-445, SIM-187, SIM-188, WU-733, GFX-446,
  SIM-189, GFX-448, C-517, SIM-190, GFX-449; [PLAN]/[REVIEW] skipped). Main green (5869 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (GFX-448/449 map existing pack sheets in sprites.json); no SAVE_VERSION change.
  - Checked: SIM-187's season-only roamer may push the list past FAIR_FIGHTS_MAX, but _keep_trial trims it; "walkup" now
    keys on days == 0 since the in-season short text no longer ends "roams here". SIM-189's hall names have no leading
    "the". SIM-190's lever only runs when every hunt is Deadly and skips cursed gear. GFX-446's folk keep-clear points
    and GFX-448's foe looks are world/UI only. WU-733's pane_overflows reads the scroll's content child.
  - Fixed: C-517 moved the marsh wolf bounty to the new gaunt_blood_wolf, which no beast listed, so a Beast Tamer could
    no longer tame the bounty wolf. Added it to blood_eyed_wolf's also_enemies (like young_mist_wolf) with a test.
  - Notes (not filed): SIM-190's test_already_suitable_gives_nothing asserts only when no bounty is Deadly (may never
    assert). SIM-187/189/190 skipped their first_hour/balance checks; C-517 refreshed the baseline. GFX renders not
    re-viewed by me.
  - Filed: nothing new.
- 2026-12-18 (reviewer, 3rd run): reviewed 4b354275..88e29c03 (GFX-447, SIM-191, SIM-192, SIM-193, C-518, WU-734,
  GFX-450, SIM-195, GFX-451, SIM-197, WU-736, SIM-198; [PLAN]/[REVIEW] skipped). Main green (5887 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-447/450 recolour pack sheets); no SAVE_VERSION change.
  - Checked: SIM-191's strike verbs are text only (hash, no rng); the duel stage reads hits from the trace, and the
    report's new tint rule matches only foe lines ("(You: " appears only there and in the opening line, which starts "You").
    SIM-193/WU-734 judge "for you" at today's buy prices; unaffordable upgrades fall below other useful rows.
    SIM-198's action_key trims place/days/reason; a 1-word key only matches exactly. GFX-451's cluster loop always advances x.
  - Fixed: SIM-197's fair_from_suffix cache keyed on the rating but not on fight_floor, so after artifact lives dropped
    to LOW_ARTIFACT_LIVES (floor 0.9) a board kept the 0.7-floor "fair at" stage. Key now includes the floor; test added.
  - Notes (not filed): C-518 skipped `balance.sh --check` (more in-season beasts may move the economy sim); SIM-197's
    bounty/mission shots not re-rendered. GFX renders not re-viewed by me.
  - Filed: nothing new.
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
