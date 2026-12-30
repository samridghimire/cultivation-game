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
