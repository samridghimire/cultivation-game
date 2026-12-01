# GUIDE-336: The season task where it is done

Role: systems. Reference: Stardew Valley's community bundles (the bundle says what and where; mechanics only).
Sources: SIM-065 Follow-up ("Home-to-Qingshi season-task line should name where the task is done") and the planner shot
2026-12-01 18:10 of misty_forest `--season=Summer` at 1280x720: standing in Misty Forest, two lines from Misty Pond Jetty,
the card says `Summer tasks 0/3: Land a Lotus Bass...` and `Home to Qingshi (3 days): Summer task`. The Lotus Bass is caught
at the forest pond in Misty Forest (data/season_tasks.json `summer_bass`, `SeasonTasks.where` returns "at <pond> in Misty
Forest"), so the card sends the player on a 6-day round trip for a task they can do right here.

## Do (src/core/systems/guidance.gd, season_tasks.gd)
1. New pure helper `SeasonTasks.where_region(task: Dictionary, c: CharacterData, data: GameData, day: int) -> String`: the
   region id `_where` found the place in ("" when none). Refactor `_where` so both share one scan (keep the FOLK-014 cache;
   cache the region id alongside the text).
2. `Guidance.home_call_hint` (~2746): a catch/gather/hunt task counts as a reason to go home only when its `where_region`
   is Qingshi (`SeasonTasks.REGION`) or "". A task whose place is elsewhere is not a home reason; when it was the only
   reason, the line is "". The congratulate and invite reasons are unchanged.
3. `Guidance.season_status_line` (~9115): when the first open task's `where_region` is `region_id` (and region_id is not
   Qingshi), the line reads `"<Season> task here: <with_where text>"` (e.g. "Summer task here: Land a Lotus Bass at Misty
   Forest Pond."), using `cut_at_word` only on the task text, never on the place. In Qingshi keep today's wording.
4. The `tag_season_line` / "Season task: ..." hint path: if its task is done elsewhere and the player stands in that region,
   the same "here" wording wins (one line, not two: check `visible_next_steps` does not show both the status line and the
   hint for the same task; drop the duplicate hint).
5. Read `tests/sim/first_hour.gd`'s home_call action: if it parses "Home to Qingshi", make sure a misty-forest catch task
   now goes to the pond, not home (the sim's season-task pass should already act on "here").

## Tests (tests/unit/test_guidance*.gd or a new test_season_where.gd)
- `where_region` for summer_bass on a summer day returns "misty_forest"; for a Qingshi jetty task returns "qingshi_village".
- `home_call_hint` from misty_forest in summer, year 1, no tasks done, only summer_bass open: "" (no "Summer task" reason).
  From azure_peak with a Qingshi-pond task open: still names it.
- `season_status_line("misty_forest", ...)` in summer contains "here" and the pond name; in Qingshi it is unchanged.
- `visible_next_steps` in misty_forest in summer shows the Lotus Bass task once.

## Acceptance
- Re-render misty_forest `--season=Summer` at 1280x720 (CLAUDE.md "Screenshots"): no "Home to Qingshi" line for the pond
  task; the card names the pond here. Describe it in the commit.
- tools/test.sh prints ALL CHECKS PASSED. Hint wording only: no balance check. Follow-ups for anything else seen.
