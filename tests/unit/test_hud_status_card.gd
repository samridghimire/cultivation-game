extends TestCase
## GFX-292: the status card's portrait chip, realm pill, realm-tinted qi bar and the age on the date row.


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _build() -> CanvasLayer:
	var gs: Node = _tree().root.get_node("GameState")
	var c := CharacterFactory.create("Lin Feng", gs.data, seeded_rng(5), "male")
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
	assert_eq(realm.text, Cultivation.realm_label(p, gs.data), "pill text is the realm")
	var chip: Control = hud.get("_portrait")
	assert_true(chip != null and chip.is_visible_in_tree(), "portrait chip visible")
	var age: Label = hud.get("_age")
	assert_eq(age.get_parent(), hud.get("_date_row"), "age sits on the date row")
	assert_true(age.text.ends_with("yrs"), "age text: " + age.text)
	assert_eq((hud.get("_name") as Label).text, "Lin Feng")
	var fill0: Color = (hud.get("_qi_bar") as ProgressBar).get_theme_stylebox("fill").bg_color
	p.realm_index = 2
	hud.call("_refresh")
	var fill2: Color = (hud.get("_qi_bar") as ProgressBar).get_theme_stylebox("fill").bg_color
	assert_true(fill0 != fill2, "qi fill differs between realms")
	assert_true(HudScript.realm_tint(99) != HudScript.realm_tint(0), "later realms have their own tint")
	hud.queue_free()


const HudScript := preload("res://src/ui/hud.gd")
