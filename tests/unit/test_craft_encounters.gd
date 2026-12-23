extends TestCase
## C-542: eight mid-Qi-Refining encounters where one choice needs a profession. Each rolls for a QR3
## character in its region, the craft choice is locked without the profession and open with it, and
## every choice resolves.

const Sim := preload("res://tests/sim/first_hour.gd")
const CRAFT: Dictionary = {
	"village_cracked_pill_cauldron": {"region": "qingshi_village", "prof": "alchemist", "rank": 0},
	"village_broken_plough_share": {"region": "qingshi_village", "prof": "blacksmith", "rank": 0},
	"road_limping_peddler": {"region": "", "prof": "doctor", "rank": 0},
	"forest_woodcutter_haunt_post": {"region": "misty_forest", "prof": "talisman_master", "rank": 0},
	"forest_ailing_charcoal_burner": {"region": "misty_forest", "prof": "doctor", "rank": 0},
	"azure_chipped_sword_disciple": {"region": "azure_peak", "prof": "blacksmith", "rank": 0},
	"azure_frostbitten_porter": {"region": "azure_peak", "prof": "doctor", "rank": 0},
	"azure_scorched_pill_stove": {"region": "azure_peak", "prof": "alchemist", "rank": 0},
	"azure_torn_ward_slip": {"region": "azure_peak", "prof": "talisman_master", "rank": 0},
	"marsh_stake_ring_boundary": {"region": "withered_bone_marsh", "prof": "array_master", "rank": 0},
	"market_unfired_pill_furnace": {"region": "fallen_star_market", "prof": "alchemist", "rank": 1},
}


func _char(with_prof: String = "", rank: int = 0) -> CharacterData:
	var c := CharacterData.new()
	c.realm_index = data().realm_index_of("qi_refining")
	c.stage = 3
	c.add_item("talisman_paper", 2)
	if with_prof != "":
		c.professions[with_prof] = {"rank": rank, "xp": 0.0}
	return c


func test_each_rolls_in_its_region() -> void:
	for id: String in CRAFT:
		var region: String = CRAFT[id]["region"]
		var tags: Array = ["road"] if region == "" else data().regions[region].get("encounter_tags", [])
		var found := false
		for entry: Dictionary in Exploration.eligible_encounters(_char(), data(), tags, {}, null, 1.0, "", region):
			if String(entry["encounter"]["id"]) == id:
				found = true
		if region == "":
			# road encounters need a known journey (road_regions); the tag match is enough here
			assert_true(data().encounters[id].get("tags", []).has("road"), "%s is a road encounter" % id)
		else:
			assert_true(found, "%s rolls for QR3 in %s" % [id, region])


func test_craft_choice_needs_the_profession() -> void:
	for id: String in CRAFT:
		var e: Dictionary = data().encounters[id]
		var prof: String = CRAFT[id]["prof"]
		var plain := Exploration.choices(_char(), data(), e, {})
		var skilled := Exploration.choices(_char(prof, int(CRAFT[id]["rank"])), data(), e, {})
		var craft_idx := -1
		for i in range(e["choices"].size()):
			if e["choices"][i].get("requires", {}).has("min_profession"):
				craft_idx = i
		assert_true(craft_idx >= 0, "%s has a craft choice" % id)
		assert_true(bool(plain[craft_idx]["disabled"]), "%s craft choice locked without %s" % [id, prof])
		assert_false(bool(skilled[craft_idx]["disabled"]), "%s craft choice open with %s" % [id, prof])


func test_every_choice_resolves() -> void:
	for id: String in CRAFT:
		var e: Dictionary = data().encounters[id]
		for i in range(e["choices"].size()):
			var c := _char(CRAFT[id]["prof"], int(CRAFT[id]["rank"]))
			c.add_item("spirit_stone", 5)
			c.add_item("talisman_paper", 2)
			var r := Exploration.resolve_choice(c, data(), e, i, {}, String(CRAFT[id]["region"]), seeded_rng(3 + i), 10)
			assert_true(bool(r.get("ok", false)), "%s choice %d resolves" % [id, i])


