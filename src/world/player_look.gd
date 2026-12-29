class_name PlayerLook
extends RefCounted
## Placeholder appearance of a character on the world map (VIS-001): robe color
## from the sect (sects.json robe_color), sash color from the alignment tier and
## an aura that grows with the cultivation realm. Pure: reads state, no nodes.

const ROGUE_ROBE := Color("6e5a46")
const SASH_COLORS := {
	"demonic": Color("c0182b"),
	"evil": Color("8a3a8a"),
	"neutral": Color("9a9a9a"),
	"virtuous": Color("8fd18f"),
	"righteous": Color("f2e3a0"),
}
## Aura color at the first cultivated realm and at MAX_AURA_RINGS and beyond.
const AURA_LOW := Color("9fe3ff")
const AURA_HIGH := Color("ffd76a")
const MAX_AURA_RINGS := 4
## GFX-252: collar and hem trim by sect rank (index = rank - 1, the last entry for higher ranks): silver, gold, jade.
const RANK_TRIM: Array[Color] = [Color("c8d0d8"), Color("e8c76a"), Color("6fd3a8")]
const SKIN := Color("e8c9a0")
const HAIR := Color("2a2018")


## The pack sheet prefix of the player's world sprite: "player_f_" for a woman when mapped, else "player_" (GFX-342).
## The duel stage and the sect vignettes use it too, so the player is the same figure there.
static func sheet_prefix(c: CharacterData) -> String:
	if c != null and not c.is_rogue():  # GFX-351: a member walks in their sect's sheet
		var sid := String(c.sect.get("id", ""))
		if c.gender == "female" and Sprites.frame("player_f_%s_right" % sid, 0) != null:
			return "player_f_%s_" % sid
		if Sprites.frame("player_%s_right" % sid, 0) != null:
			return "player_%s_" % sid
	if c != null and c.gender == "female" and Sprites.frame("player_f_right", 0) != null:
		return "player_f_"
	return "player_"


## GFX-318/342/351: the sprite key for a facing (moved here from Player so UI stages can share it without autoloads).
static func sprite_key(vel: Vector2, dir: String, gender: String = "", sect_prefix: String = "") -> String:
	var prefixes: Array[String] = ["player_"]
	if gender == "female":
		prefixes = ["player_f_", "player_"]
	if sect_prefix != "" and sect_prefix not in prefixes:  # GFX-351: PlayerLook.sheet_prefix of a sect member
		prefixes.push_front(sect_prefix)
	for prefix in prefixes:
		if vel == Vector2.ZERO and Sprites.frame(prefix + "idle_" + dir, 0) != null:
			return prefix + "idle_" + dir
		if Sprites.frame(prefix + dir, 0) != null:
			return prefix + dir
	return "player_" + dir


## GFX-342: the pack Faceset of the player's sheet for their gender (`player_f_down` for a woman, `player_down` otherwise);
## null when the pack is absent. Aura rings are not drawn around it (the world sprite carries them).
static func face(c: CharacterData) -> Texture2D:
	var key := "player_down"
	if c.gender == "female" and Sprites.texture("player_f_down") != null:
		key = "player_f_down"
	return Sprites.faceset_for_key(key)


## GFX-342: one picture of the player for every screen: the pack face, else the generated figure facing `dir`.
static func portrait(c: CharacterData, data: GameData, dir: String = "down") -> Texture2D:
	var f := face(c)
	return f if f != null else PixelFigure.frame(of(c, data), dir, 0)


## Shows `tex` in a TextureRect: a pack face at integer `zoom`, a generated figure kept-aspect in the box `fig_zoom` x its size.
static func show_in(rect: TextureRect, tex: Texture2D, zoom: int, fig_zoom: int) -> void:
	rect.texture = tex
	if tex != null and tex.get_size().x >= 30:  # a pack faceset (PortraitBox.FACE_MIN)
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_SCALE
		rect.custom_minimum_size = tex.get_size() * zoom
	else:
		rect.expand_mode = TextureRect.EXPAND_KEEP_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.custom_minimum_size = Vector2(PixelFigure.SIZE * fig_zoom)


## {robe, sash, skin, hair, style ("bun"/"long"), aura_rings: int, aura: Color}. Mortals have no aura.
static func of(c: CharacterData, data: GameData) -> Dictionary:
	var robe := ROGUE_ROBE
	if not c.is_rogue():
		var sect: SectDef = data.sects.get(String(c.sect.get("id", "")))
		if sect != null and sect.robe_color != "":
			robe = Color(sect.robe_color)
	var trim := Color(0, 0, 0, 0)
	if not c.is_rogue():
		var rank := int(c.sect.get("rank", 0))
		if rank >= 1:
			trim = RANK_TRIM[mini(rank, RANK_TRIM.size()) - 1]
	var tier_id := String(Alignment.tier(c.alignment, data).get("id", "neutral"))
	var rings := mini(c.realm_index, MAX_AURA_RINGS)
	var t := 0.0 if rings <= 1 else float(rings - 1) / float(MAX_AURA_RINGS - 1)
	return {
		"robe": robe,
		"trim": trim,
		"sash": SASH_COLORS.get(tier_id, SASH_COLORS["neutral"]),
		"skin": SKIN,
		"hair": HAIR,
		"style": "long" if c.gender == "female" else "bun",
		"aura_rings": rings,
		"aura": AURA_LOW.lerp(AURA_HIGH, t),
		"sheet": sheet_prefix(c),  # GFX-544: which pack sheet the world sprite uses, so staged windows seat the same figure
	}
