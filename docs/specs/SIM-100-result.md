# SIM-100 result: why Myriad Pavilion disciples reach Foundation late

Command: `tools/godot.sh --headless --path . -s res://tests/sim/sect_year.gd -- 3 1825 --foundation-report --sects=azure_cloud_sect,myriad_treasure_pavilion`
(the new `--foundation-report` flag prints, per seed, the weeks spent per activity and region before Foundation and the qi multipliers at day 1825).

| sect / seed | first Foundation week (day) | weeks before it | roots x | injury x (end) | hall density x sect bonus | qi/day at end |
|---|---|---|---|---|---|---|
| Azure s1 | 1343 | 197 (158 idle) | 0.54 | 1.00 | 2.5 x 1.5 = 3.75 | 23.5 (Foundation) |
| Azure s2 | 560 | 66 | 1.03 | 0.50 | 3.75 | 23.6 |
| Azure s3 | 851 | 112 | 0.58 | 0.50 | 3.75 | 12.6 |
| Pavilion s1 | never (Qi Refining 9th layer, 2318 qi to the bottleneck) | 237 (84 idle, 69 missions, 62 "prepare") | 0.54 | 1.00 | 1.1 x 1.2 = 1.32 | 5.9 |
| Pavilion s2 | 927 | 118 | 1.03 | 1.00 | 1.32 | 47.1 |
| Pavilion s3 | never (at the Qi Refining bottleneck, 411 qi to go) | 232 (203 idle) | 0.58 | 0.50 | 1.32 | 3.2 |

## Cause
Where the disciple sits and meditates. The Azure hall (`azure_peak`) has `qi_density` 2.5 and the sect bonus is x1.5, so x3.75 in total.
The Pavilion hall is the market (`fallen_star_market`, density 1.1) with a bonus of x1.2: x1.32, 2.8 times slower. The hints player stays at the hall
(Pavilion: 202-221 of 237 weeks in `fallen_star_market`; it never takes the far-qi offer to `misty_forest` 1.5 or `myriad_peaks_ridge` 4.0),
and the two low-roots seeds (x0.54-0.58) at x1.32 gather 3-6 qi/day against the 900-1500 qi each Qi Refining layer needs.
It is not the Foundation pill (treasury cost and contribution are fine: 4000+ contribution), not duty/missions and not injury: Pavilion s1 had injury x1.00.
Pavilion s2 (roots x1.03) shows the sect can reach Foundation (day 927 vs Azure s2 560).

## Proposed fix (needs a design decision, no data changed here)
Either (a) raise `myriad_treasure_pavilion.cultivation_bonus` 1.2 -> 1.6 (x1.33: roots-0.55 seeds then gather ~8 qi/day at the hall), or (b) give the Pavilion
a hall chamber: a sect field that lifts the qi density of the home region for members (Pavilion vault, ~x2), keeping the market itself mundane. (b) is truer to
the setting, (a) is one number. Re-run this command after either; target: the three Pavilion seeds reach Foundation by day ~1100.
A card follow-up: when the hall density is below a reachable region's by 2x or more, the card could mention "meditate at <region>" (the hints player does take the offer only when it saves 14+ days net).