## C-543: eight Foundation encounters where one choice needs profession rank 2.
const CRAFT_FE: Dictionary = {
	"azure_warped_formation_blade": {"region": "azure_peak", "prof": "blacksmith"},
	"azure_scorched_pill_furnace": {"region": "azure_peak", "prof": "alchemist"},
	"ridge_cracked_ward_pillar": {"region": "myriad_peaks_ridge", "prof": "array_master"},
	"ridge_beast_gored_hunter": {"region": "myriad_peaks_ridge", "prof": "doctor"},
	"marsh_drowned_smith_stove": {"region": "withered_bone_marsh", "prof": "blacksmith"},
	"marsh_poisoned_well_wardens": {"region": "withered_bone_marsh", "prof": "doctor"},
	"market_ruined_talisman_stock": {"region": "fallen_star_market", "prof": "talisman_master"},
	"forest_hollow_tree_array": {"region": "misty_forest", "prof": "array_master"},
}


func _fe_char(prof: String = "", rank: int = 0) -> CharacterData:
	var c := CharacterData.new()
	c.realm_index = data().realm_index_of("foundation_establishment")
	c.stage = 2
	if prof != "":
		c.professions[prof] = {"rank": rank, "xp": 0.0}
	return c


func test_foundation_craft_eligible_and_gated() -> void:
	for id: String in CRAFT_FE:
		var region: String = CRAFT_FE[id]["region"]
		var prof: String = CRAFT_FE[id]["prof"]
		var tags: Array = data().regions[region].get("encounter_tags", [])
		var found := false
		for entry: Dictionary in Exploration.eligible_encounters(_fe_char(), data(), tags, {}, null, 1.0, "", region):
			if String(entry["encounter"]["id"]) == id:
				found = true
		assert_true(found, "%s rolls for Foundation in %s" % [id, region])
		var e: Dictionary = data().encounters[id]
		var plain := Exploration.choices(_fe_char(), data(), e, {})
		var low := Exploration.choices(_fe_char(prof, 1), data(), e, {})
		var skilled := Exploration.choices(_fe_char(prof, 2), data(), e, {})
		assert_true(bool(plain[0]["disabled"]), "%s craft locked without %s" % [id, prof])
		assert_true(bool(low[0]["disabled"]), "%s craft locked at rank 1" % id)
		assert_false(bool(skilled[0]["disabled"]), "%s craft open at rank 2" % id)
		for i in range(e["choices"].size()):
			var c := _fe_char(prof, 2)
			var r := Exploration.resolve_choice(c, data(), e, i, {}, region, seeded_rng(5 + i), 10)
			assert_true(bool(r.get("ok", false)), "%s choice %d resolves" % [id, i])


## C-544: ten Core Formation happenings, one or more per region.
const CORE_HAPPENINGS: Dictionary = {
	"village_core_homecoming": "qingshi_village",
	"forest_core_beast_tide_edge": "misty_forest",
	"market_core_inheritance_claimant": "fallen_star_market",
	"market_core_old_rival_disciple": "fallen_star_market",
	"azure_core_elder_dispute": "azure_peak",
	"azure_core_cliff_sword_trial": "azure_peak",
	"marsh_core_drowned_hall_claim": "withered_bone_marsh",
	"marsh_core_mist_rival_ambush": "withered_bone_marsh",
	"ridge_core_sunfall_vein": "myriad_peaks_ridge",
	"ridge_core_stone_pillar_claimant": "myriad_peaks_ridge",
}


func _core_char() -> CharacterData:
	var c := CharacterData.new()
	c.realm_index = data().realm_index_of("core_formation")
	c.stage = 1
	c.add_item("spirit_stone", 500)
	c.add_item("soul_calming_pill", 3)
	return c


