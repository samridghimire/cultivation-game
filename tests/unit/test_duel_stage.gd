extends TestCase

## WU-396: the duel stage above the fight report's bars.
const NPC_PREFIX_PROBE := preload("res://src/world/interactables/npc.gd")

const LINES := ["You face the foe.", "You strike for 5.", "Foe hits you for 3.", "You defeat the foe!"]
const TRACE := [[20, 10], [20, 5], [17, 5], [17, 0]]


func _report() -> CombatReport:
	var r := CombatReport.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(r)
	return r


func test_blow_side() -> void:
	assert_eq(DuelStage.blow_side([20, 10], [20, 5]), 1)
	assert_eq(DuelStage.blow_side([20, 5], [17, 5]), -1)
	assert_eq(DuelStage.blow_side([20, 10], [20, 10]), 0)
	assert_eq(DuelStage.blow_side([], [20, 10]), 0)


func test_skip_dims_the_loser() -> void:
	var r := _report()
	r.show_fight("Foe", true, PackedStringArray(LINES), "", PackedStringArray(), TRACE, 20, 10)
	assert_true(r._stage.visible)
	r.skip()
	assert_eq(r._stage.alpha_of(0), 1.0)
	assert_eq(r._stage.alpha_of(1), 1.0)
	assert_eq(r._stage.dark_of(1), 0.3)
	assert_eq(r._stage.dark_of(0), 0.0)
	r.show_fight("Foe", false, PackedStringArray(LINES), "", PackedStringArray(), TRACE, 20, 10)
	r.skip()
	assert_eq(r._stage.alpha_of(0), 1.0)
	assert_eq(r._stage.dark_of(0), 0.3)
	r.queue_free()


func test_toppled_tilt_depends_on_body() -> void:
	assert_eq(DuelStage.toppled_tilt(false), PI / 2.0)
	assert_eq(DuelStage.toppled_tilt(true), PI / 2.0)  # GFX-033: beasts lie on their side too
	assert_true(DuelStage.FALLEN_DARKEN <= 0.4)


func test_no_trace_hides_stage() -> void:
	var r := _report()
	r.show_fight("Foe", true, PackedStringArray(LINES))
	assert_false(r._stage.visible)
	r.queue_free()


func test_friendly_spar_leaves_both_standing() -> void:
	var r := _report()
	r.show_fight("Foe", true, PackedStringArray(LINES), "", PackedStringArray(), TRACE, 20, 10, true)
	r.skip()
	assert_eq(r._stage.alpha_of(0), 1.0)
	assert_eq(r._stage.alpha_of(1), 1.0)
	assert_eq(r._stage.dark_of(1), 0.0)
	r.queue_free()


func test_ticking_with_blows_does_not_fail() -> void:
	var r := _report()
	r.show_fight("Wolf", true, PackedStringArray(LINES), "", PackedStringArray(), TRACE, 20, 10, false, "", "wolf", ["beast"])
	for i in 4:
		r.tick()
	assert_true(r._stage._foe_beast)
	r.queue_free()


func test_shake_offset_is_zero_when_reduced_and_bounded_otherwise() -> void:
	assert_eq(MotionFx.shake_offset(0.05, 0.15, 3.0, true), Vector2.ZERO)
	assert_eq(MotionFx.shake_offset(0.2, 0.15, 3.0, false), Vector2.ZERO)
	for i in 15:
		var o := MotionFx.shake_offset(i * 0.01, 0.15, 3.0, false)
		assert_true(absf(o.x) <= 3.0 and absf(o.y) <= 3.0)
	assert_true(MotionFx.shake_offset(0.05, 0.15, 3.0, false) != Vector2.ZERO)


func test_heavy_hit_is_over_fifteen_percent() -> void:
	assert_true(MotionFx.is_heavy_hit(4, 20))
	assert_false(MotionFx.is_heavy_hit(3, 20))
	assert_false(MotionFx.is_heavy_hit(5, 0))


## GFX-014: beasts get fur by id and a generated 24x16 texture with two leg frames.
func test_beast_fur_and_frames() -> void:
	assert_eq(DuelStage.fur_for("grey_wolf"), DuelStage.BEAST_FURS["wolf"])
	assert_eq(DuelStage.fur_for("wild_boar"), DuelStage.BEAST_FURS["boar"])
	assert_eq(DuelStage.fur_for("mystery"), DuelStage.DEFAULT_FUR)
	var a := PixelFigure.beast_frame(DuelStage.DEFAULT_FUR, 0)
	var b := PixelFigure.beast_frame(DuelStage.DEFAULT_FUR, 1)
	assert_eq(a.get_size(), Vector2(24, 16))
	assert_true(a != b, "two leg frames")
	assert_true(a.get_image().get_data() != b.get_image().get_data(), "legs differ")
	assert_true(a == PixelFigure.beast_frame(DuelStage.DEFAULT_FUR, 2), "cached by frame parity")


func test_beast_kind_by_id() -> void:
	assert_eq(DuelStage.beast_kind("wild_boar"), "boar")
	assert_eq(DuelStage.beast_kind("mist_wolf"), "wolf")
	assert_eq(DuelStage.beast_kind("mist_python"), "snake")
	assert_eq(DuelStage.beast_kind("azure_crane"), "bird")
	assert_eq(DuelStage.beast_kind("flame_tailed_fox"), "fox")
	assert_eq(DuelStage.beast_kind("stone_ape"), "ape")
	assert_eq(DuelStage.beast_kind("fog_antler_stag"), "deer")


## GFX-050: every beast that roams a region has its own non-plain shape and a fur.
func test_every_roamer_has_a_kind() -> void:
	var f := FileAccess.open("res://data/regions.json", FileAccess.READ)
	var regions: Dictionary = JSON.parse_string(f.get_as_text())
	var seen := 0
	for reg: Dictionary in regions.get("regions", []):
		var roam: Dictionary = reg.get("roamers", {})
		for r: Dictionary in roam.get("enemies", []):
			seen += 1
			var id := String(r["enemy"])
			assert_true(DuelStage.beast_kind(id) != "", "%s has a beast kind" % id)
	assert_true(seen > 0, "found roamers")
	for kind in ["fox", "deer", "ape"]:
		for i in 2:
			var img := PixelFigure.beast_frame(Color("a8854f"), i, kind).get_image()
			assert_eq(img.get_size(), Vector2i(24, 16))


## GFX-199: bears, rhinos, tortoises, spiders, tuskers and pengs get their own kinds.
func test_new_beast_keywords() -> void:
	var expect := {"black_iron_bear_king": "bear", "iron_horn_rhino": "rhino", "ancient_tortoise_sage": "tortoise",
		"sky_bearing_tortoise": "tortoise", "ice_soul_spider": "spider", "scarred_old_tusker": "boar",
		"ten_thousand_li_peng": "bird", "nine_thunder_peng": "bird", "quillback_porcupine": "boar",
		"warehouse_stray_dog": "dog", "hill_dog": "dog", "void_rift_dragonling": "drake", "crag_goat": "goat",
		"bog_leech_swarm": "leech", "ridge_crow_flock": "crows", "thicket_monkey_troop": "monkeys"}
	for id: String in expect:
		assert_eq(DuelStage.beast_kind(id), expect[id], id)


