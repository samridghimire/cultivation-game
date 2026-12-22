extends TestCase
## Alchemy: success chance, ingredient checks, refining and the GameState action.


func _alchemist(rank: int = 0, comprehension: int = 10, learn_all: bool = true) -> CharacterData:
	var c := new_character()
	c.inventory = {}
	c.attributes["comprehension"] = comprehension
	if rank > 0:
		c.professions["alchemist"] = {"rank": rank, "xp": 0.0}
	if learn_all:
		for recipe_id in data().recipes:
			Alchemy.learn(c, data(), recipe_id)
	return c


func _stock(c: CharacterData, recipe_id: String, batches: int = 1) -> void:
	var ingredients: Dictionary = data().recipes[recipe_id]["ingredients"]
	for item_id in ingredients:
		c.add_item(item_id, int(ingredients[item_id]) * batches)


func test_recipes_load() -> void:
	assert_true(data().recipes.has("qi_gathering_pill"))
	assert_true(data().load_errors.is_empty(), ", ".join(data().load_errors))


func test_chance_grows_with_rank_and_comprehension() -> void:
	var base := Alchemy.success_chance(_alchemist(), data(), "qi_gathering_pill")
	assert_almost_eq(base, float(data().alchemy["base_chance"]))
	assert_gt(Alchemy.success_chance(_alchemist(3), data(), "qi_gathering_pill"), base)
	assert_gt(Alchemy.success_chance(_alchemist(0, 15), data(), "qi_gathering_pill"), base)
	assert_gt(base, Alchemy.success_chance(_alchemist(0, 5), data(), "qi_gathering_pill"))


func test_chance_is_clamped() -> void:
	var t := data().alchemy
	assert_almost_eq(Alchemy.success_chance(_alchemist(10, 30), data(), "qi_gathering_pill"), float(t["max_chance"]))
	assert_almost_eq(Alchemy.success_chance(_alchemist(0, 0), data(), "jade_marrow_pill"), float(t["min_chance"]))


func test_harder_recipes_are_less_likely() -> void:
	var c := _alchemist(4)
	assert_gt(Alchemy.success_chance(c, data(), "qi_gathering_pill"), Alchemy.success_chance(c, data(), "jade_marrow_pill"))


func test_check_rank_and_ingredients() -> void:
	var c := _alchemist()
	assert_true(Alchemy.check(c, data(), "qi_gathering_pill").begins_with("Missing"))
	_stock(c, "qi_gathering_pill")
	assert_eq(Alchemy.check(c, data(), "qi_gathering_pill"), "")
	_stock(c, "jade_marrow_pill")
	assert_true(Alchemy.check(c, data(), "jade_marrow_pill").begins_with("Requires"))
	assert_true(Alchemy.check(c, data(), "no_such_recipe") != "")


func test_starter_recipes_are_known_without_learning() -> void:
	var c := _alchemist(0, 10, false)
	var known := Alchemy.known_recipes(c, data())
	assert_true(known.has("qi_gathering_pill"))
	assert_true(known.has("bone_setting_salve"))
	assert_false(known.has("meridian_mending_pill"))
	assert_false(Alchemy.known_recipes(_alchemist(10, 10, false), data()).has("jade_marrow_pill"), "rank alone teaches nothing")


func test_unlearned_recipe_cannot_be_refined() -> void:
	var c := _alchemist(2, 10, false)
	_stock(c, "meridian_mending_pill")
	assert_true(Alchemy.check(c, data(), "meridian_mending_pill").begins_with("You have not learned"))
	assert_false(Alchemy.refine(c, data(), "meridian_mending_pill", seeded_rng())["ok"])
	assert_true(Alchemy.learn(c, data(), "meridian_mending_pill"))
	assert_eq(Alchemy.check(c, data(), "meridian_mending_pill"), "")


func test_learning_ignores_rank_but_refining_does_not() -> void:
	var c := _alchemist(0, 10, false)
	assert_eq(Alchemy.can_learn(c, data(), "jade_marrow_pill"), "")
	assert_true(Alchemy.learn(c, data(), "jade_marrow_pill"))
	assert_true(Alchemy.known_recipes(c, data()).has("jade_marrow_pill"))
	_stock(c, "jade_marrow_pill")
	assert_true(Alchemy.check(c, data(), "jade_marrow_pill").begins_with("Requires"))


