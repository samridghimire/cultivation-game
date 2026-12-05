extends TestCase
## WU-421: LabelLayout keeps overlapping labels apart or fades them.

const SCREEN := Rect2(0, 0, 1280, 800)


func _overlap_free(rects: Array[Rect2], res: Array[Dictionary]) -> bool:
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			var a := Rect2(rects[i].position + Vector2(0, res[i]["offset"]), rects[i].size)
			var b := Rect2(rects[j].position + Vector2(0, res[j]["offset"]), rects[j].size)
			if a.intersects(b) and not res[i]["faded"] and not res[j]["faded"]:
				return false
	return true


func test_three_overlapping_rects_end_apart_or_faded() -> void:
	var rects: Array[Rect2] = [Rect2(4, 300, 120, 16), Rect2(4, 302, 140, 16), Rect2(4, 304, 100, 16)]
	var res := LabelLayout.resolve(rects, SCREEN)
	assert_eq(res.size(), 3)
	assert_true(_overlap_free(rects, res))


func test_priority_rect_never_moves() -> void:
	var rects: Array[Rect2] = [Rect2(4, 300, 120, 16), Rect2(4, 300, 120, 16)]
	var res := LabelLayout.resolve(rects, SCREEN)
	assert_eq(res[0]["offset"], 0.0)
	assert_false(res[0]["faded"])
	assert_true(res[1]["offset"] != 0.0 or res[1]["faded"])


func test_lone_rect_is_untouched() -> void:
	var rects: Array[Rect2] = [Rect2(600, 400, 80, 16)]
	var res := LabelLayout.resolve(rects, SCREEN)
	assert_eq(res[0]["offset"], 0.0)
	assert_false(res[0]["faded"])


func test_unresolvable_rect_fades_in_place() -> void:
	var rects: Array[Rect2] = [Rect2(0, 0, 500, 500), Rect2(10, 10, 50, 16)]
	var res := LabelLayout.resolve(rects, SCREEN)
	assert_eq(res[1]["offset"], 0.0)
	assert_true(res[1]["faded"])


func test_blockers_push_a_rect_clear() -> void:
	var rects: Array[Rect2] = [Rect2(10, 100, 80, 16)]
	var block: Array[Rect2] = [Rect2(0, 90, 200, 20)]
	var res := LabelLayout.resolve(rects, SCREEN, block)
	assert_false(res[0]["faded"])
	assert_true(res[0]["offset"] != 0.0)


func test_offsets_three_stacked_rects_apart_and_stable() -> void:
	var rects: Array[Rect2] = [Rect2(4, 300, 120, 16), Rect2(4, 302, 140, 16), Rect2(4, 304, 100, 16)]
	var anchors: Array[Vector2] = [Vector2(60, 330), Vector2(60, 332), Vector2(60, 334)]
	var offs := LabelLayout.offsets(rects, anchors)
	for i in 3:
		for j in range(i + 1, 3):
			var a := Rect2(rects[i].position + offs[i], rects[i].size)
			var b := Rect2(rects[j].position + offs[j], rects[j].size)
			assert_false(a.intersects(b), "labels %d and %d overlap" % [i, j])
	assert_eq(offs[0], Vector2.ZERO)
	assert_eq(LabelLayout.offsets(rects, anchors), offs)


## GFX-071: a great beast's body blocks other labels but not its own.
func test_figure_blocker_moves_other_labels_not_its_own() -> void:
	var figure := Rect2(400, 300, 48, 40)
	var rects: Array[Rect2] = [Rect2(396, 304, 70, 14), Rect2(396, 322, 70, 14)]
	var blockers: Array[Rect2] = [figure]
	var res := LabelLayout.resolve(rects, SCREEN, blockers, {0: 0})
	assert_eq(res[0]["offset"], 0.0, "own label stays")
	assert_false(res[0]["faded"], "own label visible")
	var moved: Rect2 = Rect2(rects[1].position + Vector2(0, float(res[1]["offset"])), rects[1].size)
	assert_true(bool(res[1]["faded"]) or not moved.intersects(figure), "other label leaves the figure or fades")


