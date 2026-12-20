class_name Sprites
extends RefCounted
## Sprite lookup (GFX-001) for the pixel-art pipeline. Reads data/sprites.json once and hands out textures by key
## ("player_down", "place_merchant", ...). Every lookup returns null when the key or its file is missing, so callers
## fall back to their _draw() placeholder. Lives in src/world: core stays free of rendering.

const PATH := "res://data/sprites.json"

static var _loaded := false
static var _data: Dictionary = {}
static var _cache: Dictionary = {}
static var _overrides: Dictionary = {}
static var _frames: Dictionary = {}
static var _test_entries: Array[String] = []


static func _ensure() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if parsed is Dictionary:
		_data = parsed


static func _entry(key: String) -> Dictionary:
	_ensure()
	var sprites: Variant = _data.get("sprites", {})
	if sprites is Dictionary and (sprites as Dictionary).get(key) is Dictionary:
		return (sprites as Dictionary)[key]
	return {}


## The whole sprite (the first frame's strip for animated ones), or null.
static func texture(key: String) -> Texture2D:
	if _overrides.has(key):
		return _overrides[key]
	if _cache.has(key):
		return _cache[key]
	var tex: Texture2D = null
	var entry := _entry(key)
	var path := str(entry.get("path", ""))
	if path != "" and ResourceLoader.exists(path):
		var loaded: Variant = load(path)
		if loaded is Texture2D:
			tex = loaded
			var own_recolor: Variant = entry.get("recolor")
			if not (own_recolor is Dictionary):
				tex = _sheet_baked(path, tex)  # GFX-412: the folder-wide face fix, baked once per sheet
			var region: Variant = entry.get("region")
			if region is Array and (region as Array).size() == 4:
				var r: Array = region
				var atlas := AtlasTexture.new()
				atlas.atlas = tex
				atlas.region = Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
				tex = atlas
			var recolor: Variant = entry.get("recolor")
			if recolor is Dictionary:
				tex = _recolored(tex, recolor as Dictionary)
	_cache[key] = tex
	return tex


## GFX-412: the source path of an atlas's sheet, also for a recolour-baked one.
static func sheet_id(at: AtlasTexture) -> String:
	return at.atlas.resource_path if at.atlas.resource_path != "" else at.atlas.resource_name


static var _baked_sheets: Dictionary = {}


## GFX-412: `tex` (the whole sheet at `path`) with its folder's sheet_recolor applied, cached; `tex` when none.
## The baked copy keeps the source path in resource_name so tests and callers can still tell sheets apart.
static func _sheet_baked(path: String, tex: Texture2D) -> Texture2D:
	var rc: Variant = sheet_recolor_for(path)
	if not (rc is Dictionary):
		return tex
	if not _baked_sheets.has(path):
		var baked := _recolored(tex, rc as Dictionary)
		baked.resource_name = path
		_baked_sheets[path] = baked
	return _baked_sheets[path]


## GFX-412: data/sprites.json "sheet_recolor" entry ({from, to}) for the Actor/Character folder `path` points into, or null.
static func sheet_recolor_for(path: String) -> Variant:
	var marker := "/Actor/Character/"
	var at := path.find(marker)
	if at < 0:
		return null
	_ensure()
	var map: Variant = _data.get("sheet_recolor", {})
	if map is Dictionary:
		return (map as Dictionary).get(path.substr(at + marker.length()).get_slice("/", 0))
	return null


## GFX-356b: a baked copy of `tex` with each colour of recolor.from swapped for the same index of recolor.to
## (RGB only, alpha kept; every other pixel untouched). `tex` itself when the lists are unusable.
static func _recolored(tex: Texture2D, recolor: Dictionary) -> Texture2D:
	if not recolor_errors("recolor", recolor).is_empty():
		return tex
	var img := tex.get_image()
	if img == null:
		return tex
	img.convert(Image.FORMAT_RGBA8)
	var from: Array = recolor["from"]
	var to_list: Array = recolor["to"]
	var map: Dictionary = {}
	for i in from.size():
		map[Color.html(str(from[i])).to_rgba32() >> 8] = Color.html(str(to_list[i]))
	var top_rows: Array = recolor.get("top_rows", [])  # GFX-429: rows [first, end) that use `top_to` instead of `to` (a snow top over a dark crown)
	var top_map: Dictionary = {}
	if top_rows.size() == 2 and recolor.get("top_to") is Array and (recolor["top_to"] as Array).size() == from.size():
		for i in from.size():
			top_map[Color.html(str(from[i])).to_rgba32() >> 8] = Color.html(str(recolor["top_to"][i]))
	var rows: Array = recolor.get("rows", [])  # GFX-408: optional [first, end) pixel rows the swap is limited to (a trunk, not the crown)
	var y0 := int(rows[0]) if rows.size() == 2 else 0
	var y1 := mini(int(rows[1]), img.get_height()) if rows.size() == 2 else img.get_height()
	for y in range(y0, y1):
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var in_top := not top_map.is_empty() and y >= int(top_rows[0]) and y < int(top_rows[1])
			var swap: Variant = (top_map if in_top else map).get(c.to_rgba32() >> 8)
			if swap != null and c.a > 0.0:
				var n: Color = swap
				img.set_pixel(x, y, Color(n.r, n.g, n.b, c.a))
	return ImageTexture.create_from_image(img)


