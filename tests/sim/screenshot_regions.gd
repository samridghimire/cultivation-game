extends SceneTree
## Screenshots of every region's world scene, for eyeballing placeholder art and
## layout without a display. Needs a GPU-less X server:
## xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 \
##     --resolution 1280x800 -s res://tests/sim/screenshot_regions.gd
## PNGs go to user://screenshots/<region>.png (OUT_DIR). Add `-- --season=Winter` for
## one season (files become <region>_<season>.png) or `-- --season=all` for all four.
## `-- --weather=rain` (clear|cloudy|rain|snow|fog) jumps each region to a day with that weather
## `-- --region=a,b` limits the shots to those region ids.
## (WU-399; files become <region>_<weather>.png; regions that never have it are skipped).
## WU-797: `-- --views` also saves five in-game-camera shots per region at the real zoom, with the HUD, as
## <region>_view_<tl|tr|bl|br|c>.png (four clamped corners and the centre; the name carries the season/weather suffix too).
## QA-297: the family is staged on purpose (it shows the Family Home, FAM-011), so the shot character is
## 40 years old (a wife, sons and daughters fit that age); and each shot clears the log and posts the
## region's own arrival line after the teleport, so the log never shows another region's "Today in".

const OUT_DIR := "user://screenshots"
var regions: Array = []
var i := 0
var frames := 0
var world: Node = null

var started := false
var seasons: Array = []
var si := 0
var weather := ""
var views := false
var view_i := -1  ## -1: the full-map shot is not taken yet; 0..4: the in-game views
var view_wait := 0
const VIEW_IDS := ["tl", "tr", "bl", "br", "c"]

func _start() -> void:
	started = true
	# WU-810: no GPU, so most time goes to drawing frames nobody saves. Draw only the 5 frames before a capture.
	# Needs `--fixed-fps 60` (each frame = 1/60 s of game time, drawn or not). Remove if the game gets GPU particles:
	# frame_post_draw, GPU particles, shader TIME and VisibleOnScreen notifiers only advance on drawn frames.
	RenderingServer.render_loop_enabled = false
	var gs: Node = root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Shot", gs.data, RandomNumberGenerator.new()))
	gs.pending_event = ""
	gs.player.age_days = 40 * Calendar.DAYS_PER_YEAR
	regions = gs.data.regions.keys()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--season="):
			var v := arg.substr(9).capitalize()
			seasons = ["Spring", "Summer", "Autumn", "Winter"] if v == "All" else [v]
		elif arg.begins_with("--region="):
			regions = []
			for rid: String in arg.substr(9).split(","):
				if gs.data.regions.has(rid):
					regions.append(rid)
				else:
					print("skipped '%s': not a region id (abodes such as cloud_piercing_grotto sit inside a region)" % rid)
		elif arg == "--views":
			views = true
		elif arg.begins_with("--weather="):
			weather = arg.substr(10)
	# A spouse and children in every region, so the Family Home (FAM-011) shows.
	var rng := RandomNumberGenerator.new()
	for region_id: String in regions:
		var spouse := Npcs.spawn(gs.npcs, gs.data, rng, {"gender": "female", "region": region_id, "age_years": 28})
		Family.marry(gs.player, spouse, "wife" if gs.player.spouses.is_empty() else "concubine")
		for k in 3:
			var kid := Npcs.spawn(gs.npcs, gs.data, rng, {"age_years": 4 + k * 3, "region": region_id})
			gs.player.children.append(kid.id)
	_load()

func _load() -> void:
	var gs: Node = root.get_node("GameState")
	gs.current_region = regions[i]
	if not seasons.is_empty():
		# Middle of the season's second month: season index * 3 months + 1.
		var idx: int = ["Spring", "Summer", "Autumn", "Winter"].find(seasons[si])
		root.get_node("GameClock").total_days = (idx * 3 + 1) * Calendar.DAYS_PER_MONTH + 15
	if weather != "":
		var found := -1
		for d in range(30, 1500):
			if Weather.of(gs.data, regions[i], d) == weather:
				found = d
				break
		if found < 0:
			print("no %s day in %s" % [weather, regions[i]])
			i += 1
			if i >= regions.size():
				quit()
				return
			_load()
			return
		root.get_node("GameClock").total_days = found
	if world != null:
		world.queue_free()
	# QA-297: forget the start-up log (it holds Qingshi Village's line) and post this region's own.
	root.get_node("EventBus").clear_history()
	gs.world_flags.erase("arrival_day")
	gs._post_arrival_line()
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	frames = 0
	view_i = -1
	view_wait = 0

func _process(_d: float) -> bool:
	if not started:
		_start()
		return false
	frames += 1
	RenderingServer.render_loop_enabled = (view_wait >= 1) if view_i >= 0 else frames >= 11
	if view_i >= 0:
		return _view_step()
	if frames == 10:
		var cam: Camera2D = world.get_node("Player").get_node_or_null("Camera2D")
		if cam != null:
			cam.enabled = false
		var c := Camera2D.new()
		world.add_child(c)
		c.position = Vector2(800, 500)
		c.zoom = Vector2(0.8, 0.8)
		c.make_current()
	if frames == 16:
		DirAccess.make_dir_recursive_absolute(OUT_DIR)
		var fname: String = regions[i] if seasons.is_empty() else "%s_%s" % [regions[i], seasons[si]]
		if weather != "":
			fname = "%s_%s" % [regions[i], weather]
		root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [OUT_DIR, fname])
		print("saved %s" % ProjectSettings.globalize_path("%s/%s.png" % [OUT_DIR, fname]))
		RenderingServer.render_loop_enabled = false
		if views:
			_begin_views()
			return false
		return _advance()
	return false

## Next region (then next season); true when every shot is taken.
func _advance() -> bool:
	i += 1
	if i >= regions.size():
		i = 0
		si += 1
		if si >= seasons.size():
			GroundCache.flush()  # WU-816: finish background bakes before quit
			return true
	_load()
	return false

## WU-797: hand the view back to the player's own camera (real zoom, map limits) for the corner shots.
func _begin_views() -> void:
	var player: Node2D = world.get_node("Player")
	var cam: Camera2D = player.get_node_or_null("Camera2D")
	for ch in world.get_children():
		if ch is Camera2D:
			ch.queue_free()
	if cam != null:
		cam.enabled = true
		cam.make_current()
	view_i = 0
	view_wait = 0
	_place_view()

func _place_view() -> void:
	var player: Node2D = world.get_node("Player")
	var ms: Vector2 = Vector2(world.map_size)
	var pts: Array = [Vector2(0, 0), Vector2(ms.x, 0), Vector2(0, ms.y), ms, ms / 2.0]
	player.position = pts[view_i]
	var cam: Camera2D = player.get_node_or_null("Camera2D")
	if cam != null:
		cam.reset_smoothing()
	view_wait = 0

func _view_step() -> bool:
	view_wait += 1
	if view_wait < 14:  # GFX-534: the camera jump + plate re-spread need ~10 frames; 6 shot Spring view_c with a plate cut by the edge
		return false
	var fname: String = regions[i] if seasons.is_empty() else "%s_%s" % [regions[i], seasons[si]]
	if weather != "":
		fname = "%s_%s" % [regions[i], weather]
	var path := "%s/%s_view_%s.png" % [OUT_DIR, fname, VIEW_IDS[view_i]]
	root.get_viewport().get_texture().get_image().save_png(path)
	print("saved %s" % ProjectSettings.globalize_path(path))
	RenderingServer.render_loop_enabled = false
	view_i += 1
	if view_i < VIEW_IDS.size():
		_place_view()
		return false
	view_i = -1
	return _advance()
