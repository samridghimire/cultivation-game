extends SceneTree
## Combat balance sim (QA-007): a typical player (see combat_balance.gd) at the
## realm where each enemy first appears vs that enemy, plus a realm-by-enemy
## win-rate grid. Flags enemies that are trivial or unbeatable where they appear.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/simulate_combat.gd -- [samples] [--styles]
## --styles (SIM-403): only print the per-style table (every styled foe Mortal..Foundation under steady/press/guard).

const Balance := preload("res://tests/sim/combat_balance.gd")
## Realms shown in the grid (Mortal .. this index).
const GRID_REALMS := 5


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var samples := 200
	for arg in args:
		if arg.is_valid_int():
			samples = int(arg)
	var data := GameData.load_from_dir()
	if args.has("--styles"):
		_print_styles(data, samples)
		quit()
		return
	print("Combat balance, %d fights per cell. Typical player: attributes 10, Iron Fist + Stone Skin, best buyable gear." % samples)
	print("")
	print("Where each enemy first appears (typical player entering the realm / at its peak / entering with talismans; bare player entering):")
	var seen := {}
	for a: Dictionary in Balance.appearances(data):
		seen[a["enemy"]] = true
		var r := Balance.rate(data, a, samples)
		var note := ""
		if r["verdict"] == "unbeatable" and not a["forced"]:
			note = " (lethal: a Deadly foe is sensed and evaded)"
		print("  %-9s %-22s %-28s %-24s entry %3d%%  peak %3d%%  talisman %3d%%  bare %3d%%  veteran on appearance %3d%%  %s%s" % [
			data.realms[a["realm_index"]].name.substr(0, 9), a["enemy"], a["source"].substr(0, 28), "forced" if a["forced"] else "evadable",
			roundi(r["entry"] * 100), roundi(r["peak"] * 100), roundi(r["talisman"] * 100), roundi(r["bare"] * 100), roundi(r["veteran"] * 100), r["verdict"].to_upper(), note])
	for enemy_id: String in data.enemies:
		if not seen.has(enemy_id):
			print("  UNUSED   %s never appears in an encounter, mission or region" % enemy_id)
	print("")
	var header := "  %-22s" % "enemy \\ player"
	for realm in mini(GRID_REALMS, data.realms.size()):
		header += " %10s" % data.realms[realm].name.substr(0, 10)
	print("Win rate at stage 0 of each realm (no talismans):")
	print(header)
	for enemy_id: String in data.enemies:
		var line := "  %-22s" % enemy_id
		for realm in mini(GRID_REALMS, data.realms.size()):
			line += " %9d%%" % roundi(Balance.win_rate(Balance.typical_player(data, realm, 0), data, data.enemies[enemy_id], samples) * 100)
		print(line)
	print("")
	print("Typical player vs a plain enemy of the same realm and stage (QA-007d target ~60-90%), and at the realm's peak vs a plain enemy one realm up:")
	for realm in range(1, mini(GRID_REALMS, data.realms.size() - 1)):
		var peak := data.realms[realm].stage_count() - 1
		var line := "  %-22s" % data.realms[realm].name
		for stage in [0, peak / 2, peak]:
			line += "  stage %d: %3d%%" % [stage, roundi(Balance.same_stage_rate(data, realm, stage, samples) * 100)]
		var up := Balance.win_rate(Balance.typical_player(data, realm, peak), data, Balance.plain_enemy(data, realm + 1, 0), samples)
		print(line + "   next realm: %3d%%" % roundi(up * 100))
	print("")
	print("Veteran player (best art of each kind per realm, QA-018) vs a plain same-stage enemy, and at the peak vs a plain enemy one realm up:")
	for realm in range(1, mini(Balance.LATE_REALMS + 1, data.realms.size() - 1)):
		var peak := data.realms[realm].stage_count() - 1
		var line := "  %-26s" % data.realms[realm].name
		for stage in [0, peak]:
			line += "  stage %d: %3d%%" % [stage, roundi(Balance.win_rate(Balance.veteran_player(data, realm, stage), data, Balance.plain_enemy(data, realm, stage), samples) * 100)]
		var up := Balance.win_rate(Balance.veteran_player(data, realm, peak), data, Balance.plain_enemy(data, realm + 1, 0), samples)
		print(line + "   next realm: %3d%%   arts: %s" % [roundi(up * 100), ", ".join(Balance.loadout(data, realm))])
	quit()


## SIM-403: the per-style table.
func _print_styles(data: GameData, samples: int) -> void:
	print("Per-style table, %d samples. Typical player at each foe's realm-fit gate; win %% under steady / press / guard." % samples)
	var rows := Balance.style_rows(data, samples)
	for r: Dictionary in rows:
		print("  %-24s %-8s %-14s s%d  steady %3d%%  press %3d%%  guard %3d%%  best %-6s %s" % [r["enemy"], r["style"], data.realms[r["realm"]].name.substr(0, 14), r["stage"], roundi(r["steady"] * 100), roundi(r["press"] * 100), roundi(r["guard"] * 100), r["best"], "ok" if r["ok"] else ""])
	for line in Balance.style_summary(rows, data):
		print(line)
	# SIM-402: plain foes (no style): Steady should be best or within 5 points; and how often each tactic is best overall.
	var plain_rows := Balance.style_rows(data, samples, 2, true)
	var steady_ok := 0
	var mixed := rows + plain_rows
	var best_n := {"steady": 0, "press": 0, "guard": 0}
	for r: Dictionary in plain_rows:
		if float(r["steady"]) >= maxf(float(r["press"]), float(r["guard"])) - 0.05 + 0.0001:
			steady_ok += 1
	for r: Dictionary in mixed:
		var b := "steady"
		for tid in ["press", "guard"]:
			if float(r[tid]) > float(r[b]) + 0.0001:
				b = tid
		best_n[b] += 1
	print("plain foes: steady best or within 5 on %d of %d" % [steady_ok, plain_rows.size()])
	print("best tactic over all %d foes: steady %d, press %d, guard %d" % [mixed.size(), best_n["steady"], best_n["press"], best_n["guard"]])
