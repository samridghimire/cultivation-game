class_name YearEndCard
extends PanelContainer
## WU-669: the sect's year-end gathering seen: opened from EventBus.year_end_attended(summary). The sect's text, the
## contribution gained and each friend present with their face and line. Close / Esc / B close it; focus is on Close.
## `closed` fires once.

signal closed

const W := 460
const MAX_GUESTS := 4

var _title: Label
var _text: Label
var _contribution: Label
var _guests: VBoxContainer
var _close: Button


func _init() -> void:
	var style_source := UIStyle.panel()
	add_theme_stylebox_override("panel", style_source.get_theme_stylebox("panel"))
	style_source.free()
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size = Vector2(W, 0)
	add_child(box)
	var band := ColorRect.new()
	band.color = Color(0.75, 0.22, 0.18)
	band.custom_minimum_size = Vector2(0, 8)
	box.add_child(band)
	_title = UIStyle.label("The year-end gathering", 22, Color(0.95, 0.8, 0.35))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_text = UIStyle.label("", 17)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_text)
	_contribution = UIStyle.label("", 17, Color(0.6, 0.9, 0.6))
	box.add_child(_contribution)
	_guests = VBoxContainer.new()
	_guests.add_theme_constant_override("separation", 6)
	box.add_child(_guests)
	_close = UIStyle.button("Close", close)
	box.add_child(_close)


## `summary` is {text, contribution, guests: [{id, name, line}]} (EventBus.year_end_attended).
func open(summary: Dictionary) -> void:
	_text.text = String(summary.get("text", ""))
	_contribution.text = "+%d contribution" % int(summary.get("contribution", 0))
	for c in _guests.get_children():
		_guests.remove_child(c)
		c.free()
	var guests: Array = summary.get("guests", [])
	for g: Dictionary in guests.slice(0, MAX_GUESTS):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var face := LogFace.face_rect(String(g.get("id", "")))
		if face != null:
			row.add_child(face)
		var l := UIStyle.label(String(g.get("line", "")), 16)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		_guests.add_child(row)
	if guests.size() > MAX_GUESTS:
		_guests.add_child(UIStyle.label("+%d more at the tables" % (guests.size() - MAX_GUESTS), 16, Color(0.8, 0.8, 0.7)))
	visible = true
	_close.grab_focus.call_deferred()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func button() -> Button:
	return _close


func guest_count() -> int:
	return _guests.get_child_count()


func body_text() -> String:
	return _text.text


func contribution_text() -> String:
	return _contribution.text


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