## WU-475: a 7-label cluster keeps the focus, a place and the nearest villager only.
func test_crowd_keep_cluster_keeps_three() -> void:
	var rects: Array[Rect2] = []
	var prio: Array[int] = []
	for i in 7:
		rects.append(Rect2(400 + i * 15, 300 + (i % 2) * 10, 70, 14))
		prio.append(2)
	prio[5] = 1
	var keep := LabelLayout.crowd_keep(rects, prio, 3)
	assert_eq(keep.count(true), 3)
	assert_true(keep[3], "focus kept")
	assert_true(keep[5], "place kept")
	assert_true(keep[0], "nearest kept")


func test_crowd_keep_spread_set_keeps_all() -> void:
	var rects: Array[Rect2] = []
	var prio: Array[int] = []
	for i in 6:
		rects.append(Rect2(i * 400, 100, 70, 14))
		prio.append(2)
	assert_eq(LabelLayout.crowd_keep(rects, prio, -1).count(true), 6)


func test_blocker_at_bottom_pushes_label_up() -> void:
	var bar := Rect2(0, 740, 1280, 60)
	var blockers: Array[Rect2] = [bar]
	var rects: Array[Rect2] = [Rect2(600, 735, 80, 14)]
	var res := LabelLayout.resolve(rects, SCREEN, blockers)
	var moved := Rect2(rects[0].position + Vector2(0, float(res[0]["offset"])), rects[0].size)
	assert_false(moved.intersects(bar))
	assert_true(float(res[0]["offset"]) < 0.0)


func test_label_moves_below_a_building_it_would_sit_on() -> void:
	var rects: Array[Rect2] = [Rect2(100, 100, 80, 16)]
	var roof := Rect2(90, 60, 100, 50)
	var out := LabelLayout.resolve(rects, Rect2(0, 0, 1280, 800), [], {}, {0: [roof]})
	assert_gt(float(out[0]["offset"]), 0.0, "moved down, not up")
	assert_false(bool(out[0]["faded"]))
	var free := LabelLayout.resolve(rects, Rect2(0, 0, 1280, 800), [], {}, {0: [Rect2(600, 600, 50, 50)]})
	assert_eq(float(free[0]["offset"]), 0.0)


func test_place_label_pushed_by_hud_never_lands_on_own_art() -> void:  # WU-562
	var label := Rect2(100, 100, 80, 16)
	var own_art := Rect2(110, 118, 70, 60)  # just below the label
	var hud: Array[Rect2] = [Rect2(80, 90, 120, 20)]  # covers the label, nudging down is the first try
	var out := LabelLayout.resolve([label] as Array[Rect2], Rect2(0, 0, 1280, 800), hud, {}, {0: [own_art]})
	var moved := Rect2(label.position + Vector2(0, float(out[0]["offset"])), label.size)
	assert_false(moved.intersects(own_art), "label stays off its own art")


## WU-511: a person's label that meets a place label drops below their feet, else slides sideways.
func test_person_offset_clear_label_stays() -> void:
	var places: Array[Rect2] = [Rect2(500, 500, 100, 20)]
	assert_eq(LabelLayout.person_offset(Rect2(0, 0, 80, 20), 100.0, places), Vector2.ZERO)


func test_person_offset_lift_is_capped() -> void:  # GFX-206
	var places: Array[Rect2] = [Rect2(90, 40, 100, 30)]  # directly above the head, label under it
	var label := Rect2(100, 70, 80, 20)
	var d := LabelLayout.person_offset(label, 120.0, places)
	assert_true(-d.y <= LabelLayout.PERSON_MAX_LIFT or label.position.y + d.y >= 120.0, "lift %s" % d)
	assert_false(Rect2(label.position + d, label.size).intersects(places[0].grow(2.0)))


func test_person_offset_falls_below_feet() -> void:  # GFX-206
	var places: Array[Rect2] = [Rect2(20, 60, 260, 20)]
	var label := Rect2(100, 70, 80, 20)
	var d := LabelLayout.person_offset(label, 120.0, places)
	assert_true(d.y > 0.0, "below the feet: %s" % d)
	assert_true(label.position.y + d.y >= 122.0 - 0.01)
	assert_false(Rect2(label.position + d, label.size).intersects(places[0].grow(2.0)))


func test_person_offset_boxed_in_gives_zero() -> void:  # GFX-206
	var places: Array[Rect2] = [Rect2(-200, 40, 700, 100)]
	var label := Rect2(100, 70, 80, 20)
	assert_eq(LabelLayout.person_offset(label, 120.0, places), Vector2.ZERO)


