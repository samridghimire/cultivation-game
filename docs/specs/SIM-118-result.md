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

## SIM-125 (the rogue's goal row names where to explore; the sim acts on it)

Same command (`-- 10 4 --empty-stretches --rogue`) after SIM-125. The card now reads "Goal: Explore the wilds as a rogue:
Village Outskirts or Deep Woods (N/5 outings)" and the sim travels there and explores (`explore_goal`); the headman line has a
sim act too (`headman`, never needed: no seed idled on it).

| Days | Seeds | Acts | Top card line |
|---|---|---|---|
| 20-55 | 9 of 10 (seed 3: 45-87, seed 5: 20-41) | explore_goal x3-4, spar x1 | Goal: Explore the wilds as a rogue: ... (N/5 outings) |
| 62-90 | 8 of 10 | lend x1-2, congratulate x1, (idle) x1-2 | Become friends: lend Hunter Ma N/N |

Milestones: first_stage 10/10 (median day 27), first_win day 10, first_friend median day 83, friend_tier2 1/10 (day 90),
first_gear 0/10, sect_joined 0/10. **first_gear is not reached in 90 days.**

Why: the explore goal now outranks the friend lines on the card, so the player spends days 20-55 on outings (3-4 per seed;
the "novelty" measure does not count them, so the stretch still reads as empty) and starts lending about 3 weeks later than
before (SIM-118: friend_tier2 median day 69; now 1/10 by day 90). The first_gear cause (no stones for gear) is unchanged.

## SIM-138 (the rogue's second season, days 90-180)

`first_hour_presses.gd -- 10 6 --empty-stretches --rogue --days=90-180`, main after SIM-130.

Before: 8 of 10 seeds had one stretch of 49 days (days ~96-145) on the card "Practise Iron Fist on the Techniques" plus
"Land a Lotus Bass: Misty Forest (Nd)" (the summer fishing task, short far form). The sim only matched the long
"Season task: ..." form, so it never fished; the practise act alone does not count as novelty.

Cause fixed (sim only): `FirstHour.far_season_task_head` / `far_task_matches` match the short far form and work the open task
(`_season_gather`). After: seeds 1, 2, 3, 8, 9 drop to stretches of 7-18 days (lend Herbalist Lan / bounty lines); seeds 4, 6, 7, 10
still sit 42-49 days on the practise line (practise x5-7, never fish: the task is not open for them). Seed 5: 36 + 28.
Target (no 14+ day stretch in 7/10 seeds) NOT met: 14-day stretches remain in seeds 1, 2, 3, 9, and 4/5/6/7/10 are long.

Next cause: the practise line stays on top of the card after the sim practises (nothing left to practise today), hiding the
lines below it; and "Make a friend: lend Herbalist Lan N/N" weeks take 14 days each (lend cap).

## SIM-142 (the rogue's stuck practise line)

Step 1 answer: the card is not stuck. `Guidance.practice_hint` is driven by `Techniques.practice_target` (a style below level 3 and
unmastered) and shows real progress ("level N in about X days"); it correctly stays until the level is reached, so no guidance
change. The sim was the stuck part: from day 120 the early practise block acted on it every 7 days and the main loop acted on
the first line otherwise, so lines 2+ (lend, bounty, sit) were never reached.

Fix (sim only, `tests/sim/first_hour.gd`): a practise line acted on in the last 14 days is deferred in the main loop; the sim
works the lines below it first and practises only when they give nothing; the early block runs every 14 days; every practise
act stamps `last_practise_day`.

`first_hour_presses.gd -- 10 6 --empty-stretches --rogue --days=90-180` after: 21+ day stretches remain in seeds 2 (33),
4 (37), 5 (36, 21), 8 (37), 10 (40); seeds 1, 3, 6, 7, 9 have none (before: 4, 6, 7, 10 sat 42-49 days). Target (8/10 seeds
without a 21+ day stretch) NOT met: 5/10. Seeds 4 and 10 show true idle weeks on the card "Goal: Reach the Nrd Layer ||
Summer task here: Gather ... || Home (Nd): congratulate ...", which is SIM-140's territory.

Step 2 (why a lend takes 14 days): not investigated this run (lend cap, see SIM-138 note); left open.

## SIM-129 (the rogue's explore goal yields to the friend line for 7 days after an outing; measured by QA-270)

`first_hour_presses.gd -- 10 4 --empty-stretches --rogue`, 20eb234e^ vs 20eb234e (same seeds 1-10):

