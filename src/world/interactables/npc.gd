extends Interactable
## An NPC: a named one from data/npcs.json or a generated one (Npcs.spawn,
## no def), who can be looked at. Talking opens its dialogue: in the dialogue
## window if one listens to EventBus.dialogue_requested, otherwise inline in
## this menu (each line is posted to the message log).
## "Look" also says whether they hate or owe you (RIV-001b, Karma.attitude)
## and which NPC clan they belong to, with their rank or heir title (FAM-009d).
## Eligible partners also offer Court / Propose entries (FAM-002d); disabled
## entries show why (Family.check_court / check_proposal).
## Injured NPCs offer "Treat <name>'s <injury>" (G-007d, Medicine.check_treat_npc)
## and "Look" lists their injuries.
## Orphaned children offer "Adopt <name>" (FAM-003e, Adoption.check_adoption).
## Hostile acts (RIV-001d: humiliate, rob, kill) hide behind a "Turn hostile"
## entry so a stray button press never kills anyone; "Make amends" appears
## while the NPC holds a grudge (Karma.check_act / check_amends reasons).
## NPCs without a dialogue file can be chatted with, and anyone can be given a
## gift from a carried-item picker shown in this menu (FAM-002i).
## Your own children also offer "Teach a technique" and "Give a pill" pickers
## (FAM-004c, Training.check_teach / check_give reasons on disabled entries).
## Idle life (WU-058): NPCs bob and occasionally shuffle a few pixels from
## their home spot, using a local rng seeded from the npc id (never GameState.rng).
## They hold still while a modal is open and while off screen.

## Furthest an NPC strays from home (wander radius + bob stay under this).
const MAX_DRIFT := 10.0
const WANDER_RADIUS := 7.0
const BOB_AMPLITUDE := 1.5
const WALK_SPEED := 5.0

@export var npc_id := ""

## Set when an inline conversation ends, so the menu does not restart it.
var _just_ended := false
## True while the hostile-act entries are shown instead of the normal menu.
var _hostile := false
var _proposing := false
## True while the menu shows the gift picker instead of the main entries.
var _gift_mode := false
## "" (main entries), "teach" or "give": the child pickers (FAM-004c).
var _child_mode := ""
## Where the NPC stands when idle (set in _ready; the world places the node first).
var home := Vector2.ZERO
var _rng := RandomNumberGenerator.new()
var _phase := 0.0
## Where today's spot is (FOLK-017); `home` walks toward it.
var _walk_to := Vector2.ZERO
## Set by the world: npc_id -> today's settled stand (Vector2). Unset in tests: the raw Folk spot is used.
var stand_for: Callable
var _time := 0.0
var _wander := Vector2.ZERO
var _wander_target := Vector2.ZERO
var _wait := 0.0
var _modal_open := false
var _lending := false
var _tea := false
var _oath := false  ## GFX-236: standing at the Sworn-friend oath beside a burner
var _bow := false
var _oath_to := Vector2.LEFT
var _tea_to := Vector2.LEFT
var _tea_frame := 0
var _bubble: EmoteBubble = null
var _lesson_bubble: EmoteBubble = null
const MAX_PIPS := 3
var _pips := 0
var _sworn := false  # GFX-238
var _talk_dot := false
var _on_screen := true
var _dir := "down"
## GFX-320: "?" = not computed yet; see _compute_pool_prefix.
var _pool_prefix := "?"
## GFX-323: the inputs _pool_prefix was computed from (region, sect id, adult); a change recomputes it.
var _in_has := false
var _in_region := ""
var _in_sect := ""
var _in_adult := false
var _in_mortal := false
## PERF-041: cached key strings (see pack_key).
var _named_dir := ""
var _named_key := ""
var _named_down := ""
var _pool_key_prefix := "?"
var _pool_key := ""
var _walk_frame := 0
## GFX-219: the WorkProps activity from the def ("" = none); the villager stays at home while working.
var activity := ""
var _work_frame := 0
## Muted robes for NPCs without a sect, picked by hash(npc_id) (GFX-011).
const CIVILIAN_ROBES := [Color("7d6a55"), Color("5f7a6a"), Color("7a5f6a"), Color("6a6f8a"), Color("8a7a4f"), Color("5a6b78")]


## Named NPCs try "npc_<id>" before the shared "npc" sprite, then the generic place art (GFX-006).
func sprite_keys() -> PackedStringArray:
	return PackedStringArray(["npc_" + npc_id, "npc", "place_" + art_kind])


func _on_modal_changed(is_open: bool) -> void:
	_raw_modal = is_open
	_modal_open = is_open and not _lending
	queue_redraw()


## GFX-225: hearts rising over the villager after a friendship tier-up. Waits while any card is up.
const HEARTS_COUNT := 4
const HEARTS_LIFE := 1.2
const HEARTS_STILL := 0.8
const HEARTS_DELAY := 0.3
var _raw_modal := false
var _hearts_pending := false
var _hearts_wait := 0.0
var _hearts_t := -1.0


func _on_friend_tier_up(id: String, _tier: int) -> void:
	if id == npc_id and npc_id != "":
		_hearts_pending = true
		_hearts_wait = 0.0


## Whether the hearts are waiting for a card to close, and whether they are playing (public for tests).
func hearts_pending() -> bool:
	return _hearts_pending


func hearts_playing() -> bool:
	return _hearts_t >= 0.0


## Advances the hearts effect by delta seconds (public for tests).
func hearts_tick(delta: float) -> void:
	if _hearts_pending:
		if not _raw_modal:
			_hearts_wait += delta
		if _hearts_wait >= HEARTS_DELAY and not _raw_modal:  # the lend card has had time to appear and close
			_hearts_pending = false
			_hearts_t = 0.0
			_redraw_label()
	elif _hearts_t >= 0.0:
		var life := HEARTS_STILL if MotionFx.reduced() else HEARTS_LIFE
		var flash_before := int(_hearts_t * 10.0)
		_hearts_t += delta
		if _hearts_t >= life:
			_hearts_t = -1.0
			_redraw_label()
		elif int(_hearts_t * 10.0) != flash_before and _hearts_t < 0.4:
			_redraw_label()
	else:
		return
	queue_redraw()


## The pip flash: bright on alternate tenths of a second for the first 0.4 s of the effect.
func pip_flash() -> bool:
	return _hearts_t >= 0.0 and _hearts_t < 0.4 and int(_hearts_t * 10.0) % 2 == 0


func _process(delta: float) -> void:
	hearts_tick(delta)


## GFX-227: one 7 x 6 pixel heart (outline, fill, 1 px highlight), 2 px per dot, at the top-left `at`.
const HEART_ROWS: PackedStringArray = [".OO.OO.", "OHRRRRO", "ORRRRRO", ".ORRRO.", "..ORO..", "...O..."]
const HEART_RISE := 28.0
const HEART_TOP := -48.0  # above the name strip, not beside it
## GFX-231: each dot is 4 px (2x the first hearts) and a heart pops from 0.6 to 1.0 over 0.15 s.
const HEART_PX := 4.0
const HEART_POP_FROM := 0.6
const HEART_POP_TIME := 0.15


## GFX-231: the pop scale `age` seconds after a heart appears (0.6 at 0, 1.0 from 0.15 s on).
static func heart_pop(age: float) -> float:
	return lerpf(HEART_POP_FROM, 1.0, clampf(age / HEART_POP_TIME, 0.0, 1.0))


func _draw_pixel_heart(at: Vector2, alpha: float, k: float = 1.0) -> void:
	var colors := {"O": Color(0.55, 0.1, 0.2, alpha), "R": Color(0.93, 0.3, 0.4, alpha), "H": Color(1.0, 0.8, 0.85, alpha)}
	for y in HEART_ROWS.size():
		for x in 7:
			var ch := HEART_ROWS[y].substr(x, 1)
			if colors.has(ch):
				draw_rect(Rect2(at + Vector2(x, y) * HEART_PX * k, Vector2(HEART_PX, HEART_PX) * k), colors[ch])


func _draw_hearts() -> void:
	if _hearts_t < 0.0:
		return
	var reduced := MotionFx.reduced()
	var life := HEARTS_STILL if reduced else HEARTS_LIFE
	for i in HEARTS_COUNT:
		var start := 0.0 if reduced else float(i) * 0.12
		var t := (_hearts_t - start) / (life - start)
		if t < 0.0 or t > 1.0:
			continue
		var rise := 0.0 if reduced else t * HEART_RISE
		var alpha := 1.0 if reduced else clampf(2.0 * (1.0 - t), 0.0, 1.0)
		var pitch := 9.0 * HEART_PX
		var x := size.x / 2.0 - float(HEARTS_COUNT) * pitch / 2.0 + float(i) * pitch + (0.0 if reduced else sin(t * 5.0 + float(i)) * 2.0)
		var k := 1.0 if reduced else heart_pop(_hearts_t - start)
		var top := Vector2(roundf(x), roundf(HEART_TOP - rise))
		_draw_pixel_heart(top + Vector2(7.0, 6.0) * HEART_PX * (1.0 - k) / 2.0, alpha, k)


