# GUIDE-351: Style lines that say where and how much

Role: systems. Reference: Stardew Valley's quest log and Wandering Sword's martial-arts shops (mechanics only: a goal line
names the place and the price). Hint change only: no `tools/balance.sh --check`.

Comes from GUIDE-348 parts 2-3 (not done when GUIDE-348 part 1 landed, cd84f4b8), GUIDE-350's tip wording and
GUIDE-349's untested far line.

## Problem
1. `--region=withered_bone_marsh --season=Autumn` (1280x720, day 1) shows "No fighting style: Iron Fist". It names no
   place and no price. `first_combat_hint` (guidance.gd ~6327) and `_scan_first_combat_manual` (~6002) ignore whether the
   merchant is reachable and whether the player can pay; the far "Look for the Manual" form has no place at all. The
   GUIDE-245/GUIDE-239 shortener (~781-810) then cuts the line to "No fighting style: <x>".
2. The sim's "Practise Iron Fist" line was shown 89 times while it could not be followed (C-456 Follow-up):
   `practice_hint` (~6502) reached through the `practice_pick` fallback in the quiet hints has no gate for owning the art,
   having the qi or the days.
3. GUIDE-350's below-the-gate tip reads "learn a style first" (`even_prep_clause`, ~8557) instead of naming the style.
4. GUIDE-349's far friend line ("Become friends: <name> in <region> (Nd), favor x/40") has no length test.

## Changes (src/core/systems/guidance.gd)
1. Add `static func style_source(c: CharacterData, data: GameData, region_id: String) -> Dictionary` returning the
   cheapest way to a first fighting style that the player can use now, as
   `{kind: "teacher"|"shop"|"owned", style_id, style_name, who, region_id, days, price}` or `{}`:
   - `owned`: the player holds the manual item but has not learnt it (use it from the bag), price 0, days 0.
   - `teacher`: a villager who teaches a style at the player's current favor (Hunter Ma's Iron Fist at favor 15, C-362;
     the C-367/C-409 teachers); days = road days to their region.
   - `shop`: a merchant whose stock has the manual, price <= player stones, within 2 road days (`SeasonTasks.regions_nearest`
     / the road-days helper the GUIDE-313 lines use).
   Prefer owned > teacher here > shop here > the nearest of the rest. Return `{}` when nothing is reachable and payable.
2. Rewrite the no-style line from `style_source`, <= 84 chars (`HUD.cap_hint` budget), never cutting the price or days:
   - owned: "Read your Iron Fist manual (bag)"
   - teacher here: "Learn Iron Fist from Hunter Ma (5 days)"; far: "Learn Iron Fist: Hunter Ma, Qingshi (3d)"
   - shop here: "Buy Iron Fist manual: Corpse Peddler's Skiff, 15 stones"; far: "... in Misty Forest (3d), 15 stones"
   - `{}`: no style line at all (do not show an impossible goal). Update the GUIDE-245/GUIDE-239 shortener so it keeps
     these forms (it currently rewrites to "No fighting style: ...").
3. `practice_hint`: return "" unless the player knows the art (learnt technique/style), has at least one free day
   before any dated card line (season task with <= 3 days left, a letter with <= LETTER_LEAD_DAYS) and is not injured
   in a way that blocks practice (reuse the gate `GameState.practice` uses; grep `practice_technique` in game_state.gd
   and copy only the pure check into Guidance or Techniques).
4. `even_prep_clause`: when its quickest tip is "learn a style", name it from `style_source`: "learn Iron Fist (Hunter
   Ma) first"; keep the GUIDE-350 realm line <= 84 chars by dropping "(Hunter Ma)" first.

## Tests (tests/unit/test_guidance_style_line.gd, new)
- marsh, mortal, 0 stones, no teacher favor: no style line; with 20 stones: shop line names the marsh merchant that
  stocks a style manual and its price (read the price from data, do not hard-code).
- Qingshi, Hunter Ma favor 15: teacher-here line; favor 14 and no stones: no line.
- owned manual not learnt: the "Read your" line.
- every variant over all start regions <= 84 chars.
- `practice_hint` is "" when the art is unknown, and non-empty for a known art on a free day.
- GUIDE-350's below-gate realm line contains the style name and stays <= 84 chars.
- GUIDE-349: the far friend line for the longest named villager and region names in data/npcs.json is <= 84 chars.

## Acceptance
- Render `screenshot_first_hour.gd -- --region=withered_bone_marsh --season=Autumn` and `--region=qingshi_village` at
  1280x720, open them, and quote the style line (or say it is absent and why) in the commit.
- Run `tests/sim/simulate_first_hour.gd -- 6 24 --firsts` and paste the first-style medians before/after.
