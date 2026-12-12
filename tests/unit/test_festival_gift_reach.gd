extends TestCase
## FEST-014: festival_likes gifts count as liked only while the festival runs in the NPC's region; the missed-festival
## line skips festivals the player cannot reach.

const FEST := "dragon_boat_festival"


func _events(region: String) -> Array:
	return [{"id": FEST, "region": region, "start_day": 0, "end_day": 6}]


func test_festival_like_counts_only_during_that_festival_in_their_region() -> void:
	var d := data()
	assert_eq(Family.gift_taste(d, "xiao_ling", "green_dumpling"), 0)
	var here := Family.festivals_for(d, _events("qingshi_village"), "xiao_ling")
	assert_eq(here, [FEST])
	assert_eq(Family.gift_taste(d, "xiao_ling", "green_dumpling", here), 1)
	var elsewhere := Family.festivals_for(d, _events("misty_forest"), "xiao_ling")
	assert_true(elsewhere.is_empty())
	assert_eq(Family.gift_taste(d, "xiao_ling", "green_dumpling", elsewhere), 0)
	assert_eq(Family.gift_taste(d, "xiao_ling", "green_dumpling", ["lantern_festival"]), 0, "other festival does not apply")


func test_festival_like_gift_is_worth_the_liked_multiplier() -> void:
	var d := data()
	var c := new_character()
	c.add_item("green_dumpling", 2)
	var npc := CharacterData.new()
	npc.id = "xiao_ling"
	npc.name = "Xiao Ling"
	var plain := Family.give_gift(c, npc, 0, "green_dumpling", d)
	var fest := Family.give_gift(c, npc, 0, "green_dumpling", d, false, [FEST])
	assert_eq(int(plain["taste"]), 0)
	assert_eq(int(fest["taste"]), 1)
	assert_true(int(fest["favor"]) >= int(plain["favor"]))


func test_a_dislike_beats_a_festival_like() -> void:
	var d := data()
	var saved: Dictionary = d.npcs["xiao_ling"].duplicate(true)
	d.npcs["xiao_ling"]["dislikes"] = ["green_dumpling"]
	assert_eq(Family.gift_taste(d, "xiao_ling", "green_dumpling", [FEST]), -1)
	d.npcs["xiao_ling"] = saved


func test_validation_rejects_a_non_festival_id_and_an_unknown_item() -> void:
	var d := data()
	var saved: Dictionary = d.npcs["elder_mo"].duplicate(true)
	d.npcs["elder_mo"]["festival_likes"] = {"market_day": ["herb"], FEST: ["no_such_item"]}
	var errors := Folk.validate_festival_lines(d)
	assert_true(errors.size() >= 2, str(errors))
	d.npcs["elder_mo"]["festival_likes"] = {"qingming_festival": ["herb"]}
	assert_true(Folk.validate_festival_lines(d).size() >= 1, "festival not held in their region")
	d.npcs["elder_mo"] = saved
	assert_true(Folk.validate_festival_lines(d).is_empty())


func test_missed_line_skips_unreachable_festival_and_keeps_reachable() -> void:
	var c := new_character()
	var d := data()
	# Autumn's end (day 266): Mid-Autumn (Fallen Star Market) and Double Ninth (Myriad Peaks Ridge) unseen.
	var def: Dictionary = d.world_events["double_ninth_festival"]
	var reachable := Guidance._festival_reachable(c, d, def, "qingshi_village")
	assert_eq(Guidance.season_ending(c, d, 266, {}, "qingshi_village").contains("Double Ninth"), reachable)
	assert_true(Guidance.season_ending(c, d, 266, {}, "myriad_peaks_ridge").contains("Double Ninth"), "the current region counts")
	assert_true(Guidance.season_ending(c, d, 266, {}).contains("Double Ninth"), "no region given: unfiltered")


