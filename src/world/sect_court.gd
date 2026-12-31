class_name SectCourt
extends RefCounted
## GFX-068: the paved court in front of a sect hall and the mountain gate where the main path enters its region.
## Pure geometry (court_rect, gate) plus small _draw helpers; no node access.

const SCALE := 1.6
const STONE := 16.0
const TOP_MARGIN := 22.0  ## grass between the court's north edge and the hall roof
const GATE_X := 250.0  ## how far in from the map edge the gate stands (GFX-074: its pillars stand >= 120 px clear of the exit post)
const EXIT_CLEAR := 120.0
const GATE_STEP := 40.0  ## WU-526: how far the gate slides along the road per try
const GATE_STEPS := 12


static func _rect(entry: Dictionary) -> Rect2:
	var pos: Array = entry.get("pos", [0, 0])
	var size: Array = entry.get("size", [64, 64])
	return Rect2(Vector2(float(pos[0]) - float(size[0]) / 2.0, float(pos[1]) - float(size[1]) / 2.0), Vector2(float(size[0]), float(size[1])))


## True for a hall that belongs to a sect (MISSION-002's `sect` field).
static func is_sect_hall(place: Dictionary) -> bool:
	return String(place.get("type", "")) == "sect_hall" and String(place.get("sect", "")) != ""


## GFX-247: the sect whose court drills at `place`: its own `sect`, else (an open recruitment hall) the one sect whose
## home_region is `region_id`; "" when none or when two sects claim the region. `sects` is GameData.sects (id -> SectDef).
static func drill_sect_id(place: Dictionary, region_id: String, sects: Dictionary) -> String:
	if String(place.get("type", "")) != "sect_hall":
		return ""
	var own := String(place.get("sect", ""))
	if own != "":
		return own
	var found := ""
	for id: String in sects:
		if (sects[id] as SectDef).home_region == region_id:
			if found != "":
				return ""
			found = id
	return found


## GFX-070: the court under `hall`: the hall stands in its north half (22 px of grass above it for the label),
## the rest of the court lies south of it. Inside the map and clear of every path and other place.
## Tries smaller scales until one is clear; the hall's own rect is the last resort.
static func court_rect(hall: Dictionary, region: Dictionary) -> Rect2:
	var hr := _rect(hall)
	var map_size := Vector2(float(region["map"]["size"][0]), float(region["map"]["size"][1]))
	var bounds := Rect2(Vector2.ZERO, map_size).grow(-8.0)
	for scale in [1.9, 1.7, 1.5, 1.35]:
		var size := Vector2(hr.size.x * (1.0 + (scale - 1.0) * 0.7), hr.size.y * scale)
		var r := Rect2(Vector2(hr.get_center().x - size.x / 2.0, hr.position.y - TOP_MARGIN), size)
		if bounds.encloses(r) and _clear(r, hall, region):
			return r
	# GFX-074: a hall hemmed in by neighbours gets a wide, shallow court (sideways and north, hardly any south).
	for ext in [40.0, 28.0, 16.0]:
		var r := Rect2(hr.position.x - ext, hr.position.y - TOP_MARGIN, hr.size.x + ext * 2.0, hr.size.y + TOP_MARGIN + 4.0)
		if bounds.encloses(r) and _clear(r, hall, region):
			return r
	return hr


## GFX-121: the ground a sect hall stands on: `hall_ground` on the place (planks | terrace | stone, default stone).
const GROUNDS: Array[String] = PlaceLooks.HALL_GROUNDS


static func court_style(place: Dictionary) -> String:
	var g := String(place.get("hall_ground", "stone"))
	return g if GROUNDS.has(g) else "stone"


## GFX-071: what a place really covers: the drawn landmark (about 1.3x its size), the 22 px label band above
## it and 12 px of clearance.
static func place_footprint(place: Dictionary) -> Rect2:
	return Npcs.building_footprint(place)  # WU-489: one set of numbers


## WU-484: a person's final position: off the gate and off every building (Npcs.settle_stand).
static func settle_stand(pos: Vector2, region: Dictionary, named: bool) -> Vector2:
	var g := gate(region)
	var out := nudge_off_gate(pos, g)
	out = Npcs.settle_stand(out, region, named)
	return nudge_off_gate(out, g)


static func _clear(r: Rect2, hall: Dictionary, region: Dictionary) -> bool:
	for p in region["map"].get("paths", []):
		if r.intersects(Rect2(p[0], p[1], p[2], p[3])):
			return false
	for place: Dictionary in region.get("places", []):
		if place == hall:
			continue
		if r.intersects(place_footprint(place)):
			return false
	return true


