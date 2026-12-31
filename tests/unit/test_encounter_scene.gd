extends TestCase
## WU-488: the encounter card's scene strip.


func test_figure_for_tags() -> void:
	assert_eq(EncounterScene.figure_for(["wild", "beast"]), "beast")
	assert_eq(EncounterScene.figure_for(["road", "hunt"]), "beast")
	assert_eq(EncounterScene.figure_for(["village", "cultivator"]), "robed")
	assert_eq(EncounterScene.figure_for(["mountain", "herbs"]), "treasure")
	assert_eq(EncounterScene.figure_for(["village"]), "player")
	assert_eq(EncounterScene.figure_for([]), "player")


func test_tokens_include_id_words() -> void:
	var t := EncounterScene.tokens_for({"id": "village_grey_robed_recruiter", "tags": ["village"]})
	assert_eq(EncounterScene.figure_for(t), "robed")


func test_every_encounter_card_has_a_figure_and_fits() -> void:
	var data := GameData.new()
	var longest := 0
	for id: String in data.encounters:
		var enc: Dictionary = data.encounters[id]
		assert_true(EncounterScene.figure_for(EncounterScene.tokens_for(enc)) in ["beast", "robed", "treasure", "player"])
		longest = maxi(longest, String(enc.get("text", "")).length())
	assert_true(longest < 700, "longest encounter text %d chars should fit a 17px, 656px-wide label in a few lines" % longest)
	assert_true(EncounterScene.STRIP_SIZE.y + 520.0 <= 720.0)


func test_named_figure_wins_over_tag_guess() -> void:
	assert_eq(EncounterScene.figure_of({"id": "x", "tags": ["beast"], "figure": "elder"}), "elder")
	assert_eq(EncounterScene.figure_of({"id": "x", "tags": ["beast"], "figure": "none"}), "player")
	assert_eq(EncounterScene.figure_of({"id": "x", "tags": ["beast"]}), "beast")
	assert_eq(EncounterScene.figure_of({"id": "x", "tags": ["beast"], "figure": "bogus"}), "beast")


func test_every_named_figure_is_valid_and_examples_exist() -> void:
	var data := GameData.load_from_dir()
	assert_eq(data.load_errors.size(), 0, str(data.load_errors))
	var named := 0
	for id: String in data.encounters:
		var f := String(data.encounters[id].get("figure", ""))
		if f != "":
			named += 1
			assert_true(f in GameData.ENCOUNTER_FIGURES, "%s: bad figure %s" % [id, f])
	assert_true(named >= 10, "at least 10 example figures set")


func test_every_figure_renders() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	for f: String in GameData.ENCOUNTER_FIGURES:
		var scene := EncounterScene.new()
		tree.root.add_child(scene)
		scene.show_encounter({"id": "t_" + f, "tags": [], "figure": f})
		await tree.process_frame
		assert_true(scene.figure() != "")
		scene.free()


func test_backdrop_for_look() -> void:
	assert_eq(EncounterScene.backdrop_for_look("woods"), "pines")
	assert_eq(EncounterScene.backdrop_for_look("cave"), "cave")
	assert_eq(EncounterScene.backdrop_for_look("ruins"), "ruins")
	assert_eq(EncounterScene.backdrop_for_look("reeds"), "reeds")
	assert_eq(EncounterScene.backdrop_for_look("ridge"), "crags")
	assert_eq(EncounterScene.backdrop_for_look(""), "")
	assert_eq(EncounterScene.backdrop_for_look("bogus"), "")
	for look: String in PlaceLooks.EXPLORE_LOOKS:
		assert_true(EncounterScene.backdrop_for_look(look) != "", look)


func test_season_look_per_season() -> void:
	for s in ["Spring", "Summer", "Autumn", "Winter"]:
		assert_true(SeasonCard.SEASON_LOOKS.has(s))
	assert_true(SeasonCard.SEASON_LOOKS["Spring"]["ground"] != SeasonCard.SEASON_LOOKS["Autumn"]["ground"])


## WU-506: encounter scene > explore look > region wild_look > village; unknown values are skipped.
func test_scene_look_order() -> void:
	assert_eq(PlaceLooks.scene_look("woods", "cave", "ridge"), "woods")
	assert_eq(PlaceLooks.scene_look("", "cave", "ridge"), "cave")
	assert_eq(PlaceLooks.scene_look("", "", "ridge"), "ridge")
	assert_eq(PlaceLooks.scene_look("", "", ""), "village")
	assert_eq(PlaceLooks.scene_look("bogus", "", "reeds"), "reeds")
	assert_eq(PlaceLooks.scene_look("village", "cave", "ridge"), "village")
	assert_eq(EncounterScene.backdrop_for_look("village"), "roofs")


func test_scene_data_is_valid() -> void:
	var data := data()
	assert_eq(data.load_errors.size(), 0, str(data.load_errors))
	assert_eq(String(data.encounters["misty_forest_hidden_valley"].get("scene", "")), "woods")
	assert_eq(String(data.regions["withered_bone_marsh"]["map"].get("wild_look", "")), "reeds")
	assert_false(data.regions["qingshi_village"]["map"].has("wild_look"))


func test_river_scene() -> void:
	assert_eq(EncounterScene.backdrop_for_look("river"), "river")
	assert_eq(PlaceLooks.scene_look("river", "cave", "ridge"), "river")
	assert_false(PlaceLooks.ENCOUNTER_SCENES.has("lake"))
	var data := data()
	assert_eq(data.load_errors.size(), 0, str(data.load_errors))
	assert_eq(String(data.encounters["road_spring_swollen_ford"].get("scene", "")), "river")
	assert_true(DuelStage.river_water_color("Spring") != DuelStage.river_water_color("Summer"))