## GFX-221: while the player helps this villager the prop keeps swinging under the modal card.
func set_lending(on: bool) -> void:
	_lending = on
	if on:
		_modal_open = false
	queue_redraw()


## GFX-226: tea with the player at `toward` (a world point): the villager keeps still at home, and a low table
## with a steaming cup is drawn between them (two steam frames; reduce_motion keeps the first).
func set_tea(on: bool, toward: Vector2 = Vector2.ZERO) -> void:
	_tea = on
	if on:
		set_lending(true)
		var d := toward - position
		_tea_to = d if d.length() > 1.0 else Vector2.LEFT
		_wander = Vector2.ZERO
		_wander_target = Vector2.ZERO
		position = home
		_dir = "right" if _tea_to.x > 0.0 else "left"
		_walk_frame = 0
	else:
		_dir = "down"
		set_lending(false)
	_tea_frame = 0
	queue_redraw()


## GFX-236: the oath with the player at `toward` (a world point): still, facing them, a burner between.
func set_oath(on: bool, toward: Vector2 = Vector2.ZERO) -> void:
	_oath = on
	_bow = false
	if on:
		set_lending(true)
		var d := toward - position
		_oath_to = d if d.length() > 1.0 else Vector2.LEFT
		_wander = Vector2.ZERO
		_wander_target = Vector2.ZERO
		position = home
		_dir = "right" if _oath_to.x > 0.0 else "left"
		_walk_frame = 0
	else:
		_dir = "down"
		set_lending(false)
	queue_redraw()


func is_oath() -> bool:
	return _oath


## GFX-236: lowers the body 2 art px for the oath bow.
func set_bow(on: bool) -> void:
	if _bow != on:
		_bow = on
		queue_redraw()


func is_tea() -> bool:
	return _tea


## GFX-228: sits (legs folded, body lower) for as long as the tea card is up.
func is_seated() -> bool:
	return _tea


func _ready() -> void:
	add_to_group("npc")
	super._ready()
	if npc_id != "" and GameState.data != null and GameState.data.npcs.has(npc_id):  # GFX-264
		var aura := FriendAura.new()
		aura.npc_id = npc_id
		aura.name = "FriendAura"
		aura.show_behind_parent = true
		aura.position = FriendAura.foot_offset(size)
		add_child(aura)
	home = position
	_walk_to = home
	_visiting = GameState.player != null and npc_id != "" and GameState.visitor_today() == npc_id
	var h := hash(npc_id)
	_rng.seed = h
	_phase = float(absi(h) % 628) / 100.0
	_wait = _rng.randf_range(1.0, 4.0)
	if GameState.data != null and GameState.data.npcs.has(npc_id):
		activity = String((GameState.data.npcs[npc_id] as Dictionary).get("activity", ""))
		if not WorkProps.is_valid(activity):
			activity = ""
	EventBus.ui_modal_changed.connect(_on_modal_changed)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	GameClock.days_advanced.connect(_on_day_redraw)  # WU-482: the birthday marker
	EventBus.npc_reaction.connect(_on_reaction)  # WU-486
	EventBus.ui_modal_changed.connect(_on_modal_for_bubble)
	GameClock.days_advanced.connect(_on_day_for_bubble)
	refresh_lesson_bubble.call_deferred()
	EventBus.player_changed.connect(_on_player_for_pips)
	EventBus.friend_tier_up.connect(_on_friend_tier_up)  # GFX-225
	refresh_pips.call_deferred()
	if npc_id != "" and GameState.data != null and GameState.data.npcs.has(npc_id):
		GameClock.days_advanced.connect(_on_days_advanced)
	var notifier := VisibleOnScreenNotifier2D.new()
	notifier.rect = Rect2(-size / 2.0 - Vector2(MAX_DRIFT, MAX_DRIFT), size + Vector2(MAX_DRIFT, MAX_DRIFT) * 2.0)
	notifier.screen_entered.connect(func(): _on_screen = true)
	notifier.screen_exited.connect(func(): _on_screen = false)
	add_child(notifier)


## WU-486: show an emote bubble of `kind` 22 px above the head when it is this villager's; `seconds` for tests.
func _on_reaction(id: String, kind: String, seconds: float = 1.6) -> void:
	if id != npc_id or npc_id == "":
		return
	if _bubble != null and is_instance_valid(_bubble):
		_bubble.queue_free()
	_bubble = EmoteBubble.make(kind, seconds)
	_bubble.base_position = Vector2(size.x / 2.0, -22.0 + 16.0)
	_bubble.tree_exited.connect(func() -> void:
		queue_redraw()
		if is_inside_tree():
			refresh_lesson_bubble())
	add_child(_bubble)
	refresh_lesson_bubble()
	queue_redraw()


func _on_modal_for_bubble(_open: bool) -> void:
	refresh_lesson_bubble.call_deferred()


func _on_day_for_bubble(_days: int) -> void:
	refresh_lesson_bubble.call_deferred()


## WU-486: true while a timed emote bubble shows (the cake marker hides meanwhile).
func has_bubble() -> bool:
	return _bubble != null and is_instance_valid(_bubble) and not _bubble.is_queued_for_deletion()


## WU-486: this named friend has a lesson waiting for the player here (due at their tier, not yet taught today).
func lesson_waiting() -> bool:
	if GameState.player == null or GameState.data == null or not GameState.data.npcs.has(npc_id):
		return false
	if Folk.taught_today(npc_id, GameState.player.lessons_taught, GameClock.total_days):
		return false
	var tier := Folk.tier_index(GameState.data, int(GameState.npc_favor.get(npc_id, 0)))
	return not Folk.due_lessons(GameState.data, npc_id, tier, GameState.player.lessons_taught).is_empty()


## GFX-249: this villager holds a pending FOLK-046 news reaction (cleared by the talk that plays it).
func news_waiting() -> bool:
	return GameState.player != null and FolkNews.has_pending(GameState.player, npc_id, GameState.data, GameClock.total_days)  # FOLK-050 also covers their own news


## WU-629: their own good news is pending (a rising star instead of the news banner).
func own_news_waiting() -> bool:
	return GameState.player != null and FolkNews.has_own(GameState.player, GameState.data, npc_id, GameClock.total_days)


## WU-629: pure: the options list with "Congratulate" moved to the front while their news is pending.
static func congratulate_first(options: Array[Dictionary], label: String, pending: bool) -> Array[Dictionary]:
	if not pending:
		return options
	var out: Array[Dictionary] = []
	for o in options:
		if o.get("label", "") == label:
			out.push_front(o)
		else:
			out.append(o)
	return out


## WU-876: the profession whose job hangs on this giver for the player now ("" = none).
func craft_job_profession() -> String:
	if GameState.player == null or GameState.data == null or not GameState.data.npcs.has(npc_id):
		return ""
	var ctx := String((GameState.data.npcs[npc_id] as Dictionary).get("deed_context", ""))
	if ctx == "":
		return ""
	return Deeds.craft_offer(GameState.player, GameState.data, ctx, GameState.world_flags, GameClock.total_days)


## WU-486: keep the persistent "!" bubble in step with lesson_waiting() (hidden while a modal is open).
func refresh_lesson_bubble() -> void:
	if not is_inside_tree():
		return
	var news := news_waiting()
	var want := not _modal_open and (news or lesson_waiting())
	var kind := "own_news" if own_news_waiting() else ("news" if news else "lesson")  # WU-629
	var craft := ""
	if not news and not lesson_waiting():  # WU-876: a plain "!" keeps priority over the craft marker
		craft = craft_job_profession()
		if craft != "":
			kind = "craft"
			want = not _modal_open
	if _lesson_bubble != null and is_instance_valid(_lesson_bubble) and (_lesson_bubble.kind != kind or String(_lesson_bubble.get_meta("craft", "")) != craft):
		_lesson_bubble.queue_free()
		_lesson_bubble = null
	if want and (_lesson_bubble == null or not is_instance_valid(_lesson_bubble)):
		_lesson_bubble = EmoteBubble.make(kind, 0.0)
		_lesson_bubble.set_meta("craft", craft)
		if craft != "":
			_lesson_bubble.icon = ItemIcon.for_profession(GameState.data, craft)
		_lesson_bubble.base_position = Vector2(size.x / 2.0, -22.0 + 16.0)
		add_child(_lesson_bubble)
	elif not want and _lesson_bubble != null and is_instance_valid(_lesson_bubble):
		_lesson_bubble.queue_free()
		_lesson_bubble = null
	if _lesson_bubble != null and is_instance_valid(_lesson_bubble):
		_lesson_bubble.visible = not has_bubble()


