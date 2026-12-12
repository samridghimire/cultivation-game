# SIM-127: the other two sects' first months

`first_hour_presses.gd -- 10 4 --empty-stretches --join=<sect_id>` (the hints player joins that sect at once; `--join` already existed,
so no new flag). Stretches = 7+ days with nothing new, days 1-90. `--join` runs now print the idle-card dump (SIM-118) too.

## Cause found and fixed (Myriad Treasure Pavilion)
The card shows the short friend line "Sit with Broker Qian" (`Guidance` short form of "Meditate beside X at Y"). The sim only acted on the
long form, so a Pavilion member standing beside Broker Qian (the sect's hall region) idled whole weeks (days 44-51, 58-79, "idle x2").
Fix in `tests/sim/first_hour.gd`: act on `Sit with <name>` (and rank it like the other friend lines). The card itself was right.

## Before / after (Pavilion, 10 seeds)
| | before | after |
|---|---|---|
| idle weeks with a blank act on days 44-90 | 7 of 10 seeds (up to 21 days) | 1 seed, 1 week |
| friend_tier2 | 9/10, median day 58 | 9/10, median day 58 |
| first_stage | 10/10, median 30, worst 66 | same |
| sect_joined | 10/10, median 30 | same |

The days still listed as "empty" after the fix are friend meditations, spars and "Unseal Storage Space": acts happen, nothing is novel
(friend_tier2 already reached on day 58).

## Blood Lotus (10 seeds, no card change)
Joined day 8, first_stage median 27, first_friend median 81, friend_tier2 0/10, first_gear 0/10. Every seed has a 14-day stretch on days
~66-81: "Become friends: lend Hunter Ma N/N" (lend x2), and 11-18 days on days 27-45 on the Qingshi goal lines (fish, cook).

## Follow-ups (not fixed here)
- Blood Lotus: the friend line names Hunter Ma (Qingshi) for a sect member whose hall is in Withered Bone Marsh; friend_tier2 is never
  reached in 4 months. A blood-lotus-side friend (or a liked-gift line) is a content/card task.
- Blood Lotus: days 27-45 show Qingshi "Goal: Catch a fish / Cook a meal" lines for a marsh-based member: the goal lines should point at
  marsh places (same shape as SIM-125's region-aware goals).
- Pavilion seed 3: first_stage day 66 (28 empty days 13-41, "Practise Iron Fist").

## SIM-134: the Pavilion's slow first layer
`first_hour_presses.gd -- 10 4 --join=myriad_treasure_pavilion --trace=3` (the `--trace=<seed>` flag is this script's week trace).
**Cause (sim act missing):** seed 3's card top line, days 20-55, was `Goal: Reach Qi Refining` (the "about N of meditation, then a
breakthrough" goal). The hints player had no act for it, fell through to the next line, "Practise Iron Fist on the Techniques", and
`practice_technique(id, 7)` takes the whole week, so four weeks (days 27-55) went to practising and the qi never filled; the
breakthrough came on day 59, first_stage day 66. The card was right (the goal names the step, meditation).
**Fix** in `tests/sim/first_hour.gd`: `_is_reach_goal_line` (unit-tested) + an act that meditates a week at the hint density.

| Pavilion, 10 seeds | before | after |
|---|---|---|
| first_stage median / worst | 30 / 66 | 30 / 48 |
| seed 3 first_stage | 66 | 48 |
| friend_tier2 | 9/10, median 58 | 7/10, median 93 |

Seeds 1,2,4-10 were already day 30. Seed 3 is still 18 days over the ~30-day pace (not traced further).

## Follow-ups (SIM-134)
- friend_tier2 got slower (9/10 day 58 to 7/10 day 93): the new meditate act outranks the friend lines on weeks when the goal line is first.
  Let the act yield to a friend line within the same week (the `weekly_extras` mechanism), or measure which weeks lose the friend visit.
- Seed 3's remaining 18 days.
