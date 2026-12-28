extends TestCase
## C-592: three once-only Blood Lotus first-season happenings in the Bone Marsh, sect-only and demonic-gated.

const IDS: Array = ["bloodlotus_first_leech_pool", "bloodlotus_first_cell_whisper", "bloodlotus_first_shared_hunt"]


func test_shaped_sect_only_and_demonic_gated() -> void:
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(e.get("regions", []), ["withered_bone_marsh"], "%s region" % id)
		assert_true(bool(e.get("sect_only", false)), "%s sect_only" % id)
		assert_true(int(e.get("max_alignment", 0)) <= -30, "%s demonic-gated" % id)
		assert_eq(String(e.get("min_realm", "")), "qi_refining", "%s min_realm" % id)
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s once-only flag" % id)
		for ch: Dictionary in e.get("choices", []):
			assert_true(String(ch.get("effects", {}).get("set_flag", "")) == "met_" + id or ch.has("on_fail"), "%s choice sets flag" % id)
