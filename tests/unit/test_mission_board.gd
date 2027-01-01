extends TestCase
## G-008b: the sect mission board screen and its sect hall entry.


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _disciple(sect_id: String = "azure_cloud_sect") -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": sect_id, "rank": 0, "contribution": 0}
	return c


func test_info_text_shows_kind_days_and_contribution() -> void:
	var mission: Dictionary = data().sect_missions["cull_mist_wolves"]
	var text := MissionBoard.info_text(_disciple(), data(), mission)
	assert_true(text.begins_with("Hunt"), text)
	assert_true(text.contains(Calendar.format_duration(int(mission["days"]))), text)
	assert_true(text.contains("+%d contribution" % int(mission["contribution"])), text)


func test_info_text_names_min_rank_in_own_sect() -> void:
	var mission: Dictionary = data().sect_missions["purge_demonic_cultivator"]
	var sect: SectDef = data().sects["azure_cloud_sect"]
	var text := MissionBoard.info_text(_disciple(), data(), mission)
	assert_true(text.contains(sect.rank_name(int(mission["min_rank"]))), text)


func test_requirement_lines_show_have_over_need_and_danger() -> void:
	var c := _disciple()
	c.inventory = {"spirit_herb": 2}
	var gather := MissionBoard.requirement_lines(c, data(), data().sect_missions["gather_spirit_herbs"])
	assert_eq(gather, PackedStringArray(["2 / 5 %s" % data().items["spirit_herb"]["name"]]))
	var hunt := MissionBoard.requirement_lines(c, data(), data().sect_missions["cull_mist_wolves"])
	assert_eq(hunt.size(), 1)
	assert_true(hunt[0].begins_with("Defeat: %s (" % data().enemies["mist_wolf"]["name"]), hunt[0])
	assert_true(hunt[0].contains(" in 100"), hunt[0])
	assert_eq(hunt[0].contains(", to the death"), bool(data().enemies["mist_wolf"]["lethal"]), hunt[0])


func test_odds_text_wording() -> void:
	assert_eq(UIStyle.odds_wording(0.8, true), "Even, 80 in 100, to the death")
	assert_eq(UIStyle.odds_wording(0.04, false), "Deadly, 4 in 100")
	assert_eq(UIStyle.odds_wording(0.95, false), "Easy, 95 in 100")


func test_trial_line_never_says_to_the_death() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(_disciple())
	var board := MissionBoard.new()
	board._set_tab("rank")
	assert_false(board._requirements.text.contains("to the death"), board._requirements.text)
	board.free()
	gs.end_session()


func test_sect_hall_offers_board_only_to_disciples() -> void:
	var gs := _root().get_node("GameState")
	var hall: Node = load("res://src/world/interactables/sect_hall.gd").new()
	gs.start_session(new_character())
	var labels: Array = hall.get_options().map(func(o: Dictionary) -> String: return o["label"])
	assert_false(labels.any(func(l: String) -> bool: return l.begins_with("Mission board")), "rogues have no board")
	gs.start_session(_disciple())
	var opened: Array = []
	var bus := _root().get_node("EventBus")
	var cb := func(): opened.append(true)
	bus.mission_board_requested.connect(cb)
	for option: Dictionary in hall.get_options():
		if option["label"].begins_with("Mission board"):
			option["action"].call()
	bus.mission_board_requested.disconnect(cb)
	hall.free()
	assert_eq(opened, [true])


func test_board_lists_missions_and_takes_one() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	c.inventory = {"spirit_herb": 5}
	gs.start_session(c)
	var board := MissionBoard.new()
	board._rebuild()
	var ids := Sects.available_missions(gs.player, data())
	var buttons := board.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return ids.has(String(b.name)))
	assert_eq(buttons.size(), ids.size() - MissionBoard.deadly_ids(gs.player, data(), ids).size())  # WU-854: Deadly folds
	var best := Guidance.best_mission(gs.player, data(), gs.world_flags)
	var first: String = best if best != "" else MissionBoard.ordered(gs.player, data(), gs.world_flags, ids)[0]
	assert_eq(board._selected, first, "the best-pay mission, else the first takeable one, is preselected")
	board._select("gather_spirit_herbs")
	assert_false(board._take_button.disabled)
	board._take()
	assert_eq(gs.player.item_count("spirit_herb"), 0)
	assert_eq(int(gs.player.sect["contribution"]), int(data().sect_missions["gather_spirit_herbs"]["contribution"]))
	board._rebuild()
	board._select("gather_spirit_herbs")
	assert_true(board._take_button.disabled, "on cooldown after taking it")
	assert_true(board._status.text.contains("not offered again"), board._status.text)
	board.free()


func test_shop_info_text_shows_cost_rank_and_owned() -> void:
	var c := _disciple()
	var sect: SectDef = data().sects["azure_cloud_sect"]
	var ranked: Dictionary = {}
	for entry: Dictionary in sect.shop:
		if int(entry.get("min_rank", 0)) > 0:
			ranked = entry
			break
	c.inventory = {String(ranked["item_id"]): 2}
	var text := MissionBoard.shop_info_text(c, data(), ranked)
	assert_true(text.begins_with("Costs %d contribution" % int(ranked["contribution"])), text)
	assert_true(text.contains(sect.rank_name(int(ranked["min_rank"]))), text)
	assert_true(text.contains("you carry 2"), text)


func test_shop_item_lines_describe_effects_and_equipment() -> void:
	var c := _disciple()
	var pill := MissionBoard.shop_item_lines(c, data(), "qi_gathering_pill")
	assert_eq(pill, InventoryScreen.describe_effects(data().items["qi_gathering_pill"].get("effects", {}), data()))
	var saber := MissionBoard.shop_item_lines(c, data(), "cold_iron_saber")
	assert_true(saber.size() > 0 and saber[0].contains(Equipment.describe_stats(data(), "cold_iron_saber")), str(saber))


