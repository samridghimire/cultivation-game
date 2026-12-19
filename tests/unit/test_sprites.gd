extends TestCase
## GFX-001: sprite lookup with placeholder fallback.


func _tex(w: int, h: int) -> ImageTexture:
	return ImageTexture.create_from_image(Image.create(w, h, false, Image.FORMAT_RGBA8))


func test_missing_keys_are_null() -> void:
	assert_true(Sprites.texture("nope") == null)
	for kind in PlaceArt.KINDS:
		if kind not in ["travel", "meditation", "abode", "inheritance"]:  # GFX-328/GFX-340: mapped on purpose
			assert_true(Sprites.texture("place_" + kind) == null, kind)
	assert_true(Sprites.frame("nope", 3) == null)


func test_override_and_clear() -> void:
	var t := _tex(16, 16)
	Sprites.override("zz_test", t)
	assert_true(Sprites.texture("zz_test") == t)
	Sprites.clear_overrides()
	assert_true(Sprites.texture("zz_test") == null)


func test_strip_frames() -> void:
	var img := Image.create(64, 16, false, Image.FORMAT_RGBA8)
	var strip := ImageTexture.create_from_image(img)
	Sprites._set_entry_for_test("zz_strip", {"frames": 4, "fps": 6.0}, strip)
	assert_eq(Sprites.frame_count("zz_strip"), 4)
	assert_eq(Sprites.fps("zz_strip"), 6.0)
	var regions := {}
	for i in 4:
		var f := Sprites.frame("zz_strip", i) as AtlasTexture
		assert_eq(f.get_size(), Vector2(16, 16))
		regions[f.region.position.x] = true
	assert_eq(regions.size(), 4)
	assert_eq((Sprites.frame("zz_strip", 5) as AtlasTexture).region.position.x, 16.0)
	Sprites.clear_overrides()
	assert_true(Sprites.texture("zz_strip") == null)


func test_column_frames_and_scale_for() -> void:
	Sprites._set_entry_for_test("zz_strip", {"frames": 4, "frame_axis": "y", "scale": 3}, _tex(16, 64))
	var f := Sprites.frame("zz_strip", 2) as AtlasTexture
	assert_eq(f.region, Rect2(0, 32, 16, 16))
	assert_eq(Sprites.scale_for("zz_strip"), 3)
	assert_eq(Sprites.scale_for("nope"), Sprites.scale())
	Sprites.clear_overrides()


func test_shipped_player_sheets() -> void:
	for dir in ["down", "up", "left", "right"]:
		for i in 4:
			var f := Sprites.frame("player_" + dir, i)
			assert_true(f != null, dir)
			if f != null:
				assert_eq(f.get_size(), Vector2(16, 16))


func test_json_shape() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	assert_true(parsed is Dictionary)
	var d: Dictionary = parsed
	for k in ["tile_size", "scale", "packs", "sprites"]:
		assert_true(d.has(k), k)
	for key: String in d["sprites"]:
		assert_true(d["sprites"][key].get("path") is String, key)
	assert_eq(Sprites.scale(), int(d["scale"]))
	assert_eq(Sprites.credits().size(), (d["packs"] as Array).size())


func test_first_picks_mapped_key() -> void:
	assert_true(Sprites.first(PackedStringArray(["a_none", "b_none"])) == null)
	var t := _tex(16, 16)
	Sprites.override("b_none", t)
	assert_true(Sprites.first(PackedStringArray(["a_none", "b_none"])) == t)
	Sprites.clear_overrides()


func test_shipped_json_maps_no_world_keys() -> void:
	for key in ["ground", "path", "npc", "ground_qingshi_village", "path_qingshi_village"]:
		assert_true(Sprites.texture(key) == null, key)
	for kind in Scenery.KINDS:
		assert_true(Sprites.texture("decor_" + kind) == null, kind)