## Problems with a sprite entry's `recolor` ({from: [hex], to: [hex]} of equal, non-zero length, 6-digit hex).
static func recolor_errors(label: String, recolor: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var from: Variant = recolor.get("from")
	var to_list: Variant = recolor.get("to")
	if not (from is Array and to_list is Array) or (from as Array).is_empty() or (from as Array).size() != (to_list as Array).size():
		errors.append("%s: from and to must be non-empty arrays of equal length" % label)
		return errors
	var rows: Variant = recolor.get("rows")
	if rows != null and not (rows is Array and (rows as Array).size() == 2 and int(rows[0]) < int(rows[1])):
		errors.append("%s: rows must be [first, end) with first < end" % label)
	var top_rows: Variant = recolor.get("top_rows")
	if top_rows != null and not (top_rows is Array and (top_rows as Array).size() == 2 and int(top_rows[0]) < int(top_rows[1]) and recolor.get("top_to") is Array and (recolor["top_to"] as Array).size() == (from as Array).size()):
		errors.append("%s: top_rows must be [first, end) with a top_to list as long as from" % label)
	for v: Variant in (from as Array) + (to_list as Array) + (recolor.get("top_to", []) as Array):
		var h := str(v)
		if h.length() != 6 or not h.is_valid_hex_number():
			errors.append("%s: %s is not a 6-digit hex colour" % [label, h])
	return errors


## WU-721: the optional `icon_tint` colour of a sprite entry (Color.WHITE when absent or not a colour).
static func icon_tint(key: String) -> Color:
	var s := str(_entry(key).get("icon_tint", ""))
	return Color(s) if s != "" and Color.html_is_valid(s) else Color.WHITE


## The first of `keys` that has a texture, or null (GFX-006: "npc_<id>" before "npc").
static func first(keys: PackedStringArray) -> Texture2D:
	for key: String in keys:
		var tex := texture(key)
		if tex != null:
			return tex
	return null


## GFX-003: the first texture of base_<region>_<season>, base_<region>, base (season lower-cased), or null.
static func for_place(base: String, region_id: String, season: String) -> Texture2D:
	return first(PackedStringArray([base + "_" + region_id + "_" + season.to_lower(), base + "_" + region_id, base]))


## GFX-005: the 9-slice border width (source pixels) of a UI frame entry, `fallback` when absent.
static func margin(key: String, fallback: int) -> int:
	return int(_entry(key).get("margin", fallback))


## Number of frames in the strip (1 when not animated or missing).
static func frame_count(key: String) -> int:
	return maxi(1, int(_entry(key).get("frames", 1)))


## Frame `index % frames` of a strip, or null when the sprite is missing. Cached per (key, index).
static func frame(key: String, index: int) -> Texture2D:
	var tex := texture(key)
	if tex == null:
		return null
	var n := frame_count(key)
	if n <= 1:
		return tex
	var slot := index % n
	var cache_key := "%s#%d" % [key, slot]
	var cached: Variant = _frames.get(cache_key)
	if cached is Array and (cached as Array)[0] == tex:
		return (cached as Array)[1]
	var size := tex.get_size()
	var down := str(_entry(key).get("frame_axis", "x")) == "y"  # GFX-002: frames stacked down a column
	var cell := Vector2(size.x, size.y / n) if down else Vector2(size.x / n, size.y)
	var step := Vector2(0, cell.y * slot) if down else Vector2(cell.x * slot, 0)
	var atlas := AtlasTexture.new()
	if tex is AtlasTexture:
		var base := tex as AtlasTexture
		atlas.atlas = base.atlas
		atlas.region = Rect2(base.region.position + step, cell)
	else:
		atlas.atlas = tex
		atlas.region = Rect2(step, cell)
	_frames[cache_key] = [tex, atlas]
	return atlas


## The nine [dst, src] Rect2 pairs that 9-slice a `src_size` texture into `rect`, `margin` source pixels at the edges;
## empty slices are left out (GFX-013).
static func nine_patch_rects(src_size: Vector2, rect: Rect2, margin: float) -> Array[Array]:
	var m := minf(margin, minf(src_size.x, src_size.y) / 2.0 - 0.5)
	var d := minf(m, minf(rect.size.x, rect.size.y) / 2.0)
	var sx := [0.0, m, src_size.x - m, src_size.x]
	var sy := [0.0, m, src_size.y - m, src_size.y]
	var dx := [rect.position.x, rect.position.x + d, rect.end.x - d, rect.end.x]
	var dy := [rect.position.y, rect.position.y + d, rect.end.y - d, rect.end.y]
	var out: Array[Array] = []
	for j in 3:
		for i in 3:
			var dst := Rect2(dx[i], dy[j], dx[i + 1] - dx[i], dy[j + 1] - dy[j])
			var from := Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j])
			if dst.size.x > 0.0 and dst.size.y > 0.0 and from.size.x > 0.0 and from.size.y > 0.0:
				out.append([dst, from])
	return out