func test_method_note_compares_a_manual_with_the_main_method() -> void:
	var c := _disciple()
	c.spiritual_roots = {}  # no element affinity: the sutra's listed rate applies as is
	var note := MissionBoard.method_note(c, data(), "manual_azure_cloud_heart")
	assert_true(note.contains("x1.6") and note.contains("x1.0"), note)
	assert_true(note.contains("good through"), note)
	assert_true(MissionBoard.shop_label(c, data(), "manual_azure_cloud_heart").ends_with(" - Rank 1"))
	c.sect["rank"] = 1
	assert_true(MissionBoard.shop_label(c, data(), "manual_azure_cloud_heart").contains("(faster qi)"))
	assert_true(ShopScreen.row_fits(MissionBoard.shop_label(c, data(), "manual_azure_cloud_heart")))
	assert_eq(ShopScreen.upgrade_tag(c, data(), "manual_azure_cloud_heart"), "upgrade")
	assert_true(MissionBoard.shop_item_lines(c, data(), "manual_azure_cloud_heart").has(note))
	assert_true(ShopScreen.compare_text(c, data(), "manual_azure_cloud_heart").contains("x1.6"))
	assert_eq(MissionBoard.method_note(c, data(), "manual_stone_skin"), "")
	Techniques.learn(c, data(), "azure_cloud_heart_sutra")
	c.main_method = "azure_cloud_heart_sutra"
	assert_eq(MissionBoard.method_note(c, data(), "manual_azure_cloud_heart"), "")
	assert_false(MissionBoard.shop_label(c, data(), "manual_azure_cloud_heart").contains("faster"))
	assert_eq(ShopScreen.upgrade_tag(c, data(), "manual_azure_cloud_heart"), "")


func test_treasury_tab_lists_shop_and_buys() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	c.sect["contribution"] = 20
	gs.start_session(c)
	var board := MissionBoard.new()
	board._rebuild()
	board._set_tab("shop")
	var ids: Array = MissionBoard.shop_ids(gs.player, data())  # WU-742: rows up to one rank ahead
	var buttons := board.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return ids.has(String(b.name)))
	assert_eq(buttons.size(), ids.size())
	assert_eq(board._selected, "qi_gathering_pill", "first affordable item is preselected")
	assert_eq(board._take_button.text, "Buy")
	assert_false(board._take_button.disabled)
	board._act()
	assert_eq(gs.player.item_count("qi_gathering_pill"), 1)
	assert_eq(Sects.contribution_balance(gs.player), 5)
	board._rebuild()
	assert_true(board._take_button.disabled, "cannot afford a second pill")
	assert_true(board._status.text.contains("contribution"), board._status.text)
	board._select("manual_flowing_water")
	assert_true(board._status.text.contains(data().sects["azure_cloud_sect"].rank_name(1)), board._status.text)
	board._set_tab("missions")
	assert_eq(board._take_button.text, "Take mission")
	board.free()


func test_treasury_is_empty_for_rogues() -> void:
	var gs := _root().get_node("GameState")
	gs.start_session(new_character())
	var board := MissionBoard.new()
	board._rebuild()
	board._set_tab("shop")
	assert_eq(board._selected, "")
	assert_false(board._take_button.visible)
	board.free()


func test_danger_text_warns_about_forced_fights() -> void:
	assert_eq(MissionBoard.danger_text(""), "")
	assert_eq(MissionBoard.danger_text("Weak"), "Danger: Weak.")
	assert_true(MissionBoard.danger_text("Deadly").contains("always fought"))
	assert_eq(UIStyle.danger_color("Deadly"), UIStyle.DANGER_COLORS["Deadly"])
	assert_eq(UIStyle.danger_color("nonsense"), Color.WHITE)


func test_board_shows_colored_danger_for_fight_missions() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	gs.start_session(c)
	var board := MissionBoard.new()
	board._fold_open = true  # WU-854: Deadly rows sit behind the fold
	board._rebuild()
	var fights := 0
	for mission_id in Sects.available_missions(gs.player, data()):
		var b := board._list.get_node(NodePath(mission_id)) as Button
		var danger := Sects.mission_danger(gs.player, data(), mission_id)
		if danger == "":
			assert_false(String(b.get_meta("label")).contains("["), String(b.get_meta("label")))
			continue
		fights += 1
		var text := _without_pay(String(b.get_meta("label"))).get_slice(" · fair at ", 0).get_slice(", close: ", 0).trim_suffix("]") + "]"  # SIM-381: an Easy row may carry a cost clause; SIM-197: Deadly rows may end with " · fair at <Stage>"; WU-751: and the pay
		var lbl := String(b.get_meta("label"))
		var word_ok := lbl.contains("[%s, " % ("Easy" if danger == "Weak" else danger)) or lbl.contains("[Fair, ")  # WU-841: costly Easy reads Fair
		assert_true(word_ok and (text.ends_with(" in 100]") or text.ends_with(" in 100, to the death]")), lbl)
		assert_eq(b.get_theme_color("font_color"), UIStyle.row_danger_color(danger))
		board._select(mission_id)
		assert_true(board._danger.visible)
		assert_true(board._danger.text.begins_with(MissionBoard.danger_text(danger)), board._danger.text)  # WU-752 adds fair-at lines after it
	assert_gt(fights, 0, "the sect posts at least one fight")
	board._select("gather_spirit_herbs")
	assert_false(board._danger.visible, "a gathering mission has no foe")
	board.free()
	gs.end_session()