func test_core_happenings_eligible_and_resolve() -> void:
	for id: String in CORE_HAPPENINGS:
		var region: String = CORE_HAPPENINGS[id]
		var tags: Array = data().regions[region].get("encounter_tags", [])
		var found := false
		for entry: Dictionary in Exploration.eligible_encounters(_core_char(), data(), tags, {}, null, 1.0, "", region):
			if String(entry["encounter"]["id"]) == id:
				found = true
		assert_true(found, "%s rolls for Core in %s" % [id, region])
		var e: Dictionary = data().encounters[id]
		for i in range(e["choices"].size()):
			var r := Exploration.resolve_choice(_core_char(), data(), e, i, {}, region, seeded_rng(5 + i), 10)
			assert_true(bool(r.get("ok", false)), "%s choice %d resolves" % [id, i])


## SIM-266: the sim's encounter policy (a real player's pick) takes the craft choice when the character holds the
## profession, and a plain choice when it does not.
func test_policy_takes_the_craft_choice_with_the_profession() -> void:
	for id: String in CRAFT:
		var enc: Dictionary = data().encounters[id]
		var prof: String = CRAFT[id]["prof"]
		var rank: int = CRAFT[id]["rank"]
		var with_prof := _char(prof, rank)
		var craft_index := -1
		for i in (enc["choices"] as Array).size():
			if ((enc["choices"][i] as Dictionary).get("requires", {}) as Dictionary).has("min_profession"):
				craft_index = i
		assert_true(craft_index >= 0, "%s has a craft choice" % id)
		assert_eq(Sim.encounter_choice(with_prof, data(), enc, {}, {}), craft_index, "%s: the craft choice with %s" % [id, prof])
		assert_true(Sim.encounter_choice(_char(), data(), enc, {}, {}) != craft_index, "%s: a plain choice without it" % id)


## C-549: ten Foundation stories for the sect mountains, each rolling at its own explore place.
const MOUNTAIN_FE: Dictionary = {
	"azure_roc_nest_ledge": {"region": "azure_peak", "place": "Beast Ridge"},
	"azure_mist_crane_pupil": {"region": "azure_peak", "place": "Beast Ridge"},
	"azure_cliffside_hermit_garden": {"region": "azure_peak", "place": "Beast Ridge"},
	"azure_stairwell_toll_keeper": {"region": "azure_peak", "place": "Beast Ridge"},
	"azure_cave_wall_sword_marks": {"region": "azure_peak", "place": "Ancient Cave"},
	"azure_cave_sealed_urn": {"region": "azure_peak", "place": "Ancient Cave"},
	"ridge_sundered_peak_ferryman": {"region": "myriad_peaks_ridge", "place": "Sundered Peak Trail"},
	"ridge_sundered_peak_boundary_stone": {"region": "myriad_peaks_ridge", "place": "Sundered Peak Trail"},
	"marsh_reed_cutter_debt": {"region": "withered_bone_marsh", "place": "Black Reed Shallows"},
	"marsh_drowned_hall_bell": {"region": "withered_bone_marsh", "place": "Drowned Battlefield"},
}


func test_mountain_foundation_stories_roll_and_resolve() -> void:
	for id: String in MOUNTAIN_FE:
		var region: String = MOUNTAIN_FE[id]["region"]
		var place: Dictionary = {}
		for p: Dictionary in data().regions[region].get("places", []):
			if String(p.get("display_name", "")) == String(MOUNTAIN_FE[id]["place"]):
				place = p
		assert_false(place.is_empty(), "%s place exists" % id)
		var e: Dictionary = data().encounters[id]
		var c := _fe_char()
		c.stage = 3
		var found := false
		for entry: Dictionary in Exploration.eligible_encounters(c, data(), Exploration.roll_tags(data(), region, place), {}, null, 1.0, "", region):
			if String(entry["encounter"]["id"]) == id:
				found = true
		assert_true(found, "%s rolls at %s" % [id, MOUNTAIN_FE[id]["place"]])
		for i in range(e["choices"].size()):
			var cc := _fe_char()
			cc.add_item("spirit_stone", 200)
			cc.add_item("spirit_herb", 3)
			cc.add_item("qi_gathering_pill", 2)
			var r := Exploration.resolve_choice(cc, data(), e, i, {}, region, seeded_rng(7 + i), 10)
			assert_true(bool(r.get("ok", false)), "%s choice %d resolves" % [id, i])
