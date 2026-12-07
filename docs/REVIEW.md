# Review log

The reviewer agent appends one entry per run. **Last reviewed commit** is where the next review starts
(`git log <sha>..origin/main`).

Last reviewed commit: a06198bd

## Entries (latest 5; older ones are in docs/REVIEW_ARCHIVE.md, the reviewer moves them there)
- 2026-12-06 (reviewer, 2nd run): reviewed 76a2c562..82ad809f (LIFE-005, C-009b, WU-713, PERF-040, GFX-326, SIM-089,
  C-469, GFX-327, GUIDE-356, GFX-329; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers; no new
  binary assets; no SAVE_VERSION change. C-009b ran the balance refresh in its own commit.
  - Fixed: C-009b moved the Misty Forest `forest_wolf` encounter to a new `young_mist_wolf`, which no beast listed, so a
    Beast Tamer could no longer tame the rank-0 Mist Wolf in the forest (only beast tides and sect hunts still gave
    one). Added an optional `also_enemies` list to beasts.json (documented in `_doc`, validated: known enemy, not shared)
    and mapped the young wolf to the Mist Wolf companion; test covers the forest encounter's enemy.
  - Fixed: WU-713's `Npc.pool_prefix_of` picked a rogue villager's pooled sheet by the *player's* current region, so a
    letter/thanks card read away from the friend's village showed a different face than the world sprite (and a
    visiting villager changed looks). It now uses the person's `home_region` (current region as fallback); test added.
    GFX-329's duel-stage person foes use the same helper, so they follow.
  - Fixed: C-469 "Old Ge, a woodcutter who has never cultivated a day in his life swings" missing comma.
  - Checked: LIFE-005 remedy only shows under the urgent pace line and each branch is length-bounded; PERF-040 memos key
    on the whole character dict, flags, people, favour, day and data instance (people hashes NPC object ids, so a
    same-day NPC state change could serve a stale line until the day turns; acceptable). GUIDE-356's " from " form keeps
    the dup-check (get_slice " from ") and the screenshot asserts ("Village Clinic treats it") still match.
  - Notes (not filed): C-469 gives the ghostly marsh ferryman (refuses payment, "the dead pay me") and the mortal
    one-stone causeway ferryman the same name, Ferryman Kuang; a writer may want to split them. Renders not re-viewed.
- 2026-12-06 (reviewer, 3rd run): reviewed 82ad809f..4ecebb83 (WU-714, SIM-081, PERF-041, SECT-050, C-470, GUIDE-357,
  WU-715, GFX-330, SECT-051, GFX-328, C-464; [PLAN]/[REVIEW] skipped). Main green. No BACKLOG/CHANGELOG edits by workers;
  no new binary assets (GFX-328/GFX-330 map existing Ninja Adventure tiles); no SAVE_VERSION change.
  - Fixed: C-464 made rain_cap_broth `taught` and moved it into Pu's first lesson, so a save that already had that lesson
    (but never cooked the broth) could never learn it again. `Cooking.is_known` now also counts a dish whose friend
    lesson is already in `lessons_taught` (Folk.dish_teacher); test added.
  - Fixed: SECT-051's "Outer contest opens today: enter at ..." and the older "The <sect> contest is open this month;
    enter at the sect hall." both showed on the opening day; the second now waits for day 2; test added.
  - Checked: SECT-050 follows the owner's answer and its spec (by_contest validated: not rank 0, not with a trial, one per
    sect, needs a contest; auto_promote never climbs into it; `_set_rank` resets trial_losses; only the outer contest's
    champion is promoted; the trial button returns the contest reason). WU-715's goal_target plate wins crowd_keep and
    skips hiding. PERF-041's cache recomputes on the first two draws only (harmless). GUIDE-357 lines stay <= 84.
  - Notes (not filed): SECT-050's balance refresh shows no sim seed ever reaching Inner Disciple (the sim never enters
    the contest), so first-promotion timing is unmeasured until the sim policy enters it (worker's follow-up; planner).
    GFX-330's `landmark_cliff` is unsuffixed, so every region's cliff landmarks/edges now draw pack boulders, not only the
    two peaks; a tall cliff draws one boulder at its foot. Renders not re-viewed by me.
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