## WU-088: a lost fight shows its cooldown reason, then a "you lost" line once offered again.
func test_board_remembers_a_lost_fight() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	c.stage = 5
	gs.start_session(c)
	var id := "cull_mist_wolves"
	assert_eq(MissionBoard.loss_text(gs.player, id), "")
	Sects.fail_mission(gs.player, data(), id)
	var board := MissionBoard.new()
	board._rebuild()
	board._select(id)
	assert_true(board._status.text != "", "cooldown reason shown")
	assert_false(board._danger.text.contains("You lost"), "only once offered again")
	gs.player.age_days += maxi(data().sect_mission_loss_cooldown_days, int(data().sect_missions[id].get("cooldown_days", 0))) + 1
	board._show_details()
	assert_true(board._danger.text.contains("You lost this fight"), "%s | %s | %d" % [board._danger.text, Sects.check_mission(gs.player, data(), id, gs.world_flags), Sects.last_loss_days_ago(gs.player, id)])
	assert_true(board._danger.text.begins_with("Danger:"), "the danger rating stays")
	board.free()
	gs.end_session()


## G-011b: the Rank tab shows requirements, stipend and duty, and the trial.
func test_rank_tab_shows_requirements_and_trial() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	gs.start_session(c)
	give_rank_one_trial(gs.data, "azure_cloud_sect")  # SECT-050: the real rank 1 has no trial (see the by_contest test below)
	var sect: SectDef = gs.data.sects[c.sect["id"]]
	var board := MissionBoard.new()
	board._set_tab("rank")
	var ranks := board._list.get_children().filter(func(n: Node) -> bool: return n is Button)
	assert_eq(ranks.size(), sect.ranks.size())
	assert_eq(board._selected, "rank_1", "the next rank is preselected")
	assert_true(board._requirements.text.contains("Trial: defeat"), board._requirements.text)
	assert_true(board._rewards.text.contains("Stipend:"), board._rewards.text)
	assert_true(board._take_button.visible and board._take_button.disabled, "not enough contribution yet")
	assert_true(board._status.text.contains("contribution"), board._status.text)
	c.sect["contribution"] = int(sect.ranks[1]["contribution"])
	board._rebuild()
	assert_false(board._take_button.disabled, board._status.text)
	board._select("rank_0")
	assert_false(board._take_button.visible, "no trial for the rank you hold")
	assert_eq(board._status.text, "You hold this rank.")
	board._select("rank_2")
	assert_true(board._status.text.begins_with("Reach "), board._status.text)
	board.free()
	restore_rank_one_contest(gs.data, "azure_cloud_sect")
	gs.end_session()


## SECT-050: rank 1 is won at the outer contest: the Rank tab names it and offers no trial button.
func test_rank_tab_shows_contest_rank() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	gs.start_session(c)
	var board := MissionBoard.new()
	board._set_tab("rank")
	assert_eq(board._selected, "rank_1")
	assert_true(board._requirements.text.contains("Win the outer-sect contest (March)"), board._requirements.text)
	assert_false(board._requirements.text.contains("contribution"), board._requirements.text)
	assert_false(board._take_button.visible, "no trial button for a contest rank")
	assert_eq(board._status.text, "Inner Disciple is won at the outer-sect contest.")
	board.free()
	gs.end_session()


func test_rank_text_helpers() -> void:
	var c := _disciple()
	var d := data()
	var sect: SectDef = d.sects[c.sect["id"]]
	var lines := MissionBoard.rank_requirement_lines(c, d, 2)
	assert_true(lines[0].begins_with("0 / %d" % int(sect.ranks[2]["contribution"])), lines[0])
	assert_true(lines[1].begins_with("Realm: "), lines[1])
	var benefits := MissionBoard.rank_benefit_lines(d, sect.id, 0)
	assert_eq(benefits, PackedStringArray(["Stipend: none", "Monthly duty: none"]))
	var core := MissionBoard.rank_benefit_lines(d, "azure_cloud_sect", 2)
	assert_true(core[0].contains("1 Qi Gathering Pill a month"), core[0])
	d.sects["azure_cloud_sect"].ranks[2]["stipend"]["items"]["qi_gathering_pill"] = 2
	assert_true(MissionBoard.rank_benefit_lines(d, "azure_cloud_sect", 2)[0].contains("2 Qi Gathering Pills a month"))
	assert_eq(MissionBoard.duty_text(c, d), "Your rank owes no monthly duty.")
	c.sect["rank"] = 1
	c.sect["month_earned"] = 10
	assert_true(MissionBoard.duty_text(c, d).begins_with("Duty this month: 10 / "), MissionBoard.duty_text(c, d))


func test_sect_hall_offers_promotion_trial() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	gs.start_session(c)
	var hall: Node = load("res://src/world/interactables/sect_hall.gd").new()
	assert_true(hall.trial_option().is_empty(), "SECT-050: rank 1 is won at the contest, so the hall offers no trial")
	give_rank_one_trial(gs.data, "azure_cloud_sect")
	var trial: Dictionary = hall.trial_option()
	assert_true(String(trial["label"]).begins_with("Attempt the trial for "), trial["label"])
	assert_true(trial["disabled"])
	c.sect["contribution"] = 100000
	assert_false(hall.trial_option()["disabled"])
	hall.free()
	restore_rank_one_contest(gs.data, "azure_cloud_sect")
	gs.end_session()


func test_sect_call_mission_is_listed_first_with_days_left() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	c.stage = 8
	gs.start_session(c)
	gs.world_flags["sect_call_azure_cloud_sect"] = true
	gs.world_flags["sect_call_day_azure_cloud_sect"] = GameClock.total_days
	var board := MissionBoard.new()
	board._rebuild()
	var first := board._list.get_child(0) as Button
	assert_eq(String(first.name), "answer_azure_call")
	assert_true(String(first.get_meta("label")).contains("%d days left" % SectFactions.CALL_DAYS), String(first.get_meta("label")))
	board.free()


