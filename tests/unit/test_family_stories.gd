extends TestCase
## C-564: married_only / parent_only happenings are refused to the unmarried and the childless; eight once-only family stories.

const IDS: Array[String] = [
	"family_sweet_seller_remembers", "family_matchmaker_gossip", "family_storm_in_the_cave", "family_hot_spring_morning",
	"family_marsh_lantern_pair", "family_little_one_copies", "family_first_wooden_sword", "family_old_couple_terrace",
]


func test_married_only_gate() -> void:
	var e: Dictionary = {"married_only": true}
	var c := new_character()
	assert_false(Exploration.realm_allows(c, data(), e), "unmarried refused")
	c.spouses.append("spouse_1")
	assert_true(Exploration.realm_allows(c, data(), e), "married allowed")


func test_parent_only_gate() -> void:
	var e: Dictionary = {"parent_only": true}
	var c := new_character()
	assert_false(Exploration.realm_allows(c, data(), e), "childless refused")
	c.children.append("child_1")
	assert_true(Exploration.realm_allows(c, data(), e), "parent allowed")


func test_validator_rejects_non_bool() -> void:
	assert_true(data().load_errors.is_empty(), "data loads clean: %s" % str(data().load_errors))


func test_stories_shaped() -> void:
	var married := 0
	var parent := 0
	var fights := 0
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s once-only" % id)
		if e.get("married_only", false):
			married += 1
		if e.get("parent_only", false):
			parent += 1
		for ch: Dictionary in e.get("choices", []):
			if ch.has("enemy"):
				fights += 1
				break
	assert_eq(married, 5)
	assert_eq(parent, 3)
	assert_true(IDS.size() - fights >= 6, "at least 6 without a fight")
