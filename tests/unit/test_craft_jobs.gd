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


func test_alchemist_rows_and_two_crafts_both() -> void:
	var c := _start(["alchemist"])
	var n := 0
	for r: Dictionary in Deeds.craft_jobs(c, _gd(), {}, 0):
		n += 1
	assert_eq(n, 2, "a rank-0 Alchemist sees its two rank-0 jobs (C-612)")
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


func test_requires_items_gates_consumes_and_validates() -> void:  # SIM-428
	var c := _start(["doctor"])
	var gd := _gd()
	var deed_id := String(Deeds.craft_jobs(c, gd, {}, 0)[0]["deed_id"])
	var deed: Dictionary = gd.deeds[deed_id]
	var had_req: bool = deed.has("requires")
	var old_req: Dictionary = (deed["requires"] as Dictionary).duplicate(true) if had_req else {}
	var req: Dictionary = deed.get("requires", {})
	req["items"] = {"bone_setting_salve": 1}
	deed["requires"] = req
	assert_eq(Deeds.check(c, gd, deed, {}, 0), "Bring 1 Bone-Setting Salve (have 0).")
	var row: Dictionary = {}
	for r: Dictionary in Deeds.craft_jobs(c, gd, {}, 0):
		if String(r["deed_id"]) == deed_id:
			row = r
			break
	assert_eq(String(row["needs"]), "Bring 1 Bone-Setting Salve (have 0).")
	assert_false(bool(row["ready"]))
	assert_false(bool(Deeds.perform(c, gd, deed_id, {}, 0)["ok"]))
	c.add_item("bone_setting_salve", 1)
	assert_eq(Deeds.check(c, gd, deed, {}, 0), "")
	for r: Dictionary in Deeds.craft_jobs(c, gd, {}, 0):
		if String(r["deed_id"]) == deed_id:
			assert_true(bool(r["ready"]))
			assert_eq(String(r["needs"]), "")
	assert_true(bool(Deeds.perform(c, gd, deed_id, {}, 0)["ok"]))
	assert_eq(c.item_count("bone_setting_salve"), 0)
	req["items"] = {"nope_item": 1}
	assert_true(Deeds.validate(gd).size() > 0)
	req["items"] = {"bone_setting_salve": 0}
	assert_true(Deeds.validate(gd).size() > 0)
	if had_req:
		deed["requires"] = old_req
	else:
		deed.erase("requires")
	assert_eq(Deeds.validate(gd).size(), 0)
	_end()


## SIM-431: the 3rd finished job for one giver pays +20%, counts only on success, and saves.
func test_regular_client_bonus_and_save() -> void:
	var c := _start(["alchemist", "doctor", "blacksmith", "talisman_master", "array_master"])
	var gd := _gd()
	var deed := {}
	for id: String in gd.deeds:
		var d: Dictionary = gd.deeds[id]
		if Deeds.craft_client_context(d) != "" and not d.get("requires", {}).has("items") \
				and int(d.get("requires", {}).get("profession", {}).get("min_rank", 0)) == 0 \
				and int((d.get("effects", {}).get("items", {}) as Dictionary).get("spirit_stone", 0)) >= 5:
			deed = d
			break
	assert_false(deed.is_empty())
	var ctx := String(deed["context"])
	var base := int(deed["effects"]["items"]["spirit_stone"])
	var bonus := maxi(1, roundi(base * 0.2))
	assert_false(Deeds.perform(c, gd, "no_such_deed", {}, 0)["ok"])
	assert_eq(int(c.craft_clients.get(ctx, 0)), 0, "a failed perform counts nothing")
	var day := 0
	var before := c.item_count("spirit_stone")
	for i in 2:
		assert_true(Deeds.perform(c, gd, String(deed["id"]), {}, day)["ok"])
		day += int(deed.get("cooldown_days", 0)) + 1
	assert_eq(c.item_count("spirit_stone") - before, base * 2)
	before = c.item_count("spirit_stone")
	var r := Deeds.perform(c, gd, String(deed["id"]), {}, day)
	assert_true(r["ok"])
	assert_eq(c.item_count("spirit_stone") - before, base + bonus)
	assert_true(", ".join(r["notes"]).contains("a regular client: +%d stones" % bonus))
	assert_eq(int(c.craft_clients[ctx]), 3)
	var back := CharacterData.from_dict(c.to_dict())
	assert_eq(int(back.craft_clients[ctx]), 3)
	var d2 := c.to_dict()
	d2.erase("craft_clients")
	assert_true(CharacterData.from_dict(d2).craft_clients.is_empty())
	var regular := false
	day += int(deed.get("cooldown_days", 0)) + 1
	for row: Dictionary in Deeds.craft_jobs(c, gd, {}, day):
		if String(row["deed_id"]) == String(deed["id"]):
			regular = bool(row["regular"])
	assert_true(regular)
	_end()


