# GFX-471: owed world shots (opened and named)

Shots rendered with `tests/sim/screenshot_first_hour.gd` at 1280x800.

| Shot | Result |
|---|---|
| `--region=azure_peak --season=summer` (region_azure_peak.png) | "Stair Crag Goat (Weak)" plate sits just under the goat, clear of the Cloud-Sword Cave label. Fine. |
| `--member=blood_lotus_sect --season=Winter` (member_blood_lotus_sect.png) | "Moss-Back Ape (Deadly)" plate sits on the ape. Fine. Scroll Seller Ji's plate is clear of the Drowned Battlefield label (no overlap). |
| `--member=blood_lotus_sect --season=Summer` | Same: Ji's plate and the Drowned Battlefield label do not overlap. |
| `--season=Autumn --fight=cultivator` (combat_report_cultivator.png) | Far houses sit on the haze band, clear of both fighters, the Defeated tag and the card edge. Fine. |
| `--season=Winter --fight=cultivator` | Same, snow-capped roofs. Fine. |
| `--season=Winter --explore=all` (explore_village_outskirts.png) | Strip card: no houses (hills and rocks only), nothing over the traveller or the edge. Fine. |

No misfit found, so no code change. Not shot: the woods strip card (the Winter run produced only the Outskirts card; `--region=misty_forest --explore=all` is still owed).

Observation: in the Blood Lotus shots Ji's plate sits ~100 px below the stall it names (stall at the right edge, plate by the ruined wall), so it reads as belonging to the ruin. Not an overlap; see Follow-ups.
