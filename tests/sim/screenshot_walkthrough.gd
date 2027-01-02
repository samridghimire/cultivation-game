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
	if frames == 3 and shot.has("mid"):  # WU-835: a step that needs the opened screen to have been laid out
		(shot["mid"] as Callable).call()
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


## WU-835: stops the report's timer and steps it to the first line where a blow lands, then freezes the stage mid-slash.
var collapsed_args: Array = []  # QA-328: show_fight arguments of a summarised fight, set by _freeze_first_strike


func _freeze_first_strike() -> void:
	var report: Control = hud.get("_combat_report")
	(report.get("_timer") as Timer).stop()
	var trace: Array = report.get("_trace")
	var stage: Control = report.get("_stage")
	var duel: GDScript = load("res://src/ui/duel_stage.gd")  # by path: the class name does not compile under -s
	if report.get("_collapsed"):  # a short fight is summarised: expand it, then replay it from the top by hand
		# QA-328: remember how show_fight opened it, so shot 14 can restore the summarised report a player sees
		collapsed_args = [str((report.get("_foe_name") as Label).text), bool(report.get("_victory")), report.get("_lines"),
				str(report.get("_advice")), report.get("_spoils"), trace, int(report.get("_player_bar").get_meta("max")),
				int(report.get("_enemy_bar").get_meta("max")), bool(report.get("_friendly")), str((report.get("_rated") as Label).text), "wild_boar", []]
		report.call("show_every_blow")
		report.get("_log").call("clear")
		report.call("_grow_log", 0)  # WU-892: show_every_blow sized the log for the whole fight; a mid-fight card fits its lines
		(report.get("_counter_box") as Control).visible = false
		report.set("_shown", 0)
		report.set("playing", true)
		report.get("_stage").call("reset_pose")
	(report.get("_title") as Label).text = "Fight: Wild Boar"  # QA-324: frozen mid-blow, so no 'Victory' yet
	var guard := 0
	while report.get("playing") and guard < 60:
		var i: int = report.get("_shown")
		report.call("tick")
		guard += 1
		if i < trace.size():
			var prev: Array = [int(report.get("_player_bar").get_meta("max")), int(report.get("_enemy_bar").get_meta("max"))] if i == 0 else trace[i - 1]
			var side: int = duel.call("blow_side", prev, trace[i])
			if side != 0:
				(report.get("_timer") as Timer).stop()
				stage.hold_at(side, 0.12)
				return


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
	if "--pad" in OS.get_cmdline_user_args():  # GFX-558: shoot with the pad as the last device
		root.get_node("InputConfig").set("last_input_joypad", true)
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
		(load("res://src/ui/character_creation.gd") as GDScript).set("fixed_seed", 7)
		holder.add_child(load("res://src/ui/character_creation.tscn").instantiate()), "close": func() -> void:
		holder.get_child(0).queue_free()})
	shots.append({"name": "qingshi_arrival", "open": func() -> void:
		gs.start_new_game(c)  # QA-328: a real new character starts on the Auto tactic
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
	for fx: Array in [["07b_breakthrough_success", true], ["07c_breakthrough_fail", false]]:  # WU-835: aura / smoke mid-burst
		shots.append({"name": fx[0], "open": func() -> void:
			hud.get("_banner").visible = false
			hud.get("_breakthrough").open()
			var stage: Control = hud.get("_breakthrough").get("_stage")
			stage.call("debug_set_phase", 1.4 * (0.55 + 0.2), fx[1])
			hud.get("_breakthrough").call("debug_show_outcome", fx[1], 120), "close": func() -> void:
			hud.get("_breakthrough").call("_on_continue")})  # WU-853: close() alone keeps an outcome up; Continue is what the player presses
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
	_second_half(gs, c)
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
	_sect_life(gs, c)


## WU-831: the core verbs a new player meets next (fight, fishing, shop, bag, sheet, first lesson, night), on the Qingshi character.
func _second_half(gs: Node, c: CharacterData) -> void:
	shots.append({"name": "first_fight", "open": func() -> void:
		hud.get("_banner").visible = false
		gs.fight("wild_boar"), "mid": _freeze_first_strike, "close": func() -> void: pass, "settle": 10})  # WU-835: frozen mid-slash of the first landed blow
	shots.append({"name": "fight_report", "open": func() -> void:
		var report: Control = hud.get("_combat_report")
		if not collapsed_args.is_empty():  # QA-328: back to the summarised report, as show_fight left it
			report.callv("show_fight", collapsed_args)
		report.skip(), "close": func() -> void:
		hud.get("_combat_report").close()
		hud.get("_respawn").close()
		hud.get("_banner").visible = false})
	shots.append({"name": "fishing_cast", "open": func() -> void:
		var spot: Node = null
		for node in world.find_children("*", "Interactable", true, false):
			if node.get("catch_table") != null:
				spot = node
				break
		assert(spot != null, "no fishing spot in Qingshi")
		hud.call("_on_cast_requested", spot.get("catch_table"), int(spot.get("gather_days")), str(spot.get("display_name"))), "close": func() -> void:
		hud.get("_cast_bar").close()})
	shots.append({"name": "shop_buy", "open": func() -> void:
		c.add_item("spirit_stone", 60)
		hud.get("_shop").open("Merchant Sun", 0, ["herb", "ore", "beast_material"]), "close": func() -> void:
		hud.get("_shop").close()})
	shots.append({"name": "bag", "open": func() -> void:
		hud.get("_screens")["toggle_inventory"].open()
		hud.get("_screens")["toggle_inventory"].call("_select", "qi_gathering_pill"), "close": func() -> void:
		hud.get("_screens")["toggle_inventory"].close()})
	shots.append({"name": "character_sheet", "open": func() -> void:
		hud.get("_screens")["toggle_character_sheet"].open(), "close": func() -> void:
		hud.get("_screens")["toggle_character_sheet"].close()})
	shots.append({"name": "learn_technique", "open": func() -> void:
		gs.start_dialogue("elder_mo")
		for ch: Dictionary in gs.dialogue_view().get("choices", []):
			if str(ch["label"]).begins_with("Senior, please teach"):
				gs.choose_dialogue(int(ch["index"]))
				break
		hud.get("_dialogue").open(), "close": func() -> void:
		gs.dialogue_npc = ""
		gs.dialogue_node = ""
		hud.get("_dialogue").close()})
	shots.append({"name": "first_night", "open": func() -> void:
		var banner: Control = hud.get("_banner")
		while banner.queued_count() > 0:
			banner.finish_current()
		banner.finish_current()
		banner.visible = false
		if world.get("_day_tween") != null:
			world.get("_day_tween").kill()
		world.call("_apply_day_phase", 0.5, 1.0), "close": func() -> void:
		world.call("_apply_day_phase", 0.0, 1.0)})


## WU-836: sect life and crafts (hall, board, treasury, alchemy, arts, a friend's menu, the artifact's revival, winter).
func _sect_life(gs: Node, c: CharacterData) -> void:
	var saved_days := 0
	shots.append({"name": "sect_joined", "open": func() -> void:
		_clear_overlays()
		var hall: Node = null
		for node in world.find_children("*", "Interactable", true, false):
			if str(node.get("kind")) == "sect_hall" or node.get_script() == load("res://src/world/interactables/sect_hall.gd"):
				hall = node
				break
		assert(hall != null, "no sect hall at Azure Peak")
		hud.get("_choice_menu").open_for(hall), "close": func() -> void: hud.get("_choice_menu").close()})
	shots.append({"name": "between_bouts", "open": func() -> void:  # WU-884: the card after round 1 of the outer contest
		_clear_overlays()
		var clock: Node = root.get_node("GameClock")
		saved_days = clock.total_days
		c.sect["reported"] = true
		clock.total_days = (int(gs.data.sects[str(c.sect["id"])].contest["month"]) - 1) * Calendar.DAYS_PER_MONTH
		var won := false
		for seed_try in 40:  # first seeded run whose round 1 is a win
			gs.rng.seed = 100 + seed_try
			if gs.begin_sect_contest():
				var info: Dictionary = gs.fight_contest_bout()
				if bool(info.get("won", false)) and bool(info.get("more", false)):
					won = true
					break
				gs.withdraw_from_sect_contest()
		assert(won, "no seeded winning first bout")
		var moments: Array = hud.get("_pending_moments")  # a promotion from the prize would sit in front of the card
		for i in range(moments.size() - 1, -1, -1):
			if String((moments[i] as Dictionary).get("kind", "")) == "sect_promoted":
				moments.remove_at(i)
		, "mid": func() -> void:  # the fight report comes first; its Continue reveals the between-bout card
		var report: Control = hud.get("_combat_report")
		if report.visible:
			report.call("_finish")
			report.close()
		var sect_card: Control = hud.get("_sect_card")  # a queued promotion card can sit in front
		if sect_card.visible:
			sect_card.call("close")
		, "close": func() -> void:
		gs.withdraw_from_sect_contest()
		hud.get("_sect_contest_card").call("close")
		root.get_node("GameClock").total_days = saved_days})
	shots.append({"name": "mission_board", "open": func() -> void:
		hud.get("_mission_board").open("missions"), "close": func() -> void: hud.get("_mission_board").close()})
	shots.append({"name": "sect_treasury", "open": func() -> void:
		Sects.add_contribution(c, gs.data, 120)
		hud.get("_mission_board").open("shop"), "close": func() -> void: hud.get("_mission_board").close()})
	shots.append({"name": "crafting", "open": func() -> void:
		c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
		c.add_item("spirit_herb", 6)
		c.add_item("dew_grass", 3)
		hud.get("_crafting").open("alchemist"), "close": func() -> void: hud.get("_crafting").close()})
	shots.append({"name": "journal_craft_work", "open": func() -> void:  # WU-884: Doctor rank 0 only for this shot
		_clear_overlays()
		c.professions["doctor"] = {"rank": 0, "xp": 0.0}
		var journal: Node = hud.get("_screens")["toggle_journal"]
		journal.open()
		journal.call("set_page", "today"), "mid": func() -> void:
		var journal: Node = hud.get("_screens")["toggle_journal"]
		var hdr: Node = journal.find_child("CraftHeader", true, false)
		if hdr != null:
			var sc: ScrollContainer = journal.get("_scroll")
			sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value), "close": func() -> void:
		hud.get("_screens")["toggle_journal"].close()
		c.professions.erase("doctor")})
	shots.append({"name": "techniques", "open": func() -> void:
		for tech_id in ["metal_edge_sword", "rippling_moon_sword"]:
			if gs.data.techniques.has(tech_id):
				Techniques.learn(c, gs.data, tech_id)
		hud.get("_screens")["toggle_techniques"].open(), "close": func() -> void:
		hud.get("_screens")["toggle_techniques"].close()})
	shots.append({"name": "friend_menu", "open": func() -> void:
		gs.current_region = "qingshi_village"
		_build_world(gs)
		_clear_overlays()
		gs.npc_favor["xiao_ling"] = 25
		var ling: Node = null
		for node in world.find_children("*", "Interactable", true, false):
			if str(node.get("display_name")).begins_with("Xiao Ling"):
				ling = node
		assert(ling != null, "no Xiao Ling in Qingshi")
		hud.get("_choice_menu").open_for(ling), "close": func() -> void: hud.get("_choice_menu").close()})
	shots.append({"name": "artifact_revive", "open": func() -> void:
		c.artifact_lives = 3
		_clear_overlays()
		gs.call("_die_violently", "A Wild Boar gores you in the marsh.")
		hud.get("_respawn").open(), "close": func() -> void: hud.get("_respawn").close()})
	shots.append({"name": "winter_village", "open": func() -> void:
		gs.pending_respawn = {}
		gs.current_region = "qingshi_village"
		root.get_node("GameClock").total_days = 270 + 12  # month 10: winter
		_build_world(gs)
		_clear_overlays(), "close": func() -> void: pass, "settle": 40})


## Drops queued banners, cards and the time-skip overlay so a shot shows only its own subject.
func _clear_overlays() -> void:
	(hud.get("_pending_moments") as Array).clear()
	for key in ["_sect_card", "_time_skip", "_choice_menu", "_dialogue"]:
		hud.get(key).close()
	var banner: Control = hud.get("_banner")
	while banner.queued_count() > 0:
		banner.finish_current()
	banner.finish_current()
	banner.visible = false
	hud.get("_digest_card").visible = false
	(hud.get("_digest_pending") as Dictionary).clear()
