extends TestCase


func test_buy_requires_stones() -> void:
	var c := new_character()
	c.inventory = {}
	assert_false(Items.buy(c, data(), "qi_gathering_pill")["ok"])
	c.add_item("spirit_stone", 100)
	assert_true(Items.buy(c, data(), "qi_gathering_pill")["ok"])
	assert_eq(c.item_count("qi_gathering_pill"), 1)
	assert_eq(c.item_count("spirit_stone"), 100 - int(data().items["qi_gathering_pill"]["price"]))


func test_using_pill_applies_effects_and_consumes_it() -> void:
	var c := new_character()
	c.realm_index = data().realm_index_of("qi_refining")
	c.add_item("foundation_establishment_pill", 1)
	assert_true(Items.use(c, data(), "foundation_establishment_pill", {})["ok"])
	assert_almost_eq(c.breakthrough_bonus, 0.25)
	assert_eq(c.item_count("foundation_establishment_pill"), 0)


func test_spirit_stones_are_not_usable() -> void:
	var c := new_character()
	assert_false(Items.use(c, data(), "spirit_stone", {})["ok"])


func test_evil_deed_lowers_alignment() -> void:
	var c := new_character()
	var result := Deeds.perform(c, data(), "rob_villager", {})
	assert_true(result["ok"])
	assert_gt(0, c.alignment)


func test_deed_cost_must_be_affordable() -> void:
	var c := new_character()
	c.inventory = {}
	assert_false(Deeds.perform(c, data(), "donate_stones", {})["ok"])
	assert_eq(c.alignment, 0)


func test_killing_sets_flag_and_hides_deeds() -> void:
	var c := new_character()
	var flags := {}
	Deeds.perform(c, data(), "kill_villager", flags)
	assert_true(flags.get("villager_dead", false))
	assert_eq(Deeds.available(data(), "villager", flags).size(), 0)


# --- Merchant stock rules (LIFE-001f) -------------------------------------------

func _merchant_places() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for region: Dictionary in data().regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") == "merchant":
				out.append(place)
	return out


func test_restricted_items_need_an_explicit_stock_tag() -> void:
	var saber: Dictionary = data().items["blood_drinker_saber"]
	assert_gt(int(saber["price"]), 0, "evil artifacts are for sale")
	assert_false(Items.merchant_sells(data(), saber, ["equipment"]), "an ordinary smithy will not sell it")
	assert_true(Items.merchant_sells(data(), saber, ["demonic"]))
	assert_true(Items.merchant_sells(data(), data().items["iron_sword"], ["equipment"]))
	assert_false(Items.merchant_sells(data(), data().items["iron_sword"], ["demonic"]))
	assert_false(Items.merchant_sells(data(), saber, ["demonic"], 100), "max_price still applies")


func test_untagged_goods_and_unpriced_items() -> void:
	assert_true(Items.merchant_sells(data(), data().items["qi_gathering_pill"], []))
	assert_false(Items.merchant_sells(data(), data().items["iron_sword"], []), "tagged goods need a tag merchant")
	assert_false(Items.merchant_sells(data(), {"id": "x", "price": 0}, []))


func test_merchant_alignment_gate() -> void:
	var c := new_character()
	c.alignment = 0
	assert_true(Items.check_merchant(c, -1000000, -200).contains("righteous"))
	c.alignment = -200
	assert_eq(Items.check_merchant(c, -1000000, -200), "")
	c.alignment = -900
	assert_true(Items.check_merchant(c, -500, 1000).contains("evil"))


func test_every_evil_artifact_has_a_black_market() -> void:
	for item: Dictionary in data().items.values():
		if not (item.get("tags", []) as Array).has("demonic"):
			continue
		var sellers := 0
		for place in _merchant_places():
			if Items.merchant_sells(data(), item, place.get("stock_tags", []), int(place.get("max_price", 0))):
				sellers += 1
				assert_true(int(place.get("max_alignment", 1000000)) < 0, "%s sells demonic goods only to the wicked" % place["display_name"])
		assert_gt(sellers, 0, "%s is sold somewhere" % item["id"])


