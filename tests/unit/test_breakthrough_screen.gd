extends TestCase
## WU-134: the breakthrough window before a Foundation+ breakthrough.

const PILL := "foundation_establishment_pill"


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


## A Qi Refining 9th Layer player at the bottleneck, optionally holding the pill.
func _bottleneck(with_pill: bool) -> void:
	var c := new_character()
	c.realm_index = 1
	var realm: RealmDef = data().realms[1]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	if with_pill:
		c.add_item(PILL, 1)
	_gs().start_session(c)
	_gs().current_region = "qingshi_village"


func _take_button(screen: Control) -> Button:
	return screen.find_child("Take_" + PILL, true, false) as Button


func _chance(screen: Control) -> int:
	return int(screen._chance.text.to_int())


func test_take_pill_raises_chance_and_consumes_it() -> void:
	_bottleneck(true)
	var screen := BreakthroughScreen.new()
	screen.open()
	var button := _take_button(screen)
	assert_true(button != null, "a Take button for the held pill")
	var before := _chance(screen)
	button.pressed.emit()
	assert_eq(_gs().player.item_count(PILL), 0)
	assert_eq(_gs().player.breakthrough_pill, "foundation_establishment")
	assert_eq(_chance(screen), before + 25)
	assert_true(screen._pills.get_child_count() == 0 or _take_button(screen) == null or screen._pills.get_children().all(func(n): return n.is_queued_for_deletion()))
	screen.free()


func test_no_pill_shows_the_source_hint() -> void:
	_bottleneck(false)
	var screen := BreakthroughScreen.new()
	screen.open()
	assert_true(_take_button(screen) == null)
	assert_true(screen._hint.visible and screen._hint.text.contains("Pill"), screen._hint.text)
	assert_true(screen._risk.text.contains("lose"), screen._risk.text)
	screen.free()


func test_term_line_signs() -> void:
	assert_eq(BreakthroughScreen.term_line({"label": "Base", "value": 0.35}), "Base  +35%")
	assert_eq(BreakthroughScreen.term_line({"label": "Fortune 8", "value": -0.02}), "Fortune 8  -2%")


func test_focus_never_starts_on_attempt_and_closed_fires() -> void:
	_bottleneck(false)
	var host := Control.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(host)
	var screen := BreakthroughScreen.new()
	host.add_child(screen)
	screen.open()
	await (Engine.get_main_loop() as SceneTree).process_frame
	var owner := screen.get_viewport().gui_get_focus_owner()
	assert_true(owner != null and screen.is_ancestor_of(owner), "something inside is focused")
	assert_true(owner != screen._attempt_button, "not Attempt")
	var fired := [0]
	screen.closed.connect(func() -> void: fired[0] += 1)
	screen._later_button.pressed.emit()
	assert_eq(fired[0], 1)
	screen.open()
	screen._attempt_button.pressed.emit()  # WU-400: the open heart vision asks "Push on?" first
	assert_eq(fired[0], 1)
	screen._attempt_button.pressed.emit()
	if screen._stage.is_playing():  # GFX-258: the beat plays first; a skip ends it
		assert_eq(fired[0], 1)
		screen._stage.skip()
		# WU-846: the window stays up on the outcome until Continue
		assert_eq(fired[0], 1)
		assert_true(screen._outcome_box.visible, "outcome block shown")
		assert_false(screen._chance.visible, "chance block gone")
		await (Engine.get_main_loop() as SceneTree).process_frame
		assert_eq(screen.get_viewport().gui_get_focus_owner(), screen._continue_button)
		screen._continue_button.pressed.emit()
	assert_eq(fired[0], 2)
	host.queue_free()