func test_double_ninth_on_azure_peak_too() -> void:
	var d := data()
	var regions: Array = d.world_events["double_ninth_festival"]["regions"]
	assert_true(regions.has("azure_peak") and regions.has("myriad_peaks_ridge"))
	assert_true(d.regions["azure_peak"].has("festival_square"))
	for id: String in d.npcs:
		var npc: Dictionary = d.npcs[id]
		if npc.get("region", "") == "azure_peak":
			var line: String = npc.get("festival_lines", {}).get("double_ninth_festival", "")
			assert_true(not line.is_empty() and line.length() <= 120, "%s Double Ninth line" % id)


func test_marsh_misty_and_ridge_friends_have_a_festival_gift() -> void:
	## C-482 / C-487: the festival stalls' goods are liked by named friends on the festival days only.
	var d := data()
	var cases := {
		"herbalist_lan": ["lantern_festival", "ginger_sugar_soup"], "forager_pu": ["lantern_festival", "ginger_sugar_soup"],
		"carver_ku": ["qingming_festival", "willow_branch"], "peddler_hei": ["qingming_festival", "qingming_cake"],
		"old_monster_gui": ["qingming_festival", "qingming_cake"], "blood_lotus_xue": ["lantern_festival", "river_lantern"],
		"alchemist_ye": ["double_ninth_festival", "chrysanthemum_wine"], "lord_xuan": ["double_ninth_festival", "chrysanthemum_wine"],
		"saint_lan": ["double_ninth_festival", "dogwood_sprig"], "sage_wen": ["double_ninth_festival", "double_ninth_cake"],
	}
	for id: String in cases:
		var fest: String = cases[id][0]
		var item: String = cases[id][1]
		assert_eq(Family.gift_taste(d, id, item), 0, "%s: %s is not a year-round like" % [id, item])
		assert_eq(Family.gift_taste(d, id, item, [fest]), 1, "%s likes %s on %s" % [id, item, fest])
	assert_true(Folk.validate_festival_lines(d).is_empty())


func test_mid_autumn_at_home_in_qingshi() -> void:
	## C-492: Mid-Autumn is held in Qingshi too: a stall, the shared square and a line from each villager.
	var d := data()
	assert_true((d.world_events["mid_autumn_festival"]["regions"] as Array).has("qingshi_village"))
	assert_true(d.regions["qingshi_village"].has("festival_square"))
	var stall := false
	for p: Dictionary in d.regions["qingshi_village"]["places"]:
		if p.get("festival_only", "") == "mid_autumn_festival":
			stall = true
	assert_true(stall, "a Mid-Autumn stall in Qingshi")
	for id: String in d.npcs:
		var npc: Dictionary = d.npcs[id]
		if npc.get("region", "") == "qingshi_village":
			var line: String = npc.get("festival_lines", {}).get("mid_autumn_festival", "")
			assert_true(not line.is_empty() and line.length() <= 140, "%s Mid-Autumn line" % id)
	for id: String in ["elder_mo", "xiao_ling"]:
		assert_true(d.npcs[id]["festival_likes"].has("mid_autumn_festival"), "%s likes a Mid-Autumn stall item" % id)


func test_winter_solstice_at_home_in_qingshi() -> void:
	## C-495: a Winter Solstice festival fills Qingshi's winter: month 11, a stall, the square and a line from each villager.
	var d := data()
	var ev: Dictionary = d.world_events["winter_solstice_festival"]
	assert_eq(ev["regions"], ["qingshi_village"])
	assert_eq(int(ev["months"][0]), 11)
	assert_eq(Calendar.season_of(Calendar.DAYS_PER_YEAR - 1), "Winter")
	var stall := false
	for p: Dictionary in d.regions["qingshi_village"]["places"]:
		if p.get("festival_only", "") == "winter_solstice_festival":
			stall = true
	assert_true(stall, "a Solstice stall in Qingshi")
	for id: String in d.npcs:
		var npc: Dictionary = d.npcs[id]
		if npc.get("region", "") == "qingshi_village":
			var line: String = npc.get("festival_lines", {}).get("winter_solstice_festival", "")
			assert_true(not line.is_empty() and line.length() <= 140, "%s Solstice line" % id)
	for id: String in ["elder_mo", "xiao_ling"]:
		assert_true(d.npcs[id]["festival_likes"].has("winter_solstice_festival"), "%s likes a Solstice item" % id)
