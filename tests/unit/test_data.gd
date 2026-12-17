extends TestCase
## Data files load and all cross-references are valid.


func test_data_loads_without_errors() -> void:
	assert_eq(data().load_errors.size(), 0, ", ".join(data().load_errors))


func test_animal_enemies_are_tagged_beast() -> void:
	for enemy: Dictionary in data().enemies.values():
		var label: String = (String(enemy["id"]) + " " + String(enemy.get("name", ""))).to_lower()
		for animal in ["wolf", "boar", "ape", "serpent", "tiger", "bear"]:
			if label.contains(animal):
				assert_true("beast" in enemy.get("tags", []), "%s should be tagged beast" % enemy["id"])
				break


func test_every_realm_has_a_short_description() -> void:
	for realm in data().realms:
		assert_true(realm.description != "", "%s needs a description" % realm.id)
		assert_true(realm.description.length() < 220, "%s description too long" % realm.id)


func test_realms_start_at_mortal_then_qi_refining() -> void:
	assert_eq(data().realms[0].id, "mortal")
	assert_eq(data().realms[1].id, "qi_refining")


func test_every_realm_has_stages_and_lifespan() -> void:
	for realm in data().realms:
		assert_gt(realm.stage_count(), 0, realm.id)
		assert_gt(realm.lifespan_years, 0, realm.id)
		assert_gt(realm.base_qi_per_day, 0.0, realm.id)


func test_lifespans_increase_with_realm() -> void:
	var realms := data().realms
	for i in range(1, realms.size()):
		assert_gt(realms[i].lifespan_years, realms[i - 1].lifespan_years, realms[i].id)


## F-005b/F-005d balance rule: each breakthrough must add more lifespan than a 1.0x
## cultivator needs to reach the next one (owner: lifespan is the pacing pressure, so
## a 1.0x cultivator has 0.5x the margin from Foundation up, a sim cultivator ~3x faster; Qi Refining keeps the old 10x).
func test_lifespan_gain_outpaces_realm_time() -> void:
	var realms := data().realms
	for i in range(1, realms.size() - 1):
		var gain: int = realms[i + 1].lifespan_years - realms[i].lifespan_years
		var years := Cultivation.expected_realm_years(data(), i)
		# SIM-177: from Nascent Soul up a 1.0x cultivator at density 1 is ~5x slower than the sim's real player (a realm takes 20-30% of its lifespan there), so only 0.15x is required.
		var margin := 10.0 if i < 2 else (0.5 if i < 4 else 0.15)
		assert_gt(float(gain), margin * years, "%s: +%d years vs %.1f expected" % [realms[i].id, gain, years])


func test_required_professions_exist() -> void:
	for prof_id in ["alchemist", "blacksmith", "talisman_master", "array_master", "doctor"]:
		assert_true(data().professions.has(prof_id), prof_id)


func test_sects_cover_each_path() -> void:
	var tags := {}
	for sect: SectDef in data().sects.values():
		tags[sect.alignment_tag] = true
	for tag in ["righteous", "demonic", "neutral"]:
		assert_true(tags.has(tag), "no %s sect" % tag)


func test_scroll_for_recipe_matches_a_scan_of_the_items() -> void:
	assert_true(data().recipes.size() > 0)
	for recipe_id: String in data().recipes:
		var expected := ""
		for item_id: String in data().items:
			if String(data().items[item_id].get("effects", {}).get("learn_recipe", "")) == recipe_id:
				expected = item_id
				break
		assert_eq(data().scroll_for_recipe(recipe_id), expected, recipe_id)
	assert_eq(data().scroll_for_recipe("no_such_recipe"), "")
