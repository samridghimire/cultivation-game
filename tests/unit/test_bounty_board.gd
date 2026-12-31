extends TestCase
## WU-076: the bounty board place lists offers, takes and abandons hunts.


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _board() -> Node:
	return load("res://src/world/interactables/bounty_board.gd").new()


func _find(options: Array, prefix: String) -> Dictionary:
	for o: Dictionary in options:
		if String(o["label"]).begins_with(prefix):
			return o
	return {}


func _find_hunt(options: Array) -> Dictionary:
	for o: Dictionary in options:
		if o.has("chance"):
			return o
	return {}


func _start() -> Node:
	var gs: Node = _root().get_node("GameState")
	var c := new_character(41)
	c.realm_index = 1
	c.stage = 4
	gs.start_session(c)
	return gs


func test_regions_have_boards() -> void:
	for region_id in ["qingshi_village", "fallen_star_market"]:
		var found := false
		for place: Dictionary in data().regions[region_id]["places"]:
			found = found or place["type"] == "bounty_board"
		assert_true(found, region_id)


func test_take_disables_others_and_abandon_reenables() -> void:
	var gs := _start()
	var board := _board()
	var options: Array = board.get_options()
	var hunt := _find_hunt(options)
	assert_false(hunt.is_empty(), "a fresh Qi Refining 4 character is offered a hunt")
	assert_false(hunt["disabled"])
	assert_true(String(hunt["label"]).contains(" in 100"), "hunt label shows the odds: %s" % hunt["label"])
	(hunt["action"] as Callable).call()
	assert_false(gs.player.bounty.is_empty())
	options = board.get_options()
	for o: Dictionary in options:
		if o.has("chance"):
			assert_true(o["disabled"])
			assert_eq(o["reason"], "You are already on a hunt.")
	var abandon := _find(options, "Abandon your hunt")
	assert_false(abandon.is_empty())
	(abandon["action"] as Callable).call()
	assert_true(gs.player.bounty.is_empty())
	gs.end_session()


func test_distance_note_here_near_and_far() -> void:
	var c := new_character(42)
	c.realm_index = 5
	var d := data()
	var board: GDScript = load("res://src/world/interactables/bounty_board.gd")
	assert_eq(board.distance_note(c, d, "qingshi_village", "qingshi_village"), " (here)")
	var near := ""
	var far := ""
	for r: Dictionary in d.regions["qingshi_village"]["routes"]:
		near = String(r["to"])
		break
	for id: String in d.regions:
		var direct := false
		for r: Dictionary in d.regions["qingshi_village"]["routes"]:
			direct = direct or r["to"] == id
		if id != "qingshi_village" and not direct:
			far = id
			break
	assert_true(board.distance_note(c, d, "qingshi_village", near).ends_with(" away)"))
	assert_eq(board.distance_note(c, d, "qingshi_village", far), "")


func test_hunts_sorted_by_odds_with_bands() -> void:
	var B: GDScript = load("res://src/world/interactables/bounty_board.gd")
	var rows: Array[Dictionary] = [{"chance": 0.0}, {"chance": 0.55}, {"chance": 0.95}]
	var sorted: Array[Dictionary] = B.sort_hunts(rows)
	assert_eq(sorted[0]["chance"], 0.95)
	assert_eq(sorted[1]["chance"], 0.55)
	assert_eq(sorted[2]["chance"], 0.0)
	assert_eq(B.hunt_band(0.95), "Weak")
	assert_eq(B.hunt_band(0.55), "Risky")
	assert_eq(B.hunt_band(0.0), "Deadly")
	assert_true(not B.all_deadly(rows))
	var dead: Array[Dictionary] = [{"chance": 0.0}, {"chance": 0.1}]
	assert_true(B.all_deadly(dead))
	assert_true(not B.all_deadly([] as Array[Dictionary]))


class ColorSource extends Node:
	var display_name := "Board"

	func menu_options() -> Array[Dictionary]:
		var B: GDScript = load("res://src/world/interactables/bounty_board.gd")
		return [
			{"label": "Easy", "action": func() -> void: pass, "color": B.hunt_color(0.95)},
			{"label": "Deadly", "action": func() -> void: pass, "color": B.hunt_color(0.0), "disabled": true},
		]


## WU-730: a built menu applies each option's `color` to its button.
func test_menu_tints_rows_by_color() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var menu := ChoiceMenu.new()
	tree.root.add_child(menu)
	var source := ColorSource.new()
	tree.root.add_child(source)
	menu.open_for(source)
	await tree.process_frame
	var buttons: Array = menu._buttons.get_children()
	var easy := buttons[0] as Button
	var deadly := buttons[1] as Button
	assert_true(easy.get_theme_color("font_color") != deadly.get_theme_color("font_color"), "Deadly row has its own colour")
	assert_true(deadly.get_theme_color("font_disabled_color") != easy.get_theme_color("font_color"), "disabled row is tinted, muted")
	menu.queue_free()
	source.queue_free()


func test_info_label_is_short() -> void:
	var B: GDScript = load("res://src/world/interactables/bounty_board.gd")
	var s: String = B.info_label("Foundation Establishment Late in about 41 years, 10 months and 6 days at Cloud-Sea Cliff (5x qi) (x5.0)")
	assert_eq(s, "Nothing here suits you yet. Next: Foundation Establishment Late in about 41 years at Cloud-Sea Cliff")
	assert_eq(B.info_label(""), "Nothing here suits you yet. Grow stronger first")


func test_deadly_row_gets_fair_at_suffix_or_nothing() -> void:
	var gs := _start()
	var options: Array[Dictionary] = _board().get_options()
	for o: Dictionary in options:
		if not o.has("chance"):
			continue
		var label := String(o["label"])
		if Combat.label_for_chance(float(o["chance"])) == "Deadly":
			assert_true(label.contains(" · fair at ") or label.ends_with("in 100") or label.ends_with("to the death"), label)
		else:
			assert_false(label.contains("fair at"), label)
	assert_true(gs != null)


## WU-857: the board carries a Tactic cycle row above the hunts; cycling re-rates the hunt rows' odds.
func test_board_has_tactic_cycle_row() -> void:
	var gs := _start()
	gs.player.combat_tactic = "steady"
	var options: Array[Dictionary] = _board().get_options()
	var cycle := _find(options, "Tactic:")
	assert_false(cycle.is_empty(), "tactic row present")
	assert_true(cycle.has("cycle"))
	var before: Array = []
	for o: Dictionary in options:
		if o.has("chance"):
			before.append(float(o["chance"]))
	assert_false(before.is_empty())
	(cycle["cycle"] as Callable).call()
	assert_eq(gs.player.combat_tactic, "press")
	var after: Array = []
	for o: Dictionary in _board().get_options():
		if o.has("chance"):
			after.append(float(o["chance"]))
	assert_eq(after.size(), before.size())
	gs.player.combat_tactic = "steady"


## Review of WU-857: the tactic row's odds are those of the top-listed hunt (the rows are sorted by chance).
func test_board_tactic_row_rates_the_top_hunt() -> void:
	var gs := _start()
	gs.player.combat_tactic = "steady"
	var options: Array[Dictionary] = _board().get_options()
	var cycle := _find(options, "Tactic:")
	assert_false(cycle.is_empty(), "tactic row present")
	var top: Dictionary = {}
	for o: Dictionary in options:
		if o.has("chance"):
			top = o
			break
	assert_false(top.is_empty())
	assert_true(String(cycle["label"]).contains("odds %d in 100" % roundi(float(top["chance"]) * 100.0)), String(cycle["label"]))
