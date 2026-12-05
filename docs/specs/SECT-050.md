# SECT-050: Inner Disciple is won at the outer contest

Role: systems. Owner decision: DESIGN.md "Owner answers 2026-12-05" (SECT-046): "A player who starts as an Outer Disciple is
promoted to Inner Disciple by winning the sect's outer disciple tournament (against fellow outer disciples), not by a trial
fight against an examiner." Reference: Tale of Immortal's sect grand competition (mechanics only: the yearly bracket among
same-rank disciples decides who rises).

Today rank 1 of every sect (Inner Disciple / Blood Disciple / Steward) needs lifetime contribution 250-300 **and** a trial
(azure_sword_examiner, blood_pit_gladiator, pavilion_vault_guard). The yearly outer contest (SECT-038, `contest` block in
data/sects.json: 2-3 never-lethal rounds in one month, rank <= 1 may enter once per calendar year) only pays prizes.
`Sects.record_contest(...)` already returns `champion` (every round won), see game_state.gd ~3956.

## 1. Data (data/sects.json)
- New optional rank field `"by_contest": true` (rank index >= 1, not with `trial`, at most one rank per sect, and the
  sect must have a `contest` block). Validate in `GameData._validate()` (or wherever ranks are validated; grep
  `"trial"` in src/core/game_data.gd) and document it in `_doc` next to `trial`.
- Rank 1 of all three sects: remove `trial`, add `"by_contest": true`. Keep `contribution` as written: it now only
  orders ranks and is **not** a gate for a by_contest rank (see 2). Keep `min_realm`/`min_stage` gates if present (none
  today at rank 1).

## 2. Rules (src/core/systems/sects.gd)
- `auto_promote` / `add_contribution`: never climb into a `by_contest` rank (treat it like a trial rank). Ranks above it
  still need their own contribution and trial.
- `promote_by_contest(c, data) -> bool`: if `c` holds rank (by_contest_rank - 1) and meets that rank's min_realm/min_stage,
  set `c.sect["rank"]` to it, reset `trial_losses` (as a promotion does), and return true. Called from the champion branch
  of the contest flow (game_state.gd ~3956, the outer contest only: `contest_kind` outer). A champion who is already
  rank >= 1 gets nothing new (prizes as today).
- `rank_needs` / `rank_requirement_reason` / `check_promotion` for the next rank when it is by_contest: one need line
  "Win the outer-sect contest (<Month name>)" using the contest month (grep how `contest_line` names the month).
  `check_promotion` returns "Inner Disciple is won at the outer-sect contest." (rank name from data) so the old trial button
  never opens a fight for it. `needs_trial` is false for it.
- Hints and cards that say "promotion trial" for rank 1 (grep `trial_advice`, `trial_foe`, `needs_trial` callers in
  src/core/systems/guidance*.gd and first_hour*.gd; 9 call sites outside sects.gd) must now point at the contest:
  trial_enemy is "" for that rank, so most fall silent by themselves; where a guidance line used the trial to say what
  to prepare, use the contest's first foe instead (existing contest odds helpers).
- Save compatibility: a save already at rank 1+ keeps its rank. A save with `trial_losses` for rank 1 is harmless (reset
  on the contest promotion). No SAVE_VERSION bump (no new fields).
- NPC promotion (`npc_promote`) is unchanged.

## 3. GameState
In the champion branch post one line: "Champion of the outer-sect contest: you are now an Inner Disciple of <Sect>."
(rank name from data), emit the same signal a trial promotion emits (grep `rank_changed` or what `attempt_promotion`
emits) so the HUD and journal update.

## Tests
- tests/unit/test_sects*.gd: contribution 1000 at rank 0 does not auto-promote into a by_contest rank; a champion at rank 0
  becomes rank 1; a champion at rank 1 stays rank 1; a loss (not all rounds) promotes nobody; validation rejects
  `by_contest` together with `trial`, on rank 0, and on a sect without `contest`.
- GameState integration (tests/unit/test_game_session.gd style): win every round of the outer contest at rank 0 with a
  forced rng or test foes -> rank 1 and the line posted.
- Rank needs line names the contest month.
- Update any test that expected the rank-1 trial (grep `azure_sword_examiner`, `blood_pit_gladiator`,
  `pavilion_vault_guard` in tests/).

## Balance
This moves sect promotions: run `tools/balance.sh --check` and refresh the sect sections (sect_year first promotions).
Paste the first-promotion days per sect before/after in the commit. If no seed becomes champion within its first contest
month, say so under Follow-ups (the contest's power_mults are the knob, a content task).

## Acceptance
In all three sects rank 1 is reached only by winning every round of the yearly outer contest; the sect screen and the card
say so; ranks 2+ unchanged. tools/test.sh green.
