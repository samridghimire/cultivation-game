extends TestCase
## GFX-292: the status card's portrait chip, realm pill, realm-tinted qi bar and the age on the date row.


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _build() -> CanvasLayer:
	var gs: Node = _tree().root.get_node("GameState")
	var c := CharacterFactory.create("Lin Ren", gs.data, seeded_rng(5), "male")
	gs.start_session(c)
	gs.pending_event = ""
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	_tree().root.add_child(hud)
	await _tree().process_frame
	await _tree().process_frame
	return hud


func test_pill_chip_age_and_bar() -> void:
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	var p: CharacterData = gs.player
	var realm: Label = hud.get("_realm")
	assert_eq(realm.text, gs.data.realms[p.realm_index].stage_short(p.stage), "pill text is the short realm")
	var chip: Control = hud.get("_portrait")
	assert_true(chip != null and chip.is_visible_in_tree(), "portrait chip visible")
	var age: Label = hud.get("_age")
	assert_eq(age.get_parent(), hud.get("_date_row"), "age sits on the date row")
	assert_true(age.text.ends_with("yrs"), "age text: " + age.text)
	assert_eq((hud.get("_name") as Label).text, "Lin Ren")
	var fill0: Color = (hud.get("_qi_bar") as ProgressBar).get_theme_stylebox("fill").bg_color
	p.realm_index = 2
	hud.call("_refresh")
	var fill2: Color = (hud.get("_qi_bar") as ProgressBar).get_theme_stylebox("fill").bg_color
	assert_true(fill0 != fill2, "qi fill differs between realms")
	assert_true(HudScript.realm_tint(99) != HudScript.realm_tint(0), "later realms have their own tint")
	hud.queue_free()


func test_name_never_cut_any_realm() -> void:
	var hud := await _build()
	var gs: Node = _tree().root.get_node("GameState")
	var p: CharacterData = gs.player
	p.name = "Abcdefghijklmnop"  # 16 chars
	var name_lbl: Label = hud.get("_name")
	for ri in gs.data.realms.size():
		var realm_def: RealmDef = gs.data.realms[ri]
		for st in maxi(realm_def.stage_count(), 1):
			p.realm_index = ri
			p.stage = st
			hud.call("_refresh")
			await _tree().process_frame
			await _tree().process_frame
			var font: Font = name_lbl.get_theme_font("font")
			var w := font.get_string_size(p.name, HORIZONTAL_ALIGNMENT_LEFT, -1, name_lbl.get_theme_font_size("font_size")).x
			assert_eq(name_lbl.text, p.name, "name whole")
			assert_true(name_lbl.size.x >= w - 1.0, "name label wide enough at %s/%d" % [realm_def.id, st])
			assert_eq(name_lbl.get_visible_line_count(), 1, "one line")
	hud.queue_free()


const HudScript := preload("res://src/ui/hud.gd")
