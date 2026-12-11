extends TestCase
## GFX-359: the wood button/tab/scrollbar skins resolve and the theme uses them, with a visible focus ring.


func test_keys_resolve() -> void:
	for key in UIStyle.WOOD_KEYS:
		assert_true(Sprites.texture(key) != null, "%s resolves" % key)


func test_theme_button_is_textured_with_focus_ring() -> void:
	var t := UIStyle.theme()
	assert_true(t.get_stylebox("normal", "Button") is StyleBoxTexture, "normal is the wood texture")
	assert_true(t.get_stylebox("hover", "Button") is StyleBoxTexture)
	var focus := t.get_stylebox("focus", "Button") as StyleBoxFlat
	assert_true(focus != null and not focus.draw_center and focus.border_color == UIStyle.ACCENT, "focus is an accent outline with no fill")
	assert_true(t.get_stylebox("grabber", "VScrollBar") is StyleBoxTexture, "scroll grabber is textured")


func test_text_contrast_on_wood() -> void:
	# Darkest-to-lightest button texture centre vs the dark text: contrast ratio stays readable.
	var img := Sprites.texture("ui_button_normal").get_image()
	var c := img.get_pixel(img.get_width() / 2, img.get_height() / 2)
	assert_true(_ratio(c, UIStyle.WOOD_TEXT) >= 4.5, "dark text readable on the normal button")


func test_highlight_colours_readable_on_wood() -> void:
	for key in ["ui_button_normal", "ui_button_hover"]:
		var img := Sprites.texture(key).get_image()
		var c := img.get_pixel(img.get_width() / 2, img.get_height() / 2)
		for col: Color in [UIStyle.WOOD_HIGHLIGHT, UIStyle.WOOD_GOOD, UIStyle.WOOD_DIM, UIStyle.WOOD_TEXT]:
			assert_true(_ratio(c, col) >= 4.5, "%s: %s readable (%.2f)" % [key, col.to_html(), _ratio(c, col)])


func test_style_tab_swaps_box() -> void:
	var b := Button.new()
	UIStyle.style_tab(b, true)
	var sel := b.get_theme_stylebox("normal")
	UIStyle.style_tab(b, false)
	assert_true(sel is StyleBoxTexture and b.get_theme_stylebox("normal") != sel, "selected and unselected tabs differ")
	b.free()


func _lum(c: Color) -> float:
	var f := func(v: float) -> float: return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * f.call(c.r) + 0.7152 * f.call(c.g) + 0.0722 * f.call(c.b)


func _ratio(a: Color, b: Color) -> float:
	var la := _lum(a)
	var lb := _lum(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


func test_default_theme_reaches_canvas_layer_controls() -> void:
	# GFX-359b: the HUD is a CanvasLayer, which does not inherit the root theme; the default theme must carry the wood.
	UIStyle.install_default_theme()
	var layer := CanvasLayer.new()
	var c := Control.new()
	var b := Button.new()
	layer.add_child(c)
	c.add_child(b)
	var sb := b.get_theme_stylebox("normal") as StyleBoxTexture
	assert_true(sb != null and String(sb.texture.resource_path).ends_with("button_normal.png"), "button under a CanvasLayer is wood")
	layer.free()


func test_inventory_tabs_use_tab_skin() -> void:
	var s := InventoryScreen.new()
	s._category = "All"
	s._sync_tabs()
	var all := s._tabs.get_node("All") as Button
	var pills := s._tabs.get_node("Pills") as Button
	assert_true(all.get_theme_stylebox("normal") != pills.get_theme_stylebox("normal"), "selected tab differs from the others")
	s.free()


func test_nine_slice_centres_are_plain() -> void:
	# REVIEW: a 9-slice stretches its centre, so a skin whose centre holds an inner frame (the pack's 16x12 tab_unselected)
	# draws wide dark bands under the text. Every button/tab skin's centre must be one colour.
	for key in ["ui_button_normal", "ui_button_hover", "ui_button_pressed", "ui_button_disabled", "ui_tab", "ui_tab_selected"]:
		var img := Sprites.texture(key).get_image()
		img.decompress()
		var m := Sprites.margin(key, 3)
		var first := img.get_pixel(m, m)
		var plain := true
		for y in range(m, img.get_height() - m):
			for x in range(m, img.get_width() - m):
				if not img.get_pixel(x, y).is_equal_approx(first):
					plain = false
		assert_true(plain, "%s: 9-slice centre is one colour" % key)