func test_cannot_learn_twice_or_unknown() -> void:
	var c := _alchemist(0, 10, false)
	assert_true(Alchemy.can_learn(c, data(), "qi_gathering_pill").begins_with("You already know"), "starter recipe")
	assert_true(Alchemy.learn(c, data(), "meridian_mending_pill"))
	assert_false(Alchemy.learn(c, data(), "meridian_mending_pill"))
	assert_eq(c.known_recipes.size(), 1)
	assert_true(Alchemy.can_learn(c, data(), "no_such_recipe") != "")


func test_recipe_scroll_teaches_recipe() -> void:
	var c := _alchemist(0, 10, false)
	c.add_item("recipe_meridian_mending_pill", 1)
	var result := Items.use(c, data(), "recipe_meridian_mending_pill", {})
	assert_true(result["ok"], str(result))
	assert_true(Alchemy.knows(c, data(), "meridian_mending_pill"))
	assert_eq(c.item_count("recipe_meridian_mending_pill"), 0)
	c.add_item("recipe_meridian_mending_pill", 1)
	assert_false(Items.use(c, data(), "recipe_meridian_mending_pill", {})["ok"], "already known")
	assert_eq(c.item_count("recipe_meridian_mending_pill"), 1, "scroll kept when nothing to learn")


func test_every_non_starter_recipe_has_a_scroll() -> void:
	var taught := {}
	for item: Dictionary in data().items.values():
		var recipe_id: String = item.get("effects", {}).get("learn_recipe", "")
		if recipe_id != "":
			taught[recipe_id] = true
	for recipe: Dictionary in data().recipes.values():
		if not recipe.get("starter", false):
			assert_true(taught.has(recipe["id"]), "no scroll teaches %s" % recipe["id"])


func test_known_recipes_survive_save() -> void:
	var c := _alchemist(0, 10, false)
	Alchemy.learn(c, data(), "foundation_establishment_pill")
	var loaded := CharacterData.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	assert_true(Alchemy.knows(loaded, data(), "foundation_establishment_pill"))
	assert_false(Alchemy.knows(loaded, data(), "jade_marrow_pill"))


func test_old_save_keeps_rank_recipes() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	var c := CharacterFactory.create("Elder Alchemist", gs.data, seeded_rng())
	c.professions["alchemist"] = {"rank": 2, "xp": 0.0}
	gs.start_session(c)
	var save: Dictionary = gs.to_save_dict()
	save["player"].erase("known_recipes")
	gs.load_save_dict(JSON.parse_string(JSON.stringify(save)))
	assert_true(Alchemy.knows(gs.player, gs.data, "foundation_establishment_pill"))
	assert_false(Alchemy.knows(gs.player, gs.data, "jade_marrow_pill"))
	gs.end_session()


func test_game_state_use_recipe_scroll() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	var c := CharacterFactory.create("Scholar", gs.data, seeded_rng())
	gs.start_session(c)
	c.add_item("recipe_foundation_establishment_pill", 1)
	gs.use_item("recipe_foundation_establishment_pill")
	assert_true(Alchemy.knows(c, gs.data, "foundation_establishment_pill"))
	assert_true(Alchemy.known_recipes(c, gs.data).has("foundation_establishment_pill"))
	gs.end_session()


func test_refine_without_ingredients_changes_nothing() -> void:
	var c := _alchemist()
	var result := Alchemy.refine(c, data(), "qi_gathering_pill", seeded_rng())
	assert_false(result["ok"])
	assert_eq(Professions.xp_of(c, "alchemist"), 0.0)


