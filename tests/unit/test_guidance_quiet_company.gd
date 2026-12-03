extends TestCase
## GUIDE-339: a player who only meditates for the season gets the best company line at rank 2.

const DAY := 40  # month 2, day 11: 40 days into spring


func _quiet() -> CharacterData:
	var c := new_character()
	c.last_meditated_day = DAY - 1
	c.season_start_stats = c.life_stats.duplicate()
	c.season_start_stats["fights_won"] = 0
	return c


func _card() -> PackedStringArray:
	return PackedStringArray(["Gather herbs here", "Reach Layer 3: meditate", "Invite Mo into the sect: you would train together", "Meditate beside Mo at the Hall: +10% qi for 7 days"])


func test_quiet_stretch_detected() -> void:
	var c := _quiet()
	assert_true(Guidance.quiet_meditating(c, DAY))
	assert_false(Guidance.quiet_meditating(c, 3), "too early in the season")
	c.last_meditated_day = DAY - 10
	assert_false(Guidance.quiet_meditating(c, DAY), "not meditating lately")
	c = _quiet()
	LifeStats.add(c, "fights_won")
	assert_false(Guidance.quiet_meditating(c, DAY), "fought this season")


func test_company_line_lifted_to_rank_two() -> void:
	var out := Guidance._lift_company_line(_card(), _quiet(), DAY)
	assert_eq(out[1], "Meditate beside Mo at the Hall: +10% qi for 7 days")
	assert_eq(out[0], "Gather herbs here")


func test_never_with_a_leader_line() -> void:
	var card := _card()
	card.insert(0, "Take the mission 'Patrol' at the hall")
	var out := Guidance._lift_company_line(card, _quiet(), DAY)
	assert_eq(out, card)


func test_not_when_active() -> void:
	var c := _quiet()
	LifeStats.add(c, "fights_won")
	assert_eq(Guidance._lift_company_line(_card(), c, DAY), _card())
