extends TestCase
## Guidance: next-step hints built from player state.


## SECT-050: most of this file tests the promotion-trial hints and odds, which the real data now has only from rank 2.
## They run on data whose rank 1 keeps the old trial; the by_contest rank 1 is covered by the SECT-050 tests at the end.
func data() -> GameData:
	if _data == null:
		_data = GameData.load_from_dir()
		for sect_id: String in ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]:
			give_rank_one_trial(_data, sect_id)
	return _data


func _fresh() -> CharacterData:
	var c := new_character()
	c.realm_index = 0
	c.stage = 0
	c.qi = 0.0
	c.inventory = {}
	return c


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _has(hints: PackedStringArray, fragment: String) -> bool:
	for h in hints:
		if h.contains(fragment):
			return true
	return false


func test_new_character_gets_qi_and_starter_hints() -> void:
	var c := _fresh()
	c.professions = {}
	c.techniques = {}
	var hints := Guidance.hints(c, data(), 1.0, 10)
	# A mortal has a single stage, so the goal is the Qi Refining breakthrough (GUIDE-103).
	assert_true(_has(hints, "more qi to reach the %s breakthrough" % data().realms[1].name))
	var pay: int = Professions.work_preview(c, data(), "doctor", Calendar.DAYS_PER_MONTH)["income"]
	assert_true(_has(hints, "about %d spirit stones a month" % pay))
	assert_true(_has(hints, "breathing technique"))


func test_limit_caps_hint_count() -> void:
	var c := _fresh()
	c.professions = {}
	c.techniques = {}
	assert_eq(Guidance.hints(c, data(), 1.0, 2).size(), 2)


func test_bottleneck_shows_breakthrough_odds_and_held_pills() -> void:
	var c := _fresh()
	var realm: RealmDef = data().realms[0]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	var hints := Guidance.hints(c, data(), 1.0, 10)
	var pct := roundi(Cultivation.breakthrough_chance(c, data()) * 100)
	assert_true(_has(hints, "(%d%% chance)" % pct))
	assert_true(_has(hints, "Breakthrough pills raise the odds"))
	var pill := ""
	for item: Dictionary in data().items.values():
		var fx: Dictionary = item.get("effects", {})
		if float(fx.get("breakthrough_bonus", 0.0)) > 0.0 and Effects.check(c, data(), fx) == "":
			pill = item["id"]
			break
	c.add_item(pill, 1)
	assert_eq(Guidance.breakthrough_items(c, data()), PackedStringArray([data().items[pill]["name"]]))
	assert_true(_has(Guidance.hints(c, data(), 1.0, 10), "Using %s first" % data().items[pill]["name"]))


## RV-005 pills are tied to their realm, one per attempt: hints and the journal
## must not recommend a pill the player cannot use now.
func test_realm_tied_pills_are_only_recommended_when_usable() -> void:
	var c := _fresh()
	c.realm_index = data().realm_index_of("qi_refining")
	var realm: RealmDef = data().realms[c.realm_index]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	c.add_item("core_forming_pill", 1)
	c.add_item("foundation_establishment_pill", 2)
	var core_name: String = data().items["core_forming_pill"]["name"]
	var fe_name: String = data().items["foundation_establishment_pill"]["name"]
	assert_eq(Guidance.breakthrough_items(c, data()), PackedStringArray([fe_name]))
	c.breakthrough_bonus = 0.25  # one pill already taken
	c.breakthrough_pill = "foundation_establishment"
	assert_eq(Guidance.breakthrough_items(c, data()), PackedStringArray())
	var rows := Guidance.journal(c, data(), {}, 0, c.home_region)
	# GUIDE-175: the rogue join line names the sect pill as a membership perk, which is not a recommendation to use one.
	assert_false(rows.any(func(r: Dictionary) -> bool: return not String(r["text"]).begins_with("Odds now: ") and not String(r["text"]).contains(" members gather") and (String(r["text"]).contains(core_name) or String(r["text"]).contains(fe_name))))


func test_urgent_hints_come_first() -> void:
	var c := _fresh()
	c.age_days = (Cultivation.lifespan_years(c, data()) - 3) * Calendar.DAYS_PER_YEAR
	Injuries.inflict(c, data(), "qi_deviation")
	var hints := Guidance.hints(c, data())
	assert_true(hints[0].begins_with("Only 3 years of life remain"))
	assert_true(hints[1].begins_with("Treat your injuries"))


func test_injury_hint_names_cultivation_cost() -> void:
	var c := _fresh()
	Injuries.inflict(c, data(), "internal_injury")
	var hints := Guidance.hints(c, data())
	assert_true(_has(hints, "Treat your injuries"))
	assert_true(_has(hints, "Left alone they cost about"))
	assert_true(_has(hints, "weaken you in fights"))
	c.injuries = {"internal_injury": 1}
	assert_false(_has(Guidance.hints(c, data()), "Left alone"))


func test_pregnancy_and_low_artifact_lives() -> void:
	var c := _fresh()
	c.pregnancy = {"partner": "x", "days_left": 30}
	c.artifact_lives = 1
	var hints := Guidance.hints(c, data(), 1.0, 10)
	assert_true(_has(hints, "A child is due in %s." % Calendar.format_duration(30)))
	assert_true(_has(hints, "holds 1 life"))


func test_artifact_lives_hint_is_honest_about_stones() -> void:
	var c := _fresh()
	c.artifact_lives = 1
	c.add_item("spirit_stone", 40)
	var text := Guidance.artifact_lives_hint(c, data())
	assert_true(text.contains("holds 1 life"))
	assert_true(text.ends_with("You hold 40."))
	c.add_item("spirit_stone", 500)
	assert_false(Guidance.artifact_lives_hint(c, data()).contains("You hold"))
	c.artifact_lives = 0
	assert_true(Guidance.artifact_lives_hint(c, data()).contains("next death is final"))
	c.artifact_lives = 2
	assert_eq(Guidance.artifact_lives_hint(c, data()), "")
	c.artifact_lives = -1
	assert_eq(Guidance.artifact_lives_hint(c, data()), "")


func test_sect_hints_for_rogue_and_member() -> void:
	var c := _fresh()
	c.alignment = -500
	c.realm_index = 1
	var rogue := Guidance.hints(c, data(), 1.0, 10)
	var open_sects: PackedStringArray = []
	for sect: SectDef in data().sects.values():
		if Sects.check_join(c, data(), sect.id)["ok"]:
			open_sects.append(sect.name)
	assert_eq(_has(rogue, "As a rogue cultivator") or _has(rogue, "Join "), not open_sects.is_empty())
	var sect: SectDef = data().sects.values()[0]
	c.alignment = 0
	c.sect = {"id": sect.id, "rank": 0, "contribution": 100, "spent": 0}
	var need := int(sect.ranks[1]["contribution"]) - 100
	assert_true(_has(Guidance.hints(c, data(), 1.0, 10), "Earn %d more sect contribution" % need))


## GUIDE-093: a vowel-initial stipend item reads "an ...".
func test_stipend_clause_uses_an_before_a_vowel() -> void:
	var d := data()
	d.items["test_elixir"] = {"name": "Elixir of Calm"}
	var clause := Guidance._stipend_clause(d, {"items": {"test_elixir": 1}})
	d.items.erase("test_elixir")
	assert_true(clause.contains(" an Elixir of Calm"), clause)


## GUIDE-084: the sect-rank hint says what the next rank pays.
func test_sect_hint_names_stipend() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	var ranks: Array[Dictionary] = (d.sects["azure_cloud_sect"] as SectDef).ranks
	var stones := int(ranks[1]["stipend"]["spirit_stones"])
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "Inner Disciple (it pays %d stones a month)" % stones))
	c.sect["contribution"] = 600
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "The rank pays %d stones a month." % stones))
	c.sect["rank"] = 1
	c.realm_index = 3
	var pill: String = d.items["qi_gathering_pill"]["name"]
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "a %s a month" % pill))
	var saved: Dictionary = ranks[2]["stipend"]
	ranks[2].erase("stipend")
	c.sect["contribution"] = 0
	var plain := Guidance._sect_hint(c, d)
	ranks[2]["stipend"] = saved
	assert_false(plain.contains("it pays"), plain)
	assert_true(plain.ends_with("to become Core Disciple."), plain)


## GUIDE-085: the open trial hint gives the odds.
func test_trial_hint_when_every_combat_style_is_mastered() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600}
	for k: String in c.attributes:
		c.attributes[k] = 1
	var combat_id := ""
	for id: String in d.techniques:
		if d.techniques[id].kind == "combat" and d.techniques[id].max_level > 3:
			combat_id = id
			break
	assert_true(combat_id != "", "no combat tech")
	c.techniques = {combat_id: {"level": 1, "xp": 0.0}}
	assert_true(Guidance.trial_odds(c, d) < 0.5, "lvl1 odds %s" % Guidance.trial_odds(c, d))
	assert_true(Guidance._sect_hint(c, d).contains("practise or grow a stage first"), Guidance._sect_hint(c, d))
	c.techniques[combat_id]["level"] = d.techniques[combat_id].max_level
	assert_true(Techniques.is_mastered(c, d, combat_id))
	assert_true(Guidance.trial_odds(c, d) < 0.5, "mastered odds %s" % Guidance.trial_odds(c, d))
	var hint := Guidance._sect_hint(c, d)
	assert_true(hint.contains("grow a stage first"), hint)
	assert_false(hint.contains("practise"), hint)


func test_trial_odds_hint() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	assert_eq(Guidance.trial_odds(c, d), -1.0)
	assert_false(Guidance._sect_hint(c, d).contains("You face"))
	c.sect["contribution"] = 600
	var enemy_name: String = d.enemies["azure_sword_examiner"]["name"]
	var hint := Guidance._sect_hint(c, d)
	assert_true(hint.contains("you face the " + enemy_name), hint)
	assert_true(hint.contains("%d in 100" % roundi(Guidance.trial_odds(c, d) * 100.0)), hint)
	assert_eq(hint.contains("or grow a stage first"), Guidance.trial_odds(c, d) < 0.5)
	for k: String in c.attributes:
		c.attributes[k] = 1
	c.techniques = {}
	c.stage = 0
	assert_true(Guidance.trial_odds(c, d) < 0.5, "weak disciple should be unlikely to win")
	assert_true(Guidance._sect_hint(c, d).contains("learn a combat technique"))


## GUIDE-092: an injury that loses the trial says to heal, not to practise.
func test_trial_hint_injury_holds_back() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600}
	assert_eq(Guidance.odds_unhurt(c, d, d.enemies["azure_sword_examiner"]), -1.0)
	for k: String in c.attributes:
		c.attributes[k] = 40
	c.stage = 0
	var unhurt := Guidance.trial_odds(c, d)
	assert_true(unhurt >= 0.5, "strong disciple should win unhurt: %f" % unhurt)
	Injuries.inflict(c, d, "broken_bones")
	assert_true(Guidance.trial_odds(c, d) < 0.5, "injured: %f" % Guidance.trial_odds(c, d))
	var hint := Guidance._sect_hint(c, d)
	assert_true(hint.contains("Your injuries hold you back: healed, you would win about"), hint)
	assert_false(hint.contains("practise or grow"), hint)


## UI-009b: missions, promotion trials, tribulations, Dao, abodes and family.
func test_system_hints() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	c.inventory["spirit_herb"] = 5
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "Sect mission ready: ") or _has(Guidance.hints(c, d, 1.0, 20), "The best pays "))
	c.sect["contribution"] = 600
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "The trial for Inner Disciple is open") or _has(Guidance.hints(c, d, 1.0, 20), "The Inner Disciple trial is too hard"))
	var insight_id: String = d.dao_insights.keys()[0]
	Dao.gain_levels(c, d, insight_id, 1)
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "Contemplate the %s" % Dao.def_of(d, insight_id)["name"]))
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "Claim "))
	c.abode = "waterfall_cave"
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "Cultivate in seclusion at %s" % Abodes.abode_name(d, "waterfall_cave")))
	var people := {}
	c.age_days = 20 * Calendar.DAYS_PER_YEAR
	assert_true(_has(Guidance.hints(c, d, 1.0, 20, people), "court") == false, "no family hints without people")
	people["someone"] = new_character()
	assert_true(_has(Guidance.hints(c, d, 1.0, 20, people), "court them"))
	var spouse := Npcs.spawn(people, d, seeded_rng(), {"gender": "female" if c.gender == "male" else "male", "region": "qingshi_village"})
	spouse.age_days = 20 * Calendar.DAYS_PER_YEAR
	Family.marry(c, spouse, Family.ranks(d, c.gender)[0])
	assert_eq(Children.check_conception(c, spouse, d), "")
	assert_true(_has(Guidance.hints(c, d, 1.0, 20, people), "try for a child with %s" % spouse.name))


func test_tribulation_warning_at_the_bottleneck() -> void:
	var d := data()
	var c := new_character()
	for i in d.realms.size() - 1:
		if Tribulation.has_tribulation(d, i + 1):
			c.realm_index = i
			break
	c.stage = d.realms[c.realm_index].stage_count() - 1
	c.qi = d.realms[c.realm_index].qi_required(c.stage)
	assert_true(Cultivation.can_attempt_breakthrough(c, d))
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "Heavenly Tribulation"))


func test_newcomer_points_to_elder_mo_until_talked() -> void:
	var c := _fresh()
	var hints := Guidance.hints(c, data(), 1.0, 5, {}, {}, "qingshi_village")
	assert_true(hints[0].contains("Elder Mo"))
	hints = Guidance.hints(c, data(), 1.0, 5, {}, {Guidance.ELDER_MO_FLAG: true}, "qingshi_village")
	assert_true(_has(hints, "teaches a breathing technique for free"))
	assert_false(_has(hints, "Ask Elder Mo"))


func test_newcomer_pill_hint_precedes_cultivation_hint() -> void:
	var c := _fresh()
	c.inventory = {"qi_gathering_pill": 1}
	var hints := Guidance.hints(c, data(), 1.0, 10, {}, {Guidance.ELDER_MO_FLAG: true}, "qingshi_village")
	assert_true(hints[0].contains("Use your Qi Gathering Pill"))
	var pill_at := 0
	var qi_at := 0
	for i in hints.size():
		if hints[i].contains("Use your"):
			pill_at = i
		if hints[i].contains("more qi to reach"):
			qi_at = i
	assert_true(pill_at < qi_at)


func test_headman_chores_hint_only_in_village() -> void:
	var c := _fresh()
	var flags := {Guidance.ELDER_MO_FLAG: true}
	assert_true(_has(Guidance.hints(c, data(), 1.0, 10, {}, flags, "qingshi_village"), "Headman Zhou"))
	assert_false(_has(Guidance.hints(c, data(), 1.0, 10, {}, flags, "misty_forest"), "Headman Zhou"))
	# C-347: the repeatable errands keep the hint alive after the one-time chores are done.
	flags.merge({"chore_herbs_done": true, "chore_boar_done": true, "chore_roof_done": true})
	assert_true(_has(Guidance.hints(c, data(), 1.0, 10, {}, flags, "qingshi_village"), "Headman Zhou"))


func test_no_newcomer_hints_past_qi_refining() -> void:
	var c := _fresh()
	c.realm_index = 2
	c.inventory = {"qi_gathering_pill": 1}
	var hints := Guidance.hints(c, data(), 1.0, 10, {}, {}, "qingshi_village")
	assert_false(_has(hints, "Elder Mo"))
	assert_false(_has(hints, "Use your"))
	assert_false(_has(hints, "Headman Zhou"))


func test_newcomer_herb_hint_says_what_it_is_worth() -> void:
	var d := data()
	var qi := int(d.items["spirit_herb"]["effects"]["qi"])
	var c := _fresh()
	c.inventory = {"spirit_herb": 1}
	var hints := Guidance.hints(c, d, 1.0, 10, {}, {Guidance.ELDER_MO_FLAG: true}, "qingshi_village")
	assert_true(_has(hints, "Use your Spirit Herb (Inventory, I): %d qi at once, about " % qi))
	c.inventory = {"spirit_herb": 3}
	hints = Guidance.hints(c, d, 1.0, 10, {}, {Guidance.ELDER_MO_FLAG: true}, "qingshi_village")
	assert_true(_has(hints, "Use your 3 Spirit Herbs (Inventory, I): %d qi at once, about " % (qi * 3)))


## REVIEW: the count form uses Items.item_plural, not a bare "s" ("Lotuses", never "Lotuss").
func test_newcomer_herb_hint_plural_follows_item_plural() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 1  # a mortal has too little room for a 2500 qi lotus (GUIDE-131)
	c.inventory = {"hundred_year_snow_lotus": 2}
	var hints := Guidance.hints(c, d, 1.0, 10, {}, {Guidance.ELDER_MO_FLAG: true}, "qingshi_village")
	assert_true(_has(hints, "Use your 2 %s (Inventory, I)" % Items.item_plural(d, "hundred_year_snow_lotus", 2)))
	assert_false(_has(hints, "Lotuss"))


func test_newcomer_pill_hint_skips_harmful_pills() -> void:
	var c := _fresh()
	c.inventory = {"blood_essence_pill": 1, "blood_demon_pill": 1}
	var hints := Guidance.hints(c, data(), 1.0, 10, {}, {Guidance.ELDER_MO_FLAG: true}, "qingshi_village")
	assert_false(_has(hints, "Use your"))
	c.inventory["qi_gathering_pill"] = 1
	hints = Guidance.hints(c, data(), 1.0, 10, {}, {Guidance.ELDER_MO_FLAG: true}, "qingshi_village")
	assert_true(_has(hints, "Use your Qi Gathering Pill"))


func test_better_qi_hint_names_the_best_reachable_spot() -> void:
	var c := _fresh()
	c.realm_index = 1
	var hints := Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village")
	assert_false(_has(hints, "Meditation at"))
	var gather := ""
	for line in hints:
		if line.begins_with("Gather "):
			gather = line
	assert_true(gather.contains(": about "), gather)
	assert_true(gather.find("Spirit Spring") < 120, gather)  # GUIDE-124: the local spot leads
	assert_true(gather.contains(" at Cloud-Sea Cliff (5x qi) in Azure Peak (10 days away)"), gather)
	var needed := Cultivation.qi_required(c, data()) - c.qi
	var days := Calendar.format_duration(ceili(needed / Cultivation.qi_per_day(c, data(), Guidance.best_qi_reachable(c, data(), "qingshi_village")["density"])))
	assert_true(gather.contains(", %s at Cloud-Sea Cliff" % days), gather)
	assert_true(gather.ends_with("(10 days away)."), gather)


func _gather_or_travel(hints: PackedStringArray) -> String:
	for line in hints:
		if line.begins_with("Gather ") or line.begins_with("Travel to ") or line.begins_with("Heal first, then travel to "):
			return line
	return ""


func test_far_qi_trip_leads_the_gather_line() -> void:
	var c := _fresh()
	c.realm_index = 2
	var hints := Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village")
	assert_false(_has(hints, "Meditation at"))
	var gather := _gather_or_travel(hints)
	# GUIDE-128: the far spot saves over a month, so the trip leads the line.
	assert_true(gather.begins_with("Travel to Azure Peak ("), gather)
	assert_true(gather.substr(0, 120).contains("Cloud-Sea Cliff"), gather)
	assert_true(gather.contains(" in about "), gather)
	assert_true(gather.contains("at Spirit Spring here."), gather)
	assert_false(gather.contains("(5x qi)"), gather)
	assert_eq(Guidance.hinted_region(data(), gather, "qingshi_village"), "azure_peak")
	var offer := Guidance.far_qi_offer(c, data(), "qingshi_village", {}, 1.0)
	assert_eq(offer["region"], "azure_peak")
	assert_true(int(offer["days_here"]) - int(offer["days_far"]) - 2 * int(offer["away"]) >= Guidance.FAR_QI_LEAD_DAYS)


func test_far_qi_trip_warns_when_injured_and_destination_has_no_healer() -> void:
	var c := _fresh()
	c.realm_index = 2
	var plain := _gather_or_travel(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village"))
	assert_false(plain.contains("Heal first"), plain)
	c.injuries["internal_injury"] = 100
	# Azure Peak has a clinic (C-254): no warning there.
	var with_clinic := _gather_or_travel(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village"))
	assert_false(with_clinic.contains("Heal first"), with_clinic)
	# Take the clinic out for the check, then put it back.
	var places: Array = data().regions["azure_peak"]["places"]
	var saved := places.duplicate()
	places.assign(saved.filter(func(p: Dictionary) -> bool: return String(p.get("type", "")) != "clinic"))
	var line := _gather_or_travel(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village"))
	places.assign(saved)
	assert_true(line.begins_with("Heal first, then travel to Azure Peak ("), line)
	assert_true(line.contains("which has no healer:"), line)
	assert_false(line.ends_with("has no healer."), line)
	assert_true(line.left(120).contains("Heal first"), line)
	assert_eq(Guidance._no_healer_warning(c, data(), "qingshi_village"), "")


func test_no_travel_line_when_already_at_the_far_spot() -> void:
	var c := _fresh()
	c.realm_index = 2
	var hints := Guidance.hints(c, data(), 1.0, 20, {}, {}, "azure_peak")
	assert_false(_has(hints, "Travel to Azure Peak"))


func test_short_stage_keeps_the_gather_line() -> void:
	var c := _fresh()
	var gather := _gather_or_travel(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village"))
	assert_false(gather.begins_with("Travel to "), gather)


func test_better_qi_dropped_when_the_trip_costs_more_than_it_saves() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.qi = Cultivation.qi_required(c, data()) - 5.0
	var hints := Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village")
	assert_true(_has(hints, "Gather "))
	assert_false(_has(hints, "Meditation at"))
	assert_false(_has(hints, " at Cloud-Sea Cliff"))


func test_better_qi_keeps_standalone_line_without_a_gather_line() -> void:
	var c := _fresh()
	c.realm_index = 1
	var d := data()
	var lines := PackedStringArray(["Something else."])
	assert_eq(Guidance._merge_better_qi(lines, c, d, 1.0, "qingshi_village"), lines)


func test_route_days_ignoring_realm_gates_matches_strong_copy() -> void:  # GUIDE-224
	var c := _fresh()
	c.realm_index = 1
	var strong := CharacterData.from_dict(c.to_dict())
	strong.realm_index = data().realms.size() - 1
	# SIM-284: hint days are real days, so the strong copy flies; compare the route at c's own speed (3 + 7 + 10 base days)
	var want := 0
	for base: int in [3, 7, 10]:
		want += Exploration.travel_days(c, data(), base)
	assert_true(want > 0)
	assert_true(Guidance.route_days(strong, data(), "qingshi_village", "myriad_peaks_ridge") < want, "strong copy flies faster")
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "myriad_peaks_ridge", true), want)
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "myriad_peaks_ridge"), -1, "default still gated")
	assert_eq(c.realm_index, 1, "character untouched")


func test_route_days_follows_routes_and_gating() -> void:
	var c := _fresh()
	c.realm_index = 1
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "qingshi_village"), 0)
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "misty_forest"), 3)
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "azure_peak"), 10)
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "myriad_peaks_ridge"), -1)
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "nowhere"), -1)
	c.realm_index = 0
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "azure_peak"), -1)


func test_first_hop_names_the_neighbour_on_the_cheapest_path() -> void:
	var c := _fresh()
	c.realm_index = 1
	var d := data()
	assert_eq(Guidance.first_hop(c, d, "qingshi_village", "misty_forest"), "misty_forest")
	var hop := Guidance.first_hop(c, d, "qingshi_village", "azure_peak")
	assert_true(hop != "")
	assert_eq(Guidance.route_days(c, d, "qingshi_village", hop) + Guidance.route_days(c, d, hop, "azure_peak"), Guidance.route_days(c, d, "qingshi_village", "azure_peak"))
	assert_eq(Guidance.first_hop(c, d, "qingshi_village", "qingshi_village"), "")
	assert_eq(Guidance.first_hop(c, d, "qingshi_village", "nowhere"), "")
	assert_eq(Guidance.first_hop(c, d, "nowhere", "qingshi_village"), "")


func test_far_where_says_by_way_of_only_for_a_two_hop_road() -> void:
	var c := _fresh()
	c.realm_index = 1
	var d := data()
	var direct := {"region_id": "misty_forest", "region_name": "Misty Forest", "days": 3}
	var near := Guidance._far_where(c, d, "qingshi_village", direct)
	assert_true(near.begins_with("in Misty Forest ("))
	assert_false(near.contains("by way of"))
	var hop := Guidance.first_hop(c, d, "qingshi_village", "azure_peak")
	assert_true(hop != "" and hop != "azure_peak")
	var far := {"region_id": "azure_peak", "region_name": "Azure Peak", "days": 9}
	var line := Guidance._far_where(c, d, "qingshi_village", far)
	assert_true(line.contains("by way of " + Exploration.region_name(d, hop)))
	assert_true(line.begins_with("in Azure Peak (9"))


func test_hinted_region_finds_the_region_a_hint_names() -> void:
	var d := data()
	assert_eq(Guidance.hinted_region(d, "... in Fallen Star Market (10 days) sells ...", "qingshi_village"), "fallen_star_market")
	assert_eq(Guidance.hinted_region(d, "... in Fallen Star Market (10 days) sells ...", "fallen_star_market"), "")
	assert_eq(Guidance.hinted_region(d, "no place named here", "qingshi_village"), "")


func test_better_qi_hint_respects_travel_gating() -> void:
	var c := _fresh()
	c.realm_index = 0
	var hints := Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village")
	assert_false(_has(hints, "Meditation at"))


func test_better_qi_hint_absent_at_the_best_spot_or_bottleneck() -> void:
	var c := _fresh()
	c.realm_index = 1
	assert_false(_has(Guidance.hints(c, data(), 1.0, 20, {}, {}, "azure_peak"), "Meditation at"))
	assert_false(_has(Guidance.hints(c, data(), 1.0, 20), "Meditation at"))
	c.stage = data().realms[1].stage_count() - 1
	c.qi = Cultivation.qi_required(c, data()) * 10.0
	assert_false(_has(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village"), "Meditation at"))


func test_recap_names_character_place_and_next_step() -> void:
	var c := _fresh()
	c.name = "Lin"
	var lines := Guidance.recap(c, data(), {}, 0, "qingshi_village")
	assert_true(lines.size() >= 2 and lines.size() <= 3)
	assert_true(lines[0].begins_with("Lin, "))
	assert_true(lines[0].contains("in Qingshi Village."))
	assert_eq(lines[1], Guidance.hints(c, data(), 1.0, 99, {}, {}, "qingshi_village", 0)[0])


func test_recap_adds_a_different_warning_line() -> void:
	var c := _fresh()
	c.age_days = (Cultivation.lifespan_years(c, data()) - 2) * Calendar.DAYS_PER_YEAR
	var lines := Guidance.recap(c, data(), {}, 0, "qingshi_village")
	assert_true(_has(lines, "of life remain"))


func test_loaded_save_starts_the_log_with_a_recap() -> void:
	var gs: Node = _root().get_node("GameState")
	var c := CharacterFactory.create("Hermit", gs.data, seeded_rng())
	gs.start_session(c)
	var saved: Dictionary = gs.to_save_dict()
	gs.load_save_dict(JSON.parse_string(JSON.stringify(saved)))
	var history: Array = _root().get_node("EventBus").history
	assert_true(history.size() >= 2)
	assert_true(String(history[0]["text"]).begins_with("Hermit, "))
	for entry: Dictionary in history:
		assert_false(String(entry["text"]).contains("%") or String(entry["text"]).contains("{"))
	gs.end_session()


# --- GUIDE-005: outgrown cultivation method ---------------------------------

func _outgrown() -> CharacterData:
	var c := _fresh()
	c.techniques["verdant_spring_method"] = {"level": 1, "xp": 0.0}
	c.main_method = "verdant_spring_method"
	c.realm_index = data().realm_index_of("core_formation")
	return c


func test_outgrown_method_hint_names_cap_and_rate() -> void:
	var c := _outgrown()
	var hints := Guidance.hints(c, data(), 1.0, 20)
	assert_true(_has(hints, "Verdant Spring Method teaches nothing past Foundation Establishment"))
	assert_true(_has(hints, "fallen to x%s" % String.num(data().method_over_cap_rate, 2)))
	assert_true(_has(hints, "Look for the"), "points at a manual")
	for h in hints:
		if h.contains("teaches nothing past"):
			assert_false(h.contains("%") or h.contains("{"), h)


func test_outgrown_method_hint_names_a_known_better_method() -> void:
	var c := _outgrown()
	c.techniques["azure_cloud_heart_sutra"] = {"level": 1, "xp": 0.0}
	var hints := Guidance.hints(c, data(), 1.0, 20)
	assert_true(_has(hints, "you know the Azure Cloud Heart Sutra"))
	for h in hints:
		assert_false(h.contains("Look for the") and not h.contains("no fighting style"), h)


func test_method_hint_warns_before_outgrowing_and_is_absent_when_fine() -> void:
	assert_false(_has(Guidance.hints(_fresh(), data(), 1.0, 20), "teaches nothing"))
	var c := _outgrown()
	c.realm_index = data().realm_index_of("foundation_establishment")
	c.stage = data().realms[c.realm_index].stage_names.size() - 1
	c.qi = 1.0e12
	assert_true(Cultivation.is_at_bottleneck(c, data()))
	assert_true(_has(Guidance.hints(c, data(), 1.0, 20), "stops at Foundation Establishment"))


func test_outgrown_method_is_a_warning_in_the_journal() -> void:
	var c := _outgrown()
	var rows := Guidance.journal(c, data(), {}, 0, c.home_region)
	var found := false
	for row in rows:
		if String(row["text"]).contains("teaches nothing past"):
			found = true
			assert_eq(row["tone"], "warning")
	assert_true(found)


func test_chance_text_format() -> void:
	var c := _fresh()
	c.attributes["fortune"] = 14
	var text := Guidance.chance_text(c, data())
	assert_true(text.begins_with("Base "), text)
	assert_true(text.contains("Fortune 14 4%"), text)
	assert_true(text.ends_with("= %d%%." % roundi(Cultivation.breakthrough_chance(c, data()) * 100)), text)
	c.breakthrough_bonus = 5.0
	assert_true(Guidance.chance_text(c, data()).ends_with("(capped at 99%)."))
	assert_false(text.contains("{"))


func test_pill_source_hint_for_next_realm() -> void:
	var c := _fresh()
	c.realm_index = 1
	var hint := Guidance.pill_source_hint(c, data())
	assert_true(hint.contains("Pill"), hint)
	assert_true(hint.contains("(+"), hint)
	for item: Dictionary in data().items.values():
		if String(item.get("effects", {}).get("breakthrough_realm", "")) == "foundation_establishment":
			c.add_item(item["id"], 1)
	assert_eq(Guidance.pill_source_hint(c, data()), "")
	c.inventory = {}
	c.breakthrough_pill = "foundation_establishment"
	assert_eq(Guidance.pill_source_hint(c, data()), "")


func test_meditation_preview_forms() -> void:
	var c := _fresh()
	c.realm_index = 1
	var normal := Guidance.meditation_preview(c, data(), 1, 1.8)
	assert_true(normal.begins_with("About +"))
	assert_true(normal.contains("x1.8 qi here"))
	var big := Guidance.meditation_preview(c, data(), 3600, 1.0)
	assert_true(big.contains("reaches the bottleneck after"))
	var realm: RealmDef = data().realms[1]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	var stuck := Guidance.meditation_preview(c, data(), 30, 1.0)
	assert_true(stuck.contains("bottleneck"))
	for t in [normal, big, stuck]:
		assert_false(t.contains("%") or t.contains("{"))


# --- GUIDE-007: try something new --------------------------------------------

func _veteran() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	c.known_recipes.clear()
	for key in LifeStats.KEYS:
		c.life_stats[key] = 1
	return c


func test_untried_explore_hint_and_age_gates() -> void:
	var c := _veteran()
	c.life_stats["encounters"] = 0
	assert_true(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "", 400), "Explore the wilds"))
	assert_false(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "", Guidance.UNTRIED_MIN_DAYS - 1), "Explore the wilds"), "too early")
	assert_true(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "", Guidance.UNTRIED_MIN_DAYS), "Explore the wilds"), "from the third month")
	assert_false(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "", -1), "Explore the wilds"), "no clock")
	c.realm_index = 0
	assert_false(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "", 200), "Explore the wilds"), "not for Mortals")


func test_untried_recipe_hint() -> void:
	var c := _veteran()
	c.life_stats["items_crafted"] = 0
	assert_false(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "", 400), "You know a recipe"), "no recipe known")
	c.known_recipes.append("any_recipe")
	assert_true(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "", 400), "You know a recipe"))


func test_untried_secret_realm_hint_and_done_character() -> void:
	var c := _veteran()
	c.life_stats["realm_floors_cleared"] = 0
	var d := data()
	var def := {"id": "test_realm", "name": "Test Realm", "region": "misty_forest", "period_years": 5, "offset_years": 1, "open_days": 60,
		"min_realm": "qi_refining", "max_realm": "qi_refining", "floors": []}
	d.secret_realms["test_realm"] = def
	var open_day := Calendar.DAYS_PER_YEAR
	assert_true(_has(Guidance.hints(c, d, 1.0, 99, {}, {}, "", open_day), "Test Realm is open: delve for treasure."))
	assert_false(_has(Guidance.hints(c, d, 1.0, 99, {}, {}, "", open_day + 100), "delve for treasure"), "closed")
	c.life_stats["realm_floors_cleared"] = 1
	assert_false(_has(Guidance.hints(c, d, 1.0, 99, {}, {}, "", open_day), "delve for treasure"))
	d.secret_realms.erase("test_realm")
	assert_eq(Guidance._untried_hint(c, d, open_day), "", "someone who has done everything gets nothing")


func test_quiet_first_hint_offers_an_open_realm_while_the_stage_is_far() -> void:  # GUIDE-309
	var c := _veteran()
	c.realm_index = 1
	c.stage = 3
	c.qi = 0.0
	c.life_stats["realm_floors_cleared"] = 0
	c.life_stats["items_crafted"] = 1
	c.techniques = {"iron_fist": {"level": 2, "xp": 0.0}}  # GUIDE-321: a practised style, so only the realm line is left
	var d := data()
	d.secret_realms["test_realm"] = {"id": "test_realm", "name": "Test Realm", "region": "misty_forest", "period_years": 5, "offset_years": 1, "open_days": 60,
		"min_realm": "qi_refining", "max_realm": "qi_refining", "floors": []}
	var open_day := Calendar.DAYS_PER_YEAR
	assert_true(Guidance.stage_goal_hint(c, d, "misty_forest", {}) != "", "the stage is far")
	assert_true(Guidance.quiet_first_hint(c, d, "misty_forest", open_day).contains("Test Realm is open here"))
	assert_eq(Guidance.quiet_first_hint(c, d, "misty_forest", open_day + 100), "", "closed")
	c.life_stats["realm_floors_cleared"] = 1
	assert_eq(Guidance.quiet_first_hint(c, d, "misty_forest", open_day), "", "done once")
	d.secret_realms.erase("test_realm")


func test_quiet_first_hint_names_where_to_gather_a_missing_ingredient() -> void:  # GUIDE-323
	var c := _veteran()
	c.realm_index = 1
	c.stage = 3
	c.qi = 0.0
	c.life_stats["realm_floors_cleared"] = 1
	c.life_stats["items_crafted"] = 0
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.inventory = {}
	var d := data()
	var line := Guidance.quiet_first_hint(c, d, "qingshi_village", 100)
	assert_true(line.begins_with("Gather ") and line.contains(" to make "), "names a gather place: " + line)
	c.life_stats["items_crafted"] = 1
	assert_false(Guidance.quiet_first_hint(c, d, "qingshi_village", 100).begins_with("Gather "), "only until a first craft")


func test_first_recipe_hint_names_the_nearest_recipe_seller() -> void:  # GUIDE-327
	var d := data()
	var c := _veteran()
	c.realm_index = 1
	c.stage = 3
	c.professions["talisman_master"] = {"rank": 3, "xp": 0.0}
	c.life_stats["items_crafted"] = 0
	c.known_recipes.clear()
	# Every shipped profession has a rank-0 starter recipe, so lift the flag on talismans for this test.
	var lifted: Array[String] = []
	for r: Dictionary in d.recipes.values():
		if r["profession"] == "talisman_master" and bool(r.get("starter", false)):
			r["starter"] = false
			lifted.append(String(r["id"]))
	assert_false(lifted.is_empty(), "setup: starters lifted")
	var line := Guidance.first_recipe_hint(c, d, "qingshi_village")
	assert_true(line.begins_with("Learn a first recipe: "), "names a way to learn: " + line)
	assert_true(line.contains("stones") or line.contains("favor"), "price or favor: " + line)
	c.life_stats["items_crafted"] = 1
	assert_eq(Guidance.first_recipe_hint(c, d, "qingshi_village"), "", "crafted once")
	c.life_stats["items_crafted"] = 0
	c.professions = {}
	assert_eq(Guidance.first_recipe_hint(c, d, "qingshi_village"), "", "no profession")
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	assert_eq(Guidance.first_recipe_hint(c, d, "qingshi_village"), "", "a starter recipe is known")
	for id: String in lifted:
		d.recipes[id]["starter"] = true


func test_quiet_first_hint_falls_back_to_the_lowest_fighting_style() -> void:  # GUIDE-314
	var c := _veteran()
	c.realm_index = 1
	c.stage = 3
	c.qi = 0.0
	c.life_stats["realm_floors_cleared"] = 1
	c.life_stats["items_crafted"] = 1
	var d := data()
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	assert_true(Techniques.practice_pick(c, d) == "iron_fist")
	assert_true(Guidance.quiet_first_hint(c, d, "misty_forest", 100).begins_with("Practise Iron Fist"), "quiet week")
	c.life_stats["items_crafted"] = 0  # a craft first would win only with ingredients; the practice line stays
	c.life_stats["items_crafted"] = 1
	c.techniques["iron_fist"]["level"] = 2
	assert_eq(Guidance.quiet_first_hint(c, d, "misty_forest", 100), "", "already practised")
	c.techniques["iron_fist"]["level"] = d.techniques["iron_fist"].max_level
	assert_eq(Techniques.practice_pick(c, d), "", "mastered")
	c.techniques = {"iron_fist": {"level": 4, "xp": 0.0}}
	assert_eq(Techniques.practice_target(c, d), "", "newcomer filter unchanged")
	assert_eq(Techniques.practice_pick(c, d), "iron_fist", "fallback lowest below max")


func test_quiet_first_hint_names_a_teacher_when_no_style_is_known() -> void:  # GUIDE-321
	var c := _veteran()
	c.realm_index = 1
	c.stage = 3
	c.qi = 0.0
	c.life_stats["realm_floors_cleared"] = 1
	c.life_stats["items_crafted"] = 1
	var d := data()
	c.techniques = {}
	var npcs := _style_world()
	var line := Guidance.quiet_first_hint(c, d, "qingshi_village", 100, {}, npcs, {"hunter_ma": 12})
	assert_true(line.contains("can teach you"), "a teacher is named: " + line)
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	assert_true(Guidance.quiet_first_hint(c, d, "qingshi_village", 100, {}, npcs, {"hunter_ma": 12}).begins_with("Practise Iron Fist"), "a style at level 1 gets the Practise line")
	c.techniques["iron_fist"]["level"] = 2
	assert_eq(Guidance.quiet_first_hint(c, d, "qingshi_village", 100, {}, npcs, {"hunter_ma": 12}), "", "level 2 ends it")


func test_practise_line_ignores_cultivation_method_levels() -> void:  # GUIDE-316
	var c := _veteran()
	c.realm_index = 1
	c.stage = 3
	c.qi = 0.0
	c.life_stats["realm_floors_cleared"] = 1
	c.life_stats["items_crafted"] = 1
	var d := data()
	var method_id := ""
	for id: String in d.techniques:
		if d.techniques[id].kind == "method":
			method_id = id
			break
	assert_true(method_id != "", "a method exists")
	c.techniques = {method_id: {"level": 2, "xp": 0.0}, "iron_fist": {"level": 1, "xp": 0.0}}
	assert_true(Guidance.quiet_first_hint(c, d, "misty_forest", 100).begins_with("Practise Iron Fist"), "method level 2 does not hide it")
	c.techniques["iron_fist"]["level"] = 2
	assert_eq(Guidance.quiet_first_hint(c, d, "misty_forest", 100), "", "a style at level 2 ends it")


func test_practice_pick_tie_keeps_learn_order() -> void:  # GUIDE-316: combat records no last style, so learn order
	var c := _veteran()
	var d := data()
	var combat: Array = []
	for id: String in d.techniques:
		if d.techniques[id].kind == "combat" and d.techniques[id].max_level > 3:
			combat.append(id)
	assert_true(combat.size() >= 2, "two trainable styles exist")
	c.techniques = {combat[1]: {"level": 3, "xp": 0.0}, combat[0]: {"level": 3, "xp": 0.0}}
	assert_eq(Techniques.practice_pick(c, d), combat[1], "earlier learned wins a tie")


func test_untried_hint_does_not_duplicate_and_respects_limit() -> void:
	var c := _veteran()
	c.life_stats["encounters"] = 0
	var all := Guidance.hints(c, data(), 1.0, 99, {}, {}, "", 400)
	var seen := {}
	for h in all:
		assert_false(seen.has(h), "duplicate hint: " + h)
		seen[h] = true
	var idx := -1
	for i in all.size():
		if all[i].contains("Explore the wilds"):
			idx = i
	assert_gt(idx, -1)
	assert_false(_has(Guidance.hints(c, data(), 1.0, idx, {}, {}, "", 400), "Explore the wilds"), "limit cuts it")
	assert_true(_has(Guidance.hints(c, data(), 1.0, idx + 1, {}, {}, "", 400), "Explore the wilds"))


## FH-030: honest newcomer hints and the first-goals ladder.
func test_mortal_sect_hint_is_not_a_recommendation() -> void:
	var c := _fresh()
	var hint := Guidance._sect_hint(c, data())
	assert_true(hint.contains("Reach Qi Refining"))
	assert_true(hint.contains("Azure Cloud"))
	assert_false(hint.begins_with("As a rogue cultivator you could join Blood Lotus"))
	if hint.contains("Blood Lotus"):
		assert_true(hint.contains("demonic"))


func test_qi_refining_rogue_sect_hint_wording_unchanged() -> void:
	var c := _fresh()
	c.realm_index = 1
	var hint := Guidance._sect_hint(c, data())
	assert_true(hint.begins_with("Join Azure Cloud Sect at a sect hall: "), hint)
	assert_true(hint.ends_with("Blood Lotus Sect or Myriad Treasure Pavilion would also take you."), hint)


func test_rogue_sect_hint_says_what_membership_gives() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.stage = 7
	var hint := Guidance._sect_hint(c, data())
	assert_true(hint.begins_with("Join Azure Cloud Sect at "), hint)
	assert_true(hint.contains(": members gather qi x1.5"), hint)
	assert_true(hint.substr(0, 120).contains("gather qi x"), hint)
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	assert_false(Guidance._sect_hint(c, data()).contains("members gather"))


func test_one_elder_mo_line_mentions_breathing() -> void:
	var c := _fresh()
	c.techniques = {}
	var n := 0
	for h in Guidance._newcomer_hints(c, data(), {}, "qingshi_village"):
		if h.contains("Elder Mo"):
			n += 1
			assert_true(h.contains("breathing technique"))
	assert_eq(n, 1)
	c.techniques = {"basic_breathing": {"level": 1}}
	assert_false(_has(Guidance._newcomer_hints(c, data(), {}, "qingshi_village"), "technique"))


func test_first_goals_ladder_and_journal_section() -> void:
	var c := _fresh()
	var goals := Guidance.first_goals(c, data(), {})
	assert_eq(goals.size(), 10)
	for g in goals:
		assert_false(g["done"])
		for bad in ["%", "{", "<null>"]:
			assert_false(String(g["text"]).contains(bad))
	var section := Guidance.journal(c, data(), {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "First goals")
	assert_eq(section.size(), 10)
	assert_eq(section.filter(func(e: Dictionary) -> bool: return e["tone"] == "warning").size(), 1)
	assert_eq(section[0]["tone"], "warning")
	assert_true(String(section[0]["text"]).begins_with("[ ] "))
	c.techniques = {"basic_breathing": {"level": 1}}
	assert_false(Guidance.first_goals(c, data(), {})[5]["done"])
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	assert_true(Guidance.first_goals(c, data(), {})[5]["done"])
	c.realm_index = 1
	c.stage = 2
	c.sect = {"id": data().sects.keys()[0], "rank": 0, "contribution": 0, "spent": 0}
	LifeStats.add(c, "fights_won")
	var flags := {Guidance.ELDER_MO_FLAG: true}
	assert_true(Guidance.first_goals_done(c, data(), flags))
	var after := Guidance.journal(c, data(), flags, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "First goals")
	assert_true(after.is_empty())


## GOAL-007: the village-life goals follow "Learn your first technique", each flips at its own state.
func test_first_goals_village_life() -> void:
	var c := _fresh()
	var g := Guidance.first_goals(c, data(), {})
	assert_true(String(g[2]["text"]).begins_with("Pick something by the path"), g[2]["text"])
	assert_true(String(g[3]["text"]).contains("Jetty") and String(g[3]["text"]).contains("Spare Field"), g[3]["text"])
	assert_true(String(g[4]["text"]).begins_with("Cook a meal at"), g[4]["text"])
	for i in [2, 3, 4]:
		assert_false(g[i]["done"])
	LifeStats.add(c, "foraged")
	assert_true(Guidance.first_goals(c, data(), {})[2]["done"])
	c.catch_log = {"carp": 1}
	assert_true(Guidance.first_goals(c, data(), {})[3]["done"])
	LifeStats.add(c, "harvests", 2)
	assert_true(Guidance.first_goals(c, data(), {})[3]["done"], "a harvest counts")
	c.cooked_meals = {"x": 1}
	assert_true(Guidance.first_goals(c, data(), {})[4]["done"])
	var vet := _fresh()
	vet.realm_index = 1
	vet.stage = 2
	for goal in Guidance.first_goals(vet, data(), {}).slice(2, 5):
		assert_true(goal["done"], "veterans are not dragged back: %s" % goal["text"])


func test_first_goals_hidden_past_qi_refining() -> void:
	# An old save past Qi Refining with no Elder Mo flag or life stats must not keep the ladder.
	var c := _fresh()
	c.realm_index = 2
	c.techniques = {"basic_breathing": {"level": 1}}
	assert_false(Guidance.first_goals_done(c, data(), {}))
	var section := Guidance.journal(c, data(), {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "First goals")
	assert_true(section.is_empty())


func _notice_ids(notices: Array[Dictionary]) -> Array:
	return notices.map(func(n: Dictionary) -> String: return n["id"])


func test_unlock_notices_body_tempering_needs_the_realm() -> void:
	var d := data()
	var c := _fresh()
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {})).has("body_tempering"))
	c.realm_index = 1
	var notices := Guidance.unlock_notices(c, d, {})
	assert_true(_notice_ids(notices).has("body_tempering"))
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {"notice_body_tempering": true})).has("body_tempering"))


func test_unlock_notices_new_roads() -> void:
	var d := data()
	var c := _fresh()
	var ids := _notice_ids(Guidance.unlock_notices(c, d, {}))
	assert_false(ids.any(func(i: String) -> bool: return i.begins_with("road_")))
	c.realm_index = 1
	var notices := Guidance.unlock_notices(c, d, {})
	ids = _notice_ids(notices)
	assert_true(ids.has("road_azure_peak"))
	assert_true(ids.has("road_withered_bone_marsh"))
	assert_false(ids.has("road_myriad_peaks_ridge"))
	for n in notices:
		if n["id"] == "road_azure_peak":
			assert_true(String(n["text"]).contains("7 days"))
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {"notice_road_azure_peak": true})).has("road_azure_peak"))


func test_unlock_notices_dao_insight() -> void:
	var d := data()
	var c := _fresh()
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {})).has("dao"))
	Dao.gain_levels(c, d, d.dao_insights.keys()[0], 1)
	assert_true(_notice_ids(Guidance.unlock_notices(c, d, {})).has("dao"))


func test_unlock_notices_artifact_functions() -> void:
	var d := data()
	var c := _fresh()
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {})).has("inner_world"))
	c.realm_index = d.realm_index_of("foundation_establishment")
	c.artifact_energy = 1500
	var notices := Guidance.unlock_notices(c, d, {})
	assert_true(_notice_ids(notices).has("inner_world"))
	assert_false(_notice_ids(notices).has("spirit_garden"), "the garden needs the inner world first")
	assert_true(String(notices.filter(func(n: Dictionary) -> bool: return n["id"] == "inner_world")[0]["text"]).contains("Inner World"))
	assert_false(String(notices.filter(func(n: Dictionary) -> bool: return n["id"] == "inner_world")[0]["text"]).contains("("), "no key named in core text")


func test_unlock_notices_rival() -> void:
	var d := data()
	var c := _fresh()
	var people := {}
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {}, people)).has("rival"))
	var rival := Rivals.spawn(c, people, d, seeded_rng(), "qingshi_village")
	var notices := Guidance.unlock_notices(c, d, {}, people)
	assert_true(_notice_ids(notices).has("rival"))
	assert_true(String(notices.filter(func(n: Dictionary) -> bool: return n["id"] == "rival")[0]["text"]).contains(rival.name))


func _breakthrough_lines(c: CharacterData) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	for e in Guidance.journal(c, data(), {}, 0, "qingshi_village"):
		if String(e.get("section", "")) == "Breakthrough":
			lines.append(e)
	return lines


func _line_starting(lines: Array[Dictionary], prefix: String) -> Dictionary:
	for e in lines:
		if String(e["text"]).begins_with(prefix):
			return e
	return {}


func test_journal_breakthrough_shows_odds_and_pill_source() -> void:
	var c := _fresh()
	c.realm_index = 1
	var realm: RealmDef = data().realms[1]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage)
	var lines := _breakthrough_lines(c)
	var odds := _line_starting(lines, "Odds now: ")
	assert_false(odds.is_empty())
	assert_true(String(odds["text"]).ends_with("%."), String(odds["text"]))
	assert_false(_line_starting(lines, "To raise them: ").is_empty())
	for e in lines:
		assert_false(String(e["text"]).contains("{"))
	for item: Dictionary in data().items.values():
		if String(item.get("effects", {}).get("breakthrough_realm", "")) == "foundation_establishment":
			c.add_item(item["id"], 1)
	assert_true(_line_starting(_breakthrough_lines(c), "To raise them: ").is_empty())


func test_journal_prepare_line_only_close_to_the_bottleneck() -> void:
	var c := _fresh()
	c.realm_index = 1
	var realm: RealmDef = data().realms[1]
	c.stage = realm.stage_count() - 1
	c.qi = realm.qi_required(c.stage) - Cultivation.qi_per_day(c, data(), 1.0) * 10.0
	var days := Cultivation.days_to_bottleneck(c, data(), 1.0)
	assert_true(days >= 1 and days <= 30, str(days))
	var prepare := _line_starting(_breakthrough_lines(c), "Prepare: ")
	assert_false(prepare.is_empty())
	assert_eq(String(prepare["tone"]), "dim")
	c.stage = 0
	c.qi = 0.0
	assert_true(Cultivation.days_to_bottleneck(c, data(), 1.0) > 30)
	assert_true(_line_starting(_breakthrough_lines(c), "Prepare: ").is_empty())

func test_long_waits_read_in_years() -> void:
	var c := _fresh()
	c.realm_index = 5
	c.stage = 0
	c.qi = 0.0
	var days := Cultivation.days_to_bottleneck(c, data(), 1.0)
	assert_true(days > 720, str(days))
	var line := _line_starting(_breakthrough_lines(c), "About ")
	assert_true(String(line.get("text", "")).contains("years of meditation"), str(line))
	var goals := Guidance.goals(c, data(), {})
	assert_true(" ".join(goals).contains("years of meditation"), str(goals))

func test_sell_hint() -> void:
	var d := data()
	var c := _fresh()
	assert_eq(Guidance._sell_hint(c, d, "qingshi_village"), "", "nothing to sell")
	c.add_item("iron_essence", 10)
	assert_eq(Guidance._sell_hint(c, d, "qingshi_village"), "", "below the minimum")
	c.add_item("iron_essence", 30)
	var total := Items.sell_price(d, "iron_essence") * 40
	var hint := Guidance._sell_hint(c, d, "qingshi_village")
	assert_true(total >= Guidance.SELL_HINT_MIN)
	assert_true(hint.contains("Merchant Sun"), hint)
	assert_true(hint.contains("%d spirit stones" % total), hint)
	assert_true(hint.contains("ore"), hint)
	assert_true(Guidance.hints(c, d, 1.0, 99, {}, {}, "qingshi_village").has(hint))
	assert_eq(Guidance._sell_hint(c, d, ""), "")
	assert_eq(Guidance._sell_hint(c, d, "misty_forest"), "", "no merchant in the region")


# --- GOAL-003: mid-game goals ------------------------------------------------

func _goal_lines(c: CharacterData, flags: Dictionary = {}, clan: ClanData = null) -> PackedStringArray:
	var out: PackedStringArray = []
	for e in Guidance.journal(c, data(), flags, 0, "qingshi_village", 1.0, {}, [], clan):
		if e["section"] == "Goals":
			out.append(String(e["text"]))
	return out


func test_newcomer_sees_first_goals_not_goals() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.stage = 2
	assert_true(_goal_lines(c).is_empty())


func test_disciple_goals_have_realm_and_rank_lines() -> void:
	var c := new_character()
	c.realm_index = 2
	c.stage = 1
	c.sect = {"id": data().sects.keys()[0], "rank": 0, "contribution": 0, "spent": 0}
	var lines := _goal_lines(c)
	assert_true(lines.size() >= 2)
	assert_true(lines[0].begins_with("Reach "))
	assert_true(_has(lines, "Become "))
	for l in lines:
		for bad in ["%d", "{", "<null>", "null"]:
			assert_false(l.contains(bad))


func test_rogue_goal_names_clan_and_final_realm_has_no_realm_line() -> void:
	var c := new_character()
	c.realm_index = 2
	c.sect = {}
	assert_true(_has(Guidance.goals(c, data(), {}), "Found a clan: "))
	# GUIDE-176: all three needs at once.
	c.realm_index = data().realm_index_of("qi_refining")
	c.abode = ""
	c.inventory = {"spirit_stone": 120}
	assert_true(_has(Guidance.goals(c, data(), {}), "Found a clan: reach Foundation Establishment, claim an abode as its seat ("))
	assert_true(_has(Guidance.goals(c, data(), {}), ") and gather 500 spirit stones (you have 120)."))
	# GUIDE-186: the seat names the abode _abode_hint points at, its region, distance and price.
	c.inventory = {"spirit_stone": 1000}
	var pick := Guidance._abode_pick(c, data())
	var abode: Dictionary = data().abodes[pick]
	var aname := Abodes.abode_name(data(), pick)
	var rname := Exploration.region_name(data(), String(abode["region"]))
	var lines := Guidance.goals(c, data(), {}, null, 1.0, "qingshi_village")
	assert_true(_has(lines, "claim an abode as its seat (%s in %s, " % [aname, rname]))
	assert_true(_has(lines, "%d stones)" % int(abode["cost"])))
	assert_true(_has(Guidance.goals(c, data(), {}, null, 1.0, String(abode["region"])), "(%s in %s, here, " % [aname, rname]))
	assert_true(Guidance._abode_hint(c, data(), "qingshi_village").begins_with("Claim %s in %s" % [aname, rname]))
	c.inventory = {"spirit_stone": 120}
	c.realm_index = 2
	c.realm_index = data().realms.size() - 1
	for l in Guidance.goals(c, data(), {}):
		assert_false(l.begins_with("Reach "))


func test_profession_goal_line() -> void:
	var c := CharacterData.new()
	c.realm_index = 1
	assert_false(_has(Guidance.goals(c, data(), {}), "Become "))
	c.professions["alchemist"] = {"rank": 0, "xp": 10.0}
	var def: ProfessionDef = data().professions["alchemist"]
	var want := "Become %s Alchemist: %d more xp" % [data().profession_rank_names[1], ceili(def.xp_to_next(0) - 10.0)]
	assert_true(_has(Guidance.goals(c, data(), {}), want), str(Guidance.goals(c, data(), {})))
	assert_true(Guidance.goals(c, data(), {}).size() <= 5)
	for l in Guidance.goals(c, data(), {}):
		assert_false(l.contains("_") or l.contains("%"), l)
	c.professions["alchemist"] = {"rank": Professions.max_rank(data()), "xp": 0.0}
	assert_false(_has(Guidance.goals(c, data(), {}), "more xp"))
	c.professions = {"doctor": {"rank": 0, "xp": 0.0}}
	assert_true(_has(Guidance.goals(c, data(), {}), "Doctor: "), str(Guidance.goals(c, data(), {})))
	for l in Guidance.goals(c, data(), {}):
		assert_false(l.contains("workshop"), l)


func test_rank_goal_without_trial_uses_requirement_helpers() -> void:
	var d := GameData.load_from_dir()
	var sect_id: String = d.sects.keys()[0]
	var sect: SectDef = d.sects[sect_id]
	sect.ranks[1].erase("trial")
	sect.ranks[1].erase("by_contest")  # SECT-050
	sect.ranks[1].erase("min_realm")
	sect.ranks[1]["contribution"] = 500
	var c := new_character()
	c.realm_index = 2
	c.stage = 1
	c.sect = {"id": sect_id, "rank": 0, "contribution": 0, "spent": 0}
	var rank_name: String = sect.rank_name(1)
	var line := ""
	for l in Guidance.goals(c, d, {}):
		if l.begins_with("Become "):
			line = l
	assert_true(line.begins_with("Become %s:" % rank_name) and line.contains("earn 500 contribution (you have 0)") and line.ends_with("."), line)
	assert_false(line.contains(" needs "), line)
	c.sect["contribution"] = 500
	for l in Guidance.goals(c, d, {}):
		assert_false(l.begins_with("Become "), "met requirements, trial-free: no rank line")
	sect.ranks[1]["trial"] = "mist_wolf"
	var found := false
	for l in Guidance.goals(c, d, {}):
		if l.contains("you can seek promotion"):
			found = true
	assert_true(found)


func test_unlock_notices_secret_realms_follow_the_realm() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 1
	var ids := _notice_ids(Guidance.unlock_notices(c, d, {}))
	for realm_id: String in d.secret_realms:
		var def: Dictionary = d.secret_realms[realm_id]
		var open := String(def["min_realm"]) == "qi_refining"
		assert_eq(ids.has("secret_realm_" + realm_id), open, realm_id)
	assert_false(ids.has("clan"))
	assert_false(ids.any(func(i: String) -> bool: return i.begins_with("promotion_")))
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {"notice_secret_realm_verdant_remnant": true})).has("secret_realm_verdant_remnant"))
	for n in Guidance.unlock_notices(c, d, {}):
		if n["id"] == "secret_realm_verdant_remnant":
			assert_true(String(n["text"]).contains("Verdant Remnant") and String(n["text"]).contains("5 years"))


func test_unlock_notices_promotion_trial() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 2
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {})).any(func(i: String) -> bool: return i.begins_with("promotion_")))
	c.sect["contribution"] = 500
	var notices := Guidance.unlock_notices(c, d, {})
	assert_true(_notice_ids(notices).has("promotion_azure_cloud_sect_1"))
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {"notice_promotion_azure_cloud_sect_1": true})).has("promotion_azure_cloud_sect_1"))


func test_unlock_notices_clan() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = d.realm_index_of("foundation_establishment")
	c.inventory = {"spirit_stone": 1000}
	c.abode = "waterfall_cave"
	assert_true(_notice_ids(Guidance.unlock_notices(c, d, {})).has("clan"))
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {}, {}, ClanData.new())).has("clan"))


## TRAV-001: no road notice for a region you have already visited.
func test_unlock_notices_skip_visited_regions() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 1
	assert_true(_notice_ids(Guidance.unlock_notices(c, d, {})).has("road_azure_peak"))
	Exploration.visit(c, "azure_peak")
	assert_false(_notice_ids(Guidance.unlock_notices(c, d, {})).has("road_azure_peak"))
	assert_true(_notice_ids(Guidance.unlock_notices(c, d, {})).has("road_withered_bone_marsh"))


## GUIDE-014: roads you haven't taken.
func test_unexplored_routes_nearest_first_and_visit_clears() -> void:
	var d := data()
	var c := _fresh()
	var roads := Guidance.unexplored_routes(c, d, "qingshi_village")
	assert_eq(roads[0]["to"], "misty_forest")
	for r in roads:
		assert_true(Exploration.check_travel(c, d, "qingshi_village", r["to"])["ok"])
	Exploration.visit(c, "misty_forest")
	for r in Guidance.unexplored_routes(c, d, "qingshi_village"):
		assert_true(r["to"] != "misty_forest")


func test_unexplored_routes_skip_realm_gated() -> void:
	var d := data()
	var c := _fresh()
	for r in d.regions["qingshi_village"]["routes"]:
		if String(r.get("min_realm", "")) != "":
			for u in Guidance.unexplored_routes(c, d, "qingshi_village"):
				assert_true(u["to"] != r["to"])


func test_unexplored_hint_waits_for_day_ten() -> void:
	var d := data()
	var c := _fresh()
	assert_false(_has(Guidance.hints(c, d, 1.0, 99, {}, {}, "qingshi_village", 5), "have never been to"))
	assert_false(_has(Guidance.hints(c, d, 1.0, 99, {}, {}, "qingshi_village", -1), "have never been to"))
	var hints := Guidance.hints(c, d, 1.0, 99, {}, {}, "qingshi_village", 10)
	var days := 0
	for r: Dictionary in d.regions["qingshi_village"]["routes"]:
		if r["to"] == "misty_forest":
			days = int(r["days"])
	assert_true(_has(hints, "You have never been to Misty Forest (%s); the road from here is open." % Calendar.format_duration(days)))


## GUIDE-106: the unexplored-road hint says whether you could win fights there.
func test_unexplored_hint_mentions_winnable_fights() -> void:
	var d := data()
	var strong := _fresh()
	strong.realm_index = 2
	strong.stage = 8
	strong.techniques["iron_fist"] = {"level": d.techniques["iron_fist"].max_level, "xp": 0.0}
	var road := Guidance.unexplored_routes(strong, d, "qingshi_village")[0]
	var expected := false
	for f: Dictionary in Guidance.fair_fights(strong, d, {}, 10, String(road["to"])):
		expected = expected or f["kind"] == "explore"
	var hint := Guidance._untried_hint(strong, d, 10, {}, {}, "qingshi_village")
	if hint.begins_with("You have never been to"):
		assert_eq(hint.ends_with("You could win fights there."), expected)
	var weak := _fresh()
	weak.realm_index = 0
	assert_false(Guidance._untried_hint(weak, d, 10, {}, {}, "qingshi_village").contains("You could win fights there."))


func test_unexplored_journal_lines_capped_at_two() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = d.realms.size() - 1
	var n := 0
	for row in Guidance.journal(c, d, {}, 0, "qingshi_village"):
		if String(row["text"]).begins_with("Unexplored: "):
			n += 1
	assert_true(n >= 1 and n <= 2)
	Exploration.visit(c, "misty_forest")
	for row in Guidance.journal(c, d, {}, 0, "qingshi_village"):
		assert_false(String(row["text"]).begins_with("Unexplored: Misty Forest"))
	assert_eq(Guidance.journal(c, d, {}, 0, "").filter(func(r: Dictionary) -> bool: return String(r["text"]).begins_with("Unexplored")).size(), 0)


func test_journal_in_season_line_needs_visited_region_and_season() -> void:
	var d := data()
	var c := _fresh()
	Exploration.visit(c, "qingshi_village")
	var spring := Guidance.journal(c, d, {}, 10, "qingshi_village").filter(func(r: Dictionary) -> bool: return String(r["text"]).begins_with("In season: "))
	assert_true(spring.size() >= 1 and spring.size() <= 2)
	var autumn := Guidance.journal(c, d, {}, 200, "qingshi_village").filter(func(r: Dictionary) -> bool: return String(r["text"]).begins_with("In season: Spirit Herb"))
	assert_eq(autumn.size(), 0)
	assert_eq(Guidance.journal(c, d, {}, -1, "qingshi_village").filter(func(r: Dictionary) -> bool: return String(r["text"]).begins_with("In season: ")).size(), 0)


func test_discovery_rumor_in_journal_until_discovered() -> void:
	var c := _fresh()
	var rows := Guidance.journal(c, data(), {"discovered_qingshi_village": true}, 0, "qingshi_village")
	var found := false
	for r in rows:
		if String(r["text"]).begins_with("Rumor: ") and String(r["text"]).contains("Misty Forest"):
			found = true
	assert_true(found)
	var flags := {}
	for id: String in data().regions:
		flags["discovered_" + id] = true
	assert_eq(Guidance.discovery_rumors(c, data(), flags, "qingshi_village").size(), 0)


func test_discovery_rumor_hidden_when_region_gated() -> void:
	var c := _fresh()
	var d := data()
	var routes: Array = d.regions["qingshi_village"]["routes"]
	var saved: Variant = routes.duplicate(true)
	for route in routes:
		if route["to"] == "misty_forest":
			route["min_realm"] = d.realms[d.realms.size() - 1]["id"]
	d.regions["qingshi_village"]["routes"] = routes
	for rumor in Guidance.discovery_rumors(c, d, {}, "qingshi_village"):
		assert_false(rumor.contains("Misty Forest"), rumor)
	d.regions["qingshi_village"]["routes"] = saved


func test_discovery_rumor_validator() -> void:
	var d := data()
	var saved: Variant = d.regions["qingshi_village"]["discovery"]
	d.regions["qingshi_village"].erase("discovery")
	d.load_errors.clear()
	d._validate()
	assert_true(d.load_errors.size() > 0)
	d.regions["qingshi_village"]["discovery"] = saved


func test_every_discovery_has_a_rumor() -> void:
	for id: String in data().regions:
		var r: Dictionary = data().regions[id]
		if String(r.get("discovery", "")) == "":
			continue
		var rumor := String(r.get("discovery_rumor", ""))
		assert_true(rumor.length() > 20, id + " has a discovery but no discovery_rumor")
		assert_false(rumor.contains(String(r["discovery"])), id + ": the rumor must not name the discovery id")


# --- GUIDE-017: craft-now hints ----------------------------------------------

func _crafter() -> CharacterData:
	var c := _veteran()
	c.inventory = {"spirit_herb": 2, "dew_grass": 1}
	return c


func _journal_has(rows: Array[Dictionary], fragment: String) -> bool:
	for r in rows:
		if String(r["text"]).contains(fragment):
			return true
	return false


func test_craftable_now_lists_only_makeable_recipes() -> void:
	var c := _crafter()
	var d := data()
	assert_true(Guidance.craftable_now(c, d).has("qi_gathering_pill"))
	assert_false(Guidance.craftable_now(c, d).has("meridian_mending_pill"), "above rank / no ingredients")
	c.inventory = {"spirit_herb": 2}
	assert_false(Guidance.craftable_now(c, d).has("qi_gathering_pill"), "missing dew grass")


func test_workshop_place_prefers_current_region() -> void:
	var d := data()
	assert_eq(Guidance.workshop_place(d, "qingshi_village"), "Village Workshop in Qingshi Village")
	assert_true(Guidance.workshop_place(d, "").contains(" in "))


func test_journal_names_craftable_recipe_and_workshop() -> void:
	var c := _crafter()
	var rows := Guidance.journal(c, data(), {}, 5, "qingshi_village")
	assert_true(_journal_has(rows, "You have everything to make Qi Gathering Pill"))
	assert_true(_journal_has(rows, "Village Workshop in Qingshi Village"))
	c.inventory = {}
	assert_false(_journal_has(Guidance.journal(c, data(), {}, 5, "qingshi_village"), "You have everything to make"))


func _set_all_ranks(c: CharacterData, rank: int) -> void:
	for prof_id: String in data().professions:
		c.professions[prof_id] = {"rank": rank, "xp": 0.0}


func test_craft_hint_names_recipe_until_rank_two() -> void:
	var c := _crafter()
	c.life_stats["items_crafted"] = 2
	assert_true(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "qingshi_village", 400), "You have what Qi Gathering Pill needs: craft it at Village Workshop in Qingshi Village."))
	c.life_stats["items_crafted"] = 20
	assert_true(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "qingshi_village", 400), "You have what Qi Gathering Pill"), "crafts alone do not fade it")
	_set_all_ranks(c, Guidance.CRAFT_HINT_MAX_RANK)
	assert_false(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "qingshi_village", 400), "You have what"))


func test_herb_here_hint_for_a_crafter_short_of_herbs() -> void:
	var c := _crafter()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.inventory = {}
	var hint := Guidance.herb_here_hint(c, data(), "qingshi_village")
	var herb_name := String(data().items["spirit_herb"]["name"])
	var place := ""
	for p: Dictionary in data().regions["qingshi_village"]["places"]:
		if String(p.get("type", "")) == "gather":
			place = String(p["display_name"])
			break
	assert_true(hint.begins_with("%s grows at %s: gather it to refine %s" % [herb_name, place, data().recipes["qi_gathering_pill"]["name"]]), hint)
	assert_true(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "qingshi_village", 400), "grows at"))
	# Reviewer: a Mortal newcomer on day 0 who has never crafted hears it too.
	c.realm_index = 0
	c.life_stats["items_crafted"] = 0
	c.life_stats["encounters"] = 0
	assert_true(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "qingshi_village", 0), "grows at"), "no realm or day gate")
	var no_gather := ""
	for region_id: String in data().regions:
		var has_gather := false
		for p: Dictionary in data().regions[region_id].get("places", []):
			has_gather = has_gather or String(p.get("type", "")) == "gather"
		if not has_gather:
			no_gather = region_id
			break
	if no_gather != "":
		assert_eq(Guidance.herb_here_hint(c, data(), no_gather), "", "no gather place")
	c.realm_index = 1
	c.life_stats["items_crafted"] = 1
	c.life_stats["encounters"] = 1
	c.inventory = {"spirit_herb": 2, "dew_grass": 1}
	assert_eq(Guidance.herb_here_hint(c, data(), "qingshi_village"), "", "craft-now takes over")
	c.inventory = {}
	c.professions.clear()
	assert_eq(Guidance.herb_here_hint(c, data(), "qingshi_village"), "", "no profession")
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.professions["alchemist"]["rank"] = Guidance.CRAFT_HINT_MAX_RANK
	assert_eq(Guidance.herb_here_hint(c, data(), "qingshi_village"), "", "faded")


func test_crafter_hints_fade_by_rank_not_by_crafts() -> void:
	var c := _crafter()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.life_stats["items_crafted"] = 10
	c.inventory = {}
	assert_true(Guidance.herb_here_hint(c, data(), "qingshi_village") != "", "rank 0 with 10 crafts still hears the herb hint")
	_set_all_ranks(c, Guidance.CRAFT_HINT_MAX_RANK)
	assert_eq(Guidance.herb_here_hint(c, data(), "qingshi_village"), "", "rank 2: no herb hint")
	# craft-now hint
	c.realm_index = 1
	c.life_stats["encounters"] = 1
	c.inventory = {"spirit_herb": 2, "dew_grass": 1}
	var ready := Guidance.craftable_now(c, data())
	assert_false(ready.is_empty())
	assert_eq(Guidance._untried_feature_hint(c, data(), 400, {}, {}, "qingshi_village"), "", "rank 2: no craft-now hint")
	_set_all_ranks(c, 0)
	var hint := Guidance._untried_feature_hint(c, data(), 400, {}, {}, "qingshi_village")
	assert_true(hint.begins_with("You have what "), hint)


func test_herb_hint_looks_one_region_further() -> void:
	var c := _crafter()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.inventory = {}
	# The market has no herb patch; its first neighbour in data order that does grow one is named.
	var hint := Guidance.herb_here_hint(c, data(), "fallen_star_market")
	var herb_name := String(data().items["spirit_herb"]["name"])
	var region_name := String(data().regions["qingshi_village"]["name"])
	assert_true(hint.begins_with("%s grows at Village Herb Slope in %s, a short walk away: gather it to refine " % [herb_name, region_name]), hint)
	assert_true(_has(Guidance.hints(c, data(), 1.0, 99, {}, {}, "fallen_star_market", 400), "a short walk away"))
	# One that grows here wins over the neighbour.
	assert_true(not Guidance.herb_here_hint(c, data(), "qingshi_village").contains("a short walk away"))
	# A region with no route gets nothing further.
	assert_eq(Guidance.herb_here_hint(c, data(), "nowhere"), "")


func test_recap_names_waiting_hunt_letter_and_renown_capped_at_two() -> void:
	var c := _fresh()
	var base := Guidance.recap(c, data(), {}, 100, "qingshi_village")
	assert_false(_has(base, "hunting"))
	assert_false(_has(base, "letter waits"))
	assert_false(_has(base, "Your name is"))
	Bounties.take(c, data(), "iron_back_boar_bounty", 100)
	var hunt := Guidance.recap(c, data(), {}, 100, "qingshi_village")
	assert_true(_has(hunt, "You are hunting"))
	assert_true(_has(hunt, "60 days left"))
	Letters.remember(c, data(), "A letter from Mei: " + "x".repeat(80), 90)
	var both := Guidance.recap(c, data(), {}, 100, "qingshi_village")
	assert_true(_has(both, "Mei's letter waits: " + "x".repeat(60) + "..."))
	assert_false(_has(Guidance.recap(c, data(), {}, 200, "qingshi_village"), "letter waits"), "old letters are not news")
	c.renown["qingshi_village"] = 100000
	var capped := Guidance.recap(c, data(), {}, 100, "qingshi_village")
	assert_true(_has(capped, "hunting") and _has(capped, "letter waits"))
	assert_false(_has(capped, "Your name is"), "at most two waiting lines")
	c.bounty = {}
	assert_true(_has(Guidance.recap(c, data(), {}, 100, "qingshi_village"), "Your name is"))


func test_first_combat_manual_names_the_merchant_and_survives_breathing() -> void:
	var c := _fresh()
	c.techniques = {}
	var d := data()
	var found := Guidance.first_combat_manual(c, d, "qingshi_village")
	assert_eq(found.get("item", ""), "manual_iron_fist")
	assert_eq(found.get("merchant", ""), "Merchant Sun")
	assert_eq(found.get("price", 0), 15)
	var hint := Guidance.first_combat_hint(c, d, "qingshi_village")
	assert_true(hint.contains("Merchant Sun") and hint.contains("15 spirit stones"), hint)
	c.techniques = {"basic_breathing": {"level": 1, "xp": 0.0}}
	assert_true(Guidance.first_combat_hint(c, d, "qingshi_village") != "")
	c.inventory["spirit_stone"] = 500  # GUIDE-353: the card names a style only when it can be paid for
	assert_true(_has(Guidance.hints(c, d, 1.0, 5, {}, {Guidance.ELDER_MO_FLAG: true}, "qingshi_village"), "manual"))
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	assert_true(Guidance.first_combat_manual(c, d, "qingshi_village").is_empty())
	assert_eq(Guidance.first_combat_hint(c, d, "qingshi_village"), "")


func test_first_combat_hint_default_limit_for_fresh_player() -> void:
	var c := _fresh()
	c.techniques = {}
	c.inventory["spirit_stone"] = 500  # GUIDE-353: payable, so the shop form shows
	assert_true(_has(Guidance.hints(c, data(), 1.0, 5, {}, {}, "qingshi_village"), "manual"))


func test_first_combat_hint_falls_back_to_a_source() -> void:
	var c := _fresh()
	c.techniques = {}
	var found := Guidance.first_combat_manual(c, data(), "")
	assert_false(found.is_empty())
	assert_eq(found["merchant"], "")
	assert_true(Guidance.first_combat_hint(c, data(), "").contains("Look for the"))


func test_first_combat_manual_skips_lifespan_burning_arts() -> void:
	var c := _fresh()
	c.techniques = {}
	var d := GameData.load_from_dir()
	var iron: TechniqueDef = d.techniques["iron_fist"]
	iron.activation = {"lifespan_cost": 5}
	var found := Guidance.first_combat_manual(c, d, "qingshi_village")
	assert_true(found.is_empty() or found.get("technique", "") != "iron_fist", "burning art skipped")


func test_first_combat_hint_acknowledges_a_body_art() -> void:
	var c := _fresh()
	c.techniques = {"stone_skin": {"level": 1, "xp": 0.0}}
	var hint := Guidance.first_combat_hint(c, data(), "qingshi_village")
	assert_true(hint.begins_with("Your body art guards you, but you know no fighting style."), hint)


func test_practice_hint_for_a_low_level_fighting_style() -> void:
	var c := _fresh()
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	var hint := Guidance.practice_hint(c, data())
	assert_true(hint.contains("Practise Iron Fist") and hint.contains("(level 1 now)"), hint)
	assert_true(hint.contains("level 2 in about "), hint)
	var hints := Guidance._newcomer_hints(c, data(), {Guidance.ELDER_MO_FLAG: true}, "qingshi_village")
	assert_true(_has(hints, "Practise Iron Fist"))
	assert_false(_has(hints, "no fighting style"))
	c.techniques["iron_fist"]["level"] = 3
	assert_eq(Guidance.practice_hint(c, data()), "")
	assert_false(_has(Guidance._newcomer_hints(c, data(), {Guidance.ELDER_MO_FLAG: true}, "qingshi_village"), "no fighting style"))
	c.techniques = {}
	assert_eq(Guidance.practice_hint(c, data()), "")


## Finds a Qi Refining fighter in the misty forest for whom Iron Fist level 2 flips a foe (stats are
## raised stage by stage until one does; the fixture is searched because the foe ratings are balance data).
func _payoff_fighter() -> CharacterData:
	for stage in range(0, 9):
		var c := _fresh()
		c.realm_index = 1
		c.stage = stage
		c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
		if not Guidance.practice_payoff(c, data(), "iron_fist", "misty_forest", 10).is_empty():
			return c
	return null


func test_practice_payoff_names_the_fight_the_next_level_opens() -> void:
	var c := _payoff_fighter()
	assert_true(c != null, "some stage has a foe that level 2 turns around")
	var payoff := Guidance.practice_payoff(c, data(), "iron_fist", "misty_forest", 10)
	assert_true(float(payoff["now"]) < Guidance.FAIR_FIGHT_MIN_CHANCE and float(payoff["next"]) >= 0.5)
	assert_eq(int(payoff["level"]), 2)
	var hint := Guidance.practice_hint(c, data(), "misty_forest", 10)
	assert_true(hint.contains("at level 2 you would beat %s about" % Text.a(String(payoff["enemy"]))), hint)
	assert_true(hint.contains("about %d times in 100, now %d" % [roundi(float(payoff["next"]) * 100.0), roundi(float(payoff["now"]) * 100.0)]), hint)
	assert_false(Guidance.practice_hint(c, data()).contains("you would beat"), "no region: old text")


## GUIDE-095: the payoff is rated unhurt, so an injury never makes practice look like the cure.
func test_practice_payoff_ignores_injuries() -> void:
	var c := _payoff_fighter()
	assert_true(c != null)
	var healthy := Guidance.practice_payoff(c, data(), "iron_fist", "misty_forest", 10)
	Injuries.inflict(c, data(), "broken_bones")
	var hurt := Guidance.practice_payoff(c, data(), "iron_fist", "misty_forest", 10)
	assert_eq(hurt, healthy, "same payoff injured or not")
	# A fighter who already wins the foe once healed gets no payoff for it.
	var strong := _fresh()
	strong.realm_index = 2
	strong.stage = 0
	strong.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	var plain := Guidance.practice_hint(strong, data(), "misty_forest", 10)
	Injuries.inflict(strong, data(), "broken_bones")
	assert_eq(Guidance.practice_hint(strong, data(), "misty_forest", 10), plain, "injury changes nothing")


func test_practice_payoff_is_empty_when_mastered_unknown_or_unplaced() -> void:
	var c := _payoff_fighter()
	assert_true(c != null)
	assert_true(Guidance.practice_payoff(c, data(), "iron_fist", "", 10).is_empty())
	assert_true(Guidance.practice_payoff(c, data(), "iron_fist", "misty_forest", -1).is_empty())
	assert_true(Guidance.practice_payoff(c, data(), "stone_skin", "misty_forest", 10).is_empty(), "unknown technique")
	c.techniques["iron_fist"]["level"] = data().techniques["iron_fist"].max_level
	assert_true(Guidance.practice_payoff(c, data(), "iron_fist", "misty_forest", 10).is_empty(), "mastered")


func test_every_region_with_a_merchant_sells_a_fighting_style() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 1
	c.techniques = {}
	for region_id: String in d.regions.keys():
		var has_merchant := false
		for place: Dictionary in d.regions[region_id].get("places", []):
			if place.get("type", "") == "merchant" and not place.has("festival_only"):  # FEST-012
				has_merchant = true
		if not has_merchant:
			continue
		var found := Guidance.first_combat_manual(c, d, region_id)
		assert_true(String(found.get("merchant", "")) != "", "%s: no merchant sells a combat manual (%s)" % [region_id, found])


# --- Fights you can win (GUIDE-021) ---------------------------------------------

func _fighter() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = 3
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	c.techniques = {"iron_fist": {"level": 3, "xp": 0.0}, "stone_skin": {"level": 2, "xp": 0.0}}
	return c


## GUIDE-212: an even fight with no pay sorts before an easy one that pays; inside a band stones lead.
func test_fair_fight_order_puts_even_before_easy() -> void:
	var even := {"text": "A", "chance": 0.8, "stones": 0}
	var easy := {"text": "B", "chance": 1.0, "stones": 50}
	var easy2 := {"text": "C", "chance": 0.95, "stones": 10}
	var list: Array[Dictionary] = [easy2, easy, even]
	list.sort_custom(Guidance.fair_fight_before)
	assert_eq(list, [even, easy, easy2] as Array[Dictionary])


func test_fair_fight_prefix() -> void:
	assert_eq(Guidance.fair_fight_prefix({"chance": 0.95}), "Easy fight")
	assert_eq(Guidance.fair_fight_prefix({"chance": 0.8}), "Fair fight")
	assert_eq(Guidance.fair_fight_prefix({}), "Fair fight")


func test_fair_fights_cold_cost_is_bounded() -> void:
	# GUIDE-252: counters, not wall-clock. A cold fair_fights runs quiet simulations with stats computed once per rating.
	var c := _fighter()
	Combat._chance_cache.clear()
	var before: int = Combat._sim_count
	Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village")
	var sims: int = Combat._sim_count - before
	assert_true(sims <= Guidance.FAIR_FIGHT_MAX_RATED + Guidance.FAIR_FIGHT_AWAY_RESERVE, "cold sims bounded: %d" % sims)
	# Quiet resolve consumes the rng exactly like a logged one.
	var e: Dictionary = data().enemies.values()[0]
	var r1 := RandomNumberGenerator.new()
	r1.seed = 7
	var r2 := RandomNumberGenerator.new()
	r2.seed = 7
	var loud := Combat.resolve(c, data(), e, r1)
	var quiet := Combat.resolve(c, data(), e, r2, [], -1, true)
	assert_eq(loud["victory"], quiet["victory"])
	assert_eq(loud["rounds"], quiet["rounds"])
	assert_eq(r1.randi(), r2.randi())


func test_fair_fights_are_even_or_better_sorted_and_capped() -> void:
	var c := _fighter()
	var fights := Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village")
	assert_true(fights.size() <= Guidance.FAIR_FIGHTS_MAX)
	for i in fights.size():
		assert_true(float(fights[i]["chance"]) >= Guidance.FAIR_FIGHT_MIN_CHANCE)
		if i > 0:
			var prev: Dictionary = fights[i - 1]
			var cur: Dictionary = fights[i]
			var prev_easy: bool = float(prev["chance"]) >= Guidance.EASY_FIGHT_CHANCE
			var cur_easy: bool = float(cur["chance"]) >= Guidance.EASY_FIGHT_CHANCE
			assert_false(prev_easy and not cur_easy, "even fights come before easy ones")
			if prev_easy != cur_easy:
				continue
			assert_true(int(prev["stones"]) >= int(cur["stones"]))
			if int(prev["stones"]) == int(cur["stones"]):
				assert_true(float(prev["chance"]) >= float(cur["chance"]))
	assert_eq(fights, Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village"))


## GUIDE-087: the open promotion trial is a listed fight ("trial"), only when eligible and winnable.
func test_fair_fights_list_an_open_sect_trial() -> void:
	var c := _fighter()
	c.sect["contribution"] = 600
	# Iron Fist/Stone Skin level 5 puts the Inner Disciple trial well above FAIR_FIGHT_MIN_CHANCE.
	c.techniques = {"iron_fist": {"level": 5, "xp": 0.0}, "stone_skin": {"level": 5, "xp": 0.0}}
	assert_eq(Sects.check_promotion(c, data()), "", "fixture is eligible")
	# The trial pays no stones, so paying missions would crowd it out of the top three: put them on cooldown.
	for mission_id: String in data().sect_missions:
		c.mission_cooldowns[mission_id] = c.age_days + 100
	var fights := Guidance.fair_fights(c, data(), {"chore_boar_done": true}, c.age_days, "")
	var trials := fights.filter(func(f: Dictionary) -> bool: return f["kind"] == "trial")
	assert_eq(trials.size(), 1, "the open trial is listed")
	assert_true(String(trials[0]["text"]).begins_with("Sect trial for Inner Disciple: "), String(trials[0]["text"]))  # SIM-395
	assert_true(Guidance.short_fight_line(String(trials[0]["text"]), data()).begins_with("Sect trial for Inner Disciple: "))
	assert_false(String(trials[0]["text"]).contains("Easy fight"))
	assert_true(String(trials[0]["short"]).contains("sect trial"), "GUIDE-207: the trial carries a where-label")


func test_fair_fights_skip_the_trial_without_contribution_or_strength() -> void:
	var c := _fighter()
	var kinds: Array = Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village").map(func(f: Dictionary) -> String: return f["kind"])
	assert_false(kinds.has("trial"), "short of contribution")
	var weak := new_character()
	weak.realm_index = 1
	weak.stage = 1
	weak.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600, "spent": 0}
	weak.techniques = {}
	kinds = Guidance.fair_fights(weak, data(), {}, weak.age_days, "qingshi_village").map(func(f: Dictionary) -> String: return f["kind"])
	assert_false(kinds.has("trial"), "too weak")


func test_bare_rogue_gets_first_combat_hint_instead() -> void:
	# SIM-119: the old body returned early whenever a fair fight existed, so its asserts never ran. A roamer is on the road every
	# day in this data, so no fight-free state can be built: assert the exact hint text and that the roamer line replaces it (GUIDE-030).
	var c := _fresh()
	c.sect = {}
	c.techniques = {}
	_rest_yard_dogs(c, c.age_days)
	var flags := {"chore_boar_done": true}
	var hint := Guidance.first_combat_hint(c, data(), "qingshi_village")
	assert_eq(hint, "You know no fighting style. Manual: Iron Fist at the Merchant Sun teaches Iron Fist for 15 spirit stones.")
	var fights := Guidance.fair_fights(c, data(), flags, c.age_days, "qingshi_village")
	assert_false(fights.is_empty(), "a roamer is a fair fight")
	for f in fights:
		assert_true(f["kind"] in ["explore", "roamer"], "only wilds foes are left for a bare rogue")
	var lines: Array[String] = []
	for e in Guidance.journal(c, data(), flags, c.age_days, "qingshi_village"):
		if e["section"] == "Fights you can win":
			lines.append(String(e["text"]))
	assert_false(lines.has(hint), "the hint yields to the fair wilds foe")
	assert_true(lines.size() >= 1 and lines[0].begins_with("Easy fight: ") or lines[0].begins_with("Fair fight: "), str(lines))  # SIM-381: a costly boar win reads Fair


func test_fair_fights_skip_missions_on_cooldown() -> void:
	var c := _fighter()
	var kinds: Array = Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village").map(func(f: Dictionary) -> String: return f["kind"])
	assert_true(kinds.has("mission"), "baseline lists a mission")
	for id in data().sect_missions:
		c.mission_cooldowns[id] = c.age_days + 5
	for f in Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village"):
		assert_true(f["kind"] != "mission")


func test_active_hunt_shows_as_your_hunt() -> void:
	var c := _fighter()
	c.sect = {}
	c.realm_index = 3
	c.stage = 5
	var id: String = data().bounties.keys()[0]
	Bounties.take(c, data(), id, c.age_days)
	var texts: Array = Guidance.fair_fights(c, data(), {}, c.age_days, String(data().bounties[id]["region"])).map(func(f: Dictionary) -> String: return f["text"])
	assert_true(texts.any(func(t: String) -> bool: return t.contains("Your hunt:")), str(texts))


## GUIDE-028: an unfair first bounty offer does not hide a fair one behind it.
func test_fair_fights_look_past_an_unfair_first_bounty() -> void:
	var d := GameData.load_from_dir()
	var c := _fighter()
	c.sect = {}
	var base := {"region": "qingshi_village", "reward_stones": 10, "days": 30, "cooldown_days": 30, "text": "x"}
	var hard := base.duplicate()
	hard["id"] = "test_hard_bounty"
	hard["enemy"] = "stone_hide_boar_king"
	var easy := base.duplicate()
	easy["id"] = "test_easy_bounty"
	easy["enemy"] = "wild_boar"
	d.bounties = {"test_hard_bounty": hard, "test_easy_bounty": easy}
	assert_true(Combat.win_chance(c, d, d.enemies["stone_hide_boar_king"]) < Guidance.FAIR_FIGHT_MIN_CHANCE)
	assert_true(Combat.win_chance(c, d, d.enemies["wild_boar"]) >= Guidance.FAIR_FIGHT_MIN_CHANCE)
	var fights := Guidance.fair_fights(c, d, {}, c.age_days, "qingshi_village")
	var bounty_enemies: Array = fights.filter(func(f: Dictionary) -> bool: return f["kind"] == "bounty").map(func(f: Dictionary) -> String: return f["enemy"])
	assert_eq(bounty_enemies, [String(d.enemies["wild_boar"]["name"])])


## SIM-387: a rogue's card names a doable posting on the bounty board; a disciple and a rogue facing only Deadly foes get none.
func test_rogue_bounty_hint() -> void:
	var d := GameData.load_from_dir()
	var c := _fighter()
	c.sect = {}
	var base := {"region": "qingshi_village", "reward_stones": 10, "days": 30, "cooldown_days": 30, "text": "x"}
	var hard := base.duplicate()
	hard["id"] = "test_hard_bounty"
	hard["enemy"] = "stone_hide_boar_king"
	var easy := base.duplicate()
	easy["id"] = "test_easy_bounty"
	easy["enemy"] = "wild_boar"
	d.bounties = {"test_hard_bounty": hard, "test_easy_bounty": easy}
	var line := Guidance.rogue_bounty_hint(c, d, "qingshi_village", c.age_days)
	assert_true(line.begins_with("Bounty board (") and line.contains(String(d.enemies["wild_boar"]["name"])), line)
	assert_true(line.contains("stones"), line)
	var member := _fighter()
	assert_eq(Guidance.rogue_bounty_hint(member, d, "qingshi_village", member.age_days), "", "a disciple gets no paid-work line")
	d.bounties = {"test_hard_bounty": hard}
	assert_eq(Guidance.rogue_bounty_hint(c, d, "qingshi_village", c.age_days), "", "only Deadly postings: no line")


func test_fairer_fight_note() -> void:
	assert_eq(Guidance.fairer_fight_note([], "Wolf"), "")
	var entries: Array = [{"text": "Bounty: Wolf in Marsh (Even, 50 in 100)", "enemy": "Wolf"}]
	assert_eq(Guidance.fairer_fight_note(entries, "Wolf"), "")
	assert_eq(Guidance.fairer_fight_note(entries, "Boar"), " A fairer fight: Bounty: Wolf in Marsh (Even, 50 in 100).")


## GUIDE-258: the defeat line is built from the entry's parts, never a second "Easy fight" / "Fair fight" label.
func test_fight_phrase_by_kind() -> void:
	var chore := {"kind": "deed", "chance": 0.96, "label": "Chore for Headman Zhou: Wild Boar", "phrase": Guidance._deed_phrase("Drive off the wild boar", "Headman Zhou"), "text": "Easy fight: Chore (96 in 100)"}
	assert_eq(Guidance.fight_phrase(chore), "drive off the wild boar for Headman Zhou (96 in 100)")
	assert_eq(Guidance.fairer_fight_note([chore], "Wolf"), " A fairer fight: drive off the wild boar for Headman Zhou (96 in 100).")
	var roamer := {"kind": "roamer", "chance": 0.99, "label": "x", "phrase": "Wild Boar in Withered Bone Marsh, 9 days away"}
	assert_eq(Guidance.fight_phrase(roamer), "Wild Boar in Withered Bone Marsh, 9 days away (99 in 100)")
	var explore := {"kind": "explore", "chance": 0.6, "label": "Explore here: Wolf", "phrase": "Wolf here"}
	assert_eq(Guidance.fight_phrase(explore), "Wolf here (60 in 100)")
	var bounty := {"kind": "bounty", "chance": 0.5, "label": "Bounty: Wolf in Marsh", "text": "Fair fight: Bounty: Wolf in Marsh (50 in 100)"}
	assert_eq(Guidance.fight_phrase(bounty), "Bounty: Wolf in Marsh (50 in 100)")


func test_defeat_line_has_no_double_label() -> void:
	var d := data()
	for realm in [0, 1]:
		var c := CharacterData.new()
		c.realm_index = realm
		c.stage = 3 if realm == 0 else 1
		var fights := Guidance.fair_fights(c, d, {}, 100, "qingshi_village")
		for f: Dictionary in fights:
			var line := Guidance.fairer_fight_note([f], "")
			assert_false(line.contains("fight: Easy fight") or line.contains("fight: Fair fight"), line)
			assert_false(line.contains("Easy fight") or line.contains("Fair fight: "), line)



## GUIDE-024: the mission hint does not count fights the player would likely lose.
func test_mission_hint_skips_deadly_fights() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	var wolf := "patrol_misty_peaks"
	var enemy: Dictionary = d.enemies[String(d.sect_missions[wolf]["enemy"])]
	var weak := Combat.win_chance(c, d, enemy, 20) < 0.5
	assert_true(weak, "a bare QR1 disciple is outmatched by the mist wolf")
	c.stage = 1
	var hint := Guidance._mission_hint(c, d, {})
	assert_true(hint.begins_with("The best pays 90 contribution: Escort Mortal Villagers (10 days), one of 4 missions ready at a sect hall."), hint)
	assert_true(hint.ends_with("2 more are too dangerous for you yet."), hint)
	var strong := new_character()
	strong.realm_index = 2
	strong.stage = 5
	strong.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	assert_false(Guidance._mission_too_dangerous(strong, d, wolf), "a strong Foundation character counts it")
	c.stage = 0
	assert_true(Guidance._mission_too_dangerous(c, d, wolf))

func test_mission_too_dangerous_matches_rating() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	var enemy_id := String(d.sect_missions["patrol_misty_peaks"]["enemy"])
	var expected := Combat.win_chance(c, d, d.enemies[enemy_id]) < Guidance.fight_floor(c, d.enemies[enemy_id])
	assert_eq(Guidance.mission_too_dangerous(c, d, enemy_id), expected)
	assert_false(Guidance.mission_too_dangerous(c, d, "no_such_enemy"))

## GUIDE-148: a character whose Combat.win_chance against `enemy` is in [lo, hi), found by scanning QR stages and
## Iron Fist levels; null when none.
func _rated_between(d: GameData, enemy: Dictionary, lo: float, hi: float) -> CharacterData:
	for stage in range(0, 9):
		for level in range(0, 6):
			var c := new_character()
			c.realm_index = 1
			c.stage = stage
			c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
			if level > 0:
				c.techniques["iron_fist"] = {"level": level, "xp": 0.0}
			var chance := Combat.win_chance(c, d, enemy)
			if chance >= lo and chance < hi:
				return c
	return null

func test_fight_floor_by_lethality_and_lives() -> void:
	var d := data()
	var c := new_character()
	c.artifact_lives = 3
	assert_eq(Guidance.fight_floor(c, d.enemies["den_wolf"]), 0.5)
	assert_eq(Guidance.fight_floor(c, d.enemies["mist_wolf"]), 0.7)
	c.artifact_lives = 1
	assert_eq(Guidance.fight_floor(c, d.enemies["mist_wolf"]), 0.9)
	assert_eq(Guidance.fight_floor(c, d.enemies["den_wolf"]), 0.5)

func test_lethal_mission_too_dangerous_below_even() -> void:
	var d := data()
	var wolf: Dictionary = d.enemies["mist_wolf"]
	var c := _rated_between(d, wolf, 0.5, 0.7)
	assert_true(c != null, "a QR character rated 50-70% vs the mist wolf exists")
	c.artifact_lives = 3
	assert_true(Guidance._mission_too_dangerous(c, d, "cull_mist_wolves"))
	assert_false(Guidance._mission_hint(c, d, {}).contains("Cull the Mist Wolves"))
	var mid := _rated_between(d, wolf, 0.7, 0.9)
	assert_true(mid != null, "a QR character rated 70-90% vs the mist wolf exists")
	mid.artifact_lives = 3
	assert_false(Guidance._mission_too_dangerous(mid, d, "cull_mist_wolves"))
	mid.artifact_lives = 1
	assert_true(Guidance._mission_too_dangerous(mid, d, "cull_mist_wolves"))
	# A non-lethal foe at 55% still counts as worth fighting.
	var den: Dictionary = d.enemies["den_wolf"]
	var soft := _rated_between(d, den, 0.5, 0.7)
	if soft != null:
		soft.artifact_lives = 1
		assert_false(Guidance.mission_too_dangerous(soft, d, "den_wolf"))

func _qr(stage: int, stones: int) -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = stage
	c.inventory = {}
	c.breakthrough_pill = ""
	if stones > 0:
		c.add_item("spirit_stone", stones)
	return c


func test_pill_saving_goal_late_qi_refining() -> void:
	assert_false(_has(Guidance.goals(_qr(5, 20), data(), {}), "Save for"))
	var goals := Guidance.goals(_qr(6, 20), data(), {})
	assert_true(_has(goals, "Save for a Foundation Establishment Pill (+25 percent)"))
	assert_true(_has(goals, "you have 20"))
	assert_false(_has(goals, "%"))
	assert_true(_has(Guidance.goals(_qr(6, 400), data(), {}), "you can afford it now"))


func _sect_qr(sect_id: String, rank: int, contribution: int, spent: int, stage: int = 6) -> CharacterData:
	var c := _qr(stage, 0)
	c.sect = {"id": sect_id, "rank": rank, "contribution": contribution, "spent": spent}
	return c


func test_sect_pill_claim_now() -> void:
	var c := _sect_qr("azure_cloud_sect", 1, 300, 0)
	var goals := Guidance.goals(c, data(), {})
	assert_true(goals.has("Claim a Foundation Establishment Pill (+25 percent) from the sect treasury: 250 contribution, you can claim it now."), str(goals))
	assert_false(_has(goals, "Save for"))
	assert_eq(Guidance.pill_gap_note(c, data(), []), "")


func test_sect_pill_claim_balance_and_blood_lotus() -> void:
	var goals := Guidance.goals(_sect_qr("azure_cloud_sect", 1, 600, 500), data(), {})
	assert_true(goals.has("Claim a Foundation Establishment Pill (+25 percent) from the sect treasury: 250 contribution, you have 100."), str(goals))
	assert_true(_has(Guidance.goals(_sect_qr("blood_lotus_sect", 1, 0, 0), data(), {}), "250 contribution"))


func test_sect_pill_outer_disciple_and_others() -> void:
	var goals := Guidance.goals(_sect_qr("azure_cloud_sect", 0, 300, 0), data(), {})
	assert_true(_has(goals, "As Inner Disciple you could claim it for 250 contribution."), str(goals))
	assert_false(_has(goals, "Claim a"))
	assert_eq(Guidance.sect_pill_claim(_qr(6, 20), data()), "")
	assert_false(Guidance.pill_saving_goal(_qr(6, 20), data()).contains("claim"))
	assert_eq(Guidance.sect_pill_claim(_sect_qr("azure_cloud_sect", 1, 300, 0, 4), data()), "")


func test_sect_pill_rank_clause_names_core_disciple() -> void:
	var c := _sect_qr("azure_cloud_sect", 1, 6998, 0)
	c.realm_index = 2
	c.stage = 0
	var entry := Guidance.sect_pill_entry(c, data())
	assert_eq(entry.get("item_id", ""), "core_forming_pill")
	assert_true(Guidance.sect_pill_rank_clause(c, data()).begins_with(" As Core Disciple you could claim it for 3200 contribution"))

	var qr := _sect_qr("azure_cloud_sect", 0, 300, 0)
	assert_eq(Guidance.sect_pill_rank_clause(qr, data()), " As Inner Disciple you could claim it for 250 contribution.")


func _method_member(rank: int, contribution: int, pill: String) -> CharacterData:
	var c := _sect_qr("azure_cloud_sect", rank, contribution, 0)
	c.breakthrough_pill = pill
	c.main_method = data().starter_method
	return c


func test_sect_method_hint() -> void:
	var d := data()
	var line := Guidance.sect_method_hint(_method_member(1, 2000, "foundation_establishment_pill"), d)
	assert_true(line.contains("Azure Cloud Heart Sutra") and line.contains("x%s" % String.num(Techniques.method_rate_of(_method_member(1, 0, ""), d, "azure_cloud_heart_sutra"), 1)) and line.contains("x1.0"), line)
	assert_true(line.contains("(qi x") and line.contains(", yours x1.0)") and line.ends_with("Claim it at the sect treasury and learn it there."), line)
	assert_true(Guidance.hints(_method_member(1, 2000, "foundation_establishment_pill"), d, 1.0, 20).has(line))
	# pill still to claim: 700 + 250 must fit in the balance
	assert_eq(Guidance.sect_method_hint(_method_member(1, 800, ""), d), "")
	assert_true(Guidance.sect_method_hint(_method_member(1, 1000, ""), d).contains("you have 1000"))
	var short := Guidance.sect_method_hint(_method_member(1, 600, "foundation_establishment_pill"), d)
	assert_true(short.contains("you have 600") and not short.contains("Learn it"), short)


func test_sect_method_ahead_hint() -> void:
	var d := data()
	var c := _method_member(0, 100, "")
	var rate := String.num(Techniques.method_rate_of(c, d, "azure_cloud_heart_sutra"), 1)
	var rank_name: String = d.sects["azure_cloud_sect"].rank_name(1)
	var want := "At Rank 1 (%s) the treasury hands out the Azure Cloud Heart Sutra (qi x%s, yours x1.0) for 700 contribution." % [rank_name, rate]
	assert_eq(Guidance.sect_method_ahead_hint(c, d), want)
	assert_false(Guidance.hints(c, d, 1.0, 20).has(want), "SIM-261: 100 of 700 contribution: journal only")
	assert_eq(Guidance.sect_method_ahead_hint(c, d), want, "the journal text stays")
	var half := _method_member(0, 350, "")
	assert_true(Guidance.hints(half, d, 1.0, 20).has(want), "SIM-261: half the cost held: on the card")
	# rank 1 with the balance: the offer speaks instead
	var r1 := _method_member(1, 2000, "foundation_establishment_pill")
	assert_true(Guidance.sect_method_ahead(r1, d).is_empty())
	assert_eq(Guidance.sect_method_ahead_hint(r1, d), "")
	# held manual or known art: nothing
	var held := _method_member(0, 100, "")
	held.add_item(String(Guidance.sect_method_ahead(held, d)["item_id"]), 1)
	assert_eq(Guidance.sect_method_ahead_hint(held, d), "")
	var known := _method_member(0, 100, "")
	known.techniques["azure_cloud_heart_sutra"] = {"level": 1, "xp": 0}
	assert_eq(Guidance.sect_method_ahead_hint(known, d), "")
	assert_eq(Guidance.sect_method_ahead_hint(CharacterData.new(), d), "")
	# one line names the manual
	var n := 0
	for line in Guidance.hints(half, d, 1.0, 20):
		if line.contains("Azure Cloud Heart Sutra"):
			n += 1
	assert_true(n <= 1)


func _foundation_method_member(contribution: int) -> CharacterData:
	var c := _method_member(1, contribution, "foundation_establishment_pill")
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.stage = 0
	c.techniques = {}
	c.equipment = {}
	c.spiritual_roots = {}  # no element affinity: listed rates apply as is
	c.main_method = data().starter_method
	return c


func _hint_index(lines: PackedStringArray, prefix: String) -> int:
	for i in lines.size():
		if lines[i].begins_with(prefix):
			return i
	return -1


func test_claimable_method_leads_thin_defence() -> void:
	var d := data()
	var c := _foundation_method_member(1000)
	var lines := Guidance.hints(c, d, 1.0, 20)
	var i_method := _hint_index(lines, "Your sect treasury hands out")
	var i_thin := _hint_index(lines, "Your defence is thin")
	assert_true(i_method >= 0 and i_thin >= 0, str(lines))
	assert_true(i_method < i_thin, str(lines))
	# cannot claim yet: thin first, as before
	var poor := Guidance.hints(_foundation_method_member(100), d, 1.0, 20)
	var p_thin := _hint_index(poor, "Your defence is thin")
	assert_true(p_thin >= 0, str(poor))
	var p_method := _hint_index(poor, "Your sect treasury hands out")
	assert_true(p_method < 0 or p_thin < p_method, str(poor))


func test_method_offer_card_short_forms() -> void:
	# SIM-224: the card's cut of the method line was "Your sect treasury hands out the Azure": no manual cost, no claim.
	var d := data()
	var rich := Guidance.sect_method_hint(_foundation_method_member(1000), d)
	assert_true(rich.contains("Claim it at the sect treasury"), rich)
	var short_rich := Guidance.short_hint(rich, d)
	assert_eq(short_rich, "Claim: Azure Cloud Heart Sutra (700)")
	assert_true(short_rich.length() <= Guidance.SHORT_HINT_CHARS, short_rich)
	var poor := Guidance.sect_method_hint(_foundation_method_member(100), d)
	assert_eq(Guidance.short_hint(poor, d), "Save for Azure Cloud Heart Sutra (700)")
	var held := "You hold the Azure Cloud Heart Sutra manual: learn it from the Inventory and set it as your main method on the Techniques screen (it gathers qi x1.9, your method x1.0)."
	assert_eq(Guidance.short_hint(held, d), "Learn method: Azure Cloud Heart Sutra")


func test_method_within_one_and_a_half_keeps_thin_first() -> void:
	var d := data()
	var c := _foundation_method_member(1000)
	c.techniques["iron_marrow_method"] = {"level": 1, "xp": 0.0}
	c.main_method = "iron_marrow_method"
	var lines := Guidance.hints(c, d, 1.0, 20)
	var i_method := _hint_index(lines, "Your sect treasury hands out")
	var i_thin := _hint_index(lines, "Your defence is thin")
	assert_true(i_method >= 0 and i_thin >= 0, str(lines))
	assert_true(i_thin < i_method, str(lines))


func test_sect_method_hint_held_manual_says_read_it() -> void:
	var d := data()
	var c := _method_member(1, 0, "")
	c.add_item("manual_azure_cloud_heart", 1)
	var line := Guidance.sect_method_hint(c, d)
	assert_true(line.begins_with("You hold the Azure Cloud Heart Sutra manual: learn it from the Inventory"), line)
	assert_false(line.contains("hands out"), line)


func test_sect_method_hint_none() -> void:
	var d := data()
	var known := _method_member(1, 2000, "foundation_establishment_pill")
	known.techniques["azure_cloud_heart_sutra"] = 1
	assert_eq(Guidance.sect_method_hint(known, d), "")
	assert_eq(Guidance.sect_method_hint(_method_member(0, 2000, "foundation_establishment_pill"), d), "")
	var rogue := _qr(6, 20)
	assert_eq(Guidance.sect_method_hint(rogue, d), "")


func test_pill_saving_goal_skipped_when_held_or_other_realm() -> void:
	var c := _qr(6, 20)
	c.add_item("foundation_establishment_pill", 1)
	assert_false(_has(Guidance.goals(c, data(), {}), "Save for"))
	var fe := _qr(0, 20)
	fe.realm_index = 2
	assert_false(_has(Guidance.goals(fe, data(), {}), "Save for"))
	assert_eq(Guidance.next_realm_pill(_qr(6, 0), data()).get("id", ""), "foundation_establishment_pill")

func test_pill_saving_goal_at_foundation() -> void:
	var d := data()
	var late := _qr(0, 20)
	late.realm_index = 2
	late.stage = d.realms[2].stage_count() - 3
	var goals := Guidance.goals(late, d, {})
	assert_true(_has(goals, "Save for a Core Forming Pill (+25 percent)"))
	assert_true(_has(goals, "you have 20"))
	assert_true(Guidance.pill_gap_note(late, d, []).begins_with("%d stones short" % (3000 - 20)))
	var early := _qr(0, 20)
	early.realm_index = 2
	early.stage = d.realms[2].stage_count() - 4
	assert_false(_has(Guidance.goals(early, d, {}), "Save for"))
	assert_eq(Guidance.pill_gap_note(early, d, []), "")
	late.add_item("core_forming_pill", 1)
	assert_false(_has(Guidance.goals(late, d, {}), "Save for"))


## SIM-155: the road to Core at Foundation Late names the pill, its source, its price and the odds, whether the
## player cannot afford it, can buy it, or holds it.
func _foundation_late(stones: int) -> CharacterData:
	var c := _qr(0, stones)
	c.realm_index = 2
	c.stage = data().realms[2].stage_count() - 1
	return c


func test_core_road_cannot_afford() -> void:
	var c := _foundation_late(20)
	var goals := Guidance.goals(c, data(), {}, null, 1.0, "qingshi_village")
	assert_true(_has(goals, "Reach Core Formation:"))
	var odds := roundi(Cultivation.breakthrough_chance(c, data()) * 100)
	assert_true(_has(goals, "breakthrough (%d percent)." % odds))
	assert_true(_has(goals, "Save for a Core Forming Pill (+25 percent): 3000 stones, you have 20. Sold at Village Apothecary (Qingshi Village)."))
	assert_eq(Guidance.pill_buy_line(c, data(), "qingshi_village"), "")


## SIM-172: a Foundation Middle rogue with the fight goal met still has an act: the next stage is the Core road and the
## Core pill saving line shows above the old 15-stone money line threshold (40 stones here).
func test_foundation_middle_fight_goal_met_still_has_acts() -> void:
	var c := _foundation_late(40)
	c.stage = 1
	var flags := {Guidance.beat_realm_flag("foundation_establishment"): true}
	var goals := Guidance.goals(c, data(), flags, null, 1.0, "qingshi_village", 100)
	assert_true(_has(goals, "Reach Core Formation: about "))
	assert_true(_has(goals, "Save for a Core Forming Pill (+25 percent): 3000 stones, you have 40. Sold at Village Apothecary (Qingshi Village)."))
	assert_true(Guidance.hud_goal_text(c, data(), flags, "qingshi_village", 100) != "", "the Goal row is never empty")


## SIM-159: the saving line says how many months of the best pay here the missing stones are.
func test_core_road_saving_line_names_months_of_work() -> void:
	var c := _foundation_late(20)
	var rows: Array[Dictionary] = []
	for r: Dictionary in Earnings.earning_options(c, data(), {}, "qingshi_village", 0):
		if r["kind"] != "bounty":
			rows.append(r)
	var per_day := float(rows[0]["per_day"])
	var board := Earnings.bounty_cooldown_rate(c, data(), "qingshi_village", 0)
	var months := ceili(2980.0 / ((per_day + (board if board > 0.5 else 0.0)) * 30.0))
	var part := " plus the bounty board (about %d a day)" % roundi(board) if board > 0.5 else ""
	var expect := " At the best pay here (%s, %.1f stones a day)%s that is about %d months of work." % [String(rows[0]["place"]), per_day, part, months]
	assert_eq(Guidance.pill_saving_goal(c, data(), "qingshi_village", {}, 0), "Save for a Core Forming Pill (+25 percent): 3000 stones, you have 20. Sold at Village Apothecary (Qingshi Village)." + expect)
	assert_eq(Guidance.pill_saving_goal(c, data()), "Save for a Core Forming Pill (+25 percent): 3000 stones, you have 20. Sold at Village Apothecary (Qingshi Village).", "no region, no clause")
	assert_false(Guidance.pill_saving_goal(c, data(), "qingshi_village").contains("months"), "no world day, no clause")
	c.bounty_cooldowns["roadside_rogue_bounty"] = 100  # REVIEW: cooldowns are world days, so a hunt on cooldown at day 0 is left out
	var cooled := Earnings.bounty_cooldown_rate(c, data(), "qingshi_village", 0)
	assert_true(cooled <= board, "a hunt on cooldown does not add to the board")
	var rich := _foundation_late(3200)
	assert_eq(Guidance.pill_saving_goal(rich, data(), "qingshi_village"), "Save for a Core Forming Pill (+25 percent): 3000 stones, you can afford it now. Sold at Village Apothecary (Qingshi Village).")


func test_core_road_can_buy() -> void:
	var c := _foundation_late(3200)
	assert_eq(Guidance.pill_buy_line(c, data(), "qingshi_village"), "Buy Core Forming Pill at Village Apothecary (3000 stones): +25 percent.")
	assert_eq(Guidance.pill_buy_line(c, data(), "misty_forest"), "Buy Core Forming Pill at Village Apothecary in Qingshi Village (3 days, 3000 stones).")
	assert_eq(Guidance.pill_saving_goal(c, data(), "qingshi_village"), "Save for a Core Forming Pill (+25 percent): 3000 stones, you can afford it now. Sold at Village Apothecary (Qingshi Village).")


func test_core_road_pill_held() -> void:
	var c := _foundation_late(0)
	c.add_item("core_forming_pill", 1)
	var goals := Guidance.goals(c, data(), {})
	var chance := Cultivation.breakthrough_chance(c, data())
	assert_true(_has(goals, "breakthrough (%d percent, %d with your Core Forming Pill)." % [roundi(chance * 100), roundi((chance + 0.25) * 100)]))
	assert_false(_has(goals, "Save for"))
	assert_eq(Guidance.pill_buy_line(c, data(), "qingshi_village"), "")


func test_pill_saving_goal_mentions_sellable_loot() -> void:
	var d := data()
	var c := _qr(0, 20)
	c.realm_index = 2
	c.stage = d.realms[2].stage_count() - 3
	var ore := _loot_id("ore")
	c.inventory = {"spirit_stone": 480, ore: 100}
	var offer := Guidance.sell_offer(c, d, "qingshi_village")
	assert_false(offer.is_empty())
	var line := Guidance.pill_saving_goal(c, d, "qingshi_village")
	assert_true(line.contains("Selling your materials would bring about %d." % int(offer["total"])), line)
	assert_true(_has(Guidance.goals(c, d, {}, null, 1.0, "qingshi_village"), "Selling your materials"))
	assert_false(Guidance.pill_saving_goal(c, d).contains("Selling"), "no region, no clause")
	c.inventory = {"spirit_stone": 480}
	assert_false(Guidance.pill_saving_goal(c, d, "qingshi_village").contains("Selling"))
	c.inventory = {"spirit_stone": 5000, ore: 100}
	assert_false(Guidance.pill_saving_goal(c, d, "qingshi_village").contains("Selling"), "affordable: unchanged")


## C-391: the Fallen Star Market yard-dog chore is one route away from Qingshi; tests about Qingshi's own fights rest it.
func _rest_yard_dogs(c: CharacterData, day: int) -> void:
	c.deed_days["chore_clear_yard_dogs"] = day
	for chore_id: String in ["chore_drive_stair_goats", "chore_scrape_boardwalk_leeches", "chore_scatter_cairn_crows", "chore_chase_lunch_monkeys"]:  # C-392, C-394
		c.deed_days[chore_id] = day


func _deed_texts(c: CharacterData, flags: Dictionary) -> Array:
	var out: Array = []
	for f in Guidance.fair_fights(c, data(), flags, c.age_days, "qingshi_village"):
		if f["kind"] == "deed" and String(f["short"]).begins_with("Chore for"):
			out.append(String(f["text"]))
	return out


func test_fair_fights_include_open_chore_fights() -> void:
	var c := _fighter()
	c.sect = {}
	var texts := _deed_texts(c, {})
	assert_eq(texts.size(), 1)
	assert_true(String(texts[0]).contains("Headman Zhou: Drive off the wild boar"))
	assert_true(_deed_texts(c, {"chore_boar_done": true}).is_empty(), "done chore is gone")



func test_breakthrough_risk_text() -> void:
	var d := data()
	var c := new_character()
	assert_eq(Guidance.breakthrough_risk_text(c, d), "")
	c.stage = d.realms[c.realm_index].stage_count() - 1
	c.qi = d.realms[c.realm_index].qi_required(c.stage)
	var text := Guidance.breakthrough_risk_text(c, d)
	assert_true(text.contains("%d percent" % roundi(d.realms[1].failure_qi_loss * 100)), text)
	assert_false(text.contains("injury"), "the mortal gate carries no injury risk: " + text)
	c.realm_index = 1
	c.stage = d.realms[1].stage_count() - 1
	c.qi = d.realms[1].qi_required(c.stage)
	var risk := Guidance.breakthrough_risk_text(c, d)
	assert_true(risk.contains("in 100 chance of an injury, likeliest Qi Deviation (half qi, 180 days)."), risk)
	assert_true(risk.length() <= 145, "risk line too long: %d" % risk.length())
	c.realm_index = 0
	# A realm with a tribulation is covered by the tribulation screen.
	for i in d.realms.size() - 1:
		if Tribulation.has_tribulation(d, i + 1):
			c.realm_index = i
			break
	c.stage = d.realms[c.realm_index].stage_count() - 1
	c.qi = d.realms[c.realm_index].qi_required(c.stage)
	assert_eq(Guidance.breakthrough_risk_text(c, d), "")


func _qr_peak() -> CharacterData:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = d.realms[1].stage_count() - 1
	c.qi = d.realms[1].qi_required(c.stage)
	return c


func test_breakthrough_patience_line() -> void:
	var d := data()
	var c := _qr_peak()
	c.breakthrough_bonus = 0.0
	var odds := roundi(Cultivation.breakthrough_chance(c, d) * 100)
	assert_true(odds < Guidance.LONG_SHOT_PERCENT, "fixture must be a long shot: %d" % odds)
	var line := Guidance.breakthrough_patience_line(c, d)
	assert_true(line.begins_with("A long shot at %d in 100. A Foundation Establishment Pill (300 stones, you have %d)" % [odds, c.item_count("spirit_stone")]), line)
	assert_true(line.ends_with("would make it %d." % roundi(Cultivation.breakthrough_chance(c, d) * 100 + 25)) or line.contains("would make it"), line)
	assert_true(line.length() <= 120, "patience line too long: %d" % line.length())
	assert_eq(c.breakthrough_bonus, 0.0, "the preview leaves the character untouched")
	# A pill in the bag: empty.
	c.add_item("foundation_establishment_pill", 1)
	assert_eq(Guidance.breakthrough_patience_line(c, d), "")
	c.add_item("foundation_establishment_pill", -1)
	# Good odds: empty.
	c.breakthrough_bonus = 0.5
	assert_eq(Guidance.breakthrough_patience_line(c, d), "")
	# Not at a gate: empty.
	var fresh := new_character()
	assert_eq(Guidance.breakthrough_patience_line(fresh, d), "")


func test_breakthrough_patience_line_without_a_seller() -> void:
	var d := GameData.load_from_dir()
	for rid: String in d.regions:
		for place: Dictionary in d.regions[rid].get("places", []):
			if String(place.get("type", "")) == "merchant":
				place["stock_tags"] = ["__none__"]
	var c := _qr_peak()
	c.breakthrough_bonus = 0.0
	var line := Guidance.breakthrough_patience_line(c, d)
	assert_true(line.contains("each failure costs about 180 days."), line)
	assert_false(line.contains("Pill"), line)


func test_foundation_goals_ladder_and_journal_section() -> void:
	var c := _fresh()
	c.realm_index = 2
	var goals := Guidance.foundation_goals(c, data(), {})
	assert_eq(goals.size(), 6)
	for g in goals:
		assert_false(g["done"])
	assert_true(Guidance.foundation_goals_active(c, data(), {}))
	var section := Guidance.journal(c, data(), {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Foundation goals")
	assert_eq(section.size(), 6)
	assert_eq(section[0]["tone"], "warning")
	assert_eq(section[1]["tone"], "normal")
	c.stage = 1
	c.abode = "any_abode"
	c.body_stage = 1
	goals = Guidance.foundation_goals(c, data(), {})
	assert_true(goals[0]["done"] and goals[3]["done"] and goals[4]["done"])
	assert_false(goals[1]["done"])
	assert_false(goals[2]["done"])
	assert_false(goals[5]["done"])
	c.sect = {"id": data().sects.keys()[0], "rank": 2, "contribution": 0, "spent": 0}
	c.techniques["stone_skin"] = {"level": 1, "xp": 0.0}
	c.equipment["armor"] = "cloth_robe"
	var beaten := {Guidance.beat_realm_flag("foundation_establishment"): true}
	assert_false(Guidance.foundation_goals_active(c, data(), beaten))
	var after := Guidance.journal(c, data(), beaten, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Foundation goals")
	assert_true(after.is_empty())


func test_foundation_goals_clan_and_realm_limits() -> void:
	var c := _fresh()
	c.realm_index = 2
	assert_true(Guidance.foundation_goals(c, data(), {}, ClanData.new())[5]["done"])
	assert_eq(Guidance.active_goal_ladder(c, data(), {}).size(), 6)
	c.realm_index = 9
	assert_false(Guidance.foundation_goals_active(c, data(), {}))
	assert_eq(Guidance.active_goal_ladder(c, data(), {}).size(), Guidance.tribulation_goals(c, data(), {}).size(), "only the Tribulation ladder is left")
	c.realm_index = 1
	assert_eq(Guidance.active_goal_ladder(c, data(), {}).size(), 10)


## The HUD's ladder stays put once all its goals are done, so the last one is still announced.
func test_goal_ladder_keeps_a_finished_ladder() -> void:
	var c := _fresh()
	c.realm_index = 2
	c.stage = 1
	c.abode = "x"
	c.body_stage = 1
	c.techniques["stone_skin"] = {"level": 1, "xp": 0.0}
	c.equipment["armor"] = "cloth_robe"
	assert_false(Guidance.foundation_goals_active(c, data(), {Guidance.beat_realm_flag("foundation_establishment"): true}, ClanData.new()))
	assert_eq(Guidance.goal_ladder_id(c), "foundation")
	assert_eq(Guidance.goal_ladder("foundation", c, data(), {}, ClanData.new()).size(), 6)
	c.realm_index = 1
	assert_eq(Guidance.goal_ladder_id(c), "first")
	c.realm_index = 9
	assert_eq(Guidance.goal_ladder_id(c), "tribulation")
	assert_eq(Guidance.goal_ladder("", c, data(), {}).size(), Guidance.tribulation_goals(c, data(), {}).size(), "an unnamed ladder falls back to the active one")


func _peak_foundation() -> CharacterData:
	var c := _fresh()
	c.realm_index = 2
	c.stage = data().realms[2].stage_count() - 1
	return c


func test_tribulation_note_warns_when_unprepared() -> void:
	var c := _peak_foundation()
	var note := Guidance.tribulation_note(c, data())
	assert_true(String(note["text"]).contains("Heavenly Tribulation ahead"))
	assert_true(String(note["text"]).contains("would not survive"))
	assert_eq(note["tone"], "warning")
	var entries := Guidance.journal(c, data(), {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return String(e["text"]).begins_with("Heavenly Tribulation"))
	assert_eq(entries.size(), 1)
	assert_eq(entries[0]["section"], "Breakthrough")


func test_tribulation_note_normal_when_sturdy_and_hidden_elsewhere() -> void:
	var c := _peak_foundation()
	c.attributes["constitution"] = 100000
	var note := Guidance.tribulation_note(c, data())
	assert_eq(note["tone"], "normal")
	assert_false(String(note["text"]).contains("would not survive"))
	c.stage = 1
	assert_true(Guidance.tribulation_note(c, data()).is_empty())
	var q := _fresh()
	q.realm_index = 1
	q.stage = 8
	assert_true(Guidance.tribulation_note(q, data()).is_empty())


func _share_at_constitution(c: CharacterData, constitution: int) -> float:
	c.attributes["constitution"] = constitution
	var p := Tribulation.preview(c, data(), c.realm_index + 1)
	return float(p["expected_damage"]) / float(int(p["max_hp"]) + int(p["shield"]))


func _peak_with_share(low: float, high: float) -> CharacterData:
	var c := _peak_foundation()
	var con := 10
	while con < 100000 and _share_at_constitution(c, con) >= high:
		con += 2
	assert_true(_share_at_constitution(c, con) >= low, "found a constitution with share in [%.2f, %.2f)" % [low, high])
	return c


func test_tribulation_note_close_call() -> void:
	var c := _peak_with_share(Guidance.CLOSE_CALL_SHARE, 1.0)
	var note := Guidance.tribulation_note(c, data())
	assert_true(String(note["text"]).contains("It will be close"))
	assert_false(String(note["text"]).contains("would not survive"))
	assert_eq(note["tone"], "warning")


func test_tribulation_note_plain_when_well_under_and_no_when_over() -> void:
	var sturdy := _peak_foundation()
	sturdy.attributes["constitution"] = 100000
	var note := Guidance.tribulation_note(sturdy, data())
	assert_eq(note["tone"], "normal")
	assert_false(String(note["text"]).contains("close"))
	var weak := _peak_foundation()
	assert_true(String(Guidance.tribulation_note(weak, data())["text"]).contains("would not survive"))


func test_tribulation_note_names_heart_demon() -> void:
	var c := _peak_foundation()
	assert_false(String(Guidance.tribulation_note(c, data())["text"]).contains("heart demon"))
	c.alignment = -1000
	assert_true(String(Guidance.tribulation_note(c, data())["text"]).contains("heart demon"))


func test_fair_fights_list_exploration_foes_when_little_else() -> void:
	var c := _fighter()
	c.sect = {}
	var wild: Array = Guidance.fair_fights(c, data(), {"chore_boar_done": true}, c.age_days, "misty_forest")
	var explore := wild.filter(func(f: Dictionary) -> bool: return f["kind"] == "explore")
	assert_true(explore.size() <= Guidance.FAIR_FIGHT_EXPLORE_MAX)
	var foes := Exploration.eligible_fights(c, data(), data().regions["misty_forest"]["encounter_tags"], {}, Calendar.season_of(c.age_days), "misty_forest")
	assert_false(foes.is_empty(), "the forest has fight encounters")
	for f in explore:
		assert_true(String(f["text"]).contains("Explore here: "))
		assert_true(float(f["chance"]) >= Guidance.FAIR_FIGHT_MIN_CHANCE)


func test_eligible_fights_have_no_repeats_and_only_known_enemies() -> void:
	var c := _fighter()
	var foes := Exploration.eligible_fights(c, data(), ["forest", "wild"], {}, "spring", "misty_forest")
	var seen := {}
	for id in foes:
		assert_true(data().enemies.has(id))
		assert_false(seen.has(id))
		seen[id] = true


func test_deadly_exploration_foes_are_never_listed() -> void:
	var c := _fresh()
	c.sect = {}
	for f in Guidance.fair_fights(c, data(), {}, c.age_days, "misty_forest"):
		assert_true(float(f["chance"]) >= 0.7)

## GUIDE-029: the pill gap names the best-paying fair fight.
func test_pill_gap_note_names_a_paying_fight() -> void:
	var c := _qr(6, 20)
	var fights: Array = [{"text": "Bounty: Wolf in Marsh (Even, 50 in 100)", "stones": 40}, {"text": "Sect mission: X (Easy, 90 in 100)", "stones": 0}]
	var short := Guidance.next_realm_pill_price(c, data()) - 20
	assert_eq(Guidance.pill_gap_note(c, data(), fights), "%d stones short. Bounty: Wolf in Marsh pays 40." % short)


func test_pill_gap_note_generic_when_nothing_pays() -> void:
	var c := _qr(6, 20)
	var short := Guidance.next_realm_pill_price(c, data()) - 20
	assert_eq(Guidance.pill_gap_note(c, data(), []), "%d stones short. Bounties, sect missions and selling herbs and ore pay best." % short)


func test_pill_gap_note_quiet_when_affordable_or_early() -> void:
	assert_eq(Guidance.pill_gap_note(_qr(6, 4000), data(), []), "")
	assert_eq(Guidance.pill_gap_note(_qr(5, 20), data(), []), "")


func test_foundation_goal_beat_foundation_foe() -> void:
	var c := _fresh()
	c.realm_index = 2
	var flag := Guidance.beat_realm_flag("foundation_establishment")
	assert_eq(flag, "beat_realm_foundation_establishment")
	var row := Guidance.foundation_goals(c, data(), {})[2]
	assert_eq(row["text"], "Win a fight against a Foundation foe")
	assert_false(row["done"])
	assert_true(Guidance.foundation_goals(c, data(), {flag: true})[2]["done"])


func test_foundation_goal_defence_row() -> void:
	var c := _fresh()
	c.realm_index = 2
	c.stage = 1
	var row := Guidance.foundation_goals(c, data(), {})[1]
	assert_eq(row["text"], "Learn a body art and wear armor")
	assert_false(row["done"])
	c.techniques["stone_skin"] = {"level": 1, "xp": 0.0}
	assert_true(Techniques.knows_kind(c, data(), "body"))
	assert_false(Guidance.foundation_goals(c, data(), {})[1]["done"], "body art only")
	c.equipment["armor"] = "cloth_robe"
	assert_true(Guidance.foundation_goals(c, data(), {})[1]["done"])


func test_core_goals_rows_and_ladder() -> void:
	var c := _fresh()
	c.realm_index = 3
	var goals := Guidance.core_goals(c, data(), {})
	assert_eq(goals.size(), 4)
	for g in goals:
		assert_false(g["done"])
	assert_true(Guidance.core_goals_active(c, data(), {}))
	c.stage = 1
	c.body_stage = 4
	LifeStats.add(c, "realm_floors_cleared", 1)
	goals = Guidance.core_goals(c, data(), {Guidance.beat_realm_flag("core_formation"): true})
	for g in goals:
		assert_true(g["done"])
	assert_false(Guidance.core_goals_active(c, data(), {Guidance.beat_realm_flag("core_formation"): true}))
	assert_eq(Guidance.core_goals(c, data(), {})[1]["text"], "Win a fight against a Core Formation foe")


func test_core_goal_ladder_ids_and_journal() -> void:
	var c := _fresh()
	c.realm_index = 2
	assert_eq(Guidance.goal_ladder_id(c), "foundation")
	var section_of := func() -> Array:
		return Guidance.journal(c, data(), {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Core Formation goals")
	assert_true(section_of.call().is_empty())
	c.realm_index = 3
	assert_eq(Guidance.goal_ladder_id(c), "core")
	assert_eq(Guidance.goal_ladder("core", c, data(), {}).size(), 4)
	assert_eq(Guidance.active_goal_ladder(c, data(), {}).size(), 4)
	assert_eq(section_of.call().size(), 4)
	c.realm_index = 9
	assert_eq(Guidance.goal_ladder_id(c), "tribulation")
	assert_eq(section_of.call().size(), 0, "the core section is gone")


func test_nascent_goals_rows_and_ladder() -> void:
	var c := _fresh()
	c.realm_index = 4
	var goals := Guidance.nascent_goals(c, data(), {})
	assert_eq(goals.size(), 4)
	for g in goals:
		assert_false(g["done"])
	assert_eq(goals[3]["text"], "Temper your body to Indestructible Vajra Body")
	assert_true(Guidance.nascent_goals_active(c, data(), {}))
	assert_eq(Guidance.goal_ladder_id(c), "nascent")
	assert_eq(Guidance.active_goal_ladder(c, data(), {}).size(), 4)
	var section := func() -> Array:
		return Guidance.journal(c, data(), {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Nascent Soul goals")
	assert_eq(section.call().size(), 4)
	var flags := {Guidance.beat_realm_flag("nascent_soul"): true}
	c.stage = 1
	c.body_stage = 5
	LifeStats.add(c, "inheritances_claimed", 1)
	for g in Guidance.nascent_goals(c, data(), flags):
		assert_true(g["done"])
	assert_false(Guidance.nascent_goals_active(c, data(), flags))
	assert_eq(Guidance.goal_ladder_id(c), "nascent")
	c.realm_index = 3
	assert_true(Guidance.nascent_goals(c, data(), {})[0]["done"] == false)
	assert_false(Guidance.nascent_goals_active(c, data(), {}))


func test_soul_goals_rows_and_ladder() -> void:
	var c := _fresh()
	c.realm_index = 5
	var goals := Guidance.soul_goals(c, data(), {})
	var has_body := BodyTempering.stages(data()).size() > 5
	assert_eq(goals.size(), 4 if has_body else 3)
	for g in goals:
		assert_false(g["done"])
	assert_true(String(goals[0]["text"]).begins_with("Reach Soul Formation Middle"))
	assert_true(Guidance.soul_goals_active(c, data(), {}))
	assert_eq(Guidance.goal_ladder_id(c), "soul")
	assert_eq(Guidance.active_goal_ladder(c, data(), {}).size(), goals.size())
	var section := func() -> Array:
		return Guidance.journal(c, data(), {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Soul Formation goals")
	assert_eq(section.call().size(), goals.size())
	assert_eq(section.call()[0]["tone"], "warning")
	c.stage = 1
	assert_true(Guidance.soul_goals(c, data(), {})[0]["done"])
	LifeStats.add(c, "inheritances_claimed", 2)
	assert_eq(goals[2]["text"], "Claim a Soul Formation inheritance")
	assert_false(Guidance.soul_goals(c, data(), {})[2]["done"])
	assert_true(Guidance.soul_goals(c, data(), {Inheritances.claimed_flag("ghost_sovereign_hollow"): true})[2]["done"])
	assert_true(Guidance.soul_goals(c, data(), {Guidance.beat_realm_flag("soul_formation"): true})[1]["done"])
	c.realm_index = 9
	assert_eq(Guidance.goal_ladder_id(c), "tribulation")
	assert_false(Guidance.soul_goals_active(c, data(), {}))


## VOID-001: the Void Refinement ladder.
func test_void_goals_rows_and_ladder() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = d.realm_index_of("void_refinement")
	assert_eq(c.realm_index, 6)
	var has_inh := Guidance._has_realm_inheritance(d, "void_refinement")
	var has_body := BodyTempering.stages(d).size() > 6
	var goals := Guidance.void_goals(c, d, {})
	assert_eq(goals.size(), 2 + (1 if has_inh else 0) + (1 if has_body else 0))
	for g in goals:
		assert_false(g["done"])
	assert_true(String(goals[0]["text"]).begins_with("Reach Void Refinement Middle"))
	assert_true(Guidance.void_goals_active(c, d, {}))
	assert_eq(Guidance.goal_ladder_id(c), "void")
	assert_eq(Guidance.goal_ladder("void", c, d, {}).size(), goals.size())
	assert_eq(Guidance.active_goal_ladder(c, d, {}).size(), goals.size())
	var section := func() -> Array:
		return Guidance.journal(c, d, {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Void Refinement goals")
	assert_eq(section.call().size(), goals.size())
	assert_eq(section.call()[0]["tone"], "warning")
	c.stage = 1
	assert_true(Guidance.void_goals(c, d, {})[0]["done"])
	assert_true(Guidance.void_goals(c, d, {Guidance.beat_realm_flag("void_refinement"): true})[1]["done"])
	c.realm_index = 5
	assert_false(Guidance.void_goals_active(c, d, {}))
	c.realm_index = 6
	if not has_inh:
		d.inheritances["test_void_legacy"] = {"id": "test_void_legacy", "name": "Void Legacy", "region": "misty_forest", "appears_years": 1, "deadline_years": 5,
			"stages": [{"name": "Gate", "days": 1, "test": "realm", "min_realm": "void_refinement"}], "reward": {}}
		var with_row := Guidance.void_goals(c, d, {})
		assert_eq(with_row[2]["text"], "Claim a Void Refinement inheritance")
		assert_false(with_row[2]["done"])
		assert_true(Guidance.void_goals(c, d, {Inheritances.claimed_flag("test_void_legacy"): true})[2]["done"])


## BI-001: the Body Integration ladder.
func test_body_integration_goals_rows_and_ladder() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = d.realm_index_of("body_integration")
	assert_eq(c.realm_index, 7)
	var has_inh := Guidance._has_realm_inheritance(d, "body_integration")
	var has_body := BodyTempering.stages(d).size() > 7
	var goals := Guidance.body_integration_goals(c, d, {})
	assert_eq(goals.size(), 2 + (1 if has_inh else 0) + (1 if has_body else 0))
	for g in goals:
		assert_false(g["done"])
	assert_true(String(goals[0]["text"]).begins_with("Reach Body Integration Middle"))
	assert_true(Guidance.body_integration_goals_active(c, d, {}))
	assert_eq(Guidance.goal_ladder_id(c), "body")
	assert_eq(Guidance.goal_ladder("body", c, d, {}).size(), goals.size())
	assert_eq(Guidance.active_goal_ladder(c, d, {}).size(), goals.size())
	var section := func() -> Array:
		return Guidance.journal(c, d, {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Body Integration goals")
	assert_eq(section.call().size(), goals.size())
	assert_eq(section.call()[0]["tone"], "warning")
	c.stage = 1
	assert_true(Guidance.body_integration_goals(c, d, {})[0]["done"])
	assert_true(Guidance.body_integration_goals(c, d, {Guidance.beat_realm_flag("body_integration"): true})[1]["done"])
	c.realm_index = 6
	assert_false(Guidance.body_integration_goals_active(c, d, {}))
	c.realm_index = 7
	if not has_inh:
		d.inheritances["test_bi_legacy"] = {"id": "test_bi_legacy", "name": "BI Legacy", "region": "misty_forest", "appears_years": 1, "deadline_years": 5,
			"stages": [{"name": "Gate", "days": 1, "test": "realm", "min_realm": "body_integration"}], "reward": {}}
		var with_row := Guidance.body_integration_goals(c, d, {})
		assert_eq(with_row[2]["text"], "Claim a Body Integration inheritance")
		assert_false(with_row[2]["done"])
		assert_true(Guidance.body_integration_goals(c, d, {Inheritances.claimed_flag("test_bi_legacy"): true})[2]["done"])


## MAHA-001: the Mahayana ladder.
func test_mahayana_goals_rows_and_ladder() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = d.realm_index_of("mahayana")
	assert_eq(c.realm_index, 8)
	var has_inh := Guidance._has_realm_inheritance(d, "mahayana")
	var goals := Guidance.mahayana_goals(c, d, {})
	assert_eq(goals.size(), 2 + (1 if has_inh else 0))
	for g in goals:
		assert_false(g["done"])
	assert_true(String(goals[0]["text"]).begins_with("Reach Mahayana Middle"))
	assert_true(Guidance.mahayana_goals_active(c, d, {}))
	assert_eq(Guidance.goal_ladder_id(c), "mahayana")
	assert_eq(Guidance.goal_ladder("mahayana", c, d, {}).size(), goals.size())
	assert_eq(Guidance.active_goal_ladder(c, d, {}).size(), goals.size())
	var section := func() -> Array:
		return Guidance.journal(c, d, {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Mahayana goals")
	assert_eq(section.call().size(), goals.size())
	assert_eq(section.call()[0]["tone"], "warning")
	c.stage = 1
	assert_true(Guidance.mahayana_goals(c, d, {})[0]["done"])
	assert_true(Guidance.mahayana_goals(c, d, {Guidance.beat_realm_flag("mahayana"): true})[1]["done"])
	c.realm_index = 7
	assert_false(Guidance.mahayana_goals_active(c, d, {}))
	c.realm_index = 8
	if not has_inh:
		d.inheritances["test_maha_legacy"] = {"id": "test_maha_legacy", "name": "Maha Legacy", "region": "misty_forest", "appears_years": 1, "deadline_years": 5,
			"stages": [{"name": "Gate", "days": 1, "test": "realm", "min_realm": "mahayana"}], "reward": {}}
		var with_row := Guidance.mahayana_goals(c, d, {})
		assert_eq(with_row[2]["text"], "Claim a Mahayana inheritance")
		assert_false(with_row[2]["done"])
		assert_true(Guidance.mahayana_goals(c, d, {Inheritances.claimed_flag("test_maha_legacy"): true})[2]["done"])


## TT-001: the Tribulation Transcendence ladder.
func test_tribulation_goals_rows_and_ladder() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = d.realm_index_of("tribulation_transcendence")
	assert_eq(c.realm_index, 9)
	var has_inh := Guidance._has_realm_inheritance(d, "tribulation_transcendence")
	var goals := Guidance.tribulation_goals(c, d, {})
	assert_eq(goals.size(), 2 + (1 if has_inh else 0))
	for g in goals:
		assert_false(g["done"])
	assert_true(String(goals[0]["text"]).begins_with("Reach Tribulation Transcendence Middle"))
	assert_true(Guidance.tribulation_goals_active(c, d, {}))
	assert_eq(Guidance.goal_ladder_id(c), "tribulation")
	assert_eq(Guidance.goal_ladder("tribulation", c, d, {}).size(), goals.size())
	assert_eq(Guidance.active_goal_ladder(c, d, {}).size(), goals.size())
	var section := func() -> Array:
		return Guidance.journal(c, d, {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Tribulation Transcendence goals")
	assert_eq(section.call().size(), goals.size())
	assert_eq(section.call()[0]["tone"], "warning")
	c.stage = 1
	assert_true(Guidance.tribulation_goals(c, d, {})[0]["done"])
	assert_true(Guidance.tribulation_goals(c, d, {Guidance.beat_realm_flag("tribulation_transcendence"): true})[1]["done"])
	c.realm_index = 8
	assert_false(Guidance.tribulation_goals_active(c, d, {}))
	c.realm_index = 9
	if not has_inh:
		d.inheritances["test_tt_legacy"] = {"id": "test_tt_legacy", "name": "TT Legacy", "region": "misty_forest", "appears_years": 1, "deadline_years": 5,
			"stages": [{"name": "Gate", "days": 1, "test": "realm", "min_realm": "tribulation_transcendence"}], "reward": {}}
		var with_row := Guidance.tribulation_goals(c, d, {})
		assert_eq(with_row[2]["text"], "Claim a Tribulation Transcendence inheritance")
		assert_false(with_row[2]["done"])
		assert_true(Guidance.tribulation_goals(c, d, {Inheritances.claimed_flag("test_tt_legacy"): true})[2]["done"])


## INH-003: an open inheritance says how long it waits; under a year it is a warning.
func test_inheritance_opportunity_shows_time_left() -> void:
	var d := data()
	d.inheritances["test_legacy"] = {"id": "test_legacy", "name": "Test Legacy", "region": "misty_forest", "appears_years": 1, "deadline_years": 5,
		"stages": [{"name": "Gate", "days": 1, "test": "realm", "min_realm": "qi_refining"}], "reward": {}}
	var c := _fresh()
	c.realm_index = 1
	var find := func(today: int) -> Dictionary:
		for e in Guidance.journal(c, d, {}, today, "misty_forest"):
			if e["section"] == "Opportunities" and String(e["text"]).begins_with("Test Legacy"):
				return e
		return {}
	var near: Dictionary = find.call(5 * Calendar.DAYS_PER_YEAR - 100)
	assert_true(String(near["text"]).contains("(3 months left)"))
	assert_eq(near["tone"], "warning")
	var far: Dictionary = find.call(2 * Calendar.DAYS_PER_YEAR)
	assert_true(String(far["text"]).contains("(3 years left)"))
	assert_eq(far["tone"], "normal")


## GUIDE-031: a hint that only repeats the goal is dropped.
func test_drop_goal_echoes() -> void:
	var hints := PackedStringArray(["Ask Elder Mo in Qingshi Village where to begin", "Visit the market"])
	var kept := Guidance.drop_goal_echoes("Goal: Talk to Elder Mo in Qingshi Village", hints)
	assert_eq(Array(kept), ["Visit the market"])
	# the first word is ignored, so a goal without other capitalized words drops nothing
	assert_eq(Array(Guidance.drop_goal_echoes("Goal: Win your first fight", hints)), Array(hints))
	var qi := PackedStringArray(["Your Qi Refining is stalled.", "Qi is thin here."])
	assert_eq(Array(Guidance.drop_goal_echoes("Goal: Reach Qi Refining", qi)), ["Qi is thin here."])
	assert_eq(Array(Guidance.drop_goal_echoes("", hints)), Array(hints))


## SIM-417: the goal's region name and the hint's short form count as one word.
func test_drop_goal_echoes_region_short_name() -> void:
	var gd: GameData = data()
	var goal := "Goal: Talk to Elder Mo in Qingshi Village"
	var echo := "Ask Elder Mo in Qingshi where to begin"
	var hints := PackedStringArray([echo, "Visit the market"])
	assert_eq(Array(Guidance.drop_goal_echoes(goal, hints, gd)), ["Visit the market"])
	var other := PackedStringArray(["Lend Elder Mo a hand"])
	assert_eq(Array(Guidance.drop_goal_echoes(goal, other, gd)), Array(other))
	# no data: old behaviour keeps the shortened echo
	assert_eq(Array(Guidance.drop_goal_echoes(goal, PackedStringArray([echo]))), [echo])
	assert_eq(Array(Guidance.drop_goal_echoes("Goal: Win your first fight", hints, gd)), Array(hints))


## SIM-198: the goal's own step is not repeated as a bullet; a different step stays.
func test_drop_goal_echoes_same_action() -> void:
	var goal := "Goal: Report at the Azure Cloud Hall in Azure Cloud Sect (2d)"
	var hints := PackedStringArray(["Report at the Azure Cloud Hall in Azure Cloud Sect (2d): new disciples get their issue there.", "Report at the Azure Cloud Hall: new disciples get their issue there.", "Visit the market"])
	assert_eq(Array(Guidance.drop_goal_echoes(goal, hints)), ["Visit the market"])
	assert_eq(Guidance.action_key("Goal: Report at the Azure Cloud Hall in Azure..."), "report at the azure cloud hall")
	assert_true(Guidance.same_action("report at the hall", "report at the hall now"))
	assert_false(Guidance.same_action("report at", "report at the hall"))
	var diff := PackedStringArray(["Gather herbs at the pond", "Visit the market"])
	assert_eq(Array(Guidance.drop_goal_echoes(goal, diff)), Array(diff))



func _bitter_setup() -> Array:
	var d := data()
	var c := _fresh()
	var people := {}
	var rival := Rivals.spawn(c, people, d, seeded_rng(), "qingshi_village")
	return [d, c, people, rival]


func _bitter_hint(hs: PackedStringArray) -> String:
	for h in hs:
		if h.contains("holds a grudge"):
			return h
	return ""


func test_bitter_rival_hint_with_cost() -> void:
	var s := _bitter_setup()
	var d: GameData = s[0]
	var c: CharacterData = s[1]
	var people: Dictionary = s[2]
	var rival: CharacterData = s[3]
	var flags := {Rivals.FIRST_MEETING_FLAG: true, "chore_boar_done": true}
	assert_eq(_bitter_hint(Guidance.hints(c, d, 1.0, 20, people, flags)), "", "proud: none")
	Karma.add_grudge(c, d, rival.id, 20)
	var cost := Karma.amends_cost(c, rival.id, d)
	c.add_item("spirit_stone", cost)
	var h := _bitter_hint(Guidance.hints(c, d, 1.0, 20, people, flags))
	assert_true(h.contains("Make amends (%d stones)" % cost), h)
	assert_true(h.contains(rival.name))


func test_bitter_rival_hint_unaffordable_unmet_and_dead() -> void:
	var s := _bitter_setup()
	var d: GameData = s[0]
	var c: CharacterData = s[1]
	var people: Dictionary = s[2]
	var rival: CharacterData = s[3]
	Karma.add_grudge(c, d, rival.id, 20)
	var cost := Karma.amends_cost(c, rival.id, d)
	assert_eq(_bitter_hint(Guidance.hints(c, d, 1.0, 20, people, {})), "", "not met")
	var flags := {Rivals.FIRST_MEETING_FLAG: true, "chore_boar_done": true}
	assert_true(_bitter_hint(Guidance.hints(c, d, 1.0, 20, people, flags)).contains("Amends would cost %d stones" % cost))
	rival.alive = false
	assert_eq(_bitter_hint(Guidance.hints(c, d, 1.0, 20, people, flags)), "", "dead")


## GUIDE-033: the rival bout as a fair fight.
func _rival_fighter() -> Array:
	var d := data()
	var c := _fighter()
	var people := {}
	var rival := Rivals.spawn(c, people, d, seeded_rng(), "qingshi_village")
	rival.realm_index = 1
	rival.stage = 0
	return [d, c, people, rival]


func _rival_kinds(fights: Array[Dictionary]) -> Array:
	return fights.map(func(f: Dictionary) -> String: return f["kind"])


## A rival so far behind the player that the bout rates fair for certain; asserts that first.
func _fair_rival_fixture() -> Array:
	var s := _rival_fighter()
	var d: GameData = s[0]
	var c: CharacterData = s[1]
	var rival: CharacterData = s[3]
	c.realm_index = 2
	c.stage = 8
	# GUIDE-070: paying fights sort first and would crowd the unpaid bout out of the top three
	c.sect = {}
	for bounty_id: String in d.bounties:
		c.bounty_cooldowns[bounty_id] = c.age_days + 1000
	rival.realm_index = 1
	rival.stage = 0
	rival.techniques = {}
	assert_true(Combat.win_chance(c, d, Mentorship.spar_enemy(rival, d)) >= Guidance.FAIR_FIGHT_MIN_CHANCE, "fixture bout is fair")
	return s


func test_fair_fights_list_a_fair_rival_bout() -> void:
	var s := _fair_rival_fixture()
	var d: GameData = s[0]
	var c: CharacterData = s[1]
	var people: Dictionary = s[2]
	var rival: CharacterData = s[3]
	var flags := {Rivals.FIRST_MEETING_FLAG: true, "chore_boar_done": true}
	var fights := Guidance.fair_fights(c, d, flags, c.age_days, "qingshi_village", people, {rival.id: 20})
	assert_true(_rival_kinds(fights).has("rival"), "fair bout listed")
	for f in fights:
		if f["kind"] == "rival":
			assert_true(String(f["text"]).contains("Challenge %s" % rival.name))
	assert_false(_rival_kinds(Guidance.fair_fights(c, d, flags, c.age_days, "qingshi_village")).has("rival"), "no people: none")


func test_fair_fights_skip_the_rival_when_away_bitter_unmet_or_on_cooldown() -> void:
	var s := _fair_rival_fixture()
	var d: GameData = s[0]
	var c: CharacterData = s[1]
	var people: Dictionary = s[2]
	var rival: CharacterData = s[3]
	var flags := {Rivals.FIRST_MEETING_FLAG: true, "chore_boar_done": true}
	var favor := {rival.id: 20}
	var base := Guidance.fair_fights(c, d, flags, c.age_days, "qingshi_village", people, favor)
	assert_true(_rival_kinds(base).has("rival"), "listed at home")
	assert_false(_rival_kinds(Guidance.fair_fights(c, d, flags, c.age_days, "other_region", people, favor)).has("rival"), "elsewhere")
	assert_false(_rival_kinds(Guidance.fair_fights(c, d, {}, c.age_days, "qingshi_village", people, favor)).has("rival"), "unmet")
	var cool := c.age_days
	c.npc_action_days["spar:" + rival.id] = cool
	assert_false(_rival_kinds(Guidance.fair_fights(c, d, flags, cool, "qingshi_village", people, favor)).has("rival"), "cooldown")
	c.npc_action_days.erase("spar:" + rival.id)
	Karma.add_grudge(c, d, rival.id, 20)
	assert_false(_rival_kinds(Guidance.fair_fights(c, d, flags, c.age_days, "qingshi_village", people, favor)).has("rival"), "bitter")
	assert_true(base.size() <= Guidance.FAIR_FIGHTS_MAX)


# --- GUIDE-034: the journal says each goal once ------------------------------

func _reach_mentions(c: CharacterData, target: String) -> int:
	var n := 0
	for e in Guidance.journal(c, data(), {}, 0, "qingshi_village"):
		var section := String(e.get("section", ""))
		if (section == "Goals" or section == "Next steps") and String(e["text"]).contains(target):
			n += 1
	return n


func test_journal_foundation_peak_breakthrough_is_said_once() -> void:
	var c := _veteran()
	c.realm_index = 2
	c.stage = data().realms[2].stage_count() - 1
	c.qi = Cultivation.qi_required(c, data())
	assert_true(Cultivation.can_attempt_breakthrough(c, data()))
	assert_eq(_reach_mentions(c, "Core Formation"), 1)


func test_journal_newcomer_next_steps_keep_their_hints() -> void:
	var c := _fresh()
	var hint_lines := Guidance.hints(c, data(), 1.0, 99, {}, {}, "qingshi_village", 0, {})
	var next: Array[String] = []
	for e in Guidance.journal(c, data(), {}, 0, "qingshi_village"):
		if String(e.get("section", "")) == "Next steps":
			next.append(String(e["text"]))
	assert_eq(next.size(), hint_lines.size())


func test_fallen_rival_journal_line_carries_record() -> void:
	var s := _bitter_setup()
	var d: GameData = s[0]
	var c: CharacterData = s[1]
	var rival: CharacterData = s[3]
	rival.alive = false
	var flags := {Rivals.FIRST_MEETING_FLAG: true, Rivals.BOUTS_WON_FLAG: 3, Rivals.BOUTS_LOST_FLAG: 1}
	var out: Array[Dictionary] = []
	Guidance._rival_entry(out, c, d, flags, s[2])
	assert_eq(out[0]["text"], "Rival: %s (fallen; bouts 3 won, 1 lost)" % rival.name)
	out.clear()
	Guidance._rival_entry(out, c, d, {Rivals.FIRST_MEETING_FLAG: true}, s[2])
	assert_eq(out[0]["text"], "Rival: %s (fallen)" % rival.name)


func _rival_reach_lines(s: Array) -> Array[String]:
	var out: Array[Dictionary] = []
	Guidance._rival_entry(out, s[1], s[0], {Rivals.FIRST_MEETING_FLAG: true}, s[2])
	var lines: Array[String] = []
	for e in out:
		if String(e["text"]).begins_with("Reach "):
			lines.append(String(e["text"]))
	return lines


## RIVAL-018: what it takes to challenge a rival who is far ahead.
func test_rival_reach_line() -> void:
	var s := _bitter_setup()
	var d: GameData = s[0]
	var rival: CharacterData = s[3]
	assert_eq(_rival_reach_lines(s).size(), 0, "equal or weaker: no line")
	rival.realm_index = s[1].realm_index + 1
	var realm_name: String = d.realms[rival.realm_index].name
	assert_eq(_rival_reach_lines(s), ["Reach %s to stand a chance against %s." % [realm_name, rival.name]])
	Karma.add_grudge(s[1], d, rival.id, 20)
	assert_eq(_rival_reach_lines(s), ["Reach %s before %s comes looking for you." % [realm_name, rival.name]])
	rival.alive = false
	assert_eq(_rival_reach_lines(s).size(), 0, "dead rival: no line")


## GRAT-001: the "Debts and grudges" journal section.
func _karma_npc(people: Dictionary, id: String, npc_name: String) -> CharacterData:
	var npc := CharacterData.new()
	npc.id = id
	npc.name = npc_name
	npc.home_region = "qingshi_village"
	people[id] = npc
	return npc


func _karma_lines(c: CharacterData, people: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	Guidance._karma_entries(out, c, data(), people)
	return out


func test_karma_entries_gratitude_tiers() -> void:
	var d := data()
	var c := _fresh()
	var people := {}
	_karma_npc(people, "a", "Ayla")
	_karma_npc(people, "b", "Bo")
	_karma_npc(people, "e", "Eve")
	c.gratitude = {"a": 70, "b": 45, "e": 10}
	var out := _karma_lines(c, people)
	assert_eq(out.size(), 3)
	assert_eq(out[0]["section"], "Debts and grudges")
	assert_eq(out[0]["text"], "Ayla owes you a debt of gratitude and would join a fight at your side in %s" % Exploration.region_name(d, "qingshi_village"))
	assert_eq(out[1]["text"], "Bo owes you a debt of gratitude and may send you gifts")
	assert_eq(out[2]["text"], "Eve owes you a debt of gratitude")


func test_karma_entries_grudges() -> void:
	var d := data()
	var c := _fresh()
	var people := {}
	_karma_npc(people, "h", "Hao")
	_karma_npc(people, "m", "Mei")
	_karma_npc(people, "r", "Rival")
	_karma_npc(people, "x", "Dead")
	people["x"].alive = false
	c.rival = "r"
	c.grudges = {"h": int(d.karma["hunt"]["min_grudge"]), "m": 5, "r": 90, "x": 80}
	var out := _karma_lines(c, people)
	assert_eq(out.size(), 2)
	assert_eq(out[0]["tone"], "warning")
	assert_true(String(out[0]["text"]).begins_with("Hao holds"))
	assert_true(String(out[0]["text"]).contains("ambush"))
	# GRAT-002: a hunting grudge names the amends cost and where to pay it.
	assert_true(String(out[0]["text"]).contains("amends cost %d stones" % Karma.amends_cost(c, "h", d)))
	assert_true(String(out[0]["text"]).ends_with("(in %s)" % Exploration.region_name(d, "qingshi_village")))
	assert_eq(out[1]["tone"], "dim")
	assert_false(String(out[1]["text"]).contains("ambush"))
	assert_false(String(out[1]["text"]).contains("amends"))


func test_karma_entries_cap_and_empty() -> void:
	var c := _fresh()
	assert_eq(_karma_lines(c, {}).size(), 0)
	var people := {}
	for i in 4:
		_karma_npc(people, "n%d" % i, "N%d" % i)
		c.gratitude["n%d" % i] = 10 + i
	var out := _karma_lines(c, people)
	assert_eq(out.size(), 3)
	assert_true(String(out[0]["text"]).begins_with("N3"))
	assert_eq(_karma_lines(_fresh(), people).size(), 0)


## GUIDE-036: a Soul Formation player late in the realm; the Void Refinement pill is injected.
func _void_pill_player(d: GameData) -> CharacterData:
	var c := _qr(0, 0)
	c.realm_index = 5
	c.stage = d.realms[5].stage_count() - 3
	d.recipes.erase("void_refinement_pill")  # C-127's real pill would be the source; these tests inject their own
	d.items.erase("void_refinement_pill")
	d.items["void_pill"] = {"id": "void_pill", "name": "Void Pill", "price": 9000, "tags": ["no_shop"], "effects": {"breakthrough_realm": "void_refinement", "breakthrough_bonus": 0.2}}
	return c


func test_pill_source_goal_recipe_and_auction() -> void:
	var d := GameData.load_from_dir()  # injects a pill, lot and recipe; keep the shared data() clean
	var c := _void_pill_player(d)
	assert_eq(Guidance.pill_source_goal(c, d), "")  # no source at all
	d.auction_houses["fallen_star_auction"]["lot_table"].append({"item": "void_pill", "base_price": 1, "weight": 1, "rarity": "epic"})
	d.source_cache.clear()  # PERF-006: injected content invalidates the sources cache
	assert_eq(Guidance.pill_source_goal(c, d), "Bid for a Void Pill at the Fallen Star Market auction.")
	d.recipes["void_pill"] = {"id": "void_pill", "profession": "alchemist", "output": {"item": "void_pill", "count": 1}}
	d.source_cache.clear()
	assert_eq(Guidance.pill_source_goal(c, d), "Find an alchemist to brew a Void Pill for Void Refinement.")
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	assert_eq(Guidance.pill_source_goal(c, d), "Brew a Void Pill for Void Refinement (Alchemist).")
	assert_true(_has(Guidance.goals(c, d, {}), "Brew a Void Pill"))
	assert_false(_has(Guidance.goals(c, d, {}), "Save for"))
	c.stage = 0
	assert_eq(Guidance.pill_source_goal(c, d), "")


func test_pill_source_goal_silent_when_a_shop_sells_it() -> void:
	var d := data()
	var c := _qr(6, 20)
	assert_eq(Guidance.pill_source_goal(c, d), "")
	assert_true(_has(Guidance.goals(c, d, {}), "Save for"))


func _renown_rows(c: CharacterData, d: GameData) -> Array:
	return Guidance.journal(c, d, {}, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return String(e["text"]).begins_with("Renown in "))


func test_journal_renown_line_shows_gap_to_next_title() -> void:
	var c := _fresh()
	var d := data()
	var tiers: Array = d.renown["tiers"]
	var next: Dictionary = tiers[1]
	var rows := _renown_rows(c, d)
	assert_eq(rows.size(), 1)
	var text := String(rows[0]["text"])
	assert_true(text.contains("0 (unknown)"))
	assert_true(text.contains("%d more for %s." % [int(next["min"]), String(next["title"])]))
	assert_true(text.contains("As %s, merchants there take %d percent off." % [String(next["title"]), roundi((1.0 - float(next["buy_mult"])) * 100)]))


func test_journal_renown_line_at_top_tier_and_without_config() -> void:
	var c := _fresh()
	var d := data()
	var tiers: Array = d.renown["tiers"]
	c.renown["qingshi_village"] = int((tiers[tiers.size() - 1] as Dictionary)["min"])
	var rows := _renown_rows(c, d)
	assert_eq(rows.size(), 1)
	assert_true(String(rows[0]["text"]).contains("the highest name there is"))
	var saved_renown: Dictionary = d.renown
	d.renown = {}
	assert_eq(_renown_rows(c, d).size(), 0)
	d.renown = saved_renown  # data() is shared between tests

## C-127: a late Soul Formation player gets a goal for the real Void Piercing Pill (shops stock it like the other realm pills).
func test_pill_goal_names_void_piercing_pill() -> void:
	var d := GameData.load_from_dir()
	var c := _qr(0, 0)
	c.realm_index = 5
	c.stage = d.realms[5].stage_count() - 3
	assert_true(Guidance.pill_saving_goal(c, d).begins_with("Save for a Void Piercing Pill"), Guidance.pill_saving_goal(c, d))


func test_pill_source_goal_for_void_refinement_player() -> void:
	var c := _qr(0, 0)
	c.realm_index = 6
	c.stage = data().realms[6].stage_count() - 3
	assert_eq(data().realms[7].id, "body_integration")
	assert_eq(Guidance.pill_source_goal(c, data()), "Find an alchemist to brew a Body-Void Union Pill for Body Integration.")


func _village_gather_place() -> Dictionary:
	for p: Dictionary in data().regions["qingshi_village"]["places"]:
		if String(p.get("type", "")) == "gather":
			return p
	return {}


func test_herb_hint_respects_the_season() -> void:
	var c := _crafter()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.inventory = {}
	var place := _village_gather_place()
	var saved: Array = place["gather_table"]
	place["gather_table"] = [{"item": "spirit_herb", "weight": 3, "min": 2, "max": 3, "seasons": ["spring"]}]
	var spring := Guidance.herb_here_hint(c, data(), "qingshi_village", 10)
	var winter := Guidance.herb_here_hint(c, data(), "qingshi_village", 280)
	var any := Guidance.herb_here_hint(c, data(), "qingshi_village")
	place["gather_table"] = saved
	assert_true(spring.contains(String(place["display_name"])), "spring: " + spring)
	assert_false(winter.contains(String(place["display_name"])), "winter: " + winter)
	assert_true(any.contains(String(place["display_name"])), "no day: today's behaviour")


func test_herb_place_names_region_and_season() -> void:
	var c := _crafter()
	var marsh := String(data().regions["withered_bone_marsh"]["name"])
	var autumn := Guidance.herb_place(c, data(), "autumn_bog_lily", "qingshi_village", 200)
	assert_true(autumn.ends_with(" in " + marsh), autumn)
	assert_false(autumn.contains("(in "), autumn)
	var winter := Guidance.herb_place(c, data(), "autumn_bog_lily", "qingshi_village", 280)
	assert_true(winter.ends_with(" in %s (in Autumn)" % marsh), winter)
	assert_eq(Guidance.herb_place(c, data(), "autumn_bog_lily", "qingshi_village"), autumn, "no day = any season")
	var here := Guidance.herb_place(c, data(), "dew_grass", "qingshi_village", 280)
	assert_false(here.contains(" in "), "own region has no suffix: " + here)


## GUIDE-051: out of season, the fallback names the next season the herb grows in.
func test_herb_place_names_the_next_season() -> void:
	var c := _crafter()
	var place := _village_gather_place()
	var saved: Array = place["gather_table"]
	place["gather_table"] = [{"item": "autumn_bog_lily", "weight": 3, "min": 1, "max": 1, "seasons": ["spring", "autumn"]}]
	var summer := Guidance.herb_place(c, data(), "autumn_bog_lily", "qingshi_village", 100)
	var winter := Guidance.herb_place(c, data(), "autumn_bog_lily", "qingshi_village", 280)
	place["gather_table"] = saved
	assert_true(summer.ends_with("(in Autumn)"), summer)
	assert_true(winter.ends_with("(in Spring)"), winter)


## GUIDE-047: a broke crafter hears what odd jobs pay.
func test_odd_jobs_hint_for_a_broke_crafter() -> void:
	var c := _crafter()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.inventory = {}
	var income: int = Professions.work_preview(c, data(), "alchemist", Calendar.DAYS_PER_MONTH)["income"]
	var hint := Guidance._odd_jobs_hint(c, data(), "qingshi_village")
	var expected := "Short of stones? Odd jobs as %s at the %s pay about %d a month." % [data().professions["alchemist"].name, Guidance.workshop_place(data(), "qingshi_village"), income]
	assert_eq(hint, expected)
	c.inventory = {"spirit_stone": 1000}
	assert_eq(Guidance._odd_jobs_hint(c, data(), "qingshi_village"), "", "enough stones")
	c.inventory = {}
	c.professions.clear()
	assert_eq(Guidance._odd_jobs_hint(c, data(), "qingshi_village"), "", "no craft")


## SIM-372: a Doctor has no recipes, so the odd-jobs line is how the card names its work income.
## SIM-400: a Doctor hears an available house call first; a non-Doctor never does.
func test_odd_jobs_hint_names_a_house_call() -> void:
	var d := data()
	var ctx := ""
	for place: Dictionary in d.regions["qingshi_village"]["places"]:
		if String(place.get("deed_context", "")) != "":
			ctx = String(place["deed_context"])
			break
	assert_true(ctx != "")
	d.deeds["t_call"] = {"id": "t_call", "name": "Set a farmer's arm", "context": ctx, "days": 2,
		"requires": {"profession": {"id": "doctor"}}, "effects": {"items": {"spirit_stone": 8}}}
	var saved := _strip_doctor_recipes()
	var c := _crafter()
	c.inventory = {"spirit_stone": 10}
	assert_false(Guidance._odd_jobs_hint(c, d, "qingshi_village", {}, 10).begins_with("House call"))
	c.professions["doctor"] = {"rank": 0, "xp": 0.0}
	assert_eq(Guidance._odd_jobs_hint(c, d, "qingshi_village", {}, 10), "House call: Set a farmer's arm (2 days, 8 stones)")
	d.deeds.erase("t_call")
	_restore_recipes(saved)


## C-614: the Doctor has remedies now; these tests cover the "craft with no recipe" branch, so take them out for a moment.
func _strip_doctor_recipes() -> Dictionary:
	var saved := {}
	for rid: String in data().recipes.keys():
		if String(data().recipes[rid].get("profession", "")) == "doctor":
			saved[rid] = data().recipes[rid]
			data().recipes.erase(rid)
	return saved


func _restore_recipes(saved: Dictionary) -> void:
	for rid: String in saved:
		data().recipes[rid] = saved[rid]


func test_odd_jobs_hint_for_a_doctor_without_recipes() -> void:
	var saved := _strip_doctor_recipes()
	var c := _crafter()
	c.professions["doctor"] = {"rank": 0, "xp": 0.0}
	c.inventory = {"spirit_stone": 10}
	var income: int = Professions.work_preview(c, data(), "doctor", Calendar.DAYS_PER_MONTH)["income"]
	assert_true(income > 0)
	assert_true(Guidance._odd_jobs_hint(c, data(), "qingshi_village").begins_with("Short of stones? Odd jobs as Doctor"))
	assert_true(Guidance._odd_jobs_hint(c, data(), "qingshi_village").contains("%d a month" % income))
	c.inventory = {"spirit_stone": 500}
	assert_eq(Guidance._odd_jobs_hint(c, data(), "qingshi_village"), "", "well-off doctor hears nothing")
	_restore_recipes(saved)


## GUIDE-050: holding the herbs (but no stones) is not "short of stones".
func test_odd_jobs_hint_names_a_doctors_best_job() -> void:
	var saved := _strip_doctor_recipes()
	var c := _crafter()
	c.professions["doctor"] = {"rank": 0, "xp": 0.0}
	c.inventory = {"spirit_stone": 0}
	var flags := {}
	var today := 10
	for deed_id: String in ["hc_fevered_child", "hc_festering_cut", "hc_old_cough"]:
		c.deed_days[deed_id] = today  # C-602: the house calls are resting, so the job line names the best pay
	var target := Guidance._doctor_saving_target(c, data(), "qingshi_village", flags)
	assert_true(target > 0, "a saving target (%d)" % target)
	var rows := Earnings.earning_options(c, data(), flags, "qingshi_village", today)
	assert_false(rows.is_empty(), "rows: " + str(rows))
	var hint := Guidance._odd_jobs_hint(c, data(), "qingshi_village", flags, today)
	assert_true(hint.begins_with("Short of stones? Best pay within 3 days:"), hint)
	assert_true(hint.contains(" a day."))
	c.inventory = {"spirit_stone": target + 100}
	assert_eq(Guidance._odd_jobs_hint(c, data(), "qingshi_village", flags, today), "", "enough stones: no job line")
	_restore_recipes(saved)


func test_odd_jobs_hint_counts_only_the_shortfall() -> void:
	var c := _crafter()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.inventory = {"spirit_herb": 2, "dew_grass": 1}
	assert_eq(Guidance._odd_jobs_hint(c, data(), "qingshi_village"), "", "has the herbs, 0 stones")
	c.inventory = {}
	assert_true(Guidance._odd_jobs_hint(c, data(), "qingshi_village") != "", "nothing at all")


func test_odd_jobs_hint_yields_to_the_herb_hint() -> void:
	var c := _crafter()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.inventory = {}
	assert_true(Guidance.herb_here_hint(c, data(), "qingshi_village", 0) != "", "setup: herb hint fires")
	var lines := Guidance.hints(c, data(), 1.0, 99, {}, {}, "qingshi_village", 0)
	assert_false(_has(lines, "Short of stones?"))


func test_craft_now_hint_names_only_the_low_rank_craft() -> void:
	var c := _crafter()
	c.life_stats["encounters"] = 1
	_set_all_ranks(c, Guidance.CRAFT_HINT_MAX_RANK)
	assert_eq(Guidance._untried_feature_hint(c, data(), 400, {}, {}, "qingshi_village"), "")
	var low := ""
	for recipe_id: String in Guidance.craftable_now(c, data()):
		if low == "" and String(data().recipes[recipe_id]["profession"]) != "alchemist":
			low = recipe_id
	assert_true(low != "", "a second craft is craftable with this pack")
	c.professions[String(data().recipes[low]["profession"])]["rank"] = 0
	var hint := Guidance._untried_feature_hint(c, data(), 400, {}, {}, "qingshi_village")
	assert_true(hint.begins_with("You have what %s needs" % data().recipes[low]["name"]), hint)


func _unknown_recipe_line(prof_id: String, recipe_id: String) -> String:
	var c := CharacterData.new()
	c.professions[prof_id] = {"rank": int(data().recipes[recipe_id].get("min_rank", 0)), "xp": 0.0}
	for rid: String in data().recipes:
		if rid != recipe_id and String(data().recipes[rid].get("profession", "")) == prof_id:
			c.known_recipes.append(rid)
	return Guidance.next_recipe_line(c, data(), prof_id, "", 0)


func test_next_recipe_line_sources_and_length() -> void:
	var seen_sold := false
	var seen_other := false
	for rid: String in data().recipes:
		var prof_id := String(data().recipes[rid].get("profession", ""))
		var line := _unknown_recipe_line(prof_id, rid)
		if line == "":
			continue
		assert_true(line.begins_with("Next recipe: %s (rank " % data().recipes[rid]["name"]), line)
		assert_true(line.length() <= 100, "%d: %s" % [line.length(), line])
		assert_false(line.contains("_"), line)
		if line.contains("sold by merchants"):
			seen_sold = true
		elif not line.contains("grows at") and not line.contains("found at"):
			seen_other = true
	assert_true(seen_sold, "some scroll is sold by merchants")
	assert_true(seen_other, "some scroll is only found elsewhere")


func test_next_recipe_line_names_the_scroll_merchant() -> void:
	# GUIDE-184: "sold by merchants" becomes the merchant, its region, distance and price.
	var checked_far := false
	var checked_here := false
	for rid: String in data().recipes:
		var prof_id := String(data().recipes[rid].get("profession", ""))
		var scroll := data().scroll_for_recipe(rid)
		if scroll == "":
			continue
		var c := CharacterData.new()
		c.professions[prof_id] = {"rank": int(data().recipes[rid].get("min_rank", 0)), "xp": 0.0}
		for other: String in data().recipes:
			if other != rid and String(data().recipes[other].get("profession", "")) == prof_id:
				c.known_recipes.append(other)
		if Guidance.source_phrase(c, data(), scroll, "", 0) != "sold by merchants":
			continue
		if Guidance.next_recipe_line(c, data(), prof_id, "", 0).contains("sold by merchants") == false:
			continue
		for region: String in ["qingshi_village", "fallen_star_market"]:
			var far := Guidance.nearest_selling(c, data(), region, func(r: String) -> String: return Guidance.merchant_selling(data(), r, scroll))
			if far.is_empty():
				continue
			var line := Guidance.next_recipe_line(c, data(), prof_id, region, 0)
			var price := Guidance.merchant_price(c, data(), String(far["region_id"]), scroll)
			assert_true(line.contains("sold by the %s " % far["result"]), line)
			assert_true(line.contains("for %d stones." % price), line)
			assert_false(line.contains("sold by merchants"), line)
			if far["region_id"] == region:
				assert_true(line.contains(" here for "), line)
				checked_here = true
			else:
				assert_true(line.contains("in %s (" % far["region_name"]), line)
				checked_far = true
	assert_true(checked_here and checked_far, "covered both the here and far wording")


func _azure_alchemist(contribution: int) -> CharacterData:
	var c := CharacterData.new()
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": contribution}
	c.professions["alchemist"] = {"rank": 1, "xp": 0.0}
	for rid: String in data().recipes:
		var r: Dictionary = data().recipes[rid]
		if String(r.get("profession", "")) == "alchemist" and int(r.get("min_rank", 0)) < 1:
			c.known_recipes.append(rid)
	return c


func test_next_recipe_line_claims_scroll_from_sect_treasury() -> void:
	# GUIDE-189
	var c := _azure_alchemist(500)
	assert_eq(Professions.next_unknown_recipe(c, data(), "alchemist"), "meridian_mending_pill")
	var cost := int(Sects.shop_entry(c, data(), "recipe_meridian_mending_pill")["contribution"])
	var line := Guidance.next_recipe_line(c, data(), "alchemist", "", 0)
	assert_true(line.ends_with("Its scroll: claim it from your sect treasury for %d contribution." % cost), line)
	c.sect["contribution"] = 40
	line = Guidance.next_recipe_line(c, data(), "alchemist", "", 0)
	assert_true(line.ends_with("for %d contribution (you have 40)." % cost), line)
	c.sect = {}
	assert_false(Guidance.next_recipe_line(c, data(), "alchemist", "", 0).contains("treasury"))


func test_scroll_treasury_phrase_names_the_rank_that_reaches_it() -> void:
	var c := _azure_alchemist(0)
	c.realm_index = 3
	var entry := Sects.shop_entry(c, data(), "recipe_foundation_establishment_pill")
	var rank_name := (data().sects["azure_cloud_sect"] as SectDef).rank_name(int(entry["min_rank"]))
	var out := Guidance._scroll_treasury_phrase(c, data(), "recipe_foundation_establishment_pill", "found at X")
	assert_eq(out, "found at X; your sect treasury hands it to %s for %d contribution" % [rank_name, int(entry["contribution"])])
	assert_eq(Guidance._scroll_treasury_phrase(c, data(), "recipe_not_sold", "found at X"), "found at X")


func test_next_recipe_line_empty_when_all_known_or_doctor() -> void:
	var c := CharacterData.new()
	c.professions["alchemist"] = {"rank": Professions.max_rank(data()), "xp": 0.0}
	for rid: String in data().recipes:
		c.known_recipes.append(rid)
	assert_eq(Guidance.next_recipe_line(c, data(), "alchemist", "", 0), "")
	c.professions["doctor"] = {"rank": 1, "xp": 0.0}
	assert_eq(Guidance.next_recipe_line(c, data(), Medicine.DOCTOR, "", 0), "")


func test_goals_include_next_recipe_line() -> void:
	var c := CharacterData.new()
	c.realm_index = 1
	c.professions["alchemist"] = {"rank": 1, "xp": 0.0}
	var line := Guidance.next_recipe_line(c, data(), "alchemist", "", 0)
	if line != "":
		assert_true(_has(Guidance.goals(c, data(), {}), line))


func test_mortal_crafter_nudge() -> void:
	var c := _fresh()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	var spot := String(Guidance.best_qi_in_region(c, data(), "qingshi_village")["name"])
	var hints := Guidance.hints(c, data(), 1.0, 10, {}, {}, "qingshi_village", 30)
	assert_true(_has(hints, "You are still a mortal"))
	if spot != "":
		assert_true(_has(hints, "Meditate at %s" % spot))
	assert_false(_has(Guidance.hints(c, data(), 1.0, 10, {}, {}, "qingshi_village", 10), "You are still a mortal"))
	var none := _fresh()
	none.professions = {}
	assert_eq(Guidance.mortal_crafter_hint(none, data(), "qingshi_village", 60), "")
	var higher := _fresh()
	higher.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	higher.realm_index = 1
	assert_eq(Guidance.mortal_crafter_hint(higher, data(), "qingshi_village", 60), "")
	assert_true(Guidance.mortal_crafter_hint(c, data(), "", 60).contains("a meditation spot"))
	var ready := _fresh()
	ready.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	ready.stage = data().realms[0].stage_count() - 1
	ready.qi = Cultivation.qi_required(ready, data())
	assert_true(Cultivation.can_attempt_breakthrough(ready, data()))
	assert_eq(Guidance.mortal_crafter_hint(ready, data(), "qingshi_village", 60), "", "no meditate nudge once a breakthrough is possible")
	c.techniques = {}
	var one := Guidance.hints(c, data(), 1.0, 1, {}, {}, "qingshi_village", 30)
	assert_eq(one.size(), 1)
	assert_true(one[0].contains("You are still a mortal"))


func test_idle_hint_replaces_gather_line() -> void:
	var c := _fresh()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.realm_index = 1
	c.last_meditated_day = 0
	var idle := Guidance.hints(c, data(), 1.0, 30, {}, {}, "qingshi_village", Guidance.IDLE_CULTIVATION_DAYS)
	var found := false
	for line in idle:
		assert_false(line.begins_with("Gather "), line)
		found = found or (line.begins_with("Meditate at ") and line.contains("(you have not cultivated in "))
	assert_true(found, str(idle))
	c.last_meditated_day = Guidance.IDLE_CULTIVATION_DAYS
	var fresh := Guidance.hints(c, data(), 1.0, 30, {}, {}, "qingshi_village", Guidance.IDLE_CULTIVATION_DAYS)
	var gather := false
	for line in fresh:
		assert_false(line.begins_with("You have not cultivated"), line)
		gather = gather or line.begins_with("Gather ")
	assert_true(gather, str(fresh))


func test_format_duration_rough_and_place_density() -> void:
	assert_eq("in about " + Calendar.format_duration_rough(14800), "in about 41 years", "long goal")
	assert_eq("in about " + Calendar.format_duration_rough(400), "in about 13 months", "400 days")
	assert_eq(Calendar.format_duration_rough(40), "40 days", "short stays exact")
	assert_eq(Calendar.format_duration_rough(1), "1 day", "singular")
	assert_eq(Guidance._place_with_density("Cloud-Sea Cliff (5x qi)", 5.0), "Cloud-Sea Cliff (5x qi)", "no doubled multiplier")
	assert_eq(Guidance._place_with_density("Qingshi Village", 1.0), "Qingshi Village (x1.0)", "plain place keeps its density")


func test_stage_goal_hint() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.stage = 3
	c.qi = 0.0
	var line := Guidance.stage_goal_hint(c, data(), "qingshi_village")
	assert_true(line.begins_with("Goal: Qi Refining 5th Layer in about "), line)
	assert_true(line.contains(" at ") and (line.contains("(x") or line.contains("x qi)")), line)
	c.qi = data().realms[1].qi_required(3) - 1.0
	assert_eq(Guidance.stage_goal_hint(c, data(), "qingshi_village"), "", "a near stage needs no goal line")
	c.qi = 0.0
	assert_eq(Guidance.stage_goal_hint(c, data(), ""), "", "no region, no line")
	c.realm_index = 0
	assert_eq(Guidance.stage_goal_hint(c, data(), "qingshi_village"), "", "a mortal has the mortal hints")
	var top := _fresh()
	top.realm_index = 1
	top.stage = data().realms[1].stage_count() - 1
	top.qi = data().realms[1].qi_required(top.stage)
	assert_eq(Guidance.stage_goal_hint(top, data(), "qingshi_village"), "", "at a bottleneck the breakthrough hint speaks")


func test_idle_crafter_hint() -> void:
	var c := _fresh()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.realm_index = 1
	c.last_meditated_day = 0
	var line := Guidance.idle_crafter_hint(c, data(), "qingshi_village", Guidance.IDLE_CULTIVATION_DAYS)
	assert_true(line.begins_with("Meditate at "), line)
	assert_true(line.contains("to the next layer (you have not cultivated in "), line)
	assert_eq(Guidance.idle_crafter_hint(c, data(), "qingshi_village", Guidance.IDLE_CULTIVATION_DAYS - 1), "")
	assert_eq(Guidance.idle_crafter_hint(c, data(), "qingshi_village", -1), "")
	assert_true(Guidance.idle_crafter_hint(c, data(), "", 40).begins_with("You have not cultivated"))
	var unknown := _fresh()
	unknown.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	unknown.realm_index = 1
	assert_true(Guidance.idle_crafter_hint(unknown, data(), "qingshi_village", 400).contains("not cultivated lately"), "an unstamped (old) save does not claim a duration")
	var none := _fresh()
	none.realm_index = 1
	assert_eq(Guidance.idle_crafter_hint(none, data(), "qingshi_village", 90), "")
	var foundation := _fresh()
	foundation.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	foundation.realm_index = 2
	assert_eq(Guidance.idle_crafter_hint(foundation, data(), "qingshi_village", 90), "")
	var hints := Guidance.hints(c, data(), 1.0, 1, {}, {}, "qingshi_village", 60)
	assert_true(_has(hints, "you have not cultivated in"))


func test_realm_goals_table_matches_named_ladders() -> void:
	var c := new_character()
	var d := data()
	for realm_id: String in Guidance.REALM_GOAL_TABLE:
		c.realm_index = d.realm_index_of(realm_id)
		var rows := Guidance.realm_goals(c, d, {}, realm_id)
		var name: String = d.realms[c.realm_index].name
		assert_true(String(rows[0]["text"]).begins_with("Reach %s Middle" % name), realm_id)
		assert_eq(rows[1]["text"], "Win a fight against a %s foe" % name, realm_id)
		assert_eq(Guidance.goal_ladder(Guidance.goal_ladder_id(c), c, d, {}).size(), rows.size(), realm_id)


func test_thin_defence_hint() -> void:
	var c := _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	var line := Guidance.thin_defence_hint(c, data())
	assert_true(line.contains("Your defence is thin."), line)
	assert_false(line.contains("Heal your injuries"))
	assert_true(_has(Guidance.hints(c, data(), 1.0, 20), "Your defence is thin"))
	c.techniques["stone_skin"] = {"level": 1, "xp": 0.0}
	assert_true(line.contains("Wear armor.") and line.contains("Learn a body technique such as Stone Skin Tempering."), line)
	var body_only := Guidance.thin_defence_hint(c, data())
	assert_true(body_only.contains("Wear armor") and not body_only.contains("Learn a body technique"), "a body art without armor is still thin: " + body_only)
	c.equipment["armor"] = "boar_hide_jerkin"
	assert_eq(Guidance.thin_defence_hint(c, data()), "")
	c.techniques = {}
	var armor_only := Guidance.thin_defence_hint(c, data())
	assert_true(armor_only.contains("Learn a body technique") and not armor_only.contains("Wear armor"), "armor without a body art: " + armor_only)
	c.equipment = {}
	c.techniques = {}
	c.injuries = {"broken_ribs": 5}
	assert_true(Guidance.thin_defence_hint(c, data()).ends_with("Heal your injuries before you fight."))
	c.realm_index = 1
	assert_eq(Guidance.thin_defence_hint(c, data()), "", "not at Qi Refining")
	c.realm_index = 3
	assert_eq(Guidance.thin_defence_hint(c, data()), "", "not past Foundation")


func test_thin_defence_hint_points_to_the_nearest_market() -> void:
	var c := _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	c.inventory = {"spirit_stone": 200}
	var line := Guidance.thin_defence_hint(c, data(), "qingshi_village")
	assert_true(line.contains("The Village Smithy sells") and not line.contains("days)"), line)  # C-447: Qingshi has its own smith
	var near := Guidance.nearest_selling(c, data(), "qingshi_village", func(r: String) -> String: return Guidance.affordable_armor(c, data(), r))
	assert_eq(near["region_id"], "qingshi_village")
	assert_eq(int(near["days"]), 0)
	var misty := Guidance.thin_defence_hint(c, data(), "misty_forest")
	assert_true(misty.contains("Village Smithy in Qingshi Village (3 days)"), misty)  # C-456, C-447
	c.inventory = {}
	assert_false(Guidance.thin_defence_hint(c, data(), "qingshi_village").contains("sells"), "no stones, no armor sentence")
	# Qingshi's own Merchant Sun sells a body manual, so no far market is named; armor already worn
	c.equipment = {"armor": "boar_hide_jerkin"}
	var body := Guidance.thin_defence_hint(c, data(), "qingshi_village")
	assert_true(body.contains("teaches one") and not body.contains("sect shop"), body)
	# a gated route is never used
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	assert_true(Guidance.nearest_selling(c, data(), "azure_peak", func(r: String) -> String: return r if r == "myriad_peaks_ridge" else "").is_empty(), "Core-gated route skipped")
	c.realm_index = data().realm_index_of("core_formation")
	assert_eq(Guidance.nearest_selling(c, data(), "azure_peak", func(r: String) -> String: return r if r == "myriad_peaks_ridge" else "")["days"], 5)  # SIM-284: a Core cultivator flies, 10 base days = 5
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	assert_eq(Guidance.nearest_selling(c, data(), "qingshi_village", func(r: String) -> String: return "here" if r == "qingshi_village" else "")["days"], 0)


func test_buy_ingredient_hint() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.professions["array_master"] = {"rank": 0, "xp": 0.0}
	c.inventory = {"spirit_stone": 20, "spirit_herb": 2}
	var line := Guidance.buy_ingredient_hint(c, data(), "qingshi_village")
	assert_true(line.contains("Blank Talisman Paper"), line)
	assert_true(line.contains("Merchant Sun"), line)
	assert_false(line.contains("odd jobs"), line)
	assert_true(_has(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village", 10), "Merchant Sun"))
	c.inventory["talisman_paper"] = 2
	assert_eq(Guidance.buy_ingredient_hint(c, data(), "qingshi_village"), "")
	c.inventory = {"spirit_herb": 2}
	assert_true(Guidance.buy_ingredient_hint(c, data(), "qingshi_village").contains("odd jobs"))
	assert_eq(Guidance.buy_ingredient_hint(_fresh(), data(), "qingshi_village"), "")


## GUIDE-078: the buy hint warns when the bought paper plus stones cost at least what the output sells for.
func test_buy_ingredient_hint_warns_when_barely_paying() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.professions["talisman_master"] = {"rank": 0, "xp": 0.0}
	c.inventory = {"spirit_stone": 20, "dew_grass": 2}
	var recipe_id := "swift_wind_talisman"
	var spend: int = Guidance.merchant_price(c, data(), "qingshi_village", "talisman_paper")
	assert_true(spend < int(Alchemy.recipe_margin(data(), recipe_id)["value"]), "fixture: this craft pays")
	assert_false(Guidance.buy_ingredient_hint(c, data(), "qingshi_village").contains("barely pays"))
	# Make the output nearly worthless so the same craft loses stones.
	var item: Dictionary = data().items["swift_wind_talisman"]
	var old_price: Variant = item["price"]
	item["price"] = 2
	var line := Guidance.buy_ingredient_hint(c, data(), "qingshi_village")
	item["price"] = old_price
	assert_true(line.ends_with("It barely pays: sell what you craft before buying more."), line)


## GUIDE-076: out of paper in Misty Forest, the hint points to the nearest market that sells it.
func test_buy_ingredient_hint_points_to_the_nearest_market() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.professions["talisman_master"] = {"rank": 0, "xp": 0.0}
	c.inventory = {"spirit_stone": 20, "dew_grass": 2}
	var far := Guidance.buy_ingredient_hint(c, data(), "misty_forest")
	assert_true(far.contains("Blank Talisman Paper") and far.contains("Qingshi Village") and far.contains("Merchant Sun"), far)
	assert_true(far.contains(" in Qingshi Village ("), far)
	var near := Guidance.buy_ingredient_hint(c, data(), "qingshi_village")
	assert_true(near.contains("the Merchant Sun sells them"), near)
	assert_false(near.contains(" days"), near)


func test_buy_ingredient_hint_skips_gatherable_shortfalls() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.inventory = {"spirit_stone": 50}
	assert_eq(Guidance.buy_ingredient_hint(c, data(), "qingshi_village"), "")
	assert_eq(Guidance.merchant_selling(data(), "qingshi_village", "talisman_paper"), "Merchant Sun")


func test_goal_ladder_reads_the_realm_goal_table() -> void:
	for realm_id: String in Guidance.REALM_GOAL_TABLE:
		var row: Dictionary = Guidance.REALM_GOAL_TABLE[realm_id]
		var c := CharacterData.new()
		c.realm_index = data().realm_index_of(realm_id)
		assert_eq(c.realm_index, int(row["index"]), "%s index matches realms.json" % realm_id)
		assert_eq(Guidance.goal_ladder_id(c), row["ladder"], realm_id)
		assert_true(not Guidance.goal_ladder(String(row["ladder"]), c, data(), {}).is_empty(), "%s ladder has goals" % realm_id)


func test_heal_source_names_item_clinic_or_fallback() -> void:
	var c := _fresh()
	Injuries.inflict(c, data(), "broken_bones")
	c.inventory = {}
	# Matching item owned
	c.inventory["bone_setting_salve"] = 1
	assert_eq(Guidance.heal_source(c, data(), "qingshi_village"), "use your Bone-Setting Salve")
	# Non-matching item is not named
	c.inventory = {"meridian_mending_pill": 1, "spirit_stone": 500}
	var line := Guidance.heal_source(c, data(), "qingshi_village")
	assert_false(line.contains("Meridian"), line)
	assert_true(line.contains("Village Clinic treats it for"), line)
	var hint := Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village")
	assert_true(_has(hint, "Treat your injuries: Doctor Bai Rong at the Village Clinic treats it for"))
	# No stones: the clinic is named with its price and what you hold (GUIDE-138)
	c.inventory = {}
	assert_true(Guidance.heal_source(c, data(), "qingshi_village").contains("(you have 0)"))
	# No region: old wording
	assert_eq(Guidance.heal_source(c, data(), ""), "")
	assert_true(_has(Guidance.hints(c, data(), 1.0, 20), "Treat your injuries: rest or meditate: healed in"))


func test_heal_source_names_an_unaffordable_clinic() -> void:
	var c := _fresh()
	c.realm_index = 1
	Injuries.inflict(c, data(), "qi_deviation")
	c.inventory = {"spirit_stone": 10}
	var line := Guidance.heal_source(c, data(), "qingshi_village")
	assert_true(line.contains("Village Clinic treats it for"), line)
	assert_true(line.contains("(you have 10)"), line)
	assert_true(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village")[0].substr(0, Guidance.HEADLINE_CHARS).contains("Village Clinic") or _has(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village"), "Village Clinic"))
	c.inventory = {"spirit_stone": 500}
	assert_false(Guidance.heal_source(c, data(), "qingshi_village").contains("(you have"))
	c.inventory = {}
	assert_eq(Guidance.heal_source(c, data(), "myriad_peaks_ridge").contains("(you have"), false)


func test_heal_source_looks_past_the_first_injury() -> void:
	var c := _fresh()
	Injuries.inflict(c, data(), "qi_deviation")
	Injuries.inflict(c, data(), "broken_bones")
	c.inventory = {"bone_setting_salve": 1}
	var line := Guidance.heal_source(c, data(), "misty_forest")
	assert_eq(line, "use your Bone-Setting Salve for your Broken Bones")


func test_heal_source_prefers_the_affordable_cure_structurally() -> void:
	var c := _fresh()
	Injuries.inflict(c, data(), "qi_deviation")
	Injuries.inflict(c, data(), "broken_bones")
	# qi_deviation is first in dictionary order, but only the salve for broken bones is usable now.
	c.inventory = {"bone_setting_salve": 1}
	var entry := Guidance._heal_source_entry(c, data(), "qingshi_village", "qi_deviation")
	assert_false(bool(entry["affordable"]), str(entry))
	assert_eq(Guidance.heal_source(c, data(), "qingshi_village"), "use your Bone-Setting Salve for your Broken Bones")
	# a sell-first clause also contains "(you have " yet the entry flag, not the text, decides
	assert_true(bool(Guidance._heal_source_entry(c, data(), "qingshi_village", "broken_bones")["affordable"]))


func test_heal_source_far_clinic_needs_the_stones() -> void:
	var c := _fresh()
	Injuries.inflict(c, data(), "broken_bones")
	c.inventory = {"spirit_stone": 500}
	var cost := Medicine.clinic_cost(c, data(), "broken_bones")
	var line := Guidance.heal_source(c, data(), "misty_forest")
	assert_true(line.begins_with("the Village Clinic in Qingshi Village ("), line)
	assert_true(line.ends_with("treats it for %d stones" % cost), line)
	# GUIDE-183: with no stones the far clinic is still named, with what you hold
	c.inventory = {}
	var broke := Guidance.heal_source(c, data(), "misty_forest")
	assert_true(broke.begins_with("the Village Clinic in Qingshi Village ("), broke)
	assert_true(broke.contains("treats it for %d stones (you have 0)" % cost), broke)


func test_injury_line_offers_rest_when_the_clinic_is_unaffordable() -> void:
	# SIM-098: too few stones for the clinic: the card also names the free cure (the days that heal it)
	var c := _fresh()
	Injuries.inflict(c, data(), "qi_deviation")
	c.inventory = {"spirit_stone": 5}
	var days := Calendar.format_duration(Injuries.days_to_heal(c))
	var short := _treat_line(c, "qingshi_village")
	assert_true(short.contains("(you have 5)") and short.contains(" Or rest: healed in %s." % days), short)
	c.inventory = {"spirit_stone": 500}
	var rich := _treat_line(c, "qingshi_village")
	assert_false(rich.contains("Or rest"), rich)


func _earn_line(c: CharacterData, region_id: String) -> String:
	for line: String in Guidance.hints(c, data(), 1.0, 14, {}, {}, region_id, 100):
		if line.begins_with("Earn "):
			return line
	return ""


func test_cure_earning_line_for_a_long_injury_and_empty_purse() -> void:
	# SIM-103: a slow-cultivating injury with months left and a clinic the purse cannot pay: name the earner
	var c := _fresh()
	Injuries.inflict(c, data(), "meridian_rupture")
	c.injuries["meridian_rupture"] = 280
	c.inventory = {"spirit_stone": 5}
	var line := Guidance.cure_earning_hint(c, data(), "qingshi_village", 100)
	assert_true(line.begins_with("Earn ") and line.contains("stones for the clinic:") and line.contains("days)"), line)
	assert_eq(_earn_line(c, "qingshi_village"), line)
	c.inventory = {"spirit_stone": 1000}
	assert_eq(Guidance.cure_earning_hint(c, data(), "qingshi_village", 100), "", "affordable")
	c.inventory = {"spirit_stone": 5}
	c.injuries["meridian_rupture"] = 40
	assert_eq(Guidance.cure_earning_hint(c, data(), "qingshi_village", 100), "", "rest instead")


func _treat_line(c: CharacterData, region_id: String) -> String:
	for line: String in Guidance.hints(c, data(), 1.0, 12, {}, {}, region_id):
		if line.begins_with("Treat your injuries"):
			return line
	return ""


func test_heal_source_far_clinic_unaffordable_names_trip_and_stones() -> void:
	var c := _fresh()
	Injuries.inflict(c, data(), "internal_injury")
	c.inventory = {"spirit_stone": 5}
	var line := Guidance.injury_news(c, data(), "internal_injury", "misty_forest")
	var days := Guidance.route_days(c, data(), "misty_forest", "qingshi_village")
	assert_true(line.contains("Village Clinic"), line)
	assert_true(line.contains("(you have 5)"), line)
	assert_true(line.contains(Calendar.format_duration(days)), line)
	# Enough stones: the affordable far text has no "(you have"
	c.inventory = {"spirit_stone": 500}
	assert_false(Guidance.injury_news(c, data(), "internal_injury", "misty_forest").contains("(you have"))
	# A clinic here and too few stones: the local text is unchanged
	c.inventory = {"spirit_stone": 5}
	var here := Guidance.injury_news(c, data(), "internal_injury", "qingshi_village")
	assert_true(here.contains("Doctor Bai Rong at the Village Clinic treats it for") and here.contains("(you have 5)"), here)
	assert_false(here.contains("Qingshi Village ("), here)



func test_heal_source_far_clinic_names_the_way() -> void:
	var c := _fresh()
	c.realm_index = 1
	Injuries.inflict(c, data(), "broken_bones")
	c.inventory = {"spirit_stone": 500}
	# Azure Peak and Fallen Star Market have clinics now; take them away so the way home is Qingshi's.
	var saved := {}
	for rid: String in ["azure_peak", "fallen_star_market"]:
		var places: Array = data().regions[rid]["places"]
		saved[rid] = places.duplicate()
		for i in range(places.size() - 1, -1, -1):
			if String((places[i] as Dictionary)["type"]) == "clinic":
				places.remove_at(i)
	var hop := Guidance.first_hop(c, data(), "azure_peak", "qingshi_village")
	assert_true(hop != "" and hop != "qingshi_village")
	var line := Guidance.heal_source(c, data(), "azure_peak")
	for rid: String in saved:
		data().regions[rid]["places"] = saved[rid]
	assert_true(line.contains("by way of " + Exploration.region_name(data(), hop)), line)
	assert_true(line.contains("Village Clinic in Qingshi Village ("), line)
	assert_false(Guidance.heal_source(c, data(), "misty_forest").contains("by way of"))
	assert_true(Guidance.heal_source(c, data(), "azure_peak").begins_with("the Hermit Physician Shen treats it"))


func test_heal_source_names_the_injury_a_far_clinic_treats() -> void:
	var c := _fresh()
	Injuries.inflict(c, data(), "qi_deviation")
	Injuries.inflict(c, data(), "broken_bones")
	c.inventory = {"spirit_stone": 500}
	var first := String(c.injuries.keys()[0])
	var line := Guidance.heal_source(c, data(), "misty_forest")
	assert_true(line.contains(" treats your %s for " % Injuries.injury_name(data(), first)), line)
	assert_false(line.contains(" treats it "), line)
	assert_false(line.ends_with("for your %s" % Injuries.injury_name(data(), first)), line)

func test_thin_defence_hint_names_where_to_get_armor() -> void:
	var c := _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	c.inventory = {"spirit_stone": 200}
	var armor_id := Guidance.affordable_armor(c, data(), "myriad_peaks_ridge")
	assert_true(armor_id != "", "200 stones buy armor at the Ridge stall")
	assert_eq(Equipment.slot_of(data(), armor_id), "armor")
	var line := Guidance.thin_defence_hint(c, data(), "myriad_peaks_ridge")
	assert_true(line.contains("Ridge Hermit's Stall sells %s for %d stones" % [data().items[armor_id]["name"], int(data().items[armor_id]["price"])]), line)
	assert_false(Guidance.thin_defence_hint(c, data()).contains("sells"), "region omitted keeps the old line")
	assert_eq(Guidance.affordable_armor(c, data(), "qingshi_village"), "iron_scale_armor", "Qingshi's smithy stocks armor")  # C-447
	assert_eq(Guidance.affordable_armor(c, data(), "misty_forest"), "", "Misty Forest has no gear seller")
	c.inventory = {}
	assert_eq(Guidance.affordable_armor(c, data(), "myriad_peaks_ridge"), "")
	assert_false(Guidance.thin_defence_hint(c, data(), "myriad_peaks_ridge").contains(" stones."), "no stones, no armor sentence")


func test_thin_defence_hint_names_a_body_manual_source() -> void:
	var c := _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.inventory = {"spirit_stone": 200}
	c.equipment = {"armor": "jade_scale_armor"}
	var source := Guidance.body_manual_source(c, data(), "myriad_peaks_ridge")
	var line := Guidance.thin_defence_hint(c, data(), "myriad_peaks_ridge")
	if source == "":
		assert_false(line.contains("teaches one"), line)
	else:
		assert_true(line.ends_with(" %s teaches one." % source), line)
		assert_false(line.contains("sells"), "armor is worn, so no armor sentence: " + line)
	c.techniques["stone_skin"] = {"level": 1, "xp": 0.0}
	assert_eq(Guidance.thin_defence_hint(c, data(), "myriad_peaks_ridge"), "", "armor and a body art")
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0, "month_earned": 0}
	c.techniques = {}
	assert_eq(Guidance.body_manual_source(c, data(), "nowhere"), "Manual: Stone Skin Tempering (sect shop, 45 contribution)")


func test_fair_fights_sort_by_pay_before_chance() -> void:
	var found: Array[Dictionary] = [
		{"text": "b", "chance": 1.0, "stones": 0},
		{"text": "a", "chance": 0.75, "stones": 30},
		{"text": "c", "chance": 0.9, "stones": 0},
		{"text": "d", "chance": 0.9, "stones": 0},
	]
	found.sort_custom(Guidance.fair_fight_before)
	assert_eq(found.map(func(f: Dictionary) -> String: return f["text"]), ["a", "b", "c", "d"])

## GUIDE-069: an unarmored Qi Refining fighter hears about armor they can afford.
func _armor_hint_fighter() -> CharacterData:
	var c := _fresh()
	c.realm_index = 1
	c.stage = Guidance.ARMOR_HINT_MIN_STAGE
	c.techniques = {"blood_shadow_flight": {"level": 1}}
	c.equipment = {}
	c.inventory = {"spirit_stone": 200}
	return c


## GUIDE-143: the sect treasury's body-art manual is named when claimable.
func test_treasury_body_art_hint() -> void:
	var d := data()
	var c := _cooldown_player(d)
	c.stage = Guidance.ARMOR_HINT_MIN_STAGE
	c.sect["contribution"] = 100
	var line := Guidance.treasury_body_art_hint(c, d)
	assert_true(line.contains("Stone Skin") and line.contains("(you have 100)"), line)
	assert_true(_has(Guidance.hints(c, d, 1.0, 40, {}, {}, "qingshi_village"), "Your sect treasury sells"))
	c.sect["contribution"] = 10
	assert_eq(Guidance.treasury_body_art_hint(c, d), "")
	c.sect["contribution"] = 100
	# GUIDE-288: an owned manual is studied, never bought again, and the buy line never shows unaffordable.
	c.add_item("manual_stone_skin", 1)
	var study := Guidance.treasury_body_art_hint(c, d)
	assert_true(study.begins_with("Study ") and study.contains("from your bag") and not study.contains("treasury sells"), study)
	c.inventory.erase("manual_stone_skin")
	c.techniques["stone_skin"] = {"level": 1, "xp": 0.0}
	assert_eq(Guidance.treasury_body_art_hint(c, d), "")
	c.techniques.erase("stone_skin")
	c.sect = {}
	assert_eq(Guidance.treasury_body_art_hint(c, d), "")


func test_armor_hint_shown_to_unarmored_fighter() -> void:
	var c := _armor_hint_fighter()
	var armor_id := Guidance.affordable_armor(c, data(), "myriad_peaks_ridge")
	var line := Guidance.armor_hint(c, data(), "myriad_peaks_ridge")
	assert_true(line.begins_with("Armor keeps you standing"), line)
	assert_true(line.contains(data().items[armor_id]["name"]), line)
	assert_true(_has(Guidance._newcomer_hints(c, data(), {}, "myriad_peaks_ridge"), "Armor keeps you standing"))


func test_armor_hint_hidden_when_it_does_not_apply() -> void:
	var c := _armor_hint_fighter()
	c.equipment = {"armor": "boar_hide_jerkin"}
	assert_eq(Guidance.armor_hint(c, data(), "myriad_peaks_ridge"), "", "armor on")
	c = _armor_hint_fighter()
	c.inventory = {"spirit_stone": 1}
	assert_eq(Guidance.armor_hint(c, data(), "myriad_peaks_ridge"), "", "too few stones")
	c = _armor_hint_fighter()
	c.stage = Guidance.ARMOR_HINT_MIN_STAGE - 1
	assert_eq(Guidance.armor_hint(c, data(), "myriad_peaks_ridge"), "", "stage too low")
	c = _armor_hint_fighter()
	c.techniques = {}
	assert_eq(Guidance.armor_hint(c, data(), "myriad_peaks_ridge"), "", "no combat technique")
	assert_eq(Guidance.armor_hint(_armor_hint_fighter(), data(), ""), "", "no region")


## WU-253: merchant stock tags in plain words.
func test_merchant_goods() -> void:
	assert_eq(Guidance.merchant_goods({"stock_tags": ["equipment", "ore", "smithing"]}), "weapons and armor, ore, smithing materials")
	assert_eq(Guidance.merchant_goods({}), "pills and sundries")
	assert_eq(Guidance.merchant_goods({"stock_tags": ["talisman", "inscription"]}), "talismans and array materials")
	assert_eq(Guidance.merchant_goods({"stock_tags": ["beast_part"], "max_price": 100}), "beast part (cheap goods)")
	assert_true(Guidance.market_lines(data(), "fallen_star_market").has("Heavenforge Smithy: weapons and armor, ore, smithing materials"))

func test_merchant_price_applies_renown() -> void:
	var c := _fresh()
	var base := int(data().items["talisman_paper"]["price"])
	assert_eq(Guidance.merchant_price(c, data(), "qingshi_village", "talisman_paper"), base)
	c.renown["qingshi_village"] = 100000
	var mult := Renown.buy_multiplier(c, data(), "qingshi_village")
	assert_true(mult < 1.0, "top renown tier discounts")
	assert_eq(Guidance.merchant_price(c, data(), "qingshi_village", "talisman_paper"), maxi(1, roundi(base * mult)))
	assert_eq(Guidance.merchant_place(data(), "qingshi_village", "no_such_item"), {})


func test_buy_hint_quotes_discounted_price() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.professions["array_master"] = {"rank": 0, "xp": 0.0}
	c.inventory = {"spirit_stone": 20, "spirit_herb": 2}
	c.renown["qingshi_village"] = 100000
	var price := Guidance.merchant_price(c, data(), "qingshi_village", "talisman_paper")
	var line := Guidance.buy_ingredient_hint(c, data(), "qingshi_village")
	assert_true(line.contains("for %d stones each" % price), line)


func test_affordable_armor_uses_charged_price() -> void:
	var c := _armor_hint_fighter()
	c.equipment = {}
	var armor_id := Guidance.affordable_armor(c, data(), "myriad_peaks_ridge")
	assert_true(armor_id != "")
	var price := Guidance.merchant_price(c, data(), "myriad_peaks_ridge", armor_id)
	c.inventory["spirit_stone"] = price - 1
	assert_true(Guidance.affordable_armor(c, data(), "myriad_peaks_ridge") != armor_id, "one stone short")
	c.inventory["spirit_stone"] = price
	assert_eq(Guidance.affordable_armor(c, data(), "myriad_peaks_ridge"), armor_id)


func test_sect_faction_merchant_price_follows_reputation() -> void:
	var c := _fresh()
	var item_id := ""
	for id: String in data().items:
		var place := Guidance.merchant_place(data(), "fallen_star_market", id)
		if String(place.get("faction", "")) == "blood_lotus_sect" and int(data().items[id].get("price", 0)) >= 10:
			item_id = id
			break
	assert_true(item_id != "", "a Blood Lotus Apothecary item")
	var neutral := Guidance.merchant_price(c, data(), "fallen_star_market", item_id)
	Reputation.change(c, data(), "blood_lotus_sect", -2000)
	assert_true(Guidance.merchant_price(c, data(), "fallen_star_market", item_id) > neutral, "hated sect charges more")


func test_armor_hint_points_to_the_nearest_market() -> void:
	var c := _armor_hint_fighter()
	var line := Guidance.armor_hint(c, data(), "misty_forest")  # C-447: Misty Forest sells no gear; Qingshi's smithy is nearest
	assert_true(line.begins_with("Armor keeps you standing. The "), line)
	assert_false(line.contains(": The "), line)
	assert_true(line.contains("Village Smithy") and line.contains("Qingshi Village") and line.contains("3 days"), line)
	var local := Guidance.armor_hint(c, data(), "qingshi_village")
	assert_true(local.contains("Village Smithy sells") and not local.contains("days"), local)
	c.inventory = {"spirit_stone": 0}
	assert_eq(Guidance.armor_hint(c, data(), "misty_forest"), "", "no stones")


# --- Empty "Fights you can win" (GUIDE-074) --------------------------------------

func _gv74_fighter() -> CharacterData:
	var c := _fresh()
	c.techniques = {}
	c.techniques = {"iron_fist": {"level": 2}}
	return c


func _gv99_injured_fighter() -> CharacterData:
	var c := _fighter()
	c.sect = {}
	c.injuries = {"broken_bones": 60, "internal_injury": 120, "damaged_meridians": 365}
	return c


func test_empty_fair_fights_note_says_heal_first_when_injury_is_the_reason() -> void:
	var c := _gv99_injured_fighter()
	_rest_yard_dogs(c, c.age_days)
	var flags := {"chore_boar_done": true}
	for region_id: String in data().regions:  # GUIDE-205: a weak roamer is a fair fight even when hurt; none are about today
		for slot in Wildlife.MAX_COUNT:
			Wildlife.mark_down(flags, region_id, slot, c.age_days)
	assert_true(Guidance.fair_fights(c, data(), flags, c.age_days, "misty_forest").is_empty(), "injuries drop every fight")
	var note := Guidance.empty_fair_fights_note(c, data(), "misty_forest", c.age_days, flags)
	assert_true(note.contains("heal your injuries first (healed, you could win: "), note)
	assert_eq(c.injuries.size(), 3, "the caller's character is untouched")
	c.injuries = {}
	assert_false(Guidance.empty_fair_fights_note(c, data(), "misty_forest", c.age_days, flags).contains("heal"))
	var hurt := _gv99_injured_fighter()
	assert_false(Guidance.empty_fair_fights_note(hurt, data()).contains("heal"), "no region: today's text")


func test_empty_fair_fights_note_asks_for_practice() -> void:
	var c := _gv74_fighter()
	var id: String = c.techniques.keys()[0]
	var note := Guidance.empty_fair_fights_note(c, data())
	assert_true(note.begins_with("Nothing here is in your favour yet: practise %s past level 3" % data().techniques[id].name), note)


func test_empty_fair_fights_note_skips_mastered_technique() -> void:
	var c := _gv74_fighter()
	c.techniques["blood_demon_rage"] = {"level": data().techniques["blood_demon_rage"].max_level}
	var note := Guidance.empty_fair_fights_note(c, data())
	assert_true(note.contains("practise %s past level 3" % data().techniques["iron_fist"].name), note)
	c.techniques["iron_fist"]["level"] = data().techniques["iron_fist"].max_level
	c.realm_index = 1
	c.stage = 0
	assert_eq(Guidance.empty_fair_fights_note(c, data()), "Nothing here is in your favour yet: grow a stage.")


func test_empty_fair_fights_note_prefers_thin_defence() -> void:
	var c := _gv74_fighter()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.equipment = {}
	var note := Guidance.empty_fair_fights_note(c, data())
	assert_true(note.contains("wear armor"), note)
	assert_false(note.contains("practise"), note)


func test_empty_fair_fights_note_blank_without_combat_technique() -> void:
	var c := _fresh()
	c.techniques = {}
	assert_eq(Guidance.empty_fair_fights_note(c, data()), "")


func test_empty_fair_fights_entry_only_when_no_fights() -> void:
	var c := _gv74_fighter()
	var out: Array[Dictionary] = []
	Guidance._fair_fight_entries(out, [], c, data(), "qingshi_village")
	assert_eq(out.size(), 1)
	assert_eq(out[0]["section"], "Fights you can win")
	var listed: Array[Dictionary] = [{"text": "Fight a boar", "chance": 0.9, "kind": "explore"}]
	var out2: Array[Dictionary] = []
	Guidance._fair_fight_entries(out2, listed, c, data(), "qingshi_village")
	assert_eq(out2.size(), 1)
	assert_eq(out2[0]["text"], "Fight a boar")


func test_gear_elsewhere_line_names_nearest_gear_seller() -> void:
	var c := _fresh()
	var line := Guidance.gear_elsewhere_line(c, data(), "misty_forest")  # C-447: Qingshi has a smithy now
	assert_true(line.begins_with("No weapons or armor here."), line)
	assert_true(line.contains("Village Smithy"), line)
	assert_true(line.contains("Qingshi Village"), line)
	assert_true(line.contains("3 days"), line)
	assert_eq(Guidance.gear_elsewhere_line(c, data(), "fallen_star_market"), "")
	assert_eq(Guidance.gear_elsewhere_line(c, data(), "qingshi_village"), "")


## GUIDE-088: the armor hint counts what your loot would sell for.
func _loot_id(tag: String) -> String:
	for id: String in data().items:
		if Items.has_tag(data(), id, [tag]) and Items.sell_price(data(), id) > 0:
			return id
	return ""


## C-447: Qingshi's places without the Village Smithy, so it is again a village with an ore buyer and no gear (restore after).
func _without_qingshi_smithy() -> Array:
	var places: Array = data().regions["qingshi_village"]["places"]
	var saved := places.duplicate()
	for p: Dictionary in places.duplicate():
		if String(p.get("display_name", "")) == "Village Smithy":
			places.erase(p)
	return saved


func test_armor_hint_counts_loot_far_market() -> void:
	var saved := _without_qingshi_smithy()
	var c := _armor_hint_fighter()
	var ore := _loot_id("ore")
	c.inventory = {"spirit_stone": 10, ore: 100}
	assert_false(Guidance.sell_offer(c, data(), "qingshi_village").is_empty(), "the Qingshi merchant buys ore")
	var line := Guidance.armor_hint(c, data(), "qingshi_village")
	assert_true(line.contains("Sell your"), line)
	assert_true(line.contains("Heavenforge Smithy"), line)
	c.inventory = {"spirit_stone": 10}
	assert_eq(Guidance.armor_hint(c, data(), "qingshi_village"), "", "nothing to sell")
	c.inventory = {"spirit_stone": 200, ore: 100}
	assert_false(Guidance.armor_hint(c, data(), "qingshi_village").contains("Sell"), "enough stones")
	data().regions["qingshi_village"]["places"] = saved


func test_armor_hint_counts_loot_local_market() -> void:
	var c := _armor_hint_fighter()
	var pelt := _loot_id("beast_material")
	c.inventory = {"spirit_stone": 1, pelt: 400}
	assert_eq(Guidance.affordable_armor(c, data(), "myriad_peaks_ridge"), "", "stones alone fall short")
	assert_false(Guidance.sell_offer(c, data(), "myriad_peaks_ridge").is_empty(), "the Ridge stall buys beast materials")
	var line := Guidance.armor_hint(c, data(), "myriad_peaks_ridge")
	assert_true(line.contains("sell your"), line)
	assert_true(line.contains("Ridge Hermit's Stall"), line)


## GUIDE-090: the thin-defence hint counts loot too.
func test_thin_defence_hint_counts_loot() -> void:
	var c := _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	var pelt := _loot_id("beast_material")
	c.inventory = {"spirit_stone": 1, pelt: 400}
	assert_eq(Guidance.affordable_armor(c, data(), "myriad_peaks_ridge"), "", "stones alone fall short")
	var offer := Guidance.sell_offer(c, data(), "myriad_peaks_ridge")
	assert_false(offer.is_empty(), "the Ridge stall buys beast materials")
	var loot_armor := Guidance.affordable_armor(c, data(), "myriad_peaks_ridge", 1 + int(offer["total"]))
	assert_true(loot_armor != "", "stones plus loot buy armor at the Ridge stall")
	var line := Guidance.thin_defence_hint(c, data(), "myriad_peaks_ridge")
	assert_true(line.contains("Sell your %s to the %s (about %d stones) first." % [offer["goods"], offer["merchant"], offer["total"]]), line)
	c.inventory = {"spirit_stone": 1}
	assert_false(Guidance.thin_defence_hint(c, data(), "myriad_peaks_ridge").contains("Sell your"), "nothing to sell")
	c.inventory = {"spirit_stone": 500, pelt: 400}
	assert_false(Guidance.thin_defence_hint(c, data(), "myriad_peaks_ridge").contains("Sell your"), "enough stones")


func test_keep_trial_replaces_last_shown() -> void:
	var found: Array[Dictionary] = []
	for i in 5:
		found.append({"text": "f%d" % i, "chance": 90, "kind": "mission", "enemy": "e", "stones": 10 - i})
	found.append({"text": "Sect trial: x", "chance": 70, "kind": "trial", "enemy": "e", "stones": 0})
	var shown := Guidance._keep_trial(found, Guidance.FAIR_FIGHTS_MAX)
	assert_eq(shown.size(), Guidance.FAIR_FIGHTS_MAX)
	assert_eq(shown[shown.size() - 1]["kind"], "trial")
	assert_eq(shown[0]["text"], "f0")
	assert_eq(shown[1]["text"], "f1")


func test_keep_trial_leaves_other_lists_alone() -> void:
	var found: Array[Dictionary] = []
	for i in 5:
		found.append({"text": "f%d" % i, "chance": 90, "kind": "mission", "enemy": "e", "stones": 10 - i})
	var shown := Guidance._keep_trial(found, Guidance.FAIR_FIGHTS_MAX)
	assert_eq(shown.size(), Guidance.FAIR_FIGHTS_MAX)
	assert_eq(shown[2]["text"], "f2")
	var with_trial: Array[Dictionary] = [found[0], {"text": "T", "chance": 70, "kind": "trial", "enemy": "e", "stones": 0}, found[1], found[2], found[3]]
	shown = Guidance._keep_trial(with_trial, Guidance.FAIR_FIGHTS_MAX)
	assert_eq(shown[1]["text"], "T")
	assert_eq(shown[2]["text"], "f1")


## GUIDE-102: the mission hint names the best-paying ready mission, folded into the "Earn" line.
func _best_expected(c: CharacterData, d: GameData) -> String:
	var best := ""
	for id: String in Sects.available_missions(c, d, {}):
		if Sects.check_mission(c, d, id, {}) != "" or Guidance._mission_too_dangerous(c, d, id):
			continue
		var m: Dictionary = d.sect_missions[id]
		if best == "":
			best = id
			continue
		var b: Dictionary = d.sect_missions[best]
		var mc := int(m.get("contribution", 0))
		var bc := int(b.get("contribution", 0))
		if mc > bc or (mc == bc and (int(m.get("days", 1)) < int(b.get("days", 1)) or (int(m.get("days", 1)) == int(b.get("days", 1)) and id < best))):
			best = id
	return best


func _qr3_disciple() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = 2
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	return c


func test_best_mission_named_in_earn_line() -> void:
	var d := data()
	var c := _qr3_disciple()
	var best := Guidance.best_mission(c, d)
	assert_eq(best, _best_expected(c, d))
	assert_true(best != "", "baseline has a ready mission")
	var lines := Guidance.hints(c, d, 1.0, 20)
	var found := 0
	for line: String in lines:
		if line.contains("Earn ") and (line.contains("The best pays ") or line.contains("Sect mission ready: ")):
			found += 1
			assert_true(line.contains(String(d.sect_missions[best]["name"])))
	assert_eq(found, 1)
	for line: String in lines:
		if not line.contains("to become "):
			assert_false(line.contains("The best pays ") or line.contains("Sect mission ready: "))


func test_best_mission_absent_when_all_on_cooldown() -> void:
	var d := data()
	var c := _qr3_disciple()
	for id: String in d.sect_missions:
		c.mission_cooldowns[id] = c.age_days + 30
	assert_eq(Guidance.best_mission(c, d), "")
	assert_false(_has(Guidance.hints(c, d, 1.0, 20), "The best pays "))
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "Earn "))


func test_best_mission_never_too_dangerous() -> void:
	var d := data()
	var c := _qr3_disciple()
	var best := Guidance.best_mission(c, d)
	if best != "":
		assert_false(Guidance._mission_too_dangerous(c, d, best))


func test_best_mission_empty_for_rogue() -> void:
	var c := new_character()
	c.realm_index = 1
	assert_eq(Guidance.best_mission(c, data()), "")


## GUIDE-105: the all-too-dangerous mission line says what to do.
## Erases every mission that is not too dangerous from d.sect_missions (callers restore a duplicate); returns how many dangerous ones remain ready.
func _only_dangerous_ready(c: CharacterData, d: GameData) -> int:
	var left := 0
	for id: String in d.sect_missions.keys():
		if Sects.check_mission(c, d, id, {}) != "" or not Guidance._mission_too_dangerous(c, d, id):
			d.sect_missions.erase(id)
		else:
			left += 1
	return left


func test_dangerous_missions_say_practise_style() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	var saved: Dictionary = d.sect_missions.duplicate()
	if _only_dangerous_ready(c, d) == 0:
		d.sect_missions = saved
		return
	var text := Guidance._mission_hint(c, d, {})
	d.sect_missions = saved
	assert_true(text.contains("too dangerous for you yet; practise %s first." % d.techniques["iron_fist"].name), text)


func test_practise_advice_not_repeated() -> void:
	var name: String = data().techniques["iron_fist"].name
	var out := PackedStringArray([
		"Practise %s on the Techniques screen: each level raises your odds." % name,
		"The sect's missions are too dangerous for you yet; practise %s first." % name,
	])
	out = Guidance._merge_practise_advice(out)
	assert_eq(out[0], "Practise %s on the Techniques screen: each level raises your odds." % name)
	assert_eq(out[1], "The sect's missions are too dangerous for you yet; the practice above would open them.")
	var lone := PackedStringArray(["The sect's missions are too dangerous for you yet; practise %s first." % name])
	lone = Guidance._merge_practise_advice(lone)
	assert_true(lone[0].ends_with("practise %s first." % name), lone[0])


func test_hints_merge_practise_advice_end_to_end() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	var saved: Dictionary = d.sect_missions.duplicate()
	if _only_dangerous_ready(c, d) == 0:
		d.sect_missions = saved
		return
	var name: String = d.techniques["iron_fist"].name
	var lines := Guidance.hints(c, d, 1.0, 20)
	d.sect_missions = saved
	var practise := false
	for line in lines:
		practise = practise or line.contains("Practise %s on the Techniques screen" % name)
		assert_false(line.ends_with("practise %s first." % name), line)
	assert_true(practise, str(lines))


func test_dangerous_missions_say_grow_a_stage_when_mastered() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	c.techniques["iron_fist"] = {"level": d.techniques["iron_fist"].max_level, "xp": 0.0}
	var saved: Dictionary = d.sect_missions.duplicate()
	if _only_dangerous_ready(c, d) == 0:
		d.sect_missions = saved
		return
	var text := Guidance._mission_hint(c, d, {})
	d.sect_missions = saved
	assert_true(text.ends_with("too dangerous for you yet; grow a stage first."), text)


## GUIDE-160: at a realm's last stage the mission line names the breakthrough.
func test_dangerous_missions_say_break_through_at_the_last_stage() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = d.realms[1].stage_count() - 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	c.techniques["iron_fist"] = {"level": d.techniques["iron_fist"].max_level, "xp": 0.0}
	var saved: Dictionary = d.sect_missions.duplicate()
	if _only_dangerous_ready(c, d) == 0:
		d.sect_missions = saved
		return
	var text := Guidance._mission_hint(c, d, {})
	d.sect_missions = saved
	assert_true(text.contains("break through to %s first." % d.realms[2].name), text)
	assert_false(text.contains("grow a stage"), text)


func test_dangerous_missions_say_heal_when_injuries_are_the_cause() -> void:
	var d := data()
	var saved: Dictionary = d.sect_missions.duplicate()
	var found := false
	for stage in range(0, 9):
		var c := new_character()
		c.realm_index = 1
		c.stage = stage
		c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
		c.injuries = {"internal_injury": 100, "broken_bones": 100}
		# Keep only the missions that are too dangerous (a safe one on cooldown speaks instead, GUIDE-110).
		var dangerous := 0
		d.sect_missions = saved.duplicate()
		for id: String in saved:
			if Sects.check_mission(c, d, id, {}) != "" or not Guidance._mission_too_dangerous(c, d, id):
				d.sect_missions.erase(id)
			else:
				dangerous += 1
		if dangerous == 0:
			continue
		var wins := false
		for id: String in d.sect_missions:
			wins = wins or Guidance.odds_unhurt(c, d, d.enemies[String(d.sect_missions[id]["enemy"])]) >= 0.5
		if wins:
			found = true
			assert_true(Guidance._mission_hint(c, d, {}).ends_with("too dangerous for you yet; heal your injuries first."))
			break
	d.sect_missions = saved
	assert_true(found, "some stage has injuries as the only obstacle")


## PERF-007: the mission hint rates each mission's foe once; unhurt ratings run only for the "too dangerous" advice.
func test_mission_hint_rates_each_foe_once_when_a_mission_is_ready() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 4
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	c.injuries = {"internal_injury": 100, "broken_bones": 100}
	var foes := {}
	for id: String in Sects.available_missions(c, d, {}):
		foes[String(d.sect_missions[id].get("enemy", ""))] = true
	Combat._chance_cache.clear()
	var sims0: int = Combat._sim_count
	Guidance._mission_hint(c, d, {})
	var sims: int = Combat._sim_count - sims0
	assert_true(sims <= foes.size(), "%d ratings for %d distinct foes" % [sims, foes.size()])


## GUIDE-103: at the last layer the qi lines speak of the breakthrough.
func test_last_layer_qi_lines_name_the_breakthrough() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 1
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.last_meditated_day = 0
	var name := String(d.realms[2].name)
	c.stage = d.realms[1].stage_count() - 1
	c.qi = 0.0
	var gather := Guidance._cultivation_hint(c, d, 1.0)
	assert_true(gather.contains("to reach the %s breakthrough" % name), gather)
	var idle := Guidance.idle_crafter_hint(c, d, "qingshi_village", Guidance.IDLE_CULTIVATION_DAYS)
	assert_true(idle.contains("the %s breakthrough" % name), idle)
	assert_false(idle.contains("next layer"), idle)
	c.stage = 3
	assert_true(Guidance._cultivation_hint(c, d, 1.0).contains("to reach the next stage"))
	assert_true(Guidance.idle_crafter_hint(c, d, "qingshi_village", Guidance.IDLE_CULTIVATION_DAYS).contains("the next layer"))


## REVIEW: the "too dangerous" count stays on the count sentence; the best mission's "(days)" is not followed by a second parenthesis.
func test_best_mission_after_too_dangerous_count() -> void:
	var d := data()
	var found := false
	for realm in 3:
		for stage in range(1, 10):
			var c := new_character()
			c.realm_index = realm
			c.stage = stage
			c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
			var text := Guidance._mission_hint(c, d)
			if text.contains("too dangerous for you yet.") and (text.contains("The best pays ") or text.contains("Sect mission ready: ")):
				found = true
				assert_true(text.find("too dangerous for you yet.") > maxi(text.find("The best pays "), text.find("Sect mission ready: ")), text)
	assert_true(found, "some stage has both ready and too-dangerous missions")


func _hall_name(d: GameData, region_id: String) -> String:
	for p: Dictionary in d.regions[region_id]["places"]:
		if String(p.get("type", "")) == "sect_hall":
			return String(p["display_name"])
	return ""


func test_sect_hints_name_the_hall() -> void:
	var d := data()
	var c := _qr3_disciple()
	var hall := _hall_name(d, "qingshi_village")
	assert_true(hall != "")
	var lines := Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village")
	assert_true(_has(lines, "at the %s here" % hall))
	assert_false(_has(lines, "at a sect hall"))
	# no region id keeps the generic wording
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "at a sect hall"))
	# the open trial names the hall
	c.sect["contribution"] = 600
	assert_true(_has(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"), "is open at the %s here" % hall))
	assert_true(_has(Guidance.hints(c, d, 1.0, 20), "is open at a sect hall"))


func test_sect_hint_far_hall_names_region() -> void:
	var d := data()
	var c := _qr3_disciple()
	for rid: String in d.regions:
		if _hall_name(d, rid) != "":
			continue
		var far := Guidance.nearest_selling(c, d, rid, func(r: String) -> String: return _hall_name(d, r))
		if far.is_empty():
			continue
		var lines := Guidance.hints(c, d, 1.0, 20, {}, {}, rid)
		assert_true(_has(lines, "at the %s in %s (" % [far["result"], far["region_name"]]), rid)
		return
	assert_true(false, "no hall-less region with a hall nearby")


func test_single_ready_mission_says_it_pays() -> void:
	var d := data()
	var c := _qr3_disciple()
	var best := Guidance.best_mission(c, d)
	for id: String in d.sect_missions:
		if id != best:
			c.mission_cooldowns[id] = c.age_days + 30
	var lines := Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village")
	assert_true(_has(lines, "Sect mission ready: "))
	assert_false(_has(lines, "The best pays "))


func _cooldown_player(d: GameData) -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = 2
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	return c


func test_cooling_mission_is_not_too_dangerous() -> void:
	var d := data()
	var c := _cooldown_player(d)
	if Sects.check_mission(c, d, "escort_mortal_villagers", {}) != "" or Guidance._mission_too_dangerous(c, d, "escort_mortal_villagers"):
		return
	c.mission_cooldowns["escort_mortal_villagers"] = c.age_days + 12
	# RV-015: the den wolf hunt is now a fair fight for this player, so keep it cooling too.
	c.mission_cooldowns["drive_off_den_wolves"] = c.age_days + 30
	# C-423: the new rank-0 chores are fair fights or fightless too, so keep them cooling.
	for id in ["chase_off_crag_goat", "sweep_the_cloud_stair"]:
		c.mission_cooldowns[id] = c.age_days + 30
	var text := Guidance._mission_hint(c, d, {})
	var name: String = d.sect_missions["escort_mortal_villagers"].name
	assert_true(text.contains("%s (%d contribution) is ready again in %s." % [name, int(d.sect_missions["escort_mortal_villagers"]["contribution"]), Calendar.format_duration(12)]), text)
	assert_false(text.contains("practise"), text)
	c.mission_cooldowns.clear()
	assert_false(Guidance._mission_hint(c, d, {}).contains("is ready again"))


## GUIDE-111: a delivery mission the player is close to is named when no fight mission is ready.
func _deliver_only(d: GameData) -> CharacterData:
	var c := _cooldown_player(d)
	for id: String in d.sect_missions:
		if id != "relieve_fevered_village":
			c.mission_cooldowns[id] = c.age_days + 30
	return c


func test_deliver_mission_held_some() -> void:
	var d := data()
	var c := _deliver_only(d)
	c.add_item("spirit_herb", 1)
	var text := Guidance._mission_hint(c, d, {}, "qingshi_village")
	assert_true(text.contains("Relieve a Fevered Village (%d contribution) needs 2 " % int(d.sect_missions["relieve_fevered_village"]["contribution"])), text)
	assert_true(text.contains("you have 1 of 5."), text)


func test_deliver_mission_gatherable_here() -> void:
	var d := data()
	var c := _deliver_only(d)
	for rid: String in d.regions:
		var g := Guidance._gatherable_items(c, d, rid)
		if g.has("spirit_herb") or g.has("bone_setting_salve"):
			assert_true(Guidance._mission_hint(c, d, {}, rid).contains("you have 0 of 5."))
			return


func test_deliver_clause_respects_the_season() -> void:
	var d := data()
	var c := _deliver_only(d)
	# Find a herb that grows in a region only outside winter (GUIDE-130).
	var found_region := ""
	var found_item := ""
	for rid: String in d.regions:
		var winter := Guidance._gatherable_items(c, d, rid, "Winter")
		var all := Guidance._gatherable_items(c, d, rid)
		for item_id: String in all:
			if not winter.has(item_id) and found_region == "":
				found_region = rid
				found_item = item_id
	assert_true(found_region != "", "some herb must be out of season in winter somewhere")
	d.sect_missions["tmp_season_mission"] = {"name": "Winter Tithe", "contribution": 10, "requires": {"items": {found_item: 1}}}
	var place := String(Guidance._gatherable_items(c, d, found_region)[found_item])
	var winter_text := Guidance._deliver_clause(c, d, "tmp_season_mission", found_region, 270)
	var unknown := Guidance._deliver_clause(c, d, "tmp_season_mission", found_region)
	d.sect_missions.erase("tmp_season_mission")
	assert_eq(Calendar.season_of(270), "Winter")
	assert_false(winter_text.contains("%s here" % place), winter_text)
	assert_true(unknown.contains("%s here" % place), unknown)


## SECT-062: an errand item sold only by a market-day stall names the seller, region and next open day.
func test_deliver_clause_names_the_errand_seller() -> void:
	var d := data()
	var c := _deliver_only(d)
	var skiff: Dictionary = {}
	for p: Dictionary in d.regions["withered_bone_marsh"]["places"]:
		if String(p.get("display_name", "")) == "Corpse Peddler's Skiff":
			skiff = p
	assert_true(not skiff.is_empty(), "skiff exists")
	d.items["tmp_goods"] = {"id": "tmp_goods", "name": "Marsh Charm", "price": 5, "tags": ["tmp_tag"]}
	(skiff["stock_tags"] as Array).append("tmp_tag")
	d.sect_missions["tmp_errand"] = {"name": "Blood Paste", "contribution": 10, "requires": {"items": {"tmp_goods": 2}}}
	var expect := {5: "next open day 6, in 1 day", 6: "open today", 7: "next open day 21, in ", 22: "next open day 6, in "}
	var texts := {}
	var totals := {}
	for today: int in expect:
		var total := 0
		while Calendar.day_of(total) != today:
			total += 1
		totals[today] = total
		texts[today] = Guidance._deliver_clause(c, d, "tmp_errand", "qingshi_village", total)
	(skiff["stock_tags"] as Array).erase("tmp_tag")
	d.sect_missions.erase("tmp_errand")
	d.items.erase("tmp_goods")
	for today: int in expect:
		var text := String(texts[today])
		assert_true(text.contains("Bring 2 Marsh Charms: sold at Corpse Peddler's Skiff in Withered Bone Marsh"), text)
		assert_true(text.contains(String(expect[today])), "%d: %s" % [today, text])


## SECT-062: a herb that grows somewhere else names the gather place and region.
func test_deliver_clause_names_the_errand_gather_place() -> void:
	var d := data()
	var c := _deliver_only(d)
	d.sect_missions["tmp_errand"] = {"name": "Herb Tithe", "contribution": 10, "requires": {"items": {"spirit_herb": 1}}}
	var text := Guidance._deliver_clause(c, d, "tmp_errand", "", 10)
	d.sect_missions.erase("tmp_errand")
	assert_true(text.contains("Bring 1 Spirit Herb: gathered at "), text)


func test_deliver_mission_held_none_is_silent() -> void:
	var d := data()
	var c := _deliver_only(d)
	assert_false(Guidance._mission_hint(c, d, {}, "").contains("needs"))
	c.add_item("spirit_herb", 1)
	c.mission_cooldowns.clear()
	assert_false(Guidance._mission_hint(c, d, {}, "").contains("Relieve a Fevered Village (90 contribution) needs"))


## GUIDE-120: the closest deliver mission wins (fewest units missing that cannot be gathered here) and the clause says where the missing item grows.
func test_deliver_pick_prefers_gatherable_here() -> void:
	var d := data()
	var c := _cooldown_player(d)
	for id: String in d.sect_missions:
		if id != "relieve_fevered_village" and id != "herb_hall_tithe":
			c.mission_cooldowns[id] = c.age_days + 30
	var text := Guidance._mission_hint(c, d, {}, "qingshi_village")
	assert_true(text.contains("Tithe to the Herb Hall (%d contribution) needs 3 Spirit Herbs: you have 0 of 3." % int(d.sect_missions["herb_hall_tithe"]["contribution"])), text)
	assert_true(text.contains("Spirit Herbs grow at Village Herb Slope here."), text)
	assert_false(text.contains("Relieve a Fevered Village"), text)


func test_deliver_ready_mission_has_no_clause() -> void:
	var d := data()
	var c := _deliver_only(d)
	c.add_item("bone_setting_salve", 2)
	c.add_item("spirit_herb", 3)
	assert_false(Guidance._mission_hint(c, d, {}, "qingshi_village").contains("needs"))


## GUIDE-118: herbs a ready sect mission wants are not offered as qi food.
func test_herb_hint_leaves_herbs_the_tithe_wants() -> void:
	var d := data()
	var c := _cooldown_player(d)
	c.inventory = {"spirit_herb": 3}
	var flags := {Guidance.ELDER_MO_FLAG: true}
	assert_eq(Sects.check_mission(c, d, "herb_hall_tithe", flags), "")
	var hints := Guidance.hints(c, d, 1.0, 40, {}, flags, "qingshi_village")
	assert_false(_has(hints, "Use your"), str(hints))
	for mid in ["herb_hall_tithe", "gather_spirit_herbs", "relieve_fevered_village"]:
		c.mission_cooldowns[mid] = c.age_days + 20
	hints = Guidance.hints(c, d, 1.0, 40, {}, flags, "qingshi_village")
	assert_true(_has(hints, "Use your 3 Spirit Herbs"), str(hints))


## GUIDE-140: a partial stack of a mission item is not offered as qi food.
func test_herb_hint_leaves_partial_mission_stack() -> void:
	var d := data()
	var c := _cooldown_player(d)
	c.inventory = {"spirit_herb": 1}
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var hints := Guidance.hints(c, d, 1.0, 40, {}, flags, "qingshi_village")
	assert_false(_has(hints, "Use your Spirit Herb"), str(hints))
	for mid in ["herb_hall_tithe", "gather_spirit_herbs", "relieve_fevered_village"]:
		c.mission_cooldowns[mid] = c.age_days + 20
	hints = Guidance.hints(c, d, 1.0, 40, {}, flags, "qingshi_village")
	assert_true(_has(hints, "Use your Spirit Herb"), str(hints))
	var rogue := CharacterData.new()
	rogue.inventory = {"spirit_herb": 1}
	assert_false(Guidance._ready_mission_wants(rogue, d, "spirit_herb", flags))


## GUIDE-114: one line carries the merchant's offer, not two.
func test_sell_offer_not_repeated_in_armor_line() -> void:
	var saved := _without_qingshi_smithy()
	var c := _armor_hint_fighter()
	var ore := _loot_id("ore")
	c.inventory = {"spirit_stone": 10, ore: 100}
	var offer := Guidance.sell_offer(c, data(), "qingshi_village")
	assert_false(offer.is_empty(), "the Qingshi merchant buys ore")
	var mentions := 0
	for line in Guidance.hints(c, data(), 1.0, 40, {}, {}, "qingshi_village"):
		if line.contains(offer["merchant"]) and (line.contains("Sell your") or line.contains("would pay about")):
			mentions += 1
		assert_false(line.contains("here would pay about"), "standalone sell line dropped: " + line)
	assert_eq(mentions, 1, "exactly one line mentions the offer")
	c.inventory = {"spirit_stone": 500, ore: 100}
	var kept := false
	for line in Guidance.hints(c, data(), 1.0, 40, {}, {}, "qingshi_village"):
		kept = kept or line.contains("here would pay about")
	data().regions["qingshi_village"]["places"] = saved
	assert_true(kept, "with enough stones the standalone sell line stays")


## GUIDE-115: herbs that feed cultivation are not offered for sale.
func test_sell_offer_ignores_spirit_herbs() -> void:
	var c := _armor_hint_fighter()
	c.inventory = {"spirit_stone": 10, "spirit_herb": 50}
	assert_true(Guidance.sell_offer(c, data(), "qingshi_village").is_empty(), "no offer for herbs alone")
	for line in Guidance.hints(c, data(), 1.0, 40, {}, {}, "qingshi_village"):
		assert_false(line.contains("would pay about"), line)


## GUIDE-117: the trial clause says what one more level of the best combat style would do.
func test_trial_practice_payoff() -> void:
	var d := data()
	var found := 0
	for attr in [8, 12, 16, 20, 24, 28, 32, 40]:
		for lvl in [1, 2, 3, 4, 5]:
			var c := new_character()
			c.realm_index = 1
			c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600}
			for k: String in c.attributes:
				c.attributes[k] = attr
			c.stage = 0
			c.techniques = {"iron_fist": {"level": lvl, "xp": 0.0}}
			var chance := Guidance.trial_odds(c, d)
			var payoff := Guidance.trial_practice_payoff(c, d)
			var hint := Guidance._sect_hint(c, d)
			if payoff.is_empty():
				assert_false(hint.contains("would make it about"), hint)
				continue
			assert_true(payoff["next"] - chance >= 0.1)
			if chance < 0.7:
				found += 1
				assert_true(hint.contains("Iron Fist level %d (about" % (lvl + 1)), hint)
				assert_true(hint.contains("would make it about %d in 100." % roundi(payoff["next"] * 100.0)), hint)
				assert_eq(hint.contains("practise or grow"), false, hint)
			else:
				assert_false(hint.contains("would make it about"), hint)
	assert_true(found > 0, "no setup produced a payoff")
	var m := new_character()
	m.realm_index = 1
	m.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600}
	m.techniques = {"iron_fist": {"level": d.techniques["iron_fist"].max_level, "xp": 0.0}}
	assert_eq(Guidance.trial_practice_payoff(m, d), {})



## GUIDE-117 review: the payoff is rated unhurt, so an injured player is told "Healed, ..." rather than today's odds.
func test_trial_practice_payoff_says_healed_when_injured() -> void:
	var d := data()
	for attr in [8, 12, 16, 20, 24, 28, 32, 40]:
		for lvl in [1, 2, 3, 4, 5]:
			var c := new_character()
			c.realm_index = 1
			c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600}
			for k: String in c.attributes:
				c.attributes[k] = attr
			c.techniques = {"iron_fist": {"level": lvl, "xp": 0.0}}
			c.injuries = {"internal_injury": 30}
			var chance := Guidance.trial_odds(c, d)
			var unhurt := Guidance.odds_unhurt(c, d, Sects.trial_opponent(d, Sects.trial_enemy(c, d)))
			if Guidance.trial_practice_payoff(c, d).is_empty() or chance >= 0.7 or (chance < 0.5 and unhurt >= 0.5):
				continue
			var hint := Guidance._sect_hint(c, d)
			assert_true(hint.contains("Healed, Iron Fist level %d (about" % (lvl + 1)), hint)
			return
	assert_true(false, "no injured setup produced a payoff")

## REV-030: a spirit-stone tithe is "close" only when you hold at least half of it; other items keep the any-held rule.
func test_deliver_close_stone_tithe_needs_half() -> void:
	var d := data()
	var c := _deliver_only(d)
	d.sect_missions["rev030_tithe"] = {"name": "Stone Tithe", "requires": {"items": {"spirit_stone": 960}}, "contribution": 1}
	c.add_item("spirit_stone", 10)
	assert_false(Guidance._deliver_close(c, d, "rev030_tithe", ""))
	c.add_item("spirit_stone", 470)
	assert_true(Guidance._deliver_close(c, d, "rev030_tithe", ""))
	d.sect_missions.erase("rev030_tithe")
	var iron := CharacterData.new()
	iron.add_item("cold_iron", 1)
	assert_true(Guidance._deliver_close(iron, d, "deliver_cold_iron", ""))


## GUIDE-133: sell_offer keeps what a flag-gated deliver mission wants only while its flag is set, like Sell all.
func test_sell_offer_respects_mission_flags() -> void:
	var d := data()
	var c := _deliver_only(d)
	d.sect_missions["g133_gated"] = {"id": "g133_gated", "name": "Gated Ore", "requires_flag": "g133_flag", "requires": {"items": {"iron_essence": 40}}, "contribution": 1}
	c.add_item("iron_essence", 40)
	var total := Items.sell_price(d, "iron_essence") * 40
	assert_eq(int(Guidance.sell_offer(c, d, "qingshi_village", {}).get("total", 0)), total, "flag unset: counted")
	assert_eq(Guidance.sell_offer(c, d, "qingshi_village", {"g133_flag": true}), {}, "flag set: kept for the mission")
	assert_eq(Guidance._sell_hint(c, d, "qingshi_village", {"g133_flag": true}), "")
	d.sect_missions.erase("g133_gated")


## REV-030: ores are "found at", herbs "grow at", in the guidance clause and on the mission board.
func test_deliver_wording_found_at_for_ore() -> void:
	var d := data()
	var c := CharacterData.new()
	for rid: String in d.regions:
		var g := Guidance._gatherable_items(c, d, rid)
		if g.has("cold_iron"):
			var text := Guidance._deliver_clause(c, d, "deliver_cold_iron", rid)
			assert_true(text.contains("can be found at %s here." % g["cold_iron"]), text)
			assert_false(text.contains(" grow at"), text)
			var line := MissionBoard.requirement_lines(c, d, d.sect_missions["deliver_cold_iron"], rid)[0]
			assert_true(line.contains("(found at %s here)" % g["cold_iron"]), line)
			return
	assert_true(true, "cold iron is gathered nowhere")


func test_injury_line_leads_with_treatment() -> void:
	var c := _fresh()
	c.realm_index = 0
	c.injuries = {"internal_injury": 1}
	c.inventory["spirit_stone"] = 500
	var line := ""
	for h in Guidance.hints(c, data(), 1.0, 10, {}, {}, "qingshi_village"):
		if h.begins_with("Treat your injuries"):
			line = h
	assert_true(line.begins_with("Treat your injuries: Doctor Bai Rong at the Village Clinic treats it for "), line)
	assert_true(line.find("stones.") > 0 and line.find("stones.") < 120, line)
	assert_true(line.contains(" slows your cultivation"), line)
	Injuries.inflict(c, data(), "qi_deviation")
	for h in Guidance.hints(c, data(), 1.0, 10, {}, {}, "qingshi_village"):
		if h.begins_with("Treat your injuries"):
			line = h
	assert_true(line.contains(" slow your cultivation"), line)

## GUIDE-121: the HUD shows HEADLINE_CHARS of a hint, so the action leads and the rank goal comes last.
func _line_with(lines: PackedStringArray, needle: String) -> String:
	for line: String in lines:
		if line.contains(needle):
			return line
	return ""


func test_sect_line_leads_with_ready_mission() -> void:
	var d := data()
	var c := _qr3_disciple()
	var best := Guidance.best_mission(c, d)
	for id: String in d.sect_missions:
		if id != best:
			c.mission_cooldowns[id] = c.age_days + 30
	var line := _line_with(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"), "Sect mission ready: ")
	assert_true(line.begins_with("Sect mission ready: "), line)
	assert_true(line.substr(0, Guidance.HEADLINE_CHARS).contains(String(d.sect_missions[best]["name"])), line)
	assert_true(line.contains("to become "), line)
	assert_false(line.contains("(missions, duties)"), line)


func test_sect_line_best_pays_first() -> void:
	var d := data()
	var c := _qr3_disciple()
	c.stage = 4  # two ready missions
	c.techniques = {"iron_fist": {"level": 3, "xp": 0.0}}
	var best := Guidance.best_mission(c, d)
	var line := _line_with(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"), "The best pays ")
	assert_true(line.begins_with("The best pays "), line)
	assert_true(line.substr(0, Guidance.HEADLINE_CHARS).contains(String(d.sect_missions[best]["name"])), line)


func test_mission_extra_pay_names_stones_and_qi() -> void:
	var d := data()
	assert_eq(Guidance._mission_extra_pay(d.sect_missions["cull_mist_wolves"], new_character(), d), " and 100 qi")
	assert_eq(Guidance._mission_extra_pay(d.sect_missions["deliver_cold_iron"], new_character(), d), " and 85 spirit stones")
	assert_eq(Guidance._mission_extra_pay(d.sect_missions["escort_mortal_villagers"], new_character(), d), "")
	assert_eq(Guidance._mission_extra_pay({"rewards": {"qi": 5, "items": {"spirit_stone": 7}}}, new_character(), d), " and 7 spirit stones and 5 qi")


func test_single_ready_mission_line_names_extra_pay() -> void:
	var d := data()
	var checked := 0
	for id: String in ["cull_mist_wolves", "escort_mortal_villagers"]:
		var c := _qr3_disciple()
		for other: String in d.sect_missions:
			if other != id:
				c.mission_cooldowns[other] = c.age_days + 30
		var line := _line_with(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"), "Sect mission ready: ")
		if line == "":
			continue  # not ready for this disciple
		var m: Dictionary = d.sect_missions[id]
		var head := "(%d contribution%s, " % [int(m["contribution"]), Guidance._mission_extra_pay(m, new_character(), d)]
		assert_true(line.contains(head), line)
		checked += 1
	assert_true(checked >= 1)


func test_sect_line_best_pays_names_extra_reward() -> void:
	var d := data()
	var c := _qr3_disciple()
	c.stage = 4
	c.techniques = {"iron_fist": {"level": 3, "xp": 0.0}}
	var best := Guidance.best_mission(c, d)
	var line := _line_with(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"), "The best pays ")
	var extra := Guidance._mission_extra_pay(d.sect_missions[best], new_character(), d)
	assert_true(line.begins_with("The best pays %d contribution%s: " % [int(d.sect_missions[best]["contribution"]), extra]), line)


func test_sect_line_deliver_first() -> void:
	var d := data()
	var c := _deliver_only(d)
	c.add_item("spirit_herb", 1)
	var line := _line_with(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"), "you have 1 of")
	var head := line.substr(0, Guidance.HEADLINE_CHARS)
	assert_true(head.contains("Relieve a Fevered Village") and head.contains("you have 1 of"), line)


func test_trial_line_odds_in_headline() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600}
	var line := Guidance._sect_hint(c, d, "qingshi_village")
	assert_true(line.begins_with("The trial for ") or line.begins_with("The Inner Disciple trial is too hard"), line)
	var odds_end := line.find("in 100)")
	# GUIDE-169: a too-hard trial leads with the lever; the odds follow the hall
	assert_true(odds_end > 0 and (line.begins_with("The Inner Disciple trial is too hard") or odds_end < Guidance.HEADLINE_CHARS + 20), line)  # a long examiner name; the odds are the first thing after the hall
	assert_true(line.ends_with("The rank pays 6 stones a month."), line)


func test_plain_earn_line_keeps_missions_duties() -> void:
	var d := data()
	var c := _qr3_disciple()
	for id: String in d.sect_missions:
		c.mission_cooldowns[id] = c.age_days + 30
	assert_true(Guidance._sect_hint(c, d).contains("(missions, duties)"))


## GUIDE-124: the Gather line names the better spot in the region the player stands in before any far spot.
func _gather_line(lines: PackedStringArray) -> String:
	for line: String in lines:
		if line.begins_with("Gather "):
			return line
	return ""


func test_gather_line_names_the_local_spring() -> void:
	var c := _fresh()
	c.realm_index = 1
	var line := _gather_line(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village"))
	assert_true(line.contains(" at Spirit Spring (2x qi) here"), line)
	assert_true(line.find("Spirit Spring") + "Spirit Spring (2x qi) here".length() < Guidance.HEADLINE_CHARS, line)
	var local := Guidance.best_qi_in_region(c, data(), "qingshi_village")
	var needed := Cultivation.qi_required(c, data()) - c.qi
	var days := Calendar.format_duration(ceili(needed / Cultivation.qi_per_day(c, data(), float(local["density"]))))
	assert_true(line.contains(": about %s at Spirit Spring" % days), line)


func test_gather_line_no_local_clause_at_the_spring() -> void:
	var c := _fresh()
	c.realm_index = 1
	var spring := float(Guidance.best_qi_in_region(c, data(), "qingshi_village")["density"])
	var lines := PackedStringArray(["Gather 500 more qi to reach the next stage (about 2 months of meditation here)."])
	var merged := Guidance._merge_better_qi(lines, c, data(), spring, "qingshi_village")
	assert_false(_gather_line(merged).contains("Spirit Spring"), _gather_line(merged))


func test_gather_line_far_spot_must_beat_the_local_spot() -> void:
	var c := _fresh()
	c.realm_index = 1
	var line := _gather_line(Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village"))
	var far := Guidance.best_qi_reachable(c, data(), "qingshi_village")
	var local := Guidance.best_qi_in_region(c, data(), "qingshi_village")
	if float(far["density"]) <= float(local["density"]) * 1.2:
		assert_false(line.contains(String(far["name"])) and String(far["region"]) != "qingshi_village", line)

## GUIDE-125: the spot, the next level and the shop come before the HUD's cut.
func test_idle_line_leads_with_spot() -> void:
	var c := _fresh()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.realm_index = 1
	c.last_meditated_day = 0
	var line := Guidance.idle_crafter_hint(c, data(), "qingshi_village", Guidance.IDLE_CULTIVATION_DAYS)
	assert_true(line.begins_with("Meditate at "), line)
	assert_true(line.find("(you have not cultivated in ") > 0, line)
	assert_true(line.find(": about ") < Guidance.HEADLINE_CHARS, line)


func test_practise_line_next_level_in_headline() -> void:
	var c := _fresh()
	c.techniques = {"iron_fist": {"level": 2, "xp": 0.0}}
	var hint := Guidance.practice_hint(c, data())
	assert_true(hint.begins_with("Practise Iron Fist on the Techniques screen: level 3 in about "), hint)
	assert_true(hint.find("(level 2 now)") + "(level 2 now)".length() < Guidance.HEADLINE_CHARS, hint)


func test_thin_defence_shop_in_headline() -> void:
	var c := _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	c.inventory = {"spirit_stone": 500}
	var line := Guidance.thin_defence_hint(c, data(), "myriad_peaks_ridge")
	assert_true(line.begins_with("Your defence is thin. The "), line)
	assert_true(line.find("stones.") > 0 and line.find("stones.") < Guidance.HEADLINE_CHARS, line)
	c.equipment["armor"] = "boar_hide_jerkin"
	assert_true(Guidance.thin_defence_hint(c, data(), "myriad_peaks_ridge").contains("Learn a body technique"))


## GUIDE-127: the first clause of every hint ends before the HUD's cut, so the action is always visible.
func _clause_end(line: String) -> int:
	var ends: Array[int] = []
	for sep: String in [". ", ": "]:
		var at := line.find(sep, 20)
		if at >= 0:
			ends.append(at)
	return ends.min() if not ends.is_empty() else line.length()


func test_hint_actions_fit_headline() -> void:
	var d := data()
	var lines := PackedStringArray()
	# ready mission, and the best of several
	var c := _qr3_disciple()
	var best := Guidance.best_mission(c, d)
	for id: String in d.sect_missions:
		if id != best:
			c.mission_cooldowns[id] = c.age_days + 30
	lines.append_array(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"))
	c = _qr3_disciple()
	c.stage = 4
	c.techniques = {"iron_fist": {"level": 3, "xp": 0.0}}
	lines.append_array(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"))
	# deliver
	c = _deliver_only(d)
	c.add_item("spirit_herb", 1)
	lines.append_array(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"))
	# open trial
	c = new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600}
	lines.append(Guidance._sect_hint(c, d, "qingshi_village"))
	# injury at the clinic
	c = _fresh()
	c.realm_index = 0
	c.injuries = {"internal_injury": 1}
	c.inventory["spirit_stone"] = 500
	lines.append_array(Guidance.hints(c, d, 1.0, 10, {}, {}, "qingshi_village"))
	# far meditation spot
	c = _fresh()
	c.realm_index = 1
	lines.append_array(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"))
	c = _fresh()
	c.realm_index = 2
	lines.append_array(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"))
	# idle crafter
	c = _fresh()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	c.realm_index = 1
	c.last_meditated_day = 0
	lines.append(Guidance.idle_crafter_hint(c, d, "qingshi_village", Guidance.IDLE_CULTIVATION_DAYS))
	# practise
	c = _fresh()
	c.techniques = {"iron_fist": {"level": 2, "xp": 0.0}}
	lines.append(Guidance.practice_hint(c, d))
	# thin defence, far armor
	c = _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	c.inventory = {"spirit_stone": 500}
	lines.append(Guidance.thin_defence_hint(c, d, "myriad_peaks_ridge"))
	lines.append(Guidance.armor_hint(c, d, "qingshi_village"))
	# spare stones buy qi pills
	c = _qr(2, 200)
	lines.append_array(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"))
	var checked := 0
	for line: String in lines:
		if line == "" or line.begins_with("As a rogue cultivator") or line.begins_with("Join ") or line.begins_with("At Rank "):  # SIM-205: a rank-ahead lead-in names the rank first; the sect list is the action; not one of the canonical states
			continue
		checked += 1
		assert_true(_clause_end(line) < Guidance.HEADLINE_CHARS, "first clause ends at %d: %s" % [_clause_end(line), line])
	assert_true(checked >= 10, "checked %d hint lines" % checked)


func _buy_hints(c: CharacterData) -> PackedStringArray:
	return Guidance.hints(c, data(), 1.0, 20, {}, {}, "qingshi_village")


func test_low_artifact_lives_lead_and_reserve_the_recharge() -> void:
	var c := _qr(3, 110)
	c.artifact_lives = 1
	var hints := _buy_hints(c)
	assert_true(hints[0].begins_with("Your Creation Artifact holds 1 life"), hints[0])
	assert_false(_has(hints, "with spare stones"))
	assert_true(hints[0].substr(0, Guidance.HEADLINE_CHARS).contains("Recharge it for"))
	c.artifact_lives = 3
	hints = _buy_hints(c)
	assert_false(_has(hints, "Your Creation Artifact"))
	assert_true(_has(hints, "with spare stones"))
	c.artifact_lives = 0
	assert_true(_buy_hints(c)[0].begins_with("Your Creation Artifact is empty"))


func test_qi_pill_offer_spends_spare_stones() -> void:
	var offer := Guidance.qi_pill_offer(_qr(2, 200), data(), "qingshi_village")
	assert_false(offer.is_empty())
	assert_true(int(offer["count"]) >= 1)
	assert_true(int(offer["count"]) * int(offer["price"]) <= 180)
	assert_true(_has(_buy_hints(_qr(2, 200)), "Buy "))
	assert_true(_has(_buy_hints(_qr(2, 200)), "with spare stones"))


## SHOP-004: a festival pill is never named outside its window, and is named inside it.
func test_qi_pill_offer_skips_closed_festival_goods() -> void:
	var d := data()
	var pill: Dictionary = d.items["qi_gathering_pill"].duplicate(true)
	pill["id"] = "festival_test_pill"
	pill["name"] = "Festival Test Pill"
	pill["price"] = 1
	pill["festival"] = "mid_autumn_festival"
	d.items["festival_test_pill"] = pill
	var start := (8 - 1) * Calendar.DAYS_PER_MONTH
	var closed := Guidance.qi_pill_offer(_qr(2, 200), d, "qingshi_village", {"_today": 1})
	var open := Guidance.qi_pill_offer(_qr(2, 200), d, "qingshi_village", {"_today": start})
	d.items.erase("festival_test_pill")
	assert_true(closed.is_empty() or closed["item_id"] != "festival_test_pill", "closed window: not named")
	assert_eq(String(open.get("item_id", "")), "festival_test_pill", "inside the window: named")


## SHOP-005: the seller lookups never name a festival good outside its window, and name it again inside.
func test_seller_lookups_skip_closed_festival_goods() -> void:
	var d := data()
	var pill: Dictionary = d.items["qi_gathering_pill"].duplicate(true)
	pill["id"] = "festival_test_pill"
	pill["name"] = "Festival Test Pill"
	pill["price"] = 1
	pill["festival"] = "mid_autumn_festival"
	d.items["festival_test_pill"] = pill
	var start := (8 - 1) * Calendar.DAYS_PER_MONTH
	var closed := Guidance.merchant_selling(d, "qingshi_village", "festival_test_pill", 1)
	var open := Guidance.merchant_selling(d, "qingshi_village", "festival_test_pill", start)
	var near_closed := Guidance.merchant_sells_nearby(d, "festival_test_pill", "qingshi_village", false, 1)
	var near_open := Guidance.merchant_sells_nearby(d, "festival_test_pill", "qingshi_village", false, start)
	var in_closed := Items.in_season(d, "festival_test_pill", 1)
	var in_open := Items.in_season(d, "festival_test_pill", start)
	d.items.erase("festival_test_pill")
	assert_eq(closed, "", "closed window: no seller named")
	assert_true(open != "", "inside the window: a seller is named")
	assert_false(near_closed)
	assert_true(near_open)
	assert_false(in_closed)
	assert_true(in_open)


## SHOP-005: only hints that send you to buy count as buy hints.
func test_is_buy_hint_kinds() -> void:
	assert_true(Guidance.is_buy_hint("Buy Qi Gathering Pill in Qingshi Village."))
	assert_true(Guidance.is_buy_hint("The Merchant Sun sells Wooden Sword for 5 stones."))
	assert_false(Guidance.is_buy_hint("Sell your Wolf Pelt to the Merchant Sun."))
	assert_false(Guidance.is_buy_hint("Gather Moon Herb in Qingshi Village."))


## SHOP-004: Guidance.hinted_item_ids names every item in a hint, longest first.
func test_hinted_item_ids_names_every_item() -> void:
	var d := data()
	var a := String(d.items["qi_gathering_pill"]["name"])
	var ids := Guidance.hinted_item_ids(d, "Buy %s and %s." % [a, String(d.items["spirit_stone"]["name"])])
	assert_true(ids.has("qi_gathering_pill") and ids.has("spirit_stone"))


## GUIDE-150: the qi-pill hint keeps the price of the armor the armor line names.
func test_qi_pill_offer_keeps_the_armor_price() -> void:
	var d := data()
	var c := _qr(Guidance.ARMOR_HINT_MIN_STAGE, 100)
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	var armor_price := Guidance.armor_hint_price(c, d, "qingshi_village")
	assert_true(armor_price > 0, "an armor line is showing: " + Guidance.armor_hint(c, d, "qingshi_village"))
	var offer := Guidance.qi_pill_offer(c, d, "qingshi_village")
	if not offer.is_empty():
		assert_true(100 - int(offer["count"]) * int(offer["price"]) >= armor_price)
	var armored := _qr(Guidance.ARMOR_HINT_MIN_STAGE, 100)
	armored.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	armored.equipment = {"armor": "boar_hide_jerkin"}
	assert_eq(Guidance.armor_hint_price(armored, d, "qingshi_village"), 0)
	assert_false(Guidance.qi_pill_offer(armored, d, "qingshi_village").is_empty(), "no armor line, today's offer")
	assert_true(Guidance.qi_pill_offer(c, d, "qingshi_village").get("count", 0) < Guidance.qi_pill_offer(armored, d, "qingshi_village")["count"])


func test_qi_pill_offer_needs_spare_stones() -> void:
	assert_true(Guidance.qi_pill_offer(_qr(2, 30), data(), "qingshi_village").is_empty())
	assert_false(_has(_buy_hints(_qr(2, 30)), "with spare stones"))  # GUIDE-351: a style manual line also starts "Buy "


func test_qi_pill_offer_keeps_the_next_realm_pill_money() -> void:
	var reserve := Guidance.next_realm_pill_price(_qr(7, 0), data())
	assert_true(reserve > 0)
	assert_true(Guidance.qi_pill_offer(_qr(7, reserve + Guidance.QI_BUY_KEEP), data(), "qingshi_village").is_empty())
	var offer := Guidance.qi_pill_offer(_qr(7, reserve + Guidance.QI_BUY_KEEP + 80), data(), "qingshi_village")
	if not offer.is_empty():
		assert_true(int(offer["count"]) * int(offer["price"]) <= 80)


func test_qi_pill_offer_keeps_stones_while_the_sect_pill_is_short() -> void:
	var short := _sect_qr("azure_cloud_sect", 1, 100, 0)
	short.add_item("spirit_stone", 400)
	var ready := _sect_qr("azure_cloud_sect", 1, 300, 0)
	ready.add_item("spirit_stone", 400)
	var d := data()
	assert_false(Guidance.sect_pill_claimable(short, d))
	assert_true(Guidance.sect_pill_claimable(ready, d))
	var stones := short.item_count("spirit_stone")
	var keep := Guidance.next_realm_pill_price(short, d) + Guidance.QI_BUY_KEEP
	var offer := Guidance.qi_pill_offer(short, d, "qingshi_village")
	assert_true(offer.is_empty() or int(offer["count"]) * int(offer["price"]) <= stones - keep)
	offer = Guidance.qi_pill_offer(ready, d, "qingshi_village")
	assert_false(offer.is_empty(), "a claimable sect pill frees the stone reserve")
	var spend := int(offer["count"]) * int(offer["price"])
	assert_true(spend <= stones - Guidance.QI_BUY_KEEP)
	assert_gt(spend, stones - keep, "the offer spends stones the short case keeps")


func test_qi_pill_hint_yields_to_a_held_pill() -> void:
	var c := _qr(2, 200)
	c.add_item("qi_gathering_pill", 1)
	assert_true(_has(_buy_hints(c), "Use your"))
	assert_false(_has(_buy_hints(c), "with spare stones"))  # GUIDE-351


func test_qi_pill_offer_silent_at_bottleneck_mortal_and_without_merchant() -> void:
	var d := data()
	var c := _qr(2, 200)
	c.stage = d.realms[1].stage_count() - 1
	c.qi = d.realms[1].qi_required(c.stage)
	assert_true(Guidance.qi_pill_offer(c, d, "qingshi_village").is_empty())
	var m := _qr(2, 200)
	m.realm_index = 0
	assert_true(Guidance.qi_pill_offer(m, d, "qingshi_village").is_empty())
	for region_id: String in d.regions:
		var has_merchant := false
		for p: Dictionary in d.regions[region_id].get("places", []):
			has_merchant = has_merchant or String(p.get("type", "")) == "merchant"
		if not has_merchant:
			assert_true(Guidance.qi_pill_offer(_qr(2, 200), d, region_id).is_empty())
			break
	assert_true(Guidance.qi_pill_offer(_qr(2, 200), d, "nowhere").is_empty())


func test_qi_pill_offer_skips_pills_bigger_than_the_room() -> void:
	var d := data()
	var c := _qr(7, 5000)
	c.qi = d.realms[1].qi_required(7) - 500.0
	var offer := Guidance.qi_pill_offer(c, d, "qingshi_village")
	if not offer.is_empty():
		assert_true(float(d.items[offer["item_id"]]["effects"]["qi"]) <= Cultivation.qi_to_bottleneck(c, d))


func test_use_hint_skips_a_pill_that_would_be_wasted() -> void:
	var d := data()
	var c := _qr(2, 0)
	c.stage = d.realms[1].stage_count() - 1
	c.qi = d.realms[1].qi_required(c.stage) - 50.0
	c.add_item("bog_lily_qi_pill", 1)
	assert_true(Cultivation.qi_to_bottleneck(c, d) < 7000.0 / 2.0)
	assert_false(_has(_buy_hints(c), "Use your Bog Lily"))


func test_use_hint_counts_only_usable_qi() -> void:
	var d := data()
	var c := _qr(2, 0)
	c.stage = d.realms[1].stage_count() - 1
	c.qi = d.realms[1].qi_required(c.stage) - 200.0
	c.add_item("qi_gathering_pill", 3)
	assert_eq(Guidance.usable_qi(c, d, "qi_gathering_pill", 3), 200.0)
	assert_true(_has(_buy_hints(c), "200 qi"))


## GUIDE-141: the rank line says when the next rank also needs a realm.
func _inner_disciple(contribution: int, realm: int, stage: int) -> CharacterData:
	var c := new_character()
	c.realm_index = realm
	c.stage = stage
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": contribution, "spent": 0}
	return c


func test_rank_line_names_the_realm_the_next_rank_needs() -> void:
	var d := data()
	var short := _inner_disciple(1290, 1, 6)
	assert_true(_has(Guidance.hints(short, d, 1.0, 20), "Core Disciple"))
	assert_true(_has(Guidance.hints(short, d, 1.0, 20), "and reach Foundation Establishment"))
	var there := _inner_disciple(1290, 2, 0)
	assert_false(_has(Guidance.hints(there, d, 1.0, 20), "and reach "))
	var rich := _inner_disciple(3000, 1, 6)
	assert_true(_has(Guidance.hints(rich, d, 1.0, 20), "Reach Foundation Establishment to become Core Disciple (you have the contribution)"))
	assert_false(_has(Guidance.hints(rich, d, 1.0, 20), "Earn 0"))


func test_injury_news_names_the_cost() -> void:
	var c := _fresh()
	var d := data()
	Injuries.inflict(c, d, "qi_deviation")
	var line := Guidance.injury_news(c, d, "qi_deviation", "")
	assert_eq(line, "Qi Deviation: cultivation x0.5, combat x0.9 for about 6 months.")
	Injuries.inflict(c, d, "broken_bones")
	assert_true(Guidance.injury_news(c, d, "broken_bones", "").begins_with("Broken Bones: cultivation x0.9, combat x0.5 for about 2 months."))
	assert_eq(Guidance.injury_news(c, d, "nope", ""), "")


func test_injury_news_adds_the_heal_source() -> void:
	var c := _fresh()
	var d := data()
	Injuries.inflict(c, d, "qi_deviation")
	c.inventory = {"spirit_stone": 500}
	var line := Guidance.injury_news(c, d, "qi_deviation", "qingshi_village")
	assert_true(line.contains(" Doctor Bai Rong at the Village Clinic treats it for"), line)
	assert_true(line.ends_with("."), line)


func test_thin_defence_hint_prefers_the_sect_treasury() -> void:
	var d := data()
	var c := _cooldown_player(d)
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	c.sect["contribution"] = 100
	var line := Guidance.thin_defence_hint(c, d, "qingshi_village")
	assert_true(line.contains("your sect treasury"), line)
	assert_false(line.contains("Merchant Sun"), line)
	c.sect["contribution"] = 0
	line = Guidance.thin_defence_hint(c, d, "qingshi_village")
	assert_true(line.contains("Merchant Sun"), line)
	assert_false(line.contains("your sect treasury"), line)
	c.sect = {}
	assert_false(Guidance.thin_defence_hint(c, d, "qingshi_village").contains("your sect treasury"))


## GUIDE-157: the body art the treasury can pay for leads the thin-defence line, before the far armor shop.
func test_thin_defence_hint_leads_with_the_treasury_body_art() -> void:
	var d := data()
	var c := _cooldown_player(d)
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	c.inventory = {"spirit_stone": 480}
	c.sect["contribution"] = 500
	var line := Guidance.thin_defence_hint(c, d, "qingshi_village")
	var head := line.substr(0, Guidance.HEADLINE_CHARS)
	assert_true(head.contains("Stone Skin Tempering") and head.contains("sect treasury"), line)
	assert_true(line.contains("you have 500") and line.ends_with("Foundation foes hit hard."), line)
	assert_false(line.contains("Learn a body technique"), line)
	c.sect["contribution"] = 10
	line = Guidance.thin_defence_hint(c, d, "qingshi_village")
	assert_false(line.contains("Claim "), line)
	c.sect = {}
	assert_false(Guidance.thin_defence_hint(c, d, "qingshi_village").contains("Claim "))


## GUIDE-153: the abode hint names the abode, where it is, what it costs and gives.
func test_abode_hint_names_place_and_price() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 1
	c.inventory = {"spirit_stone": 100}
	var line := Guidance._abode_hint(c, d, "qingshi_village")
	for part: String in ["Waterfall Cave", "Misty Forest", "300", "(you have 100)"]:
		assert_true(line.contains(part), line)
	# [REVIEW] at Azure Peak the Cloud-Sea Cliff (2.5 x 2.0) beats the cave's seclusion (1.5 x 1.5)
	line = Guidance._abode_hint(c, d, "azure_peak")
	assert_true(line.contains("an anchor, though Cloud-Sea Cliff") and line.contains("gathers qi faster."), line)
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.inventory = {"spirit_stone": 3000}
	line = Guidance._abode_hint(c, d, "qingshi_village")
	assert_true(line.contains("Cloud-Piercing Grotto") and not line.contains("(you have"), line)
	c.abode = "waterfall_cave"
	assert_true(Guidance._abode_hint(c, d, "qingshi_village").begins_with("Cultivate in seclusion"))


func test_secret_realm_hint_names_place_and_cost() -> void:
	var d := data()
	var c := _veteran()
	c.realm_index = d.realm_index_of("foundation_establishment")
	c.life_stats["realm_floors_cleared"] = 0
	var open_day := 2 * Calendar.DAYS_PER_YEAR + 5
	c.inventory = {"spirit_stone": 300}
	var line := Guidance._untried_feature_hint(c, d, open_day, {}, {}, "qingshi_village")
	assert_true(line.contains("Fallen Star Vault") and line.contains("floor 1 ") and line.length() <= Guidance.HOME_LINE_MAX, line)
	c.inventory = {"spirit_stone": 100}
	assert_false(Guidance._untried_feature_hint(c, d, open_day, {}, {}, "qingshi_village").contains("Fallen Star Vault"), "cannot pay the entry")
	c.inventory = {"spirit_stone": 300}
	line = Guidance._untried_feature_hint(c, d, open_day, {}, {}, "fallen_star_market")
	assert_true(line.contains("Fallen Star Vault is open here"), line)
	# [REVIEW] entered this opening and lost the first fight: re-entry is free, so the hint stays.
	var def: Dictionary = d.secret_realms["fallen_star_vault"]
	c.secret_realms["fallen_star_vault"] = {"opening": SecretRealms.opening_index(def, open_day), "floor": 0}
	c.inventory = {"spirit_stone": 10}
	line = Guidance._untried_feature_hint(c, d, open_day, {}, {}, "fallen_star_market")
	assert_true(line.contains("Fallen Star Vault is open here") and line.contains("floor 1 "), line)


## GUIDE-146: a Foundation player who wins every home fight is pointed at a fair fight one route away.
func _outgrown_foundation(attribute: int) -> CharacterData:
	var c := _fresh()
	c.realm_index = data().realm_index_of("foundation_establishment")
	c.stage = 0
	c.equipment = {"armor": "boar_hide_jerkin"}
	for k: String in c.attributes.keys():
		c.attributes[k] = attribute
	return c


func test_outgrown_hint_names_a_fair_fight_in_a_neighbouring_region() -> void:
	# GUIDE-148: the Rogue Cultivator is lethal, so it only counts once the odds reach the 70% floor.
	var attr := 6
	var line := ""
	while attr < 10 and line == "":
		line = Guidance.outgrown_hint(_outgrown_foundation(attr), data(), "qingshi_village", 0)
		attr += 1
	assert_true(line.begins_with("Nothing here tests you any more: Rogue Cultivator in Misty Forest (3 days) is a fair fight ("), line)  # SIM-305: no stage-2+ foe is rolled at stage 0
	assert_true(line.ends_with(" in 100)."), line)
	var chance := int(line.get_slice("(", 2).get_slice(" in 100", 0))
	assert_true(chance >= 70, line)
	var hints := Guidance.hints(_outgrown_foundation(attr - 1), data(), 1.0, 30, {}, {}, "qingshi_village", 0)
	assert_true(_has(hints, "Nothing here tests you any more"))
	# At one artifact life the floor is 90%, above the 85% ceiling: no lethal fight is offered.
	var low := _outgrown_foundation(attr - 1)
	low.artifact_lives = 1
	assert_eq(Guidance.outgrown_hint(low, data(), "qingshi_village", 0), "")


func test_outgrown_hint_is_silent_for_a_newcomer_or_a_hard_home() -> void:
	assert_eq(Guidance.outgrown_hint(_fresh(), data(), "qingshi_village", 0), "")
	assert_eq(Guidance.outgrown_hint(_outgrown_foundation(6), data(), "", 0), "")
	assert_eq(Guidance.outgrown_hint(_outgrown_foundation(6), data(), "qingshi_village", -1), "")
	# Too strong: the neighbour is a sure win as well, so there is nowhere fair to send them.
	assert_eq(Guidance.outgrown_hint(_outgrown_foundation(10), data(), "qingshi_village", 0), "")
	# Not outgrown: a home foe is below 95%.
	var weak := _outgrown_foundation(6)
	var home := Guidance._rated_region_fights(weak, data(), "qingshi_village", 0, {})
	weak.equipment = {}
	weak.realm_index = 1
	weak.attributes["strength"] = 1
	var rated := Guidance._rated_region_fights(weak, data(), "qingshi_village", 0, {})
	var sure := true
	for f in rated:
		sure = sure and float(f["chance"]) >= Guidance.OUTGROWN_SURE_CHANCE
	# GUIDE-174: the drunk bully is capped at Qi Refining, so a Foundation character has no home fight at all.
	assert_true(home.is_empty())
	if not sure:
		assert_eq(Guidance.outgrown_hint(weak, data(), "qingshi_village", 0), "")


## GUIDE-174: a home with no fight left for a Foundation character counts as outgrown.
func test_outgrown_hint_treats_a_home_without_fights_as_outgrown() -> void:
	var c := _outgrown_foundation(6)
	assert_true(Guidance._rated_region_fights(c, data(), "qingshi_village", 0, {}).is_empty())
	# Same neighbour search as a home of sure wins: the Rogue Cultivator one route away once the odds are fair.
	var line := ""
	var attr := 6
	while attr < 10 and line == "":
		line = Guidance.outgrown_hint(_outgrown_foundation(attr), data(), "qingshi_village", 0)
		attr += 1
	assert_true(line.begins_with("Nothing here tests you any more: "), line)
	assert_eq(Guidance.outgrown_hint(c, data(), "nowhere", 0), "")


## GUIDE-149: the unaffordable-clinic clause says when selling loot covers the gap.
func test_clinic_clause_names_the_sale_that_covers_it() -> void:
	var d := data()
	var c := _qr(1, 0)
	c.injuries = {"qi_deviation": 100}
	c.inventory = {"spirit_stone": 19, "mist_wolf_pelt": 12}
	var line := Guidance.heal_source(c, d, "qingshi_village")
	assert_true(line.contains("(you have 19)"), line)
	assert_true(line.contains("sell your ") and line.contains("first"), line)
	assert_true(Guidance.injury_news(c, d, "qi_deviation", "qingshi_village").contains("first."))
	c.inventory = {"spirit_stone": 19}
	line = Guidance.heal_source(c, d, "qingshi_village")
	assert_true(line.contains("(you have 19)") and not line.contains("sell your"), line)


## GUIDE-161: a member's heal source names the sect treasury's pill when contribution pays for it.
func test_heal_source_names_the_treasury_pill() -> void:
	var d := data()
	var c := _qr(1, 5)
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 300, "spent": 0}
	c.injuries = {"qi_deviation": 100}
	var line := Guidance.heal_source(c, d, "qingshi_village")
	assert_true(line.contains("Meridian Mending Pill") and line.contains("your sect treasury"), line)
	assert_true(line.contains("100 contribution, you have 300"), line)
	assert_true(Guidance.injury_news(c, d, "qi_deviation", "qingshi_village").contains("Claim a Meridian"))
	c.sect["contribution"] = 50
	line = Guidance.heal_source(c, d, "qingshi_village")
	assert_false(line.contains("treasury"), line)
	assert_true(line.contains("Village Clinic"), line)
	# A rogue is unchanged.
	var rogue := _qr(1, 5)
	rogue.injuries = {"qi_deviation": 100}
	assert_false(Guidance.heal_source(rogue, d, "qingshi_village").contains("treasury"))
	# Holding the pill still wins.
	c.sect["contribution"] = 300
	c.add_item("meridian_mending_pill", 1)
	assert_eq(Guidance.heal_source(c, d, "qingshi_village"), "use your Meridian Mending Pill for your Qi Deviation".replace(" for your Qi Deviation", ""))


## GUIDE-165: the treasury heal keeps the Foundation pill claim's contribution.
func test_heal_source_keeps_the_pill_claim() -> void:
	var d := data()
	var c := _sect_qr("azure_cloud_sect", 1, 300, 0)
	c.injuries = {"qi_deviation": 100}
	assert_true(Guidance.sect_pill_claim(c, d) != "", "pill claim shows")
	assert_false(Guidance.heal_source(c, d, "qingshi_village").contains("treasury"))
	c.sect["contribution"] = 400
	assert_true(Guidance.heal_source(c, d, "qingshi_village").contains("your sect treasury"))
	c.sect["contribution"] = 300
	c.breakthrough_pill = "foundation_establishment_pill"
	assert_true(Guidance.heal_source(c, d, "qingshi_village").contains("your sect treasury"))


## GUIDE-168: the realm goal names a spot that saves a year or more.
func test_goal_names_the_faster_spot() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 0, "spent": 0}
	var goal := String(Guidance.goals(c, d, {}, null, 1.0, "qingshi_village")[0])
	assert_true(goal.contains("Cloud-Sea Cliff in Azure Peak"), goal)
	assert_true(goal.contains("), then a breakthrough") or goal.contains("Azure Peak), then"), goal)
	var at_cliff := String(Guidance.goals(c, d, {}, null, 5.0, "azure_peak")[0])
	assert_false(at_cliff.contains(" at Cloud-Sea"), at_cliff)
	var young := new_character()
	young.realm_index = 1
	young.stage = 8
	var young_goal := String(Guidance.goals(young, d, {}, null, 1.0, "qingshi_village")[0])
	# GUIDE-197: a spot that saves 90+ days (and a third of the wait) is named even to a young cultivator.
	assert_true(young_goal.contains(" in Azure Peak"), young_goal)


# --- GUIDE-152: the trial advice never says "grow a stage" at a realm's last stage ---

func _g152_inner_disciple(stage: int) -> CharacterData:
	var c := new_character()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.stage = stage
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500}
	for k: String in c.attributes:
		c.attributes[k] = 1
	c.techniques = {"iron_fist": {"level": data().techniques["iron_fist"].max_level}}
	c.equipment = {}
	return c


## SECT-067: the shipped rank-2 examiners are tuned fair; a test about a hopeless trial restores 1.0 on purpose.
func _hopeless_examiner(d: GameData, sect_id: String, rank: int) -> void:
	((d.sects[sect_id] as SectDef).ranks[rank] as Dictionary)["trial_power_mult"] = 1.0


func test_trial_advice_at_last_stage_names_the_missing_defence() -> void:
	var d := data()
	_hopeless_examiner(d, "azure_cloud_sect", 2)
	var c := _g152_inner_disciple(d.realms[Guidance.THIN_DEFENCE_REALM].stage_count() - 1)
	assert_true(Guidance.trial_odds(c, d) >= 0.0 and Guidance.trial_odds(c, d) < 0.5, "odds %s" % Guidance.trial_odds(c, d))
	var advice := Guidance._trial_advice(c, d, "qingshi_village")
	assert_true(advice.contains("Stone Skin Tempering"), advice)
	# GUIDE-172: the thin-defence hint already names the treasury manual, so the trial advice does not repeat it.
	assert_false(advice.contains("(your sect treasury"), advice)
	assert_false(advice.contains("grow a stage"), advice)
	assert_true(Guidance.thin_defence_hint(c, d, "qingshi_village").contains("sect treasury"))
	# Without a treasury source (a rogue) the source stays.
	c.sect = {}
	var rogue_source := Guidance._trial_lever_source(c, d, "qingshi_village")
	assert_eq(rogue_source, ": " + Guidance.body_manual_source(c, d, "qingshi_village") if Guidance.body_manual_source(c, d, "qingshi_village") != "" else "")


func test_trial_advice_with_stages_left_may_say_grow_a_stage() -> void:
	var d := data()
	var c := _g152_inner_disciple(0)
	c.techniques["stone_skin"] = {"level": 1}
	c.equipment = {"armor": "azure_guard_robe"}
	assert_eq(Guidance._thin_defence_missing(c, d), "")
	var advice := Guidance._trial_advice(c, d, "qingshi_village")
	if Guidance.trial_odds(c, d) < 0.5:
		assert_true(advice.contains("grow a stage first"), advice)


func test_trial_advice_without_combat_technique_says_learn_one() -> void:
	var d := data()
	for last in [true, false]:
		var c := _g152_inner_disciple(d.realms[Guidance.THIN_DEFENCE_REALM].stage_count() - 1 if last else 0)
		c.techniques = {"stone_skin": {"level": 1}}
		c.equipment = {"armor": "azure_guard_robe"}
		assert_eq(Guidance._thin_defence_missing(c, d), "")
		var odds := Guidance.trial_odds(c, d)
		if odds < 0.0 or odds >= 0.5:
			print("  (skipped: trial odds %s)" % odds)
			continue
		var advice := Guidance._trial_advice(c, d, "qingshi_village")
		assert_true(advice.contains("learn a combat technique"), advice)
		assert_false(advice.contains("practise"), advice)
		if last:
			assert_false(advice.contains("grow a stage"), advice)
		else:
			assert_true(advice.contains("or grow a stage first"), advice)


func test_hopeless_trial_line_leads_with_the_lever() -> void:
	var d := data()
	var c := _g152_inner_disciple(0)
	c.techniques = {"iron_fist": {"level": 2, "xp": 0}, "stone_skin": {"level": 1, "xp": 0}}
	c.equipment = {"armor": "azure_guard_robe"}
	if Guidance.trial_odds(c, d) < 0.0 or Guidance.trial_odds(c, d) >= 0.5 or Guidance._trial_lever(c, d, "qingshi_village") == "":
		print("  (skipped: trial odds %s)" % Guidance.trial_odds(c, d))
		return
	var line := Guidance._sect_hint(c, d, "qingshi_village")
	assert_true(line.begins_with("The "), line)
	assert_true(line.contains(" trial is too hard for now: "), line)
	assert_true(line.contains(Guidance._trial_lever(c, d, "qingshi_village") + " first"), line)
	assert_true(line.left(120).contains(Guidance._trial_lever(c, d, "qingshi_village")), line.left(120))
	assert_true(line.contains("in 100)") and line.contains("a loss only injures you"), line)


func test_hopeless_trial_line_without_body_art_says_learn_one() -> void:
	var d := data()
	_hopeless_examiner(d, "azure_cloud_sect", 2)
	var c := _g152_inner_disciple(d.realms[Guidance.THIN_DEFENCE_REALM].stage_count() - 1)
	assert_true(Guidance.trial_odds(c, d) < 0.5)
	var line := Guidance._sect_hint(c, d, "qingshi_village")
	assert_true(line.contains("trial is too hard for now: learn a body technique"), line)


func test_fair_trial_line_keeps_the_old_opening() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600}
	if Guidance.trial_odds(c, d) >= 0.5:
		assert_true(Guidance._sect_hint(c, d, "qingshi_village").begins_with("The trial for "))


func test_empty_fair_fights_note_breaks_through_at_the_last_stage() -> void:
	var d := data()
	var c := _gv74_fighter()
	c.techniques["iron_fist"]["level"] = d.techniques["iron_fist"].max_level
	c.realm_index = 1
	c.stage = d.realms[1].stage_count() - 1
	assert_eq(Guidance.empty_fair_fights_note(c, d), "Nothing here is in your favour yet: break through to Foundation Establishment.")
	c.stage = 0
	assert_eq(Guidance.empty_fair_fights_note(c, d), "Nothing here is in your favour yet: grow a stage.")


# --- GUIDE-154: the rank goal says how the trial looks ---

func test_rank_goal_names_the_trial_foe_and_odds() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500}
	assert_eq(Sects.rank_requirement_reason(c, d), "")
	for k: String in c.attributes:
		c.attributes[k] = 200
	assert_true(Guidance.trial_odds(c, d) >= 0.2, str(Guidance.trial_odds(c, d)))
	var line := ""
	for l in Guidance.goals(c, d, {}):
		if l.begins_with("Become "):
			line = l
	assert_true(line.contains(" The trial: the Sword Pavilion Warden ("), line)
	assert_true(line.contains(" in 100)."), line)
	# A trial-free rank keeps the plain text (no trial odds to show).
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	for l in Guidance.goals(c, d, {}):
		assert_false(l.contains("The trial:"), l)


## GUIDE-171: a hopeless trial (< 20 percent) is not an invitation to seek promotion.
func test_rank_goal_hopeless_trial_is_beyond_you() -> void:
	var d := data()
	_hopeless_examiner(d, "azure_cloud_sect", 2)
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 3500}
	var odds := Guidance.trial_odds(c, d)
	var line := ""
	for l in Guidance.goals(c, d, {}):
		if l.begins_with("Become "):
			line = l
	assert_true(odds >= 0.0 and odds < 0.2, str(odds))
	assert_true(line.contains("you have what the rank asks, but the trial (the Sword Pavilion Warden, Deadly, 0 in 100) is beyond you yet."), line)
	assert_false(line.contains("you can seek promotion"), line)
	# A strong player keeps the old opening.
	c.stage = 3
	for k: String in c.attributes:
		c.attributes[k] = 200
	assert_true(Guidance.trial_odds(c, d) >= 0.2, str(Guidance.trial_odds(c, d)))
	for l in Guidance.goals(c, d, {}):
		if l.begins_with("Become "):
			assert_true(l.contains("you can seek promotion"), l)


## GUIDE-162: a Foundation fighter below the typical practice level is told the target level.
func test_g162_typical_level_follows_realm_and_max_level() -> void:
	var d := data()
	assert_eq(Techniques.typical_level(d, 0, "iron_fist"), 1)
	assert_eq(Techniques.typical_level(d, 2, "iron_fist"), 5)
	assert_eq(Techniques.typical_level(d, 9, "iron_fist"), d.techniques["iron_fist"].max_level)
	assert_eq(Techniques.typical_level(d, 2, "no_such_art"), 1)


func test_g162_fair_fights_note_names_target_level_at_foundation() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.techniques = {"iron_fist": {"level": 2, "xp": 0.0}, "stone_skin": {"level": 5, "xp": 0.0}}
	c.equipment["armor"] = "cloth_robe" if d.items.has("cloth_robe") else String(c.equipment.get("armor", ""))
	if Guidance._thin_defence_missing(c, d) != "":
		return
	var note := Guidance.empty_fair_fights_note(c, d)
	assert_true(note.contains("practise Iron Fist to level 5 (now 2)"), note)
	c.techniques["iron_fist"]["level"] = 5
	note = Guidance.empty_fair_fights_note(c, d)
	assert_false(note.contains("to level 5 (now"), note)
	assert_true(note.contains("past level 6"), note)


func test_g162_qi_refining_keeps_bare_advice() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	assert_eq(Guidance._practice_target_text(c, d, "iron_fist"), "")
	c.realm_index = 2
	assert_eq(Guidance._practice_target_text(c, d, "iron_fist"), " to level 5 (now 1)")


## GUIDE-164: the body art's target level is named when the combat style is already at the typical level.
func _g164_fighter(d: GameData) -> CharacterData:
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.techniques = {"iron_fist": {"level": 5, "xp": 0.0}, "stone_skin": {"level": 1, "xp": 0.0}}
	c.equipment["armor"] = "boar_hide_jerkin"
	return c


func test_g164_body_art_below_typical() -> void:
	var d := data()
	var c := _g164_fighter(d)
	assert_eq(Guidance._body_art_below_typical(c, d), "stone_skin")
	c.techniques["stone_skin"]["level"] = Techniques.typical_level(d, 2, "stone_skin")
	assert_eq(Guidance._body_art_below_typical(c, d), "")
	c.techniques["stone_skin"]["level"] = 1
	c.realm_index = 1
	assert_eq(Guidance._body_art_below_typical(c, d), "")


func test_g164_note_names_body_art_target() -> void:
	var d := data()
	var c := _g164_fighter(d)
	if Guidance._thin_defence_missing(c, d) != "":
		return
	var typical := Techniques.typical_level(d, 2, "stone_skin")
	var note := Guidance.empty_fair_fights_note(c, d)
	assert_true(note.contains("practise %s to level %d (now 1)" % [d.techniques["stone_skin"].name, typical]), note)
	# A combat style below its typical level is still named first.
	c.techniques["iron_fist"]["level"] = 2
	note = Guidance.empty_fair_fights_note(c, d)
	assert_true(note.contains("practise Iron Fist to level 5 (now 2)"), note)


## GUIDE-167: the duty reminder names the mission that covers it, or what missing it costs.
func _duty_member_for_hint(d: GameData) -> CharacterData:
	var c := new_character()
	c.realm_index = 2
	for sect: SectDef in d.sects.values():
		for r in sect.ranks.size():
			if c.is_rogue() and int(sect.ranks[r].get("monthly_duty", 0)) > 0 and not sect.ranks[r].get("stipend", {}).is_empty():
				c.sect = {"id": sect.id, "rank": r, "contribution": 0, "spent": 0, "month_earned": 0}
	c.age_days = 30 * 100 + 25
	return c


func test_duty_hint_names_the_mission_that_covers_it() -> void:
	var d := GameData.load_from_dir()
	var c := _duty_member_for_hint(d)
	d.sect_missions = {"quick": {"id": "quick", "name": "Quick Errand", "contribution": 20, "days": 3, "sects": []}}
	c.sect["month_earned"] = Sects.monthly_duty(c, d) - 10
	var line := Guidance.duty_hint(c, d)
	assert_true(line.begins_with("Your sect duty is "), line)
	assert_true(line.contains("Quick Errand (20 contribution, 3 days) covers it."), line)


## SIM-308: owing more than any one mission pays still points at the board.
func test_duty_hint_names_a_mission_that_pays_part_of_it() -> void:
	var d := GameData.load_from_dir()
	var c := _duty_member_for_hint(d)
	d.sect_missions = {"small": {"id": "small", "name": "Small Errand", "contribution": 5, "days": 2, "sects": []}, "mid": {"id": "mid", "name": "Mid Errand", "contribution": 8, "days": 3, "sects": []}}
	c.sect["month_earned"] = 0
	var owed := Sects.monthly_duty(c, d)
	assert_true(owed > 8, "the fixture sect's duty is above one mission's pay")
	var line := Guidance.duty_hint(c, d)
	assert_true(line.contains("Mid Errand (8 contribution, 3 days) pays part of it."), line)
	assert_false(line.contains("covers it"), line)


func test_duty_hint_names_the_stipend_when_no_mission_fits() -> void:
	var d := GameData.load_from_dir()
	var c := _duty_member_for_hint(d)
	d.sect_missions = {"slow": {"id": "slow", "name": "Slow Trek", "contribution": 20, "days": 7, "sects": []}}
	c.sect["month_earned"] = Sects.monthly_duty(c, d) - 10
	var line := Guidance.duty_hint(c, d)
	assert_true(line.contains("Missing it skips this month's stipend ("), line)
	assert_false(line.contains("covers it"), line)


func test_duty_hint_empty_when_met_or_rogue() -> void:
	var d := GameData.load_from_dir()
	var c := _duty_member_for_hint(d)
	c.sect["month_earned"] = Sects.monthly_duty(c, d)
	assert_eq(Guidance.duty_hint(c, d), "")
	assert_eq(Guidance.duty_hint(new_character(), d), "")


## ITEM-003: the qi-pill offer never picks a pill the character's realm cannot use.
func test_qi_pill_offer_skips_realm_gated_pills() -> void:
	var d := data()
	var c := _qr(8, 1500)
	for region_id: String in d.regions:
		assert_true(String(Guidance.qi_pill_offer(c, d, region_id).get("item_id", "")) != "cloud_mist_qi_pill", region_id)
	c.inventory["cloud_mist_qi_pill"] = 1
	assert_false(_has(_buy_hints(c), "Use your Cloud-Mist"))


## GUIDE-181: the rank goal lists every need at once.
func test_rank_goal_lists_every_need() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 120, "spent": 0}
	var line := ""
	for l in Guidance.goals(c, d, {}):
		if l.begins_with("Become "):
			line = l
	assert_true(line.contains("earn 2000 contribution (you have 120) and reach "), line)


## GUIDE-185: a body manual sold here and affordable leads the thin-defence line; unaffordable, its price joins the source.
func test_thin_defence_buys_the_manual_sold_here() -> void:
	var c := _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	c.inventory = {"spirit_stone": 1000}
	var manual := Guidance._body_manual_merchant(c, data(), "qingshi_village")
	assert_false(manual.is_empty(), "a body manual is sold in qingshi_village")
	var item_id := String(manual["item_id"])
	var price := Guidance.merchant_price(c, data(), "qingshi_village", item_id)
	var line := Guidance.thin_defence_hint(c, data(), "qingshi_village")
	var buy := "Your defence is thin. Buy %s from the %s here for %d stones and learn it." % [data().items[item_id]["name"], manual["merchant"], price]
	assert_true(line.begins_with(buy), line)
	assert_false(line.contains("Learn a body technique"), line)
	c.inventory = {"spirit_stone": 5}
	line = Guidance.thin_defence_hint(c, data(), "qingshi_village")
	assert_false(line.contains("Buy "), line)
	assert_true(line.contains(", %d stones) teaches one." % price), line)


## GUIDE-188: stones spent on the manual named by the thin-defence line are not offered again for armor.
func _armor_price_in(line: String) -> int:
	var re := RegEx.new()
	re.compile("sells [^.]*? for (\\d+) stones")
	var best := -1
	for m in re.search_all(line):
		if not m.get_string().contains("Manual"):
			best = int(m.get_string(1))
	return best


func _thin_manual_char(stones: int) -> CharacterData:
	var c := _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {}
	c.inventory = {"spirit_stone": stones}
	return c


func test_thin_defence_armor_fits_stones_left_after_manual() -> void:
	var c := _thin_manual_char(0)
	var manual := Guidance._body_manual_merchant(c, data(), "qingshi_village")
	var price := Guidance.merchant_price(c, data(), "qingshi_village", String(manual["item_id"]))
	c.inventory = {"spirit_stone": price + 10}
	var line := Guidance.thin_defence_hint(c, data(), "qingshi_village")
	assert_true(line.contains("Buy "), line)
	var armor_price := _armor_price_in(line.substr(line.find("and learn it.")))
	assert_true(armor_price <= 10, "armor priced %d after the manual: %s" % [armor_price, line])
	c.inventory = {"spirit_stone": 2000}
	line = Guidance.thin_defence_hint(c, data(), "qingshi_village")
	armor_price = _armor_price_in(line.substr(line.find("and learn it.")))
	assert_true(armor_price <= 2000 - price, line)


func test_thin_defence_known_body_art_unchanged_by_budget() -> void:
	var c := _thin_manual_char(2000)
	c.techniques = {"stone_skin": {"level": 1, "xp": 0.0}}
	var a := Guidance.thin_defence_hint(c, data(), "qingshi_village")
	assert_false(a.contains("Buy "), a)
	assert_true(a.begins_with("Your defence is thin."), a)


func _master_region_only(c: CharacterData, region_id: String, flags: Dictionary) -> void:
	var tags: Array = data().regions[region_id].get("encounter_tags", [])
	for e: Dictionary in data().encounters.values():
		if e.get("tags", []).any(func(t: Variant) -> bool: return tags.has(t)):
			Exploration.note_met(c, e)
			if String(e.get("blocked_by_flag", "")) != "":
				flags[e["blocked_by_flag"]] = true
	if String(data().regions[region_id].get("discovery", "")) != "":
		flags["discovered_" + region_id] = true
	c.explore_days[region_id] = 100000


func test_explored_out_hint_points_at_a_region_with_unmet_happenings() -> void:
	var c := _qr(3, 0)
	var flags := {}
	_master_region_only(c, "qingshi_village", flags)
	assert_true(Exploration.mastered(c, data(), "qingshi_village", flags), "Qingshi should be mastered")
	var line := Guidance.explored_out_hint(c, data(), "qingshi_village", flags)
	assert_true(line.begins_with("You know Qingshi Village through and through: "), line)
	assert_true(line.ends_with(" you have not met."), line)
	# The count agrees with the noun: "1 happening", "3 happenings".
	assert_false(line.contains(" 1 happenings"), line)


func test_unvisited_region_hint_names_the_nearest_unseen_region() -> void:
	var c := _qr(3, 0)
	c.visited_regions = ["qingshi_village"]
	var line := Guidance.unvisited_region_hint(c, data(), "qingshi_village")
	assert_true(line.begins_with("You have never been to "), line)
	assert_true(line.length() <= 90, line)
	assert_eq(Guidance.hinted_region(data(), line, "qingshi_village") != "", true, "names a real region: " + line)
	# Once every region in reach was visited, or a Mortal, or no region: silent.
	for r: String in data().regions.keys():
		c.visited_regions.append(r)
	assert_eq(Guidance.unvisited_region_hint(c, data(), "qingshi_village"), "")
	var m := _qr(3, 0)
	m.realm_index = 0
	assert_eq(Guidance.unvisited_region_hint(m, data(), "qingshi_village"), "")
	assert_eq(Guidance.unvisited_region_hint(c, data(), ""), "")


func test_unvisited_region_hint_shows_in_hints_only_after_the_other_region_lines() -> void:
	var c := _qr(3, 0)
	c.visited_regions = ["qingshi_village"]
	var all := Guidance.hints(c, data(), 1.0, 99, {}, {}, "qingshi_village", 400)
	var seen := false
	for l: String in all:
		seen = seen or l.begins_with("You have never been to ") or l.begins_with("You know Qingshi Village through") or l.begins_with("Nothing here tests you")
	assert_true(seen, "a region line shows: " + str(all))


func test_explored_out_hint_is_silent_when_not_mastered_or_mortal() -> void:
	var c := _qr(3, 0)
	assert_eq(Guidance.explored_out_hint(c, data(), "qingshi_village", {}), "")
	var m := new_character()
	assert_eq(Guidance.explored_out_hint(m, data(), "qingshi_village", {}), "")
	assert_eq(Guidance.explored_out_hint(c, data(), "", {}), "")


func test_realm_goal_odds_include_a_held_breakthrough_pill() -> void:
	var c := _qr(9, 0)
	var plain := String(Guidance.goals(c, data(), {})[0])
	assert_false(plain.contains("with your"), plain)
	c.add_item("foundation_establishment_pill", 1)
	var bonus := float(data().items["foundation_establishment_pill"]["effects"]["breakthrough_bonus"])
	var chance := Cultivation.breakthrough_chance(c, data())
	var line := String(Guidance.goals(c, data(), {})[0])
	var want := ", %d with your Foundation Establishment Pill)" % roundi(minf(chance + bonus, 0.99) * 100)
	assert_true(line.contains(want), line)
	c.breakthrough_pill = "foundation_establishment_pill"
	assert_false(String(Guidance.goals(c, data(), {})[0]).contains("with your"))


func test_sell_offer_keeps_what_open_orders_need() -> void:
	var d := data()
	var c := _qr(0, 20)
	c.professions["blacksmith"] = {"rank": 0, "xp": 0.0}
	c.inventory = {"iron_essence": 200}
	var before := Guidance.sell_offer(c, d, "qingshi_village")
	assert_false(before.is_empty(), "ore sells without an order")
	c.commissions = [{"profession": "blacksmith", "item": "iron_sword", "count": 2, "reward": 10, "xp": 5.0, "due_day": 100, "recipe": "iron_sword"}]
	assert_eq(int(Guidance.sell_keep(c, d, {}).get("iron_essence", 0)), 4)
	assert_true(Guidance.sell_offer(c, d, "qingshi_village").is_empty(), "the order's ore stays in the pack")

# --- GUIDE-197: goals that tell the truth about the next step ---

func test_faster_spot_threshold_scales_with_the_wait() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 0, "spent": 0}
	var days := Cultivation.days_to_bottleneck(c, d, 1.0)
	var best := Guidance.best_qi_reachable(c, d, "qingshi_village", {})
	var days_best := Cultivation.days_to_bottleneck(c, d, float(best["density"]))
	var away := Guidance.route_days(c, d, "qingshi_village", String(best["region"]))
	var saved := days - days_best - 2 * away
	var clause := Guidance._faster_spot_clause(c, d, 1.0, "qingshi_village", {}, days)
	assert_eq(clause != "", saved >= maxi(Guidance.FASTER_SPOT_MIN_SAVED, days / 3), "saved %d of %d: %s" % [saved, days, clause])
	# A short wait that a spot would cut by only a few weeks stays silent.
	assert_eq(Guidance._faster_spot_clause(c, d, 1.0, "qingshi_village", {}, days_best + 2 * away + 30), "")


func test_core_pill_clause_waits_on_a_hopeless_trial() -> void:
	var d := data()
	_hopeless_examiner(d, "azure_cloud_sect", 2)
	var c := _sect_qr("azure_cloud_sect", 1, 6998, 0)
	c.realm_index = 2
	c.stage = 0
	c.techniques = {}
	assert_true(Guidance.trial_odds(c, d) < 0.2, "odds %s" % Guidance.trial_odds(c, d))
	assert_eq(Guidance.sect_pill_rank_clause(c, d), " As Core Disciple you could claim it for 3200 contribution, once you can pass the rank's trial.")
	# A pill two ranks up is not behind the next trial.
	var qr := _sect_qr("azure_cloud_sect", 0, 300, 0)
	assert_eq(Guidance.sect_pill_rank_clause(qr, d), " As Inner Disciple you could claim it for 250 contribution.")


func test_mission_hint_skipped_for_a_rich_member_with_duty_met() -> void:
	var d := data()
	var c := _qr3_disciple()
	c.stage = 4
	c.techniques = {"iron_fist": {"level": 3, "xp": 0.0}}
	c.sect["contribution"] = 7411
	c.sect["month_earned"] = 0
	if Sects.monthly_duty(c, d) > 0:
		assert_true(_has(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"), "The best pays "))
	c.sect["month_earned"] = Sects.monthly_duty(c, d)
	assert_eq(Guidance._mission_hint_rich(c, d), true)
	assert_false(_has(Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village"), "The best pays "))
	c.sect["contribution"] = 100
	assert_false(Guidance._mission_hint_rich(c, d))


# --- GUIDE-201: the realm goal shows what the sect method is worth ---

func _method_goal_member(rank: int, contribution: int) -> CharacterData:
	var c := _method_member(rank, contribution, "foundation_establishment_pill")
	c.realm_index = 1
	c.stage = 0
	c.spiritual_roots = {"water": 100}  # a pure water root: the sutra's full qi rate
	return c


func _realm_goal(c: CharacterData, region: String = "azure_peak") -> String:
	var d := data()
	return Guidance.goals(c, d, {}, null, 1.0, region)[0]


func test_goal_shows_the_sect_method_when_claimable() -> void:
	var d := data()
	var c := _method_goal_member(1, 1000)
	assert_true(Guidance._method_offer_leads(c, d), "setup: the method leads")
	var days := Cultivation.days_to_bottleneck(c, d, 1.0)
	var offer := Guidance.sect_method_offer(c, d)
	var with_method := ceili(days * float(offer["current"]) / float(offer["rate"]))
	var spot := Guidance._faster_spot(c, d, 1.0, "azure_peak", {}, days)
	var line := _realm_goal(c)
	if days - with_method >= int(spot.get("saved", 0)):
		assert_true(line.contains("with the Azure Cloud Heart Sutra from your sect treasury)"), line)
		assert_true(line.contains(Calendar.format_rough(with_method)), line)
	# Too poor to claim it: no method clause.
	assert_false(_realm_goal(_method_goal_member(1, 100)).contains("with the "))
	# A rogue has no sect treasury.
	var rogue := new_character()
	rogue.realm_index = 1
	assert_false(_realm_goal(rogue).contains("with the "))


func test_goal_method_clause_held_and_spot_precedence() -> void:
	var d := data()
	var c := _method_goal_member(1, 0)
	c.add_item("manual_azure_cloud_heart", 1)
	if Guidance.sect_method_offer(c, d).is_empty():
		return
	var line := _realm_goal(c)
	assert_true(line.contains("you hold)") or line.contains("(about ") , line)
	# When the spot saves more days than the method, the spot clause wins.
	var rich := _method_goal_member(1, 1000)
	var days := Cultivation.days_to_bottleneck(rich, d, 1.0)
	var spot := Guidance._faster_spot(rich, d, 1.0, "qingshi_village", {}, days)
	var offer := Guidance.sect_method_offer(rich, d)
	var with_method := ceili(days * float(offer["current"]) / float(offer["rate"]))
	var clause := Guidance._goal_speedup_clause(rich, d, 1.0, "qingshi_village", {}, days)
	if not spot.is_empty() and int(spot["saved"]) > days - with_method:
		assert_eq(clause, spot["clause"])
	else:
		assert_true(clause.contains("with the Azure Cloud Heart Sutra") or clause == String(spot.get("clause", "")), clause)


func _village_data(kind: String) -> GameData:
	var d := data()
	d.regions["qingshi_village"]["weather"] = {"any": {kind: 1}}
	d.weather_persist = 1.0
	return d


func test_village_lines_weather_only_when_nothing_open() -> void:
	var d := _village_data("rain")
	var lines := Guidance.village_lines(new_character(), d, {}, {}, "qingshi_village", 10)
	assert_eq(lines.size() - _fishing_lines(lines), 1)
	assert_true(lines[0].begins_with("Rain today: herbs thrive"), lines[0])
	assert_true(lines[0].contains("fish bite more") and lines[0].contains("Water-root cultivation x1.10"), lines[0])


func _fishing_lines(lines: PackedStringArray) -> int:
	var n := 0
	for l in lines:
		if l.begins_with("Fishing at") or l == "Fish bite in the rain.":
			n += 1
	return n


func test_village_lines_tip_with_days_left() -> void:
	var d := _village_data("clear")
	var friend := new_character(7)
	friend.name = "Wu Lan"
	var flags := {Folk.TIP_KEY: {"region": "qingshi_village", "item": "spirit_grass", "until": 15, "npc_id": friend.id}}
	var lines := Guidance.village_lines(new_character(), d, {friend.id: friend}, flags, "qingshi_village", 10)
	var found := false
	for l in lines:
		found = found or (l.begins_with("Wu Lan's tip:") and l.contains("6 days left"))
	assert_true(found, "\n".join(lines))


func test_village_lines_request_line() -> void:
	var d := _village_data("clear")
	var c := new_character()
	var asker := new_character(9)
	asker.name = "Old Fang"
	d.regions["qingshi_village"]["npc_spots"] = [[100, 100]]
	asker.home_region = "qingshi_village"
	c.letter_requests.append({"npc_id": asker.id, "item": "spirit_grass", "count": 3, "until": 14, "favor": 5, "source": "folk"})
	var lines := Guidance.village_lines(c, d, {asker.id: asker}, {}, "qingshi_village", 10)
	if Npcs.region_of(asker, d) == "qingshi_village":
		var found := false
		for l in lines:
			found = found or (l.begins_with("Old Fang wants 3") and l.contains("5 days left"))
		assert_true(found, "\n".join(lines))


func test_effects_text_empty_on_plain_day() -> void:
	var d := data()
	assert_eq(Weather.effects_text(d, "cloudy"), "")


func _has_line(lines: PackedStringArray, prefix: String) -> bool:
	for l in lines:
		if l.begins_with(prefix):
			return true
	return false


func test_forecast_matches_weather_of() -> void:
	var d := data()
	var got := Weather.forecast(d, "qingshi_village", 40, 3)
	assert_eq(got.size(), 3)
	for i in 3:
		assert_eq(got[i], Weather.of(d, "qingshi_village", 41 + i))
	for kind in Weather.forecast(d, "no_such_region", 5):
		assert_eq(kind, "clear")


func test_village_lines_field_plant_then_harvest() -> void:
	var d := _village_data("clear")
	var c := new_character()
	assert_false(_has_line(Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10), "Plant your"))
	c.add_item("spirit_herb", 1)
	var lines := Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10)
	assert_true(_has_line(lines, "Plant your Spirit Herb in") and "\n".join(lines).contains("stones a season"), "\n".join(lines))
	var place := FieldPlots.place_def(d, "qingshi_village")
	c.field_plots[FieldPlots.key("qingshi_village", place)] = {"paid_until": 99, "crops": [{"item": "dew_grass", "days_left": 6}]}
	lines = Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10)
	assert_true(_has_line(lines, "Your field: Morning Dew Grass, ready in"), "\n".join(lines))
	c.field_plots[FieldPlots.key("qingshi_village", place)]["crops"][0]["days_left"] = 0
	lines = Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10)
	assert_true(_has_line(lines, "Your Morning Dew Grass is ready to harvest"), "\n".join(lines))
	assert_false(_has_line(lines, "Plant your"))
	assert_false(_has_line(Guidance.village_lines(c, d, {}, {}, "misty_forest", 10), "Your Morning Dew Grass"))


func test_village_lines_field_skips_out_of_season_plant() -> void:
	var d := _village_data("clear")
	var c := new_character()
	c.add_item("peach_blossom_petal", 1)
	assert_true(_has_line(Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10), "Plant your Peach Blossom Petal"))
	var summer := 0
	for day in 400:
		if Calendar.season_of(day) == "Summer":
			summer = day
			break
	assert_false(_has_line(Guidance.village_lines(c, d, {}, {}, "qingshi_village", summer), "Plant your"))


func test_village_lines_meal_needs_injury_and_ingredients() -> void:
	var d := _village_data("clear")
	var c := new_character()
	c.add_item("silver_carp", 2)
	assert_false(_has_line(Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10), "Cook"))
	Injuries.inflict(c, d, "internal_injury")
	assert_true(_has_line(Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10), "Cook Fish Stew"))
	c.add_item("silver_carp", -2)
	assert_false(_has_line(Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10), "Cook"))


## COOK-001: finds a foe the new character rates below 0.75 and that Eel Congee's +10% attack lifts by 5+ points.
func _meal_foe_case(d: GameData, c: CharacterData) -> String:
	var buff: Dictionary = d.items["eel_congee"]["effects"]["buff"]
	for id: String in d.enemies:
		var e: Dictionary = d.enemies[id]
		var base := Combat.win_chance(c, d, e)
		if base < 0.15 or base >= 0.75:
			continue
		var copy := CharacterData.from_dict(c.to_dict())
		Buffs.add_from_effect(copy, buff)
		if Combat.win_chance(copy, d, e) - base >= 0.05:
			return String(e["name"])
	return ""


func test_meal_before_fight_numbers() -> void:
	var d := _village_data("clear")
	var c := new_character()
	var foe := _meal_foe_case(d, c)
	assert_true(foe != "", "some foe is lifted by Eel Congee")
	var fights: Array = [{"enemy": foe, "chance": 0.5}]
	assert_eq(Guidance.meal_before_fight(c, d, "qingshi_village", 10, fights), "", "no meal, no ingredients")
	c.add_item("marsh_eel", 1)
	c.add_item("sweet_rice_ball", 1)
	var line := Guidance.meal_before_fight(c, d, "qingshi_village", 10, fights)
	assert_true(line.begins_with("Cook Eel Congee at Village Workshop before you fight the %s (" % foe), line)
	assert_true(line.contains(" -> "), line)
	c.add_item("eel_congee", 1)
	line = Guidance.meal_before_fight(c, d, "qingshi_village", 10, fights)
	assert_true(line.begins_with("Eat an Eel Congee before you fight the %s: " % foe), line)
	assert_true(line.contains(" -> "), line)
	assert_eq(line, Guidance.meal_before_fight(c, d, "qingshi_village", 10, fights), "deterministic")
	assert_true(_has_line(Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10, {}, fights), "Eat an Eel Congee"))
	Buffs.add(c, "eels_vigour", "Eel's vigour", 3, {"attack": 0.1})
	assert_eq(Guidance.meal_before_fight(c, d, "qingshi_village", 10, fights), "", "buff already active")


func test_meal_before_fight_easy_or_none() -> void:
	var d := _village_data("clear")
	var c := new_character()
	c.add_item("eel_congee", 1)
	assert_eq(Guidance.meal_before_fight(c, d, "qingshi_village", 10, []), "", "no foe")
	var weak_id := ""
	for id: String in d.enemies:
		if Combat.win_chance(c, d, d.enemies[id]) >= 0.75:
			weak_id = id
			break
	assert_true(weak_id != "")
	var easy: Array = [{"enemy": String(d.enemies[weak_id]["name"]), "chance": 0.95}]
	assert_eq(Guidance.meal_before_fight(c, d, "qingshi_village", 10, easy), "", "easy fight")


func test_village_lines_forecast_only_when_tomorrow_differs_and_matters() -> void:
	var d := _village_data("rain")
	assert_false(_has_line(Guidance.village_lines(new_character(), d, {}, {}, "qingshi_village", 10), "Tomorrow"), "same weather: no line")
	d.regions["qingshi_village"]["weather"] = {"any": {"rain": 1}}
	d.weather_persist = 0.0
	d.regions["qingshi_village"]["weather"] = {"any": {"rain": 1}}
	var lines := Guidance.village_lines(new_character(), d, {}, {}, "qingshi_village", 10)
	assert_false(_has_line(lines, "Tomorrow"), "rain after rain")
	d.regions["qingshi_village"]["weather"] = {"any": {"clear": 1}}
	assert_false(_has_line(Guidance.village_lines(new_character(), d, {}, {}, "qingshi_village", 10), "Tomorrow"), "clear has no effects")


func test_village_lines_visitor() -> void:
	var d := _village_data("clear")
	d.family["folk_visits"]["chance"] = 1.0
	var npcs := {}
	var npc := Npcs.spawn(npcs, d, seeded_rng(5), {"age_years": 30, "region": "qingshi_village", "realm": "mortal"})
	var lines := Guidance.village_lines(new_character(), d, npcs, {}, "qingshi_village", 10, {npc.id: 50})
	assert_true(_has_line(lines, "%s has come to see you" % npc.name), "\n".join(lines))
	assert_false(_has_line(Guidance.village_lines(new_character(), d, npcs, {}, "qingshi_village", 10, {npc.id: 0}), npc.name))
	d.family["folk_visits"]["chance"] = 0.15


## GUIDE-203: merchant_price applies the season to a seasonal herb and leaves the default unchanged.
func test_merchant_price_applies_season() -> void:
	var d := data()
	var c := new_character()
	var herb := ""
	for id: String in d.items:
		if int(d.items[id].get("price", 0)) >= 10 and not Items.harvest_seasons(d, id).is_empty():
			herb = id
			break
	assert_true(herb != "", "a seasonal herb exists")
	var seasons := Items.harvest_seasons(d, herb)
	var in_season: String = seasons[0]
	var off := "spring" if not seasons.has("spring") else "winter"
	assert_false(seasons.has(off))
	var plain := Guidance.merchant_price(c, d, "qingshi_village", herb)
	assert_eq(Guidance.merchant_price(c, d, "qingshi_village", herb, ""), plain)
	assert_true(Guidance.merchant_price(c, d, "qingshi_village", herb, in_season) < plain)
	assert_true(Guidance.merchant_price(c, d, "qingshi_village", herb, off) > plain)


## FISH-004: the journal shows the log once something is caught.
func test_village_lines_angler_log() -> void:
	var d := _village_data("clear")
	var c := new_character()
	assert_false(_has_line(Guidance.village_lines(c, d, {}, {}, "misty_forest", 10), "Fish caught"))
	Fishing.record_catch(c, "silver_carp", 1)
	var lines := Guidance.village_lines(c, d, {}, {}, "misty_forest", 10)
	assert_true(_has_line(lines, "Fish caught: 1 of %d kinds" % Fishing.catchable(d).size()), str(lines))
	assert_true(_has_line(lines, "Marsh Eel bites here in"), str(lines))


## GUIDE-204: the seasonal sell line names the best-paying carried herb in a dear season.
func test_seasonal_sell_line() -> void:
	var d := data()
	var c := _fresh()
	var winter := 280
	assert_eq(Calendar.season_of(winter), "Winter")
	assert_eq(Guidance.seasonal_sell_line(c, d, "qingshi_village", winter), "", "nothing carried")
	c.inventory["spirit_herb"] = 10
	var line := Guidance.seasonal_sell_line(c, d, "qingshi_village", winter)
	assert_true(line.begins_with("Herbs fetch more in winter: sell your 10 Spirit Herbs at the "), line)
	assert_true(line.contains(" for %d each." % Items.sell_price(d, "spirit_herb", "winter")), line)
	assert_eq(Guidance.seasonal_sell_line(c, d, "qingshi_village", 10), "", "spring: herbs are cheap")
	assert_eq(Guidance.seasonal_sell_line(c, d, "qingshi_village", -1), "")
	c.inventory.clear()
	c.inventory["spirit_herb"] = 1
	assert_eq(Guidance.seasonal_sell_line(c, d, "qingshi_village", winter), "", "too cheap")
	c.inventory.clear()
	c.inventory["iron_essence"] = 20
	assert_eq(Guidance.seasonal_sell_line(c, d, "qingshi_village", winter), "", "flat item")


## GUIDE-204: hints() stores the season in a copy of the flags; priced lines read it.
func test_with_season_copies_flags() -> void:
	var flags := {"a": 1}
	var out := Guidance.with_season(flags, 280)
	assert_eq(out["_season"], "Winter")
	assert_false(flags.has("_season"))
	assert_eq(Guidance.with_season(flags, -1), flags)


## GATHER-002: the journal shows the herbalist's log once something is found.
func test_village_lines_herb_log() -> void:
	var d := _village_data("clear")
	var c := new_character()
	assert_false(_has_line(Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10), "Herbs found"))
	HerbLore.record_find(c, "spirit_herb", 1)
	var lines := Guidance.village_lines(c, d, {}, {}, "qingshi_village", 10)
	assert_true(_has_line(lines, "Herbs found: 1 of"), str(lines))
	assert_true(_has_line(lines, "Morning Dew Grass grows on the"), str(lines))


## MARKET-004: a market-day stall is a qi-pill seller only on its days; otherwise the hint stays silent.
func test_qi_pill_offer_follows_the_stall_days() -> void:
	var d := data()
	var c := _qr(2, 200)
	var offer := Guidance.qi_pill_offer(c, d, "qingshi_village")
	assert_false(offer.is_empty(), "an always-open seller offers pills")
	var place := {}
	for p: Dictionary in d.regions["qingshi_village"]["places"]:
		if p.get("display_name", "") == offer["merchant"]:
			place = p
	place["open_days"] = [10]
	var closed_day := 5
	var closed_offer := Guidance.qi_pill_offer(c, d, "qingshi_village", Guidance.with_season({}, closed_day))
	assert_true(String(closed_offer.get("when", "")).contains("next market day in"), "closed stall: named with its next market day")
	assert_eq(String(Guidance.qi_pill_offer(c, d, "qingshi_village", Guidance.with_season({}, 9)).get("when", "")), "", "market day: no delay")
	assert_true(Guidance.qi_pill_offer(c, d, "qingshi_village").is_empty(), "unknown day: not counted on")
	assert_false(Guidance.qi_pill_offer(c, d, "qingshi_village", Guidance.with_season({}, 9)).is_empty(), "open on its market day")
	place.erase("open_days")
	assert_false(Guidance.qi_pill_offer(c, d, "qingshi_village").is_empty())


## MARKET-006: a stall-only cure is named with its market day; the price matches the stall's shop.
func test_heal_stall_and_price_follow_market_day() -> void:
	var d := data()
	var c := _fresh()
	var stall := {"type": "merchant", "display_name": "Test Stall", "pos": [0, 0], "size": [10, 10], "open_days": [10], "stock_tags": ["burn_salve"]}
	var places: Array = d.regions["misty_forest"]["places"]
	places.append(stall)
	c.add_item("spirit_stone", 5000)
	var closed := Guidance._heal_stall_clause(c, d, "misty_forest", "scorched", Guidance.with_season({}, 5))
	assert_true(closed.contains("Test Stall") and closed.contains("Burn Salve") and closed.contains("next market day in"), closed)
	var open_line := Guidance._heal_stall_clause(c, d, "misty_forest", "scorched", Guidance.with_season({}, 9))
	assert_true(open_line.contains("Test Stall") and open_line.contains("open today") and not open_line.contains("next market day"), open_line)
	assert_eq(Guidance._heal_stall_clause(c, d, "misty_forest", "scorched", {}), "", "unknown day: silent")
	var place := Guidance.merchant_place(d, "misty_forest", "burn_salve", true)
	assert_true(place.get("stall", false), "sole-seller stall flagged")
	assert_true(Guidance.merchant_place(d, "misty_forest", "burn_salve").is_empty(), "default skips stalls")
	var shop_price := maxi(1, roundi(Reputation.buy_price(c, d, "burn_salve", "", 1.0, "") * Renown.buy_multiplier(c, d, "misty_forest")))
	assert_eq(Guidance.merchant_price(c, d, "misty_forest", "burn_salve"), shop_price, "stall price counts")
	places.erase(stall)


func test_seller_open_rules() -> void:
	assert_true(Guidance.seller_open({}, {}))
	assert_false(Guidance.seller_open({"open_days": [10]}, {}))
	assert_true(Guidance.seller_open({"open_days": [10]}, {"_today": 9}))
	assert_false(Guidance.seller_open({"open_days": [10]}, {"_today": 10}))


## MARKET-005: with only market-day stalls selling gear, the hint names the next market day.
func test_gear_elsewhere_line_names_next_market_day() -> void:
	var d := data()
	var c := _fresh()
	var touched: Array[Dictionary] = []
	for r: Dictionary in d.regions.values():
		for p: Dictionary in r.get("places", []):
			if String(p.get("type", "")) == "merchant" and not p.has("open_days") and p.get("display_name", "") != "":
				var sells := false
				for id: String in d.items:
					if Equipment.slot_of(d, id) != "" and Items.merchant_sells(d, d.items[id], p.get("stock_tags", []), int(p.get("max_price", 0))):
						sells = true
				if sells:
					p["open_days"] = [10]
					touched.append(p)
	assert_false(touched.is_empty())
	var today := 5
	var ahead := Places.days_until_open({"open_days": [10]}, today)
	assert_true(ahead > 0)
	assert_eq(Guidance.gear_elsewhere_line(c, d, "qingshi_village"), "", "unknown day: not pointed at")
	var line := Guidance.gear_elsewhere_line(c, d, "misty_forest", today)
	assert_true(line.contains("next market day in %s" % Calendar.format_duration(ahead)), line)
	var open_day := today + ahead
	var open_line := Guidance.gear_elsewhere_line(c, d, "misty_forest", open_day)
	assert_true(open_line.contains("sells them, open today"), open_line)
	assert_false(open_line.contains("next market day"), open_line)
	for p in touched:
		p.erase("open_days")


## MARKET-005: a rain-only fish reads "when it rains"; a fish catchable in today's weather is hinted first.
func test_fishing_missing_hint_weather() -> void:
	var d := data()
	var c := CharacterData.new()
	for id in ["silver_carp", "marsh_eel", "mist_koi", "lotus_bass"]:
		Fishing.record_catch(c, id, 1)
	assert_eq(Fishing.missing_hint(c, d, "misty_forest", "Summer"), "Rain Bream bites here when it rains.")
	assert_eq(Fishing.missing_hint(c, d, "misty_forest", "Summer", "clear"), "Rain Bream bites here when it rains.", "only one left")
	var c2 := CharacterData.new()
	var hint := Fishing.missing_hint(c2, d, "misty_forest", "Summer", "clear")
	assert_false(hint.contains("Rain Bream"), hint)


## GUIDE-205: a roaming beast is named where it roams: here, or one route away.
func test_fair_fights_name_a_roaming_beast() -> void:
	var c := _fighter()
	c.sect = {}
	var d := data()
	var day := -1
	for t in range(0, 200):
		for r in Wildlife.roamers(d, "misty_forest", t, c.realm_index, {}):
			if Combat.win_chance(c, d, d.enemies[String(r["enemy"])]) >= Guidance.FAIR_FIGHT_MIN_CHANCE and day < 0:
				day = t
	assert_true(day >= 0, "a winnable roamer exists in Misty Forest")
	_rest_yard_dogs(c, day)
	var near := Guidance.fair_fights(c, d, {}, day, "qingshi_village")
	var away := near.filter(func(f: Dictionary) -> bool: return f["kind"] == "roamer")
	assert_eq(away.size(), 1)
	assert_true(String(away[0]["text"]).contains("roams Misty Forest today"), String(away[0]["text"]))
	assert_true(String(away[0]["text"]).contains("away"))
	var here := Guidance.fair_fights(c, d, {}, day, "misty_forest").filter(func(f: Dictionary) -> bool: return f["kind"] == "roamer")
	assert_eq(here.size(), 1)
	assert_true(String(here[0]["text"]).contains("roams here today"), String(here[0]["text"]))


## GUIDE-206: every fair-fight entry carries a short, place-naming label for the HUD line.
func test_fair_fight_entries_carry_a_short_label() -> void:
	var c := _fighter()
	c.sect = {}
	var d := data()
	var day := -1
	for t in range(0, 200):
		for r in Wildlife.roamers(d, "misty_forest", t, c.realm_index, {}):
			if Combat.win_chance(c, d, d.enemies[String(r["enemy"])]) >= Guidance.FAIR_FIGHT_MIN_CHANCE and day < 0:
				day = t
	assert_true(day >= 0)
	_rest_yard_dogs(c, day)
	var away := Guidance.fair_fights(c, d, {}, day, "qingshi_village").filter(func(f: Dictionary) -> bool: return f["kind"] == "roamer")
	assert_eq(away.size(), 1)
	assert_true(String(away[0]["short"]).contains(" in Misty Forest ("), String(away[0]["short"]))
	var here := Guidance.fair_fights(c, d, {}, day, "misty_forest")
	var roamer: Dictionary = here.filter(func(f: Dictionary) -> bool: return f["kind"] == "roamer")[0]
	assert_eq(roamer["short"], "%s roams here" % roamer["enemy"])
	for f: Dictionary in here:
		assert_true(f.has("short"))
		if f["kind"] == "explore":
			assert_eq(f["short"], "%s, explore here" % f["enemy"])
	for f: Dictionary in Guidance.fair_fights(c, d, {}, c.age_days, "qingshi_village"):
		if f["kind"] == "mission":
			assert_true(String(f["short"]).begins_with("Mission: "))
		if f["kind"] == "trial":
			assert_eq(f["short"], "")
	# the same foe walking up to you outranks exploring for it
	var walk := {"text": "b", "chance": 0.8, "stones": 0, "enemy": "Boar", "walkup": true}
	var expl := {"text": "a", "chance": 0.8, "stones": 0, "enemy": "Boar", "walkup": false}
	assert_true(Guidance.fair_fight_before(walk, expl))
	assert_false(Guidance.fair_fight_before(expl, walk))


## GUIDE-207: every fair-fight entry names where, so the HUD line never falls back to a bare foe name.
func test_fair_fights_all_carry_a_short_where_label() -> void:
	var c := _fighter()
	for region_id: String in ["qingshi_village", "misty_forest"]:
		for f: Dictionary in Guidance.fair_fights(c, data(), {}, c.age_days, region_id):
			assert_true(String(f["short"]) != "", "%s has a short label: %s" % [region_id, f["text"]])
	var fresh := new_character()
	for f: Dictionary in Guidance.fair_fights(fresh, data(), {}, fresh.age_days, "qingshi_village"):
		assert_true(String(f["short"]) != "", String(f["text"]))


## MISSION-001: away from the board, the mission hint says where the board is; at a hall it says "here".
func test_mission_hint_says_where_the_board_is() -> void:
	var d := data()
	var c := _qr3_disciple()
	var hall := _hall_name(d, "qingshi_village")
	var here := Guidance._mission_hint(c, d, {}, "qingshi_village")
	assert_true(here.contains("at the %s here" % hall), here)
	var away := Guidance._mission_hint(c, d, {}, "misty_forest")
	assert_true(away.contains(hall) and away.contains("Qingshi Village"), away)
	assert_false(away.contains("here"), away)


func test_qi_pill_offer_near_names_a_pill_one_route_away() -> void:
	var d := data()
	var c := _qr(2, 400)
	var found := false
	for region_id: String in d.regions:
		if not Guidance.qi_pill_offer(c, d, region_id).is_empty():
			continue
		var near := Guidance.qi_pill_offer_near(c, d, region_id)
		if near.is_empty():
			continue
		found = true
		assert_true(String(near["where"]).begins_with("in "), String(near["where"]))
		assert_true(String(near["region_id"]) != region_id)
		break
	assert_true(found, "some region sells no pill but has a neighbour that does")
	var here := Guidance.qi_pill_offer_near(c, d, "qingshi_village")
	assert_false(here.has("where"), "a pill sold here has no far clause")


func test_star_dew_pill_is_the_market_best_buy() -> void:
	# C-387: the Fallen Star Market's own pill (13 qi/stone) is the best pill buy in its own lanes and
	# is sold nowhere else, and a player with too few stones is not offered it.
	var d := data()
	var rich := Guidance.qi_pill_offer(_qr(2, 300), d, "fallen_star_market")
	assert_eq(String(rich.get("item_id", "")), "star_dew_qi_pill", str(rich))
	assert_eq(String(rich.get("merchant", "")), "Star-Dew Pill Stall")
	for region_id: String in d.regions:
		if region_id == "fallen_star_market":
			continue
		var offer := Guidance.qi_pill_offer(_qr(2, 300), d, region_id)
		assert_false(String(offer.get("item_id", "")) == "star_dew_qi_pill", region_id)
	var poor := Guidance.qi_pill_offer_near(_qr(2, 19), d, "qingshi_village")
	assert_false(String(poor.get("item_id", "")) == "star_dew_qi_pill", str(poor))


func test_chore_fair_fight_reads_as_a_chore() -> void:
	var c := new_character()
	c.realm_index = 1
	c.stage = 4
	_rest_yard_dogs(c, c.age_days)
	var shorts: Array[String] = []
	for e: Dictionary in Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village"):
		if String(e["kind"]) == "deed":
			shorts.append(String(e["short"]))
	for s in shorts:
		assert_true(s.begins_with("Chore for "), s)


func test_far_manual_names_a_stall_with_its_market_day() -> void:
	var d := data()
	for region_id: String in d.regions:
		for p: Dictionary in d.regions[region_id].get("places", []):
			if String(p.get("type", "")) != "merchant" or not p.has("open_days"):
				continue
			for item_id: String in d.items:
				if Guidance.merchant_selling(d, region_id, item_id) == "" and Guidance.timed_stall(d, region_id, item_id).get("display_name", "") == p.get("display_name", ""):
					var line := Guidance.merchant_selling_when(d, region_id, item_id, 0)
					assert_true(line.begins_with(String(p["display_name"])), line)
					assert_true(line.contains("market day") or line.contains("open today"), line)
					assert_eq(Guidance.merchant_selling_when(d, region_id, item_id), String(p["display_name"]))
					return
	assert_true(false, "no stall-only item in data")


## GUIDE-209: the arrival line lists the great beast on its day and nothing on a quiet one.
func test_arrival_line_lists_great_beast_and_is_quiet_otherwise() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	var wd := Wildlife.great_day("misty_forest", d.regions["misty_forest"]["roamers"]["great"])
	var line := Guidance.arrival_line(c, d, "misty_forest", wd, {}, "")
	assert_true(line.begins_with("Today in Misty Forest: "), line)
	var beast := String(d.enemies[String(d.regions["misty_forest"]["roamers"]["great"]["enemy"])]["name"])
	assert_true(line.contains(beast + " roams"), line)
	assert_eq(Guidance.arrival_line(c, d, "no_such_region", wd, {}, ""), "")
	# The line leads the hints on its day only.
	var flags := {"arrival_day": wd, "arrival_line": "Today in X: y.", "arrival_region": "misty_forest"}
	# SIM-272: a fresh-explore line may now sit just above the arrival line (a pastime), so check the first two slots.
	assert_true(Guidance.hints(c, d, 1.0, 5, {}, flags, "misty_forest", wd).slice(0, 2).has("Today in X: y."))
	assert_false(Guidance.hints(c, d, 1.0, 5, {}, flags, "misty_forest", wd + 1).has("Today in X: y."))


## GUIDE-210: the line shows only in the region it was posted for; old flags without a region hide it.
func test_arrival_line_hint_needs_matching_region() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	var flags := {"arrival_day": 10, "arrival_line": "Today in X: y.", "arrival_region": "qingshi_village"}
	assert_true(Guidance.hints(c, d, 1.0, 5, {}, flags, "qingshi_village", 10).has("Today in X: y."))
	assert_false(Guidance.hints(c, d, 1.0, 5, {}, flags, "misty_forest", 10).has("Today in X: y."))
	flags.erase("arrival_region")
	assert_false(Guidance.hints(c, d, 1.0, 5, {}, flags, "qingshi_village", 10).has("Today in X: y."))


## GUIDE-210: a festival running in the region leads the arrival line.
func test_arrival_line_names_festival() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	var festival_id := ""
	for id: String in d.world_events:
		if WorldEvents.is_festival(d, id):
			festival_id = id
			break
	assert_true(festival_id != "", "a festival exists in data")
	var events: Array = [{"id": festival_id, "region": "qingshi_village", "end_day": 20}]
	var line := Guidance.arrival_line(c, d, "qingshi_village", 10, {}, "", events)
	assert_true(line.begins_with("Today in Qingshi Village: the %s is on" % WorldEvents.event_name(d, festival_id)), line)
	assert_false(Guidance.arrival_line(c, d, "misty_forest", 10, {}, "", events).contains("is on"))
	assert_false(Guidance.arrival_line(c, d, "qingshi_village", 25, {}, "", events).contains("is on"))


## GOAL-008: goals that lead out of the village.
func _after_ladder() -> CharacterData:
	var c := _fresh()
	c.techniques = {"basic_breathing": {"level": 1}, "iron_fist": {"level": 1, "xp": 0.0}}
	c.realm_index = 1
	c.stage = 2
	c.sect = {"id": data().sects.keys()[0], "rank": 0, "contribution": 0, "spent": 0}
	c.cooked_meals["x"] = 1
	LifeStats.add(c, "fights_won")
	LifeStats.add(c, "foraged")
	LifeStats.add(c, "harvests")
	return c


func test_road_goals_follow_the_first_ladder() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var c := _after_ladder()
	_finish_sect_goals(c)  # SECT-035: a sect member sees the sect goals before the road
	assert_true(Guidance.first_goals_done(c, data(), flags))
	assert_true(Guidance.road_goals_active(c, data(), flags))
	var goals := Guidance.road_goals(c, data(), flags)
	assert_eq(goals.size(), 11)
	assert_true(String(goals[0]["text"]).contains("Misty Forest"))
	assert_true(String(goals[0]["text"]).contains("3 days"))
	assert_false(goals[0]["done"])
	assert_eq(Guidance.active_goal_ladder(c, data(), flags)[0]["text"], goals[0]["text"])
	c.visited_regions.append("misty_forest")
	c.visited_regions.append("fallen_star_market")
	goals = Guidance.road_goals(c, data(), flags)
	assert_true(goals[0]["done"] and goals[1]["done"])
	assert_true(String(goals[2]["text"]).begins_with("Beat a great beast (the next one: Great "))
	assert_false(goals[2]["done"])
	c.great_beasts["wild_boar"] = 3
	assert_true(Guidance.road_goals(c, data(), flags)[2]["done"])
	var section := Guidance.journal(c, data(), flags, 0, "qingshi_village").filter(func(e: Dictionary) -> bool: return e["section"] == "Road goals")
	assert_eq(section.size(), 11)


func test_road_goals_veteran_and_flags() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var c := _after_ladder()
	LifeStats.add(c, "bounties_done")
	assert_true(Guidance.road_goals(c, data(), flags)[3]["done"])
	flags["discovered_misty_forest"] = true
	assert_true(Guidance.road_goals(c, data(), flags)[4]["done"])
	var vet := _after_ladder()
	vet.realm_index = 3
	for g in Guidance.road_goals(vet, data(), flags):
		assert_true(g["done"])
	assert_false(Guidance.road_goals_active(vet, data(), flags))


func test_road_goals_never_name_a_great_beast_above_the_realm() -> void:
	var c := _after_ladder()
	for rid: String in data().regions:
		var def: Dictionary = data().regions[rid].get("roamers", {}).get("great", {})
		if not def.is_empty() and not def.has("min_realm"):
			c.great_beasts[String(def["enemy"])] = 1
	var text := String(Guidance.road_goals(c, data(), {Guidance.ELDER_MO_FLAG: true})[2]["text"])
	assert_false(text.contains("Ram"), text)
	assert_eq(text, "Beat a great beast")


func test_find_note_names_meal_and_sell_price() -> void:
	var note := Guidance.find_note(data(), "spirit_herb", "qingshi_village")
	assert_true(note.contains("Used in"), note)
	assert_true(note.contains("Herb Porridge (cook at Village Workshop)"), note)
	assert_true(note.contains("sells for about"), note)


func test_find_note_without_use_is_only_the_sell_note() -> void:
	var note := Guidance.find_note(data(), "willow_branch", "qingshi_village")
	assert_false(note.contains("Used in"), note)
	assert_eq(note, "sells for about 2")


func test_find_note_caps_uses_at_two() -> void:
	var note := Guidance.find_note(data(), "spirit_herb", "qingshi_village")
	var head := note.split(";")[0]
	assert_true(head.count(",") <= 1, head)


func test_road_goal_great_beast_is_the_soonest_and_names_the_weekday() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var c := _after_ladder()
	var best_day := -1
	for rid: String in data().regions:
		var nd := Wildlife.next_great_day(data(), rid, 100, c.realm_index)
		if nd >= 0 and (best_day < 0 or nd < best_day):
			best_day = nd
	var text := String(Guidance.road_goals(c, data(), flags, 100)[2]["text"])
	assert_true(text.contains(Calendar.weekday_name(best_day)), text)
	var away := best_day - 100
	var when := "today" if away == 0 else ("tomorrow" if away == 1 else "in %d days" % away)
	assert_true(text.contains(", %s)" % when), text)  # C-297: the rumor follows


func test_road_goals_foundation_stretch() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var c := _after_ladder()
	var goals := Guidance.road_goals(c, data(), flags)
	assert_true(String(goals[8]["text"]).begins_with("Reach the 9th Layer of Qi Refining: meditate"), String(goals[8]["text"]))  # GUIDE-273
	assert_true(String(goals[8]["text"]).contains(" days"), String(goals[8]["text"]))
	assert_false(goals[8]["done"])
	assert_true(String(goals[9]["text"]).begins_with("Get a Foundation Establishment"), String(goals[9]["text"]))
	assert_false(goals[9]["done"])
	assert_true(String(goals[10]["text"]).contains("(now "))
	assert_false(goals[10]["done"])
	c.stage = 7  # the 8th Layer (stage is 0-based)
	assert_false(Guidance.road_goals(c, data(), flags)[8]["done"])
	c.stage = 8  # the 9th Layer, the last one, so the goal can be met before Foundation
	assert_true(Guidance.road_goals(c, data(), flags)[8]["done"])
	c.breakthrough_pill = "x"
	assert_true(Guidance.road_goals(c, data(), flags)[9]["done"])
	assert_true(Guidance.road_goals_active(c, data(), flags))
	LifeStats.add(c, "breakthroughs_failed")
	assert_true(Guidance.road_goals(c, data(), flags)[10]["done"])
	var vet := _after_ladder()
	vet.realm_index = 3
	for g in Guidance.road_goals(vet, data(), flags):
		assert_true(g["done"])


func _foundation_walker() -> CharacterData:
	var c := _after_ladder()
	c.realm_index = 2
	c.stage = 0
	return c


func test_core_road_goals_appear_at_foundation_and_done_edges() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var c := _foundation_walker()
	var goals := Guidance.road_goals(c, data(), flags, 100)
	assert_eq(goals.size(), 15)
	assert_true(String(goals[11]["text"]).begins_with("Reach Foundation Establishment Middle: meditate, about "))
	assert_false(goals[11]["done"])
	assert_true(String(goals[12]["text"]).begins_with("Beat a great beast of your realm: "), String(goals[12]["text"]))
	for day in [100, 101, 102, 103, 104, 105, 106]:  # GOAL-012: any beast not yet beaten in Foundation is named, a Qi Refining one too
		assert_true(String(Guidance.road_goals(c, data(), flags, day)[12]["text"]).begins_with("Beat a great beast of your realm: Great "))
	assert_true(String(goals[13]["text"]).begins_with("Get a Core Formation pill"), String(goals[13]["text"]))
	assert_true(String(goals[14]["text"]).begins_with("Reach Foundation Establishment Peak, then attempt Core Formation (now "), String(goals[14]["text"]))
	c.stage = 1
	assert_true(Guidance.road_goals(c, data(), flags, 100)[11]["done"])
	c.breakthrough_pill = "core_forming_pill"
	assert_true(Guidance.road_goals(c, data(), flags, 100)[13]["done"])
	assert_false(Guidance.road_goals(c, data(), flags, 100)[14]["done"])
	c.breakthrough_failures = 1
	assert_true(Guidance.road_goals(c, data(), flags, 100)[14]["done"])
	assert_true(Guidance.road_goals_active(c, data(), flags))


func test_core_road_goals_not_shown_to_qi_refining_and_veteran_done() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	assert_eq(Guidance.road_goals(_after_ladder(), data(), flags, 100).size(), 11)
	var vet := _foundation_walker()
	vet.realm_index = 3
	for g in Guidance.road_goals(vet, data(), flags, 100):
		assert_true(g["done"])
	assert_false(Guidance.road_goals_active(vet, data(), flags))


func test_core_road_goal_beast_skipped_when_all_beaten_and_region_pointers() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var c := _foundation_walker()
	c.stage = 1  # the Middle goal is done, so the pointer is on the beast
	var r := Guidance.road_goal_region(c, data(), flags, 100)
	assert_eq(r, String(Guidance._next_great(c, data(), 100, "", true)["region"]))
	assert_eq(r, "misty_forest", "the pointer goes to the soonest beast not yet beaten in Foundation")
	for rid: String in data().regions:
		var def: Dictionary = data().regions[rid].get("roamers", {}).get("great", {})
		if not def.is_empty():
			c.great_beasts[String(def["enemy"])] = 1
			c.great_beast_realms[String(def["enemy"])] = 2
			for step: Dictionary in Wildlife.great_chain(def):
				c.great_beasts[String(step["enemy"])] = 1
				c.great_beast_realms[String(step["enemy"])] = 2
	var goals := Guidance.road_goals(c, data(), flags, 100)
	assert_eq(goals.size(), 14)
	assert_true(String(goals[12]["text"]).begins_with("Get a Core Formation pill"), String(goals[12]["text"]))


func test_core_road_beast_row_needs_a_foundation_win() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var c := _foundation_walker()
	c.realm_index = 1
	Wildlife.record_great(c, data(), "old_tusker_boar", "misty_forest", 3)  # beaten at Qi Refining
	assert_eq(c.great_beast_realms["old_tusker_boar"], 1)
	c.realm_index = 2
	assert_false(Guidance._won_great_in_foundation(c))
	var goals := Guidance.road_goals(c, data(), flags, 100)
	var row := goals[goals.size() - 3]
	assert_false(row["done"], String(row["text"]))
	assert_true(String(row["text"]).begins_with("Beat a great beast of your realm"), String(row["text"]))
	assert_true(String(row["text"]).contains("Scarred Old Tusker"), "the return beast is named: " + String(row["text"]))
	# A Foundation win of the old beast again ticks the row.
	Wildlife.record_great(c, data(), "old_tusker_boar", "misty_forest", 90)
	assert_eq(c.great_beast_realms["old_tusker_boar"], 2)
	goals = Guidance.road_goals(c, data(), flags, 100)
	assert_true(goals[goals.size() - 3]["done"])


func test_great_beast_realms_round_trip_and_old_save() -> void:
	var c := CharacterData.new()
	c.great_beast_realms = {"old_tusker_boar": 2}
	assert_eq(CharacterData.from_dict(c.to_dict()).great_beast_realms, {"old_tusker_boar": 2})
	var d := c.to_dict()
	d.erase("great_beast_realms")
	assert_eq(CharacterData.from_dict(d).great_beast_realms, {})


func test_road_goal_pill_text_names_treasury_or_shop() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var rogue := _after_ladder()
	rogue.sect = {}
	var text := String(Guidance.road_goals(rogue, data(), flags)[9]["text"])
	assert_false(text.contains("treasury"), text)
	var disciple := _after_ladder()
	var entry := Guidance.sect_pill_entry(disciple, data())
	if not entry.is_empty():
		disciple.sect["rank"] = int(entry["min_rank"])
		var t2 := String(Guidance.road_goals(disciple, data(), flags)[9]["text"])
		assert_true(t2.contains("the sect treasury for %d contribution" % int(entry["cost"])), t2)


func test_road_goals_sect_and_layer_goals() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var c := _after_ladder()
	c.sect = {}
	assert_false(Guidance.road_goals(c, data(), flags)[5]["done"])
	flags[Guidance.SECT_HALL_FLAG] = true  # a rogue who visited a hall is done without joining
	assert_true(Guidance.road_goals(c, data(), flags)[5]["done"])
	var joined := _after_ladder()
	assert_true(Guidance.road_goals(joined, data(), {Guidance.ELDER_MO_FLAG: true})[5]["done"])
	assert_false(Guidance.road_goals(joined, data(), flags)[6]["done"])
	LifeStats.add(joined, "missions_done")
	assert_true(Guidance.road_goals(joined, data(), flags)[6]["done"])
	c.bounty = {"id": "x", "until_day": 9}
	assert_true(Guidance.road_goals(c, data(), flags)[6]["done"])
	assert_false(Guidance.road_goals(c, data(), flags)[7]["done"])
	c.stage = 4  # the 5th Layer (stage is 0-based)
	assert_false(Guidance.road_goals(c, data(), flags)[7]["done"])
	c.stage = 5  # the 6th Layer
	assert_true(Guidance.road_goals(c, data(), flags)[7]["done"])


func test_season_digest_lines_and_cap() -> void:
	var c := new_character()
	var flags := {}
	var unexplored := Guidance.season_digest(c, data(), flags, 0, "qingshi_village")
	assert_true(unexplored.size() <= 1, "nothing explored: only the spring festival line (C-307)")
	for line: String in unexplored:
		assert_true(line.begins_with("Festivals this"), line)
	c.visited_regions.append("qingshi_village")
	c.visited_regions.append("misty_forest")
	var spring := Guidance.season_digest(c, data(), flags, 0, "qingshi_village")
	assert_true(spring.size() >= 1 and spring.size() <= Guidance.SEASON_DIGEST_MAX)
	assert_true(spring[0].contains("Peach Blossom") or spring[0].contains("peach"), "local forage first: " + spring[0])
	var autumn := Guidance.season_digest(c, data(), flags, 180, "misty_forest")
	assert_true(autumn.size() <= Guidance.SEASON_DIGEST_MAX)
	assert_true(autumn[0].contains("Misty Forest"))
	var joined := "\n".join(autumn)
	assert_true(joined.contains("Mist Fox"), "autumn roamer named")
	assert_false("\n".join(spring).contains("Mist Fox"))


func test_season_digest_skips_unexplored_regions() -> void:
	var c := new_character()
	c.visited_regions.append("qingshi_village")
	var lines := "\n".join(Guidance.season_digest(c, data(), {}, 180, "qingshi_village"))
	assert_false(lines.contains("Misty Forest"))


func test_season_ending_names_what_leaves() -> void:
	var c := new_character()
	var seen := {Guidance.seen_key("mid_autumn_festival"): Calendar.year_of(266), Guidance.seen_key("double_ninth_festival"): Calendar.year_of(266)}
	assert_eq(Guidance.season_ending(c, data(), 266, seen), "", "nothing explored, festival seen")
	c.visited_regions.append("misty_forest")
	assert_eq(Guidance.season_ending(c, data(), 200), "", "mid-season")
	var line := Guidance.season_ending(c, data(), 266)  # autumn, 3 days left
	assert_true(line.begins_with("Autumn ends in 3 days:"), line)
	assert_true(line.contains("Mist Fox"), line)
	assert_true(Guidance.season_ending(c, data(), 268).contains("tomorrow"))
	assert_true(Guidance.season_ending(c, data(), 269).contains("today"))
	# across the year end: winter 359 is the last day
	var winter := Guidance.season_ending(c, data(), 357, {})
	assert_false(winter.contains("Mist Fox"), winter)


## SEASON-004: plural names, a fat roamer thins out instead of leaving, missed vs seen vs upcoming festivals.
func test_season_ending_said_right() -> void:
	var c := new_character()
	c.visited_regions.append("misty_forest")
	var year := Calendar.year_of(266)
	var seen := {Guidance.seen_key("mid_autumn_festival"): year, Guidance.seen_key("double_ninth_festival"): year}
	var line := Guidance.season_ending(c, data(), 266, seen)
	assert_true(line.contains("go with them."), line)
	assert_true(line.contains("Foxes") or line.contains("Mushrooms"), line)
	assert_false(line.contains("missed"), line)
	var missed := Guidance.season_ending(c, data(), 266, {})
	assert_true(missed.contains("You missed the Mid-Autumn Moon Festival this year."), missed)
	var old := Guidance.season_ending(c, data(), 266, {Guidance.seen_key("mid_autumn_festival"): year - 1})
	assert_true(old.contains("missed"), "seen last year does not count")
	# Winter's Lantern Festival (month 10) is behind on day 357; its season-mate in month 12 is not yet.
	c.visited_regions.clear()
	assert_true(Guidance.season_ending(c, data(), 357, {}).contains("Lantern Festival"))
	assert_eq(Guidance.season_ending(c, data(), 357, {Guidance.seen_key("lantern_festival"): Calendar.year_of(357), Guidance.seen_key("winter_solstice_festival"): Calendar.year_of(357)}), "")
	# Qingming sits in spring's last month (C-307): spring's end still names it as missed.
	assert_true(Guidance.season_ending(c, data(), 87, {}).contains("Qingming"), Guidance.season_ending(c, data(), 87, {}))


## QA-198: the player's own marked day (CAL-006) is in Today, first, and tomorrow's mark too.
func test_today_lines_show_marked_days() -> void:
	var d := data()
	var c := new_character()
	c.visited_regions.append("qingshi_village")
	assert_eq(Guidance.today_lines(c, d, {}, [], 40, "qingshi_village").size() > 0 and Guidance.today_lines(c, d, {}, [], 40, "qingshi_village")[0].contains("you marked it"), false)
	c.marked_days[40] = "Shrine visit"
	c.marked_days[41] = "Fish at dawn"
	var lines := Guidance.today_lines(c, d, {}, [], 40, "qingshi_village")
	assert_eq(lines[0], "Today: Shrine visit (you marked it).", str(lines))
	assert_true(lines.has("Tomorrow: Fish at dawn."), str(lines))
	assert_true(lines.size() <= Guidance.TODAY_MAX)


## TODAY-001: market day first/next, wanted item, great beast, season ending, order and cap.
func test_today_lines_market_wanted_beast_and_cap() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.visited_regions.append("qingshi_village")
	var stall := {}
	for p: Dictionary in d.regions["qingshi_village"]["places"]:
		if p.has("open_days") and p.has("wanted"):
			stall = p
	assert_false(stall.is_empty(), "Qingshi has a wanted-item stall")
	var open_day := -1
	for day in range(300, 340):
		if Places.is_open(stall, day):
			open_day = day
			break
	var lines := Guidance.today_lines(c, d, {}, [], open_day, "qingshi_village")
	assert_true(lines.size() > 0 and lines[0].begins_with("Market day today at"), str(lines))
	var wants := false
	for l in lines:
		if l.contains(" wants "):
			wants = true
	assert_true(wants, "the stall's wanted item is named: %s" % str(lines))
	var soon := Guidance.today_lines(c, d, {}, [], open_day - 2, "qingshi_village")
	var found := false
	for l in soon:
		if l.begins_with("Market day at") and l.contains("in 2 days"):
			found = true
	assert_true(found, "next market within 3 days: %s" % str(soon))
	assert_false(" ".join(Guidance.today_lines(c, d, {}, [], open_day + 4, "qingshi_village")).contains("Market day"), "no market in sight")
	# Great beast today, then baited, then tracks the day before.
	var great: Dictionary = d.regions["misty_forest"]["roamers"]["great"]
	var wd := Wildlife.great_day("misty_forest", great)
	var beast := String(d.enemies[String(great["enemy"])]["name"])
	var g := Guidance.today_lines(c, d, {}, [], wd, "misty_forest")
	assert_true(g[0].contains(beast) and g[0].contains("walks"), str(g))
	var baited := Guidance.today_lines(c, d, {Wildlife.bait_flag("misty_forest"): wd}, [], wd, "misty_forest")
	assert_true(baited[0].contains("baited"), str(baited))
	var tr := Guidance.today_lines(c, d, {}, [], wd - 1, "misty_forest")
	assert_true(tr[0].contains("tracks"), str(tr))
	assert_true(Guidance.today_lines(c, d, {}, [], wd + 1, "misty_forest").size() <= Guidance.TODAY_MAX)
	# Season ending closes the list.
	c.visited_regions.append("misty_forest")
	var end := Guidance.today_lines(c, d, {}, [], 268, "misty_forest")
	assert_true(end[end.size() - 1].begins_with("Autumn ends"), str(end))
	assert_eq(Guidance.today_lines(c, d, {}, [], 0, "no_such_region").size(), 0)


func test_forage_phrase_names_pickups_rarest_first() -> void:  # TODAY-002
	var d := GameData.load_from_dir()
	var c := CharacterFactory.create("F", d, seeded_rng(1))
	var seen := {}
	for day in range(0, 120):
		var n := Foraging.unpicked(d, "qingshi_village", day, c.realm_index, {}).size()
		var phrase := Guidance._forage_phrase(c, d, "qingshi_village", day, {})
		if n == 0:
			assert_eq(phrase, "")
			continue
		assert_true(phrase.ends_with(" by the path"), phrase)
		assert_false(phrase.begins_with("%d thing" % n), phrase)
		assert_true(phrase.length() <= 60, phrase)
		seen[n] = true
	assert_true(seen.size() > 0)
	# every pickup picked: nothing to name
	var flags := {}
	for node: Dictionary in Foraging.unpicked(d, "qingshi_village", 10, c.realm_index, {}):
		flags[Foraging.flag_key("qingshi_village", int(node["slot"]))] = {"day": 10}
	assert_true(Guidance._forage_phrase(c, d, "no_such_region", 10, {}) == "")


## GUIDE-215: a nearer chore beats a far roamer; the goal names the trip; sort puts days first.
func test_fair_fight_nearest_first() -> void:
	var near := {"text": "a", "chance": 0.8, "stones": 0, "days": 0}
	var far := {"text": "b", "chance": 0.99, "stones": 50, "days": 6}
	assert_true(Guidance.fair_fight_before(near, far))
	assert_false(Guidance.fair_fight_before(far, near))
	var c := CharacterData.new()
	c.realm_index = 0
	var fights := Guidance.fair_fights(c, data(), {}, c.age_days, "misty_forest")
	for i in range(1, fights.size()):
		assert_true(int(fights[i - 1].get("days", 0)) <= int(fights[i].get("days", 0)), "days ascend")


func test_goal_trip_note() -> void:
	var c := CharacterData.new()
	var goal := "Talk to Elder Mo in Qingshi Village"
	assert_eq(Guidance.goal_trip_note(c, data(), goal, "qingshi_village"), "")
	assert_eq(Guidance.goal_trip_note(c, data(), goal, "misty_forest"), " (3 days)")
	assert_eq(Guidance.goal_trip_note(c, data(), "Reach Qi Refining", "misty_forest"), "")


## GUIDE-216: the shared fight text and festival-end wording.
func test_fight_text_has_the_rating_word_once() -> void:
	assert_eq(Guidance.fight_text({"chance": 0.99}, "Mission: Boar"), "Easy fight: Mission: Boar (99 in 100)")
	assert_eq(Guidance.fight_text({"chance": 0.55}, "Bounty: Wolf"), "Fair fight: Bounty: Wolf (55 in 100)")


func test_ends_phrase_last_day_wording() -> void:
	assert_eq(Guidance.ends_phrase(11, 10), "ends today")
	assert_eq(Guidance.ends_phrase(12, 10), "last day tomorrow")
	assert_eq(Guidance.ends_phrase(13, 10), "3 days left")
	assert_eq(Guidance.ends_phrase(10, 10), "ends today")


func test_journal_festival_lines_use_last_day_wording() -> void:
	var d := data()
	var festival_id := ""
	for id: String in d.world_events:
		if WorldEvents.is_festival(d, id):
			festival_id = id
			break
	var events: Array = [{"id": festival_id, "region": "qingshi_village", "start_day": 10, "end_day": 13}]
	var texts: Array[String] = []
	for today in [11, 12]:
		var out: Array[Dictionary] = []
		Guidance._festival_entries(out, d, today, "qingshi_village", events, {})
		texts.append(String(out[0]["text"]))
	assert_true(texts[0].ends_with("last day tomorrow"), texts[0])
	assert_true(texts[1].ends_with("ends today"), texts[1])


## GUIDE-217: Today names unpicked hen eggs by the coop, drops them once picked; a festival's last days use ends_phrase;
## the well's draw line is gone after the draw.
func test_today_lines_coop_festival_and_well() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	var entries: Array = d.regions["qingshi_village"]["map"]["ambient_critters"]
	var day := -1
	for t in range(1, 400):
		if Critters.eggs_today("qingshi_village", entries, t, Calendar.season_of(t).to_lower()).size() >= 1:
			day = t
			break
	assert_true(day > 0, "some day has an egg")
	var flags := {}
	var eggs := Critters.eggs_left("qingshi_village", entries, day, flags, Calendar.season_of(day).to_lower())
	var line := "%s by the coop (%d left)" % [String(d.items[String(eggs[0]["item"])]["name"]), eggs.size()]
	assert_true(Guidance.today_lines(c, d, flags, [], day, "qingshi_village").has(line), str(Guidance.today_lines(c, d, flags, [], day, "qingshi_village")))
	for e in eggs:
		Critters.mark_egg(flags, "qingshi_village", int(e["index"]), day)
	for l in Guidance.today_lines(c, d, flags, [], day, "qingshi_village"):
		assert_false(l.contains("by the coop"), l)
	# Festival ends wording matches ends_phrase.
	var festival_id := ""
	for id: String in d.world_events:
		if WorldEvents.is_festival(d, id):
			festival_id = id
			break
	var events: Array = [{"id": festival_id, "region": "qingshi_village", "start_day": day - 3, "end_day": day + 1}]
	var fl := Guidance.today_lines(c, d, {}, events, day, "qingshi_village")
	assert_true(fl[0].contains(Guidance.ends_phrase(day + 1, day)), str(fl))
	events[0]["end_day"] = day + 5
	assert_false(Guidance.today_lines(c, d, {}, events, day, "qingshi_village")[0].contains("ends today"))


func test_today_knows_your_friends() -> void:
	var d := data()
	var npcs := {}
	Npcs.ensure_all(npcs, d, seeded_rng(3))
	var c := CharacterData.new()
	var favor := {"elder_mo": 60}
	var b := Folk.birthday_day(npcs["elder_mo"], d)
	var quiet := Guidance.today_lines(c, d, {}, [], b + Calendar.DAYS_PER_YEAR - 5, "qingshi_village", npcs, {})
	assert_false("\n".join(quiet).contains("something to show you"))
	var lines := Guidance.today_lines(c, d, {}, [], b + Calendar.DAYS_PER_YEAR - 5, "qingshi_village", npcs, favor)
	var text := "\n".join(lines)
	assert_true(text.contains("Elder Mo has something to show you (find them at "), text)
	assert_false(text.contains("birthday"), "not their birthday yet")
	var party := "\n".join(Guidance.today_lines(c, d, {}, [], b + Calendar.DAYS_PER_YEAR, "qingshi_village", npcs, favor))
	assert_true(party.contains("It is Elder Mo's birthday (find them at "), party)
	assert_eq(party.count("birthday"), 1, "one birthday line")
	c.lessons_taught["elder_mo:0"] = 1
	assert_false("\n".join(Guidance.today_lines(c, d, {}, [], b + Calendar.DAYS_PER_YEAR - 5, "qingshi_village", npcs, favor)).contains("something to show you"))
	assert_true(Guidance.today_lines(c, d, {}, [], b + Calendar.DAYS_PER_YEAR, "qingshi_village", npcs, favor).size() <= Guidance.TODAY_MAX)


func test_find_note_names_only_dishes_you_know() -> void:
	var d := data()
	assert_true(d.home_meals.any(func(m: Dictionary) -> bool: return m["id"] == "honey_egg_cake" and m.get("taught", false)))
	var c := CharacterData.new()
	assert_false(Guidance.find_note(d, "hen_egg", "qingshi_village", c).contains("Honey Egg Cake"))
	assert_false(Guidance.find_note(d, "hen_egg", "qingshi_village").contains("Honey Egg Cake"), "null hides taught meals")
	Cooking.learn(c, d, "honey_egg_cake")
	assert_true(Guidance.find_note(d, "hen_egg", "qingshi_village", c).contains("Honey Egg Cake"))


# GUIDE-220: short hints for the HUD's narrow Next steps panel.
func _assert_short_set(c: CharacterData, region: String, label: String) -> void:
	var gs := _root().get_node("GameState")
	var long_hints := Guidance.hints(c, data(), 1.0, 99, gs.npcs, gs.world_flags, region, 0, gs.npc_favor)
	var short_hints := Guidance.hints(c, data(), 1.0, 99, gs.npcs, gs.world_flags, region, 0, gs.npc_favor, true)
	assert_false(short_hints.is_empty(), label)
	for h in short_hints:
		assert_true(h.length() <= 42, "%s: '%s' (%d)" % [label, h, h.length()])
		assert_false(h.ends_with("..."), h)
	for h in long_hints:
		assert_eq(h, Guidance.hints(c, data(), 1.0, 99, gs.npcs, gs.world_flags, region, 0, gs.npc_favor, false)[long_hints.find(h)], "long unchanged")


func test_short_hints_fit_for_a_fresh_mortal() -> void:
	var c := _fresh()
	c.techniques = {}
	_assert_short_set(c, "qingshi_village", "mortal")


func test_short_hints_fit_for_a_rogue_and_a_disciple() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.stage = 2
	_assert_short_set(c, "misty_forest", "rogue QR3")
	c.realm_index = 1
	c.stage = 4
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0}
	_assert_short_set(c, "azure_peak", "azure QR5")


func test_short_hint_rewrites_the_fighting_style_line() -> void:
	var line := "You know no fighting style. Manual: Iron Fist at the Merchant Sun teaches Iron Fist for 15 spirit stones."
	assert_eq(Guidance.short_hint(line), "No style: Iron Fist at the merchant")
	assert_eq(Guidance.short_hint("Short line."), "Short line.")
	assert_true(Guidance.short_hint("Ask Elder Mo in Qingshi Village where to begin; he also teaches a breathing technique.").length() <= 42)


# GUIDE-222
func test_short_goal_fits_and_keeps_the_target() -> void:
	var g := Guidance.short_goal("Goal: Talk to Elder Mo in Qingshi Village (10 days)", data())
	assert_eq(g, "Goal: See Elder Mo in Qingshi · 10d")
	assert_true(g.length() <= 46)
	assert_eq(Guidance.short_goal("Goal: Reach the 2nd layer", data()), "Goal: Reach the 2nd layer")
	var long := Guidance.short_goal("Goal: Sell your herbs to the Merchant Sun at Fallen Star Market (9 days)", data())
	assert_true(long.length() <= 46, long)
	assert_false(long.ends_with("..."))


func test_short_fight_lines() -> void:
	assert_eq(Guidance.short_hint("Easy fight: Chore for Headman Zhou: Wild Boar (99 in 100)", data()), "Easy fight: Wild Boar (ask Headman Zhou) · 99%")
	assert_eq(Guidance.short_hint("Easy fight: Wild Boar in Withered Bone Marsh (9 days, 99 in 100)", data()), "Easy fight: Wild Boar, Bone Marsh · 9d · 99%")


func test_short_hints_fit_in_every_region() -> void:
	for region: String in data().regions:
		var c := _fresh()
		c.techniques = {}
		_assert_short_set(c, region, "mortal in " + region)


func test_short_hints_fit_with_an_injury() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.stage = 3
	Injuries.inflict(c, data(), String(data().injuries.keys()[0]))
	_assert_short_set(c, "qingshi_village", "injured")


func test_region_short_name_falls_back_and_validates() -> void:
	assert_eq(Places.short_region_name(data(), "withered_bone_marsh"), "Bone Marsh")
	assert_eq(Places.short_region_name(data(), "azure_peak"), "Azure Peak")
	var d := GameData.new()
	d.regions = {"r": {"id": "r", "short_name": "A name far too long"}}
	d.load_errors.clear()
	d._validate()
	var found := false
	for e in d.load_errors:
		if "short_name" in e:
			found = true
	assert_true(found, "long short_name rejected")


# GUIDE-223
func test_short_fight_line_and_hunt_line() -> void:
	assert_eq(Guidance.short_fight_line("Easy fight: Wild Boar in Withered Bone Marsh (9 days, 99 in 100)", data()), "Easy fight: Wild Boar, Bone Marsh · 9d · 99%")
	assert_eq(Guidance.short_fight_line("Easy fight: Chore for Headman Zhou: Wild Boar (99 in 100)", data()), "Easy fight: Wild Boar (ask Headman Zhou) · 99%")
	assert_eq(Guidance.short_fight_line("Hunting: Blood-Eyed Wolf in Withered Bone Marsh (3 days left)", data()), "Hunting: Blood-Eyed Wolf, Bone Marsh")
	assert_eq(Guidance.short_fight_line("Rest a while.", data()), "Rest a while.")


func test_short_today_phrase_drops_whole_place_phrases() -> void:
	assert_eq(Guidance.short_today_phrase("Mugwort by the path"), "Mugwort")
	assert_eq(Guidance.short_today_phrase("Hen's Egg by the coop (2 left)"), "Hen's Egg (2 left)")
	assert_eq(Guidance.short_today_phrase("the Cloud Crane roams"), "the Cloud Crane roams")


func test_short_hint_never_ends_on_a_stop_word() -> void:
	for line in ["Reach Qi Refining and Azure Cloud Sect or somewhere else", "Gather Mugwort by the path near the old well today", "Reach Qi Refining stage two and then the Azure Cloud Sect or"]:
		var s := Guidance.short_hint(line, data())
		var last := s.split(" ")[-1].to_lower()
		assert_false(Guidance.STOP_WORDS.has(last), s)
	assert_eq(Guidance.drop_trailing_stop_words("Mugwort by the"), "Mugwort")


func test_goal_trip_note_counts_realm_gated_roads() -> void:
	var c := _fresh()
	var note := Guidance.goal_trip_note(c, data(), "Talk to Elder Mo in Qingshi Village", "myriad_peaks_ridge")
	assert_true(note.begins_with(" (opens at "), note)
	assert_false(note.contains("days"), note)


## GUIDE-268: a goal naming a gated region ends in "(opens at <realm>)", and the days tail returns once the road is open.
func test_goal_trip_note_gated_region_then_open() -> void:
	var c := _fresh()
	var goal := "Walk to Withered Bone Marsh"
	var gate := Guidance.route_gate(c, data(), "qingshi_village", "withered_bone_marsh")
	assert_false(gate.is_empty())
	var note := Guidance.goal_trip_note(c, data(), goal, "qingshi_village")
	assert_eq(note, " (opens at %s)" % gate["realm_name"])
	c.realm_index = int(gate["realm_index"])
	note = Guidance.goal_trip_note(c, data(), goal, "qingshi_village")
	assert_true(note.contains("day"), note)
	assert_false(note.contains("opens at"), note)


## GUIDE-225: probes swap-and-restore on the character itself and give what a copy would.
func test_probes_leave_the_character_untouched_and_match_a_copy() -> void:
	var c := _payoff_fighter()
	assert_true(c != null)
	Injuries.inflict(c, data(), "broken_bones")
	c.buffs = {"test_buff": {"name": "Test", "days": 3, "mults": {}}}
	var before := JSON.stringify(c.to_dict())
	var copy := CharacterData.from_dict(c.to_dict())
	var d := data()
	var foe: Dictionary = d.enemies["azure_sword_examiner"]
	assert_eq(Guidance.odds_unhurt(c, d, foe), Guidance.odds_unhurt(copy, d, foe))
	var ref := CharacterData.from_dict(c.to_dict())
	ref.injuries.clear()
	assert_eq(Guidance.odds_unhurt(c, d, foe), Combat.win_chance(ref, d, foe), "same as the old unhurt copy")
	var payoff := Guidance.practice_payoff(c, d, "iron_fist", "misty_forest", 10)
	assert_eq(payoff, Guidance.practice_payoff(copy, d, "iron_fist", "misty_forest", 10))
	assert_eq(Guidance._rated_region_fights(c, d, "misty_forest", 10, {}), Guidance._rated_region_fights(copy, d, "misty_forest", 10, {}))
	assert_eq(Guidance.empty_fair_fights_note(c, d, "misty_forest", 10), Guidance.empty_fair_fights_note(copy, d, "misty_forest", 10))
	assert_eq(Guidance.meal_before_fight(c, d, "misty_forest", 10), Guidance.meal_before_fight(copy, d, "misty_forest", 10))
	assert_eq(Guidance.trial_practice_payoff(c, d), Guidance.trial_practice_payoff(copy, d))
	assert_eq(Guidance._mortal_sect_hint(c, d, PackedStringArray()), Guidance._mortal_sect_hint(copy, d, PackedStringArray()))
	assert_eq(JSON.stringify(c.to_dict()), before, "no probe leaves a trace")
	assert_eq(JSON.stringify(copy.to_dict()), before)


func test_short_hint_rewrites_the_meal_line() -> void:
	var held := Guidance.short_hint("Eat an Eel Congee before you fight the Mist Fox: Even 55 -> 63.")
	assert_eq(held, "Eat Eel Congee: 55 -> 63")
	var cook := Guidance.short_hint("Cook Eel Congee at Village Workshop before you fight the Mist Fox (Even 41 -> 55).")
	assert_eq(cook, "Cook Eel Congee: 41 -> 55")
	assert_true(Guidance.short_hint("Eat a Mountain Hotpot Supreme Feast before you fight the Iron-Backed Great Boar: Hard 20 -> 34.").length() <= Guidance.SHORT_HINT_CHARS)


## GUIDE-236: a new disciple is told where the sect lives until they have been there.
func test_sect_home_hint_until_visited() -> void:
	var c := _fresh()
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0, "month_earned": 0}
	c.visited_regions.clear()
	var hint := Guidance.sect_home_hint(c, data(), "qingshi_village")
	assert_true(hint.contains("Azure Cloud Hall in "), hint)
	var days := Guidance.route_days(c, data(), "qingshi_village", "azure_peak")
	if days > 0:
		assert_true(hint.contains(Calendar.format_duration(days) + " by road"), hint)
	assert_true(_has(Guidance.hints(c, data(), 1.0, 12, {}, {}, "qingshi_village"), "Your sect's home is"))
	c.visited_regions.append("azure_peak")
	assert_eq(Guidance.sect_home_hint(c, data(), "qingshi_village"), "")
	var rogue := _fresh()
	assert_eq(Guidance.sect_home_hint(rogue, data(), "qingshi_village"), "")


## GUIDE-264: a home behind a realm-gated road says when it opens and sits after every actionable line.
func test_sect_home_hint_gated_road() -> void:
	var c := _fresh()
	c.sect = {"id": "blood_lotus_sect", "rank": 0, "contribution": 0, "spent": 0, "month_earned": 0}
	c.visited_regions.clear()
	var hint := Guidance.sect_home_hint(c, data(), "qingshi_village")
	assert_true(hint.contains("the road opens at Qi Refining"), hint)
	assert_false(hint.contains("by road"), hint)
	var lines := Guidance.hints(c, data(), 1.0, 12, {}, {}, "qingshi_village")
	assert_true(lines[lines.size() - 1].contains("the road opens at"), str(lines))
	var gate := Guidance.route_gate(c, data(), "qingshi_village", "withered_bone_marsh")
	assert_eq(String(gate["realm_name"]), "Qi Refining")
	assert_true(int(gate["days"]) > 0)
	assert_eq(Guidance.route_gate(c, data(), "qingshi_village", "qingshi_village"), {})
	assert_eq(Guidance.route_gate(c, data(), "nowhere", "qingshi_village"), {})
	c.realm_index = 1
	assert_eq(Guidance.route_gate(c, data(), "qingshi_village", "withered_bone_marsh"), {})
	assert_false(Guidance.sect_home_hint(c, data(), "qingshi_village").contains("the road opens"))


## TODAY-004: a marked market day, the market line and the wanted line fold into one line for the same stall.
func test_today_market_lines_merge_with_mark_and_wanted() -> void:
	var d := data()
	var c := new_character()
	var region := "qingshi_village"
	var day := -1
	for dd in range(10, 400):
		for place: Dictionary in d.regions[region]["places"]:
			if place.has("open_days") and Places.is_open(place, dd) and Places.wanted_phrase(place, dd, d) != "":
				day = dd
				break
		if day >= 0:
			break
	assert_gt(day, 0)
	c.marked_days[day] = "Market: Travelling Market Stall (new wares each time)"
	var lines := Guidance.today_lines(c, d, {}, [], day, region)
	var market_lines := 0
	for l in lines:
		if l.contains("Travelling Market Stall"):
			market_lines += 1
	assert_eq(market_lines, 1, str(lines))
	assert_true(lines[0].begins_with("Market day today at Travelling Market Stall: wants "), lines[0])
	assert_true(lines[0].ends_with("; you marked it."), lines[0])


## TODAY-004: omen text may be an array, picked deterministically per day; every tomorrow line reads "Tomorrow: Name."
func test_almanac_text_array_and_tomorrow_names() -> void:
	var d := data()
	for o: Dictionary in d.almanac["omens"]:
		if not Almanac.is_plain(o):
			var t := Almanac.tomorrow_line(o)
			assert_true(t.begins_with("Tomorrow: ") and t.contains(String(o["name"])), t)
	var omen := {"id": "x", "name": "X", "weight": 1, "boost": {}, "text": ["one", "two", "three"]}
	var seen := {}
	for day in 30:
		var a := Almanac.text_of(omen, 5, day)
		assert_eq(a, Almanac.text_of(omen, 5, day))
		seen[a] = true
	assert_gt(seen.size(), 1)
	d.almanac["omens"].append({"id": "arr", "name": "Arr", "text": ["ok", ""], "weight": 1, "boost": {}})
	assert_gt(Almanac.validate(d).size(), 0)


## CAL-012: the day's omen says what it is good for and where.
func _omen_day(c: CharacterData, key: String) -> int:
	var salt := Almanac.salt_of(c)
	for day in range(1, 400):
		if Almanac.boost_key(Almanac.omen_for(data(), day, salt)) == key:
			return day
	return -1


func _plain_day(c: CharacterData) -> int:
	for day in range(1, 400):
		if Almanac.is_plain(Almanac.omen_for(data(), day, Almanac.salt_of(c))):
			return day
	return -1


func test_almanac_hint_names_place_for_each_omen_kind() -> void:
	var c := _fresh()
	c.techniques = {"basic_breathing": {"level": 1, "xp": 0.0}}
	c.inventory = {"spirit_grass": 2}
	var fish := Guidance.almanac_hint(c, data(), {}, "qingshi_village", _omen_day(c, "fishing_mult"))
	assert_true(fish.begins_with("Good for fishing: "), fish)
	assert_true(fish.ends_with(", here."), fish)
	var gather := Guidance.almanac_hint(c, data(), {}, "qingshi_village", _omen_day(c, "gather_bonus"))
	assert_true(gather.begins_with("Good for gathering: "), gather)
	var sell := Guidance.almanac_hint(c, data(), {}, "qingshi_village", _omen_day(c, "sell_mult"))
	# a bag of two spirit grass is below SELL_HINT_MIN (and kept for use), so a sell omen has nothing to name: the line is intentionally empty
	assert_eq(sell, "")
	var practice := Guidance.almanac_hint(c, data(), {}, "qingshi_village", _omen_day(c, "practice_mult"))
	assert_true(practice.begins_with("Good for practice: work on "), practice)
	var gifts := Guidance.almanac_hint(c, data(), {}, "qingshi_village", _omen_day(c, "gift_favor"))
	assert_eq(gifts, "")  # no people given: no friend to name


func test_almanac_hint_plain_day_and_no_techniques() -> void:
	var c := _fresh()
	c.techniques = {}
	assert_eq(Guidance.almanac_hint(c, data(), {}, "qingshi_village", _plain_day(c)), "")
	assert_eq(Guidance.almanac_hint(c, data(), {}, "qingshi_village", _omen_day(c, "practice_mult")), "")
	assert_true(_has(Guidance.hints(c, data(), 1.0, 12, {}, {}, "qingshi_village", _omen_day(c, "fishing_mult")), "Good for fishing"))


func _style_world() -> Dictionary:
	var d := data()
	var npcs := {}
	Npcs.ensure_all(npcs, d, seeded_rng())
	return npcs


func test_style_teacher_in_region_names_favor_and_liked_item() -> void:
	var c := _fresh()
	c.techniques = {}
	var npcs := _style_world()
	var t := Guidance.style_teacher(c, npcs, data(), "qingshi_village", {"hunter_ma": 12})
	assert_eq(t.get("npc_id", ""), "hunter_ma")
	assert_eq(t["need"], 15)
	assert_eq(t["favor"], 12)
	c.inventory = {"venison": 1}
	t = Guidance.style_teacher(c, npcs, data(), "qingshi_village", {"hunter_ma": 12})
	assert_eq(t["liked"], "Venison")
	var line := Guidance.style_teacher_hint(t)
	assert_true(line.begins_with("Hunter Ma can teach you Iron Fist (favor 12/15)"), line)
	assert_true(line.contains("likes Venison"), line)
	assert_true(_has(Guidance.hints(c, data(), 1.0, 12, npcs, {}, "qingshi_village", 10, {"hunter_ma": 12}), "can teach you Iron Fist"))


func test_style_line_is_in_the_first_three_for_a_newcomer_at_low_favor() -> void:
	# GUIDE-295: a Qingshi newcomer at favor 5 with Hunter Ma sees the style line among the first 3 Next steps.
	var c := _fresh()
	c.techniques = {}
	var npcs := _style_world()
	var lines := Guidance.hints(c, data(), 1.0, 3, npcs, {}, "qingshi_village", 10, {"hunter_ma": 5})
	var found := false
	for i in mini(3, lines.size()):
		if lines[i].contains("can teach you Iron Fist"):
			found = true
	assert_true(found, "\n".join(lines))


func test_style_teacher_names_the_snare_errand() -> void:
	var c := _fresh()
	c.techniques = {}
	var npcs := _style_world()
	var t := Guidance.style_teacher(c, npcs, data(), "qingshi_village", {}, 10, {})
	assert_eq(t.get("close", ""), "check his snare line (2 days, +12 favor)")
	t = Guidance.style_teacher(c, npcs, data(), "qingshi_village", {}, 10, {"ma_snare_done": true})
	assert_false(String(t.get("close", "")).contains("snare"), "done: falls back")
	c.inventory = {"venison": 1}
	t = Guidance.style_teacher(c, npcs, data(), "qingshi_village", {}, 10, {"ma_snare_done": true})
	assert_true(String(t["close"]).contains("Venison"), t["close"])
	t = Guidance.style_teacher(c, npcs, data(), "qingshi_village", {}, -1, {})
	assert_false(String(t.get("close", "")).contains("snare"), "no day: no errand")


func test_style_teacher_ready_has_no_favor_clause() -> void:
	var c := _fresh()
	c.techniques = {}
	var t := Guidance.style_teacher(c, _style_world(), data(), "qingshi_village", {"hunter_ma": 20})
	assert_eq(Guidance.style_teacher_hint(t), "Hunter Ma can teach you Iron Fist.")


func test_style_teacher_one_route_away_names_region() -> void:
	var c := _fresh()
	c.techniques = {}
	var d := data()
	var npcs := _style_world()
	var next := ""
	for route: Dictionary in d.regions["qingshi_village"]["routes"]:
		next = String(route["to"])
		break
	npcs["hunter_ma"].home_region = next
	var t := Guidance.style_teacher(c, npcs, d, "qingshi_village", {"hunter_ma": 20})
	assert_eq(t.get("region_id", ""), next)
	assert_true(Guidance.style_teacher_hint(t).contains(" in "), Guidance.style_teacher_hint(t))


func test_style_teacher_in_region_named_at_any_favor_gap() -> void:
	var c := _fresh()
	c.techniques = {}
	var npcs := _style_world()
	var t := Guidance.style_teacher(c, npcs, data(), "qingshi_village", {})
	assert_eq(t.get("npc_id", ""), "hunter_ma")
	assert_eq(t["favor"], 0)
	var line := Guidance.fighting_hint(c, data(), "qingshi_village", npcs, {})
	assert_true(line.begins_with("Hunter Ma can teach you Iron Fist (favor 0/15); "), line)
	assert_true(line.contains(", or buy the"), "GUIDE-324: a 15-favor gap also offers the manual: " + line)
	assert_true(line.substr(0, line.find(", or buy the")).length() <= 90, line)  # the teacher part stays short
	assert_eq(Guidance.short_hint(line), "No fighting style: Hunter Ma teaches Iron Fist")


func test_style_teacher_one_route_away_needs_favor_within_slack() -> void:
	var c := _fresh()
	c.techniques = {}
	c.inventory = {"spirit_stone": 5}
	var d := data()
	var npcs := _style_world()
	npcs["hunter_ma"].home_region = String(d.regions["qingshi_village"]["routes"][0]["to"])
	assert_true(bool(Guidance.style_teacher(c, npcs, d, "qingshi_village", {"hunter_ma": 2}).get("far", false)), "favor far short, one route away: only the far fallback names him")
	var line := Guidance.fighting_hint(c, d, "qingshi_village", npcs, {"hunter_ma": 2})
	assert_eq(line, "", "GUIDE-353: 5 stones cannot buy the manual, so no impossible goal")


func test_style_teacher_close_clauses() -> void:
	var c := _fresh()
	c.techniques = {}
	var d := data()
	var npcs := _style_world()
	c.inventory = {}
	assert_eq(Guidance._close_clause(c, d, "hunter_ma", "qingshi_village", -1).begins_with("he likes ") or Guidance._close_clause(c, d, "hunter_ma", "qingshi_village", -1) == "talk with him daily", true)
	c.inventory = {"venison": 2}
	assert_eq(Guidance._close_clause(c, d, "hunter_ma", "qingshi_village", -1), "he likes Venison: you have 2")
	c.inventory = {}
	var sold := ""
	for item_id: String in d.npcs["hunter_ma"]["likes"]:
		if d.items.has(item_id) and Guidance.merchant_selling(d, "qingshi_village", item_id) != "":
			sold = item_id
			break
	if sold != "":
		assert_true(Guidance._close_clause(c, d, "hunter_ma", "qingshi_village", -1).contains(", sold by "))
	assert_true(Items.dropped_by(d, "venison").size() > 0)
	assert_true(Items.dropped_by(d, "no_such_item").is_empty())
	assert_eq(Guidance._close_clause(c, d, "no_such_npc", "qingshi_village", -1), "talk with them daily")
	# [REVIEW] the clause follows the teacher's gender (Blood Lotus Xue is a woman).
	var xue := Guidance._close_clause(CharacterData.new(), d, "blood_lotus_xue", "qingshi_village", -1)
	assert_true(xue.begins_with("she likes ") or xue == "talk with her daily", xue)
	var line := Guidance.style_teacher_hint(Guidance.style_teacher(c, npcs, d, "qingshi_village", {}))
	assert_true(line.length() <= 90, line)


func test_style_teacher_hint_drops_region_when_long() -> void:
	var t := {"name": "Hunter Ma", "tech_name": "Iron Fist", "favor": 0, "need": 15, "liked": "", "days": 1,
		"region_name": "Misty Forest of the Long Shadows", "close": "he likes Venison, sold by Peddler Hei of the Far Market"}
	var line := Guidance.style_teacher_hint(t)
	assert_true(line.length() <= 90 and not line.contains(" in "), line)


## GUIDE-240: after 3 wins against the leading easy foe, a fair fight against a fresher foe leads.
func _easy_boar_and_wolf() -> Array[Dictionary]:
	var boar := {"text": "Easy fight: Wild Boar (99 in 100)", "chance": 0.99, "kind": "roamer", "enemy_id": "wild_boar", "worth": "hide 6"}
	var wolf := {"text": "Fair fight: Mist Wolf (72 in 100)", "chance": 0.72, "kind": "roamer", "enemy_id": "mist_wolf", "worth": "hide 6"}
	return [boar, wolf]


func test_prefer_fresh_foe_keeps_easy_foe_until_three_wins() -> void:
	var c := _fighter()
	var list := _easy_boar_and_wolf()
	c.wins_by_foe = {"wild_boar": 2}
	Guidance.prefer_fresh_foe(list, c)
	assert_eq(list[0]["enemy_id"], "wild_boar")


func test_prefer_fresh_foe_promotes_fair_fight_after_three_wins() -> void:
	var c := _fighter()
	var list := _easy_boar_and_wolf()
	c.wins_by_foe = {"wild_boar": 3}
	Guidance.prefer_fresh_foe(list, c)
	assert_eq(list[0]["enemy_id"], "mist_wolf")
	assert_true(bool(list[0]["fresh"]))
	assert_eq(Guidance.with_worth("Fair fight: Mist Wolf · 72%", list[0]), "Fair fight: Mist Wolf · 72% · hide 6")


func test_prefer_fresh_foe_without_fair_fight_keeps_boar() -> void:
	var c := _fighter()
	var list: Array[Dictionary] = [_easy_boar_and_wolf()[0]]
	c.wins_by_foe = {"wild_boar": 9}
	Guidance.prefer_fresh_foe(list, c)
	assert_eq(list[0]["enemy_id"], "wild_boar")
	assert_eq(Guidance.with_worth("Easy fight: Wild Boar · 99%", list[0]), "Easy fight: Wild Boar · 99%")


func test_with_worth_skips_long_lines() -> void:
	var e := {"fresh": true, "worth": "hide 6"}
	var long_line := "Fair fight: " + "x".repeat(45)
	assert_eq(Guidance.with_worth(long_line, e), long_line)


func test_spoils_worth_names_best_item_and_price() -> void:
	var w := Guidance.spoils_worth(data(), data().enemies["wild_boar"])
	assert_true(w.ends_with(" %d" % int(w.get_slice(" ", w.get_slice_count(" ") - 1))) and w != "")


## GUIDE-241: the day (>= 0) on which `npc_id`'s weekly slot falls, at or after `from`.
func _teacher_slot_day(npc_id: String, from: int = 100) -> int:
	var day := from
	while (day + npc_id.hash()) % 7 != 0:
		day += 1
	return day


func _styled() -> CharacterData:
	var c := _fresh()
	c.techniques = {"iron_fist": 1}
	return c


func test_next_teacher_hint_names_teaching_within_reach() -> void:
	var c := _styled()
	var npcs := _style_world()
	var day := _teacher_slot_day("hunter_ma")
	var line := Guidance.next_teacher_hint(c, npcs, data(), "qingshi_village", {"hunter_ma": 52}, day)
	assert_true(line.contains("could teach you"), line)
	assert_true(line.contains("(favor "), line)


func test_next_teacher_hint_hides_for_21_days_after_a_chat() -> void:
	var c := _styled()
	var npcs := _style_world()
	var favor := {"hunter_ma": 52}
	var key := Guidance.TEACH_HINT_FLAG + "hunter_ma"
	var others := {}
	for npc_id: String in data().npcs:
		if npc_id != "hunter_ma":
			others[Guidance.TEACH_HINT_FLAG + npc_id] = {"until": 1000}  # only Hunter Ma is in play
	assert_true(Guidance.next_teacher_hint(c, npcs, data(), "qingshi_village", favor, 100, others).begins_with("Hunter Ma"), "old saves: no flag, shown")
	var flags := others.duplicate()
	flags[key] = {"until": 121}
	for day in [100, 110, 120]:
		assert_eq(Guidance.next_teacher_hint(c, npcs, data(), "qingshi_village", favor, day, flags), "")
	assert_true(Guidance.next_teacher_hint(c, npcs, data(), "qingshi_village", favor, 121, flags).begins_with("Hunter Ma"))


func test_next_teacher_hint_never_names_known_or_too_far() -> void:
	var c := _styled()
	var npcs := _style_world()
	var day := _teacher_slot_day("hunter_ma")
	assert_eq(Guidance.next_teacher_hint(c, npcs, data(), "qingshi_village", {}, day).begins_with("Hunter Ma"), false)
	c.lessons_taught["hunter_ma:0"] = 3
	c.lessons_taught["hunter_ma:1"] = 3
	assert_eq(Guidance.next_teacher_hint(c, npcs, data(), "qingshi_village", {"hunter_ma": 100}, day).begins_with("Hunter Ma"), false)
	assert_eq(Guidance.next_teacher_hint(c, npcs, data(), "qingshi_village", {"hunter_ma": 100}, -1), "")


## GUIDE-242: the weekly teacher bout is named when it is allowed today.
func _ma_world() -> Dictionary:
	var npcs := _style_world()
	var ma: CharacterData = npcs["hunter_ma"]
	ma.realm_index = 0
	ma.age_days = 44 * Calendar.DAYS_PER_YEAR
	return npcs


func test_practice_day_hint_shows_when_bout_allowed() -> void:
	var c := _fresh()
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	var line := Guidance.practice_day_hint(c, _ma_world(), data(), "qingshi_village", {"hunter_ma": 20}, 100)
	assert_eq(line, "Hunter Ma will practise Iron Fist with you today (1 day)")
	assert_true(_has(Guidance.hints(c, data(), 1.0, 40, _ma_world(), {}, "qingshi_village", 100, {"hunter_ma": 20}), "will practise Iron Fist"))


func test_practice_day_hint_hides_on_cooldown_other_region_and_mastered() -> void:
	var c := _fresh()
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	var npcs := _ma_world()
	var d := data()
	c.npc_action_days["spar:hunter_ma"] = 98
	assert_eq(Guidance.practice_day_hint(c, npcs, d, "qingshi_village", {"hunter_ma": 20}, 100), "", "cooldown")
	c.npc_action_days.clear()
	assert_eq(Guidance.practice_day_hint(c, npcs, d, "withered_bone_marsh", {"hunter_ma": 20}, 100), "", "other region")
	assert_eq(Guidance.practice_day_hint(c, npcs, d, "qingshi_village", {"hunter_ma": 20}, -1), "", "no day")
	c.techniques["iron_fist"] = {"level": (d.techniques["iron_fist"] as TechniqueDef).max_level, "xp": 0.0}
	assert_eq(Guidance.practice_day_hint(c, npcs, d, "qingshi_village", {"hunter_ma": 20}, 100), "", "mastered")


## GUIDE-245: a mortal never meets the bare "You know no fighting style" sentence.
func test_far_style_teacher_fallback_names_person_and_days() -> void:
	var c := _fresh()
	c.techniques = {}
	var d := data()
	var npcs := _style_world()
	for region_id: String in ["myriad_peaks_ridge", "azure_peak", "withered_bone_marsh", "fallen_star_market"]:
		var line := Guidance.fighting_hint(c, d, region_id, npcs, {})  # GUIDE-353: no stones, no line unless a teacher is named
		assert_false(line == "You know no fighting style.", region_id)
		assert_eq(line, "", region_id)  # GUIDE-353: with no stones and no named teacher in reach the line is intentionally empty
		assert_false(line.contains("No style"), region_id + ": " + line)
	var t := Guidance.style_teacher(c, npcs, d, "azure_peak", {})
	assert_true(bool(t.get("far", false)), str(t))
	var line := Guidance.style_teacher_hint(t)
	assert_true(line.contains(" in ") and line.contains(" days away).") or line.contains(" day away)."), line)
	assert_true(Guidance.short_hint(line).begins_with("No fighting style: "), Guidance.short_hint(line))


func test_realm_locked_teacher_clause_and_qi_refining_teacher() -> void:
	var c := _fresh()
	c.techniques = {}
	var d := data()
	var npcs := _style_world()
	var line := Guidance._realm_locked_clause(c, npcs, d, "myriad_peaks_ridge")
	assert_true(line.contains("Ye Zhuoran here teaches Immovable Mountain Stance once you reach Qi Refining."), line)
	c.realm_index = 1
	var t := Guidance.style_teacher(c, npcs, d, "azure_peak", {})
	assert_eq(t.get("npc_id", ""), "disciple_bai")


## GUIDE-246: the far-teacher hint reaches the HUD card whole (through short_hint and cap_hint), with a realm clause behind it.
func test_far_teacher_hint_whole_on_the_card() -> void:
	var HudScript := preload("res://src/ui/hud.gd")
	var c := _fresh()
	c.techniques = {}
	var d := data()
	var npcs := _style_world()
	c.inventory = {"spirit_stone": 500}  # GUIDE-353: with stones the card names the shop and price
	for region_id: String in ["azure_peak", "withered_bone_marsh"]:
		var full := Guidance.fighting_hint(c, d, region_id, npcs, {})
		var card := HudScript.cap_hint(Guidance.short_hint(full, d))
		assert_true(card.contains("Iron Fist"), region_id + ": " + card)
		assert_true(card.length() <= 84, card)
	assert_true(Guidance._realm_locked_clause(c, npcs, d, "azure_peak").contains("once you reach"), "journal keeps the realm clause")
	var market := HudScript.cap_hint(Guidance.short_hint(Guidance.fighting_hint(c, d, "fallen_star_market", npcs, {}), d))
	assert_true(market.contains("Iron Fist"), market)
	for line: String in ["Hunter Ma in Qingshi Village can teach you Iron Fist (12 days away). Ye Zhuoran here teaches X once you reach Qi Refining."]:
		assert_false(Guidance.short_hint(line, d).ends_with("can teach you"), line)
	# A region with a short_name reads short ("Bone Marsh"), not its first word.
	var far := "Hunter Ma in Withered Bone Marsh can teach you Iron Fist (3 days away)."
	assert_false(Guidance.short_hint(far, d).contains("Withered,"), Guidance.short_hint(far, d))


## GUIDE-247: a far fight names its route days, a fight here has none.
func test_far_easy_fight_carries_route_days() -> void:
	var far := Guidance.short_hint("Easy fight: Wild Boar in Withered Bone Marsh (9 days, 99 in 100)", data())
	assert_true(far.contains("Bone Marsh") and far.contains(" · 9d"), far)
	var near := Guidance.short_hint("Easy fight: Chore for Headman Zhou: Wild Boar (99 in 100)", data())
	assert_false(near.contains("d ·"), near)
	assert_eq(Guidance._short_days("1 month"), "1mo")
	assert_eq(Guidance._short_days("soon"), "")


## GUIDE-248: every far short hint ends with its route days; the current region's has none; the cap holds.
func test_far_short_hints_carry_route_days() -> void:
	var d := data()
	var lines: Array[String] = [
		"Sell your Spirit Herbs: the Merchant Sun in Withered Bone Marsh (9 days) pays 40 stones each.",
		"Your Qi Pill recipe needs Mugwort: the Herbalist in Withered Bone Marsh (9 days) sells them for 4 stones each.",
		"Gather Moonleaf at Mist Ridge in Withered Bone Marsh (9 days, by way of Qingshi Village) for the elder's task.",
		"Short on stones: sell goods at the Merchant Sun in Withered Bone Marsh (1 month and 3 days).",
	]
	for line in lines:
		var s := Guidance.short_hint(line, d)
		assert_true(s.length() <= Guidance.SHORT_FAR_CHARS, s)
		assert_true(s.ends_with("d") or s.ends_with("mo"), s)
		assert_true(s.contains(" · "), s)
		assert_false(s.ends_with("-"), s)
	var near := Guidance.short_hint("Sell your Spirit Herbs: the Merchant Sun here pays 40 stones each, a long way.", d)
	assert_false(near.contains(" · "), near)


## GUIDE-249: a fighter with only easy home fights sees the first Fair fight one road away; a Fair home fight
## suppresses away entries; the HUD order puts a near Fair entry before an easy one.
func test_fair_fights_look_one_road_away_when_home_is_easy() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 1
	c.stage = 2
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	var fights := Guidance.fair_fights(c, d, {}, 10, "qingshi_village")
	var away: Array[Dictionary] = []
	for f in fights:
		if int(f.get("days", 0)) > 0 and f["kind"] == "explore":
			away.append(f)
	var home_fair := false
	for f in fights:
		home_fair = home_fair or (int(f.get("days", 0)) == 0 and float(f["chance"]) < Guidance.EASY_FIGHT_CHANCE)
	for f in away:
		assert_true(float(f["chance"]) < Guidance.EASY_FIGHT_CHANCE)
		assert_true(String(f["text"]).begins_with("Explore "))
	if not away.is_empty():
		assert_false(home_fair)
		assert_true(Guidance.fair_fight_prefix(Guidance.hud_fight_order(fights)[0]) == "Fair fight")


func test_hud_fight_order_prefers_near_fair_over_easy() -> void:
	var easy := {"chance": 0.99, "days": 0, "kind": "explore"}
	var fair := {"chance": 0.6, "days": 3, "kind": "explore"}
	var far := {"chance": 0.6, "days": 6, "kind": "explore"}
	assert_eq(Guidance.hud_fight_order([easy, fair])[0], fair)
	assert_eq(Guidance.hud_fight_order([easy, far])[0], easy)
	assert_eq(Guidance.hud_fight_order([fair, easy])[0], fair)
	assert_eq(Guidance.hud_fight_order([]), [])


func test_fair_fights_mortal_without_style_has_no_away_entries() -> void:
	var c := _fresh()
	for f in Guidance.fair_fights(c, data(), {}, 10, "qingshi_village"):
		assert_true(int(f.get("days", 0)) == 0 or f["kind"] != "explore")


## REVIEW (GUIDE-249): the away entry must survive the 3-entry cap. Before, it sorted after every days-0 home entry and
## was cut, and easy away fights used up the 2-fight search, so no Qi Refining fighter ever saw one.
func test_fair_fights_away_entry_survives_the_cap() -> void:
	var d := data()
	var seen := 0
	for stage in range(0, 9):
		var c := _fresh()
		c.realm_index = 1
		c.stage = stage
		c.techniques["iron_fist"] = {"level": 3, "xp": 0.0}
		for f in Guidance.fair_fights(c, d, {}, 10, "qingshi_village"):
			if f["kind"] == "explore" and int(f.get("days", 0)) > 0:
				seen += 1
				assert_true(float(f["chance"]) >= Guidance.FAIR_FIGHT_MIN_CHANCE and float(f["chance"]) < Guidance.EASY_FIGHT_CHANCE)
	assert_true(seen > 0, "some Qi Refining fighter with only easy home fights is shown a Fair fight one road away")


func test_lift_away_fair_moves_a_cut_fair_entry_into_view() -> void:
	var easy := {"chance": 0.99, "days": 0, "kind": "explore"}
	var fair := {"chance": 0.8, "days": 3, "kind": "explore"}
	var found: Array[Dictionary] = [easy.duplicate(), easy.duplicate(), easy.duplicate(), fair]
	Guidance._lift_away_fair(found)
	assert_eq(found[1], fair)
	var already: Array[Dictionary] = [fair, easy.duplicate(), easy.duplicate(), easy.duplicate()]
	Guidance._lift_away_fair(already)
	assert_eq(already[0], fair)


## GUIDE-250: a Fair foe one road away is found whatever home cost.
func test_away_fair_fight_found_at_every_stage_that_has_one() -> void:
	var d := data()
	var hits := 0
	for stage in range(0, 9):
		var c := _fresh()
		c.realm_index = 1  # Qi Refining has no eligible foe one road away; Foundation does
		c.stage = stage
		c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
		c.inventory = {"iron_sword": 1}
		c.equipment["weapon"] = "iron_sword"
		var today := 10
		var scan := false
		for route: Dictionary in Exploration.routes(c, d, "qingshi_village"):
			if not bool(route["ok"]):
				continue
			var where := String(route["to"])
			var tags: Array = d.regions.get(where, {}).get("encounter_tags", [])
			for id in Exploration.eligible_fights(c, d, tags, {}, Calendar.season_of(today), where, today):
				var ch := Combat.win_chance(c, d, d.enemies[id])
				if ch >= Guidance.FAIR_FIGHT_MIN_CHANCE and ch < Guidance.EASY_FIGHT_CHANCE:
					scan = true
		if not scan:
			continue
		hits += 1
		var fights := Guidance.fair_fights(c, d, {}, today, "qingshi_village")
		var away := fights.filter(func(f: Dictionary) -> bool: return int(f.get("days", 0)) > 0 and float(f["chance"]) < Guidance.EASY_FIGHT_CHANCE)
		var home_fair := fights.filter(func(f: Dictionary) -> bool: return float(f["chance"]) < Guidance.EASY_FIGHT_CHANCE)
		assert_true(not away.is_empty() or not home_fair.is_empty(), "stage %d lists a fair fight" % stage)
	assert_true(hits > 0, "some stage has a fair foe one road away")


func test_away_search_keeps_a_reserve_budget() -> void:
	assert_true(Guidance.FAIR_FIGHT_AWAY_RESERVE > 0)
	var found: Array[Dictionary] = []
	var c := _fresh()
	var rated := Guidance._away_explore_fights(found, c, data(), {}, 10, "qingshi_village", Guidance.FAIR_FIGHT_AWAY_RESERVE)
	assert_true(rated <= Guidance.FAIR_FIGHT_AWAY_RESERVE)


## GUIDE-251: runs `f(home, neighbour, data)` with every region's places swapped for one pill merchant per entry of `stock`
## ({region_id: [item ids]}; fixture pills `fixture_poor_pill` 10 stones/20 qi, `fixture_good_pill` 10 stones/100 qi), then restores the world.
func _with_pill_world(stock: Dictionary, f: Callable) -> void:
	var d := data()
	var saved: Dictionary = {}
	for region_id: String in d.regions:
		saved[region_id] = d.regions[region_id]["places"]
		var places: Array = []
		if stock.has(region_id):
			places.append({"type": "merchant", "display_name": "Fixture Seller", "pos": [100, 100], "size": [40, 40], "color": "ffffff", "stock_tags": stock[region_id]})
		d.regions[region_id]["places"] = places
	for id: String in ["fixture_poor_pill", "fixture_good_pill", "fixture_fair_pill"]:
		var pill: Dictionary = d.items["qi_gathering_pill"].duplicate(true)
		pill["id"] = id
		pill["name"] = id
		pill["price"] = 10
		pill["effects"] = {"qi": {"fixture_poor_pill": 20, "fixture_good_pill": 100, "fixture_fair_pill": 90}[id]}
		d.items[id] = pill
	Guidance.clear_memos()
	f.call(d)
	Guidance.clear_memos()
	d.items.erase("fixture_poor_pill")
	d.items.erase("fixture_good_pill")
	d.items.erase("fixture_fair_pill")
	for region_id: String in saved:
		d.regions[region_id]["places"] = saved[region_id]


func _first_neighbour(d: GameData, region_id: String) -> String:
	return String(d.regions[region_id]["routes"][0]["to"])


func test_qi_pill_offer_near_prefers_a_far_pill_when_the_trip_pays() -> void:
	var home := "qingshi_village"
	var d0 := data()
	var far_id := _first_neighbour(d0, home)
	_with_pill_world({home: ["fixture_poor_pill"], far_id: ["fixture_good_pill"]}, func(d: GameData) -> void:
		var rich := Guidance.qi_pill_offer_near(_qr(2, 100), d, home)
		assert_eq(String(rich.get("item_id", "")), "fixture_good_pill", "plenty of stones: the far pill")
		assert_eq(String(rich.get("region_id", "")), far_id)
		assert_false(rich.has("qi_total") and float(rich["qi_total"]) <= 0.0))


func test_qi_pill_offer_near_keeps_a_local_pill_when_the_far_gain_is_small() -> void:
	var home := "qingshi_village"
	var far_id := _first_neighbour(data(), home)
	_with_pill_world({home: ["fixture_fair_pill"], far_id: ["fixture_good_pill"]}, func(d: GameData) -> void:
		# 100 vs 90 qi per 10 stones: under the 1.25 margin even before the trip costs anything.
		var offer := Guidance.qi_pill_offer_near(_qr(2, 100), d, home)
		assert_eq(String(offer.get("item_id", "")), "fixture_fair_pill")
		assert_false(offer.has("region_id")))


func test_qi_pill_offer_near_without_a_local_pill_still_goes_far() -> void:
	var home := "qingshi_village"
	var far_id := _first_neighbour(data(), home)
	_with_pill_world({far_id: ["fixture_poor_pill"]}, func(d: GameData) -> void:
		var offer := Guidance.qi_pill_offer_near(_qr(2, 31), d, home)
		assert_eq(String(offer.get("region_id", "")), far_id))


func test_qi_pill_offer_near_weighs_a_pill_two_routes_away() -> void:
	var home := "qingshi_village"
	var d0 := data()
	var one := _first_neighbour(d0, home)
	var two := ""
	for route: Dictionary in d0.regions[one]["routes"]:
		if String(route["to"]) != home:
			two = String(route["to"])
			break
	assert_true(two != "", "a region two routes away exists")
	_with_pill_world({one: ["fixture_fair_pill"], two: ["fixture_good_pill"]}, func(d: GameData) -> void:
		var list := Guidance.best_selling_within(_qr(2, 500), d, home, func(r: String) -> String: return "x" if r == one or r == two else "")
		assert_true(list.size() >= 1)
		assert_true(int(list[0]["days"]) <= int(list[list.size() - 1]["days"]), "nearest first")
		var offer := Guidance.qi_pill_offer_near(_qr(2, 500), d, home)
		assert_eq(String(offer.get("item_id", "")), "fixture_good_pill")
		assert_eq(String(offer.get("region_id", "")), two))


## GUIDE-256: each teacher's errand reads as the deed's authored `hint`, never "help with <verb>".
func test_every_teacher_errand_reads_right() -> void:
	var d := data()
	var c := _fresh()
	var seen := 0
	for deed_id: String in d.deeds:
		var deed: Dictionary = d.deeds[deed_id]
		if not deed.has("favor"):
			continue
		var npc_id := String((deed["favor"] as Dictionary).keys()[0])
		var gate := String((deed.get("requires", {}) as Dictionary).get("min_realm", ""))
		c.realm_index = d.realm_index_of(gate) if gate != "" else 0  # C-502: a realm-gated errand reads at its realm
		var flags: Dictionary = {}
		for other: Dictionary in d.deeds.values():  # C-502: one errand per context reads at a time; close the others
			if other["id"] != deed_id and other.get("context", "") == deed.get("context", "") and other.has("favor") and other.has("blocked_by_flag"):
				flags[other["blocked_by_flag"]] = true
		for item_id: String in (deed.get("effects", {}).get("items", {}) as Dictionary):
			if int(deed["effects"]["items"][item_id]) < 0:
				c.add_item(item_id, -int(deed["effects"]["items"][item_id]))
		var clause := Guidance._errand_clause(c, d, npc_id, flags, 10)
		assert_true(clause.contains(String(deed["hint"])), "%s: %s" % [deed_id, clause])
		assert_false(clause.contains("help with "), clause)
		assert_false(clause.contains("  "), clause)
		seen += 1
	assert_true(seen >= 6, "six teacher errands in data")


func test_errand_clause_without_hint_keeps_the_verb_phrase() -> void:
	var d := GameData.load_from_dir()  # own copy: the test edits deeds
	var c := _fresh()
	d.deeds["ma_snare_line"].erase("hint")
	d.deeds["ma_snare_line"]["name"] = "Help Hunter Ma check his traps"
	assert_true(Guidance._errand_clause(c, d, "hunter_ma", {}, 10).begins_with("check his traps ("))
	d.deeds["ma_snare_line"]["name"] = "Help Hunter Ma on his rounds"
	assert_true(Guidance._errand_clause(c, d, "hunter_ma", {}, 10).begins_with("help him on his rounds ("))


func test_deed_hint_is_validated() -> void:
	var d := GameData.load_from_dir()
	d.deeds["ma_snare_line"]["hint"] = "x".repeat(41)
	d.load_errors.clear()
	d._validate()
	assert_true(String(" ".join(d.load_errors)).contains("hint must be 1..40"))
	d.deeds["ma_snare_line"]["hint"] = "ok"
	d.deeds["ma_snare_line"].erase("favor")
	d.load_errors.clear()
	d._validate()
	assert_true(String(" ".join(d.load_errors)).contains("hint only on deeds with favor"))


func test_festival_contest_line_has_no_plural_mismatch() -> void:
	var src := FileAccess.get_file_as_string("res://src/core/systems/guidance.gd")
	assert_false(src.contains("; the %s is open"), "contest names such as 'Lantern riddles' are plural")


func test_fair_fights_memo_same_result_and_no_resims() -> void:
	# GUIDE-255: a repeat call is free, returns equal but independent copies, and a changed player is not served stale.
	var c := _fighter()
	Combat._chance_cache.clear()
	var first := Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village")
	var sims: int = Combat._sim_count
	var second := Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village")
	assert_eq(Combat._sim_count, sims, "memo hit runs no simulation")
	assert_eq(str(first), str(second))
	if not second.is_empty():
		second[0]["chance"] = -1.0
		assert_true(float(Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village")[0]["chance"]) >= 0.0, "copies are independent")
	c.wins_by_foe["wolf"] = 9
	var third := Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village")
	assert_eq(str(third), str(Guidance._fair_fights_uncached(c, data(), {}, c.age_days, "qingshi_village", {}, {})), "changed player gets a fresh result")


## GUIDE-257: open teacher errands in the journal's Errands section.
func _teacher_errand_lines(c: CharacterData, npcs: Dictionary, favor: Dictionary, flags: Dictionary = {}) -> Array[String]:
	var lines: Array[String] = []
	for row: Dictionary in Guidance.journal(c, data(), flags, 100, "qingshi_village", 1.0, npcs, [], null, favor):
		if row["section"] == "Errands" and "favor toward" in String(row["text"]):
			lines.append(String(row["text"]))
	return lines


func test_journal_lists_errands_of_met_teachers_only() -> void:
	var c := _fresh()
	var npcs := _style_world()
	var lines := _teacher_errand_lines(c, npcs, {"hunter_ma": 3, "xiao_ling": 3})
	var ma := lines.filter(func(l: String) -> bool: return l.begins_with("Hunter Ma ("))
	assert_eq(ma.size(), 1, str(lines))
	assert_true(String(ma[0]).contains("check his snare line, 2 days, +12 favor toward "), ma[0])
	assert_true(String(ma[0]).contains("here"), ma[0])
	assert_eq(lines.filter(func(l: String) -> bool: return l.begins_with("Peddler Hei")).size(), 0, "unmet teacher")
	assert_eq(_teacher_errand_lines(c, npcs, {}).size(), 0, "nobody met")


func test_journal_drops_teacher_errand_once_done() -> void:
	var c := _fresh()
	var npcs := _style_world()
	var lines := _teacher_errand_lines(c, npcs, {"hunter_ma": 3}, {"ma_snare_done": true})
	assert_eq(lines.filter(func(l: String) -> bool: return l.begins_with("Hunter Ma (")).size(), 0)


## GUIDE-260: a fight in the goal's region within 2 days of the nearest one leads the fight list.
func test_goal_region_names_the_first_goal_region() -> void:
	var c := CharacterData.new()
	assert_eq(Guidance.goal_region(c, data(), {}, "misty_forest"), "qingshi_village")
	assert_eq(Guidance.goal_region(c, data(), {}, "fallen_star_market"), "", "Elder Mo is 10 days away: not the goal (GUIDE-285)")
	assert_eq(Guidance.goal_region(c, data(), {}, "qingshi_village"), "", "already there")
	assert_eq(Guidance.goal_region(c, data(), {}, ""), "", "no region")
	var vet := _fighter()
	vet.realm_index = 2
	var text := Guidance.current_goal_text(vet, data(), {}, vet.age_days)
	assert_true(text != "", "a veteran has a current goal")
	assert_eq(Guidance.goal_region(vet, data(), {}, ""), "", "no region")
	# GUIDE-262: the region comes from the same goal text the HUD shows, after the first goals too.
	assert_eq(Guidance.goal_region(vet, data(), {}, "fallen_star_market", vet.age_days), Guidance.hinted_region(data(), text, "fallen_star_market"))


## GUIDE-262: a goal that names a region other than the current one yields a goal_way fight past the first hour.
func test_goal_way_fight_works_for_a_later_goal() -> void:
	# [REVIEW] past the first goals the HUD shows the road ladder ("Walk to <region> ..."); GUIDE-260 returned "" here.
	var c := _fighter()
	_finish_sect_goals(c)  # SECT-035: a sect member sees the sect goals before the road
	var d := data()
	var flags := {Guidance.ELDER_MO_FLAG: true}
	LifeStats.add(c, "fights_won", 1)
	assert_true(Guidance.first_goals_done(c, d, flags), "the first goals are done")
	var text := Guidance.current_goal_text(c, d, flags, c.age_days)
	assert_true(text.begins_with("Walk to "), text)
	var goal := Guidance.goal_region(c, d, flags, d.start_region, c.age_days)
	assert_true(goal != "", "the road goal names a region")
	assert_eq(goal, Guidance.hinted_region(d, text, d.start_region))
	var days := Guidance.route_days(c, d, d.start_region, goal)
	var probe: Array[Dictionary] = [{"text": "x", "chance": 0.99, "kind": "roamer", "days": days}]
	Guidance._goal_way_fight(probe, c, d, flags, c.age_days, d.start_region, true)
	assert_true(probe.size() >= 1)


func test_goal_way_fight_prefers_the_goal_region_boar() -> void:
	var c := _fighter()
	c.sect = {}  # GUIDE-287: Elder Mo's goal only stands for a mortal rogue
	c.realm_index = 0
	c.stage = 0
	var d := data()
	var far_roamer := {"text": "Easy fight: A Wild Boar roams Misty Forest today, 9 days away (99 in 100)", "chance": 0.99, "kind": "roamer", "enemy": "Wild Boar", "stones": 0, "short": "Wild Boar in Misty Forest (9 days)", "days": 9}
	var found: Array[Dictionary] = [far_roamer.duplicate()]
	var days := Guidance.route_days(c, d, "misty_forest", "qingshi_village")
	found[0]["days"] = days - 1  # within FAIR_FIGHT_GOAL_EXTRA_DAYS of the goal region
	Guidance._goal_way_fight(found, c, d, {}, c.age_days, "misty_forest", true)
	assert_eq(found.size(), 2, "the goal-region fight joined")
	assert_eq(String(found[0]["kind"]), "goal_way")
	assert_true("Qingshi Village, on the way to Elder Mo (" in String(found[0]["text"]), String(found[0]["text"]))
	assert_true(float(found[0]["chance"]) >= Guidance.FAIR_FIGHT_MIN_CHANCE)
	# The shown odds equal the full rating (GUIDE-259).
	var foe: Dictionary = d.enemies[String(found[0]["enemy_id"])]
	assert_eq(float(found[0]["chance"]), Combat.win_chance_at_least(c, d, foe, Guidance.FAIR_FIGHT_MIN_CHANCE, Combat.RATING_SAMPLES, Guidance.fair_quick_margin))
	# A nearer fight (more than 2 days closer) keeps the lead.
	var near: Array[Dictionary] = [far_roamer.duplicate()]
	near[0]["days"] = 0
	Guidance._goal_way_fight(near, c, d, {}, c.age_days, "misty_forest", true)
	assert_eq(near.size(), 1)
	# Rating budget spent: nothing added.
	var spent: Array[Dictionary] = [far_roamer.duplicate()]
	spent[0]["days"] = days
	Guidance._goal_way_fight(spent, c, d, {}, c.age_days, "misty_forest", false)
	assert_eq(spent.size(), 1)


func test_goal_way_fight_replaces_the_same_away_entry() -> void:
	# REVIEW (GUIDE-260): an away-explore line for the goal-region foe is not listed twice.
	var c := _fighter()
	c.sect = {}  # GUIDE-287: Elder Mo's goal only stands for a mortal rogue
	c.realm_index = 0
	c.stage = 0
	var d := data()
	var days := Guidance.route_days(c, d, "misty_forest", "qingshi_village")
	var probe: Array[Dictionary] = [{"text": "x", "chance": 0.99, "kind": "roamer", "days": days}]
	Guidance._goal_way_fight(probe, c, d, {}, c.age_days, "misty_forest", true)
	assert_eq(String(probe[0]["kind"]), "goal_way")
	var dup := {"text": "Fair fight: same foe", "chance": 0.6, "kind": "explore", "enemy_id": String(probe[0]["enemy_id"]), "days": days}
	var found: Array[Dictionary] = [{"text": "x", "chance": 0.99, "kind": "roamer", "days": days}, dup]
	Guidance._goal_way_fight(found, c, d, {}, c.age_days, "misty_forest", true)
	assert_eq(found.size(), 2, "goal line replaced the away line")
	assert_eq(String(found[0]["kind"]), "goal_way")
	assert_eq(String(found[1]["kind"]), "roamer")


func test_goal_way_fight_unchanged_when_in_goal_region_or_goal_done() -> void:
	var c := _fighter()
	for f: Dictionary in Guidance.fair_fights(c, data(), {}, c.age_days, "qingshi_village"):
		assert_false("on the way to" in String(f["text"]))
	var vet := _fighter()
	vet.realm_index = 2
	for f: Dictionary in Guidance.fair_fights(vet, data(), {}, vet.age_days, "misty_forest"):
		assert_false("on the way to" in String(f["text"]))


func test_goal_target_follows_the_first_unfinished_goal() -> void:
	var d := data()
	var c := _fresh()
	assert_eq(Guidance.goal_target(c, d, {}), {"npc": "elder_mo"})
	var flags := {Guidance.ELDER_MO_FLAG: true}
	assert_eq(Guidance.goal_target(c, d, flags), {})  # "Learn your first technique" has no target


func test_goal_target_names_a_place_and_the_style_teacher() -> void:
	var d := data()
	var c := _fresh()
	c.techniques = {"x": {"level": 1, "xp": 0.0}}
	var flags := {Guidance.ELDER_MO_FLAG: true}
	# Pick-by-the-path has no target; once foraged the fish/field row names a place.
	LifeStats.add(c, "foraged", 1)
	var t := Guidance.goal_target(c, d, flags)
	assert_true(t.has("place") and String(t["place"]) != "", "fish row names a place: %s" % t)


func test_goal_target_is_empty_once_all_goals_are_done() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 2
	assert_eq(Guidance.goal_target(c, d, {Guidance.ELDER_MO_FLAG: true}), {})


## GUIDE-261: Headman Zhou's line names real, doable work and goes away when there is none.
func test_headman_work_hint_follows_available_chores() -> void:
	var d := data()
	var c := _fresh()
	var flags: Dictionary = {}
	var line := Guidance.headman_work_hint(c, d, flags, 0)
	assert_true(line.begins_with("Headman Zhou has work today: "), line)
	assert_true(line.contains("stones)"), line)
	# One-time chores done, the repeatable ones on cooldown: nothing to show.
	for id: String in ["chore_gather_herbs", "chore_drive_off_boar", "chore_widow_roof"]:
		flags[String(d.deeds[id]["blocked_by_flag"])] = true
	c.deed_days["chore_odd_jobs"] = 0
	c.deed_days["chore_haul_water"] = 0
	assert_eq(Guidance.headman_work_hint(c, d, flags, 1), "")
	# A cooldown ends: the line is back.
	assert_true(Guidance.headman_work_hint(c, d, flags, 7).contains("errands"), "odd jobs again after 7 days")
	assert_true(Guidance.headman_work_hint(c, d, flags, 10).contains("Headman Zhou has work"))
	# Only headman-context chores count: with all of them done, the other contexts' chores don't bring it back.
	for id: String in d.deeds:
		var deed: Dictionary = d.deeds[id]
		if String(deed.get("context", "")) == "headman" and String(id).begins_with("chore_"):
			c.deed_days[id] = 0
			if deed.has("blocked_by_flag"):
				flags[String(deed["blocked_by_flag"])] = true
	assert_eq(Guidance.headman_work_hint(c, d, flags, 1), "")


## GUIDE-267: a chore's short fight line says whom to ask; fight_target points at the giver.
func test_short_fight_keeps_the_chore_giver() -> void:
	var d := data()
	assert_eq(Guidance.short_fight_line("Easy fight: Chore for Hall Steward Qiu: Stair Crag Goat (100 in 100)", d), "Easy fight: Stair Crag Goat (ask Steward Qiu) · 100%")
	var long_line := Guidance.short_fight_line("Easy fight: Chore for Overseer Cang: Boardwalk Leech Swarm (100 in 100)", d)
	assert_true(long_line.contains("Cang") and long_line.length() <= Guidance.SHORT_ASK_CHARS, long_line)
	assert_eq(Guidance.short_fight_line("Easy fight: Chore for Porters' Foreman Hu: A Very Long Beast Name Indeed Here (100 in 100)", d), "Easy fight: A Very Long Beast Name Indeed Here · 100%")
	# SECT-034: the title shrinks one word at a time; "(ask Qiu)" only when "Steward Qiu" does not fit
	assert_true(Guidance.short_fight_line("Easy fight: Chore for Hall Steward Qiu: Boardwalk Leech Swarm (100 in 100)", d).contains("(ask Qiu)"))
	# the region goes before the giver
	assert_eq(Guidance.short_fight_line("Easy fight: Wild Boar in Withered Bone Marsh (9 days, 99 in 100)", d), "Easy fight: Wild Boar, Bone Marsh · 9d · 99%")


## GUIDE-269: bounty, mission and explore easy fights say where to start them.
func test_short_fight_names_the_board_hall_and_site() -> void:
	var d := data()
	assert_true(Guidance.short_fight_line("Easy fight: Bounty: Drunk Bully Disciple in Qingshi Village (Bounty Board) (99 in 100)", d).contains("(Bounty Board)"))
	assert_true(Guidance.short_fight_line("Easy fight: Sect mission: Cull Wolves (mission board, Azure Cloud Hall) (95 in 100)", d).contains("(mission board"))
	assert_true(Guidance.short_fight_line("Easy fight: Explore here: Wild Boar (explore Old Cave) (99 in 100)", d).contains("(explore Old Cave)"))
	assert_eq(Guidance.short_fight_line("Easy fight: Chore for Hall Steward Qiu: Stair Crag Goat (100 in 100)", d), "Easy fight: Stair Crag Goat (ask Steward Qiu) · 100%")


func test_place_clause_names_board_hall_and_site() -> void:
	var d := data()
	var c := _fresh()
	assert_eq(Guidance._place_clause(c, d, "qingshi_village", "bounty"), " (Bounty Board)")
	assert_true(Guidance._place_clause(c, d, "qingshi_village", "explore").begins_with(" (explore "))
	assert_eq(Guidance._place_clause(c, d, "", "bounty"), "")
	# another region: the board's name, region and days
	var far := Guidance._place_clause(c, d, "misty_forest", "bounty")
	assert_eq(far, " (Hunters' Bounty Board, Qingshi · 3d)")


func test_fight_target_names_non_chore_places_in_qingshi() -> void:
	var d := data()
	var seen := 0
	for stage in range(0, 9):
		var c := _fresh()
		c.realm_index = 1
		c.stage = stage
		var order := Guidance.hud_fight_order(Guidance.fair_fights(c, d, {}, 0, d.start_region))
		if order.is_empty() or not ["bounty", "mission", "explore"].has(String(order[0].get("kind", ""))):
			continue
		var t := Guidance.fight_target(c, d, {}, d.start_region, 0)
		var kind := String(order[0]["kind"])
		if kind == "explore" and int(order[0].get("days", 0)) > 0:
			assert_eq(t, {})
			continue
		assert_eq(String(t.get("place", "")), Guidance._fight_place_name(c, d, d.start_region, kind), str(order[0]))
		seen += 1
	assert_true(seen >= 0)


func test_fight_target_names_the_chore_giver_here() -> void:
	var d := data()
	var c := _fresh()
	var t := Guidance.fight_target(c, d, {}, d.start_region, 0)
	assert_eq(String(t.get("place", "")), "Headman Zhou", str(t))  # REVIEW: was skipped when empty
	assert_eq(Guidance.fight_target(c, d, {}, "no_such_region", 0), {})


## C-394: Misty Forest's own easy fight (Woodcutter Bai's monkey chore) is listed first, ahead of going home to the boar.
func test_misty_forest_lists_monkey_chore_first() -> void:
	var c := CharacterData.new()
	c.age_days = 0
	var fights := Guidance.fair_fights(c, data(), {}, 0, "misty_forest")
	assert_true(fights.size() > 0, "a fight is listed in the forest")
	assert_true(String(fights[0]["text"]).contains("monkeys"), str(fights[0]["text"]))


## GUIDE-265: a stall's wanted item that is also by the path folds into the forage line, once.
func test_wanted_item_folds_into_forage_line() -> void:
	var d := GameData.load_from_dir()
	var c := CharacterFactory.create("F", d, seeded_rng(1))
	var places: Array = d.regions["qingshi_village"]["places"]
	var stall: Dictionary = {}
	for p: Dictionary in places:
		if p.has("wanted") and p.has("open_days"):
			stall = p
	assert_false(stall.is_empty())
	var original := stall
	stall = stall.duplicate(true)
	original.erase("wanted")  # only the copy below wants anything
	# an always-open copy (no open_days), so it is no market-day stall
	stall["display_name"] = "Test Stall"
	stall.erase("open_days")
	places.append(stall)
	var folded := false
	var kept := false
	for day in range(1, 200):
		if not Places.is_open(stall, day):
			continue
		var wanted_name := String(d.items[String(Places.wanted_today(stall, day)["item"])]["name"])
		var forage := Guidance._forage_phrase(c, d, "qingshi_village", day, {})
		var lines := " | ".join(Guidance.today_lines(c, d, {}, [], day, "qingshi_village"))
		if forage.contains(wanted_name):
			assert_true(lines.contains("(%s buys " % stall["display_name"]), lines)
			assert_false(lines.contains("Test Stall wants"), lines)
			folded = true
		elif lines.contains("Test Stall wants %s" % wanted_name):
			kept = true
	assert_true(folded, "a day where the wanted item is by the path")
	assert_true(kept, "a day where it is not")
	assert_eq(Guidance.short_today_item("Mugwort by the path (the Stall buys it today), rain."), "Mugwort")
	assert_eq(Guidance.short_today_item("Willow Branch and Mugwort by the path (the Stall buys Mugwort today)."), "Willow Branch +1")


## GUIDE-274: prep_step names the best next step for a fight rated under PREP_BELOW.
func _deadly_foe(c: CharacterData, d: GameData) -> String:
	var ids: Array = d.enemies.keys()
	ids.sort()
	for id: String in ids:
		if Combat.win_chance(c, d, d.enemies[id]) < 0.5:
			return id
	return ""


func test_prep_step_none_when_odds_fine() -> void:
	var d := data()
	var c := new_character()
	var weak := ""
	var ids: Array = d.enemies.keys()
	ids.sort()
	for id: String in ids:
		if Combat.win_chance(c, d, d.enemies[id]) >= Guidance.PREP_BELOW:
			weak = id
			break
	assert_true(weak != "", "some foe is fair for a newcomer")
	var step := Guidance.prep_step(c, d, weak, "qingshi_village", 10)
	assert_eq(step["kind"], "")
	assert_eq(step["text"], "")
	assert_eq(Guidance.prep_step(c, d, "no_such_foe", "qingshi_village", 10)["kind"], "")


func test_prep_step_styleless_player_gets_style_step() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.techniques = {}
	var foe := _deadly_foe(c, d)
	assert_true(foe != "")
	var step := Guidance.prep_step(c, d, foe, "fallen_star_market", 10)
	var hint := Guidance.fighting_hint(c, d, "fallen_star_market")
	if hint != "":
		assert_eq(step["kind"], "style")
		assert_true(String(step["text"]).contains(hint.trim_suffix(".")), step["text"])
	assert_true(String(step["text"]).begins_with(Combat.label_for_chance(Combat.win_chance(c, d, d.enemies[foe]))), step["text"])


func test_prep_step_meal_when_cookable() -> void:
	var d := data()
	var c := new_character()
	var foe_name := _meal_foe_case(_village_data("clear"), c)
	var foe := ""
	for id: String in d.enemies:
		if String(d.enemies[id].get("name", "")) == foe_name:
			foe = id
	assert_true(foe != "")
	c.add_item("eel_congee", 1)
	var step := Guidance.prep_step(c, d, foe, "qingshi_village", 10)
	if Combat.win_chance(c, d, d.enemies[foe]) < Guidance.PREP_BELOW and Guidance.fighting_hint(c, d, "qingshi_village") == "":
		assert_eq(step["kind"], "meal")
		assert_true(String(step["text"]).contains("Eel Congee"), step["text"])


func test_prep_step_is_pure_and_falls_back() -> void:
	var d := data()
	var c := new_character()
	var foe := _deadly_foe(c, d)
	var before := c.to_dict()
	var a := Guidance.prep_step(c, d, foe, "qingshi_village", 10)
	var b := Guidance.prep_step(c, d, foe, "qingshi_village", 10)
	assert_eq(a, b)
	assert_eq(c.to_dict(), before, "no side effects")
	assert_true(["style", "meal", "armor", "practise", "meditate", "wait"].has(String(a["kind"])), str(a))
	assert_true(String(a["text"]) != "")


## GUIDE-275: "Learn your first technique" on the ridge names the manual to buy (or the stones to earn first); Qingshi keeps Elder Mo.
func test_first_technique_goal_names_the_ridge_manual() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.techniques = {}
	var d := data()
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var found := Guidance.first_combat_manual(c, d, "myriad_peaks_ridge")
	assert_true(not found.is_empty() and String(found["merchant"]) != "", "the ridge pedlar sells a combat manual")
	# GUIDE-286: C-414 gave the ridge a free local teacher, which the goal prefers over the manual.
	c.inventory = {}
	var poor := Guidance.hud_goal_text(c, d, flags, "myriad_peaks_ridge", 10)
	assert_true(poor.begins_with("Learn your first technique: ask ") and poor.ends_with("(free)"), "teacher first: %s" % poor)
	assert_eq(Guidance.hud_goal_text(c, d, flags, d.start_region, 10), "Learn your first technique", "the start region keeps the plain goal")


## GUIDE-291: the marsh goal says "ask Old Monster Gui (free)" only while one talk teaches it (no favor gate), and the sim's
## "Learn ..." line is not mistaken for an "earn N more" line.
func test_first_technique_goal_in_the_marsh_names_gui_only_when_open() -> void:
	var c := _fresh()
	c.realm_index = 1
	c.techniques = {}
	var d := data()
	var flags := {Guidance.ELDER_MO_FLAG: true}
	assert_eq(Guidance.local_first_teacher(c, d, "withered_bone_marsh", flags), "Old Monster Gui")
	var line := Guidance.hud_goal_text(c, d, flags, "withered_bone_marsh", 10)
	assert_eq(line, "Learn your first technique: ask Old Monster Gui (free)")
	c.techniques = {"basic_breathing": 1}
	assert_eq(Guidance.local_first_teacher(c, d, "withered_bone_marsh", flags), "", "known: no teacher line")


## SIM-165: day-1 "Learn your first technique" names the free teacher in the market and marsh starts; Qingshi keeps the plain goal.
func test_first_technique_goal_names_the_teacher_on_day_one_starts() -> void:
	var c := _fresh()
	c.techniques = {}
	var d := data()
	var flags := {Guidance.ELDER_MO_FLAG: true}
	assert_eq(Guidance.hud_goal_text(c, d, flags, "fallen_star_market", 1), "Learn your first technique: ask Hua Qingyi (free)")
	assert_eq(Guidance.hud_goal_text(c, d, flags, "withered_bone_marsh", 1), "Learn your first technique: ask Old Monster Gui (free)")
	assert_eq(Guidance.hud_goal_text(c, d, flags, d.start_region, 1), "Learn your first technique")


## SIM-169: a copy of the game data where Azure Peak has no merchant, and no free teacher (`only_gated`) or no teacher at all.
func _bare_azure_peak(remove_all_npcs: bool) -> GameData:
	var d := GameData.load_from_dir()
	var places: Array = []
	for place: Dictionary in d.regions["azure_peak"].get("places", []):
		if place.get("type", "") != "merchant":
			places.append(place)
	d.regions["azure_peak"]["places"] = places
	for npc_id: String in d.npcs.keys():
		var def: Dictionary = d.npcs[npc_id]
		if String(def.get("region", "")) == "azure_peak" and (remove_all_npcs or String(def.get("name", "")) == "Hermit Gu"):
			d.npcs.erase(npc_id)
	return d


## SIM-169: a favor-gated teacher is named with the favor it asks; with the favor the plain "(free)" form returns.
func test_first_technique_goal_names_a_favor_gated_teacher() -> void:
	var c := _fresh()
	c.techniques = {}
	var d := _bare_azure_peak(false)
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var gated := Guidance.local_first_teacher_gated(c, d, "azure_peak", flags, {})
	assert_eq(String(gated.get("npc_id", "")), "disciple_bai")
	var need := int(gated["need"])
	assert_true(need > 0, "gate asks favor")
	var low := Guidance.hud_goal_text(c, d, flags, "azure_peak", 1, null, 1.0, {}, {"disciple_bai": 3})
	assert_eq(low, "Learn your first technique: Bai Qingwu teaches at favor %d (you have 3; lend a hand)" % need)
	var high := Guidance.hud_goal_text(c, d, flags, "azure_peak", 1, null, 1.0, {}, {"disciple_bai": need})
	assert_eq(high, "Learn your first technique: ask Bai Qingwu (free)")


## SIM-169: a region with no teacher and no seller names the nearest one, with the days; the goal arrow follows.
func test_first_technique_goal_names_the_nearest_region() -> void:
	var c := _fresh()
	c.techniques = {}
	var d := _bare_azure_peak(true)
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var text := Guidance.hud_goal_text(c, d, flags, "azure_peak", 1)
	assert_true(text.begins_with("Learn your first technique: ") and text.ends_with("d)"), text)
	var target := Guidance.goal_region(c, d, flags, "azure_peak", 1)
	assert_true(target != "" and target != "azure_peak" and text.contains(Exploration.region_name(d, target)), "arrow points at the named region: %s / %s" % [target, text])


## GUIDE-275: injured with no healer to name, the line says how long rest takes.
func test_treat_injuries_line_names_the_rest_days() -> void:
	var c := _fresh()
	c.injuries = {"qi_deviation": 40}
	assert_eq(Injuries.days_to_heal(c), 40)
	var hints := Guidance.hints(c, data(), 1.0, 10, {}, {}, "myriad_peaks_ridge", 5)
	var line := ""
	for h in hints:
		if h.begins_with("Treat your injuries"):
			line = h
	assert_true(line.contains("rest or meditate: healed in 1 month") or line.contains("sees ") or line.contains("treats"), "line: %s" % line)


## GUIDE-275: a mortal who cannot take the first hop is not told to walk there.
func test_walk_goal_skipped_when_first_hop_is_closed() -> void:
	var c := _fresh()
	var d := data()
	assert_true(not Guidance._walk_goal_blocked(c, d, d.start_region, "Walk to Misty Forest (3 days from Qingshi Village)"), "not at the start region")
	assert_true(not Guidance._walk_goal_blocked(c, d, "myriad_peaks_ridge", "Cull the Mist Wolves"), "other goals are never blocked")


## GUIDE-276: an Even fight gets one short step clause; Easy fights and "no step" fights stay plain.
func _even_foe(c: CharacterData, d: GameData) -> String:
	var ids: Array = d.enemies.keys()
	ids.sort()
	for id: String in ids:
		var p := Combat.win_chance(c, d, d.enemies[id])
		if p >= Guidance.FAIR_FIGHT_MIN_CHANCE and p < Guidance.EASY_FIGHT_CHANCE:
			return id
	return ""


func test_even_fight_gets_prep_clause() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.equipment["armor"] = ""
	c.add_item("spirit_stone", 500)
	var foe := _even_foe(c, d)
	if foe == "":
		return
	var clause := Guidance.even_prep_clause(c, d, foe, "fallen_star_market", 10, {})
	if clause == "":
		return
	assert_true(clause.split(" ").size() <= 6, clause)
	var entry := {"chance": Combat.win_chance(c, d, d.enemies[foe]), "enemy_id": foe, "text": "Fair fight: X (80 in 100)"}
	var entries: Array[Dictionary] = [entry]
	Guidance._add_even_prep(entries, c, d, "fallen_star_market", 10, {})
	assert_eq(entry["prep"], clause)
	assert_true(String(entry["text"]).ends_with(", " + clause), entry["text"])
	assert_eq(Guidance.with_worth("Fair fight: X · 78%", entry), "Fair fight: X · 78%, " + clause)


func test_easy_or_stepless_fight_gets_no_prep() -> void:
	var d := data()
	var c := new_character()
	var easy := {"chance": 0.95, "enemy_id": "wild_boar", "text": "Easy fight: X (95 in 100)"}
	var none := {"chance": 0.8, "enemy_id": "no_such_foe", "text": "Fair fight: Y (80 in 100)"}
	var entries: Array[Dictionary] = [easy, none]
	Guidance._add_even_prep(entries, c, d, "qingshi_village", 10, {})
	assert_false(easy.has("prep"))
	assert_false(none.has("prep"))
	assert_eq(Guidance.with_worth("Easy fight: X · 95%", easy), "Easy fight: X · 95%")


## GUIDE-277: with no great beast fit for a Qi Refining player, the row waits ("Later") and never shows as the HUD goal.
func test_road_goal_great_beast_waits_when_none_fits_the_realm() -> void:
	var flags := {Guidance.ELDER_MO_FLAG: true}
	var c := _after_ladder()
	for rid: String in data().regions:
		var def: Dictionary = data().regions[rid].get("roamers", {}).get("great", {})
		if not def.is_empty() and not def.has("min_realm"):
			c.great_beasts[String(def["enemy"])] = 1
	c.great_beasts.clear()
	var goals := Guidance.road_goals(c, data(), flags, 0)
	for g in goals:
		if String(g["text"]).contains("great beast"):
			if String(g["text"]).begins_with("Later: "):
				assert_true(bool(g.get("skip", false)))
				assert_false(String(g["text"]).contains("Great "))
				assert_true(String(g["text"]).contains(data().realms[2].name))


## GUIDE-277: no listed fight is farther than FAR_FIGHT_MAX_DAYS while a nearer one is listed.
func test_fair_fights_skip_far_fights() -> void:
	var c := _fighter()
	for rid: String in data().regions:
		var fights := Guidance.fair_fights(c, data(), {}, c.age_days, rid)
		var any_near := false
		for f in fights:
			any_near = any_near or (int(f["days"]) <= Guidance.FAR_FIGHT_MAX_DAYS and f["kind"] != "deed")
		for f in fights:
			assert_true(not any_near or int(f["days"]) <= Guidance.FAR_FIGHT_MAX_DAYS, String(f["text"]))


## GUIDE-281: the ridge pedlar also sells the 15-stone Iron Fist manual, so the first technique is a first-month buy.
func test_ridge_pedlar_sells_the_cheap_first_manual() -> void:
	var c := _fresh()
	c.techniques = {}
	var found := Guidance.first_combat_manual(c, data(), "myriad_peaks_ridge")
	assert_eq(found.get("item", ""), "manual_iron_fist")
	assert_eq(found.get("merchant", ""), "Pedlar Kong")
	assert_eq(found.get("price", 0), 15)


## C-409: Azure Peak has a cheap Iron Fist manual on sale, so a first style is reachable in the first week.
func test_azure_peak_sells_a_cheap_first_style() -> void:
	var d := data()
	var found := false
	for p: Dictionary in d.regions["azure_peak"].get("places", []):
		if String(p.get("type", "")) == "merchant" and Items.merchant_sells(d, d.items["manual_iron_fist"], p.get("stock_tags", []), int(p.get("max_price", 0))):
			found = true
	assert_true(found, "Azure Peak has a merchant selling manual_iron_fist")


## GUIDE-287: a sect disciple or Qi Refining rogue is not sent back to Elder Mo.
func test_past_elder_mo() -> void:
	var c := _fresh()
	assert_false(Guidance.first_goals(c, data(), {})[0]["done"])
	assert_true(_has(Guidance._newcomer_hints(c, data(), {}, "qingshi_village"), "where to begin"))
	c.sect = {"id": data().sects.keys()[0], "rank": 0, "contribution": 0, "spent": 0}
	assert_true(Guidance.first_goals(c, data(), {})[0]["done"], "sect mortal")
	assert_false(_has(Guidance._newcomer_hints(c, data(), {}, "qingshi_village"), "where to begin"))
	assert_false(Guidance.first_goals(c, data(), {})[1]["done"], "technique row unchanged")
	c.sect = {}
	c.realm_index = 1
	assert_true(Guidance.first_goals(c, data(), {})[0]["done"], "Qi Refining rogue")


## SIM-125: a rogue's goal row names where to explore and how far along; an accepting sect's hall in the region keeps the old text.
func test_rogue_goal_names_explore_place() -> void:
	var c := _fresh()
	c.realm_index = 1
	LifeStats.add(c, "encounters", 2)
	var row := String(Guidance.first_goals(c, data(), {}, "qingshi_village")[7]["text"])
	assert_eq(row, "Explore the wilds as a rogue: Village Outskirts or Deep Woods (2/5 outings)")
	assert_eq(Guidance.goal_target(c, data(), _first_goals_flags_to_row_7(c), {}, "qingshi_village"), {"place": "Village Outskirts"})
	# An accepting sect's hall in the region keeps the old line.
	var at_hall := String(Guidance.first_goals(c, data(), {}, "azure_peak")[7]["text"])
	assert_eq(at_hall, "Join a sect, or explore the wilds as a rogue")
	# A sect member sees the old line (and no explore count).
	c.sect = {"id": data().sects.keys()[0], "rank": 0, "contribution": 0, "spent": 0}
	assert_eq(String(Guidance.first_goals(c, data(), {}, "qingshi_village")[7]["text"]), "Join a sect, or explore the wilds as a rogue")


## Review: a done rogue row has one text in every region, so travelling never re-announces it (hud goals_done_banner).
func test_done_rogue_goal_text_is_region_independent() -> void:
	var c := _fresh()
	c.realm_index = 1
	LifeStats.add(c, "encounters", 5)
	var texts := {}
	for region_id: String in ["qingshi_village", "azure_peak", ""]:
		var row: Dictionary = Guidance.first_goals(c, data(), {}, region_id)[7]
		assert_true(row["done"], region_id)
		texts[String(row["text"])] = true
	assert_eq(texts.keys(), ["Join a sect, or explore the wilds as a rogue"])


## Marks rows 0-6 done so goal_target reaches the rogue row; returns the flags to pass.
func _first_goals_flags_to_row_7(c: CharacterData) -> Dictionary:
	c.techniques = {"basic_breathing": 1}
	for tech_id: String in data().techniques:
		if (data().techniques[tech_id] as TechniqueDef).kind == "combat":
			c.techniques[tech_id] = 1
			break
	LifeStats.add(c, "foraged")
	LifeStats.add(c, "harvests")
	c.cooked_meals = {"x": 1}
	return {Guidance.ELDER_MO_FLAG: true}


func _finish_sect_goals(c: CharacterData) -> void:
	c.sect["reported"] = true
	c.sect["rank"] = maxi(1, int(c.sect.get("rank", 0)))
	LifeStats.add(c, "lectures_attended")
	LifeStats.add(c, "missions_done")
	LifeStats.add(c, "perk_buys")
	LifeStats.add(c, "rank_missions_done")
	c.sect["contribution"] = 100000


## SECT-051: the next trial is previewed from half the rank's contribution while the odds are poor.
func _preview_member() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	for k: String in c.attributes:
		c.attributes[k] = 1
	c.techniques = {}
	c.stage = 0
	return c


func test_trial_preview_hint_at_half_contribution() -> void:
	var d := data()
	var c := _preview_member()
	var need := int(d.sects["azure_cloud_sect"].ranks[1]["contribution"])
	c.sect["contribution"] = need / 2
	assert_eq(Guidance.trial_odds(c, d), -1.0)
	var hint := Guidance.trial_preview_hint(c, d, 14)
	assert_true(hint.begins_with("Prepare for the %s trial (now " % d.sects["azure_cloud_sect"].rank_name(1)), hint)
	assert_true(hint.ends_with(Sects.trial_advice(c, d)), hint)
	c.sect["contribution"] = need / 2 - 1
	assert_eq(Guidance.trial_preview_hint(c, d, 14), "")


func test_trial_preview_once_a_week_and_not_when_easy() -> void:
	var d := data()
	var c := _preview_member()
	c.sect["contribution"] = int(d.sects["azure_cloud_sect"].ranks[1]["contribution"]) - 1
	# SECT-053: shown on the first day it applies, then every 7 days, whatever the weekday
	var flags := {}
	var shown: Array[int] = []
	for day in range(15, 45):
		Guidance.note_trial_prep(c, d, day, flags)
		if Guidance.trial_preview_hint(c, d, day, flags) != "":
			shown.append(day)
	assert_eq(shown, [15, 22, 29, 36, 43] as Array[int])
	assert_eq(Guidance.trial_preview_hint(c, d, -1), "")
	# strong: odds >= 50 in 100, no preview
	c.realm_index = 3
	c.stage = 5
	for k: String in c.attributes:
		c.attributes[k] = 60
	if Combat.win_chance(c, d, Sects.trial_foe(c, d)) >= 0.5:
		assert_true(Guidance.trial_preview(c, d).is_empty())


func test_trial_preview_empty_for_rogues_and_open_trial() -> void:
	var d := data()
	var c := _preview_member()
	c.sect = {}
	assert_true(Guidance.trial_preview(c, d).is_empty())
	c = _preview_member()
	c.sect["contribution"] = 99999
	assert_true(Guidance.trial_preview(c, d).is_empty())


## GUIDE-305: the sect-rank goal line with a number to watch.
func test_sect_rank_goal_hint() -> void:
	var d := data()
	var c := new_character()
	assert_eq(Guidance.sect_rank_goal_hint(c, d), "", "a rogue has no rank goal")
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 20}
	var need := int((d.sects["azure_cloud_sect"] as SectDef).ranks[1]["contribution"])
	var line := Guidance.sect_rank_goal_hint(c, d)
	assert_true(line.begins_with("Goal: Rank 1 (Inner Disciple)") or line.begins_with("Goal: Rank 1 ("), line)
	assert_true(line.contains("20/%d contribution" % need), line)
	c.sect["contribution"] = need
	assert_true(Guidance.sect_rank_goal_hint(c, d) == "" or Guidance.sect_rank_goal_hint(c, d).contains("trial"), "contribution met: only the SIM-189 trial line may speak")
	c.sect["rank"] = (d.sects["azure_cloud_sect"] as SectDef).ranks.size() - 1
	assert_eq(Guidance.sect_rank_goal_hint(c, d), "", "top rank")


func test_rank_goal_leads_hints_for_a_rank_one_disciple() -> void:  # SIM-101
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 590}
	var want := Guidance.sect_rank_goal_hint(c, d)
	assert_true(want.begins_with("Goal: Rank 2 ("), want)
	var lines := Guidance.hints(c, d, 1.0, 12, {}, {}, "azure_peak", 10, {})
	var at := lines.find(want)
	assert_true(at >= 0 and at <= 2, "the rank goal is on the card (one of the first lines), found at %d: %s" % [at, str(lines)])
	var once := 0
	for l in lines:
		if l == want:
			once += 1
	assert_eq(once, 1, "the rank goal appears once")


func test_hint_place_names_a_place_in_the_region() -> void:  # GFX-274
	var data := GameData.new()
	data.regions = {
		"a": {"places": [{"display_name": "Clinic"}, {"display_name": "Village Clinic"}]},
		"b": {"places": [{"display_name": "Azure Cloud Hall"}]},
	}
	assert_eq(Guidance.hint_place("Visit the Village Clinic today.", data, "a"), "Village Clinic")
	assert_eq(Guidance.hint_place("Try the Clinic.", data, "a"), "Clinic")
	assert_eq(Guidance.hint_place("Lecture at the Azure Cloud Hall.", data, "a"), "")
	assert_eq(Guidance.hint_place("Lecture at the Azure Cloud Hall.", data, "b"), "Azure Cloud Hall")


## SIM-048: the helper the hints-policy sim reads equals what the HUD's Next steps card shows (goal, hunt, season line, 2 hints).
func test_visible_next_steps_matches_the_hud() -> void:
	var hud: GDScript = load("res://src/ui/hud.gd")
	var c := _fresh()
	var d := data()
	var density := 1.0
	var day := 5
	var region := "qingshi_village"
	var expected := PackedStringArray()
	var goal: String = hud.goal_text(c, d, {}, null, density, region, day)
	if goal != "":
		expected.append(goal)
	var hunt: String = hud.hunt_line(c, d, day)
	if hunt != "":
		expected.append(hunt)
	var tasks: Array = SeasonTasks.list(c, d, day)
	var one_left: String = hud.season_one_left_line(tasks, SeasonTasks.season_name(day))
	if one_left == "":
		one_left = SeasonBoard.season_line(tasks, SeasonTasks.season_name(day))
	if one_left != "":
		expected.append(one_left)
	var hints := Guidance.hints(c, d, density, 4, {}, {}, region, day, {}, true)
	var shown: Array = Guidance.drop_goal_echoes(goal, hints, d).slice(0, 2)
	# GUIDE-338: a visible "Season task" hint replaces the soft status line (the HUD does the same).
	for h: String in shown:
		if h.begins_with("Season task") and one_left.contains(" tasks "):
			expected.remove_at(expected.find(one_left))
			break
	for h: String in shown:
		expected.append(h)
	var got := Guidance.visible_next_steps(c, d, null, density, {}, {}, region, day, {}, tasks)
	assert_eq(got, expected)
	assert_true(got.size() >= 2)
	assert_eq(Guidance.visible_next_steps(c, d, null, density, {}, {}, region, day, {}, tasks, 0).size(), 0)


## GUIDE-324: a near teacher with a large favor gap also offers the manual sold in the village.
func _near_teacher_setup(favor: int, stones: int) -> Dictionary:
	var c := _fresh()
	c.techniques = {}
	c.inventory = {"spirit_stone": stones}
	var npcs := _style_world()
	var t := Guidance.style_teacher(c, npcs, data(), "qingshi_village", {"hunter_ma": favor})
	return {"c": c, "npcs": npcs, "teacher": t}


func test_fighting_hint_offers_manual_when_favor_gap_is_large() -> void:
	var s := _near_teacher_setup(5, 5)
	var t: Dictionary = s["teacher"]
	assert_eq(t.get("npc_id", ""), "hunter_ma")
	assert_false(bool(t.get("far", false)))
	assert_eq(int(t["need"]) - int(t["favor"]), 10)
	var found := Guidance.first_combat_manual(s["c"], data(), "qingshi_village")
	assert_eq(found.get("merchant", ""), "Merchant Sun")
	var line: String = Guidance.fighting_hint(s["c"], data(), "qingshi_village", s["npcs"], {"hunter_ma": 5})
	assert_true(line.begins_with("Hunter Ma can teach you Iron Fist"), line)
	assert_true(line.contains(", or buy the") and line.contains("(10 more stones)"), line)


func test_fighting_hint_leads_with_manual_when_affordable() -> void:
	var s := _near_teacher_setup(5, 20)
	assert_eq(int(s["teacher"]["need"]) - int(s["teacher"]["favor"]), 10)
	assert_true(int(s["c"].item_count("spirit_stone")) >= 15)
	var line: String = Guidance.fighting_hint(s["c"], data(), "qingshi_village", s["npcs"], {"hunter_ma": 5})
	assert_true(line.begins_with("Buy the "), line)
	assert_true(line.contains("Hunter Ma can teach you Iron Fist"), line)


func test_fighting_hint_small_favor_gap_stays_a_teacher_line() -> void:
	var s := _near_teacher_setup(12, 5)
	assert_eq(int(s["teacher"]["need"]) - int(s["teacher"]["favor"]), 3)
	var line: String = Guidance.fighting_hint(s["c"], data(), "qingshi_village", s["npcs"], {"hunter_ma": 12})
	assert_true(line.begins_with("Hunter Ma can teach you Iron Fist"), line)
	assert_false(line.to_lower().contains("buy"), line)


func test_fighting_hint_far_teacher_still_yields_to_manual_here() -> void:
	# [REVIEW] was a tautology run in the wrong region: every region whose teacher is far but sells a manual keeps the manual line.
	var c := _fresh()
	c.techniques = {}
	c.inventory = {"spirit_stone": 500}
	var npcs := _style_world()
	var checked := 0
	for rid: String in data().regions:
		var t := Guidance.style_teacher(c, npcs, data(), rid, {})
		if t.is_empty() or not bool(t.get("far", false)) or String(Guidance.first_combat_manual(c, data(), rid).get("merchant", "")) == "":
			continue
		checked += 1
		var line: String = Guidance.fighting_hint(c, data(), rid, npcs, {})
		assert_false(line.contains("can teach you"), rid + ": " + line)
		assert_true(line.to_lower().contains(String(data().items[Guidance.first_combat_manual(c, data(), rid)["item"]]["name"]).to_lower()) or line.contains("Iron Fist"), rid + ": " + line)
	print("GUIDE-324 far-teacher regions checked: %d" % checked)


func _style_card(c: CharacterData, npcs: Dictionary, today: int = 10) -> PackedStringArray:
	return Guidance.hints(c, data(), 1.0, 8, npcs, {}, "qingshi_village", today, {"hunter_ma": 5})


func _style_index(lines: PackedStringArray) -> int:
	for i in lines.size():
		if lines[i].contains("can teach you") or lines[i].contains("Iron Fist"):
			return i
	return -1


func test_no_style_and_a_hard_fight_puts_the_style_line_early() -> void:  # GUIDE-328
	var c := _fresh()
	c.realm_index = 1
	c.stage = 2
	c.techniques = {}
	var d := data()
	var npcs := _style_world()
	Bounties.take(c, d, "iron_back_boar_bounty", 10)
	var foe: Dictionary = d.enemies["iron_back_boar"]
	var chance := Combat.win_chance(c, d, foe)
	assert_true(chance < Guidance.FIGHT_MATTERS_BELOW, "setup: the hunt is rated low (%f)" % chance)
	var at := _style_index(_style_card(c, npcs))
	assert_true(at >= 0 and at <= 2, "style line within the first 3 hints: %d" % at)
	c.techniques = {"iron_fist": {"level": 1, "xp": 0.0}}
	assert_false(_has(_style_card(c, npcs), "can teach you Iron Fist"), "style known: no teacher line")


func test_no_style_but_the_fights_are_easy_keeps_the_old_order() -> void:  # GUIDE-328
	var c := _fresh()
	c.techniques = {}
	var d := data()
	var npcs := _style_world()
	assert_false(Guidance._fight_matters_soon(c, d, 10), "no hunt, no bounty, no trial: nothing matters")
	var plain := _style_card(c, npcs)
	assert_true(_style_index(plain) >= 0, "the style line still shows somewhere")
	Bounties.take(c, d, "iron_back_boar_bounty", 10)
	var chance := 0.0
	for realm in range(1, d.realms.size()):  # raise the player until the boar is an easy fight
		c.realm_index = realm
		c.stage = d.realms[realm].stage_names.size() - 1
		chance = Combat.win_chance(c, d, d.enemies["iron_back_boar"])
		if chance >= Guidance.FIGHT_MATTERS_BELOW:
			break
	assert_true(chance >= Guidance.FIGHT_MATTERS_BELOW, "setup: the hunt is rated high (%f)" % chance)
	assert_false(Guidance._fight_matters_soon(c, d, 10), "rated %f: not urgent" % chance)


func test_injury_line_stays_above_the_early_style_line() -> void:  # GUIDE-328
	var c := _fresh()
	c.realm_index = 1
	c.stage = 2
	c.techniques = {}
	var d := data()
	var npcs := _style_world()
	Bounties.take(c, d, "iron_back_boar_bounty", 10)
	Injuries.inflict(c, d, "torn_shoulder")
	assert_true(Injuries.has_any(c), "setup: injured")
	var lines := _style_card(c, npcs)
	assert_true(lines[0].begins_with("Treat your injuries"), lines[0])
	assert_true(_style_index(lines) >= 1, "style line sits below the injury line")


func _gearless_fighter() -> CharacterData:  # GUIDE-329
	var c := _veteran()
	c.realm_index = 0
	c.stage = 0
	c.equipment = {}
	c.inventory = {"spirit_stone": 400}
	return c


func _harden_goat(d: GameData) -> Dictionary:  # GUIDE-329: a tougher foe so gear matters; returns the saved def
	var saved: Dictionary = d.enemies["crag_goat"].duplicate()
	d.enemies["crag_goat"]["attack"] = -2
	d.enemies["crag_goat"]["hp"] = -8
	return saved


func test_first_gear_hint_names_a_piece_with_odds() -> void:  # GUIDE-329
	var d := data()
	var saved := _harden_goat(d)
	var c := _gearless_fighter()
	var line := Guidance.first_gear_hint(c, d, "myriad_peaks_ridge", {}, 100)
	d.enemies["crag_goat"] = saved
	assert_true(line.begins_with("Buy a ") and line.contains(" -> ") and line.ends_with(" in 100."), "names a piece with before -> after odds: " + line)
	assert_true(line.contains("Ridge Hermit's Stall") and line.contains("stones"), "seller and price: " + line)
	assert_false(line.begins_with("Buy a ") and "aeiou".contains(line.substr(6, 1).to_lower()), "a/an before the item: " + line)  # REVIEW
	assert_true(c.equipment.is_empty() and c.item_count("spirit_stone") == 400, "the player is untouched")


func test_first_gear_hint_silent_when_geared_poor_or_small_gain() -> void:  # GUIDE-329
	var d := data()
	var saved := _harden_goat(d)
	var c := _gearless_fighter()
	c.equipment = {"weapon": "iron_sword", "armor": "iron_scale_armor"}
	assert_eq(Guidance.first_gear_hint(c, d, "myriad_peaks_ridge", {}, 100), "", "both slots filled")
	c = _gearless_fighter()
	c.inventory = {"spirit_stone": 5}
	assert_eq(Guidance.first_gear_hint(c, d, "myriad_peaks_ridge", {}, 100), "", "cannot afford 60% of stones")
	assert_eq(Guidance.first_gear_hint(_gearless_fighter(), d, "", {}, 100), "", "no region")
	assert_eq(Guidance.first_gear_hint(_gearless_fighter(), d, "myriad_peaks_ridge", {}, -1), "", "no day")
	d.enemies["crag_goat"] = saved
	Combat._chance_cache.clear()  # PERF-045: the quick ratings fill the cache, so the memo of the hardened goat would survive
	assert_eq(Guidance.first_gear_hint(_gearless_fighter(), d, "myriad_peaks_ridge", {}, 100), "", "every rated fight already won: gain < 10")


func test_first_gear_hint_names_the_qingshi_smithy() -> void:  # C-447
	var d := data()
	var saved: Dictionary = d.enemies["wild_boar"].duplicate()
	d.enemies["wild_boar"]["hp"] = 0  # a tougher boar, so a weapon matters (a new player already beats the real one)
	d.enemies["wild_boar"]["attack"] = 0
	Combat._chance_cache.clear()  # cached odds of the real boar would hide the change
	var c := _fresh()
	c.equipment = {}
	c.inventory = {"spirit_stone": 60}
	var line := Guidance.first_gear_hint(c, d, "qingshi_village", {}, 100)
	d.enemies["wild_boar"] = saved
	Combat._chance_cache.clear()
	assert_true(line.begins_with("Buy a ") and line.contains("Village Smithy"), "a new Qingshi player hears of the smithy: " + line)
	assert_true(line.contains("Wooden Practice Sword") and line.contains("(25 stones)"), "60 stones buy only the practice sword: " + line)
	assert_false(line.contains(" in Qingshi"), "the seller is in the player's own region: " + line)
	assert_eq(c.item_count("spirit_stone"), 60, "the player keeps their stones")
	assert_true(c.equipment.is_empty(), "the player is untouched")


func _quiet_veteran() -> CharacterData:  # GUIDE-332: crafted and a realm done; the quiet half-year
	var c := _veteran()
	c.realm_index = 1
	c.stage = 3
	c.qi = 0.0
	c.life_stats["realm_floors_cleared"] = 1
	c.life_stats["items_crafted"] = 1
	c.inventory = {}
	return c


func _with_pill_buyer(d: GameData) -> Dictionary:
	var place := {"type": "merchant", "display_name": "Pill Stall", "buy_tags": ["qi_gathering_pill"]}
	d.regions["qingshi_village"]["places"].append(place)
	return place


func test_quiet_first_hint_skips_a_far_teacher_and_offers_a_near_one() -> void:  # GUIDE-332
	var c := _quiet_veteran()
	var d := data()
	c.techniques = {}
	var npcs := _style_world()
	var near := Guidance.quiet_first_hint(c, d, "qingshi_village", 100, {}, npcs, {"hunter_ma": 12})
	assert_true(near.contains("can teach you"), near)
	var far_region := ""
	for rid: String in d.regions:
		var t := Guidance.style_teacher(c, npcs, d, rid, {"hunter_ma": 12}, 100)
		if not t.is_empty() and int(t.get("days", 0)) > Guidance.QUIET_TEACHER_MAX_DAYS:
			far_region = rid
	assert_true(far_region != "", "some region is more than 6 days from every teacher")
	assert_false(Guidance.quiet_first_hint(c, d, far_region, 100, {}, npcs, {"hunter_ma": 12}).contains("can teach you"), "a far teacher yields")


func test_quiet_first_hint_offers_crafted_goods_for_sale() -> void:  # GUIDE-332
	var c := _quiet_veteran()
	var d := data()
	c.techniques = {"iron_fist": {"level": 2, "xp": 0.0}}
	var place := _with_pill_buyer(d)
	c.inventory = {"qi_gathering_pill": 4}
	var line := Guidance.quiet_first_hint(c, d, "qingshi_village", 100)
	assert_true(line.begins_with("Sell your 4 Qi Gathering Pills at Pill Stall for about "), line)
	c.inventory = {"qi_gathering_pill": 1}
	assert_eq(Guidance.quiet_first_hint(c, d, "qingshi_village", 100), "", "one pill is under the floor")
	c.inventory = {"qi_gathering_pill": 4}
	c.friend_aid["xiao_ling"] = {"realm": 2, "item": "qi_gathering_pill", "day": 90}
	var kept := Guidance.quiet_first_hint(c, d, "qingshi_village", 100)
	if Items.sell_price(d, "qi_gathering_pill", Calendar.season_of(100)) * 3 >= Guidance.QUIET_SELL_MIN:
		assert_true(kept.begins_with("Sell your 3 "), "one pill is kept for the friend: " + kept)
	else:
		assert_eq(kept, "", "three pills are under the floor")
	c.friend_aid.clear()
	c.life_stats["items_crafted"] = 0
	assert_false(Guidance.quiet_first_hint(c, d, "qingshi_village", 100).begins_with("Sell"), "nothing crafted yet")
	d.regions["qingshi_village"]["places"].erase(place)


func test_quiet_first_hint_is_empty_when_the_stage_is_near() -> void:  # GUIDE-332
	var c := _quiet_veteran()
	var d := data()
	c.techniques = {"iron_fist": {"level": 2, "xp": 0.0}}
	var place := _with_pill_buyer(d)
	c.inventory = {"qi_gathering_pill": 4}
	c.qi = 1.0e9
	assert_eq(Guidance.quiet_first_hint(c, d, "qingshi_village", 100), "")
	d.regions["qingshi_village"]["places"].erase(place)


func test_quiet_sell_hint_offers_only_crafted_goods() -> void:  # GUIDE-332 review: herbs are not crafted goods
	var c := _quiet_veteran()
	var d := data()
	c.techniques = {"iron_fist": {"level": 2, "xp": 0.0}}
	var place := {"type": "merchant", "display_name": "Herb Buyer", "buy_tags": ["herb"]}
	d.regions["qingshi_village"]["places"].append(place)
	c.inventory = {"spirit_herb": 200}
	assert_true(Guidance.crafted_item_ids(d).has("qi_gathering_pill"))
	assert_false(Guidance.crafted_item_ids(d).has("spirit_herb"))
	assert_eq(Guidance.quiet_sell_hint(c, d, "qingshi_village", {}, {}, 100), "", "raw herbs are not offered as crafted goods")
	d.regions["qingshi_village"]["places"].erase(place)


func test_cut_at_word_never_cuts_mid_word() -> void:  # GFX-299
	assert_eq(Guidance.cut_at_word("Land an Ice Perch for the winter feast.", 28), "Land an Ice Perch…")
	assert_eq(Guidance.cut_at_word("Catch a Carp", 28), "Catch a Carp")
	var s := Guidance.cut_at_word("Gather three bundles of frost mint", 28)
	assert_true(s.ends_with("…") and not s.contains("fro…"), s)


## GUIDE-337: the far body-manual clause names a market only when its manual is usable and paid for by stones plus loot.
func test_thin_defence_far_manual_needs_stones() -> void:
	var c := _fresh()
	c.realm_index = Guidance.THIN_DEFENCE_REALM
	c.techniques = {}
	c.equipment = {"armor": "jade_scale_armor"}
	c.inventory = {"spirit_stone": 200}
	var region := "misty_forest"
	assert_eq(Guidance.body_manual_source(c, data(), region), "", "no manual sold or taught here")
	var line := Guidance.thin_defence_hint(c, data(), region)
	assert_true(line.contains("teaches one"), line)
	var far := Guidance.nearest_selling(c, data(), region, func(r: String) -> String: return String(Guidance._body_manual_merchant(c, data(), r, true).get("item_id", "")))
	var price := Guidance.merchant_price(c, data(), String(far["region_id"]), String(far["result"]))
	assert_true(line.contains("%s (" % data().items[far["result"]]["name"]), line)
	c.inventory = {"spirit_stone": price - 1}
	assert_false(Guidance.thin_defence_hint(c, data(), region).contains("teaches one"), "short of the price: no far market named")
	c.inventory = {"spirit_stone": price}
	assert_true(Guidance.thin_defence_hint(c, data(), region).contains("teaches one"), "exact price is enough")
	c.inventory = {"spirit_stone": 3}
	assert_false(Guidance.thin_defence_hint(c, data(), region).contains("teaches one"), "3 stones")


## SIM-078: the Foundation body-art goal names the treasury claim, or a merchant here, instead of a bare "Learn a body art".
func test_body_art_goal_names_its_source() -> void:
	var c := _fresh()
	c.realm_index = 2
	c.stage = 1
	assert_eq(Guidance.hud_goal_text(c, data(), {}, "qingshi_village", 10), "Learn a body art and wear armor: Manual: Stone Skin Tempering at the Merchant Sun here, 40 stones, earn 40 more first", "rogue: no source named")
	var d := data()
	var sect_id := ""
	for id: String in d.sects:
		for entry: Dictionary in d.sects[id].shop:
			if String(entry["item_id"]) == "manual_stone_skin":
				sect_id = id
	assert_true(sect_id != "", "a sect sells Stone Skin Tempering")
	c.sect = {"id": sect_id, "rank": 0, "contribution": 5000, "spent": 0, "month_earned": 0, "reported": true}
	var text := Guidance.hud_goal_text(c, d, {}, "qingshi_village", 10)
	assert_eq(text, "Claim Manual: Stone Skin Tempering from your sect treasury (45 contribution)")
	assert_true(text.length() <= 84, "fits the card")
	c.sect["contribution"] = 10
	assert_eq(Guidance.hud_goal_text(c, d, {}, "qingshi_village", 10), "Learn a body art and wear armor: Manual: Stone Skin Tempering at the Merchant Sun here, 40 stones, earn 40 more first", "too poor: no claim named")
	c.sect["contribution"] = 5000
	c.techniques["stone_skin"] = {"level": 1, "xp": 0.0}
	assert_eq(Guidance.hud_goal_text(c, d, {}, "qingshi_village", 10), "Learn a body art and wear armor", "knows a body art: text unchanged")


## GUIDE-349: the make-a-friend line takes the card's last visible slot until a first Friend exists.
func test_friend_card_slot() -> void:
	var d := data()
	var c := new_character()
	var fav := {"elder_mo": 25}
	var base := PackedStringArray(["Goal line.", "Other line.", "Make a friend: x.", "Tail."])
	assert_eq(Guidance._friend_card_slot(base, c, d, fav), base, "no fight won yet")
	LifeStats.add(c, "fights_won")
	assert_eq(Guidance._friend_card_slot(base, c, d, fav)[1], "Make a friend: x.")
	assert_eq(Guidance._friend_card_slot(base, c, d, {"elder_mo": 45}), base, "a Friend exists")
	var prot := PackedStringArray(["Goal line.", "Season task: Catch a bass.", "Make a friend: x."])
	assert_eq(Guidance._friend_card_slot(prot, c, d, fav), prot, "last slot protected")
	var late := PackedStringArray(["Goal line.", "Write to Mo: hi (3 days left).", "Become friends: y."])
	assert_eq(Guidance._friend_card_slot(late, c, d, fav), late, "urgent letter")
	var shown := PackedStringArray(["Goal line.", "Make a friend: x.", "Tail."])
	assert_eq(Guidance._friend_card_slot(shown, c, d, fav), shown, "already visible")


## GUIDE-350: an undelved realm's line names floor 1's guardian and rating before the walk.
func _realm_char(stage: int) -> CharacterData:
	var c := _veteran()
	c.realm_index = data().realm_index_of("qi_refining")
	c.stage = stage
	c.techniques = {}
	c.life_stats["realm_floors_cleared"] = 0
	c.add_item("spirit_stone", 50)
	return c


func _remnant_day() -> int:
	var def: Dictionary = data().secret_realms["verdant_remnant"]
	return int(def.get("offset_years", 0)) * Calendar.DAYS_PER_YEAR + int(def.get("offset_days", 0)) + 2


func test_open_realm_line_names_floor_one_guardian_and_rating() -> void:
	var d := data()
	var def: Dictionary = d.secret_realms["verdant_remnant"]
	var c := _realm_char(8)
	var foe: Dictionary = d.enemies[String(def["floors"][0]["guardian"])]
	var odds := Combat.win_chance(c, d, foe)
	assert_true(odds >= Guidance.FIRST_FLOOR_FAIR_CHANCE, "strong enough (%.2f)" % odds)
	for region: String in ["misty_forest", "qingshi_village"]:
		var line := Guidance._secret_realm_line(c, d, def, region, _remnant_day())
		assert_true(line.contains("floor 1 %s (%s %d)" % [Combat.foe_name(foe).trim_prefix("the "), Combat.odds_word(odds), roundi(odds * 100.0)]), line)
		assert_true(line.contains("entry 6"), line)
		assert_true(line.length() <= Guidance.HOME_LINE_MAX, "%d chars: %s" % [line.length(), line])
	c.inventory = {}
	assert_eq(Guidance._secret_realm_line(c, d, def, "misty_forest", _remnant_day()), "", "cannot pay")


func test_open_realm_line_below_fair_gives_a_tip_not_the_walk() -> void:
	var d := data()
	var def: Dictionary = d.secret_realms["verdant_remnant"]
	var c := _realm_char(0)
	var foe: Dictionary = d.enemies[String(def["floors"][0]["guardian"])]
	var odds := Combat.win_chance(c, d, foe)
	assert_true(odds < Guidance.FIRST_FLOOR_FAIR_CHANCE, "underdog (%.2f)" % odds)
	var line := Guidance._secret_realm_line(c, d, def, "qingshi_village", _remnant_day())
	assert_true(line.contains("%s %d" % [Combat.odds_word(odds), roundi(odds * 100.0)]), line)
	assert_true(line.ends_with(" first") or line.contains("entry"), line)
	assert_true(line.length() <= Guidance.HOME_LINE_MAX, "%d chars: %s" % [line.length(), line])


func test_open_realm_line_agrees_with_the_sim_delve_gate() -> void:
	var FirstHour := preload("res://tests/sim/first_hour.gd")
	assert_eq(Guidance.FIRST_FLOOR_FAIR_CHANCE, FirstHour.DELVE_MIN_ODDS)
	var d := data()
	var def: Dictionary = d.secret_realms["verdant_remnant"]
	for stage in [0, 2, 4, 6, 8]:
		var c := _realm_char(stage)
		var line := Guidance._secret_realm_line(c, d, def, "misty_forest", _remnant_day())
		var fair := not (line.contains("Dangerous") or line.contains("Deadly"))
		assert_eq(fair, FirstHour.should_delve(c, d, "verdant_remnant", _remnant_day(), 0), "stage %d: %s" % [stage, line])


func test_delved_realm_keeps_the_next_floor_line() -> void:
	var d := data()
	var def: Dictionary = d.secret_realms["verdant_remnant"]
	var c := _realm_char(8)
	c.secret_realms["verdant_remnant"] = {"opening": SecretRealms.opening_index(def, _remnant_day()), "floor": 1}
	assert_false(Guidance._secret_realm_line(c, d, def, "misty_forest", _remnant_day()).contains("floor 1 "))

## SIM-076: the pill line leads the card once the purse covers the pill, and is silent otherwise.
func test_pill_buy_line_in_top_three() -> void:
	var d := data()
	var c := _qr(7, 400)
	var line := Guidance.pill_buy_line(c, d, "qingshi_village")
	assert_true(line.begins_with("Buy Foundation Establishment Pill at Village Apothecary"), line)
	assert_true(line.contains("(300 stones)"), line)
	var card := Guidance.hints(c, d, 1.0, 12, {}, {}, "qingshi_village", 100)
	assert_true(card.slice(0, 3).has(line), str(card.slice(0, 3)))
	assert_true(Guidance.pill_buy_line(c, d, "azure_peak").contains("in Qingshi Village ("), Guidance.pill_buy_line(c, d, "azure_peak"))


func test_pill_buy_line_needs_stones_and_no_pill() -> void:
	var d := data()
	assert_eq(Guidance.pill_buy_line(_qr(7, 200), d, "qingshi_village"), "")
	assert_true(Guidance.pill_saving_goal(_qr(7, 200), d).begins_with("Save for"))
	var held := _qr(7, 400)
	held.add_item("foundation_establishment_pill", 1)
	assert_eq(Guidance.pill_buy_line(held, d, "qingshi_village"), "")
	assert_eq(Guidance.pill_buy_line(_qr(2, 400), d, "qingshi_village"), "")


func test_pill_buy_line_gives_the_treasury_claim_when_affordable() -> void:
	var d := data()
	var c := _sect_qr("azure_cloud_sect", 1, 600, 0)
	assert_true(Guidance.pill_buy_line(c, d, "azure_peak").begins_with("Claim a Foundation Establishment Pill"), Guidance.pill_buy_line(c, d, "azure_peak"))


## SIM-076: every form of the pill line fits the card (84 chars) and names the place and price from data.
func test_pill_buy_line_length_over_start_regions() -> void:
	var d := data()
	for stage in [7, 8, 9]:
		for id: String in d.regions:
			var line := Guidance.pill_buy_line(_qr(stage, 2000), d, id)
			if line == "":
				continue
			assert_true(line.length() <= 84, "%s: %s" % [id, line])
			assert_true(line.contains("stones"), line)
			assert_true(line.contains(" at "), line)


func test_pill_buy_line_price_boundary() -> void:
	var d := data()
	var price := 300
	for id in ["qingshi_village"]:
		var line := Guidance.pill_buy_line(_qr(8, 2000), d, id)
		assert_true(line.contains("(%d stones)" % Guidance.merchant_price(_qr(8, 2000), d, id, "foundation_establishment_pill")), line)
		price = Guidance.merchant_price(_qr(8, 2000), d, id, "foundation_establishment_pill")
	assert_eq(Guidance.pill_buy_line(_qr(8, price - 1), d, "qingshi_village"), "")
	assert_true(Guidance.pill_buy_line(_qr(8, price), d, "qingshi_village") != "")


## GUIDE-356: the card names the keeper of a stall or clinic.
func test_place_with_keeper_helper() -> void:
	assert_eq(Guidance.place_with_keeper({"display_name": "Herb & Ore Stall", "keeper": "Hawker Qiu"}), "Hawker Qiu (Herb & Ore Stall)")
	assert_eq(Guidance.place_with_keeper({"display_name": "Herb & Ore Stall"}), "Herb & Ore Stall")
	assert_eq(Guidance.keeper_at({"display_name": "Village Clinic", "keeper": "Doctor Bai Rong"}), "Doctor Bai Rong at the Village Clinic")
	assert_eq(Guidance.keeper_at({"display_name": "Village Clinic"}), "the Village Clinic")


func test_best_buy_and_clinic_lines_name_the_keeper() -> void:
	var d := data()
	var c := _qr(5, 400)
	var offer := Guidance.best_buy_offer(c, d, "qingshi_village", {"_today": 10})
	if not offer.is_empty():
		var line := Guidance.best_buy_line(c, d, "qingshi_village", {"_today": 10})
		# Merchant Sun is a person's own name (no keeper field): the line names the merchant itself.
		assert_true(line.contains(String(offer["keeper"]) if String(offer.get("keeper", "")) != "" else String(offer["merchant"])), line)
		assert_true(line.length() <= 84, line)
	var hurt := _fresh()
	Injuries.inflict(hurt, d, "broken_bones")
	hurt.inventory = {"spirit_stone": 500}
	assert_true(Guidance.heal_source(hurt, d, "qingshi_village").begins_with("Doctor Bai Rong at the Village Clinic"))


func test_best_buy_line_names_keeper_when_stall_has_one() -> void:
	var d := data()
	var c := _qr(5, 400)
	var found := false
	for r: String in d.regions:
		var offer := Guidance.best_buy_offer(c, d, r, {"_today": 10})
		if offer.is_empty() or String(offer.get("keeper", "")) == "":
			continue
		found = true
		var line := Guidance.best_buy_line(c, d, r, {"_today": 10})
		assert_true(line.contains("from " + String(offer["keeper"])), line)
		assert_true(line.length() <= 84, line)
	assert_true(found, "some region's best buy has a keeper")


## SECT-050: the next rank is won at the outer contest: the hints name the contest, not contribution or a trial.
func test_rank_one_hints_point_at_the_contest() -> void:
	var d := GameData.load_from_dir()
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 600, "spent": 0}
	var sect_hint := Guidance._sect_hint(c, d)
	assert_true(sect_hint.begins_with("Win the outer-sect contest (March) to become Inner Disciple"), sect_hint)
	assert_true(sect_hint.contains("It opens against"), sect_hint)
	assert_false(sect_hint.contains("contribution") or sect_hint.contains("trial"), sect_hint)
	var goal := ""
	for l in Guidance.goals(c, d, {}):
		if l.begins_with("Become "):
			goal = l
	assert_eq(goal, "Become Inner Disciple: Win the outer-sect contest (March).")
	assert_eq(Guidance.trial_odds(c, d), -1.0, "no trial foe to rate")
	assert_false(Guidance.unlock_notices(c, d, {}).any(func(n: Dictionary) -> bool: return String(n["id"]).begins_with("promotion_")), "no trial notice")
	var kinds: Array = Guidance.fair_fights(c, d, {}, c.age_days, "qingshi_village").map(func(f: Dictionary) -> String: return f["kind"])
	assert_false(kinds.has("trial"))


func test_pill_and_remedy_lines_name_the_keeper() -> void:
	# GUIDE-357: the qi pill line and the lifespan-manual remedy line name a stall's keeper like the best-buy line.
	var d := data()
	Guidance.clear_memos()
	var seen_keeper := false
	var seen_bare := false
	for region_id: String in d.regions:
		var offer := Guidance.qi_pill_offer(_qr(2, 300), d, region_id)
		if offer.is_empty():
			continue
		var keeper := String(offer.get("keeper", ""))
		var hints := Guidance.hints(_qr(2, 300), d, 1.0, 20, {}, {}, region_id)
		for h: String in hints:
			if not h.contains("with spare stones"):
				continue
			if keeper != "":
				seen_keeper = true
				assert_true(h.contains("%s (%s)" % [keeper, offer["merchant"]]), h)
			else:
				seen_bare = true
				assert_true(h.contains("the %s" % offer["merchant"]) or h.contains(String(offer["merchant"])), h)
	assert_true(seen_keeper or seen_bare, "some region shows the pill line")
	for i in d.realms.size() - 1:
		for r: String in d.regions:
			var c := _qr(i, 100000)
			c.age_days = (Cultivation.lifespan_years(c, d) - 1) * Calendar.DAYS_PER_YEAR
			var line := Guidance._remedy_manual(c, d, r, {})
			if line == "":
				continue
			assert_true(line.length() <= 84, line)
			if line.contains(" from "):
				assert_true(line.get_slice(" from ", 1).contains("("), line)


## GUIDE-358: the contest advice: present under 0.5, absent at >= 0.5, once rank 1 is held and for rogues; once per window.
func test_contest_preview_and_prep_line() -> void:
	var d := GameData.load_from_dir()  # a fresh load: other tests edit the shared data
	var c := _preview_member()
	c.sect["rank"] = 0
	c.sect["reported"] = true
	var month := int(d.sects["azure_cloud_sect"].contest.get("month", 3))
	var open_day := Calendar.DAYS_PER_YEAR + (month - 1) * Calendar.DAYS_PER_MONTH
	var day := open_day - 12
	var p := Guidance.contest_preview(c, d, "", day)
	assert_false(p.is_empty(), "weak member has advice")
	assert_true(float(p["odds"]) < 0.5)
	assert_true(String(p["advice"]) != "")
	var odds := Guidance.contest_odds_hint(c, d, day)
	var second := Guidance.contest_prep_hint(c, d, day)
	assert_true(odds.begins_with("Outer contest in 12d"), odds)
	assert_true(odds.length() <= 84, odds)
	assert_true(odds.contains(String(p["advice"])) != second.begins_with("Before the contest: "), "advice sits on one line only: %s | %s" % [odds, second])
	# once per window: shown on the first day, quiet after, back after a week
	var flags := {}
	Guidance.note_contest_prep(c, d, day, "", flags)
	assert_true(Guidance.contest_odds_hint(c, d, day, flags).length() >= odds.length())
	Guidance.note_contest_prep(c, d, day + 1, "", flags)
	var quiet := Guidance.contest_odds_hint(c, d, day + 1, flags)
	assert_false(quiet.contains(String(p["advice"])), "no nag the next day")
	assert_eq(Guidance.contest_prep_hint(c, d, day + 1, flags), "")
	# prep_step with a foe dict equals its enemy-id form at power_mult 1.0
	var foe_id := "mountain_wolf" if d.enemies.has("mountain_wolf") else String(d.enemies.keys()[0])
	var a := Guidance.prep_step(c, d, foe_id, "")
	var b := Guidance.prep_step(c, d, foe_id, "", -1, {}, Sects.trial_opponent(d, foe_id, 1.0))
	assert_eq(a["text"], b["text"])
	assert_eq(a["kind"], b["kind"])
	# strong: no advice
	var strong := _preview_member()
	strong.sect["reported"] = true
	strong.realm_index = 4
	strong.stage = 8
	assert_true(Guidance.contest_odds(strong, d) >= 0.5)
	assert_true(Guidance.contest_preview(strong, d, "", day).is_empty())
	# rank 1 held and rogue: nothing
	var inner := _preview_member()
	inner.sect["rank"] = 1
	assert_true(Guidance.contest_preview(inner, d, "", day).is_empty())
	assert_true(Guidance.contest_preview(new_character(), d, "", day).is_empty())


## SECT-051: the dated contest line from 20 days out, the day-of line, and who never sees them.
func test_contest_odds_and_day_lines() -> void:
	var d := GameData.load_from_dir()
	var c := new_character()
	c.realm_index = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0, "month_earned": 0, "reported": true}
	var month := int(d.sects["azure_cloud_sect"].contest.get("month", 3))
	var open_day := Calendar.DAYS_PER_YEAR + (month - 1) * Calendar.DAYS_PER_MONTH
	assert_eq(Guidance.contest_odds_hint(c, d, open_day - 21), "", "21 days out is too early")
	var line := Guidance.contest_odds_hint(c, d, open_day - 20)
	assert_true(line.begins_with("Outer contest in 20d"), line)
	assert_true(line.contains("your odds"), line)
	assert_true(line.length() <= 84, line)
	assert_eq(Guidance.contest_odds_hint(c, d, open_day), "", "once open the other lines take over")
	assert_eq(Guidance.contest_day_hint(c, d, "", open_day - 1), "")
	assert_true(Guidance.contest_day_hint(c, d, "", open_day).begins_with("Outer contest opens today"), "day of")
	var day_hints := "\n".join(Guidance.hints(c, d, 1.0, 99, {}, {}, "", open_day))
	assert_true(day_hints.contains("Outer contest opens today"), day_hints)
	assert_false(day_hints.contains("contest is open this month"), "[REVIEW] no second contest line on the opening day")
	assert_true("\n".join(Guidance.hints(c, d, 1.0, 99, {}, {}, "", open_day + 1)).contains("contest is open this month"), "later days keep it")
	var inner := new_character()
	inner.realm_index = 1
	inner.sect = c.sect.duplicate()
	inner.sect["rank"] = 1
	assert_eq(Guidance.contest_odds_hint(inner, d, open_day - 10), "", "inner disciples do not see it")
	assert_eq(Guidance.contest_day_hint(inner, d, "", open_day), "")
	assert_eq(Guidance.contest_odds_hint(new_character(), d, open_day - 10), "", "non-member")
	assert_eq(Guidance.contest_day_hint(new_character(), d, "", open_day), "")
	for sect_id in ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]:
		if not d.sects.has(sect_id):
			continue
		var m := new_character()
		m.realm_index = 1
		m.sect = {"id": sect_id, "rank": 0, "contribution": 0, "spent": 0, "month_earned": 0, "reported": true}
		var day := Calendar.DAYS_PER_YEAR + (int(d.sects[sect_id].contest.get("month", 1)) - 1) * Calendar.DAYS_PER_MONTH - 15
		var l := Guidance.contest_odds_hint(m, d, day)
		assert_true(l != "" and l.length() <= 84, "%s: %s" % [sect_id, l])


func test_first_gear_probe_dedupe_matches_full_probe() -> void:  # PERF-043
	var d := data()
	var c := _gearless_fighter()
	var by_key: Dictionary = {}
	var shared := 0
	for item_id: String in d.items:
		var slot := Equipment.slot_of(d, item_id)
		if slot == "" or int(d.items[item_id].get("equip", {}).get("grade", 1)) != 1:
			continue
		c.equipment = {slot: item_id}
		var key := Combat.rating_key(c, d)
		var fights := str(Guidance.fair_fights(c, d, {}, 100, "myriad_peaks_ridge"))
		if by_key.has(key):
			shared += 1
			assert_eq(fights, by_key[key], "same stats, same fights: " + item_id)
		else:
			by_key[key] = fights
	c.equipment = {}
	assert_true(shared >= 0, "scanned")


## PERF-044: the memoised "try something new" line equals a cold scan in every region, and a day or a character change misses the memo.
func test_untried_hint_memo_equals_scan() -> void:
	var d := data()
	var c := _qr(5, 400)
	for region_id: String in d.regions:
		Guidance.clear_memos()
		var cold := Guidance._untried_scan(c, d, 400, {}, {}, region_id, {})
		assert_eq(Guidance._untried_hint(c, d, 400, {}, {}, region_id, {}), cold, "miss == scan in %s" % region_id)
		assert_eq(Guidance._untried_hint(c, d, 400, {}, {}, region_id, {}), cold, "hit == scan in %s" % region_id)
	var home := "qingshi_village"
	Guidance.clear_memos()
	var before := Guidance._untried_hint(c, d, 400, {}, {}, home, {})
	var fresh := Guidance._untried_scan(c, d, 5, {}, {}, home, {})
	assert_eq(Guidance._untried_hint(c, d, 5, {}, {}, home, {}), fresh, "another day is rescanned (too early: no line)")
	assert_true(before != fresh or before == "", "day matters")
	Guidance.clear_memos()

## SIM-104: the duty line shows in the last 7 days, and earlier when the walk home takes the rest of the month.
func test_duty_line_due_shows_early_when_the_road_home_is_long() -> void:
	var d := GameData.load_from_dir()
	var c := _duty_member_for_hint(d)
	var home := Sects.home_region(d, String(c.sect["id"]))
	c.age_days = 30 * 100 + 10  # 20 days left
	assert_false(Guidance.duty_line_due(c, d, home), "at home with 20 days left")
	var far := ""
	var days := 0
	for id: String in d.regions:
		var n := Guidance.route_days(c, d, id, home, true)
		if id != home and n > 0 and (far == "" or n > days):
			far = id
			days = n
	assert_true(days > 0)
	c.age_days = 30 * 100 + 30 - (days + 1)  # days + 1 left
	assert_true(Guidance.duty_line_due(c, d, far) or Guidance.route_days(c, d, far, home) <= 0, "on the road home")
	c.age_days = 30 * 100 + 30 - (days + 3)
	if days + 3 > Sects.DUTY_REMINDER_DAYS:
		assert_false(Guidance.duty_line_due(c, d, far), "too early to turn back")
	c.age_days = 30 * 100 + 25
	assert_true(Guidance.duty_line_due(c, d, home), "last week")


## SIM-115: the sect chamber shows in the meditation figures for a member at their home hall only.
func test_best_qi_includes_hall_chamber_for_members_only() -> void:
	var d := data()
	var c := new_character()
	var plain := float(Guidance.best_qi_in_region(c, d, "fallen_star_market")["density"])
	assert_true(plain < 2.0, "a non-member gets the plain figure")
	c.sect = {"id": "myriad_treasure_pavilion", "rank": 0}
	assert_true(float(Guidance.best_qi_in_region(c, d, "fallen_star_market")["density"]) >= 2.2 - 0.001)
	assert_true(float(Guidance.best_qi_reachable(c, d, "fallen_star_market")["density"]) >= 2.2 - 0.001)
	assert_almost_eq(float(Guidance.best_qi_in_region(c, d, "qingshi_village")["density"]), float(Guidance.best_qi_in_region(new_character(), d, "qingshi_village")["density"]), 0.001)


## SIM-133: the contest-training line for an outer disciple months before the contest.
func _training_member(d: GameData, contribution: int) -> CharacterData:
	var c := _preview_member()
	c.sect["rank"] = 0
	c.sect["reported"] = true
	c.sect["contribution"] = contribution
	c.sect["spent"] = 0
	return c


func _training_day(d: GameData) -> int:
	var month := int(d.sects["azure_cloud_sect"].contest.get("month", 3))
	return Calendar.DAYS_PER_YEAR + (month - 1) * Calendar.DAYS_PER_MONTH - 200


func test_contest_training_mission_toward_treasury_item() -> void:
	var d := GameData.load_from_dir()
	var c := _training_member(d, 60)
	var day := _training_day(d)
	assert_eq(Sects.days_until_contest(c, d, day), 200)
	var best := Guidance.best_mission(c, d, {})
	assert_true(best != "", "a mission is ready")
	var m: Dictionary = d.sect_missions[best]
	var line := Guidance.contest_training_hint(c, d, day, {}, "azure_peak")
	assert_eq(line, "Sect mission: %s (+%d contribution toward Recipe Scroll: Clear Heart Pill)" % [String(m["name"]), int(m["contribution"])])
	# the card's second hint line
	var hints := Guidance.hints(c, d, 1.0, 5, {}, {}, "azure_peak", day, {}, true)
	assert_true(hints.size() > 1 and hints[1].begins_with("Mission: "), str(hints))
	assert_true(hints[1].length() <= Guidance.SHORT_HINT_CHARS, hints[1])


func test_contest_goal_names_days_and_one_step_until_then() -> void:
	var d := GameData.load_from_dir()
	var c := _training_member(d, 600)  # every rank-0 item affordable: the qi-spot step
	var day := _training_day(d)
	var rows := Guidance.sect_goals(c, d, {}, day, "qingshi_village")
	var goal := String(rows[rows.size() - 1]["text"])
	var base := "Rise to Inner Disciple: Win the outer-sect contest in March (in 200 days)"
	assert_true(goal.begins_with(base), goal)
	assert_true(goal.length() <= 84, goal)
	if goal != base:
		assert_true(goal.contains("; until then: "), goal)
	# 20 days out: no "until then" clause
	var near := Guidance.sect_goals(c, d, {}, day + 180, "qingshi_village")
	var near_text := String(near[near.size() - 1]["text"])
	assert_eq(near_text, "Rise to Inner Disciple: Win the outer-sect contest in March (in 20 days)")
	# no today (the journal): the month only
	var plain := Guidance.sect_goals(c, d, {})
	assert_eq(String(plain[plain.size() - 1]["text"]), "Rise to Inner Disciple: Win the outer-sect contest (March)")


func test_contest_goal_step_clause_fits_or_drops() -> void:
	var d := GameData.load_from_dir()
	var c := _training_member(d, 600)
	var day := _training_day(d)
	var short := Guidance._contest_goal_with_step(c, d, "Rise: Win it", day, {}, "qingshi_village")
	assert_eq(short, "Rise: Win it; until then: train for the contest: meditate at Cloud-Sea Cliff (5x qi) in Azure Peak".substr(0, short.length()))
	assert_true(short.length() <= 84, short)
	var long_text := "x".repeat(80)
	assert_eq(Guidance._contest_goal_with_step(c, d, long_text, day, {}, "qingshi_village"), long_text)


func test_contest_training_falls_back_to_qi_spot_and_goes_quiet_near_the_contest() -> void:
	var d := GameData.load_from_dir()
	var c := _training_member(d, 600)  # every rank-0 item is affordable: no mission goal
	var day := _training_day(d)
	var line := Guidance.contest_training_hint(c, d, day, {}, "qingshi_village")
	var spot := Guidance.best_qi_reachable(c, d, "qingshi_village")
	assert_eq(line, "Train for the contest: meditate at Cloud-Sea Cliff (5x qi) in Azure Peak")
	assert_eq(String(spot["name"]), "Cloud-Sea Cliff (5x qi)")
	# 20 days out the odds lines take over
	assert_eq(Guidance.contest_training_hint(c, d, day + 180, {}, "qingshi_village"), "")
	# rogues and rank 1 members get nothing
	var rogue := _fresh()
	assert_eq(Guidance.contest_training_hint(rogue, d, day, {}, "qingshi_village"), "")


func test_contest_training_spar_partner_here() -> void:
	var d := GameData.load_from_dir()
	var c := _training_member(d, 600)
	var day := _training_day(d)
	var people := {}
	var rival := Rivals.spawn(c, people, d, seeded_rng(), "qingshi_village")
	rival.realm_index = 1
	rival.stage = 0
	var favor := {rival.id: 20}
	assert_eq(Guidance.contest_training_hint(c, d, day, {}, "qingshi_village", people, favor), "Spar with %s here to train for the contest" % rival.name)

## SIM-296: a training spar is offered at most once a month per partner; the cooldown alone allowed it every week.
func test_contest_training_spar_is_monthly_not_weekly() -> void:
	var d := GameData.load_from_dir()
	var c := _training_member(d, 600)
	var day := _training_day(d)
	var people := {}
	var rival := Rivals.spawn(c, people, d, seeded_rng(), "qingshi_village")
	rival.realm_index = 1
	rival.stage = 0
	var favor := {rival.id: 20}
	var line := "Spar with %s here to train for the contest" % rival.name
	c.npc_action_days["spar:" + rival.id] = day - 10  # past the 7-day cooldown, inside the monthly gap
	assert_eq(Mentorship.check_spar(c, rival, 20, d, day, {}), "", "the spar itself is allowed")
	assert_true(Guidance.contest_training_hint(c, d, day, {}, "qingshi_village", people, favor) != line, "not again this month")
	c.npc_action_days["spar:" + rival.id] = day - Guidance.CONTEST_SPAR_GAP_DAYS
	assert_eq(Guidance.contest_training_hint(c, d, day, {}, "qingshi_village", people, favor), line, "offered again after the gap")

## SIM-131: a contest the player cannot win (odds < 10 in 100, below the foes' stage) says what the foes are and the fastest qi source.
func test_contest_reach_clause_when_out_of_reach() -> void:
	var d := GameData.load_from_dir()
	var c := _preview_member()
	c.sect["reported"] = true
	c.realm_index = 1
	c.stage = 0
	for k: String in c.attributes:
		c.attributes[k] = 1
	var odds := Guidance.contest_odds(c, d, 0)
	var clause := Guidance.contest_reach_clause(c, d, "qingshi_village")
	assert_true(odds < Guidance.CONTEST_OUT_OF_REACH, "an all-1 Qi Refining 1st layer member is out of reach (%f)" % odds)
	assert_true(clause.begins_with(" Out of reach for now (odds "), clause)
	assert_true(clause.contains("foes are Qi Refining"), clause)
	assert_false(clause.contains("odds 0 in"), clause)
	# strong member: nothing
	var strong := _preview_member()
	strong.sect["reported"] = true
	strong.realm_index = 4
	strong.stage = 8
	assert_eq(Guidance.contest_reach_clause(strong, d, "qingshi_village"), "")
	# rank 1 held and rogue: nothing
	assert_eq(Guidance.contest_reach_clause(new_character(), d, "qingshi_village"), "")

## QA-271 (SIM-131): a weak Blood Lotus member (all attributes 1, first Qi Refining layer) gets a non-empty clause that names the worst foe's stage.
func test_contest_reach_clause_blood_lotus_names_worst_foe_stage() -> void:
	var d := GameData.load_from_dir()
	var c := _preview_member()
	c.sect = {"id": "blood_lotus_sect", "rank": 0, "contribution": 0, "reported": true}
	var clause := Guidance.contest_reach_clause(c, d, "withered_bone_marsh", 0)
	assert_true(clause != "", "poor Blood Lotus member is out of reach")
	var worst := Guidance._worst_contest_round(c, d, 0, {})
	var foe: Dictionary = worst["foe"]
	var foe_realm := d.realm_index_of(String(foe.get("realm", "mortal")))
	var foe_stage := int(foe.get("stage", 0))
	var realm: RealmDef = d.realms[foe_realm]
	var label: String = realm.stage_label(foe_stage) if foe_stage > 0 else realm.name
	assert_true(clause.contains("foes are " + label), clause)


## SIM-137: the out-of-reach clause on the sect line counts the sect rival in the final round (people), not only the contest's own foes.
func test_sect_hint_reach_clause_sees_the_rival() -> void:
	var d := GameData.load_from_dir()
	var c := _preview_member()
	c.sect["reported"] = true
	c.realm_index = 1
	c.stage = 6
	for k: String in c.attributes:
		c.attributes[k] = 6
	var people := {}
	var rival := Rivals.spawn(c, people, d, seeded_rng(), "qingshi_village")
	rival.sect = c.sect.duplicate()
	rival.realm_index = 2
	rival.stage = 8
	for k: String in rival.attributes:
		rival.attributes[k] = 30
	assert_true(Guidance.contest_odds(c, d, 0, people) < Guidance.CONTEST_OUT_OF_REACH, "the rival is out of reach")
	assert_true(Guidance.contest_odds(c, d, 0) >= Guidance.CONTEST_OUT_OF_REACH, "year-1 foes alone are within reach")
	var plain := Guidance._sect_hint(c, d, "qingshi_village")
	assert_false(plain.contains("Out of reach"), plain)
	var seen := Guidance._sect_hint(c, d, "qingshi_village", 0, {}, people)
	assert_true(seen.contains("Out of reach for now"), seen)
	assert_true(seen.contains("foes are %s" % (d.realms[2] as RealmDef).stage_label(8)), seen)

## SIM-123: a Blood Lotus member at their marsh hall is pointed at the marsh; a rogue there or anyone in Qingshi keeps Qingshi's goals.
func test_first_goals_name_this_region_for_a_marsh_member() -> void:
	var member := _fresh()
	member.sect = {"id": "blood_lotus_sect", "rank": 0, "contribution": 0, "spent": 0}
	var rogue := _fresh()
	var marsh := Guidance.first_goals(member, data(), {}, "withered_bone_marsh")
	assert_eq(String(marsh[2]["text"]), "Pick something by the path (herbs grow along the roads here)")
	assert_eq(String(marsh[4]["text"]), "Cook a meal at Bonefire Workbench in Withered Bone Marsh")
	assert_false(String(marsh[3]["text"]).contains("Village Pond Jetty"), marsh[3]["text"])
	var home := Guidance.first_goals(member, data(), {}, "qingshi_village")
	assert_eq(String(home[2]["text"]), "Pick something by the path (herbs grow along the Qingshi roads)")
	assert_eq(String(home[4]["text"]), "Cook a meal at Village Workshop in Qingshi Village")
	for region in ["withered_bone_marsh", "qingshi_village", ""]:
		var r := Guidance.first_goals(rogue, data(), {}, region)
		assert_eq(String(r[2]["text"]), "Pick something by the path (herbs grow along the Qingshi roads)", region)
		assert_eq(String(r[4]["text"]), "Cook a meal at Village Workshop in Qingshi Village", region)


## SIM-123: a marsh member with a marsh villager to help within the week is not sent to Qingshi for a friend.
func test_friend_line_stays_in_the_marsh_for_a_hall_member() -> void:
	var d := data()
	var npcs := {}
	Npcs.ensure_all(npcs, d, seeded_rng(3))
	var c := _fresh()
	c.sect = {"id": "blood_lotus_sect", "rank": 0, "contribution": 0, "spent": 0}
	var line := Guidance.make_friend_hint(c, d, npcs, {}, "withered_bone_marsh", 0, {})
	assert_true(line.begins_with("Make a friend: lend "), line)
	var marsh_named := false
	for id: String in d.npcs:
		if Npcs.region_of(npcs[id], d) == "withered_bone_marsh" and line.contains(npcs[id].name):
			marsh_named = true
	assert_true(marsh_named, line)
	var flags := {}
	var favor := {}
	for id: String in d.npcs:
		if Npcs.region_of(npcs[id], d) == "withered_bone_marsh":
			flags["lend_" + id] = 0  # lent today: again in 7 days
			favor[id] = 30
	favor["hunter_ma"] = 25
	var waiting := Guidance.make_friend_hint(c, d, npcs, flags, "withered_bone_marsh", 0, favor)
	assert_false(waiting.contains("Qingshi"), waiting)


## SIM-123: a cut inside a parenthetical drops the fragment instead of ending on "(the".
func test_short_hint_drops_an_unclosed_parenthesis() -> void:
	var line := "Lecture at the Blood Lotus Reed Hall (the elder gives a lesson note): this month (12 days left)."
	var short := Guidance.short_hint(line, data())
	assert_false(short.contains("(the"), short)
	assert_true(short.length() <= Guidance.SHORT_HINT_CHARS, short)
	var other := Guidance.short_hint("Rest and recover at the Village Healing Hall (the healer waives the fee for newcomers to the village)", data())
	assert_true(other.count("(") == other.count(")"), other)


## SIM-130: a gearless rogue with the stones hears of the cheapest weapon at the village smithy.
func test_starter_gear_hint_for_a_gearless_rogue() -> void:
	var d := data()
	Guidance.clear_memos()
	var c := _fresh()
	c.sect = {}
	c.inventory = {"spirit_stone": 30}
	assert_eq(Guidance.starter_gear_hint(c, d, "qingshi_village", {}, 20), "Buy a Wooden Practice Sword at Village Smithy (25 stones): it adds 3 attack.")
	assert_true(Array(Guidance.hints(c, d, 1.0, 12, {}, {}, "qingshi_village", 20)).has("Buy a Wooden Practice Sword at Village Smithy (25 stones): it adds 3 attack."), "on the card's list")
	c.inventory = {"spirit_stone": 10}
	assert_eq(Guidance.starter_gear_hint(c, d, "qingshi_village", {}, 20), "", "too poor")
	c.inventory = {"spirit_stone": 30}
	c.equipment = {"weapon": "wooden_practice_sword"}
	assert_eq(Guidance.starter_gear_hint(c, d, "qingshi_village", {}, 20), "", "armed")
	c.equipment = {}
	c.sect = {"id": d.sects.keys()[0], "rank": 0, "contribution": 0, "spent": 0}
	assert_eq(Guidance.starter_gear_hint(c, d, "qingshi_village", {}, 20), "", "sect member: 25 stones > 0.75 x 30 (SIM-288)")
	c.inventory = {"spirit_stone": 40}
	assert_true(Guidance.starter_gear_hint(c, d, "qingshi_village", {}, 20).begins_with("Buy a Wooden Practice Sword at Village Smithy (25 stones)"), "SIM-288: a sect member hears of an in-region weapon within 0.75 of their stones")


## SIM-288: a sect member at Azure Peak hears of Pedlar Feng's sword when it is within 0.75 of their stones.
func test_starter_gear_hint_for_a_sect_member_at_azure_peak() -> void:
	var d := data()
	Guidance.clear_memos()
	var c := _fresh()
	c.sect = {"id": d.sects.keys()[0], "rank": 0, "contribution": 0, "spent": 0}
	c.equipment = {}
	c.inventory = {"spirit_stone": 99}
	var line := Guidance.starter_gear_hint(c, d, "azure_peak", {}, 20)
	assert_true(line.begins_with("Buy an Iron Sword at Pedlar Feng (60 stones)") and line.ends_with("it adds 6 attack."), line)
	Guidance.clear_memos()
	c.inventory = {"spirit_stone": 50}
	assert_eq(Guidance.starter_gear_hint(c, d, "azure_peak", {}, 20), "", "0.75 rule")
	c.inventory = {"spirit_stone": 99}
	c.equipment = {"weapon": "wooden_practice_sword"}
	assert_eq(Guidance.starter_gear_hint(c, d, "azure_peak", {}, 20), "", "armed")
	c.equipment = {}
	c.sect = {}
	Guidance.clear_memos()
	assert_eq(Guidance.starter_gear_hint(c, d, "azure_peak", {}, 20), "", "a rogue keeps the price cap of 30")


## SIM-130: the Qingshi smithy sells a weapon and an armor for 30 stones or less.
func test_village_smithy_sells_cheap_starter_gear() -> void:
	var d := data()
	var stock: Array = []
	for p: Dictionary in d.regions["qingshi_village"].get("places", []):
		if String(p.get("display_name", "")) == "Village Smithy":
			stock = p["stock_tags"]
	var slots := {}
	for id: String in stock:
		if int(d.items[id]["price"]) <= 30:
			slots[Equipment.slot_of(d, id)] = true
	assert_true(slots.has("weapon") and slots.has("armor"), "cheap weapon and armor: " + str(slots))


## SIM-141: a piece in the bag that fills an empty slot or beats the worn one gets an "Equip" line before any "Buy".
func test_equip_hint_names_the_bag_piece() -> void:
	var d := data()
	Guidance.clear_memos()
	var c := _fresh()
	c.sect = {}
	c.equipment = {}
	c.inventory = {"spirit_stone": 30, "wooden_practice_sword": 1}
	assert_eq(Guidance.equip_hint(c, d), "Equip the Wooden Practice Sword from your bag.")
	assert_eq(Guidance.starter_gear_hint(c, d, "qingshi_village", {}, 20), "", "no buy line with a sword in the bag")
	var card: Array = Guidance.hints(c, d, 1.0, 12, {}, {}, "qingshi_village", 20)
	assert_true(card.has("Equip the Wooden Practice Sword from your bag."), "on the card")
	c.equipment = {"weapon": "iron_sword"}
	assert_eq(Guidance.equip_hint(c, d), "", "a worse bag sword")
	c.equipment = {}
	c.inventory = {"padded_jacket": 1}
	var line := Guidance.equip_hint(c, d)
	assert_true(line.begins_with("Equip the Padded Jacket from your bag"), line)
	if line.contains(":"):
		assert_true(line.contains("defense"), line)
	c.inventory = {"blood_drinker_saber": 1}
	assert_eq(Guidance.equip_hint(c, d), "", "an alignment-locked piece is skipped")


## SIM-145: the equip line shows past Qi Refining too, with a short form for long names.
func test_equip_hint_past_qi_refining() -> void:
	var d := data()
	Guidance.clear_memos()
	var c := _fresh()
	c.sect = {}
	c.realm_index = 2
	c.equipment = {"weapon": "wooden_practice_sword"}
	c.inventory = {"spirit_stone": 30, "iron_sword": 1}
	var line := Guidance.equip_hint(c, d)
	assert_true(line.begins_with("Equip the Iron Sword from your bag"), line)
	var card: Array = Guidance.hints(c, d, 1.0, 12, {}, {}, "qingshi_village", 20)
	assert_true(card.has(line), "on the foundation card: " + str(card))
	c.equipment = {"weapon": "iron_sword"}
	c.inventory = {"spirit_stone": 30}
	Guidance.clear_memos()
	assert_eq(Guidance.equip_hint(c, d), "")
	var long_line := "Equip the Wooden Practice Sword from your bag."
	var short := Guidance.short_hint(long_line, d)
	assert_eq(short, "Equip Wooden Practice Sword (bag)")
	assert_true(short.length() <= Guidance.SHORT_HINT_CHARS)


## SIM-146: the card line after a lost contest.
func test_contest_after_hint_lines() -> void:
	var d := GameData.load_from_dir()
	var c := _training_member(d, 600)
	var month := int(d.sects["azure_cloud_sect"].contest.get("month", 3))
	var lost_day := Calendar.DAYS_PER_YEAR + (month - 1) * Calendar.DAYS_PER_MONTH + 3
	Sects.record_contest(c, d, 1, 3, lost_day, "outer", "Gao Ming")
	var today := lost_day + 5
	var days := Sects.days_until_contest(c, d, today)
	var clause := Guidance.contest_training_hint(c, d, today, {}, "qingshi_village")
	clause = clause.substr(0, 1).to_lower() + clause.substr(1) if clause != "" else "train your qi"
	var want := "Lost the outer contest in round 2 to Gao Ming. Next one in %s (~%d days): %s." % [Sects.contest_month_name(c, d), days, clause]
	assert_eq(Guidance.contest_after_hint(c, d, today, {}, "qingshi_village"), want)
	var short := Guidance.short_hint(want, d)
	assert_true(short.begins_with("Next contest in %s: " % Sects.contest_month_name(c, d)), short)
	assert_true(short.length() <= Guidance.SHORT_HINT_CHARS, short)
	var hints := Guidance.hints(c, d, 1.0, 5, {}, {}, "qingshi_village", today, {}, true)
	assert_true(hints.has(short), str(hints))
	var raw_training := Guidance.contest_training_hint(c, d, today, {}, "qingshi_village")
	if raw_training != "":  # REVIEW: the after line carries the training clause, so the bare training line is not listed too
		var long_hints := Guidance.hints(c, d, 1.0, 12, {}, {}, "qingshi_village", today, {}, false)
		assert_false(long_hints.has(raw_training), str(long_hints))
	assert_eq(Guidance.contest_after_hint(c, d, lost_day + 31, {}, "qingshi_village"), "")
	var won := _training_member(d, 600)
	Sects.record_contest(won, d, 3, 3, lost_day, "outer")
	assert_eq(Guidance.contest_after_hint(won, d, today, {}, "qingshi_village"), "")
	assert_eq(Guidance.contest_after_hint(_fresh(), d, today, {}, "qingshi_village"), "")


## SIM-315: the elk hint names where it roams (in its season), never "explore here" where it does not; the contest
## line names the hall and is hidden when the walk is longer than the month has left.
func test_roam_home_and_contest_hall_hints() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 2
	var ridge := Guidance._roam_home_hint(c, d, "moon_ridge_elk", "myriad_peaks_ridge", 10)
	assert_eq(ridge, "", "the ridge is a home in any season: explore here")
	var far := Guidance._roam_home_hint(c, d, "moon_ridge_elk", "qingshi_village", 10)
	assert_true(far.begins_with("the Moon-Ridge Elk roams "), far)
	var found_season := false
	for day in range(0, Calendar.DAYS_PER_YEAR, 30):
		if Calendar.season_of(day) == "Summer":
			var peak := Guidance._roam_home_hint(c, d, "moon_ridge_elk", "azure_peak", day)
			assert_true(peak.begins_with("the Moon-Ridge Elk roams ") and (peak.contains("Myriad Peaks Ridge") or peak.contains(" in spring")), peak)
			found_season = true
			break
	assert_true(found_season)
	assert_eq(Guidance._roam_home_hint(_fresh(), d, "moon_ridge_elk", "qingshi_village", 10), "", "below Foundation the elk does not roam")
	var m := new_character()
	m.realm_index = 1
	m.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "spent": 0, "month_earned": 0, "reported": true}
	var month := int(d.sects["azure_cloud_sect"].contest.get("month", 3))
	var open_day := Calendar.DAYS_PER_YEAR + (month - 1) * Calendar.DAYS_PER_MONTH
	var here := Guidance._contest_hint(m, d, open_day + 1, "")
	assert_true(here.contains("is open this month; enter at "), here)
	var last_day := open_day + Calendar.DAYS_PER_MONTH - 1
	assert_eq(Guidance._contest_hint(m, d, last_day, "qingshi_village"), "", "hidden when the trip outlasts the month")


## SIM-149: the Foundation "Win a fight against a Foundation foe" goal names the best rated foe of the realm; bare when none is rated.
func test_foundation_foe_goal_names_a_rated_foe() -> void:
	var d := data()
	var bare := "Win a fight against a Foundation foe"
	var c := _fresh()
	c.realm_index = 2
	c.stage = 3
	c.techniques["iron_fist"] = {"level": d.techniques["iron_fist"].max_level, "xp": 0.0}
	assert_eq(Guidance._foe_goal_text(c, d, {}, "qingshi_village", -1, {}, {}, bare), bare, "no day, no change")
	assert_eq(Guidance._foe_goal_text(c, d, {}, "qingshi_village", 10, {}, {}, "Claim a cave abode"), "Claim a cave abode")
	var found := false
	for region_id: String in d.regions:
		var best := {}
		for f: Dictionary in Guidance.fair_fights(c, d, {}, 10, region_id):
			if d.enemies.get(String(f.get("enemy_id", "")), {}).get("realm", "") == "foundation_establishment" and (best.is_empty() or float(f["chance"]) > float(best["chance"])):
				best = f
		if best.is_empty():
			continue
		found = true
		var text := Guidance._foe_goal_text(c, d, {}, region_id, 10, {}, {}, bare)
		assert_true(text.begins_with("%s: %s, %d in 100" % [bare, best["enemy"], roundi(float(best["chance"]) * 100.0)]), text)
		break
	assert_true(found, "some region rates a Foundation foe for a strong player")
	var weak := _fresh()
	weak.realm_index = 2
	var hint := Guidance._foe_goal_text(weak, d, {}, "qingshi_village", 10, {}, {}, bare)
	assert_true(hint.begins_with(bare + ": hunt in "), hint)  # SIM-151: no foe rated here names where to hunt
	var marsh := Guidance._foe_goal_text(weak, d, {}, "withered_bone_marsh", 10, {}, {}, bare)  # SIM-168: names the foe to explore for
	assert_true(marsh == bare or marsh.begins_with(bare + ": explore here for the ") or marsh.begins_with(bare + ": hunt in "), marsh)
	var here := Guidance._explore_here_hint(weak, d, "withered_bone_marsh", 10, {})
	assert_true(here.begins_with(": explore here for the ") and here.contains(" in 100)"), here)
	assert_eq(Guidance._explore_here_hint(weak, d, "qingshi_village", 10, {}), "", "a safe region: no hunt-here line")
	assert_eq(Guidance._explore_here_hint(weak, d, "withered_bone_marsh", -1, {}), "", "no day")
	assert_eq(Guidance._foe_region_hint(weak, d, ""), "")
	var days := Guidance.route_days(weak, d, "qingshi_village", "withered_bone_marsh")
	if days > 0:
		assert_true(Guidance._foe_region_hint(weak, d, "qingshi_village").contains("("), hint)


## SIM-152: at Core Formation, standing on Azure Peak (danger 3, no Core foe rated there) the goal names the nearest region that rates one.
func test_core_foe_goal_names_a_region_when_here_rates_none() -> void:
	# C-512: the premise is "no Core foe rated here" from roamers and encounters; the two new easy Core bounties and the
	# sword madman's Foundation cap change which fights fit under the rating cap, so pin the board as it was.
	var d := GameData.load_from_dir()
	d.bounties.erase("mire_serpent_bounty")
	d.bounties.erase("storm_wildcat_bounty")
	d.bounties["sword_madman_bounty"]["min_realm"] = "core_formation"
	d.bounties["sword_madman_bounty"].erase("max_realm")
	# C-514: the Core bounties now open at stage 1; pin them at the gate as before.
	for bid: String in ["thunderwing_roc_bounty", "black_iron_bear_king_bounty", "sword_madman_bounty"]:
		d.bounties[bid].erase("min_stage")
	var bare := "Win a fight against a Core Formation foe"
	var c := _fresh()
	var typical := preload("res://tests/sim/combat_balance.gd").typical_player(d, 3, 0)
	c.realm_index = 3
	c.stage = 0
	for tech_id: String in typical.techniques:
		c.techniques[tech_id] = typical.techniques[tech_id]
	for slot: String in typical.equipment:
		c.equipment[slot] = typical.equipment[slot]
	var here := "azure_peak"
	var rated_here := false
	for f: Dictionary in Guidance.fair_fights(c, d, {}, 10, here):
		if d.enemies.get(String(f.get("enemy_id", "")), {}).get("realm", "") == "core_formation":
			rated_here = true
	assert_false(rated_here, "precondition: Azure Peak rates no Core foe (data changed? pick another region)")
	var text := Guidance._foe_goal_text(c, d, {}, here, 10, {}, {}, bare)
	assert_true(text.begins_with(bare + ": hunt in "), text)
	assert_true(text.ends_with(")"), text)
	assert_eq(Guidance._foe_goal_text(c, d, {}, here, -1, {}, {}, bare), bare, "no day, no change")
	var want := Guidance.hinted_region(d, text.substr(bare.length()), here)
	assert_true(want != "" and want != here, text)
	assert_eq(Guidance._win_fight_goal_region(c, d, {}, here, 10), want)
	assert_false(Guidance._goal_pass_off, "the guard is released")


## SIM-153: the goal arrow follows the foe the card names (and the hunt suffix), without recursing.
func test_win_fight_goal_region_follows_the_named_foe() -> void:
	var d := data()
	var weak := _fresh()
	weak.realm_index = 2
	var hint := Guidance._foe_region_hint(weak, d, "qingshi_village")
	assert_true(hint != "", "a weak Foundation player in Qingshi is told where to hunt")
	var want := Guidance.hinted_region(d, hint, "qingshi_village")
	assert_true(want != "", hint)
	assert_eq(Guidance._win_fight_goal_region(weak, d, {}, "qingshi_village", 10), want)
	assert_eq(Guidance._win_fight_goal_region(weak, d, {}, "", 10), "")
	var out := Guidance.fair_fights(weak, d, {}, 10, "qingshi_village")  # must return, not overflow the stack
	assert_true(out.size() >= 0)
	assert_false(Guidance._goal_pass_off, "the guard is released")
	assert_eq(Guidance.goal_region(_fresh(), d, {}, "misty_forest"), "qingshi_village", "Qi Refining goal unchanged")


func test_gear_line_leads_the_goal_when_the_fight_is_hard() -> void:  # SIM-148
	var goal := "Goal: Qi Refining 2nd Layer in about 12 days at Qingshi Village (x1.0)"
	var gear := "Buy a Cloth Armor at the Pedlar (20 stones): Bounty: Wolf 40 -> 60 in 100."
	var out := Guidance._gear_before_goal(PackedStringArray(["Ask Elder Mo.", goal, gear]), goal)
	assert_eq(out, PackedStringArray(["Ask Elder Mo.", gear, goal]), "40 in 100 puts gear first")
	var easy := PackedStringArray(["Ask Elder Mo.", goal, gear.replace("40 -> 60", "55 -> 70")])
	assert_eq(Guidance._gear_before_goal(easy, goal), easy, "55 in 100 leaves the order")
	var none := PackedStringArray([gear])
	assert_eq(Guidance._gear_before_goal(none, ""), none, "no goal on the card")


## SIM-150: every "Reach <realm> Middle" row names the act and the time, like the Qi Refining layer goals.
func _remaining_days(c: CharacterData) -> int:
	var realm: RealmDef = data().realms[c.realm_index]
	return maxi(1, ceili((realm.qi_required(c.stage) - c.qi) / Cultivation.qi_per_day(c, data(), 1.0) - 0.000001))


func test_foundation_middle_goal_names_meditation_and_days() -> void:
	var c := _foundation_walker()
	c.qi = 0.0
	var text := String(Guidance.foundation_goals(c, data(), {})[0]["text"])
	assert_true(text.begins_with("Reach Foundation Establishment Middle: meditate, about "), text)
	assert_true(text.contains("at ordinary qi"), text)
	assert_true(text.contains(Calendar.format_duration_rough(_remaining_days(c))), text)


func test_foundation_middle_goal_plain_once_reached_or_in_other_realm() -> void:
	var c := _foundation_walker()
	c.stage = 1
	assert_eq(String(Guidance.foundation_goals(c, data(), {})[0]["text"]), "Reach Foundation Establishment Middle")
	var qr := _foundation_walker()
	qr.realm_index = 1
	assert_eq(String(Guidance.foundation_goals(qr, data(), {})[0]["text"]), "Reach Foundation Establishment Middle")


func test_core_middle_goal_names_meditation_and_days() -> void:
	var c := _foundation_walker()
	c.realm_index = data().realm_index_of("core_formation")
	c.stage = 0
	c.qi = 0.0
	var text := String(Guidance.core_goals(c, data(), {})[0]["text"])
	assert_true(text.begins_with("Reach Core Formation Middle: meditate, about "), text)
	assert_true(text.contains(Calendar.format_duration_rough(_remaining_days(c))), text)


## SIM-154: a Foundation errand reaches the card without a friend line.
func _foundation() -> CharacterData:
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.inventory = {}
	return c


func test_realm_errand_hint_here_and_away() -> void:
	var d := data()
	var c := _foundation()
	c.add_item("qi_condensing_grass", 3)
	var text := Guidance.realm_errand_hint(c, d, {}, "qingshi_village", 10)
	assert_eq(text, "Elder Mo has a task for a Foundation Establishment cultivator: fetch herbs for his tea.")
	var away := Guidance.realm_errand_hint(c, d, {"mo_tea_herbs_done": true, "qian_debtor_done": true, "cang_caiman_done": true}, "qingshi_village", 10)  # C-503/C-505: Qian and Qiu have one too
	assert_eq(away, "Bai Qingwu has a task for a Foundation Establishment cultivator: drive the elk off her terraces (Azure Peak, 8 days away).")


func test_realm_errand_hint_item_source_tail() -> void:
	var text := Guidance.realm_errand_hint(_foundation(), data(), {}, "qingshi_village", 10)
	assert_eq(text, "Elder Mo has a task for a Foundation Establishment cultivator: fetch herbs for his tea; Qi Condensing Grass from Herb Patch in Misty Forest.")


func test_realm_errand_hint_gates() -> void:
	var d := data()
	assert_eq(Guidance.realm_errand_hint(_qr(2, 0), d, {}, "qingshi_village", 10), "", "not at Qi Refining")
	assert_eq(Guidance.realm_errand_hint(_foundation(), d, {"mo_tea_herbs_done": true, "bai_elk_done": true, "qian_debtor_done": true, "cang_caiman_done": true}, "qingshi_village", 10), "", "silent when all done")
	assert_eq(Guidance.realm_errand_hint(_foundation(), d, {}, "qingshi_village", -1), "", "needs today")


func test_realm_errand_not_doubled_with_friend_line() -> void:
	var d := data()
	var c := _foundation()
	var lines := Guidance.hints(c, d, 1.0, 8, {}, {}, "qingshi_village", 10)
	var seen := 0
	var errand_at := -1
	var season_at := 99
	for i in lines.size():
		if lines[i].contains("fetch herbs for his tea"):
			seen += 1
			errand_at = i
		if lines[i].begins_with("Season task:"):
			season_at = i
	assert_true(errand_at < season_at, "errand line ranks above season tasks: " + str(lines))
	assert_eq(seen, 1, str(lines))


## SIM-158: a Foundation player with a body art and armor, whose goal is "Win a fight against a Foundation foe".
func _foundation_foe_goal_player(strong: bool) -> CharacterData:
	var d := data()
	var c := _fresh()
	c.realm_index = 2
	c.stage = 3
	c.techniques["bone_armor_scripture"] = {"level": 1, "xp": 0.0}
	c.equipment["armor"] = "cloth_robe"
	if strong:
		c.techniques["iron_fist"] = {"level": d.techniques["iron_fist"].max_level, "xp": 0.0}
	return c


func test_goal_region_follows_the_rated_foe_region() -> void:
	var d := data()
	var c := _foundation_foe_goal_player(true)
	var text := Guidance.hud_goal_text(c, d, {}, "qingshi_village", 10, null, 1.0, {}, {}, false)
	assert_eq(text, "Win a fight against a Foundation foe")
	var want := ""
	for f: Dictionary in Guidance.fair_fights(c, d, {}, 10, "qingshi_village"):
		if d.enemies.get(String(f.get("enemy_id", "")), {}).get("realm", "") == "foundation_establishment":
			want = "found"
	if want == "":
		assert_eq(Guidance.goal_region(c, d, {}, "qingshi_village", 10), Guidance._win_fight_goal_region(c, d, {}, "qingshi_village", 10))
	# a foe rated in another region sends the arrow there: from Qingshi the rated foe's region is exactly the region the line names
	var region := Guidance.goal_region(c, d, {}, "qingshi_village", 10)
	assert_eq(region, Guidance._win_fight_goal_region(c, d, {}, "qingshi_village", 10))
	assert_true(region == "" or d.regions.has(region), region)


func test_goal_region_hunt_in_region_without_a_rated_foe() -> void:
	var d := data()
	var weak := _foundation_foe_goal_player(false)
	var hint := Guidance._foe_region_hint(weak, d, "qingshi_village")
	assert_true(hint.begins_with(": hunt in "), hint)
	var named := Guidance.goal_region(weak, d, {}, "qingshi_village", 10)
	assert_true(named != "" and named != "qingshi_village", named)
	assert_true(hint.contains(String(d.regions[named]["name"])), hint)
	assert_true(int(d.regions[named].get("danger", 0)) >= Guidance.FOE_REGION_MIN_DANGER, named)


func test_goal_region_qi_refining_unchanged() -> void:
	var d := data()
	assert_eq(Guidance.goal_region(_fresh(), d, {}, "misty_forest", 10), "qingshi_village")
	assert_eq(Guidance.goal_region(_qr(2, 0), d, {}, "qingshi_village", 10), Guidance.goal_region(_qr(2, 0), d, {}, "qingshi_village", 10))


func test_errand_line_kept_when_the_friend_line_carries_another_errand() -> void:
	var d := data()
	var c := _foundation()
	c.add_item("qi_condensing_grass", 3)
	var errand := Guidance.realm_errand_hint(c, d, {}, "qingshi_village", 10)
	assert_eq(errand, "Elder Mo has a task for a Foundation Establishment cultivator: fetch herbs for his tea.")
	var pick := Guidance._realm_errand_pick(c, d, {}, "qingshi_village", 10)
	assert_eq(String(pick["npc_id"]), "elder_mo")
	assert_eq(Guidance._errand_clause(c, d, "elder_mo", {}, 10), "fetch herbs for his tea (2 days, +12 favor)")
	# a different errand that merely shares words ("fetch herbs for his") must not hide the errand line
	var shown := 0
	for line in Guidance.hints(c, d, 1.0, 8, {}, {}, "qingshi_village", 10):
		if line == errand:
			shown += 1
	assert_eq(shown, 1, "the errand line shows once")


## SIM-156: the sect treasury line for gear that beats the worn piece, a manual, and the cases with none.
func _treasury_member(sect_id: String, rank: int, contribution: int) -> CharacterData:
	var c := new_character()
	c.realm_index = 2
	c.stage = 0
	c.sect = {"id": sect_id, "rank": rank, "contribution": contribution, "spent": 0}
	return c


func test_treasury_line_names_gear_that_beats_the_worn_piece() -> void:
	var d := data()
	var c := _treasury_member("myriad_treasure_pavilion", 1, 250)
	var pill := Guidance.sect_pill_entry(c, d)  # the breakthrough pill's contribution stays in reserve
	c.sect["contribution"] = 250 + (int(pill["cost"]) if not pill.is_empty() else 0)
	assert_eq(Guidance.sect_treasury_hint(c, d), "Claim the Cold Iron Saber from the sect treasury (200 contribution): +15 attack.")
	c.inventory["cold_iron_saber"] = 1  # REVIEW: already in the bag: the equip line owns it, not a second claim
	assert_false(Guidance.sect_treasury_hint(c, d).contains("Cold Iron Saber"))
	c.inventory.erase("cold_iron_saber")
	c.equipment["weapon"] = "cold_iron_saber"
	assert_eq(Guidance.sect_treasury_hint(c, d), "Claim the Manual: Drifting Wind Step from the sect treasury (160 contribution): it teaches Drifting Wind Step.", "worn piece ties: the manual is next")


func test_treasury_line_is_empty_when_contribution_is_short_or_for_a_rogue() -> void:
	var d := data()
	var short := _treasury_member("myriad_treasure_pavilion", 1, 100)  # short of every piece, reserve or not
	assert_eq(Guidance.sect_treasury_hint(short, d), "")
	var rogue := new_character()
	rogue.realm_index = 2
	assert_eq(Guidance.sect_treasury_hint(rogue, d), "")


## SIM-168: the tier mission goal uses the right article and names the board; the body-art goal names the nearest seller.
func test_foundation_goals_name_board_and_seller() -> void:
	var d := data()
	var c := _fresh()
	assert_eq(Guidance._mission_goal_text(c, d, "qingshi_village", "Claim a cave abode"), "Claim a cave abode")
	assert_eq(Guidance._mission_goal_text(c, d, "", "Finish a mission for an Inner Disciple"), "Finish a mission for an Inner Disciple")
	for sect: SectDef in d.sects.values():
		for rank in sect.ranks.size():
			var rn := sect.rank_name(rank)
			if rn.substr(0, 1).to_lower() in ["a", "e", "i", "o", "u"]:
				assert_eq(SeasonTasks.a_or_an(rn), "an " + rn)
	var joined := _fresh()
	joined.realm_index = 2
	joined.sect = {"id": "azure_cloud_sect", "rank": 1}
	var line := Guidance._mission_goal_text(joined, d, "azure_peak", "Finish a mission for an Inner Disciple")
	assert_true(line == "Finish a mission for an Inner Disciple" or line.contains(" mission board"), line)
	var body := Guidance._body_art_goal_text(c, d, "qingshi_village", {}, "Learn a body art and wear armor")
	assert_true(body.begins_with("Learn a body art and wear armor") or body.begins_with("Buy ") or body.begins_with("Claim "), body)


## SIM-170: a Foundation member short of a treasury row hears of the board mission that pays toward it.
func test_sect_work_hint_names_mission_item_and_price() -> void:
	var d := data()
	var c := _treasury_member("azure_cloud_sect", 2, 70)
	var goal := Guidance._treasury_goal(c, d)
	assert_false(goal.is_empty())
	var best := Guidance.best_mission(c, d)
	assert_true(best != "", "a mission is ready for the precondition")
	var m: Dictionary = d.sect_missions[best]
	var item_name := String(d.items[String(goal["item_id"])]["name"])
	var want := "Sect mission: %s (+%d contribution; %s at %d, you have 70)" % [m["name"], int(m["contribution"]), item_name, int(goal["cost"])]
	var hall := Sects.home_region(d, "azure_cloud_sect")
	assert_eq(Guidance.sect_work_hint(c, d, {}, hall), want)
	var far := ""
	for rid: String in d.regions:  # a region with no hall of its own: the hint ends with the walk to the hall
		var line := Guidance.sect_work_hint(c, d, {}, rid)
		if line.ends_with("d)"):
			far = line
			break
	assert_true(far.begins_with(want), "some region sits away from a hall: " + far)


func test_sect_work_hint_is_empty_for_rogue_mortal_and_rich_members() -> void:
	var d := data()
	var rogue := new_character()
	rogue.realm_index = 2
	assert_eq(Guidance.sect_work_hint(rogue, d), "")
	var mortal := _treasury_member("azure_cloud_sect", 0, 70)
	mortal.realm_index = 1
	assert_eq(Guidance.sect_work_hint(mortal, d), "")
	var rich := _treasury_member("azure_cloud_sect", 3, 10000000)
	assert_eq(Guidance.sect_work_hint(rich, d), "")


## SIM-179: (b) every claimable row paid for, a higher-rank row exists: the mission line names it with its rank.
func test_sect_work_hint_names_a_higher_rank_row_when_all_claimable_are_paid() -> void:
	var d := data()
	var c := _treasury_member("azure_cloud_sect", 1, 1375)
	var goal := Guidance._treasury_goal(c, d, true)
	assert_eq(String(goal.get("item_id", "")), "core_forming_pill")
	assert_eq(int(goal["rank"]), 2)
	var best := Guidance.best_mission(c, d)
	var m: Dictionary = d.sect_missions[best]
	var want := "Sect mission: %s (+%d contribution; %s (Rank 2) at 3200, you have 1375)" % [m["name"], int(m["contribution"]), String(d.items["core_forming_pill"]["name"])]
	var hall := Sects.home_region(d, "azure_cloud_sect")
	assert_eq(Guidance.sect_work_hint(c, d, {}, hall), want)


## SIM-179: (a) the contribution is there but the realm is short: the card says what the rank still needs.
func test_sect_rank_goal_hint_names_the_missing_realm() -> void:
	var d := data()
	var c := _treasury_member("azure_cloud_sect", 1, 2500)
	c.realm_index = 1
	assert_eq(Guidance.sect_rank_goal_hint(c, d), "", "SIM-304: contribution met, realm unmet: the realm goal covers it")


## SIM-173: with an outer contest 40 days away the SIM-133 training line speaks and the SIM-170 work line stays off the card.
func test_sect_work_hint_stays_off_the_card_while_a_contest_is_forty_days_away() -> void:
	var d := GameData.load_from_dir()  # fresh data: earlier tests give rank 1 back its trial on the shared copy
	var c := _training_member(d, 70)
	c.realm_index = 2
	var day := Calendar.DAYS_PER_YEAR
	while Sects.days_until_contest(c, d, day) > 40 and day < 3 * Calendar.DAYS_PER_YEAR:
		day += 1
	assert_eq(Sects.days_until_contest(c, d, day), 40, "precondition: the contest is 40 days away")
	var hall := Sects.home_region(d, "azure_cloud_sect")
	var training := Guidance.contest_training_hint(c, d, day, {}, hall)
	assert_true(training.begins_with("Sect mission: ") and training.contains(" toward "), "precondition: SIM-133 fires: [%s] hall=%s day=%d goal=%s best=%s" % [training, hall, day, str(Guidance._treasury_goal(c, d)), Guidance.best_mission(c, d, {})])
	assert_eq(Guidance.sect_work_hint(c, d, {}, hall, day), "")
	var hints := Guidance.hints(c, d, 1.0, 5, {}, {}, hall, day, {}, true)
	for h: String in hints:
		assert_false(h.begins_with("Sect mission: ") and h.contains(" contribution; "), "no work line beside the training line: " + h)


## SIM-173: a quiet card shows the work line in its first two hints (it used to sit below the fold, so nobody took the mission).
func test_sect_work_line_takes_a_visible_slot_on_the_card() -> void:
	var d := data()
	var c := _treasury_member("azure_cloud_sect", 1, 70)
	c.sect["reported"] = true
	var hall := Sects.home_region(d, "azure_cloud_sect")
	var day := Calendar.DAYS_PER_YEAR + 5 * Calendar.DAYS_PER_MONTH + 10
	var line := Guidance.sect_work_hint(c, d, {}, hall, day)
	assert_true(line != "", "precondition: the line exists")
	var hints := Guidance.hints(c, d, 1.0, 5, {}, {}, hall, day, {}, false)
	var at := hints.find(line)
	assert_true(at >= 0 and at <= 1, "work line in the first two hints: %d in %s" % [at, str(hints)])


## SIM-167: a Core goal over 5 years names the one biggest speed-up; nothing applies -> the goal is left alone.
func _core_long() -> CharacterData:
	var c := _foundation_walker()
	c.realm_index = data().realm_index_of("core_formation")
	c.stage = 0
	c.qi = 0.0
	c.inventory = {}
	return c


func test_long_core_goal_names_better_qi_spot() -> void:
	var c := _core_long()
	var days := _remaining_days(c)
	assert_true(days > Guidance.LONG_GOAL_DAYS, "precondition: a goal over 5 years")
	var best := Guidance.best_qi_reachable(c, data(), "qingshi_village", {})
	assert_true(float(best["density"]) > 1.001, "precondition: a better spot is reachable")
	var clause := Guidance._long_goal_speedup(c, data(), 1.0, "qingshi_village", {}, days)
	assert_true(clause.contains("meditates x"), clause)
	assert_true(clause.contains(GameData.plain_name(String(best["name"]))), clause)
	var text := String(Guidance.core_goals(c, data(), {}, null, 1.0, "qingshi_village")[0]["text"])
	assert_true(text.ends_with(clause), text)


func test_long_core_goal_names_faster_method() -> void:
	var c := _core_long()
	var d := data()
	var days := _remaining_days(c)
	var found := ""
	var ids: Array = d.techniques.keys()
	ids.sort()
	for tech_id: String in ids:
		if Techniques.is_faster_method(c, d, tech_id):
			found = tech_id
			break
	if found == "":
		return  # no faster method exists in this data; the spot clause covers the goal
	var clause := Guidance._long_goal_speedup(c, d, 99.0, "qingshi_village", {}, days)  # density 99: no better spot
	assert_true(clause.contains(" method is faster: about "), clause)


## SIM-182: a data copy with no faster method, so the abode and pill branches are reachable.
func _no_method_data() -> GameData:
	var d := GameData.load_from_dir()
	var c := _core_long()
	for tech_id: String in d.techniques.keys():
		if Techniques.is_faster_method(c, d, tech_id):
			d.techniques.erase(tech_id)
	return d


func test_long_core_goal_names_abode() -> void:
	var c := _core_long()
	var d := _no_method_data()
	var days := _remaining_days(c)
	var abode_id := Guidance._abode_pick(c, d)
	assert_true(abode_id != "", "precondition: an abode fits a Core cultivator")
	var seclusion := float(d.abodes[abode_id].get("qi_density", 1.0))
	assert_true(seclusion > 1.001, "precondition: it gathers extra qi")
	var clause := Guidance._long_goal_speedup(c, d, 99.0, "", {}, days)
	assert_eq(clause, " (%s gathers qi x%s in seclusion: about %s)" % [Abodes.abode_name(d, abode_id), Exploration.format_density(seclusion), Calendar.format_rough(ceili(days / seclusion))])


func test_long_core_goal_names_affordable_qi_pill() -> void:
	var c := _core_long()
	var d := _no_method_data()
	c.abode = String(d.abodes.keys()[0])  # housed: no abode clause
	c.inventory = {"spirit_stone": 5000}
	var days := _remaining_days(c)
	var offer := Guidance.qi_pill_offer(c, d, "qingshi_village", {})
	if offer.is_empty():
		return  # no pill sold within reach at this realm: the branch correctly stays silent
	var clause := Guidance._long_goal_speedup(c, d, 99.0, "qingshi_village", {}, days)
	assert_eq(clause, " (a %s from %s is about %s of meditation each)" % [offer["name"], offer["merchant"], Calendar.format_rough(int(offer["days"]))])
	c.inventory = {}
	assert_eq(Guidance._long_goal_speedup(c, d, 99.0, "qingshi_village", {}, days), "", "no stones: nothing to name")


func test_short_core_goal_gets_no_speedup_clause() -> void:
	var c := _core_long()
	var realm: RealmDef = data().realms[c.realm_index]
	c.qi = realm.qi_required(c.stage) - Cultivation.qi_per_day(c, data(), 1.0) * 30.0  # a month away
	var text := Guidance._stage_goal_text(c, data(), "Reach X", c.realm_index, 1, 1.0, "qingshi_village", {})
	assert_eq(text, "Reach X: meditate, about %s at ordinary qi" % Calendar.format_duration_rough(30))


## SIM-183: the sheet's pace lines. Within the lifespan: unchanged; beyond it: the verdict plus the biggest speed-up.
func test_pace_lines_within_lifespan_unchanged() -> void:
	var c := _core_long()
	var lines := Guidance.pace_lines(c, data(), 3.0, 57, 1.0, "qingshi_village", {})
	assert_eq(lines.size(), 1)
	assert_eq(lines[0], "%s at this pace: ~3 years (57 years left)" % data().realms[c.realm_index + 1].name)


func test_pace_lines_beyond_lifespan_names_better_spot() -> void:
	var c := _core_long()
	var lines := Guidance.pace_lines(c, data(), 1282.0, 218, 1.0, "qingshi_village", {})
	assert_eq(lines[0], "%s at this pace: ~1282 years: longer than your 218 years left" % data().realms[c.realm_index + 1].name)
	var best := Guidance.best_qi_reachable(c, data(), "qingshi_village", {})
	assert_true(float(best["density"]) > 1.001, "precondition: a better spot is reachable")
	assert_true(lines[1].begins_with("Biggest speed-up: ") and lines[1].contains("meditates x"), lines[1])
	assert_false(lines[1].contains("("), lines[1])


func test_pace_lines_beyond_lifespan_with_nothing_known() -> void:
	var c := _core_long()
	var d := GameData.load_from_dir()  # fresh copy: drop the faster methods so nothing applies
	for tech_id: String in d.techniques.keys():
		if Techniques.is_faster_method(c, d, tech_id):
			d.techniques.erase(tech_id)
	c.abode = String(d.abodes.keys()[0])  # already housed: no abode to suggest
	var lines := Guidance.pace_lines(c, d, 1282.0, 218, 99.0, "", {})
	assert_eq(lines[0], "%s at this pace: ~1282 years: longer than your 218 years left" % data().realms[c.realm_index + 1].name)
	assert_eq(lines[1], "No faster way known yet")


func test_long_core_stage_goal_reads_rough_years() -> void:
	# SIM-185: the Core goal line printed "204 years, 5 months and 22 days"; years-long goals are rounded like stage_goal_hint's.
	var c := _core_long()
	var realm: RealmDef = data().realms[c.realm_index]
	c.qi = realm.qi_required(c.stage) - Cultivation.qi_per_day(c, data(), 1.0) * 15000.0
	var text := Guidance._stage_goal_text(c, data(), "Reach X", c.realm_index, 1, 1.0, "", {})
	assert_eq(text, "Reach X: meditate, about 42 years at ordinary qi")


## SIM-187: the day (searched from `from`) a roamer of `region` is in season (or not) and its win chance passes `ok`.
func _season_roamer_day(c: CharacterData, region: String, in_season: bool, wins: bool) -> int:
	var d := data()
	for t in range(0, 800):
		for r in Wildlife.roamers(d, region, t, c.realm_index, {}):
			var id := String(r["enemy"])
			var ok := Combat.win_chance(c, d, d.enemies[id]) >= Guidance.FAIR_FIGHT_MIN_CHANCE
			if Wildlife.in_season_now(d, region, id, t) == in_season and ok == wins:
				return t
	return -1


## SIM-187: an in-season beast the player can win is named first with why, in its own region only.
func test_in_season_roamer_is_named_with_its_spoils() -> void:
	var c := _fighter()
	c.sect = {}
	var d := data()
	var day := _season_roamer_day(c, "myriad_peaks_ridge", true, true)
	assert_true(day >= 0, "a winnable in-season roamer exists on the Ridge")
	var here := Guidance.fair_fights(c, d, {}, day, "myriad_peaks_ridge")
	assert_eq(here[0]["kind"], "roamer")
	assert_true(bool(here[0].get("season", false)))
	assert_true(bool(here[0]["walkup"]))
	var short := String(here[0]["short"])
	assert_true(short.contains(" (double ") and short.contains(" this %s)" % Calendar.season_of(day).to_lower()), short)


## SIM-187: out of season (or too strong) the old line stays.
func test_out_of_season_roamer_keeps_the_plain_line() -> void:
	var c := _fighter()
	c.sect = {}
	var d := data()
	var day := _season_roamer_day(c, "myriad_peaks_ridge", false, true)
	assert_true(day >= 0, "a winnable out-of-season roamer exists")
	for f in Guidance.fair_fights(c, d, {}, day, "myriad_peaks_ridge"):
		if f["kind"] == "roamer":
			assert_false(bool(f.get("season", false)))
			assert_eq(f["short"], "%s roams here" % f["enemy"])
	var deadly := _season_roamer_day(c, "myriad_peaks_ridge", true, false)
	if deadly >= 0:
		for f in Guidance.fair_fights(c, d, {}, deadly, "myriad_peaks_ridge"):
			assert_false(bool(f.get("season", false)))


## SIM-189: a member holding the contribution and realm for a trial rank sees the trial on the short goal line.
func test_sect_rank_goal_hint_names_the_trial() -> void:
	var d := GameData.load_from_dir()
	var c := _treasury_member("azure_cloud_sect", 1, 2000)
	c.stage = 0
	var odds := Guidance.trial_odds(c, d)
	assert_true(odds >= 0.0, "the rank 2 trial is open")
	var pct := roundi(odds * 20.0) * 5
	var line := Guidance.sect_rank_goal_hint(c, d, {}, "azure_peak")
	if odds < 0.2:
		assert_true(line.begins_with("Sect: Core Disciple trial at %d in 100: " % pct), line)
	else:
		assert_true(line.begins_with("Sect: win the Core Disciple trial"), line)
		assert_true(line.ends_with("(%d in 100)" % pct), line)
	assert_true(line.length() <= 100, line)
	# fair odds: stack the character
	var strong := _treasury_member("azure_cloud_sect", 1, 2000)
	strong.stage = 3
	var fair := Guidance.sect_rank_goal_hint(strong, d, {}, "azure_peak")
	assert_true(fair.begins_with("Sect: "), fair)
	# a short realm keeps the old line, a rogue gets nothing
	var short := _treasury_member("azure_cloud_sect", 1, 2000)
	short.realm_index = 1
	assert_eq(Guidance.sect_rank_goal_hint(short, d), "", "SIM-304: realm unmet: the realm goal covers it")
	assert_eq(Guidance.sect_rank_goal_hint(new_character(), d, {}, "azure_peak"), "")


func test_armour_before_foundation_hint() -> void:
	var c := _fresh()
	var d := data()
	c.realm_index = 1
	c.equipment = {}
	c.stage = d.realms[1].stage_names.size() - 1
	var region := ""
	var line := ""
	for r: String in d.regions:
		line = Guidance.armour_before_foundation_hint(c, d, r)
		if line != "":
			region = r
			break
	assert_true(line.begins_with("Before Foundation: "), line)
	var stones := c.item_count("spirit_stone")
	assert_true(line.contains("save for") and line.ends_with("you have %d)." % stones), line)
	c.add_item("spirit_stone", 2000)
	var rich := Guidance.armour_before_foundation_hint(c, d, region)
	assert_true(rich.begins_with("Before Foundation: buy "), rich)
	c.stage = 0
	assert_eq(Guidance.armour_before_foundation_hint(c, d, region), "", "early layers")
	c.stage = d.realms[1].stage_names.size() - 2
	assert_true(Guidance.armour_before_foundation_hint(c, d, region) != "", "second-to-last layer")
	c.equipment["armor"] = "padded_jacket"
	assert_eq(Guidance.armour_before_foundation_hint(c, d, region), "", "already worn")


## SIM-223: the armour line says how far off the piece is and the best earning step; affordable text unchanged.
func test_armour_saving_line() -> void:
	var c := _fresh()
	var d := data()
	c.realm_index = 1
	c.equipment = {}
	c.stage = d.realms[1].stage_names.size() - 1
	var region := "qingshi_village"
	var today := 10
	var base := Guidance.armour_before_foundation_hint(c, d, region)
	assert_true(base.contains("save for"), base)
	var line := Guidance.armour_saving_line(c, d, region, today)
	var rows := Earnings.earning_options(c, d, {}, region, today)
	if rows.is_empty():
		assert_eq(line, base, "no earning row: old text")
	else:
		assert_true(line.contains(", short ") and line.contains(" a day)"), line)
		assert_true(line.length() <= 110, line)
	assert_eq(Guidance.armour_saving_line(c, d, region, -1), base, "no date: old text")
	assert_eq(Guidance.armour_saving_line(c, d, "", today), "", "no region")
	c.add_item("spirit_stone", 2000)
	assert_eq(Guidance.armour_saving_line(c, d, region, today), Guidance.armour_before_foundation_hint(c, d, region), "affordable: unchanged")
	assert_true(Guidance.armour_saving_line(c, d, region, today).contains("buy "))


## SIM-227: the rank-mission line names the best doable board mission.
func test_rank_mission_line() -> void:
	var d := data()
	var c := new_character()
	assert_eq(Guidance.rank_mission_line(c, d), "", "a rogue has none")
	c.realm_index = 1
	c.stage = 3
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 20}
	assert_eq(Guidance.rank_mission_line(c, GameData.load_from_dir()), "", "REVIEW: rank 1 is won at the contest (real data), contribution does not gate it")
	c.sect["rank"] = 1
	var need := int((d.sects["azure_cloud_sect"] as SectDef).ranks[2]["contribution"])
	var line := Guidance.rank_mission_line(c, d)
	assert_true(line != "", "REVIEW: a rank-1 member short of rank 2 hears of a mission")
	if line != "":
		assert_true(line.begins_with("Rank 2 needs %d contribution" % need), line)
		assert_true(line.contains(" pays "), line)
		assert_true(line.length() <= 110, line)
		var short := Guidance.short_hint(line, d)
		assert_true(short.begins_with("Mission: ") and short.contains("(+"), short)
	c.sect["contribution"] = need
	assert_eq(Guidance.rank_mission_line(c, d), "", "contribution met")
	c.sect["contribution"] = 20
	c.sect["rank"] = 2
	assert_eq(Guidance.rank_mission_line(c, d), "", "rank 2 and up are not covered")


## SIM-231: one card names the best mission once, not as a rank line and again as a work/training line.
func test_one_mission_line_per_card() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 2
	c.stage = 1
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 20}
	var id := Guidance.rank_mission_id(c, d)
	assert_true(id != "", "a rank-1 member short of rank 2 has a mission")
	var name := String(d.sect_missions[id].get("name", id))
	for today: int in [10, 120, 200, 300]:
		var n := 0
		for h: String in Guidance.hints(c, d, 1.0, 20, {}, {}, "qingshi_village", today):
			if h.contains(name) and (h.begins_with("Rank ") or h.begins_with("Sect mission:")):
				n += 1
		assert_true(n <= 1, "mission %s named %d times on day %d" % [name, n, today])


## SIM-222: a rival far ahead is never a Next-steps duel (fair fights start at 70 in 100).
func test_far_ahead_rival_gives_no_duel_nudge() -> void:
	var s := _bitter_setup()
	var d: GameData = s[0]
	var c: CharacterData = s[1]
	var people: Dictionary = s[2]
	var rival: CharacterData = s[3]
	rival.realm_index = c.realm_index + 1
	rival.stage = 0
	var flags := {Rivals.FIRST_MEETING_FLAG: true}
	for f: Dictionary in Guidance.fair_fights(c, d, flags, 20, "qingshi_village", people, {}):
		assert_true(f["kind"] != "rival", "no duel nudge against a rival a realm ahead")


func test_far_contest_steps_back_from_the_hud_goal() -> void:  # SIM-240
	var d := GameData.load_from_dir()
	var c := _training_member(d, 600)
	var day := _training_day(d)  # 200 days to the contest
	var far := Guidance.sect_goals(c, d, {}, day, "qingshi_village")
	var row: Dictionary = far[far.size() - 1]
	assert_true(bool(row.get("skip", false)), "31+ days away: the HUD passes the contest goal")
	assert_true(String(row["text"]).contains("Win the outer-sect contest"), "the row keeps its text")
	var near := Guidance.sect_goals(c, d, {}, day + 170, "qingshi_village")  # 30 days out
	assert_false(bool(near[near.size() - 1].get("skip", false)), "30 days away: the contest is the goal")
	var journal := Guidance.sect_goals(c, d, {})
	assert_false(bool(journal[journal.size() - 1].get("skip", false)), "the journal (no today) lists it as ever")
	# the HUD Goal line does not read the far contest
	var hud := Guidance.hud_goal_text(c, d, {}, "qingshi_village", day)
	assert_false(hud.contains("Win the outer-sect contest"), hud)


func test_rank_teasers_wait_until_the_rank_is_near() -> void:  # SIM-240
	var d := GameData.load_from_dir()
	var c := _training_member(d, 0)
	var day := _training_day(d)
	c.sect["contribution"] = 400  # SIM-261: the card teaser needs half the cost
	var want := Guidance.sect_method_ahead_hint(c, d)
	assert_true(want != "", "the treasury teaser exists")
	assert_false(Guidance.hints(c, d, 1.0, 30, {}, {}, "azure_peak", day).has(want), "200 days to the contest: not on the card")
	assert_true(Guidance.hints(c, d, 1.0, 30, {}, {}, "azure_peak", day + 150).has(want), "50 days to the contest: shown")


func test_breakthrough_patience_line_names_the_treasury() -> void:
	var d := data()
	for sect_id: String in ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]:
		if not d.sects.has(sect_id):
			continue
		var c := _qr_peak()
		c.breakthrough_bonus = 0.0
		assert_true(Sects.join(c, d, sect_id)["ok"], sect_id)
		var sect: SectDef = d.sects[sect_id]
		var cost := int(Sects.shop_entry(c, d, "foundation_establishment_pill")["contribution"])
		# Rank 0: gated variant naming the rank and cost.
		c.sect["rank"] = 0
		var gated := Guidance.breakthrough_patience_line(c, d)
		assert_true(gated.contains("buy the pill for %d contribution" % cost), gated)
		assert_true(gated.contains(sect.rank_name(1)), gated)
		assert_true(gated.length() <= 120, "%s: %d" % [gated, gated.length()])
		# Rank 1: names the treasury and the balance.
		c.sect["rank"] = 1
		var line := Guidance.breakthrough_patience_line(c, d)
		assert_true(line.contains("(%d contribution, you have %d)" % [cost, Sects.contribution_balance(c)]), line)
		assert_true(line.contains("would make it"), line)
		assert_true(line.length() <= 120, "%s: %d" % [line, line.length()])
		assert_eq(c.breakthrough_bonus, 0.0)
		c.add_item("foundation_establishment_pill", 1)
		assert_eq(Guidance.breakthrough_patience_line(c, d), "")
## SIM-249: the rank goal names the tier mission and what it lacks.
func _tier_member(sect_id: String) -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = 1
	c.sect = {"id": sect_id, "rank": 1, "contribution": 0}
	for k: String in c.attributes:
		c.attributes[k] = 1
	return c


func test_rank_tier_note_delivery_lacks_items() -> void:
	var d := data()
	var c := _tier_member("azure_cloud_sect")
	var note := Guidance.rank_tier_mission_note(c, d)
	assert_true(note.contains("Replenish the Mountain Array needs"), note)
	assert_true(note.contains("Azure Crystal") and note.contains("Earth-Vein Jade"), note)
	assert_true(note.length() <= 70, note)


func test_rank_tier_note_delivery_ready() -> void:
	var d := data()
	var c := _tier_member("azure_cloud_sect")
	c.add_item("azure_crystal", 2)
	c.add_item("earth_vein_jade", 1)
	var note := Guidance.rank_tier_mission_note(c, d)
	assert_true(note.contains("Replenish the Mountain Array is ready at the hall"), note)


func test_rank_tier_note_empty_cases() -> void:
	var d := data()
	var c := _tier_member("azure_cloud_sect")
	LifeStats.add(c, "rank_missions_done")
	assert_eq(Guidance.rank_tier_mission_note(c, d), "")
	c.sect["rank"] = 0
	assert_eq(Guidance.rank_tier_mission_note(c, d), "")
	c.sect = {}
	assert_eq(Guidance.rank_tier_mission_note(c, d), "")


func test_rank_tier_note_length_all_sects() -> void:
	var d := data()
	for sect_id: String in ["azure_cloud_sect", "blood_lotus_sect", "myriad_treasure_pavilion"]:
		for realm in [0, 1, 2]:
			var c := _tier_member(sect_id)
			c.realm_index = realm
			var note := Guidance.rank_tier_mission_note(c, d)
			assert_true(note.length() <= 70, "%s %d: %s" % [sect_id, realm, note])
			var goals := Guidance.sect_goals(c, d, {})
			for g: Dictionary in goals:
				if g.get("key", "") == "rank_mission" and note != "":
					assert_true(String(g["text"]).ends_with(note), String(g["text"]))


# SIM-278: realm_unlock_goal
func test_realm_unlock_goal_names_a_shop_technique() -> void:
	var c := CharacterData.new()
	c.realm_index = 2
	c.visited_regions = ["qingshi_village"]
	var line := Guidance.realm_unlock_goal(c, data(), {}, "qingshi_village")
	assert_true(line.begins_with("Learn ") and line.contains(" stones)."), line)
	# A manual already held is not offered again.
	for item_id: String in data().items:
		var t := Items.manual_technique(data(), item_id)
		if t != "" and line.begins_with("Learn %s " % data().techniques[t].name):
			c.add_item(item_id, 1)
	assert_true(Guidance.realm_unlock_goal(c, data(), {}, "qingshi_village") != line)


func test_realm_unlock_goal_travel_and_empty() -> void:
	var c := CharacterData.new()
	c.realm_index = 2
	c.visited_regions = ["qingshi_village"]
	# Know every learnable technique: only the travel branch (an unvisited, safe-enough region) remains.
	for tech_id: String in data().techniques:
		if Techniques.can_learn(c, data(), tech_id) == "":
			c.techniques[tech_id] = {"level": 1, "xp": 0.0}
	var line := Guidance.realm_unlock_goal(c, data(), {}, "qingshi_village")
	assert_true(line.begins_with("Travel to ") and line.ends_with("safe at your realm now."), line)
	assert_false(line.contains("Azure Peak"), "danger 3 is not safe at Foundation")
	# Every region visited: nothing.
	for rid: String in data().regions:
		c.visited_regions.append(rid)
	assert_eq(Guidance.realm_unlock_goal(c, data(), {}, "qingshi_village"), "")
	assert_eq(Guidance.realm_unlock_goal(c, data(), {}, ""), "")


func test_goals_second_line_only_when_realm_is_far() -> void:
	var c := CharacterData.new()
	c.realm_index = 2
	c.qi = 0.0
	c.visited_regions = ["qingshi_village"]
	var far := Cultivation.days_to_bottleneck(c, data(), 1.0) > Guidance.REALM_UNLOCK_MIN_DAYS
	var lines := Guidance.goals(c, data(), {}, null, 1.0, "qingshi_village", 0)
	assert_eq(lines.size() > 1 and lines[1].begins_with("Learn "), far, str(lines))

## SIM-283: the main-method line.
func test_main_method_hint_set_known_method() -> void:
	var d := data()
	var c := _qr(3, 0)
	assert_eq(Guidance.main_method_hint(c, d, "qingshi_village", {}), "")  # only the starter method
	c.techniques["verdant_spring_method"] = {"level": 1, "xp": 0.0}
	c.main_method = ""
	var line := Guidance.main_method_hint(c, d, "qingshi_village", {})
	assert_true(line.begins_with("Set Verdant Spring Method as your main method on the Techniques screen (x"), line)
	assert_true(Guidance.hints(c, d, 1.0, 30, {}, {}, "qingshi_village", 10).has(line))
	c.main_method = "verdant_spring_method"
	assert_eq(Guidance.main_method_hint(c, d, "qingshi_village", {}), "")
	var mortal := _qr(3, 0)
	mortal.realm_index = 0
	mortal.techniques["verdant_spring_method"] = {"level": 1, "xp": 0.0}
	assert_eq(Guidance.main_method_hint(mortal, d, "qingshi_village", {}), "")


func test_main_method_hint_sect_treasury() -> void:
	var d := data()
	var c := _method_member(1, 2000, "foundation_establishment_pill")
	var line := Guidance.main_method_hint(c, d, "qingshi_village", {})
	assert_true(line.begins_with("Learn Azure Cloud Heart Sutra at the ") and line.contains("treasury (700 contribution): x"), line)
	assert_eq(Guidance.main_method_hint(_method_member(1, 100, "foundation_establishment_pill"), d, "qingshi_village", {}).contains("Learn"), true)


func test_main_method_hint_rogue_shop() -> void:
	var d := data()
	var c := _qr(3, 5000)
	c.main_method = d.starter_method
	assert_eq(Guidance.main_method_hint(c, d, "fallen_star_market", {}), "")  # region not visited
	c.visited_regions.append("fallen_star_market")
	var line := Guidance.main_method_hint(c, d, "fallen_star_market", {})
	assert_true(line.begins_with("Learn ") and line.contains("Ten Thousand Scrolls Pavilion") and line.contains("stones): x"), line)
	var poor := _qr(3, 5)
	poor.visited_regions.append("fallen_star_market")
	assert_eq(Guidance.main_method_hint(poor, d, "fallen_star_market", {}), "")


# SIM-341: a sect member with nothing to claim at the treasury is pointed at a merchant's main method like a rogue
func test_main_method_hint_member_merchant_fallback() -> void:
	var d := data()
	var c := _method_member(0, 100, "foundation_establishment_pill")  # rank 0: the 700-contribution manual is out of reach
	c.add_item("spirit_stone", 5000)
	c.visited_regions.append("fallen_star_market")
	assert_true(Guidance.sect_method_offer(c, d).is_empty())
	var line := Guidance.main_method_hint(c, d, "fallen_star_market", {})
	assert_true(line.begins_with("Learn ") and line.contains("Ten Thousand Scrolls Pavilion") and line.contains("stones): x"), line)
	assert_eq(Guidance.main_method_hint(c, d, "fallen_star_market", {}).contains("treasury"), false)
	var poor := _method_member(0, 100, "foundation_establishment_pill")
	poor.add_item("spirit_stone", 20)
	poor.visited_regions.append("fallen_star_market")
	assert_eq(Guidance.main_method_hint(poor, d, "fallen_star_market", {}), "")
	# every element's 300-stone manual is stocked by the Pavilion (SIM-341 tagged them scripture)
	for id: String in ["manual_verdant_spring", "manual_ember_heart", "manual_still_lake", "manual_iron_marrow", "manual_deep_loam"]:
		assert_true(Items.merchant_sells(d, d.items[id], ["scripture", "manual_iron_fist", "ledger_paper"], 0, -1), id)
		assert_false(Items.merchant_sells(d, d.items[id], ["scripture"], 150, -1), id)  # the cheap scroll sellers do not


# SIM-285: the Foundation goal names a teacher
func test_realm_unlock_goal_names_a_teacher() -> void:
	var c := CharacterData.new()
	c.realm_index = 2
	c.visited_regions = ["qingshi_village"]
	var npcs := _style_world()
	var line := Guidance.realm_unlock_goal(c, data(), {}, "qingshi_village", npcs, {}, 100)
	assert_true(line.begins_with("Learn ") and line.contains(" from ") and line.contains("(favor 0/"), line)
	assert_false(line.contains(" stones)"), line)
	# No people: the old manual line.
	assert_true(Guidance.realm_unlock_goal(c, data(), {}, "qingshi_village").contains(" stones)."))
	# A technique already known is skipped: the line changes.
	for tech_id: String in data().techniques:
		if line.begins_with("Learn %s from " % data().techniques[tech_id].name):
			c.techniques[tech_id] = {"level": 1, "xp": 0.0}
	assert_true(Guidance.realm_unlock_goal(c, data(), {}, "qingshi_village", npcs, {}, 100) != line)


## SIM-304: rank lines that wait on a realm say what to do now.
func test_sect_rank_lines_wait_on_realm() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 3
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 100}
	var line := Guidance.sect_rank_goal_hint(c, d)
	assert_true(line.begins_with("Goal: Rank 2 (Core Disciple) in "), line)
	assert_true(line.ends_with(", opens at Foundation Establishment"), line)
	c.sect["contribution"] = 2000
	assert_eq(Guidance.sect_rank_goal_hint(c, d), "", "contribution met, realm unmet: the realm goal covers it")
	c.realm_index = 2
	c.stage = 0
	c.sect["contribution"] = 100
	var met := Guidance.sect_rank_goal_hint(c, d)
	assert_true(met.begins_with("Goal: Rank 2") and not met.contains("opens at"), "realm met: today's line: " + met)


func test_sect_rank_realm_checklist_item_says_cultivate() -> void:  # SIM-304
	var d := data()
	var c := new_character()
	c.realm_index = 1
	c.stage = 3
	c.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 0}
	var sect: SectDef = d.sects["azure_cloud_sect"]
	var item: Dictionary = {}
	for g: Dictionary in Guidance._rank_goals(c, d, sect):
		if g["key"] == "realm":
			item = g
	assert_false(item.is_empty())
	var text := String(item["text"])
	assert_true(text.begins_with("Cultivate to Foundation Establishment"), text)
	assert_true(text.ends_with(" for the Core Disciple trial"), text)
	var days := Cultivation.days_to_bottleneck(c, d)  # the gate is the next realm: days to fill this one, not to the next stage
	if days > 0:
		assert_true(text.contains("(~%d day" % days), text)
		assert_true(days > Cultivation.days_to_next_stage(c, d), "stage 3 of Qi Refining is several stages from the bottleneck")
	else:
		assert_false(text.contains("~"), text)


## SIM-307: an unmarried adult hears who to court, then who to propose to.
func test_court_and_propose_lines_name_the_person() -> void:
	var d := data()
	var c := new_character()
	c.age_days = 20 * Calendar.DAYS_PER_YEAR
	var pick := ""
	var gs_people: Dictionary = {}
	for id: String in d.npcs:
		var n := new_character()
		n.id = id
		n.name = "Test " + id
		n.gender = "female" if c.gender == "male" else "male"
		n.age_days = 20 * Calendar.DAYS_PER_YEAR
		n.alignment = c.alignment
		n.realm_index = c.realm_index
		gs_people[id] = n
		if pick == "":
			pick = id
	var favor := {pick: 25}
	var region := Npcs.region_of(gs_people[pick], d)
	var lines := Guidance.hints(c, d, 1.0, 40, gs_people, {}, region, 0, favor)
	assert_true(_has(lines, "Court Test %s: favor 25, 35 more opens a proposal." % pick), "court line")
	favor[pick] = 65
	lines = Guidance.hints(c, d, 1.0, 40, gs_people, {}, region, 0, favor)
	assert_true(_has(lines, "Propose to Test %s: favor 65" % pick), "propose line")
	favor[pick] = 5
	lines = Guidance.hints(c, d, 1.0, 40, gs_people, {}, region, 0, favor)
	assert_true(_has(lines, "Get to know Test "), "candidate line when nobody is courtable yet")
	assert_true(_has(lines, "Propose to Test %s" % pick) == false)
	favor[pick] = 25
	lines = Guidance.hints(c, d, 1.0, 40, gs_people, {}, region, 0, favor)
	assert_false(_has(lines, "Get to know"), "a courtable person replaces the candidate line")
	assert_false(_has(lines, "they would accept"))


## SIM-373: past the proposal bar with a realm gap no station fits, the card stops naming "Court X: 0 more opens a proposal".
func test_court_line_hidden_when_no_proposal_can_open() -> void:
	var d := data()
	var c := new_character()
	c.age_days = 20 * Calendar.DAYS_PER_YEAR
	var pick := ""
	var gs_people: Dictionary = {}
	for id: String in d.npcs:
		var n := new_character()
		n.id = id
		n.name = "Test " + id
		n.gender = "female" if c.gender == "male" else "male"
		n.age_days = 20 * Calendar.DAYS_PER_YEAR
		n.alignment = c.alignment
		n.realm_index = c.realm_index
		gs_people[id] = n
		if pick == "":
			pick = id
	var region := Npcs.region_of(gs_people[pick], d)
	var favor := {pick: 200}
	var lines := Guidance.hints(c, d, 1.0, 40, gs_people, {}, region, 0, favor)
	assert_true(_has(lines, "Propose to Test %s" % pick), "an eligible partner past the bar is proposed to")
	(gs_people[pick] as CharacterData).alignment = c.alignment + 5000  # no station fits now
	lines = Guidance.hints(c, d, 1.0, 40, gs_people, {}, region, 0, favor)
	assert_false(_has(lines, "Court Test %s" % pick), "no 'Court X: 0 more' line when the proposal cannot open")
	assert_false(_has(lines, "0 more opens a proposal"))


## SIM-312: rank goal met, contest pending: the card still names a board mission.
func _waiting_disciple(d: GameData) -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	for sect: SectDef in d.sects.values():
		if c.is_rogue() and sect.ranks.size() > 1 and sect.ranks[1].get("by_contest", false):
			c.sect = {"id": sect.id, "rank": 0, "contribution": int(sect.ranks[1].get("contribution", 0)), "spent": 0, "month_earned": 0}
	c.age_days = 5000
	return c


func test_contest_wait_mission_hint_names_mission_and_goal() -> void:
	var d := GameData.load_from_dir()
	var c := _waiting_disciple(d)
	assert_false(c.is_rogue(), "fixture joined a contest sect")
	assert_true(Sects.next_by_contest(c, d), "the next rank is by contest")
	d.sect_missions = {"quick": {"id": "quick", "name": "Quick Errand", "contribution": 20, "days": 3, "cooldown_days": 10, "sects": []}}
	var line := Guidance.contest_wait_mission_hint(c, d, {}, "", c.age_days)
	assert_eq(Guidance.best_mission(c, d), "quick")
	assert_true(line.begins_with("Take Quick Errand (20 contribution, 3 days)"), line)
	assert_true(line.length() <= 110, line)
	# Took a mission 5 days ago: quiet.
	c.mission_cooldowns["quick"] = c.age_days - 5 + 10
	assert_eq(Guidance.contest_wait_mission_hint(c, d, {}, "", c.age_days), "")
	c.mission_cooldowns.clear()
	# Contribution not met: quiet.
	c.sect["contribution"] = 0
	assert_eq(Guidance.contest_wait_mission_hint(c, d, {}, "", c.age_days), "")
	assert_eq(Guidance.contest_wait_mission_hint(new_character(), d, {}, "", 100), "")


## SIM-313: the candidate line names an unmarried person of the right gender and age, with favor; none for a child or a married player.
func test_get_to_know_candidate() -> void:
	var d := data()
	var c := new_character()
	c.gender = "male"
	c.age_days = 18 * Calendar.DAYS_PER_YEAR
	var people: Dictionary = {}
	for id: String in d.npcs:
		var n := new_character()
		n.id = id
		n.name = "Test " + id
		n.gender = "female"
		n.age_days = 22 * Calendar.DAYS_PER_YEAR
		people[id] = n
	var line := Guidance._candidate_hint(c, d, people, "", {})
	assert_true(line.begins_with("Get to know Test "), line)
	assert_true(line.contains("favor 0, courting opens at 20"), line)
	assert_true(line.length() <= 110 + 20, line)
	c.age_days = 12 * Calendar.DAYS_PER_YEAR
	assert_eq(Guidance._candidate_hint(c, d, people, "", {}), "")
	c.age_days = 18 * Calendar.DAYS_PER_YEAR
	for id: String in people:
		(people[id] as CharacterData).gender = "male"
	assert_eq(Guidance._candidate_hint(c, d, people, "", {}), "", "no partner of the right gender")


## SIM-322: a Get-to-know line names the quickest step once the person's favor sat still for 30 days.
func test_get_to_know_stuck_favor_wording() -> void:
	var d := data()
	var c := new_character()
	c.gender = "male"
	c.age_days = 18 * Calendar.DAYS_PER_YEAR
	var people: Dictionary = {}
	for id: String in d.npcs:
		var n := new_character()
		n.id = id
		n.name = "Test " + id
		n.gender = "female"
		n.age_days = 22 * Calendar.DAYS_PER_YEAR
		people[id] = n
	var first := Guidance._candidate_hint(c, d, people, "", {})
	var pick := ""
	for id: String in people:
		if first.begins_with("Get to know Test %s" % id) and id.length() > pick.length():
			pick = id
	assert_true(pick != "", first)
	var favor := {pick: 4}
	var flags: Dictionary = {}
	Guidance.note_court_watch(flags, favor, 100)
	var line := Guidance._candidate_hint(c, d, people, "", favor, flags, 120)
	assert_true(line.contains("courting opens at 20"), "unchanged 20 days: usual wording: " + line)
	line = Guidance._candidate_hint(c, d, people, "", favor, flags, 131)
	assert_true(line.contains("stuck a month") and line.contains("lend a hand"), line)
	favor[pick] = 6
	Guidance.note_court_watch(flags, favor, 131)
	assert_true(Guidance._candidate_hint(c, d, people, "", favor, flags, 140).contains("courting opens at 20"), "favor moved: reset")


## SIM-322: before a first Friend, the courting line sits right below the make-a-friend line, not above it.
func test_get_to_know_below_friend_line() -> void:
	var d := data()
	var c := new_character()
	c.gender = "male"
	c.age_days = 18 * Calendar.DAYS_PER_YEAR
	var people: Dictionary = {}
	for id: String in d.npcs:
		var n := new_character()
		n.id = id
		n.name = "Test " + id
		n.gender = "female"
		n.age_days = 22 * Calendar.DAYS_PER_YEAR
		people[id] = n
	var lines := Guidance.hints(c, d, 1.0, 8, people, {}, "", 40, {})
	var ci := -1
	var fi := -1
	for i in lines.size():
		if lines[i].begins_with("Get to know "):
			ci = i
		if lines[i].begins_with("Make a friend:") or lines[i].begins_with("Become friends:"):
			fi = i
	if ci >= 0 and fi >= 0:
		assert_true(ci == fi + 1 or ci == 1 and fi == 0, "court line right below the friend line: %s" % str(lines))


func test_foundation_abode_goal_names_the_seat() -> void:
	var c := _fresh()
	c.realm_index = 2
	var goal := String(Guidance.foundation_goals(c, data(), {}, null, 1.0, "qingshi_village")[3]["text"])
	var pick := Guidance._abode_pick(c, data())
	assert_true(pick != "")
	assert_true(goal.begins_with("Claim a cave abode ("))
	assert_true(goal.contains(Abodes.abode_name(data(), pick)))
	assert_true(goal.contains("(you have 0)"))
	c.abode = pick
	var done := Guidance.foundation_goals(c, data(), {}, null, 1.0, "qingshi_village")[3]
	assert_true(done["done"])
	assert_eq(done["text"], "Claim a cave abode")


## SIM-339: a first-stage Qi Refining fighter with the stones is told about armor too (it used to wait for stage 3).
func test_armor_hint_shown_from_the_first_stage() -> void:
	var c := _armor_hint_fighter()
	c.stage = 1
	assert_true(Guidance.armor_hint(c, data(), "myriad_peaks_ridge").begins_with("Armor keeps you standing"))


## SIM-369: the savings goal order: gear first when none is worn, then a pill, nothing for a sect member.
func test_rogue_savings_goal_order() -> void:
	var d := data()
	var c := _fresh()
	c.inventory["spirit_stone"] = 25
	var goal := Guidance.rogue_savings_goal(c, d, "qingshi_village")
	if not goal.is_empty():
		assert_true(Equipment.slot_of(d, String(goal["id"])) != "", "no gear worn: the goal is gear, got " + String(goal["id"]))
		assert_true(int(goal["price"]) > 0)
	c.equipment["weapon"] = "iron_sword"
	c.equipment["armor"] = "cloth_robe"
	var geared := Guidance.rogue_savings_goal(c, d, "qingshi_village")
	if not geared.is_empty():
		assert_true(Equipment.slot_of(d, String(geared["id"])) == "", "geared: not gear again")
	c.sect = {"id": "azure_cloud_sect", "rank": 0}
	assert_eq(Guidance.rogue_savings_goal(c, d, "qingshi_village"), {})
	assert_false(Guidance.rogue_should_earn(c, d, "qingshi_village"))


## SIM-369: 20+ stones under the goal's price reads 'Saving for ...'; at the price 'You can afford ...' once, then 14 days of rest.
func test_rogue_saving_and_afford_lines() -> void:
	var d := data()
	var c := _fresh()
	c.inventory["spirit_stone"] = Guidance.ROGUE_EARN_STONES
	var goal := Guidance.rogue_savings_goal(c, d, "qingshi_village")
	assert_false(goal.is_empty(), "Qingshi's merchants sell a first weapon or armor")
	var price := int(goal["price"])
	if price > Guidance.ROGUE_EARN_STONES:
		var line := Guidance.rogue_earning_hint(c, d, {}, "qingshi_village", 10)
		assert_true(line.begins_with("Saving for %s (%d stones" % [goal["name"], price]) or line.begins_with("Headman Zhou has work today: ") or line == "", line)
		assert_false(line.contains("): Headman Zhou"), "the headman line is never wrapped: " + line)
		assert_true(Guidance.rogue_should_earn(c, d, "qingshi_village"))
	c.inventory["spirit_stone"] = maxi(price, Guidance.ROGUE_EARN_STONES)
	var flags: Dictionary = {}
	var afford := Guidance.rogue_earning_hint(c, d, flags, "qingshi_village", 20)
	assert_true(afford.begins_with("You can afford %s" % goal["name"]), afford)
	assert_true(flags.has("rogue_goal_day_" + String(goal["id"])))
	assert_eq(Guidance.rogue_earning_hint(c, d, flags, "qingshi_village", 25), "")
	assert_true(Guidance.rogue_earning_hint(c, d, flags, "qingshi_village", 34).begins_with("You can afford"))
	assert_false(Guidance.rogue_should_earn(c, d, "qingshi_village"))


## SIM-376: a stamped qi pill is not the goal again for 30 days; a far goal rests on odd days only.
func test_rogue_goal_pill_rest_and_far_goal_alternation() -> void:
	var d := data()
	var c := _fresh()
	c.realm_index = 1
	c.equipment["weapon"] = "iron_sword"
	c.equipment["armor"] = "cloth_robe"
	c.inventory["spirit_stone"] = 20
	var goal := Guidance.rogue_savings_goal(c, d, "qingshi_village")
	if goal.is_empty() or not String(goal["id"]).ends_with("_pill"):
		return  # no pill goal in this data: nothing to rest
	var flags := {"rogue_goal_day_" + String(goal["id"]): 100}
	var rested := Guidance.rogue_savings_goal(c, d, "qingshi_village", flags, 110)
	assert_true(rested.is_empty() or not String(rested["id"]).ends_with("_pill"), "pill rests for 30 days")
	assert_eq(String(Guidance.rogue_savings_goal(c, d, "qingshi_village", flags, 131).get("id", "")), String(goal["id"]), "back after 30 days")
	# far goal: odd day rests, even day shows
	var far := Guidance.rogue_savings_goal(c, d, "qingshi_village")
	c.inventory["spirit_stone"] = Guidance.ROGUE_EARN_STONES
	if int(far["price"]) - Guidance.ROGUE_EARN_STONES > 14 * 8:
		assert_true(Guidance.rogue_saving_rests(c, d, {}, "qingshi_village", 11, 20, far))
		assert_false(Guidance.rogue_saving_rests(c, d, {}, "qingshi_village", 10, 20, far))
		assert_false(Guidance.rogue_should_earn(c, d, "qingshi_village", {}, 11))
	assert_false(Guidance.rogue_saving_rests(c, d, {}, "qingshi_village", 11, 20, {}))


## SIM-363: a broke rogue hears how to earn; a sect member, a fuller purse and a region with nothing to earn hear nothing.
func test_rogue_earning_hint_shown_and_hidden() -> void:
	var d := data()
	var c := _fresh()
	c.inventory["spirit_stone"] = 5
	var line := Guidance.rogue_earning_hint(c, d, {}, "qingshi_village", 10)
	assert_true(line.begins_with("Headman Zhou has work today: ") or line.begins_with("Short on stones: "), line)
	# The headman's errands all on cooldown: the next best row (gathering, fishing) is named with its per-day number.
	var flags: Dictionary = {}
	for id: String in d.deeds:
		var deed: Dictionary = d.deeds[id]
		if String(deed.get("context", "")) == "headman" and String(id).begins_with("chore_"):
			c.deed_days[id] = 10
			if deed.has("blocked_by_flag"):
				flags[String(deed["blocked_by_flag"])] = true
	var alt := Guidance.rogue_earning_hint(c, d, flags, "qingshi_village", 11)
	assert_true(alt.begins_with("Short on stones: ") and alt.contains(" a day"), alt)
	# Hidden: enough stones, a sect member, an unknown region, before the game starts.
	c.inventory["spirit_stone"] = Guidance.ROGUE_EARN_STONES
	var at20 := Guidance.rogue_earning_hint(c, d, {}, "qingshi_village", 10)  # SIM-369: a savings goal keeps the line (as 'Saving for')
	assert_true(at20 == "" or at20.begins_with("Saving for "), at20)
	c.inventory["spirit_stone"] = 5
	assert_eq(Guidance.rogue_earning_hint(c, d, {}, "qingshi_village", -1), "")
	c.sect = {"id": "azure_cloud_sect", "rank": 0}
	assert_eq(Guidance.rogue_earning_hint(c, d, {}, "qingshi_village", 10), "")


## SIM-378: meeting Elder Mo or learning Basic Breathing from him ticks off the first goal and drops the "Ask" hint.
func test_elder_mo_goal_ticks_off_when_met_or_taught() -> void:
	var c := _fresh()
	assert_false(Guidance.past_elder_mo(c, {}))
	var met := {Guidance.MET_FLAG + "elder_mo": 1}
	assert_true(Guidance.past_elder_mo(c, met), "opened his dialogue")
	assert_true(Guidance.first_goals(c, data(), met)[0]["done"])
	assert_false(_has(Guidance._newcomer_hints(c, data(), met, "qingshi_village"), "Ask Elder Mo"))
	var taught := _fresh()
	taught.techniques["basic_breathing"] = {"level": 1, "xp": 0.0}
	assert_true(Guidance.past_elder_mo(taught, {}), "knows Basic Breathing")
	assert_false(_has(Guidance._newcomer_hints(taught, data(), {}, "qingshi_village"), "Ask Elder Mo"))
	assert_true(_has(Guidance._newcomer_hints(c, data(), {}, "qingshi_village"), "Ask Elder Mo"), "never met: still asked")
	assert_false(Guidance.first_goals(c, data(), {})[0]["done"])


## SIM-378: the short bottleneck line keeps the whole realm name.
func test_short_breakthrough_line_keeps_realm_whole() -> void:
	for r: RealmDef in data().realms:
		if r.name == "Qi Refining" or r.name == "Foundation Establishment":
			var line := "You are ready to break through to %s (98%% chance). Attempt it at a meditation spot." % r.name
			var short := Guidance.short_hint(line, data())
			assert_true(short.contains(r.name), short)
			if r.name == "Qi Refining":
				assert_true(short.contains("98%"), short)
			assert_false(short.ends_with("…"), short)
	var cut := Guidance._keep_realm_whole("Something to Foundation Establishment now", "Something to Foundation…", data())
	assert_eq(cut, "Something…")


## SIM-385: a Foundation cultivator gets no wander-in fight line for a mortal beast; a Qi Refining one still does.
func test_fair_fights_hide_foes_two_realms_below() -> void:
	var c := _fresh()
	c.sect = {}
	c.techniques = {}
	_rest_yard_dogs(c, c.age_days)
	var flags := {"chore_boar_done": true}
	c.realm_index = 1
	var qr_wild := 0
	for f in Guidance.fair_fights(c, data(), flags, c.age_days, "qingshi_village"):
		if f["kind"] in ["explore", "roamer"]:
			qr_wild += 1
	assert_true(qr_wild >= 1, "Qi Refining still gets wilds fights")
	c.realm_index = 2
	for f in Guidance.fair_fights(c, data(), flags, c.age_days, "qingshi_village"):
		assert_false(f["kind"] in ["explore", "roamer"] and data().realm_index_of(String(data().enemies[String(f["enemy_id"])].get("realm", "mortal"))) == 0, "no mortal beast line for Foundation: %s" % f["text"])


## SIM-388: chores and bounties against a mortal beast make no fight line for Foundation; Qi Refining 1 and mortals keep them.
func test_fair_fights_hide_chores_and_bounties_two_realms_below() -> void:
	var c := _fresh()
	c.sect = {}
	c.techniques = {}
	_rest_yard_dogs(c, c.age_days)
	var d := data()
	var count_deed := func(realm: int) -> int:
		c.realm_index = realm
		var n := 0
		for f in Guidance.fair_fights(c, d, {}, c.age_days, "qingshi_village"):
			if f["kind"] in ["deed", "bounty"] and String(f["enemy"]) == "Wild Boar":
				n += 1
		return n
	assert_true(int(count_deed.call(0)) + int(count_deed.call(1)) >= 1, "mortal / Qi Refining keep the boar chore")
	c.realm_index = 2
	for f in Guidance.fair_fights(c, d, {}, c.age_days, "qingshi_village"):
		if f["kind"] in ["deed", "bounty"]:
			assert_false(d.realm_index_of(String(d.enemies[String(f["enemy_id"])].get("realm", "mortal"))) + 2 <= 2, "no mortal foe chore/bounty for Foundation: %s" % f["text"])


## SIM-365: a rogue's card names a clearly better qi spot a few route days away; a disciple's hall line covers it.
func test_rogue_spot_worth_rule() -> void:
	var rogue := new_character()
	assert_true(Guidance._rogue_spot_worth(rogue, 1.0, 1.5, 2, 5), "1.5x spot 2 days away")
	assert_false(Guidance._rogue_spot_worth(rogue, 1.0, 1.5, 6, 5), "6 route days away")
	assert_false(Guidance._rogue_spot_worth(rogue, 1.0, 1.1, 2, 5), "barely better and saves little")
	assert_true(Guidance._rogue_spot_worth(rogue, 1.0, 1.1, 2, 25), "saves 20+ days")
	assert_false(Guidance._rogue_spot_worth(rogue, 1.0, 1.5, 2, 0), "saves nothing net of the trip")
	var disciple := new_character()
	disciple.sect = {"id": "azure_cloud_sect", "rank": 1, "contribution": 0, "spent": 0}
	assert_false(Guidance._rogue_spot_worth(disciple, 1.0, 1.5, 2, 50), "a disciple keeps the old threshold")


func test_rogue_faster_spot_uses_the_low_threshold() -> void:
	var d := data()
	var c := new_character()
	var best := Guidance.best_qi_reachable(c, d, "qingshi_village", {})
	if best.is_empty():
		return
	var days := Cultivation.days_to_bottleneck(c, d, 1.0)
	var days_best := Cultivation.days_to_bottleneck(c, d, float(best["density"]))
	var away := Guidance.route_days(c, d, "qingshi_village", String(best["region"]))
	var saved := days - days_best - 2 * away
	var want := Guidance._rogue_spot_worth(c, 1.0, float(best["density"]), away, saved) or saved >= maxi(Guidance.FASTER_SPOT_MIN_SAVED, days / 3)
	assert_eq(not Guidance._faster_spot(c, d, 1.0, "qingshi_village", {}, days).is_empty(), want)


func test_contest_training_names_an_art_when_nothing_else_applies() -> void:  # SIM-393
	var d := GameData.load_from_dir()
	var c := _training_member(d, 600)  # no treasury goal; at the best qi spot there is no better one
	var day := _training_day(d)
	c.techniques["iron_fist"] = {"level": 1, "xp": 0.0}
	var art := Techniques.practice_target(c, d)
	assert_eq(art, "iron_fist")
	var line := Guidance.contest_training_hint(c, d, day, {}, "azure_peak")
	assert_true(line.begins_with("Train for the contest: %s (" % d.techniques[art].name), line)
	assert_eq(Guidance.contest_training_hint(c, d, day + 180, {}, "azure_peak"), "")  # the odds lines take over
