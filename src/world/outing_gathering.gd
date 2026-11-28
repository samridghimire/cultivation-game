class_name OutingGathering
extends Node2D
## GFX-277: while a member's sect outing window is open and they stand in the sect's home region, a small travel
## party waits at the road gate: 3-4 disciples in the sect robe with packs, a pennant and a place label.
## Decoration only (no collision). staged() and layout() are pure; the node only draws.

const LABEL := "Autumn outing (join at the hall)"
const FIGURES := 4
const LABEL_W := 230.0
const PENNANT_H := 70.0

var _figures: Array[Dictionary] = []  # {pos, look}
var _pole := Vector2.ZERO
var _robe := PixelFigure.DEFAULT_ROBE
var _label_at := Vector2.ZERO
var _scale := 3.0


## True when `c` is a member whose sect outing window is open (not yet taken) and the sect's home is `region_id`.
static func staged(c: CharacterData, data: GameData, region_id: String, total_days: int) -> bool:
	if c == null or c.is_rogue() or not data.sects.has(c.sect["id"]):
		return false
	if (data.sects[c.sect["id"]] as SectDef).home_region != region_id:
		return false
	return Sects.outing_phase(c, data, total_days) == "open"


## {feet: Array[Vector2], pole: Vector2, label: Rect2}: the party stands inside the gate (away from the map edge) just
## south of the road; the pennant pole is at their middle; the label sits below them. `gate` is SectCourt.gate().
static func layout(gate: Dictionary) -> Dictionary:
	var path: Rect2 = gate["path"]
	var inward := 1.0 if float(gate["x"]) < float(gate["map_w"]) / 2.0 else -1.0
	var cx := float(gate["x"]) + inward * 110.0
	var y := path.end.y + 34.0
	var feet: Array[Vector2] = []
	for i in FIGURES:
		feet.append(Vector2(cx + (float(i) - (FIGURES - 1) / 2.0) * 28.0, y + (6.0 if i % 2 == 1 else 0.0)))
	var label := Rect2(cx - LABEL_W / 2.0, y + 18.0, LABEL_W, 20.0)
	return {"feet": feet, "pole": Vector2(cx, y - 8.0), "label": label}


func setup(on: bool, sect_def: SectDef, gate: Dictionary) -> void:
	_figures.clear()
	visible = on and sect_def != null and not gate.is_empty()
	if not visible:
		queue_redraw()
		return
	_scale = float(Sprites.scale())
	_robe = Color(sect_def.robe_color) if sect_def.robe_color != "" else PixelFigure.DEFAULT_ROBE
	var lay := layout(gate)
	_pole = lay["pole"]
	_label_at = (lay["label"] as Rect2).position
	for p: Vector2 in lay["feet"]:
		var look := PlaceLooks.figure_look({"robe": _robe.to_html(false), "style": "bun" if _figures.size() % 2 == 0 else "hood"}, Color.GRAY)
		_figures.append({"pos": p, "look": look})
	queue_redraw()


func figure_count() -> int:
	return _figures.size()


func label_text() -> String:
	return LABEL if visible else ""


## World rects the place labels must clear: the figures, the pennant and the label strip.
func blocker_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not visible or _figures.is_empty():
		return out
	var box := Rect2()
	for f: Dictionary in _figures:
		var ts := Vector2(PixelFigure.frame(f["look"], "down", 0).get_size()) * _scale
		var r := Rect2((f["pos"] as Vector2) + Vector2(-ts.x / 2.0, -ts.y), ts)
		box = r if box.size == Vector2.ZERO else box.merge(r)
	box = box.merge(Rect2(_pole + Vector2(-4, -PENNANT_H), Vector2(30, PENNANT_H)))
	out.append(box)
	out.append(Rect2(_label_at, Vector2(LABEL_W, 20.0)))
	return out


func _draw() -> void:
	if not visible:
		return
	var line := Color("2b2118")
	draw_line(_pole, _pole + Vector2(0, -PENNANT_H), Color("6b4e2e"), 3.0)
	var top := _pole + Vector2(0, -PENNANT_H)
	var flag := PackedVector2Array([top, top + Vector2(26, 7), top + Vector2(0, 16)])
	draw_colored_polygon(flag, _robe)
	draw_polyline(PackedVector2Array([top, top + Vector2(26, 7), top + Vector2(0, 16), top]), line, 1.0)
	for f: Dictionary in _figures:
		var p: Vector2 = f["pos"]
		var tex := PixelFigure.frame(f["look"], "down", 0)
		var ts := Vector2(tex.get_size()) * _scale
		PlaceArt.ellipse(self, p + Vector2(0, 1), Vector2(ts.x * 0.35, 3.0), Color(0, 0, 0, 0.22))
		draw_texture_rect(tex, Rect2(p - Vector2(ts.x / 2.0, ts.y), ts), false)
		var pack := Rect2(p + Vector2(ts.x * 0.28, -ts.y * 0.62), Vector2(9.0, 12.0))  # a travel pack on the shoulder
		draw_rect(pack, Color("8a6a3c"))
		draw_rect(pack, line, false, 1.0)
	var font := ThemeDB.fallback_font
	draw_string(font, _label_at + Vector2(1, 16), LABEL, HORIZONTAL_ALIGNMENT_CENTER, LABEL_W, 14, Color(0, 0, 0, 0.8))
	draw_string(font, _label_at + Vector2(0, 15), LABEL, HORIZONTAL_ALIGNMENT_CENTER, LABEL_W, 14, Color("f2e3b8"))
