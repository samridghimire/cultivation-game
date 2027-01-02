class_name Interactable
extends Area2D
## Base class for anything the player can walk up to and use.
##
## Subclasses override get_options() to return menu entries:
##   {"label": String, "action": Callable, "disabled": bool (optional),
##    "reason": String (optional, why it is disabled; shown in the warning color when focused),
##    "description": String (optional, shown under the menu when an enabled option is focused),
##    "keep_open": bool (optional, re-show the menu after the action),
##    "color": Color (optional, tints the row text in every state; a disabled row gets a muted version)}
## Actions should call GameState methods, not change data directly.
## Menus call menu_options(), which adds shared entries (e.g. artifact anchors).

@export var display_name := "Object"
## C-468: the person behind a stall or clinic menu ("Old Mother Tang"); "" = none. Shown in the menu labels.
@export var keeper := ""
@export var size := Vector2(64, 64)
@export var color := Color.WHITE
## How far beyond its footprint the player can be and still interact.
@export var reach := 28.0
## Creation Artifact anchor id (data/regions.json "anchor_id"); "" = not an anchor.
@export var anchor_id := ""
## regions.json place `tags` (FEST-008 practice places).
var tags: Array = []
## PlaceArt look: the regions.json place type or "npc" ("" = plain box).
var art_kind := ""
var end_piece := ""  # GFX-362: a travel place's optional extra piece (boardwalk planks), from data/regions.json
var art_look := ""  ## GFX-344: optional look of an inheritance/meditation place (sprite `place_<kind>_<look>`)
var winter := false  ## GFX-114: the region's ground is snowy (woods get snow caps, herb beds go dormant)
var region_id := ""  ## GFX-333: set by the world builder; with `season` it picks the pack trees of a woods site
var season := ""
var building_style := "thatch"  ## GFX-100: regions.json map.building_style, set by the world builder
## The player's current interaction target pulses (set by Player).
## WU-715: set by the world on the person the HUD goal card names; their plate is ranked first and never hidden.
var goal_target := false
var highlighted := false:
	set(value):
		highlighted = value
		set_process(value)
		queue_redraw()
		_redraw_label()

var _pulse_time := 0.0
const ROAMER_FEET_PAD := 6.0  ## GFX-303: px a beast's art runs past its box below the feet.
## Added to the name label's position; World.spread_labels lifts labels that would overlap (WU-087).
var label_offset := Vector2.ZERO
## GFX-565: the label offset before the layout passes (regions.json label_offset); a place plate stays within PLATE_HOME_MAX of it.
var home_label_offset := Vector2.ZERO
const PLATE_HOME_MAX := 12.0
const LABEL_FONT_SIZE := 14
## GFX-559: a place name is full within 6 tiles of the player, fades out by 8 tiles and is hidden beyond.
const PLACE_NEAR := 192.0
const PLACE_FAR := 256.0
const PLACE_FAR_ALPHA := 0.35
## WU-549: labels sharing a row keep at least this many px between them.
const LABEL_MIN_GAP := 12.0
const PLATE_PAD := 3.0  ## GFX-202: the dark plate drawn behind a name grows its rect by this much
## WU-555: a person re-lays their label against the fixed place labels once they have moved this far, at most this often.
const RELAYOUT_MOVE := 6.0
const RELAYOUT_EVERY := 0.2
const RELAYOUT_EASE := 0.15
var _place_rects: Array[Rect2] = []
var _label_avoid := Vector2.ZERO
var _label_target := Vector2.ZERO
var _label_anchor := Vector2.INF
var _walk_lift := 0.0  ## WU-569: the y lift currently applied because the player stands on this label
var _walk_lift_target := 0.0
var _relayout_wait := 0.0
static var ground_style := "grass"
## Draws the name label above every sibling building (WU-278).
var _label_node: Node2D
## The top hint names this place: a gold "!" is drawn above its label (WU-280).
var hinted := false
## GFX-274: the player stands within GUIDE_NEAR px, so the guide marker hides.
var guide_near := false
const GUIDE_NEAR := 48.0
## Added to the label's y (and badge) by spread_on_screen when the screen-edge clamp made it overlap (WU-281).
var screen_lift := 0.0
## WU-821: the plate lies mostly over a pond: its backing is darker so the name stays readable on dark water.
var on_water := false:
	set(v):
		if v != on_water:
			on_water = v
			if _label_node != null:
				_label_node.queue_redraw()
## Fade of the name label by distance to the player (GFX-015); 0 hides it and frees its spot.
var label_fade := 1.0
## Set by spread_on_screen when a HUD panel covers the label and it cannot move clear: drawn dimmed.
var label_covered := false
var crowd_hidden := false  ## WU-475: another label in a crowd keeps the screen; this one is not drawn
## GFX-073: sideways slide (px) that keeps the label clear of HUD panels, and whether the anchor is off screen / under a panel.
var screen_shift_x := 0.0
var label_offscreen := false


func _ready() -> void:
	_label_node = Node2D.new()
	_label_node.z_index = 10
	_label_node.draw.connect(_draw_label)
	add_child(_label_node)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size + Vector2(reach, reach) * 2.0
	shape.shape = rect
	add_child(shape)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	EventBus.player_changed.connect(_refresh)
	set_process(highlighted)
	_refresh()


func _process(delta: float) -> void:
	_pulse_time += delta
	queue_redraw()
	_redraw_label()


func get_options() -> Array[Dictionary]:
	return []


## WU-692: true for a merchant's stall (its roof blocks other places' labels).
func is_stall() -> bool:
	return false


## WU-427: true when interacting acts at once (no menu), e.g. a forage pickup. Called when the interact key is pressed.
func use_directly() -> bool:
	return false


## The speaker's framed portrait in menus and dialogue (WU-408); null = no portrait column.
func portrait_texture() -> Texture2D:
	return null


## get_options() plus the anchor entry when this place is an artifact anchor.
func menu_options() -> Array[Dictionary]:
	var options := get_options()
	var practice := GameState.practice_offer(tags) if not tags.is_empty() else ""
	if practice != "":
		var reason := GameState.check_practice(practice)
		var pname := String(FestivalContest.contest_of(GameState.data, practice)["name"])
		options.append({"label": "Practise for the %s (1 day)" % pname, "description": "A day's practice adds +%d to this year's roll (max +%d)." % [FestivalContest.PRACTICE_PER_DAY, FestivalContest.PRACTICE_MAX], "action": GameState.practise_for_contest.bind(practice), "disabled": reason != "", "reason": reason})
	if anchor_id == "":
		return options
	var c: CharacterData = GameState.player
	if c.anchors.has(anchor_id):
		var label := "Release artifact anchor" if c.anchors[-1] != anchor_id else "Release artifact anchor (current respawn point)"
		if c.anchors[-1] != anchor_id:
			options.append({"label": "Make this your respawn point", "action": GameState.bind_anchor.bind(anchor_id), "keep_open": true})
		if c.anchors.size() > 1:
			options.append({"label": label, "action": GameState.unbind_anchor.bind(anchor_id), "keep_open": true})
	else:
		var slots := CreationArtifact.anchor_slots(c, GameState.data)
		if c.anchors.size() >= slots:
			options.append({"label": "Bind artifact anchor here (All %d anchor slots are bound; release one first)" % slots, "action": GameState.bind_anchor.bind(anchor_id), "disabled": true, "keep_open": true})
		else:
			options.append({"label": "Bind artifact anchor here (%d/%d used)" % [c.anchors.size(), slots], "action": GameState.bind_anchor.bind(anchor_id), "keep_open": true})
	return options


## Whether this can currently be interacted with (e.g. a dead NPC cannot).
func is_available() -> bool:
	return true


func _refresh() -> void:
	visible = is_available()
	queue_redraw()
	_redraw_label()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.add_interactable(self)


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		body.remove_interactable(self)


## The text of the name label.
func label_text() -> String:
	return display_name


## The text after the key on the [E] chip (NPCs add a birthday note, WU-482).
func prompt_text() -> String:
	return display_name


## WU-508: sets the label layer's alpha (faded over the player, hidden under the [E] chip).
func set_label_player_alpha(a: float) -> void:
	_base_label_alpha = a
	_apply_label_alpha()


## GFX-577: the plate's alpha is the base alpha (player overlap, chip, panels) times the crowd factor below.
var _base_label_alpha := 1.0
var crowd_cap := 1.0  ## GFX-577: 1 = shown, 0 = faded out because 8 nearer plates are up
var _cap_tween: Tween = null
var _cap_target := 1.0


func _apply_label_alpha() -> void:
	var a := _base_label_alpha * crowd_cap
	if _label_node != null and not is_equal_approx(_label_node.modulate.a, a):
		_label_node.modulate.a = a


