# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 57946bb6

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-26 (reviewer, 2nd run): reviewed a0b4180c..9d407764 (SIM-339, SIM-315, WU-807, SIM-340, WU-809, GFX-516,
  SIM-342, C-572, GFX-519, SIM-344, WU-810, GFX-521; [PLAN]/[REVIEW] skipped). Main green (6289 passed with the fixes). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change (SIM-340 keeps its state in world_flags). WU-807's empty
  `claim WU-807` commit reached main (the rebase did not drop it); harmless.
  - Checked: SIM-342's match uses Npcs.is_eligible (generated, unmarried, adult), gender rules, are_related/is_close_kin,
    same region or the child's sect home, and the gift; the population cap only lifts for the player's descendants and
    their spouses; grandchild births post one family line and skip the generic/full-month news. SIM-344 runs after the
    training and sect picks with its own 90-day cooldown on the shared stamp. SIM-315's contest line hides when the hall
    is farther than the month has left. C-572's npc_favor ids are all Qingshi villagers; the untagged "village" stories
    only roll in Qingshi (the one region with that encounter tag). WU-809/810 touch capture scripts only.
  - Fixed: SIM-340 only wrote letters for children sent after it landed (the join day is stamped in
    send_child_to_sect), so a child already in a sect in an older save never wrote; sect_letters now backfills the join
    day on first sight (letters start a year later), with a test. WU-807's Family-screen notes matched by name prefix, so
    "Shen Lin ..." notes showed under "Shen Li"; it now needs the name plus a space, with a test. Dropped SIM-342's unused
    `father` local in GameState._grandchild_line.
  - Notes (not filed): SIM-342 may offer someone the player is courting (any generated eligible NPC) as a match; a
    design call if it matters. SIM-339/SIM-342 did not run tools/balance.sh --check (SIM-339 moves the armor hint to Qi
    Refining stage 1, which shifts first-year fight rows); the next baseline refresh should cover it. Renders
    (GFX-516/519/521) not re-viewed by me.
  - Filed: nothing.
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
