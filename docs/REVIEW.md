# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 71939094

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-24 (reviewer, 2nd run): reviewed 57917851..021fd485 (GFX-490, SIM-295, GFX-492, SIM-301, C-557, GFX-494,
  C-558, WU-798, SIM-305, GFX-495, QA-312; [PLAN] skipped). Main green (6160 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (sprites.json regions of tracked Ninja Adventure files); no SAVE_VERSION change.
  - Checked: SIM-305's Exploration.enemy_in_reach sits in eligible_encounters, so rolls, the GUIDE-030 foe list and
    outgrown_hint share it; it only skips a forced top-level `enemy` of the player's own realm > stage + 1 from Foundation
    on (choice enemies untouched, foe stats untouched). GFX-495's plateau_pines refactor keeps its seed key and blocked
    set (low_ground false); pens are validated against yards/footpaths/square/festival square/home/folk spots; Qingshi's
    grove and pen clear every NPC home pos too. GFX-490's merchant `look` is validated (MERCHANT_LOOKS). GFX-492's
    floor_patches are validated (0-24) and the world only redraws on events. C-558's 18 rumors sit in regions with a
    merchant and fall quiet on the met_ flags.
  - Notes (not filed): C-557's market stories (Pavilion text) also roll in other city-tagged regions until SIM-306 lands
    (its Follow-up says so). test_plateau_pines_unchanged_by_refactor only checks determinism. GFX/WU renders not
    re-viewed by me; sim-only changes (SIM-295/301, GFX-494) not re-run.
  - Filed: QA-313 (P0): QA-312's baseline was generated before SIM-305 landed (no per-source table, Foundation-year
    <50% still 620/1200), so docs/balance_baseline.txt is stale for the Foundation-year, road-encounter and log sections.
- 2026-12-24 (reviewer, 3rd run): reviewed 021fd485..f86a3c77 (SIM-306, SIM-303, WU-799, SIM-302, GFX-493, SIM-304, QA-313,
  SIM-308, SIM-310, GFX-500, C-547; [PLAN]/[REVIEW] skipped). No BACKLOG/CHANGELOG edits by workers; no new binary assets
  (GFX-500 adds two sprites.json regions of the tracked Ninja Adventure TilesetHouse.png); no SAVE_VERSION change.
  - Checked: SIM-306's `regions` filter sits inside eligible_encounters, so rolls, plates and unmet counts agree; the
    market_*/qingshi_* stories it left open use the city/village tags only one region has, and the open
    azure_peak_sword_scar is discovery_only. SIM-308's "pays part of it" pick skips missions that do not fit the days
    left or are too dangerous. GFX-500's variant 0 has no sprite key and falls back to the region house. WU-799 nudges
    only visible NPC/roamer plates. C-547 (array recipe 3 -> 2 days) refreshed its own baseline sections.
  - Fixed: SIM-304's checklist item "Cultivate to <realm> (~N days) for the <rank> trial" used days_to_next_stage, so a
    Qi Refining 3 disciple read the days to its 4th stage as the days to Foundation Establishment. Days now show
    only when the gate is the next step (next stage: days_to_next_stage; next realm's start: days_to_bottleneck), else
    none (Guidance._days_to_realm_gate); the test asserts the bottleneck estimate.
  - Notes (not filed): SIM-306's commit message says qingshi_village_*/fallen_star_market_* ids were swept; they were
    not, but no other region rolls their tags. WU-799/GFX-500 renders not re-viewed by me. SIM-308 follow-up (rank-0
    contest waiters take no missions) is for the planner.
  - Filed: nothing.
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
  SIM-318, GFX-505, GFX-504, C-564; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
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