func test_outcome_block_success_and_failure() -> void:
	_bottleneck(false)
	var host := Control.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(host)
	var screen := BreakthroughScreen.new()
	host.add_child(screen)
	screen.open()
	screen.show_outcome(true, "Foundation Establishment", "Lifespan +50 years", 1234.0)
	assert_true(screen._outcome_title.text.begins_with("Foundation Establishment"), "names the realm")
	assert_true(screen._outcome_lines.text.contains("Lifespan +50 years"))
	assert_true(screen._continue_button.visible)
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_eq(screen.get_viewport().gui_get_focus_owner(), screen._continue_button)
	screen.open()
	screen.show_outcome(false, "Foundation Establishment", "Qi lost: 90 of 100.", 0.0)
	assert_true(screen._outcome_lines.text.contains("Qi lost: 90"), "names the qi lost")
	var fired := [0]
	screen.closed.connect(func() -> void: fired[0] += 1)
	screen._continue_button.pressed.emit()
	assert_eq(fired[0], 1)
	host.queue_free()


func test_meditation_spot_routes_foundation_to_the_window() -> void:
	_bottleneck(false)
	var spot: Node = load("res://src/world/interactables/meditation_spot.gd").new()
	var entry := {}
	for o: Dictionary in spot.get_options():
		if String(o["label"]).begins_with("Attempt breakthrough"):
			entry = o
	assert_false(entry.is_empty())
	assert_eq(entry["action"], EventBus.breakthrough_prepare_requested.emit)
	spot.free()
	# Mortal -> Qi Refining stays a one-click step.
	var c := new_character()
	var realm: RealmDef = data().realms[c.realm_index]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	_gs().start_session(c)
	_gs().current_region = "qingshi_village"
	spot = load("res://src/world/interactables/meditation_spot.gd").new()
	entry = {}
	for o: Dictionary in spot.get_options():
		if String(o["label"]).begins_with("Attempt breakthrough"):
			entry = o
	assert_eq(entry["action"], _gs().attempt_breakthrough)
	spot.free()


func test_realm_blurb_names_the_next_realm_and_is_empty_past_the_end() -> void:
	var data: GameData = _gs().data
	assert_eq(BreakthroughScreen.realm_blurb(data, 0), data.realms[1].description)
	assert_eq(BreakthroughScreen.realm_blurb(data, data.realms.size() - 1), "")


func test_pill_hint_stones_against_price() -> void:
	_bottleneck(false)
	var p: CharacterData = _gs().player
	var price := Guidance.next_realm_pill_price(p, data())
	assert_true(price > 0, "the pill has a shop price")
	p.add_item("spirit_stone", -p.item_count("spirit_stone"))
	p.add_item("spirit_stone", price - 1)
	var short := BreakthroughScreen.pill_hint(p, data())
	assert_true(short.ends_with(" You have %d of %d stones." % [price - 1, price]), short)
	p.add_item("spirit_stone", 1)
	assert_true(BreakthroughScreen.pill_hint(p, data()).ends_with(" You can afford it."))


func test_pill_hint_empty_when_pill_held() -> void:
	_bottleneck(true)
	assert_eq(BreakthroughScreen.pill_hint(_gs().player, data()), "")


## WU-145: with the pill and the lessons line shown, Attempt and Not yet stay on screen at 1280x720.
func test_buttons_fit_at_720p() -> void:
	_bottleneck(true)
	_gs().player.breakthrough_failures = 3
	var tree := Engine.get_main_loop() as SceneTree
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	tree.root.add_child(vp)
	var screen := BreakthroughScreen.new()
	var holder := UIStyle.centered(screen)
	vp.add_child(holder)
	screen.open()
	await tree.process_frame
	await tree.process_frame
	var view := Rect2(Vector2.ZERO, Vector2(vp.size))
	for button: Button in [screen._attempt_button, screen._later_button]:
		var r := button.get_global_rect()
		assert_true(r.size.y > 0.0 and view.encloses(r), "%s at %s inside %s" % [button.name, r, view])
	vp.free()


func _sect_bottleneck(rank: int, contribution: int) -> CharacterData:
	_bottleneck(false)
	var p: CharacterData = _gs().player
	p.sect = {"id": "azure_cloud_sect", "rank": rank, "contribution": contribution, "spent": 0}
	return p


## WU-330: an Inner Disciple is told to claim the pill, not to buy it.
func test_pill_hint_inner_disciple_claims_from_treasury() -> void:
	var hint := BreakthroughScreen.pill_hint(_sect_bottleneck(1, 300), data())
	assert_true(hint.begins_with("Claim a Foundation Establishment Pill"), hint)
	assert_false(hint.contains("stones"), hint)


