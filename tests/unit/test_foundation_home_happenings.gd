extends TestCase
## C-599: three once-only Foundation happenings at Qingshi (protection, the new well, a childhood friend).

const IDS: Array = ["village_fh_family_begs_protection", "village_fh_headman_blesses_field", "village_fh_childhood_friend_returns"]


func _ids_for(c: CharacterData) -> Array:
	return Exploration.eligible_encounters(c, data(), ["village"], {}, null, 1.0, "", "qingshi_village").map(func(e: Dictionary) -> String: return String(e["encounter"]["id"]))


func test_shaped() -> void:
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(e.get("regions", []), ["qingshi_village"])
		assert_eq(String(e.get("min_realm", "")), "foundation_establishment")
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id)
		assert_true((e["choices"] as Array).size() >= 2 and (e["choices"] as Array).size() <= 3)


func test_foundation_meets_all_qi_refining_none() -> void:
	var f := new_character()
	f.realm_index = data().realm_index_of("foundation_establishment")
	var seen := _ids_for(f)
	var q := new_character()
	var qi_seen := _ids_for(q)
	for id: String in IDS:
		assert_true(seen.has(id), "%s rolls for Foundation" % id)
		assert_false(qi_seen.has(id), "%s never rolls at Qi Refining" % id)
