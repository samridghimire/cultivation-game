extends TestCase
## C-593: Qingshi's village stores cover a newcomer's first crafts. Merchant Sun (no stock_tags) sells only untagged goods
## (Blank Talisman Paper, snacks, starter manuals and pills), no herb at all; Herb Seller Lin sells the herbs and ore
## the starting recipes need. Merchant Sun buys herbs/ore but never sells them (test_shop_screen).


func _place(name: String) -> Dictionary:
	for p: Dictionary in data().regions["qingshi_village"].get("places", []):
		if String(p.get("display_name", "")) == name:
			return p
	return {}


func _stock(name: String) -> Array:
	var p := _place(name)
	return Items.shop_stock(data(), int(p.get("max_price", 0)), p.get("stock_tags", []))


func test_sun_sells_blank_talisman_paper() -> void:
	assert_true(_stock("Merchant Sun").has("talisman_paper"))


func test_sun_sells_no_herb_or_ore() -> void:
	for id: Variant in _stock("Merchant Sun"):
		var tags: Array = data().items[id].get("tags", [])
		assert_false(tags.has("herb") or tags.has("ore") or tags.has("beast_material"), "%s on Sun's shelf" % id)


func test_first_craft_ingredients_are_bought_in_qingshi() -> void:
	var bought := _stock("Herb Seller Lin")
	bought.append_array(_stock("Merchant Sun"))
	for rid in ["qi_gathering_pill", "iron_sword", "golden_bell_talisman"]:
		var recipe: Dictionary = data().recipes[rid]
		for ing: Variant in recipe.get("ingredients", {}):
			assert_true(bought.has(ing), "%s needs %s, sold in Qingshi" % [rid, ing])
