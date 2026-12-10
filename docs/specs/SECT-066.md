# SECT-066: Rank 2 within reach (spec)

Role: systems. Reference: Tale of Immortal's sect ranks (an inner-disciple exam you prepare for and pass within a few
years), mechanics only. Planner 2026-12-10.

## Why
DESIGN.md "Planner defaults 2026-12-07": a diligent rank-1 disciple who meets the monthly duty and takes the best missions
reaches sect rank 2 about 2-3 years after rank 1, once at Foundation. QA-263 (docs/specs/QA-263-result.md) ran
`sect_year.gd -- 3 1825 --ladder-report --injury-report`: **no seed in any sect reaches rank 2 in 5 years**, and where rank-2
contribution became "ready" the trial odds were 0 in 100.

Careful: `tests/sim/sect_year.gd` (~line 117) records "ready" when the **contribution** is met only; it does not check the
realm gate (`min_realm: foundation_establishment`). The rank-2 examiners are Foundation cultivators
(azure_pavilion_warden Foundation 0; blood_pit_champion and pavilion_treasure_guardian Foundation 1), so a Qi Refining
player is rated ~0 against them by design. The real blocker may be "not at Foundation yet", "at Foundation but the examiner
is too strong", or both. Measure first, then fix the actual cause.

## Part 1: measure (always land this)
1. In `sect_year.gd`'s `--ladder-report`, extend the rank-2 record: besides `[day, odds]` at contribution-ready, record
   the first month-end where **both** gates are met (`Sects._rank_requirement_reason(...) == ""`, or a public wrapper if
   you need one: add `Sects.rank_gates_met(c, data) -> bool`, pure, with a test) with the day, the player's realm/stage,
   and `Combat.win_chance(pc, data, Sects.trial_foe(pc, data))`. Also print the trial attempts made and lost (the sim's
   trial policy: grep `pass_trial` / `trial` in tests/sim/first_hour.gd and sect_year.gd to see when the hints player
   fights the examiner) and the lesson ease at each attempt (`Sects.trial_lesson`).
2. Run `sect_year.gd -- 3 1825 --ladder-report` (all three sects) and put a table in
   `docs/specs/SECT-066-result.md`: per sect/seed: rank-1 day, contribution-ready day, Foundation day, both-gates day,
   odds at both-gates, attempts/losses, rank-2 day or "never".

## Part 2: fix the cause (land if green; else land Part 1 and list it under Follow-ups)
Target (planner default, see DESIGN.md "Planner defaults 2026-12-10"): at the first month both gates are met, a hints
player is rated **25-60 in 100** against the rank-2 examiner in every sect, and after the lesson ease of 3 losses
(18%) at least 45 in 100. Then, with the sim's trial policy, at least 2 of 3 seeds per sect reach rank 2 within 5 years
**if** they reach Foundation in that window.

Pick the matching lever, smallest first:
- **Examiner too strong at Foundation Early** (odds < 25 with both gates met): add an optional per-rank field
  `trial_power_mult` (float, 0.5-1.0, default 1.0) in data/sects.json `ranks[]`, documented in `_doc` and validated in
  `GameData._validate()`; `Sects.trial_foe` multiplies it into the `power_mult` it passes to `trial_opponent`
  (`trial_opponent(data, enemy_id, rank_mult * (1.0 - trial_lesson(c, data)))`). Tune per sect so the odds land in the
  band. Every odds display already goes through `trial_foe`, so the card and the fight stay in agreement: assert that
  in a test (card odds == `Combat.win_chance` with `trial_foe`).
- **The sim never attempts the trial** (odds fine but no attempt): fix the sim policy in first_hour.gd/sect_year.gd so the
  hints player challenges when the card's trial line says it is close (do not change the card).
- **Foundation is the gate** (no seed reaches Foundation before year 5 in that sect): do NOT change cultivation pacing
  (the owner's F-005d targets). Report it in the result file; the planner files the follow-up.
Do not change rank contributions (C-476 owns them) or the outer contest.

## Tests
- `test_sects.gd`: `trial_power_mult` defaults to 1.0; a rank with 0.8 gives a trial foe with 0.8x the power of the plain
  `trial_opponent` (with zero losses) and stacks with the lesson ease; validation rejects 0.3 and 1.2.
- `rank_gates_met` (if added): false below the realm, false below the contribution, true when both are met.
- Existing trial/odds tests stay green.

## Balance
This changes sim numbers: run `tools/balance.sh --check`, refresh the "sect year" section (and any other the change
explains), and put the before/after rank-2 table in the commit message.

## Acceptance
SECT-066-result.md has the table; either the odds band holds in all three sects (with the test above) or the commit's
Follow-ups name the real blocker with numbers. `tools/test.sh` prints ALL CHECKS PASSED.
