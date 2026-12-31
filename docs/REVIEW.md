# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: d991d79b

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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
- 2026-12-30 (reviewer, 3rd run): reviewed c64c5d11..27e3c9c2 (GFX-559, SIM-387, WU-851 were in the last [PLAN]; new:
  GFX-558, SIM-396, WU-852, WU-853, SIM-390, C-600; [PLAN]/[REVIEW] skipped). Main green, 6504 passed. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets; no SAVE_VERSION change (combat_tactic loads as steady by default).
  - Checked: SIM-396's tactic multiplies Combat.stats last, so rating_key (built from stats) splits the win-chance cache
    by tactic with no new key part; steady is validated at 1.0, so default fights and the baseline do not move;
    win_chance_with restores the tactic. WU-851/852's short plan always keeps the opening and last three lines, so
    every collapsed run ends in a kept line that carries its summary; "Full log" resets _short. GFX-558's chip glyph is
    rebuilt on every _refresh_key_hints (target change, device switch). GFX-559 keeps far-hidden plates in the
    declutter layout; exits always show. C-600's rename leaves no "Apothecary Hu" in data/src/tests; Cui is a
    names.json surname. WU-853 is a harness + test change only.
  - Notes (not filed): SIM-387's rogue_bounty_hint runs win_chance per posting until one rates (cached). SIM-390/SIM-387 changed card lines without a
    balance --check (their Follow-ups; the planner should schedule one). best_tactic has no caller yet (WU-855).
    Renders (GFX-558/559 shots, WU-851/852/853 walkthrough 12-14) not re-viewed by me.
  - Fixed: nothing. Filed: nothing.
- 2026-12-30 (reviewer, 4th run): reviewed 27e3c9c2..7897caa5 (SIM-394, WU-854, SIM-397, WU-850, GFX-560, SIM-398, C-599,
  SIM-400, WU-856, SIM-401, WU-855; [PLAN]/[REVIEW] skipped). Main green, 6524 passed (+1 test of mine). No BACKLOG/CHANGELOG
  edits by workers; no new binary assets (GFX-560 maps two TilesetTemple tiles of the listed Ninja Adventure pack); no
  SAVE_VERSION change.
  - Checked: SIM-397's tactic clause goes on one line per card; fair_fights' memo key holds c.to_dict(), so a tactic
    change re-rates. SIM-398's styles are validated (multipliers, counter id, enemy style id) and no foe has one yet, so
    the baseline does not move. WU-855's encounter row re-runs open() (children queue_freed, not freed, inside the
    pressed callback) and stays out of choice_buttons(); the sheet button is in the focusable action row. WU-854's
    fold row hides Take (no mission selected) and never folds the sect's call. SIM-401's Text.they/third read "they
    are" for unknown genders. SIM-400's other Deeds.available callers in guidance/earnings all gate on Deeds.check, which
    refuses a missing profession.
  - Fixed: SIM-400 hid profession-gated deeds only in Deeds.options (place menus); a named villager's errand menu
    (npc.gd, Deeds.available) would still list a Doctor's house call to everyone, failing on press. npc.gd now skips
    deeds that are not Deeds.visible_to the player; test in test_npc_acquaintance_menu.gd. Matters once C-602 lands.
  - Notes (not filed): WU-854/855/856 renders (walkthrough 24, tactic row) were not taken by their workers and not
    re-viewed by me; the encounter tactic row label ('... ◂▸') may be long at 720p. C-599 has no tell_ rumours (worker
    follow-up). The threat prompt and bounty rows have no tactic picker (WU-855 follow-up).
  - Filed: nothing.
- 2026-12-31 (reviewer): reviewed 7897caa5..d991d79b (SIM-399, C-598, GFX-562, GFX-561, SIM-404, SIM-393, WU-858;
  [PLAN]/[REVIEW] skipped). Main green; 6533 passed after my fixes. No BACKLOG/CHANGELOG edits by workers; no new binary assets (GFX-561's props are
  existing sprites.json ids); no SAVE_VERSION change (SIM-404's losses_by_foe has a from_dict default and is in the
  every-field save test).
  - Checked: SIM-404 records a loss only on a real defeat (not draw/escape/friendly) and keys it like wins_by_foe (every
    enemy has an id); the guidance tactic clause skips an unknown styled foe, so the style does not leak before a fight.
    C-598's renamed rumours keep the encounters' flags/gates (pinned by a test). GFX-561 validates scene_props ids/x and
    documents them in _doc. SIM-393's art line only shows for a known art with days left. SIM-399 is opt-in, baseline unchanged.
  - Fixed: WU-858's propose form submenu (_proposing) was not reset by on_menu_closed, so closing the menu with Esc/B and
    reopening it on the same NPC opened straight into "As your wife / Back"; now reset there (test added). GFX-562: a
    place plate whose lift would land on a person's body was left overlapping the other plate; it now hides, as the spec says.
  - Notes (not filed): an escaped or drawn fight shows the foe's style in the fight log but does not mark it known for
    SIM-404 (no style exists before C-601; the planner may want "fought" to include escapes). GFX-561, GFX-562 and WU-858
    renders were not taken by their workers and not re-viewed by me; GFX-562 did not do spec item 2 (plate below its building).
  - Filed: nothing.