func test_refine_success_and_failure() -> void:
	var recipe: Dictionary = data().recipes["qi_gathering_pill"]
	var c := _alchemist()
	_stock(c, "qi_gathering_pill", 40)
	var rng := seeded_rng()
	var successes := 0
	var failures := 0
	for i in 40:
		var pills_before := c.item_count("qi_gathering_pill")
		var xp_before := Professions.xp_of(c, "alchemist") + Professions.rank_of(c, "alchemist") * 10000.0
		var result := Alchemy.refine(c, data(), "qi_gathering_pill", rng)
		assert_true(result["ok"])
		assert_eq(result["days"], int(recipe["days"]))
		if result["great"]:
			successes += 1
		elif result["success"]:
			successes += 1
			assert_eq(c.item_count("qi_gathering_pill") - pills_before, int(recipe["output"]["count"]))
			assert_almost_eq(result["xp"], float(recipe["xp"]))
		else:
			failures += 1
			assert_eq(c.item_count("qi_gathering_pill"), pills_before)
			assert_almost_eq(result["xp"], float(recipe["xp"]) * float(data().alchemy["failure_xp_fraction"]))
		assert_gt(Professions.xp_of(c, "alchemist") + Professions.rank_of(c, "alchemist") * 10000.0, xp_before)
	assert_gt(successes, 0)
	assert_gt(failures, 0)
	for item_id in recipe["ingredients"]:
		assert_eq(c.item_count(item_id), 0, "all ingredients consumed, success or not")


func test_refining_is_deterministic() -> void:
	var a := _alchemist()
	var b := _alchemist()
	_stock(a, "qi_gathering_pill", 10)
	_stock(b, "qi_gathering_pill", 10)
	var rng_a := seeded_rng(7)
	var rng_b := seeded_rng(7)
	for i in 10:
		assert_eq(Alchemy.refine(a, data(), "qi_gathering_pill", rng_a)["success"], Alchemy.refine(b, data(), "qi_gathering_pill", rng_b)["success"])


func test_great_chance_scales_with_success_chance() -> void:
	assert_almost_eq(Alchemy.great_chance(_alchemist(), data(), "qi_gathering_pill"), 0.0)  # no great success at base chance
	var master := _alchemist(10, 30)
	var great := Alchemy.great_chance(master, data(), "qi_gathering_pill")
	var t := data().alchemy
	assert_almost_eq(great, (float(t["max_chance"]) - float(t["great_threshold"])) * float(t["great_scale"]))
	assert_gt(Alchemy.success_chance(master, data(), "qi_gathering_pill"), great)
	assert_almost_eq(Alchemy.great_chance(master, data(), "no_such_recipe"), 0.0)


func test_great_chance_needs_great_output() -> void:
	var recipe: Dictionary = data().recipes["qi_gathering_pill"]
	var saved: Dictionary = recipe["great_output"]
	recipe.erase("great_output")
	assert_almost_eq(Alchemy.great_chance(_alchemist(10, 30), data(), "qi_gathering_pill"), 0.0)
	recipe["great_output"] = saved


func test_great_success_yields_great_output() -> void:
	var recipe: Dictionary = data().recipes["qi_gathering_pill"]
	var great_item: String = recipe["great_output"]["item"]
	var c := _alchemist(10, 30)
	_stock(c, "qi_gathering_pill", 60)
	var rng := seeded_rng()
	var greats := 0
	var normals := 0
	for i in 60:
		var great_before := c.item_count(great_item)
		var normal_before := c.item_count("qi_gathering_pill")
		var result := Alchemy.refine(c, data(), "qi_gathering_pill", rng)
		if result["great"]:
			greats += 1
			assert_true(result["success"], "a great success is a success")
			assert_eq(result["item"], great_item)
			assert_eq(c.item_count(great_item) - great_before, int(recipe["great_output"]["count"]))
			assert_eq(c.item_count("qi_gathering_pill"), normal_before)
		elif result["success"]:
			normals += 1
			assert_eq(c.item_count(great_item), great_before)
	assert_gt(greats, 0)
	assert_gt(normals, 0)


func test_great_outputs_are_valid_items() -> void:
	for recipe: Dictionary in data().recipes.values():
		if recipe.has("great_output"):
			assert_true(data().items.has(recipe["great_output"]["item"]), recipe["id"])


