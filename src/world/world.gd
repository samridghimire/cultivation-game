extends Node2D
## The current region, built from data/regions.json: ground, paths and every
## interactable place. Travelling reloads this scene for the new region.
## Placeholder art is drawn in _draw().
## Running this scene directly (F6) starts a debug session automatically.

## Script for each place 'type' in data/regions.json.
const PLACE_SCRIPTS := {
	"meditation": preload("res://src/world/interactables/meditation_spot.gd"),
	"merchant": preload("res://src/world/interactables/merchant.gd"),
	"sect_hall": preload("res://src/world/interactables/sect_hall.gd"),
	"workshop": preload("res://src/world/interactables/workshop.gd"),
	"clinic": preload("res://src/world/interactables/clinic.gd"),
	"orphanage": preload("res://src/world/interactables/orphanage.gd"),
	"deed_giver": preload("res://src/world/interactables/deed_giver.gd"),
	"explore": preload("res://src/world/interactables/explore_site.gd"),
	"travel": preload("res://src/world/interactables/travel_point.gd"),
	"gather": preload("res://src/world/interactables/gather_site.gd"),
	"fishing": preload("res://src/world/interactables/fishing_spot.gd"),
	"field_plot": preload("res://src/world/interactables/field_plot.gd"),
	"secret_realm": preload("res://src/world/interactables/secret_realm_entrance.gd"),
	"auction": preload("res://src/world/interactables/auction_house.gd"),
	"bounty_board": preload("res://src/world/interactables/bounty_board.gd"),
	"inheritance": preload("res://src/world/interactables/inheritance_grounds.gd"),
	"shrine": preload("res://src/world/interactables/shrine.gd"),
	"well": preload("res://src/world/interactables/well.gd"),
	"coop": preload("res://src/world/interactables/coop.gd"),
}
## Place keys that are layout, not script properties.
const LAYOUT_KEYS := ["type", "pos"]
const NPC_SCRIPT := preload("res://src/world/interactables/npc.gd")
const ABODE_SCRIPT := preload("res://src/world/interactables/abode.gd")
const ROAMER_SCRIPT := preload("res://src/world/interactables/roamer.gd")
const FAMILY_HOME_SCRIPT := preload("res://src/world/interactables/family_home.gd")
## Placeholder body color of generated NPCs by gender.
const GENDER_COLORS := {"male": Color("8fb3e0"), "female": Color("e6a3c4")}

const CAMERA_MARGIN_TOP := 40
const CAMERA_MARGIN_BOTTOM := 60
var map_size := Vector2(1600, 1000)
## Canvas origin last seen by _process (WU-269).
var _last_canvas_origin := Vector2.INF
## Where the player stood when the name labels last faded (GFX-015).
var _last_label_pos := Vector2.INF
var _region: Dictionary = {}
## Scenery.place() output, drawn under everything else.
var _decor: Array[Dictionary] = []
var _place_keepouts: Array[Rect2] = []  # GFX-407: place rects, for white winter crowns
## GFX-139: Scenery.undergrowth of the region's tree groves, drawn under the decor.
var _undergrowth: Array[Dictionary] = []
var _square: Dictionary = {}  ## GFX-131: Scenery.village_square of a map.square region, else empty
var _clump_trees: Array[Dictionary] = []  ## GFX-495: Scenery.decor_clump_trees of the region
var _pens: Array[Dictionary] = []  ## GFX-495: Scenery.decor_pens of the region
var _yards: Dictionary = {}  ## GFX-127: Scenery.village_yards of a map.yards region, else empty
var _market_dress: Dictionary = {}  ## GFX-126: Scenery.market_props of a map.market region, else empty
var _marsh: Dictionary = {}  ## GFX-125: Scenery.marsh_features of a bog region, else empty
## Seasonal tint (CanvasModulate only affects this canvas, not the HUD CanvasLayer).
var _season_tint: CanvasModulate
var _day_tween: Tween  ## GFX-217
var _tint_tween: Tween
var _night_glow: NightGlow
var _season := ""
var _relief: Array[Dictionary] = []  # GFX-109
var _crags: Array[Dictionary] = []  # GFX-123
var _peak: Dictionary = {}  # GFX-205: PeakDressing.layout of a peak region
var _edge: Array[Dictionary] = []  # GFX-110
var _ambient: Node
var _critters: CritterLayer  # GFX-086: hens, ducks, butterflies
var _cloud_wisps: CloudWisps  # GFX-113: drifting wisps over a mountain region (map.high.wisps)
var _mist_bands: MistBands  # GFX-091: drifting mist over misty regions
var _village_life: VillageLife
var _winter_breath: WinterBreath  # GFX-294
var _market_life: MarketLife  # GFX-119
var _court_drill: CourtDrill  # GFX-241
var _contest_stage: ContestStage  # GFX-253
var _lecture_scene: LectureHallScene  # WU-641
var _outing_gathering: OutingGathering  # GFX-277
var _year_end_courtyard: YearEndCourtyard  # GFX-285
var _follower: Follower  # GFX-280
var _stage_month := -1  # GFX-255
var _water_life: WaterLife
var _rain_puddles: RainPuddles  ## GFX-184
var _rain_eaves: RainEaves  ## GFX-190
## PERF-019: seconds between label re-spreads while only the camera moves (a spread costs 2-4 ms).
const WALK_RESPREAD_INTERVAL := 0.2
var _spread_clock := 0.0  ## WU-429: seconds since the last label spread from a moving beast.
var _roamer_spread_pos := {}
var _tracks: Array[Dictionary] = []  ## WU-450: a great beast's trail of prints
var _tracks_shape := "paw"
var _clear_zones := {"rects": [] as Array[Rect2], "points": [] as Array[Vector2], "arrival": [] as Array[Vector2]}  ## GFX-062
var _weather_kind := "clear"
## The pinned weather, readable by UI that draws its own sky (the duel stage, GFX-038); "" = none.
static var pinned_weather := ""
var _forced_weather := ""  # GFX-036: screenshots/tests pin the weather here
var _lightning_timer: Timer
var _strikes := 0
## Festival stalls beside merchants (WU-097), rebuilt when the day or region changes.
var _stalls: Array[Node2D] = []
## GFX-093: bunting and lanterns around the festival square.
var _festival_decor: FestivalDecor = null
var _merchant_spots: Array[Vector2] = []
var _timed_places: Dictionary = {}  # display_name -> node, places with open_days (MARKET-002)

@onready var player: Player = $Player


## WU-401: day each villager last greeted (npc id -> day), the bubble showing now, modal state.
var _greeted: Dictionary = {}
var _greet_bubble: Control = null
var _greet_modal := false
## GFX-043: snow-day footprints behind the player (world positions, oldest first, max 12).
var _footprints: Footprints  ## GFX-212
var _foliage: FoliageFx  ## GFX-214


## PERF-015: when `lapping`, `_ready` adds the microseconds each build step took to `lap_log` (step name -> usec).
static var lapping := false
static var lap_log: Dictionary = {}
var _lap_t := 0


func _lap(step: String) -> void:
	if not lapping:
		return
	var now := Time.get_ticks_usec()
	lap_log[step] = int(lap_log.get(step, 0)) + now - _lap_t
	_lap_t = Time.get_ticks_usec()


func _ready() -> void:
	StartupLaps.lap("-> world _ready")
	_lap_t = Time.get_ticks_usec()
	(func() -> void: StartupLaps.lap("world _ready..first frame")).call_deferred()
	if not GameState.has_session():
		GameState.rng.randomize()
		GameState.start_new_game(CharacterFactory.create("Debug Disciple", GameState.data, GameState.rng))
	_region = GameState.data.regions.get(GameState.current_region, {})
	var map: Dictionary = _region.get("map", {})
	map_size = _vec(map.get("size", [map_size.x, map_size.y]))
	Interactable.ground_style = str(map.get("ground_style", "grass"))
	player.snowy = GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"  # GFX-117
	player.position = _vec(_region.get("spawn", [map_size.x / 2.0, map_size.y / 2.0]))
	_build_season_tint()
	_build_beast_arrow()
	add_child(GoalMarker.new())  # WU-567
	add_child(SeasonMarkers.new())  # WU-639
	_lap("setup")
	_build_decor()
	_lap("props/decor")
	_refresh_ambient()
	get_tree().create_timer(2.0).timeout.connect(func() -> void: GroundWarm.warm_all(GameState.data, GameState.current_region, GameClock.total_days))  # PERF-017
	Settings.changed.connect(_on_setting_changed)
	_lap("ambient")
	_build_places()
	_build_place_sounds()
	_lap("places")
	_refresh_stalls()
	_place_at_spawn_anchor()
	_lap("stalls")
	_build_npcs()
	_lap("npc haunts")
	_build_roamers()
	_lap("roamers")
	_build_forage()
	_build_eggs()
	_lap("forage/eggs")
	_build_bounds()
	_build_landmark_bodies()
	_limit_camera()
	_fit_pixel_zoom()
	_lap("bounds/camera")
	get_viewport().size_changed.connect(_fit_pixel_zoom)
	_last_label_pos = player.position
	for node in get_children():
		if node is Interactable:
			(node as Interactable).refresh_label_alpha(player.position)
	_spread_on_screen()
	_lap("labels")
	var hud := get_node_or_null("HUD")
	if hud != null:
		hud.hints_changed.connect(_mark_hinted.bind(hud))
		_mark_hinted(hud)
	EventBus.ui_modal_changed.connect(_on_modal_changed)
	EventBus.region_changed.connect(_on_region_changed)
	EventBus.contest_finished.connect(_on_contest_finished)
	EventBus.roamers_changed.connect(_on_roamers_changed)
	EventBus.breakthrough_attempted.connect(_on_player_realm_changed)  # WU-522
	EventBus.player_changed.connect(_on_player_changed_tags)  # WU-526: devour, pills, respawn
	EventBus.forage_changed.connect(_build_forage)
	EventBus.pickup_noted.connect(_on_pickup_noted)
	EventBus.friend_rose.connect(_on_friend_rose)
	EventBus.forage_changed.connect(_build_eggs)
	get_tree().auto_accept_quit = false


func _build_season_tint() -> void:
	_season_tint = CanvasModulate.new()
	_season = Calendar.season_of(GameClock.total_days)
	_weather_kind = _weather_today()
	_season_tint.color = _tint_for(_season)
	add_child(_season_tint)
	GameClock.days_advanced.connect(_on_days_advanced)
	EventBus.time_skipped.connect(_on_time_skipped)


## GFX-217: a multi-day skip plays quick dusk-night-dawn cycles on the tint (none when reduced or ambient is off).
func _on_time_skipped(days: int, _summary: Dictionary) -> void:
	if not DayLight.plays_cycle(days, MotionFx.reduced(), bool(Settings.get_value("ambient_effects"))) or _season_tint == null:
		return
	var cycles := DayLight.cycles_for(days)
	var total: float = [1.6, 2.0, 2.2][cycles - 1]
	if _day_tween != null:
		_day_tween.kill()
	if _tint_tween != null:
		_tint_tween.kill()
	if _night_glow == null:
		_night_glow = NightGlow.new()
		add_child(_night_glow)
	_night_glow.boost = NightGlow.WINTER_BOOST if _season == "Winter" else 1.0
	_night_glow.setup(_region.get("map", {}).get("landmarks", []), _region.get("places", []))
	var cycle_len := total / cycles
	_day_tween = create_tween()
	_day_tween.tween_method(_apply_day_phase.bind(cycle_len), 0.0, float(cycles) * cycle_len, cycle_len * cycles)
	_day_tween.tween_callback(_end_day_cycle)


func _apply_day_phase(t: float, cycle_len: float) -> void:
	var phase := fposmod(t / cycle_len, 1.0)
	_season_tint.color = DayLight.tint_at(phase, _tint_for(_season))
	_night_glow.strength = DayLight.lamp_strength(phase)


func _end_day_cycle() -> void:
	_season_tint.color = _tint_for(_season)
	if _night_glow != null:
		_night_glow.strength = 0.0
	_day_tween = null


func _on_days_advanced(_days: int) -> void:
	var month := Calendar.month_of(GameClock.total_days)
	if _stage_month != month:  # GFX-255: the contest stage and court drill follow the month while you stand here
		_stage_month = month
		_refresh_court_drill()
		_refresh_contest_stage()
	_refresh_outing_gathering()
	_refresh_year_end_courtyard()
	_refresh_follower()
	_refresh_lecture_scene()  # WU-641: the lecture window opens with the month and closes once attended
	queue_redraw()  # WU-494: the jetty project may have moved on
	_build_roamers()
	_build_forage()
	_build_eggs()
	_refresh_stalls()
	_refresh_timed_places()
	var season := Calendar.season_of(GameClock.total_days)
	var weather := _weather_today()
	if season == _season and weather == _weather_kind:
		_refresh_puddles()  # GFX-184: yesterday's rain may have just dried
		return
	_season = season
	_weather_kind = weather
	var winter := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	for node: Node in get_children():  # GFX-114: snow caps / dormant beds follow a season change while you stay
		if node is Interactable and (node as Interactable).winter != winter:
			(node as Interactable).winter = winter
			(node as Interactable).queue_redraw()
	queue_redraw()
	_refresh_ambient()
	if _day_tween != null:  # GFX-217: a cycle is running; it ends on the new season's tint itself
		return
	if _tint_tween != null:
		_tint_tween.kill()
	_tint_tween = create_tween()
	_tint_tween.tween_property(_season_tint, "color", _tint_for(season), 0.6)


## The weather for a region and day, honouring a pinned (screenshot/test) weather.
static func weather_today(data: GameData, rid: String, day: int) -> String:
	if pinned_weather != "":
		return pinned_weather
	return Weather.of(data, rid, day)


func _weather_today() -> String:
	if _forced_weather != "":
		return _forced_weather
	return Weather.of(GameState.data, GameState.current_region, GameClock.total_days)


## Screenshots/tests only: pins the weather kind so clock advances do not replace it.
func force_weather(kind: String) -> void:
	_forced_weather = kind
	pinned_weather = kind
	_weather_kind = kind
	if _season_tint != null:
		_season_tint.color = _tint_for(_season)
	queue_redraw()
	_refresh_ambient()


## Season tint dimmed by the day's weather.
func _tint_for(season: String) -> Color:
	return Calendar.season_tint(season) * (Ambient.weather_plan(_weather_kind)["tint"] as Color)


## The region's map.mist (0..1, default 1): scales fog sheets and mist particles (GFX-044).
func _mist_strength() -> float:
	return clampf(float(_region.get("map", {}).get("mist", 1.0)), 0.0, 1.0)


## Rebuilds the particle layer for the region, season and "Ambient effects" setting.
func _refresh_ambient() -> void:
	_refresh_village_life()
	_refresh_mist_bands()
	_refresh_cloud_wisps()
	_refresh_market_life()
	_refresh_court_drill()
	_refresh_contest_stage()
	_refresh_lecture_scene()
	_refresh_outing_gathering()
	_refresh_year_end_courtyard()
	_refresh_follower()
	_stage_month = Calendar.month_of(GameClock.total_days)
	if _ambient != null:
		_ambient.queue_free()
		_ambient = null
	if not Settings.get_value("ambient_effects"):
		return
	var plan := Ambient.weather_plan(_weather_kind)
	var mist_kind := Ambient.kind_for(_region.get("map", {}).get("ambient", {}), _season)
	_refresh_fog_water(bool(plan["fog"]) or (mist_kind == "mist" and str(plan["emitter"]) == ""))  # GFX-512: mist days too
	if plan["fog"]:
		_ambient = Ambient.make_fog(map_size, not Settings.get_value("reduce_motion"), _mist_strength())
	elif plan["emitter"] == "rain":
		_ambient = Ambient.make_rain(map_size)
	elif plan["emitter"] == "storm":
		_ambient = Ambient.make_storm_rain(map_size)
	elif plan["emitter"] == "snow":
		_ambient = Ambient.make_emitter("snow", map_size)
	else:
		var kind := Ambient.kind_for(_region.get("map", {}).get("ambient", {}), _season)
		if kind == "":
			return
		_ambient = Ambient.make_emitter(kind, map_size, _mist_strength())
	add_child(_ambient)
	_start_lightning()


## GFX-241: disciples drilling on the court of the home sect hall (none in rain/storm or at a festival).
func _refresh_court_drill() -> void:
	if _court_drill == null:
		_court_drill = CourtDrill.new()
		_court_drill.name = "CourtDrill"
		add_child(_court_drill)
		move_child(_court_drill, 0)
	_court_drill.visible = false
	_court_drill.set_process(false)
	var rid := String(_region.get("id", GameState.current_region))
	var contest_hall := _contest_hall(rid)
	if not contest_hall.is_empty() and Sects.staged_contest(GameState.data, String(contest_hall["sect"]), GameClock.total_days) != "":
		return  # GFX-253: the stage takes the court this month
	var festival := false
	for instance: Dictionary in WorldEvents.active_in(GameState.world_events, rid):
		festival = festival or WorldEvents.is_festival(GameState.data, String(instance["id"]))
	if not CourtDrill.drill_today(_weather_kind, festival) or LectureHallScene.staged(GameState.player, GameState.data, rid, GameClock.total_days):
		return  # WU-641: the lecture takes the hall front
	for place: Dictionary in _region.get("places", []):
		var drill_id := SectCourt.drill_sect_id(place, rid, GameState.data.sects)  # GFX-247
		if drill_id == "":
			continue
		var def: SectDef = GameState.data.sects.get(drill_id)
		if def == null or def.home_region != rid or def.court_drill.is_empty():
			continue
		var hall := Rect2(_vec(place["pos"]) - _vec(place.get("size", [64, 64])) / 2.0, _vec(place.get("size", [64, 64])))
		var blockers: Array[Vector2] = []
		for spot: Array in _region.get("npc_spots", []):  # people's stands stay uncovered
			blockers.append(Vector2(float(spot[0]), float(spot[1])))
		for other: Dictionary in _region.get("places", []):  # GFX-243: nor a neighbour's door or label anchor
			if other != place:
				blockers.append(_vec(other["pos"]))
		_court_drill.setup(def, SectCourt.court_rect(place, _region), hall, blockers, not MotionFx.reduced() and bool(Settings.get_value("ambient_effects")))
		return


## GFX-253: {sect, place} of the sect hall in this region that drills/holds a contest, or {}.
func _contest_hall(rid: String) -> Dictionary:
	for place: Dictionary in _region.get("places", []):
		var sid := SectCourt.drill_sect_id(place, rid, GameState.data.sects)
		var def: SectDef = GameState.data.sects.get(sid)
		if def != null and def.home_region == rid and not def.contest.is_empty():
			return {"sect": sid, "place": place}
	return {}


## GFX-253: the contest platform on the hall court in the sect's contest month.
func _refresh_contest_stage() -> void:
	if _contest_stage == null:
		_contest_stage = ContestStage.new()
		_contest_stage.name = "ContestStage"
		add_child(_contest_stage)
		move_child(_contest_stage, 0)
	_contest_stage.visible = false
	_contest_stage.set_process(false)
	var found := _contest_hall(String(_region.get("id", GameState.current_region)))
	if found.is_empty():
		return
	var def: SectDef = GameState.data.sects[found["sect"]]
	var place: Dictionary = found["place"]
	var hall := Rect2(_vec(place["pos"]) - _vec(place.get("size", [64, 64])) / 2.0, _vec(place.get("size", [64, 64])))
	var blockers: Array[Vector2] = []
	for spot: Array in _region.get("npc_spots", []):
		blockers.append(Vector2(float(spot[0]), float(spot[1])))
	for other: Dictionary in _region.get("places", []):
		if other != place:
			blockers.append(_vec(other["pos"]))
	var avoid: Array[Rect2] = [Rect2(hall.position - Vector2(0, 24), Vector2(hall.size.x, 24))]  # the hall's own label strip
	for other: Dictionary in _region.get("places", []):  # GFX-255: neighbours and their labels stay clear
		if other != place:
			var op := _vec(other["pos"])
			var osz := _vec(other.get("size", [64, 64]))
			avoid.append(Rect2(op - osz / 2.0 - Vector2(0, 24), osz + Vector2(0, 24)))
	for b in blockers:
		avoid.append(Rect2(b - Vector2(60, 28), Vector2(120, 40)))  # label plates of people and posts
	_contest_stage.setup(def, SectCourt.court_rect(place, _region), hall, blockers, map_size, GameClock.total_days,
		SectCourt.court_style(place) == "planks", not MotionFx.reduced() and bool(Settings.get_value("ambient_effects")), avoid,
		Sects.staged_contest(GameState.data, String(found["sect"]), GameClock.total_days))


## GFX-277: the outing party at the gate while the member's outing window is open.
func _refresh_outing_gathering() -> void:
	if _outing_gathering == null:
		_outing_gathering = OutingGathering.new()
		_outing_gathering.name = "OutingGathering"
		add_child(_outing_gathering)
		move_child(_outing_gathering, 0)
	var rid := String(_region.get("id", GameState.current_region))
	var on := OutingGathering.staged(GameState.player, GameState.data, rid, GameClock.total_days)
	var sect: SectDef = GameState.data.sects[String(GameState.player.sect["id"])] if on else null
	_outing_gathering.setup(on, sect, SectCourt.gate(_region))
	_spread_on_screen()


## GFX-285: lanterns and the friend guests in the hall courtyard while the year-end gathering is open.
func _refresh_year_end_courtyard() -> void:
	if _year_end_courtyard == null:
		_year_end_courtyard = YearEndCourtyard.new()
		_year_end_courtyard.name = "YearEndCourtyard"
		add_child(_year_end_courtyard)
		move_child(_year_end_courtyard, 0)
	var rid := String(_region.get("id", GameState.current_region))
	var on := YearEndCourtyard.staged(GameState.player, GameState.data, rid, GameClock.total_days)
	var found := _contest_hall(rid) if on else {}
	if found.is_empty():
		_year_end_courtyard.setup(false, null, Rect2(), 0)
		return
	var guests := Sects.year_end_guests(GameState.player, GameState.data, GameState.npcs, GameState.world_flags)
	var avoid: Array[Rect2] = []  # GFX-290: posts keep off other places and abodes
	for other: Dictionary in _region.get("places", []):
		if other != found["place"]:
			var osz := _vec(other.get("size", [64, 64]))
			avoid.append(Rect2(_vec(other["pos"]) - osz / 2.0, osz))
	for abode: Dictionary in _region.get("abodes", []):
		var asz := _vec(abode.get("size", [80, 60]))
		avoid.append(Rect2(_vec(abode.get("pos", [0, 0])) - asz / 2.0, asz))
	_year_end_courtyard.setup(true, GameState.data.sects[String(found["sect"])], SectCourt.court_rect(found["place"], _region), guests.size(), avoid)


## GFX-280: today's companion friend walks behind the player; their own NPC node hides meanwhile.
func _refresh_follower() -> void:
	var id := ""
	if GameState.player != null and player != null:
		id = Folk.companion_today(GameState.player, GameClock.total_days)
		if id != "" and (not GameState.npcs.has(id) or not GameState.npcs[id].alive):
			id = ""
	if id == "":
		if _follower != null:
			_follower.queue_free()
			_follower = null
	elif _follower == null or _follower.npc_id != id:
		if _follower != null:
			_follower.queue_free()
		_follower = Follower.new()
		_follower.name = "Follower"
		var color := Color("e6bf99")
		for node in get_children():
			if node is Interactable and node.get("npc_id") == id:
				color = node.color
		_follower.setup(id, String(GameState.npcs[id].name), player, color)
		add_child(_follower)
		move_child(_follower, player.get_index())
	_sync_lecture_mate_node()


func follower_id() -> String:
	return _follower.npc_id if _follower != null and is_instance_valid(_follower) and not _follower.is_queued_for_deletion() else ""


## WU-641: the lecturing elder and seated disciples in front of the member's home hall while the lecture is open.
func _refresh_lecture_scene() -> void:
	if _lecture_scene == null:
		_lecture_scene = LectureHallScene.new()
		_lecture_scene.name = "LectureHallScene"
		add_child(_lecture_scene)
		_lecture_scene.plate_avoid = _place_label_rects  # WU-699
		move_child(_lecture_scene, 0)
	var rid := String(_region.get("id", GameState.current_region))
	var on := LectureHallScene.staged(GameState.player, GameState.data, rid, GameClock.total_days)
	var place := {}
	if on:
		for pl: Dictionary in _region.get("places", []):
			if SectCourt.drill_sect_id(pl, rid, GameState.data.sects) == String(GameState.player.sect["id"]):
				place = pl
				break
	if place.is_empty():
		_lecture_scene.setup(false, null, Rect2(), [], map_size, false)
		_lecture_mate_id = ""
		_sync_lecture_mate_node()
		return
	var hall := Rect2(_vec(place["pos"]) - _vec(place.get("size", [64, 64])) / 2.0, _vec(place.get("size", [64, 64])))
	var blockers: Array[Vector2] = []
	var avoid: Array[Rect2] = []  # WU-674
	for spot: Array in _region.get("npc_spots", []):
		blockers.append(Vector2(float(spot[0]), float(spot[1])))
	for other: Dictionary in _region.get("places", []):
		if other != place:
			blockers.append(_vec(other["pos"]))
			var osz := _vec(other.get("size", [64, 64]))
			avoid.append(Rect2(_vec(other["pos"]) - osz / 2.0, osz))
	for abode: Dictionary in _region.get("abodes", []):
		var asz := _vec(abode.get("size", [80, 60]))
		avoid.append(Rect2(_vec(abode.get("pos", [0, 0])) - asz / 2.0, asz))
	var named_here: Array[Vector2] = []
	for stand: Vector2 in _named_stands().values():  # GFX-401: nobody sits on a named person or their plate ([REVIEW] settled once)
		named_here.append(stand)
	avoid.append_array(LectureHallScene.stand_keepouts(named_here))
	var mate_id := Sects.lecture_mate(GameState.player, GameState.data, GameState.npcs, GameState.world_flags)
	var mate_name: String = GameState.npcs[mate_id].name if mate_id != "" else ""
	_lecture_scene.setup(true, GameState.data.sects[String(GameState.player.sect["id"])], hall, blockers, map_size, not MotionFx.reduced() and bool(Settings.get_value("ambient_effects")), mate_id, mate_name, avoid)
	_lecture_mate_id = mate_id
	_sync_lecture_mate_node()
	_spread_on_screen()  # GFX-275: labels clear the newly seated figures


var _lecture_mate_id := ""  ## WU-651: the sect-mate seated in the lecture; their walking node is hidden meanwhile


## WU-651: the seated lecture-mate is drawn by the scene, so their walking NPC node hides (and stops being talkable).
func _sync_lecture_mate_node() -> void:
	for node in get_children():
		if node is Interactable and node.get("npc_id") != null:
			var seated: bool = (_lecture_mate_id != "" and node.npc_id == _lecture_mate_id) or (follower_id() != "" and node.npc_id == follower_id())
			node.visible = not seated
			node.set_deferred("monitorable", not seated)
			node.set_deferred("monitoring", not seated)


## GFX-119: awning stalls, carts, lantern strings and shoppers of a map.market region.
func _refresh_market_life() -> void:
	if _market_life == null:
		_market_life = MarketLife.new()
		_market_life.name = "MarketLife"
		add_child(_market_life)
		move_child(_market_life, 0)
	_market_life.setup(_region, _season, _weather_kind, GameClock.total_days, not MotionFx.reduced() and bool(Settings.get_value("ambient_effects")))


## GFX-113: slow cloud wisps over the cliffs of a map.high region; off with Ambient effects, still under reduced motion.
func _refresh_cloud_wisps() -> void:
	if _cloud_wisps == null:
		_cloud_wisps = CloudWisps.new()
		_cloud_wisps.name = "CloudWisps"
		add_child(_cloud_wisps)
	var on: bool = bool(Settings.get_value("ambient_effects"))
	_cloud_wisps.setup(_region if on else {}, map_size, not MotionFx.reduced())


## GFX-091: soft mist bands above the ground, under figures; off with Ambient effects.
func _refresh_mist_bands() -> void:
	if _mist_bands == null:
		_mist_bands = MistBands.new()
		_mist_bands.name = "MistBands"
		add_child(_mist_bands)
		move_child(_mist_bands, 0)
	# Only regions that name map.mist are misty; the 1.0 default of _mist_strength() is for fog sheets.
	var base := MistBands.region_mist(_region.get("map", {}))
	var on: bool = bool(Settings.get_value("ambient_effects")) and base > 0.0
	_mist_bands.setup(GameState.current_region, MistBands.strength(base, _weather_kind == "fog") if on else 0.0, map_size, not MotionFx.reduced(), GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter")


## GFX-040: chimney smoke, pond ripples, jumping fish and birds, rebuilt on season/weather change.
func _refresh_village_life() -> void:
	if _village_life == null:
		_village_life = VillageLife.new()
		_village_life.name = "VillageLife"
		add_child(_village_life)
	_village_life.setup(_region, _season, _weather_kind, MotionFx.reduced(), map_size)
	if _winter_breath == null:
		_winter_breath = WinterBreath.new()
		_winter_breath.name = "WinterBreath"
		add_child(_winter_breath)
	_winter_breath.setup(GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter", MotionFx.reduced())
	if _water_life == null:
		_water_life = WaterLife.new()
		_water_life.name = "WaterLife"
		add_child(_water_life)
		move_child(_water_life, 0)  # WU-429: under the player, beasts and people
	var frozen := Fishing.is_iced(GameState.data, GameState.current_region, _season)
	var pool_rects: Array[Rect2] = []  # GFX-194: the bog's open water takes rain rings too (not under winter ice)
	if GroundTiles.ground_season(_season, _region.get("map", {})) != "Winter":
		for pool: Dictionary in _marsh.get("pools", []):
			pool_rects.append(pool["rect"] as Rect2)
	_water_life.setup(_region, _weather_kind in ["rain", "storm"], frozen, MotionFx.reduced(), _season, pool_rects)
	_refresh_puddles()
	if _critters == null:
		_critters = CritterLayer.new()
		_critters.name = "Critters"
		add_child(_critters)
	_critters.setup(_region, _season, GameClock.total_days, bool(Settings.get_value("ambient_effects")), MotionFx.reduced())


## GFX-184: puddles and wet ground for today's weather (and yesterday's rain).
func _refresh_puddles() -> void:
	if _rain_puddles == null:
		_rain_puddles = RainPuddles.new()
		_rain_puddles.name = "RainPuddles"
		add_child(_rain_puddles)
		move_child(_rain_puddles, 1)  # GFX-184: with the ground, under the figures
	var snowy := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	var yesterday := "clear" if _forced_weather != "" else Weather.of(GameState.data, GameState.current_region, GameClock.total_days - 1)
	_rain_puddles.setup(_region, map_size, GameClock.total_days, _weather_kind, yesterday, snowy, _yards, MotionFx.reduced())
	if _footprints == null:  # GFX-212
		_footprints = Footprints.new()
		_footprints.name = "Footprints"
		add_child(_footprints)
		move_child(_footprints, 2)
	var no_snow := bool(_region.get("map", {}).get("no_snow", false))
	_footprints.setup(_region, _yards, snowy and not no_snow, _weather_kind in ["rain", "storm"], _rain_puddles.puddles(), MotionFx.reduced())
	if _foliage == null:  # GFX-214
		_foliage = FoliageFx.new()
		_foliage.name = "FoliageFx"
		add_child(_foliage)
		move_child(_foliage, 3)
	_foliage.setup(_region, _yards, _decor, _season, snowy and not no_snow, bool(Settings.get_value("ambient_effects")), MotionFx.reduced())
	if _rain_eaves == null:
		_rain_eaves = RainEaves.new()
		_rain_eaves.name = "RainEaves"
		add_child(_rain_eaves)
	_rain_eaves.setup(_region, _weather_kind, snowy, MotionFx.reduced())
	queue_redraw()  # GFX-190: the puddle bodies live in the world's own draw


## GFX-033: a white flash every 6-14 s on storm days (none with reduce_motion).
func _start_lightning() -> void:
	if _lightning_timer != null:
		_lightning_timer.queue_free()
		_lightning_timer = null
	if _weather_kind != "storm" or not Ambient.lightning_enabled(Settings.get_value("reduce_motion")):
		return
	_lightning_timer = Timer.new()
	_lightning_timer.one_shot = true
	_lightning_timer.timeout.connect(_flash_lightning)
	add_child(_lightning_timer)
	_lightning_timer.start(Ambient.lightning_gap(GameClock.total_days, _strikes))


func _flash_lightning() -> void:
	_strikes += 1
	var layer := CanvasLayer.new()
	layer.layer = 40
	var rect := ColorRect.new()
	rect.color = Color(1, 1, 1, Ambient.FLASH_ALPHA)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)
	add_child(layer)
	Audio.play("lightning")
	get_tree().create_timer(Ambient.FLASH_SECONDS).timeout.connect(layer.queue_free)
	if _lightning_timer != null:
		_lightning_timer.start(Ambient.lightning_gap(GameClock.total_days, _strikes))


## Decoration only: a stall beside each merchant while a festival runs in this region.
func _refresh_stalls() -> void:
	for stall in _stalls:
		stall.queue_free()
	_stalls.clear()
	if _festival_decor != null:
		_festival_decor.queue_free()
		_festival_decor = null
	var festival := ""
	for instance: Dictionary in WorldEvents.active_in(GameState.world_events, GameState.current_region):
		if WorldEvents.is_festival(GameState.data, String(instance["id"])):
			festival = String(instance["id"])
			break
	if festival == "":
		return
	var caption := FestivalContest.crowd_caption(GameState.data, festival, _contest_open(festival))
	var spots: Array[Vector2] = []
	var decor_square: Variant = festival_square()
	if decor_square != null:
		_festival_decor = FestivalDecor.new()
		add_child(_festival_decor)
		move_child(_festival_decor, player.get_index())
		_festival_decor.setup(festival, decor_square as Vector2, Folk.festival_blockers(GameState.data, GameState.current_region), map_size)
	# GFX-085: a region with a festival_square holds its contest stall (and crowd) there.
	var square: Variant = festival_square()
	if square != null and GameState.data.world_events.get(festival, {}).has("contest"):
		spots.append(square as Vector2)
		for spot in _merchant_spots:
			spots.append(spot)
	else:
		spots.append_array(_merchant_spots)
	for i in spots.size():
		var stall := FestivalStall.new()
		stall.event_id = festival
		stall.position = spots[i]
		stall.caption = caption if i == 0 else ("" if square != null else caption)
		add_child(stall)
		move_child(stall, player.get_index())
		_stalls.append(stall)


## GFX-085: the region's festival_square in map px, or null.
func festival_square() -> Variant:
	if not _region.has("festival_square"):
		return null
	return _vec(_region["festival_square"])


## Whether `event_id` has a contest here the player has not entered this year (WU-457).
func _contest_open(event_id: String) -> bool:
	return GameState.data.world_events.get(event_id, {}).has("contest") and GameState.check_festival_contest(event_id) == ""


## The contest stall's crowd centre when a villager crowd should gather, else null (WU-457).
func _crowd_centre() -> Variant:
	var event_id := GameState.festival_contest_here()
	if event_id == "" or _stalls.is_empty() or not _contest_open(event_id):
		return null
	return _stalls[0].position + Vector2(0, 20)


## The contest was entered: the crowd goes home and the caption goes away.
func _on_contest_finished(_result: Dictionary) -> void:
	for node in get_children():
		if node is Interactable and node.get("npc_id") != null:
			remove_child(node)
			node.queue_free()
	_refresh_stalls()
	_build_npcs()


func _on_setting_changed(key: String, _value: Variant) -> void:
	if key == "ambient_effects":
		_refresh_ambient()
		for node in get_children():
			if node is QiSpringGlow:
				node.visible = bool(_value)
		if _foliage != null:
			_foliage.set_enabled(bool(Settings.get_value("ambient_effects")), _season, _region.get("map", {}))
	elif key == "guide_marker":
		for node in get_children():
			if node is Interactable:
				(node as Interactable)._redraw_label()
	elif key == "show_all_labels" and player != null:
		for node in get_children():
			if node is Interactable:
				(node as Interactable).refresh_label_alpha(player.position)


func _exit_tree() -> void:
	if _forced_weather != "":
		pinned_weather = ""
	if get_viewport() != null and get_viewport().size_changed.is_connected(_fit_pixel_zoom):
		get_viewport().size_changed.disconnect(_fit_pixel_zoom)
	if Settings.changed.is_connected(_on_setting_changed):
		Settings.changed.disconnect(_on_setting_changed)
	if GameClock.days_advanced.is_connected(_on_days_advanced):
		GameClock.days_advanced.disconnect(_on_days_advanced)
	if is_inside_tree():
		get_tree().auto_accept_quit = true


## Closing the window saves first (bypassing the once-a-day limit); suspending or
## losing focus saves too, rate-limited (Steam Deck sleeps rather than closes).
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		for p: Node in get_tree().get_nodes_in_group("place_sound") if is_inside_tree() else []:
			(p as AudioStreamPlayer2D).stream_paused = what == NOTIFICATION_APPLICATION_FOCUS_OUT
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		SaveManager.autosave(true)
		GroundCache.flush()
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		SaveManager.autosave_on_suspend()


## Travel or an artifact respawn moved the player: rebuild the world for the
## new region (only when this world is the running scene, not a preview or test).
func _on_modal_changed(is_open: bool) -> void:
	player.input_enabled = not is_open
	_greet_modal = is_open


## GFX-092: "+1 <item>" with its icon floats above the player.
func _on_pickup_noted(item_id: String, amount: int) -> void:
	if player != null:
		PickupFloat.spawn(self, GameState.data, item_id, amount, player.position)


## GFX-262: a friend's breakthrough plays over their figure when they stand in this region.
func _on_friend_rose(npc_id: String, _kind: String, realm: String) -> void:
	for node in get_children():
		if node is Interactable and node.get("npc_id") == npc_id:
			var who: CharacterData = GameState.npcs.get(npc_id)
			RiseColumn.spawn(self, node.position, who.name if who != null else npc_id, realm)
			return


func _on_region_changed(region_id: String) -> void:
	if get_tree().current_scene == self:
		if GameState.last_travel_from != "" and GameState.last_travel_from != region_id and GameState.player != null and GameState.player.alive:
			var data: GameData = GameState.data
			RoadCard.show_over(get_tree(), RoadCard.text_for(Exploration.region_name(data, GameState.last_travel_from), Exploration.region_name(data, region_id), GameState.last_travel_days, GameState.last_travel_snow), bool(Settings.get_value("reduce_motion")), RoadCard.detail_for(RoadCard.encounter_name(data, GameState.last_travel_road_encounter)))
			GameState.arrival_banner_pending = true  # the reloaded HUD shows the arrival once the card ends (WU-447)
		get_tree().reload_current_scene.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quick_save"):
		if SaveManager.save_game():
			EventBus.post("Game saved.")
	elif event.is_action_pressed("quick_load"):
		if SaveManager.load_game():
			get_tree().reload_current_scene()


func _build_bounds() -> void:
	var walls := StaticBody2D.new()
	add_child(walls)
	var t := 40.0
	for rect in [
		Rect2(-t, -t, map_size.x + 2 * t, t),
		Rect2(-t, map_size.y, map_size.x + 2 * t, t),
		Rect2(-t, 0, t, map_size.y),
		Rect2(map_size.x, 0, t, map_size.y),
	]:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.position + rect.size / 2.0
		walls.add_child(shape)


## House and well landmarks block the player (GFX-008).
func _build_landmark_bodies() -> void:
	var body := StaticBody2D.new()
	add_child(body)
	for rect in Scenery.landmark_rects(_region, true):
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.get_center()
		body.add_child(shape)


## Scenery is seeded from the region id, so a region always looks the same.
func _build_decor() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(GameState.current_region)
	_place_keepouts = Scenery.place_rects(_region)
	_decor = Scenery.place(_region, rng)
	_decor = SectCourt.filter_decor(_region, _decor)  # GFX-071/082: nothing grows on the gate or a travel place
	_decor = Scenery.filter_label_decor(_region, _decor)  # GFX-271: no tree on a place label
	_decor = _filter_pack_trees(_decor)  # GFX-322
	_relief = Scenery.relief_layout(_region)
	_marsh = {}
	_yards = Scenery.village_yards(_region, map_size)
	_clump_trees = Scenery.decor_clump_trees(_region, Scenery.folk_spots_of(_region, GameState.data))  # GFX-495
	_pens = Scenery.decor_pens(_region)
	_decor = _decor.filter(func(d: Dictionary) -> bool: return _clear_of_clumps(d["pos"]))
	_square = Scenery.village_square(_region)
	_market_dress = Scenery.market_props(_region, map_size) if _region.get("map", {}).has("market") else {}
	if str(_region.get("map", {}).get("ground_style", "")) == "bog":
		_marsh = Scenery.marsh_features(hash(GameState.current_region + "|marsh"), map_size, Scenery.marsh_keepouts(_region, _gate_keepouts()))
		var rim: Array[Dictionary] = []  # GFX-395: broken reed/mud rims on the pools
		for pool: Dictionary in _marsh.get("pools", []):
			rim.append_array(Scenery.pool_rim(pool["pts"], pool["center"], hash(str(pool["rect"]))))
		_marsh["rim"] = rim
	_edge = Scenery.edge_props(_region, map_size)
	_crags = Scenery.high_crags(_region)
	_peak = PeakDressing.layout(_region)
	if not _crags.is_empty():  # GFX-123: nothing grows on a crag
		_decor = _decor.filter(func(d: Dictionary) -> bool:
			for it: Dictionary in _crags:
				if (it["rect"] as Rect2).grow(10.0).has_point(d["pos"]):
					return false
			return true)
	if not _relief.is_empty():  # GFX-109: nothing grows on a rock ledge or boulder
		_decor = _decor.filter(func(d: Dictionary) -> bool:
			for it: Dictionary in _relief:
				if (it["rect"] as Rect2).grow(6.0).has_point(d["pos"]):
					return false
			return true)
	if GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter":  # GFX-354b: fewer, gathered winter tufts, off paths and doors
		_decor = Scenery.winter_gather(_region, _decor, map_size)
	_undergrowth = Scenery.undergrowth(_region, _decor)
	_undergrowth = Scenery.filter_label_decor(_region, _undergrowth)  # GFX-271
	_undergrowth.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["pos"].y < b["pos"].y)
	_decor.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["pos"].y < b["pos"].y)


