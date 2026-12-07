# SIM-097 result: the second sect rank (measurement, no code change)

Command: `tools/godot.sh --headless --path . -s res://tests/sim/sect_year.gd -- 3 1825 --ladder-report` (5 years, seeds 1-3, ~2.5 min).
Days are after the run start; "joined" is the join day.

## Result: no seed reaches rank 2 in 5 years in any sect

| sect | rank 1 day (seeds 1/2/3, after run start) | rank 2 | contribution at day 1825 (needs) | Foundation (goal row "realm", day after joining) |
|---|---|---|---|---|
| Azure Cloud | 623 / 753 / 393 after joining | never x3 | 1020 / 885 / 990 (3000) | 634 / 772 / 558 |
| Blood Lotus | 489 / 489 / never | never x3 | 1385 / 1060 / 345 (2500) | 818 / 555 / - |
| Myriad Pavilion | 572 / 572 / 488 | never x3 | 910 / 860 / 945 (3500) | never / 1473 / never |

Rank 2 needs (data/sects.json): contribution (3000 / 2500 / 3500), `min_realm` Foundation Establishment (the Pavilion also `min_stage` 1),
a trial fight, and `monthly_duty` 80 once held. It is not an inner-contest rank (`by_contest` is only on rank 1; `contests entered ... inner 0`).

## What each seed lacked on day 1825
- Contribution is the binding gap in every seed: ~900-1400 earned against 2500-3500, i.e. only about 30-40% of the need. The player did 7-28 missions
  in 5 years (3 lectures) and was duty-short in 12-23 months (the hints player meets duty only ~70% of months at rank 1).
- Realm is met in 5 of 9 runs (Azure 3/3, Blood Lotus 2/3) but never for the Pavilion seeds 1 and 3 (and seed 2 only at day 1473).
- Rank 1 itself comes late (day 393-753 after joining), because only the yearly contest promotes (SECT-050); contribution for rank 1 was ready on day 28-106.
- Top hints at the end are mostly "Treat your injuries" (Meridian Rupture, x0.3 cultivation) or a duty mission: the injured player at day 1825 is still cultivating at x0.25-0.3.

## Follow-ups (proposed knobs, no data changed here)
- Rank 2 contribution: ~900-1400 in 5 years means 2500-3500 is unreachable by missions alone at the sim's pace (~4 missions a year).
  Knob: lower `ranks[2].contribution` to ~1500 (Azure/Blood) and ~1800 (Pavilion), or raise rank-1/2 mission `contribution` rewards ~2x. Needs a design decision (owner question).
- Pavilion realm: seeds 1 and 3 never reach Foundation in 5 years; check with SIM-095 (Foundation first-attempt days) before touching the pavilion `min_stage`.
- The hints player does not attempt more missions after rank 1 (7-28 in 5 years): worth a SIM task to see whether the card shows a mission each week at rank 1.
