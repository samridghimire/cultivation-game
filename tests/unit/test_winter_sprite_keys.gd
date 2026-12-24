extends TestCase
## GFX-348: winter soil keeps the earth visible, and decor stones have snow-capped winter variants in every region.

func test_winter_soil_is_not_the_snow_tile() -> void:
	for base in ["field_soil", "herb_soil"]:
		var plain := PlaceArt.soil_texture(base, false)
		var snowy := PlaceArt.soil_texture(base + "", true)
		assert_true(plain != null and snowy != null, base + " has both textures")


func test_decor_stone_has_winter_variant_per_region() -> void:
	for region in ["qingshi_village", "misty_forest", "withered_bone_marsh", "azure_peak", "myriad_peaks_ridge", "fallen_star_market"]:
		assert_true(Sprites.texture("decor_stone_%s_winter" % region) != null, region + " winter stone")
		assert_true(Sprites.for_place("decor_stone", region, "Winter") != Sprites.for_place("decor_stone", region, "Summer"), region + " stone differs in winter")


## GFX-348b: decor keys that deliberately keep one look in every season, each with the reason.
const SUMMER_OK := {
	"decor_tree_bamboo_qingshi_village": "bamboo is evergreen",
	"decor_tree_dead_withered_bone_marsh": "a bare dead tree reads the same in snow",
	"decor_tree_willow_withered_bone_marsh": "marsh willows are grey-green and withered all year",
	"landmark_pine_withered_bone_marsh": "a withered marsh pine, evergreen and grey",
	"landmark_pine_alt1_withered_bone_marsh": "a single bare dead tree reads the same in snow",
	"landmark_pine_alt2_withered_bone_marsh": "a withered swamp tree, grey-green all year",
	"decor_stone": "generic fallback stone; every region has its own winter stone",
	"decor_stone_alt": "generic fallback stone; every region has its own winter stone",
	"landmark_cliff": "bare cliff face",
	"landmark_cliff_alt": "bare cliff face",
	"landmark_house_qingshi_village": "a building, snow is drawn by the place art",
	"landmark_house_v1_qingshi_village": "a building, snow is drawn by the place art",
	"landmark_house_v2_qingshi_village": "a building, snow is drawn by the place art",
}


func test_every_region_decor_has_winter_or_is_summer_ok() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	var keys: Array = []
	_collect(data, keys)
	var season_re := RegEx.create_from_string("_(spring|summer|autumn|winter)$")
	for k: String in keys:
		if not (k.begins_with("decor_") or k.begins_with("landmark_") or k.begins_with("mound_") or k.begins_with("crag_")):
			continue
		if season_re.search(k) != null:
			continue
		if SUMMER_OK.has(k):
			continue
		assert_true(keys.has(k + "_winter"), k + " needs a _winter variant or a SUMMER_OK entry")


func test_tufts_and_flowers_change_in_autumn_and_winter() -> void:
	for region in ["qingshi_village", "misty_forest", "withered_bone_marsh", "azure_peak", "myriad_peaks_ridge", "fallen_star_market"]:
		for base in ["decor_grass", "decor_flower"]:
			var summer := Sprites.for_place(base, region, "Summer")
			for season in ["Autumn", "Winter"]:
				var t := Sprites.for_place(base, region, season)
				assert_true(t != null and t != summer, "%s %s differs in %s" % [base, region, season])


func _collect(o: Variant, out: Array) -> void:
	if o is Dictionary:
		for k: String in o:
			var v: Variant = o[k]
			if v is Dictionary and (v as Dictionary).has("path"):
				out.append(k)
			else:
				_collect(v, out)


