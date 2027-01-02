class_name LabelFade
extends RefCounted
## WU-508: pure rules for fading name labels that would cover the player or sit under the [E] chip.

const OVER_PLAYER_ALPHA := 0.35
## The player's body box (32x48) around its position, in world coordinates.
const PLAYER_BODY := Vector2(32.0, 48.0)


static func player_rect(player_pos: Vector2) -> Rect2:
	return Rect2(player_pos - PLAYER_BODY / 2.0, PLAYER_BODY)


## 0.35 when the label rect overlaps the player's body rect, else 1.
static func alpha_for(label_rect: Rect2, player_rect_: Rect2) -> float:
	return OVER_PLAYER_ALPHA if label_rect.intersects(player_rect_) else 1.0


## Whether a place label must hide because the [E] chip (same coordinates) meets it.
static func hidden_by_chip(label_rect: Rect2, chip_rect: Rect2) -> bool:
	return chip_rect.size != Vector2.ZERO and label_rect.intersects(chip_rect)


## WU-597: a walking or standing person's name under the [E] chip fades to 35% (place labels hide, see above).
static func chip_alpha(label_rect: Rect2, chip_rect: Rect2) -> float:
	return OVER_PLAYER_ALPHA if hidden_by_chip(label_rect, chip_rect) else 1.0


## WU-755: a label that still overlaps a HUD panel (no free spot found) fades to 35% instead of drawing under it.
## WU-801: a place plate (`hide_place`) under a panel hides outright, since half-covered it reads as clutter.
static func panel_alpha(label_rect: Rect2, panels: Array[Rect2], hide_place: bool = false) -> float:
	for r: Rect2 in panels:
		if r.size != Vector2.ZERO and label_rect.intersects(r):
			return 0.0 if hide_place else OVER_PLAYER_ALPHA
	return 1.0


## WU-529: alphas for a set of labels. A label clear of the player's body stays 1; of those over the body only the
## one whose owner is nearest the player shows (faded), the rest hide until they clear.
static func keep_nearest(rects: Array[Rect2], owner_pos: Array[Vector2], player_pos: Vector2) -> Array[float]:
	var body := player_rect(player_pos)
	var out: Array[float] = []
	var best := -1
	for i in rects.size():
		if rects[i].intersects(body) and (best < 0 or owner_pos[i].distance_to(player_pos) < owner_pos[best].distance_to(player_pos)):
			best = i
	for i in rects.size():
		if not rects[i].intersects(body):
			out.append(1.0)
		else:
			out.append(OVER_PLAYER_ALPHA if i == best else 0.0)
	return out


## WU-529: a walking NPC's label yields (35%) when it crosses a place label.
static func npc_alpha(npc_rect: Rect2, place_rects: Array[Rect2]) -> float:
	for p: Rect2 in place_rects:
		if npc_rect.intersects(p):
			return OVER_PLAYER_ALPHA
	return 1.0


## WU-631: a place label under a greeting bubble (or any cover rect) dims to 35% so the bubble reads cleanly.
static func covered_alpha(label_rect: Rect2, cover_rects: Array[Rect2]) -> float:
	for c: Rect2 in cover_rects:
		if c.size != Vector2.ZERO and label_rect.intersects(c):
			return OVER_PLAYER_ALPHA
	return 1.0


## WU-631: the world-space rect of a greeting bubble parented to a node (empty when none shows).
## WU-806: the argument is untyped so a freed bubble reaches the validity check instead of failing the call.
static func bubble_rect(bubble) -> Rect2:
	if bubble == null or not is_instance_valid(bubble) or not bubble.is_inside_tree():
		return Rect2()
	var parent := bubble.get_parent() as Node2D
	if parent == null:
		return Rect2()
	return Rect2(parent.position + bubble.position, bubble.size)


## WU-640: a name label yields to a place label only while the player is not close to its owner.
const NEAR_NPC := 48.0


static func near_owner(owner_pos: Vector2, player_pos: Vector2) -> bool:
	return owner_pos.distance_to(player_pos) <= NEAR_NPC


## WU-748: of the near people only one plate shows the realm suffix: the interact target (an index into
## `positions`, or -1 for none), else the nearest to the player. -1 when nobody is near.
static func full_title_index(positions: Array[Vector2], player_pos: Vector2, target_index: int) -> int:
	if target_index >= 0 and target_index < positions.size():
		return target_index
	var best := -1
	for i in positions.size():
		if best < 0 or positions[i].distance_to(player_pos) < positions[best].distance_to(player_pos):
			best = i
	return best


## WU-799: how far (px, + is down) a name plate `r` must move to clear every rect in `blockers`: tries up by one
## plate height, up by two, then down by one and two (never more than `max_offset` = 2 plate heights, capped at 40 px).
## 0.0 when it already clears them (or no offset clears them: the plate then stays put).
static func nudge_clear(r: Rect2, blockers: Array[Rect2], max_offset: float = 40.0) -> float:
	if not _hits_any(r, blockers):
		return 0.0
	var step := maxf(r.size.y, 1.0)
	for k: float in [-1.0, -2.0, 1.0, 2.0]:
		var dy := minf(absf(k) * step, max_offset) * signf(k)
		if not _hits_any(Rect2(r.position + Vector2(0, dy), r.size), blockers):
			return dy
	return 0.0


