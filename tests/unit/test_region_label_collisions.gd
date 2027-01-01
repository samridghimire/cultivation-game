extends TestCase
## GFX-202: on day 0 at 1280x800, no two visible name labels of a starting region intersect.

const REGIONS := ["qingshi_village", "withered_bone_marsh", "azure_peak", "misty_forest", "myriad_peaks_ridge", "fallen_star_market"]
const MIN_ALPHA := 0.35  ## faded labels (covered/far) may touch


func _collisions(region: String) -> Array[String]:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = region
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	world.call("_spread_on_screen")
	var view: Rect2 = world.get_canvas_transform().affine_inverse() * world.get_viewport_rect()
	var items: Array = []
	for node in world.get_children():
		if node is Interactable:
			var n := node as Interactable
			if not n.label_drawn() or n.label_covered:
				continue
			if float(n.get("label_fade")) < MIN_ALPHA:
				continue
			var r := n.drawn_label_rect(view).grow(Interactable.PLATE_PAD)
			if view.intersects(r):
				items.append([n.label_text(), r])
	var out: Array[String] = []
	for i in items.size():
		for j in range(i + 1, items.size()):
			if (items[i][1] as Rect2).intersects(items[j][1]):
				out.append("%s: '%s' x '%s'" % [region, items[i][0], items[j][0]])
	world.queue_free()
	gs.end_session()
	return out


func test_no_label_collisions_in_starting_regions() -> void:
	var all: Array[String] = []
	for region: String in REGIONS:
		all.append_array(await _collisions(region))
	assert_true(all.is_empty(), "label collisions: %s" % ["; ".join(all)])


## GFX-206: a named villager's label stays within 24 px (vertically) of their sprite, above or below.
func _named_label_gaps(region: String, npc: String) -> Array:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = region
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	var out: Array = []
	for node in world.get_children():
		if node is Interactable and node.get("npc_id") == npc:
			var n := node as Interactable
			var body := Rect2(n.position - n.size / 2.0, n.size)
			var r := n.label_rect()
			out.append(maxf(body.position.y - r.end.y, r.position.y - body.end.y))
	world.queue_free()
	gs.end_session()
	return out


func test_elder_mo_label_hugs_him() -> void:
	var gaps := await _named_label_gaps("qingshi_village", "elder_mo")
	for g: float in gaps:
		assert_true(g <= 24.0, "Elder Mo's label is %s px from him" % g)


## GFX-244: a place's name label stays off other places' sprites (Blossom Crack vs the Workshop, Ma vs the bounty board).
func _label_hits_sprite(region: String, label_of: String, sprite_of: String) -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = region
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	world.call("_spread_on_screen")
	var label: Rect2
	var body: Rect2
	for node in world.get_children():
		if node is Interactable:
			var n := node as Interactable
			if n.display_name.begins_with(label_of):
				label = n.label_rect()
			if n.display_name.begins_with(sprite_of):
				body = Rect2(n.position - n.size / 2.0, n.size)
	world.queue_free()
	gs.end_session()
	return label.intersects(body)


func test_blossom_crack_label_clears_the_workshop() -> void:
	assert_false(await _label_hits_sprite("qingshi_village", "Blossom Crack", "Village Workshop"))


func test_hunter_ma_label_clears_the_bounty_board() -> void:
	assert_false(await _label_hits_sprite("qingshi_village", "Hunter Ma", "Hunters' Bounty Board"))


## GFX-247: a named villager's plate clears every other sprite and plate in their region (Lin at the Azure hall, Gui on the marsh isle).
func _plate_hits(region: String, who: String) -> Array[String]:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = region
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	world.call("_spread_on_screen")
	var me: Interactable
	for node in world.get_children():
		if node is Interactable and node.display_name.begins_with(who):
			me = node
	var out: Array[String] = []
	if me != null:
		var plate := me.label_rect()
		for node in world.get_children():
			if node is Interactable and node != me:
				var o := node as Interactable
				if plate.intersects(Rect2(o.position - o.size / 2.0, o.size)):
					out.append("sprite of " + o.display_name)
				if o.label_drawn() and plate.intersects(o.label_rect()):
					out.append("plate of " + o.display_name)
	else:
		out.append("%s not found" % who)
	world.queue_free()
	gs.end_session()
	return out


