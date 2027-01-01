class_name CraftingScreen
extends PanelContainer
## Modal crafting overview for the workshop (alchemy, forging, talisman inscription):
## known recipes on the left; ingredients (have/need), output, odds and a Craft
## button on the right. All rules live in Alchemy / GameState.refine.

signal closed

const TITLES := {"alchemist": "Alchemy", "blacksmith": "Forge", "talisman_master": "Talisman Inscription", "array_master": "Array Refining", "beast_tamer": "Beast Feed Mixing"}
const BATCH_SIZE := 5
const VERBS := Guidance.CRAFT_VERBS

var _title: Label
var _list: VBoxContainer
var _name: Label
var _info: Label
var _ingredients: VBoxContainer
var _where: VBoxContainer
var _all_toggle: Button
var _all_sources: Label
var _output: Label
var _out_card: HBoxContainer
var _out_icon: TextureRect
var _out_detail: Label
var _great_detail: Label
var _odds: Label
var _status: Label
var _actions: HBoxContainer
var _close_button: Button
var _prof_id := "alchemist"
var _selected := ""


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(800, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	_title = UIStyle.label("", 24, UIStyle.ACCENT)
	box.add_child(_title)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	box.add_child(columns)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(320, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(440, 0)
	right.add_theme_constant_override("separation", 8)
	columns.add_child(right)
	var details_scroll := ScrollContainer.new()
	details_scroll.custom_minimum_size = Vector2(440, 380)
	details_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(details_scroll)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 8)
	details_scroll.add_child(details)
	_name = UIStyle.label("", 20, UIStyle.ACCENT)
	details.add_child(_name)
	_info = UIStyle.label("", 14, Color(0.7, 0.7, 0.7))
	details.add_child(_info)
	_ingredients = VBoxContainer.new()
	_ingredients.add_theme_constant_override("separation", 4)
	details.add_child(_ingredients)
	_where = VBoxContainer.new()  # WU-790: one clipped line per missing ingredient
	_where.name = "Where"
	_where.add_theme_constant_override("separation", 2)
	details.add_child(_where)
	_all_toggle = UIStyle.button("All sources", _toggle_all_sources)
	_all_toggle.name = "AllSources"
	_all_sources = _wrapped(UIStyle.label("", 13, Color(0.7, 0.7, 0.7)))
	_all_sources.visible = false
	details.add_child(_all_sources)
	_output = _wrapped(UIStyle.label("", 16, UIStyle.CATEGORY_COLORS["progress"]))
	details.add_child(_output)
	_odds = _wrapped(UIStyle.label("", 16))
	details.add_child(_odds)
	_out_card = HBoxContainer.new()  # WU-864: what you are making
	_out_card.name = "OutputCard"
	_out_card.add_theme_constant_override("separation", 10)
	details.add_child(_out_card)
	_out_icon = TextureRect.new()
	_out_icon.name = "OutIcon"
	_out_icon.custom_minimum_size = Vector2(64, 64)
	_out_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_out_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_out_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # WU-875: centred in the card, never pushed below its head
	_out_card.add_child(_out_icon)
	_out_detail = _wrapped(UIStyle.label("", 14, Color(0.8, 0.8, 0.8)))
	_out_detail.name = "OutDetail"
	_out_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_out_card.add_child(_out_detail)
	_great_detail = _wrapped(UIStyle.label("", 13, Color(0.65, 0.65, 0.65)))
	_great_detail.name = "GreatDetail"
	details.add_child(_great_detail)
	_status = _wrapped(UIStyle.label("", 15, UIStyle.CATEGORY_COLORS["warning"]))
	_status.name = "Reason"
	right.add_child(_all_toggle)  # WU-784: pinned below the scrolling details, never cut
	right.add_child(_status)
	_actions = HBoxContainer.new()
	right.add_child(_actions)

	_close_button = UIStyle.button("Close", close)
	box.add_child(_close_button)
	EventBus.player_changed.connect(_on_player_changed_rebuild)


func _wrapped(l: Label) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## Opens the screen for the recipes of `prof_id`; plain open() shows alchemy.
func open(prof_id: String = "alchemist") -> void:
	_prof_id = prof_id
	_selected = ""
	_rebuild()
	visible = true
	_focus_selected.call_deferred()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## "3 Spirit Grass (have 2)" style lines, one per ingredient, plus whether all are held.
## A missing ingredient that grows somewhere gets " - grows at <place>" (WU-206; "found at"
## for non-herbs such as ores, WU-201);
## `region_id` makes the current region's place win; `today` (>= 0) respects seasons (GUIDE-048).
static func ingredient_lines(c: CharacterData, data: GameData, recipe_id: String, region_id: String = "", today: int = -1) -> PackedStringArray:
	var lines: PackedStringArray = []
	var ingredients: Dictionary = data.recipes[recipe_id]["ingredients"]
	for item_id in ingredients:
		var need := int(ingredients[item_id])
		var line := "%d %s (have %d)" % [need, Items.item_plural(data, item_id, need), c.item_count(item_id)]
		if c.item_count(item_id) < int(ingredients[item_id]):
			var source := Guidance.source_phrase(c, data, item_id, region_id, today)
			if source != "" and source != "sold by merchants":
				line += " - " + source
		lines.append(line)
	return lines


## True when `source` ("Gathered at <place> (<region>)") is the place the ingredient line
## already names (`place` may read "<place> in <Region>" or "<place> (in <Season>)").
static func _names_gather_place(source: String, place: String) -> bool:
	if not source.begins_with("Gathered at "):
		return false
	var name := source.trim_prefix("Gathered at ").split(" (")[0]
	return place == name or place.begins_with(name + " in ") or place.begins_with(name + " (in ")


const GENERIC_SOURCE_NOTE := "dropped by creatures, found exploring"


## The shop/gather/fishing lines of `Items.sources` for `item_id`, nearest first: this region,
## then by road days from `region_id`, then name; the generic kinds (drops, rewards) are dropped.
## Each entry is the place phrase without its verb ("Herb Seller Lin (here)"); returns at most `limit`
## (-1 = all). WU-492.
static func nearest_sources(c: CharacterData, data: GameData, item_id: String, region_id: String = "", limit: int = 2, skip_place: String = "") -> Array[String]:
	var days_to := {}
	for route: Dictionary in Exploration.routes(c, data, region_id):
		if route["ok"]:
			days_to[String(route["to"])] = int(route["days"])
	var ranked: Array = []
	for source in Items.sources(data, item_id):
		var phrase := ""
		for verb in ["Sold at ", "Gathered at ", "Caught at "]:
			if source.begins_with(verb):
				phrase = source.trim_prefix(verb)
		if phrase == "" or (skip_place != "" and _names_gather_place(source, skip_place)):
			continue
		var rank := 9999
		var tag := ""
		for rid: String in data.regions:
			var rname := String(data.regions[rid].get("name", rid))
			if phrase.contains("(" + rname + ")") or phrase.ends_with(", " + rname) or phrase.contains(", " + rname + " "):
				if rid == region_id:
					rank = 0
					tag = " (here)"
				elif days_to.has(rid):
					rank = 1 + int(days_to[rid])
				phrase = phrase.replace(" (" + rname + ")", "").replace(", " + rname, "")
				if tag == "" and rank > 0 and rank < 9999:
					tag = " (%s)" % rname
				elif tag == "":
					tag = " (%s)" % rname
				break
		ranked.append({"rank": rank, "text": phrase + tag})
	ranked.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		if x["rank"] != y["rank"]:
			return x["rank"] < y["rank"]
		return String(x["text"]) < String(y["text"]))
	var out: Array[String] = []
	for r: Dictionary in ranked:
		out.append(String(r["text"]))
	if limit >= 0 and out.size() > limit:
		out = out.slice(0, limit)
	return out


