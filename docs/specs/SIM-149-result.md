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

## SIM-160/166 (does the bounty row pay a Foundation rogue?)

Method: `first_hour_presses.gd -- 3 12 --realm=2 --rogue --stones` at db359f59^ (before SIM-160) and at main, then a new probe
`tests/sim/bounty_income.gd -- 3 360` (a Foundation Middle rogue makes the rounds of Qingshi, Misty Forest, the marsh and the ridge,
takes the best listed bounty rated >= 50 in 100 through `FirstHour._take_best_bounty`, i.e. `GameState.take_bounty`, and meditates a week otherwise).

1. **The hints player never takes a bounty for money.** Before and after SIM-160 the stones by month are identical: 30 flat (seeds 1-3),
   +3 from a drop in two seeds. Even over 48 months (`-- 3 48 ...`) the card never prints the "Save for a Core Forming Pill ... plus the bounty board"
   line: the rogue spends ~2 years on "Reach Foundation Establishment Middle: meditate" and then the top line is "Win a fight against a
   Foundation foe" (the sim wins it and idles). So the bounty row never reaches this player's card; the money line
   fires only below ~15 stones. I added the sim act anyway (`first_hour.gd`: a "Save for ..." line naming "the bounty board" takes the best bounty
   rated >= 0.5); it fires 0 times in the 12 and 48 month runs, so no balance numbers move.
2. **Probe (360 days, 3 seeds; bounty pay only, loot from the fights is extra):**
   seed 1: 10 taken, 10 won, 1223 stones = **3.40 a day** (card estimate 2.12); seed 2: 0 taken (no bounty rated >= 50 from the rounds, estimate 0.00);
   seed 3: 8 taken, 7 won, 814 stones = **2.25 a day** (estimate 2.14). The fights add 600-1000 stones of drops on top (7.1 and 5.2 a day in all).
   The probe's numbers differ a little between runs (the fights use the global session rng), the ranges hold.
3. **The SIM-159 months estimate is in the right range:** the card's board rate (`Earnings.bounty_cooldown_rate`) is 0.6-1.0x of what the probe
   earned, inside the 2x bound where it has any rate, and 0 where the probe earned 0. No change to `bounty_cooldown_rate` or the months clause.
   The remaining gap (a Foundation rogue with 30 stones is never prompted to hunt for the Core pill) is the SIM-164/DESIGN question, not a card bug.


## SIM-173 (does the mission-board line pay for the guard robe?)

`first_hour_presses.gd -- 3 12 --realm=2 --join=<sect> --contribution`, contribution held at each month's end.

Before (35de6cac^) and after SIM-170 as landed were **identical**: the card line existed but sat below the card's two visible
hints (behind the lecture and tea lines), so the sim (which reads exactly what the card shows) never took a mission from it.
Fix (game-side, `Guidance.hints`): the work line moves to the second hint slot unless both slots are friend/urgent lines.

| sect / seed | before (12 months) | after (12 months) |
|---|---|---|
| Azure 1 | 0,70,70,70,70,70,70,70,85,85,85,85 | 0,70,70,320,710,710,710,710,725,725,725,725 |
| Azure 2 | 0,70,70,70,70,70,70,70,85,85,85,85 | 0,70,70,175,490,625,805,805,820,820,820,820 |
| Azure 3 | 0,30,30,30,30,30,30,240,255,255,255,255 | unchanged (255) |
| Blood 1, 3 | 0,0,0,0,0,70,70,70,85,85,85,85 | 0,0,0,0,0,390,630,630,645,645,645,645 |
| Blood 2 | 0,0,0,0,0,70,70,70,85,85,85,85 | 0,0,0,0,30,100,130,475,700,700,700,700 |

Contribution a year: 255-820 (Azure) and 645-700 (Blood) against SIM-163's 85, so ~3x or more (Azure 1, 2 and Blood: 8-10x).
Missions taken: 2-4 in the first six months, then the member stops (contribution plateaus).
First treasury claim: none in 12 months in either sect (`treasury claims: []`): the guard robe is a rank-2 row and the sim's
members are rank 1, and Blood Lotus's gear rows cost 1900-2000. Azure seeds 1-2 hold 650+ by month 5-6.
No price change: Azure's 650 row is reached in 4-6 months by the two seeds that work the board (the target); Blood Lotus's
rows (1900-2000) are far beyond the ~650 a year the board pays here, which is an open balance question for the planner.
Follow-ups: why Azure seed 3 and the plateau after ~month 7 stop taking missions; whether Blood Lotus gear should cost ~1000.

## SIM-178 (the member who never takes a mission)

