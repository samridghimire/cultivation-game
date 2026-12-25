class_name RidgeArt
extends RefCounted
## GFX-376: code-drawn landmarks of Myriad Peaks Ridge: the Patriarch's stone seat, the Skyfall pavilion,
## Dun's cairn and the split rock at the Thunder-Struck Terraces. `h` is half the place footprint; origin is the centre.

const STONE := Color("9a9aa4")
const STONE_LIGHT := Color("bcbcc6")
const STONE_DARK := Color("5e5e6c")
const OUTLINE := Color("2a2630")
const SNOW := Color("eef3f8")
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


## GFX-430: a cave mouth in a hillside: two pack cliff blocks side by side (stone, never lime) with a dark arched opening and a
## lit lintel stone over it. `h` is half the place footprint; origin is the centre. Falls back to flat stone if the pack key is missing.
static func cave_mouth(ci: CanvasItem, h: Vector2, tint: Color, snowy: bool = false) -> void:
	var bottom := h.y * 0.9
	PlaceArt.ellipse(ci, Vector2(0, bottom), Vector2(h.x * 0.95, h.y * 0.16), Color(0, 0, 0, 0.3))
	var tex := Sprites.texture("cliff_block")
	var bw := h.x * 1.5
	var bh := h.y * 1.55
	if tex != null:
		var sz := tex.get_size()
		bw = sz.x * 2.0
		bh = sz.y
		for i in 2:
			ci.draw_texture_rect(tex, Rect2(Vector2(-sz.x + sz.x * float(i), bottom - sz.y), sz), false)
	else:
		_block(ci, Rect2(-bw / 2.0, bottom - bh, bw, bh), STONE.lerp(tint, 0.15))
	var arch := cave_mouth_arch(bw, bh, bottom)[0] as PackedVector2Array
	ci.draw_colored_polygon(arch, Color("14161c"))
	ci.draw_polyline(arch, OUTLINE, 2.0)
	var top_y := arch[arch.size() / 2].y
	ci.draw_rect(Rect2(-bw * 0.2, top_y - 5.0, bw * 0.4, 3.0), STONE_LIGHT)  # lintel highlight
	if snowy:  # GFX-502: a snow cap on the rock above the mouth and a drift at its foot
		var top := bottom - bh
		ci.draw_rect(Rect2(-bw / 2.0 - 2.0, top - 3.0, bw + 4.0, 9.0), SNOW)  # GFX-506: a thick cap with an overhang
		ci.draw_rect(Rect2(-bw * 0.4, top + 6.0, bw * 0.8, 4.0), SNOW)
		ci.draw_rect(Rect2(-bw * 0.2, top + 10.0, bw * 0.4, 3.0), SNOW)
		ci.draw_rect(Rect2(-bw / 2.0 - 2.0, top + 6.0, 4.0, 3.0), SNOW)
		ci.draw_rect(Rect2(bw / 2.0 - 2.0, top + 6.0, 4.0, 3.0), SNOW)
		PlaceArt.ellipse(ci, Vector2(0, bottom - 1.0), Vector2(bw * 0.3, 4.0), SNOW)


## GFX-430: the cave opening polygon (a round-topped doorway, bottom on `bottom`) for a mouth `bw` wide in a block `bh` tall,
## wrapped as [polygon] so callers can add more later. Always inside the block's width and sits in its lower 60%.
static func cave_mouth_arch(bw: float, bh: float, bottom: float) -> Array:
	var w := bw * 0.34
	var ht := bh * 0.55
	var pts := PackedVector2Array()
	pts.append(Vector2(-w, bottom))
	for i in 9:
		var a := PI - PI * float(i) / 8.0
		pts.append(Vector2(cos(a) * w, bottom - ht * 0.45 - sin(a) * ht * 0.55))
	pts.append(Vector2(w, bottom))
	return [pts]


