# SIM-118 result: the rogue's empty stretches

Measured with `tools/godot.sh --headless --path . -s res://tests/sim/first_hour_presses.gd -- 10 4 --empty-stretches --rogue`
(hints player, default start, 10 seeds, days 1-90; `--rogue` = never joins a sect, `sect_joined 0/10`). With `--rogue` the run
also prints `seed N idle card xK: ...`, the card on the weeks the player found nothing to do.

Result: 3-4 stretches per seed (same shape for all 10 seeds), 7-28 days long:

| Days | Length | Acts | Top card line |
|---|---|---|---|
| 13-20 | 7 | spar x1 | Spar with Hunter Ma |
| 27-48 | 7-14 | lend x1-2 | Become friends: lend Hunter Ma N/N |
| 48-62 | 7 | use_item x1 | Use your N Qi Gathering Pills / Spirit Herb |
| 62-90 | 7-28 (seeds 1-8, 10) | (idle) x2-4 | (card shows only the lines below, none actionable) |

Milestones: friend_tier2 median day 69 (same as a joiner), first_gear / close_friend / first_lesson never in 90 days.

## Top 3 causes (card during the stretches)

1. **Idle days 62-90 (14-28 days, 9 of 10 seeds).** Card: "Goal: Join a sect, or explore the wilds as a rogue" (the policy
   stays rogue on purpose), "Spring/Summer tasks N/N: ..." (a status line, not an action), "Practise Iron Fist on the Techniques
   screen" (nothing left to practise today) and "Headman Zhou has work today: Run errands". The sim has no act for the
   errands line, so the one actionable thing the card offers is never taken.
2. **Season-task status line wording.** "Spring tasks 1/3: Gather 3 Peach Blossom Petals at by the village paths": the place
   already carries its preposition. FIXED here (guidance.gd `season_status_line`, test in test_season_where.gd).
3. **Lend / spar weeks (days 13-48).** "Spar with Hunter Ma" and "lend Hunter Ma a hand N/N" fill weeks without a novelty; the
   friend tier arrives at day ~69 (same as SIM-106 contest-month cause, now on Hunter Ma). Data knob, see Follow-ups.

Only the card cause (2) was cheap; 1 and 3 need a sim act or a content knob.