## WU-581: heart pips (1-3) for a favor value: tier index + 1, capped at 3.
static func pips_for(favor: int, data: GameData) -> int:
	return clampi(Folk.tier_index(data, favor) + 1, 0, MAX_PIPS)


## WU-581: re-reads pips and the speech dot; redraws the label only when they changed.
func refresh_pips() -> void:
	var pips := 0
	var talk := false
	var sworn := false
	if GameState.player != null and GameState.data != null:
		var favor := int(GameState.npc_favor.get(npc_id, 0))
		sworn = Folk.is_sworn(GameState.data, GameState.player, npc_id, favor)
		pips = pips_for(favor, GameState.data)
		if pips > 0 and GameState.has_dialogue(npc_id) and not lesson_waiting():
			talk = Npcs.talk_lesson_ready(Npcs.teachings(npc_id, GameState.player, GameState.data, favor))
	if pips != _pips or talk != _talk_dot or sworn != _sworn:
		_sworn = sworn
		_pips = pips
		_talk_dot = talk
		_redraw_label()


func _on_player_for_pips() -> void:
	refresh_pips()
	refresh_lesson_bubble()


## WU-583: the strip after a name is [pips][marker] with STRIP_GAP px between; offsets are from `at.x`.
const STRIP_GAP := 2.0
const PIP_PX := 2
const MARKER_R := 8.0


## Offsets of the pips' left edge, the marker's centre and the strip's total width (0 parts when absent).
static func strip_layout(pips_w: float, marker_r: float) -> Dictionary:
	var x := 0.0
	var pips_x := 0.0
	if pips_w > 0.0:
		x = pips_w
	var marker_x := -1.0
	if marker_r > 0.0:
		marker_x = x + (STRIP_GAP if x > 0.0 else 0.0) + marker_r
		x = marker_x + marker_r
	return {"pips_x": pips_x, "pips_right": pips_w, "marker_x": marker_x, "width": x}


func _strip_marker_r() -> float:
	if shows_badge():
		return MARKER_R
	return 3.5 if _talk_dot and not has_bubble() else 0.0


func _strip_pips_w() -> float:
	return float((MAX_PIPS * 6 - 1) * PIP_PX) if _pips > 0 else 0.0


func badge_in_strip() -> bool:
	return _pips > 0


func strip_extras_width() -> float:
	if _pips <= 0:
		return 0.0
	return PLATE_PAD + 3.0 + float(strip_layout(_strip_pips_w(), _strip_marker_r())["width"])


## GFX-238: a Sworn friend's name plate starts with a tiny red knot.
func is_sworn_mark() -> bool:
	return _sworn


func name_mark_width() -> float:
	return 10.0 if _sworn else 0.0


func _draw_name_mark(at: Vector2, fade: float) -> void:
	var tex := HudIcons.knot(2)
	_label_node.draw_texture(tex, Vector2(at.x, at.y - tex.get_height() / 2.0), Color(1, 1, 1, fade))


func _draw_label_extras(at: Vector2, fade: float) -> void:
	if _pips <= 0:
		return
	var tex := HudIcons.hearts(MAX_PIPS, _pips, PIP_PX)
	var row_mid := at.y - Interactable.LABEL_FONT_SIZE * 0.3
	var lay := strip_layout(_strip_pips_w(), _strip_marker_r())
	var bright := 2.0 if pip_flash() else 1.0  # GFX-225: the new pip flashes
	_label_node.draw_texture(tex, Vector2(at.x, row_mid - tex.get_height() / 2.0), Color(bright, bright, bright, fade))
	if float(lay["marker_x"]) < 0.0:
		return
	var c := Vector2(at.x + float(lay["marker_x"]), row_mid)
	if shows_badge():
		_label_node.draw_circle(c, MARKER_R, Color(UIStyle.ACCENT, fade))
		_label_node.draw_arc(c, MARKER_R, 0.0, TAU, 24, Color(0.1, 0.08, 0.04, fade), 1.5)
		var font := ThemeDB.fallback_font
		var mw := font.get_string_size("!", HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		_label_node.draw_string(font, c + Vector2(-mw / 2.0, 4.5), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.1, 0.08, 0.04, fade))
	else:
		_label_node.draw_circle(c, 3.5, Color(0.95, 0.9, 0.8, fade))
		_label_node.draw_arc(c, 3.5, 0.0, TAU, 12, Color(0.1, 0.08, 0.06, fade), 1.0)


func _on_day_redraw(_days: int) -> void:
	queue_redraw()


## FOLK-017: a new day, a new spot (Folk.spot_for): walk there, or jump with reduce_motion.
func _on_days_advanced(_days: int) -> void:
	# SPOT-002/WU-484: the world settles the raw spot (off gates, roads and the arrival point, apart from others).
	_walk_to = stand_for.call(npc_id) if stand_for.is_valid() else GameState.npc_spot(npc_id)["pos"]
	if Settings.get_value("reduce_motion") or not _on_screen:
		home = _walk_to
		_walk_to = home


func _physics_process(delta: float) -> void:
	if _modal_open or not _on_screen:
		return
	if _walk_to != home:
		home = home.move_toward(_walk_to, WALK_SPEED * 6.0 * delta)
	_update_near()
	breathe(delta)


## Advances the idle bob and wander by delta seconds (public for tests).
func breathe(delta: float) -> void:
	_time += delta
	_wait -= delta
	if _oath:
		position = home
		return
	if _tea:  # GFX-226: still, facing the player; the steam rises on a two-frame beat
		var tf := 0 if MotionFx.reduced() else int(floorf(_time / 0.6)) % 2
		position = home
		if tf != _tea_frame:
			_tea_frame = tf
			queue_redraw()
		return
	if activity != "":  # GFX-219: working villagers keep to their spot and swing the prop
		_wander = Vector2.ZERO
		_wander_target = Vector2.ZERO
		position = home
		person_label_tick(delta, home)
		var wf := WorkProps.frame_at(_time, _phase, MotionFx.reduced())
		if wf != _work_frame or _dir != "down" or _walk_frame != 0:
			_work_frame = wf
			_dir = "down"
			_walk_frame = 0
			queue_redraw()
		return
	if _wait <= 0.0:
		_wait = _rng.randf_range(3.0, 8.0)
		_wander_target = Vector2.ZERO if _wander_target != Vector2.ZERO and _rng.randf() < 0.5 else Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(3.0, WANDER_RADIUS)
	_wander = _wander.move_toward(_wander_target, WALK_SPEED * delta)
	position = home + _wander + Vector2(0, sin(_time * 2.0 + _phase) * BOB_AMPLITUDE)
	person_label_tick(delta, home + _wander)  # WU-555
	var to_target := _wander_target - _wander
	var dir := "down"
	var frame := 0
	if to_target.length() > 0.5:
		frame = int(_time * 6.0) % 3
		dir = ("right" if to_target.x > 0.0 else "left") if absf(to_target.x) > absf(to_target.y) else ("up" if to_target.y < 0.0 else "down")
	if dir != _dir or frame != _walk_frame:
		_dir = dir
		_walk_frame = frame
		queue_redraw()


## The look of this NPC's generated pixel figure (GFX-011).
func figure_look() -> Dictionary:
	return look_of(npc_id, color)


## The pixel-figure look of villager `id` (also used for the portraits of a quarrel's two sides).
static func look_of(id: String, fallback: Color) -> Dictionary:
	var look := {"robe": fallback, "sash": PlayerLook.SASH_COLORS["neutral"]}
	var c: CharacterData = GameState.npcs.get(id) if GameState.npcs != null else null
	if c == null:
		return look
	var party := Folk.celebrants(GameState.world_flags, [id], GameClock.total_days)
	if party.has(id):
		look["sash"] = Folk.celebration_sash(party[id])
	look["robe"] = CIVILIAN_ROBES[absi(hash(id)) % CIVILIAN_ROBES.size()]
	if not c.is_rogue():
		var sect: SectDef = GameState.data.sects.get(String(c.sect.get("id", "")))
		if sect != null and sect.robe_color != "":
			look["robe"] = Color(sect.robe_color)
	look["hair"] = Color("b8b8b8") if c.age_years() >= 60 else PlayerLook.HAIR
	look["style"] = "long" if c.gender == "female" else "bun"
	look["child"] = c.age_years() < 12
	var def: Dictionary = GameState.data.npcs.get(id, {})
	var role := {"id": id, "name": c.name, "title": String(def.get("title", "")), "age_years": c.age_years()}
	look["accessories"] = PixelFigure.accessories_for(role)
	var role_robe: Color = PixelFigure.ROLE_ROBES.get(PixelFigure.role_of(role), Color(0, 0, 0, 0))
	if role_robe.a > 0.0 and c.is_rogue():
		look["robe"] = role_robe
	if look["accessories"].has("white_hair"):
		look["hair"] = PixelFigure.WHITE_HAIR
	return look