func test_scripture_manuals_sold_only_at_scripture_pavilions() -> void:
	for item: Dictionary in data().items.values():
		if int(item.get("price", 0)) <= 0 or not (item.get("effects", {}) as Dictionary).has("learn_technique"):
			continue
		var sellers := 0
		for place in _merchant_places():
			if Items.merchant_sells(data(), item, place.get("stock_tags", []), int(place.get("max_price", 0))):
				sellers += 1
				if (item.get("tags", []) as Array).has("scripture"):
					assert_true((place.get("stock_tags", []) as Array).has("scripture"), "%s sold at %s" % [item["id"], place["display_name"]])
		assert_gt(sellers, 0, "%s is sold somewhere" % item["id"])


func test_village_merchant_keeps_starter_manuals() -> void:
	var village: Dictionary = data().regions["qingshi_village"]
	for place: Dictionary in village.get("places", []):
		if place.get("display_name", "") == "Merchant Sun":
			for manual in ["manual_basic_breathing", "manual_iron_fist", "manual_stone_skin"]:
				assert_true(Items.merchant_sells(data(), data().items[manual], place.get("stock_tags", [])), manual)
			assert_false(Items.merchant_sells(data(), data().items["manual_flowing_water"], place.get("stock_tags", [])))
			return
	assert_true(false, "Qingshi Village has a Merchant Sun")


func test_buying_an_evil_artifact_through_game_state() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Wicked", gs.data, seeded_rng())
	gs.start_session(c)
	c.inventory["spirit_stone"] = 2000
	gs.buy_item("blood_drinker_saber")
	assert_eq(c.item_count("blood_drinker_saber"), 1)
	assert_eq(c.item_count("spirit_stone"), 2000 - int(gs.data.items["blood_drinker_saber"]["price"]))
	gs.end_session()


func test_every_deed_context_has_a_giver_and_a_moral_choice() -> void:
	var givers := {}
	for region: Dictionary in data().regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") == "deed_giver":
				givers[place.get("deed_context", "villager")] = true
	for npc: Dictionary in data().npcs.values():
		if npc.has("deed_context"):
			givers[npc["deed_context"]] = true
	var contexts := {}
	for deed: Dictionary in data().deeds.values():
		var ctx: String = deed.get("context", "")
		var shift := int(deed.get("effects", {}).get("alignment", 0))
		if deed.get("requires", {}).has("sect"):
			continue  # SECT-006: steward chores are sect work, not moral choices
		if String(deed.get("requires", {}).get("flag", "")).begins_with("teacher_graduated_"):
			continue  # C-370: a teacher's last errand is a keepsake, not a moral choice
		if deed.has("favor"):
			continue  # C-380: a teacher's favor errand is a kindness, not a moral choice
		if not contexts.has(ctx):
			contexts[ctx] = {"good": false, "evil": false}
		if shift > 0:
			contexts[ctx]["good"] = true
		if shift < 0:
			contexts[ctx]["evil"] = true
	for ctx: String in contexts:
		assert_true(givers.has(ctx), "deed context '%s' has no deed giver" % ctx)
		assert_true(contexts[ctx]["good"] and contexts[ctx]["evil"], "deed context '%s' needs a righteous and a demonic option" % ctx)


func test_raw_materials_sell_at_half_price() -> void:
	assert_eq(Items.material_value(data(), "cold_iron"), -1.0)
	assert_eq(Items.sell_price(data(), "cold_iron"), int(int(data().items["cold_iron"]["price"]) * Items.SELL_RATE))


func test_crafted_goods_sell_near_material_cost() -> void:
	# Golden Bell: 1 talisman paper (3) + 1 iron essence (8) -> 2 talismans.
	assert_almost_eq(Items.material_value(data(), "golden_bell_talisman"), 5.5)
	var markup := float(data().alchemy["crafted_sell_markup"])
	assert_eq(Items.sell_price(data(), "golden_bell_talisman"), ceili(5.5 * markup))
	assert_gt(int(data().items["golden_bell_talisman"]["price"]) * Items.SELL_RATE, Items.sell_price(data(), "golden_bell_talisman"))


