# SIM-123: a Blood Lotus member's card (measured by QA-270)

`first_hour_presses.gd -- 10 4 --empty-stretches` at e4989791^ (flag `--join=blood_lotus_sect`; `--path=demonic` does not exist there)
and e4989791 (`--path=demonic`, which sets join_sect_id to blood_lotus_sect). Both join the sect (sect_joined 10/10, median day 8).

| milestone (10 seeds) | e4989791^ | e4989791 |
|---|---|---|
| first_stage day (med / worst) | 27 / 28 | 27 / 28 |
| first_win day | 8 | 8 |
| first_friend (reached, day med / worst) | 10/10, 81 / 87 | 10/10, 81 / 87 |
| friend_tier2 | 0/10 | 0/10 |

The two runs are identical except for one empty-stretch line (seed 8, days 28-35: "Catch a fish at Village Pond Jetty" became
"Catch a fish at Bog Pond Shore"): the new marsh wording shows on the card only there.

First card, seed 1 (`--trace=1`, 1 month): identical before and after. Day 7: "Goal: Find the road to Withered Bone Marsh and
report at the Blood Lotus Reed Hall ...", "Spring tasks 0/3: Land a Peach-Blossom Bream at Village Pond Jetty", "Find the road to Withered
Bone Marsh", "Make a friend: lend Xiao Ling a hand 0/20". Seeds 2 and 3 could not be traced (`--trace=<n>` needs `seeds >= n`; the
trace run used 1 seed), so only seed 1 is listed.

Why SIM-123 hardly moves the sim: the hints player starts at Qingshi and joins the sect around day 8, so for the first week the
card is still Qingshi's; SIM-123's marsh goals apply to a member standing at their hall. friend_tier2 stays 0/10 in both: with 4 months
the friend line is the Qingshi lend line ("lend Hunter Ma N/N"), not a marsh villager. Follow-up: measure with `--start=withered_bone_marsh`
(a member at the hall) to see the marsh goals and a marsh friend; and a `--trace=<n>` that runs seed n alone.
