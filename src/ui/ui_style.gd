class_name UIStyle
extends RefCounted
## Shared colors and small widget helpers so UI built in code looks consistent.

const BG := Color("1b1d2b")
const PANEL := Color(0.08, 0.09, 0.13, 1.0)  # GFX-017: opaque, so world labels never show through a window
const ACCENT := Color("e8c76a")
## A dimmer gold for hints that are not yet confirmed.
const HINT := Color("b5a46a")
const CATEGORY_COLORS := {
	"info": Color("dddddd"),
	"progress": Color("e8c76a"),
	"warning": Color("e8a04a"),
	"danger": Color("e85a4a"),
	"karma": Color("b58ae8"),
	"people": Color("e8a0b4"),
	"almanac": Color("9ad0c8"),
	"artifact": Color("c9b8f0"),
	"craft": Color("4fb8a0"),  # GFX-573: the craft job bubble's rim
}
## Colors for Combat.danger_label ratings.
const DANGER_COLORS := {
	"Weak": Color("8fd18a"),
	"Even": Color("dddddd"),
	"Risky": Color("e8b04a"),
	"Dangerous": Color("e8a04a"),
	"Deadly": Color("e85a4a"),
}


## WU-514: colours for the arrival banner's danger word (WorldMapScreen.DANGER_NAMES, plus "Calm"/"Risky").
const ARRIVAL_DANGER_COLORS := {
	"Safe": Color("8fd18a"), "Calm": Color("b8bcc8"), "Low": Color("b8bcc8"),
	"Moderate": Color("e8b04a"), "Risky": Color("e8b04a"), "High": Color("e8a04a"), "Deadly": Color("e85a4a"),
}


## The colour for an arrival danger word (white for anything else).
static func arrival_danger_color(word: String) -> Color:
	return ARRIVAL_DANGER_COLORS.get(word, Color.WHITE)


## The shared panel look, for Controls that are themselves the panel (screens
## extending PanelContainer): add_theme_stylebox_override("panel", UIStyle.panel_style()).
## "Dangerous, to the death" / "Even": Combat.danger_label of `enemy`, plus
## ", to the death" when losing the fight is lethal.
static func fight_label(c: CharacterData, data: GameData, enemy: Dictionary, with_odds: bool = true) -> String:
	var label := Appraisal.danger_text(c, data, enemy) if with_odds else Combat.danger_label(c, data, enemy)
	if bool(enemy.get("lethal", false)):
		label += ", to the death"
	return label


## "Even, 80 in 100, to the death": the label and win chance of fighting `enemy`.
static func odds_text(c: CharacterData, data: GameData, enemy: Dictionary, lethal: bool) -> String:
	return odds_wording(Combat.win_chance(c, data, enemy), lethal, Combat.odds_cost_clause(c, data, enemy))


## odds_text for a known win `chance` (0..1). SIM-381: `cost` (Combat.odds_cost_clause, '' for none) is appended.
static func odds_wording(chance: float, lethal: bool, cost: String = "") -> String:
	return "%s, %d in 100%s%s" % [Combat.odds_label_for(chance, cost), roundi(chance * 100.0), ", " + cost if cost != "" else "", ", to the death" if lethal else ""]


## The color for a Combat.danger_label rating (white for anything else).
static func danger_color(danger: String) -> Color:
	return DANGER_COLORS.get(danger, Color.WHITE)


## Recolors a button's text in every state (normal, hover, focus, pressed).
static func row_danger_color(danger: String) -> Color:
	match danger:
		"Deadly":
			return ROW_DANGER
		"Risky", "Dangerous":
			return ROW_RISKY
		"Weak":
			return WOOD_GOOD
		"Even":
			return WOOD_TEXT
	return danger_color(danger)


## GFX-378: WCAG contrast ratio (1..21) of two colours.
static func contrast(a: Color, b: Color) -> float:
	var la := _luminance(a)
	var lb := _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


static func _luminance(c: Color) -> float:
	var ch: Array[float] = []
	for v in [c.r, c.g, c.b]:
		ch.append(v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4))
	return 0.2126 * ch[0] + 0.7152 * ch[1] + 0.0722 * ch[2]


