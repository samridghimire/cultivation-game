class_name ChoiceMenu
extends PanelContainer
## Modal list of actions offered by an Interactable (see Interactable.menu_options).

signal closed

## Screen height kept free for the title, description line and panel padding.
const MENU_MARGIN := 190.0
## WU-582: height of the place strip (the encounter card's is 120).
const STRIP_HEIGHT := 96.0

var _source: Node
var _title: Label
var _strip: EncounterScene  ## WU-582: the place picture above an explore site's title
var _buttons: VBoxContainer
var _scroll: ScrollContainer
var _description: Label
var _note: Label  # WU-785: an option's own note line under the description (dimmed when `note_dim`), with a tooltip
var _desc_rule: HSeparator  ## WU-741: the rule above the info row
var _portrait: PortraitBox
var _friend_row: HBoxContainer
var _friend_label: Label
var _friend_hearts: TextureRect
var _likes_label: Label  ## WU-539
var _teach_box: VBoxContainer  ## WU-537: the "Teaches:" lines under the friend row
var _refocus_cycle := false  ## WU-857: after a cycle row is used the rebuilt menu keeps focus on it


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(440, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)  # WU-568: no gap between the rule and the first row
	add_child(box)
	_strip = EncounterScene.new()
	_strip.custom_minimum_size = Vector2(0, STRIP_HEIGHT)
	_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_strip.visible = false
	box.add_child(_strip)
	# WU-850: the portrait sits beside the name / hearts header; the option rows below use the full width.
	var head_row := HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 12)
	box.add_child(head_row)
	_portrait = PortraitBox.new()
	head_row.add_child(_portrait)
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_row.add_child(head)
	_title = UIStyle.label("", 22, UIStyle.ACCENT)
	head.add_child(_title)
	# A rule under the title so it does not read as one of the options (WU-161).
	head.add_child(HSeparator.new())
	# WU-418: friendship tier name and heart row under a villager's name.
	_friend_row = HBoxContainer.new()
	_friend_row.add_theme_constant_override("separation", 8)
	_friend_row.visible = false
	_friend_hearts = TextureRect.new()
	_friend_hearts.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_friend_hearts.stretch_mode = TextureRect.STRETCH_KEEP
	_friend_row.add_child(_friend_hearts)
	_friend_label = UIStyle.label("", 15, Color(0.85, 0.75, 0.6))
	_friend_row.add_child(_friend_label)
	head.add_child(_friend_row)
	_likes_label = UIStyle.label("", 14, Color(0.7, 0.8, 0.7))
	_likes_label.visible = false
	head.add_child(_likes_label)
	_teach_box = VBoxContainer.new()
	_teach_box.visible = false
	head.add_child(_teach_box)
	# Long menus (a sect's whole shop) scroll instead of running off the screen (WU-065).
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	box.add_child(_scroll)
	_buttons = VBoxContainer.new()
	_buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_buttons)
	_desc_rule = HSeparator.new()
	box.add_child(_desc_rule)
	_description = UIStyle.label("", 14, Color(0.7, 0.7, 0.75))
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description.custom_minimum_size = Vector2(0, 22)
	box.add_child(_description)
	_note = UIStyle.label("", 14, Color(0.85, 0.8, 0.55))
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.mouse_filter = Control.MOUSE_FILTER_STOP
	_note.visible = false
	box.add_child(_note)


func _ready() -> void:
	# Refit when the window or the UI scale changes while a menu is open (WU-068).
	# A method callable, so the connection goes away when the menu is freed (the viewport outlives it).
	get_viewport().size_changed.connect(_on_viewport_resized)
	Settings.changed.connect(_on_setting_changed)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func open_for(source: Node) -> void:
	_source = source
	_rebuild()
	visible = true


## Whether the friendship heart row is shown (test hook).
func hearts_visible() -> bool:
	return _friend_row.visible


func friendship_text() -> String:
	return _friend_label.text


func _set_header(header: Dictionary) -> void:
	_friend_row.visible = not header.is_empty()
	_likes_label.text = String(header.get("likes", ""))
	_likes_label.visible = _likes_label.text != ""
	if header.is_empty():
		return
	_friend_label.text = String(header["label"])
	_friend_hearts.texture = header["hearts"]


