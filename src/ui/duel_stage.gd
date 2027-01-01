class_name DuelStage
extends Control
## The two fighters above the fight report's hp bars (WU-396). The player stands on the
## left, the foe on the right; `blow()` lunges the striker and flashes the struck one,
## `show_end_pose()` leaves the loser darkened and lying down. Placeholder art drawn in _draw().

const WorldScript := preload("res://src/world/world.gd")
const LUNGE := 24.0
const LUNGE_SECONDS := 0.12
const NPC_SCRIPT := preload("res://src/world/interactables/npc.gd")
const FOE_ROBE := Color("3a2f3d")
const FOE_SASH := Color("7a2a2a")
const BEAST_FURS := {"wolf": Color("8a8d92"), "boar": Color("5a4636"), "tiger": Color("b5652a"), "fox": Color("c4702c"),
	"stag": Color("a8854f"), "deer": Color("a8854f"), "elk": Color("a8854f"), "antler": Color("a8854f"),
	"ape": Color("6e665a"), "cloud_crane": Color("eceae4"), "toad": Color("6a8f3c"), "_ram": Color("7d6850"), "python": Color("6b7040"),
	"leech": Color("3f4a2c"), "crow": Color("2b2b36"), "monkey": Color("86868c"), "goat": Color("9a9288")}
const FALLEN_DARKEN := 0.3
const DEFAULT_FUR := Color("6b5a48")
const STAGE_HEIGHT := 182.0
const GROUND_BAND := 56.0
const SCATTER_CLEAR := 80.0
const BEAST_BASE_ZOOM := 4.5
const BEAST_SIZE_SMALL := 0.8
const BEAST_SIZE_LARGE := 1.3
## Fighters stand this far above the stage bottom, mid-grass (GFX-036).
const FEET_INSET := 34.0
## A fallen beast lies on its side: its body squashed to this fraction of its standing height (WU-547).
const BEAST_FALLEN_DARKEN := 0.45  # WU-764: a beaten beast is dimmed to 55 % brightness
const KNEEL_HEIGHT := 0.72  # WU-776: the share of the art rows still showing when a beaten person kneels
const KNEEL_LEAN := 0.22  # about 12.5 degrees
const DUST_SECONDS := 0.5
const DUST_SPECKS := 6
const TAG_GAP := 5.0
## WU-705: people are drawn at this integer multiple of their old zoom when the standing body still fits the stage band.
const FIGURE_SCALE := 2
## GFX-326: drawn pixels of a standing pack-sprite person (integer zoom of the sprite's used rows); beasts are sized from it.
const PERSON_DRAW_H := 64.0
const BEAST_DEFAULT_HEIGHT := 0.8
const TOP_MARGIN := 6.0
const RIM_LIGHTEN := 0.45
## Enemy id keywords -> PixelFigure beast kind, checked in order (GFX-028).
const BEAST_KEYWORDS := [
	["leech", "leech"], ["crow", "crows"], ["monkey", "monkeys"], ["goat", "goat"],
	["tortoise", "tortoise"], ["turtle", "tortoise"], ["bear", "bear"], ["rhino", "rhino"], ["spider", "spider"],
	["tusker", "boar"], ["porcupine", "boar"], ["peng", "bird"],
	["basilisk", "snake"], ["wyrm", "snake"], ["dragonling", "drake"], ["drake", "drake"],
	["cloud_crane", "crane"], ["toad", "toad"], ["_ram", "ram"], ["ram_", "ram"], ["goat", "ram"],
	["wolf", "wolf"], ["alpha", "wolf"], ["fox", "fox"], ["dog", "dog"], ["hound", "dog"],
	["boar", "boar"], ["pig", "boar"],
	["stag", "deer"], ["deer", "deer"], ["antler", "deer"], ["elk", "deer"], ["ape", "ape"], ["monkey", "ape"],
	["tiger", "tiger"], ["leopard", "tiger"], ["cat", "tiger"],
	["snake", "snake"], ["marsh_eel", "snake"], ["caiman", "snake"], ["serpent", "snake"], ["python", "snake"], ["viper", "snake"],
	["bird", "bird"], ["crow", "bird"], ["hawk", "bird"], ["crane", "bird"], ["eagle", "bird"], ["roc", "bird"], ["condor", "bird"],
]

## Region id -> backdrop silhouette kind (GFX-035); anything else gets low hills.
const SILHOUETTES := {
	"misty_forest": "pines", "azure_peak": "peaks", "myriad_peaks_ridge": "peaks",
	"qingshi_village": "roofs", "fallen_star_market": "street",
	"withered_bone_marsh": "reeds",
}
const DEFAULT_SILHOUETTE := "hills"
const SKY_BY_SEASON := {
	"spring": [Color("a9cde0"), Color("e3efe2")], "summer": [Color("7fb4dc"), Color("d6ebf2")],
	"autumn": [Color("c98a5e"), Color("f0d3a0")], "winter": [Color("c9d6e0"), Color("eef2f5")],
}

var _foe_beast: bool = false
var _foe_zoom: float = 3.0  # WU-561: drawn pixels per texture pixel of a generated beast
## WU-501: a backdrop kind that replaces the region's own near layer (pines, reeds, cave, ruins, crags, hills); "" = the region's.
var look_kind: String = ""
## WU-761: a cliff encounter scene: the crags backdrop plus a sheer rock face over the top of the ground strip, a ledge
## and a cloud band below it.
var cliff_face: bool = false
## WU-501: {ground: hex, sky: [top hex, horizon hex]} that replaces the region's ground and the clock's sky (the season card); {} = none.
var season_look: Dictionary = {}
var _foe_id: String = ""
var _foe_texture: Texture2D
var _foe_sheet := ""  ## GFX-329: key prefix of the pack sheet a person foe (a villager id) draws, "" for none
var _striking: Array[bool] = [false, false]
var _offset: Array[float] = [0.0, 0.0]  # [player, foe] x offsets
var _shake: Array[float] = [0.0, 0.0]
var _flash: Array[float] = [0.0, 0.0]
var _alpha: Array[float] = [1.0, 1.0]
var _tilt: Array[float] = [0.0, 0.0]
var _kneel: Array[bool] = [false, false]  # WU-548: the loser of a friendly bout kneels
var _beaten_kneel: Array[bool] = [false, false]  # WU-773: a person beaten in a non-lethal fight kneels, leaning back
var _dust_start := -1.0  # WU-563: when the fall dust puffed (seconds), -1 for none
var _dark: Array[float] = [0.0, 0.0]  # 0..1 darkening of a fallen fighter
var _tween: Tween
const FX_SECONDS := 0.3  # GFX-539: how long a pack slash plays over the struck figure
const FX_SCALE := 3
var _fx_start: Array[float] = [-1.0, -1.0]  ## ticks (s) when a slash began over [player, foe], -1 for none
var _fx_heavy: Array[bool] = [false, false]
var _fx_hold := -1.0  ## WU-835: when >= 0 the slash is drawn frozen at this many seconds in (hold_at)
var element: String = ""  ## GFX-543: the striking technique's element id; tints the slash ("" = the sheet's own colours)
var _stage_shake_start := -1.0  # ticks (s) when the heavy-hit shake began

const STAGE_SHAKE_SECONDS := 0.15
const STAGE_SHAKE_PIXELS := 3.0


## WU-473: blows you can see. `_floaters`: [{who (struck 0 you / 1 foe), text, color, size, start (s), life (s),
## rise (px), banner (bool: a technique name over the attacker)}].
var _floaters: Array[Dictionary] = []
const NUMBER_RISE := 24.0
const NUMBER_SECONDS := 0.6
const BANNER_SECONDS := 0.8


func _init() -> void:
	custom_minimum_size = Vector2(0, STAGE_HEIGHT)
	clip_contents = true
	visible = false


## 1 when the foe's hp dropped (the player hit), -1 when the player's dropped, else 0.
static func blow_side(prev: Array, cur: Array) -> int:
	if prev.size() < 2 or cur.size() < 2:
		return 0
	if int(cur[1]) < int(prev[1]):
		return 1
	if int(cur[0]) < int(prev[0]):
		return -1
	return 0


## The numbers behind a revealed blow: {side, amount, kind}. `side` as blow_side, `amount` the hp the
## struck figure lost (from the trace, not the text), `kind` crit | solid | glance | hit. `line` only
## classifies the weight. Pure.
static func blow_info(prev: Array, cur: Array, line: String) -> Dictionary:
	var side := blow_side(prev, cur)
	if side == 0:
		return {"side": 0, "amount": 0, "kind": "hit"}
	var struck := 1 if side == 1 else 0
	var kind := "hit"
	if line.contains("critically") or line.contains(Combat.BLOW_WORD_CRUSHING) or line.contains(Combat.BLOW_WORD_SOLID):
		kind = "crit" if line.contains("critically") or line.contains(Combat.BLOW_WORD_CRUSHING) else "solid"
	elif line.contains(Combat.BLOW_WORD_GLANCING):
		kind = "glance"
	return {"side": side, "amount": int(prev[struck]) - int(cur[struck]), "kind": kind}


## The technique a log line names ("You strike with Cloud Palm for 9", "Wolf attacks with Pounce for 4"), or "".
static func technique_of(line: String) -> String:
	for lead in [" strike with ", " attacks with "]:
		var at := line.find(lead)
		if at < 0:
			continue
		var rest := line.substr(at + lead.length())
		var end := rest.length()
		for stop in [" critically", ":", " for "]:
			var k := rest.find(stop)
			if k >= 0:
				end = mini(end, k)
		return rest.substr(0, end).strip_edges()
	return ""


## Floats a damage number over the struck figure and, when `technique` is set, its name over the attacker.
func show_blow(info: Dictionary, technique: String = "") -> void:
	var side := int(info.get("side", 0))
	if side == 0:
		return
	var struck := 1 if side == 1 else 0
	var kind := String(info["kind"])
	var color := Color.WHITE
	var font_size := 16
	if kind == "crit" or kind == "solid":
		color = UIStyle.ACCENT
		font_size = 22
	elif kind == "glance":
		color = Color("9a9a9a")
	var now := Time.get_ticks_msec() / 1000.0
	_floaters.append({"who": struck, "text": str(int(info["amount"])), "color": color, "size": font_size, "start": now, "life": NUMBER_SECONDS, "banner": false})
	if technique != "":
		_floaters.append({"who": 1 - struck, "text": technique, "color": Color("e8d9b0"), "size": 13, "start": now, "life": BANNER_SECONDS, "banner": true})
	set_process(true)


func clear_floaters() -> void:
	_floaters.clear()
	set_process(false)
	queue_redraw()


func floater_count() -> int:
	return _floaters.size()


func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	_floaters = _floaters.filter(func(f: Dictionary) -> bool: return now - float(f["start"]) < float(f["life"]))
	if _floaters.is_empty():
		set_process(false)
	queue_redraw()


