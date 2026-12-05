## LIFE-002: techniques that lengthen life (the `lifespan_years` bonus).
extends TestCase


func _roots_off(c: CharacterData) -> void:
	c.spiritual_roots = {}


func test_body_art_adds_a_year_per_level() -> void:
	var c := new_character()
	_roots_off(c)
	var base := Cultivation.lifespan_years(c, data())
	assert_eq(Cultivation.arts_lifespan_years(c, data()), 0)
	c.techniques["stone_skin"] = {"level": 3, "xp": 0.0}
	assert_eq(Cultivation.lifespan_years(c, data()), base + 3)
	assert_eq(Cultivation.arts_lifespan_years(c, data()), 3)


func test_nothing_without_an_art() -> void:
	var c := new_character()
	assert_eq(Cultivation.arts_lifespan_years(c, data()), 0)
	assert_eq(Cultivation.years_left(c, data()), Cultivation.lifespan_years(c, data()) - c.age_years())


func test_evergreen_pine_only_counts_as_main_method() -> void:
	var c := new_character()
	_roots_off(c)
	c.realm_index = 2
	c.techniques["evergreen_pine_breathing"] = {"level": 2, "xp": 0.0}
	c.main_method = "evergreen_pine_breathing"
	assert_eq(Cultivation.arts_lifespan_years(c, data()), 6)
	c.main_method = "common_qi_gathering"
	assert_eq(Cultivation.arts_lifespan_years(c, data()), 0)


func test_validation_rejects_sixty() -> void:
	var d := GameData.load_from_dir()
	d.techniques["stone_skin"].bonuses["lifespan_years"] = 60.0
	d.load_errors.clear()
	d._validate()
	assert_true(d.load_errors.size() > 0)


func test_all_arts_stay_small_against_the_realm_cap() -> void:
	for def: TechniqueDef in data().techniques.values():
		var per_level: float = def.bonuses.get("lifespan_years", 0.0)
		if per_level <= 0.0 or def.min_realm == "mortal":
			continue
		var cap: int = data().realms[data().realm_index_of(def.min_realm)].lifespan_years
		assert_true(per_level * def.max_level < cap * 0.1, def.id)
