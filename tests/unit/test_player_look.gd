extends TestCase
## VIS-001: the player's placeholder look follows sect, alignment and realm.


func _character() -> CharacterData:
	return CharacterFactory.create("Look", data(), seeded_rng())


func test_rogue_mortal_has_default_robe_and_no_aura() -> void:
	var c := _character()
	c.sect = {}
	c.realm_index = 0
	c.alignment = 0
	var look := PlayerLook.of(c, data())
	assert_eq(look["robe"], PlayerLook.ROGUE_ROBE)
	assert_eq(look["sash"], PlayerLook.SASH_COLORS["neutral"])
	assert_eq(look["aura_rings"], 0)


func test_sect_members_wear_the_sect_robe() -> void:
	var c := _character()
	for sect: SectDef in data().sects.values():
		c.sect = {"id": sect.id, "rank": 0, "contribution": 0}
		assert_eq(PlayerLook.of(c, data())["robe"], Color(sect.robe_color), sect.id)


func test_every_sect_has_a_valid_robe_color() -> void:
	for sect: SectDef in data().sects.values():
		assert_true(Color.html_is_valid(sect.robe_color), "%s robe_color" % sect.id)


func test_sash_follows_alignment_tier() -> void:
	var c := _character()
	c.alignment = data().alignment_min
	assert_eq(PlayerLook.of(c, data())["sash"], PlayerLook.SASH_COLORS["demonic"])
	c.alignment = data().alignment_max
	assert_eq(PlayerLook.of(c, data())["sash"], PlayerLook.SASH_COLORS["righteous"])


func test_aura_grows_with_realm_and_caps() -> void:
	var c := _character()
	c.realm_index = 1
	var low := PlayerLook.of(c, data())
	assert_eq(low["aura_rings"], 1)
	assert_eq(low["aura"], PlayerLook.AURA_LOW)
	c.realm_index = 99
	var high := PlayerLook.of(c, data())
	assert_eq(high["aura_rings"], PlayerLook.MAX_AURA_RINGS)
	assert_true((high["aura"] as Color).is_equal_approx(PlayerLook.AURA_HIGH), "gold aura at the cap")


func test_rank_trim_by_sect_rank() -> void:
	var c := _character()
	c.sect = {}
	assert_eq(PlayerLook.of(c, data())["trim"].a, 0.0)
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	assert_eq(PlayerLook.of(c, data())["trim"].a, 0.0)
	for r in [1, 2, 3, 5]:
		c.sect["rank"] = r
		assert_eq(PlayerLook.of(c, data())["trim"], PlayerLook.RANK_TRIM[mini(r, 3) - 1], "rank %d" % r)


func test_pixel_figure_shows_trim_and_caches() -> void:
	var base := {"robe": Color("3060a0"), "sash": Color("9a9a9a")}
	var trimmed := base.duplicate()
	trimmed["trim"] = PlayerLook.RANK_TRIM[0]
	var a := PixelFigure.frame(base, "down", 0)
	var b := PixelFigure.frame(trimmed, "down", 0)
	assert_true(a != b)
	assert_true(PixelFigure.frame(trimmed, "down", 0) == b)
	var hem_differs := false
	for x in 16:
		if a.get_image().get_pixel(x, 17) != b.get_image().get_pixel(x, 17):
			hem_differs = true
	assert_true(hem_differs, "hem row takes the trim colour")


func test_gfx342_sprite_key_follows_gender() -> void:
	for d in ["down", "up", "left", "right"]:
		assert_eq(Player.sprite_key(Vector2.ZERO, d, "female"), "player_f_idle_" + d)
		assert_eq(Player.sprite_key(Vector2(3, 0), d, "female"), "player_f_" + d)
		assert_eq(Player.sprite_key(Vector2.ZERO, d, "male"), "player_idle_" + d)
		assert_eq(Player.sprite_key(Vector2(3, 0), d), "player_" + d)


func test_gfx342_portrait_is_a_pack_face_for_both_genders() -> void:
	var c := _character()
	for g in ["male", "female"]:
		c.gender = g
		var tex := PlayerLook.portrait(c, data())
		assert_true(tex != null and tex.get_size().x >= 30, "face for " + g)
	c.gender = "male"
	var male_face := PlayerLook.face(c)
	c.gender = "female"
	assert_true(PlayerLook.face(c) != male_face, "the woman has her own face")


func test_sheet_prefix_follows_gender_on_stage_and_vignettes() -> void:
	# [REVIEW] GFX-342: the duel stage and the sect vignettes draw the same gendered sheet as the world sprite.
	var c := _character()
	c.gender = "female"
	assert_eq(PlayerLook.sheet_prefix(c), "player_f_")
	assert_eq(DuelStage.player_key(true, PlayerLook.sheet_prefix(c)), "player_f_attack_right")
	assert_eq(DuelStage.player_key(false, PlayerLook.sheet_prefix(c)), "player_f_right")
	c.gender = "male"
	assert_eq(PlayerLook.sheet_prefix(c), "player_")
	assert_eq(DuelStage.player_key(false, PlayerLook.sheet_prefix(c)), "player_right")


