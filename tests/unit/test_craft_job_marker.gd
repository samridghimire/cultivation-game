extends TestCase
## WU-876: a deed giver with craft work for the player shows the craft's icon over the head and in the menu row.


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _giver() -> Node:
	var g: Node = load("res://src/world/interactables/deed_giver.gd").new()
	g.deed_context = "headman"
	g.display_name = "Headman Zhou"
	g.size = Vector2(30, 30)
	_root().add_child(g)
	return g


func test_marker_follows_profession_and_cooldown() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Healer", gs.data, seeded_rng())
	gs.start_session(c)
	var g := _giver()
	g.refresh_craft_marker()
	assert_false(g.craft_marker_shown(), "a non-Doctor sees no marker")
	c.professions["doctor"] = {"rank": 0, "xp": 0}
	g.refresh_craft_marker()
	assert_true(g.craft_marker_shown(), "a rank-0 Doctor sees the marker")
	assert_eq(g.craft_job_profession(), "doctor")
	for deed in gs.data.deeds.values():
		if String(deed.get("context", "")) == "headman" and Deeds.cooldown_left(c, deed, 0) == 0 and deed.get("requires", {}).has("profession"):
			c.deed_days[String(deed["id"])] = GameClock.total_days
	g.refresh_craft_marker()
	assert_false(g.craft_marker_shown(), "no marker while the calls are on cooldown")
	g.queue_free()
	gs.end_session()


func test_menu_row_leads_with_craft_and_icon() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Healer", gs.data, seeded_rng())
	c.professions["doctor"] = {"rank": 0, "xp": 0}
	gs.start_session(c)
	var g := _giver()
	var found := false
	for o: Dictionary in g.get_options():
		if String(o["label"]).begins_with("Doctor: "):
			found = true
			assert_true(o.get("icon") is Texture2D, "the row carries the craft icon")
	assert_true(found, "a Doctor row exists")
	g.queue_free()
	gs.end_session()


func test_every_profession_icon_item_exists() -> void:
	var gs: Node = _root().get_node("GameState")
	for def: ProfessionDef in gs.data.professions.values():
		assert_true(def.icon_item != "" and gs.data.items.has(def.icon_item), def.id)


## GFX-573: the craft icon is drawn at least 16x16 and the rim is the craft colour.
func test_craft_bubble_icon_is_16_px() -> void:
	var r := EmoteBubble.craft_icon_rect()
	assert_true(r.size.x >= 16.0 and r.size.y >= 16.0, "icon rect %s" % r.size)
	assert_true(UIStyle.CATEGORY_COLORS.has("craft"))
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Healer", gs.data, seeded_rng())
	c.professions["doctor"] = {"rank": 0, "xp": 0}
	gs.start_session(c)
	var g := _giver()
	g.refresh_craft_marker()
	var b: EmoteBubble = null
	for ch in g.get_children():
		if ch is EmoteBubble:
			b = ch
	assert_true(b != null and b.icon != null and b.icon.get_size().x > 0.0)
	g.queue_free()
	gs.end_session()
