extends TestCase
## WU-659: the outing summary card.


func _card() -> OutingCard:
	var card := OutingCard.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(card)
	return card


func _summary(mate := "") -> Dictionary:
	return {"region": "misty_forest", "days": 7, "items": {"spirit_herb": 3, "qi_gathering_pill": 2}, "foes_won": 2, "contribution": 15, "mate_id": mate, "favor": 3}


func test_fills_from_summary() -> void:
	var card := _card()
	card.open(_summary())
	assert_true(card.title_text().begins_with("The sect outing to "))
	assert_eq(card.title_text(), OutingCard.title_for(Exploration.region_name(data(), "misty_forest")))
	assert_eq(card.items_count(), 2)
	assert_eq(card.contribution_text(), "+15 contribution")
	assert_eq(card.foes_text(), "Foes defeated: 2")
	assert_eq(card.mate_text(), "")
	assert_eq(card.empty_text(), "")
	card.queue_free()


func test_empty_items_and_overflow() -> void:
	var card := _card()
	var s := _summary()
	s["items"] = {}
	card.open(s)
	assert_eq(card.empty_text(), "Nothing worth carrying home.")
	var many := {}
	for i in 9:
		many["item_%d" % i] = 1
	var picked := OutingCard.shown_items(many)
	assert_eq(picked["shown"].size(), OutingCard.MAX_ITEMS)
	assert_eq(picked["more"], 3)
	card.queue_free()


func test_mate_row_and_lines() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Walker", gs.data, seeded_rng()))
	var card := _card()
	var id: String = String(gs.npcs.keys()[0])
	card.open(_summary(id))
	assert_true(card.mate_text().contains("walked the road with you"))
	assert_true(card.mate_text().contains("+3 favor"))
	assert_eq(OutingCard.days_line(1), "1 day away")
	card.queue_free()


func test_cancel_closes_once() -> void:
	var card := _card()
	var fired := [0]
	card.closed.connect(func() -> void: fired[0] += 1)
	card.open(_summary())
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	card._unhandled_input(ev)
	assert_false(card.visible)
	card.close()
	assert_eq(fired[0], 1)
	card.queue_free()


## WU-663: the mate_day kind has its own title and no contribution row.
func test_mate_day_title() -> void:
	var card := _card()
	var s := _summary("xiao_ling")
	s["kind"] = "mate_day"
	s["contribution"] = 0
	card.open(s)
	var npc: CharacterData = GameState.npcs.get("xiao_ling")
	var who: String = npc.name if npc != null else "xiao_ling"
	assert_eq(card.title_text(), OutingCard.mate_day_title(Exploration.region_name(data(), "misty_forest"), who))
	assert_false(card.contribution_visible())
	card.queue_free()


## WU-665: icons have names for a tooltip and a gamepad caption.
func test_item_names_on_focus() -> void:
	var card := _card()
	card.open(_summary())
	var cell := card.get("_items_row").get_child(0) as Control
	assert_true(cell.tooltip_text.length() > 2 and cell.tooltip_text[1] == " ", cell.tooltip_text)
	assert_eq(card.caption_text(), "")
	cell.grab_focus()
	assert_eq(card.caption_text(), cell.tooltip_text)
	assert_true(card.button().is_inside_tree())
	card.queue_free()
