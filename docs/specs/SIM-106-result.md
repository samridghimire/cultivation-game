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

## SIM-112 (re-run on main after SIM-111, SECT-068)

Same command and seeds. **Before** (main 8df8835c): the "Goal: Learn a fighting style: Bai
Qingwu in Azure Peak" line sat atop most of the stretches of seeds 4-10 (7-14 days each, e.g. seed 6 days 65-79, seed 7 days 65-79,
seed 9 days 79-89). Cause (traced weekly with favor and stones, seeds 1-7): not the card. From day ~67 favor with Bai was
25+ and the card named her without a gap, but the sim's `_ask_lesson` took the first non-"Later" choice unless a choice
began "Show me"; Bai's lesson is worded "Ask what she practices at dawn.", so the sim opened her dialogue, took the
wrong choice, and fell through to explore for weeks. A sim-policy cause, fixed in `first_hour.gd` (`_lesson_labels`
finds the choice that teaches, or leads to the node that teaches, whatever its wording).

**After:** the favor-met "Bai Qingwu in Azure Peak" stretches are gone (no more 14-day ones; the longest remaining stretch
on that line is 7 days). Stretch lengths by kind (days): contest month 7-25 (seeds 2,3,4,10), lecture/lend 7-14, style goal
at favor 24/25 7 days (seeds 1,6,7,9,10: the card shows "(favor 24/25)" and the player has no liked gift; SIM-114 owns
making the policy lend a hand there). Still-long stretches: seed 2 days 52-77 (25), seed 10 days 52-73 (21), seed 3 days
45-62 (17): all "contest is open this month" lines.

| seed | after: stretches (days) |
|---|---|
| 1 | 30-37, 44-53, 60-74, 81-88 |
| 2 | 31-38, 52-77 |
| 3 | 13-20, 45-62, 83-90 |
| 4 | 38-53, 74-88 |
| 5 | 44-53 |
| 6 | 30-37, 51-58, 65-72 |
| 7 | 30-37, 65-72 |
| 8 | 44-53, 67-81 |
| 9 | 30-37, 51-58, 65-72 |
| 10 | 31-38, 52-73, 80-87 |

friend_tier2 reached 6/10 (was 2/10), median day 93 (was 102).

## SIM-116 (contest months)

Traced seed 2 days 48-80 (weekly rows): day 51 mission, day 62 contest entered (the contest opens day 60; the line "The Azure
Cloud Sect contest is open this month; enter at the sect hall" is actionable and the hints player acted on it at its first
step), day 69 lecture, then idle. Cause: **not the card and not the policy.** The stretch finder's novelty signature
(`note_novelty`) had no sect progress, so a week with a mission, lecture or contest round counted as "nothing new". Fix in
`tests/sim/first_hour.gd`: a `sect step` signal (missions done + lectures + contest rounds/wins + 10 x rank). Guidance needed no
change: the contest line exists only while entry is possible (`contest_open`), and the 20-day "Outer contest in Nd at <hall>"
line already names the place and day before it opens.

After (`first_hour_presses.gd -- 10 4 --empty-stretches`): the contest-month stretches of 15-25 days are gone (seed 2 52-77,
seed 10 52-73, seed 3 45-62, seed 4 38-53 now at most 7 days or split). Remaining: days 30-37 favor gap (SIM-114), unseal
(44-51), and idle stretches days 65-86 in seeds 1, 5, 6, 9 (14-21 days, line empty: nothing on the card; a new finding for the planner).

## SIM-119 (the quiet weeks of days 65-86)

Cause: **(a) a sim-policy mismatch, not an empty card.** In seeds 1, 5, 6, 9 the card was not empty: it read
"Goal: Reach the 3rd Layer ...", "Treat your injuries: ...", "Become friends: lend Bai Qingwu 26/40". The short card form
(SIM-113) drops "a hand", but the hints player matched `lend <Name> a hand`, so it never lent and idled for 2-3 weeks.
Fix: `FirstHour._lend_names` matches the name only (tests/sim/first_hour.gd, test in test_empty_stretches.gd).
The old `test_bare_rogue_gets_first_combat_hint_instead` returned early; it now asserts the exact hint and that the roamer line replaces it.

`first_hour_presses.gd -- 10 4 --empty-stretches`, stretches in days 60-90:

| seed | before | after |
|---|---|---|
| 1 | (none >7 in 65-86) | 67-74 (7) |
| 5 | 60-67 (7), 72-86 (14) | none |
| 6 | 65-79 (14) | 65-72 (7) |
| 9 | 65-86 (21) | 65-72 (7) |

friend_tier2: never (0/10) -> 6/10, median day 93 (the hints player now lends to Bai Qingwu).
Seed 8 still has 67-81 (14, lend + heal) and seed 2 52-63 (11): not in scope; see Follow-ups.

## C-483 (first sect friend, re-measured on main after SIM-114)

`first_hour_presses.gd -- 10 4 --empty-stretches`: friend_tier2 reached 9/10 seeds, median day 52 (min 27, max 60; seed 3 never).
Target was a median <= day 65, so no data change: SIM-114's lend policy fixed it. Seed 3 never reaching Friend is a sim-policy
question for QA, not a gift-list one.