## Draws `tex` 9-sliced into `rect` on `canvas` (call from its _draw).
static func draw_nine_patch(canvas: CanvasItem, tex: Texture2D, rect: Rect2, margin: float, modulate: Color = Color.WHITE) -> void:
	for pair: Array in nine_patch_rects(tex.get_size(), rect, margin):
		canvas.draw_texture_rect_region(tex, pair[0], pair[1], modulate)


static func fps(key: String) -> float:
	return float(_entry(key).get("fps", 8.0))


## Integer on-screen scale.
static func scale() -> int:
	_ensure()
	return maxi(1, int(_data.get("scale", 2)))


## Integer on-screen scale of one sprite: its own "scale" entry field, else the global one (GFX-002).
static func scale_for(key: String) -> int:
	var own := int(_entry(key).get("scale", 0))
	return own if own > 0 else scale()


## GFX-004: the sheet folder names for generated mortals of `region` (data/sprites.json "npc_pools").
static func pool(region: String) -> Array:
	_ensure()
	var pools: Variant = _data.get("npc_pools", {})
	if pools is Dictionary and (pools as Dictionary).get(region) is Array:
		return (pools as Dictionary)[region]
	return []


## GFX-323: errors in `data` ("npc_allowed_sheets" vs "npc_pools" and the named npc_<id>_<dir> sprites); [] = fine.
static func validate_sheets(data: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var allowed: Array = data.get("npc_allowed_sheets", []) as Array
	var pools: Dictionary = data.get("npc_pools", {}) as Dictionary
	for m: Variant in data.get("masked_sheets", []) as Array:
		if not allowed.has(str(m)):
			errors.append("masked_sheets: %s is not in npc_allowed_sheets" % m)
	for region: String in pools:
		for sheet: Variant in pools[region] as Array:
			if not allowed.has(str(sheet)):
				errors.append("npc_pools.%s: sheet %s is not in npc_allowed_sheets" % [region, sheet])
	var sr: Variant = data.get("sheet_recolor", {})
	if sr is Dictionary:
		for folder: String in sr:
			if not allowed.has(folder):
				errors.append("sheet_recolor: %s is not in npc_allowed_sheets" % folder)
			var rc0: Variant = (sr as Dictionary)[folder]
			errors.append_array(recolor_errors("sheet_recolor.%s" % folder, rc0 as Dictionary) if rc0 is Dictionary else ["sheet_recolor.%s: not an object" % folder])
	var sprites: Dictionary = data.get("sprites", {}) as Dictionary
	var marker := "/Actor/Character/"
	for key: String in sprites:
		if not key.begins_with("npc_"):
			continue
		var path := str((sprites[key] as Dictionary).get("path", ""))
		var at := path.find(marker)
		if at < 0:
			continue
		var folder := path.substr(at + marker.length()).get_slice("/", 0)
		if not allowed.has(folder):
			errors.append("%s: sheet %s is not in npc_allowed_sheets" % [key, folder])
	for key: String in sprites:
		var rc: Variant = (sprites[key] as Dictionary).get("recolor")
		if rc != null:
			errors.append_array(recolor_errors("%s.recolor" % key, rc as Dictionary) if rc is Dictionary else ["%s.recolor: not an object" % key])
	var kinds: Array[String] = []
	for pair: Array in _duel_stage().get_script_constant_map()["BEAST_KEYWORDS"]:
		kinds.append(str(pair[1]))
	var sheets: Dictionary = data.get("beast_sheets", {}) as Dictionary
	for kind: String in sheets:
		if not kinds.has(kind):
			errors.append("beast_sheets.%s: not a beast kind" % kind)
		errors.append_array(_beast_entry_errors("beast_sheets." + kind, sheets[kind]))
	if data.has("spirit_sheet"):  # GFX-470
		errors.append_array(_beast_entry_errors("spirit_sheet", data["spirit_sheet"]))
	var by_enemy: Dictionary = data.get("beast_by_enemy", {}) as Dictionary
	for enemy: String in by_enemy:
		errors.append_array(_beast_entry_errors("beast_by_enemy." + enemy, by_enemy[enemy]))
	var foe_sheets: Dictionary = data.get("foe_sheets", {}) as Dictionary  # GFX-448
	for look: String in foe_sheets:
		if not allowed.has(str(foe_sheets[look])):
			errors.append("foe_sheets.%s: sheet %s is not in npc_allowed_sheets" % [look, foe_sheets[look]])
	for key: String in ["foe_look_by_enemy", "foe_look_by_tag"]:
		var m: Dictionary = data.get(key, {}) as Dictionary
		for k: String in m:
			if not foe_sheets.has(str(m[k])):
				errors.append("%s.%s: unknown look %s" % [key, k, m[k]])
	var enemy_path := "res://data/enemies.json"
	if data.has("foe_look_by_enemy") and FileAccess.file_exists(enemy_path):
		var known: Dictionary = {}
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(enemy_path))
		if parsed is Dictionary:
			for en: Variant in (parsed as Dictionary).get("enemies", []) as Array:
				known[str((en as Dictionary).get("id", ""))] = true
		for k: String in data["foe_look_by_enemy"] as Dictionary:
			if not known.has(k):
				errors.append("foe_look_by_enemy.%s: unknown enemy id" % k)
	return errors


