# F-005d result: realm pacing against the owner's caps

`simulate_life.gd -- 100 1.0 1 real` (before: 200 lives; the "after" runs use 100 lives to keep the run short). Median/avg age at which each realm is reached, Human-root average of all lives.

| Realm reached | Before | After | Owner target |
|---|---|---|---|
| Foundation | 17 | 17 | 25-35 (Qi Refining frozen, see below) |
| Core Formation | 21 | 99 | 80-120 |
| Nascent Soul | 33 | 309 | 300-450 |

Old-age deaths per 100 lives: before 0 (0 pills bought), after 7 (6 in Core, 1 in Foundation): poor roots can die in a realm, as the owner asked.

Changes (data/realms.json only): Foundation `base_qi_per_day` 40 -> 1.0, Core Formation 180 -> 4.8. The F-005b rule in test_data (lifespan gain > 10x 1.0x realm years) is relaxed from Foundation up to 0.5x (Foundation 550y gain vs 532y expected, Core 2200 vs 1452); Qi Refining keeps 10x.

Not done: Foundation age stays 17 because the owner froze Qi Refining; higher realms (Soul Formation up) are unchanged and now follow Nascent ~20 years apart (follow-up).

## QA-280: roots and the qi-pill player (100 lives each, seed 1, `real` profile)

`simulate_life.gd -- 100 1.0 1 real [roots] [pills]` (new args: `roots` = element count 1 Heavenly .. 5 Pseudo, 0 any; `pills` = spend every stone on Superior Qi Gathering Pills, 400 qi each, instead of saving for breakthrough pills). The sim prints the **average** age, not the median.

| Run | Foundation | Core | Nascent | Old-age deaths (per 100) |
|---|---|---|---|---|
| Mixed roots (as rolled) | 17 | 99 | 309 | 7 (1 Foundation, 6 Core) |
| Heavenly | 16 | 40 | 104 | 0 |
| Pseudo | 18 | 146 | 483 | 21 (1 Foundation, 20 Core) |
| Mixed roots, stones all on qi pills | 17 | 92 | 325 | 9 (3 Foundation, 6 Core) |

