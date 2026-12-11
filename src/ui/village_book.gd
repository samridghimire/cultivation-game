class_name VillageBook
extends PanelContainer
## WU-414/WU-417/WU-460: the village book, pages (Fish, Hunts, Herbs, People, Festivals), each a grid of everything the village yields. Found ones show
## in colour with a count, missing ones as dark silhouettes with a hint. Opened from the journal or the character sheet;
## Esc/B closes; Tab / Shift+Tab (ui_focus_next/prev) switch pages.

signal closed

const COLUMNS := 6
## WU-634: the WU-629 rising star (same pixels as EmoteBubble's own_news) as a 16x16 control beside a friend's name.
class NewsStar extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(16, 16)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var star := Color("e9b824")
		draw_rect(Rect2(Vector2(7, 2), Vector2(2, 9)), star)
		draw_rect(Rect2(Vector2(4, 5), Vector2(8, 2)), star)
		draw_rect(Rect2(Vector2(5, 3), Vector2(1, 1)), star)
		draw_rect(Rect2(Vector2(10, 3), Vector2(1, 1)), star)

const PAGES: Array[String] = ["fish", "hunts", "herbs", "people", "festivals"]
const PEOPLE_COLUMNS := 3
const CARD_SIZE := Vector2(320, 120)
## WU-592: the lesson-waiting line is short because the card already names the villager.
const LESSON_WAITING := "Has a lesson for you"
## Width of the text column inside a people card (card - margins - face - gap).
const CARD_TEXT_WIDTH := 320.0 - 16.0 - 64.0 - 10.0
const NPC_SCRIPT := preload("res://src/world/interactables/npc.gd")
const SLOT_SIZE := Vector2(150, 104)
const SILHOUETTE := Color(0.1, 0.1, 0.12)
const DIM := Color(0.6, 0.6, 0.6)

var _header: Label
var _grid: GridContainer
var _detail: Label
var _close_button: Button
var _silhouettes: Dictionary = {}
var _tabs: HBoxContainer
var _page: String = "fish"


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.panel_style())
	custom_minimum_size = Vector2(1000, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	box.add_child(UIStyle.label("Village book", 24, UIStyle.ACCENT))
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 8)
	box.add_child(_tabs)
	for page: String in PAGES:
		var tab := UIStyle.button(page.capitalize(), func() -> void: set_page(page))
		tab.name = "Tab_" + page
		_tabs.add_child(tab)
	_header = UIStyle.label("", 16, DIM)
	box.add_child(_header)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	box.add_child(_grid)
	_detail = UIStyle.label("", 16)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.custom_minimum_size = Vector2(960, 48)
	box.add_child(_detail)
	_close_button = UIStyle.button("Close", close)
	box.add_child(_close_button)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
	elif event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_focus_prev"):
		get_viewport().set_input_as_handled()
		var step := 1 if event.is_action_pressed("ui_focus_next") else -1
		set_page(PAGES[posmod(PAGES.find(_page) + step, PAGES.size())])


func open() -> void:
	_page = "fish"
	_build()
	visible = true
	_focus_first()


func _focus_first() -> void:
	_grab_first.call_deferred()


func _grab_first() -> void:
	if not visible or not is_inside_tree():
		return
	var first := _grid.get_child(0) if _grid.get_child_count() > 0 else _close_button
	(first as Control).grab_focus()


## Switches to "fish" or "herbs" and keeps a control focused.
func set_page(page: String) -> void:
	_page = page
	_build()
	_focus_first()


## The id list of the current page.
func page_ids() -> PackedStringArray:
	if _page == "hunts":
		return Wildlife.huntable(GameState.data)
	if _page == "festivals":
		var fids: PackedStringArray = []
		for h in _festival_rows():
			fids.append(String(h["event_id"]))
		return fids
	if _page == "people":
		var ids: PackedStringArray = []
		for e in GameState.people_entries():
			ids.append(String(e["id"]))
		return ids
	return herb_order(GameState.data) if _page == "herbs" else fish_order(GameState.data)


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## Fish ids in book order: `Fishing.catchable` (the one source of truth), by region then price.
static func fish_order(data: GameData) -> PackedStringArray:
	return _by_region_then_price(data, Fishing.catchable(data), "fishing")


