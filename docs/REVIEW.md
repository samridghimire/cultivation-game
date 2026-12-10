# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: ffcabe7f

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-06 (reviewer, 4th run): reviewed 4ecebb83..cfffdfb5 (C-471, SIM-090, GFX-331, SIM-084, GFX-332, GFX-334,
  SIM-093, GUIDE-358, WU-711, C-473, SIM-092, GFX-333; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-331/332/334 map existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: C-473 made Hermit Zhi a 90-year-old non-cultivating mortal (past the mortal lifespan of 70), while his road
    encounters (C-471) have him hand out a 2500-qi pointer and a breathing art "no one has asked me for in three hundred
    years". He is now Core Formation 0, age 340, cultivating (wood/water roots), with the `own_news_lines` every named cultivator needs; his friend
    line says "three hundred years".
  - Fixed: C-473's errand choices read "Bring the 3 he asked for." / "Bring the 2 he asked for." (no item); now "Bring the
    three Dew Grass Zhi asked for." / "Bring the two Ancestor Incense Heng asked for.", like the other errands.
  - Fixed: GFX-333 inserted `draw_tree_group` between `contact_shadow` and its GFX-100 doc comment; the comment is back on
    `contact_shadow`.
  - Filed: QA-260 (P0, qa): `tools/balance.sh --check` after SIM-093 (enter_contests now on for every hints-player sim,
    only the sect-year section refreshed) and C-473 (two new named NPCs, no balance run). My own check run hit the
    30-min background limit at section 29 of 31 with the Zhi edit landing mid-run, so it proves nothing.
  - Checked: GUIDE-358's advice shows once per window (flag per contest year, re-shown after TRIAL_PREVIEW_DAYS), stays on
    one line only, and is hidden for rogues and rank 1. GFX-331's named-sheet fallback only runs when no pooled sheet
    applies (pool_prefix_of returns "" for named NPCs). GFX-334 caps decor rocks at the pixel scale; rock_cluster stays in
    its rect. SIM-093 turned `enter_contests` on by default for every hints-player sim but refreshed only the sect-year
    baseline section (see QA-260).
  - Notes (not filed): GFX-333 `tree_group_spots` clamps x with min > max when a tree is wider than the site rect (Godot
    returns one bound; harmless). Hermit Zhi and Brother Heng have no named sprite sheets yet (worker follow-up).
- 2026-12-07 (reviewer): reviewed cfffdfb5..e8e8ce25 (WU-716, GFX-333 part 2, C-465, GFX-336, SIM-094, SECT-063, SIM-096,
  GFX-337, QA-260, C-474, GFX-339, SIM-097, SIM-095; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-336/337/339 map existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: SECT-063's `Sects.contest_opponent` also serves the inner contest (per spec), so the Blood Lotus inner
    contest's Grey-Fang Alpha got a person's full name and gender ("Gao Ming, Grey-Fang Alpha", and it "yields"). A beast
    entrant now keeps its data name; test added (test_contest_rival's wild-boar stand-in now checks the label).
  - Checked: contest names are seeded per (sect, year, round), the card, fight, bout message and guidance all pass the
    day; `roll_full_name` already skips reserved names; win chances unchanged (stat-copy test). C-465's role pick is
    stable per NPC id and validated (2-4 roles, <= 14 chars). C-474 adds no new persistent state. QA-260 refreshed the
    whole baseline; SIM-094 refreshed its sections.
  - Notes (not filed): SECT-063's bout result shows only "<Name>", not "<Name>, <style>" as the spec asked (the card rows
    do). Inner contests now name a bandit chieftain, a debt collector and a tournament champion as fellow disciples
    (C-472 retunes those foes). Brother Heng is a mortal who refuses to strike in his spar lines, yet spars like any
    friend. SIM-097: no sim seed reaches rank 2 in 5 years (contribution 30-40% of the need); a design question for the
    planner. GFX-339's marsh reeds and SECT-063's contest card were not rendered by the workers; renders not re-viewed.
- 2026-12-07 (reviewer, 2nd run): reviewed e8e8ce25..a06198bd (WU-717, GFX-338, GFX-341, SIM-098, GFX-342, GFX-340;
  [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (all picks are
  existing Ninja Adventure files); no SAVE_VERSION change.
  - Fixed: GFX-342 ("the player looks like themselves everywhere") gave a woman the `player_f_` sheet only in the world;
    the duel stage (`DuelStage.player_key`) and WU-717's sect vignettes/contest/trial arenas (`_pp()`) still drew the
    male `player_` sheet. New `PlayerLook.sheet_prefix(c)` used by the world-independent screens; test added.
  - Fixed: SIM-098's rest line said "it heals itself in N" even with several injuries; now "Or rest: healed in N."
    (GUIDE-275's wording).
  - Checked: GFX-340's `sprite_keys()` region/season variants only affect the base class (Npc/DeedGiver override);
    rubble and square groups now use `decor_stone` everywhere, per spec. GFX-338's no-shared-sheet-per-region test and
    the Faceset1 fallback. GFX-341's typo guard covers every `icon_*` key.
  - Notes (not filed): SIM-098 only added a card line; the measured cause (sim idles with 5 stones vs an 80-stone
    clinic; Meridian Rupture 450 / Damaged Meridians 250 stones, no sect-shop cure) is in its Follow-ups for the planner,
    and no sim number moved. GFX-342's female world sprite, GFX-338's Qingshi/azure_peak shots and GFX-340's
    fallen_star_market/open-rift shots were not rendered by the workers; renders not re-viewed by me.
- 2026-12-07 (reviewer): reviewed a06198bd..1bce9085 (QA-261, WU-718, SIM-101, C-475, SIM-099, C-457, GFX-335,
  GFX-343, FOUND-008, GFX-344, GFX-345, C-476; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by
  workers; no new binary assets (GFX-335/343/344/345 map existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: C-476 lowered the rank-2 contribution but skipped its balance refresh, so `balance.sh --check` was red on
    "sect year" (azure seed 3 now meets its contribution row on day 660). Refreshed that section; diff fully explained.
  - Fixed: GFX-344's validation message still said look is only for deed_giver/explore/gather/secret_realm places, and
    its test passed when a look's own sprite was missing (a typo'd look silently fell back to `place_<type>`); the test
    now requires `place_<type>_<look>` for every look set in regions.json.
  - Checked: FOUND-008 keeps one rng draw on the default path (roll still draws with chance 0), the card and the attempt
    share Cultivation.failure_injury_chance, ascension/tribulation failures untouched. SIM-101's moved rank goal dedups
    and keeps a friend line's slot. WU-718's plate is cleared on the champion card; older bout dicts fall back to `foe`.
  - Notes (not filed): C-476 did not run the spec's 5-year rank-2 measurement (`sect_year.gd -- 3 1825`, rank-2 day
    per sect/seed); the planner should still get that number (QA/systems). GFX-344's isle sprite is a square water crop
    (worker follow-up). Renders not re-viewed by me.
- 2026-12-10 (reviewer): reviewed 1bce9085..ffcabe7f (C-477, SIM-100, GFX-347, WU-719, GFX-346, SIM-102, C-480, GFX-348,
  QA-245, GFX-349, SECT-064, C-479, GFX-350, WU-720, SIM-103, QA-263, PERF-042, SIM-105, GFX-352, GFX-349b; [PLAN]/[REVIEW]
  skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new binary assets (new sprites.json keys map existing
  pack files); no SAVE_VERSION change.
  - Fixed: GFX-352's `draw_soil` looked up corner rim pieces as `field_soil_n_w` etc. (the data keys are `_nw`/`_ne`/
    `_sw`/`_se`), so every field corner drew the plain centre dirt instead of the grass corner. New `PlaceArt.rim_suffix`
    + test.
  - Fixed: SECT-064 inserted `Sects.hall_density` between `home_region` and its TRAV-004 doc comment; moved back.
  - Checked: SECT-064's chamber applies to members at their home hall only, flows through effective_density (meditation,
    HUD, travel note) and is validated; QA-263's balance check ran after it. C-480 lines validated (keys, 1-120 chars,
    elder above Foundation) and fall back when absent; WU-719 elders validated. WU-720 cure tag/order is pure and tested.
    SIM-103's earning line only fires for x0.5-or-worse injuries with > 60 days left and when earning beats resting.
  - Notes (not filed): `Guidance.best_qi_in_region` still uses the plain region density, so at the Pavilion hall a
    meditation spot's figure (and the abode comparison) ignores the sect chamber; changing it moves sim choices, so it
    needs a balance run (planner). SIM-105's short friend lines can exceed SHORT_HINT_CHARS by the " n/goal" figure (by
    design, test allows +6; a 3-digit goal would be +8). A "wip SIM-102" commit (b9e30b9b) landed on main ahead of its
    real commit; harmless, but workers should squash before landing. QA-263: no seed reaches rank 2 in 5 years in any
    sect (trial odds 0 at readiness), a planner decision. Renders not re-viewed by me.
