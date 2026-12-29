class_name SettingsScreen
extends PanelContainer
## Modal settings editor used by the main menu and the pause menu. Every
## change is applied and saved immediately through the Settings autoload.
## A Controls page (UI-003c) lists every action with its first key and first
## gamepad button; "Rebind" waits for the next key / button press (Esc cancels
## a key rebind) and InputConfig swaps bindings on conflicts and saves them.

signal closed

const SLIDERS := [
	["ui_scale", "UI Scale"],
	["master_volume", "Master Volume"],
	["music_volume", "Music Volume"],
	["sfx_volume", "Effects Volume"],
	["ambience_volume", "Ambience Volume"],
]

var _fullscreen: CheckButton
var _hints: OptionButton
var _autosave: CheckButton
var _yearly_recap: CheckButton
var _fast_skips: CheckButton
var _animate_fights: CheckButton
var _ambient: CheckButton
var _reduce_motion: CheckButton
var _auto_cast: CheckButton
var _show_all_labels: CheckButton
var _guide_marker: CheckButton
var _key_help: CheckButton
var _letters: OptionButton  # WU-646: 0 = open a card, 1 = note in the log
var _wake_events: CheckButton
var _sliders: Dictionary = {}  # setting key -> HSlider
var _value_labels: Dictionary = {}  # setting key -> Label
var _general: VBoxContainer
var _controls: VBoxContainer
var _control_grid: GridContainer
var _control_status: Label
var _controls_button: Button
## [action, "key" | "joy"] while waiting for a press to rebind, else [].
var _waiting: Array = []


func _init() -> void:
	var frame := UIStyle.card_style()
	# WU-840: the rows sat 2 px inside the frame border; widen the sides only (the window is already as tall as a Deck allows).
	frame.content_margin_left = 20.0
	frame.content_margin_right = 20.0
	add_theme_stylebox_override("panel", frame)
	custom_minimum_size = Vector2(496, 0)
	visible = false
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	add_child(outer)
	outer.add_child(UIStyle.label("Settings", 26, UIStyle.ACCENT))
	_general = VBoxContainer.new()
	_general.add_theme_constant_override("separation", 0)
	outer.add_child(_general)
	var box := _general
	_build_controls(outer)

	_fullscreen = CheckButton.new()
	_fullscreen.text = "Fullscreen"
	_fullscreen.add_theme_font_size_override("font_size", 18)
	_fullscreen.toggled.connect(func(on: bool): Settings.set_value("window_mode", "fullscreen" if on else "windowed"))
	box.add_child(_fullscreen)
	var hints_row := HBoxContainer.new()
	hints_row.add_theme_constant_override("separation", 12)
	hints_row.add_child(UIStyle.label("HUD hints", 18))
	_hints = OptionButton.new()
	_hints.add_theme_font_size_override("font_size", 18)
	for n in 4:
		_hints.add_item("Off" if n == 0 else str(n), n)
	_hints.item_selected.connect(func(i: int): Settings.set_value("hud_hints", i))
	hints_row.add_child(_hints)
	box.add_child(hints_row)
	_autosave = CheckButton.new()
	_autosave.text = "Autosave (travel, breakthroughs, monthly)"
	_autosave.add_theme_font_size_override("font_size", 18)
	_autosave.toggled.connect(func(on: bool): Settings.set_value("autosave", on))
	box.add_child(_autosave)
	_yearly_recap = CheckButton.new()
	_yearly_recap.text = "Yearly recap (card with your year in review)"
	_yearly_recap.add_theme_font_size_override("font_size", 18)
	_yearly_recap.toggled.connect(func(on: bool): Settings.set_value("yearly_recap", on))
	box.add_child(_yearly_recap)
	_wake_events = CheckButton.new()  # WU-538
	_wake_events.text = "Wake from long meditation for festivals and hunts"
	_wake_events.add_theme_font_size_override("font_size", 16)
	_wake_events.toggled.connect(func(on: bool): Settings.set_value("wake_for_events", on))
	box.add_child(_wake_events)

	_fast_skips = CheckButton.new()
	_fast_skips.text = "Fast time skips (no meditation/travel overlay)"
	_fast_skips.add_theme_font_size_override("font_size", 18)
	_fast_skips.toggled.connect(func(on: bool): Settings.set_value("fast_time_skips", on))
	box.add_child(_fast_skips)
	_animate_fights = CheckButton.new()
	_animate_fights.text = "Animate fights (reveal the blows one by one)"
	_animate_fights.add_theme_font_size_override("font_size", 18)
	_animate_fights.toggled.connect(func(on: bool): Settings.set_value("animate_fights", on))
	box.add_child(_animate_fights)
	_ambient = CheckButton.new()
	_ambient.text = "Ambient effects (drifting petals, snow, mist)"
	_ambient.add_theme_font_size_override("font_size", 18)
	_ambient.toggled.connect(func(on: bool): Settings.set_value("ambient_effects", on))
	box.add_child(_ambient)
	_reduce_motion = CheckButton.new()
	_reduce_motion.text = "Reduce motion (no screen shakes or flashes)"
	_reduce_motion.add_theme_font_size_override("font_size", 18)
	_reduce_motion.toggled.connect(func(on: bool): Settings.set_value("reduce_motion", on))
	box.add_child(_reduce_motion)
	hints_row.add_child(UIStyle.label("   Letters", 18))
	_letters = OptionButton.new()
	_letters.add_theme_font_size_override("font_size", 18)
	_letters.add_item("Open a card", 0)
	_letters.add_item("Note in the log", 1)
	_letters.item_selected.connect(func(i: int): Settings.set_value("letters_quiet", i == 1))
	hints_row.add_child(_letters)
	_auto_cast = CheckButton.new()
	_auto_cast.text = "Auto fishing (skip the timing bar)"
	_auto_cast.add_theme_font_size_override("font_size", 18)
	_auto_cast.toggled.connect(func(on: bool): Settings.set_value("auto_cast", on))
	box.add_child(_auto_cast)
	_show_all_labels = CheckButton.new()
	_show_all_labels.text = "Show all place names (not only the near ones)"
	_show_all_labels.add_theme_font_size_override("font_size", 18)
	_show_all_labels.toggled.connect(func(on: bool): Settings.set_value("show_all_labels", on))
	box.add_child(_show_all_labels)
	_guide_marker = CheckButton.new()
	_guide_marker.text = "Guide marker over your next-step place"
	_guide_marker.add_theme_font_size_override("font_size", 18)
	_guide_marker.toggled.connect(func(on: bool): Settings.set_value("guide_marker", on))
	box.add_child(_guide_marker)
	_key_help = CheckButton.new()
	_key_help.text = "Key help on the HUD"
	_key_help.add_theme_font_size_override("font_size", 18)
	_key_help.toggled.connect(func(on: bool): Settings.set_value("key_help", on))
	box.add_child(_key_help)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	box.add_child(grid)
	for entry in SLIDERS:
		var key: String = entry[0]
		grid.add_child(UIStyle.label(entry[1], 16))
		var slider := HSlider.new()
		slider.custom_minimum_size = Vector2(220, 24)
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if key == "ui_scale":
			slider.min_value = Settings.UI_SCALE_RANGE.x
			slider.max_value = Settings.UI_SCALE_RANGE.y
			slider.step = 0.05
		else:
			slider.min_value = 0.0
			slider.max_value = 1.0
			slider.step = 0.05
		# Scale only applies on release so the panel doesn't resize mid-drag.
		if key == "ui_scale":
			slider.value_changed.connect(func(v: float): _value_labels[key].text = format_value(key, v))
			slider.drag_ended.connect(func(_changed: bool): Settings.set_value(key, slider.value))
		else:
			slider.value_changed.connect(_on_slider.bind(key))
		grid.add_child(slider)
		var value_label := UIStyle.label("", 16)
		value_label.custom_minimum_size = Vector2(56, 0)
		grid.add_child(value_label)
		_sliders[key] = slider
		_value_labels[key] = value_label

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	box.add_child(buttons)
	_controls_button = UIStyle.button("Controls...", _show_controls.bind(true))
	buttons.add_child(_controls_button)
	buttons.add_child(UIStyle.button("Reset to Defaults", _reset))
	buttons.add_child(UIStyle.button("Close", close))