func test_material_value_counts_spirit_stones() -> void:
	var recipe: Dictionary = data().recipes["minor_spirit_gathering_array"]
	var ing: Dictionary = recipe["ingredients"]
	var expected := 0
	for id: String in ing:
		var unit: int = Items.STONE_VALUE if id == "spirit_stone" else int(data().items[id]["price"])
		expected += unit * int(ing[id])
	var count := int(recipe["output"]["count"])
	assert_almost_eq(Items.material_value(data(), "minor_spirit_gathering_array"), float(expected) / count)
	assert_gt(int(ing["spirit_stone"]), 0)


func test_every_crafted_item_has_capped_buyback() -> void:
	var markup := float(data().alchemy["crafted_sell_markup"])
	for item_id: String in data().items:
		var material := Items.material_value(data(), item_id)
		var half := int(int(data().items[item_id].get("price", 0)) * Items.SELL_RATE)
		if material < 0.0 or half <= 0:
			continue
		var price := Items.sell_price(data(), item_id)
		assert_gt(price, 0, item_id)
		assert_true(price <= half, "%s sells above half price" % item_id)
		assert_true(price <= ceili(material * markup), "%s sells above its material markup" % item_id)


func test_starter_talisman_trade_is_modest() -> void:
	# A rank 0 Talisman Master buying materials and selling Golden Bells back
	# should beat working (talisman work_income per day) but not by a fortune.
	var recipe: Dictionary = data().recipes["golden_bell_talisman"]
	var cost := 0
	for item_id: String in recipe["ingredients"]:
		cost += int(data().items[item_id]["price"]) * int(recipe["ingredients"][item_id])
	var income := Items.sell_price(data(), "golden_bell_talisman") * int(recipe["output"]["count"])
	var profit_per_day := float(income - cost) / int(recipe["days"])
	assert_gt(profit_per_day, 0.0)
	assert_gt(3.0, profit_per_day, "Golden Bell resale nets %.1f stones/day" % profit_per_day)


func test_selling_crafted_goods_pays_capped_price() -> void:
	var c := new_character()
	c.inventory = {"golden_bell_talisman": 2}
	var result := Items.sell(c, data(), "golden_bell_talisman", 2)
	assert_true(result["ok"])
	assert_eq(c.item_count("spirit_stone"), 2 * Items.sell_price(data(), "golden_bell_talisman"))


# --- Deed requirements and fights (DEED-001) ---------------------------------

func test_deed_requirements_disable_with_reason() -> void:
	var c := new_character()
	c.realm_index = 0
	var deed: Dictionary = data().deeds["extort_bandit_lord"]
	assert_true(Deeds.check(c, data(), deed, {}) != "", "a mortal cannot pose as a senior")
	assert_false(Deeds.perform(c, data(), "extort_bandit_lord", {})["ok"])
	var entry: Dictionary = {}
	for option in Deeds.options(c, data(), "bandit_camp", {}):
		if option["deed"]["id"] == "extort_bandit_lord":
			entry = option
	assert_true(entry["disabled"])
	assert_true(String(entry["reason"]) != "")
	c.realm_index = data().realm_index_of("qi_refining")
	assert_eq(Deeds.check(c, data(), deed, {}), "")


func test_deed_with_enemy_reports_danger() -> void:
	var c := new_character()
	for option in Deeds.options(c, data(), "bandit_camp", {}):
		var has_enemy: bool = option["deed"].has("enemy")
		assert_eq(String(option["danger"]) != "", has_enemy, "danger only for deeds with a fight")
	assert_true(data().deeds["free_bandit_captives"].has("enemy"))


