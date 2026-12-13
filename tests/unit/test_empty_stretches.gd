extends TestCase
## SIM-106: the empty-stretch finder of the first-hour sim.

const FirstHour := preload("res://tests/sim/first_hour.gd")


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _row(day: int, novel: Array, acted: String = "(idle)") -> Dictionary:
	return {"day": day, "novel": novel, "acted": acted, "line": "Spar with Hunter Ma 3/9"}


func test_finds_stretch_of_seven_plus_days() -> void:
	var rows: Array[Dictionary] = [_row(0, ["place"]), _row(7, []), _row(14, []), _row(21, ["fight won"]), _row(25, [])]
	var out := FirstHour.empty_stretch_rows(rows)
	assert_eq(out.size(), 1, "one stretch")
	assert_eq(int(out[0]["from"]), 0)
	assert_eq(int(out[0]["to"]), 14)
	assert_eq(int(out[0]["days"]), 14)
	assert_eq(int(out[0]["acts"]["(idle)"]), 2)


func test_short_gap_is_not_a_stretch() -> void:
	var rows: Array[Dictionary] = [_row(0, ["place"]), _row(7, ["technique"]), _row(13, [])]
	assert_true(FirstHour.empty_stretch_rows(rows).is_empty(), "a week with nothing new is not a stretch")


## SIM-140: a week the sim acted in is not idle, even with nothing new.
func test_acted_week_is_not_idle() -> void:
	var rows: Array[Dictionary] = [_row(0, ["place"]), _row(7, [], "home_call"), _row(14, [], "spar"), _row(19, [])]
	assert_true(FirstHour.empty_stretch_rows(rows).is_empty(), "acts break the stretch")


## SIM-140: the home, hunt and invite card forms.
func test_home_and_invite_forms() -> void:
	var long := FirstHour.home_call_parts("Home to Qingshi (10d): congratulate Xiao Ling on Qi Refining; hunt 3 Wild Boar (fair)")
	assert_eq(int(long["days"]), 10, "days")
	assert_eq((long["reasons"] as Array).size(), 2, "two reasons")
	assert_eq(FirstHour.home_hunt_reason(long), {"count": 3, "beast": "Wild Boar"}, "hunt reason, odds dropped")
	var short := FirstHour.home_call_parts("Home (8d): hunt 2 Wild Boar")
	assert_eq(int(short["days"]), 8, "short form days")
	assert_eq(FirstHour.home_hunt_reason(short), {"count": 2, "beast": "Wild Boar"}, "short hunt")
	assert_true(FirstHour.home_call_parts("Home to Qingshi (Winter)").is_empty(), "not a home line")
	assert_true(FirstHour.home_hunt_reason(FirstHour.home_call_parts("Home (5d): Winter: Ice Perch")).is_empty(), "no hunt")
	assert_eq(FirstHour.invite_line_name("Invite Bai Qingwu to your sect"), "Bai Qingwu", "short invite")
	assert_eq(FirstHour.invite_line_name("Invite Bai Qingwu into the Azure Cloud Sect: you would train together"), "Bai Qingwu", "long invite")
	assert_eq(FirstHour.invite_line_name("Bai Qingwu would join the Azure Cloud Sect once you are rank 2"), "Bai Qingwu", "waiting form")
	assert_eq(FirstHour.invite_line_name("Grow closer: share tea at X's so they would join your sect."), "", "tea line")


## SIM-112: the hints player finds Bai Qingwu's lesson choice (her choice is worded "Ask what she practices at dawn.", not "Show me").
func test_lesson_labels_find_bais_dawn_question() -> void:
	var gs := _root().get_node("GameState")
	var c := CharacterFactory.create("Newcomer", gs.data, seeded_rng(9))
	gs.start_session(c)
	assert_true(FirstHour._lesson_labels(gs, "disciple_bai").has("Ask what she practices at dawn."), "the dawn question leads to the lesson")
	gs.end_session()


