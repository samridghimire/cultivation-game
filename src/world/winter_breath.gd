class_name WinterBreath
extends Node2D
## GFX-294: in Winter the player and the villagers puff a tiny breath cloud every 3-5 s (fades in 0.8 s),
## staggered per figure. Draw-only; off outside Winter and under reduced motion.

const LIFE := 0.8
const GAP_MIN := 3.0
const GAP_MAX := 5.0

## WU-688: where a puff starts, relative to a figure's origin: the head's last art row (the mouth/chin,
## row 7 of PixelFigure.HEAD) at sprite scale `s`; the body rect's top is 12 - SIZE.y * s.
static func mouth_offset(s: float) -> Vector2:
	return Vector2(3.0 * s, 12.0 - float(PixelFigure.SIZE.y) * s + float(PixelFigure.HEAD["down"].size() - 1) * s)


var _on := false
var _next: Dictionary = {}  ## instance id -> seconds until its next puff
var _puffs: Array[Dictionary] = []  ## {"pos": Vector2, "t": float}


## True when breath clouds are drawn.
static func active(season_is_winter: bool, reduce_motion: bool) -> bool:
	return season_is_winter and not reduce_motion


## Seconds until a figure's next puff: 3-5 s, different for every figure id and puff count.
static func gap_for(id: int, n: int) -> float:
	return lerpf(GAP_MIN, GAP_MAX, fposmod(float(hash([id, n])), 100.0) / 100.0)


## Puff alpha at age `t` seconds: 0 outside its life, brightest early and gone at LIFE.
static func alpha_at(t: float) -> float:
	if t < 0.0 or t >= LIFE:
		return 0.0
	return 0.6 * (1.0 - t / LIFE)


func setup(winter: bool, reduce_motion: bool) -> void:
	_on = active(winter, reduce_motion)
	_next.clear()
	_puffs.clear()
	z_index = 45
	set_process(_on)
	queue_redraw()


func puff_count() -> int:
	return _puffs.size()


func _process(delta: float) -> void:
	if not is_inside_tree():
		return
	var s := float(Sprites.scale())
	for group in ["player", "npc"]:
		for n: Node in get_tree().get_nodes_in_group(group):
			var f := n as Node2D
			if f == null or not f.is_visible_in_tree():
				continue
			var id := f.get_instance_id()
			var left: float = float(_next.get(id, gap_for(id, 0) * 0.5)) - delta
			if left <= 0.0:
				_puffs.append({"pos": f.global_position + mouth_offset(s), "t": 0.0})
				left = gap_for(id, _puffs.size())
			_next[id] = left
	for p in _puffs:
		p["t"] = float(p["t"]) + delta
	_puffs = _puffs.filter(func(p: Dictionary) -> bool: return float(p["t"]) < LIFE)
	queue_redraw()


func _draw() -> void:
	for p in _puffs:
		var t: float = p["t"]
		var a := alpha_at(t)
		var at: Vector2 = to_local(p["pos"]) + Vector2(t * 4.0, -t * 3.0)
		var sz := 3.0 + floorf(t * 1.5)
		draw_rect(Rect2(at.floor(), Vector2(sz, sz - 1.0)), Color(0.95, 0.97, 1.0, a))