## GFX-322: the largest pack sprite size a tree decor takes in any season (ZERO when it is a placeholder).
func _tree_sprite_size(d: Dictionary) -> Vector2:
	var best := Vector2.ZERO
	for season in ["Spring", "Summer", "Autumn", "Winter"]:
		var tex := Sprites.for_place("decor_tree_" + str(d.get("tree_kind", "round")), str(_region.get("id", "")), season)
		if tex != null:
			var sz := tex.get_size() * float(maxi(1, roundi(Sprites.scale() * float(d["scale"]))))
			best = Vector2(maxf(best.x, sz.x), maxf(best.y, sz.y))
	return best


## GFX-322: pack trees whose trunk or lower crown would cover a place, landmark, exit or path are dropped (once per build).
func _filter_pack_trees(decor: Array[Dictionary]) -> Array[Dictionary]:
	var blockers := Scenery.tree_blockers(_region)
	var npc_defs: Array = GameState.data.npcs.values() if GameState.has_session() else []
	var people := Scenery.crown_keepouts(_region, npc_defs)  # GFX-408: crowns stay off places, named people and their plates
	var out: Array[Dictionary] = []
	var pack_trees: Array[Dictionary] = []  # GFX-426: pack trees stacked on each other are thinned below
	for d in decor:
		if str(d["kind"]) == "tree":
			var sz := _tree_sprite_size(d)
			if sz != Vector2.ZERO and not Scenery.tree_clear(d["pos"], sz, blockers):
				continue
			if sz != Vector2.ZERO and not Scenery.crown_clear(d["pos"], sz, people):
				continue
			if sz != Vector2.ZERO:
				pack_trees.append(d)
		elif str(d["kind"]) == "rock":  # GFX-337: decor stones keep clear of stalls and place art like trees do
			var rtex := _decor_sprite(d)
			if rtex != null and not Scenery.tree_clear(d["pos"], rtex.get_size() * float(Sprites.scale()), blockers):
				continue
		out.append(d)
	var thinned := Scenery.thin_overlapping(pack_trees)
	var kept_pos: Dictionary = {}
	for t in thinned:
		kept_pos[t["pos"]] = true
	var result: Array[Dictionary] = []
	for d in out:
		if str(d["kind"]) == "tree" and _tree_sprite_size(d) != Vector2.ZERO and not kept_pos.has(d["pos"]):
			continue
		result.append(d)
	return result


## WU-423: one beast node per Wildlife roamer of today, at a seeded spot clear of places, paths and the arrival point.
func _build_roamers() -> void:
	for node in get_children():
		if node is Roamer:
			node.queue_free()
	var folk_points: Array[Vector2] = []  # GFX-446: a beast's plate never lands on a named person's post
	for nd: Dictionary in GameState.data.npcs.values():
		if String(nd.get("region", "")) != String(_region.get("id", "")):
			continue
		for key: String in ["pos"]:
			if nd.has(key):
				folk_points.append(_vec(nd[key]))
		var work: Array = nd.get("spots", {}).get("work", [])
		if work.size() == 2:
			folk_points.append(_vec(work))
	_clear_zones = Roamer.keep_clear_zones(_region, folk_points)
	var blocked: Array[Rect2] = Scenery.landmark_rects(_region, false, true)  # GFX-481: roamers may stand on terraces
	for place: Dictionary in _region.get("places", []):
		var sz := _vec(place.get("size", [64, 64]))
		blocked.append(Rect2(_vec(place.get("pos", [0, 0])) - sz / 2.0, sz))
	for p: Array in _region.get("map", {}).get("paths", []):
		blocked.append(Rect2(float(p[0]), float(p[1]), float(p[2]), float(p[3])))
	blocked.append_array(Scenery.label_bands(_region))  # GFX-538: a beast never stands (or wanders) under a place plate
	var avoid: Array[Vector2] = [_vec(_region.get("spawn", [map_size.x / 2.0, map_size.y / 2.0]))]
	var great_spot := Vector2(-1, -1)
	for r: Dictionary in GameState.roamers_here():
		_spawn_roamer(r, blocked, avoid)
		if bool(r.get("great", false)):
			great_spot = avoid[avoid.size() - 1]
	_build_tracks(blocked, great_spot)


var _beast_arrow: BeastArrow  ## WU-802: told where the on-screen name plates are, so its label slides off them


## GFX-075: an edge arrow on the HUD layer that points at an off-screen great beast.
func _build_beast_arrow() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	var arrow := BeastArrow.new()
	arrow.hud = get_node_or_null("HUD")
	_beast_arrow = arrow
	layer.add_child(arrow)
	add_child(layer)


## WU-450: the trail of prints: toward the beast's own spot on its day, toward its spawn area the day before.
func _build_tracks(blocked: Array[Rect2], great_spot: Vector2) -> void:
	_tracks = []
	var day := GameClock.total_days
	var enemy := BeastTracks.beast_for(GameState.data, GameState.player, GameState.current_region, day)
	if enemy != "":
		var spot := great_spot
		if spot.x < 0.0:
			if Wildlife.next_great_day(GameState.data, GameState.current_region, day, GameState.player.realm_index, GameState.player) == day:
				enemy = ""  # beast day, but it is down or gone: no prints
			else:
				var avoid: Array[Vector2] = [_vec(_region.get("spawn", [map_size.x / 2.0, map_size.y / 2.0]))]
				spot = Roamer.pick_spot(GameState.current_region, day + 1, Wildlife.GREAT_SLOT, map_size, blocked, avoid, _clear_zones["rects"], _clear_zones["points"], _clear_zones["arrival"])
		if enemy != "":
			_tracks_shape = BeastTracks.shape_for(enemy)
			_tracks = BeastTracks.trail(GameState.current_region, day, map_size, spot, blocked, _clear_zones["rects"])
	queue_redraw()


## WU-426: one beast node for roamer `r`; its spot joins `avoid` so the next beast keeps its distance.
func _spawn_roamer(r: Dictionary, blocked: Array[Rect2], avoid: Array[Vector2]) -> void:
	var day := GameClock.total_days
	var slot := int(r["slot"])
	var spot := Roamer.pick_spot(GameState.current_region, day, slot, map_size, blocked, avoid, _clear_zones["rects"], _clear_zones["points"], _clear_zones["arrival"])
	avoid.append(spot)
	var node: Roamer = ROAMER_SCRIPT.new()
	node.setup(slot, String(r["enemy"]), spot, hash("%s:%d:%d:w" % [GameState.current_region, day, slot]), bool(r.get("great", false)))
	node.player_ref = player
	node.map_bounds = map_size
	node.blocked_rects = blocked
	node.arrival_points = _clear_zones["arrival"]  # WU-515
	add_child(node)
	move_child(node, player.get_index())


## WU-427: one pickup node per FORAGE-001 node of today. Spots are seeded per region and day, so a rebuild keeps
## standing pickups where they were and only adds or drops the ones whose slot changed.
func _build_forage() -> void:
	if not GameState.has_session():
		return
	var nodes := GameState.forage_here()
	var wanted := {}
	for n: Dictionary in nodes:
		wanted[int(n["slot"])] = true
	var present := {}
	for node in get_children():
		if node is ForagePickup and not node.is_queued_for_deletion():
			if wanted.has(node.slot) and not node.taken:
				present[node.slot] = true
			elif not node.taken:
				node.queue_free()
	if present.size() == nodes.size():
		return
	var blocked: Array[Rect2] = Scenery.blocked_rects(_region)
	var paths: Array[Rect2] = []
	for p: Array in _region.get("map", {}).get("paths", []):
		paths.append(Rect2(float(p[0]), float(p[1]), float(p[2]), float(p[3])))
		blocked.erase(paths[-1])
	blocked.append_array(Scenery.label_bands(_region))  # GFX-271: no herb on a place label
	for gk: Rect2 in _gate_keepouts():  # WU-749: no herb on the gate's roof, posts or name board
		blocked.append(gk.grow(8.0))
		blocked.append(gk.grow_individual(48.0, 8.0, 8.0, 8.0))  # and the signpost beside the board
	var trees: Array[Vector2] = []
	for d in _decor:
		if d["kind"] == "tree":
			trees.append(d["pos"])
	if _festival_decor != null:  # GFX-097: no forage inside the festival ring on festival days
		blocked.append(Rect2(_festival_decor.position, Vector2.ZERO).grow(FestivalDecor.RADIUS + 20.0))
	var avoid: Array[Vector2] = [_vec(_region.get("spawn", [map_size.x / 2.0, map_size.y / 2.0]))]
	for node in get_children():
		if node is Roamer and not node.is_queued_for_deletion():
			avoid.append(node.home)
		elif node is Interactable and not node is ForagePickup and node.visible and not node.is_queued_for_deletion():
			blocked.append(node.label_rect().grow(8.0))  # GFX-533: no herb on a person's name plate
	var slot_count := 0
	for n: Dictionary in nodes:
		slot_count = maxi(slot_count, int(n["slot"]) + 1)
	var spots := ForagePickup.pick_spots(GameState.current_region, GameClock.total_days, slot_count,
			map_size, blocked, paths, trees, avoid)
	for n: Dictionary in nodes:
		var slot := int(n["slot"])
		if present.has(slot) or slot >= spots.size() or spots[slot].x < 0.0:
			continue
		var pickup := ForagePickup.new()
		pickup.setup(slot, String(n["item"]), int(n["amount"]), spots[slot])
		pickup._no_snow = bool((_region.get("map", {}) as Dictionary).get("no_snow", false))
		add_child(pickup)
		move_child(pickup, player.get_index())


## CRIT-001: one egg node per unpicked egg of today (the hens' spots are fixed, the eggs are seeded per day).
func _build_eggs() -> void:
	if not GameState.has_session():
		return
	var wanted := {}
	for e: Dictionary in GameState.eggs_here():
		wanted[int(e["index"])] = e
	for node in get_children():
		if node is EggPickup and not node.is_queued_for_deletion():
			if wanted.has(node.index):
				wanted.erase(node.index)
			else:
				node.queue_free()
	for index: int in wanted:
		var e: Dictionary = wanted[index]
		var item_name := String(GameState.data.items.get(String(e["item"]), {}).get("name", "Egg"))
		var egg := EggPickup.new()
		egg.setup(index, item_name, e["pos"])
		add_child(egg)
		move_child(egg, player.get_index())


## WU-522: the "· Realm" tags on far NPC labels compare against the player's realm, so refresh them after a breakthrough.
func _on_player_realm_changed(_success: bool = true, _realm_name: String = "") -> void:
	for node in get_children():
		if node is Interactable and node.has_method("refresh_short_name"):
			node.refresh_short_name()


## WU-526: refresh the far NPC realm tags whenever the player's realm or stage changed, for any reason.
var _tag_key := Vector2i(-1, -1)


func _on_player_changed_tags() -> void:
	if GameState.player == null:
		return
	_refresh_follower()
	var key := Vector2i(GameState.player.realm_index, GameState.player.stage)
	if key == _tag_key:
		return
	_tag_key = key
	_on_player_realm_changed()


## An engaged beast fades away; the rest stay.
func _on_roamers_changed() -> void:
	var alive := {}
	for r: Dictionary in GameState.roamers_here():
		alive[int(r["slot"])] = true
	if not alive.has(Wildlife.GREAT_SLOT) and not _tracks.is_empty() and Wildlife.next_great_day(GameState.data, GameState.current_region, GameClock.total_days, GameState.player.realm_index, GameState.player) == GameClock.total_days:
		_tracks = []  # WU-450: the beast was beaten today; its prints go with it
		queue_redraw()
	var present := {}
	var avoid: Array[Vector2] = [_vec(_region.get("spawn", [map_size.x / 2.0, map_size.y / 2.0]))]
	for node in get_children():
		if node is Roamer and not node.is_queued_for_deletion():
			if alive.has(node.slot):
				present[node.slot] = true
				avoid.append(node.position)
			else:
				node.fade_out()
	# WU-426: a beast that appears mid-day (the bounty quarry) gets a node at once.
	var blocked: Array[Rect2] = Scenery.landmark_rects(_region, false, true)  # GFX-481: roamers may stand on terraces
	for place: Dictionary in _region.get("places", []):
		var sz := _vec(place.get("size", [64, 64]))
		blocked.append(Rect2(_vec(place.get("pos", [0, 0])) - sz / 2.0, sz))
	for p: Array in _region.get("map", {}).get("paths", []):
		blocked.append(Rect2(float(p[0]), float(p[1]), float(p[2]), float(p[3])))
	blocked.append_array(Scenery.label_bands(_region))  # GFX-538
	for r: Dictionary in GameState.roamers_here():
		if not present.has(int(r["slot"])):
			_spawn_roamer(r, blocked, avoid)


## WU-577: one positional loop per place/landmark that names a `sound`, on the Ambience bus.
func _build_place_sounds() -> void:
	for entry: Dictionary in Soundscape.place_sounds(_region):
		var p := _new_place_sound(String(entry["sound"]))
		p.position = _vec(entry["pos"])
		add_child(p)
		p.play()


func _new_place_sound(sound: String) -> AudioStreamPlayer2D:
	var p := AudioStreamPlayer2D.new()
	p.bus = Audio.AMBIENCE_BUS if AudioServer.get_bus_index(Audio.AMBIENCE_BUS) != -1 else "Master"
	p.stream = Audio.ambience_stream(sound)
	p.max_distance = 320.0
	p.attenuation = 1.5
	p.add_to_group("place_sound")
	return p


func _build_places() -> void:
	_timed_places.clear()
	for place: Dictionary in _region.get("places", []):
		if place.has("open_days") or place.has("festival_only"):
			continue  # MARKET-002: _refresh_timed_places() adds it on its open days
		_make_place(place)
	_refresh_timed_places()
	_build_abodes()
	_build_family_home()


## MARKET-002: adds the places with `open_days` that are open today and removes the ones that closed.
func _refresh_timed_places() -> void:
	for place: Dictionary in _region.get("places", []):
		if not place.has("open_days") and not place.has("festival_only"):
			continue
		var place_name := String(place.get("display_name", ""))
		var existing: Node = _timed_places.get(place_name)
		var open := Places.is_open(place, GameClock.total_days) and Places.festival_open(place, GameState.world_events, GameState.current_region, GameClock.total_days)
		if open and existing == null:
			_timed_places[place_name] = _make_place(place)
		elif not open and existing != null:
			existing.queue_free()
			_timed_places.erase(place_name)


func _make_place(place: Dictionary) -> Interactable:
	var node: Interactable = PLACE_SCRIPTS[place["type"]].new()
	node.position = _vec(place.get("pos", [0, 0]))
	node.art_kind = place["type"]
	node.building_style = String(_region.get("map", {}).get("building_style", "thatch"))
	node.region_id = String(_region.get("id", ""))  # GFX-333
	node.season = _season
	node.winter = GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"  # GFX-114
	for key in place:
		if LAYOUT_KEYS.has(key):
			continue
		node.set(key, _convert(place[key], node.get(key)))
	if place["type"] == "explore":
		node.art_kind = PixelPlace.explore_kind(String(place.get("look", "cave")), place.get("explore_tags", []))
		if place.get("look", "") == "woods":
			node.color = PixelPlace.woods_color(_region.get("map", {}), node.color)  # GFX-104
			if node.winter:
				node.color = PixelPlace.winter_crown(node.color)  # GFX-114
	if ["merchant", "workshop"].has(place["type"]) and place.get("look", "") == "forge":
		node.art_kind = "forge"  # GFX-490: an open-fronted forge instead of a stall
	if place["type"] == "gather":
		node.art_kind = PixelPlace.gather_kind(String(place.get("look", "patch")))
	if place["type"] == "inheritance" or place["type"] == "meditation":
		node.art_look = String(place.get("look", ""))  # GFX-344: sprite `place_<type>_<look>` first
	if place["type"] == "secret_realm":
		node.art_kind = PixelPlace.realm_kind(String(place.get("look", "rift")))
	# Add before the player so the player draws on top.
	add_child(node)
	move_child(node, player.get_index())
	if place["type"] == "merchant" and not place.has("open_days") and not place.has("festival_only"):
		_merchant_spots.append(node.position + Vector2(node.size.x / 2.0 + 34.0, 12.0))
	if place["type"] == "meditation":
		_add_qi_glow(node, float(place.get("qi_density", 1.0)))
	if (place.has("open_days") or place.has("festival_only")) and Soundscape.PLACE_SOUNDS.has(String(place.get("sound", ""))):
		var snd := _new_place_sound(String(place["sound"]))  # REVIEW: a timed place is heard only while it stands
		node.add_child(snd)
		snd.play()
	return node


## GFX-215: a quiet shimmer where qi pools (qi_density > 1); none without Ambient effects.
func _add_qi_glow(place_node: Node2D, qi_density: float) -> void:
	if QiSpringGlow.mote_count(qi_density) == 0:
		return
	var glow := QiSpringGlow.new()
	glow.name = "QiGlow"
	glow.position = place_node.position
	glow.visible = bool(Settings.get_value("ambient_effects"))
	glow.setup((place_node as Interactable).size, qi_density, MotionFx.reduced())
	add_child(glow)
	move_child(glow, player.get_index())
	place_node.tree_exited.connect(glow.queue_free)


## The Family Home (FAM-011) while the player's spouses or children live here.
func _build_family_home() -> void:
	if not FamilyHome.has_home(GameState.player, GameState.npcs, GameState.data, GameState.current_region):
		return
	var home: Dictionary = _region["family_home"]
	var node: Interactable = FAMILY_HOME_SCRIPT.new()
	node.display_name = "Family Home"
	node.position = _vec(home.get("pos", [0, 0]))
	node.size = _vec(home.get("size", [90, 64]))
	node.color = Color(String(home.get("color", "c9a77a")))
	node.art_kind = "family_home"
	node.winter = GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"  # GFX-508: a snow cap on the roof from the first frame
	add_child(node)
	move_child(node, player.get_index())


## Claimable cave abodes (region "abodes", G-010b).
func _build_abodes() -> void:
	for abode: Dictionary in _region.get("abodes", []):
		var node: Interactable = ABODE_SCRIPT.new()
		node.abode_id = String(abode.get("id", ""))
		node.display_name = String(abode.get("display_name", node.abode_id))
		node.anchor_id = String(abode.get("anchor_id", ""))
		node.position = _vec(abode.get("pos", [0, 0]))
		node.size = _vec(abode.get("size", [80, 60]))
		node.color = Color(String(abode.get("color", "6f6a5a")))
		node.art_kind = "abode"
		node.art_look = String(abode.get("look", ""))  # GFX-502: "cave" draws a cave mouth in rock
		node.region_id = String(_region.get("id", ""))  # GFX-497: region sprite variants (place_abode_<region>)
		node.winter = GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"  # GFX-508: cave snow caps from the first frame
		add_child(node)
		move_child(node, player.get_index())
		_add_qi_glow(node, float(Abodes.get_def(GameState.data, node.abode_id).get("qi_density", 1.0)))


## After an artifact respawn the player awakens beside their anchor place.
func _place_at_spawn_anchor() -> void:
	var anchor_id := GameState.spawn_anchor
	GameState.spawn_anchor = ""
	if anchor_id == "":
		return
	for node in get_children():
		if node is Interactable and node.anchor_id == anchor_id:
			player.position = node.position + Vector2(0, node.size.y / 2.0 + 48.0)
			return


## SPOT-002: today's settled stands of the hand-placed named people here (id -> position).
func _named_stands() -> Dictionary:
	var stands := {}
	for c in Npcs.in_region(GameState.npcs, GameState.data, GameState.current_region):
		if GameState.data.npcs.has(c.id):
			stands[c.id] = SectCourt.settle_stand(GameState.npc_spot(c.id)["pos"], _region, true)
	return Npcs.settle_named(stands, _region)


## The settled stand of named person `npc_id` today (NPC nodes walk there when the day turns).
func named_stand(npc_id: String) -> Vector2:
	return _named_stands().get(npc_id, GameState.npc_spot(npc_id)["pos"])


func _build_npcs() -> void:
	var named_stands := _named_stands()  # SPOT-002
	for c in Npcs.in_region(GameState.npcs, GameState.data, GameState.current_region):
		if not GameState.data.npcs.has(c.id):
			continue  # Generated NPCs are placed by _build_generated_npcs().
		var def: Dictionary = GameState.data.npcs[c.id]
		var node: Interactable = NPC_SCRIPT.new()
		node.art_kind = "npc"
		node.npc_id = c.id
		node.display_name = "%s (%s)" % [c.name, def["title"]] if def.has("title") else c.name
		node.position = named_stands[c.id]  # FOLK-017, WU-484, SPOT-002
		node.stand_for = named_stand  # [REVIEW] the next day's spot is settled the same way
		node.size = _vec(def.get("size", [30, 30]))
		node.color = Color(def.get("color", "e6bf99"))
		add_child(node)
		move_child(node, player.get_index())
	_build_generated_npcs()
	_sync_lecture_mate_node()
	var all: Array = get_children().filter(func(n: Node) -> bool: return n is Interactable)
	Interactable.home_plates_under_sprites(all)  # GFX-568
	for hn: Interactable in all:
		hn.home_label_offset = hn.label_offset  # GFX-565: a place plate never strays far from this
	Interactable.clear_person_labels(all, Scenery.landmark_rects(_region))  # WU-511, GFX-303
	Interactable.clear_place_labels_from_figures(all)  # WU-686
	Interactable.spread_labels(all)
	Interactable.clamp_labels(all, Rect2(Vector2.ZERO, map_size))
	Interactable.clear_player_labels(all, Rect2(player.position - Vector2(16, 34), Vector2(32, 50)), Rect2(Vector2.ZERO, map_size))  # GFX-201
	Interactable.keep_place_plates_home(all)  # GFX-565
	Interactable.lift_plates_inside_sprites(all)  # GFX-568
	Interactable.sync_person_labels(all)  # WU-555


## Puts the gold marker on the places the HUD's first hint names (WU-280).
func _mark_hinted(hud: Node) -> void:
	var nodes: Array = get_children().filter(func(n: Node) -> bool: return n is Interactable)
	var hint: String = hud.first_hint()
	var hit := Interactable.hinted_targets(hint, nodes, GameState.data, GameState.current_region, GameState.player)
	var region := Guidance.hinted_region(GameState.data, hint, GameState.current_region)
	for node: Interactable in nodes:
		if "hint_region" in node:
			node.hint_region = region
		node.set_hinted(hit.has(node) or _tip_target(node))
		if player != null:
			node.refresh_label_alpha(player.position)  # GFX-274: hides the marker when the player is already there


## Whether `node` is a gather site the friend's active tip points at (WU-407).
func _tip_target(node: Interactable) -> bool:
	var tip := Folk.active_tip(GameState.world_flags, GameClock.total_days)
	if tip.is_empty() or String(tip["region"]) != GameState.current_region or not "gather_table" in node:
		return false
	for entry: Dictionary in node.gather_table:
		if String(entry.get("item", "")) == String(tip["item"]):
			return true
	return false


## Generated NPCs (Npcs.spawn, no def) stand at the region's npc_spots (the
## player's family at those nearest the Family Home), colored by gender; children are
## drawn smaller.
func _build_generated_npcs() -> void:
	var data := GameState.data
	var people := Npcs.generated_in_region(GameState.npcs, data, GameState.current_region)
	# The player's family takes the spots nearest the Family Home (FAM-011).
	var family: Array[CharacterData] = []
	if FamilyHome.has_home(GameState.player, GameState.npcs, data, GameState.current_region):
		family.assign(people.filter(func(c: CharacterData) -> bool: return GameState.player.spouses.has(c.id) or GameState.player.children.has(c.id)))
		var others: Array[CharacterData] = []
		others.assign(people.filter(func(c: CharacterData) -> bool: return not family.has(c)))
		people = others
	var avoid: Array[Vector2] = []
	for place: Dictionary in _region.get("places", []):
		avoid.append(_vec(place.get("pos", [0, 0])))
	for abode: Dictionary in _region.get("abodes", []):
		avoid.append(_vec(abode.get("pos", [0, 0])))
	if _region.has("family_home"):
		avoid.append(_vec(_region["family_home"].get("pos", [0, 0])))
	var spots := Npcs.spot_positions(people.size() + family.size(), _region.get("npc_spots", []), player.position, avoid)
	for i in spots.size():  # GFX-076, WU-484: nobody stands in the gate
		spots[i] = SectCourt.settle_stand(spots[i], _region, false)
	spots = Npcs.spread_stands(spots, _region)  # FOLK-032
	spots = Npcs.off_water(spots, water_rects())  # GFX-530: nobody stands on a pond
	if not family.is_empty():
		var split := FamilyHome.split_spots(spots, family.size(), _vec(_region["family_home"].get("pos", [0, 0])))
		spots = split[1]
		spots.append_array(split[0])
		# WU-829: the family's plates need a plate's reach (PLATE_POND_NEAR) of dry ground around a pond
		var dry := Npcs.off_water(spots.slice(spots.size() - family.size()), water_rects(), PLATE_POND_NEAR)
		for fi in family.size():
			spots[spots.size() - family.size() + fi] = dry[fi]
		people.append_array(family)
	var neighbours: Array[CharacterData] = []
	for c in people:
		if not family.has(c):
			neighbours.append(c)
	var visitor := GameState.visitor_today()
	var weather_today := Weather.of(data, GameState.current_region, GameClock.total_days)
	var stands := Npcs.haunt_positions(neighbours, _region, GameClock.total_days, int(data.family.get("adult_age", 16)), weather_today, visitor, GameState.visit_place_for(visitor), GameState.together_places())
	# SPOT-001: the capped place each neighbour really stands at, so their "browsing the stalls at X" line matches.
	var round_places := Npcs.haunt_places(neighbours, _region, GameClock.total_days, int(data.family.get("adult_age", 16)), weather_today, visitor, GameState.visit_place_for(visitor), GameState.together_places())
	for id: String in stands:  # WU-484: nobody on a roof or in the gate
		stands[id] = SectCourt.settle_stand(stands[id], _region, false)
	var stand_ids: Array = stands.keys()
	stand_ids.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)
	var stand_list: Array[Vector2] = []
	for id: String in stand_ids:
		stand_list.append(stands[id])
	stand_list = Npcs.spread_stands(stand_list, _region)  # FOLK-032
	for i in stand_ids.size():
		stands[stand_ids[i]] = stand_list[i]
	var centre: Variant = _crowd_centre()
	if centre != null:
		var crowd_avoid: Array[Vector2] = avoid.duplicate()
		for stall in _stalls:  # no villager stands on a stall or under its caption
			crowd_avoid.append(stall.position)
			if stall.caption != "":
				crowd_avoid.append(stall.position + Vector2(0, -40))
		var crowd := FestivalContest.crowd_positions(centre as Vector2, neighbours.size(), crowd_avoid)
		if festival_square() != null:  # GFX-090: the square's crowd stands on the ring, off stalls and solid landmarks
			var blockers := Folk.festival_blockers(GameState.data, GameState.current_region)
			for stall in _stalls:
				blockers.append(Rect2(stall.position - Vector2(35, 30), Vector2(70, 60)))
			crowd = Folk.festival_ring(centre as Vector2 - Vector2(0, 20), mini(neighbours.size(), FestivalContest.CROWD_MAX), blockers, [player.position] as Array[Vector2])
		for k in crowd.size():
			stands[neighbours[k].id] = crowd[k]
	_clear_generated_labels(neighbours, stands)  # WU-625
	for i in people.size():
		var c := people[i]
		var node: Interactable = NPC_SCRIPT.new()
		node.art_kind = "npc"
		node.npc_id = c.id
		if round_places.has(c.id):
			node.set("round_place", round_places[c.id])
		node.display_name = "%s (%s)" % [c.name, Npcs.world_title(c, GameState.player, data)]
		node.short_name = Npcs.world_title_short(c, GameState.player, data)
		var adult := c.age_years() >= int(data.family.get("adult_age", 16))
		# Neighbours keep a daily round (WORLD-001); the player's family keeps its spots.
		node.position = spots[i] if family.has(c) else stands[c.id]
		node.size = Vector2(28, 28) if adult else Vector2(20, 20)
		node.color = GENDER_COLORS.get(c.gender, Color("e6bf99"))
		add_child(node)
		move_child(node, player.get_index())
	_build_celebration_lanterns(people, stands)


## WU-625: a neighbour whose name label would cover another figure's head or the player moves to the nearest free,
## walkable spot (Npcs.clear_label_overlaps). Only the daily-round stands move; ids and saves are untouched.
func _clear_generated_labels(neighbours: Array[CharacterData], stands: Dictionary) -> void:
	var ids: Array[String] = []
	var list: Array[Vector2] = []
	var sizes: Array[Vector2] = []
	for c in neighbours:
		if stands.has(c.id):
			ids.append(c.id)
			list.append(stands[c.id])
			var title := "%s (%s)" % [c.name, Npcs.world_title(c, GameState.player, GameState.data)]
			sizes.append(Interactable.label_text_size(title))
	var figures: Array[Vector2] = []
	var blockers: Array[Rect2] = []
	var plates: Array[Rect2] = []  # QA-279: named folk's plates; no generated body stands under one
	for n in get_children():
		if n is Interactable:
			if n.is_person():
				figures.append(n.position)
				plates.append(n.label_rect(n.label_text()))
			elif n.label_text() != "":
				blockers.append(n.label_rect(n.label_text()))
	var region := _region
	# PERF-033: settle_stand(p) == p, with the gate keep-out and arrival points worked out once instead of per candidate.
	var gate_keep := SectCourt.gate_keep(SectCourt.gate(region))
	var arrivals := Npcs.arrival_points(region)
	var inner := Rect2(Vector2(16, 16), map_size - Vector2(32, 32))
	var ok := func(p: Vector2) -> bool:
		if not inner.has_point(p) or gate_keep.has_point(p) or not Npcs.stop_is_clear(p, region):
			return false
		for a in arrivals:
			if p.distance_to(a) < Npcs.ARRIVAL_CLEAR:
				return false
		return true
	var moved := Npcs.clear_label_overlaps(list, figures, sizes, player.position, ok, blockers, plates)
	for i in ids.size():
		stands[ids[i]] = moved[i]


## GFX-023: strings of lanterns near the haunt of the first villager whose celebration is open here.
## GFX-027: plus a bow on the nearest stall or house; family members celebrate at the Family Home.
func _build_celebration_lanterns(people: Array[CharacterData], stands: Dictionary) -> void:
	var ids: Array = people.map(func(c: CharacterData) -> String: return c.id)
	var party := Folk.celebrants(GameState.world_flags, ids, GameClock.total_days)
	for id: String in ids:
		if not party.has(id):
			continue
		var at := Vector2.ZERO
		if stands.has(id):
			at = (stands[id] as Vector2) + Vector2(0, 30)
		elif _region.has("family_home") and FamilyHome.has_home(GameState.player, GameState.npcs, GameState.data, GameState.current_region):
			var home: Dictionary = _region["family_home"]
			at = _vec(home.get("pos", [0, 0])) + Vector2(0, _vec(home.get("size", [90, 64])).y / 2.0 + 30.0)
		else:
			continue
		var lanterns := CelebrationLanterns.new()
		lanterns.lantern_color = Folk.celebration_lantern(party[id])
		lanterns.position = at
		add_child(lanterns)
		move_child(lanterns, 0)
		var lm := CelebrationBow.nearest_landmark(_region.get("map", {}).get("landmarks", []), at)
		if not lm.is_empty():
			var bow := CelebrationBow.new()
			bow.ribbon_color = lanterns.lantern_color
			var size := _vec(lm["size"])
			bow.span = size.x * 0.7
			bow.position = _vec(lm["pos"]) + Vector2(0, -size.y * 0.2)
			add_child(bow)
		return


## Labels stay on screen as the camera moves (WU-269).
func _process(_delta: float) -> void:
	var origin := get_canvas_transform().origin
	if _critters != null and player != null:
		_critters.player_pos = player.position  # GFX-088
	var moved := player != null and _last_label_pos.distance_to(player.position) > 8.0
	if _footprints != null and player != null:
		_footprints.track(player.position)  # GFX-212
	if _foliage != null and player != null:
		_foliage.set_view(get_canvas_transform().affine_inverse() * get_viewport_rect())
		_foliage.track(player.position)  # GFX-214
	if moved:
		_last_label_pos = player.position
		_check_greetings()
		for node in get_children():
			if node is Interactable:
				(node as Interactable).refresh_label_alpha(player.position)
	_spread_clock += _delta
	_walk_clear_clock += _delta
	if player != null and _walk_clear_clock >= 0.25 and _walk_clear_pos.distance_to(player.position) >= 8.0:  # WU-569
		_walk_clear_clock = 0.0
		_walk_clear_pos = player.position
		Interactable.aim_walk_lift(get_children().filter(func(n: Node) -> bool: return n is Interactable), Rect2(player.position - Vector2(16, 34), Vector2(32, 50)), Rect2(Vector2.ZERO, map_size))
	for node in get_children():
		if node is Interactable:
			(node as Interactable).tick_walk_lift(_delta)
	var banner_now := false
	var hud_node := get_node_or_null("HUD")
	if hud_node != null and hud_node.has_method("occupied_rects") and hud_node.occupied_rects() != _hud_sig:
		_spread_clock = 0.0  # WU-755: a HUD panel grew or shrank (a new Next-steps line): spread again once
		_spread_on_screen()
	if hud_node != null and hud_node.has_method("banner_showing"):
		banner_now = hud_node.banner_showing()
	if banner_now != _banner_was_showing:  # GFX-206: labels step off the banner, and back when it hides
		_banner_was_showing = banner_now
		_spread_clock = 0.0
		_spread_on_screen()
		return
	if origin == _last_canvas_origin and not moved:
		if Interactable.respread_due(_spread_clock, _movers_moved()):
			_spread_clock = 0.0
			_spread_on_screen()
		return
	if _spread_clock < WALK_RESPREAD_INTERVAL:  # PERF-019: while the camera walks, re-spread 5 times a second, not every frame
		return
	_spread_clock = 0.0
	_last_canvas_origin = origin
	for node in get_children():
		if node is Interactable:
			(node as Interactable).camera_moved()
	_spread_on_screen()


## GFX-069: the farthest any beast or villager moved since the last label spread (records the new spots when
## it is past the threshold, so an idle scene costs one distance check per mover).
func _movers_moved() -> float:
	var far := 0.0
	var movers: Array[Node] = []
	for node in get_children():
		if node is Roamer or (node is Interactable and node.get("npc_id") != null):
			movers.append(node)
			var last: Vector2 = _roamer_spread_pos.get(node.get_instance_id(), Vector2(-1e6, -1e6))
			far = maxf(far, last.distance_to((node as Node2D).position))
	if far > Interactable.RESPREAD_MOVE:
		for node in movers:
			_roamer_spread_pos[node.get_instance_id()] = (node as Node2D).position
	return far


## WU-401: a nearby generated villager who has not greeted today says their line in a bubble.
func _check_greetings() -> void:
	var candidates: Array = []
	for node in get_children():
		if node is Interactable and node.get("npc_id") != null and not GameState.data.npcs.has(node.npc_id):
			candidates.append({"id": node.npc_id, "pos": node.position})
	if _greet_bubble != null and not is_instance_valid(_greet_bubble):
		_greet_bubble = null
	var day := GameClock.total_days
	var id := VillagerGreeting.pick(candidates, player.position, _greeted, day, _greet_modal, is_instance_valid(_greet_bubble))
	if id == "":
		return
	_greeted[id] = day
	GameState.receive_greeting_gift(id)
	var text := GameState.greeting_for(id)
	var req := GameState.letter_request(id)
	if not req.is_empty():
		var item_id := String(req["item"])
		text = VillagerGreeting.with_request(text, req, GameState.player.item_count(item_id), String(GameState.data.items.get(item_id, {}).get("name", item_id)))
	if text == "":
		return
	for node in get_children():
		if node is Interactable and node.get("npc_id") == id:
			_greet_bubble = VillagerGreeting.show_bubble(node, node.size.y, text, Settings.get_value("reduce_motion"))
			return


var _banner_was_showing := false
var _walk_clear_clock := 0.0  ## WU-569
var _walk_clear_pos := Vector2.INF


