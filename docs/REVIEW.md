# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 2f2a5995

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
- 2026-12-13 (reviewer, 4th run): reviewed 503c4cfa..75bb0e91 (GFX-409, C-503, SIM-155, GFX-411, GFX-410, SIM-158,
  SIM-157, C-500, GFX-413, GFX-412; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers (SIM-157
  added an open design question to DESIGN.md, as allowed); no new binary assets (recolours of Ninja Adventure frames); no
  SAVE_VERSION change. Nothing filed.
  - Fixed: GFX-412's sheet_recolor reached only the walking sheets; the dialogue portrait (`Sprites.faceset_for_key`) still
    loaded the raw Faceset.png, and the Villager and Hunter facesets carry the same ef914f skin / d14b34 hair, so a villager
    walked with a human face and spoke with the orange one. The faceset now goes through `_sheet_baked` (cached per path);
    test `test_gfx412_faceset_shares_sheet_recolor`.
  - Checked: GFX-409 pool_pick filters masked sheets only outside `sect_` pools, falls back to Qingshi's mortal looks;
    validated. GFX-412 `sheet_id` keeps sheets apart via resource_name for the baked copies (only tests read it); a sprite
    with its own recolor skips the folder bake. SIM-158 drops the errand line only on the exact `_errand_clause`.
    C-503 deeds: Cang's caiman errand has no favor/hint, so `realm_errand_hint` never names it (worker follow-up, C-505
    filed by the planner); C-500 encounters are Autumn-only, flag-blocked, mortal..qi_refining. GFX-411 bumped GroundCache.
  - Notes (not filed): C-503's +15 contribution on Bai's elk errand goes to whatever sect the player belongs to, so a
    Blood Lotus member earns Blood Lotus contribution for an Azure disciple's chore (Effects only skips rogues). SIM-157 /
    SIM-155 / GFX-410 are tests/docs only. GFX renders not re-viewed by me.
- 2026-12-14 (reviewer): reviewed 75bb0e91..2f2a5995 (SIM-159, SIM-156, SIM-147, GFX-414, GFX-415, SIM-160, GFX-416,
  C-505, GFX-417, SIM-161, C-504; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (C-505's sprite keys use the existing NinjaRed sheet); no SAVE_VERSION change.
  - Fixed: SIM-159/SIM-160's months-of-work clause passed `c.age_days` (16+ years of days) as the world day to
    `Earnings.earning_options`/`bounty_cooldown_rate`, which key season, omen, deed cooldowns and bounty cooldowns on
    `GameClock.total_days`: a hunt on cooldown still counted toward "plus the bounty board", and seasonal rows used the
    wrong season. `pill_saving_goal` now takes `today` (goals() passes its own) and drops the clause when it is unknown.
    Test pins the day and checks a cooled-down hunt.
  - Fixed: SIM-156's treasury line offered to claim gear already in the bag (the equip line owns that case). Tested.
  - Fixed: SIM-161 left a stray `\"` in deeds.json `_doc`.
  - Checked: SIM-160's bounty rows reuse Combat's cached ratings (no perf hit), are kept out of the clinic, short-on-stones
    and far rows. SIM-161's `contribution_for` is used by both Effects.apply and Earnings; validated + doc'd. C-505 moves
    C-503's caiman errand to Warden Qiu with favor; C-504's summer encounter texts match their item payouts.
    GFX-417 drops Scenery's winter white-crown pick (keepouts now unused there). GFX renders not re-viewed by me.
  - Fixed: balance baseline. SIM-147 and SIM-160 (and C-504/C-505 content) skipped `balance.sh --check`; refreshed the
    whole baseline at fa502519. Explained: C-504's summer encounters and C-505's new NPC reshuffle rolls in the plain
    sims (QR9 1/10 -> 0/10 seeds in the first-hour sim, others within a few days); SIM-147 (unseal at once), SIM-156
    (treasury claim goal lines, now on the card) and SIM-160 move the hints players' weeks. No SCRIPT ERRORs.
    SIM-162 landed the same refresh meanwhile: both baselines are byte-identical, so the fix above moves no sim number.
  - Filed: nothing new.