func test_new_beast_silhouettes_differ() -> void:
	var fur := Color("8a8d92")
	var plain := PixelFigure.beast_frame(fur, 0, "").get_image()
	var kinds: Array[String] = ["bear", "rhino", "tortoise", "spider", "dog", "drake", "goat", "leech", "crows", "monkeys"]
	for a in kinds.size():
		var ia := PixelFigure.beast_frame(fur, 0, kinds[a]).get_image()
		var others: Array[Image] = [plain]
		for k in ["wolf", "boar", "tiger", "deer", "ape", "toad"]:
			others.append(PixelFigure.beast_frame(fur, 0, k).get_image())
		for b in kinds.size():
			if b != a:
				others.append(PixelFigure.beast_frame(fur, 0, kinds[b]).get_image())
		for ib in others:
			var diff := 0
			for y in 16:
				for x in 24:
					if (ia.get_pixel(x, y).a > 0.0) != (ib.get_pixel(x, y).a > 0.0):
						diff += 1
			assert_true(diff > 40, "%s differs by %d px" % [kinds[a], diff])
		assert_true(PixelFigure.beast_frame(fur, 0, kinds[a]).get_image().get_data() != PixelFigure.beast_frame(fur, 1, kinds[a]).get_image().get_data(), "%s has two leg frames" % kinds[a])


func test_beast_kinds_look_different_and_cache() -> void:
	var fur := Color("8a8d92")
	var kinds: Array[String] = ["", "wolf", "boar", "tiger", "snake", "bird", "fox", "deer", "ape"]
	for a in kinds.size():
		for b in range(a + 1, kinds.size()):
			var ia := PixelFigure.beast_frame(fur, 0, kinds[a]).get_image()
			var ib := PixelFigure.beast_frame(fur, 0, kinds[b]).get_image()
			assert_true(ia.get_data() != ib.get_data(), "%s differs from %s" % [kinds[a], kinds[b]])
	assert_true(PixelFigure.beast_frame(fur, 0, "wolf") == PixelFigure.beast_frame(fur, 0, "wolf"), "cached per kind")


func test_stage_is_taller_and_report_fits_720() -> void:
	assert_true(DuelStage.STAGE_HEIGHT >= 130.0)
	var r := _report()
	var long_lines := PackedStringArray()
	for i in 30:
		long_lines.append("You strike for 5.")
	r.show_fight("Wild Boar", true, long_lines, "", PackedStringArray(), TRACE, 20, 10, false, "", "wild_boar", ["beast"])
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_true(r.get_combined_minimum_size().y <= 720.0, "report fits 1280x720: %s" % r.get_combined_minimum_size().y)
	r.free()


func test_foe_name_label() -> void:
	var r := _report()
	r.show_fight("Wild Boar", true, PackedStringArray(LINES), "", PackedStringArray(), TRACE, 20, 10, false, "", "wild_boar", ["beast"])
	assert_eq(r._foe_name.text, "Wild Boar")
	assert_eq(r._you_name.text, "You")
	r.free()


func test_backdrop_silhouettes() -> void:  # GFX-035
	assert_eq(DuelStage.silhouette_for("misty_forest"), "pines")
	assert_eq(DuelStage.silhouette_for("qingshi_village"), "roofs")
	assert_eq(DuelStage.silhouette_for("withered_bone_marsh"), "reeds")
	assert_eq(DuelStage.silhouette_for("nowhere"), "hills")
	assert_eq((DuelStage.sky_colors("winter") as Array).size(), 2)


func test_stage_is_taller() -> void:  # GFX-035
	assert_true(DuelStage.STAGE_HEIGHT >= 130.0 * 1.4)
	assert_eq(DuelStage.new().custom_minimum_size.y, DuelStage.STAGE_HEIGHT)


func test_hill_arc_stays_within_bounds() -> void:
	var pts := DuelStage.hill_arc(100.0, 50.0, 60.0, 30.0)
	assert_eq(pts[0].y, 50.0)
	assert_true(absf(pts[pts.size() - 1].y - 50.0) < 0.001)
	assert_true(absf(pts[0].x - 40.0) < 0.001)
	assert_true(absf(pts[pts.size() - 1].x - 160.0) < 0.001)
	for p in pts:
		assert_true(p.y <= 50.001 and p.y >= 50.0 - 30.001)


func test_stage_clips_and_reads_pinned_weather() -> void:
	var s := DuelStage.new()
	assert_true(s.clip_contents)
	DuelStage.WorldScript.pinned_weather = "storm"
	assert_true(s.is_raining())
	DuelStage.WorldScript.pinned_weather = ""
	s.free()


## GFX-057: every great beast maps to a non-default shape, and the new shapes are 24x16 and distinct.
func test_great_beasts_have_their_own_kind() -> void:
	var f := FileAccess.open("res://data/regions.json", FileAccess.READ)
	var regions: Dictionary = JSON.parse_string(f.get_as_text())
	var seen := 0
	for reg: Dictionary in regions.get("regions", []):
		var great: Dictionary = reg.get("roamers", {}).get("great", {})
		if great.is_empty():
			continue
		seen += 1
		var id := String(great["enemy"])
		assert_true(DuelStage.beast_kind(id) != "", "%s has a beast kind" % id)
		assert_true(DuelStage.beast_kind(id) != "bird" and DuelStage.beast_kind(id) != "boar" or id == "old_tusker_boar", "%s has a great shape" % id)
	assert_true(seen >= 4, "found the great beasts")
	assert_eq(DuelStage.beast_kind("cloud_crane"), "crane")
	assert_eq(DuelStage.beast_kind("bog_king_toad"), "toad")
	assert_eq(DuelStage.beast_kind("thunder_horn_ram"), "ram")
	for kind in ["crane", "toad", "ram"]:
		for i in 2:
			assert_eq(PixelFigure.beast_frame(Color("a8854f"), i, kind).get_image().get_size(), Vector2i(24, 16))
		var a := PixelFigure.beast_frame(Color("a8854f"), 0, kind).get_image()
		for other in ["", "bird", "boar", "deer"]:
			assert_true(a.get_data() != PixelFigure.beast_frame(Color("a8854f"), 0, other).get_image().get_data(), "%s differs from %s" % [kind, other])


func test_great_roamer_label() -> void:
	assert_eq(Roamer.label_for("Cloud Crane", "Deadly", true), "Great Cloud Crane (Deadly)")
	assert_eq(Roamer.label_for("Wild Boar", "Easy", false), "Wild Boar (Easy)")