func test_world_draws_with_world_sprites() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	gs.current_region = "qingshi_village"
	for mapped in [true, false]:
		Sprites.clear_overrides()
		if mapped:
			for key in ["ground", "path", "npc", "decor_tree", "decor_rock", "decor_grass", "decor_flower"]:
				Sprites.override(key, _tex(16, 16))
		var world: Node = load("res://src/world/world.tscn").instantiate()
		root.add_child(world)
		await (Engine.get_main_loop() as SceneTree).process_frame
		await (Engine.get_main_loop() as SceneTree).process_frame
		assert_true(world.is_inside_tree())
		world.free()
	Sprites.clear_overrides()
	gs.end_session()


func test_gfx013_hooks_fall_back_when_unmapped() -> void:
	for key in ["border", "border_qingshi_village", "festival_stall", "highlight"]:
		assert_true(Sprites.texture(key) == null, key)


func test_gfx013_nine_patch_and_frame_cache() -> void:
	var pairs := Sprites.nine_patch_rects(Vector2(16, 16), Rect2(0, 0, 40, 30), 4.0)
	assert_eq(pairs.size(), 9)
	var area := 0.0
	for pair: Array in pairs:
		area += (pair[0] as Rect2).get_area()
	assert_almost_eq(area, 1200.0)
	assert_true(Sprites.nine_patch_rects(Vector2(16, 16), Rect2(0, 0, 3, 3), 4.0).size() > 0)
	var strip := ImageTexture.create_from_image(Image.create(64, 16, false, Image.FORMAT_RGBA8))
	Sprites._set_entry_for_test("zz_strip", {"frames": 4}, strip)
	assert_true(Sprites.frame("zz_strip", 1) == Sprites.frame("zz_strip", 1))
	assert_true(Sprites.frame("zz_strip", 1) == Sprites.frame("zz_strip", 5))
	assert_true(Sprites.frame("zz_strip", 1) != Sprites.frame("zz_strip", 2))
	Sprites.clear_overrides()


func test_for_place_order() -> void:
	var a := _tex(16, 16)
	var b := _tex(16, 16)
	var c := _tex(16, 16)
	assert_true(Sprites.for_place("zz_t", "r1", "Winter") == null)
	Sprites._set_entry_for_test("zz_t", {}, c)
	assert_true(Sprites.for_place("zz_t", "r1", "Winter") == c)
	Sprites._set_entry_for_test("zz_t_r1", {}, b)
	assert_true(Sprites.for_place("zz_t", "r1", "Winter") == b)
	assert_true(Sprites.for_place("zz_t", "r2", "Winter") == c)
	Sprites._set_entry_for_test("zz_t_r1_winter", {}, a)
	assert_true(Sprites.for_place("zz_t", "r1", "Winter") == a)
	assert_true(Sprites.for_place("zz_t", "r1", "Spring") == b)
	Sprites.clear_overrides()


func test_qingshi_pack_keys_load() -> void:
	var keys: Array[String] = ["decor_tree_round_qingshi_village_spring", "decor_tree_round_qingshi_village_summer", "decor_tree_round_qingshi_village_autumn", "decor_tree_round_qingshi_village_winter", "decor_tree_bamboo_qingshi_village", "decor_rock_qingshi_village", "decor_grass_qingshi_village", "decor_flower_qingshi_village", "landmark_house_qingshi_village"]
	for k in keys:
		var tex := Sprites.texture(k)
		assert_true(tex != null, k)
		if tex is AtlasTexture:
			var at := tex as AtlasTexture
			assert_true(Rect2(Vector2.ZERO, at.atlas.get_size()).encloses(at.region), k + " region fits")
	assert_true(Sprites.for_place("decor_tree_round", "qingshi_village", "Spring") != Sprites.for_place("decor_tree_round", "qingshi_village", "Winter"))
	assert_true(Sprites.for_place("decor_tree_round", "withered_bone_marsh", "Spring") == null, "other regions unchanged")


## GFX-332: the two peak regions draw pack grass and flower tufts as ground decals in every season.
func test_peak_ground_decals_resolve() -> void:
	for region in ["azure_peak", "myriad_peaks_ridge"]:
		for season in ["Spring", "Summer", "Autumn", "Winter"]:
			for base in ["decor_grass", "decor_flower"]:
				assert_true(Sprites.for_place(base, region, season) != null, "%s %s %s" % [base, region, season])


