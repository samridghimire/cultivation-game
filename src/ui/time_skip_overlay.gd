class_name TimeSkipOverlay
extends Control
## Short overlay after a long action skips time (UI-010): "Meditating... 1 month",
## a progress bar that fills over FILL_SECONDS, then the TimeSkip.summarize lines.
## World and menu input is locked while it shows; any key/button press dismisses it.

signal closed

const FILL_SECONDS := 0.6
const HOLD_SECONDS := 1.8

var _title: Label
var _bar: ProgressBar
var _lines: VBoxContainer  ## WU-837: one row per line (an optional item icon, then the text)
var _text := ""
var _hint: Label
var _tween: Tween
var _gather: QiGathering
var _center: CenterContainer
var _dim: ColorRect
var _lend_npc: Node = null
## GFX-221: one tile (px) between the helping player and the villager.
const LEND_GAP := 40.0


## GFX-231: tea centres are a sprite's width plus the table's apart, so the seated pair never touch.
static func tea_gap() -> float:
	var s := float(Sprites.scale())
	return 16.0 * s + 14.0 * WorkProps.prop_scale(s)
var _tea_seated := false  ## GFX-228: the player sits for tea; _end_lend stands them up

## GFX-213: skips whose title is one of these show the qi gathering around the player.
const QI_TITLES := ["Meditating", "In seclusion"]


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	_dim = dim
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var panel := UIStyle.card(Vector2(440, 0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	_title = UIStyle.label("", 24, UIStyle.ACCENT)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(400, 16)
	_bar.show_percentage = false
	_bar.max_value = 1.0
	_bar.step = 0.0
	box.add_child(_bar)
	_lines = VBoxContainer.new()
	_lines.add_theme_constant_override("separation", 4)
	box.add_child(_lines)
	_hint = UIStyle.label("Press any button to continue", 14, Color(0.7, 0.7, 0.7))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_hint)
	var center := UIStyle.centered(panel)
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_center = center
	_gather = QiGathering.new()
	add_child(_gather)
	_bar.value_changed.connect(func(v: float) -> void: _gather.on_bar(v))


## Show a TimeSkip.summarize() result: {title, days, lines}.
func show_skip(summary: Dictionary, plays_cycle: bool = false) -> void:
	if _tween != null:
		_tween.kill()
	if summary.has("card_title"):  # WU-599: a card with its own title and no duration
		_title.text = String(summary["card_title"])
	else:
		_title.text = "%s... %s" % [summary.get("title", "Time passes"), Calendar.format_duration(int(summary.get("days", 0)))]
	_fill_lines(summary)
	_lines.modulate.a = 0.0
	_bar.value = 0.0
	_bar.visible = not summary.has("card_title")
	visible = true
	# GFX-217: a lighter dim while the world plays its day cycle, so it shows through
	_dim.color.a = 0.25 if plays_cycle else 0.45
	var seated := QI_TITLES.has(String(summary.get("title", "")))
	_center.offset_top = 260.0 if seated else 0.0  # the panel drops below the meditating player
	if seated:
		_gather.begin(GameState.last_cultivate_density)
	else:
		_gather.end()
	_set_player_seated(seated)
	_begin_lend(String(summary.get("lend_npc", "")), String(summary.get("tea_npc", "")))
	if seated:
		Audio.play("meditate_hum")  # WU-573
	_tween = create_tween()
	_tween.tween_property(_bar, "value", 1.0, FILL_SECONDS)
	if bool(summary.get("deed", false)):  # WU-837: the card is a result, not a wait
		_tween.tween_callback(func() -> void: _bar.visible = false)
	_tween.tween_property(_lines, "modulate:a", 1.0, 0.15)
	_tween.tween_interval(float(summary.get("hold", HOLD_SECONDS)))
	_tween.tween_callback(close)


## The summary text currently shown (for tests).
func summary_text() -> String:
	return _text


## WU-837: the rows currently shown, as [{text, icon: bool}] (for tests).
func row_info() -> Array:
	var out: Array = []
	for r in _lines.get_children():
		out.append({"text": (r.get_child(r.get_child_count() - 1) as Label).text, "icon": r.get_child_count() > 1})
	return out


func _fill_lines(summary: Dictionary) -> void:
	for c in _lines.get_children():
		_lines.remove_child(c)
		c.queue_free()
	var lines: Array = summary.get("lines", [])
	var icons: Array = summary.get("icons", [])
	_text = "\n".join(PackedStringArray(lines))
	for i in lines.size():
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 6)
		var id := String(icons[i]) if i < icons.size() else ""
		var tex: Texture2D = null
		if id.begins_with("ui_"):  # WU-843: the favour heart (a loss is dimmed)
			tex = Sprites.texture(id)
		elif id != "" and GameState.data != null:
			tex = ItemIcon.for_id(GameState.data, id)
		if tex != null:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(ItemIcon.SIZE * 2, ItemIcon.SIZE * 2)
			if id == "ui_heart_lost":
				tr.modulate = Color(1, 1, 1, 0.45)
			row.add_child(tr)
		var l := UIStyle.label(String(lines[i]), 18)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if tex == null:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:  # WU-838: a reward row reads across; a one-line label never wraps per glyph
			l.text = TimeSkip.cut_title(String(lines[i]), 40)
			l.autowrap_mode = TextServer.AUTOWRAP_OFF
			l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.add_child(l)
		_lines.add_child(row)


