# SEASON-027: Season tasks a newcomer actually finishes

Role: systems. Reference: Stardew Valley's community-centre bundles (mechanics only: a short seasonal list that a normal
first year finishes most of, so the village visibly changes). Planner 2026-12-01 00:10.

## Why
The SIM-047 table at the top of docs/specs/SIM-037-result.md says **every year-1 season task is 0/6 seeds done**, including
"Drive off a Wild Boar" (the card rates that fight Easy, 99 in 100) and "Land one Peach-Blossom Bream" at the Qingshi jetty.
Only the spring petals ever move (1 of 3). SIM-057's test player now works the season line and still finishes none. Either the
game does not count the progress, or the sim's player never does the right action, or the data makes the task unreachable
for a newcomer. The shrine restoration, the season payout and the season card all hang on these tasks, so in practice a
first-year player never sees any of it. This is the biggest "built but never reached" gap in the first year.

## Steps
1. **Does the game count?** Add `tests/unit/test_season_task_progress.gd` (TestCase, `seeded_rng()`), one GameState-level
   test per year-1 task kind, each starting a fresh session in Qingshi on a day inside the task's season:
   - catch: give the season a guaranteed catch (call the same `GameState.fish(...)` the jetty uses with a one-entry table of
     the target fish, or loop `fish` until caught with a fixed seed) and assert `SeasonTasks` progress for `spring_bream`
     (and `winter_perch`) goes 0 -> 1 and the task reads done.
   - hunt: win one fight against `wild_boar` through the path a player uses (VillageHunt quarry / explore site fight via
     GameState) and assert `spring_stag` progresses. Note C-437 (landing now) changes spring_stag/autumn_fox/winter_wolf to
     target `den_wolf`: test whatever target the data names, read from data/season_tasks.json, not a hard-coded id.
   - gather: gather the target with `GameState.gather(...)` and assert progress counts every unit (not just 1 per day).
   - contest: enter the contest event (`summer_boats`, `winter_lanterns`) and assert one entry counts.
   - sell_wanted: sell 2 wanted units at a market with the wanted bonus and assert progress 2.
   Any test that fails is a game bug: fix it in `src/core/systems/season_tasks.gd` (or wherever progress is recorded: grep
   `season_task` in src/autoload/game_state.gd) and keep the test.
2. **Does the sim act?** Print the per-task "why" in `--firsts` (SIM-057 Follow-up): after the year, one line per year-1 task:
   `task id, kind, best progress, last _season_why reason, trips, days spent` (tests/sim/first_hour.gd `_season_why` already
   records reasons; dump them). Re-run `tests/sim/first_hour.gd -- 6 12 --season-tasks --season-report` (and `--firsts 6 12`)
   and read the reasons. Fix sim bugs in tests/sim (e.g. `_season_hunt` refusing a 99% boar, `_season_gather` taking only
   one lucky day, the test player leaving before the task is done).
3. **Is it reachable?** For a task still under 3/6 seeds after steps 1-2 whose reason is game-side ("out of season",
   "no place in reach", a fish whose catch weight makes one catch take > 10 fishing days, a contest the player never
   qualifies for), make the smallest data fix in data/season_tasks.json, data/regions.json or data/world_events.json and
   say which in the commit. Target: **each year-1 season set finished (all 3) in at least 3 of 6 seeds**, and every
   year-1 task done in at least 4 of 6.
4. Re-run and replace the SIM-047 table at the top of docs/specs/SIM-037-result.md with the new numbers (keep the header;
   say "SEASON-027" in a one-line note under it). Append a short "SEASON-027" section at the end with what was wrong.
5. Data/formula changes: run `tools/balance.sh --check` and refresh only the season/economy lines your change explains.

## Edge cases
- A task completed in one region must not count twice if the player catches the same fish in a second region the same day.
- Do not let a gather task count items bought from a shop (only gathered/foraged/caught units).
- Year 2+ sets (`spring_carp`, ...) must keep working; the test for one year-2 task is enough.
- Save compatibility: no new persistent state expected; if progress storage changes, add defaults in from_dict.

## Acceptance
- New unit tests pass and would fail on the old bug (if any).
- SIM-047 table refreshed: every year-1 task done in >= 4/6 seeds, every year-1 set in >= 3/6.
- `tools/test.sh` prints ALL CHECKS PASSED.
- Commit `[SEASON-027] Season tasks a newcomer finishes`, with Follow-ups for anything still short.
