# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 57917851

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-23 (reviewer): reviewed 787876fb..1ffb8dcb (SIM-276, QA-304, SIM-274, C-549, SIM-277, WU-784, WU-783,
  WU-785, QA-305, SIM-278, SIM-283, WU-787, SIM-282 (empty: no code change), WU-788; [PLAN]/[REVIEW] skipped). Main green.
  No BACKLOG/CHANGELOG edits by workers (SIM-277 added a DESIGN.md open question, allowed); no new binary assets (WU-783
  adds sprites.json regions of tracked Ninja Adventure icons); no SAVE_VERSION change.
  - Checked: SIM-276's craft_batches caps by held/needed only for ingredients no local merchant sells, and the step-memo
    reuse in hints() only applies when favor is empty (as SIM-270). SIM-274's near/far ranking keeps the nearer place on
    ties (route order, strict >). SIM-283's main-method line is skipped when the sect offer line is shown and deduped.
    SIM-278's `picked` dict is mutated from the lambda (reference type, works). WU-788's disabled box is a fresh
    StyleBoxTexture (wood_box/duplicate), so the modulate does not leak into other states. WU-787's hidden stretches
    flush the bank polylines (no line across a gap). WU-785's note is set per option on focus/hover; Leave clears it.
  - Fixed: the explore short forms cut place names holding "'s" ("Far stories: Withered Bone Marsh's Corpse Lord's Altar
    (5d)" became "Far stories: Corpse Lord (5d)"; the SIM-263 form did the same, even for an in-region place). Only the
    other-region form now drops the region prefix, at the first "'s "; test added.
  - Notes (not filed): SIM-274 now lets a neighbouring region with more unmet stories beat the current region (spec'd
    ranking; QA-307 measures). SIM-278/SIM-283 show raw route days, not Exploration.travel_days (same as the rest of
    Guidance). SIM-274/SIM-283 sims and balance checks were not run (QA-307 owns it); WU-784/WU-788 shots not rendered.
  - Filed: nothing.
- 2026-12-23 (reviewer, 2nd run): reviewed 1ffb8dcb..206d2f4f (WU-786, C-545, SIM-281, SIM-279, GFX-484, C-551, C-552,
  WU-790, SIM-285; [PLAN]/[REVIEW] skipped). Main green apart from my own mid-run edit (6098 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (WU-786/GFX-484 add sprites.json regions of tracked Ninja Adventure files); no
  SAVE_VERSION change (SIM-281's dry counters live in world_flags, which already save).
  - Checked: every new C-545/C-551 rumor's blocked_by_flag names a real encounter (met_<id>); C-552 encounters are
    validated data. SIM-285's techniques_only pick skips lessons and techniques Techniques.can_learn refuses, and every
    goals() caller that has people/favor now passes them. WU-790's tooltip lines line up (missing_sources_text and
    all_sources_text both list only missing ingredients, in recipe order). SIM-281's place_for_explore matches the
    place by look + explore_tags, as the explore menu passes them; met_new is read before _meet_encounter counts it.
  - Fixed: SIM-281 computed `dry_here` but never used it, so the "all dry: the rest wait for a season or stage" line its
    commit (and the planner's Done row) describe did not exist; its test's third assertion was a tautology. The line
    now shows on days 1-3 of a month when only resting places are left here (Guidance.DRY_WAIT_LINE), with a test.
  - Notes (not filed): JournalScreen.row_kind matches bare substrings ("egg" hits "beggar", "wants"/"walks" are broad);
    a wrong icon at worst. SIM-279 is a sim-picker change only. GFX-484/WU-786/WU-790 renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-23 (reviewer, 3rd run): reviewed 206d2f4f..20e0fdaa (SIM-286, SIM-284, WU-792, SIM-287, C-546, GFX-485, QA-297,
  WU-789, WU-793, SIM-292, SIM-288; [PLAN]/[REVIEW] skipped). Main green (6114 passed). No BACKLOG/CHANGELOG edits by workers;
  no new binary assets; no SAVE_VERSION change (SIM-287 reuses the saved letter_visit_<id> flag).
  - Checked: SIM-284's _route_day_map adds Exploration.travel_days per hop (not memoised per character, so a breakthrough
    is picked up); the _goal_pass_off guard is restored after hud_goal_text. SIM-287's start_dialogue takes the visit
    bonus once (Letters.take_visit_bonus consumes the flag). WU-792's resting note only shows while stories remain.
    C-546's 10 rumors each block on a real met_<C-544 id>. GFX-485's court crags use their own rng (other layouts keep
    their seeds) and the validator caps them. WU-793's All sources block stays closed on selection. SIM-292 only drops
    the stag mission's max_realm to qi_refining (Qi Refining disciples keep it).
  - Fixed: SIM-288 opened starter_gear_hint to sect members, but test_starter_gear_hint_for_a_gearless_rogue still
    asserted "a sect member has the armoury" at Qingshi, which now only holds because 25 > 0.75 x 30; the assertion now
    says so and checks a sect member with 40 stones does hear of the 25-stone sword. The SIM-130 doc names sect members.
  - Notes (not filed): SIM-288 missed its acceptance (first_gear 5/10, spec asked >= 7/10); the planner decides whether
    to loosen SECT_GEAR_STONE_SHARE. SIM-292 notes patrol_cloud_sea_foxes (mist_fox, QR1) still reaches Foundation.
    WU-789's covered_places uses constant panel rects at zoom 1. GFX-485/WU-789/WU-793 renders not re-viewed by me.
  - Filed: QA-308 (P0): refresh docs/balance_baseline.txt; SIM-288 and SIM-292 both changed sim numbers and left it stale.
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
