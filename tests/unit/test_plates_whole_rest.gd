extends TestCase
## WU-821: a boxed-in plate still ends clear of an opaque HUD card; a plate over water gets a darker backing.


func test_shift_clear_x_leaves_card_on_nearer_side() -> void:
	var card: Array[Rect2] = [Rect2(924, 10, 340, 120)]
	var plate := Rect2(850, 60, 110, 18)  # runs 36 px under the card's left edge
	var dx := LabelFade.shift_clear_x(plate, card)
	assert_true(dx < 0.0)
	assert_false(Rect2(plate.position + Vector2(dx, 0), plate.size).intersects(card[0]))


func test_shift_clear_x_zero_when_clear() -> void:
	var card: Array[Rect2] = [Rect2(924, 10, 340, 120)]
	assert_eq(LabelFade.shift_clear_x(Rect2(100, 60, 110, 18), card), 0.0)
	assert_eq(LabelFade.shift_clear_x(Rect2(100, 60, 110, 18), [] as Array[Rect2]), 0.0)


func test_covered_share() -> void:
	var water: Array[Rect2] = [Rect2(0, 0, 100, 100)]
	assert_eq(LabelFade.covered_share(Rect2(10, 10, 20, 10), water), 1.0)
	assert_eq(LabelFade.covered_share(Rect2(90, 10, 20, 10), water), 0.5)
	assert_eq(LabelFade.covered_share(Rect2(200, 10, 20, 10), water), 0.0)


func test_water_backing_is_darker() -> void:
	assert_true(Interactable.plate_alpha(1.0, false, true) > Interactable.plate_alpha(1.0, true))
	assert_true(Interactable.plate_alpha(1.0, false, true) >= 0.75)
	assert_eq(Interactable.plate_alpha(0.0, false, true), 0.0)


func test_far_snow_plate_stays_strong() -> void:  # GFX-533
	assert_true(Interactable.plate_alpha(0.1, true) >= 0.58 * 0.9)
	assert_true(Interactable.plate_alpha(0.1, true) > Interactable.plate_alpha(0.1, false))


func test_place_plate_at_right_edge_ends_inside_and_clear() -> void:  # WU-823
	var view := Rect2(0, 0, 1280, 800)
	var card: Array[Rect2] = [Rect2(924, 10, 340, 150)]
	var plate := Rect2(1210, 120, 110, 18)  # a 'Yin Gathering' plate under the card's corner and past the edge
	var r := plate
	r.position.x += LabelFade.shift_clear_x(r, card)
	r.position.x += LabelFade.shift_inside(r, view)
	assert_true(view.encloses(r))
	assert_true(r.position.x >= 0.0)


func test_world_keeps_place_plates_whole_hook() -> void:  # WU-823
	assert_true(load("res://src/world/world.gd").get_script_method_list().any(func(m: Dictionary) -> bool: return m["name"] == "_keep_place_plates_whole"))
