class_name Shrine
extends Interactable
## GFX-081: Qingshi's old shrine, repaired one stage per finished season (SeasonTasks.restoration_stage, 0..4).
## Stage 0 a broken roof and fallen stones, 1 cleared stones, 2 new posts, 3 the roof back, 4 painted and lit with
## incense smoke and a warm glow only while the incense burns (GFX-084; static under reduce_motion). Redraws whenever the player or the day changes.

const STONE := Color("8a8478")
const DARK := Color("3a342c")
const WOOD_OLD := Color("5a4636")
const WOOD_NEW := Color("a8452f")
const TILE_OLD := Color("4a4a48")
const TILE_NEW := Color("3f6d76")
const GOLD := Color("e0b84a")
const OUTLINE := Color("2a2018")

var _time := 0.0
var _last_stage := -1


## GFX-084: "burning" while SEASON-007's incense flag is on today, else "cold" (before the shrine is lit or after the day).
static func incense_state(data: GameData, flags: Dictionary, day: int) -> String:
	var inc := SeasonTasks.incense(data)
	if inc.is_empty() or not Effects.flag_active(flags, String(inc.get("flag", "")), day):
		return "cold"
	return "burning"


static func burning_now() -> bool:
	return GameState.player != null and incense_state(GameState.data, GameState.world_flags, GameClock.total_days) == "burning"


func _refresh() -> void:
	super()
	var stage := stage_now()
	if _last_stage >= 0 and stage > _last_stage and is_inside_tree() and not MotionFx.reduced():
		var puff := ConfettiPuff.new()  # GFX-084: a stage was restored
		puff.position = position + Vector2(0, -size.y * 0.3)
		get_parent().add_child(puff)
	_last_stage = stage
	set_process(highlighted or (burning_now() and not MotionFx.reduced()))


## The restoration stage reached (0 with no session).
static func stage_now() -> int:
	if GameState.player == null:
		return 0
	return SeasonTasks.restoration_stage(GameState.player, GameState.data)


## Total stages in data/season_tasks.json.
static func stage_total() -> int:
	return (SeasonTasks.restoration(GameState.data).get("stages", []) as Array).size()


## Which drawing a stage uses: "broken", "cleared", "posts", "roofed" or "lit".
static func variant(stage: int) -> String:
	return ["broken", "cleared", "posts", "roofed", "lit"][clampi(stage, 0, 4)]


## The one line shown on interaction: the next stage's need, or the finished text.
static func need_line(stage: int, total: int) -> String:
	if total > 0 and stage >= total:
		return "The shrine stands whole again. Incense rises, and the village's qi runs warmer."
	return "Finish this season's three village tasks to %s." % ["clear the fallen stones", "set new posts", "repair the roof", "paint it and light the incense"][clampi(stage, 0, 3)]


## GFX-389: how far (px) the small roof of stages 0-2 rises above the sprite box's top edge; the label sits above it.
static func roof_overhang(h: Vector2, stage: int) -> float:
	if stage >= 3:
		return 0.0
	var top := (small_roof(h)["roof"] as PackedVector2Array)[1].y  # relative to the centre
	return maxf(0.0, -top - h.y)


func label_rect(text: String = "") -> Rect2:
	var r := super(text)
	r.position.y -= roof_overhang(size / 2.0, stage_now()) + 2.0 if stage_now() < 3 else 0.0
	return r


func label_text() -> String:
	var total := stage_total()
	var stage := stage_now()
	return display_name if total == 0 or stage >= total else "%s (%d/%d)" % [display_name, stage, total]