func test_misty_forest_pack_keys_load() -> void:
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		for base in ["decor_tree_round", "decor_tree_pine", "decor_tree_dead", "landmark_pine"]:
			var tex := Sprites.for_place(base, "misty_forest", season)
			assert_true(tex != null, base + " " + season)
			if tex is AtlasTexture:
				var at := tex as AtlasTexture
				assert_true(Rect2(Vector2.ZERO, at.atlas.get_size()).encloses(at.region), base + " fits")
		assert_true(Sprites.for_place("decor_rock", "misty_forest", season) != null)
	assert_true(Sprites.for_place("decor_tree_dead", "misty_forest", "Spring") != Sprites.for_place("decor_tree_dead", "misty_forest", "Autumn"), "bare tree only in autumn")
	for season in ["Spring", "Summer", "Autumn", "Winter"]:  # GFX-325
		assert_true(Sprites.for_place("decor_tree_willow", "misty_forest", season) != null, "willow is pack art in " + season)


## GFX-336: the marsh reed tuft and the Qingshi square's tree and stones resolve in every season.
func test_gfx336_last_clump_keys() -> void:
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		assert_true(Sprites.for_place("marsh_reed", "withered_bone_marsh", season) != null, "marsh reed " + season)
		assert_true(Sprites.for_place("decor_tree_round", "qingshi_village", season) != null, "square tree " + season)
		assert_true(Sprites.for_place("decor_rock", "qingshi_village", season) != null, "square stone " + season)


func test_gfx004_npc_mapping_files_and_pool() -> void:
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	for key: String in parsed["sprites"]:
		assert_true(ResourceLoader.exists(str(parsed["sprites"][key]["path"])), key)
	for region: String in parsed["npc_pools"]:
		for sheet: String in parsed["npc_pools"][region]:
			var prefix := Sprites.ensure_sheet(sheet)
			for dir in ["down", "up", "left", "right"]:
				assert_true(Sprites.frame(prefix + dir, 0) != null, sheet + dir)
	var seen := {}
	for id in ["elder_mo", "xiao_ling", "hunter_ma", "fisher_pei"]:
		var t := Sprites.texture("npc_%s_down" % id)
		assert_true(t != null, id)
		assert_eq(Sprites.frame_count("npc_%s_down" % id), 4)
		seen[Sprites.sheet_id(t as AtlasTexture)] = true
	assert_eq(seen.size(), 4)  # no two named NPCs share a sheet
	assert_eq(Sprites.pool_pick("qingshi_village", "npc_77"), Sprites.pool_pick("qingshi_village", "npc_77"))
	assert_eq(Sprites.pool_pick("no_such_region", "npc_77"), "")


func test_gfx004_npc_draws_frame_zero_when_still() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	var npc: Node = load("res://src/world/interactables/npc.gd").new()
	npc.npc_id = "elder_mo"
	assert_eq(npc.pack_key(), "npc_elder_mo_down")
	assert_true(Sprites.frame(npc.pack_key(), 0) != null)
	npc.free()
	gs.end_session()


func test_gfx320_pools_and_named_sheets_exist() -> void:
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	var pools: Dictionary = parsed["npc_pools"]
	for region in ["misty_forest", "fallen_star_market", "azure_peak", "withered_bone_marsh", "myriad_peaks_ridge"]:
		assert_true((pools[region] as Array).size() >= 4, region)
	for sect in ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]:
		assert_true(pools.has("sect_" + sect), sect)
	for id in ["herbalist_lan", "blood_lotus_xue", "forager_pu", "swordsman_yun", "hermit_gu", "disciple_bai", "patriarch_lin"]:
		for dir in ["down", "up", "left", "right"]:
			assert_true(Sprites.texture("npc_%s_%s" % [id, dir]) != null, id + dir)


