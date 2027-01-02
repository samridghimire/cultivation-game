extends Interactable
## An NPC or place that offers moral choices from data/deeds.json.
## Disappears if `hidden_by_flag` is set in the world flags.

@export var deed_context := "villager"
@export var hidden_by_flag := ""
## Optional look from regions.json (GFX-018, see PlaceLooks).
@export var look := {}
## GFX-219: optional WorkProps activity played beside the figure.
@export var activity := ""
var _work_t := 0.0
var _work_frame := 0
## WU-876: the craft marker over the head while a job for a craft the player practises is ready.
var _craft_bubble: EmoteBubble = null
var _modal_open := false


func _ready() -> void:
	super._ready()
	_work_t = WorkProps.phase_of(display_name)
	EventBus.player_changed.connect(refresh_craft_marker)
	EventBus.ui_modal_changed.connect(_on_modal_changed)
	GameClock.days_advanced.connect(_on_day)
	refresh_craft_marker.call_deferred()


func _on_modal_changed(is_open: bool) -> void:
	_modal_open = is_open
	refresh_craft_marker()


func _on_day(_days: int = 0) -> void:
	refresh_craft_marker()


## WU-876: the profession whose job waits here for the player now ("" = none).
func craft_job_profession() -> String:
	if GameState.player == null or GameState.data == null:
		return ""
	return Deeds.craft_offer(GameState.player, GameState.data, deed_context, GameState.world_flags, GameClock.total_days)


## WU-876: shows, swaps or frees the craft marker so it matches craft_job_profession().
func refresh_craft_marker() -> void:
	if not is_inside_tree():
		return
	var craft := craft_job_profession()
	var want := craft != "" and not _modal_open
	if _craft_bubble != null and is_instance_valid(_craft_bubble) and (not want or String(_craft_bubble.get_meta("craft", "")) != craft):
		_craft_bubble.queue_free()
		_craft_bubble = null
	if want and _craft_bubble == null:
		_craft_bubble = EmoteBubble.make("craft", 0.0)
		_craft_bubble.set_meta("craft", craft)
		_craft_bubble.icon = ItemIcon.for_profession(GameState.data, craft)
		_craft_bubble.base_position = Vector2(size.x / 2.0, -12.0)  # GFX-573: lifted so the bigger bubble clears the name plate
		add_child(_craft_bubble)


## True while the craft marker is up.
func craft_marker_shown() -> bool:
	return _craft_bubble != null and is_instance_valid(_craft_bubble) and not _craft_bubble.is_queued_for_deletion()



func _physics_process(delta: float) -> void:
	if activity == "" or not WorkProps.is_valid(activity):
		return
	_work_t += delta
	var f := WorkProps.frame_at(_work_t, 0.0, MotionFx.reduced())
	if f != _work_frame:
		_work_frame = f
		queue_redraw()


## Named sprite per deed context before the generic place art, once a pack lands.
func sprite_keys() -> PackedStringArray:
	return PackedStringArray(["npc_" + deed_context, "place_" + art_kind])


## GFX-129: the place look plus the accessories its display name implies ("Farmer Tian" wears a straw hat).
func _figure_look() -> Dictionary:
	var out := PlaceLooks.figure_look(look, color)
	var role := {"id": display_name, "name": display_name, "age_years": 14 if look.get("child", false) == true else (70 if look.get("hair", "") == "grey" else 30)}
	var acc := PixelFigure.accessories_for(role)
	out["accessories"] = acc
	if not look.has("robe") and PixelFigure.ROLE_ROBES.has(PixelFigure.role_of(role)):
		out["robe"] = PixelFigure.ROLE_ROBES[PixelFigure.role_of(role)]
	return out


func portrait_texture() -> Texture2D:
	if PlaceLooks.is_camp(look):
		return null
	return PixelFigure.frame(_figure_look(), "down", 0)


func draw_generated_art() -> bool:
	if PlaceLooks.is_camp(look):
		PlaceArt.draw(self, "camp", size, color)
		return true
	if deed_context == "ridge_cairn_keeper":  # GFX-376: Dun stands beside his cairn
		RidgeArt.cairn(self, Vector2(-34.0, size.y / 2.0))
	var tex := PixelFigure.frame(_figure_look(), "down", 0)
	var s := float(Sprites.scale())
	var tex_size := Vector2(tex.get_size()) * s
	var sh := Scenery.figure_shadow(tex_size, winter)
	PlaceArt.ellipse(self, Vector2(0, size.y / 2.0 - 1.0), sh.size / 2.0, Scenery.figure_shadow_color(winter))
	draw_texture_rect(tex, Rect2(Vector2(-tex_size.x / 2.0, size.y / 2.0 - tex_size.y), tex_size), false)
	if WorkProps.is_valid(activity):
		WorkProps.draw(self, activity, _work_frame, Vector2(tex_size.x / 2.0, size.y / 2.0 - tex_size.y * 0.45), s)
	return true


func is_available() -> bool:
	return hidden_by_flag == "" or not Effects.flag_active(GameState.world_flags, hidden_by_flag, GameClock.total_days)


## WU-889: 'Doctor: <deed>', with ' · regular +20%' when the giver is a regular client (SIM-431).
static func craft_row_label(craft: String, label: String, regular: bool) -> String:
	var text := "%s: %s" % [craft, label]
	if regular:
		text += " · regular +%d%%" % roundi(Deeds.REGULAR_BONUS * 100.0)
	return text


func get_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	for entry in Deeds.options(GameState.player, GameState.data, deed_context, GameState.world_flags, GameClock.total_days):
		var deed: Dictionary = entry["deed"]
		var label := String(deed["name"])
		if entry["danger"] != "":
			label += " [fight: %s%s]" % [entry["danger"], ", to the death" if entry.get("lethal", false) else ""]
		var row := {"label": label, "action": GameState.perform_deed.bind(deed["id"]), "disabled": entry["disabled"], "reason": entry["reason"] if entry["disabled"] else ""}
		var prof_need: Variant = (deed.get("requires", {}) as Dictionary).get("profession", null)
		if prof_need is Dictionary and GameState.data.professions.has(String(prof_need.get("id", ""))):
			var pdef: ProfessionDef = GameState.data.professions[String(prof_need["id"])]  # WU-876: craft name and icon lead the row
			row["label"] = craft_row_label(pdef.name, label, Deeds.is_regular_client(GameState.player, deed_context))
			var ico := ItemIcon.for_profession(GameState.data, pdef.id)
			if ico != null:
				row["icon"] = ico
		options.append(row)
	return options
