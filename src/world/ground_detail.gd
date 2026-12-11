class_name GroundDetail
extends RefCounted
## GFX-298: small ground detail on open grass (tufts, pebbles, tiny flowers in Spring/Summer, dry stalks in Autumn),
## about one per 48x48 px. Nothing in Winter (snow covers it) or on non-grass ground. Pure placement maths,
## deterministic from the region id and season, cached; never on roads, places, landmarks (water included), NPC spots or trees.

const CELL := 48.0
const PEBBLE := Color("8a8a80")
const TREE_PEBBLES := 2  ## GFX-360b: pebbles allowed near one tree
const TREE_PEBBLE_REACH := 40.0
const GRASS_STYLES := ["grass", "litter"]
const FLOWER_TONES: PackedStringArray = ["f2e9a0", "f4f0f0", "e8a0c0", "c0a0e8"]

static var _cache: Dictionary = {}


## WU-690: drop the cached layouts (tests and the load-time sim).
static func clear_cache() -> void:
	_cache.clear()


## {items: Array[{rect: Rect2, color: Color}]} (empty in Winter or off grass).
static func layout(region: Dictionary, map_size: Vector2, season: String, decor: Array = []) -> Dictionary:
	var rid := str(region.get("id", ""))
	var key := "%s|%s|%d,%d|%d" % [rid, season, int(map_size.x), int(map_size.y), decor.size()]
	if rid != "" and _cache.has(key):
		return _cache[key]
	var out := _build(region, map_size, season, decor)
	if rid != "":
		_cache[key] = out
	return out


static func _build(region: Dictionary, map_size: Vector2, season: String, decor: Array) -> Dictionary:
	var map: Dictionary = region.get("map", {})
	var items: Array = []
	if season == "Winter" or str(map.get("ground_style", "grass")) not in GRASS_STYLES:
		return {"items": items}
	var rid := str(region.get("id", ""))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(rid + "|ground_detail|" + season)
	var blocked: Array[Rect2] = []
	for p: Array in map.get("paths", []):
		blocked.append(Rect2(float(p[0]), float(p[1]), float(p[2]), float(p[3])).grow(3.0))
	for lm: Dictionary in map.get("landmarks", []):
		blocked.append(_rect(lm).grow(3.0))
	for place: Dictionary in region.get("places", []):
		blocked.append(_rect(place).grow(6.0))
	for sq: Variant in [map.get("square", null)]:
		if sq is Array and (sq as Array).size() >= 4:
			blocked.append(Rect2(float(sq[0]), float(sq[1]), float(sq[2]), float(sq[3])))
	for sp: Variant in region.get("npc_spots", []):
		if sp is Array and (sp as Array).size() >= 2:
			blocked.append(Rect2(float(sp[0]) - 18.0, float(sp[1]) - 18.0, 36.0, 36.0))
	for d: Dictionary in decor:
		if d.has("pos") and d["pos"] is Vector2:
			blocked.append(Rect2((d["pos"] as Vector2) - Vector2(10, 10), Vector2(20, 20)))
	var trees: Array[Vector2] = []  # GFX-360b: at most TREE_PEBBLES pebbles near each tree, never a ring
	for d: Dictionary in decor:
		if d.has("pos") and d["pos"] is Vector2 and str(d.get("kind", "")) == "tree":
			trees.append(d["pos"])
	var tree_pebbles: Dictionary = {}
	var cols := int(map_size.x / CELL)
	var rows := int(map_size.y / CELL)
	for cy in rows:
		for cx in cols:
			var at := Vector2((cx + rng.randf_range(0.15, 0.85)) * CELL, (cy + rng.randf_range(0.15, 0.85)) * CELL).round()
			var roll := rng.randf()
			var size := Vector2(3, 2)
			var color: Color
			if season == "Autumn":
				color = Color("8a7a3a") if roll < 0.6 else Color("6a5a30")  # dry stalks
				size = Vector2(1, 4) if roll < 0.6 else Vector2(3, 2)
			elif roll < 0.5:
				color = Color("3f6a30")  # tuft
				size = Vector2(3, 3)
			elif roll < 0.75:
				color = PEBBLE  # pebble
			else:
				color = Color(FLOWER_TONES[rng.randi() % FLOWER_TONES.size()]) if season in ["Spring", "Summer"] else Color("3f6a30")
				size = Vector2(2, 2)
			var r := Rect2(at, size)
			if r.position.x < 8.0 or r.position.y < 8.0 or r.end.x > map_size.x - 8.0 or r.end.y > map_size.y - 8.0:
				continue
			var ok := true
			for b: Rect2 in blocked:
				if b.intersects(r):
					ok = false
					break
			if ok and color == PEBBLE:
				for ti in trees.size():
					if (trees[ti] - r.position).length() < TREE_PEBBLE_REACH:
						if int(tree_pebbles.get(ti, 0)) >= TREE_PEBBLES:
							ok = false
						else:
							tree_pebbles[ti] = int(tree_pebbles.get(ti, 0)) + 1
						break
			if ok:
				items.append({"rect": r, "color": color})
	return {"items": items}


static func _rect(d: Dictionary) -> Rect2:
	var sz := Vector2(float(d.get("size", [64, 64])[0]), float(d.get("size", [64, 64])[1]))
	var c := Vector2(float(d.get("pos", [0, 0])[0]), float(d.get("pos", [0, 0])[1]))
	return Rect2(c - sz / 2.0, sz)
