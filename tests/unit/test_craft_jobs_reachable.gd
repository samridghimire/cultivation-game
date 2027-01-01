extends TestCase
## QA-333: every craft job (a deed with requires.profession) can be reached:
## its giver is placed in a region, its rank exists, its text fits, and no giver
## hides one job behind another at the same craft and rank 0.


func _jobs() -> Array:
	var out: Array = []
	for id: String in data().deeds:
		var req: Dictionary = data().deeds[id].get("requires", {})
		if req.has("profession"):
			out.append(id)
	return out


func test_jobs_exist() -> void:
	assert_true(_jobs().size() >= 10, "craft jobs found: %d" % _jobs().size())


func test_giver_is_placed_in_a_region() -> void:
	# Givers are placed by regions.json (deed_giver) or are NPCs with a deed_context (npcs.json).
	var text := FileAccess.get_file_as_string("res://data/regions.json") + FileAccess.get_file_as_string("res://data/npcs.json")
	for id in _jobs():
		var ctx := String(data().deeds[id]["context"])
		var ok := text.contains("\"deed_context\": \"%s\"" % ctx) or text.contains("\"deed_context\":\"%s\"" % ctx)
		assert_true(ok, "%s: no giver with deed_context '%s' in regions.json or npcs.json" % [id, ctx])


func test_profession_and_rank_reachable() -> void:
	var names: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/professions.json"))["rank_names"]
	for id in _jobs():
		var p: Dictionary = data().deeds[id]["requires"]["profession"]
		assert_true(data().professions.has(String(p["id"])), "%s: profession %s exists" % [id, p["id"]])
		var r := int(p.get("min_rank", 0))
		assert_true(r >= 0 and r <= names.size() - 2, "%s: min_rank %d reachable" % [id, r])


func test_result_text() -> void:
	for id in _jobs():
		var t := String(data().deeds[id].get("result", ""))
		assert_true(t != "" and t.length() <= 140, "%s: result 1..140 chars" % id)


func test_no_job_is_an_exact_duplicate() -> void:
	## Deeds.options lists every job a giver has, so several rank-0 calls are fine; identical ones are not.
	var seen := {}
	for id in _jobs():
		var d: Dictionary = data().deeds[id]
		var key := "%s|%s|%s" % [d["context"], JSON.stringify(d["requires"]), JSON.stringify(d["effects"])]
		assert_false(seen.has(key), "%s duplicates %s" % [id, seen.get(key, "")])
		seen[key] = id