static func _beast_entry_errors(label: String, entry: Variant) -> Array[String]:
	var errors: Array[String] = []
	if not (entry is Dictionary):
		errors.append("%s: not an object" % label)
		return errors
	var e: Dictionary = entry
	if not ResourceLoader.exists(str(e.get("path", ""))):
		errors.append("%s: file %s is missing" % [label, e.get("path", "")])
	if not (e.get("frame") is Array) or (e["frame"] as Array).size() != 2:
		errors.append("%s: frame must be [w, h]" % label)
	if not ["side", "dirs"].has(str(e.get("layout", ""))):
		errors.append("%s: layout must be side or dirs" % label)
	if e.has("height") and (not (e["height"] is float or e["height"] is int) or float(e["height"]) < 0.2 or float(e["height"]) > 2.5):
		errors.append("%s: height must be 0.2..2.5" % label)  # GFX-326
	return errors


## Loaded at call time, not named: DuelStage needs the GameState autoload, which headless sim scripts compile without.
static func _duel_stage() -> GDScript:
	return load("res://src/ui/duel_stage.gd") as GDScript


## GFX-324: the pack sheet entry a beast `enemy_id` draws ({} = keep the generated art): beast_by_enemy first,
## then beast_sheets by the enemy's PixelFigure kind.
static func beast_sheet_for(enemy_id: String) -> Dictionary:
	_ensure()
	var by_enemy: Variant = _data.get("beast_by_enemy", {})
	if by_enemy is Dictionary and (by_enemy as Dictionary).get(enemy_id) is Dictionary:
		return (by_enemy as Dictionary)[enemy_id]
	var sheets: Variant = _data.get("beast_sheets", {})
	var kind := str(_duel_stage().call("beast_kind", enemy_id))
	if kind != "" and sheets is Dictionary and (sheets as Dictionary).get(kind) is Dictionary:
		return (sheets as Dictionary)[kind]
	return {}


