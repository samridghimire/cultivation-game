# SIM-047: season tasks finished per seed

| season | task | kind | count | seeds done |
|---|---|---|---|---|
| 1-spring | spring_bream | catch | 1 | 6/6 |
| 1-spring | spring_petals | gather | 3 | 6/6 |
| 1-spring | spring_stag | hunt | 1 | 5/6 |
| 1-summer | summer_bass | catch | 1 | 5/6 |
| 1-summer | summer_grass | gather | 2 | 5/6 |
| 1-summer | summer_boats | contest | 1 | 5/6 |
| 1-autumn | autumn_roach | catch | 1 | 5/6 |
| 1-autumn | autumn_fox | hunt | 1 | 1/6 |
| 1-autumn | autumn_market | sell_wanted | 2 | 4/6 |
| 1-winter | winter_perch | catch | 1 | 4/6 |
| 1-winter | winter_wolf | hunt | 1 | 0/6 |
| 1-winter | winter_lanterns | contest | 1 | 2/6 |

*SEASON-027: re-measured with `simulate_curious_years.gd -- 6 12 --season-tasks --season-report --village`; whole sets finished in year 1: spring 5/6, summer 5/6, autumn 1/6, winter 0/6 (year-2 rows no longer listed, see the report's per-set lines).*

# SIM-037: the first season as a list of firsts

Hints policy, Qingshi start, 6 seeds, 12 months. Days are counted from day 0; `never` means the sim did not reach it.

| first | seed 1 | seed 2 | seed 3 | seed 4 | seed 5 | seed 6 | median |
|---|---|---|---|---|---|---|---|
| talk to Elder Mo | 3 | 3 | 3 | 3 | 3 | 3 | 3 |
| first chore paid | 3 | 3 | 3 | 3 | 3 | 3 | 3 |
| first fight won | 6 | 6 | 6 | 6 | 6 | 6 | 6 |
| first technique | 10 | 10 | 10 | 10 | 10 | 10 | 10 |
| first Acquaintance | 82 | 89 | 82 | 89 | 82 | 82 | 82 |
| first Friend | 145 | 259 | 138 | 286 | 145 | 165 | 165 |
| first stage up | 20 | 20 | 20 | 20 | 20 | 20 | 20 |
| sect joined | 21 | 21 | 21 | 21 | 21 | 21 | 21 |
| first lecture | 75 | 82 | 75 | 82 | 75 | 75 | 75 |
| first congratulation | never | never | never | never | never | never | never |
| first shared meditation | never | never | never | never | never | never | never |
| first full season set | never | never | never | never | never | never | never |
| first season task | never | never | never | never | never | never | never |
| first trip home | 123 | 123 | 123 | 123 | 123 | 123 | 123 |
| first practice level | never | never | never | never | never | never | never |
| first spar | 144 | 251 | 137 | 285 | 137 | 164 | 164 |
| first outing | never | 266 | 259 | 260 | never | never | 260 |
| first day out with a sect-mate | never | never | never | never | never | never | never |
| first craft | never | never | never | never | never | never | never |
| first secret realm | never | never | never | never | never | never | never |
| first sect-mate request done | never | never | never | never | never | never | never |
| first friend joins your sect | never | never | never | never | never | never | never |

## Dead stretches (14+ days with no first and no stage change)

| seed | days | length | top action kinds |
|---|---|---|---|
| 6 | 192-448 | 256 | travel 205d, meditation 42d, lectures 4d |
| 5 | 274-492 | 218 | travel 165d, meditation 31d, other:attempt_breakthrough 14d |
| 3 | 259-444 | 185 | travel 146d, meditation 19d, other:join_outing 18d |
| 1 | 185-366 | 181 | travel 145d, meditation 33d, lectures 2d |
| 4 | 286-438 | 152 | travel 125d, meditation 23d, lectures 4d |
| 4 | 123-259 | 136 | travel 107d, meditation 20d, lectures 4d |
| 2 | 123-251 | 128 | travel 107d, meditation 14d, other:visit_clinic 3d |
| 1 | 366-491 | 125 | travel 80d, meditation 45d |
| 3 | 138-251 | 113 | travel 100d, meditation 11d, lectures 2d |
| 2 | 342-450 | 108 | travel 80d, meditation 26d, lectures 2d |
| 2 | 266-342 | 76 | travel 43d, other:join_outing 18d, meditation 12d |
| 6 | 448-517 | 69 | meditation 41d, travel 20d, missions 6d |
| 4 | 438-505 | 67 | meditation 47d, travel 20d |
| 5 | 209-274 | 65 | travel 40d, meditation 21d, lectures 2d |
| 4 | 21-82 | 61 | missions 28d, meditation 17d, travel 10d |
| 2 | 21-82 | 61 | missions 28d, meditation 17d, travel 10d |
| 5 | 151-209 | 58 | travel 40d, meditation 12d, lectures 4d |
| 1 | 21-75 | 54 | missions 29d, meditation 10d, travel 10d |
| 3 | 21-75 | 54 | missions 29d, meditation 10d, travel 10d |
| 6 | 21-75 | 54 | missions 29d, meditation 10d, travel 10d |
| 3 | 444-497 | 53 | meditation 49d, other:visit_clinic 3d, fights 1d |
| 1 | 145-185 | 40 | travel 20d, meditation 16d, lectures 4d |
| 2 | 450-485 | 35 | meditation 35d |
| 6 | 123-157 | 34 | travel 27d, meditation 6d, other:lend_a_hand 1d |
| 6 | 90-123 | 33 | meditation 18d, travel 13d, lectures 2d |
| 5 | 21-52 | 31 | missions 19d, meditation 10d, fights 2d |
| 3 | 497-525 | 28 | meditation 27d, fights 1d |
| 2 | 485-513 | 28 | meditation 27d, fights 1d |
| 6 | 165-192 | 27 | meditation 23d, lectures 4d |
| 4 | 260-285 | 25 | other:join_outing 18d, meditation 6d, fights 1d |
| 5 | 52-75 | 23 | missions 10d, travel 10d, lectures 2d |
| 4 | 505-526 | 21 | meditation 21d |
| 1 | 89-110 | 21 | meditation 15d, other:_meet_encounter 4d, lectures 2d |
| 1 | 123-144 | 21 | meditation 12d, travel 7d, other:lend_a_hand 1d |
| 3 | 103-123 | 20 | travel 13d, meditation 5d, lectures 2d |
| 5 | 103-123 | 20 | travel 13d, meditation 5d, lectures 2d |
| 4 | 103-123 | 20 | travel 13d, meditation 5d, lectures 2d |
| 1 | 491-510 | 19 | meditation 18d, fights 1d |
| 4 | 89-103 | 14 | meditation 12d, other:_meet_encounter 2d |
| 5 | 123-137 | 14 | travel 7d, meditation 5d, other:lend_a_hand 1d |
| 3 | 89-103 | 14 | meditation 13d, other:_meet_encounter 1d |
| 3 | 123-137 | 14 | travel 7d, meditation 5d, other:lend_a_hand 1d |
| 5 | 89-103 | 14 | meditation 8d, other:_meet_encounter 6d |

Summary: the two stretches that recur most across 6 seeds (by median length, seeds hit):
- starting around day 180-209: median 181 days in 3 seeds; the sim was doing: travel 205d, meditation 42d, lectures 4d / travel 145d, meditation 33d, lectures 2d.
- starting around day 270-299: median 218 days in 2 seeds; the sim was doing: travel 165d, meditation 31d, other:attempt_breakthrough 14d / travel 125d, meditation 23d, lectures 4d.

## SIM-054: Verdant Remnant guardians on day 200 (win odds in 100)

| seed | stage, floor 1 / 2 / 3 guardians |
|---|---|
| 1 | stage 4, verdant_wolf 98, remnant_poacher 92, remnant_ape 18 |
| 2 | stage 4, verdant_wolf 96, remnant_poacher 68, remnant_ape 2 |
| 3 | stage 3, verdant_wolf 99, remnant_poacher 79, remnant_ape 5 |
| 4 | stage 2, verdant_wolf 62, remnant_poacher 16, remnant_ape 0 |
| 5 | stage 7, verdant_wolf 100, remnant_poacher 100, remnant_ape 72 |
| 6 | stage 4, verdant_wolf 100, remnant_poacher 100, remnant_ape 51 |

## C-445: a first delve a newcomer can try

Same command as SIM-054 (`--firsts 6 12`, day-200 rating, 120 samples). Floor 1 guardian is now `verdant_wolf` (mist_wolf stats, `power_mult` 0.55, non-lethal);
floors 2/3 are realm-only copies `remnant_poacher` (0.65) and `remnant_ape` (0.8), because `garden_poacher` / `moss_back_ape` are used by a deed, regions and a test.

| seed | stage | floor 1 verdant_wolf | floor 2 remnant_poacher | floor 3 remnant_ape |
|---|---|---|---|---|
| 1 | 4 | 98 | 92 | 18 |
| 2 | 4 | 96 | 68 | 2 |
| 3 | 3 | 99 | 79 | 5 |
| 4 | 2 | 62 | 16 | 0 |
| 5 | 7 | 100 | 100 | 72 |
| 6 | 4 | 100 | 100 | 51 |

Floor 1 >= 40 in **6 of 6** seeds (target 4 of 6); floor 3 < 40 in 4 of 6. Floor 1 is now easy; if the reviewer wants a real fight, raise `verdant_wolf` `power_mult` toward 0.7.

## C-446: a real fight on floor 1

Same command as C-445 (`--firsts 6 12`, day-200 rating, 120 samples); the sim has changed since C-445, so seeds differ from that table
(seed 6 rates every floor 0, seed 4 is stage 3). Floor 1 `verdant_wolf` win odds in 100 by `power_mult`:

| seed | stage | 0.70 | 0.75 | 0.80 | 0.85 |
|---|---|---|---|---|---|
| 1 | 4 | 73 | 53 | 27 | 28 |
| 2 | 6 | 85 | 68 | 40 | 28 |
| 3 | 5 | 92 | 78 | 65 | 49 |
| 4 | 3 | 13 | 9 | 2 | 0 |
| 5 | 9 | 100 | 100 | 96 | 94 |
| 6 | 4 | 0 | 0 | 0 | 0 |

No value put 5 of 6 seeds in 55-85: seeds 4 and 6 are weak newcomers that fail at any value, seed 5 is a sure thing at any value.
Landed **0.75** (3 of 6 seeds in 53-78, one sure thing, two underdogs). Floors 2/3 unchanged.


## SIM-052: the winter, measured

`--firsts 6 12 --hint-rank` on main after GUIDE-320/321/322, C-445, SECT-062 (new rows: first year-end gathering, first winter season task). Days from day 0.

| first | seed 1 | seed 2 | seed 3 | seed 4 | seed 5 | seed 6 | median |
|---|---|---|---|---|---|---|---|
| talk to Elder Mo | 3 | 3 | 3 | 3 | 3 | 3 | 3 |
| first chore paid | 3 | 3 | 3 | 3 | 3 | 3 | 3 |
| first fight won | 6 | 6 | 6 | 6 | 6 | 6 | 6 |
| first technique | 10 | 10 | 10 | 10 | 10 | 10 | 10 |
| first Acquaintance | 82 | 89 | 82 | 89 | 82 | 82 | 82 |
| first Friend | 138 | 159 | 138 | 159 | 145 | 138 | 145 |
| first stage up | 20 | 20 | 20 | 20 | 20 | 20 | 20 |
| sect joined | 21 | 21 | 21 | 21 | 21 | 21 | 21 |
| first lecture | 75 | 82 | 75 | 82 | 75 | 75 | 75 |
| first congratulation | never | never | never | never | never | never | never |
| first shared meditation | never | never | never | never | never | never | never |
| first full season set | never | never | never | never | never | never | never |
| first season task | never | never | never | never | never | never | never |
| first trip home | 123 | 123 | 123 | 123 | 123 | 123 | 123 |
| first practice level | never | never | never | never | never | never | never |
| first spar | 137 | 151 | 137 | 151 | 137 | 137 | 137 |
| first outing | 241 | 248 | 242 | 241 | 255 | never | 242 |
| first day out with a sect-mate | never | never | never | never | never | never | never |
| first craft | never | never | never | never | never | never | never |
| first secret realm | never | never | never | never | never | never | never |
| first sect-mate request done | never | never | never | never | never | never | never |
| first friend joins your sect | never | never | never | never | never | never | never |
| first year-end gathering | never | never | never | never | never | never | never |
| first winter season task | never | never | never | never | never | never | never |

Dead stretches inside days 270-360 (winter)

| seed | days | length in winter | top action kinds |
|---|---|---|---|
| 6 | 270-358 | 88 | meditation 81d, travel 22d, fights 1d |
| 3 | 270-354 | 84 | meditation 55d, travel 22d, lectures 4d |
| 1 | 309-360 | 51 | meditation 56d, travel 20d, missions 4d |
| 1 | 270-309 | 39 | meditation 28d, travel 22d, other:join_outing 18d |
| 4 | 270-302 | 32 | travel 22d, meditation 21d, other:join_outing 18d |
| 4 | 302-360 | 58 | meditation 61d |
| 5 | 270-314 | 44 | travel 20d, other:join_outing 18d, meditation 17d |
| 2 | 270-302 | 32 | travel 22d, other:join_outing 18d, meditation 14d |
| 2 | 349-360 | 11 | meditation 22d, travel 20d, missions 4d |
| 3 | 354-360 | 6 | meditation 20d, travel 20d, missions 4d |
| 2 | 302-349 | 47 | meditation 46d, fights 1d |
| 5 | 314-356 | 42 | meditation 38d, missions 2d, lectures 2d |
| 6 | 358-360 | 2 | travel 20d, meditation 10d, missions 2d |
| 5 | 356-360 | 4 | travel 16d, meditation 10d, missions 2d |

The test player never attends the year-end gathering or does a season task, so both rows are `never` in 6/6 seeds. The sim player
has no action for the gathering (`attend_year_end` is not called anywhere in tests/sim), and season tasks only run with
`FirstHour.season_tasks` on (not set by `--firsts`).

Card lines by days shown (`--hint-rank`):

| line | days shown | rank 1 | rank 2 | rank 3+ | rank 1-2 |
|---|---|---|---|---|---|
| Home to Qingshi ( | 46 | 16 | 22 | 8 | 82% |
| Meditate beside  | 158 | 23 | 24 | 111 | 29% |
| Write to  | 1 | 0 | 0 | 1 | 0% |
| Congratulate  | 50 | 0 | 15 | 35 | 30% |
| Make a friend | 68 | 0 | 0 | 68 | 0% |
| Become friends | 51 | 8 | 6 | 37 | 27% |
| Grow closer | 183 | 3 | 17 | 163 | 10% |
| Practise  | 0 | 0 | 0 | 0 | 0% |
|  can teach you  | 138 | 6 | 2 | 130 | 5% |
| You know no fighting style | 0 | 0 | 0 | 0 | 0% |
| Autumn outing to  | 16 | 0 | 5 | 11 | 31% |
| Explore  | 0 | 0 | 0 | 0 | 0% |
| Invite  | 151 | 3 | 25 | 123 | 18% |

Follow-ups:
- SIM: teach the `--firsts` test player to attend the year-end gathering when the card line says so, and to do season tasks (`FirstHour.season_tasks`), then re-measure winter.
- Dead stretches > 30 days in winter: seed 6 (254-358, meditation 81d), seed 3 (269-354), seed 1 (309-392), seed 4 (302-363, pure meditation 61d), seed 2 (302-349); the card should offer something (gathering, outing, season task) in each.

## SIM-057: the test player follows the card

`--firsts 6 12 --hint-rank` after `FirstHour._follow_card` (flag `follow_card`, on in `--firsts`) gained three actions: stay at the hall
the week before the year-end gathering and call `attend_year_end()`; walk to a secret realm that is open, admits the player and whose
next floor is rated >= 40 in 100, then `enter_secret_realm()`; with no craft made, gather the first missing ingredient of a known
in-rank recipe and craft once. `season_tasks` is now on in `--firsts`. (Note: the `--firsts` run rewrites this file's tables; the
tables above are that run's output.)

Rows that moved: first year-end gathering is day 337-343 in 6/6 seeds (was never); first secret realm day 245 in seed 3 (was never in 6/6).

Reasons for rows still `never`:
- first secret realm (seeds 1, 2, 4, 5, 6): `acted, failed` or not offered: floor-1 guardian odds on day 200 are 0-9 in 100 for seeds 4 and 6 and 53-68 for seeds 1-2 (SIM-054), so the >= 40 gate mostly lets them in only when a realm is open (unverified per seed).
- first season task, first full season set, first winter season task: `acted, failed`: the player works the line but SIM-047 shows best 1/3 petals and 0 elsewhere, 0/6 seeds done ("too few lucky days" or "no place in reach"; per-task reasons are not printed).
- first craft: `no action` in 6/6 seeds, most likely the test player holds no profession so no known recipe (unverified).
- first congratulation, first shared meditation, first day out with a sect-mate, first sect-mate request done, first friend joins your sect: `no action` (SIM-058).
- first practice level: still `never` here; see GUIDE-324 (landed after the run's baseline).
- first outing: seeds 2 and 4 only; the others never joined it.

Follow-ups: print the per-task season "why" in `--firsts`; check whether any seed holds a profession, else give the test player one (GUIDE-327); season-task gather yields (1/3 petals in a week) look low: QA task.

## SIM-059: why some newcomers stay weak

`--firsts 6 8 --hint-rank --newcomer-report` (new flag, stdout only; the result file is not rewritten) prints each seed's day-200 build.

| seed | stage | attack / defense / hp | injuries | style, gear, talismans | Verdant floor 1 / 2 / 3 (in 100) |
|---|---|---|---|---|---|
| 1 | 4 | 50 / 23 / 195 | none | none, none, 0 | 53 / 92 / 18 |
| 2 | 6 | 50 / 25 / 207 | none | none, none, 0 | 68 / 95 / 19 |
| 3 | 5 | 49 / 28 / 235 | none | none, none, 0 | 78 / 97 / 42 |
| 4 | 3 | 39 / 19 / 158 | none | none, none, 0 | 9 / 28 / 0 |
| 5 | 9 | 65 / 32 / 270 | none | none, none, 0 | 100 / 100 / 97 |
| 6 | 4 | 28 / 14 / 113 | broken bones, 26 days left | none, none, 0 | 0 / 0 / 0 |

All six seeds know only Basic Breathing L1 and hold no fighting style, no gear and no talisman on day 200, so none of those separates the seeds.

- Seed 6 (and its "every floor 0"): a **broken-bones injury with 26 days left** on day 200 (attack 28 against ~50 for seeds 1-3 at the same stage; its constitution 14 and spirit 15 are the best of the six). The rating is 0 only while injured; the gap is temporary. A clinic visit (Medicine) or waiting 26 days restores it.
- Seed 4: **slow cultivation**: stage 3 on day 200 (others 4-9), with the lowest attributes (constitution 7, spirit 7, comprehension 8) and five roots of mixed purity (81 / 75 / 41 / 32 / 26). Attack 39, defense 19 put floor 1 at 9.
- Seed 5 is strong because of a two-root body (water 56, earth 80) at stage 9; fewer, purer roots cultivate faster.

Did the card point at the missing piece? Hint days shown (all six seeds together, rank 1-2 / days shown): "can teach you" (a fighting-style teacher) 8 of 102 days at rank 1-2 (94 days at rank 3+); the "Practise" and "You know no fighting style" lines were shown 0 days (every seed has a style teacher line ranked low, not the no-style line). Nothing on the card mentions the injury cure for seed 6 in the data above (not measured per seed: `hint_rank_log` is pooled over seeds).

Follow-ups:
- GUIDE: when an injury drops the odds of a rated fight/realm floor to ~0, the Next steps line should name the clinic or the days left (check whether `Guidance` already does this for a seed-6-like case).
- GUIDE: "<teacher> can teach you ..." ranks 3+ on 94 of 102 days while every seed holds no fighting style on day 200; rank it higher for a no-style player.
- SIM: make `hint_rank_log` per seed so the card can be compared per seed.

## SIM-058: the test player keeps its friends

`--firsts 6 12 --hint-rank` after `FirstHour._follow_friend_line` (runs first each week with `follow_card`, i.e. in `--firsts`): the top 2 ranked hints
(the list `--hint-rank` counts) are acted on when they are a friend line: congratulate, meditate beside, grow closer (tea), the sect-mate day out, the invite, the autumn outing.
Root cause of the `never` rows: (1) the HUD shortens the line to "Congratulate <name>", but the test player matched only "Congratulate <name> on ...", so it never congratulated;
(2) friend lines rank 1-2 among the hints but sat behind the goal, errand and kindness lines in the test player's per-week order, so they were rarely reached. (The `--firsts` run rewrites the tables at the top of this file and drops later sections; they were kept by hand, so this section lists only the rows that moved.)

| row | before (6 seeds) | after (day per seed 1-6) |
|---|---|---|
| first congratulation | never x6 | 172, never, 116, 179, never, never |
| first shared meditation | never x6 | 151, 170, 164, 170, never, 151 |
| first day out with a sect-mate | never x6 | never, 433, 350, never, never, never |
| first friend joins your sect | never x6 | 357, 418, 232, never, 232, never |
| first sect-mate request done | never x6 | never x6 |

Reasons for rows still `never`:
- first sect-mate request done: `no action` (never offered): the card line is "<Name> sits at the gate of a new realm and needs a <item>" and shows only once per ask; the test player holds no such item and has no step that fetches it.
- first friend joins your sect (seeds 4, 6) and the sect-mate day out (seeds 1, 4-6): `acted, waiting`: the card shows "<Name> would join ... once you are rank N" / "closer friends", which the player cannot act on until promotion; the day out only shows once the friend is a sect-mate.
- first congratulation (seeds 2, 5, 6): their friend's news never appears in the card's top 2 in those seeds (not offered).

Follow-ups: let the test player fetch the item a "sits at the gate" line names (FriendAid) when it is sold in reach; check whether the invite waits on rank in seeds 4 and 6 for a long stretch (a card line naming the rank).


## SEASON-027: season tasks a newcomer finishes

- The game counts every kind correctly: `tests/unit/test_season_task_progress.gd` drives catch (all four seasons), gather (every unit), hunt (incl. a real explore fight), contest, sell_wanted and a year-2 task through GameState, all pass. So the 0/6 was sim-side plus data reach.
- Sim bug 1: the spring petals exist only as forage pickups (`regions.json` forage), never in a `gather_table`, so `_season_gather` answered "no place in reach" in 6/6 seeds. The player now walks to the forage region and picks matching nodes for up to 10 days (`_season_forage`).
- Sim bug 2: festivals open on day 1 of their month and run 5-10 days, but the player only looked at the card 4 times a ~60-day month, so it missed both contests ("out of season"). The player now waits for the festival if it opens within 31 days, including the festival that opens on the first day of next season (`_season_wait_festival`, `_season_watch_next`).
- Still short (hunts): the year-1 boar roams only Misty Forest in summer and the marsh in autumn (beyond reach), so spring/autumn/winter hunts have "no place in reach" or "foe did not show"; C-437 re-targets these. Winter lanterns (festival opens on the season's first day) and winter perch (ponds iced) also still miss in some seeds.


## SIM-060: per-seed card log

`--firsts 6 12 --hint-rank` now prints per seed the card's ten most shown lines (a "day" here is one card read by the test player, about weekly; counts are small). Line key = first 28 chars, digits dropped.

### Seed seed 1: the card's top 10 lines by days shown

| line | days shown | days at rank 1-2 | days at rank 3+ |
|---|---|---|---|
| Lecture at the Azure Cloud H | 26 | 23 | 3 |
| Bai Qingwu can teach you Rip | 16 | 0 | 16 |
| Grow closer: share tea at Ba | 11 | 0 | 11 |
| Season task: Land a Peach-Bl | 10 | 6 | 4 |
| Make a friend: lend Elder Mo | 10 | 0 | 10 |
| Meditate beside Bai Qingwu a | 10 | 0 | 10 |
| Elder Mo (Foundation Establi | 9 | 4 | 5 |
| Buy the Manual: Iron Fist at | 8 | 1 | 7 |
| Become friends: lend Bai Qin | 8 | 2 | 6 |
| Report at the Azure Cloud Ha | 6 | 6 | 0 |

### Seed seed 2: the card's top 10 lines by days shown

| line | days shown | days at rank 1-2 | days at rank 3+ |
|---|---|---|---|
| Lecture at the Azure Cloud H | 22 | 20 | 2 |
| Bai Qingwu can teach you Rip | 17 | 0 | 17 |
| Season task: Land a Peach-Bl | 11 | 6 | 5 |
| Make a friend: lend Elder Mo | 11 | 0 | 11 |
| Grow closer: share tea at Ba | 10 | 0 | 10 |
| Become friends: lend Bai Qin | 8 | 4 | 4 |
| Treat your injuries: the Cli | 7 | 6 | 1 |
| Unseal Storage Space in the  | 6 | 3 | 3 |
| Meditate beside Bai Qingwu a | 6 | 0 | 6 |
| Report at the Azure Cloud Ha | 6 | 2 | 4 |

### Seed seed 3: the card's top 10 lines by days shown

| line | days shown | days at rank 1-2 | days at rank 3+ |
|---|---|---|---|
| Lecture at the Azure Cloud H | 25 | 22 | 3 |
| Season task: Land a Peach-Bl | 10 | 6 | 4 |
| Make a friend: lend Elder Mo | 10 | 0 | 10 |
| Grow closer: share tea at Ba | 10 | 0 | 10 |
| Bai Qingwu can teach you Rip | 9 | 0 | 9 |
| Elder Mo (Foundation Establi | 8 | 3 | 5 |
| Become friends: lend Bai Qin | 8 | 1 | 7 |
| Buy the Manual: Iron Fist at | 7 | 1 | 6 |
| Autumn outing to Misty Fores | 7 | 0 | 7 |
| Report at the Azure Cloud Ha | 6 | 6 | 0 |

### Seed seed 4: the card's top 10 lines by days shown

| line | days shown | days at rank 1-2 | days at rank 3+ |
|---|---|---|---|
| Lecture at the Azure Cloud H | 24 | 22 | 2 |
| Bai Qingwu can teach you Rip | 21 | 0 | 21 |
| Season task: Land a Peach-Bl | 11 | 6 | 5 |
| Make a friend: lend Elder Mo | 11 | 0 | 11 |
| Grow closer: share tea at Ba | 11 | 0 | 11 |
| Become friends: lend Bai Qin | 8 | 3 | 5 |
| Bai Qingwu would join the Az | 7 | 5 | 2 |
| Treat your injuries: the Cli | 7 | 6 | 1 |
| Buy the Manual: Iron Fist at | 7 | 1 | 6 |
| Report at the Azure Cloud Ha | 6 | 2 | 4 |

"would join ... once you are rank 1" showed 3 days between day 344 and day 375

### Seed seed 5: the card's top 10 lines by days shown

| line | days shown | days at rank 1-2 | days at rank 3+ |
|---|---|---|---|
| Lecture at the Azure Cloud H | 28 | 25 | 3 |
| Grow closer: share tea at Ba | 18 | 0 | 18 |
| Meditate beside Bai Qingwu a | 13 | 0 | 13 |
| Season task: Land a Peach-Bl | 10 | 6 | 4 |
| Make a friend: lend Elder Mo | 10 | 0 | 10 |
| Your defence is thin. Wear a | 9 | 4 | 5 |
| Elder Mo (Foundation Establi | 9 | 4 | 5 |
| Become friends: lend Bai Qin | 7 | 2 | 5 |
| Bai Qingwu can teach you Rip | 7 | 0 | 7 |
| Buy the Manual: Iron Fist at | 7 | 1 | 6 |

### Seed seed 6: the card's top 10 lines by days shown

| line | days shown | days at rank 1-2 | days at rank 3+ |
|---|---|---|---|
| Lecture at the Azure Cloud H | 23 | 18 | 5 |
| Bai Qingwu can teach you Rip | 14 | 0 | 14 |
| Season task: Land a Peach-Bl | 10 | 6 | 4 |
| Make a friend: lend Elder Mo | 10 | 0 | 10 |
| Elder Mo (Foundation Establi | 9 | 4 | 5 |
| Grow closer: share tea at Ba | 9 | 0 | 9 |
| Buy the Manual: Iron Fist at | 8 | 1 | 7 |
| Become friends: lend Bai Qin | 8 | 3 | 5 |
| Report at the Azure Cloud Ha | 6 | 6 | 0 |
| Meditate beside Bai Qingwu a | 6 | 0 | 6 |


Answers:
- Seed 6 (injured): no injury line in its top 10 (the injury line is not among its most shown); its card is the lecture, the style teacher ("Bai Qingwu can teach you Rip...", 14 reads, all at rank 3+), friend errands and the manual. Seed 2 shows "Treat your injuries" 7 reads (6 at rank 1-2), so injuries do lead when shown.
- Seed 4 (slow): "Bai Qingwu would join ... once you are rank 1" showed on 3 reads between day 344 and 375 (rank 1 reached soon after); seed 6 never shows it. SIM-058's question: it is a short stretch, not a long wait.
- Lines at rank 3+ on most reads while the player's only way forward: the style teacher line ("can teach you", 14-21 reads at rank 3+ in seeds 1, 2, 4, 6; all reads in seeds 1-6 are 0 at rank 1-2) and "Grow closer: share tea" (9-18 reads, 0 at rank 1-2).

Follow-ups: the style-teacher line never ranks 1-2 in any seed although no seed holds a style (GUIDE-328 only moves it when a rated fight is under 60 in 100); "Grow closer: share tea" and "Make a friend: lend" sit at rank 3+ on every read (hidden, only acted on via the hidden-errands path).

## SIM-061: the test player follows the friend-request and first-gear lines

`simulate_first_hour.gd -- --firsts 6 12 --hint-rank` on main + SIM-061 (6 seeds, 12 months). The test player now acts on
GUIDE-330's friend-request line ("Bring X to Name ..." / "Name needs a X ...": deliver when held, else buy where sold within the days
left, then deliver through `give_friend_aid`) and on GUIDE-329's "Buy a ..." line at a seller up to 2 days away (travel, buy, equip, return).

| line | days shown | rank 1-2 | rank 3+ | acted on |
|---|---|---|---|---|
| "Bring " (friend request, item held) | 0 | 0 | 0 | 0 deliveries |
| " needs a " (friend request, item to fetch) | 0 | 0 | 0 | 0 deliveries |
| "Buy a " (first gear) | 0 | 0 | 0 | 0 far trips |

Firsts (per seed, all 6): first practice level never, first sect-mate request done never, first season task never, first craft never;
the SIM-058 rows (congratulation, shared meditation, friend joins sect) are unchanged: 3-5 of 6 seeds. SIM-057 changed the player, so only
post-9cf392a rows compare.

Why not acted on: none of the three lines is ever shown in 12 months in any seed. No friend asks for aid (no friend reaches a breakthrough
the game lets them attempt in this window), and no seed has an empty gear slot with a grade-1 piece that gains >= 10 in 100 within 2 days
(seed 4 has weak odds but nothing near sells gear; see C-447). The code paths are in place but unexercised by measurement.

Follow-ups:
- never shown: friend-request line (no FriendAid ask in year 1). Find when asks first happen (a seed sweep past day 360, or a forced ask in a unit test of the sim policy).
- never shown: "Buy a" first-gear line. Needs near gear for the Qingshi start (C-447, blocked on the owner's C-009).
- never shown: held-item "Bring" line, same cause as the first.

## SIM-056: the second year, measured

`simulate_first_hour.gd -- --firsts 6 22 --hint-rank` on main (6 seeds, 22 months; the runs end on day 720-780). The runner gained six
year-2 rows (days from day 0; `never` = not reached by the run's end):

| first | seed 1 | seed 2 | seed 3 | seed 4 | seed 5 | seed 6 | median |
|---|---|---|---|---|---|---|---|
| Qi Refining stage 5 | 186 | 158 | 178 | 240 | 103 | 215 | 186 |
| first Foundation attempt (layer-9 bottleneck) | 694 | 442 | 593 | never | 306 | 454 | 454 |
| first sect promotion | 322 | 329 | 188 | 552 | 144 | 172 | 322 |
| year-2 first season task | never | never | never | never | never | never | never |
| second secret realm floor | never | never | never | never | 244 | 237 | never |
| first crafted item sold | never | never | never | never | never | never | never |

Also still `never` in year 2: first practice level and first sect-mate request done (all 6), first craft (4 of 6; seeds 5 and 6 craft on days 640 and 663).

Three longest dead stretches inside days 360-720 (clipped to the window), with the test player's activity:

| seed | stretches (days, length, activity) |
|---|---|
| 1 | 567-694 (127; meditation 71, travel 21, join_outing 18); 453-525 (72; meditation 41, travel 20); 397-453 (56; meditation 50) |
| 2 | 519-629 (110; meditation 65, join_outing 18, travel 16); 629-720 (91; meditation 75, travel 52); 442-519 (77; meditation 57) |
| 3 | 608-720 (112; meditation 61, travel 52, join_outing 18); 404-487 (83; meditation 53); 523-593 (70; meditation 41, breakthrough try 7) |
| 4 | 559-675 (116; meditation 44, travel 41, join_outing 18); 397-482 (85; meditation 65); 482-552 (70; meditation 65) |
| 5 | 432-619 (187; meditation 95, travel 58, breakthrough try 14); 640-692 (52); 386-432 (46) |
| 6 | 454-581 (127; meditation 65, travel 50); 360-454 (94; meditation 59, travel 20); 603-663 (60; work 25, join_outing 18) |

Top card lines by days shown (pooled, `--hint-rank`): "<Name> can teach you ..." 214 (2% at rank 1-2), "Meditate beside ..." 172 (0%), "Grow closer" 118 (0%),
"Explore ..." 76 (0%), "Home to Qingshi (" 72 (87%). The first three are shown for hundreds of days and never lead.

Findings: year 2 is almost all meditation plus travel; no seed does a season task (0/6 in both years, although SEASON-027/028 made them finishable,
so the --firsts player is not working them), crafts a first item before day 640, or sells a crafted item.

Follow-ups:
- never in 6/6: year-2 first season task and winter task. Check why `--firsts` records no season task at all (SEASON-027/028 sim path vs this runner: `--season-tasks` is set but best counts stay 0-1).
- never in >= 4 seeds: first crafted item sold, second secret realm floor, first practice level, first sect-mate request done.
- dead stretches over 30 days in every seed: one idea per kind: (a) a 100+ day meditation stretch after the first promotion (days 450-700) with no card line at rank 1-2 other than "Home to Qingshi"; (b) 50+ days of travel in a single stretch (seeds 2, 3, 5, 6).
- "can teach you", "Meditate beside" and "Grow closer" sit at rank 3+ for 100-200 days; consider raising them once nothing bigger is open.

## SIM-062 (2026-12-01): the test player does the season's tasks

**Cause of "first season task: never" in 6/6 seeds.** `first_hour.gd` ran the season-task pass (`_season_task_month`,
`_season_festival_watch`) only from `_curious_month`. The `--firsts` runner uses the hints policy (`hints_policy`, weekly
steps), which never calls `_curious_month`, so `FirstHour.season_tasks = true` (SIM-057) did nothing there. Fix: the hints
player's weekly step now runs both passes before the card is read. Also `first winter season task` counted any earlier
finished set (`seasons_completed`); it now counts only a task of the current winter set (`_any_season_task_done(..., true)`).

(a) `--firsts 6 12 --hint-rank`, days per seed 1-6 / median:

| first | before (main) | after |
|---|---|---|
| first full season set | never x6 | 24 23 33 30 41 31 / 31 |
| first season task | never x6 | 9 13 19 15 31 17 / 17 |
| first winter season task | never x6 | never never never 672 never never / never |
| year-2 first season task | never x6 | 433 never never 430 421 421 / 430 |

(b) SIM-047 year-1 table, SIM-062 block (hints player, `--firsts` run): spring 6/6 on all three tasks; summer_bass and
summer_grass 2/6, summer_boats 0/6; autumn 0/6 on all three; winter 0/6 on all three.
`simulate_curious_years.gd 6 12 --season-tasks --season-report` (the other runner): year-1 sets 8 of 24 cells; spring 4/6,
summer 4/6, autumn 0/6, winter 0/6. The runners agree on spring (both finish it) and on autumn/winter (neither does);
they differ on summer (hints player 2/6: it spends the weeks on the card's lines, not on fishing/herb days).

(c) Tasks under 3/6, reasons (curious runner, year 1): autumn_fox "no place in reach" 6/6 (the Wild Boar roamer is
summer-only: C-448 on the backlog); autumn_roach "too few lucky days" 2; autumn_market "stall closed" 3; winter_perch and
winter_wolf "no place in reach" 5-6/6 (no pond/boar roaming within reach in winter); winter_lanterns "out of season" 5/6
(the festival opens on winter day 1 and the weekly sampling misses it); summer_boats "out of season" 2/6.

Acceptance misses (not done in this task): winter_perch >= 4/6 and winter_lanterns >= 3/6 are not met; see Follow-ups.

## SIM-065 (2026-12-01): fifty days on the road

`simulate_first_hour.gd -- --firsts 6 24 --trips` lists every trip of 5+ days starting in days 360-720 (from, to, the card
line that sent it, the next week's action). Trips are 2-leg walks (the first leg shown; the second leg to/from Qingshi is under
5 days). Before (main): 20 legs, 11 in seed 2 alone (about 110 days of walking); 17 of 20 legs were `home_call`
("Home to Qingshi (10 days)").

| seed | trips (legs) | sent by | on arrival |
|---|---|---|---|
| 1 | 433, 446 | home_call "Zhao Ruyi" | nothing: Qingshi errand list empty |
| 2 | 363, 522/535, 600/611, 616/627, 674/686, 709/719 | home_call "1 summer task", "congratulate" x4; idle walk to Fallen Star Market | errands return "" (the season-task pass, not the card errand, does fishing/hunting); the congratulate line stays on the card, so the same 20-day round trip repeats every ~16 days |
| 3 | 363 | home_call "1 winter task" | none |
| 5 | 427, 436 | `armor` "Your defence is thin" to Fallen Star Market | bought nothing it could use |

**Sim artefact (fixed in tests/sim):** `home_call` walked to Qingshi, found no errand it could act on (`_act_on_hint` returns "" for
"Season task: Land ..." fishing/hunting lines, which only the season pass works), and the card line stayed, so it walked
home again and repeated. Now a home trip that did nothing at Qingshi sets `FirstHour.home_call_cooldown` (45 days). After:
11 legs; seed 2 dropped from 11 to 8 legs, and the idle market walk and the repeated congratulate loop (616/627, 674/686) are gone.

**Real card lines with no payoff (Follow-ups):**
- "Home to Qingshi (10 days): <season task>" names a fishing/hunt task the player cannot do on arrival, only at a pond/den elsewhere; the line should name where to do it or stay quiet (GUIDE).
- "Home to Qingshi (10 days): congratulate" persists after the congratulation was tried and failed; check why `Folk.congratulate` leaves the line up (GUIDE).
- "Your defence is thin" sends to Fallen Star Market (9 days) with nothing affordable/in grade there (content: C-447 blocked).

## GUIDE-335

`simulate_first_hour.gd -- --firsts 6 22 --floor-trace` (new flag: every ~5 days the Verdant Remnant is open and admits the player, one line per seed: floors cleared, next guardian odds, injuries, stones, rank of the card's "Floor n of the Verdant Remnant" line).

The brief's "never in 4/6" is stale: on main "second secret realm floor" is day 230/231 in seeds 4, 5, 6 (3/6) and never in seeds 1-3. The realm opens once in two years (days 200-260 of year 1; the next opening is day 2025), so every miss is a miss of that single 60-day window.

| Seed | Floors cleared at close | Why not floor 2 |
| --- | --- | --- |
| 1 | 0 | Wolf odds 61 on day 201-218, never entered; a broken-bones injury on day 226 (odds 0) lasts to day 254 |
| 2 | 0 | Injured on day 219 (odds 3-12) for the rest of the window; stage 6-7 |
| 3 | 0 | Wolf odds 78 but only 3-9 stones against the 10-stone entry; injured on day 245 |
| 4 | 3 | Floor 2 on day 230; floor 3 at odds 59 on day 257 |
| 5 | 2 | Floor 2 on day 230; injured on day 245 (ape odds 68 -> 0) |
| 6 | 2 | Floor 2 on day 230; injured on day 253 (ape odds 68 -> 0) |

Biggest fixable cause: the "Back for the next floor" line (GUIDE-326) only lived in the quiet-card "Coming up" slot, so it showed in 0 of 6 seeds' cards (rank 0 on every sampled day; with the untried-feature slot it would sit at rank 10-12). Fixed in `Guidance`: `open_next_floor_line` puts a fair (>= 40 in 100) next floor of an open, delved realm at the top of the card (after an injury line), rank 1-3 in the trace. Also removed a doubled "the the" in that line.

Not fixed here (Follow-ups): seeds 1-3 miss floor 1 itself, through the 10-stone entry (seed 3) and expulsion/fight injuries in the window (seeds 1, 2, 5, 6); the guardian odds are not the limit (>= 60 in 5/6 seeds on the day the realm opens).

## SIM-064 (2026-12-01): year two, again

`simulate_first_hour.gd -- --firsts 6 22 --hint-rank` on main (same command as SIM-056; the runs end on days 1000+ now that the player does tasks, so the stretches below are clipped to days 360-720). Targets: no dead stretch over 90 days in >= 4 seeds (**missed: 0/6**); year-2 season task in >= 4 seeds (**met: 4/6**).

| first (day) | seed 1 | seed 2 | seed 3 | seed 4 | seed 5 | seed 6 | SIM-056 median |
|---|---|---|---|---|---|---|---|
| year-2 first season task | 433 | never | never | 430 | 421 | 421 | never |
| first winter season task | 686 | 666 | 645 | 672 | 659 | 676 | n/a |
| first year-end gathering | 338 | 342 | 342 | 339 | 339 | 340 | n/a |
| first foundation attempt | 797 | 515 | 900 | 743 | 353 | 1018 | 454 |
| first sect promotion | 395 | 197 | 205 | 244 | 200 | 165 | 322 |
| second secret realm floor | never | never | never | 230 | 230 | 231 | never |
| first crafted item sold | never | never | never | never | never | never | never |
| first practice level / sect-mate request done | never | never | never | never | never | never | never |

Three longest dead stretches in days 360-720 (clipped):

| seed | stretches (days, length, activity) |
|---|---|
| 1 | 499-590 (91; meditation 89, missions 2); 433-499 (66; meditation 35, travel 20); 636-686 (50; work 22, join_outing 18) |
| 2 | 515-606 (91; meditation 67, travel 16); 427-515 (88; meditation 69, work 12, breakthrough try 7); 606-666 (60; meditation 36, work 22) |
| 3 | 537-645 (108; meditation 76, travel 20, work 8); 450-537 (87; meditation 68, work 15); 363-421 (58; meditation 40) |
| 4 | 447-672 (**225**; work 135, meditation 83, refine 6); 360-430 (70; work 50, meditation 35); 675-720 (45) |
| 5 | 548-659 (111; meditation 80, join_outing 18, work 6); 421-505 (84; meditation 38, work 20, travel 18); 659-720 (61) |
| 6 | 495-592 (97; meditation 95, missions 2); 592-676 (84; meditation 46, work 32); 421-484 (63) |

Versus SIM-056 the longest stretch fell in seeds 1 (127 -> 91), 2 (110 -> 91), 3 (112 -> 108), 5 (187 -> 111) and 6 (127 -> 97) and rose in seed 4 (116 -> 225). Seeds 1, 2 and 6 miss by 1-7 days.

Top card lines (SIM-060, pooled "days shown", % at rank 1-2): "Practise ..." 359 (72%), "Grow closer" 166 (1%), "Make a friend" 153 (13%), "Invite ..." 150 (1%), "Meditate beside ..." 140 (0%), "Home to Qingshi (" 127 (33%), "Become friends" 116 (37%). "Meditate beside", "Invite" and "Grow closer" still sit at rank 3+ for 140-166 days.

Follow-ups (one per miss):
- Seed 4, days 447-672 (225 days; work 135, meditation 83): the player grinds paid work for 135 days; check whether a work-loop sim artefact (work chosen over any card line) or a real card gap (nothing else on the card days 447-672) keeps it there.
- Seeds 1, 2, 6 (91, 91, 97 days; meditation 67-95): all just over the line, all pure meditation after the first promotion; the "Meditate beside", "Invite" and "Grow closer" lines are shown 140-166 days each at rank 3+. Raise one of them to rank 2 when nothing bigger is open and measure.
- Seeds 3 and 5 (108, 111; meditation 76-80 plus travel/outing): same pattern, plus an 18-day join_outing in seed 5.
- Year-2 season task misses in seeds 2 and 3 (never): the first winter task is done on days 645-686 in all seeds, so these two skip the spring-autumn sets; check what keeps seeds 2 and 3 from the autumn/spring tasks (sim or card).
- Still never in 6/6: first crafted item sold, first practice level, first sect-mate request done; second secret realm floor in seeds 1-3 (GUIDE-335 Follow-ups).

## SIM-066

Cause (traced with a debug print of `Guidance.hints` on arrival, seed 2 days 532-714): the game, not the sim. The friend's
"Congratulate Hunter Ma on Qi Refining (22 days left)" line was in the hints but ranked 6th-7th (behind the season task,
"Today in Qingshi", lecture, grow closer, "defence is thin"), and the card shows only the first 2 hints, so the sim's errand
scan (and a player) never saw it, while `home_call_hint` kept promising it. `FolkNews.congratulate` itself clears the entry.
Fix: `Guidance.hints` now moves the in-region congratulate line into the leaders block (right after the urgent lines).
Unit test `test_congratulate_leads_on_arrival`. Not re-measured here (the 6x24 `--trips` run takes ~25 min): re-run it in SIM-064.

## SIM-067 (2026-12-03): the season tasks the hints player missed

`simulate_first_hour.gd -- --firsts 6 12` (hints player, 6 seeds), seeds finishing each year-1 task. The new "SIM-067: why season
tasks stayed open" list in the report gives the last reason per seed.

| task | before | after |
|---|---|---|
| summer_bass | 2/6 | 6/6 |
| summer_grass | 2/6 | 6/6 |
| summer_boats | 0/6 | 6/6 |
| autumn_roach | 0/6 | 6/6 |
| autumn_fox | 0/6 | 6/6 |
| autumn_market | 0/6 | 6/6 |
| winter_perch | 0/6 | 5/6 |
| winter_wolf | 0/6 | 3/6 |
| winter_lanterns | 0/6 | 6/6 |

(Spring unchanged 6/6. Year 2: summer_koi 0->6/6, summer_boar 0->6/6, autumn 0-3 -> 4-6/6, winter 1 -> 5-6/6.)

**Every miss was the sim, not the game** (each task has a non-empty `SeasonTasks.where` in every season):
1. The hints player joins a sect and lives at Azure Peak, and the pass only looked within 6 days of where they stood ("no place in
   reach" for the Qingshi jetty, stall and festival). It now also goes to the place `where_region` names (up to 12 days away).
2. `_go_to` used a single `travel` call, which fails on a two-leg road (Azure Peak to Qingshi); it now walks leg by leg.
3. Roaming beasts were never fought (autumn_fox: the boar roams the marsh in autumn). The pass now walks the region's paths a day
   at a time (8 days) and engages the roamer.
4. The festival watch returned early once the season's set was "done", so the next season's festival (lanterns on winter day 1,
   boats on summer day 1) was never planned; the stall wait counted days from before the walk (the stall was shut on arrival).
5. winter_wolf: the year-1 boar is only found by exploring Village Outskirts in winter (an encounter, not a roamer); 3 explore trips a week
   found it in 1/6, 16 in 3/6. If it should be easier for a real player, that is content (weight of the boar encounter in winter).

Side effect to note: the pass now spends more days early, so "first technique" moved from median day 24 to 29 (the weekly pass
walks and explores before the card is read); first fight won (6) and first stage up (46 -> 45) did not move.

Follow-up for the planner: winter_wolf at 3/6 sits on the target; a content task could raise the winter boar encounter weight.