func test_gfx320_sect_pick_is_deterministic_and_in_pool() -> void:
	var a := Sprites.sect_pick("azure_cloud_sect", "npc_9")
	assert_eq(a, Sprites.sect_pick("azure_cloud_sect", "npc_9"))
	assert_true(Sprites.pool("sect_azure_cloud_sect").has(a))
	assert_eq(Sprites.sect_pick("no_sect", "npc_9"), "")


func test_gfx321_faceset_for_pack_person_only() -> void:
	var mo: Node = load("res://src/world/interactables/npc.gd").new()
	mo.npc_id = "elder_mo"
	var face := Sprites.faceset_for(mo)
	assert_true(face != null, "Elder Mo has a face")
	assert_eq(face.get_size(), Vector2(38, 38))
	assert_true(mo.portrait_texture() == face, "the portrait is the face")
	mo.free()
	var nobody: Node = load("res://src/world/interactables/npc.gd").new()
	nobody.npc_id = "no_such_person_zz"
	assert_true(Sprites.faceset_for(nobody) == null, "placeholder person: no face")
	nobody.free()
	assert_true(Sprites.faceset_for_key("player_down") != null)
	assert_true(Sprites.faceset_for_key("nope") == null)


func test_gfx321_portrait_box_face_layout() -> void:
	var box := PortraitBox.new()
	var face := Sprites.faceset_for_key("player_down")
	box.set_portrait(face)
	assert_eq(box.column_width(), 38 * 2 + 36)
	box.set_portrait(_tex(16, 20))
	assert_eq(box.column_width(), PortraitBox.COLUMN_WIDTH)
	box.free()


func test_gfx318_player_idle_and_attack_keys_load() -> void:
	for d in ["down", "up", "left", "right"]:
		assert_true(Sprites.frame("player_idle_" + d, 0) != null, "idle " + d)
		assert_true(Sprites.frame("player_attack_" + d, 0) != null, "attack " + d)


func test_gfx318_idle_key_at_zero_velocity() -> void:
	assert_eq(Player.sprite_key(Vector2.ZERO, "left"), "player_idle_left")
	assert_eq(Player.sprite_key(Vector2(5, 0), "right"), "player_right")


func test_gfx318_duel_player_key_strike() -> void:
	assert_eq(DuelStage.player_key(true), "player_attack_right")
	assert_eq(DuelStage.player_key(false), "player_right")

func test_gfx323_pools_and_named_sheets_are_allowlisted() -> void:
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	assert_eq(Sprites.validate_sheets(parsed).size(), 0, str(Sprites.validate_sheets(parsed)))
	for off in ["Caveman", "Eskimo", "Sultan", "Knight", "GladiatorBlue", "CamouflageGreen"]:
		assert_false((parsed["npc_allowed_sheets"] as Array).has(off), off)


func test_gfx323_bad_folder_reports_errors() -> void:
	var bad := {"npc_allowed_sheets": ["Villager"], "npc_pools": {"r": ["Villager", "Caveman"]},
		"sprites": {"npc_x_down": {"path": "res://a/Actor/Character/Sultan/SpriteSheet.png"}}}
	assert_eq(Sprites.validate_sheets(bad).size(), 2)


func test_gfx323_sect_change_changes_pack_key() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	var c: CharacterData = CharacterData.new()
	c.age_days = 30 * Calendar.DAYS_PER_YEAR
	c.sect = {}
	gs.npcs["gfx323_x"] = c
	var npc: Node = load("res://src/world/interactables/npc.gd").new()
	npc.npc_id = "gfx323_x"
	gs.current_region = "qingshi_village"
	var before: String = npc.pack_key()
	c.sect = {"id": "azure_cloud_sect"}
	var after: String = npc.pack_key()
	assert_true(before != after, "sect look: %s vs %s" % [before, after])
	npc.free()
	gs.end_session()


