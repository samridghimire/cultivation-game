extends SceneTree
## WU-826: a new game's first half hour, shot by shot (title, creation, arrival, headman, chore, meditation,
## breakthrough window, Next steps, map, road happening, Azure Peak arrival, sect trial). Each moment is staged
## through the real GameState actions on one fresh default character; PNGs go to user://screenshots/walkthrough/.
## xvfb-run -a -s "-screen 0 1280x800x24" tools/godot.sh --path . --rendering-driver opengl3 --fixed-fps 60 \
##     --resolution 1280x800 -s res://tests/sim/screenshot_walkthrough.gd

const OUT_DIR := "user://screenshots/walkthrough"
const SETTLE := 14

var world: Node = null
var hud: CanvasLayer = null
var holder: Node = null
var shots: Array[Dictionary] = []  # {name, open: Callable, close: Callable}
var index := 0
var frames := 0
var opened := false
var started := false


func _initialize() -> void:
	pass


func _process(_d: float) -> bool:
	if not started:
		RenderingServer.render_loop_enabled = false
		started = true
		_build()
		return false
	if index >= shots.size():
		RenderingServer.render_loop_enabled = true
		frames += 1
		if frames > 3:
			if world != null:
				root.remove_child(world)
				world.queue_free()
				world = null
			GroundCache.flush()
			return true
		return false
	var shot: Dictionary = shots[index]
	if not opened:
		(shot["open"] as Callable).call()
		if hud != null:
			hud.call("_update_modal")
		opened = true
		frames = 0
		return false
	frames += 1
	RenderingServer.render_loop_enabled = frames >= int(shot.get("settle", SETTLE)) - 5
	if frames >= int(shot.get("settle", SETTLE)):
		DirAccess.make_dir_recursive_absolute(OUT_DIR)
		var file := "%s/%02d_%s.png" % [OUT_DIR, index + 1, shot["name"]]
		root.get_viewport().get_texture().get_image().save_png(file)
		RenderingServer.render_loop_enabled = false
		print("saved ", ProjectSettings.globalize_path(file))
		(shot["close"] as Callable).call()
		opened = false
		index += 1
	return false


func _find_person(display_name: String) -> Node:
	for node in world.find_children("*", "Interactable", true, false):
		if str(node.get("display_name")) == display_name:
			return node
	return null


func _end_talk(gs: Node) -> void:
	var guard := 0
	while gs.in_dialogue() and guard < 40:
		gs.choose_dialogue(0)
		guard += 1
	if hud != null:
		hud.get("_dialogue").close()


func _build_world(gs: Node) -> void:
	if world != null:
		root.remove_child(world)
		world.free()
	world = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	hud = world.get_node("HUD")


func _build() -> void:
	root.get_node("Settings").set("persist", false)
	var gs: Node = root.get_node("GameState")
	holder = Node.new()
	root.add_child(holder)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	gs.rng.seed = 5
	var c := CharacterFactory.create("Lin Ren", gs.data, rng, "male")
	shots.append({"name": "title", "open": func() -> void:
		holder.add_child(load("res://src/ui/main_menu.tscn").instantiate()), "close": func() -> void:
		holder.get_child(0).queue_free()})
	shots.append({"name": "creation", "open": func() -> void:
		holder.add_child(load("res://src/ui/character_creation.tscn").instantiate()), "close": func() -> void:
		holder.get_child(0).queue_free()})
	shots.append({"name": "qingshi_arrival", "open": func() -> void:
		gs.start_session(c)
		gs.arrival_banner_pending = true
		_build_world(gs), "close": func() -> void: pass})
	shots[-1]["settle"] = 40
	shots.append({"name": "headman_menu", "open": func() -> void:
		_end_talk(gs)
		hud.get("_banner").visible = false
		var zhou := _find_person("Headman Zhou")
		assert(zhou != null, "no Headman Zhou in Qingshi")
		hud.get("_choice_menu").open_for(zhou), "close": func() -> void: hud.get("_choice_menu").close()})
	shots.append({"name": "chore_result", "open": func() -> void:
		hud.get("_choice_menu").close()
		hud.get("_banner").visible = false
		gs.perform_deed("chore_widow_roof"), "close": func() -> void:
		hud.get("_time_skip").close(), "settle": 50})
	shots.append({"name": "first_meditation", "open": func() -> void:
		hud.get("_banner").visible = false
		gs.cultivate(10, 1.0), "close": func() -> void:
		hud.get("_time_skip").close(), "settle": 50})
	shots.append({"name": "breakthrough_window", "open": func() -> void:
		hud.get("_banner").visible = false
		var realm: RealmDef = gs.data.realms[gs.player.realm_index]
		gs.player.stage = realm.stage_count() - 1
		gs.player.qi = realm.qi_required(gs.player.stage)
		hud.get("_breakthrough").open(), "close": func() -> void:
		hud.get("_breakthrough").close()})
	shots.append({"name": "next_steps", "open": func() -> void:
		hud.get("_banner").visible = false
		hud.get("_screens")["toggle_journal"].open(), "close": func() -> void:
		hud.get("_screens")["toggle_journal"].close()})
	shots.append({"name": "map", "open": func() -> void:
		hud.get("_banner").visible = false
		hud.get("_screens")["toggle_map"].open(), "close": func() -> void:
		hud.get("_screens")["toggle_map"].close()})
	shots.append({"name": "road_happening", "open": func() -> void:
		hud.get("_banner").visible = false
		gs.pending_encounter = "road_overturned_cart"
		hud.get("_encounter").open(), "close": func() -> void:
		hud.get("_encounter").close()})
	shots.append({"name": "azure_peak_arrival", "open": func() -> void:
		c.alignment = 0
		c.realm_index = maxi(c.realm_index, 1)
		gs.current_region = "azure_peak"
		gs.arrival_banner_pending = true
		_build_world(gs), "close": func() -> void: pass})
	shots[-1]["settle"] = 40
	shots.append({"name": "sect_trial", "open": func() -> void:
		gs.join_sect("azure_cloud_sect")
		(hud.get("_pending_moments") as Array).clear()
		hud.get("_sect_card").close()
		c.sect["reported"] = true
		c.realm_index = 2
		c.stage = 3
		c.sect["rank"] = 1  # an inner disciple: the next rank is won by the promotion trial, not the contest
		hud.get("_time_skip").close()
		var banner: Control = hud.get("_banner")
		while banner.queued_count() > 0:
			banner.finish_current()
		banner.finish_current()
		banner.visible = false
		hud.get("_sect_card").close()
		print("trial check: '", Sects.check_promotion(c, gs.data), "'")
		Sects.add_contribution(c, gs.data, int((gs.data.sects["azure_cloud_sect"] as SectDef).ranks[2].get("contribution", 0)))
		gs.offer_promotion_trial(), "settle": 30, "close": func() -> void: hud.get("_trial_card").close()})
