# GUIDE-312: The friend who would join, and what they wait for

Reference: Tale of Immortal (bringing a close NPC into your sect; the game tells you what the NPC still needs). Mechanics only.

## Why
SIM-049 (docs/specs/SIM-037-result.md, section SIM-049, gap 1): GUIDE-311's "Invite <name> to your sect" line is generated on
0 of 360 days in every seed, so nothing of the sect-mate chain (day out, sect-mate favor and request, outing companion) is ever
seen in a first year. The first Friend arrives on day 132-160, but `FriendInvite.offered()` (src/core/systems/friend_invite.gd)
or `decline_reason()` still says no. Which condition fails is not known yet.

## Part 1: find the failing condition (no code kept, write the result in the commit message)
Temporarily log in tests/sim/simulate_first_hour.gd, for each day 132-360 of seeds 1-6 (`--firsts 6 12`), for every named NPC at
favor >= 40: favor, `npc.is_rogue()`, `Npcs.cultivates(npc, data)`, player sect rank, `npc.realm_index` vs the sect's `min_realm`,
alignment vs the sect's range, and the world flag. Count which check blocks each Friend (favor >= `friend_invite.min_favor`).
Paste the counts table in the commit message. Expected suspects: Qingshi friends who do not cultivate (`Npcs.cultivates` false),
player rank 0 until the first promotion, friends below the sect's `min_realm`.

## Part 2: fix by the cause (pick what the counts show; keep it small)
- **Friend below the sect's realm or player rank too low** (a waiting condition): add `FriendInvite.waiting_reason(player, data,
  flags, npc, favor) -> String` that returns a short hint for a Friend who passes everything except rank or realm, and make
  `Guidance.friend_invite_hint` show it as a Next steps line: `"<name> would join the <sect short name> once you are rank 1"` or
  `"<name> would join once they reach <realm name>"` (<= 72 chars; GUIDE-311's short form keeps the name and verb). Show at
  most one such line, the friend with the highest favor. It never shows when the invite is already possible (GUIDE-311's line wins).
- **No Qingshi friend cultivates** (a content gap): do not change who cultivates in code. Instead mark it in the commit message and
  add the line for the cultivating friends the player can meet in year 1 (grep `cultivates` in src/core/systems/npcs.gd for the
  rule; if it reads a field in data/npcs.json, a list of 2-3 named Qingshi friends whose data would make them cultivators goes
  under Follow-ups for the content worker).
- **Several causes**: fix the biggest one, list the rest under Follow-ups.
- Never lower `friend_invite.min_favor` or `min_player_rank` (balance; that is the owner's call).

## Tests (tests/unit/test_friend_invite.gd or the existing FOLK-055 test file, grep `FriendInvite`)
- `waiting_reason` returns the rank text for a Friend blocked only by player rank, the realm text for one blocked only by realm,
  "" when `offered()` and `decline_reason()` both pass, "" below `min_favor`, "" for a friend already invited (flag set).
- `Guidance.friend_invite_hint` shows the waiting line when no friend can be invited now, and the invite line when one can.
- A GameState test: after `promote` to rank 1 the waiting line turns into "Invite <name> to your sect".

## Acceptance
- `tests/sim/simulate_first_hour.gd -- --firsts 6 12 --hint-rank` shows the invite or the waiting line on > 0 days in at least
  4 of 6 seeds; paste the hint-rank rows for `Invite` and the "friend joins your sect" firsts row in the commit message.
- `tools/test.sh` prints ALL CHECKS PASSED. Wording only, so no `tools/balance.sh --check`.
