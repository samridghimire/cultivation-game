extends TestCase
## SIM-129: after an outing the rogue's explore goal yields the top of the card to the friend line for a week.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _rogue() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Rover", gs.data, seeded_rng(129))
	gs.start_session(c)
	c = gs.player
	c.realm_index = 1
	c.sect = {}
	c.techniques = {"basic_breathing": {"level": 1}}
	for tech_id: String in gs.data.techniques:
		if (gs.data.techniques[tech_id] as TechniqueDef).kind == "combat":
			c.techniques[tech_id] = {"level": 1}
			break
	LifeStats.add(c, "foraged")
	LifeStats.add(c, "harvests")
	LifeStats.add(c, "encounters")
	c.cooked_meals = {"x": 1}
	gs.world_flags[Guidance.ELDER_MO_FLAG] = true
	gs.current_region = "qingshi_village"
	return c


func _goal(day: int) -> String:
	var gs := _gs()
	return Guidance.goal_line(gs.player, gs.data, gs.world_flags, gs.clan, 1.0, "qingshi_village", day, gs.npcs, gs.npc_favor)


func test_goal_yields_for_a_week_after_an_outing() -> void:
	var gs := _gs()
	var c := _rogue()
	var day := 60
	var friend := Guidance.make_friend_hint(c, gs.data, gs.npcs, Guidance.with_season(gs.world_flags, day), "qingshi_village", day, gs.npc_favor)
	assert_true(friend != "", "a friend line exists in the village")
	c.encounter_last_day["forest_trader"] = 57
	assert_false(_goal(day).begins_with("Goal: Explore the wilds"), _goal(day))
	c.encounter_last_day["forest_trader"] = 52
	assert_eq(_goal(day), "Goal: Explore the wilds as a rogue: Village Outskirts or Deep Woods (1/5 outings)")
	c.encounter_last_day.clear()
	assert_true(_goal(day).begins_with("Goal: Explore the wilds"), "no outing yet: order unchanged")


func test_goal_stays_without_a_friend_line() -> void:
	var gs := _gs()
	var c := _rogue()
	c.encounter_last_day["forest_trader"] = 58
	gs.npc_favor.clear()
	gs.npcs.clear()
	assert_true(_goal(60).begins_with("Goal: Explore the wilds"), "no friend line: explore goal first")


func test_visible_card_passes_events() -> void:
	var gs := _gs()
	var c := _rogue()
	var a := Guidance.visible_next_steps(c, gs.data, gs.clan, 1.0, gs.npcs, gs.world_flags, "qingshi_village", 60, gs.npc_favor, gs.season_tasks(), 4, gs.world_events)
	var b := Guidance.visible_next_steps(c, gs.data, gs.clan, 1.0, gs.npcs, gs.world_flags, "qingshi_village", 60, gs.npc_favor, gs.season_tasks(), 4)
	assert_eq(a, b, "no events running: identical")
