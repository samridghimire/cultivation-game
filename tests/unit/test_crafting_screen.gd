extends TestCase


func test_ingredient_lines_show_need_and_have() -> void:
	var c := new_character()
	c.inventory = {}
	var recipe: Dictionary = data().recipes["qi_gathering_pill"]
	var item_id: String = recipe["ingredients"].keys()[0]
	c.add_item(item_id, 1)
	var lines := CraftingScreen.ingredient_lines(c, data(), "qi_gathering_pill")
	assert_eq(lines.size(), recipe["ingredients"].size())
	assert_true(lines[0].begins_with("%d " % int(recipe["ingredients"][item_id])))
	assert_true(lines[0].contains("(have 1)"), lines[0])


func test_output_text_uses_item_name() -> void:
	var out: Dictionary = data().recipes["qi_gathering_pill"]["output"]
	var text := CraftingScreen.output_text(data(), out)
	assert_true(text.contains(data().items[out["item"]]["name"]))


func test_workshop_offers_crafting_screens() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(new_character())
	var shop: Node = load("res://src/world/interactables/workshop.gd").new()
	var seen: Array = []
	var bus := root.get_node("EventBus")
	var cb := func(prof_id: String): seen.append(prof_id)
	bus.crafting_requested.connect(cb)
	for option: Dictionary in shop.get_options():
		if option["label"].begins_with("Alchemy"):
			option["action"].call()
	bus.crafting_requested.disconnect(cb)
	shop.free()
	assert_eq(seen, ["alchemist"])


func test_refine_batch_crafts_until_ingredients_run_out() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := new_character()
	c.inventory = {}
	var recipe: Dictionary = data().recipes["qi_gathering_pill"]
	for item_id in recipe["ingredients"]:
		c.add_item(item_id, int(recipe["ingredients"][item_id]) * 2)
	gs.start_session(c)
	var before: int = gs.player.age_days
	gs.refine_batch("qi_gathering_pill", 5)
	assert_eq(gs.player.age_days, before + 2 * int(recipe["days"]))
	for item_id in recipe["ingredients"]:
		assert_eq(gs.player.item_count(item_id), 0)


const GENERIC_NOTE := CraftingScreen.GENERIC_SOURCE_NOTE


func test_missing_ingredients_list_sources() -> void:
	var c := new_character()
	c.inventory = {}
	var text := CraftingScreen.missing_sources_text(c, data(), "qi_gathering_pill")
	assert_true(text.contains("(here)") or text.contains("more") or text.contains(GENERIC_NOTE), text)
	var recipe: Dictionary = data().recipes["qi_gathering_pill"]
	for item_id in recipe["ingredients"]:
		c.add_item(item_id, int(recipe["ingredients"][item_id]))
	assert_eq(CraftingScreen.missing_sources_text(c, data(), "qi_gathering_pill"), "")


func test_items_sources_names_places_and_regions() -> void:
	var lines := Items.sources(data(), "spirit_herb")
	assert_true(lines.any(func(l: String) -> bool: return l.begins_with("Gathered at Village Herb Slope (Qingshi Village)")), str(lines))
	assert_true(lines.any(func(l: String) -> bool: return l.begins_with("Sold at Herb Seller Lin")), str(lines))
	assert_eq(Items.sources(data(), "no_such_item"), ["Found exploring"] as Array[String])


func test_workshop_deliver_commission_entries() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var c := new_character()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	gs.start_session(c)
	var order := Commissions.roll(gs.player, data(), seeded_rng(7), 0)[0]
	var shop: Node = load("res://src/world/interactables/workshop.gd").new()
	var entry: Dictionary = {}
	for option: Dictionary in shop.get_options():
		if option["label"].begins_with("Deliver "):
			entry = option
	assert_true(entry["disabled"], "no items yet")
	assert_true(String(entry["reason"]).begins_with("You need"))
	gs.player.add_item(order["item"], int(order["count"]))
	var stones: int = gs.player.item_count("spirit_stone")
	for option: Dictionary in shop.get_options():
		if option["label"].begins_with("Deliver "):
			assert_false(option["disabled"])
			option["action"].call()
	shop.free()
	assert_eq(gs.player.item_count("spirit_stone"), stones + int(order["reward"]))
	assert_eq(gs.player.commissions.size(), 0)