## {"path": Rect2, "x": float, "name": String} for the gate, or {} when the region has no sect hall with a sect.
## The gate stands on the first path, GATE_X in from the map edge nearest the region's travel place.
static func gate(region: Dictionary) -> Dictionary:
	var has_hall := false
	var post := Color("6f7f90")
	for place: Dictionary in region.get("places", []):
		if is_sect_hall(place):
			has_hall = true
			post = Color(String(place.get("color", "6f7f90"))).darkened(0.25)
	var paths: Array = region.get("map", {}).get("paths", [])
	if not has_hall or paths.is_empty():
		return {}
	var p: Array = paths[0]
	var path := Rect2(p[0], p[1], p[2], p[3])
	var map_w := float(region["map"]["size"][0])
	var from_left := true
	for place: Dictionary in region["places"]:
		if String(place.get("type", "")) == "travel":
			from_left = float(place["pos"][0]) < map_w / 2.0
			break
	var g := {"path": path, "x": GATE_X if from_left else map_w - GATE_X, "name": String(region.get("name", "")), "color": post, "map_w": map_w}
	# WU-526: step along the road, away from the map edge, until the gate covers no landmark or place.
	var keeps: Array[Rect2] = Scenery.landmark_rects(region)
	for place: Dictionary in region.get("places", []):
		keeps.append(place_footprint(place))
	for spot: Array in region.get("npc_spots", []):  # people stand clear of the gate's keep-out too
		keeps.append(Rect2(Vector2(float(spot[0]), float(spot[1])) - Vector2.ONE * GATE_KEEP, Vector2.ONE * GATE_KEEP * 2.0))
	var dir := 1.0 if from_left else -1.0
	var default_x: float = g["x"]
	for i in GATE_STEPS:
		if gate_is_clear(g, keeps):
			return g
		g["x"] = default_x + dir * GATE_STEP * float(i + 1)
	g["x"] = default_x  # nothing clear: keep the default spot
	return g


## WU-526: true when the gate's roof, posts and name board touch none of `keeps`.
static func gate_is_clear(g: Dictionary, keeps: Array[Rect2]) -> bool:
	var r := gate_rect(g)
	for k: Rect2 in keeps:
		if r.intersects(k):
			return false
	return true


## Flagstones, three steps to the door and two stone lanterns. `hall` is the hall's rect, `court` from court_rect().
static func draw_court(ci: CanvasItem, hall: Rect2, court: Rect2, snowy: bool, style: String = "stone", earth_tile: Texture2D = null) -> void:
	if style == "planks":
		_draw_planks_court(ci, hall, court, snowy)
		return
	if style == "terrace":
		_draw_terrace_court(ci, hall, court, snowy)
		return
	if style == "earth" and earth_tile != null:  # GFX-349d: the region's pack path earth, no slab
		_draw_earth_court(ci, hall, court, snowy, earth_tile)
		return
	if style == "earth":  # GFX-361: no pack path tile in this region (the market is paved): flat packed earth, still no slab
		_draw_flat_earth_court(ci, hall, court, snowy)
		return
	var base := Color("8d939b") if not snowy else Color("c3cad2")
	var mortar := base.darkened(0.3)
	ci.draw_rect(court, base)
	var row := 0
	var y := court.position.y
	while y < court.end.y:
		var shift := STONE / 2.0 if row % 2 == 1 else 0.0
		ci.draw_line(Vector2(court.position.x, y), Vector2(court.end.x, y), mortar, 1.0)
		var x := court.position.x + shift
		while x < court.end.x:
			if x > court.position.x:
				ci.draw_line(Vector2(x, y), Vector2(x, minf(y + STONE, court.end.y)), mortar, 1.0)
			x += STONE * 2.0
		y += STONE
		row += 1
	# Paler cross of flagstones from the steps to the hall door, and along the court's width below them.
	var walk := base.lightened(0.14)
	var cx := hall.get_center().x
	ci.draw_rect(Rect2(cx - 14.0, hall.end.y, 28.0, court.end.y - hall.end.y), walk)
	ci.draw_rect(Rect2(court.position.x + 4.0, hall.end.y + 30.0, court.size.x - 8.0, 20.0), walk)
	ci.draw_rect(Rect2(cx - 14.0, hall.end.y, 1.0, court.end.y - hall.end.y), mortar)
	ci.draw_rect(Rect2(cx + 13.0, hall.end.y, 1.0, court.end.y - hall.end.y), mortar)
	ci.draw_rect(court, mortar.darkened(0.2), false, 2.0)
	ci.draw_rect(Rect2(court.position.x + 3.0, court.end.y + 2.0, court.size.x, 5.0), Color(0, 0, 0, 0.22))
	# Three steps below the hall, each a little wider and lighter than the one above.
	for i in 3:
		var w := 44.0 + 14.0 * i
		var step := Rect2(hall.get_center().x - w / 2.0, hall.end.y + 6.0 * i, w, 6.0)
		ci.draw_rect(step, base.lightened(0.18 - 0.05 * i))
		ci.draw_rect(Rect2(step.position.x, step.end.y - 1.0, w, 1.0), mortar)
	for side in [-1.0, 1.0]:
		var c := Vector2(court.get_center().x + side * (court.size.x / 2.0 - 16.0), court.end.y - 18.0)
		ci.draw_rect(Rect2(c.x - 5.0, c.y + 8.0, 10.0, 4.0), mortar)
		ci.draw_rect(Rect2(c.x - 3.0, c.y - 2.0, 6.0, 10.0), base.darkened(0.15))
		ci.draw_rect(Rect2(c.x - 6.0, c.y - 9.0, 12.0, 7.0), base.lightened(0.1))
		ci.draw_rect(Rect2(c.x - 3.0, c.y - 7.0, 6.0, 3.0), Color("f2c75c"))