func test_perf041_pack_key_changes_when_npc_turns_12() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Lin Ren", gs.data, seeded_rng(), "male"))
	var c: CharacterData = CharacterData.new()
	c.age_days = 11 * Calendar.DAYS_PER_YEAR
	gs.npcs["perf041_x"] = c
	var npc: Node = load("res://src/world/interactables/npc.gd").new()
	npc.npc_id = "perf041_x"
	gs.current_region = "qingshi_village"
	var child: String = npc.pack_key()
	assert_eq(npc.pack_key(), child, "stable while nothing changes")
	c.age_days = 13 * Calendar.DAYS_PER_YEAR
	assert_true(npc.pack_key() != child, "turning 12 changes the look")
	npc.free()
	gs.end_session()


func test_withered_bone_marsh_pack_keys_load() -> void:  # GFX-325
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		for base in ["decor_tree_dead", "decor_tree_willow", "landmark_pine", "decor_rock"]:
			assert_true(Sprites.for_place(base, "withered_bone_marsh", season) != null, "%s %s" % [base, season])

## GFX-324: beasts from the pack.
func test_beast_sheets_validate_and_load() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(Sprites.PATH))
	assert_eq(Sprites.validate_sheets(parsed).size(), 0, str(Sprites.validate_sheets(parsed)))
	var sheets: Dictionary = (parsed as Dictionary)["beast_sheets"]
	assert_true(sheets.size() > 0)
	for kind: String in sheets:
		for i in 4:
			assert_true(Sprites.beast_frame(sheets[kind], i) != null, kind)


func test_beast_sheet_for_enemy() -> void:
	assert_eq(str(Sprites.beast_sheet_for("wild_boar").get("path", "")).get_file(), "SpriteSheet.png")
	assert_true(str(Sprites.beast_sheet_for("wild_boar").get("path", "")).contains("WildBoar"))
	assert_true(str(Sprites.beast_sheet_for("marsh_eel").get("path", "")).contains("Fish"))
	assert_true(Sprites.beast_sheet_for("fog_antler_stag").is_empty())
	assert_true(Sprites.beast_frame({}, 0) == null)


func test_beast_sheet_validation_rejects_unknown_kind() -> void:
	var bad := {"beast_sheets": {"unicorn": {"path": "res://nope.png", "frame": [16, 16], "layout": "side"}}}
	assert_eq(Sprites.validate_sheets(bad).size(), 2)  # not a kind + missing file


func test_pack_beast_zoom_matches_generated_height() -> void:
	assert_true(absf(DuelStage.pack_beast_zoom(4.5, 16.0) - 4.5) < 0.001)
	assert_true(absf(DuelStage.pack_beast_zoom(4.5, 32.0) - 2.25) < 0.001)


func test_beast_height_validated() -> void:  # GFX-326
	var path := "res://assets/third_party/ninja_adventure/Actor/Animal/WildBoar/SpriteSheet.png"
	var ok := {"beast_sheets": {"boar": {"path": path, "frame": [17, 16], "layout": "side", "height": 0.8}}}
	assert_eq(Sprites.validate_sheets(ok).size(), 0)
	ok["beast_sheets"]["boar"]["height"] = 5.0
	assert_eq(Sprites.validate_sheets(ok).size(), 1)


func test_azure_peak_and_myriad_ridge_pack_keys_load() -> void:  # GFX-327
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		for base in ["decor_tree_pine", "landmark_pine", "decor_rock"]:
			for region in ["azure_peak", "myriad_peaks_ridge"]:
				assert_true(Sprites.for_place(base, region, season) != null, "%s %s %s" % [base, region, season])
		assert_true(Sprites.for_place("decor_tree_bamboo", "azure_peak", season) != null, "bamboo " + season)
		assert_true(Sprites.for_place("decor_tree_dead", "myriad_peaks_ridge", season) != null, "dead " + season)


