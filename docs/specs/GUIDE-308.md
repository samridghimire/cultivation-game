# GUIDE-308: Season tasks where you live

Role: systems. Reference: Stardew Valley's community bundles (the bundle list follows you; you fill it wherever the item
turns up), mechanics only.

## Why
SIM-047 (docs/specs/SIM-037-result.md "SIM-047") found summer-winter season sets get **0 progress in every seed**: the
hints player joins a sect around day 28-35 and lives at the hall, and `Guidance.season_task_hint`
(src/core/systems/guidance.gd ~2672) returns "" outside Qingshi (`if region_id != SeasonTasks.REGION`). But
`SeasonTasks.note(c, data, kind, target, n, day)` takes no region, so a summer bass caught at the sect's pond already
counts. The player just never hears about it.

## Change
1. `Guidance.season_task_hint(c, data, region_id, today)`: outside Qingshi, for open `catch` / `gather` tasks only, use
   `SeasonBoard.task_spots(data, region_id, tasks, progress, season, today)` (src/ui/season_board.gd ~74 is pure and
   static; if a core file must not reference src/ui, move `task_spots` into `SeasonTasks` as
   `static func spots_in(data, region_id, tasks, progress, season, day) -> Array[Dictionary]` and have SeasonBoard call it).
   When a spot exists **in the current region**, return
   `"Season task for Qingshi: <task text> at <place> (n/count)<tail>"`, e.g.
   "Season task for Qingshi: Catch a summer bass at the Cloud Pond (0/1), 9 days left in summer".
   Same `tail` rule as today (days left only when <= 21). Hunts, contests and sell_wanted stay Qingshi-only (unchanged).
2. Rank: the away line goes in the friends/home block GUIDE-307 built (guidance.gd ~1176-1195), right after the
   "Home to Qingshi (...)" line, so it is in the first 2 when no urgent line shows. When `home_call_hint` already names
   the same task, skip the away line (no two lines for one task).
3. `short_hint` (guidance.gd ~603): make sure the new prefix shortens sensibly on the HUD ("Season (Qingshi): bass at
   Cloud Pond 0/1"). Check `_short_hint_base` for the existing "Season task: " rule and extend it.
4. Hints sim (tests/sim/first_hour.gd ~2376): the 1-day-errand extras already accept lines starting "Season task: ";
   accept "Season task for Qingshi: " too, and make the sim fish/gather at the named place (reuse the code that acts on
   the Qingshi line).

## Tests (tests/unit/test_guidance*.gd; pick the season-task one)
- A disciple at a region with a fishing place whose table holds the season's catch target gets the away line with that
  place's name; at a region with no such place, "".
- In Qingshi the old wording is unchanged.
- A finished catch task gives no away line.
- With both the home call naming the task and the away line possible, only one of them is in `Guidance.hints(...)`.

## Acceptance
- `tests/sim/simulate_first_hour.gd -- --firsts 6 12`: paste the per-season task table (SIM-047 prints it) before/after
  as section "GUIDE-308" in docs/specs/SIM-037-result.md. Target: summer and autumn catch/gather tasks progress in
  >= 4/6 seeds. (Full sets also need C-437's hunt fixes; don't chase them here.)
- Hint/sim only: `tools/balance.sh --check` not needed.
