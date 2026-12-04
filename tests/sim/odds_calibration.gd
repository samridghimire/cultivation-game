extends SceneTree
## SIM-083: are the odds true? Builds a plain Qi Refining player (iron sword, no armor) at layers 1-5, with and
## without the Iron Fist manual, and for each first-year foe (the Verdant Remnant floor-1 guardian and the foes a
## first-year player meets most) prints the rating the HUD shows (Combat.win_chance, the function Guidance uses)
## next to the real win rate over N seeded bouts through Combat.resolve (the call GameState.fight_enemy makes).
## "(!)" marks rows where rated and real differ by more than 10 points.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/odds_calibration.gd -- [bouts] [seed]

const LAYERS: Array[int] = [1, 2, 3, 4, 5]
const FOES: Array[String] = ["verdant_wolf", "wild_boar", "thicket_monkey_troop", "hill_dog", "road_deserter", "mist_fox"]
const GAP := 0.10


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var bouts := int(args[0]) if args.size() > 0 else 300
	var seed_value := int(args[1]) if args.size() > 1 else 1
	var gs: Node = root.get_node("GameState")
	var data: GameData = gs.data
	var bad := 0
	for fist in [false, true]:
		var c := _player(gs, seed_value, fist)
		print("%s Iron Fist (%d bouts per row, seed %d):" % ["With" if fist else "Without", bouts, seed_value])
		for layer in LAYERS:
			c.stage = layer - 1
			for id in FOES:
				var enemy: Dictionary = data.enemies[id]
				var rated := Combat.win_chance(c, data, enemy)
				var real := real_rate(c, data, enemy, bouts)
				var off := absf(rated - real) > GAP
				bad += 1 if off else 0
				print("  QR%d %-22s rated %3d%% (%-9s) real %3d%%%s" % [layer, id, roundi(rated * 100), Combat.label_for_chance(rated), roundi(real * 100), "  (!)" if off else ""])
	print("Rows off by more than %d points: %d" % [roundi(GAP * 100), bad])
	quit()


func _player(gs: Node, seed_value: int, fist: bool) -> CharacterData:
	gs.rng.seed = seed_value
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var c := CharacterFactory.create("Newcomer", gs.data, rng)
	gs.start_session(c)
	gs.pending_event = ""
	c.realm_index = gs.data.realm_index_of("qi_refining")
	c.add_item("iron_sword", 1)
	gs.equip_item("iron_sword")
	if fist:
		c.add_item("manual_iron_fist", 1)
		gs.use_item("manual_iron_fist")
	return c


static func real_rate(c: CharacterData, data: GameData, enemy: Dictionary, bouts: int) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7919
	var wins := 0
	for i in bouts:
		if Combat.resolve(c, data, enemy, rng)["victory"]:
			wins += 1
	return float(wins) / bouts
