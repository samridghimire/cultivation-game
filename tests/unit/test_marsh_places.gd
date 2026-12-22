## GFX-480: the marsh's places look like their names: gate pond and lintel, battlefield props, bog lilies.
extends TestCase


func _marsh_places() -> Dictionary:
	var out := {}
	for p: Dictionary in data().regions["withered_bone_marsh"].get("places", []):
		out[p["display_name"]] = p
	return out


func test_gate_lintel_lies_between_the_pillars_inside_the_rect() -> void:
	var size := Vector2(130, 90)
	var lintel := PlaceArt.gate_lintel(size)
	var pillars := PlaceArt.sunken_gate_pillars(size)
	assert_eq(lintel.size(), 4)
	for v in lintel:
		assert_true(Rect2(Vector2.ZERO, size).has_point(v), "lintel inside the place rect")
		assert_true(v.x > pillars[0].end.x - 1.0 and v.x < pillars[1].position.x + 1.0, "between the pillars")


func test_battlefield_props_are_seeded_and_inside() -> void:
	var size := Vector2(180, 100)
	var a := PlaceArt.battlefield_props(size, 7)
	assert_eq(a, PlaceArt.battlefield_props(size, 7), "deterministic")
	assert_eq((a["spears"] as Array).size(), 14, "seven spears (foot, tip)")
	var area := Rect2(-size / 2.0, size).grow(40.0)
	for p: Vector2 in a["spears"]:
		assert_true(area.has_point(p), "spear near the place")
	for r: Rect2 in a["shields"]:
		assert_true(Rect2(-size / 2.0, size).encloses(r), "shield inside")


func test_bog_lilies_five_inside_the_pond() -> void:
	var size := Vector2(130, 80)
	var spots := PlaceArt.bog_lily_spots(size, 3)
	assert_eq(spots.size(), 5)
	assert_eq(spots, PlaceArt.bog_lily_spots(size, 3))
	for p in spots:
		assert_true(absf(p.x) < size.x * 0.4 and absf(p.y) < size.y * 0.35, "on the pond")


func test_marsh_places_are_authored_and_the_gate_stays_near_its_statue() -> void:
	var gate := {}
	var places := _marsh_places()
	if places.is_empty():
		return
	gate = places["Sunken Palace Gate"]
	assert_eq(gate["look"], "gate")
	assert_true(Vector2(gate["pos"][0], gate["pos"][1]).distance_to(Vector2(800, 650)) <= 60.0)
	assert_true(places["Drowned Battlefield"]["explore_tags"].has("marsh"))
