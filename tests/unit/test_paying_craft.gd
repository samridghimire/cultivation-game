## SIM-264: the Next steps 'Refine 3 <item> at <workshop>' line (Guidance.paying_craft_hint).
extends TestCase


func _alchemist() -> CharacterData:
	var c := new_character()
	c.inventory = {}
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	for recipe_id in data().recipes:
		Alchemy.learn(c, data(), recipe_id)
	return c


func _stock_all(c: CharacterData, recipe_id: String) -> void:
	var ingredients: Dictionary = data().recipes[recipe_id]["ingredients"]
	for item_id: String in ingredients:
		c.add_item(item_id, int(ingredients[item_id]))


func _paying_recipe(c: CharacterData) -> String:
	for recipe_id: String in data().recipes:
		var recipe: Dictionary = data().recipes[recipe_id]
		if String(recipe["profession"]) != "alchemist" or int(recipe.get("min_rank", 0)) > 0:
			continue
		var m := Alchemy.recipe_margin(data(), recipe_id)
		if float(m["value"]) >= 1.3 * float(m["cost"]):
			return recipe_id
	return ""


func test_shown_with_known_recipe_and_ingredients() -> void:
	var c := _alchemist()
	var recipe_id := _paying_recipe(c)
	assert_true(recipe_id != "", "a paying starter recipe exists")
	_stock_all(c, recipe_id)
	var line := Guidance.paying_craft_hint(c, data(), "qingshi_village", {}, 10)
	assert_true(line.begins_with("Refine "), line)
	assert_true(line.length() <= 90, line)


func test_short_form_names_the_net_of_three_batches() -> void:
	var c := _alchemist()
	var recipe_id := "qi_gathering_pill"
	_stock_all(c, recipe_id)
	var m := Alchemy.recipe_margin(data(), recipe_id)
	var net := (int(m["value"]) - int(m["cost"])) * 3
	var line := Guidance.paying_craft_hint(c, data(), "qingshi_village", {}, 10)
	# The workshop form is over 90 chars here, so the card uses "Refine <item>: +N net".
	assert_true(line.ends_with(": +%d net" % net) or line.ends_with("ingredients ~%d)" % (int(m["cost"]) * 3)), line)


func test_hidden_without_the_profession() -> void:
	var c := _alchemist()
	_stock_all(c, _paying_recipe(c))
	c.professions = {}
	assert_eq(Guidance.paying_craft_hint(c, data(), "qingshi_village", {}, 10), "")


func test_hidden_without_ingredients_or_seller() -> void:
	var c := _alchemist()
	c.inventory = {}
	assert_eq(Guidance.paying_craft_hint(c, data(), "withered_bone_marsh", {}, 10), "")


func test_hidden_when_net_below_ratio() -> void:
	var c := _alchemist()
	_stock_all(c, _paying_recipe(c))
	var saved := {}
	for recipe_id: String in data().recipes:
		saved[recipe_id] = int(data().recipes[recipe_id]["output"].get("count", 1))
		data().recipes[recipe_id]["output"]["count"] = 0
	var line := Guidance.paying_craft_hint(c, data(), "qingshi_village", {}, 10)
	for recipe_id: String in saved:
		data().recipes[recipe_id]["output"]["count"] = saved[recipe_id]
	assert_eq(line, "")


func test_blacksmith_line_uses_the_forge_verb() -> void:
	# REVIEW: the verb follows the recipe's profession, not always "Refine".
	var c := new_character()
	c.inventory = {}
	c.professions["blacksmith"] = {"rank": 0, "xp": 0.0}
	for recipe_id: String in data().recipes:
		if String(data().recipes[recipe_id]["profession"]) == "blacksmith":
			Alchemy.learn(c, data(), recipe_id)
			_stock_all(c, recipe_id)
	var line := Guidance.paying_craft_hint(c, data(), "qingshi_village", {}, 10)
	if line != "":
		assert_true(line.begins_with("Forge "), line)
	assert_false(line.begins_with("Refine "), line)


func test_batches_follow_what_can_be_supplied() -> void:
	# SIM-276: a single held batch with no seller reads 'Refine 1'; unsellable and empty-handed reads nothing.
	var c := _alchemist()
	var recipe_id := "qi_gathering_pill"
	_stock_all(c, recipe_id)
	assert_eq(Guidance.craft_batches(c, data(), "withered_bone_marsh", recipe_id, 10), 1)
	assert_true(Guidance.craft_batches(c, data(), "qingshi_village", recipe_id, 10) >= 1)
	var ingredients: Dictionary = data().recipes[recipe_id]["ingredients"]
	for item_id: String in ingredients:
		c.add_item(item_id, int(ingredients[item_id]))
	assert_eq(Guidance.craft_batches(c, data(), "withered_bone_marsh", recipe_id, 10), 2)
	c.inventory = {}
	assert_eq(Guidance.craft_batches(c, data(), "withered_bone_marsh", recipe_id, 10), 0)


func test_line_says_the_real_batch_count() -> void:
	# SIM-290: two held batches and no seller read 'Refine 2 ...', never 'Refine 3'.
	var c := _alchemist()
	var recipe_id := "qi_gathering_pill"
	_stock_all(c, recipe_id)
	_stock_all(c, recipe_id)
	var out_count := int(data().recipes[recipe_id]["output"].get("count", 1))
	var line := Guidance.paying_craft_hint(c, data(), "withered_bone_marsh", {}, 10)
	if line != "":
		assert_true(line.begins_with("Refine %d " % (2 * out_count)) or line.contains(":"), line)
		assert_false(line.begins_with("Refine %d " % (3 * out_count)) and out_count > 0, line)
	c.inventory = {}
	assert_eq(Guidance.paying_craft_hint(c, data(), "withered_bone_marsh", {}, 10), "", "no batch held, no line")
