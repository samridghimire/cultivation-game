extends TestCase
## Item effect descriptions (WU-033).


## WU-033: every effect any item uses is described, and never as raw ids.
func test_describe_effects_covers_every_item_effect() -> void:
	var d := data()
	for id: String in d.items:
		var effects: Dictionary = d.items[id].get("effects", {})
		var lines := Items.describe_effects(effects, d)
		var describable := effects.keys().filter(func(k: String) -> bool: return k != "breakthrough_realm" and k != "set_flag" and k != "clear_flag" and k != "witnessed")
		if not describable.is_empty():
			assert_true(lines.size() > 0, "%s: %s has no description line" % [id, str(effects)])
		for line in lines:
			assert_false(line.contains("_") or line.contains("%s") or line.contains("%d") or line.contains("{"), "%s: raw text in '%s'" % [id, line])


func test_describe_effects_new_kinds() -> void:
	var d := data()
	var recipe_id: String = d.recipes.keys()[0]
	assert_eq(Items.describe_effects({"learn_recipe": recipe_id}, d)[0], "Teaches the recipe: %s" % d.recipes[recipe_id]["name"])
	assert_true(Items.describe_effects({"dao_insight": "dao_of_slaughter"}, d)[0].begins_with("A glimpse of the"))
	assert_eq(Items.describe_effects({"attributes": {"comprehension": 2}}, d)[0], "+2 Comprehension")
	assert_eq(Items.describe_effects({"buff": {"id": "x", "name": "X", "days": 7, "mults": {"max_hp": 0.2, "attack": 0.6}}}, d)[0], "+20% max hp, +60% attack for 7 days")
	var sect_id: String = d.sects.keys()[0]
	assert_eq(Items.describe_effects({"reputation": {sect_id: 5}}, d)[0], "+5 standing with %s" % d.sects[sect_id].name)


## C-023: every beast material drops from an enemy and sells to a merchant.
func test_beast_materials_are_dropped_and_bought() -> void:
	var d := data()
	var bought: Array = []
	for region: Dictionary in d.regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") == "merchant" and (place.get("buy_tags", []) as Array).has("beast_material"):
				bought.append(place)
	assert_true(bought.size() >= 4, "beast materials need buyers")
	var count := 0
	for id: String in d.items:
		if not (d.items[id].get("tags", []) as Array).has("beast_material"):
			continue
		count += 1
		var dropped := false
		for enemy: Dictionary in d.enemies.values():
			if enemy.get("rewards", {}).get("items", {}).has(id):
				dropped = true
		assert_true(dropped, "%s is dropped by no enemy" % id)
		var used := false
		for recipe: Dictionary in d.recipes.values():
			if (recipe.get("ingredients", {}) as Dictionary).has(id):
				used = true
		assert_true(used, "%s is an ingredient of no recipe" % id)
	assert_eq(count, 10)


## GUIDE-115: sell-all keeps herbs that feed cultivation; harmful pills keep today's behaviour.
func test_bulk_sell_keeps_qi_items() -> void:
	var c := new_character()
	c.inventory = {"spirit_herb": 3, "iron_essence": 2, "blood_demon_pill": 1}
	var ids := Items.bulk_sell_ids(c, data(), ["herb", "ore", "pill"], ["blood_art"])
	assert_eq(ids, ["iron_essence"])
	assert_true(Items.feeds_cultivation(data(), "spirit_herb"))
	assert_false(Items.feeds_cultivation(data(), "iron_essence"))
	assert_false(Items.feeds_cultivation(data(), "blood_demon_pill"), "stains the heart")
	assert_true(Items.use_warning(data(), "blood_demon_pill") != "", "so sell-all skipped it before too")


## RV-011: "sell all loot" keeps talismans readied for the next fight.
func test_bulk_sell_keeps_readied_talismans() -> void:
	var c := new_character()
	c.inventory = {"fire_strike_talisman": 3, "swift_wind_talisman": 2}
	c.readied_talismans = ["fire_strike_talisman"]
	var ids := Items.bulk_sell_ids(c, data(), ["talisman"])
	assert_true(ids.has("swift_wind_talisman"))
	assert_false(ids.has("fire_strike_talisman"), "readied")
	assert_eq(Items.bulk_sell_total(c, data(), ids), 2 * Items.sell_price(data(), "swift_wind_talisman"))


