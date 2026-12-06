# SIM-092 result: why seed 4 climbs slowly

Measured on main (2026-12-06) with `simulate_first_hour.gd -- --firsts 4 36 --window-trace --window=0-1100`. Measurement only; no code change.

| | seed 1 | seed 2 | seed 3 | seed 4 |
|---|---|---|---|---|
| Qi Refining 5 day | 319 | 379 | 215 | 602 |
| first Foundation attempt | 697 | 703 | 845 | 1300 |
| season walks (count / days, days 0-1100) | 8 / 321 | 13 / 508 | 11 / 380 | 11 / 451 |
| spiritual roots (purity) | wood 85, fire 86, earth 62, water 32, metal 24 | fire 99, water 89, wood 64, metal 63 | water 95, fire 95, metal 64, earth 33, wood 40 | metal 81, fire 75, earth 41, water 32, wood 26 |

Findings:
- Seed 4 stays in Azure Peak (qi density 2.5) the whole window; it never meditates in a thin region (Qingshi 1.0, Misty Forest 1.5).
- Its season-walk time matches seeds 1-3, so travel does not explain the gap.
- Seed 4 has the weakest roots (no root above 81, lowest total), so the cause is the seed roll, not a sim-policy or Guidance bug. No fix made.

Follow-ups: Myriad Peaks Ridge has density 4.0 against Azure Peak's 2.5. Check whether the card's `pace_region` ever sends a weak-root disciple there, and whether it should. Seed 4 also shows about 33 idle weeks after day 856 at Azure Peak; look at what the card shows then.
