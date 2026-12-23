extends TestCase
## GFX-113: a sect on a mountain: map.high validation, leaning pines, cloud wisps, court rail.


func _region() -> Dictionary:
	return {
		"id": "peak", "places": [],
		"map": {"size": [1600, 1000], "paths": [[0, 470, 1600, 60]], "high": {"rail": true, "wisps": 5, "lean_pines": 3},
			"landmarks": [{"kind": "cliff", "pos": [240, 30], "size": [460, 60]}, {"kind": "cliff", "pos": [1330, 30], "size": [500, 60]}]},
	}


func test_azure_peak_has_high_and_validates() -> void:
	var data := GameData.load_from_dir()
	assert_true(data.regions["azure_peak"]["map"].has("high"))
	assert_eq(Scenery.validate(data).size(), 0, "regions validate")


func test_validate_rejects_bad_high() -> void:
	var data := GameData.load_from_dir()
	data.regions["azure_peak"]["map"]["high"] = {"wisps": 99, "bogus": 1, "rail": 3}
	assert_eq(Scenery.validate(data).size(), 3)


func test_high_pines_deterministic_clear_and_capped() -> void:
	var r := _region()
	var a := Scenery.high_pines(r)
	assert_eq(a, Scenery.high_pines(r))
	assert_true(a.size() >= 1 and a.size() <= 3)
	var blocked := Scenery.blocked_rects(r)
	for p in a:
		assert_true(p["pos"].y < 500.0, "on the top half")
		for b in blocked:
			assert_false(b.has_point(p["pos"]), "foot not inside a blocked rect")
	r["map"].erase("high")
	assert_true(Scenery.high_pines(r).is_empty())


func test_wisps_layout_and_wrap() -> void:
	var w := CloudWisps.layout("peak", 5, Vector2(1600, 1000))
	assert_eq(w.size(), 5)
	assert_eq(w, CloudWisps.layout("peak", 5, Vector2(1600, 1000)))
	for x in w:
		assert_true(float(x["y"]) <= 130.0)
		var px := CloudWisps.wisp_x(x, 100000.0, 1600.0)
		assert_true(px >= -float(x["w"]) and px < 1600.0)
	assert_true(CloudWisps.layout("peak", 0, Vector2(1600, 1000)).is_empty())


func test_rail_parts_leave_a_gap_on_the_south_side() -> void:
	var court := Rect2(100, 100, 300, 200)
	var parts := SectCourt.rail_parts(court)
	assert_true(parts["posts"].size() > 8)
	var cx := court.get_center().x
	for p: Rect2 in parts["posts"]:
		if p.position.y > court.end.y - 14.0:
			assert_true(absf(p.get_center().x - cx) > 20.0, "gap at the centre")
		assert_true(court.grow(2.0).encloses(p), "posts stay inside the court")


func test_high_crags_clear_deterministic_and_capped() -> void:
	var data := GameData.load_from_dir()
	assert_eq(Scenery.validate(data).size(), 0, "regions validate")
	for id in ["myriad_peaks_ridge", "azure_peak"]:
		var region: Dictionary = data.regions[id]
		var cfg: Dictionary = region["map"]["high"]
		var items := Scenery.high_crags(region)
		assert_eq(items, Scenery.high_crags(region))
		var crags := 0
		var drifts := 0
		var relief := Scenery.relief_layout(region)
		for it in items:
			var r: Rect2 = it["rect"]
			if it["kind"] == "crag":
				crags += 1
				assert_true(r.size.x >= 60.0 and r.size.x <= 140.0, "crag width")
			else:
				drifts += 1
			for p in region["map"]["paths"]:
				assert_false(Rect2(p[0], p[1], p[2], p[3]).intersects(r), "path")
			for pl: Dictionary in region["places"]:
				var sz := Vector2(pl["size"][0], pl["size"][1])
				assert_false(Rect2(Vector2(pl["pos"][0], pl["pos"][1]) - sz / 2.0, sz).intersects(r), "place")
			for lm in Scenery.landmark_rects(region, false, true):  # GFX-485: court crags stand on terraces
				assert_false(lm.intersects(r), "landmark")
			for rl in relief:
				assert_false((rl["rect"] as Rect2).intersects(r), "relief")
		assert_true(crags <= int(cfg.get("crags", 0)) + int(cfg.get("court_crags", 0)))
		assert_true(drifts <= int(cfg.get("drifts", 0)))
		assert_true(crags >= 1, id + " has crags")
	var r2 := _region()
	r2["map"].erase("high")
	assert_true(Scenery.high_crags(r2).is_empty())


