class_name SecretRealmEntrance
extends Interactable
## The entrance to the region's secret realms (W-005b, data/secret_realms.json).
## Lists each realm whose entrance is in the current region with its status and,
## while it is open, a "Delve into floor N" entry (GameState.enter_secret_realm).


## The rift glows while any realm here is open (W-005e).
func art_active() -> bool:
	return GameState.data != null and SecretRealms.open_in_region(GameState.data, GameState.current_region, GameClock.total_days)


## GFX-289: the label says how long the rift stays open, or how soon it opens for this player.
func label_text() -> String:
	if GameState.data == null:
		return display_name
	return display_name + SecretRealms.label_suffix(GameState.player, GameState.data, GameState.current_region, GameClock.total_days)


func _ready() -> void:
	super._ready()
	if art_kind == "secret_realm_gate":  # GFX-397: the pillar feet block the player; the gap between them stays open
		var body := StaticBody2D.new()
		for r in PlaceArt.sunken_gate_pillars(size):
			var shape := CollisionShape2D.new()
			var box := RectangleShape2D.new()
			box.size = Vector2(r.size.x * 0.6, 10.0)
			shape.shape = box
			shape.position = r.position - size / 2.0 + Vector2(r.size.x * 0.5, r.size.y - 5.0)
			body.add_child(shape)
		add_child(body)
	set_process(true)  # GFX-289: the open rift's motes and pulse keep moving (see _process)


func _process(delta: float) -> void:
	_pulse_time += delta
	if art_active() and not MotionFx.reduced():
		queue_redraw()
	_redraw_label()


## GFX-289: an open rift is a standing tear of light with motes drifting up (static pose when motion is reduced).
func _draw_art_overlay() -> void:
	if not art_active():
		return
	var look := PixelPlace.realm_look(art_kind)
	PlaceArt.draw_open_rift(self, size, color, 0.0 if MotionFx.reduced() else _pulse_time, look if look != "" else "rift")


## GFX-349b: the rift sits in a ring of pack stones; the shimmering glow is at most half the place (false: procedural art).
func sprite_keys() -> PackedStringArray:
	return PackedStringArray() if art_kind in ["secret_realm_pavilion", "secret_realm_gate"] else super()


func draw_generated_art() -> bool:
	if art_kind == "secret_realm_pavilion":  # GFX-376: a roofed pavilion, not the pack's oven-like arch
		RidgeArt.pavilion(self, size / 2.0, color)
		return true
	if art_kind == "secret_realm_gate":  # GFX-387b: a wide half-sunk ruin, not a door-sized arch
		draw_set_transform(-size / 2.0)  # WU-777: the gate art is written in top-left space; this node draws centred
		PlaceArt.sunken_gate(self, size, winter)
		draw_set_transform(Vector2.ZERO)
		return true
	if art_kind != "secret_realm":
		return false
	var ring := PlaceArt.stone_ring_rects(size, region_id, season, hash(display_name))
	if ring.is_empty():
		return false
	var tex := Sprites.for_place("decor_stone", region_id, season)
	PlaceArt.draw(self, "secret_realm", size * 0.5, color, art_active(), display_name, building_style, winter)
	for m in ring:
		PlaceArt.contact_shadow(self, Vector2(m.get_center().x, m.end.y), m.size.x)
		draw_texture_rect(tex, m, false)
	return true


func get_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var c := GameState.player
	var data := GameState.data
	var today: int = GameClock.total_days
	for realm_id in SecretRealms.in_region(data, GameState.current_region):
		var def := SecretRealms.realm(data, realm_id)
		options.append({"label": "%s: %s" % [def["name"], SecretRealms.status_text(c, data, realm_id, today)], "action": func(): pass, "disabled": true, "reason": "The gate only parts while its window is open."})
		if not SecretRealms.is_open(def, today):
			continue
		var floor_def := SecretRealms.next_floor(c, def, today)
		if floor_def.is_empty():
			continue
		options.append(delve_option(c, data, realm_id, today))
	if options.is_empty():
		options.append({"label": "The air ripples, but no realm answers.", "action": func(): pass, "disabled": true, "reason": "Come back when a realm is due to open."})
	return options


## The "Delve into floor N" entry for an open realm with floors left.
static func delve_option(c: CharacterData, data: GameData, realm_id: String, today: int) -> Dictionary:
	var def := SecretRealms.realm(data, realm_id)
	var floor_def := SecretRealms.next_floor(c, def, today)
	var floor_count: int = (def.get("floors", []) as Array).size()
	var notes: PackedStringArray = [Calendar.format_duration(int(floor_def.get("days", 1)))]
	var guardian := String(floor_def.get("guardian", ""))
	if guardian != "" and data.enemies.has(guardian):
		var enemy: Dictionary = data.enemies[guardian]
		notes.append("guardian: %s, %s" % [enemy.get("name", guardian), UIStyle.fight_label(c, data, enemy)])
	var cost := SecretRealms.entry_cost(c, def, today)
	if cost > 0:
		notes.append("entry %d spirit stones" % cost)
	var label := "Delve into floor %d/%d, %s (%s)" % [SecretRealms.floors_cleared(c, def, today) + 1, floor_count, floor_def.get("name", ""), ", ".join(notes)]
	var reason := SecretRealms.check_enter(c, data, realm_id, GameState.current_region, today)
	return {"label": label, "action": GameState.enter_secret_realm.bind(realm_id), "disabled": reason != "", "reason": reason, "keep_open": true}
