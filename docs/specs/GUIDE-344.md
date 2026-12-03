# GUIDE-344: A trip home that pays off

Role: systems. Reference: Stardew Valley's quest log (a task you are sent to is doable when you arrive), mechanics only.
Sources: GUIDE-340 Follow-up (seed 1 home_call trips days 372-543 arrive with nothing to do), planner shot 2026-12-03 18:10.

## Problem
1. Planner shot `--region=azure_peak --season=Winter` (1280x720, day 1 of winter): the Next steps card shows
   **"Home to Qingshi (10 days): Winter task"**. The task itself ("Land an Ice Perch", C-452's short text) is gone. The
   full line from `Guidance.home_call_hint` is "Home to Qingshi (10 days): Winter task: Land an Ice Perch"; something on
   the way to the card (the short/visible form in `visible_next_steps` or the card's own fitter, `season_task_short`,
   `_fit_item`, `cut_at_word` — find it) cuts at the second ": " or by width and drops the item.
2. GUIDE-340's trace: with SIM-065's 45-day sim cooldown off, seed 1 still takes home_call trips (days 372-401, 428-441,
   530-543) that end "(idle)" after arriving. `home_call_hint` (src/core/systems/guidance.gd ~2830) checks each reason on
   *today*, not on the arrival day `today + days`. Likely culprits (confirm with the trace, don't guess):
   - the hunt reason ("hunt 2 Wild Boar (Even)") — hunts are done where the beast roams (often Misty Forest), not in
     Qingshi, so "Home to Qingshi" for a hunt arrives where the hunt isn't;
   - `in_window` uses `left >= days`: arriving on the season's last day (or after the season flips) leaves nothing to do;
   - an invite (`letter_visit_*`) or friend news that lapses before arrival.

## Do
1. Reproduce: `simulate_first_hour.gd -- --firsts 6 24 --trips` with the 45-day cooldown temporarily 0 (as GUIDE-340
   did), seed 1; print the exact home_call line for each idle trip. Paste them in the commit message.
2. Card form: the home line on the card always keeps the item. Change the reason text to drop the doubled label:
   `"%s task: %s"` -> just the short task text with the season word once, e.g.
   **"Home to Qingshi (10 days): winter task, land an Ice Perch"** — or keep the current wording and fix the fitter so it
   never ends on "task" / ":". Pick the smaller change; the acceptance test decides.
3. Arrival check: a reason is only added when it still holds on `arrive := today + days`:
   - season reasons: `Calendar.days_left_in_season(today) >= days + 2` (both branches; the season must not flip on the way),
   - hunt reason: only when the hunt's foe can be met in Qingshi or one step from it AND the line names where
     ("hunt 2 Wild Boar in Misty Forest"); if the foe's region is not Qingshi, drop the hunt reason from the *home* line
     (season_task_hint already shows it with its region),
   - friend news: already `days_left >= days + 2`; keep,
   - invites: keep (they don't expire) unless the trace shows otherwise.
4. Keep SIM-065's 45-day sim cooldown; just re-measure.

## Tests (tests/unit/test_guidance*.gd, pick the file that has home_call tests: `grep -l home_call_hint tests/unit`)
- Azure Peak, winter day 1, no task done: the card's visible home line (the exact function the HUD uses) contains
  "Ice Perch" and does not end with "task" or ":". Assert the line, don't guard the assert.
- Season with `days + 1` days left: `home_call_hint` returns "" (no season reason) when no other reason exists.
- Only an open hunt task whose foe roams Misty Forest: the home line does not offer it.
- Existing home_call tests stay green (update expected strings if step 2 changes wording; list them in the commit).

## Acceptance
- The re-run trace from step 1 shows no home_call trip ending "(idle)" in seed 1 (paste the before/after trip lists,
  days and reason, under "GUIDE-344" in docs/specs/SIM-037-result.md; restore the file first if the sim rewrote it).
- Render `--region=azure_peak --season=Winter` at 1280x720, open region_azure_peak.png, say what the home line reads.
- Hint/wording change: no `tools/balance.sh --check` unless the sim's first_hour_presses section moves.