## GFX-122: the boardwalk's wood keeps its brown in winter (a touch lighter); snow is drawn as lines, not a recolour.
static func plank_color(snowy: bool) -> Color:
	return Color("7d6244") if snowy else Color("6b5238")


## GFX-142: the boardwalk platform outline: ragged (amp 6) with one seeded corner missing, so it is never a rectangle.
static func reed_hall_outline(court: Rect2) -> PackedVector2Array:
	var seed_v := hash(str(court))
	var edge := Scenery.ragged_outline(court, seed_v, 8.0, 2.5)  # GFX-368: a clean, slightly worn rim (was amp 6, a ragged blob)
	var corners := [court.position, Vector2(court.end.x, court.position.y), court.end, Vector2(court.position.x, court.end.y)]
	var cor: Vector2 = corners[absi(seed_v) % 4]
	var cut := minf(court.size.x, court.size.y) * 0.14
	var mid := court.get_center()
	var out := PackedVector2Array()
	for q in edge:
		var d := q.distance_to(cor)
		if d < cut:
			var toward := (mid - q).normalized()
			q += toward * (cut - d) * 0.8
		out.append(q)
	return out


## GFX-387: the boardwalk platform is the hall's footprint plus a one-tile (16 px) walkway on three sides and a
## wider (32 px) apron in front, never larger than the court (the drill ground keeps the whole court).
static func plank_platform(hall: Rect2, court: Rect2) -> Rect2:
	var r := Rect2(hall.position - Vector2(16.0, 16.0), hall.size + Vector2(32.0, 48.0))
	return r.intersection(court) if court.encloses(hall) else court


## GFX-121: a raised boardwalk platform on short stilts with a rail along its front and reeds at its edge.
static func _draw_planks_court(ci: CanvasItem, hall: Rect2, full_court: Rect2, snowy: bool) -> void:
	var court := plank_platform(hall, full_court)
	var wood := plank_color(snowy)
	var seam := wood.darkened(0.4)
	var edge := reed_hall_outline(court)
	var shadow := PackedVector2Array()
	for q in edge:
		shadow.append(q + Vector2(2, 6))
	ci.draw_colored_polygon(shadow, Color(0.05, 0.08, 0.06, 0.35))
	ci.draw_colored_polygon(edge, wood)
	var inner := court.grow(-3.0)
	var y := court.position.y + 8.0
	var row := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(court) + "|planks")
	while y < court.end.y:
		ci.draw_line(Vector2(inner.position.x, y), Vector2(inner.end.x, y), seam, 1.0)
		if snowy and row % 2 == 0:  # GFX-122: thin snow along every 2nd plank edge
			ci.draw_line(Vector2(inner.position.x, y - 1.0), Vector2(inner.end.x, y - 1.0), Color(0.94, 0.97, 1.0, 0.85), 1.0)
		# GFX-152: long boards laid end to end (40-90 px) with joints that never line up between rows, not bricks
		var x := court.position.x + rng.randf_range(8.0, 40.0)
		while x < inner.end.x:
			ci.draw_line(Vector2(x, y + 1.0), Vector2(x, minf(y + 7.0, inner.end.y)), Color(seam, 0.6), 1.0)
			var bl := rng.randf_range(40.0, 90.0)
			if rng.randf() < 0.07:  # a dark, rotten board
				ci.draw_rect(Rect2(x + 1.0, y + 1.0, minf(bl - 2.0, inner.end.x - x), 6.0), wood.darkened(0.3))
			x += bl
		y += 8.0
		row += 1
	var rim := edge.duplicate()
	rim.append(edge[0])
	ci.draw_polyline(rim, seam.darkened(0.2), 2.0)
	if snowy:  # patchy snow on the outer rim only
		for i in range(0, edge.size() - 1, 2):
			ci.draw_line(edge[i], edge[i + 1], Color(0.94, 0.97, 1.0, 0.85), 1.0)
	# 4-6 stilts under the front edge.
	var stilts := clampi(int(court.size.x / 36.0), 4, 6)
	for i in stilts:
		var px := court.position.x + 10.0 + (court.size.x - 24.0) * float(i) / float(stilts - 1)
		ci.draw_rect(Rect2(px, court.end.y + 1.0, 4.0, 9.0), Color("2b2118"))
		ci.draw_rect(Rect2(px, court.end.y + 1.0, 1.0, 9.0), Color("5a4630"))
	# A low rail along the front with a gap in front of the door.
	var cx := hall.get_center().x
	var rail := Color("3a2a1c")
	for seg: Vector2 in [Vector2(court.position.x + 2.0, cx - 24.0), Vector2(cx + 24.0, court.end.x - 2.0)]:
		ci.draw_line(Vector2(seg.x, court.end.y - 4.0), Vector2(seg.y, court.end.y - 4.0), rail, 2.0)
		var rx := seg.x
		while rx <= seg.y:
			ci.draw_line(Vector2(rx, court.end.y - 4.0), Vector2(rx, court.end.y - 10.0), rail, 2.0)
			rx += 32.0
	# Steps up into the hall.
	for i in 3:
		var w := 40.0 + 12.0 * i
		var step := Rect2(cx - w / 2.0, hall.end.y - 14.0 + 5.0 * i, w, 5.0)
		ci.draw_rect(step, wood.lightened(0.2 - 0.05 * i))
		ci.draw_rect(Rect2(step.position.x, step.end.y - 1.0, w, 1.0), seam)
	# Two red lanterns flank the hall.
	for lx in [court.position.x + 14.0, court.end.x - 14.0]:
		var c := Vector2(lx, hall.get_center().y + 18.0)
		ci.draw_rect(Rect2(c.x - 1.0, c.y - 6.0, 2.0, 20.0), Color("2b2118"))
		ci.draw_rect(Rect2(c.x - 5.0, c.y - 14.0, 10.0, 12.0), Color("8e1f1f"))
		ci.draw_rect(Rect2(c.x - 3.0, c.y - 12.0, 6.0, 8.0), Color("e04b3a"))
		ci.draw_rect(Rect2(c.x - 6.0, c.y - 15.0, 12.0, 2.0), Color("2b2118"))
	# Reeds along the west and north edges (iced in winter).
	var reed := Color("6b7a3a") if not snowy else Color("b9d2dc")
	for i in int(court.size.y / 9.0):
		var ry := court.position.y + 6.0 + i * 9.0
		ci.draw_line(Vector2(court.position.x - 2.0, ry + 8.0), Vector2(court.position.x - 4.0, ry - 4.0), reed, 1.0)
		ci.draw_line(Vector2(court.position.x - 5.0, ry + 8.0), Vector2(court.position.x - 6.0, ry), reed.darkened(0.2), 1.0)
	for i in int(court.size.x / 11.0):
		var rx := court.position.x + 6.0 + i * 11.0
		ci.draw_line(Vector2(rx, court.position.y - 1.0), Vector2(rx - 1.0, court.position.y - 9.0), reed, 1.0)


