class_name PlaceArt
extends RefCounted
## Placeholder art for world places (VIS-003), drawn in the place's _draw():
## one look per regions.json place type plus "npc" and "abode" (VIS-004 added
## clinic, orphanage, secret realm, auction, inheritance and abode; FAM-011 the
## family home). Shapes scale
## with the place's size and are tinted with its color. `active` brightens kinds
## that have a live state (an open secret realm). Unknown kinds draw a plain box.

## Kinds with their own look; anything else is a plain box.
const KINDS := ["meditation", "merchant", "workshop", "sect_hall", "travel", "gather", "fishing", "field_plot", "explore", "deed_giver", "npc",
	"camp", "clinic", "orphanage", "secret_realm", "auction", "inheritance", "bounty_board", "abode", "family_home", "shrine", "well", "coop"]
const OUTLINE := Color("2a2018")
const WOOD := Color("6b4a2e")
const STONE := Color("8d8a82")


static func draw(ci: CanvasItem, kind: String, size: Vector2, color: Color, active: bool = false, place_name: String = "", style: String = "thatch", winter: bool = false) -> void:
	var h := size / 2.0
	# GFX-021: PixelPlace kinds are drawn as pixel art, base on the place rect's lower edge (the vector
	# functions below for those kinds are unused while PixelPlace supports them).
	if PixelPlace.supports(kind):
		var tex := PixelPlace.texture(kind, size, color, active, place_name, style, winter)
		var px := Vector2(tex.get_size()) * float(Sprites.scale())
		if PixelPlace.is_building(kind):
			contact_shadow(ci, Vector2(0, h.y), px.x)
		ci.draw_texture_rect(tex, Rect2(Vector2(-px.x / 2.0, h.y - px.y), px), false)
		return
	match kind:
		"meditation":
			_meditation(ci, h, color)
		"merchant":
			_merchant(ci, h, color)
		"workshop":
			_workshop(ci, h, color)
		"sect_hall":
			_sect_hall(ci, h, color)
		"travel":
			_gate(ci, h, color)
		"gather":
			_herb_patch(ci, h, color)
		"fishing":
			_jetty(ci, h, color)
		"explore":
			_cave(ci, h, color)
		"deed_giver", "npc":
			_figure(ci, h, color)
		"camp":
			_camp(ci, h, color)
		"clinic":
			_clinic(ci, h, color)
		"orphanage":
			_temple(ci, h, color)
		"secret_realm":
			_rift(ci, h, color, active)
		"auction":
			_auction_hall(ci, h, color)
		"bounty_board":
			_notice_board(ci, h, color)
		"inheritance":
			_stele(ci, h, color)
		"shrine":
			_stele(ci, h, color)  # the live stage art is Shrine.draw_generated_art (GFX-081)
		"coop":
			_coop(ci, h, color)
		"well":
			_bucket(ci, h, color)  # the well itself is the solid landmark beside it
		"abode":
			_cave_dwelling(ci, h, color)
		"family_home":
			_family_home(ci, h, color)
		_:
			ci.draw_rect(Rect2(-h, size), color)
			ci.draw_rect(Rect2(-h, size), color.darkened(0.5), false, 2.0)


## QA-261: the square tree's three stones, offsets from the tree foot; their bottoms stay above the road below the square.
## Half the pixel scale: full-size stones would reach the road and the neighbouring plots.
const SQUARE_STONE_SCALE := 0.5
const SQUARE_STONE_SPOTS: Array[Vector2] = [Vector2(-50, 6), Vector2(48, 8)]  # GFX-360: two beside the trunk, not litter


## GFX-333: a woods site (explore_woods*) drawn as 2-3 of the region's pack trees in a tight seeded group inside the
## place rect, bottoms on the rect's lower half, back to front. False (nothing drawn) when no pack tree resolves.
static func draw_tree_group(ci: CanvasItem, kind: String, size: Vector2, region_id: String, season: String, seed: int) -> bool:
	var spots := tree_group_spots(kind, size, region_id, season, seed)
	for s: Dictionary in spots:
		var px: Vector2 = s["px"]
		var p: Vector2 = s["pos"]
		contact_shadow(ci, p, px.x * 0.6)
		ci.draw_texture_rect(s["tex"], Rect2(p - Vector2(px.x / 2.0, px.y), px), false)
	return not spots.is_empty()


## GFX-333: the trees of that group: {tex, px (drawn size), pos (bottom centre)}, back to front; empty when not a woods site.
static func tree_group_spots(kind: String, size: Vector2, region_id: String, season: String, seed: int) -> Array[Dictionary]:
	var spots: Array[Dictionary] = []
	if not kind.begins_with("explore_woods") or region_id == "" or season == "":
		return spots
	var texes: Array[Texture2D] = []
	var kinds: Array[String] = ["pine", "round"]
	if region_id == "misty_forest" and season == "Winter":  # GFX-407: dark pines and bare crowns, not white puffs
		kinds = ["pine_green", "round_bare"]
	for tk in kinds:
		var t := Sprites.for_place("decor_tree_" + tk, region_id, season)
		if t != null:
			texes.append(t)
	if texes.is_empty():
		return spots
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var k := float(Sprites.scale())
	var n := 3 if size.x >= 150.0 else 2
	var h := size / 2.0
	for i in n:
		var t: Texture2D = texes[(i + rng.randi() % 2) % texes.size()]
		var px := Vector2(t.get_size()) * k
		var fx := (float(i) + 0.5) / float(n) - 0.5
		var x := clampf(fx * size.x * 0.8 + rng.randf_range(-6.0, 6.0), -h.x + px.x / 2.0, h.x - px.x / 2.0)
		var y := h.y - 4.0 - (rng.randf_range(0.0, 10.0) if i % 2 == 1 else 0.0)
		spots.append({"tex": t, "px": px, "pos": Vector2(x, y)})
	spots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["pos"].y < b["pos"].y)
	return spots


## GFX-333: the pack stones of a rubble place (centred rect coordinates); empty when the region has no `decor_rock` sprite.
static func rubble_rects(size: Vector2, region_id: String, season: String, seed: int) -> Array[Rect2]:
	var tex := Sprites.for_place("decor_stone", region_id, season)
	if tex == null or region_id == "":
		var none: Array[Rect2] = []
		return none
	return Scenery.rock_cluster(Rect2(-size / 2.0, size), tex.get_size(), Sprites.scale(), seed)


