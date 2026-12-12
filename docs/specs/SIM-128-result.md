# SIM-128: the second season (days 90-210), default Azure Cloud joiner

Run: `first_hour_presses.gd -- 10 7 --empty-stretches --days=85-215` (second arg = sim months; 7 months = ~210 days,
runs end ~day 180). `--days=A-B` is new: the old report was capped at day 90.

## Finding
Before the fix, days 90-180 had 2-4 empty stretches of 12-47 days per seed, mostly weeks where the hints player went idle.
Top cause (a sim act, not a card gap): the card shows the **short** form `Sit with <friend>`, but the player only acted on
the long `Meditate beside <friend> at ...` line, and retired a line after HINT_MAX_TRIES (3) sits. Fixed in
`tests/sim/first_hour.gd` (`Sit with` accepted; a sit is not a "futile try", it repeats every 14 days). Seeds 1, 4, 7, 9, 10 now sit
(`friend_meditate`) in days 113-155. SIM-119's leftovers (seed 8 days 67-81, seed 2 days 52-63) no longer appear as 7+ day gaps in days 1-90 except seed 2 days 91-110 (idle).

## Stretches that remain (after the fix; stretches of 7+ days, idle = the hints player found nothing it acts on)
| seeds | days | what the card shows |
|---|---|---|
| 1,2,4,5,6,7,8,9,10 | ~125-180, 14-35 days | `Goal: Rise to Inner Disciple: Win the outer-sect contest (March)` + `Practise <style> on the Techniques screen` (throttled to once per 21 days by SIM-042) + `Lecture at the Azure Cloud Hall` (already attended this month) |
| 2,4,5 | ~91-110, 7-19 days | `Treat your injuries: the Hermit Physician` (stones short, SIM-094 skips it) + `Season task for Qingshi: Race` |
| 3 | 97-111, 136-143 | `Become friends: lend Yun Feng a hand`, `Unseal Storage Space in the artifact (O)` |

## Follow-ups
- The card has no actionable sect line for months 5-6 for an outer disciple waiting for the March contest: the only goal is a
  10-month countdown. Candidate: a mission line when stones/contribution are short, or a "train for the contest" line (GUIDE).
- The practise throttle (SIM-042, 21 days) leaves the sim idle with the practise line on the card; a real player can practise weekly.
- `Treat your injuries` with no stones: the card should name the free option (rest) when the clinic is out of reach.