## WU-418: {label, hearts} for the menu header of a generated villager at a friendship tier; {} otherwise.
## WU-539: a named villager always gets one ("Favor N" plus the tier name) and a "likes" line of learned tastes.
func menu_header() -> Dictionary:
	if GameState.player == null or GameState.friendship_tier_count() == 0:
		return {}
	var filled := GameState.friendship_hearts(npc_id)
	var hearts := HudIcons.hearts(GameState.friendship_tier_count(), filled, 3)
	if not GameState.data.npcs.has(npc_id):
		if filled <= 0:
			return {}
		return {"label": GameState.friendship_label(npc_id), "hearts": hearts}
	var label := "Favor %d" % int(GameState.npc_favor.get(npc_id, 0))
	var tier := GameState.friendship_label(npc_id)
	if tier != "":
		label += " \u00b7 " + tier
	return {"label": label, "hearts": hearts, "likes": likes_line(GameState.world_flags, GameState.data, npc_id)}


## WU-539: "Likes: A, B, C" from the tastes the player has learned (max 3), or "".
static func likes_line(flags: Dictionary, data: GameData, id: String) -> String:
	return Npcs.likes_line(flags, data, id)


## WU-537: up to 3 [{text, known}] from Npcs.teachings for the "Teaches:" lines; [] when this villager teaches nothing.
func menu_teaches() -> Array:
	var lines: Array = []
	if GameState.player == null:
		return lines
	for t: Dictionary in Npcs.teachings(npc_id, GameState.player, GameState.data, int(GameState.npc_favor.get(npc_id, 0))):
		if lines.size() >= 3:
			break
		var entry := {"text": String(t["text"]), "known": bool(t["known"]), "ready": bool(t.get("ready", false))}
		if bool(t["known"]) and String(t.get("kind", "")) == "technique":
			# WU-542: a learned style shows where its practice bouts stand.
			var status := Mentorship.bout_status(GameState.player, npc_id, String(t.get("tech_id", "")), GameState.data, GameState.world_flags, GameClock.total_days)
			var suffix := Mentorship.bout_status_text(status)
			if suffix != "":
				entry["text"] = "%s - learned \u00b7 %s" % [String(t["name"]), suffix]
				entry["ready"] = String(status["state"]) == "ready"
				entry["known"] = String(status["state"]) != "ready"
		lines.append(entry)
	return lines


## GFX-321: a person who draws from a pack sheet shows that sheet's face; others keep the pixel figure.
func portrait_texture() -> Texture2D:
	var face := Sprites.faceset_for(self)
	return face if face != null else PixelFigure.frame(figure_look(), "down", 0)


## GFX-004: the pack sprite key for this villager facing `_dir` ("" = none, draw the pixel figure).
## Named NPCs use "npc_<id>_<dir>"; generated adult mortals in a region with a pool use a pooled sheet.
func pack_key() -> String:
	# PERF-041: key strings are built once per direction/prefix, not formatted every _draw.
	if _named_dir != _dir:
		_named_dir = _dir
		_named_key = "npc_%s_%s" % [npc_id, _dir]
		_named_down = "npc_%s_down" % npc_id
		_pool_key_prefix = "?"
	if Sprites.texture(_named_key) != null:
		return _named_key
	if Sprites.texture(_named_down) != null:
		return _named_down
	if _pool_prefix == "?" or _pool_inputs_changed():
		_pool_prefix = _compute_pool_prefix()
	if _pool_prefix == "":
		return ""
	if _pool_key_prefix != _pool_prefix:
		_pool_key_prefix = _pool_prefix
		_pool_key = _pool_prefix + _dir
	return _pool_key if Sprites.texture(_pool_key) != null else ""


## GFX-323/PERF-041: true (and remembers the new values) when region, sect id, adult flag or realm-0 flag changed.
func _pool_inputs_changed() -> bool:
	var region := GameState.current_region
	var sect_id := ""
	var adult := false
	var mortal := false
	var has_c := false
	var c: CharacterData = GameState.npcs.get(npc_id) if GameState.npcs != null else null
	if c != null:
		has_c = true
		sect_id = str(c.sect.get("id", ""))
		adult = c.age_years() >= 12
		mortal = c.realm_index == 0
	if has_c == _in_has and region == _in_region and sect_id == _in_sect and adult == _in_adult and mortal == _in_mortal:
		return false
	_in_has = has_c
	_in_region = region
	_in_sect = sect_id
	_in_adult = adult
	_in_mortal = mortal
	return true


## GFX-320: computed once per node (pack_key runs every _draw): the pooled sheet's key prefix, "" for none.
## A sect member draws from its sect's pool; a rogue mortal from its home region's pool (else the current region's).
func _compute_pool_prefix() -> String:
	return pool_prefix_of(npc_id)


## WU-713: the pooled sheet's key prefix for villager `id`, "" for none (cards use it without a node).
static func pool_prefix_of(id: String) -> String:
	if GameState.data == null or not GameState.data.npcs.get(id, {}).is_empty():
		return ""
	var c: CharacterData = GameState.npcs.get(id) if GameState.npcs != null else null
	if c == null or c.age_years() < 12:
		return ""
	var sheet := ""
	if not c.is_rogue():
		sheet = Sprites.sect_pick(String(c.sect.get("id", "")), id)
	elif c.realm_index == 0:
		# REVIEW: the home region's pool, so a villager keeps one face on cards read elsewhere (letters) and when visiting.
		sheet = Sprites.pool_pick(c.home_region if c.home_region != "" else GameState.current_region, id)
	return Sprites.ensure_sheet(sheet) if sheet != "" else ""


## WU-713: the pack Faceset of villager `id` (named sheet, else pooled sheet), null for a placeholder person.
static func face_for_id(id: String) -> Texture2D:
	if id == "":
		return null
	var key := "npc_%s_down" % id
	if Sprites.texture(key) == null:
		var prefix := pool_prefix_of(id)
		key = prefix + "down" if prefix != "" else ""
	return Sprites.faceset_for_key(key) if key != "" else null


func draw_generated_art() -> bool:
	var pk := pack_key()
	if pk != "":
		return _draw_pack(pk)
	var tex := PixelFigure.frame(figure_look(), _dir, _walk_frame)
	var s := float(Sprites.scale())
	var tex_size := Vector2(tex.get_size()) * s
	var sh := Scenery.figure_shadow(tex_size, winter)
	PlaceArt.ellipse(self, Vector2(0, size.y / 2.0 - 1.0), sh.size / 2.0, Scenery.figure_shadow_color(winter))
	var drop := 3.0 * s if _tea else (2.0 * s if _bow else 0.0)
	if _tea:  # GFX-228: a cushion under each figure
		WorkProps.draw_cushion(self, Vector2(0, size.y / 2.0 - 1.0), s)
		WorkProps.draw_cushion(self, _tea_to + Vector2(0, size.y / 2.0 - 1.0), s)
	draw_texture_rect(tex, Rect2(Vector2(-tex_size.x / 2.0, size.y / 2.0 - tex_size.y + drop), tex_size), false)
	if _tea:
		var robe: Color = figure_look().get("robe", Color(0.4, 0.4, 0.5))
		PlaceArt.ellipse(self, Vector2(0, size.y / 2.0 - 2.0), Vector2(11.0, 4.5), robe.darkened(0.15))
		PlaceArt.ellipse(self, Vector2(-3, size.y / 2.0 - 3.0), Vector2(6.0, 2.5), robe)
		PlaceArt.ellipse(self, Vector2(3, size.y / 2.0 - 3.0), Vector2(6.0, 2.5), robe.lightened(0.1))
		var mid := _tea_to.normalized() * _tea_to.length() * 0.5 + Vector2(0, size.y / 2.0 - 5.0 * s)
		WorkProps.draw_tea(self, _tea_frame, mid, s)
	elif _oath:
		WorkProps.draw_burner(self, _oath_to * 0.5 + Vector2(0, size.y / 2.0 - 1.0), s)
	elif activity != "":
		WorkProps.draw(self, activity, _work_frame, Vector2(tex_size.x / 2.0, size.y / 2.0 - tex_size.y * 0.45), s)
	return true


