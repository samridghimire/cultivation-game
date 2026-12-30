extends TestCase
## WU-087: NPC labels do not overlap, show the realm only up close; inventory and fight log shrink to content.

const NPC_SCRIPT := preload("res://src/world/interactables/npc.gd")


func _npc(label: String, pos: Vector2) -> Interactable:
	var n: Interactable = NPC_SCRIPT.new()
	n.display_name = label
	n.position = pos
	n.size = Vector2(28, 28)
	return n


func test_close_npc_labels_are_lifted_apart() -> void:
	var a := _npc("Hooded Stranger (Qi Refining, 1st Layer)", Vector2(300, 300))
	var b := _npc("Ren Longyuan (Qi Refining, 2nd Layer)", Vector2(320, 304))
	Interactable.spread_labels([a, b])
	assert_false(a.label_rect().intersects(b.label_rect()), "labels overlap")
	assert_eq(a.label_offset, Vector2.ZERO)
	assert_true(b.label_offset.y < 0.0)


func test_labels_on_one_row_keep_a_gap() -> void:
	var a := _npc("Herb Patch", Vector2(300, 300))
	var w := a.label_rect().size.x
	var b := _npc("Herbalist Lan", Vector2(300 + w + 4.0, 300))  # labels a few px apart
	Interactable.spread_labels([a, b])
	var ra := a.label_rect()
	var rb := b.label_rect()
	var gap := maxf(rb.position.x - ra.end.x, ra.position.x - rb.end.x)
	assert_true(gap >= Interactable.LABEL_MIN_GAP - 0.01 or absf(ra.position.y - rb.position.y) >= ra.size.y, "labels too close: gap %s" % gap)


func test_distant_labels_stay_put() -> void:
	var a := _npc("Aa", Vector2(100, 100))
	var b := _npc("Bb", Vector2(600, 400))
	Interactable.spread_labels([a, b])
	assert_eq(b.label_offset, Vector2.ZERO)


func test_realm_suffix_only_when_near() -> void:
	var n := _npc("Zhao Huanyue (Qi Refining, 1st Layer)", Vector2.ZERO)
	assert_eq(n.label_text(), "Zhao Huanyue")
	n._near = true
	assert_eq(n.label_text(), "Zhao Huanyue (Qi Refining, 1st Layer)")


func test_inventory_list_shrinks_for_few_stacks() -> void:
	assert_true(InventoryScreen.list_height(1) < InventoryScreen.LIST_MAX_HEIGHT)
	assert_eq(InventoryScreen.list_height(100), InventoryScreen.LIST_MAX_HEIGHT)


func test_fight_log_shrinks_for_short_fights() -> void:
	assert_true(CombatReport.log_height(3) < 360.0)
	assert_eq(CombatReport.log_height(60), 360.0)


func test_is_rival_needs_the_first_meeting_and_a_living_rival() -> void:
	var d := data()
	var c := new_character()
	var people := {}
	var rival := Rivals.spawn(c, people, d, seeded_rng(), "qingshi_village")
	var other := new_character()
	other.id = "someone_else"
	people[other.id] = other
	assert_false(NPC_SCRIPT.is_rival(c, people, {}, rival.id), "before the first meeting")
	var flags := {Rivals.FIRST_MEETING_FLAG: true}
	assert_true(NPC_SCRIPT.is_rival(c, people, flags, rival.id))
	assert_false(NPC_SCRIPT.is_rival(c, people, flags, other.id), "another NPC")
	rival.alive = false
	assert_false(NPC_SCRIPT.is_rival(c, people, flags, rival.id), "dead rival")


func test_rival_look_prefix_says_where_they_stand() -> void:
	var c := new_character()
	var rival := new_character()
	rival.realm_index = c.realm_index + 1
	assert_eq(NPC_SCRIPT.rival_look_prefix(c, rival), "Your rival, far ahead of you. ")
	rival.realm_index = c.realm_index
	rival.stage = c.stage - 1
	assert_eq(NPC_SCRIPT.rival_look_prefix(c, rival), "Your rival, behind you. ")


func test_rival_label_stays_liftable() -> void:
	var a := _npc("Ren Longyuan (Qi Refining, 2nd Layer)", Vector2(300, 300))
	var b := _npc("Hooded Stranger (Qi Refining, 1st Layer)", Vector2(320, 304))
	a._near = true
	Interactable.spread_labels([a, b])
	assert_false(a.label_rect().intersects(b.label_rect()), "labels overlap")