func test_call_days_left_helper() -> void:
	var flags := {"sect_call_x": true, "sect_call_day_x": 100}
	assert_eq(SectFactions.call_days_left(flags, "x", 110), SectFactions.CALL_DAYS - 10)
	assert_eq(SectFactions.call_days_left(flags, "x", 100 + SectFactions.CALL_DAYS + 5), 0)
	assert_eq(SectFactions.call_days_left(flags, "y", 110), -1)
	assert_eq(SectFactions.call_days_left({}, "x", 110), -1)
	assert_eq(SectFactions.call_mission_id(data(), "azure_cloud_sect"), "answer_azure_call")


func test_danger_text_risky_warns_to_prepare() -> void:
	assert_true(MissionBoard.danger_text("Risky").contains("probably win, but a loss is likely enough to prepare for."))
	assert_false(MissionBoard.danger_text("Risky").contains("no slipping away"))


## WU-107: the "you lost this fight" line fades after LOSS_MEMORY_DAYS and a win clears it.
func test_loss_text_fades_and_a_win_clears_it() -> void:
	var c := _disciple()
	var id := "cull_mist_wolves"
	assert_eq(MissionBoard.loss_text(c, id), "", "never lost")
	c.mission_losses[id] = c.age_days - 10
	assert_true(MissionBoard.loss_text(c, id).contains("You lost this fight"), "10 days ago")
	c.mission_losses[id] = c.age_days - MissionBoard.LOSS_MEMORY_DAYS
	assert_true(MissionBoard.loss_text(c, id) != "", "still remembered on the last day")
	c.mission_losses[id] = c.age_days - (MissionBoard.LOSS_MEMORY_DAYS + 1)
	assert_eq(MissionBoard.loss_text(c, id), "", "61 days ago")
	c.mission_losses[id] = c.age_days - 40
	assert_true(MissionBoard.loss_text(c, id) != "", "40 days ago")
	c.stage = 5
	var d := data()
	for item_id: String in d.sect_missions[id].get("requires", {}).get("items", {}):
		c.add_item(item_id, 99)
	var result := Sects.complete_mission(c, d, id, {})
	assert_true(result["ok"], str(result["reason"]))
	assert_eq(MissionBoard.loss_text(c, id), "", "a won retry clears it")


## WU-126: takeable fights come first by rating, then other takeable missions, then unavailable ones.
func test_ordered_puts_fair_fights_first_and_unavailable_last() -> void:
	var c := _disciple()
	c.stage = 5
	var d := data()
	var ids := Sects.available_missions(c, d, {})
	# Make one mission unavailable (on cooldown after a loss).
	var lost := "cull_mist_wolves"
	assert_true(ids.has(lost))
	Sects.fail_mission(c, d, lost)
	var out := MissionBoard.ordered(c, d, {}, ids)
	assert_eq(out.size(), ids.size(), "nothing dropped")
	assert_true(Sects.check_mission(c, d, lost, {}) != "", "the lost fight is on cooldown")
	var ratings := ["Weak", "Even", "Risky", "Dangerous", "Deadly"]
	var phase := 0 # 0 = takeable fights, 1 = takeable others, 2 = unavailable
	var last_rating := 0
	for id in out:
		var takeable := Sects.check_mission(c, d, id, {}) == ""
		var rating := ratings.find(Sects.mission_danger(c, d, id))
		var group := 3 if not takeable else (0 if rating >= 0 and rating < 4 else (2 if rating == 4 else 1))  # WU-841: Deadly after non-fights
		assert_true(group >= phase, "group order at %s" % id)
		if group > phase:
			phase = group
			last_rating = 0
		if group == 0:
			assert_true(rating >= last_rating, "rating order at %s" % id)
			last_rating = rating
	assert_eq(MissionBoard.ordered(c, d, {}, [] as Array[String]).size(), 0)


## WU-189: a nearly empty artifact warns before a risky lethal mission fight.
func test_low_artifact_warns_on_risky_lethal_missions() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	gs.start_session(c)
	var d := data()
	var lethal_id := ""
	var weak_id := ""
	for id in d.sect_missions:
		var eid := String(d.sect_missions[id].get("enemy", ""))
		if eid == "" or not d.enemies.has(eid):
			continue
		if bool(d.enemies[eid].get("lethal", false)) and lethal_id == "":
			lethal_id = id
		elif not bool(d.enemies[eid].get("lethal", false)) and weak_id == "":
			weak_id = id
	assert_true(lethal_id != "")
	var board := MissionBoard.new()
	var p: CharacterData = gs.player
	p.artifact_lives = 1
	var enemy: Dictionary = d.enemies[String(d.sect_missions[lethal_id]["enemy"])]
	var saved := enemy.duplicate()
	enemy["realm"] = "void_refinement"
	enemy["stage"] = 3
	assert_true(["Risky", "Dangerous", "Deadly"].has(Sects.mission_danger(p, d, lethal_id)))
	assert_true(MissionBoard.low_artifact_warning(p, d, lethal_id).contains("holds 1 life"))
	p.artifact_lives = 0
	assert_true(MissionBoard.low_artifact_warning(p, d, lethal_id).contains("holds no lives"))
	p.artifact_lives = 1
	board._rebuild()
	var row := board._list.get_node_or_null(NodePath(lethal_id)) as Button
	if row != null:
		assert_true(_without_pay(String(row.get_meta("label"))).ends_with(" !"), String(row.get_meta("label")))
		board._select(lethal_id)
		assert_true(board._danger.text.contains("Creation Artifact"), board._danger.text)
	p.artifact_lives = 3
	assert_eq(MissionBoard.low_artifact_warning(p, d, lethal_id), "")
	p.artifact_lives = 1
	for k in saved:
		enemy[k] = saved[k]
	enemy["realm"] = "mortal"
	enemy["stage"] = 0
	enemy["hp"] = -1000
	assert_eq(MissionBoard.low_artifact_warning(p, d, lethal_id), "", "a Weak fight does not warn")
	for k in saved:
		enemy[k] = saved[k]
	board.free()
	gs.end_session()