## SIM-436: from_region adds days_away and puts work near the player first.
func test_from_region_orders_by_distance() -> void:
	var c := _start(["doctor"])
	var gd := _gd()
	var plain := Deeds.craft_jobs(c, gd, {}, 0)
	assert_false(plain[0].has("days_away"), "no from_region keeps the old rows")
	var rows := Deeds.craft_jobs(c, gd, {}, 0, "azure_peak")
	assert_eq(rows.size(), plain.size())
	var last := -1
	var seen_qingshi := false
	for r: Dictionary in rows:
		if not bool(r["ready"]):
			continue
		var d := int(r["days_away"])
		if String(r["region_id"]) == "azure_peak":
			assert_eq(d, 0)
		elif String(r["region_id"]) == "qingshi_village":
			seen_qingshi = true
			assert_eq(d, Guidance.route_days(c, gd, "azure_peak", "qingshi_village"))
		assert_true(d >= last or d < 0, "ready rows sorted by distance")
		last = d
	assert_true(seen_qingshi)
	_end()


func test_craft_job_caption() -> void:
	assert_eq(Deeds.craft_job_caption({"ready": true, "days_away": 0}), "ready")
	assert_eq(Deeds.craft_job_caption({"ready": true, "days_away": 10}), "ready · 10 days away")
	assert_eq(Deeds.craft_job_caption({"ready": false, "days_left": 3}), "in 3 days")
	assert_eq(Deeds.craft_job_caption({"ready": false, "days_left": 1}), "in 1 day")
	assert_eq(Deeds.craft_job_caption({"ready": false, "needs": "Bring 1 Salve (have 0)."}), "Bring 1 Salve (have 0).")


## C-613: every job that asks for items asks for something its own craft makes at or below the job's rank.
func test_required_items_are_made_by_the_jobs_craft() -> void:
	var gd := _gd()
	var n: int = 0
	for deed_id: String in gd.deeds:
		var req: Dictionary = (gd.deeds[deed_id] as Dictionary).get("requires", {})
		if not req.has("items") or not req.has("profession"):
			continue
		var prof: Dictionary = req["profession"]
		for item_id: String in (req["items"] as Dictionary):
			var ok: bool = false
			for rid: String in gd.recipes:
				var rec: Dictionary = gd.recipes[rid]
				if String(rec.get("profession", "")) == String(prof["id"]) \
						and int(rec.get("min_rank", 0)) <= int(prof.get("min_rank", 0)) \
						and String((rec["output"] as Dictionary).get("item", "")) == item_id:
					ok = true
			assert_true(ok, "%s needs %s which its craft cannot make at that rank" % [deed_id, item_id])
			n += 1
	assert_true(n >= 5, "five crafts ask for their own work")



