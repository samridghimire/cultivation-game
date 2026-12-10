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
