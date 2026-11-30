# GUIDE-324: A first fighting style within reach

Role: systems. Reference: Tale of Immortal's martial-art learning (a master teaches once you are close to them, or you buy a
manual); mechanics only.

## Why
GUIDE-321 (c43a5b6) made `quiet_first_hint` return `fighting_hint` while the player knows no combat style. In `--firsts 6 12`
the teacher line ("Hunter Ma can teach you Iron Fist (favor N/15)") shows on ~98 days, but "first practice level" is still
`never` in 6/6 seeds: the test player reaches the teacher and never earns the favor. A real player reading the same line has
the same problem when the favor gap is large: nothing says how long it takes, and the 15-stone Iron Fist manual sold in the
same village is hidden because `fighting_hint` prefers a near teacher over any manual.

## Change (src/core/systems/guidance.gd, ~5392 `fighting_hint`)
1. When the teacher is near and the favor gap is large, offer the manual as well. Define "large": the teacher's favor gap
   (`style_teacher` entry: favor needed minus current) is more than 6 **and** `first_combat_manual(c, data, region_id)` is
   sold in this region (non-empty `merchant`). Then the line becomes
   `"<teacher line without the final '.'>, or buy the <manual name> at <merchant> for <price> stones<gap>."`
   where `<gap>` is `_manual_gap` (" (N more stones)" or ""). Keep `_realm_locked_clause` at the end as today.
   Put the threshold in a `const TEACHER_FAVOR_PATIENCE := 6` with a `##` comment.
2. When the player already holds enough stones for that manual (gap 0) and the teacher's favor gap is > 6, the manual leads:
   `"Buy the <manual> at <merchant> for <price> stones, or <teacher> can teach you <tech> (favor a/b)."`
3. Unchanged: a far teacher still yields to a manual sold here; no teacher -> manual line; no manual and no teacher -> "".
   Use the existing helpers (`style_teacher`, `style_teacher_hint`, `first_combat_manual`, `first_combat_hint`); do not
   duplicate their lookups. Read the shapes of their return dictionaries before writing; field names above are descriptive.

## Sim test player (tests/sim/first_hour.gd, or wherever the test player acts on hint lines; grep "can teach you")
- On a line containing ", or buy the " / "Buy the ": if it holds the price, walk to the merchant and buy the manual
  (the same GameState call the existing manual branch uses), then study it the way the existing branch does.
- On a plain teacher line: talk to the teacher once per day it stands next to them and give one liked gift when one is in
  the bag (reuse the existing gift/chat branches if present; else add the smallest version).

## Tests (tests/unit/test_guidance*.gd, next to GUIDE-321's tests)
- Near teacher, favor gap 10, manual sold here, 5 stones -> line has the teacher text and ", or buy the" and "(10 more stones)".
- Same, 20 stones -> line starts with "Buy the".
- Near teacher, favor gap 3 -> plain teacher line (no "buy").
- Far teacher + manual sold here -> manual line (unchanged).
Each test must assert its setup first (the reviewer has flagged guarded asserts three runs in a row).

## Acceptance
- `tools/test.sh` passes.
- `--firsts 6 12`: "first practice level" is not `never` in >= 3 of 6 seeds; paste the row before and after in the commit.
Hint-only change: no `tools/balance.sh --check`.