## GFX-470: the pack sheet entry the encounter strip draws for a spirit figure ({} = keep the generated figure).
static func spirit_sheet() -> Dictionary:
	_ensure()
	var e: Variant = _data.get("spirit_sheet", {})
	return e as Dictionary if e is Dictionary else {}


## GFX-448: the Actor/Character sheet folder a person foe wears ("" = keep the generated art): its enemy id's look,
## else its first tag's look; undead and puppet-like foes keep the generated art.
static func foe_look_sheet(enemy_id: String, tags: Array) -> String:
	_ensure()
	var look := ""
	var by_enemy: Variant = _data.get("foe_look_by_enemy", {})
	if by_enemy is Dictionary:
		look = str((by_enemy as Dictionary).get(enemy_id, ""))  # GFX-457: an explicit entry beats the word filter
	if look == "":
		for word: String in ["shade", "husk", "puppet", "ghost", "colossus", "construct", "guardian"]:
			if enemy_id.contains(word):
				return ""
	if tags.has("beast") or tags.has("undead"):
		return ""
	if look == "":
		var by_tag: Variant = _data.get("foe_look_by_tag", {})
		if by_tag is Dictionary:
			for t: Variant in tags:
				if (by_tag as Dictionary).has(str(t)):
					look = str((by_tag as Dictionary)[str(t)])
					break
	var sheets: Variant = _data.get("foe_sheets", {})
	if look == "" or not (sheets is Dictionary) or not (sheets as Dictionary).has(look):
		return ""
	return str((sheets as Dictionary)[look])


## GFX-324: frame `index` (wraps) of a beast sheet entry as a texture facing right, or null when the file is missing.
static func beast_frame(sheet: Dictionary, index: int) -> Texture2D:
	if sheet.is_empty():
		return null
	var path := str(sheet.get("path", ""))
	if not ResourceLoader.exists(path):
		return null
	var n := maxi(1, int(sheet.get("frames", 1)))
	var i := posmod(index, n)
	var key := "%s#%d" % [path, i]
	if _cache.has(key):
		return _cache[key]
	var loaded: Variant = load(path)
	if not (loaded is Texture2D):
		return null
	var fr: Array = sheet.get("frame", [16, 16])
	var w := float(fr[0])
	var h := float(fr[1])
	var rect := Rect2(float(i) * w, 0.0, w, h)
	if str(sheet.get("layout", "side")) == "dirs":
		rect = Rect2(3.0 * w, float(i) * h, w, h)  # the "right" column, frames down it
	var atlas := AtlasTexture.new()
	atlas.atlas = loaded
	atlas.region = rect
	_cache[key] = atlas
	return atlas


## GFX-324: +1 when the entry's art faces right, -1 when it faces left (multiply the draw flip by it).
static func beast_faces(sheet: Dictionary) -> float:
	return -1.0 if int(sheet.get("faces", 1)) < 0 else 1.0


## GFX-004: registers "sheet_<Sheet>_<dir>" entries (4 walk frames down each column) and returns the key prefix.
static func ensure_sheet(sheet: String) -> String:
	_ensure()
	var prefix := "sheet_%s_" % sheet
	if not _data.has("sprites") or not (_data["sprites"] is Dictionary):
		_data["sprites"] = {}
	var sprites: Dictionary = _data["sprites"]
	var path := "res://assets/third_party/ninja_adventure/Actor/Character/%s/SpriteSheet.png" % sheet
	for i in 4:
		var key: String = prefix + ["down", "up", "left", "right"][i]
		if not sprites.has(key):
			sprites[key] = {"path": path, "region": [i * 16, 0, 16, 64], "frames": 4, "frame_axis": "y", "fps": 8, "pack": "ninja_adventure"}
		var hit: String = prefix + "attack_" + ["down", "up", "left", "right"][i]  # GFX-329: the strike frame under the walk column
		if not sprites.has(hit):
			sprites[hit] = {"path": path, "region": [i * 16, 64, 16, 16], "pack": "ninja_adventure"}
		var rest: String = prefix + "idle_" + ["down", "up", "left", "right"][i]  # GFX-331: the idle frame (top of the column)
		if not sprites.has(rest):
			sprites[rest] = {"path": path, "region": [i * 16, 0, 16, 16], "pack": "ninja_adventure"}
	return prefix