func test_covered_label_slides_sideways_clear_of_building() -> void:  # WU-540
	var place_label := Rect2(300, 505, 160, 16)
	var person := Rect2(388, 535, 84, 16)
	var roof := Rect2(335, 533, 90, 80)
	var rects: Array[Rect2] = [place_label, person]
	var res := LabelLayout.resolve(rects, SCREEN, [], {}, {1: [roof, place_label]})
	assert_false(res[1]["faded"])
	var moved := Rect2(person.position + Vector2(res[1]["dx"], res[1]["offset"]), person.size)
	assert_false(moved.intersects(roof))
	assert_false(moved.intersects(place_label))


func test_separate_crowded_case_has_no_overlaps_and_fixed_stay() -> void:
	var rects: Array[Rect2] = [Rect2(100, 100, 120, 16), Rect2(110, 104, 100, 16), Rect2(105, 98, 90, 16), Rect2(300, 300, 50, 16)]
	var fixed: Array[bool] = [true, false, false, false]
	var res := LabelLayout.separate(rects, fixed)
	assert_eq(res[0]["dy"], 0.0)
	assert_eq(res[3]["dy"], 0.0)
	var shown: Array[Rect2] = []
	for i in rects.size():
		if not res[i]["faded"]:
			shown.append(Rect2(rects[i].position + Vector2(0, res[i]["dy"]), rects[i].size))
	for i in shown.size():
		for j in range(i + 1, shown.size()):
			assert_false(shown[i].intersects(shown[j]))


func test_separate_is_deterministic_and_fades_when_stuck() -> void:
	var rects: Array[Rect2] = [Rect2(0, 0, 100, 16), Rect2(0, -16, 100, 16), Rect2(0, 16, 100, 16), Rect2(0, -32, 100, 16), Rect2(0, 32, 100, 16), Rect2(0, 0, 100, 16)]
	var fixed: Array[bool] = [true, true, true, true, true, false]
	var a := LabelLayout.separate(rects, fixed)
	var b := LabelLayout.separate(rects, fixed)
	assert_eq(a, b)
	assert_true(a[5]["faded"])


## GFX-201: a label that overlaps the player's sprite rect moves above it, or below when above leaves the map.
func test_label_clears_player_sprite() -> void:
	var bounds := Rect2(0, 0, 1600, 1000)
	var player := Rect2(784, 556, 32, 50)
	var label := Rect2(740, 570, 120, 18)  # right at the player's position
	var dy := LabelLayout.clear_of(label, player, bounds)
	assert_true(dy < 0.0, "lifted above the sprite")
	assert_false(Rect2(label.position + Vector2(0, dy), label.size).intersects(player), "clear of the sprite")
	var top_player := Rect2(784, 4, 32, 50)
	var top_label := Rect2(740, 20, 120, 18)
	var dy2 := LabelLayout.clear_of(top_label, top_player, bounds)
	assert_true(dy2 > 0.0, "below the sprite when above leaves the map")
	assert_eq(LabelLayout.clear_of(Rect2(100, 100, 50, 18), player, bounds), 0.0, "far labels stay put")


func _walk_node(pos: Vector2) -> Interactable:
	var n := Interactable.new()
	n.display_name = "Meditation Rock"
	n.size = Vector2(30, 30)
	n.position = pos
	return n


func test_walk_lift_moves_label_off_player_and_back() -> void:
	var n := _walk_node(Vector2(300, 300))
	var bounds := Rect2(0, 0, 1000, 1000)
	var on_label := n.label_rect()
	var player_on := Rect2(on_label.get_center() - Vector2(16, 25), Vector2(32, 50))
	var before := n.label_offset.y
	var arr: Array = [n]
	Interactable.aim_walk_lift(arr, player_on, bounds)
	for i in 40:
		n.tick_walk_lift(0.05)
	assert_true(n.label_offset.y != before)
	assert_false(n.label_rect().intersects(player_on))
	Interactable.aim_walk_lift(arr, Rect2(900, 900, 32, 50), bounds)  # the player walked away
	for i in 40:
		n.tick_walk_lift(0.05)
	assert_true(absf(n.label_offset.y - before) < 0.01)
	n.free()


