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
