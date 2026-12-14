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

## SIM-157 (what a Foundation rogue earns with)

`first_hour_presses.gd -- 3 12 --realm=2 --rogue --stones` (new `--stones` flag: stones held at each month's end), seeds 1-3:
stones by month 30, 30, 30, 30, 33, 33 ... 33 (seed 1), flat 30 (seeds 2, 3). The hints player earns about **0 stones a month**
at Foundation: no card line sends it to work for money (the money line, `empty_purse_hint`, only fires below ~15 stones or
the next manual's price, and the player holds 30), so the sim never takes a wage, a gather or a bounty.

What the game offers a Foundation rogue, by `Earnings.earning_options` in every region (`tests/sim/foundation_income.gd`, days 10-280):
- Headman Zhou's errand (Qingshi Village): **4.5 stones/day**, the best row anywhere; Ledger Copyist Ye 3.0, Woodcutter Bai 2.0 (all mortal wages).
- Gathering 0.8-2.3 a day (Old Quarry Tailings 2.2, Corpse-Lily Bog 1.2-2.2, Cloud-Sea Orchid Terraces 1.5), fishing 1.0-2.7 (Bog Pond Shore best).
- Bounty board fights at Foundation (data/bounties.json): five, 100-140 stones each (600 in all), cooldown 150 days each, 60 days to hunt:
  at most ~4 stones/day averaged if the player wins all five on every cycle, and the card has no row for them.
- Nothing pays above ~10 stones/day; a Foundation rogue's best realistic income is ~4.5/day (Zhou) + ~4/day (all bounties) = 8.5/day at 100 percent of the player's time.

**Months to hold 3000 stones (the Core Forming Pill): ~12 months at the 8.5/day ceiling with no cultivating, ~22 months on Zhou's wage alone,
and never at the sim's measured 0.** Over 24 months for any player who also cultivates. No card change: nothing realm-fit beats the mortal wage, so there is
nothing better to name (do not invent prices). See Follow-ups in the commit for SIM-159 and the design question in DESIGN.md.

## SIM-152 (Core Formation)

Method: `first_hour_presses.gd -- 3 12 --realm=3 --empty-stretches`, with `--rogue` and with `--join=azure_cloud_sect` (3 seeds, a year).
- Rogue: first_stage/first_win day 9 in 3/3, no sect, no 7+ day idle stretch printed.
- Azure: first_win day 14 in 3/3. The card's top line over the year is "Goal: Win a fight against a Core Formation foe".
  Seed 1 names "Thunderwing Roc, N in N"; seeds 2 and 3 (the player at Azure Peak, danger 3) printed the **bare** goal for 10+ weeks.
- Probe (typical Core player, day 10): Qingshi, Misty Forest, the marsh and Myriad Peaks Ridge rate the Jade-Scaled Python at 75 in 100;
  Azure Peak and Fallen Star Market rate no Core foe.

Biggest gap and fix: at Azure Peak the foe goal had no foe and no region (`_foe_region_hint` gave up in any danger-2+ region).
It now names the nearest other region that rates a Core foe ("...: hunt in Misty Forest (7 days)"; `_rated_foe_region_hint`).
The 'Win a fight' foe naming itself works at Core (same code path, Python 75 in 100).

## SIM-163 (the sim claims from the treasury; contribution at Foundation)

New: `first_hour.gd` acts on the SIM-156 line "Claim the <item> from the sect treasury ..." (it matched neither the old
"from your sect treasury" act nor any other, so the sims never took it); it calls `gs.buy_with_contribution`, the call the
treasury screen uses, and logs each claim in `FirstHour.treasury_claims`. New flag `first_hour_presses.gd --contribution`
prints contribution held at each month's end and the claims. Run: `-- 3 12 --realm=2 --join=<sect>`, seeds 1-3.

| sect | contribution by month (seed 1; seed 2 identical) | seed 3 | claims |
|---|---|---|---|
| azure_cloud_sect | 0, 70 x7, then 85 | 0, 30 x6, 240, 255 | none |
| blood_lotus_sect | 0 x5, 70 x3, then 85 | same as seed 1 | none |

Result: a Foundation member holds **70-255 contribution all year and earns about 15 a year** (a mission or two), so the
claim line never has an affordable, rank-fit gear or manual: the first gear is Azure's guard robe (650, rank 2) or Blood
Lotus's saber (1900) and robe (2000); the cheap rows are pills the card handles elsewhere. Claims before and after the act:
none, so fight odds against the card's named foe are unchanged (no balance sections move; `balance.sh --check` not needed).
The gap is income, not the act: contribution at Foundation grows ~15 a year against 650+ for the first gear row.
Follow-up: a contribution source for Foundation members (mission pay, a monthly stipend) or a cheaper first gear row.