func close() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	if not visible:
		return
	visible = false
	_gather.end()
	_set_player_seated(false)
	_end_lend()
	if QI_TITLES.has(_title.text.get_slice("...", 0)):
		Audio.play("bell")  # WU-573
	closed.emit()


## Runs before GUI input: swallow everything so the menu underneath and the
## world stay locked, and let any fresh press dismiss the overlay.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()
	if is_dismiss_event(event):
		close()


## A press (not a release, echo or stick motion) of a key, gamepad or mouse button.
static func is_dismiss_event(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo
	if event is InputEventJoypadButton or event is InputEventMouseButton:
		return event.pressed
	return false


func _set_player_seated(on: bool) -> void:
	var p := get_tree().get_first_node_in_group("player") if is_inside_tree() else null
	if p != null and p.has_method("set_seated"):
		p.set_seated(on)


## GFX-221: stand the player one tile beside the villager they help, both facing the prop (visual only).
func _begin_lend(npc_id: String, tea_id: String = "") -> void:
	_end_lend()
	if tea_id != "":
		npc_id = tea_id
	if npc_id == "" or not is_inside_tree():
		return
	var p := get_tree().get_first_node_in_group("player")
	if p == null or not p.has_method("begin_lend"):
		return
	for n in get_tree().get_nodes_in_group("npc"):
		if n.get("npc_id") == npc_id:
			_lend_npc = n
			if tea_id != "":
				n.set_tea(true, n.position)
			else:
				n.set_lending(true)
			var region: Dictionary = GameState.data.regions.get(GameState.current_region, {})
			var spot := Scenery.lend_spot(region, n.position, tea_gap() if tea_id != "" else LEND_GAP)
			if tea_id != "":
				n.set_tea(true, spot)
			p.begin_lend(spot, (n.position - spot).normalized())
			if tea_id != "" and p.has_method("set_seated"):
				_tea_seated = true
				p.set_seated(true)  # GFX-228: both sit for tea
			# WU-585: the card drops below the pair, or rises above it when they stand in the lower half
			var screen_y: float = (n as Node2D).get_global_transform_with_canvas().origin.y
			_center.offset_top = -480.0 if screen_y > get_viewport_rect().size.y * 0.45 else 260.0
			return


func _end_lend() -> void:
	if is_instance_valid(_lend_npc):
		if _lend_npc.has_method("is_tea") and _lend_npc.is_tea():
			_lend_npc.set_tea(false)
		else:
			_lend_npc.set_lending(false)
	_lend_npc = null
	var p := get_tree().get_first_node_in_group("player") if is_inside_tree() else null
	if p != null and p.has_method("end_lend"):
		p.end_lend()
		if p.has_method("set_seated") and _tea_seated:
			p.set_seated(false)
	_tea_seated = false