func _build_controls(outer: VBoxContainer) -> void:
	_controls = VBoxContainer.new()
	_controls.add_theme_constant_override("separation", 10)
	_controls.visible = false
	outer.add_child(_controls)
	_control_status = UIStyle.label("Pick an action to rebind.", 15, Color(0.75, 0.75, 0.75))
	_controls.add_child(_control_status)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(560, 380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_controls.add_child(scroll)
	_control_grid = GridContainer.new()
	_control_grid.columns = 3
	_control_grid.add_theme_constant_override("h_separation", 12)
	_control_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_control_grid)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_controls.add_child(row)
	row.add_child(UIStyle.button("Reset Controls", _reset_controls))
	var back := UIStyle.button("Back", _show_controls.bind(false))
	back.name = "ControlsBack"
	row.add_child(back)


## Actions shown on the Controls page: every action with a key or button.
static func control_actions() -> Array:
	var out: Array = InputConfig.KEYS.keys()
	for action in InputConfig.JOY_BUTTONS:
		if not out.has(action):
			out.append(action)
	return out


func _rebuild_controls() -> void:
	for child in _control_grid.get_children():
		_control_grid.remove_child(child)
		child.queue_free()
	var names: Dictionary = GameState.data.help_action_names if GameState.data != null else {}
	for action in control_actions():
		_control_grid.add_child(UIStyle.label(String(names.get(action, String(action).capitalize())), 15))
		var key_list: Array = InputConfig.keys.get(action, [])
		var key_button := UIStyle.button(OS.get_keycode_string(key_list[0]) if not key_list.is_empty() else "-", _start_rebind.bind(action, "key"))
		key_button.name = "key_" + action
		key_button.custom_minimum_size = Vector2(150, 0)
		_control_grid.add_child(key_button)
		var joy_list: Array = InputConfig.joy_buttons.get(action, [])
		var joy_button := UIStyle.button(HelpScreen.JOY_BUTTON_NAMES.get(joy_list[0], "Button %d" % joy_list[0]) if not joy_list.is_empty() else "-", _start_rebind.bind(action, "joy"))
		joy_button.name = "joy_" + action
		joy_button.custom_minimum_size = Vector2(150, 0)
		_control_grid.add_child(joy_button)


