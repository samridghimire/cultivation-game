# SIM-136 result: the first contest and after (days 270-420)

Measured with `first_hour_presses.gd -- 10 14 --empty-stretches --days=270-420` (Azure start, hints player).

## Before (main at 19:43 UTC)
28 idle stretches of 7+ days over 10 seeds, longest 73 days (seeds 1, 3, 6, 7, 9: 58-73 days).
Every idle card carried "Lecture at the Azure Cloud Hall: this month (N days left)" plus "Goal: Rise to Inner Disciple: Win the outer-sect contest (March)"
(or the "Home to Qingshi (Nd): Winter: Ice Perch", "Home (Nd): hunt N Wild Boar" and "Qingshi (Nd): task, Land N Silver Carp" far-season lines).

## Cause
(a) A sim act was retired too early: the hints player counts tries per exact card line and drops a line after HINT_MAX_TRIES.
The lecture line's text ("... (12 days left).") recurs month after month because the sim attends at the same phase, so after
three lectures (day ~181) the sim stopped attending for good: lecture is a monthly act whose line vanishes once attended.

## Fix
`tests/sim/first_hour.gd`: a "lecture" act is not counted as a futile try (like "lend" and "friend_meditate").

## After
53 idle stretches, longest 41 days (seed 6, 41 days). No stretch over 41 days; 0/10 seeds
are free of a 14+ day stretch, so the target (14+ free in 7/10) is not met yet.

## Remaining causes (follow-ups)
- Seeds 1, 6, 7, 9: 21-41 day stretches with "(idle)" and an empty line: the card holds only the contest goal, "Home to Qingshi (Nd): <season>"
  and the "Qingshi (Nd): task, Land N <fish>" far-season lines. SIM-140 covers the home/hunt matchers; the far fishing task line has no act for
  an Azure disciple (the SIM-138 matcher is rogue-only).
- "Treat your injuries: claim ..." (heal_far) and "Unseal ... in the artifact" repeat 7 days apiece.
- Game side: the card has no concrete line after the contest is lost; not touched here (guidance unchanged, so no balance run).
