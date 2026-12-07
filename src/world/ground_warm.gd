class_name GroundWarm
extends RefCounted
## PERF-017: bakes the ground of the regions one road away on a worker thread a couple of seconds after a region loads,
## into GroundCache, so the first visit reads a PNG instead of building (Fallen Star in Winter took ~380 ms cold).
## The thread runs only GroundTiles.ground_image (pure pixels) and the cache write; arguments are built on the main
## thread by `args_for`, the same ones world.gd's _draw passes, so the memory/disk keys match.


## GFX-130: path rects clover keeps off and the worn ellipses round places, in ground-texture px.
static func life_for(region: Dictionary, sc: float) -> Dictionary:
	var map: Dictionary = region.get("map", {})
	var avoid: Array = []
	for r in map.get("paths", []):
		avoid.append(Rect2(float(r[0]) / sc, float(r[1]) / sc, float(r[2]) / sc, float(r[3]) / sc))
	var zones := Scenery.paved_zones(map, sc)
	var worn: Array = []
	for pl in region.get("places", []):
		var k := Npcs.place_keepout(pl)
		var e := Rect2(k.get_center() - k.size * 0.65, k.size * 1.3)
		var ok := true
		for z: Rect2 in zones:
			if z.intersects(Rect2(e.position / sc, e.size / sc)):
				ok = false
		if ok:
			worn.append(Rect2(e.position / sc, e.size / sc))
	for r in worn:
		avoid.append(r)
	var trails: Array = []
	if str(map.get("ground_style", "grass")) == "scree" and bool(map.get("side_trails", false)):  # GFX-337: off by default, they read as ghost L-lines
		trails = _trails(map, region.get("places", []), sc)  # GFX-279
	return {"avoid": avoid, "worn": worn, "trails": trails, "path_color": Color(map.get("path_color", "8a7350")), "speckle": float(map.get("speckle", 1.0)), "alpine_meadow": map.get("alpine_meadow", false)}


## GFX-279: a thin packed-earth strip from the nearest road rect to each place's door (a short jog of three strips,
## ground px). Skips places that already touch a road.
static func _trails(map: Dictionary, places: Array, sc: float) -> Array:
	var roads: Array[Rect2] = []
	for r in map.get("paths", []):
		roads.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
	var out: Array = []
	if roads.is_empty():
		return out
	for pl in places:
		var k := Npcs.place_keepout(pl)
		var cx := k.get_center().x
		var best := Rect2()
		var best_gap := INF
		for rd in roads:
			if cx < rd.position.x or cx > rd.end.x:
				continue
			var gap := maxf(maxf(rd.position.y - k.end.y, k.position.y - rd.end.y), 0.0)
			if gap < best_gap:
				best_gap = gap
				best = rd
		if best_gap == INF or best_gap < 4.0 or best_gap > 110.0:
			continue
		var y0 := best.end.y if k.position.y > best.end.y else k.end.y
		var y1 := k.position.y if k.position.y > best.end.y else best.position.y
		var top := minf(y0, y1)
		var span := absf(y1 - y0)
		if span < 28.0:
			out.append(Rect2((cx - 8.0) / sc, top / sc, 16.0 / sc, span / sc))
			continue
		# GFX-282: a jog: the road-side leg sits `dx` to one side, a cross piece at mid height, the door-side leg at the door.
		var h := absi(hash("%s|jog" % str(pl.get("id", cx)))) % 4
		var dx := (20.0 + 6.0 * float(h)) * (1.0 if h % 2 == 0 else -1.0)
		var rx := clampf(cx + dx, best.position.x + 10.0, best.end.x - 10.0)
		var mid := top + span * 0.5
		var road_side_top := top if y0 < y1 else mid
		var door_side_top := mid if y0 < y1 else top
		out.append(Rect2((rx - 8.0) / sc, road_side_top / sc, 16.0 / sc, span * 0.5 / sc))
		out.append(Rect2((minf(rx, cx) - 8.0) / sc, (mid - 8.0) / sc, (absf(rx - cx) + 16.0) / sc, 16.0 / sc))
		out.append(Rect2((cx - 8.0) / sc, door_side_top / sc, 16.0 / sc, span * 0.5 / sc))
	return out


