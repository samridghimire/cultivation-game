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
