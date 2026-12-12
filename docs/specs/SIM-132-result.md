# SIM-132: the third season (days 175-275), default Azure Cloud joiner

Run: `first_hour_presses.gd -- 10 10 --empty-stretches --days=175-275` (second arg = sim months; stretches past day ~273 end the run).
`--empty-stretches` now also prints each seed's idle card (`idle card xN`) for the default joiner, not only `--rogue`/`--sect`.

## Finding
Before: 2-3 stretches of 7-60 days per seed, almost all `(idle)`, with the card showing
`Goal: Rise to Inner Disciple: Win the outer-sect contest (March)` / `Practise Rippling Moon Sword Art on` / `Lecture at the Azure Cloud Hall: this`.
Top cause (a sim act, as in SIM-128): the card's short form is `Practise <style> on` (cut at SHORT_HINT_CHARS), but the hints player
matched only `... on the Techniques screen`, so it never practised after day 120 (SIM-042's throttle was not the cause). Fixed in
`tests/sim/first_hour.gd` (`_is_practise_line`, unit-tested); the practise throttle is now 7 days (a real player can practise weekly).
After: seeds 5 and 6 practise in days 175-190; stretches remain, shorter, mostly where nothing on the card is actionable.

## Remaining (7+ day stretches after the fix)
| seeds | days | card |
|---|---|---|
| 1-10 | ~214-273, 14-45 days | contest-countdown goal + `Lecture at the Azure Cloud Hall` (attended this month) + `Floor N of the Verdant Remnant` / `Bai Qingwu would join the Azure Cloud Sect` (sim does not act) |
| 5,6 | 182-259 | `Claim Manual: Flowing Water Sutra from the treasury (N/N)` goal: contribution short, no mission line |

## Follow-ups
- No actionable sect line for an outer disciple waiting for the March contest (same as SIM-128): a mission/contribution line when the treasury goal is short.
- `Bai Qingwu would join the Azure Cloud Sect` is on the idle card and the sim never acts on it (invite flow?).