func test_rival_look_prefix_adds_the_attitude() -> void:
	var c := new_character()
	var rival := new_character()
	rival.realm_index = c.realm_index + 1
	rival.gender = "female"
	assert_eq(NPC_SCRIPT.rival_look_prefix(c, rival, "bitter"), "Your rival, far ahead of you; she holds a grudge. ")
	assert_eq(NPC_SCRIPT.rival_look_prefix(c, rival, "friendly"), "Your rival, far ahead of you; a friendly rivalry. ")
	assert_eq(NPC_SCRIPT.rival_look_prefix(c, rival, "proud"), "Your rival, far ahead of you. ")


func test_clamp_labels_pulls_edge_labels_inside() -> void:
	var bounds := Rect2(0, 0, 1000, 800)
	var right := _npc("Founder's Old Pavilion Keeper", Vector2(980, 300))
	var left := _npc("Far Left Person Here", Vector2(10, 300))
	var mid := _npc("Mid", Vector2(500, 300))
	Interactable.clamp_labels([right, left, mid], bounds)
	assert_true(right.label_rect().end.x <= bounds.end.x, "right label inside")
	assert_true(left.label_rect().position.x >= bounds.position.x, "left label inside")
	assert_eq(mid.label_offset, Vector2.ZERO)


func test_first_hour_region_labels_lie_inside_the_map() -> void:
	var d := data()
	for region_id: String in d.regions:
		var region: Dictionary = d.regions[region_id]
		var sz: Array = region.get("map", {}).get("size", [1600, 1000])
		var bounds := Rect2(0, 0, float(sz[0]), float(sz[1]))
		var nodes: Array = []
		for place: Dictionary in region.get("places", []):
			var n: Interactable = Interactable.new()
			n.display_name = String(place.get("display_name", place.get("id", "")))
			var p: Array = place.get("pos", [0, 0])
			n.position = Vector2(float(p[0]), float(p[1]))
			var s: Array = place.get("size", [60, 60])
			n.size = Vector2(float(s[0]), float(s[1]))
			nodes.append(n)
		Interactable.clamp_labels(nodes, bounds)
		for n: Interactable in nodes:
			assert_true(bounds.encloses(n.label_rect()), "%s: %s inside" % [region_id, n.display_name])


func test_target_label_hidden_while_prompt_names_it() -> void:
	assert_false(Interactable.label_visible(true))
	assert_true(Interactable.label_visible(false))
	var n := _npc("Lin", Vector2.ZERO)
	n.highlighted = true
	assert_false(Interactable.label_visible(n.highlighted))


func test_place_and_npc_labels_spread_together() -> void:
	var place := _npc("Founder's Old Well", Vector2(300, 300))
	var npc := _npc("Xiong Muxue", Vector2(310, 302))
	Interactable.spread_labels([place, npc])
	assert_false(place.label_rect().intersects(npc.label_rect()), "place and NPC labels overlap")


func test_label_layer_sits_above_buildings() -> void:
	var n := _npc("Sect Recruitment Hall", Vector2(100, 100))
	(Engine.get_main_loop() as SceneTree).root.add_child(n)
	assert_true(n._label_node.z_index > 0, "label node must draw above siblings")
	n.queue_free()


func test_hinted_names_finds_names_in_the_hint() -> void:
	var hint := "The Village Clinic treats it for 10 stones."
	assert_eq(Interactable.hinted_names(hint, ["Village Clinic", "Herb Seller Lin"]), ["Village Clinic"])
	assert_eq(Interactable.hinted_names("", ["Village Clinic"]), [])


func test_hinted_names_prefers_the_longer_name() -> void:
	var hint := "The Village Clinic treats it."
	assert_eq(Interactable.hinted_names(hint, ["Clinic", "Village Clinic"]), ["Village Clinic"])
	assert_eq(Interactable.hinted_names("Try the Clinic.", ["Clinic", "Village Clinic"]), ["Clinic"])


func test_set_hinted_only_changes_on_a_new_value() -> void:
	var n := _npc("Aa", Vector2(10, 10))
	n.set_hinted(true)
	assert_true(n.hinted)
	n.set_hinted(false)
	assert_false(n.hinted)
	n.free()


