extends TestCase
## SIM-284: hint day counts are the days the trip really takes (flying cultivators cover routes faster).


func _char(realm: String) -> CharacterData:
	var c := CharacterFactory.create("Walker", data(), seeded_rng(5))
	c.realm_index = data().realm_index_of(realm)
	return c


func test_mortal_sums_base_days() -> void:
	var c := _char("qi_refining")
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "azure_peak"), 10)


func test_foundation_sums_per_hop_flying_days() -> void:
	var c := _char("foundation_establishment")
	var want := Exploration.travel_days(c, data(), 3) + Exploration.travel_days(c, data(), 7)
	assert_true(want < 10, "flying is faster")
	assert_eq(Guidance.route_days(c, data(), "qingshi_village", "azure_peak"), want)
	assert_eq(want, ceili(3 * 0.67) + ceili(7 * 0.67))


func test_route_days_match_the_travel_menu() -> void:
	var c := _char("foundation_establishment")
	for r: Dictionary in Exploration.routes(c, data(), "qingshi_village"):
		if r["ok"]:
			assert_eq(Guidance.route_days(c, data(), "qingshi_village", String(r["to"])) <= int(r["days"]), true)