func test_cliff_block_crags_hug_the_north_edge() -> void:
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["myriad_peaks_ridge"]
	var blocks := int(region["map"]["high"]["cliff_blocks"])
	var sz: Array = region["map"]["size"]
	var band := Scenery.cliff_band(Rect2(Vector2.ZERO, Vector2(float(sz[0]), float(sz[1]))).grow(-Scenery.RELIEF_BORDER))
	var seen := 0
	for it: Dictionary in Scenery.high_crags(region):
		if it["kind"] != "crag":
			continue
		seen += 1
		if seen <= blocks:
			assert_true(band.encloses(it["rect"]), "cliff block crag %d in the north band" % seen)
	assert_true(seen >= 1)


func test_validate_rejects_bad_crags() -> void:
	var data := GameData.load_from_dir()
	data.regions["azure_peak"]["map"]["high"] = {"crags": 9, "drifts": 13}
	assert_eq(Scenery.validate(data).size(), 2)


## GFX-473: Azure Peak carries terrace landmarks; a bad terrace (face_h 5, stairs outside the width, size 0) is rejected.
func test_azure_peak_has_terraces() -> void:
	var data := GameData.load_from_dir()
	var n := 0
	for lm: Dictionary in data.regions["azure_peak"]["map"]["landmarks"]:
		if lm["kind"] == "terrace":
			n += 1
	assert_true(n >= 2, "two terraces on Azure Peak")


func test_validate_rejects_bad_terrace() -> void:
	var data := GameData.load_from_dir()
	var lms: Array = data.regions["azure_peak"]["map"]["landmarks"]
	lms.append({"kind": "terrace", "pos": [100, 100], "size": [200, 100], "face_h": 5})
	assert_eq(Scenery.validate(data).size(), 1, "face_h 5")
	lms[lms.size() - 1] = {"kind": "terrace", "pos": [100, 100], "size": [200, 100], "stairs_x": [999]}
	assert_eq(Scenery.validate(data).size(), 1, "stairs outside width")
	lms[lms.size() - 1] = {"kind": "terrace", "pos": [100, 100], "size": [0, 100]}
	assert_eq(Scenery.validate(data).size(), 1, "size 0")


## GFX-474: Myriad Peaks Ridge climbs in two steps; the top step carries Thunder-Struck Terraces, the middle one Patriarch's Last
## Seat, no place or stair-less road sits on a cliff face, and each stair gap lies inside its face.
func test_myriad_ridge_terraces() -> void:
	var data := GameData.load_from_dir()
	var reg: Dictionary = data.regions["myriad_peaks_ridge"]
	var terraces: Array[Rect2] = []
	var faces: Array[Rect2] = []
	for lm: Dictionary in reg["map"]["landmarks"]:
		if lm["kind"] != "terrace":
			continue
		var size := Vector2(float(lm["size"][0]), float(lm["size"][1]))
		var r := Rect2(Vector2(float(lm["pos"][0]), float(lm["pos"][1])) - size / 2.0, size)
		terraces.append(r)
		var fh := float(lm.get("face_h", 32))
		faces.append(Rect2(r.position.x, r.end.y - fh, r.size.x, fh))
		for sx: Variant in lm.get("stairs_x", []):
			assert_true(float(sx) - 24.0 >= 0.0 and float(sx) + 24.0 <= size.x, "stair gap inside the face")
	assert_true(terraces.size() >= 2, "two terraces")
	var on_top := {}
	for p: Dictionary in reg["places"]:
		var psz := Vector2(float(p["size"][0]), float(p["size"][1]))
		var pr := Rect2(Vector2(float(p["pos"][0]), float(p["pos"][1])) - psz / 2.0, psz)
		for i in terraces.size():
			assert_false(pr.intersects(faces[i]), "%s not on a cliff face" % p["display_name"])
			if terraces[i].encloses(pr):
				on_top[p["display_name"]] = true
	assert_true(on_top.has("Thunder-Struck Terraces"))
	assert_true(on_top.has("Patriarch's Last Seat"))
	for r in terraces:  # the road stays clear
		assert_false(r.intersects(Rect2(0, 470, 1600, 60)), "terrace off the road")


