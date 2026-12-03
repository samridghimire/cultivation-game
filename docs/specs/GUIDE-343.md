# GUIDE-343: The season line keeps the fish

Role: systems. Reference: Stardew Valley's HUD quest tracker (mechanics only: the tracker always names the thing to get).
Planner shots 2026-12-03 12:10 at 1280x720, `--season=Summer`, day 1 of year 1.

## What is wrong (seen on main e22aebaf)
1. **Qingshi, Summer:** the card reads
   `Season task (0/3): Land… from the forest pond at Misty Pond Jetty in Misty Forest`.
   The cut ate the item ("a Lotus Bass") and kept the place twice over ("from the forest pond" + "at Misty Pond Jetty in Misty
   Forest"). The fish is the one word the player needs. The task text is `data/season_tasks.json` `summer_bass`:
   "Land a Lotus Bass from the forest pond." and its `where` adds "at Misty Pond Jetty in Misty Forest".
   The line comes from `Guidance._season_task_hint_base` (guidance.gd ~3009, far branch ~3033: `_compact_where` + `_fit_item`)
   and is then tagged by `tag_season_line` (~3059, adds "(0/3)") and cut again for the HUD. Find which step produced "Land…"
   (likely the far branch computing `item_cut` before `_compact_where` has shrunk the place, or the HUD cut after tagging).
2. **Misty Forest, Summer:** the card reads
   `Summer task here: Land a Lotus Bass from the forest pond at Misty Pond Jetty in Misty Forest.` (3 lines in the tracker).
   `Guidance.season_status_line` (~9242, GUIDE-336 branch) uses `SeasonTasks.with_where` unchanged, so it names the region the
   player is standing in and the pond twice.
3. (Reviewer note 2026-12-03) `Guidance.make_friend_hint` (~3272) detects "cooldown ends tomorrow" by matching the literal
   string `"Again in 1 day."` from `Folk.lend_check`. Fragile if that wording changes.

## Do
1. One helper, `static func season_task_short(text: String, where: String, here_region_name: String = "") -> String` in
   guidance.gd (or season_tasks.gd if it has no Guidance dependency), used by both the hint and the status line:
   - When `where` names a place ("at ..."), drop a trailing " from the <words>" / " at the <words>" / " in the <words>" clause
     of the task text (it only repeats the place): "Land a Lotus Bass from the forest pond." -> "Land a Lotus Bass".
   - When `here_region_name` is non-empty and `where` ends in " in <here_region_name>", drop that suffix:
     "at Misty Pond Jetty in Misty Forest" -> "at Misty Pond Jetty".
   - Result: "Land a Lotus Bass at Misty Pond Jetty".
2. Cutting order for every season line (hint and status): first the clause above, then compact the place ("at X (Region)"),
   then drop the "(set pays ...)" / days-left tail if one is there, and only last cut the item, never below the verb + item
   noun (`SEASON_TEXT_MIN`). Never output a line whose item part is just a verb + "…".
3. "<Season> task here: ..." uses the helper with the current region's name: target <= 70 chars, e.g.
   "Summer task here: Land a Lotus Bass at Misty Pond Jetty." (two tracker lines at most).
4. `Folk`: add `static func lend_days_left(...) -> int` (0 when lending is allowed today; the same args `lend_check` needs for
   the cooldown) and make `lend_check` use it for its "Again in N days." text; `make_friend_hint` calls `lend_days_left == 1`
   instead of matching the string.

## Tests (assert the line; never guard the assert with `if want != ""`)
- Qingshi, summer day 1 of year 1, fresh character (no Lotus Bass caught): the visible card lines
  (`Guidance.visible_next_steps`, hint_count 2) contain a line with "Lotus Bass" and "Misty Pond Jetty", and no line contains
  "from the forest pond" or "Land…".
- Misty Forest, same day: the season line equals "Summer task here: Land a Lotus Bass at Misty Pond Jetty." (or your exact
  final wording) and does not contain " in Misty Forest".
- Every first-year catch/gather task in data/season_tasks.json, in its season, in Qingshi: the card's season line contains
  the item's name from data/items.json (loop over the tasks; this is the regression net).
- `Folk.lend_days_left`: lent today -> 7 (or the configured cooldown), 6 days ago -> 1, 7 days ago -> 0;
  `test_make_friend_waits_for_cooldown` still passes.

## Acceptance
- Re-render `--region=qingshi_village,misty_forest --season=Summer` at 1280x720 and open both PNGs: the Qingshi line names the
  Lotus Bass; the Misty Forest line fits two lines. Paste both card lines in the commit message.
- Wording only: no `tools/balance.sh --check`.
