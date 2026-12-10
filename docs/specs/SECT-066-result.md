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