func test_pines_backdrop_has_varied_tiered_trees() -> void:
	var near: Array = DuelStage.backdrop_layers("misty_forest", 1280.0)["near"]
	var heights := {}
	var gaps := {}
	for i in near.size():
		var p: Dictionary = near[i]
		heights[snappedf(float(p["h"]), 1.0)] = true
		assert_true(int(p.get("tiers", 0)) >= 2)
		if i > 0:
			gaps[snappedf(float(p["x"]) - float(near[i - 1]["x"]), 1.0)] = true
	assert_true(heights.size() >= 3)
	assert_true(gaps.size() >= 2)


func test_far_ridge_stays_off_the_sky() -> void:
	for season in DuelStage.SKY_BY_SEASON:
		var sky: Array = DuelStage.sky_colors(season)
		for ground in ["4d6b3c", "7a8a6a", "9aa0a8", "c8d0d8"]:
			var far := DuelStage.far_color(Color(ground), sky)
			assert_true(absf(far.v - (sky[1] as Color).v) >= 0.12, "%s %s" % [season, ground])


func test_season_tint_winter_caps_and_summer_unchanged() -> void:
	var w := DuelStage.season_tint("Winter")
	assert_true(bool(w["snow_caps"]))
	assert_true(float(w["far_lerp"]) > 0.0)
	var s := DuelStage.season_tint("Summer")
	assert_true(not bool(s["snow_caps"]) and float(s["far_lerp"]) == 0.0 and float(s["ochre"]) == 0.0)
	assert_true(float(DuelStage.season_tint("Autumn")["ochre"]) > 0.0)


func test_sky_colors_accepts_calendar_casing() -> void:
	assert_eq(DuelStage.sky_colors("Winter"), DuelStage.sky_colors("winter"))
	assert_true(DuelStage.sky_colors("Winter") != DuelStage.sky_colors("Summer"))


func test_pine_rows_have_depth_clearings_and_broadleaves() -> void:
	for rid in ["qingshi_village", "azure_peak", "withered_bone_marsh"]:
		var a := DuelStage.silhouette_shapes(rid, "pines", 1180.0)
		assert_eq(a, DuelStage.silhouette_shapes(rid, "pines", 1180.0))
		var back := a.filter(func(p): return p.get("back", false))
		var front := a.filter(func(p): return not p.get("back", false))
		assert_true(back.size() > 0, rid + " back row")
		assert_true(front.size() < 80 and a.size() < 130, "%s front %d total %d" % [rid, front.size(), a.size()])
	var all: Array = []
	for rid in ["qingshi_village", "azure_peak", "withered_bone_marsh", "fallen_star_market"]:
		all.append_array(DuelStage.silhouette_shapes(rid, "pines", 1180.0))
	var broad := 0
	for p in all:
		if bool((p as Dictionary).get("broad", false)):
			broad += 1
	assert_true(broad > 0, "no broad in %d pieces" % all.size())


func test_no_snow_region_has_no_winter_ground() -> void:
	assert_eq(GroundTiles.ground_season("Winter", {"no_snow": true}), "")


## GFX-165: unit_hash disperses consecutive indices (threshold rolls on k*3+n used to never fire).
func test_unit_hash_disperses() -> void:
	var buckets := {}
	var fired := 0
	for k in 200:
		var v := DuelStage.unit_hash("qingshi_village", k)
		assert_true(v >= 0.0 and v <= 1.0)
		buckets[int(minf(v, 0.999) * 10.0)] = true
		if v < 0.3:
			fired += 1
	assert_eq(buckets.size(), 10)
	assert_true(fired >= 40 and fired <= 80, "0.3 threshold fired %d" % fired)
	assert_eq(DuelStage.unit_hash("a", 5), DuelStage.unit_hash("a", 5))


func test_season_grass_four_distinct_colours() -> void:
	var base := Color("4d6b3c")
	var seen := {}
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		seen[DuelStage.season_grass(base, season).to_html()] = true
	assert_eq(seen.size(), 4)
	assert_true(DuelStage.season_grass(base, "Autumn").r > base.r, "autumn warms the grass")


func test_season_specks_autumn_leaves_spring_blossoms() -> void:
	var a := DuelStage.season_specks("Autumn", "qingshi_village", 1280.0, 160.0)
	var sp := DuelStage.season_specks("Spring", "qingshi_village", 1280.0, 160.0)
	assert_true(a.size() > sp.size() and sp.size() > 0)
	assert_eq(DuelStage.season_specks("Summer", "qingshi_village", 1280.0, 160.0).size(), 0)
	assert_eq(a, DuelStage.season_specks("Autumn", "qingshi_village", 1280.0, 160.0))


## WU-553: a person foe is drawn from their own look; a beast or a nameless foe stays generic.
func test_person_foe_has_own_look() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Tester", gs.data, seeded_rng(1)))
	var a := Npcs.spawn(gs.npcs, gs.data, seeded_rng(5), {"age_years": 30, "region": "qingshi_village", "realm": "mortal", "gender": "male"})
	var b := Npcs.spawn(gs.npcs, gs.data, seeded_rng(6), {"age_years": 70, "region": "qingshi_village", "realm": "mortal", "gender": "female"})
	var la := DuelStage.person_look(a.id)
	var lb := DuelStage.person_look(b.id)
	assert_false(la.is_empty())
	assert_false(lb.is_empty())
	assert_true(la["style"] != lb["style"] or la["hair"] != lb["hair"] or la["robe"] != lb["robe"])
	assert_true(DuelStage.person_look("wolf").is_empty())
	assert_true(DuelStage.person_look("").is_empty())


## GFX-329: a villager foe with a pack sheet draws its rest frame, then its strike frame during a blow; generated foes are unchanged.
func test_person_foe_strikes_with_pack_frame() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Tester", gs.data, seeded_rng(1)))
	var found := ""
	for i in 12:
		var c := Npcs.spawn(gs.npcs, gs.data, seeded_rng(20 + i), {"age_years": 30, "region": "qingshi_village", "realm": "mortal", "gender": "male"})
		if NPC_PREFIX_PROBE.pool_prefix_of(c.id) != "":
			found = c.id
			break
	assert_true(found != "")
	var stage := DuelStage.new()
	stage.size = Vector2(596, 182)
	stage.setup(found, [])
	var rest := stage._foe_tex()
	assert_true(rest != null)
	stage._striking[1] = true
	var hit := stage._foe_tex()
	assert_true(hit != null and hit != rest)
	stage._striking[1] = false
	stage.setup("cultivator", [])
	assert_true(stage._foe_tex() == null)
	stage.free()