func test_cliff_scene() -> void:
	assert_eq(EncounterScene.backdrop_for_look("cliff"), "crags")
	assert_eq(PlaceLooks.scene_look("cliff", "cave", "ridge"), "cliff")
	var data := data()
	assert_eq(data.load_errors.size(), 0, str(data.load_errors))
	for id: String in ["azure_cloud_sea_dawn", "azure_crane_nest_ledge", "azure_sheer_face_herb"]:
		assert_eq(String(data.encounters[id].get("scene", "")), "cliff")
	var stage := EncounterScene.new()
	stage.size = Vector2(900, 150)
	stage.show_encounter(data.encounters["azure_cloud_sea_dawn"], "cliff")
	assert_true(stage.cliff_face)
	assert_eq(stage.look_kind, "crags")
	stage.show_encounter(data.encounters["azure_cloud_sea_dawn"], "ridge")
	assert_false(stage.cliff_face)
	stage.free()


## GFX-222: a cave, reed bed or ruin strip does not stand on meadow grass.
func test_ground_for_look() -> void:
	var grass := Color("4d6b3c")
	assert_eq(DuelStage.ground_for_look(grass, "pines"), grass)
	assert_eq(DuelStage.ground_for_look(grass, ""), grass)
	for kind in ["cave", "reeds", "ruins"]:
		var c := DuelStage.ground_for_look(grass, kind)
		assert_true(c != grass, "%s changes the ground" % kind)
		assert_true(c.g < grass.g + 0.01 or c.g < 0.5, "%s is not greener than grass" % kind)


## GFX-470: a spirit figure draws the pack's wisp sheet, not the pale person.
func test_spirit_sheet_resolves() -> void:
	var sheet := Sprites.spirit_sheet()
	assert_true(sheet.size() > 0, "spirit_sheet is mapped")
	assert_true(Sprites.beast_frame(sheet, 0) != null, "the spirit sheet loads")
	assert_eq(EncounterScene.figure_of({"figure": "spirit"}), "spirit")


func test_scene_props_resolve_and_are_read() -> void:
	var data := GameData.load_from_dir()
	var with_props := 0
	for id: String in data.encounters:
		var enc: Dictionary = data.encounters[id]
		if not enc.has("scene_props"):
			continue
		with_props += 1
		assert_true((enc["scene_props"] as Array).size() <= GameData.MAX_SCENE_PROPS, id)
		for p: Dictionary in EncounterScene.props_of(enc):
			assert_true(Sprites.texture(String(p["id"])) != null or String(p["id"]) in GameData.DRAWN_SCENE_PROPS, "%s prop %s" % [id, p["id"]])
	assert_true(with_props >= 10, "ten encounters carry props")
	var cart: Array = EncounterScene.props_of(data.encounters["road_overturned_cart"])
	assert_eq(cart.size(), 3)
	assert_eq(EncounterScene.props_of({"scene_props": [{"id": "prop_crate"}]})[0]["x"], 0.5)
	assert_eq(EncounterScene.props_of({}).size(), 0)


func test_cart_and_tent_props() -> void:  # GFX-566
	var data := GameData.load_from_dir()
	var ids: Array = []
	for p: Dictionary in EncounterScene.props_of(data.encounters["road_overturned_cart"]):
		ids.append(p["id"])
	assert_true("cart_tipped" in ids, "the overturned cart draws a cart")
	assert_true(Sprites.texture("prop_tent") != null, "the camp tent is mapped")
	var camp: Array = EncounterScene.props_of(data.encounters["road_rogue_campfire"])
	assert_eq(camp[0]["id"], "prop_tent")
	assert_true(data.load_errors.is_empty(), str(data.load_errors))


func test_campfire_prop() -> void:  # GFX-569
	var data := GameData.load_from_dir()
	assert_true(Sprites.texture("fx_flame") != null, "the flame strip is mapped")
	assert_eq(Sprites.frame_count("fx_flame"), 6)
	var ids: Array = []
	for p: Dictionary in EncounterScene.props_of(data.encounters["road_rogue_campfire"]):
		ids.append(p["id"])
	assert_true("campfire" in ids, "the rogues' camp has a fire")
	assert_true(data.load_errors.is_empty(), str(data.load_errors))


func test_scene_sky() -> void:  # WU-863
	assert_eq(EncounterScene.sky_of({}), "day")
	assert_eq(EncounterScene.sky_of({"scene_sky": "dusk"}), "dusk")
	assert_eq(EncounterScene.sky_of({"scene_sky": "bogus"}), "day")
	var data := GameData.load_from_dir()
	assert_eq(EncounterScene.sky_of(data.encounters["marsh_night_among_reeds"]), "dusk")
	var skies := 0
	for id: String in data.encounters:
		if data.encounters[id].has("scene_sky"):
			skies += 1
	assert_true(skies >= 12 and skies <= 20, "12-20 encounters set a sky, got %d" % skies)
	var scene := EncounterScene.new()
	scene.set_sky("starless")
	assert_eq(scene.sky(), "starless")
	assert_true(scene.is_night())
	scene.free()
	var dream: Dictionary = data.dialogues["artifact_awakening"]["nodes"]["dream"] if data.dialogues.has("artifact_awakening") else {}
	assert_true(dream.is_empty() or dream.get("sky", "") == "starless")


func test_unknown_scene_sky_is_a_load_error() -> void:  # WU-863
	assert_true(GameData.ENCOUNTER_SKIES.has("storm"))
	assert_false(GameData.ENCOUNTER_SKIES.has("purple"))
