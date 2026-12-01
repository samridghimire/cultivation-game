class_name Banner
extends Control
## Full-screen, non-blocking announcement: a brief colored flash and a large
## line of text that fades out. Used for breakthroughs.

const HOLD_SECONDS := 1.6
## WU-409: a notice waiting behind another one is shown for this long, so a pair finishes in under 3 s.
const QUEUED_HOLD_SECONDS := 1.0
## Widest the ribbon grows (the 960 px column minus its padding).
const MAX_TEXT_WIDTH := 920.0
## WU-546: the slim (arrival) banner sits between the status card (right edge ~332 px) and the Next-steps card (left ~925 px).
const SLIM_LEFT := 0.3  # WU-684: the status card grows to ~372 px with a long date
const SLIM_RIGHT := 0.718
const SLIM_TEXT_WIDTH := 500.0
const FADE_SECONDS := 0.6
const MAX_QUEUE := 4
## GFX-233: the icon pulse for a friend who is off screen: 1.0 -> 1.3 -> 1.0 over this long.
const PULSE_SECONDS := 0.4
const PULSE_PEAK := 1.3

var _flash: ColorRect
var _ribbon: PanelContainer
var _title: Label
var _portrait: PortraitBox
var _subtitle: Label
var _tween: Tween
var _queue: Array = []
## While held (a combat report or similar window is open) announcements wait in the queue.
var held: bool = false
var _current: Array = []
var _played_msec: int = 0
var _holder: HBoxContainer
## WU-510: the slim banner (arrival card) is showing; the first movement input dismisses it.
var slim_showing: bool = false
## GFX-233: the title whose icon pulses once when it plays ("" = none).
var _pulse_title: String = ""


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_flash = ColorRect.new()
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)
	var holder := HBoxContainer.new()
	_holder = holder
	holder.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.anchor_left = 0.125  # WU-202: a 960 px column, so a long subtitle trims instead of wrapping into a window title
	holder.anchor_right = 0.875
	holder.anchor_top = 0.03  # WU-158: above the centred windows (menus, shop) so a notice never covers their title
	holder.anchor_bottom = 0.2
	add_child(holder)
	# WU-409: a dark ribbon behind the text, sized to it, so it never fights the place labels.
	_ribbon = PanelContainer.new()
	_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ribbon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var style := UIStyle.flat_panel_style()
	style.bg_color = Color(style.bg_color, 0.85)
	style.set_corner_radius_all(6)
	style.border_color = UIStyle.ACCENT
	style.set_border_width_all(2)
	_ribbon.add_theme_stylebox_override("panel", style)
	holder.add_child(_ribbon)
	var ribbon_row := HBoxContainer.new()
	ribbon_row.add_theme_constant_override("separation", 12)
	ribbon_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ribbon.add_child(ribbon_row)
	# WU-418: an optional speaker portrait at the left of the ribbon.
	_portrait = PortraitBox.new(2)
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon_row.add_child(_portrait)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ribbon_row.add_child(box)
	_title = UIStyle.label("", 44)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_constant_override("outline_size", 8)
	_title.add_theme_color_override("font_outline_color", Color.BLACK)
	box.add_child(_title)
	_subtitle = UIStyle.label("", 20)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_OFF  # WU-202: one line per "\n"; never grows downward over a window
	_subtitle.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_subtitle.clip_text = true
	_subtitle.add_theme_constant_override("outline_size", 6)
	_subtitle.add_theme_color_override("font_outline_color", Color.BLACK)
	box.add_child(_subtitle)


## WU-510: seconds the arrival banner stays up.
const SLIM_HOLD_SECONDS := 3.0


## WU-510: the first movement input dismisses a slim banner so the village is visible at once.
func _input(event: InputEvent) -> void:
	if not slim_showing or not visible:
		return
	if is_dismiss_event(event):
		finish_current()


