# SECT-067: The rank-2 examiner, tuned

Role: systems (data tuning + test fixtures + balance). Reference: Tale of Immortal's sect promotion duels (mechanics only).
Owner-facing target (DESIGN.md "Planner defaults 2026-12-10"): when a disciple first meets both rank-2 gates (contribution
and realm), the examiner is rated about **25-60 in 100**, and **45+ after three lost tries** (trial lessons).

## What is on main
- SECT-066 (0dc147de) added `trial_power_mult` per rank (validated 0.5-1.0 in `GameData._validate`, game_data.gd ~455),
  applied in `Sects.trial_foe` (sects.gd ~425) before the lesson ease, used by every odds display and the fight.
- docs/specs/SECT-066-result.md: at 1.0 the examiner rates 0 in 100 at the gate in every sect; at 0.5 on all three
  rank-2 trials, 5 of the 6 seeds that reach rank 1 reach rank 2 (d774-1226), but azure seed 2 is still 8% at the gate.
- The data is still at 1.0. With 0.5, six `test_guidance.gd` tests fail because their fixtures assume a hopeless
  examiner (hopeless-trial lines, the core pill clause).

## Steps
1. **Fixtures first.** Run the unit tests with 0.5 set on the three rank-2 ranks (azure "Core Disciple", blood "Blood
   Son", pavilion "Senior Steward" in data/sects.json) and list the failing tests. For each: if the test is about a
   *hopeless* trial, make its fixture hopeless on purpose (a weaker character: lower realm stage / no technique xp, or
   set `trial_power_mult` back to 1.0 on the fixture's own copy of the rank dict) instead of relying on the shipped
   data. Never weaken an assertion; the assert stays, the fixture changes.
2. **Tune per sect.** For each sect pick the mult that puts the rated odds at the BOTH-gates month into 25-60 for the
   seeds that reach it (`sect_year.gd -- 3 1825 --ladder-report`, the "BOTH gates (realm, odds)" column).
   - If 0.5 is not enough for a sect (azure seed 2: 8%), first check *why* with one seed: compare the examiner's stats
     (`enemies.json` entry for the trial id) with a Foundation Early hints player's (realm stage, techniques). If the
     examiner is a Foundation Mid/Late foe, lowering its `stage` (or its own `power_mult`) in enemies.json is allowed
     **only if** `grep -rn "<enemy_id>" data/` shows the trial is its only use.
   - Otherwise widen the validator floor to 0.3 (update the `_doc` in sects.json, the message in game_data.gd and
     `test_trial_power_mult_validation`'s bad values).
   - Check that three lost tries (trial lessons, SECT-046) lift the odds to 45+: add the "odds after 3 losses" column
     to the ladder report if it is not there (one line in tests/sim/sect_year.gd).
3. **Balance.** Run `tools/balance.sh --check`, refresh the "sect year" section (and any other section the change
   explains), and paste in the commit, per sect and seed: rank-2 day before/after and gate odds before/after.
   Put the table in docs/specs/SECT-066-result.md under "## SECT-067 tuned".

## Tests
- test_sects.gd: for each sect, a seeded Foundation Early (stage 0) character with the sect's rank-1 techniques
  (build it like the existing trial tests do) rates the rank-2 examiner between 25 and 60 with `Sects.trial_foe` and the
  combat rating used by the card (grep `trial_odds` / `rate_fight` in sects.gd/guidance.gd for the helper the card uses).
  If no single fixture lands in the band for every sect, assert `> 10` and `< 75` and say why in the commit.
- The six reworked guidance tests still assert the hopeless lines.

## Acceptance
- tools/test.sh prints ALL CHECKS PASSED; `tools/balance.sh --check` is green after the refresh.
- At least 5 of the 6 rank-1 seeds reach rank 2 within 5 years; gate odds in 25-60 for most seeds (list the misses).
- Seeds that never reach rank 1 (azure 1, blood 3, pavilion 3) are out of scope (SIM-110).
