class_name SeasonMarkers
extends Node2D
## WU-639: a small dim leaf over each place that serves an open season task (SeasonBoard.task_spots), in Qingshi and regions one road away (WU-693).
## Hidden when a place is the GoalMarker's target already. reduce_motion: no bob. Lives in the World.

const COLOR := Color(0.72, 0.95, 0.55, 0.9)  ## the goal chevron's look, green (WU-673: more opaque so it reads at 1280x720)
const SCALE := 1.4  ## WU-673: leaf size factor
const PULSE := 0.12  ## WU-673: size swing of the pulse (none with reduce_motion)
const OUTLINE := Color(0.05, 0.1, 0.03, 0.75)

var _nodes: Array[Interactable] = []
var _t := 0.0


func _ready() -> void:
	z_index = 190
	EventBus.player_changed.connect(refresh)
	EventBus.region_changed.connect(_on_region)
	GameClock.days_advanced.connect(_on_days)
	refresh.call_deferred()


func _on_region(_id: String) -> void:
	refresh.call_deferred()


func _on_days(_days: int) -> void:
	refresh()


## Place names to mark for the current region ({} entries skipped when the goal already points there).
static func spot_names() -> PackedStringArray:
	if not GameState.has_session():
		return PackedStringArray()
	var day := GameClock.total_days
	var done: Dictionary = GameState.player.season_tasks.get("progress", {}) if String(GameState.player.season_tasks.get("season_key", "")) == SeasonTasks.season_key(day) else {}
	var goal := GoalMarker.current_target()
	return names_for(GameState.data, GameState.current_region, SeasonTasks.tasks_for(GameState.data, day), done, SeasonTasks.season_name(day), day, String(goal.get("place", "")))


## WU-693: pure picker. Qingshi and any region one road away mark the places serving an open catch/gather task in
## `season`; away from Qingshi hunt tasks mark nothing. `goal_place` is skipped (the goal chevron is already there).
static func names_for(data: GameData, region_id: String, tasks: Array, progress: Dictionary, season: String, day: int, goal_place: String = "") -> PackedStringArray:
	var out: PackedStringArray = []
	if not SeasonBoard.near_village(data, region_id):
		return out
	var use: Array = tasks
	if region_id != SeasonTasks.REGION:
		use = tasks.filter(func(t: Dictionary) -> bool: return String(t.get("kind", "")) != "hunt")
	for s: Dictionary in SeasonBoard.task_spots(data, region_id, use, progress, season, day):
		var nm := String(s["interactable_id"])
		if goal_place != nm and not out.has(nm):
			out.append(nm)
	return out


func refresh() -> void:
	_nodes.clear()
	var parent := get_parent()
	if parent != null:
		var names := spot_names()
		for n in parent.get_children():
			var node := n as Interactable
			if node != null and node.get("npc_id") == null and not node is Roamer and names.has(node.display_name.get_slice(" (", 0)):
				_nodes.append(node)
	set_process(not _nodes.is_empty())
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var bob := 0.0 if MotionFx.reduced() else roundf(sin(_t * 3.0) * 1.5)
	var pulse := 1.0 if MotionFx.reduced() else 1.0 + PULSE * sin(_t * 3.0)
	for node in _nodes:
		if not is_instance_valid(node) or not node.visible:
			continue
		# GFX-271: the leaf floats above the name label, never across it
		var k := SCALE * pulse
		var c := Vector2(node.position.x, node.label_rect().position.y - 8.0 - 9.0 * k + bob)
		var leaf := PackedVector2Array([c + Vector2(0, 9) * k, c + Vector2(-8, 0) * k, c + Vector2(0, -10) * k, c + Vector2(8, 0) * k])
		var shadow := PackedVector2Array()
		for p in leaf:
			shadow.append(p + Vector2(1, 1))
		draw_colored_polygon(shadow, OUTLINE)
		draw_colored_polygon(leaf, COLOR)
		draw_line(c + Vector2(0, 9) * k, c + Vector2(0, -7) * k, Color(0.3, 0.5, 0.25, 0.6), 1.0)