## WU-561: the ground scatter has 8-14 marks, none near a fighter's feet, and is deterministic.
func test_stage_scatter_clear_of_feet() -> void:
	for rid in ["qingshi_village", "misty_forest", "withered_bone_marsh"]:
		for w in [620.0, 1000.0]:
			var a := DuelStage.stage_scatter(rid, w)
			assert_true(a.size() >= 8 and a.size() <= 14, "count %d" % a.size())
			assert_eq(a, DuelStage.stage_scatter(rid, w))
			for t in a:
				assert_true(absf(float(t["x"]) - w * 0.25) >= DuelStage.SCATTER_CLEAR)
				assert_true(absf(float(t["x"]) - w * 0.75) >= DuelStage.SCATTER_CLEAR)


## WU-561: beasts scale by size class; a boar is medium, a Foundation beast large, a fox small.
func test_beast_size_classes() -> void:
	assert_eq(DuelStage.beast_size_mult("wild_boar", "mortal"), 1.0)
	assert_eq(DuelStage.beast_size_mult("mist_fox", "qi_refining"), 0.8)
	assert_eq(DuelStage.beast_size_mult("iron_horn_rhino", "foundation_establishment"), 1.3)
	assert_true(DuelStage.beast_zoom("wild_boar", "mortal") > 3.0)


## GFX-472: size rule from tags and ids, stage_scale overrides, persons untouched.
func test_stage_size_rule() -> void:
	assert_eq(DuelStage.stage_size_rule("wild_boar", ["beast"]), 1.4)
	assert_eq(DuelStage.stage_size_rule("mist_wolf", ["beast"]), 1.4)
	assert_eq(DuelStage.stage_size_rule("ridge_crow_flock", ["beast"]), 1.0)
	assert_eq(DuelStage.stage_size_rule("bog_leech_swarm", ["beast"]), 1.0)
	assert_eq(DuelStage.stage_size_rule("x", ["beast", "great_beast"]), 1.9)
	assert_eq(DuelStage.stage_size_rule("broken_crown_crane", ["beast", "great_beast"]), 1.9)
	assert_true(DuelStage.stage_size_rule("broken_crown_crane", ["beast"]) > 1.0)
	assert_eq(DuelStage.stage_size_rule("cairn_crow_flock", ["beast"]), 1.0)
	assert_eq(DuelStage.stage_size_rule("wild_boar", ["beast"], 2.0), 2.0)
	assert_eq(DuelStage.stage_size_rule("rogue", ["cultivator"]), 1.0)


## WU-561: a defeated fighter's shadow sits under the lying body, person or beast.
func test_shadow_follows_fallen_body() -> void:
	var st := DuelStage.new()
	st.size = Vector2(620, 200)
	for beast in [false, true]:
		st.setup("wild_boar" if beast else "", ["beast"] if beast else [])
		st._offset[1] = 50.0  # knocked back
		st._dark[1] = 0.5
		st._tilt[1] = 1.5
		var sh := st.shadow_rect(1)
		var body := st.fallen_body_rect(1)
		assert_true(absf(sh.get_center().x - body.get_center().x) <= 6.0, "beast=%s" % beast)
	st.free()


## QA-232: a stage drawn before its first layout (zero width) must not build a 0px ground texture.
func test_zero_width_stage_draws_without_error() -> void:
	var st := DuelStage.new()
	st.size = Vector2.ZERO
	(Engine.get_main_loop() as SceneTree).root.add_child(st)
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_true(st.is_inside_tree())
	st.queue_free()


## GFX-209: a lying beast's visible base rests on its shadow (no floating corpse over an empty oval).
func test_fallen_beast_rests_on_shadow() -> void:
	var st := DuelStage.new()
	st.size = Vector2(620, 200)
	st.setup("wild_boar", ["beast"])
	st._tilt[1] = 1.5
	st._dark[1] = 0.5
	var sh := st.shadow_rect(1)
	var body := st.fallen_body_rect(1)
	assert_true(absf(sh.get_center().y - body.end.y) <= 4.0)
	st.free()


## WU-702: the player's "Defeated" tag is in the loss colour; the foe's stays parchment.
func test_defeated_tag_color_marks_the_player_loss() -> void:
	assert_eq(DuelStage.defeated_tag_color(0), UIStyle.CATEGORY_COLORS["danger"])
	assert_eq(DuelStage.defeated_tag_color(1), Color("e8d9b0"))


## GFX-326: one person height; beasts sized from it; everything inside the stage.
func _drawn_h(st: DuelStage, who: int) -> float:
	var tex: Texture2D = st._foe_texture if who == 1 else st._player_tex()
	var generated := tex == null
	if generated:
		tex = st._pixel_texture(who)
	return DuelStage.used_height(tex) * st._zoom_of(who, tex, generated)


func test_person_and_beast_share_a_scale() -> void:
	var st := DuelStage.new()
	st.size = Vector2(596, 182)
	st.setup("wild_boar", ["beast"])
	var p := _drawn_h(st, 0)
	var b := _drawn_h(st, 1)
	assert_true(p >= 56.0 and p <= 72.0, "player %s" % p)
	assert_true(b <= p and b >= p * 0.75, "boar %s about the player %s (GFX-472)" % [b, p])
	var ptex := st._player_tex()
	if ptex != null:
		var z := st._zoom_of(0, ptex, false)
		assert_eq(z, floorf(z))
	st.free()


func test_every_beast_fits() -> void:
	var st := DuelStage.new()
	st.size = Vector2(596, 182)
	for id: String in GameState.data.enemies:
		if Sprites.beast_sheet_for(id).is_empty():
			continue
		st.setup(id, ["beast"])
		var tex := st._pixel_texture(1)
		var body := st._body_size(1)
		var top := (st.size.y - DuelStage.FEET_INSET) - body.y
		assert_true(top >= DuelStage.TOP_MARGIN - 0.01, "%s top %s" % [id, top])
		assert_true(body.x <= st.size.x * 0.45, "%s width %s" % [id, body.x])
		assert_true(tex != null)
	st.free()


func test_fallen_fighters_inside_stage() -> void:
	var st := DuelStage.new()
	st.size = Vector2(596, 182)
	var rect := Rect2(Vector2.ZERO, st.size)
	st.setup("wild_boar", ["beast"])
	st.show_end_pose(false, false)
	assert_true(rect.encloses(st.fallen_body_rect(0)), "player body %s" % st.fallen_body_rect(0))
	assert_true(rect.encloses(st.defeated_tag_rect(0)), "player tag %s" % st.defeated_tag_rect(0))
	st.setup("cultivator", [])
	st.show_end_pose(true, false)
	assert_true(rect.encloses(st.fallen_body_rect(1)), "foe body %s" % st.fallen_body_rect(1))
	assert_true(rect.encloses(st.defeated_tag_rect(1)), "foe tag %s" % st.defeated_tag_rect(1))
	st.free()


