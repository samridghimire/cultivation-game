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


## REVIEW: the happenings name the Blood Lotus by its senior, cells and contribution, so only its own disciples meet them;
## an Azure Cloud or Pavilion member at -30 alignment in the marsh does not.
func test_only_blood_lotus_disciples_meet_them() -> void:
	var d := data()
	var c := CharacterFactory.create("Marsh Walker", d, seeded_rng(5))
	c.realm_index = d.realm_index_of("qi_refining")
	for id: String in IDS:
		var e: Dictionary = d.encounters[id]
		assert_eq(String(e.get("sect", "")), "blood_lotus_sect", "%s names its sect" % id)
		c.sect = {}
		assert_false(Exploration.realm_allows(c, d, e), "%s: not for a rogue" % id)
		c.sect = {"id": "azure_cloud_sect"}
		assert_false(Exploration.realm_allows(c, d, e), "%s: not for another sect's disciple" % id)
		c.sect = {"id": "blood_lotus_sect"}
		assert_true(Exploration.realm_allows(c, d, e), "%s: a Blood Lotus disciple" % id)
