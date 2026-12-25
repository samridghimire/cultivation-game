# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 3e4fa35b

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-24 (reviewer, 3rd run): reviewed f86a3c77..4371ae8a (C-560, GFX-499, SIM-309, SIM-311, GFX-501, SIM-307,
  GFX-496, GFX-497, C-562, SIM-312, SIM-313, SIM-314, GFX-498; [PLAN]/[REVIEW] skipped). Main green (6187 passed). No
  BACKLOG/CHANGELOG edits by workers; no new binary assets (sprites.json regions/recolors of tracked Ninja Adventure
  files); no SAVE_VERSION change (SIM-312 derives the last mission day from mission_cooldowns).
  - Checked: SIM-307/313 courtship lines use Family.check_court/check_partner, so kin, married and underage people are
    skipped; the court line is inserted 2nd after _sit_beats_meditation. SIM-314's dual line goes through
    Family.check_dual_cultivation (no line at a bottleneck or without roots) and outranks "Meditate beside". SIM-312 only
    fires for a rank that has its contribution but waits on a contest or realm gate, and not when the duty line shows.
    GFX-497 widens the forge look to workshops in the validator, world.gd and village_life.gd alike. GFX-501's plank
    variety hashes the position (no extra rng draws). C-560/C-562 stories are Foundation-gated, region-bound and
    met_-blocked, each with a matching rumor.
  - Fixed: SIM-313's _candidate_hint called npc.age_years() before its null check and could name the player if `people`
    ever held them; it now skips null and the player first.
  - Notes (not filed): SIM-312/313/314 did not run their sim acceptance or balance check; QA-314 (baseline refresh)
    already covers the hints-player numbers. SIM-313 left out the spec's rate limit. GFX renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-25 (reviewer): reviewed 4371ae8a..53a7d92a (GFX-502, SIM-316, WU-800, SIM-317, C-559, GFX-503, QA-295, WU-801,
  SIM-318, GFX-505, GFX-504, C-564; [PLAN]/[REVIEW] skipped). Main green (6256 passed). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (sprites.json regions/tints of tracked pack files); no SAVE_VERSION change.
  - Checked: GFX-505's damp patches and reed beds use their own rng appended after the existing marsh features, so
    earlier layouts keep their seeds. GFX-502's abode `look` is validated (ABODE_LOOKS). GFX-504's scorch hashes the
    position; its battlefield field test keeps it clear of places, NPC spots and the home. WU-801 hides only place
    plates (not NPCs/roamers) under a HUD panel. C-559's test covers C-564's region-bound family stories too.
  - Fixed: C-564's married_only/parent_only gate (Exploration.realm_allows) has no `npcs`, so Family.living_spouses
    treated every spouse as alive: a widowed player still met "the one you married takes your hand", and a parent
    whose children died met "your child sits by the well". Folk.available (the roll's folk_ok hook, which has npcs)
    now also needs a living spouse / child, with a test. family_hot_spring_morning's "The sect can spare you" (not
    sect_only) now reads "Cultivation can spare you".
  - Notes (not filed): the unmet-story counts/plates (eligible lists without folk_ok) still count family stories for a
    widowed player. C-564 moves hints-player sim numbers a little (its Follow-up says so); the next baseline refresh
    covers it. GFX/WU renders not re-viewed by me; sim-only changes (SIM-316/317/318, QA-295) not re-run.
  - Filed: nothing.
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
