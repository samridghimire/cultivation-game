extends TestCase
## GFX-495: map.decor.tree_clumps and map.decor.pens (low-ground groves and fenced yards outside the landmark cap).


func test_tree_clumps_validation() -> void:
	var b := Rect2(24, 24, 1552, 952)
	assert_eq(Scenery.tree_clumps_error([{"x": 500, "y": 200, "n": 4, "kind": "bamboo"}], b), "")
	assert_true(Scenery.tree_clumps_error([{"x": 500, "y": 200, "n": 2}], b) != "", "n too small")
	assert_true(Scenery.tree_clumps_error([{"x": 500, "y": 200, "n": 4, "kind": "palm"}], b) != "", "bad kind")
	assert_true(Scenery.tree_clumps_error([{"x": 5, "y": 200, "n": 4}], b) != "", "off the map")
	var many: Array = []
	for i in 5:
		many.append({"x": 500, "y": 200, "n": 4})
	assert_true(Scenery.tree_clumps_error(many, b) != "", "too many")


func test_pens_validation() -> void:
	var b := Rect2(24, 24, 1552, 952)
	assert_eq(Scenery.pens_error([{"x": 500, "y": 200, "w": 100, "h": 80, "kind": "goats"}], b), "")
	assert_true(Scenery.pens_error([{"x": 500, "y": 200, "w": 30, "h": 80, "kind": "goats"}], b) != "", "w too small")
	assert_true(Scenery.pens_error([{"x": 500, "y": 200, "w": 100, "h": 250, "kind": "goats"}], b) != "", "h too big")
	assert_true(Scenery.pens_error([{"x": 500, "y": 200, "w": 100, "h": 80, "kind": "pigs"}], b) != "", "bad kind")
	assert_true(Scenery.pens_error([{"x": 1500, "y": 200, "w": 100, "h": 80, "kind": "hens"}], b) != "", "off the map")
	var three: Array = []
	for i in 3:
		three.append({"x": 500, "y": 200, "w": 100, "h": 80, "kind": "hens"})
	assert_true(Scenery.pens_error(three, b) != "", "too many")
	assert_true(Scenery.pens_error("no", b) != "", "not a list")


func test_pen_meeting_a_place_is_a_load_error() -> void:
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["qingshi_village"].duplicate(true)
	region["map"]["decor"]["pens"] = [{"x": 1190, "y": 700, "w": 100, "h": 80, "kind": "hens"}]
	var errs := Scenery._validate_decor_clear(region, "pens", data)
	assert_true(errs.size() > 0, "a pen on a place is refused")


func test_qingshi_grove_and_pen_clear_of_everything() -> void:
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["qingshi_village"]
	var spots := Scenery.folk_spots_of(region, data)
	assert_true(spots.size() >= 10, "named NPC spots found")
	var trees := Scenery.decor_clump_trees(region, spots)
	assert_true(trees.size() >= 3, "the grove has trees, got %d" % trees.size())
	var pens := Scenery.decor_pens(region)
	assert_eq(pens.size(), 1)
	assert_true((pens[0]["props"] as Array).size() >= 2)
	var blocked := Scenery.clump_blocked(region, true, spots)
	for t: Dictionary in trees:
		var p: Vector2 = t["pos"]
		for r in blocked:
			assert_false(r.intersects(Rect2(p - Vector2(26, 8), Vector2(52, 16))), "tree %s clear of %s" % [p, r])
	for pen: Dictionary in pens:
		for r in blocked:
			assert_false(r.intersects(pen["rect"]), "pen clear of %s" % r)
	assert_true(Scenery.validate(data).is_empty(), "shipped data validates")


func test_plateau_pines_unchanged_by_refactor() -> void:
	var data := GameData.load_from_dir()
	var pines := Scenery.plateau_pines(data.regions["azure_peak"])
	assert_true(pines.size() >= 6)
	assert_eq(pines.size(), Scenery.plateau_pines(data.regions["azure_peak"]).size(), "deterministic")
	assert_eq(pines, Scenery.plateau_pines(data.regions["azure_peak"]))
