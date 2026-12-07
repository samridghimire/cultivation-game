# SIM-098 result: the long injury

Measured with `sect_year.gd -- 3 1825 --injury-report` (new flags `--injury-report`, `--injury-trace`).

## Findings (3 seeds x 3 sects, 5 years)
- Long stretches: an early Qi Deviation (day ~23, 5-28 stones vs an 80-stone clinic; waited 155-295 days in 4 of 9 runs)
  and late Meridian Rupture (450 stones, purse 12-244) / Damaged Meridians (250 stones, purse 3), several still open at day 1825.
- Sect shops sell no cure for Meridian Rupture or Damaged Meridians; Azure's shop sells only the Qi Deviation pill (100 contribution).
- Trace (azure seed 1): with 5 stones the card's "Treat your injuries" line is unreachable, the sim has no other line and idles for weeks
  instead of earning stones.

## Fix landed
- Guidance: when the named clinic costs more than the purse the line now also says "Or rest: healed in N." ([REVIEW] reworded: it may be several injuries) (test in test_guidance.gd).

## Follow-ups
- Sim policy: when the injury cure is out of reach and nothing else is on the card, do paid work/missions to earn the clinic price.
- Content: Meridian Rupture (450) and Damaged Meridians (250) cost more than a mid-game disciple holds; consider a treasury pill or a lower price.