## GFX-577: fades the plate out (or back in) over 0.15 s; instant with reduce_motion or outside the tree.
func set_crowd_faded(faded: bool) -> void:
	var target := 0.0 if faded else 1.0
	if is_equal_approx(crowd_cap, target) and _cap_tween == null:
		return
	if _cap_tween != null and _cap_tween.is_valid() and is_equal_approx(_cap_target, target):
		return  # REVIEW: already fading there; restarting on every re-spread would never let it finish
	_cap_target = target
	if _cap_tween != null and _cap_tween.is_valid():
		_cap_tween.kill()
	_cap_tween = null
	if not is_inside_tree() or Settings.get_value("reduce_motion"):
		crowd_cap = target
		_apply_label_alpha()
		return
	_cap_tween = create_tween()
	_cap_tween.tween_method(func(v: float) -> void:
		crowd_cap = v
		_apply_label_alpha(), crowd_cap, target, 0.15)
	_cap_tween.finished.connect(func() -> void: _cap_tween = null)


## The color of the name label (NPCs override it, WU-138).
func label_color() -> Color:
	return Color.WHITE


## GFX-475: the label baseline in local space before offsets. Places put the plate above their top edge; a stall's
## art stands taller than its place rect, so a stall's plate hangs under the counter (its bottom edge) instead.
func label_base_y() -> float:
	if is_stall():
		return size.y / 2.0 + 8.0 + label_text_size(label_text()).y * 0.8
	return -size.y / 2.0 - 8.0


## The rect the name label covers, in the parent's coordinates (for overlap checks).
func label_rect(text: String = "") -> Rect2:
	if text == "":
		text = label_text()
	var sz := label_text_size(text)
	var w := sz.x
	var h := sz.y
	return Rect2(position + Vector2(-w / 2.0, label_base_y() - h * 0.8) + label_offset, Vector2(w, h))


## PERF-019: measured label text sizes by string; shaping a string is the slow part of every label pass.
static var _text_sizes: Dictionary = {}


static func label_text_size(text: String) -> Vector2:
	if _text_sizes.has(text):
		return _text_sizes[text]
	var font := ThemeDB.fallback_font
	var sz := Vector2(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FONT_SIZE).x, font.get_height(LABEL_FONT_SIZE))
	if _text_sizes.size() > 512:
		_text_sizes.clear()
	_text_sizes[text] = sz
	return sz


## The names in `names` that appear in `hint`, longest first; a name inside an already-counted longer one
## (e.g. "Clinic" within "Village Clinic") is not counted again (WU-280). An NPC label "Name (Title)" also
## matches a hint that writes "Name (Realm)" (WU-297: hints name people by realm, labels by title).
static func hinted_names(hint: String, names: Array) -> Array:
	var sorted := names.duplicate()
	sorted.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	var found: Array = []
	var rest := hint
	for n: String in sorted:
		if n == "" or found.has(n):
			continue
		var key := n
		if not rest.contains(key) and n.contains(" ("):
			key = n.get_slice(" (", 0) + " ("
		if rest.contains(key):
			found.append(n)
			rest = rest.replace(key, "")
	return found


## The nodes the top `hint` points at: those whose display_name it names; when it names none here but names
## another region, the road (nodes with a `hint_region` property) instead (WU-283).
## With `c`, a hinted region no route leads toward marks nothing (WU-292).
static func hinted_targets(hint: String, nodes: Array, data: GameData, region_id: String, c: CharacterData = null) -> Array:
	var names: Array = nodes.map(func(n: Interactable) -> String: return n.display_name)
	var hit := hinted_names(hint, names)
	if not hit.is_empty():
		return nodes.filter(func(n: Interactable) -> bool: return hit.has(n.display_name))
	var target := Guidance.hinted_region(data, hint, region_id)
	if target == "":
		return []
	if c != null and Guidance.first_hop(c, data, region_id, target) == "":
		return []
	return nodes.filter(func(n: Interactable) -> bool: return "hint_region" in n)


## Display names of what the world marks in `region_id`: data places plus the NPCs it spawns there (WU-293).
## Mirrors World._build_npcs / _build_generated_npcs so the HUD badge and the world marker agree.
static func region_marker_names(data: GameData, npcs: Dictionary, region_id: String, player: CharacterData = null) -> Array:
	var names: Array = []
	var region: Dictionary = data.regions.get(region_id, {})
	for place: Dictionary in region.get("places", []):
		names.append(str(place.get("display_name", "")))
	for c in Npcs.in_region(npcs, data, region_id):
		if data.npcs.has(c.id):
			var def: Dictionary = data.npcs[c.id]
			names.append("%s (%s)" % [c.name, def["title"]] if def.has("title") else c.name)
		else:
			names.append("%s (%s)" % [c.name, Npcs.world_title(c, player, data)])
	return names


## Whether the gold "!" badge shows above the label: hinted places, and NPCs who need you (WU-402).
func shows_badge() -> bool:
	return guide_shown()


## GFX-274: the hinted marker shows unless the player stands on the place or the "Guide marker" setting is off.
func guide_shown() -> bool:
	return hinted and not guide_near and Settings.get_value("guide_marker") == true


## Sets or clears `hinted`, redrawing only when it changed.
func set_hinted(value: bool) -> void:
	if hinted == value:
		return
	hinted = value
	if value:
		label_fade = 1.0
	_redraw_label()


## Lifts the labels of `nodes` (in order) until none overlaps an earlier one; labels on one row also keep
## LABEL_MIN_GAP px apart (WU-549), so two names never read as one.
static func spread_labels(nodes: Array) -> void:
	var rects: Array[Rect2] = []
	var anchors: Array[Vector2] = []
	var soft_lift: Array[float] = []
	for node: Interactable in nodes:
		rects.append(node.label_rect(node.label_text()).grow_individual(LABEL_MIN_GAP / 2.0, 0.0, LABEL_MIN_GAP / 2.0 + node.strip_extras_width(), 0.0))
		anchors.append(node.position)
		soft_lift.append(LabelLayout.PERSON_MAX_LIFT if node.is_person() else 0.0)  # C-447: a small sideways step before a tall lift
	var shifts := LabelLayout.offsets(rects, anchors, soft_lift)
	for i in nodes.size():
		var node := nodes[i] as Interactable
		node.label_offset += shifts[i]
		node._walk_lift = 0.0  # WU-571: a full re-spread rewrites the offset; the walk lift restarts from it
		node._walk_lift_target = 0.0
		if node.is_person():  # WU-522: a person's label may rise but never drops onto their own head (GFX-206: below the feet is fine)
			node.label_offset.y = minf(node.label_offset.y, maxf(0.0, node._label_avoid.y))


## GFX-201: a label whose rect overlaps the player's sprite rect moves above it (below when that leaves the map).
static func clear_player_labels(nodes: Array, player_rect: Rect2, bounds: Rect2) -> void:
	for node: Interactable in nodes:
		if node.label_text() != "":
			var d := LabelLayout.clear_of(node.label_rect(), player_rect, bounds)
			node.label_offset.y += d
			node._walk_lift += d  # WU-571: counted as a walk lift, so it is undone when the player walks away


## WU-569: re-aims every label's walk lift at the player's current rect (the lift it already carries is taken out first,
## so a label returns to its place once the player leaves). `tick_walk_lift` eases it there.
static func aim_walk_lift(nodes: Array, player_rect: Rect2, bounds: Rect2) -> void:
	for node: Interactable in nodes:
		if node.label_text() == "":
			continue
		var base := node.label_rect()
		base.position.y -= node._walk_lift
		node._walk_lift_target = LabelLayout.clear_of(base, player_rect, bounds)


## WU-569: moves the applied walk lift toward its target (snaps under reduce_motion); returns whether it changed.
func tick_walk_lift(delta: float) -> bool:
	if is_equal_approx(_walk_lift, _walk_lift_target):
		return false
	var next := _walk_lift_target if MotionFx.reduced() or absf(_walk_lift_target - _walk_lift) <= 0.5 else move_toward(_walk_lift, _walk_lift_target, maxf(1.0, absf(_walk_lift_target - _walk_lift) * minf(1.0, delta / RELAYOUT_EASE)))
	var d := next - _walk_lift
	_walk_lift = next
	label_offset.y += d
	_label_target.y += d
	_redraw_label()
	return true


