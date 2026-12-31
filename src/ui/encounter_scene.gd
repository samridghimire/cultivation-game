class_name EncounterScene
extends DuelStage
## WU-488: the 600x120 scene strip at the top of the encounter card. Reuses DuelStage's region
## backdrop (sky, silhouettes, ground), adds the day's rain or snow, and one centre figure chosen
## from the encounter's tags: a beast, a robed stranger, a glowing treasure, or the player alone.

const STRIP_SIZE := Vector2(600, 120)
## WU-491: a card with more than this many choices gets the short strip so the last button stays on screen.
const SHORT_STRIP_HEIGHT := 72.0
const SHORT_STRIP_CHOICES := 3
const BEAST_TAGS := ["beast", "beast_tide", "hunt"]
const ROBED_TAGS := ["cultivator", "npc", "spirit", "recruiter", "disciple", "elder", "stranger", "tournament"]
const TREASURE_TAGS := ["treasure", "herb", "herbs", "chest"]
## ENC-014: the figures an encounter may name in encounters.json `figure` (GameData.ENCOUNTER_FIGURES).
const FIGURES: Array = GameData.ENCOUNTER_FIGURES
const VILLAGER_LOOK := {"robe": Color("8a6a46"), "sash": Color("5a4630")}
const ELDER_LOOK := {"robe": Color("7d8794"), "sash": Color("c9c2a8"), "hair": Color("d8d8d8"), "style": "long"}
const SPIRIT_TINT := Color(0.8, 0.95, 1.0, 0.6)
const SPIRIT_LOOK := {"robe": Color("cfe8f0"), "sash": Color("ffffff"), "hair": Color("e8f4f8")}
const CORPSE_LOOK := {"robe": Color("5a4a40"), "sash": Color("3a2f2f")}

var _figure: String = "player"
var _props: Array = []  # GFX-561: the encounter's scene_props [{id, x}]
var _snowing: bool = false
var _sky: String = "day"  # WU-863: day, dusk, night, moonlit, starless or storm
var _force_snow: bool = false  # WU-495: the season card's winter strip


func _init() -> void:
	super._init()
	custom_minimum_size = STRIP_SIZE
	size = STRIP_SIZE
	visible = true


## Strip height for a card with `choices` buttons.
static func strip_height_for(choices: int) -> float:
	return SHORT_STRIP_HEIGHT if choices > SHORT_STRIP_CHOICES else STRIP_SIZE.y


func set_choice_count(choices: int) -> void:
	var h := strip_height_for(choices)
	custom_minimum_size = Vector2(STRIP_SIZE.x, h)
	size = custom_minimum_size
	queue_redraw()


## The figure an encounter shows (ENC-014): its own `figure` first, else the tag/id guess.
## Returns a drawn kind: "player" (for `none` or no match), "beast", "robed", "treasure",
## "villager", "child", "elder", "spirit" or "corpse".
static func figure_of(enc: Dictionary) -> String:
	var named := String(enc.get("figure", ""))
	if named == "none":
		return "player"
	if named in FIGURES:
		return named
	return figure_for(tokens_for(enc))


## "beast", "robed", "treasure" or "player" for an encounter's tags (first matching group wins).
static func figure_for(tags: Array) -> String:
	for group: Array in [[BEAST_TAGS, "beast"], [ROBED_TAGS, "robed"], [TREASURE_TAGS, "treasure"]]:
		for t in tags:
			if String(t) in (group[0] as Array):
				return group[1]
	return "player"


## The words figure_for looks at: the encounter's tags plus the words of its id.
static func tokens_for(enc: Dictionary) -> Array:
	var out: Array = (enc.get("tags", []) as Array).duplicate()
	out.append_array(String(enc.get("id", "")).split("_"))
	return out


## WU-501: the backdrop kind for an explore place's PlaceLooks look ("" = keep the region's own backdrop,
## e.g. in a settlement or for an unknown look). Pure.
const LOOK_BACKDROPS := {"cave": "cave", "woods": "pines", "glade": "pines", "ruins": "ruins", "reeds": "reeds", "ridge": "crags", "trail": "hills", "village": "roofs", "river": "river", "cliff": "crags"}


static func backdrop_for_look(look: String) -> String:
	return String(LOOK_BACKDROPS.get(look, ""))


## GFX-388: in a marsh region a woods/glade strip would show lush green trees in a marsh card: it takes the marsh look.
static func marsh_kind(kind: String, region_kind: String) -> String:
	return "reeds" if region_kind == "reeds" and kind == "pines" else kind


## GFX-390: in a market street a village strip takes the street look (woods, cave and ruins keep theirs).
static func street_kind(kind: String, region_kind: String) -> String:
	return "street" if region_kind == "street" and kind == "roofs" else kind


