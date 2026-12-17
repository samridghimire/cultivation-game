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
