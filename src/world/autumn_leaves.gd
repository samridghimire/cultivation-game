class_name AutumnLeaves
extends RefCounted
## GFX-296: where fallen leaves lie on a region's ground in Autumn: litter under each tree (in the tree's own colours),
## small drifts against fences and house walls, and a few on road edges. Pure placement maths (no drawing),
## deterministic from the region id and cached per region; world.gd draws it inside its ground pass.

const BANK_KINDS := ["house", "fence", "wall", "hut", "shed"]
const CROWN_RADIUS := 22.0  ## px: litter lies within this of a tree's foot (scaled by the tree's scale)

static var _cache: Dictionary = {}


## WU-690: drop the cached layouts (tests and the load-time sim).
static func clear_cache() -> void:
	_cache.clear()


## {leaves: Array[{rect: Rect2, color: Color}]}. `decor` is the region's Scenery.place result (trees give the litter).
static func layout(region: Dictionary, map_size: Vector2, decor: Array = []) -> Dictionary:
	var rid := str(region.get("id", ""))
	var key := rid + "|%d,%d|%d" % [int(map_size.x), int(map_size.y), decor.size()]
	if rid != "" and _cache.has(key):
		return _cache[key]
	var out := _build(region, map_size, decor)
	if rid != "":
		_cache[key] = out
	return out


static func _build(region: Dictionary, map_size: Vector2, decor: Array) -> Dictionary:
	var rid := str(region.get("id", ""))
	var map: Dictionary = region.get("map", {})
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(rid + "|autumn_leaves")
	var roads: Array[Rect2] = []
	for p: Array in map.get("paths", []):
		roads.append(Rect2(float(p[0]), float(p[1]), float(p[2]), float(p[3])))
	var solids: Array[Rect2] = []
	var banks: Array[Rect2] = []
	for lm: Dictionary in map.get("landmarks", []):
		var r := _rect(lm)
		solids.append(r)
		if str(lm.get("kind", "")) in BANK_KINDS:
			banks.append(r)
	var spots: Array[Vector2] = []
	for place: Dictionary in region.get("places", []):
		if place.has("festival_only"):
			continue
		var pr := _rect(place)
		solids.append(pr)
		spots.append(pr.get_center())
		banks.append(pr)
	var leaves: Array = []
	for d: Dictionary in decor:  # GFX-298: 2-3 clumps of 4-12 leaves round the canopy edge of every autumn-coloured tree
		if str(d.get("kind", "")) != "tree" or str(d.get("tree_kind", "round")) in ["pine", "bamboo", "dead", "fir"]:
			continue
		var pos: Vector2 = d["pos"]
		var k: float = float(d.get("scale", 1.0))
		var look := Scenery.tree_look("Autumn", int(pos.x) * 7 + int(pos.y) * 13, d.get("color", Color("2e5a2a")), str(d.get("tree_kind", "round")))
		var tone: Color = look["canopy"]
		for c in rng.randi_range(2, 3):
			var a := rng.randf() * TAU
			var centre := pos + Vector2(cos(a), sin(a) * 0.5) * CROWN_RADIUS * k * rng.randf_range(0.7, 1.1) + Vector2(0.0, 14.0 * k)
			_clump(leaves, rng, centre, 9.0, tone, roads, solids, Rect2(), spots, map_size)
	for b: Rect2 in banks:  # small drifts along the foot of walls and fences
		var x := b.position.x + rng.randf_range(0.0, 20.0)
		while x < b.end.x - 6.0:
			if rng.randf() < 0.45:
				_clump(leaves, rng, Vector2(x + 7.0, b.end.y + 4.0), 7.0, _tone(rng), roads, solids, b, spots, map_size)
			x += rng.randf_range(24.0, 56.0)
		for cx: float in [b.position.x - 4.0, b.end.x + 4.0]:  # GFX-298: the corners collect the most
			_clump(leaves, rng, Vector2(cx, b.end.y + 4.0), 7.0, _tone(rng), roads, solids, b, spots, map_size)
	for road: Rect2 in roads:  # a few on the edges, never on the road itself
		var horizontal := road.size.x >= road.size.y
		var length := road.size.x if horizontal else road.size.y
		for i in clampi(roundi(length / 40.0), 2, 30):
			var t := rng.randf() * length
			var side := -4.0 if rng.randf() < 0.5 else road.size.y + 1.0
			var at := Vector2(road.position.x + t, road.position.y + side) if horizontal else Vector2(road.position.x + (-4.0 if side < 0.0 else road.size.x + 1.0), road.position.y + t)
			_add(leaves, rng, at, _tone(rng), roads, solids, Rect2(), spots, map_size)
	return {"leaves": leaves}


static func _tone(rng: RandomNumberGenerator) -> Color:
	return Color(Scenery.AUTUMN_TONES[rng.randi() % Scenery.AUTUMN_TONES.size()])


## GFX-298: 4-12 leaves scattered within `radius` of `centre`, tinted from `tone` and the warm palette.
static func _clump(out: Array, rng: RandomNumberGenerator, centre: Vector2, radius: float, tone: Color, roads: Array[Rect2], solids: Array[Rect2], own: Rect2, spots: Array[Vector2], map_size: Vector2) -> void:
	for i in rng.randi_range(4, 12):
		var a := rng.randf() * TAU
		var dist := sqrt(rng.randf()) * radius
		var t := tone if rng.randf() < 0.5 else _tone(rng)
		_add(out, rng, centre + Vector2(cos(a) * dist, sin(a) * dist * 0.6), t, roads, solids, own, spots, map_size)


static func _add(out: Array, rng: RandomNumberGenerator, at: Vector2, tone: Color, roads: Array[Rect2], solids: Array[Rect2], own: Rect2, spots: Array[Vector2], map_size: Vector2) -> void:
	var size := Vector2(5, 3) if rng.randf() < 0.35 else (Vector2(4, 3) if rng.randf() < 0.6 else Vector2(3, 3))
	var r := Rect2(at.round(), size)
	if r.position.x < 4.0 or r.position.y < 4.0 or r.end.x > map_size.x - 4.0 or r.end.y > map_size.y - 4.0:
		return
	for road: Rect2 in roads:
		if road.intersects(r):
			return
	for s: Rect2 in solids:
		if s != own and s.intersects(r):
			return
	for sp: Vector2 in spots:
		if r.grow(10.0).has_point(sp):
			return
	var c := tone.lightened(rng.randf_range(0.0, 0.2))
	out.append({"rect": r, "color": c})


static func _rect(d: Dictionary) -> Rect2:
	var sz := Vector2(float(d.get("size", [64, 64])[0]), float(d.get("size", [64, 64])[1]))
	var c := Vector2(float(d.get("pos", [0, 0])[0]), float(d.get("pos", [0, 0])[1]))
	return Rect2(c - sz / 2.0, sz)
