extends TestCase
## GFX-492: Misty Forest from where the player stands: fir trees, moss/litter floor patches, a jetty that stops at mid-pond.

func test_misty_forest_uses_fir_and_floor_patches() -> void:
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["misty_forest"]
	var decor: Dictionary = region["map"]["decor"]
	assert_true((decor["tree_kinds"] as Dictionary).has("fir"))
	assert_true(int(decor["floor_patches"]) > 0)
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		assert_true(Sprites.for_place("decor_tree_fir", "misty_forest", season) != null, "fir sprite " + season)


func test_floor_patches_clear_of_keepouts_and_deterministic() -> void:
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["misty_forest"]
	var keep: Array[Rect2] = []
	for pr in region["map"]["paths"]:
		keep.append(Rect2(float(pr[0]), float(pr[1]), float(pr[2]), float(pr[3])))
	var a := Scenery.floor_patches(region, keep)
	assert_true(a.size() >= 8, "patches placed: %d" % a.size())
	for pt in a:
		var box := Rect2((pt["center"] as Vector2) - Vector2(pt["rx"], pt["ry"]), Vector2(pt["rx"], pt["ry"]) * 2.0)
		for k in keep:
			assert_false(k.intersects(box))
	assert_eq(a, Scenery.floor_patches(region, keep))


func test_floor_patches_knob_validated_and_off_elsewhere() -> void:
	var bad := GameData.new()
	bad.regions = {"x": {"id": "x", "map": {"size": [800, 600], "decor": {"floor_patches": 25}}}}
	var errs := Scenery.validate(bad)
	assert_eq(errs.size(), 1)
	assert_true("floor_patches" in errs[0])
	var plain := {"id": "p", "map": {"size": [800, 600], "ground_style": "grass", "decor": {"floor_patches": 5}}}
	assert_eq(Scenery.floor_patches(plain, [] as Array[Rect2]).size(), 0)


func test_jetty_reaches_at_most_half_across_the_pond() -> void:
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["misty_forest"]
	for lm: Dictionary in region["map"]["landmarks"]:
		if lm["kind"] != "jetty":
			continue
		var lay := Scenery.jetty_layout(region, lm)
		assert_true(bool(lay["on_water"]))
		var r: Rect2 = lay["rect"]
		assert_true(r.size.y <= 60.0 + 1.0, "jetty length %s" % r.size.y)
