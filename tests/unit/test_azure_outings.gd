extends TestCase
## C-499: Azure Peak has its own newcomer outings, tagged azure_cliffs, and Qingshi never rolls them.

const IDS: Array[String] = ["azure_herb_boy_on_ledge", "azure_crane_feather_in_pine", "azure_hermit_chess_ford"]


func _ids_for(region_id: String) -> Array[String]:
	var c := CharacterData.new()
	var tags: Array = data().regions[region_id].get("encounter_tags", [])
	var out: Array[String] = []
	for entry: Dictionary in Exploration.eligible_encounters(c, data(), tags, {}, null, 1.0, "", region_id):
		out.append(String(entry["encounter"]["id"]))
	return out


func test_azure_outings_roll_in_azure_peak_for_a_mortal() -> void:
	var ids := _ids_for("azure_peak")
	for id: String in IDS:
		assert_true(ids.has(id), "%s can roll in azure_peak" % id)


func test_azure_outings_never_roll_in_qingshi() -> void:
	var ids := _ids_for("qingshi_village")
	for id: String in IDS:
		assert_false(ids.has(id), "%s must not roll in qingshi_village" % id)


func test_azure_outings_are_mild() -> void:
	for id: String in IDS:
		var e: Dictionary = data().encounters[id]
		assert_true(String(e.get("scene", "")) != "", "%s has a scene" % id)
		assert_true(e["choices"][0].has("check") and e["choices"][0].has("on_fail"), "%s has a check with on_fail" % id)