## WU-291: exactly one mission wears " (best pay)", and none when all are on cooldown.
func test_best_pay_mark_on_exactly_one_mission() -> void:
	var c := _disciple()
	c.stage = 2
	var d := data()
	var ids := Sects.available_missions(c, d, {})
	var best := Guidance.best_mission(c, d, {})
	assert_true(best != "", "a ready mission exists")
	var marked: Array[String] = []
	for id in ids:
		if MissionBoard.label_for(c, d, id, "", -1, best).contains(" (best pay)"):
			marked.append(id)
	assert_eq(marked, [best] as Array[String])
	for id in ids:
		c.mission_cooldowns[id] = 999999
	var none := Guidance.best_mission(c, d, {})
	assert_eq(none, "")
	for id in ids:
		assert_false(MissionBoard.label_for(c, d, id, "", -1, none).contains(" (best pay)"), id)


## WU-291 review: the best-pay mission is preselected even when another ready mission is listed above it.
func test_best_pay_mission_preselected_below_the_top() -> void:
	var gs := _root().get_node("GameState")
	var d := data()
	var c := _disciple()
	gs.start_session(c)
	var found := false
	for stage in range(0, 9):
		gs.player.stage = stage
		var ids := MissionBoard.ordered(gs.player, d, gs.world_flags, Sects.available_missions(gs.player, d, gs.world_flags))
		var best := Guidance.best_mission(gs.player, d, gs.world_flags)
		if best == "" or ids.is_empty() or ids[0] == best:
			continue
		found = true
		var board := MissionBoard.new()
		board._rebuild()
		assert_eq(board._selected, best, "stage %d" % stage)
		board.free()
		break
	assert_true(found, "some stage lists a ready mission above the best-pay one")
	gs.end_session()


## WU-306: a deliver mission short on items shows x/y in the list and where the item grows.
func test_deliver_mission_shows_item_progress() -> void:
	var d := data()
	var c := _disciple()
	c.stage = 3
	c.add_item("spirit_herb", 1)
	var label := MissionBoard.label_for(c, d, "herb_hall_tithe", "", -1, "")
	assert_true(label.contains("(1/3)"), label)
	var lines := MissionBoard.requirement_lines(c, d, d.sect_missions["herb_hall_tithe"], d.start_region)
	assert_true(lines[0].begins_with("1 / 3"), lines[0])
	assert_true(lines[0].contains("grows at") == (Guidance.gather_place_for(c, d, d.start_region, "spirit_herb") != ""), lines[0])
	c.add_item("spirit_herb", 2)
	assert_false(MissionBoard.label_for(c, d, "herb_hall_tithe", "", -1, "").contains("/3)"))
	assert_false(MissionBoard.requirement_lines(c, d, d.sect_missions["herb_hall_tithe"], d.start_region)[0].contains("grows at"))


func test_coloured_requirement_lines_mark_met_and_unmet_differently() -> void:
	var d := data()
	var c := _disciple()
	var mission: Dictionary = d.sect_missions["herb_hall_tithe"]
	c.add_item("spirit_herb", 1)
	var unmet := MissionBoard.coloured_requirement_lines(c, d, mission, MissionBoard.requirement_lines(c, d, mission, d.start_region))[0]
	c.add_item("spirit_herb", 2)
	var met := MissionBoard.coloured_requirement_lines(c, d, mission, MissionBoard.requirement_lines(c, d, mission, d.start_region))[0]
	assert_true(unmet.begins_with("[color=#%s]" % UIStyle.danger_color("Deadly").to_html(false)), unmet)
	assert_true(met.begins_with("[color=#%s]" % MissionBoard.REQ_MET_COLOR.to_html(false)), met)


func test_shop_detail_lines_say_what_qi_is_worth() -> void:
	var c := new_character()
	var pill := "\n".join(MissionBoard.shop_detail_lines(c, data(), "superior_qi_gathering_pill", "qingshi_village", {}))
	assert_true(pill.contains("of meditation"), pill)
	var talisman := "\n".join(MissionBoard.shop_detail_lines(c, data(), "golden_bell_talisman", "qingshi_village", {}))
	assert_false(talisman.contains("meditation"), talisman)


func test_shop_label_marks_the_breakthrough_pill() -> void:
	var d := data()
	var c := _disciple()
	c.realm_index = 1
	c.stage = 6
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 300, "spent": 0}
	var pill := MissionBoard.breakthrough_pill_id(c, d)
	assert_eq(pill, "foundation_establishment_pill")
	assert_eq(MissionBoard.shop_label(c, d, pill), "Foundation Establishment Pill (250) (your breakthrough)")
	for entry: Dictionary in Sects.shop_items(c, d):
		if String(entry["item_id"]) != pill:
			assert_false(MissionBoard.shop_label(c, d, String(entry["item_id"])).contains("your breakthrough"))
	c.stage = 1
	assert_eq(MissionBoard.breakthrough_pill_id(c, d), "")
	assert_false(MissionBoard.shop_label(c, d, pill).contains("your breakthrough"))


func test_board_opens_on_the_treasury_when_the_claim_goal_is_up() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	c.realm_index = 1
	c.stage = 6
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 300, "spent": 0}
	gs.start_session(c)
	var board := MissionBoard.new()
	board.open()
	assert_eq(board._tab, "shop")
	assert_eq(board._selected, "foundation_establishment_pill")
	board.free()
	gs.end_session()


## WU-368: claiming a manual offers "Learn it now" (and, for a faster method, "Set it as your main method").
func _treasury_board(c: CharacterData) -> MissionBoard:
	var gs := _root().get_node("GameState")
	gs.start_session(c)
	gs.pending_event = ""
	var board := MissionBoard.new()
	_root().add_child(board)
	board._set_tab("shop")
	return board