## WU-699: where the place labels sit now (world coordinates); the seated mate's plate keeps off them.
func _place_label_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	for n in get_children():
		if n is Interactable and not n.is_person() and n.label_drawn():
			out.append(n.drawn_label_rect(view).grow(2.0))
	return out


## GFX-278: every drawn (non-Interactable) figure group's bodies: lecture rows, outing party, contest stage, court drill.
func _decor_figure_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if _lecture_scene != null:
		out.append_array(_lecture_scene.seat_rects())  # GFX-275
	if _outing_gathering != null:
		out.append_array(_outing_gathering.blocker_rects())  # GFX-277
	if _year_end_courtyard != null:
		out.append_array(_year_end_courtyard.figure_rects())  # GFX-285
	if _contest_stage != null:
		out.append_array(_contest_stage.figure_rects())
	if _court_drill != null:
		out.append_array(_court_drill.figure_rects())
	return out


## WU-755: the HUD panel rects (world space) of the last spread, and the screen rects they came from.
var _hud_world_rects: Array[Rect2] = []
var _hud_sig: Array[Rect2] = []

## GFX-283: world px between a HUD panel's edge and the nearest world label.
const HUD_LABEL_GAP := 4.0


## Lifts labels that the screen-edge clamp pushed together (WU-281).
func _spread_on_screen() -> void:
	if not is_inside_tree():
		return
	var nodes: Array = get_children().filter(func(n: Node) -> bool: return n is Interactable)
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var goal := GoalMarker.current_target()  # WU-715: the person the goal card names always keeps a plate
	for node: Interactable in nodes:
		node.goal_target = goal.has("npc") and node.get("npc_id") == String(goal["npc"])
	_pick_full_title(nodes)
	var occupied: Array[Rect2] = []
	_hud_world_rects.clear()
	var chip_world := Rect2()
	var hud := get_node_or_null("HUD")
	if hud != null and hud.has_method("arrival_plate_text"):  # WU-828: the arrival banner names the region once
		var hide_text: String = hud.arrival_plate_text()
		if hide_text != Interactable.hidden_place_text:
			Interactable.hidden_place_text = hide_text
			for node: Interactable in nodes:
				node._redraw_label()
	if hud != null and hud.has_method("occupied_rects"):
		var to_world := get_canvas_transform().affine_inverse()
		for r: Rect2 in hud.occupied_rects():
			occupied.append((to_world * r).grow(HUD_LABEL_GAP))  # GFX-283: a label keeps a gap off every HUD panel edge
			_hud_world_rects.append(to_world * r)
		_hud_sig = hud.occupied_rects()
		if hud.has_method("current_prompt_rect"):  # GFX-069: the [E] chip covers no label
			var chip: Rect2 = hud.current_prompt_rect()
			if chip.size != Vector2.ZERO:
				occupied.append(to_world * chip)
				chip_world = to_world * chip
	var gate := SectCourt.gate(_region)
	if not gate.is_empty():  # GFX-074: the gate's name board is a blocker, so the exit label moves off it
		occupied.append((SectCourt.gate_parts(gate)["stele"] as Rect2).grow(4.0))
	for node: Interactable in nodes:  # GFX-069: the target's highlight box is a blocker for the other labels
		if node.highlighted and node.visible:
			var box := Rect2(node.position - node.size / 2.0, node.size).grow(8.0)
			if not box.intersects(node.drawn_label_rect(view)):
				occupied.append(box)
	var seats := _decor_figure_rects()
	if follower_id() != "":
		seats.append(Rect2(_follower.position + Vector2(-60, -20), Vector2(120, 56)))  # GFX-280
	for cr: Rect2 in tree_crown_rects():  # GFX-518: place plates (the Family Home's) keep off tree crowns too
		seats.append(cr)
	Interactable.spread_on_screen(nodes, view, occupied, player.position if player != null else Vector2.ZERO, seats)
	_declutter_npc_plates(nodes, view)
	_separate_shown_plates(nodes, view)
	_fade_labels(nodes, view, chip_world)


## WU-804: the drawn art of every decor house landmark (`house` in map.landmarks), world coordinates.
func house_art_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for lm: Variant in (_region.get("map", {}).get("landmarks", []) as Array):
		if lm is Dictionary and str(lm.get("kind", "")) == "house":
			out.append(LabelFade.building_rect(_vec(lm["pos"]), _vec(lm["size"])))
	return out


## GFX-514: the upper crown of every pack-sprite decor tree (the drawn canopy above the trunk), world coordinates:
## a name plate keeps off it so labels do not sit on leaves.
func tree_crown_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for d: Dictionary in _decor:
		if str(d.get("kind", "")) != "tree":
			continue
		var tex := _decor_sprite(d)
		if tex == null:
			continue
		var sz := tex.get_size() * float(maxi(1, roundi(Sprites.scale() * float(d["scale"]))))
		var pos: Vector2 = d["pos"]
		out.append(Rect2(pos.x - sz.x * 0.4, pos.y - sz.y, sz.x * 0.8, sz.y * 0.6))
	return out


## WU-799: a name plate over a place plate or a building's door is nudged up (then down) by up to 2 plate heights.
func _declutter_npc_plates(nodes: Array, view: Rect2) -> void:
	var blockers: Array[Rect2] = []
	var folk: Array = []
	var ponds_early := water_rects()
	_keep_place_plates_whole(nodes, view)  # WU-823: before the loop, so people dodge the shifted place plates
	for n: Interactable in nodes:
		if n.visible and n.is_stall() and not n.is_person() and not n.label_drawn():
			blockers.append(LabelFade.stall_rect(n.position, n.size))  # WU-803: a stall's art blocks even when its own plate is hidden
		# GFX-559: a place whose plate is hidden only by distance still takes its spot, so people and the plates
		# around it lay out the same as with the plate showing.
		var far_hidden := n.visible and not n.is_person() and n.label_fade <= 0.0 and n.label_text() != "" and n.label_offscreen == false
		if not n.visible or not (n.label_drawn() or far_hidden):
			continue
		if n.is_person():  # WU-803: deed givers (Copyist Ye) are people too
			if view.intersects(n.drawn_label_rect(view)):
				folk.append(n)
		else:
			blockers.append(n.drawn_label_rect(view))
			n.on_water = LabelFade.covered_share(n.drawn_label_rect(view), ponds_early) >= WATER_PLATE_SHARE  # WU-821
			if n.size.y >= 48.0 and not n.is_stall():
				blockers.append(LabelFade.door_rect(n.position, n.size))
				blockers.append(LabelFade.building_rect(n.position, n.size))  # WU-804: roof and walls too
			if n.is_stall():  # GFX-499: a stall's awning and counter art is a blocker too, not only its plate
				blockers.append(LabelFade.stall_rect(n.position, n.size))
	blockers.append_array(house_art_rects())
	blockers.append_array(prop_rects())  # GFX-517
	blockers.append_array(tree_crown_rects())  # GFX-514: people and beasts keep their plates off tree crowns
	var ponds := water_rects()  # GFX-518: and off ponds (unless the person stands at that pond, fishers and the like)
	if _market_life != null:  # WU-803: the market's decorative stalls are blockers too
		blockers.append_array(_market_life.stall_art_rects())
	if not folk.is_empty():
		for n: Interactable in folk:
			var mine: Array[Rect2] = blockers.duplicate()
			for hr: Rect2 in _hud_world_rects:  # WU-819: people's plates keep off the HUD panels too
				mine.append(hr.grow(HUD_LABEL_GAP))
			for pr: Rect2 in ponds:
				if not pr.grow(PLATE_POND_NEAR).has_point(n.position):
					mine.append(pr)
			var dy := LabelFade.nudge_clear(n.drawn_label_rect(view), mine, 40.0)
			if dy != 0.0:
				n.screen_lift += dy
			else:  # WU-803: no lift clears a wide stall: slide the plate sideways instead
				var dx := LabelFade.nudge_clear_x(n.drawn_label_rect(view), mine)
				if dx != 0.0:
					n.screen_shift_x += dx
			var panels: Array[Rect2] = []
			for hr: Rect2 in _hud_world_rects:
				panels.append(hr.grow(HUD_LABEL_GAP))
			var px := LabelFade.shift_clear_x(n.drawn_label_rect(view), panels)  # WU-821: boxed in by art: still never half under a card
			if px != 0.0:
				n.screen_shift_x += px
			var sx := LabelFade.shift_inside(n.drawn_label_rect(view), view)  # WU-819: never cut by the screen edge
			if sx != 0.0:
				n.screen_shift_x += sx
	if _beast_arrow != null:  # WU-802: every plate that shows, in screen space
		var to_screen := get_canvas_transform()
		var plates: Array[Rect2] = []
		for n: Interactable in nodes:
			if n.visible and n.label_drawn():
				plates.append(to_screen * n.drawn_label_rect(view))
		_beast_arrow.plate_rects = plates

## GFX-562: last pass: no two shown plates overlap (the later moves up, else the lower-priority one hides).
func _separate_shown_plates(nodes: Array, view: Rect2) -> void:
	var shown: Array[Interactable] = []
	var rects: Array[Rect2] = []
	var prio: Array[int] = []
	var pinned: Array[bool] = []
	var nearest: Interactable = null
	var best := INF
	for n: Interactable in nodes:
		if not n.visible or not n.label_drawn():
			continue
		if player != null:
			var d := n.position.distance_squared_to(player.position)
			if d < best:
				best = d
				nearest = n
		shown.append(n)
	# Places first, then people (draw order), exits and the goal person always stay.
	shown.sort_custom(func(a: Interactable, b: Interactable) -> bool: return int(a.is_person()) < int(b.is_person()))
	for n: Interactable in shown:
		rects.append(n.drawn_label_rect(view))
		prio.append(1 if n.is_person() else 0)
		pinned.append(n == nearest or n is TravelPoint or n.goal_target)  # GFX-570: people outrank places but two people's plates never overlap either (the later lifts, else hides)
	var res := LabelFade.separate_plates(rects, prio, pinned)
	var dys: Array = res["dy"]
	var hid: Array = res["hidden"]
	for i in shown.size():
		if bool(hid[i]):
			shown[i].crowd_hidden = true
		elif float(dys[i]) != 0.0:
			var lifted := Rect2(rects[i].position + Vector2(0.0, float(dys[i])), rects[i].size)
			var on_body := false
			for p: Interactable in nodes:  # a lift must never put a place plate over a person's body
				if p != shown[i] and p.visible and p.is_person() and lifted.intersects(Interactable.person_figure_rect(p)):
					on_body = true
					break
			if on_body:
				shown[i].crowd_hidden = true  # it cannot stay where it overlaps a plate, nor lift onto a body
			else:
				shown[i].screen_lift += float(dys[i])


## WU-823: place plates follow people's rule: slide clear of an opaque HUD card, then stay inside the screen.
func _keep_place_plates_whole(nodes: Array, view: Rect2) -> void:
	var panels: Array[Rect2] = []
	for hr: Rect2 in _hud_world_rects:
		panels.append(hr.grow(HUD_LABEL_GAP))
	for n: Interactable in nodes:
		if not n.visible or not n.label_drawn() or n.is_person():
			continue
		var px := LabelFade.shift_clear_x(n.drawn_label_rect(view), panels)
		if px != 0.0:
			n.screen_shift_x += px
		var sx := LabelFade.shift_inside(n.drawn_label_rect(view), view)
		if sx != 0.0:
			n.screen_shift_x += sx


## WU-748: of the near people, only the interact target (else the nearest) prints the realm suffix.
func _pick_full_title(nodes: Array) -> void:
	var folk: Array = nodes.filter(func(n: Node) -> bool: return n.has_method("set_full_title"))
	var near: Array = folk.filter(func(n: Node) -> bool: return n.is_near())
	var pick := -1
	if player != null and not near.is_empty():
		var positions: Array[Vector2] = []
		var target := -1
		var tgt: Variant = player.current_target() if player.has_method("current_target") else null
		for i in near.size():
			positions.append((near[i] as Node2D).position)
			if near[i] == tgt:
				target = i
		pick = LabelFade.full_title_index(positions, player.position, target)
	for n: Node in folk:
		n.set_full_title(not n.is_near() or (pick >= 0 and near[pick] == n))


## WU-508: labels over the player fade to 35%; a place label under the [E] chip hides while the chip shows.
func _fade_labels(nodes: Array, view: Rect2, chip: Rect2) -> void:
	var body := LabelFade.player_rect(player.position) if player != null else Rect2()
	var alphas: Dictionary = {}
	var over_nodes: Array = []
	var over_rects: Array[Rect2] = []
	var over_pos: Array[Vector2] = []
	var place_nodes: Array = []
	for node: Interactable in nodes:
		var a := 1.0
		if node.label_drawn() and player != null:
			var r := node.drawn_label_rect(view)
			var is_npc: bool = node.get("npc_id") != null or node is Roamer
			if r.intersects(body):
				over_nodes.append(node)
				over_rects.append(r)
				over_pos.append(node.position)
			if not is_npc and not node.highlighted and LabelFade.hidden_by_chip(r, chip):
				a = 0.0
			if is_npc and not node.highlighted:  # WU-597: a name under the [E] chip fades too
				a = minf(a, LabelFade.chip_alpha(r, chip))
			if not is_npc:
				place_nodes.append(node)
		alphas[node] = a
	if player != null and not over_nodes.is_empty():  # WU-529: one name at a time over the player
		var kept := LabelFade.keep_nearest(over_rects, over_pos, player.position)
		for i in over_nodes.size():
			alphas[over_nodes[i]] = minf(alphas[over_nodes[i]], kept[i])
	var places: Array[Rect2] = []  # only place labels that still show make a walking name yield
	for node: Interactable in place_nodes:
		if float(alphas[node]) > 0.0:
			places.append(node.drawn_label_rect(view))
	if _greet_bubble != null and not is_instance_valid(_greet_bubble):
		_greet_bubble = null
	var covers: Array[Rect2] = [LabelFade.bubble_rect(_greet_bubble)]
	for node: Interactable in place_nodes:  # WU-631: a greeting bubble dims the place labels under it
		if float(alphas[node]) > 0.0 and not node.highlighted:
			alphas[node] = minf(alphas[node], LabelFade.covered_alpha(node.drawn_label_rect(view), covers))
	for node: Interactable in nodes:
		var a: float = alphas[node]
		if a > 0.5 and player != null and node.label_drawn() and (node.get("npc_id") != null or node is Roamer):
			var r2 := node.drawn_label_rect(view)
			if not r2.intersects(body) and not LabelFade.near_owner(node.position, player.position):
				a = minf(a, LabelFade.npc_alpha(r2, places))
		if a > 0.35 and node.label_drawn() and not node.highlighted:  # WU-755: never drawn under a HUD panel
			var is_place: bool = not (node.get("npc_id") != null or node is Roamer)
			a = minf(a, LabelFade.panel_alpha(node.drawn_label_rect(view), _hud_world_rects, is_place))
		node.set_label_player_alpha(a)
	_cap_crowded_plates(nodes)


## GFX-577: at most PLATES_AT_ONCE unpinned plates show; pinned = goal, exits, the highlighted target and the nearest interactable.
const PLATES_AT_ONCE := 8


func _cap_crowded_plates(nodes: Array) -> void:
	if player == null:
		return
	var shown: Array[Interactable] = []
	var dists: Array[float] = []
	var pinned: Array[bool] = []
	var nearest: Interactable = null
	var best := INF
	for n: Interactable in nodes:
		if not n.label_drawn():
			continue
		var d := n.position.distance_squared_to(player.position)
		if d < best:
			best = d
			nearest = n
		shown.append(n)
		dists.append(d)
	for n: Interactable in shown:
		pinned.append(n == nearest or n is TravelPoint or n.goal_target or n.highlighted or n.hinted)
	var keep := LabelFade.crowd_keep(dists, pinned, PLATES_AT_ONCE)
	for i in shown.size():
		shown[i].set_crowd_faded(not keep[i])
	for n: Interactable in nodes:  # plates hidden for other reasons return to the normal state
		if not n.label_drawn() and n.crowd_cap < 1.0:
			n.set_crowd_faded(false)


func _limit_camera() -> void:
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	camera.limit_left = 0
	camera.limit_top = 0  # WU-499: no empty band above the region (the margin strip stays painted as a fallback)
	camera.limit_right = int(map_size.x)
	camera.limit_bottom = int(map_size.y) + CAMERA_MARGIN_BOTTOM  # WU-472: scroll clear of the HUD bars (the border draws past the edge)


## WU-485: the four strips (top, bottom, left, right) that cover every camera-reachable area outside the map.
static func margin_rects(size: Vector2) -> Array[Rect2]:
	var side := 64.0
	var out: Array[Rect2] = [
		Rect2(-side, -CAMERA_MARGIN_TOP, size.x + 2.0 * side, CAMERA_MARGIN_TOP),
		Rect2(-side, size.y, size.x + 2.0 * side, CAMERA_MARGIN_BOTTOM),
		Rect2(-side, 0, side, size.y),
		Rect2(size.x, 0, side, size.y),
	]
	return out


## The camera zoom that makes one sprite pixel a whole number of screen pixels (GFX-009).
static func pixel_zoom(stretch: float, sprite_scale: int) -> float:
	var total := stretch * sprite_scale
	return maxf(1.0, roundf(total)) / total


func _fit_pixel_zoom() -> void:
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera == null or not is_inside_tree():
		return
	var stretch := get_viewport().get_final_transform().get_scale().x
	camera.zoom = Vector2.ONE * pixel_zoom(stretch, Sprites.scale())


## Converts a JSON value to the type of the property it is assigned to.
func _convert(value: Variant, current: Variant) -> Variant:
	match typeof(current):
		TYPE_VECTOR2:
			return _vec(value)
		TYPE_COLOR:
			return Color(value)
		TYPE_INT:
			return int(value)
		TYPE_FLOAT:
			return float(value)
	return value


func _vec(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))


## GFX-130: path rects clover keeps off and the worn ellipses round places, in ground-texture px.
func _ground_life(map: Dictionary, sc: float) -> Dictionary:
	return GroundWarm.life_for(_region, sc)


func _draw() -> void:
	var map: Dictionary = _region.get("map", {})
	var rid := GameState.current_region
	var ground := Sprites.first(["ground_" + rid, "ground"])
	if ground != null:
		_draw_tiled(ground, Rect2(Vector2.ZERO, map_size))
	else:
		var ground_color := Color(map.get("ground", "4d6b3c"))
		var sc := float(Sprites.scale())
		var gseason := GroundTiles.ground_season(_season, map)
		var flowers := ["Spring", "Summer"].has(_season)
		var gtex := GroundTiles.ground_texture(ground_color, rid, Vector2i(ceili(map_size.x / sc), ceili(map_size.y / sc)), flowers, gseason, str(map.get("ground_style", "grass")), Scenery.paved_zones(map, sc), float(map.get("scree_density", 1.0)), _ground_life(map, sc))
		draw_texture_rect(gtex, Rect2(Vector2.ZERO, Vector2(gtex.get_size()) * sc), false)
	_draw_square_ground()
	var path_tile := Sprites.first(["path_" + rid, "path"])
	var path_color := Color(map.get("path_color", "8a7350"))
	for r in map.get("paths", []):
		var rect := Rect2(r[0], r[1], r[2], r[3])
		if path_tile != null:
			_draw_tiled(path_tile, rect)
		else:
			var psc := float(Sprites.scale())
			var scree_road := str(map.get("ground_style", "grass")) == "scree"  # GFX-149: a mountain trail has no visible road rect
			var ptex := GroundTiles.path_texture(path_color, rid, Vector2i(ceili(rect.size.x / psc), ceili(rect.size.y / psc)), GroundTiles.ground_season(_season, map), str(map.get("ground_style", "grass")))
			var dirt_style := str(map.get("ground_style", "grass")) in ["grass", "litter"]
			if dirt_style:
				_draw_dirt_road(rect, path_color, ptex, GroundTiles.ground_season(_season, map) == "Winter")  # GFX-185
			elif not scree_road:
				draw_texture_rect(ptex, Rect2(rect.position, Vector2(ptex.get_size()) * psc), false)
			_draw_road(rect, path_color, GroundTiles.ground_season(_season, map) == "Winter")
			if _season == "Summer" and dirt_style:
				draw_rect(rect, SummerTouches.ROAD_TINT)  # GFX-300: sun-bleached
	if str(map.get("ground_style", "")) == "bog" and str(map.get("water", "clear")) == "murky":
		for lr: Rect2 in Scenery.boardwalk_landings(map.get("paths", [])):
			_draw_boardwalk_landing(lr, GroundTiles.ground_season(_season, map) == "Winter")  # GFX-560
	_draw_yard_ground()
	var winter_snow := Scenery.is_snowy(_season) and not bool(map.get("no_snow", false))
	var snow_layout: Dictionary = WinterSnow.layout(_region, map_size) if winter_snow else {}
	if winter_snow:
		_draw_snow_patches(snow_layout)
	_draw_ground_detail()  # GFX-298
	if _season == "Autumn":
		_draw_autumn_leaves()  # GFX-296
	_draw_market_ground()
	if _rain_puddles != null:
		_rain_puddles.paint_puddles(self)  # GFX-190: above the paths and yards, below every prop and figure
	_draw_floor_patches(map)  # GFX-492
	_draw_scree_detail(map)
	_draw_outcrop_scree(map)
	_draw_relief(map)
	_draw_cliff_bands(Scenery.is_snowy(_season) and not bool(map.get("no_snow", false)))
	_draw_crags(map)
	_draw_peak_ground(map)
	_draw_sect_courts()
	_draw_terrace_places()
	_draw_frost_ledge_ground()
	_draw_marsh_pools()
	for lm: Dictionary in map.get("landmarks", []):
		if str(lm.get("kind", "")) != "jetty":
			_draw_landmark(lm)
	for lm: Dictionary in map.get("landmarks", []):  # GFX-305: jetties last, so the pond (listed after it in the data) does not paint over its planks
		if str(lm.get("kind", "")) == "jetty":
			_draw_landmark(lm)
	_draw_summer_touches()  # GFX-300
	if winter_snow:
		_draw_snow_drifts(snow_layout)
		_draw_pond_rims(map)
	_draw_field_scarecrow(map)
	_draw_marsh_life(map)
	_draw_marsh_decor()
	_draw_market_props()
	_draw_yard_props()
	_draw_square_props()
	if Scenery.is_snowy(_season) and not bool(map.get("no_snow", false)):
		for lm: Dictionary in map.get("landmarks", []):  # GFX-114: after the ponds, so the ice shows
			if lm.get("kind", "") == "jetty":
				_draw_ice_hole(Scenery.ice_hole_point(_region, lm))
	_draw_terraces()
	_draw_high_pines(map)
	_draw_peak_top(map)
	for t: Dictionary in _tracks:
		BeastTracks.draw_print(self, t["pos"], t["angle"], _tracks_shape, t["alpha"], t["side"], GroundTiles.ground_season(_season, map) == "Winter")
	_draw_canopy_shadows()
	for u in _undergrowth:
		_draw_undergrowth(u)
	for d in _decor:
		_draw_decor(d)
	_draw_decor_clumps_and_pens()  # GFX-495
	_draw_margins(map, rid)
	var border_tile := Sprites.first(["border_" + rid, "border"])
	if not _edge.is_empty():
		_draw_edge()  # GFX-110: hedge, treeline, wall, cliff or reeds instead of the border line
	elif border_tile != null:
		for strip: Rect2 in [Rect2(0, 0, map_size.x, 6), Rect2(0, map_size.y - 6, map_size.x, 6), Rect2(0, 6, 6, map_size.y - 12), Rect2(map_size.x - 6, 6, 6, map_size.y - 12)]:
			_draw_tiled(border_tile, strip)
	else:
		draw_rect(Rect2(Vector2.ZERO, map_size), Color(map.get("border", "2a3a20")), false, 6.0)


## GFX-296: fallen leaves on the ground (litter under trees, drifts at walls, a few on road edges).
func _draw_autumn_leaves() -> void:
	for l: Dictionary in AutumnLeaves.layout(_region, map_size, _decor)["leaves"]:
		var lr: Rect2 = l["rect"]
		draw_rect(Rect2(lr.position + Vector2(0, 1), lr.size), Color(0.1, 0.06, 0.02, 0.45))  # GFX-298: a shadow so they read
		draw_rect(lr, l["color"])


## GFX-300: lotus pads and flowers on ponds, tall grass clumps at fences and fields, sunflowers by houses.
func _draw_summer_touches() -> void:
	if _season != "Summer":
		return
	var lay := SummerTouches.layout(_region, map_size, _season, _named_stands().values())
	for p: Dictionary in lay["pads"]:
		var at: Vector2 = p["pos"]
		var pr: float = p["r"]
		draw_rect(Rect2(at - Vector2(pr, pr * 0.6), Vector2(pr * 2.0, pr * 1.2)), Color("2f6a34"))
		draw_rect(Rect2(at - Vector2(pr - 1.0, pr * 0.6 - 1.0), Vector2(pr * 2.0 - 2.0, 2)), Color("4a8a46"))
	for l: Vector2 in lay["lotus"]:
		draw_rect(Rect2(l + Vector2(-3, -4), Vector2(6, 4)), Color("f0a0c0"))
		draw_rect(Rect2(l + Vector2(-1, -6), Vector2(2, 3)), Color("f8c8dc"))
		draw_rect(Rect2(l + Vector2(-1, -3), Vector2(2, 2)), Color("f0d040"))
	for c: Vector2 in lay["clumps"]:
		for i in 4:
			var h := 8.0 + float(i % 3) * 2.0
			draw_line(c + Vector2(float(i) * 2.0 - 3.0, 0), c + Vector2(float(i) * 2.0 - 4.0 + float(i % 2) * 2.0, -h), Color("4f8a3a") if i % 2 == 0 else Color("3f7030"), 1.0)
	for s: Vector2 in lay["sunflowers"]:
		draw_line(s, s + Vector2(0, -12), Color("3f7030"), 2.0)
		draw_rect(Rect2(s + Vector2(-4, -17), Vector2(8, 7)), Color("f0c030"))
		draw_rect(Rect2(s + Vector2(-2, -15), Vector2(4, 3)), Color("5a3a1a"))


## GFX-298: tufts, pebbles, flowers and dry stalks on open grass.
func _draw_ground_detail() -> void:
	for it: Dictionary in GroundDetail.layout(_region, map_size, _season, _decor)["items"]:
		draw_rect(it["rect"], it["color"])


## GFX-293: scattered snow patches on open ground, a few with bare earth showing through the biggest.
func _draw_snow_patches(layout: Dictionary) -> void:
	for p: Dictionary in layout["patches"]:
		var r: Rect2 = p["rect"]
		if bool(p.get("rim", false)):  # GFX-295: old snow with a thin bare-earth rim
			_fill_poly(Scenery.ragged_outline(r.grow(2.0), int(p["seed"]), minf(r.size.y, 10.0), 3.0), Color(0.42, 0.36, 0.26, 0.4))
		var lower := Rect2(r.position + Vector2(0, 1.5), r.size)  # GFX-411: a soft blue-grey shadow on the lower edge
		_fill_poly(Scenery.ragged_outline(lower.grow(1.0), int(p["seed"]), minf(r.size.y, 10.0), 3.0), Color(0.55, 0.64, 0.8, 0.4))
		_fill_poly(Scenery.ragged_outline(r, int(p["seed"]), minf(r.size.y, 10.0), 3.0), Color(0.95, 0.97, 1.0, 0.75))
		for sp: Rect2 in p["specks"]:
			draw_rect(sp, Color("6f7f48"))  # a grass tip


## GFX-293: soft white banks against walls, fences and road edges: stacked rounded mounds with a blue-grey lower edge.
## GFX-295: road banks have an irregular top edge (stacked rects) and their shadow falls on the road side only.
func _draw_snow_drifts(layout: Dictionary) -> void:
	for d: Dictionary in layout["drifts"]:
		var r: Rect2 = d["rect"]
		if d.has("road"):
			_draw_road_bank(d)
			continue
		# GFX-414: seeded ragged shapes with a blue-grey lower edge, like the ground drifts (no stacked rects)
		var ds := hash(str(r))
		var rad := minf(minf(r.size.x, r.size.y), 8.0)
		_fill_poly(Scenery.ragged_outline(Rect2(r.position + Vector2(0, 2), r.size - Vector2(0, 1)), ds, rad, 2.0), Color(0.55, 0.64, 0.8, 0.7))
		_fill_poly(Scenery.ragged_outline(Rect2(r.position + Vector2(1, 0), r.size - Vector2(2, 3)), ds, rad, 2.0), Color(0.95, 0.97, 1.0))


## GFX-414: a road bank is one long ragged shape (seeded) with its blue-grey shadow on the road side only.
func _draw_road_bank(d: Dictionary) -> void:
	var r: Rect2 = d["rect"]
	var horizontal: bool = d["horizontal"]
	var side: int = d["side"]
	var shadow := 1.5
	var toward_road := -side  # the road lies at the low coordinate for a bank on the high side (side > 0)
	var off := Vector2(0, shadow * toward_road) if horizontal else Vector2(shadow * toward_road, 0)
	var rad := minf(minf(r.size.x, r.size.y), 6.0)
	var ds := int(d["seed"])
	_fill_poly(Scenery.ragged_outline(Rect2(r.position + off, r.size), ds, rad, 2.0), Color(0.55, 0.64, 0.8, 0.8))
	_fill_poly(Scenery.ragged_outline(Rect2(r.position - off * 0.5, r.size), ds, rad, 2.0), Color(0.95, 0.97, 1.0))


## GFX-293: a white rim and a broken pale-blue inner line round the frozen pond.
func _draw_pond_rims(map: Dictionary) -> void:
	for lm: Dictionary in map.get("landmarks", []):
		if str(lm.get("kind", "")) != "pond":
			continue
		var half := _vec(lm["size"]) / 2.0
		var c := _vec(lm["pos"])
		var pseed := hash(str(lm["pos"]))
		var outer := PackedVector2Array()  # GFX-301: the snow edge hugs the pond's real (irregular) bank, not the landmark ellipse
		var inner := PackedVector2Array()
		for i in 49:
			var ang := TAU * float(i) / 48.0
			var e := Scenery.pond_edge(ang, pseed)
			var dir := Vector2(cos(ang), sin(ang))
			outer.append(c + dir * half * e + dir * 1.5)
			inner.append(c + dir * half * (e - 0.1))
		draw_polyline(outer, Color(0.96, 0.98, 1.0), 2.0)
		for i in 10:
			var from := i * 4
			draw_polyline(inner.slice(from, from + 3), Color(0.7, 0.84, 0.95, 0.8), 1.0)


## GFX-131: the village square's packed earth (under the roads).
func _draw_square_ground() -> void:
	if _square.is_empty():
		return
	var snowy := Scenery.is_snowy(_season)
	var base := Color(_region.get("map", {}).get("path_color", "8a7350"))
	var fill := _ground_fill(base.lightened(0.04), snowy)
	var edge := fill.darkened(0.06) if snowy else base.darkened(0.14)
	var blob: PackedVector2Array = _square["blob"]
	_fill_poly(_grow_poly(blob, 3.0), edge)
	_fill_poly(blob, fill)
	for p: Dictionary in _square["patches"]:
		var sh: float = p["shade"]
		var pc := fill.lightened(0.05 * sh) if sh > 0.0 else fill.darkened(-0.1 * sh)
		_fill_poly(Scenery.ragged_outline(p["rect"], hash(str(p["rect"])), 6.0, 2.0), pc)
	for t: Rect2 in _square["tracks"]:
		_fill_poly(Scenery.ragged_outline(t, hash(str(t)), 10.0, 3.0), fill.darkened(0.06))
	var stone_tones := [Color("a8a49a"), Color("8a867c"), Color("b4b0a6")]
	# GFX-371: the pack tree brings its own two stones; the flat flagstone ring is only the no-sprites fallback
	for st: Dictionary in ([] if _square_pack_tree() else _square["stones"]):
		var sr: Rect2 = st["rect"]
		var sc: Color = stone_tones[int(st["tone"])]
		draw_rect(Rect2(sr.position + Vector2(1, 1), sr.size), sc.darkened(0.3))
		draw_rect(sr, sc)
		if snowy:
			draw_rect(Rect2(sr.position, Vector2(sr.size.x, 2)), Color(0.9, 0.93, 0.98, 0.7))
	var tuft := Color("3f5a2e") if snowy else Color("5d8a3e")
	for tf: Rect2 in _square["tufts"]:
		draw_rect(tf, tuft if not snowy else Color("6a5a40"))


## GFX-133: winter ground fills match the snow round them (<= 12% lightness apart), else the packed-earth colour.
func _ground_fill(earth: Color, snowy: bool) -> Color:
	if not snowy:
		return earth
	var ground := Color(_region.get("map", {}).get("ground", "4d6b3c"))
	return ground.lerp(GroundTiles.SNOW, GroundTiles.WINTER_SNOW).darkened(0.05)


func _fill_poly(poly: PackedVector2Array, color: Color) -> void:
	if poly.size() >= 3 and not Geometry2D.triangulate_polygon(poly).is_empty():
		draw_colored_polygon(poly, color)


## A polygon pushed `by` px away from its centroid (cheap outline halo).
func _grow_poly(poly: PackedVector2Array, by: float) -> PackedVector2Array:
	var c := Vector2.ZERO
	for v in poly:
		c += v
	c /= float(maxi(poly.size(), 1))
	var out := PackedVector2Array()
	for v in poly:
		out.append(v + (v - c).normalized() * by)
	return out


## GFX-131: the old tree with its stone ring, benches and the lantern post.
func _draw_square_props() -> void:
	if _square.is_empty():
		return
	var snowy := Scenery.is_snowy(_season)
	for pr: Dictionary in _square["props"]:
		var r: Rect2 = pr["rect"]
		if str(pr["kind"]) == "bench":
			draw_rect(Rect2(r.position + Vector2(0, 2), Vector2(r.size.x, 4)), Color("a07a48"))
			draw_rect(Rect2(r.position + Vector2(2, 6), Vector2(2, 4)), Color("5a4228"))
			draw_rect(Rect2(r.end - Vector2(4, 4), Vector2(2, 4)), Color("5a4228"))
			if snowy:
				draw_rect(Rect2(r.position + Vector2(0, 1), Vector2(r.size.x, 2)), Color(0.93, 0.95, 1.0, 0.85))
		else:
			draw_rect(Rect2(r.position + Vector2(3, 6), Vector2(2, r.size.y - 6)), Color("4a3524"))
			draw_rect(Rect2(r.position + Vector2(0, 0), Vector2(8, 7)), Color("c8442a"))
			draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(4, 3)), Color("f2d24b"))
	var t: Dictionary = _square["tree"]
	if t.is_empty():
		return
	var tp: Vector2 = t["pos"]
	if _draw_square_tree_pack(tp):
		return
	for i in 12:
		var a := TAU * float(i) / 12.0
		draw_rect(Rect2(tp + Vector2(cos(a) * 18.0, sin(a) * 9.0 + 14.0) - Vector2(3, 2), Vector2(6, 4)), Color("a8a49a") if i % 2 else Color("8a867c"))
	_draw_tree(tp, 1.9, Color(_region.get("map", {}).get("decor", {}).get("tree_color", "2e5a2a")), "round")


## GFX-336: the square's tree as a pack round tree (by season) with three pack stones around its foot, a contact shadow under each.
## False without both sprites, so the procedural tree and stone ring stay as the fallback.
func _square_pack_tree() -> bool:
	var rid := str(_region.get("id", ""))
	return Sprites.for_place("decor_tree_round", rid, _season) != null and Sprites.for_place("decor_stone", rid, _season) != null


func _draw_square_tree_pack(tp: Vector2) -> bool:
	var rid := str(_region.get("id", ""))
	var tree := Sprites.for_place("decor_tree_round", rid, _season)
	var rock := Sprites.for_place("decor_stone", rid, _season)
	if tree == null or rock == null:
		return false
	var k := float(Sprites.scale())
	var foot := tp + Vector2(0, 16)
	var rsz := rock.get_size() * k * PlaceArt.SQUARE_STONE_SCALE
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s|square_tree" % rid)
	var tsz := tree.get_size() * k
	PlaceArt.contact_shadow(self, foot, tsz.x * 0.6)
	draw_texture_rect(tree, Rect2(foot - Vector2(tsz.x / 2.0, tsz.y), tsz), false)
	for sp in PlaceArt.SQUARE_STONE_SPOTS:
		var rp := foot + sp + Vector2(rng.randf_range(-3.0, 3.0), 0.0)
		PlaceArt.contact_shadow(self, rp, rsz.x)
		draw_texture_rect(rock, Rect2(rp - Vector2(rsz.x / 2.0, rsz.y), rsz), false)
	return true


## GFX-127: footpaths to the doors and packed-earth yards (walked-earth colours, snowy tint in Winter).
func _draw_yard_ground() -> void:
	if _yards.is_empty():
		return
	var snowy := Scenery.is_snowy(_season)
	var base := Color(_region.get("map", {}).get("path_color", "8a7350"))
	var fill := _ground_fill(base.lightened(0.06), snowy)
	var edge := fill.darkened(0.05) if snowy else base.darkened(0.12)
	var yard_i := 0
	for y: Dictionary in _yards["yards"]:
		if snowy:  # GFX-297: a snow-dusted yard: half the earth tint, snow specks, edges bitten by the surrounding snow
			_draw_snowy_yard(y["outline"], base, fill, yard_i)
			yard_i += 1
			continue
		_fill_poly(_grow_poly(y["outline"], 2.0), edge)
		_fill_poly(y["outline"], fill)
	for f: Dictionary in _yards["footpaths"]:
		draw_rect((f["rect"] as Rect2).grow(1.0), edge)
	for f: Dictionary in _yards["footpaths"]:
		draw_rect(f["rect"], fill)


## GFX-297: a Winter yard: the packed earth shows at ~50% under snow, 6-12 specks per 64x64, edge bites of 4-8 px.
## Deterministic from the region id and the yard's index.
func _draw_snowy_yard(outline: PackedVector2Array, earth: Color, ground: Color, index: int) -> void:
	var dusted := earth.lerp(ground, 0.5)
	_fill_poly(_grow_poly(outline, 2.0), dusted.darkened(0.04))
	_fill_poly(outline, dusted)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s|yard_snow|%d" % [_region.get("id", ""), index])
	var bounds := Rect2(outline[0], Vector2.ZERO)
	for v in outline:
		bounds = bounds.expand(v)
	var specks := clampi(roundi(rng.randf_range(6.0, 12.0) * bounds.get_area() / 4096.0), 4, 120)
	var snow := Color(0.95, 0.97, 1.0, 0.85)
	for i in specks:
		var p := bounds.position + Vector2(rng.randf() * bounds.size.x, rng.randf() * bounds.size.y)
		if Geometry2D.is_point_in_polygon(p, outline):
			draw_rect(Rect2(p.floor(), Vector2(rng.randi_range(2, 5), rng.randi_range(1, 3))), snow)
	var n := outline.size()
	for i in clampi(n / 2, 3, 14):  # bites: ground-coloured notches along the outline
		var a := outline[rng.randi() % n]
		var bite := Vector2(rng.randi_range(4, 8), rng.randi_range(4, 8))
		draw_rect(Rect2((a - bite * 0.5).floor(), bite), ground)