func test_build_time_player_lift_is_undone_when_player_leaves() -> void:  # WU-571
	var n := _walk_node(Vector2(300, 300))
	var bounds := Rect2(0, 0, 1000, 1000)
	var on_label := n.label_rect()
	var before := n.label_offset.y
	var arr: Array = [n]
	Interactable.clear_player_labels(arr, Rect2(on_label.get_center() - Vector2(16, 25), Vector2(32, 50)), bounds)
	assert_true(n.label_offset.y != before)
	Interactable.aim_walk_lift(arr, Rect2(900, 900, 32, 50), bounds)
	for i in 60:
		n.tick_walk_lift(0.05)
	assert_true(absf(n.label_offset.y - before) < 0.01)
	n.free()


func test_pin_shift_pulls_a_far_label_back_to_the_body() -> void:  # GFX-208
	var feet := 300.0
	var far := Rect2(Vector2(400, 200), Vector2(60, 20))  # 100 px above the feet, 70 px left of the body
	var s := Interactable.pin_shift(far, 540.0, feet)
	var moved := Rect2(far.position + s, far.size)
	assert_true(absf(moved.get_center().x - 540.0) <= Interactable.PIN_SIDE + 0.01)
	assert_true(moved.end.y >= feet - Interactable.FIGURE_HEIGHT - Interactable.PIN_ABOVE_HEAD - 0.01 and moved.end.y <= feet + Interactable.PIN_BELOW_FEET + 0.01)
	var fine := Rect2(Vector2(510, 262), Vector2(60, 20))
	assert_eq(Interactable.pin_shift(fine, 540.0, feet), Vector2.ZERO)


func test_named_villager_label_stays_on_him_in_a_crowd() -> void:  # GFX-208
	var npc_script := preload("res://src/world/interactables/npc.gd")
	var nodes: Array = []
	var elder: Interactable = npc_script.new()
	elder.display_name = "Elder Mo"
	elder.position = Vector2(540, 262)
	elder.size = Vector2(28, 28)
	nodes.append(elder)
	for k in 3:  # more labels stacked over him to push his name away
		var other: Interactable = npc_script.new()
		other.display_name = "Villager Number %d" % k
		other.position = Vector2(520 + k * 20, 262 - 24 * (k + 1))
		other.size = Vector2(28, 28)
		nodes.append(other)
	var view := Rect2(0, 0, 1280, 800)
	for step in 3:  # he walks 40 px, the labels are re-spread each time
		elder.position.x += 14.0
		Interactable.spread_on_screen(nodes, view)
		var r := elder.drawn_label_rect(view)
		var feet := elder.position.y + elder.size.y / 2.0
		assert_true(absf(r.get_center().x - elder.position.x) <= 24.0, "label x %s body %s" % [r.get_center().x, elder.position.x])
		assert_true(r.end.y >= feet - 32.0 - Interactable.PIN_ABOVE_HEAD - 0.5 and r.end.y <= feet + Interactable.PIN_BELOW_FEET + 0.5, "label bottom %s feet %s" % [r.end.y, feet])
	for n: Node in nodes:
		n.free()


## PERF-020: the allocation-free separate and crowd_keep give what the plain definitions give.
func test_separate_and_crowd_keep_match_plain_definitions() -> void:
	var rng := seeded_rng(20)
	for round in 40:
		var rects: Array[Rect2] = []
		var fixed: Array[bool] = []
		var prio: Array[int] = []
		for k in 3 + rng.randi() % 10:
			rects.append(Rect2(rng.randf() * 200.0, rng.randf() * 80.0, 40.0 + rng.randf() * 80.0, 16.0))
			fixed.append(rng.randf() < 0.4)
			prio.append(1 + rng.randi() % 2)
		var got := LabelLayout.separate(rects, fixed)
		var placed: Array[Rect2] = rects.duplicate()
		for i in rects.size():
			var dy := 0.0
			var faded := false
			if not fixed[i]:
				var bl: Array[Rect2] = []
				for j in rects.size():
					if j != i and (fixed[j] or j < i):
						bl.append(placed[j])
				if LabelLayout._hits(rects[i], bl):
					faded = true
					for step in [-1.0, 1.0, -2.0, 2.0]:
						var moved := Rect2(rects[i].position + Vector2(0, step * rects[i].size.y), rects[i].size)
						if not LabelLayout._hits(moved, bl):
							placed[i] = moved
							dy = step * rects[i].size.y
							faded = false
							break
			assert_eq(got[i]["dy"], dy)
			assert_eq(got[i]["faded"], faded)
		var keep := LabelLayout.crowd_keep(rects, prio, -1)
		for i in rects.size():
			var near: Array[int] = []
			for j in rects.size():
				if rects[i].get_center().distance_to(rects[j].get_center()) <= 160.0:
					near.append(j)
			var want := true
			if near.size() > 3:
				var out := 0
				for j in near:
					if j != i and LabelLayout._outranks(j, i, prio, -1):
						out += 1
				want = out < 3
			assert_eq(keep[i], want)