## WU-511: a person's name label (NPC or roamer) never sits on a place's label: it drops below their feet or slides.
## GFX-303: `landmarks` (ponds, rocks...) are obstacles for beasts' labels, and a beast's label never sits on its own figure.
static func clear_person_labels(nodes: Array, landmarks: Array[Rect2] = []) -> void:
	var places: Array[Rect2] = []
	var bodies: Array[Rect2] = []  # WU-696: a place's art (rift, pond rock) is an obstacle for a villager's label
	for node: Interactable in nodes:
		if not node.is_person() and node.label_text() != "":
			places.append(node.label_rect(node.label_text()))
			if node is SecretRealmEntrance:  # rifts and gates are big rock art; other places keep their old rules
				bodies.append(Rect2(node.position - node.size / 2.0, node.size))
	for node: Interactable in nodes:
		if node.is_person() and node.label_text() != "":
			var blockers: Array[Rect2] = places.duplicate()
			if node is Roamer:
				blockers.append_array(landmarks)
			if node.get("npc_id") != null:
				for body in bodies:
					if not body.has_point(node.position):  # not the place the villager works at
						blockers.append(body)  # WU-696: villagers too. These stay put, so the walking relayout keeps them (the figure moves, so not it)
			var own: Array[Rect2] = blockers.duplicate()
			if node is Roamer:
				own.append(Rect2(node.position - node.size / 2.0, node.size))
			var feet_y: float = node.position.y + node.size.y / 2.0 + (ROAMER_FEET_PAD if node is Roamer else 0.0)  # a beast's art runs past its box
			var avoid := LabelLayout.person_offset(node.label_rect(node.label_text()), feet_y, own)
			node.label_offset += avoid
			node._place_rects = blockers
			node._label_avoid = avoid
			node._label_anchor = node.position
			node._label_target = node.label_offset
	_yield_place_labels(nodes)


## WU-686: a place label that still sits on a standing villager's figure, prop (lectern, stall) or name drops below its place.
## Skips places with a hand-set label_offset only when below is not clear either (see LabelLayout.below_place_if_blocked).
static func clear_place_labels_from_figures(nodes: Array) -> void:
	var obstacles: Array[Rect2] = []
	for node: Interactable in nodes:
		if node.is_person() and node.visible:
			obstacles.append(Rect2(node.position + Vector2(-28.0, -34.0), Vector2(84.0, 60.0)))
	var stalls: Array[Rect2] = []  # WU-692: a merchant's stall roof is an obstacle for every other place's label
	for node: Interactable in nodes:
		if node.is_stall() and node.visible:
			stalls.append(Rect2(node.position - node.size / 2.0, node.size))
	if obstacles.is_empty() and stalls.is_empty():
		return
	for node: Interactable in nodes:
		if node.is_person() or node.label_text() == "":
			continue
		var place := Rect2(node.position - node.size / 2.0, node.size)
		var blockers := obstacles.duplicate()
		for st in stalls:
			if st != place:
				blockers.append(st)
		var dy := LabelLayout.below_place_if_blocked(node.label_rect(node.label_text()), place, blockers)
		if dy != 0.0:
			node.label_offset.y += dy
			node._label_target = node.label_offset


## GFX-206: a named villager whose label still hits a place label after `person_offset` makes the place label yield:
## it moves clear of the person's label (up if the person is below it, else down).
static func _yield_place_labels(nodes: Array) -> void:
	for node: Interactable in nodes:
		if not node.is_person() or node.get("npc_id") == null or node.label_text() == "":
			continue
		var mine := node.label_rect(node.label_text())
		for other: Interactable in nodes:
			if other.is_person() or other.label_text() == "":
				continue
			var theirs := other.label_rect(other.label_text())
			if not mine.grow(2.0).intersects(theirs):
				continue
			var dy := mine.position.y - 2.0 - theirs.end.y if theirs.get_center().y < mine.get_center().y else mine.end.y + 2.0 - theirs.position.y
			other.label_offset.y += dy


## GFX-568: the rect a place's pack sprite is drawn in (parent coordinates), or an empty rect for code-drawn places.
static func sprite_rect(node: Interactable) -> Rect2:
	if node.is_person() or node.art_kind == "travel":
		return Rect2()
	var art := Sprites.first(node.sprite_keys())
	if art == null:
		return Rect2()
	var tex_size := art.get_size()
	var k := maxi(1, int(minf(node.size.x / tex_size.x, node.size.y / tex_size.y)))
	if node.art_kind == "meditation" or node.art_kind == "secret_realm_seal":
		k = mini(k, Sprites.scale())
	return Rect2(node.position - tex_size * k / 2.0, tex_size * k)


## GFX-568: a sprite place's plate is centred PLATE_BELOW_SPRITE px under its sprite; a hand-set regions.json
## label_offset wins, and code-drawn places keep their usual offset.
const PLATE_BELOW_SPRITE := 4.0

static func home_plates_under_sprites(nodes: Array) -> void:
	for node: Interactable in nodes:
		if node.is_person() or node.label_offset != Vector2.ZERO or node.label_text() == "":
			continue
		var r := sprite_rect(node)
		if r.size == Vector2.ZERO:
			continue
		var h := label_text_size(node.label_text()).y
		node.label_offset.y = r.end.y + PLATE_BELOW_SPRITE + h * 0.8 - node.position.y - node.label_base_y()
		node._label_target = node.label_offset


## GFX-568: a person whose feet stand inside a place's sprite rect keeps their plate above their head, off the place's home spot.
static func lift_plates_inside_sprites(nodes: Array) -> void:
	var rects: Array[Rect2] = []
	for node: Interactable in nodes:
		var r := sprite_rect(node)
		if r.size != Vector2.ZERO:
			rects.append(r)
	for node: Interactable in nodes:
		if not node.is_person():
			continue
		var feet := Vector2(node.position.x, node.position.y + node.size.y / 2.0)
		for r in rects:
			if r.has_point(feet):
				node.label_offset.y = minf(node.label_offset.y, 0.0)
				node._label_target = node.label_offset
				break


## GFX-565: a place plate sits on its own sprite: layout passes may move it at most PLATE_HOME_MAX px from its home spot
## (people walk, places do not: a person plate that meets it moves instead, see World._declutter_npc_plates).
static func keep_place_plates_home(nodes: Array) -> void:
	for node: Interactable in nodes:
		if node.is_person() or node.label_text() == "":
			continue
		var d := node.label_offset - node.home_label_offset
		if d.length() > PLATE_HOME_MAX:
			node.label_offset = node.home_label_offset + d.limit_length(PLATE_HOME_MAX)
			node._label_target = node.label_offset


## WU-555: call once after spread/clamp so a person's eased target starts at the laid-out offset.
static func sync_person_labels(nodes: Array) -> void:
	for node: Interactable in nodes:
		if node.is_person():
			node._label_target = node.label_offset


## WU-555: the label offset a person needs at `anchor` (their home + wander, no bob) to clear `place_rects`, given
## `base`, the offset they would have with no place in the way. Pure: also the unit-test entry point.
static func relayout_person(label_at_base: Rect2, place_rects: Array[Rect2], feet_y: float = NAN) -> Vector2:
	return LabelLayout.person_offset(label_at_base.grow_individual(LABEL_MIN_GAP / 2.0, 0.0, LABEL_MIN_GAP / 2.0, 0.0), feet_y, place_rects)


## WU-555: called by a moving person every physics frame with their bob-free position. Re-lays the label when they
## have moved RELAYOUT_MOVE px since it was last placed (at most every RELAYOUT_EVERY s) and eases it there.
func person_label_tick(delta: float, anchor: Vector2) -> void:
	if _place_rects.is_empty():
		return
	_relayout_wait -= delta
	if _relayout_wait <= 0.0 and _label_anchor.is_finite() and anchor.distance_to(_label_anchor) > RELAYOUT_MOVE:
		_relayout_wait = RELAYOUT_EVERY
		_label_anchor = anchor
		var base := _label_target - _label_avoid
		var rect := label_rect(label_text())
		rect.position += base - label_offset + (anchor - position)
		_label_avoid = relayout_person(rect, _place_rects, anchor.y + size.y / 2.0)
		_label_target = base + _label_avoid
	if label_offset != _label_target:
		label_offset = _label_target if MotionFx.reduced() else label_offset.move_toward(_label_target, maxf(0.5, label_offset.distance_to(_label_target) * minf(1.0, delta / RELAYOUT_EASE)))
		_redraw_label()


## WU-511: whether this is a person or creature (NPC, roamer) rather than a place.
func is_person() -> bool:
	return get("npc_id") != null or self is Roamer or art_kind == "deed_giver"  # GFX-202: a deed giver is a standing person too


## The interact prompt already names the current target, so its own label is not drawn
## (it sat under the player sprite and the prompt, WU-176). The HUD shows the prompt
## whenever a target exists, so the target's own label is always hidden.
## GFX-101: the 8 rects (two 4x2 / 2x4 arms per corner) of the four pixel corner brackets around `box`.
static func bracket_rects(box: Rect2, arm: float = 4.0, thick: float = 2.0) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var l := box.position.x
	var t := box.position.y
	var r := box.end.x
	var b := box.end.y
	out.append(Rect2(l, t, arm, thick))
	out.append(Rect2(l, t, thick, arm))
	out.append(Rect2(r - arm, t, arm, thick))
	out.append(Rect2(r - thick, t, thick, arm))
	out.append(Rect2(l, b - thick, arm, thick))
	out.append(Rect2(l, b - arm, thick, arm))
	out.append(Rect2(r - arm, b - thick, arm, thick))
	out.append(Rect2(r - thick, b - arm, thick, arm))
	return out


