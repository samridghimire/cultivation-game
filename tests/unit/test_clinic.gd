extends TestCase
## The clinic place: treat patients, treat your own injuries, pay the doctor.


func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")


func _clinic() -> Node:
	return load("res://src/world/interactables/clinic.gd").new()


func _find(options: Array[Dictionary], prefix: String) -> Dictionary:
	for option in options:
		if option["label"].begins_with(prefix):
			return option
	return {}


func test_clinic_is_a_valid_place_type_in_regions() -> void:
	assert_true(data().load_errors.is_empty())
	var found := 0
	for region: Dictionary in data().regions.values():
		for place: Dictionary in region.get("places", []):
			if place["type"] == "clinic":
				found += 1
	assert_true(found >= 2)


func test_azure_peak_has_a_clinic() -> void:
	var found := false
	for place: Dictionary in data().regions["azure_peak"].get("places", []):
		if place["type"] == "clinic":
			found = true
	assert_true(found)


func test_healthy_player_can_only_treat_patients() -> void:
	var gs := _gs()
	var c := new_character()
	c.injuries = {}
	gs.start_session(c)
	var clinic := _clinic()
	var options: Array[Dictionary] = clinic.get_options()
	assert_eq(options.size(), 1)
	var before: int = gs.player.age_days
	options[0]["action"].call()
	assert_eq(gs.player.age_days, before + Calendar.DAYS_PER_MONTH)
	assert_true(gs.player.professions.has(Medicine.DOCTOR))
	clinic.free()


func test_injured_player_can_treat_self_or_pay() -> void:
	var gs := _gs()
	var c := new_character()
	c.injuries = {"broken_bones": 60}
	c.inventory = {}
	gs.start_session(c)
	var clinic := _clinic()
	var options: Array[Dictionary] = clinic.get_options()
	var pay := _find(options, "Pay the doctor to heal your Broken Bones")
	assert_false(pay.is_empty())
	assert_true(pay["disabled"])
	assert_false(_find(options, "Treat your Broken Bones").is_empty())
	gs.player.add_item("spirit_stone", 100)
	pay = _find(clinic.get_options(), "Pay the doctor")
	assert_false(pay["disabled"])
	pay["action"].call()
	assert_false(gs.player.injuries.has("broken_bones"))
	assert_eq(gs.player.item_count("spirit_stone"), 100 - 20)
	assert_eq(clinic.get_options().size(), 1)
	clinic.free()


func test_pay_label_says_what_treatment_saves() -> void:
	var gs := _gs()
	var c := new_character()
	c.injuries = {"internal_injury": 40}
	gs.start_session(c)
	gs.player.add_item("spirit_stone", 100)
	var clinic := _clinic()
	var saved := Injuries.qi_days_lost_for(gs.player, gs.data, "internal_injury")
	assert_true(saved >= 3)
	var pay := _find(clinic.get_options(), "Pay the doctor to heal your Internal Injury")
	assert_true(String(pay["label"]).contains("saves about %s of cultivation" % Calendar.format_duration(saved)))
	assert_true(String(pay["label"]).length() < 100)
	clinic.free()


## C-468 (review): a clinic with a keeper names them as the one paid, ahead of the cost, not after "(you have N)".
func test_pay_label_names_the_keeper() -> void:
	var gs := _gs()
	var c := new_character()
	c.injuries = {"internal_injury": 40}
	c.inventory = {}
	gs.start_session(c)
	var clinic := _clinic()
	clinic.keeper = "Physician Yu Ming"
	var pay := _find(clinic.get_options(), "Pay Physician Yu Ming to heal your Internal Injury (")
	assert_false(pay.is_empty())
	assert_true(String(pay["label"]).ends_with("(you have 0)"))
	clinic.free()