func test_patriarch_lin_plate_is_clear() -> void:
	var hits := await _plate_hits("azure_peak", "Patriarch Lin")
	assert_true(hits.is_empty(), "Lin's plate hits %s" % [hits])


func test_old_monster_gui_plate_is_clear() -> void:
	var hits := await _plate_hits("withered_bone_marsh", "Old Monster Gui")
	assert_true(hits.is_empty(), "Gui's plate hits %s" % [hits])


## GFX-247: an open recruitment hall (no `sect` key) drills the one sect whose home region it stands in.
func test_drill_sect_for_a_hall_without_a_sect_key() -> void:
	var d := data()
	var hall := {"type": "sect_hall"}
	assert_eq(SectCourt.drill_sect_id(hall, "fallen_star_market", d.sects), "myriad_treasure_pavilion")
	assert_eq(SectCourt.drill_sect_id(hall, "qingshi_village", d.sects), "")
	assert_eq(SectCourt.drill_sect_id({"type": "sect_hall", "sect": "blood_lotus_sect"}, "x", d.sects), "blood_lotus_sect")
	assert_eq(SectCourt.drill_sect_id({"type": "shop"}, "fallen_star_market", d.sects), "")
	var twin: SectDef = d.sects["azure_cloud_sect"]
	var rival := SectDef.new()
	rival.home_region = twin.home_region
	var two := {"a": twin, "b": rival}
	assert_eq(SectCourt.drill_sect_id(hall, twin.home_region, two), "", "two sects claim one region")


## GFX-570: two people who end up side by side after a time skip or respawn never wear overlapping plates.
func test_people_plates_never_overlap_after_they_move_together() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = "qingshi_village"
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	var folk: Array[Interactable] = []
	for node in world.get_children():
		if node is Interactable and (node as Interactable).is_person() and (node as Interactable).get("npc_id") != null:
			folk.append(node as Interactable)
	assert_true(folk.size() >= 3, "Qingshi has people")
	var base := folk[0].position
	for k in 3:  # three people stand within a few px of each other
		folk[k].position = base + Vector2(8.0 * k, 0.0)
		folk[k].set("home", folk[k].position)
	world.call("_spread_on_screen")
	var view: Rect2 = world.get_canvas_transform().affine_inverse() * world.get_viewport_rect()
	var rects: Array[Rect2] = []
	for n: Interactable in folk:
		if n.visible and n.label_drawn() and not n.label_covered and view.intersects(n.drawn_label_rect(view)):
			rects.append(n.drawn_label_rect(view))
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			assert_false(rects[i].intersects(rects[j]), "person plates %d and %d overlap" % [i, j])
	world.queue_free()
	gs.end_session()


## GFX-571: in the busiest region, no two shown plates overlap and no person's plate sits on a building sprite.
func test_market_person_plates_clear_of_each_other_and_buildings() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	gs.current_region = "fallen_star_market"
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	world.call("_spread_on_screen")
	var view: Rect2 = world.get_canvas_transform().affine_inverse() * world.get_viewport_rect()
	var shown: Array[Interactable] = []
	var places: Array[Interactable] = []
	for node in world.get_children():
		if node is Interactable:
			var n := node as Interactable
			if n.is_person():
				if n.visible and n.label_drawn() and not n.label_covered and view.intersects(n.drawn_label_rect(view)):
					shown.append(n)
			elif Interactable.sprite_rect(n).size != Vector2.ZERO:
				places.append(n)
	var bad: Array[String] = []
	for i in shown.size():
		var r := shown[i].drawn_label_rect(view)
		for j in range(i + 1, shown.size()):
			if r.grow(Interactable.PLATE_PAD).intersects(shown[j].drawn_label_rect(view).grow(Interactable.PLATE_PAD)):
				bad.append("'%s' x '%s'" % [shown[i].label_text(), shown[j].label_text()])
		for p in places:
			if r.intersects(Interactable.sprite_rect(p)):
				bad.append("'%s' on %s" % [shown[i].label_text(), p.label_text()])
	world.queue_free()
	gs.end_session()
	assert_true(bad.is_empty(), "market plates: %s" % "; ".join(bad))