`first_hour_presses.gd -- 3 12 --realm=2 --join=azure_cloud_sect --contribution` on current main: contribution **0,70,70,... 70 (seeds 1, 2) and 30 (seed 3)**,
i.e. nobody takes a mission any more (SIM-173's 320/710 for seeds 1-2 had regressed too).

Trace (`--week-trace`): the card is `Goal: Reach Foundation Establishment Middle: meditate, about 92 years...`, a lecture/friend line and
`Sect mission: Cull the Grey-Fang Pack`, every week. The mission line is on the card; it is the **sim's choice**: the sim acts on the card's lines in order,
and the reach goal comes first. A line acted on 3 times is retired, but after F-005d the goal's ETA text changes every week ("92 years, 3 months" ->
"91 years, 8 months"), so it never retires and the sim meditates every week forever. Later (month 4+) the mission line is replaced by the short
`Goal: Rank 2 (Core Disciple) in Azure...` line, which the sim had no handler for outside `--sect-report`.
Not game-side: the line was present, and missions were takeable (`best_mission` = cull_grey_fang_pack, no cooldown) every traced week.

Fix (tests/sim/first_hour.gd): a sect member whose card shows a `Sect mission:` or `Goal: Rank` line works that first and takes the reach goal's
meditation week only when the mission gives nothing; `Goal: Rank n` lines take the best sane mission.

| seed | before | after |
|---|---|---|
| Azure 1, 3 | 70 / 30 flat | 0,280,670,775,985,1165,1375, then flat 1375 |
| Azure 2 | 70 flat | 0,70,70,175,310,595,610, then flat 610 |

Plateau: seeds 1/3 stop at month 7 at 1375 and seed 2 at month 6 at 610 (the `Goal: Rank` line goes away once the rank's contribution is held, and no mission line
replaces it). Not traced further.
Follow-ups: (1) why the card shows no mission line once the next rank's contribution is met (the member could still earn toward treasury rows: SIM-170's line only fires below a row's price); (2) Azure seed 2 stops earning at 610 in month 6.

## SIM-172

