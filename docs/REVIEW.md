# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: c64c5d11

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-29 (reviewer, 2nd run): reviewed 2e6cc7d1..bfb12274 (SIM-367, GFX-548, WU-837 were in the last [PLAN]; new:
  WU-835, C-584, SIM-381, WU-838, WU-839; [PLAN]/[REVIEW] skipped). Main green, 6442 passed. No BACKLOG/CHANGELOG edits
  by workers; no new binary assets; no SAVE_VERSION change.
  - Checked: C-584's 11 ridge tell_ rumours: every blocked_by_flag is the encounter's own once-flag and the realm gates
    match. SIM-381's expected_hp_left shares win_chance's key, so a rated fight costs no extra sims; all three rating
    paths store hp. WU-839 hides other-sect Join rows for members only; the treasury row opens MissionBoard.open("shop").
    WU-835's hold_at is a test/screenshot hook only; blow() resets the hold.
  - Fixed: SIM-381's _hp_cache was only cleared in _store_rating, so a run of bounded-rating misses (_remember_miss
    clears _chance_cache) let it grow past CHANCE_CACHE_MAX; _remember_miss clears it too.
  - Notes (not filed): SIM-381 did not run tools/balance.sh (its Follow-up; the hints sim reads 'Easy fight' lines, so
    the planner should schedule a --check). The encounter window's fight choices use odds_wording without the cost
    clause (only odds_text gets it). SectHall.shop_options() is now unused by get_options(). The C-584 rumours for
    seasonal happenings are not season-gated (same as the older forest tell_ rumours). Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-29 (reviewer, 3rd run): reviewed bfb12274..c596c260 (SIM-382, GFX-550, GFX-549, GFX-551, SIM-383, WU-842,
  WU-841, C-594; [PLAN]/[REVIEW] skipped). Main green, 6454 passed after the fix. No BACKLOG/CHANGELOG edits by workers; no new binary
  assets (GFX-550 remaps existing pack sprites); no SAVE_VERSION change.
  - Checked: WU-841's odds_label_for is used by the card, odds_wording, encounter choices (new 'cost' key) and the board
    row; fair_fight_prefix applies the same rule; Deadly fights sort after doable non-fight missions. SIM-383 never shows
    debug lines and never a card of only the count line; nothing matched the old GOT_AWAY text. GFX-549's pill keeps the
    full label as a tooltip. WU-842's reasons are static strings. SIM-382 is sim-only.
  - Fixed: Rumors.eligible ignored `max_realm` (undocumented, unvalidated), so 23 rumours (C-594's six and older seasonal
    tell_ ones) kept telling a Foundation player about Qi Refining happenings they can never meet, and C-594's three
    rogue_only happenings ("Loose cultivators charge for work") were told to sect disciples. Rumours now honour
    `max_realm` and a new `rogue_only` (documented in the rumors _doc, validated); the three loose_ rumours carry it. Tests.
  - Notes (not filed): GFX-551's hints are picked when the screen is built, not refreshed on a device switch. GFX-549's
    unellipsised name can widen the card (its follow-up: render). C-594's rumours ignore the encounters' min_stage 3.
    Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-29 (reviewer, 4th run): reviewed c596c260..70163b7f (SIM-365-partial, WU-840, GFX-552, SIM-373, SIM-386, SIM-385,
  GFX-553; [PLAN]/[REVIEW] skipped). Main green, 6458 passed. No BACKLOG/CHANGELOG edits by workers; no new binary assets;
  no SAVE_VERSION change.
  - Checked: SIM-386's three Blood Lotus rumours are blocked by their encounters' own once-flags (each choice sets it) and
    share the encounters' sect/region/realm gates; min_stage only applies inside min_realm, as for encounters, and is
    validated to need one. SIM-385's two-realm gap only touches explore/roamer kinds (trial, mission, deed, bounty, rival
    lines keep rating weaker foes) and every enemy has a realm. SIM-373's court skip only drops a past-the-bar person no
    station fits, so the next courtable person is named instead. GFX-553: build_scene skips the code rock only when both
    pack figure and pack foreground exist; every sprite/foreground fallback combination still paints a figure.
  - Fixed: nothing.
  - Notes (not filed): SIM-373 and SIM-385 did not run tools/balance.sh / quiet_stretches (hint-only; SIM-373 reports the
    baseline already drifts in untouched sections, so the planner should schedule a refresh). The Blood Lotus rumours have
    no min_realm (the encounters need Qi Refining; a sect member is at least that in practice). The title motes still rise
    from figure_top() (the code figure's head) in sprite mode; the render looked right. Renders not re-viewed by me.
  - Filed: nothing.
- 2026-12-30 (reviewer): reviewed 70163b7f..d0aad61a (QA-324, SIM-365, WU-844, WU-843, C-593, SIM-372, GFX-554, SIM-389,
  GFX-555, WU-847, SIM-388, WU-846; [PLAN]/[REVIEW] skipped). Main green; 6470 passed after my fix. No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (GFX-554's pad glyphs and WU-843's IconHeart are files of the listed CC0 Ninja
  Adventure pack); no SAVE_VERSION change.
  - Checked: WU-846's Esc/B during the FX skips and stays on the outcome, Continue closes; a death closes the window via
    _close_screens before the outcome shows, a refusal/tribulation still closes at once. WU-844's log hide is re-evaluated
    in _update_modal on time-skip open/close. GFX-554's hint_label connects controls_changed only while in the tree.
    SIM-388 keeps an accepted "Your hunt". SIM-372 only fires for a profession with no recipe in the data.
  - Fixed: WU-843's reward_icon marked any favour line containing "lose" as a loss, so "grows closer" / "a close friend"
    rows got the dimmed heart; now a whole-word lose/lost (plus "(-" and "less of you"); test added.
  - Notes (not filed): after WU-846 the player reads the result in the window, presses Continue, then the HUD still opens
    the realm card (success) or the GFX-260 failed-gate card with the same qi-lost/injury lines: a double result card;
    whether to drop the failed-gate card when the window showed it is the planner's call. GFX-554 draws pad glyphs at 2x
    (about 32x30) inside a 28 px key bar; overflow unverified. Most renders (WU-846 07b/07c, WU-843/847 hearts, GFX-555,
    GFX-554) were left unopened by their workers and not re-viewed by me. SIM-389 missed its 3-of-5 target (seed traces in
    its Follow-ups); SIM-365/389 change sim actions with no balance --check yet (QA-323 owns it).
  - Filed: nothing.
- 2026-12-30 (reviewer, 2nd run): reviewed d0aad61a..c64c5d11 (C-596, WU-845, SIM-368, SIM-391, QA-325, WU-848, GFX-557,
  SIM-384, SIM-395, C-597, WU-849, QA-326; [PLAN]/[REVIEW] skipped). Main green, 6484 passed. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change.
  - Checked: WU-849: the HUD's _on_breakthrough waits on the window's `closed` while attempting, so outcome_was_shown is set
    before it is read and consumed; refusals and tribulations still close at once and keep the card/banner. SIM-395: no
    caller passes carries_hp yet, so a costly Easy fight now always reads Easy (planner default); trial lines bypass the
    Easy/Fair prefix in fight_text, _short_fight and the HUD fair_fight_line. SIM-391: Rumors.lines passes the world day,
    so the season filter applies in game; validation rejects unknown/empty seasons. C-596's three foes are Foundation
    enemies (elk stage 0, ghost and chieftain stage 2, matching the min_stage 2 gates). C-597: Sun's max_price 150 holds;
    the Apothecary rect clears every other Qingshi place. WU-848: _finish() refits the log after a skip.
  - Notes (not filed): SIM-395 and SIM-384 did not run/refresh tools/balance.sh (SIM-384 reports a diff it left for QA-323).
    C-597's Apothecary stocks every dear untagged item (up to 7,000,000-stone Void pills) in the starting village, as Sun
    did before (worker follow-up). "Apothecary Hu" shares the surname with Widow Hu and Porters' Foreman Hu in Qingshi
    (cosmetic). WU-845's main_menu shot shows a grey strip at the bottom (worker follow-up). Renders not re-viewed by me.
  - Filed: nothing.
