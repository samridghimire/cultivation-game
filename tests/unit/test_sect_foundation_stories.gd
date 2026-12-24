extends TestCase
## C-562: eight once-only Foundation happenings at Withered Bone Marsh and Fallen Star Market, each with one rumour that falls quiet once it is met.

const IDS: Array[String] = [
	"marsh_foundation_bone_lamp_rite",
	"marsh_foundation_broken_oath",
	"marsh_foundation_drowned_ledger",
	"marsh_foundation_husk_tide",
	"market_foundation_sealed_vault",
	"market_foundation_old_ledger_error",
	"market_foundation_sealed_cargo",
	"market_foundation_collector_bounty",
]


func _region_of(id: String) -> String:
	return "withered_bone_marsh" if id.begins_with("marsh_") else "fallen_star_market"


func _ids_for(c: CharacterData, tags: Array, region: String) -> Array:
	return Exploration.eligible_encounters(c, data(), tags, {}, null, 1.0, "", region).map(func(e: Dictionary) -> String: return String(e["encounter"]["id"]))


func test_loaded_and_shaped() -> void:
	var fights := 0
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(e.get("regions", []), [_region_of(id)], "%s regions" % id)
		assert_eq(String(e.get("min_realm", "")), "foundation_establishment", "%s min_realm" % id)
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s once-only flag" % id)
		var fought := false
		for ch: Dictionary in e.get("choices", []):
			if ch.has("enemy"):
				fought = true
				var foe: Dictionary = data().enemies[String(ch["enemy"])]
				assert_true(int(foe.get("stage", 0)) <= 1, "%s foe stage <= 1" % id)
			assert_true(String(ch.get("text", "")).length() <= 140, "%s choice text <= 140" % id)
		if fought:
			fights += 1
	assert_true(IDS.size() - fights >= 5, "at least 5 stories without a fight")


func test_rolls_for_foundation_not_qi_refining() -> void:
	var f := new_character()
	f.realm_index = data().realm_index_of("foundation_establishment")
	var q := new_character()
	var seen: Dictionary = {}
	for region: String in ["withered_bone_marsh", "fallen_star_market"]:
		for tags: Array in [["marsh", "wild"], ["city"], ["marsh", "wild", "ruins"]]:
			for id: String in _ids_for(f, tags, region):
				seen[id] = true
			for id: String in _ids_for(q, tags, region):
				assert_false(id.contains("_foundation_"), "%s never rolls at Qi Refining" % id)
	for id: String in IDS:
		assert_true(seen.has(id), "%s rolls for a Foundation cultivator in its region" % id)


func test_each_has_one_rumour() -> void:
	for id: String in IDS:
		var n := 0
		for r: Dictionary in data().rumors.values():
			if String(r.get("blocked_by_flag", "")) == "met_" + id:
				n += 1
				assert_eq(String(r.get("region", "")), _region_of(id))
				assert_true(String(r.get("text", "")).length() <= 140, "%s rumour <= 140" % id)
		assert_eq(n, 1, "%s has exactly one rumour" % id)