| | 20eb234e^ | 20eb234e |
|---|---|---|
| friend_tier2 reached | 0/10 | 0/10 (target >= 5/10 by day 90 NOT met) |
| first_friend | 1/10 (day 66) | 1/10 (day 66) |
| first_stage days (med / worst) | 27 / 66 | 27 / 66 |
| explore_goal outings in the empty stretches (day 20-90) | x3-4 in seeds 1, 2, 4-9 | none |
| idle stretches (days 20-90) | 70 / 63 / 21+28 / 70 / 21+42 / 70 / 70 / 35+28 ... (long, on the explore line) | 42 / 35 / 28 / 42 / 42 / 42 / 42 / 7 / 42 / 42 (all on "Practise Iron Fist") |

Reading: the explore line no longer holds the card (every explore_goal act is gone from the stretches), but nothing took its
place: the 70-day stretches shrink to 42 days (days 48-90) and sit on the practise line (spar x1, practise x3, idle x2). No seed
gains a friend: friend_tier2 stays 0/10 and the median day is "never". The friend line is not reached because the practise line
now tops the card (the SIM-142 finding), so SIM-129 alone does not buy friend_tier2. Follow-up: work the lines below the practise
line (lend) while the practise line is on top.

## (QA-270 note) SIM-123 is in docs/specs/SIM-123-result.md.

## SIM-162 (the rogue's lend week, and the balance run)

**Lend week.** `first_hour_presses.gd -- 10 14 --rogue --week-trace` (new flag: prints every week's day, region, act, card line and
top hints). The lend deed takes 1 day and has a 7-day cooldown (`data/family.json` `lend_a_hand`: days 1, cooldown_days 7), and the
card line only appears for a villager in the player's own region (`Folk.lend_check` with `region_id`), so there is no walk there
and back and no refused lend retried. Consecutive lends in a seed fall exactly 7 days apart (d110, d117, d124; d266, d273 ...
d301). The "14 days" came from weeks where the sim acted on another line first: e.g. d103 `season_task` (a 3-day trip), then the
next lend on d116/d118, or d124 `unseal` / d131 `unseal` then a 51-day gap (travel to Fallen Star Market and a different
villager at favor 0/40). So the sim is right and the game line needs no "(Nd)": it names a person who is here, and the
cooldown is the only wait. No sim fix, no game change. (The 14-day figure in SIM-142's step 2 was a week lost to a season task
or travel, not the lend.)

**Balance run.** See the SIM-162 commit: `tools/balance.sh --check` at main showed nearly every section moved (the baseline was
37 commits old), so it was refreshed whole.

## QA-274

Hints player Foundation day (`tools/balance.sh --section "time breakdown"`, median / worst / reached):

| commit | result |
|---|---|
| 5a941c1a [C-500] | 591 / 902 / 9 of 10 |
| 8c4cb712 [SIM-147] | 621 / 881 / 9 of 10 |
| db359f59 [SIM-160] | 621 / 881 / 9 of 10 |
| 560e8384 [GFX-416] | 621 / 881 / 9 of 10 |
| a375bbe5 [C-505] | **861 / 978 / 10 of 10** |
| 1ce3b135 [GFX-417] .. f3e77589 | 861 / 978 / 10 of 10 |

The jump is C-505 (Warden Qiu, a new named NPC in the marsh: the NPC list and the layout reshuffle, so the sect seeds
draw a different random stream). Per-seed Foundation days (sum of the breakdown days), before -> after:
seeds 2, 5, 7, 8, 10 identical (621, 269, 539, 445, 439); seed 1 1071 -> 868, 3 683 -> 896, 4 881 -> 978, 6 772 -> 972,
9 815 -> 861. Only the five seeds that draw after the NPC list moved changed; their mean is 844 -> 915, and the median
sits between two of them, so a 70-day mean shift moved it 240. So it is not a game gap: no card line sent a player away
from meditating (the card text for the five seeds is the same set of lines), it is seed noise amplified by a median
of ten. The slower seeds spent more days in breakthrough tries (seed 3: 21 -> 56) and at the QR peak (3 -> 31).

Sim policy fix (the reviewer's note): SIM-139 capped a goal week at 6 meditation days whenever a friend line was on the
card, even when the friend act took no day. Now the week keeps 7 days when the act spent none. Result: Foundation day
median 861 -> 621, worst 978, reached 9/10.

SIM-171: the time breakdown now prints the Foundation day's mean, p25 and p75 and the per-seed days. Watch the mean (649):
with 9 reached seeds the median and p75 are single seeds that jump by 240 days on an rng reshuffle, while one seed moves the mean by only ~70.
