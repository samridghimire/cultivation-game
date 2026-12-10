# SIM-106 result: the first hour's empty stretches

Measured with `tools/godot.sh --headless --path . -s res://tests/sim/first_hour_presses.gd -- 10 4 --empty-stretches`
(hints player, default start, 10 seeds, days 1-90). "New" = an item kind, a friend tier, a technique, the first fight won,
a place visited, a season task done, a breakthrough. A stretch is 7+ days of weekly steps with none of those.
Re-run the command above to refresh the rows below (one `seed N empty days a-b (n): acts | line` line each).

Result: 26 stretches over 10 seeds (2-3 per seed), 7 to 24 days long. The three longest kinds:

1. **The sect-contest / lend-to-Bai-Qingwu month (days 44-69, 14-24 days; seeds 1, 2, 3, 4, 6, 9, 10).** The player enters the
   monthly contest, lends a hand at "Become friends: lend Bai Qingwu a hand N/N" and heals; none of it shows progress the
   player can feel, since the friend tier is not reached until day 86-107 (friend_tier2 med 86). Proposed fix: SIM-105's
   visible favor figure plus a tier-1 gift line so the first sect friend reaches Friend by ~day 60 (a price/amount
   change on the lend favor, not a new system).
2. **The lecture / spar fortnight (days 58-88, 14-21 days; seeds 1, 4, 6, 7, 8, 9).** The player follows "Lecture at the
   Azure Cloud Hall" and "Spar with ..." weekly. Lectures raise cultivation but give no item, technique or place. Proposed
   fix: a hall lecture that pays out a one-time item (a lesson note) the first time per elder, shown on the card line.
3. **The explore week before the first fighting style (days 30-37, 7 days; seeds 1, 6, 7, 9, 10).** "Goal: Learn a
   fighting style" is answered by `explore` which discovers nothing new once Qingshi is known. Proposed fix: make the goal
   line name the teacher and place that sells the style (a hint change in guidance.gd), so the week is a walk, not an explore.

Not implemented in this run: all three fixes touch guidance wording or friend balance (SIM-105 is adjacent) and each needs
a balance check; the cheapest is (3). Only the measurement flag shipped.