func get_options() -> Array[Dictionary]:
	var inc := SeasonTasks.incense(GameState.data)
	if GameState.player != null and not inc.is_empty() and stage_total() > 0 and stage_now() >= stage_total():
		var why := SeasonTasks.can_offer_incense(GameState.player, GameState.data, GameState.world_flags, GameClock.total_days)
		var item_name := String(GameState.data.items.get(String(inc["item"]), {}).get("name", "incense"))
		return [{"label": "Light incense (1 %s)" % item_name, "action": GameState.offer_incense, "disabled": why != "", "reason": why}]
	return [{"label": need_line(stage_now(), stage_total()), "action": func(): pass, "disabled": true, "reason": "Village tasks done this season move the shrine forward."}]


func _process(delta: float) -> void:
	_time += delta
	super(delta)


func draw_generated_art() -> bool:
	draw_stage(self, size / 2.0, stage_now(), 0.0 if MotionFx.reduced() else _time, burning_now())
	return true


## GFX-349d: the guardian statue's modulate at `stage`: always opaque (alpha 1.0); a grey moss tint at stage 0 that
## brightens to the pack's own colour once the shrine is whole (stage 4).
static func statue_tint(stage: int) -> Color:
	var f := clampf(float(stage) / 4.0, 0.0, 1.0)
	return Color(0.80, 0.82, 0.84).lerp(Color(0.95, 0.95, 0.96), f)  # GFX-383: light grey stone at every stage, no dark box behind the statue


## GFX-360: the pack stones lying at the shrine's foot at `stage`: 3 staggered at stage 0, 1 at stage 1, none after.
## [{key, pos (bottom centre, ci coordinates), scale}]; empty when the pack has no stone sprite. Never in a line.
static func rubble_spots(h: Vector2, stage: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if stage > 1 or Sprites.texture("decor_stone") == null:
		return out
	var all: Array[Dictionary] = [
		{"key": "decor_stone", "pos": Vector2(-h.x * 0.85, h.y * 0.9), "scale": 0.6},
		{"key": "decor_stone_alt" if Sprites.texture("decor_stone_alt") != null else "decor_stone", "pos": Vector2(-h.x * 0.6, h.y * 1.0), "scale": 0.45},
		{"key": "decor_stone", "pos": Vector2(h.x * 0.8, h.y * 0.95), "scale": 0.5},
	]
	if stage == 1:
		return [all[1]]
	return all


## GFX-380: the plinth's two stone steps (bottom centre of the footprint, ci coordinates).
static func plinth_rects(h: Vector2) -> Array[Rect2]:
	return [Rect2(-h.x * 0.8, h.y * 0.66, h.x * 1.6, h.y * 0.2), Rect2(-h.x * 0.7, h.y * 0.5, h.x * 1.4, h.y * 0.18)]  # GFX-383: as wide as the 28 px statue at 2x


## GFX-383: the small tiled roof over the statue before the shrine is whole (stages 0-2): {"roof": polygon, "posts": [Rect2]}.
## Two posts at the statue's sides carry it; the roof's eaves overhang them. Pure.
static func small_roof(h: Vector2) -> Dictionary:
	var half := h.x * 0.95
	var base := -h.y * 0.9
	var roof := PackedVector2Array([Vector2(-half - 4.0, base), Vector2(-half + 8.0, base - h.y * 0.28), Vector2(half - 8.0, base - h.y * 0.28), Vector2(half + 4.0, base)])
	return {"roof": roof, "posts": [Rect2(-half, base, 4.0, h.y * 0.9 + h.y * 0.5), Rect2(half - 4.0, base, 4.0, h.y * 1.1 + h.y * 0.5)]}


static func _draw_small_roof(ci: CanvasItem, h: Vector2, stage: int) -> void:
	var sr := small_roof(h)
	for post: Rect2 in sr["posts"]:
		ci.draw_rect(post, WOOD_OLD)
		ci.draw_rect(post, OUTLINE, false, 1.0)
	var tile := TILE_OLD.lightened(0.3) if stage >= 1 else TILE_OLD.lightened(0.18)
	var roof: PackedVector2Array = sr["roof"]
	ci.draw_colored_polygon(roof, tile)
	var top := roof[1].y
	var bot := roof[0].y
	for k in 2:  # tile courses
		var y := lerpf(top, bot, float(k + 1) / 3.0)
		ci.draw_line(Vector2(roof[0].x + 3.0, y), Vector2(roof[3].x - 3.0, y), TILE_OLD.darkened(0.3), 1.0)
	var closed := roof.duplicate()
	closed.append(roof[0])
	ci.draw_polyline(closed, OUTLINE, 1.5)


static func _draw_plinth(ci: CanvasItem, h: Vector2) -> void:
	for i in 2:
		var r: Rect2 = plinth_rects(h)[i]
		ci.draw_rect(r, STONE.lightened(0.18 - 0.05 * float(i == 0)))
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.35)), STONE.lightened(0.32))
		ci.draw_rect(r, OUTLINE, false, 1.5)


