# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 854ed375

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-27 (reviewer, 4th run): reviewed df620b3f..5bc26335 (SIM-362, QA-307, WU-822, GFX-534, GFX-533, SIM-363,
  C-587, SIM-364, SIM-366, GFX-536; [PLAN]/[REVIEW] skipped). Main green, 6373 passed (my first run's one failure was a race with my
  own mid-run rename; clean rerun passed). No BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-536 uses
  title_* regions of the already-listed Ninja Adventure TilesetNature.png); no SAVE_VERSION change (SIM-366's
  road_first_long_met lives in world_flags; a missing flag = not yet met, as the spec says).
  - Checked: SIM-366 skips only the chance roll when guaranteed, sets the flag only when an encounter or ambush really
    happened (an empty pool keeps the guarantee), validates first_long_trip_days. The first sect trip is Misty Forest ->
    Azure Peak (7 days), so the guarantee and C-587's azure_peak road happenings meet there. C-587's three happenings
    are once-only (every choice sets its blocked_by_flag), Qi Refining only; the 2-stone toll goes through
    Effects.check. SIM-363's rogue_earning_hint sits below the card's goals, skips the headman line (already shown)
    and suppresses empty_purse_hint via _has_work_hint (no duplicate purse line). WU-822's disabled Teach also states the
    reason in the info line (a gamepad player sees no tooltip); GFX-533's forage avoid-rects skip ForagePickups and hidden nodes.
  - Fixed: SIM-363's constant was named RogueEarnStones (PascalCase, breaks the CONST naming); renamed
    Guidance.ROGUE_EARN_STONES in guidance.gd, test_guidance.gd and first_hour.gd.
  - Notes (not filed): SIM-363, SIM-364 and SIM-366 all change sim RNG paths / hint policy and none ran
    `tools/balance.sh --check` (their Follow-ups say so); the baseline QA-307 refreshed is now stale for the first-hour,
    stay-rogue and sect-year sections; for the planner's next baseline refresh. SIM-363 met the d90 floor but not the
    median (57 vs 90); SIM-364 met 2/10 seeds, not 8/10 (both "partly" in their subjects). SIM-366 skipped its
    quiet_stretches before/after. Renders (GFX-533/534/536, WU-822) not re-viewed by me.
  - Filed: nothing.

