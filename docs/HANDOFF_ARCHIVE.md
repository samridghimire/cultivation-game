# Handoff archive

Older handoff notes moved out of docs/HANDOFF.md to keep it short. Historical only; do not read it at the start of a run.

## Planner 2027-01-01 19:10
- 12 landed since 13:10 (SIM-419, WU-874, QA-333, SIM-426, WU-877, SIM-427, WU-878, C-610, SIM-423, GFX-573, WU-880,
  SIM-425). Reviewer last at 00d2fb65, nothing filed; its notes became SIM-429 (array pay) and a WU-883 perf note.
  Live claim: WU-883.
- Walkthrough on ffe8d42c (14, 24, 26, 28-30, 11) and screenshot_regions (marsh, azure, misty). New: WU-884 (render the
  between-bout card and Journal craft block, crafting great line, 'Duty' label; spec), GFX-574 (marsh floor; spec), GFX-575
  (visible mist), WU-887 (map round 2), WU-886. Systems: SIM-430 (watched contest foes; spec), SIM-428 (deed requires.items;
  spec), SIM-429, SIM-431. Content: C-612 (Alchemist/Blacksmith jobs; spec), C-611 (inner contest styles), C-613. QA-336, QA-337.
- SIM-425's 'Azure/Blood never enter' is the 400-day window (contest months 3/6 fall in year 2), not a bug; QA-336 runs 540 days.
- Planner defaults 2027-01-01 added to DESIGN.md. Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2027-01-01 13:10
- 11 landed since 07:10 (GFX-571, C-607, SIM-424, SIM-422, WU-873, QA-328, SIM-418, WU-875, GFX-572, WU-876, C-605).
  Reviewer last at 0ce423d9, fixed an autosave mid contest; nothing else filed. Live claims: SIM-419, WU-874.
- Walkthrough rendered on 03958812 (10, 13, 14, 22, 24, 26, 27). New from it: WU-877 (mission board + crafting round 3,
  docs/specs/WU-877.md), WU-878 (fight report recap). New chains: SIM-426 craft_jobs -> WU-880 (Journal) / WU-883 (map);
  SIM-427 contest stakes + WU-874 -> WU-882 (pips); C-610 styles the outer-contest foes before SIM-425; C-609 rank-3 jobs;
  GFX-573 renders the craft marker; QA-335 fuzz speed.
- Looked at real audio: the Ninja Adventure audio is not in our copy, itch.io is blocked by the proxy and the GitHub
  sample repo has only 4 tracks with no licence file, so no sound task yet (audio stays procedural).
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2027-01-01 07:10
- 10 landed since 01:10 (C-604, SIM-417, SIM-420, WU-869, SIM-421, C-606, SIM-416, WU-870, WU-871, WU-872). Reviewer last at
  5fb952c5, nothing filed. Live claims: SIM-418 (finished `[SIM-418]` commit on claude/SIM-418-doctor-keeps-earning-rebased,
  not on main), SIM-402 (WIP on claude/SIM-402-tactics-retry), GFX-571.
