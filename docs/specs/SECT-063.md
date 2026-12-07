# SECT-063: Fellow outer disciples in the outer contest

Role: systems. Reference: Tale of Immortal's sect grand competition (you face named fellow disciples, bracket by bracket),
mechanics only: no names, text or art from it.

## Why
Owner answer 2026-12-05 (DESIGN.md "Owner answers", SECT-046): an Outer Disciple becomes Inner Disciple by winning the
sect's outer disciple tournament **against fellow outer disciples**. Since SECT-050 the contest decides rank 1, but its
rounds are still fought against generic data foes: Azure Cloud's bouts are a "Drunk Bully Disciple", an "Old Village Boxer"
and a "Testing Senior"; Blood Lotus's second bout is a "Caravan Raider"; the Pavilion's last is a "Pavilion Vault Guard".
A villager boxer or a caravan raider has no place in a sect's own tournament, and none of them has a name (owner: every
person the player meets has a personal Chinese name, C-467).

## What to build
1. **New contest foes in data/enemies.json**, one per current round, each a stat-for-stat copy of the foe it replaces
   (same realm, stage, power_mult, stats, moves, element; `rewards` empty), so every win chance and the balance baseline
   stay exactly as they are (C-472 tunes them afterwards). Ids and display names (a style, not a person):
   - azure_cloud_sect: `azure_outer_novice` "Azure Cloud Outer Disciple" (copy of drunk_bully_disciple),
     `azure_outer_swordsman` "Azure Cloud Sword Disciple" (village_boxer), `azure_outer_senior` "Azure Cloud Senior Outer
     Disciple" (sect_senior_tester).
   - blood_lotus_sect: `blood_outer_novice` "Blood Lotus Outer Disciple" (drunk_bully_disciple), `blood_outer_reaver`
     "Blood Lotus Reaver Disciple" (caravan_raider), `blood_outer_pitfighter` "Blood Lotus Pit Disciple" (blood_pit_gladiator).
   - myriad_treasure_pavilion: `pavilion_outer_clerk` "Pavilion Outer Disciple" (drunk_bully_disciple),
     `pavilion_outer_warden` "Pavilion Warden Disciple" (pavilion_vault_guard).
   Give each a one-line `description` and a `defeat_line` ("{foe} bows out of the ring." style; spar foes yield, see C-455).
   Add `"contest_only": true` if enemies.json has a flag that keeps a foe out of region rosters/bounties; otherwise make
   sure no region, bounty or encounter lists them (test_data_references). Point each sect's `contest.foes` at the new ids.
   Leave the old enemies in place (other content uses them).
2. **A named fellow disciple per round.** New `Sects.contest_opponent(c, data, index, total_days) -> Dictionary` in
   src/core/systems/sects.gd: `trial_opponent(data, round.foe, round.power_mult)` plus
   - `"name"`: "<Full Name>" from `Names.roll_full_name(data, gender, rng)`, gender from `Names.roll_gender`, with a local
     `RandomNumberGenerator` seeded from `hash([sect_id, Calendar.year_of(total_days), index, "contest"])` so the same
     round of the same year always has the same person (card, fight, messages and sim agree) and next year brings new
     faces. Reroll (max 8 tries) when `Names.is_reserved` or the name equals a named NPC's (`data.npcs`) or another
     round's name this year.
   - `"style"`: the enemy's display name ("Azure Cloud Sword Disciple"), `"proper_name": true`, `"gender"`.
   Name format everywhere the foe is named: `"<Full Name>, <style>"` on the card's round rows and the bout result,
   `"<Full Name>"` in short messages ("Round 1 won against Gao Ming."). Put both formatters in Sects
   (`contest_foe_label(foe) -> String`, `contest_foe_short(foe) -> String`).
3. **Use it everywhere a contest round is shown or fought** (grep `contest_round(`): `GameState._contest_foe` (keep the
   SECT-044 rival in the last round), `SectContestCard.ladder_lines` and `open` (need `today`: `open` has it; give
   `ladder_lines` a `today: int` parameter), `Guidance._worst_contest_round` / `contest_preview` (the advice line can say
   "vs Gao Ming"), and tests/sim/sect_year.gd and screenshot_first_hour.gd's contest flags. Replace hard-coded test foe
   names ("Sect Elder's Disciple") only where a test asserts them.
4. **Combat stays the same**: `proper_name` already makes a beaten spar foe "yield" (Combat ~260); check the defeat line
   and the "won against" message read right with a person's name ("Gao Ming yields.").
5. The trial card / odds wording (TrialCard.odds_line) is unchanged.

## Edge cases
- Rogue or no contest: `contest_opponent` returns `{}` like `contest_round`.
- The inner contest (SECT-052, `is_inner_contest`) uses the same function: its foes keep their data names if they are not
  outer-disciple styles? No: name them too (they are fellow inner disciples); the style text comes from the enemy name.
- Saves: nothing persistent (names are derived from the seed). No SAVE_VERSION change.
- Determinism: no global randf; the seeded local rng is created inside the function from the hash.

## Tests (tests/unit/test_sects*.gd or a new test_contest_opponents.gd)
- Same (sect, year, index) -> same name; another year -> a different name in at least one of 3 rounds.
- No name is reserved, equals a named NPC, or repeats within a year (all three sects, 20 years).
- `Combat.win_chance` against `contest_opponent` equals the old foe's chance at the same power_mult (stat copy check) for a
  fixed QR3 character, every round of every sect.
- Every new enemy id is used only by a contest block (no region/bounty/encounter lists it).
- GameState integration (tests/unit/test_game_session.gd style): enter the contest in its month, the first bout message
  names the round's person ("Round 1 won against <name>" or the loss line), and `ladder_lines(..., today)` row 1 starts
  "Round 1: <name>, Azure Cloud Outer Disciple".

## Acceptance
- tools/test.sh prints ALL CHECKS PASSED.
- `tools/balance.sh --section "sect year"` shows no change (stat copies); paste it. If anything moves, the copy is wrong.
- Render `screenshot_first_hour.gd -- --sect-contest=azure_cloud_sect` at 1280x800, open sect_contest.png and
  sect_contest_result.png, and name them in the commit.
