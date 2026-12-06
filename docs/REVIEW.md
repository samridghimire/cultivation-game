# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 4ecebb83

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
- 2026-12-05 (reviewer, 3rd run): reviewed 61b3197f..99becda1 (C-467, PERF-039, GFX-322, GFX-321, SIM-087, GFX-319,
  LIFE-003, GFX-318, GFX-323; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (facesets/idle/attack frames are existing Ninja Adventure files, covered by the pack row in ASSETS.md); no
  SAVE_VERSION change. Nothing fixed or filed.
  - Checked: C-467's renamed places carry no `wanted` block, so no saved `market_regular` key is orphaned (only the
    transient glut key and the stall-pick seed change). PERF-039's cache key covers everything `_best_buy_scan` reads
    (character dict hash, region, day, season, data instance) and returns copies. LIFE-003 probe: 40 fresh QR1
    characters need 3-17 yrs (even at 0.6 density) against ~100 left, so the urgent line does not fire for normal
    players. GFX-323 recomputes the pool prefix when region/sect/age/realm change (fixes my GFX-320 note). GFX-322 keeps
    the overlap rule in core (`Scenery.tree_clear`, tested).
  - Notes (not filed): LIFE-003's character sheet uses density 1.0 while the card line uses the local density, so the
    card can warn while the sheet's line is grey in a thin-qi region. PERF-039 hashes `c.to_dict()` per call; the card
    is still 19-68 ms per `hints()` (PERF-040 is filed). GFX-323's `pack_key` now formats a string per NPC per `_draw`.
    SIM-087 median first Foundation 973 days (target 900 not met). Renders not re-viewed; several workers skipped shots.
- 2026-12-06 (reviewer): reviewed 99becda1..76a2c562 (WORLD-009, C-468, WU-712, GFX-317, QA-258, LIFE-004, SIM-088,
  GFX-325, GFX-324; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets
  (beast sheets are existing Ninja Adventure files); no SAVE_VERSION change (C-468's `keeper` is data on places).
  - Fixed: C-468 appended " with <keeper>" after the clinic's "(you have N)", e.g. "Pay the doctor to heal your Broken
    Bones (20 stones) (you have 3) with Doctor Bai Rong". The keeper now replaces "the doctor" ("Pay Doctor Bai Rong to
    heal ..."); test added.
  - Checked: WU-712 waits on the tribulation/combat report's `closed` (one-shot) and `_show_epilogue` is idempotent, so
    my last note is fixed. LIFE-004 fixes my LIFE-003 note: card and sheet both use `pace_density` (richer of current and
    abode region). GFX-325's `tree_blockers(skip_groves)` indexes landmarks in the same order as `landmark_rects`. GFX-324:
    pack beasts face right and are mirrored like generated foes unless `faces` is -1; `beast_sheets` keys are validated
    against DuelStage.BEAST_KEYWORDS.
  - Notes (not filed): GFX-324 `beast_by_enemy` lists silver_carp/marsh_eel, which no enemy uses yet; its frame cache is
    keyed by path+index, so two entries sharing a file must share frame size/layout (they do today). The clinic pay
    label with a keeper and a savings note runs ~116 chars (wraps). GFX-324/GFX-325 Misty Forest and fight shots not
    taken; renders not re-viewed by me.
- 2026-12-06 (reviewer, 2nd run): reviewed 76a2c562..82ad809f (LIFE-005, C-009b, WU-713, PERF-040, GFX-326, SIM-089,
  C-469, GFX-327, GUIDE-356, GFX-329; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets; no SAVE_VERSION change. C-009b ran the balance refresh in its own commit.
  - Fixed: C-009b moved the Misty Forest `forest_wolf` encounter to a new `young_mist_wolf`, which no beast listed, so a
    Beast Tamer could no longer tame the rank-0 Mist Wolf in the forest (only beast tides and sect hunts still gave
    one). Added an optional `also_enemies` list to beasts.json (documented in `_doc`, validated: known enemy, not shared)
    and mapped the young wolf to the Mist Wolf companion; test covers the forest encounter's enemy.
  - Fixed: WU-713's `Npc.pool_prefix_of` picked a rogue villager's pooled sheet by the *player's* current region, so a
    letter/thanks card read away from the friend's village showed a different face than the world sprite (and a
    visiting villager changed looks). It now uses the person's `home_region` (current region as fallback); test added.
    GFX-329's duel-stage person foes use the same helper, so they follow.
  - Fixed: C-469 "Old Ge, a woodcutter who has never cultivated a day in his life swings" missing comma.
  - Checked: LIFE-005 remedy only shows under the urgent pace line and each branch is length-bounded; PERF-040 memos key
    on the whole character dict, flags, people, favour, day and data instance (people hashes NPC object ids, so a
    same-day NPC state change could serve a stale line until the day turns; acceptable). GUIDE-356's " from " form keeps
    the dup-check (get_slice " from ") and the screenshot asserts ("Village Clinic treats it") still match.
  - Notes (not filed): C-469 gives the ghostly marsh ferryman (refuses payment, "the dead pay me") and the mortal
    one-stone causeway ferryman the same name, Ferryman Kuang; a writer may want to split them. Renders not re-viewed.
- 2026-12-06 (reviewer, 3rd run): reviewed 82ad809f..4ecebb83 (WU-714, SIM-081, PERF-041, SECT-050, C-470, GUIDE-357,
  WU-715, GFX-330, SECT-051, GFX-328, C-464; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers;
  no new binary assets (GFX-328/GFX-330 map existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: C-464 made rain_cap_broth `taught` and moved it into Pu's first lesson, so a save that already had that lesson
    (but never cooked the broth) could never learn it again. `Cooking.is_known` now also counts a dish whose friend
    lesson is already in `lessons_taught` (Folk.dish_teacher); test added.
  - Fixed: SECT-051's "Outer contest opens today: enter at ..." and the older "The <sect> contest is open this month;
    enter at the sect hall." both showed on the opening day; the second now waits for day 2; test added.
  - Checked: SECT-050 follows the owner's answer and its spec (by_contest validated: not rank 0, not with a trial, one per
    sect, needs a contest; auto_promote never climbs into it; `_set_rank` resets trial_losses; only the outer contest's
    champion is promoted; the trial button returns the contest reason). WU-715's goal_target plate wins crowd_keep and
    skips hiding. PERF-041's cache recomputes on the first two draws only (harmless). GUIDE-357 lines stay <= 84.
  - Notes (not filed): SECT-050's balance refresh shows no sim seed ever reaching Inner Disciple (the sim never enters
    the contest), so first-promotion timing is unmeasured until the sim policy enters it (worker's follow-up; planner).
    GFX-330's `landmark_cliff` is unsuffixed, so every region's cliff landmarks/edges now draw pack boulders, not only the
    two peaks; a tall cliff draws one boulder at its foot. Renders not re-viewed by me.