## GFX-330: the peaks' crag, stone and cliff keys are pack art in every season, and the strip fallback stays generic.
func test_gfx330_peak_rock_keys() -> void:
	for region in ["azure_peak", "myriad_peaks_ridge"]:
		for season in ["Spring", "Summer", "Autumn", "Winter"]:
			for base in ["crag", "mound", "landmark_cliff", "landmark_cliff_alt"]:
				var tex := Sprites.for_place(base, region, season)
				assert_true(tex != null, "%s %s %s" % [base, region, season])
				if tex is AtlasTexture:
					var at := tex as AtlasTexture
					assert_true(Rect2(Vector2.ZERO, at.atlas.get_size()).encloses(at.region), base + " fits")
	assert_true(Sprites.for_place("crag", "qingshi_village", "Spring") == null, "crag art only on the peaks")


## GFX-328: every region's exit signpost is pack art (place_travel), one for all regions.
func test_exit_signpost_resolves() -> void:
	var tex := Sprites.for_place("place_travel", "misty_forest", "winter")
	assert_true(tex != null, "place_travel maps a pack sign")
	assert_true(tex.get_size() == Vector2(16, 13), "signpost region size")


func test_gfx331_named_npc_strike_and_idle_frames() -> void:
	assert_eq(DuelStage.named_prefix("elder_mo"), "npc_elder_mo_")
	assert_eq(DuelStage.named_prefix("nobody_here"), "")
	for d in ["down", "up", "left", "right"]:
		assert_true(Sprites.frame("npc_elder_mo_attack_" + d, 0) != null, "attack " + d)
		assert_true(Sprites.frame("npc_elder_mo_idle_" + d, 0) != null, "idle " + d)
	var stage := DuelStage.new()
	stage.setup("elder_mo", [])
	var rest: Texture2D = stage._foe_tex()
	stage._striking[1] = true
	var hit: Texture2D = stage._foe_tex()
	assert_true(rest != null and hit != null and rest != hit, "named foe strikes with its own frame")
	stage.free()


func test_gfx338_every_npc_has_named_sheet_and_face() -> void:
	var npcs: Array = (JSON.parse_string(FileAccess.get_file_as_string("res://data/npcs.json")) as Dictionary)["npcs"]
	var by_region := {}
	var npc_script := preload("res://src/world/interactables/npc.gd")
	for n: Dictionary in npcs:
		var id := String(n["id"])
		var t := Sprites.texture("npc_%s_down" % id)
		assert_true(t != null, id + " has a named sheet")
		assert_eq(Sprites.frame_count("npc_%s_down" % id), 4)
		assert_true(Sprites.texture("npc_%s_idle_down" % id) != null and Sprites.texture("npc_%s_attack_down" % id) != null, id + " idle/attack")
		assert_true(npc_script.face_for_id(id) != null, id + " has a face")
		var sheet := Sprites.sheet_id(t as AtlasTexture) if t is AtlasTexture else ""
		var key := String(n["region"]) + sheet
		assert_false(by_region.has(key), id + " shares a sheet in its region")
		by_region[key] = true


## GFX-335: both peaks have their own Autumn trees and Winter snow-capped rocks, distinct from the Spring ones.
func test_peak_seasonal_keys() -> void:
	for rid in ["azure_peak", "myriad_peaks_ridge"]:
		for base in ["decor_tree_pine", "landmark_pine"]:
			var spring := Sprites.for_place(base, rid, "Spring")
			var autumn := Sprites.for_place(base, rid, "Autumn")
			assert_true(autumn != null, "%s %s autumn" % [base, rid])
			assert_true(autumn != spring, "%s %s autumn differs" % [base, rid])
		for base in ["crag", "mound", "decor_rock"]:
			var winter := Sprites.for_place(base, rid, "Winter")
			assert_true(winter != null, "%s %s winter" % [base, rid])
			assert_true(winter != Sprites.for_place(base, rid, "Summer"), "%s %s winter differs" % [base, rid])


