extends TestCase
## WU-508: labels fade over the player, hide under the chip, and idle spots keep off the signpost.

func test_fade_over_player() -> void:
	var body := LabelFade.player_rect(Vector2(100, 100))
	assert_eq(LabelFade.alpha_for(Rect2(90, 90, 80, 16), body), 0.35)
	assert_eq(LabelFade.alpha_for(Rect2(300, 90, 80, 16), body), 1.0)


func test_chip_hides_label() -> void:
	assert_true(LabelFade.hidden_by_chip(Rect2(0, 0, 50, 10), Rect2(40, 5, 50, 20)))
	assert_false(LabelFade.hidden_by_chip(Rect2(0, 0, 50, 10), Rect2()))
	assert_false(LabelFade.hidden_by_chip(Rect2(0, 0, 50, 10), Rect2(60, 0, 20, 20)))



func test_keep_nearest_over_player() -> void:
	var p := Vector2(100, 100)
	var rects: Array[Rect2] = [Rect2(90, 90, 80, 16), Rect2(95, 95, 80, 16), Rect2(500, 90, 80, 16)]
	var pos: Array[Vector2] = [Vector2(150, 100), Vector2(110, 100), Vector2(500, 100)]
	assert_eq(LabelFade.keep_nearest(rects, pos, p), [0.0, 0.35, 1.0] as Array[float])


func test_keep_nearest_single_and_none() -> void:
	var p := Vector2(100, 100)
	var one: Array[Rect2] = [Rect2(90, 90, 80, 16)]
	var pos: Array[Vector2] = [Vector2(120, 100)]
	assert_eq(LabelFade.keep_nearest(one, pos, p), [0.35] as Array[float])
	var far: Array[Rect2] = [Rect2(400, 0, 10, 10)]
	assert_eq(LabelFade.keep_nearest(far, pos, p), [1.0] as Array[float])


func test_npc_yields_to_place_label() -> void:
	var places: Array[Rect2] = [Rect2(0, 0, 100, 16)]
	assert_eq(LabelFade.npc_alpha(Rect2(50, 5, 60, 16), places), 0.35)
	assert_eq(LabelFade.npc_alpha(Rect2(200, 5, 60, 16), places), 1.0)


## WU-564: name labels draw above the player sprite (label layer z 10, player z 0), so the player never covers one.
func test_labels_draw_above_the_player() -> void:
	var player: Node2D = load("res://src/world/player.tscn").instantiate()
	assert_eq(player.z_index, 0)
	var node := Interactable.new()
	node.size = Vector2(40, 40)
	node.display_name = "Test"
	Engine.get_main_loop().root.add_child(node)
	var z := -1
	for c: Node in node.get_children():
		if c is Node2D and (c as Node2D).z_index > 0:
			z = (c as Node2D).z_index
	node.queue_free()
	player.queue_free()
	assert_true(z > player.z_index, "label z %d above the player" % z)


## WU-597: a label overlapping the [E] chip rect fades (people) or hides (places); one 4 px away is untouched.
func test_chip_fades_overlapping_names_only() -> void:
	var chip := Rect2(100, 100, 190, 30)
	assert_eq(LabelFade.chip_alpha(Rect2(120, 90, 80, 16), chip), 0.35)
	assert_eq(LabelFade.chip_alpha(Rect2(120, 80, 80, 16), chip), 1.0)  # ends 4 px above the chip
	assert_eq(LabelFade.chip_alpha(Rect2(120, 90, 80, 16), Rect2()), 1.0)
	assert_true(LabelFade.hidden_by_chip(Rect2(120, 90, 80, 16), chip))
	assert_false(LabelFade.hidden_by_chip(Rect2(120, 80, 80, 16), chip))