static func label_visible(is_target: bool) -> bool:
	return not is_target


## The rect the label is drawn at in the parent's coordinates once clamped inside `view` (WU-281).
func drawn_label_rect(view: Rect2) -> Rect2:
	var rect := label_rect()
	rect.position.x = clamp_label_left(rect.position.x + screen_shift_x, rect.size.x, view.position.x, view.end.x, 8.0, plate_pad_left(), plate_pad_right())  # WU-699: clamp after the shift
	rect.position.y += screen_lift
	if shows_badge():
		# The "!" badge sits above the label: a 20px circle centered on it, 14px over the baseline.
		var base := position.y + label_base_y() + label_offset.y + screen_lift
		var badge := Rect2(rect.position.x + rect.size.x / 2.0 - 10.0, base - 34.0, 20.0, 20.0)
		rect = rect.merge(badge)
	return rect


## WU-441: whether the node has a label that would show if it were not the target (the chip then sits on it).
func label_drawn_ignoring_target() -> bool:
	return visible and label_text() != ""


## GFX-236: set while the Sworn-friend oath plays: no place label or name plate is drawn.
static var labels_suppressed := false


## WU-828: set while a dialogue with a dim backdrop is up: no plate reads through the dimmed world.
static var labels_dimmed := false
## WU-828: the arrival banner's title while it shows; a place plate with the same text is hidden (the name shows once).
static var hidden_place_text := ""


## WU-828: whether a place plate repeats the arrival banner's title (people never match: their plates are names of people).
func _repeats_arrival_title() -> bool:
	return hidden_place_text != "" and not is_person() and label_text() == hidden_place_text


## Whether the name label is drawn at all (unavailable places and the current target hide it).
func label_drawn() -> bool:
	return visible and not labels_suppressed and not labels_dimmed and not _repeats_arrival_title() and not label_offscreen and not crowd_hidden and label_visible(highlighted) and label_fade > 0.0


## How visible the name label is for a player standing at `player_pos` (parent coordinates).
## Places are full strength within PLACE_NEAR px and fade to nothing at PLACE_FAR px (GFX-025, GFX-559); region exits always show,
## except hinted or highlighted ones and with the "Show all place names" setting. NPC labels override this (GFX-015).
func label_alpha(player_pos: Vector2) -> float:
	if hinted or highlighted or self is TravelPoint or Settings.get_value("show_all_labels"):
		return 1.0
	return proximity_alpha(position.distance_to(player_pos), PLACE_NEAR, PLACE_FAR)


## 1 within `near`, 0 beyond `far`, linear between (GFX-015).
static func proximity_alpha(dist: float, near: float, far: float) -> float:
	if dist <= near:
		return 1.0
	if dist >= far:
		return 0.0
	return (far - dist) / (far - near)


## Updates `label_fade` for the player's position and redraws the label if it changed.
func refresh_label_alpha(player_pos: Vector2) -> void:
	var near := hinted and position.distance_to(player_pos) <= GUIDE_NEAR
	if near != guide_near:
		guide_near = near
		_redraw_label()
	var a := label_alpha(player_pos)
	if not is_equal_approx(a, label_fade):
		label_fade = a
		_redraw_label()


## GFX-069: a faded label this close to the player ranks as highlighted, so it is readable on approach.
const FADED_NEAR := 60.0
## GFX-069: seconds between label re-spreads while beasts or villagers move, and the move that counts.
const RESPREAD_INTERVAL := 0.25
const RESPREAD_MOVE := 4.0


## GFX-069: 0 = highlighted (or faded and within FADED_NEAR of the player), 1 = a great beast, 2 = places, 3 = villagers and other beasts.
static func label_rank(node: Interactable, player_pos: Vector2) -> int:
	if node.highlighted or node.goal_target or (node.label_covered and node.position.distance_to(player_pos) <= FADED_NEAR):
		return 0
	if node.get("great") == true:
		return 1
	# WU-481: place labels never move; villagers and wandering beasts yield to them.
	return 3 if is_moving_label(node) else 2


## WU-481: whether a node's label belongs to something that walks (a villager or a wandering beast).
static func is_moving_label(node: Interactable) -> bool:
	return node.get("npc_id") != null or node is Roamer


## GFX-069: whether a label re-spread is due: something moved more than RESPREAD_MOVE and RESPREAD_INTERVAL passed.
static func respread_due(clock: float, moved_px: float) -> bool:
	return clock >= RESPREAD_INTERVAL and moved_px > RESPREAD_MOVE


## Resolves label overlaps after the screen-edge clamp (WU-281, WU-421); `view` is the visible
## area in the nodes' parent coordinates. Labels are ranked (highlighted, nearest to `player_pos`,
## places before NPCs) and LabelLayout nudges or fades the lower-ranked ones. Redraws labels that changed.
## `occupied` are HUD rects in the same coordinates; labels that cannot clear them are dimmed (GFX-025).
const GREAT_FIGURE := Vector2(48.0, 40.0)  ## GFX-071: a great beast's drawn body


## WU-591: a person's drawn sprite is 16x20 px at scale 2 = 32x40 above their feet; labels measure from this.
const FIGURE_HEIGHT := 40.0


## WU-567: the drawn body of a standing person (the full sprite above their feet), grown a little.
static func person_figure_rect(node: Interactable) -> Rect2:
	var feet := node.position.y + node.size.y / 2.0
	return Rect2(node.position.x - 16.0, feet - FIGURE_HEIGHT, 32.0, FIGURE_HEIGHT + 2.0)



const PLACE_PLATE_MAX_DRIFT := 40.0  ## GFX-499