## GFX-357: small pack stones (1x, two variants, jittered 4-10 px) along the riser (lower edge) of a terrace band polygon, seeded;
## at most 2 of a key per line, [{tex, rect}]. Empty when the region has no stone sprite.
static func ledge_stones(poly: PackedVector2Array, seed_value: int, region_id: String, season: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var a := Sprites.for_place("decor_stone", region_id, season)
	if a == null or poly.size() < 4 or region_id == "":
		return out
	var b: Texture2D = a if Scenery.is_snowy(season) else Sprites.for_place("decor_stone_alt", region_id, season)
	var half := poly.size() / 2
	var left := poly[0].x
	var right := poly[half - 1].x
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x := left + rng.randf_range(0.0, 8.0)
	var i := 0
	while x < right - 6.0:
		var tex: Texture2D = a if i % 2 == 0 else b
		var sz := tex.get_size() * (1.0 if i % 3 != 2 else 0.75)
		var y := _poly_y_at(poly, half, x) - sz.y + rng.randf_range(-3.0, 5.0)
		out.append({"tex": tex, "rect": Rect2(Vector2(x - sz.x / 2.0, y), sz)})
		x += sz.x + rng.randf_range(30.0, 48.0)  # GFX-426: wider gaps, a few stones per riser not a scatter; a gap or two between stones: never a continuous row
		i += 1
	return out


static func _poly_y_at(poly: PackedVector2Array, half: int, x: float) -> float:
	var best := poly[half].y
	var bd := INF
	for q in range(half, poly.size()):
		var d := absf(poly[q].x - x)
		if d < bd:
			bd = d
			best = poly[q].y
	return best


## GFX-349c: a round isle: an earth blob (drawn by `draw_isle`) with 5 pack grass tufts and one flower on it; seeded.
## Returns [{rect: Rect2 (centre-relative), key: String}].
static func isle_tufts(size: Vector2, region_id: String, season: String, seed: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in 6:
		var kind := "decor_flower" if i == 5 else "decor_grass"
		var tex := Sprites.for_place(kind, region_id, season)
		if tex == null:
			continue
		var px := tex.get_size() * (1.0 if kind == "decor_flower" else float(Sprites.scale()))  # GFX-422: a flower is drawn 1x
		var a := TAU * (float(i) + rng.randf_range(-0.2, 0.2)) / 6.0
		var r := 0.0 if i == 5 else 0.55
		var c := Vector2(cos(a) * size.x * 0.4 * r, sin(a) * size.y * 0.32 * r)
		out.append({"rect": Rect2(c - Vector2(px.x / 2.0, px.y * 0.8), px), "key": kind, "tex": tex})
	return out


## GFX-437: the isle's water ring (first entry, {water, c, r}) and lotus pads round it ({c, r}); the last pad is a pale bloom. Seeded.
static func isle_pads(size: Vector2, seed: int) -> Array[Dictionary]:
	var h := size / 2.0
	var out: Array[Dictionary] = [{"water": true, "c": Vector2(0, 3), "r": h * Vector2(0.98, 0.8)}]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 31
	for i in 7:
		var a := TAU * (float(i) + rng.randf_range(-0.2, 0.2)) / 7.0
		var rr := Vector2(cos(a) * h.x * 0.82, sin(a) * h.y * 0.66 + 3.0)
		out.append({"c": rr, "r": Vector2(4.0, 3.0) if i == 3 else Vector2(7.0, 4.5), "bloom": i == 3})
	return out


static func draw_isle(ci: CanvasItem, size: Vector2, region_id: String, season: String, seed: int) -> void:
	var h := size / 2.0
	for p: Dictionary in isle_pads(size, seed):  # GFX-437: a water ring with lotus pads, behind the earth
		if p.get("water", false):
			ragged_ellipse(ci, p["c"], p["r"], Color("2a3d3a"), seed + 7)
		else:
			ragged_ellipse(ci, p["c"], p["r"], Color("4c7a3c") if not p.get("bloom", false) else Color("f1dce6"), seed + 9)
	ragged_ellipse(ci, Vector2(0, 4), h * Vector2(0.62, 0.5), Color(0.2, 0.15, 0.1, 0.55), seed)
	ragged_ellipse(ci, Vector2.ZERO, h * Vector2(0.6, 0.48), Color("5a4a30"), seed + 1)
	ragged_ellipse(ci, Vector2(0, -2), h * Vector2(0.5, 0.38), Color("4f6a3a"), seed + 2)
	for t: Dictionary in isle_tufts(size, region_id, season, seed):
		ci.draw_texture_rect(t["tex"], t["rect"], false)


## GFX-363: tufts (grass and flowers) scattered over an oval of `size`, seeded; each {tex, rect (centred coordinates), front (y > 0)}.
## The first `flowers` of the `count` are flower sprites; `ring` true places them on a ring round the centre instead of inside.
static func scatter_tufts(size: Vector2, region_id: String, season: String, seed: int, count: int, flowers: int, ring: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var k := float(Sprites.scale())
	for i in count:
		var tex := Sprites.for_place("decor_flower" if i < flowers else "decor_grass", region_id, season)
		if tex == null:
			continue
		var px := tex.get_size() * (1.0 if i < flowers or season == "Winter" else k)  # GFX-422: a flower is drawn 1x (16 px); Winter sprigs too
		var a := TAU * (float(i) + rng.randf_range(-0.2, 0.2)) / float(count)
		var rr := 0.9 if ring else sqrt(rng.randf_range(0.1, 0.85))
		var c := Vector2(cos(a) * size.x * 0.42 * rr, sin(a) * size.y * 0.36 * rr)
		out.append({"tex": tex, "rect": Rect2(c - Vector2(px.x / 2.0, px.y * 0.8), px), "front": c.y > 0.0})
	return out


## GFX-363: the trees of a woods site that stay clear of the trail down its middle (|x| >= 24).
static func trail_clear_trees(size: Vector2, region_id: String, season: String, seed: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: Dictionary in tree_group_spots("explore_woods", size, region_id, season, seed):
		if absf((s["pos"] as Vector2).x) >= 24.0:
			out.append(s)
	return out


## GFX-363: Deep Woods: a dark undergrowth patch, a dirt trail running up into it from the lower edge, shaded tufts, the
## trees either side and a small signpost at the trail mouth. False (nothing drawn) when the region has no tree sprite.
static func draw_deep_woods(ci: CanvasItem, size: Vector2, region_id: String, season: String, seed: int) -> bool:
	if region_id == "" or season == "" or tree_group_spots("explore_woods", size, region_id, season, seed).is_empty():
		return false
	var h := size / 2.0
	var uc := undergrowth_colors(season)
	ragged_ellipse(ci, Vector2(0, h.y * 0.1), h * Vector2(0.95, 0.8), uc[0], seed)
	ragged_ellipse(ci, Vector2(0, h.y * 0.1), h * Vector2(0.8, 0.62), uc[1], seed + 1)
	var trail := Rect2(-9, -h.y * 0.3, 18, h.y * 1.3)
	var psc := float(Sprites.scale())
	var ptex := GroundTiles.path_texture(Color("7a6244"), region_id, Vector2i(ceili(trail.size.x / psc), ceili(trail.size.y / psc)), GroundTiles.ground_season(season, {}), "grass")
	ci.draw_texture_rect(ptex, trail, false)
	for t: Dictionary in scatter_tufts(size, region_id, season, seed, 7, 0, false):
		ci.draw_texture_rect(t["tex"], t["rect"], false, Color(0.55, 0.72, 0.58) if season == "Spring" or season == "Summer" else Color(0.85, 0.85, 0.85))
	for s: Dictionary in trail_clear_trees(size, region_id, season, seed):
		var px: Vector2 = s["px"]
		var p: Vector2 = s["pos"]
		contact_shadow(ci, p, px.x * 0.6)
		ci.draw_texture_rect(s["tex"], Rect2(p - Vector2(px.x / 2.0, px.y), px), false)
	draw_signpost(ci, Vector2(18, h.y - 2.0))
	return true


## GFX-363: a small wooden signpost (post and board) standing at `base`.
static func draw_signpost(ci: CanvasItem, base: Vector2) -> void:
	contact_shadow(ci, base, 14.0)
	ci.draw_rect(Rect2(base + Vector2(-2, -22), Vector2(4, 22)), Color("4f3d26"))
	ci.draw_rect(Rect2(base + Vector2(-9, -26), Vector2(18, 9)), Color("8a6a40"))
	ci.draw_rect(Rect2(base + Vector2(-9, -26), Vector2(18, 9)), OUTLINE, false, 1.0)
	ci.draw_rect(Rect2(base + Vector2(-6, -22), Vector2(10, 2)), Color("4f3d26"))


## GFX-488: trampled earth in front of a beast's den (drawn before the rocks, so the front stones sit on it).
static func draw_den_ground(ci: CanvasItem, size: Vector2, season: String, seed_value: int) -> void:
	var earth := Color("7a6a58") if season != "Winter" else Color("a9aeb2")
	var at := Vector2(0.0, size.y * 0.2)
	ci.draw_colored_polygon(Scenery.shadow_blob(at, Vector2(size.x * 0.34, 12.0), seed_value), Color(earth, 0.75))
	ci.draw_colored_polygon(Scenery.shadow_blob(at + Vector2(6, 3), Vector2(size.x * 0.2, 7.0), seed_value + 1), Color(earth.darkened(0.2), 0.7))


## GFX-488: the den mouth between the rocks (a dark arch), then bone and antler bits on the earth.
static func draw_den_mouth(ci: CanvasItem, size: Vector2, season: String, seed_value: int) -> void:
	var px := float(Sprites.scale())
	var base := Vector2(0.0, size.y * 0.08)
	var arch := PackedVector2Array()
	var w := px * 7.0
	var h := px * 6.0
	for i in 9:
		var a := PI + PI * float(i) / 8.0
		arch.append(base + Vector2(cos(a) * w / 2.0, sin(a) * h))
	ci.draw_colored_polygon(arch, Color("141b1b"))
	ci.draw_polyline(arch, Color("0a0f10"), 1.0)
	var bone := Color("e8e2d0")
	var shade := Color("b9b19c")
	for b: Dictionary in Scenery.den_bones(Rect2(Vector2(-size.x * 0.3, size.y * 0.16), Vector2(size.x * 0.6, size.y * 0.12)), seed_value):
		var p: Vector2 = b["pos"]
		var n: int = b["len"]
		var d := Vector2(0, 1) if bool(b["vertical"]) else Vector2(1, 0)
		ci.draw_line(p + Vector2(0, 1), p + Vector2(0, 1) + d * float(n), shade, 2.0)
		ci.draw_line(p, p + d * float(n), bone, 2.0)
		ci.draw_rect(Rect2(p + d * float(n) - Vector2(1, 1), Vector2(3, 3)), bone)


## GFX-363: Herb Valley's glade: a light grass oval with herb tufts and flowers, no trees.
static func draw_glade(ci: CanvasItem, size: Vector2, region_id: String, season: String, seed: int) -> bool:
	if region_id == "" or season == "" or Sprites.for_place("decor_grass", region_id, season) == null:
		return false
	var h := size / 2.0
	ragged_ellipse(ci, Vector2(0, 2), h * Vector2(0.96, 0.8), Color(0.18, 0.3, 0.14, 0.4), seed)
	ragged_ellipse(ci, Vector2.ZERO, h * Vector2(0.92, 0.74), (Color(0.8, 0.86, 0.86, 0.75) if season == "Winter" else (Color(0.62, 0.56, 0.28, 0.75) if season == "Autumn" else Color(0.52, 0.72, 0.36, 0.75))), seed + 1)
	for t: Dictionary in scatter_tufts(size, region_id, season, seed, 11, 4, false):
		ci.draw_texture_rect(t["tex"], t["rect"], false)
	if season == "Winter":  # GFX-414: green sprigs poking through the snow, so the valley still reads as a herb place
		for r: Rect2 in winter_sprigs(size, seed):
			ci.draw_rect(r, Color("4a7f4b"))
			ci.draw_rect(Rect2(r.position + Vector2(1, -2), Vector2(1, 2)), Color("74a334"))
	return true


## GFX-414: 7 seeded 3x2 px green sprig bases inside the glade oval (centred coordinates). Pure.
static func winter_sprigs(size: Vector2, seed: int) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 77
	for i in 7:
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf()) * 0.8
		var c := Vector2(cos(a) * size.x * 0.5 * d, sin(a) * size.y * 0.5 * d)
		out.append(Rect2(c.round(), Vector2(3, 2)))
	return out


## GFX-363: Mossy Clearing's carpet under the sitting stone: a moss-green oval.
static func draw_moss_carpet(ci: CanvasItem, size: Vector2, seed: int, season: String = "") -> void:
	var h := size / 2.0
	var c := moss_colors(season)
	ragged_ellipse(ci, Vector2(0, h.y * 0.25), h * Vector2(0.95, 0.62), c[0], seed)
	ragged_ellipse(ci, Vector2(0, h.y * 0.2), h * Vector2(0.82, 0.5), c[1], seed + 1)


## GFX-369: [rim, fill] of the moss carpet per season: snow-dusted pale in Winter, olive-brown in Autumn.
static func moss_colors(season: String) -> Array[Color]:
	match season:
		"Winter":
			return [Color(0.55, 0.62, 0.66, 0.4), Color(0.86, 0.9, 0.92, 0.85)]
		"Autumn":
			return [Color(0.3, 0.26, 0.12, 0.45), Color(0.5, 0.45, 0.2, 0.8)]
	return [Color(0.2, 0.34, 0.16, 0.45), Color(0.31, 0.5, 0.25, 0.8)]


## GFX-369: [outer, inner] undergrowth colours of Deep Woods per season (snow-grey in Winter, warm brown in Autumn).
static func undergrowth_colors(season: String) -> Array[Color]:
	match season:
		"Winter":
			return [Color(0.62, 0.7, 0.74, 0.5), Color(0.78, 0.84, 0.87, 0.55)]
		"Autumn":
			return [Color(0.22, 0.17, 0.09, 0.55), Color(0.17, 0.13, 0.07, 0.6)]
	return [Color(0.1, 0.2, 0.12, 0.55), Color(0.08, 0.16, 0.1, 0.6)]


## GFX-363: the ring of small flowers and tufts round the stone (5 pieces; `front` ones are drawn over the stone).
static func moss_ring(size: Vector2, region_id: String, season: String, seed: int) -> Array[Dictionary]:
	return scatter_tufts(Vector2(size.x, size.y * 0.8), region_id, season, seed, 5, 3, true)


## GFX-349b: eight pack stones in a ring (centred rect coordinates, ring radius 0.42 of the place) for a rift's base,
## back to front; empty when the region has no stone sprite.
static func stone_ring_rects(size: Vector2, region_id: String, season: String, seed: int) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var tex := Sprites.for_place("decor_stone", region_id, season)
	if tex == null or region_id == "":
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var px := tex.get_size() * float(Sprites.scale())
	for i in 8:
		var a := TAU * (float(i) + rng.randf_range(-0.15, 0.15)) / 8.0
		var c := Vector2(cos(a) * size.x * 0.42, sin(a) * size.y * 0.36 + size.y * 0.1)
		out.append(Rect2(c - Vector2(px.x / 2.0, px.y), px))
	out.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.end.y < b.end.y)
	return out


## GFX-349d: small pack stones (drawn at 1x, so about 16 px) in a ring of radius `r` round `c` for the village well;
## back to front, empty when `key` does not resolve. Pure.
static func well_ring_rects(c: Vector2, r: float, key: String) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var tex := Sprites.texture(key)
	if tex == null:
		return out
	var px := tex.get_size()
	for i in 8:
		var a := TAU * float(i) / 8.0
		out.append(Rect2(c + Vector2(cos(a) * r * 0.8, sin(a) * r * 0.45) - Vector2(px.x / 2.0, px.y * 0.8), px))
	out.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.end.y < b.end.y)
	return out


## GFX-349b: a boulder cluster of the region's pack stones with 3-5 pack gems set on it, seeded (centred rect coordinates).
## Returns {"stones": Array[Rect2], "gems": Array[{"key": String, "rect": Rect2}]}; stones empty when the region has none.
static func crystal_vein_layout(size: Vector2, region_id: String, season: String, seed: int) -> Dictionary:
	var stones := rubble_rects(size, region_id, season, seed)
	var gems: Array[Dictionary] = []
	if not stones.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = seed + 11
		var keys := ["place_gem_green", "place_gem_purple", "place_gem_red", "place_gem_yellow"]
		for i in rng.randi_range(3, 5):
			var host: Rect2 = stones[i % stones.size()]
			var key: String = keys[rng.randi() % keys.size()]
			var tex := Sprites.texture(key)
			if tex == null:
				continue
			var px := tex.get_size()  # gems are drawn at 1x: small facets on the 2x boulders
			var p := host.position + Vector2(rng.randf_range(0.0, maxf(host.size.x - px.x, 0.0)), rng.randf_range(0.0, host.size.y * 0.4))
			gems.append({"key": key, "rect": Rect2(p, px)})
	return {"stones": stones, "gems": gems}


## GFX-347: the pack soil tile for `base` ("field_soil" tilled earth, "herb_soil" grass bed): its `_winter` variant when
## snowy, else the plain one; null when the pack has none (callers keep the procedural art).
static func soil_texture(base: String, winter: bool) -> Texture2D:
	return Sprites.texture(base + "_winter") if winter else Sprites.texture(base)


## GFX-375: seeded marks of a small tilled bed in `rect`: {"rows": short furrow Rect2s (uneven length, offset, never
## reaching the edges), "clods": small Rect2s, "weeds": 2-3 tuft base points, "hoe": the hoe's foot point at the lower right}. Pure.
static func tilled_marks(rect: Rect2, seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var rows: Array[Rect2] = []
	var y := rect.position.y + 10.0
	while y < rect.end.y - 12.0:
		var w := rng.randf_range(0.35, 0.7) * rect.size.x
		var x := rect.position.x + 8.0 + rng.randf() * maxf(rect.size.x - 16.0 - w, 0.0)
		rows.append(Rect2(x, y + rng.randf_range(-2.0, 2.0), w, 3.0))
		if rng.randf() < 0.4 and rect.size.x > 60.0:  # a second, shorter piece on the same line
			rows.append(Rect2(rect.position.x + 8.0 + rng.randf() * (rect.size.x * 0.3), y + 7.0, rng.randf_range(0.15, 0.3) * rect.size.x, 3.0))
		y += rng.randf_range(11.0, 16.0)
	var clods: Array[Rect2] = []
	for i in 6:
		clods.append(Rect2(rect.position + Vector2(rng.randf_range(6.0, rect.size.x - 10.0), rng.randf_range(6.0, rect.size.y - 10.0)), Vector2(rng.randi_range(2, 4), 2)))
	var weeds: Array[Vector2] = []
	for i in 3:
		weeds.append(rect.position + Vector2(rng.randf_range(8.0, rect.size.x - 8.0), rng.randf_range(14.0, rect.size.y - 6.0)))
	return {"rows": rows, "clods": clods, "weeds": weeds, "hoe": Vector2(rect.end.x + FENCE_SIDE + 2.0, rect.end.y - 6.0)}


## GFX-383: the three fence runs round a field bed `rect` [top, left, right]; the bottom stays open for the path. The top run
## overhangs both sides, the side runs are `FENCE_SIDE` wide and stand outside the bed, from its top edge to its bottom edge. Pure.
const FENCE_SIDE := 6.0
static func fence_segments(rect: Rect2) -> Array[Rect2]:
	return [
		Rect2(rect.position.x - FENCE_SIDE, rect.position.y - 14.0, rect.size.x + FENCE_SIDE * 2.0, 16.0),
		Rect2(rect.position.x - FENCE_SIDE, rect.position.y, FENCE_SIDE, rect.size.y),
		Rect2(rect.end.x, rect.position.y, FENCE_SIDE, rect.size.y),
	]


## GFX-352: suffixes of the rim pieces of a soil bed, keyed `<base><suffix>` (+ `_winter`): corners, edges; the centre is `<base>`.
const SOIL_RIM: Array[String] = ["_nw", "_n", "_ne", "_w", "_e", "_sw", "_s", "_se"]


## GFX-352: the rim texture `suffix` ("" = the inner tile) of soil bed `base`, null when the pack lacks it.
static func soil_piece(base: String, suffix: String, winter: bool) -> Texture2D:
	return Sprites.texture(base + suffix + ("_winter" if winter else ""))


## GFX-352: the SOIL_RIM suffix of cell (i, j) in a cols x rows bed ("_nw", "_n", ..., "" for an inner cell).
static func rim_suffix(i: int, j: int, cols: int, rows: int) -> String:
	var sx := "w" if i == 0 else ("e" if i == cols - 1 else "")
	var sy := "n" if j == 0 else ("s" if j == rows - 1 else "")
	return "" if sx + sy == "" else "_" + sy + sx


## GFX-352: true when every rim piece of the soil bed `base` resolves (so draw_soil can draw a grass rim).
static func has_soil_rim(base: String, winter: bool) -> bool:
	for suffix in SOIL_RIM:
		if soil_piece(base, suffix, winter) == null:
			return false
	return true


## GFX-352: crop sprite for a drawn crop `style` (field styles sprout/tall/golden, plot stages sprout/young/leafy/ripe):
## {"tex": Texture2D, "tint": Color}. Golden and ripe crops reuse the tall plant tinted gold.
static func crop_sprite(style: String) -> Dictionary:
	var key := "crop_tall"
	var tint := Color.WHITE
	match style:
		"sprout":
			key = "crop_sprout"
		"young":
			key = "crop_young"
		"golden":
			key = "crop_young"
			tint = Color(1.0, 0.82, 0.38)
		"ripe":
			key = "crop_tall"
			tint = Color(1.0, 0.86, 0.45)
	return {"tex": Sprites.texture(key), "tint": tint, "scale": Sprites.scale_for(key)}


## GFX-352: thins the layout's crop positions (8 px apart) to a 16-px grid of sprites with a seeded gap here and there.
static func crop_kept(p: Vector2, origin: Vector2, seed: int) -> bool:
	var cx := int(floor((p.x - origin.x) / 8.0))
	var cy := int(floor((p.y - origin.y) / 8.0))
	return cy % 2 == 0 and cx % 2 == 0 and (cx * 7 + cy * 13 + seed) % 9 != 0


## GFX-352: draws one crop sprite standing at `base` (bottom centre); false when the pack has no sprite.
static func draw_crop(ci: CanvasItem, base: Vector2, style: String) -> bool:
	var c := crop_sprite(style)
	var tex: Texture2D = c["tex"]
	if tex == null:
		return false
	var px := tex.get_size() * float(c["scale"])
	ci.draw_texture_rect(tex, Rect2(base - Vector2(px.x / 2.0, px.y), px), false, c["tint"])
	return true


## GFX-371: true when `rect` holds at least 4x4 soil cells, so the grass rim leaves a real interior.
static func soil_rim_fits(rect: Rect2, tex: Texture2D) -> bool:
	var step := tex.get_size() * float(Sprites.scale())
	return int(ceil((rect.size.x - 0.01) / step.x)) >= 4 and int(ceil((rect.size.y - 0.01) / step.y)) >= 4


## GFX-347: tiles `tex` over `rect` at the world's integer pixel scale (partial tiles are cropped, never stretched).
## GFX-352: with `bed` (a soil base such as "field_soil") whose rim pieces exist, the outer ring of cells is the grass-edged
## rim, the last column/row keeping its far side (so the rim is never cropped away).
static func draw_soil(ci: CanvasItem, rect: Rect2, tex: Texture2D, winter: bool = false, seed: int = 0, bed: String = "") -> void:
	var k := float(Sprites.scale())
	var step := tex.get_size() * k
	var cols := maxi(int(ceil((rect.size.x - 0.01) / step.x)), 1)
	var rows := maxi(int(ceil((rect.size.y - 0.01) / step.y)), 1)
	# GFX-349d: a bed with no interior cell (a small plot) would be all bright grass rim: plain earth then
	# GFX-371: and a bed under 4x4 cells (the 84x96 spare field) is plain earth too: a 3-cell bed was all rim round one cell
	var rim := bed != "" and has_soil_rim(bed, winter) and soil_rim_fits(rect, tex)
	for j in rows:
		var y := rect.position.y + j * step.y
		var h := minf(step.y, rect.end.y - y)
		for i in cols:
			var x := rect.position.x + i * step.x
			var w := minf(step.x, rect.end.x - x)
			var t := tex
			if rim:
				var suffix := rim_suffix(i, j, cols, rows)
				if suffix != "":
					var piece := soil_piece(bed, suffix, winter)
					if piece != null:
						t = piece
			var src := Rect2(Vector2.ZERO, Vector2(w, h) / k)
			if rim and i == cols - 1 and cols > 1:
				src.position.x = (step.x - w) / k
			if rim and j == rows - 1 and rows > 1:
				src.position.y = (step.y - h) / k
			ci.draw_texture_rect_region(t, Rect2(x, y, w, h), src)
	if winter:  # GFX-354: short seeded drifts on the earth (never bars across furrows)
		for d in winter_drifts(rect, seed, k / 2.0):
			var dr: Rect2 = d
			ci.draw_rect(dr, Color(0.93, 0.96, 1.0, 0.9))
			ci.draw_rect(Rect2(dr.position + Vector2(k, dr.size.y - k), Vector2(maxf(dr.size.x - 2.0 * k, 0.0), k)), Color(0.85, 0.9, 0.97, 0.7))


## GFX-354: the winter drift rects over a soil `rect`: 8-24 px long, 2-6 px tall, at most one per 16x16 cell, about
## two cells in five bare earth. Pure and seeded, so a test can read the same rects the drawing uses.
static func winter_drifts(rect: Rect2, seed: int, scale_factor: float = 1.0) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var cols := maxi(int(ceil(rect.size.x / 16.0)), 1)
	var rows := maxi(int(ceil(rect.size.y / 16.0)), 1)
	for j in rows:
		for i in cols:
			if rng.randf() < 0.4:
				continue
			var w := float(rng.randi_range(8, 24)) * scale_factor  # GFX-354b: follows the soil scale
			var h := float(rng.randi_range(2, 6)) * scale_factor
			var cell := Rect2(rect.position + Vector2(i, j) * 16.0, Vector2(16, 16))
			var x := cell.position.x + rng.randf() * 16.0
			var y := cell.position.y + rng.randf() * 10.0
			var r := Rect2(x, y, w, h)
			r.size.x = minf(r.size.x, rect.end.x - r.position.x)
			r.size.y = minf(r.size.y, rect.end.y - r.position.y)
			if r.size.x >= 4.0 and r.size.y >= 2.0:
				out.append(r)
	return out


## GFX-349d: 3-4 earth patches (inside `rect`) that mark a herb bed without a flat fill; pure and seeded.
static func bed_patches(rect: Rect2, seed: int) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in rng.randi_range(3, 4):
		var w := rng.randf_range(0.25, 0.4) * rect.size.x
		var h := rng.randf_range(0.3, 0.45) * rect.size.y
		var p := Vector2(rng.randf_range(rect.position.x, rect.end.x - w), rng.randf_range(rect.position.y, rect.end.y - h))
		out.append(Rect2(p, Vector2(w, h)))
	return out


## GFX-347: pack grass tufts scattered over a herb bed `rect` (seeded), bottoms inside the rect.
static func draw_bed_tufts(ci: CanvasItem, rect: Rect2, region_id: String, season: String, seed: int, count: int = -1) -> void:
	var tuft := Sprites.for_place("decor_grass", region_id, season)
	var bloom := Sprites.for_place("decor_flower", region_id, season)
	if tuft == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var k := float(Sprites.scale())
	var n := count if count > 0 else clampi(int(rect.size.x * rect.size.y / 1400.0), 3, 9)
	for i in n:
		var t: Texture2D = bloom if bloom != null and i % 3 == 2 else tuft
		var px := t.get_size() * (1.0 if t == bloom else k)  # GFX-422: a flower is drawn 1x
		var p := Vector2(rng.randf_range(rect.position.x + px.x / 2.0, rect.end.x - px.x / 2.0), rng.randf_range(rect.position.y + px.y, rect.end.y))
		ci.draw_texture_rect(t, Rect2(p - Vector2(px.x / 2.0, px.y), px), false)


## GFX-100: a soft 2-step ground shadow under a building base (`base` = bottom-centre), 1.1x the footprint wide.
static func contact_shadow(ci: CanvasItem, base: Vector2, width: float) -> void:
	var seed_value := int(base.x) * 31 + int(base.y)
	ci.draw_colored_polygon(Scenery.shadow_blob(base + Vector2(0, 1), Vector2(width * 0.55, 4.0), seed_value), Color(0, 0, 0, 0.12))
	ci.draw_colored_polygon(Scenery.shadow_blob(base + Vector2(0, 1), Vector2(width * 0.46, 3.0), seed_value + 1), Color(0, 0, 0, 0.2))


## Ellipse filled (or outlined with width > 0) centered at `center`.
static func ellipse(ci: CanvasItem, center: Vector2, radii: Vector2, color: Color, width: float = -1.0) -> void:
	var pts := PackedVector2Array()
	for i in 32:
		pts.append(center + Vector2.from_angle(TAU * i / 32.0) * radii)
	if width > 0.0:
		pts.append(pts[0])
		ci.draw_polyline(pts, color, width)
	else:
		ci.draw_colored_polygon(pts, color)


## GFX-142: a filled ragged ellipse (radius wobbles +-12% by Scenery.pond_mask_radius) for ground bases that must not read as plates.
static func ragged_ellipse(ci: CanvasItem, center: Vector2, radii: Vector2, color: Color, seed: int) -> void:
	var pts := PackedVector2Array()
	for i in 32:
		var a := TAU * i / 32.0
		pts.append(center + Vector2.from_angle(a) * radii * Scenery.pond_mask_radius(a, seed, 0.12))
	ci.draw_colored_polygon(pts, color)


## A pool of qi (the place color) ringed by flat stones.
static func _meditation(ci: CanvasItem, h: Vector2, c: Color) -> void:
	ragged_ellipse(ci, Vector2.ZERO, h, c.lightened(0.35), 142)
	ellipse(ci, Vector2.ZERO, h * 0.75, c)
	for i in 10:
		var p := Vector2.from_angle(TAU * i / 10.0) * h * 0.92
		ellipse(ci, p, Vector2(6, 4), STONE)
		ellipse(ci, p, Vector2(6, 4), OUTLINE, 1.0)
	ellipse(ci, Vector2.ZERO, h * 0.25, Color(1, 1, 1, 0.35))


## A wooden counter with a striped awning in the place color.
static func _merchant(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var counter := Rect2(Vector2(-h.x, 0), Vector2(h.x * 2.0, h.y))
	ci.draw_rect(counter, WOOD)
	ci.draw_rect(counter, OUTLINE, false, 2.0)
	ci.draw_line(Vector2(-h.x + 3, -h.y), Vector2(-h.x + 3, 0), WOOD.darkened(0.3), 3.0)
	ci.draw_line(Vector2(h.x - 3, -h.y), Vector2(h.x - 3, 0), WOOD.darkened(0.3), 3.0)
	var stripes := 6
	var w := h.x * 2.0 / stripes
	for i in stripes:
		var col := c if i % 2 == 0 else c.lightened(0.6)
		ci.draw_colored_polygon(PackedVector2Array([
			Vector2(-h.x + i * w, -h.y), Vector2(-h.x + (i + 1) * w, -h.y),
			Vector2(-h.x + (i + 1) * w, -h.y * 0.4), Vector2(-h.x + i * w, -h.y * 0.4)]), col)
	ci.draw_rect(Rect2(Vector2(-h.x, -h.y), Vector2(h.x * 2.0, h.y * 0.6)), OUTLINE, false, 1.5)
	# Goods on the counter.
	for i in 3:
		ellipse(ci, Vector2(-h.x * 0.5 + i * h.x * 0.5, h.y * 0.2), Vector2(5, 4), c.lightened(0.2))


## A house with a dark roof, a chimney and a glowing furnace door.
static func _workshop(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var wall := Rect2(Vector2(-h.x, -h.y * 0.2), Vector2(h.x * 2.0, h.y * 1.2))
	ci.draw_rect(wall, c)
	ci.draw_rect(wall, OUTLINE, false, 2.0)
	ci.draw_rect(Rect2(Vector2(h.x * 0.45, -h.y), Vector2(h.x * 0.2, h.y * 0.6)), STONE.darkened(0.2))
	var roof := PackedVector2Array([Vector2(-h.x - 6, -h.y * 0.2), Vector2(0, -h.y * 0.9), Vector2(h.x + 6, -h.y * 0.2)])
	ci.draw_colored_polygon(roof, c.darkened(0.55))
	ci.draw_rect(Rect2(Vector2(-h.x * 0.25, h.y * 0.3), Vector2(h.x * 0.5, h.y * 0.7)), Color("e8762c"))
	ci.draw_rect(Rect2(Vector2(-h.x * 0.15, h.y * 0.5), Vector2(h.x * 0.3, h.y * 0.5)), Color("ffd36b"))


## A hall with a two-tier roof with upturned eaves and a central door.
static func _sect_hall(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var wall := Rect2(Vector2(-h.x * 0.85, -h.y * 0.1), Vector2(h.x * 1.7, h.y * 1.1))
	ci.draw_rect(wall, c)
	ci.draw_rect(wall, OUTLINE, false, 2.0)
	var roof_color := Color("2f3a3f")
	for tier in 2:
		var y := -h.y * (0.1 + 0.45 * tier)
		var wx := h.x * (1.0 - 0.3 * tier)
		ci.draw_colored_polygon(PackedVector2Array([
			Vector2(-wx - 8, y - 8), Vector2(-wx * 0.7, y - h.y * 0.35), Vector2(wx * 0.7, y - h.y * 0.35),
			Vector2(wx + 8, y - 8), Vector2(wx * 0.8, y), Vector2(-wx * 0.8, y)]), roof_color)
	ci.draw_rect(Rect2(Vector2(-h.x * 0.15, h.y * 0.35), Vector2(h.x * 0.3, h.y * 0.65)), c.darkened(0.6))
	for x in [-0.6, 0.6]:
		ci.draw_line(Vector2(h.x * x, -h.y * 0.1), Vector2(h.x * x, h.y), c.darkened(0.35), 4.0)


## A paifang gate: two pillars and a crossbeam, oriented along the long side.
static func _gate(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var vertical := h.y > h.x
	var a := Vector2(0, -h.y) if vertical else Vector2(-h.x, 0)
	var b := -a
	var pillar := Vector2(maxf(h.x, h.y) * 0.18, maxf(h.x, h.y) * 0.18)
	ci.draw_line(a, b, c.lightened(0.3), minf(h.x, h.y) * 1.2)
	for p in [a * 0.85, b * 0.85]:
		ci.draw_rect(Rect2(p - pillar / 2.0, pillar), c.darkened(0.3))
		ci.draw_rect(Rect2(p - pillar / 2.0, pillar), OUTLINE, false, 1.5)
	ci.draw_line(a * 1.05, b * 1.05, c.darkened(0.5), 5.0)


## Tilled soil with sprouting herbs in the place color.
static func _herb_patch(ci: CanvasItem, h: Vector2, c: Color) -> void:
	ragged_ellipse(ci, Vector2.ZERO, h, Color("5a4330"), 143)
	for row in 2:
		for col in 4:
			var p := Vector2(-h.x * 0.6 + col * h.x * 0.4, -h.y * 0.25 + row * h.y * 0.5)
			ci.draw_line(p + Vector2(0, 5), p + Vector2(-4, -3), c, 2.0)
			ci.draw_line(p + Vector2(0, 5), p + Vector2(4, -3), c, 2.0)
			ci.draw_circle(p + Vector2(0, -4), 2.5, c.lightened(0.3))


## GFX-362: the planks of a boardwalk exit, in local coordinates: 5 boards running left from the sign toward the map edge (a place centred 40 px from it),
## each a little off-line so they never read as a stamped strip. Pure and stable.
static func boardwalk_planks(size: Vector2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var h := minf(size.y, 56.0)
	for i in 5:
		var wob := float((i * 7) % 5) - 2.0
		out.append(Rect2(-9.0 - float(i) * 7.0, -h * 0.5 + wob, 7.0, h - absf(wob)))
	return out


static func draw_boardwalk(ci: CanvasItem, size: Vector2) -> void:
	var i := 0
	for r in boardwalk_planks(size):
		ci.draw_rect(r, WOOD.lightened(0.08 * float(i % 2)))
		ci.draw_rect(r, OUTLINE, false, 1.0)
		i += 1


## GFX-362: a fishing place's mooring post: [post, flag, coil] rects in local coordinates, at the left end of the place rect.
static func fishing_post_rects(size: Vector2) -> Array[Rect2]:
	var x := -size.x * 0.5 + 6.0
	return [Rect2(x, -size.y * 0.5 - 14.0, 5.0, 34.0), Rect2(x + 5.0, -size.y * 0.5 - 14.0, 10.0, 7.0), Rect2(x + 8.0, 4.0, 12.0, 6.0)]


static func draw_fishing_post(ci: CanvasItem, size: Vector2) -> void:
	var r := fishing_post_rects(size)
	ci.draw_rect(r[0], Color("4a3322"))
	ci.draw_rect(r[1], Color("e8d9a8"))
	ci.draw_rect(r[1], OUTLINE, false, 1.0)
	ci.draw_rect(r[2], Color("b8a47a"))
	ci.draw_rect(r[2], OUTLINE, false, 1.0)


## A wooden jetty (planks in the place color) with a fishing rod leaning on its end.
static func _jetty(ci: CanvasItem, h: Vector2, c: Color) -> void:
	for i in 5:
		var x := -h.x + (i + 0.5) * h.x * 0.4
		ci.draw_rect(Rect2(x - h.x * 0.18, -h.y * 0.6, h.x * 0.36, h.y * 1.2), c.lightened(0.1 * (i % 2)))
	ci.draw_rect(Rect2(-h.x, -h.y * 0.6, h.x * 2.0, h.y * 1.2), OUTLINE, false, 1.5)
	var tip := Vector2(h.x * 0.9, -h.y * 1.4)
	ci.draw_line(Vector2(h.x * 0.4, h.y * 0.2), tip, Color("4a3a28"), 2.0)
	ci.draw_line(tip, tip + Vector2(0, h.y * 1.3), Color("d8d8d8"), 1.0)


## A rock mound (tinted with the place color) with a dark cave mouth.
static func _cave(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var rock := STONE.lerp(c, 0.4)
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(-h.x, h.y), Vector2(-h.x * 0.8, -h.y * 0.3), Vector2(-h.x * 0.3, -h.y),
		Vector2(h.x * 0.35, -h.y * 0.85), Vector2(h.x * 0.85, -h.y * 0.2), Vector2(h.x, h.y)]), rock)
	ci.draw_line(Vector2(-h.x * 0.3, -h.y), Vector2(h.x * 0.35, -h.y * 0.85), rock.lightened(0.3), 3.0)
	var mouth := PackedVector2Array()
	for i in 17:
		mouth.append(Vector2.from_angle(PI + PI * i / 16.0) * Vector2(h.x * 0.4, h.y * 0.75) + Vector2(0, h.y))
	ci.draw_colored_polygon(mouth, Color("140f0c"))


## A small robed figure: robe in the NPC color, head and hair.
static func _figure(ci: CanvasItem, h: Vector2, c: Color) -> void:
	ellipse(ci, Vector2(0, h.y * 0.9), Vector2(h.x * 0.8, h.y * 0.25), Color(0, 0, 0, 0.3))
	var robe := PackedVector2Array([Vector2(-h.x * 0.45, -h.y * 0.3), Vector2(h.x * 0.45, -h.y * 0.3), Vector2(h.x * 0.8, h.y * 0.9), Vector2(-h.x * 0.8, h.y * 0.9)])
	ci.draw_colored_polygon(robe, c)
	robe.append(robe[0])
	ci.draw_polyline(robe, OUTLINE, 1.5)
	var head := Vector2(0, -h.y * 0.6)
	ci.draw_circle(head, h.x * 0.45, Color("e8d9a8"))
	ci.draw_arc(head, h.x * 0.45, 0, TAU, 20, OUTLINE, 1.5)
	ci.draw_circle(head + Vector2(0, -h.y * 0.35), h.x * 0.22, Color("2a2018"))


## A small tent in the place colour with a campfire beside it (GFX-018).
static func _camp(ci: CanvasItem, h: Vector2, c: Color) -> void:
	ellipse(ci, Vector2(0, h.y * 0.8), Vector2(h.x * 0.9, h.y * 0.2), Color(0, 0, 0, 0.3))
	var tent := PackedVector2Array([Vector2(-h.x * 0.85, h.y * 0.75), Vector2(-h.x * 0.3, -h.y * 0.7), Vector2(h.x * 0.25, h.y * 0.75)])
	ci.draw_colored_polygon(tent, c)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-h.x * 0.3, -h.y * 0.7), Vector2(-h.x * 0.05, h.y * 0.75), Vector2(h.x * 0.25, h.y * 0.75)]), c.darkened(0.25))
	tent.append(tent[0])
	ci.draw_polyline(tent, OUTLINE, 1.5)
	ci.draw_polygon(PackedVector2Array([Vector2(-h.x * 0.1, h.y * 0.75), Vector2(-h.x * 0.05, h.y * 0.2), Vector2(0, h.y * 0.75)]), PackedColorArray([OUTLINE, OUTLINE, OUTLINE]))
	var fire := Vector2(h.x * 0.6, h.y * 0.6)
	ci.draw_line(fire + Vector2(-5, 3), fire + Vector2(5, -1), WOOD, 3.0)
	ci.draw_line(fire + Vector2(-5, -1), fire + Vector2(5, 3), WOOD, 3.0)
	ci.draw_colored_polygon(PackedVector2Array([fire + Vector2(-4, 0), fire + Vector2(0, -10), fire + Vector2(4, 0)]), Color("e8742a"))
	ci.draw_colored_polygon(PackedVector2Array([fire + Vector2(-2, 0), fire + Vector2(0, -5), fire + Vector2(2, 0)]), Color("f5d04a"))


## A white-walled house with a medicine gourd hanging by the door.
static func _clinic(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var wall := Rect2(Vector2(-h.x, -h.y * 0.2), Vector2(h.x * 2.0, h.y * 1.2))
	ci.draw_rect(wall, Color("e8e2d0"))
	ci.draw_rect(wall, OUTLINE, false, 2.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-h.x - 6, -h.y * 0.2), Vector2(0, -h.y * 0.95), Vector2(h.x + 6, -h.y * 0.2)]), c.darkened(0.3))
	ci.draw_rect(Rect2(Vector2(-h.x * 0.2, h.y * 0.35), Vector2(h.x * 0.4, h.y * 0.65)), WOOD)
	var gourd := Vector2(h.x * 0.55, h.y * 0.25)
	ci.draw_line(gourd + Vector2(0, -h.y * 0.45), gourd + Vector2(0, -h.y * 0.25), OUTLINE, 1.5)
	ci.draw_circle(gourd + Vector2(0, -h.y * 0.18), h.y * 0.1, Color("c98a3a"))
	ci.draw_circle(gourd, h.y * 0.16, Color("c98a3a"))
	ci.draw_line(gourd + Vector2(-h.y * 0.08, 0), gourd + Vector2(h.y * 0.08, 0), c, 2.0)
	ci.draw_line(gourd + Vector2(0, -h.y * 0.08), gourd + Vector2(0, h.y * 0.08), c, 2.0)


