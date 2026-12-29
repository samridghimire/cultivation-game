extends TestCase
## WU-068: an open ChoiceMenu refits its scroll height when the viewport shrinks or grows.


class FakeSource extends Node:
	var display_name := "Long list"

	func menu_options() -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		for i in 40:
			out.append({"label": "Option %d" % i, "action": func() -> void: pass})
		return out


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func test_scroll_refits_when_viewport_resizes() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 800)
	_tree().root.add_child(vp)
	var menu := ChoiceMenu.new()
	vp.add_child(menu)
	var source := FakeSource.new()
	vp.add_child(source)
	menu.open_for(source)
	await _tree().process_frame
	await _tree().process_frame
	var before: float = menu._scroll.custom_minimum_size.y
	assert_eq(before, 800.0 - ChoiceMenu.MENU_MARGIN)
	vp.size = Vector2i(1280, 500)
	await _tree().process_frame
	await _tree().process_frame
	assert_eq(menu._scroll.custom_minimum_size.y, 500.0 - ChoiceMenu.MENU_MARGIN, "scroll shrank")
	vp.size = Vector2i(1280, 800)
	await _tree().process_frame
	await _tree().process_frame
	assert_eq(menu._scroll.custom_minimum_size.y, before, "growing back restores it")
	vp.free()


func test_title_is_followed_by_a_separator() -> void:
	var menu := ChoiceMenu.new()
	var box := menu._title.get_parent()
	assert_true(box.get_child(menu._title.get_index() + 1) is HSeparator, "rule under the title")
	menu.free()


class ShortSource extends Node:
	var display_name := "Herb Seller Lin"

	func menu_options() -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		for i in 3:
			out.append({"label": "Option %d" % i, "action": func() -> void: pass})
		return out


## WU-409: a short menu shrinks to its content (no blank band above the footer rule).
func test_short_menu_fits_content() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 800)
	_tree().root.add_child(vp)
	var menu := ChoiceMenu.new()
	vp.add_child(menu)
	var source := ShortSource.new()
	vp.add_child(source)
	menu.open_for(source)
	for i in 4:
		await _tree().process_frame
	var buttons_h: float = menu._buttons.get_combined_minimum_size().y
	var title_h: float = menu._title.get_combined_minimum_size().y
	print("panel=%s buttons=%s title=%s" % [menu.size.y, buttons_h, title_h])
	assert_true(menu.size.y < buttons_h + title_h + 120.0, "panel %s too tall for %s buttons + title" % [menu.size.y, buttons_h])
	vp.free()


## WU-485: opening a short menu after a long one shrinks the panel back to its content.
func test_panel_shrinks_after_long_menu() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 800)
	_tree().root.add_child(vp)
	var menu := ChoiceMenu.new()
	vp.add_child(menu)
	var long_src := FakeSource.new()
	vp.add_child(long_src)
	menu.open_for(long_src)
	for i in 3:
		await _tree().process_frame
	var tall: float = menu.size.y
	var short_src := ShortSource.new()
	vp.add_child(short_src)
	menu.open_for(short_src)
	for i in 4:
		await _tree().process_frame
	assert_true(menu.size.y < tall, "panel shrank")
	assert_eq(menu.size.y, menu.get_combined_minimum_size().y, "panel height == content height")
	vp.free()


class StripSource extends Node:
	var display_name := "Somewhere"
	var look := "cave"

	func menu_scene_look() -> String:
		return look

	func menu_options() -> Array[Dictionary]:
		return [{"label": "Explore", "action": func() -> void: pass}]


## WU-582: a source naming a look gets the 96 px place strip; one without does not.
func test_place_strip_shows_for_explore_looks() -> void:
	var menu := ChoiceMenu.new()
	_tree().root.add_child(menu)
	var src := StripSource.new()
	_tree().root.add_child(src)
	menu.open_for(src)
	assert_true(menu.strip_visible(), "cave look shows the strip")
	assert_eq(menu.strip_height(), 96.0)
	src.look = ""
	menu.open_for(src)
	assert_false(menu.strip_visible(), "no look, no strip")
	menu.open_for(FakeSource.new())
	assert_false(menu.strip_visible(), "a plain source has no strip")
	for look in PlaceLooks.EXPLORE_LOOKS:
		assert_true(EncounterScene.backdrop_for_look(look) != "", "%s maps to a backdrop" % look)
	menu.free()
	src.free()


class LongStripSource extends FakeSource:
	func menu_scene_look() -> String:
		return "cave"


## REVIEW (WU-582): a long explore-site menu keeps the place strip's height free, so the panel still fits the screen.
func test_long_menu_with_strip_leaves_room_for_it() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 800)
	_tree().root.add_child(vp)
	var menu := ChoiceMenu.new()
	vp.add_child(menu)
	var src := LongStripSource.new()
	vp.add_child(src)
	menu.open_for(src)
	for i in 3:
		await _tree().process_frame
	assert_true(menu.strip_visible())
	assert_eq(menu._scroll.custom_minimum_size.y, 800.0 - ChoiceMenu.MENU_MARGIN - ChoiceMenu.STRIP_HEIGHT - 6.0)
	vp.free()


func test_greyed_row_shows_reason_inline() -> void:  # WU-844
	assert_true(ChoiceMenu.row_label({"label": "Enter the contest", "disabled": true, "reason": "Needs Qi Refining 3"}).contains("(Needs Qi Refining 3)"))
	assert_eq(ChoiceMenu.row_label({"label": "Rest (3 days)", "disabled": true, "reason": "Too tired"}), "Rest (3 days)")
	assert_eq(ChoiceMenu.row_label({"label": "Go", "reason": "x"}), "Go")
