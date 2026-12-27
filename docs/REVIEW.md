# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: df620b3f

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-26 (reviewer, 3rd run): reviewed 9d407764..42fa36e4 (SIM-346, C-574, GFX-522, SIM-345, WU-812, SIM-347,
  SIM-348, WU-813, WU-811, SIM-349; [PLAN]/[REVIEW] skipped). Main green (6312 passed before my fix). No BACKLOG/CHANGELOG edits
  by workers; no new binary assets; no SAVE_VERSION change (SIM-346's adult_help_<id> month stamp lives in world_flags).
  - Checked: SIM-346 pays only rogue, of-age, non-negative-favor children with a profession, once per month (stamped),
    and validates its family.json block. SIM-347 passes descendants to both sync_alliances calls, refuses courted
    candidates in check_child_match and skips children below min_child_favor in the hint. C-574's eight forest
    happenings are once-only, seasonal, fight-free, each with one rumour; favor ids are Qingshi villagers. WU-813's log
    box hides only while empty; WU-811 only lifts two label colours. SIM-345/348 are sim-only (SIM-348 adds a baseline
    section). SIM-349 widens check/candidates to grandchildren (generation 2 only) and names great-grandchild births.
  - Fixed: WU-812 landed before SIM-347 and its Family screen called child_match_candidates / check_child_match
    without npc_favor, so someone the player courts was still listed with an enabled Choose (GameState then refused
    with "You are courting X yourself"). The screen now passes npc_favor and npc_clans (clan-friendly sort) and shows
    GameState.child_match_note beside a candidate in a clan; test added. GFX-522 put SPRING_NEEDLE between
    tree_look's doc comment and the function (the doc attached to the const); moved above it.
  - Notes (not filed): SIM-348's Follow-up (the SIM-344 match line never shows because the sect/training lines come
    first) is a real gap in the hint order; for the planner. SIM-346 pays the "else player's region" case only while
    the player stands in the child's region that month. WU-813's cold-run exit 134 stays unexplained. SIM-349's
    Family.is_child_or_grandchild also returns true for a great-grandchild (its doc says child or grandchild); its
    one caller (can_offer_match) is only reached for generation 1-2, so nothing misbehaves yet. Renders (GFX-522,
    WU-811/812/813) not re-viewed by me.
  - Filed: nothing.
- 2026-12-26 (reviewer, 4th run): reviewed 42fa36e4..3bddba24 (SIM-350, C-576, GFX-524, SIM-351, GFX-525, C-575,
  WU-814, C-577, SIM-341, SIM-353, WU-815, SIM-354; [PLAN]/[REVIEW] skipped). Main green (6338 passed with the fixes). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (C-576's Village6 sheet and GFX-525's code-drawn props); no SAVE_VERSION change (SIM-351
  clan_gift_day_/clan_gift_last_, SIM-353 child_hint_day_<id>_<kind> live in world_flags).
  - Checked: SIM-350's gift needs rank >= min_rank or Foundation+, items/sects validated, GameState pays what the letter
    says. SIM-351 stamps on first sight and pays once per calendar year, skips extinct clans, validated. SIM-353's old
    per-child stamp only counts for that child's first pick; nothing else reads child_hint_key. SIM-354's deed_givers
    may list a dead Tian, but his deeds carry blocked_by_flag villager_dead, so no rows. SIM-341's DESIGN.md line is
    an addition under the existing SIM-277 open question. C-575/C-577 npc_favor ids go through the SIM-338 validator.
  - Fixed: SIM-354 buried deed victims in start_session right after world_flags = {} (a no-op) and never in
    load_save_dict, so a pre-C-576 save with villager_dead got a living Tian on load (the test passed only because the
    save dict already held him dead). The call now runs in load_save_dict after ensure_all; the test loads a save
    without Tian. WU-815's marriage line only looked at the player's descendants, so a clan allied through the
    player's own marriage (the first alliance case) showed no pair; marriage_bond_line takes the player, with a test.
    Fixed gift_line's doc (it returns "" when no amount was stored).
  - Notes (not filed): SIM-353/SIM-341 change hint policy; SIM-353 did not run balance (Follow-up). Renders (GFX-524/525,
    WU-814 family_screen.png not rendered) not re-viewed by me.
  - Filed: nothing.