func test_deed_validation() -> void:
	var d := GameData.new()
	d.items = data().items
	d.enemies = data().enemies
	d.realms = data().realms
	d.sects = data().sects
	d.professions = data().professions
	d.profession_rank_names = data().profession_rank_names
	d.deeds = {"a": {"id": "a", "enemy": "nobody", "requires": {"min_realm": "nowhere", "height": 3}, "effects": {}}}
	assert_eq(Deeds.validate(d).size(), 3)
	d.deeds = data().deeds
	assert_eq(Deeds.validate(d).size(), 0)


func test_forged_gear_sells_back_for_at_least_its_materials() -> void:
	# G-004d: a smith who sells what they forge should at least break even.
	for recipe: Dictionary in data().recipes.values():
		if recipe["profession"] != "blacksmith":
			continue
		var item_id: String = recipe["output"]["item"]
		var material := Items.material_value(data(), item_id)
		assert_true(Items.sell_price(data(), item_id) >= floori(material), "%s sells for %d, materials cost %.0f" % [item_id, Items.sell_price(data(), item_id), material])


func test_deed_cooldown_blocks_then_allows() -> void:
	var c := new_character()
	assert_true(Deeds.perform(c, data(), "rob_villager", {}, 100)["ok"])
	var deed: Dictionary = data().deeds["rob_villager"]
	assert_eq(Deeds.check(c, data(), deed, {}, 110), "You did this recently. Try again in 80 days.")
	assert_false(Deeds.perform(c, data(), "rob_villager", {}, 110)["ok"])
	assert_eq(Deeds.check(c, data(), deed, {}, 190), "")
	assert_true(Deeds.perform(c, data(), "rob_villager", {}, 190)["ok"])


func test_once_deed_is_blocked_forever() -> void:
	var c := new_character()
	var deed: Dictionary = data().deeds["con_the_poisoner"]
	assert_true(Deeds.perform(c, data(), "con_the_poisoner", {}, 5)["ok"])
	assert_eq(Deeds.check(c, data(), deed, {}, 99999), "You have already done this.")


func test_deed_days_survive_save_and_load() -> void:
	var c := new_character()
	Deeds.perform(c, data(), "help_villager", {}, 42)
	var loaded := CharacterData.from_dict(c.to_dict())
	assert_eq(int(loaded.deed_days["help_villager"]), 42)
	assert_eq(CharacterData.from_dict({}).deed_days.size(), 0)


func test_game_state_deed_cooldown() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var c := new_character()
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	gs.perform_deed("donate_stones")
	var after_first: int = c.inventory.get("spirit_stone", 0)
	gs.perform_deed("donate_stones")
	assert_eq(c.inventory.get("spirit_stone", 0), after_first, "second donation is refused within 30 days")


func test_material_value_cache_matches_uncached() -> void:
	var d := data()
	for item_id: String in d.items:
		var cached := Items.material_value(d, item_id)
		assert_almost_eq(cached, Items.compute_material_value(d, item_id))
		assert_almost_eq(Items.material_value(d, item_id), cached)


## SHOP-003: festival goods only reach an untagged merchant in their season.
func test_festival_goods_in_season_only() -> void:
	var d := data()
	var zongzi: Dictionary = d.items["zongzi"]
	var month1 := 0
	var month5 := 4 * Calendar.DAYS_PER_MONTH + 5
	var month4_end := 4 * Calendar.DAYS_PER_MONTH - 1
	assert_false(Items.merchant_sells(d, zongzi, [], 0, month1), "no zongzi in month 1")
	assert_true(Items.merchant_sells(d, zongzi, [], 0, month5), "zongzi in month 5")
	assert_true(Items.merchant_sells(d, zongzi, [], 0, 3 * Calendar.DAYS_PER_MONTH + 2), "30 days ahead")
	assert_true(Items.merchant_sells(d, zongzi, [], 0, month4_end))
	assert_false(Items.merchant_sells(d, zongzi, [], 0, 5 * Calendar.DAYS_PER_MONTH + 20), "festival is over")
	assert_true(Items.merchant_sells(d, zongzi, [], 0), "no day = no check")
	assert_false(Items.shop_stock(d, 0, [], month1).has("zongzi"))
	assert_true(Items.shop_stock(d, 0, [], month5).has("zongzi"))
	assert_true(Items.merchant_sells(d, d.items["qi_gathering_pill"], [], 0, month1), "ordinary goods unchanged")
	assert_eq(Items.festival_problem(d, {"id": "x", "festival": "nope"}) == "", false, "unknown festival id is an error")
	assert_eq(Items.festival_problem(d, zongzi), "")