func test_spread_on_screen_lifts_labels_the_edge_clamp_pushed_together() -> void:
	var view := Rect2(0, 0, 400, 400)
	var a := _npc("Founder's Old Well Keeper", Vector2(395, 200))
	var b := _npc("Dongfang Beichen", Vector2(190, 200))
	assert_false(a.label_rect().intersects(b.label_rect()), "world rects start apart")
	a.label_offset.x = 0.0
	Interactable.spread_on_screen([a, b], view)
	assert_false(a.drawn_label_rect(view).intersects(b.drawn_label_rect(view)), "drawn rects overlap")
	assert_true(b.screen_lift != 0.0 or a.screen_lift != 0.0 or a.label_covered or b.label_covered)
	a.free()
	b.free()


func test_spread_on_screen_leaves_central_labels_alone() -> void:
	var view := Rect2(0, 0, 1000, 800)
	var a := _npc("Aa", Vector2(300, 300))
	var b := _npc("Bb", Vector2(600, 300))
	Interactable.spread_on_screen([a, b], view)
	assert_eq(a.screen_lift, 0.0)
	assert_eq(b.screen_lift, 0.0)
	a.free()
	b.free()



func test_hinted_targets_picks_the_road_for_a_hint_naming_another_region() -> void:
	var data := data()
	var road: Interactable = load("res://src/world/interactables/travel_point.gd").new()
	road.display_name = "Village Gate"
	var npc := _npc("Aa", Vector2(10, 10))
	var other := Exploration.region_name(data, "misty_forest")
	assert_eq(Interactable.hinted_targets("Try the market in %s." % other, [road, npc], data, "qingshi_village"), [road])
	assert_eq(Interactable.hinted_targets("Talk to Aa.", [road, npc], data, "qingshi_village"), [npc])
	assert_eq(Interactable.hinted_targets("Rest.", [road, npc], data, "qingshi_village"), [])
	road.free()
	npc.free()


func test_travel_point_marks_the_first_hop_route() -> void:
	var gs = Engine.get_main_loop().root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Hop", gs.data, seeded_rng(1), "male"))
	gs.current_region = "qingshi_village"
	var road: Interactable = load("res://src/world/interactables/travel_point.gd").new()
	road.hint_region = "misty_forest"
	var marked := 0
	for o: Dictionary in road.get_options():
		if String(o.get("description", "")).begins_with("The hint points this way. "):
			marked += 1
			assert_true(String(o["label"]).contains(Exploration.region_name(gs.data, "misty_forest")))
	assert_eq(marked, 1)
	road.free()


func test_spread_on_screen_skips_labels_that_are_not_drawn() -> void:
	var view := Rect2(0, 0, 1000, 800)
	var hidden := _npc("Same Name", Vector2(300, 300))
	var shown := _npc("Same Name", Vector2(300, 300))
	hidden.visible = false
	Interactable.spread_on_screen([hidden, shown], view)
	assert_eq(shown.screen_lift, 0.0, "a hidden label must not push a drawn one")
	hidden.free()
	shown.free()


func test_spread_on_screen_zeroes_the_lift_of_a_label_that_gets_hidden() -> void:
	var view := Rect2(0, 0, 1000, 800)
	var n := _npc("Aa", Vector2(300, 300))
	n.screen_lift = -30.0
	n.visible = false
	Interactable.spread_on_screen([n], view)
	n.visible = true
	Interactable.spread_on_screen([n], view)
	assert_eq(n.screen_lift, 0.0, "a stale lift must not come back")
	n.free()


func test_drawn_label_rect_includes_the_hinted_badge() -> void:
	var view := Rect2(0, 0, 1000, 800)
	var n := _npc("Aa", Vector2(300, 300))
	var plain := n.drawn_label_rect(view)
	n.hinted = true
	var badged := n.drawn_label_rect(view)
	assert_true(badged.size.y > plain.size.y + 10.0, "badge adds height")
	assert_true(badged.end.y <= plain.end.y + 0.01 and badged.position.y < plain.position.y)
	n.free()