## GFX-380: the stone incense bowl in front of the plinth (smoking only while burning), and 1-2 small
## offering stones either side of it from stage 1 on; none rise above the plinth, so the label stays clear.
static func _draw_bowl_and_offerings(ci: CanvasItem, h: Vector2, stage: int, burning: bool) -> void:
	var c := Vector2(0, h.y * 0.97)
	PlaceArt.ellipse(ci, c + Vector2(0, 3), Vector2(h.x * 0.14, h.y * 0.07), Color(0, 0, 0, 0.3))
	ci.draw_rect(Rect2(c + Vector2(-h.x * 0.15, -h.y * 0.12), Vector2(h.x * 0.3, h.y * 0.18)), STONE.darkened(0.1))
	PlaceArt.ellipse(ci, c + Vector2(0, -h.y * 0.12), Vector2(h.x * 0.15, h.y * 0.06), DARK)
	ci.draw_rect(Rect2(c + Vector2(-h.x * 0.15, -h.y * 0.12), Vector2(h.x * 0.3, h.y * 0.18)), OUTLINE, false, 1.0)
	if stage < 1:
		return
	for p: Vector2 in [Vector2(-h.x * 0.32, h.y * 1.0), Vector2(h.x * 0.3, h.y * 0.94)]:
		PlaceArt.ellipse(ci, p, Vector2(h.x * 0.09, h.y * 0.07), STONE.lightened(0.05))
		PlaceArt.ellipse(ci, p + Vector2(0, -2), Vector2(h.x * 0.06, h.y * 0.04), STONE.lightened(0.2))