## GFX-127: woodpiles, water jars, vegetable rows, washing lines and benches beside the houses.
func _draw_yard_props() -> void:
	if _yards.is_empty():
		return
	_draw_prop_list(_yards["props"])


## GFX-127: the body of `_draw_yard_props` for any list of {kind, rect} (GFX-495: pen props use it too).
func _draw_prop_list(props: Array) -> void:
	var snowy := Scenery.is_snowy(_season)
	for p: Dictionary in props:
		if snowy and str(p["kind"]) == "hens":  # WU-564: the hens stay in on snowy days
			continue
		var r: Rect2 = p["rect"]
		draw_rect(Rect2(r.position + Vector2(1, r.size.y - 2), Vector2(r.size.x, 3)), Color(0, 0, 0, 0.25))
		match str(p["kind"]):
			"woodpile":
				for i in 3:
					draw_rect(Rect2(r.position + Vector2(0, i * 4), Vector2(r.size.x, 4)), Color("8a6238") if i % 2 else Color("a07a48"))
					draw_rect(Rect2(r.position + Vector2(0, i * 4), Vector2(r.size.x, 4)), Color("4a3220"), false, 1.0)
			"water_jar":
				draw_rect(Rect2(r.position + Vector2(1, 2), Vector2(8, 10)), Color("8a5a3a"))
				draw_rect(Rect2(r.position + Vector2(2, 0), Vector2(6, 3)), Color("5a3a24"))
			"veg_row":
				draw_rect(r, Color("4a3624"))
				for row in 3:
					var yy := r.position.y + 3.0 + row * 6.0
					for k in 6:
						var xx := r.position.x + 3.0 + k * 6.0
						if snowy:
							draw_rect(Rect2(xx, yy, 4, 3), Color(0.93, 0.95, 1.0))
						else:
							var autumn := _season == "Autumn"
							draw_rect(Rect2(xx, yy, 4, 4), Color("c8742a") if autumn and k % 2 else (Color("8a6a3a") if autumn else (Color("6f9a4a") if k % 2 else Color("8cb860"))))
			"washing_line":
				draw_rect(Rect2(r.position + Vector2(0, 2), Vector2(2, r.size.y - 2)), Color("5a3a24"))
				draw_rect(Rect2(r.end - Vector2(2, r.size.y - 2), Vector2(2, r.size.y - 2)), Color("5a3a24"))
				draw_line(r.position + Vector2(1, 3), Vector2(r.end.x - 1.0, r.position.y + 3.0), Color("3a2a1a"), 1.0)
				if not snowy:
					for k in 3:
						draw_rect(Rect2(r.position.x + 6.0 + k * 11.0, r.position.y + 4.0, 7, 9), Color("e8e4d8") if k != 1 else Color("9ab0c8"))
			"drying_rack":  # GFX-188: chillies and millet in autumn, laundry otherwise, bare in winter
				draw_rect(Rect2(r.position + Vector2(0, 2), Vector2(2, r.size.y - 2)), Color("5a3a24"))
				draw_rect(Rect2(r.end - Vector2(2, r.size.y - 2), Vector2(2, r.size.y - 2)), Color("5a3a24"))
				draw_rect(Rect2(r.position + Vector2(0, 2), Vector2(r.size.x, 2)), Color("7a5430"))
				draw_rect(Rect2(r.position + Vector2(2, 9), Vector2(r.size.x - 4, 2)), Color("7a5430"))
				if not snowy:
					for k in 5:
						var kx := r.position.x + 4.0 + k * 6.0
						if _season == "Autumn":
							draw_rect(Rect2(kx, r.position.y + 4.0, 3, 5), Color("c83a22") if k % 2 else Color("d9a83a"))
							draw_rect(Rect2(kx, r.position.y + 11.0, 4, 4), Color("d9aa3a"))
						else:
							draw_rect(Rect2(kx, r.position.y + 4.0, 5, 7), Color("e8e4d8") if k % 2 else Color("9ab0c8"))
			"cat":  # GFX-188: a cat asleep on the step
				draw_rect(Rect2(r.position + Vector2(1, 3), Vector2(9, 5)), Color("c98a4a"))
				draw_rect(Rect2(r.position + Vector2(7, 1), Vector2(4, 4)), Color("c98a4a"))
				draw_rect(Rect2(r.position + Vector2(7, 0), Vector2(1, 2)), Color("8a5a2a"))
				draw_rect(Rect2(r.position + Vector2(10, 0), Vector2(1, 2)), Color("8a5a2a"))
				draw_rect(Rect2(r.position + Vector2(0, 5), Vector2(3, 2)), Color("8a5a2a"))
			"hens":  # GFX-188/WU-564: three hens pecking in front of the coop (indoors on snowy days)
				for h in 3:
					var hp := r.position + Vector2(h * 11.0, 2.0)
					draw_rect(Rect2(hp + Vector2(0, 2), Vector2(7, 5)), Color("e8dcc4") if h == 0 else Color("a8602a"))
					draw_rect(Rect2(hp + Vector2(5, 0), Vector2(3, 3)), Color("e8dcc4") if h == 0 else Color("a8602a"))
					draw_rect(Rect2(hp + Vector2(7, 1), Vector2(2, 1)), Color("d9a83a"))
					draw_rect(Rect2(hp + Vector2(5, -1), Vector2(2, 1)), Color("c83a22"))
			"coop":  # GFX-495: a little hen house
				draw_rect(Rect2(r.position + Vector2(0, 8), r.size - Vector2(0, 8)), Color("a8602a"))
				draw_rect(Rect2(r.position + Vector2(-2, 2), Vector2(r.size.x + 4, 8)), Color("e8f0f8") if snowy else Color("8a3a2a"))
				draw_rect(Rect2(r.position + Vector2(r.size.x / 2.0 - 3.0, r.size.y - 9.0), Vector2(6, 9)), Color("3a2418"))
			"hay":  # GFX-495: a hay pile
				draw_rect(Rect2(r.position + Vector2(2, 4), r.size - Vector2(4, 4)), Color("d9c06a"))
				draw_rect(Rect2(r.position + Vector2(5, 0), r.size - Vector2(10, 8)), Color("e6d284"))
				draw_rect(Rect2(r.position + Vector2(0, r.size.y - 4.0), Vector2(r.size.x, 2)), Color("a88a3a"))
			"goat":  # GFX-495: a goat standing in its pen
				draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(13, 6)), Color("e8e4d8"))
				draw_rect(Rect2(r.position + Vector2(14, 0), Vector2(5, 5)), Color("e8e4d8"))
				draw_rect(Rect2(r.position + Vector2(15, -2), Vector2(1, 2)), Color("5a4228"))
				draw_rect(Rect2(r.position + Vector2(5, 9), Vector2(1, 3)), Color("5a4228"))
				draw_rect(Rect2(r.position + Vector2(13, 9), Vector2(1, 3)), Color("5a4228"))
			_:
				draw_rect(Rect2(r.position + Vector2(0, 2), Vector2(r.size.x, 4)), Color("a07a48"))
				draw_rect(Rect2(r.position + Vector2(2, 6), Vector2(2, 4)), Color("5a4228"))
				draw_rect(Rect2(r.end - Vector2(4, 4), Vector2(2, 4)), Color("5a4228"))
		if snowy and str(p["kind"]) in ["woodpile", "water_jar", "veg_row", "bench"]:
			draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color(0.93, 0.95, 1.0, 0.85))


## GFX-126: block cobbles, packed-earth patches and the scorched ring around a crater (under roads' neighbours, over the ground).
func _draw_market_ground() -> void:
	if _market_dress.is_empty():
		return
	var snowy := Scenery.is_snowy(_season)
	var base := Color(_region.get("map", {}).get("ground", "6b6250"))
	for r: Rect2 in ([] if snowy else _market_dress["patches"]):  # GFX-386: no grey squares on the snow
		draw_rect(r, base.lightened(0.1).blend(Color(0.55, 0.45, 0.3, 0.5)) if not snowy else Color(0.45, 0.42, 0.38, 0.35))  # GFX-158: bare earth showing through the snow
	var earth_base := Color("8a7350")  # GFX-392: worn, packed earth before the doors and along the foot paths
	# GFX-526: trodden ground sits on the grass, not on it like a mud stain: the earth is pulled toward the ground
	# colour and has a 2 px edge halfway to the grass instead of a hard dark one.
	var earth_fill := _ground_fill(earth_base.lightened(0.04).lerp(Color("6f7656"), 0.6), snowy)  # the grass tiles' tone (the map ground colour is brown)
	var earth_edge := earth_fill.darkened(0.06) if snowy else earth_fill.lerp(Color("6f7656"), 0.5)
	for tp: Dictionary in _market_dress.get("trodden", []):
		_fill_poly(_grow_poly(tp["outline"], 2.0), earth_edge)
	for tp: Dictionary in _market_dress.get("trodden", []):
		_fill_poly(tp["outline"], earth_fill)
		var trr: Rect2 = tp["rect"]
		var th := absi(hash("%s|trodspeck|%s" % [_region.get("id", ""), str(trr.position)]))
		for q in 5:  # a few darker scuffs where feet pass
			var sp := trr.position + Vector2(float((th >> (q * 3)) % int(maxf(trr.size.x - 8.0, 1.0))) + 4.0, float((th >> (q * 3 + 1)) % int(maxf(trr.size.y - 6.0, 1.0))) + 3.0)
			if Geometry2D.is_point_in_polygon(sp, tp["outline"]):
				draw_rect(Rect2(sp.floor(), Vector2(3, 1)), earth_edge)
	for r: Rect2 in _market_dress["cobbles"]:
		draw_rect(r, base.darkened(0.2) if not snowy else Color(0.8, 0.83, 0.9, 0.7))
	var paveb := Color(_region.get("map", {}).get("path_color", "9c917a"))
	var fl_i := 0
	for fr: Rect2 in (_market_dress.get("courts", []) as Array) + (_market_dress.get("lanes", []) as Array):  # GFX-174: flagstone courts and cobbled lanes
		fl_i += 1
		var fcol := paveb.darkened(0.05) if not snowy else Color(0.8, 0.82, 0.88)
		draw_rect(fr, fcol)
		var fh := hash("%s|court|%d" % [_region.get("id", ""), fl_i])
		var cy := fr.position.y + 5.0
		var row := 0
		while cy < fr.end.y - 2.0:  # joints: a staggered brick bond of flagstones
			draw_rect(Rect2(fr.position.x, cy, fr.size.x, 1), fcol.darkened(0.2))
			var cx := fr.position.x + float((fh >> (row % 8)) % 9) + (5.0 if row % 2 == 1 else 0.0)
			while cx < fr.end.x - 2.0:
				draw_rect(Rect2(cx, cy, 1, minf(10.0, fr.end.y - cy)), fcol.darkened(0.2))
				cx += 12.0 + float((fh + row) % 5)
			cy += 10.0
			row += 1
		draw_rect(fr, fcol.darkened(0.3), false, 1.0)
	var gut := paveb.darkened(0.3) if not snowy else Color(0.62, 0.64, 0.70)  # GFX-200: stone gutters along the main street
	for g: Rect2 in Scenery.street_gutters(_region.get("map", {})):
		draw_rect(g, gut)
	for pr: Rect2 in _market_dress.get("planters", []):  # GFX-200: potted trees by the hall doors
		draw_rect(Rect2(pr.position.x + 1.0, pr.end.y - 5.0, 8.0, 5.0), Color("7a4a30"))
		draw_rect(Rect2(pr.position.x + 1.0, pr.end.y - 5.0, 8.0, 1.0), Color("9a6a48"))
		var leaf := Color("4f7a3a") if not snowy else Color("d8dde6")
		draw_rect(Rect2(pr.position.x + 4.0, pr.position.y + 4.0, 2.0, 4.0), Color("5a4228"))
		draw_rect(Rect2(pr.position.x + 1.0, pr.position.y, 8.0, 5.0), leaf)
		draw_rect(Rect2(pr.position.x + 3.0, pr.position.y - 1.0, 4.0, 1.0), leaf.lightened(0.15))
	var avenue: Rect2 = _market_dress.get("avenue", Rect2())
	if avenue.size.x > 0.0:
		var road := Color(_region.get("map", {}).get("path_color", "9c917a"))
		draw_rect(avenue, road.darkened(0.12))
		var n := 0
		for sl: Rect2 in _market_dress["avenue_slabs"]:
			n += 1
			var c := Scenery.paving_shade(road, hash("%s|av|%d" % [_region.get("id", ""), n])).lightened(0.06)
			draw_rect(sl.grow(-0.5), c if not snowy else c.lerp(Color(0.9, 0.92, 0.97), 0.6))
			draw_rect(sl, road.darkened(0.22), false, 1.0)
	var ring: PackedVector2Array = _market_dress.get("ring", PackedVector2Array())
	if ring.size() >= 3:
		if snowy:  # GFX-366: a snow-rimmed crater: pale snow bowl, scorched dark earth inside, a ring of staggered rim stones with snow caps
			var centre := Vector2.ZERO
			for pt: Vector2 in ring:
				centre += pt
			centre /= float(ring.size())
			draw_colored_polygon(ring, Color(0.90, 0.91, 0.93))
			var scorch := PackedVector2Array()
			for pt: Vector2 in ring:
				scorch.append(centre.lerp(pt, 0.72) + Vector2(0, 2))
			draw_colored_polygon(scorch, Color(0.33, 0.27, 0.23))
			var deep := PackedVector2Array()
			for pt: Vector2 in ring:
				deep.append(centre.lerp(pt, 0.46) + Vector2(0, 3))
			draw_colored_polygon(deep, Color(0.22, 0.17, 0.15))
			for fi in ring.size():  # staggered rim stones: alternate in and out, two sizes, a snow cap on each
				var hv := hash("%s|rimstone|%d" % [_region.get("id", ""), fi])
				var sp := centre.lerp(ring[fi], 1.0 + (0.05 if fi % 2 == 0 else -0.04))
				var sw := 7.0 + float(hv % 4)
				var sh := 4.5 + float((hv >> 3) % 3)
				draw_colored_polygon(Scenery.shadow_blob(sp + Vector2(1, sh * 0.6), Vector2(sw * 0.6, 2.0), hv), Color(0, 0, 0, 0.25))
				draw_colored_polygon(Scenery.flat_stone(sp, sw * 0.62, hv), Color(0.43, 0.43, 0.46))
				draw_colored_polygon(Scenery.flat_stone(sp + Vector2(0, -sh * 0.35), sw * 0.4, hv + 1), Color(0.95, 0.96, 0.98))
		else:  # GFX-168: opaque scorched earth over the avenue's end, with a soot rim
			var cc := Vector2.ZERO  # GFX-171: raised rim, brown slope rings, umber floor, cracks, small glow
			for pt: Vector2 in ring:
				cc += pt
			cc /= float(ring.size())
			var rad := minf(ring_bounds_size(ring).x, ring_bounds_size(ring).y) * 0.5
			var rid := hash("%s|rings" % _region.get("id", ""))
			var rings := Scenery.crater_rings(rad, rid, base)
			for rg: Dictionary in rings:
				var poly := PackedVector2Array()
				for pt: Vector2 in ring:
					poly.append(cc + (pt - cc) * float(rg["frac"]) + (rg["shift"] as Vector2))
				draw_colored_polygon(poly, rg["color"])
			var lip := PackedVector2Array()  # lit upper-left lip over the rim, shadow lower-right inside
			for pt: Vector2 in ring:
				lip.append(pt)
			lip.append(ring[0])
			draw_polyline(lip, base.lightened(0.3), 2.0)
			var floor_col: Color = rings[rings.size() - 1]["color"]
			for k in 7:
				var a := TAU * (float(k) + float(rid % 5) * 0.1) / 7.0
				var d := Vector2(cos(a), sin(a))
				draw_line(cc + d * rad * 0.22, cc + d * rad * (0.62 + 0.1 * float((rid >> k) % 3)), floor_col.darkened(0.2), 1.0)
			draw_circle(cc, 7.0, Color(0.9, 0.45, 0.15, 0.35))
			draw_circle(cc, 3.5, Color(1.0, 0.7, 0.3, 0.8))
	for s: Dictionary in ([] if snowy else _market_dress["scorch"]):  # GFX-165: no translucent scorch layers over the snow bowl
		for o: PackedVector2Array in s.get("outlines", []):
			draw_colored_polygon(o, Color(0.08, 0.05, 0.04, 0.12))
	for fl: Rect2 in _market_dress.get("rim_flags", []):  # GFX-171: loose flags round the rim
		var fc := Color(_region.get("map", {}).get("path_color", "9c917a")).darkened(0.1)
		draw_rect(fl, fc if not snowy else fc.lerp(Color(0.9, 0.92, 0.97), 0.55))
		draw_rect(fl, fc.darkened(0.3), false, 1.0)
	for sh: Rect2 in _market_dress.get("shards", []):  # GFX-171: star-iron shards: grey-blue with a 1px glint
		draw_rect(sh, Color("6b7890"))
		draw_rect(Rect2(sh.position + Vector2(1, 1), Vector2(1, 1)), Color("d6ecff"))


func ring_bounds_size(poly: PackedVector2Array) -> Vector2:
	var lo := poly[0]
	var hi := poly[0]
	for pt: Vector2 in poly:
		lo = lo.min(pt)
		hi = hi.max(pt)
	return hi - lo


## GFX-126: barrels, crates and sacks beside the stalls.
func _draw_market_props() -> void:
	if _market_dress.is_empty():
		return
	for f: Dictionary in _market_dress.get("fence", []):  # GFX-134: low rope fence round the crater plaza
		var posts: Array = f["posts"]
		for i in posts.size():
			var pr: Rect2 = posts[i]
			if i > 0:
				var prev: Rect2 = posts[i - 1]
				draw_line(prev.position + Vector2(2, 2), pr.position + Vector2(2, 2), Color("b89a68"), 1.0)
			draw_rect(pr, Color("5a4228"))
			draw_rect(Rect2(pr.position, Vector2(pr.size.x, 2)), Color("a07a48"))
	_draw_market_earth()
	for p: Dictionary in _market_dress["props"]:
		var r: Rect2 = p["rect"]
		draw_rect(Rect2(r.position + Vector2(1, r.size.y - 2), Vector2(r.size.x, 3)), Color(0, 0, 0, 0.25))
		match str(p["kind"]):
			"barrel":
				draw_rect(r, Color("7a5230"))
				draw_rect(Rect2(r.position + Vector2(0, 3), Vector2(r.size.x, 1)), Color("3a2a1a"))
				draw_rect(Rect2(r.position + Vector2(0, 7), Vector2(r.size.x, 1)), Color("3a2a1a"))
			"cart":  # GFX-392: a handcart: plank bed, side rail, two wheels, shafts to the left
				draw_rect(Rect2(r.position + Vector2(4, 2), Vector2(r.size.x - 4.0, r.size.y - 6.0)), Color("9a7440"))
				draw_rect(Rect2(r.position + Vector2(4, 2), Vector2(r.size.x - 4.0, 2)), Color("c49a5c"))
				draw_rect(Rect2(r.position + Vector2(4, r.size.y - 6.0), Vector2(r.size.x - 4.0, 1)), Color("4f3d26"))
				draw_line(r.position + Vector2(0, r.size.y - 8.0), r.position + Vector2(5, r.size.y - 6.0), Color("5a4228"), 2.0)
				draw_line(r.position + Vector2(0, 4), r.position + Vector2(6, 5), Color("5a4228"), 2.0)
				for wx in [8.0, r.size.x - 6.0]:
					draw_circle(r.position + Vector2(wx, r.size.y - 4.0), 4.0, Color("3a2a1a"))
					draw_circle(r.position + Vector2(wx, r.size.y - 4.0), 2.0, Color("8a6a3a"))
			"table":  # GFX-386: the tea table: planks and two legs
				draw_rect(r, Color("8a6a40"))
				draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color("b89a68"))
				draw_rect(Rect2(r.position + Vector2(2, r.size.y - 3), Vector2(2, 3)), Color("4f3d26"))
				draw_rect(Rect2(r.end - Vector2(4, 3), Vector2(2, 3)), Color("4f3d26"))
			"stool":
				draw_rect(r, Color("6a4a2a"))
				draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color("9a7a4a"))
			"crate":
				draw_rect(r, Color("a07a48"))
				draw_rect(r, Color("5a4228"), false, 1.0)
				draw_line(r.position, r.end, Color("5a4228"), 1.0)
			_:
				draw_rect(Rect2(r.position + Vector2(1, 2), r.size - Vector2(2, 2)), Color("c8b88a"))
				draw_rect(Rect2(r.position + Vector2(3, 0), Vector2(4, 3)), Color("a89868"))
		if Scenery.is_snowy(_season):
			draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color(0.93, 0.95, 1.0, 0.85))


## GFX-155: cart ruts, kerb stones, loose flags and straw wisps on a market's packed earth.
func _draw_market_earth() -> void:
	var snowy := Scenery.is_snowy(_season)
	for line: PackedVector2Array in _market_dress.get("ruts", []):
		draw_polyline(line, Color(0.12, 0.09, 0.05, 0.28) if not snowy else Color(0.42, 0.42, 0.46, 0.45), 2.0)  # GFX-158: grey slush in winter
	for k: Rect2 in _market_dress.get("kerbs", []):
		draw_rect(k, Color("2e2b24"))  # GFX-158: 1 px dark edge, stone fill, 1 px lit top
		draw_rect(k.grow(-1.0), Color("8a8472"))
		draw_rect(Rect2(k.position + Vector2(1, 1), Vector2(maxf(k.size.x - 2.0, 1.0), 1)), Color("b4ad98"))
		if snowy:
			draw_rect(Rect2(k.position + Vector2(1, 0), Vector2(maxf(k.size.x - 2.0, 1.0), 2)), Color(0.93, 0.95, 1.0, 0.8))
	for f: Dictionary in _market_dress.get("loose_flags", []):
		var fr: Rect2 = f["rect"]
		var col := Color("8d8774") if not snowy else Color("b8bcc2")
		if f["tilt"]:
			draw_colored_polygon(PackedVector2Array([fr.position + Vector2(1, 0), fr.position + Vector2(fr.size.x, 2), fr.end - Vector2(1, 0), fr.position + Vector2(0, fr.size.y - 2)]), col)
		else:
			draw_rect(fr, col)
		draw_rect(Rect2(fr.position + Vector2(0, fr.size.y - 1), Vector2(fr.size.x, 1)), Color("4e4a3e"))
	for s: Vector2 in _market_dress.get("straw", []):
		draw_line(s, s + Vector2(5, -1), Color("c9b46a"), 1.0)
		draw_line(s + Vector2(1, 2), s + Vector2(6, 1), Color("b39c52"), 1.0)


## GFX-416: a wobbling oval inside a mud patch's rect (`k` scales it), no square corners.
static func _mud_blob(r: Rect2, seed: int, k: float) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pts := PackedVector2Array()
	var c := r.get_center()
	for i in 20:
		var a := TAU * float(i) / 20.0
		var w := rng.randf_range(0.88, 1.0) * k
		pts.append(c + Vector2(cos(a) * r.size.x * 0.5 * w, sin(a) * r.size.y * 0.5 * w))
	return pts


## GFX-125: shallow pools of a bog (pale ice with a crack in winter, ripples in rain). Drawn under the landmarks.
func _draw_marsh_pools() -> void:
	var winter := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	for dm: Dictionary in _marsh.get("damp", []):  # GFX-505: soft damp ground, darker than the bog floor
		var dr: Rect2 = dm["rect"]
		draw_colored_polygon(_mud_blob(dr, hash(str(dr)), 1.0), Color("232d1e", 0.4) if not winter else Color("7d858c", 0.5))
		draw_colored_polygon(_mud_blob(dr, hash(str(dr)) + 3, 0.6), Color("1c261a", 0.35) if not winter else Color("6c737a", 0.5))
	for m: Dictionary in _marsh.get("mud", []):  # GFX-136: dark mud patches
		var mr: Rect2 = m["rect"]
		var mp := _mud_blob(mr, hash(str(mr)), 1.0)  # GFX-416: soft ovals, not square blots
		draw_colored_polygon(mp, Color("3a3f2a", 0.55) if not winter else Color("5a6068"))
		draw_colored_polygon(_mud_blob(mr, hash(str(mr)) + 1, 0.62), Color("464b32", 0.6) if not winter else Color("6c737a"))
		if winter:
			for i in range(0, mp.size() - 1, 3):
				draw_line(mp[i], mp[i + 1], Color(0.94, 0.97, 1.0, 0.8), 1.0)
	for m: Dictionary in _marsh.get("mud", []):  # GFX-177: a wet sheen on the peat
		var mr2: Rect2 = m["rect"]
		var sc := mr2.get_center() + Vector2(-mr2.size.x * 0.12, -mr2.size.y * 0.1)
		draw_line(sc - Vector2(mr2.size.x * 0.18, 0), sc + Vector2(mr2.size.x * 0.1, -1), Color(0.75, 0.85, 0.85, 0.28 if not winter else 0.5), 1.0)
		draw_line(sc + Vector2(-mr2.size.x * 0.05, 4), sc + Vector2(mr2.size.x * 0.2, 3), Color(0.75, 0.85, 0.85, 0.18 if not winter else 0.35), 1.0)
	for pool: Dictionary in _marsh.get("pools", []):
		var pts: PackedVector2Array = pool["pts"]
		var c: Vector2 = pool["center"]
		var r: Rect2 = pool["rect"]
		var rim := PackedVector2Array()
		for q in pts:
			rim.append(c + (q - c) * 1.14)
		if winter:  # frozen grey ice with a snow edge
			draw_colored_polygon(rim, Color("e8eef4"))
			draw_colored_polygon(pts, Color("9aa6b0"))
			var sheen := PackedVector2Array()
			for q in pts:
				sheen.append(c + (q - c) * 0.6)
			draw_colored_polygon(sheen, Color("aab5be"))
			draw_line(c + Vector2(-r.size.x * 0.25, -2), c + Vector2(r.size.x * 0.1, 3), Color("737f8a"), 1.0)
			draw_line(c + Vector2(r.size.x * 0.1, 3), c + Vector2(r.size.x * 0.22, -4), Color("737f8a"), 1.0)
			continue
		draw_colored_polygon(rim, Color("2a3322"))  # murky mud bank
		draw_colored_polygon(pts, Color("2b4a3a"))
		var hi := PackedVector2Array()
		for q in pts:
			hi.append(c + (q - c) * 0.55 + Vector2(-3, -2))
		draw_colored_polygon(hi, Color("3a5a45"))
		draw_line(c + Vector2(-r.size.x * 0.2, -r.size.y * 0.12), c + Vector2(-r.size.x * 0.02, -r.size.y * 0.16), Color(0.7, 0.85, 0.9, 0.3), 1.0)
		if _weather_kind in ["rain", "storm"]:
			for off in [Vector2(-10, 2), Vector2(8, -4)]:
				draw_arc(c + off, 4.0, 0.0, TAU, 12, Color(0.8, 0.9, 0.95, 0.4), 1.0)


## GFX-136: half-sunk bones and dead trees/stumps of the marsh (after the landmarks).
func _draw_marsh_decor() -> void:
	var winter := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	for b: Dictionary in _marsh.get("bones", []):
		var at: Vector2 = b["pos"]
		var d := Vector2(cos(float(b["angle"])), sin(float(b["angle"]))) * float(b["len"]) * 0.5
		draw_line(at - d, at + d, Color("d8d0b8"), 3.0)
		draw_circle(at - d, 2.0, Color("d8d0b8"))
		draw_circle(at + d, 2.0, Color("d8d0b8"))
		draw_line(at - d + Vector2(0, 2), at + d + Vector2(0, 2), Color(0.1, 0.12, 0.08, 0.5), 1.0)
	for t: Dictionary in _marsh.get("dead", []):
		var p: Vector2 = t["pos"]
		if bool(t["stump"]):
			_draw_blob_shade(p + Vector2(0, 5), 18.0)
			draw_rect(Rect2(p + Vector2(-5, -8), Vector2(10, 12)), Color("2a1f16"))
			draw_rect(Rect2(p + Vector2(-5, -9), Vector2(10, 3)), Color("5a4630"))
			if winter:
				draw_rect(Rect2(p + Vector2(-6, -11), Vector2(12, 3)), Color("f4f8ff"))
		else:
			var h: float = t["h"]
			var lean: float = t["lean"]
			_draw_blob_shade(p + Vector2(0, 5), 20.0)
			draw_line(p, p + Vector2(lean, -h), Color("2a1f16"), 3.0)
			draw_line(p + Vector2(lean * 0.5, -h * 0.5), p + Vector2(lean * 0.5 + 12.0, -h * 0.75), Color("3b3a2c"), 2.0)
			draw_line(p + Vector2(lean * 0.7, -h * 0.7), p + Vector2(lean * 0.7 - 10.0, -h * 0.9), Color("3b3a2c"), 2.0)
			if winter:
				draw_rect(Rect2(p + Vector2(lean - 3.0, -h - 2.0), Vector2(6, 3)), Color("f4f8ff"))


## WU-564: the region gate's rect as a keepout list (empty without a gate).
func _gate_keepouts() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var gate := SectCourt.gate(_region)
	if not gate.is_empty():
		out.append(SectCourt.gate_rect(gate))
	return out


## GFX-509: on a fog day (not winter ice) a bog's pools and ponds get a dark rim above the fog sheets.
func _refresh_fog_water(fog: bool) -> void:
	var node := get_node_or_null("FogWater") as FogWater
	var winter := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	if not fog or winter or _marsh.is_empty() or not Settings.get_value("ambient_effects"):
		if node != null:
			node.queue_free()
		return
	if node == null:
		node = FogWater.new()
		node.name = "FogWater"
		node.z_index = 51
		add_child(node)
	var outlines: Array[PackedVector2Array] = []
	for pool: Dictionary in _marsh.get("pools", []):
		var c: Vector2 = pool["center"]
		var o := PackedVector2Array()
		for q: Vector2 in pool["pts"]:
			o.append(c + (q - c) * 1.06)
		outlines.append(o)
	for pts in _pond_outlines(_region.get("map", {})):
		outlines.append(pts)
	node.setup(outlines)


## GFX-509: the real (irregular) bank outline of every pond landmark.
func _pond_outlines(map: Dictionary) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for lm: Dictionary in map.get("landmarks", []):
		if str(lm.get("kind", "")) != "pond":
			continue
		var half := _vec(lm["size"]) / 2.0
		var c := _vec(lm["pos"])
		var pseed := hash(str(lm["pos"]))
		var o := PackedVector2Array()
		for i in 48:
			var ang := TAU * float(i) / 48.0
			o.append(c + Vector2(cos(ang), sin(ang)) * half * Scenery.pond_edge(ang, pseed) * 0.92)
		out.append(o)
	return out


## GFX-509: seeded green scum flecks on the bog's ponds (own rng, drawn after the older features).
func _draw_pond_scum(map: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(_region.get("id", "")) + "|scum")
	for o in _pond_outlines(map):
		var r := Rect2()
		for i in o.size():
			r = r.expand(o[i]) if i > 0 else Rect2(o[i], Vector2.ZERO)
		for i in 7:
			var at := r.position + Vector2(rng.randf(), rng.randf()) * r.size
			var w := rng.randf_range(2.0, 4.0)
			if Geometry2D.is_point_in_polygon(at, o) and Geometry2D.is_point_in_polygon(at + Vector2(w, 0), o):
				draw_rect(Rect2(at, Vector2(w, 1.0)), Color("6f9a4a", 0.85))
				draw_rect(Rect2(at + Vector2(1, 1), Vector2(w - 1.0, 1.0)), Color("47703a", 0.7))


## GFX-125: lily pads on the pools and the bog's ponds, then reed clumps (snow caps in winter).
func _draw_marsh_life(map: Dictionary) -> void:
	if _marsh.is_empty():
		return
	var winter := GroundTiles.ground_season(_season, map) == "Winter"
	var pads: Array[Dictionary] = []
	for pool: Dictionary in _marsh["pools"]:
		pads.append_array(pool["lilies"])
	for lm: Dictionary in map.get("landmarks", []):
		if lm.get("kind", "") == "pond":
			var sz := _vec(lm["size"])
			pads.append_array(Scenery.pond_lilies(Rect2(_vec(lm["pos"]) - sz / 2.0, sz), hash(str(lm["pos"])), 4))
	var gs := GroundTiles.ground_season(_season, map)
	var reed_col := Color("6f7f3e")  # GFX-177: green-brown by default, rust in autumn, pale in winter
	if gs == "Autumn":
		reed_col = Color("a8683a")
	elif gs == "Winter":
		reed_col = Color("9a9a68")
	for rt: Dictionary in _marsh.get("rim", []):  # GFX-395: mud lumps and reed tufts ringing the pools (Autumn tawny, Winter snowed)
		var rp: Vector2 = rt["pos"]
		if bool(rt["mud"]):
			draw_circle(rp, 3.0, Color("5a6068") if winter else Color("2e3524"))
			draw_circle(rp + Vector2(-1, -1), 1.5, Color("e8eef4") if winter else Color("3d452f"))
			continue
		var rh: float = rt["h"]
		var rl: float = rt["lean"]
		draw_line(rp, rp + Vector2(rl, -rh), reed_col, 1.0)
		draw_line(rp + Vector2(2, 0), rp + Vector2(2 - rl, -rh * 0.7), reed_col.darkened(0.15), 1.0)
		draw_line(rp + Vector2(-2, 0), rp + Vector2(-2 + rl * 1.5, -rh * 0.6), reed_col.lightened(0.1), 1.0)
		if winter:
			draw_rect(Rect2(rp + Vector2(rl - 1.5, -rh - 1.0), Vector2(4, 2)), Color("f4f8ff"))
	var ring_tex: Texture2D = Sprites.texture("marsh_reed_withered_bone_marsh")
	for f: Dictionary in _marsh.get("fringe", []) + Scenery.pond_reed_ring(_region):  # GFX-574: reeds ring the pond landmarks too
		var fb: Vector2 = f["pos"]
		var fh: float = f["h"]
		var fl: float = f["lean"]
		if f.has("ring") and not winter and ring_tex != null:  # GFX-576: the pack's reed sprite at 1x integer scale
			var rs := ring_tex.get_size() * float(Sprites.scale())
			draw_texture_rect(ring_tex, Rect2(fb - Vector2(rs.x / 2.0, rs.y - 2.0), rs), false, Color(0.78, 0.78, 0.6) if gs != "Autumn" else Color(0.9, 0.78, 0.55))
			continue
		draw_line(fb, fb + Vector2(fl, -fh), reed_col, 1.0)
		draw_line(fb + Vector2(2, 0), fb + Vector2(2 - fl * 0.5, -fh * 0.7), reed_col.darkened(0.15), 1.0)
		draw_line(fb + Vector2(-2, 0), fb + Vector2(-2 + fl, -fh * 0.6), reed_col.lightened(0.1), 1.0)
		if winter:
			draw_rect(Rect2(fb + Vector2(fl - 1.0, -fh - 1.0), Vector2(3, 2)), Color("f4f8ff"))
	if not winter:
		var leaf_col := Color("8a5a2a") if gs == "Autumn" else Color("6a5a30")
		for lf: Dictionary in _marsh.get("leaves", []):
			var la: float = lf["angle"]
			var ld := Vector2(cos(la), sin(la)) * 2.5
			draw_line(lf["pos"] - ld, lf["pos"] + ld, leaf_col, 2.0)
		for mw: Dictionary in _marsh.get("mist", []):  # low mist wisps over the water
			var mp: Vector2 = mw["pos"]
			var mwid: float = mw["w"]
			draw_line(mp + Vector2(-mwid * 0.5, 0), mp + Vector2(mwid * 0.3, -1), Color(0.85, 0.9, 0.88, 0.14), 3.0)
			draw_line(mp + Vector2(-mwid * 0.2, 5), mp + Vector2(mwid * 0.5, 4), Color(0.85, 0.9, 0.88, 0.1), 2.0)
	if not winter:
		for pad: Dictionary in pads:
			var pr: float = pad["r"]
			draw_circle(pad["pos"], pr, Color("4f8a45"))
			draw_circle(pad["pos"] + Vector2(1, -1), pr * 0.45, Color("6fae5a"))
		_draw_pond_scum(map)
	var reed_tex: Texture2D = null
	if not winter:
		reed_tex = Sprites.for_place("marsh_reed", str(_region.get("id", "")), _season)  # GFX-336
	for clump: Dictionary in _marsh["reeds"]:
		var at: Vector2 = clump["pos"]
		_draw_blob_shade(at + Vector2(0, 3), 18.0)
		if reed_tex != null:
			var rsz := reed_tex.get_size() * float(Sprites.scale())
			var n := clampi((clump["stalks"] as Array).size() / 3, 1, 3)
			for i in n:
				var rp := at + Vector2((float(i) - float(n - 1) / 2.0) * rsz.x * 0.7, float(i % 2) * 3.0)
				draw_texture_rect(reed_tex, Rect2(rp - Vector2(rsz.x / 2.0, rsz.y - 3.0), rsz), false, Color(0.62, 0.66, 0.5))  # dulled to the bog's palette
			continue
		for st: Dictionary in clump["stalks"]:
			var base := at + Vector2(float(st["dx"]), 0.0)
			var top := base + Vector2(float(st["dx"]) * 0.15, -float(st["h"]))
			draw_line(base, top, Color("6f7f3e") if not winter else Color("8a8a5a"), 1.0)
			draw_rect(Rect2(top + Vector2(-1, -4), Vector2(2, 5)), Color("6b4a2a"))
			if winter:
				draw_rect(Rect2(top + Vector2(-2, -5), Vector2(4, 2)), Color("f4f8ff"))


## GFX-110: the strips past the map edge show the region's own ground, darkening toward the outer edge (WU-485: no engine grey).
func _draw_margins(map: Dictionary, rid: String) -> void:
	var sc := float(Sprites.scale())
	var ground_color := Color(map.get("ground", "4d6b3c"))
	var gseason := GroundTiles.ground_season(_season, map)
	var style := str(map.get("ground_style", "grass"))
	var strips := margin_rects(map_size)
	for i in strips.size():
		var m: Rect2 = strips[i]
		var tex := GroundTiles.ground_texture(ground_color, rid + "|margin%d" % i, Vector2i(ceili(m.size.x / sc), ceili(m.size.y / sc)), false, gseason, style, [], float(map.get("scree_density", 1.0)))
		draw_texture_rect(tex, Rect2(m.position, Vector2(tex.get_size()) * sc), false)
		var bands := 8
		for b in bands:
			var a := 0.08 + 0.09 * float(b)  # rising toward the outer edge
			var f0 := float(b) / bands
			var f1 := float(b + 1) / bands
			var r: Rect2
			match i:
				0: r = Rect2(m.position.x, m.end.y - m.size.y * f1, m.size.x, m.size.y * (f1 - f0) + 1.0)  # top: outer edge is the top
				1: r = Rect2(m.position.x, m.position.y + m.size.y * f0, m.size.x, m.size.y * (f1 - f0) + 1.0)
				2: r = Rect2(m.end.x - m.size.x * f1, m.position.y, m.size.x * (f1 - f0) + 1.0, m.size.y)
				_: r = Rect2(m.position.x + m.size.x * f0, m.position.y, m.size.x * (f1 - f0) + 1.0, m.size.y)
			draw_rect(r, Color(0, 0, 0, a))