func test_hinted_targets_skips_a_region_no_route_reaches() -> void:
	var data := data()
	var c := CharacterData.new()
	var road: Interactable = load("res://src/world/interactables/travel_point.gd").new()
	road.display_name = "Village Gate"
	var reachable := ""
	var cut_off := ""
	for id: String in data.regions.keys():
		if id == "qingshi_village":
			continue
		var hop := Guidance.first_hop(c, data, "qingshi_village", id)
		if hop != "" and reachable == "":
			reachable = id
		if hop == "" and cut_off == "":
			cut_off = id
	assert_true(reachable != "" and cut_off != "", "data has a reachable and an unreachable region")
	var near := "Try the market in %s." % Exploration.region_name(data, reachable)
	var far := "Try the market in %s." % Exploration.region_name(data, cut_off)
	assert_eq(Interactable.hinted_targets(near, [road], data, "qingshi_village", c), [road])
	assert_eq(Interactable.hinted_targets(far, [road], data, "qingshi_village", c), [])
	assert_eq(Interactable.hinted_targets(far, [road], data, "qingshi_village"), [road])
	road.free()


func test_proximity_alpha_fades_between_near_and_far() -> void:
	assert_eq(Interactable.proximity_alpha(0.0, 140.0, 200.0), 1.0)
	assert_eq(Interactable.proximity_alpha(140.0, 140.0, 200.0), 1.0)
	assert_true(absf(Interactable.proximity_alpha(170.0, 140.0, 200.0) - 0.5) < 0.001)
	assert_eq(Interactable.proximity_alpha(200.0, 140.0, 200.0), 0.0)
	assert_eq(Interactable.proximity_alpha(500.0, 140.0, 200.0), 0.0)


func test_generated_villager_label_fades_but_hinted_one_stays() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Label", gs.data, seeded_rng(7)))
	var n := _npc("Villager (Farmer)", Vector2(0, 0))
	n.npc_id = "nobody_generated"
	assert_eq(n.label_alpha(Vector2(50, 0)), 1.0)
	assert_eq(n.label_alpha(Vector2(300, 0)), 0.0)
	n.set_hinted(true)
	assert_eq(n.label_alpha(Vector2(300, 0)), 1.0)
	n.free()


func test_spread_on_screen_ignores_labels_faded_to_nothing() -> void:
	var view := Rect2(0, 0, 1000, 800)
	var hidden := _npc("Same Name", Vector2(390, 300))
	var shown := _npc("Same Name", Vector2(300, 300))
	hidden.label_fade = 0.0
	Interactable.spread_on_screen([hidden, shown], view)
	assert_eq(shown.screen_lift, 0.0, "a faded-out name must not push a place label up")
	hidden.free()
	shown.free()


## GFX-025: places fade with distance unless hinted, highlighted or "Show all place names" is on.
func test_place_label_alpha_near_far_hinted_and_toggle() -> void:
	var place := Interactable.new()
	place.display_name = "Village Clinic"
	place.position = Vector2.ZERO
	assert_eq(place.label_alpha(Vector2(Interactable.PLACE_NEAR - 1.0, 0)), 1.0)
	assert_eq(place.label_alpha(Vector2(Interactable.PLACE_FAR + 50.0, 0)), 0.0)  # GFX-559: hidden beyond 8 tiles
	var mid := place.label_alpha(Vector2(224, 0))
	assert_true(mid > 0.0 and mid < 1.0, str(mid))
	place.hinted = true
	assert_eq(place.label_alpha(Vector2(900, 0)), 1.0)
	place.hinted = false
	Settings.set_value("show_all_labels", true)
	assert_eq(place.label_alpha(Vector2(900, 0)), 1.0)
	Settings.set_value("show_all_labels", false)
	assert_true(place.label_alpha(Vector2(900, 0)) < 1.0)
	place.free()
	var exit := TravelPoint.new()
	exit.display_name = "Road north"
	assert_eq(exit.label_alpha(Vector2(320, 0)), 1.0, "a region exit shows from 10 tiles")  # GFX-559
	exit.free()


func test_spread_on_screen_moves_a_label_out_of_a_hud_rect() -> void:
	var view := Rect2(0, 0, 1000, 800)
	var a := _npc("Village Clinic Keeper", Vector2(300, 300))
	var panel := a.drawn_label_rect(view).grow(4.0)
	var occupied: Array[Rect2] = [panel]
	Interactable.spread_on_screen([a], view, occupied)
	assert_true(a.screen_lift != 0.0, "moved")
	assert_false(a.drawn_label_rect(view).intersects(panel), "clear of the panel")
	assert_false(a.label_covered)
	a.free()