## One short line per ingredient the player lacks: the nearest two places and "+N more"
## (the generic note when only drops/rewards remain). "" when none is missing.
## Gather sources the ingredient line already names are left out (WU-201).
## `today` must match the one given to ingredient_lines so both name the same place.
static func missing_sources_text(c: CharacterData, data: GameData, recipe_id: String, region_id: String = "", today: int = -1) -> String:
	var lines: PackedStringArray = []
	var ingredients: Dictionary = data.recipes[recipe_id]["ingredients"]
	for item_id in ingredients:
		if c.item_count(item_id) >= int(ingredients[item_id]):
			continue
		var place := Guidance.herb_place(c, data, item_id, region_id, today)
		var all := nearest_sources(c, data, item_id, region_id, -1, place)
		var name: String = data.items[item_id].get("name", item_id)
		if all.is_empty():
			lines.append("%s: %s" % [name, GENERIC_SOURCE_NOTE])
			continue
		var line := "%s: %s" % [name, ", ".join(all.slice(0, 2))]
		if all.size() > 2:
			line += " +%d more" % (all.size() - 2)
		lines.append(line)
	return "\n".join(lines)


## Every source of every missing ingredient, one per line (the "All sources" toggle and tooltip).
static func all_sources_text(c: CharacterData, data: GameData, recipe_id: String) -> String:
	var lines: PackedStringArray = []
	var ingredients: Dictionary = data.recipes[recipe_id]["ingredients"]
	for item_id in ingredients:
		if c.item_count(item_id) < int(ingredients[item_id]):
			lines.append("%s: %s" % [data.items[item_id].get("name", item_id), "; ".join(Items.sources(data, item_id))])
	return "\n".join(lines)