## Herb ids in book order (`HerbLore.findable` already sorts by region then price).
static func herb_order(data: GameData) -> PackedStringArray:
	return HerbLore.findable(data)


static func _by_region_then_price(data: GameData, ids: PackedStringArray, place_type: String) -> PackedStringArray:
	var rows: Array = []
	for id in ids:
		var region := 0
		var i := 0
		for region_data: Dictionary in data.regions.values():
			if not _region_yields(region_data, id, place_type):
				i += 1
				continue
			region = i
			break
		rows.append({"id": id, "region": region, "price": int(data.items[id].get("price", 0))})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["region"] != b["region"]:
			return a["region"] < b["region"]
		return a["price"] < b["price"])
	var out: PackedStringArray = []
	for row: Dictionary in rows:
		out.append(String(row["id"]))
	return out


static func _region_yields(region: Dictionary, id: String, place_type: String) -> bool:
	var key := "catch_table" if place_type == "fishing" else "gather_table"
	for place: Dictionary in region.get("places", []):
		if String(place.get("type", "")) != place_type:
			continue
		for entry: Dictionary in place.get(key, []):
			if String(entry.get("item", "")) == id:
				return true
	return false


## Names of the fishing places (with region) that yield `item_id`.
static func spots_for(data: GameData, item_id: String, place_type: String = "fishing") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var key := "catch_table" if place_type == "fishing" else "gather_table"
	for region_id: String in data.regions:
		for place: Dictionary in data.regions[region_id].get("places", []):
			if String(place.get("type", "")) != place_type:
				continue
			for entry: Dictionary in place.get(key, []):
				if String(entry.get("item", "")) == item_id:
					out.append({"region": region_id, "place": String(place.get("display_name", "the water")), "seasons": entry.get("seasons", [])})
					break
	return out


## The detail line: where a found fish/herb turns up, or a hint for a missing one.
static func hint_for(item_id: String, data: GameData, c: CharacterData) -> String:
	var item: Dictionary = data.items.get(item_id, {})
	var herb: bool = item.get("tags", []).has("herb")
	var log: Dictionary = c.herb_log if herb else c.catch_log
	var spots := spots_for(data, item_id, "gather" if herb else "fishing")
	if log.has(item_id):
		var where := ", ".join(PackedStringArray(spots.map(func(s: Dictionary) -> String: return s["place"])))
		var verb := "Grows at" if herb else "Bites at"
		return "%s %s %s." % [String(item.get("description", "")), verb, where] if where != "" else String(item.get("description", ""))
	for s in spots:
		if c.visited_regions.has(s["region"]) or String(s["region"]) == data.start_region:
			var seasons: Array = s["seasons"]
			var when := " in %s" % " or ".join(PackedStringArray(seasons.map(func(x) -> String: return String(x).to_lower()))) if not seasons.is_empty() else ""
			return "Try %s%s." % [s["place"], when]
	return "Somewhere you have not been."


func _silhouette(tex: Texture2D) -> Texture2D:
	if _silhouettes.has(tex):
		return _silhouettes[tex]
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0:
				img.set_pixel(x, y, SILHOUETTE)
	var out := ItemRow.framed(ImageTexture.create_from_image(img))
	_silhouettes[tex] = out
	return out


func _build() -> void:
	for ch in _grid.get_children():
		_grid.remove_child(ch)
		ch.queue_free()
	var data: GameData = GameState.data
	var c: CharacterData = GameState.player
	for tab in _tabs.get_children():
		(tab as Button).disabled = false
		(tab as Button).modulate = Color.WHITE if tab.name == "Tab_" + _page else DIM
	_detail.text = ""
	if _page == "people":
		_build_people()
		return
	if _page == "hunts":
		_build_hunts()
		return
	if _page == "festivals":
		_build_festivals()
		return
	_grid.columns = COLUMNS
	var herbs := _page == "herbs"
	var summary := HerbLore.log_summary(c, data) if herbs else Fishing.log_summary(c, data)
	_header.text = summary if summary != "" else ("Herbs: none found yet" if herbs else "Fish: none caught yet")
	_build_grid(page_ids(), c.herb_log if herbs else c.catch_log, "found" if herbs else "caught")


