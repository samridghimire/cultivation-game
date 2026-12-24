# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 4371ae8a

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-23 (reviewer, 4th run): reviewed 20e0fdaa..5bb01c04 (GFX-487, SIM-289, C-553, WU-794, SIM-290, SIM-291, GFX-486,
  C-555, WU-791, SIM-296, WU-796, GFX-488; [PLAN]/[REVIEW] skipped). Main green apart from my own mid-run edit (6125
  passed). No BACKLOG/CHANGELOG edits by workers; no new binary assets (sprites.json regions/tints of tracked Ninja
  Adventure files); no SAVE_VERSION change.
  - Checked: SIM-296 reads the spar cooldown key ("spar:" + id in npc_action_days) and falls through to the qi-spot line.
    WU-796's plate state is cached in _refresh (player_changed), so label_text stays cheap. GFX-488's rock_variant hashes
    the position (no rng draw, layouts keep their seeds); den art only draws for the ridge look in azure_peak; rock_kinds
    is validated. C-553's seasonal happenings are met_-blocked and generic enough for every ruins place.
  - Fixed: WU-794's whole-word row_kind dropped every inflected keyword, so "Tomorrow: good for fishing.", "Hunting: ...",
    "herbs thrive" and "Good for gifts" lost their Today icons; words now take a plain ending (s/es/ing/ed/er/ers), still
    whole-word ("beggar", "walks", "wants" stay out), with tests. C-555 gave the Pavilion's new disciples "Ma's Skinning
    Knife", a keepsake whose text says Hunter Ma pressed it on you after the raiders; the Pavilion now gives a new
    Ledger Skinning Knife (same stats/price, no_shop, own tinted icon).
  - Notes (not filed): C-555 and SIM-296 move hints-player sim numbers; QA-309 already covers them. GFX/WU renders not
    re-viewed by me.
  - Filed: nothing.
- 2026-12-24 (reviewer): reviewed 5bb01c04..57917851 (SIM-294, SIM-293, QA-294, GFX-489, SIM-297, WU-797, WU-795, C-554,
  QA-309, SIM-298, SIM-299, SIM-300, GFX-491, C-556; [PLAN]/[REVIEW] skipped). Main green (6146 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (sprites.json look entries only); no SAVE_VERSION change (SIM-300's
  letter_visit_day_<id> lives in world_flags, which already save; old flags without a day still pay the visit bonus).
  - Checked: SIM-294's call_mission_id picks the realm-fitting row when given the player (start_call and the mission board
    pass it), both call rows clear the same flag; the validator caps max_realm at the foe's realm (mortal foes to QR).
    SIM-298's load rule (foe stage <= min_stage + 1 within min_realm) holds for all missions; new rows' foes exist.
    SIM-299's equip_if_empty only fills an empty slot and skips items with an equip warning or refusal; tests cover
    report and buy. SIM-300: home_call_hint skips the letter_visit_day_ keys (both share the letter_visit_ prefix), and
    both days are GameClock.total_days. WU-795 only widens the key_bar constant to the live bar. GFX-491's plateau pines
    are seeded by region id and keep clear of places/roads/NPC spots.
  - Fixed: Scenery.plateau_pines' doc said it returns [{pos}] dictionaries; it returns Vector2 feet.
  - Notes (not filed): SIM-298 measured all Foundation-year fights (33% < 50%), not mission fights only (its Follow-up asks
    for a per-source split). Sim-only changes (SIM-293/297, WU-797) not re-run; GFX/WU renders not re-viewed by me.
  - Filed: QA-312 (P0): refresh the balance baseline after SIM-298 and SIM-299 (both landed after QA-309's refresh).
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