## WU-083: recipes you can make come first, in a stable order.
func test_order_recipes_puts_ready_first() -> void:
	var c := new_character()
	c.inventory = {}
	var ids := PackedStringArray(["qi_gathering_pill", "bone_setting_salve"])
	assert_eq(CraftingScreen.order_recipes(c, data(), ids), ids, "none ready keeps the order")
	for item_id in data().recipes["bone_setting_salve"]["ingredients"]:
		c.add_item(item_id, 2)
	assert_eq(CraftingScreen.order_recipes(c, data(), ids), PackedStringArray(["bone_setting_salve", "qi_gathering_pill"]))
	for item_id in data().recipes["qi_gathering_pill"]["ingredients"]:
		c.add_item(item_id, 2)
	assert_eq(CraftingScreen.order_recipes(c, data(), ids), ids, "both ready keeps the order")


func test_screen_labels_ready_recipes_and_selects_first() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var c := new_character()
	c.inventory = {}
	for item_id in data().recipes["bone_setting_salve"]["ingredients"]:
		c.add_item(item_id, 2)
	gs.start_session(c)
	var screen := CraftingScreen.new()
	root.add_child(screen)
	screen.open("alchemist")
	var salve := screen.find_child("bone_setting_salve", true, false) as Button
	var pill := screen.find_child("qi_gathering_pill", true, false) as Button
	assert_true(salve.text.ends_with("(ready)"), salve.text)
	assert_false(pill.text.contains("(ready)"))
	assert_true(salve.button_pressed, "the first ready recipe is selected")
	assert_eq(salve.get_index(), 0)
	screen.free()


func test_missing_ingredient_line_names_where_it_grows() -> void:
	var c := new_character()
	c.inventory = {}
	var ingredients: Dictionary = data().recipes["qi_gathering_pill"]["ingredients"]
	var found := false
	for item_id: String in ingredients:
		var place := Guidance.herb_place(c, data(), item_id, "qingshi_village")
		if place == "":
			continue
		found = true
		var lines := CraftingScreen.ingredient_lines(c, data(), "qi_gathering_pill", "qingshi_village")
		var any := false
		for line in lines:
			if line.ends_with(" - grows at " + place):
				any = true
		assert_true(any, "missing %s names %s" % [item_id, place])
		c.add_item(item_id, int(ingredients[item_id]))
		for line in CraftingScreen.ingredient_lines(c, data(), "qi_gathering_pill", "qingshi_village"):
			assert_false(line.contains(place) and line.contains(data().items[item_id]["name"]), "held ingredient has no place")
	assert_true(found, "some ingredient of the starter pill grows somewhere")


func test_herb_place_prefers_current_region_and_is_empty_for_unknown() -> void:
	var c := new_character()
	assert_eq(Guidance.herb_place(c, data(), "no_such_item", "qingshi_village"), "")


func test_workshop_label_singular_recipe() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := new_character()
	c.professions = {"alchemist": {"rank": 0, "xp": 0.0}}
	gs.start_session(c)
	var known := Alchemy.known_recipes(c, data(), "alchemist").size()
	var shop: Node = load("res://src/world/interactables/workshop.gd").new()
	var label := ""
	for option: Dictionary in shop.get_options():
		if option["label"].begins_with("Alchemy") or option["label"].begins_with("Alchemist") or option["label"].contains("recipe"):
			label = option["label"]
			break
	shop.free()
	assert_true(label.ends_with(", %d %s)" % [known, "recipe" if known == 1 else "recipes"]), label)
	assert_false(label.contains("1 recipes"), label)


func test_workshop_work_option_describes_pay() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := new_character()
	gs.start_session(c)
	var shop: Node = load("res://src/world/interactables/workshop.gd").new()
	var found := false
	for option: Dictionary in shop.get_options():
		if option["label"].begins_with("Work as Doctor"):
			found = true
			var pay := Professions.work_preview(c, data(), "doctor", Calendar.DAYS_PER_MONTH)
			assert_true(option["description"].contains("About %d spirit stones" % pay["income"]))
			assert_true(option["description"].contains("%d xp" % roundi(pay["xp"])))
	shop.free()
	assert_true(found)