## WU-631: a place label under a greeting bubble dims; clear ones and an empty cover do not.
func test_covered_alpha() -> void:
	var covers: Array[Rect2] = [Rect2(0, 0, 100, 30)]
	assert_eq(LabelFade.covered_alpha(Rect2(50, 20, 60, 16), covers), 0.35)
	assert_eq(LabelFade.covered_alpha(Rect2(200, 20, 60, 16), covers), 1.0)
	var none: Array[Rect2] = [Rect2()]
	assert_eq(LabelFade.covered_alpha(Rect2(0, 0, 60, 16), none), 1.0)
	assert_eq(LabelFade.bubble_rect(null), Rect2())
	var gone := Control.new()
	gone.free()
	assert_eq(LabelFade.bubble_rect(gone), Rect2())  # WU-806: a freed bubble


func test_name_yields_unless_player_is_near_its_owner() -> void:
	assert_true(LabelFade.near_owner(Vector2(100, 100), Vector2(130, 120)))
	assert_false(LabelFade.near_owner(Vector2(100, 100), Vector2(200, 100)))


func test_full_title_index() -> void:
	var pos: Array[Vector2] = [Vector2(50, 0), Vector2(20, 0), Vector2(80, 0)]
	assert_eq(LabelFade.full_title_index(pos, Vector2.ZERO, 2), 2)  # the target wins
	assert_eq(LabelFade.full_title_index(pos, Vector2.ZERO, -1), 1)  # else the nearest
	assert_eq(LabelFade.full_title_index([] as Array[Vector2], Vector2.ZERO, -1), -1)


func test_panel_alpha_fades_label_under_panel() -> void:
	var panels: Array[Rect2] = [Rect2(100, 0, 200, 80)]
	assert_eq(LabelFade.panel_alpha(Rect2(250, 60, 80, 16), panels), 0.35)
	assert_eq(LabelFade.panel_alpha(Rect2(250, 100, 80, 16), panels), 1.0)
	assert_eq(LabelFade.panel_alpha(Rect2(250, 60, 80, 16), [] as Array[Rect2]), 1.0)


func test_nudge_clear_moves_a_plate_off_a_blocker_within_the_limit() -> void:  # WU-799
	var plate := Rect2(100, 100, 60, 16)
	var blockers: Array[Rect2] = [Rect2(90, 96, 80, 24)]
	var dy := LabelFade.nudge_clear(plate, blockers)
	assert_true(dy != 0.0 and absf(dy) <= 32.0)
	assert_false(Rect2(plate.position + Vector2(0, dy), plate.size).intersects(blockers[0]))


func test_nudge_clear_leaves_a_clear_plate_and_respects_the_max() -> void:  # WU-799
	var plate := Rect2(100, 100, 60, 16)
	var none: Array[Rect2] = [Rect2(300, 300, 20, 20)]
	assert_eq(LabelFade.nudge_clear(plate, none), 0.0)
	var tall: Array[Rect2] = [Rect2(0, 0, 400, 400)]  # nothing within 2 plate heights clears this
	assert_eq(LabelFade.nudge_clear(plate, tall), 0.0)
	var wide: Array[Rect2] = [Rect2(90, 96, 80, 24)]
	assert_true(absf(LabelFade.nudge_clear(plate, wide, 16.0)) <= 16.0)


func test_stall_rect_covers_the_awning_and_nudges_a_plate_off_it() -> void:  # GFX-499
	var stall := LabelFade.stall_rect(Vector2(100, 100), Vector2(60, 40))
	assert_true(stall.has_point(Vector2(100, 70)))  # the awning above the place rect
	var plate := Rect2(80, 90, 60, 20)
	var blockers: Array[Rect2] = [stall]
	var dy := LabelFade.nudge_clear(plate, blockers)
	assert_true(dy != 0.0)
	assert_false(Rect2(plate.position + Vector2(0, dy), plate.size).intersects(stall))


func test_place_plate_drift_is_capped() -> void:  # GFX-499
	assert_eq(Interactable.PLACE_PLATE_MAX_DRIFT, 40.0)