`first_hour_presses.gd -- 2 48 --realm=2 --rogue --empty-stretches --week-trace`: after SIM-176's retuning both seeds meditate
toward Foundation Middle for the whole 48 months (384 of 384 traced weeks are `meditate_goal`, card "Goal: Reach Foundation
Establishment Middle: meditate, about 43 years ..."), so the idle week no longer occurs in the sim. A hand-built Foundation
Middle rogue with the fight goal met and 40 stones (probe, now `test_foundation_middle_fight_goal_met_still_has_acts`) shows
"Reach Core Formation: about 284 years of meditation (...), then a breakthrough (21 percent)." and "Save for a Core Forming Pill
(+25 percent): 3000 stones, you have 40 ..." at stages Middle and Late, i.e. the saving line is not suppressed above 15 stones.
No game-side change was needed; test added.

## Core Formation (SIM-167 subsection, written by SIM-182)

`first_hour_presses.gd -- 2 24 --realm=3 --week-trace`, first weeks of each seed (card line truncated by the sim):

- Seed 1 (qingshi_village, d7-d28): `meditate_goal | Goal: Reach Core Formation Middle: meditate, about 204 years, 5 months...` (top hints: goal, "Spring tasks 0/3: Land a Peach-Blossom Bream...").
- Seed 2 (qingshi_village, d7-d28): `meditate_goal | Goal: Reach Core Formation Middle: meditate, about 102 years, 1 month...` (same second hint).

The sim truncates the goal line before the parenthesised speed-up clause, so the clause text is covered by the exact-text tests
(`test_long_core_goal_names_better_qi_spot`, `..._faster_method`, `..._abode`, `..._affordable_qi_pill`). The abode and pill branches
are reached only when no better spot or method exists; both conditions already require an affordable/reachable offer, so no branch condition changed.
## SIM-185

`first_hour_presses.gd -- 3 24 --realm=3 --week-trace` (24 months, 3 seeds = 288 traced weeks per variant).
- Rogue (`--rogue`): 288/288 weeks are `meditate_goal`; card "Goal: Reach Core Formation Middle: meditate, about 204 years, 5 months ..." followed by "Spring tasks 0/3: Land a Peach-Blossom Bream at Village Pond Jetty" and further lines. Idle weeks (no actionable line at all): 0; the sim just prefers meditation.
- Azure member (`--join=azure_cloud_sect`): 221 `meditate_goal`, 37 lecture, 9 mission, 6 contest, 3 sect_report, 3 spar, 3 unseal, 3 invite, 2 home_call, 1 outing. Every `meditate_goal` card still lists "Sect mission: Sweep the Cloud Stair", a Qingshi task and a friend line, so none is idle.
- Found: the Core goal line printed an exact duration ("204 years, 5 months and 22 days"), which SIM-184 missed (`_stage_goal_text`). Now `format_duration_rough` ("about 204 years"); test added.
- Follow-up for the planner: the sim takes meditation over a listed mission/task each week at Core; not a guidance gap.

## SIM-179 (a member always has something to earn toward)
`first_hour_presses.gd -- 3 12 --realm=2 --join=azure_cloud_sect --contribution --week-trace`. All three seeds are Inner Disciples
(rank 1: the next rank, Core Disciple, needs 2000 contribution + Foundation + the Pavilion Warden trial). Plateaus were 1375 / 610 / 1375.
First week after the plateau (seed 1, d230, balance 1375): the card was "Goal: Reach Foundation Establishment Middle ..." + "At this pace
you die before Core" + the Core Disciple rank goal; no mission line, because `_treasury_goal` found every row of rank 0-1 affordable.
Seed 2 (610) is the same with balance 610: its mission line was there but the sim never took it (below).

Two causes: (1) game: `_treasury_goal` ignored rows above the member's rank; (2) sim: `tries` retired a mission line after 3 takes,
but mission lines carry only the mission name and recur monthly, so every board mission was retired by month 6-7.
Fixes: `sect_work_hint` now falls back to the cheapest unaffordable row of the lowest higher rank, "(Rank n)" tagged ("Core Forming Pill (Rank 2) at 3200");
`sect_rank_goal_hint` says "Sect: reach <realm> for Rank n (<name>)" when the contribution is met but the realm is short (contest ranks keep their contest lines);
(c) already exists as SIM-156's `sect_treasury_hint`. The sim no longer retires a taken mission line.

| contribution by month 1..12 | before | after |
|---|---|---|
| seed 1 | 280, 670, 775, 985, 1165, 1375, 1375 ... 1375 | 565, 805, 805, 1120, 1255, 1495, 1810, 2020, 2125, 2650, 2785 |
| seed 2 | 70, 70, 175, 310, 595, 610 ... 610 | 70, 70, 175, 310, 595, 610, 745, 850, 985, 1120, 1270 |
| seed 3 | 280, 670, 775, 985, 1165, 1375 ... 1375 | 565, 805, 805, 1300, 1540, 1855, 2200, 2335, 2470, 2605, 2965 |

## SIM-187 (SIM-194): what the season-beast hint changes

`first_hour_presses.gd -- 10 12 --pelts` (new flag: one PELTS line per seed with fights won/lost/fled, injuries, stones and pelts held at month 12), run at df9a0be4^ (e7bc5055) and df9a0be4, seeds 1-10, 12 months, hints player:

| Commit | Alive | Fights won / lost / fled | Injuries | Stones, sum of 10 seeds | Pelts held, sum |
|---|---|---|---|---|---|
| df9a0be4^ | 10/10 | 52 / 5 / 0 | 0 | 352 | 39 |
| df9a0be4 | 10/10 | 52 / 5 / 0 | 0 | 352 | 39 |

The two outputs are line-for-line identical: the hints player's first-year choices do not change with the "Easy fight: ... double pelts this <season>" wording, so the hint costs no deaths or injuries (0 of 10 either way) and also earns nothing measurable in the sim. A human who reads the line may still take the fight; the sim player already fought whichever beast its chances listed. Follow-up: none for safety; if the owner wants the season beast to be a real income lever, the sim needs a policy that prefers it (not built).

## SIM-202: a policy that takes the season beast

`first_hour_presses.gd -- 10 12 --pelts --season-hunt` (new flag: every week the hints player fights each in-season roamer standing in its region when its win chance is 0.7+), seeds 1-10, 12 months, against the same command without the flag:

| Policy | Alive | Fights won / lost | Injuries | Stones, sum of 10 seeds | Pelts held, sum |
|---|---|---|---|---|---|
| default | 10/10 | 60 / 4 | 0 | 442 | 40 |
| --season-hunt | 10/10 | 144 / 6 | 0 | 704 | 109 |

Taking the season roamer every week lifts month-12 stones by 59% (442 -> 704) and pelts held 2.7x, with no deaths or injuries (6 lost fights vs 4). Seeds that were broke stay broke (seeds 4, 5, 8: 6/4/4 stones), so it helps most where fights are already reachable. Doubling is part of the spoils, so stones come mostly from the extra fights, not only the 2x.