## WU-790: one line per ingredient, cut with an ellipsis to the column, the full text in its tooltip.
func _build_where_lines(short: String, full: String) -> void:
	for ch in _where.get_children():
		_where.remove_child(ch)
		ch.queue_free()
	if short == "":
		return
	var full_lines := full.split("\n")
	var i := 0
	for line in short.split("\n"):
		var l := UIStyle.label(line, 14, Color(0.7, 0.7, 0.7))
		l.name = "WhereLine"
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.custom_minimum_size.x = 60
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.tooltip_text = full_lines[i] if i < full_lines.size() else line
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		_where.add_child(l)
		i += 1


func _toggle_all_sources() -> void:
	_all_sources.visible = not _all_sources.visible
	_all_toggle.text = "Hide sources" if _all_sources.visible else "All sources"


## "2x Qi Gathering Pill" for a recipe output block ({item, count}).
static func output_text(data: GameData, output: Dictionary) -> String:
	return "%dx %s" % [int(output.get("count", 1)), data.items[output["item"]].get("name", output["item"])]


## WU-864: name, one-line description, 'You have N' and what using it does, for a recipe output.
static func output_detail(c: CharacterData, data: GameData, output: Dictionary) -> String:
	var id := str(output["item"])
	var item: Dictionary = data.items.get(id, {})
	var lines := PackedStringArray([str(item.get("description", ""))])  # WU-869: the column heading already names it
	lines.append("You have %d" % c.item_count(id))
	if item.get("usable", false):
		var fx := Items.describe_effects(item.get("effects", {}), data, c)
		if not fx.is_empty():
			lines.append("Using it: " + ", ".join(fx))
	return "\n".join(lines)


## WU-884: the card's great line is just what the better item does ("Great: +5.7 qi"); its name is already in the
## "Great success" line and its flavour text would push the Refine buttons off the column.
static func great_effects_line(c: CharacterData, data: GameData, output: Dictionary) -> String:
	var item: Dictionary = data.items.get(str(output["item"]), {})
	if not item.get("usable", false):
		return ""
	var fx := Items.describe_effects(item.get("effects", {}), data, c)
	return "" if fx.is_empty() else "Great: " + ", ".join(fx)


const READY_SUFFIX := " (ready)"


## Recipes you can make now come first, each group keeping its given order (WU-083).
static func order_recipes(c: CharacterData, data: GameData, ids: PackedStringArray) -> PackedStringArray:
	var ready := PackedStringArray()
	var rest := PackedStringArray()
	for id in ids:
		if Alchemy.check(c, data, id) == "":
			ready.append(id)
		else:
			rest.append(id)
	ready.append_array(rest)
	return ready