## Draws the shrine for `stage` into `ci`; `h` is half the footprint; `t` animates the incense smoke.
static func draw_stage(ci: CanvasItem, h: Vector2, stage: int, t: float, burning: bool = true) -> void:
	PlaceArt.ellipse(ci, Vector2(0, h.y * 0.8), Vector2(h.x * 0.9, h.y * 0.2), Color(0, 0, 0, 0.3))
	var altar := Rect2(-h.x * 0.35, h.y * 0.25, h.x * 0.7, h.y * 0.55)
	_draw_plinth(ci, h)  # GFX-380: a two-step stone plinth under the guardian
	var guardian := Sprites.texture("shrine_altar")  # GFX-347: the pack's stone guardian stands on the altar spot
	if guardian != null:
		# GFX-371: no extra plinth rect: the sprite carries its own pedestal and the rect showed as a grey box behind it
		var gpx := guardian.get_size() * float(Sprites.scale())
		ci.draw_texture_rect(guardian, Rect2(Vector2(-gpx.x / 2.0, altar.end.y - gpx.y * 0.85), gpx), false, statue_tint(stage))
	else:
		ci.draw_rect(altar, STONE)
		ci.draw_rect(altar, OUTLINE, false, 1.5)
	_draw_bowl_and_offerings(ci, h, stage, burning)
	if stage < 3:
		_draw_small_roof(ci, h, stage)
	var post_col := WOOD_NEW if stage >= 4 else WOOD_OLD
	var stones := rubble_spots(h, stage)
	for st: Dictionary in stones:  # GFX-360: grey pack stones, staggered, instead of the beige heap
		var stex := Sprites.texture(String(st["key"]))
		var spx := stex.get_size() * float(Sprites.scale()) * float(st["scale"])
		var sp: Vector2 = st["pos"]
		ci.draw_texture_rect(stex, Rect2(sp - Vector2(spx.x / 2.0, spx.y), spx), false, Color(0.85, 0.85, 0.82))
	if stage == 1 and not stones.is_empty():
		pass
	elif stage == 1:  # GFX-349d: still some fallen stone at the foot while barely repaired
		var low := Sprites.texture("shrine_rubble")
		if low != null:
			var lpx := low.get_size() * float(Sprites.scale())
			ci.draw_texture_rect(low, Rect2(Vector2(-lpx.x / 2.0, h.y - lpx.y), lpx), false, Color(0.8, 0.8, 0.75))
	if stage == 0:
		# Fallen stones and one leaning post, plus a broken post lying on the ground.
		if stones.is_empty():
			var rubble := Sprites.texture("shrine_rubble")
			if rubble != null:
				var rpx := rubble.get_size() * float(Sprites.scale())
				ci.draw_texture_rect(rubble, Rect2(Vector2(-rpx.x / 2.0, h.y - rpx.y), rpx), false)
			for p in ([] if rubble != null else [Vector2(-0.8, 0.7), Vector2(0.7, 0.8), Vector2(0.2, 0.9), Vector2(-0.4, 0.95)]):
				ci.draw_rect(Rect2(Vector2(p.x * h.x, p.y * h.y), Vector2(h.x * 0.25, h.y * 0.18)), STONE.darkened(0.15))
		ci.draw_line(Vector2(h.x * 0.15, h.y * 0.92), Vector2(h.x * 0.85, h.y * 0.84), WOOD_OLD, 5.0)  # GFX-360: the fallen post
		ci.draw_line(Vector2(h.x * 0.15, h.y * 0.9), Vector2(h.x * 0.85, h.y * 0.82), WOOD_OLD.lightened(0.15), 1.0)
		return
	if stage >= 3:
		for x in [-0.6, 0.6]:
			ci.draw_line(Vector2(x * h.x, h.y * 0.3), Vector2(x * h.x, -h.y * 0.45), post_col, 5.0)
		var tile := TILE_NEW if stage >= 4 else TILE_OLD.lightened(0.1)
		var roof := PackedVector2Array([Vector2(-h.x * 0.9, -h.y * 0.4), Vector2(0, -h.y * 0.95), Vector2(h.x * 0.9, -h.y * 0.4), Vector2(h.x * 0.7, -h.y * 0.3), Vector2(-h.x * 0.7, -h.y * 0.3)])
		ci.draw_colored_polygon(roof, tile)
		roof.append(roof[0])
		ci.draw_polyline(roof, OUTLINE, 1.5)
	if stage >= 4:
		ci.draw_rect(Rect2(-h.x * 0.12, h.y * 0.05, h.x * 0.24, h.y * 0.2), GOLD)
		for x in [-0.6, 0.6]:
			ci.draw_circle(Vector2(x * h.x, -h.y * 0.2), 4.0, Color("d9503a"))
		if not burning:
			ci.draw_circle(Vector2(0, h.y * 0.15), 3.0, Color("4a4540"))  # a cold censer
			return
		for r in 3:  # a soft warm glow on the altar
			ci.draw_circle(Vector2(0, h.y * 0.4), h.x * (0.5 - r * 0.12), Color(1.0, 0.72, 0.35, 0.1))
		for i in 3:
			var rise := fmod(t * 14.0 + i * 12.0, 36.0)
			var p := Vector2(sin(t * 1.5 + i) * 4.0, h.y * 0.2 - rise)
			ci.draw_circle(p, 3.0 + rise / 18.0, Color(0.9, 0.9, 0.9, 0.55 * (1.0 - rise / 36.0)))