func test_backdrop_pack_keys_gfx339() -> void:
	for kind in ["pines", "reeds", "crags", "hills", "roofs", "cave", "ruins"]:
		var found := false
		for season in ["Spring", "Summer", "Autumn", "Winter", ""]:
			for piece in [{}, {"broad": true}]:
				var key := DuelStage.pack_piece_key(kind, piece, season)
				if key != "":
					assert_true(Sprites.texture(key) != null, key)
					found = true
		assert_true(found, "backdrop kind %s resolves a pack key" % kind)
	assert_eq(DuelStage.pack_piece_key("roofs", {"lantern": true}, "Spring"), "")
	assert_true(DuelStage.pack_prop_key("rocks") != "")
	for kind in ["pool", "rocks", "ferns", "deadtree"]:  # GFX-350
		assert_true(DuelStage.pack_prop_key(kind) != "", "prop %s resolves a pack texture" % kind)
	assert_eq(DuelStage.pack_prop_key("stump"), "")  # GFX-402: the pack "stump" is an orange bush; the brown stump is drawn
	assert_eq(DuelStage.pack_prop_key("fence"), "")  # GFX-399: the pack palisade has orange tops; flat brown pickets instead
	assert_eq(DuelStage.pack_prop_key("lantern"), "")  # the pack has no standing lantern; stays procedural
	assert_eq(DuelStage.pack_prop_key("ferns", "Winter"), "backdrop_prop_ferns_winter")  # GFX-450
	assert_eq(DuelStage.pack_prop_key("ferns", "Spring"), "backdrop_prop_ferns")


## GFX-450: the encounter/fight backdrop pieces keep to the map's darker greens: no lime (a very bright, yellow-green pixel).
func test_backdrop_pieces_have_no_lime() -> void:
	var keys: Array = ["backdrop_pines_tree_spring", "backdrop_pines_broad_spring", "backdrop_pines_tree_autumn", "backdrop_prop_ferns",
		"backdrop_prop_ferns_winter", "backdrop_cave_mound", "backdrop_cave_mound_winter", "backdrop_ruins_wall", "backdrop_ruins_wall_winter"]
	for key: String in keys:
		var tex := Sprites.texture(key)
		assert_true(tex != null, key)
		if tex == null:
			continue
		var img := tex.get_image()
		var lime := 0
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.5 and c.g > 0.62 and c.g > c.b * 2.2 and c.r > 0.45:
					lime += 1
		assert_eq(lime, 0, "%s has %d lime pixels" % [key, lime])


func test_river_water_is_pack_tiles() -> void:  # GFX-353
	for sea in ["Spring", "Summer", "Autumn", "Winter"]:
		for col in 2:
			assert_true(DuelStage.river_tile_key(sea, col) != "", "%s river tile %d resolves" % [sea, col])
	assert_true(DuelStage.river_tile_key("Winter", 0) != DuelStage.river_tile_key("Summer", 0))
	assert_eq(DuelStage.river_tile_tint("Summer"), Color.WHITE)
	assert_true(DuelStage.prop_tint("pool", Color("4d6b3c")) != Color.WHITE)
	assert_eq(DuelStage.prop_tint("rocks", Color("4d6b3c")), Color.WHITE)


## GFX-388: the marsh stage: overcast sky, pools clear of the fighters, dead trees only at the edges.
func test_marsh_stage_layers() -> void:
	for w in [620.0, 1000.0, 1280.0]:
		var layers := DuelStage.backdrop_layers("withered_bone_marsh", w)
		var pools: Array = layers["pools"]
		assert_true(pools.size() >= 2 and pools.size() <= 3, "2-3 pools")
		for p: Dictionary in pools:
			for fc in [0.25, 0.75]:
				assert_true(absf(float(p["x"]) - w * fc) - float(p["w"]) * 0.5 > w * 0.04, "pool clear of fighter column")
		for pr: Dictionary in layers["props"]:
			assert_eq(pr["kind"], "deadtree")
			assert_true(float(pr["x"]) < w * 0.12 or float(pr["x"]) > w * 0.88, "dead trees at the edges")
	assert_eq(DuelStage.backdrop_layers("qingshi_village", 620.0)["pools"].size(), 0)
	assert_true((DuelStage.REEDS_SKY[0] as Color).v < 0.55, "low overcast sky")


func test_encounter_marsh_kind() -> void:
	assert_eq(EncounterScene.marsh_kind("pines", "reeds"), "reeds")
	assert_eq(EncounterScene.marsh_kind("pines", "pines"), "pines")
	assert_eq(EncounterScene.marsh_kind("cave", "reeds"), "cave")


## GFX-389: fence props stay under the roof share of a fighter and clear of both fighter columns.
func test_fence_prop_clear_and_small() -> void:
	assert_true(DuelStage.prop_zoom("fence", 64.0) * 64.0 <= DuelStage.ROOF_MAX_SHARE * DuelStage.PERSON_DRAW_H)
	for w in [620.0, 900.0, 1280.0]:
		for p in DuelStage.backdrop_layers("fallen_star_market", w)["props"]:
			if p["kind"] == "fence":
				var span := DuelStage.fence_span()
				assert_true(DuelStage.roof_piece_clear(float(p["x"]) - span * 0.5, span, w), "fence clear at %s" % w)


## GFX-389: the shrine's label clears the small roof of stages 0-2 and is untouched once the roof is whole.
func test_shrine_roof_overhang() -> void:
	var h := Vector2(48, 48)
	assert_true(Shrine.roof_overhang(h, 0) > 0.0)
	assert_eq(Shrine.roof_overhang(h, 3), 0.0)


## GFX-390: the market's fight stage is a street: awnings and lanterns at the edges, a low far layer.
func test_market_street_stage() -> void:
	assert_eq(DuelStage.silhouette_for("fallen_star_market"), "street")
	assert_eq(DuelStage.silhouette_for("qingshi_village"), "roofs")
	for w in [620.0, 1000.0, 1280.0]:
		for p: Dictionary in DuelStage.backdrop_layers("fallen_star_market", w)["props"]:
			assert_true(p["kind"] in ["awning", "lantern", "crate", "barrel"], "only street props")
			var fx := float(p["x"])
			assert_true(fx < w * 0.12 or fx > w * 0.88, "prop at the edge, clear of both fighter columns")
	for w in [620.0, 1000.0, 1280.0]:  # GFX-418: the foe side (right edge) has 1-2 props of its own
		var right := 0
		for p: Dictionary in DuelStage.backdrop_layers("fallen_star_market", w)["props"]:
			if float(p["x"]) > w * 0.88:
				right += 1
		assert_true(right >= 1 and right <= 2, "foe side has 1-2 street props")
	for s: Dictionary in DuelStage.silhouette_shapes("fallen_star_market", "street", 1000.0):
		assert_true(float(s["h"]) <= DuelStage.ROOF_MAX_SHARE * DuelStage.PERSON_DRAW_H, "far roof under the roof share")
	assert_true(DuelStage.LOOK_FLOORS.has("street"))
	assert_eq(EncounterScene.street_kind("roofs", "street"), "street")
	assert_eq(EncounterScene.street_kind("cave", "street"), "cave")
	assert_eq(EncounterScene.street_kind("roofs", "roofs"), "roofs")