## GFX-502: a cliff-edge meditation seat: a pale rock ledge, a flat sitting stone and a few soft cloud ellipses below the lip
## (drawn first, so the plate stays on top). `snowy` caps the ledge and the stone with snow.
static func cliff_seat(ci: CanvasItem, h: Vector2, tint: Color, snowy: bool) -> void:
	var rock := STONE.lerp(tint, 0.25)
	var ledge := Rect2(-h.x * 0.95, -h.y * 0.35, h.x * 1.9, h.y * 0.85)
	for i in 3:  # mist below the edge
		var o := float(i - 1)
		PlaceArt.ellipse(ci, Vector2(o * h.x * 0.55, h.y * 0.62 + absf(o) * 3.0), Vector2(h.x * 0.5, h.y * 0.2), Color(0.93, 0.96, 1.0, 0.5 - absf(o) * 0.1))
	_block(ci, Rect2(ledge.position.x, ledge.position.y + ledge.size.y * 0.35, ledge.size.x, ledge.size.y * 0.65), rock.darkened(0.25))  # the cliff face
	_block(ci, Rect2(ledge.position.x, ledge.position.y, ledge.size.x, ledge.size.y * 0.45), rock.lightened(0.08))  # the flat top
	ci.draw_rect(Rect2(ledge.position.x, ledge.position.y, ledge.size.x, 3.0), SNOW if snowy else STONE_LIGHT)
	var sit := Vector2(0, -h.y * 0.12)
	PlaceArt.ellipse(ci, sit + Vector2(0, 3), Vector2(h.x * 0.42, h.y * 0.2), STONE_DARK)
	PlaceArt.ellipse(ci, sit, Vector2(h.x * 0.42, h.y * 0.2), SNOW if snowy else STONE_LIGHT)
	PlaceArt.ellipse(ci, sit + Vector2(0, -1), Vector2(h.x * 0.3, h.y * 0.12), (SNOW if snowy else STONE_LIGHT).lightened(0.1))


## GFX-510: the Cloud-Sea Aerie, a tall stone-grey crag on a flat ledge with a nest and a string of prayer flags, snow-capped
## in winter. `h` is half the place footprint; origin is the centre; everything stays inside the footprint.
static func aerie(ci: CanvasItem, h: Vector2, snowy: bool = false) -> void:
	var base_y := h.y * 0.85
	PlaceArt.ellipse(ci, Vector2(0, base_y), Vector2(h.x * 0.8, h.y * 0.18), Color(0, 0, 0, 0.25))
	_block(ci, Rect2(-h.x * 0.7, base_y - 12.0, h.x * 1.4, 12.0), STONE_DARK.lightened(0.2))  # the ledge
	var top := -h.y * 0.95
	var spire := PackedVector2Array([Vector2(-h.x * 0.51, base_y - 12.0), Vector2(-h.x * 0.36, top * 0.35), Vector2(-h.x * 0.18, top * 0.75), Vector2(-h.x * 0.03, top), Vector2(h.x * 0.21, top * 0.7), Vector2(h.x * 0.45, top * 0.3), Vector2(h.x * 0.57, base_y - 12.0)])
	ci.draw_colored_polygon(spire, STONE)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-h.x * 0.03, top), Vector2(h.x * 0.21, top * 0.7), Vector2(h.x * 0.45, top * 0.3), Vector2(h.x * 0.57, base_y - 12.0), Vector2(h.x * 0.06, base_y - 12.0), Vector2(h.x * 0.03, top * 0.5)]), STONE_DARK.lightened(0.15))
	var outline := spire.duplicate()
	outline.append(spire[0])
	ci.draw_polyline(outline, OUTLINE, 1.0)
	ci.draw_polyline(PackedVector2Array([Vector2(-h.x * 0.30, top * 0.2), Vector2(-h.x * 0.09, 0.0)]), STONE_LIGHT, 1.0)  # strata
	var shelf_y := top * 0.45  # a nest on a small shelf of the crag
	ci.draw_rect(Rect2(-h.x * 0.51, shelf_y, h.x * 0.22, 3.0), STONE_LIGHT)
	PlaceArt.ellipse(ci, Vector2(-h.x * 0.23, shelf_y - 2.0), Vector2(7, 3.5), Color("7a5a38"))
	ci.draw_rect(Rect2(-h.x * 0.27, shelf_y - 4.0, 8.0, 2.0), Color("e8dcc0"))  # an egg
	var pole_top := Vector2(h.x * 0.55, base_y - 40.0)  # prayer flags strung from the ledge to the spire
	ci.draw_line(Vector2(h.x * 0.55, base_y - 12.0), pole_top, Color("5a4630"), 2.0)
	var from := Vector2(-h.x * 0.03, top + 6.0)
	ci.draw_line(from, pole_top, Color("2a2630"), 1.0)
	var cols := [Color("d85a4a"), Color("e8d060"), Color("5a8ad8"), Color("f0f0f0"), Color("5aa860")]
	for i in cols.size():
		var t := (i + 0.5) / cols.size()
		var at := from.lerp(pole_top, t) + Vector2(0, 1.5 * sin(t * PI))
		ci.draw_rect(Rect2(at, Vector2(4, 6)), cols[i])
	if snowy:
		var snow := PackedVector2Array([Vector2(-h.x * 0.18, top * 0.75), Vector2(-h.x * 0.03, top), Vector2(h.x * 0.21, top * 0.7), Vector2(h.x * 0.09, top * 0.62), Vector2(-h.x * 0.06, top * 0.72)])
		ci.draw_colored_polygon(snow, SNOW)
		ci.draw_rect(Rect2(-h.x * 0.7, base_y - 13.0, h.x * 1.4, 3.0), SNOW)
