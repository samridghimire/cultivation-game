# SIM-195 result: a played Foundation member vs `typical_player`

Tool: `first_hour_presses.gd -- <seeds> <months> --foundation-snapshot` (a SNAP block per seed at the first Foundation
stage; the seed then ends). Run here: 2 seeds x 48 months only (usage budget); rerun with more seeds for a median.
Odds are `Combat.win_chance` in 100 (the bounty board's function) vs gaunt_blood_wolf / roadside_rogue_cultivator /
stone_hide_boar_king / sword_madman / fading_yin_ghost / iron_horn_rhino.

| row | attrs | hp | atk | def | gear | arts | odds |
|---|---|---|---|---|---|---|---|
| seed 1 (day 1043, Azure, 764 stones) | 53 | 578 | 196 | 85 | -/iron_scale_armor | rippling_moon_sword 2, stone_skin 1 | 2 / 6 / 6 / 0 / 1 / 0 |
| seed 1 + typical gear | 53 | 638 | 222 | 96 | profound_iron_spear + lamellar | same | 19 / 24 / 13 / 0 / 13 / 0 |
| seed 1 + typical arts (iron_fist 5, stone_skin 5) | 53 | 1010 | 205 | 193 | same | typical | 51 / 63 / 73 / 4 / 35 / 4 |
| seed 1 + typical attrs (all 10) | 50 | 578 | 189 | 85 | same | same | 2 / 4 / 4 / 0 / 1 / 0 |
| seed 2 (day 486, Azure, 37 stones) | 47 | 414 | 182 | 50 | none | rippling_moon_sword 2 | 0 / 0 / 0 / 0 / 0 / 0 |
| seed 2 + typical arts | 47 | 594 | 191 | 95 | none | typical | 0 / 0 / 2 / 0 / 0 / 0 |
| seed 2 + typical gear | 47 | 494 | 208 | 65 | typical | same | 0 / 2 / 1 / 0 / 0 / 0 |
| typical_player (stage 0) | 50 | 890 | 224 | 159 | profound_iron spear + lamellar | iron_fist 5, stone_skin 5 | 47 / 73 / 73 / 4 / 24 / 8 |

Reading: the played members never touch the typical profile. Technique **levels** are the biggest lever (seed 1:
2 -> 63 on the rogue from Lv 5 stone_skin alone, hp +430, def +108), gear second (+18), attributes nothing. The hints
player holds stone_skin at Lv 1 and never trains iron_fist; seed 2 reached Foundation with 37 stones and no gear, so
neither lever was even in reach. Both seeds hold Lv 1-2 arts, not Lv 5.

Screens character (SIM-195 part 2): iron_fist + stone_skin at Lv 5, Iron Sword + Iron Scale Armor: bounty board reads
Boar King 77, Roadside Rogue 53, Fading Yin Ghost 28 in 100.