## GFX-373: the peaks' pine groves have single-pine and bare-tree variants in every season, so the three-pine clump is not stamped everywhere.
func test_peak_grove_variants_resolve() -> void:
	for rid in ["azure_peak", "myriad_peaks_ridge"]:
		for season in ["Spring", "Summer", "Autumn", "Winter"]:
			for base in ["landmark_pine", "landmark_pine_alt1", "landmark_pine_alt2"]:
				assert_true(Sprites.for_place(base, rid, season) != null, "%s %s %s" % [base, rid, season])
		assert_true(Sprites.for_place("landmark_pine_alt1", rid, "Spring") != Sprites.for_place("landmark_pine", rid, "Spring"), "single pine differs from the clump")


## GFX-402: Qingshi's round trees no longer stand on bright orange (fire-coloured) trunks.
func test_qingshi_trees_have_no_orange_trunk() -> void:
	for season in ["spring", "summer", "winter"]:
		var tex: Texture2D = Sprites.texture("decor_tree_round_qingshi_village_" + season)
		assert_true(tex != null, "tree texture " + season)
		var img := tex.get_image()
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				assert_false(c.a > 0.5 and c.to_html(false) == "e46d3a", "%s has orange pixel at %d,%d" % [season, x, y])


func test_gfx409_mortal_villagers_never_draw_masked_sheets() -> void:
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	var masked: Array = parsed["masked_sheets"]
	assert_true(masked.has("Villager2"))
	assert_true(masked.size() >= 5)
	assert_eq(Sprites.validate_sheets(parsed), [] as Array[String])
	for region: String in parsed["npc_pools"]:
		if region.begins_with("sect_"):
			continue
		for i in 60:
			var sheet := Sprites.pool_pick(region, "npc_%d" % i)
			assert_true(sheet != "" and not masked.has(sheet), "%s npc_%d -> %s" % [region, i, sheet])


func test_gfx412_sheet_recolor_applies_and_validates() -> void:
	var path := "res://assets/third_party/ninja_adventure/Actor/Character/Villager/SpriteSheet.png"
	var rc: Variant = Sprites.sheet_recolor_for(path)
	assert_true(rc is Dictionary, "Villager has a sheet_recolor")
	var key := Sprites.ensure_sheet("Villager") + "idle_down"
	var tex := Sprites.texture(key)
	assert_true(tex != null)
	var img := tex.get_image()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				assert_false(c.to_html(false) == "ef914f", "old orange skin gone")
	assert_true(Sprites.sheet_recolor_for("res://x/Actor/Character/Caveman/SpriteSheet.png") == null)
	var bad := {"npc_allowed_sheets": ["Villager"], "sheet_recolor": {"Villager": {"from": ["zz"], "to": ["112233"]}, "Sultan": {"from": ["112233"], "to": ["445566"]}}}
	assert_eq(Sprites.validate_sheets(bad).size(), 2)


## REVIEW (GFX-412): the dialogue portrait of a recoloured sheet gets the same fix as the walking sheet.
func test_gfx412_faceset_shares_sheet_recolor() -> void:
	var face := Sprites.faceset_for_key(Sprites.ensure_sheet("Villager") + "down")
	assert_true(face != null, "Villager has a face")
	var img := face.get_image()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				assert_false(c.to_html(false) in ["ef914f", "d14b34"], "old orange skin / red hair gone from the face")


func test_gfx412_every_non_sect_pool_has_three_mortal_looks() -> void:
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	for region: String in parsed["npc_pools"]:
		if region.begins_with("sect_"):
			continue
		assert_true(Sprites.mortal_sheets(Sprites.pool(region)).size() >= 3, region)


## GFX-417: no sunflower frame in Spring in any start region except the marsh's own recoloured flower; Summer too (houses draw their own).
func test_spring_flowers_are_not_sunflowers() -> void:
	for region in ["qingshi_village", "misty_forest", "fallen_star_market", "azure_peak", "myriad_peaks_ridge"]:
		for season in ["Spring", "Summer"]:
			var key := "decor_flower_%s_%s" % [region, season.to_lower()]
			assert_true(Sprites.for_place("decor_flower", region, season) != null, key + " resolves")
			var entry: Dictionary = Sprites._entry(key)
			assert_false(entry.is_empty(), key + " has its own entry")
			assert_true(entry.get("region", []) != [0, 176, 16, 16], key + " is not the sunflower frame")


