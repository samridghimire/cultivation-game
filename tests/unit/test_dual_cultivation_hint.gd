extends TestCase
## SIM-314: the "Cultivate with <spouse> at <spot>" line names a spouse who can share your cultivation.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _start() -> CharacterData:
	var gs := _gs()
	var c := CharacterFactory.create("Hinty", gs.data, seeded_rng(88))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	c.home_region = "qingshi_village"
	gs.current_region = "qingshi_village"
	return c


func _marry(c: CharacterData) -> CharacterData:
	var gs := _gs()
	var spouse: CharacterData = gs.npcs["xiao_ling"]
	c.spouses.append(spouse.id)
	c.spouse_ranks[spouse.id] = "wife"
	spouse.spouses.append("player")
	return spouse


func test_unmarried_has_no_line() -> void:
	var c := _start()
	var gs := _gs()
	assert_eq(Guidance.dual_cultivation_hint(c, gs.data, gs.npcs, gs.current_region), "")
	gs.end_session()


func test_married_names_spouse_and_bonus() -> void:
	var c := _start()
	var gs := _gs()
	var spouse := _marry(c)
	var line := Guidance.dual_cultivation_hint(c, gs.data, gs.npcs, gs.current_region)
	assert_true(line.begins_with("Cultivate with %s at " % spouse.name), line)
	var pct := roundi((Family.dual_multiplier(c, spouse, gs.data) - 1.0) * 100.0)
	assert_gt(pct, 0)
	assert_true(line.contains("+%d%% qi" % pct), line)
	gs.end_session()


func test_dead_spouse_or_refusal_has_no_line() -> void:
	var c := _start()
	var gs := _gs()
	var spouse := _marry(c)
	spouse.spiritual_roots = {}
	assert_eq(Guidance.dual_cultivation_hint(c, gs.data, gs.npcs, gs.current_region), "", "no root: refused")
	spouse.spiritual_roots = {"fire": 80}
	spouse.alive = false
	assert_eq(Guidance.dual_cultivation_hint(c, gs.data, gs.npcs, gs.current_region), "", "dead")
	gs.end_session()


func test_line_replaces_top_meditation_and_beats_sitting() -> void:
	var dual := "Cultivate with Ling at the Hall: +20% qi for a month"
	var out := Guidance._sit_beats_meditation(PackedStringArray(["Meditate at the Hall: about 9 days.", "Gather herbs here", "Meditate beside Mo at the Hall: +10% qi for 7 days", dual]))
	assert_eq(out[0], dual)
	assert_true(Guidance.short_hint(dual).begins_with("Cultivate with Ling"))


## SIM-323: a childless couple gets one line with both parts; a child removes the clause; the plain child line yields.
func test_one_family_line_with_child_clause() -> void:
	var c := _start()
	var gs := _gs()
	var spouse := _marry(c)
	var ok := Children.check_conception(c, spouse, gs.data) == ""
	var line := Guidance.dual_cultivation_hint(c, gs.data, gs.npcs, gs.current_region)
	assert_true(line.begins_with("Cultivate with "), line)
	assert_eq(line.contains("you could also try for a child"), ok, line)
	if ok:
		var plain := Guidance._family_hint(c, gs.data, gs.npcs, gs.current_region)
		assert_false(plain.contains("try for a child"), "plain child line yields: " + plain)
	c.children.append("kid_x")
	var with_child := Guidance.dual_cultivation_hint(c, gs.data, gs.npcs, gs.current_region)
	assert_false(with_child.contains("child"), with_child)
	gs.end_session()


## SIM-337: a spouse in another region is named with the route days; together the line has no route.
func test_far_spouse_names_route_days() -> void:
	var c := _start()
	var gs := _gs()
	var spouse := _marry(c)
	var home := Npcs.region_of(spouse, gs.data)
	var here := Guidance.dual_cultivation_hint(c, gs.data, gs.npcs, home)
	assert_false(here.contains(" days)"), here)
	var away := ""
	for rid: String in gs.data.regions:
		if rid != home and Guidance.route_days(c, gs.data, rid, home) > 0:
			away = rid
			break
	assert_true(away != "", "a region away from the spouse")
	var days := Guidance.route_days(c, gs.data, away, home)
	var line := Guidance.dual_cultivation_hint(c, gs.data, gs.npcs, away)
	assert_true(line.contains("in %s (%d days)" % [Exploration.region_name(gs.data, home), days]), line)
	gs.end_session()