func _rebuild() -> void:
	var data := GameState.data
	_title.text = TITLES.get(_prof_id, "Crafting")
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var ids := order_recipes(GameState.player, data, Alchemy.known_recipes(GameState.player, data, _prof_id))
	var scrolls := Alchemy.scroll_recipes(GameState.player, data, _prof_id)
	var all_ids := ids.duplicate()
	for recipe_id in scrolls:
		all_ids.append(recipe_id)
	if not all_ids.has(_selected):
		_selected = all_ids[0] if not all_ids.is_empty() else ""
		if not ids.is_empty() and Alchemy.check(GameState.player, data, ids[0]) == "":
			_selected = ids[0]
	if all_ids.is_empty():
		var hint := _wrapped(UIStyle.label("You know no recipes. Recipe scrolls can be bought or found while exploring.", 16, Color(0.7, 0.7, 0.7)))
		hint.custom_minimum_size = Vector2(300, 0)
		_list.add_child(hint)
	for recipe_id in all_ids:
		var label: String = data.recipes[recipe_id]["name"]
		if scrolls.has(recipe_id):
			label += " (scroll)"
		var ready := not scrolls.has(recipe_id) and Alchemy.check(GameState.player, data, recipe_id) == ""
		if ready:
			label += READY_SUFFIX
		var out_item := str((data.recipes[recipe_id].get("output", {}) as Dictionary).get("item", ""))
		var b := ItemRow.make(data, out_item, 0)  # WU-765: the bag's framed slot
		b.text = label
		b.name = recipe_id
		b.pressed.connect(_select.bind(recipe_id))
		if ready:
			b.add_theme_color_override("font_color", UIStyle.WOOD_GOOD)
		UIStyle.style_list_row(b)  # GFX-372
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.button_pressed = recipe_id == _selected
		b.focus_entered.connect(_select.bind(recipe_id))
		_list.add_child(b)
	_show_details()


func _select(recipe_id: String) -> void:
	if recipe_id == _selected:
		return
	_selected = recipe_id
	_all_sources.visible = false  # WU-790: the full list is opened on purpose, never carried over
	_all_toggle.text = "All sources"
	for b in _list.get_children():
		if b is Button:
			b.set_pressed_no_signal(b.name == recipe_id)
	_show_details()


func _show_details() -> void:
	var p := GameState.player
	var data := GameState.data
	for child in _actions.get_children():
		_actions.remove_child(child)
		child.queue_free()
	var recipe: Dictionary = data.recipes.get(_selected, {})
	for c in [_name, _info, _ingredients, _where, _all_toggle, _output, _odds, _out_card, _great_detail, _status]:
		c.visible = not recipe.is_empty()
	if recipe.is_empty():
		_all_sources.visible = false  # WU-793: it was shown by this loop on every selection
	if recipe.is_empty():
		return
	_name.text = recipe["name"]
	var scroll_item: String = Alchemy.scroll_recipes(p, data, _prof_id).get(_selected, "")
	var min_rank := int(recipe.get("min_rank", 0))
	var prof: ProfessionDef = data.professions[recipe["profession"]]
	_info.text = "Requires %s %s  |  takes %s" % [data.profession_rank_names[min_rank], prof.name, Calendar.format_duration(int(recipe["days"]))]
	_build_ingredient_rows(p, data)
	_build_where_lines(missing_sources_text(p, data, _selected, GameState.current_region, GameClock.total_days), all_sources_text(p, data, _selected))
	_where.visible = _where.get_child_count() > 0
	_all_sources.text = all_sources_text(p, data, _selected)
	_all_toggle.visible = _where.visible
	_all_sources.visible = _all_sources.visible and _where.visible
	_ingredients.tooltip_text = _all_sources.text
	_ingredients.mouse_filter = Control.MOUSE_FILTER_STOP if _all_sources.text != "" else Control.MOUSE_FILTER_IGNORE
	_status.text = ""
	var out := "Yields: %s" % output_text(data, recipe["output"])
	if recipe.has("great_output"):
		out += "\nGreat success: %s" % output_text(data, recipe["great_output"])
	_output.text = out
	var odds := "Success chance: %d%%" % roundi(Alchemy.success_chance(p, data, _selected) * 100)
	if recipe.has("great_output"):
		odds += "   Great: %d%%" % roundi(Alchemy.great_chance(p, data, _selected) * 100)
	_odds.text = odds
	_out_icon.texture = ItemRow.framed(ItemIcon.for_id(data, str(recipe["output"]["item"])))
	_out_icon.custom_minimum_size = Vector2(64, 64)
	_out_card.custom_minimum_size.y = _out_icon.custom_minimum_size.y + 8.0  # WU-869/875: icon plus 8 px, never clipped
	_out_detail.text = output_detail(p, data, recipe["output"])
	# WU-884: the great line lives inside the output card, so it grows the card instead of being cut at the fold
	if recipe.has("great_output"):
		var great := great_effects_line(p, data, recipe["great_output"])
		if great != "":
			_out_detail.text += "\n" + great
	_great_detail.visible = false
	_great_detail.text = ""
	if scroll_item != "":
		_odds.text = "You carry a scroll for this recipe but have not studied it yet."
		var study := UIStyle.button("Study scroll", _study.bind(scroll_item))
		study.name = "Study"
		_actions.add_child(study)
		return
	var reason := Alchemy.check(p, data, _selected)
	_status.text = reason
	var craft := UIStyle.button(VERBS.get(_prof_id, "Craft"), _craft)
	craft.name = "Craft"
	craft.disabled = reason != ""
	craft.tooltip_text = reason  # WU-788
	_actions.add_child(craft)
	var batch := UIStyle.button("%s x%d" % [VERBS.get(_prof_id, "Craft"), BATCH_SIZE], _craft.bind(BATCH_SIZE))
	batch.name = "CraftBatch"
	batch.disabled = reason != ""
	batch.tooltip_text = reason
	_actions.add_child(batch)


