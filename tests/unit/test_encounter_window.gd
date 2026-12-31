extends TestCase
## W-004d: EncounterWindow renders GameState.encounter_choices() and resolves them.

const ENCOUNTER := {
	"id": "test_window_encounter", "tags": ["test_window_tag"], "weight": 1, "kind": "neutral", "days": 1,
	"text": "A wounded traveller lies by the road.",
	"choices": [
		{"label": "Bind his wounds", "text": "He thanks you.", "days": 2, "effects": {"alignment": 10}},
		{"label": "Pay for his medicine", "effects": {"items": {"spirit_stone": -100000}}},
	],
}
const LOCKED := {
	"id": "test_window_locked", "tags": ["test_window_tag"], "weight": 1, "kind": "neutral", "days": 1,
	"text": "A sealed door.",
	"choices": [
		{"label": "Pay the toll", "effects": {"items": {"spirit_stone": -100000}}},
		{"label": "Break it", "requires": {"min_realm": "nascent_soul"}},
	],
}


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _start(encounter: Dictionary) -> Node:
	var gs := _gs()
	gs.start_session(new_character())
	gs.data.encounters[encounter["id"]] = encounter.duplicate(true)
	gs.pending_encounter = encounter["id"]
	return gs


func _cleanup(gs: Node) -> void:
	gs.end_session()
	gs.data.encounters.erase(ENCOUNTER["id"])
	gs.data.encounters.erase(LOCKED["id"])


func test_window_lists_choices_and_resolves_one() -> void:
	var gs := _start(ENCOUNTER)
	var window := EncounterWindow.new()
	window.open()
	assert_true(window.visible)
	assert_eq(window.encounter_text(), ENCOUNTER["text"])
	var buttons := window.choice_buttons()
	assert_eq(buttons.size(), 2)
	assert_false(buttons[0].disabled)
	assert_true(buttons[1].disabled, "unaffordable choice is locked")
	assert_true(buttons[1].text.begins_with("Pay for his medicine  ("), "locked choice shows its reason")
	var alignment: int = gs.player.alignment
	buttons[0].pressed.emit()
	assert_eq(gs.pending_encounter, "")
	assert_eq(gs.player.alignment, alignment + 10)
	window.open()
	assert_false(window.visible, "nothing pending: stays closed")
	window.free()
	_cleanup(gs)


func test_discovery_title_and_log_line() -> void:
	var gs := _start(ENCOUNTER)
	gs.current_region = "misty_forest"
	gs.explore()
	assert_true(gs.last_explore_discovery)
	assert_eq(gs.pending_encounter, "misty_forest_hollow_shrine")
	var window := EncounterWindow.new()
	window.open()
	assert_true(window.visible)
	assert_eq(window._title.text, "Discovery: Hollow Shrine")
	window.free()
	assert_eq(EncounterWindow.title_for({"id": "x_y"}, true), "Discovery: X Y")
	assert_eq(EncounterWindow.title_for({"id": "x_y"}, false), "On the road")
	assert_eq(EncounterWindow.title_for({"id": "x_y"}, false, false, true), "In the village")
	assert_eq(EncounterWindow.title_for({"id": "x", "scene": "trail", "seasons": ["spring"]}, false), "Spring, on the road")
	assert_eq(EncounterWindow.title_for({"id": "x", "scene": "reeds"}, false), "In the reeds")
	assert_eq(EncounterWindow.title_for({"id": "x", "scene": "river"}, false), "At the water")
	assert_eq(EncounterWindow.title_for({"id": "x"}, false, false, false, "reeds"), "In the reeds", "no own scene: the drawn look")
	assert_eq(EncounterWindow.title_for({"id": "x", "scene": "cave"}, false, false, false, "reeds"), "In a cave", "own scene wins")
	assert_eq(EncounterWindow.title_for({"id": "x_y", "name": "Deep Pine"}, false, true), "Hidden path: Deep Pine")
	gs.pending_encounter = ""
	gs.explore(["test_tag"])
	assert_false(gs.last_explore_discovery, "a normal encounter is not a discovery")
	var normal := EncounterWindow.new()
	normal.open()
	assert_eq(normal._title.text, "Encounter")
	normal.free()
	_cleanup(gs)


func test_walk_away_when_every_choice_is_locked() -> void:
	var gs := _start(LOCKED)
	var window := EncounterWindow.new()
	window.open()
	var buttons := window.choice_buttons()
	assert_eq(buttons.size(), 3)
	assert_eq(buttons[2].text, "Walk away")
	var resolved := [false]
	var bus := (Engine.get_main_loop() as SceneTree).root.get_node("EventBus")
	var cb := func(): resolved[0] = true
	bus.encounter_choice_resolved.connect(cb)
	buttons[2].pressed.emit()
	bus.encounter_choice_resolved.disconnect(cb)
	assert_true(resolved[0])
	assert_eq(gs.pending_encounter, "")
	window.free()
	_cleanup(gs)


