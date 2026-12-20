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

## SIM-200: does practising reach a typical Foundation fighter?

`first_hour_presses.gd -- 10 48 --foundation-snapshot [--practise] [--body-art]`, 10 seeds, 48 months, all 10 reach Foundation in every row. The hints player
only ran the practise / body-art policies through `_curious_month` before; SIM-200 also runs them once a month in `_hints_month`.
SIM-199 (`Guidance.art_lag_hint`) is not on main yet, so this is the plain practise hint only. Typical fighter (`typical_player`): arts Lv 5, odds 47/73/73/4/24/8 against the six foes.

| Row | Median Foundation day | Median top art level | Mean odds vs the six foes (median of seeds) | Practice days (median) | Median stones | Seeds with armour at Foundation |
|---|---|---|---|---|---|---|
| default | 511 | 2 | 0 | 0 | 42 | 2/10 |
| --practise | 707 | 3 | 0.7 | 169 | 88 | 3/10 |
| --body-art | 620 | 2 | 1.3 | 0 | 34 | 2/10 |
| --practise --body-art | 798 | 3 | 2.9 | 169 | 20 | 3/10 |

Deaths/injuries are not in the SNAP block (not measured). Main method is Common Qi Gathering (rate 1.00) in all 40 runs.

1. Practising reaches Lv 3 at a cost of about 170 days, and Foundation arrives 38% later (511 -> 707), well over the ~10% line.
2. Even then the odds stay near zero: Lv 3 arts are still far from the typical Lv 5, and the foes are all Deadly.
3. A body art lifts odds a little (0 -> 1.3) and costs ~110 days; both together reach only 2.9 mean odds at +56% days.
4. Most seeds (7-8 of 10) reach Foundation with no armour in every row (SIM-201 should act).
5. The starter method is never replaced before Foundation (SIM-203 should act); practice alone is not the lever, gear and a method are untested here.

## SIM-203: does a Foundation member hold a better method?

`first_hour_presses.gd -- 10 48 --foundation-snapshot` now prints a `SNAP_METHOD` line (main method, sect rank, contribution, the treasury offer).
All 10 seeds hold Common Qi Gathering (x1.00) at Foundation. 8 of 10 are still rank 0, so the treasury offers no method (the Azure Cloud Heart Sutra needs rank 1);
the 2 rank-1 seeds are offered it (x1.90, 700 contribution, with 6895-8845 contribution banked) and the hints player does not claim it.
The offer is not missing from the Next-steps order (it already leads when affordable at 1.5x or more, above season tasks), so no reorder was made.
The screens character now holds the Azure Cloud Heart Sutra as its main method.

## SIM-205 (sect method waits at the next rank)

`first_hour_presses.gd -- 10 48 --foundation-snapshot` after the change (9 of 10 seeds reach Foundation): 8 seeds rank 0
and 1 seed rank 1 at Foundation; seeds holding a sect method at Foundation: 0/9 (before: 0/9, SIM-203). The hint
("At Rank 1 (Inner Disciple) the treasury hands out ...") now shows to rank-0 members, but rank 0 is the blocker (700
contribution plus rank-1 requirements, see SIM-210); the one rank-1 seed had no offer (contribution short). The hints
player now claims, reads and sets a treasury method when the offer line is claimable.

## SIM-209: did the armour and method lines work?

`first_hour_presses.gd -- 10 48 --foundation-snapshot` (the SIM-200 default row) now also prints a `SNAP_ROAD` line per seed
(armour worn, deaths = artifact respawns, injuries taken, fights lost, all before Foundation). All 10 seeds reach Foundation.

| Row | Median Foundation day | Seeds with armour at Foundation | Seeds with a sect method | Deaths (total) | Injuries (total / median per seed) | Fights lost (total) |
|---|---|---|---|---|---|---|
| SIM-209 | 650 (261-1342) | 3/10 (seeds 6, 7, 10) | 0/10 (offer visible in 1: seed 6, 700 cost, 1109 stones, unclaimed) | 0 | 26 / 2.5 | 4 |

1. Armour: 3/10 (SIM-200: 2-3/10), no real change. The seeds without it hold a median of 35 spirit stones at Foundation (2-64, seed 6 aside); only seed 7 held 123.
   The hints player runs short of stones, not hints: the armour line cannot be followed with 2-40 stones.
2. Sect method: 0/10 hold one. 7 seeds are rank 0 (contribution 30-335, rank 1 needs more; see SIM-210). The one rank-1 seed with an offer (seed 6,
   day 1342, contribution 12270, 1109 stones) still did not claim the Azure Cloud Heart Sutra: it reached Foundation at day 1342, twice as late as the others; why the claim did not
   fire is not measured here. Seeds 7 (contribution 910) and 10 (85) are rank 1 with no offer.
3. Deaths: 0 in all seeds; injuries 1-7 per seed (seed 2 took 7), so the road is hurt but never fatal.

