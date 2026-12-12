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

## SIM-135: the hints player trains for the contest (days 90-300, `-- 10 10 --empty-stretches --days=90-300`)
Cause: three dispatcher gaps. (1) The short card form `Mission: <name> (+N ...)` has no lowercase "mission", so it missed the mission
branch; the long `Sect mission: ...` form was only reached through the generic best-mission branch. (2) `Spar with X here to train for the
contest` reached the first-spar branch, whose `_follow_spar_hint` only knows `<Name> (...) here would spar with you`, so it never sparred.
(3) `Train for the contest: meditate at ...` and `Floor N of the <realm>: ...` had no branch at all.
Fix (sim only, `tests/sim/first_hour.gd`): unit-tested matchers `training_mission_name`, `training_spar_name`, `training_meditate_target`,
`floor_line_realm`; the mission branch takes the named mission (long, short or cut form), the spar branch spars the named partner,
the meditate branch walks to the named region and cultivates 7 days ("train"), the floor branch delves one floor at most once a week ("delve").

| | stretches | of which 14+ days | seeds with a 14+ stretch |
|---|---|---|---|
| before | 44 | 32 | 10/10 |
| after | 52 | 33 | 10/10 |

Target (no 14+ day idle stretch for 8/10 seeds) is still **unmet**. The training lines are now acted on (stretches fill with `spar`, and the
days-90-300 acts change from `(idle)`), but those acts count as "nothing new", and the idle cards no longer show a training line at all:
they show `Home (Nd): hunt N Wild Boar (Weak)` / `Home to Qingshi (Nd): Winter: Ice Perch` (season tasks, the sim has no card branch
for the short `Home ... : <item>` form), `Bai Qingwu would join the Azure Cloud Sect`, `Lecture at the Azure Cloud Hall: this`, and for seeds 5-6
`Claim Manual: Flowing Water Sutra from the treasury (N/N)` + `Your sect duty is N / N contribution`.

Follow-ups: a sim act for the `Home (Nd): hunt N <beast>` and `Home to Qingshi (Nd): <season item>` card forms; `would join the Azure Cloud Sect`
(invite flow); judge the 14+ target on "no new thing and no act" rather than "no new thing".