## A small temple: red pillars, a curved roof and an incense burner.
static func _temple(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var wall := Rect2(Vector2(-h.x * 0.8, -h.y * 0.15), Vector2(h.x * 1.6, h.y * 1.05))
	ci.draw_rect(wall, c)
	ci.draw_rect(wall, OUTLINE, false, 2.0)
	for x in [-0.55, 0.55]:
		ci.draw_line(Vector2(h.x * x, -h.y * 0.15), Vector2(h.x * x, h.y * 0.9), Color("a33a2a"), 4.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-h.x - 6, -h.y * 0.1), Vector2(-h.x * 0.6, -h.y * 0.75), Vector2(h.x * 0.6, -h.y * 0.75), Vector2(h.x + 6, -h.y * 0.1), Vector2(h.x * 0.8, -h.y * 0.15), Vector2(-h.x * 0.8, -h.y * 0.15)]), Color("4a3a2a"))
	var burner := Vector2(0, h.y * 0.75)
	ci.draw_rect(Rect2(burner - Vector2(h.x * 0.15, h.y * 0.1), Vector2(h.x * 0.3, h.y * 0.2)), Color("8a6a3a"))
	for i in 3:
		ci.draw_line(burner + Vector2((i - 1) * 4, -h.y * 0.1), burner + Vector2((i - 1) * 4 + 2, -h.y * 0.45), Color(0.9, 0.9, 0.9, 0.5), 1.0)


