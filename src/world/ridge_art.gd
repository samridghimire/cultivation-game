class_name RidgeArt
extends RefCounted
## GFX-376: code-drawn landmarks of Myriad Peaks Ridge: the Patriarch's stone seat, the Skyfall pavilion,
## Dun's cairn and the split rock at the Thunder-Struck Terraces. `h` is half the place footprint; origin is the centre.

const STONE := Color("9a9aa4")
const STONE_LIGHT := Color("bcbcc6")
const STONE_DARK := Color("5e5e6c")
const OUTLINE := Color("2a2630")
const SLATE := Color("4a5282")
const SLATE_DARK := Color("333a63")


static func _block(ci: CanvasItem, r: Rect2, col: Color) -> void:
	ci.draw_rect(r, col)
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 2.0)), col.lightened(0.25))
	ci.draw_rect(Rect2(Vector2(r.position.x, r.end.y - 3.0), Vector2(r.size.x, 3.0)), col.darkened(0.3))
	ci.draw_rect(r, OUTLINE, false, 1.0)


## A high-backed stone seat on a two-step round dais, tinted by the place colour.
static func stone_seat(ci: CanvasItem, h: Vector2, tint: Color) -> void:
	var base := STONE.lerp(tint, 0.18)
	var cy := h.y * 0.55
	PlaceArt.ellipse(ci, Vector2(0, cy + 2), Vector2(h.x * 0.95, h.y * 0.4), Color(0, 0, 0, 0.25))
	PlaceArt.ellipse(ci, Vector2(0, cy), Vector2(h.x * 0.9, h.y * 0.36), STONE_DARK)
	PlaceArt.ellipse(ci, Vector2(0, cy - 4), Vector2(h.x * 0.9, h.y * 0.36), base.darkened(0.1))
	PlaceArt.ellipse(ci, Vector2(0, cy - 8), Vector2(h.x * 0.68, h.y * 0.27), base.lightened(0.1))
	var sw := h.x * 0.62
	_block(ci, Rect2(-sw / 2.0, cy - 30.0, sw, 24.0), base)  # seat block
	_block(ci, Rect2(-sw / 2.0 - 5.0, cy - 40.0, 6.0, 34.0), base.darkened(0.1))  # arms
	_block(ci, Rect2(sw / 2.0 - 1.0, cy - 40.0, 6.0, 34.0), base.darkened(0.1))
	_block(ci, Rect2(-sw / 2.0 + 2.0, cy - 58.0, sw - 4.0, 30.0), base.lightened(0.08))  # high back
	ci.draw_rect(Rect2(-3.0, cy - 50.0, 6.0, 14.0), STONE_DARK)  # a carved sword-groove
	ci.draw_rect(Rect2(-5.0, cy - 46.0, 10.0, 2.0), STONE_DARK)


## A small roofed pavilion on a stone base: four posts, an indigo slate hip roof, a dark open interior.
static func pavilion(ci: CanvasItem, h: Vector2, tint: Color) -> void:
	var roof := SLATE.lerp(tint, 0.2)
	var bw := h.x * 1.7
	var by := h.y * 0.45
	PlaceArt.ellipse(ci, Vector2(0, by + h.y * 0.5), Vector2(bw * 0.58, h.y * 0.18), Color(0, 0, 0, 0.25))
	_block(ci, Rect2(-bw / 2.0, by, bw, h.y * 0.5), STONE)  # stone base
	_block(ci, Rect2(-bw / 2.0 + 4.0, by - 5.0, bw - 8.0, 6.0), STONE_LIGHT)  # step
	var top := by - 5.0
	ci.draw_rect(Rect2(-bw / 2.0 + 8.0, top - h.y * 0.8, bw - 16.0, h.y * 0.8), Color("1a1c2a"))  # dark interior
	for px in [-bw / 2.0 + 8.0, bw / 2.0 - 12.0, -3.0]:
		ci.draw_rect(Rect2(px, top - h.y * 0.8, 4.0, h.y * 0.8), Color("7a4a3a") if px != -3.0 else Color("2c2a40"))
	var ry := top - h.y * 0.8
	var poly := PackedVector2Array([Vector2(-bw / 2.0 - 6.0, ry + 4.0), Vector2(-bw * 0.3, ry - h.y * 0.55), Vector2(bw * 0.3, ry - h.y * 0.55), Vector2(bw / 2.0 + 6.0, ry + 4.0)])
	ci.draw_colored_polygon(poly, roof)
	ci.draw_colored_polygon(PackedVector2Array([poly[0], poly[1], Vector2(0, ry - h.y * 0.2), Vector2(0, ry + 4.0)]), roof.darkened(0.15))
	for i in 3:  # slate courses
		var yy := ry + 1.0 - float(i) * h.y * 0.18
		ci.draw_line(Vector2(-bw / 2.0 + float(i) * 9.0, yy), Vector2(bw / 2.0 - float(i) * 9.0, yy), SLATE_DARK, 1.0)
	ci.draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3]]), OUTLINE, 1.5)
	ci.draw_line(poly[0], poly[3], roof.lightened(0.15), 2.0)  # eave edge
	ci.draw_rect(Rect2(-2.0, ry - h.y * 0.55 - 8.0, 4.0, 8.0), Color("d8c870"))  # finial


## A cairn of three stacked stones with `at` as the base centre.
static func cairn(ci: CanvasItem, at: Vector2) -> void:
	PlaceArt.ellipse(ci, at + Vector2(0, 2), Vector2(15, 5), Color(0, 0, 0, 0.25))
	var rows := [[Vector2(-9, -8), Vector2(18, 9), STONE], [Vector2(-6, -15), Vector2(12, 8), STONE_LIGHT], [Vector2(-3, -21), Vector2(7, 7), STONE]]
	for row: Array in rows:
		var r := Rect2(at + row[0], row[1])
		ci.draw_rect(r, row[2])
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 1.0)), row[2].lightened(0.3))
		ci.draw_rect(r, OUTLINE, false, 1.0)


## Two halves of a lightning-split boulder with a dark gap and scorch marks, centred on `at`.
static func split_rock(ci: CanvasItem, at: Vector2, snowy: bool = false) -> void:
	PlaceArt.ellipse(ci, at + Vector2(0, 6), Vector2(20, 6), Color(0, 0, 0, 0.25))
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-16, 4), at + Vector2(-14, -8), at + Vector2(-5, -14), at + Vector2(-3, 4)]), STONE_DARK.lightened(0.15))
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(1, 4), at + Vector2(0, -12), at + Vector2(10, -9), at + Vector2(16, 4)]), STONE_DARK.lightened(0.25))
	ci.draw_polyline(PackedVector2Array([at + Vector2(-16, 4), at + Vector2(-14, -8), at + Vector2(-5, -14), at + Vector2(-3, 4)]), OUTLINE, 1.0)
	ci.draw_polyline(PackedVector2Array([at + Vector2(1, 4), at + Vector2(0, -12), at + Vector2(10, -9), at + Vector2(16, 4)]), OUTLINE, 1.0)
	ci.draw_rect(Rect2(at + Vector2(-2, -12), Vector2(3, 16)), Color("1c1a18"))  # the gap
	ci.draw_rect(Rect2(at + Vector2(-1, -4), Vector2(1, 6)), Color("f2e48a"))  # a last spark
	if snowy:  # GFX-379: a snow dusting along the top of both halves
		var snow := Color("eef3f8")
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-14, -8), at + Vector2(-5, -14), at + Vector2(-4, -9), at + Vector2(-9, -6)]), snow)
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -12), at + Vector2(10, -9), at + Vector2(7, -5), at + Vector2(2, -7)]), snow)