## The ground_texture arguments region `region` draws in `season` (calendar season), or {} when a sprite replaces the ground.
static func args_for(region: Dictionary, rid: String, season: String, sc: float) -> Dictionary:
	if Sprites.first(["ground_" + rid, "ground"]) != null:
		return {}
	var map: Dictionary = region.get("map", {})
	var size := Vector2(float(map.get("size", [1600, 1000])[0]), float(map.get("size", [1600, 1000])[1]))
	return {
		"base": Color(map.get("ground", "4d6b3c")), "rid": rid, "size_px": Vector2i(ceili(size.x / sc), ceili(size.y / sc)),
		"flowers": ["Spring", "Summer"].has(season), "season": GroundTiles.ground_season(season, map),
		"style": str(map.get("ground_style", "grass")), "zones": Scenery.paved_zones(map, sc),
		"scree": float(map.get("scree_density", 1.0)), "life": life_for(region, sc),
	}


static func key_of(a: Dictionary) -> String:
	return GroundTiles.memory_key(a["base"], a["rid"], a["size_px"], a["flowers"], a["season"], a["style"], a["zones"], a["scree"], a["life"])


static var _queued: Dictionary = {}


## Queues a background bake of one region's ground. Returns true when a task was started.
static func warm(region: Dictionary, rid: String, season: String) -> bool:
	if not GroundCache.enabled or not GroundCache.threaded:
		return false
	var a := args_for(region, rid, season, float(Sprites.scale()))
	if a.is_empty() or a["size_px"].x * a["size_px"].y < GroundCache.MIN_PIXELS:
		return false
	var mem := key_of(a)
	var disk_key := GroundCache.key([mem])
	# PERF-026: a queued bake blocks a repeat only while it runs; once done, a file the cache pruned is baked again.
	if (_queued.has(disk_key) and not _queued[disk_key][0]) or GroundTiles.is_cached(mem) or GroundCache.has(disk_key):
		return false
	var done := [false]
	_queued[disk_key] = done
	GroundTiles._byte_to_float()  # lazy table: build it here, not racily on the worker
	DirAccess.make_dir_recursive_absolute(GroundCache.dir)
	var d := GroundCache.dir
	GroundCache._reap()
	GroundCache._tasks.append(WorkerThreadPool.add_task(func() -> void:
		var img := GroundTiles.ground_image(a["base"], a["rid"], a["size_px"], a["flowers"], a["season"], a["style"], a["zones"], a["scree"], a["life"])
		GroundCache._write(d, disk_key, img)
		done[0] = true))
	return true


## Bakes the regions one road from `rid` for `season`; returns how many tasks started.
static func warm_neighbours(data: GameData, rid: String, season: String) -> int:
	var n := 0
	for route: Dictionary in data.regions.get(rid, {}).get("routes", []):
		var to := str(route.get("to", ""))
		if data.regions.has(to) and warm(data.regions[to], to, season):
			n += 1
	return n


## PERF-022: the season that follows the current one when it ends within this many days.
const NEXT_SEASON_WITHIN := 7


## Bakes the neighbours for the current season, then, when the season ends within NEXT_SEASON_WITHIN days, the next
## season's ground of the current region and its neighbours (lowest priority: queued last). Returns tasks started.
static func warm_all(data: GameData, rid: String, total_days: int) -> int:
	var n := warm_neighbours(data, rid, Calendar.season_of(total_days))
	if Calendar.days_left_in_season(total_days) > NEXT_SEASON_WITHIN:
		return n
	var next := Calendar.season_of(total_days + Calendar.days_left_in_season(total_days) + 1)
	if data.regions.has(rid) and warm(data.regions[rid], rid, next):
		n += 1
	return n + warm_neighbours(data, rid, next)
