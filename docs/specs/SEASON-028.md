# SEASON-028: The winter set, finishable

Role: systems. Reference: Stardew Valley's community-centre bundles (mechanics only: a winter list that a normal first year
can finish, with the village telling you when to be home). Planner 2026-12-01 06:10.

## Why
SEASON-027 proved the game counts every season-task kind; the sim was at fault. After its sim fixes the year-1 sets are
spring 5/6, summer 5/6, autumn 1/6, **winter 0/6**. Its Follow-ups name the winter causes:
- `winter_perch` ("Land an Ice Perch", catch, Qingshi jetty): the sim logs "no place in reach" in 2 seeds, both players
  living in a sect region (or meeting an iced pond).
- `winter_lanterns` (contest, Lantern Festival, month 10): missed in 4/6 seeds because the sim only samples the card 4x a
  month and nothing brings the player home before the festival day.
- The winter hunt (`winter_wolf`) is C-437's (content) retarget; not this task.
A real player in a sect region has the same problem: `Guidance.season_task_hint` (src/core/systems/guidance.gd ~2841) returns
"" outside Qingshi, and `season_task_away_hint` (~2914) only speaks when the *current* region serves the task. So a sect
disciple is never told that the winter perch or the lanterns wait in Qingshi.

## Steps
1. **Reproduce in a unit test** (tests/unit/test_season_winter.gd, TestCase, `seeded_rng()`): a player in Qingshi on day 1
   of winter year 1; assert `SeasonTasks.where(winter_perch, ...)` names a Qingshi place (the jetty serves `ice_perch` in
   winter: check data/regions.json catch tables; if no place lists `ice_perch` with `seasons` containing winter, that is the
   bug: fix the data in this task, it is one line). Then move the player to their sect's home region (join azure_cloud_sect
   via GameState and travel) and assert the card (`Guidance.visible_next_steps` with hint_count 3) carries a line naming the
   perch and Qingshi. Today it carries none: that is the game fix below.
2. **Game fix: the away line for Qingshi's season tasks.** Extend `season_task_away_hint` (keep its name and the existing
   "served here" branch first): when no place in this region serves an open catch/gather task, but Qingshi does, return
   `"Season task for Qingshi: <text> at the <place> (<days> days' travel) (n/m)<tail>"` only when the trip fits:
   travel days there (use the same road-days helper the home call uses, grep `home_call` / GUIDE-318) + 2 <= days left in
   the season. Rank it like the existing away line (do not move it above injury/lifespan/artifact-lives lines; GUIDE-320's
   ping-pong rule still applies: never on the same day as the home-call line, so the card shows one reason to go home, and
   merge if needed: if the home-call line is already showing, append " (and the <item>)" instead of a second line).
3. **Game fix: the festival ahead.** The contest kind (`_season_other_hint`) names the festival only inside Qingshi. Add the
   same away form for an open `contest` task whose festival starts within travel days + 7: `"Season task for Qingshi: Join the
   Lantern Festival contest, month 10 day 1 (<days> days' travel)"`. If the coming-up line (GUIDE-322/SECT-061) already
   names that festival for this player, do not add a second line: append the task tag to it instead.
4. **Sim:** in tests/sim/first_hour.gd let the test player act on the new "Season task for Qingshi" lines when they rank 1-2
   (travel home via `_go_to`, then the existing `_season_*` handlers), and sample the card on the festival's eve (day before a
   contest task's festival) in addition to the 4 weekly samples, so the lanterns are not missed by sampling alone.
5. Run `tests/sim/first_hour.gd -- 6 12 --season-tasks --season-report` and append a dated "SEASON-028" row block to the
   SIM-047 year-1 table in docs/specs/SIM-037-result.md (keep older rows).

## Tests (all must fail on main before the fix, except data checks)
- the away line names the perch and the travel days from a sect region in winter; absent when the trip does not fit
  (5 days left, 8 days' travel); absent once the perch is caught; absent in Qingshi (the local line shows instead).
- the festival away line shows 10 days before the Lantern Festival from a region 6 days away, not 30 days before, and not
  when the contest task is done.
- one reason to go home: with the home-call line due, the card has one line mentioning Qingshi, not two.

## Acceptance
- `tools/test.sh` prints ALL CHECKS PASSED.
- winter_perch done in >= 4/6 seeds and winter_lanterns in >= 3/6 in the refreshed table, or the section explains each miss
  with a Follow-up.
- Hint wording/ranking only: no `tools/balance.sh --check` needed unless a data line changes catch odds.
- After rebase: `git diff origin/main --stat` lists only guidance.gd, the new test, first_hour.gd, SIM-037-result.md
  (and regions.json if step 1 found a data bug).