## Recolors a button's text in every state (normal, hover, focus, pressed).
static func tint_button_text(b: Button, color: Color) -> void:
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, color)


## WU-770: a small drawn tick (ok) or cross (short), 18x18, never a missing glyph.
static func check_mark(ok: bool) -> Control:
	var c := CheckMark.new()
	c.ok = ok
	c.custom_minimum_size = Vector2(18, 18)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return c


## The Control behind UIStyle.check_mark.
class CheckMark extends Control:
	var ok: bool = true

	func _draw() -> void:
		var col: Color = Color("8fd18a") if ok else Color("e8a04a")
		if ok:
			draw_polyline(PackedVector2Array([Vector2(3, 10), Vector2(7, 14), Vector2(15, 4)]), col, 2.5)
		else:
			draw_line(Vector2(4, 4), Vector2(14, 14), col, 2.5)
			draw_line(Vector2(14, 4), Vector2(4, 14), col, 2.5)


static var _theme: Theme


## WU-432: one Theme for the controls screens do not style themselves (LineEdit, OptionButton + its popup,
## CheckBox/CheckButton, HSlider, SpinBox, scrollbars), in the panel/accent colours with a gold focus ring.
## Cached; Settings sets it on the root window so every screen inherits it.
static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	var field := _box(PANEL.lightened(0.06), ACCENT.darkened(0.5), 1, 4, 8)
	var field_hover := _box(PANEL.lightened(0.1), ACCENT.darkened(0.2), 1, 4, 8)
	var focus := _box(PANEL.lightened(0.1), ACCENT, 2, 4, 8)
	focus.draw_center = false
	for type in ["LineEdit", "SpinBox"]:
		t.set_stylebox("normal", type, field)
		t.set_stylebox("focus", type, focus)
	t.set_stylebox("read_only", "LineEdit", _box(PANEL, ACCENT.darkened(0.6), 1, 4, 8))
	t.set_color("font_color", "LineEdit", Color.WHITE)
	t.set_color("caret_color", "LineEdit", ACCENT)
	t.set_color("selection_color", "LineEdit", ACCENT.darkened(0.55))
	t.set_color("font_placeholder_color", "LineEdit", HINT.darkened(0.2))
	for state in ["normal", "pressed", "disabled"]:
		t.set_stylebox(state, "OptionButton", field)
	t.set_stylebox("hover", "OptionButton", field_hover)
	t.set_stylebox("focus", "OptionButton", focus)
	t.set_color("font_color", "OptionButton", Color.WHITE)
	t.set_color("font_hover_color", "OptionButton", ACCENT)
	t.set_color("font_focus_color", "OptionButton", ACCENT)
	var popup := _box(PANEL, ACCENT.darkened(0.3), 1, 4, 6)
	t.set_stylebox("panel", "PopupMenu", popup)
	t.set_stylebox("hover", "PopupMenu", _box(ACCENT.darkened(0.7), ACCENT.darkened(0.7), 0, 3, 4))
	t.set_color("font_color", "PopupMenu", Color.WHITE)
	t.set_color("font_hover_color", "PopupMenu", ACCENT)
	for type in ["CheckBox", "CheckButton"]:
		t.set_stylebox("focus", type, focus)
		t.set_color("font_hover_color", type, ACCENT)
		t.set_color("font_focus_color", type, ACCENT)
	var track := _box(PANEL.darkened(0.4), ACCENT.darkened(0.5), 1, 3, 0)
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", _box(ACCENT.darkened(0.2), ACCENT.darkened(0.2), 0, 3, 0))
	t.set_stylebox("grabber_area_highlight", "HSlider", _box(ACCENT, ACCENT, 0, 3, 0))
	t.set_stylebox("focus", "HSlider", focus)
	for type in ["HScrollBar", "VScrollBar"]:
		t.set_stylebox("scroll", type, _box(PANEL.darkened(0.4), PANEL.darkened(0.4), 0, 3, 0))
		t.set_stylebox("grabber", type, _box(ACCENT.darkened(0.45), ACCENT.darkened(0.45), 0, 3, 0))
		t.set_stylebox("grabber_highlight", type, _box(ACCENT.darkened(0.2), ACCENT.darkened(0.2), 0, 3, 0))
		t.set_stylebox("grabber_pressed", type, _box(ACCENT, ACCENT, 0, 3, 0))
	_add_wood_buttons(t)
	_theme = t
	return t