const FLAT_EARTH := Color("8a6d4b")


## GFX-361: packed earth drawn without a texture: a brown fill, seeded darker and lighter flecks, a dark rim and the steps.
static func _draw_flat_earth_court(ci: CanvasItem, hall: Rect2, full_court: Rect2, snowy: bool) -> void:
	var court := plank_platform(hall, full_court)  # GFX-387b: the hall's footprint plus a one-tile walkway, not the whole court
	ci.draw_rect(court, FLAT_EARTH)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(court.position.x * 31.0 + court.position.y * 17.0)
	for i in int(court.get_area() / 260.0):
		var p := court.position + Vector2(rng.randf() * court.size.x, rng.randf() * court.size.y)
		var tone := FLAT_EARTH.darkened(0.14) if i % 2 == 0 else FLAT_EARTH.lightened(0.1)
		ci.draw_rect(Rect2(p, Vector2(3.0 + float(i % 3), 2.0)), tone)
	if snowy:
		ci.draw_rect(court, Color(0.9, 0.93, 0.97, 0.4))
	ci.draw_rect(court, Color(0.25, 0.18, 0.1, 0.6), false, 2.0)
	for i in 3:
		var w := 44.0 + 14.0 * i
		var st := Rect2(hall.get_center().x - w / 2.0, hall.end.y + 6.0 * i, w, 6.0)
		ci.draw_rect(st, Color(0.55, 0.5, 0.42).lightened(0.12 - 0.04 * i))
		ci.draw_rect(Rect2(st.position.x, st.end.y - 1.0, w, 1.0), Color(0.3, 0.26, 0.2))
	# A short flagstone forecourt from the steps toward the avenue.
	var flag := Color(0.6, 0.58, 0.54) if not snowy else Color(0.82, 0.85, 0.88)
	var fx := hall.get_center().x - 22.0
	var fy := court.end.y
	for r in 3:
		for c in 2:
			var st := Rect2(fx + c * 23.0 + (r % 2) * 5.0, fy + r * 14.0, 21.0, 12.0)
			ci.draw_rect(st, flag)
			ci.draw_rect(st, flag.darkened(0.3), false, 1.0)


## GFX-121: pale stone flags on a raised terrace, a step along the front and snow on the edge in winter.
## GFX-349d: `tile` (pack earth) at the sprite scale over the court with a darker kerb and the three steps; no slab.
static func _draw_earth_court(ci: CanvasItem, hall: Rect2, court: Rect2, snowy: bool, tile: Texture2D) -> void:
	var step := tile.get_size() * float(Sprites.scale())
	var y := court.position.y
	while y < court.end.y:
		var x := court.position.x
		var h := minf(step.y, court.end.y - y)
		while x < court.end.x:
			var w := minf(step.x, court.end.x - x)
			ci.draw_texture_rect_region(tile, Rect2(x, y, w, h), Rect2(Vector2.ZERO, Vector2(w, h) / float(Sprites.scale())))
			x += step.x
		y += step.y
	if snowy:
		ci.draw_rect(court, Color(0.9, 0.93, 0.97, 0.4))
	ci.draw_rect(court, Color(0.25, 0.18, 0.1, 0.6), false, 2.0)
	for i in 3:
		var w := 44.0 + 14.0 * i
		var st := Rect2(hall.get_center().x - w / 2.0, hall.end.y + 6.0 * i, w, 6.0)
		ci.draw_rect(st, Color(0.55, 0.5, 0.42).lightened(0.12 - 0.04 * i))
		ci.draw_rect(Rect2(st.position.x, st.end.y - 1.0, w, 1.0), Color(0.3, 0.26, 0.2))


