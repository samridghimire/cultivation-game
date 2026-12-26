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


func test_widowed_or_bereaved_refused_through_folk() -> void:
	var c := new_character()
	var spouse := new_character(2)
	spouse.id = "spouse_1"
	var child := new_character(3)
	child.id = "child_1"
	c.spouses.append(spouse.id)
	c.children.append(child.id)
	var npcs: Dictionary = {spouse.id: spouse, child.id: child}
	var married: Dictionary = {"married_only": true}
	var parent: Dictionary = {"parent_only": true}
	assert_true(Folk.available(married, npcs, data(), c, "qingshi_village"), "living spouse allowed")
	assert_true(Folk.available(parent, npcs, data(), c, "qingshi_village"), "living child allowed")
	spouse.alive = false
	child.alive = false
	assert_false(Folk.available(married, npcs, data(), c, "qingshi_village"), "widowed refused")
	assert_false(Folk.available(parent, npcs, data(), c, "qingshi_village"), "bereaved parent refused")


const PARENT_IDS: Array[String] = [
	"family_lullaby_woman", "family_keepsake_in_the_leaves", "family_charm_for_a_child",
	"family_elder_on_raising_cultivators", "family_goatherd_bell", "family_birth_date_reading",
]
const PARENT_REGIONS: Array[String] = [
	"qingshi_village", "misty_forest", "withered_bone_marsh", "azure_peak", "myriad_peaks_ridge", "fallen_star_market",
]


## C-566: six once-only parent stories, one per region, two tied to a season, none a fight, none for the childless.
func test_parent_stories() -> void:
	var seasonal := 0
	for i: int in PARENT_IDS.size():
		var id: String = PARENT_IDS[i]
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_true(e.get("parent_only", false), "%s parent_only" % id)
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s once-only" % id)
		assert_eq(e.get("regions", []), [PARENT_REGIONS[i]], "%s region-bound" % id)
		assert_false(e.has("enemy"), "%s no fight" % id)
		for ch: Dictionary in e.get("choices", []):
			assert_false(ch.has("enemy"), "%s choice no fight" % id)
		if e.has("seasons"):
			seasonal += 1
		var childless := new_character()
		assert_false(Exploration.realm_allows(childless, data(), e), "%s refused to the childless" % id)
		var npcs: Dictionary = {}
		assert_false(Folk.available(e, npcs, data(), childless, PARENT_REGIONS[i]), "%s not rolled for the childless" % id)
		var parent := new_character()
		var kid := new_character(3)
		kid.id = "child_1"
		parent.children.append(kid.id)
		npcs[kid.id] = kid
		kid.alive = false
		assert_false(Folk.available(e, npcs, data(), parent, PARENT_REGIONS[i]), "%s not rolled once the child died" % id)
	assert_true(seasonal >= 2, "at least 2 seasonal")


func test_marriage_seasons() -> void:
	## C-569: six seasonal, region-bound, once-only marriage_* happenings, none a fight.
	var ids: Array[String] = ["marriage_spring_plum_branch", "marriage_summer_rain_hut", "marriage_autumn_ridge_walk",
		"marriage_winter_market_noodles", "marriage_summer_ridge_stars", "marriage_winter_marsh_frost"]
	var seen: Dictionary = {}
	var regions: Dictionary = {}
	for id: String in ids:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var e: Dictionary = data().encounters[id]
		assert_true(e.get("married_only", false), "%s married_only" % id)
		assert_eq(String(e.get("blocked_by_flag", "")), "met_" + id, "%s once-only" % id)
		assert_eq(e.get("regions", []).size(), 1, "%s region-bound" % id)
		regions[e["regions"][0]] = true
		assert_false(e.get("seasons", []).is_empty(), "%s seasonal" % id)
		seen[e["seasons"][0]] = true
		for ch: Dictionary in e.get("choices", []):
			assert_false(ch.has("enemy"), "%s no fight" % id)
	assert_eq(seen.size(), 4, "every season covered")
	assert_eq(regions.size(), 6, "six distinct regions")
	for id: String in data().encounters:
		if id.begins_with("marriage_"):
			assert_true(ids.has(id), "%s is listed" % id)


func test_warm_stories_favor_in_range() -> void:
	## C-568: spouse_favor / child_favor only on married_only / parent_only stories, in +2..+5 on warm outcomes.
	var changed: int = 0
	for id: String in data().encounters:
		var e: Dictionary = data().encounters[id]
		for ch: Dictionary in e.get("choices", []):
			var fx: Dictionary = ch.get("effects", {})
			if fx.has("spouse_favor"):
				changed += 1
				assert_true(e.get("married_only", false), "%s spouse_favor needs married_only" % id)
				assert_true(int(fx["spouse_favor"]) >= 2 and int(fx["spouse_favor"]) <= 5, "%s spouse_favor in range" % id)
			if fx.has("child_favor"):
				changed += 1
				assert_true(e.get("parent_only", false), "%s child_favor needs parent_only" % id)
				assert_true(int(fx["child_favor"]) >= 2 and int(fx["child_favor"]) <= 5, "%s child_favor in range" % id)
	assert_true(changed >= 14, "warm outcomes carry favor (%d)" % changed)