static func spread_on_screen(nodes: Array, view: Rect2, occupied: Array[Rect2] = [], player_pos: Vector2 = Vector2.ZERO, figure_blockers: Array[Rect2] = []) -> void:
	var shown: Array = []
	var was_lift := {}
	for node: Interactable in nodes:
		var before := node.screen_lift
		was_lift[node] = before
		node.screen_lift = 0.0
		var was_shift: float = node.screen_shift_x
		var was_off: bool = node.label_offscreen
		node.screen_shift_x = 0.0
		node.label_offscreen = anchor_hidden(node.position, view, occupied)
		if node.crowd_hidden:  # WU-475: re-decided below
			node.crowd_hidden = false
			node._redraw_label()
		if node.label_offscreen != was_off or was_shift != 0.0:
			node._redraw_label()
		if node.label_drawn():
			shown.append(node)
		else:
			if before != 0.0 or node.label_covered:
				node.label_covered = false
				node._redraw_label()
	var rank_of := {}  # PERF-019: the sort key is computed once per label, not once per comparison
	var npc_of := {}
	for node: Interactable in shown:
		rank_of[node] = label_rank(node, player_pos)
		npc_of[node] = node.get("npc_id") != null
	var ranked := shown.duplicate()
	ranked.sort_custom(func(a: Interactable, b: Interactable) -> bool:
		var ra: int = rank_of[a]
		var rb: int = rank_of[b]
		if ra != rb:
			return ra < rb
		var a_stall := a.is_stall()  # WU-758: a stall's plate hangs under its counter first; the buildings around it yield
		if a_stall != b.is_stall():
			return a_stall
		var an: bool = npc_of[a]
		var bn: bool = npc_of[b]
		if an != bn:
			return not an
		return a.position.distance_to(player_pos) < b.position.distance_to(player_pos))
	var crowd_rects: Array[Rect2] = []
	var crowd_prio: Array[int] = []
	for node: Interactable in ranked:
		crowd_rects.append(node.drawn_label_rect(view))
		crowd_prio.append(0 if node.goal_target else (2 if node.get("npc_id") != null else 1))
	var keep := LabelLayout.crowd_keep(crowd_rects, crowd_prio, -1)
	var kept: Array = []
	for i in ranked.size():
		if keep[i]:
			kept.append(ranked[i])
		else:
			(ranked[i] as Interactable).crowd_hidden = true
			(ranked[i] as Interactable).screen_lift = 0.0
			(ranked[i] as Interactable).label_covered = false
			(ranked[i] as Interactable)._redraw_label()
	ranked = kept
	var rects: Array[Rect2] = []
	for node: Interactable in ranked:
		var r := node.drawn_label_rect(view)
		var dx := slide_clear(r, view, occupied)  # GFX-073: slide sideways off the HUD panels
		if dx != 0.0:
			node.screen_shift_x = dx
			node._redraw_label()
			r.position.x += dx
		rects.append(r)
	var blockers: Array[Rect2] = occupied.duplicate()
	blockers.append_array(figure_blockers)  # GFX-275: seated figures are never sat on by a label
	var own: Dictionary = {}
	for i in ranked.size():  # GFX-071: a great beast's body is a blocker for every label but its own
		var gn: Interactable = ranked[i]
		if gn.get("great") == true:
			own[i] = blockers.size()
			blockers.append(Rect2(gn.position - GREAT_FIGURE / 2.0, GREAT_FIGURE))
	var covers := {}
	# PERF-019: what a label must not sit on is the same for every label but its own, so the lists are built once.
	var roof_nodes: Array = []  # buildings a villager's name never sits on (WU-483)
	var roof_rects: Array[Rect2] = []
	var figure_nodes: Array = []  # people's bodies a place's name never slides onto (WU-567)
	var figure_rects: Array[Rect2] = []
	var ranked_set := {}  # PERF-025: membership by hash, not by scanning the list
	for node: Interactable in ranked:
		ranked_set[node] = true
	var roof_set := {}
	var place_nodes: Array = []  # drawn place labels a villager's name never sits on (WU-511)
	var place_rects: Array[Rect2] = []
	for other: Interactable in nodes:
		var is_p := other.is_person()
		if not is_p and ranked_set.has(other) and other.label_drawn():
			place_nodes.append(other)
			place_rects.append(other.drawn_label_rect(view))
		if other.get("npc_id") == null and other.size.x >= 40.0 and other.size.y >= 40.0 and other.get("great") != true and other.art_kind != "travel":
			roof_nodes.append(other)
			roof_set[other] = true
			roof_rects.append(Rect2(other.position - other.size / 2.0, other.size))
		if is_p and other.visible and other.get("great") != true:
			figure_nodes.append(other)
			figure_rects.append(person_figure_rect(other))
	var person_covers: Array[Rect2] = place_rects.duplicate()  # PERF-021: one list shared by every person who is not a roof themselves
	person_covers.append_array(roof_rects)
	var figure_base := person_covers.size()  # GFX-278: a person's name also clears every other person's body
	person_covers.append_array(figure_rects)
	var own_cover := {}
	for i in ranked.size():
		var me: Interactable = ranked[i]
		if me.is_person():  # WU-483, WU-511: nor on the roof of a building behind them, nor on a place's name
			if roof_set.has(me):
				var roofs: Array[Rect2] = place_rects.duplicate()
				for j in roof_nodes.size():
					if roof_nodes[j] != me:
						roofs.append(roof_rects[j])
				covers[i] = roofs
			else:
				covers[i] = person_covers
				var fi := figure_nodes.find(me)
				if fi >= 0:
					own_cover[i] = figure_base + fi
		else:  # WU-562: a place's name never slides down onto its own art when a HUD panel pushes it
			var own_covers: Array[Rect2] = []
			if me.size.x >= 40.0 and me.size.y >= 40.0 and me.get("great") != true and me.art_kind != "travel":
				own_covers.append(Rect2(me.position - me.size / 2.0, me.size))
			for j in figure_nodes.size():  # WU-567: nor onto a person's figure
				if figure_nodes[j] != me:
					own_covers.append(figure_rects[j])
			for other: Interactable in nodes:  # WU-692: nor onto another merchant's stall roof
				if other != me and other.is_stall() and other.visible:
					own_covers.append(Rect2(other.position - other.size / 2.0, other.size))
			if not own_covers.is_empty():
				covers[i] = own_covers
	var tops := {}
	for i in ranked.size():  # GFX-286: where a place's name goes when it cannot stay on screen
		var tn: Interactable = ranked[i]
		if not tn.is_person():
			tops[i] = tn.position.y - tn.size.y / 2.0
	var result := LabelLayout.resolve(rects, view, blockers, own, covers, own_cover, tops)
	for i in ranked.size():
		var node: Interactable = ranked[i]
		if not node.goal_target and (result[i].get("hidden", false) or hides_unplaced(node.is_person(), result[i]["faded"])):  # WU-715: the goal's person always keeps a plate
			node.crowd_hidden = true
			node.screen_lift = 0.0
			node.label_covered = false
			node._redraw_label()
			continue
		var lift: float = result[i]["offset"]
		var covered: bool = result[i]["faded"]
		var prev: float = was_lift[node]
		var changed: bool = lift != prev or covered != node.label_covered
		var slide: float = result[i].get("dx", 0.0)
		if slide != 0.0:  # WU-540
			node.screen_shift_x += slide
			changed = true
		node.screen_lift = lift
		node.label_covered = covered
		if changed:
			node._redraw_label()
	_final_separate(ranked, view)
	_clear_of_bodies(ranked, view, player_pos, nodes)
	_pin_person_labels(ranked, view, occupied, player_pos, nodes)
	_clear_own_faces(ranked, view, occupied, player_pos, figure_blockers, nodes)
	_fade_overlapping_plates(ranked, view)
	for node: Interactable in ranked:  # GFX-499: a place plate never drifts more than 40 px sideways off its own building
		if not node.is_person() and absf(node.screen_shift_x) > PLACE_PLATE_MAX_DRIFT:
			node.screen_shift_x = clampf(node.screen_shift_x, -PLACE_PLATE_MAX_DRIFT, PLACE_PLATE_MAX_DRIFT)
			node._redraw_label()


## WU-703: where a person's or beast's plate goes so it never sits on its owner's body or on another plate/body.
## Candidates in order: where it is, above the head, below the feet, left, right. Returns the (dx, dy) shift, or
## Vector2.INF when no spot is free (the plate is then hidden, WU-698's rule). Pure so tests can call it.
static func own_face_shift(label: Rect2, body: Rect2, blockers: Array[Rect2], view: Rect2) -> Vector2:
	var pad := PLATE_PAD * 2.0 + 1.0
	var core := Rect2(body.position + Vector2(0, 11.0), body.size - Vector2(0, 11.0))  # the face and body; a plate grazing the hat is fine
	var w := label.size.x
	var h := label.size.y
	var cands: Array[Vector2] = [Vector2.ZERO]
	var cx := body.get_center().x - label.get_center().x
	cands.append(Vector2(cx, body.position.y - 2.0 - label.end.y))  # above the head
	cands.append(Vector2(cx, body.end.y + 2.0 - label.position.y))  # below the feet
	cands.append(Vector2(body.position.x - 4.0 - w - label.position.x, body.get_center().y - label.get_center().y))  # left
	cands.append(Vector2(body.end.x + 4.0 - label.position.x, body.get_center().y - label.get_center().y))  # right
	for step: float in [0.0, h + pad]:  # a second row further out
		for c: Vector2 in cands.duplicate():
			if step == 0.0 or c == Vector2.ZERO:
				continue
			cands.append(c + Vector2(0, -step if c.y < 0.0 else step))
	for c: Vector2 in cands:
		var moved := Rect2(label.position + c, label.size)
		if not view.grow(-4.0).encloses(moved):
			continue
		var grown := moved.grow(pad / 2.0)
		if moved.intersects(core):
			continue
		var hit := false
		for o: Rect2 in blockers:
			if o.intersects(grown):
				hit = true
				break
		if not hit:
			return c
	return Vector2.INF


## WU-716: the drawn art rect of a building, stall or place (empty for small markers, great beasts and travel exits).
static func place_art_rect(node: Interactable) -> Rect2:
	if node.get("npc_id") != null or node.size.x < 40.0 or node.size.y < 40.0 or node.art_kind == "travel":
		return Rect2()
	return Rect2(node.position - node.size / 2.0, node.size)


