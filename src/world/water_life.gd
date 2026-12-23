class_name WaterLife
extends Node2D
## GFX-047: calm, moving water. Stream highlight dashes scroll slowly downstream (right / down),
## pond highlight arcs shimmer between two alphas, and on rain days ring ripples spread at random
## spots on each pond (a local rng, never GameState.rng). Frozen ponds do nothing; with
## reduce_motion nothing moves (offset stays 0, no ripples) and `_process` is off.

const FLOW_SPEED := 12.0
const DASH_LEN := 8.0
const DASH_GAP := 22.0
const ROW_GAP := 9.0
const SHIMMER_PERIOD := 4.0
const SHIMMER_LOW := 0.0
const SHIMMER_HIGH := 0.3
const RIPPLE_LIFE := 1.8
const MAX_RIPPLES := 5
const MIN_RIPPLES := 3
const RING_LIFE := 0.5  ## GFX-194: small rain rings, 2 -> 6 px
const RING_AREA := 600.0  ## one new ring per second per this many px² of open water
const MAX_RINGS := 40

var flow_offset := 0.0
var _streams: Array[Rect2] = []
var _stream_shapes: Array[Dictionary] = []  ## GFX-135: {seed, spans} per stream (meander of its banks)
var _ponds: Array[Rect2] = []
var _jetties: Array[Rect2] = []  ## WU-431: planks lie over the water; highlights and ripples skip them
var _paths: Array[Rect2] = []
var _rain := false
var _reduce := false
var _clock := 0.0
var _decor: Array[Dictionary] = []  ## GFX-115: glints, lily pads, reeds, pebbles
var _ripples: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _rain_water: Array[Rect2] = []  ## GFX-194: open water that takes rain rings (ponds, streams, bog pools)
var _rings: Array[Dictionary] = []
var _ring_acc := 0.0


## Ripple count wanted on rain days for `pond_count` ponds (3-5 per pond).
static func ripple_cap(pond_count: int) -> int:
	return pond_count * MAX_RIPPLES


## Shimmer alpha at `t` seconds: a smooth sweep between SHIMMER_LOW and SHIMMER_HIGH.
static func shimmer_alpha(t: float) -> float:
	return lerpf(SHIMMER_LOW, SHIMMER_HIGH, 0.5 - 0.5 * cos(TAU * t / SHIMMER_PERIOD))


## Rebuilds from a region: `rain` for rain/storm days, `frozen` for snowy seasons.
func setup(region: Dictionary, rain: bool, frozen: bool, reduce_motion: bool, season: String = "", extra_water: Array[Rect2] = []) -> void:
	_decor = Scenery.water_decor(region, "Winter" if frozen else season)
	_streams.clear()
	_stream_shapes.clear()
	_ponds.clear()
	_jetties.clear()
	_paths.clear()
	_ripples.clear()
	_rings.clear()
	_rain_water.clear()
	_ring_acc = 0.0
	flow_offset = 0.0
	_clock = 0.0
	_rain = rain and not frozen and not reduce_motion
	_reduce = reduce_motion
	z_index = 0  # WU-429: with the ground layer; the world moves this node below the figures
	var map: Dictionary = region.get("map", {})
	for pr: Array in map.get("paths", []):
		_paths.append(Rect2(float(pr[0]), float(pr[1]), float(pr[2]), float(pr[3])))
	for lm: Dictionary in map.get("landmarks", []):
		var size := Vector2(float(lm["size"][0]), float(lm["size"][1]))
		var rect := Rect2(Vector2(float(lm["pos"][0]), float(lm["pos"][1])) - size / 2.0, size)
		match String(lm.get("kind", "")):
			"stream":
				if not frozen:
					_streams.append(rect)
					_stream_shapes.append({"seed": hash(str(lm["pos"])), "spans": Scenery.stream_spans(region, lm), "hidden": Scenery.stream_hidden(region, lm)})
			"pond":
				if not frozen:
					_ponds.append(rect)
			"jetty":
				_jetties.append(Scenery.jetty_layout(region, lm)["rect"] as Rect2)
	if _rain:
		_rain_water.append_array(_ponds)
		_rain_water.append_array(_streams)
		_rain_water.append_array(extra_water)
	_rng.seed = hash(str(region.get("id", "")))
	set_process(not reduce_motion and (not _streams.is_empty() or not _ponds.is_empty() or not _rain_water.is_empty()))
	queue_redraw()


## True if `p` lies on a jetty's planks (WU-431).
func on_jetty(p: Vector2) -> bool:
	for j in _jetties:
		if j.has_point(p):
			return true
	return false


