# QA-286: sect arrival shots (2026-12-19)

Shots rendered at 1280x800 with `tests/sim/screenshot_first_hour.gd`, all opened and read:
`-- --member=<sect> --season=<season>` (member_<sect>.png, the arrival HUD) for azure_cloud_sect, blood_lotus_sect,
myriad_treasure_pavilion x spring, summer, autumn, winter (12 shots), plus `--friend-thanks=xiao_ling`
(friend_thanks.png), `--letter=greeting` (letter.png), `--log-faces` (log_faces_screen.png) and `--crafter` (crafter_hud_hint.png).
No fixes made (shots and docs only).

## Fine
- Azure arrival, all four seasons: season palette follows the map, sect robes on the disciples, HUD, goal panel and log card
  inside the frame; the status plate widens to fit "Qi x2.63" in summer.
- Pavilion arrival, all four seasons; Blood Lotus spring/summer/autumn.
- friend_thanks, letter (greeting), log faces (face rows indent, plain row keeps old indent), crafter HUD hint: no misfits.

## Misfits found (Follow-ups)
1. member_blood_lotus_sect (winter): the "Blood Lotus Reed Hall" label is cut by the top-left status plate (plate grows to 380 px
   in winter and covers the label's left edge).
2. member_blood_lotus_sect (winter): the "Withered Bone Marsh" region sign is overlapped by a plant sprite and by the
   "Linghu Ting - Foundation" plate sitting right under it.
3. member_azure_cloud_sect (summer): the "Stair Crag Goat (Weak)" plate floats ~15 px right of the goat, over an unrelated orange sprite.
4. member_blood_lotus_sect (winter): "Moss-Back Ape (Deadly)" plate sits over the ape/snow with no clear anchor; the ape is at
   the bottom edge, partly under the log card.
5. member_blood_lotus_sect (winter): "Scroll Seller Ji" label overlaps a snow bush at the right edge.
6. friend_thanks.png: the card hides the Meditation Rock/Bounty Board signs (expected for a modal); "Village Pond Jetty (0/3)"
   is half hidden behind the card top edge, harmless.
7. crafter_hud_hint.png: "Feng Rui (Qi Refining, 1st Layer)" plate (WU-748's single full title) is faded and sits on the road; legible.
