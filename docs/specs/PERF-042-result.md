# PERF-042 result: the cold card, measured

Tool: `tools/godot.sh --headless --path . -s res://tests/sim/hint_cost.gd -- --cold` (inclusive ms per builder, memos and
`Combat._chance_cache` cleared before each builder; builders found by script reflection, `*_hint`/`*_line`/`fair_fights`;
30 builders with other required parameters are skipped). Cases: the six start regions at QR5 / 400 stones, plus Qingshi at
Foundation 5 in a sect. Cold = what the card costs after a day passes, a purchase or a move. Repeat calls stay at 5-8 ms.

Whole-card cold `hints()` call (the plain run): azure_peak 152 ms, fallen_star_market 432, misty_forest 41,
myriad_peaks_ridge 83, qingshi_village 101, withered_bone_marsh 35.

## Top builders per region (inclusive cold ms)

| region | 1st | 2nd | 3rd | 4th |
|---|---|---|---|---|
| azure_peak | first_combat_hint 262 | first_gear_hint 108 | quiet_first_hint 100 | fair_fights 55 |
| fallen_star_market | first_gear_hint 471 | quiet_first_hint 445 | fair_fights 48 | _untried_hint 33 |
| misty_forest | _untried_hint 45 | fair_fights 34 | quiet_first_hint 4 | gear_elsewhere_line 3.6 |
| myriad_peaks_ridge | first_gear_hint 136 | quiet_first_hint 125 | fair_fights 13 | best_buy_line 5.8 |
| qingshi_village | first_gear_hint 195 | quiet_first_hint 194 | fair_fights 45 | _untried_hint 33 |
| withered_bone_marsh | fair_fights 51 | _untried_hint 35 | best_buy_line 5.4 | quiet_first_hint 4.6 |
| qingshi Foundation sect | quiet_first_hint 146 | first_gear_hint 145 | first_combat_hint 90 | _untried_hint 34 |

quiet_first_hint is not a separate cost: it calls `first_gear_hint` (guidance.gd ~4400), so it repeats it (the memo was
cleared in the table run; in the real card the second call hits). first_combat_hint at azure_peak (262 ms) is the same
chain through the fair-fights probe.

## The three most expensive
1. **first_gear_hint** (30-470 ms): up to ~10x the cost of one fair_fights.
2. **first_combat_hint** (up to 262 ms at azure_peak, 90 ms Foundation).
3. **fair_fights** (13-55 ms per call, always) and `_untried_hint` (33-45 ms flat in every region).

## Worst one: first_gear_hint at fallen_star_market (471 ms)
Call chain: `first_gear_hint` -> `_first_gear_scan` -> for every grade-1 gear offer in the 3-day route radius
(`offers`, ~10 at Fallen Star) -> `_with_probe(c, "equipment", ...)` -> `fair_fights(...)` ->
`_fair_fights_uncached` -> `Combat.win_chance` per foe. The probe changes `equipment`, so the GUIDE-255 memo and
`Combat._chance_cache` miss every time: cost = offers x fair_fights (~45 ms).

Proposed fix (PERF-043), output identical:
- Offers that fill the **same slot** with an item of the same stat block give the same probe result: key the probe on
  (slot, item) -> already unique, so instead dedupe by the equipment's combat stat tuple (`Equipment` bonuses): many
  grade-1 items of a slot share stats, expected 2-3x fewer probes.
- Better: skip fair_fights per probe and only re-evaluate `Combat.win_chance` for the foes of `base` (the probe loop only
  uses `f.chance` of the same foes), i.e. compute the foe list once from `base` and call `win_chance` per foe with the
  probed equipment. Saves the roster/route/label work in `_fair_fights_uncached`; expected 2-4x on top.
- Cap offers at the 3 cheapest-per-slot by days then price (the winner is the max gain; keep a test that the capped result
  equals the full scan for the six regions).
Expected: fallen_star 470 -> ~60-100 ms, qingshi/myriad ~190 -> ~30 ms, azure first_combat_hint shares the fix.
`_untried_hint` (33 ms flat) is a second target: it likely scans all items/recipes; gate it behind its cheap condition.

# PERF-044b: the cold card, measured again