## One grid for both pages: `log` maps id -> count, `verb` words the count line.
func _build_grid(ids: PackedStringArray, log: Dictionary, verb: String) -> void:
	var data: GameData = GameState.data
	var c: CharacterData = GameState.player
	for id in ids:
		_grid.add_child(_slot(id, data, c, log, verb))


func _slot(id: String, data: GameData, c: CharacterData, log: Dictionary, verb: String) -> Button:
	var found := log.has(id)
	var tex := ItemIcon.for_id(data, id)
	var b := UIStyle.button("", Callable())
	b.name = id
	b.custom_minimum_size = SLOT_SIZE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.expand_icon = false
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_font_size_override("font_size", 15)
	if tex != null:
		b.icon = ItemRow.framed(tex) if found else _silhouette(tex)
		b.add_theme_constant_override("icon_max_width", ItemRow.SLOT)
	if found:
		b.text = "%s\n%s %d" % [String(data.items[id].get("name", id)), verb, int(log[id])]
	else:
		b.text = "???"
	b.set_meta("found", found)
	var show := func() -> void: _detail.text = hint_for(id, data, c) if not found else "%s: %s" % [String(data.items[id].get("name", id)), hint_for(id, data, c)]
	b.focus_entered.connect(show)
	b.mouse_entered.connect(show)
	return b


## WU-420: one card per known villager (`GameState.people_entries()`).
func _build_people() -> void:
	var entries := GameState.people_entries()
	_grid.columns = PEOPLE_COLUMNS
	_header.text = "People you know here: %d" % entries.size() if not entries.is_empty() else "People"
	if entries.is_empty():
		_detail.text = "You have not got to know anyone here yet."
	for e in entries:
		_grid.add_child(_card(e))


func _festival_rows() -> Array[Dictionary]:
	return FestivalContest.history(GameState.data, GameState.world_flags, GameState.player, Calendar.year_of(GameClock.total_days))


## WU-460: the card text for one `FestivalContest.history` row: festival and month/region, contest, your last placing,
## the reigning champion and your streak. Pure.
static func festival_card_lines(h: Dictionary, region_name: String) -> PackedStringArray:
	var lines := PackedStringArray()
	lines.append(String(h["festival"]))
	lines.append("Month %d · %s" % [int(h["month"]), region_name] if int(h["month"]) > 0 else region_name)
	lines.append(String(h["contest"]))
	if int(h["last_place"]) == 0:
		lines.append("Not entered yet")
	else:
		lines.append("Last: %s, year %d" % [FestivalContest.ordinal(int(h["last_place"])), int(h["last_year"])])
	lines.append("Champion: %s" % h["champion"] if String(h["champion"]) != "" else "Champion: not yet crowned")
	var streak := int(h["streak"])
	if streak > 0:
		lines.append("%d years running" % streak if streak > 1 else "Won last time")
	return lines