## WU-801: a place plate under a HUD panel hides; a name plate still fades to 35%.
func test_place_plate_under_panel_hides() -> void:
	var panels: Array[Rect2] = [Rect2(200, 0, 200, 150)]
	assert_eq(LabelFade.panel_alpha(Rect2(250, 60, 80, 16), panels, true), 0.0)
	assert_eq(LabelFade.panel_alpha(Rect2(250, 60, 80, 16), panels, false), 0.35)
	assert_eq(LabelFade.panel_alpha(Rect2(250, 200, 80, 16), panels, true), 1.0)


## WU-801: Ledger Copyist Ye stands clear of every stall's art in the market.
func test_copyist_ye_clear_of_stalls() -> void:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/regions.json"))
	var places: Array = []
	for v: Variant in doc["regions"]:
		if (v as Dictionary).get("id", "") == "fallen_star_market":
			places = (v as Dictionary)["places"]
	assert_true(not places.is_empty(), "market found")
	var ye := Rect2()
	for p: Dictionary in places:
		if p.get("display_name", "") == "Ledger Copyist Ye":
			ye = Rect2(Vector2(float(p["pos"][0]), float(p["pos"][1])) - Vector2(30, 40), Vector2(60, 70))
	assert_true(ye.size != Vector2.ZERO, "Ye exists")
	for p: Dictionary in places:
		if p.get("type", "") == "merchant" and p.get("look", "") != "forge":
			var sz := Vector2(float(p["size"][0]), float(p["size"][1]))
			var st := LabelFade.stall_rect(Vector2(float(p["pos"][0]), float(p["pos"][1])), sz)
			assert_false(ye.intersects(st), "Ye overlaps %s" % p["display_name"])


func test_nudge_clear_x_slides_a_plate_off_a_wide_blocker() -> void:  # WU-803
	var plate := Rect2(100, 100, 80, 20)
	var wide: Array[Rect2] = [Rect2(60, 60, 140, 100)]
	var dx := LabelFade.nudge_clear_x(plate, wide)
	assert_true(dx != 0.0)
	assert_false(Rect2(plate.position + Vector2(dx, 0), plate.size).intersects(wide[0]))
	var none: Array[Rect2] = []
	assert_eq(LabelFade.nudge_clear_x(plate, none), 0.0)
	assert_eq(LabelFade.nudge_clear_x(plate, wide, 40.0), 0.0, "out of reach stays put")


func test_building_rect_covers_roof_and_is_wider_than_door() -> void:
	var c := Vector2(400, 300)
	var sz := Vector2(80, 70)
	var b := LabelFade.building_rect(c, sz)
	var d := LabelFade.door_rect(c, sz)
	assert_true(b.size.x > d.size.x, "wider than the door")
	assert_true(b.position.y < c.y - sz.y / 2.0, "covers the roof above the place rect")
	assert_true(b.encloses(d), "contains the door")


func test_shift_inside_pulls_a_plate_back_into_the_view() -> void:  # WU-819
	var view := Rect2(0, 0, 1000, 600)
	assert_eq(LabelFade.shift_inside(Rect2(950, 100, 80, 20), view), -34.0, "right overflow + margin")
	assert_eq(LabelFade.shift_inside(Rect2(-20, 100, 80, 20), view), 24.0, "left overflow + margin")
	assert_eq(LabelFade.shift_inside(Rect2(400, 100, 80, 20), view), 0.0, "inside")
	assert_eq(LabelFade.shift_inside(Rect2(-50, 100, 1200, 20), view), 0.0, "wider than the view")


func test_plate_nudges_off_a_hud_panel_rect() -> void:  # WU-819
	var plate := Rect2(100, 100, 80, 20)
	var panel: Array[Rect2] = [Rect2(80, 90, 140, 24).grow(4.0)]
	var dy := LabelFade.nudge_clear(plate, panel, 40.0)
	assert_true(dy != 0.0)
	assert_false(Rect2(plate.position + Vector2(0, dy), plate.size).intersects(panel[0]))
	var boxed: Array[Rect2] = [Rect2(0, 0, 400, 400)]
	assert_eq(LabelFade.nudge_clear(plate, boxed, 40.0), 0.0, "boxed in stays put (then fades)")