## WU-045: who buys an item and which recipes use it.
func test_buyers_and_recipes_using() -> void:
	var d := data()
	var places: Array[String] = []
	for b in Items.buyers(d, "boar_hide"):
		places.append(b["place_name"])
	assert_true(places.has("Merchant Sun"), str(places))
	assert_true(Items.recipes_using(d, "boar_hide").has("Boar Hide Jerkin"))
	assert_eq(Items.buyers(d, "no_such_item"), [])
	assert_eq(Items.recipes_using(d, "no_such_item").size(), 0)


## GUIDE-119: sell-all keeps what the sect's deliver missions need; a rogue's are sold.
func test_bulk_sell_keeps_deliver_needs() -> void:
	var c := new_character()
	c.realm_index = 1
	c.inventory = {"cold_iron": 2}
	var tags := ["herb", "ore", "pill", "equipment"]
	var rogue_ids := Items.bulk_sell_ids(c, data(), tags, [], Sects.deliver_needs(c, data()))
	assert_true(rogue_ids.has("cold_iron"), "a rogue sells them")
	Sects.join(c, data(), "azure_cloud_sect")
	var ids := Items.bulk_sell_ids(c, data(), tags, [], Sects.deliver_needs(c, data()))
	assert_false(ids.has("cold_iron"), "outer disciple keeps them")


## PERF-006: sources are cached per GameData; the cached answer equals a fresh scan and callers cannot corrupt it.
func test_sources_cache_matches_fresh_scan() -> void:
	var d := GameData.load_from_dir()
	for id: String in ["spirit_herb", "spirit_stone", "foundation_establishment_pill"]:
		if not d.items.has(id):
			continue
		var fresh := Items._compute_sources(d, id)
		var first := Items._scan_sources(d, id)
		first.append("junk")
		assert_eq(Items._scan_sources(d, id), fresh, "cached sources for %s match a fresh scan" % id)

## ITEM-003: realm-gated pills refuse below their realm and are not consumed.
func test_realm_gated_pills() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 8
	c.inventory = {"cloud_mist_qi_pill": 1}
	var qi_before := c.qi
	var r := Items.use(c, d, "cloud_mist_qi_pill", {})
	assert_false(r["ok"])
	assert_true("Foundation" in String(r["reason"]), String(r["reason"]))
	assert_eq(c.item_count("cloud_mist_qi_pill"), 1)
	assert_eq(c.qi, qi_before)
	c.realm_index = 2
	c.stage = 1
	assert_eq(Items.realm_block(c, d, "cloud_mist_qi_pill"), "")
	assert_true(Items.use(c, d, "cloud_mist_qi_pill", {})["ok"])
	assert_true(c.qi > qi_before)
	c.inventory = {"earth_marrow_essence_pill": 1}
	assert_false(Items.use(c, d, "earth_marrow_essence_pill", {})["ok"])
	assert_eq(Items.realm_block(c, d, "moon_cake"), "")


func test_item_min_realm_is_validated() -> void:
	var d := GameData.load_from_dir()
	d.items["moon_cake"]["min_realm"] = "nope"
	d.items["paper_lantern"]["min_realm"] = "qi_refining"
	d.load_errors.clear()
	d._validate()
	var text := "\n".join(d.load_errors)
	assert_true("unknown min_realm 'nope'" in text, text)
	assert_true("Item 'paper_lantern': min_realm needs a usable item" in text, text)


## MARKET-001: seasonal herbs are cheaper in their season and dearer outside it.
func test_seasonal_mult_in_and_out_of_season() -> void:
	var d := data()
	assert_eq(Items.harvest_seasons(d, "spirit_herb"), ["spring"])
	assert_eq(Items.seasonal_mult(d, "spirit_herb", "spring"), 0.85)
	assert_eq(Items.seasonal_mult(d, "spirit_herb", "winter"), 1.2)
	assert_eq(Items.seasonal_mult(d, "dew_grass", "winter"), 1.0)  # no seasonal entry
	assert_eq(Items.seasonal_mult(d, "spirit_herb", ""), 1.0)
	assert_eq(Items.seasonal_note(d, "spirit_herb", "spring"), "In season: cheaper now")
	assert_eq(Items.seasonal_note(d, "spirit_herb", "autumn"), "Out of season: dearer")
	assert_eq(Items.seasonal_note(d, "dew_grass", "autumn"), "")