## WU-460: one card per contest festival in month order, with the 1st-place keepsake icon (dim until held or held once).
func _build_festivals() -> void:
	var data: GameData = GameState.data
	var rows := _festival_rows()
	_grid.columns = 3
	_header.text = "Festival contests: %d" % rows.size() if not rows.is_empty() else "Festivals"
	if rows.is_empty():
		_detail.text = "No festival contests are held yet."
	for h in rows:
		var region_name := String(data.regions.get(h["region"], {}).get("name", h["region"]))
		var b := UIStyle.button("\n".join(festival_card_lines(h, region_name)), Callable())
		b.name = String(h["event_id"])
		b.custom_minimum_size = Vector2(310, 150)
		b.add_theme_font_size_override("font_size", 15)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var tex := ItemIcon.for_id(data, String(h["keepsake"])) if String(h["keepsake"]) != "" else null
		if tex != null:
			var icon := TextureRect.new()
			icon.name = "Keepsake"
			icon.texture = tex
			icon.custom_minimum_size = Vector2(40, 40)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			icon.offset_left = -48.0
			icon.offset_right = -8.0
			icon.offset_top = 8.0
			icon.offset_bottom = 48.0
			if not bool(h["keepsake_owned"]):
				icon.texture = ItemIcon.greyscale(tex)  # WU-463: the shape stays readable
				icon.modulate = Color(1, 1, 1, 0.4)
			icon.set_meta("owned", bool(h["keepsake_owned"]))
			b.add_child(icon)
		var line := ""
		if String(h["keepsake"]) != "":
			line = "1st prize keepsake: %s (%s)" % [data.items[h["keepsake"]].get("name", h["keepsake"]), "won" if bool(h["keepsake_owned"]) else "not yet won"]
		var show := func() -> void: _detail.text = line
		b.focus_entered.connect(show)
		b.mouse_entered.connect(show)
		_grid.add_child(b)


## Tastes as small item icons: known likes, then "?" for the ones not yet learned.
static func taste_row(data: GameData, known: Array, total: int, tint: Color = Color.WHITE) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for id: String in known:
		var tex := ItemIcon.for_id(data, id)
		if tex == null:
			continue
		var r := TextureRect.new()
		r.texture = tex
		r.custom_minimum_size = Vector2(20, 20)
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r.modulate = tint
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(r)
	for i in maxi(total - known.size(), 0):
		var q := UIStyle.label("?", 16, DIM)
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(q)
	return row