## GFX-393: on the peaks a woods/glade strip takes the peaks look.
static func peaks_kind(kind: String, region_kind: String) -> String:
	return "peaks" if region_kind == "peaks" and kind == "pines" else kind


## Points the strip at an encounter. `look` is the explore place's look, "" when it did not come from one.
func show_encounter(enc: Dictionary, look: String = "") -> void:
	look_kind = peaks_kind(street_kind(marsh_kind(backdrop_for_look(look), silhouette_for(GameState.current_region)), silhouette_for(GameState.current_region)), silhouette_for(GameState.current_region))
	cliff_face = look == "cliff"
	_figure = figure_of(enc)
	_props = props_of(enc)
	_foe_id = String(enc.get("id", ""))
	set_process(_props_have("campfire") and not bool(Settings.get_value("reduce_motion")))  # GFX-569: only a fire animates
	_foe_beast = _figure == "beast"
	_sky = sky_of(enc)
	_snowing = _force_snow or GameState.data != null and WorldScript.weather_today(GameState.data, GameState.current_region, GameClock.total_days) == "snow"
	queue_redraw()


## GFX-561: the encounter's scene_props as [{id, x}] (x defaults to an even spread, clamped 0-1; at most MAX_SCENE_PROPS).
static func props_of(enc: Dictionary) -> Array:
	var out: Array = []
	var raw: Variant = enc.get("scene_props", [])
	if not (raw is Array):
		return out
	var list: Array = raw
	for i in mini(list.size(), GameData.MAX_SCENE_PROPS):
		if list[i] is Dictionary:
			var entry: Dictionary = list[i]
			var x := clampf(float(entry.get("x", (i + 1.0) / (list.size() + 1.0))), 0.0, 1.0)
			out.append({"id": String(entry.get("id", "")), "x": x})
	return out


func props() -> Array:
	return _props


func _props_have(id: String) -> bool:
	for entry: Dictionary in _props:
		if String(entry["id"]) == id:
			return true
	return false


func _process(_delta: float) -> void:
	queue_redraw()


## GFX-561: pack props standing on the ground line, at an integer scale (2x for small sprites, 1x for 32 px ones).
func _draw_props(base_y: float) -> void:
	for entry: Dictionary in _props:
		if String(entry["id"]) == "cart_tipped":
			_draw_cart_tipped(clampf(float(entry["x"]) * size.x, 40.0, size.x - 40.0), base_y)
			continue
		if String(entry["id"]) == "campfire":
			_draw_campfire(clampf(float(entry["x"]) * size.x, 40.0, size.x - 40.0), base_y)
			continue
		var tex := Sprites.texture(String(entry["id"]))
		if tex == null:
			continue
		var z := 2.0 if tex.get_width() <= 16 else 1.0
		var w := tex.get_width() * z
		var h := tex.get_height() * z
		var cx := clampf(float(entry["x"]) * size.x, w / 2.0, size.x - w / 2.0)
		draw_texture_rect(tex, Rect2(Vector2(cx - w / 2.0, base_y - h), Vector2(w, h)), false)


## GFX-569: a ring of camp stones with the pack's flame on a pile of logs; the flame flickers unless reduced motion is on
## (then it holds its first frame; _process is off).
func _draw_campfire(cx: float, base_y: float) -> void:
	var stone_dark := Color("4a4a52")
	var stone := Color("8a8a94")
	var stone_lit := Color("b0b0ba")
	var wood := Color("4a3022")
	var ox := cx - 24.0
	var oy := base_y - 12.0
	draw_rect(Rect2(ox + 6, oy + 2, 36, 8), Color("2a1a14"))  # the ash bed
	draw_rect(Rect2(ox + 12, oy, 24, 4), wood)  # logs
	draw_rect(Rect2(ox + 14, oy - 2, 20, 2), Color("755636"))
	var n := Sprites.frame_count("fx_flame")
	var idx := 0 if bool(Settings.get_value("reduce_motion")) else int(Time.get_ticks_msec() / 1000.0 * Sprites.fps("fx_flame"))
	var tex := Sprites.frame("fx_flame", idx % n)
	if tex != null:
		var z := 4.0
		var w := tex.get_width() * z
		var h := tex.get_height() * z
		draw_texture_rect(tex, Rect2(Vector2(cx - w / 2.0, oy + 2.0 - h), Vector2(w, h)), false)
	for i in 8:  # the ring of stones, 6 px blocks
		var sx := ox + 2.0 + i * 5.0
		var front := i % 2 == 0
		draw_rect(Rect2(sx, oy + 6 + (4 if front else 0), 6, 6), stone_dark)
		draw_rect(Rect2(sx, oy + 6 + (4 if front else 0), 6, 4), stone if front else stone_lit)


