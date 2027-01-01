extends TestCase
## C-607: Beast Tamer odd jobs.

const BT := ["bt_stubborn_ox", "bt_raiding_fox", "bt_reed_herons", "bt_spirit_mules"]


func _enabled(c: CharacterData, id: String) -> int:
	## 1 enabled, 0 greyed, -1 not shown.
	var deed: Dictionary = data().deeds[id]
	for o in Deeds.options(c, data(), String(deed["context"]), {}, 0):
		if String(o["deed"]["id"]) == id:
			return 0 if bool(o["disabled"]) else 1
	return -1


func test_deeds_exist_and_contexts_have_other_deeds() -> void:
	for id in BT:
		assert_true(data().deeds.has(id), id)
		var ctx := String(data().deeds[id]["context"])
		var n := 0
		for dd in data().deeds.values():
			if String(dd["context"]) == ctx:
				n += 1
		assert_true(n > 1, "context %s has other deeds" % ctx)


func test_non_practitioner_sees_none() -> void:
	var c := new_character()
	for id in BT:
		assert_eq(_enabled(c, id), -1, id)


func test_beast_tamer_ranks() -> void:
	var c := new_character()
	c.professions["beast_tamer"] = {"rank": 0, "xp": 0.0}
	assert_eq(_enabled(c, BT[0]), 1)
	assert_eq(_enabled(c, BT[1]), 1)
	assert_true(_enabled(c, BT[2]) != 1, "rank 1 deed not enabled at rank 0")
	assert_true(_enabled(c, BT[3]) != 1, "rank 2 deed not enabled at rank 0")
