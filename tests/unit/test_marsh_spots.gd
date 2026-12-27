extends TestCase
## GFX-362: each fishing place in a region has water under it, and the Rotting Boardwalk draws its planks.


func test_every_fishing_place_has_water() -> void:
	var d := data()
	for region: Dictionary in d.regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") != "fishing":
				continue
			var half := Vector2(float(place["size"][0]), float(place["size"][1])) / 2.0
			var rect := Rect2(Vector2(float(place["pos"][0]), float(place["pos"][1])) - half, half * 2.0).grow(8.0)
			var wet := false
			for lm: Dictionary in region["map"].get("landmarks", []):
				if lm.get("kind", "") != "pond" and lm.get("kind", "") != "stream":
					continue
				var lh := Vector2(float(lm["size"][0]), float(lm["size"][1])) / 2.0
				if rect.intersects(Rect2(Vector2(float(lm["pos"][0]), float(lm["pos"][1])) - lh, lh * 2.0)):
					wet = true
			assert_true(wet, "%s / %s has water at its rect" % [region["id"], place["display_name"]])


func test_bog_pond_shore_has_a_post() -> void:
	var d := data()
	var found := false
	for place: Dictionary in d.regions["withered_bone_marsh"]["places"]:
		if place.get("type", "") == "fishing" and place.get("end_piece", "") == "fishing_post":
			found = true
			assert_eq(PlaceArt.fishing_post_rects(Vector2(float(place["size"][0]), float(place["size"][1]))).size(), 3)
	assert_true(found, "Bog Pond Shore has a fishing_post")


func test_boardwalk_exit_draws_planks() -> void:
	var d := data()
	var found := false
	for place: Dictionary in d.regions["withered_bone_marsh"]["places"]:
		if place.get("type", "") == "travel" and place.get("end_piece", "") == "boardwalk":
			found = true
			var planks := PlaceArt.boardwalk_planks(Vector2(float(place["size"][0]), float(place["size"][1])))
			assert_eq(planks.size(), 5)
			assert_true(planks[4].position.x > -float(place["pos"][0]), "planks stay inside the map edge")
	assert_true(found, "Rotting Boardwalk has an end_piece")


## GFX-531: no person's post or spot (rain, work...) lies inside a pond, so nobody stands on the water or ice.
## (Was marsh-only; the review widened it to every region after misty_forest forager_pu's work spot sat in a pond.)
func test_no_person_spot_in_a_pond() -> void:
	var d := data()
	for nd: Dictionary in d.npcs.values():
		var region: Dictionary = d.regions.get(str(nd.get("region", "")), {})
		if region.is_empty():
			continue
		var ponds: Array[Rect2] = []
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if lm.get("kind", "") == "pond":
				var lh := Vector2(float(lm["size"][0]), float(lm["size"][1])) / 2.0
				ponds.append(Rect2(Vector2(float(lm["pos"][0]), float(lm["pos"][1])) - lh, lh * 2.0))
		var pts: Array = [nd.get("pos", [])]
		for v: Variant in (nd.get("spots", {}) as Dictionary).values():
			if v is Array:
				pts.append(v)
		for p: Variant in pts:
			if p is Array and (p as Array).size() == 2:
				for r: Rect2 in ponds:
					assert_false(r.has_point(Vector2(float(p[0]), float(p[1]))), "%s has a spot in a pond" % nd.get("id", ""))
