# SIM-101 result: missions after the first promotion

Measured with `sect_year.gd -- 3 1825 --month-report [--month-lines]` (new flags: one line per month with rank, board size, the
card's duty / rank-goal line index, missions taken, away flag, contribution earned per source; sources are approximate, booked on the
first message after a gain).

## Cause
At rank 1 the board offers ~15 missions (Foundation ones pay 210-330 contribution, e.g. replenish_array_stones 260/6d,
subdue_stone_ape 330/8d). The hints player took only the duty line's cheapest cover (a 30-contribution chore-mission) once a month, and
in many months (seed 1 months 49-60) nothing at all:
- The duty line only shows in the last 7 days of a month (`DUTY_REMINDER_DAYS`), by design.
- `Goal: Rank 2 (...): 590/3000 contribution, ~16 days of missions` was hint #2 in the list: below the lecture/technique/defence lines,
  so the card's two-hint cut hid it for the whole run (card `goal` column -1 in every month).
- The sim only acted on a mission line at rank 0 (`_promotion_mission_line`), so even a visible goal would not have been acted on.

## Fix
1. Guidance: a rank 1+ disciple short of the next rank's contribution gets `sect_rank_goal_hint` second on the list (after the leading line; a friend line in the first three keeps its slot, GUIDE-349), once. Test: `test_rank_goal_leads_hints_for_a_rank_one_disciple`.
2. Sim policy (`first_hour.gd _promotion_mission_line`): from rank 1 the player does the best ready mission only while the card shows
   the "Goal: Rank n" line, as a player reading it would.

## Before / after (azure_cloud_sect, 1825 days, seeds 1-3)
| | missions done | contribution | duty met/short |
|-|-|-|-|
| before | 20 / 19 / 21 | 1020 / 885 / 990 | 43/13, 49/12, 38/23 |
| after | 54 / 43 / 48 | 3395 / 3045 / 3575 | 53/3, 57/4, 45/16 |

Other sects, 1825 days (first version of the fix; azure rows above are final): blood_lotus 45 / 28 / 7 missions, 2930 / 1400 / 345 contribution (seed 3 never reaches rank 1, no change);
myriad_treasure_pavilion 27 / 52 / 44 missions, 1580 / 3655 / 2370 contribution.

## Contribution per year at rank 1 (diligent, best mission mix)
Rank-1 mission contribution over the rank-1 months of the 5-year runs: about 700-1000 per year (azure 2190-3100 over ~3 years;
pavilion seed 2 3245 over ~3.4 years; blood seed 1 2520 over ~3.5 years). Rank 2 needs 3000 (azure) / 3500 (pavilion), so a diligent
rank-1 disciple reaches it in roughly 3.5-4 years, a 2-year-old rank 1 never. For C-476: if rank 2 should land about 2 years after
rank 1, lower rank 2's contribution to about 1800-2000, or raise the rank-1 mission payouts ~1.7x.

Follow-ups: months with `duty short` still happen for seeds that travel (azure seed 3: 15 short, pavilion 10-15); the sim's chore
walk-home is the next suspect. The refreshed "sect year" section of docs/balance_baseline.txt carries the 730-day numbers.
