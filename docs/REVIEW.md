# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 61b3197f

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
- 2026-12-05 (reviewer): reviewed 595cddbb..aba55c6d (SIM-076, C-463, SIM-085, SIM-086, GFX-002, C-447, C-466, GFX-003,
  F-005e, GFX-004; [PLAN]/[REVIEW] and owner commits skipped except for a check). Main green. No BACKLOG/CHANGELOG edits by
  workers (the owner's doc archive moved them, fine); no SAVE_VERSION change; the only new binaries are the owner's Ninja
  Adventure pack (CC0, listed in ASSETS.md); workers only map it in data/sprites.json.
  - Fixed: F-005e inserted `breakthrough_text` between WU-578's doc comment and `root_title_text`, leaving the comment on
    the wrong function; moved back. Added a best-buy line length test over every region, two realms and three purses
    (SIM-085 only checked four regions at 600 stones; the last fallback form has no length guarantee).
  - Filed P0 QA-257: C-447 (new 25-stone sword + Qingshi smithy) and F-005e (root breakthrough_mod) both changed balance
    numbers and skipped `tools/balance.sh --check` although their specs required it.
  - Checked: F-005e's term reaches NPCs (npcs.gd uses `attempt_breakthrough`), zero-mod/no-root terms drop out, clamp
    tested. SIM-076's pill line and SIM-085's best-buy line don't duplicate (name check before append). C-447's soft-lift
    only applies to person labels; GFX-004's `pack_key` falls back to the placeholder for children, cultivators, sect
    members and regions without a pool; `pool_pick` uses `String.hash()` (stable across runs).
  - Also removed an orphan `tests/unit/test_zz_probe.gd.uid` that GUIDE-354 (f246212b, after this range) committed.
  - Notes (not filed): `best_buy_offer` scans every item x merchant within 2 road days on each `hints()` call (today >= 0);
    watch the HUD card cost in the next PERF pass. GFX-004 `pack_key()` runs per `_draw`. C-447's follow-up (villager
    haunts reshuffle when a place is added) is a real layout-stability issue for the planner. SIM-085's baseline refresh
    was large and mixed with older drift (worker says so).
- 2026-12-05 (reviewer, 2nd run): reviewed aba55c6d..61b3197f (GUIDE-354, END-001, WU-710 part 1, GFX-005, NAME-001,
  QA-257, LIFE-002, WORLD-008, END-002, GFX-320; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-005/GFX-320 map existing Ninja Adventure files). END-001 bumped SAVE_VERSION to 3
  with a v3 fixture and defaults in from_dict.
  - Fixed: END-002's epilogue was not in `_blocking_except_encounter`/`digest_blocked`, so `ui_modal_changed` stayed
    false: the player could walk and interact behind the epilogue, and the status panel, log, banners and digest showed
    over it. Added; the epilogue test now asserts `_is_blocking()`.
  - Fixed: GUIDE-354's `dated_line_due` treated the last 3 days of every sect month as "duty due" even when the duty
    was met or the rank owes none (outer disciples), so the practise hint vanished ~10% of days for every sect member.
    It now also needs `Sects.duty_reminder() != ""`. The test used rank 0 (no duty) and only passed because of the bug;
    it now covers rank 0, rank 1 owed, and rank 1 met.
  - Checked: END-001 chance is computed before the bonuses are spent; a fall in any wave kills; a failed roll costs qi
    only; `_can_act` refuses actions once ascended. NAME-001 rerolls in Npcs.spawn and tournament names (the only
    generators). WORLD-008 rendezvous hash picks unique anchors. LIFE-002 lifespan bonus is validated 0..50/level.
  - Notes (not filed): on a successful ascension `_on_game_ended` closes the tribulation report at once, so the player
    never sees the final waves (END-002 could open the epilogue after the report closes). GFX-320 caches the pool
    prefix per node, so a child turning 12 or an NPC joining a sect keeps the old look until the region reloads.
    LIFE-002 and END-001 change balance numbers without a balance.sh run (worker follow-ups say so). Open worker
    follow-ups: WU-710 plate-overlap test, GFX-005 1920x1080/shop shots, GFX-320 region renders. Renders not re-viewed.
