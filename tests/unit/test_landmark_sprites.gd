extends TestCase
## GFX-340: landmarks and village stones come from pack art; sprite keys are region/season aware.


func test_sprite_keys_order_for_misty_rift() -> void:
	var node := SecretRealmEntrance.new()
	node.art_kind = "secret_realm_rift"
	node.region_id = "misty_forest"
	node.season = "Spring"
	assert_eq(Array(node.sprite_keys()), ["place_secret_realm_rift_misty_forest_spring", "place_secret_realm_rift_misty_forest", "place_secret_realm_rift"])
	node.free()


func test_landmark_sprites_resolve() -> void:
	for k in ["place_meditation", "place_meditation_misty_forest", "place_abode", "place_inheritance", "decor_stone", "decor_stone_alt"]:
		assert_true(Sprites.first(PackedStringArray([k])) != null, k)
	var data := data()
	var looks := {}
	for r in data.regions.values():
		for p in r.get("places", []):
			if p.get("type", "") == "secret_realm":
				looks[String(p.get("look", "rift"))] = true
	assert_true(looks.size() > 0)
	for l in looks:
		if l == "seal":  # GFX-361: the seal is the carved round stone in pixel art, not a pack crop
			continue
		assert_true(Sprites.first(PackedStringArray(["place_secret_realm_" + l])) != null, l)


func test_village_stones_are_small() -> void:
	var tex := Sprites.for_place("decor_stone", "qingshi_village", "Spring")
	assert_true(tex != null and tex.get_size().y <= 16.0)
	for m in PlaceArt.rubble_rects(Vector2(110, 70), "qingshi_village", "Spring", 5):
		assert_true(m.size.y <= 16.0 * Sprites.scale())
