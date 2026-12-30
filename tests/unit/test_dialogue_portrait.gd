extends TestCase
## WU-408: the speaker's framed portrait in DialogueWindow and ChoiceMenu.


class PlaceSource extends Node:
	var display_name := "Stall"

	func menu_options() -> Array[Dictionary]:
		return [{"label": "Browse", "action": func() -> void: pass}]


class FaceSource extends PlaceSource:
	func portrait_texture() -> Texture2D:
		return PixelFigure.frame({"robe": Color.RED, "sash": Color.WHITE}, "down", 0)


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func test_interactable_default_has_no_portrait() -> void:
	var i := Interactable.new()
	assert_true(i.portrait_texture() == null)
	i.free()


func test_figure_frame_size() -> void:
	var tex: Texture2D = FaceSource.new().portrait_texture()
	assert_eq(Vector2i(tex.get_size()), PixelFigure.SIZE)


func test_choice_menu_portrait_column() -> void:
	var menu := ChoiceMenu.new()
	_tree().root.add_child(menu)
	var face := FaceSource.new()
	menu.open_for(face)
	assert_true(menu.portrait_visible(), "NPC shows the portrait")
	menu.close()
	var place := PlaceSource.new()
	menu.open_for(place)
	assert_false(menu.portrait_visible(), "place hides it")
	await _tree().process_frame
	await _tree().process_frame
	var focus := menu.get_viewport().gui_get_focus_owner()
	assert_true(focus is Button, "focus lands on a button")
	menu.free()
	face.free()
	place.free()


func test_dialogue_text_fits_beside_portrait() -> void:
	var w := DialogueWindow.new()
	w.set_portrait(FaceSource.new().portrait_texture())
	assert_true(w.portrait_visible())
	assert_true(w._text.custom_minimum_size.x + PortraitBox.COLUMN_WIDTH <= DialogueWindow.TEXT_WIDTH + 0.5)
	w.set_portrait(null)
	assert_false(w.portrait_visible())
	assert_eq(w._text.custom_minimum_size.x, float(DialogueWindow.TEXT_WIDTH))
	w.free()


func test_face_frame_margin_scales_with_face() -> void:
	var base := UIStyle.wood_box("ui_faceset_box", 6.0, 6.0)
	for s in [1, 2, 3]:
		var f := PortraitBox.face_frame(s)
		assert_eq(f.texture_margin_left, base.texture_margin_left * s, "frame margin x scale %d" % s)


## GFX-391: a pack face sits in the faceset frame at every zoom (cards use 1 and 2), a figure keeps the plain panel.
func test_every_zoom_frames_a_pack_face() -> void:
	var face := ImageTexture.create_from_image(Image.create(38, 38, false, Image.FORMAT_RGBA8))
	for zoom in [1, 2, 3]:
		var box := PortraitBox.new(zoom)
		box.set_portrait(face)
		var st := box.get_theme_stylebox("panel")
		var expect := 2 if zoom >= PortraitBox.SCALE else 1
		assert_true(st is StyleBoxTexture, "zoom %d face is in the faceset frame" % zoom)
		if st is StyleBoxTexture:
			assert_eq(st.texture_margin_left, PortraitBox.face_frame(expect).texture_margin_left, "zoom %d margin" % zoom)
		box.free()
	var fig := PortraitBox.new(2)
	var before := fig.get_theme_stylebox("panel")
	fig.set_portrait(PixelFigure.frame({"robe": Color.RED, "sash": Color.WHITE}, "down", 0))
	assert_true(fig.get_theme_stylebox("panel") == before, "a placeholder figure keeps its look")
	fig.free()


## WU-850: the portrait sits beside the header (above the option rows), so the rows get the menu's full width.
func test_choice_menu_portrait_is_in_header_not_a_side_column() -> void:
	var menu := ChoiceMenu.new()
	_tree().root.add_child(menu)
	menu.open_for(FaceSource.new())
	await _tree().process_frame
	await _tree().process_frame
	var portrait: Control = menu.get("_portrait")
	var button := menu.get_viewport().gui_get_focus_owner() as Button
	assert_true(button != null)
	assert_true(portrait.get_global_rect().end.y <= button.get_global_rect().position.y + 1.0, "portrait is above the rows")
	assert_true(button.size.x > menu.size.x - 60.0, "rows use the menu's full width")
	menu.close()
	menu.queue_free()
