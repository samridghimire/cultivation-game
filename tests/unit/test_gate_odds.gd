extends TestCase
## SECT-069: the sim's gate-odds probe fires on the day both rank gates are met, not before, and restores trial_losses.


func test_probe_fires_only_when_both_gates_are_met() -> void:
	var d: GameData = data()
	var c := new_character()
	assert_true(GateOdds.probe(c, d).is_empty(), "a rogue has no gates")
	c.alignment = -300
	Sects.join(c, d, "blood_lotus_sect")
	c.sect["rank"] = 1
	Sects.add_contribution(c, d, 100000)
	assert_true(GateOdds.probe(c, d).is_empty(), "contribution without the realm")
	c.realm_index = d.realm_index_of("foundation_establishment")
	var pr := GateOdds.probe(c, d)
	assert_false(pr.is_empty(), "both gates met")
	assert_eq(int(pr["rank"]), 2)
	assert_eq((pr["after"] as Array).size(), 3)
	assert_true(int(pr["after"][2]) >= int(pr["odds"]), "lost tries never lower the odds")
	assert_eq(int(c.sect.get("trial_losses", 0)), 0, "trial_losses restored")
	c.sect["trial_losses"] = 2
	assert_eq(int(GateOdds.probe(c, d)["losses"]), 2)
	assert_eq(int(c.sect["trial_losses"]), 2)