## A courtyard house: walls in the place color, a tiled roof, a lit window and
## a pair of red lanterns by the door.
static func _family_home(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var wall := Rect2(Vector2(-h.x * 0.85, -h.y * 0.2), Vector2(h.x * 1.7, h.y * 1.2))
	ci.draw_rect(wall, c)
	ci.draw_rect(wall, OUTLINE, false, 2.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-h.x - 4, -h.y * 0.15), Vector2(-h.x * 0.55, -h.y * 0.85), Vector2(h.x * 0.55, -h.y * 0.85), Vector2(h.x + 4, -h.y * 0.15)]), Color("5a2e24"))
	ci.draw_line(Vector2(-h.x * 0.55, -h.y * 0.85), Vector2(h.x * 0.55, -h.y * 0.85), Color("3a1e18"), 3.0)
	var door := Rect2(Vector2(-h.x * 0.15, h.y * 0.35), Vector2(h.x * 0.3, h.y * 0.65))
	ci.draw_rect(door, WOOD.darkened(0.2))
	ci.draw_rect(Rect2(Vector2(-h.x * 0.65, h.y * 0.05), Vector2(h.x * 0.3, h.y * 0.3)), Color("ffd98a"))
	ci.draw_rect(Rect2(Vector2(h.x * 0.35, h.y * 0.05), Vector2(h.x * 0.3, h.y * 0.3)), Color("ffd98a"))
	for x in [-0.27, 0.27]:
		ellipse(ci, Vector2(h.x * x, h.y * 0.3), Vector2(4, 6), Color("d2302a"))