func ring_count() -> int:
	return _rings.size()


## New rain rings per second for `area` px² of open water.
static func ring_rate(area: float) -> float:
	return area / RING_AREA


func ripple_count() -> int:
	return _ripples.size()


## Advances the animation by `delta` seconds (called by _process; tests call it directly).
func advance(delta: float) -> void:
	if _reduce:
		return
	_clock += delta
	flow_offset = fposmod(flow_offset + FLOW_SPEED * delta, DASH_LEN + DASH_GAP)
	if _rain and not _ponds.is_empty():
		for r in _ripples:
			r["t"] = float(r["t"]) + delta
		_ripples = _ripples.filter(func(r: Dictionary) -> bool: return float(r["t"]) < RIPPLE_LIFE)
		var want := MIN_RIPPLES * _ponds.size()
		while _ripples.size() < mini(want + 1, ripple_cap(_ponds.size())) and _rng.randf() < delta * 2.0 + 0.001:
			var pond := _ponds[_rng.randi() % _ponds.size()]
			var spot := VillageLife.point_in(pond, _rng.randi(), _rng.randi())
			if not on_jetty(spot):
				_ripples.append({"pos": spot, "t": 0.0})
	if not _rain_water.is_empty():
		for g in _rings:
			g["t"] = float(g["t"]) + delta
		_rings = _rings.filter(func(g: Dictionary) -> bool: return float(g["t"]) < RING_LIFE)
		var area := 0.0
		for w in _rain_water:
			area += w.size.x * w.size.y
		_ring_acc += ring_rate(area) * delta
		while _ring_acc >= 1.0:
			_ring_acc -= 1.0
			if _rings.size() < MAX_RINGS:
				var pick := _rng.randf() * area
				var water := _rain_water[0]
				for w in _rain_water:
					pick -= w.size.x * w.size.y
					water = w
					if pick <= 0.0:
						break
				var spot := VillageLife.point_in(water, _rng.randi(), _rng.randi())
				if not on_jetty(spot):
					_rings.append({"pos": spot, "t": 0.0})
	queue_redraw()


func _process(delta: float) -> void:
	advance(delta)


func _draw() -> void:
	var dash := Color(0.78, 0.92, 1.0, 0.45)
	for si in _streams.size():
		var s := _streams[si]
		_draw_stream_banks(s, _stream_shapes[si])
		_draw_flow(s, dash, _stream_shapes[si])
	var a := shimmer_alpha(_clock)
	for p in _ponds:
		var c := p.get_center()
		var pts := PackedVector2Array()
		for i in 15:
			var ang := PI * (1.15 + 0.7 * float(i) / 14.0)
			var pt := c + Vector2(cos(ang) * (p.size.x / 2.0 - 8.0), sin(ang) * (p.size.y / 2.0 - 8.0))
			if on_jetty(pt):  # WU-431: draw the arc in pieces around the planks
				if pts.size() >= 2:
					draw_polyline(pts, Color(1, 1, 1, a), 2.0)
				pts = PackedVector2Array()
			else:
				pts.append(pt)
		if pts.size() >= 2:
			draw_polyline(pts, Color(1, 1, 1, a), 2.0)
	_draw_decor()
	for g in _rings:
		var k := float(g["t"]) / RING_LIFE
		var gr := 2.0 + k * 4.0
		var gp: Vector2 = g["pos"]
		var gpts := PackedVector2Array()
		for i in 9:
			var ga := TAU * float(i) / 8.0
			gpts.append(gp + Vector2(cos(ga) * gr, sin(ga) * gr * 0.55))
		draw_polyline(gpts, Color(1, 1, 1, 0.6 * (1.0 - k)), 1.0)
	for r in _ripples:
		var t := float(r["t"]) / RIPPLE_LIFE
		var rad := 2.0 + t * 12.0
		var pos: Vector2 = r["pos"]
		var pts := PackedVector2Array()
		for i in 17:
			var ang := TAU * float(i) / 16.0
			pts.append(pos + Vector2(cos(ang) * rad, sin(ang) * rad * 0.55))
		draw_polyline(pts, Color(1, 1, 1, 0.55 * (1.0 - t)), 1.0)


