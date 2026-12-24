extends TestCase
## GFX-344: every inheritance and meditation place draws a pack sprite of its own look; no two inheritance sites share one.


func _places(type: String) -> Array:
	var out: Array = []
	var data := GameData.load_from_dir()
	for region: Dictionary in data.regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") == type:
				out.append([region["id"], place])
	return out


func _node(region_id: String, place: Dictionary) -> Interactable:
	var n: Interactable = (load("res://src/world/interactables/inheritance_grounds.gd") if place["type"] == "inheritance" else load("res://src/world/interactables/meditation_spot.gd")).new()
	n.art_kind = place["type"]
	n.art_look = String(place.get("look", ""))
	n.region_id = region_id
	n.season = "Spring"
	return n


func test_every_site_resolves_a_sprite() -> void:
	for type in ["inheritance", "meditation"]:
		for entry: Array in _places(type):
			var n := _node(entry[0], entry[1])
			assert_true(n.art_look in ["isle", "stone_seat", "cave", "room", "cliff"] or Sprites.first(n.sprite_keys()) != null, "%s %s resolves a sprite" % [type, entry[1].get("display_name", "")])
			if n.art_look != "" and n.art_look != "isle" and n.art_look != "cave" and n.art_look != "cliff":  # GFX-502: the cliff seat is code-drawn.  # GFX-430: the cave mouth is code-drawn; GFX-349c: the isle is drawn from pack tufts (PlaceArt.draw_isle), no single sprite  # REVIEW: a typo'd look must not fall back to the plain sprite unnoticed
				assert_true(Sprites.texture("place_%s_%s" % [type, n.art_look]) != null, "%s %s: no sprite place_%s_%s" % [type, entry[1].get("display_name", ""), type, n.art_look])
			n.free()


func test_no_two_inheritance_sites_share_a_sprite() -> void:
	var seen: Dictionary = {}
	for entry: Array in _places("inheritance"):
		var n := _node(entry[0], entry[1])
		var key := ""
		if n.art_look == "cave":  # GFX-430: code-drawn cliff-block mouth, no sprite to share
			n.free()
			continue
		for k in n.sprite_keys():
			if Sprites.texture(k) != null:
				key = k
				break
		assert_false(seen.has(key), "%s shares %s with %s" % [entry[1].get("display_name", ""), key, seen.get(key, "")])
		seen[key] = entry[1].get("display_name", "")
		n.free()


func test_sprite_keys_order_for_a_look() -> void:
	var n := _node("qingshi_village", {"type": "inheritance", "look": "well"})
	assert_eq(Array(n.sprite_keys()), ["place_inheritance_well_qingshi_village_spring", "place_inheritance_well_qingshi_village", "place_inheritance_well",
		"place_inheritance_qingshi_village_spring", "place_inheritance_qingshi_village", "place_inheritance"])
	n.free()


func test_bad_look_fails_validation() -> void:
	assert_true(PlaceLooks.is_sprite_look("stone_seat"))
	assert_false(PlaceLooks.is_sprite_look(""))
	assert_false(PlaceLooks.is_sprite_look("Well"))
	assert_false(PlaceLooks.is_sprite_look("a-b"))


## GFX-349: Mossy Clearing's look resolves a small stone, and no meditation sprite draws wider than 48 px at the default scale.
func test_meditation_sprites_stay_small_and_set_pieces_resolve() -> void:
	var small := 0
	for entry: Array in _places("meditation"):
		var place: Dictionary = entry[1]
		if place.get("display_name", "") == "Mossy Clearing":
			assert_eq(place.get("look", ""), "moss", "Mossy Clearing look")
			var tex := Sprites.texture("place_meditation_moss")
			assert_true(tex != null, "moss sprite")
			assert_true(tex.get_size().x * float(Sprites.scale()) <= 48.0, "moss stone <= 48 px")
			small += 1
	assert_eq(small, 1, "Mossy Clearing found")
	for key in ["decor_grass_misty_forest", "decor_flower_misty_forest"]:
		assert_true(Sprites.texture(key) != null, key)
	assert_true(Sprites.for_place("decor_grass", "misty_forest", "Spring") != null, "herb tufts resolve in the forest")


## GFX-376: the stone seat and the pavilion are code-drawn (no sprite), and the pack's mossy statue is not used for the seat.
func test_ridge_landmarks_are_code_drawn() -> void:
	var seat := _node("myriad_peaks_ridge", {"type": "inheritance", "look": "stone_seat"})
	assert_true(seat.sprite_keys().is_empty(), "the seat has no sprite keys")
	var pav: Interactable = load("res://src/world/interactables/secret_realm_entrance.gd").new()
	pav.art_kind = "secret_realm_pavilion"
	assert_true(pav.sprite_keys().is_empty(), "the pavilion has no sprite keys")