static func _draw_terrace_court(ci: CanvasItem, hall: Rect2, court: Rect2, snowy: bool) -> void:
	var base := Color("a9a69b") if not snowy else Color("a2a7ac")
	var mortar := base.darkened(0.22)
	var mortar_line := Color(mortar.r, mortar.g, mortar.b, 0.5)  # GFX-154: faint joints
	ci.draw_rect(Rect2(court.position.x + 3.0, court.end.y + 2.0, court.size.x, 7.0), Color(0, 0, 0, 0.25))
	ci.draw_rect(court, base)
	var cx := hall.get_center().x
	var lay := terrace_layout(court, hall, hash(str(court) + "|flags"))
	for f: Dictionary in lay["flags"]:
		var fr: Rect2 = f["rect"]
		ci.draw_rect(fr, Scenery.terrace_flag_shade(base, int(f["seed"])))
		ci.draw_rect(fr, mortar_line, false, 1.0)
	var strip: Rect2 = lay["strip"]  # GFX-151: the worn processional strip from the stair to the hall door
	ci.draw_rect(strip, base.darkened(0.14))
	ci.draw_rect(Rect2(strip.position.x, strip.position.y, 1.0, strip.size.y), mortar.darkened(0.1))
	ci.draw_rect(Rect2(strip.end.x - 1.0, strip.position.y, 1.0, strip.size.y), mortar.darkened(0.1))
	for m: Vector2 in lay["moss"]:
		ci.draw_rect(Rect2(m.x, m.y, 2.0, 1.0), Color("5f8a46"))
		ci.draw_rect(Rect2(m.x + 1.0, m.y - 1.0, 1.0, 1.0), Color("7aa35a"))
	for crack: PackedVector2Array in lay["cracks"]:
		ci.draw_polyline(crack, mortar.darkened(0.25), 1.0)
	ci.draw_rect(court, mortar.darkened(0.3), false, 3.0)  # GFX-147: a darker kerb
	# The front step: a lighter lip over a shaded riser.
	ci.draw_rect(Rect2(court.position.x, court.end.y - 6.0, court.size.x, 6.0), base.darkened(0.12))
	ci.draw_rect(Rect2(court.position.x, court.end.y - 6.0, court.size.x, 2.0), base.lightened(0.2))
	for i in 3:
		var w := 44.0 + 14.0 * i
		var step := Rect2(cx - w / 2.0, hall.end.y + 6.0 * i, w, 6.0)
		ci.draw_rect(step, base.lightened(0.15 - 0.04 * i))
		ci.draw_rect(Rect2(step.position.x, step.end.y - 1.0, w, 1.0), mortar)
	for side in [-1.0, 1.0]:
		var c := Vector2(court.get_center().x + side * (court.size.x / 2.0 - 16.0), court.end.y - 22.0)
		ci.draw_rect(Rect2(c.x - 5.0, c.y + 8.0, 10.0, 4.0), mortar)
		ci.draw_rect(Rect2(c.x - 3.0, c.y - 2.0, 6.0, 10.0), base.darkened(0.15))
		ci.draw_rect(Rect2(c.x - 6.0, c.y - 9.0, 12.0, 7.0), base.lightened(0.1))
		ci.draw_rect(Rect2(c.x - 3.0, c.y - 7.0, 6.0, 3.0), Color("f2c75c"))
	for c: Vector2 in terrace_court_props(court):  # GFX-147: stone lanterns at the corners
		draw_stone_lantern(ci, c, snowy)
	if snowy:  # a ragged snow edge, thicker on the north side and in drifts, not a straight bar
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(str(court) + "|snow")
		for side in [0, 2]:
			var sy := court.position.y - 3.0 if side == 0 else court.end.y - 2.0
			var sx := court.position.x - 2.0
			while sx < court.end.x:
				var w := rng.randf_range(6.0, 14.0)
				ci.draw_rect(Rect2(sx, sy + rng.randf_range(-1.0, 1.0), minf(w, court.end.x + 2.0 - sx), rng.randf_range(2.0, 4.0)), Color("f4f8fb"))
				sx += w + rng.randf_range(0.0, 5.0)
		for side in [0, 1]:
			var ex := court.position.x - 1.0 if side == 0 else court.end.x - 2.0
			var ey := court.position.y
			while ey < court.end.y:
				var h := rng.randf_range(4.0, 9.0)
				ci.draw_rect(Rect2(ex, ey, rng.randf_range(2.0, 3.0), minf(h, court.end.y - ey)), Color("f4f8fb"))
				ey += h + rng.randf_range(2.0, 8.0)
		for i in int(court.size.x / 28.0):
			ci.draw_rect(Rect2(court.position.x + 8.0 + i * 28.0, court.end.y + 3.0, 6.0, 4.0), Color("d6e6ef"))