## GFX-359b: merges the theme into the project default theme. A CanvasLayer (the HUD) breaks theme inheritance from
## the root Window, so every HUD screen rendered the engine's flat default; the default theme reaches them all.
static func install_default_theme() -> void:
	var d := ThemeDB.get_default_theme()
	if d != null:
		d.merge_with(theme())


## GFX-359: the sprite keys of the pack's wood button/tab/scrollbar skins (each resolves to a 9-slice texture).
const WOOD_KEYS: Array[String] = ["ui_button_normal", "ui_button_hover", "ui_button_pressed", "ui_button_disabled",
		"ui_tab", "ui_tab_selected", "ui_scroll_grabber"]
## GFX-367: light cream text for the muted walnut planks (recoloured in sprites.json).
const WOOD_TEXT := Color("f3e7cf")
## GFX-359c: light gold highlight text for Buttons on the wood planks (hinted / upgrade / current rows); ACCENT stays for dark panels.
const WOOD_HIGHLIGHT := Color("ffe08a")
## GFX-359c: light green for "ready / good" rows on wood.
const WOOD_GOOD := Color("b8f0a0")
## GFX-359c: muted tan for finished or dimmed rows on wood.
const WOOD_DIM := Color("cdb89a")
## GFX-372: light red for "Deadly"/blocked text on list rows (the DANGER_COLORS red is dark on the brown panel).
const ROW_DANGER := Color("ffa898")
## GFX-378: row text colours that reach 4.5:1 on LIST_ROW and on the panel's centre (WOOD_PANEL).
const ROW_DIM := Color("ddcab0")
const ROW_RISKY := Color("f0c070")
## The recoloured ui_panel's olive-brown centre, the lightest background row text sits on.
const WOOD_PANEL := Color("5a4a32")
## GFX-372: the one quiet fill of every list row: the recoloured ui_panel's olive-brown centre (about 5a4a32) darkened a
## step, so rows sit inside the wood panel instead of looking like navy cards; the hover plank stays the bright selected row.
const LIST_ROW := Color("4a3c28")


## A 9-sliced StyleBoxTexture of sprite `key`, or null when the key does not resolve.
static func wood_box(key: String, margin_x: float = 10.0, margin_y: float = 4.0, scale: int = 1) -> StyleBoxTexture:
	var tex := Sprites.texture(key)
	if tex == null:
		return null
	var tb := StyleBoxTexture.new()
	tb.texture = tex
	tb.set_texture_margin_all(float(Sprites.margin(key, 3) * scale))  # GFX-384: a frame around a scaled picture scales its slices
	tb.content_margin_left = margin_x
	tb.content_margin_right = margin_x
	tb.content_margin_top = margin_y
	tb.content_margin_bottom = margin_y
	return tb


## GFX-359: gives a tab button the wood tab skin (the selected one the lighter plank); no-op when the keys do not resolve.
static func style_tab(b: Button, selected: bool) -> void:
	# GFX-364: one rule for every tab: unselected = plain plank, selected = lighter plank, disabled = disabled plank.
	# Focus keeps the theme's accent outline (the "focus" stylebox is not overridden here).
	var box := wood_box("ui_tab_selected" if selected else "ui_tab")
	if box == null:
		return
	b.modulate = Color.WHITE
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, box)
	for c in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, WOOD_TEXT)
	var dis := wood_box("ui_button_disabled")
	if dis != null:
		b.add_theme_stylebox_override("disabled", dis)


