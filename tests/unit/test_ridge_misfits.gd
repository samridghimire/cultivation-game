## GFX-504: Myriad Peaks Ridge's last misfits: the Anvil's scorch, the battlefield field, the plate offsets, the aerie tint.
extends TestCase


func test_scorch_is_seeded_by_position_and_sits_at_the_forge_foot() -> void:
	var size := Vector2(130, 90)
	var a := PlaceArt.scorch_marks(size, Vector2(210, 600))
	assert_eq(a, PlaceArt.scorch_marks(size, Vector2(210, 600)), "deterministic")
	assert_true(a != PlaceArt.scorch_marks(size, Vector2(900, 300)), "varies with position")
	var patch: Rect2 = a["patch"]
	assert_true(patch.get_center().y > 0.0, "below the forge's centre, at its foot")
	assert_eq((a["cracks"] as Array).size(), 4, "two split flagstones")


func test_ridge_battlefield_field_is_larger_and_seeded() -> void:
	var size := Vector2(110, 90)
	var field := PlaceArt.ridge_battlefield_field(size)
	assert_true(field.x > size.x and field.y > size.y)
	var p := PlaceArt.battlefield_props(field, hash("ridge_battlefield"))
	assert_eq(p, PlaceArt.battlefield_props(field, hash("ridge_battlefield")))
	assert_true((p["spears"] as Array).size() >= 8, "four or more weapons")


func test_ridge_field_clear_of_other_places() -> void:
	var region: Dictionary = data().regions["myriad_peaks_ridge"]
	var bf := {}
	for pl: Dictionary in region["places"]:
		if pl["display_name"] == "Fallen Immortal's Battlefield":
			bf = pl
	var field := PlaceArt.ridge_battlefield_field(Vector2(bf["size"][0], bf["size"][1]))
	var c := Vector2(bf["pos"][0], bf["pos"][1])
	var rect := Rect2(c - field / 2.0, field)
	for pl: Dictionary in region["places"]:
		if pl == bf:
			continue
		var r := Rect2(Vector2(pl["pos"][0], pl["pos"][1]) - Vector2(pl["size"][0], pl["size"][1]) / 2.0, Vector2(pl["size"][0], pl["size"][1]))
		assert_false(rect.intersects(r), "field clear of " + String(pl["display_name"]))
	for spot in region["npc_spots"]:
		assert_false(rect.has_point(Vector2(spot[0], spot[1])), "field clear of npc spot")
	var home := Rect2(Vector2(1100, 640) - Vector2(45, 32), Vector2(90, 64))
	assert_false(rect.intersects(home), "clear of the family home")


func test_aerie_sprite_is_grey_not_orange() -> void:
	for key in ["place_abode_myriad_peaks_ridge", "place_abode_myriad_peaks_ridge_winter"]:
		var tex := Sprites.texture(key)
		assert_true(tex != null, key)
		var img := tex.get_image()
		var c := img.get_pixel(16, 30)
		if c.a > 0.0:
			assert_true(absf(c.r - c.b) < 0.2, "stone grey: " + key)


func test_aerie_draws_generated_crag() -> void:
	var node := load("res://src/world/interactables/abode.gd").new() as Interactable
	node.abode_id = "myriad_aerie_abode"
	assert_true(node.is_aerie(), "aerie detected")
	assert_true(node.sprite_keys().is_empty(), "no small pack stone")
	node.free()