## WU-703: the last pass over people's and beasts' plates (in rank order, so earlier plates are already placed).
## REVIEW: the player's body, seated figures (GFX-275) and great beasts (body and plate, GFX-071) stay blockers here too,
## as in the earlier passes, so this pass never moves a plate back onto them.
static func _clear_own_faces(ranked: Array, view: Rect2, occupied: Array[Rect2], player_pos: Vector2 = Vector2.ZERO, figure_blockers: Array[Rect2] = [], everyone: Array = []) -> void:
	var placed: Array[Rect2] = occupied.duplicate()
	placed.append_array(figure_blockers)
	var player_body := player_body_rect(player_pos)
	if player_body.size != Vector2.ZERO:
		placed.append(player_body)
	var bodies: Array[Rect2] = []
	for node: Interactable in ranked:
		if node.is_person() and node.visible and node.get("great") != true:
			bodies.append(person_figure_rect(node))
	var ranked_has := {}
	for node: Interactable in ranked:
		ranked_has[node] = true
	for node: Interactable in everyone:  # WU-766: a person whose plate the crowd rule hid still has a body
		if not ranked_has.has(node) and node.is_person() and node.visible and node.get("great") != true:
			bodies.append(person_figure_rect(node))
	for node: Interactable in ranked:  # places and great beasts first: they stay where they are
		if node.get("great") == true and node.visible:
			placed.append(Rect2(node.position - GREAT_FIGURE / 2.0, GREAT_FIGURE))
			if node.label_drawn():
				placed.append(node.drawn_label_rect(view))
		elif not node.is_person() and node.label_drawn():
			placed.append(node.drawn_label_rect(view))
	var arts: Array[Rect2] = []  # WU-716: building, stall and place art a plate prefers not to sit on
	for node: Interactable in ranked:
		if not node.is_person() and node.visible and node.get("great") != true:
			var ar := place_art_rect(node)
			if ar.size != Vector2.ZERO:
				arts.append(ar)
	for node: Interactable in ranked:
		if not node.is_person() or not node.label_drawn() or node.get("great") == true:
			continue
		var r := node.drawn_label_rect(view)
		var own := person_figure_rect(node)
		var blockers: Array[Rect2] = placed.duplicate()
		for b: Rect2 in bodies:
			if b != own:
				blockers.append(b)
		var shift := Vector2.INF
		if not arts.is_empty() and not node.goal_target:  # WU-716: art is a soft blocker: tried first, dropped if nothing is free
			var hard: Array[Rect2] = blockers.duplicate()
			for a: Rect2 in arts:
				if not a.has_point(own.get_center()):  # a merchant at their own stall is not pushed off it
					hard.append(a)
			shift = own_face_shift(r, own, hard, view)
		if shift == Vector2.INF:
			shift = own_face_shift(r, own, blockers, view)
		if shift == Vector2.INF and node.goal_target:  # WU-715: no free slot: place it anyway, over the least harm
			placed.append(r)
			continue
		if shift == Vector2.INF:
			node.crowd_hidden = true
			node._redraw_label()
			continue
		if shift != Vector2.ZERO:
			node.screen_lift += shift.y
			node.screen_shift_x += shift.x
			node._redraw_label()
			r = node.drawn_label_rect(view)
		placed.append(r)


## GFX-208: the band a named villager's label must stay in, relative to their body (so the name reads as theirs):
## its bottom no higher than PIN_ABOVE_HEAD over the head nor lower than PIN_BELOW_FEET under the feet, and its
## centre within PIN_SIDE px of the body. Pure so tests can call it: returns the (dx, dy) that moves `label` into the band.
const PIN_ABOVE_HEAD := 16.0
const PIN_BELOW_FEET := 20.0
const PIN_SIDE := 12.0


static func pin_shift(label: Rect2, body_x: float, feet_y: float) -> Vector2:
	var head := feet_y - FIGURE_HEIGHT
	var dy := clampf(label.end.y, head - PIN_ABOVE_HEAD, feet_y + PIN_BELOW_FEET) - label.end.y
	var dx := clampf(label.get_center().x, body_x - PIN_SIDE, body_x + PIN_SIDE) - label.get_center().x
	return Vector2(dx, dy)


## WU-595: the player's drawn body (sprite top to feet), or an empty rect when the player's position is unknown.
static func player_body_rect(player_pos: Vector2) -> Rect2:
	if player_pos == Vector2.ZERO:
		return Rect2()
	return Rect2(player_pos.x - 12.0, player_pos.y - 22.0, 24.0, 34.0)


## GFX-208: the last pass: a named villager's label that the lifts, slides and separations carried away from them
## is pulled back into `pin_shift`'s band, and a place label it now touches yields (up if the person is below it,
## else down), like GFX-206's rule.
static func _pin_person_labels(ranked: Array, view: Rect2, occupied: Array[Rect2] = [], player_pos: Vector2 = Vector2.ZERO, everyone: Array = []) -> void:
	var gap := PLATE_PAD * 2.0 + 1.0
	# PERF-024: every other label's grown rect and every body rect is built once; a pinned label only refreshes its own entry.
	var label_rects: Array = []  # Rect2 per ranked index, or null when not drawn
	var figure_rects: Array = []  # Rect2 per ranked index, or null when not a visible person
	for other: Interactable in ranked:
		label_rects.append(other.drawn_label_rect(view).grow(gap / 2.0) if other.label_drawn() else null)
		figure_rects.append(person_figure_rect(other) if other.is_person() and other.visible else null)
	var hidden_bodies: Array[Rect2] = []  # WU-766: a person whose plate the crowd rule hid still has a body
	var in_ranked := {}
	for other: Interactable in ranked:
		in_ranked[other] = true
	for other: Interactable in everyone:
		if not in_ranked.has(other) and other.is_person() and other.visible and other.get("great") != true:
			hidden_bodies.append(person_figure_rect(other))
	for ni in ranked.size():
		var node: Interactable = ranked[ni]
		if node.get("npc_id") == null or not node.label_drawn():
			continue
		var r := node.drawn_label_rect(view)
		var feet := node.position.y + node.size.y / 2.0
		var want := pin_shift(r, node.position.x, feet)
		var body := player_body_rect(player_pos)  # WU-595: a person's name never sits across the player's figure
		var on_player := body.size != Vector2.ZERO and r.grow(gap / 2.0).intersects(body)
		var on_body := on_player
		if not on_body:  # WU-766: nor across another person's body (the face may be grazed, like the test's core rule)
			for oi in ranked.size():
				if oi != ni and figure_rects[oi] != null:
					var fr: Rect2 = figure_rects[oi]
					if r.grow(gap / 2.0).intersects(Rect2(fr.position + Vector2(0, 11.0), fr.size - Vector2(0, 11.0))):
						on_body = true
						break
			for hb: Rect2 in hidden_bodies:
				if r.grow(gap / 2.0).intersects(Rect2(hb.position + Vector2(0, 11.0), hb.size - Vector2(0, 11.0))):
					on_body = true
		if want == Vector2.ZERO and not on_body:
			continue
		var obstacles: Array[Rect2] = occupied.duplicate()
		var bodies: Array[Rect2] = []  # WU-766: bodies alone, for the soft fallback
		var other_bodies: Array[Rect2] = []
		if body.size != Vector2.ZERO:
			obstacles.append(body)
			bodies.append(body)
		for oi in ranked.size():
			if oi == ni:
				continue
			if label_rects[oi] != null:
				obstacles.append(label_rects[oi])
			if figure_rects[oi] != null:
				obstacles.append(figure_rects[oi])
				bodies.append(figure_rects[oi])
				other_bodies.append(figure_rects[oi])
		obstacles.append_array(hidden_bodies)
		bodies.append_array(hidden_bodies)
		other_bodies.append_array(hidden_bodies)
		var own_body := person_figure_rect(node).grow_individual(0.0, 0.0, 0.0, -6.0)  # nor on his own body (the feet may touch)
		obstacles.append(own_body)
		bodies.append(own_body)
		# Candidate spots inside the band, nearest to the current rect first: any that touches nothing wins.
		var best := Vector2.INF
		var best_cost := INF
		var best_soft := Vector2.INF  # WU-766: touches no body, may touch plates or occupied rects
		var best_soft_cost := INF
		var dy0 := feet - FIGURE_HEIGHT - PIN_ABOVE_HEAD - r.end.y
		for dy: float in range(int(dy0), int(feet + PIN_BELOW_FEET - r.end.y) + 1, 4):
			for dx: float in [0.0, -4.0, 4.0, -8.0, 8.0, -12.0, 12.0]:
				var cx := r.get_center().x + want.x + dx
				if absf(cx - node.position.x) > PIN_SIDE + 0.01:
					continue
				var moved := Rect2(r.position + Vector2(want.x + dx, dy), r.size).grow(gap / 2.0)
				var hit := not view.grow(8.0).encloses(moved)  # WU-699: a candidate off the screen edge is no spot
				if hit:
					continue
				var cost := absf(dy - want.y) * 2.0 + absf(dx)
				if cost < best_soft_cost and not _hits_any(moved, bodies):
					best_soft_cost = cost
					best_soft = Vector2(want.x + dx, dy)
				for o in obstacles:
					if o.intersects(moved):
						hit = true
						break
				if not hit:
					if cost < best_cost:
						best_cost = cost
						best = Vector2(want.x + dx, dy)
		if best == Vector2.INF:
			best = best_soft  # WU-766: no clear spot: the cheapest one off every body (_final_separate then moves plates apart)
		if best == Vector2.INF:
			# WU-766: no spot off the bodies at all: a plate lying across a body fades rather than shows in full
			if _hits_any(r.grow(gap / 2.0), other_bodies):  # only other people's bodies fade a plate (WU-595 keeps one on the player)
				node.label_covered = true
				node._redraw_label()
			continue
		node.screen_lift += best.y
		node.screen_shift_x += best.x
		node._redraw_label()
		label_rects[ni] = node.drawn_label_rect(view).grow(gap / 2.0)