func _card(e: Dictionary) -> Button:
	var data: GameData = GameState.data
	var id := String(e["id"])
	var b := UIStyle.button("", Callable())
	b.name = id
	b.custom_minimum_size = CARD_SIZE
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	b.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)
	var face := TextureRect.new()
	face.texture = PixelFigure.frame(NPC_SCRIPT.look_of(id, Color("9a8f7a")), "down", 0)
	face.custom_minimum_size = Vector2(64, 96)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(face)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	var name_label := UIStyle.label(String(e["name"]), 16, UIStyle.ACCENT)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if bool(e.get("has_news", false)):  # WU-634: the rising star beside the name
		var name_row := HBoxContainer.new()
		name_row.add_theme_constant_override("separation", 4)
		name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_row.name = "NameRow"
		name_row.add_child(name_label)
		var star := NewsStar.new()
		star.name = "NewsStar"
		name_row.add_child(star)
		col.add_child(name_row)
	else:
		col.add_child(name_label)
	if String(e.get("realm_line", "")) != "":  # WU-634: friends who cultivate; mortals show nothing
		var realm := UIStyle.label(String(e["realm_line"]), 13, DIM)
		realm.name = "RealmLine"
		realm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(realm)
	var hearts := maxi((data.family.get("folk_tiers", []) as Array).size(), 1)
	var h := TextureRect.new()
	h.texture = HudIcons.hearts(hearts, int(e["tier_index"]) + 1, 2)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.stretch_mode = TextureRect.STRETCH_KEEP
	col.add_child(h)
	if Folk.is_sworn(data, GameState.player, String(e["id"]), int(e["favor"])):  # GFX-238
		var cord := TextureRect.new()
		cord.texture = HudIcons.cord(2)
		cord.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cord.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cord.stretch_mode = TextureRect.STRETCH_KEEP
		cord.name = "SwornCord"
		col.add_child(cord)
	var tier := UIStyle.label(String(e["tier_name"]), 14)
	tier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(tier)
	var prog := Folk.favor_progress(data, int(e["favor"]))  # WU-722: bar to the next tier
	if String(prog["next"]) != "":
		tier.text = String(prog["text"])
		var bar := ProgressBar.new()
		bar.name = "FavorBar"
		bar.min_value = 0
		bar.max_value = maxi(int(prog["goal"]), 1)
		bar.value = int(prog["have"])
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 6)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var back := StyleBoxFlat.new()
		back.bg_color = UIStyle.ACCENT.darkened(0.75)
		var fill := StyleBoxFlat.new()
		fill.bg_color = UIStyle.ACCENT
		bar.add_theme_stylebox_override("background", back)
		bar.add_theme_stylebox_override("fill", fill)
		col.add_child(bar)
	if String(e.get("next_step", "")) != "":  # WU-588
		var step_text := String(e["next_step"])
		var clause := Folk.road_likes_clause(step_text, (e["likes_known"] as Array).size())
		if clause != "" and UIStyle.label(step_text + clause, 13).get_theme_font("font").get_string_size(step_text + clause, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x <= CARD_TEXT_WIDTH * 2.0 - 24.0:
			step_text += clause  # WU-596: only while it fits the two wrapped rows
		var step := UIStyle.label(step_text, 13, UIStyle.ACCENT.darkened(0.15))
		step.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(step)
	var soon := String(e["birthday_text"]) != "" and int(e["birthday_in"]) <= Folk.BIRTHDAY_SOON_DAYS  # WU-482/593: gold within two weeks
	var dated := String(e["birthday_text"]) == "" or not String(e.get("next_step", "")).contains(String(e["birthday_text"]))
	var bday := UIStyle.label(Folk.birthday_card_line(e, dated).replace("Birthday: ", "Birthday ").replace("Month ", "M").replace(", Day ", " D"), 13, UIStyle.ACCENT.darkened(0.3) if soon else DIM)
	bday.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bday)
	if (e["likes_known"] as Array).is_empty():  # WU-596: say how to learn a like instead of "????"
		var learn := UIStyle.label("Likes: give a gift to learn", 13, DIM)
		learn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(learn)
	else:
		col.add_child(taste_row(data, e["likes_known"], int(e["likes_total"])))
	for line in lesson_lines(id, GameState.lessons_for(id), data, int(e["tier_index"]), String(e["name"])):
		var lesson_label := UIStyle.label(line, 12, UIStyle.ACCENT if line.begins_with("Taught") else (UIStyle.ACCENT.darkened(0.3) if line == LESSON_WAITING else DIM))
		lesson_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(lesson_label)
	if String(e.get("last_gift", "")) != "":
		var gift_label := UIStyle.label(String(e["last_gift"]), 12, DIM)
		gift_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(gift_label)
	# WU-592: no line may run past the card; long ones wrap inside the text column.
	for child in col.get_children():
		if child is Label:
			(child as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			(child as Label).custom_minimum_size.x = CARD_TEXT_WIDTH
	# WU-480: the card grows to its content (never below CARD_SIZE) so no line spills out.
	b.custom_minimum_size.y = maxf(CARD_SIZE.y, col.get_combined_minimum_size().y + 16.0)
	var show := func() -> void: _detail.text = people_detail(e, data)
	b.focus_entered.connect(show)
	b.mouse_entered.connect(show)
	return b


## The full text under the grid for one people entry.
static func people_detail(e: Dictionary, data: GameData) -> String:
	var parts: PackedStringArray = ["%s, %s." % [e["name"], String(e["tier_name"]).to_lower() if String(e["tier_name"]) != "" else "an acquaintance"]]
	var names := func(ids: Array) -> String:
		return ", ".join(PackedStringArray(ids.map(func(i: String) -> String: return String(data.items.get(i, {}).get("name", i)))))
	var likes: Array = e["likes_known"]
	parts.append("Likes: %s." % (names.call(likes) if not likes.is_empty() else "give a gift to learn"))
	var dislikes: Array = e["dislikes_known"]
	if not dislikes.is_empty():
		parts.append("Dislikes: %s." % names.call(dislikes))
	if String(e.get("last_gift", "")) != "":
		parts.append(String(e["last_gift"]) + ".")
	if bool(e.get("has_news", false)):  # WU-634
		parts.append("Has news: congratulate them.")
	return " ".join(parts)


## WU-477: a short phrase for a lesson's effects, e.g. "5 days of practice".
static func effect_short(effects: Dictionary, data: GameData) -> String:
	var bits: PackedStringArray = []
	if effects.has("practice_days"):
		bits.append("%d days of practice" % int(effects["practice_days"]))
	if effects.has("dao_insight"):
		bits.append("Dao insight")
	if effects.has("learn_recipe"):
		bits.append("a recipe")
	if effects.has("learn_technique"):
		bits.append("a technique")
	if effects.has("profession_xp"):
		bits.append("craft experience")
	if effects.has("attributes"):
		bits.append("better " + ", ".join(PackedStringArray((effects["attributes"] as Dictionary).keys())))
	if effects.has("items"):
		bits.append("a keepsake")
	return ", ".join(bits) if not bits.is_empty() else "something useful"


## WU-477: one text line per lesson of `npc_id`: "Taught you: <effect>" or "At <tier>: ???".
## WU-480: a lesson whose tier is reached (`tier_index` >= its tier) but not yet taught reads LESSON_WAITING.
static func lesson_lines(npc_id: String, rows: Array[Dictionary], data: GameData, tier_index: int = -1, npc_name: String = "") -> PackedStringArray:
	var lines: PackedStringArray = []
	var lessons := Folk.lessons_of(data, npc_id)
	for i in rows.size():
		if bool(rows[i]["taught"]):
			lines.append("Taught you: " + effect_short(lessons[i].get("effects", {}), data))
		elif tier_index >= int(lessons[i].get("tier", 0)):
			lines.append(LESSON_WAITING)
		else:
			lines.append("At %s: ???" % rows[i]["tier_name"])
	return lines


## WU-425: the regions whose roamer rosters can field `enemy_id`, by name.
static func roams_in(data: GameData, enemy_id: String) -> PackedStringArray:
	var out := PackedStringArray()
	for rid: String in data.regions:
		for e: Dictionary in data.regions[rid].get("roamers", {}).get("enemies", []):
			if String(e["enemy"]) == enemy_id:
				out.append(String(data.regions[rid].get("name", rid)))
				break
	out.sort()
	return out


## Slot text: the beast and its count when hunted, "???" with where it roams otherwise.
static func hunt_text(data: GameData, c: CharacterData, enemy_id: String) -> String:
	if c.hunt_log.has(enemy_id):
		return "%s\nhunted %d" % [String(data.enemies[enemy_id].get("name", enemy_id)), int(c.hunt_log[enemy_id])]
	return "???\n(roams %s)" % ", ".join(roams_in(data, enemy_id))


## Detail line: the spoils a hunted beast drops, or a hint for an unhunted one.
static func hunt_detail(data: GameData, c: CharacterData, enemy_id: String) -> String:
	if not c.hunt_log.has(enemy_id):
		return "Unhunted. It roams %s." % ", ".join(roams_in(data, enemy_id))
	var nm := String(data.enemies[enemy_id].get("name", enemy_id))
	if c.great_beasts.has(enemy_id):
		nm = Wildlife.display_name(data, enemy_id, true) + " (slain day %d)" % (int(c.great_beasts[enemy_id]) + 1)
	var spoils := Wildlife.spoils_of(c, enemy_id)
	if spoils.is_empty():
		return "%s: spoils unknown." % nm
	var names := PackedStringArray()
	for item_id: String in spoils:
		names.append("%s x%d" % [String(data.items.get(item_id, {}).get("name", item_id)), int(spoils[item_id])])
	var out := "%s. Spoils: %s." % [nm, ", ".join(names)]
	var trophy := Wildlife.great_trophy(data, enemy_id)
	if c.great_beasts.has(enemy_id) and trophy != "":
		out += " Trophy: %s." % String(data.items.get(trophy, {}).get("name", trophy))
	return out


## WU-437: one row per great beast in regions.json order: {enemy, region, name, won, day, trophy, text, detail}.
## Won -> the trophy's name and description; not yet -> "???" with where and which weekday it walks.
static func trophy_rows(c: CharacterData, data: GameData) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for rid: String in data.regions:
		var g: Dictionary = data.regions[rid].get("roamers", {}).get("great", {})
		if g.is_empty():
			continue
		# WU-451/WILD-020: every step of the chain gets its own slot beside the first.
		var blocks := Wildlife.great_chain(g)
		for block: Dictionary in blocks:
			_trophy_row(rows, c, data, rid, g, block)
	return rows


static func _previous_step_beaten(c: CharacterData, g: Dictionary, block: Dictionary) -> bool:
	var chain := Wildlife.great_chain(g)
	var i := chain.find(block)
	return i <= 0 or c.great_beasts.has(String(chain[i - 1].get("enemy", "")))


static func _trophy_row(rows: Array[Dictionary], c: CharacterData, data: GameData, rid: String, g: Dictionary, block: Dictionary) -> void:
	var enemy := String(block["enemy"])
	var won := c.great_beasts.has(enemy)
	var region := String(data.regions[rid].get("name", rid))
	var trophy := Wildlife.great_trophy(data, enemy)
	var item: Dictionary = data.items.get(trophy, {})
	var row := {"enemy": enemy, "region": region, "won": won, "trophy": trophy, "day": -1}
	if won:
		row["day"] = int(c.great_beasts[enemy]) + 1
		row["text"] = "%s\n%s" % [Wildlife.display_name(data, enemy, true), String(item.get("name", "no trophy"))]
		row["detail"] = "%s, slain day %d. %s" % [Wildlife.display_name(data, enemy, true), row["day"], String(item.get("description", ""))]
	elif block != g and not _previous_step_beaten(c, g, block):
		# WU-451: the return beast stays a mystery until the one before it has fallen (its rumour would spoil it).
		row["text"] = "???\n(%s)" % region
		row["detail"] = "Some say a great beast never walks alone."
	else:
		var walk := Calendar.weekday_label(Wildlife.great_day(rid, g))
		row["text"] = "???\n(%s, %s)" % [region, Calendar.weekday_label(Wildlife.great_day(rid, g))]
		row["detail"] = "A great beast walks %s on %s." % [region, walk]
		var rumor := String(block.get("rumor", ""))
		if rumor != "":
			row["rumor"] = rumor
			row["detail"] = "%s\nHunters say: %s" % [row["detail"], rumor]
	if won and Wildlife.is_trail_end(data, rid, enemy):
		# WILD-021: the last beast of a chain closes the trail.
		row["trail_done"] = true
		row["detail"] = "Trail finished. %s" % row["detail"]
	rows.append(row)


func _build_hunts() -> void:
	var data: GameData = GameState.data
	var c: CharacterData = GameState.player
	_grid.columns = 4
	var summary := Wildlife.log_summary(c, data)
	_header.text = summary if summary != "" else "Beasts hunted: none yet"
	for row in trophy_rows(c, data):  # WU-437: the trophy shelf comes first
		var tb := UIStyle.button(String(row["text"]), Callable())
		tb.name = "trophy_" + String(row["enemy"])
		tb.custom_minimum_size = Vector2(230, 80)
		tb.add_theme_font_size_override("font_size", 15)
		tb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if not bool(row["won"]):
			tb.modulate = DIM
		else:
			tb.add_theme_color_override("font_color", UIStyle.WOOD_HIGHLIGHT)
		var tshow := func() -> void: _detail.text = String(row["detail"])
		tb.focus_entered.connect(tshow)
		tb.mouse_entered.connect(tshow)
		_grid.add_child(tb)
	for id in Wildlife.huntable(data):
		var found := c.hunt_log.has(id)
		var b := UIStyle.button(hunt_text(data, c, id), Callable())
		b.name = id
		b.custom_minimum_size = Vector2(230, 80)
		b.add_theme_font_size_override("font_size", 15)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # a long "roams ..." list wraps instead of widening the grid
		b.set_meta("found", found)
		if not found:
			b.modulate = DIM
		var show := func() -> void: _detail.text = hunt_detail(data, c, id)
		b.focus_entered.connect(show)
		b.mouse_entered.connect(show)
		_grid.add_child(b)