## GFX-422: the market's masked brokers (NinjaGray, Inspector) lose the orange-red face colour.
func test_gfx422_market_brokers_recoloured() -> void:
	for sheet in ["NinjaGray", "Inspector"]:
		var rc: Variant = Sprites.sheet_recolor_for("res://x/Actor/Character/%s/SpriteSheet.png" % sheet)
		assert_true(rc is Dictionary, sheet + " has a sheet_recolor")
		assert_true((rc as Dictionary)["from"].has("d14b34"), sheet + " recolours the red face tone")


## GFX-448: generic person foes wear a pack sheet on the fight stage; beasts and undead keep their art.
func test_gfx448_person_foes_resolve_a_sheet() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var ids := ["mountain_bandit", "road_deserter", "rogue_cultivator", "roadside_rogue_cultivator", "caravan_raider",
		"blood_lotus_raider", "azure_cloud_raider", "azure_outer_novice", "blood_outer_reaver", "pavilion_outer_clerk",
		"well_bandit", "garden_poacher", "salt_road_captain", "black_ferry_ringleader", "village_boxer", "wandering_boxer",
		"drunk_bully_disciple", "market_debt_collector", "bandit_chieftain", "bandit_lord"]
	for id: String in ids:
		var tags: Array = (gs.data.enemies[id] as Dictionary).get("tags", []) as Array
		assert_true(Sprites.foe_look_sheet(id, tags) != "", id)
		var stage := DuelStage.new()
		stage.setup(id, tags)
		assert_true(stage._foe_tex() != null and stage._foe_sheet != "", id + " draws a pack figure")
		stage.free()
	assert_eq(Sprites.foe_look_sheet("wild_boar", ["beast"]), "")
	assert_eq(Sprites.foe_look_sheet("drowned_venom_husk", ["undead"]), "")
	assert_eq(Sprites.foe_look_sheet("marsh_corpse_puppet", []), "")
	assert_eq(Sprites.foe_look_sheet("sword_mound_shade", ["cultivator"]), "")


## GFX-457: an explicit foe_look_by_enemy entry wins over the id word filter.
func test_gfx457_explicit_look_beats_word_filter() -> void:
	assert_true(Sprites.foe_look_sheet("golden_abacus_guardian", []) != "")
	assert_true(Sprites.foe_look_sheet("ghost_banner_lord", ["cultivator"]) != "")
	assert_eq(Sprites.foe_look_sheet("some_unmapped_ghost", []), "")


func test_gfx448_validation_catches_bad_looks() -> void:
	var bad := {"npc_allowed_sheets": ["Villager"], "foe_sheets": {"bandit": "Caveman"},
		"foe_look_by_enemy": {"mountain_bandit": "ghost_look"}}
	assert_eq(Sprites.validate_sheets(bad).size(), 2)  # sheet not allowed + unknown look


## C-521: every person foe (not a beast, undead, puppet, ghost or construct) resolves a pack look on the fight stage.
func test_c521_every_person_foe_has_a_look() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	## Person-like foes the id filter in foe_look_sheet skips on purpose (spirit, puppet-like or ghost-named).
	var exempt := ["azure_grand_elder_shadow"]
	for id: String in gs.data.enemies:
		var tags: Array = (gs.data.enemies[id] as Dictionary).get("tags", []) as Array
		if tags.has("beast") or tags.has("undead"):
			continue
		var sheet := Sprites.foe_look_sheet(id, tags)
		if sheet == "":
			var skipped := false
			for word: String in ["shade", "husk", "puppet", "ghost", "colossus", "construct", "guardian"]:
				skipped = skipped or id.contains(word)
			assert_true(skipped or exempt.has(id), id + " is a person foe with no look")
	for id: String in ["void_tribunal_censor", "blood_sea_deacon", "heavenly_mandate_elder", "hidden_tribulation_elder"]:
		assert_true(Sprites.foe_look_sheet(id, ["cultivator"]) != "", id)
