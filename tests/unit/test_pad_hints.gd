extends TestCase
## GFX-551: hint lines and the key bar name only the device used last.


func _ic() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("InputConfig")


func test_hint_picks_device() -> void:
	var ic := _ic()
	var old: bool = ic.last_input_joypad
	ic.last_input_joypad = true
	assert_eq(ic.hint("kb", "pad"), "pad")
	ic.last_input_joypad = false
	assert_eq(ic.hint("kb", "pad"), "kb")
	ic.last_input_joypad = old


func test_key_bar_names_one_device() -> void:
	var ic := _ic()
	var old: bool = ic.last_input_joypad
	var hints: Array = preload("res://src/ui/hud.gd").KEY_HINTS
	ic.last_input_joypad = true
	var pad_text: String = ic.key_bar_text(hints)
	for action: String in ["interact", "toggle_character"]:
		var k: String = ic.binding_label(action, false)
		if k.length() == 1 and k != ic.binding_label(action, true):
			assert_false(("[%s]" % k) in pad_text, "pad bar shows keyboard key %s" % k)
	ic.last_input_joypad = false
	assert_false("[LB]" in ic.key_bar_text(hints), "keyboard bar shows a pad name")
	ic.last_input_joypad = old


func test_hint_label_follows_device_switch() -> void:
	var ic := _ic()
	var old: bool = ic.last_input_joypad
	ic.last_input_joypad = false
	var l := UIStyle.hint_label("kb text", "pad text")
	(Engine.get_main_loop() as SceneTree).root.add_child(l)
	assert_eq(l.text, "kb text")
	ic.last_input_joypad = true
	ic.controls_changed.emit()
	assert_eq(l.text, "pad text")
	ic.last_input_joypad = old
	l.queue_free()


func test_pad_glyphs_from_pack() -> void:
	assert_eq(UIStyle.key_cap_names("[A] go   [LB] page"), ["A", "LB"] as Array[String])
	assert_true(UIStyle.pad_glyph("A") != null, "A glyph")
	assert_true(UIStyle.pad_glyph("RT") != null, "RT glyph")
	assert_true(UIStyle.pad_glyph("Select") == null, "no glyph falls back to the code cap")


## GFX-558: a glyph is drawn at the largest integer scale that fits the bar minus 4 px, at least 1x.
func test_glyph_scale_fits_bar() -> void:
	assert_eq(UIStyle.glyph_scale(15.0, 28.0), 1)
	assert_eq(UIStyle.glyph_scale(15.0, 40.0), 2)
	assert_eq(UIStyle.glyph_scale(30.0, 20.0), 1, "never below 1x")
	var g := UIStyle.pad_glyph("A")
	var h: float = g.get_size().y * UIStyle.glyph_scale(g.get_size().y, 22.0)
	assert_true(h <= 22.0 or UIStyle.glyph_scale(g.get_size().y, 22.0) == 1, "fits the cap")


## GFX-558: the interact chip carries the pack glyph on a pad and none on the keyboard.
func test_interact_chip_uses_pad_glyph() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var ic := _ic()
	var old: bool = ic.last_input_joypad
	var gs: Node = tree.root.get_node("GameState")
	gs.start_session(new_character())
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	tree.root.add_child(hud)
	ic.last_input_joypad = true
	hud.call("_on_target_changed", "Old Well")
	var chip: Label = hud.get("_prompt")
	assert_true(chip.get_node_or_null("PadGlyph") is TextureRect, "pad chip has a glyph")
	assert_false(chip.text.contains("["), "no [A] text beside it")
	ic.last_input_joypad = false
	hud.call("_on_target_changed", "Old Well")
	assert_true(chip.get_node_or_null("PadGlyph") == null, "keyboard chip has none")
	assert_true(chip.text.contains("["), "keyboard keeps [E]")
	ic.last_input_joypad = old
	hud.queue_free()
	await tree.process_frame