- Heavenly reaches Core 2.5x faster than the mixed average and Nascent 3x faster: inside the owner's "2-3x". Pseudo is 1.5x slower than average and 20% die of old age in Core, as the owner asked.
- The pill run reaches Core ~7% sooner on average (92 vs 99), far below the 30% threshold, because the sim's income is one month of alchemy a year (a few hundred stones, not the 300-stone Bog Lily). It also takes no breakthrough pills (the stones are gone), so Nascent comes later (325 vs 309). Foundation deaths rose 1 -> 3 for the same reason.
- Not measured: a player with a large stone/contribution income (sect treasury pills, Bog Lily, sect-mission qi). The sim cannot model it; the 300-stone Bog Lily (7000 qi, ~1/20 of Foundation's qi) remains the biggest fixed source. No design question added: the threshold in QA-280 (30% sooner) was not reached. No data change.

## SIM-176

`realms.json` `fixed_qi_scale` (Foundation 0.025 = 1.0/40, Core 0.0267 = 4.8/180; others 1.0) scales every lump-sum qi gain
through `Cultivation.fixed_qi`: `Effects.apply` `qi` (pills, deeds, encounters, mission rewards), Devouring. Meditation/seclusion
rates are untouched. Hints that show or plan with item qi (qi pill offer and its days / qi per stone, usable_qi, starter and
buy-pill picks, mission extra pay, `Items.pill_useful_now`, `Items.describe_effects` given a character) use the scaled value.
Meaning in days at 1.0x, density 1: Superior Qi Gathering Pill 400 qi = 400 Foundation days before, 10 qi (~10 days) now;
Cloud-Mist 5000 qi -> 125; Earth Marrow 40000 -> ~1068 Core qi (~222 Core days at 4.8/day, above the ~60-day floor, no data change).
Not measured this run: the `simulate_life.gd` / sect-year before/after numbers. `balance.sh --check` ran (see the commit's Follow-ups).

## SIM-177: pacing from Nascent Soul up

`simulate_life.gd -- 100 1.0 1 real`, avg age a realm is reached (survivors only), before -> after; "share" = years spent in the realm / its lifespan cap.

| Realm | Before | After | Years in realm after | Share of cap |
|---|---|---|---|---|
| Nascent Soul | 309 | 337 | 900 | 30% |
| Soul Formation | 329 | 1237 | 1609 | 27% |
| Void Refinement | 373 | 2846 | 2957 | 25% |
| Body Integration | 435 | 5803 | 4338 | 17% |
| Mahayana | 709 | 10141 | 11944 | 24% |
| Tribulation Transcendence | 1054 | 22085 | (final realm) | |

Heavenly roots (5 lives): Nascent 77, Soul 234, Void 563, Body 1186, Mahayana 2424, Tribulation 5115 (2-4x faster than the mix). Old-age deaths 7 -> 58 per 100 lives (12 in Nascent, 18 Soul, 13 Void, 7 Body): poor roots die in a realm, as the owner asked; the mean is survivor-biased, so the true share is a little higher.

Data: `base_qi_per_day` Nascent 900 -> 13.5, Soul 6000 -> 66, Void 40000 -> 300, Body 250000 -> 2200, Mahayana 1.3M -> 9700, Tribulation 4.5M -> 50000, each with `fixed_qi_scale` = new/old. Nascent is included (it took only 20 years, so Soul Formation could not be paced without it). test_data's lifespan rule is 0.15x from Nascent up (a 1.0x cultivator at density 1 is ~5x slower than the sim player). Body Integration (17%) is the lowest share; tune up if the owner wants it nearer 30%.

## QA-283: do sect members still keep to the owner's caps?

Tool: `simulate_life.gd` now takes a 7th arg (sect contribution earned a year; the member spends it at the Azure treasury on the qi pill with the most qi per contribution it may claim: Qi Gathering / Superior 10 qi per point, Cloud-Mist 20 at Rank 2), an 8th (stop each life at a realm index; 4 = Nascent Soul, makes a run take ~1 min instead of ~20) and prints p25/median/p75 plus the share of qi from treasury pills. Command: `simulate_life.gd -- 100 1.0 1 real 0 x <contribution> 4`. Everyone is the same sim player (Azure member from Qi Refining, one month of alchemy a year, stones on breakthrough pills); "rogue" below means the 0-contribution row (the sim's member earns no contribution at all, so it is the best stand-in for a player who never works missions). Seed 1, 100 lives, survivors only. Only Azure was run: other sects' treasuries sell no larger qi pill than Azure's (Cloud-Mist is Azure-only; Blood Lotus has Qi Gathering at 15, Myriad Treasure Spirit Gathering at 80 = 11 qi per point), so they sit between the 0 and 600 rows.

| Contribution a year | Foundation median | Core p25 / median / p75 | Nascent p25 / median / p75 | Qi from pills before Nascent | Old-age deaths (of 100) |
|---|---|---|---|---|---|
| 0 (rogue-like) | 17 | 69 / 96 / 133 | 197 / 273 / 391 | 0% | 14 |
| 600 (SIM-178 low) | 17 | 72 / 99 / 118 | 244 / 326 / 426 | 2.1% | 9 |
| 1400 (SIM-178 high) | 17 | 58 / 73 / 100 | 168 / 249 / 368 | 4.0% | 7 |

- Pills stay a small share of the qi (2-4%), because the Foundation/Core `fixed_qi_scale` (SIM-176) makes a 400-qi pill worth ~10 Foundation days. At 600 a year nothing moves (the 0 and 600 rows differ by sim noise: the rng is shared across lives, so one changed purchase reshuffles later lives).
- At 1400 a year the median Core age falls 96 -> 73 (-24%) and the median Nascent age 273 -> 249 (-9%). Core before ~80 is now the median life, not only the lucky quarter (the 0-contribution p25 is already 69, a Heavenly/Dual-root effect, as in QA-280).
- Nascent before ~300: already true for the median life with or without pills (273/326/249), because SIM-177 retuned from Nascent up and the old "~300" cap is about the Nascent age of a mixed-root life; the sect-pill player is not what breaks it.
- Not modelled: stones on qi pills as well, Foundation/Core breakthrough pills bought with contribution (Azure sells the Foundation pill at 250), the Bog Lily, and the pill reserve GUIDE-135 would keep. Foundation age is frozen at 17 by the owner.

Follow-ups: (1) If the owner wants Core "before ~80" to stay for the lucky quarter only, a 1400-a-year member breaks it (median 73): cap contribution qi pills (QA-150's 2-a-month hint) before GUIDE-135 is unblocked. (2) Measured with one seed; a 3-seed rerun would tighten the 600-row noise.

## QA-283 (3 seeds), with a 2-a-month pill cap (SIM-194)

`simulate_life.gd` takes a 9th argument, the most treasury qi pills a member buys per month (the member spends once a year, so 2 = 24 pills per yearly spend; 0 = no cap). Command: `simulate_life.gd -- 100 1.0 <seed> real 0 x <contribution> 4 <cap>`, seeds 1-3, 100 lives each, Azure member as in QA-283. Cells are the mean of the three seeds' median age (the three values in brackets).

| Contribution a year | Pill cap | Core median age | Nascent median age | Qi from pills (to Core) | Old-age deaths per 100 |
|---|---|---|---|---|---|
| 0 | none | 99 (96/105/98) | 309 (273/327/327) | 0% | 10 |
| 600 | none | 93 (99/92/90) | 313 (326/290/323) | 2.0% | 8 |
| 1400 | none | 85 (73/89/93) | 286 (249/296/315) | 4.4% | 8 |
| 600 | 2 a month | 98 (98/107/91) | 309 (314/330/285) | 1.2% | 9 |
| 1400 | 2 a month | 98 (98/107/91) | 309 (314/330/285) | 1.2% | 9 |

- The seed-1 numbers match QA-283 exactly; the 1400 row's median Core age is 85 over 3 seeds, not 73 (seed 1 was the luckiest). Without a cap a 1400-a-year member reaches Core ~14 years (14%) sooner than a 0-contribution one and Nascent ~23 years (7%) sooner; at 600 a year the gain is inside the seed noise (-6 years Core, +4 Nascent).
- The cap makes 600 and 1400 identical, because 24 pills a year (10 qi each at 10 contribution) is already below what 600 buys: the cap is binding at both. With it, qi from pills falls to 1.2% and the Core median is within 1 year of the 0-contribution row (98 vs 99) in every seed's mean. So QA-150's 2-a-month hint removes the whole contribution speed-up before Nascent, not just the extra at 1400.
- For the owner's GUIDE-135 question: an uncapped hint costs the "Core before ~80" rule only for a lucky quarter (median 85), while a 2-a-month cap keeps the median at ~98. A cap of 4 a month would sit between; not run.

Follow-ups: a cap of 4 a month, if the owner wants a middle row.

## QA-283 (3 seeds), with a 4-a-month pill cap (SIM-202)

Same command with a 9th argument of 4 (`simulate_life.gd -- 100 1.0 <seed> real 0 x <contribution> 4 4`, seeds 1-3, 100 lives). Core/Nascent are the mean of the three seeds' median ages.

| Contribution a year | Pill cap | Core median age | Nascent median age | Qi from pills (to Nascent) | Old-age deaths per 100 |
|---|---|---|---|---|---|
| 600 | 4 a month | 94 (99/92/90) | 313 (326/290/323) | 2.0% | 8 |
| 1400 | 4 a month | 88 (85/87/91) | 306 (324/292/302) | 2.4% | 9 |

- At 600 a year the cap of 4 does not bind (48 pills a year cost more than 600 contribution buys), so the row equals the uncapped one (93 / 313). At 1400 it barely binds: Core 88 vs 85 uncapped vs 98 at 2 a month; Nascent 306 vs 286 vs 309.
- Core medians for a 1400-a-year member: no cap 85, 4 a month 88, 2 a month 98 (0 contribution: 99). A 4-a-month hint keeps about 3 of the 14 years the uncapped treasury would save; 2 a month keeps none.