func _show_controls(on: bool) -> void:
	_waiting = []
	_general.visible = not on
	_controls.visible = on
	if on:
		_rebuild_controls()
		_control_status.text = "Pick an action to rebind."
		_grab_later(_control_grid.get_child(1) as Button)
	else:
		_grab_later(_controls_button)


func _start_rebind(action: String, kind: String) -> void:
	_waiting = [action, kind]
	var names: Dictionary = GameState.data.help_action_names if GameState.data != null else {}
	_control_status.text = ("Press a key for %s (Esc cancels)." if kind == "key" else "Press a gamepad button for %s.") % names.get(action, action)


## Finishes a pending rebind with `event`. Returns true if it was used.
func rebind_with(event: InputEvent) -> bool:
	if _waiting.is_empty() or not event.is_pressed() or event.is_echo():
		return false
	var action := String(_waiting[0])
	if _waiting[1] == "key" and event is InputEventKey:
		var key := (event as InputEventKey).physical_keycode
		if key == KEY_NONE:
			key = (event as InputEventKey).keycode
		if key == KEY_ESCAPE:
			_control_status.text = "Rebind cancelled."
		else:
			InputConfig.rebind_key(action, key)
			_control_status.text = "%s is now on %s." % [action, OS.get_keycode_string(key)]
	elif _waiting[1] == "joy" and event is InputEventJoypadButton:
		InputConfig.rebind_joy(action, (event as InputEventJoypadButton).button_index)
		_control_status.text = "Bound."
	else:
		return false
	var focus_name := ("key_" if _waiting[1] == "key" else "joy_") + action
	_waiting = []
	_rebuild_controls()
	_grab_later(_control_grid.get_node_or_null(focus_name) as Button)
	return true


## Focuses `b` next frame if it is still on screen (gamepad focus).
func _grab_later(b: Control) -> void:
	_grab_now.call_deferred(b)


func _grab_now(b: Control) -> void:
	if is_instance_valid(b) and b.is_inside_tree() and b.is_visible_in_tree():
		b.grab_focus()


func _reset_controls() -> void:
	InputConfig.reset_controls()
	_rebuild_controls()
	_control_status.text = "Controls reset to the defaults."


func _input(event: InputEvent) -> void:
	if visible and not _waiting.is_empty() and rebind_with(event):
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause_menu")):
		get_viewport().set_input_as_handled()
		if _controls.visible:
			_show_controls(false)
		else:
			close()


func open() -> void:
	_sync()
	_general.visible = true
	_controls.visible = false
	_waiting = []
	visible = true
	_fullscreen.grab_focus.call_deferred()


func close() -> void:
	if not visible:
		return
	# A keyboard/gamepad change to UI scale never fires drag_ended.
	var scale_slider: HSlider = _sliders["ui_scale"]
	if not is_equal_approx(scale_slider.value, Settings.get_value("ui_scale")):
		Settings.set_value("ui_scale", scale_slider.value)
	visible = false
	closed.emit()


static func format_value(key: String, value: float) -> String:
	if key == "ui_scale":
		return "%d%%" % roundi(value * 100)
	return "%d%%" % roundi(value * 100) if value > 0.0 else "Off"


func _sync() -> void:
	_fullscreen.set_pressed_no_signal(Settings.get_value("window_mode") == "fullscreen")
	_hints.select(int(Settings.get_value("hud_hints")))
	_autosave.set_pressed_no_signal(Settings.get_value("autosave"))
	_yearly_recap.set_pressed_no_signal(Settings.get_value("yearly_recap"))
	_wake_events.set_pressed_no_signal(Settings.get_value("wake_for_events"))
	_fast_skips.set_pressed_no_signal(Settings.get_value("fast_time_skips"))
	_animate_fights.set_pressed_no_signal(Settings.get_value("animate_fights"))
	_ambient.set_pressed_no_signal(Settings.get_value("ambient_effects"))
	_reduce_motion.set_pressed_no_signal(Settings.get_value("reduce_motion"))
	_letters.select(1 if Settings.get_value("letters_quiet") == true else 0)
	_auto_cast.set_pressed_no_signal(Settings.get_value("auto_cast"))
	_show_all_labels.set_pressed_no_signal(Settings.get_value("show_all_labels"))
	_guide_marker.set_pressed_no_signal(Settings.get_value("guide_marker"))
	_key_help.set_pressed_no_signal(Settings.get_value("key_help"))
	for key in _sliders:
		_sliders[key].set_value_no_signal(Settings.get_value(key))
		_value_labels[key].text = format_value(key, Settings.get_value(key))


func _on_slider(value: float, key: String) -> void:
	_value_labels[key].text = format_value(key, value)
	Settings.set_value(key, value)


func _reset() -> void:
	Settings.reset_to_defaults()
	_sync()