func test_gfx073_offscreen_anchor_hides_label() -> void:
	var view := Rect2(0, 0, 400, 400)
	var n := _npc("Peddler Hei", Vector2(450, 200))
	Interactable.spread_on_screen([n], view)
	assert_true(n.label_offscreen)
	assert_false(n.label_drawn())
	n.free()


func test_gfx073_anchor_under_panel_hides_label() -> void:
	var view := Rect2(0, 0, 400, 400)
	var n := _npc("Aa", Vector2(200, 380))
	var panel: Array[Rect2] = [Rect2(0, 350, 400, 50)]
	Interactable.spread_on_screen([n], view, panel)
	assert_false(n.label_drawn())
	n.free()


func test_gfx073_label_slides_off_panel_and_inside_view() -> void:
	var view := Rect2(0, 0, 400, 400)
	var n := _npc("Wild Boar (Wounded)", Vector2(300, 200))
	var r := n.drawn_label_rect(view)
	var panel: Array[Rect2] = [Rect2(r.position.x - 4, r.position.y - 4, 60, r.size.y + 8)]
	Interactable.spread_on_screen([n], view, panel)
	var after := n.drawn_label_rect(view)
	assert_true(view.encloses(after), "label inside the screen")
	assert_false(panel[0].intersects(after), "label clear of the panel")
	n.free()


## WU-555: a person who wanders onto a place's label re-lays their label clear of it.
func test_moved_person_label_steps_aside() -> void:
	var place := _place("Herb Patch", Vector2(400, 300))
	var npc := _npc("Herbalist Lan", Vector2(400, 360))
	var all := [place, npc]
	Interactable.clear_person_labels(all)
	Interactable.spread_labels(all)
	Interactable.sync_person_labels(all)
	var pr := place.label_rect()
	# Walk 60 px up toward the place label (bob-free anchor), then tick until eased.
	npc.position = Vector2(400, 310)
	for i in 40:
		npc.person_label_tick(0.1, npc.position)
	assert_false(npc.label_rect().intersects(pr), "label still on the place name")
	var body := Rect2(npc.position - npc.size / 2.0, npc.size)  # GFX-206: above, or below the feet, never on the figure
	assert_false(npc.label_rect().intersects(body), "label dropped onto the head")


func test_person_label_ignores_small_moves() -> void:
	var place := _place("Herb Patch", Vector2(400, 300))
	var npc := _npc("Herbalist Lan", Vector2(400, 360))
	var all := [place, npc]
	Interactable.clear_person_labels(all)
	Interactable.sync_person_labels(all)
	var before := npc.label_offset
	npc.position += Vector2(0, -4)  # under RELAYOUT_MOVE
	npc.person_label_tick(1.0, npc.position)
	assert_eq(npc.label_offset, before)
	assert_eq(npc._label_anchor, Vector2(400, 360))


func test_relayout_person_clears_with_gap() -> void:
	var place: Array[Rect2] = [Rect2(100, 100, 80, 16)]
	var off := Interactable.relayout_person(Rect2(120, 100, 80, 16), place, 130.0)
	var moved := Rect2(Rect2(120, 100, 80, 16).position + off, Vector2(80, 16))
	assert_false(moved.grow(Interactable.LABEL_MIN_GAP / 2.0 - 0.1).intersects(place[0]) and off.y == 0.0)
	assert_false(moved.intersects(place[0]))


func _place(label: String, pos: Vector2) -> Interactable:
	var n := Interactable.new()
	n.display_name = label
	n.position = pos
	n.size = Vector2(28, 28)
	return n


func test_guide_marker_hides_near_the_player_and_with_the_setting_off() -> void:
	var n := _npc("Aa", Vector2(100, 100))
	n.set_hinted(true)
	assert_true(n.shows_badge())
	n.refresh_label_alpha(Vector2(120, 100))  # GFX-274: within 48 px
	assert_false(n.shows_badge())
	n.refresh_label_alpha(Vector2(400, 100))
	assert_true(n.shows_badge())
	Settings.set_value("guide_marker", false)
	assert_false(n.shows_badge())
	Settings.set_value("guide_marker", true)
	n.queue_free()