func test_treasury_learn_button_learns_manual() -> void:
	var c := _disciple()
	c.sect["contribution"] = 100
	var board := _treasury_board(c)
	board._select("manual_stone_skin")
	assert_false(board._offer_button.visible)
	board._act()
	assert_true(board._offer_button.visible)
	assert_true(board._offer_button.text.contains("Stone Skin Tempering"), board._offer_button.text)
	board._offer_button.pressed.emit()
	assert_true(Techniques.knows(c, "stone_skin"))
	assert_false(board._offer_button.visible)
	board.free()
	_root().get_node("GameState").end_session()


func test_treasury_offer_drops_on_other_selection() -> void:
	var c := _disciple()
	c.sect["contribution"] = 100
	var board := _treasury_board(c)
	board._select("manual_stone_skin")
	board._act()
	assert_true(board._offer_button.visible)
	board._select("qi_gathering_pill")
	assert_false(board._offer_button.visible)
	board.free()
	_root().get_node("GameState").end_session()


func test_treasury_faster_method_sets_main() -> void:
	var c := _disciple()
	c.sect["rank"] = 1
	c.sect["contribution"] = 1000
	c.spiritual_roots = {}
	c.techniques.erase("azure_cloud_heart_sutra")
	# A real main method already (learning the first one replaces the starter by itself, so no "Set" button then).
	c.techniques["verdant_spring_method"] = {"level": 1, "xp": 0.0}
	c.main_method = "verdant_spring_method"
	assert_true(Techniques.method_rate_of(c, data(), "azure_cloud_heart_sutra") > Techniques.method_rate_of(c, data(), "verdant_spring_method"))
	var board := _treasury_board(c)
	board._select("manual_azure_cloud_heart")
	board._act()
	assert_true(board._offer_button.text.begins_with("Learn"), board._offer_button.text)
	board._offer_button.pressed.emit()
	assert_true(Techniques.knows(c, "azure_cloud_heart_sutra"))
	assert_true(board._offer_button.visible)
	assert_true(board._offer_button.text.begins_with("Set"), board._offer_button.text)
	board._offer_button.pressed.emit()
	assert_eq(Techniques.main_method(c, data()), "azure_cloud_heart_sutra")
	board.free()
	_root().get_node("GameState").end_session()


## WU-742: the treasury lists rows up to one rank above yours; the next rank's rows come last, greyed and labelled.
func test_shop_ids_show_next_rank_rows_only() -> void:
	var c := _disciple()
	c.spiritual_roots = {}
	var ids := MissionBoard.shop_ids(c, data())
	assert_true(ids.has("qi_gathering_pill"))
	assert_true(ids.has("manual_azure_cloud_heart"), "rank 1 row shown to a rank-0 member")
	assert_false(ids.has("azure_guard_robe"), "rank 2 rows stay hidden")
	var last_now := -1
	var first_ahead := ids.size()
	for i in ids.size():
		var min_rank := int(Sects.shop_entry(c, data(), ids[i]).get("min_rank", 0))
		if min_rank == 0:
			last_now = i
		else:
			first_ahead = mini(first_ahead, i)
	assert_true(last_now < first_ahead, "claimable rows come first")
	assert_eq(ids[first_ahead], "manual_azure_cloud_heart", "the faster method leads the next rank's rows")
	assert_eq(MissionBoard.shop_label(c, data(), "manual_azure_cloud_heart"), "Manual: Azure Cloud Heart Sutra (700) - Rank 1")
	assert_true(ShopScreen.row_fits(MissionBoard.shop_label(c, data(), "manual_azure_cloud_heart")), "WU-747: the next-rank row fits the list")
	assert_true(Sects.check_purchase(c, data(), "manual_azure_cloud_heart") != "")
	c.sect["rank"] = 1
	assert_true(MissionBoard.shop_ids(c, data()).has("azure_guard_robe"))
	assert_false(MissionBoard.shop_ids(c, data()).has("recipe_heaven_earth_spirit_array"))
	assert_false(MissionBoard.shop_label(c, data(), "manual_azure_cloud_heart").contains("Rank 1 ("))


func test_mission_row_shows_pay_and_rewards_lead_with_it() -> void:  # WU-751
	var c := _disciple()
	for id in data().sect_missions:
		var m: Dictionary = data().sect_missions[id]
		var pay := int(m.get("contribution", 0))
		var row := MissionBoard.label_for(c, data(), id, "", 0, "")
		if pay > 0:
			assert_true(row.contains("  +%d" % pay), row)
			assert_eq(MissionBoard.reward_lines(c, data(), m)[0], "+%d contribution" % pay)
		else:
			assert_false(row.contains("  +"), row)
		var name_pay: String = String(m["name"]) + ("  +%d" % pay)
		assert_true(ShopScreen.row_fits(name_pay), "pay stays visible: " + row)
		assert_true(row.contains("+%d" % pay) if pay > 0 else true, row)


func _without_pay(row: String) -> String:
	var rx := RegEx.create_from_string("  \\+\\d+")
	return rx.sub(row, "", false)


## WU-752: a Deadly row that is over the list width drops the fair-at suffix and "to the death", keeping pay and odds.
func test_long_deadly_row_drops_fair_suffix() -> void:
	var c := _disciple()
	c.realm_index = 0
	c.stage = 0
	var seen := false
	for id: String in data().sect_missions:
		if Sects.mission_danger(c, data(), id) != "Deadly":
			continue
		var label := MissionBoard.label_for(c, data(), id, "", -1, "")
		var full := String(data().sect_missions[id]["name"]) + "  [" + UIStyle.odds_text(c, data(), data().enemies[String(data().sect_missions[id]["enemy"])], true) + "]" + Guidance.fair_from_suffix(c, data(), data().enemies[String(data().sect_missions[id]["enemy"])])
		if ShopScreen.row_fits(full + "  +999", ShopScreen.LIST_WIDTH - MissionBoard.LIST_WIDTH):
			continue
		seen = true
		assert_false(label.contains("fair at"), label)
		assert_false(label.contains("to the death"), label)
		assert_true(label.contains("+%d" % int(data().sect_missions[id]["contribution"])), label)
		assert_true(label.contains(" in 100"), label)
	assert_true(seen, "some Deadly mission row is too long for the list")


