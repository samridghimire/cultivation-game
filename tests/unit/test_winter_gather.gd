extends TestCase
## GFX-354b: winter tufts and flowers are halved, gathered near trees, stones and the map edge, and kept off paths and doors.

const REGIONS := ["qingshi_village", "azure_peak", "withered_bone_marsh", "misty_forest", "myriad_peaks_ridge", "fallen_star_market"]


func _decor(region: Dictionary) -> Array[Dictionary]:
	var rng := seeded_rng(11)
	return Scenery.place(region, rng)


func _size(region: Dictionary) -> Vector2:
	var a: Array = region["map"]["size"]
	return Vector2(float(a[0]), float(a[1]))


func _litter(items: Array[Dictionary]) -> int:
	var n := 0
	for d in items:
		if d["kind"] == "grass" or d["kind"] == "flower":
			n += 1
	return n


func test_winter_litter_is_at_most_55_percent_of_autumn() -> void:
	var gd := data()
	for rid: String in REGIONS:
		var region: Dictionary = gd.regions.get(rid, {})
		if region.is_empty():
			continue
		var items := _decor(region)
		var winter := Scenery.winter_gather(region, items, _size(region))
		assert_true(float(_litter(winter)) <= 0.55 * float(_litter(items)) + 0.001, rid + " winter litter <= 55% of autumn")
		assert_eq(winter.size() - _litter(winter), items.size() - _litter(items), rid + " trees and rocks untouched")


func test_winter_litter_stays_off_paths_and_doors() -> void:
	var gd := data()
	for rid: String in REGIONS:
		var region: Dictionary = gd.regions.get(rid, {})
		if region.is_empty():
			continue
		var paths: Array[Rect2] = []
		for r in region["map"].get("paths", []):
			paths.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])).grow(24.0))
		var doors := Scenery.winter_door_zones(region)
		for d in Scenery.winter_gather(region, _decor(region), _size(region)):
			if d["kind"] != "grass" and d["kind"] != "flower":
				continue
			for pr in paths:
				assert_true(not pr.has_point(d["pos"]), "%s tuft %s within 24 px of a path" % [rid, d["pos"]])
			for dz in doors:
				assert_true(not dz.has_point(d["pos"]), "%s tuft %s within 24 px of a door" % [rid, d["pos"]])


func test_winter_gather_is_stable() -> void:
	var region: Dictionary = data().regions["qingshi_village"]
	var items := _decor(region)
	assert_eq(Scenery.winter_gather(region, items, _size(region)), Scenery.winter_gather(region, items, _size(region)))


func test_winter_drifts_follow_the_soil_scale() -> void:
	var rect := Rect2(0, 0, 160, 96)
	for d in PlaceArt.winter_drifts(rect, 7, 2.0):
		assert_true(d.size.y <= 12.0 and d.size.x <= 48.0, "scaled drift %s" % d)