## A swirling rift in the air; brighter and wider while a realm is open.
static func _rift(ci: CanvasItem, h: Vector2, c: Color, active: bool) -> void:
	var glow := 0.55 if active else 0.2
	ellipse(ci, Vector2.ZERO, h, Color(c.r, c.g, c.b, glow * 0.6))
	for i in 5:
		var r := h * (0.95 - i * 0.17)
		var start := i * 0.9
		var arc := PackedVector2Array()
		for k in 13:
			arc.append(Vector2.from_angle(start + PI * 1.3 * k / 12.0) * r)
		ci.draw_polyline(arc, c.lightened(0.15 * i) if active else c.darkened(0.2), 2.5 if active else 1.5)
	ellipse(ci, Vector2.ZERO, h * 0.2, Color(1, 1, 1, 0.8 if active else 0.25))


## GFX-289: the open entrance's live effect, drawn over any realm look: a pulsing halo, a thin column of light
## rising from the entrance and 8 motes drifting upward. `t` is seconds (0 = a still pose, for reduce_motion).
static func draw_open_rift(ci: CanvasItem, size: Vector2, c: Color, t: float, look: String = "rift") -> void:
	var h := size / 2.0
	c = realm_tint(look, c)
	var pulse := 0.5 + 0.5 * sin(t * 2.0)
	ellipse(ci, Vector2.ZERO, h * (1.1 + 0.08 * pulse), Color(c.r, c.g, c.b, 0.12 + 0.1 * pulse).lightened(0.3))
	var col_h := h.y * 2.6
	for i in 3:
		var w := h.x * (0.12 - i * 0.03)
		ci.draw_rect(Rect2(Vector2(-w, -h.y * 0.2 - col_h), Vector2(w * 2.0, col_h)), Color(1, 0.97, 1, 0.1 + 0.05 * i + 0.06 * pulse))
	for i in 8:
		var phase := fposmod(t * 0.35 + i * 0.125, 1.0)
		var x := sin(i * 2.4 + t * 0.8) * h.x * 0.55
		var y := h.y * 0.4 - phase * h.y * 3.0
		var a := sin(phase * PI)
		ci.draw_rect(Rect2(Vector2(x - 1.5, y - 1.5), Vector2(3, 3)), Color(1, 0.95, 1, 0.3 + 0.6 * a))
	_realm_motif(ci, h, c, t, look)