## WU-769: the very last pass: pinning and face-clearing may land a person's plate on another person's plate;
## of two overlapping shown plates the lower-priority one (not the goal's, a generated mortal before a named
## villager, else the later one) fades, so no plate lies on another plate.
static func _fade_overlapping_plates(ranked: Array, view: Rect2) -> void:
	var shown: Array = []
	for node: Interactable in ranked:
		if node.label_drawn() and not node.label_covered:
			shown.append(node)
	for i in shown.size():
		var a: Interactable = shown[i]
		if not a.is_person():
			continue
		if a.label_covered:
			continue
		var ar := a.drawn_label_rect(view).grow(PLATE_PAD)
		for j in shown.size():
			var b: Interactable = shown[j]
			if j == i or (j < i and b.is_person()):  # person pairs are visited once
				continue
			if b.label_covered or not ar.intersects(b.drawn_label_rect(view).grow(PLATE_PAD)):
				continue
			var loser: Interactable = b
			if not b.is_person():  # a person's plate yields to a place name (the goal's person excepted)
				loser = b if a.goal_target else a
			elif b.goal_target and not a.goal_target:
				loser = a
			elif a.goal_target == b.goal_target and a.get("npc_id") == null and b.get("npc_id") != null:
				loser = a
			loser.label_covered = true
			loser._redraw_label()
			if loser == a:
				break


## WU-545: after every other rule, no two shown labels overlap: a place name stays, a villager's or roamer's moves
## up/down by its height (two tries) or fades to 40% while the player is not near it.
static func _final_separate(ranked: Array, view: Rect2) -> void:
	var shown: Array = []
	for node: Interactable in ranked:
		if node.label_drawn():
			shown.append(node)
	var rects: Array[Rect2] = []
	var fixed: Array[bool] = []
	for node: Interactable in shown:
		rects.append(node.drawn_label_rect(view).grow(PLATE_PAD))  # GFX-202: the dark plate counts
		fixed.append(node.get("npc_id") != null)  # WU-587: people before places: a named villager's row stays, a place name yields
	var res := LabelLayout.separate(rects, fixed)
	for i in shown.size():
		var node: Interactable = shown[i]
		var dy: float = res[i]["dy"]
		if dy != 0.0:
			node.screen_lift += dy
			node._redraw_label()
		if res[i]["faded"]:
			node.label_covered = true
			node._redraw_label()


## WU-590: a place label never sits over a villager's or the player's body (sprite top to feet, 2 px wider each side):
## it moves up, then down, by its own height, else fades to 40% while overlapped.
static func _clear_of_bodies(ranked: Array, view: Rect2, player_pos: Vector2, everyone: Array = []) -> void:
	var bodies: Array[Rect2] = []
	for node: Interactable in (everyone if not everyone.is_empty() else ranked):  # GFX-439: a person whose own plate is hidden still has a body
		if node.is_person() and node.visible:
			bodies.append(person_figure_rect(node).grow_individual(2.0, 0.0, 2.0, 0.0))
	if player_pos != Vector2.ZERO:
		bodies.append(Rect2(player_pos.x - 12.0, player_pos.y - 22.0, 24.0, 34.0))
	if bodies.is_empty():
		return
	for node: Interactable in ranked:
		if node.get("npc_id") != null or node.is_person() or not node.label_drawn():
			continue
		var r := node.drawn_label_rect(view).grow(PLATE_PAD)
		if not _hits_any(r, bodies):
			continue
		var h := r.size.y
		var moved := false
		for dy: float in [-h, h]:
			var cand := Rect2(r.position + Vector2(0, dy), r.size)
			if view.encloses(cand) and not _hits_any(cand, bodies):
				node.screen_lift += dy
				node._redraw_label()
				moved = true
				break
		if not moved:
			node.label_covered = true
			node._redraw_label()


static func _hits_any(r: Rect2, rects: Array[Rect2]) -> bool:
	for o in rects:
		if o.intersects(r):
			return true
	return false


## GFX-073: whether a label's anchor is off screen or under a HUD panel (its label is then not drawn).
static func anchor_hidden(anchor: Vector2, view: Rect2, occupied: Array[Rect2]) -> bool:
	if not view.has_point(anchor):
		return true
	for o in occupied:
		if o.has_point(anchor):
			return true
	return false


## GFX-073: the sideways slide (at most the rect's own width, either way) that gets `rect` inside `view`
## and off every `occupied` rect; 0 when it already is, or when no slide helps.
static func slide_clear(rect: Rect2, view: Rect2, occupied: Array[Rect2]) -> float:
	var hits := false
	for o in occupied:
		if o.intersects(rect):
			hits = true
	if not hits:
		return 0.0
	var step := 8.0
	var k := 1
	while step * k <= rect.size.x:
		for dir in [-1.0, 1.0]:
			var moved := Rect2(rect.position + Vector2(dir * step * k, 0), rect.size)
			if not view.encloses(moved):
				continue
			var clear := true
			for o in occupied:
				if o.intersects(moved):
					clear = false
			if clear:
				return dir * step * k
		k += 1
	return 0.0


## Shifts labels sideways so none sticks out past `bounds` (WU-160).
static func clamp_labels(nodes: Array, bounds: Rect2, margin: float = 6.0) -> void:
	for node: Interactable in nodes:
		var rect := node.label_rect()
		var over := rect.end.x - (bounds.end.x - margin)
		if over > 0.0:
			node.label_offset.x -= over
		var under := (bounds.position.x + margin) - rect.position.x
		if under > 0.0:
			node.label_offset.x += under


## WU-698: a person's plate that found no free spot is not drawn (a half-faded name across the road reads as a bug).
static func hides_unplaced(is_person: bool, faded: bool) -> bool:
	return is_person and faded


## Left edge for a label of `width` so it stays inside [view_left, view_right] (WU-269); WU-694: 8 px margin so the name plate never touches the screen edge.
## WU-696: `pad_left` / `pad_right` are what the plate draws beyond the text (mark, pips, marker), so the whole plate stays inside.
static func clamp_label_left(left: float, width: float, view_left: float, view_right: float, margin: float = 8.0, pad_left: float = 0.0, pad_right: float = 0.0) -> float:
	var lo := view_left + margin + pad_left
	var hi := view_right - margin - pad_right - width
	if hi < lo:
		return lo
	return clampf(left, lo, hi)


## The visible area in this node's local coordinates.
func _view_rect_local() -> Rect2:
	var to_local := get_global_transform().affine_inverse() * get_canvas_transform().affine_inverse()
	return to_local * get_viewport_rect()


## Called by the world when the camera moved: redraws the label if it is near a screen edge (WU-269).
func camera_moved() -> void:
	if _label_near_edge():
		_redraw_label()


## True when the label is within one label width of a screen edge (cheap redraw test).
func _label_near_edge() -> bool:
	var w := label_text_size(label_text()).x
	var view := _view_rect_local()
	return label_offset.x - w / 2.0 < view.position.x + w or label_offset.x + w / 2.0 > view.end.x - w


## Sprite keys tried in order for this node's art (GFX-006); subclasses prepend more specific ones.
## GFX-340: region and season variants first (`art_kind` already carries a secret realm's or gather site's look).
func sprite_keys() -> PackedStringArray:
	var keys := PackedStringArray()
	if art_kind == "travel" and size.x < size.y and size.y >= PixelPlace.TALL_GATE_MIN_H:
		return keys  # GFX-490: a tall side-on gate draws as the paifang, not the small pack sign
	var bases: Array[String] = []
	if art_look != "":
		bases.append("place_%s_%s" % [art_kind, art_look])
	bases.append("place_" + art_kind)
	for base in bases:
		if region_id != "":
			if season != "":
				keys.append("%s_%s_%s" % [base, region_id, season.to_lower()])
			keys.append("%s_%s" % [base, region_id])
		keys.append(base)
	return keys


## Subclasses draw their own generated art here when no sprite is mapped; false falls back to PlaceArt.
func draw_generated_art() -> bool:
	return false


## Whether the place's art shows its live state (e.g. an open secret realm).
func art_active() -> bool:
	return false


## GFX-289: subclasses draw live effects over the art here (e.g. the open rift's motes).
func _draw_art_overlay() -> void:
	pass


## GFX-363: subclasses draw ground under the sprite here (e.g. the moss carpet).
func _draw_art_underlay() -> void:
	pass


