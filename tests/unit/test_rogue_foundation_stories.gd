extends TestCase
## C-563: six once-only rogue-only Foundation happenings at Qingshi, Misty Forest and Myriad Peaks Ridge, each with one rumour.

const REGION_OF: Dictionary = {
	"rogue_foundation_recruiter_knows_name": "qingshi_village",
	"rogue_foundation_old_debt_collector": "qingshi_village",
	"rogue_foundation_wandering_elder_test": "misty_forest",
	"rogue_foundation_hunters_circle": "misty_forest",
	"rogue_foundation_ridge_hermit_door": "myriad_peaks_ridge",
	"rogue_foundation_boar_king_toll": "myriad_peaks_ridge",
}
const TAGS_OF: Dictionary = {
	"qingshi_village": ["village"],
	"misty_forest": ["forest", "wild"],
	"myriad_peaks_ridge": ["mountain", "wild", "ruins"],
}


func _ids_for(c: CharacterData, region: String) -> Array:
	return Exploration.eligible_encounters(c, data(), TAGS_OF[region], {}, null, 1.0, "", region).map(func(e: Dictionary) -> String: return String(e["encounter"]["id"]))


func test_loaded_and_shaped() -> void:
	var fights := 0
	for id: String in REGION_OF:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(e.get("regions", []), [REGION_OF[id]], "%s regions" % id)
		assert_eq(String(e.get("min_realm", "")), "foundation_establishment", "%s min_realm" % id)
		assert_true(bool(e.get("rogue_only", false)), "%s rogue_only" % id)
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s once-only flag" % id)
		var fought := false
		for ch: Dictionary in e.get("choices", []):
			if ch.has("enemy"):
				fought = true
				assert_true(int(data().enemies[String(ch["enemy"])].get("stage", 0)) <= 1, "%s foe stage <= 1" % id)
			assert_true(String(ch.get("text", "")).length() <= 140, "%s choice text <= 140" % id)
		if fought:
			fights += 1
	assert_true(REGION_OF.size() - fights >= 4, "at least 4 stories without a fight")


func test_rolls_for_foundation_rogue_only() -> void:
	var f := new_character()
	f.realm_index = data().realm_index_of("foundation_establishment")
	var q := new_character()
	var seen: Dictionary = {}
	for region: String in TAGS_OF:
		for id: String in _ids_for(f, region):
			seen[id] = true
		for id: String in _ids_for(q, region):
			assert_false(id.begins_with("rogue_foundation_"), "%s never rolls at Qi Refining" % id)
	for id: String in REGION_OF:
		assert_true(seen.has(id), "%s rolls for a Foundation rogue" % id)


func test_each_has_one_rumour() -> void:
	for id: String in REGION_OF:
		var n := 0
		for r: Dictionary in data().rumors.values():
			if String(r.get("blocked_by_flag", "")) == "met_" + id:
				n += 1
				assert_eq(String(r.get("region", "")), REGION_OF[id])
				assert_true(String(r.get("text", "")).length() <= 140, "%s rumour <= 140" % id)
		assert_eq(n, 1, "%s has exactly one rumour" % id)