- 2026-12-27 (reviewer): reviewed 3bddba24..cd851015 (GFX-527, C-578, C-579, SIM-352, WU-816, GFX-523, SIM-356,
  SIM-357, WU-817; [PLAN]/[REVIEW] skipped). Main green (6347 passed with the fixes). No BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION
  change.
  - Checked: SIM-352 threads `people` through every Training check/action in GameState, the screens and the NPC menu
    (only the Household guidance entry still uses own children, as its Follow-up says). SIM-357's check_send_child takes
    generation 2 via Family.grandparent_generation; recall, letters and the sect hint cover grandchildren, own children
    first. SIM-356's gift_items/gift_phrase are validated (unknown item, empty or > 40 chars). C-579's new gift items
    exist (game data validates). WU-817's note labels sit in _cards between buttons; only card_<id> is looked up by
    name, so focus is unaffected; GroundCache.flush only waits on queued tasks.
  - Fixed: WU-816 dedented `return true` in screenshot_regions.gd _advance, so a --season=All run quit after Spring;
    re-indented. SIM-352's train line began with a lowercase "your grandchild X is old enough to train"; it now uses
    "Your grandchild " (test updated; the sim matches with contains).
  - Notes (not filed): SIM-356's gift_phrase is appended even when no item came ("40 spirit stones from their
    forges"), acceptable. Renders (GFX-523/527, WU-817 clan/family screens not rendered) not re-viewed by me.
  - Filed: nothing.
- 2026-12-27 (reviewer, 2nd run): reviewed cd851015..57946bb6 (SIM-355, C-582, GFX-529, GFX-526, QA-311, GFX-528,
  SIM-361, WU-818, WU-819, C-583, WU-820, SIM-359; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (C-583's elder_gong reuses the ninja_adventure OldMan sheet with a recolour); no
  SAVE_VERSION change (SIM-361 stamps world_flags clan_aid_day_<clan>).
  - Checked: SIM-361 skips spars, the foe's own clan, the cooldown and the absent block, and is validated. SIM-359 only
    drops the affordability filter from the train pick and names the shortfall. SIM-355's household line walks
    Children.kin_ids with the people dict. WU-818/819/820 are UI/world-only (auction details hidden when empty, toddler
    rows folded, plates shifted inside the view and off HUD rects, family list follow_focus).
  - Fixed: SIM-361's allied-clan striker could be the same NPC who already struck as the grateful ally (Karma.strike_ally)
    or walks as today's companion, so one person struck twice in a bout; alliance_striker now takes a `busy` list and
    fight_enemy passes both, with a test.
  - Notes (not filed): SIM-359/SIM-361 did not run tools/balance.sh (SIM-359 left the family_years 3300 refresh as a
    follow-up). WU-819 parts 3-5 and its renders were not done (the planner should keep them open). Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-27 (reviewer, 3rd run): reviewed 57946bb6..df620b3f (QA-310, SIM-343, GFX-530, C-581, SIM-360, GFX-531,
  GFX-532, SIM-358, GFX-535, WU-821, C-585; QA-310/SIM-343/GFX-530 landed before the last [REVIEW] push but after its
  range; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-535
  reuses the pack's player_idle_down); no SAVE_VERSION change.
  - Checked: C-581's new gift items and C-585's played_weiqi_blind_elder flag exist (the weiqi encounter sets it);
    choice-level renown is an existing pattern. QA-310 restores the shared rank-1 data. WU-821's on_water is only set
    for place plates and shift_clear_x only applies a slide that clears every card. GFX-530's off_water only moves
    generated villagers (data NPC spots are fixed in npcs.json). SIM-343/358/360 are sim/baseline only.
  - Fixed: misty_forest forager_pu's work spot [1200,820] lay inside the pond at (1250,860) (GFX-531's follow-up);
    moved to [1100,820], and GFX-531's marsh-only pond-spot test now checks every region.
  - Notes (not filed): GFX-532's winter contact shadow is drawn under every yard prop in every region, not only Azure
    Peak (fine, props get a snow cap everywhere too). WU-821 parts 3 (the 'Hea..' plate) and 5 are open per its
    follow-ups. Renders not re-viewed by me.
  - Filed: nothing.
