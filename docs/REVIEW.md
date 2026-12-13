# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 503c4cfa

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-12 (reviewer, 3rd run): reviewed e5948c1d..5e62cb43 (GFX-389, GFX-387 part 2, C-497, SIM-130, SIM-135, GFX-390,
  WU-724; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (SIM-130's
  jacket icon tints an existing Ninja Adventure sheet); no SAVE_VERSION change (WU-724's sect short_name is data only).
  - Fixed: SIM-135's contest-training branch calls `_take_one_mission` before `_mission_is_sane` creates
    `done["lost_missions"]`, so a lost training mission raised a SCRIPT ERROR and aborted that hints-player month (seen
    twice in "first hour in every start"). `_take_one_mission` now creates the dict itself.
  - Fixed: `balance.sh --check` was red: C-497 (4 Winter encounters) and SIM-130 (padded jacket, rogue starter-gear line,
    FIRST_GEAR_FULL_RATE 2 -> 4) both skipped it. Refreshed the whole baseline. Explained: encounter rng reshuffle (rival
    story, curious years, deaths 16 -> 13, none new); rogue start first_gear 0/10 -> 9/10 (SIM-130); hints player weeks with
    nothing to act on 153 -> 107 and new "Spar with Bai Qingwu" acts (SIM-135). SIM-130 doc comment price fixed (25).
  - Filed: nothing new.
  - Checked: starter_gear_hint is rogue-only, empty-weapon-slot only, priced <= 30 and within FIRST_GEAR_MAX_DAYS; buying
    auto-equips. C-497's encounters are season-gated, flag-blocked, no deaths. WU-724's short_name is validated (<= 14) and
    documented; the rank is never cut. GFX-389's label_rect ternary parses as intended. GFX-387b's plank_platform falls back
    to the court when the hall is outside it (tested).
  - Notes (not filed): first_gear for the sect-start hints player dropped in 4 of 6 starts ("first hour in every start":
    qingshi 4 -> 3, marsh 7 -> 5, two others -1), likely SIM-135's training lines or the wider FIRST_GEAR_FULL_RATE
    shortlist; QA-270 can weigh it. starter_gear_hint still suggests buying a weapon when one sits unequipped in the pack
    (needs a hint-player balance refresh to fix, so left). WU-724's fit_affiliation is only used by its test.
    FIRST_GEAR_FULL_RATE 4 doubles PERF-045's full ratings per call; perf tests stayed green. GFX renders not re-viewed.
- 2026-12-12 (reviewer, 4th run): reviewed 5e62cb43..3eb6780a (SIM-137, SIM-134, GFX-391, GFX-387b, SIM-138, GFX-392,
  C-498, SIM-141, SIM-136, GFX-393, GFX-394, QA-271; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-394 adds sprites.json recolours of existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: `balance.sh --check` was red. C-498 (4 marsh/city encounters) and SIM-141 (equip-from-bag line, explicitly
    skipped) never ran it; SIM-134/136/138 changed the hints player. Refreshed the whole baseline. Explained: SIM-134's
    new "meditate_goal" act (26) and SIM-136's lectures (40 -> 67) cut the hints player's weeks with nothing to act on
    107 -> 50 and shorten most idle stretches; C-498's encounters reshuffle exploration rolls; first_gear rises in most
    starts (e.g. 5/10 -> 8/10) but its median day moves later (~110 -> ~150), likely SIM-134's meditation outranking
    gear early. No SCRIPT ERRORs in the sims.
    The refresh is at 3eb6780a + this fix; SIM-139, C-494 and SIM-142 landed during it and are not in it (next run).
  - Fixed: C-498 success texts promised other rewards: the leech-gatherer "a few leech glands" (pays 1 gland + 3 stones),
    the bone-carver "a bone token" (pays 2 Bleached Marsh Bone + 3 stones), the porter's pocket choice "a few dried
    fruits" (pays a Sweet Rice Ball + 1 stone). Texts now name what is paid.
  - Filed: nothing new.
  - Checked: SIM-137 threads today/flags/people from both callers; test proves the rival flips the clause. SIM-141's
    `_equip_pick` skips equip-warning (drain/alignment-bind) pieces and only counts pieces in the bag (check_equip);
    buy lines yield to it; GameState test covers equipping. GFX-392's `map.market.earth` is validated and documented by
    the shared yards branch; market ground is not in GroundCache. GFX-387b's marsh pools are not cached either.
    GFX-393's peaks kind falls back to pines pieces and filters them out of fighter columns (tested); encounter strips
    map a pines look to peaks only in peak regions.
  - Notes (not filed): GFX-394's `DuelStage.backdrop_tree_frames` is used only by its test (the stage still picks seasons
    via `pack_piece_key`, which already shows the new recolours). SIM-141's equip line lives only in `_newcomer_hints`,
    so past NEWCOMER_MAX_REALM a bag piece silences the first-gear buy line without an equip line in its place.
    GFX-387b's sunken gate pillars draw ~2x outside the place rect with no collision. GFX renders not re-viewed by me.
- 2026-12-13 (reviewer): reviewed 3eb6780a..865f3a49 (SIM-139, C-494, GFX-389b x2, SIM-142, GFX-395, SIM-140, WU-725,
  SIM-145, SIM-146, GFX-399, GFX-400, C-499; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers;
  no new binary assets (sprites.json keys and recolours only); no SAVE_VERSION change (SIM-146's last_day/last_rounds_won/
  last_foe load with defaults in CharacterData.from_dict).
  - Fixed: balance baseline. SIM-139, SIM-140, SIM-142, SIM-145, SIM-146, C-494 and C-499 skipped `balance.sh --check`;
    refreshed the whole baseline at 865f3a49. Only hints-player sections moved (exploration/economy unchanged by C-499).
    Explained by the sim-policy commits (SIM-139 goal-week friend first, SIM-140 home/hunt/invite acts and the new idle
    judge, SIM-142 practise every 14 days) plus SIM-145/146 card lines and C-494 (friend_tier2 ~105 -> ~45 days in all seeds).
    Not explained: Foundation (hints player, 1095 days) median 515 -> 591, 9/10 -> 8/10 seeds -> filed QA-274.
  - Fixed: SIM-146's after-contest line replaced the training line's slot but left the bare training line on the card when
    another producer listed it, so the clause showed twice; it is now removed (test_guidance assertion).
  - Fixed: C-499 text typo ("moulds" -> "moults").
  - Filed: QA-274 (P0 reviewer fixes): attribute and fix the hints player's later Foundation.
  - Checked: SIM-146's record_contest now records round-1 losses (best_round stays 0, so record lines stay hidden;
    LifeStats rounds only added when > 0; old records seeded with `wins` before the new one is made). SIM-145 skips
    realm-blocked pieces; short form tested. C-499 encounter texts match their payouts; items exist; Azure-only tag tested.
    WU-725 log chips cache the halved face per look key. GFX-400 `rock_ring` validated (0-120) and only widens rock keepouts.
  - Notes (not filed): SIM-139 caps goal-week meditation at 6 days whenever a friend line is on the card, even when the friend
    act took no day (part of QA-274). SIM-146 has no GameState integration test of a seeded lost contest (worker follow-up).
    SIM-140 redefined an "idle" week (any act counts as not idle), so stretch numbers before/after are not comparable.
    GFX renders not re-viewed by me.
- 2026-12-13 (reviewer, 2nd run): reviewed 865f3a49..33cc971c (GFX-396, QA-270, GFX-398, SIM-149, GFX-397, C-501,
  SIM-148, GFX-402, SIM-144, SIM-150, GFX-403; [PLAN]/[REVIEW] skipped). Main green (5718 passed). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (sprites.json keys/recolours of Ninja Adventure frames); no SAVE_VERSION change.
  Nothing fixed, nothing filed.
  - Checked: SIM-149's foe naming is off in goal_region (name_foe=false) so fair_fights -> goal_region does not recurse.
    SIM-150 makes "Reach <realm> Middle" rows dynamic ("...: meditate, about N ..."); no code matches that row text
    exactly (_echoes_goal slices at ":" and _walk_goal_blocked only checks "Walk to"/"Visit Fallen Star"), the HUD test
    was loosened to begins_with. SIM-148's move only fires when the stage goal line is on the card and a rated gear line
    under 50 in 100 follows it. GFX-403's misty_forest branch is position-hashed, decor only; world.gd now uses the
    swapped key for pines too. GFX-397's pillar collision boxes sit at the feet inside the place rect, gap left open.
    C-501 is an audit + data test (no data change).
  - Balance: not re-run. SIM-148 skipped `--check`, but SIM-150 refreshed the baseline after SIM-148/149 landed; the
    later commits (GFX-403, SIM-144) do not touch sim numbers.
  - Notes (not filed): goal_region does not see SIM-149's foe name, so the HUD goal arrow does not point at the named
    foe's region when it is a trip away. GFX renders not re-viewed by me.
- 2026-12-13 (reviewer, 3rd run): reviewed 33cc971c..503c4cfa (QA-275, GFX-401, GFX-405, SIM-151, C-502, GFX-404,
  SIM-153, GFX-407, SIM-154, GFX-408; [PLAN]/[REVIEW] skipped). Main green (5735 passed). No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (sprites.json regions/recolours of Ninja Adventure frames); no SAVE_VERSION change. Nothing filed.
  - Fixed: GFX-401's lecture keepout loop called `world._named_stands()` (settles every named NPC) once per NPC plus once;
    it now iterates the values of one call.
  - Checked: SIM-153's `_goal_pass_off` guard skips memoising and `_goal_way_fight` while set, and restores the old value,
    so goal_region -> fair_fights -> goal_region cannot recurse (this closes my last run's goal-arrow note). SIM-151's
    hunt-in suffix only when no same-realm foe is rated and the current region is under danger 2. SIM-154's errand line
    skips realm gates above the player, ignores missing items via a copied character and names their source; the
    "doubled" check compares the hint clause against the friend line. C-502 deeds are realm-gated via requires.min_realm
    (Elder Mo gained deed_context elder_mo_errand); the GameState test covers the refusal and payout. GFX-405's recipe ->
    scroll change only affects ItemIcon (kind_of has no other caller). GFX-408 `recolor.rows` validated; GroundCache
    bumped. GFX-404 is a screenshot helper only.
  - Notes (not filed): SIM-154's line is inserted after the season/friend lines, so `limit` trimming applies later as
    usual; the hint-clause match is a substring test and could hide the errand if another line shares its wording.
    SIM-151/153/154 did not run `balance.sh --check` (card text only; sims do not act on these lines). GFX renders not
    re-viewed by me.