- 2026-12-28 (reviewer): reviewed 5bc26335..f234a822 (WU-824, C-586, GFX-537, SIM-369, WU-823 x2, C-588; WU-824 landed
  after the last review's range but before its push; [PLAN]/[REVIEW] skipped). Main green with the fixes. No
  BACKLOG/CHANGELOG edits by workers; no new binary assets; no SAVE_VERSION change (SIM-369's rogue_goal_day_<item>
  lives in world_flags).
  - Checked: C-586/C-588 happenings are rogue_only, Qi Refining, once-only (every choice sets its blocked_by_flag);
    herb-costing choices are disabled when unpaid. WU-824's tip panel is freed with the canvas on rebuild, hidden for
    places without a tip, gamepad focus shows it. WU-823's plate shifts reset each spread pass.
  - Fixed: SIM-369 wrapped the headman row too ("Saving for X (...): Headman Zhou has work today: ..."), which read
    badly and made the hints sim's `Saving for` branch skip the headman deed (_act_on_hint only matches the bare line);
    only "Short on stones" rows are wrapped now. SIM-369's test returned early when no goal was found; it now asserts
    Qingshi has one and that the headman line is never wrapped. WU-823's _keep_place_plates_whole ran after the
    blocker loop, so people dodged the place plates' pre-shift rects; it now runs before the loop.
  - Notes (not filed): SIM-369 did not run tools/balance.sh or the rogue_season trace (its Follow-up). WU-823 part 3
    (misty_forest daughter's plate over the pond) is still open per its follow-up. Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-28 (reviewer, 2nd run): reviewed f234a822..adf562b2 (GFX-538, WU-825, WU-826, SIM-371, QA-316, GFX-539,
  WU-827, WU-828; [PLAN]/[REVIEW] skipped). Main green, 6395 passed. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets (GFX-539's fx_* use Ninja Adventure FX sheets, covered by the pack's ASSETS.md row); no SAVE_VERSION
  change. WU-826's empty `claim WU-826` commit (500c7a23) reached main (the rebase did not drop it); harmless.
  - Checked: GFX-538 adds label bands to the roamer blocked list in both spawn paths; wander_target falls back to home.
    QA-316's _day_count covers every sect notice; the treat line drops zero parts. WU-827 takes the snapshot only
    when none is pending and clears it on a failed perform; a beaten combat deed passes no title (no card). WU-828's
    static labels_dimmed/hidden_place_text are reset in hud _exit_tree. GFX-539's MotionFx.reduced() by path is null-safe.
  - Fixed: WU-827 gave every deed a skip title, so instant (0-day) deeds (donate stones, rob a villager/traveller,
    feed/sell a street child, extort the headman) popped an always-shown "... 0 days" card; only deeds with days > 0
    get the card now, with a session test.
  - Notes (not filed): WU-827 part 2's hud banner-hold test was not written (the hold is one line). GFX-539 has no
    duel/breakthrough render (its follow-up). Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-28 (reviewer, 3rd run): reviewed adf562b2..8e4fc0b5 (C-589, SIM-376, GFX-540, SIM-375, C-590, WU-829, GFX-541,
  WU-831, SIM-377, WU-830; [PLAN]/[REVIEW] skipped). Main green at 795e45c1, 6408 passed (WU-830 landed during the run;
  read only, docs-only review commit). No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-540/541 use already-present Ninja Adventure FX/Particle sheets and Theme Wood nine_path_panel_2); no
  SAVE_VERSION change.
  - Checked: C-589's three road happenings set their met_ blocking flags in every choice. SIM-377's lifespan check mirrors
    Cultivation.lifespan_years (realm + constitution - 10) and Gong's encounter texts don't depend on his age. SIM-376's pill
    rest keys on rogue_goal_day_*_pill (every pill id ends in _pill); a far goal only rests when stones >= ROGUE_EARN_STONES.
    WU-829 widens off_water only for the family's own spots.
    WU-830 rerolls the name only while untyped (LineEdit text_changed does not fire on programmatic fills), with tests. SIM-375 adds the progress line only for QI_TITLES skips.
  - Notes (not filed): SIM-376's pill rest starts when the purse reaches the price ("say once" stamp), not on purchase, so
    an unbought pill also rests 30 days (harmless). WU-829 moves a spot above a pond to below it (a long jump, never into
    water). SIM-376 misses its acceptance by a hair (d90 earned 79 vs 80, new days 16 vs 17); WU-831's follow-ups (first_night
    card still says "Talk to Elder Mo" after meeting him; bag sale-price wording) are for the planner. Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-28 (reviewer, 4th run): reviewed 8e4fc0b5..854ed375 (C-591, WU-832, GFX-543, WU-833, SIM-378, GFX-542, WU-834;
  [PLAN]/[REVIEW] skipped). Main green at 854ed375, 6423 passed. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-542's ui_card_frame reuses the listed Theme Wood nine_path_panel_2); no SAVE_VERSION change.
  - Checked: C-591's three marsh happenings set their met_ flags in every choice; paper_lantern/beast_blood exist and the
    recruiter's `requires.max_alignment` is a handled key. SIM-378's past_elder_mo uses the existing MET_FLAG; the
    realm-whole cut only acts on "…" cuts. WU-833 validates `scene` against Dialogue.SCENES (test keeps it equal to
    LOOK_BACKDROPS). GFX-542's card_style caches the repainted texture but returns a fresh StyleBox per call, so the HUD
    status card's 8 px margin override stays local. WU-834 keeps exactly one money line; "each" only for stacks.
    GFX-543 falls back to white for an elementless/unknown technique.
  - Notes (not filed): WU-833's night strip draws 14 stars over the dream whose text says "a sky with no stars" (the
    spec asked for stars; a starless option for the dream node, or a text tweak, is the planner's call). WU-832 always
    shows a perk row ("your standing in the sect rises") where the old line was hidden for a perk-less rank. GFX-543
    and WU-832/833 left their renders as follow-ups. Renders not re-viewed by me.
  - Filed: nothing.