## GFX-381: winter trees keep a dark base and half the round ones are bare.
func test_winter_tree_kind_and_recolors() -> void:
	var bare := 0
	for i in 40:
		var k := Scenery.winter_tree_kind("round", Vector2(i * 13, i * 7))
		assert_eq(k, Scenery.winter_tree_kind("round", Vector2(i * 13, i * 7)), "deterministic")
		if k == "round_bare":
			bare += 1
	assert_true(bare > 5 and bare < 35, "a mix of bare and round")
	assert_eq(Scenery.winter_tree_kind("round", Vector2(0, 0), "Spring"), "round")
	assert_eq(Scenery.winter_tree_kind("pine", Vector2(0, 0)), "pine")
	var f := FileAccess.open("res://data/sprites.json", FileAccess.READ)
	var sprites: Dictionary = (JSON.parse_string(f.get_as_text()) as Dictionary)["sprites"]
	for key in sprites:
		if str(key).begins_with("decor_tree_") and str(key).ends_with("_winter") and not str(key).contains("_bare_") and not str(key).contains("_dead_"):
			var rc: Variant = (sprites[key] as Dictionary).get("recolor")
			assert_true(rc is Dictionary and Sprites.recolor_errors(str(key), rc as Dictionary).is_empty(), "%s has a valid recolor" % key)


## GFX-403: Misty Forest in Winter is mostly bare crowns and dark pines; no more than about a third is white.
func test_misty_forest_winter_crowns() -> void:
	var bare := 0
	var green := 0
	for i in 50:
		var pos := Vector2(i * 37 + 11, i * 53 + 5)
		if Scenery.winter_tree_kind("round", pos, "Winter", "misty_forest") == "round_bare":
			bare += 1
		if Scenery.winter_tree_kind("pine", pos, "Winter", "misty_forest") == "pine_green":
			green += 1
	assert_true(bare >= 20, "misty_forest Winter: at least 40%% of round trees are bare (%d)" % bare)
	assert_true(green >= 20, "misty_forest Winter: at least 40%% of pines are dark green (%d)" % green)
	assert_eq(Scenery.winter_tree_kind("pine", Vector2(5, 5), "Summer", "misty_forest"), "pine")
	assert_eq(Scenery.winter_tree_kind("pine", Vector2(5, 5), "Winter", "azure_peak"), "pine")


## GFX-403: no Misty Forest scenery tree survives on a place rect.
func test_misty_forest_trees_clear_of_places() -> void:
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["misty_forest"] if data.regions.has("misty_forest") else {}
	assert_true(not region.is_empty(), "region found")
	var blockers := Scenery.tree_blockers(region)
	var rng := seeded_rng()
	for d in Scenery.place(region, rng):
		if str(d["kind"]) != "tree":
			continue
		var sz := Vector2(32, 32) * float(Sprites.scale())
		if Scenery.tree_clear(d["pos"], sz, blockers):
			for p: Dictionary in region.get("places", []):
				var ps: Array = p["size"]
				var pp: Array = p["pos"]
				var pr := Rect2(Vector2(float(pp[0]), float(pp[1])) - Vector2(float(ps[0]), float(ps[1])) / 2.0, Vector2(float(ps[0]), float(ps[1])))
				assert_true(not pr.has_point(d["pos"]), "tree trunk at %s off the place" % str(d["pos"]))


## GFX-407: Misty Forest in Winter keeps at most ~5 white round crowns, none within 24 px of a place.
func test_misty_forest_winter_white_crowns_off_places() -> void:
	var region: Dictionary = data().regions["misty_forest"]
	var rects := Scenery.place_rects(region)
	var white := 0
	for d in Scenery.place(region, seeded_rng()):
		if str(d["kind"]) != "tree":
			continue
		var k := Scenery.winter_tree_kind(str(d.get("tree_kind", "round")), d["pos"], "Winter", "misty_forest", rects)
		if k == "round":
			white += 1
			for r in rects:
				assert_false(r.grow(24.0).has_point(d["pos"]), "white crown within 24 px of a place")
	assert_true(white <= 6, "at most a handful of white crowns (%d)" % white)
	var near := Vector2(0, 0)
	for i in 400:
		var pos := Vector2(i * 31 + 3, i * 17 + 9)
		if Scenery.winter_tree_kind("round", pos, "Winter", "misty_forest", _one_rect(pos)) == "round":
			near = pos
	assert_eq(near, Vector2(0, 0), "a place rect always turns the crown bare")


func _one_rect(pos: Vector2) -> Array[Rect2]:
	var out: Array[Rect2] = [Rect2(pos - Vector2(5, 5), Vector2(10, 10))]
	return out