## GFX-110: draws the code-drawn edge props (Scenery.edge_props).
func _draw_edge() -> void:
	var px := float(Sprites.scale())
	var winter := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	for it: Dictionary in _edge:
		var r: Rect2 = it["rect"]
		var rng := RandomNumberGenerator.new()
		rng.seed = int(it["seed"])
		var c := r.get_center()
		match it["kind"]:
			"hedge":
				_draw_hedge_prop(it, rng, winter)
			"treeline":
				var rad := minf(r.size.x, r.size.y) * 0.5 + px * 2.0
				var leaf := Color("2c5a3a").darkened(rng.randf_range(0.0, 0.3))
				draw_rect(Rect2(c.x - px, c.y + rad * 0.4, px * 2.0, rad * 0.6), Color("4a3524"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -rad), c + Vector2(rad * 0.8, rad * 0.5), c + Vector2(-rad * 0.8, rad * 0.5)]), leaf)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -rad * 0.9), c + Vector2(rad * 0.3, rad * 0.1), c + Vector2(-rad * 0.5, rad * 0.1)]), leaf.lightened(0.2))
				if winter:
					draw_rect(Rect2(c.x - px, c.y - rad, px * 2.0, px * 2.0), Color("e8eef4"))
			"wall":
				var stone := Color("8a8478").darkened(rng.randf_range(0.0, 0.15))
				draw_rect(r, stone.darkened(0.4))
				var inner := r.grow(-px)
				draw_rect(inner, stone)
				if it["side"] < 2:
					draw_rect(Rect2(inner.position, Vector2(inner.size.x, px * 2.0)), stone.lightened(0.25))
					draw_line(Vector2(inner.position.x + inner.size.x * 0.5, inner.position.y + px * 2.0), Vector2(inner.position.x + inner.size.x * 0.5, inner.end.y), stone.darkened(0.35), px)
				else:
					draw_rect(Rect2(inner.position, Vector2(px * 2.0, inner.size.y)), stone.lightened(0.25))
					draw_line(Vector2(inner.position.x + px * 2.0, inner.position.y + inner.size.y * 0.5), Vector2(inner.end.x, inner.position.y + inner.size.y * 0.5), stone.darkened(0.35), px)
			"cliff":
				if _draw_rock_strip(r, int(it["seed"])):
					continue  # GFX-330
				_draw_rock_mass(r, int(it["seed"]), int(it["side"]), float(it.get("h", 1.0)), _rock_color(), winter)
			"reeds":
				var stalk := Color("7a8a4a").darkened(rng.randf_range(0.0, 0.3))
				for n in 3:
					var x := r.position.x + rng.randf_range(0.0, r.size.x)
					var y := r.position.y + rng.randf_range(0.0, r.size.y)
					draw_line(Vector2(x, y + px * 6.0), Vector2(x + rng.randf_range(-px, px), y - px * 4.0), stalk, px)
					if n == 0:
						draw_rect(Rect2(x - px * 0.5, y - px * 7.0, px, px * 3.0), Color("5a3a22"))


## GFX-180: one hedge prop as layered woodland: darker back blobs toward the map edge, lighter front blobs, and now and then a
## small tree, a flowering shrub or a rock at the foot. At most ~6 draw calls per blob group.
func _draw_hedge_prop(it: Dictionary, rng: RandomNumberGenerator, winter: bool) -> void:
	var px := float(Sprites.scale())
	var r: Rect2 = it["rect"]
	var side: int = it["side"]
	var seed_value: int = it["seed"]
	var decor: Dictionary = _region.get("map", {}).get("decor", {})
	var base := Color(str(decor.get("tree_color", "2e5a2a")))
	var look := Scenery.tree_look(_season, seed_value, base, "round", false)
	var leaf: Color = base.lightened(0.12) if bool(look["bare"]) else look["canopy"]
	leaf = leaf.darkened(rng.randf_range(0.0, 0.18))
	var variant := Scenery.hedge_variant(seed_value)
	var blobs := Scenery.hedge_blobs(r, seed_value, side)
	for b in blobs:
		if int(b["layer"]) == 0:
			draw_circle(b["pos"], float(b["radius"]), leaf.darkened(0.35))
	for b in blobs:
		if int(b["layer"]) == 1:
			var p: Vector2 = b["pos"]
			var rad: float = b["radius"]
			draw_circle(p + Vector2(px, px * 2.0), rad, leaf.darkened(0.5))
			draw_circle(p, rad, leaf)
			draw_circle(p + Vector2(-px * 2.0, -px * 2.0), rad * 0.5, leaf.lightened(0.22))
			if winter:
				draw_rect(Rect2(p + Vector2(-px * 3.0, -rad * 0.8), Vector2(px * 6.0, px * 2.0)), Color("e8eef4"))
	var foot: Vector2 = blobs[blobs.size() - 1]["pos"]
	match variant:
		"tree":
			_draw_tree(r.get_center() - Vector2(0, 6.0 * px) if side != 1 else r.get_center() + Vector2(0, 2.0 * px), 0.8, base, "round")
		"flower":
			var gs := GroundTiles.ground_season(_season, _region.get("map", {}))
			if gs == "Spring" or gs == "Summer":
				for n in 4:
					var o := Vector2(rng.randf_range(-8.0, 8.0), rng.randf_range(-6.0, 6.0))
					draw_rect(Rect2(foot + o, Vector2(px, px)), Color("e8a0b8") if n % 2 == 0 else Color("f4f0e6"))
		"rock":
			draw_colored_polygon(Scenery.flat_stone(foot + Vector2(0, 4.0 * px), 5.0 * px, seed_value), _rock_color())


## GFX-111: the region's rock colour (decor.rock_color).
func _rock_color() -> Color:
	return Color(String(_region.get("map", {}).get("decor", {}).get("rock_color", "8a939c")))


## GFX-111: a rock mass with a jagged silhouette facing into the map: shaded face, cracks, a lit lip along the
## top silhouette only, pebbles in front. `side` 0 top, 1 bottom, 2 left, 3 right edge (landmark cliffs use 1).
func _draw_rock_mass(r: Rect2, seed_value: int, side: int, h: float, rock: Color, snowy: bool) -> void:
	var px := float(Sprites.scale())
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var horizontal := side < 2
	var length := r.size.x if horizontal else r.size.y
	var depth := (r.size.y if horizontal else r.size.x) * h
	length += px * 3.0  # neighbours overlap a few px, so no seams show
	var u0 := (r.position.x if horizontal else r.position.y) - px * 1.5
	var local := Scenery.jagged_outline(Rect2(0, 0, length, depth), seed_value, maxi(5, int(length / 6.0)), minf(depth * 0.35, 10.0))
	var pts := PackedVector2Array()
	for p in local:
		match side:
			0: pts.append(Vector2(u0 + p.x, r.end.y - p.y))
			1: pts.append(Vector2(u0 + p.x, r.position.y + (r.size.y - depth) + p.y))
			2: pts.append(Vector2(r.end.x - p.y, u0 + p.x))
			_: pts.append(Vector2(r.position.x + (r.size.x - depth) + p.y, u0 + p.x))
	var shade := rock.darkened(0.3 + rng.randf_range(0.0, 0.1))
	draw_colored_polygon(pts, shade)
	var c := (pts[0] + pts[pts.size() - 1]) * 0.5
	for k in rng.randi_range(1, 2):
		var t := rng.randf_range(0.2, 0.8)
		var tip: Vector2 = pts[1 + int(t * (pts.size() - 3))]
		draw_line(tip, tip.lerp(c, rng.randf_range(0.5, 0.9)) + Vector2(px * 2.0, 0), shade.darkened(0.4), px)
	var rim := pts.slice(1, pts.size() - 1)
	draw_polyline(rim, rock.lightened(0.25), px * 2.0)
	if snowy:
		draw_polyline(rim, Color("e8eef4"), px * 3.0)
	for k in rng.randi_range(0, 2):
		var q: Vector2 = rim[rng.randi_range(0, rim.size() - 1)]
		var off := Vector2(0, -px * 3.0) if side == 1 else (Vector2(0, px * 3.0) if side == 0 else (Vector2(px * 3.0, 0) if side == 2 else Vector2(-px * 3.0, 0)))
		draw_rect(Rect2(q + off, Vector2(px * 2.0, px * 2.0)), rock.darkened(0.15))


## GFX-109: rock ledges (lit top, dark face, cracks), boulder clusters and snow drifts, in crisp scaled pixels.
func _draw_relief(map: Dictionary) -> void:
	if _relief.is_empty():
		return
	var px := float(Sprites.scale())
	var ground := Color(map.get("ground", "4d6b3c"))
	var rock := Color(String(map.get("decor", {}).get("rock_color", "a3adb5")))
	var gseason := GroundTiles.ground_season(_season, map)
	var winter := gseason == "Winter"
	var snow_col := Color("e8eef4")
	for it: Dictionary in _relief:
		var r: Rect2 = it["rect"]
		var rng := RandomNumberGenerator.new()
		rng.seed = int(it["seed"])
		match it["kind"]:
			"ledge":
				if str(map.get("ground_style", "")) == "scree":  # GFX-578: an alpine ledge reads as a raised step (lit top, dark face)
					_draw_rock_band(r, int(it["seed"]), rock, winter, px)
					continue
				if _draw_rock_cluster(r, int(it["seed"]), false):
					continue  # GFX-345: a few pack stones, not a flat grey bar
				_draw_rock_band(r, int(it["seed"]), rock, winter, px)
			"boulders":
				if _draw_rock_cluster(r, int(it["seed"]), false):
					continue  # GFX-334: pack stones instead of the stacked-outline blobs
				var bi := 0
				for n in rng.randi_range(3, 5):
					var rad := rng.randf_range(8.0, 16.0)
					var c := r.position + Vector2(rng.randf_range(rad, maxf(r.size.x - rad, rad)), rng.randf_range(rad, maxf(r.size.y - rad, rad)))
					var rsd := rng.randi()
					draw_colored_polygon(Scenery.shadow_blob(Vector2(c.x + 1.0, c.y + rad * 0.55), Vector2(rad * 1.0, 3.5), rsd), Color(0, 0, 0, 0.34))  # GFX-223: firmer contact shadow
					draw_colored_polygon(Scenery.flat_stone(c + Vector2(1.0, 3.0), rad, rsd), Color(0, 0, 0, 0.3))
					var body := Scenery.flat_stone(c, rad, rsd)  # GFX-166: flat irregular slate stones with a dark foot, not balls
					draw_colored_polygon(Scenery.flat_stone(c + Vector2(0, 2.0), rad, rsd), rock.darkened(0.55))
					draw_colored_polygon(body, rock.darkened(0.22))
					var lit := PackedVector2Array()
					for q in body:
						lit.append(c + (q - c) * 0.6 + Vector2(-0.12, -0.35) * rad * 0.5)
					draw_colored_polygon(lit, rock.darkened(0.05))
					var ring := body.duplicate()
					ring.append(body[0])
					draw_polyline(ring, rock.darkened(0.45), 1.0)
					var edge := PackedVector2Array()  # GFX-223: a lit top-left edge, as on the crags
					for q in body:
						if q.y <= c.y and q.x <= c.x + rad * 0.3:
							edge.append(q + Vector2(0.0, 1.0))
					if edge.size() >= 2:
						draw_polyline(edge, rock.lightened(0.28), 1.0)
					if winter:
						draw_colored_polygon(Scenery.flat_stone(c + Vector2(0, -rad * 0.25), rad * 0.55, rsd + 1), snow_col)
					bi += 1
			"drift":
				var look := Scenery.drift_look(gseason, int(it["seed"]))
				if not bool(look["show"]) or not Scenery.drift_visible(gseason, map):
					continue
				var sc: Vector2 = look["scale"]
				var dr := Rect2(r.position.x, r.end.y - r.size.y * sc.y, r.size.x * sc.x, r.size.y * sc.y)
				var dcol: Color = look["color"]
				dcol.a = float(look["alpha"])
				var stone2 := Sprites.for_place("mound", str(_region.get("id", "")), _season)
				var lumps := Scenery.drift_lumps(dr, maxi(int(look["lumps"]), 1), int(it["seed"]))
				if not winter and _draw_drift_stones(lumps, int(it["seed"])):  # GFX-377
					continue
				for lr in lumps:
					_draw_drift_mound(lr, int(it["seed"]) + int(lr.position.x), dcol, winter)


## GFX-145: a rock band: ragged top and bottom edges that taper at both ends, a lit top face over two darker strata
## split by dark crack lines, a contact shadow, and (in winter) a snow cap that follows the jagged top plus snow pockets.
func _draw_rock_band(r: Rect2, seed_value: int, rock: Color, winter: bool, px: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var n := maxi(6, int(r.size.x / 12.0))
	var steps := Scenery.ledge_steps(seed_value)
	var heights: Array = steps["heights"]
	var lit_step: Array[bool] = []
	var top: Array[Vector2] = []
	var bot: Array[Vector2] = []
	for i in n + 1:
		var t := float(i) / float(n)
		var taper := clampf(minf(t, 1.0 - t) / 0.15, 0.0, 1.0)  # 0 at the ends, 1 from 15% in
		var squeeze := (1.0 - taper) * r.size.y * 0.3
		var x := r.position.x + r.size.x * t
		var si := mini(int(t * float(heights.size())), heights.size() - 1)  # GFX-150: stepped silhouette
		var drop := r.size.y * (1.0 - float(heights[si])) * 0.7
		top.append(Vector2(x, r.position.y + squeeze + drop + rng.randf() * minf(px * 3.0, r.size.y * 0.2)))
		lit_step.append(bool(steps["rising"][si]))
		var ty := top[top.size() - 1].y
		bot.append(Vector2(x, maxf(r.end.y - squeeze - rng.randf() * minf(px * 2.0, r.size.y * 0.15), ty + maxf(r.size.y * 0.3, 4.0))))
	var face := rock.darkened(0.38)
	var shadow := PackedVector2Array()
	for b in bot:
		shadow.append(b + Vector2(0, 2.0))
	for i in range(top.size() - 1, -1, -1):
		shadow.append(top[i] + Vector2(0, 2.0))
	var body := PackedVector2Array()
	for t_pt in top:
		body.append(t_pt)
	for i in range(bot.size() - 1, -1, -1):
		body.append(bot[i])
	draw_colored_polygon(shadow, Color(0, 0, 0, 0.22))
	var gsh := PackedVector2Array()  # GFX-150: a darker blob of shadow on the ground below the ledge
	for i in bot.size():
		gsh.append(bot[i] + Vector2(0, 2.0 + 4.0 * sin(PI * float(i) / float(bot.size() - 1))))
	for i in range(bot.size() - 1, -1, -1):
		gsh.append(bot[i] + Vector2(0, 1.0))
	draw_colored_polygon(gsh, Color(0, 0, 0, 0.18))
	draw_colored_polygon(body, face)
	var fracs := [0.0, 0.3, 0.65, 1.0]
	var shades := [rock.lightened(0.12), face.lightened(0.06), face.darkened(0.15)]
	for s in 3:
		var strip := PackedVector2Array()
		for i in top.size():
			strip.append(top[i].lerp(bot[i], fracs[s]))
		for i in range(top.size() - 1, -1, -1):
			strip.append(top[i].lerp(bot[i], fracs[s + 1]))
		draw_colored_polygon(strip, shades[s])
		if s == 0:  # the lit top facet only on the rising steps
			for i in range(top.size() - 1):
				if lit_step[i] and lit_step[i + 1]:
					draw_colored_polygon(PackedVector2Array([top[i], top[i + 1], top[i + 1].lerp(bot[i + 1], 0.3), top[i].lerp(bot[i], 0.3)]), rock.lightened(0.12))
				else:
					draw_colored_polygon(PackedVector2Array([top[i], top[i + 1], top[i + 1].lerp(bot[i + 1], 0.3), top[i].lerp(bot[i], 0.3)]), face.lightened(0.04))
		if s > 0:
			var crack := PackedVector2Array()
			for i in top.size():
				crack.append(top[i].lerp(bot[i], fracs[s]) + Vector2(0, rng.randf_range(-0.8, 0.8)))
			draw_polyline(crack, face.darkened(0.3), 1.0)
	for c in rng.randi_range(1, 2):  # vertical cracks
		var i := rng.randi_range(1, maxi(top.size() - 2, 1))
		draw_line(top[i].lerp(bot[i], 0.2), top[i].lerp(bot[i], 0.8) + Vector2(px, 0), face.darkened(0.5), 1.0)
	var lit_edge := PackedVector2Array()  # GFX-166: a lit top edge along the whole step, loose stones at the foot
	for t_pt in top:
		lit_edge.append(t_pt + Vector2(0, 0.5))
	draw_polyline(lit_edge, rock.lightened(0.3), 1.5)
	for fs: Dictionary in Scenery.ledge_foot_stones(r.position.x + r.size.x * 0.1, r.end.x - r.size.x * 0.1, r.end.y, seed_value):
		var fp: Vector2 = fs["pos"]
		var fr := float(fs["radius"])
		draw_colored_polygon(Scenery.flat_stone(fp + Vector2(0, 1.0), fr, int(fs["seed"])), face.darkened(0.4))
		draw_colored_polygon(Scenery.flat_stone(fp, fr, int(fs["seed"])), rock.darkened(0.12))
	if winter:
		var cap := PackedVector2Array()
		for t_pt in top:
			cap.append(t_pt + Vector2(0, -1.0))
		for i in range(top.size() - 1, -1, -1):
			cap.append(top[i] + Vector2(0, 2.5 + rng.randf() * 1.5))
		draw_colored_polygon(cap, Color("e8eef4"))
		for k in rng.randi_range(1, 3):
			var i2 := rng.randi_range(1, maxi(top.size() - 2, 1))
			var pc := top[i2].lerp(bot[i2], rng.randf_range(0.4, 0.7))
			draw_colored_polygon(Scenery.rock_polygon(pc, rng.randf_range(3.0, 5.0), rng.randi()), Color("e8eef4"))


## GFX-492: moss and leaf-litter patches on a litter forest floor (soft wash, flecks; under the decor, clear of paths and places).
func _draw_floor_patches(map: Dictionary) -> void:
	if int(map.get("decor", {}).get("floor_patches", 0)) <= 0:
		return
	var keep: Array[Rect2] = []
	for pr in map.get("paths", []):
		keep.append(Rect2(float(pr[0]), float(pr[1]), float(pr[2]), float(pr[3])).grow(10.0))
	for p: Dictionary in _region.get("places", []) + _region.get("abodes", []):
		var pos: Array = p.get("pos", [0, 0])
		var sz: Array = p.get("size", [64, 64])
		var psize := Vector2(float(sz[0]), float(sz[1]))
		keep.append(Rect2(Vector2(float(pos[0]), float(pos[1])) - psize / 2.0, psize).grow(12.0))
	var winter := GroundTiles.ground_season(_season, map) == "Winter"
	for pt: Dictionary in Scenery.floor_patches(_region, keep):
		var c: Vector2 = pt["center"]
		var radii := Vector2(float(pt["rx"]), float(pt["ry"]))
		var moss: bool = pt["kind"] == "moss"
		var tone := Color("4f7a3e") if moss else Color("8a6a3a")
		if winter:
			tone = tone.darkened(0.25)
		draw_colored_polygon(Scenery.shadow_blob(c, radii, int(pt["seed"])), Color(tone, 0.16 if winter else 0.26))
		draw_colored_polygon(Scenery.shadow_blob(c, radii * 0.6, int(pt["seed"]) + 1), Color(tone.lightened(0.08), 0.16 if winter else 0.22))
		var rng := RandomNumberGenerator.new()
		rng.seed = int(pt["seed"])
		for i in 16:
			var q := (c + Vector2(rng.randf_range(-radii.x, radii.x), rng.randf_range(-radii.y, radii.y)) * 0.7).floor()
			if moss:
				draw_rect(Rect2(q, Vector2(2, 1)), tone.lightened(0.3), true)
			else:
				draw_rect(Rect2(q, Vector2(3, 2)), tone.lightened(0.12 + 0.1 * float(i % 3)), true)


## GFX-145: sparse pebble clusters and faint lighter slope bands on a scree map (under the decor, clear of paths and places).
func _draw_scree_detail(map: Dictionary) -> void:
	if str(map.get("ground_style", "")) != "scree":
		return
	var rock := Color(String(map.get("decor", {}).get("rock_color", "a3adb5")))
	var keep: Array[Rect2] = []
	for pr in map.get("paths", []):
		keep.append(Rect2(float(pr[0]), float(pr[1]), float(pr[2]), float(pr[3])).grow(6.0))
	for p: Dictionary in _region.get("places", []) + _region.get("abodes", []):
		var pos: Array = p.get("pos", [0, 0])
		var sz: Array = p.get("size", [64, 64])
		var psize := Vector2(float(sz[0]), float(sz[1]))
		keep.append(Rect2(Vector2(float(pos[0]), float(pos[1])) - psize / 2.0, psize).grow(8.0))
	_draw_ridge_turf(map, keep)  # GFX-220: olive alpine turf under the patches, denser by the road
	var patch_col := {"lichen": Color("7d8a6c"), "rust": Color("8c6a52"), "shale": Color("565e68")}
	for pt: Dictionary in Scenery.ridge_patches(_region, keep):  # GFX-159: lichen clumps and shale plates (GFX-150 patches)
		_draw_ridge_patch(pt, patch_col[pt["kind"]])
	for b: Dictionary in Scenery.scree_bands(_region):
		var br: Rect2 = b["rect"]
		var skip := false
		for k in keep:
			if k.intersects(br):
				skip = true
				break
		if not skip:
			draw_colored_polygon(Scenery.ragged_outline(br, int(b["seed"]), 24.0, 8.0), Color(rock.lightened(0.2), 0.07))
	for c: Dictionary in Scenery.scree_clusters(_region, keep):  # GFX-159: 2-3 px stones, lit top row, dark foot, no near-white
		var rng := RandomNumberGenerator.new()
		rng.seed = int(c["seed"])
		for i in int(c["count"]):
			var q: Vector2 = ((c["center"] as Vector2) + Vector2(rng.randf_range(-9.0, 9.0), rng.randf_range(-6.0, 6.0))).floor()
			var sw := float(rng.randi_range(2, 3))
			var tone := rock.darkened(rng.randf_range(0.05, 0.3))
			draw_rect(Rect2(q + Vector2(0, sw - 1.0), Vector2(sw, 1.0)), tone.darkened(0.45))
			draw_rect(Rect2(q, Vector2(sw, sw - 1.0)), tone)
			draw_rect(Rect2(q, Vector2(sw, 1.0)), tone.lightened(0.18))


## GFX-179: a fan of grey scree below each crag, rock ledge and boulder cluster (lighter at the tip) with a short contact
## shadow at the foot; snow-covered in winter. Drawn under the rocks.
func _draw_outcrop_scree(map: Dictionary) -> void:
	if str(map.get("ground_style", "")) != "scree":
		return
	var anchors: Array[Rect2] = []
	for it: Dictionary in _crags:
		if it["kind"] == "crag":
			anchors.append(it["rect"])
	for it: Dictionary in _relief:
		if it["kind"] == "ledge" or it["kind"] == "boulders":
			anchors.append(it["rect"])
	if anchors.is_empty():
		return
	var rock := Color(String(map.get("decor", {}).get("rock_color", "a3adb5")))
	var winter := GroundTiles.ground_season(_season, map) == "Winter"
	for fan: Dictionary in Scenery.outcrop_fans(GameState.current_region, anchors):
		var length := float(fan["length"])
		var o: Vector2 = fan["origin"]
		for pb: Vector3 in Scenery.fan_pebbles(fan):
			var tip := clampf((pb.y - o.y) / maxf(length, 1.0), 0.0, 1.0)
			var tone := rock.darkened(0.25 - 0.3 * tip)
			if winter:
				tone = tone.lerp(Color("e8eef4"), 0.75)
			var q := Vector2(pb.x, pb.y).floor()
			draw_rect(Rect2(q, Vector2(pb.z, maxf(pb.z - 1.0, 1.0))), tone)
		var foot := Scenery.shadow_blob(Vector2(o.x, o.y + 1.0), Vector2(float(fan["spread"]) * 0.7, 4.0), int(fan["seed"]))
		draw_colored_polygon(foot, Color(0, 0, 0, 0.2))


## GFX-220: muted olive turf patches (ragged ovals, a darker foot edge and a few blades) baked into the ground pass.
func _draw_ridge_turf(map: Dictionary, keep: Array[Rect2]) -> void:
	if not map.has("turf"):
		return
	if GroundTiles.ground_season(_season, map) == "Winter":
		return  # the snow covers the turf
	var turf := Color(String(map["turf"]))
	for t: Dictionary in Scenery.ridge_turf(_region, keep):
		var c: Vector2 = t["center"]
		var r := Rect2(c - Vector2(float(t["rx"]), float(t["ry"])), Vector2(float(t["rx"]), float(t["ry"])) * 2.0)
		var tone := turf.lightened(0.08) if bool(t["near"]) else turf
		# GFX-377: no hard-edged oval stain: a faint wash fading into the slate, a ring of sparse blades and lichen flecks
		draw_colored_polygon(Scenery.shadow_blob(c, Vector2(float(t["rx"]), float(t["ry"])) * 0.8, int(t["seed"]) + 1), Color(tone, 0.1))
		var rng := RandomNumberGenerator.new()
		rng.seed = int(t["seed"])
		for i in 12:
			var q := (c + Vector2(rng.randf_range(-r.size.x, r.size.x), rng.randf_range(-r.size.y, r.size.y)) * 0.42).floor()
			if i % 4 == 3:  # a lichen fleck
				draw_rect(Rect2(q, Vector2(2, 1)), Color("8f9a78", 0.7))
			else:  # a grass blade pair
				draw_rect(Rect2(q, Vector2(1, 2)), tone.lightened(0.22))
				draw_rect(Rect2(q + Vector2(2, 1), Vector2(1, 2)), tone.lightened(0.12))


## GFX-159: a ridge patch: lichen = clumps of small greenish spots, rust = soft smudge, shale = angular dark plates with a lit edge.
func _draw_ridge_patch(pt: Dictionary, col: Color) -> void:
	var pc: Vector2 = pt["center"]
	var rx := float(pt["rx"])
	var ry := float(pt["ry"])
	var rng := RandomNumberGenerator.new()
	rng.seed = int(pt["seed"])
	match String(pt["kind"]):
		"lichen":
			for clump in rng.randi_range(3, 5):
				var cc := pc + Vector2(rng.randf_range(-rx, rx), rng.randf_range(-ry, ry)) * 0.7
				for k in rng.randi_range(6, 11):
					var q := (cc + Vector2(rng.randf_range(-10.0, 10.0), rng.randf_range(-6.0, 6.0))).floor()
					var sz := float(rng.randi_range(1, 2))
					draw_rect(Rect2(q, Vector2(sz + 1.0, sz)), Color(col.lightened(0.1) if k % 3 == 0 else col, 0.75))
		"shale":
			for plate in rng.randi_range(3, 5):
				var cc := pc + Vector2(rng.randf_range(-rx, rx), rng.randf_range(-ry, ry)) * 0.6
				var w := rng.randf_range(14.0, 28.0)
				var h := rng.randf_range(6.0, 11.0)
				var poly := PackedVector2Array([cc + Vector2(-w * 0.5, h * 0.3), cc + Vector2(-w * 0.3, -h * 0.5), cc + Vector2(w * 0.4, -h * 0.4), cc + Vector2(w * 0.5, h * 0.2), cc + Vector2(w * 0.1, h * 0.5)])
				draw_colored_polygon(poly, Color(col.darkened(0.1), 0.6))
				draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2]]), Color(col.lightened(0.35), 0.7), 1.0)
		_:  # GFX-164: rust = 3-6 small irregular reddish-brown spots, never a soft rect
			for spot in rng.randi_range(3, 6):
				var cc := pc + Vector2(rng.randf_range(-rx, rx), rng.randf_range(-ry, ry)) * 0.7
				var sr := rng.randf_range(2.0, 4.5)
				draw_colored_polygon(Scenery.rock_polygon(cc, sr, rng.randi()), Color(col, 0.85))
				draw_rect(Rect2(cc + Vector2(-sr * 0.4, -sr * 0.8), Vector2(sr * 0.8, 1.0)), Color(col.lightened(0.2), 0.8))


## GFX-519: "frost" gather places sit on frozen grey rock with a pale frost rim, so the ice reads as high cold ground
## (not a pond on green grass) in every season. Draw-only, under the place art.
func _draw_frost_ledge_ground() -> void:
	var winter := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	for place: Dictionary in _region.get("places", []):
		if String(place.get("type", "")) != "gather" or String(place.get("look", "")) != "frost":
			continue
		var sz := _vec(place.get("size", [100, 70]))
		var c := _vec(place["pos"])
		var seed_value := int(c.x) * 13 + int(c.y) * 7
		var rim := Scenery.rock_polygon(c, maxf(sz.x, sz.y) * 0.56, seed_value)  # GFX-563: a tight rim, not a pale halo
		draw_colored_polygon(rim, Color(0.30, 0.36, 0.42, 0.95))
		var stone := Scenery.rock_polygon(c + Vector2(0, -2), maxf(sz.x, sz.y) * 0.5, seed_value + 5)
		draw_colored_polygon(stone, Color(0.62, 0.68, 0.74, 1.0) if not winter else Color(0.78, 0.84, 0.9, 1.0))
		draw_colored_polygon(Scenery.rock_polygon(c + Vector2(0, -5), maxf(sz.x, sz.y) * 0.36, seed_value + 9), Color(0.74, 0.8, 0.86, 1.0))
		for cr: Array in [[-34.0, 6.0, 12.0, 6.0], [32.0, 10.0, 10.0, 5.0], [-18.0, -22.0, 9.0, 4.5], [26.0, -20.0, 11.0, 5.5]]:  # ice crystals at the rim
			var b := c + Vector2(float(cr[0]), float(cr[1]))
			var hh: float = cr[2]
			var ww: float = cr[3]
			draw_colored_polygon(PackedVector2Array([b + Vector2(-ww, 0), b + Vector2(0, -hh * 1.8), b + Vector2(ww, 0)]), Color("bfe8f5"))
			draw_colored_polygon(PackedVector2Array([b + Vector2(0, -hh * 1.8), b + Vector2(ww, 0), b + Vector2(0, 0)]), Color("8fcde6"))
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		for k in 7:
			var cc := c + Vector2(rng.randf_range(-sz.x, sz.x), rng.randf_range(-sz.y, sz.y)) * 0.6
			draw_colored_polygon(Scenery.rock_polygon(cc, rng.randf_range(3.0, 6.0), rng.randi()), Color(0.55, 0.6, 0.66, 0.8))


## GFX-147/GFX-160: "terrace" gather places as wide flat hillside bands: soil toned from the region ground, ends fading into the
## slope, short crop tufts in 2-3 staggered rows (every 3rd in the place colour), snow on the band tops in winter. No dark rim.
func _draw_terrace_places() -> void:
	var snowy := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	var ground := Color(String(_region.get("map", {}).get("ground", "4d6b3c")))
	for place: Dictionary in _region.get("places", []):
		if String(place.get("type", "")) != "gather" or String(place.get("look", "")) != "terrace":
			continue
		var sz := _vec(place.get("size", [130, 80]))
		var r := Rect2(_vec(place["pos"]) - sz / 2.0, sz)
		var tint := Color(String(place.get("color", "9aa8d0")))
		var seed_value := int(r.position.x) * 31 + int(r.position.y) * 17
		var bands := Scenery.terrace_bands(r, seed_value)
		var plant := Scenery.crop_color(String(GroundTiles.ground_season(_season, _region.get("map", {}))))
		var variant := Scenery.terrace_variant(String(place.get("display_name", "")))
		var plant_cols := Scenery.terrace_plant_colors(variant, plant, tint)
		var rid := str(_region.get("id", ""))
		var tuft := Sprites.for_place("decor_flower", rid, _season) if variant != "scorched" and not snowy else null
		for i in bands.size():
			var poly := bands[i]
			var earth := Scenery.terrace_earth(ground, i, snowy)
			if snowy and variant == "orchid":  # GFX-366: a snow-capped ledge: the band is frozen earth under a snow blanket
				earth = earth.lerp(Color(0.86, 0.89, 0.94), 0.55)
			var season_name := String(GroundTiles.ground_season(_season, _region.get("map", {})))
			if variant == "orchid":  # GFX-430: flat per-season beds with a dark riser line, so they read as stepped fields
				earth = Scenery.orchid_bed_color(season_name, i)
			if variant == "scorched" and i == 1:  # GFX-173: one scorched step
				earth = earth.darkened(0.35)
			var left: float = poly[0].x
			var right: float = poly[poly.size() / 2 - 1].x
			var colors := PackedColorArray()
			for q in poly:
				colors.append(Color(earth, maxf(Scenery.terrace_end_alpha(q.x, left, right), 0.92) if variant == "orchid" else Scenery.terrace_end_alpha(q.x, left, right)))  # GFX-430: orchid beds stay solid to their ends
			draw_polygon(poly, colors)
			var half := poly.size() / 2
			# a slightly darker earth lip under the band (earth tone, not a dark outline)
			var lip := PackedVector2Array()
			var lip_cols := PackedColorArray()
			for q in range(half, poly.size()):
				lip.append(poly[q] + Vector2(0, -2.0))
				lip_cols.append(Color(earth.darkened(0.35), 0.85 * Scenery.terrace_end_alpha(poly[q].x, left, right)))
			draw_polyline_colors(lip, lip_cols, 4.0)  # GFX-167: the riser under each band's lit top
			if variant == "orchid":  # GFX-430: a solid dark riser line along the bed's lower edge, full strength
				var riser := PackedVector2Array()
				for q in range(half, poly.size()):
					riser.append(poly[q] + Vector2(0, -1.0))
				riser.reverse()
				draw_polyline(riser, Scenery.orchid_riser_color(season_name), 2.0)
			for ls: Dictionary in ([] if variant == "orchid" else PlaceArt.ledge_stones(poly, seed_value + i * 53, rid, _season)):  # GFX-430: orchid beds have the dark riser line instead of boulders  # GFX-357: small irregular pack stones along the riser
				var lt: Texture2D = ls["tex"]
				var lr: Rect2 = ls["rect"]
				draw_texture_rect(lt, lr, false)
			for crop: Dictionary in Scenery.terrace_crops(poly, seed_value + i * 101):
				var p: Vector2 = crop["pos"]
				if variant == "orchid" and snowy:  # GFX-366: dormant orchid tufts: dry brown stalks with a snow dot, tinted ones only
					if bool(crop["tinted"]):
						draw_rect(Rect2(p.x, p.y - 3.0, 1.0, 4.0), Color("6e5a3c"))
						draw_rect(Rect2(p.x + 2.0, p.y - 2.0, 1.0, 3.0), Color("8a7650"))
						draw_rect(Rect2(p.x - 1.0, p.y - 4.0, 3.0, 1.0), Color("f2f6fa"))
					continue
				if variant == "orchid":  # GFX-310: buds, bloom, dry stalks, bare beds by season
					var stage := Scenery.orchid_stage(String(GroundTiles.ground_season(_season, _region.get("map", {}))))
					for px: Dictionary in Scenery.orchid_crop_rects(p, bool(crop["tinted"]), stage, plant):
						draw_rect(px["rect"], px["color"])
					continue
				if snowy:  # GFX-166: only the tinted tufts show through the snow, as small buried humps
					if bool(crop["tinted"]):
						draw_rect(Rect2(p.x, p.y - 1.0, 3.0, 2.0), Color("e9f1f8"))
				elif tuft != null and bool(crop["tinted"]):  # GFX-337: a pack flower/herb tuft instead of the dotted crop
					var tsz := tuft.get_size() * float(Sprites.scale())
					draw_texture_rect(tuft, Rect2(p + Vector2(-tsz.x / 2.0, 2.0 - tsz.y), tsz), false)
				elif tuft != null:
					pass
				else:
					var col: Color = plant_cols[0] if bool(crop["tinted"]) else plant_cols[1]
					if variant == "scorched" and i != 1:
						col = tint.lerp(plant, 0.25) if bool(crop["tinted"]) else plant.darkened(0.1)
					draw_rect(Rect2(p.x, p.y - 2.0, 2.0, 3.0), col)
					draw_rect(Rect2(p.x + 2.0, p.y - 3.0, 2.0, 3.0), col.lightened(0.25 if variant != "scorched" else 0.1))
					if variant == "orchid":  # a violet heart in each bloom
						draw_rect(Rect2(p.x + 2.0, p.y - 3.0, 1.0, 1.0), Color("a678d8"))
			if not snowy:  # GFX-166: a lit top edge on each band so the steps read on a dark slope
				var lit_cols := PackedColorArray()
				var lit_top := poly.slice(0, half)
				for q in lit_top:
					lit_cols.append(Color(earth.lightened(0.3), 0.8 * Scenery.terrace_end_alpha(q.x, left, right)))
				draw_polyline_colors(lit_top, lit_cols, 1.5)
			if snowy:
				var top_cols := PackedColorArray()
				var top := poly.slice(0, half)
				for q in top:
					top_cols.append(Color(0.95, 0.98, 1.0, 0.9 * Scenery.terrace_end_alpha(q.x, left, right)))
				draw_polyline_colors(top, top_cols, 2.0)
		if variant == "scorched" and bands.size() > 1:  # GFX-173: a lightning split through the steps
			var b0 := bands[0]
			var bl := bands[bands.size() - 1]
			var split := Scenery.lightning_split(b0[b0.size() / 4], bl[bl.size() - 1 - bl.size() / 4], seed_value)
			draw_polyline(split, Color("1c1a18"), 3.0)
			draw_polyline(split, Color("f2e48a") if not snowy else Color("dfe8f0"), 1.0)
			draw_polyline(split, Color(0.08, 0.07, 0.06, 0.35), 9.0)  # GFX-376: a scorched streak round the split
			RidgeArt.split_rock(self, Vector2(r.end.x - sz.x * 0.12, r.end.y - 4.0), snowy)
		elif variant == "orchid" and (_season == "Spring" or _season == "Summer"):  # a wisp of mist over the lower steps (GFX-426: not in Autumn/Winter, it read as grey smears)
			var mrng := RandomNumberGenerator.new()
			mrng.seed = seed_value
			for k in 4:
				var mc := Vector2(r.position.x + sz.x * (0.2 + 0.2 * float(k)) + mrng.randf_range(-6.0, 6.0), r.end.y - sz.y * 0.3 + mrng.randf_range(-6.0, 6.0))
				draw_circle(mc, mrng.randf_range(8.0, 13.0), Color(0.92, 0.95, 1.0, 0.16))


