class_name WinterSnow
extends RefCounted
## GFX-293: where Winter snow lies on a region's ground: drifts against walls and road edges, scattered patches on open
## ground, and the rim of frozen ponds. Pure placement maths (no drawing), deterministic from the region id, so the
## drifts never move between loads. world.gd draws the result inside its ground pass (no node per drift).

const BANK_KINDS := ["house", "fence", "wall", "hut", "shed"]
const DOOR_HALF := 14.0  ## px either side of a building's centre kept clear (the doorway)
const PATCHES_PER_SCREEN := 30
const SCREEN := Vector2(1280, 720)


## {drifts: Array[{rect: Rect2, h: float}], patches: Array[{rect: Rect2, seed: int, specks: Array[Rect2]}]}
static func layout(region: Dictionary, map_size: Vector2) -> Dictionary:
	var rid := str(region.get("id", ""))
	var map: Dictionary = region.get("map", {})
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(rid + "|winter_snow")
	var roads: Array[Rect2] = []
	for p: Array in map.get("paths", []):
		roads.append(Rect2(float(p[0]), float(p[1]), float(p[2]), float(p[3])))
	var solids: Array[Rect2] = []  # footprints of everything a drift must not cover
	var banks: Array[Rect2] = []  # footprints a drift leans against
	var bank_doors: Array[bool] = []
	for lm: Dictionary in map.get("landmarks", []):
		var r := _rect(lm)
		solids.append(r)
		if str(lm.get("kind", "")) in BANK_KINDS:
			banks.append(r)
			bank_doors.append(str(lm.get("kind", "")) != "fence" and str(lm.get("kind", "")) != "wall")
	var spots: Array[Vector2] = []
	for place: Dictionary in region.get("places", []):
		if place.has("festival_only"):
			continue
		var pr := _rect(place)
		solids.append(pr)
		spots.append(pr.get_center())
		banks.append(pr)
		bank_doors.append(true)
	var drifts: Array = []
	for i in banks.size():
		var b := banks[i]
		var x := b.position.x + rng.randf_range(0.0, 16.0)
		while x < b.end.x - 12.0:
			var w := rng.randf_range(22.0, 46.0)
			var h := rng.randf_range(5.0, 12.0)
			var r := Rect2(x, b.end.y - h * 0.5, minf(w, b.end.x - x), h)
			var skip := bank_doors[i] and absf(r.get_center().x - b.get_center().x) < DOOR_HALF + r.size.x * 0.5
			if not skip and _clear(r, roads, solids, banks[i], spots, map_size):
				drifts.append({"rect": r, "h": h})
			x += w + rng.randf_range(4.0, 20.0)
	for road: Rect2 in roads:  # both edges of every road, a drift every 24-48 px
		var horizontal := road.size.x >= road.size.y
		for side in [-1, 1]:
			var t := (road.position.x if horizontal else road.position.y) + rng.randf_range(0.0, 24.0)
			var limit := road.end.x if horizontal else road.end.y
			while t < limit - 20.0:
				var w := rng.randf_range(16.0, 30.0)
				var h := rng.randf_range(4.0, 9.0)
				var r: Rect2
				if horizontal:
					r = Rect2(t, (road.position.y - h) if side < 0 else road.end.y, w, h)
				else:
					r = Rect2((road.position.x - h) if side < 0 else road.end.x, t, h, w)
				if _clear(r, roads, solids, Rect2(), spots, map_size):
					drifts.append({"rect": r, "h": h})
				t += rng.randf_range(24.0, 48.0)
	var count := clampi(roundi(PATCHES_PER_SCREEN * map_size.x * map_size.y / (SCREEN.x * SCREEN.y)), 20, 160)
	var patches: Array = []
	var tries := 0
	while patches.size() < count and tries < count * 6:
		tries += 1
		var size := Vector2(rng.randf_range(18.0, 70.0), rng.randf_range(10.0, 34.0))
		var pos := Vector2(rng.randf_range(10.0, maxf(11.0, map_size.x - size.x - 10.0)), rng.randf_range(10.0, maxf(11.0, map_size.y - size.y - 10.0)))
		var r := Rect2(pos, size)
		if not _clear(r, roads, solids, Rect2(), spots, map_size):
			continue
		var specks: Array[Rect2] = []
		if size.x > 48.0:  # the largest patches show bare earth through
			for k in 2:
				specks.append(Rect2(pos + Vector2(rng.randf_range(0.25, 0.7) * size.x, rng.randf_range(0.3, 0.6) * size.y), Vector2(3, 2)))
		patches.append({"rect": r, "seed": rng.randi(), "specks": specks})
	return {"drifts": drifts, "patches": patches}


## True when `r` stays on the map, off every road and every solid footprint except `own`, and off a place's interaction spot.
static func _clear(r: Rect2, roads: Array[Rect2], solids: Array[Rect2], own: Rect2, spots: Array[Vector2], map_size: Vector2) -> bool:
	if r.position.x < 6.0 or r.position.y < 6.0 or r.end.x > map_size.x - 6.0 or r.end.y > map_size.y - 6.0:
		return false
	for road: Rect2 in roads:
		if road.intersects(r):
			return false
	for s: Rect2 in solids:
		if s != own and s.intersects(r):
			return false
	if own == Rect2():  # open-ground patches and road drifts keep clear of every place's spot
		for sp: Vector2 in spots:
			if r.grow(10.0).has_point(sp):
				return false
	return true


static func _rect(d: Dictionary) -> Rect2:
	var sz := Vector2(float(d.get("size", [64, 64])[0]), float(d.get("size", [64, 64])[1]))
	var c := Vector2(float(d.get("pos", [0, 0])[0]), float(d.get("pos", [0, 0])[1]))
	return Rect2(c - sz / 2.0, sz)
