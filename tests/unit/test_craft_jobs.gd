extends TestCase
## SIM-426: Deeds.craft_jobs lists the craft work hanging on deed givers across the world.


func _start(profs: Array) -> CharacterData:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Healer", gs.data, seeded_rng())
	for p: String in profs:
		c.professions[p] = {"rank": 0, "xp": 0}
	gs.start_session(c)
	return c


func _end() -> void:
	((Engine.get_main_loop() as SceneTree).root.get_node("GameState")).end_session()


func _gd() -> GameData:
	return ((Engine.get_main_loop() as SceneTree).root.get_node("GameState")).data


func test_rank0_doctor_gets_ready_rows_without_rank2() -> void:
	var c := _start(["doctor"])
	var rows := Deeds.craft_jobs(c, _gd(), {}, 0)
	assert_true(rows.size() > 0)
	for r: Dictionary in rows:
		assert_eq(String(r["profession"]), "doctor")
		assert_true(bool(r["ready"]), String(r["deed_id"]))
		assert_true(String(r["giver"]) != "" and String(r["region"]) != "")
		assert_true(String(r["deed_id"]) != "hc_market_fume", "rank-2 deed is left out")
	_end()


func test_performed_row_is_on_cooldown() -> void:
	var c := _start(["doctor"])
	var first := Deeds.craft_jobs(c, _gd(), {}, 0)[0]
	var deed: Dictionary = _gd().deeds[String(first["deed_id"])]
	c.deed_days[String(first["deed_id"])] = 0
	for r: Dictionary in Deeds.craft_jobs(c, _gd(), {}, 0):
		if String(r["deed_id"]) == String(first["deed_id"]):
			assert_false(bool(r["ready"]))
			assert_eq(int(r["days_left"]), int(deed["cooldown_days"]))
			assert_true(String(r["reason"]) != "")
	var rows := Deeds.craft_jobs(c, _gd(), {}, 0)
	assert_false(bool(rows[rows.size() - 1]["ready"]), "not-ready rows sort last")
	_end()


func test_no_craft_no_rows_and_two_crafts_both() -> void:
	var c := _start(["alchemist"])
	var n := 0
	for r: Dictionary in Deeds.craft_jobs(c, _gd(), {}, 0):
		n += 1
	assert_eq(n, 0, "an Alchemist has no job deeds")
	c.professions["doctor"] = {"rank": 0, "xp": 0}
	c.professions["talisman_master"] = {"rank": 0, "xp": 0}
	var seen: Dictionary = {}
	for r: Dictionary in Deeds.craft_jobs(c, _gd(), {}, 0):
		seen[String(r["profession"])] = true
	assert_true(seen.has("doctor") and seen.has("talisman_master"))
	_end()


func test_ready_in_matches_rows() -> void:
	var c := _start(["doctor"])
	var rows := Deeds.craft_jobs(c, _gd(), {}, 0)
	var rid := String(rows[0]["region_id"])
	var want := 0
	for r: Dictionary in rows:
		if bool(r["ready"]) and String(r["region_id"]) == rid:
			want += 1
	assert_eq(Deeds.craft_jobs_ready_in(c, _gd(), {}, 0, rid), want)
	assert_true(want > 0)
	_end()
