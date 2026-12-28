extends TestCase
## FH-013: creation screen explains the talent multiplier and focuses Begin after a reroll.


func test_talent_text_names_grade_and_average() -> void:
	var c := new_character()
	var text: String = load("res://src/ui/character_creation.gd").talent_text(c.spiritual_roots, data())
	assert_true(text.contains("average"), text)
	assert_true(text.contains(String(SpiritualRoots.grade_for(c.spiritual_roots, data())["name"])), text)


func test_reroll_focuses_begin() -> void:
	var scene: Control = (load("res://src/ui/character_creation.tscn") as PackedScene).instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(scene)
	await (Engine.get_main_loop() as SceneTree).process_frame
	scene._reroll()
	assert_true(scene._begin_button.has_focus())
	scene.queue_free()


func test_talent_verdict_tiers() -> void:
	var cc: GDScript = load("res://src/ui/character_creation.gd")
	assert_eq(cc.talent_verdict(0.5)["label"], "Poor")
	assert_eq(cc.talent_verdict(1.0)["label"], "Average")
	assert_eq(cc.talent_verdict(1.5)["label"], "Good")
	assert_eq(cc.talent_verdict(2.0)["label"], "Excellent")
	assert_eq(cc.talent_verdict(3.0)["label"], "Heaven-sent")


func test_creation_fits_720p_and_first_control_focused() -> void:
	var scene: Control = (load("res://src/ui/character_creation.tscn") as PackedScene).instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(scene)
	await (Engine.get_main_loop() as SceneTree).process_frame
	await (Engine.get_main_loop() as SceneTree).process_frame
	var panel: Control = scene._root_box.get_parent().get_parent().get_parent().get_parent()
	assert_true(panel.get_combined_minimum_size().y <= 720.0, str(panel.get_combined_minimum_size()))
	assert_true(scene.get_viewport().gui_get_focus_owner() is Button)
	var has_backdrop := false
	for ch in scene.get_children():
		has_backdrop = has_backdrop or ch is TitleBackdrop
		if ch is TitleBackdrop:
			assert_false((ch as TitleBackdrop).show_figure, "WU-826: no seated cultivator under the centred panel")
	assert_true(has_backdrop)
	scene.queue_free()


func _scene() -> Control:
	var scene: Control = (load("res://src/ui/character_creation.tscn") as PackedScene).instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(scene)
	await (Engine.get_main_loop() as SceneTree).process_frame
	return scene


func test_root_rows_match_rolled_roots() -> void:
	var scene: Control = await _scene()
	scene._roll(false)
	var roots: Dictionary = scene._candidate.spiritual_roots
	var expected := 0
	for id in roots:
		if int(roots[id]) > 0:
			expected += 1
	assert_eq(scene._root_box.get_child_count(), expected)
	for row in scene._root_box.get_children():
		var id: String = row.name.trim_prefix("root_")
		var bar: ProgressBar = row.get_child(2)
		assert_eq(int(bar.value), int(roots[id]))
	scene.queue_free()


func test_sex_change_rebuilds_portrait_and_keeps_name() -> void:
	var scene: Control = await _scene()
	scene._name_edit.text = "Mei"
	scene._name_edit.text_changed.emit("Mei")  # WU-830: a typed name survives a sex change
	var before: Texture2D = scene._portrait.texture
	scene._gender.select(1 - scene._gender.selected)
	scene._on_gender_changed()
	assert_true(scene._portrait.texture != before)
	assert_eq(scene._name_edit.text, "Mei")
	scene.queue_free()


func test_attribute_rows_have_tooltips() -> void:
	var scene: Control = await _scene()
	assert_eq(scene._attr_box.get_child_count(), 15)
	for row in scene._attr_box.get_children():
		assert_true((row as Control).tooltip_text != "")
	scene.queue_free()


func test_focus_reroll_and_buttons_reachable() -> void:
	var scene: Control = await _scene()
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_true(scene._begin_button.has_focus(), "WU-568: Begin is the default focus")
	var next: Control = scene._reroll_button.find_valid_focus_neighbor(SIDE_RIGHT)  # Reroll stays reachable
	assert_true(next == scene._begin_button)
	assert_true(scene._begin_button.find_valid_focus_neighbor(SIDE_RIGHT) is Button)
	scene.queue_free()


