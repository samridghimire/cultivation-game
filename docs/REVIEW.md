# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: 70163b7f

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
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

- 2026-12-29 (reviewer): reviewed 854ed375..2e6cc7d1 (SIM-370, SIM-374, C-592, GFX-544, GFX-545, SIM-380, SIM-379,
  GFX-547, WU-836; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets
  (GFX-545 uses already-listed Ninja Adventure item icons); no SAVE_VERSION change.
  - Checked: SIM-370 only reorders lines naming another region > 3 route days away (no road counts as far) and adds a
    local explore/sect-work line only when nothing actionable is left. SIM-380's item_plural uses |delta| so losses read
    "-2 ... Pills"; the bottleneck pace line drops the years-left clause (the sheet's "cultivating at" branch still says
    "ready now (N yr left ...)", cosmetic). SIM-374/379 are sim-policy only. GFX-544 moves sprite_key into PlayerLook
    (Player delegates); GFX-547 is a one-line panel->card style swap in 20 screens. WU-836's ellipsis label is
    MOUSE_FILTER_PASS so the row still gets the click.
  - Fixed: C-592's three Blood Lotus happenings were gated only by sect_only + max_alignment -30, but Azure Cloud
    (min -100) and the Pavilion (min -500) both keep members at -30, so an Azure or Pavilion disciple in the marsh met
    "a senior of the Blood Lotus" and earned contribution for their own sect. Added an optional encounter `sect` field
    (sect id; Exploration.realm_allows, validated in GameData, documented in the encounters _doc) and set it to
    blood_lotus_sect on the three; test added. C-594's rumours for them should carry the same gate if rumors allow it.
  - Notes (not filed): SIM-370 skipped its 10-seed before/after (QA-322 owns it); no balance --check this round.
    Renders (GFX-544/545/547, WU-836) not re-viewed by me.
  - Filed: nothing.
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