func _draw() -> void:
	if anchor_id != "":
		# Artifact anchor places sit on worn earth (GFX-137: a ragged fill; the thin gold ring shows only while highlighted).
		var worn := Rect2(Vector2(-size.x * 0.6, size.y * 0.05), Vector2(size.x * 1.2, size.y * 0.6))
		var outline := Scenery.ragged_outline(worn, hash(anchor_id), minf(worn.size.x, worn.size.y) * 0.45, 5.0)
		draw_colored_polygon(outline, Color(0.42, 0.34, 0.22, 0.32))
		if highlighted:
			var ring := outline.duplicate()
			ring.append(ring[0])
			draw_polyline(ring, Color(UIStyle.ACCENT.r, UIStyle.ACCENT.g, UIStyle.ACCENT.b, 0.7), 1.0)
	_draw_art_underlay()
	var art := Sprites.first(sprite_keys())
	if art != null:
		var tex_size := art.get_size()
		var k := maxi(1, int(minf(size.x / tex_size.x, size.y / tex_size.y)))
		if art_kind == "meditation" or art_kind == "secret_realm_seal":  # GFX-349/349c: never outgrow the village decor's pixel scale
			k = mini(k, Sprites.scale())
		draw_texture_rect(art, Rect2(-tex_size * k / 2.0, tex_size * k), false)
	elif not draw_generated_art() and not PlaceArt.draw_tree_group(self, art_kind, size, region_id, season, hash(display_name)):
		PlaceArt.draw(self, art_kind, size, color, art_active(), display_name, building_style, winter)
	if end_piece == "boardwalk":
		PlaceArt.draw_boardwalk(self, size)
	elif end_piece == "fishing_post":
		PlaceArt.draw_fishing_post(self, size)
	_draw_art_overlay()
	if art_kind == "family_home" or (art_kind == "abode" and has_method("is_owned") and call("is_owned")):
		_draw_trophies()  # WU-494
	if highlighted:
		var glow := 0.5 + 0.5 * sin(_pulse_time * 5.0)
		var ring := Rect2(-size / 2.0, size).grow(6.0 + 2.0 * glow)
		var ring_tex := Sprites.texture("highlight")
		if ring_tex != null:
			Sprites.draw_nine_patch(self, ring_tex, ring, float(Sprites.scale() * 4), Color(1, 1, 1, 0.45 + 0.4 * glow))
		else:
			for br in bracket_rects(ring.grow(-2.0 * glow)):  # GFX-101: four gold corner brackets, not a selection box
				draw_rect(br, UIStyle.ACCENT)
	if anchor_id != "":
		_draw_anchor_marker()


## WU-494: the hung trophies as plaques on the front wall of the player's home.
func _draw_trophies() -> void:
	if not GameState.has_session() or GameState.player.hung_trophies.is_empty():
		return
	if Trophies.home_region(GameState.player, GameState.npcs, GameState.data) != GameState.current_region:
		return
	TrophyPlaques.draw(self, size, TrophyPlaques.kinds_for(GameState.player.hung_trophies, GameState.data.items))


## Asks the label layer to redraw.
func _redraw_label() -> void:
	if _label_node != null:
		_label_node.queue_redraw()


## Draws the name label on the label layer (WU-278). Plate rule (WU-549): every label gets the soft plate.
## WU-581: subclasses draw small markers after the name; `at` is the baseline just right of the name plate.
func _draw_label_extras(_at: Vector2, _fade: float) -> void:
	pass


## WU-696: how far the drawn plate reaches left / right of the name text (plate padding, mark, pips, marker).
func plate_pad_left() -> float:
	var mw := name_mark_width()
	return PLATE_PAD + (mw + 2.0 if mw > 0.0 else 0.0)


func plate_pad_right() -> float:
	return maxf(PLATE_PAD, strip_extras_width())


## GFX-238: width (px) of a mark drawn before the name inside the plate (0 = none).
func name_mark_width() -> float:
	return 0.0


## GFX-238: draws that mark with its left edge at `at.x`, vertically centred on `at.y`.
func _draw_name_mark(_at: Vector2, _fade: float) -> void:
	pass


## WU-583: width (px) of the strip after the name plate (pips, marker); 0 = none. spread_labels counts it.
func strip_extras_width() -> float:
	return 0.0


## WU-583: true when the gold "!" badge is drawn in the strip after the name instead of above it.
func badge_in_strip() -> bool:
	return false


func _draw_label() -> void:
	var font := ThemeDB.fallback_font
	var text := label_text()
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FONT_SIZE).x
	var left := -text_width / 2.0 + label_offset.x
	if is_inside_tree():
		var view := _view_rect_local()
		left = clamp_label_left(left + screen_shift_x, text_width, view.position.x, view.end.x, 8.0, plate_pad_left(), plate_pad_right())
	else:
		left += screen_shift_x
	if label_offscreen:
		return
	if shows_badge() and not badge_in_strip():
		# A gold badge with a dark "!" above the label.
		var center := Vector2(left + text_width / 2.0, label_base_y() + label_offset.y + screen_lift - LABEL_FONT_SIZE - 10.0)
		_label_node.draw_circle(center, 10.0, UIStyle.ACCENT)
		_label_node.draw_arc(center, 10.0, 0.0, TAU, 24, Color(0.1, 0.08, 0.04), 1.5)
		var mw := font.get_string_size("!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		_label_node.draw_string(font, center + Vector2(-mw / 2.0, 6.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.1, 0.08, 0.04))
	if not label_visible(highlighted) or crowd_hidden or labels_suppressed or labels_dimmed or _repeats_arrival_title():
		return
	var fade := minf(label_fade, PLACE_FAR_ALPHA) if label_covered else label_fade
	if fade <= 0.0:
		return
	var at := Vector2(left, label_base_y() + label_offset.y + screen_lift)
	var paint := label_paint(fade, label_color())
	# WU-549: one rule everywhere: every name gets the soft dark plate, whatever the ground.
	var h := font.get_height(LABEL_FONT_SIZE)
	var plate := Rect2(Vector2(left, at.y - h * 0.8), Vector2(text_width, h)).grow(PLATE_PAD)
	var mark_w := name_mark_width()
	if mark_w > 0.0:
		plate = plate.grow_individual(mark_w + 2.0, 0.0, 0.0, 0.0)
	_label_node.draw_rect(plate, Color(0.05, 0.05, 0.07, plate_alpha(fade, winter, on_water)))
	# A dark outline first so the name reads on any ground (GFX-015, GFX-052).
	_label_node.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FONT_SIZE, 4, paint["outline"])
	_label_node.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_FONT_SIZE, paint["fill"])
	if mark_w > 0.0:
		_draw_name_mark(Vector2(left - PLATE_PAD - mark_w - 1.0, at.y - h * 0.3), fade)
	_draw_label_extras(Vector2(left + text_width + PLATE_PAD + 3.0, at.y), fade)


## GFX-295: the dark plate behind a name keeps most of its strength when the label is dimmed (never below 60%),
## so a far name stays readable on pale snow.
## GFX-301: on snowy ground the plate is stronger (0.58), since grey text on pale grey was hard to read.
static func plate_alpha(fade: float, snowy: bool = false, on_water: bool = false) -> float:
	if fade <= 0.0:
		return 0.0
	# GFX-533: on snow a far plate keeps 90% of its strength (grey name on a pale plate was unreadable).
	return (0.8 if on_water else 0.58 if snowy else 0.4) * lerpf(0.9 if snowy else 0.6, 1.0, clampf(fade, 0.0, 1.0))


## Fill and outline colours of a name label at `fade` (0..1): a far label's fill moves toward a muted tone
## but stays opaque, the outline never fades, only fade 0 hides it (GFX-052).
static func label_paint(fade: float, base: Color) -> Dictionary:
	if fade <= 0.0:
		return {"fill": Color(base, 0.0), "outline": Color(0, 0, 0, 0.0)}
	var muted := Color(0.78, 0.78, 0.74)
	var f := clampf(fade, 0.0, 1.0)
	var fill := muted.lerp(base, f)
	fill.a = maxf(0.85, base.a * f)
	return {"fill": fill, "outline": Color(0, 0, 0, 0.85)}


## GFX-307: where the anchor diamond sits relative to the place centre: the top-right corner of a small place, but
## never more than 44 px right or 34 px up, so a big place's marker stays beside its art instead of in empty ground.
static func anchor_marker_offset(place_size: Vector2) -> Vector2:
	return Vector2(minf(place_size.x / 2.0 - 2.0, 44.0), -minf(place_size.y / 2.0 - 2.0, 34.0))


## A small diamond in the top-right corner of artifact anchor places: hollow
## when unbound, filled when bound, ringed when it is the respawn point.
func _draw_anchor_marker() -> void:
	var anchors: Array = GameState.player.anchors if GameState.player != null else []
	var center := anchor_marker_offset(size)
	var r := 8.0
	var points := PackedVector2Array([center + Vector2(0, -r), center + Vector2(r, 0), center + Vector2(0, r), center + Vector2(-r, 0), center + Vector2(0, -r)])
	var gold := UIStyle.ACCENT
	if anchors.has(anchor_id):
		draw_colored_polygon(points.slice(0, 4), gold)
		if anchors[-1] == anchor_id:
			draw_arc(center, r + 4.0, 0.0, TAU, 24, gold, 2.0)
	else:
		draw_polyline(points, gold.darkened(0.3), 2.0)