## GFX-147/567: a small stone lantern, its centre at `c` (plinth 6-9 px below, lit lamp above); snow cap in Winter.
static func draw_stone_lantern(ci: CanvasItem, c: Vector2, snowy: bool) -> void:
	var base := Color("a9a69b") if not snowy else Color("a2a7ac")
	var mortar := base.darkened(0.22)
	ci.draw_rect(Rect2(c.x - 4.0, c.y + 6.0, 8.0, 3.0), mortar)
	ci.draw_rect(Rect2(c.x - 2.0, c.y - 1.0, 4.0, 7.0), base.darkened(0.2))
	ci.draw_rect(Rect2(c.x - 5.0, c.y - 7.0, 10.0, 6.0), base.lightened(0.08))
	ci.draw_rect(Rect2(c.x - 2.0, c.y - 5.0, 4.0, 3.0), Color("f2c75c"))
	if snowy:
		ci.draw_rect(Rect2(c.x - 5.0, c.y - 9.0, 10.0, 3.0), Color("f4f8fb"))


## GFX-151: the terrace court's worn paving. {flags: [{rect, seed}] rows of 3-4 flag widths (24..40 px) offset row to row
## so joints never line up, strip: Rect2 (the processional strip from the hall door to the court's front),
## moss: Vector2 x 6-10 at joint corners, cracks: 2-3 short polylines}. Deterministic from `seed`; flags lie inside `court`.
static func terrace_layout(court: Rect2, hall: Rect2, seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var flags: Array[Dictionary] = []
	var joints: Array[Vector2] = []
	var y := court.position.y
	var prev_joints: Array[float] = []
	while y < court.end.y:
		var h := minf(STONE, court.end.y - y)
		var cur: Array[float] = []
		var x := court.position.x
		while x < court.end.x:
			var w := float(rng.randi_range(24, 40))
			for _try in 4:  # keep this row's joints off the previous row's
				var clash := false
				for pj in prev_joints:
					if absf(pj - (x + w)) < 4.0:
						clash = true
				if not clash:
					break
				w += 5.0
			w = minf(w, court.end.x - x)
			flags.append({"rect": Rect2(x, y, w, h), "seed": rng.randi()})
			if x + w < court.end.x - 1.0:
				cur.append(x + w)
				joints.append(Vector2(x + w, y))
			x += w
		prev_joints = cur
		y += STONE
	var cx := hall.get_center().x
	var strip := Rect2(cx - 10.0, hall.end.y, 20.0, court.end.y - hall.end.y)
	var moss: Array[Vector2] = []
	var pool := joints.duplicate()
	for _i in rng.randi_range(6, 10):
		if pool.is_empty():
			break
		moss.append(pool.pop_at(rng.randi() % pool.size()))
	var cracks: Array[PackedVector2Array] = []
	for _i in rng.randi_range(2, 3):
		var fl: Rect2 = flags[rng.randi() % flags.size()]["rect"]
		var a := fl.position + Vector2(fl.size.x * 0.2, 2.0)
		cracks.append(PackedVector2Array([a, a + Vector2(5, 4), a + Vector2(3, 8), a + Vector2(10, 11)]))
	return {"flags": flags, "strip": strip, "moss": moss, "cracks": cracks}


## GFX-151: the stair treads of a `steps` landmark rect: 5-8 treads (by height) that widen a little toward the bottom.
## [{rect, tread: Rect2 (the lit front edge), shadow: Rect2 (under it)}].
static func stair_treads(r: Rect2) -> Array[Dictionary]:
	var n := clampi(int(r.size.y / 18.0), 5, 8)
	var h := r.size.y / float(n)
	var out: Array[Dictionary] = []
	for i in n:
		var grow := 6.0 * float(i) / float(n)
		var tr := Rect2(r.position.x - grow, r.position.y + h * i, r.size.x + grow * 2.0, h)
		out.append({"rect": tr, "tread": Rect2(tr.position.x, tr.position.y, tr.size.x, 2.0), "shadow": Rect2(tr.position.x, tr.end.y - 3.0, tr.size.x, 3.0)})
	return out


## GFX-147: where the terrace court's stone lanterns stand: its four corners, 12 px in from each.
static func terrace_court_props(court: Rect2) -> Array[Vector2]:
	var o := 12.0
	return [Vector2(court.position.x + o, court.position.y + o + 8.0), Vector2(court.end.x - o, court.position.y + o + 8.0),
		Vector2(court.position.x + o, court.end.y - o - 2.0), Vector2(court.end.x - o, court.end.y - o - 2.0)]


const STELE_W := 136.0  ## the hanging name board (its minimum width)
const STELE_MAX_W := 160.0  ## GFX-103: the board grows to fit the name up to this width
const STELE_PAD := 12.0
const STELE_SIZES: Array[int] = [13, 12, 11]  ## font sizes tried, largest first, before the name goes on two lines
const POST_H := 64.0  ## post height above its foot line (GFX-076)
const POST_BASE := 8.0  ## plinth below the foot line
const ROOF_W := 40.0
const BEAM_W := 52.0  ## GFX-310: the crossbeams are wider than the roof, so the gate reads as two posts and a lintel
const GATE_KEEP := 24.0  ## decor and idle villagers stay this far off the gate
const DECOR_KEEP := 40.0  ## GFX-082: trees and rocks stay this far off the gate and every travel place


## GFX-082: `decor` (Scenery.place output) without anything within DECOR_KEEP px of the gate's rect or of a travel
## place's rect, or whose tree footprint touches the gate. One rule for every region.
static func filter_decor(region: Dictionary, decor: Array[Dictionary]) -> Array[Dictionary]:
	var keeps: Array[Rect2] = []
	var g := gate(region)
	if not g.is_empty():
		keeps.append(gate_rect(g).grow(DECOR_KEEP))
	for place: Dictionary in region.get("places", []):
		if String(place.get("type", "")) != "travel":
			continue
		var pos: Array = place.get("pos", [0, 0])
		var sz: Array = place.get("size", [64, 64])
		var size := Vector2(float(sz[0]), float(sz[1]))
		keeps.append(Rect2(Vector2(float(pos[0]), float(pos[1])) - size / 2.0, size).grow(DECOR_KEEP))
	var out: Array[Dictionary] = []
	for d in decor:
		var foot := Rect2(d["pos"] - Vector2(16, 44), Vector2(32, 60))
		var hit := false
		for k in keeps:
			if k.has_point(d["pos"]) or k.intersects(foot):
				hit = true
				break
		if not hit:
			out.append(d)
	return out


## GFX-103: how the name fits the board: {w, size, lines}. Widen up to STELE_MAX_W, then the next smaller size,
## then two lines (split at the space nearest the middle) at the smallest size.
static func board_layout(name: String, font: Font) -> Dictionary:
	for fs: int in STELE_SIZES:
		var need := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + STELE_PAD
		if need <= STELE_MAX_W:
			return {"w": maxf(STELE_W, need), "size": fs, "lines": [name]}
	var fs: int = STELE_SIZES[-1]
	var mid := name.length() / 2
	var cut := -1
	for i in name.length():
		if name[i] == " " and (cut < 0 or absi(i - mid) < absi(cut - mid)):
			cut = i
	var lines: Array = [name] if cut < 0 else [name.substr(0, cut), name.substr(cut + 1)]
	return {"w": STELE_MAX_W, "size": fs, "lines": lines}


## GFX-076: the gate in 3/4 view. Posts stand on the north and south road verges (feet 4 px off the path); the roof
## is lifted by the post height and spans from the north post's top to the south post's top; the name board hangs
## under the roof's south end.
static func gate_parts(g: Dictionary) -> Dictionary:
	var path: Rect2 = g["path"]
	var gx: float = g["x"]
	var north_foot := path.position.y - 4.0
	var south_foot := path.end.y + 4.0
	var top := north_foot - POST_H
	var roof_end := south_foot - POST_H
	var board_w := float(board_layout(String(g.get("name", "")), ThemeDB.fallback_font)["w"])
	return {
		"beams": [Rect2(gx - BEAM_W / 2.0, top - 2.0, BEAM_W, 7.0), Rect2(gx - BEAM_W / 2.0, roof_end - 2.0, BEAM_W, 7.0)],  # GFX-310: a crossbeam over each post
		"roof": Rect2(gx - ROOF_W / 2.0, top, ROOF_W, roof_end - top),
		"posts": [Rect2(gx - 13.0, top, 26.0, POST_H + POST_BASE), Rect2(gx - 13.0, roof_end, 26.0, POST_H + POST_BASE)],
		"stele": Rect2(gx - board_w / 2.0, roof_end + POST_H + POST_BASE + 4.0, board_w, 22.0),  # WU-696: below the south post, not over it
	}


## The screen rect the drawn gate covers (roof, posts and name board).
static func gate_rect(g: Dictionary) -> Rect2:
	var parts := gate_parts(g)
	var r: Rect2 = parts["roof"]
	r = r.merge(parts["stele"])
	for p: Rect2 in parts["posts"]:
		r = r.merge(p)
	for b: Rect2 in parts["beams"]:
		r = r.merge(b)
	return r


## PERF-033: the zone nudge_off_gate pushes people out of (an empty rect when `g` is empty).
static func gate_keep(g: Dictionary) -> Rect2:
	return Rect2() if g.is_empty() else gate_rect(g).grow(GATE_KEEP)


## GFX-076: `pos` pushed out of the gate's keep-out zone (gate_rect grown by GATE_KEEP), along the shortest way out.
static func nudge_off_gate(pos: Vector2, g: Dictionary) -> Vector2:
	if g.is_empty():
		return pos
	var keep := gate_keep(g)
	if not keep.has_point(pos):
		return pos
	var options: Array[Vector2] = [
		Vector2(keep.position.x - 1.0, pos.y), Vector2(keep.end.x + 1.0, pos.y),
		Vector2(pos.x, keep.position.y - 1.0), Vector2(pos.x, keep.end.y + 1.0),
	]
	var best := options[0]
	for o in options:
		if o.distance_to(pos) < best.distance_to(pos):
			best = o
	return best


## GFX-076: two posts either side of the road, a lifted roof joining their tops (lighter top face, darker south
## edge, upturned eave ends), a soft shadow on the road under it and the region's name on a board.
static func draw_gate(ci: CanvasItem, g: Dictionary, font: Font) -> void:
	var parts := gate_parts(g)
	var wood := Color("5a4030")
	var dark := Color("2b2118")
	# GFX-349c: no bare T-pole: the pack's wooden signpost (GFX-328's exit sign) at 2x stands beside the name plate.
	var sign_tex := Sprites.texture("place_travel")
	var board0: Rect2 = parts["stele"]
	if sign_tex != null:
		var k := float(Sprites.scale())
		var sz := Vector2(sign_tex.get_size()) * k
		ci.draw_texture_rect(sign_tex, Rect2(Vector2(board0.position.x - sz.x - 4.0, board0.end.y - sz.y), sz), false)
	else:
		for post: Rect2 in parts["posts"]:
			_draw_post(ci, post, wood, dark)
	var board: Rect2 = parts["stele"]
	ci.draw_rect(board.grow(2.0), dark)
	ci.draw_rect(board, wood.darkened(0.2))
	ci.draw_line(Vector2(board.position.x + 10.0, board.position.y - 2.0), Vector2(board.position.x + 10.0, board.position.y - 8.0), dark, 2.0)
	ci.draw_line(Vector2(board.end.x - 10.0, board.position.y - 2.0), Vector2(board.end.x - 10.0, board.position.y - 8.0), dark, 2.0)
	var fit := board_layout(String(g["name"]), font)
	var lines: Array = fit["lines"]
	for i in lines.size():
		var dy := 16.0 if lines.size() == 1 else 10.0 + 10.0 * i
		ci.draw_string(font, board.position + Vector2(0.0, dy), String(lines[i]), HORIZONTAL_ALIGNMENT_CENTER, board.size.x, int(fit["size"]), Color("f2e3b8"))


static func _draw_post(ci: CanvasItem, r: Rect2, wood: Color, dark: Color) -> void:
	var foot_y := r.end.y - POST_BASE
	ci.draw_rect(Rect2(r.position.x, foot_y, r.size.x, POST_BASE), dark)
	ci.draw_rect(Rect2(r.position.x + 1.0, foot_y + 1.0, r.size.x - 2.0, POST_BASE - 2.0), Color("8d939b"))
	var cx := r.get_center().x
	ci.draw_rect(Rect2(cx - 7.0, r.position.y + 4.0, 14.0, foot_y - r.position.y - 4.0), dark)
	ci.draw_rect(Rect2(cx - 6.0, r.position.y + 4.0, 12.0, foot_y - r.position.y - 5.0), wood)
	ci.draw_rect(Rect2(cx - 6.0, r.position.y + 4.0, 3.0, foot_y - r.position.y - 5.0), wood.lightened(0.2))
	ci.draw_rect(Rect2(cx - 10.0, r.position.y, 20.0, 6.0), dark)
	ci.draw_rect(Rect2(cx - 9.0, r.position.y + 1.0, 18.0, 4.0), wood.lightened(0.1))


## GFX-113: a carved rail along the court's open sides (west, east and south), as posts every 24 px and a rail between them;
## the south side leaves a 40 px gap at the court's centre for the walk. Returns {posts: Array[Rect2], rails: Array[Rect2]}.
static func rail_parts(court: Rect2) -> Dictionary:
	var posts: Array[Rect2] = []
	var rails: Array[Rect2] = []
	var inner := court.grow(-3.0)
	var gap_l := court.get_center().x - 20.0
	var gap_r := court.get_center().x + 20.0
	var y := inner.position.y + 24.0
	while y <= inner.end.y:
		posts.append(Rect2(inner.position.x - 2.0, y - 8.0, 4.0, 10.0))
		posts.append(Rect2(inner.end.x - 2.0, y - 8.0, 4.0, 10.0))
		y += 24.0
	rails.append(Rect2(inner.position.x - 1.0, inner.position.y + 14.0, 2.0, inner.size.y - 14.0))
	rails.append(Rect2(inner.end.x - 1.0, inner.position.y + 14.0, 2.0, inner.size.y - 14.0))
	var x := inner.position.x
	while x <= inner.end.x:
		if x < gap_l - 4.0 or x > gap_r + 4.0:
			posts.append(Rect2(x - 2.0, inner.end.y - 8.0, 4.0, 10.0))
		x += 24.0
	rails.append(Rect2(inner.position.x, inner.end.y - 6.0, gap_l - inner.position.x, 2.0))
	rails.append(Rect2(gap_r, inner.end.y - 6.0, inner.end.x - gap_r, 2.0))
	return {"posts": posts, "rails": rails}


static func draw_rail(ci: CanvasItem, court: Rect2, snowy: bool) -> void:
	var parts := rail_parts(court)
	var wood := Color("6b5a48")
	var lit := Color("a58c6c")
	for r: Rect2 in parts["rails"]:
		ci.draw_rect(r, wood)
		ci.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1.0), lit)
	for p: Rect2 in parts["posts"]:
		ci.draw_rect(p, wood)
		ci.draw_rect(Rect2(p.position.x - 1.0, p.position.y - 2.0, p.size.x + 2.0, 3.0), lit)
		if snowy:
			ci.draw_rect(Rect2(p.position.x - 1.0, p.position.y - 3.0, p.size.x + 2.0, 2.0), Color("eef3f7"))
