## GFX-136: marsh pools, mud, bones and dead trees are seeded, counted and clear of roads, places, label bands and npc spots.
extends TestCase


func _bone_marsh() -> Dictionary:
	var f := FileAccess.open("res://data/regions.json", FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text())
	for r: Dictionary in data["regions"]:
		if r["id"] == "withered_bone_marsh":
			return r
	return {}


func test_counts_in_range_and_deterministic() -> void:
	var region := _bone_marsh()
	assert_false(region.is_empty(), "region found")
	var keep := Scenery.marsh_keepouts(region)
	var size := Vector2(1600, 1000)
	var a := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), size, keep)
	var b := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), size, keep)
	assert_eq(a["pools"].size(), b["pools"].size(), "deterministic pools")
	assert_eq(a["mud"].size(), b["mud"].size(), "deterministic mud")
	assert_true(a["pools"].size() >= 10 and a["pools"].size() <= 16, "10-16 pools, got %d" % a["pools"].size())
	assert_true(a["mud"].size() >= 6 and a["mud"].size() <= 10, "6-10 mud, got %d" % a["mud"].size())
	assert_true(a["dead"].size() >= 6 and a["dead"].size() <= 10, "6-10 dead trees, got %d" % a["dead"].size())
	assert_true(a["bones"].size() >= 3, "some bones")


func test_nothing_overlaps_keepouts() -> void:
	var region := _bone_marsh()
	var keep := Scenery.marsh_keepouts(region)
	var f := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), Vector2(1600, 1000), keep)
	for pool: Dictionary in f["pools"]:
		var r: Rect2 = pool["rect"]
		assert_true(r.size.x <= 140.0, "pool no wider than ~140 px")
		for k in keep:
			assert_false(k.intersects(r), "pool in a keepout")
	for m: Dictionary in f["mud"]:
		for k in keep:
			assert_false(k.intersects(m["rect"]), "mud in a keepout")
	for d: Dictionary in f["dead"]:
		for k in keep:
			assert_false(k.has_point(d["pos"]), "dead tree in a keepout")
	for b: Dictionary in f["bones"]:
		for k in keep:
			assert_false(k.has_point(b["pos"]), "bone in a keepout")


func test_boardwalk_has_missing_planks_and_reeds() -> void:
	var region := {"id": "m", "map": {"ground_style": "bog", "water": "murky", "landmarks": []}}
	var kinds := {}
	for t in Scenery.path_tiles(region, Rect2(0, 470, 1600, 60)):
		kinds[str(t["kind"]) + ":" + str(t["flag"])] = true
	assert_true(kinds.has("plank:missing"), "missing plank")
	assert_true(kinds.has("plank:dark"), "dark plank")
	assert_true(kinds.has("tuft:straight") or kinds.has("tuft:bent") or kinds.has("tuft:seed"), "reed tufts")


## GFX-177: reed fringes, floating leaves and mist exist, are deterministic and keep off keepouts.
func test_fringe_leaves_mist() -> void:
	var keep := Scenery.marsh_keepouts(_bone_marsh())
	var a := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), Vector2(1600, 1000), keep)
	var b := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), Vector2(1600, 1000), keep)
	assert_true(a["fringe"].size() >= a["pools"].size(), "several fringe reeds per pool")
	assert_eq(a["fringe"].size(), b["fringe"].size(), "deterministic fringe")
	assert_eq(a["mist"].size(), a["pools"].size(), "one mist wisp per pool")
	assert_true(a["leaves"].size() >= a["pools"].size() * 2, "leaves on every pool")
	for f: Dictionary in a["fringe"]:
		for k in keep:
			assert_false(k.has_point(f["pos"]), "fringe reed in a keepout")


## WU-564: the region gate (posts, roof, name board) is a marsh keepout, so no pool or reed clump sits on it.
func test_gate_is_a_keepout() -> void:
	var region := _bone_marsh()
	var gate := SectCourt.gate(region)
	assert_false(gate.is_empty(), "the marsh has a gate")
	var gr := SectCourt.gate_rect(gate)
	var extra: Array[Rect2] = [gr]
	var covered := false
	for k in Scenery.marsh_keepouts(region, extra):
		if k.encloses(gr):
			covered = true
	assert_true(covered, "one keepout encloses the gate")
	var f := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), Vector2(1600, 1000), Scenery.marsh_keepouts(region, extra))
	for reed: Dictionary in f["reeds"]:
		assert_false(gr.has_point(reed["pos"]), "no reed on the gate")


## GFX-387: the plank platform hugs the hall (one walkway tile at the sides) and stays inside the court.
func test_plank_platform_hugs_hall() -> void:
	var hall := Rect2(450, 230, 160, 110)
	var court := Rect2(400, 190, 260, 250)
	var plat := SectCourt.plank_platform(hall, court)
	assert_true(court.encloses(plat), "platform inside the court")
	assert_true(plat.encloses(hall), "platform covers the hall")
	assert_true(plat.size.x <= hall.size.x + 33.0, "one walkway tile at the sides")
	assert_true(plat.size.y < court.size.y, "platform smaller than the court")