## SIM-400: a deed that asks for a profession is hidden without it, greyed below its rank, usable at it.
func test_profession_gated_deed() -> void:
	var d := data()
	d.deeds["t_house_call"] = {"id": "t_house_call", "name": "Set a villager's bones", "context": "bandit_camp", "days": 1,
		"requires": {"profession": {"id": "doctor", "min_rank": 1}}, "effects": {"items": {"spirit_stone": 5}}}
	var c := new_character()
	var listed := func(ch: CharacterData) -> Dictionary:
		for o in Deeds.options(ch, d, "bandit_camp", {}):
			if o["deed"]["id"] == "t_house_call":
				return o
		return {}
	assert_true(listed.call(c).is_empty(), "hidden without the profession")
	assert_true(Deeds.check(c, d, d.deeds["t_house_call"], {}).begins_with("Needs "))
	c.professions["doctor"] = {"rank": 0, "xp": 0.0}
	var o: Dictionary = listed.call(c)
	assert_true(o["disabled"])
	assert_true(String(o["reason"]).begins_with("Needs "), o["reason"])
	c.professions["doctor"] = {"rank": 1, "xp": 0.0}
	assert_false(listed.call(c)["disabled"])
	var before := c.item_count("spirit_stone")
	assert_true(Deeds.perform(c, d, "t_house_call", {})["ok"])
	assert_eq(c.item_count("spirit_stone"), before + 5)
	d.deeds["t_bad1"] = {"id": "t_bad1", "context": "x", "days": 1, "requires": {"profession": {"id": "nope"}}, "effects": {}}
	d.deeds["t_bad2"] = {"id": "t_bad2", "context": "x", "days": 1, "requires": {"profession": {"id": "doctor", "min_rank": -1}}, "effects": {}}
	var errs := Deeds.validate(d)
	var n := 0
	for e in errs:
		if "t_bad" in e:
			n += 1
	assert_eq(n, 2, str(errs))
	for k in ["t_house_call", "t_bad1", "t_bad2"]:
		d.deeds.erase(k)


## C-602: every Doctor house call resolves to a region place; non-Doctors see none; rank gates grey the rest.
func test_doctor_house_calls() -> void:
	var d := data()
	var calls: Array = []
	for deed in d.deeds.values():
		if String(deed.get("requires", {}).get("profession", {}).get("id", "")) == "doctor":
			calls.append(deed)
	assert_eq(calls.size(), 5)
	var contexts: Dictionary = {}
	for region in d.regions.values():
		for place in region.get("places", []):
			if place.has("deed_context"):
				contexts[String(place["deed_context"])] = true
	for deed in calls:
		assert_true(contexts.has(String(deed["context"])), "no place for %s" % deed["id"])
		assert_true(String(deed.get("result", "")).length() <= 140)
	var c := new_character()
	for deed in calls:
		for o in Deeds.options(c, d, String(deed["context"]), {}):
			assert_false(String(o["deed"]["id"]).begins_with("hc_"), "non-Doctor sees %s" % o["deed"]["id"])
	c.professions["doctor"] = {"rank": 0, "xp": 0.0}
	var enabled := 0
	var greyed := 0
	var seen: Dictionary = {}
	for deed in calls:
		if seen.has(deed["context"]):
			continue
		seen[deed["context"]] = true
		for o in Deeds.options(c, d, String(deed["context"]), {}):
			if not String(o["deed"]["id"]).begins_with("hc_"):
				continue
			if o["disabled"]:
				greyed += 1
				assert_true(String(o["reason"]).begins_with("Needs "))
			else:
				enabled += 1
	assert_eq(enabled, 3)
	assert_eq(greyed, 2)
