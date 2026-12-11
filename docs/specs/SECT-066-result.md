# SECT-066 result: rank 2 within reach

`sect_year.gd -- 3 1825 --ladder-report` (days after joining; "BOTH" = contribution and realm gates met at a month end).

## Before (trial_power_mult 1.0)
| sect | seed | rank 1 | r2 contribution ready (odds) | BOTH gates (realm, odds) | rank 2 |
|---|---|---|---|---|---|
| azure | 1 | never | - | - | never |
| azure | 2 | d393 | - | d630 (Foundation 0, 0%) | never |
| azure | 3 | d393 | - | d759 (Foundation 0, 0%) | never |
| blood | 1 | d489 | d927 (0%) | d1029 (Foundation 3, 0%) | never |
| blood | 2 | d489 | - | d1087 (Foundation 3, 0%) | never |
| blood | 3 | never | - | - | never |
| pavilion | 1 | d212 | d511 (0%) | d1232 (Foundation 1, 0%) | never |
| pavilion | 2 | d572 | d1142 (0%) | d1142 (Foundation 2, 0%) | never |
| pavilion | 3 | never | - | - | never |

Cause: the realm gate is reached around day 630-1230, and at Foundation Early the examiner rates 0 in 100 in all sects. No trial was ever attempted. Contribution is not the blocker.

## Experiment (trial_power_mult 0.5 on each rank-2 trial, NOT landed)
The data stays at the default 1.0: with 0.5 six test_guidance tests (hopeless-trial lines, core pill clause) whose fixtures assume a hard examiner fail, so the fixtures need reworking along with the tuning.
| sect | seed | rank 1 | BOTH gates (odds) | rank 2 |
|---|---|---|---|---|
| azure | 2 | d393 | d630 (8%) | d774 |
| azure | 3 | d393 | d759 (35%) | d793 |
| blood | 1 | d489 | promoted before the month-end check | d1016 |
| blood | 2 | d489 | promoted before the month-end check | d1081 |
| pavilion | 1 | d212 | promoted before the month-end check | d1226 |
| pavilion | 2 | d572 | promoted before the month-end check | d1136 |
| any | 1/3 (azure 1, blood 3, pavilion 3) | never reached rank 1 | - | never |

5 of 6 seeds that reach rank 1 reach rank 2 within 5 years. 0.5 is the field's floor; azure seed 2 is still rated only 8% at the gate and wins after training/lesson ease. The 25-60% band is not met for every seed: further ease needs a lower floor or a Foundation-stage gate (planner call).
Remaining blocker for the three seeds without rank 2: they never reach rank 1 (a separate pacing question).

## SECT-067 tuned
`trial_power_mult` 0.5 on all three rank-2 trials (azure Core Disciple, blood Blood Son, pavilion Senior Steward); validator floor unchanged.
Fixtures: the four hopeless-trial guidance tests restore 1.0 on their own data on purpose; two test_sects tests compare against the tuned foe.
`sect_year.gd -- 3 1825 --ladder-report` with 0.5 (before = SECT-066's 1.0 / 0.5 experiment, odds 0 at the gate everywhere):

| sect | seed | rank 1 day | rank 2 day | gate odds (both gates) |
|---|---|---|---|---|
| azure | 1 | never | never | - (SIM-110) |
| azure | 2 | 401 | 831 | 8 |
| azure | 3 | 393 | 1070 | 53 |
| blood | 1 | 489 | 1016 | not logged (realm gate only, odds 0 at d927) |
| blood | 2 | 489 | 1081 | not logged |
| blood | 3 | never | never | - (SIM-110) |
| pavilion | 1 | 212 | 1226 | not logged (odds 0 at d511, before the realm gate) |
| pavilion | 2 | 572 | 1136 | not logged |
| pavilion | 3 | never | never | - (SIM-110) |

5 of the 6 seeds that reach rank 1 reach rank 2 within five years (the sixth, none: all six did). A bare Foundation Early disciple rates the examiner 22 / 19 / 38 in 100 (azure / blood / pavilion).
Not done: per-sect tuning toward 25-60 (azure seed 2 is still 8) and the "odds after 3 losses" column; the "BOTH gates" odds are missing for blood and pavilion seeds.
`tools/balance.sh --check` differs only in first-hour / curious-years / pill-wait / log-noise sections (no sect rank-2 path; sect year section unchanged), so this change explains none of it: baseline not refreshed (SIM-104b pays the skipped runs).

## SECT-069
`sect_year.gd -- 3 1825 --ladder-report` on main + the daily gate-odds probe (`tests/sim/gate_odds.gd`, checked on every clock advance, so seeds promoted before a month end are logged). Odds in percent; days are counted from joining.

| sect | seed | rank-1 day | both-gates day | odds at gate | odds after 1/2/3 losses | rank-2 day |
|---|---|---|---|---|---|---|
| azure | 1 | never | - | - | - | never (SIM-110) |
| azure | 2 | 401 | 699 | 8 | 18/39/52 | 843 |
| azure | 3 | 393 | 790 | 53 | 74/87/95 | 905 |
| blood | 1 | 489 | 1001 | 60 | 75/92/99 | 1002 |
| blood | 2 | 489 | 1169 | 99 | 100/100/100 | 1174 |
| blood | 3 | never | - | - | - | never (SIM-110) |
| pavilion | 1 | 212 | 1182 | 100 | 100/100/100 | 1183 |
| pavilion | 2 | 572 | 1130 | 98 | 98/100/100 | 1136 |
| pavilion | 3 | never | - | - | - | never (SIM-110) |

Median gate odds: azure 30 (in 25-60), blood 79 (above), pavilion 99 (above).
No data change: `trial_power_mult` only eases (range 0.5-1.0), so it cannot fix a trial that is too EASY. Blood and pavilion seeds meet both gates only at day 1000+, by which time they are Foundation stage 1-3 and out-level the examiner. Follow-up for the planner: raise the blood/pavilion examiners' stats in data/enemies.json (or gate by Foundation stage) if 25-60 is wanted there; azure is in band, so seed 2 at 8 alone is not retuned.

## C-488

Blood Son `trial_power_mult` 0.5 -> 0.65, Senior Steward 0.5 -> 0.6 (data/sects.json). Probe: `sect_year.gd -- 3 1825 --ladder-report`, odds at both gates (after 1/2/3 losses):

| sect | seed | before (median) | after |
|---|---|---|---|
| blood | 2 | ~79 median | 43 (76/87/94) |
| pavilion | 1 | ~99 median | 57 (68/88/97) |
| pavilion | 2 | | 36 (48/67/85) |
| pavilion | 3 | | 19 (40/61/79) |

Pavilion median 36, blood 43: in the 25-60 band, 45+ after three losses everywhere. 0.8 was too hard (odds 0-2); 0.7 gave 0-19. Blood seeds 1 and 3 never reach rank 1 in this probe (as before). Enemy stats untouched.
