class_name SummerTouches
extends RefCounted
## GFX-300: drawn summer touches, only in Summer: lotus pads and pink lotus flowers on ponds (never over the jetty or a place),
## taller grass clumps along fences and field edges, sunflowers by houses of yard regions. Pure placement maths,
## deterministic from the region id, cached per (region, size). Also the sun-bleached road tint strength.

const ROAD_TINT := Color(1.0, 0.95, 0.8, 0.07)  ## laid over roads: about 7% lighter, warm

static var _cache: Dictionary = {}


## {pads: Array[{pos: Vector2, r: float}], lotus: Array[Vector2], clumps: Array[Vector2], sunflowers: Array[Vector2]}
## (all empty outside Summer).
## GFX-301: `stands` are where named people stand (their labels float above); pads keep off the jetty as drawn and off those labels.
static func layout(region: Dictionary, map_size: Vector2, season: String, stands: Array = []) -> Dictionary:
	if season != "Summer":
		return {"pads": [], "lotus": [], "clumps": [], "sunflowers": []}
	var rid := str(region.get("id", ""))
	var key := "%s|%d,%d" % [rid, int(map_size.x), int(map_size.y)]
	if rid != "" and _cache.has(key):
		return _cache[key]
	var out := _build(region, map_size, stands)
	if rid != "":
		_cache[key] = out
	return out


static func _build(region: Dictionary, map_size: Vector2, stands: Array) -> Dictionary:
	var map: Dictionary = region.get("map", {})
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(region.get("id", "")) + "|summer_touches")
	var keep: Array[Rect2] = []
	var roads: Array[Rect2] = []
	for p: Array in map.get("paths", []):
		roads.append(Rect2(float(p[0]), float(p[1]), float(p[2]), float(p[3])).grow(4.0))
	for place: Dictionary in region.get("places", []):
		keep.append(_rect(place).grow(14.0))
	var pads: Array = []
	var lotus: Array = []
	var clumps: Array = []
	var sun: Array = []
	for lm: Dictionary in map.get("landmarks", []):
		var r := _rect(lm)
		match str(lm.get("kind", "")):
			"jetty":
				keep.append(r.grow(10.0))
				keep.append((Scenery.jetty_layout(region, lm)["rect"] as Rect2).grow(12.0))  # GFX-301: the jetty as drawn
	var labels: Array[Rect2] = []
	for st in stands:
		labels.append(Rect2((st as Vector2) + Vector2(-56, -36), Vector2(112, 46)))
	for lm: Dictionary in map.get("landmarks", []):
		var r := _rect(lm)
		match str(lm.get("kind", "")):
			"pond":
				var want := 6  # GFX-360: at most six, scattered (no square grid), none near the shore
				var tries := 0
				var made := 0
				while made < want and tries < 240:
					tries += 1
					var a := rng.randf() * TAU
					var d := sqrt(rng.randf()) * 0.62
					var at := r.get_center() + Vector2(cos(a) * r.size.x * 0.5 * d, sin(a) * r.size.y * 0.5 * d)
					var pr := rng.randf_range(6.0, 8.0)  # GFX-301: ~1.5x larger so they read
					var box := Rect2(at - Vector2(pr, pr), Vector2(pr, pr) * 2.0)
					if _hits(box, keep) or (tries < 160 and _hits(box, labels)):
						continue
					if tries < 160 and _pad_too_aligned(at.round(), pads):
						continue
					pads.append({"pos": at.round(), "r": pr})
					if lotus.size() < 3 and made % 3 == 1:
						lotus.append(at.round())
					made += 1
			"fence":
				var x := r.position.x
				while x <= r.end.x:
					clumps.append(Vector2(x, r.end.y + 2.0))
					x += 34.0
			"field":
				for fx in [r.position.x + 6.0, r.end.x - 6.0]:
					clumps.append(Vector2(fx, r.end.y + 3.0))
				clumps.append(Vector2(r.get_center().x, r.end.y + 3.0))
			"house":
				if bool(map.get("yards", false)):
					sun.append(Vector2(r.position.x - 6.0, r.end.y - 2.0))
					sun.append(Vector2(r.end.x + 6.0, r.end.y - 2.0))
	var cl: Array = []
	for c: Vector2 in clumps:
		if not _hits(Rect2(c - Vector2(6, 10), Vector2(12, 12)), keep + roads) and _inside(c, map_size):
			cl.append(c.round())
	var sf: Array = []
	for s: Vector2 in sun:
		if not _hits(Rect2(s - Vector2(5, 14), Vector2(10, 16)), keep + roads) and _inside(s, map_size):
			sf.append(s.round())
	return {"pads": pads, "lotus": lotus, "clumps": cl, "sunflowers": sf}


static func _inside(p: Vector2, size: Vector2) -> bool:
	return p.x > 12.0 and p.y > 16.0 and p.x < size.x - 12.0 and p.y < size.y - 8.0


static func _hits(r: Rect2, rects: Array) -> bool:
	for k: Rect2 in rects:
		if k.intersects(r):
			return true
	return false


static func _rect(d: Dictionary) -> Rect2:
	var sz := Vector2(float(d.get("size", [64, 64])[0]), float(d.get("size", [64, 64])[1]))
	var c := Vector2(float(d.get("pos", [0, 0])[0]), float(d.get("pos", [0, 0])[1]))
	return Rect2(c - sz / 2.0, sz)


## GFX-360: true when a pad at `at` is within 18 px of another pad, or lines up with one on x or y (within 4 px): pads
## then never form a square grid.
static func _pad_too_aligned(at: Vector2, pads: Array) -> bool:
	for q: Dictionary in pads:
		var o: Vector2 = q["pos"]
		if o.distance_to(at) < 18.0 or absf(o.x - at.x) < 4.0 or absf(o.y - at.y) < 4.0:
			return true
	return false