## GFX-291: each realm look's own light colour (the rift keeps the place colour).
const REALM_TINTS := {"cleft": Color(0.95, 0.55, 0.7), "seal": Color(0.95, 0.35, 0.3), "gate": Color(0.85, 0.8, 0.55), "tomb": Color(0.5, 0.85, 0.95), "pavilion": Color(0.75, 0.6, 1.0)}


static func realm_tint(look: String, fallback: Color = Color(0.48, 0.37, 0.75)) -> Color:
	return REALM_TINTS.get(look, fallback)


## GFX-291: the one shape each look adds to its open light: cleft = a jagged crack of light, seal = four turning rune
## squares, gate = two light posts with a lintel, tomb = a sword-scar slash, pavilion = a lightning bolt. The rift has none.
static func _realm_motif(ci: CanvasItem, h: Vector2, c: Color, t: float, look: String) -> void:
	var bright := Color(minf(c.r + 0.3, 1.0), minf(c.g + 0.3, 1.0), minf(c.b + 0.3, 1.0), 0.75)
	match look:
		"cleft":
			var pts := PackedVector2Array()
			for i in 7:
				pts.append(Vector2((i % 2 - 0.5) * h.x * 0.35, -h.y * 0.9 + i * h.y * 0.3))
			ci.draw_polyline(pts, bright, 2.5)
		"seal":
			for i in 4:
				var a := t * 0.8 + i * PI / 2.0
				var p := Vector2.from_angle(a) * h * 0.85
				ci.draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 6)), bright)
		"gate":
			ci.draw_rect(Rect2(Vector2(-h.x * 0.6, -h.y * 0.9), Vector2(3, h.y * 1.7)), bright)
			ci.draw_rect(Rect2(Vector2(h.x * 0.6 - 3, -h.y * 0.9), Vector2(3, h.y * 1.7)), bright)
			ci.draw_rect(Rect2(Vector2(-h.x * 0.6, -h.y * 0.9), Vector2(h.x * 1.2, 3)), bright)
		"tomb":
			ci.draw_line(Vector2(-h.x * 0.5, -h.y * 0.9), Vector2(h.x * 0.5, h.y * 0.8), bright, 3.0)
			ci.draw_line(Vector2(-h.x * 0.5, -h.y * 0.9), Vector2(-h.x * 0.3, -h.y * 0.5), bright.lightened(0.3), 2.0)
		"pavilion":
			ci.draw_polyline(PackedVector2Array([Vector2(h.x * 0.2, -h.y), Vector2(-h.x * 0.15, -h.y * 0.2), Vector2(h.x * 0.15, -h.y * 0.1), Vector2(-h.x * 0.2, h.y * 0.8)]), bright, 3.0)


## GFX-397: the pack rects of the Sunken Palace Gate's two mossy pillars (tall left, broken right), all inside the
## place rect `size` (local top-left space); their feet stand in the murky water at the bottom edge.
static func sunken_gate_pillars(size: Vector2) -> Array[Rect2]:
	var sc := float(Sprites.scale())
	var out: Array[Rect2] = []
	for k in ["ruin_pillar_tall", "ruin_pillar_broken"]:
		var tex := Sprites.texture(k)
		var sz := (tex.get_size() * sc) if tex != null else Vector2(34, 72)
		var left: bool = k == "ruin_pillar_tall"
		var x: float = size.x * 0.08 if left else size.x - sz.x - size.x * 0.1
		out.append(Rect2(Vector2(x, size.y - sz.y - 2.0), sz))
	return out