## GFX-566: a cart tipped on its side (the pack has none): bed on its side, one wheel in the air, a broken shaft.
## Integer 2 px units, the pack's browns.
func _draw_cart_tipped(cx: float, base_y: float) -> void:
	var dark := Color("4a3022")
	var mid := Color("755636")
	var light := Color("8a6a48")
	var ox := cx - 32.0
	var oy := base_y - 36.0
	draw_rect(Rect2(ox, oy + 8, 40, 28), dark)  # the bed, tipped: its open side faces the viewer
	draw_rect(Rect2(ox + 2, oy + 10, 36, 24), mid)
	for i in 3:
		draw_rect(Rect2(ox + 2, oy + 14 + i * 8, 36, 2), dark)  # planks
	draw_rect(Rect2(ox + 2, oy + 10, 36, 2), light)
	draw_rect(Rect2(ox + 38, oy + 30, 26, 4), mid)  # the shaft, snapped, lying on the ground
	draw_rect(Rect2(ox + 38, oy + 30, 26, 2), light)
	draw_rect(Rect2(ox + 60, oy + 32, 6, 4), dark)
	var hub := Vector2(ox + 46.0, oy + 14.0)  # the wheel that stayed up
	draw_arc(hub, 12.0, 0.0, TAU, 20, dark, 4.0)
	draw_arc(hub, 12.0, 0.0, TAU, 20, light, 2.0)
	draw_line(hub + Vector2(-12, 0), hub + Vector2(12, 0), dark, 2.0)
	draw_line(hub + Vector2(0, -12), hub + Vector2(0, 12), dark, 2.0)
	draw_rect(Rect2(hub - Vector2(2, 2), Vector2(4, 4)), dark)


## WU-495: snow on the strip whatever the day's weather.
func set_snow(on: bool) -> void:
	_force_snow = on
	_snowing = on or _snowing
	queue_redraw()


## WU-863: an encounter's `scene_sky` (GameData.ENCOUNTER_SKIES), "day" when it names none.
static func sky_of(enc: Dictionary) -> String:
	var sky := String(enc.get("scene_sky", "day"))
	return sky if GameData.ENCOUNTER_SKIES.has(sky) else "day"


func set_sky(sky: String) -> void:
	_sky = sky if GameData.ENCOUNTER_SKIES.has(sky) else "day"
	queue_redraw()


func sky() -> String:
	return _sky


## WU-833: a night sky with still stars over the strip (static, so reduced motion needs nothing).
func set_night(on: bool) -> void:
	set_sky("night" if on else "day")


func is_night() -> bool:
	return _sky in ["night", "moonlit", "starless"]


func figure() -> String:
	return _figure


## Falling drops/flakes as points seeded by index (no rng; the same every frame).
static func particles(width: float, height: float, count: int = 40) -> Array:
	var out: Array = []
	for i in count:
		out.append(Vector2(unit_hash("wet", i * 2) * width, unit_hash("wet", i * 2 + 1) * height))
	return out


func _draw() -> void:
	_draw_ground()
	var feet := Vector2(size.x * 0.5, size.y - 18.0)
	_draw_props(feet.y)
	draw_set_transform(feet, 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, 22.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _figure == "treasure":
		_draw_treasure(feet)
	elif _figure in ["villager", "child", "elder", "spirit", "corpse"]:
		_draw_plain_figure(feet)
	else:
		var tex := _pixel_texture(1 if _figure != "player" else 0)
		var z := 2.0
		var w := tex.get_width() * z
		var h := tex.get_height() * z
		if _figure != "player":
			draw_texture_rect(tex, Rect2(Vector2(w / 2.0, -h) + feet, Vector2(-w, h)), false)
		else:
			draw_texture_rect(tex, Rect2(feet + Vector2(-w / 2.0, -h), Vector2(w, h)), false)
	if is_raining():
		for p: Vector2 in particles(size.x, size.y):
			draw_line(p, p + Vector2(-2, 7), Color(0.75, 0.85, 0.95, 0.6), 1.0)
	elif _snowing:
		for p: Vector2 in particles(size.x, size.y):
			draw_rect(Rect2(p, Vector2(2, 2)), Color(1, 1, 1, 0.85))
	_draw_sky_overlay()


## WU-863: the sky's mood over the strip. dusk = warm orange to violet; night/moonlit = stars (moonlit adds
## a moon); starless = the night colours without stars; storm = dark grey with rain.
func _draw_sky_overlay() -> void:
	var sky_h := size.y * 0.7
	match _sky:
		"dusk":
			var top := Color(0.35, 0.18, 0.5, 0.5)
			var low := Color(1.0, 0.55, 0.2, 0.4)
			draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), Vector2(size.x, sky_h), Vector2(0, sky_h)]), PackedColorArray([top, top, low, low]))
			draw_rect(Rect2(0, sky_h, size.x, size.y - sky_h), Color(0.3, 0.15, 0.2, 0.25))
		"night", "moonlit", "starless":
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.14, 0.6))
			if _sky != "starless":
				for i in 14:
					var star := Vector2(unit_hash("star", i * 2) * size.x, unit_hash("star", i * 2 + 1) * size.y * 0.45)
					draw_rect(Rect2(star, Vector2(2, 2)), Color(1, 0.97, 0.85, 0.9))
			if _sky == "moonlit":
				var moon := Vector2(size.x * 0.82, size.y * 0.22)
				draw_circle(moon, 11.0, Color(0.93, 0.94, 0.85, 0.95))
				draw_circle(moon + Vector2(4, -2), 9.0, Color(0.02, 0.03, 0.14, 0.45))
		"storm":
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.12, 0.13, 0.16, 0.55))
			if not is_raining():
				for p: Vector2 in particles(size.x, size.y):
					draw_line(p, p + Vector2(-2, 7), Color(0.75, 0.85, 0.95, 0.6), 1.0)


