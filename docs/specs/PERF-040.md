# PERF-040: The card under 10 ms

Role: systems. Reference: none, performance.

## Why
PERF-039 cached the best-buy scan, but `tests/sim/hint_cost.gd` (QR5, 400 stones) still measures `Guidance.hints()` at
18.6-67.8 ms per call (Fallen Star 67.8, Azure Peak 27.0, Qingshi 22.7). The HUD card rebuilds on many signals, so a
60+ ms call is a visible hitch in the busiest region. PERF-039 measured ~10 ms at 10 stones and ~12 ms more from
stone-gated lines; the cached best-buy itself is 0.36 ms and `_route_day_map` 0.06 ms.

## What to do
1. **Profile per line.** Extend `tests/sim/hint_cost.gd` with a `--lines` flag that times each line builder `hints()`
   calls (wrap the calls in a small timing helper used only when a static `Guidance.profile` dict is non-null, so the
   normal path pays nothing). Paste the top 10 builders per region (Fallen Star and Qingshi at least) in the commit.
2. **Fix the top costs.** For each builder over ~2 ms: cache it like PERF-039 (one-entry cache keyed on data, region,
   day, season and the character hash; return copies), hoist repeated scans of `data.items`/merchants/places out of loops,
   or gate it behind the cheap condition that decides whether its line can show at all (check the gate before the scan).
   Do not change any line's text or order.
3. **Equal output test.** For the six regions x two purses (10 and 400 stones) x two realms (Mortal, QR5), `hints()` returns
   exactly the same lines before and after a cache hit, and a change to the character (stones spent, an item added, a
   day passing) changes the cached result where it should (test at least stones and day).

## Acceptance
Per-call time in the commit message before -> after for all six regions; target under 10 ms everywhere at 400 stones
(if one region stays over, name the builder under Follow-ups). `tools/test.sh` passes. No balance run needed (no numbers
change).
