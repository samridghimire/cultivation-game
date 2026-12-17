class_name Cooking
extends RefCounted
## FISH-002: home cooking. Anyone can turn simple ingredients (the fish from the pond) into a meal
## at a workshop or the Family Home, no profession needed. Meals are data/recipes.json `home_meals`:
## {id, name, ingredients {item: count}, output {item, count}, days}. Pure and deterministic.


static func meal(data: GameData, meal_id: String) -> Dictionary:
	for m: Dictionary in data.home_meals:
		if String(m["id"]) == meal_id:
			return m
	return {}


## COOK-001: true when the meal is not `taught` or `c` has learned it. A dish already cooked (cooked_meals,
## e.g. in a save from before it became taught) counts as known, and so does one whose friend lesson was already given
## (a save from before the lesson taught it, e.g. C-464's rain cap broth).
static func is_known(c: CharacterData, data: GameData, meal_id: String) -> bool:
	var m := meal(data, meal_id)
	return not bool(m.get("taught", false)) or c.known_dishes.has(meal_id) or int(c.cooked_meals.get(meal_id, 0)) > 0 \
		or Folk.dish_teacher(c, data, meal_id) != ""


## COOK-001: learns a taught meal. False if it does not exist, is not taught, or is already known.
static func learn(c: CharacterData, data: GameData, meal_id: String) -> bool:
	var m := meal(data, meal_id)
	if m.is_empty() or not bool(m.get("taught", false)) or is_known(c, data, meal_id):
		return false
	c.known_dishes.append(meal_id)
	return true


## COOK-001: the home meals `c` can cook (or see), in data order.
static func known_meals(c: CharacterData, data: GameData) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m: Dictionary in data.home_meals:
		if is_known(c, data, String(m["id"])):
			out.append(m)
	return out


## WU-482: how many taught dishes `c` has not learned yet.
static func unknown_taught_count(c: CharacterData, data: GameData) -> int:
	var n := 0
	for m: Dictionary in data.home_meals:
		if bool(m.get("taught", false)) and not is_known(c, data, String(m["id"])):
			n += 1
	return n


## "" if `c` can cook the meal now, else why not.
static func check(c: CharacterData, data: GameData, meal_id: String) -> String:
	var m := meal(data, meal_id)
	if m.is_empty():
		return "You do not know that dish."
	if not is_known(c, data, meal_id):
		return "You have not learned to cook that."
	var ingredients: Dictionary = m["ingredients"]
	for item_id: Variant in ingredients:
		var need := int(ingredients[item_id])
		if c.item_count(String(item_id)) < need:
			return "You need %d %s." % [need, Items.item_plural(data, String(item_id), need)]
	return ""


## Cooks the meal: takes the ingredients and adds the output. Returns {ok, reason, item, count, days}.
static func cook(c: CharacterData, data: GameData, meal_id: String) -> Dictionary:
	var reason := check(c, data, meal_id)
	if reason != "":
		return {"ok": false, "reason": reason}
	var m := meal(data, meal_id)
	var ingredients: Dictionary = m["ingredients"]
	for item_id: Variant in ingredients:
		c.add_item(String(item_id), -int(ingredients[item_id]))
	var output: Dictionary = m["output"]
	var item := String(output["item"])
	var count := int(output["count"])
	c.add_item(item, count)
	c.cooked_meals[meal_id] = int(c.cooked_meals.get(meal_id, 0)) + 1
	return {"ok": true, "reason": "", "item": item, "count": count, "days": int(m["days"])}


## What eating the meal gives, generated from the dish item's effects ("Eases injuries by 3 days. +10% defense for 3 days.").
static func describe(data: GameData, meal_id: String, c: CharacterData = null) -> String:
	var m := meal(data, meal_id)
	if m.is_empty():
		return ""
	var item: Dictionary = data.items.get(String(m["output"]["item"]), {})
	return ". ".join(Items.describe_effects(item.get("effects", {}), data, c)) + "."