## GFX-387b/GFX-397: the Sunken Palace Gate: two mossy pack pillars (one broken short) standing in murky water, wholly
## inside the place rect `size`. Drawn in the place's local top-left space.
static func sunken_gate(ci: CanvasItem, size: Vector2, snowy: bool = false) -> void:
	# GFX-480: its own black pond (rim, depth, a fallen lintel lying in the water between the pillars) so the gate reads as sunken
	var sd := hash("sunken_gate")
	ragged_ellipse(ci, Vector2(size.x * 0.5, size.y * 0.8), Vector2(size.x * 0.52, size.y * 0.2), Color(0.28, 0.33, 0.24, 0.85), sd)
	ragged_ellipse(ci, Vector2(size.x * 0.5, size.y * 0.8), Vector2(size.x * 0.47, size.y * 0.16), Color(0.1, 0.17, 0.16, 0.95), sd)
	var keys := ["ruin_pillar_tall", "ruin_pillar_broken"]
	var rects := sunken_gate_pillars(size)
	var lintel := gate_lintel(size)
	ci.draw_colored_polygon(lintel, Color("7d8184") if not snowy else Color("c9cfd8"))
	ci.draw_polyline(lintel + PackedVector2Array([lintel[0]]), Color(0.18, 0.2, 0.2), 1.5)
	ci.draw_line(lintel[0] + Vector2(3, 2), lintel[1] + Vector2(-3, 2), Color("5c6a3a"), 2.0)  # moss along the top
	for i in 2:
		var tex := Sprites.texture(keys[i])
		if tex != null:
			ci.draw_texture_rect(tex, rects[i], false)
		else:
			ci.draw_rect(rects[i], Color("8b8f94"))
		if snowy:
			ci.draw_rect(Rect2(rects[i].position, Vector2(rects[i].size.x, 4)), Color(0.93, 0.95, 1.0, 0.9))
	var water := Color(0.1, 0.17, 0.16, 0.8)
	for r in rects:  # waterline over the pillar feet and the lintel's lower edge
		ellipse(ci, Vector2(r.get_center().x, r.end.y - 1.0), Vector2(r.size.x * 0.62, 5.0), water)
	ellipse(ci, Vector2(size.x * 0.5, lintel[2].y + 1.0), Vector2((lintel[1].x - lintel[0].x) * 0.5, 3.0), water)
	for i in 5:
		var rx: float = size.x * (0.16 + i * 0.17)
		ci.draw_line(Vector2(rx, size.y - 2.0), Vector2(rx + 2.0, size.y - 14.0), Color("5c6a3a"), 2.0)


## GFX-480: the fallen lintel stone, a slanted slab half-sunk between the gate's pillars (polygon in place-local top-left
## space: top-left, top-right, bottom-right, bottom-left), inside the place rect.
static func gate_lintel(size: Vector2) -> PackedVector2Array:
	var x0 := size.x * 0.36
	var x1 := size.x * 0.66
	var y := size.y * 0.8
	return PackedVector2Array([Vector2(x0, y - 8.0), Vector2(x1, y - 3.0), Vector2(x1 - 2.0, y + 5.0), Vector2(x0 + 2.0, y + 2.0)])


## GFX-480: the Drowned Battlefield's props in place-local centred space: leaning spear poles in the reeds (a, b = foot,
## tip), one banner pole with its flag, half-buried shields and stones. Seeded, all inside the place rect, and clear of
## the middle-top where the plate and the pack ruin art stand.
static func battlefield_props(size: Vector2, seed_value: int) -> Dictionary:  # GFX-504: the ridge draws it on a larger virtual rect
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var h := size / 2.0
	var spears: Array[Vector2] = []
	for i in 7:
		var foot := Vector2(lerpf(-h.x * 0.9, h.x * 0.9, (i + rng.randf_range(0.1, 0.9)) / 7.0), rng.randf_range(0.1, 0.8) * h.y)
		var lean := rng.randf_range(-0.35, 0.35)
		spears.append(foot)
		spears.append(foot + Vector2(lean * 30.0, -rng.randf_range(34.0, 52.0)))
	var shields: Array[Rect2] = []
	for i in 3:
		shields.append(Rect2(Vector2(-h.x * 0.7 + i * h.x * 0.65 + rng.randf_range(-8, 8), h.y * 0.62 + rng.randf_range(-4, 6)), Vector2(14, 9)))
	var stones: Array[Rect2] = []
	for i in 4:
		stones.append(Rect2(Vector2(rng.randf_range(-h.x * 0.9, h.x * 0.8), rng.randf_range(h.y * 0.4, h.y * 0.85)), Vector2(10, 6)))
	return {"spears": spears, "banner_foot": Vector2(-h.x * 0.55, h.y * 0.7), "shields": shields, "stones": stones}


## GFX-480: draws battlefield_props; `t` flips the torn banner between two frames (0.0 when motion is reduced).
static func draw_battlefield(ci: CanvasItem, size: Vector2, t: float, snowy: bool = false, seed_name: String = "drowned_battlefield") -> void:
	var props := battlefield_props(size, hash(seed_name))
	for r: Rect2 in props["stones"]:
		ellipse(ci, r.get_center(), r.size * 0.5, Color(0.43, 0.44, 0.42) if not snowy else Color(0.82, 0.85, 0.9))
	for r: Rect2 in props["shields"]:  # buried to the rim: a rusted boss and a dark arc
		ellipse(ci, r.get_center(), r.size * 0.5, Color(0.36, 0.25, 0.18))
		ellipse(ci, r.get_center(), r.size * 0.5, Color(0.17, 0.13, 0.1), 1.5)
		ellipse(ci, r.get_center() + Vector2(0, -1), Vector2(2.5, 1.5), Color(0.55, 0.42, 0.3))
	var sp: Array[Vector2] = props["spears"]
	for i in range(0, sp.size(), 2):
		ci.draw_line(sp[i], sp[i + 1], Color(0.3, 0.22, 0.14), 2.0)
		ci.draw_line(sp[i + 1], sp[i + 1] + (sp[i + 1] - sp[i]).normalized() * 6.0, Color(0.62, 0.64, 0.66), 2.5)
	var foot: Vector2 = props["banner_foot"]
	var top := foot + Vector2(0, -62)
	ci.draw_line(foot, top, Color(0.28, 0.2, 0.13), 2.5)
	var flip := int(t * 2.0) % 2 == 0
	var flag := PackedVector2Array([top + Vector2(2, 1), top + Vector2(24, 4 if flip else 1), top + Vector2(18, 10), top + Vector2(25, 17 if flip else 14), top + Vector2(2, 15)])
	ci.draw_colored_polygon(flag, Color(0.5, 0.12, 0.12))
	ci.draw_polyline(flag, Color(0.2, 0.06, 0.06), 1.0)


## GFX-504: the Ridge battlefield's field: the place rect grown so the props spread round the grey ruin (centred space).
static func ridge_battlefield_field(size: Vector2) -> Vector2:
	return Vector2(size.x * 1.8, size.y * 1.4)


## GFX-504: the forge's scorch: a dark patch and two split flagstones at its foot, place-local centred space, seeded by
## position (no rng draws). {"patch": Rect2 (ellipse bounds), "cracks": Array[Vector2] pairs (a, b)}.
static func scorch_marks(size: Vector2, pos: Vector2) -> Dictionary:
	var h := size / 2.0
	var sd := int(pos.x) * 31 + int(pos.y) * 17
	var jx := float(sd % 7) - 3.0
	var patch := Rect2(Vector2(-h.x * 0.9 + jx, h.y * 0.45), Vector2(size.x * 0.95, h.y * 0.75))
	var cracks: Array[Vector2] = []
	for i in 2:
		var a := Vector2(-h.x * 0.4 + i * h.x * 0.55 + float((sd >> i) % 5), h.y * 0.62 + float((sd >> (i + 2)) % 6))
		cracks.append(a)
		cracks.append(a + Vector2(9.0 + float((sd >> (i + 1)) % 4), 3.0 - i * 5.0))
	return {"patch": patch, "cracks": cracks}


## GFX-504: draws scorch_marks (on top of the snow tint, so it stays visible in Winter).
static func draw_scorch(ci: CanvasItem, size: Vector2, pos: Vector2) -> void:
	var m := scorch_marks(size, pos)
	var r: Rect2 = m["patch"]
	ellipse(ci, r.get_center(), r.size * 0.5, Color(0.1, 0.08, 0.07, 0.55))
	ellipse(ci, r.get_center() + Vector2(0, 1), r.size * 0.32, Color(0.06, 0.05, 0.05, 0.6))
	var c: Array[Vector2] = m["cracks"]
	for i in range(0, c.size(), 2):
		ci.draw_line(c[i], c[i + 1], Color(0.05, 0.04, 0.04), 1.5)
		ci.draw_line(c[i] + Vector2(0, 2), c[i + 1] + Vector2(0, 2), Color(0.5, 0.48, 0.46, 0.6), 1.0)


## GFX-480: where the Corpse-Lily Bog's 5 pale lilies float, centres in place-local centred space (seeded, inside the rect).
static func bog_lily_spots(size: Vector2, seed_value: int) -> Array[Vector2]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var out: Array[Vector2] = []
	for i in 5:
		var a := TAU * (i + rng.randf_range(0.0, 0.7)) / 5.0
		out.append(Vector2(cos(a) * size.x * rng.randf_range(0.12, 0.34), sin(a) * size.y * rng.randf_range(0.1, 0.3)))
	return out


## GFX-480: pale ghostly lilies (the pack flower tile tinted pale) on a dark pad each.
static func draw_bog_lilies(ci: CanvasItem, size: Vector2, region_id: String, season: String, t: float = 0.0, reduced_motion: bool = true) -> void:
	var tex := Sprites.texture("bog_lily_pale")  # GFX-483: pale recolour, not the pink pack flower
	var k := float(Sprites.scale())
	var glow := 0.0 if reduced_motion else 0.5 + 0.5 * sin(t * 2.4)  # 2-step pulse while highlighted
	for p in bog_lily_spots(size, hash("corpse_lily_bog")):
		ellipse(ci, p + Vector2(0, 3), Vector2(9, 4), Color(0.16, 0.26, 0.18, 0.9))
		if tex != null:
			ci.draw_texture_rect(tex, Rect2(p - tex.get_size() * k * 0.375 - Vector2(0, 4), tex.get_size() * k * 0.75), false, Color(0.92 + 0.08 * glow, 1.0, 0.96 + 0.04 * glow, 0.9 + 0.1 * glow))
		else:
			ellipse(ci, p + Vector2(0, -2), Vector2(4, 3), Color(0.92, 0.96, 0.94))