func test_attribute_bars_align_and_hints_trim() -> void:
	var scene: Control = await _scene()
	await (Engine.get_main_loop() as SceneTree).process_frame
	await (Engine.get_main_loop() as SceneTree).process_frame
	var xs := {}
	for c in scene._attr_box.get_children():
		if c is ProgressBar:
			xs[snappedf(c.global_position.x, 0.5)] = true
		elif c is Label and c.autowrap_mode != TextServer.AUTOWRAP_OFF:  # WU-697: hints wrap, never "..."
			assert_false(c.text.ends_with("..."), c.text)
			assert_eq(c.text_overrun_behavior, TextServer.OVERRUN_NO_TRIMMING)
			assert_true(c.get_line_count() <= 2 and c.size.x >= 100.0, "%s lines %d sized %s" % [c.text, c.get_line_count(), c.size])
	assert_eq(xs.size(), 1, str(xs.keys()))
	assert_true(scene._attr_about.text != "")
	scene.queue_free()


func test_aura_matches_dominant_root_after_rerolls() -> void:
	var scene: Control = await _scene()
	for i in 5:
		scene._reroll()
		var roots: Dictionary = scene._candidate.spiritual_roots
		var best := 0
		for id in roots:
			best = maxi(best, int(roots[id]))
		var expected: Array[Color] = []
		for e: Dictionary in data().root_elements:  # [REVIEW] same order as dominant_colors: 3+ tied roots flaked in dict order
			var id := String(e["id"])
			if int(roots.get(id, 0)) == best and expected.size() < 2:
				expected.append(CharacterSheet.ELEMENT_COLORS[id] if CharacterSheet.ELEMENT_COLORS.has(id) else Color.WHITE)
		assert_eq(scene._aura_colors.size(), expected.size())
		assert_true(scene._aura_colors.size() >= 1)
		assert_eq(scene._aura_colors[0] in expected, true)
	scene.queue_free()


func test_grade_title_shows_element_count_word() -> void:
	var cc: GDScript = load("res://src/ui/character_creation.gd")
	var words := ["one", "two", "three", "four", "five"]
	for g in data().root_grades:
		var n := int(g["element_count"])
		var t: String = cc.root_title_text(g)
		assert_true(t.begins_with(String(g["name"]) + ": " + words[n - 1]), t)
	assert_eq(cc.root_title_text({"name": "X", "element_count": 1}), "X: one element")


func test_scroll_steps_highlighted_attribute_and_about() -> void:
	var scene: Control = await _scene()
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_true(scene._root_title.tooltip_text.contains("purer qi"), scene._root_title.tooltip_text)
	assert_eq(scene._attr_index, 0)
	var first_about: String = scene._attr_about.text
	var ev := InputEventAction.new()
	ev.action = "scroll_down"
	ev.pressed = true
	scene._unhandled_input(ev)
	assert_eq(scene._attr_index, 1)
	assert_true(scene._attr_about.text != first_about)
	var up := InputEventAction.new()
	up.action = "scroll_up"
	up.pressed = true
	scene._unhandled_input(up)
	assert_eq(scene._attr_index, 0)
	assert_eq(scene._attr_about.text, first_about)
	assert_true(scene._begin_button.has_focus() or scene.get_viewport().gui_get_focus_owner() != null)
	scene.queue_free()


func test_root_texts_within_length() -> void:
	for e in data().root_elements:
		var d := String(e.get("description", ""))
		assert_true(d != "" and d.length() <= 90, "element %s" % e["id"])
	for g in data().root_grades:
		var b := String(g.get("blurb", ""))
		assert_true(b != "" and b.length() <= 90, "grade %s" % g["name"])


func test_dominant_description_and_screen_line() -> void:
	var cc = load("res://src/ui/character_creation.gd")
	var d := data()
	assert_eq(cc.dominant_description({}, d), "")
	var one: String = cc.dominant_description({"fire": 80, "wood": 40}, d)
	assert_true(one.begins_with("Fire: "), one)
	assert_true(one.contains(String(d.root_elements[3]["description"])), one)
	var two: String = cc.dominant_description({"metal": 60, "water": 60}, d)
	assert_true(two.begins_with("Metal and Water: "), two)
	assert_true(two.contains(String(d.root_elements[0]["description"])), two)
	var scene: Control = (load("res://src/ui/character_creation.tscn") as PackedScene).instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(scene)
	await (Engine.get_main_loop() as SceneTree).process_frame
	scene._reroll()
	assert_eq(scene._element_line.text, cc.dominant_description(scene._candidate.spiritual_roots, d))
	scene.queue_free()


