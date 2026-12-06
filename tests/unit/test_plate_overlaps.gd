extends TestCase
## WU-711: in all six regions after the WU-703 placement pass, with the long "Name (Role)" plates, no drawn
## person plate sits on another plate, on a place label, or on another person's body.

const REGIONS := ["qingshi_village", "withered_bone_marsh", "azure_peak", "misty_forest", "myriad_peaks_ridge", "fallen_star_market"]
const MIN_ALPHA := 0.35


func _overlaps(region: String) -> Array[String]:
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
				out.append("%s: plate '%s' x plate '%s'" % [region, a.label_text(), plates[j].label_text()])
		for o in others:
			if ar.intersects(o.drawn_label_rect(view).grow(Interactable.PLATE_PAD)):
				out.append("%s: plate '%s' x label '%s'" % [region, a.label_text(), o.label_text()])
		for p in people:  # the face and body; a plate grazing the hat is fine (own_face_shift's rule)
			var body := Interactable.person_figure_rect(p)
			var core := Rect2(body.position + Vector2(0, 11.0), body.size - Vector2(0, 11.0))
			if p != a and ar.intersects(core):
				out.append("%s: plate '%s' over the body of '%s'" % [region, a.label_text(), p.display_name])
	world.queue_free()
	gs.end_session()
	return out


func test_no_plate_overlaps_in_any_region() -> void:
	var all: Array[String] = []
	for region: String in REGIONS:
		all.append_array(await _overlaps(region))
	assert_true(all.is_empty(), "plate overlaps: %s" % ["; ".join(all)])
