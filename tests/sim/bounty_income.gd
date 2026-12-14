extends SceneTree
## SIM-166: what a Foundation rogue earns from the bounty board over a year, against the card's own estimate
## (Earnings.bounty_cooldown_rate, the "plus the bounty board (about N a day)" clause of the Core pill saving line).
## The player makes the rounds of the regions, takes the best listed bounty rated >= 0.5 (FirstHour._take_best_bounty, the
## same GameState.take_bounty call the board uses) and meditates a week otherwise.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/bounty_income.gd -- [seeds] [days]

const FirstHour := preload("res://tests/sim/first_hour.gd")
const ROUND := ["qingshi_village", "misty_forest", "withered_bone_marsh", "myriad_peaks_ridge"]


func _initialize() -> void:
	root.get_node("SaveManager").autosave_enabled = false
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var seeds := int(args[0]) if args.size() > 0 else 3
	var days := int(args[1]) if args.size() > 1 else 360
	var gs: Node = root.get_node("GameState")
	var clock: Node = root.get_node("GameClock")
	for s in range(1, seeds + 1):
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		var c := CharacterFactory.create("Newcomer", gs.data, rng)
		FirstHour._lift_to_realm(c, gs.data, 2)
		c.stage = 1
		gs.start_session(c)
		gs.rng.seed = s
		FirstHour.bounty_log = {"offered": {}, "taken": {}, "seen": {}}
		var start: int = clock.total_days
		var stones0 := c.item_count("spirit_stone")
		var estimate := Earnings.bounty_cooldown_rate(c, gs.data, gs.current_region, start)
		var wins := [0]
		var paid := [0]
		var tries := 0
		gs.get_node("/root/EventBus").bounty_claimed.connect(func(_n: String, st: int) -> void:
			wins[0] += 1
			paid[0] += st)
		var i := 0
		while c.alive and clock.total_days - start < days:
			var before: int = clock.total_days
			var kinds := {}
			var done := {}
			FirstHour._fair_log(done)
			gs.travel(ROUND[i % ROUND.size()])
			i += 1
			FirstHour._take_best_bounty(gs, c, done, kinds, 0.5)
			if kinds.has("bounty"):
				tries += 1
			if clock.total_days == before:
				gs.cultivate(7)
			if gs.current_region != "qingshi_village":
				gs.travel("qingshi_village")
		var earned := c.item_count("spirit_stone") - stones0
		print("seed %d: %d days, bounties taken %d, won %d, stones +%d (bounty pay %d) = %.2f a day, bounty pay %.2f a day (card estimate at day 0: %.2f a day)" % [s, clock.total_days - start, tries, wins[0], earned, paid[0], float(earned) / maxf(1.0, float(clock.total_days - start)), float(paid[0]) / maxf(1.0, float(clock.total_days - start)), estimate])
	quit()