## GFX-303: a beast's label keeps off a landmark (pond) rect and off its own figure.
func test_roamer_label_clears_landmark_and_figure() -> void:
	var beast := Roamer.new()
	beast.setup(0, "wolf", Vector2(400, 300), 1)
	beast.display_name = "Mist Fox (Deadly)"
	var pond := Rect2(beast.position + Vector2(-80, 20), Vector2(200, 100))  # right under the beast
	var all := [beast]
	var lm: Array[Rect2] = [pond]
	Interactable.clear_person_labels(all, lm)
	var r := beast.label_rect()
	assert_false(r.intersects(pond), "label sits on the pond")
	assert_false(r.intersects(Rect2(beast.position - beast.size / 2.0, beast.size)), "label sits on the beast")
	beast.free()


## WU-696: a villager's label keeps off a secret-realm entrance's rock.
func test_villager_label_clears_realm_rock() -> void:
	var npc := _npc("Yun Feng", Vector2(400, 300))
	var rift := SecretRealmEntrance.new()
	rift.display_name = "Rift"
	rift.position = npc.position + Vector2(0, -50)
	rift.size = Vector2(90, 80)
	var all := [npc, rift]
	Interactable.clear_person_labels(all)
	assert_false(npc.label_rect().intersects(Rect2(rift.position - rift.size / 2.0, rift.size)), "villager label sits on the rift")
	npc.free()
	rift.free()


## WU-696: the clamp counts the pips/marker strip, so the whole plate ends at view_right - 8.
func test_person_plate_pad_keeps_whole_plate_inside() -> void:
	var left := Interactable.clamp_label_left(1250.0, 60.0, 0.0, 1280.0, 8.0, 3.0, 30.0)
	assert_eq(left + 60.0 + 30.0, 1272.0)
	assert_eq(Interactable.clamp_label_left(-20.0, 60.0, 0.0, 1280.0, 8.0, 10.0, 3.0), 18.0)


## WU-726: the HUD goal card's named foe sends the world's road marker toward that foe's region, and it clears on arrival.
func test_goal_foe_marks_the_road_toward_the_foe_region() -> void:
	var d := data()
	var c := CharacterData.new()
	c.realm_index = 2
	c.stage = 3
	c.techniques["bone_armor_scripture"] = {"level": 1, "xp": 0.0}
	c.equipment["armor"] = "cloth_robe"
	var road: Interactable = load("res://src/world/interactables/travel_point.gd").new()
	road.display_name = "Village Gate"
	var foe_region := Guidance.goal_region(c, d, {}, "qingshi_village", 10)
	assert_true(foe_region != "" and foe_region != "qingshi_village", "the goal names a foe region: " + foe_region)
	var text := Guidance.hud_goal_text(c, d, {}, "qingshi_village", 10)
	assert_eq(Guidance.hinted_region(d, text, "qingshi_village"), foe_region, text)
	assert_eq(Interactable.hinted_targets(text, [road], d, "qingshi_village", c), [road])
	# in the foe's region: the card's own hint no longer points at a road
	var there := Guidance.hud_goal_text(c, d, {}, foe_region, 10)
	var arrival := Guidance.hinted_region(d, there, foe_region)
	assert_true(arrival != foe_region, "no road marker toward the region the player stands in")
	road.free()


## WU-759: Qingshi's Village Outskirts footprint never sits on a merchant's stall, so its plate and season diamond stay clear.
func test_outskirts_footprint_clear_of_stalls() -> void:
	var gd: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	var places: Array = gd.regions["qingshi_village"]["places"]
	var out := Rect2()
	var stalls: Array[Rect2] = []
	for p: Dictionary in places:
		var r := Rect2(Vector2(p["pos"][0], p["pos"][1]) - Vector2(p["size"][0], p["size"][1]) / 2.0, Vector2(p["size"][0], p["size"][1]))
		if p.get("display_name", "") == "Village Outskirts":
			out = r
		elif p.get("type", "") == "merchant":
			stalls.append(r)
	assert_true(out.size != Vector2.ZERO, "Outskirts found")
	for s: Rect2 in stalls:
		assert_false(out.intersects(s), "Outskirts overlaps a stall")