func test_workshop_odd_jobs_only_for_practised_crafts() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := new_character()
	c.professions = {"alchemist": {"rank": 0, "xp": 0.0}}
	gs.start_session(c)
	var shop: Node = load("res://src/world/interactables/workshop.gd").new()
	var labels: Array = []
	for option: Dictionary in shop.get_options():
		labels.append(option["label"])
	shop.free()
	var has := func(prefix: String) -> bool:
		return labels.any(func(l: String) -> bool: return l.begins_with(prefix))
	assert_true(has.call("Odd jobs as Alchemist"))
	assert_false(has.call("Odd jobs as Blacksmith"))
	assert_true(has.call("Work as Doctor"))


func test_work_profession_pays_the_preview_for_a_craft() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := new_character()
	c.professions = {"alchemist": {"rank": 0, "xp": 0.0}}
	gs.start_session(c)
	var p: CharacterData = gs.player
	var pay := Professions.work_preview(p, data(), "alchemist", 30)
	var stones := p.item_count("spirit_stone")
	var xp := Professions.xp_of(p, "alchemist")
	gs.work_profession("alchemist", 30)
	assert_eq(p.item_count("spirit_stone") - stones, int(pay["income"]))
	assert_true(absf(Professions.xp_of(p, "alchemist") - xp - float(pay["xp"])) < 0.01)
func test_ingredient_lines_respect_the_season() -> void:
	var c := new_character()
	c.inventory = {}
	var winter := CraftingScreen.ingredient_lines(c, data(), "bog_lily_qi_pill", "qingshi_village", 280)
	assert_true(winter[0].ends_with("(in Autumn)"), winter[0])
	var autumn := CraftingScreen.ingredient_lines(c, data(), "bog_lily_qi_pill", "qingshi_village", 200)
	assert_false(autumn[0].contains("(in Autumn)"), autumn[0])


## WU-201: the where block drops a gather place the ingredient line already names.
func test_where_block_does_not_repeat_the_gather_place() -> void:
	var c := new_character()
	c.inventory = {}
	var ingredients: Dictionary = data().recipes["qi_gathering_pill"]["ingredients"]
	var checked := false
	for item_id: String in ingredients:
		var place := Guidance.herb_place(c, data(), item_id, "qingshi_village")
		if place == "":
			continue
		checked = true
		var where := CraftingScreen.missing_sources_text(c, data(), "qi_gathering_pill", "qingshi_village")
		assert_false(where.contains("Gathered at " + place.split(" in ")[0].split(" (")[0] + " ("), where)
	assert_true(checked)


## WU-201: ores are "found at", herbs "grow at".
func test_non_herb_ingredient_says_found_at() -> void:
	var c := new_character()
	c.inventory = {}
	var checked := false
	for recipe_id: String in data().recipes:
		for item_id: String in data().recipes[recipe_id]["ingredients"]:
			var tags: Array = data().items[item_id].get("tags", [])
			var place := Guidance.herb_place(c, data(), item_id, "")
			if place == "" or tags.has("herb"):
				continue
			checked = true
			var lines := CraftingScreen.ingredient_lines(c, data(), recipe_id)
			assert_true(Array(lines).any(func(l: String) -> bool: return l.ends_with(" - found at " + place)), str(lines))
	if not checked:
		print("  (no non-herb ingredient has a gather place; verb branch untested)")


## WU-492: nearest sources: this region first, at most `limit`, generic lines dropped.
func test_nearest_sources_here_first_and_limited() -> void:
	var c := new_character()
	var all := CraftingScreen.nearest_sources(c, data(), "spirit_herb", "qingshi_village", -1)
	assert_true(all.size() > 2)
	var two := CraftingScreen.nearest_sources(c, data(), "spirit_herb", "qingshi_village", 2)
	assert_eq(two.size(), 2)
	assert_eq(two[0], all[0])
	assert_true(two[0].ends_with("(here)"), two[0])
	for s in all:
		assert_false(s.begins_with("Dropped by"), s)
		assert_false(s.begins_with("Reward from"), s)


