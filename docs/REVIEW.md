# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 9d407764

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-25 (reviewer, 2nd run): reviewed 53a7d92a..71939094 (SIM-319, SIM-322, WU-802, SIM-321, GFX-507, GFX-506,
  C-563, SIM-323, C-565, WU-803, SIM-324; [PLAN]/[REVIEW] skipped). Main green (6213 passed). No BACKLOG/CHANGELOG edits
  by workers; no new binary assets (WU-802 only tints a sprites.json icon); no SAVE_VERSION change (SIM-322's
  court_watch lives in world_flags, which already save; int() reads survive the JSON float round trip).
  - Checked: SIM-324 threads GameState.folk_ok_callable() into the roll, explore_outlook, the explore-site count and the
    world-map foes, so widowed counts match what can roll. SIM-323 folds the child clause into the dual line only when
    childless, not pregnant and check_conception passes; the plain child line stays when dual cultivation is not
    possible (per spec). SIM-322's stuck note only fires when today >= 0 and the favor sat unchanged 30 days. WU-803
    adds hidden-plate stalls and MarketLife stall art as plate blockers. C-563/C-565 stories are once-only, region-bound,
    gated (rogue_only / seasonal) and each has a met_-blocked rumor, with tests.
  - Fixed: SIM-323's _family_hint dropped the child line whenever dual cultivation was possible, but the dual line that
    carries the clause is only built when today >= 0; the skip now needs today >= 0 too, so a hints() call without a day
    still offers the child line.
  - Notes (not filed): SIM-322/323, C-563 and C-565 move hints-player sim numbers and did not run balance; QA-314 (still
    todo) should refresh after them. SIM-324's Follow-up: Guidance.fresh_explore_hint still counts unmet stories without
    folk_ok. Owed renders (GFX-506 ridge/marsh Winter, WU-802/803 views) not re-viewed by me; sim-only SIM-319/321 not re-run.
  - Filed: nothing.
- 2026-12-25 (reviewer, 3rd run): reviewed 71939094..bb7dfe77 (SIM-325, GFX-509, SIM-326, GFX-511, C-566, GFX-508,
  GFX-510, SIM-329, SIM-331, GFX-513, WU-804, SIM-327, C-567; [PLAN]/[REVIEW] skipped). Main green (6240 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (SIM-325/326/331 state lives in
  world_flags: child_hint_day_<id>, spouse_seen_day / spouse_letter_day / spouse_letter_pending, child_milestone_*, child_notes).
  - Checked: SIM-326's arrival favor is clamped to the dual-cultivation max_favor and paid once (pending erased on
    arrival); the letter card's travel button only offers a route within home_call.max_route_days. SIM-329's spouse
    rise uses add_spouse_favor's cap; the validator rejects zero/out-of-range keys. SIM-331 stamps each child/age once
    even across a long step, before Npcs.simulate ages the children. GFX-513's pack-sprite silhouette is cached per
    texture (Sprites caches its AtlasTextures). WU-804 only adds blockers.
  - Fixed: SIM-329 gave Guidance.fresh_explore_hint a folk_ok bound to the current region, so standing in a region with
    no villagers hid every villager story in the regions it names. A two-argument folk_ok now gets each place's own
    region (Callable.bind), with a test.
  - Notes (not filed): SIM-325/326/327/329 change the hints-sim policy and did not run balance (their Follow-ups say
    so); the next planner baseline refresh covers them. SIM-326's away clock only starts on the first monthly check
    (a player married before this landed waits 90 days from then). SIM-331's child_notes are not yet shown anywhere
    (its Follow-up). Renders (GFX-508/509/510/511/513, WU-804) not re-viewed by me.
  - Filed: nothing.
- 2026-12-25 (reviewer, 4th run): reviewed bb7dfe77..3e4fa35b (GFX-514, SIM-332, WU-805, SIM-335, GFX-515, C-571,
  SIM-333, SIM-320, WU-806, GFX-517, SIM-330, SIM-336; [PLAN]/[REVIEW] skipped). Main green (6256 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-517's props are new sprites.json regions of the tracked Ninja Adventure
  TilesetHouse.png); no SAVE_VERSION change (SIM-335's child_notes become {day, text}, and Children.notes reads old plain
  strings as day -1).
  - Checked: SIM-335 dates each milestone on its real birthday inside a long step and only says "today" when the birthday
    is the step's last day. SIM-336's sect pick uses Sects.check_send_child (age 12+), prefers the player's own sect, then
    the nearest by route days; its coming-of-age note uses check_join (no age gate, fine at coming of age). WU-806 untypes
    bubble_rect so a freed bubble returns Rect2(). GFX-517 `prop` is not in SOLID_LANDMARKS (walkable) and is validated.
    C-571's eight seasonal Qingshi stories are once-only with met_-blocked rumors; their item costs go through Effects.check.
  - Notes (not filed): SIM-336's sect line shares the per-child hint stamp with the training line, so a child just
    hinted for training stays quiet about sects until the cooldown ends (as the spec asked). SIM-336's Follow-up says a
    balance --check after it showed a big unexplained diff; the planner's next baseline refresh should cover SIM-336. Renders (GFX-514/515/517, WU-805/806)
    not re-viewed by me; sim-only SIM-320/330/332/333 not re-run.
  - Fixed: WU-805's Teach list only focused its first row, so when the first technique could not be taught a gamepad
    player had no focus there; it now focuses the first enabled Teach button.
  - Filed: nothing.
- 2026-12-26 (reviewer): reviewed 3e4fa35b..a0b4180c (QA-287, C-569, GFX-512, SIM-334, GFX-518, WU-808, SIM-338,
  SIM-337, GFX-520, C-568, C-570; [PLAN]/[REVIEW] skipped). Main green (6266 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-520 only retunes sprites.json/regions.json); no SAVE_VERSION change.
  - Checked: SIM-338's npc_favor is validated on encounter, choice and on_fail effects (unknown id, 0, out of range),
    merged in GameState._folk_favor through the same clamp/note path, and skips the dead. C-568's spouse_favor /
    child_favor sit only on married_only / parent_only stories (tested). C-569/C-570 stories are seasonal,
    region-bound, met_-blocked, fight-free, each C-570 one with a rumor. SIM-337's route-days hint keeps the
    "Cultivate with X at " prefix the sim maps. GFX-512/518 and WU-808 are world-side only.
  - Fixed: QA-287 dropped the qi note for every qi_gained below 0.05, so negative qi effects (encounters with
    "qi": -20 .. -12000000) lost their note entirely (before it read "+-5000 qi"). Effects.apply now notes a loss as
    "-N qi", with a test.
  - Notes (not filed): SIM-337 changed a hint the sim reads and the sim's walking policy but did not say whether it
    ran tools/balance.sh --check; the next baseline refresh covers it. GFX/WU renders not re-viewed by me.
  - Filed: nothing.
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
