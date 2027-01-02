extends TestCase
## C-606: Talisman Master and Array Master work for hire.

const TM := ["tm_granary_wards", "tm_sleepless_child", "tm_market_warehouse"]
const AM := ["am_rain_terrace", "am_wolf_boundary", "am_cracked_node"]


func _enabled(c: CharacterData, id: String) -> int:
	## 1 enabled, 0 greyed, -1 not shown.
	var deed: Dictionary = data().deeds[id]
	for o in Deeds.options(c, data(), String(deed["context"]), {}, 0):
		if String(o["deed"]["id"]) == id:
			return 0 if bool(o["disabled"]) else 1
	return -1


func test_deeds_exist_and_contexts_have_other_deeds() -> void:
	for id in TM + AM:
		assert_true(data().deeds.has(id), id)
		var ctx := String(data().deeds[id]["context"])
		var n := 0
		for dd in data().deeds.values():
			if String(dd["context"]) == ctx:
				n += 1
		assert_true(n > 1, "context %s has other deeds" % ctx)


func test_non_practitioner_sees_none() -> void:
	var c := new_character()
	for id in TM + AM:
		assert_eq(_enabled(c, id), -1, id)


func test_talisman_master_ranks() -> void:
	var c := new_character()
	c.professions["talisman_master"] = {"rank": 0, "xp": 0.0}
	assert_eq(_enabled(c, TM[0]), 1)
	assert_eq(_enabled(c, TM[1]), 1)
	assert_true(_enabled(c, TM[2]) != 1, "rank 1 deed not enabled at rank 0")
	for id in AM:
		assert_eq(_enabled(c, id), -1, id)


func test_array_master_ranks() -> void:
	var c := new_character()
	c.professions["array_master"] = {"rank": 0, "xp": 0.0}
	assert_eq(_enabled(c, AM[0]), 1)
	assert_eq(_enabled(c, AM[1]), 1)
	assert_true(_enabled(c, AM[2]) != 1, "rank 2 deed not enabled at rank 0")
	for id in TM:
		assert_eq(_enabled(c, id), -1, id)


## C-612: Alchemist and Blacksmith odd jobs.
const AL := ["al_fever_draught", "al_mule_liniment", "al_rat_bane", "al_steward_tonic"]
const BS := ["bs_plough_share", "bs_axe_edges", "bs_carrying_frames", "bs_gate_hinges"]


func test_al_bs_deeds_shape() -> void:
	var givers := {}
	for pair in [["alchemist", AL], ["blacksmith", BS]]:
		var ranks: Array = []
		for id in pair[1]:
			assert_true(data().deeds.has(id), id)
			var dd: Dictionary = data().deeds[id]
			var req: Dictionary = dd["requires"]["profession"]
			assert_eq(String(req["id"]), pair[0], id)
			var r := int(req["min_rank"])
			ranks.append(r)
			var stones := int(dd["effects"]["items"]["spirit_stone"])
			if r == 0:
				assert_true(stones >= 8 and stones <= 12, id + " pay")  # SIM-433: al_* r0 pay 8-9
			elif r == 1:
				# C-613: a job that asks for an item adds its price + ~30% to the base 18.
				var bonus: int = 0
				if dd["requires"].has("items"):
					bonus = {"al_rat_bane": 20, "bs_carrying_frames": 42}[id]
				assert_eq(stones, (13 if pair[0] == "alchemist" else 18) + bonus, id)  # SIM-433 base
			else:
				assert_true(stones == 25 or (pair[0] == "alchemist" and stones == 19), id)  # SIM-433
			assert_true(String(dd["result"]).length() <= 140, id + " result length")
			givers[dd["context"]] = int(givers.get(dd["context"], 0)) + 1
		ranks.sort()
		assert_eq(ranks, [0, 0, 1, 2])
	for g in givers:
		assert_true(int(givers[g]) <= 2, "giver %s" % g)


func test_alchemist_rank0_sees_two_jobs() -> void:
	var c := new_character()
	c.professions["alchemist"] = {"rank": 0, "xp": 0.0}
	assert_eq(_enabled(c, AL[0]), 1)
	assert_eq(_enabled(c, AL[1]), 1)
	assert_true(_enabled(c, AL[3]) != 1)
	for id in BS:
		assert_eq(_enabled(c, id), -1, id)
