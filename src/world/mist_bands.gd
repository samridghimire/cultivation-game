class_name MistBands
extends Node2D
## GFX-091: long, soft, low-alpha mist bands that drift sideways over a misty region's ground
## (map.mist >= MIN_MIST), under figures and labels. The layout is pure and seeded by region id so
## bands never jump on rebuild. With reduce_motion the bands stay put (no `_process`).

const MIN_MIST := 0.5
const MIN_BANDS := 3
const MAX_BANDS := 5
const MIN_SPEED := 8.0
const MAX_SPEED := 15.0
const ALPHA_MIN := 0.32  # GFX-575: 0.13-0.24 x 0.6 was invisible on dark ground
const ALPHA_MAX := 0.5
const AMBIENT_MIST := 0.45  # a region whose ambient is mist but names no map.mist (the marsh): lighter than the forest
const MAX_DRAWN_ALPHA := 0.4  # WU-521: a fog day reads as mist but never hides labels or the player

var _bands: Array[Dictionary] = []
var _map_size := Vector2(1600, 1000)
var _clock := 0.0
var _snowy := false


## Whether a region with this map.mist draws bands at all.
static func enabled(mist: float) -> bool:
	return mist >= MIN_MIST


## GFX-575: the mist a region's map dict asks for: map.mist, else AMBIENT_MIST when its ambient is mist, else 0 (none).
static func region_mist(map: Dictionary) -> float:
	if map.has("mist"):
		return clampf(float(map["mist"]), 0.0, 1.0)
	var amb: Dictionary = map.get("ambient", {})
	return AMBIENT_MIST if amb.values().has("mist") else 0.0


## GFX-118: fog days make the bands about 2x denser (alpha scales with the returned strength).
static func strength(mist: float, fog_day: bool) -> float:
	return mist * (2.0 if fog_day else 1.0)


## Band layout: [{y, h, w, x0, speed, alpha}], 3-5 bands. alpha is ALPHA_MIN-ALPHA_MAX x mist; speed 8-15 px/s.
static func layout(region_id: String, mist: float, map_size: Vector2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not enabled(mist):
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([region_id, "mist_bands"])
	var count := rng.randi_range(MIN_BANDS, MAX_BANDS)
	for i in count:
		var w := rng.randf_range(0.5, 0.8) * map_size.x
		out.append({
			"y": (float(i) + rng.randf_range(0.2, 0.8)) / count * map_size.y,
			"h": rng.randf_range(80.0, 140.0),
			"w": w,
			"x0": rng.randf_range(0.0, map_size.x + w),
			"speed": rng.randf_range(MIN_SPEED, MAX_SPEED),
			"alpha": rng.randf_range(ALPHA_MIN, ALPHA_MAX) * mist,
		})
	return out


## GFX-120: on snow the pale bands vanish, so they turn a cool blue-grey and a little stronger.
static func band_color(snowy: bool, alpha: float) -> Color:
	if snowy:
		return Color(0.52, 0.62, 0.74, minf(alpha * 1.5, MAX_DRAWN_ALPHA))
	return Color(0.85, 0.9, 0.9, minf(alpha, MAX_DRAWN_ALPHA))


## Left edge of a band after `t` seconds: it drifts right and wraps from the map's right edge
## (band fully off-screen) back to just left of the map.
static func band_x(band: Dictionary, t: float, map_width: float) -> float:
	var period := map_width + float(band["w"])
	return fposmod(float(band["x0"]) + float(band["speed"]) * t, period) - float(band["w"])


func setup(region_id: String, mist: float, map_size: Vector2, animate: bool, snowy: bool = false) -> void:
	_snowy = snowy
	_map_size = map_size
	_bands = layout(region_id, mist, map_size)
	_clock = 0.0
	set_process(animate and not _bands.is_empty())
	visible = not _bands.is_empty()
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _draw() -> void:
	var tex := Ambient.soft_texture()
	for b in _bands:
		var x := band_x(b, _clock, _map_size.x)
		draw_texture_rect(tex, Rect2(x, float(b["y"]), float(b["w"]), float(b["h"])), false, band_color(_snowy, float(b["alpha"])))