## WU-094: renown-gated requests have their own title and message prefix.
func test_renowned_request_title_and_prefix() -> void:
	var renowned := {"id": "x_y", "name": "Old Debt", "min_renown": 0}
	assert_eq(EncounterWindow.title_for(renowned, false), "A request for the renowned: Old Debt")
	assert_eq(EncounterWindow.title_for(renowned, true), "Discovery: Old Debt", "a discovery title wins")
	assert_eq(EncounterWindow.title_for(renowned, false, true), "Hidden path: Old Debt", "a deep path title wins")
	assert_eq(EncounterWindow.title_for({"id": "x_y", "name": "Plain"}, false), "Plain")
	assert_eq(GameState.explore_prefix(renowned, false, false), "Your name is known here: ")
	assert_eq(GameState.explore_prefix(renowned, true, false), "A discovery: ")
	assert_eq(GameState.explore_prefix({"id": "p"}, false, false), "")


## WU-146: an enabled choice with a check is prefixed by it; a locked one keeps its reason.
func test_choice_label_shows_check() -> void:
	var open := {"index": 0, "label": "Answer better", "disabled": false, "reason": "", "check": "Comprehension 12"}
	assert_eq(EncounterWindow.choice_label(open), "[Comprehension 12] Answer better")
	var plain := {"index": 1, "label": "Leave", "disabled": false, "reason": "", "check": ""}
	assert_eq(EncounterWindow.choice_label(plain), "Leave")
	var locked := {"index": 2, "label": "Answer better", "disabled": true, "reason": "Needs Comprehension 12", "check": "Comprehension 12"}
	assert_eq(EncounterWindow.choice_label(locked), "Answer better  (Needs Comprehension 12)")


## WU-277: a fight choice's odds are appended to its label.
func test_fight_suffix() -> void:
	assert_eq(EncounterWindow.fight_suffix({"chance": 0.04, "lethal": false}), " (Deadly, 4 in 100)")
	assert_eq(EncounterWindow.fight_suffix({"chance": 0.8, "lethal": true}), " (Even, 80 in 100, to the death)")
	assert_eq(EncounterWindow.fight_suffix({"chance": -1.0}), "")
	assert_eq(EncounterWindow.fight_suffix({}), "")


func test_tag_footer_only_when_a_choice_is_tagged() -> void:
	var tagged := ENCOUNTER.duplicate(true)
	tagged["id"] = "test_window_tagged"
	tagged["choices"] = [{"label": "Study the runes", "requires": {"min_attributes": {"comprehension": 1}}}, {"label": "Leave"}]
	var gs := _start(tagged)
	var window := EncounterWindow.new()
	window.open()
	assert_true(window.footer_text().begins_with("Tags in [brackets]"), "tagged: footer shown")
	assert_true(window.footer_text().contains("Choices and Checks"))
	window.free()
	gs.data.encounters.erase("test_window_tagged")
	_cleanup(gs)
	gs = _start(ENCOUNTER)
	window = EncounterWindow.new()
	window.open()
	assert_eq(window.footer_text(), "", "untagged: no footer")
	window.free()
	_cleanup(gs)


## WU-491: more than 3 choices shrink the scene strip, and the card (with a tagged footer) fits 1280x720.
func test_five_choices_fit_720_high() -> void:
	assert_eq(EncounterScene.strip_height_for(3), 120.0)
	assert_eq(EncounterScene.strip_height_for(5), 72.0)
	var five := ENCOUNTER.duplicate(true)
	five["id"] = "test_window_five"
	five["choices"] = [
		{"label": "Study the runes", "requires": {"min_attributes": {"comprehension": 1}}},
		{"label": "Bind his wounds"}, {"label": "Search his pack"}, {"label": "Ask his name"}, {"label": "Leave"},
	]
	var gs := _start(five)
	var window := EncounterWindow.new()
	window.open()
	assert_eq(window.choice_buttons().size(), 5)
	assert_true(window.get_combined_minimum_size().y <= 720.0 - 2.0 * 16.0, "5-choice card fits 1280x720: %s" % window.get_combined_minimum_size().y)
	window.free()
	gs.data.encounters.erase("test_window_five")
	_cleanup(gs)


## WU-855: the encounter's fight choice gets a tactic row that cycles in place and re-rates.
func test_tactic_row_cycles_and_rerates() -> void:
	var enc := {"id": "test_window_fight", "tags": ["test_window_tag"], "weight": 1, "kind": "neutral", "days": 1, "text": "A fox.",
		"choices": [{"label": "Drive it off", "enemy": "mist_fox"}, {"label": "Leave"}]}
	var gs := _start(enc)
	var win := EncounterWindow.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(win)
	win.open()
	var row := win._choices.get_node_or_null("TacticRow") as Button
	assert_true(row != null, "tactic row above the fight choice")
	assert_true(row.text.begins_with("Tactic: Steady \u00b7 "), row.text)
	assert_eq(win._choices.get_child(0), row)
	row.pressed.emit()
	assert_eq(gs.player.combat_tactic, "press")
	var row2 := win._choices.get_node_or_null("TacticRow") as Button
	assert_true(row2.text.begins_with("Tactic: Press \u00b7 "), row2.text)
	gs.data.encounters.erase("test_window_fight")
	win.free()
	gs.end_session()