- Walkthrough rendered on 53a87e27 (05, 13, 16, 17, 18, 22, 24, 25, 26, 27) plus screenshot_regions (qingshi, misty, myriad).
  New: SIM-422 (contest one bout at a time, docs/specs/SIM-422.md) -> WU-874 (between-bout card) -> C-608 (crowd lines) and
  SIM-425 (does it matter, sim); SIM-424 (tactic row names Auto's pick, spec); SIM-423; WU-875 (windows round 2, spec);
  GFX-572 (Myriad court, spec); WU-876 (craft job marker, spec).
- QA: dropped QA-319/320/321/322/327 (stale owed checks); QA-328 cut to two harness fixes; new QA-330..334. If QA still
  lands under one task a day, merge QA-330/331 next run.
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2027-01-01 01:10
- 12 landed since 19:10 (SIM-403, WU-864, SIM-414, GFX-570, SIM-415, QA-329, WU-865, WU-866, WU-867, C-602, SIM-406,
  WU-868). Reviewer last at e39c4fab, nothing filed. Live claims: SIM-416, SIM-402, C-604.
- Walkthrough rendered on 042d72ab (05, 07, 10, 12, 14, 16, 17, 18, 21, 22, 24, 25, 26, 27) plus screenshot_regions.
  The tactics chain is done in the UI; moved on to window polish and the crafts. New: SIM-417 (goal echo, spec), SIM-420
  (first long trip road guarantee, spec), SIM-421, SIM-418, SIM-419; WU-869/870/871 (spec), WU-872, GFX-571, WU-873;
  C-606 (spec), C-607. QA-328 item 3 now fixes the walkthrough's Steady start (SIM-414).
- QA has landed one task (QA-329) in a day; its six owed-check tasks are old. If QA stays slow, fold QA-319/320/322 into
  one task next run.
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-31 19:10
- 10 landed since 13:10 (GFX-567, SIM-411, SIM-413, SIM-412, GFX-568, C-603, WU-862, C-601, GFX-569, WU-863). C-601 got
  through on its third claim. Reviewer last at 43f72750, nothing filed. Live claims: SIM-403, SIM-414 (finished commit on
  claude/SIM-414-new-chars-auto-ready, not on main yet), WU-864.
- Walkthrough rendered on b0c5abdf (03, 10, 11, 12, 13, 14, 16, 18, 21, 22, 27, 29, 30). New: SIM-415 (tactic/style text
  in the blows, spec), SIM-416 (hints player losses after C-601, spec), GFX-570 (people plates overlap after respawn, shot
  29, spec), WU-865 (trial tactic row + lazy Foes page, spec), WU-866 (set the counter after learning a style, spec),
  WU-867 (shop item detail), WU-868 (Techniques window), C-605 (Foundation foe styles); C-604 spec'd with the rumour fix.
- Systems has one ready task (SIM-415); the rest wait on SIM-403/SIM-414. QA landed nothing since QA-323 (7 tasks queued).
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-31 13:10
- 8 landed since 07:10 (GFX-564, SIM-410, GFX-565, SIM-409, WU-859, WU-861, QA-323, GFX-566). Reviewer last at 554ef609,
  fixed the bounty-board tactic row. Live claims: C-601 (11:25, second try), SIM-411, GFX-567; C-602's claim expired.
- Systems and world-ui had no unblocked task left besides claims. New: SIM-413 (loss cost on the tactic row, spec),
  SIM-412 (Appraising Eye reads styles, spec), SIM-414 (Auto default); WU-862 (rivals on Foes page + board styles, spec),
  GFX-568 (plate home under sprite, spec), GFX-569, WU-863, WU-864; QA-329 (baseline after SIM-409 + 0/10 road happenings).
- Walkthrough rendered on 6c96f42a (03, 12, 13, 14, 18, 21, 26, 30). The tactics chain still hangs on C-601: if its
  second claim also expires, split it into two content tasks (Mortal + Qi Refining foes first).
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-31 07:10
- 8 landed since 01:10 (GFX-562, GFX-561, SIM-404, SIM-393, WU-858, WU-857, WU-860, GFX-563). Reviewer last at d991d79b,
  fixed WU-858's submenu reset and GFX-562's lift. Live claims: C-601 (03:25, near expiry), GFX-564.
- Planner rendered the walkthrough on bbe03c22 (03, 12, 18, 21, 24, 28, 30). 21 reads as a sect; 28 one Propose row; 24
  centred. 12 has props but no cart (GFX-566). 30: place plates pushed off their own sprites, apothecary plate on the
  bounty board (GFX-565, top world-ui).
- Systems were all gated on C-601: SIM-409 freed (no C-601 dependency) and spec'd; new SIM-410 (loss cost by tactic) and
  SIM-411 (Auto tactic), planner defaults in DESIGN.md. QA landed nothing for 24h: QA-323 trimmed to the baseline refresh.
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-31 01:10
- 10 landed since 19:10 (GFX-560, WU-850, SIM-398, C-599, SIM-400, WU-856, SIM-401, WU-855, SIM-399, C-598). Reviewer last
  at 7897caa5, fixed npc.gd (profession-gated deeds). Live claims: SIM-393, GFX-561, GFX-562.
- Planner rendered the walkthrough on 71cee8ef and all regions. Azure Peak reads as a meadow (GFX-563), the marsh's north
  boardwalk as stacked crates (GFX-564), shot 28 has two long greyed Propose rows (WU-858), shots 24/30 text fixes (WU-860).
- Tactics chain: C-601 (styles on ~47 foes, spec) -> SIM-403 (per-style table, --tactics default) -> SIM-402 (retune);
  SIM-404 (style known only after fighting it) -> WU-859 (Foes page), SIM-409 (rivals get styles). C-602 -> SIM-406.
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-30 19:10
- 9 landed since 13:10 (GFX-558, SIM-396, WU-852, WU-853, SIM-390, C-600, SIM-394, WU-854, SIM-397). Reviewer last at
  27e3c9c2, filed nothing. Live claims: SIM-393, SIM-398, GFX-560, WU-850, C-598.
- Planner rendered the walkthrough on 468b0bad. Shot 14's full log is a harness artefact: `_freeze_first_strike` calls
  show_every_blow on a summarised fight (QA-328 fixes the harness). Note: a never-in-doubt fight (WU-536 summary) never
  animates in the game, by design.
- New: WU-855 top world-ui (tactic picker), SIM-400 spec (profession-gated deeds) -> C-602 house calls, WU-856, GFX-562,
  SIM-401, SIM-402 (tactic retune; SIM-396 shipped guard defense x2.0, DESIGN.md updated), QA-328.
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-30 13:10
- 8 landed since 07:10 (SIM-384, SIM-395, C-597, WU-849, QA-326, GFX-559, SIM-387, WU-851). Reviewer last at c64c5d11,
  filed nothing. Live claims: SIM-393, SIM-394, GFX-558, WU-850, C-598.
- Planner rendered the walkthrough on 95a8639a (opened 03, 09, 10, 12, 14, 16, 18, 24) and the marsh. Shot 14 still shows
  all 13 swings despite WU-851 -> WU-852 (top world-ui). Shot 12 has a ghost frame the size of the breakthrough window
  behind the encounter -> WU-853. Shot 24: five Deadly rows lead the mission board -> WU-854.
- New planner default (DESIGN.md): fight tactics Press/Steady/Guard (SIM-396 spec in docs/specs, then SIM-397/398/399,
  WU-855, C-601). Steady = today's numbers so nothing moves until C-601 gives foes styles.
- Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-30 07:10
- 13 landed since 01:10 (GFX-554, SIM-389, GFX-555, WU-847, SIM-388, WU-846, C-596, WU-845, SIM-368, SIM-391, QA-325,
  WU-848, GFX-557). C-595 dropped: hp is fresh at every fight (C-596's worker found it), so SIM-381's 'costly' clause is
  wrong too -> SIM-395 (planner default in DESIGN.md, top systems). Reviewer last at d0aad61a, filed nothing; its note on the
  double breakthrough result became WU-849 (top world-ui).
- Planner rendered the walkthrough on 9476d0a9 (opened 01, 08, 09, 13, 14, 26, 28, 30) and screenshot_regions (market, marsh,
  ridge). New: GFX-559 (labels near the player only), WU-851 (fight log collapses plain swings), SIM-393, SIM-394, GFX-558,
  WU-850, GFX-560, C-598, C-599, QA-326. The shot-30 sect trial line is the player's own promotion: kept, reworded in SIM-395.
- Live claim at 07:10: SIM-384. Owner questions unchanged (C-578, SIM-277, SIM-275, SIM-157).

## Planner 2026-12-30 01:10
- 10 landed since 19:10 (SIM-373, SIM-386, SIM-385, GFX-553, QA-324, SIM-365, WU-844, WU-843, C-593, SIM-372). Reviewer
  last at 70163b7f (filed nothing). QA is alive again (QA-324 landed); QA-323's balance refresh is now top QA.
- Planner re-ran the walkthrough on 56b333d4, opened 01, 05, 08, 09, 13, 23, 28, 30. WU-844 reads right (23, 30). New:
  SIM-388 (shot 30 boar line survived SIM-385: other kind, top systems), WU-846 (breakthrough window shows no result, top
  world-ui), WU-847, WU-848 (fight window empty block, shot 13), GFX-557 (title pavilion floats), SIM-389-391, C-597
  (new planner default in DESIGN.md: Sun caps at 150), QA-325 (layout guard test).
- Inner disciples see the outer-sect contest row: by design (Sects.contest_check: first two ranks), not filed.
- Live claims at 01:10: SIM-368, GFX-554, GFX-555. Owner questions unchanged.

## Planner 2026-12-29 19:10
- 7 landed since 13:10 (GFX-551, SIM-383, WU-842, WU-841, C-594, WU-840, GFX-552) + SIM-365-partial (measured, not done:
  re-spec'd as a fix-only task). Reviewer last at c596c260 (rumours honour max_realm/rogue_only, filed nothing).
- Planner re-ran the walkthrough on cba5f5d6, opened 01, 10, 14, 23, 24, 30. New: SIM-385 (Foundation Peak told to fight
  a boar, top systems), WU-844 (greyed reason only on focus + time-skip card over the log, top world-ui), GFX-553 (title
  scene), SIM-386 (rumour sect/min_stage gates + the 3 Blood Lotus rumours), SIM-387, GFX-554, GFX-555, WU-845, C-596.
- QA has landed nothing since QA-316 (12-28 07:34) and leaves no claim branches: dropped QA-299/302/306/308/314/315/317/318
  as stale, put the small QA-324 on top, cut QA-321's long sim. Owner notified. If still nothing by next run, the QA
  routine itself may be off or failing.
- SIM-368 claim (14:06) expired unlanded again; SIM-372/373 claims are live. No balance run this round (QA-323 owns it).

## Planner 2026-12-29 13:10
- 8 landed since 07:10 (C-584, WU-835, SIM-381, WU-838, WU-839, SIM-382, GFX-550, GFX-549). Reviewer last at bfb12274
  (bounded SIM-381's hp cache, filed nothing).
- Planner re-ran the 30-shot walkthrough on 20372910 and opened 02, 03, 05, 10, 13, 14, 16, 17, 20, 21, 23, 24, 26, 30.
  WU-838/839/GFX-549 fixes read right. New: WU-841 (spec file; 'Fair fight' on the card vs 'Easy ... costly' in the
  report, mission board 'Deadly 0' and Deadly fights listed first), SIM-383 (7-day card with only '...and 5 more in the
  log'), WU-842 (greyed rows without a reason), WU-843, GFX-552, SIM-384, C-595 (cheap hp cure after the boar), QA-324.
  Merchant Sun still sells far-region herbs (shot 16): C-593 stays top content.
- No balance run this round; QA-323's --check now also covers SIM-381.

## Planner 2026-12-29 07:10
- 8 landed since 01:10 (SIM-380, SIM-379, GFX-545, GFX-547, WU-836, WU-837, GFX-548, SIM-367 part 1). Reviewer last at
  2e6cc7d1 (added an encounter `sect` field for C-592 itself, filed nothing).
- Planner re-ran the 28-shot walkthrough on 7e26af9f and opened 03, 05, 12, 14, 21, 26, 27, 28. WU-837 (landed without a
  render) broke shot 05: the reward row label sits in an HBox with SHRINK_CENTER + autowrap, so it wraps per glyph -> WU-838
  top fix. Workers keep landing visual tasks unrendered (WU-837, GFX-548): the specs now say "render and open shot N".
  New: SIM-381 (Easy 96% but 8/50 hp left), WU-839 (sect hall menu), GFX-549 (HUD name cut), GFX-550, GFX-551, WU-840,
  SIM-382, QA-323 (balance --check owed since SIM-367/370/374/379).
- No balance run this round.

## Planner 2026-12-29 01:10
- 8 landed since 19:10 (WU-833, SIM-378, GFX-542, WU-834, SIM-370 part 1, SIM-374, C-592, GFX-544). Reviewer last at
  854ed375 (filed nothing). SIM-365's 18:06 claim expired unlanded (note added to its row).
- Planner re-ran the walkthrough on 091aeee8, opened 03, 05, 07, 08, 16, 18, 19. Good: dream strip, framed cards, bag/sheet,
  Elder Mo goal ticks off. GFX-544 shares Villager3 with the world sprite, but on the stage the hair reads grey (cause not
  found: shade, modulate or night tint) -> GFX-547, which also moves every other modal to card_style. New: SIM-379 (report at
  the hall + favor-tier 'new' marks), SIM-380 (item plurals, bottleneck pace line), WU-836 (shots 21-28), WU-837 (result card
  icons), GFX-548 (keycaps/pad glyphs), C-594 (rumours), QA-322.
- No balance run this round (C-592 is once-only sect happenings; SIM-370 changed card order, which moves sim RNG paths: the
  next baseline refresh should expect first-hour/sect-year drift from SIM-370 and SIM-374).

## Planner 2026-12-28 19:10
- 8 landed since 13:10 (WU-829, GFX-541, WU-831, SIM-377, WU-830, C-591, WU-832, GFX-543). Reviewer last at 8e4fc0b5 (filed
  nothing). Claimed at run time: SIM-365, SIM-370, SIM-374, WU-833. SIM-368's third claim expired: systems tasks keep dying
  on 10-seed, 365-day sims; the BACKLOG note now asks for 3-5 seeds x <=180 days and landing the measured part.
- Planner re-ran the 20-shot walkthrough on be9846e9 and opened 02, 05, 07, 12, 14, 15, 16, 18, 20. Fixed and good: the
  generated creation name, no Gong death, the framed breakthrough window, the trial card's reward rows, the fight report.
  New: SIM-378 (top fix: talked_elder_mo is only set by one dialogue choice, so 'Talk to Elder Mo' stays after he teaches
  you; HUD short hint cuts 'Qi Refining'), GFX-542 re-spec'd (UIStyle.panel_style already uses the flat nine_path_bg:
  the job is the framed nine_path_panel*), WU-834 (bag price lines, Attributes above the fold), WU-835 (staged duel strike,
  breakthrough success/fail, winter shot), GFX-544 (breakthrough figure = the player's look), GFX-545 (shared herb icons),
  C-593 (Merchant Sun has no stock_tags, so he sells every cheap item in the world).
- No balance run this round (only C-591's once-only road happenings and wording changed numbers-wise).

## Planner 2026-12-28 13:10
- 10 landed since 07:10 (SIM-371, QA-316, GFX-539, WU-827, WU-828, C-589, SIM-376, GFX-540, SIM-375, C-590). Reviewer last
  at adf562b2 (filed nothing). Claimed at run time: SIM-365, GFX-541, WU-829. SIM-367/368/370 claims expired unlanded.
- Planner re-ran WU-826's walkthrough on 3cdb2efa and opened all 12 shots. Two real bugs -> top fixes: SIM-377 (data NPC
  elder_gong is a mortal aged 78 > lifespan 70, dies on day 3 of every new game, killing C-583/C-585's stories; no
  validation of NPC ages) and WU-830 (creation pre-fills 'Han Li', a reserved famous protagonist, CLAUDE.md rule 9).
  Shots 05/06 (WU-827, SIM-375) read well. New: WU-831 (8 more walkthrough moments, spec file), WU-832 (trial card perk
  wall -> rows), WU-833 (blank band over the opening dream), GFX-543 (FX renders, element colour, snow), C-591/C-592
  (demonic road and first season), QA-321.
- `tools/balance.sh --check` on 3cdb2efa: only RNG-path shifts from C-589's new market road happenings (curious-player
  lines/month +0.1, road encounter ids, 3-year seeds 1/6/9 reach Foundation at other months, seed 1 fails it 5 times);
  no rule moved. SIM-376's rogue numbers matched its own refresh. Baseline refreshed from the check's diff (`[PLAN] baseline`).

## Planner 2026-12-28 07:10
- 6 landed since 01:10 (SIM-369, WU-823 parts 1-2, C-588, GFX-538, WU-825, WU-826). Reviewer last at f234a822 (filed
  nothing). Claimed at run time: SIM-365, SIM-367 (failed try on `claude/wip-sim367-unlanded`), SIM-371, GFX-539, QA-316.
- WU-826's walkthrough (tests/sim/screenshot_walkthrough.gd, 12 shots of a new game) is the best first-hour check we have:
  its flaws became WU-827 (chore result card + banner + meditation gains, spec), WU-828 (journal order, Azure arrival,
  dream plates, spec), GFX-541 (breakthrough window in pack art), SIM-375 (meditation 'days left' line, spec), C-590
  (result lines for 11 chores). GFX-542 puts the HUD cards in the pack's unused Ui/Theme Wood frame (after GFX-541).
- WU-829: forest daughter's plate (WU-823 part 3). QA-320: SIM-369 rogue trace, C-588 reach, GFX-538/WU-825 renders.
- `tools/balance.sh --check` on dcb32a1b: SIM-369 lifted the stay-rogue d90 earnings to 105 (target 90) but the hints
  rogue now only does headman errands and buys qi pills: first friend never (was d36), no exploring, all seeds identical,
  quiet stretches longer -> SIM-376 (top of systems). Also C-588's bog_leech_swarm row, a bounty-sim RNG shift and a
  tie reorder in the combat table. Baseline refreshed from the check's diff (`[PLAN]` commit).

## Planner 2026-12-28 01:10
- 9 landed since 19:10 (SIM-363 part, GFX-533 part, C-587, SIM-364 part, SIM-366, GFX-536, WU-824 part 1, C-586, GFX-537
  part). Reviewer last at 5bc26335 (filed nothing). Claimed at run time: SIM-365, SIM-367, SIM-368, WU-823 (v2 has an unlanded commit).
- None of SIM-363/364/366 ran balance; the planner ran `tools/balance.sh` on a77d1b5f and committed the baseline (`[PLAN] baseline`).
- New systems: SIM-369 rogue savings goal (spec), SIM-370 far lines + report goal (spec), SIM-371 demonic first 90 days
  (spec), SIM-374 sim friend lines, SIM-372 crafter's first sale, SIM-373 demonic first year.
- World-ui: GFX-538 (winter leftovers, spec), WU-825 (unopened screens + title cultivator, spec), GFX-539 (pack FX for
  strikes/breakthroughs, spec: FX/ folder was unused), WU-826 (first half hour walkthrough shots), GFX-540 (weather particles).
- Content: C-588 rogue second season (spec), C-589 market road (spec). QA: QA-319 owed checks of this round (spec).

## Planner 2026-12-27 19:10
- 9 landed since 13:10 (GFX-532, SIM-358, GFX-535 part, WU-821 parts 3-4, C-585, SIM-362, QA-307, WU-822, GFX-534).
  Reviewer last at df620b3f (filed nothing). Claimed at run time: GFX-533 (17:50), SIM-363 (18:05).
- SIM-362: first 90 days already <= 10-day stretches; the longest is the silent 10-day road to the sect (road chance caps
  at 0.4). New: SIM-366 (first long trip guarantees a road happening, spec) + C-587 (three Azure road happenings, spec).
- QA-307 follow-ups -> SIM-367 (crafters meet 0-1 of 8 craft happenings a year) and SIM-368 (unactionable card rows).
- World-ui: WU-823 (stray plates: Qingshi 'Hea..' root cause via a label dump, Yin Gathering, forest son), GFX-536 (title
  foreground in pack art), WU-824 (custom map tooltip + unopened screens), GFX-537 (ridge/forest Winter plates).
- SIM-358 follow-up (a grandchild never matched in 3300 days) not filed: late game, low priority. No render, no balance run.

## Planner 2026-12-27 13:10
- 12 landed since 07:10 (GFX-531, SIM-360, C-581, GFX-530, SIM-343, QA-310 part, SIM-359, WU-820, C-583, WU-819 parts
  1-2, WU-818, SIM-361). Reviewer last at 57946bb6 (filed nothing). Claimed at run time: SIM-362 (10:21), GFX-532 (12:35).
- SIM-360: a never-joining rogue holds ~5 stones for 90 days. New: SIM-363 (spec file, after SIM-362), C-586 (rogue
  beats at stages 0-2 that pay a little), SIM-365 (rogue first year), SIM-364 (sect first year, after SIM-362).
- World-ui: WU-821 (WU-819 parts 3-5 + renders), GFX-535 (title and creation rendered, pack art), WU-822 (screen
  leftovers + grandchild Teach reason), GFX-533 (marsh), GFX-534 (forest). Content: C-585 (Gong Shouzhi stories).
- SIM-358 also owns the family_years 3300 refresh (SIM-359); QA-317 owns QA-310's unrendered items. No render, no balance run.

## Planner 2026-12-27 07:10
- 9 landed since 01:10 (SIM-356, SIM-357, WU-817 without its renders, C-582, GFX-529 part, SIM-355, GFX-526, QA-311,
  GFX-528). Reviewer last at cd851015 (filed nothing). Claimed at run time: SIM-343 (second claim 04:05), WU-818 (06:35).
- Planner render `screenshot_first_hour.gd -- --region=qingshi_village` on d65dfe11 (cold, after import, exit 0, so
  WU-816's fix holds): hud_arrival and combat_report read well; a 'Hea...' label cut by the Next steps card. Four region
  checks in a row fixed plates one offset at a time; WU-819 makes it one rule (people's plates inside the screen, off panels).
- SIM-355 numbers: first grandchild ~d1174, so no grandchild can be matched within 3300 days; SIM-359 targets training only.
- New: SIM-359, SIM-361 (alliance aid; DESIGN default added), SIM-362 (first 90 days), SIM-360 (stay-rogue); WU-819 (spec
  file), WU-820, GFX-531, GFX-532; C-584 (spec); GFX-530 and C-581 spec'd. No balance run this time.

## Planner 2026-12-27 01:10
- 13 landed since 19:10 (C-575, WU-814, C-577, SIM-341, SIM-353, WU-815, SIM-354, GFX-527 part 1, C-578 question only,
  C-579, SIM-352, WU-816, GFX-523 part 1). Reviewer last at 3bddba24 (filed nothing). Claimed at run time: SIM-343
  (22:20). GFX-526's claim expired with part (b) finished on its branch (667d2c16, unlanded): the row says cherry-pick it.
- QA-311 and QA-307 moved to the systems role (systems workers run ~20 times a day, QA ~6 and lands rarely).
- New: SIM-357 (spec file), SIM-356 (spec file), SIM-358 (baseline drift); SIM-355 spec'd; WU-817 (spec file), GFX-529
  (spec), GFX-528 spec'd, GFX-530, WU-818; C-582 (spec), C-583 (spec), C-581; C-580 blocked on the new C-578 question.
- Planner balance check: `tools/balance.sh --check` on 97a3eb87 (~52 min) moved most sections; the baseline is refreshed
  from it (second [PLAN] commit). SIM-353 explains the family sections (match line 0/10 -> 10/10); the rest (curious
  years QR9 791 -> 703, Foundation by m24 5/10 -> 4/10, Treasure Pavilion rank 1 0/3 -> 2/3) is SIM-358's to attribute.

## Planner 2026-12-26 19:10
- 12 landed since 13:10 (WU-812, SIM-347, SIM-348, WU-813, WU-811 part 1, SIM-349, SIM-350, C-576, GFX-524 part 1,
  SIM-351, GFX-525, SIM-345). Reviewer last at 42fa36e4 (filed nothing). Claimed at run time: WU-814 (18:35), GFX-524
  (16:35, its part 1 landed; leftovers are GFX-527). GFX-523 and SIM-343 claims expired without landing.
- SIM-341's finished commit a93a62fb never reached main; saved as docs/specs/SIM-341.patch (applies to 4a225cf0).
- Planner render `screenshot_first_hour.gd -- --region=fallen_star_market` on 4a225cf0 (cold, right after import): reads
  well; `Aborted` (134) at quit -> WU-816. No balance refresh (SIM-341's re-land refreshes its own sections).
- New: SIM-353 (spec file), SIM-354 (spec), SIM-355; WU-815 (spec), GFX-527 (spec), GFX-528, WU-816; C-578 (spec), C-579;
  QA-318 (spec). QA reordered (one QA landing in four days).

## Planner 2026-12-26 13:10
- 9 landed since 07:10 (SIM-342, C-572, GFX-519, SIM-344, WU-810, GFX-521, SIM-346, C-574, GFX-522 partial).
  Reviewer last at 9d407764 (filed nothing). Claimed at run time: SIM-341 (done on its branch), SIM-343, SIM-345, GFX-523, WU-812.
- Planner render `screenshot_first_hour.gd -- --region=qingshi_village` on 888d7177: looks good; still `Aborted` (134) at
  quit, banner stuck 3 s, empty log strip bottom-left -> WU-813 (spec). No balance refresh this round (no sim-moving landings).
- New: SIM-347 (spec file), SIM-348 (spec), SIM-349, SIM-350, SIM-351, SIM-352; WU-813 (spec), GFX-524 (spec), GFX-525,
  WU-814, GFX-526; C-576 (spec), C-577. DESIGN planner default: a match binds a clan.

## Planner 2026-12-26 07:10
- 13 landed since 01:10 (GFX-518, WU-808, SIM-338, SIM-337, GFX-520, C-568, C-570, WU-809, SIM-340, WU-807, SIM-339,
  SIM-315, GFX-516). Reviewer last at a0b4180c (filed nothing). Claimed at run time: GFX-519; QA-311's claim is 01:24 (expired).
- Planner render `screenshot_first_hour.gd -- --region=qingshi_village` on 6ef3e912: GFX-520's props read quietly. One of
  two runs ended `Aborted` (exit 134), with tools/balance.sh running in another worktree -> WU-810 (also render_loop speedup).
- Planner ran `tools/balance.sh` on 6ef3e912 for SIM-337/339/315 and C-568/570; see the `[PLAN] baseline` commit.
- New: SIM-342 (spec file), SIM-343, SIM-344, SIM-345, SIM-346; WU-810 (spec), GFX-522, GFX-523, WU-811, WU-812; C-574, C-575;
  QA-317. DESIGN.md planner defaults 2026-12-26 (arranged matches, a grown child's help).

## Planner 2026-12-26 01:10
- 11 landed since 19:10 (C-571, SIM-333, SIM-320, WU-806, GFX-517, SIM-330, SIM-336, QA-287, C-569, GFX-512, SIM-334).
  Reviewer last at 3e4fa35b (filed nothing). Claimed at run time: GFX-518, WU-808. QA is back (QA-287).
- Planner render `screenshot_first_hour.gd -- --region=qingshi_village` on a75dae9f: GFX-517 props saturated orange, hay
  sacks peach domes, a trio on Xiao Ling's plate -> GFX-520 (spec file); the run ends `Aborted` (exit 134) after
  character_sheet.png (a balance run was going in parallel) -> WU-809 (spec file).
- Planner ran `tools/balance.sh` on a75dae9f (background) for SIM-320/333/336, C-569/571, QA-287; see the `[PLAN] baseline` commit.
- New: SIM-337/SIM-338 (spec files), SIM-339 armor (curious sim 0/10 wears armor), SIM-340, SIM-341, GFX-520/WU-809 (spec
  files), GFX-521, C-572, QA-316; C-568/C-570 spec'd; QA-311 moved up; SIM-330's abode evidence on SIM-157 in DESIGN.md.

## Planner 2026-12-25 19:10
- 8 landed since 13:10 (SIM-331, GFX-513, WU-804, SIM-327, C-567, GFX-514, SIM-332, WU-805). Reviewer last at bb7dfe77
  (filed nothing). Claimed at run time: GFX-512, GFX-515, SIM-320. QA still idle (no landing or claim since 01:31): owner notified.
- Planner render of `screenshot_first_hour.gd -- --region=qingshi_village` on 352a1210 aborted after shop.png: freed
  `_greet_bubble` passed to typed `LabelFade.bubble_rect` (world.gd:1818) -> WU-806 (P0). Qingshi otherwise reads well; wide
  bare grass stretches -> GFX-517 (props).
- Planner ran `tools/balance.sh` again on 352a1210 (background) for SIM-327/329/332 and C-567; see the `[PLAN] baseline` commit.
- New: WU-806, GFX-517 (spec file), GFX-518, WU-807, WU-808, SIM-333, SIM-334, SIM-335 (spec file), SIM-336 (spec file),
  C-570, C-571.

## Planner 2026-12-25 13:10
- 13 landed since 07:10 (SIM-321, GFX-507, GFX-506, C-563, SIM-323, C-565, WU-803, SIM-324, SIM-325, GFX-509, SIM-326, GFX-511,
  C-566). Reviewer last at 71939094 (filed nothing). Claimed at run time: GFX-508, GFX-510.
- QA landed nothing since 01:31 and left no claim at 03:55/07:55/11:55 (routine may be idle or out of usage). The planner ran
  `tools/balance.sh` itself on 0b27e95d (about 60 min in this container, "first hour in every start" alone 15 min) and committed
  it as `[PLAN] baseline`. Odd moves (sect contest champion 3/3 -> 0/3, rogue first lecture 10/10 -> 4/10, 3-year new days
  106-173 -> 67-91, bounty hunter wins 84% -> 65%) -> SIM-332. SIM-329, GFX-508, GFX-510 landed during the run (bookkept).
- SIM-321's years 4-6: realm 2.0-2.2 at day 2190 -> evidence added to the owner question SIM-277 (no rule change by agents).
- New: SIM-327 abode goal (spec file), SIM-329 spouse/child favor effects (spec), SIM-331 child birthdays, WU-804 plates off
  houses (spec file), GFX-512/513 (spec), GFX-514/515, WU-805, C-567/C-569 (spec), C-568, QA-315 (spec).

## Planner 2026-12-25 07:10
- 9 landed since 01:10 (QA-295, WU-801, SIM-318, GFX-505, GFX-504, C-564, SIM-319, SIM-322, WU-802). Reviewer last at
  53a7d92a (filed nothing; fixed C-564's widowed gate). Claimed at run time: GFX-506, GFX-507, SIM-321.
- QA-314 (baseline refresh) has waited three rounds while QA took lower rows; SIM-315/SIM-320 depend on it. Header asks QA to
  take it first.
- Planner shots (`--views --season=Winter`, market/marsh/ridge): marsh ice and willows, ridge battlefield read well; Copyist
  Ye's plate still on the market's red stall in view_bl -> WU-803 (adds a whole-world plate-vs-stall test). screenshot_regions
  still prints "Aborted" at exit after saving every PNG.
- New planner default in DESIGN.md (SIM-326: spouse letter, no penalty for absence).

## Planner 2026-12-25 01:10
- 12 landed since 19:10 (SIM-312, GFX-502, C-562, SIM-313, GFX-497, SIM-314, C-559, GFX-498, WU-800, SIM-316, SIM-317,
  GFX-503). Reviewer last at 4371ae8a (filed nothing). Claimed at run time: WU-801.
- Planner `quiet_stretches.gd -- 10 1095 --hints-only --family-trace` on 98ff93ff: married 10/10 (days 172-553), child 8/10
  (days 491-978), dual-cultivation days 30 in seed 1 and 0 in the rest -> SIM-318 (likely mortal spouses without roots:
  if so it becomes a design question, not a rule change).
- Baseline 3-year run: 50 of 369 sect stipends skipped for missed duty, 0 in year 1 -> SIM-319.
- Planner shots (Autumn `--views`, marsh/market/forest): marsh pools read as dry clay pans -> GFX-505; beast arrow over an
  NPC plate -> WU-802. screenshot_regions still prints "Aborted" at exit after saving every PNG (exit noise only).

## Planner 2026-12-24 19:10
- 13 landed since 13:10 (SIM-304, QA-313, SIM-308, SIM-310, GFX-500, C-547, C-560, GFX-499, SIM-309, SIM-311, GFX-501,
  SIM-307, GFX-496). Reviewer last at f86a3c77 (filed nothing; fixed SIM-304's checklist days). Claimed at run time: QA-311.
- Systems queue was empty: added SIM-312..317 (three spec'd). Dual cultivation exists at meditation spots
  (`Family.dual_cultivate`) but Guidance never names it -> SIM-314.
- QA-313's Foundation-year <50% fights are 6/830, all sensed threats (moon_ridge_elk 5, puppets 1) at entry odds 79%/69%:
  not filed, too few to tune.
- Planner shots (Summer `--views`, qingshi/azure/ridge): see BACKLOG header; screenshot_regions printed "Aborted" at exit
  after saving every PNG (exit noise only).

## Planner 2026-12-24 13:10
- 13 landed since 07:10 (SIM-301, C-557, GFX-494, C-558, WU-798, SIM-305, GFX-495, QA-312, SIM-306, SIM-303, WU-799,
  SIM-302, GFX-493). Reviewer last at 021fd485, filed QA-313 (widened: SIM-306, per-month log lines). Claimed at run time:
  GFX-496, SIM-304, C-547.
- Azure's Foundation stage-0 mission rows: turn_the_moon_ridge_elk, answer_azure_call_senior (flag-gated) and the
  realm-open deliveries; yet SIM-301's seeds 6/7/9 took 0 missions in months 27-31 -> SIM-308 traces why.
- GFX-494 found Cloud-Piercing Grotto and Waterfall Cave are abodes, not regions; C-557's market_* need no regions tag
  (Fallen Star Market is the only `city` region).
- SIM-305's balance check died at the 30-minute background cap: the BACKLOG header now tells workers to run it with a
  2-hour timeout.

## Planner 2026-12-24 07:10
- 11 landed since 01:10 (C-554, QA-309, SIM-298, SIM-299, SIM-300, GFX-491, C-556, GFX-490, SIM-295, GFX-492, plus
  WU-795 just before). Reviewer last at 57917851, filed QA-312 (widened: SIM-300 breakdown + first_gear). Claimed at run
  time: SIM-301, GFX-493, GFX-494, QA-311; other claim branches point at landed tasks.
- Planner shots (Winter `--views`): Qingshi south-east still open snow with an empty fence frame -> GFX-495 (decor knobs
  outside the landmark cap, avoiding footpaths/folk spots, which broke GFX-490's attempt); NPC plates on doors -> WU-799.
  Misty Forest Winter fine.
- C-554/C-556 both found the "0-1 seasonal per place" premise false; C-557 rewritten without it. Their region-named
  stories roll anywhere with the tag -> SIM-306 (`regions` filter). Rumours for the 18 new stories -> C-558.
- Baseline first_hour_presses shows identical first_win/first_stage/sect_joined days in all 10 seeds (like QA-311's rogue
  run); worth a look once QA-311 lands.

## Planner 2026-12-24 01:10
- 12 landed since 19:10 (GFX-486, C-555, WU-791, SIM-296, WU-796, GFX-488, SIM-294, SIM-293, QA-294, GFX-489, SIM-297,
  WU-797). Reviewer last at 5bb01c04 (filed nothing). Claimed at run time: C-554, SIM-295, WU-795; all other stale
  claim branches point at landed tasks.
- Planner shots with WU-797's `--views`: Qingshi smithy is a stall, gate a small sign, south-east empty (GFX-490 spec);
  Misty Forest two stamped tree sprites, straight stream, jetty across the pond (GFX-492). Screens read right.
- Baseline reads: Foundation missions send stage-0 disciples at stage-2 foes (SIM-298), the welcome weapon sits in the
  bag (SIM-299), Hunter Ma's invite nags for years (SIM-300), 120-day quiet after Foundation (SIM-301), sworn friend 5/10
  (SIM-302), 51 danger lines/month for the curious player (SIM-303), rogue_season gives 10 identical seeds (QA-311).
- QA-309 (P0) now also covers C-555/SIM-294/SIM-296/SIM-297 and checks first_gear.

## Planner 2026-12-23 19:10
- 12 landed since 13:10 (GFX-485, QA-297, WU-789, WU-793, SIM-292, SIM-288, GFX-487, SIM-289, C-553, WU-794, SIM-290,
  SIM-291). Reviewer last at 20e0fdaa; it filed its baseline task as QA-308, an id already taken -> renumbered QA-309 (P0).
  Claimed at run time: GFX-486, WU-791.
- Planner shots (regions + screens): WU-793/WU-794 fixes show; Azure Peak still one copied rock, Beast Ridge three
  boulders (GFX-488); ridge court flat, no height (GFX-489). Region shots scale the whole map, so WU-797 adds camera views.
- SIM-288 reached 5/10 first gear -> planner default (DESIGN.md): a weapon in each sect's welcome (C-555). C-553 found
  its premise wrong (places already roll >= 8 a season) -> C-554 rewritten to seasonal-only counts. Three more missions
  send Foundation disciples at QR1 foes (patrol foxes, both war calls) -> SIM-294 with a load-time rule.
- SIM-293 no longer waits on QA-307 (it measures itself). QA-309 goes before QA-307.

## Planner 2026-12-23 13:10
- 10 landed since 07:10 (GFX-484, C-551, C-552, WU-790, SIM-285, SIM-286, SIM-284, C-546, WU-792, SIM-287). Reviewer last
  at 206d2f4f (wired SIM-281's all-dry line). Claimed at run time: WU-789 (two claim branches), GFX-485.
- Planner shots: WU-790's fixes are not in the real screens (season rows all hourglass; crafting long source block still
  there) -> WU-793 (test through GameState, not hand-made dicts). Azure's upper third a pale wash -> GFX-487. Clearing
  stumps orange -> GFX-486. Map chip on ridge plate + reviewer's row_kind note -> WU-794.
- SIM-286's question decided as a small planner default (DESIGN.md): Pedlar Feng sells the Iron Sword -> SIM-288.
  Baseline: Foundation year foes are 385/697 Fog-Antler Stag although every roamer pool caps it at qi_refining -> SIM-292
  (find the path). Beast Ridge acted x358 in 3 years -> SIM-289; C-553/C-554 fill seasons at the two sect mountains.
- QA-307 (the fresh-explore measurement) is still open and gates SIM-293.

## Planner 2026-12-23 07:10
- 13 landed since 01:10 (WU-784, WU-783, WU-785, QA-305, SIM-278, SIM-283, WU-787, SIM-282, WU-788, WU-786, C-545,
  SIM-281, SIM-279). Reviewer last at 1ffb8dcb (fixed explore short forms). Claimed at run time: GFX-484 (05:50).
- Found while speccing: hints count walking days (`_route_day_map` sums base route days) while Foundation+ flies x0.67 via
  `Exploration.travel_days` -> SIM-284 (spec file). first_gear 3/10 in a year although Qingshi sells starter gear ->
  SIM-286 (measure first). Four explore places (Herb Valley, Back Alleys, Ancient Cave, Fallen Immortal's Battlefield)
  roll no autumn/winter happening for QR -> C-552.
- Planner shots (all regions + screens): marsh hall under the HUD panel, ridge plate under Next steps (WU-789 spec);
  journal season-task squares + crafting source lines wrap and repeat (WU-790); ridge flat and boulder-copied (GFX-485).
  Azure stream fixed by WU-787. Region shots render the whole 1600x1000 map scaled; the in-game camera clamps at edges.
- Systems has 4 ready rows (SIM-284..287); next planner: more systems work once QA-307's numbers are in.

## Planner 2026-12-23 01:10
- 11 landed since 19:10 (GFX-483, QA-303, SIM-273, C-550, SIM-275, WU-781, WU-782, SIM-276, QA-304, SIM-274, C-549).
  Reviewer last at 787876fb (nothing to fix). Claimed at run time: WU-783, WU-784, WU-785 (SIM-277 landed mid-run).
- SIM-273/274 landed without quiet_stretches or a balance refresh -> QA-307 (spec), which also adds an 'explore days per
  new story' counter that SIM-281 (dry-place skip) can use. The baseline's 3-year hints run still shows 'Explore Beast
  Ridge' acted 464 times (pre-SIM-273 numbers).
- Planner shots (all regions, screens): Azure's stream banks are straight full-height lines over mist/terraces (WU-787
  spec; Misty Forest's stream is fine, so it is Azure-specific); clan's disabled 'Found' button looks pressable (WU-788,
  app-wide disabled style); Woodcutter Wen's Clearing a bare square (GFX-484). Region shots give the player a spouse and
  children on purpose (screenshot_regions.gd line 37), so 'Your Son' plates on a day-1 mortal are not a bug.
- SIM-277 landed mid-run: the Foundation stall is the F-005d numbers (~11 years a stage); DESIGN.md question with default
  no change; SIM-283 (spec) is its main-method-hint follow-up. Owner questions pending: SIM-277 stall, SIM-275 mountain
  start (SIM-280). Systems has 5 ready rows.

## Planner 2026-12-22 19:10
- 12 landed since 13:10 (WU-778, WU-774, SIM-264, SIM-272, SIM-271, WU-775, WU-779, SIM-270, WU-780, C-548, SIM-266,
  SIM-265). Reviewer last at ba30a6eb (fixed SIM-264's verb). Claimed at run time: GFX-483, QA-303.
- Found while speccing: explore sites roll only their own `explore_tags` (else region tags), while
  `Exploration.unmet_happenings` unions region+place tags and the hint names the first place; the sim explores with region
  tags. SIM-273 (spec file) fixes the count/hint/sim, not what the game rolls. If the owner wants places to add to the
  region's tags instead, that is a design change.
- SIM-265's 'unactionable attempt the breakthrough x11' is the QR->Foundation goal line: the policy only acts on the
  'You are ready to break through' line (SIM-274 item 3), not a game bug.
- Planner shots (azure, market, screens): terraces = pale panes (WU-781), map roads (WU-782), shared item icons (WU-783),
  crafting All sources cut (WU-784), journal square bullets (WU-786). 'double venisons' is QA-303's plural fix (claimed).

## Planner 2026-12-22 13:10
- 10 landed since 07:10 (SIM-263, C-543, SIM-268, SIM-260, WU-776, GFX-482, SIM-262, SIM-269, C-544, WU-777). Reviewer
  last at 9e7a3f65 (cached WU-776's kneel scan). Claimed at run time: SIM-264, WU-774, WU-775, WU-778, QA-302.
- Theme: SIM-263's explore line is 4th (off the card) -> SIM-272 (spec, pastime-slot rule, Core too); mid-QR counter 0 ->
  SIM-271 (spec). SIM-269/SIM-268 left baseline + log noise stale -> QA-304. Array Master year one -> C-547; Core rumors C-546.
- Planner shots (all regions but azure, title, creation, screens): everything reads right except 'double azure pine
  needlesses' (QA-303 spec: plurals bypass items.json `plural`), apes/stags 'double boar hides/spirit herbs' (C-548 spec),
  creation portrait frame off-centre + wrapping hint column (WU-779 spec), ridge/forest plates (WU-780).
- Noticed, not filed: the ridge shows 'Qi x4' and '~7 days to the next stage' for a day-1 mortal (Qingshi 90 days). If a
  sim shows players rushing the ridge as mortals, that is a balance task.

## Planner 2026-12-22 07:10
- 11 landed since 01:10 (GFX-478, GFX-479, QA-300, SIM-267 items 1-3, GFX-480, C-541, WU-772, GFX-481, SIM-254, QA-301,
  WU-773). Reviewer last at f6f91a83, nothing to fix. Claimed at run time: SIM-262 (04:20), SIM-263 (06:06), WU-775 (06:35).
- Theme: SIM-254's baseline -> SIM-268 (market-day log line, stateless first-open-day-of-month rule, spec) and SIM-269
  (gathering/outing: notices count as info in the sim, policy attends the open ones, spec). SIM-270 = SIM-267 item 4.
- Planner shots (screens, marsh + azure first_hour): spar elder is a huge generated PixelFigure (GFX-482 spec); kneeling
  warden a squashed blob (WU-776 spec, crop instead of squash); marsh plates off their art (WU-777); map plates hide
  vignettes (WU-778); pink lilies (GFX-483). screens/map.png shows renowned regions as '?' (staging, QA-302 item 3).
- C-545 = Foundation rumors (C-541's shape). Screens script exits 134 after saving all PNGs (harmless so far).

## Planner 2026-12-22 01:10
- 10 landed since 19:10 (WU-767, WU-768, C-540, SIM-259, WU-770, WU-769, SIM-261, WU-771, SIM-256, C-542). Reviewer last
  at 29180264, nothing to fix. Claimed at run time: SIM-254 (re-claimed 22:21), SIM-262 (22:06), GFX-478 (23:50), GFX-479.
- Theme: SIM-256 says the 20 mid-QR happenings go unmet (policy never explores) -> SIM-263 (spec docs/specs/SIM-263.md),
  WU-774, SIM-266, C-541 (now 12 rumors incl. 4 craft), SIM-265 years 2-3. Crafting card line SIM-264 after SIM-262.
- C-542 loosened test_first_hour's Foundation-pill assertion to a seed scan -> QA-301 asserts it on the odds directly.
- Planner shots (screens, first_hour default, regions): mission board columns fine (WU-770); marsh places don't read as
  their names (GFX-480 spec); Azure Peak flat meadow (GFX-481); beaten Sword Pavilion Warden stands upright (WU-773);
  market plates (WU-775). Regions script still aborts after the ridge (6 of 7+ regions); QA-297 owns region-shot truth.

## Planner 2026-12-21 19:10
- 9 landed since 13:10 (SIM-257, QA-298 item 4 only, SIM-255, WU-764, WU-766, SIM-258, C-539, WU-765, SIM-253). Reviewer
  last at 71a1413b, nothing to fix. Claimed at run time: SIM-254 (18:05), WU-767 (18:35), WU-768 (17:50).
- Theme: the hints player's top unactionable rows (after SIM-253): Stone Skin x53 + contest goal x23 -> SIM-259 (spec);
  die-before-Core x19 survives SIM-257 + Foundation-years goal x31 -> SIM-260 (after SIM-254); treasury teaser -> SIM-261.
  Professions: hints player crafts 1 day per seed -> SIM-262 (does a craft pay?) and C-542 (craft choices on the road).
- SIM-255: patient breakthrough now ~equal to default (591 vs 594 median); default left unchanged, not an owner question.
- Planner shots (first_hour default, screens): HUD, crafting (WU-765) and the tipped boar (WU-764) look right. Mission
  rows mix orders and cut odds (WU-770 spec); techniques list cuts a long name (WU-771); map is mostly empty parchment
  with 'Unexplored' boxes (GFX-479). Region shots not rendered this run.

## Planner 2026-12-21 13:10
- 14 landed since 07:10 (GFX-474, SIM-247, C-538, C-522, SIM-250, SIM-249, WU-762, QA-296, WU-759, SIM-251, WU-763,
  C-357, WU-761, SIM-252). Reviewer last at 45fc4084, nothing to fix. Nothing claimed at run time.
- Theme: the quiet middle of Qi Refining. Baseline 'New days per month' for the hints player is 1-3 in months 5-12;
  only 21 encounters have min_stage 3-7 (2 for `mountain`) -> C-539/C-540 (spec docs/specs/C-539.md), C-541 rumors,
  SIM-256 measures after. SIM-247's 'die before Core' x29 unactionable -> SIM-257 (spec).
- Planner shots (first_hour, screens, regions): boar 'Defeated' but upright (WU-764); crafting icons/ingredients/reason
  (WU-765); market: 'Night Market Stall' plate on the Envoy Hall's roof, Envoy plate up-left (WU-768). Sheet with Goal
  first looks fine. Region shots still show the Qingshi day-0 log line (QA-297). The regions script aborts after the
  sixth region (ridge saved, then 'Aborted'): seasons not rendered this run; not filed, check if QA-297 sees it.
- QA-296: test_plate_overlaps fails under salts a/b/c (plate over Hunter Ma) -> WU-766 at the top of world-ui.

## Planner 2026-12-21 07:10
- 12 landed since 01:10 (QA-292, WU-756, SIM-242, SIM-243, SIM-244, WU-758, GFX-476, C-536, SIM-245, SIM-248, GFX-477,
  QA-293). Reviewer last at a0917275, nothing to fix. Claimed at run time: SIM-247, GFX-474. QA-296's claim (12-20 21:18)
  is past 4h, so it is open again.
- Theme of this round: the sect rank-1 goal. SIM-248: 'Finish a mission for an Inner Disciple' counts only min_rank-1
  missions, which are hard fights or rare deliveries -> SIM-249 (card names mission + gap) and C-538 (one doable tier
  mission per sect). SIM-243: patient wait never affords the 300-stone pill, but treasuries sell it for 250 contribution
  at rank 1 -> SIM-250. SIM-254 is the balance round after them.
- Planner shots (first_hour, regions, screens): first hour reads fine; Outskirts plate on Merchant Sun + season diamond
  (WU-759); far starts still show GUIDE-308's 'Season:' bullet (SIM-251, low: real games start in Qingshi); clan screen is
  a raw relations grid (WU-762); mid-game sheet leads with a forage line (WU-763). Map shows 'Unexplored' regions while the
  sheet lists renown there: likely shot staging, not filed.
- World-ui has only 4 ready rows (+ GFX-474 claimed): add two next run (ideas: Hermit Forge off the Azure road, GFX-476
  follow-up; the combat report's fallen boar reads upright).

## Planner 2026-12-21 01:10
- 11 landed since 19:10 (SIM-236, C-535, SIM-238, SIM-240, GFX-475, GFX-473, SIM-239, SIM-241, C-533, GFX-471, WU-757).
  Reviewer last at de84f596, nothing to fix. Claimed at run time: SIM-242, WU-756, QA-296.
- Undone halves: SIM-238 skipped its sim measurement -> SIM-243 (points at SIM-238.md parts 1-2); SIM-240 skipped items 3-4
  -> SIM-244 (docs/specs/SIM-244.md). SIM-239's fish forecast at 0.45/month accepted as close enough (no task).
- Planner shots (screenshot_regions, Winter first_hour): every non-Qingshi start shows 'Qingshi (10d): task, Peach-Blossom
  Bream' on day 1 (SIM-244); Azure terrace has two loose stair pieces and a faint edge (GFX-476); ridge flat (GFX-474);
  plates: Outskirts/diamond, Night Market roof, Ji far below his stall, Pill Pavilion over an NPC (WU-758). The winter
  'Peach Blossom Petal by the path' line is the shot script's day-0 message, not a forage bug (Foraging filters seasons):
  QA-297 cleans the shots up.
- Fewer world-ui rows than 6 ready (4 + WU-756 claimed): add one next run if GFX-476/WU-758 land.

## Planner 2026-12-20 19:10
- 11 landed since 13:10 (GFX-469, GFX-470, SIM-229, SIM-232, WU-754, WU-755, SIM-237, C-532, SIM-235, SIM-230, GFX-472).
  Reviewer last at 5b8d32a2, nothing to fix. Claimed at run time: SIM-236, GFX-471.
- SIM-229: not a hint-order bug; the hints sim attempts Foundation at 24-32 in 100 with no pill. SIM-238 (spec) measures a
  patient policy and adds a 'long shot' line naming the pill; kept as hint tuning (no owner question) because the spec lets
  the numbers decide. SIM-240 (spec): the contest goal held the HUD Goal line for x382 weeks in the 3-year sim.
- GFX-472's `stage_size_rule` substring bug: 'crow' in 'crown' -> broken_crown_crane / storm_crowned_ram_elder draw small;
  C-535 tags great beasts and fixes the match.
- Planner shots (Autumn first hour + screenshot_regions): first hour reads fine; Azure Peak and the Ridge read flat ->
  GFX-473 (spec, new `terrace` landmark) then GFX-474. Dropped QA-277/278/288/289/290 (stale owed-shot lists) to
  BACKLOG_DONE; QA now has fresh tasks QA-292..296.

## Planner 2026-12-20 13:10
- 10 landed since 07:10 (GFX-468, SIM-219, C-530, SIM-231, WU-750, WU-752, SIM-222, SIM-228, C-531, WU-749). Reviewer
  last at 42018461, nothing to fix. Claimed at run time: SIM-229 (second claim 12:05), GFX-469, GFX-470.
- SIM-228: the outer contest final is the same-sect rival, 0-8 in 100, so rank 1 stalls; new DESIGN question
  "(SIM-228) The sect rival as the contest final", SIM-233 blocked on it. SIM-222's numbers added to RIVAL-019.
- SIM-219 did not cut log noise (fish 0.73/month): SIM-232 widens the forecast window to 14 days. SIM-236 checks balance
  after SIM-229/232.
- Planner shots (Summer, first_hour): sheet pace "~1 year" vs HUD "~90 days" (SIM-237, docs/specs/SIM-237.md); label
  under the Next-steps card after joining (WU-755); boar half the player's size on the fight stage (GFX-472). Content:
  C-532/C-533/C-522/C-534 list every Foundation-to-Nascent foe still lacking defeat_lines/strike_verbs by id.
- QA's six tasks are old owed-shot lists; no QA worker has taken one lately. Consider pruning them next run.

## Planner 2026-12-20 07:10
- 9 landed since 01:10 (C-345, SIM-220, SIM-225, SIM-227, C-528, C-529, WU-751, GFX-467, SIM-226). Reviewer last at
  c05f4b48: fixed SIM-227's rank-0 line (rank 1 is won only at the outer contest), so rank 0 at Foundation is SIM-228's
  contest question; SIM-228 now spec'd with that note.
- SIM-226's baseline: hints-player Foundation median 618 -> 686, seed 9 never (time breakdown, 1095 days). SIM-229
  (docs/specs/SIM-229.md) bisects SIM-220/225/227/b3f6018f and fixes the hint order. SIM-230 names the qi-deviation cost
  in the breakthrough risk line (SIM-220 found it is what stalls players); SIM-231 dedups the mission line.
- Planner shots: mission board wider than 1280 px (detail pane and Take button cut) -> WU-752 top world-ui; jetty deck
  reads, its label far below -> GFX-469. GFX-468 spec'd. Content: C-530/C-531 (defeat lines and strike verbs for every
  early foe, ids listed), C-532.

## Planner 2026-12-20 01:10
- 12 landed since 19:10 (GFX-463, WU-745, SIM-210, C-526, C-527, SIM-221, WU-748, GFX-464, QA-286, SIM-223, SIM-224,
  WU-747). Reviewer last at b4695fd8 (green, no fixes). Claimed at run time: SIM-220 (stall short of Foundation).
- SIM-210: rank 1 needs 300 contribution AND an outer-contest win; the hints player does 1-2 missions before Foundation
  (SIM-227 names a doable mission toward the rank) and seeds 1/4 lose the contest final (SIM-228 measures).
- SIM-223/224 skipped the balance check; SIM-225 makes the sim act on the armour saving line and fixes the could-not-act
  classifier, SIM-226 runs the check after them (plus the reviewer's dead-code/weak-test notes).
- Planner shots: WU-745 Renown shows, WU-748 fine. New: GFX-467 pond jetty (six stumps in pale squares), WU-751 mission
  rows show pay, GFX-468 far houses on the fight stage, WU-749 QA-286's label overlaps, WU-750 owed shots; C-528/C-529.

## Planner 2026-12-19 19:10
- 12 landed since 13:10 (C-524, SIM-214, WU-742, SIM-216, GFX-462, SIM-215, WU-746, C-525, SIM-218, SIM-217, GFX-461,
  SIM-209). Reviewer last at 5f6dcdfd (green, no fixes). Claimed at run time: SIM-210, GFX-463, WU-745.
- Biggest finding is SIM-215's: with --practise, seed 9 sits at Qi Refining stage 8 on day 1417 (never Foundation). SIM-220
  (spec) is top systems; suspect the art-lag hint keeping the practise policy busy. SIM-221 then runs the balance check the
  reviewer asked for (SIM-216 + log-text commits) and bisects SIM-215's unexplained combat drift.
- SIM-209: armour at Foundation 3/10 because the hints player holds ~35 stones (SIM-223 armour saving line). The Foundation
  income question (SIM-164) stays the owner's.
- Planner shots (first_hour default, screens): GFX-462 (blue robe, own face), GFX-461 map icons, WU-746 names read right.
  New: GFX-464 Outskirts rocks (spec), WU-748 one realm plate at a time (spec). Woods card hedge is GFX-463 (claimed).
- New: SIM-220/221/223 (spec), SIM-219, SIM-222, SIM-224; GFX-464/WU-748 (spec), WU-747, GFX-465; C-527.

## Planner 2026-12-19 13:10
- 11 landed since 07:10 (SIM-204, C-520, WU-740, SIM-212, WU-743, GFX-459, SIM-211, GFX-460, SIM-213, SIM-205, WU-744).
  Reviewer last at aa5f1d21 (green, no fixes). Claimed at run time: SIM-214, WU-742, C-524.
- The reviewer's balance check (SIM-204 3x practice, SIM-211 almanac) went to systems as SIM-215 (top): the QA worker has
  landed only QA-284 in 3 days, so balance runs the reviewer asks for go to systems now. QA rows left as they are.
- Planner shots (first_hour default, screens): GFX-459/WU-743/WU-744 read right. New: male sect robes are masked ninja
  sheets that match neither the portrait nor the player, and the Azure player and Sword Pavilion Warden look alike on the
  stage (GFX-462, spec file); Techniques list truncates long names (WU-746); woods encounter card is a hedge of identical
  lime trees (GFX-463 with WU-740's leftovers).
- New: SIM-215 (spec), SIM-216 (spec file, contest goal), SIM-218 (spec, one practice log line), SIM-217; GFX-462 (spec
  file), WU-746 (spec), GFX-463, WU-745; C-526.

## Planner 2026-12-19 07:10
- 9 landed since 01:10 (GFX-453, GFX-458, GFX-456, SIM-206, C-523, SIM-208, WU-741, SIM-207, GFX-457). Reviewer last at
  3b31c6d2 (green), P0 reviewer table empty. Claimed at run time: SIM-204, SIM-205, WU-740, C-520.
- Rival story: the curious policy already turns the rival friendly 77% of checkpoints and meets rival_shares_insight 12
  times, so the "proud 100%" was the default policy only; the bitter path is what no sim reaches (SIM-214).
- SIM-208's baseline refresh also absorbed C-523's skipped balance run; QA-290 step (3) confirms C-523 explains the
  hints-player first-hour moves.
- Planner shots (Qingshi day 1-3, HUD screens): GFX-456/458, WU-741, SIM-206 read right. New: GFX-459 (stray brown blocks,
  confetti, empty Outskirts card), WU-743 (bar text contrast, "Boar. (explore ...)" join), GFX-461 (map mark dots), WU-744
  (sheet scroll hint), SIM-212 (HUD stage line at the real pace), SIM-211 (almanac 13 posts a month).
- New: SIM-211/212 (spec), SIM-213, SIM-214; GFX-459, WU-743, GFX-460 (spec), GFX-461, WU-744; C-525.

## Planner 2026-12-19 01:10
- 12 landed since 19:10 (GFX-452, SIM-199, C-521, SIM-200, WU-739, GFX-455, QA-284, SIM-201, GFX-454, SIM-203, WU-738,
  SIM-202). Reviewer last at e337c960 (green), P0 reviewer table empty. Claimed at run time: SIM-204, GFX-453, C-520.
- The SIM-199 "typical_level vs combat_balance Lv 5" worry is a non-issue: both use 1+2*realm_index (Foundation is index 2,
  so Lv 5); WU-738's "Lv 2 of 3" example is a Qi Refining character. Noted on SIM-204.
- Planner shots (Qingshi day 1-3, HUD screens): goal wraps whole (WU-739), woods card grounded (GFX-455), Techniques and bounty
  board fine. New: GFX-456 (stage houses read as boars), GFX-458 (woods card soil band, white poles, no depth), WU-741 (hp
  numbers, separator band), SIM-206 (sheet's "~906 years" forecast for a healthy member). Baseline read: rival proud 100% and
  one encounter only (C-523), outing reminder spam (SIM-208), repeated defeat lines (C-524).
- New: SIM-205/206 (spec files), SIM-207..210; GFX-456 (spec file), GFX-458 (spec), WU-741, GFX-457, WU-742; C-523, C-524;
  QA-290. QA-288 reduced to its shots (QA-284 did the balance run).
- The default screenshot_first_hour run still prints "Aborted" after its last shot (old QA-238/240 family); all PNGs save.

## Planner 2026-12-18 19:10
- 12 landed since 13:10 (WU-734, GFX-450, SIM-195, GFX-451, SIM-197, WU-736, SIM-198, C-519, SIM-194, WU-735, SIM-196,
  WU-737). Reviewer last at 88e29c03 (green), P0 reviewer table empty. Claimed at run time: GFX-452. QA has landed nothing
  since 04:50 (QA-284/288 each need a 25-min balance run); watch it next run.
- SIM-195: played Foundation members hold Lv 1-2 arts; art level is the biggest lever on bounty odds. Note
  `Techniques.typical_level` is 1+2*realm (Lv 3 at Foundation) while SIM-195's table says typical_player holds Lv 5 at
  Foundation stage 0: SIM-199/SIM-200 workers should check which one the bounty tuning really used.
- Planner shots (Qingshi day 1-2, screens): WU-735/736, SIM-197, bounty board fine. New: GFX-454 (fight stage depth),
  GFX-455 (woods card), WU-739 (goal cut to one line, bounty menu blank band), WU-738 (Techniques realm marks).
- New: SIM-199/200 (spec), SIM-201, SIM-203, SIM-204, SIM-202; WU-739, GFX-455, GFX-454, WU-738 (spec), WU-740; C-522.

## Planner 2026-12-18 13:10
- 12 landed since 07:10 (WU-733, GFX-446, SIM-189, GFX-448, C-517, SIM-190, GFX-449, GFX-447, SIM-191, SIM-192, SIM-193,
  C-518). Reviewer last at 4b354275 (green), P0 reviewer table empty. Claimed at run time: GFX-450, WU-734, QA-284.
- Planner shots (Qingshi Spring day 1-2, HUD screens): person foes and the fight log read right. Biggest find: a Foundation
  member with iron gear is 0 in 100 on the Foundation-entry bounty; bounties are tuned for `typical_player` (Lv 5 arts, best
  grade-2 gear), which real players may never match. SIM-195 measures it (spec file); SIM-196 waits on its result.
- New: SIM-195/197/198 (spec), SIM-196; GFX-451, WU-736, WU-735 (spec), GFX-452, WU-737, GFX-453; C-521, C-520 (C-519
  spec'd); QA-289. QA-288 also covers C-518's balance check.

## Planner 2026-12-18 07:10
- 10 landed since 01:10 (SIM-186, GFX-443, WU-732, SIM-179, GFX-444 x3, C-516, QA-283, GFX-445, SIM-187, SIM-188;
  QA-269 part 1). Reviewer last at d1793dab (green). P0 reviewer table empty. QA lands again. GFX-446 and WU-733 claimed.
- Planner shots (Qingshi/Azure Winter, Misty Autumn, screens): GFX-444/445/WU-732/SIM-188 read right. New: person foes are
  a dark blob on the fight stage (GFX-448), Winter saplings/bushes/Meditation Rock still green or teal (GFX-449), lime
  encounter backdrop (GFX-450), shop "for you" tags the starter knife for a Foundation player (SIM-193, WU-734), one-move
  foes repeat the move each round (SIM-191, C-519), "Nothing suits you" says 42 years instead of naming gear (SIM-190).
- Systems had no ready task: new SIM-189 (spec, trial line), SIM-190 (spec), SIM-191 (spec), SIM-192, SIM-193, SIM-194.
  QA-288 (spec: balance for C-516/SIM-179/SIM-187 + owed shots). QA-283's numbers added to DESIGN F-005d (GUIDE-135 note).

## Planner 2026-12-18 01:10
- 11 landed since 19:10 (GFX-440, SIM-177, SIM-184, GFX-441, C-514, WU-730, SIM-182, GFX-442, SIM-185, C-515, WU-731).
  Reviewer last at f21c8ffc (green). P0 reviewer table empty. GFX-443 claimed at run time.
- No QA commit since QA-282 (12-17 12:23, three QA runs): QA-283 (P0) moved to systems; QA-269/272/273/276 dropped as
  stale and replaced by QA-286 (today's arrival shots). If QA still lands nothing next run, the QA routine may be failing.
- Planner shots (Qingshi/Azure/ridge Winter, HUD screens): teal Winter rocks and crimson bare trees (GFX-444), dark grass
  dots on snow (GFX-445), labels on people (GFX-446), bounty rows say Deadly twice (WU-732), "Fat Den Wolves run"
  (SIM-186, SIM-187, C-518), stub fight in the screens shot (SIM-188). Screenshot scripts exit 134 at teardown after
  saving every PNG: harmless.
- New: SIM-186 (spec), SIM-187, SIM-188; WU-732, GFX-444, GFX-445 (spec), GFX-446, WU-733, GFX-447; C-517, C-518 (spec);
  QA-286, QA-287.

## Planner 2026-12-17 19:10
- 10 landed since 13:10 (GFX-434, GFX-435, C-513, SIM-180, GFX-438, WU-728, SIM-172, WU-729, SIM-183, GFX-439).
  Reviewer last at 74053324 (green, fixed scaled qi in worth lines). P0 reviewer table empty.
- Planner shots: WU-729's odds colours do not render (WU-730); "nothing suits you" row long and doubled "(5x qi) (x5.0)"
  (SIM-184 rough durations); map info pane overflows (WU-731); Misty/Qingshi Autumn still Summer green (GFX-441);
  marsh tufts bright, Azure pebble confetti (GFX-442, GFX-443). The screens shot's combat_report is a stub (same hp
  every round), not a bug.
- New: SIM-184 (spec), SIM-185; WU-730, GFX-441 (spec), GFX-442, WU-731, GFX-443; C-516 (spec); QA-284 (spec: C-513
  balance check + plate tests at 1280x800). Systems has 5 ready tasks; add one next run if SIM-179/184 land.

## Planner 2026-12-17 13:10
- 12 landed since 07:10 (GFX-432, C-510, SIM-176, GFX-433, SIM-178, GFX-436, QA-281, SIM-167, SIM-175, GFX-437,
  QA-282, C-512). Reviewer last at 40104bc8 (green); QA-282 filed and landed. P0 reviewer table empty.
- SIM-176's owed life numbers plus SIM-178's 10x contribution -> QA-283 (P0 qa): do members still keep to the caps?
- SIM-178 plateau (no mission line once the rank's contribution is held) -> SIM-179 (spec). "+%d qi" leftovers -> SIM-180.
- Planner shots (Qingshi/Misty Forest Summer, HUD screens): Qingshi grass good; other regions still lime confetti
  (GFX-438); world map lists festival stalls as shops on ordinary days and badges overlap labels (WU-728); bounty board
  of three Deadly hunts (WU-729, C-514); sheet "next realm ~1282 years (218 left)" with no advice (SIM-183).
- New: SIM-179/180 (spec), SIM-182, SIM-183; GFX-438, WU-728, WU-729 (spec), GFX-439, GFX-440; C-514, C-515 (spec);
  QA-283 (spec). SIM-172 marked spec. GFX-434/435 claimed at run time.

## Planner 2026-12-17 07:10
- 10 landed since 01:10 (GFX-431, GFX-429, F-005d, SIM-174, SIM-173, SIM-167 test-fix only, C-511, WU-727, QA-280,
  GFX-430). Review at 2c0e2cdd green; QA-280 (filed by reviewer) landed as a measurement with no data change.
- Real gap left by F-005d: fixed-qi sources ~40x bigger in meditation days -> SIM-176 (P0, spec file, realm
  `fixed_qi_scale`; planner default in DESIGN.md). Then SIM-177 retunes Soul Formation up.
- C-511 left an unexplained balance diff -> QA-281 (P0; systems may take it if qa does not).
- Planner shots (Summer market, marsh): lime tuft spray everywhere (GFX-432 widened), marsh boardwalk a straight fence
  (GFX-436), Pure Lotus Isle has no isle, guards on the Reed Hall (GFX-437).
- New: SIM-176, SIM-177, SIM-178 (spec), SIM-167 re-scoped (spec); GFX-434..437; C-513 (spec), C-512 spec'd; QA-281.

## Planner 2026-12-17 01:10
- 10 landed since 2026-12-14 12:10 (GFX-406, SIM-169, GFX-426, GFX-427, C-508, GFX-428, SIM-170, QA-279, C-509, SIM-171).
  Review at 85e3c28e: green. No run of any agent between 2026-12-14 18:26 and 2026-12-16 23:57 (usage ran out, most
  likely); owner notified with AGENTS.md's advice (slow the B workers first).
- F-005d moved to the top of systems with a "do not skip" note. SIM-170 skipped its measurement and price call -> SIM-173.
- Planner shots (Qingshi Spring; Azure Peak Winter as a member): GFX-429/430 (spec files), GFX-431..433, WU-727, C-511.
  The `--member` shot run leaves the sect notice card over every later shot (script only; GFX-429 part 5).
- New: SIM-173 (spec), SIM-174 (spec), SIM-175; GFX-429 (spec), GFX-430 (spec), GFX-431 (spec), GFX-432, GFX-433, WU-727;
  C-511 (spec), C-512; C-510 now spec'd (C-508 on main).

## Planner 2026-12-14 12:10
- 12 landed since 06:10 (SIM-152, C-506, GFX-420, QA-274, SIM-168, GFX-421, SIM-163, GFX-422, SIM-166, C-507, GFX-425,
  SIM-165). Review at c9030a07: green, nothing filed. GFX-406 and QA-279 claimed at run time (QA-279 since 09:11).
- QA worker still lands rarely: F-005d (owner's pacing answer, 9 days old) moved to systems with a spec note.
- Planner shots (Autumn: Qingshi, Azure Peak; screenshot_screens.gd): Qingshi, map, mission board, encounter fine. Azure
  Peak Autumn misfits -> GFX-426 (spec); bare first-technique goal at Azure Peak -> SIM-169 (spec). The screens shot's
  combat_report is staged lines (not a bug). Both shot scripts exit with "Aborted" (134) after saving: xvfb/ALSA only?
- New: SIM-169, SIM-170 (spec file), SIM-171, SIM-172; GFX-426 (spec file), GFX-427 (spec), GFX-428; C-508 (spec
  file), C-509 (spec), C-510. Owner question added: real CC0 sound from the pack's Audio folder (DESIGN.md).

## Planner 2026-12-14 06:10
- 10 landed since 00:10 (SIM-160, GFX-416, C-505, GFX-417, SIM-161, C-504, SIM-162, GFX-418, WU-726, GFX-419). Review at
  2f2a5995: green. SIM-152 (2nd claim, 06:06) and SIM-165 claimed at run time.
- **QA worker silent:** last QA commit 2026-12-13 10:24, no QA claim branch. QA-274 moved to systems and re-scoped: the
  hints player's Foundation day went 591 (6d8bcd32) -> 861 (f3e77589); bisect that window. Owner notified.
- Planner shots (Qingshi Summer, faces sheet): Qingshi/HUD/inventory/sheet fine; duplicate named faces -> GFX-420 (spec),
  fight-stage far village flat on the fighters' line -> GFX-421 (spec). Baseline's unactionable Foundation goals -> SIM-168.
- New: SIM-166 (spec, bounty row measured), SIM-167 (after SIM-152), SIM-168 (spec); GFX-422 (GFX-416/417 re-shots),
  GFX-425 (Myriad Peaks Ridge seasons); C-507 (spec, Foundation gift tastes); QA-279 (spec, plate-overlap test).

## Planner 2026-12-14 00:10
- 10 landed since 18:10 (SIM-158, C-500, SIM-157, GFX-412, GFX-413, SIM-159, SIM-156, SIM-147, GFX-414, GFX-415). Review at
  75bb0e91: green; its C-503 note -> SIM-161 (spec). C-505 and WU-726 claimed at run time; SIM-152's claim is 6h old.
- Planner shots (Spring, four starts): Sunken Palace Gate pillars flesh-pink/lime (fleshy lumps), dark blots by the marsh
  boardwalk, a red-orange monster-like figure in the market street -> GFX-416 (spec); person-sized sunflowers over Qingshi
  and Misty Forest in Spring -> GFX-417 (spec). Qingshi reads well otherwise.
- New: SIM-160 (spec, bounty row on the money line), SIM-161 (spec, `contribution_sect`), SIM-162 (owed balance run of
  SIM-147/C-500 + rogue lend week), SIM-163 (sim claims from the treasury), SIM-165 (first-technique goal says where),
  SIM-164 blocked on (SIM-157); GFX-418 (fight-stage leftovers), GFX-419 (named faces sheet); C-506 (spec, Core errands).

## Planner 2026-12-13 18:10
- 10 landed since 12:10 (GFX-404, SIM-153, GFX-407, SIM-154, GFX-408, GFX-409, C-503, SIM-155, GFX-411, GFX-410). Review at
  503c4cfa: green, nothing filed. SIM-147 and SIM-152 claimed at run time.
- Planner shots (Qingshi/market Autumn, forest/marsh Summer): orange-faced `Villager` sheet still in Qingshi, marsh mortal
  pool down to OldWoman after GFX-409, red hooded figures in market/marsh/forest -> GFX-412 (docs/specs/GFX-412.md); rust-red
  marsh trees read as coral -> GFX-413 (spec). Forest Summer and market look fine.
- New: SIM-158 (spec, SIM-153/154 tests and the substring match), SIM-159 (Core pill road, after SIM-157; SIM-157/156 now
  spec); WU-726 (spec, HUD arrow test + shot), GFX-414 (Winter leftovers), GFX-415 (fight stages per start); C-505 (spec,
  Blood Lotus NPC in the marsh), C-500 now spec; QA-278 (owed shots of this round).

## Planner 2026-12-13 12:10
- 12 landed since 06:10 (GFX-397, C-501, SIM-148, GFX-402, SIM-144, SIM-150, GFX-403, QA-275 part 1, GFX-401, GFX-405,
  SIM-151, C-502). Review at 33cc971c: green, nothing filed. SIM-147 and GFX-404 claimed at run time.
- Planner shots (Winter, misty_forest + qingshi_village): forest places still white puff rings -> GFX-407 (spec); Headman
  Zhou inside a white tree crown + Autumn orange trunks -> GFX-408 (spec); orange/red-faced villagers -> GFX-409.
- New: SIM-153 (spec, goal arrow follows the named foe, reviewer note), SIM-154 (spec, Foundation errand on the card),
  SIM-155 (road to Core); C-503 (spec, errands for Blood Lotus/Pavilion + contribution pay), C-504 (Summer marsh/market);
  GFX-410 (sect courts); QA-277 (owed measurements/shots, absorbs QA-275 parts 2-3). SIM-147 got the duty-line repeat.

## Planner 2026-12-13 06:10
- 11 landed since 00:10 (SIM-140, WU-725, SIM-145, SIM-146, GFX-399, GFX-400, C-499, QA-270, GFX-396, GFX-398, SIM-149).
  Review at 865f3a49 (whole-baseline refresh, QA-274 filed); GFX-396/398 and SIM-149 landed after it. SIM-144, SIM-147 and
  GFX-397 claimed at run time.
- Closed 18 stale QA rows (QA-199..QA-266, archived in BACKLOG_DONE) and moved F-005d (owner pacing) to 2nd in QA.
- Planner shots: Qingshi peach trunks and the forest stage "stump" read as fire -> GFX-402 (spec; the stump region is really
  an orange bush in TilesetVillageAbandoned); Misty Forest Winter buried in snow puffs -> GFX-403 (spec).
- New: SIM-150 (spec), SIM-151, SIM-152 (the card at Foundation/Core), SIM-148 now spec; C-502 (Foundation errands, spec);
  GFX-404 (family shot), GFX-405 (last shared icons), GFX-406 (Azure rock bias); QA-275, QA-276.

## Planner 2026-12-13 00:10
- 12 landed since 18:10 (GFX-392, C-498, SIM-141, SIM-136, GFX-393, GFX-394, QA-271, SIM-139, C-494, GFX-389b, SIM-142,
  GFX-395). Review at 3eb6780a with a full baseline refresh; SIM-139, C-494 and SIM-142 landed during it (next review).
  SIM-140 and WU-725 claimed at 00:05/00:35.
- Planner shots (Qingshi Autumn, Azure member Spring): Qingshi fight stage one lone hut + flame-like props -> GFX-399 (spec);
  Boar Hide feather icon -> GFX-398; Azure meadow strewn with grey boulders -> GFX-400 (spec); disciples clumped -> GFX-401.
- New systems: SIM-145 (spec, equip line past Qi Refining, reviewer note), SIM-146 (spec, card after a lost contest, adds
  contest_record last_day/last_rounds_won/last_foe with defaults), SIM-147, SIM-148, SIM-149. Content C-501 (spec, liked gifts),
  C-500 (Autumn outings); C-499 now spec. QA-273 owed shots + C-494 measurement. The old QA tail (QA-199..QA-262) is stale;
  prune it next run if the QA worker keeps skipping it.

## Planner 2026-12-12 18:10
- 12 landed since 12:10 (GFX-389 parts 1-2, GFX-387 part 2, C-497, SIM-130, SIM-135, GFX-390, WU-724, SIM-137, SIM-134,
  GFX-391, GFX-387b, SIM-138). Review at 5e62cb43, baseline refreshed at bfec202d. QA-267/QA-268 closed as superseded
  (reviewer refreshes cover them); QA-270 reduced to its measurements. C-494 claimed twice with nothing pushed: rewritten
  smaller (data + test, no balance check). SIM-136 claim expired without work; GFX-392 has a WIP branch (18:47).
- Planner shots: Azure member fight stage is the generic meadow with fighter-sized boulders -> GFX-393 (spec); Autumn forest
  strip/stage still summer green -> GFX-394 (spec); Azure boulder row -> GFX-389b; one icon for every pill -> GFX-396.
- New systems: SIM-141 (spec, equip-from-bag hint; reviewer note on SIM-130), SIM-139 (spec, SIM-134 friend slowdown),
  SIM-142, SIM-140, SIM-144. Content C-499 (Azure outings). QA-272 (owed shots/numbers of this round).

## Planner 2026-12-12 12:10
- 11 landed since 06:10 (GFX-386, GFX-387 part 1, SIM-133, C-496, SIM-131, GFX-388, WU-723, QA-269 (1), SIM-129, GFX-384,
  SIM-123); the stalled SIM-129/SIM-123/C-496 all landed. Review at e5948c1d, baseline refreshed there; QA-269, SIM-129 and
  SIM-123 landed after it with no check -> QA-270 (top of qa, also their owed measurements). QA-269 row kept for (2)+(3).
- Planner shots as a Pavilion member: market fight on Qingshi's meadow -> GFX-390 (spec); HUD cuts "Junior Stew..." and
  orphans "sect chamber" -> WU-724 (spec); Envoy Hall bare plank square -> folded into GFX-387b; market ground is meadow
  grass -> GFX-392. Journal (WU-723 fold) and character sheet read well.
- Systems restocked: SIM-130/C-494 now ready (SIM-129 landed), SIM-135 (sim trains for the contest, spec), SIM-136 (days
  270-420, spec), SIM-137 (reviewer note: clause sees today/people), SIM-138 (rogue days 90-180). C-498 marsh/city outings.

## Planner 2026-12-12 06:10
- 8 landed since 00:10 (C-495, SIM-127, SIM-128, GFX-381, GFX-382, GFX-383, SIM-132, GFX-385). Review at 5d659e44, baseline
  refreshed. Stalled on tests: SIM-129 (2 runs), SIM-123 (2 runs), C-496 (1 run): rows now point at the branch work and say
  land the green part first. If they stall again, split them further (code+tests vs measurement/balance as a QA task).
- Planner shots as a Blood Lotus member in the marsh: meadow look -> GFX-387 (spec), sunny fight stage + stray bar -> GFX-388
  (spec), short lecture line cut at "(the" -> SIM-123 (4), Qingshi season tasks in the far journal -> WU-723.
- New: SIM-123 rewritten (spec, marsh-aware card), SIM-133 (spec, contest-wait card), SIM-134, GFX-389 (leftovers).

## Planner 2026-12-12 00:10
- 10 landed since 18:10 (GFX-374, GFX-375, C-483, GFX-378, SIM-126, SIM-125, GFX-377, SIM-124, GFX-379, GFX-380). Review at
  d4e52df7. Claimed: C-495, SIM-123, SIM-127. SIM-126 never ran a balance check -> folded into QA-268.
- Planner shots: Winter trees = white blobs on the pack's orange root band -> GFX-381 (spec); duel backdrop houses at fighter
  height, encounter strip posts -> GFX-382 (spec); shrine dark box/no roof, fence not around the field -> GFX-383 (spec);
  GFX-384 (portrait frame), GFX-385 (mountain seasons), GFX-386 (market's empty corner). Marsh Winter, HUD, journal fine.
- Rogue: SIM-129 (spec; friend lines vs explore goal, sims pass events), SIM-130 (spec; first gear: a 25-stone sword exists,
  the sim never buys), C-494 after SIM-129. Blood Lotus poor roots never reach rank 1: treated as intended per the owner's
  F-005d answer; SIM-131 makes the card say what raises the odds. New content: C-496 (outings), C-497 (Winter encounters).

## Planner 2026-12-11 18:10
- 12 landed since 13:10 (SIM-119, GFX-370, SIM-120, GFX-373, C-493, GFX-372, SIM-118, SIM-122, GFX-376, C-492, SIM-114,
  GFX-369) plus QA-20261211-1 (uid file). Review at 3a37b2f5. C-492/SIM-114 unrefreshed -> QA-268 (P0, spec).
- Planner shots: screens consistent after GFX-372, techniques fine; mission board red/dim rows and the dialogue portrait ->
  GFX-378 (spec). Spare field still striped -> GFX-375 (spec). Azure stone rows + ridge summer stains -> GFX-377 (spec);
  ridge cliffs -> GFX-379; Old Shrine gargoyle -> GFX-380. `screenshot_*.gd` aborts at exit (free RIDs) after saving all PNGs.
- New also: SIM-125 (spec, rogue goal names a place + sim does headman work), SIM-126 (spec, buy-a-gift friend line),
  SIM-127 (other sects' first months), SIM-128 (days 90-210), C-495 (spec, Winter Solstice in Qingshi), C-494 (Hunter Ma pace).
  C-483 unblocked.

## Planner 2026-12-11 13:10
- 12 landed since 07:10 (C-490, GFX-365, SIM-116, GFX-367, GFX-368, FEST-015, SIM-117, GFX-366, GFX-371, C-482 with
  C-487, SIM-110). Review at 92ee8274. Claimed: SIM-114 (WIP branch), GFX-370, C-483 (waits on SIM-114: sim lending policy).
- QA-267 extended with SIM-110 (card change, no balance run) and C-482.
- Planner shots: list rows navy on brown, plank walls on crafting/mission board -> GFX-372 (spec). Ridge = stained meadow,
  stamped pines, Azure Peak rows of 4 identical stones -> GFX-373 (spec); ridge landmarks wrong -> GFX-376 (spec).
  Spare field still a striped board -> GFX-375. Misty Forest reads well.
- New also: SIM-119 (spec, idle days 65-86), SIM-120 (spec, festival likes on the card), SIM-122 (review guards),
  SIM-123 (demonic first months), SIM-124 (ladder re-measure), GFX-374 (winter marsh/market), C-492 (spec, Mid-Autumn in
  Qingshi), C-493 (spec, NPC thanks/festival-memory lines). NPC audit: 19/24 NPCs lack thanks_line.

## Planner 2026-12-11 07:10
- 12 landed since 01:10 (GFX-363, FEST-013, GFX-359c, SIM-112, GFX-360b, PERF-045, FEST-014, GFX-364, C-488, SIM-113,
  GFX-356b, SIM-115). Review at 5c7ae422 (reviewer refreshed the baseline through PERF-045). Claimed: GFX-365. C-482/C-483 claims expired again: trimmed both.
- Balance: FEST-014/SIM-113 skipped the check after the reviewer's refresh, C-488 saw unexplained drift -> QA-267 (P0).
- Planner shots: Qingshi reads well. Wood UI is the pack's loud orange on every screen -> GFX-367 (spec, recolour to
  walnut via sprites.json `recolor`, quiet list rows). Techniques names wrap 3 lines -> GFX-370. Marsh tilted dark squares,
  blobs, one tree sprite -> GFX-368. Spare field framed look -> GFX-371.
- New also: SIM-114 (spec), SIM-116 contest-month stretches (spec), FEST-015 (one contest a year across regions),
  SIM-117 (tests that assert), SIM-118 (rogue empty stretches), GFX-369.

## Planner 2026-12-11 01:10
- 11 landed since 19:10 (GFX-358, SECT-069, C-485, GFX-359b, PERF-044b, GFX-360 part, SECT-068, SIM-111, GFX-361, C-486,
  GFX-362). Review at f39e81b5, GFX-359c filed (claimed). Claimed: FEST-013 (two WIP branches), GFX-359c, C-482. C-483's
  claim expired with nothing landed.
- Rank-2 blood/pavilion odds too easy (79/99) -> C-488 raises trial_power_mult within the 2026-12-10 default (no owner call).
- Planner shots: wood theme shows everywhere now. Spare field board + ghostly shrine statue -> GFX-360b; Misty Forest
  label-only spots -> GFX-363 (new `glade` look); tab colours -> GFX-364; winter crater/terraces/market blobs -> GFX-366.
- New also: PERF-045 (cold card), FEST-014 (reachable festivals + `festival_likes`), SIM-114, SIM-115, GFX-365, C-489,
  C-490 (Double Ninth on Azure Peak, after FEST-013), QA-266.

## Planner 2026-12-10 19:10
- 7 landed since 13:10 (SECT-067, GFX-349d, SIM-104b, GFX-357, GFX-359, SIM-109, GFX-354b). Review at 900d9c5f, FEST-013
  filed (claimed). Claimed: FEST-013, SIM-111, GFX-358, C-483.
- Planner shots (Summer Qingshi/marsh/market + screenshot_screens): GFX-359's wood skins show on no screen (buttons still
  flat dark; pack button_normal.png is orange) -> GFX-359b at the top. Shrine rubble, flat spare field, grid lily pads,
  Meditation Rock post -> GFX-360. Festival red ring, Vault Seal block, Envoy slab, Waterfall Cave -> GFX-361. Marsh
  fishing spot and exit invisible -> GFX-362. Name plates near-only already exists (`show_all_labels` setting), no task.
- New also: SECT-069 (both-gates odds per sect), SIM-112 (empty stretches round 2), SIM-113 (hint length + loose asserts),
  C-487 (Double Ninth friends), QA-265 (owed sims and shots).

## Planner 2026-12-10 13:10
- 13 landed since 07:15 (WU-721, C-472, SIM-107, GFX-354 part, SECT-066 part, GFX-349c part 1, PERF-044 part 1, SECT-065,
  GFX-353, WU-722, GFX-356, SIM-108, C-478). Review at 0dc147de, QA-264 filed. Nothing claimed.
- SIM-104's finished commit 3b9d2410 sits only on `claude/SIM-104-duty-missed-on-road-landed` (never pushed to main, branch
  not cleaned): SIM-104b cherry-picks it and pays the balance runs SIM-108/SIM-104/C-472 skipped.
- Planner shots (Autumn Qingshi/Misty/Azure/ridge, journal, techniques): shrine ghost, flat well/herb beds, Waterfall Cave ->
  GFX-349d; checkerboard terraces and identical stone rows -> GFX-357; flat buttons/tabs -> GFX-359 (pack Theme Wood);
  flat peaks ground and the left-edge tile column -> GFX-358. New also: SECT-067 (spec file), SIM-111, SECT-068 (lecture
  note, SIM-106 fix 2), PERF-044b, SIM-110, GFX-354b, GFX-356b, C-485, C-486 (Double Ninth on the ridge).

## Planner 2026-12-10 12:10
- 11 landed since 00:10 (SIM-103, QA-263, PERF-042, SIM-105, GFX-352, GFX-349b, PERF-043, GFX-351, C-481, GFX-348b,
  SIM-106). Review at ffcabe7f, nothing filed. Claimed: SIM-104 (also an odd `-landed` branch, nothing on main), WU-721.
- QA-263: no rank 2 in 5 years in any sect. Note `sect_year.gd`'s ladder "ready" checks contribution only, not the
  Foundation gate, so "odds 0" may just be Qi Refining vs a Foundation examiner -> SECT-066 measures both gates first.
- Planner shots: arrival T-poles, isle square, Waterfall Cave, Envoy slab, Herb Patch, Vault Seal, range rings -> GFX-349c;
  Qingshi Winter striped fields, grey spare field, litter mounds -> GFX-354. New: SIM-107, C-483 (SIM-106 fixes 3 and 1),
  PERF-044, SIM-108 (reviewer's hall density note), SIM-109, WU-722, GFX-356. SIM-106 fix 2 (lecture note item) not filed yet.

## Planner 2026-12-10 00:10
- 10 landed since 12-07 19:14 (GFX-346, SIM-102, C-480, GFX-348 part, QA-245 part, GFX-349 part 1, SECT-064, C-479,
  GFX-350, WU-720). Workers idle 12-07 22:00 to 12-09 23:00 (usage) and earlier planner/reviewer runs did not happen.
  Review still at 1bce9085. A `wip SIM-102` commit (b9e30b9b) reached main untagged; its code is SIM-102's, flagged for the
  reviewer. Claimed at 01:10: SIM-103, QA-263.
- Planner shots (Qingshi Spring + Winter, Misty, Fallen Star, marsh Winter, inventory, sheet): `field_soil` maps a
  TilesetField colour fill (TilesetField.png is five plain fills, not soil), hence orange sheets / wooden decks ->
  GFX-352 (docs/specs/GFX-352.md, world-ui first; TilesetFloor has the grass-edged brown dirt). Remaining flat pieces ->
  GFX-349b. New: GFX-348b seasonal decor, WU-721 icon shares + `icon_tint`, GFX-353 duel river/lantern, SIM-105 friend
  progress on the HUD card, SIM-106 first-hour empty stretches, C-481 Pavilion examiner (then SECT-065), C-482.
- `screenshot_first_hour.gd` exits 134 under xvfb after writing PNGs; harmless.

## Planner 2026-12-07 18:10
- 10 landed (GFX-335, GFX-343, FOUND-008, GFX-344, GFX-345, C-476, C-477, SIM-100, GFX-347, WU-719). Review through
  1bce9085, nothing filed. Claimed at 18:10: GFX-346, SIM-102. SIM-103 and QA-256 claims expired with WIP commits.
- PERF-042 burnt five claims without landing: rescoped to the measurement only (spec), fix -> PERF-043.
- Planner shots (Qingshi Winter, Misty Forest, Fallen Star): Winter fields are white sheets -> GFX-348 (spec, first);
  flat/oversized set pieces -> GFX-349 (docs/specs/GFX-349.md). New: SECT-064 hall chamber (planner default in DESIGN),
  WU-720 cure tag in shops, GFX-350 duel props, GFX-351 sect robes, C-480 elder lines, QA-263 balance after C-476/C-477.
  Note: screenshot runs with several regions overwrite region PNGs of earlier runs; copy between runs.

## Planner 2026-12-07 12:10
- 11 landed (GFX-338, GFX-341, SIM-098, GFX-342, GFX-340, QA-261, WU-718, SIM-101, C-475, C-457, SIM-099). Review through
  a06198bd, nothing filed. Claimed at 12:10: GFX-343, GFX-335, QA-256, PERF-042 (fourth claim).
- Planner shots (1280x800, day 1 Spring, female: Qingshi, marsh, Azure Peak; screens): the woman, stumps and pack icons read
  well. Left: one stone door for all six inheritance sites, stump for every meditation spot -> GFX-344 (spec); marsh boulders,
  Azure grey bars, Crystal Vein, Sunken Palace Gate arch, tall arrival post -> GFX-345 (spec); Qingshi's procedural fields,
  herb slope and shrine -> GFX-347; seasonal pass -> GFX-348. I could not find what draws the arrival post (not PlaceArt._gate).
- New planner defaults in DESIGN (FOUND-008 first gate forgives; C-477 shorter breakthrough injuries + sect cure pill; C-476
  lowers rank-2 contribution). Owner items: none blocking.

## Planner 2026-12-07 06:10
- 12 landed (C-465, GFX-336, SIM-094, SECT-063, SIM-096, GFX-337, QA-260, C-474, GFX-339, SIM-097, SIM-095, WU-717).
  Review through e8e8ce25, nothing filed. Claimed at 06:10: PERF-042 (third claim), GFX-338.
- Planner shots (1280x800, day 1 Spring: Qingshi, Misty Forest, Fallen Star; screens): regions read well. Left: procedural
  set pieces and 58-px Qingshi stones -> GFX-340 (spec); procedural item glyphs -> GFX-341 (spec); the world player is
  always Villager3 (male) and UI portraits are PixelFigure -> GFX-342 (spec).
- SIM-097: rank 2 unreachable in 5 years, and most seeds end under Meridian Rupture (x0.3) -> SIM-098 (spec), SIM-101
  (spec), C-476 (planner default in DESIGN: rank 2 ~2-3 years after rank 1). Owner items: none blocking.

## Planner 2026-12-07 00:10
- 9 landed (GFX-332, GFX-334, SIM-093, GUIDE-358, WU-711, C-473, SIM-092, GFX-333 parts 1-2, WU-716). Review through
  cfffdfb5: Zhi made a cultivator, QA-260 filed (P0 balance check). Claimed at 00:10: PERF-042, SIM-094, C-465 and a
  GFX-333 leftovers branch (its parts 3-4 now live in GFX-336).
- Planner shots (1280x800, day 1 Spring: Qingshi, marsh, both peaks; screens): WU-716 works. Left: marsh black boulders,
  Tian's clump, reeds -> GFX-336; peak L-lines, grey slab bars, terrace rects, rocks by Pedlar Kong -> GFX-337; procedural
  backdrops behind pack people on the duel stage/encounter card -> GFX-339; sect vignettes -> WU-717; Zhi/Heng sheets -> GFX-338.
- The outer contest's foes are not fellow disciples (owner answer SECT-046) -> SECT-063 (spec, stat copies so no balance
  move), then C-472 tunes. The combat report has a short summary mode (the screens shot shows the full blow list
  (CombatReport `_collapsed` + "every blow"); no task. Owner items: none blocking.

## Planner 2026-12-06 18:10
- 14 landed (PERF-041, SIM-081, SECT-050, C-470, GUIDE-357, WU-715, GFX-330, SECT-051, GFX-328 part 1, C-464, C-471,
  SIM-090, GFX-331, SIM-084). Review through 4ecebb83: two fixes in place, nothing filed. Claimed at 18:10: GFX-332,
  PERF-042. WU-711's finished plate test is on `origin/claude/WU-711-plate-test` (43eba114).
- Planner shots (1280x800, day 1 Spring, five regions): Qingshi fine, Elder Mo's plate shows. Peaks: big black-outlined
  rock blobs, one on Pedlar Kong's stall, brown ridge spires -> GFX-334 (spec); Misty/marsh/Qingshi leftover clumps ->
  GFX-333 (spec); plates on stall roofs -> WU-716.
- SECT-050 left the sim unable to reach rank 1 (never enters the contest) -> SIM-093 (spec), then C-472 tunes the contest;
  GUIDE-358 (spec) ports the trial Prepare line to the contest. SIM-084 found the long weeks are honest season loops
  (not filed). Owner items: none blocking.

## Planner 2026-12-06 12:10
- 8 landed (PERF-040, GFX-326, SIM-089, C-469, GFX-327, GUIDE-356, GFX-329, WU-714). Review through 82ad809f: three fixes in
  place, nothing filed. Claimed at 12:10: SECT-050 (w3 has a finished commit), C-470, GFX-328, PERF-041. WU-711 lapsed
  twice: its plate-test branch has a finished commit; the BACKLOG row says to cherry-pick it.
- Planner shots (1280x800, day 1 Spring: Qingshi, Azure Peak, Myriad Peaks Ridge): Elder Mo (first goal) has no name plate ->
  WU-715 (spec). Peaks: outlined green mounds and brown cliff spires -> GFX-330 (spec); flat ground -> GFX-332.
- New: WU-715, GFX-330, GUIDE-357 (specs), GFX-331, GFX-332, SIM-090, PERF-042, C-471. QA-259 also owns GFX-326's defeat and
  python shots. Owner items: none blocking.

## Planner 2026-12-06 06:10
- 11 landed (C-468, WU-712, GFX-317, QA-258, LIFE-004, SIM-088, GFX-325, GFX-324, LIFE-005, C-009b, WU-713). Review
  through 76a2c562: clinic label fixed in place, nothing filed. Claimed at 06:10: SECT-050 (r3 + w2 branches), PERF-040
  (two branches), WU-711 (two). If SECT-050 or PERF-040 lapse again next run, split them.
- Planner shots (1280x800, day 1 Spring, all six regions + wild_boar/mist_python fights): duel stage person ~130 px vs
  boar ~55 px, fallen player and "Defeated" plate clipped -> GFX-326 (spec). Azure Peak/Myriad Peaks Ridge still
  placeholder pines/boulders -> GFX-327 (spec). Exit posts and leftover grove/rock placeholders -> GFX-328.
- New: GFX-326, GFX-327 (specs), GFX-328, GFX-329, WU-714, PERF-041, SIM-089 (spec), GUIDE-356, C-469 (spec), C-470,
  QA-259. QA-256 is ready (C-009b landed) and also owns C-009b's drift check. Done table archived to 27 rows.
- Owner items: none blocking.

## Planner 2026-12-06 00:10
- 8 landed (GFX-322, GFX-321, SIM-087, GFX-319, LIFE-003, GFX-318, GFX-323, WORLD-009). Review through 99becda1: nothing
  filed. Claimed at 00:10: SECT-050 (fourth claim), PERF-040, C-468, WU-711, WU-712.
- Planner shots (1280x800, day 1 Spring: Qingshi, Misty Forest, Withered Bone Marsh, rival dialogue): Qingshi and the
  faceset dialogue read well. Misty Forest keeps placeholder willows; the marsh is all placeholder -> GFX-325 (spec).
  Beasts are still generated figures (kindless ones are round blobs) -> GFX-324 (spec). Friend cards -> WU-713.
- New: GFX-325, GFX-324, WU-713, LIFE-004 (spec: sheet and card use the same density), LIFE-005 lifespan remedy line,
  SIM-088 seeds 4/6 at the gate, QA-258 trees test + shots. SIM-081 now also owes the first-hour sections.
- CHANGELOG lines before 2026-11-06 moved to the archive. Owner items: none blocking.
- The shot script aborts (rc 134) at exit after saving the PNGs: harmless.

## Planner 2026-12-05 18:10
- 10 landed (QA-257, GFX-005, WU-710 part 1, NAME-001, LIFE-002, WORLD-008, END-002, GFX-320, C-467, PERF-039). Review
  through 61b3197f fixed END-002's blocking and GUIDE-354's duty gate in place; nothing filed. P0 reviewer table is empty.
  Claimed at 18:10: GFX-321, GFX-322, SECT-050 (third claim, a WIP branch exists), SIM-087. C-009b and GFX-317 claims lapsed.
- Planner shots (1280x800, day 1 Spring: Fallen Star, Azure Peak, Misty Forest): pack people everywhere, but GFX-320 used
  off-genre sheets (Caveman, Eskimo, Sultan, Knight, Gladiator, Camouflage) -> GFX-323 (spec: allowlist + stale cache).
  Misty Forest mixes placeholder clumps with pack pines (GFX-319). Fallen Star's card covers the NE stalls at 1280x800.
- New: GFX-323 (spec), PERF-040 (spec, hints() still 19-68 ms), LIFE-003 years-to-next-realm vs. years left, WU-712
  report before epilogue, WORLD-009 storm shelters, SECT-051 contest on the card, C-468 keepers' names. F-005d and WU-711 got notes.
- Owner items: none blocking. The import in a fresh container hangs after "loading_editor_layout" DONE: kill godot and go on.

## Planner 2026-12-05 12:10
- 10 landed (SIM-085, SIM-086, GFX-002, C-447, C-466, GFX-003, F-005e, GFX-004, GUIDE-354, END-001). Review through aba55c6d
  fixed two small things and filed QA-257 (balance after C-447/F-005e; I folded C-466/SIM-085/SIM-086's unrefreshed
  sections into it). Claimed at 12:10: SECT-050, NAME-001, GFX-005, GFX-317, WU-710, C-009b.
- Planner shots (1280x800, Qingshi day 1 Spring and Winter): the pack art reads well. Pack trees (48x48 at scale) cover the
  Village Outskirts exit and the crop field, Elder Mo's plate is missing in Spring -> GFX-322 (spec). The orange trunks
  under the blossom trees are the pack's own art, not a bad rect. The shot player is "Lin Feng" (NAME-001 renames it).
- New: GFX-319 Misty Forest pack art (spec), GFX-320 other regions' people + sect pools, GFX-321 facesets in talk,
  GFX-318 idle/strike frames, LIFE-002 arts add lifespan (spec, planner default in DESIGN.md), WORLD-008 stable villager
  haunts (spec), PERF-039 best-buy cache (spec), SIM-087 two years at the gate. END-002 spec'd (ready), F-005d ready.
- Owner items: none blocking; LIFE-002's numbers are a planner default.

## Planner 2026-12-04 18:10
- 10 landed (GFX-311, WU-703, QA-254, GUIDE-348 part 1, GUIDE-349, WU-705 part 1, GFX-312, SIM-082, GUIDE-350, C-459).
  Review through 0df291c3 fixed WU-703's last pass in place; nothing filed. A "WIP WU-703" commit reached main (header note added).
  Claimed at 18:10: SIM-076, SIM-083, WU-706, GFX-313.
- Planner shots (1280x720, day 1, Autumn): Qingshi card "Land a Maple Roach at Misty Pond Jetty" has no region/trip next to
  Qingshi's own jetty -> GUIDE-352 (spec); unbuilt jetty posts are black squares -> GFX-314 (with GFX-312's dead trees).
  Misty Forest fine apart from WU-707's unnamed figures.
- New: GUIDE-351 (docs/specs/GUIDE-351.md: style line with place/price, practise gate, GUIDE-350 tip, GUIDE-349 length test),
  SIM-085 (does anyone spend; best-buy line), SIM-084, WU-708 (docs/specs/WU-708.md: lost delve card + WU-705/GUIDE-350 shots),
  WU-709 (WU-703's owed plate shots), GFX-315 (Fallen Star Market seasons), C-462 ({villager} pronouns), QA-255 (bounty hunter bisect).
- Owner items unchanged: GFX-002 pack, F-005d/C-009 (C-447)/SECT-046, END-001.

## Planner 2026-12-04 12:10
- 8 landed (SIM-078, WU-704, C-454, PERF-037, SIM-079, WU-702, SIM-080, C-458). Review through 6585e02a: nothing filed.
  Claimed at 12:10: GUIDE-348, SIM-076, WU-703, GFX-311.
- Planner shots (1280x720, day 1, Spring): Qingshi first screen has the player spawned on Hunter Ma, his faded plate across
  the Bounty Board label -> WU-706 (spec). Misty Forest reads well; its home line lacks the item (GUIDE-348 owns it).
- New: GUIDE-349 (friend line gets a card slot until the first Friend; planner default in DESIGN.md), GUIDE-350 (open-realm
  line rates floor 1), SIM-082 (97-day walk), SIM-083 (odds calibration), WU-705 (bigger duel figures, delve loss card,
  shop scroll), PERF-038 (status panel lazy), C-460/C-461 (a third deep villager in the forest and the marsh), QA-254
  (refresh first-hour baseline after SIM-079/080; QA has landed nothing since 11-30, so it is short and on top).
- Owner items unchanged: GFX-002 pack, F-005d/C-009 (C-447)/SECT-046, END-001.

## Planner 2026-12-04 06:10
- 11 landed (SIM-075, C-449, WU-701, GUIDE-346, GUIDE-347, WU-699 part 3, GFX-310, GFX-309, SIM-077, C-456, PERF-036);
  WU-699 closed, its rest moved to WU-703. Review through 51fa3032: nothing filed. SIM-076 and SIM-078 claimed at 06:10.
- Planner shots (1280x720, day 1): Azure Peak Winter home line still "Winter task" with no item, and the marsh's "No
  fighting style: Iron Fist" line -> GUIDE-348 (spec); right-edge plate stack + Patriarch's plate on his head + marsh
  Scroll Seller plate -> WU-703 (docs/specs/WU-703.md). Qingshi Autumn looks good.
- New: SIM-079 (sim delves; C-449 target), SIM-080 (first friend ~1420 days), SIM-081 (first hour after SIM-076),
  PERF-037 (journal 133 ms first open), WU-704 (render the new Azure Peak shop), GFX-311 (marsh autumn), GFX-312 (Misty
  Forest by season), C-458 (forest seasonal encounters), C-459 (stones sinks in the other first regions).
- Owner items unchanged: GFX-002 pack, F-005d/C-009 (C-447)/SECT-046, END-001.

## Planner 2026-12-03 18:10
- 12 landed (GUIDE-340, PERF-035, SIM-068, C-452, GFX-307, GFX-306, SIM-071, GUIDE-343, GFX-305, SIM-070, WU-695, C-406);
  C-441 dropped (C-406 found it already covered). No review since 97110f42 (reviewer runs next at 21:40).
- Biggest number: SIM-068's hints player attempts Foundation at a median day 1484 (was 797) since SIM-067's season walks ->
  SIM-073 (trace + fix card rank or sim policy; target <= 900).
- Planner shots (1280x720): Qingshi Summer and Misty Forest Autumn look good; Azure Peak Winter card "Home to Qingshi
  (10 days): Winter task" lost the task -> GUIDE-344 (docs/specs/GUIDE-344.md, with the idle home trips); right-edge plates
  stack at Azure Peak + WU-695/GFX-305 label follow-ups -> WU-699 (docs/specs/WU-699.md); beaten boar a blob + empty band in
  the combat report -> WU-700; C-455 per-foe defeat lines.
- New larger tasks: GFX-308/GFX-309 (Azure Peak and the marsh by season), C-453/C-454 (seasonal mountain/marsh meetings),
  GUIDE-345 (season task from the sect hall), SIM-074/SIM-075, PERF-036.
- Owner items unchanged: GFX-002 pack, F-005d/C-009 (C-447)/SECT-046, END-001.

## Planner 2026-12-03 12:10 (2nd run that day; the 06:10 run labelled itself 12:10)
- 9 landed (GFX-302, GUIDE-341, WU-696, GUIDE-342, C-451, GFX-304 part 1, WU-697, PERF-034, GUIDE-337). Review through 97110f42
  deflaked a test, nothing filed. Shot follow-ups three workers skipped -> GFX-305 (docs/specs/GFX-305.md).
- Planner shots (Summer day 1, 1280x720): Qingshi card cut the Lotus Bass to "Land…" but kept the place twice; Misty Forest
  "task here" line 3 lines -> GUIDE-343 (docs/specs/GUIDE-343.md) + C-452 (shorter season texts). Leafless clump in the summer
  forest -> GFX-306; unexplained gold diamonds -> GFX-307; faded Hunter Ma plate + labels touching HUD panels -> WU-698.
- New measurement: SIM-071 (winter perch 3/6 + lend line), SIM-072 (stale card lines). PERF-035 the rest of the lazy HUD.
- Claims active at 12:10: GUIDE-340, SIM-070, C-441, C-406, WU-695. C-449's claim expired unlanded.
- Owner items unchanged: GFX-002 pack, F-005d/C-009 (C-447)/SECT-046, END-001.

## Planner 2026-12-01 06:10
- 10 landed (GFX-294, GFX-295, GUIDE-327, SEASON-027, GUIDE-328, WU-683, GFX-296, GUIDE-330, GUIDE-329, WU-684). Review through
  7a2782a: GUIDE-328's rebase reverted SEASON-027 (restored); header now tells workers to check `git diff --stat` after rebase.
- SEASON-027: game counts fine, sim was wrong; sets spring/summer 5/6, autumn 1/6, winter 0/6 -> C-437 (still unlanded,
  6ff86a2), SEASON-028 (docs/specs/SEASON-028.md: away lines for Qingshi's winter perch and the lanterns), SIM-062 measures.
- GUIDE-328/329/330 unmeasured -> SIM-061 (spec). GUIDE-329's line never shows in Qingshi (no gear within 2 days): C-447 blocked
  on the owner's C-009 village-smith question (note added in DESIGN.md).
- Planner shots (Qingshi Autumn/Winter 1280x720): autumn ground fine but litter invisible, centre empty -> GFX-298; winter road
  edges still a thin straight white line, yards flat grey rectangles -> GFX-297 (spec); Jetty label floats off the pond,
  Meditation Rock label on Elder Mo's lectern -> WU-686 (spec). New: GUIDE-331, WU-687, GFX-299.
- Owner items unchanged: GFX-002 pack, F-005d/C-009 (now also C-447)/SECT-046, END-001.

## Planner 2026-12-01 00:10
- 8 landed (GUIDE-324, SIM-057, WU-681, WU-682, GFX-293, SIM-059, WU-675 part 1, SIM-058); review through 2744793 fixed two
  can't-fail tests and a doc comment (notes only).
- Biggest find: the SIM-047 table shows every year-1 season task 0/6 seeds (even the 99% boar) -> SEASON-027
  (docs/specs/SEASON-027.md): tests that each kind counts, per-task why, data fixes. SIM-056 now waits on it.
- C-437 part 1 finished a third time (6ff86a2, cherry-picks cleanly) and never landed: row says land only that.
  GUIDE-327 claimed twice (20:06, 00:06) with nothing pushed.
- SIM-059's injury follow-up is already covered ("Treat your injuries" ranks high in Guidance.hints); not tasked.
- Planner shots (Qingshi winter/spring/autumn, 1280x720): winter good but road drifts read as lane dashes and patches as
  stickers -> GFX-295 (spec); autumn ground still summer green -> GFX-296. Shot runs still end "Aborted" after saving.
- New: GUIDE-328 (style line ranks up), GUIDE-330 + WU-685 (friend requests kept), GUIDE-329 (first weapon), SIM-060, WU-684.
- Owner items unchanged: GFX-002 pack, F-005d/C-009/SECT-046, END-001.

## Planner 2026-11-30 18:10
- 10 landed (GUIDE-323, GFX-292, WU-678, WU-679, GFX-291, GUIDE-325, C-446, GUIDE-326, WU-680, SIM-052); review through
  9fe20b3 fixed a guarded assert and misplaced doc comments; its notes went into WU-681/WU-682 and QA-225.
- SIM-052: ten first-year rows `never` in 6/6 seeds, largely because the `--firsts` test player has no action for them ->
  SIM-057 (docs/specs/SIM-057.md) first, then SIM-058 (friend lines); SIM-056 (year two) waits for both. SIM-059 asks why
  seeds 4/6 stay weak (C-446 follow-up).
- Unlanded finished commits: GUIDE-324 c971650 (claude/GUIDE-324-first-fighting-style; a reclaim is active),
  C-437 part 1 bd7cace (claude/C-437-season-sets-first-year-5). Rows say to cherry-pick and land.
- Planner shot (Qingshi `--season=Winter`, 1280x720): looks good overall; season task twice on the card + cut + a stray
  ". at" -> WU-681 (spec); flat winter ground -> GFX-293 (spec file); GFX-294 warm windows/breath; WU-683 journal season
  rows. Shot run still ends "Aborted" after saving every PNG.
- Owner items unchanged: GFX-002 pack, F-005d/C-009/SECT-046, END-001.
- Next planner: read SIM-057's per-row reasons; rows marked `never offered`/`acted, failed` are real game gaps to task.

## Planner 2026-11-30 12:10
- 9 landed (WU-672, GFX-289, GUIDE-320, GFX-290, WU-677, GUIDE-321, GUIDE-322, C-445, SECT-062); review through 929ba2f
  fixed one guarded assert; its GUIDE-320/322 notes -> GUIDE-325.
- GUIDE-321 missed acceptance (teacher favor never earned) -> GUIDE-324 (docs/specs/GUIDE-324.md). C-445 overshot -> C-446.
  GUIDE-320's sim numbers were not measured; SIM-052 still owes them.
- Planner shots (1280x720): Qingshi arrival looks good, but the status card is plain text -> GFX-292 (docs/specs/GFX-292.md);
  the `--delve` shot shows the delve card stacked over another card -> WU-679. Shot runs still end "Aborted" after saving.
- New: GUIDE-326 (next floor), SIM-056 (year two measured), GFX-291 (per-realm rift looks), WU-680 (shot pass).
- Owner items unchanged: GFX-002 pack, F-005d/C-009/SECT-046, END-001.

## Planner 2026-11-30 06:10
- 11 landed (C-442, SIM-054, GFX-288, QA-193, WU-676, SECT-061, GUIDE-318, WU-673, WU-674, SIM-053, GUIDE-319); review through
  10603b2 fixed two always-passing tests. QA is running again (QA-193).
- SIM-053: GUIDE-318 regressed the first year (home-call ping-pong, 100-205 travel days, 0/18 season tasks) -> GUIDE-320
  (docs/specs/GUIDE-320.md) first for systems. Then GUIDE-321 (practice never shows), GUIDE-322 (realm on the calendar),
  GUIDE-323 (first craft); SIM-052 measures the batch.
- SIM-054: Verdant Remnant floor 1 Deadly in 5/6 seeds on day 200 -> C-445 (weaker garden wolf, needs balance check).
- Planner shot (Misty Forest `--realm-open`, 1280x720): flat rift, HUD line wraps mid-parenthesis -> GFX-289; delve has no
  card -> WU-677 (docs/specs/WU-677.md). Shot run still ends "Aborted" after saving all PNGs.
- Owner items unchanged: GFX-002 pack, F-005d/C-009/SECT-046, END-001.
- Next planner: read GUIDE-320's --firsts numbers; if season tasks are still ~0, check whether the sim's _season_gather
  actually progresses catch/gather tasks (a sim bug would look the same).

## Planner 2026-11-30 00:10
- 8 landed (GUIDE-315, GFX-286, SECT-060, GUIDE-317, GFX-287, WU-671, QA-252, GUIDE-313); review through 5aae68d filed nothing.
- First season task of the year still never happens in the sim: disciples live away from Qingshi -> GUIDE-318 lets the
  home-call line carry a season task all season until the first one is done.
- Planner shot (Blood Lotus, --coming-up, 1280x720): coming-up line + calendar key work; calendar legend/caption confusing -> WU-676.
- C-437 has a newer wip (4486728) on its -3 branch. QA still silent since QA-251. Owner items unchanged: GFX-002 pack,
  F-005d/C-009/SECT-046, END-001.

## Planner 2026-11-29 12:10
- 7 landed (GFX-281, SECT-058, GUIDE-312, WU-668, QA-247, GUIDE-314, WU-667); review through 55dc0c8 filed nothing.
- No friend joins the sect in year 1 because the "Grow closer" line for the joinable friend is never in the top 2 (favor
  stalls at ~42 < 60) -> GUIDE-315 (spec file). If it still fails, `friend_invite.min_favor` is the next (small) call.
- Planner shots (Qingshi + Azure Peak, winter, 1280x720): label overlaps at the Qingshi crossroads -> GFX-283 (spec file).
  Year-end gathering got WU-669 (card + shot flag) and GFX-285 (lanterns). Shot runs still end "Aborted" after saving.
- C-437 keeps ending as unlanded wip on an expired claim: the row now says to land part 1 alone first.
- QA still silent since QA-251. Owner items unchanged: GFX-002 pack, F-005d/C-009/SECT-046, END-001.

## Planner 2026-11-29 00:10
- 11 landed (WU-661, WU-659, RV-020, WU-662, GUIDE-310, C-438, SIM-050, GFX-277, WU-663, SIM-051, C-439); review through
  767bdf9 fixed FOLK-061's stranded encounter; its notes became SECT-057 (mate day reachability, planner default in DESIGN.md)
  and WU-665 (friend-meditation Callable guard), both at the top.
- SIM-050: no friend ever joins the player's sect in a first year, so the whole sect-mate chain is unseen -> GUIDE-311 (spec),
  SIM-049 re-measures after it. Winter: SECT-058 year-end gathering (planner default), C-443 and SIM-052 after it.
- World-ui: GFX-278 (names off people, spec), GFX-280 (a friend who comes along follows you, spec), GFX-279 mountain ground,
  WU-667 gamepad audit of the new cards; QA-247 moved to world-ui.
- Planner shots (`--member=azure_cloud_sect --outing-window` 1280x800, default run 1280x720): Qingshi and the HUD read well;
  Azure Peak's ground is flat between buildings (GFX-279); lecture figures sit at y 700-790 under the key bar (in GFX-278).
  Every shot run still ends "Aborted" (exit 134) after the last PNG; all PNGs are saved, likely GL teardown under xvfb.
- C-437's claim expired with a finished commit (bd29487) on its branch: the row says to cherry-pick it.
- QA still silent (nothing since QA-251, 2026-11-27 01:35). Owner items unchanged: GFX-002 pack, F-005d/C-009/SECT-046, END-001.
- Next planner: read GUIDE-311's "first friend joins your sect" numbers; if still 0/6, the blocker is `friend_invite` (rank 1,
  favor 60) timing, which is a balance call (small default) to make in DESIGN.md.

## Planner 2026-11-28 06:10
- 12 landed; review through 45a4aa9 fixed C-433's welcome line. SIM-044/SIM-045 met targets only via test-player shortcuts
  for lines ranked 3rd-5th (HUD shows 2) -> GUIDE-307 (spec) ranks them where a player sees them and removes the shortcuts.
  Full season set still 0/6 -> SIM-047 (spec), C-437 after it. FOLK-060 sect-mate favors and SECT-055 autumn outing aim at
  the day ~220-358 dead stretch.
- World-ui: WU-655 renders the unrendered WU-651/652/653 and GFX-272 part 3 work; GFX-274 a guide marker on the place the
  top Next step names; WU-657 faces in the friends' news; QA-249 moved to world-ui.
- QA still silent (nothing since QA-251, 2026-11-27 01:35, no claim branch): owner notified again.
- Next planner: read GUIDE-307's rank tables and SIM-047's blocker table; if GUIDE-307 fails without shortcuts, the next step
  may be a HUD setting change (hud_hints 3) which is a small default, not an owner call.

## Planner 2026-11-28 00:10
- 11 landed; review through a63b04f fixed SIM-043's line match, filed WU-651 (claimed). C-430 claimed.
- SIM-041: Friend day 117, practice level day 234; trip home 2/6 (after day 350); congratulation, full season set and
  shared meditation never; 80-97 day dead stretch at days ~220-358. New systems run: SIM-044 (season window vs road home),
  FOLK-059 (congratulate by letter, planner default in DESIGN.md), SIM-045, GUIDE-305, GUIDE-306, SIM-046 re-measures.
- Planner shot `--member=azure_cloud_sect --lecture-day --friend-joined`: lecture rows still under the key bar, the mate's
  label on the mat -> GFX-272. The shot run still exits 134 ("Aborted") after character_sheet.png (QA-240).
- QA has landed nothing since QA-251 (2026-11-27 01:35) and leaves no claim branch: the owner was notified; the QA
  routine may not be running.
- Next planner: check SIM-044's numbers; if the trip home still misses, WU-652's "Travel home" button is the player-side pull.

## Planner 2026-11-27 18:10
- 11 landed; review through 51f00a5 filed nothing. GUIDE-302 is claimed. QA has landed nothing since QA-251 (01:35, four
  QA runs): QA-252 trimmed and first; QA-240 (shot run exits 134) moved to world-ui.
- Planner shots: `--member=azure_cloud_sect --lecture-day --friend-joined` renders fine now (the hang is gone), but the mat and
  seated rows are under the key bar at the map's bottom edge -> WU-648 (spec). Qingshi winter reads well; a few labels sit
  on bare trees/markers -> GFX-271. Default runs still print "Aborted" after character_sheet.png.
- Systems: GUIDE-303 (docs/specs/GUIDE-303.md) ranks the home line up and has the sim follow GUIDE-301's qi goal; SIM-042
  finds why practice never levels in 12 months (maybe a game bug); SIM-043 hunt branch; GUIDE-304 home lines on teleports;
  SIM-041 measures after them.
- Owner items unchanged: GFX-002 pack (still no assets/), F-005d/C-009/SECT-046 pacing, END-001.
- Next planner: read GUIDE-303's before/after firsts; if the trip home still misses, consider a stronger pull (a letter
  card that offers "Go home now") as a world-ui task. Check whether QA landed.

## Planner 2026-11-26 18:10
- 12 landed (C-419 was missed last run); reviewed through 3c12d40, no fix tasks. Planner shots (default first-hour run): HUD,
  journal Today and the sect welcome card read well; greeting bubbles and place labels overlap (folded into WU-631, now spec'd
  and first for world-ui). The run still prints "Aborted" after character_sheet.png (QA-240).
- Big finding: FOLK-051's sim queued 0 own news in 6/6 seeds (Xiao Ling begins Qi Refining before favor 40), so the friend-news
  chain never reaches players -> FOLK-053 (docs/specs/FOLK-053.md). Systems queue rebuilt around friends: GUIDE-294 hints + sim,
  SIM-037 first-season firsts and dead stretches (runs in parallel with FOLK-053), FOLK-054 aid at the gate, FOLK-055 friend
  joins your sect, GUIDE-295 fills the longest dead stretch.
- docs/balance_baseline.txt is ~1700 lines stale (SECT-053 Follow-up) -> QA-250 first for qa.
- Owner items unchanged: GFX-002 pack (still no assets/), F-005d/C-009/SECT-046 pacing, END-001.
- Next planner: read SIM-037-result.md if landed and aim GUIDE-295 / new tasks at its longest dead stretch; check FOLK-053's
  per-seed news table.

## Planner 2026-11-26 12:10
- 11 landed; reviewed through 3f32add (no new fix tasks). Planner shots: realm_card_staged, breakthrough_failed and own_news_card
  read well; bs_stage_success has the stage left of centre and a ~705 px tall window -> WU-632 (spec). Congratulate reply is one
  fixed sentence for everyone -> C-425 (spec). The --breakthrough-shots run printed "Aborted" after its PNGs (QA-240 family).
- SIM-035: rank 2 never reached in two years -> SECT-050 blocked; the "(SECT-046) First promotion timing" question now covers rank 2.
- Systems turns to friends who cultivate: FOLK-051 (loose ends + 730-day measure), FOLK-052 (meditate beside a friend,
  docs/specs/FOLK-052.md), SIM-036 depends on FOLK-051's numbers; SECT-052 (docs/specs/SECT-052.md) splits the contest records.
- Next planner: read FOLK-051's per-seed friend realms; if SIM-036 needs a per-NPC drive field that is a small default, not an
  owner call. Open WU-632's 720p shots.

## Planner 2026-11-26 06:10
- 10 landed (sect ladder complete through the inner contest); SIM-034 closed with no change. Planner shots: hud_arrival,
  inventory, journal, character sheet, champion card and trial cards fine; the breakthrough window is text only -> GFX-258
  (docs/specs/GFX-258.md), GFX-260 after it. The default shot run's combat_report.png shows the join card on top (shot bug, QA-240);
  the lost-trial shot hard-codes 35 in 100 (QA-245).
- Systems pivots from the sect to friends who cultivate (FOLK-050, docs/specs/FOLK-050.md; C-424 and WU-629 follow).
  SECT-046's missed promotion target is now the owner's question "(SECT-046) First promotion timing"; nothing blocked on it.
- Systems still runs thin on decision-free work: F-005d, C-009 and END-001 have been open since 2026-10-07.
- Next planner: read FOLK-050's measured milestones (if Xiao Ling never reaches Qi Refining in 2 years, decide whether her
  diligence is a small default or an owner call); open GFX-258's bs_stage_*.png.

## Planner 2026-11-24 12:10
- 12 landed; the contest and rank-1 ladder are in. Planner shots: sect_contest(+_result) text-only card -> GFX-254 (spec, absorbs
  WU-620); member_azure_cloud_sect `--contest-month`: stage off screen at the bottom -> GFX-255 (spec); journal_sect ignores
  `--sect-rank` -> WU-618 notes. Shot runs with `--member`/`--sect-contest` still exit 134 after writing PNGs (QA-240).
- First promotion is trial-limited now (SECT-041): SECT-046 (docs/specs/SECT-046.md) adds trial lessons, a FOUND-003-style
  mechanic, small enough not to need the owner; if its balance run still misses 6/9 by day 180, raise it as part of F-005d.
- SIM-031: a rogue never learns a style or hears a lecture in 180 days -> SIM-033 (find sim vs game cause).
- Next planner: read SECT-046's before/after promotion days and SIM-033's named causes; file WU-624/GFX-256 follow-ons.

## Planner 2026-11-23 12:10
- 11 landed (the sect is now surfaced end to end); PERF-030 dropped. Planner shots: journal_sect OK; sect_lecture works but its
  figures are 1x dots (GFX-248); sect_promote shows "Promoted: Outer Disciple" only because the flag skips the trial (QA-245).
- Big finding (SIM-028): nobody reaches sect rank 1 in year 1 -> SECT-036 (docs/specs/SECT-036.md) is the top systems task;
  WU-609 (docs/specs/WU-609.md) stages the rank trial with odds.
- New sect follow-ons: SECT-037 loose ends, SIM-029 ladder measured, SECT-038 yearly outer-sect contest (+ WU-611), FOLK-047 +
  C-419 more news kinds, GFX-249 news bubble, WU-610 Sect page progress.
- Next planner: read SECT-036's before/after table and balance diff; if the first promotion still misses day 180, decide
  whether it is a pacing question for the owner (F-005d) before more sect features.

## Planner 2026-11-23 06:10
- 11 landed; the sect has join/report/promotion cards and Azure drills. Planner shots (sect_promote, sect_report blood lotus,
  Qingshi/Azure/marsh arrivals) -> SECT-034, WU-606, GFX-243, GFX-244 spec'd (docs/specs/), SECT-035 spec'd after SECT-034.
- Shot runs with `--region=` or `--sect-report=` still exit 134 after the last PNG (QA-240); PNGs are written anyway.
- Systems has 6 rows (GUIDE-289 claimed); SIM-028's Follow-ups (sect pacing) should become the next balance tasks.
- Next planner: open WU-605's Sect page shot and SECT-034's sect_promote shot; check SECT-035's quiet_stretches numbers.

## Planner 2026-11-22 06:10
- 10 landed; FOLK-042 made Sworn friend reachable (7-10/10 seeds). Planner shots: the oath (GFX-235) shows flat block figures away
  from the player with labels through them -> GFX-236 (docs/specs/GFX-236.md); the Close friend card repeats the birthday and asks for
  a liked gift while likes are unknown -> WU-596. RV-FOLK041 moved to systems with the rng-free fix spelled out.
- Real games always start in Qingshi (`data.start_region`); the sim's "six starts" are other regions. Rank Qingshi work first.
- Systems is thin on decision-free work (RV-FOLK041, FOLK-044, SIM-025, GUIDE-286 after C-414, plus claimed PERF-030/032). Bigger
  systems work waits on the owner's open questions (C-009 first fights, F-005d pacing, END-001 ending).
- Next planner: read SIM-025's `Follow-ups:` (lines the game gives no action for) and file game tasks from them; open GFX-236's shots.

## Planner 2026-11-22 00:10
- Planner shots: WU-591 (names above heads) and WU-592 (People cards fit) both look right. `--tier-up=hunter_ma` still shows a
  "Milestone: First Catch" banner instead of the tier-up (GFX-233); Elder Mo's talk marker crosses his name (WU-595).
- The ridge start tells a Mortal to see Elder Mo behind a road closed until Core Formation (GUIDE-285). If GUIDE-285 finds no ridge
  NPC who can start a Mortal cultivating, the next planner files a content task for one.
- Next planner: when FOLK-042 lands, read its named cause; GFX-235, WU-594 and FOLK-043 wait on it. If it used the
  `birthday_min_gain` default, note it in DESIGN.md "Current systems".

## Planner 2026-11-21 06:10
- Planner shots `--tea=hunter_ma` (card, pair and table render; the [E] prompt floats over them) and `--tier-up=elder_mo --tea=elder_mo`
  in one run (no tea card shows when combined; hearts tiny). Filed WU-586 (Next steps clip mid-phrase), FOLK-038 ("to propose" with
  any villager), GFX-227, GFX-228, WU-587. The shot run still exits 134 (QA-240, claimed).
- A stray branch `claude/GUIDE-279-fight-before-friend` (06:06) re-claims a task already on main; ignore it, it expires.
- Next planner: when GUIDE-281 lands, read its cause; if it is data (no affordable manual), the ridge/azure shop change needs a content follow-up.

## Planner 2026-11-21 00:10
- Planner shot `--lend=hunter_ma`: the Helping card and the lend line read well; Hunter Ma's axe prop is invisible (GFX-224).
  The default shot run still exits 134 after the last PNG (QA-240), harmless for the PNGs.
- PERF-018 and PERF-025 keep expiring without landing; both now say a green partial with numbers is welcome.
- Next planner: when FOLK-037 lands, read its close_friend milestone; C-406 and GFX-226 depend on it.

## Planner 2026-11-20 12:10
- PERF-026 landed without its before/after numbers (`--profile-startup`, region_load_times) because the headless run prints nothing;
  they need a machine with a display. No task: the owner or a later local session can paste them.
- Planner shots this run: all six start regions read well except Myriad Peaks Ridge (GFX-220) and the ridge's Next-steps card (WU-580).
  The default screenshot run prints `Aborted` after its last shot (QA-238).

## First five minutes (WU-566)
Shots at 1280x800 (title, creation, arrival card, hud_arrival, Elder Mo dialogue, explore menu, Wild Boar report, journal day 3). Observed:
- Title: clear. Continue/Load greyed on a fresh install (good); the lower buttons sit over the pine silhouettes, readable.
- Creation: clear, one screen, Reroll Fate focused first; "Begin" is the second tab stop, so a new player must tab past Reroll.
- Arrival: three HUD panels plus the log plus a ~12-label village is dense. The "Meditation Rock" label covers Elder Mo's sprite
  and his own "Elder Mo" label floats ~60 px above the figure (the shots show two Mo figures at different frames of his walk).
  The goal line "Talk to Elder Mo" is correct but he is not marked on screen.
- Elder Mo dialogue: first option teaches cultivation, good; seven options is a lot for a first talk.
- Explore menu: an empty row sits between the title and "Explore"; the odds paragraph ("Rarely quiet 3%. Fights 16%...") is jargon for a newcomer.
- Fight report: readable; "Defeated" tag sits close to the boar. Journal day 3: dense; "Mugwort" appears in both Almanac and Here today.
No fixes landed (nothing under 60 lines that was clearly safe); see Follow-ups on the commit.

## Ground disk cache (PERF-013)
`GroundCache` (src/world/ground_cache.gd) bakes ground textures of 40000+ px to `user://cache/ground/<key>.png` (key = sha256 of `GroundCache.VERSION` plus the same argument text as GroundTiles' memory key; newest 120 files kept). **Bump `GroundCache.VERSION` whenever a ground pass changes its output**, or players keep stale ground. Corrupt or mismatched files fall back to a cold build. `region_load_times.gd --no-disk-cache` forces cold builds. Ground only, ms (cold no disk / first visit writes / second visit reads): qingshi Summer 114/146/3, Winter 180/248/5; marsh Summer 104/132/3, Winter 174/242/5; fallen_star Summer 181/208/3, Winter 388/421/4. The first visit pays +30-70 ms for the PNG write (above the 15 ms target; see Follow-ups on the commit).

## State on 2026-11-19 (planner, 18:10 UTC)
- 10 landed (GFX-211, GFX-212, GFX-213, WU-572, GUIDE-271, SIM-014 partial, C-396, C-397, PERF-020 partial, GUIDE-272 partial);
  the 17:24 review fixed the great-beast goal cache inline, no fix tasks. Live claims: PERF-017, WU-565, QA-236.
- Planner shots: Azure Peak arrival and `--meditate` there look right (seated figure, motes, overlay below the player).
- New specs: WU-573 (docs/specs/WU-573.md, procedural ambience), GFX-215, GFX-214, SIM-016, PERF-021; new todo WU-574,
  GUIDE-273, SIM-017, C-399. QA-225 now also covers C-396/C-397 (balance check skipped).
- Next planner: when WU-573 lands, check `tests/sim/dump_audio.gd` exists so the owner can listen; read SIM-016's idle lines
  for GUIDE-273.

## State on 2026-11-19 (planner, 12:10 UTC)
- 12 landed (WU-570, SIM-012, GUIDE-268, C-395, GUIDE-269, SIM-013, GFX-208, GFX-210, GFX-209, GUIDE-270, WU-571, PERF-019);
  the 11:02 review removed one dead branch, no fix tasks. Live claims: C-396, PERF-017, PERF-018.
- Planner shots: Elder Mo's label is on him, the fallen boar lies on its shadow, Azure Peak's ledge reads in Spring. The hint
  layer is mature, so new world-ui work is game feel: GFX-212 footsteps, GFX-213 meditation motes (both spec'd inline).
- New specs (inline): GFX-211, GFX-212, GFX-213, GUIDE-271, SIM-014, PERF-020, C-397, C-398.
- Next planner: open GFX-212/213's shots when they land; read SIM-014's idle weeks and unactable lines (feeds GUIDE-272).

## State on 2026-11-19 (planner, 06:10 UTC)
- 13 landed (GFX-204, PERF-016, GUIDE-264, GFX-206, QA-237, GUIDE-267, GFX-205, WU-569, C-394, GUIDE-266, GUIDE-265, QA-238,
  GFX-207); the 03:40 review fixed fight_target inline, no fix tasks. Live claims: WU-570, PERF-017, SIM-012.
- Planner shots: Elder Mo's label still away from him (a second white-haired figure stands where his label is) -> GFX-208;
  the beaten boar floats over its shadow -> GFX-209; Azure Peak arrival still flat -> GFX-210; Fallen Star fight line wraps -> WU-571.
- New specs (inline): GFX-208, GFX-209, GFX-210, GUIDE-268, GUIDE-269, C-396.
- Next planner: open GFX-208's hud_arrival/journal shots when it lands; read SIM-012/SIM-013's unactable lines for new GUIDE tasks.

## State on 2026-11-18 (planner, 18:10 UTC)
- 14 landed (QA-234, C-389, GFX-198, GUIDE-260, PERF-013, PERF-014, GFX-199, WU-565 partial, C-390, PERF-015, C-391, SIM-010,
  GFX-200, WU-566); the 17:03 review fixed three things inline, no fix tasks. Live claim: GFX-201.
- Planner shots (Autumn arrival views of Azure Peak, Misty Forest, Bone Marsh, Ridge): labels collide -> GFX-202; soft yellow
  smudges on mountain ground -> GFX-203; Azure Peak looks flat -> GFX-205; no easy fight outside Qingshi/Misty/Fallen Star -> C-392.
- New specs: WU-567, SIM-011, C-392 (docs/specs). Inline specs: GFX-202, GFX-203, GUIDE-261, GUIDE-262.
- Next planner: view WU-567/GFX-202/GFX-203 shots when they land; read SIM-011's new unactable lines for QA-237.

## State on 2026-11-18 (planner, 06:10 UTC)
- 10 landed (GFX-191, QA-216, GUIDE-256, GUIDE-255, GFX-192, GFX-193, GUIDE-257, C-388, WU-562 partial, PERF-009); review
  fixed two lines inline, no fix tasks. Live claims: QA-217, WU-564; C-387 lapsed (todo spec).
- Planner shots: ridge stripes are `GroundTiles._blend_blob`'s sine rim -> GFX-195 (spec file); wolf drawn on the boar body
  -> GFX-196 (spec file); map chips/dots -> GFX-197; defeat-card double label -> GUIDE-258; village weeds on every path ->
  C-389. PERF-010 (winter ground), GUIDE-259, PERF-011, WU-565, QA-235 from Follow-ups.
- Next planner: view GFX-195/196 shots when they land; check QA-235's 6x4 table for new GFX tasks.

## State on 2026-11-17 (planner, 06:10 UTC)
- 9 landed (WU-556, QA-164, QA-169, GFX-180, WU-558, C-383, SEASON-026, QA-124, GFX-179); review fixed a C-383 line, no fix
  tasks. Live claims: QA-228, QA-229, WU-557, WU-559. C-380/C-381 claims lapsed (both still todo spec).
- Planner shots (Qingshi autumn first hour): flat grass + stain-like yards -> GFX-181 (spec file); woods encounter shows the
  village's fence/lantern props -> GFX-182 (inline spec, real bug in DuelStage.backdrop_layers); GFX-183 trees, GFX-184 rain.
- Systems stocked: GUIDE-251 (spec, QA-164 Follow-up), PERF-008 (spec, region load timing), QA-230; QA-177/QA-194 moved in.
- Next planner: view GFX-180/181/182 shots when they land; when QA-229 lands, turn its Follow-up into an owner question if
  sect missions don't pay (DESIGN.md QA-158 note); if PERF-008 finds a slow region, schedule the follow-up near the top.

## State on 2026-11-17 (planner, 00:10 UTC)
- 7 landed (GFX-176, QA-171, WU-555, GFX-178, SEASON-025, QA-227, GFX-177); no reviewer fix tasks. Live claims: C-380,
  WU-556, QA-164. Planner shots (Qingshi summer first hour): bead-row map border -> GFX-180 (spec), no face on event
  dialogues + hud_after_sect covered by the rival dialogue -> WU-558, three confusing lines -> WU-559.
- Sect vs rogue: QA-171 says missions eat the sect's ~264-day gap; QA-229 (spec) probes the qi bonus and what missions buy;
  DESIGN.md QA-158 note updated with a proposed default. QA-228 makes the steward-chore sim walk home; SEASON-026/C-385
  follow SEASON-025.
- Next planner: when QA-229 lands, turn its Follow-up into an owner question if missions don't pay; view GFX-180 shots.

## State on 2026-11-16 (planner, 00:10 UTC)
- 13 tasks landed (WU-544, TEACH-005, GUIDE-246, GFX-167, C-372, C-373, SEASON-023, GUIDE-247, WU-545, GFX-168, GFX-170,
  LOG-009, C-374). Review covered up to 357b32f (stray .uid removed; no fix tasks). Live claims: ART-012 (a commit sits on
  its branch, not yet on main), GFX-169.
- Planner shots (1280x800, Qingshi spring first hour, autumn marsh/Azure/ridge/market, screenshot_screens mid-game): crater
  black hole -> GFX-171; straight stone roads -> GFX-172; boxed terrace sites -> GFX-173; boar end pose + floating tag ->
  WU-547; first-visit banner/errand menus unseen -> WU-546. Binary first fights -> C-377 (planner default in DESIGN.md) and
  FIGHT-002. GUIDE-248, C-375, C-376, QA-223 added. QA-220/222/215 moved to systems (sim code; qa queue is 15 deep).
- Next planner: view GFX-169/171/172 shots when they land; check C-377's rows in the first-fights section.
## State on 2026-11-15 (planner, 18:10 UTC)
- 11 tasks landed (C-368, GFX-164, QA-219, GUIDE-244, WU-543, GFX-165, GUIDE-245, C-371, LOG-008, QA-212, GFX-166). Review
  covered up to 08a9a38 (map.speckle doc fix inline; note on GUIDE-245's region word -> GUIDE-246). Live claims: TEACH-005,
  WU-544, QA-216. QA is landing again (QA-219, and QA-212 via systems).
- Planner shots (1280x720): GUIDE-244 chip fixed in play; marsh, Qingshi autumn fine. Found: far-teacher hint cut on the card ->
  GUIDE-246; garbled season-task lines + "ice-fishing at the pond" -> SEASON-023; far hints without days -> GUIDE-247; ridge
  terraces/drifts/road -> GFX-167; winter crater lens under the avenue -> GFX-168; label overlaps -> WU-545; Azure road ->
  GFX-170; autumn fights on summer grass -> GFX-169. ART-012 ready; LOG-009, QA-222, C-374 added.
- Next planner: view GUIDE-246, GFX-167, GFX-168 shots when they land.
## State on 2026-11-15 (planner, 12:10 UTC)
- 9 tasks landed (GFX-159, WU-542, TEACH-004, C-370, GUIDE-243, GFX-163, GFX-161, GFX-162, C-367). Review covered up to c9eb41a
  (C-370 errand menu fix inline; notes -> TEACH-005). QA-209 landed during this run (marked done). Live claim: C-368. Stale: QA-212 v2 wip
  and LOG-008 partial (both written into their rows as restart points). (Earlier HANDOFF entries are stamped 18:10/06:10 but
  were written at 06:10/00:10 UTC; the clock is right from this one.)
- Planner shots: winter fight/encounter backdrops, tree shadows, marsh and misty forest good. Found: Today chip still cut
  ("Blank", "Morning Dew") -> GUIDE-244; bare no-style hint outside Qingshi -> GUIDE-245; ridge static ground, flat road, grey
  rect -> GFX-164 (spec file), ridge terraces/ledges/pebbles -> GFX-166; glassy winter crater + unit_hash -> GFX-165;
  `--friend=ye_zhuoran --region=myriad_peaks_ridge` renders no card -> WU-543; WU-544 names a region's teachers on arrival.
- **QA worker**: nothing landed since QA-218 (11-14); the 11:56 QA run claimed world-ui's QA-209 instead of QA-219. QA-219 is
  now two `--section` runs. If QA still lands nothing next time, tell the owner the QA routine may be failing.
- Next planner: check GUIDE-244 really fixes the chip in a shot; view GFX-164/165/166 shots when they land.
## Shot pass (QA-209)

`screenshot_screens.gd --fight-region=a,b` now writes combat_report_<id>.png and encounter_<id>.png staged in each region (the report uses a 6-round trace so the duel stage and bars show). Opened at 1280x720 and 1280x800 for withered_bone_marsh, myriad_peaks_ridge, misty_forest, fallen_star_market:
- Fight backdrops are distinct and read well: marsh = fence-post reeds and a mound with puddle, peaks = grey pines on hazed crags, forest = tiered pines over a hazed ridge, market = roof wall with striped barriers. No clipping at either size.
- The encounter strip is the same woods strip in every region (the card picks it from the encounter's tags, not the region): the peaks card shows pines, which is right for that encounter.
- Season card (winter, 1280x720): fits, no clipping. The world behind it is still Qingshi in summer (known: the card shot does not advance the world).
- Jetty stage 3 (1280x720, Qingshi): the jetty is a few planks at the pond rim and its label crowds the Hooded Stranger label; readable but small. Not fixed.
- Not re-rendered this run (left for a later QA pass): map.png, Qingshi arrival, shop.png, GFX-111/112 winter edges, marsh encounter strip.

## State on 2026-11-15 (planner, 18:10 UTC)
- 10 tasks landed (GFX-156, WU-541, SPAR-002, TEACH-003, GFX-157, C-369, GFX-160, TEACH-002, GUIDE-242, GFX-158). Review
  covered up to bcccaaf (fixes inline, notes -> TEACH-004). Live claims: GFX-159, C-368.
- Planner shots (1280x720; four regions, winter market, `--friend=xiao_ling`, autumn Qingshi/Azure/marsh): marsh road,
  terraces, winter market streets, ready-lesson card good. Found: summer grass in winter fights + uniform pines -> GFX-161
  (spec file); grey shadow bubbles under pines/bamboo -> GFX-163; crater ring over the winter avenue + even pilings -> GFX-162;
  Today chip "Blank" -> GUIDE-243; teacher state invisible -> WU-542.
- **QA has not landed since QA-218 (11-14)**, likely because QA-219 was too big for one run: trimmed it (balance refresh only,
  with a partial fallback), split the sim policy into QA-220, moved QA-212 to systems and QA-209 to world-ui. LOG-008 no
  longer waits on QA-219. Systems queue: TEACH-004, GUIDE-243, QA-212, LOG-008, ART-012 (after QA-212).
- Next planner: check QA-219 landed; view GFX-159/161/163 shots when they land; if QA still stalls, move more QA work.

## State on 2026-11-15 (planner, 06:10 UTC)
- 12 tasks landed (C-354, GFX-138, TEACH-001, GFX-149, WU-538, NPCFOE-001, SKIP-002, GFX-150, C-365, WU-537, GFX-151,
  GUIDE-241). Review covered up to e7caf39 (no fixes; notes folded into QA-219 and SKIP-003). No live claims.
- Planner shots (1280x720; `--region=azure_peak,myriad_peaks_ridge,withered_bone_marsh,fallen_star_market`, `--friend=hunter_ma`):
  scree trails and the Azure stair read right. Spring ridge drifts = white bars, crate rocks, invisible stones -> GFX-153 (spec
  file); near-white court + boat terraces -> GFX-154; marsh main road plank floor -> GFX-152; labels on labels -> WU-540;
  market flagstone grid -> GFX-155; named villagers show no favor -> WU-539.
- New: SPAR-001 (teacher bouts for mortals, planner default), SKIP-003, C-368 (reachable likes), C-367 (a teacher per region,
  planner default). **Systems queue is thin** (SPAR-001, SKIP-003 ready; LOG-008 waits on QA-219, ART-012 on QA-212): next
  planner should add systems work from QA-219's Follow-ups.
- Next planner: view GFX-152/153 shots when they land; write LOG-008's exact cuts from QA-219.

## State on 2026-11-15 (planner, 00:10 UTC)
- 12 tasks landed (WU-536, GFX-145, C-360, GUIDE-239, GFX-146, SKIP-001, GFX-147, QA-218, GFX-148, LOG-007, GUIDE-240, C-364).
  Review covered up to 80122b2 (SKIP-001 wake-on-ending and GUIDE-239 pronoun fixed inline; nothing filed). Live claims:
  TEACH-001, GFX-138, C-354.
- Planner shots (1280x720; default first hour; `--region=myriad_peaks_ridge,withered_bone_marsh,azure_peak,misty_forest`):
  Qingshi, the day-1 Hunter Ma hint, the short combat report and Misty Forest good. GFX-145/146/147 landed but still read
  boxy in a still frame: scree roads = full-width flagstone grid -> GFX-149 (spec file); ledges/wisps/terraces/ridge ground ->
  GFX-150; Azure court sheet + ladder stair -> GFX-151; marsh vertical boardwalk + winter marsh -> GFX-152.
- New: QA-219 (balance check for the six unmeasured changes + a sim that chats with the teacher) at the top of QA; LOG-008
  waits on it. NPCFOE-001 and C-366 are planner defaults (DESIGN.md). C-365 great beasts, WU-538 wake setting, GUIDE-241.
- Next planner: view GFX-149/150 shots when they land; write LOG-008's exact cuts from QA-219's Follow-ups.

## State on 2026-11-14 (planner, 18:10 UTC)
- 12 tasks landed (GFX-141, C-361, SHOP-005, QA-213, LOG-005, GFX-143, GFX-142, C-363, SPOT-002, GFX-144, LOG-006, GUIDE-238).
  Review covered up to 8e0d43c (C-363 timed-flag crash, SPOT-002 day-turn stands, C-361 wording fixed inline; nothing filed).
  Live claim: WU-536.
- Planner shots (1280x720; default first hour; `--region=qingshi_village,withered_bone_marsh,myriad_peaks_ridge`;
  `--season=Winter --region=azure_peak`): Qingshi good. Found: day-1 fighting hint still names the manual, not Hunter Ma
  (favor 0 vs 15 > slack 10) -> GUIDE-239; ridge = car park -> GFX-145 (spec file); marsh boardwalk = plank wall with black
  stripes -> GFX-146; boxy terraces and white Azure court -> GFX-147; GFX-141/142 Follow-ups -> GFX-148.
- New systems: SKIP-001 (spec file: meditation wakes for festivals/hunted beasts/crops), SKIP-002, LOG-007 (artifact energy
  line + reviewer's fold-by-row note), TEACH-001 -> WU-537, GUIDE-240 (a fair fight after 3 easy wins). Content: C-364 (Core
  >95% still 56%). QA-212 moved up (ART-012 waits on it).
- Next planner: view GFX-145/146/147 shots when they land; read QA-218 (style day, log lines) and adjust GUIDE-239/LOG-007.

## State on 2026-11-14 (planner, 00:10 UTC)
- 9 tasks landed (GFX-135, C-362, SPOT-001, GFX-140, GFX-136, LOG-004, GFX-137, SHOP-004, GFX-139; its Follow-up -> GFX-144). Review covered up to cede3c0
  (SPOT-001 look-line fix inline, nothing filed). Live claims: C-361, GUIDE-238.
- Planner shots (1280x720; default first hour, `--season=Winter --region=qingshi_village,withered_bone_marsh,misty_forest`):
  fields, marsh pools and villager spacing good. Found: winter roads = one row of centre dashes (GFX-124 rule) -> GFX-141 (spec
  file, also ragged verges and the marsh boardwalk); jetty ponds still ellipses, frozen ones with a dotted ring, PixelPlace
  plates, rectangular Reed Hall platform -> GFX-142 (spec file); spare field looks like a crate -> GFX-143; 10-line log for a
  99% boar fight -> LOG-006 then WU-536; Hunter Ma on the arrival crossroads -> SPOT-002.
- Follow-ups -> SHOP-005, LOG-005, C-363; QA-218 runs the balance check C-362 and LOG-004 skipped (style day, log lines/month).
- **Systems has 4 ready (SHOP-005, LOG-005, LOG-006, SPOT-002)**; ART-012 waits on QA-212. The big levers still wait on the
  owner (F-005d pacing, C-009 first fights, GFX-002 art pack).
- Next planner: view GFX-139/141/142 shots when they land; refill systems from QA-217/QA-218 results.

## State on 2026-11-13 (planner, 18:10 UTC)
- 10 tasks landed (GFX-132, WU-533, SEASON-022, LOG-003, GFX-133, WU-534, SHOP-002, C-343, SHOP-003, GFX-134). Review covered
  up to 3cc0507 (fixes inline, nothing filed). Live claim: QA-199.
- Planner shots (1280x720; default first hour, `--season=Winter --region=misty_forest,withered_bone_marsh`): shop tags fixed,
  Qingshi ground natural. Found: ellipse ponds and a straight stream -> GFX-135 (spec file); marsh reads as a field -> GFX-136;
  villagers clump at the marsh entrance -> SPOT-001; flat grid fields -> GFX-140; ellipse "plates" under places -> GFX-137;
  even tree sprinkle, no winter mist -> GFX-139; GFX-132/133/134 Follow-ups -> GFX-138.
- No first fighting style in 12 months in the first-hour sim -> C-362 (planner default: Hunter Ma teaches Iron Fist at favor 15)
  then GUIDE-238. LOG-004 (spec file) for the 9.5 lines/month target, SHOP-004 for SHOP-002/003 Follow-ups, QA-216 for the
  settings leak, QA-217 for the unexplained sect-mission income drop, C-361 for thin Core wilds.
- **Systems is thin: 3 ready (SPOT-001, LOG-004, SHOP-004)**; GUIDE-238 waits on C-362, ART-012 on QA-212.
- Next planner: view GFX-135/136 and SPOT-001 shots when they land; refill systems from QA-215/QA-217 results.

## State on 2026-11-13 (planner, 06:10 UTC)
- 11 tasks landed (WU-527, GFX-127, WU-529, GFX-128, WU-530, SEASON-019, SEASON-020, ART-014, C-356, C-352, QA-214). Review
  covered up to ef49021 (fixes inline, nothing filed). Live claims: GFX-129, QA-211 (a `wip` commit on its branch, not landed).
- Planner shots (1280x720; default first hour, marsh/Azure Peak/ridge/market arrivals, `screenshot_screens.gd`): map, artifact and
  log screens fine. Found: railway-track N-S road, bare crossroads, even tree sprinkle -> GFX-131 (spec file); flat single-colour
  ground everywhere -> GFX-130 (spec file); HUD log starts mid-message -> WU-531; shop opens on snacks and a keepsake -> WU-532,
  C-358 (also the "Steady hands. Steady hands" almanac echo); GFX-127 Follow-ups -> GFX-132.
- Play: year 1's boar hunt points to Misty Forest while a boar is fought in Qingshi's outskirts, and explore wins never count
  -> SEASON-021. QA-215 teaches the curious sim the season tasks (QA-214 found it never tries them).
- **Systems is thin: 1 ready (SEASON-021)**; SHOP-001 waits on WU-532, ART-012 on QA-212, LOG-002 on QA-211. The big levers
  still wait on the owner (F-005d pacing, C-009 first fights, GFX-002 art pack).
- Next planner: view GFX-129/130/131 shots when they land; refill systems from QA-215's open-task list and QA-211's templates.

## State on 2026-11-12 (planner, 00:10 UTC)
- 7 tasks landed (GUIDE-236, WU-507, WU-513, WU-514, C-349, FISH-010, C-350). No review since 7818199 (the reviewer's
  next run covers 11c2e23..). Live claims: C-350 (landed; claim awaits cleanup), CAL-011, WU-515.
- Planner shots (1280x720; first hour, six `--region=` arrivals, `--journal`): arrival banner and fishing log fixed.
  Found: "Tomorrow is fish rise to the bait." + the market said three times in Today -> TODAY-004 (also omen text arrays,
  then C-351); "Witherec Bone Marsh" still clipped -> WU-516; marsh sect hall on a dark slab -> GFX-121; Today tab a long
  scrolling list -> WU-517; Mugwort first on every path, even the ridge -> FORAGE-006 + C-352; market wages tiny -> C-353.
  QA-208 (3) now also covers C-350's skipped balance check.
- **Systems has 5 ready (CAL-011 claimed, TODAY-004, FOLK-032, CAL-012, FORAGE-006).** The big levers still wait on the
  owner (F-005d pacing: QR1 day 14 -> QR3 day 218 in the curious sim; C-009 first fights; GFX-002 art pack).
- Next planner: view WU-515, GFX-119/120/121 and WU-516 shots when they land; refill systems from what TODAY-004 and
  FORAGE-006 surface.

## State on 2026-11-10 (planner, 12:10 UTC)
- 9 tasks landed (GFX-113, GFX-114, GUIDE-233, C-347, SEASON-016, WU-508 parts 1-2, GUIDE-234, WU-509, C-346). Review
  eeed8bc..ce5bcc1 fixed wintry places on a season change inline; its notes -> GUIDE-235. Live claims: C-348, GFX-115, WU-507.
- Planner shots (1280x720; Azure Peak, marsh, Myriad Peaks in Winter; market, Misty Forest in Summer; default first hour):
  streams stay blue in winter, jetties run onto land, Myriad Peaks flat -> GFX-116; names on names, stats panel at ~35%
  alpha in Misty Forest -> WU-511; signpost crowd -> FOLK-032 (core, not the label task); figures float, player hard to
  find -> GFX-117; no mist in Misty Forest, bare trees in summer -> GFX-118. Earning line "for Headman Zhou (Headman
  Zhou)" -> GUIDE-235. hud_after_sect.png's log shows an empty first fishing trip despite FISH-008 -> FISH-009 (not yet
  diagnosed: may be the harness).
- Systems was empty: new SECT-006 (sect-hall chores, spec file) and CAL-010 (daily almanac, spec file), both planner
  defaults in DESIGN.md; GUIDE-236, FOLK-032. Content: C-350 errands in Misty Forest/market; C-349/WU-513 wait on CAL-010.
- Next planner: view GFX-115/116/117 and WU-511 shots when they land; check CAL-010's balance drift; GFX-002 still waits on
  the owner.

## State on 2026-11-10 (planner, 06:10 UTC)
- 15 tasks landed (GUIDE-230, GFX-111, WU-505, WU-506, GFX-112, WU-502, FISH-008, CAL-009, GUIDE-228, FOLK-031, GUIDE-232,
  C-204, C-340, C-341, QA-208 part 4). Review 2430218..eeed8bc fixed a doubled family birthday inline; its notes -> GUIDE-233
  (beginner's luck after "got away"), WU-509 (empty Today card), C-347 (no wage in Qingshi). Live claim: GFX-113.
- Planner shots (first hour `--terraces=3`; Qingshi, marsh, Misty Forest `--season=Winter`; 1280x720): rock, roads and the
  encounter strip read well. Winter: grey shadow discs under snowy pines, green woods and herb patch, jetties beside frozen
  ponds -> GFX-114 (spec file). NPC labels over the player, [E] chip over place labels, marsh signpost crowd -> WU-508.
  Arrival card covers the village top -> WU-510. Flat water -> GFX-115.
- Curious sim (1 seed, 3 months): 31 stones at day 143, Mortal until day 44 -> C-347 repeatable errands (planner default in
  DESIGN.md) and GUIDE-233 one-time jobs on the Earning card (spec file). GUIDE-234: sect missions as a disciple's earning.
- **Systems is thin (3 ready: GUIDE-233, SEASON-016, GUIDE-234).** Nearly every first-hour idea exists already (forecast, fish
  log, chores, birthdays, projects). The big levers wait on the owner: pacing (F-005d), first fights (C-009), rogue speed
  (QA-158). Next planner: look for systems work in what the content and GFX tasks surface, not another village layer; view
  GFX-113/114 and WU-508 shots when they land; GFX-002 still waits on the owner.

## State on 2026-11-10 (planner, 00:10 UTC)
- 13 tasks landed (GFX-109, WU-500, C-334, C-335, GUIDE-227, FOLK-030, GFX-110, QA-042, WU-501, GUIDE-229, SEASON-015,
  WU-504, C-339). Review 99c86db..2430218 fixed two slips inline; its QA-042 note -> C-343. Live claims: C-204, C-340,
  CAL-009, WU-502. The 12:10 planner run on 11-09 never happened (no commit).
- Planner shots at 1280x720 (six regions `--edge`, default first hour, screens): **Earnings recommends atrocities** (the
  journal's top "Earning here" row is "Poison the village well", 120/day; sell_street_child and rob_traveller qualify too,
  and GUIDE-229's empty-purse hint reads the same rows) -> GUIDE-230 at the top of P0. Peak rims look like town walls and
  brown boards -> GFX-111; great-beast pointer over the stats panel, ridge labels overlap -> WU-505; encounter strip roofs
  -> WU-506; flat roads -> GFX-112; Azure Peak flat -> GFX-113; stats panel lines clip -> WU-507.
- screenshot_screens.gd's combat_report fixture never lowers the Stone Ape's hp (synthetic log, not a game bug).
- Next planner: view GFX-111/WU-505/WU-506 shots when they land; check C-343's histogram; GFX-002 still waits on the owner.

## State on 2026-11-09 (planner, 06:10 UTC)
- 12 tasks landed (C-310, SEASON-013, WU-496, QA-206, GUIDE-224, SEASON-014, FOLK-029, WU-497, C-313, C-331, WU-498,
  QA-203 part 1 -> remainder QA-207). Review c85ddec..023bcd2 fixed the kickoff task lines inline; its notes -> RV-019
  (jetty lantern everywhere, creation at 720) and C-338/QA-199. Live claims: GFX-105, WU-495.
- **screenshot_screens.gd `--first-hour`/`--title`/`--creation` are broken on main** since WU-496 (`hud` is null at
  ~4312). Local workaround (do not commit): `if hud != null: hud.call("_update_modal")`. RV-019 fixes it.
- Planner shots: creation screen good but hints clip at 720; Qingshi jetty posts at stage 0 stand on grass; inventory icons
  all blobs -> GFX-106 (spec file); fight backdrops flat -> GFX-107; world map flat -> GFX-108; top-of-map dark band ->
  WU-499.
- Sims: first_hour `--curious --trace` (1 seed, 6 months) and quiet_stretches look healthy (curious median stretch 2 days);
  log_noise shows far-off festival "Tomorrow" reminders -> CAL-008. CAL-007 was already taken by an old commit.
- Systems has 4 ready tasks (FISH-007, CAL-008, GUIDE-225, GUIDE-226). Next planner: more systems from first-hour
  friction, not new village layers; view GFX-105/106/107 and RV-019 shots when they land; GFX-002 still waits on the owner.

## State on 2026-11-09 (planner, 00:10 UTC)
- 13 tasks landed (COOK-003, WU-491..494, GUIDE-223, C-329, C-332, C-333, ENC-014, GFX-104, FOLK-028, SEASON-012).
  Review 49b988c..c85ddec backfilled trail flags inline; its notes -> GUIDE-224 and WU-496. Live claims: C-310, SEASON-013.
- Planner shots: woods, crafting, family portraits, encounter figures good. `screenshot_screens.gd` opens screens without
  `_update_modal` (name card over map.png is a harness artifact, WU-496 checks the real path too). Title and creation
  screens are plain vector/text -> GFX-105, WU-497 (spec files). The screens fixture's children have random surnames
  (fixture only; core `Children` uses the father's surname).
- Systems is thin (GUIDE-224, SEASON-014, FOLK-029 ready). Next planner: if systems runs dry, look for first-hour friction in
  a `first_hour.gd --trace` run rather than adding more village-project/birthday layers; the SEASON/FOLK/birthday defaults
  are still waiting on the owner in DESIGN.md.

## State on 2026-11-08 (planner, 12:10 UTC)
- 9 tasks landed (WU-484, GUIDE-220, GUIDE-221, CRIT-002, WU-485, GFX-100, FOLK-026, WU-486, WU-487). Review
  877015a..b872ed1 fixed two slips inline, nothing filed. Live claims: GFX-101, WILD-021, C-327, C-313 (5h old, expiring).
- **ID collision found:** the open COOK-002 row shared its id with a landed 2026-10 commit `[COOK-002] Meals that carry
  you...`, so workers' `git log | grep [COOK-002]` said done and nobody took it. Renamed COOK-003; C-330 split (festival part
  ready now, dish part -> C-331). Planner: check new ids against `git log --format=%s` before using them.
- Screenshots render fine under xvfb in the cloud; workers kept writing "not rendered (no GPU)". Added a Screenshots
  section to CLAUDE.md. Planner shots this run: five regions + the default first-hour set (see BACKLOG header).
- Next planner: view GFX-101/102/103 and WU-488 shots when they land; GFX-002 (art pack) still waits on the owner.

## State on 2026-11-08 (planner, 00:10 UTC)
- 10 tasks landed (GFX-094, C-323, FOLK-022, GUIDE-218, COOK-001, C-324, GFX-095, WU-480, WU-481, C-325). Review
  d56a580..d259ccc fixed old saves losing cooked dishes inline; its notes -> GUIDE-219. Live claim: C-326.
- Planner shots (`--region=` five regions, `--festival`, `--book`): forage sprites, explore looks and People cards good.
  Secret-realm entrances are flat donuts -> GFX-098 (spec file); a villager on the marsh signpost and a name on a roof ->
  WU-483; HUD panels flat -> GFX-099; birthdays/untaught dishes invisible in the world -> WU-482. GFX-096/097 still queued.
- New systems: GUIDE-219 (reviewer notes), WILD-020 great-beast chains -> C-327 middle steps, FOLK-025 festival lines ->
  C-328. QA-204 (balance baseline) moved to the top of QA: C-324 could not explain its drift.
- Systems has 3 ready tasks; more ideas once these land: a third village project (if the owner keeps SEASON-008's default),
  a player's own birthday (needs a decision: today it falls on New Year's day for every character).
- Next planner: view GFX-096/097/098 and WU-482/483 shots when they land; GFX-002 (art pack) still waits on the owner.

## State on 2026-11-07 (planner, 18:10 UTC, 2nd run)
- The entry below labelled 18:10 was really the 12:10 run (its commit is dated 12:16).
- 12 tasks landed (GFX-091, WU-478, C-321, WU-477, FOLK-021, ENC-012, QA-205, GUIDE-217, GFX-092, GFX-093, WU-479, C-322).
  Review ac23991..d56a580 fixed a lost friend/lesson card inline; notes -> C-324 (tiger text) and COOK-001 (shorten_injury).
- Screenshots work on main again (QA-205). `--region=` runs skip the festival/book flags: use separate runs.
- Planner shots (all six regions, `--festival --friend-scene --book`): forage herbs are an 8x8 green checkerboard at 4x ->
  GFX-094; ten identical grey-dome explore places -> GFX-095 (spec file); People cards overflow -> WU-480; overlapping
  labels in Fallen Star, the marsh, Misty Forest and the festival -> WU-481; static fields -> GFX-096; thin festival decor and
  a grey band under the map -> GFX-097. Friend card, mist and pickup floats looked fine.
- New systems: COOK-001 (spec file), FOLK-022 (named friends had no birthday at all), GUIDE-218. Systems has only 3 ready
  tasks; candidates for more once these land: a Qi Refining great-beast step between the first beast and its Foundation
  return (Misty Forest, Azure Peak, the marsh), a third village project if the owner keeps SEASON-008's default.
- Next planner: view GFX-094/GFX-095/WU-480 shots when they land; GFX-002 (art pack) still waits on the owner.

## State on 2026-11-07 (planner, 18:10 UTC)
- 13 tasks landed (RV-018, WU-475, FOLK-019, C-311, C-319, FOLK-020, GFX-087, GFX-090, GUIDE-216, SEASON-010, WU-476,
  CRIT-001, C-320). Review aa54fa8..ac23991 merged RV-018's duplicate well into the Founder's Old Well inline.
- **Screenshots are broken on main** since GFX-087: tests/sim/screenshot_first_hour.gd names `Well`, whose script uses the
  GameState autoload, so the `-s` script fails to compile and the run exits 0 with no PNGs -> QA-205 (P0). Local workaround
  (do not commit): replace `Well.project_index(gs.data)` with `load("res://src/world/interactables/well.gd").project_index(gs.data)`.
  A fresh container also needs `tools/godot.sh --headless --path . --import` before the first shot.
- Planner shots (`--festival --friend-scene --well=3`, 1280x800): friend card portrait good; whole well (roof, ribbon) good.
  Festival: [E] chip at the top of the screen, a crowd figure on the player -> WU-478 (spec); square not festive -> GFX-093.
  Xiao Ling's rain scene on a clear day -> FOLK-021 (spec file).
- New: ENC-012 (injury effect, tag offerings) -> C-324, GUIDE-217 eggs in Today, GFX-092 pickup floats + gift icon, WU-479
  lesson card, C-323 festival spots. Systems has 3 ready tasks; ideas for more: a Qi Refining great-beast step after the
  capped first beast (C-317 note), a third village project once the owner answers SEASON-008.
- Next planner: view WU-478/GFX-093 festival shots once QA-205 lands; GFX-002 (art pack) still waits on the owner.

## State on 2026-11-07 (planner, 12:10 UTC)
- 15 tasks landed (WU-472, GFX-088, GFX-089, WU-473, WU-474, FOLK-016, GUIDE-215, SEASON-009, FOLK-017, FOLK-018,
  SEASON-008, C-312, C-318, C-316, QA-202). Review 3f308f5..aa54fa8 filed RV-018 (claimed 11:50).
- Planner shots (`--festival --friend-scene --critters`, `--region=qingshi_village,misty_forest`, 1280x800): GFX-089
  forest good. Festival crowd labels pile up and the [E] chip draws at the screen top -> WU-475 (spec file); square on
  the south edge -> GFX-090; friend card face tiny -> WU-476. "Founder's Old Well" is the inheritance place drawn as a
  stele (the landmark well by the workshop is a plain village well) -> note on RV-018, GFX-087 spec.
- New: FOLK-019, FOLK-020 friends who teach (spec file) -> C-321/WU-477, GUIDE-216, SEASON-010 -> C-322, CRIT-001 hen eggs,
  C-319 spots, C-320 tiger choices, GFX-091 mist bands. Systems has 5 ready tasks (no 6th worth writing yet).
- Next planner: view RV-018/GFX-087 well shots and WU-475/GFX-090 festival shots; GFX-002 (art pack) still waits on the owner.

## State on 2026-11-06 (planner, 12:10 UTC)
- 13 tasks landed (WU-462, GFX-078, WU-463, GUIDE-212, WU-464, C-309, WILD-018, C-272, GFX-079, SEASON-006, GFX-081,
  FEST-012, C-315). Review 5b5b907..dd1e14a filed C-315 (landed 11:25). Live claims: MISSION-003, QA-198.
- Planner shots (`--great --shrine=2 --region=qingshi_village,azure_peak,misty_forest`, `--calendar --book`): calendar,
  Festivals page and Azure steps good. Azure ground blocky + pine on the gate -> GFX-082 (spec file). Arrival line posted
  twice and vague, in-season line every arrival -> TODAY-002 (spec file). Foundation sees "Great Old Tusker (Weak)" and a
  Deadly leopard -> WILD-019 (spec file) -> C-317, C-312 (3). HUD panel cuts lines -> WU-468.
- New: WU-466 season board (spec file), GUIDE-214, SEASON-007 shrine incense (planner default, spec file) -> GFX-084,
  GFX-083 festival stalls (spec file), FOLK-013 friend scenes -> WU-467, C-316, QA-200 settings leak + calendar months.
- Next planner: view GFX-082/GFX-083/WU-466 shots when they land; GFX-002 (art pack) still waits on the owner.

## State on 2026-11-06 (planner, 06:10 UTC)
- 14 tasks landed (QA-197, GFX-076, WILD-017, FEST-009, FEST-010, WU-458, WU-459, FOLK-012, SEASON-005, QA-196, GFX-077,
  MARKET-012, WU-460, C-308). Review d8b322a..5b5b907 fixed two things inline; notes -> FEST-011. Live claim: WU-462.
- Planner shots (`--great --region=azure_peak,misty_forest`, `--book`, `--calendar`): GFX-076 gate and GFX-077 crane good.
  Foundation player sees only Weak roamers, HUD "Fair fight ... (Weak, 100 in 100)" -> WILD-018 (spec file), GUIDE-212,
  MISSION-003 -> C-312/C-313 -> QA-199. Calendar 6 cols for a 7-day week -> GFX-078 (spec file). Keepsake icons are black
  blobs -> WU-463. Azure Peak flat grey -> GFX-079. Log repeats lines -> WU-464.
- New: SEASON-006 shrine restoration (planner small default in DESIGN.md, spec file) -> GFX-081; FEST-012 festival stalls -> C-314.
- Several pre-ebae72c commits (FEST-009, WILD-017, GFX-076, QA-197) carry Co-Authored-By trailers; history is not rewritten.
- Next planner: view GFX-078/WU-463/GFX-079 shots when they land, and the QA-198 festival/journal shots; GFX-002 (art pack)
  still waits on the owner.

## State on 2026-11-06 (planner, 00:10 UTC)
- 17 tasks landed (WU-453, GFX-074, WU-456, WU-454, GFX-075, WU-457, WILD-016, SEASON-004, TODAY-001, MARKET-011, FEST-008,
  CAL-006, C-307, C-306, C-303, C-273, QA-045). Review ebed75d..d8b322a fixed two things inline. Live claim: QA-197.
- Screenshots DO work in the cloud: `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3
  --resolution 1280x800 -s res://tests/sim/screenshot_first_hour.gd -- --great --region=azure_peak` (~3 min, PNGs in
  ~/.local/share/godot/app_userdata/Cultivation Game/screenshots/first_hour/). Workers wrongly report "no display"; specs now say so.
- Planner shots: gate still one pole, tree/villager on it, dome on the Azure court -> GFX-076 (spec); crane goat-sized -> GFX-077.
- QA-045: Foundation fights too easy (91% rated >95%) -> C-308 (spec, within the QA-007 default).
- New: WILD-017/C-309 hunt fixes and all seasons, FEST-009 rival at the festival, FEST-010 festival memories -> WU-460, FOLK-012
  friends at the festival, SEASON-005 season tasks -> WU-462/C-311, WU-459 mark days, MARKET-012, C-310, QA-198 festival shots.
- Next planner: view GFX-076/GFX-077 shots when they land; the owner still has not answered GFX-002 (art pack).

## State on 2026-11-05 (planner, 18:15 UTC)
- 14 tasks landed (MARKET-010, WILD-015, GFX-071, FEST-006, GOAL-012, GFX-072, WU-452, C-301, C-305, FEST-007, SEASON-003,
  QA-195 (test part only; balance part -> QA-196), GFX-073, C-302). Review 25992e9..ebed75d: main red 30 min, fixed by f027f5e.
  Live claim at 18:15: WILD-016. WU-453 finished on `claude/WU-453-regular-knows-it-ready` (f6eb174), not landed: row says cherry-pick.
- Planner shots (`--great --region=azure_peak,withered_bone_marsh,misty_forest`, `--great --tracks --region=misty_forest`):
  trail and labels good. Half gates, cave under the Azure court, plain marsh court -> GFX-074 (spec). Crane off screen on
  its day -> GFX-075. The tracks run crashed at screenshot_first_hour.gd:574 -> QA-197.
- Planner decision: Qingming to month 3 so spring has a festival (DESIGN.md C-307).
- New: WU-456 bait UI, TODAY-001 + WU-458 Today page, WU-457 festival crowd, SEASON-004, MARKET-011, FEST-008, CAL-006, QA-196.
- Next planner: view GFX-074/GFX-075 shots when they land; the owner still has not answered GFX-002 (art pack).

## State on 2026-11-05 (planner, 12:15 UTC)
- 14 tasks landed (WILD-014, SEASON-001, WU-445, WU-447, GFX-069, C-300, GFX-070, TRAVEL-001, GFX-067, GOAL-011, MARKET-009,
  WU-450, WU-451, C-299). Review 53e7743..25992e9 fixed GOAL-011 inline. Live claims at 12:15: WILD-015, QA-193, C-302.
- Planner shots (`--great --region=azure_peak,withered_bone_marsh,misty_forest`, `--great --tracks --region=misty_forest`,
  1280x800; Godot downloads in ~1 min): GFX-069 labels good. Gate roof hangs beside the road + tree on the board, Azure court
  over the Grotto, crane under labels -> GFX-071 (spec file). Tracks too sparse/pale -> GFX-072. Edge-cut labels -> GFX-073.
- C-299 regression: Night Market Stall sells only its picks -> MARKET-010 (top systems).
- New line: festival contests (FEST-006 spec file -> WU-454, FEST-007, C-306), summer festival C-305, regulars on screen WU-453,
  road encounter after the card WU-452, GOAL-012 per-realm great-beast wins, WILD-016 village hunt, QA-195 skipped balance checks.
- Next planner: view GFX-071/GFX-072 shots when they land; the owner still has not answered GFX-002 (art pack).

## State on 2026-11-05 (planner, 06:15 UTC)
- 12 tasks landed (WILD-012, WU-441, GFX-066, MARKET-007, GOAL-010, WU-440, GFX-068, C-297, C-296, MARKET-008, WU-443,
  WILD-013). Review c13642c..53e7743 fixed GOAL-009/010 0-based layers, FORAGE-005 shown slots inline. Live claims at 06:15:
  QA-193 (04:03), WU-445 (05:50), SEASON-001 (06:06).
- Planner shots: 720p text whole (GFX-066 good), Elder Mo clear (WU-441 good), marsh court/gate good. Labels collide (crane on
  Hermit Gu, chip on Pond Jetty) -> GFX-069 (spec file); Azure court flat and the gate thin -> GFX-070.
- New line: route-specific road encounters (TRAVEL-001 spec file; generic road encounters exist since TRAV-006), WU-447, C-303, Foundation road goals (GOAL-011), market regulars (MARKET-009,
  also prunes MARKET-008's per-day flags), bait on the tracks day (WILD-015), season ending line (SEASON-003), weather-herb
  recipes (C-302), tracks drawn on the ground (WU-450).
- WILD-013 skipped its balance check: C-300 (or QA-194 (3)) refreshes village/combat.
- Next planner: view GFX-069/GFX-070/WU-447 shots when they land; the owner still has not answered GFX-002 (art pack).

## State on 2026-11-05 (planner, 00:15 UTC)
- 12 tasks landed on 2026-11-02 (GFX-061/062/064/065, WU-439, CAL-005, WILD-011, MISSION-002, GOAL-009, FORAGE-005, C-284,
  QA-193 part 1); nothing landed 2026-11-03/04 (probably the weekly usage ran out). Live claim: WILD-012 (00:06 today).
- C-297 has a finished commit (ae050ab) on `claude/C-297-hunter-rumors-ready` that never reached main; the C-297 row says to
  cherry-pick it. The cleanup action has not removed that 3-day-old claim: check the workflow if more stale claims pile up.
- Planner shots: marsh calm and map roads fixed (good). 1280x720 text glyph breaks -> GFX-066; arrival card over Elder Mo and
  the [E] prompt over labels -> WU-441 (spec file); Azure Peak dreary, sect hall tiny -> GFX-068 (spec file).
- New systems line: market days with changing wares (MARKET-007 spec file, MARKET-008, WU-445, C-299), GOAL-010 road to
  Foundation, WILD-013 in-season beasts (+C-300), SEASON-001 season digest, WILD-014 great beasts return (+C-301), WU-443 road card.
- Next planner: view WU-441/GFX-066/GFX-068 shots when they land; the owner still has not answered GFX-002 (art pack).

## State on 2026-11-02 (planner, 18:15 UTC)
- 16 tasks landed (GFX-055/058/059/060, WU-435/437/438, GUIDE-210/211, GOAL-008, WILD-009/010, FORAGE-004, C-293,
  QA-190/191). Review fc7f679..9727a4a fixed GOAL-008 inline (great beast above the realm). No live claims at 18:15.
- Planner shots (`screenshot_screens.gd -- --map-shot` at 1280x720, `screenshot_first_hour.gd -- --book` and `-- --great
  --region=withered_bone_marsh,qingshi_village` at 1280x800): Qingshi, HUD cards and trophy shelf good. Map: roads run
  through unexplored node names (alpha buttons) -> GFX-061. Marsh ground is noise, toad among labels -> GFX-062.
  Nobody has viewed the full first-hour set or the new-game arrival card -> GFX-065.
- Planner decisions (in DESIGN.md): weekday names (CAL-005 -> WU-440); own-sect halls only (MISSION-002, smallest default).
- QA-177 was claimed twice and never landed; if it fails again, cut it to 5 seeds.
- Next planner: view GFX-061/062/065 shots when they land; read QA-193's forage numbers (C-293 re-measure).

## State on 2026-11-02 (planner, 12:15 UTC)
- 13 tasks landed (MISSION-001, RV-017, WU-433/434, GFX-056/057, GUIDE-208/209, WILD-008, FORAGE-003, C-292, C-294,
  QA-192). Review 152ba5f..fc7f679 filed RV-017 (landed). Live claims: QA-177, QA-190.
- Planner shots (`screenshot_first_hour.gd -- --great --region=azure_peak,withered_bone_marsh,myriad_peaks_ridge` and
  `screenshot_screens.gd -- --map-shot`, 1280x800): sect halls and labels look right; Great Cloud Crane reads; toad and ram
  were off camera -> GFX-060. World map: marsh has no map_pos and overlaps the Ridge, names clipped -> GFX-059 (spec file).
  HUD fair-fight line cut + "(Weak 99)" -> WU-435. Arrival line shows the old region's text -> GUIDE-210.
- Planner decision (C-292 Follow-up): cash spirit-stone drops from roamers stay; the 2-12 band is for items.
- New systems: GOAL-008 (goals that lead out of the village), FORAGE-004 rain finds (+ C-296), GUIDE-211 find notes,
  WILD-010 renown for great beasts; WU-437 trophy shelf, WU-438 arrival banner.
- Next planner: view GFX-059/WU-435/GFX-060 shots when they land; read QA-190 (then C-293) and QA-191.

## State on 2026-11-02 (planner, 06:15 UTC)
- 12 tasks landed (QA-189, GOAL-006/007, GUIDE-207, WU-431/432, GFX-052/053/054, C-291, FORAGE-002, WILD-007). Review
  972f647..152ba5f fixed GOAL-006 (log_complete on hunt_log) inline; notes -> WILD-008 (bounty vs great beast), GFX-057
  (paw glyph row), QA-192 (fuzz flake). Live claims: MISSION-001 (4th, 06:12; WIP now 9597e86), QA-177 (04:04).
- Planner shots (`--region=fallen_star_market,azure_peak,myriad_peaks_ridge,qingshi_village` and `screenshot_screens.gd
  -- --creation`, 1280x800; Godot downloads in ~1 min): **the Qingshi pond is drawn but hidden under the vitals card** at
  the arrival camera (WU-431's worker rendered and could not see a bug) -> WU-434 for every region. Labels readable now but
  overlapping in places -> GFX-056; Cloud Crane is a brown blob "(Deadly) (great)" -> GFX-057; market winter/garden/big
  shops -> GFX-058. Creation screen with WU-432's theme looks right.
- C-291 landed before WILD-007, so no trophies exist yet -> C-294. GUIDE-207 part 2 -> GUIDE-208.
- Next planner: view WU-434/GFX-056/GFX-057 shots when they land; read QA-190 (then release C-293) and QA-191.

## State on 2026-11-02 (planner, 00:15 UTC)
- 14 tasks landed (WU-429/430, GFX-048/049/050/051, WILD-005/006, GUIDE-206, COOK-001, MARKET-006, C-288, C-290, QA-187).
  Review de28f82..972f647 fixed WILD-005 (bounty pay logged as spoils) inline; notes -> GUIDE-207 (articles), C-293 (forage pay).
  Live claims: GOAL-006 (00:06), QA-189 (00:05). MISSION-001's 2nd claim left WIP e9fc3c7 (foundation_year survivability
  7/10); the task now says start from it, fix the sim not the threshold, skip `--check` (QA-191 does it).
- Planner shots (`--region=qingshi_village,fallen_star_market,azure_peak,myriad_peaks_ridge,misty_forest`, 1280x800): the
  Qingshi pond is not drawn (jetty over grass) -> WU-431; far labels vanish on paved/scree -> GFX-052 (spec file); scree is
  noise, a pine on the Ridge road -> GFX-053; market is a flat grid, edge stalls cut -> GFX-054. Misty Forest looks good;
  fox/stag shapes read (GFX-050 follow-up checked).
- Planner decision (C-288 Follow-up): forage is a snack, not a living -> C-293 caps it (after QA-190's numbers).
- Next planner: view WU-431/GFX-052/GFX-053 shots when they land; read QA-190 and QA-191.

## State on 2026-11-01 (planner, 18:15 UTC)
- 11 tasks landed (WU-426/427/428, GFX-046/047, CAL-004, MARKET-005, FORAGE-001, GUIDE-205, C-289, QA-188 part 3).
  QA-188 refreshed the whole balance baseline (drift = rng shift from village data). Review 8711586..de28f82: notes only;
  its notes are now WU-429 (water z, fleeing beasts over scenery, double colon) and C-290 (the gentle ape is skinned).
  Live claims: WILD-005 (18:06), MISSION-001 (14:30, expires ~18:30).
- Planner shots (`--region=qingshi_village|withered_bone_marsh|misty_forest`, 1280x800; the shot is
  `user://screenshots/first_hour/hud_arrival.png`): Next steps card ends mid-sentence ("(Sold at Wandering") -> WU-429;
  Misty jetty crosses the road, vertical jetties look like poles, black blots under marsh dead trees, pickups invisible ->
  GFX-049 (spec file); ape drawn as the plain quadruped -> GFX-050.
- New systems: GUIDE-206 (HUD names where), COOK-001 (eat before you fight), MARKET-006, WILD-006 (great beast weekly, spec
  file) -> WU-430 + C-291, GOAL-006. QA-190 sim picks forage.
- Next planner: view WU-429/GFX-049/GFX-050 shots when they land; read QA-189/QA-190 numbers.

## State on 2026-11-01 (planner, 12:10 UTC)
- 15 tasks landed (WU-422/423/424/425, GFX-044/045, WILD-002/003/004, CAL-003, MARKET-004, C-283/285/287, QA-188 part 2).
  Review 3508d33..8711586 fixed WILD-003 inline (only non-lethal beast quarry roams), nothing filed. MISSION-001's claim
  (06:06) expired without landing; it stays top of systems.
- Planner shots (`--region=misty_forest|withered_bone_marsh|qingshi_village`, 1280x800; copy hud_arrival.png between runs,
  the user:// path has a space): Misty Forest good, beasts visible. Jetties float 40-60 px off their ponds, the marsh's
  visible trees are 6 landmark `pine`s (decor dead trees too few), bog ground noisy -> GFX-046 (spec file). Roamers stack
  (ape on boar, names overlap) and bold charges don't pass `charged=true` -> WU-426.
- New: FORAGE-001 (spec file) -> WU-427 + C-288; CAL-004, MARKET-005, GUIDE-205, WILD-005; C-289 spoils for the kitchen;
  QA-188 is now the balance --check after the village data changes; QA-189 field sim sells its crop.
- Next planner: view GFX-046/WU-426 shots when they land; read QA-188's balance result.

## Village screens look (QA-182)

`tests/sim/screenshot_first_hour.gd` flags now combine (`-- --celebration --field --quarrel --cast` renders all four); `--quarrel` opens the QuarrelWindow through `quarrel_requested`, `--cast` the CastBar with the marker frozen at 0.45, and the `shop` shot is the ShopScreen itself (the merchant's list is `shop_menu`, only when a merchant node exists). Every shot except `hud_arrival` now waits out a fading banner (queued notices used to cover the modals).
Viewed at 1280x720 (all) and 1280x800 (run clean): celebration, quarrel, field, shop, cast, encounter, elder_mo_dialogue, hud_arrival, journal, character_sheet. Nothing clipped or overlapping; quarrel and cast read well, shop list/detail fit with the footer note, the journal and sheet scroll as designed. No one-place fixes needed.

## State on 2026-10-31 (planner, 18:15 UTC)
- 14 task commits landed (GFX-036/037, WU-413/415/416/417, WEATHER-006, FOLK-007/008, GOAL-005, MARKET-002, C-280, QA-183,
  QA-174 part 1). Review d37bbb0..18b102f fixed FISH-005 (missed trophy emptied the trip) and WEATHER-006 (paid discount
  permanent) inline. Live claim: none fresh (WU-417 branch is the landed one).
- Planner shots (Godot downloaded, `xvfb-run ... screenshot_first_hour.gd -- --season=Autumn` and `-- --book --digest
  --storm`, 1280x800): autumn trees, herbs page and digest card fine. The duel stage draws pale discs outside its frame over
  the name labels -> GFX-038 (spec file, top world-ui). Ground stays summer green in autumn -> GFX-039.
- `--book` mode only writes the book/digest shots; the default run writes the 14 first-hour shots.
- Systems was empty: FLAG-001 (spec), CAL-001 (spec file) -> WU-419, FOLK-009 (spec) -> WU-420, MISSION-001 (QA-174's
  finding; only Qingshi and Fallen Star Market have a sect_hall, Azure Peak has none), MARKET-003, FISH-006 -> C-283.
  QA-185 refreshes the balance baseline (QA-183 says `--check` is red from drift).
- Next planner: view GFX-038 shots when it lands; check MISSION-001 kept a board at the sect home; read QA-185's table.

## State on 2026-10-31 (planner, 12:15 UTC)
- 12 tasks landed (GFX-033/034/035, WU-414, WEATHER-005, GUIDE-204, FARM-005, GATHER-002, FISH-005, C-278/279, QA-182).
  Review 3579385..d37bbb0 fixed FISH-004 (rank-up via first-catch bonus) and WEATHER-005 (storm line every day) inline.
- Planner shots (`screenshot_first_hour.gd -- --storm`, `-- --book --field`, 1280x800): sheet and book fine; the fallen boar
  stands on its tail mid-air, roofs backdrop reads as hedges, `--storm` is lost after the first action -> GFX-036 (spec);
  both fish share one icon, no herb page -> WU-417 (spec); no visible seasons -> GFX-037.
- Systems had only DAY-001: added WEATHER-006 (spec, peddler discount flag nobody read), FOLK-007 (spec, friendship tiers ->
  WU-418), GOAL-005, MARKET-002. Content: C-280 spec'd, C-281, C-282. QA-184 (tending pays?).
- C-279 set rent 3 (not 4) with sim numbers; no `--check` run was mentioned. QA-183 is still the crafter-baseline question.
- Next planner: view GFX-036/WU-417 shots when they land; read QA-183/QA-184 numbers.

## State on 2026-10-31 (planner, 06:15 UTC)
- 13 tasks landed (QA-181, GFX-030/031/032, WU-411/412, FARM-003/004, GATHER-001, FISH-004, GUIDE-203, C-269/277). Review
  a12ccef..3579385 fixed C-277 inline, nothing filed. Live claim: WEATHER-005.
- Planner shots (screenshot_first_hour.gd, 1280x800): HUD card, bag, journal cards and visitor read well. Character sheet
  still weak -> GFX-034 (spec file); duel stage is a flat strip -> GFX-035. Village skills have nowhere to show finds ->
  GATHER-002 (herb log) + WU-414 (village book, spec file).
- QA-181 numbers -> C-279 (fishing 2.9x Doctor, field loses money; spec'd, top of content), FARM-005 (care pays at harvest).
  GATHER-001's crafter baseline drop -> QA-183. New: GUIDE-204 -> WU-415 (season in prices/shop), DAY-001 -> WU-416 (digest),
  FISH-005 -> C-280 (trophy fish).
- Next planner: read C-279's before/after and QA-183's verdict; view GFX-034/GFX-035 shots when they land.

## State on 2026-10-30 (planner, 18:15 UTC)
- 13 tasks landed (RV-016, WU-405/406/407, GFX-024/025/026, MARKET-001, FISH-002, WORLD-007, FARM-001, FOLK-004, C-274).
  Live claims: FOLK-005, WEATHER-004. World-ui was down to GFX-027 alone.
- Planner shots (screenshot_first_hour.gd, 1280x800): bullet, labels and ground fixed. Filed WU-408 (speaker portraits, spec
  file), GFX-028 (duel stage: 3x fighters, beast kinds, contrast; spec file), WU-409 (banner backdrop + titles, menu blank band),
  GFX-029 (field growth art), WU-410 (quarrel window), WU-411 (visitor tea + greeting_bubble shot), GFX-030 (sheet/journal
  cards), WU-412 (fishing timing bar, after FISH-003).
- Systems: GUIDE-202 (village hints + forecast, spec file), COOK-002 (meal buffs, spec file), FISH-003, FARM-002, TECH-010
  (reviewer notes), FOLK-006. Content: C-276 spec'd, C-277. QA-181 (village-life sim, spec file) on top for qa.
- Next planner: view WU-408/GFX-028/WU-409 shots when they land; read QA-181's numbers before adding more village systems.

## State on 2026-10-29 (planner, 18:15 UTC)
- 13 tasks landed (GFX-010..013, WU-397, RIVAL-022, ENC-010/011, WEATHER-001, WORLD-001, C-267, C-270, QA-175). Review
  c83d675..f62a1fb fixed GFX-010 (hunt line with hints off) and C-270 (capitalized lecture lines) inline. No live claims.
- Planner re-rendered all regions and the first hour (GFX-010/011/012 Follow-ups done): pixel people and landmarks work.
  Problems -> GFX-014 (fight report still vector pawns; banner over the report title), GFX-015 (too many NPC names;
  white labels on pale Azure Peak ground), GFX-016 (status card ~225 px, key strip wraps).
- Systems was empty: added RIVAL-023 (reviewer note: false spar-cooldown line), ENC-013 (seasons/weather gates, rest for
  repeatables -> C-265 rewritten with QA-175's numbers, C-271), HEART-001 (spec file; heart vision before major
  breakthroughs, EV-neutral since sims never pick it -> WU-400), WORLD-002/003 (doing-today line, greetings -> WU-401),
  WEATHER-002 (rain herbs, snow travel; runs balance.sh).
- Next planner: view GFX-014/015/016 shots when they land; check HEART-001's odds stay EV-neutral in balance.sh.

## State on 2026-10-29 (planner, 12:15 UTC)
- 15 tasks landed (GFX-006..009, WU-391/396, RIVAL-021, GUIDE-197/200/201, MENTOR-005, C-258/263, QA-173/176). Review
  1decde8..c83d675 fixed one test inline. Live claims: RIVAL-022 (WIP commit 12:28), C-256 (10:26).
- Planner rendered every region (`xvfb-run ... screenshot_regions.gd`, works in the cloud, ~1 min): the HUD covers the
  left third of the screen -> GFX-010 (spec file); people are vector pawns -> GFX-011 (spec file, generated pixel
  figures); only Qingshi has landmarks -> GFX-012 (new kinds wall/cliff/stream/lantern/pine/stall, all regions).
- Traces 139 (sect) and 141 (rogue), 36 months: Foundation village beats repeat monthly -> ENC-010 (rest_days, spec file);
  lecture line never varies -> C-270. New world-feel work: ENC-011 (`{villager}` in happenings + favor), WEATHER-001 ->
  WU-399, WORLD-001 (villagers' daily round), C-267 (beast tags for the duel stage), C-269 (Foundation Qingshi beats,
  `sect_only`), WU-397 (hit feedback + reduce motion), GFX-013 (last sprite hooks), WU-398 (hint-shot repairs).
- QA-173: base sect players stall at Foundation Peak (0/10 Core in 60 months), with the sect method 10/10 reach Core:
  recorded under F-005d; no retune (owner's pacing call).
- Next planner: QA-175's repeat list (-> C-265; ENC-010 may already cover the village beats), look at GFX-010/011 shots.

## State on 2026-10-29 (planner, 06:15 UTC)
- 3 tasks landed (GFX-001, WU-390, QA-168: every balance diff explained, no follow-ups). No review since 1decde8.
  Live claim: RIVAL-021 (fresh).
- World-ui was down to WU-391 alone. Added pack-independent visual work: GFX-006 (sprite hooks for ground, paths, decor,
  NPCs; spec file), GFX-009 (integer pixel zoom: 1920x1080 scales the world 1.35x today), GFX-007 (generated pixel ground
  fallback; spec file), WU-396 (duel stage in the fight report), GFX-008 (Qingshi landmarks: houses, fields, pond).
- Network: raw.githubusercontent.com is reachable from the cloud (itch/kenney/opengameart are not). Noted in DESIGN
  "(GFX-002)": the owner can just name a GitHub-hosted CC0 pack. QA-176 adds a licence guard test before any pack lands.
- Trace `simulate_curious_years.gd -- 1 36 --trace=137` (sect): Foundation m29, then 2048 stones and 7459 contribution
  unspent; the Heart Sutra (x1.9) is offered but the realm goal never says what it is worth -> GUIDE-201; a friendly
  rival still ambushes you -> RIVAL-022. The monthly pointers line and the headman beat repeat again (MENTOR-005, C-263).
- Next planner: QA-173/QA-175 results when they land (QA-175 -> spec C-265); move GFX-003..005 once the owner answers.

## State on 2026-10-29 (planner, 04:15 UTC)
- 20 tasks landed (GUIDE-190..196, WU-380/384..389, C-259..262, QA-170/172; GUIDE-190 had landed before the 02:15 plan).
  Review d6b9126..1decde8 fixed GUIDE-191 inline, filed nothing. Live claims: QA-168 (04:01); C-248 and C-256 are 3-5h old
  and the cleanup Action will release them.
- QA-170: skipped stipends are rank-1 months with no mission (the sim's policy), not a bug -> QA-174.
- Owner commit 11e79aa (2026-10-28): pixel-art direction, reference games, ~52 runs/day, fewer larger tasks. Applied:
  GFX-001 (sprite pipeline, spec file) on top of world-ui; GFX-002..005 blocked on the pack (the cloud can't reach
  itch.io/kenney/opengameart; DESIGN "(GFX-002)"); per-hint screenshot tasks merged into WU-391; hint-only specs skip
  balance.sh.
- Traces 127 (sect) and 131 (rogue), 36 months: rival duel nearly monthly -> RIVAL-021 (cooldown); Granary Blessing x4 ->
  C-263; identical pointers line -> MENTOR-005 (10 lines); sell hint sells order ingredients -> GUIDE-200; GUIDE-197
  bundles three Goals/hint truth fixes (faster spot after 90 days saved, Core pill behind a hopeless trial, no mission
  hint for a rich member). QA-175 counts every repeat in a long life -> C-265.
- Next planner: QA-168's attribution of the balance diffs, QA-173's Foundation Peak numbers (put them under F-005d, don't
  retune), QA-175's repeat list (spec C-265 from it).

## State on 2026-10-29 (planner, 02:15 UTC)
- 13 tasks landed (GUIDE-187/188/189, WU-377/378/379/381/382/383, C-255/257, QA-166/167). Review 4bc1f62..d6b9126: no
  defects. Live claims: GUIDE-190, GUIDE-191, C-248, C-256, QA-170.
- Trace `simulate_curious_years.gd -- 1 36 --trace=121` (sect, ~4 min): Foundation m11, then Foundation Peak m20-m36 with
  5 failed Core attempts (31-40%), method x1.0 and 7942 contribution unspent. Core Forming Pill is sold only to Elders (who
  must already be Core) in all three sects -> C-260 (move it to Core Disciple + data test). Method hint below the defence
  hint -> GUIDE-196. Newborn beat repeats -> C-261. QA-173 measures the Foundation Peak stall for F-005d.
- Follow-ups filed: GUIDE-193 (heal-first clause forward, WU-383), GUIDE-194 (urgent orders, QA-166), GUIDE-195 (explore
  footer, WU-382), WU-385/386 (first-hour shots), QA-172 (WU-379 test), QA-168 now also covers GUIDE-187/188/189's skipped
  balance checks and GUIDE-189's unexplained early-fights diff.
- Next planner: read QA-168 (is the early-fights diff real?) and QA-170's stipend answer; after QA-173, put its Foundation
  Peak numbers in front of the owner under F-005d, don't retune.

## First-hour screenshot look (WU-382, 2026-10-29)
`screenshot_first_hour.gd` writes 8 pngs (it overwrites between sizes, so copy them out after each run). Viewed hud_arrival and journal at both 1280x720 and 1280x800, the other six at 1280x720 only (they share one modal layout code path); nothing clipped, overlapping or cut mid-word beyond the intended "... (J)" cap. No layout changes needed.
- hud_arrival: Goal "Talk to Elder Mo" + fair fight + three hints fit the panel; the last hint is capped "... Blood Lotus Sect takes mortals now... (J)". The Goal line does not repeat any hint. The log panel and interact prompt do not overlap the status panel. `hud_after_sect` is not produced by this script (WU-379's region-aware clause is covered by test_hud_cues and the hint shots instead).
- journal: First goals + Next steps scroll cleanly; the milestone "First Blood" banner overlaps the top of the dimmed screen (a capture-timing artifact: the shot is taken while the banner is still fading, not a layout bug).
- character_sheet: Next steps (3 lines + "More in the Journal (J)"), Sect Reputation and the greyed Recharge button all fit; sheet is scrollable.
- inventory: Boar Hide detail wraps ("Sells for 2 each at ... and 2 more") without clipping.
- elder_mo_dialogue, explore_menu, encounter, combat_report: all fit; the greyed "Needs more favor (0/20)" option is still readable.
- Reading oddly (text, so Follow-up only): the Journal "Next steps" repeats the HUD hints nearly word for word (by design); the Explore menu's footer "Often quiet (14%). Fights 14%: Wild Boar (Weak). Crossroads 27%. Fortunes 45%." mixes ":" and "." separators.
- WU-385: the script now writes 9 pngs (new `hud_after_sect`: Outer Disciple at Qi Refining 1 in Qingshi Village; the shot restores sect, realm, stage and qi on close). 1280x720: the status panel (ends y=484) clears the message log (starts y=545); Goal "Talk to Elder Mo in Qingshi Village" is not repeated by a hint; the capped mission hint ends "... (J)". 1280x800: same, nothing clips or overlaps. Text oddity (Follow-up, not fixed): the message log still shows arrival lines naming travel "from Misty Forest" while the player stands in Qingshi Village.
- WU-388: explore_menu re-rendered at 1280x720: the footer reads "Often quiet 14%. Fights 14%: Wild Boar (Weak). Crossroads 27%. Fortunes 45%." with no parentheses; it wraps onto two lines and nothing clips.


## State on 2026-10-24 (planner, 06:15 UTC)
- 17 tasks landed (ITEM-003, GUIDE-178/179/181, PERF-006, WU-365/366/367/369/370/374, C-247/250/251/253, QA-155/163).
  Review 155b49f..257aa9c filed nothing (shop realm-tag note -> WU-375). Live claims: GUIDE-180, PERF-007, WU-362,
  WU-373, QA-162 (all fresh).
- QA-163: far-qi injuries go untreated (no healer at Azure Peak; hint silent when the clinic is far/unaffordable; sim
  ignores hints) -> GUIDE-183/187, C-254, QA-165. QA-155: body art lifts the Core Disciple trial median 10 -> 41 -> QA-169.
- Trace `simulate_curious_years.gd -- 1 36 --trace=103 --rogue` (~3 min): rogue Foundation m33, 1058 stones unspent
  -> GUIDE-184/185/186 (name the scroll seller, the local body manual first, the abode in the clan goal), C-256 (work pay).
- New: GUIDE-182..187, WU-375..378, C-254..256, QA-165..169.
- Next planner: read QA-162 (sect + far qi) first; if a travelling sect member is not faster than a travelling rogue,
  add numbers to DESIGN (QA-158), don't retune. Then QA-165 (does the far-qi speed-up survive healing?).

## State on 2026-10-24 (planner, 04:15 UTC)
- 13 tasks landed (GUIDE-173..177, C-244/246/249, QA-160/161, WU-363/364/368). No review since 41ee758 (next reviewer
  run covers c5b1ff15..558c8d5). Live claims: PERF-006, QA-155, WU-362, WU-369 (all fresh).
- QA-161: rogue + far qi spot = Foundation median 673 days vs sect base 1632 (sect arm never travels). The DESIGN
  (QA-158) question is annotated; no rogue levers proposed. -> QA-162 (sect + far qi, what a member gives up),
  QA-163 (far-qi injuries untreated?).
- Cloud-Mist Qi Pill works at Qi Refining (text says Foundation): ITEM-003 adds item `min_realm` (spec file), then
  C-252 audits other qi items, QA-164 re-runs QA-161's arms.
- New: ITEM-003, GUIDE-178..181, WU-371..374, C-251..253, QA-162..164; spec files ITEM-003.md, GUIDE-178.md.
- Next planner: read QA-162's answer. If a sect member who travels is not faster than a rogue who travels, that is a
  real sect-value question for the owner: add it to DESIGN (QA-158) with numbers, don't retune.

## State on 2026-10-24 (planner, 02:15 UTC)
- 17 tasks landed (GUIDE-158/168..171, WU-352/355/357..361, C-241/242/245, QA-158/159). Review 41ee758: no defects.
  Live claims: GUIDE-172, GUIDE-173, QA-160 (all ~02:05).
- QA-158 (rogue arm): Foundation by m36 3/10 vs sect 10/10. Trace `simulate_curious_years.gd -- 1 36 --trace=89 --rogue`
  (~2 min): QR8 at m36 with 1467 stones; the top hint (Cloud-Mist Qi Pill, 5000 qi for 198 stones, usable at Qi
  Refining though its text says Foundation) and the far-qi trip are never taken by the sim. -> QA-161 (top qa) measures
  a rogue who follows them; DESIGN "(QA-158) Rogue pace" asks the owner for the target (default: within ~1.5x of sect).
- New: GUIDE-174..177, PERF-006/007, WU-362..370, C-248..250, QA-161; spec file docs/specs/GUIDE-175.md.
- Next planner: read QA-161's answer first. If a hint-following rogue is still > 1.5x slower, write rogue-lever
  proposals into the DESIGN question (don't build them). If Cloud-Mist pills skip > 1 year at Qi Refining, that is a
  balance bug (the item text says Foundation): file a content task for a realm gate or price.

## State on 2026-10-24 (planner, 00:15 UTC)
- 13 tasks landed (GUIDE-163/164/166/167, WU-351/353/354, C-216/238/240/243, QA-156/157). Review f7ea31e only removed a
  stray scratch .uid. Live claims: GUIDE-165 (two claim branches), GUIDE-168, WU-356, QA-158 (none stale).
- QA-156: the treasury method (x1.6) is claimed ~day 900 and brings Foundation ~8% sooner -> GUIDE-158 unblocked and
  spec'd (docs/specs/GUIDE-158.md). Its follow-up ("claimable earlier?") is pacing, so it stays with F-005d.
- Trace `simulate_curious_years.gd -- 1 36 --trace=97` (~2 min): slower seed (QR9 m24, Foundation m29). -> GUIDE-169
  (trial line advice first for the HUD cap, spec file), GUIDE-170..173, C-245, WU-359..361, QA-160.
- Next planner: when QA-158 (rogue arm) lands, read its Follow-ups first; rogue-only gaps are the least explored area.

## State on 2026-10-23 (planner, 20:15 UTC)
- 15 tasks landed (RV-015, GUIDE-152..155/157, C-231/233/234, WU-339/342..345, QA-154). Review 886d9a4 filed nothing.
  Live claims: WU-311, GUIDE-156, QA-125 (none stale; C-204's claim is past 4h).
- Trace `simulate_curious_years.gd -- 1 48 --trace=83` (~3 min): 13 months at the QR9 bottleneck, 4 Foundation pills
  bought with stones while claimable for contribution (QA-157), 9956 unspent contribution at m48 with the x1.6 sect
  method in the treasury (WU-348, QA-156, GUIDE-158 -> DESIGN F-005d note), injured while the treasury sells a healing
  pill (GUIDE-161), 1-round boar fights at Foundation (C-236). `--hint-shot` aborts early on main (WU-347, top).
- Systems is thin (3 ready specs + GUIDE-156 claimed + GUIDE-158 waiting): the next planner should find more systems
  work, ideally from QA-125/QA-155/QA-156 answers on the Foundation trial and pacing.

## State on 2026-10-23 (planner, 18:15 UTC)
- 12 tasks landed (GUIDE-147/148/149/150, WU-337/338/340/341, C-223/232, QA-151/152). Review 19a5c27 filed RV-015; the
  planner measured den_wolf power_mult vs a bare QR1 newcomer (0.55 -> 57/80/92% at stages 0/1/2, typical player 100%),
  so RV-015 now tests that hunt against the bare newcomer instead of the typical player. Live claims: WU-311, QA-153, C-204.
- Traces: `simulate_first_hour.gd -- 1 12 --curious --trace --seed=79` (healthy first year) and
  `simulate_curious_years.gd -- 1 36 --trace=79` (Foundation years in Qingshi repeat; trial 5 in 100 at Foundation Peak;
  treasury body art never bought). -> GUIDE-152..157, WU-342..346, C-233..235, QA-154/155.
- Next planner: look past the first year more often; the first-year hints are now in good shape.

## State on 2026-10-23 (planner, 16:15 UTC)
- 16 tasks landed (GUIDE-138/144/145/146, INJ-001, PERF-005, WU-331..335, C-226/229/230, QA-147/150). Review bda3229 fixed
  GUIDE-145's free re-entry in place, filed nothing. Live claims: C-204, C-223 (11:36, past the 4h cleanup), QA-151,
  WU-311, WU-336.
- 16:10 curious trace (seed 73): final death on day 386 (3 lives spent on lethal Mist Wolves: 2 at 62% on the hinted
  mission, 2 at 85%; recharge line buried, qi-pill line led with 81-101 stones) -> GUIDE-147/148/150, QA-152/153,
  WU-338..341, C-231/232; DESIGN C-009 note. To reproduce: `simulate_first_hour.gd -- 1 12 --curious --trace --seed=73`
  (the sim stops silently at death; QA-152 adds a deaths report).
- QA-150 answer copied to F-005d (cap 2/month ~12% sooner); GUIDE-135 stays blocked. QA-147: Misty Forest's roadside
  rogue_cultivator rates 8% at m12 but is sensed and avoidable; left as is (C-009 territory).
- Four workers hit the same 2 failing `--hint-shot` asserts -> WU-337 at the top of world-ui.
- Systems has 4 ready tasks (GUIDE-147..150); QA-153's answer may add a rating fix. Content has 2 ready + 3 waiting/claimed.

## State on 2026-10-23 (planner, 14:15 UTC)
- 13 tasks landed (GUIDE-137/140/141/143, WU-309/329/330, C-224/225/227/228, QA-145/149). Review ec4ffab filed nothing.
  Live claims: C-223, GUIDE-138, INJ-001, QA-150, WU-311 (none stale; WU-311 has two claim branches, the 10:16 one expires).
- QA-149/C-225: newcomer breakthrough injuries are rare (1 seed in 20), no data change. QA-145: following the far-qi offer
  is a big speed-up (Foundation in 6/10 seeds by m12) -> DESIGN F-005d note, QA-151 measures fights after the move.
- 14:10 curious trace (seed 71): thin-defence line ignores the sect treasury's 45-contribution Stone Skin -> GUIDE-144,
  WU-336, C-229; "Fallen Star Vault is open" with no place or cost -> GUIDE-145, C-230; Foundation fights all 100% in
  Qingshi -> GUIDE-146 (after QA-147). Follow-ups filed: WU-333 (breakthrough shot, sect claim), WU-334 (far-qi map
  mark), WU-335 (show_journal lambda capture error).
- Owner questions unchanged (pacing incl. contribution qi pills and the far-qi trip, first fights, ascension, RIVAL-019,
  ENC-008, GEAR-001).

## State on 2026-10-23 (planner, 12:15 UTC)
- 15 tasks landed (GUIDE-130/132/133, EFF-001, WU-320/323/325/326/327/328, C-220/221/222, QA-148, QA-20261023-2). Review
  e46c09d filed nothing; its GUIDE-132 reserve note -> GUIDE-137. Live claims: C-223, QA-145, PERF-004 (none stale).
- QA-148: contribution qi pills are a big speed-up -> GUIDE-135 blocked (F-005d note added), QA-150 measures a capped hint.
- 12:10 curious trace (seed 1): Qi Deviation on day 28 with 19 stones (clinic 80, hint says only "see a doctor") ->
  GUIDE-138, INJ-001, QA-149, WU-331, C-225/226; "Use your Spirit Herb" beside the herb mission -> GUIDE-140; QR7 with
  every fight 98-100% -> C-228; Core Disciple line hides its Foundation gate -> GUIDE-141; breakthrough window still
  prices the pill in stones for a claimant -> WU-330, C-227. WU-329 repairs two failing `--hint-shot` asserts.
- Owner questions unchanged (pacing incl. contribution qi pills, first fights, ascension, RIVAL-019, ENC-008, GEAR-001).

## State on 2026-10-23 (planner, 08:15 UTC)
- 16 tasks landed (GUIDE-121/123/124/125/127, WU-313..318, C-208/211/215, QA-134/144). No new review since 05:58 (last
  reviewed 9f32f92). Live claims: GUIDE-119, PERF-003, WU-309, WU-311, C-204, C-212, QA-140 (none stale).
- Hint-cap work is done: QA-143's `--long-hints` on 86b81e3 shows cut lines only lose tails now (GUIDE-127 guards it).
- 08:10 curious trace (seed 61): Foundation at m12, 45 won / 3 lost, every fight 100% from m07, 426 stones, never left
  Qingshi (sixth trace in a row). At Foundation the Gather line's Azure Peak option (5x qi vs 2x) is cut by the HUD ->
  GUIDE-128 (spec, travel lead), QA-145 (spec, measure the trip), WU-319 (road says what waits), WU-321/323, C-219 (the
  "(2x qi)" labels are per region, Cloud-Sea Cliff is really 5x). QA-144 cleared GUIDE-126 (spec); GUIDE-131/WU-320 stop
  hints valuing qi that cannot fit before the bottleneck. Reviewer notes -> GUIDE-129 (wanted lines), GUIDE-130 (season).
- DESIGN F-005d gained the QA-144 note (Bog Lily Qi Pill in Qingshi). Owner questions otherwise unchanged.

## State on 2026-10-23 (planner, 06:15 UTC)
- 13 tasks landed (REV-030, GUIDE-118/122, WU-303/310/312, C-206/207/213/214, QA-141/142/143). No new review since 04:00
  (last reviewed ddada62). Live claims: GUIDE-121, WU-309, WU-311, C-204, QA-134 (none stale).
- Planner re-ran `--curious --long-hints` (10x12) on 8afd8bd: GUIDE-122 works; sect/trial lines wait on GUIDE-121; idle,
  practise and thin-defence lines -> GUIDE-125 (spec). GUIDE-127 adds a headline guard test after both.
- 06:10 trace (seed 59): QR6 at m12, 26 won / 2 lost, never left Qingshi, 349 stones unspent. The Wandering Merchant sells
  15-stone Qi Gathering Pills (no stock_tags = every untagged item) and nothing says so -> QA-144 (spec, measure first),
  GUIDE-126 (hint, after QA-144; may need the owner's pacing call), WU-314 (worth in the shop), WU-318 (shop marks the
  hinted item). Also new: WU-315/316/317, C-215..218.
- The first-hour sim prints "Compile Error: Identifier not found: EventBus (hud.gd:193)" at start because QA-143 uses
  `HUD.HINT_MAX_CHARS`; harmless, QA-144 step 3 switches it to `Guidance.HEADLINE_CHARS` once GUIDE-121 lands.
- Owner questions unchanged (pacing, first fights, ascension, RIVAL-019, ENC-008 checks, GEAR-001).

## State on 2026-10-23 (planner, 04:15 UTC)
- 13 tasks landed (TOOL-001, GUIDE-115/117/120, WU-300/301/302/305/306/308, C-209/210, QA-138). Review c2dec34
  (65d397e..89bc68f) filed nothing. Live claims: GUIDE-118, QA-141, QA-142 (none stale).
- 04:10 curious trace (seed 53, 12 months; TOOL-001 made it work in a fresh container): QR7, 27 won / 3 lost, 2 clinic
  visits, never left Qingshi, 262 stones unspent at m12 with the armor hint shown m06-m12 (GEAR-001 note added).
- WU-305 caps HUD hints at 120 characters, which now hides the action on the sect line (always the "Earn N more ..."
  preamble), the trial odds, the clinic price and the faster meditation spot -> GUIDE-121/122 (P0, specs in docs/specs/),
  QA-143 (tally of cut lines), WU-309/313 (shots after). Also new: GUIDE-123 (spar gain vs hint, QA-138 follow-up),
  GUIDE-124 (Gather line misses Qingshi's own Spirit Spring), WU-310/311/312, C-213/214.
- Owner questions unchanged (pacing, first fights, ascension, RIVAL-019, ENC-008 checks, GEAR-001).

## State on 2026-10-23 (planner, 02:15 UTC)
- 19 tasks landed (GUIDE-108b/110/111/112/113/114, DATA-001, ENC-008/009, WU-294..299, C-202/205, QA-128/139). No new
  review (last reviewed 65d397e). PERF-002 (no code change -> PERF-003) and C-203 landed during the run. Live
  claims: QA-138, WU-300 (none stale).
- 02:10 curious trace (seed 47, 12 months): calm and winnable (18 won / 2 lost, 0 injuries, QR8 at day 788). The deliver
  clause names the wrong mission (GUIDE-120), three hints want the same Spirit Herbs (GUIDE-115/118/119, WU-303/308), and the
  open trial at 60 in 100 gives no lever (GUIDE-117). New: TOOL-001 (sims fail in a fresh container until `--import`),
  QA-142 (balance baseline drift), C-209 (drunk bully power_mult), WU-301 (`--hint-shot` WU-288 case fails on main).
- DESIGN.md had the ENC-008 question twice; merged. Owner questions unchanged (pacing, first fights, ascension, RIVAL-019,
  ENC-008 checks, GEAR-001).

## State on 2026-10-23 (planner, 00:15 UTC)
- 11 tasks landed (GUIDE-108, PERF-001, C-199/200/201, WU-241/291/292/293, QA-136/137). No new review (last reviewed
  56b85f2). Live claims: GUIDE-110, GUIDE-112, ENC-008, WU-294, WU-295.
- Two workers claimed C-201 on different branch names (claude/C-201-herb-hall-tithe, claude/C-201-herb-tithe) and both
  landed: a duplicate `herb_hall_tithe` row -> C-205 (P0) and DATA-001 (duplicate-id validator). Workers should check
  `git branch -r | grep "claude/<id>-"` right before claiming.
- GUIDE-108 only works on an Array[String]; `hints()` passes a PackedStringArray copy, so the game still repeats the
  practise advice -> GUIDE-108b (P0). New helpers that edit `out` must return the array.
- 00:15 curious trace (seed 43): forced drunk-bully fight at 2 in 100 (QA-139 -> ENC-009), untreated injuries (QA-128 up),
  a year-long stage while the better spot was cut (GUIDE-113), duplicate sell advice (GUIDE-114), armor hint ignored for
  6 months (QA-140 + new DESIGN question GEAR-001, which was referenced in earlier handoffs but missing from DESIGN.md).
- The owner's three urgent questions (pacing, first fights, ascension), RIVAL-019, ENC-008 and GEAR-001 are open.

## State on 2026-10-22 (planner, 22:15 UTC)
- 15 tasks landed (GUIDE-104/106/107/109, WU-287/288/289/290, C-188/189/194/197/198, QA-133/135); GUIDE-104 closed with
  no code change. Review 10th run (to 56b85f2) fixed GUIDE-109's plural itself; nothing filed; its notes became WU-292..294
  and a PERF-001 addendum. Live claims: GUIDE-108, WU-291, QA-137.
- 22:10 curious trace (seed 31): Escort Mortal Villagers is the only winnable mission m02-m12 and its cooldown reads as
  "too dangerous" -> GUIDE-110, C-200 (stag mission), C-201 (herb tithe), C-202; spar hint untaken 10 months -> GUIDE-112,
  QA-138, C-203. Also new: GUIDE-111 (deliver missions you are close to), ENC-008 (chance checks, DESIGN question added),
  WU-295 (bounty shot), WU-296 (inventory qi worth), C-204 (Talisman income).
- The armor hint ("Heavenforge Smithy in Fallen Star Market (10 days) sells Boar Hide Jerkin for 70 stones") stays m06-m12
  with 77-130 stones in hand: the open Qingshi-gear question covers it.
- The owner's three urgent questions (pacing, first fights, ascension), RIVAL-019 and the Qingshi-gear question are open.

## State on 2026-10-22 (planner, 20:15 UTC)
- 11 tasks landed (C-191, WU-283, WU-284, QA-130, GUIDE-101, GUIDE-102, WU-286, GUIDE-105, QA-132, GUIDE-103, C-195).
  C-186 closed without a commit (QA-130 found a sim policy bug, not a data cause). No new review (last reviewed 393b4e4).
  Live claims: GUIDE-106, WU-285, WU-287.
- 20:10 curious trace (seed 23, 12 months): "at a sect hall" while Qingshi has the Sect Recruitment Hall -> GUIDE-107;
  "Use your Spirit Herb" unused for 8 months -> GUIDE-109, C-199; duplicate practise advice -> GUIDE-108; open trial at
  70-98 in 100 never attempted by the sim -> QA-136; every fight near home is 100% from QR 7th layer -> C-197, C-198.
- Follow-ups filed: PERF-001 (NPC menus ~250 ms), QA-137 (slowest tests), QA-135 (crafter baselines after QA-130),
  WU-289 (road marker + HUD badge shots), WU-290 (--missions-shot), WU-291 (board marks the best mission).
- WU-283/284/286 skipped screenshots claiming "no display": xvfb-run works in the container; the command is now in WU-289/290.
- The owner's three urgent questions (pacing, first fights, ascension), RIVAL-019 and the Qingshi-gear question are open.

## State on 2026-10-22 (planner, 18:15 UTC)
- 17 tasks landed (GUIDE-093..100, WU-277, WU-281, WU-282, C-182, C-184, C-185, C-187, QA-131, QA-20261022-1). No new
  review since c18365f (last reviewed 275a886). Live claims: WU-284 (17:46), C-158 (17:52).
- 18:10 curious trace (seed 11, 12 months): the "Earn 440 more sect contribution" line stays 9 months while Azure Cloud
  has 7 QR missions worth 25-90 and the "missions ready" line is cut by the 5-hint limit -> GUIDE-102 (merge, name the
  best), QA-134, WU-288, C-194. QR9 idle line says "the next layer" -> GUIDE-103. Trial 0 in 100 at QR8 injured, 70 at
  QR9 healed -> QA-133 -> GUIDE-104. Odds everywhere a fight is offered: WU-286 (mission board, `UIStyle.odds_text`),
  WU-287 (bounty board, explore sites), C-189; new DESIGN question on what Appraisal then adds.
- QA-132: the unit suite takes ~11 min (fuzz file ~3.7 min); cut it without losing coverage.
- The owner's three urgent questions (pacing, first fights, ascension), RIVAL-019 and the Qingshi-gear question are open.

## State on 2026-10-22 (planner, 12:15 UTC)
- 10 tasks landed (QA-123, C-178, GUIDE-083, WU-267, GUIDE-084, WU-269, QA-122, WU-268, C-173, GUIDE-087). Review
  efde69a..157a41d (6d437be) fixed a clinic clause itself; nothing filed. Live claims: GUIDE-078 (08:40, 6h stale at
  14:40), GUIDE-085, GUIDE-086, QA-126.
- 12:10 curious trace (seed 5): the open-trial line reads "...sect hall. (it pays 6 stones a month)" -> GUIDE-089 (runs
  after GUIDE-085, same line). Internal Injury x0.7 carried for months with stones for the clinic -> GUIDE-091 (what
  waiting costs), QA-128 (does the sim heal), C-181. QA-122's stuck Array seeds -> QA-127 (sim follows the odd-jobs
  hint first; data change only if still stuck). GUIDE-088 -> GUIDE-090 (loot pays for the body manual too).
- World-ui: WU-272 (re-shoot labels after WU-269), WU-273 (--techniques-shot), WU-274 (techniques focus audit), WU-276
  (C-178 encounter shots) are ready; WU-270/271/241 wait on systems/content.
- The owner's three urgent questions (pacing, first fights, ascension), RIVAL-019 and the Qingshi-gear question are open.

## State on 2026-10-22 (planner, 10:15 UTC)
- 14 tasks landed (WU-260 (missed at 08:15), GUIDE-077, WU-264, GUIDE-082, WU-265, QA-121, WU-266, WU-258, WU-262, C-163,
  QA-119, C-172, GUIDE-081, CMB-011). Review fe1822e..efde69a (744890d) filed nothing. Live claims: GUIDE-078 (08:40),
  GUIDE-083, QA-123.
- 10:10 curious trace (seed 3, 12 months): sect trial open for 5 months with no odds -> GUIDE-085/087, C-180; practice
  hint never says what a level opens -> GUIDE-086, WU-270; ~238 stones of loot never become armor -> GUIDE-088; a
  non-spar 0% fight at QR3 -> QA-126. QA-121's Foundation gap -> QA-125 (which single lever matters). WU-262's edge
  labels -> WU-269. WU-271 shoots the new hints. C-177 and WU-267 are unblocked.
- World-ui has only 2 ready rows (WU-267, WU-269); the rest wait on this run's systems tasks.
- The owner's three urgent questions (pacing, first fights, ascension), RIVAL-019 and the Qingshi-gear question are open.

## State on 2026-10-22 (planner, 08:15 UTC)
- 12 tasks landed (GUIDE-073, GUIDE-075, C-171, GUIDE-074, GUIDE-080, GUIDE-076, QA-120, C-175, WU-257, WU-256, WU-263,
  C-170). No new review (last reviewed fe1822e). Live claims: WU-260, GUIDE-077, WU-264, GUIDE-078.
- C-163 has a stale claim branch (01:26) that the cleanup Action has not removed: it runs ~every 4h, not hourly, so
  workers may skip tasks with old branches. BACKLOG's C-163 row says to push a fresh claim.
- 08:15 curious first-hour trace (seed 8): Iron Fist stays level 1 for ~200 days although level 2 takes ~30 days of
  practice. New: GUIDE-081 (practice hint gives days), WU-267 (practise-to-next-level button), C-178 (training
  encounters), QA-123 (does the curious sim practise). Also GUIDE-082 (armor hint "fights: The" typo), GUIDE-083 (far-qi
  distance), GUIDE-084 (next sect rank's stipend), CMB-011 (enemy power_mult) -> C-177, C-179 (renown in more regions),
  WU-265/266 (WU-256/257 follow-up shots), WU-268, C-176, QA-124.
- The owner's three urgent questions (pacing, first fights, ascension), RIVAL-019 and the Qingshi-gear question are open.

## State on 2026-10-22 (planner, 04:15 UTC)
- 12 tasks landed (RV-QA-115, C-168, QA-113, WU-248, GUIDE-071, ENC-006, WU-250, QA-118, GUIDE-068, WU-249, C-157, WU-251).
  Review df910b9..147a890 fixed WU-244 itself; nothing filed (its two notes -> GUIDE-073, WU-254). Live claims: C-163 (2nd),
  GUIDE-069, GUIDE-070, QA-117.
- New gap: Qingshi sells no weapons or armor (gear is 10 days away). GUIDE-072 (nearest market in hints), WU-253 (map shows
  what each region sells), C-169 (help). Selling basic gear in Qingshi is added to the owner's C-009 question.
- CMB-010 spec'd from QA-113 (flat realm_training from Void Refinement up); QA-120 re-checks late fights after it.
- Also new: GUIDE-073 (hints quote shop prices), GUIDE-074 (empty fights list says why), C-167 spec'd, C-170, WU-252/240
  spec'd, WU-254, WU-255, QA-119.
- The owner's three urgent questions (pacing, first fights, ascension) and RIVAL-019 are still open.

## State on 2026-10-22 (planner, 02:15 UTC)
- 9 tasks landed since 00:10 (QA-112, WU-244, C-165, C-166, WU-243, GUIDE-066, GUIDE-067, WU-246, WU-247). No new review
  (last reviewed df910b9). Live claims: RV-QA-115, C-163, GUIDE-068, QA-113.
- New, first-hours "tell the player where": GUIDE-071 (where to heal), GUIDE-070 (fair fights sorted by pay, not ease),
  ENC-006 (`renown` encounter effect, C-166 Follow-up) -> C-167, C-168 (help: bought-only ingredients), WU-248 (defence tag
  text), WU-249 (repeated HUD log lines collapse), WU-250/251/252 (new encounters and hints on screen / gamepad), QA-117
  (crafter sim follows the buy hint), QA-118 (do road encounters fire).
- QA-112 Follow-up (TT lethal hunters 0% even at Peak) waits on QA-113 -> CMB-010.
- The owner's three urgent questions (pacing, first fights, ascension) and RIVAL-019 are still open.

## State on 2026-10-22 (planner, 00:10 UTC)
- 19 tasks landed since 10-17 04:10 (GUIDE-057, C-150, TT-001, WU-234, WU-237, PROF-015, QA-109, C-160, WU-238, WU-236,
  PROF-017, PROF-016, WU-239, QA-114, WU-242, C-161, GUIDE-062, GUIDE-065, C-156). Review df910b9 filed RV-QA-115 (refresh
  the stale balance baseline), on top. Live claim: QA-112.
- Refocused on the first hours: GUIDE-066 (where to buy a bought-only ingredient: Array/Talisman crafters stall without
  paper), GUIDE-068/069 (where to buy armor and a body art), WU-244 (shop marks upgrades), WU-243 (new hints fit), WU-246
  (first-hour screenshot pass at Steam Deck size), C-163 (cheaper first array), C-165 (defence help), C-166 (three early
  road encounters), QA-116 (does the curious player win at Foundation when it follows the hint). C-160's still-unwinnable
  rogue waits on QA-116's numbers. Also GUIDE-067 (GUIDE-062 follow-up), C-164 (Talisman sale cap), WU-247.
- Systems has 3 ready rows (GUIDE-066/067/068) plus 2 dependent; refill next run.
- The owner's three urgent questions (pacing, first fights, ascension) and RIVAL-019 are still open.

## State on 2026-10-17 (planner, 04:10 UTC)
- 14 tasks landed (WU-229, WU-228, QA-108, PROF-013, C-154, WU-231, WU-232, C-155, PROF-014, YEAR-011, QA-110, WU-235,
  GUIDE-060, WU-233). No new review entry (last reviewed 7144c97). Live claims: GUIDE-057 (QA-108 confirmed its trigger),
  TT-001, QA-109, C-150 (second try).
- New problem from the baseline: the curious player is mugged 35 times at 0% by the forced Roadside Rogue right after
  reaching Foundation (C-160 gates it a stage later; QA-114 diagnoses the weakness, GUIDE-065 waits on it).
- QA-110 follow-ups -> C-161 (min_stage on the Mahayana magistrate and four inheritance realm stages). C-154 found TT/Mahayana
  Peak win% far below QA-007's default -> QA-113 measures, CMB-010 applies. QA-112 = TT gates.
- Also new: PROF-015/016/017 (review notes on orders and margin text), GUIDE-062 (generic late goal ladders, after TT-001),
  WU-237 (double "the" in inheritance labels), WU-238/239/240/241/242.
- Systems has only 3 ready unclaimed rows (PROF-015/016/017) plus 3 dependent; refill next run.
- The owner's three urgent questions (pacing, first fights, ascension) and RIVAL-019 are still open.

## State on 2026-10-17 (planner, 02:10 UTC)
- 15 tasks landed (PROF-011 (missed at 00:10: the clone was shallow, run `git fetch --unshallow`), C-152, C-149, WU-227, WU-226, PROF-012, C-151, WU-225, GUIDE-059, WU-215, WU-230, C-153, MAHA-001,
  QA-20261017-1, WU-224). No new review entry (last reviewed f27406e). Live claims: WU-229, QA-108, C-150 (expiring).
- C-151 cut the quarry's iron weights (spec'd 6 made iron a money press: gatherer 3.17/day); gathered Blacksmith now 1.84/day.
- New theme "orders you can see coming": PROF-013 (lapse says what was short), PROF-014 (gathering days on an open order),
  YEAR-011 (year review counts orders), plus GUIDE-060 (scroll index, review note), C-156 (doubled Visceral Mending scroll,
  review note), C-157 (TT breakthrough pill), C-158 (TT inheritance), C-159 (help), WU-231..236. Spec'd: PROF-013, PROF-014,
  YEAR-011, GUIDE-060, WU-228, WU-231, WU-232, C-154, C-156, C-157, QA-110.
- The owner's three urgent questions (pacing, first fights, ascension) and RIVAL-019 are still open.

## State on 2026-10-17 (planner, 00:10 UTC)
- 15 tasks landed (WU-216, QA-106, WU-219, GUIDE-054, WU-221, GUIDE-055, WU-220, QA-107, WU-222, C-136, GUIDE-056, C-147, WU-223,
  PROF-010, C-148). No new review entry (last reviewed 1e438fc). Live claims: PROF-011, MAHA-001, C-150, WU-215, QA-20261017-1
  (a QA self-filed task: mass-noun plurals).
- QA-107: orders lapse because of the order (rare Iron Essence in Qingshi, an ingredient a region away), not the reward (~1.6x
  market) or the sim. New: PROF-012 (count fits gather rate, full spec), C-151 rewritten (Qingshi ore site), QA-111 re-runs orders.
- QA-106: three demonic-path hunters are forced fights at 3-31%; C-153 moves them a stage later (planner accepted QA's numbers).
- Also new: GUIDE-059 + WU-230 (plurals everywhere), GUIDE-057 (waits on QA-108), QA-109 (every craft's first year), WU-224..229,
  C-154/C-155 + TT-001 (Tribulation Transcendence content), QA-110.
- Systems has only 4 unclaimed rows (2 of them dependent); add more next run if PROF-012/GUIDE-059 land.
- The owner's three urgent questions (pacing, first fights, ascension) and RIVAL-019 are still open.

## State on 2026-10-16 (planner, 20:10 UTC)
- 15 tasks landed (YEAR-010, QA-101, WU-209/210/211/212/213, C-128, C-129, C-142, C-144, GUIDE-049, GUIDE-050, GUIDE-052,
  QA-103). No new review entry (last reviewed 5709257). Live claims: BI-001, GUIDE-051, QA-102.
- GUIDE-049 fixed QA-100's day-60 stall: a new Alchemist now ends month 6 with 262 stones (curious 69), but meditates 0% of
  days. QA-104 runs the crafter a full year (do they stall again at rank 2, how far behind is their cultivation).
- New: PROF-008 (rank-up says what it opens), PROF-009 (orders you can fill nearby), GUIDE-053, MAHA-001, WU-215..218,
  C-145..149, QA-104..106. Spec'd: PROF-008, PROF-009, GUIDE-053, WU-214, WU-218, C-146, C-145, C-143, QA-104, QA-105.
- Professions vs gathering: plain gathering (2.24/day) still beats every craft; QA-105 finds out why before anyone retunes.
- The owner's three urgent questions (pacing, first fights, ascension) and RIVAL-019 are still open.

## State on 2026-10-16 (planner, 18:10 UTC)
- 14 tasks landed (GUIDE-048, PROF-007, RIVAL-020, GUIDE-047, WU-195, PROF-004, WU-201, WU-207, WU-208, C-137, C-141, QA-094,
  QA-100, plus C-140 done by the reviewer's help fix). Review e0dd610..5709257: nothing filed; notes -> GUIDE-050/051, WU-209.
  Live claims: C-128, YEAR-010, QA-101.
- Biggest first-hours finding: QA-100's new Alchemist stops earning at ~day 60 because the herb hint fades after 5 crafts.
  GUIDE-049 (fade by rank), GUIDE-052 (orders name the missing ingredient), C-144 (a rank-1 next recipe per craft), QA-102.
- Planner call: bought-ingredient first recipes losing a little is intended (gathering + commissions are the loop).
- QA-103 bisects the curious QR9 slowdown (476 -> 577 days) found by QA-094.
- The owner's three urgent questions (pacing, first fights, ascension) and RIVAL-019 are still open.

## State on 2026-10-16 (planner, 14:10 UTC)
- 13 tasks landed (YEAR-009, C-134, QA-097, GUIDE-044, C-133, WU-202, RENOWN-007, GUIDE-042, INH-006, QA-087, WU-203, C-125,
  WU-199). No new review entry (last reviewed e673015). Live claims: WU-195 (3h old), WU-200, C-135, QA-098.
- QA-097: crafting from shop-bought ingredients loses money for 4 of 5 crafts; gathered, Alchemist/Beast Tamer/Talisman beat sect
  missions but nothing beats plain gathering (2.24/day); Array Master loses either way. New: PROF-005 (stones in material value),
  C-137 (array pays), PROF-004 unblocked and spec'd, GUIDE-047, QA-100 (a new Alchemist's first six months), QA-101.
- PROF-006 lets `min_profession` 0 mean "practises it" so C-134's first-hours choices open to a fresh Apprentice; C-138 adds the
  Beast Tamer's. RIVAL-018 + owner question RIVAL-019 (the rival runs a realm ahead from month ~12).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-16 (planner, 10:10 UTC)
- 15 tasks landed (RENOWN-006, QA-095, WU-188, C-130, WU-192, QA-086, GUIDE-038, WU-191, C-126, GUIDE-040, QA-093, WU-180,
  WU-181, INH-005, and C-122 which landed before the 08:10 plan but was still listed). Review 26efd67..9206be9: nothing filed;
  its two notes became WU-194 and WU-197. Live claims: EPI-003, WU-190, C-123, C-127, QA-094 (07:05).
- The deadly first years look fixed (QA-095: no curious seed ends early in 36 months). Seed 7 still stalls 23 months at QR7
  (QA-096 traces it).
- New theme "professions pay" from QA-093: in-game only the Doctor can "Work" (crafting professions craft instead), and four
  alchemist recipes at rank 0-1 sell for less than their herbs cost. C-131 / C-132 (data), PROF-003 + WU-195 (show the
  numbers), YEAR-008, GUIDE-042, QA-097. QA-093's integer-truncation note is unreachable in game (work is always a month).
- QA-086: a meditate-only newcomer gets up to 60 quiet days; GUIDE-041 moves "try something new" from day 180 to 60.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-16 (planner, 06:10 UTC)
- 14 tasks landed (QA-084, WU-182, C-118/119, WU-185, C-116, RENOWN-004, INH-004, QA-092, WU-183, C-103, SOUL-002, C-117,
  YEAR-006). No new review entry (last reviewed 50042bb). Live claims: GRAT-002, WU-186, QA-091; GUIDE-036 / WU-180 / WU-181
  claims (02:06-03:16) expire with the 4h cleanup.
- New: VOID-001 (spec), RENOWN-005 (spec), YEAR-007, INH-005, WU-187 (spec), WU-188, WU-189 (spec), C-121 (spec), C-122..125,
  QA-093 (spec), QA-094. Re-spec'd with numbers: C-102 (QA-084's table), C-120 (RENOWN-004 is on main).
- Worth watching: QA-084 found profession *work* pays ~3 stones a week (work_income 5-7 x (rank+1) per month) against
  12-54 for one sect mission; QA-093 measures crafting and commissions too before anyone retunes. Professions are a pillar.
- QA-091 (claimed) decides whether the deadly first years are the sim being reckless or a real balance problem; if lethal
  "Weak"-rated foes kill often, that becomes an owner question.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-16 (planner, 04:10 UTC)
- 13 tasks landed (GUIDE-037, SOUL-001, INH-003, GRAT-001, YEAR-005, WU-178/179, C-106, C-113..115, QA-089/090). Review
  ac172f8..50042bb: the reviewer reworded C-115's bitter cairn, nothing filed. Live claims: GUIDE-036, QA-084, WU-158,
  WU-180..182 (WU-158's 20:10 branch is past the 4h cleanup).
- New: RENOWN-004, INH-004, SOUL-002, YEAR-006, GRAT-002, VOID-001 (after C-118/119), WU-183..186, C-118..120, QA-091/092.
  Spec'd: RENOWN-004, INH-004, SOUL-002, YEAR-006, WU-185, C-116, C-118, QA-091.
- Biggest first-years worry: the three-curious-years baseline has 20 artifact deaths in 10 seeds x 36 months, two seeds empty
  by age 18-21, mostly Mist Wolf sect missions and a Drunk Bully rated 98-100%. QA-091 finds out whether that is the sim
  being reckless, a rating mismatch, or a real balance problem. If deaths to heavily favoured lethal foes are real volume,
  that becomes an owner question (should a "Weak" lethal foe be able to kill you?).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-16 (planner, 02:10 UTC)
- 15 tasks landed (YEAR-004, EPI-002, INH-002, NS-007, WU-171..177, C-110..112, QA-088); RIVAL-017 marked done (the reviewer's
  07e4932 already keeps the bout record per rival). Review fccc922..ac172f8: no defects. Live claims: GUIDE-036, QA-089, WU-158,
  and two RIVAL-017 claims that should stand down.
- New: SOUL-001 (spec'd), INH-003, GRAT-001, YEAR-005, GUIDE-037, WU-178..182, C-114..117, QA-090. Spec'd: SOUL-001, INH-003,
  GRAT-001, WU-178, WU-179, C-113, C-114, C-115.
- Gratitude and grudges (karma ledgers) had no UI at all; GRAT-001/WU-178/C-116 surface them.
- WU-175's "edge labels" are objects at the camera edge while scrolling; not a bug, not filed.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-16 (planner, 00:10 UTC)
- 16 tasks landed (GUIDE-032..035, RIVAL-016, EFF-004, WU-165..167, WU-169/170, C-105, C-108, C-109, QA-071, QA-083).
  Live claims: NS-007, WU-171, C-107; WU-158's 20:10 claim expires with the 4h cleanup. No new review entry (last reviewed b2343fc).
- New: YEAR-004, EPI-002, INH-002, RIVAL-017, GUIDE-036, SOUL-001, WU-172..177, C-110..113, QA-088/089. Spec'd: YEAR-004,
  EPI-002, INH-002, RIVAL-017, WU-173/174/175, C-110/111, QA-088.
- QA-083: a player who neither fights nor befriends the rival keeps a proud rival forever; left as is (proud is the default mood).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 22:10 UTC)
- 18 tasks landed (RIVAL-012/014/015, CORE-001, FOUND-007, GUIDE-031, WU-160..164, C-098..101, C-104, QA-082, QA-085).
  RIVAL-015's code landed in 911d1e3 under the subject "fixup spacing" (marker commit b2343fc). Live claims (< 2h): GUIDE-032,
  GUIDE-033, WU-158, QA-083. No new review entry since 18:04 (last reviewed 9740f37).
- New: GUIDE-034/035, RIVAL-016, EFF-004, NS-007, WU-165..167, WU-169..171, C-105..108, QA-086/087. Spec'd: GUIDE-034,
  RIVAL-016, WU-165, WU-167, C-105, C-106, QA-086. QA-085: the WU-157 boar defeat shot was staged, ratings are honest.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 18:10 UTC)
- 21 tasks landed (FOUND-004/005, GUIDE-029/030, CHOICE-003, RIVAL-009/010/011, WU-148..153, C-090/091/092/094/096,
  QA-078/079). Live claim: QA-080 (18:03). Reviewer last reviewed ea1a53f; it fixed the HUD goal banner and WU-148's stale
  line, nothing filed.
- New: FOUND-006, EFF-003, RIVAL-012/013/014, CORE-001, WU-154..159, C-098..101, QA-082/083. Spec'd: FOUND-006, EFF-003,
  RIVAL-012/013, CORE-001, WU-154/155/157, C-093/097, QA-081/082. New DESIGN question RIVAL-014 (successor rival, default built).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 16:10 UTC)
- 16 tasks landed (RIVAL-007/008, CHOICE-002, C-062/085/087/088/089, WU-144..147, QA-075/076; QA-077 answered in QA-076,
  QA-073 already met at 408 s). Live claims: GUIDE-029, GUIDE-030, FOUND-004, WU-148, C-090, QA-078 (all < 1h), QA-071 (12:16,
  expires with the 4h cleanup). Reviewer last reviewed b54040f; nothing filed, its note is WU-150.
- New: RIVAL-009/010/011, FOUND-005, CHOICE-003, WU-150..153, C-092..097, QA-079..081. Spec'd: FOUND-005, RIVAL-009,
  CHOICE-003, RIVAL-011, WU-149/150/152, C-091/092/094/096, QA-079.
- The owner's three urgent questions (pacing, first fights, ascension) are still open; F-005 note gained QA-076's result.

## State on 2026-10-15 (planner, 14:10 UTC)
- 17 tasks landed (RIVAL-005/006, FOUND-003, CHOICE-001, GUIDE-027/028, WU-132/136/137/140/141/142/143, C-065, C-083,
  QA-072, QA-074). Live claims, all < 2h: C-085, QA-071, QA-073, QA-075. Reviewer last reviewed 911fc1e; its 18th-run
  note 1 is RIVAL-007, note 2 is C-088 (now spec'd).
- Systems and world-ui had no todo left. New: RIVAL-007/008, CHOICE-002, GUIDE-029/030, FOUND-004, WU-144..149,
  C-090/091, QA-076..078. Spec'd: RIVAL-007, CHOICE-002, GUIDE-029, WU-144/145/147, C-087/088/089, QA-076/077.
- QA-072: with saving, 6 of 10 sim players afford the Foundation pill; QA-076 checks whether waiting closes the rest.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 12:10 UTC)
- 8 tasks landed (RIVAL-004, PERF-001, WU-125, WU-138, WU-139, C-082, C-086, QA-070). Live claims, all < 2h: WU-137,
  QA-074, FOUND-003, WU-140, C-065. Reviewer last reviewed 039470a; its 16th-run notes are QA-074 and WU-142 (pill price
  vs stones held; the price itself stays with the owner's pacing question).
- New: CHOICE-001 (choice needs an attribute) + C-088, GUIDE-028 (fair_fights rated only the first nearby bounty), WU-141
  (rival Look), WU-142 (stones vs pill price), WU-143 (rival map mark), C-087 (rival at Foundation), C-089 (help pages),
  QA-075 (sim takes chore fights). Spec'd: RIVAL-005/006, GUIDE-027, WU-132/136, C-083/085, QA-071.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 10:10 UTC)
- 12 tasks landed (DLG-001, GUIDE-026, FOUND-002, RIVAL-003, WU-129, WU-134, C-063, C-077, C-084, QA-066/068/069); QA-057
  closed as not needed. Live claims: WU-125 (09:46), QA-070 (10:06). Reviewer last reviewed f36edce; nothing filed.
- **Process bug found:** the container's local `main` is a stale 2026-10-09 snapshot (depth-50 shallow clone, "diverged
  50/50"), so `git pull` fails and workers read an old BACKLOG: in the last hour they claimed 7 tasks done days ago
  (GIFT-002, FEST-004, RUMOR-002, EFF-001, C-069, SECRET-003, LETTER-005). The shallow clone also hides old `[ID]` commits
  from the "not done" grep. CLAUDE.md's worker loop now starts from `origin/main` (detached) and checks the Done table.
- New: FOUND-003 spec'd (QA-066 met its condition), PERF-001 re-spec'd from QA-068's numbers, GUIDE-027 (20 vs 40
  samples), RIVAL-005/006, WU-139 (sheet hides the rival before the meeting), WU-140, QA-072 (sim buys the Foundation
  pill), QA-073 (fuzz files, suite < 420 s). RIVAL-004, WU-137, WU-138, C-086 are unblocked.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 08:10 UTC)
- 8 tasks landed (GUIDE-023/024, FOUND-001, WU-126/133/135, C-081, QA-067); C-079 closed as not needed (C-081's run measured
  both first-inheritance fights fair at layer 1). Claimed (< 5h): GUIDE-026, FOUND-002, WU-125, WU-129 (2nd claim 07:46),
  C-063, C-065, C-077, QA-068. Reviewer last reviewed 111cd0a and filed nothing; its notes became DLG-001 and QA-071.
- Local clone was shallow and looked diverged; `git fetch --unshallow` showed it was simply behind; fast-forwarded.
- New: RIVAL-003 (spec file: the named rival is never introduced, so a first meeting around day 10), RIVAL-004 (journal),
  WU-138 (rival label in the world), C-086 (first-year rival encounters); C-084 realm descriptions + WU-137 realm card;
  DLG-001 (Elder Mo practise line for any style); FOUND-003 (conditional on QA-066); C-085 (bounty guard test); QA-070
  (curious sim takes bounties), QA-071 (inheritance baseline refresh). WU-133's missing screenshot check folded into WU-132.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 06:10 UTC)
- 13 tasks landed (GUIDE-020/021, INH-001, EFF-002, MENTOR-004, RUMOR-003, WU-127/130/131, C-078/080, QA-064/065).
  Claimed (all < 4h): GUIDE-023, GUIDE-024, WU-125, WU-126, WU-129, C-063 (4th claim), C-065. Reviewer last reviewed 5329c38.
- Local main had diverged from origin again (50/50, PR-era history); reset to origin/main.
- New theme "the road to Foundation": FOUND-001 (save for the pill), FOUND-002 (risk text), WU-134 (breakthrough window,
  spec file), WU-135 (lifespan/qi gain on success), WU-133 (wider shop list), WU-136. GUIDE-026 (open chore fights in
  fair_fights, from QA-065), C-082 (attribute +1 encounters, from QA-064), C-083 help pages, QA-068 (test.sh speed, qa
  top), QA-069, PERF-001 (after QA-068). QA-066's numbers should drive the next balance tasks.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 04:10 UTC)
- 11 tasks landed (MENTOR-003, LETTER-006, REF-001, GUIDE-019b, WU-120/123/124, C-070/075, QA-044/063). Claimed (< 2h):
  GUIDE-020, GUIDE-021, INH-001, WU-126, WU-129, C-065. C-063's third claim (23:25) is an empty branch; the row is now a
  test-first one-step task. Reviewer last reviewed e922009.
- QA-063: first win ~day 14 for both sims; QA-044: pointers modest. New: MENTOR-004 spec'd, RUMOR-003, GUIDE-023/024,
  WU-130/131/132, C-080/081, QA-065/066/067. Next theme candidate: the first Foundation breakthrough (QA-066 measures it).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 02:10 UTC)
- 11 tasks landed (GUIDE-019, FEST-005, LOG-001, WU-116/117/118/119, C-072/074/076, QA-062). Claimed (all < 3h): MENTOR-003,
  LETTER-006, REF-001, WU-123, C-063 (23:25, its third claim), C-070. Reviewer (to e922009) fixed Elder Mo's line and added
  `Techniques.knows_kind`; its notes became GUIDE-019b and WU-124.
- New theme "from a style to a win": GUIDE-020 (practise hint, first goal), GUIDE-021 (spec file, journal "Fights you can
  win") + WU-125, EFF-002 (`practice_days` effect) + C-077, INH-001 (inheritance `min_stage`) + C-079 + WU-129, WU-124
  (banners wait for the combat report), WU-126/127, C-078, MENTOR-004 (after QA-044), QA-063/064.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-15 (planner, 00:10 UTC)
- 18 tasks landed since the last plan (GIFT-002, FEST-004, RUMOR-002, EFF-001, SECRET-003, LETTER-005, QI-002, MENTOR-002,
  WU-102/109/111/112/114/115, C-068/069, QA-059/060). C-071 closed (MENTOR-002 did the data change). Claimed: C-063, QA-061.
  A stale `claude/RUMOR-002-*` claim exists although RUMOR-002 is on main (the backlog still listed it); harmless.
- Reviewer (to 597d486) filed nothing; notes became WU-117 and FEST-005.
- Theme "your first fighting style": the curious player never learns a combat technique, so pointers refuse and Mist Wolf
  fights are bare (0% vs 81-99% with Iron Fist + Stone Skin). Iron Fist is 15 stones at the Wandering Merchant, but the
  only hint vanishes once Elder Mo teaches breathing. GUIDE-019 (spec file) + MENTOR-003, WU-118/119/120, C-072, QA-062.
- The owner's three urgent questions (pacing, first fights, ascension) are still open; C-009 has an update with the
  default now being built (keep enemies, surface the manual).

## State on 2026-10-09 (planner, 20:10 UTC)
- 17 tasks landed since 18:10 (LETTER-002/003b, SHOP-001, RUMOR-001, QI-001, WU-100/103/106/107/108/110, C-061/064/066/067,
  QA-048/058). Claimed: GIFT-002, FEST-004, C-068, QA-059 (all < 1h). Reviewer (to 51025b4) filed no P0; its notes became
  RUMOR-002, EFF-001, LETTER-005, QI-002, QA-061.
- QA-048: months 13-36 bring nothing new for 9/10 curious players, pointers never fire, Mist Wolf mission still the only
  killer. Found while planning: the Peach Blossom Grotto (Qingshi, QR only) opens on days 0-45, while the player is still
  a Mortal, and next in year 3; C-069 moves it to year 2 and adds a year-2 inheritance. C-063 slimmed after two expired claims.
- Local main had diverged from origin again (50/50, PR-era history); reset to origin/main.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 18:10 UTC)
- 13 tasks landed since 16:15 (DANGER-001, LETTER-003, NEWS-003, WU-095/099/101/104/105, C-058/059/060, QA-053b, QA-056).
  Claimed: FEST-003, SHOP-001, C-064, QA-048 (all < 1h). C-063's 14:27 claim never landed (expires at 18:27, then free).
- Reviewer (to 3108c18) filed no P0; its notes became LETTER-003b, GIFT-002, FEST-004, WU-106/107/108, QA-058.
- New theme "the world talks back": RUMOR-001 (spec file) + C-067, QI-001 (spec file) + C-068 + WU-109, C-066 (request
  letters), WU-110 (letters on the map), QA-059 (log-noise sim).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 16:15 UTC)
- 17 tasks landed since 14:15 (BOUNTY-002, GIFT-001, FEST-002, RENOWN-003, NEWS-002, YEAR-003, WU-088/089/091/092/093/094/
  096/097, C-051/053, QA-055). Claimed: C-063 (14:27), QA-053b (16:02). Reviewer last reviewed 7950f03 and filed nothing.
- The local clone's main had diverged from origin (an old PR-era history); the planner reset it to origin/main. Workers
  should `git fetch && git reset --hard origin/main` if `git pull` complains about divergent branches on a fresh clone.
- QA-055: the board's odds are honest; the Mist Wolf deaths were real 30-43% losses on fights rated "Even". DANGER-001
  (systems top) adds a "Risky" rating for 50-70%.
- New theme "people write, ask and celebrate with you": LETTER-003 (spec file) + WU-099, LETTER-002, SHOP-001 + WU-102,
  NEWS-003, FEST-003 (spec file) + WU-100 + C-065. World-ui ready now: WU-095, WU-101, WU-103, WU-104, WU-105. QA-056/057 added.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 14:15 UTC)
- 12 tasks landed since 12:20 (MISS-001, RENOWN-002, GUIDE-018, MAT-001, WU-081/084/086/090, C-046/050/052/055).
  QA-054 landed during the run (0 of 10 curious seeds die for good now). Claimed: WU-088 (13:17), WU-091 (14:17).
- QA-054 Follow-up: the remaining deaths are the Mist Wolf mission rated "Even" (>= 50%) but lost at 18-35%:
  QA-055 (qa top) finds why `Combat.win_chance` disagrees with the real fight. Reviewer (to 7950f03) fixed two small things, filed nothing.
- C-052 put 11 bounties in data, but `Bounties.offers` lists the first 3 eligible in data order on every board, so most
  never show: BOUNTY-002 (local and nearby first) is the systems top task, WU-092 shows distance.
- QA-052 Follow-up 1 is C-063: raise the Mist Wolf mission's `min_stage` until it is a fair fight (no enemy stat changes
  while C-009 is open). C-064 takes C-052's bounty follow-ups.
- New theme "your name opens doors": RENOWN-003 (bounty pay), NEWS-002 (greetings by title), WU-094 (renowned requests
  look special), YEAR-003 (year review counts adventures). Also WU-093 (screenshot the week's screens), WU-095 (lives on
  the HUD), WU-096 (respawn screen names the odds and the recharge price), WU-097 (festival stalls drawn in the world).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 12:20 UTC)
- 17 tasks landed since 10:15 (TRAV-006/007, LETTER-001, RENOWN-001, NEWS-001, GUIDE-017, WU-074/080/082/083/087,
  C-047/048/057, QA-032/052, QA-053 part 1). Someone fixed conflict markers TRAV-006 left in main (c49865e).
  Claimed: EXPL-003, WU-086 (< 30 min), C-046 (again, 11:27; its first claim never landed either).
  Reviewer last reviewed c1080aa and filed nothing.
- QA-052: every early curious-player death is the Mist Wolf mission retried at 18-35% right after respawning.
  MISS-001 (lost mission cools down 7 days, recorded) + WU-088 (board says so) + QA-054 (sim policy) address it.
  QA-053 parts 2-3 moved to QA-053b.
- New theme "people and places you can please": GIFT-001 + C-058 + WU-089 (gift likes/dislikes), FEST-002 + C-061
  (festival stalls), RENOWN-002 + C-062 (requests for the renowned), GUIDE-018 (recap names hunt/letter/renown),
  WU-090 (mastery on the map), WU-091 (HUD crowding with everything on), C-059 (more maps), C-060 (second deep path).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 10:15 UTC)
- 13 tasks landed since 08:15 (WE-002, GUIDE-015/016, EXPL-002, MS-005, BOUNTY-001, WU-072/076/078/079, C-045, QA-049/051).
  Claimed: TRAV-006, LETTER-001, WU-077, C-048, QA-032 (all < 1h). C-046 (05:26) and WU-074 (06:46) claims never landed;
  their rows say the claim expired. Reviewer last reviewed 4319bc4 and filed nothing.
- QA-049 skipped its part (4) (sims write saves, so test.sh + balance.sh can't run together): moved into QA-053.
- QA-041's baseline shows 2 of 10 curious players dead before month 36: QA-052 investigates, WU-086 warns before a fight
  with an empty artifact.
- New theme "being known and growing stronger shows": RENOWN-001 (spec file) + WU-084, NEWS-001, TRAV-007 (flying sword,
  after TRAV-006), EXPL-003 (region mastery), WU-082 (hunt on the HUD), GUIDE-017 + WU-083 (craftable now), C-057 (a
  secret realm that needs a map), QA-053 (bounty economics, baseline refresh), MAT-001. C-055 widened to the newest features.
- Added an open question: infamy for demonic acts in a region (RENOWN-001 only builds renown).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 08:15 UTC)
- 10 tasks landed since 06:20 (ENC-003, EXPL-001, WU-061/070/073/075, C-018/049, QA-046/050). Claimed: WE-002,
  GUIDE-015, C-046 (3h old), WU-074 (claimed before its dependency EXPL-002 exists; it may land partially). Reviewer (to
  4319bc4) fixed three small things in one commit and filed nothing.
- C-049's Bog Lily recipe scroll has no source: QA-051 adds a recipe-scroll obtainability test and fixes the gaps.
- New theme "a target and a payoff for exploring": GUIDE-016 + WU-078 (deeper paths announce themselves and are found),
  BOUNTY-001 (spec file) + WU-076 + C-052, TRAV-006 + C-051 + WU-080 (road encounters), LETTER-001 + C-053 + WU-081
  (letters from friends), WU-077 (first-hour screenshot pass at 1280x800), WU-079 (focus audit), C-055 (help pages).
- Local `main` was again diverged from origin/main (50/50); the planner worked on a branch made from origin/main.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 06:20 UTC)
- 16 tasks landed since 04:15 (REALM-002, WU-067/068/069/071, C-043/044, NS-007, QA-041/047, ITEM-002, GUIDE-014,
  SEASON-002/003, TRAV-004/005). Claimed: WU-070, QA-046, C-046. Reviewer (to e7f99aa) filed nothing.
- QA-041: from month 7 the curious sim only explores and runs missions, but its policy never crafts/travels/gifts, so
  QA-048 teaches it before we trust that. NS-007 says the first-hour section of tools/balance.sh took >35 min: QA-049.
- New theme "the long middle": ENC-003 (met encounters fade), EXPL-001/C-048 (deeper paths after N explore days),
  WE-002/C-047/WU-072 (festivals with a favor bonus), GUIDE-015/C-050 (discovery rumors), EXPL-002/WU-074 (region
  progress), MS-005, WU-073 (undiscovered mark), WU-075 (herb seasons in the inventory), C-049 (high-region seasons).
- Local `main` was a shallow clone that looked diverged; `git fetch --unshallow` fixed it (no reset needed).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 04:15 UTC)
- 14 tasks landed since the last planner run (GUIDE-012/013, RV-014, SEASON-001, TRAV-002/003, NS-006, WU-060/063/065/066, C-038/042,
  QA-039). REALM-002, WU-064 and QA-041 are claimed (~04:00). The reviewer's last run (to d098150) filed nothing.
- New theme: reward curiosity about places (GUIDE-014 unexplored roads, TRAV-005 + C-046 + WU-070 a discovery on the first
  exploration of each region, TRAV-004 sect home regions, WU-061 spec'd, QA-047 save/load check) and seasons worth noticing
  (SEASON-002 "in season now", SEASON-003 milestone, WU-067 spec'd, WU-071, C-044 spec'd). WU-068 (ChoiceMenu refit on
  resize, reviewer note), WU-069 (look at the breakthrough effect), C-045 (gear past Core Formation, NS-006 Follow-up),
  QA-045 (why the first Foundation year is so gentle, QA-039 Follow-up), QA-046 (refresh the drifted baseline).
- Local `main` had diverged from origin/main again (old PR-era history); reset to origin/main (backup branch kept locally).
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 10:10 UTC)
- 14 tasks landed since 00:15 (WU-044/045/054/059/062, C-037/039/040/041, RV-013, MENTOR-001, SPAR-001, TRAV-001, QA-043).
  GUIDE-012, QA-040 and WU-061 are claimed.
- New: RV-014 (reviewer notes: spars burn no talismans and drain no lifespan; pointers "share" only a technique the senior
  knows better), TRAV-002/003 + WU-064 + C-043 (first sight of a region, backfilled visits for old saves), ITEM-002
  (`Items.has_known_source`, QA-043 Follow-up), WU-063 (breakthrough effect), WU-065 (Deck pass), WU-066 (spar report),
  WU-067 + C-044 (seasonal herbs, after SEASON-001), C-042 (corpse refiner fight, C-037 Follow-up), QA-044 (do pointers
  and spars matter?). C-039's Follow-up (a bare player is 0% vs Foundation foes) needs no task: nobody reaches Foundation bare.
- Local `main` had diverged from origin/main again (old squash history); reset to origin/main.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-09 (planner, 00:15 UTC)
- 13 tasks landed since 22:15 (QA-029, SECT-004/005, WU-056/057/058, C-031, C-035, C-020, QA-038, RV-012, GUIDE-011,
  KARMA-001). The systems queue was empty. QA-021 is claimed (00:00).
- New theme: people you learn from (MENTOR-001 pointers, SPAR-001 spars; specs in docs/specs; UI WU-059, hints GUIDE-012,
  audit QA-040), visited regions (TRAV-001, WU-061), seasons (SEASON-001 seasonal herbs, WU-060 tint check, WU-062 season
  banner), lecture surfacing (GUIDE-013, C-041), reviewer notes as RV-013 (year review names the year that ended, "+0 qi"
  lecture line, core no longer reads src/world), C-039 (fair Foundation fights in the 3 starter regions), C-040 (rank
  `min_stage` for two HARD trials), REALM-002 (secret realm entry item), QA-041 (36-month curious sim), QA-042 (Core year sim).
- Local `main` was again unrelated to origin/main (shallow clone); reset to origin/main.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-08 (planner, 20:15 UTC)
- 18 tasks landed since 18:15 (CMB-002, WU-036/039..043, C-022/023, GUIDE-008/009, GOAL-002/003, MSG-002, REL-011, QA-020/033/036).
  CMB-003 and C-024 are claimed (~20:04 / 19:26).
- New: RV-010/RV-011/MSG-003/CMB-004/YEAR-002 from the reviewer's notes, GOAL-004 (profession goal), GUIDE-010 (new roads
  notice); WU-044 (HUD goal line), WU-045 (inventory "sells at / used in"), WU-046/047 (hit sounds, line colors after CMB-003),
  WU-048..050, WU-053; C-025 (recipes for unused beast materials), C-028 (help: fights, selling), C-029 (quiet-day lines),
  C-030 (milestones); QA-037 (combat text audit), QA-038 (shop fuzz).
- Local `main` was again unrelated to origin/main; planner worked on a branch made from origin/main.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-08 (planner, 18:15 UTC)
- 15 tasks landed since 16:20 (FH-030, CULT-001, MSG-001, STAT-002, WU-032..035, WU-037, WU-038, ECON-001b, C-016, C-019,
  C-021, QA-034). The first-hour audit's fix list is complete. CMB-002 and QA-033 are claimed (~18:05).
- New theme: fights with flavor (CMB-003, WU-043 spoils, WU-036 playback), loot worth money (C-023 beast materials,
  GUIDE-009 sell hint, WU-039 shop tabs, WU-040 sell all), goals past the first hour (GOAL-002 breakthrough odds in the
  journal, GOAL-003 mid-game goals, WU-041 days-to-next-layer on the HUD), fair gates (C-024: Foundation trials, the
  tournament_bout ring at QR1 vs a QR6 foe, vengeful_brother), MSG-002, QA-035 (economy sim monthly sect), QA-036.
- QA-029 (curious-player sim) is now the QA worker's top task: its Follow-ups should drive the next first-hour fixes.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-08 (planner, 16:20 UTC)
- 16 tasks landed since 14:15 (CMB-001, BT-001, MED-001, EXP-001, YEAR-001, GUIDE-007, WU-024/027/028/029/030/031, C-017,
  RV-009, QA-028, QA-030). The "say what an action will do" theme is complete. ECON-001b is claimed (16:09).
- A first-hour audit found: the first sect hint points a mortal at the Blood Lotus Sect (the only sect that takes mortals),
  the technique hint at a manual a newcomer can't afford, no clear first goal, no confirms on leave sect / feed artifact /
  burn-lifespan pills, the Qingshi merchant buys nothing, and raw numbers in grudge/favor/alignment messages.
- New: FH-030 (spec), CULT-001, MSG-001, STAT-002, CMB-002, GUIDE-008; WU-032 (spec), WU-033..038; C-019 (spec), C-020..022;
  QA-033, QA-034.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-08 (planner, 14:15 UTC)
- 14 tasks landed since 12:20 (GUIDE-004/005/006, RECAP-001 + WU-025, MS-004, WU-021/022/023/026, C-015, NS-002b, NS-004,
  QA-031). Systems and world-ui queues were empty again; restocked around one theme: say what an action will do before the
  player picks it (BT-001 breakthrough odds, MED-001 meditation preview, EXP-001 explore outlook, all shown via WU-027's
  ChoiceMenu `description` in WU-029/WU-030), plus WU-028 (hide HUD behind modals), YEAR-001 + WU-031 (yearly recap),
  GUIDE-007 (untried features), C-016/C-017/C-018, QA-032.
- RV-009 has a WIP branch (claimed 10:26, never landed); the row tells the next content worker to start from d814d2d.
- origin/main history was rewritten at some point: a fresh clone's local `main` can be unrelated to origin/main. Reset to
  origin/main (`git reset --hard origin/main` on a clean tree) before working.
- The owner's three urgent questions (pacing, first fights, ascension) are still open.

## State on 2026-10-08 (planner, 12:20 UTC)
- 17 tasks landed since 10:20 (RV-005b/006, ENC-002 + C-014 min_stage gating, GUIDE-003, MS-003, PROF-002, SF-002, C-013,
  QA-027, REL-005 export presets, WU-015..020). Systems and world-ui queues were empty again; restocked.
- RV-009 (gathering trips come back empty) is still unclaimed and stays the content worker's top task.
- New: C-015 (fair fights where they appear, spec; supersedes QA-007f), MS-004 (backfill veteran milestone counters),
  GUIDE-005 (outgrown cultivation method hint), CMB-001 + WU-024 (why you lost), WU-021 (screenshot every screen, spec),
  WU-022 (gamepad-readable disabled reasons), WU-023 (NPC labels vs places), GUIDE-004/006, RECAP-001 + WU-025, WU-026
  (text size), REL-011 (Steam upload prep), QA-030 (mid-game fuzz), QA-031 (save round-trip soak).
- Workers can now run fast: keep >= 6 per role. The owner's three urgent questions (pacing, first fights, ascension) are
  still open.

## State on 2026-10-08 (planner, 10:20 UTC)
- 21 tasks landed since 06:15 (RV-001/004/005/007, PROF-001 + WU-013 commissions, C-011 errands, C-012, LW-002c, ART-008,
  WE-001, WU-010..014, NS-005, QA-024..026, QA-007g, ECON-001). Systems and world-ui queues had run dry; restocked.
- New: ENC-002 (encounter `min_stage`, sim measures missions at their real gate) -> C-014 (gate the 0-14% Qi Refining
  cliff); GUIDE-003 (journal Opportunities + Errands, spec), RV-005b (herb bonus no longer blocks the realm pill), SF-002,
  PROF-002, MS-003; WU-015 (journal on the gamepad's left trigger), WU-016..020; QA-027 (sim covers realm/inheritance/
  event foes), QA-028, QA-029 (a "curious player" first-hour sim); C-013 help pages, ECON-001b, NS-007.
- RV-009 (gathering trips come back empty ~50-88%) is the content worker's top task.

## State on 2026-10-08 (planner, 06:15 UTC)
- 20 tasks landed since 04:15 (journal, milestones UI/progress, epilogue, music, title art, sect clashes, NS-003 region,
  RV-002/RV-003...). Reviewer fixes RV-001, RV-004..RV-007 are on top.
- New "playable and fun" group: PROF-001 (crafting commissions, spec in docs/specs/PROF-001.md) + WU-013 (its UI), C-011
  (favor errands in named NPCs' dialogue), C-012 (workshops in 3 more regions, beast tide defence), LW-002c (sect call
  deadline), ART-008 (appraisal shows win %), WE-001, WU-010..014, QA-026.
- RV-008 done: .github/workflows/cleanup-claims.yml is on main (hourly), the script only deletes stale *claim* branches, and
  workers rebase with `--force-rebase` so empty claim commits stop landing.
- New open questions in DESIGN.md: (RV-005) one breakthrough pill per attempt, (PROF-001) lapsed commissions.

## State on 2026-10-08 (planner, 04:15 UTC)
- 13 more tasks landed (FH-024/025, WU-001..003, STAT-001, GOAL-001, REL-007, REL-009, QA-019, NS-001/002, LW-003b). The
  reviewer's last reviewed commit is 1cf2753, so these are not reviewed yet.
- New: GUIDE-001 + WU-007 (journal, spec in docs/specs/GUIDE-001.md), SECT-003 (duty reminders), FH-026 (rank-1 rogue
  missions were Deadly through Qi Refining), WU-009 (no arrival card over the respawn screen), EPI-001 + WU-004 (epilogue),
  MS-002 (milestone progress), REL-010 (save on Steam Deck suspend), NS-002b/NS-006 (late content), QA-025.
- The cloud clone's local `main` can be an unrelated shallow history; work from `origin/main` (e.g. a local branch made from
  it) and push `HEAD:main`.

## State on 2026-10-08 (planner, 02:30 UTC)
- 19 tasks landed in two and a half hours (all FH-* first-hour tasks, REL-001..004, LW-002 part 1, LW-003, QA-016, QA-018).
  Workers are fast: keep every role stocked with ~6 ready tasks and spec the top ones.
- New task groups: FH-024/025 (newcomer-safe missions, explore for a week), STAT-001 + GOAL-001 + REL-009 (life record,
  milestones, Steam platform stub), REL-007 (crash-safe saves), WU-001..008 (save toast, sect standings, arrival card,
  epilogue, joinable-event markers, milestones UI, journal, title art), QA-019..024.
- Claim branches are not being deleted after landing (remote branch deletion is refused by the agents' permissions). A
  `claude/<id>-*` branch for a task in Done is not a claim. Only the owner can clean them up.

## State on 2026-10-07 (planner, 23:30 UTC)
- BACKLOG.md was rebuilt: 242 finished rows moved to docs/BACKLOG_DONE.md; new task groups FH-* (first hour), REL-* (Steam
  basics: autosave, final death, audio, credits, export), NS-* (content past Core Formation), QA-016..020. Specs in docs/specs/.
- Audits found the first hour's HUD hint only says "gather qi", the Qingshi workshop has no ingredients, lethal 15-50% fights are
  forced, and content stops at Core Formation. The owner's three most urgent questions are at the top of DESIGN.md's open list.

## State on 2026-10-07 (evening)
- **New team design:** an Opus planner, an Opus reviewer and six Sonnet workers. Workers land straight on main and there are no
  PRs. See docs/AGENTS.md. The old PR/integrator flow piled up ~200 PRs that the owner merged by hand.
- main is green (890 tests). Fixed: the load screen logged an engine error whenever a save existed (UIStyle.button connected an
  empty Callable). Cloud runners have no saves, so the tests missed it; test_load_screen_with_saves.gd now covers it.
- Workers must not edit BACKLOG.md or CHANGELOG.md; the planner keeps them in sync from `[ID]` commit subjects.
- docs/REVIEW.md tracks the last commit the reviewer checked.

## State on 2026-10-04 (second session, in progress)
- **main is green** (`tools/test.sh`: 823 tests, ALL CHECKS PASSED). PRs #159-#184 are merged (one task per PR, squash-merged). No open PRs.
- Done this session: G-005d, W-004g/h, QA-007e, G-008f, ART-005b, G-006b, BODY-001c, FAM-005d, G-011b/c, AUC-001b, UI-010b, DEM-001, LW-001/LW-001b, UI-008b, UI-009b, C-009, C-010, RIV-002/003, W-006b/c, VIS-004/005, W-005e, FAM-004c, FAM-008b, FAM-006b/c, FAM-007d.
- Next good tasks: FAM-009d, FAM-010, FAM-011, FAM-013b, G-006c, W-005c/f, ART-003b/c/d, BEAST-001b/c/d, UI-002b, UI-003c, QA-014.
- New since the last handoff: sect ranks need trial fights (every rank above the first), world events roll monthly, the player has a named rival (CharacterData.rival), grudge holders ambush on the road, devouring after beating a `cultivator`-tagged enemy, an `inheritance` and an `auction` place type.

## Waiting on the owner (don't decide these yourself)
- **C-009, the first fights**: a newcomer with a starter technique and an iron sword beats a Mist Wolf ~4% of the time (QA-007d realm_training). See the DESIGN.md open question.
- **F-005d, cultivation pacing**: a sensible player reaches Core Formation at age ~20, so lifespan and pills barely matter. See the DESIGN.md open question. `tests/sim/simulate_life.gd -- 20 1.0 1 real` shows it.
- **QA-007g / QA-007f, enemy tuning**: several foes sit far from the 60-85% win-rate target at their own realm. Run `tests/sim/simulate_combat.gd` before and after changing anything.

## Tools added this session
- `TEST_ONLY=<substring> tools/godot.sh --headless --path . -s res://tests/run_tests.gd` runs one test file.
- The runner reseeds `GameState.rng` per test. `TEST_SEED_SALT=x` changes the seeds, so a test that fails under some salt is flaky; fix it rather than the seed.
- `FUZZ_LOG=1 TEST_ONLY=fuzz ...` prints every option the interactable fuzz invokes and every message posted. Grep the messages for odd wording.
- `xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd` saves a PNG of every region (software GL works in the cloud container), so art and layout can be checked by eye.
- Same command with `-s res://tests/sim/screenshot_screens.gd` saves a PNG of every HUD screen for a mid-game character (`user://screenshots/screens/`), to eyeball layout at 1280x800 (WU-021).
- `tools/balance.sh` (about 5 minutes) runs the first-hour (seeds 1-10), combat and economy sims with fixed seeds and rewrites `docs/balance_baseline.txt`; `tools/balance.sh --check` diffs a fresh run against it and exits 1 on any change. Not part of test.sh: after tuning data/*.json, re-run it and commit the new baseline with your change.
- New guard tests: `test_interactable_fuzz.gd` (every menu option in every region), `test_data_references.gd` (broken ids, unset flags), `test_steam_deck_layout.gd` (screens fit 1280x800), and a no-shared-key-or-button test in `test_help_screen.gd`.

## Lessons from this session
- After squash-merging a PR from the session branch, reset the branch to origin/main before the next task (`git fetch origin main && git checkout -B <branch> origin/main`), or the next PR conflicts with the squashed copy of the old commits.
- `tools/test.sh | tail` hides the exit status; check for `ALL CHECKS PASSED` before committing.

## Lessons from merging many agent PRs at once
- Nearly every PR conflicts on `docs/BACKLOG.md` and `docs/CHANGELOG.md`. Merge main into the PR branch, never rebase. Keep both sides' rows and lines, and check for **duplicate task ids** (agents often reuse an id; rename the newer one).
- After merging, rerun the full checks. Typical breakages were tests made stale by a newer rule (clans need an abode seat, tougher enemies since QA-007d, the intro story event at session start, choice encounters must set their `blocked_by_flag` on every choice) and two places placed at the same map position.

## First-hour screenshot look (WU-278, 2026-10-22, 1280x800 and 1280x720)

WU-278: labels now draw from a child `_label_node` (z_index 10) and `spread_labels` runs over places and NPCs together. hud_arrival at 1280x800: "Sect Recruitment Hall" is whole (no longer behind the workshop). Still overlapping: "Founder's Old Well" and "Dongfang Beichen" at the right screen edge, because the draw-time screen clamp (WU-269) shifts a label after the world-space spread. Fixing it needs a screen-space spread pass.

## First-hour screenshot look (WU-262, 2026-10-22, 1280x800 and 1280x720)

WU-272 (2026-10-22): re-ran `screenshot_first_hour.gd` at 1280x800 and 1280x720 under xvfb-run and opened hud_arrival at both. WU-269's clamp works: "Founder's Old Well", "Spirit Spring (2x qi)", "Sect Recruitment Hall" and "Hunters' Bounty Board" are all inside the screen at both sizes (the clamp is not at fault; no code change). Two cosmetic leftovers at 1280x800 only, both from labels that sit on world objects at the screen edge:
- "Founder's Old Well" and the NPC label "Xiong Muxue" overlap (the draw-time clamp moves a label after `spread_labels` separated them).
- "Sect Recruitment Hall": its first word "Sect " is hidden behind the Village Workshop building, which is drawn after the hall; the label reads "Recruitment Hall".
Fixing either needs a label pass in the world (draw labels on a top layer and spread them after clamping), not a change to `clamp_label_left`.
Re-ran `screenshot_first_hour.gd` on main and opened all 8 PNGs at both sizes. Nothing clipped inside any window.
- Script bug fixed: `CombatReport.close()` refuses while playback runs, so the combat report stayed open and covered the journal, inventory and sheet shots; the shot now calls `skip()` first.
- Edge labels: in hud_arrival at 1280x800 "Founder's Old..." and "Sect Recruitmen..." are still cut at the right edge (objects at the screen edge); at 1280x720 (and after the player moves) they are whole. "Hunters' Bounty Board" is whole at both sizes. No world change made.

## First-hour screenshot look (WU-175, 2026-10-16, 1280x800)
Looked at all 8 PNGs from `screenshot_first_hour.gd` against WU-157's list. Nothing clipped inside any window; no layout bug fixed in this pass.
- Edge labels ("Founder's Old...", "Sect Recruitmen..." cut at the right edge; "Hunters' Bo..." behind the HUD panel): still there (labels sit on world objects that are themselves at the screen edge; needs a camera/world-layout call).
- Goal / hint repeat: fixed (Goal says Elder Mo; hints now Iron Fist manual and Headman Zhou chores).
- "Wandering Merchant" label under the player sprite and the interact prompt: still there (WU-176).
- `combat_report` "Fair fight: Wild Boar (Weak 98)" next to a 2-round defeat: still there (the script stages the fight; not a real boar fight).
- `explore_menu` header reading as an option: fixed (separator under the title, WU-161).
- Sheet / journal "Next steps": fixed (3 hints plus "More in the Journal (J)"); the journal still lists all 7.

## Village look (QA-186)
Viewed at 1280x800 under xvfb: `--field` (field plot, fence, labels), `--season=Autumn` hud_arrival (orange/red trees, leaf-strewn ground, seasonal chip in the HUD card) and the `--season=Spring` shop shot (WU-415: seasonal price tag, quantity row with `-10 < x1 > +10 Max`, category tabs). Nothing clipped or overlapping, no layout changes. Not viewed: the WU-413 invited-friend chip and the field menu with tool icons (no screenshot flag shows them; a `--companion` flag is still needed). Village sim `-- 10 12 --village` (10 seeds): fishing 527 stones over 480 days = ~1.10 stones/day (C-279 measured ~1.43; the later trophy/weather changes shifted it), field 151 stones vs rent 159 (net -8), 38 harvests, 37 quarrels.

## Shot pass (QA-203), partial
Fixed in `screenshot_first_hour.gd`: `--hud-panel` crop now scales by window/viewport ratio (viewed at 1280x720: whole panel, no clipping); multi-region `--region=a,b` clears the log per region (viewed qingshi_village,misty_forest at 1280x720: only that region's lines). Misty Forest arrival shot: no clipping or overlap. Not yet viewed: --season-board, --regular, calendar months, --festival, --contest, --season=Winter, --critters, --lesson flag, GFX-096 crop shots.

## Hints cost measured (PERF-032)
`quiet_stretches.gd -- 1 1095 --profile --hints-only` (seed 1, 1095 days), ms per seed:
- 3f34bcb (before PERF-029): 9538 total; hints 3252, fair_fights 2179, hud_goal_text 426, make_friend_hint 3; 779 full win-chance ratings.
- origin/main 42442e9 (after PERF-029 and later): 7541 total; hints 2535, fair_fights 1396, hud_goal_text 284, make_friend_hint 7; 214 ratings.
Hints are 2.5 s per long seed, under the 5 s bar, so no cache was added. Top remaining: hints (2.5 s), fair_fights (1.4 s).

## WU-662 shot pass (world-ui worker, 2026-11-28)
Opened at 1280x720 (800 run of the lecture-day shot exited 134 after its shots, environmental): member_azure_cloud_sect.png, hud_arrival.png, journal.png (Azure Peak), region_qingshi_village.png, region_fallen_star_market.png.
Fine: Qingshi right-edge labels whole; Cloud-Stair Pedlar label clears the Next steps card; jade marker hidden while standing at the hall (by design).
Small nits not fixed: "Hunter Ma (Village Hunter)" label dimmed under the player at spawn; "Cloud-Piercing Grotto (abode)" label partly covered by seated lecture figures; Fallen Star "Pavilion Clerk" and "Sect Envoy Hall" labels overlapped by NPC sprites.
Not checked: the journal's other pages at 1280x720, the jade marker away from the hall.