func test_pill_hint_outer_disciple_sees_stones_and_rank_clause() -> void:
	var hint := BreakthroughScreen.pill_hint(_sect_bottleneck(0, 300), data())
	assert_true(hint.contains("stones"), hint)
	assert_true(hint.contains("you could claim it"), hint)


func test_pill_hint_rogue_unchanged() -> void:
	_bottleneck(false)
	var p: CharacterData = _gs().player
	var hint := BreakthroughScreen.pill_hint(p, data())
	assert_false(hint.contains("claim"), hint)
	assert_eq(hint, Guidance.pill_source_hint(p, data()) + " You have %d of %d stones." % [p.item_count("spirit_stone"), Guidance.next_realm_pill_price(p, data())])


## WU-400: the heart vision is listed above Attempt, with check tags and odds.
func test_heart_vision_choices_listed_and_faced() -> void:
	_bottleneck(false)
	var screen := BreakthroughScreen.new()
	screen.open()
	assert_true(screen._vision_box.visible, "vision shown")
	assert_eq(screen._vision_choices.get_child_count(), 3)
	var first := screen._vision_choices.get_child(0) as Button
	assert_true(first.text.begins_with("[Comprehension 14, "), first.text)
	assert_true(first.text.contains("%]"), first.text)
	assert_false((screen._vision_choices.get_child(2) as Button).text.begins_with("["))
	# Attempt asks once first.
	screen._attempt_button.pressed.emit()
	assert_eq(screen._attempt_button.text, "Push on without facing it?")
	assert_true(screen.visible)
	(screen._vision_choices.get_child(2) as Button).pressed.emit()
	assert_eq(_gs().player.heart_seen_realm, 2)
	assert_true(screen._vision_outcome.visible)
	assert_eq(screen._attempt_button.text, "Attempt")
	screen._refresh()
	assert_eq(screen._vision_choices.get_child_count(), 0)
	screen.free()


func test_no_vision_hides_the_box() -> void:
	_bottleneck(false)
	_gs().player.heart_seen_realm = 2
	var screen := BreakthroughScreen.new()
	screen.open()
	assert_false(screen._vision_box.visible)
	screen.free()


## WU-632: the scroll area takes the content's height when it fits, else what the viewport leaves.
func test_fit_height() -> void:
	assert_eq(BreakthroughScreen.fit_height(300.0, 720.0, 120.0), 300.0)
	assert_eq(BreakthroughScreen.fit_height(700.0, 720.0, 120.0), 552.0)
	assert_eq(BreakthroughScreen.fit_height(700.0, 200.0, 120.0), 120.0)


func test_outcome_holds_surpassed_line_and_notices() -> void:  # WU-849
	_bottleneck(false)
	var host := Control.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(host)
	var screen := BreakthroughScreen.new()
	host.add_child(screen)
	screen.open()
	screen.show_outcome(true, "Foundation Establishment", "Lifespan +50 years", 1234.0, ["You have surpassed Rival Lin.", "New: Alchemy"])
	assert_true(screen.outcome_was_shown)
	assert_true(screen._outcome_lines.text.contains("surpassed Rival Lin"))
	assert_true(screen._outcome_lines.text.contains("New: Alchemy"))
	assert_true(screen._continue_button.size_flags_horizontal & Control.SIZE_EXPAND_FILL != 0, "Continue spans the panel")
	host.queue_free()


func test_hud_skips_card_when_window_showed_outcome() -> void:  # WU-849
	_bottleneck(false)
	var hud: Node = load("res://src/ui/hud.gd").new()
	(Engine.get_main_loop() as SceneTree).root.add_child(hud)
	var bt: BreakthroughScreen = hud._breakthrough
	bt.outcome_was_shown = true
	hud._on_breakthrough(true, "Foundation Establishment")
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_false(hud._realm_card.visible, "no second card after the window's result")
	assert_false(bt.outcome_was_shown, "flag consumed")
	hud._on_breakthrough(true, "Foundation Establishment")
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_true(hud._realm_card.visible, "a breakthrough without the window still opens the card")
	hud.queue_free()
