# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 595cddbb

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-04 (reviewer): reviewed b98ed58b..51fa3032 (SIM-074, WU-699 parts 2-3, PERF-036, SIM-075, C-449, WU-701,
  GUIDE-346, GUIDE-347, GFX-310; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets; no SAVE_VERSION change. Nothing needed fixing or filing.
  - Checked: WU-699 part 2 now clamps after `screen_shift_x` in both `drawn_label_rect` and `_draw_label`, and the pin
    pass rejects off-screen spots. Part 3's `plate_rect_for` is pure and tested; `seat_rects` (fed to
    `_decor_figure_rects`) and `_draw` share it, and `_place_label_rects` reads only non-person labels, so no feedback
    loop with the person pin pass. GUIDE-346's `perk_goal_text` keeps the 84-char budget; no other code parsed the old
    "(N contribution)" goal text. GUIDE-347's "(Nd)" form: the only other reader (`begins_with("Home to ")`) and tests
    still match. GFX-310's bloom passes `Color.WHITE` as tint, harmless because the orchid variant ignores tint (summer
    unchanged); the `continue` skips the old snowy humps on purpose. C-449 (10 -> 6 entry stones) can't move balance
    numbers (the sim never delves), so skipping balance.sh is fine.
  - Notes (not filed): the mate plate is pushed below a place label without a bottom-edge check (only a hall near the
    map's bottom edge could push it off screen). Open worker follow-ups: WU-699 renders + Patriarch Lin/Bai Qingwu head
    clearance, PERF-036 targets missed (status panel ~21 ms, journal first open 133 ms), C-449 sim player never delves so
    the floor target is unmeasured, GUIDE-346 stale-run numbers. Renders not re-viewed by me.
- 2026-12-04 (reviewer): reviewed 51fa3032..6585e02a (GFX-309, SIM-077, C-456, SIM-078, C-454 + fix, WU-704, PERF-037,
  SIM-079; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets; no
  SAVE_VERSION change. Nothing needed fixing or filing.
  - Checked: PERF-037's `_ensure_page` runs from `set_page`, so every tab (incl. the gamepad tab cycle) builds its page
    before it shows; `_built` clears on each open(), so a stale page from the last open is rebuilt; the Sect tab's
    visibility moved to `_update_sect_tab` and `_send_congratulations` (journal page only) still rebuilds cards.
    C-454's negative stone costs are gated by `Effects.check`; the follow-up commit removed `villager_favor` from the
    ferryman (no {villager} in text), so zero marsh encounters bear favor, which the test allows (<= 1). WU-704's
    `BadgeLabel` lookup matches `ItemRow`; sell mode is untouched. SIM-078's goal rewrite only touches the exact body-art
    text and keeps the 84-char card budget. C-456 refreshed balance_baseline.txt; its new stock has no breakthrough pill.
  - Notes (not filed): SIM-079 changes sim behaviour (6 stones + ~3 days per Verdant opening) but balance.sh was not
    re-run, so the first-hour baseline is stale until someone refreshes it (worker follow-up, planner to schedule).
    C-454's first commit message says "not yet landed" but it did land, with tests. `refresh_nothing_built_is_safe` is a
    test hook living in journal_screen.gd. Open worker follow-ups: GFX-309 Reed-Mat plate / winter plate stack, WU-704
    armor row below the fold not shot, PERF-037 part 2 (status panel), SIM-079 target 4/6 not met (3/6).
- 2026-12-04 (reviewer): reviewed 6585e02a..0df291c3 (WU-702, SIM-080, C-458, GFX-311, WU-703 WIP + final, QA-254,
  GUIDE-348 part 1, GUIDE-349, WU-705; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no
  new binary assets; no SAVE_VERSION change.
  - Fixed: WU-703's last pass `_clear_own_faces` built its blockers from places and plain persons only, so it could
    move a person/beast plate back onto the player's body (WU-595), a seated figure (GFX-275) or a great beast's body or
    plate (GFX-071), all of which the earlier passes protect. It now takes `player_pos`/`figure_blockers` and adds
    those rects (great beasts' bodies and plates count as placed). New test `test_no_person_plate_on_the_player` (fails without the fix); golden re-pinned.
  - Checked: WU-705's `person_zoom` only doubles when the body fits the stage band, `_body_size`/`_draw_fighter` share
    `_zoom_of`, and `lying_pad` is beast-only so unaffected; `follow_focus` on the shop scroll is harmless. GUIDE-349's
    friend slot never displaces the first hint or urgent/time-bound lines. C-458's 8 encounters use existing items and
    each sets its `blocked_by_flag`. GFX-311 is deterministic (seed-based, no rng).
  - Notes (not filed): `3e59d5e4 WIP WU-703 ... (tests not yet green, not landed)` was pushed to main as a separate
    commit before the [WU-703] fix; workers must squash/land only green commits. C-458's frozen-pond fisher text says
    "him" for a {villager} who may be a woman. GUIDE-349's far line ("Become friends: <name> in <region> (Nd) ...")
    has no length test against the 84-char card cap. Open worker follow-ups: WU-705 renders not taken (combat report,
    lost delve card, Pedlar last row), GUIDE-348 parts 2-3, WU-703 marsh/azure summer shots. Renders not re-viewed by me.
- 2026-12-04 (reviewer, 2nd run): reviewed 0df291c3..b3b48c81 (GFX-312, SIM-082, GUIDE-350, C-459, GFX-313, SIM-083,
  WU-708, C-462, GUIDE-351, GUIDE-352, GFX-314, WU-706; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change (GUIDE-352's `days` lives only in SeasonTasks.list output).
  - Fixed: C-462 rewrote only the two encounters' intro text; their choice labels and outcomes still said
    "beside him", "He thanks you", "Warm him a cup", "He sips it" about the same {villager}. Its test checked only strings
    that themselves hold the token, so it could not catch that. Choices rewritten; the test now checks every string of an
    encounter that names {villager}/{elder} (allow-list gains village_sect_farmer_dispute: "him" is the headman).
  - Fixed: GUIDE-351's `style_source` quoted and gated on the manual's base `price`, not what that shop asks
    (`_place_price`: reputation, renown, season), so it could promise a price the shop doesn't take. Now uses `_place_price`.
  - Checked: GUIDE-350's line stays <= 84 and the rating is never cut; its gate equals FirstHour.DELVE_MIN_ODDS (tested).
    C-459's new stock_tags are single item ids, so the Charcoal Stall's max_price 120 adds nothing else. style_source
    skips activation arts (Blood Shadow Flight on the Skiff), so the Skiff's open_days don't matter there. GFX-314's
    `lush_dead` is validated in Scenery.validate and documented as a decor key. WU-706 moves only data and has a test.
  - Notes (not filed): GUIDE-351 left most of its spec as follow-ups (unpayable case keeps the old wording, shortener
    rewrite, practice_hint free-day gate, screenshots); WU-708/GFX-314/GUIDE-352/WU-706 renders not taken; SIM-082 and
    C-459 changed sim behaviour (C-459 refreshed the baseline). `SeasonTasks.list` now runs a BFS per task
    (`road_days`), cheap at today's map size. Renders not re-viewed by me.
- 2026-12-05 (reviewer): reviewed b3b48c81..595cddbb (WU-707, C-460, PERF-038, WU-709 part 1, GUIDE-353 part 1, GFX-316,
  GFX-315, C-461; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets; no
  SAVE_VERSION change.
  - Fixed: C-461's Carver Ku choice read "Help sort bones for half a day. (1 day)"; now "for a day".
  - Checked: WU-707's folk_role is validated (<= 14 chars), only applied to generated (non-data) mortals on the near
    plate; children show "Child", not "(Mortal)", so they are untouched. PERF-038's lazy injuries line is re-inserted
    right after the bottleneck line and the chip stays last; all `_injuries`/`_companion_*` uses are behind the ensure
    helpers. GUIDE-353 leaves `first_combat_hint` live for the techniques screen and mentorship. GFX-316 changed
    `_alpine_life` output without bumping GroundCache.VERSION, but GFX-315 bumped it to 9 right after, so no stale cache.
    C-460/C-461 friends load with zero errors; their secret flags follow the `secret_<id>` pattern.
  - Notes (not filed): GUIDE-353 parts 2-5, WU-709 parts 2+, WU-707 near-plate render, GFX-315 autumn/winter and GFX-316
    renders not taken. Renders not re-viewed by me.
