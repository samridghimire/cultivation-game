extends TestCase
## GUIDE-343: the season line keeps the fish (season_task_short, the Qingshi hint, "<Season> task here", Folk.lend_days_left).


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _day_of(season: String) -> int:
	for d in range(0, 400):
		if SeasonTasks.season_name(d).to_lower() == season:
			return d
	return -1


func _start() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Seasonal", gs.data, seeded_rng(96))
	gs.start_session(c)
	c.home_region = "qingshi_village"
	return c


func test_short_helper() -> void:
	var t := "Land a Lotus Bass from the forest pond."
	assert_eq(Guidance.season_task_short(t, "at Misty Pond Jetty in Misty Forest", "Misty Forest"), "Land a Lotus Bass at Misty Pond Jetty")
	assert_eq(Guidance.season_task_short(t, "at Misty Pond Jetty in Misty Forest"), "Land a Lotus Bass at Misty Pond Jetty in Misty Forest")
	assert_eq(Guidance.season_task_short(t, ""), "Land a Lotus Bass from the forest pond")
	assert_eq(Guidance.season_task_short("Hunt a boar.", "(explore the Outskirts)"), "Hunt a boar (explore the Outskirts)")


func test_fit_item_keeps_the_noun() -> void:
	assert_eq(Guidance._fit_item("Land a Lotus Bass", 8), "Land a Lotus Bass")
	assert_false(Guidance._fit_item("Land a Lotus Bass for the midsummer table", 20).begins_with("Land…"))


func test_qingshi_summer_card_names_the_fish() -> void:
	var gs := _gs()
	var c := _start()
	gs.current_region = "qingshi_village"
	var day := _day_of("summer")
	assert_true(day >= 0)
	var lines := Guidance.visible_next_steps(c, gs.data, null, 1.0, gs.npcs, gs.world_flags, "qingshi_village", day, gs.npc_favor, SeasonTasks.list(c, gs.data, day), 2)
	var found := false
	for l in lines:
		assert_false(l.contains("from the forest pond"), l)
		assert_false(l.contains("Land…"), l)
		if l.contains("Lotus Bass") and l.contains("Misty Pond Jetty"):
			found = true
	assert_true(found, str(lines))


func test_misty_forest_summer_line() -> void:
	var gs := _gs()
	var c := _start()
	var day := _day_of("summer")
	var line := Guidance.season_status_line(gs.data, "misty_forest", SeasonTasks.list(c, gs.data, day), SeasonTasks.season_name(day))
	assert_eq(line, "Summer task here: Land a Lotus Bass at Misty Pond Jetty.")
	assert_false(line.contains(" in Misty Forest"))


func test_every_first_year_catch_task_names_its_item() -> void:
	var gs := _gs()
	var c := _start()
	var checked := 0
	for day in range(0, 360, 10):
		var line := Guidance.tag_season_line(Guidance.season_task_hint(c, gs.data, SeasonTasks.REGION, day), c, gs.data, day)
		if line == "":
			continue
		checked += 1
		assert_true(_names_a_task_item(gs.data, day, line), "day %d: %s" % [day, line])
		assert_false(line.contains("…"), line)
	assert_true(checked > 0)


func _names_a_task_item(data: GameData, day: int, line: String) -> bool:
	for t: Dictionary in SeasonTasks.tasks_for(data, day):
		if ["catch", "gather"].has(String(t["kind"])) and line.contains(String(data.items[String(t["target"])]["name"])):
			return true
	return false


func test_lend_days_left() -> void:
	var d := data()
	var npcs := {}
	Npcs.ensure_all(npcs, d, seeded_rng(3))
	var mo: CharacterData = npcs["elder_mo"]
	assert_eq(Folk.lend_days_left(mo, d, {"lend_elder_mo": 10}, 10), 7)
	assert_eq(Folk.lend_days_left(mo, d, {"lend_elder_mo": 10}, 16), 1)
	assert_eq(Folk.lend_days_left(mo, d, {"lend_elder_mo": 10}, 17), 0)
	assert_eq(Folk.lend_days_left(mo, d, {}, 0), 0)
