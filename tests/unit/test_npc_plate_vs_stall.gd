extends TestCase
## WU-803: no NPC name plate overlaps a stall's art (counter and awning) in any starting region.

const REGIONS := ["qingshi_village", "withered_bone_marsh", "azure_peak", "misty_forest", "myriad_peaks_ridge", "fallen_star_market"]


func _offenders(region: String) -> Array[String]:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = region
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	Interactable.labels_dimmed = false  # WU-828: the opening dream hides plates; this checks the layout after it closes
	world.call("_spread_on_screen")
	var view := Rect2(-100000, -100000, 200000, 200000)  # every plate, wherever the camera is
	var nodes: Array = world.get_children().filter(func(n: Node) -> bool: return n is Interactable)
	var folk: Array = nodes.filter(func(n: Node) -> bool: return n.is_person() and n.label_drawn_ignoring_target())
	for n: Interactable in folk:
		n.screen_lift = 0.0
		n.screen_shift_x = 0.0
		n.label_offscreen = false
		n.crowd_hidden = false
		n.label_fade = 1.0
	world.call("_declutter_npc_plates", nodes, view)
	if region == "fallen_star_market":
		assert_true(folk.size() > 0 and (world.get("_market_life") as MarketLife).stall_art_rects().size() > 0, "the market has folk and stalls to check")
	var out: Array[String] = []
	var houses: Array[Rect2] = world.call("house_art_rects")
	for n: Interactable in folk:
		var plate := n.drawn_label_rect(view)
		for r: Rect2 in (world.get("_market_life") as MarketLife).stall_art_rects() if world.get("_market_life") != null else []:
			if plate.intersects(r):
				out.append("%s: '%s' on a market stall at %s" % [region, n.label_text(), r.position])
		for pr: Rect2 in (world.call("prop_rects") as Array[Rect2]):  # GFX-517
			if plate.intersects(pr):
				out.append("%s: '%s' on a yard prop at %s" % [region, n.label_text(), pr.position])
		for h: Rect2 in houses:  # WU-804
			if plate.intersects(h):
				out.append("%s: '%s' on a house at %s" % [region, n.label_text(), h.position])
		if region == "misty_forest":  # GFX-514: a plate that could move keeps off every tree crown
			var crowns: Array[Rect2] = world.call("tree_crown_rects")
			assert_true(crowns.size() > 0, "misty forest has tree crowns to check")
			for pr: Rect2 in (world.call("water_rects") as Array[Rect2]):  # GFX-518
				if plate.intersects(pr) and not pr.grow(world.PLATE_POND_NEAR).has_point(n.position):
					out.append("%s: '%s' over a pond at %s" % [region, n.label_text(), pr.position])
		for s: Interactable in nodes:
			if s.is_stall() and s.visible and plate.intersects(LabelFade.stall_rect(s.position, s.size)):
				out.append("%s: '%s' on stall '%s'" % [region, n.label_text(), s.display_name])
	world.queue_free()
	gs.end_session()
	return out


func test_no_npc_plate_on_stall_art() -> void:
	var all: Array[String] = []
	for region: String in REGIONS:
		all.append_array(await _offenders(region))
	print("plate-vs-stall offenders: ", all)
	assert_true(all.is_empty(), "NPC plates on stall art: %s" % ["; ".join(all)])
