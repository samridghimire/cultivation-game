# SECT-057: The day out goes somewhere you can walk to

Role: systems. Reference: Tale of Immortal's companion outings (a fellow disciple comes along on a short trip; the trip
costs the real travel time). Mechanics only.

## Why
Reviewer 2026-11-28 (REVIEW.md, notes on 60682df..767bdf9):
1. FOLK-061's `GameState.explore_with_mate()` jumps to `Folk.outing_dest()` and back in one day, with no travel and no
   reachability check. `Folk.outing_dest` ignores SECT-056's road filter (`Sects.outing_region` keeps only regions with
   `Guidance.route_days(home, r) > 0`). A sect whose pool holds a far or unreachable region teleports the player.
2. RV-020 retook `_start_time_skip()` in `join_outing()` before the return `_pass_time`, so the outing's time-skip summary
   covers only the return leg, not the day spent exploring.

## Planner default (small, write it in DESIGN.md "Open design questions" as a planner default line)
The day out with a sect-mate is a short trip: only outing-pool regions within `folk_outing.max_road_days` (new, default 2)
road days of the sect's home region qualify. It costs the road there + 1 day exploring + the road back. If no pool region is
close enough, the pair explore the sect's home region itself for 1 day (no road).

## Changes
- `data/family.json` `folk_outing`: optional `max_road_days` (whole >= 0, default 2). Document it in the `_doc` string next to
  `folk_outing`, validate in `Folk` outing validation (the function that already checks `cooldown_days`, folk.gd ~2020).
- `src/core/systems/folk.gd`
  - `outing_dest(c, data, today) -> String`: keep the season rotation, but only over pool regions with
    `1 <= Guidance.route_days(c, data, home, r) <= max_road_days` (home = `Sects.home_region(data, c.sect.id)`); rotate
    `(month-1)/3 % filtered.size()`. If the filtered list is empty return `home` (explore the home region). Return "" only when
    the sect has no outing def / no home.
  - New `static func outing_trip_days(c, data, today) -> int`: `1 + 2 * route_days(home, dest)` (1 when dest == home).
  - `outing_line` (the "Explore <region> with <name>" Next steps line, ~2060) shows the days when > 1:
    "Explore <region> with <name> (N days)".
- `src/autoload/game_state.gd`
  - `explore_with_mate()`: compute `total := Folk.outing_trip_days(...)` before leaving. Keep one `_start_time_skip()` at the
    start; after the exploration day and `_leave_nothing_pending(...)`, `_set_region(home)` and `_pass_time(total - 1, "The
    day out to <place>")` when total > 1. `outing_finished` summary `"days": total`.
  - `join_outing()`: do not call `_start_time_skip()` a second time (remove the retake RV-020 added) so the summary spans
    the whole trip. Before removing, read why RV-020 retook it (git show 207d427): it was to make the summary show once. If
    removing it makes the time-skip card show twice, fix that instead by suppressing the first one, not by retaking. The
    acceptance is one summary covering all `total` days.
- The sect-hall menu entry for the day out (grep `explore_with_mate` under src/world) shows the same "(N days)".

## Tests
- tests/unit/test_folk*.gd (find the FOLK-061 tests): a pool [far (road 5), near (road 1)] with max_road_days 2 always gives
  `near`; a pool of only far/unreachable regions gives the home region; trip days 1 + 2*road; `max_road_days` validation
  rejects -1 and 1.5.
- tests/unit/test_game_session.gd (or the FOLK-061 GameState test): explore_with_mate to a road-1 region advances
  GameClock by 3 days and ends in the home region with nothing pending; `outing_finished` has days 3.
- join_outing: the clock advances by `Sects.outing_days(...)` and one time-skip summary is emitted for that span (spy on the
  signal the summary uses; look at `_start_time_skip`/`_finish_time_skip` around game_state.gd:5727).

## Acceptance
`tools/test.sh` ALL CHECKS PASSED. No balance check (the day out is rare and sims don't take it yet, SIM-050).
Commit lists in the body which regions each sect's pool keeps under the default.