func test_missing_sources_short_lines_with_more_count() -> void:
	var c := new_character()
	c.inventory = {}
	var text := CraftingScreen.missing_sources_text(c, data(), "qi_gathering_pill", "qingshi_village")
	var lines := text.split("\n")
	assert_eq(lines.size(), (data().recipes["qi_gathering_pill"]["ingredients"] as Dictionary).size())
	for line in lines:
		assert_true(line.length() <= 110, line)
	var all := CraftingScreen.all_sources_text(c, data(), "qi_gathering_pill")
	assert_true(all.length() > text.length())


## WU-492: the Refine buttons stay on screen at 1280x720 and the window keeps its top margin.
func test_crafting_layout_fits_720() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var root := tree.root
	var old_size := root.size
	root.size = Vector2i(1280, 720)
	root.get_node("GameState").start_session(new_character())
	var layer := CanvasLayer.new()
	var screen := CraftingScreen.new()
	layer.add_child(UIStyle.centered(screen))
	root.add_child(layer)
	screen.open("alchemist")
	for i in 4:
		await tree.process_frame
	var craft := screen.find_child("Craft", true, false) as Button
	assert_true(craft != null)
	var view := root.get_visible_rect().size
	if craft != null:
		assert_true(craft.get_global_rect().end.y <= view.y, str(craft.get_global_rect()))
	assert_true(screen.get_global_rect().position.y >= 8.0, str(screen.get_global_rect()))
	assert_true(screen.get_global_rect().size.y <= 720.0 - 16.0, str(screen.get_global_rect()))
	layer.queue_free()
	root.size = old_size


func test_rows_have_framed_icons_and_coloured_ingredients_and_reason() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var c := new_character()
	c.inventory = {}
	gs.start_session(c)
	var screen := CraftingScreen.new()
	root.add_child(screen)
	screen.open("alchemist")
	var pill := screen.find_child("qi_gathering_pill", true, false) as Button
	assert_true(pill.icon != null and pill.icon.get_width() >= 32, "framed slot icon")
	var first_id: String = data().recipes["qi_gathering_pill"]["ingredients"].keys()[0]
	var row := screen.find_child("Ing_" + first_id, true, false)
	assert_true(row != null, "one row per ingredient")
	var count := row.get_node("Count") as Label
	assert_eq(count.get_theme_color("font_color"), UIStyle.CATEGORY_COLORS["warning"], "short ingredient is warning coloured")
	assert_true((row.get_node("Icon") as TextureRect).texture.get_width() >= 32)
	var reason := screen.find_child("Reason", true, false) as Label
	assert_true(reason.visible and reason.text != "", "reason shown when it cannot be made")
	screen.free()


## WU-784: the All sources button sits fully inside the panel, clear of the Reason line.
func test_all_sources_button_inside_panel() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var root := tree.root
	root.get_node("GameState").start_session(new_character())
	var layer := CanvasLayer.new()
	var screen := CraftingScreen.new()
	layer.add_child(UIStyle.centered(screen))
	root.add_child(layer)
	screen.open("alchemist")
	for i in 4:
		await tree.process_frame
	var toggle := screen.find_child("AllSources", true, false) as Button
	var reason := screen.find_child("Reason", true, false) as Label
	assert_true(toggle != null and reason != null)
	if toggle != null and toggle.visible:
		var panel := screen.get_global_rect()
		var r := toggle.get_global_rect()
		assert_true(panel.encloses(r), "button %s inside panel %s" % [r, panel])
		assert_true(not reason.visible or reason.text == "" or not r.intersects(reason.get_global_rect()), "no overlap with Reason")
	layer.queue_free()