## True for a pressed movement action (keyboard, d-pad or stick).
static func is_dismiss_event(event: InputEvent) -> bool:
	for a in ["move_up", "move_down", "move_left", "move_right"]:
		if InputMap.has_action(a) and event.is_action_pressed(a):
			return true
	return false


## Seconds a banner is held: a notice with others waiting behind it is shortened (WU-409).
static func hold_for(hold: float, queued: int) -> float:
	if queued <= 0:
		return hold
	return minf(hold, QUEUED_HOLD_SECONDS)


## Whether the ribbon is on screen (test hook).
func ribbon_size() -> Vector2:
	return _ribbon.size


## WU-546: the ribbon's on-screen rectangle (test hook).
func ribbon_rect() -> Rect2:
	return _ribbon.get_global_rect()


func portrait_shown() -> bool:
	return _portrait.visible


func title_text() -> String:
	return _title.text


func subtitle_text() -> String:
	return _subtitle.text


## `low` banners (the turn of the seasons) never wait in the queue: if something is showing they are dropped.
func announce(title: String, subtitle: String, color: Color, hold: float = HOLD_SECONDS, low: bool = false, portrait: Texture2D = null, slim: bool = false, sub_color: Color = Color(0, 0, 0, 0)) -> void:
	if low and (visible or held):
		return
	if held or (visible and _tween != null):
		_queue.append([title, subtitle, color, hold, portrait, slim, sub_color])
		while _queue.size() > MAX_QUEUE:
			_drop_oldest()
		_shorten_current()
		return
	_play(title, subtitle, color, hold, portrait, slim, sub_color)


## Hold or release the banner. Releasing plays the next queued banner if none is showing.
func set_held(value: bool) -> void:
	held = value
	if held and visible and not _current.is_empty():
		# GFX-014: a banner already on screen when a report opens steps back to the front of the queue.
		if _tween != null:
			_tween.kill()
			_tween = null
		_queue.push_front(_current)
		_current = []
		hide()
		return
	if not held and not visible and not _queue.is_empty():
		finish_current()


## WU-491: drops every notice titled `title`, showing or queued, without playing the next one early
## while held. Used for the arrival name card when a screen opens over it.
func dismiss_titled(title: String) -> void:
	for i in range(_queue.size() - 1, -1, -1):
		if str(_queue[i][0]) == title:
			_queue.remove_at(i)
	if visible and not _current.is_empty() and str(_current[0]) == title:
		finish_current()


## GFX-233: scale of the banner icon `t` seconds into its pulse: 1.0 at 0 and PULSE_SECONDS, PULSE_PEAK halfway. Pure.
static func icon_pulse_scale(t: float) -> float:
	if t <= 0.0 or t >= PULSE_SECONDS:
		return 1.0
	var half := PULSE_SECONDS * 0.5
	return 1.0 + (PULSE_PEAK - 1.0) * (1.0 - absf(t - half) / half)


## GFX-233: the banner titled `title` pulses its icon once when it plays (a friend off screen cannot show hearts).
func pulse_icon_for(title: String) -> void:
	_pulse_title = title
	if not _current.is_empty() and str(_current[0]) == title:
		_start_pulse()


func _start_pulse() -> void:
	_pulse_title = ""
	_portrait.pivot_offset = _portrait.size * 0.5
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void: _portrait.scale = Vector2.ONE * icon_pulse_scale(t), 0.0, PULSE_SECONDS, PULSE_SECONDS)
	tw.tween_callback(func() -> void: _portrait.scale = Vector2.ONE)


func queued_count() -> int:
	return _queue.size()


## Test hook and tween end: show the next queued banner, or hide (queued banners keep waiting while held).
func finish_current() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	_current = []
	slim_showing = false
	if _queue.is_empty() or held:
		hide()
		return
	var next: Array = _queue.pop_front()
	_play(next[0], next[1], next[2], hold_for(float(next[3]), _queue.size()), next[4] if next.size() > 4 else null, bool(next[5]) if next.size() > 5 else false, next[6] if next.size() > 6 else Color(0, 0, 0, 0))


