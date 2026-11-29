class_name OutingCard
extends PanelContainer
## WU-659: the sect outing seen: opened from EventBus.outing_finished(summary). A band in the season's colour, the
## region, days away, what you brought back (item icons with counts, max 6 then "+n more"), foes defeated,
## contribution and, when a sect-mate came, their face and name. OK / Esc / B close it; focus is on OK. `closed` fires once.

signal closed

const W := 420
const MAX_ITEMS := 6
const SEASON_COLORS := {"Spring": Color(0.45, 0.7, 0.4), "Summer": Color(0.3, 0.65, 0.5), "Autumn": Color(0.8, 0.55, 0.2), "Winter": Color(0.6, 0.72, 0.85)}

var _band: ColorRect
var _title: Label
var _days: Label
var _items_row: HBoxContainer
var _items_text: Label
var _foes: Label
var _contribution: Label
var _mate_row: HBoxContainer
var _mate_text: Label
var _ok: Button
var _caption: Label


func _init() -> void:
	var style_source := UIStyle.panel()
	add_theme_stylebox_override("panel", style_source.get_theme_stylebox("panel"))
	style_source.free()
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size = Vector2(W, 0)
	add_child(box)
	_band = ColorRect.new()
	_band.custom_minimum_size = Vector2(0, 8)
	box.add_child(_band)
	_title = UIStyle.label("", 22, Color(0.95, 0.8, 0.35))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_title)
	_days = UIStyle.label("", 17)
	box.add_child(_days)
	_items_row = HBoxContainer.new()
	_items_row.add_theme_constant_override("separation", 10)
	box.add_child(_items_row)
	_caption = UIStyle.label("", 16, Color(0.8, 0.8, 0.7))
	_caption.custom_minimum_size = Vector2(0, 22)
	box.add_child(_caption)
	_items_text = UIStyle.label("", 17)
	_items_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_items_text)
	_foes = UIStyle.label("", 17)
	box.add_child(_foes)
	_contribution = UIStyle.label("", 17, Color(0.6, 0.9, 0.6))
	box.add_child(_contribution)
	_mate_row = HBoxContainer.new()
	_mate_row.add_theme_constant_override("separation", 8)
	box.add_child(_mate_row)
	_mate_text = UIStyle.label("", 17)
	_mate_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mate_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mate_row.add_child(_mate_text)
	_ok = UIStyle.button("OK", close)
	box.add_child(_ok)


static func title_for(region_name: String) -> String:
	return "The sect outing to %s" % region_name


static func mate_day_title(region_name: String, mate_name: String) -> String:
	return "A day in %s with %s" % [region_name, mate_name]


static func days_line(days: int) -> String:
	return "%d %s away" % [days, "day" if days == 1 else "days"]


static func mate_line(name: String, favor: int) -> String:
	return "%s walked the road with you%s." % [name, " (+%d favor)" % favor if favor > 0 else ""]


## The summary's items as [[item_id, count]] in id order: at most MAX_ITEMS shown, the rest counted in `more`.
static func shown_items(items: Dictionary) -> Dictionary:
	var ids: Array = items.keys()
	ids.sort()
	var shown: Array = []
	for id: Variant in ids.slice(0, MAX_ITEMS):
		shown.append([String(id), int(items[id])])
	return {"shown": shown, "more": maxi(0, ids.size() - MAX_ITEMS)}


## `summary` is {region, days, items, foes_won, contribution, mate_id, favor} (EventBus.outing_finished).
func open(summary: Dictionary) -> void:
	var data: GameData = GameState.data
	_band.color = SEASON_COLORS.get(Calendar.season_of(GameClock.total_days), Color(0.5, 0.5, 0.5))
	var region_name := Exploration.region_name(data, String(summary.get("region", "")))
	var is_day := String(summary.get("kind", "")) == "mate_day"  # WU-663
	var mate_npc: CharacterData = GameState.npcs.get(String(summary.get("mate_id", "")))
	if is_day:
		var mid := String(summary.get("mate_id", ""))
		_title.text = mate_day_title(region_name, mate_npc.name if mate_npc != null else mid)
	else:
		_title.text = title_for(region_name)
	_days.text = days_line(int(summary.get("days", 1)))
	for c in _items_row.get_children():
		c.free()
	var items: Dictionary = summary.get("items", {})
	var picked := shown_items(items)
	for pair: Array in picked["shown"]:
		var cell := PanelContainer.new()  # focusable so a gamepad can read the name (WU-665)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 3)
		cell.add_child(hb)
		var iid := String(pair[0])
		var iname := String(data.items[iid].get("name", iid)) if data != null and data.items.has(iid) else iid
		var cap := "%d %s" % [int(pair[1]), iname]
		cell.tooltip_text = cap
		cell.focus_mode = Control.FOCUS_ALL
		cell.add_theme_stylebox_override("panel", _cell_style(false))
		cell.focus_entered.connect(_on_cell_focus.bind(cell, cap, true))
		cell.focus_exited.connect(_on_cell_focus.bind(cell, cap, false))
		var icon := TextureRect.new()
		icon.texture = ItemIcon.for_id(data, String(pair[0]))
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP
		hb.add_child(icon)
		hb.add_child(UIStyle.label("x%d" % int(pair[1]), 16))
		_items_row.add_child(cell)
	if int(picked["more"]) > 0:
		_items_row.add_child(UIStyle.label("+%d more" % int(picked["more"]), 16))
	_caption.text = ""
	_caption.visible = not items.is_empty()
	_items_text.visible = items.is_empty()
	_items_text.text = "Nothing worth carrying home." if items.is_empty() else ""
	_foes.text = "Foes defeated: %d" % int(summary.get("foes_won", 0))
	_contribution.text = "+%d contribution" % int(summary.get("contribution", 0))
	_contribution.visible = not is_day
	var mate_id := String(summary.get("mate_id", ""))
	_mate_row.visible = mate_id != ""
	var old := _mate_row.get_node_or_null("Face")
	if old != null:
		old.free()
	if mate_id != "":
		var face := LogFace.face_rect(mate_id)
		if face != null:
			_mate_row.add_child(face)
			_mate_row.move_child(face, 0)
		var npc: CharacterData = GameState.npcs.get(mate_id)
		_mate_text.text = mate_line(npc.name if npc != null else mate_id, int(summary.get("favor", 0)))
	visible = true
	_ok.grab_focus.call_deferred()


static func _cell_style(focused: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.12) if focused else Color(0, 0, 0, 0)
	sb.set_border_width_all(2 if focused else 0)
	sb.border_color = Color(0.95, 0.8, 0.35)
	sb.set_content_margin_all(3)
	return sb


func _on_cell_focus(cell: PanelContainer, cap: String, focused: bool) -> void:
	cell.add_theme_stylebox_override("panel", _cell_style(focused))
	_caption.text = cap if focused else ""


## The caption line under the icons: "<count> <name>" of the focused item.
func caption_text() -> String:
	return _caption.text


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func button() -> Button:
	return _ok


func title_text() -> String:
	return _title.text


func contribution_text() -> String:
	return _contribution.text


func contribution_visible() -> bool:
	return _contribution.visible


func foes_text() -> String:
	return _foes.text


func items_count() -> int:
	return _items_row.get_child_count()


func empty_text() -> String:
	return _items_text.text if _items_text.visible else ""


func mate_text() -> String:
	return _mate_text.text if _mate_row.visible else ""


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