func _draw_pack(key: String) -> bool:
	var idx := 0
	if _walk_frame != 0:
		idx = int(_time * Sprites.fps(key)) % Sprites.frame_count(key)
	var tex := Sprites.frame(key, idx)
	if tex == null:
		return false
	var s := float(Sprites.scale_for(key))
	var tex_size := tex.get_size() * s
	var sh := Scenery.figure_shadow(tex_size, winter)
	PlaceArt.ellipse(self, Vector2(0, size.y / 2.0 - 1.0), sh.size / 2.0, Scenery.figure_shadow_color(winter))
	draw_texture_rect(tex, Rect2(Vector2(-tex_size.x / 2.0, size.y / 2.0 - tex_size.y), tex_size), false)
	return true


## Within this distance of the player the label shows the full "(realm)" suffix (WU-087).
const FULL_LABEL_RANGE := 96.0
var _near := false
## WU-748: only one near person at a time shows the realm suffix (world.gd picks it); the rest keep the short name.
var full_title := true
## WU-520: what a far label shows (Npcs.world_title_short); "" = just the name.
var short_name := ""
## SPOT-001: the place world.gd stood this villager at today (null = unknown, use the usual haunt; {} = npc spots).
var round_place: Variant = null
## WU-522: recomputes the far label's realm tag (after the player's realm changed); true when it changed.
func refresh_short_name() -> bool:
	if not GameState.npcs.has(npc_id) or GameState.data.npcs.has(npc_id):
		return false
	var fresh := Npcs.world_title_short(GameState.npcs[npc_id], GameState.player, GameState.data)
	if fresh == short_name:
		return false
	short_name = fresh
	_redraw_label()
	return true


## True while this villager is today's visitor (WORLD-007): a small tea tray stands beside them (WU-411).
var _visiting := false
## True while this villager has an open folk request (WU-402): a "!" badge and a name that stays visible.
var _asking := false


## The Look sentence for a visiting friend (WU-411).
static func visit_line(npc_name: String) -> String:
	return "%s has come to see how you are." % npc_name


## Draws the tea tray (two cups and a pot) at the visitor's side in pixel blocks (WU-411).
func _draw() -> void:
	super._draw()
	_draw_hearts()
	if not _modal_open and is_birthday() and not has_bubble():  # WU-482: the cake glyph 18 px above the head
		var tex := HudIcons.calendar_kind("birthday")
		if tex != null:
			var s2 := 2.0
			var w := tex.get_width() * s2
			draw_texture_rect(tex, Rect2(Vector2(size.x / 2.0 - w / 2.0, -18.0 - tex.get_height() * s2), Vector2(w, tex.get_height() * s2)), false)
	if not _visiting:
		return
	var s := float(Sprites.scale())
	var o := Vector2(size.x / 2.0 + 4.0 * s, size.y / 2.0 - 5.0 * s)
	draw_rect(Rect2(o, Vector2(14, 5) * s), Color("6b4a2b"))
	draw_rect(Rect2(o, Vector2(14, 1) * s), Color("8f6a40"))
	draw_rect(Rect2(o + Vector2(1, -3) * s, Vector2(3, 3) * s), Color("f4f0e6"))
	draw_rect(Rect2(o + Vector2(10, -3) * s, Vector2(3, 3) * s), Color("f4f0e6"))
	draw_rect(Rect2(o + Vector2(5, -4) * s, Vector2(4, 4) * s), Color("4f7a5a"))
	draw_rect(Rect2(o + Vector2(6, -5) * s, Vector2(2, 1) * s), Color("4f7a5a"))


## WU-482: a known friend whose birthday is today.
func is_birthday() -> bool:
	if GameState.player == null or GameState.data == null or not GameState.npcs.has(npc_id):
		return false
	return Folk.is_birthday_today(GameState.npcs[npc_id], GameState.data, GameClock.total_days, GameState.npc_favor)


func prompt_text() -> String:
	return display_name + (BIRTHDAY_NOTE if is_birthday() else "")


const BIRTHDAY_NOTE := " - birthday today"


## Just the name until the player is close, then "Name (Qi Refining, 1st Layer)".
func label_text() -> String:
	var text := display_name
	if not (_near and full_title):
		var i := display_name.find(" (")
		text = display_name.substr(0, i) if i > 0 else display_name
		if short_name != "":  # WU-520: names, not résumés, until the player stands close
			text = short_name
	elif display_name.ends_with(" (Mortal)"):
		text = display_name.trim_suffix(" (Mortal)")  # GFX-085: a mortal has no realm to show
		if GameState.data != null and GameState.data.npcs.get(npc_id, {}).is_empty():
			text = Npcs.folk_role_text(text, GameState.data.regions.get(GameState.current_region, {}), npc_id)  # WU-707, C-465
	if _is_my_rival():
		text += " (rival)"
	return text


## Generated villagers show their name only near the player; named NPCs, the rival, family and
## hinted people always do (GFX-015).
const NAME_NEAR := 140.0
const NAME_FAR := 200.0


func label_alpha(player_pos: Vector2) -> float:
	if hinted or _asking or not GameState.data.npcs.get(npc_id, {}).is_empty() or _is_my_rival():
		return 1.0
	var p := GameState.player
	if p != null and (p.spouses.has(npc_id) or p.children.has(npc_id)):
		return 1.0
	return proximity_alpha(position.distance_to(player_pos), NAME_NEAR, NAME_FAR)


## True when `npc_id` is the player's rival and the first meeting has happened (WU-138).
static func is_rival(c: CharacterData, people: Dictionary, flags: Dictionary, npc_id: String) -> bool:
	if not flags.get(Rivals.FIRST_MEETING_FLAG, false):
		return false
	var rival := Rivals.rival_of(c, people)
	return rival != null and rival.id == npc_id


## "Your rival, <where they stand>. " for the Look text (WU-141).
## WU-151: `attitude` (Rivals.attitude) adds "; they hold a grudge" etc. when it has words.
static func rival_look_prefix(c: CharacterData, rival: CharacterData, attitude: String = "") -> String:
	var feeling := Rivals.attitude_text(attitude, rival.gender)
	return "Your rival, %s%s. " % [Rivals.relation_text(c, rival), "" if feeling == "" else "; " + feeling]


## The rival's attitude toward the player right now (WU-151).
func _rival_attitude() -> String:
	var rival := Rivals.rival_of(GameState.player, GameState.npcs)
	return Rivals.attitude(GameState.player, rival, int(GameState.npc_favor.get(rival.id, 0)), GameState.data)


func _is_my_rival() -> bool:
	return GameState.player != null and is_rival(GameState.player, GameState.npcs, GameState.world_flags, npc_id)


## Danger color while the rival is a higher major realm than the player.
func label_color() -> Color:
	if _is_my_rival():
		var rival := Rivals.rival_of(GameState.player, GameState.npcs)
		if Rivals.relation(GameState.player, rival) == "stronger":
			return UIStyle.CATEGORY_COLORS["danger"]
		if _rival_attitude() == "bitter":
			return UIStyle.CATEGORY_COLORS["warning"]
	return Color.WHITE


func shows_badge() -> bool:
	return guide_shown() or _asking


## Re-reads whether this villager has an open folk request, redrawing the label when that changed.
func refresh_request() -> void:
	var asking := GameState.player != null and VillagerGreeting.is_folk_request(GameState.letter_request(npc_id))
	if asking != _asking:
		_asking = asking
		if asking:
			label_fade = 1.0
		_redraw_label()


## WU-748: true when this person is close enough (or targeted) to earn the full title.
func is_near() -> bool:
	return _near


func set_full_title(on: bool) -> void:
	if on != full_title:
		full_title = on
		_redraw_label()


func _update_near() -> void:
	refresh_request()
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var near := player != null and player.global_position.distance_to(global_position) <= FULL_LABEL_RANGE
	if player != null and player.has_method("current_target") and player.current_target() == self:
		near = true  # the interact target shows its full title
	if near != _near:
		_near = near
		queue_redraw()
		_redraw_label()


func is_available() -> bool:
	var npc: CharacterData = GameState.npcs.get(npc_id)
	return npc != null and npc.alive