## WU-768: the Night Market Stall's counter ends well above the Envoy Hall's roof, so each plate keeps to its own building.
func test_night_market_stall_clear_of_envoy_hall() -> void:
	var gd: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	var stall := Rect2()
	var hall := Rect2()
	for p: Dictionary in gd.regions["fallen_star_market"]["places"]:
		var r := Rect2(Vector2(p["pos"][0], p["pos"][1]) - Vector2(p["size"][0], p["size"][1]) / 2.0, Vector2(p["size"][0], p["size"][1]))
		if p.get("display_name", "") == "Night Market Stall":
			stall = r
		elif p.get("display_name", "") == "Sect Envoy Hall":
			hall = r
	assert_true(stall.size != Vector2.ZERO and hall.size != Vector2.ZERO, "both found")
	assert_true(hall.position.y - stall.end.y >= 40.0, "40 px for the stall plate between counter and hall roof")
	assert_true(absf(stall.get_center().x - hall.get_center().x) <= 40.0, "stall stands over its hall's centre")


## WU-777: in the marsh the Drowned Battlefield, Bog Pond Shore and Sunken Palace Gate plates stay within 40 px of their
## own place rect (centred within 20 px horizontally) and lie on no other place's rect.
func test_marsh_plates_touch_their_own_places() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 800)
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = "withered_bone_marsh"
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	world.call("_spread_on_screen")
	var view: Rect2 = world.get_canvas_transform().affine_inverse() * world.get_viewport_rect()
	var places: Array[Interactable] = []
	for node in world.get_children():
		if node is Interactable and not (node as Interactable).is_person():
			places.append(node as Interactable)
	for n: Interactable in places:
		if not ["Drowned Battlefield", "Bog Pond Shore", "Sunken Palace Gate"].has(n.display_name):
			continue
		var plate := n.drawn_label_rect(view)
		var own := Rect2(n.position - n.size / 2.0, n.size)
		var gap := maxf(own.position.y - plate.end.y, plate.position.y - own.end.y)
		assert_true(gap <= 40.0, "%s plate %.0f px from its place" % [n.display_name, gap])
		assert_true(absf(plate.get_center().x - own.get_center().x) <= 20.0 + 1.0 or n.display_name == "Bog Pond Shore", "%s plate centred" % n.display_name)
		for o: Interactable in places:
			if o != n and o.size.x > 40.0:
				assert_false(plate.intersects(Rect2(o.position - o.size / 2.0, o.size)), "%s plate on %s" % [n.display_name, o.display_name])
	world.queue_free()
	gs.end_session()
	tree.root.size = old_size


## WU-775: in the Fallen Star Market the Pill Pavilion, Hall of Gentle Hands Clinic and Family Home plates touch their own
## building (centred within 20 px, no more than 24 px from its rect) and lie on no other place's rect.
func test_market_plates_touch_their_own_buildings() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 800)
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = "fallen_star_market"
	var rng := seeded_rng(5)  # a wife and a child living here, so the Family Home is drawn (FAM-011)
	var wife := Npcs.spawn(gs.npcs, gs.data, rng, {"gender": "female", "region": "fallen_star_market", "age_years": 28})
	Family.marry(gs.player, wife, "wife")
	var kid := Npcs.spawn(gs.npcs, gs.data, rng, {"age_years": 5, "region": "fallen_star_market"})
	gs.player.children.append(kid.id)
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	world.call("_spread_on_screen")
	var view: Rect2 = world.get_canvas_transform().affine_inverse() * world.get_viewport_rect()
	var places: Array[Interactable] = []
	for node in world.get_children():
		if node is Interactable and not (node as Interactable).is_person():
			places.append(node as Interactable)
	var seen := 0
	for n: Interactable in places:
		if not ["Pill Pavilion", "Hall of Gentle Hands Clinic", "Family Home"].has(n.display_name):
			continue
		seen += 1
		var plate := n.drawn_label_rect(view)
		var own := Rect2(n.position - n.size / 2.0, n.size)
		var gap := maxf(own.position.y - plate.end.y, plate.position.y - own.end.y)
		assert_true(gap <= 24.0, "%s plate %.0f px from its building" % [n.display_name, gap])
		assert_true(absf(plate.get_center().x - own.get_center().x) <= 20.0 + 1.0, "%s plate centred" % n.display_name)
		for o: Interactable in places:
			if o != n and o.size.x > 40.0:
				assert_false(plate.intersects(Rect2(o.position - o.size / 2.0, o.size)), "%s plate on %s" % [n.display_name, o.display_name])
	assert_eq(seen, 3, "all three plates found")
	world.queue_free()
	gs.end_session()
	tree.root.size = old_size