func test_game_state_great_refine() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	var c := CharacterFactory.create("Alchemist", gs.data, seeded_rng())
	gs.start_session(c)
	c.attributes["comprehension"] = 30
	c.professions["alchemist"] = {"rank": 10, "xp": 0.0}
	var great_item: String = gs.data.recipes["qi_gathering_pill"]["great_output"]["item"]
	var ingredients: Dictionary = gs.data.recipes["qi_gathering_pill"]["ingredients"]
	for i in 30:
		for item_id in ingredients:
			c.add_item(item_id, int(ingredients[item_id]))
		gs.refine("qi_gathering_pill")
	assert_gt(c.item_count(great_item), 0, "a master alchemist eventually refines a superior pill")
	gs.end_session()


func test_game_state_refine() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	var clock := tree.root.get_node("GameClock")
	var c := CharacterFactory.create("Alchemist", gs.data, seeded_rng())
	gs.start_session(c)
	gs.refine("qi_gathering_pill")
	assert_eq(clock.total_days, 0, "no time passes without ingredients")
	var ingredients: Dictionary = gs.data.recipes["qi_gathering_pill"]["ingredients"]
	for item_id in ingredients:
		c.add_item(item_id, int(ingredients[item_id]))
	gs.refine("qi_gathering_pill")
	assert_eq(clock.total_days, int(gs.data.recipes["qi_gathering_pill"]["days"]))
	assert_gt(Professions.xp_of(c, "alchemist"), 0.0)
	for item_id in ingredients:
		assert_eq(c.item_count(item_id), 0)
	gs.end_session()


func test_scroll_recipes_lists_carried_unknown_scrolls() -> void:
	var c := new_character()
	c.inventory = {}
	assert_true(Alchemy.scroll_recipes(c, data(), "alchemist").is_empty())
	c.add_item("recipe_meridian_mending_pill", 1)
	assert_eq(Alchemy.scroll_recipes(c, data(), "alchemist"), {"meridian_mending_pill": "recipe_meridian_mending_pill"})
	assert_true(Alchemy.scroll_recipes(c, data(), "blacksmith").is_empty())
	Alchemy.learn(c, data(), "meridian_mending_pill")
	assert_true(Alchemy.scroll_recipes(c, data(), "alchemist").is_empty())


func test_recipe_margin() -> void:
	var d := data()
	var m := Alchemy.recipe_margin(d, "qi_gathering_pill")
	var cost := 2 * int(d.items["spirit_herb"]["price"]) + int(d.items["dew_grass"]["price"])
	assert_eq(m["cost"], cost)
	assert_eq(m["value"], int(d.recipes["qi_gathering_pill"]["output"]["count"]) * Items.sell_price(d, "qi_gathering_pill"))
	var sword := Alchemy.recipe_margin(d, "iron_sword")
	assert_eq(sword["cost"], 22)
	assert_eq(sword["value"], 29)
	var none := Alchemy.recipe_margin(d, "no_such_recipe")
	assert_eq(none["cost"], 0)
	assert_eq(none["value"], 0)


func test_first_rank_recipes_pay_for_their_ingredients() -> void:
	for recipe_id in data().recipes:
		var r: Dictionary = data().recipes[recipe_id]
		if int(r.get("min_rank", 0)) > 1:
			continue
		var m := Alchemy.recipe_margin(data(), recipe_id)
		var out: Dictionary = r["output"]
		assert_true(int(m["value"]) >= int(m["cost"]), "%s sells for %d but costs %d" % [recipe_id, m["value"], m["cost"]])
		if r.has("great_output"):
			assert_true(int(r["great_output"]["count"]) >= int(out["count"]), "%s great_output count below output" % recipe_id)


func test_recipe_uses_names_recipes_a_gather_table_feeds() -> void:
	var c := _alchemist(0, 10, false)
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	var table: Array = [{"item": "spirit_herb", "weight": 1}, {"item": "", "weight": 1}]
	var uses := Alchemy.recipe_uses(c, data(), table)
	assert_true(uses.has(String(data().recipes["qi_gathering_pill"]["name"])), "starter pill uses spirit herb")
	assert_true(uses.size() <= 3, "capped at 3")
	assert_true(Alchemy.recipe_uses(_alchemist(0, 10, false), data(), table).is_empty(), "no profession, no list")
	assert_true(Alchemy.recipe_uses(c, data(), []).is_empty(), "empty table")
	var all := Alchemy.recipe_uses(_alchemist(1), data(), [{"item": "spirit_herb", "weight": 1}, {"item": "dew_grass", "weight": 1}, {"item": "qi_condensing_grass", "weight": 1}])
	assert_true(all.size() <= 3)


