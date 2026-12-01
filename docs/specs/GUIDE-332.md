# GUIDE-332: the quiet year has a next thing

Role: systems. Reference: Tale of Immortal (between breakthroughs the game always offers a teacher, a friend or a
market to visit) and Stardew Valley's "there is always one more small goal" pacing; mechanics only.

## Why (measured)
- SIM-056 (docs/specs/SIM-037-result.md "SIM-056"): days 360-720 are 100+ day stretches of meditation in every seed. The
  only card line at rank 1-2 is "Home to Qingshi (...)". Lines shown for 100-200 days and **never at rank 1-2**:
  "<Name> can teach you ..." (214 days, 2%), "Meditate beside ..." (172, 0%), "Grow closer ..." (118, 0%).
- SIM-060: the fighting-style teacher line never ranks 1-2 in any seed while no seed holds a style.
- SIM-056: "first crafted item sold" is `never` in 6/6 seeds; nothing on the card says crafted goods sell.
- GUIDE-309 already has the right hook: `Guidance.quiet_first_hint` (src/core/systems/guidance.gd ~3687) gives the quiet
  half-year (stage 30+ days of meditation away) one slot right after the friends block, but only for a first craft and a
  first secret realm. Once both are done (most seeds by day ~250) it returns "" and the quiet card has nothing.

## Change
Extend `quiet_first_hint` (keep its signature; keep the existing craft and realm branches first) with three more
candidates, tried in this order after the existing ones return nothing:
1. **A fighting style.** No combat technique known (`_any_practised` is about levels; use "knows no technique of kind
   combat"): return the existing style-teacher line text exactly as the card builds it today (reuse the function that
   makes "<Name> in <Region> can teach you <Tech> (N days away)." / "<Name> can teach you <Tech> ..."; grep GUIDE-245 /
   GUIDE-238), so the HUD short-form regexes at ~750-769 still shorten it. Skip when the teacher is more than 6 days away.
2. **Sell what you made.** The bag holds crafted goods (items any recipe in data/recipes.json produces) worth >= 20 stones
   in total at a shop in this region or one road away (use the shop price function `Items`/`Shops` already use for the
   sell screen; grep `sell_price`): "Sell your 3 Qi Gathering Pills at <Place> for about 45 stones." Keep items the
   player needs for an open season task, commission or friend request (reuse the reserve check GUIDE-330/WU-685 use;
   grep `asked_of_you`). Only after `items_crafted >= 1`. A new LifeStats counter is NOT needed.
3. **A friend's company.** The best of the existing "Meditate beside <Name> at <Place>" or "Grow closer: share tea at
   <Name>'s" lines the card already builds this day (call the existing builders; don't write new text).
Return the first non-empty one. Each must also respect the existing rule that `quiet_first_hint` is "" when the next stage
is near, for mortals, and when `today < 0`.

Do not change the order of any other card line. Do not remove the old lines from their old slots; `hints()` already
de-duplicates exact repeats (check: if not, skip the later copy).

## Tests (tests/unit/test_guidance_quiet.gd or the existing GUIDE-309 test file; grep `quiet_first_hint` in tests/)
- crafted + realm done, no combat technique, teacher 2 days away: returns the teacher line; the HUD short form still
  matches (call the short-form function on it).
- same, teacher 9 days away: falls through to the next candidate.
- a style known, 4 crafted pills in the bag selling for >= 20 total at a shop here: the sell line, with the count, the
  item name (plural via `Text`), place and stones; 1 pill worth 6: "".
- a pill that an open friend request needs is not offered for sale.
- nothing else qualifies but a friend line exists: returns that friend line unchanged.
- near stage (stage goal hint ""): "" for all of the above.

## Measure (required)
Run `tests/sim/simulate_first_hour.gd -- --firsts 6 22 --hint-rank` before (main) and after. Append section "GUIDE-332"
to docs/specs/SIM-037-result.md: the days at rank 1-2 for the three line kinds, and the firsts rows "first practice level",
"first crafted item sold", "first shared meditation", per seed, before/after. If the --firsts test player does not act on
the sell line, teach `_follow_card` in tests/sim/first_hour.gd to sell (call the GameState sell action) when it ranks 1-2.

## Acceptance
- Each of the three kinds reaches rank 1-2 on at least 20 days in at least 3 seeds in the after run.
- "first crafted item sold" is reached in >= 3 seeds (or a Follow-up says why not).
- tools/test.sh passes. No balance check needed (card wording/order only), unless you change data.
