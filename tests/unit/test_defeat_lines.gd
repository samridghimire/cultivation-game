extends TestCase
## C-455: every beast falls its own way (enemies.json `defeat_line`).

const REGIONS: Array[String] = ["qingshi_village", "misty_forest", "azure_peak", "withered_bone_marsh"]
const TAGS: Array[String] = ["village", "forest", "mountain", "marsh"]


func _collect(node: Variant, out: Dictionary) -> void:
	if node is Dictionary:
		var d: Dictionary = node
		if d.has("enemy") and d["enemy"] is String:
			out[String(d["enemy"])] = true
		for v: Variant in d.values():
			_collect(v, out)
	elif node is Array:
		for v: Variant in node:
			_collect(v, out)


func _met_enemies() -> Dictionary:
	var found := {}
	for region_id: String in REGIONS:
		_collect(data().regions[region_id].get("roamers", {}), found)
	for e: Dictionary in data().encounters.values():
		if data().realm_index_of(String(e.get("min_realm", "mortal"))) > data().realm_index_of("qi_refining"):
			continue
		for t: Variant in e.get("tags", []):
			if TAGS.has(String(t)):
				_collect(e.get("choices", []), found)
				_collect(e.get("enemy", ""), found)
				if e.get("enemy", "") is String and String(e.get("enemy", "")) != "":
					found[String(e["enemy"])] = true
				break
	return found


func test_hook_uses_defeat_line_or_falls_back() -> void:
	assert_eq(Combat.defeat_line({"defeat_line": "{foe} bolts."}, "The Fox"), "The Fox bolts.")
	assert_eq(Combat.defeat_line({}, "The Fox"), "The Fox collapses.")
	assert_eq(Combat.defeat_line({"defeat_line": ""}, "The Fox"), "The Fox collapses.")


func test_won_fight_ends_with_the_defeat_line() -> void:
	var enemy: Dictionary = data().enemies["wild_boar"].duplicate()
	enemy["hp"] = 1
	enemy.erase("defeat_lines")
	enemy["defeat_line"] = "{foe} crashes into the bracken."
	var c := CharacterData.new()
	c.realm_index = data().realm_index_of("qi_refining")
	var result := Combat.resolve(c, data(), enemy, seeded_rng(3))
	if bool(result["victory"]):
		assert_true(String(result["log"][result["log"].size() - 1]).ends_with("crashes into the bracken."), "uses the line")


func test_every_enemy_met_in_the_four_regions_has_its_own_line() -> void:
	var seen := {}
	var met := _met_enemies()
	for id: String in met:
		var e: Dictionary = data().enemies[id]
		if bool(e.get("spar", false)):
			continue
		var line: String = String(e.get("defeat_line", ""))
		assert_true(line != "", "%s has a defeat_line" % id)
		assert_true(line.length() <= 90, "%s line fits" % id)
		assert_false(seen.has(line), "%s line is not a duplicate" % id)
		seen[line] = true
	assert_true(seen.size() >= 20, "at least 20 foes written (%d)" % seen.size())


func test_defeat_lines_pick_is_a_stable_hash_of_day_and_foe() -> void:
	var enemy := {"id": "x", "defeat_lines": ["{foe} a.", "{foe} b.", "{foe} c."]}
	assert_eq(Combat.defeat_line(enemy, "The X", 5), Combat.defeat_line(enemy, "The X", 5), "stable")
	var seen := {}
	for day: int in range(60):
		var line := Combat.defeat_line(enemy, "The X", day)
		assert_true(line.begins_with("The X "), "foe substituted")
		seen[line] = true
	assert_eq(seen.size(), 3, "all variants reachable")
	assert_eq(Combat.defeat_line({"defeat_line": "{foe} z.", "defeat_lines": []}, "The X", 1), "The X z.", "empty list falls back")


func test_eight_early_foes_have_three_lines() -> void:
	for id: String in ["den_wolf", "wild_boar", "mist_wolf", "young_mist_wolf", "verdant_wolf", "hill_dog", "mist_fox", "mountain_bandit"]:
		var lines: Array = data().enemies[id].get("defeat_lines", [])
		assert_eq(lines.size(), 3, "%s has three lines" % id)
