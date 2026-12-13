class_name LectureHallScene
extends Node2D
## WU-641: while a member's monthly lecture is open (Sects.check_lecture says so), the home hall's front shows the
## lecturing elder on a mat, a few seated disciples facing them and a small gold bell over the elder. Decoration only
## (no collision, no names). staged() and layout() are pure; outside the window nothing is drawn.

const MAT_SIZE := Vector2(84.0, 26.0)
const SEATS := 4
const EDGE_CLEAR := 72.0  # WU-648: side seats stay this far above the map's bottom edge
const BAR_CLEAR := 200.0  # GFX-272: front rows closer than this to the bottom edge sit under the HUD key bar, so they go beside the hall
const BLOCKER_CLEAR := 22.0
const PLATE_W := 120.0
const PLATE_H := 16.0
const GOLD := Color("d8b04a")

var _mat := Rect2()
var _elder := Vector2.ZERO
var _seats: Array[Vector2] = []
var _looks: Array = []
var _elder_look: Variant = null
var _robe := PixelFigure.DEFAULT_ROBE
var _moving := false
var _clock := 0.0
var _scale := 3.0
var _mate_seat := -1  # WU-647: index in _seats of the sect-mate friend, -1 when none
var _mate_name := ""
## WU-699: world supplies a Callable returning the place-label rects (world coordinates) the mate's plate keeps off.
var plate_avoid: Callable = Callable()


## True when `c` is a member of `sect_id`'s sect, that sect lives in `region_id` and its lecture can be attended on `total_days`.
static func staged(c: CharacterData, data: GameData, region_id: String, total_days: int) -> bool:
	if c == null or c.is_rogue() or not data.sects.has(c.sect["id"]):
		return false
	if (data.sects[c.sect["id"]] as SectDef).home_region != region_id:
		return false
	return Sects.check_lecture(c, data, total_days) == ""


## {mat, elder, seats, bell}: the mat centred on the hall door just south of the hall, the elder on it, the seats in a
## row south of the mat, all on the map and clear of `blockers`. Deterministic.
## WU-674: `avoid` are other places' rects; a side spot whose mat or seats touch one is skipped.
static func layout(hall: Rect2, map_size: Vector2, blockers: Array[Vector2] = [], avoid: Array[Rect2] = []) -> Dictionary:
	var bounds := Rect2(Vector2.ZERO, map_size).grow(-12.0)
	var centre := Vector2(hall.get_center().x, hall.end.y + 16.0 + MAT_SIZE.y / 2.0)
	if centre.y + MAT_SIZE.y / 2.0 + 26.0 > map_size.y - BAR_CLEAR:  # WU-648 / GFX-272: too near the bottom edge, sit beside the hall
		var side_y := minf(centre.y, map_size.y - EDGE_CLEAR - 26.0 - MAT_SIZE.y / 2.0)
		for extra in [0.0, 90.0, 180.0]:
			for sy in [side_y, side_y - 70.0, side_y - 140.0]:
				for sx in [hall.position.x - 16.0 - MAT_SIZE.x / 2.0 - 54.0 - extra, hall.end.x + 16.0 + MAT_SIZE.x / 2.0 + 54.0 + extra]:
					var lay := _build(Vector2(sx, sy), bounds, blockers)
					if (lay["seats"] as Array).size() == 4 and _clear_of(lay, avoid):
						return lay
		for sx in [hall.position.x - 16.0 - MAT_SIZE.x / 2.0 - 54.0, hall.end.x + 16.0 + MAT_SIZE.x / 2.0 + 54.0]:
			var lay2 := _build(Vector2(sx, side_y), bounds, blockers)
			if (lay2["seats"] as Array).size() == 4:
				return lay2
	return _build(centre, bounds, blockers)


## GFX-401: keep-out rects for named people standing at `stands`: the figure and the name plate above it, so the
## mat and seats never sit on a named NPC or under their plate. Pass them in `avoid`.
static func stand_keepouts(stands: Array) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for p: Vector2 in stands:
		out.append(Rect2(p + Vector2(-34.0, -52.0), Vector2(68.0, 66.0)))
	return out


## True when neither the mat nor a seat (with a margin) touches an `avoid` rect.
static func _clear_of(lay: Dictionary, avoid: Array[Rect2]) -> bool:
	for r in avoid:
		if (lay["mat"] as Rect2).grow(14.0).intersects(r):
			return false
		for p: Vector2 in lay["seats"]:
			if r.grow(14.0).has_point(p):
				return false
	return true


static func _build(centre: Vector2, bounds: Rect2, blockers: Array[Vector2]) -> Dictionary:
	var mat := Rect2(centre - MAT_SIZE / 2.0, MAT_SIZE)
	var seats: Array[Vector2] = []
	var row_y := mat.end.y + 26.0
	for dx in [-54.0, 54.0, -18.0, 18.0]:
		var p := Vector2(centre.x + dx, row_y)
		var ok := bounds.has_point(p)
		for b in blockers:
			ok = ok and b.distance_to(p) >= BLOCKER_CLEAR
		if ok:
			seats.append(p)
	var elder := mat.get_center() + Vector2(0, 4.0)
	return {"mat": mat, "elder": elder, "seats": seats, "bell": elder + Vector2(20.0, -52.0)}