## GFX-367: a quiet list row (shop, techniques, inventory): flat fill a step lighter than the panel with a darker bottom
## line; hover, focus-selected and pressed (the selected toggle) show the hover plank, so the chosen row is the bright one.
## WU-771: a list row never cuts its name. When `text` is wider than `avail` at the row's font, the row wraps to more lines
## (taller row) instead of trimming with '...'. Returns the line count.
static func fit_row_name(b: Button, text: String, avail: float, font_size: int, min_h: float = 40.0) -> int:
	var font: Font = b.get_theme_font("font")
	var lines := 0
	for part in text.split("\n"):  # WU-772: each source line wraps on its own
		var w := font.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		lines += maxi(1, ceili(w / maxf(avail, 40.0)))
	lines = maxi(1, lines)
	b.clip_text = false
	b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	if lines > 1:
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.y = maxf(min_h, lines * (font_size + 6.0) + 12.0)
	return lines


static func style_list_row(b: Button) -> void:
	var flat := StyleBoxFlat.new()
	flat.bg_color = LIST_ROW
	flat.border_color = LIST_ROW.darkened(0.45)
	flat.border_width_bottom = 1
	flat.set_corner_radius_all(2)
	flat.content_margin_left = 8.0
	flat.content_margin_right = 8.0
	flat.content_margin_top = 4.0
	flat.content_margin_bottom = 4.0
	b.add_theme_stylebox_override("normal", flat)
	var hover: StyleBox = wood_box("ui_button_hover", 8.0, 4.0)
	if hover == null:
		hover = flat
	for state in ["hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, hover)
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		if not b.has_theme_color_override(c):  # keep a caller's highlight colour
			b.add_theme_color_override(c, WOOD_TEXT)
	b.focus_mode = Control.FOCUS_ALL


## GFX-359: Button (and so the tab buttons) in the wood skin when the keys resolve; the default flat boxes otherwise.
## Focus stays a bright ACCENT outline drawn over the texture.
static func _add_wood_buttons(t: Theme) -> void:
	var normal := wood_box("ui_button_normal")
	if normal != null:
		var ring := _box(Color(0, 0, 0, 0), ACCENT, 3, 3, 10)
		ring.draw_center = false
		t.set_stylebox("normal", "Button", normal)
		t.set_stylebox("focus", "Button", ring)
		var hover := wood_box("ui_button_hover")
		var pressed := wood_box("ui_button_pressed")
		var disabled := wood_box("ui_button_disabled")
		t.set_stylebox("hover", "Button", hover if hover != null else normal)
		t.set_stylebox("pressed", "Button", pressed if pressed != null else normal)
		t.set_stylebox("hover_pressed", "Button", pressed if pressed != null else normal)
		# WU-788: a button you cannot press looks it: the plank darkened, no hover/pressed change, same size and border.
		var dis_box: StyleBoxTexture = disabled if disabled != null else normal.duplicate()
		dis_box.modulate_color = Color(0.55, 0.55, 0.55, 1.0)
		t.set_stylebox("disabled", "Button", dis_box)
		for c in ["font_color", "font_hover_color", "font_focus_color", "font_hover_pressed_color"]:
			t.set_color(c, "Button", WOOD_TEXT)
		t.set_color("font_pressed_color", "Button", Color.WHITE)
		t.set_color("font_hover_pressed_color", "Button", Color.WHITE)
		t.set_color("font_disabled_color", "Button", Color(WOOD_TEXT.r, WOOD_TEXT.g, WOOD_TEXT.b, 0.45))
	var grab := wood_box("ui_scroll_grabber", 0.0, 0.0)
	if grab != null:
		for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
			t.set_stylebox(state, "VScrollBar", grab)


static func _box(bg: Color, border: Color, width: int, radius: int, margin: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(margin)
	return s


## GFX-099: the framed look (FramedPanel) every HUD panel and modal uses.
## GFX-005: when the sprite map has `ui_panel` the frame is that 9-sliced pack texture; else the drawn FramedPanel.
static func panel_style() -> StyleBox:
	var tex := Sprites.texture("ui_panel")
	if tex != null:
		var tb := StyleBoxTexture.new()
		tb.texture = tex
		var m := float(Sprites.margin("ui_panel", 4))
		tb.set_texture_margin_all(m)
		tb.set_content_margin_all(12)
		tb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		tb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		return tb
	return fallback_panel_style()


## GFX-542: the pack's framed panel (nine_path_panel_2) for cards and modals: its border at an integer 2x scale with the
## centre repainted the quiet olive-brown of ui_panel, so text sits on the same brown as before. Falls back to panel_style().
const CARD_SCALE: int = 2
static var _card_texture: Texture2D = null

static func card_style() -> StyleBox:
	var tex := Sprites.texture("ui_card_frame")
	if tex == null:
		return panel_style()
	if _card_texture == null:
		var img := tex.get_image()
		if img == null:
			return panel_style()
		img.convert(Image.FORMAT_RGBA8)
		var m: int = Sprites.margin("ui_card_frame", 5)
		var fill: Color = img.get_pixel(m - 1, img.get_height() / 2)  # the frame's own dark inner line
		for y in range(m, img.get_height() - m):
			for x in range(m, img.get_width() - m):
				img.set_pixel(x, y, fill)
		img.resize(img.get_width() * CARD_SCALE, img.get_height() * CARD_SCALE, Image.INTERPOLATE_NEAREST)
		_card_texture = ImageTexture.create_from_image(img)
	var tb := StyleBoxTexture.new()
	tb.texture = _card_texture
	tb.set_texture_margin_all(float(Sprites.margin("ui_card_frame", 5) * CARD_SCALE))
	tb.set_content_margin_all(float(Sprites.margin("ui_card_frame", 5) * CARD_SCALE + 4))  # GFX-555: text clears the 10 px border by 4 px
	tb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	tb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return tb


## A PanelContainer in the card frame.
static func card(min_size: Vector2 = Vector2.ZERO) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", card_style())
	p.custom_minimum_size = min_size
	return p


## The drawn (asset-free) framed panel.
static func fallback_panel_style() -> FramedPanel:
	var style := FramedPanel.new()
	style.bg_color = PANEL
	style.border_color = ACCENT
	style.set_content_margin_all(12)
	return style


## The plain flat box, for callers that tweak borders, radii or fill (banner, calendar, key bar).
static func flat_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.set_corner_radius_all(6)
	style.set_content_margin_all(12)
	style.border_color = ACCENT.darkened(0.5)
	style.set_border_width_all(1)
	return style


static func panel(min_size: Vector2 = Vector2.ZERO) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_style())
	p.custom_minimum_size = min_size
	return p


## GFX-031: a progress bar with a visible trough (darkened panel colour, 1 px border) and a rounded fill.
static func bar(size: Vector2, fill: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.custom_minimum_size = size
	b.show_percentage = false
	var trough := StyleBoxFlat.new()
	trough.bg_color = PANEL.darkened(0.4)
	trough.border_color = ACCENT.darkened(0.5)
	trough.set_border_width_all(1)
	trough.set_corner_radius_all(2)
	b.add_theme_stylebox_override("background", trough)
	set_bar_fill(b, fill)
	return b


## WU-485: x of the 1 px gold end cap at the right edge of a bar's fill; -1 when the bar is empty.
static func end_cap_x(width: float, value: float, max_value: float) -> float:
	if value <= 0.0 or max_value <= 0.0:
		return -1.0
	return clampf(roundf(width * minf(value / max_value, 1.0)) - 1.0, 0.0, maxf(width - 1.0, 0.0))


## WU-485: gives a UIStyle.bar a 1 px gold cap at the end of its fill.
static func add_end_cap(b: ProgressBar) -> void:
	b.draw.connect(func() -> void:
		var x := end_cap_x(b.size.x, b.value, b.max_value)
		if x >= 0.0:
			b.draw_rect(Rect2(x, 1, 1, maxf(b.size.y - 2.0, 1.0)), ACCENT))


## Swaps the fill colour of a UIStyle.bar.
static func set_bar_fill(b: ProgressBar, fill: Color) -> void:
	var f := StyleBoxFlat.new()
	f.bg_color = fill
	f.set_corner_radius_all(2)
	f.border_color = fill.lightened(0.35)  # GFX-099: 1 px inner highlight
	f.set_border_width_all(1)
	b.add_theme_stylebox_override("fill", f)


const MIN_LABEL_SIZE: int = 14


## WU-530: a headed block shared by the journal and the world map: an accent heading, then (when
## `lines` is not empty) one wrapped body label of the lines. Children: [heading, body].
static func block(title: String, lines: PackedStringArray, color: Color = Color(0.85, 0.85, 0.85)) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.add_child(label(title, 15, ACCENT))
	var body := label("\n".join(lines), 15, color)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(body)
	return box


static func label(text: String = "", font_size: int = 16, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	# WU-518: 11-13 px glyphs lose strokes at the 0.9 stretch (1280x720), so no label goes below the floor.
	l.add_theme_font_size_override("font_size", maxi(font_size, MIN_LABEL_SIZE))
	l.add_theme_color_override("font_color", color)
	return l


## GFX-554: a label whose text is InputConfig.hint(keyboard, pad) and follows a device switch while the screen is open.
static func hint_label(keyboard: String, pad: String, font_size: int = 14, color: Color = Color.WHITE) -> Label:
	var l := label(InputConfig.hint(keyboard, pad), font_size, color)
	var refresh := func() -> void: l.text = InputConfig.hint(keyboard, pad)
	# Connected only while in the tree, so a freed label never leaves a dead lambda behind.
	l.tree_entered.connect(func() -> void: InputConfig.controls_changed.connect(refresh))
	l.tree_exiting.connect(func() -> void:
		if InputConfig.controls_changed.is_connected(refresh):
			InputConfig.controls_changed.disconnect(refresh))
	return l


static func button(text: String, on_pressed: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 18)
	# An empty Callable means the caller connects its own handler (e.g. one bound to the button).
	b.pressed.connect(func() -> void: Audio.play("press"))  # first, so the action's own sound plays over it
	if on_pressed.is_valid():
		b.pressed.connect(on_pressed)
	return b


## A full-screen container that centers its child without blocking the mouse.
static func centered(child: Control) -> CenterContainer:
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(child)
	return c


## GFX-548: a raised keyboard cap (darker bottom edge) or, for a gamepad, a round button cap.
static func key_cap_style(pad: bool, height: float = 20.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.40, 0.30, 0.18, 0.95) if pad else Color(0.28, 0.29, 0.34, 0.95)
	sb.border_color = Color(0.82, 0.68, 0.40, 0.9) if pad else Color(0.52, 0.53, 0.60, 0.9)
	sb.set_border_width_all(1)
	if not pad:
		sb.border_width_bottom = 3
		sb.border_color = Color(0.52, 0.53, 0.60, 0.9)
	sb.set_corner_radius_all(int(height / 2.0) if pad else 3)
	return sb


## GFX-554: the names inside each "[X]" of `text`, in order.
static func key_cap_names(text: String) -> Array[String]:
	var out: Array[String] = []
	var from := 0
	while true:
		var a := text.find("[", from)
		var b := text.find("]", a)
		if a < 0 or b < 0:
			break
		out.append(text.substr(a + 1, b - a - 1))
		from = b + 1
	return out


## GFX-554: the pack's gamepad button sprite for a pad label ("A", "LB", ...), null when it has none (code cap stays).
static func pad_glyph(label_name: String) -> Texture2D:
	return Sprites.texture("pad_" + label_name.to_lower()) if label_name in ["A", "B", "X", "Y", "LB", "RB", "LT", "RT"] else null


## GFX-558: the largest integer scale (at least 1) at which a glyph of `glyph_h` px fits `box_h` minus 4 px.
static func glyph_scale(glyph_h: float, box_h: float) -> int:
	return maxi(1, int(floor((box_h - 4.0) / maxf(glyph_h, 1.0))))


## GFX-099: rects (in the label's local space, right-aligned with `margin_right`) of each "[X]" key in `text`,
## so the key bar can draw them as small key caps.
static func key_cap_rects(font: Font, font_size: int, text: String, width: float, margin_right: float, height: float) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	var total := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var x0 := width - margin_right - total
	var from := 0
	while true:
		var a := text.find("[", from)
		if a < 0:
			break
		var b := text.find("]", a)
		if b < 0:
			break
		var left := font.get_string_size(text.substr(0, a), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var w := font.get_string_size(text.substr(a, b - a + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		rects.append(Rect2(roundf(x0 + left) - 2, 3.0, roundf(w) + 4, height - 6))
		from = b + 1
	return rects