## GFX-068: the paved court of each sect hall and the mountain gate (no collision; drawn under the places).
func _draw_sect_courts() -> void:
	var snowy := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	for place: Dictionary in _region.get("places", []):
		if SectCourt.is_sect_hall(place):
			var hall := Rect2(_vec(place["pos"]) - _vec(place.get("size", [64, 64])) / 2.0, _vec(place.get("size", [64, 64])))
			var court := SectCourt.court_rect(place, _region)
			SectCourt.draw_court(self, hall, court, snowy, SectCourt.court_style(place), Sprites.first(["path_" + String(_region.get("id", "")), "path"]))
			if SectCourt.court_style(place) == "planks":  # GFX-148: a short jetty toward the nearest pool
				var pool_rects: Array[Rect2] = []
				for pool: Dictionary in _marsh.get("pools", []):
					pool_rects.append(pool["rect"])
				for board: Rect2 in Scenery.platform_jetty(court, pool_rects):
					draw_rect(board, Color("6e5636") if not snowy else Color("c9d3da"))
					draw_rect(board, Color("2b2118"), false, 1.0)
			var high: Variant = _region.get("map", {}).get("high", null)
			if high is Dictionary and bool(high.get("rail", false)):
				SectCourt.draw_rail(self, court, snowy)
	var g := SectCourt.gate(_region)
	if not g.is_empty():
		SectCourt.draw_gate(self, g, ThemeDB.fallback_font)


## Tiles `tile` at the sprite scale over `area`, clipping the last row and column (GFX-006).
func _draw_tiled(tile: Texture2D, area: Rect2) -> void:
	var step := tile.get_size() * float(Sprites.scale())
	if step.x <= 0.0 or step.y <= 0.0:
		return
	var y := area.position.y
	while y < area.end.y:
		var h := minf(step.y, area.end.y - y)
		var x := area.position.x
		while x < area.end.x:
			var w := minf(step.x, area.end.x - x)
			var src := Rect2(Vector2.ZERO, Vector2(w / step.x * tile.get_width(), h / step.y * tile.get_height()))
			draw_texture_rect_region(tile, Rect2(x, y, w, h), src)
			x += step.x
		y += step.y


## GFX-079: stone steps down a slope (walkable): pale treads with a dark riser line under each, side kerbs.
func _draw_steps(r: Rect2) -> void:
	# GFX-151: 5-8 deep treads, a lit front edge and a shadow under each, widening toward the bottom, no side rails.
	var winter := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
	var treads := SectCourt.stair_treads(r)
	draw_rect(r.grow(2.0), Color("5f686e"))
	for i in treads.size():
		var t: Dictionary = treads[i]
		var tr: Rect2 = t["rect"]
		draw_rect(tr, Color("b4bcc0") if i % 2 == 0 else Color("a9b2b6"))
		draw_rect(t["tread"], Color("dde3e6"))
		draw_rect(t["shadow"], Color("6f787e"))
		if winter:
			draw_rect(Rect2(tr.position.x, tr.position.y + 2.0, tr.size.x, 2.0), Color(0.95, 0.98, 1.0, 0.8))
	# GFX-113: stone lanterns on both sides, every other tread, in a high (map.high) region.
	if _region.get("map", {}).get("high", null) is Dictionary:
		var ly := r.position.y + 10.0
		while ly < r.end.y - 6.0:
			for lx in [r.position.x - 14.0, r.end.x + 14.0]:
				draw_rect(Rect2(lx - 5.0, ly + 8.0, 10.0, 4.0), Color("5f686e"))
				draw_rect(Rect2(lx - 3.0, ly - 1.0, 6.0, 9.0), Color("8d959b"))
				draw_rect(Rect2(lx - 6.0, ly - 8.0, 12.0, 7.0), Color("b4bcc0"))
				draw_rect(Rect2(lx - 3.0, ly - 6.0, 6.0, 3.0), Color("f2c75c"))
			ly += 56.0


## GFX-473: a raised plateau. `r` is the whole landmark: the top is lightened ground, the bottom `face_h` px a cliff face tiled from
## the pack's TilesetRelief wall (lip, repeated body, foot; never stretched), a soft shadow below it and a stair gap at each `stairs_x`.
func _draw_terrace(lm: Dictionary, r: Rect2) -> void:
	var face_h := float(lm.get("face_h", 32))
	var top := Rect2(r.position, Vector2(r.size.x, r.size.y - face_h))
	var snowy := Scenery.is_snowy(_season) and not bool(_region.get("map", {}).get("no_snow", false))
	_draw_terrace_top(top, snowy, bool(lm.get("court", false)))
	if bool(lm.get("paved", false)) and not bool(lm.get("court", false)):
		_draw_court_floor(top.grow_individual(-7.0, 0.0, -7.0, 0.0), snowy, [])  # GFX-563: a plain stone court (no thunder marks), inside the slope shading
	_draw_court_props(lm, snowy)  # GFX-572: after the floor, so a paved terrace does not pave over its props
	draw_rect(Rect2(top.position.x, top.end.y - 2.0, top.size.x, 2.0), Color(1, 1, 1, 0.55))  # the bright front lip, over the face's top edge
	_draw_cliff_face(Rect2(r.position.x, top.end.y, r.size.x, face_h), snowy)
	for sx: Variant in lm.get("stairs_x", []):
		var gap := Rect2(r.position.x + float(sx) - 24.0, top.end.y - 4.0, 48.0, face_h + 14.0)
		_draw_steps(gap)


## GFX-572: a terrace's `court_props` (weapon racks, practice posts, banner poles, a toppled stele, weeds) drawn in code, feet on the flags.
func _draw_court_props(lm: Dictionary, snowy: bool) -> void:
	var rid := str(_region.get("id", ""))
	for cp: Dictionary in Scenery.court_props(lm):
		var f: Vector2 = cp["foot"]
		match String(cp["kind"]):
			"weapon_rack":
				PlaceArt.ellipse(self, f + Vector2(0, -3), Vector2(16, 3), Color(0, 0, 0, 0.22))
				_draw_generated_prop("weapon_rack", Rect2(f - Vector2(20, 36), Vector2(40, 38)))
			"practice_post":
				PlaceArt.ellipse(self, f + Vector2(0, -3), Vector2(11, 3), Color(0, 0, 0, 0.22))
				_draw_generated_prop("practice_post", Rect2(f - Vector2(12, 40), Vector2(24, 42)))
			"banner_pole":
				PlaceArt.ellipse(self, f, Vector2(7, 2.5), Color(0, 0, 0, 0.25))
				draw_rect(Rect2(f.x - 4.0, f.y - 3.0, 8.0, 3.0), Color("6f787e"))
				draw_rect(Rect2(f.x - 1.0, f.y - 58.0, 2.0, 56.0), Color("4a3524"))
				draw_rect(Rect2(f.x - 1.0, f.y - 59.0, 2.0, 2.0), Color("c9b27c"))
				# a faded, frayed sect banner hanging from the crossbar
				draw_rect(Rect2(f.x - 7.0, f.y - 55.0, 14.0, 2.0), Color("4a3524"))
				draw_rect(Rect2(f.x - 6.0, f.y - 53.0, 12.0, 20.0), Color("7d4a45"))
				draw_rect(Rect2(f.x - 6.0, f.y - 53.0, 2.0, 20.0), Color("8e5a52"))
				draw_rect(Rect2(f.x - 1.0, f.y - 46.0, 3.0, 5.0), Color("c9b27c"))
				draw_colored_polygon(PackedVector2Array([Vector2(f.x - 6.0, f.y - 33.0), Vector2(f.x - 3.0, f.y - 29.0), Vector2(f.x, f.y - 33.0), Vector2(f.x + 3.0, f.y - 30.0), Vector2(f.x + 6.0, f.y - 33.0)]), Color("7d4a45"))
			"fallen_stele":
				PlaceArt.ellipse(self, f + Vector2(0, -2), Vector2(24, 5), Color(0, 0, 0, 0.3))
				var slab := Color("8a8f94") if not snowy else Color("9aa3ab")
				draw_colored_polygon(PackedVector2Array([Vector2(f.x - 26.0, f.y - 8.0), Vector2(f.x + 22.0, f.y - 16.0), Vector2(f.x + 26.0, f.y - 6.0), Vector2(f.x - 22.0, f.y + 1.0)]), slab.darkened(0.25))
				draw_colored_polygon(PackedVector2Array([Vector2(f.x - 26.0, f.y - 8.0), Vector2(f.x + 22.0, f.y - 16.0), Vector2(f.x + 23.0, f.y - 12.0), Vector2(f.x - 25.0, f.y - 4.0)]), slab.lightened(0.1))
				for i in 4:  # worn carved characters
					draw_rect(Rect2(f.x - 16.0 + float(i) * 9.0, f.y - 10.0 + float(i) * -1.5, 4.0, 3.0), slab.darkened(0.4))
				draw_line(Vector2(f.x + 2.0, f.y - 14.0), Vector2(f.x - 2.0, f.y - 2.0), Color("2b2d33"), 2.0)  # the crack
				draw_rect(Rect2(f.x + 22.0, f.y - 5.0, 8.0, 5.0), slab.darkened(0.3))  # the broken-off chip
			"weeds":
				var tex := Sprites.for_place("decor_grass", rid, _season)
				if tex != null:
					var px := tex.get_size() * float(Sprites.scale())
					draw_texture_rect(tex, Rect2(f - Vector2(px.x / 2.0, px.y), px), false, Color(0.82, 0.86, 0.6))
				else:
					draw_line(f, f + Vector2(-3, -7), Color("7f8a56"), 2.0)
					draw_line(f, f + Vector2(3, -6), Color("7f8a56"), 2.0)


## GFX-489: a `court: true` terrace top: worn gappy stone flags, lightning scorch streaks and one split, blackened stone;
## a winter dusting of snow lies over the flags.
func _draw_court_marks(top: Rect2, snowy: bool) -> void:
	var marks := Scenery.court_marks(top, _terrace_gaps(), hash(str(_region.get("id", "")) + "|court"))
	var flag := Color("a8aeb4") if not snowy else Color("7d8a9b")  # GFX-491: cooler and darker in Winter so the flags read on pale snow
	var paved := _draw_court_floor(top, snowy, marks["flags"])  # GFX-560: a continuous pack stone floor; the old loose flags are the fallback
	for f: Dictionary in ([] if paved else marks["flags"]):
		var fr: Rect2 = f["rect"]
		draw_rect(fr, Scenery.terrace_flag_shade(flag, int(f["seed"])))
		draw_rect(Rect2(fr.position.x, fr.end.y - 2.0, fr.size.x, 2.0), Color(0.1, 0.12, 0.16, 0.35))  # joint shadow
		draw_rect(Rect2(fr.position.x, fr.position.y, fr.size.x, 1.0), Color(1, 1, 1, 0.3))
	for sc: Dictionary in marks["scorches"]:
		var c: Vector2 = sc["pos"]
		PlaceArt.ellipse(self, c, Vector2(11, 6), Color(0.07, 0.07, 0.09, 0.55))
		for tip: Vector2 in sc["rays"]:
			draw_line(c, tip, Color(0.05, 0.05, 0.07, 0.7), 2.0)
			draw_line(c + (tip - c) * 0.5, tip + (tip - c) * 0.4, Color(0.05, 0.05, 0.07, 0.45), 1.0)
		PlaceArt.ellipse(self, c, Vector2(5, 3), Color(0.02, 0.02, 0.03, 0.8))
	var sp: Rect2 = marks["split"]
	draw_rect(sp, Color("2b2d33"))
	draw_rect(Rect2(sp.position.x, sp.position.y, sp.size.x, 2.0), Color("4a4d55"))
	draw_polyline(PackedVector2Array([Vector2(sp.position.x + 14.0, sp.position.y), Vector2(sp.position.x + 11.0, sp.position.y + 9.0), Vector2(sp.position.x + 17.0, sp.position.y + 14.0), Vector2(sp.position.x + 13.0, sp.end.y)]), Color("0b0b0e"), 2.0)
	if snowy and not paved:
		for f: Dictionary in marks["flags"]:
			var fr2: Rect2 = f["rect"]
			draw_rect(Rect2(fr2.position.x + 3.0, fr2.position.y + 2.0, fr2.size.x * 0.5, 3.0), Color(0.95, 0.97, 1.0, 0.3))


## GFX-560: tiles the pack's paving over a court terrace top, edge to edge (integer scale, no gaps); the old flag rects, where the
## seed marked one, get the cracked variant so the thunder-worn look stays. False (nothing drawn) when the sprites are unmapped.
func _draw_court_floor(top: Rect2, snowy: bool, flags: Array) -> bool:
	var plain := Sprites.first(["floor_stone"])
	if plain == null:
		return false
	var cracked := Sprites.first(["floor_stone_cracked"])
	var tint := Color(0.72, 0.76, 0.86) if not snowy else Color(0.62, 0.68, 0.8)  # the pack's warm sand, cooled to ridge stone
	var step := plain.get_size() * float(Sprites.scale())
	var y := top.position.y
	while y < top.end.y:
		var h := minf(step.y, top.end.y - y)
		var x := top.position.x
		while x < top.end.x:
			var w := minf(step.x, top.end.x - x)
			var cell := Rect2(x, y, w, h)
			var tex := plain
			if cracked != null:
				for f: Dictionary in flags:
					if (f["rect"] as Rect2).intersects(cell.grow(-2.0)) and int(f["seed"]) % 3 == 0:
						tex = cracked
						break
			draw_texture_rect_region(tex, cell, Rect2(0, 0, w / step.x * tex.get_width(), h / step.y * tex.get_height()), tint)
			x += step.x
		y += step.y
	return true


## GFX-489: `map.high.cliff_bands`: short cliff faces that give open ground a level change.
func _draw_cliff_bands(snowy: bool) -> void:
	for r: Rect2 in Scenery.cliff_band_rects(_region):
		_draw_cliff_face(r, snowy)


## GFX-489: a pack cliff face (lit lip, banded body, dark foot, snow edge in winter) with the soft shadow strip under it;
## shared by terraces and `map.high.cliff_bands`.
func _draw_cliff_face(face: Rect2, snowy: bool) -> void:
	var face_h := face.size.y
	var tex := Sprites.for_place("cliff_block", str(_region.get("id", "")), _season)
	if tex == null:
		draw_rect(face, Color("6e7078"))
	else:
		var tw := tex.get_size().x
		var lip := 8.0
		var foot := 8.0
		var body := maxf(face_h - lip - foot, 0.0)
		var x := face.position.x
		while x < face.end.x - 0.5:
			var w := minf(tw, face.end.x - x)
			draw_texture_rect_region(tex, Rect2(x, face.position.y, w, lip), Rect2(0, 0, w, lip), Color(0.95, 0.97, 1.0))
			var y := face.position.y + lip
			var tile_h := tex.get_size().y - lip - foot
			while tile_h > 0.5 and y < face.position.y + lip + body - 0.5:  # GFX-476: a tile shorter than lip + foot would never advance
				var h := minf(tile_h, face.position.y + lip + body - y)
				draw_texture_rect_region(tex, Rect2(x, y, w, h), Rect2(0, lip, w, h), Color(0.58, 0.62, 0.72))
				y += h
			draw_texture_rect_region(tex, Rect2(x, face.end.y - foot, w, foot), Rect2(0, tex.get_size().y - foot, w, foot), Color(0.58, 0.62, 0.72))
			x += w
		if snowy:
			draw_rect(Rect2(face.position.x, face.position.y, face.size.x, 3.0), Color(0.95, 0.98, 1.0, 0.85))
	draw_rect(Rect2(face.position.x, face.end.y - 2.0, face.size.x, 2.0), Color(0.05, 0.07, 0.1, 0.55))
	for k in 4:  # the soft shadow strip on the ground below the face
		draw_rect(Rect2(face.position.x, face.end.y + 3.0 * k, face.size.x, 3.0), Color(0.05, 0.08, 0.12, 0.2 - 0.05 * k))


## WU-781: the plateau top is the region's own ground, lightened ~8% (winter ground in snow), with a darker slope band on each
## end, and a few grass/flower tufts along its top edge that keep off stair gaps, places and people.
func _draw_terrace_top(top: Rect2, snowy: bool, court: bool = false) -> void:
	var map: Dictionary = _region.get("map", {})
	var rid := str(_region.get("id", ""))
	var light := Color(1.08, 1.08, 1.08)
	var tile := Sprites.first(["ground_" + rid, "ground"])
	if tile != null:
		var step := tile.get_size() * float(Sprites.scale())
		var y := top.position.y
		while y < top.end.y:
			var h := minf(step.y, top.end.y - y)
			var x := top.position.x
			while x < top.end.x:
				var w := minf(step.x, top.end.x - x)
				draw_texture_rect_region(tile, Rect2(x, y, w, h), Rect2(0, 0, w / step.x * tile.get_width(), h / step.y * tile.get_height()), light)
				x += step.x
			y += step.y
	else:
		var sc := float(Sprites.scale())
		var ground_color := Color(map.get("ground", "4d6b3c"))
		var flowers := ["Spring", "Summer"].has(_season)
		var gtex := GroundTiles.ground_texture(ground_color, rid, Vector2i(ceili(map_size.x / sc), ceili(map_size.y / sc)), flowers, GroundTiles.ground_season(_season, map), str(map.get("ground_style", "grass")), Scenery.paved_zones(map, sc), float(map.get("scree_density", 1.0)), _ground_life(map, sc))
		draw_texture_rect_region(gtex, top, Rect2(top.position / sc, top.size / sc), light)
	var slope := Color(0.04, 0.06, 0.05, 0.28)
	draw_rect(Rect2(top.position.x, top.position.y, 7.0, top.size.y), slope)
	draw_rect(Rect2(top.end.x - 7.0, top.position.y, 7.0, top.size.y), slope)
	if court:
		_draw_court_marks(top, snowy)
	var scree_tops: bool = not (_region.get("map", {}).get("decor", {}).get("rock_kinds", []) as Array).is_empty()  # GFX-488: a region with rock kinds also scatters scree on terrace tops
	for d in Scenery.terrace_decor(top, _terrace_gaps(), _terrace_avoid_rects(), 0, scree_tops):
		if bool(d["scree"]):
			var stone := Sprites.for_place("decor_stone_alt", rid, _season)
			if stone != null:
				var sr := d["rect"] as Rect2
				draw_texture_rect(stone, Rect2(Vector2(sr.get_center().x - stone.get_width() / 2.0, sr.end.y - stone.get_height()), stone.get_size()), false)
			continue
		var kind := "decor_flower" if bool(d["flower"]) and not snowy else "decor_grass"
		var tex := Sprites.for_place(kind, rid, _season)
		if tex == null:
			continue
		var px := tex.get_size() * (1.0 if kind == "decor_flower" else float(Sprites.scale()))
		var rr := d["rect"] as Rect2
		draw_texture_rect(tex, Rect2(Vector2(rr.get_center().x - px.x / 2.0, rr.end.y - px.y), px), false)


## WU-781: every terrace's stair gaps in world px.
func _terrace_gaps() -> Array:
	var out: Array = []
	for lm: Dictionary in _region.get("map", {}).get("landmarks", []):
		if String(lm.get("kind", "")) != "terrace":
			continue
		var r := Rect2(_vec(lm["pos"]) - _vec(lm["size"]) / 2.0, _vec(lm["size"]))
		for sx: Variant in lm.get("stairs_x", []):
			out.append(Rect2(r.position.x + float(sx) - 24.0, r.position.y, 48.0, r.size.y + 14.0))
	return out


## WU-781: place footprints and person spots (decor must not sit on them).
func _terrace_avoid_rects() -> Array:
	var out: Array = []
	for place: Dictionary in _region.get("places", []):
		var sz := _vec(place.get("size", [60, 60]))
		out.append(Rect2(_vec(place["pos"]) - sz / 2.0, sz))
	for spot: Variant in _region.get("npc_spots", []):
		out.append(Rect2(_vec(spot) - Vector2(16, 16), Vector2(32, 32)))
	return out


## GFX-330: a pack rock sprite bottom-centred in `r` at the largest integer scale that fits (nearest), cropped to the rect.
## False when the sprite is missing, so the caller keeps its placeholder.
func _draw_rock_sprite(tex: Texture2D, r: Rect2, shift: float = 0.0) -> bool:
	if tex == null or r.size.x < 4.0 or r.size.y < 4.0:
		return false
	var ts := tex.get_size()
	var sc := Sprites.scale()
	while sc > 1 and ts.x * float(sc) > r.size.x:
		sc -= 1
	var dw := minf(ts.x * float(sc), r.size.x)
	var dh := minf(ts.y * float(sc), r.size.y)
	var sw := dw / float(sc)
	var sx := (ts.x - sw) / 2.0 * (1.0 + clampf(shift, -1.0, 1.0))  # GFX-358: shift slides the crop window across the sprite
	var src := Rect2(sx, ts.y - dh / float(sc), sw, dh / float(sc))
	draw_texture_rect_region(tex, Rect2(Vector2(r.get_center().x - dw / 2.0, r.end.y - dh), Vector2(dw, dh)), src)
	return true


## GFX-334: a seeded cluster of pack rocks in `r` at integer scale (never stretched), each with a contact shadow. `big` picks the crag
## boulder (the mound stone when the rect is smaller than it at 1x). False without the sprite, so the placeholder stays.
func _draw_rock_cluster(r: Rect2, seed_value: int, big: bool) -> bool:
	var rid := str(_region.get("id", ""))
	var crag := Sprites.for_place("crag", rid, _season)
	var mound := Sprites.for_place("mound", rid, _season)
	var tex: Texture2D = mound
	if big and crag != null and not Scenery.crag_uses_small(r, crag.get_size()):
		tex = crag
	if tex == null:
		return false
	var alt: Texture2D = null if Scenery.is_snowy(_season) else Sprites.for_place("decor_stone_alt", rid, _season)
	var full := 0.0
	var members := Scenery.rock_cluster(r, tex.get_size(), Sprites.scale(), seed_value)
	for m in members:
		full = maxf(full, m.size.x)
	var mi := 0
	for m in members:
		PlaceArt.contact_shadow(self, Vector2(m.get_center().x, m.end.y), m.size.x)
		# GFX-357, GFX-373: the smaller stones and every second one of a group use the second pack stone, so a row is never identical copies
		if alt != null and (m.size.x < full or mi % 2 == 1):  # GFX-377: the second stone at its own integer scale, never stretched into the slot
			var asz := alt.get_size() * float(maxi(1, int(minf(m.size.x / alt.get_size().x, m.size.y / alt.get_size().y))))
			draw_texture_rect(alt, Rect2(Vector2(m.get_center().x - asz.x / 2.0, m.end.y - asz.y), asz), false)
		else:
			draw_texture_rect(tex, m, false)
		mi += 1
	return true


## GFX-330: a cliff strip: pack boulders side by side along the rect, alternating two sprites.
func _draw_rock_strip(r: Rect2, seed_value: int = 0) -> bool:
	var a := Sprites.for_place("landmark_cliff", str(_region.get("id", "")), _season)
	if a == null:
		return false
	var b := Sprites.for_place("landmark_cliff_alt", str(_region.get("id", "")), _season)
	var x := r.position.x
	var i := 0
	while x < r.end.x - 1.0:
		var tex: Texture2D = a if ((i + seed_value) % 2 == 0 or b == null) else b  # GFX-358: the seed breaks a column of identical crops
		var w := minf(tex.get_size().x * float(Sprites.scale()), r.end.x - x)
		if r.size.y > r.size.x:  # a tall cliff: stack upward
			w = r.size.x
		_draw_rock_sprite(tex, Rect2(x, r.position.y, w, r.size.y), Scenery.rock_strip_shift(seed_value, i))
		x += w
		i += 1
	return true


## GFX-377: a remnant drift outside winter as staggered pack stones (Scenery.drift_stone_plan), a contact shadow under each.
## False without the mound sprite, so the green mounds stay as the fallback.
func _draw_drift_stones(lumps: Array[Rect2], seed_value: int) -> bool:
	var rid := str(_region.get("id", ""))
	var stone := Sprites.for_place("mound", rid, _season)
	if stone == null:
		return false
	var alt := Sprites.for_place("decor_stone_alt", rid, _season)
	for sp: Dictionary in Scenery.drift_stone_plan(lumps, seed_value):
		var sr: Rect2 = sp["rect"]
		PlaceArt.contact_shadow(self, Vector2(sr.get_center().x, sr.end.y), minf(sr.size.x, 24.0))
		_draw_rock_sprite(alt if (bool(sp["alt"]) and alt != null) else stone, sr)
	return true


## GFX-167: one drift as a low mound: a soft shadow along the lower edge, a body a shade under the ground snow and a lit crest
## along the top only (never a flat pure-white bar).
func _draw_drift_mound(r: Rect2, seed_value: int, col: Color, winter: bool) -> void:
	var shadow := Scenery.shadow_blob(Vector2(r.get_center().x, r.end.y + 1.0), Vector2(r.size.x * 0.55, maxf(r.size.y * 0.3, 2.5)), seed_value)
	draw_colored_polygon(shadow, Color(0.35, 0.42, 0.55, 0.28 if winter else 0.18))
	var body := Scenery.drift_mound(r, seed_value)
	draw_colored_polygon(body, col.darkened(0.04))
	var crest := Scenery.drift_mound(Rect2(r.position.x + r.size.x * 0.12, r.position.y, r.size.x * 0.76, r.size.y * 0.7), seed_value + 3)
	draw_colored_polygon(crest, Color(col.lightened(0.5), col.a * 0.55))


## GFX-379: a cliff outcrop: 1-3 pack cliff blocks side by side, bottom-aligned in the rect (never stretched), a contact shadow under each.
func _draw_cliff_blocks(r: Rect2) -> bool:
	var tex := Sprites.for_place("cliff_block", str(_region.get("id", "")), _season)
	if tex == null:
		return false
	var sz := tex.get_size()
	var n := clampi(int(r.size.x / sz.x), 1, 3)
	var x0 := r.get_center().x - sz.x * float(n) / 2.0
	for i in n:
		var pos := Vector2(x0 + sz.x * float(i), r.end.y - sz.y)
		PlaceArt.contact_shadow(self, Vector2(pos.x + sz.x / 2.0, r.end.y), sz.x)
		draw_texture_rect(tex, Rect2(pos, sz), false)
	return true


## GFX-123: crags (lit top face over a dark cliff face) and wind-streaked snow drifts of a map.high region.
func _draw_crags(map: Dictionary) -> void:
	if _crags.is_empty():
		return
	var px := float(Sprites.scale())
	var rock := Color(String(map.get("decor", {}).get("rock_color", "a3adb5")))
	var winter := GroundTiles.ground_season(_season, map) == "Winter"
	var blocks := int(map.get("high", {}).get("cliff_blocks", 0))  # GFX-379
	var crag_i := 0
	for it: Dictionary in _crags:
		var r: Rect2 = it["rect"]
		var rng := RandomNumberGenerator.new()
		rng.seed = int(it["seed"])
		if it["kind"] == "crag":
			crag_i += 1
			if crag_i <= blocks and _draw_cliff_blocks(r):
				continue
		if it["kind"] == "crag" and _draw_rock_cluster(r, int(it["seed"]), true):
			continue  # GFX-330/334: pack boulders, never stretched
		if it["kind"] == "crag":
			var outline := Scenery.crag_outline(r, int(it["seed"]))
			var foot := Scenery.shadow_blob(Vector2(r.get_center().x, r.end.y + 2.0), Vector2(r.size.x * 0.55, 6.0), int(it["seed"]))
			draw_colored_polygon(foot, Color(0, 0, 0, 0.34))  # GFX-220: a firmer contact shadow so the slab sits on the ground
			draw_colored_polygon(Scenery.shadow_blob(Vector2(r.get_center().x + 3.0, r.end.y), Vector2(r.size.x * 0.4, 3.0), int(it["seed"]) + 7), Color(0, 0, 0, 0.3))
			draw_colored_polygon(outline, rock.darkened(0.45))
			# a lit top-left facet: the upper left part of the silhouette
			var lit := PackedVector2Array()
			var mid_x := r.position.x + r.size.x * 0.55
			lit.append(outline[1])
			for i in range(2, outline.size() - 2):
				if outline[i].x <= mid_x:
					lit.append(outline[i])
			lit.append(Vector2(mid_x, r.position.y + r.size.y * 0.5))
			lit.append(Vector2(outline[1].x, r.position.y + r.size.y * 0.55))
			if lit.size() >= 3:
				draw_colored_polygon(lit, rock.lightened(0.05))
			for c in rng.randi_range(1, 2):
				var cx := r.position.x + rng.randf_range(0.2, 0.8) * r.size.x
				draw_line(Vector2(cx, r.position.y + r.size.y * 0.3), Vector2(cx + px * 2.0, r.end.y - px * 2.0), rock.darkened(0.65), px)
			var ring := outline.duplicate()
			ring.append(outline[0])
			draw_polyline(ring, rock.darkened(0.7), px)
			if winter:
				draw_polyline(PackedVector2Array(outline.slice(2, outline.size() - 2)), Color("e8eef4"), px * 2.0)
			else:  # GFX-220: a lit top edge
				draw_polyline(PackedVector2Array(outline.slice(1, outline.size() - 2)), rock.lightened(0.28), px)
		else:
			var look := Scenery.drift_look(GroundTiles.ground_season(_season, map), int(it["seed"]))  # GFX-153: remnants outside winter
			if not bool(look["show"]) or not Scenery.drift_visible(GroundTiles.ground_season(_season, map), map):
				continue
			var sc: Vector2 = look["scale"]
			var dr := Rect2(r.position.x, r.end.y - r.size.y * sc.y, r.size.x * sc.x, r.size.y * sc.y)
			var a := 0.95 if winter else float(look["alpha"]) * 0.8
			var dcol: Color = look["color"]
			var parts: Array[Rect2] = Scenery.drift_lumps(dr, int(look["lumps"]), int(it["seed"]))
			if not winter and _draw_drift_stones(parts, int(it["seed"])):
				continue  # GFX-330/377: staggered pack stones instead of a green blob or an even row
			for pr in parts:
				_draw_drift_mound(pr, int(it["seed"]) + int(pr.position.x), Color(0.91, 0.94, 0.97, a) if winter else Color(dcol, a), winter)


## GFX-495: false when a scattered decor item stands inside a pen or on a clump tree's foot.
func _clear_of_clumps(p: Vector2) -> bool:
	for pen: Dictionary in _pens:
		if (pen["rect"] as Rect2).grow(14.0).has_point(p):
			return false
	for t: Dictionary in _clump_trees:
		if absf(p.x - t["pos"].x) < 30.0 and absf(p.y - t["pos"].y) < 16.0:
			return false
	return true


## GFX-495: `map.decor.tree_clumps` groves (drawn as the region's decor trees of that kind) and `map.decor.pens` fenced yards.
func _draw_decor_clumps_and_pens() -> void:
	var decor: Dictionary = _region.get("map", {}).get("decor", {})
	var base := Color(str(decor.get("tree_color", "2e5a2a")))
	for t: Dictionary in _clump_trees:
		_draw_decor({"kind": "tree", "tree_kind": t["kind"], "pos": t["pos"], "scale": 1.0, "color": base})
	var snowy := Scenery.is_snowy(_season)
	var wood := Color("8a6238")
	for pen: Dictionary in _pens:
		var r: Rect2 = pen["rect"]
		var earth := Color(_region.get("map", {}).get("path_color", "8a7350"))
		draw_rect(r.grow(2.0), (earth.lerp(Color.WHITE, 0.4) if snowy else earth).darkened(0.1))
		draw_rect(r, earth.lerp(Color(0.93, 0.95, 1.0), 0.5) if snowy else earth.lightened(0.05))
		_draw_prop_list(pen["props"])
		var gap := String(pen["gap"])
		for side: String in ["n", "s", "e", "w"]:
			var a: Vector2 = {"n": r.position, "s": Vector2(r.position.x, r.end.y), "e": Vector2(r.end.x, r.position.y), "w": r.position}[side]
			var b: Vector2 = {"n": Vector2(r.end.x, r.position.y), "s": r.end, "e": r.end, "w": Vector2(r.position.x, r.end.y)}[side]
			var posts := maxi(3, int(a.distance_to(b) / 22.0))
			var mid := (a + b) / 2.0
			var open := side == gap
			var prev := a
			for i in posts + 1:
				var pt := a.lerp(b, float(i) / float(posts))
				if open and pt.distance_to(mid) < 20.0:
					prev = pt
					continue
				draw_rect(Rect2(pt - Vector2(2, 9), Vector2(4, 11)), wood.darkened(0.25))
				if snowy:
					draw_rect(Rect2(pt - Vector2(2, 9), Vector2(4, 2)), Color(0.93, 0.95, 1.0))
				if i > 0 and not (open and prev.distance_to(mid) < 20.0):
					draw_line(prev + Vector2(0, -6), pt + Vector2(0, -6), wood, 2.0)
					draw_line(prev + Vector2(0, -2), pt + Vector2(0, -2), wood.darkened(0.15), 2.0)
				prev = pt


## GFX-113: pines leaning out over the top cliffs of a map.high region (Scenery.high_pines).
func _draw_high_pines(map: Dictionary) -> void:
	var base := Color(str(map.get("decor", {}).get("tree_color", "2e5a2a")))
	var snowy := Scenery.is_snowy(_season) and not bool(map.get("no_snow", false))
	var pine_tex := Sprites.for_place("decor_tree_pine", str(_region.get("id", "")), _season)
	for p: Dictionary in Scenery.high_pines(_region):
		if pine_tex != null:  # GFX-330: the pack pine, upright, instead of the dark leaning placeholder
			var psz := pine_tex.get_size() * float(Sprites.scale())
			var pp: Vector2 = p["pos"]
			draw_texture_rect(pine_tex, Rect2(Vector2(pp.x - psz.x / 2.0, pp.y - psz.y), psz), false)
			continue
		draw_set_transform(p["pos"], float(p["lean"]) * 0.28, Vector2.ONE)
		_draw_tree_pine(Vector2.ZERO, 1.15, base, snowy)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for foot: Vector2 in Scenery.plateau_pines(_region):  # GFX-491: pine clumps on the open plateau (the snowy pack pine in Winter)
		if pine_tex != null:
			var csz := pine_tex.get_size() * float(Sprites.scale())
			draw_texture_rect(pine_tex, Rect2(Vector2(foot.x - csz.x / 2.0, foot.y - csz.y), csz), false)
		else:
			_draw_tree_pine(foot, 1.15, base, snowy)


## GFX-079: a cloud-sea band: layered pale translucent bands with rounded puffs; static (it never moves).
func _draw_clouds(r: Rect2) -> void:
	if _region.get("map", {}).get("high", null) is Dictionary:
		# GFX-113: a pale cloud sea behind the landmark, fading downward.
		var sea := float(int(_region["map"]["high"].get("cloud_sea", 8))) / 8.0  # GFX-487: a region can thin the fade
		for k in 6:
			draw_rect(Rect2(r.position.x, r.end.y + float(k) * 10.0, r.size.x, 10.0), Color(0.93, 0.97, 1.0, (0.30 - 0.05 * k) * sea))
	for layer in 3:
		var band := Rect2(r.position.x, r.position.y + r.size.y * layer / 3.0, r.size.x, r.size.y / 3.0 + 4.0)
		draw_rect(band, Color(0.92, 0.96, 1.0, 0.16 + 0.07 * layer))
		var x := r.position.x + 30.0 * layer
		var k := 0
		while x < r.end.x:
			var puff := 26.0 + float((k * 37 + layer * 19) % 24)
			draw_circle(Vector2(x, band.position.y + 4.0), puff * 0.5, Color(0.95, 0.98, 1.0, 0.14 + 0.05 * layer))
			x += 90.0 + float((k * 53) % 40)
			k += 1


## GFX-517: a yard prop: its `prop_<id>` sprite scaled into the rect (a brown box when the key is missing), a snow cap in Winter.
func _draw_prop(lm: Dictionary, r: Rect2) -> void:
	var pid := str(lm.get("prop", ""))
	var tex := Sprites.texture("prop_" + pid)
	if _season == "Winter":  # GFX-532: a soft contact shadow so a prop does not float on the snow
		var sh := PackedVector2Array()
		for k in 16:
			var a := TAU * float(k) / 16.0
			sh.append(Vector2(r.get_center().x + cos(a) * r.size.x * 0.46, r.end.y - 1.0 + sin(a) * 3.5))
		draw_colored_polygon(sh, Color(0.25, 0.3, 0.4, 0.35))
	if tex == null and Scenery.GENERATED_PROP_IDS.has(pid):  # GFX-525: drawn racks, posts and a drum (no pack tile fits)
		_draw_generated_prop(pid, r)
	elif tex != null:
		draw_texture_rect(tex, r, false)
	else:
		draw_rect(r.grow(-3.0), Color("8a6a44"))
		draw_rect(r.grow(-3.0), Color("4a3524"), false, 2.0)
	if _season == "Winter":
		draw_rect(Rect2(r.position.x + 3.0, r.position.y + 1.0, r.size.x - 6.0, maxf(3.0, r.size.y * 0.16)), Color(0.95, 0.97, 1.0, 0.92))


## GFX-525: muted brown-wood props drawn in code: a fish-drying rack with hung fish, a weapon rack, a practice post, a drum.
func _draw_generated_prop(pid: String, r: Rect2) -> void:
	var wood := Color("5e422a")
	var dark := Color("3a2819")
	var light := Color("7a5c3e")
	var c := r.get_center()
	match pid:
		"drying_rack":
			draw_rect(Rect2(r.position.x + 3.0, r.position.y + 4.0, 3.0, r.size.y - 6.0), wood)
			draw_rect(Rect2(r.end.x - 6.0, r.position.y + 4.0, 3.0, r.size.y - 6.0), wood)
			draw_rect(Rect2(r.position.x + 1.0, r.position.y + 5.0, r.size.x - 2.0, 3.0), light)
			var n := maxi(3, int(r.size.x / 12.0))
			for i in n:
				var fx := r.position.x + 9.0 + float(i) * (r.size.x - 18.0) / float(n)
				draw_line(Vector2(fx, r.position.y + 8.0), Vector2(fx, r.position.y + 12.0), dark, 1.0)
				draw_rect(Rect2(fx - 2.0, r.position.y + 12.0, 4.0, 11.0), Color("9a9a8c") if i % 2 == 0 else Color("7d8478"))
		"weapon_rack":
			draw_rect(Rect2(c.x - 14.0, r.end.y - 5.0, 28.0, 3.0), dark)
			draw_rect(Rect2(c.x - 14.0, r.position.y + 6.0, 3.0, r.size.y - 10.0), wood)
			draw_rect(Rect2(c.x + 11.0, r.position.y + 6.0, 3.0, r.size.y - 10.0), wood)
			draw_rect(Rect2(c.x - 14.0, r.position.y + 12.0, 28.0, 2.0), light)
			for i in 3:
				var wx := c.x - 8.0 + float(i) * 8.0
				draw_line(Vector2(wx, r.end.y - 6.0), Vector2(wx + 2.0, r.position.y + 2.0), Color("8a8f94"), 2.0)
				draw_rect(Rect2(wx - 1.0, r.end.y - 11.0, 4.0, 2.0), dark)
		"practice_post":
			draw_rect(Rect2(c.x - 9.0, r.end.y - 4.0, 18.0, 3.0), dark)
			draw_rect(Rect2(c.x - 4.0, r.position.y + 3.0, 8.0, r.size.y - 6.0), wood)
			draw_rect(Rect2(c.x - 4.0, r.position.y + 3.0, 3.0, r.size.y - 6.0), light)
			draw_rect(Rect2(c.x - 4.0, c.y - 3.0, 8.0, 3.0), Color("a89a78"))
			draw_rect(Rect2(c.x - 4.0, c.y + 4.0, 8.0, 3.0), Color("a89a78"))
		"drum":
			draw_rect(Rect2(c.x - 11.0, r.position.y + 7.0, 22.0, r.size.y - 12.0), Color("7a3a2c"))
			draw_rect(Rect2(c.x - 11.0, r.position.y + 7.0, 22.0, 3.0), Color("c9b27c"))
			draw_rect(Rect2(c.x - 11.0, r.end.y - 8.0, 22.0, 3.0), Color("c9b27c"))
			draw_rect(Rect2(c.x - 11.0, r.position.y + 7.0, 22.0, r.size.y - 12.0), dark, false, 1.0)
			draw_rect(Rect2(c.x - 12.0, r.end.y - 5.0, 4.0, 4.0), wood)
			draw_rect(Rect2(c.x + 8.0, r.end.y - 5.0, 4.0, 4.0), wood)