func get_options() -> Array[Dictionary]:
	if _hostile:
		return _hostile_options()
	if _proposing:
		return _proposing_options()
	if _gift_mode:
		return _gift_options()
	if _child_mode == "teach":
		return _teach_options()
	if _child_mode == "give":
		return _give_options()
	var options: Array[Dictionary] = []
	GameState.request_friend_aid_card.call_deferred(npc_id)  # WU-637: once per ask
	var own_pending := own_news_waiting()  # WU-629: read before the talk entries (which hear the news) run
	var def: Dictionary = GameState.data.npcs.get(npc_id, {})
	options.append({"label": "Look", "action": _look, "keep_open": true})
	if GameState.has_dialogue(npc_id):
		if _has_dialogue_window():
			var talk_ready := GameState.player != null and Npcs.talk_lesson_ready(Npcs.teachings(npc_id, GameState.player, GameState.data, int(GameState.npc_favor.get(npc_id, 0))))
			options.append({"label": "Talk (lesson ready)" if talk_ready else "Talk", "action": GameState.start_dialogue.bind(npc_id)})
		else:
			options.append_array(_inline_dialogue_options())
	if def.has("deed_context"):
		for deed in Deeds.available(GameState.data, def["deed_context"], GameState.world_flags):
			if not Deeds.visible_to(GameState.player, deed):
				continue  # SIM-400: a profession-gated deed stays hidden without the profession
			var needed_flag := String((deed.get("requires", {}) as Dictionary).get("flag", ""))
			if needed_flag != "" and not GameState.world_flags.get(needed_flag, false):
				continue  # C-370: a teacher's last errand stays hidden until its flag is set
			var row := {"label": deed["name"], "action": GameState.perform_deed.bind(deed["id"])}
			var prof_need: Variant = (deed.get("requires", {}) as Dictionary).get("profession", null)
			if prof_need is Dictionary and GameState.data.professions.has(String(prof_need.get("id", ""))):
				var pdef: ProfessionDef = GameState.data.professions[String(prof_need["id"])]  # WU-876: craft name and icon lead the row
				row["label"] = "%s: %s" % [pdef.name, deed["name"]]
				var ico := ItemIcon.for_profession(GameState.data, pdef.id)
				if ico != null:
					row["icon"] = ico
			options.append(row)
	if GameState.can_congratulate(npc_id):  # FOLK-050
		options.append({"label": "Congratulate %s" % String(GameState.npcs[npc_id].name), "action": GameState.congratulate.bind(npc_id)})
	if GameState.can_give_aid(npc_id):  # FOLK-054
		var aid_item := String(GameState.player.friend_aid[npc_id]["item"])
		options.append({"label": "Give %s to %s" % [String(GameState.data.items.get(aid_item, {}).get("name", aid_item)), String(GameState.npcs[npc_id].name)], "action": GameState.give_friend_aid.bind(npc_id)})
	if GameState.can_invite_friend(npc_id):  # FOLK-055
		options.append({"label": "Invite %s to the %s" % [String(GameState.npcs[npc_id].name), String(GameState.data.sects[String(GameState.player.sect["id"])].name)], "action": GameState.invite_friend_to_sect.bind(npc_id)})
	options.append_array(_child_options())
	options.append_array(_letter_options())
	options.append_array(_acquaintance_options())
	options.append_array(_mentor_options())
	options.append_array(_treatment_options())
	options.append_array(_adoption_options())
	options.append_array(_courtship_options())
	options.append_array(_karma_options())
	if own_pending and GameState.npcs.has(npc_id):  # WU-629: congratulate comes first while it is pending
		return congratulate_first(options, "Congratulate %s" % String(GameState.npcs[npc_id].name), true)
	return options


## Called by ChoiceMenu when it closes, so the next visit starts at the main entries.
func on_menu_closed() -> void:
	_gift_mode = false
	_child_mode = ""
	_proposing = false


## " (festival: favor x2)" while a festival boosts favor in `region_id` (WU-072).
static func festival_note(data: GameData, events: Array, region_id: String) -> String:
	var mult := WorldEvents.favor_multiplier(data, events, region_id)
	if mult <= 1.0:
		return ""
	return " (festival: favor x%s)" % String.num(mult, 1).trim_suffix(".0")


## WU-099: "Give <item> (they asked in a letter)" while this NPC's letter request is open.
func _letter_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	if GameState.player == null or not GameState.npcs.has(npc_id):
		return options
	var req := GameState.letter_request(npc_id)
	if req.is_empty():
		return options
	var item_name := String(GameState.data.items.get(String(req["item"]), {}).get("name", req["item"]))
	var count := int(req.get("count", 1))
	var label := "Give %s%s (they asked in a letter)" % [item_name, "" if count == 1 else " x%d" % count]
	if VillagerGreeting.is_folk_request(req):
		label = "Give %d %s" % [count, Items.item_plural(GameState.data, String(req["item"]), count)]
	options.append(_entry(label, GameState.check_letter_request(npc_id), GameState.answer_letter_request.bind(npc_id)))
	return options


## "Chat with <name>" (only for NPCs without a dialogue file) and "Give a gift".
func _acquaintance_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or npc == null:
		return options
	var favor := int(GameState.npc_favor.get(npc_id, 0))
	if String(data.npcs.get(npc_id, {}).get("dialogue", "")) == "":
		var days := int(data.family.get("acquaintance", {}).get("chat_days", 1))
		var label := "Chat with %s (%s, favor %d)%s" % [npc.name, Calendar.format_duration(days), favor, festival_note(data, GameState.world_events, GameState.current_region)]
		options.append(_entry(label, Family.check_chat(p, npc, favor, data), GameState.chat.bind(npc_id)))
	if not data.family.get("lend_a_hand", {}).is_empty() and data.npcs.has(npc_id):
		var lend_cfg: Dictionary = data.family["lend_a_hand"]
		var lend_label := "Lend a hand (%s, %s, %s)" % [Folk.lend_verb(data, npc_id), Calendar.format_duration(int(lend_cfg.get("days", 1))), lend_favor_text(data, favor)]
		options.append(_entry(lend_label, Folk.lend_check(p, npc, data, GameState.world_flags, GameClock.total_days, favor, GameState.current_region), GameState.lend_a_hand.bind(npc_id)))
	if GameState.visitor_today() == npc_id:
		options.append(_entry("Share tea with %s" % npc.name, GameState.check_tea(npc_id), GameState.share_tea.bind(npc_id)))
	elif not Folk.call_on_rules(data).is_empty() and data.npcs.has(npc_id) and favor >= int(data.family["folk_tiers"][int(Folk.call_on_rules(data).get("min_tier", 1))]["min"]):
		options.append(_entry("Share tea at %s's (%s, favor %d)" % [npc.name, Calendar.format_duration(int(Folk.call_on_rules(data).get("days", 1))), favor], Folk.call_on_check(p, npc, data, GameState.world_flags, GameClock.total_days, favor, GameState.current_region), GameState.call_on.bind(npc_id)))
	if not Folk.companion_rules(data).is_empty() and npc.realm_index >= 1:
		options.append(_entry("Come exploring with me", GameState.check_companion(npc_id), GameState.invite_companion.bind(npc_id)))
	var quarrel := GameState.quarrel_of(npc_id)
	if not quarrel.is_empty():
		var other: CharacterData = GameState.npcs.get(Folk.quarrel_other(quarrel, npc_id))
		if other != null:
			options.append(_entry("Settle the quarrel with %s" % other.name, GameState.check_quarrel(npc_id), EventBus.quarrel_requested.emit.bind(npc_id)))
	if Folk.celebration_open(GameState.world_flags, npc_id, GameClock.total_days):
		options.append(_entry(Folk.celebration_label(GameState.world_flags, npc_id, data), GameState.check_celebration(npc_id), _attend_celebration))
	var reason := "" if not p.inventory.is_empty() else "you carry nothing"
	options.append(_entry("Give %s a gift%s" % [npc.name, festival_note(data, GameState.world_events, GameState.current_region)], reason, _set_gift_mode.bind(true)))
	return options


## GFX-225: "favor 36/40 Friend": favor toward the next friendship tier and its name; plain favor past the last tier.
static func lend_favor_text(data: GameData, favor: int) -> String:
	var tiers: Array = data.family.get("folk_tiers", [])
	for t: Dictionary in tiers:
		if favor < int(t["min"]):
			return "favor %d/%d %s" % [favor, int(t["min"]), String(t["name"])]
	return "favor %d" % favor


## Attend the celebration; a confetti puff over the host unless motion is reduced (GFX-027).
func _attend_celebration() -> void:
	var open := GameState.check_celebration(npc_id) == ""
	GameState.attend_celebration(npc_id)
	if open and not MotionFx.reduced() and is_inside_tree():
		var puff := ConfettiPuff.new()
		puff.position = position + Vector2(0, -20)
		get_parent().add_child(puff)


