# QA-263 result: second rank and the cure, measured

Run: `tools/balance.sh --check`, then `sect_year.gd -- 3 1825 [--ladder-report --injury-report]` (seeds 1-3, 5 years).

## 1. Balance check
Exactly one hunk differed from the baseline: the `sect year` section, Myriad Treasure Pavilion rows only
(seed 1 now reaches rank 1 on day 212 after joining instead of 572, 38 missions / 2595 contribution instead of 15 / 1220;
seed 2 contribution 705 vs 1060). C-477 (a cure the sect treasury sells for contribution) explains this
(more contribution and earlier rank-1 contest). Refreshed with `tools/balance.sh --section "sect year"`.
Foundation year, first hour, economy and injury rows: no diff.

## 2. Rank 2 over 5 years (hints player, seeds 1/2/3)
Rank-1 day is days after joining; "r2 ready" is the first month-end the contribution/realm gate for rank 2 was met.

| sect | rank-1 day (s1/s2/s3) | rank-2 day | r2 ready (s1/s2/s3) | injuries (s1/s2/s3) | days injured at x0.5 or worse* | cure pills bought |
|---|---|---|---|---|---|---|
| azure_cloud_sect | never / 405 / 393 | never, all seeds | never / never / d896 (odds 0) | 6 / 8 / 5 | waited out 121+122+241 d (s1: 121, s2: 363, s3: 128) | not logged by the sim (injuries marked "treated" paid the clinic) |
| blood_lotus_sect | 489 / 489 / never | never, all seeds | d927 (s1, odds 0) / never / never | 2 / 4 / 4 | s3: 185 | not logged |
| myriad_treasure_pavilion | 212 / 572 / never | never, all seeds | d511 (s1, odds 0) / d1142 (s2, odds 0) / never | 0 / 3 / n/a | s2: 65+184 | not logged |

\* Sum of "waited" injuries' durations; the sim does not record the multiplier, so this counts injuries that were left to heal, not exactly x0.5-or-worse days.

**Finding:** no seed in any sect reaches rank 2 within 5 years (DESIGN.md target: 2-3 years after rank 1). Where rank 2 became
"ready" the inner-contest/trial odds were 0 in 100, so the gate holds it, not contribution. Rank 2 months held: 0 everywhere.
Off-target: all three sects; the trial odds at rank 2 (0 in 100 at ready) are the blocker, not the cure price.

## 3. Treasury screen
Not rendered (no window in this run). Data check: the Azure treasury `shop` in data/sects.json lists meridian_mending_pill
(a cure for damaged meridians) with a contribution price, so cure pills are sold for contribution.

## Follow-ups
- Planner: rank-2 inner trial odds are 0 at the time contribution is ready in every sect; decide whether rank-2 contest odds or the realm gate should change.
- Sim: sect_year `--injury-report` lacks cure pills bought and injury multiplier days; add if the table is needed again.
