# SIM-149 result: the card at Foundation Establishment

Method: `first_hour_presses.gd -- 3 12 --realm=2 --empty-stretches` with `--rogue` and with `--join=azure_cloud_sect`.
`--realm=N` (new, `FirstHour.start_realm`) lifts the newcomer to layer 0 of realm N with CombatBalance's typical
techniques and gear. 3 seeds, 12 months each (a year per seed).

## 7+ day stretches with nothing to act on
- Rogue: seed 2 days 63-70 (7 days), seed 3 days 57-69 (12 days), both "(idle)" weeks with the Goal line
  "Reach Foundation Establishment Middle" on top and only season tasks, gifts and "explore the wilds" below.
- Azure: none.

## The 3 most common card lines (weeks, 3 seeds)
- Rogue: "Goal: Reach Foundation Establishment Middle" (79), "Autumn task here: Land a Maple Roach" (38), "Summer task here: Gather Qi Condensing Grass" (32).
- Azure: "Goal: Win a fight against a Foundation foe" (52), "Tea at Yun Feng's" (41), "Goal: Rank N (Core Disciple)" (20).

## Biggest gap and fix
"Goal: Win a fight against a Foundation foe" sat on the Azure card 52 weeks and named no foe, no place and no odds,
while the same goal's fair-fight lines are elsewhere. Fix (guidance.gd `_foe_goal_text`): the goal now reads
"Win a fight against a Foundation foe: <foe>, N in 100 (Nd)" using the best rated fair fight of that realm.

## Follow-ups
- Rogue weeks that idle at day 57-69 while the goal says "Reach ... Middle" (days to stage): check whether meditating is
  blocked (bottleneck / qi spot far away) and whether the sim should meditate.
- The same foe naming for the Core and later "Win a fight" goals is covered (same code path) but unmeasured.

## SIM-150

Every "Reach <realm> Middle" row (Foundation, Core, Nascent, generic ladder, Foundation road row) now reads
"Reach <realm> Middle: meditate, about N at ordinary qi" plus the faster-spot/method clause where the region is known
(`Guidance._stage_goal_text`). The sim already parses it as a reach-goal line (`_is_reach_goal_line`), so it meditates a week on it.

Measured after, `first_hour_presses.gd -- 3 12 --realm=2 --rogue --empty-stretches`: first_stage day 17, first_win day 17
in 3/3 seeds. No before run was taken, so the 7+ day stretch comparison is not recorded; seeds 2/3 idling at days 57-70 was not
re-traced. `tools/balance.sh --check` moved hints-player rows (first_gear, sworn_friend); baseline refreshed.

## SIM-151 (Blood Lotus and Pavilion at Foundation)

`first_hour_presses.gd -- 3 12 --realm=2 --empty-stretches --join=<sect>`, 3 seeds, a year each. No 7+ day empty stretch
in either sect (first_stage/first_win day 17-19). Most common card lines: the "Win a fight against a Foundation foe" goal
(named foe on most weeks), "Your sect duty is N / N contribution", "Goal: Rank N (...)" (Blood Lotus) and
"Broker Qian would join the Myriad Treasure" / season tasks (Pavilion).
Biggest gap: seed 2 of both sects showed the goal bare for several weeks while the player stood at home (no foe rated
there). Fix: `Guidance._foe_region_hint` appends ": hunt in <nearest region of danger 2+> (Nd)" when no foe is rated here.

Follow-ups: the sect duty line repeats week after week at N / N contribution (SIM-147 covers repeats); `tools/balance.sh --check` not run (card text only, sim acts on the "Win a fight" prefix).

## SIM-155 (the road to Core)

Probed a Foundation Late (last stage) character with `Guidance.goals`, `pill_saving_goal`, `pill_buy_line` instead of a
week trace (a 12-month run from layer 0 does not reach the peak). The card already names everything the Qi Refining peak
does, through the same generic helpers (`_pill_goal_applies` covers every cultivation realm):
- Goals: "Reach Core Formation: gather qi, then attempt a breakthrough (15 percent)." (odds without the pill; "15 percent, 40 with your Core Forming Pill" once held)
- Goals: "Save for a Core Forming Pill (+25 percent): 3000 stones, you have 20. Sold at Merchant Sun (Qingshi Village)." (source in reach: Qingshi Village)
- Next steps, when the purse covers it: "Buy a Core Forming Pill at Merchant Sun (3000 stones): +25 percent to break through." (or "... in Qingshi Village (3 days, 3000 stones)." from afar)
No code gap; exact-text tests added in test_guidance.gd (`test_core_road_*`). The only thing that stays open is that 3000 stones
is far above a Foundation rogue's income: see SIM-157.