func test_breakthrough_text_shows_grade_modifier() -> void:
	var cc: GDScript = load("res://src/ui/character_creation.gd")
	assert_eq(cc.breakthrough_text({"breakthrough_mod": 0.10}), ", breakthroughs +10%")
	assert_eq(cc.breakthrough_text({"breakthrough_mod": -0.10}), ", breakthroughs -10%")
	assert_eq(cc.breakthrough_text({"breakthrough_mod": 0.0}), "")


## WU-779: no hint column, a body preview that follows the sex option, an even portrait border.
func test_creation_clean_layout() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var scene: Control = (load("res://src/ui/character_creation.tscn") as PackedScene).instantiate()
	tree.root.add_child(scene)
	await tree.process_frame
	await tree.process_frame
	assert_eq(scene._attr_box.columns, 3, "name, number, bar only")
	for cells: Array in scene._attr_rows:
		assert_eq(cells.size(), 3)
	var body: TextureRect = scene._body
	assert_true(body != null and body.texture != null, "body preview exists")
	scene._gender.select(0)
	scene._on_gender_changed()
	var tex_a: Texture2D = body.texture
	var key_a: String = Player.sprite_key(Vector2.ZERO, "down", scene._candidate.gender, PlayerLook.sheet_prefix(scene._candidate))
	for i in scene._gender.item_count:
		scene._gender.select(i)
		scene._on_gender_changed()
		var g := String(scene._gender.get_item_metadata(i))
		var want := Sprites.frame(Player.sprite_key(Vector2.ZERO, "down", g, PlayerLook.sheet_prefix(scene._candidate)), 0)
		assert_true(body.texture == want, "preview follows sex " + g)
	assert_true(tex_a != null and key_a != "")
	var sizes := {}
	for i in scene._gender.item_count:
		scene._gender.select(i)
		scene._on_gender_changed()
		sizes[body.texture.resource_path + str(body.texture.get_rid())] = true
	assert_true(scene._frame.custom_minimum_size.x >= scene._portrait.custom_minimum_size.x + 2.0 * (scene.FRAME_PAD + 2))
	scene.queue_free()


func _open_creation(seed_value: int) -> Control:
	(load("res://src/ui/character_creation.gd") as GDScript).set("fixed_seed", seed_value)
	var scene: Control = (load("res://src/ui/character_creation.tscn") as PackedScene).instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(scene)
	(load("res://src/ui/character_creation.gd") as GDScript).set("fixed_seed", -1)
	return scene


func test_default_name_is_never_reserved() -> void:  # WU-830
	for s in 50:
		var scene := _open_creation(s)
		var full := Names.full_name(scene._surname_edit.text, scene._name_edit.text)
		assert_true(full != "" and not Names.is_reserved(data(), full), "seed %d: %s" % [s, full])
		scene.free()


func test_reroll_changes_unedited_name_and_keeps_typed_one() -> void:  # WU-830
	var scene := _open_creation(3)
	var seen := {}
	for i in 12:
		scene._reroll()
		seen[scene._surname_edit.text + scene._name_edit.text] = true
	assert_true(seen.size() > 1, "an unedited name rerolls")
	scene._name_edit.text = "Typed"
	scene._name_edit.text_changed.emit("Typed")
	var sur: String = scene._surname_edit.text
	scene._reroll()
	assert_eq(scene._name_edit.text, "Typed")
	assert_eq(scene._surname_edit.text, sur)
	scene.free()


func test_gender_change_rerolls_given_name_only_when_unedited() -> void:  # WU-830
	var scene := _open_creation(4)
	var sur: String = scene._surname_edit.text
	scene._name_edit.text_changed.emit("Typed")
	scene._name_edit.text = "Typed"
	scene._gender.select(1 if scene._gender.selected == 0 else 0)
	scene._on_gender_changed()
	assert_eq(scene._name_edit.text, "Typed")
	scene._name_edited = false
	scene._on_gender_changed()
	assert_eq(scene._surname_edit.text, sur)
	assert_true(scene._name_edit.text != "Typed")
	scene.free()