## WU-781: terrace decor never overlaps a stair gap, a place footprint or a person spot, and there are 3+ tufts where space allows.
func test_terrace_decor_keeps_clear() -> void:
	var data := GameData.load_from_dir()
	var reg: Dictionary = data.regions["azure_peak"]
	var avoid: Array = []
	for p: Dictionary in reg["places"]:
		var sz := Vector2(float(p["size"][0]), float(p["size"][1]))
		avoid.append(Rect2(Vector2(float(p["pos"][0]), float(p["pos"][1])) - sz / 2.0, sz))
	var total := 0
	for lm: Dictionary in reg["map"]["landmarks"]:
		if lm["kind"] != "terrace":
			continue
		var sz := Vector2(float(lm["size"][0]), float(lm["size"][1]))
		var r := Rect2(Vector2(float(lm["pos"][0]), float(lm["pos"][1])) - sz / 2.0, sz)
		var top := Rect2(r.position, Vector2(r.size.x, r.size.y - float(lm.get("face_h", 32))))
		var gaps: Array = []
		for sx: Variant in lm.get("stairs_x", []):
			gaps.append(Rect2(r.position.x + float(sx) - 24.0, r.position.y, 48.0, r.size.y + 14.0))
		var decor := Scenery.terrace_decor(top, gaps, avoid)
		total += decor.size()
		assert_true(decor.size() <= 6, "at most 6 tufts")
		for d in decor:
			for g: Rect2 in gaps:
				assert_false(g.intersects(d["rect"]), "decor off stair gap")
			for a: Rect2 in avoid:
				assert_false(a.intersects(d["rect"]), "decor off places")
		assert_eq(Scenery.terrace_decor(top, gaps, avoid).size(), decor.size(), "deterministic")
	assert_true(total >= 3, "some decor drawn")


func test_court_crags_stand_on_the_terrace_back_edge() -> void:  # GFX-485
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["myriad_peaks_ridge"]
	assert_eq(int(region["map"]["high"]["court_crags"]), 3)
	var terraces: Array[Rect2] = []
	for lm: Dictionary in region["map"]["landmarks"]:
		if lm["kind"] == "terrace":
			var sz := Vector2(lm["size"][0], lm["size"][1])
			terraces.append(Rect2(Vector2(lm["pos"][0], lm["pos"][1]) - sz / 2.0, sz))
	var on_court := 0
	for it: Dictionary in Scenery.high_crags(region):
		for t in terraces:
			if t.encloses(it["rect"]):
				on_court += 1
				assert_true((it["rect"] as Rect2).position.y <= t.position.y + 60.0, "back edge")
	assert_true(on_court >= 1, "at least one crag on the court")
	region["map"]["high"]["court_crags"] = 9
	assert_true(Scenery.validate(data).size() > 0, "court_crags above the cap is rejected")


func test_azure_upper_slope_has_pines_and_a_thin_cloud_sea() -> void:  # GFX-487
	var data := GameData.load_from_dir()
	var region: Dictionary = data.regions["azure_peak"]
	assert_true(int(region["map"]["high"]["cloud_sea"]) < 8, "a thinner cloud-sea fade")
	var pines_up := 0
	for lm: Dictionary in region["map"]["landmarks"]:
		if lm["kind"] == "pine" and float(lm["pos"][1]) < 230.0:
			pines_up += 1
	assert_true(pines_up >= 4, "pine clusters on the upper slope")
	assert_true(Sprites.for_place("place_ridge", "azure_peak", "") != Sprites.for_place("place_ridge", "", ""), "Beast Ridge has its own rock")
	region["map"]["high"]["cloud_sea"] = 9
	assert_true(Scenery.validate(data).size() > 0, "cloud_sea above the cap is rejected")