## One entry per carried item with the favor it is worth, then Back.
func _gift_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or npc == null:
		_gift_mode = false
		return options
	var favor := int(GameState.npc_favor.get(npc_id, 0))
	var ids: Array = p.inventory.keys()
	# Tastes the player has learned from earlier gifts (world flag taste_<npc>_<item>); liked items first.
	var tastes := {}
	var told: bool = GameState.world_flags.has("taste_told_" + npc_id)
	for item_id: String in ids:
		tastes[item_id] = clampi(int(GameState.world_flags.get("taste_%s_%s" % [npc_id, item_id], 0)), -1, 1)
		# WU-108: a taste told in chat is a hint (between learned likes and neutral).
		if tastes[item_id] == 0 and told and Family.matches_first_like(data, npc_id, item_id):
			tastes[item_id] = 0.5
	ids.sort_custom(func(a: String, b: String) -> bool:
		if tastes[a] != tastes[b]:
			return tastes[a] > tastes[b]
		return String(data.items.get(a, {}).get("name", a)) < String(data.items.get(b, {}).get("name", b)))
	for item_id: String in ids:
		var fond: bool = tastes[item_id] == 0.5
		var taste: int = 0 if fond else int(tastes[item_id])
		var item_name: String = data.items.get(item_id, {}).get("name", item_id)
		var suffix := " (liked)" if taste > 0 else (" (disliked)" if taste < 0 else (" (they are fond of these)" if fond else ""))
		var favor_gain := Family.gift_favor_preview(data, item_id, taste)
		var label := "%s x%d%s (%+d favor)" % [item_name, p.item_count(item_id), suffix, favor_gain]
		var reason := Family.check_gift(p, npc, favor, item_id, data, Folk.birthday_like(GameState.world_flags, npc, data, GameClock.total_days, item_id))
		var entry := _entry(label, reason, GameState.give_gift.bind(npc_id, item_id))
		if taste != 0:
			entry["color"] = UIStyle.ACCENT if taste > 0 else UIStyle.CATEGORY_COLORS["danger"]
			entry["description"] = "%s %s: %+d favor." % [npc.name, "treasures this" if taste > 0 else "dislikes this", favor_gain]
		elif fond:
			entry["color"] = UIStyle.HINT
		options.append(entry)
	options.append({"label": "Back (favor %d)" % favor, "action": _set_gift_mode.bind(false), "keep_open": true})
	return options


func _set_gift_mode(on: bool) -> void:
	_gift_mode = on


## "Teach <name> a technique" and "Give <name> a pill" for the player's own children.
func _child_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or npc == null or not (p.children.has(npc_id) or Children.is_grandchild(p, npc_id, GameState.npcs)):  # SIM-352
		return options
	var reason := "" if not p.techniques.is_empty() else "you know no techniques"
	options.append(_entry("Teach %s a technique" % npc.name, reason, _set_child_mode.bind("teach")))
	reason = "" if not usable_item_ids(p, GameState.data).is_empty() else "you carry nothing usable"
	options.append(_entry("Give %s a pill" % npc.name, reason, _set_child_mode.bind("give")))
	return options


## One "Teach <technique>" per technique the player knows, then Back.
func _teach_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or npc == null:
		_child_mode = ""
		return options
	var days := Calendar.format_duration(int(Training.rules(data).get("teach_days", 30)))
	var ids: Array = p.techniques.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return (data.techniques[a] as TechniqueDef).name < (data.techniques[b] as TechniqueDef).name)
	for tech_id: String in ids:
		var label := "Teach the %s (%s)" % [(data.techniques[tech_id] as TechniqueDef).name, days]
		options.append(_entry(label, Training.check_teach(p, npc, tech_id, data, GameState.npcs), GameState.teach_technique.bind(npc_id, tech_id)))
	options.append({"label": "Back", "action": _set_child_mode.bind(""), "keep_open": true})
	return options


## WU-059: "Ask for pointers" (senior NPCs) and "Spar with <name>" (within a realm
## of you). Hidden for the dead, the young and NPCs it can never apply to.
func _mentor_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or npc == null or not npc.alive:
		return options
	if npc.age_years() < int(data.family.get("adult_age", 16)):
		return options
	if Mentorship.is_senior(p, npc):
		var label := "Ask %s for pointers" % npc.name
		var reason := GameState.check_pointers(npc_id)
		if reason == "":
			var tech_id := Mentorship.pointer_technique(p, npc, data)
			if tech_id != "":
				label += " (%s)" % (data.techniques[tech_id] as TechniqueDef).name
		options.append(_entry(label, reason, GameState.ask_pointers.bind(npc_id)))
	var max_gap := int(data.family.get("mentorship", {}).get("spar", {}).get("max_realm_gap", 1))
	var style := Mentorship.teacher_bout_style(p, npc_id, data, GameState.world_flags)
	if style != "" or (p.realm_index >= 1 and npc.realm_index >= 1 and absi(npc.realm_index - p.realm_index) <= max_gap):
		var spar_reason := GameState.check_spar(npc_id)
		var chance := -1.0
		if spar_reason == "":
			chance = Combat.win_chance(p, data, Mentorship.spar_enemy(npc, data, p, GameState.world_flags))
		var spar_text := spar_label(npc.name, npc_id == p.rival, chance)
		if style != "":
			spar_text = spar_text.replace("Spar with %s" % npc.name, "Practise %s with %s" % [(data.techniques[style] as TechniqueDef).name, npc.name])
		options.append(_entry(spar_text, spar_reason, GameState.spar_with.bind(npc_id)))
	return options


## WU-173: the spar menu line; a chance >= 0 appends the odds (same rating as the journal).
static func spar_label(npc_name: String, is_rival: bool, chance: float) -> String:
	var label := ("Challenge your rival %s to a bout" if is_rival else "Spar with %s") % npc_name
	if chance >= 0.0:
		label += " (%s, %d in 100)" % [Combat.label_for_chance(chance), roundi(chance * 100.0)]
	return label


## One "Give <item>" per usable carried item (pills, salves), then Back.
func _give_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or npc == null:
		_child_mode = ""
		return options
	for item_id in usable_item_ids(p, data):
		var label := "Give %s x%d" % [data.items[item_id].get("name", item_id), p.item_count(item_id)]
		options.append(_entry(label, Training.check_give(p, npc, item_id, data, GameState.npcs), GameState.give_to_child.bind(npc_id, item_id)))
	options.append({"label": "Back", "action": _set_child_mode.bind(""), "keep_open": true})
	return options


## Carried items a child could be handed to use (usable, not equipment), by name.
static func usable_item_ids(p: CharacterData, data: GameData) -> Array:
	var ids: Array = p.inventory.keys().filter(func(id: String) -> bool:
		return p.item_count(id) > 0 and bool(data.items.get(id, {}).get("usable", false)) and not Equipment.is_equipment(data, id))
	ids.sort_custom(func(a: String, b: String) -> bool: return String(data.items[a].get("name", a)) < String(data.items[b].get("name", b)))
	return ids


func _set_child_mode(mode: String) -> void:
	_child_mode = mode


## One entry treating the NPC's worst injury, only while they are injured.
func _treatment_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if GameState.player == null or npc == null:
		return options
	var injury_id := Medicine.worst_injury(npc)
	if injury_id == "":
		return options
	var days := int(GameState.data.medicine.get("npc_treatment_days", 3))
	var label := "Treat %s's %s (%s)" % [npc.name, Injuries.injury_name(GameState.data, injury_id).to_lower(), Calendar.format_duration(days)]
	var reason := Medicine.check_treat_npc(GameState.player, npc)
	options.append(_entry(label, reason, GameState.treat_npc.bind(npc_id)))
	return options


## "Adopt <name>" for orphaned children young enough to adopt, not already the player's.
func _adoption_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var child: CharacterData = GameState.npcs.get(npc_id)
	if p == null or child == null or Adoption.rules(data).is_empty():
		return options
	if child.age_years() > int(Adoption.rules(data).get("max_age", 12)) or child.parents.has(p.id) or not Adoption.is_orphan(child, GameState.npcs):
		return options
	var days := int(Adoption.rules(data).get("days", 1))
	var label := "Adopt %s (%s)" % [child.name, Calendar.format_duration(days)]
	options.append(_entry(label, Adoption.check_adoption(p, child, GameState.npcs, data), GameState.adopt.bind(npc_id)))
	return options


## "Make amends" while the NPC holds a grudge, and the "Turn hostile" entry
## for adults who are not family (other targets would only show refusals).
func _karma_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or npc == null or data.karma.is_empty():
		return options
	var cost := Karma.amends_cost(p, npc_id, data)
	if cost > 0:
		var label := "Make amends with %s (%d stones, grudge %d)" % [npc.name, cost, Karma.grudge(p, npc_id)]
		options.append(_entry(label, Karma.check_amends(p, npc, data), GameState.make_amends.bind(npc_id)))
	for act_id in Karma.act_ids(data):
		if Karma.check_act(p, npc, act_id, data) == "":
			options.append({"label": "Turn hostile...", "action": _set_hostile.bind(true), "keep_open": true})
			break
	return options


