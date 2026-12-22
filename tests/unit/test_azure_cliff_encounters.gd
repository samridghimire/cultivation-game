extends TestCase
## QA-298: C-536's eight azure_cliffs encounters can roll in Azure Peak at their realm, never in Qingshi,
## and each one resolves (plain story, or every choice) without error.

const MORTAL_IDS: Array[String] = ["azure_cloud_sea_dawn", "azure_lost_disciple_sword", "azure_crane_nest_ledge", "azure_sheer_face_herb", "azure_wind_lecture"]
const FOUNDATION_IDS: Array[String] = ["azure_old_stair_sweeper", "azure_rockfall_on_stair", "azure_hermit_chess_game"]


func _char(realm_id: String) -> CharacterData:
	var c := CharacterData.new()
	c.realm_index = data().realm_index_of(realm_id)
	return c


func _ids(c: CharacterData, region_id: String) -> Array[String]:
	var tags: Array = data().regions[region_id].get("encounter_tags", [])
	var out: Array[String] = []
	for entry: Dictionary in Exploration.eligible_encounters(c, data(), tags, {}, null, 1.0, "", region_id):
		out.append(String(entry["encounter"]["id"]))
	return out


func test_each_cliff_encounter_rolls_at_its_realm_only_in_azure_peak() -> void:
	var low := _char("mortal")
	var high := _char("foundation_establishment")
	var in_azure_low := _ids(low, "azure_peak")
	var in_azure_high := _ids(high, "azure_peak")
	var in_qingshi := _ids(low, "qingshi_village") + _ids(high, "qingshi_village")
	for id: String in MORTAL_IDS:
		assert_true(in_azure_low.has(id), "%s rolls for a mortal in azure_peak" % id)
		assert_false(in_azure_high.has(id), "%s is over by Foundation" % id)
	for id: String in FOUNDATION_IDS:
		assert_true(in_azure_high.has(id), "%s rolls for Foundation in azure_peak" % id)
		assert_false(in_azure_low.has(id), "%s waits for Foundation" % id)
	for id: String in MORTAL_IDS + FOUNDATION_IDS:
		assert_false(in_qingshi.has(id), "%s never rolls in qingshi_village" % id)


func test_each_cliff_encounter_resolves() -> void:
	for id: String in MORTAL_IDS + FOUNDATION_IDS:
		var e: Dictionary = data().encounters[id]
		var realm := "mortal" if MORTAL_IDS.has(id) else "foundation_establishment"
		if e.has("choices"):
			for i in range(e["choices"].size()):
				var c := _char(realm)
				var flags := {}
				var r := Exploration.resolve_choice(c, data(), e, i, flags, "azure_peak", seeded_rng(7 + i), 10)
				assert_true(bool(r["ok"]), "%s choice %d resolves" % [id, i])
				assert_true(String(r["text"]) != "", "%s choice %d tells its outcome" % [id, i])
				assert_false(flags.is_empty(), "%s choice %d applied its effects (sets its flag)" % [id, i])
		else:
			var r2 := Exploration.resolve(_char(realm), data(), e, {}, "azure_peak")
			assert_true(bool(r2["ok"]), "%s resolves" % id)
