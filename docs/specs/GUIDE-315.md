# GUIDE-315: Close enough to join (systems)

Reference: Tale of Immortal's raising an NPC's affinity before inviting them into your sect (mechanics only: no names, story or art).

## Why
GUIDE-312 measured (sim, `--firsts 6 12`): the only friend the sect would take (rogue, cultivating, e.g. `disciple_bai`) stalls
at favor ~42 because lending stops at `lend_a_hand.max_favor` (45) and the "Grow closer" line that would carry them on to
`friend_invite.min_favor` (60) is ranked 3rd or lower on every day it is shown (SIM-049 hint-rank: "Grow closer" 168 days,
0% in the top 2). So "first friend joins your sect" never happens and the whole sect-mate chain (outing, sect-mate requests,
year-end guests) stays unseen. The numbers are fine (tea +3/week reaches 60 in ~6 weeks); the card never shows the way.

## What to build (src/core/systems/guidance.gd, src/core/systems/friend_invite.gd)
1. `FriendInvite.invite_candidate(player, data, flags, people: Dictionary, favor: Dictionary) -> String`: the npc id the
   GUIDE-312 waiting line would name when the **only** missing condition is favor (rogue, cultivating, not invited, the sect
   accepts their realm and alignment, player rank >= `min_player_rank`, Friend tier <= favor < `min_favor`); highest favor
   wins, ties by npcs.json order. "" otherwise. Pure, static, typed. Reuse `waiting_reason`'s checks rather than copying them
   (extract a private helper if needed).
2. `grow_closer_hint` (~2987): when `invite_candidate` is not "", target that friend instead of the highest-favor Friend
   (still only while they are below the limit) and append ` so they would join your sect` after the closing `)` of the
   tea line / gift line, e.g. `Grow closer: share tea at Bai Qingwu's (favor 42/60) so they would join your sect.` Keep
   the line's head exactly as today so the regexes at ~705/730 (short forms) and the sim keep matching.
   Keep the total line <= 96 chars; if longer, drop the suffix.
3. While that candidate line is generated, `friend_invite_hint` returns "" for the same friend (no two lines about one friend).
4. Rank: in the GUIDE-303/307 "leaders" block (~1386) add the candidate grow-closer line (only the candidate version, only
   when tea is available today or the gift is in the bag) so it sits right after the urgent block, i.e. in the first 2 when
   no urgent line shows. Do not lead it over `home_call` or the sitting line (append after them).
5. The sim (tests/sim/simulate_first_hour.gd) already acts on "Grow closer: share tea" lines it reads in the top 2; check it
   still does with the suffix and fix the match if not (<= 10 lines).

## Tests (tests/unit/test_guidance_*.gd, whichever holds grow_closer tests; grep `grow_closer_hint`)
- candidate chosen over a higher-favor Friend who could not join (already in a sect / mortal);
- suffix present only for the candidate; line head unchanged; <= 96 chars;
- no candidate when the player's rank is too low (the waiting line keeps saying rank) or favor >= min_favor;
- `friend_invite_hint` empty while the candidate grow-closer line is shown;
- ranking: with a candidate and no urgent line, the line is in `next_steps(...)`'s first 2.

## Acceptance
`tools/test.sh` ALL CHECKS PASSED. Run `simulate_first_hour.gd -- --firsts 6 12 --hint-rank` and paste in the commit: the
"Grow closer" rank1-2 share (was 0%) and "first friend joins your sect" per seed (was never; target: at least 2 of 6 seeds).
Hint ranking only, no balance numbers change: no `tools/balance.sh --check`. If 0 of 6 still join, report the top friend's
favor on day 250 per seed and stop (Follow-up; the planner then decides on `min_favor`).