## GFX-178: the two banks follow the meander and the breathing width of the stream texture, straight at bridges.
func _draw_stream_banks(s: Rect2, shape: Dictionary) -> void:
	var bank := Color("6a5236")
	var horizontal := s.size.x >= s.size.y
	var length := s.size.x if horizontal else s.size.y
	var mid := s.get_center().y if horizontal else s.get_center().x
	var spans: Array[Vector2] = []
	for sp in shape["spans"]:
		spans.append(sp)
	var hidden: Array[Vector2] = []
	for h in shape.get("hidden", []):
		hidden.append(h)
	var lo := PackedVector2Array()
	var hi := PackedVector2Array()
	var a := 0.0
	while a <= length + 0.01:
		var world_a := (s.position.x if horizontal else s.position.y) + a
		if Scenery.stream_is_hidden(world_a, hidden):  # WU-787: hidden under a terrace or the cloud band
			_flush_banks(lo, hi, bank)
			lo = PackedVector2Array()
			hi = PackedVector2Array()
			a += 4.0
			continue
		var c := mid + Scenery.stream_offset(world_a, int(shape["seed"]), spans)
		var half := Scenery.stream_width(world_a, int(shape["seed"]), spans) / 2.0
		lo.append(Vector2(world_a, c - half + 1.0) if horizontal else Vector2(c - half + 1.0, world_a))
		hi.append(Vector2(world_a, c + half - 1.0) if horizontal else Vector2(c + half - 1.0, world_a))
		a += 4.0
	_flush_banks(lo, hi, bank)


func _flush_banks(lo: PackedVector2Array, hi: PackedVector2Array, bank: Color) -> void:
	if lo.size() >= 2:
		draw_polyline(lo, bank, 2.0)
		draw_polyline(hi, bank, 2.0)


func _draw_flow(s: Rect2, col: Color, shape: Dictionary) -> void:
	var horizontal := s.size.x >= s.size.y
	var length := s.size.x if horizontal else s.size.y
	var mid := s.get_center().y if horizontal else s.get_center().x
	var spans: Array[Vector2] = []
	for sp in shape["spans"]:
		spans.append(sp)
	var hidden: Array[Vector2] = []
	for h in shape.get("hidden", []):
		hidden.append(h)
	var base := s.position.x if horizontal else s.position.y
	var n := 0
	for lane in 4:
		var frac := (float(lane) + 0.5) / 4.0 - 0.5  # -0.375..0.375 of the bed width
		var start := fposmod(flow_offset + float(n * 7), DASH_LEN + DASH_GAP) - (DASH_LEN + DASH_GAP)
		var pos := start
		while pos < length:
			var a := maxf(pos, 0.0)
			var b := minf(pos + DASH_LEN, length)
			if b > a:
				var wa := base + (a + b) / 2.0
				if Scenery.stream_is_hidden(wa, hidden):
					pos += DASH_LEN + DASH_GAP
					continue
				var c := mid + Scenery.stream_offset(wa, int(shape["seed"]), spans) + frac * (Scenery.stream_width(wa, int(shape["seed"]), spans) - 6.0)
				var seg := Rect2(base + a, c, b - a, 1.0) if horizontal else Rect2(c, base + a, 1.0, b - a)
				if not _on_path(seg):
					draw_rect(seg, col)
			pos += DASH_LEN + DASH_GAP
		n += 1


func _on_path(seg: Rect2) -> bool:
	for p in _paths:
		if p.grow(4.0).intersects(seg):
			return true
	return false


## GFX-115: pond glints drift slowly east and wrap inside the pond (static under reduce_motion); pads, reeds, pebbles sit still.
func _draw_decor() -> void:
	for d in _decor:
		var p: Vector2 = d["pos"]
		var rect: Rect2 = d["rect"]
		match String(d["kind"]):
			"glint":
				var drift := 0.0 if _reduce else fposmod(_clock * 2.5 + p.x, 16.0) - 8.0
				var gp := Vector2(clampf(p.x + drift, rect.position.x + 8.0, rect.end.x - 8.0), p.y)
				draw_rect(Rect2(gp, Vector2(3, 1)), Color(1, 1, 1, 0.5))
			"pad":
				draw_rect(Rect2(p + Vector2(-3, -1), Vector2(6, 3)), Color("3f7a3a"))
				draw_rect(Rect2(p + Vector2(0, -1), Vector2(1, 1)), Color("e8a8c0"))
			"reed":
				for i in 3:
					draw_rect(Rect2(p + Vector2(i * 2 - 2, -5 - (i % 2) * 2), Vector2(1, 7 + (i % 2) * 2)), Color("5a6a34"))
				draw_rect(Rect2(p + Vector2(0, -8), Vector2(2, 3)), Color("6a4a2a"))
			"pebble":
				draw_rect(Rect2(p, Vector2(3, 2)), Color("8a8a84"))
				draw_rect(Rect2(p, Vector2(3, 1)), Color("b0b0a8"))