func _draw_treasure(feet: Vector2) -> void:
	draw_circle(feet + Vector2(0, -14), 20.0, Color(1.0, 0.9, 0.45, 0.25))
	draw_circle(feet + Vector2(0, -14), 12.0, Color(1.0, 0.9, 0.45, 0.35))
	draw_rect(Rect2(feet + Vector2(-12, -18), Vector2(24, 16)), Color("7a4a24"))
	draw_rect(Rect2(feet + Vector2(-12, -18), Vector2(24, 5)), Color("a8703a"))
	draw_rect(Rect2(feet + Vector2(-2, -15), Vector2(4, 5)), UIStyle.ACCENT)


## ENC-014: the plain-person kinds, drawn from PixelFigure looks.
func _draw_plain_figure(feet: Vector2) -> void:
	if _figure == "spirit" and _draw_spirit_pack(feet):
		return
	var look: Dictionary = VILLAGER_LOOK
	match _figure:
		"child":
			look = {"robe": Color("a85a3a"), "sash": Color("e8d9b0"), "child": true}
		"elder":
			look = ELDER_LOOK
		"spirit":
			look = SPIRIT_LOOK
		"corpse":
			look = CORPSE_LOOK
	var tex := PixelFigure.frame(look, "right", 0)
	var z := 2.0
	var w := tex.get_width() * z
	var h := tex.get_height() * z
	var tint := Color.WHITE
	if _figure == "spirit":
		tint = SPIRIT_TINT
		for i in 3:
			var g := feet + Vector2(-26.0 + 26.0 * i, -h * (0.9 - 0.25 * (i % 2)))
			draw_rect(Rect2(g, Vector2(3, 3)), Color(1, 1, 1, 0.9))
			draw_rect(Rect2(g + Vector2(-2, 1), Vector2(7, 1)), Color(1, 1, 1, 0.45))
	if _figure == "corpse":
		draw_set_transform(feet + Vector2(0, -w / 2.0), PI / 2.0, Vector2.ONE)
		draw_texture_rect(tex, Rect2(Vector2(-w / 2.0, -h / 2.0), Vector2(w, h)), false, Color(0.7, 0.7, 0.7))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	draw_texture_rect(tex, Rect2(feet + Vector2(-w / 2.0, -h), Vector2(w, h)), false, tint)


## GFX-470: a spirit is the pack's wisp monster with a soft glow and motes; false = pack art missing (generated figure).
func _draw_spirit_pack(feet: Vector2) -> bool:
	var tex := Sprites.beast_frame(Sprites.spirit_sheet(), 0)
	if tex == null:
		return false
	var z := 3.0 if size.y > SHORT_STRIP_HEIGHT + 1.0 else 2.0  # the short strip (4+ choices) takes the smaller wisp
	var w := tex.get_width() * z
	var h := tex.get_height() * z
	var lift := 6.0
	draw_circle(feet + Vector2(0, -lift - h * 0.5), h * 0.75, Color(0.7, 0.95, 1.0, 0.12))
	draw_circle(feet + Vector2(0, -lift - h * 0.5), h * 0.5, Color(0.8, 1.0, 1.0, 0.18))
	draw_texture_rect(tex, Rect2(feet + Vector2(-w / 2.0, -h - lift), Vector2(w, h)), false, Color(1, 1, 1, 0.9))
	for i in 3:
		var g := feet + Vector2(-34.0 + 34.0 * i, -h * (0.9 - 0.3 * (i % 2)))
		draw_rect(Rect2(g, Vector2(3, 3)), Color(1, 1, 1, 0.9))
	return true
