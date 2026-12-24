extends TestCase
## C-559: a happening that names a region (its name or short_name) is limited to it by `regions` or `road_regions`.


func _strings(o: Variant, out: Array) -> void:
	if o is String:
		out.append(o)
	elif o is Dictionary:
		for k: Variant in o:
			if k == "id" or k == "tags" or k == "scene":
				continue
			_strings(o[k], out)
	elif o is Array:
		for v: Variant in o:
			_strings(v, out)


func test_open_happenings_name_no_region() -> void:
	var names: Array[String] = []
	for rid: String in data().regions:
		var r: Dictionary = data().regions[rid]
		var n: String = String(r.get("name", ""))
		var sn: String = String(r.get("short_name", ""))
		if n != "":
			names.append(n)
		if sn != "":
			names.append(sn)
	assert_true(names.size() >= 6, "found region names")
	for id: String in data().encounters:
		var e: Dictionary = data().encounters[id]
		if not e.get("regions", []).is_empty() or not e.get("road_regions", []).is_empty():
			continue
		var strs: Array = []
		_strings(e, strs)
		for s: String in strs:
			for n: String in names:
				assert_false(s.contains(n), "%s is open to every region but names '%s'" % [id, n])
