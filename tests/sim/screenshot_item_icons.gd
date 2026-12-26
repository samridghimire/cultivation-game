extends SceneTree
## WU-783: contact sheets of every item's icon (ItemIcon.for_id), 1280x800 pages, 48 px cells, the item name under each icon in 10 px text.
## xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 --resolution 1280x800 \
##     -s res://tests/sim/screenshot_item_icons.gd
## PNGs go to user://screenshots/items/sheet_<n>.png. `-- --kind=armor` keeps one equip slot (WU-800). `-- --fallback` lists only items with no icon_<item id> sprite (shared kind icons).

const OUT_DIR := "user://screenshots/items"
const COLS := 13
const ROWS := 11

var ids: Array = []
var data: GameData = null
var page := 0
var frames := 0
var holder: Control = null

func _process(_d: float) -> bool:
	frames += 1
	# WU-810: no GPU, so most time goes to drawing frames nobody saves. Draw only the 5 frames before a capture.
	# Needs `--fixed-fps 60` (each frame = 1/60 s of game time, drawn or not). Remove if the game gets GPU particles:
	# frame_post_draw, GPU particles, shader TIME and VisibleOnScreen notifiers only advance on drawn frames.
	RenderingServer.render_loop_enabled = frames >= 3  # pages build and capture 3 frames apart, so only start-up is skipped
	if frames == 3:
		data = GameData.load_from_dir()
		ids = data.items.keys()
		ids.sort()
		if OS.get_cmdline_user_args().has("--fallback"):
			ids = ids.filter(func(id: String) -> bool: return Sprites.texture("icon_" + id) == null)
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--kind="):
				var slot_kind := a.substr(7)
				ids = ids.filter(func(id: String) -> bool:
					var eq: Dictionary = data.items[id].get("equip", {})
					return eq.get("slot", "") == slot_kind)
		DirAccess.make_dir_recursive_absolute(OUT_DIR)
		_build_page()
	elif frames > 3 and (frames - 3) % 3 == 0:
		root.get_viewport().get_texture().get_image().save_png("%s/sheet_%d.png" % [OUT_DIR, page])
		page += 1
		if page * COLS * ROWS >= ids.size():
			print("item icon sheets: %d pages, %d items" % [page, ids.size()])
			quit(0)
			return true
		_build_page()
	return false


func _build_page() -> void:
	if holder != null:
		holder.queue_free()
	holder = ColorRect.new()
	(holder as ColorRect).color = Color("2a2420")
	holder.size = Vector2(1280, 800)
	root.add_child(holder)
	var start := page * COLS * ROWS
	for slot in COLS * ROWS:
		var idx := start + slot
		if idx >= ids.size():
			break
		var id: String = ids[idx]
		var pos := Vector2((slot % COLS) * 98 + 4, (slot / COLS) * 72 + 4)
		var tr := TextureRect.new()
		tr.texture = ItemIcon.for_id(data, id)
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size = Vector2(48, 48)
		tr.position = pos + Vector2(24, 0)
		holder.add_child(tr)
		var l := Label.new()
		l.text = id.substr(0, 17)
		l.add_theme_font_size_override("font_size", 10)
		l.position = pos + Vector2(0, 50)
		l.size = Vector2(96, 14)
		holder.add_child(l)
