extends TestCase
## WU-711: in all six regions after the WU-703 placement pass, with the long "Name (Role)" plates, no drawn
## person plate sits on another plate, on a place label, or on another person's body.

const REGIONS := ["qingshi_village", "withered_bone_marsh", "azure_peak", "misty_forest", "myriad_peaks_ridge", "fallen_star_market"]
const MIN_ALPHA := 0.35


func _overlaps(region: String, day: int = 0) -> Array[String]:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	tree.root.get_node("GameClock").total_days = day
	gs.current_region = region
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	world.call("_spread_on_screen")
	var view: Rect2 = world.get_canvas_transform().affine_inverse() * world.get_viewport_rect()
	var plates: Array[Interactable] = []
	var others: Array[Interactable] = []
	var people: Array[Interactable] = []
	for node in world.get_children():
		if not (node is Interactable):
			continue
		var n := node as Interactable
		if n.is_person():
			people.append(n)
		if not n.label_drawn() or n.label_covered or float(n.get("label_fade")) < MIN_ALPHA:
			continue
		if not view.intersects(n.drawn_label_rect(view)):
			continue
		if n.is_person():
			plates.append(n)
		else:
			others.append(n)
	var out: Array[String] = []
	for i in plates.size():
		var a := plates[i]
		var ar := a.drawn_label_rect(view).grow(Interactable.PLATE_PAD)
		for j in range(i + 1, plates.size()):
			if ar.intersects(plates[j].drawn_label_rect(view).grow(Interactable.PLATE_PAD)):
				out.append("%s d%d: plate '%s' x plate '%s'" % [region, day, a.label_text(), plates[j].label_text()])
		for o in others:
			if ar.intersects(o.drawn_label_rect(view).grow(Interactable.PLATE_PAD)):
				out.append("%s d%d: plate '%s' x label '%s'" % [region, day, a.label_text(), o.label_text()])
		for p in people:  # the face and body; a plate grazing the hat is fine (own_face_shift's rule)
			var body := Interactable.person_figure_rect(p)
			var core := Rect2(body.position + Vector2(0, 11.0), body.size - Vector2(0, 11.0))
			if p != a and ar.intersects(core):
				out.append("%s d%d: plate '%s' over the body of '%s'" % [region, day, a.label_text(), p.display_name])
	world.queue_free()
	gs.end_session()
	return out


func test_no_plate_overlaps_in_any_region() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 800)  # QA-284: the real view; headless windows are 128 px
	var all: Array[String] = []
	for region: String in REGIONS:
		all.append_array(await _overlaps(region))
	tree.root.size = old_size
	assert_true(all.is_empty(), "plate overlaps: %s" % ["; ".join(all)])


## WU-716: no person plate covers more than 25% of a building, stall or place art rect.
func test_plates_stay_off_place_art() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 800)  # QA-284: the real view
	var bad: Array[String] = []
	for region: String in REGIONS:
		gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
		gs.current_region = region
		var world: Node = load("res://src/world/world.tscn").instantiate()
		tree.root.add_child(world)
		for i in 4:
			await tree.process_frame
		world.call("_spread_on_screen")
		var view: Rect2 = world.get_canvas_transform().affine_inverse() * world.get_viewport_rect()
		var arts: Array[Interactable] = []
		for node in world.get_children():
			if node is Interactable and not (node as Interactable).is_person() and (node as Interactable).visible:
				if Interactable.place_art_rect(node).size != Vector2.ZERO:
					arts.append(node)
		for node in world.get_children():
			if not (node is Interactable) or not (node as Interactable).is_person():
				continue
			var n := node as Interactable
			if not n.label_drawn() or n.label_covered or float(n.get("label_fade")) < MIN_ALPHA:
				continue
			var pr := n.drawn_label_rect(view)
			var own := Interactable.person_figure_rect(n)
			for a in arts:
				var ar := Interactable.place_art_rect(a)
				if ar.has_point(own.get_center()):
					continue  # standing at their own stall or inside a place
				var hit := pr.intersection(ar)
				if hit.get_area() > 0.25 * pr.get_area():
					bad.append("%s: '%s' over '%s'" % [region, n.label_text(), a.display_name])
		world.queue_free()
		gs.end_session()
	tree.root.size = old_size
	assert_true(bad.is_empty(), "plates over place art: %s" % ["; ".join(bad)])