func test_seasonal_prices_move_buy_and_sell() -> void:
	var d := data()
	var c := CharacterData.new()
	assert_eq(Reputation.buy_price(c, d, "spirit_herb", "", 1.0, ""), 6)
	assert_eq(Reputation.buy_price(c, d, "spirit_herb", "", 1.0, "spring"), 5)
	assert_eq(Reputation.buy_price(c, d, "spirit_herb", "", 1.0, "winter"), 7)
	assert_eq(Items.sell_price(d, "spirit_herb"), 3)
	assert_eq(Items.sell_price(d, "spirit_herb", "spring"), 3)
	assert_eq(Items.sell_price(d, "spirit_herb", "winter"), 4)
	assert_eq(Items.sell_price(d, "dew_grass", "winter"), Items.sell_price(d, "dew_grass"))


func test_validate_seasonal_prices() -> void:
	var errors: Array[String] = []
	Items.validate_seasonal_prices({"in_season_mult": 0.85, "out_of_season_mult": 1.2}, errors)
	Items.validate_seasonal_prices({}, errors)
	assert_eq(errors.size(), 0)
	Items.validate_seasonal_prices({"in_season_mult": 0.1, "out_of_season_mult": 1.2}, errors)
	Items.validate_seasonal_prices({"in_season_mult": 0.9}, errors)
	Items.validate_seasonal_prices({"bogus": 1.0, "in_season_mult": 0.9, "out_of_season_mult": 1.1}, errors)
	assert_eq(errors.size(), 3)


## GUIDE-204: season_trend is +1 out of season (dearer), -1 in season, 0 for flat items or no season; case-insensitive.
func test_season_trend() -> void:
	var d := data()
	assert_eq(Items.season_trend(d, "spirit_herb", "winter"), 1)
	assert_eq(Items.season_trend(d, "spirit_herb", "Winter"), 1)
	assert_eq(Items.season_trend(d, "spirit_herb", "spring"), -1)
	assert_eq(Items.season_trend(d, "spirit_herb", "Spring"), -1)
	assert_eq(Items.season_trend(d, "spirit_herb", ""), 0)
	assert_eq(Items.season_trend(d, "iron_essence", "winter"), 0)


## C-597: Merchant Sun is a village store (nothing above 150 stones); the dear pills are sold at the Village Apothecary,
## and the Foundation Establishment pill is sold within 6 route days of Qingshi.
func test_merchant_sun_sells_nothing_dear_and_the_foundation_pill_is_near() -> void:
	var d := data()
	var sun := {}
	for p: Dictionary in d.regions["qingshi_village"]["places"]:
		if p.get("display_name", "") == "Merchant Sun":
			sun = p
	assert_eq(int(sun.get("max_price", 0)), 150)
	for id in Items.shop_stock(d, int(sun["max_price"]), sun.get("stock_tags", [])):
		assert_true(int(d.items[id]["price"]) <= 150, "%s is dear for Sun" % id)
	var c := new_character()
	var found := false
	for rid: String in d.regions:
		var days := 0 if rid == "qingshi_village" else Guidance.route_days(c, d, "qingshi_village", rid, true)
		if days < 0 or days > 6:
			continue
		for p: Dictionary in d.regions[rid]["places"]:
			if p.get("type", "") == "merchant" and Items.merchant_sells(d, d.items["foundation_establishment_pill"], p.get("stock_tags", []), int(p.get("max_price", 0))):
				found = true
	assert_true(found, "no shop within 6 days sells the Foundation Establishment pill")


## C-600: no Qingshi seller lists an item above 5000 stones, the Apothecary keeper has an original surname, and every
## item that is sold anywhere is still sold somewhere (checked against the Apothecary's cut).
func test_qingshi_apothecary_sells_only_what_a_villager_can_use() -> void:
	var d := data()
	var apothecary := {}
	for p: Dictionary in d.regions["qingshi_village"]["places"]:
		if p.get("type", "") != "merchant":
			continue
		for id in Items.shop_stock(d, int(p.get("max_price", 0)), p.get("stock_tags", [])):
			assert_true(int(d.items[id]["price"]) <= 5000, "%s is dear for %s" % [id, p.get("display_name", "")])
		if p.get("display_name", "") == "Village Apothecary":
			apothecary = p
	assert_eq(String(apothecary.get("keeper", "")), "Apothecary Cui")
	for item: Dictionary in d.items.values():
		var elsewhere := false
		var anywhere := false
		for rid: String in d.regions:
			for p: Dictionary in d.regions[rid].get("places", []):
				if p.get("type", "") == "merchant" and Items.merchant_sells(d, item, p.get("stock_tags", []), int(p.get("max_price", 0))):
					anywhere = true
					if p.get("display_name", "") != "Village Apothecary":
						elsewhere = true
		assert_true(elsewhere or not anywhere, "%s lost its only seller" % item["id"])
