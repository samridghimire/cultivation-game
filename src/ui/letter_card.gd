class_name LetterCard
extends PanelContainer
## WU-643: a friend's letter on paper: parchment-toned panel, the writer's figure and name, the letter text and, for a
## request letter, one line with the item and the days left. "Read later" / "Continue" both close it (the journal keeps
## the text); focus is on Continue, cancel closes. Unless `reduce_motion` is on the paper slides up SLIDE_PX over
## SLIDE_SECONDS. `closed` fires once.

signal closed

const W := 460
const SLIDE_PX := 12.0
const SLIDE_SECONDS := 0.2
const PAPER := Color(0.86, 0.78, 0.6)
const INK := Color(0.2, 0.14, 0.08)

var _title: Label
var _figure: TextureRect
var _face: PortraitBox
var _text: Label
var _ask: Label
var _later: Button
var _continue: Button
var _travel: Button  # WU-652
var _travel_to := ""
var _outing: Button  # WU-661
var _outing_kind := ""
var _outing_to := ""


func _init() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.border_color = Color(0.45, 0.32, 0.16)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(16)
	add_theme_stylebox_override("panel", sb)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size = Vector2(W, 0)
	add_child(box)
	_title = UIStyle.label("", 22, INK)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_figure = TextureRect.new()
	_figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_figure.custom_minimum_size = Vector2(0, 15 * 3 + 6)
	box.add_child(_figure)
	_face = PortraitBox.new(2)  # WU-713: a pack face replaces the figure when the person has one
	_face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_face)
	_text = UIStyle.label("", 17, INK)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_text)
	_ask = UIStyle.label("", 16, Color(0.5, 0.18, 0.1))
	_ask.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_ask)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	_later = UIStyle.button("Read later", close)
	_later.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_later)
	_travel = UIStyle.button("Travel home", _on_travel)
	_travel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_travel.visible = false
	row.add_child(_travel)
	_outing = UIStyle.button("Join the outing", _on_outing)
	_outing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_outing.visible = false
	row.add_child(_outing)
	_continue = UIStyle.button("Continue", close)
	_continue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_continue)


## "Wants 2 Qi Gathering Pill within 12 days." (or "...within 1 day.").
static func ask_line(item_name: String, count: int, days_left: int) -> String:
	return "Hopes for %s within %d %s." % [GiftLeftCard.item_text(item_name, count), days_left, "day" if days_left == 1 else "days"]


## True when the paper should slide in (false under reduce_motion).
static func slides() -> bool:
	return Settings.get_value("reduce_motion") != true


## `request` is {} or {item, count, until} (a Letters request); `today` the current day.
## WU-713: the pack face in the framed box, the small figure otherwise.
func _show_face(npc_id: String) -> void:
	var face := preload("res://src/world/interactables/npc.gd").face_for_id(npc_id)
	_face.set_portrait(face)
	_figure.visible = face == null


func face_box() -> PortraitBox:
	return _face


func open(npc_id: String, npc_name: String, text: String, request: Dictionary = {}, today: int = 0, travel_to: String = "", travel_days: int = 0) -> void:
	_title.text = "A letter from %s" % npc_name
	var look: Dictionary = preload("res://src/world/interactables/npc.gd").look_of(npc_id, Color("9a8f7a"))
	_figure.texture = PixelFigure.frame(look if look.size() > 0 else {"robe": Color(0.8, 0.8, 0.75)}, "down", 0)
	_show_face(npc_id)
	_text.text = text
	var old_face := _title.get_node_or_null("Face")  # WU-657
	if old_face != null:
		old_face.free()
	var face := LogFace.face_rect(npc_id)
	if face != null:
		face.position = Vector2(0, 3)
		_title.add_child(face)
	var data: GameData = GameState.data
	_ask.visible = not request.is_empty()
	if not request.is_empty():
		var iid := String(request.get("item", ""))
		var nm := String(data.items[iid].get("name", iid)) if data != null and data.items.has(iid) else iid
		_ask.text = ask_line(nm, int(request.get("count", 1)), maxi(0, int(request.get("until", today)) - today))
	_travel_to = travel_to
	_outing_kind = ""
	_outing.visible = false
	_travel.visible = travel_to != "" and travel_days > 0
	_travel.text = "Travel home (%d %s)" % [travel_days, "day" if travel_days == 1 else "days"]
	visible = true
	_continue.grab_focus.call_deferred()
	if slides():
		_slide()


## The CenterContainer places the card (and its wrapped text settles) only after a frame; tweening from the position
## before that parked the card at the top of the screen on the first open. So wait a frame, then slide up to where it sits.
func _slide() -> void:
	modulate.a = 0.0
	await get_tree().process_frame
	modulate.a = 1.0
	if not visible:
		return
	# The container's layout may still settle while sliding, so aim at the live centre each step (WU-646).
	create_tween().tween_method(_slide_step, 1.0, 0.0, SLIDE_SECONDS)
	_slide_step(1.0)


func _slide_step(remaining: float) -> void:
	var parent := get_parent() as Control
	if parent == null or not visible:
		return
	position.y = (parent.size.y - size.y) / 2.0 + SLIDE_PX * remaining


## WU-661: the sect's outing notice: no writer, a button from Sects.outing_letter_action ({kind, region, days}).
func open_notice(text: String, action: Dictionary, writer_id: String = "") -> void:
	open("", "the sect", text)
	_title.text = "A notice from the sect"
	if writer_id != "":  # WU-665: the sect's senior disciple signs it
		var look: Dictionary = preload("res://src/world/interactables/npc.gd").look_of(writer_id, Color("9a8f7a"))  # WU-668: and holds the pen
		if look.size() > 0:
			_figure.texture = PixelFigure.frame(look, "down", 0)
			_show_face(writer_id)
		var face := LogFace.face_rect(writer_id)
		if face != null:
			face.position = Vector2(0, 3)
			_title.add_child(face)
	_outing_kind = String(action.get("kind", ""))
	_outing_to = String(action.get("region", ""))
	_outing.visible = _outing_kind != ""
	if _outing_kind == "travel":
		var d := int(action.get("days", 0))
		_outing.text = "Travel to the hall (%d %s)" % [d, "day" if d == 1 else "days"]
	else:
		_outing.text = "Join the outing"
	if _outing.visible:
		_outing.grab_focus.call_deferred()


func _on_outing() -> void:
	var kind := _outing_kind
	var to := _outing_to
	close()
	if kind == "join":
		GameState.join_outing()
	elif kind == "travel" and to != "":
		GameState.travel(to)


func outing_button() -> Button:
	return _outing


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## WU-652: close the card, then take the road (the same GameState.travel the road signs use).
func _on_travel() -> void:
	var to := _travel_to
	close()
	if to != "":
		GameState.travel(to)


func travel_button() -> Button:
	return _travel


func continue_button() -> Button:
	return _continue


func later_button() -> Button:
	return _later


func has_face() -> bool:
	return _title.get_node_or_null("Face") != null


func text_value() -> String:
	return _text.text


func ask_text() -> String:
	return _ask.text if _ask.visible else ""


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
