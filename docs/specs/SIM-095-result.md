# SIM-095 result: first Foundation against the 900-day target (measurement, no code change)

`tools/balance.sh --section "first Foundation" --check` and `--section "time breakdown" --check` on main (26c9f01f): both print
"Balance matches docs/balance_baseline.txt", so no line moved since the last refresh and nothing needed refreshing (SIM-088/089/090 are already in the baseline).

## Hints player (time breakdown section, seeds 1-4, day 0 to Foundation)
Days to Foundation = sum of the per-activity days: seed 1 about 1024 (cultivate 840, with 28 breakthrough days and a 140-day longest quiet stretch), seed 2 about 458,
seed 3 about 802, seed 4 about 811. Median about 807 days, worst 1024: under the DESIGN.md target (median <= 900). Seed 1 is the only seed over 900; it spends
840 days cultivating at a poor pace (24057 qi) and meets 13 duty-short months; the slowest two are seeds 1 and 4 (seed 4: 54 days of events/waiting with 1504 qi).

## Curious player (three curious years, QA-066/QA-156)
Foundation median day 1543 (10/10 by month 36, 5/10 by month 24; bottleneck days 712-2002), with 91% of attempts using a pill. This is the
older curious-player sim, not the hints player, and is well over 900; the target applies to the hints player.

## Follow-ups
- The first-Foundation section named in the task ("first Foundation Establishment year") measures fights in the year after, not the attempt day; the attempt-day numbers
  live in "three curious years" and "time breakdown". A one-line median of Foundation day for the hints player (seeds 1-10) in the time-breakdown section would make this check mechanical.