## WU-537: rows of [{text, known}] under the title; known ones are greyed with a check mark.
func _set_teaches(lines: Array) -> void:
	for child in _teach_box.get_children():
		_teach_box.remove_child(child)
		child.queue_free()
	_teach_box.visible = not lines.is_empty()
	if lines.is_empty():
		return
	_teach_box.add_child(UIStyle.label("Teaches:", 15, Color(0.85, 0.75, 0.6)))
	for line: Dictionary in lines:
		var known := bool(line.get("known", false))
		var l := UIStyle.label(("  \u2713 " if known else "  - ") + String(line["text"]), 14,
			Color(0.55, 0.55, 0.58) if known else (UIStyle.ACCENT if bool(line.get("ready", false)) else Color(0.85, 0.85, 0.9)))
		_teach_box.add_child(l)


## Test hook: the visible "Teaches:" texts.
func teaches_texts() -> PackedStringArray:
	var out := PackedStringArray()
	if _teach_box.visible:
		for child in _teach_box.get_children():
			out.append((child as Label).text)
	return out


## Test hook: the visible "Likes:" line ("" when hidden).
func likes_text() -> String:
	return _likes_label.text if _likes_label.visible else ""


## WU-582: shows the place strip when the source names a look (explore sites), else hides it.
func _set_strip() -> void:
	var look := String(_source.menu_scene_look()) if _source.has_method("menu_scene_look") else ""
	_strip.visible = look != ""
	if _strip.visible:
		_strip.show_encounter({}, look)
		_strip.custom_minimum_size = Vector2(0, STRIP_HEIGHT)
		_strip.size = Vector2(_strip.size.x, STRIP_HEIGHT)


## Test hook: whether the place strip shows, and its height.
func strip_visible() -> bool:
	return _strip.visible


func strip_height() -> float:
	return _strip.custom_minimum_size.y


func portrait_visible() -> bool:
	return _portrait.visible


func close() -> void:
	if not visible:
		return
	visible = false
	if is_instance_valid(_source) and _source.has_method("on_menu_closed"):
		_source.on_menu_closed()
	_source = null
	closed.emit()


func _rebuild() -> void:
	for child in _buttons.get_children():
		_buttons.remove_child(child)  # WU-485: gone now, so the old rows no longer pad the panel's height
		child.queue_free()
	_title.text = _source.display_name
	_set_strip()
	_portrait.set_portrait(_source.portrait_texture() if _source.has_method("portrait_texture") else null)
	_set_header(_source.menu_header() if _source.has_method("menu_header") else {})
	_set_teaches(_source.menu_teaches() if _source.has_method("menu_teaches") else [])
	var options: Array[Dictionary] = _source.menu_options()
	if options.is_empty():
		_buttons.add_child(UIStyle.label("There is nothing to do here.", 16))
	for option in options:
		var b := UIStyle.button(row_label(option), _choose.bind(option))
		if option.has("cycle"):
			_make_cycle_row(b, option)
		if option.get("icon") is Texture2D:
			ItemIcon.apply(b, option["icon"])
		b.disabled = option.get("disabled", false)
		var reason: String = String(option.get("reason", ""))
		b.tooltip_text = reason
		if option.has("color"):
			UIStyle.tint_button_text(b, option["color"])
			b.add_theme_color_override("font_disabled_color", Color(option["color"]).lerp(Color("d8cbb0"), 0.35))  # WU-730: a disabled row keeps its hue, muted
		var refused := b.disabled and reason != ""
		var warn := refused or String(option.get("tone", "")) == "warning"
		# A warning-toned option keeps its own description, only tinted.
		var line: String = reason if refused else String(option.get("description", ""))
		if b.disabled:
			b.focus_mode = Control.FOCUS_ALL
		if not refused and String(option.get("note_tip", "")) != "":
			b.tooltip_text = String(option["note_tip"])
		b.focus_entered.connect(_show_line.bind(line, warn, option))
		b.mouse_entered.connect(_show_line.bind(line, warn, option))
		_buttons.add_child(b)
	var leave := UIStyle.button("Leave", close)
	leave.focus_entered.connect(_show_line.bind("", false, {}))
	_buttons.add_child(leave)
	_description.text = ""
	_desc_rule.visible = false
	_description.visible = false  # WU-739: the info row shows only while it has text (the first focus fills it)
	_fit_scroll.call_deferred()
	_focus_first.call_deferred()