## WU-770: rows read as columns: name part, short odds tag, pay.
func test_row_parts_split_name_odds_pay() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	gs.start_session(c)
	var fights := 0
	var no_fight := 0
	for mission_id in Sects.available_missions(gs.player, data()):
		var parts := MissionBoard.row_parts(gs.player, data(), mission_id, "", -1, mission_id)
		assert_true(bool(parts["best"]))
		assert_false(String(parts["name"]).contains("["), String(parts["name"]))
		assert_false(String(parts["name"]).contains("best pay"))
		var pay := int(data().sect_missions[mission_id].get("contribution", 0))
		assert_eq(String(parts["pay"]), "+%d" % pay if pay > 0 else "")
		if Sects.mission_danger(gs.player, data(), mission_id) == "":
			assert_eq(String(parts["odds"]), "")
			no_fight += 1
		else:
			var odds := String(parts["odds"]).trim_suffix(" !")
			assert_true(odds == "Deadly" or (odds.split(" ").size() == 2 and odds.split(" ")[1].is_valid_int()), odds)  # WU-841
			assert_false(odds.contains("in 100"))
			fights += 1
	assert_gt(fights, 0)
	assert_gt(no_fight, 0)
	gs.end_session()


func test_check_mark_is_a_control() -> void:
	var tick := UIStyle.check_mark(true)
	var cross := UIStyle.check_mark(false)
	assert_true(tick is Control and cross is Control)
	assert_gt(tick.custom_minimum_size.x, 0.0)
	tick.free()
	cross.free()


## WU-822: the list viewport is a whole number of rows tall.
func test_list_height_is_whole_rows() -> void:
	assert_eq(MissionBoard.LIST_ROWS_HEIGHT, 10 * 34 + 9 * 4)


func test_deadly_fights_sort_after_doable_and_tag_has_no_zero() -> void:  # WU-841
	var gs := _root().get_node("GameState")
	var c := _disciple()
	var d := data()
	var ids := Sects.available_missions(c, d, {})
	var out := MissionBoard.ordered(c, d, {}, ids)
	var seen_deadly := false
	for id in out:
		if Sects.check_mission(c, d, id, {}) != "":
			continue
		var deadly := Sects.mission_danger(c, d, id) == "Deadly"
		if deadly:
			seen_deadly = true
		else:
			assert_true(not seen_deadly, "a doable row after a Deadly fight: %s" % id)
		var parts := MissionBoard.row_parts(c, d, id, "", -1, id)
		assert_true(not String(parts["odds"]).ends_with(" 0"), "odds tag %s" % parts["odds"])


## WU-854: Deadly fights fold into one bottom row; greyed rows say why.
func test_deadly_missions_fold_and_greyed_rows_give_reasons() -> void:
	var gs := _root().get_node("GameState")
	var c := _disciple()
	gs.start_session(c)
	var board := MissionBoard.new()
	board._rebuild()
	var ids := Sects.available_missions(gs.player, data(), gs.world_flags)
	var deadly := MissionBoard.deadly_ids(gs.player, data(), ids)
	assert_false(deadly.is_empty(), "a QR1 disciple has Deadly fights on the board")
	for mission_id in deadly:
		assert_true(board._list.find_child(mission_id, true, false) == null, "%s is folded" % mission_id)
	var fold := board._list.find_child(MissionBoard.FOLD_ID, true, false) as Button
	assert_true(fold != null)
	assert_true(fold.text.contains("(%d)" % deadly.size()), fold.text)
	assert_eq(board._list.get_children().back(), fold, "the fold row is last")
	fold.pressed.emit()
	assert_true(board._list.find_child(deadly[0], true, false) != null, "pressing the fold opens it")
	assert_eq(board._selected, MissionBoard.FOLD_ID, "focus stays on the fold row")
	board._toggle_fold()
	assert_true(board._list.find_child(deadly[0], true, false) == null, "a second press folds it")
	board.free()
	var herbs := MissionBoard.unmet_reason(gs.player, data(), "gather_spirit_herbs", gs.world_flags)
	assert_true(herbs.begins_with("need "), herbs)
	assert_true(not MissionBoard.name_part(gs.player, data(), "gather_spirit_herbs", "", -1, gs.world_flags).contains("need"), "WU-856: the need is the caption, not the name")
	assert_true(MissionBoard.caption_for(gs.player, data(), "gather_spirit_herbs", gs.world_flags).begins_with(herbs))
	assert_true(MissionBoard.caption_for(gs.player, data(), "gather_spirit_herbs", gs.world_flags).contains("(have "))
	var row_board := MissionBoard.new()
	row_board._rebuild()
	var herb_row := row_board._list.find_child("gather_spirit_herbs", true, false)
	if herb_row != null:
		var title := herb_row.find_child("NameCol", true, false) as Label
		assert_eq(title.autowrap_mode, TextServer.AUTOWRAP_OFF, "WU-856: the title never wraps")
		assert_false(title.text.contains("\n"))
		var outer := title.get_parent().get_parent() as VBoxContainer
		assert_eq(outer.anchor_bottom, 1.0, "WU-860: the row's content fills it so a one-line title centres")
		assert_eq(outer.alignment, BoxContainer.ALIGNMENT_CENTER)
		var cap := herb_row.find_child("CaptionCol", true, false) as Label
		assert_true(cap != null and cap.text.contains("need"), "the caption names the need")
	row_board.free()