## SIM-116: a mission, lecture or contest round counts as something new in the sim's week, so a month of contest work is not "empty".
func test_sect_steps_count_missions_lectures_and_contests() -> void:
	var gs := _root().get_node("GameState")
	var c := CharacterFactory.create("Newcomer", gs.data, seeded_rng(9))
	gs.start_session(c)
	var before: int = FirstHour._sect_steps(c)
	LifeStats.add(c, "missions_done")
	assert_eq(FirstHour._sect_steps(c), before + 1, "a mission")
	LifeStats.add(c, "lectures_attended")
	assert_eq(FirstHour._sect_steps(c), before + 2, "a lecture")
	LifeStats.add(c, "contest_rounds_won", 2)
	assert_eq(FirstHour._sect_steps(c), before + 4, "two contest rounds")
	gs.end_session()


## SIM-119: the short card form "lend Bai Qingwu 26/40" (no "a hand") still names the villager; a longer name does not match.
func test_lend_names_matches_the_short_and_long_forms() -> void:
	assert_true(FirstHour._lend_names("Become friends: lend Bai Qingwu 26/40", "Bai Qingwu"))
	assert_true(FirstHour._lend_names("Make a friend: lend Bai Qingwu a hand (1 day)", "Bai Qingwu"))
	assert_false(FirstHour._lend_names("Become friends: lend Bai Qingwuer 3/40", "Bai Qingwu"))
	assert_false(FirstHour._lend_names("Grow closer: share tea at Bai Qingwu", "Bai Qingwu"))


## SIM-114: favor one short of Bai Qingwu's lesson, nothing to gift: the teacher visit lends a hand (counted), and the next visit learns the style.
func test_favor_gap_is_closed_by_lending_a_hand() -> void:
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var c := CharacterFactory.create("Newcomer", gs.data, seeded_rng(9))
	gs.start_session(c)
	FirstHour._teach_rec = {"chats": 0}
	var teacher := Guidance.style_teacher(c, gs.npcs, gs.data, gs.current_region, gs.npc_favor, 30)
	assert_false(teacher.is_empty(), "a style teacher exists")
	var npc_id := String(teacher["npc_id"])
	gs.current_region = String(teacher["region_id"])
	gs.npc_favor[npc_id] = int(teacher["need"]) - 1
	c.inventory.clear()
	assert_true(FirstHour._lend_for_favor_gap(gs, c, npc_id), "the policy lends a hand")
	assert_true(int(gs.npc_favor[npc_id]) >= int(teacher["need"]), "the lend raised the teacher's favor to the goal")
	assert_eq(int(FirstHour._teach_rec.get("favor_gap_acts", 0)), 1, "one favor-gap act counted")
	clock.advance(8)
	FirstHour._visit_style_teacher(gs, c, 3, true)
	assert_true(Techniques.knows_kind(c, gs.data, "combat"), "the next visit asks the lesson and learns the style")
	gs.end_session()


func test_sim_reads_the_short_practise_line() -> void:  # SIM-132
	assert_true(FirstHour._is_practise_line("Practise Rippling Moon Sword Art on"), "short card form")
	assert_true(FirstHour._is_practise_line("Practise Rippling Moon Sword Art on the Techniques screen: level 3 now"), "long form")
	assert_false(FirstHour._is_practise_line("Lecture at the Azure Cloud Hall: this"), "other line")


func test_sim_reads_the_realm_goal_line() -> void:  # SIM-134
	assert_true(FirstHour._is_reach_goal_line("Goal: Reach Qi Refining"), "short card form")
	assert_true(FirstHour._is_reach_goal_line("Goal: Reach Qi Refining: about 2 months of meditation, then a breakthrough (82 percent)."), "long form")
	assert_false(FirstHour._is_reach_goal_line("Goal: Reach Qi Refining: attempt the breakthrough (82 percent)."), "attempt now")
	assert_false(FirstHour._is_reach_goal_line("Goal: Reach Qi Refining to become Outer Disciple (you have the contribution)."), "rank line")
	assert_false(FirstHour._is_reach_goal_line("Practise Iron Fist on"), "other line")