## A grand hall with three hanging banners.
static func _auction_hall(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var wall := Rect2(Vector2(-h.x, -h.y * 0.25), Vector2(h.x * 2.0, h.y * 1.25))
	ci.draw_rect(wall, c)
	ci.draw_rect(wall, OUTLINE, false, 2.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-h.x - 8, -h.y * 0.25), Vector2(-h.x * 0.7, -h.y), Vector2(h.x * 0.7, -h.y), Vector2(h.x + 8, -h.y * 0.25)]), Color("3a2a20"))
	for i in 3:
		var x := -h.x * 0.6 + i * h.x * 0.6
		ci.draw_rect(Rect2(Vector2(x - h.x * 0.12, -h.y * 0.15), Vector2(h.x * 0.24, h.y * 0.6)), Color("c9a24a") if i == 1 else Color("a33a2a"))
	ci.draw_rect(Rect2(Vector2(-h.x * 0.15, h.y * 0.55), Vector2(h.x * 0.3, h.y * 0.45)), c.darkened(0.6))


## A wooden notice board on two posts with pinned papers.
static func _notice_board(ci: CanvasItem, h: Vector2, c: Color) -> void:
	ci.draw_rect(Rect2(Vector2(-h.x * 0.7, h.y * 0.2), Vector2(h.x * 0.15, h.y * 0.8)), WOOD)
	ci.draw_rect(Rect2(Vector2(h.x * 0.55, h.y * 0.2), Vector2(h.x * 0.15, h.y * 0.8)), WOOD)
	var board := Rect2(Vector2(-h.x, -h.y), Vector2(h.x * 2.0, h.y * 1.3))
	ci.draw_rect(board, WOOD.lerp(c, 0.3))
	ci.draw_rect(board, OUTLINE, false, 2.0)
	for i in 3:
		var x := -h.x * 0.75 + i * h.x * 0.55
		ci.draw_rect(Rect2(Vector2(x, -h.y * 0.8 + (i % 2) * h.y * 0.25), Vector2(h.x * 0.4, h.y * 0.6)), Color("e8dcc0"))


## CRIT-002: a low henhouse with a ramp and a pitched roof.
static func _coop(ci: CanvasItem, h: Vector2, c: Color) -> void:
	ellipse(ci, Vector2(0, h.y * 0.8), Vector2(h.x * 0.9, h.y * 0.2), Color(0, 0, 0, 0.25))
	var body := Rect2(-h.x * 0.6, -h.y * 0.2, h.x * 1.2, h.y * 0.9)
	ci.draw_rect(body, WOOD.lerp(c, 0.25))
	ci.draw_rect(body, OUTLINE, false, 1.5)
	var roof := PackedVector2Array([Vector2(-h.x * 0.75, -h.y * 0.2), Vector2(0, -h.y * 0.85), Vector2(h.x * 0.75, -h.y * 0.2)])
	ci.draw_colored_polygon(roof, c.darkened(0.2))
	ci.draw_rect(Rect2(-h.x * 0.15, h.y * 0.1, h.x * 0.3, h.y * 0.6), OUTLINE)


## RV-018: a wooden bucket and a coil of rope on the well's apron.
static func _bucket(ci: CanvasItem, h: Vector2, c: Color) -> void:
	ellipse(ci, Vector2(0, h.y * 0.6), Vector2(h.x * 0.8, h.y * 0.4), Color(0, 0, 0, 0.25))
	var tub := Rect2(-h.x * 0.25, -h.y * 0.6, h.x * 0.5, h.y * 1.2)
	ci.draw_rect(tub, WOOD)
	ci.draw_rect(tub, OUTLINE, false, 1.5)
	ci.draw_line(Vector2(-h.x * 0.25, 0), Vector2(h.x * 0.25, 0), c.lightened(0.3), 2.0)
	ellipse(ci, Vector2(h.x * 0.55, h.y * 0.2), Vector2(h.x * 0.2, h.y * 0.3), Color("b59b6a"), 2.0)


## A weathered stone stele carved with runes in the place color.
static func _stele(ci: CanvasItem, h: Vector2, c: Color) -> void:
	ellipse(ci, Vector2(0, h.y * 0.85), Vector2(h.x * 0.9, h.y * 0.2), Color(0, 0, 0, 0.3))
	var slab := PackedVector2Array([Vector2(-h.x * 0.45, h.y * 0.8), Vector2(-h.x * 0.45, -h.y * 0.6), Vector2(0, -h.y), Vector2(h.x * 0.45, -h.y * 0.6), Vector2(h.x * 0.45, h.y * 0.8)])
	ci.draw_colored_polygon(slab, STONE.lerp(c, 0.3))
	slab.append(slab[0])
	ci.draw_polyline(slab, OUTLINE, 2.0)
	for row in 4:
		var y := -h.y * 0.45 + row * h.y * 0.3
		ci.draw_line(Vector2(-h.x * 0.25, y), Vector2(h.x * 0.25, y), c.lightened(0.4), 2.0)


## GFX-361: a narrow falling-water strip (pale blue streaks over a darker blue column, a foam splash at its foot) down the
## right side of a cave's rock face. Icy in winter. Returns the streak count (0 = nothing drawn).
static func waterfall_strip(ci: CanvasItem, size: Vector2, winter: bool = false) -> int:
	var h := size / 2.0
	var top := -h.y * 0.75
	var foot := h.y
	var x0 := h.x * 0.5
	var w := h.x * 0.3
	var body := Color("4f86b8") if not winter else Color("a9c8dc")
	var streak := Color("bfe0f5") if not winter else Color("eef6fb")
	ci.draw_rect(Rect2(Vector2(x0, top), Vector2(w, foot - top)), body)
	ci.draw_rect(Rect2(Vector2(x0 - 1.0, top), Vector2(1.0, foot - top)), OUTLINE)
	ci.draw_rect(Rect2(Vector2(x0 + w, top), Vector2(1.0, foot - top)), OUTLINE)
	var n := 0
	for i in 3:
		var sx := x0 + w * (0.2 + 0.3 * float(i))
		ci.draw_rect(Rect2(Vector2(sx, top + 3.0 + 7.0 * float(i)), Vector2(2.0, (foot - top) * 0.6)), streak)
		n += 1
	ellipse(ci, Vector2(x0 + w / 2.0, foot), Vector2(w * 0.9, 4.0), Color(streak, 0.7))
	return n


## A cliff face with a curtained cave door: a cultivator's dwelling.
static func _cave_dwelling(ci: CanvasItem, h: Vector2, c: Color) -> void:
	var rock := STONE.lerp(c, 0.5)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-h.x, h.y), Vector2(-h.x, -h.y * 0.4), Vector2(-h.x * 0.4, -h.y), Vector2(h.x * 0.5, -h.y * 0.8), Vector2(h.x, -h.y * 0.2), Vector2(h.x, h.y)]), rock)
	var door := PackedVector2Array()
	for i in 17:
		door.append(Vector2.from_angle(PI + PI * i / 16.0) * Vector2(h.x * 0.35, h.y * 0.8) + Vector2(0, h.y))
	ci.draw_colored_polygon(door, Color("1a1410"))
	ci.draw_rect(Rect2(Vector2(-h.x * 0.25, h.y * 0.3), Vector2(h.x * 0.5, h.y * 0.7)), Color("7a3a2a"))
	ci.draw_line(Vector2(-h.x * 0.3, h.y * 0.3), Vector2(h.x * 0.3, h.y * 0.3), WOOD, 3.0)


## GFX-484: pack stumps, log piles and a chopping block set round a woodcutter's clearing (a field_plot with `clearing: true`),
## in the rect's local coordinates; each {tex, px (drawn size), pos (bottom centre), rect}. Never overlaps `rect` or an `avoid` rect.
static func clearing_spots(rect: Rect2, avoid: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var h := rect.size / 2.0
	var c := rect.get_center()
	var k := float(Sprites.scale())
	var sw := 15.0 * k  # GFX-486: the brown stump is 30 px wide: stand it clear of the bed by its own half width
	var layout := [["clearing_stump_big", Vector2(-h.x - sw - 6.0, h.y + 2.0)], ["clearing_log_pile_b", Vector2(-h.x - 18.0, -h.y - 6.0)],
		["clearing_chop_block", Vector2(-6.0, -h.y - 8.0)], ["clearing_stump_small", Vector2(h.x + sw + 6.0, -h.y * 0.2)],
		["clearing_log_pile", Vector2(h.x + 24.0, h.y + 16.0)], ["clearing_stump_small", Vector2(14.0, h.y + 38.0)]]
	for item: Array in layout:
		var tex := Sprites.texture(String(item[0]))
		if tex == null:
			continue
		var px := Vector2(tex.get_size()) * k
		var pos: Vector2 = c + (item[1] as Vector2)
		var r := Rect2(pos - Vector2(px.x / 2.0, px.y), px)
		var clear := not r.intersects(rect)
		for a: Rect2 in avoid:
			if r.intersects(a):
				clear = false
		if clear:
			out.append({"tex": tex, "px": px, "pos": pos, "rect": r, "key": String(item[0])})
	return out


## GFX-486: the pack's logs and chopping block are bright orange rounds; a brown modulate makes them read as weathered wood.
const WOOD_TINT := Color(0.66, 0.52, 0.42)


## GFX-486: a snow cap on a stump top in winter: a white ellipse over the cut face (rect = the stump sprite rect).
static func stump_snow_cap(r: Rect2) -> Rect2:
	return Rect2(r.position + Vector2(r.size.x * 0.1, r.size.y * 0.02), Vector2(r.size.x * 0.8, r.size.y * 0.5))


## GFX-484: the clearing's trodden earth: three soft ragged layers round the rect, fading outward (no hard rectangle).
static func draw_clearing_patch(ci: CanvasItem, rect: Rect2, seed: int) -> void:
	for i in 3:
		var g := Vector2(26.0 + float(i) * -7.0, 18.0 - float(i) * 5.0)
		var worn := rect.grow_individual(g.x, g.y, g.x, g.y)
		var poly := Scenery.ragged_outline(worn, seed + i, minf(worn.size.x, worn.size.y) * 0.45, 4.0)
		ci.draw_colored_polygon(poly, Color(0.40, 0.31, 0.19, 0.2 + 0.1 * float(i)))
