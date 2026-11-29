# GUIDE-311: Bring a friend into your sect, from the card

Role: systems. Reference: Tale of Immortal (inviting a close NPC to join your sect), mechanics only.

## Why
SIM-050 (docs/specs/SIM-037-result.md "SIM-050"): "Explore <region> with <name>" (FOLK-061), the sect-mate favors
(FOLK-060/C-439), the outing companion (C-438) and the sect-mate greetings (C-430) all need a friend who joined the player's
sect (FOLK-055, `FriendInvite`), and in 6/6 first-year seeds nobody ever does: the invitation is only a talk-menu entry
(`GameState.can_invite_to_sect` ~game_state.gd:2705, `invite_friend_to_sect` ~2709) and no Next steps line names it.
A whole chain of built features is invisible.

## Changes
1. `src/core/systems/guidance.gd`: a new Next steps line when, for some named friend,
   `FriendInvite.offered(player, data, flags, npc, favor)` is true and `FriendInvite.decline_reason(player, data, npc) == ""`:
   "Invite <name> into the <sect name>: you would train together" (full) / short "Invite <name> to your sect".
   - Only one line (the first such friend in npcs.json order). Rank it in the friends block (GUIDE-307 / GUIDE-310 order):
     it is a first, so it competes for a top-2 slot the way GUIDE-310's never-done lines do.
   - The line is a place hint: the friend must be met in person, so when they are in another region say "... in <region>"
     and let GFX-274's marker logic (`Guidance.hint_place`) point at them when they stand in the current region.
   - When `offered` is true but the sect declines (decline_reason != ""), no line (the talk menu already explains).
2. `short_hint` audit (SIM-050 Follow-up): `_short_hint_base` cut "<Name> (<realm>) here ..." lines to a name and realm.
   Grep every Guidance line that starts with a name followed by " (" and make sure its short form keeps the verb
   ("Spar with", "Pointers:", "Invite"); add a unit test that runs `hints(..., short=true)` on a fixture where several such
   lines exist and asserts no two short lines are equal and none ends in ")" + " here".
3. tests/sim/simulate_first_hour.gd (hints policy, the `visible_lines` branch): act on "Invite " lines (call
   `GameState.invite_friend_to_sect(id)` after walking to the friend's region the way the policy walks to other targets).
   Add firsts rows "first friend joins your sect" and keep FOLK-061's "first day out with a sect-mate".

## Tests
- tests/unit/test_guidance*.gd: line appears when offered and accepted; absent when decline_reason != "", when already
  invited (flag), for rogues, and below min_player_rank; short form text.
- GameState integration: after `invite_friend_to_sect`, the line is gone and `FriendInvite.sect_mates` lists the friend.

## Acceptance
- `tools/test.sh` ALL CHECKS PASSED.
- `simulate_first_hour.gd -- --firsts 6 24 --hint-rank`: paste "first friend joins your sect" and "first day out with a
  sect-mate" per seed (before/after) as section "GUIDE-311" in docs/specs/SIM-037-result.md. If still 0/6 in 24 months,
  give the blocker (rank 1 too late? favor 60 too late?) per seed in that section and a `Follow-ups:` line; do not change
  `friend_invite` numbers (that is a balance call for the planner).
- Hint-only change: no `tools/balance.sh --check`.