## One entry per karma act: fights show Combat.danger_label of the NPC, and
## every entry names its alignment cost. "Back" returns to the normal menu.
func _hostile_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or npc == null or not npc.alive:
		_hostile = false
		return options
	for act_id in Karma.act_ids(data):
		var act := Karma.act(data, act_id)
		var bits: PackedStringArray = []
		if bool(act.get("fight", false)):
			bits.append("fight: %s" % UIStyle.fight_label(p, data, Karma.npc_enemy(npc, data, p)))
		if int(act.get("alignment", 0)) != 0:
			bits.append("alignment %+d" % int(act["alignment"]))
		var label := "%s %s" % [String(act.get("name", act_id)), npc.name]
		if not bits.is_empty():
			label += " [%s]" % ", ".join(bits)
		var reason := Karma.check_act(p, npc, act_id, data)
		options.append(_entry(label, reason, _commit_hostile.bind(act_id)))
	options.append({"label": "Back", "action": _set_hostile.bind(false), "keep_open": true})
	return options


func _on_body_exited(body: Node2D) -> void:
	super(body)
	if body is Player:
		_hostile = false
		_proposing = false


## WU-858: the form submenu of the single Propose row (only the ranks the system allows).
func _proposing_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or npc == null or not npc.alive:
		_proposing = false
		return options
	var favor := int(GameState.npc_favor.get(npc_id, 0))
	for rank in Family.proposal_ranks(p, npc, favor, data, GameState.npcs):
		var label := "As your %s" % Family.rank_name(data, p.gender, rank).to_lower()
		options.append({"label": label, "action": _commit_propose.bind(rank)})
	options.append({"label": "Back", "action": _set_proposing.bind(false), "keep_open": true})
	return options


func _set_proposing(on: bool) -> void:
	_proposing = on


func _commit_propose(rank: String) -> void:
	_proposing = false
	GameState.propose(npc_id, rank)


func _set_hostile(on: bool) -> void:
	_hostile = on


func _commit_hostile(act_id: String) -> void:
	_hostile = false
	GameState.hostile_act(npc_id, act_id)


## Court and one Propose entry per spousal rank, only for NPCs the player
## could pursue at all (Family.check_partner), so children, the married and
## the wrong gender do not clutter the menu.
func _courtship_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var p := GameState.player
	var data := GameState.data
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if p == null or Family.check_partner(p, npc, data, GameState.npcs) != "":
		return options
	var favor := int(GameState.npc_favor.get(npc_id, 0))
	if favor < int(data.family.get("courtship", {}).get("min_favor", 0)):
		return options
	var days := int(data.family.get("courtship", {}).get("days", 1))
	var label := "Court %s (%s, favor %d)" % [npc.name, Calendar.format_duration(days), favor]
	var reason := Family.check_court(p, npc, favor, data, GameState.npcs)
	options.append(_entry(label, reason, GameState.court.bind(npc_id)))
	var open_ranks := Family.proposal_ranks(p, npc, favor, data, GameState.npcs)
	label = "Propose to %s..." % npc.name
	if open_ranks.is_empty():
		options.append(_entry(label, Family.propose_reason(p, npc, favor, data, GameState.npcs), GameState.propose.bind(npc_id, "")))
	elif open_ranks.size() == 1:
		label = "Propose to %s as your %s" % [npc.name, Family.rank_name(data, p.gender, open_ranks[0]).to_lower()]
		options.append(_entry(label, "", GameState.propose.bind(npc_id, open_ranks[0])))
	else:
		options.append({"label": label, "action": _set_proposing.bind(true), "keep_open": true})
	return options


func _entry(label: String, reason: String, action: Callable) -> Dictionary:
	return {"label": label, "action": action, "disabled": reason != "", "reason": reason, "keep_open": true}


## WU-101: the gift tastes the player has learned (world flags taste_<npc>_<item>: 1 liked, -1 disliked).
static func known_tastes_text(flags: Dictionary, data: GameData, npc_id: String) -> String:
	var likes: Array[String] = []
	var dislikes: Array[String] = []
	var tastes := Family.known_tastes(flags, data, npc_id)
	for item_id: String in tastes:
		var name := String(data.items[item_id].get("name", item_id))
		if int(tastes[item_id]) > 0:
			likes.append(name)
		else:
			dislikes.append(name)
	likes.sort()
	dislikes.sort()
	var parts: Array[String] = []
	if not likes.is_empty():
		parts.append("Likes: %s." % ", ".join(likes))
	if not dislikes.is_empty():
		parts.append("Dislikes: %s." % ", ".join(dislikes))
	if likes.is_empty() and flags.has("taste_told_" + npc_id):
		var hint := Family.taste_hint(data, npc_id, String(GameState.npcs[npc_id].name) if GameState.npcs.has(npc_id) else "")
		if hint != "":
			parts.append(hint)
	return " ".join(parts)


## "browsing the stalls at X" for a villager standing at a haunt, else "" (WORLD-002).
func _activity_text(npc: CharacterData) -> String:
	if not Npcs.keeps_round(npc, GameState.player, GameState.npcs, GameState.data, GameState.current_region):
		return ""
	var region: Dictionary = GameState.data.regions.get(GameState.current_region, {})
	var adult := npc.age_years() >= int(GameState.data.family.get("adult_age", 16))
	var weather := Weather.of(GameState.data, GameState.current_region, GameClock.total_days)
	var visit := GameState.visit_place_for(npc.id)
	if not visit.is_empty():
		return "here to see how you are"
	var usual: Dictionary = round_place if round_place is Dictionary else Npcs.haunt_place(npc, region, GameClock.total_days, adult, weather)
	var place: Dictionary = GameState.together_places().get(npc.id, usual)
	var shelter := weather if Npcs.is_sheltering(npc, region, GameClock.total_days, adult, weather) else ""
	return Npcs.activity_line(npc, place, shelter)


func _look() -> void:
	var npc: CharacterData = GameState.npcs.get(npc_id)
	if npc == null:
		return
	var text := Npcs.describe(npc, GameState.data)
	if _is_my_rival():
		text = rival_look_prefix(GameState.player, npc, _rival_attitude()) + text
	var membership := NpcClans.membership_text(GameState.npc_clans, GameState.npcs, GameState.data, npc_id)
	if membership != "":
		text += " %s." % membership
		var clan_id := NpcClans.clan_of(GameState.npc_clans, npc_id)
		if not GameState.data.clan_relations.is_empty():
			text += " The %s is %s." % [(GameState.npc_clans[clan_id] as ClanData).name, NpcClans.standing_text(GameState.npc_clans, GameState.data, clan_id)]
	var doing := _activity_text(npc)
	if _visiting:
		text += " " + visit_line(npc.name)
	elif doing != "":
		text += " Today they are %s." % doing
	var injuries := Injuries.describe(npc, GameState.data)
	if not injuries.is_empty():
		text += " Injuries: %s." % ", ".join(injuries)
	if not GameState.data.npcs.has(npc_id):
		var counts := Folk.counts_you_line(GameState.data, npc.name, int(GameState.npc_favor.get(npc_id, 0)))
		if counts != "":
			text += " " + counts
	var tastes := known_tastes_text(GameState.world_flags, GameState.data, npc_id)
	if tastes != "":
		text += " " + tastes
	var lines: Array[String] = [text]
	if GameState.player != null:
		lines.append_array(Karma.attitude(GameState.player, npc, GameState.data))
	EventBus.post(" ".join(lines))
	# The Creation Artifact's appraising eye sees what the eye cannot (ART-003c).
	var appraisal := Appraisal.describe_npc(GameState.player, npc, GameState.data) if GameState.player != null else []
	if not appraisal.is_empty():
		EventBus.post("Appraisal: %s." % "; ".join(appraisal), "progress")


func _has_dialogue_window() -> bool:
	return not EventBus.dialogue_requested.get_connections().is_empty()


func _inline_dialogue_options() -> Array[Dictionary]:
	if _just_ended:
		_just_ended = false
		return []
	if GameState.dialogue_npc != npc_id:
		GameState.start_dialogue(npc_id)
		_post_line()
	var options: Array[Dictionary] = []
	var view := GameState.dialogue_view()
	for choice: Dictionary in view.get("choices", []):
		var label: String = choice["label"]
		options.append({"label": label, "action": _choose.bind(choice["index"]), "disabled": choice["disabled"], "reason": choice["reason"] if choice["disabled"] else "", "keep_open": true})
	return options


func _choose(index: int) -> void:
	GameState.choose_dialogue(index)
	if GameState.dialogue_npc == npc_id:
		_post_line()
	else:
		_just_ended = true


func _post_line() -> void:
	var view := GameState.dialogue_view()
	if not view.is_empty():
		EventBus.post("%s: \"%s\"" % [view["speaker"], view["text"]])
