extends SceneTree
## SIM-157: what a Foundation rogue can earn per day in each region, by the card's own Earnings rows.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/foundation_income.gd

const FirstHour := preload("res://tests/sim/first_hour.gd")


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var gs: Node = root.get_node("GameState")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var c := CharacterFactory.create("Newcomer", gs.data, rng)
	FirstHour._lift_to_realm(c, gs.data, 2)
	gs.start_session(c)
	for rid: String in gs.data.regions:
		for today in [10, 100, 190, 280]:
			var rows := Earnings.earning_options(c, gs.data, gs.world_flags, rid, today)
			var parts := PackedStringArray()
			for r in rows:
				parts.append("%s %s %.1f/day" % [r["kind"], r["place"], float(r["per_day"])])
			print("%s day %d: %s" % [rid, today, "; ".join(parts) if not parts.is_empty() else "-"])
	quit()