## WU-857: a cycle row (option `cycle: Callable`) is not a choice: accept or left/right calls it (it changes some state,
## e.g. the combat tactic), the menu is rebuilt from its source (so other rows re-rate) and focus stays on the row.
func _make_cycle_row(b: Button, option: Dictionary) -> void:
	b.name = "CycleRow"
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.gui_input.connect(func(ev: InputEvent) -> void:
		if ev.is_action_pressed("ui_left") or ev.is_action_pressed("ui_right"):
			b.accept_event()
			_cycle(option))


func _cycle(option: Dictionary) -> void:
	(option["cycle"] as Callable).call()
	_refocus_cycle = true
	_rebuild()


## WU-857: the 'Tactic: Press (odds 72 in 100) ◂▸' cycle row for fights against `enemy`.
static func tactic_option(enemy: Dictionary) -> Dictionary:
	var c: CharacterData = GameState.player
	var t: Dictionary = GameState.data.combat_tactics.get(c.combat_tactic, {})
	var chance := Combat.win_chance(c, GameState.data, enemy)
	return {
		"label": "Tactic: %s (odds %d in 100) \u25c2\u25b8" % [String(t.get("name", c.combat_tactic)), roundi(chance * 100.0)],
		"description": String(t.get("blurb", "")),
		"cycle": func() -> void: GameState.set_combat_tactic(Combat.next_tactic(GameState.data, GameState.player.combat_tactic)),
		"action": func() -> void: pass,
	}


## Rows that are choices (not the cycle row, nor Leave), for tests.
func choice_rows() -> Array[Button]:
	var out: Array[Button] = []
	for child in _buttons.get_children():
		if child is Button and child.name != "CycleRow" and not child.is_queued_for_deletion():
			out.append(child)
	return out


func cycle_row() -> Button:
	return _buttons.get_node_or_null("CycleRow") as Button


## WU-844: a greyed row names its reason inline (like dialogue choices), unless the label already ends in a parenthetical.
static func row_label(option: Dictionary) -> String:
	var text: String = String(option["label"])
	var reason: String = String(option.get("reason", ""))
	if option.get("disabled", false) and reason != "" and not text.ends_with(")"):
		text += "  (%s)" % reason
	return text


## Caps the button list's height so the title, description and a margin stay on screen.
func _fit_scroll() -> void:
	if not is_inside_tree():
		return
	var room := get_viewport_rect().size.y - MENU_MARGIN - (STRIP_HEIGHT + 6.0 if _strip.visible else 0.0)  # REVIEW: WU-582's place strip takes screen height too
	_scroll.custom_minimum_size.y = minf(_buttons.get_combined_minimum_size().y, maxf(room, 160.0))
	reset_size()  # WU-485: size the panel to its content (a menu opened after a taller one shrinks back)


func _on_viewport_resized() -> void:
	_fit_scroll.call_deferred()


func _on_setting_changed(key: String, _value: Variant) -> void:
	if key == "ui_scale":
		_fit_scroll.call_deferred()


func _show_line(text: String, warn: bool, option: Dictionary = {}) -> void:
	var note := String(option.get("note", ""))
	_note.text = note
	_note.visible = note != "" and text != ""
	_note.tooltip_text = String(option.get("note_tip", ""))
	_note.add_theme_color_override("font_color", Color(0.5, 0.5, 0.55) if bool(option.get("note_dim", false)) else Color(0.85, 0.8, 0.55))
	_description.text = text
	_desc_rule.visible = text != ""
	_description.visible = text != ""  # WU-739: no empty band under "Leave"
	if is_inside_tree():
		reset_size.call_deferred()
	_description.add_theme_color_override("font_color", UIStyle.CATEGORY_COLORS["warning"] if warn else Color(0.7, 0.7, 0.75))


func _choose(option: Dictionary) -> void:
	if option.get("disabled", false):
		return
	if option.has("cycle"):
		_cycle(option)
		return
	(option["action"] as Callable).call()
	if option.get("keep_open", false) and visible and GameState.player.alive:
		_rebuild()
	else:
		close()


func _focus_first() -> void:
	if _refocus_cycle:
		_refocus_cycle = false
		var row := cycle_row()
		if row != null:
			row.grab_focus()
			return
	for child in _buttons.get_children():
		if child is Button and not child.disabled and not child.is_queued_for_deletion():
			child.grab_focus()
			return