## GFX-439: one spawn (region, total_days, character seed): every person whose figure rect meets a drawn place label.
func _people_under_labels(region: String, day: int, seed_n: int) -> Array[String]:
	var tree := Engine.get_main_loop() as SceneTree
	var gs := tree.root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(seed_n)))
	tree.root.get_node("GameClock").total_days = day
	gs.current_region = region
	var world: Node = load("res://src/world/world.tscn").instantiate()
	tree.root.add_child(world)
	for i in 4:
		await tree.process_frame
	world.call("_spread_on_screen")
	var view: Rect2 = world.get_canvas_transform().affine_inverse() * world.get_viewport_rect()
	var labels: Array[Interactable] = []
	for node in world.get_children():
		if node is Interactable and not (node as Interactable).is_person():
			var n := node as Interactable
			if n.label_drawn() and not n.label_covered and float(n.get("label_fade")) >= MIN_ALPHA and view.intersects(n.drawn_label_rect(view)):
				labels.append(n)
	var out: Array[String] = []
	for node in world.get_children():
		if not (node is Interactable) or not (node as Interactable).is_person() or not (node as Interactable).visible:
			continue
		var p := node as Interactable
		var body := Interactable.person_figure_rect(p)
		if not view.intersects(body):
			continue
		for l in labels:
			if l.drawn_label_rect(view).intersects(body):
				out.append("%s day %d seed %d: '%s' under '%s'" % [region, day, seed_n, p.display_name, l.label_text()])
	world.queue_free()
	gs.end_session()
	return out


## GFX-439: on the first day of each season, in every region, for several characters, no person stands under a
## place label. (Headless windows are 128 px, which would make every label count as off screen: use 1280x800.)
func test_no_place_label_over_a_person() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 800)
	var bad: Array[String] = []
	for day in [0, 90, 180, 270]:
		for region: String in REGIONS:
			for seed_n in [1, 2, 3, 4, 5]:
				bad.append_array(await _people_under_labels(region, day, seed_n))
	tree.root.size = old_size
	assert_true(bad.is_empty(), "place labels over people: %s" % ["; ".join(bad)])


## WU-736: Qingshi on days 0-3 of every season: no place label (the pond jetty's included) covers a person.
func test_no_label_over_a_person_in_qingshi_first_days() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 800)
	var bad: Array[String] = []
	for season_start in [0, 90, 180, 270]:
		for d in 4:
			for seed_n in [1, 2, 3]:
				bad.append_array(await _people_under_labels("qingshi_village", season_start + d, seed_n))
	tree.root.size = old_size
	assert_true(bad.is_empty(), "Qingshi labels over people: %s" % ["; ".join(bad)])


## GFX-446: the plate sweep also holds in every season of Qingshi and Azure Peak at 1280x800.
func test_no_plate_overlaps_in_any_season() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 800)
	var all: Array[String] = []
	for day in [0, 90, 180, 270]:
		for region in ["qingshi_village", "azure_peak"]:
			all.append_array(await _overlaps(region, day))
	tree.root.size = old_size
	assert_true(all.is_empty(), "seasonal plate overlaps: %s" % ["; ".join(all)])


func _crowd_npc(label: String, pos: Vector2) -> Interactable:
	var n: Interactable = load("res://src/world/interactables/npc.gd").new()
	n.size = Vector2(28, 28)
	n.position = pos
	n.display_name = label
	return n


## WU-766: people standing shoulder to shoulder leave no clear spot for a plate; no plate shown in full lies on another person's body.
func test_crowded_people_have_no_full_plate_across_a_body() -> void:
	var view := Rect2(0, 0, 1280, 800)
	var nodes: Array = []
	for i in 5:
		nodes.append(_crowd_npc("Villager Number %d" % i, Vector2(600.0 + 26.0 * i, 400.0 + 6.0 * (i % 2))))
	var misses: Array[String] = []
	Interactable.spread_on_screen(nodes, view)
	for a: Interactable in nodes:
		if not a.label_drawn() or a.label_covered:
			continue
		var ar := a.drawn_label_rect(view).grow(Interactable.PLATE_PAD)
		for b: Interactable in nodes:
			if b == a:
				continue
			var body := Interactable.person_figure_rect(b)
			var core := Rect2(body.position + Vector2(0, 11.0), body.size - Vector2(0, 11.0))
			if ar.intersects(core):
				misses.append("plate '%s' lies across the body of '%s'" % [a.display_name, b.display_name])
	for n: Interactable in nodes:
		n.free()  # freed before asserting, so a failure leaks nothing (QA-301)
	for m: String in misses:
		assert_true(false, m)