## WU-409: a banner on screen with another waiting behind it fades after QUEUED_HOLD_SECONDS in total.
func _shorten_current() -> void:
	if held or _tween == null or _current.is_empty() or float(_current[3]) <= QUEUED_HOLD_SECONDS:
		return
	var elapsed := float(Time.get_ticks_msec() - _played_msec) / 1000.0
	_current[3] = QUEUED_HOLD_SECONDS
	_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(maxf(QUEUED_HOLD_SECONDS - elapsed, 0.0))
	_tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	_tween.tween_callback(finish_current)


func _drop_oldest() -> void:
	for i in _queue.size():
		if str(_queue[i][0]) == "Milestone":
			_queue.remove_at(i)
			return
	_queue.remove_at(0)


## WU-546: `text` with each over-long line broken at spaces so it fits `width` px at `font_size`.
static func wrap_lines(text: String, font: Font, font_size: int, width: float) -> String:
	var out: Array[String] = []
	for line in text.split("\n"):
		var cur := ""
		for word in line.split(" "):
			var trial := word if cur == "" else cur + " " + word
			if cur != "" and font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
				out.append(cur)
				cur = word
			else:
				cur = trial
		out.append(cur)
	return "\n".join(out)


func _play(title: String, subtitle: String, color: Color, hold: float, portrait: Texture2D = null, slim: bool = false, sub_color: Color = Color(0, 0, 0, 0)) -> void:
	_current = [title, subtitle, color, hold, portrait, slim, sub_color]
	slim_showing = slim
	_holder.anchor_top = 0.02 if slim else 0.03
	_holder.anchor_bottom = 0.2  # WU-546: a slim banner with teacher lines grows down (the ribbon shrinks to its text)
	_holder.anchor_left = SLIM_LEFT if slim else 0.125  # WU-546: slim stays clear of the status and Next-steps cards
	_holder.anchor_right = SLIM_RIGHT if slim else 0.875
	_title.add_theme_font_size_override("font_size", 28 if slim else 44)
	_title.add_theme_constant_override("outline_size", 5 if slim else 8)
	_subtitle.add_theme_font_size_override("font_size", 18 if slim else 20)
	if slim:  # WU-546: wrap by hand so the ribbon is sized at once (an autowrap label has no height until laid out)
		subtitle = wrap_lines(subtitle, _subtitle.get_theme_font("font"), 18, SLIM_TEXT_WIDTH - 12.0)
	_portrait.set_portrait(portrait)
	_played_msec = Time.get_ticks_msec()
	if _tween != null:
		_tween.kill()
	_title.text = title
	_title.add_theme_color_override("font_color", color)
	_subtitle.text = subtitle
	if sub_color.a > 0.0:  # WU-514: a coloured subtitle (the arrival banner's danger word)
		_subtitle.add_theme_color_override("font_color", sub_color)
	else:
		_subtitle.remove_theme_color_override("font_color")
	_subtitle.visible = subtitle != ""
	var widest := 0.0
	var font := _subtitle.get_theme_font("font")
	for line in subtitle.split("\n"):
		widest = maxf(widest, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 18 if slim else 20).x)
	_subtitle.custom_minimum_size.x = minf(widest + 12.0, SLIM_TEXT_WIDTH if slim else MAX_TEXT_WIDTH)
	_ribbon.reset_size()
	_flash.color = Color(color, 0.0 if slim else 0.35)
	modulate.a = 1.0
	visible = true
	_tween = create_tween()
	_tween.tween_property(_flash, "color:a", 0.0, 0.5)
	_tween.tween_interval(maxf(hold - 0.5, 0.0))
	var instant: bool = slim and Settings.get_value("reduce_motion") == true
	_tween.tween_property(self, "modulate:a", 0.0, 0.0 if instant else FADE_SECONDS)
	_tween.tween_callback(finish_current)
	if _pulse_title != "" and _pulse_title == title:
		_start_pulse()