func test_treasury_rows_show_icon_name_and_cost() -> void:
	var c := _disciple()
	c.sect["contribution"] = 20
	var board := _treasury_board(c)
	var row := board._list.find_child("qi_gathering_pill", true, false) as Button
	assert_true(row != null, "pill row")
	var icon := row.find_child("RowIcon", true, false) as TextureRect
	assert_true(icon != null, "row icon")
	assert_true(icon.texture != null, "the pill has a sprite")
	assert_eq((row.find_child("CostCol", true, false) as Label).text, "15 contrib.")
	assert_false((row.find_child("NameCol", true, false) as Label).text.contains("(15)"), "cost is its own column")
	assert_true(String(row.get_meta("label")).contains("(15)"), "full label kept")
	board.free()


func test_treasury_detail_has_icon_description_and_carry_count() -> void:
	var c := _disciple()
	c.sect["contribution"] = 40
	c.add_item("qi_gathering_pill", 2)
	var board := _treasury_board(c)
	board._select("qi_gathering_pill")
	assert_true(board._icon.visible and board._icon.texture != null, "64 px icon in the header")
	assert_eq(board._icon.custom_minimum_size, Vector2(64, 64))
	assert_true(board._info.text.contains("you carry 2"), board._info.text)
	assert_eq(board._description.text, String(data().items["qi_gathering_pill"]["description"]))
	board._set_tab("missions")
	assert_false(board._icon.visible, "no icon on the missions tab")
	board.free()


func test_treasury_unaffordable_buy_names_shortfall() -> void:
	var c := _disciple()
	c.sect["contribution"] = 5
	var board := _treasury_board(c)
	board._select("qi_gathering_pill")
	assert_true(board._take_button.disabled)
	assert_eq(board._take_button.text, "Buy (need 10 more contribution)")
	board.free()


func test_treasury_tab_fits_the_screen() -> void:
	var c := _disciple()
	c.sect["contribution"] = 20
	var board := _treasury_board(c)
	await (Engine.get_main_loop() as SceneTree).process_frame
	await (Engine.get_main_loop() as SceneTree).process_frame
	var bottom := board._take_button.get_global_rect().end.y
	assert_true(bottom <= 800.0, "Buy button bottom %s" % bottom)
	assert_true(board._close_button.get_global_rect().end.y <= 800.0, "Close button fits")
	board.free()


func test_delivery_row_shows_item_icon_and_green_have_when_enough() -> void:
	var c := _disciple()
	c.stage = 3
	var parts := MissionBoard.need_parts(c, data(), "herb_hall_tithe")
	assert_eq(parts["item"], "spirit_herb")
	assert_false(bool(parts["enough"]))
	assert_true(String(parts["text"]).begins_with("need 3 "), String(parts["text"]))
	assert_true(MissionBoard.need_parts(c, data(), "no_such_mission").is_empty())
	var board := MissionBoard.new()
	var row_parts := MissionBoard.row_parts(c, data(), "herb_hall_tithe", "", -1, "")
	var row := Button.new()
	board.add_child(row)
	board._columnise(row, row_parts, false)
	assert_true(row.find_child("NeedIcon", true, false) is TextureRect, "a delivery row has a TextureRect")
	assert_eq((row.find_child("HaveCol", true, false) as Label).get_theme_color("font_color"), UIStyle.ROW_DIM)
	c.add_item("spirit_herb", 3)
	var row2 := Button.new()
	board.add_child(row2)
	board._columnise(row2, MissionBoard.row_parts(c, data(), "herb_hall_tithe", "", -1, ""), true)
	var have := row2.find_child("HaveCol", true, false) as Label
	assert_true(have != null and have.get_theme_color("font_color").g > 0.8 and have.get_theme_color("font_color").r < 0.6, "green when enough")
	board.free()


## WU-877: the need caption keeps its width, a gather row gets the icon too, an item reward shows once.
func test_need_caption_has_width_and_item_reward_shows_once() -> void:
	var c := _disciple()
	var gather := MissionBoard.need_parts(c, data(), "gather_spirit_herbs")
	assert_false(gather.is_empty(), "a gather mission that needs items gets the icon row")
	var board := MissionBoard.new()
	var row := Button.new()
	board.add_child(row)
	board._columnise(row, MissionBoard.row_parts(c, data(), "gather_spirit_herbs", "", -1, ""), true)
	var cap := row.find_child("CaptionCol", true, false) as Label
	assert_true(cap != null and cap.size_flags_horizontal & Control.SIZE_EXPAND_FILL != 0, "caption expands")
	assert_true(cap.text.begins_with("need "), cap.text)
	var mission: Dictionary = data().sect_missions["gather_spirit_herbs"]
	for line in MissionBoard.reward_lines(c, data(), mission, true):
		assert_false(line.contains("Spirit Stone"), "the icon row names the stones: " + line)
	assert_true(Array(MissionBoard.reward_lines(c, data(), mission)).any(func(l: String) -> bool: return l.contains("Spirit Stone")))
	board._fill_reward_icons(mission["rewards"]["items"])
	var count := board.find_child("RewardCount", true, false) as Label
	assert_true(count.text.contains("Spirit Stone"), count.text)
	board.free()


func test_itemless_deliver_reads_duty() -> void:
	var m: Dictionary = data().sect_missions["sweep_the_cloud_stair"]
	assert_true(MissionBoard.info_text(_disciple(), data(), m).begins_with("Duty"))
	var g: Dictionary = data().sect_missions["deliver_cold_iron"]
	assert_true(MissionBoard.info_text(_disciple(), data(), g).begins_with("Delivery"))
	assert_eq(MissionBoard.kind_label({"kind": "gather"}), "Gathering")
	for id in data().sect_missions:
		var mm: Dictionary = data().sect_missions[id]
		if mm.get("kind", "") == "deliver" and (mm.get("requires", {}) as Dictionary).get("items", {}).is_empty():
			assert_eq(MissionBoard.kind_label(mm), "Duty", id)
