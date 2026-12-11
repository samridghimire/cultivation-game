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
	for key in ["ui_button_normal", "ui_button_hover", "ui_button_pressed"]:
		var img := Sprites.texture(key).get_image()
		var c := img.get_pixel(img.get_width() / 2, img.get_height() / 2)
		for col: Color in [UIStyle.WOOD_HIGHLIGHT, UIStyle.WOOD_GOOD, UIStyle.WOOD_TEXT]:  # GFX-372: WOOD_DIM is checked on LIST_ROW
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
	assert_true(sb != null and sb.texture != null, "button under a CanvasLayer is wood")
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


## GFX-364: every tab row (journal, inventory, shop Buy/Sell and categories) uses style_tab's plank, and unselected tabs are
## never dimmed by a modulate.
func test_every_tab_row_uses_style_tab() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs: Node = root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Tabber", gs.data, seeded_rng()))
	var plain := UIStyle.wood_box("ui_tab")
	var lit := UIStyle.wood_box("ui_tab_selected")
	var j := JournalScreen.new()
	root.add_child(j)
	j.open()
	j.set_page("journal")
	for tab in j._tabs.get_children():
		var b := tab as Button
		assert_eq(b.modulate, Color.WHITE, "%s not dimmed" % b.name)
		var tex := (b.get_theme_stylebox("normal") as StyleBoxTexture).texture
		var want := lit.texture if b.name == "Tab_journal" else plain.texture
		assert_true(tex == want, "journal tab %s on the right plank" % b.name)
	j.queue_free()
	var shop := ShopScreen.new()
	root.add_child(shop)
	shop.open("Merchant Sun")
	assert_true((shop._buy_tab.get_theme_stylebox("normal") as StyleBoxTexture).texture == lit.texture, "Buy selected")
	assert_true((shop._sell_tab.get_theme_stylebox("normal") as StyleBoxTexture).texture == plain.texture, "Sell plain")
	for tb in shop._cat_row.get_children():
		assert_true((tb as Button).get_theme_stylebox("normal") is StyleBoxTexture, "%s is a tab plank" % tb.name)
	shop.queue_free()


func test_style_list_row_is_quiet_but_focusable() -> void:
	var b := Button.new()
	UIStyle.style_list_row(b)
	assert_true(b.focus_mode == Control.FOCUS_ALL, "row stays focusable")
	assert_true(b.get_theme_stylebox("hover") != b.get_theme_stylebox("normal"), "hover differs from normal")
	assert_true(b.get_theme_stylebox("normal") is StyleBoxFlat, "rows are flat, not planks")
	# GFX-367: price/highlight text on the quiet row fill and the dark panel
	var fill: Color = (b.get_theme_stylebox("normal") as StyleBoxFlat).bg_color
	for col: Color in [UIStyle.WOOD_TEXT, UIStyle.WOOD_HIGHLIGHT, UIStyle.WOOD_GOOD, UIStyle.WOOD_DIM, UIStyle.ROW_DANGER]:
		assert_true(_ratio(fill, col) >= 4.5, "%s readable on the row fill" % col.to_html())
	# GFX-372: one row fill (not the navy PANEL); dimmed rows visibly dimmer than normal text
	assert_true(fill == UIStyle.LIST_ROW, "row fill is LIST_ROW")
	assert_true(_ratio(UIStyle.WOOD_TEXT, UIStyle.WOOD_DIM) >= 1.25, "WOOD_DIM is visibly dimmer than WOOD_TEXT")
	b.free()
