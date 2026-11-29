class_name Follower
extends Node2D
## GFX-280: the friend who came along today walks behind the player. Draws the same generated pixel figure as the
## villager's own NPC node (NPC.look_of), trails the player along a ring buffer of their recent positions, bobs
## when idle (not under Reduce motion) and shows their name below the feet, never over the player's head.

const NPC_SCRIPT := preload("res://src/world/interactables/npc.gd")
const SAMPLE_STEP := 4.0  ## px of player travel per path sample
const MAX_SAMPLES := 40
const TRAIL_DISTANCE := 28.0  ## px of path between the player and the friend
const BOB_SPEED := 2.4
const BOB_PIXELS := 1.0

var npc_id := ""
var display_name := ""
var player: Node2D
var _samples: Array[Vector2] = []
var _look: Dictionary = {}
var _dir := "down"
var _frame := 0
var _time := 0.0
var _moving := false


## The point `distance` px back along `samples` (oldest first, the last one is the player's), clamped to the oldest.
static func trail_point(samples: Array[Vector2], distance: float) -> Vector2:
	if samples.is_empty():
		return Vector2.ZERO
	var left := distance
	var i := samples.size() - 1
	while i > 0:
		var seg := samples[i].distance_to(samples[i - 1])
		if seg >= left:
			return samples[i].lerp(samples[i - 1], left / seg if seg > 0.0 else 0.0)
		left -= seg
		i -= 1
	return samples[0]


## Appends `pos` when the player moved SAMPLE_STEP since the last sample; keeps at most MAX_SAMPLES.
static func push_sample(samples: Array[Vector2], pos: Vector2) -> bool:
	if not samples.is_empty() and samples[samples.size() - 1].distance_to(pos) < SAMPLE_STEP:
		return false
	samples.append(pos)
	if samples.size() > MAX_SAMPLES:
		samples.pop_front()
	return true


func setup(id: String, friend_name: String, player_node: Node2D, color: Color) -> void:
	npc_id = id
	display_name = friend_name
	player = player_node
	_look = NPC_SCRIPT.look_of(id, color)
	_samples.clear()
	var start := player.position + Vector2(-TRAIL_DISTANCE, 6.0)
	_samples.append(start)
	_samples.append(player.position)
	position = start
	queue_redraw()


func _process(delta: float) -> void:
	if player == null:
		return
	_time += delta
	push_sample(_samples, player.position)
	if _samples.size() < 2:
		_samples.append(player.position)
	else:
		_samples[_samples.size() - 1] = player.position
	var target := trail_point(_samples, TRAIL_DISTANCE)
	var step := target - position
	_moving = step.length() > 0.5
	if _moving:
		_dir = ("right" if step.x > 0.0 else "left") if absf(step.x) > absf(step.y) else ("down" if step.y > 0.0 else "up")
	position = target
	_frame = int(_time * 6.0) % 3 if _moving else 0
	queue_redraw()


func label_text() -> String:
	return display_name


func _draw() -> void:
	var tex := PixelFigure.frame(_look, _dir, _frame)
	var s := float(Sprites.scale())
	var tex_size := Vector2(tex.get_size()) * s
	var bob := 0.0 if (_moving or MotionFx.reduced()) else -absf(sin(_time * BOB_SPEED)) * BOB_PIXELS
	PlaceArt.ellipse(self, Vector2(0, 14), Vector2(tex_size.x * 0.4, 3.5), Color(0, 0, 0, 0.22))
	draw_texture_rect(tex, Rect2(Vector2(-tex_size.x / 2.0, 15.0 - tex_size.y + bob), tex_size), false)
	var font := ThemeDB.fallback_font
	var w := 120.0
	draw_string(font, Vector2(-w / 2.0 + 1, 31), display_name, HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2(-w / 2.0, 30), display_name, HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color("f2e3b8"))
