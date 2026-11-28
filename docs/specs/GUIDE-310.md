# GUIDE-310: Firsts over repeats on the Next steps card

Role: systems. Reference: Stardew Valley's quest log and Tale of Immortal's sect life (mechanics only: a new thing to try is
offered before a routine you already know). No balance check (hint order only), but paste sim numbers (see Acceptance).

## Problem (SIM-048, docs/specs/SIM-037-result.md "SIM-048")
The HUD card shows the Goal line plus the first 2 `Guidance.hints` lines. In the sect year those 2 slots are held, month after
month, by the hall's open lecture ("Lecture at ...", pinned by GUIDE-292/GUIDE-297) and the spar line or an errand. So, for a
player who only reads the card:
- "Become friends: lend <sect-mate> a hand (favor n/40)" / "Make a friend: lend ..." is always rank 3+: no Friend forms in a
  first year (0/6 seeds), so no shared meditation, no sect-mate favors, no outing companion (FOLK-060/061 never reached).
- the spar line is rank 2 but the lecture line is acted on first; first spar never.
- the practice lines ("Good for practice: work on <tech>.", "Practise <style> on the Techniques screen: ...") rank 8+;
  first practice level never.
- "Home to Qingshi (" ranks 3+ on 9 of 24 days shown.

## Change
In `src/core/systems/guidance.gd`, add one final pass at the end of `hints()` (after the GUIDE-303/307 lead re-placement,
before the limit is applied; check where `limit` truncates and run before it so a candidate at rank 3-5+ is still in `out`;
if `out` is already truncated, run the pass on the untruncated list):

```gdscript
## GUIDE-310: once a routine line (the lecture after 2 visits) holds one of the card's first 2 slots, a never-done "first"
## line further down takes slot 2 (index 1), rotating weekly between the firsts so each gets seen.
static func _firsts_over_repeats(out: PackedStringArray, c: CharacterData, today: int, lecture_lead: String) -> PackedStringArray
```

Rules:
1. **Repeat lines** (may be pushed down): the `lecture_lead` line when `LifeStats.get_stat(c, "lectures_attended") >= 2`.
   (Keep it to the lecture for now; list other routine lines you noticed under `Follow-ups:`.)
2. **First lines** (candidates, in this base order), each only when present in `out` at index >= 2:
   - the friend line: begins with "Make a friend: lend " or "Become friends: lend " (make_friend_hint);
   - the spar line from `first_spar_hint` (it only exists while `_has_sparred(c)` is false);
   - the home call `home_call_hint` line (begins with "Home to ");
   - a practice line ("Good for practice: work on " or "Practise ... on the Techniques screen") only while no learned
     technique is above its first mastery level (reuse whatever `_lowest_mastery_technique` reads).
3. If no repeat line sits at index 0 or 1, or no candidate exists, return `out` unchanged. Never move a line above
   "You are ready to break through" or the GUIDE-147 Creation Artifact lead; if one of those holds index 0, the repeat line is
   index 1 and the pick replaces it at index 1.
4. Pick `candidates[(today / 7) % candidates.size()]` (weekly rotation, deterministic, no rng), remove it and insert it at the
   repeat line's index; the repeat line moves to the index right after. Everything else keeps its relative order.
5. `today < 0` (callers without a day): skip the pass.

`visible_next_steps` and the HUD already read `hints()`, so the card and the hints sim (SIM-048) follow automatically.
The hints sim's sect-line exception (it acts on the lecture from the hall prompt) stays as is.

## Tests (tests/unit/test_guidance_firsts.gd, new)
Build a member at the hall region on a lecture-open day with a sect-mate acquaintance who would spar and accept a lend (reuse
helpers from the GUIDE-306/GUIDE-307 tests; grep `first_spar_hint` in tests/unit).
- `lectures_attended` 0: the lecture line stays in the first 2 (today unchanged behaviour).
- `lectures_attended` 3: the first 2 hold the lecture's replacement: on a day with `(today/7) % n == 0` the friend line is
  at index 0 or 1; 7 days later the next candidate (spar) is; the lecture is still in `out`.
- after `_has_sparred` is true, the spar line is no longer a candidate (rotation over the rest).
- a "You are ready to break through" line at index 0 stays at index 0.
- `today = -1` returns the list unchanged.
Run the existing test_guidance* suites: fix only expectations that assert the old lecture-in-first-2 order for players with
2+ lectures, and name each one in the commit.

## Acceptance
`tools/godot.sh --headless --path . -s res://tests/sim/simulate_first_hour.gd -- --firsts 6 12 --hint-rank` (see SIM-048 in
docs/specs/SIM-037-result.md for the exact flags used): first Friend in >= 4/6 seeds, first spar >= 4/6, first practice level
>= 3/6 within the year; first trip home not later than SIM-048's. Paste the before/after table as section "GUIDE-310" in
docs/specs/SIM-037-result.md. If an acceptance line misses, land anyway when tests are green and put the numbers under
`Follow-ups:`.