## GFX-387b: at least four wide (60+ px rect) murky patches exist.
func test_wide_murky_patches() -> void:
	var keep := Scenery.marsh_keepouts(_bone_marsh())
	var f := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), Vector2(1600, 1000), keep)
	var wide := 0
	for pool: Dictionary in f["pools"]:
		if (pool["rect"] as Rect2).size.x >= 62.0:
			wide += 1
	assert_true(wide >= 4, "4+ wide patches, got %d" % wide)


func test_pool_rims_are_broken_and_outside() -> void:
	var region := _bone_marsh()
	var f := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), Vector2(1600, 1000), Scenery.marsh_keepouts(region))
	for pool: Dictionary in f["pools"]:
		var pts: PackedVector2Array = pool["pts"]
		var c: Vector2 = pool["center"]
		var s := hash(str(pool["rect"]))
		var rim := Scenery.pool_rim(pts, c, s)
		assert_eq(rim.size(), Scenery.pool_rim(pts, c, s).size(), "rim deterministic")
		assert_true(rim.size() > 0 and rim.size() < pts.size(), "rim is broken, not a full ring: %d of %d" % [rim.size(), pts.size()])
		for t: Dictionary in rim:
			assert_true((t["pos"] as Vector2).distance_to(c) > 5.0, "tuft outside the water centre")


## GFX-505: damp patches are seeded, clear of keepouts and pools; the marsh ponds are dark water, not olive clay.
func test_damp_patches_and_dark_ponds() -> void:
	var region := _bone_marsh()
	var keep := Scenery.marsh_keepouts(region)
	var f := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), Vector2(1600, 1000), keep)
	var g := Scenery.marsh_features(hash("withered_bone_marsh|marsh"), Vector2(1600, 1000), keep)
	assert_true((f["damp"] as Array).size() >= 3, "damp patches placed")
	assert_eq(str(f["damp"]), str(g["damp"]), "damp patches deterministic")
	for d: Dictionary in f["damp"]:
		for k in keep:
			assert_false(k.intersects(d["rect"] as Rect2), "damp patch clear of keepouts")
		for pool: Dictionary in f["pools"]:
			assert_false((pool["rect"] as Rect2).intersects(d["rect"] as Rect2), "damp patch clear of pools")
	var ground := Color(str(region["map"]["ground"]))
	for lm: Dictionary in region["map"]["landmarks"]:
		if str(lm.get("kind", "")) == "pond":
			assert_true(Color(str(lm["color"])).get_luminance() < ground.get_luminance() - 0.04, "pond water darker than the ground")


## GFX-574: reed rings on the marsh's pond landmarks are seeded, 4-10 per pond and clear of paths, places and the jetty.
func test_pond_reed_ring() -> void:
	var region := _bone_marsh()
	var a := Scenery.pond_reed_ring(region)
	var b := Scenery.pond_reed_ring(region)
	assert_eq(a.size(), b.size(), "deterministic")
	var ponds := 0
	for lm: Dictionary in region["map"]["landmarks"]:
		if lm["kind"] == "pond":
			ponds += 1
	assert_true(a.size() >= ponds * 5 and a.size() <= ponds * 12, "about 6-12 tufts per pond, got %d for %d ponds" % [a.size(), ponds])
	for i in a.size():
		assert_eq(a[i]["pos"], b[i]["pos"], "same positions")
		for r in region["map"]["paths"]:
			assert_false(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])).grow(24.0).has_point(a[i]["pos"]), "tuft near a path")
		for lm: Dictionary in region["map"]["landmarks"]:
			if lm["kind"] == "jetty":
				var jr := Rect2(Vector2(float(lm["pos"][0]), float(lm["pos"][1])) - Vector2(float(lm["size"][0]), float(lm["size"][1])) / 2.0, Vector2(float(lm["size"][0]), float(lm["size"][1])))
				assert_false(jr.grow(24.0).has_point(a[i]["pos"]), "tuft near the jetty")
	assert_true(Scenery.pond_reed_ring({"id": "qingshi_village", "map": {"landmarks": region["map"]["landmarks"]}}).is_empty(), "other regions get none")


## GFX-576: the marsh floor is olive-brown, clearly less green than Qingshi's grass.
func test_marsh_floor_differs_from_qingshi() -> void:
	var marsh := Color(str(_bone_marsh()["map"]["ground"]))
	var qingshi := Color(str(data().regions["qingshi_village"]["map"]["ground"]))
	assert_true(marsh.g < qingshi.g - 0.15, "marsh green channel clearly lower")
	assert_true(marsh.r > marsh.g * 0.95, "marsh leans brown, not green")
	var img := GroundTiles.ground_image(marsh, "withered_bone_marsh", Vector2i(128, 128), false, "Summer", "bog", [], 1.0, {})
	var g := 0.0
	for y in 128:
		for x in 128:
			g += img.get_pixel(x, y).g
	assert_true(g / 16384.0 < qingshi.g - 0.12, "rendered marsh floor less green than Qingshi's base")