## Rebuilds for one hall; hidden unless `on`.
## WU-647: `mate_id` (Sects.lecture_mate) sits in the front row beside the elder's mat with their name label.
func setup(on: bool, sect_def: SectDef, hall: Rect2, blockers: Array[Vector2], map_size: Vector2, moving: bool, mate_id: String = "", mate_name: String = "", avoid: Array[Rect2] = []) -> void:
	_mate_seat = -1
	_mate_name = ""
	_seats.clear()
	_looks.clear()
	_clock = 0.0
	_moving = moving
	_scale = float(Sprites.scale())
	visible = on and sect_def != null
	set_process(false)
	if not visible:
		queue_redraw()
		return
	_robe = Color(sect_def.robe_color) if sect_def.robe_color != "" else PixelFigure.DEFAULT_ROBE
	var lay := layout(hall, map_size, blockers, avoid)
	_mat = lay["mat"]
	_elder = lay["elder"]
	for p: Vector2 in lay["seats"]:
		_seats.append(p)
		_looks.append(PlaceLooks.figure_look({"robe": _robe.to_html(false), "style": "bun" if _seats.size() % 2 == 0 else "hood", "hair": "dark"}, Color.GRAY))
	if mate_id != "" and not _seats.is_empty():
		_mate_seat = _seats.size() - 1  # the seat nearest the mat's centre
		_mate_name = mate_name
		_looks[_mate_seat] = preload("res://src/world/interactables/npc.gd").look_of(mate_id, _robe)
	var elder_look := PlaceLooks.figure_look({"robe": _robe.to_html(false), "style": "bun", "hair": "grey"}, Color.GRAY)
	elder_look["accessories"] = PackedStringArray(["white_hair"])
	_elder_look = elder_look
	set_process(_moving)
	queue_redraw()


## WU-699: the sect-mate's name plate (world coordinates): below the seat, nudged inside `view` (8 px margin) and down
## past any `avoid` rect it would cover. Pure.
static func plate_rect_for(seat: Vector2, view: Rect2, avoid: Array[Rect2]) -> Rect2:
	var r := Rect2(seat + Vector2(-PLATE_W / 2.0, 12.0), Vector2(PLATE_W, PLATE_H))
	if view.size != Vector2.ZERO:
		r.position.x = Interactable.clamp_label_left(r.position.x, PLATE_W, view.position.x, view.end.x)
	for _i in 4:
		var hit := false
		for a in avoid:
			if r.intersects(a):
				r.position.y = a.end.y + 2.0
				hit = true
				break
		if not hit:
			break
	return r


func mate_plate_rect() -> Rect2:
	if _mate_seat < 0:
		return Rect2()
	var view := Rect2()
	var avoid: Array[Rect2] = []
	if is_inside_tree():
		view = get_global_transform().affine_inverse() * get_canvas_transform().affine_inverse() * get_viewport_rect()
		if plate_avoid.is_valid():
			avoid.assign(plate_avoid.call())
	return plate_rect_for(_seats[_mate_seat], view, avoid)


func seat_count() -> int:
	return _seats.size()


## The seated sect-mate's name, "" when none sits.
func mate_name() -> String:
	return _mate_name


func mate_seat_pos() -> Vector2:
	return _seats[_mate_seat] if _mate_seat >= 0 else Vector2(-1, -1)


## GFX-275: the seated figures' head+body boxes (and the sect-mate's name strip) in world coordinates; place labels treat them as blockers.
func seat_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not visible:
		return out
	for i in _seats.size():
		var ts := Vector2(PixelFigure.frame(_looks[i], "up", 0).get_size()) * _scale
		var p := _seats[i]
		out.append(Rect2(p + Vector2(-ts.x / 2.0, -ts.y + 7.0), ts))
		if i == _mate_seat:
			out.append(mate_plate_rect())
	return out


func mat_rect() -> Rect2:
	return _mat


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var line := Color("2b2118")
	draw_rect(_mat, Color("8c3b32"))
	draw_rect(_mat, line, false, 1.0)
	draw_rect(_mat.grow(-3.0), GOLD, false, 1.0)
	_draw_person(_elder, _elder_look, "down", 0.0)
	for i in _seats.size():
		var p := _seats[i]
		PlaceArt.ellipse(self, p + Vector2(0, 2), Vector2(13.0, 5.0), Color("6b4e2e"))  # a cushion
		_draw_person(p, _looks[i], "up", 7.0)
		if i == _mate_seat:
			var font := ThemeDB.fallback_font
			var at := mate_plate_rect().position  # GFX-272: clear of the mat strip; WU-699: inside the screen, off place labels
			draw_string(font, at + Vector2(1, 1), _mate_name, HORIZONTAL_ALIGNMENT_CENTER, PLATE_W, 14, Color(0, 0, 0, 0.8))
			draw_string(font, at, _mate_name, HORIZONTAL_ALIGNMENT_CENTER, PLATE_W, 14, Color("f2e3b8"))
	var bob := sin(_clock * 2.4) * 2.0 if _moving else 0.0
	_draw_bell(_elder + Vector2(20.0, -52.0 + bob))


## `sink` lowers the figure so the cushion hides its legs (seated).
func _draw_person(p: Vector2, look: Variant, dir: String, sink: float) -> void:
	var tex := PixelFigure.frame(look, dir, 0)
	var ts := Vector2(tex.get_size()) * _scale
	PlaceArt.ellipse(self, p + Vector2(0, 1), Vector2(ts.x * 0.35, 3.0), Color(0, 0, 0, 0.22))
	draw_texture_rect(tex, Rect2(p + Vector2(-ts.x / 2.0, -ts.y + sink), ts), false)


func _draw_bell(c: Vector2) -> void:
	var body := PackedVector2Array([c + Vector2(-5, 5), c + Vector2(-4, -2), c + Vector2(0, -6), c + Vector2(4, -2), c + Vector2(5, 5)])
	draw_colored_polygon(body, GOLD)
	draw_polyline(PackedVector2Array([body[0], body[1], body[2], body[3], body[4], body[0]]), Color("2b2118"), 1.0)
	draw_circle(c + Vector2(0, 7), 1.6, Color("2b2118"))
