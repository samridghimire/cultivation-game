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
