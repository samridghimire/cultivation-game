extends TestCase
## WU-811: the Next steps card's dim text keeps 4.5:1 against the card's brown (about 70,64,46), the darkest
## ground it showed over Winter snow.

const CARD_BG := Color8(70, 64, 46)


func _lum(c: Color) -> float:
	var ch: Array[float] = []
	for v: float in [c.r, c.g, c.b]:
		ch.append(v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4))
	return 0.2126 * ch[0] + 0.7152 * ch[1] + 0.0722 * ch[2]


func _contrast(a: Color, b: Color) -> float:
	var la := _lum(a)
	var lb := _lum(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


func test_goal_card_text_contrast() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs: Node = root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin", gs.data, seeded_rng(5), "male"))
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	await (Engine.get_main_loop() as SceneTree).process_frame
	var goal: Label = hud.get("_goal")
	var c: Color = goal.get_theme_color("font_color")
	assert_gt(_contrast(c, CARD_BG), 4.5, "goal line contrast")
	var header: Label = (goal.get_parent() as Control).get_child(0) as Label
	assert_gt(_contrast(header.get_theme_color("font_color"), CARD_BG), 4.5, "header contrast")
	hud.queue_free()
