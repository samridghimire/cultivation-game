extends TestCase
## UI-LEAK-001: building a HUD screen must not leave orphan nodes behind.


func test_panel_style_is_a_fresh_stylebox() -> void:
	var a := UIStyle.panel_style()
	assert_true(a != UIStyle.panel_style(), "each call returns its own StyleBox")
	if a is FramedPanel:
		assert_eq(a.bg_color, UIStyle.PANEL)
	assert_true(a is StyleBoxTexture or a is FramedPanel, "GFX-099: panels are framed")


func test_screens_leave_no_orphan_nodes() -> void:
	for screen_class in [ChoiceMenu, CharacterSheet, InventoryScreen, TechniquesScreen, CraftingScreen, CombatReport, PauseMenu, SettingsScreen, LoadScreen]:
		var before := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
		var screen: Control = screen_class.new()
		screen.free()
		var after := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
		assert_eq(after, before, "%s leaked %d nodes" % [screen_class.get_global_name(), after - before])


func test_shared_theme_styles_form_controls() -> void:
	var t := UIStyle.theme()
	assert_true(t == UIStyle.theme(), "cached")
	for pair in [["LineEdit", "normal"], ["LineEdit", "focus"], ["OptionButton", "normal"], ["OptionButton", "focus"], ["PopupMenu", "panel"], ["CheckBox", "focus"], ["CheckButton", "focus"], ["HSlider", "slider"], ["HSlider", "grabber_area"], ["SpinBox", "normal"], ["VScrollBar", "grabber"], ["HScrollBar", "scroll"]]:
		assert_true(t.has_stylebox(pair[1], pair[0]), "%s/%s styled" % pair)


func test_key_cap_rects_cover_each_key() -> void:
	var font := ThemeDB.fallback_font
	var rects := UIStyle.key_cap_rects(font, 12, "[E] Talk   [C] Sheet", 400.0, 4.0, 26.0)
	assert_eq(rects.size(), 2)
	assert_true(rects[0].end.x < rects[1].position.x, "caps do not overlap")
	assert_true(rects[1].end.x <= 400.0, "caps stay inside the bar")


## GFX-005: the panel is the pack's 9-slice frame when `ui_panel` is mapped, the drawn frame otherwise.
func test_panel_uses_pack_frame_and_falls_back() -> void:
	var a := UIStyle.panel_style()
	assert_true(a is StyleBoxTexture, "ui_panel is mapped")
	assert_eq((a as StyleBoxTexture).get_texture_margin(SIDE_LEFT), 4.0, "frame border width")
	assert_true(UIStyle.fallback_panel_style() is FramedPanel, "fallback is the drawn frame")
	Sprites.override("ui_panel", null)
	assert_true(UIStyle.panel_style() is FramedPanel, "missing key falls back")
	Sprites.clear_overrides()


func test_row_text_colours_are_legible_on_wood() -> void:
	var texts := {"WOOD_TEXT": UIStyle.WOOD_TEXT, "WOOD_HIGHLIGHT": UIStyle.WOOD_HIGHLIGHT, "WOOD_GOOD": UIStyle.WOOD_GOOD,
		"ROW_DANGER": UIStyle.ROW_DANGER, "ROW_DIM": UIStyle.ROW_DIM, "ROW_RISKY": UIStyle.ROW_RISKY, "WOOD_DIM": UIStyle.WOOD_DIM}
	for n in texts:
		for bg in [UIStyle.LIST_ROW, UIStyle.WOOD_PANEL]:
			var min_ratio := 3.0 if n == "WOOD_DIM" else 4.5
			assert_true(UIStyle.contrast(texts[n], bg) >= min_ratio, "%s on %s: %.2f" % [n, bg.to_html(false), UIStyle.contrast(texts[n], bg)])
	for d in ["Weak", "Even", "Risky", "Dangerous", "Deadly"]:
		assert_true(UIStyle.contrast(UIStyle.row_danger_color(d), UIStyle.LIST_ROW) >= 4.5, d)


## WU-788: a disabled button has its own darker stylebox and a dimmer font colour than a live one.
func test_disabled_button_looks_disabled() -> void:
	UIStyle.install_default_theme()
	var b := UIStyle.button("Found", Callable())
	b.disabled = true
	var normal: StyleBox = b.get_theme_stylebox("normal")
	var dis: StyleBox = b.get_theme_stylebox("disabled")
	assert_true(dis != null and dis != normal, "disabled stylebox differs from normal")
	assert_true(b.get_theme_color("font_disabled_color") != b.get_theme_color("font_color"), "font colour differs")
	assert_true(b.get_theme_color("font_disabled_color").a < 0.6, "disabled text is dimmed")
	if dis is StyleBoxTexture:
		assert_true((dis as StyleBoxTexture).modulate_color.v < 0.7, "disabled plank is darker")
		assert_eq(dis.get_minimum_size(), normal.get_minimum_size(), "layout does not move")
	b.free()


## GFX-542: card_style() is the pack's framed texture when the sprite loads, and the flat fallback otherwise.
func test_card_style_uses_the_pack_frame() -> void:
	var style := UIStyle.card_style()
	if Sprites.texture("ui_card_frame") != null:
		assert_true(style is StyleBoxTexture, "card_style is a StyleBoxTexture when ui_card_frame loads")
		var tb := style as StyleBoxTexture
		assert_eq(tb.get_texture_margin(SIDE_LEFT), float(Sprites.margin("ui_card_frame", 5) * UIStyle.CARD_SCALE))
		assert_true(tb.get_content_margin(SIDE_LEFT) >= 12.0, "content margin at least panel_style's")
	else:
		assert_true(style is FramedPanel or style is StyleBoxFlat, "falls back to the drawn panel")
	assert_true(UIStyle.card() is PanelContainer)


## GFX-548: keyboard caps are square with a thick bottom edge, gamepad caps are round.
func test_key_cap_style_follows_device() -> void:
	var k := UIStyle.key_cap_style(false, 20.0)
	var p := UIStyle.key_cap_style(true, 20.0)
	assert_eq(k.corner_radius_top_left, 3)
	assert_eq(k.border_width_bottom, 3, "raised keyboard cap")
	assert_eq(p.corner_radius_top_left, 10, "round pad cap")
	assert_true(k.bg_color != p.bg_color)