## GFX-393: the Azure Peak stage: two hazed ridges under the sky share, edge-only pines and rocks clear of the fighters.
func test_peaks_stage_layers() -> void:
	assert_eq(DuelStage.silhouette_for("azure_peak"), "peaks")
	assert_eq(DuelStage.silhouette_for("myriad_peaks_ridge"), "peaks")
	assert_eq(EncounterScene.peaks_kind("pines", "peaks"), "peaks")
	assert_eq(EncounterScene.peaks_kind("cave", "peaks"), "cave")
	assert_eq(EncounterScene.peaks_kind("pines", "pines"), "pines")
	assert_true(DuelStage.LOOK_FLOORS.has("peaks"))
	for sky_h in [126.0, 90.0]:
		var layers := DuelStage.peak_layers("azure_peak", 1000.0, sky_h)
		assert_eq(layers.size(), 2)
		assert_eq(layers, DuelStage.peak_layers("azure_peak", 1000.0, sky_h))
		for li in 2:
			assert_true((layers[li] as Array).size() > 3)
			for pk: Dictionary in layers[li]:
				assert_true(float(pk["h"]) < sky_h * DuelStage.PEAKS_FAR_SHARE + 0.01, "peak under 60% of the sky band")
				assert_true(float(pk["h"]) < DuelStage.PERSON_DRAW_H + 10.0 or sky_h < 100.0)
	for w in [620.0, 1000.0, 1280.0]:
		var l2 := DuelStage.backdrop_layers("azure_peak", w)
		for q: Dictionary in l2["near"]:
			assert_true(DuelStage.roof_piece_clear(float(q["x"]) - float(q["w"]) * 0.5, float(q["w"]), w), "pine in a fighter column")
		for pr: Dictionary in l2["props"]:
			assert_eq(pr["kind"], "rocks")
			for fc in [0.25, 0.75]:
				assert_true(absf(float(pr["x"]) - w * fc) > w * 0.04, "rock clear of the fighter column")
		for wp: Dictionary in DuelStage.peak_wisps("azure_peak", w):
			assert_true(float(wp["y"]) > 0.4 and float(wp["y"]) <= 1.0)
	assert_true(DuelStage.prop_zoom("rocks", 30.0, true) * 30.0 <= DuelStage.ROOF_MAX_SHARE * DuelStage.PERSON_DRAW_H)


func test_backdrop_tree_frames_follow_season_gfx394() -> void:
	var seen := {}
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		var frames := DuelStage.backdrop_tree_frames(season, "misty_forest")
		assert_eq(frames.size(), 2)
		for key: String in frames:
			assert_true(key.ends_with(season.to_lower()), key)
			assert_true(Sprites.texture(key) != null, key)
		seen[Sprites.texture(frames[0])] = true
	assert_eq(seen.size(), 4, "four seasons, four conifer textures")
	var summer := Sprites.texture("backdrop_pines_tree_summer").get_image()
	var autumn := Sprites.texture("backdrop_pines_tree_autumn").get_image()
	assert_true(summer.get_pixel(16, 12) != autumn.get_pixel(16, 12) or summer.get_data() != autumn.get_data(), "autumn crowns are recoloured")
	assert_eq(DuelStage.backdrop_tree_frames("Bogus", "misty_forest")[0], "backdrop_pines_tree_summer")
	for rid: String in GameState.data.regions:
		var map: Dictionary = (GameState.data.regions[rid] as Dictionary).get("map", {})
		if bool(map.get("no_snow", false)):
			assert_eq(DuelStage.backdrop_tree_frames("Winter", rid)[0], "backdrop_pines_tree_summer", rid)


## GFX-399: the far village shows 3+ roofs at the dialog and strip widths, none in a fighter column, none overlapping.
func test_far_roof_slots() -> void:
	for w in [596.0, 656.0, 900.0]:
		var slots := DuelStage.far_roof_slots(w)
		assert_true(slots.size() >= 3, "3+ roofs at %s" % w)
		for i in slots.size():
			var a: Dictionary = slots[i]
			assert_true(DuelStage.roof_piece_clear(float(a["x"]), float(a["w"]), w), "clear of columns at %s" % w)
			assert_true(float(a["x"]) + float(a["w"]) + 12.0 <= w, "inside the stage edge")
			if i > 0:
				assert_true(float(a["x"]) >= float(slots[i - 1]["x"]) + float(slots[i - 1]["w"]), "no overlap at %s" % w)
	assert_eq(DuelStage.far_roof_slots(596.0), DuelStage.far_roof_slots(596.0))


## GFX-451: the far village is clusters of houses at two scales and two pieces, with no two adjacent gaps equal.
func test_far_village_clusters() -> void:
	for w in [596.0, 656.0, 900.0]:
		var slots := DuelStage.far_roof_slots(w)
		var keys := {}
		var scales := {}
		for slot in slots:
			keys[DuelStage.pack_piece_key("roofs", slot, "Summer")] = true
			scales[float(slot["scale"])] = true
		assert_true(keys.size() >= 2, "two distinct piece keys at %s" % w)
		assert_true(scales.size() >= 2, "two scales at %s" % w)
		var prev_gap := -1.0
		for i in range(1, slots.size()):
			var gap := float(slots[i]["x"]) - float(slots[i - 1]["x"]) - float(slots[i - 1]["w"])
			assert_true(not is_equal_approx(gap, prev_gap), "adjacent gaps differ at %s" % w)
			prev_gap = gap


## GFX-451: Qingshi's fight grass is darker than the plain map ground in the green months and unchanged in Winter.
func test_village_ground_darker() -> void:
	var base := Color("4d6b3c")
	assert_true(DuelStage.village_ground(base, "Spring").v < base.v)
	assert_eq(DuelStage.village_ground(base, "Winter"), base)


## GFX-421: the far village sits on a back line above the fighters' feet, small, and mixes two roof pieces.
func test_far_roofs_have_depth() -> void:
	var horizon := DuelStage.STAGE_HEIGHT - DuelStage.GROUND_BAND
	var feet := DuelStage.STAGE_HEIGHT - DuelStage.FEET_INSET
	assert_true(DuelStage.far_roof_base(horizon) <= feet - 20.0, "base well above the fighters' baseline")
	for key in ["backdrop_roofs_house", "backdrop_roofs_hall"]:
		var tex := Sprites.texture(key)
		assert_true(tex != null, key)
		assert_true(float(tex.get_height()) * DuelStage.far_roof_zoom(float(tex.get_height())) < 0.3 * DuelStage.PERSON_DRAW_H, key + " small")
	var alts := 0
	for slot in DuelStage.far_roof_slots(596.0):
		if bool(slot["alt"]):
			alts += 1
	assert_true(alts >= 1 and alts < DuelStage.far_roof_slots(596.0).size(), "two distinct pieces")
	assert_eq(DuelStage.pack_piece_key("roofs", {"alt": true}, "Summer"), "backdrop_roofs_hall")
	assert_eq(DuelStage.pack_piece_key("roofs", {}, "Summer"), "backdrop_roofs_house")


