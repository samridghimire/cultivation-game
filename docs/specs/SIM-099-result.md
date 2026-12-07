# SIM-099 result: Misty Forest's slow first stage, and a Foundation median line

## 1. Misty Forest first stage (`first_hour_presses.gd -- 10 6 --starts=misty_forest`, seeds 1-10)
First stage day per seed: 33 for seeds 1, 5, 6, 7, 8, 9, 10; 68 (seed 2), 90 (seed 4), 150 (seed 3). Median 33, worst 150.
The slow seeds are not a card or sim fault. Traced with the new `--trace=<seed>` output (it now runs on to the first stage and
prints each attempt's odds): the card shows "You are ready to break through to Qi Refining" and the sim takes it the same week, but
the Qi Refining roll is 0.9 base, -0.10 Pseudo Root, -0.01 Fortune 9 = **0.79** for these seeds. Seed 3 failed three rolls in a row
(0.79, 0.82, 0.85; about 0.6% as a run of luck) and succeeded on the fourth at day 143-150. Each failure costs 30% of the qi
and a "Treat your injuries" injury, so every retry is another 30-35 days. Seeds 2 and 4 each failed once or twice.
Misty differs from Qingshi only because the rng stream differs: the same weak-root seeds are slow in both.

## 2. Foundation median line
`tests/sim/quiet_stretches.gd --breakdown` now prints "Foundation day (hints player): median, worst, reached n/m seeds", and the
`tools/balance.sh` time-breakdown section runs seeds 1-10 (was 1-4). Baseline refreshed (that section only):
Foundation day median 607, worst 1000, reached 8/10 seeds within the 1095-day run (target median <= 900 holds).

## Follow-ups
- Content/design option: a Pseudo-Root newcomer's first Qi Refining attempt at 0.79 and three retries at 30 days each is the whole slow tail.
  Either a gentler failure on the first attempt (qi loss 0.3 -> 0.15 or no injury for the mortal gate) or a card line suggesting a
  breakthrough aid (heart-steadying vision, a pill) before retrying would cut the worst seed from 150 to about 90 days.