## GFX-518: the rect of every pond landmark; name plates keep off the water.
const PLATE_POND_NEAR := 60.0

## WU-821: a place plate with at least this share of its rect over water draws on a dark backing.
const WATER_PLATE_SHARE := 0.5


func water_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for lm: Variant in (_region.get("map", {}).get("landmarks", []) as Array):
		if lm is Dictionary and str(lm.get("kind", "")) == "pond":
			var sz := _vec(lm["size"])
			out.append(Rect2(_vec(lm["pos"]) - sz / 2.0, sz))
	return out


## GFX-517: the art rect of every yard prop landmark; name plates keep off them.
func prop_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for lm: Variant in (_region.get("map", {}).get("landmarks", []) as Array):
		if lm is Dictionary and str(lm.get("kind", "")) == "prop":
			var sz := _vec(lm["size"])
			out.append(Rect2(_vec(lm["pos"]) - sz / 2.0, sz))
	return out


## One map.landmarks entry: its `landmark_<kind>` sprite scaled into the rect, else placeholder art (GFX-008).
func _draw_landmark(lm: Dictionary) -> void:
	var size := _vec(lm["size"])
	var r := Rect2(_vec(lm["pos"]) - size / 2.0, size)
	if lm["kind"] == "prop":
		_draw_prop(lm, r)
		return
	if lm["kind"] == "cliff" and _draw_rock_strip(r):
		return
	var tex := Sprites.for_place("landmark_" + str(lm["kind"]), str(_region.get("id", "")), _season)
	if tex != null and lm["kind"] == "house" and lm.has("house_variant"):
		var vtex := Sprites.for_place("landmark_house_v%d" % Scenery.house_variant(lm), str(_region.get("id", "")), _season)  # GFX-500
		if vtex != null:
			tex = vtex
	if tex != null and lm["kind"] != "cliff":
		if lm["kind"] == "pine":  # GFX-319: a grove sprite keeps its proportions, bottom-centre on the landmark
			var variant := absi(hash(str(lm["pos"]))) % 3  # GFX-368: some groves are a single bare or swamp tree (an `_alt` sprite) so the clump is not repeated
			if variant > 0:
				var alt := Sprites.for_place("landmark_pine_alt%d" % variant, str(_region.get("id", "")), _season)
				if alt != null and alt != tex:
					tex = alt
			var gsz := tex.get_size() * float(Sprites.scale())
			if not Scenery.grove_clear(_region, lm, gsz):  # GFX-325: a grove over a place or path is not drawn
				return
			draw_texture_rect(tex, Rect2(Vector2(r.get_center().x - gsz.x / 2.0, r.end.y - gsz.y), gsz), false)
			return
		draw_texture_rect(tex, r, false)
		if lm["kind"] == "house" and _season == "Winter":
			_draw_roof_snow(r)  # GFX-003: the pack has no white-roof cottage, so a snow cap over the roof
		return
	if lm["kind"] == "pine" and String(lm.get("tree_kind", "pine")) != "pine":
		# GFX-046: a landmark tree of another kind (a dead tree in the marsh), drawn by the decor tree painters.
		var tree_base := Color(str(_region.get("map", {}).get("decor", {}).get("tree_color", "2e5a2a")))
		_draw_tree(Vector2(r.get_center().x, r.end.y - 16.0), 1.2, tree_base, String(lm["tree_kind"]))
		return
	if lm["kind"] == "jetty":
		_draw_jetty(lm)
		return
	if lm["kind"] == "steps":
		_draw_steps(r)
		return
	if lm["kind"] == "terrace":
		_draw_terrace(lm, r)
		return
	if lm["kind"] == "clouds":
		_draw_clouds(r)
		return
	if lm["kind"] == "cliff":
		# GFX-111: landmark cliffs use the same rock template as the edge props, not the brown timber palette.
		_draw_rock_mass(r, hash(str(lm["pos"])), 1, 1.0, _rock_color(), Scenery.is_snowy(_season) and not bool(_region.get("map", {}).get("no_snow", false)))
		return
	if lm["kind"] == "field" and _region.get("map", {}).has("market"):
		_draw_planter(r)  # GFX-126: a herb planter box, not a farm field
		return
	if lm["kind"] == "field":
		_draw_field(r)  # GFX-140: tilled earth with furrows and seasonal crops
		return
	if PixelLandmark.supports(str(lm["kind"])):
		var water := Color(str(lm["color"])) if lm.has("color") else Color(String(PlaceLooks.WATER_TINTS.get(String(_region.get("map", {}).get("water", "clear")), "3f7fa8")))
		var frozen := Fishing.is_iced(GameState.data, GameState.current_region, _season)
		if lm["kind"] == "house":
			var li: int = (_region.get("map", {}).get("landmarks", []) as Array).find(lm)
			if _yards.get("roof", {}).has(li):
				water = _yards["roof"][li]  # GFX-127: a house takes its roof colour through the tint
		var shape: Dictionary = {}
		if lm["kind"] == "pond":
			water = Scenery.pond_season_tint(water, _season)  # GFX-311
			shape = {"seed": hash(str(lm["pos"]))}  # GFX-135: a ragged, per-pond shoreline
		elif lm["kind"] == "stream":
			var horizontal := size.x >= size.y
			var sz2 := Vector2(PixelLandmark.pixel_size("stream", size)) * float(Sprites.scale())
			var reeds := "" if Scenery.is_snowy(_season) else ("9a6a2a" if _season == "Autumn" else "4f7a3a")
			shape = {"seed": hash(str(lm["pos"])), "spans": Scenery.stream_spans(_region, lm), "origin": (r.get_center().x - sz2.x / 2.0) if horizontal else (r.end.y - sz2.y), "reeds": reeds}
			# GFX-178: the texture holds the whole swing of the bed, STREAM_AMP either side of the landmark rect.
			size = size + (Vector2(0.0, Scenery.STREAM_AMP * 2.0) if horizontal else Vector2(Scenery.STREAM_AMP * 2.0, 0.0))
		var ptex := PixelLandmark.texture(str(lm["kind"]), size, water, frozen, MotionFx.reduced(), String(_region.get("map", {}).get("building_style", "thatch")), String(_region.get("map", {}).get("water", "clear")), shape)
		var px := Vector2(ptex.get_size()) * float(Sprites.scale())
		if lm["kind"] == "house":
			PlaceArt.contact_shadow(self, Vector2(r.get_center().x, r.end.y), px.x)
		var origin := Vector2(r.get_center().x - px.x / 2.0, r.end.y - px.y)
		draw_texture_rect(ptex, Rect2(origin, px), false)
		_draw_season_overlay(str(lm["kind"]), origin, r, ptex.get_size())
		if lm["kind"] == "stream":
			_draw_bridges(r)
		return
	match lm["kind"]:
		"house":
			var roof_h := r.size.y * 0.55
			draw_rect(Rect2(r.position.x + 6, r.position.y + roof_h - 6, r.size.x - 12, r.size.y - roof_h + 6), Color("c9b48a"))
			draw_rect(Rect2(r.position.x + r.size.x / 2.0 - 8, r.end.y - 26, 16, 26), Color("4a3524"))
			draw_rect(Rect2(r.position.x + 14, r.end.y - 36, 14, 14), Color("3a2f26"))
			var roof := PackedVector2Array([
				Vector2(r.position.x - 4, r.position.y + roof_h),
				Vector2(r.position.x + 10, r.position.y + roof_h - 6),
				Vector2(r.position.x + 24, r.position.y),
				Vector2(r.end.x - 24, r.position.y),
				Vector2(r.end.x - 10, r.position.y + roof_h - 6),
				Vector2(r.end.x + 4, r.position.y + roof_h),
			])
			draw_colored_polygon(roof, Color("5a4638"))
			for i in 4:
				var y := r.position.y + roof_h * (i + 1) / 5.0
				draw_line(Vector2(r.position.x + 6, y), Vector2(r.end.x - 6, y), Color("3f3128"), 2.0)
		"field":
			draw_rect(r, Color("6e5636"))
			var y := r.position.y + 8.0
			while y < r.end.y - 4.0:
				draw_line(Vector2(r.position.x + 6, y), Vector2(r.end.x - 6, y), Color("9ab34f"), 4.0)
				y += 14.0
			draw_rect(r, Color("4a3a24"), false, 2.0)
		"pond":
			draw_set_transform(r.get_center(), 0.0, Vector2(1.0, r.size.y / r.size.x))
			draw_circle(Vector2.ZERO, r.size.x / 2.0 + 5.0, Color("8a9a70"))
			var water := Color(str(lm["color"])) if lm.has("color") else Color("3f7fa8")
			draw_circle(Vector2.ZERO, r.size.x / 2.0, water)
			draw_circle(Vector2(-r.size.x * 0.12, -r.size.x * 0.08), r.size.x * 0.22, water.lightened(0.25))
			draw_set_transform(Vector2.ZERO)
		"fence":
			for y in [r.position.y + 6.0, r.end.y - 6.0]:
				draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), Color("7a5a3a"), 3.0)
			var x := r.position.x
			while x <= r.end.x:
				draw_rect(Rect2(x - 2, r.position.y, 4, r.size.y), Color("5a4028"))
				x += 20.0
		"well":
			draw_circle(r.get_center(), minf(r.size.x, r.size.y) / 2.0, Color("7d7a72"))
			draw_circle(r.get_center(), minf(r.size.x, r.size.y) / 2.0 - 6.0, Color("23323f"))
		"wall":
			draw_rect(r, Color("8a8478"))
			draw_rect(Rect2(r.position, Vector2(r.size.x, minf(5.0, r.size.y))), Color("b8b2a2"))
			draw_rect(Rect2(r.position.x, r.end.y - minf(4.0, r.size.y), r.size.x, minf(4.0, r.size.y)), Color("5f5a50"))
			draw_rect(r, Color("4a463e"), false, 2.0)
		"cliff":
			draw_rect(r, Color("6e7078"))
			draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.35)), Color("8b8e96"))
			draw_rect(Rect2(r.position.x, r.end.y - r.size.y * 0.3, r.size.x, r.size.y * 0.3), Color("3f4148"))
			var cx := r.position.x + 14.0
			while cx < r.end.x - 6.0:
				draw_line(Vector2(cx, r.position.y + 3.0), Vector2(cx - 6.0, r.end.y - 3.0), Color("4d5058"), 2.0)
				cx += 38.0
		"stream":
			draw_rect(r, Color("3f7fa8"))
			draw_rect(r, Color("2e6488"), false, 2.0)
			var ripple := r.position.y + 12.0
			while MotionFx.reduced() and ripple < r.end.y - 6.0:
				draw_line(Vector2(r.get_center().x - r.size.x * 0.25, ripple), Vector2(r.get_center().x + r.size.x * 0.25, ripple), Color("8cc4e0"), 2.0)
				ripple += 46.0
			_draw_bridges(r)
		"lantern":
			var c := r.get_center()
			draw_circle(c - Vector2(0, r.size.y * 0.3), 20.0, Color(1.0, 0.8, 0.4, 0.18))
			draw_rect(Rect2(c.x - 1.5, c.y - r.size.y * 0.1, 3, r.size.y * 0.6), Color("4a3524"))
			draw_rect(Rect2(c.x - 6, c.y - r.size.y * 0.5, 12, 11), Color("c0392b"))
			draw_rect(Rect2(c.x - 3, c.y - r.size.y * 0.5 + 3, 6, 5), Color("f2c35b"))
		"pine":
			var c := r.get_center()
			draw_rect(Rect2(c.x - 3, r.end.y - 12, 6, 12), Color("4a3524"))
			for i in 3:
				var w := r.size.x * (0.55 + 0.22 * i)
				var top := r.position.y + r.size.y * 0.2 * i
				draw_colored_polygon(PackedVector2Array([Vector2(c.x, top), Vector2(c.x - w / 2.0, top + r.size.y * 0.42), Vector2(c.x + w / 2.0, top + r.size.y * 0.42)]), Color("1f3d2a").lightened(0.06 * i))
		"stall":
			draw_rect(Rect2(r.position.x + 4, r.position.y + r.size.y * 0.4, r.size.x - 8, r.size.y * 0.6), Color("7a5a3a"))
			draw_rect(Rect2(r.position.x, r.position.y, r.size.x, r.size.y * 0.4), Color("b5493a"))
			var sx := r.position.x
			var flip := false
			while sx < r.end.x:
				if flip:
					draw_rect(Rect2(sx, r.position.y, minf(10.0, r.end.x - sx), r.size.y * 0.4), Color("e8dcc0"))
				flip = not flip
				sx += 10.0
			draw_rect(Rect2(r.position.x + 8, r.position.y + r.size.y * 0.55, r.size.x - 16, 6), Color("c9a24a"))


## GFX-126: a raised herb box with a wooden rim and a few sprigs (snow-capped in Winter).
func _draw_planter(r: Rect2) -> void:
	var snowy := Scenery.is_snowy(_season)
	var look := Scenery.planter_look(_season)
	draw_rect(Rect2(r.position + Vector2(2, r.size.y - 4), Vector2(r.size.x, 6)), Color(0, 0, 0, 0.22))
	draw_rect(r, look["rim"])
	var inner := r.grow(-5.0 if snowy else -4.0)
	draw_rect(inner, look["fill"])
	if snowy:  # GFX-128: dark dead stalks poke through the snow
		var sx := inner.position.x + 6.0
		var n := 0
		while sx < inner.end.x - 4.0:
			var top := inner.position.y + 5.0 + float((n * 7) % 9)
			draw_rect(Rect2(sx, top, 2, inner.end.y - top - 3.0), Color("3a2e22"))
			draw_rect(Rect2(sx - 2, top + 3.0, 2, 1), Color("3a2e22"))
			draw_rect(Rect2(sx + 2, top + 1.0, 2, 1), Color("3a2e22"))
			sx += 11.0
			n += 1
	if not snowy:
		var x := inner.position.x + 5.0
		while x < inner.end.x - 3.0:
			var y := inner.position.y + 5.0
			while y < inner.end.y - 3.0:
				draw_rect(Rect2(x, y, 3, 3), Color("6f9a4a") if int(x + y) % 3 else Color("8cb860"))
				y += 9.0
			x += 9.0
	draw_rect(r, Color("4a3624"), false, 2.0)


## GFX-037: snow caps on roofs and pines, an ice rim on ponds, crop rows on the field, by `_season`.
func _draw_season_overlay(kind: String, origin: Vector2, r: Rect2, pix: Vector2) -> void:
	var sc := float(Sprites.scale())
	var snow := Color("f4f8ff")
	var winter := Scenery.is_snowy(_season)
	match kind:
		"house":
			if winter:
				for i in 4:
					var inset := 13 - i
					draw_rect(Rect2(origin + Vector2(1 + inset, 3 + i) * sc, Vector2(48 - 2 * inset, 1) * sc), snow)
		"stall":
			if winter:
				draw_rect(Rect2(origin + Vector2(0, 0), Vector2(40, 2) * sc), snow)
		"fence":
			if winter:
				draw_rect(Rect2(origin, Vector2(pix.x, 1) * sc), snow)
		"well":
			if winter:
				draw_rect(Rect2(origin + Vector2(pix.x * 0.2, 0) * sc, Vector2(pix.x * 0.6, 2) * sc), snow)
		"jetty", "dock":
			if winter:
				draw_rect(Rect2(origin, Vector2(pix.x, 1) * sc), snow)
		"pine":
			if winter:
				for i in 3:
					for j in 3:
						var half := (j + 2 + i) / 2 + 1
						draw_rect(Rect2(origin + Vector2(10 - half, i * 6 + j) * sc, Vector2(half * 2, 1) * sc), snow)
		"pond":
			pass  # GFX-135: the frozen texture carries its own snow drifts


## GFX-140: a tilled field: ragged earth, furrow rows along the long side, and the season's crop on the dark rows
## (sprouts, tall green with a few flowers, golden with sheaves, bare furrows with snow in the troughs).
func _draw_field(r: Rect2) -> void:
	var no_snow := bool(_region.get("map", {}).get("no_snow", false))
	var lay := Scenery.field_layout(r, int(r.position.x) * 31 + int(r.position.y) * 17, _season, no_snow)
	var look: Dictionary = lay["look"]
	var vertical: bool = lay["vertical"]
	var outline: PackedVector2Array = lay["outline"]
	var closed := outline.duplicate()
	closed.append(outline[0])
	var soil := PlaceArt.soil_texture("field_soil", bool(look["snow"]))  # GFX-347: pack earth tiled under the furrows
	if soil != null:
		PlaceArt.draw_soil(self, r, soil, bool(look["snow"]), int(r.position.x) * 7 + int(r.position.y), "field_soil")
	else:
		draw_colored_polygon(outline, Color("6e5636"))
	for row: Dictionary in lay["rows"]:
		var band: Rect2 = row["rect"]
		if bool(row["dark"]):
			if soil == null:
				draw_rect(band, Color("4f3c24"))
			if look["snow"]:
				draw_rect(band.grow_individual(0, -1, 0, -1) if not vertical else band.grow_individual(-1, 0, -1, 0), Color(0.92, 0.96, 1.0, 0.8))
		elif soil == null:
			draw_rect(band, Color("85693f"))
	draw_polyline(closed if soil == null else PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]), Color("3a2b18"), 2.0)
	if bool(_region.get("map", {}).get("yards", false)):  # GFX-352: a low pack fence along one long side, seeded per field
		var fsize := Vector2(r.size.x, 16.0)
		var fence := PixelLandmark.texture("fence", fsize)
		var fpx := Vector2(fence.get_size()) * float(Sprites.scale())
		var fy := r.position.y - fpx.y * 0.5 if (int(r.position.x) + int(r.position.y)) % 2 == 0 else r.end.y - fpx.y * 0.5
		draw_texture_rect(fence, Rect2(Vector2(r.get_center().x - fpx.x / 2.0, fy), fpx), false)
	var style: String = look["style"]
	var color: Color = look["color"]
	var n := 0
	for p: Vector2 in lay["crops"]:
		n += 1
		if style != "bare" and PlaceArt.crop_sprite(style)["tex"] != null:  # GFX-352: pack plants, one per tile column, a gap here and there
			if PlaceArt.crop_kept(p, r.position, int(r.position.x)):
				PlaceArt.draw_crop(self, p + Vector2(0, 3), style)
			continue
		if style == "sprout":
			draw_rect(Rect2(p + Vector2(-1, -3), Vector2(2, 4)), color)
			draw_rect(Rect2(p + Vector2(-1, -3), Vector2(2, 1)), color.lightened(0.2))
		else:
			var h := 5.0 if style == "golden" else 7.0
			draw_rect(Rect2(p + Vector2(-1.5, -h), Vector2(3, h)), color)
			draw_rect(Rect2(p + Vector2(-1.5, -h), Vector2(3, 1.5)), color.lightened(0.2))
			if style == "tall" and n % 6 == 0:
				draw_rect(Rect2(p + Vector2(-1, -h - 2), Vector2(2, 2)), Color("f2e07a") if n % 12 == 0 else Color("f4f4ee"))
	if look["sheaves"]:
		for k in 3:
			var sp := r.position + Vector2(r.size.x * (0.25 + 0.25 * k), r.size.y * (0.35 + 0.3 * (k % 2)))
			draw_rect(Rect2(sp, Vector2(6, 9)), Color("e8c86a"))
			draw_rect(Rect2(sp + Vector2(0, 6), Vector2(6, 3)), Color("8a5a2a"))


## GFX-140: a scarecrow beside the biggest field of a village (map.yards), on its free right-hand side.
func _draw_field_scarecrow(map: Dictionary) -> void:
	if not bool(map.get("yards", false)):
		return
	var best := Rect2()
	for lm: Dictionary in map.get("landmarks", []):
		if str(lm.get("kind", "")) == "field":
			var sz := _vec(lm["size"])
			if sz.x * sz.y > best.size.x * best.size.y:
				best = Rect2(_vec(lm["pos"]) - sz / 2.0, sz)
	if best.size != Vector2.ZERO:
		_draw_scarecrow(Vector2(best.end.x + 12.0, best.get_center().y))


## GFX-140: a scarecrow (post, crossbar, straw head and hat) standing at `base`.
func _draw_scarecrow(base: Vector2) -> void:
	draw_rect(Rect2(base + Vector2(-1, -26), Vector2(3, 26)), Color("6a4a2a"))
	draw_rect(Rect2(base + Vector2(-11, -20), Vector2(23, 3)), Color("6a4a2a"))
	draw_rect(Rect2(base + Vector2(-9, -17), Vector2(5, 6)), Color("c9a24a"))
	draw_rect(Rect2(base + Vector2(6, -17), Vector2(5, 6)), Color("c9a24a"))
	draw_circle(base + Vector2(0, -30), 5.0, Color("e0c27a"))
	draw_rect(Rect2(base + Vector2(-8, -36), Vector2(17, 3)), Color("8a6a3a"))
	draw_rect(Rect2(base + Vector2(-4, -41), Vector2(9, 5)), Color("8a6a3a"))
	if Scenery.is_snowy(_season) and not bool(_region.get("map", {}).get("no_snow", false)):  # GFX-269: snow on hat and crossbar
		var snow := Color(0.92, 0.96, 1.0, 0.95)
		draw_rect(Rect2(base + Vector2(-8, -37), Vector2(17, 2)), snow)
		draw_rect(Rect2(base + Vector2(-4, -42), Vector2(9, 2)), snow)
		draw_rect(Rect2(base + Vector2(-11, -21), Vector2(23, 2)), snow)


## GFX-046: the jetty runs out from the shore into its pond (Scenery.jetty_layout); darker posts stand in the water.
func _draw_jetty(lm: Dictionary) -> void:
	var lay := Scenery.jetty_layout(_region, lm)
	var r: Rect2 = lay["rect"]
	var size := _vec(lm["size"])
	var winter := Scenery.is_snowy(_season)
	var toward: int = -1 if int(lay.get("toward_water", 0)) == 0 else int(lay["toward_water"])
	var look := Scenery.jetty_stage_look(_jetty_stage())  # WU-494: the village project builds it up in stages
	var vertical := bool(lay["vertical"])
	var frac: float = look["frac"]
	var full := r
	# The planked part keeps the shore end; the water end stays bare posts until built.
	if frac < 1.0:
		var keep := (r.size.y if vertical else r.size.x) * frac
		var from_water_low := toward < 0
		if vertical:
			r = Rect2(r.position.x, r.end.y - keep if from_water_low else r.position.y, r.size.x, keep)
		else:
			r = Rect2(r.end.x - keep if from_water_low else r.position.x, r.position.y, keep, r.size.y)
	if frac > 0.0:
		if vertical:
			_draw_jetty_vertical(r, toward, winter)
		else:
			var ptex := PixelLandmark.texture("jetty", size)
			var sc := float(Sprites.scale())
			var px := Vector2(ptex.get_size()) * sc
			var src_w := ptex.get_width() * frac
			var dst := Rect2(r.position.x, r.get_center().y - px.y / 2.0, px.x * frac, px.y)
			if frac >= 1.0:
				dst = Rect2(r.get_center() - px / 2.0, px)
			var shore_right := toward < 0
			draw_texture_rect_region(ptex, dst, Rect2(ptex.get_width() - src_w if shore_right else 0.0, 0, src_w, ptex.get_height()))
			if winter:
				draw_rect(Rect2(dst.position, Vector2(dst.size.x, sc)), Color("f4f8ff"))
	if bool(look["gaps"]):
		var gap := Color("4a3524")
		if vertical:
			var y := r.position.y + 6.0
			while y < r.end.y:
				draw_rect(Rect2(r.position.x + 2.0, y, r.size.x - 4.0, 3.0), gap)
				y += 14.0
		else:
			var x := r.position.x + 6.0
			while x < r.end.x:
				draw_rect(Rect2(x, r.position.y + 3.0, 3.0, r.size.y - 6.0), gap)
				x += 14.0
	if frac <= 0.0 and _jetty_stage() == 0:  # GFX-467: the unmended deck: a few weathered boards left at the shore end
		for board: Rect2 in Scenery.jetty_broken_boards(full, vertical, toward):
			draw_rect(board, Color("5a4028"))
			draw_rect(Rect2(board.position + Vector2(1, 1), board.size - Vector2(2, 2)), Color("8a6a44"))
			draw_rect(Rect2(board.position + Vector2(1, 1), Vector2(board.size.x - 2.0, 1.0)), Color("b89a6a"))
	var post := Color("2e2218")
	for post_rect: Rect2 in Scenery.jetty_posts(_region, lm, _jetty_stage()):  # WU-500: only posts in or at the water
		if frac <= 0.0:  # GFX-314: an unbuilt jetty shows weathered stumps with a lit top and a water ring, not black squares
			draw_rect(Rect2(post_rect.position + Vector2(-2, post_rect.size.y), Vector2(post_rect.size.x + 4.0, 1.0)), Color(0.8, 0.9, 0.95, 0.35))  # GFX-467: a ripple under the stump, no pale square
			draw_rect(post_rect, Color("6b4e30"))
			draw_rect(Rect2(post_rect.position, Vector2(post_rect.size.x, minf(3.0, post_rect.size.y))), Color("b89a6a"))
		else:
			draw_rect(post_rect, post)
	if bool(look["rail"]):  # GFX-301: a rail along both long edges: dark rail with a lit top
		var rail := Color("3a2a1c")
		var lit := Color("a88a5c")
		if vertical:
			for rx in [r.position.x - 1.0, r.end.x - 1.0]:
				draw_rect(Rect2(rx, r.position.y, 2.0, r.size.y), rail)
				draw_rect(Rect2(rx, r.position.y, 2.0, 2.0), lit)
		else:
			for ry in [r.position.y - 1.0, r.end.y - 1.0]:
				draw_rect(Rect2(r.position.x, ry, r.size.x, 2.0), rail)
				draw_rect(Rect2(r.position.x, ry, 2.0, 2.0), lit)
	if bool(look["lantern"]):  # a lantern post at the shore end
		var shore := Vector2(full.get_center().x, full.end.y if toward < 0 else full.position.y) if vertical else Vector2(full.end.x if toward < 0 else full.position.x, full.get_center().y)
		draw_rect(Rect2(shore + Vector2(-1, -22), Vector2(3, 22)), Color("5a4028"))
		draw_rect(Rect2(shore + Vector2(-4, -30), Vector2(9, 9)), Color("d9503a"))
		draw_rect(Rect2(shore + Vector2(-2, -28), Vector2(5, 5)), Color("f4d27a"))


## WU-502: the terrace project's stage (0..3) in its own region; -1 anywhere else or with no session.
func _terrace_stage() -> int:
	if not GameState.has_session():
		return -1
	var idx := SeasonTasks.project_index(GameState.data, "terraces")
	if idx < 0 or String(SeasonTasks.project_list(GameState.data)[idx].get("region", "")) != GameState.current_region:
		return -1
	return SeasonTasks.project_stage(GameState.player, GameState.data, idx)


## WU-502: stone edging, stepped terrace rows (lit top edge, dark face), tidy herb lines and a water channel round the
## Herb Slope place (the one tagged "terraces"), by Scenery.terrace_look. The herb bed itself is drawn over the middle.
func _draw_terraces() -> void:
	var stage := _terrace_stage()
	if stage <= 0:
		return
	var look := Scenery.terrace_look(stage)
	for place: Dictionary in _region.get("places", []):
		if not (place.get("tags", []) as Array).has("terraces"):
			continue
		var size := Vector2(float(place["size"][0]), float(place["size"][1]))
		var r := Rect2(_vec(place["pos"]) - size / 2.0, size).grow(8.0)
		var winter := GroundTiles.ground_season(_season, _region.get("map", {})) == "Winter"
		var season_name := String(GroundTiles.ground_season(_season, _region.get("map", {})))  # GFX-434: flat seasonal beds with dark risers, like the orchid terraces
		var soil := Color("6b5236") if not winter else Color("8c8f94")
		var lit := Color("b8a37a") if not winter else Color("e8eef4")
		var rows: int = look["rows"]
		if rows > 0:
			var rh := r.size.y / float(rows)
			for i in rows:
				var band := Rect2(r.position.x + float(i) * 6.0, r.position.y + float(i) * rh, r.size.x - float(i) * 12.0, rh)
				draw_rect(band, Scenery.herb_bed_color(season_name, i))
				draw_rect(Rect2(band.position, Vector2(band.size.x, 3.0)), lit)  # lit stone lip
				draw_rect(Rect2(band.position.x, band.end.y - 2.0, band.size.x, 2.0), Scenery.orchid_riser_color(season_name))  # dark riser line under each bed
				if look["herbs"]:
					var x := band.position.x + 8.0
					while x < band.end.x - 8.0:
						draw_rect(Rect2(x, band.position.y + rh * 0.55, 4.0, 5.0), Color("5fae4a") if not winter else Color("9fb0a0"))
						x += 12.0
		if look["edging"]:
			var stone := Color("9a9a92")
			var x2 := r.position.x
			while x2 < r.end.x:
				draw_rect(Rect2(x2, r.end.y - 3.0, 6.0, 4.0), stone)
				draw_rect(Rect2(x2 + 3.0, r.position.y - 1.0, 6.0, 4.0), stone.lightened(0.15))
				x2 += 9.0
		if look["channel"]:
			draw_rect(Rect2(r.end.x + 1.0, r.position.y + 2.0, 4.0, r.size.y - 4.0), Color("4f8fc0" if not winter else "b8d4e6"))


## WU-494: the Village Pond Jetty's project stage (0..3) in its own region; -1 (plain whole jetty) anywhere else or with no session.
func _jetty_stage() -> int:
	if not GameState.has_session():
		return -1
	var idx := SeasonTasks.project_index(GameState.data, "jetty")
	if idx < 0 or String(SeasonTasks.project_list(GameState.data)[idx].get("region", "")) != GameState.current_region:
		return -1
	return SeasonTasks.project_stage(GameState.player, GameState.data, idx)


## GFX-049: a north-south jetty: boards run across the walkway (3 px with 1 px gaps), dark side rails, and the
## posts at the water end. At least 18 px wide; `toward` < 0 means the water is at the north end.
## GFX-114: a dark-blue hole in the ice with a white rim where you fish from a jetty on a frozen pond.
func _draw_ice_hole(at: Vector2) -> void:
	if at == Vector2.INF:
		return
	PlaceArt.ellipse(self, at, Vector2(11, 7), Color("1b2a3c"))  # GFX-116: dark ring, then the white rim, then the water
	PlaceArt.ellipse(self, at, Vector2(10, 6), Color("f4f8ff"))
	PlaceArt.ellipse(self, at, Vector2(7.5, 4.5), Color("1f3a5c"))
	PlaceArt.ellipse(self, at + Vector2(-1.5, -1.5), Vector2(3, 1.5), Color("3c6a9a"))
	PlaceArt.ellipse(self, at + Vector2(15, 3), Vector2(6, 3.5), Color("dfe9f4"))  # a small snow mound beside it
	PlaceArt.ellipse(self, at + Vector2(14, 2), Vector2(4.5, 2.5), Color("ffffff"))


func _draw_jetty_vertical(r: Rect2, toward: int, winter: bool) -> void:
	var w := maxf(18.0, r.size.x)
	var box := Rect2(r.get_center().x - w / 2.0, r.position.y, w, r.size.y)
	var plank := Color("a07a4c")
	var gap := Color("4a3524")
	var rail := Color("5a4028")
	draw_rect(box, plank)
	var y := box.position.y
	while y < box.end.y:
		draw_rect(Rect2(box.position.x, y + 3.0, box.size.x, 1.0), gap)
		y += 4.0
	draw_rect(Rect2(box.position.x, box.position.y, 2.0, box.size.y), rail)
	draw_rect(Rect2(box.end.x - 2.0, box.position.y, 2.0, box.size.y), rail)
	if winter:
		draw_rect(Rect2(box.position.x + 2.0, box.position.y, box.size.x - 4.0, 2.0), Color("f4f8ff"))
	var tip_y := box.position.y if toward < 0 else box.end.y
	for dy: float in [2.0, 14.0]:
		var yy := tip_y + (dy if toward < 0 else -dy)
		draw_rect(Rect2(box.position.x - 2.0, yy - 2.0, 4.0, 4.0), gap.darkened(0.3))
		draw_rect(Rect2(box.end.x - 2.0, yy - 2.0, 4.0, 4.0), gap.darkened(0.3))


## Planks across a stream where `crossing` (its overlap with `path_rect`) is, laid along the path's direction.
## GFX-112: the road surface (ruts, slabs, planks, puddles, tufts) over one path rect.
## GFX-185: the walked dirt road: wandering verge and bed (the path texture mapped onto the bed), broken ruts, verge tufts.
func _draw_dirt_road(rect: Rect2, base: Color, ptex: Texture2D, snowy: bool) -> void:
	var rmap: Dictionary = _region.get("map", {})
	var straight: Array[Rect2] = []
	for lm: Dictionary in rmap.get("landmarks", []):
		if str(lm.get("kind", "")) == "stream":
			var sz: Array = lm["size"]
			var c: Array = lm["pos"]
			straight.append(Rect2(float(c[0]) - float(sz[0]) * 0.5, float(c[1]) - float(sz[1]) * 0.5, float(sz[0]), float(sz[1])))
	for pl: Dictionary in _region.get("places", []):
		var psz: Array = pl.get("size", [64, 64])
		var pc := Vector2(float(pl["pos"][0]), float(pl["pos"][1]))
		straight.append(Rect2(pc - Vector2(float(psz[0]), float(psz[1])) / 2.0, Vector2(float(psz[0]), float(psz[1]))))
	var joins: Array[Rect2] = []
	for r in rmap.get("paths", []):
		joins.append(Rect2(r[0], r[1], r[2], r[3]))
	var dseed := hash("%s|%s|dirtroad" % [_region.get("id", ""), rect])
	var road := Scenery.dirt_road(rect, dseed, 3.5, straight, Rect2(Vector2.ZERO, map_size), joins)
	var grass := Color(map_grass_color())
	draw_colored_polygon(road["verge"], base.darkened(0.15).lerp(grass, 0.25))
	var bed: PackedVector2Array = road["bed"]
	var uvs := PackedVector2Array()
	for q in bed:
		uvs.append((q - rect.position) / rect.size)
	draw_colored_polygon(bed, Color.WHITE, uvs, ptex)
	var rut_col := base.darkened(0.2)
	if snowy:
		draw_colored_polygon(bed, Color(0.9, 0.93, 0.97, 0.45))
		rut_col = Color(0.5, 0.47, 0.43, 0.8)
	for rut: PackedVector2Array in road["ruts"]:
		draw_polyline(rut, rut_col, 1.0)
	var tuft := grass.darkened(0.1)
	for tf: Dictionary in road["tufts"]:
		var tp: Vector2 = (tf["pos"] as Vector2).floor()
		var th: float = float(tf["h"])
		draw_line(tp, tp + Vector2(0, -th), tuft, 1.0)
		draw_line(tp + Vector2(1, 0), tp + Vector2(2, -th + 1.0), tuft.lightened(0.12), 1.0)


