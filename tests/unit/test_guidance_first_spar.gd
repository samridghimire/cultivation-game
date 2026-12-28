extends TestCase
## GUIDE-306: Guidance.first_spar_hint names someone here who would spar, for the first bout only.


func _fixture() -> Array:
	var d := data()
	var c := CharacterFactory.create("Sparrer", d, seeded_rng(3))
	c.realm_index = 1
	c.sect = {}
	var people := {}
	var rival := Rivals.spawn(c, people, d, seeded_rng(), "qingshi_village")
	rival.realm_index = 1
	rival.stage = 0
	return [d, c, people, rival]


func test_first_spar_hint_names_a_willing_partner_here() -> void:
	var s := _fixture()
	var d: GameData = s[0]
	var c: CharacterData = s[1]
	var people: Dictionary = s[2]
	var rival: CharacterData = s[3]
	var favor := {rival.id: 20}
	var line := Guidance.first_spar_hint(c, d, people, favor, "qingshi_village", 100, {})
	assert_true(line.begins_with("%s (" % rival.name) and line.contains(" here would spar with you"), line)
	assert_eq(Guidance.first_spar_hint(c, d, people, favor, "other_region", 100, {}), "", "not here")
	c.npc_action_days["spar:" + rival.id] = 90
	assert_eq(Guidance.first_spar_hint(c, d, people, favor, "qingshi_village", 100, {}), "", "only the first bout")


## SIM-050: the Next steps card's short forms keep what the spar and pointers lines say (both were cut to "<Name> (<realm>) here").
func test_short_forms_of_spar_and_pointers_lines() -> void:
	var spar := Guidance.short_hint("Bai Qingwu (Foundation Establishment) here would spar with you: a friendly bout trains your techniques.", data())
	assert_eq(spar, "Spar with Bai Qingwu")
	var pointers := Guidance.short_hint("Bai Qingwu (Foundation Establishment) here could point out flaws in your Basic Breathing Method.", data())
	assert_true(pointers.begins_with("Pointers"), pointers)
	assert_true(pointers.length() <= Guidance.SHORT_HINT_CHARS, pointers)
	assert_true(pointers != spar)


## SIM-370: a courting line naming someone more than 3 route days away ranks below a local line; with only far lines left,
## a local explore line is added above them.
func test_far_courting_line_ranks_below_local_lines() -> void:
	var d := data()
	var c := CharacterFactory.create("Farwalker", d, seeded_rng(3))
	var here := "qingshi_village"
	var far_id := ""
	for rid: String in d.regions:
		if Guidance.route_days(c, d, here, rid) > Guidance.FAR_LINE_DAYS:
			far_id = rid
			break
	assert_true(far_id != "", "a region more than 3 days from Qingshi")
	var court := "Court Li Wen in %s: favor 25, 35 more opens a proposal." % Exploration.region_name(d, far_id)
	var local := "Sect mission: fetch something."
	var out := Guidance._far_lines_last(PackedStringArray([court, local]), c, d, here, {}, 10, {}, {})
	assert_eq(out[0], local, "the local line leads")
	assert_eq(out[1], court)
	var near_court := "Court Li Wen: favor 25, 35 more opens a proposal."
	out = Guidance._far_lines_last(PackedStringArray([near_court, local]), c, d, here, {}, 10, {}, {})
	assert_eq(out[0], near_court, "a court line in the player's own region keeps its place")
	var only := Guidance._far_lines_last(PackedStringArray(["Meditate at the spot.", court]), c, d, here, {}, 10, {}, {})
	assert_eq(only[only.size() - 1], court, "the far line stays last")