func test_separate_plates_moves_then_hides() -> void:  # GFX-562
	var a := Rect2(0, 0, 100, 20)
	var b := Rect2(10, 10, 100, 20)  # overlaps a by 10 px: lifts 12 px and clears... a is above, so it cannot
	var r1 := LabelFade.separate_plates([a, b], [0, 0], [false, false])
	assert_true(not LabelFade._hits_any(Rect2(b.position + Vector2(0, float(r1["dy"][1])), b.size), [a]) or bool(r1["hidden"][1]))
	var c := Rect2(0, 100, 100, 20)
	var d := Rect2(20, 105, 100, 20)  # lifting up 4..12 px still hits c? c ends at 120, d starts 105: yes
	var r2 := LabelFade.separate_plates([c, d], [1, 0], [false, false])
	assert_true(bool(r2["hidden"][1]))  # the lower priority hides when it cannot fit
	assert_true(not bool(r2["hidden"][0]))
	var r3 := LabelFade.separate_plates([Rect2(0, 0, 50, 20), Rect2(0, 30, 50, 20), Rect2(0, 40, 50, 20)], [0, 0, 0], [false, false, false])
	assert_true(not bool(r3["hidden"][0]) and not bool(r3["hidden"][1]))
	var r4 := LabelFade.separate_plates([c, d], [0, 0], [false, true])
	assert_true(not bool(r4["hidden"][1]), "the pinned plate is kept")
	assert_true(bool(r4["hidden"][0]))


func test_place_plate_stays_near_home() -> void:  # GFX-565
	var n := Interactable.new()
	n.size = Vector2(60, 60)
	n.display_name = "Village Apothecary"
	n.home_label_offset = Vector2(0, 3)
	n.label_offset = Vector2(0, 78)  # a layout pass pushed it 75 px down
	Interactable.keep_place_plates_home([n])
	assert_true((n.label_offset - n.home_label_offset).length() <= Interactable.PLATE_HOME_MAX + 0.01)
	assert_true(n.label_offset.y > 3.0, "still moved toward the layout's choice")
	n.label_offset = Vector2(0, 8)
	Interactable.keep_place_plates_home([n])
	assert_eq(n.label_offset, Vector2(0, 8))
	n.free()


## GFX-568: a sprite place's plate home is centred 4 px under its sprite; label_offset wins; code-drawn places keep theirs.
func _sprite_place(offset: Vector2 = Vector2.ZERO) -> Interactable:
	var n := Interactable.new()
	n.art_kind = "meditation"
	n.display_name = "Rock Seat"
	n.size = Vector2(80, 60)
	n.position = Vector2(400, 300)
	n.label_offset = offset
	return n


func test_plate_home_under_sprite() -> void:
	var n := _sprite_place()
	var r := Interactable.sprite_rect(n)
	assert_true(r.size != Vector2.ZERO)
	Interactable.home_plates_under_sprites([n])
	assert_true(absf(n.label_rect().position.y - (r.end.y + 4.0)) < 0.5, "plate top is 4 px under the sprite")
	n.free()


func test_label_offset_overrides_plate_home() -> void:
	var n := _sprite_place(Vector2(0, 80))
	Interactable.home_plates_under_sprites([n])
	assert_eq(n.label_offset, Vector2(0, 80))
	n.free()


func test_person_inside_place_gets_plate_above_head() -> void:
	var place := _sprite_place()
	var person := Interactable.new()
	person.art_kind = "npc"
	person.set_script(load("res://src/world/interactables/npc.gd"))
	person.size = Vector2(30, 30)
	person.position = place.position
	person.label_offset = Vector2(0, 40)
	Interactable.lift_plates_inside_sprites([place, person])
	assert_true(person.label_offset.y <= 0.0)
	place.free()
	person.free()