func _draw_road(rect: Rect2, base: Color, snowy: bool) -> void:
	var rmap: Dictionary = _region.get("map", {})
	if str(rmap.get("ground_style", "grass")) == "bog" and str(rmap.get("water", "clear")) == "murky":
		var vseed := hash("%s|%s|bogroad" % [_region.get("id", ""), rect])
		var vertical := rect.size.x < rect.size.y
		var bed := Scenery.bog_bed_rect(rect)  # GFX-156: a raised, wobbling bed with mud verges either side, never a full-width floor
		var verge := Color(0.82, 0.86, 0.9, 0.85) if snowy else base.darkened(0.3)
		draw_colored_polygon(Scenery.ragged_outline(rect, vseed, 3.0, 2.0), verge)
		draw_colored_polygon(Scenery.bog_bed_polygon(rect, vseed + 1), Color("34475a") if snowy else _bog_water().darkened(0.3))  # winter: dark ice, never open water
		for pud: Rect2 in Scenery.bog_puddles(rect, vseed + 2):
			draw_rect(pud, Color("34475a") if snowy else _bog_water().darkened(0.15))
		if snowy:
			var crng := RandomNumberGenerator.new()
			crng.seed = hash("%s|%s|ice" % [_region.get("id", ""), rect])
			var along := (bed.size.y if vertical else bed.size.x)
			var cp := 0.0
			while cp < along - 8.0:
				var across := crng.randf_range(1.0, (bed.size.x if vertical else bed.size.y) - 2.0)
				var clen := crng.randf_range(6.0, 14.0)
				var a := bed.position + (Vector2(across, cp) if vertical else Vector2(cp, across))
				var b := a + (Vector2(crng.randf_range(-2.0, 2.0), clen) if vertical else Vector2(clen, crng.randf_range(-2.0, 2.0)))
				draw_line(a, b, Color("b9cde0"), 1.0)
				cp += crng.randf_range(10.0, 26.0)
	if str(rmap.get("ground_style", "")) == "scree":  # GFX-164: a darker grit verge (snow banked in winter) with a wobbling edge under the trail bed
		var gdark := Color(String(rmap.get("ground", "6b6b6b")))
		var vseed2 := hash("%s|%s|screeverge" % [_region.get("id", ""), rect])
		var verge_pts := Scenery.trail_edge_polygon(rect, vseed2, 1.5, 3.0)  # GFX-167: both verge edges wobble, not a straight band
		draw_colored_polygon(verge_pts, Color(0.86, 0.9, 0.95, 0.9) if snowy else gdark.darkened(0.22))
		var road := Scenery.stone_road(rect, vseed2 + 1)  # GFX-172: a wandering bed (+-4 px) with irregular flagstones, earth gaps and a verge
		var bed_col := Color("dfe6ee") if snowy else Scenery.scree_bed_color(gdark)
		draw_colored_polygon(road["bed"], bed_col.darkened(0.1) if not snowy else bed_col)
		for st: Dictionary in road["stones"]:
			var spts: PackedVector2Array = st["poly"]
			var sh: float = st["shade"]
			var sc := base.lightened(0.05 * sh) if sh >= 0.0 else base.darkened(-0.07 * sh)
			if snowy:
				sc = sc.lerp(Color("dfe6ee"), 0.55)
			draw_colored_polygon(spts, sc)
			var ctr := Vector2.ZERO
			for sp in spts:
				ctr += sp
			ctr /= float(spts.size())
			for si in spts.size():
				var e0 := spts[si]
				var e1 := spts[(si + 1) % spts.size()]
				var em := (e0 + e1) * 0.5 - ctr
				if em.y + em.x * 0.5 > 0.5:
					draw_line(e0, e1, base.darkened(0.28), 1.0)
				elif em.y < -0.5 and snowy:
					draw_line(e0, e1, Color(0.93, 0.95, 1.0, 0.85), 1.0)
				elif em.y < -0.5:
					draw_line(e0, e1, sc.lightened(0.12), 1.0)
		if snowy:  # trampled grey-brown slush along the middle instead of grey blocks
			var slush := Scenery.trail_edge_polygon(rect, vseed2 + 2, minf(rect.size.y if rect.size.x >= rect.size.y else rect.size.x, 60.0) * 0.33, 2.0)
			draw_colored_polygon(slush, Color(0.5, 0.47, 0.43, 0.75))
	if bool(rmap.get("moss_path", false)):  # GFX-170: moss on the stones, grass tufts at both edges
		var mseed := hash("%s|%s|moss" % [_region.get("id", ""), rect])
		var moss := Color("5f7d52") if not snowy else Color("6f8466")
		for mr: Rect2 in Scenery.moss_patches(rect, mseed):
			draw_rect(mr, Color(moss, 0.55 if snowy else 0.7))
		var tuft := Color(map_grass_color()).darkened(0.1)
		for tf: Dictionary in Scenery.verge_tufts(rect, mseed):
			var tp: Vector2 = (tf["pos"] as Vector2).floor()
			var th: float = float(tf["h"])
			draw_line(tp, tp + Vector2(0, -th), tuft, 1.0)
			draw_line(tp + Vector2(1, 0), tp + Vector2(2, -th + 1.0), tuft.lightened(0.12), 1.0)
	for t: Dictionary in Scenery.path_tiles(_region, rect, _weather_kind, snowy):
		var r: Rect2 = t["rect"]
		var shade: float = t["shade"]
		var c := base
		match str(t["kind"]):
			"grit":
				pass  # GFX-167: the bed is one wobbling polygon drawn before the tiles
			"flag_poly":
				continue  # GFX-172: scree flagstones come from Scenery.stone_road
				c = Scenery.paving_shade(base, hash("%s|%d|%d" % [_region.get("id", ""), int(r.position.x), int(r.position.y)]))
				if snowy and str(rmap.get("ground_style", "")) == "scree":
					c = c.lerp(Color("dfe6ee"), 0.55)  # GFX-167: flags half buried in snow
				var pts: PackedVector2Array = t["points"]
				draw_colored_polygon(pts, c)
				for pi in 4:  # a lit top: the lower and right edges get the dark line
					if pi == 1 or pi == 2:
						draw_line(pts[pi], pts[(pi + 1) % 4], base.darkened(0.25), 1.0)
				if snowy:
					draw_line(pts[0], pts[1], Color(0.93, 0.95, 1.0, 0.85), 2.0)
			"slab":
				if str(rmap.get("ground_style", "")) == "scree":
					continue  # GFX-172: scree flagstones come from Scenery.stone_road
				var tr: Rect2 = t["rect"]
				c = Scenery.paving_shade(base, hash("%s|%d|%d" % [_region.get("id", ""), int(tr.position.x), int(tr.position.y)]))
				if t["flag"] == "gap":  # GFX-122: a worn, lighter slab, never a dark hole
					c = base.lightened(0.07)
				if t["flag"] == "main":
					c = c.lightened(0.1)  # GFX-126: worn pale street slabs
				if snowy and str(rmap.get("ground_style", "")) == "scree":
					c = c.lerp(Color("dfe6ee"), 0.55)  # GFX-167: flags half buried in snow
				draw_rect(r, c)
				if str(rmap.get("ground_style", "")) == "scree":  # GFX-149: a lit top, dark line on the lower and right edges only
					draw_line(Vector2(r.position.x, r.end.y - 0.5), Vector2(r.end.x, r.end.y - 0.5), base.darkened(0.25), 1.0)
					draw_line(Vector2(r.end.x - 0.5, r.position.y), Vector2(r.end.x - 0.5, r.end.y), base.darkened(0.25), 1.0)
				else:
					draw_rect(r, base.darkened(0.2), false, 1.0)
				if t["flag"] == "crack":
					draw_line(r.position + Vector2(2, 2), r.end - Vector2(2, 2), base.darkened(0.4), 1.0)
			"plank":
				c = Color("7a5a38").lightened(0.06 * shade) if shade >= 0.0 else Color("7a5a38").darkened(-0.1 * shade)
				if t["flag"] == "missing":  # GFX-146: a rotted-away board shows murky water, never black
					draw_rect(r, _bog_water().darkened(0.3))
					continue
				if t["flag"] == "dark":
					c = c.darkened(0.15)
				elif t["flag"] == "grey":
					c = c.lerp(Color("8a8878"), 0.45)  # GFX-436
				draw_rect(r, c)
				draw_rect(Rect2(r.position, Vector2(r.size.x, 1.0)) if r.size.x >= r.size.y else Rect2(r.position, Vector2(1.0, r.size.y)), c.lightened(0.15))
				if posmod(hash(Vector2i(r.position)), 23) == 0:  # GFX-177: a post sunk in mud at intervals
					var pp := r.position + Vector2(0, r.size.y)
					draw_rect(Rect2(pp + Vector2(-1, -1), Vector2(5, 3)), Color(0.14, 0.17, 0.1, 0.8))
					draw_rect(Rect2(pp + Vector2(0, -4), Vector2(3, 6)), Color("3a2a1a"))
					draw_rect(Rect2(pp + Vector2(0, -4), Vector2(3, 1)), Color("6a5030"))
				if snowy and shade > -0.3:  # GFX-152: a snow cap on most boards
					draw_rect(Rect2(r.position, Vector2(r.size.x, 2.0)) if rect.size.x >= rect.size.y else Rect2(r.position, Vector2(2.0, r.size.y)), Color(0.93, 0.95, 1.0, 0.85))
			"mud":
				pass  # GFX-156: the verge is one ragged fill drawn before the tiles
			"stub":
				draw_rect(r, Color("7a5a38").darkened(0.3))
			"piling":
				if snowy:  # GFX-440: a darker post with a thin ice rim, so it still reads against the snow
					draw_rect(r.grow(1.0), Color(0.72, 0.84, 0.93, 0.85))
					draw_rect(r, Color("150e08"))
					draw_rect(Rect2(r.position, Vector2(r.size.x, 1.0)), Color(0.93, 0.95, 1.0, 0.9))
				else:
					draw_rect(r, Color("2b2118"))
			"rut", "edge":
				if str(rmap.get("ground_style", "grass")) in ["grass", "litter"]:
					continue  # GFX-185: Scenery.dirt_road draws the ruts and verge
				draw_rect(r, base.darkened(0.45 if t["flag"] == "gutter" else (0.15 if t["flag"] == "slush" else (0.22 if t["kind"] == "rut" else 0.12))))
			"puddle":
				draw_rect(r, Color(0.5, 0.6, 0.7, 0.7) if t["flag"] == "sky" else Color(0.2, 0.26, 0.3, 0.8))
			"pebble":
				draw_rect(r, base.lightened(0.18) if shade > 0.0 else base.darkened(0.3))
			"print":
				draw_rect(r, base.darkened(0.15))
			"tuft":
				var g := Color(map_grass_color())
				var tc := g.lightened(0.1) if shade > 0.0 else g
				var tf := str(t["flag"])
				if tf == "bent" or tf == "seed":  # GFX-162: reed tuft shapes along the marsh road verge
					var tb := r.position + Vector2(r.size.x * 0.5, r.size.y)
					draw_line(tb, tb + Vector2(0, -4), tc, 1.0)
					draw_line(tb + Vector2(-1, 0), tb + Vector2(-2, -3), tc, 1.0)
					if tf == "bent":
						draw_line(tb + Vector2(0, -4), tb + Vector2(2, -4), tc, 1.0)
					else:
						draw_rect(Rect2(tb + Vector2(-1, -6), Vector2(2, 3)), Color("6b4a2a"))
				else:
					draw_rect(r, tc)
		if snowy and str(t["kind"]) in ["edge", "tuft", "slab"]:
			var cap := Color(0.93, 0.95, 1.0, 0.8)
			if t["flag"] == "main" and rect.size.x < rect.size.y:  # GFX-128: no rungs across a north-south street
				draw_rect(Rect2(r.position, Vector2(minf(2.0, r.size.x), r.size.y)), Color(cap, 0.45))
			else:
				draw_rect(Rect2(r.position, Vector2(r.size.x, minf(2.0, r.size.y))), cap)
	if str(rmap.get("ground_style", "grass")) in ["grass", "litter"] or (str(rmap.get("ground_style", "")) == "bog" and str(rmap.get("water", "clear")) != "murky"):
		var gcol := Color(map_grass_color())
		var snow := Color(0.93, 0.95, 1.0)
		for v: Rect2 in Scenery.road_verge(rect, hash("%s|%s|verge" % [_region.get("id", ""), rect]), _region):
			if rect.encloses(v):
				draw_rect(v, snow if snowy else gcol)
			else:
				draw_rect(v, base)
				if snowy:  # a 2-4 px snow bank along the verge
					draw_colored_polygon(Scenery.snow_bank(v, hash("%s|%s|bank" % [_region.get("id", ""), v])), Color(snow, 0.9))


## GFX-560: a solid plank platform over a boardwalk joint: boards across, a dark frame, a lit top edge and four sunk corner posts.
func _draw_boardwalk_landing(r: Rect2, snowy: bool) -> void:
	var wood := Color("7a5a38")
	draw_rect(r.grow(2.0), Color("2b2118"))
	var y := r.position.y
	var i := 0
	while y < r.end.y:
		var h := minf(7.0, r.end.y - y)
		var c := wood.lightened(0.05 * float(i % 3)) if i % 5 != 3 else wood.darkened(0.12)
		draw_rect(Rect2(r.position.x, y, r.size.x, h - 1.0), c)
		draw_rect(Rect2(r.position.x, y, r.size.x, 1.0), c.lightened(0.15))
		y += 7.0
		i += 1
	if snowy:
		draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 2.0), Color(0.93, 0.95, 1.0, 0.85))
	for pp: Vector2 in [r.position, Vector2(r.end.x - 4.0, r.position.y), Vector2(r.position.x, r.end.y - 7.0), Vector2(r.end.x - 4.0, r.end.y - 7.0)]:
		draw_rect(Rect2(pp + Vector2(-1, -1), Vector2(6, 8)), Color("2b2118"))
		draw_rect(Rect2(pp, Vector2(4, 2)), Color("6a5030"))


## GFX-146: the murky region water colour (boardwalk gaps and missing boards show it, darkened by the caller).
func _bog_water() -> Color:
	return Color(String(PlaceLooks.WATER_TINTS.get(String(_region.get("map", {}).get("water", "clear")), "3f7fa8")))


func map_grass_color() -> String:
	return str(_region.get("map", {}).get("decor", {}).get("grass_color", "4f7a3a"))


## The plank bridge wherever a path crosses the stream `r`.
func _draw_bridges(r: Rect2) -> void:
	for pr: Array in _region.get("map", {}).get("paths", []):
		var path_rect := Rect2(pr[0], pr[1], pr[2], pr[3])
		if path_rect.intersects(r):
			_draw_bridge(r.intersection(path_rect), path_rect)


func _draw_bridge(crossing: Rect2, path_rect: Rect2) -> void:
	var span := crossing.grow(4.0)
	draw_rect(span, Color("8a6a44"))
	var along_x := path_rect.size.x >= path_rect.size.y
	var pos := span.position.x if along_x else span.position.y
	var end := span.end.x if along_x else span.end.y
	while pos < end:
		if along_x:
			draw_line(Vector2(pos, span.position.y), Vector2(pos, span.end.y), Color("5a4028"), 2.0)
		else:
			draw_line(Vector2(span.position.x, pos), Vector2(span.end.x, pos), Color("5a4028"), 2.0)
		pos += 8.0
	draw_rect(span, Color("4a3524"), false, 2.0)


## GFX-037/041: a tree by season and kind (round, pine, willow, dead, bamboo).
func _draw_tree(p: Vector2, k: float, base: Color, kind: String = "round") -> void:
	var seed_value := int(p.x) * 7 + int(p.y) * 13
	var blossoms_ok: bool = bool(_region.get("map", {}).get("decor", {}).get("blossoms", true))
	var lush_dead: bool = bool(_region.get("map", {}).get("decor", {}).get("lush_dead", false))
	var look := Scenery.tree_look(_season, seed_value, base, kind, blossoms_ok, lush_dead)
	var c: Color = look["canopy"]
	var ground_season := GroundTiles.ground_season(_season, _region.get("map", {}))
	if Scenery.tree_shadow(ground_season, bool(look["bare"])) == "foot":
		_draw_foot_shadow(p, k, ground_season == "Winter")
	else:
		_draw_tree_shade(p, k, kind)
	if look["bare"]:
		_draw_tree_bare(p, k, c, bool(look["snow"]), kind == "dead")
		return
	if kind == "dead":  # GFX-314: leafed in lush seasons
		_draw_tree_round(p, k, c, look, seed_value)
		return
	match kind:
		"pine", "fir":
			_draw_tree_pine(p, k, c, bool(look["snow"]))
		"bamboo":
			_draw_tree_bamboo(p, k, c)
		"willow":
			_draw_tree_round(p, k, c, look, seed_value)
			for i in 6:
				var sx := (i - 2.5) * 6.0
				var len := 14.0 + fposmod(seed_value * (i + 3), 9.0)
				draw_line(p + Vector2(sx, -4) * k, p + Vector2(sx * 1.1, -4.0 + len) * k, c.darkened(0.2), 1.0)
		_:
			_draw_tree_round(p, k, c, look, seed_value)


## GFX-163: a small flat ground-tinted shade ellipse of the given width.
func _draw_blob_shade(c: Vector2, w: float) -> void:
	var ground := Color(String(_region.get("map", {}).get("ground", "4d6b3c")))
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * float(i) / 16.0
		pts.append(c + Vector2(cos(a) * w / 2.0, sin(a) * w * 0.2))
	draw_colored_polygon(pts, Color(ground.darkened(0.55), 0.22))


## GFX-163: a flattened ellipse at the trunk foot, offset for the light, ground darkened (no grey bubble).
func _draw_tree_shade(p: Vector2, k: float, kind: String) -> void:
	var ground := Color(String(_region.get("map", {}).get("ground", "4d6b3c")))
	var w := Scenery.shadow_width(kind, k) * (0.7 if kind == "round" else 1.0)  # GFX-183: follows the trunk
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * float(i) / 20.0
		pts.append(p + Vector2(4, 15) * k + Vector2(cos(a) * w / 2.0, sin(a) * w * 0.2))
	draw_colored_polygon(pts, Color(ground.darkened(0.55), 0.22))


## GFX-049: bare trees get a flat ellipse at the trunk foot (ground shade darkened), not a round dark blot.
func _draw_foot_shadow(p: Vector2, k: float, snow: bool = false) -> void:
	var ground := Color(String(_region.get("map", {}).get("ground", "4d6b3c")))
	if snow:  # GFX-114: a snow-blue foot, not a dark coin on white
		ground = Color("9fb0c2")
	var w := 22.0 * k
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * float(i) / 20.0
		pts.append(p + Vector2(0, 15) * k + Vector2(cos(a) * w / 2.0, sin(a) * w * 0.15))
	draw_colored_polygon(pts, Color(ground, 0.35) if snow else Color(ground.darkened(0.45), 0.22))


func _draw_tree_round(p: Vector2, k: float, c: Color, look: Dictionary, seed_value: int) -> void:
	var lay := Scenery.round_tree_layout(seed_value)  # GFX-183: trunk, 3-5 lobes, lit rim, seeded size/lean
	var q: float = k * float(lay["scale"])
	var lean: float = float(lay["lean"])
	var tw: float = float(lay["trunk_w"])
	var th: float = float(lay["trunk_h"])
	var bark := Color("4a3524")
	var foot := p + Vector2(lean * 0.5, 16.0 * q)
	draw_rect(Rect2(foot + Vector2(-tw / 2.0, -th * q), Vector2(tw, th * q)), bark)
	draw_rect(Rect2(foot + Vector2(-tw / 2.0, -th * q), Vector2(maxf(1.0, tw * 0.4), th * q)), bark.lightened(0.18))
	var lobes: Array = lay["lobes"]
	for lobe: Dictionary in lobes:  # the dark underside first
		var lc: Vector2 = lobe["c"]
		draw_circle(p + (lc + Vector2(lean, 1.5)) * q, float(lobe["r"]) * q, c.darkened(0.3))
	for i in lobes.size():
		var lobe: Dictionary = lobes[i]
		var lc: Vector2 = lobe["c"]
		draw_circle(p + (lc + Vector2(lean, 0.0)) * q, float(lobe["r"]) * q, c.darkened(0.12 * float(i % 2)))
	for lobe: Dictionary in lobes:  # a lit top-left rim
		var lc: Vector2 = lobe["c"]
		draw_arc(p + (lc + Vector2(lean, 0.0)) * q, float(lobe["r"]) * q - 1.0, PI * 1.05, PI * 1.6, 8, c.lightened(0.25), 2.0)
	for i in int(look["blossoms"]):
		var o := Vector2(fposmod(seed_value * (i + 3), 29.0) - 14.0, fposmod(seed_value * (i + 5), 25.0) - 22.0)
		draw_rect(Rect2(p + o * k, Vector2(3, 3)), Color("f6c6dc"))
	for i in int(look["leaves"]):  # fallen leaves on the ground under the tree
		var o := Vector2(fposmod(seed_value * (i + 2), 37.0) - 18.0, 15.0 + fposmod(seed_value * (i + 7), 6.0))
		draw_rect(Rect2(p + o * k, Vector2(3, 2)), c.darkened(0.1))


func _draw_tree_bare(p: Vector2, k: float, c: Color, snowy: bool, broken_stub: bool) -> void:
	if not _marsh.is_empty() and not snowy:  # GFX-125: a root shadow and a little standing water at the foot
		draw_set_transform(p + Vector2(0, 16) * k, 0.0, Vector2(1.0, 0.3))
		draw_circle(Vector2.ZERO, 14.0 * k, Color(0.05, 0.1, 0.1, 0.4))
		draw_circle(Vector2(5, 0) * k, 8.0 * k, Color(0.12, 0.26, 0.28, 0.8))
		draw_set_transform(Vector2.ZERO)
	# Dead trees (broken_stub): a darker trunk with a 1 px pale bark highlight so they read on dark bog.
	draw_rect(Rect2(p + Vector2(-3, 2) * k, Vector2(6, 14) * k), Color("2a1f16") if broken_stub else Color("4a3524"))
	if broken_stub:
		draw_rect(Rect2(p + Vector2(-3, 2) * k, Vector2(1, 14 * k)), Color("b3a684"))
	var tips: Array[Vector2] = [Vector2(-14, -22), Vector2(0, -30), Vector2(13, -20), Vector2(-8, -12), Vector2(8, -10)]
	if snowy and broken_stub:  # GFX-314: a fuller winter crown, not an antler
		tips.append_array([Vector2(-20, -14), Vector2(19, -13), Vector2(-6, -24), Vector2(7, -25)])
	for tip: Vector2 in tips:
		draw_line(p + Vector2(0, 2) * k, p + tip * k, c, 2.0)
		if snowy:
			draw_rect(Rect2(p + tip * k - Vector2(3, 3), Vector2(6, 3)), Color("f4f8ff"))
	if broken_stub:
		draw_line(p + Vector2(0, 8) * k, p + Vector2(-10, 3) * k, c.darkened(0.2), 3.0)


func _draw_tree_pine(p: Vector2, k: float, c: Color, snowy: bool) -> void:
	draw_rect(Rect2(p + Vector2(-2, 4) * k, Vector2(4, 12) * k), Color("3a2a1c"))
	for tier in 3:
		var top := -34.0 + tier * 11.0
		var half := 8.0 + tier * 5.0
		var pts := PackedVector2Array([p + Vector2(0, top) * k, p + Vector2(half, top + 16.0) * k, p + Vector2(-half, top + 16.0) * k])
		draw_colored_polygon(pts, c.darkened(0.05 * tier))
		draw_line(p + Vector2(0, top) * k, p + Vector2(-half, top + 16.0) * k, c.lightened(0.2), 1.5)
		if snowy:
			draw_line(p + Vector2(-half * 0.5, top + 8.0) * k, p + Vector2(half * 0.5, top + 8.0) * k, Color("f4f8ff"), 2.0)


func _draw_tree_bamboo(p: Vector2, k: float, c: Color) -> void:
	var stalk := c.lightened(0.25)
	for i in 4:
		var x := (i - 1.5) * 6.0
		var h := 26.0 + float((i * 7) % 4) * 6.0
		draw_line(p + Vector2(x, 12) * k, p + Vector2(x, 12.0 - h) * k, stalk, 2.0)
		var y := 6.0
		while y < h:
			draw_rect(Rect2(p + Vector2(x - 2, 12.0 - y) * k, Vector2(4, 1)), stalk.darkened(0.3))
			y += 6.0
		draw_line(p + Vector2(x, 12.0 - h) * k, p + Vector2(x + 5, 15.0 - h) * k, c, 2.0)
		draw_line(p + Vector2(x, 12.0 - h) * k, p + Vector2(x - 5, 15.0 - h) * k, c, 2.0)


## GFX-139: ferns, bushes, mushroom clusters and fallen logs under a grove; snow-covered mounds in winter.
## GFX-186: one merged dark under-canopy shadow per canopy mass (a few overlapping soft ellipses), under the trunks.
func _draw_canopy_shadows() -> void:
	var seen := {}
	var ground := Color(String(_region.get("map", {}).get("ground", "4d6b3c")))
	var snowy := Scenery.is_snowy(_season) and not bool(_region.get("map", {}).get("no_snow", false))
	var col := Color("7f90a4") if snowy else ground.darkened(0.6)
	for d: Dictionary in _decor:
		if not d.has("canopy") or seen.has(d["canopy"]):
			continue
		seen[d["canopy"]] = true
		var c: Vector2 = d["grove_centre"]
		var r: float = d["grove_radius"]
		for layer in 3:
			var rr := r * (1.25 - 0.2 * float(layer))
			var pts := PackedVector2Array()
			for i in 28:
				var a := TAU * float(i) / 28.0
				pts.append(c + Vector2(6, 16) + Vector2(cos(a) * rr, sin(a) * rr * 0.62))
			draw_colored_polygon(pts, Color(col, 0.13))


func _draw_undergrowth(u: Dictionary) -> void:
	var p: Vector2 = u["pos"]
	var k: float = u["scale"]
	var sgn := -1.0 if bool(u.get("flip", false)) else 1.0
	var snowy := Scenery.is_snowy(_season) and not bool(_region.get("map", {}).get("no_snow", false))
	var leaf := Color(String(_region.get("map", {}).get("decor", {}).get("grass_color", "35603f"))).darkened(0.1)
	match String(u["kind"]):
		"fern":
			if snowy:
				draw_colored_polygon(PackedVector2Array([p + Vector2(-6, 3) * k, p + Vector2(-3, -3) * k, p + Vector2(3, -3) * k, p + Vector2(6, 3) * k]), Color("e4ecf2"))
				draw_line(p + Vector2(-5, 3) * k, p + Vector2(5, 3) * k, Color("a9b8c6"), 1.5)
			else:
				for a in [-0.9, -0.45, 0.0, 0.45, 0.9]:
					draw_line(p, p + Vector2(sin(a) * 9.0 * sgn, -cos(a) * 9.0) * k, leaf.lightened(0.1 * absf(a)), 1.5)
		"bush":
			var col := leaf.darkened(0.25) if snowy else leaf.darkened(0.1)  # GFX-407: a dark shrub with a thin snow cap, not a white heap
			draw_circle(p + Vector2(-4, 0) * k, 5.0 * k, col)
			draw_circle(p + Vector2(4, 0) * k, 5.5 * k, col.lightened(0.08))
			draw_circle(p + Vector2(0, -3) * k, 5.0 * k, col.lightened(0.15))
			if snowy:
				draw_line(p + Vector2(-5, -6) * k, p + Vector2(3, -8) * k, Color("e4ecf2"), 1.5)
				draw_line(p + Vector2(3, -5) * k, p + Vector2(8, -3) * k, Color("e4ecf2"), 1.5)
		"mushroom":
			if snowy:
				draw_circle(p, 4.0 * k, Color("dbe5ee"))
				draw_circle(p + Vector2(5, 1) * k, 3.0 * k, Color("e8eff5"))
			else:
				for o: Vector2 in [Vector2(-4, 0), Vector2(3, 1), Vector2(0, -3)]:
					draw_line(p + o * k, p + (o + Vector2(0, 3)) * k, Color("e8e0cc"), 1.5)
					draw_circle(p + o * k, 2.2 * k, Color("b8553a"))
		"reed":
			var rc := Color("d8ecf2") if snowy else leaf.lightened(0.05)
			for x in [-4.0, 0.0, 4.0]:
				draw_line(p + Vector2(x, 4) * k, p + Vector2(x * 0.8 * sgn, -11.0 + absf(x)) * k, rc, 1.5)
			if not snowy:
				draw_rect(Rect2(p + Vector2(-1.5, -14) * k, Vector2(3, 5) * k), Color("6a4a30"))
		"stone":
			var sc := Color("e4ecf2") if snowy else Color("8a8780")
			draw_colored_polygon(PackedVector2Array([p + Vector2(-6, 3) * k, p + Vector2(-4, -3) * k, p + Vector2(3, -4) * k, p + Vector2(7, 3) * k]), sc)
			draw_line(p + Vector2(-4, -3) * k, p + Vector2(3, -4) * k, sc.lightened(0.3), 1.5)
		"log":
			var a := p + Vector2(-13, 0) * k * sgn
			var b := p + Vector2(13, 2) * k * sgn
			draw_line(a, b, Color("4a3524"), 6.0 * k)
			draw_line(a + Vector2(0, -2), b + Vector2(0, -2), Color("6a4e34"), 2.0 * k)
			draw_circle(b, 3.0 * k, Color("8a6a46"))
			if snowy:
				draw_line(a + Vector2(0, -3.5 * k), b + Vector2(0, -3.5 * k), Color("eef3f7"), 3.0 * k)


## GFX-003: a white cap over the top third of a mapped house sprite in Winter.
func _draw_roof_snow(r: Rect2) -> void:
	var w := r.size.x
	var top := r.position.y
	var cap := PackedVector2Array([
		Vector2(r.position.x + w * 0.04, top + r.size.y * 0.36), Vector2(r.position.x + w * 0.12, top + r.size.y * 0.04),
		Vector2(r.position.x + w * 0.88, top + r.size.y * 0.04), Vector2(r.position.x + w * 0.96, top + r.size.y * 0.36),
		Vector2(r.position.x + w * 0.80, top + r.size.y * 0.30), Vector2(r.position.x + w * 0.62, top + r.size.y * 0.38),
		Vector2(r.position.x + w * 0.45, top + r.size.y * 0.30), Vector2(r.position.x + w * 0.28, top + r.size.y * 0.38),
		Vector2(r.position.x + w * 0.16, top + r.size.y * 0.30)])
	draw_colored_polygon(cap, Color("eef3f7"))


## GFX-003: the decor sprite for a region and season, or null (placeholder). Trees map per tree kind.
func _decor_sprite(d: Dictionary) -> Texture2D:
	var kind := str(d["kind"])
	if kind == "tree":
		kind = "tree_" + str(d.get("tree_kind", "round"))
		if _season == "Winter":  # GFX-381: about half of the round trees are bare in Winter (when the region has that sprite)
			var bare := Scenery.winter_tree_kind(str(d.get("tree_kind", "round")), d["pos"], _season, str(_region.get("id", "")), _place_keepouts)
			var bare_tex := Sprites.for_place("decor_tree_" + bare, str(_region.get("id", "")), _season) if bare != "round" else null
			if bare_tex != null and bare != str(d.get("tree_kind", "round")):
				return bare_tex
	elif _season == "Winter" and (kind == "flower" or kind == "grass"):
		return null  # the placeholder shows a frost glint / nothing on snow
	elif kind == "rock" and float(d.get("scale", 1.0)) >= 1.2:  # GFX-488: a region's big stones pick among its rock kinds (small stones stay the alt stone)
		var v := Scenery.rock_variant(_region.get("map", {}).get("decor", {}).get("rock_kinds", []), d["pos"])
		if v != "":
			var vt := Sprites.for_place("decor_rock_" + v, str(_region.get("id", "")), _season)
			if vt != null:
				return vt
	return Sprites.for_place("decor_" + kind, str(_region.get("id", "")), _season)


## GFX-578: a conifer built from the pack pine tile: wide foot tier, two narrower tiers stacked above it.
func _draw_conifer(tex: Texture2D, p: Vector2, z: float) -> void:
	var tiers := Scenery.conifer_tiers("pine", _region.get("map", {}))
	var sz := tex.get_size() * z
	for i in tiers:
		var f := 1.0 - 0.22 * float(i)
		var s := sz * f
		var base_y := p.y - sz.y * 0.5 * float(i)
		draw_texture_rect(tex, Rect2(Vector2(p.x - s.x / 2.0, base_y - s.y), s), false)


func _draw_decor(d: Dictionary) -> void:
	var p: Vector2 = d["pos"]
	var k: float = d["scale"]
	var c: Color = d["color"]
	var tex := _decor_sprite(d)
	if tex != null:
		var z := float(maxi(1, roundi(Sprites.scale() * k)))
		if d["kind"] == "flower":
			z = 1.0  # GFX-417: a pack flower is drawn 1x (16 px), no taller than half a person
		if d["kind"] == "rock":
			z = float(Sprites.scale())  # GFX-334: a pack rock never grows past the pixel scale (no 4x outlined blobs)
			if k < 1.2:  # GFX-377: the small stones of a group are the second pack stone at 1x, so a group has real size variety
				var small := Sprites.for_place("decor_stone_alt", str(_region.get("id", "")), _season)
				if small != null:
					tex = small
					z = 1.0
		var sz := tex.get_size() * z
		if d["kind"] == "tree" and Scenery.conifer_tiers(str(d.get("tree_kind", "round")), _region.get("map", {})) > 1:
			_draw_conifer(tex, p, z)  # GFX-578: stacked pine tiers make a cone, not a lump
			return
		draw_texture_rect(tex, Rect2(p - Vector2(sz.x / 2.0, sz.y), sz), false, Scenery.grass_tint(_season, _region) if d["kind"] == "grass" else Color.WHITE)
		return
	match d["kind"]:
		"tree":
			_draw_tree(p, k, c, String(d.get("tree_kind", "round")))
		"rock":
			var pts := PackedVector2Array([Vector2(-12, 6), Vector2(-9, -5), Vector2(-1, -9), Vector2(10, -4), Vector2(12, 6)])
			for i in pts.size():
				pts[i] = p + pts[i] * k
			draw_colored_polygon(pts, c)
			draw_line(p + Vector2(-9, -5) * k, p + Vector2(-1, -9) * k, c.lightened(0.3), 2.0)
		"grass":
			for x in [-4.0, 0.0, 4.0]:
				draw_line(p + Vector2(x, 4) * k, p + Vector2(x * 1.6, -5 + absf(x) * 0.5) * k, c, 1.5)
		"flower":
			var fl := Scenery.flower_look(_season, c, hash(p))
			if fl["kind"] == "glint":  # GFX-128: no pink blooms on the snow, just a frost glint
				draw_rect(Rect2(p + Vector2(-1, -1), Vector2(2, 2)), fl["color"])
				draw_rect(Rect2(p + Vector2(-2, 0), Vector2(4, 1)), Color(fl["color"], 0.45))
				return
			draw_line(p, p + Vector2(0, 6) * k, Color("4f7a3a") if _season != "Autumn" else Color("7a6a3a"), 1.5)
			for i in 5:
				draw_circle(p + Vector2.from_angle(TAU * i / 5.0) * 3.0 * k, 2.2 * k, fl["color"])
			draw_circle(p, 1.6 * k, Color("f2d24b"))


## GFX-205: cliff faces on the top and right map edges, stone terraces and stair segments of a peak region (draw-only).
func _draw_peak_ground(map: Dictionary) -> void:
	if _peak.is_empty() or (_peak["cliffs"] as Array).is_empty():
		return
	var winter := GroundTiles.ground_season(_season, map) == "Winter"
	var rock := Color(String(map.get("decor", {}).get("rock_color", "a3adb5")))
	_draw_peak_ledge(rock, winter)
	for lp: Vector2 in Scenery.lawn_lantern_spots(_region):  # GFX-567: stone lanterns line the walk from the path to the stair
		PlaceArt.ellipse(self, lp + Vector2(0, 8), Vector2(7, 2.5), Color(0, 0, 0, 0.25))
		SectCourt.draw_stone_lantern(self, lp, Scenery.is_snowy(_season) and not bool(map.get("no_snow", false)))
	for c: Dictionary in _peak["cliffs"]:
		var r: Rect2 = c["rect"]
		var rng := RandomNumberGenerator.new()
		rng.seed = int(c["seed"])
		var top: bool = c["side"] == "top"
		# dark drop shadow on the map side, then a layered grey face
		var shadow := Rect2(r.position.x, r.end.y, r.size.x, 7.0) if top else Rect2(r.position.x - 7.0, r.position.y, 7.0, r.size.y)
		draw_rect(shadow, Color(0.08, 0.1, 0.13, 0.45))
		draw_rect(r, rock.darkened(0.55))
		var layers := 3
		for i in layers:
			var t := float(i) / layers
			var lr := Rect2(r.position.x, r.position.y + r.size.y * t, r.size.x, r.size.y / layers) if top else Rect2(r.position.x + r.size.x * t, r.position.y, r.size.x / layers, r.size.y)
			draw_rect(lr, rock.darkened(0.45 - 0.15 * i))
			# ragged strata notches
			var n := int((r.size.x if top else r.size.y) / 22.0)
			for k in n:
				var off := rng.randf() * (r.size.x if top else r.size.y)
				var nr := Rect2(lr.position.x + off, lr.position.y, 8.0, 2.0) if top else Rect2(lr.position.x, lr.position.y + off, 2.0, 8.0)
				draw_rect(nr.intersection(r), rock.darkened(0.6))
		var lip := Rect2(r.position.x, r.end.y - 3.0, r.size.x, 3.0) if top else Rect2(r.position.x, r.position.y, 3.0, r.size.y)
		draw_rect(lip, Color(0.93, 0.96, 0.98) if winter else rock.lightened(0.25))
	for t: Rect2 in _peak["terraces"]:
		if _draw_rock_cluster(t.grow_individual(0, 10, 0, 6), int(t.position.x * 7.0 + t.position.y), false):
			continue  # GFX-345: a row of pack stones, not a flat grey bar
		draw_rect(Rect2(t.position.x, t.end.y - 2.0, t.size.x, 5.0), Color(0.08, 0.1, 0.13, 0.35))
		draw_rect(t, rock.darkened(0.35))
		draw_rect(Rect2(t.position.x, t.position.y, t.size.x, 4.0), Color(0.93, 0.96, 0.98) if winter else rock.lightened(0.2))
		draw_rect(Rect2(t.position.x, t.position.y + 4.0, t.size.x, 1.0), rock.darkened(0.6))
	for s: Rect2 in _peak["stairs"]:
		draw_rect(s.grow(2.0), Color("5f686e"))
		var treads := 5
		for i in treads:
			var tr := Rect2(s.position.x, s.position.y + s.size.y * float(i) / treads, s.size.x, s.size.y / treads)
			draw_rect(tr, Color("b4bcc0") if i % 2 == 0 else Color("a9b2b6"))
			draw_rect(Rect2(tr.position.x, tr.position.y, tr.size.x, 2.0), Color("dde3e6") if not winter else Color(0.95, 0.98, 1.0))
			draw_rect(Rect2(tr.position.x, tr.end.y - 2.0, tr.size.x, 2.0), Color("6f787e"))


## GFX-210: the rock ledge band north of the road, its stream cascades and the boulders at its foot (draw-only).
func _draw_peak_ledge(rock: Color, winter: bool) -> void:
	# GFX-337: the flat grey ledge bars are gone (pure decoration); the boulders at their foot stay
	for b: Dictionary in _peak.get("boulders", []):
		var p: Vector2 = b["pos"]
		var rad: float = b["r"]
		draw_rect(Rect2(p.x - rad, p.y + rad * 0.5, rad * 2.0, 3.0), Color(0.08, 0.1, 0.13, 0.35))
		draw_circle(p, rad, rock.darkened(0.3))
		draw_arc(p, rad - 0.5, PI * 1.05, PI * 1.75, 10, Color(0.97, 0.99, 1.0) if winter else rock.lightened(0.3), 1.0)  # GFX-223: lit top edge
		draw_circle(p + Vector2(-rad * 0.25, -rad * 0.3), rad * 0.6, Color(0.93, 0.96, 0.98) if winter else rock.lightened(0.12))


## GFX-205: wind-bent pine clusters and the pale mist rows low on the map edges of a peak region.
func _draw_peak_top(map: Dictionary) -> void:
	if _peak.is_empty() or (_peak["cliffs"] as Array).is_empty():
		return
	var base := Color(str(map.get("decor", {}).get("tree_color", "2e5a2a")))
	var snowy := Scenery.is_snowy(_season) and not bool(map.get("no_snow", false))
	for c: Rect2 in _peak.get("cascades", []):
		var cx := c.get_center().x
		for i in 3:
			var cy := c.position.y + 14.0 + float(i) * 11.0
			var hw := c.size.x / 2.0 - 3.0 + float(i) * 2.0
			if snowy:  # GFX-211: a frozen icefall: a darker rim round pale blue-white streaks, so it still reads on the snow
				draw_rect(Rect2(cx - hw - 1.0, cy - 1.0, hw * 2.0 + 2.0, 10.0), Color(0.36, 0.5, 0.62))
				draw_rect(Rect2(cx - hw, cy, hw * 2.0, 8.0), Color(0.82, 0.92, 0.98))
				for sx in [-0.6, -0.1, 0.45]:
					draw_rect(Rect2(cx + hw * sx, cy, 2.0, 8.0), Color(0.62, 0.78, 0.9))
				continue
			draw_rect(Rect2(cx - hw, cy, hw * 2.0, 8.0), Color(0.42, 0.62, 0.74, 0.9))
			draw_rect(Rect2(cx - hw, cy, hw * 2.0, 2.0), Color(0.96, 0.99, 1.0, 0.95))
			draw_rect(Rect2(cx - hw * 0.6, cy + 4.0, hw * 1.2, 2.0), Color(0.9, 0.97, 1.0, 0.7))
	for p: Dictionary in _peak["pines"]:
		draw_set_transform(p["pos"], float(p["lean"]) * 0.22, Vector2.ONE)
		_draw_tree_pine(Vector2.ZERO, 1.05, base, snowy)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for m: Dictionary in _peak["mist"]:
		var r: Rect2 = m["rect"]
		var bands := 5
		for i in bands:
			var a := float(m["alpha"]) * (1.0 - float(i) / bands) * 0.6
			var br := Rect2(r.position.x, r.position.y + r.size.y * float(i) / bands, r.size.x, r.size.y / bands) if r.size.x > r.size.y else Rect2(r.position.x + r.size.x * float(i) / bands, r.position.y, r.size.x / bands, r.size.y)
			draw_rect(br, Color(0.93, 0.96, 1.0, a if r.size.x < r.size.y else a * (float(i) + 1.0) / 2.0))