## One row per ingredient: framed icon, "have / need Name" (good colour when enough, warning when
## short) and the place hint dimmed; the margin line closes the block (WU-765).
func _build_ingredient_rows(p: CharacterData, data: GameData) -> void:
	for child in _ingredients.get_children():
		_ingredients.remove_child(child)
		child.queue_free()
	_ingredients.add_child(UIStyle.label("Ingredients:", 16))
	var lines := ingredient_lines(p, data, _selected, GameState.current_region, GameClock.total_days)
	var ingredients: Dictionary = data.recipes[_selected]["ingredients"]
	var i := 0
	var where_text := missing_sources_text(p, data, _selected, GameState.current_region, GameClock.total_days)
	for item_id: String in ingredients:
		var need := int(ingredients[item_id])
		var ok := p.item_count(item_id) >= need
		var row := HBoxContainer.new()
		row.name = "Ing_" + item_id
		row.add_theme_constant_override("separation", 8)
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.texture = ItemRow.framed(ItemIcon.for_id(data, item_id))
		icon.custom_minimum_size = Vector2(ItemRow.SLOT, ItemRow.SLOT)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)
		var line := lines[i]
		i += 1
		var hint := ""
		var dash := line.find(" - ")
		if dash >= 0:
			hint = line.substr(dash + 3)
			line = line.substr(0, dash)
			if _where_names_place(where_text, String(data.items[item_id].get("name", item_id))):
				hint = ""  # WU-793: the source line below names the place
		var mark := UIStyle.check_mark(ok)  # WU-770: drawn, not a font glyph
		mark.name = "Mark"
		row.add_child(mark)
		var count := UIStyle.label(line, 16, UIStyle.WOOD_GOOD if ok else UIStyle.CATEGORY_COLORS["warning"])
		count.name = "Count"
		row.add_child(count)
		if hint != "":
			var h := UIStyle.label(hint, 13, Color(0.7, 0.7, 0.7))
			h.clip_text = true  # WU-784: one line per source, full text in the tooltip
			h.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			h.tooltip_text = hint
			h.mouse_filter = Control.MOUSE_FILTER_STOP
			h.custom_minimum_size.x = 60
			h.name = "Hint"
			h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(h)
		_ingredients.add_child(row)
	_ingredients.add_child(_wrapped(UIStyle.label(Alchemy.margin_line(data, _selected), 14)))


## WU-793: whether a source line below the ingredients already names a real place for `item_name`.
static func _where_names_place(where_text: String, item_name: String) -> bool:
	for line in where_text.split("\n"):
		if line.begins_with(item_name + ": ") and not line.contains(GENERIC_SOURCE_NOTE):
			return true
	return false


func _craft(times: int = 1) -> void:
	GameState.refine_batch(_selected, times)
	_focus_after_craft.call_deferred()


func _study(item_id: String) -> void:
	GameState.use_item(item_id)
	_focus_selected.call_deferred()


func _focus_after_craft() -> void:
	var craft := _actions.get_node_or_null("Craft") as Button
	if craft != null and not craft.disabled:
		craft.grab_focus()
	else:
		_focus_selected()


func _focus_selected() -> void:
	var b := _list.get_node_or_null(NodePath(_selected)) as Button
	if b != null:
		b.grab_focus()
	else:
		_close_button.grab_focus()


func _on_player_changed_rebuild() -> void:
	if visible:
		_rebuild()
