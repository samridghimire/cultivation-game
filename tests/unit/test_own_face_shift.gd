extends TestCase
## WU-703: a person's or beast's plate never sits on its owner's body or on another plate.

const VIEW := Rect2(0, 0, 1280, 720)


func _body(x: float, feet: float) -> Rect2:
	return Rect2(x - 16.0, feet - Interactable.FIGURE_HEIGHT, 32.0, Interactable.FIGURE_HEIGHT + 2.0)


func test_clear_plate_stays() -> void:
	var label := Rect2(1100, 380, 80, 18)
	var shift := Interactable.own_face_shift(label, _body(1140, 460), [] as Array[Rect2], VIEW)
	assert_eq(shift, Vector2.ZERO)


func test_plate_over_the_head_moves_off_the_body() -> void:
	var body := _body(1200, 575)
	var label := Rect2(1160, 540, 80, 18)  # across the face
	var shift := Interactable.own_face_shift(label, body, [] as Array[Rect2], VIEW)
	assert_true(shift != Vector2.INF)
	var moved := Rect2(label.position + shift, label.size)
	assert_false(moved.intersects(body))
	assert_true(moved.end.x <= 1272.0)


func test_right_edge_stack_has_no_overlaps() -> void:
	var bodies: Array[Rect2] = [_body(1140, 460), _body(1170, 526), _body(1200, 592)]
	var labels: Array[Rect2] = [Rect2(1100, 440, 80, 18), Rect2(1090, 500, 150, 18), Rect2(1160, 570, 80, 18)]
	var placed: Array[Rect2] = []
	for i in 3:
		var blockers: Array[Rect2] = placed.duplicate()
		for j in 3:
			if j != i:
				blockers.append(bodies[j])
		var shift := Interactable.own_face_shift(labels[i], bodies[i], blockers, VIEW)
		assert_true(shift != Vector2.INF, "plate %d placed" % i)
		var moved := Rect2(labels[i].position + shift, labels[i].size)
		assert_false(moved.intersects(bodies[i]))
		assert_true(moved.end.x <= 1272.0)
		for p: Rect2 in placed:
			assert_false(moved.intersects(p), "plate %d overlaps" % i)
		placed.append(moved)


func test_boxed_in_plate_is_hidden() -> void:
	var body := _body(640, 400)
	var wall: Array[Rect2] = [VIEW]
	assert_eq(Interactable.own_face_shift(Rect2(600, 380, 80, 18), body, wall, VIEW), Vector2.INF)