## SIM-210: why rank 0 at Foundation?

`first_hour_presses.gd -- 10 48 --foundation-snapshot` now prints a `SNAP_RANK` line per seed (rank, lifetime contribution, missions done, contest wins and rounds won,
the next rank's contribution and whether it is won by contest, and the contest need line). Azure Cloud Sect rank 1 (Inner Disciple) needs **300 contribution AND a win at the March outer contest**
(`by_contest`); there is no trial and no realm gate at rank 1 (rank 2 needs 2000, Foundation and the Azure pavilion warden trial).

| Seeds | Rank at Foundation | Lifetime contribution | Missions done | Contest wins / rounds won |
|---|---|---|---|---|
| 1, 4, 9 | 0 | 370, 335, 250 | 3, 3, 2 | 0 / 4, 0 / 3, 0 / 4 |
| 2, 3, 5, 8 | 0 | 180, 250, 240, 150 | 1, 2, 2, 1 | 0 / 4, 0 / 4, 0 / 2, 0 / 2 |
| 7, 10 | 1 | 1205, 335 | 11, 2 | 1 / 3, 1 / 4 |
| 6 (day 1342) | 1 | 13065 | 120 | 3 / 9 |

1. Two blockers, split about evenly. Seeds 2, 3, 5, 8 (4 of 7 rank-0 seeds) sit under 300 contribution (150-250) with only 1-2 missions done: missions are the skipped source (the hints player does 1-3 in 260-790 days; the contribution per mission was not measured here).
2. Seeds 1, 4 (370, 335; seed 9 at 250 is also short) meet the 300 contribution but never won the contest (rounds won 3-4, wins 0): the final round is lost, or the contest was not open when they qualified (which one is not measured; seeds 1 and 4 are 8 days and 0 days from the next March contest at Foundation).
3. Seed 10 reached rank 1 at 335 contribution after one contest win, so the contest is winnable at that strength; why seeds 1 and 4 lose it is not measured (contest odds read 100 at Foundation, not at contest time).
4. Whether the Next steps named missions: not measured here (no hint capture in the snapshot). No hint change made; numbers only. A follow-up could log the top "rank" hint per seed at the day contribution passes 300.

## SIM-228: why the contest final is lost

`first_hour_presses.gd -- 10 48 --foundation-snapshot --contest-trace` (new flag; CONTEST_TRACE lines hold the player's realm/stage, the shown odds and each round's real foe via `GameState._contest_foe`).

1. **The final is the player's sect rival, and the odds were honest.** In every lost March contest (seeds 1-5, 8; rounds 1-2 won at odds 90-100) round 3 is `RIVAL <name>` (`Rivals.contest_rival`), a Qi Refining 7-8 or even Foundation rival against a Qi Refining 6-8 player: win chance 0-8 in 100. Seed 6 (and seed 7 from its second year) has no same-sect rival, so the final is the Senior Outer Disciple (odds 81-100) and they won it (champion 3 and 1 times).
2. **The "contest odds 100" in SNAP_RANK was a tool bug**, not a hint bug: it called `Guidance.contest_odds` without `people`, so the rival was left out. The in-game hints (`hints()`, `contest_preview`) already pass `people` and show 0-8. SNAP_RANK now passes `gs.npcs`.
3. `_worst_contest_round` scales every non-rival round exactly like the contest (`Sects.contest_opponent`); a new unit test pins the final round against `_contest_foe` and that the rival gets a prep line.
4. The cause is therefore the rival's growth (a same-sect rival keeps pace a realm ahead), not the odds display. Whether a rival should be allowed to be a bout the player cannot win is a design call: see Follow-ups.

## SIM-235: what a lost duel costs

`tests/sim/rival_story.gd 6 24 --spiteful` now tallies every lost fight against a person (the rival's duels plus any other
named-person fight the sim policy takes: 151 losses, against 65 rival bouts lost). Injury days are the days *added* by the
loss (an injury already running that is not lengthened adds 0), which is the real recovery cost.

| seed | losses | mean stones lost | mean injury days added | injuries rolled |
|---|---|---|---|---|
| 1 | 33 | 3.5 | 14.5 | internal_injury, broken_bones |
| 2 | 34 | 2.9 | 8.8 | internal_injury, broken_bones |
| 3 | 26 | 5.0 | 6.9 | broken_bones |
| 4 | 16 | 7.3 | 15.0 | broken_bones, internal_injury |
| 5 | 22 | 8.6 | 21.8 | broken_bones, internal_injury |
| 6 | 20 | 6.7 | 12.0 | broken_bones |
| all | 151 | 5.2 | 12.7 | |

The loss is cheap per bout (about 5 stones, ~13 injury days added) because the spiteful player is nearly always already
injured. The card clause names the worst case: "a loss: -N stones, injured ~60 days".