## GFX-399: the hedge gets a snow line in Winter only.
func test_hedge_snow_line() -> void:
	assert_true(DuelStage.snow_caps_hedge("Winter"))
	assert_false(DuelStage.snow_caps_hedge("Autumn"))


## GFX-455: pine pieces stand on their trunks (opaque rows only) and Summer crowns use the darker greens.
func test_pines_stand_on_horizon_gfx455() -> void:
	for key in ["backdrop_pines_tree_summer", "backdrop_pines_broad_summer", "backdrop_pines_tree_spring"]:
		var tex := Sprites.texture(key)
		var r := DuelStage.opaque_rows(tex)
		assert_true(r.size.y >= 1.0 and r.size.y <= float(tex.get_height()), key)
		var img := tex.get_image()
		var bottom_opaque := false
		for x in img.get_width():
			if img.get_pixel(x, int(r.end.y) - 1).a > 0.1:
				bottom_opaque = true
		assert_true(bottom_opaque, key + " last row has pixels")
	assert_true(Sprites.texture("backdrop_pines_tree_summer").get_image().get_data() == Sprites.texture("backdrop_pines_tree_spring").get_image().get_data(), "summer shares the darker greens")


## GFX-454: broadleaf trees stand between the far house clusters, taller than a house, clear of the fighters' columns.
func test_far_trees_between_clusters() -> void:
	for w in [596.0, 800.0, 1100.0]:
		var trees := DuelStage.far_tree_slots(w)
		assert_true(trees.size() >= 1, "a tree at width %d" % int(w))
		for t in trees:
			var span := 32.0 * float(t["zoom"])
			assert_true(DuelStage.roof_piece_clear(float(t["x"]) - span * 0.5, span, w), "tree clear of fighters")
	var tex := Sprites.texture("backdrop_pines_broad_summer")
	var house := Sprites.texture("backdrop_roofs_house")
	var tree_h := DuelStage.opaque_rows(tex).size.y * DuelStage.FAR_TREE_ZOOM
	var house_h := float(house.get_height()) * DuelStage.far_roof_zoom(float(house.get_height())) * DuelStage.FAR_ROOF_BOOST
	assert_true(tree_h > house_h, "tree taller than a house")
	assert_eq(DuelStage.pack_piece_key("pines", {"broad": true}, "Winter"), "backdrop_pines_broad_winter")


## GFX-460: the far tree's trunk is a thin stand-in for the tile's wide root rows.
func test_far_tree_flare_rows_cut() -> void:
	var tex := Sprites.texture("backdrop_pines_broad_summer")
	var rows := DuelStage.opaque_rows(tex)
	assert_true(DuelStage.FAR_TREE_FLARE_ROWS >= 4.0 and DuelStage.FAR_TREE_FLARE_ROWS < rows.size.y * 0.5, "flare cut is a bottom strip")


## GFX-454: the near layer's tufts and fence never stand in a fighter's column.
func test_village_near_layer_clear() -> void:
	for w in [596.0, 800.0]:
		var near := DuelStage.village_near_layer("qingshi_village", w)
		assert_true(near["tufts"].size() >= 2)
		for t in near["tufts"]:
			assert_true(DuelStage.roof_piece_clear(float(t["x"]) - 4.0, 12.0, w))
		var f: Dictionary = near["fence"]
		assert_false(f.is_empty())
		assert_true(DuelStage.roof_piece_clear(float(f["x0"]), float(f["x1"]) - float(f["x0"]), w))


func test_prop_base_y_keeps_tall_props_inside_the_frame() -> void:  # GFX-453
	assert_eq(DuelStage.prop_base_y(60.0, 20.0, 94.0), 64.0)  # fits: unchanged
	assert_eq(DuelStage.prop_base_y(10.0, 30.0, 94.0), 32.0)  # dropped so the top sits at y 2
	assert_eq(DuelStage.prop_base_y(10.0, 120.0, 94.0), 90.0)  # too tall: stays above the bottom edge


## GFX-458: the woods pieces lose their soil rows, a dark mass sits behind them, the back row is smaller.
func test_woods_soil_cut_and_shade() -> void:
	assert_true(DuelStage.pines_soil_rows(true) > DuelStage.pines_soil_rows(false), "roots cut deeper than a conifer foot")
	for key in ["backdrop_pines_tree_summer", "backdrop_pines_broad_summer", "backdrop_pines_tree_winter"]:
		var tex := Sprites.texture(key)
		assert_true(DuelStage.opaque_rows(tex).size.y - DuelStage.pines_soil_rows(key.contains("broad")) >= 8.0, key + " keeps a crown")
	assert_true(DuelStage.woods_shade_h(100.0) >= 8.0 and DuelStage.woods_shade_h(400.0) <= 40.0, "shade band clamped")
	assert_true(DuelStage.BACK_ROW_SCALE < 1.0, "back row smaller")


## GFX-459: no flat stump on the strips, no white blossom flecks, the trail curves inside the band, props keep a 6 px top margin.
func test_strip_cards_no_stump_no_white_flecks() -> void:
	for kind: String in DuelStage.PROP_KINDS:
		assert_false("stump" in DuelStage.PROP_KINDS[kind], "no flat stump in " + kind)
	for r in ["qingshi_village", "misty_forest", "withered_bone_marsh"]:
		for sp: Dictionary in DuelStage.season_specks("Spring", r, 600.0, 56.0):
			assert_true(sp["color"] != Color("f4efe0") and sp["color"] != Color.WHITE, "blossom fleck is not white")
	for x in [0.0, 150.0, 300.0, 450.0, 600.0]:
		var ty := DuelStage.trail_y(x, 600.0, 56.0)
		assert_true(ty > 10.0 and ty < 46.0, "trail stays inside the band")
	assert_eq(DuelStage.prop_base_y(10.0, 30.0, 94.0, 6.0), 36.0)  # top sits 6 px under the frame


func test_pines_height_factor_varies_woods_pieces() -> void:  # GFX-463
	assert_eq(DuelStage.pines_height_factor(25.0), 0.6)
	assert_eq(DuelStage.pines_height_factor(75.0), 1.0)
	assert_true(DuelStage.pines_height_factor(50.0) > 0.6 and DuelStage.pines_height_factor(50.0) < 1.0)
	assert_eq(DuelStage.pines_height_factor(500.0), 1.0)


func test_piece_cut_by_frame() -> void:  # GFX-463
	assert_true(DuelStage.piece_cut_by_frame(10.0, 64.0, 600.0))
	assert_true(DuelStage.piece_cut_by_frame(590.0, 64.0, 600.0))
	assert_false(DuelStage.piece_cut_by_frame(300.0, 64.0, 600.0))


