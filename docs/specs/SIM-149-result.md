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