## GUIDE-050: shortfall_cost prices only what the pack lacks.
func test_shortfall_cost() -> void:
	var d := data()
	var c := CharacterData.new()
	var full := int(Alchemy.recipe_margin(d, "qi_gathering_pill")["cost"])
	assert_eq(Alchemy.shortfall_cost(c, d, "qi_gathering_pill"), full, "empty pack = full cost")
	c.inventory = {"spirit_herb": 2}
	assert_eq(Alchemy.shortfall_cost(c, d, "qi_gathering_pill"), int(d.items["dew_grass"].get("price", 0)), "only the missing part")
	c.inventory = {"spirit_herb": 2, "dew_grass": 1}
	assert_eq(Alchemy.shortfall_cost(c, d, "qi_gathering_pill"), 0, "everything in the pack")
	assert_eq(Alchemy.shortfall_cost(c, d, "no_such_recipe"), 0)


func test_margin_line_reads_recipe_margin() -> void:
	var margin := Alchemy.recipe_margin(data(), "qi_gathering_pill")
	var text := Alchemy.margin_line(data(), "qi_gathering_pill")
	assert_true(text.contains("cost about %d " % margin["cost"]))
	assert_true(text.contains("sells for about %d." % margin["value"]))
	assert_eq(text.ends_with("Gathered herbs make it pay."), margin["value"] < margin["cost"])


func test_margin_line_names_gathered_materials_for_non_herbs() -> void:
	var d := data()
	var checked := false
	for recipe_id: String in d.recipes:
		var margin := Alchemy.recipe_margin(d, recipe_id)
		if int(margin["value"]) >= int(margin["cost"]) or not d.recipes[recipe_id]["ingredients"].has("iron_essence"):
			continue
		var stones := int(d.recipes[recipe_id]["ingredients"].get("spirit_stone", 0))
		if int(margin["value"]) <= stones:
			continue
		assert_true(Alchemy.margin_line(d, recipe_id).ends_with("Gathered materials make it pay."), recipe_id)
		checked = true
		break
	if not checked:
		return # no loss-making ore recipe in the data


func test_margin_line_has_no_suffix_when_output_pays() -> void:
	var d := data()
	var checked := false
	for recipe_id: String in d.recipes:
		var margin := Alchemy.recipe_margin(d, recipe_id)
		if int(margin["value"]) >= int(margin["cost"]):
			assert_false(Alchemy.margin_line(d, recipe_id).contains("make it pay"), recipe_id)
			checked = true
	assert_true(checked)


## SIM-262: a month of the first starter recipes (herbs gathered, so only non-herb ingredients cost stones)
## must net at least 1.3x a month of odd jobs, so crafting is worth the workshop days (Alchemy.recipe_margin
## uses sell prices; the sim tests/sim/profession_income.gd measures the gathering days too).
func test_first_starter_recipes_beat_odd_jobs() -> void:
	var c := _alchemist(0, 10, false)
	var odd_jobs: int = Professions.work_preview(c, data(), "alchemist", Calendar.DAYS_PER_MONTH)["income"]
	assert_true(odd_jobs > 0)
	for recipe_id: String in ["qi_gathering_pill", "bone_setting_salve"]:
		var recipe: Dictionary = data().recipes[recipe_id]
		var margin := Alchemy.recipe_margin(data(), recipe_id)
		var stones_spent := int(recipe["ingredients"].get("spirit_stone", 0))
		var batches := int(Calendar.DAYS_PER_MONTH / int(recipe["days"]))
		var net := (int(margin["value"]) - stones_spent) * batches
		assert_true(float(net) >= 1.3 * float(odd_jobs), "%s nets %d a month against odd jobs %d" % [recipe_id, net, odd_jobs])
