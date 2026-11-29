# GUIDE-313: The season task on your way

Reference: Stardew Valley's community bundles (the seasonal checklist you finish while doing your usual rounds). Mechanics only.

## Why
SIM-049 gap 2: season tasks are 0/27 done in 24 months; best is `spring_petals` 1 of 3. `Guidance.season_task_hint`
(src/core/systems/guidance.gd ~2750) picks the *first* open catch/gather task of the season and the line sits 4th
(guidance.gd ~1366, after the goal, friend and order lines), so the SIM-048 test player, who only acts on the top lines of the
visible card, never takes the trip. A real player sees a task that always costs a detour.

## Changes
1. **Pick the nearest task, not the first.** In `season_task_hint` (and GUIDE-308's away-from-Qingshi variant, ~2786), among the
   open catch/gather tasks choose the one whose place is (a) in `region_id` today, else (b) the fewest road days from `region_id`
   (use the same road-days helper the outing code uses, grep `road_days` in src/core/systems/sects.gd or folk.gd), ties by the
   current order. Keep the GUIDE-300 hunt fallback as is.
2. **Rank the first one up.** While the player has done no season task this year (count from `SeasonTasks`, grep it), put the
   season line right after the friends block (rank 2-3) instead of 4th; after the first task is done it returns to its old place.
   Respect GUIDE-310's "firsts over repeats" rotation (grep `GUIDE-310` in guidance.gd): a first season task is a first.
3. **Say the progress of the set.** When a task is done, the next season line ends with `(set 1/3)` style progress if the season
   has a set reward (check data/season_tasks.json or wherever `SeasonTasks` reads its sets); skip if there is no set concept.
4. The sim already follows Next steps lines; check its handler for "Season task" lines goes to the place and does the catch/gather
   (grep `Season task` in tests/sim/). If it does not, make it.

## Tests (tests/unit/test_season_tasks*.gd or test_guidance*.gd, grep `season_task_hint`)
- Two open tasks, one in the current region and one two regions away: the hint names the local one, even if it is listed second.
- No local task: the hint names the one fewest road days away.
- No season task done this year: the season line ranks above the 4th slot; after one is done it sits 4th again.
- The hunt fallback still shows when no catch/gather task is open.

## Acceptance
- `tests/sim/simulate_first_hour.gd -- --firsts 6 12` shows "any season task" done in at least 4 of 6 seeds; paste the row and
  the season task count (x/27) for `--firsts 6 24` in the commit message.
- `tools/test.sh` ALL CHECKS PASSED. Ranking and wording only: no `tools/balance.sh --check`.