## GFX-004: the sheet a generated villager of `region` draws, "" when the region has no pool. Same id, same sheet.
static func pool_pick(region: String, npc_id: String) -> String:
	var sheets := pool(region)
	if sheets.is_empty():
		return ""
	if not region.begins_with("sect_"):
		sheets = mortal_sheets(sheets)
		if sheets.is_empty():
			sheets = mortal_sheets(pool("qingshi_village"))
		if sheets.is_empty():
			return ""
	return str(sheets[absi(npc_id.hash()) % sheets.size()])


## GFX-409: data/sprites.json "masked_sheets": folders only named NPCs and sect members may draw.
static func masked_sheets() -> Array:
	_ensure()
	return _data.get("masked_sheets", []) as Array


## GFX-409: `sheets` without the masked/red/orange-skinned folders (what a mortal villager may draw).
static func mortal_sheets(sheets: Array) -> Array:
	var masked := masked_sheets()
	var out: Array = []
	for s: Variant in sheets:
		if not masked.has(str(s)):
			out.append(s)
	return out


## GFX-462: the texture path behind sprite `key` ("" when unmapped), with its recolor folded in so two looks compare apart.
static func look_signature(key: String) -> String:
	var e := _entry(key)
	if e.is_empty():
		return ""
	return "%s|%s" % [str(e.get("path", "")), str(e.get("recolor", ""))]


## GFX-462: `foe_path` unless it is the player's own sheet, else the rogue cultivator's folder path (a person foe never
## wears the player's look on the stage). Paths are the Actor/Character sheet paths.
static func foe_sheet_avoiding(player_path: String, foe_path: String) -> String:
	if foe_path != player_path:
		return foe_path
	_ensure()
	var sheets: Variant = _data.get("foe_sheets", {})
	var alt := ""
	if sheets is Dictionary:
		alt = "res://assets/third_party/ninja_adventure/Actor/Character/%s/SpriteSheet.png" % str((sheets as Dictionary).get("rogue_cultivator", ""))
	return alt if alt != foe_path and alt != "" else foe_path


## GFX-320: the sheet a member of `sect_id` draws (pool "sect_<id>", same id, same sheet), "" when the sect has none.
static func sect_pick(sect_id: String, npc_id: String) -> String:
	return pool_pick("sect_" + sect_id, npc_id)


## GFX-321: the Faceset.png of the character folder behind sprite `key` ("player_down", "sheet_X_down", ...), or null.
static func faceset_for_key(key: String) -> Texture2D:
	var path := str(_entry(key).get("path", ""))
	if not path.ends_with("/SpriteSheet.png"):
		return null
	var face := path.replace("SpriteSheet.png", "Faceset.png")
	if not ResourceLoader.exists(face):
		face = path.replace("SpriteSheet.png", "Faceset1.png")  # ManGreen's file name
		if not ResourceLoader.exists(face):
			return null
	var loaded: Variant = load(face)
	if not (loaded is Texture2D):
		return null
	return _sheet_baked(face, loaded)  # GFX-412: the portrait gets the same folder-wide face fix as the walking sheet


## GFX-321: the face of the pack sheet `npc` (an Npc node) draws from; null for a placeholder person.
static func faceset_for(npc: Node) -> Texture2D:
	if npc == null or not npc.has_method("pack_key"):
		return null
	var key := String(npc.pack_key())
	return faceset_for_key(key) if key != "" else null


## Credits for the packs in use: [{id, name, author, license, url}].
static func credits() -> Array[Dictionary]:
	_ensure()
	var out: Array[Dictionary] = []
	var packs: Variant = _data.get("packs", [])
	if packs is Array:
		for p: Variant in packs:
			if p is Dictionary:
				out.append(p)
	return out


## Test hook: replaces a key's texture.
static func override(key: String, tex: Texture2D) -> void:
	_overrides[key] = tex


static func clear_overrides() -> void:
	_overrides.clear()
	_frames.clear()
	for key: String in _test_entries:
		(_data["sprites"] as Dictionary).erase(key)
	_test_entries.clear()


## Test hook: installs a sprite entry (e.g. {"frames": 4}) with its texture.
static func _set_entry_for_test(key: String, entry: Dictionary, tex: Texture2D) -> void:
	_ensure()
	if not _data.has("sprites") or not (_data["sprites"] is Dictionary):
		_data["sprites"] = {}
	(_data["sprites"] as Dictionary)[key] = entry
	_test_entries.append(key)
	_overrides[key] = tex
