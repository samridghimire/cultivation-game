extends TestCase
## GFX-420: no two named NPCs share a walking sheet (with its folder recolour or own recolour), so no two share a face.


func _read(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func test_named_npcs_have_distinct_looks() -> void:
	var sprites: Dictionary = _read("res://data/sprites.json")
	var npcs: Variant = _read("res://data/npcs.json")
	var list: Array = npcs if npcs is Array else (npcs as Dictionary).get("npcs", [])
	var seen: Dictionary = {}
	for n: Variant in list:
		var id := String((n as Dictionary).get("id", ""))
		var entry: Variant = (sprites["sprites"] as Dictionary).get("npc_%s_down" % id)
		assert_true(entry is Dictionary, "%s has a down sprite" % id)
		if not (entry is Dictionary):
			continue
		var path := String(entry.get("path", ""))
		var folder := path.get_base_dir().get_file()
		var recolor: Variant = entry.get("recolor", (sprites["sheet_recolor"] as Dictionary).get(folder))
		var look := "%s|%s" % [path, str(recolor)]
		assert_true(not seen.has(look), "%s shares a look with %s" % [id, seen.get(look, "")])
		seen[look] = id
