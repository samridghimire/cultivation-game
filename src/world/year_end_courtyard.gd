class_name YearEndCourtyard
extends Node2D
## GFX-285: while a member's sect year-end gathering is open (Sects.year_end_phase == "open") and they stand in the
## sect's home region, the hall courtyard hangs 2-4 red paper lanterns on posts (a slow sway unless reduce-motion)
## and the sect-mate friends who are guests (Sects.year_end_guests) stand in it. Decoration only; staged() and
## layout() are pure, the node only draws.

const MAX_GUESTS := 3
const POST_H := 72.0
const POST_INSET := Vector2(20.0, 14.0)  # GFX-290: posts stand inside the court, off its rim
const FOOT_SIZE := Vector2(24.0, 12.0)
const LANTERN_SIZE := Vector2(22, 28)  # GFX-288: readable at 1280x720

var _lanterns: Array[Vector2] = []  # post foot positions
var _guests: Array[Dictionary] = []  # {pos, look}
var _scale := 3.0
var _t := 0.0
var _sway := true


## True when `c` is a member whose year-end gathering is open and the sect's home is `region_id`.
static func staged(c: CharacterData, data: GameData, region_id: String, total_days: int) -> bool:
	if c == null or c.is_rogue() or not data.sects.has(String(c.sect["id"])):
		return false
	if (data.sects[String(c.sect["id"])] as SectDef).home_region != region_id:
		return false
	return Sects.year_end_phase(c, data, total_days) == "open"


## {posts: Array[Vector2], guests: Array[Vector2]}: posts stand along the court's south edge (4 when it is wide
## enough, else 2); guests stand a row above them, centred, `guest_count` capped at MAX_GUESTS.
static func layout(court: Rect2, guest_count: int, avoid: Array[Rect2] = []) -> Dictionary:
	var y := court.end.y - POST_INSET.y
	var xs: Array[float] = [court.position.x + POST_INSET.x, court.end.x - POST_INSET.x]
	if court.size.x >= 160.0:
		xs.insert(1, court.position.x + court.size.x * 0.33)
		xs.insert(2, court.position.x + court.size.x * 0.67)
	var posts: Array[Vector2] = []
	for x in xs:
		var foot := Vector2(x, y)
		if post_on_ground(foot, court, avoid):
			posts.append(foot)
	if posts.size() < 2:  # never hang fewer than two: fall back to the inset spots at both ends
		posts = [Vector2(xs[0], y), Vector2(xs[xs.size() - 1], y)]
	var n := clampi(guest_count, 0, MAX_GUESTS)
	var guests: Array[Vector2] = []
	for i in n:
		guests.append(Vector2(court.get_center().x + (float(i) - (n - 1) / 2.0) * 34.0, y - 14.0))
	return {"posts": posts, "guests": guests}


## GFX-290: a post's footprint (FOOT_SIZE around its foot) lies wholly inside the court (the platform's interior,
## not its rim) and touches no other place or abode in `avoid`.
static func post_on_ground(foot: Vector2, court: Rect2, avoid: Array[Rect2]) -> bool:
	var fp := Rect2(foot - Vector2(FOOT_SIZE.x / 2.0, FOOT_SIZE.y), FOOT_SIZE)
	if not court.grow(-4.0).encloses(fp):
		return false
	for r in avoid:
		if r.intersects(fp):
			return false
	return true


func setup(on: bool, sect_def: SectDef, court: Rect2, guest_count: int, avoid: Array[Rect2] = []) -> void:
	_lanterns.clear()
	_guests.clear()
	visible = on and sect_def != null and court.size != Vector2.ZERO
	set_process(false)
	if not visible:
		queue_redraw()
		return
	_scale = float(Sprites.scale())
	_sway = not MotionFx.reduced()
	var robe := Color(sect_def.robe_color) if sect_def.robe_color != "" else PixelFigure.DEFAULT_ROBE
	var lay := layout(court, guest_count, avoid)
	_lanterns.assign(lay["posts"])
	for i in (lay["guests"] as Array).size():
		var look := PlaceLooks.figure_look({"robe": robe.to_html(false), "style": "bun" if i % 2 == 0 else "hood"}, Color.GRAY)
		_guests.append({"pos": lay["guests"][i], "look": look})
	set_process(_sway)
	queue_redraw()


func lantern_count() -> int:
	return _lanterns.size() if visible else 0


func guest_count() -> int:
	return _guests.size() if visible else 0


## World rects place labels must clear: each guest's body.
func figure_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not visible:
		return out
	for g: Dictionary in _guests:
		var ts := Vector2(PixelFigure.frame(g["look"], "down", 0).get_size()) * _scale
		out.append(Rect2((g["pos"] as Vector2) + Vector2(-ts.x / 2.0, -ts.y), ts))
	return out


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var line := Color("2b2118")
	for i in _lanterns.size():
		var foot := _lanterns[i]
		var top := foot + Vector2(0, -POST_H)
		var swing := sin(_t * 1.4 + float(i)) * 2.5 if _sway else 0.0
		draw_line(foot, top, Color("6b4e2e"), 3.0)
		draw_line(top, top + Vector2(10, 0), Color("6b4e2e"), 3.0)
		var hang := top + Vector2(10, 0)
		var body := hang + Vector2(swing, 6.0)
		draw_line(hang, body, line, 1.0)
		var r := Rect2(body + Vector2(-LANTERN_SIZE.x / 2.0, 0), LANTERN_SIZE)
		draw_circle(r.get_center(), LANTERN_SIZE.y * 1.1, Color(1.0, 0.55, 0.2, 0.10))
		draw_rect(r.grow(4.0), Color(1.0, 0.45, 0.2, 0.22))
		draw_rect(r, Color("c4362c"))
		draw_rect(r.grow(-4.0), Color("e8643c"))
		draw_rect(r, line, false, 2.0)
		for k in 2:
			var ly := r.position.y + LANTERN_SIZE.y * (0.33 + 0.33 * k)
			draw_line(Vector2(r.position.x, ly), Vector2(r.end.x, ly), Color("f2c14e"), 2.0)
		draw_line(body + Vector2(0, LANTERN_SIZE.y), body + Vector2(0, LANTERN_SIZE.y + 9.0), Color("f2c14e"), 2.0)
	for g: Dictionary in _guests:
		var p: Vector2 = g["pos"]
		var tex := PixelFigure.frame(g["look"], "down", 0)
		var ts := Vector2(tex.get_size()) * _scale
		PlaceArt.ellipse(self, p + Vector2(0, 1), Vector2(ts.x * 0.35, 3.0), Color(0, 0, 0, 0.22))
		draw_texture_rect(tex, Rect2(p - Vector2(ts.x / 2.0, ts.y), ts), false)
