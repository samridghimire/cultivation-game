# SIM-110: three disciples who never make rank 1

Run: `sect_year.gd -- 3 1825 --ladder-report` on main at 11:38 (2026-12-11).

Findings
- Blood Lotus seed 3 now reaches rank 1 (day 489 after joining, like seeds 1 and 2): fixed by earlier work, no action.
- Still missing: azure seed 1 and pavilion seed 3 (both joined on day 55, only 5 missions, contribution ~400).
- **Cause (azure seed 1):** the outer contest was entered 3 times (days 423, 787, 1141), each time winning rounds 1 and 2 and
  losing round 3 to the player's rival (Linghu Lie; GameState._contest_foe puts a same-sect rival in the last round, SECT-044).
  The card's "your odds" used the listed foe (odds 100) while the rival fight was 0%, so no preparation advice showed and the
  hints player went in unprepared each year.
- **Fix:** `Guidance.contest_odds`, `contest_preview`, `contest_odds_hint`, `contest_prep_hint` and `note_contest_prep` take the
  `people` dict and rate the last round against the rival who will fill it. The card now shows the true odds and the
  prep advice for that fight. Test: test_contest_rival.gd `test_contest_odds_count_the_rival_round`.

Follow-ups
- Re-measure `sect_year.gd -- 3 1825 --ladder-report` and `tools/balance.sh --check` (card change; not run here, 25 min).
- Pavilion seed 3 (2-round contest, rival at 1.45 mult in round 2 listed foe) has the same shape (rounds won 3/6): confirm after re-measure.
- Rule knob if the hints player still loses: a rival two realms-or-less away is stronger than any listed foe; consider scaling `Karma.npc_enemy` for contest sparring.

## SIM-124: the ladder after SIM-110

Run: `sect_year.gd -- 3 1825 --ladder-report` on main (2026-12-11, 3 seeds per sect, after SIM-110's rival-round fix).

| sect | seed 1 rank 1 | seed 2 rank 1 | seed 3 rank 1 |
|---|---|---|---|
| azure_cloud_sect | day 393 | day 393 | day 393 (before: seed 1 never) |
| myriad_treasure_pavilion | day 212 | day 212 | day 910 (before: seed 3 never) |
| blood_lotus_sect | day 489 | day 129 | never |

SIM-110's two misses (azure seed 1, pavilion seed 3) now reach rank 1. Blood Lotus seed 3 (reached rank 1 in the SIM-110 run)
now never does, so I traced it (new flag `--week-trace`: every week's act, card line and top hints up to day 400).

Cause 1 (sim policy, fixed): from day ~165 the hints player sat idle for 100+ weeks with "Practise Iron Fist on the Techniques" on
the card, because `first_hour.gd` matched the long form " on the Techniques screen" and SIM-113's short form drops "screen". The
two matches now use " on the Techniques". (After the fix seed 1 also misses rank 1 in that sect; both misses have cause 2.)

Cause 2 (tuning, not the card): Blood Lotus seeds 1 and 3 roll poor spiritual roots (x0.54 and x0.58 against x1.03 for seed 2),
so qi/day is ~24 and Foundation comes on day 1054/1146; at the June contest (days ~160, 511, 871) the player is Qi Refining with
worst-round odds 0 in 100 (seed 3 [0, 0, 0]; seed 1 [32, 0, 0]). The idle weeks are cultivation, the card has nothing else to say.

Follow-ups: content task for a low-roots rank 1 (a Blood Lotus path to the first rank that is not the realm-gated contest, e.g. a
mission-count promotion, or an outer-contest bracket by realm); poor-roots characters may be expected to be slow, so an owner call
(DESIGN question) whether rank 1 should be reachable in 5 years at roots x0.55. `tools/balance.sh --check` not run (sim-only change).
