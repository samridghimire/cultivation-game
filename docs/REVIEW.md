# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 85e3c28e

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
- 2026-12-14 (reviewer, 2nd run): reviewed 2f2a5995..c9030a07 (SIM-162, GFX-418, WU-726, GFX-419, SIM-152, C-506,
  GFX-420, QA-274, SIM-168 x2, GFX-421; [PLAN]/[REVIEW] skipped). Main green (5770 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-420/421 point sprite keys at existing Ninja Adventure sheets/tilesets); no SAVE_VERSION
  change.
  - Checked: SIM-152's `_rated_foe_region_hint` runs uncached `fair_fights` per region under `_goal_pass_off` (6 regions,
    acceptable) and restores the guard. SIM-168's explore-here line only fires when SIM-152 names no region; the new body-art
    and mission goal forms keep the sim's `begins_with("Goal: Learn a body art")` / `contains` matches working. QA-274's
    7-day goal week is sim-only. C-506's Lin errand pays Azure contribution via `contribution_sect` (SIM-161), so it no
    longer leaks into a non-Azure sect; both errands once-only, flag-blocked, tested in test_game_session.gd.
    GFX-420 test guards distinct sheet+recolour per named NPC.
  - Balance: SIM-152 and C-506 skipped `balance.sh --check`; SIM-168 ran it after both and refreshed only the time
    breakdown (c9030a07), so the baseline is current. Not re-run by me.
  - Notes (not filed): SIM-152's test returns early (vacuous pass) if Azure Peak ever rates a Core foe. GFX renders not
    re-viewed by me.
  - Fixed/filed: nothing.
- 2026-12-14 (reviewer, 3rd run): reviewed c9030a07..85e3c28e (SIM-163, GFX-422, SIM-166, C-507, GFX-425, SIM-165,
  GFX-406, SIM-169, GFX-426, GFX-427; [PLAN]/[REVIEW] skipped). Main green (5787 passed). No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (sprites.json regions/recolours of Ninja Adventure frames); no SAVE_VERSION change.
  - Checked: SIM-169's new branches (favor-gated teacher, nearest-region teacher/manual) are unreachable with today's data
    (every region has a free teacher or a seller), covered by data-copy tests; `local_first_teacher` now reads per-NPC favor.
    GFX-406's `rock_bias` is validated, opt-in (Azure Peak only), draws extra rng only when set; GroundCache bumped.
    GFX-426's `thin_overlapping` runs in every region, not only Azure Peak: unfiltered it drops ~40-50% of scattered trees,
    but after world.gd's own filters the Qingshi and Misty Forest shots (Spring, day 1) are near-identical before/after
    (I rendered both), so no regression. `terrace_earth` changed for every region's terraces (lighter beds), as specced.
    SIM-163/SIM-166 are sim-only; SIM-166's 0.5-odds bounty branch never fires today (its line never reaches the card).
    C-507/SIM-165 are tests only.
  - Balance: not re-run. SIM-169's live text only changes when favor opens a teacher earlier; GFX commits do not touch sims.
  - Notes (not filed): if SIM-169's nearest-region branch ever fires, the hints sim cannot act on it: "ask Elder Mo (free)
    in Qingshi Village (Nd)" hits first_hour.gd's "ask " handler, which looks for Elder Mo in the current region, and the
    old bare-goal walk-home branch no longer matches; a "buy X at the Y in <region>" form would try to buy here.
  - Fixed/filed: nothing.