## SIM-439: a regular client's ready-again word.
func test_regular_calls_due() -> void:
	var c := _start(["doctor"])
	var gd := _gd()
	var row := Deeds.craft_jobs(c, gd, {}, 0)[0]
	var id := String(row["deed_id"])
	var deed: Dictionary = gd.deeds[id]
	var cd := int(deed.get("cooldown_days", 0))
	assert_true(cd > 0)
	c.deed_days[id] = 0
	assert_eq(Deeds.regular_calls_due(c, gd, {}, 0, cd, "").size(), 0, "not a regular yet")
	c.craft_clients[Deeds.craft_client_context(deed)] = Deeds.REGULAR_AFTER
	var due := Deeds.regular_calls_due(c, gd, {}, cd - 1, cd, "")
	var found := 0
	for d: Dictionary in due:
		if String(d["deed_id"]) == id:
			found += 1
			assert_true(String(d["text"]).contains(String(row["giver"])) and String(d["text"]).contains("has work for"))
	assert_eq(found, 1)
	for d: Dictionary in Deeds.regular_calls_due(c, gd, {}, cd, cd + 5, ""):
		assert_true(String(d["deed_id"]) != id, "returned only on the crossing day")
	for d: Dictionary in Deeds.regular_calls_due(c, gd, {}, cd - 1, cd, String(row["region_id"])):
		assert_true(String(d["deed_id"]) != id, "not while standing there")
	_end()


func test_regular_call_posts_once_through_game_state() -> void:
	var c := _start(["doctor"])
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var gd := _gd()
	var row := Deeds.craft_jobs(c, gd, {}, GameClock.total_days)[0]
	var id := String(row["deed_id"])
	var deed: Dictionary = gd.deeds[id]
	var cd := int(deed.get("cooldown_days", 0))
	gs.current_region = "azure_peak" if String(row["region_id"]) != "azure_peak" else "qingshi_village"
	c.craft_clients[Deeds.craft_client_context(deed)] = Deeds.REGULAR_AFTER
	c.deed_days[id] = GameClock.total_days
	var lines: Array = []
	var cb := func(text: String, _cat: String) -> void: lines.append(text)
	EventBus.message_posted.connect(cb)
	GameClock.advance(cd + 1)
	EventBus.message_posted.disconnect(cb)
	var n := 0
	for l: String in lines:
		if l.contains("has work for") and l.contains(String(row["giver"])):
			n += 1
	assert_eq(n, 1)
	_end()


## C-614: the Doctor prepares remedies as well as making house calls.
func test_doctor_recipes_exist_and_use_real_ingredients() -> void:
	var gd := _gd()
	var ranks: Array = []
	for rid: String in gd.recipes:
		var rec: Dictionary = gd.recipes[rid]
		if String(rec.get("profession", "")) != "doctor":
			continue
		ranks.append(int(rec.get("min_rank", 0)))
		for ing: String in (rec["ingredients"] as Dictionary):
			assert_true(gd.items.has(ing), "%s ingredient %s" % [rid, ing])
		assert_true(gd.items.has(String((rec["output"] as Dictionary)["item"])), rid)
	ranks.sort()
	assert_eq(ranks, [0, 1, 2])


func test_doctor_rank0_recipe_made_from_qingshi_forage() -> void:
	var gd := _gd()
	var rec: Dictionary = gd.recipes["fever_poultice"]
	assert_true(bool(rec.get("starter", false)))
	var forage: Array = []
	var q: Dictionary = gd.regions["qingshi_village"]
	for e: Dictionary in (q["forage"] as Dictionary).get("items", []):
		forage.append(String(e["item"]))
	for ing: String in (rec["ingredients"] as Dictionary):
		assert_true(forage.has(ing), "%s is foraged in Qingshi" % ing)


func test_doctor_sees_rank0_recipe_at_workshop() -> void:
	var c := _start(["doctor"])
	assert_true(Alchemy.known_recipes(c, _gd(), "doctor").has("fever_poultice"))
	_end()


func test_rank1_doctor_job_needs_a_poultice() -> void:
	var gd := _gd()
	var deed: Dictionary = gd.deeds["hc_forest_hunter"]
	assert_eq(int((deed["requires"]["items"] as Dictionary)["fever_poultice"]), 1)
	assert_eq(int(deed["effects"]["items"]["spirit_stone"]), 21)