## WU-803: when no vertical nudge clears the blockers (a plate beside a wide stall), how far (px, + is right) it must slide
## sideways: tries 40 px steps left and right up to `max_dx`. 0.0 when it already clears them or nothing clears them.
static func nudge_clear_x(r: Rect2, blockers: Array[Rect2], max_dx: float = 200.0) -> float:
	if not _hits_any(r, blockers):
		return 0.0
	var k := 1.0
	while k * 40.0 <= max_dx:
		for sgn: float in [-1.0, 1.0]:
			var dx := k * 40.0 * sgn
			if not _hits_any(Rect2(r.position + Vector2(dx, 0), r.size), blockers):
				return dx
		k += 1.0
	return 0.0


## WU-819: how far (px, + is right) a plate must slide to sit inside `view` with `margin` to spare.
## 0.0 when it is already inside or wider than the view.
static func shift_inside(r: Rect2, view: Rect2, margin: float = 4.0) -> float:
	if r.size.x + 2.0 * margin > view.size.x:
		return 0.0
	if r.position.x < view.position.x + margin:
		return view.position.x + margin - r.position.x
	if r.end.x > view.end.x - margin:
		return view.end.x - margin - r.end.x
	return 0.0


## WU-821: the smallest sideways slide (px, + is right) that takes `r` clear of every rect in `panels`; 0.0 when it is
## already clear. Used when the full nudge found no free spot, so a plate never ends half under an opaque HUD card.
static func shift_clear_x(r: Rect2, panels: Array[Rect2]) -> float:
	var best := 0.0
	var found := false
	for p: Rect2 in panels:
		if p.size == Vector2.ZERO or not r.intersects(p):
			continue
		for dx: float in [p.position.x - r.end.x, p.end.x - r.position.x]:
			if not found or absf(dx) < absf(best):
				best = dx
				found = true
	if not found:
		return 0.0
	var moved := Rect2(r.position + Vector2(best, 0), r.size)
	return best if not _hits_any(moved, panels) else 0.0


## WU-821: share of `r`'s area that lies over the rects in `areas` (0..1; overlaps between areas are not merged).
static func covered_share(r: Rect2, areas: Array[Rect2]) -> float:
	if r.get_area() <= 0.0:
		return 0.0
	var sum := 0.0
	for a: Rect2 in areas:
		sum += r.intersection(a).get_area()
	return minf(sum / r.get_area(), 1.0)


static func _hits_any(r: Rect2, blockers: Array[Rect2]) -> bool:
	for b: Rect2 in blockers:
		if b.size != Vector2.ZERO and r.intersects(b):
			return true
	return false


## WU-799: the door of a building place (bottom-centre of its rect, world coordinates): a name plate keeps off it.
static func door_rect(center: Vector2, size: Vector2) -> Rect2:
	return Rect2(center + Vector2(-18.0, size.y / 2.0 - 26.0), Vector2(36.0, 30.0))


## GFX-499: a merchant stall's drawn art (counter and awning stand taller than its place rect), world coordinates.
static func stall_rect(center: Vector2, size: Vector2) -> Rect2:
	return Rect2(center - size / 2.0 - Vector2(0, 24.0), size + Vector2(0, 24.0))


## WU-804: a house's drawn art (roof and walls, the landmark sprite fills the place rect, plus the chimney and eaves),
## world coordinates: a name plate keeps off it, not only off the door.
static func building_rect(center: Vector2, size: Vector2) -> Rect2:
	return Rect2(center - size / 2.0 - Vector2(0, 12.0), size + Vector2(0, 18.0))


## GFX-562: final plate layout. `rects` are the shown plates in draw order (people after places); `priority` ranks each
## (higher is kept: people over places); `pinned[i]` plates (the nearest interactable, exits) never move or hide.
## A plate that overlaps an already placed one moves up in 4 px steps (at most 3), else the lower-priority one hides.
## Returns {"dy": Array[float], "hidden": Array[bool]} in the input order.
static func separate_plates(rects: Array[Rect2], priority: Array[int], pinned: Array[bool]) -> Dictionary:
	var n := rects.size()
	var dy: Array[float] = []
	var hidden: Array[bool] = []
	dy.resize(n)
	hidden.resize(n)
	for i in n:
		dy[i] = 0.0
		hidden[i] = false
	# Placed in order of importance: pinned first, then higher priority, then draw order.
	var order: Array[int] = []
	for i in n:
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool:
		if pinned[a] != pinned[b]:
			return pinned[a]
		if priority[a] != priority[b]:
			return priority[a] > priority[b]
		return a < b)
	var placed: Array[Rect2] = []
	for i: int in order:
		var r := rects[i]
		if pinned[i]:
			placed.append(r)
			continue
		var done := false
		for step in 4:  # 0 = in place, then up 4, 8, 12 px
			var moved := Rect2(r.position + Vector2(0.0, -4.0 * float(step)), r.size)
			if not _hits_any(moved, placed):
				dy[i] = -4.0 * float(step)
				placed.append(moved)
				done = true
				break
		if not done:
			hidden[i] = true
	return {"dy": dy, "hidden": hidden}


## GFX-577: which plates stay shown: every pinned one, plus the `max_unpinned` nearest of the rest.
static func crowd_keep(dists: Array[float], pinned: Array[bool], max_unpinned: int) -> Array[bool]:
	var out: Array[bool] = []
	var order: Array[int] = []
	for i in dists.size():
		out.append(pinned[i])
		if not pinned[i]:
			order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool: return dists[a] < dists[b])
	for k in mini(max_unpinned, order.size()):
		out[order[k]] = true
	return out