## PERF-021: a typed cover list is read in place (shared between labels) and gives the same result as an untyped copy.
func test_resolve_shared_typed_covers_match_untyped_and_are_not_changed() -> void:
	var rng := seeded_rng()
	for round in 50:
		var rects: Array[Rect2] = []
		var shared: Array[Rect2] = []
		for i in 6:
			rects.append(Rect2(rng.randf_range(0, 1100), rng.randf_range(0, 700), 80, 16))
		for i in 5:
			shared.append(Rect2(rng.randf_range(0, 1100), rng.randf_range(0, 700), 60, 50))
		var typed := {}
		var untyped := {}
		for i in rects.size():
			typed[i] = shared
			var plain: Array = []
			plain.assign(shared)
			untyped[i] = plain
		var before := shared.duplicate()
		var a := LabelLayout.resolve(rects, SCREEN, [], {}, typed)
		var b := LabelLayout.resolve(rects, SCREEN, [], {}, untyped)
		assert_eq(a, b, "round %d" % round)
		assert_eq(shared, before, "shared covers untouched")


func test_label_over_seat_blocker_moves_off_it() -> void:  # GFX-275
	var seat := Rect2(100, 100, 40, 50)
	var label := Rect2(90, 110, 80, 16)
	var out := LabelLayout.resolve([label], Rect2(0, 0, 400, 400), [seat])
	var moved := Rect2(label.position + Vector2(0, float(out[0]["offset"])), label.size)
	assert_false(moved.intersects(seat) and not bool(out[0]["faded"]))
	var boxed := LabelLayout.resolve([label], Rect2(0, 100, 400, 20), [seat])
	assert_true(bool(boxed[0]["faded"]), "boxed in: faded, not hidden")


func test_two_labels_clamped_against_the_right_edge_do_not_overlap() -> void:  # GFX-275
	var view := Rect2(0, 0, 400, 400)
	var a := Rect2(Interactable.clamp_label_left(390.0, 100.0, 0.0, 400.0), 100, 100, 16)
	var b := Rect2(Interactable.clamp_label_left(380.0, 100.0, 0.0, 400.0), 104, 100, 16)
	assert_true(a.intersects(b))
	var out := LabelLayout.resolve([a, b], view)
	var bm := Rect2(b.position + Vector2(0, float(out[1]["offset"])), b.size)
	assert_true(bool(out[1]["faded"]) or not bm.intersects(a))


## GFX-278: a person's label moves off another person's body, but not off their own.
func test_person_label_avoids_other_figures() -> void:
	var label := Rect2(100, 100, 60, 16)
	var other := Rect2(110, 96, 32, 40)  # B's body under A's label
	var own := Rect2(100, 110, 32, 40)  # A's own body
	var covers: Array[Rect2] = [other, own]
	var res := LabelLayout.resolve([label] as Array[Rect2], SCREEN, [] as Array[Rect2], {}, {0: covers}, {0: 1})
	assert_true(res[0]["offset"] != 0.0 or res[0]["dx"] != 0.0, "label moved off the other figure")
	var alone: Array[Rect2] = [own]
	var res2 := LabelLayout.resolve([label] as Array[Rect2], SCREEN, [] as Array[Rect2], {}, {0: alone}, {0: 0})
	assert_eq(res2[0]["offset"], 0.0, "own figure is ignored")
	assert_false(res2[0]["faded"], "not faded")