func test_hills_rock_scales() -> void:  # GFX-464
	for rid in ["qingshi_outskirts", "a", "b", "village_outskirts"]:
		for n in [1, 4, 6, 9]:
			var sc := DuelStage.hills_rock_scales(rid, n)
			assert_eq(sc.size(), n)
			assert_true(sc.count(1.0) <= 2, "at most two big rocks")
			for i in range(1, n):
				assert_true(sc[i] != sc[i - 1], "no two neighbours the same size")


func test_giant_beast_clamped_to_headroom() -> void:
	var tex_h := float(PixelFigure.BEAST_SIZE.y)
	var big := DuelStage.beast_zoom("cloud_devouring_condor", "nascent_soul") * DuelStage.stage_size_rule("cloud_devouring_condor", ["beast"], 2.5)
	var z := DuelStage.clamp_to_headroom(big, tex_h)
	assert_true(tex_h * z <= DuelStage.STAGE_HEIGHT - DuelStage.FEET_INSET - 6.0 + 0.001, "giant fits the headroom")
	var boar := DuelStage.beast_zoom("wild_boar", "qi_refining") * DuelStage.stage_size_rule("wild_boar", ["beast"])
	assert_eq(DuelStage.clamp_to_headroom(boar, tex_h), boar)


## WU-764: a beaten beast, giant or not, lies on its side, dimmed, with its tag inside the stage.
func test_beaten_beast_lies_on_its_side_wu764() -> void:
	for id in ["wild_boar", "magma_scale_basilisk", "cloud_devouring_condor"]:
		var st := DuelStage.new()
		st.size = Vector2(596, 182)
		st.setup(id, ["beast"])
		st.show_end_pose(true, false)
		assert_true(st.is_fallen(1) and absf(st.tilt_of(1)) >= 1.3, id)
		assert_true(st._dark[1] >= 0.45, id)
		assert_true(Rect2(Vector2.ZERO, st.size).encloses(st.defeated_tag_rect(1)), "%s tag %s" % [id, st.defeated_tag_rect(1)])
		st.free()


## WU-773: a person beaten in a non-lethal fight kneels (70 % height, leaned back, tag on the new bounds); beasts and deaths lie down.
func test_beaten_person_kneels() -> void:
	assert_eq(DuelStage.pose_for(false, false), "kneel")
	assert_eq(DuelStage.pose_for(true, false), "lying")
	assert_eq(DuelStage.pose_for(false, true), "lying")
	assert_eq(DuelStage.pose_for(true, true), "lying")
	var st := DuelStage.new()
	st.size = Vector2(596, 182)
	st.setup("cultivator", [])
	st.show_end_pose(true, false, false, false)
	assert_true(st.is_beaten_kneeling(1))
	assert_false(st.is_beaten_kneeling(0))
	assert_true(st.is_fallen(1), "the Defeated tag still shows")
	assert_eq(st.tilt_of(1), 0.0)
	var body := st.fallen_body_rect(1)
	var stand := st._body_size(1)
	assert_true(absf(body.size.y - stand.y * st._used_ratio(1) * 0.72) < 0.01, "72 % of the art rows")
	assert_true(absf(body.end.y - st._feet_of(1).y) < 0.01, "anchored at the feet")
	var tag := st.defeated_tag_rect(1)
	assert_true(tag.end.y <= body.position.y, "tag above the kneeling figure")
	assert_true(Rect2(Vector2.ZERO, st.size).encloses(tag))
	st.show_end_pose(false, false, false, true)  # lethal: the player lies
	assert_false(st.is_beaten_kneeling(0))
	assert_true(absf(st.tilt_of(0)) > 1.0)
	st.show_end_pose(false, false, false, false)  # a lost spar: the player kneels
	assert_true(st.is_beaten_kneeling(0))
	st.free()


## GFX-482: every person on the stage is drawn at one scale; a rogue elder with no sheet of their own gets a pack sheet.
func test_person_foes_share_the_player_scale() -> void:
	var st := DuelStage.new()
	st.size = Vector2(596, 182)
	var ids: Array = ["", "cultivator"]
	var elder_id := ""
	for nid: String in GameState.npcs:
		var c: CharacterData = GameState.npcs[nid]
		if c.age_years() >= 30 and c.is_rogue():
			elder_id = nid
			break
	if elder_id != "":
		ids.append(elder_id)
	for nid: String in GameState.npcs:
		ids.append(nid)
		break
	for id: String in ids:
		st.setup(id, [])
		var foe := st._body_size(1).y
		var me := st._body_size(0).y
		assert_true(foe <= me * 1.15 + 0.01 and foe >= me * 0.85 - 0.01, "%s foe %s vs player %s" % [id, foe, me])
	if elder_id != "":
		st.setup(elder_id, [])
		assert_true(st._foe_sheet != "", "a rogue elder wears a pack sheet")
	st.free()


## REVIEW (WU-776): the kneel crop's used rows and robe colour are computed once per texture, not on every redraw.
func test_kneel_info_cached_per_texture() -> void:
	var img := Image.create(8, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(0, 2, 8, 8), Color(0.2, 0.4, 0.6, 1.0))
	var tex := ImageTexture.create_from_image(img)
	var st := DuelStage.new()
	var info: Array = st._kneel_info(tex)
	assert_eq(info[0], Rect2i(0, 2, 8, 8))
	assert_true((info[1] as Color).is_equal_approx(Color(0.2, 0.4, 0.6, 1.0)), "robe = the crop's common colour")
	assert_true(st._kneel_cache.has(tex.get_instance_id()))
	assert_true(st._kneel_info(tex) == info, "second call returns the cached entry")
	st.free()


## GFX-543: the slash takes the striking technique's element colour; no element keeps the sheet's own colours.
func test_fx_element_modulate() -> void:
	var st := DuelStage.new()
	assert_eq(st.fx_modulate(), Color.WHITE)
	st.element = "fire"
	var fire := st.fx_modulate()
	assert_true(fire != Color.WHITE and fire.r > fire.b, "fire tints warm")
	st.element = "nonsense"
	assert_eq(st.fx_modulate(), Color.WHITE)
	st.element = ""
	assert_eq(st.fx_modulate(), Color.WHITE)
	st.free()


func test_hold_at_freezes_the_slash() -> void:
	var st := DuelStage.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(st)
	st.hold_at(1, 0.1)  # the player struck: the foe (1) wears the slash
	if Sprites.texture("fx_slash") != null:
		assert_true(st.fx_texture(1, 0.1) != null, "slash frozen over the struck foe")
		assert_true(st.fx_texture(0, 0.1) == null, "none over the striker")
	st.hold_at(0, 0.1)  # no blow: a no-op
	st.free()


func test_element_of_technique() -> void:
	var data := GameData.new()
	assert_eq(DuelStage.element_of_technique(null, "x"), "")
	assert_eq(DuelStage.element_of_technique(data, "No Such Art"), "")
