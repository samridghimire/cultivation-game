extends TestCase
## SEASON-018: every year-1 season task set is finishable by a fresh mortal.

const MAX_THREAT := "Dangerous"


func _gd() -> GameData:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data


func test_year_one_hunts_are_not_deadly() -> void:
	var gd := _gd()
	var c := new_character()
	var bound := Wildlife.THREAT_ORDER.find(MAX_THREAT)
	for s in SeasonTasks.SEASONS:
		var day := 90 * SeasonTasks.SEASONS.find(s) + 1
		assert_eq(SeasonTasks.season_name(day), s)
		for t: Dictionary in SeasonTasks.tasks_for(gd, day):
			if String(t["kind"]) != "hunt":
				continue
			var label := Wildlife.threat(c, gd, String(t["target"]))
			print("SEASON-018 ", t["id"], " ", t["target"], " ", label)
			assert_true(Wildlife.THREAT_ORDER.find(label) <= bound, "%s (%s) is %s for a newcomer" % [t["id"], t["target"], label])



## C-448: the year-1 hunts all target wild_boar, so Qingshi's hunting ground (Misty Forest) must roam one in every season.
func test_wild_boar_roams_near_qingshi_in_every_season() -> void:
	var gd := _gd()
	var region := String(gd.regions["qingshi_village"]["hunt"]["target_region"])
	for s in SeasonTasks.SEASONS:
		var start := 90 * SeasonTasks.SEASONS.find(s)
		var seen := 0
		for day in range(start + 10, start + 40):
			for r: Dictionary in Wildlife.roamers(gd, region, day, 0, {}):
				if String(r["enemy"]) == "wild_boar":
					seen += 1
		assert_true(seen >= 5, "wild_boar roams %s in %s on only %d beast-days" % [region, s, seen])