## GFX-283: a label 2 px under a HUD panel clears it once the panel is grown by the world's label gap.
func test_label_keeps_gap_off_hud_panel() -> void:
	var panel := Rect2(900, 20, 300, 140)
	var label := Rect2(1000, 162, 120, 16)
	var rects: Array[Rect2] = [label]
	var padded: Array[Rect2] = [panel.grow(4.0)]
	var res := LabelLayout.resolve(rects, SCREEN, padded)
	var moved := Rect2(label.position + Vector2(0, res[0]["offset"]), label.size)
	assert_false(moved.intersects(padded[0]) and not res[0]["faded"])


func test_label_off_screen_under_blocker_is_hidden() -> void:  # GFX-286
	var keybar: Array[Rect2] = [Rect2(0, 764, 1280, 28)]
	var rects: Array[Rect2] = [Rect2(1100, 790, 150, 16)]
	var res := LabelLayout.resolve(rects, SCREEN, keybar)
	assert_true(res[0]["hidden"])


func test_label_off_screen_goes_above_its_art_when_free() -> void:  # GFX-286
	var keybar: Array[Rect2] = [Rect2(0, 764, 1280, 28)]
	var rects: Array[Rect2] = [Rect2(1100, 790, 150, 16)]
	var res := LabelLayout.resolve(rects, SCREEN, keybar, {}, {}, {}, {0: 700.0})
	assert_false(res[0]["hidden"])
	assert_true(SCREEN.encloses(Rect2(1100, 790 + float(res[0]["offset"]), 150, 16)))


func test_label_inside_screen_is_not_hidden() -> void:  # GFX-286
	var rects: Array[Rect2] = [Rect2(600, 400, 80, 16)]
	var res := LabelLayout.resolve(rects, SCREEN)
	assert_false(res[0]["hidden"])
	assert_eq(res[0]["offset"], 0.0)


func test_exempt_label_is_not_hidden() -> void:  # GFX-286
	var keybar: Array[Rect2] = [Rect2(0, 764, 1280, 28)]
	var rects: Array[Rect2] = [Rect2(1100, 790, 150, 16)]
	var res := LabelLayout.resolve(rects, SCREEN, keybar, {}, {}, {}, {}, {0: true})
	assert_false(res[0]["hidden"])


func test_shifted_plate_stays_inside_the_screen() -> void:  # WU-699: the pin shift came after the edge clamp
	var n := _walk_node(Vector2(1240, 300))
	for view: Rect2 in [Rect2(0, 0, 1280, 720), Rect2(0, 0, 1280, 800)]:
		for shift: float in [0.0, 12.0, 30.0, -30.0]:
			n.screen_shift_x = shift
			var r := n.drawn_label_rect(view)
			assert_true(r.end.x <= view.end.x - 8.0 + 0.01 and r.position.x >= view.position.x + 8.0 - 0.01, "shift %s rect %s" % [shift, r])
	n.free()


func test_offsets_soft_lift_nudges_sideways_before_a_tall_lift() -> void:  # C-447
	var rects: Array[Rect2] = [Rect2(100, 100, 100, 20), Rect2(196, 102, 60, 20)]
	var anchors: Array[Vector2] = [Vector2(150, 130), Vector2(226, 135)]
	var soft: Array[float] = [0.0, 16.0]
	var offs := LabelLayout.offsets(rects, anchors, soft)
	assert_eq(offs[0], Vector2.ZERO)
	assert_true(offs[1].y == 0.0 and offs[1].x > 0.0 and offs[1].x <= LabelLayout.SIDE_NUDGE, "slid right, not lifted: %s" % offs[1])
	var moved_rect := Rect2(rects[1].position + offs[1], rects[1].size)
	var first_rect := Rect2(rects[0].position, rects[0].size)
	assert_false(moved_rect.intersects(first_rect))
	var plain := LabelLayout.offsets(rects, anchors)
	assert_true(plain[1].x == 0.0 and plain[1].y < -16.0, "the old pass lifts it tall")


func test_offsets_soft_lift_falls_back_to_the_full_lift() -> void:  # C-447
	var rects: Array[Rect2] = [Rect2(100, 100, 100, 20), Rect2(100, 102, 100, 20)]
	var anchors: Array[Vector2] = [Vector2(150, 130), Vector2(150, 135)]
	var soft: Array[float] = [0.0, 16.0]
	var offs := LabelLayout.offsets(rects, anchors, soft)
	assert_eq(offs[1], LabelLayout.offsets(rects, anchors)[1], "same as without soft lifts")
