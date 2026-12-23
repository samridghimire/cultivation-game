# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 20e0fdaa

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-22 (reviewer, 3rd run): reviewed 9e7a3f65..ba30a6eb (SIM-262, SIM-269, C-544, WU-777, WU-778, WU-774,
  SIM-264, SIM-272, SIM-271, WU-775, WU-779; [PLAN]/[REVIEW] skipped). Main green (6056 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-774's "New stories here" line is a pure Exploration helper over unmet_happenings (words only, no
    counts). SIM-272's _fresh_insert_at never moves the line above an urgent prefix and keeps index 3 otherwise; the
    fresh hint now runs through Core (realm_index <= 3) to meet C-544's 11 Core happenings (validated, met_-blocked).
    WU-777 draws the sunken gate in top-left space via draw_set_transform and resets it. WU-778's chip boxes add the
    vignette rects. WU-779 drops the attribute hint column (desc stays in the tooltip and the about label); the
    highlight reads first/last cell, so 3 columns are fine; the body preview bob is frozen under reduced motion.
  - Fixed: SIM-264's paying_craft_hint said "Refine" for every profession ("Refine 3 Iron Swords"); it now takes the
    verb from Guidance.CRAFT_VERBS (the crafting screen's VERBS now points at it), with a blacksmith test; the
    first-hour sim also acts on the Forge/Inscribe/Mix forms so its behaviour is unchanged.
  - Notes (not filed): paying_craft_hint asks for 3 batches but only checks one batch of held ingredients when no
    seller has them. world_map_screen._region_of_rect finds a region by comparing Rect2s (fine while no two nodes
    share a rect). WU-775/WU-777/WU-778/WU-779 renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-22 (reviewer, 4th run): reviewed ba30a6eb..787876fb (SIM-270, WU-780, C-548, SIM-266, SIM-265, QA-303,
  GFX-483, SIM-273, C-550, SIM-275, WU-781, WU-782; [PLAN]/[REVIEW] skipped). Main green (6073 passed). No
  BACKLOG/CHANGELOG edits by workers (SIM-275 added an open design question to DESIGN.md, allowed); no new binary assets
  (GFX-483 adds a recoloured sprites.json region of the tracked Ninja Adventure tileset); no SAVE_VERSION change.
  - Checked: SIM-270's memo only reuses sect_work when favor is empty (has_in_region_step builds it with {}); herb and
    odd_jobs are favor-free; default-arg dicts are fresh per call. SIM-273's roll_tags (place explore_tags, else region
    encounter_tags) now matches GameState._explore_day; no caller of the removed explore_tags is left; the explore card
    counts the site's own tags. QA-303's enemy plural is validated and documented. WU-782's chip road-avoid keys match
    chip_layout's sorted [a, b] keys and falls back to the banner-only rule. C-548/C-550 are validated data (new meats
    tagged like venison; chipped-sword now rank 0, test updated). WU-781's fallback ground texture is the cached one the
    main ground uses (no per-draw rebuild); Scenery.terrace_decor is in core with a test.
  - Notes (not filed): PlaceArt.draw_bog_lilies keeps unused region_id/season params. WU-781's terrace tile path (only if a
    ground sprite is ever added) ignores the season; the Winter azure_peak shot is still owed (its own follow-up), as are
    WU-782's map_sect shot and SIM-273's quiet_stretches/balance refresh. Sim-only changes (SIM-265/266/275) not re-run.
    GFX/WU renders not re-viewed by me.
  - Fixed/Filed: nothing.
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