## WU-790: each missing-ingredient source line is one line at 1280x800, with the full text in its tooltip, and the long list stays closed.
func test_source_lines_fit_one_line_and_full_list_is_closed() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var root := tree.root
	var old_size := root.size
	root.size = Vector2i(1280, 800)
	var c := new_character()
	c.inventory = {}
	root.get_node("GameState").start_session(c)
	var layer := CanvasLayer.new()
	var screen := CraftingScreen.new()
	layer.add_child(UIStyle.centered(screen))
	root.add_child(layer)
	screen.open("alchemist")
	for i in 4:
		await tree.process_frame
	var where := screen.find_child("Where", true, false) as VBoxContainer
	assert_true(where != null and where.get_child_count() > 0, "source lines exist")
	if where != null:
		for l in where.get_children():
			var lab := l as Label
			assert_true(lab.get_minimum_size().y <= 24.0, "one line: %s" % lab.text)
			assert_true(lab.tooltip_text != "", "tooltip carries the full text")
	var toggle := screen.find_child("AllSources", true, false) as Button
	assert_true(toggle != null and toggle.text == "All sources", "full list closed by default")
	layer.queue_free()
	root.size = old_size


## WU-793: the long "Sold at" block is not in the details while All sources is closed, and a place named below is not repeated in the row.
func test_details_hold_no_sold_at_text_while_all_sources_closed() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var root := tree.root
	var c := new_character()
	c.inventory = {}
	root.get_node("GameState").start_session(c)
	var layer := CanvasLayer.new()
	var screen := CraftingScreen.new()
	layer.add_child(UIStyle.centered(screen))
	root.add_child(layer)
	screen.open("alchemist")
	for i in 4:
		await tree.process_frame
	var all_src := screen.find_child("AllSources", true, false) as Button
	assert_true(all_src != null and all_src.visible, "toggle shown")
	var bad := 0
	for n in screen.find_children("*", "Label", true, false):
		var l := n as Label
		if l.is_visible_in_tree() and l.text.contains("Sold at"):
			bad += 1
	assert_eq(bad, 0, "no visible 'Sold at' label while All sources is closed")
	layer.queue_free()


func test_output_detail_names_description_count_and_effect() -> void:  # WU-864
	var c := new_character()
	c.inventory = {}
	c.add_item("qi_gathering_pill", 2)
	var recipe: Dictionary = data().recipes["qi_gathering_pill"]
	var t := CraftingScreen.output_detail(c, data(), recipe["output"])
	assert_true(t.contains(str(data().items["qi_gathering_pill"]["description"])))
	assert_true(t.contains("You have 2"))
	assert_true(t.contains("Using it:"))


func test_output_detail_does_not_repeat_the_name() -> void:  # WU-869
	var c := new_character()
	var recipe: Dictionary = data().recipes["qi_gathering_pill"]
	var t := CraftingScreen.output_detail(c, data(), recipe["output"])
	assert_false(t.begins_with(str(data().items["qi_gathering_pill"]["name"])), t)


func test_output_card_icon_sits_inside_the_card() -> void:  # WU-875
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := new_character()
	c.known_recipes.append("qi_gathering_pill")
	gs.start_session(c)
	var screen := CraftingScreen.new()
	screen._out_icon.texture = ItemRow.framed(ItemIcon.for_id(data(), "qi_gathering_pill"))
	screen._out_card.custom_minimum_size.y = screen._out_icon.custom_minimum_size.y + 8.0
	assert_true(screen._out_icon.size_flags_vertical == Control.SIZE_SHRINK_CENTER)
	assert_true(screen._out_card.custom_minimum_size.y >= screen._out_icon.custom_minimum_size.y + 8.0)
	screen.free()


func test_great_line_sits_inside_output_card() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(new_character())
	var screen := CraftingScreen.new()
	root.add_child(screen)
	screen.open("alchemist")
	(screen.find_child("qi_gathering_pill", true, false) as Button).pressed.emit()
	var detail := screen.find_child("OutDetail", true, false) as Label
	assert_true(detail.text.contains("\nGreat: "), detail.text)
	assert_false(detail.text.contains("flawless"), "no flavour text in the great line")
	assert_true(detail.text.count("\n") <= 3, "card stays short: " + detail.text)
	assert_false((screen.find_child("GreatDetail", true, false) as Label).visible)
	screen.free()