const WOMEN_SECT_SHEETS: Array[String] = ["azure_cloud_sect", "myriad_treasure_pavilion", "blood_lotus_sect"]


func test_gfx351_sect_member_walks_in_the_sect_sheet() -> void:
	var c := _character()
	for g in ["male", "female"]:
		c.gender = g
		c.sect = {}
		var base := PlayerLook.sheet_prefix(c)
		assert_true(base in ["player_", "player_f_"], "rogue keeps the villager sheet")
		for s in data().sects.values():
			c.sect = {"id": s.id, "rank": 0}
			var prefix := PlayerLook.sheet_prefix(c)
			# GFX-356: a woman has her own sheet for the sects where an allowed pack sheet fits the robe; Blood Lotus has a recoloured one (GFX-356b).
			var want := "player_f_%s_" % s.id if g == "female" and s.id in WOMEN_SECT_SHEETS else "player_%s_" % s.id
			assert_eq(prefix, want, "%s %s" % [g, s.id])
			for d in ["down", "up", "left", "right"]:
				assert_true(Sprites.frame(prefix + d, 0) != null and Sprites.frame(prefix + "idle_" + d, 0) != null and Sprites.frame(prefix + "attack_" + d, 0) != null, "%s %s frames" % [s.id, d])
				assert_eq(Player.sprite_key(Vector2(3, 0), d, g, prefix), prefix + d)
				assert_eq(Player.sprite_key(Vector2.ZERO, d, g, prefix), prefix + "idle_" + d)
		c.sect = {"id": "no_such_sect", "rank": 0}
		assert_eq(PlayerLook.sheet_prefix(c), base, "a sect with no sheet falls back")
		c.sect = {}
		assert_eq(PlayerLook.sheet_prefix(c), base, "leaving the sect returns the villager sheet")


func test_gfx356b_blood_lotus_woman_is_the_recoloured_woman_sheet() -> void:
	var red := Sprites.frame("player_f_blood_lotus_sect_idle_down", 0)
	var src := Sprites.frame("player_f_azure_cloud_sect_idle_down", 0)
	assert_true(red != null and src != null, "both resolve")
	var a := red.get_image()
	var b := src.get_image()
	assert_eq(a.get_size(), b.get_size())
	var changed := 0
	for y in a.get_height():
		for x in a.get_width():
			var pa := a.get_pixel(x, y)
			var pb := b.get_pixel(x, y)
			if pa != pb:
				changed += 1
				assert_true(pb.to_html(false) in ["548789", "79b8ce"], "only listed colours change")
			assert_eq(pa.a, pb.a)
	assert_true(changed > 20, "robe pixels recoloured")
	var c := _character()
	c.gender = "female"
	c.sect = {"id": "blood_lotus_sect", "rank": 0}
	assert_eq(PlayerLook.sheet_prefix(c), "player_f_blood_lotus_sect_")


func test_gfx356b_recolor_validation() -> void:
	assert_eq(Sprites.recolor_errors("x", {"from": ["548789"], "to": ["8b1e2d"]}).size(), 0)
	assert_true(Sprites.recolor_errors("x", {"from": ["548789"], "to": []}).size() > 0, "unequal")
	assert_true(Sprites.recolor_errors("x", {"from": ["zzzzzz"], "to": ["8b1e2d"]}).size() > 0, "bad hex")


func test_gfx462_male_sect_member_keeps_the_villager_face_in_a_sect_robe() -> void:
	var c := _character()
	c.gender = "male"
	var villager := Sprites.look_signature("player_down").split("|")[0]
	for s in data().sects.values():
		c.sect = {"id": s.id, "rank": 0}
		var key := PlayerLook.sheet_prefix(c) + "down"
		var sig := Sprites.look_signature(key)
		assert_eq(sig.split("|")[0], villager, "%s man wears the player's own sheet" % s.id)
		assert_true(not sig.ends_with("|"), "%s robe is recoloured" % s.id)
	c.sect = {}
	assert_eq(PlayerLook.sheet_prefix(c), "player_")


func test_gfx462_foe_never_wears_the_players_sheet() -> void:
	var mine := "res://assets/third_party/ninja_adventure/Actor/Character/Villager3/SpriteSheet.png"
	assert_true(Sprites.foe_sheet_avoiding(mine, mine) != mine, "same path -> another sheet")
	var other := "res://assets/third_party/ninja_adventure/Actor/Character/NinjaBlue/SpriteSheet.png"
	assert_eq(Sprites.foe_sheet_avoiding(mine, other), other)


func test_sprite_outline_offsets_are_one_sprite_pixel() -> void:
	var offs := Player.outline_offsets(2.0)  # GFX-513
	assert_eq(offs.size(), 4)
	for d: Vector2 in offs:
		assert_eq(absf(d.x) + absf(d.y), 2.0)


func test_outline_is_dark_on_snow() -> void:
	assert_eq(Player.outline_color(false), Player.OUTLINE_COLOR)  # WU-808
	assert_true(Player.outline_color(true).v < 0.3)
