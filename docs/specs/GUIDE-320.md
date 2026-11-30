# GUIDE-320: One trip home per season, and stay until the task is done

Role: systems. Reference: Stardew Valley's community bundles (a seasonal list you can finish in one visit), mechanics only.

## Why
SIM-053 (docs/specs/SIM-037-result.md, section "SIM-053") measured GUIDE-318 (84875e4): "Home to Qingshi" shows 189 days and
ranks 1-2 on 80% of them, so the HUD-following player walks home and back again and again: 100-205 days of travel per year,
the first outing never in 3/6 seeds, the first Friend ~120 days later in 2 seeds, and still **0/18** season tasks. The trip
yields no task because the player leaves Qingshi after one action (spring petals 1 of 3 at best).

The fix has two halves: the card must not call you home again for a season task you already went home for, and once you
are home the card must keep you there until the task is done.

## Game changes (src/core/systems/guidance.gd, src/autoload/game_state.gd)
1. **Remember the trip.** When the player arrives in Qingshi (`SeasonTasks.REGION`) from another region (find the arrival
   path in `GameState` travel; grep `current_region =` / the arrival-card code), set world flag
   `home_call_season = SeasonTasks.season_key(today)` (a String). World flags are already saved; no SAVE_VERSION change.
   Expose `static func home_visited_this_season(flags: Dictionary, today: int) -> bool` in guidance.gd (pure).
2. **`home_call_hint` (guidance.gd ~2695):**
   - `first_year_call` additionally needs `not home_visited_this_season(flags, today)`. The 21-day reason ("N spring tasks
     left (D days)") keeps its current rule, but also only fires when not visited this season **or** some progress was made
     on that trip (simplest: not visited this season; keep it that strict).
   - Reviewer note 2026-11-30: the GUIDE-302 hunt reason (`else:` branch) must only show inside the 21-day window
     (`left <= season_days_left and left >= days`), never because of `first_year_call` alone.
3. **Stay until it is done.** While the player is in Qingshi with an open catch/gather task of this season that a Qingshi
   place serves, `season_task_hint` already returns "Season task: ...". Make sure it ranks **1st** on the Next steps card
   (above the sect-return/home lines; grep where the card is assembled near guidance.gd ~1369 and the GUIDE-313 2nd slot)
   for the first 21 days after arrival (or until the task is done), and that no "Home to <sect region>" / "back to the
   hall" style line outranks it in that time (grep `Back to `/`Return to ` in guidance.gd for such a line; if none exists,
   nothing to do).
   Store the arrival day with the flag (`home_call_arrived = today`, int) for the 21 days.

## Sim change (tests/sim/first_hour.gd ~2733, the `Home to Qingshi (` branch)
After arriving, loop in 7-day blocks while `c.alive`, at most 28 days: pick the first `Season task: ` / `Congratulate ` line in
the top 5 of `_next_steps` and act on it via `_act_on_hint`; stop when neither line is in the top 5 or an action returns "".
Then walk back to the hall as now. Keep the existing tallies (`home_trips`).

## Tests (tests/unit/test_guidance_home_call.gd or the existing home-call test file; grep `home_call_hint` in tests/unit)
- First year, no task done, flag unset: the line names the season task (as GUIDE-318).
- Same state with `home_call_season` = this season's key: no season reason (line "" when it is the only reason).
- Next season (flag holds last season's key): the reason is back.
- Only a hunt task open, `first_year_call` true but 40 days left in the season: no hunt reason.
- GameState integration (tests/unit/test_game_session.gd style): travel into Qingshi sets `home_call_season` to the season key.
- In Qingshi on the arrival day with an open gather task: the Season task line is index 0 of the card.
- GUIDE-319's tests/unit/test_card_order.gd must stay green; update its expectations only where this spec changes the order,
  and say so in the commit message.

## Acceptance
- `tools/test.sh` prints ALL CHECKS PASSED.
- Run `tests/sim/simulate_first_hour.gd -- --firsts 6 12 --hint-rank` (see SIM-053 in SIM-037-result.md for the command line)
  and paste in the commit message: "Home to Qingshi" days shown and rank 1-2 share (target: shown < 60 days), travel days in
  the longest dead stretch per seed (target: < 60 in every seed), "first season task" per seed (target: >= 3 of 6 seeds in
  12 months), first outing per seed (target: back to 6/6 as in SIM-049). Hint-only change: no balance check.
- Follow-ups for anything missed.
