# FOUND-008: The first gate forgives

Role: systems. Reference: Tale of Immortal's and Amazing Cultivation Simulator's breakthroughs (a failed early breakthrough
costs time, a failed late one can cripple; mechanics only).

## Why
SIM-099 (docs/specs/SIM-099-result.md): a weak-root newcomer's first Qi Refining attempt is 0.79, and each failure costs 30%
of the qi plus a 60% chance of a "breakthrough_failure" injury (Qi Deviation, cultivation x0.5-ish), so every retry is another
30-35 days and the worst seed reaches the first stage on day 150 (median 33). That is the first hour's most frustrating moment
and it teaches nothing. Planner default (DESIGN.md "Planner defaults 2026-12-07"): the mortal gate forgives; failures from
Foundation upward stay as harsh as now.

## Change
1. `data/realms.json`: new optional realm field `failure_injury_chance` (0..1): when set on the realm broken INTO, it replaces
   `injuries.json` `sources.breakthrough_failure.chance` for that attempt (fortune still reduces it as `Injuries.roll` does).
   Document it in the file's `_doc`; validate it in `GameData._validate()` (0 <= x <= 1) and parse it into `RealmDef`
   (default -1.0 = use the source chance).
2. `qi_refining`: `failure_qi_loss` 0.3 -> 0.15 and `failure_injury_chance` 0.0. Leave every other realm unchanged.
3. `src/core/systems/cultivation.gd` (`attempt_breakthrough`, ~line 256): when the next realm's
   `failure_injury_chance >= 0`, roll the injury with that chance (add `Injuries.roll(c, data, source, rng, chance_override := -1.0)`
   or check it here before calling roll; keep one rng draw order for the default path so other sims don't shift).
   Also the stage-breakthrough path at ~line 196-209 if it uses the same source (check; stage failures inside a realm use
   the current realm's loss).
4. `src/core/systems/guidance.gd` ~line 5074 shows the injury chance before an attempt: use the same per-realm chance (a
   `Cultivation.failure_injury_chance(c, data) -> float` helper used by both), so the card says "no injury risk" (or omits
   the injury part) at the mortal gate.
5. `years_to_next_realm` and the line at ~277/363 already read `failure_qi_loss`: no change needed beyond the data.

## Tests (tests/unit/test_cultivation.gd or a new file)
- A mortal at the gate with forced failure (rng seeded so the roll fails, or chance forced low) loses 15% qi and gains no
  injury over 50 seeded attempts.
- A Qi Refining 9th Layer cultivator failing into Foundation still gets injuries at the source chance (some of 50 attempts).
- Validation: `failure_injury_chance: 1.5` fails.
- The pre-attempt card line for a mortal does not mention an injury chance.

## Balance
This changes numbers the sim measures: run `tools/balance.sh --check`, refresh the first-hour and time-breakdown sections,
and paste the misty_forest/qingshi first-stage worst-seed day before/after in the commit (SIM-099 measured worst 150).
Expected: worst ~90 days, median unchanged.