func test_sim_reads_the_contest_training_lines() -> void:  # SIM-135
	assert_eq(FirstHour.training_mission_name("Sect mission: Cull the Mist Wolves (+12 contribution toward Qi Pill)"), "Cull the Mist Wolves", "long form")
	assert_eq(FirstHour.training_mission_name("Mission: Cull the Mist Wolves (+12 for Qi Pill)"), "Cull the Mist Wolves", "short form")
	assert_eq(FirstHour.training_mission_name("Mission: Answer the Sect's Call (+8)"), "Answer the Sect's Call", "cut form")
	assert_eq(FirstHour.training_mission_name("Lecture at the Azure Cloud Hall: this"), "", "other line")
	assert_eq(FirstHour.training_spar_name("Spar with Bai Qingwu here to train for the contest"), "Bai Qingwu", "spar partner")
	assert_eq(FirstHour.training_spar_name("Spar with Bai Qingwu here to train"), "Bai Qingwu", "cut spar line")
	assert_eq(FirstHour.training_spar_name("Bai Qingwu (Friend) here would spar with you"), "", "first-spar line is another branch")
	var t := FirstHour.training_meditate_target("Train for the contest: meditate at Spirit Spring in Misty Forest")
	assert_eq(String(t["place"]), "Spirit Spring", "place")
	assert_eq(String(t["region"]), "Misty Forest", "region")
	assert_eq(String(FirstHour.training_meditate_target("Train for the contest: meditate at Old Pine")["region"]), "", "same region")
	assert_true(FirstHour.training_meditate_target("Practise Sword on").is_empty(), "other line")


func test_sim_reads_the_floor_line() -> void:  # SIM-135
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var realm_id := "verdant_remnant"
	var rname := String(gs.data.secret_realms[realm_id]["name"])
	assert_eq(FirstHour.floor_line_realm("Floor 2 of the %s: the Poacher (Risky 52), 12 days left" % rname, gs.data), realm_id, "fair form")
	assert_eq(FirstHour.floor_line_realm("Floor 2 of the %s is beyond you (Deadly 10): practise X" % rname, gs.data), "", "beyond reach")
	assert_eq(FirstHour.floor_line_realm("Lecture at the Hall: this", gs.data), "", "other line")


## SIM-138: the far season task's short card form is matched to its task text.
func test_far_season_task_short_line() -> void:
	var head := FirstHour.far_season_task_head("Land a Lotus Bass: Misty Forest (3d)")
	assert_eq(head, "Land a Lotus Bass", "head of the short far line")
	assert_true(FirstHour.far_task_matches("Land a Lotus Bass from the forest pond.", head), "task text matches")
	assert_false(FirstHour.far_task_matches("Land a Lotus Basset", "Land a Lotus Bass"), "needs a word boundary")
	assert_eq(FirstHour.far_season_task_head("Practise Iron Fist on the Techniques"), "", "other line")
	assert_eq(FirstHour.far_season_task_head("Goal: Reach the 3rd Layer: Foo (3d)"), "", "goal line")


func test_goal_week_plan_friend_first() -> void:
	var both := FirstHour.goal_week_plan(["Goal: Reach Qi Refining", "Sit with Bai Qingwu (3 days left)"])
	assert_eq(both["friend"], "Sit with Bai Qingwu (3 days left)", "friend line acted first")
	assert_eq(both["med_days"], 6, "meditation capped at 6")
	var lend := FirstHour.goal_week_plan(["Goal: Reach Qi Refining", "Become friends: lend Bai Qingwu 26/40"])
	assert_eq(lend["med_days"], 6, "lend line counts")
	var alone := FirstHour.goal_week_plan(["Goal: Reach Qi Refining", "Practise Iron Fist on"])
	assert_eq(alone["friend"], "", "no friend line")
	assert_eq(alone["med_days"], 7, "goal alone meditates the week")