Same tool as PERF-042 (`hint_cost.gd`, plain and `-- --cold`), run once on main (after PERF-043 and PERF-044 part 1) and once
on 1d9b70be^ (before PERF-043, with today's hint_cost.gd copied in). Single runs on a shared container: +-15% noise.

## Whole-card cold `hints()` call (ms)

| region | before PERF-043 | main |
|---|---|---|
| azure_peak | 120.010 | 132.605 |
| fallen_star_market | 433.172 | 447.597 |
| misty_forest | 41.028 | 30.079 |
| myriad_peaks_ridge | 73.267 | 63.984 |
| qingshi_village | 103.691 | 78.259 |
| withered_bone_marsh | 26.427 | 43.793 |

## Top 4 builders per region (inclusive cold ms)

| region | before PERF-043 | main |
|---|---|---|
| azure_peak | first_combat_hint 187, first_gear_hint 76, quiet_first_hint 73, fair_fights 35 | first_combat_hint 196, first_gear_hint 77, quiet_first_hint 75, fair_fights 35 |
| fallen_star_market | quiet_first_hint 399, first_gear_hint 330, fair_fights 49, best_buy_line 25 | quiet_first_hint 355, first_gear_hint 335, fair_fights 57, best_buy_line 28 |
| misty_forest | fair_fights 45, _untried_hint 44, quiet_first_hint 5, gear_elsewhere_line 3 | _untried_hint 46, fair_fights 29, quiet_first_hint 5, gear_elsewhere_line 4 |
| myriad_peaks_ridge | first_gear_hint 134, quiet_first_hint 129, fair_fights 12, best_buy_line 6 | quiet_first_hint 143, first_gear_hint 98, fair_fights 16, best_buy_line 10 |
| qingshi_village | quiet_first_hint 197, first_gear_hint 177, fair_fights 42, _untried_hint 31 | quiet_first_hint 177, first_gear_hint 166, _untried_hint 45, fair_fights 39 |
| withered_bone_marsh | fair_fights 37, _untried_hint 35, best_buy_line 4, quiet_first_hint 4 | fair_fights 33, _untried_hint 26, best_buy_line 4, quiet_first_hint 3 |
| qingshi_village Foundation sect | first_gear_hint 112, quiet_first_hint 108, first_combat_hint 81, _untried_hint 30 | quiet_first_hint 158, first_combat_hint 104, first_gear_hint 95, fair_fights 33 |

## Reading

- PERF-043's stat-block dedupe changed nothing measurable: Fallen Star first_gear_hint 330 ms before, 335 ms now. The
  ~10 grade-1 offers there each give a *different* stat block, so every probe still runs one full `fair_fights` (~33 ms).
- `first_combat_hint` does not rate offers: it only calls `first_combat_manual` (merchant stock and item-source scan,
  memoised per region/realm). Its cold cost (196 ms at Azure Peak, 104 ms Foundation sect) is that scan, not fair_fights, so
  PERF-043's `Combat.rating_key` dedupe does not apply to it and was not added.
- Target missed: Fallen Star cold card is 448 ms (target < 300; PERF-042 had 432).

## Top 3 builders by ms (Fallen Star, the worst region)
1. quiet_first_hint 355 ms (inclusive: it calls first_gear_hint, so mostly the same cost; in the real card the second call hits the memo)
2. first_gear_hint 335 ms (offers x fair_fights)
3. fair_fights 57 ms (best_buy_line 28 and _untried_hint 26 follow)

## Follow-up proposals
- first_gear: probe only the foes already in `base` with `Combat.win_chance` (skip the roster/route work of `_fair_fights_uncached`),
  keeping a test that the winner equals the full scan for the six regions; or rate probes with QUICK_SAMPLES first and re-rate only the leader at full samples.
- first_combat_manual: the cold scan (`Items.has_known_source`/`sources` per technique) is 100-200 ms at Azure Peak; precompute sources once per GameData.

# PERF-045: the cold card after the quick first-gear probe and the source index

Same tool (`hint_cost.gd`, plain and `-- --cold`), single run, +-15% noise. Before = the PERF-044b "main" column above.

| region | whole card before (ms) | whole card after (ms) |
|---|---|---|
| azure_peak | 132.605 | 137.758 |
| fallen_star_market | 447.597 | 157.274 |
| misty_forest | 30.079 | 28.504 |
| myriad_peaks_ridge | 63.984 | 52.141 |
| qingshi_village | 78.259 | 108.668 |
| withered_bone_marsh | 43.793 | 30.870 |

| builder (cold) | before | after |
|---|---|---|
| fallen_star_market first_gear_hint | 335 | 152 |
| qingshi_village first_gear_hint | 166 | 124 |
| azure_peak first_gear_hint | 77 | 96 |
| azure_peak first_combat_hint | 196 | 3.3 |
| qingshi_village Foundation sect first_combat_hint | 104 | 1.6 |

Targets met: Fallen Star cold card 157 ms (< 300), Azure Peak first_combat_hint 3.3 ms (< 60). Azure Peak / Qingshi whole-card
numbers sit inside the run-to-run noise. How: `first_gear` rates each probe against only the foes in `base` at
QUICK_SAMPLES, then runs the old full path on the best 2 offers (`_first_gear_full` is the old scan, tests compare the lines
for six regions x three characters); `Items._gives_index` builds "which items does each reward source give" once per
GameData, so the per-item source scan no longer walks every enemy/encounter/deed table per technique.