func _draw_floaters(base_y: float, dx: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var font := ThemeDB.fallback_font
	for f in _floaters:
		var t := clampf((now - float(f["start"])) / float(f["life"]), 0.0, 1.0)
		var cx := size.x * (0.25 if int(f["who"]) == 0 else 0.75) + dx
		var rise := 0.0 if (MotionFx.reduced() or bool(f["banner"])) else NUMBER_RISE * t
		var y := base_y - _body_size(int(f["who"])).y - 8.0 - rise
		if bool(f["banner"]):
			y = base_y - _body_size(int(f["who"])).y - 24.0
		var col: Color = f["color"]
		col.a = 1.0 - t * t
		var fs := int(f["size"])
		var w := font.get_string_size(String(f["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pos := Vector2(cx - w / 2.0, maxf(y, float(fs)))
		draw_string_outline(font, pos, String(f["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, col.a))
		draw_string(font, pos, String(f["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


## Picks the foe's art: a mapped `enemy_<id>`/`enemy` sprite, a beast silhouette for
## enemies tagged "beast", otherwise a robed cultivator. Resets both fighters.
func setup(enemy_id: String, tags: Array) -> void:
	_foe_beast = tags.has("beast")
	_foe_id = enemy_id
	var realm := ""
	if GameState.data != null and GameState.data.enemies.has(enemy_id):
		realm = String((GameState.data.enemies[enemy_id] as Dictionary).get("realm", ""))
	var stage_scale := 0.0
	var tag_list: Array = tags
	if GameState.data != null and GameState.data.enemies.has(enemy_id):
		stage_scale = float((GameState.data.enemies[enemy_id] as Dictionary).get("stage_scale", 0.0))
	_foe_zoom = beast_zoom(enemy_id, realm) * stage_size_rule(enemy_id, tag_list, stage_scale)
	_foe_texture = null
	_foe_sheet = ""
	clear_floaters()
	if enemy_id != "":
		_foe_texture = Sprites.first(PackedStringArray(["enemy_" + enemy_id, "enemy"]))
		if _foe_texture == null and not _foe_beast and GameState.npcs != null and GameState.npcs.has(enemy_id):
			_foe_sheet = NPC_SCRIPT.pool_prefix_of(enemy_id)
		if _foe_texture == null and not _foe_beast and _foe_sheet == "":
			_foe_sheet = named_prefix(enemy_id)  # GFX-331: a named villager's own sheet
		if _foe_texture == null and not _foe_beast and _foe_sheet == "":
			var look := Sprites.foe_look_sheet(enemy_id, tags)  # GFX-448: a generic person foe wears its look's pack sheet
			if look != "":
				_foe_sheet = Sprites.ensure_sheet(look)
		if _foe_texture == null and not _foe_beast and _foe_sheet == "" and GameState.npcs != null and GameState.npcs.has(enemy_id):
			var generic := Sprites.foe_look_sheet("", ["cultivator"])  # GFX-482: a person with no sheet of their own (a rogue elder) wears the robed-cultivator sheet
			if generic != "":
				_foe_sheet = Sprites.ensure_sheet(generic)
	_foe_sheet = _avoid_player_look(_foe_sheet)
	reset_pose()


## GFX-462: a person foe drawn in the player's own sheet and robe (same path and recolor) switches to the rogue cultivator sheet.
func _avoid_player_look(foe_prefix: String) -> String:
	if foe_prefix == "" or _foe_texture != null or not GameState.has_session():
		return foe_prefix
	var mine := Sprites.look_signature(PlayerLook.sheet_prefix(GameState.player) + "right")
	var theirs := Sprites.look_signature(foe_prefix + "left")
	if mine == "" or mine.split("|")[0] != theirs.split("|")[0] or mine != theirs:
		return foe_prefix
	var path := Sprites.foe_sheet_avoiding(mine.split("|")[0], theirs.split("|")[0])
	if path == theirs.split("|")[0]:
		return foe_prefix
	var folder := path.get_base_dir().get_file()
	return Sprites.ensure_sheet(folder)


func reset_pose() -> void:
	if _tween != null:
		_tween.kill()
	_offset = [0.0, 0.0]
	_shake = [0.0, 0.0]
	_flash = [0.0, 0.0]
	_alpha = [1.0, 1.0]
	_tilt = [0.0, 0.0]
	_dark = [0.0, 0.0]
	_dust_start = -1.0
	_kneel = [false, false]
	_beaten_kneel = [false, false]
	_striking = [false, false]
	_stage_shake_start = -1.0
	queue_redraw()


## `side` as from blow_side: 1 the player strikes, -1 the foe strikes, 0 nothing.
func blow(side: int, crit: bool = false, heavy: bool = false) -> void:
	if side == 0 or not is_inside_tree():
		return
	var striker := 0 if side == 1 else 1
	var struck := 1 - striker
	var dir := 1.0 if striker == 0 else -1.0
	_fx_hold = -1.0
	if _tween != null:
		_tween.kill()
	_offset = [0.0, 0.0]
	_flash = [0.0, 0.0]
	_shake = [0.0, 0.0]
	_tween = create_tween().set_parallel(true)
	_tween.tween_method(_set_offset.bind(striker), 0.0, dir * LUNGE, LUNGE_SECONDS / 2.0)
	_tween.tween_method(_set_offset.bind(striker), dir * LUNGE, 0.0, LUNGE_SECONDS / 2.0).set_delay(LUNGE_SECONDS / 2.0)
	_striking[striker] = true  # GFX-318: the striking pose lasts the lunge
	_tween.tween_callback(_end_strike.bind(striker)).set_delay(LUNGE_SECONDS)
	_start_fx(struck, heavy)
	if MotionFx.reduced():
		return
	_tween.tween_method(_set_flash.bind(struck), 1.0, 0.0, LUNGE_SECONDS * 2.0)
	_tween.tween_method(_set_shake.bind(struck), 6.0 if crit else 3.0, 0.0, LUNGE_SECONDS * 2.0)
	if heavy:
		_stage_shake_start = Time.get_ticks_msec() / 1000.0
		_tween.tween_method(_redraw_tick, 0.0, 1.0, STAGE_SHAKE_SECONDS)  # WU-557: a method, not a lambda (a freed capture logged errors)


## GFX-539: plays the pack slash over `struck` (the heavy one for a heavy hit). A missing sprite draws nothing extra.
func _start_fx(struck: int, heavy: bool) -> void:
	var key := "fx_slash_heavy" if heavy else "fx_slash"
	if Sprites.texture(key) == null:
		return
	_fx_start[struck] = Time.get_ticks_msec() / 1000.0
	_fx_heavy[struck] = heavy
	_tween.tween_method(_redraw_tick, 0.0, 1.0, FX_SECONDS)
	_tween.tween_callback(_end_fx.bind(struck)).set_delay(FX_SECONDS)


## WU-835 (screenshots/tests only): freezes the stage `t` seconds into a blow by `side` (blow_side's meaning): the striker
## lunged, the struck figure flashing, the slash frozen at `t`. Never called in play.
func hold_at(side: int, t: float, heavy: bool = false) -> void:
	if side == 0:
		return
	blow(side, false, heavy)
	if _tween != null:
		_tween.kill()
	var striker := 0 if side == 1 else 1
	var struck := 1 - striker
	_offset[striker] = (1.0 if striker == 0 else -1.0) * LUNGE
	_striking[striker] = true
	_flash[struck] = 1.0 - clampf(t / (LUNGE_SECONDS * 2.0), 0.0, 1.0)
	_fx_start[struck] = 0.0
	_fx_heavy[struck] = heavy
	_fx_hold = t
	queue_redraw()


func _end_fx(who: int) -> void:
	_fx_start[who] = -1.0
	queue_redraw()


## WU-878: true while a slash FX is drawn over either fighter.
func has_active_fx() -> bool:
	return _fx_start[0] >= 0.0 or _fx_start[1] >= 0.0


## WU-878: drops any slash FX (the last frame shows the beaten foe clean).
func clear_fx() -> void:
	_fx_start = [-1.0, -1.0]
	_fx_hold = -1.0
	queue_redraw()


## The texture of the slash over `who` `elapsed` seconds in, or null (none playing, over, or sprite missing).
func fx_texture(who: int, elapsed: float) -> Texture2D:
	if _fx_start[who] < 0.0:
		return null
	return MotionFx.fx_frame("fx_slash_heavy" if _fx_heavy[who] else "fx_slash", elapsed, FX_SECONDS, MotionFx.reduced())


## GFX-543: the slash's tint: the element's colour (as the creation screen's root bars), lightened so it still glows; white for none.
func fx_modulate() -> Color:
	if element == "" or not CharacterSheet.ELEMENT_COLORS.has(element):
		return Color.WHITE
	return (CharacterSheet.ELEMENT_COLORS[element] as Color).lerp(Color.WHITE, 0.25)


## GFX-543: the element of the technique named `tech_name` ("" when unknown or elementless).
static func element_of_technique(data: GameData, tech_name: String) -> String:
	if data == null:
		return ""
	for t in data.techniques.values():
		if String(t.name) == tech_name:
			return String(t.element)
	return ""


func _draw_fx(who: int) -> void:
	if _fx_start[who] < 0.0:
		return
	var tex := fx_texture(who, _fx_hold if _fx_hold >= 0.0 else Time.get_ticks_msec() / 1000.0 - _fx_start[who])
	if tex == null:
		return
	var sc := float(FX_SCALE - 1 if _fx_heavy[who] else FX_SCALE)
	var sz := tex.get_size() * sc
	var feet := _feet_of(who)
	var centre := Vector2(feet.x, feet.y - _body_size(who).y * 0.5)
	var flip := -1.0 if who == 1 else 1.0  # the arc opens toward the attacker
	draw_set_transform(centre, 0.0, Vector2(flip, 1.0))
	draw_texture_rect(tex, Rect2(-sz / 2.0, sz), false, fx_modulate())
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _redraw_tick(_v: float) -> void:
	queue_redraw()


func _exit_tree() -> void:
	if _tween != null:
		_tween.kill()


func _end_strike(who: int) -> void:
	_striking[who] = false
	queue_redraw()


## GFX-318: the sprite key of the player's figure on the stage: the strike frame while striking, else the standing side view.
## `prefix` is PlayerLook.sheet_prefix ("player_f_" for a woman).
static func player_key(striking: bool, prefix: String = "player_") -> String:
	return prefix + "attack_right" if striking and Sprites.frame(prefix + "attack_right", 0) != null else prefix + "right"


## GFX-331: key prefix "npc_<id>_" when villager `id` has its own named sheet, else "".
static func named_prefix(id: String) -> String:
	if id != "" and Sprites.frame("npc_%s_left" % id, 0) != null:
		return "npc_%s_" % id
	return ""


## GFX-329: the foe's art: a mapped sprite, else a person foe's pack sheet (facing left; its attack frame while striking), else null.
func _foe_tex() -> Texture2D:
	if _foe_texture != null or _foe_sheet == "":
		return _foe_texture
	if _striking[1]:
		var hit := Sprites.frame(_foe_sheet + "attack_left", 0)
		if hit != null:
			return hit
	var rest := Sprites.frame(_foe_sheet + "idle_left", 0)  # GFX-331: the idle frame when the sheet has one
	return rest if rest != null else Sprites.frame(_foe_sheet + "left", 0)


func _player_tex() -> Texture2D:
	var prefix := PlayerLook.sheet_prefix(GameState.player) if GameState.has_session() else "player_"
	return Sprites.frame(player_key(_striking[0], prefix), 0)


func _set_offset(v: float, who: int) -> void:
	_offset[who] = v
	queue_redraw()


func _set_flash(v: float, who: int) -> void:
	_flash[who] = v
	queue_redraw()


func _set_shake(v: float, who: int) -> void:
	_shake[who] = v
	queue_redraw()


## The end pose: the loser lies on its side at full alpha, darkened 30%; on a friendly spar both stand.
func show_end_pose(victory: bool, friendly: bool, animate: bool = false, lethal: bool = true) -> void:
	reset_pose()
	if not friendly:
		var loser := 1 if victory else 0
		var beast := loser == 1 and _foe_beast
		_dark[loser] = BEAST_FALLEN_DARKEN if beast else FALLEN_DARKEN
		if pose_for(beast, lethal) == "kneel":  # WU-773: a beaten person kneels; a death still lies down
			_beaten_kneel[loser] = true
			queue_redraw()
			return
		if animate and is_inside_tree() and not MotionFx.reduced():
			_dust_start = Time.get_ticks_msec() / 1000.0
			var t := create_tween()
			t.tween_method(func(_v: float) -> void: queue_redraw(), 0.0, 1.0, DUST_SECONDS)
			t.finished.connect(func() -> void: _dust_start = -1.0; queue_redraw())
		_tilt[loser] = toppled_tilt(loser == 1 and _foe_beast)
	else:  # WU-548: both stand, the one who lost the bout kneels; no "Defeated" tag
		_kneel[1 if victory else 0] = true
	queue_redraw()


## WU-773: how a beaten fighter ends: a beast or a lethal defeat lies down, a person beaten in a spar kneels.
static func pose_for(beast: bool, lethal: bool) -> String:
	return "lying" if (beast or lethal) else "kneel"


## WU-773: true when fighter `who` kneels beaten (leaning back from the winner), for tests.
func is_beaten_kneeling(who: int) -> bool:
	return _beaten_kneel[who]


## WU-776: the bounds of a beaten kneeling figure: the top 72 % of its art rows (`used_ratio` = art rows / texture rows),
## the legs hidden as if folded under, the bottom edge on the ground line.
static func kneel_rect(tex_size: Vector2, feet: Vector2, used_ratio: float = 1.0) -> Rect2:
	var h := tex_size.y * used_ratio * KNEEL_HEIGHT
	return Rect2(feet.x - tex_size.x / 2.0, feet.y - h, tex_size.x, h)


## WU-776: art rows / texture rows of fighter `who`'s standing figure (1.0 for a shape fallback).
func _used_ratio(who: int) -> float:
	var tex: Texture2D = _foe_tex() if who == 1 else _player_tex()
	if tex == null:
		tex = _pixel_texture(who)
	if tex == null or tex.get_height() <= 0:
		return 1.0
	return clampf(used_height(tex) / float(tex.get_height()), 0.1, 1.0)


## The loser's tilt (GFX-033): everyone lies on their side (90 degrees), beast or person, so the
## silhouette and its light rim stay readable instead of smearing.
static func toppled_tilt(_beast: bool) -> float:
	return PI / 2.0


## WU-548: true when fighter `who` kneels after losing a friendly bout (for tests).
func is_kneeling(who: int) -> bool:
	return _kneel[who]


## True when fighter `who` (0 player, 1 foe) is lying defeated, for the "Defeated" tag and tests.
func is_fallen(who: int) -> bool:
	return _dark[who] > 0.0


## The tilt of a fighter, for tests: 0 = player, 1 = foe.
func tilt_of(who: int) -> float:
	return _tilt[who]


## The fur colour of a beast by id: grey wolves, dark boars, rust tigers and foxes, brown otherwise.
static func fur_for(enemy_id: String) -> Color:
	for key in BEAST_FURS:
		if enemy_id.contains(key):
			return BEAST_FURS[key]
	return DEFAULT_FUR


## WU-561: a generated beast's size class from its id and realm (there is no size field in enemies.json):
## small = fox, dog, porcupine, toad, python-less little things; large = Foundation Establishment and above
## (rhino, bear king, roc...); everything else is medium. Multiplier of the person's height.
static func beast_size_mult(enemy_id: String, realm: String) -> float:
	for kw in ["fox", "dog", "porcupine", "toad_small"]:
		if enemy_id.contains(kw) and realm in ["", "mortal", "qi_refining"]:
			return BEAST_SIZE_SMALL
	if realm in ["", "mortal", "qi_refining"]:
		return 1.0
	return BEAST_SIZE_LARGE


## GFX-472: the fight-stage size class of a beast foe: small x1.0 (crow, dog, leech, rat, snake), medium x1.4 (boar, wolf,
## fox, toad, ape), great beasts (tag `great_beast` or id word) x1.9. An enemy's `stage_scale` (0.6..2.5) overrides the rule.
## Person foes are never scaled.
static func stage_size_rule(enemy_id: String, tags: Array, stage_scale: float = 0.0) -> float:
	if not tags.has("beast"):
		return 1.0
	if stage_scale > 0.0:
		return stage_scale
	var words := enemy_id.split("_", false)  # C-535: whole words, so 'crown' is not 'crow'
	if tags.has("great_beast") or words.has("great") or words.has("king"):
		return 1.9
	for kw in ["crow", "dog", "leech", "rat", "snake"]:
		if words.has(kw):
			return 1.0
	return 1.4


## Pixels per texture pixel for a generated beast: a medium one (a boar) is as tall as the standing person.
static func beast_zoom(enemy_id: String, realm: String) -> float:
	return BEAST_BASE_ZOOM * beast_size_mult(enemy_id, realm)


## The beast silhouette kind for an enemy id ("" = the plain body).
static func beast_kind(enemy_id: String) -> String:
	for pair: Array in BEAST_KEYWORDS:
		if enemy_id.contains(pair[0]):
			return pair[1]
	return ""


var _rim_cache: Dictionary = {}
var _mirror_cache: Dictionary = {}


## `tex` flipped left-right (cached).
func _mirrored(tex: Texture2D) -> Texture2D:
	var id := tex.get_instance_id()
	if not _mirror_cache.has(id):
		var img := tex.get_image().duplicate() as Image
		img.flip_x()
		_mirror_cache[id] = ImageTexture.create_from_image(img)
	return _mirror_cache[id]


## `tex` with its top-edge outline pixels lightened to `rim`, so a dark fighter reads on the dark panel.
func _rimmed(tex: Texture2D, rim: Color) -> Texture2D:
	var key := "%d|%s" % [tex.get_instance_id(), rim.to_html()]
	if not _rim_cache.has(key):
		var img := tex.get_image()
		var out := img.duplicate() as Image
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.0 and (y == 0 or img.get_pixel(x, y - 1).a == 0.0):
					out.set_pixel(x, y, rim)
		_rim_cache[key] = ImageTexture.create_from_image(out)
	return _rim_cache[key]


## WU-553: the world figure's look (robe, hair, sash, accessories) of the NPC `id` fighting as the foe,
## or {} for a beast or a nameless foe.
static func person_look(id: String) -> Dictionary:
	if id == "" or GameState.npcs == null or GameState.data == null or not GameState.npcs.has(id):
		return {}
	return NPC_SCRIPT.look_of(id, FOE_ROBE)


## The generated pixel texture for a fighter without a mapped sprite; the walk frame alternates while lunging.
func _pixel_texture(who: int) -> Texture2D:
	var step := 0
	if absf(_offset[who]) > 0.5:
		step = 1 + int(Time.get_ticks_msec() / 80) % 2
	if who == 1 and _foe_beast:
		var pack := Sprites.beast_frame(Sprites.beast_sheet_for(_foe_id), step % 2)  # GFX-324
		if pack != null:
			return pack
		var fur := fur_for(_foe_id)
		return _rimmed(PixelFigure.beast_frame(fur, step % 2, beast_kind(_foe_id)), fur.lightened(RIM_LIGHTEN))
	var look := {"robe": FOE_ROBE, "sash": FOE_SASH}
	if who == 1 and person_look(_foe_id).size() > 0:
		look = person_look(_foe_id)
	if who == 0:
		look = {"robe": PlayerLook.ROGUE_ROBE, "sash": PlayerLook.SASH_COLORS["neutral"]}
		if GameState.player != null and GameState.data != null:
			look = PlayerLook.of(GameState.player, GameState.data)
	return _rimmed(PixelFigure.frame(look, "right", step), (look["robe"] as Color).lightened(RIM_LIGHTEN))


## How dark a fighter is drawn (0 = normal), for tests: 0 = player, 1 = foe.
func dark_of(who: int) -> float:
	return _dark[who]


## The loser's alpha, for tests: 0 = player, 1 = foe.
func alpha_of(who: int) -> float:
	return _alpha[who]


func _draw() -> void:
	_draw_ground()
	var base_y := size.y - FEET_INSET + _stage_offset().y
	var dx := _stage_offset().x
	for who in 2:
		var sh := shadow_rect(who)
		draw_set_transform(Vector2(sh.get_center().x, base_y), 0.0, Vector2(1.0, 0.28))
		var lying := is_fallen(who)
		draw_circle(Vector2.ZERO, sh.size.x / 2.0 * (1.0 if not lying else 0.9), Color(0, 0, 0, (0.5 if lying else 0.35) * _alpha[who]))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_fighter(0, Vector2(size.x * 0.25 + dx, base_y))
	_draw_fighter(1, Vector2(size.x * 0.75 + dx, base_y))
	for who in 2:
		_draw_fx(who)
	_draw_floaters(base_y, dx)
	for who in 2:
		if is_fallen(who):
			_draw_dust(_feet_of(who), who)
			var plate := defeated_tag_rect(who)
			var pc: Color = UIStyle.PANEL
			pc.a = 0.92
			draw_rect(plate, pc)
			var font := ThemeDB.fallback_font
			draw_string(font, Vector2(plate.position.x + 4.0, plate.end.y - 8.0), "Defeated", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, defeated_tag_color(who))


## WU-561: the ground shadow of fighter `who` as a rect (x = its extent): under the body where it stands, and
## under the lying body once defeated, so it never stays behind as an empty oval.
func shadow_rect(who: int) -> Rect2:
	var cx := size.x * (0.25 if who == 0 else 0.75) + _stage_offset().x + _offset[who]
	var by := size.y - FEET_INSET + _stage_offset().y
	if _beaten_kneel[who]:
		var k := kneel_rect(_body_size(who), Vector2(cx, by), _used_ratio(who))
		return Rect2(k.position.x, by - 2.0, k.size.x, 4.0)
	if is_fallen(who):
		var r := fallen_rect(_body_size(who), Vector2(cx, by), who == 1 and _foe_beast)
		return Rect2(r.position.x, by - 2.0, r.size.x, 4.0)  # GFX-209: ~70 % alpha, flatter, see _draw
	return Rect2(cx - 30.0, by - 2.0, 60.0, 4.0)


## The ground point of fighter `who` (0 player, 1 foe) as drawn, for the tag and tests.
func _feet_of(who: int) -> Vector2:
	return Vector2(size.x * (0.25 if who == 0 else 0.75) + _stage_offset().x + _offset[who], size.y - FEET_INSET + _stage_offset().y)


## The bounds of the lying body of fighter `who`.
func fallen_body_rect(who: int) -> Rect2:
	if _beaten_kneel[who]:
		return kneel_rect(_body_size(who), _feet_of(who), _used_ratio(who))
	return fallen_rect(_body_size(who), _feet_of(who), who == 1 and _foe_beast)


## WU-702: the "Defeated" tag's text colour: the loss colour when it is you who lies there, parchment for a beast or foe.
static func defeated_tag_color(who: int) -> Color:
	return UIStyle.CATEGORY_COLORS["danger"] if who == 0 else Color("e8d9b0")


## The "Defeated" plate: centred on the lying body, its bottom TAG_GAP above the body's top (WU-547).
func defeated_tag_rect(who: int) -> Rect2:
	var w := ThemeDB.fallback_font.get_string_size("Defeated", HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 8.0
	var body := fallen_body_rect(who)
	var x := clampf(body.get_center().x - w / 2.0, 0.0, maxf(0.0, size.x - w))
	return Rect2(x, maxf(2.0, body.position.y - TAG_GAP - 20.0), w, 20.0)


## WU-563: on the first frames of a beast's fall, a few specks of lightened ground drift up from under the body.
func _draw_dust(_feet: Vector2, who: int) -> void:
	if _dust_start < 0.0 or not (who == 1 and _foe_beast):
		return
	var t := clampf((Time.get_ticks_msec() / 1000.0 - _dust_start) / DUST_SECONDS, 0.0, 1.0)
	var body := fallen_body_rect(who)
	var col := Color(_ground_base().lightened(0.3), 0.6 * (1.0 - t))
	for i in DUST_SPECKS:
		var x := body.position.x + body.size.x * (0.1 + 0.8 * unit_hash("dust", i))
		var rise := 6.0 + 4.0 * unit_hash("dustr", i)
		draw_rect(Rect2(x, body.end.y - 3.0 - rise * t, 3.0, 3.0), col)


func _ground_base() -> Color:
	if season_look.has("ground"):
		return Color(season_look["ground"])
	var rid := GameState.current_region
	if GameState.data != null and GameState.data.regions.has(rid):
		return map_ground_color(GameState.data.regions[rid].get("map", {}))
	return Color("33402a")


## The axis-aligned bounds of a fallen fighter (GFX-036). `tex_size` is the standing body in
## drawn pixels, `feet` the ground point. WU-764: beast and person are both rotated 90 degrees
## about the body centre and dropped to the ground (`_beast` is kept for callers).
static func fallen_rect(tex_size: Vector2, feet: Vector2, _beast: bool) -> Rect2:
	return Rect2(feet.x - tex_size.y / 2.0, feet.y - tex_size.x, tex_size.y, tex_size.x)


## WU-705: the drawn pixels per texture pixel of a person (pure): `base` times FIGURE_SCALE if `tex_h` then fits above the feet, else `base`.
static func person_zoom(base: float, tex_h: float, stage_h: float = STAGE_HEIGHT) -> float:
	var room := stage_h - FEET_INSET - 8.0
	if tex_h * base * float(FIGURE_SCALE) <= room:
		return base * float(FIGURE_SCALE)
	return base


## GFX-326: the rows of `tex` that hold art (cached per texture); the full height when the image is unreadable.
static var _used_h_cache: Dictionary = {}
static func used_height(tex: Texture2D) -> float:
	var id := tex.get_instance_id()
	if _used_h_cache.has(id):
		return _used_h_cache[id]
	var h := float(tex.get_height())
	var img := tex.get_image()
	if img != null and not img.is_empty():
		var used := img.get_used_rect().size.y
		if used > 0:
			h = float(used)
	_used_h_cache[id] = h
	return h


## GFX-326: the integer zoom that draws `used_h` texture rows about `target_h` pixels tall, shrunk until `tex_h` rows fit under the stage top.
func _fit_zoom(target_h: float, used_h: float, tex_h: float) -> float:
	var stage_h := size.y if size.y > 0.0 else STAGE_HEIGHT
	var z := maxf(1.0, floorf(target_h / maxf(used_h, 1.0)))
	var room := stage_h - FEET_INSET - TOP_MARGIN
	while z > 1.0 and tex_h * z > room:
		z -= 1.0
	return z


## The zoom a fighter's texture is drawn at: pack people share PERSON_DRAW_H, pack beasts are sized from it (GFX-326),
## generated figures keep their old zooms.
func _zoom_of(who: int, tex: Texture2D, generated: bool) -> float:
	if who == 1 and _foe_beast:
		if generated and Sprites.beast_sheet_for(_foe_id).size() > 0:
			var sheet := Sprites.beast_sheet_for(_foe_id)
			var mult := _foe_zoom / BEAST_BASE_ZOOM
			var target := PERSON_DRAW_H * mult * float(sheet.get("height", BEAST_DEFAULT_HEIGHT))
			return _fit_zoom(target, used_height(tex), float(tex.get_height()))
		if generated:
			return clamp_to_headroom(_foe_zoom, float(tex.get_height()), size.y if size.y > 0.0 else STAGE_HEIGHT)
		return float(Sprites.scale()) * 2.0
	if generated:
		var z := person_zoom(3.0, float(tex.get_height()), size.y if size.y > 0.0 else STAGE_HEIGHT)
		return minf(z, _fit_zoom(PERSON_DRAW_H * 1.15, used_height(tex), float(tex.get_height())))  # GFX-482: never taller than a pack person x1.15
	return _fit_zoom(PERSON_DRAW_H, used_height(tex), float(tex.get_height()))


## GFX-477: `zoom` limited so a figure `tex_h` texture rows tall stays under the stage top (feet line minus a 6 px margin);
## width scales with it. A figure that already fits is unchanged.
static func clamp_to_headroom(zoom: float, tex_h: float, stage_h: float = STAGE_HEIGHT) -> float:
	var room := stage_h - FEET_INSET - 6.0
	if tex_h * zoom <= room:
		return zoom
	return maxf(room / maxf(tex_h, 1.0), 0.1)


## GFX-324: a pack beast frame is drawn as tall as the generated beast (BEAST_SIZE rows) it replaces would be.
static func pack_beast_zoom(generated_zoom: float, pack_h: float) -> float:
	return generated_zoom * float(PixelFigure.BEAST_SIZE.y) / maxf(pack_h, 1.0)


## The standing body size in drawn pixels (mapped sprite, generated texture, or the shape fallback).
func _body_size(who: int) -> Vector2:
	var tex: Texture2D = _foe_tex() if who == 1 else _player_tex()
	if tex == null:
		tex = _pixel_texture(who)
		return Vector2(tex.get_size()) * _zoom_of(who, tex, true)
	return Vector2(tex.get_size()) * _zoom_of(who, tex, false)


## The backdrop silhouette kind for a region id: pines, roofs, reeds, or the default hills.
static func silhouette_for(region_id: String) -> String:
	return String(SILHOUETTES.get(region_id, DEFAULT_SILHOUETTE))


## True when a real region is loaded, so the backdrop is drawn (false for sims).
func has_backdrop() -> bool:
	return GameState.data != null and GameState.data.regions.has(GameState.current_region)


## Sky gradient (top, horizon) for the season of the current day.
static func sky_colors(season: String) -> Array:
	return SKY_BY_SEASON.get(season.to_lower(), SKY_BY_SEASON["summer"])


## GFX-161: the ground season ("Spring"/"Autumn"/"Winter"/"Summer", "" in a no_snow region's winter) for today.
func backdrop_season(map: Dictionary) -> String:
	return GroundTiles.ground_season(Calendar.season_of(GameClock.total_days), map)


## GFX-161: how the backdrop layers change with the season: {far_lerp: share of the far ridge lerped toward the
## sky haze, snow_caps: draw pale caps on near pieces, ochre: share of hills lerped toward muted ochre}.
static func season_tint(season: String) -> Dictionary:
	match season:
		"Winter":
			return {"far_lerp": 0.35, "snow_caps": true, "ochre": 0.0}
		"Autumn":
			return {"far_lerp": 0.0, "snow_caps": false, "ochre": 0.25}
	return {"far_lerp": 0.0, "snow_caps": false, "ochre": 0.0}


## GFX-169: the grass colour of the fight/encounter ground per season: ochre-olive in autumn, fresher green in spring,
## snow-grey in winter, `base` otherwise.
static func season_grass(base: Color, season: String) -> Color:
	match season:
		"Autumn":
			return base.lerp(Color("8a7a3a"), 0.6)
		"Spring":
			return base.lerp(Color("55873a"), 0.3)  # GFX-450: the map's darker spring green, not lime
		"Winter":
			return base.lerp(Color("dfe7ee"), 0.7)
	return base


## GFX-451: the Qingshi fight ground pulled toward the map's grass (a darker, bluer green) in the green months.
static func village_ground(base: Color, season: String) -> Color:
	if season == "Winter":
		return base
	return base.lerp(Color("3f5a34"), 0.6 if season != "Autumn" else 0.3)


## GFX-169: seasonal specks on the fight ground as [{x, y, color}] (x in 0..width, y in 0..band): drifts of fallen
## leaves (red, orange, gold) in autumn, a few blossom specks in spring, nothing else. Seeded, so stable.
static func season_specks(season: String, rid: String, width: float, band: float) -> Array:
	var out: Array = []
	if season != "Autumn" and season != "Spring":
		return out
	var leaf_cols := [Color("b83c2a"), Color("d9702a"), Color("e0a83a"), Color("a8481f")]
	var blossom_cols := [Color("f0a0b8"), Color("f2d24b")]  # GFX-459: pale pink / yellow flecks, no pure white
	var n := int(width / 24.0) if season == "Autumn" else int(width / 60.0)
	for i in n:
		var cx := unit_hash(rid + season + "x", i) * width
		var cy := 6.0 + unit_hash(rid + season + "y", i) * maxf(band - 12.0, 1.0)
		var cluster := 3 if season == "Autumn" else 1
		for j in cluster:
			var pal: Array = leaf_cols if season == "Autumn" else blossom_cols
			out.append({"x": cx + unit_hash(rid + "dx", i * 7 + j) * 14.0 - 7.0, "y": cy + unit_hash(rid + "dy", i * 7 + j) * 6.0 - 3.0,
				"color": pal[int(unit_hash(rid + "c", i * 7 + j) * 0.999 * pal.size())]})
	return out


## True when today's weather (or the pinned screenshot weather) is rain or storm.
func is_raining() -> bool:
	if GameState.data == null:
		return WorldScript.pinned_weather == "rain" or WorldScript.pinned_weather == "storm"
	var weather := WorldScript.weather_today(GameState.data, GameState.current_region, GameClock.total_days)
	return weather == "rain" or weather == "storm"


## The upper half of a circle as a hill outline: starts and ends on `base_y`, never rises above `base_y - max_h`.
static func hill_arc(cx: float, base_y: float, r: float, max_h: float, steps: int = 16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in steps + 1:
		var a := PI * float(i) / float(steps)
		pts.append(Vector2(cx - cos(a) * r, base_y - minf(sin(a) * r, max_h)))
	return pts


func _draw_backdrop(map: Dictionary, rid: String) -> void:
	var top_h := size.y - GROUND_BAND
	var sky := sky_colors(Calendar.season_of(GameClock.total_days))
	if season_look.has("sky"):
		sky = [Color(String(season_look["sky"][0])), Color(String(season_look["sky"][1]))]
	var marsh := (look_kind if look_kind != "" else silhouette_for(rid)) == "reeds"
	var peaks := (look_kind if look_kind != "" else silhouette_for(rid)) == "peaks"
	if marsh and not season_look.has("sky") and Calendar.season_of(GameClock.total_days).to_lower() != "winter":
		sky = REEDS_SKY
	var bands := 12
	for i in bands:
		var c: Color = (sky[0] as Color).lerp(sky[1], float(i) / float(bands - 1))
		draw_rect(Rect2(0.0, top_h * i / bands, size.x, ceilf(top_h / bands) + 1.0), c)
	var haze: Color = sky[1]
	var col := Color(map.get("ground", "4d6b3c")).darkened(0.45).lerp(haze, HAZE)
	var kind := look_kind if look_kind != "" else silhouette_for(rid)
	var horizon := top_h
	var piece_kind := "pines" if kind == "peaks" else kind  # GFX-393: the peaks stage's few edge trees are pines
	if is_raining():
		draw_rect(Rect2(0.0, 0.0, size.x, top_h), Color(0.12, 0.14, 0.2, 0.55))
	elif marsh:  # GFX-388: overcast, no fair-weather clouds
		pass
	else:
		for c in cloud_shapes(rid, size.x, top_h):
			draw_set_transform(Vector2(c["x"], c["y"]), 0.0, Vector2(1.0, 0.3))
			draw_circle(Vector2.ZERO, c["r"], Color(1, 1, 1, 0.15))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var gseason := backdrop_season(map)
	if season_look.has("ground"):
		gseason = ""
	var tint := season_tint(gseason)
	var snow := Color("eef2f5")
	var far := far_color(map_ground_color(map), sky)
	far = far.lerp(haze, float(tint["far_lerp"]))
	if marsh:  # GFX-388: the hills are lost in the mist
		far = far.lerp(haze, 0.7)
	col = col.darkened(0.2)  # the near layer sits darker than the ridge
	var layers := backdrop_layers(rid, size.x, look_kind)
	var crags := rid in PEAK_REGIONS
	if peaks:  # GFX-393: two hazed layers of steep peaks and a cloud band instead of the rounded hills
		_draw_peaks_far(rid, horizon, top_h, far, haze, gseason, tint)
	for s in [] if kind == "street" or peaks else layers["far"]:  # GFX-390: a town street has no hills behind it
		var fr := 60.0 + float(s["h"]) * 0.6
		var fh := minf(float(s["h"]) + 14.0, top_h * 0.45)
		if crags:  # jagged crag line instead of rounded hills
			var cx: float = s["x"]
			draw_colored_polygon(PackedVector2Array([Vector2(cx - fr, horizon), Vector2(cx - fr * 0.3, horizon - fh * 0.7),
				Vector2(cx - fr * 0.1, horizon - fh * 0.55), Vector2(cx + fr * 0.05, horizon - fh), Vector2(cx + fr * 0.4, horizon - fh * 0.5),
				Vector2(cx + fr, horizon)]), far)
		else:  # GFX-157: a ridge line of 2-3 overlapping arcs, not one dome
			var cx2: float = s["x"]
			draw_colored_polygon(hill_arc(cx2 - fr * 0.55, horizon, fr * 0.7, fh * 0.7), far.darkened(0.06))
			draw_colored_polygon(hill_arc(cx2 + fr * 0.6, horizon, fr * 0.6, fh * 0.55), far.darkened(0.06))
			draw_colored_polygon(hill_arc(cx2, horizon, fr, fh), far)
	if marsh:  # GFX-388: a mist band lying on the horizon
		draw_rect(Rect2(0.0, horizon - 26.0, size.x, 26.0), REEDS_MIST)
	if kind == "roofs":  # GFX-382: a low hedge along the horizon ties the far houses to the ground
		var hedge := col.darkened(0.1).lerp(Color("3d5a34"), 0.5)
		if gseason == "Autumn":  # GFX-399: an ochre hedge in autumn, a snow line in winter
			hedge = hedge.lerp(Color("a88a52"), 0.5)
		draw_rect(Rect2(0.0, horizon - FAR_ROOF_RAISE, size.x, FAR_ROOF_RAISE - 5.0), haze.lerp(col, 0.35))  # GFX-468: a soft haze strip under the raised house row
		draw_rect(Rect2(0.0, horizon - 5.0, size.x, 5.0), hedge)
		if snow_caps_hedge(gseason):
			draw_rect(Rect2(0.0, horizon - 6.0, size.x, 2.0), snow)
	if kind == "pines":  # GFX-455: a dark grass line along the horizon, so no sky shows between trunks
		draw_rect(Rect2(0.0, horizon - 4.0, size.x, 4.0), col.darkened(0.1))
		draw_rect(Rect2(0.0, horizon - woods_shade_h(horizon), size.x, woods_shade_h(horizon)), col.lerp(Color("1b2a1a"), 0.75))  # GFX-458: shade between the trunks, no sky slits
	if kind == "street":
		_draw_street_far(layers["near"], horizon, haze, col)
	var piece_i := -1
	var near_pieces: Array = layers["near"]
	if piece_kind == "pines":  # the darker front row draws last
		near_pieces = near_pieces.filter(func(q): return not q.get("dark", false)) + near_pieces.filter(func(q): return q.get("dark", false))
	var snow_caps: bool = tint["snow_caps"]
	if kind == "roofs":  # GFX-399: the village is laid out in the free gaps, not filtered from a random row
		near_pieces = []
		for slot in far_roof_slots(size.x):
			near_pieces.append({"x": slot["x"], "w": slot["w"], "h": slot["h"], "alt": slot.get("alt", false), "scale": slot.get("scale", 1.0)})
	if kind == "roofs":  # GFX-454: broadleaf trees stand between the clusters, behind the houses
		for tr in far_tree_slots(size.x):
			var tkey := pack_piece_key("pines", {"broad": true}, gseason)
			if tkey == "":
				continue
			var ttex := Sprites.texture(tkey)
			var src := opaque_rows(ttex)
			var tz := minf(float(tr["zoom"]), (horizon - 8.0) / maxf(1.0, src.size.y))
			var ttw := ttex.get_width() * tz
			var tth := src.size.y * tz
			var base_y := horizon - 1.0  # GFX-456: the trunk meets the horizon line, no roots in the sky
			var tmod := Color.WHITE.lerp(haze, ROOF_HAZE * 0.6)
			var crown_h := maxf(1.0, src.size.y - FAR_TREE_FLARE_ROWS)  # GFX-460: the tile's wide root/soil rows are cut; a thin trunk stands in
			draw_texture_rect_region(ttex, Rect2(float(tr["x"]) - ttw * 0.5, base_y - tth, ttw, crown_h * tz), Rect2(src.position.x, src.position.y, src.size.x, crown_h), tmod)
			var trunk_src := Rect2(12.0, src.end.y - 2.0, 6.0, 2.0)
			var trunk_w := 6.0 * tz * 0.8
			draw_texture_rect_region(ttex, Rect2(float(tr["x"]) - trunk_w * 0.5, base_y - FAR_TREE_FLARE_ROWS * tz, trunk_w, FAR_TREE_FLARE_ROWS * tz), trunk_src, tmod)
	for s in [] if kind == "street" else near_pieces:
		piece_i += 1
		var x: float = s["x"]
		var w: float = s["w"]
		var h: float = s["h"]
		if kind == "roofs" and (x + w + 12.0 > size.x or not roof_piece_clear(x, w, size.x)):
			continue  # GFX-382: nothing of the village stands in a fighter's column
		if kind == "roofs" and s.get("lantern", false):
			_draw_far_lantern(x + w * 0.5, horizon, haze)
			continue
		if _draw_pack_piece(piece_kind, s, x, w, h, horizon, haze, gseason):
			continue
		match piece_kind:
			"pines":  # GFX-157: stacked tiers on a trunk; the dark row stands in front
				var c := col.darkened(0.18) if s.get("dark", false) else col
				var base_y := horizon
				if s.get("back", false):
					c = col.lerp(haze, 0.3)
					base_y = horizon - 5.0
				if s.get("broad", false):  # a round broadleaf crown on a trunk
					var cr := w * 0.3
					draw_rect(Rect2(x - 1.5, base_y - 10.0, 3.0, 10.0), c.darkened(0.3))
					if gseason == "Autumn":  # turning leaves: a gold-orange crown
						c = c.lerp(Color("b8662a") if piece_i % 2 == 0 else Color("c89a34"), 0.7)
					draw_circle(Vector2(x, base_y - 10.0 - cr * 0.6), cr, c.lightened(0.04))
					draw_circle(Vector2(x - cr * 0.7, base_y - 10.0), cr * 0.75, c)
					draw_circle(Vector2(x + cr * 0.7, base_y - 10.0), cr * 0.75, c)
					if snow_caps:
						draw_rect(Rect2(x - cr * 0.6, base_y - 10.0 - cr * 1.6, cr * 1.2, 2.0), snow)
					continue
				var tiers: int = s.get("tiers", 2)
				if gseason == "Autumn" and tiers > 1 and piece_i % 3 == 0:
					tiers -= 1  # thinned, bare-ish top
				var th := h / float(tiers)
				for t in tiers:
					var ty := base_y - 6.0 - th * 0.55 * t
					var tw := w * (0.5 + 0.5 * float(t + 1) / float(tiers)) * 0.5
					var tw2 := w * (0.5 + 0.5 * float(tiers - t) / float(tiers)) * 0.5
					draw_colored_polygon(PackedVector2Array([Vector2(x - tw2, ty), Vector2(x, ty - th * 1.1), Vector2(x + tw2, ty)]), c)
					if snow_caps:  # a pale band on the top of each tier
						draw_colored_polygon(PackedVector2Array([Vector2(x - tw2 * 0.45, ty - th * 0.6), Vector2(x, ty - th * 1.1), Vector2(x + tw2 * 0.45, ty - th * 0.6)]), snow)
				draw_rect(Rect2(x - 1.0, base_y - 8.0, 2.0, 8.0), c.darkened(0.3))  # trunk
			"roofs":
				var wall := 12.0 + h * 0.2
				draw_rect(Rect2(x, horizon - wall, w, wall), col.lightened(0.14))  # lit wall
				var roof_h := h * 0.45
				var rows := int(roof_h / PIXEL)
				for row in rows:  # a trapezoid whose bottom row flares into upturned eaves
					var inset := float(row) * (w * 0.5 / maxf(rows, 1)) * 0.8
					draw_rect(Rect2(x - 6.0 + inset, horizon - wall - (row + 1) * PIXEL, w + 12.0 - inset * 2.0, PIXEL), col.darkened(0.3 if row == 0 else 0.12))  # darker eave band
				draw_rect(Rect2(x - 9.0, horizon - wall - PIXEL - 3.0, 5.0, 3.0), col)
				draw_rect(Rect2(x + w + 4.0, horizon - wall - PIXEL - 3.0, 5.0, 3.0), col)
				if snow_caps:  # a pale strip along the ridge and the eaves
					draw_rect(Rect2(x - 2.0, horizon - wall - rows * PIXEL - 2.0, w + 4.0, 3.0), snow)
					draw_rect(Rect2(x - 6.0, horizon - wall - PIXEL, w + 12.0, 2.0), snow)
				if piece_i == 2:  # one taller two-tier roof
					draw_rect(Rect2(x + w * 0.2, horizon - wall - rows * PIXEL - 10.0, w * 0.6, 10.0), col.darkened(0.1))
					draw_rect(Rect2(x + w * 0.1, horizon - wall - rows * PIXEL - 14.0, w * 0.8, PIXEL), col)
					draw_rect(Rect2(x + w * 0.1 - 4.0, horizon - wall - rows * PIXEL - 17.0, 5.0, 3.0), col)
					draw_rect(Rect2(x + w * 0.9 - 1.0, horizon - wall - rows * PIXEL - 17.0, 5.0, 3.0), col)
				if s.get("lantern", false):
					draw_rect(Rect2(x + w + 8.0, horizon - 34.0, 2.0, 34.0), col)
					draw_rect(Rect2(x + w + 5.0, horizon - 28.0, 8.0, 10.0), Color("e0a040").lerp(haze, 0.3))
			"cave":  # WU-501: a rounded hill with a dark mouth
				draw_colored_polygon(hill_arc(x, horizon, w, h), col)
				draw_colored_polygon(hill_arc(x, horizon, w * 0.3, h * 0.45), Color(0.05, 0.04, 0.06))
			"ruins":  # broken wall stubs with a gap in the top
				draw_rect(Rect2(x, horizon - h * 0.6, w, h * 0.6), col.darkened(0.1))
				draw_rect(Rect2(x, horizon - h * 0.6 - PIXEL, w * 0.35, PIXEL), col)
				draw_rect(Rect2(x + w * 0.65, horizon - h * 0.6 - 2.0 * PIXEL, w * 0.35, 2.0 * PIXEL), col)
				draw_rect(Rect2(x + w * 0.4, horizon - h * 0.25, w * 0.2, h * 0.25), col.darkened(0.5))
			"crags":  # jagged rock
				draw_colored_polygon(PackedVector2Array([Vector2(x - w * 0.5, horizon), Vector2(x - w * 0.2, horizon - h * 0.8),
					Vector2(x, horizon - h * 0.5), Vector2(x + w * 0.2, horizon - h), Vector2(x + w * 0.5, horizon)]), col)
				if snow_caps:
					draw_colored_polygon(PackedVector2Array([Vector2(x - w * 0.27, horizon - h * 0.64), Vector2(x - w * 0.2, horizon - h * 0.8),
						Vector2(x, horizon - h * 0.5), Vector2(x + w * 0.2, horizon - h), Vector2(x + w * 0.27, horizon - h * 0.7), Vector2(x, horizon - h * 0.62)]), snow)
			"river":  # WU-552: the far bank, a low grassy rise with the odd round tree
				draw_rect(Rect2(x, horizon - 8.0, w, 8.0), col.lerp(Color("5f7a40"), 0.4))
				if piece_i % 3 == 0:
					draw_rect(Rect2(x + w * 0.5 - 1.0, horizon - 20.0, 3.0, 14.0), col.darkened(0.3))
					draw_circle(Vector2(x + w * 0.5, horizon - 24.0), 9.0, col.lerp(Color("4a6a38"), 0.5))
			"reeds":
				draw_rect(Rect2(x, horizon - h, 2.0, h), col)
				if s.get("tuft", false):  # cattail head
					draw_rect(Rect2(x - 1.0, horizon - h - 6.0, 4.0, 8.0), col.darkened(0.25))
				if s.get("tuft", false):
					draw_rect(Rect2(x - 4.0, horizon - 14.0, 14.0, 14.0), col.lightened(0.15))
			_:
				var hc := col.lerp(Color("a88a52"), float(tint["ochre"]))
				draw_colored_polygon(hill_arc(x, horizon, w, h), hc)
				if snow_caps:  # a pale cap on the top ~20% of the dome
					var arc := hill_arc(x, horizon, w, h)
					var cap := PackedVector2Array()
					for pt in arc:
						if pt.y < horizon - h * 0.8:
							cap.append(pt)
					if cap.size() >= 3:
						draw_colored_polygon(cap, snow)


const HAZE := 0.45
## GFX-339: pack-art zoom of backdrop silhouette pieces (integer, so pixels stay square).
const BACKDROP_ZOOM := 2
## GFX-339: how far a pack backdrop piece is tinted toward the sky haze for distance.
const BACKDROP_HAZE := 0.3
## GFX-382: a far village is hazed more than other pack pieces, and its tallest roof is at most this share of a fighter's height.
const ROOF_HAZE := 0.55
const ROOF_MAX_SHARE := 0.45
const PEAK_REGIONS := ["azure_peak", "myriad_peaks_ridge"]
## Foreground prop kinds on the ground strip by backdrop kind (GFX-107).
const PROP_KINDS := {"roofs": ["fence", "lantern"], "pines": ["ferns", "ferns"], "reeds": ["deadtree"], "hills": ["rocks", "rocks"],
	"street": ["awning", "lantern", "crate", "barrel"], "peaks": ["rocks", "rocks"], "cave": ["rocks", "pool"], "ruins": ["rocks", "fence"], "crags": ["rocks", "rocks"], "river": ["pool", "rocks"]}
## GFX-182: leaf-litter colour of a woods floor by ground season ("" = no snow, read as summer).
const LITTER_COLORS := {"Spring": "7a9a48", "Summer": "5f7a34", "Autumn": "b8662a", "Winter": "8a7a5a", "": "5f7a34"}
## Fractions of the stage width where a prop centre may sit: clear of the fighters' feet (15-30% and 70-85%, plus margin).
const PROP_ZONES := [[0.04, 0.12], [0.33, 0.67], [0.88, 0.96]]
const PIXEL := 4.0
## GFX-459: a prop on a short strip keeps this many px under the frame's top edge.
const STRIP_TOP_MARGIN := 6.0
## GFX-390: the market street: tallest far roof/pagoda tip (under ROOF_MAX_SHARE of a fighter), flagstone seams and the lantern string.
const STREET_ROOF_H := ROOF_MAX_SHARE * PERSON_DRAW_H - 2.0
const STREET_SEAM_ROW := 24.0
const STREET_LANTERNS := 4
## GFX-393: the peaks stage: the far ridge stays under this share of the sky band, the near one under PEAKS_NEAR_SHARE.
const PEAKS_FAR_SHARE := 0.55
const PEAKS_NEAR_SHARE := 0.4
const PEAKS_MIST := Color(0.85, 0.89, 0.92, 0.35)
## GFX-388: the marsh stage: a low grey-green overcast sky (top, horizon), a mist band, murky water patches and edge-only dead trees.
const REEDS_SKY := [Color("6f7d74"), Color("a3ae9f")]
const REEDS_MIST := Color(0.78, 0.83, 0.76, 0.5)
const REEDS_WATER := Color("2f4a44")
## Fractions of the stage width where marsh water may lie: between the fighter columns and near the stage edges.
const POOL_ZONES := [[0.33, 0.66], [0.04, 0.11], [0.89, 0.96]]


## The distant ridge colour (GFX-157): the ground hue, darkened, one haze lerp, and always at least
## 0.12 apart in value from the sky's horizon colour so it never melts into the sky.
static func far_color(ground: Color, sky: Array) -> Color:
	var haze: Color = sky[1]
	var far := ground.darkened(0.35).lerp(haze, 0.45)
	var guard := 0
	while absf(far.v - haze.v) < 0.12 and guard < 20:
		far = far.darkened(0.08) if far.v <= haze.v else far.lightened(0.08)
		guard += 1
	return far


static func map_ground_color(map: Dictionary) -> Color:
	return Color(map.get("ground", "4d6b3c"))


## A stable 0..1 value from a string seed and index (no rng: the same region always draws the same).
static func unit_hash(seed_text: String, k: int) -> float:
	var x: int = hash(seed_text + ":" + str(k))
	x = (x ^ (x >> 30)) * -4658895280553007687  # splitmix64 finaliser: neighbouring indices disperse (GFX-165)
	x = (x ^ (x >> 27)) * -7723592293110705685
	x = x ^ (x >> 31)
	return float((x >> 3) % 1000) / 999.0


## The backdrop silhouette pieces for a region (GFX-036): irregular widths, heights and gaps,
## varied per region id, identical on every call. Each piece is {x, w, h} (+ extras per kind).
static func silhouette_shapes(rid: String, kind: String, width: float) -> Array:
	var out: Array = []
	var x := 6.0 + unit_hash(rid, 999) * 30.0
	var k := 0
	while x < width and k < 80:
		var r1 := unit_hash(rid, k * 3)
		var r2 := unit_hash(rid, k * 3 + 1)
		var r3 := unit_hash(rid, k * 3 + 2)
		var piece := {"x": x}
		var step := 0.0
		match kind:
			"pines":
				piece["w"] = 34.0 * (0.7 + r1 * 0.6)
				piece["h"] = 50.0 * (0.5 + r2 * 1.0)
				if unit_hash(str(k) + rid, 802) < 0.2:  # GFX-161: about 1 in 5 is a broadleaf crown
					piece["broad"] = true
				piece["tiers"] = 2 + int(unit_hash(rid, k * 3 + 400) * 1.99)
				piece["dark"] = unit_hash(rid, k * 3 + 401) < 0.25
				if piece["dark"]:
					piece["h"] = float(piece["h"]) * 0.75
				step = 22.0 + r3 * 34.0
				if unit_hash(str(k) + rid, 903) < 0.25:  # a clearing: no front piece here
					x += step
					k += 1
					continue
			"roofs":
				piece["w"] = 62.0 * (0.7 + r1 * 0.6)
				piece["h"] = 60.0 * (0.6 + r2 * 0.6)
				piece["lantern"] = k == 1
				step = piece["w"] + 10.0 + r3 * 70.0
			"street":  # GFX-390: a low city wall's roofs; every 4th is a pagoda tip. h is the whole height, under the roof share
				piece["w"] = 30.0 * (0.8 + r1 * 0.6)
				piece["h"] = STREET_ROOF_H * (0.5 + r2 * 0.3)
				piece["pagoda"] = k % 4 == 1
				if piece["pagoda"]:
					piece["h"] = STREET_ROOF_H
				step = piece["w"] + 14.0 + r3 * 50.0
			"reeds":
				piece["w"] = 2.0
				piece["h"] = 28.0 * (0.6 + r2 * 0.6)
				piece["tuft"] = k % 4 == 0
				step = 7.0 + r3 * 9.0
			_:
				piece["w"] = 70.0 * (0.7 + r1 * 0.6)
				piece["h"] = 40.0 * (0.6 + r2 * 0.6)
				step = size_hills_step(r3)
		out.append(piece)
		x += step
		k += 1
	if kind == "hills":  # GFX-464: rocks of two or three sizes
		var scales := hills_rock_scales(rid, out.size())
		for i in out.size():
			(out[i] as Dictionary)["scale"] = scales[i]
	if kind == "pines":  # GFX-161: a hazy back row behind the front row
		var bx := 14.0 + unit_hash(rid, 998) * 20.0
		var bk := 0
		while bx < width and bk < 40:
			out.append({"x": bx, "w": 30.0 * (0.8 + unit_hash(rid, 600 + bk) * 0.5), "h": 50.0 * (0.55 + unit_hash(rid, 640 + bk) * 0.2),
				"tiers": 2, "back": true})
			bx += 26.0 + unit_hash(rid, 680 + bk) * 30.0
			bk += 1
		out.sort_custom(func(a, b): return a.get("back", false) and not b.get("back", false))
	return out


## GFX-399: a drawn far roof's width (the pack house at its capped zoom) and the free x gaps of a stage of `width`
## (clear of the fighter columns and the stage edges).
const FAR_ROOF_W := 52.0  # GFX-456: houses drawn at twice the old zoom, so a house reads as a house
const FAR_ROOF_BOOST := 2.0
const FAR_ROOF_GAP := 14.0
const FAR_TREE_FLARE_ROWS := 6.0  # GFX-460: bottom rows of the broadleaf tile replaced by a trunk (flare no wider than ~1.3x trunk)
const FAR_TREE_ZOOM := 2.0  # GFX-454: broadleaf trees between the far house clusters
const FAR_ROOF_SMALL := 0.75  # GFX-451: the farther houses' scale


static func snow_caps_hedge(season: String) -> bool:
	return bool(season_tint(season)["snow_caps"])


## GFX-399: where the far village's roofs stand: [{x (left edge), w, h}], packed into the free gaps (0-12%, 33-67%, 88-100%
## of the width) with seeded jitter, so 3-5 show at a dialog's stage width. Never overlaps a fighter column.
static func far_roof_slots(width: float) -> Array:
	var out: Array = []
	var gaps := [[6.0, width * 0.12 - 4.0], [width * 0.33 + 4.0, width * 0.67 - 4.0], [width * 0.88 + 4.0, width - 12.0]]
	var k := 0
	for g in gaps:
		var lo: float = g[0]
		var hi: float = g[1]
		# GFX-451: clusters of 2-3 houses (a near-ish big one, a farther small one) with a wider gap between clusters
		var x := lo + unit_hash("far_cluster_start", k) * 4.0
		var in_cluster := 0
		var cluster_size := 2 + int(unit_hash("far_cluster", k) * 2.0)
		while true:
			var far := k % 2 == 1
			var scale := FAR_ROOF_SMALL if far else 1.0
			var w := FAR_ROOF_W * scale
			if x + w > hi:
				break
			var h := 60.0 * (0.6 + unit_hash("far_roofs_h", k) * 0.5) * scale
			if roof_piece_clear(x, w, width):
				out.append({"x": x, "w": w, "h": h, "alt": k % 3 == 1, "scale": scale})  # GFX-421: every third roof is the red-tiled hall
			in_cluster += 1
			x += w + 2.0 + unit_hash("far_roofs_gap", k) * 4.0
			if in_cluster >= cluster_size:
				in_cluster = 0
				cluster_size = 2 + int(unit_hash("far_cluster", k + 50) * 2.0)
				x += FAR_ROOF_GAP + 10.0 + unit_hash("far_cluster_gap", k) * 12.0
			k += 1
	return out


## GFX-454: where the far village's broadleaf trees stand: [{x (centre), zoom}], one in each gap between two house
## clusters (drawn behind the houses), taller than any house so the horizon reads as distance. Clear of the fighters' columns.
static func far_tree_slots(width: float) -> Array:
	var out: Array = []
	var slots := far_roof_slots(width)
	var tex := Sprites.texture("backdrop_pines_broad_summer")
	var tw := float(tex.get_width()) * FAR_TREE_ZOOM if tex != null else 64.0
	for i in slots.size() - 1:
		var a: Dictionary = slots[i]
		var b: Dictionary = slots[i + 1]
		var a_end := float(a["x"]) + float(a["w"])
		if float(b["x"]) - a_end < FAR_ROOF_GAP:
			continue  # same cluster
		var cx := (a_end + float(b["x"])) * 0.5
		if roof_piece_clear(cx - tw * 0.5, tw, width) and cx + tw * 0.5 < width - 4.0:
			out.append({"x": cx, "zoom": FAR_TREE_ZOOM})
	return out


## GFX-454: the village stage's near layer: dark grass tufts (x, y in the band) and a short fence run
## {x0, x1, y} along the bottom edge. Everything stays out of both fighters' columns (and so clear of the "Defeated" tag).
static func village_near_layer(rid: String, width: float) -> Dictionary:
	var tufts: Array = []
	for i in 12:
		var x := 6.0 + unit_hash(rid + "vn", i) * (width - 16.0)
		if not roof_piece_clear(x - 4.0, 12.0, width):
			continue
		tufts.append({"x": x, "y": GROUND_BAND - 14.0 + unit_hash(rid + "vn", i + 40) * 8.0})
	var fence := {}
	var span := 56.0
	for fx in [width * 0.02, width * 0.9 - span * 0.0]:
		if roof_piece_clear(float(fx), span, width) and float(fx) + span < width - 2.0:
			fence = {"x0": float(fx), "x1": float(fx) + span, "y": GROUND_BAND - 6.0}
			break
	return {"tufts": tufts, "fence": fence}


## GFX-382: the zoom of a far village piece: 1 when it is already short enough, else halved until its
## height is at most ROOF_MAX_SHARE of a fighter's drawn height (PERSON_DRAW_H).
static func roof_zoom(tex_h: float) -> float:
	var z := 1.0
	while tex_h * z > ROOF_MAX_SHARE * PERSON_DRAW_H and z > 0.1:
		z *= 0.5
	return z


## GFX-421/428: the far village's zoom: three quarters of the fighter-height-capped zoom, so a house reads as distant.
static func far_roof_zoom(tex_h: float) -> float:
	return roof_zoom(tex_h) * 0.75


## GFX-468: the far houses stand this many px above the horizon line (a raised band behind the hedge), so they read as far.
const FAR_ROOF_RAISE := 11.0

## GFX-421: the y of the far village's base line: on the hill line, a few px above the hedge.
static func far_roof_base(horizon: float) -> float:
	return horizon - FAR_ROOF_RAISE


## GFX-382: true when a roof piece (left edge x, width w) stands clear of both fighters' columns (15-30% and 70-85%
## of the stage width, plus a margin) and leaves the stage edge room.
static func roof_piece_clear(x: float, w: float, width: float) -> bool:
	for zone in [[0.12, 0.33], [0.67, 0.88]]:
		if x < width * float(zone[1]) and x + w > width * float(zone[0]):
			return false
	return true


## GFX-389: the drawn width of a fence prop (pack texture at its prop zoom; the flat fallback is 24 px).
static func fence_span() -> float:
	return 24.0  # GFX-399: the fence is drawn flat (see pack_prop_key)


## GFX-389: the zoom a backdrop prop is drawn at: fences and awnings stay under ROOF_MAX_SHARE of a fighter like roofs.
static func prop_zoom(kind: String, tex_h: float, capped: bool = false) -> float:
	if kind == "fence" or kind == "awning" or kind == "rocks" and capped:
		return roof_zoom(tex_h)
	return float(BACKDROP_ZOOM)


## GFX-453: the y a prop of height `h` stands on (nominally `y + 4`): dropped lower so its top stays inside the frame
## (never lower than 4 px above the frame's bottom). Pure.
static func prop_base_y(y: float, h: float, frame_h: float, margin: float = 2.0) -> float:
	var base := y + 4.0
	if base - h < margin:
		base = minf(margin + h, frame_h - 4.0)
	return base


## GFX-389: moves a piece centred at cx (span w) to the nearest spot that clears both fighter columns.
static func fence_clear_x(cx: float, w: float, width: float) -> float:
	if roof_piece_clear(cx - w * 0.5, w, width):
		return cx
	var best := width * 0.5
	for c in [0.5, 0.06, 0.94]:
		var x := width * float(c)
		if roof_piece_clear(x - w * 0.5, w, width) and absf(x - cx) < absf(best - cx):
			best = x
	return best


## GFX-390: the market's far layer: a hazed city wall, small tiled roofs and pagoda tips behind it (none in a fighter's
## column, none over STREET_ROOF_H) and a string of hanging lanterns above.
func _draw_street_far(pieces: Array, horizon: float, haze: Color, col: Color) -> void:
	var wall := col.lerp(haze, 0.35)
	var roof := col.darkened(0.25).lerp(haze, 0.4)
	draw_rect(Rect2(0.0, horizon - 8.0, size.x, 8.0), wall)
	draw_rect(Rect2(0.0, horizon - 9.0, size.x, 1.0), wall.lightened(0.15))
	for s in pieces:
		var x: float = s["x"]
		var w: float = s["w"]
		var h: float = s["h"]
		if x + w + 6.0 > size.x or not roof_piece_clear(x, w, size.x):
			continue
		var base := horizon - 8.0
		draw_rect(Rect2(x, base - h * 0.4, w, h * 0.4), wall.lightened(0.05))
		var rows := maxi(int((h * 0.6) / PIXEL), 1)
		for row in rows:
			var inset := float(row) * (w * 0.5 / float(rows)) * 0.7
			draw_rect(Rect2(x - 3.0 + inset, base - h * 0.4 - float(row + 1) * PIXEL, w + 6.0 - inset * 2.0, PIXEL), roof if row > 0 else roof.darkened(0.15))
		if s.get("pagoda", false):
			draw_rect(Rect2(x + w * 0.5 - 1.0, base - h, 2.0, 3.0), roof.darkened(0.2))
	var y0 := horizon - 34.0
	var x0 := size.x * 0.04
	var x1 := size.x * 0.96
	var prev := Vector2(x0, y0)
	for i in 17:  # a sagging cord
		var t := float(i) / 16.0
		var pt := Vector2(lerpf(x0, x1, t), y0 + sin(t * PI) * 8.0)
		draw_line(prev, pt, wall.darkened(0.3), 1.0)
		prev = pt
	for i in STREET_LANTERNS:
		var t2 := (float(i) + 0.5) / float(STREET_LANTERNS)
		var lp := Vector2(lerpf(x0, x1, t2), y0 + sin(t2 * PI) * 8.0)
		draw_rect(Rect2(lp.x - 3.0, lp.y, 6.0, 7.0), Color("d8603c").lerp(haze, 0.25))
		draw_rect(Rect2(lp.x - 1.0, lp.y + 2.0, 2.0, 3.0), Color("f0c060"))


## GFX-382: a thin hazed lantern post on the horizon (the village's lantern piece is a post, not a house).
func _draw_far_lantern(cx: float, horizon: float, haze: Color) -> void:
	var c := Color("6b4a2e").lerp(haze, 0.5)
	draw_rect(Rect2(cx - 1.0, horizon - 22.0, 2.0, 22.0), c)
	draw_rect(Rect2(cx - 3.0, horizon - 22.0, 6.0, 7.0), Color("e0a040").lerp(haze, 0.4))


## The layered backdrop for a region (GFX-107): {far: ridge pieces, near: silhouette pieces, props: [{kind, x, y}]}.
## Deterministic per region id; no prop centre lies inside a fighter's foot zone.
static func backdrop_layers(rid: String, width: float, kind_override: String = "") -> Dictionary:
	var kind := kind_override if kind_override != "" else silhouette_for(rid)
	var kinds: Array = PROP_KINDS.get(kind, PROP_KINDS["hills"])
	if kind_override == "" and rid in PEAK_REGIONS:
		kinds = ["rocks", "rocks"]
	var props: Array = []
	var count := 2 + int(unit_hash(rid, 700) * 2.99)
	if kind == "reeds":  # GFX-388: dead trees only at the stage edges, never mid-stage
		kinds = ["deadtree"]
		count = 2
	if kind == "street":  # GFX-390: stalls' awnings and lanterns only at the edges
		count = 4
	for i in count:
		var zone: Array = PROP_ZONES[i % PROP_ZONES.size()]
		if kind == "reeds" or kind == "street":
			zone = PROP_ZONES[0] if i % 2 == 0 else PROP_ZONES[2]
		var t := unit_hash(rid, 710 + i)
		var pk: String = kinds[i % kinds.size()]
		var px := width * lerpf(float(zone[0]), float(zone[1]), t)
		if pk == "fence":  # GFX-389: a fence piece is wide, so its whole span stays out of the fighter columns
			px = fence_clear_x(px, fence_span(), width)
		props.append({"kind": pk, "x": px, "y": 8.0 + unit_hash(rid, 720 + i) * 18.0})
	var near_seed := rid + kind_override if kind_override != "" else rid
	var near: Array = silhouette_shapes(near_seed, "pines" if kind == "peaks" else kind, width)
	if kind == "peaks":  # GFX-393: pines only at the stage edges, never in a fighter's column
		near = near.filter(func(q): return roof_piece_clear(float(q["x"]) - float(q["w"]) * 0.5, float(q["w"]), width))
	return {"far": silhouette_shapes(rid + "_far", "hills", width), "near": near, "props": props,
		"pools": marsh_pools(rid, width) if kind == "reeds" else []}


## GFX-393: the peaks stage's two ridge layers (far first), each a list of {x, w, h} peaks; h is the peak height above
## the horizon in px, under PEAKS_FAR_SHARE (far) / PEAKS_NEAR_SHARE (near) of `sky_h`, so no ridge reaches a fighter's head
## row. Deterministic per region.
static func peak_layers(rid: String, width: float, sky_h: float = STAGE_HEIGHT - GROUND_BAND) -> Array:
	var out: Array = []
	for li in 2:
		var cap := sky_h * (PEAKS_FAR_SHARE if li == 0 else PEAKS_NEAR_SHARE)
		var peaks: Array = []
		var x := -10.0 + unit_hash(rid, 800 + li) * 30.0
		var k := 0
		while x < width + 20.0 and k < 60:
			var w := (70.0 + unit_hash(rid, 810 + li * 100 + k) * 60.0) * (1.0 - 0.25 * li)
			var h := cap * (0.55 + unit_hash(rid, 820 + li * 100 + k) * 0.45)
			peaks.append({"x": x + w * 0.5, "w": w, "h": h})
			x += w * (0.55 + unit_hash(rid, 830 + li * 100 + k) * 0.3)
			k += 1
		out.append(peaks)
	return out


## GFX-393: a cloud band: {x, y (0..1 down the sky), w} soft bars lying across the peaks' feet. Deterministic.
static func peak_clouds(rid: String, width: float) -> Array:
	var out: Array = []
	for i in 3:
		out.append({"x": width * (0.1 + 0.8 * unit_hash(rid, 840 + i)), "y": 0.55 + unit_hash(rid, 845 + i) * 0.2, "w": width * (0.25 + unit_hash(rid, 850 + i) * 0.2)})
	return out


## GFX-393: mist wisps low on the floor: {x, y (0..1 down the ground band), w}. Deterministic.
static func peak_wisps(rid: String, width: float) -> Array:
	var out: Array = []
	for i in 4:
		out.append({"x": width * (0.08 + 0.84 * unit_hash(rid, 860 + i)), "y": 0.55 + unit_hash(rid, 865 + i) * 0.4, "w": 50.0 + unit_hash(rid, 870 + i) * 50.0})
	return out


## GFX-393: draws the peaks stage's far layers: a cloud band, then two hazed ridges of steep peaks (season-tinted).
func _draw_peaks_far(rid: String, horizon: float, top_h: float, far: Color, haze: Color, gseason: String, tint: Dictionary) -> void:
	var layers := peak_layers(rid, size.x, top_h)
	var snow := Color("eef2f5")
	for li in layers.size():
		var c := far.lerp(haze, 0.15) if li == 0 else far.darkened(0.08)
		for pk: Dictionary in layers[li]:
			var cx: float = pk["x"]
			var hw: float = float(pk["w"]) * 0.5
			var ph: float = pk["h"]
			draw_colored_polygon(PackedVector2Array([Vector2(cx - hw, horizon), Vector2(cx - hw * 0.35, horizon - ph * 0.62),
				Vector2(cx - hw * 0.12, horizon - ph * 0.5), Vector2(cx, horizon - ph), Vector2(cx + hw * 0.3, horizon - ph * 0.55),
				Vector2(cx + hw, horizon)]), c)
			if bool(tint["snow_caps"]):
				draw_colored_polygon(PackedVector2Array([Vector2(cx - hw * 0.2, horizon - ph * 0.68), Vector2(cx, horizon - ph),
					Vector2(cx + hw * 0.18, horizon - ph * 0.7), Vector2(cx, horizon - ph * 0.62)]), snow)
		if li == 0:
			for cl: Dictionary in peak_clouds(rid, size.x):  # the cloud band lies between the ridges
				draw_set_transform(Vector2(cl["x"], horizon - top_h * float(cl["y"]) * PEAKS_FAR_SHARE), 0.0, Vector2(1.0, 0.16))
				draw_circle(Vector2.ZERO, float(cl["w"]) * 0.5, Color(1, 1, 1, 0.45))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## GFX-388: 2-3 murky water patches {x (centre), y (0..1 down the ground band), w} for a marsh stage, in POOL_ZONES only
## (the middle, and the edges), so none lies under a fighter's column (15-30% and 70-85% of the width). Deterministic.
static func marsh_pools(rid: String, width: float) -> Array:
	var out: Array = []
	var n := 2 + int(unit_hash(rid, 730) * 1.99)
	for i in n:
		var zone: Array = POOL_ZONES[i % POOL_ZONES.size()]
		var w := width * (0.07 + unit_hash(rid, 740 + i) * 0.05)
		var lo := width * float(zone[0]) + w * 0.5
		var hi := width * float(zone[1]) - w * 0.5
		var cx := lo if hi <= lo else lerpf(lo, hi, unit_hash(rid, 750 + i))
		out.append({"x": cx, "y": 0.35 + unit_hash(rid, 755 + i) * 0.4, "w": w})
	return out


## GFX-382: foreground trunks are thin (at most TRUNK_MAX_W px) and end in a canopy shadow, not a solid post.
## GFX-382: stages shorter than this (the encounter card's strip) draw no foreground trunks.
const TRUNK_MIN_STAGE_H := 160.0
const TRUNK_MIN_W := 6.0
const TRUNK_MAX_W := 10.0
## GFX-182: 2-3 tall foreground trunks of a woods scene, {x, w}: centres in the outer prop zones (never a foot zone).
static func foreground_trunks(rid: String, width: float) -> Array:
	var out: Array = []
	var n := 2 + int(unit_hash(rid, 760) * 1.99)
	for i in n:
		var zone: Array = PROP_ZONES[0] if i % 2 == 0 else PROP_ZONES[2]
		var t := unit_hash(rid, 770 + i)
		out.append({"x": width * lerpf(float(zone[0]), float(zone[1]), t), "w": TRUNK_MIN_W + unit_hash(rid, 780 + i) * (TRUNK_MAX_W - TRUNK_MIN_W)})
	return out


func _draw_trunks(band: Rect2, rid: String, col: Color) -> void:
	var dark := col.darkened(0.5)
	for tr in foreground_trunks(rid, size.x):
		var x: float = tr["x"]
		var w: float = tr["w"]
		var h := band.end.y + 4.0
		draw_rect(Rect2(x - w * 0.5, -4.0, w, h), dark)
		draw_rect(Rect2(x - w * 0.5, -4.0, 2.0, h), dark.lightened(0.15))  # sun-side edge
		draw_rect(Rect2(x + w * 0.5 - 2.0, -4.0, 2.0, h), dark.darkened(0.25))
		draw_rect(Rect2(x - w * 0.5 - 2.0, band.position.y + 2.0, w + 4.0, 4.0), dark)  # root flare
		for i in 4:  # canopy shadow: a dark leafy cap that fades out below, hiding the trunk's top
			var cap := dark.darkened(0.2)
			cap.a = 0.85 - 0.2 * float(i)
			draw_rect(Rect2(x - w * 0.5 - 14.0 + 3.0 * i, -4.0 + 8.0 * i, w + 28.0 - 6.0 * i, 8.0), cap)


## GFX-464: size factors for `n` hills rocks: at most two big (1.0), the rest 0.65 / 0.5 alternating by index, so no two
## neighbours share a size. Deterministic per region id.
static func hills_rock_scales(rid: String, n: int) -> Array[float]:
	var out: Array[float] = []
	for i in n:
		out.append(0.65 if i % 2 == 0 else 0.5)
	var bigs := 0
	var start := int(unit_hash(rid, 950) * 2.99)
	var i := start
	while i < n and bigs < 2:
		out[i] = 1.0
		bigs += 1
		i += 2 + int(unit_hash(rid, 951 + bigs) * 2.0)
	return out


static func size_hills_step(r: float) -> float:
	return 120.0 + r * 160.0


## 2-3 soft cloud ellipses {x, y, r} for clear skies, seeded by the region id.
static func cloud_shapes(rid: String, width: float, sky_h: float) -> Array:
	var out: Array = []
	for i in 2 + int(unit_hash(rid, 500) * 1.99):
		out.append({
			"x": width * (0.1 + 0.8 * unit_hash(rid, 510 + i)),
			"y": sky_h * (0.15 + 0.3 * unit_hash(rid, 520 + i)),
			"r": 40.0 + 40.0 * unit_hash(rid, 530 + i),
		})
	return out


## GFX-222: how far an explore place's backdrop kind pulls the strip's grass toward its own floor
## (stone in a cave, mud among reeds, dust in ruins). Kinds not listed keep the region's grass.
const LOOK_FLOORS := {"cave": [Color("585650"), 0.65], "reeds": [Color("34372a"), 0.8], "ruins": [Color("6a6558"), 0.45],
	"street": [Color("706759"), 0.88], "peaks": [Color("77756e"), 0.6]}


## The ground colour for a backdrop kind. Pure.
static func ground_for_look(base: Color, kind: String) -> Color:
	if not LOOK_FLOORS.has(kind):
		return base
	var f: Array = LOOK_FLOORS[kind]
	return base.lerp(f[0], f[1])


## The current region's grass as a strip along the bottom (flat dark band when no region is loaded).
func _draw_ground() -> void:
	if size.x < 3.0:  # QA-232: drawn before the first layout, no ground texture to build yet
		return
	var band := Rect2(0.0, size.y - GROUND_BAND, size.x, GROUND_BAND)
	var rid := GameState.current_region
	if GameState.data == null or not GameState.data.regions.has(rid):
		draw_rect(band, Color("33402a"))
		return
	var map: Dictionary = GameState.data.regions[rid].get("map", {}).duplicate(true)
	if season_look.has("ground"):
		map["ground"] = season_look["ground"]
		map.get("decor", {}).erase("grass_color")
	_draw_backdrop(map, rid)
	var base := Color(map.get("ground", "4d6b3c"))
	var decor: Dictionary = map.get("decor", {})
	if decor.has("grass_color"):
		base = Color(decor["grass_color"])
	var gseason := "" if season_look.has("ground") else backdrop_season(map)
	if gseason == "Autumn" or gseason == "Spring":
		base = season_grass(base, gseason)
	var woods := look_kind == "pines"
	var village := (look_kind if look_kind != "" else silhouette_for(rid)) == "roofs"
	if woods:  # GFX-182: leaf litter, not meadow
		base = base.lerp(Color(String(LITTER_COLORS.get(gseason, "5f7a34"))), 0.3)
	base = ground_for_look(base, look_kind if look_kind != "" else silhouette_for(rid))
	base = village_ground(base, gseason)  # GFX-451/453, WU-740: every card's grass is the map's darker green, not the lime of the raw tile
	var tex := GroundTiles.ground_texture(base, rid, Vector2i(ceili(size.x / 3.0), int(GROUND_BAND / 3.0)), false, gseason)
	draw_texture_rect(tex, Rect2(band.position, Vector2(tex.get_size()) * 3.0), false)
	draw_line(band.position, Vector2(size.x, band.position.y), base.darkened(0.5), 2.0)
	var street := (look_kind if look_kind != "" else silhouette_for(rid)) == "street"
	var peaks := (look_kind if look_kind != "" else silhouette_for(rid)) == "peaks"
	if street or peaks:  # GFX-393: worn stone flags on the peak floor too
		_draw_street_seams(band, rid, base)
	if woods:
		_draw_litter(band, rid, base, gseason)
	else:
		for t in stage_scatter(rid, size.x):  # WU-561: tufts and pebbles on the flat band
			if village and (not t["pebble"] or int(t["x"]) % 3 != 0):
				continue  # GFX-454/456: the village grass has few pale dots; its tufts are dark (drawn below)
			var tc := base.lightened(0.22) if t["pebble"] == false else base.darkened(0.2).lerp(Color("9a9486"), 0.5)
			if gseason == "Autumn" and t["pebble"] == false:
				tc = base.lerp(Color("b08a3c"), 0.5).lightened(0.1)
			elif gseason == "Winter":
				tc = Color("eef2f5") if t["pebble"] == false else base.darkened(0.3)
			var tp := Vector2(t["x"], band.position.y + float(t["y"]))
			if t["pebble"]:
				draw_rect(Rect2(tp, Vector2(4.0, 3.0)), tc)
			else:
				draw_rect(Rect2(tp, Vector2(2.0, 4.0)), tc)
				draw_rect(Rect2(tp + Vector2(3.0, 1.0), Vector2(2.0, 3.0)), tc)
	for i in 0 if woods or street else (6 if village else 14):  # 2-3 pixel tufts, placed deterministically
		var tx := float((i * 97 + 31) % int(maxf(size.x, 1.0)))
		var ty := band.position.y + 6.0 + float((i * 53) % int(GROUND_BAND - 10.0))
		var tuft := base.darkened(0.3) if village and gseason != "Winter" else base.lightened(0.25)
		if gseason == "Winter":  # sparse dark stalks poking through the snow
			if i % 2 == 1:
				continue
			tuft = base.darkened(0.45)
			draw_rect(Rect2(tx, ty, 1.0, 4.0), tuft)
			draw_rect(Rect2(tx + 3.0, ty + 1.0, 1.0, 3.0), tuft)
			continue
		if gseason == "Autumn":
			tuft = base.lerp(Color("b08a3c"), 0.5).lightened(0.15)
		draw_rect(Rect2(tx, ty, 2.0, 4.0), tuft)
		draw_rect(Rect2(tx + 4.0, ty + 2.0, 2.0, 3.0), tuft)
	if not woods and not street:
		var sp_i := -1
		for sp in season_specks(gseason, rid, size.x, GROUND_BAND):
			sp_i += 1
			if gseason == "Spring" and sp_i % 3 != 0:
				continue  # GFX-456/459: a third of the blossom flecks, pale pink or yellow, never white
			draw_rect(Rect2(float(sp["x"]), band.position.y + float(sp["y"]), 3.0, 2.0), sp["color"])
	if village:  # GFX-454: dark tufts and a short fence run along the bottom edge
		var near := village_near_layer(rid, size.x)
		var tuft_c := base.darkened(0.4) if gseason != "Winter" else base.darkened(0.5)
		for tf: Dictionary in near["tufts"]:
			var tfp := Vector2(float(tf["x"]), band.position.y + float(tf["y"]))
			draw_rect(Rect2(tfp, Vector2(2.0, 5.0)), tuft_c)
			draw_rect(Rect2(tfp + Vector2(3.0, 2.0), Vector2(2.0, 4.0)), tuft_c)
			draw_rect(Rect2(tfp + Vector2(-3.0, 3.0), Vector2(2.0, 3.0)), tuft_c)
		var fence: Dictionary = near["fence"]
		if not fence.is_empty():
			var wood := Color("6b4a2e").darkened(0.15)
			var fy := band.position.y + float(fence["y"])
			var fx := float(fence["x0"])
			while fx < float(fence["x1"]) - 3.0:
				draw_rect(Rect2(fx, fy - 12.0, 4.0, 14.0), wood)
				if snow_caps_hedge(gseason):
					draw_rect(Rect2(fx, fy - 13.0, 4.0, 2.0), Color("eef2f5"))
				fx += 11.0
			draw_rect(Rect2(float(fence["x0"]), fy - 8.0, float(fence["x1"]) - float(fence["x0"]), 3.0), wood.lightened(0.15))
	if look_kind == "river":
		_draw_river(band, rid, gseason)
		return
	if cliff_face:
		_draw_cliff(band, rid, gseason)
	if peaks:  # GFX-393: mist wisps low on the floor
		for wp: Dictionary in peak_wisps(rid, size.x):
			draw_set_transform(Vector2(wp["x"], band.position.y + float(wp["y"]) * band.size.y), 0.0, Vector2(1.0, 0.18))
			draw_circle(Vector2.ZERO, float(wp["w"]) * 0.5, PEAKS_MIST)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for pl in backdrop_layers(rid, size.x, look_kind)["pools"]:  # GFX-388: murky marsh water between the fighters
		var pc := REEDS_WATER if gseason != "Winter" else REEDS_WATER.lerp(Color("c9d4d6"), 0.55)
		var pcy := band.position.y + float(pl["y"]) * band.size.y
		draw_set_transform(Vector2(pl["x"], pcy), 0.0, Vector2(1.0, 0.22))
		draw_circle(Vector2.ZERO, float(pl["w"]) * 0.5, pc.darkened(0.25))
		draw_circle(Vector2(0.0, -2.0), float(pl["w"]) * 0.42, pc)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if look_kind == "hills":  # GFX-459: the Outskirts card's dirt trail and signpost
		_draw_trail(band, Color(String(map.get("path_color", "8a7350"))), base, gseason)
	for p in backdrop_layers(rid, size.x, look_kind)["props"]:
		_draw_prop(String(p["kind"]), Vector2(p["x"], band.position.y + float(p["y"])), base, peaks, gseason)
	if woods and size.y >= TRUNK_MIN_STAGE_H:  # GFX-382: the short encounter strip has no room for them: they read as posts
		_draw_trunks(band, rid, Color(map.get("ground", "4d6b3c")))


## GFX-459: y of the trail's centre line at x (a slow S curve across the band), px below the band top. Pure.
static func trail_y(x: float, width: float, band_h: float) -> float:
	return band_h * 0.5 + sin(x / maxf(width, 1.0) * TAU * 0.8) * band_h * 0.14


## GFX-459: a dirt band crossing the ground under the figure (the map's path colour), and a small wooden signpost beside it.
func _draw_trail(band: Rect2, path_col: Color, base: Color, season: String) -> void:
	var col := path_col.lerp(base, 0.25)
	if season == "Winter":
		col = col.lerp(Color("dfe6ea"), 0.5)
	var x := 0.0
	while x < size.x:
		var cy := band.position.y + trail_y(x + 2.0, size.x, band.size.y)
		draw_rect(Rect2(x, cy - 9.0, 4.0, 18.0), col.darkened(0.22))
		draw_rect(Rect2(x, cy - 7.0, 4.0, 14.0), col)
		if int(x / 4.0) % 5 == 0:
			draw_rect(Rect2(x, cy - 2.0, 4.0, 2.0), col.lightened(0.12))
		x += 4.0
	var sx := size.x * 0.72
	var sy := band.position.y + trail_y(sx, size.x, band.size.y) - 8.0
	var wood := Color("6b4a2e")
	draw_rect(Rect2(sx - 1.0, sy - 24.0, 3.0, 26.0), wood.darkened(0.2))
	draw_rect(Rect2(sx - 9.0, sy - 24.0, 18.0, 8.0), wood.lightened(0.15))
	draw_rect(Rect2(sx - 9.0, sy - 17.0, 18.0, 1.0), wood.darkened(0.3))
	if season == "Winter":
		draw_rect(Rect2(sx - 9.0, sy - 26.0, 18.0, 2.0), Color("eef2f5"))


## GFX-390: thin dark flagstone seams under the fighters: a row line every STREET_SEAM_ROW px and upright joints in a running bond.
func _draw_street_seams(band: Rect2, rid: String, base: Color) -> void:
	var seam := Color(base.darkened(0.3), 0.55)
	var row := 0
	var y := band.position.y + STREET_SEAM_ROW * 0.5
	while y < band.end.y:
		draw_rect(Rect2(band.position.x, y, band.size.x, 1.0), seam)
		var step := 48.0 + unit_hash(rid, 900 + row) * 8.0
		var x := band.position.x + (0.0 if row % 2 == 0 else step * 0.5)
		while x < band.end.x:
			draw_rect(Rect2(x, y, 1.0, minf(STREET_SEAM_ROW, band.end.y - y)), seam)
			x += step
		y += STREET_SEAM_ROW
		row += 1


## WU-561: 8-14 seeded tufts/pebbles for the stage ground, as {x, y (in the band), pebble}. Never within
## SCATTER_CLEAR px of either fighter's feet. Deterministic per region.
static func stage_scatter(rid: String, width: float) -> Array:
	var out: Array = []
	var n := 8 + int(unit_hash(rid + "sc", 99) * 7.0)
	for i in n * 4:
		if out.size() >= n:
			break
		var x := 4.0 + unit_hash(rid + "sc", i * 3) * (width - 12.0)
		var y := 6.0 + unit_hash(rid + "sc", i * 3 + 1) * (GROUND_BAND - 14.0)
		if absf(x - width * 0.25) < SCATTER_CLEAR or absf(x - width * 0.75) < SCATTER_CLEAR:
			continue
		out.append({"x": x, "y": y, "pebble": unit_hash(rid + "sc", i * 3 + 2) < 0.35})
	return out


## GFX-182: 2 px leaves on a woods floor, and a few snow patches in winter. Deterministic per region.
func _draw_litter(band: Rect2, rid: String, base: Color, season: String) -> void:
	var leaf := Color(String(LITTER_COLORS.get(season, "5f7a34")))
	for i in 46:
		var lx := unit_hash(rid + "lt", i * 2) * size.x
		var ly := band.position.y + 4.0 + unit_hash(rid + "lt", i * 2 + 1) * (GROUND_BAND - 8.0)
		var c := leaf.lightened(0.15) if i % 3 == 0 else (leaf.darkened(0.2) if i % 3 == 1 else base.darkened(0.15))
		draw_rect(Rect2(lx, ly, 2.0, 2.0), c)
	if season == "Winter":
		for i in 4:
			var px := unit_hash(rid + "sn", i * 2) * size.x
			var py := band.position.y + 8.0 + unit_hash(rid + "sn", i * 2 + 1) * (GROUND_BAND - 22.0)
			draw_rect(Rect2(px, py, 30.0 + 14.0 * float(i % 2), 7.0), Color("eef2f5"))


## WU-761: the cliff scene's face rows: the pack's relief block tiled across the top of the strip (Winter: a snow cap on
## the lip), a narrow lit ledge under it, and a pale cloud band drifting along below the ledge. Deterministic per region.
static func cliff_face_height() -> float:
	return 24.0


func _draw_cliff(band: Rect2, rid: String, season: String) -> void:
	var top := band.position.y
	var fh := cliff_face_height()
	var rock := Color("6b6660")
	draw_rect(Rect2(0.0, top, size.x, fh), rock)
	var tex := Sprites.texture("cliff_wall")  # GFX-478: a flat strata slice of the relief block, tiled unsquashed
	if tex == null:
		tex = Sprites.texture("cliff_block")
	if tex != null:
		var tw := float(tex.get_width())
		var x := 0.0
		while x < size.x:
			draw_texture_rect(tex, Rect2(x, top, tw, fh), false, Color(0.82, 0.8, 0.8))
			x += tw
	for i in 9:  # cracks in the face
		var cx := unit_hash(rid + "cf", i) * size.x
		draw_rect(Rect2(cx, top + 3.0 + unit_hash(rid + "cg", i) * (fh - 12.0), 2.0, 8.0), rock.darkened(0.35))
	draw_rect(Rect2(0.0, top + fh, size.x, 6.0), Color("a89a7c"))  # the narrow ledge the figures stand on
	draw_rect(Rect2(0.0, top + fh + 6.0, size.x, 2.0), Color("5a5248"))
	if season == "Winter":
		draw_rect(Rect2(0.0, top, size.x, 3.0), Color("eef2f5"))
		draw_rect(Rect2(0.0, top + fh, size.x, 2.0), Color("eef2f5"))
	var cloud := Color(0.95, 0.96, 0.98, 0.55)
	for i in 7:  # cloud band below the ledge
		var cx2 := unit_hash(rid + "cl", i) * size.x
		var cy := top + fh + 12.0 + unit_hash(rid + "cm", i) * 14.0
		draw_rect(Rect2(cx2 - 30.0, cy, 70.0 + 20.0 * float(i % 3), 8.0), cloud)
		draw_rect(Rect2(cx2 - 10.0, cy - 4.0, 40.0, 6.0), cloud)


## WU-552: the water of a river encounter: a band across the top of the ground strip (season-tinted), a muddy near bank
## below it, reeds and a mooring post as props. Deterministic per region.
static func river_water_color(season: String) -> Color:
	match season:
		"Spring":
			return Color("8a6a46")  # snowmelt: brown and churning
		"Autumn":
			return Color("6f7c80")
		"Winter":
			return Color("9fb6c4")
		_:
			return Color("3f7fa8")


## GFX-353: the data key of the pack water tile for river column `col` ("" = no sprite, the flat band stays).
static func river_tile_key(season: String, col: int) -> String:
	var key := "backdrop_water_%s%s" % ["winter_" if season == "Winter" else "", "a" if col % 2 == 0 else "b"]
	return key if Sprites.texture(key) != null else ""


## GFX-353: the tint that turns the pack's blue water tile toward the season's river colour (Spring muddy, Autumn grey).
static func river_tile_tint(season: String) -> Color:
	match season:
		"Spring":
			return Color("c9a070")
		"Autumn":
			return Color("b0bcc0")
	return Color.WHITE


func _draw_river_tiles(top: float, wh: float, season: String) -> bool:
	if river_tile_key(season, 0) == "":
		return false
	var z := float(BACKDROP_ZOOM)
	var ts := 16.0 * z
	var tint := river_tile_tint(season)
	var rows := int(ceil(wh / ts))
	for r in rows:
		var col := 0
		var x := 0.0
		while x < size.x:
			var tex := Sprites.texture(river_tile_key(season, col + r))
			draw_texture_rect(tex, Rect2(x, top + r * ts, ts, minf(ts, wh - r * ts)), false, tint)
			x += ts
			col += 1
	return true


func _draw_river(band: Rect2, rid: String, season: String) -> void:
	var water := river_water_color(season)
	var top := band.position.y + 2.0
	var wh := 24.0
	if river_tile_key(season, 0) != "":
		wh = 16.0 * float(BACKDROP_ZOOM)  # one row of 2x pack tiles
	var tiled := _draw_river_tiles(top, wh, season)
	if not tiled:
		draw_rect(Rect2(0.0, top, size.x, wh), water)
	draw_rect(Rect2(0.0, top + wh, size.x, 5.0), Color("5c4a36"))  # the wet mud edge of the near bank
	for i in (0 if tiled else 22):
		var rx := unit_hash(rid + "rv", i) * size.x
		var ry := top + 3.0 + unit_hash(rid + "rw", i) * (wh - 8.0)
		var rl := 14.0 + unit_hash(rid + "rl", i) * 18.0
		var foam := water.lightened(0.3 if season != "Spring" else 0.4)
		draw_rect(Rect2(rx, ry, rl, 2.0), foam)
		if season == "Spring":  # churning: a second broken streak
			draw_rect(Rect2(rx + rl * 0.5, ry + 5.0, rl * 0.6, 2.0), water.darkened(0.25))
	if season == "Winter" and not tiled:  # ice grows in from both banks
		draw_rect(Rect2(0.0, top, size.x, 4.0), Color("e4eef4"))
		draw_rect(Rect2(0.0, top + wh - 4.0, size.x, 4.0), Color("e4eef4"))
		for i in 6:
			draw_rect(Rect2(unit_hash(rid + "ice", i) * size.x, top + 8.0, 36.0, 8.0), Color("d3e2ec"))
	for i in 10:  # stones and pebbles on the near bank
		var px := unit_hash(rid + "st", i) * size.x
		var py := top + wh + 8.0 + unit_hash(rid + "sy", i) * (band.size.y - wh - 16.0)
		draw_rect(Rect2(px, py, 6.0, 3.0), Color("8a8780") if i % 2 == 0 else Color("6b645a"))
	var wood := Color("6b4a2e")
	var post_x := size.x * (0.46 + unit_hash(rid + "post", 0) * 0.08)  # a mooring post between the fighters
	draw_rect(Rect2(post_x, top + wh - 22.0, 5.0, 28.0), wood)
	draw_rect(Rect2(post_x - 1.0, top + wh - 24.0, 7.0, 3.0), wood.lightened(0.2))
	var reed := Color("6e7a3a") if season != "Winter" else Color("8a7a5a")
	for cx: float in [size.x * 0.08, size.x * 0.92]:  # reed clumps at both ends
		for j in 5:
			var hh := 14.0 + unit_hash(rid + "rd", j + int(cx)) * 12.0
			draw_rect(Rect2(cx + j * 4.0 - 8.0, top + wh - hh + 4.0, 2.0, hh), reed)
			if j % 2 == 0:
				draw_rect(Rect2(cx + j * 4.0 - 9.0, top + wh - hh, 4.0, 5.0), reed.darkened(0.35))


## GFX-394: the sprite keys [conifer, broadleaf] of the backdrop tree rows for `season` in region `rid`: orange/russet
## crowns in Autumn, fresher green in Spring, the half-snow pines in Winter, plain green in Summer and in a no_snow
## region's Winter. Unknown seasons count as Summer.
static func backdrop_tree_frames(season: String, rid: String) -> Array:
	var sea := season.to_lower()
	if sea == "winter" and GameState.data != null and GameState.data.regions.has(rid):
		var map: Dictionary = (GameState.data.regions[rid] as Dictionary).get("map", {}) if GameState.data.regions[rid] is Dictionary else {}
		if GroundTiles.ground_season("Winter", map) == "":
			sea = "summer"
	if not sea in ["spring", "summer", "autumn", "winter"]:
		sea = "summer"
	return ["backdrop_pines_tree_" + sea, "backdrop_pines_broad_" + sea]


## GFX-339: the data key of the pack sprite for a backdrop piece ("" when the kind has none, the procedural shape stays).
## Looks up `backdrop_<kind>_<piece>_<season>` then `backdrop_<kind>_<piece>`.
static func pack_piece_key(kind: String, piece: Dictionary, season: String) -> String:
	var name := ""
	match kind:
		"pines":
			name = "pines_broad" if piece.get("broad", false) else "pines_tree"
		"reeds":
			name = "reeds_tuft"
		"crags":
			name = "crags_rock"
		"hills":
			name = "hills_rock"
		"roofs":
			name = ("roofs_hall" if piece.get("alt", false) else "roofs_house") if not piece.get("lantern", false) else ""
		"cave":  # GFX-343: TilesetVillageAbandoned's mossy mound with a dark mouth
			name = "cave_mound"
		"ruins":  # GFX-343: its broken wall stub with a grave marker
			name = "ruins_wall"
	if name == "":
		return ""
	var sea := season.to_lower() if season != "" else "summer"
	for key in ["backdrop_%s_%s" % [name, sea], "backdrop_%s" % name]:
		if Sprites.texture(key) != null:
			return key
	return ""


## GFX-339: draws one backdrop piece as a pack sprite (integer zoom, tinted toward the haze); false = use the procedural shape.
func _draw_pack_piece(kind: String, piece: Dictionary, x: float, w: float, h: float, horizon: float, haze: Color, gseason: String) -> bool:
	var key := pack_piece_key(kind, piece, gseason)
	if key == "":
		return false
	var tex := Sprites.texture(key)
	var z := far_roof_zoom(float(tex.get_height())) * FAR_ROOF_BOOST * float(piece.get("scale", 1.0)) if kind == "roofs" else float(BACKDROP_ZOOM)
	if kind == "reeds":  # GFX-388: tufts of two heights, staggered
		z = 1.0 if h < 24.0 else 2.0  # a whole house would tower over the fighters
	var tw := tex.get_width() * z
	var th := tex.get_height() * z
	var tint := Color.WHITE.lerp(haze, ROOF_HAZE if kind == "roofs" else BACKDROP_HAZE)
	if kind == "hills":  # GFX-464: stones keep their grey-brown, little haze
		tint = Color.WHITE.lerp(haze, 0.15).darkened(0.1)
	if kind == "roofs" and float(piece.get("scale", 1.0)) < 1.0:  # GFX-451: the farther houses are hazier
		tint = Color.WHITE.lerp(haze, minf(ROOF_HAZE + 0.2, 0.9))
	if kind == "roofs":  # GFX-468: bluer and a little desaturated, as distant houses are
		tint = tint.lerp(Color("a9b8d0"), 0.25)
	if kind == "roofs" or kind == "ruins":  # these pieces' x is their left edge
		x += w * 0.5
	var back_y := horizon - 5.0 if piece.get("back", false) else horizon
	var src := Rect2(Vector2.ZERO, tex.get_size())
	if kind == "pines" or kind == "hills" or kind == "crags" or kind == "ruins":  # WU-740/GFX-455/453: pieces stand on the horizon and fit inside the frame
		src = opaque_rows(tex)
		var avail := maxf(8.0, back_y - 2.0)
		z = minf(z, avail / maxf(1.0, src.size.y))
		if kind == "hills":
			z *= float(piece.get("scale", 1.0))
			back_y = horizon + 2.0  # GFX-464: the foot sits on or below the horizon line
		tw = tex.get_width() * z
		th = src.size.y * z
	if kind == "pines":  # GFX-463: trees of two or three heights, not a hedge of one
		z *= pines_height_factor(h)
		tw = tex.get_width() * z
		th = src.size.y * z
		if int(x) % 3 == 0:
			tint = tint.darkened(0.18)
	if (kind == "ruins" or kind == "cave" or kind == "hills") and size.x > 0.0 and piece_cut_by_frame(x, tw, size.x):  # GFX-463: a wall or mound stands whole inside the frame, or not at all
		return true
	if kind == "pines":  # GFX-458: the soil rows under the crown are cut (a dark strip covers the foot); the back row is smaller and darker
		src = Rect2(src.position, Vector2(src.size.x, maxf(8.0, src.size.y - pines_soil_rows(bool(piece.get("broad", false))))))
		th = src.size.y * z
		if piece.get("back", false):
			z *= BACK_ROW_SCALE
			tw = tex.get_width() * z
			th = src.size.y * z
			tint = tint.darkened(0.3)
			back_y = horizon - 11.0
	if kind == "roofs":  # GFX-421: a back line above the hedge, so the village sits behind the fighters' ground
		back_y = far_roof_base(horizon)
	draw_texture_rect_region(tex, Rect2(x - tw * 0.5, back_y - th, tw, th), src, tint) if src.size != tex.get_size() or kind == "pines" else \
		draw_texture_rect(tex, Rect2(x - tw * 0.5, back_y - th, tw, th), false, tint)
	if kind == "pines":  # GFX-458: trunks meet the grass in shadow
		draw_rect(Rect2(x - tw * 0.5, horizon - 3.0, tw, 3.0), Color(0.1, 0.15, 0.1, 0.85))
	if kind == "hills":  # GFX-464: a 2 px shadow strip under the foot
		draw_rect(Rect2(x - tw * 0.4, back_y - 1.0, tw * 0.8, 2.0), Color(0.08, 0.08, 0.06, 0.55))
	if kind == "pines" and snow_caps_hedge(gseason):  # GFX-428: a 1-2 px light top on the dark frosted crowns
		var cap_w := maxf(2.0, tw * 0.22)
		draw_rect(Rect2(x - cap_w * 0.5, back_y - th, cap_w, 2.0), Color("dfe8ee").lerp(haze, 0.25))
	return true


const BACK_ROW_SCALE := 0.75
## GFX-463: true when a piece centred on `cx` with width `w` would cross the frame's left or right edge.
static func piece_cut_by_frame(cx: float, w: float, frame_w: float) -> bool:
	return cx - w * 0.5 < 0.0 or cx + w * 0.5 > frame_w

## GFX-463: a woods piece's size factor from its silhouette height (25..75): 0.6 for the lowest, 1.0 for the tallest.
static func pines_height_factor(h: float) -> float:
	return 0.6 + 0.4 * clampf((h - 25.0) / 50.0, 0.0, 1.0)


## GFX-458: bottom rows of a woods tile that are soil/roots (cut off): the conifer tile's last 5, the broadleaf's last 10.
static func pines_soil_rows(broad: bool) -> float:
	return 10.0 if broad else 5.0


## GFX-458: height of the dark forest mass behind the woods pieces.
static func woods_shade_h(horizon: float) -> float:
	return clampf(horizon * 0.5, 8.0, 40.0)


## GFX-455: the rect of `tex` spanning its first to last non-transparent row (the whole width), so a tree drawn from it
## stands on its trunk. Cached per texture.
static var _opaque_rows_cache: Dictionary = {}
static func opaque_rows(tex: Texture2D) -> Rect2:
	if _opaque_rows_cache.has(tex):
		return _opaque_rows_cache[tex]
	var img := tex.get_image()
	if img == null:  # [REVIEW] a texture with no readable image keeps its full rect
		return Rect2(Vector2.ZERO, tex.get_size())
	var top := -1
	var bottom := -1
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.1:
				if top < 0:
					top = y
				bottom = y
				break
	var r := Rect2(0, 0, tex.get_width(), tex.get_height()) if top < 0 else Rect2(0, top, tex.get_width(), bottom - top + 1)
	_opaque_rows_cache[tex] = r
	return r


## GFX-339: pack prop sprite key for a foreground prop kind, "" when none.
static func pack_prop_key(kind: String, season: String = "") -> String:
	if kind == "stump":  # GFX-402: the pack's "stump" is an orange-leafed bush that reads as a flame; the brown stump is drawn
		return ""
	if kind == "fence":  # GFX-399: the pack's palisade has orange tops that read as flames; draw plain brown pickets
		return ""
	var key := "backdrop_prop_" + kind
	if season == "Winter" and Sprites.texture(key + "_winter") != null:  # GFX-450: dry grey-green ferns on snow, not lime
		return key + "_winter"
	return key if Sprites.texture(key) != null else ""


## GFX-353: the pool's bright pack water is pulled toward the ground colour so it sits in the scene like the other props.
static func prop_tint(kind: String, ground: Color) -> Color:
	if kind == "pool":
		return Color.WHITE.lerp(ground.lightened(0.2), 0.35)
	return Color.WHITE


func _draw_prop(kind: String, at: Vector2, ground: Color, capped: bool = false, season: String = "") -> void:
	var pack := pack_prop_key(kind, season)
	if pack != "":
		var ptex := Sprites.texture(pack)
		var pz := prop_zoom(kind, float(ptex.get_height()), capped)
		if size.y < 150.0:  # GFX-459: on the short strips a prop is at most ~45% of the frame (stays 6 px under the top edge)
			pz = minf(pz, maxf(1.0, floorf(size.y * 0.45 / float(ptex.get_height()))))
		var base_y := prop_base_y(at.y, float(ptex.get_height()) * pz, size.y, STRIP_TOP_MARGIN if size.y < 150.0 else 2.0)
		var cx := clampf(at.x, ptex.get_width() * pz * 0.5 + 2.0, maxf(size.x - ptex.get_width() * pz * 0.5 - 2.0, 0.0)) if size.x > 0.0 else at.x  # GFX-453: whole inside the frame
		draw_texture_rect(ptex, Rect2(cx - ptex.get_width() * pz * 0.5, base_y - ptex.get_height() * pz, ptex.get_width() * pz, ptex.get_height() * pz), false, prop_tint(kind, ground))
		return
	var dark := ground.darkened(0.6)
	var wood := Color("6b4a2e")
	match kind:
		"fence":
			for i in 3:
				draw_rect(Rect2(at.x - 12.0 + i * 10.0, at.y - 10.0, 4.0, 14.0), wood)
			draw_rect(Rect2(at.x - 12.0, at.y - 6.0, 24.0, 3.0), wood.lightened(0.15))
		"lantern":
			draw_rect(Rect2(at.x - 1.0, at.y - 26.0, 3.0, 28.0), wood)
			draw_rect(Rect2(at.x - 5.0, at.y - 26.0, 11.0, 10.0), Color("c8503c"))
			draw_rect(Rect2(at.x - 3.0, at.y - 24.0, 7.0, 6.0), Color("f0c060"))
		"stump":
			draw_rect(Rect2(at.x - 8.0, at.y - 8.0, 16.0, 12.0), wood.darkened(0.2))
			draw_rect(Rect2(at.x - 8.0, at.y - 10.0, 16.0, 4.0), wood.lightened(0.2))
			if snow_caps_hedge(season):  # GFX-402: a snow line on the cut top in winter
				draw_rect(Rect2(at.x - 8.0, at.y - 12.0, 16.0, 2.0), Color("e8eef2"))
		"ferns":
			for i in 4:
				draw_rect(Rect2(at.x - 8.0 + i * 4.0, at.y - 4.0 - (i % 2) * 5.0, 3.0, 8.0 + (i % 2) * 5.0), ground.lightened(0.2))
		"deadtree":
			draw_rect(Rect2(at.x - 2.0, at.y - 24.0, 4.0, 28.0), dark)
			draw_rect(Rect2(at.x - 10.0, at.y - 20.0, 9.0, 3.0), dark)
			draw_rect(Rect2(at.x + 1.0, at.y - 14.0, 9.0, 3.0), dark)
		"pool":
			draw_set_transform(at, 0.0, Vector2(1.0, 0.3))
			draw_circle(Vector2.ZERO, 16.0, Color("3a5a5c"))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"rocks":
			draw_rect(Rect2(at.x - 10.0, at.y - 6.0, 14.0, 10.0), Color("7a7a78"))
			draw_rect(Rect2(at.x + 2.0, at.y - 10.0, 10.0, 14.0), Color("8e8c88"))
			draw_rect(Rect2(at.x - 10.0, at.y - 6.0, 14.0, 2.0), Color("a8a6a0"))
		"crate":  # GFX-418: a plain stacked crate for the market's edges
			draw_rect(Rect2(at.x - 9.0, at.y - 12.0, 18.0, 16.0), wood.lightened(0.1))
			draw_rect(Rect2(at.x - 9.0, at.y - 12.0, 18.0, 3.0), wood.lightened(0.3))
			draw_rect(Rect2(at.x - 9.0, at.y - 4.0, 18.0, 2.0), wood.darkened(0.25))
			draw_rect(Rect2(at.x - 1.0, at.y - 12.0, 2.0, 16.0), wood.darkened(0.25))
		"barrel":  # GFX-418: a hooped barrel
			draw_rect(Rect2(at.x - 7.0, at.y - 14.0, 14.0, 18.0), wood.lightened(0.05))
			draw_rect(Rect2(at.x - 8.0, at.y - 11.0, 16.0, 2.0), Color("3a3028"))
			draw_rect(Rect2(at.x - 8.0, at.y - 1.0, 16.0, 2.0), Color("3a3028"))
			draw_rect(Rect2(at.x - 7.0, at.y - 15.0, 14.0, 2.0), wood.lightened(0.3))
		"awning":
			draw_rect(Rect2(at.x - 12.0, at.y - 4.0, 3.0, 8.0), wood)
			draw_rect(Rect2(at.x + 9.0, at.y - 4.0, 3.0, 8.0), wood)
			for i in 6:
				draw_rect(Rect2(at.x - 14.0 + i * 5.0, at.y - 12.0, 5.0, 8.0), Color("b83c3c") if i % 2 == 0 else Color("e8d9b0"))


## The whole-stage offset of a heavy hit's 3 px, 0.15 s shake.
func _stage_offset() -> Vector2:
	if _stage_shake_start < 0.0:
		return Vector2.ZERO
	var elapsed := Time.get_ticks_msec() / 1000.0 - _stage_shake_start
	return MotionFx.shake_offset(elapsed, STAGE_SHAKE_SECONDS, STAGE_SHAKE_PIXELS, MotionFx.reduced())


func _draw_fighter(who: int, feet: Vector2) -> void:
	var jitter := _shake[who] * sin(Time.get_ticks_msec() * 0.09)
	var pos := feet + Vector2(_offset[who] + jitter, 0.0)
	var tex: Texture2D = _foe_tex() if who == 1 else _player_tex()
	var base := 1.0 - _dark[who]
	var tint := Color(base, base, base, _alpha[who]).lerp(Color(3, 3, 3, _alpha[who]), _flash[who])
	var fallen := absf(_tilt[who]) > 0.01
	var beast := who == 1 and _foe_beast
	var body := _body_size(who)
	if fallen:  # WU-764: rotate about the body centre, then rest the side on the ground; a beast tips its top to the right
		var rot := _tilt[who] * (-1.0 if (who == 1 and not beast) else 1.0)
		var pivot := pos + Vector2(0.0, -body.x / 2.0)
		draw_set_transform_matrix(Transform2D(rot, pivot) * Transform2D(0.0, Vector2(0.0, body.y / 2.0)))
	elif _beaten_kneel[who]:  # WU-776: cropped (not squashed) at the feet line, leaned back from the winner
		draw_set_transform(pos, -KNEEL_LEAN if who == 0 else KNEEL_LEAN, Vector2.ONE)
	elif _kneel[who]:  # a kneeling bow: shorter, a little forward
		draw_set_transform(pos + Vector2(8.0 if who == 0 else -8.0, 0.0), 0.12 * (1.0 if who == 0 else -1.0), Vector2.ONE)
	else:
		draw_set_transform(pos, 0.0, Vector2.ONE)
	var generated := tex == null
	if generated:
		tex = _pixel_texture(who)
	if tex != null:
		var z := _zoom_of(who, tex, generated)
		var w := tex.get_width() * z
		var h := tex.get_height() * z
		var pack_left := who == 1 and _foe_beast and Sprites.beast_faces(Sprites.beast_sheet_for(_foe_id)) < 0.0
		if generated and who == 1 and not pack_left:  # the foe faces left: a mirrored copy (WU-561: a negative-width rect drew a lying body off its spot)
			tex = _mirrored(tex)
		if (_beaten_kneel[who] or _kneel[who]) and not fallen:  # WU-776: both kneels share the crop
			_draw_kneel(tex, z, tint, who)
		else:
			draw_texture_rect(tex, Rect2(Vector2(-w / 2.0, -h), Vector2(w, h)), false, tint)
	elif who == 1 and _foe_beast:
		_draw_beast(tint)
	else:
		_draw_person(who, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## WU-776: a kneel drawn by cropping: the top 72 % of the art rows at the normal zoom, bottom on the feet line,
## then a short dark knee bar under the front half (robe colour darkened 40 %). Origin is the feet point.
func _draw_kneel(tex: Texture2D, z: float, tint: Color, who: int) -> void:
	var info: Array = _kneel_info(tex)
	var used: Rect2i = info[0]
	var robe: Color = info[1]
	var rows := maxf(1.0, floorf(float(used.size.y) * KNEEL_HEIGHT))
	var src := Rect2(0.0, float(used.position.y), float(tex.get_width()), rows)
	var w := tex.get_width() * z
	var h := rows * z
	draw_texture_rect_region(tex, Rect2(Vector2(-w / 2.0, -h), Vector2(w, h)), src, tint)
	var bar := robe.darkened(0.4)
	bar.a = tint.a
	bar = _tinted(bar, tint)
	var bw := w * 0.5  # the front half faces the winner: the player (left) faces right, the foe faces left
	var bx := 0.0 if who == 0 else -w / 2.0
	draw_rect(Rect2(bx, -5.0, bw, 5.0), bar)


## WU-776 (REVIEW: cached per texture, so a redraw does not read the texture back from the GPU): [used rect of the art
## rows, robe colour = the most common opaque colour in the lower half of the kneel crop].
var _kneel_cache: Dictionary = {}


func _kneel_info(tex: Texture2D) -> Array:
	var id := tex.get_instance_id()
	if _kneel_cache.has(id):
		return _kneel_cache[id]
	var img := tex.get_image()
	var used := Rect2i(0, 0, tex.get_width(), tex.get_height())
	if img != null and not img.is_empty() and img.get_used_rect().size.y > 0:
		used = img.get_used_rect()
	var rows := maxf(1.0, floorf(float(used.size.y) * KNEEL_HEIGHT))
	var robe := Color(0.35, 0.3, 0.3)
	if img != null and not img.is_empty():
		var counts: Dictionary = {}
		var y0 := used.position.y + int(rows * 0.5)
		var y1 := used.position.y + int(rows)
		for y in range(y0, y1):
			for x in range(0, img.get_width(), 2):
				var c := img.get_pixel(x, y)
				if c.a > 0.5:
					counts[c] = int(counts.get(c, 0)) + 1
		var best := 0
		for c in counts:
			if int(counts[c]) > best:
				best = int(counts[c])
				robe = c
	_kneel_cache[id] = [used, robe]
	return _kneel_cache[id]


func _tinted(c: Color, tint: Color) -> Color:
	return Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, c.a * tint.a)


func _draw_person(who: int, tint: Color) -> void:
	var robe := FOE_ROBE
	var sash := Color("7a2a2a")
	if who == 0:
		robe = PlayerLook.ROGUE_ROBE
		sash = PlayerLook.SASH_COLORS["neutral"]
		if GameState.player != null and GameState.data != null:
			var look := PlayerLook.of(GameState.player, GameState.data)
			robe = look["robe"]
			sash = look["sash"]
	draw_rect(Rect2(-14, -52, 28, 38), _tinted(robe, tint))
	draw_rect(Rect2(-14, -36, 28, 5), _tinted(sash, tint))
	draw_rect(Rect2(-9, -14, 7, 14), _tinted(robe.darkened(0.3), tint))
	draw_rect(Rect2(2, -14, 7, 14), _tinted(robe.darkened(0.3), tint))
	draw_circle(Vector2(0, -62), 10.0, _tinted(Color("e0b890"), tint))


func _draw_beast(tint: Color) -> void:
	var fur := Color("6b5a48")
	draw_rect(Rect2(-26, -38, 52, 22), _tinted(fur, tint))
	draw_circle(Vector2(-26, -34), 11.0, _tinted(fur.lightened(0.08), tint))
	for x in [-22.0, -10.0, 10.0, 20.0]:
		draw_rect(Rect2(x, -16, 6, 16), _tinted(fur.darkened(0.3), tint))
	draw_rect(Rect2(24, -42, 12, 5), _tinted(fur, tint))
