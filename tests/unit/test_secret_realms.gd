extends TestCase
## W-005: secret realms (data/secret_realms.json, SecretRealms).

const Y := Calendar.DAYS_PER_YEAR


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _def() -> Dictionary:
	return {"id": "test_realm", "name": "Test Realm", "region": "misty_forest", "period_years": 5, "offset_years": 1, "open_days": 60,
		"min_realm": "qi_refining", "max_realm": "qi_refining", "entry_stones": 10,
		"floors": [
			{"name": "One", "days": 2, "guardian": "", "treasures": [{"weight": 1, "effects": {"items": {"spirit_herb": 2}}}]},
			{"name": "Two", "days": 3, "guardian": "", "treasures": [{"weight": 1, "effects": {"qi": 10}}]},
		]}


func _cultivator() -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.inventory = {"spirit_stone": 100}
	return c


func test_opening_schedule() -> void:
	var def := _def()
	assert_eq(SecretRealms.opening_index(def, 0), -1)
	assert_false(SecretRealms.is_open(def, 0))
	assert_eq(SecretRealms.days_until_open(def, 0), Y)
	assert_true(SecretRealms.is_open(def, Y))
	assert_eq(SecretRealms.days_until_close(def, Y + 10), 50)
	assert_false(SecretRealms.is_open(def, Y + 60))
	assert_eq(SecretRealms.days_until_open(def, Y + 60), 5 * Y - 60)
	assert_true(SecretRealms.is_open(def, 6 * Y + 1))
	assert_eq(SecretRealms.opening_index(def, 6 * Y + 1), 1)


## WU-487: the screenshot helper finds a day a region's realm is open.
func test_offset_days_shifts_the_opening() -> void:
	var def := _def()
	def["offset_years"] = 0
	def["offset_days"] = 200
	var y := Calendar.DAYS_PER_YEAR
	assert_false(SecretRealms.is_open(def, 199))
	assert_true(SecretRealms.is_open(def, 200))
	assert_true(SecretRealms.is_open(def, 259))
	assert_false(SecretRealms.is_open(def, 260))
	assert_true(SecretRealms.is_open(def, 200 + 5 * y))
	var vr := SecretRealms.realm(data(), "verdant_remnant")
	assert_true(SecretRealms.is_open(vr, 200))
	assert_false(SecretRealms.is_open(vr, 199))


func test_next_open_day_in_region() -> void:
	var data := GameData.new()
	data.secret_realms = {"test_realm": _def()}
	assert_eq(SecretRealms.next_open_day_in_region(data, "misty_forest", 0), Y)
	assert_eq(SecretRealms.next_open_day_in_region(data, "misty_forest", Y + 10), Y + 10)
	assert_eq(SecretRealms.next_open_day_in_region(data, "misty_forest", Y + 60), 6 * Y)
	assert_eq(SecretRealms.next_open_day_in_region(data, "nowhere", 0), -1)


func test_entry_checks() -> void:
	var data := data()
	data.secret_realms["test_realm"] = _def()
	var c := _cultivator()
	assert_eq(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", Y), "")
	assert_true(SecretRealms.check_enter(c, data, "nope", "misty_forest", Y) != "", "unknown")
	assert_true(SecretRealms.check_enter(c, data, "test_realm", "qingshi_village", Y) != "", "wrong region")
	assert_true(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", 0) != "", "sealed")
	c.realm_index = 0
	assert_true(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", Y) != "", "too weak")
	c.realm_index = 2
	assert_true(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", Y) != "", "too strong")
	c.realm_index = 1
	c.inventory = {"spirit_stone": 5}
	assert_true(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", Y) != "", "too poor")
	data.secret_realms.erase("test_realm")


func test_floors_progress_and_reset_next_opening() -> void:
	var data := data()
	var def := _def()
	data.secret_realms["test_realm"] = def
	var c := _cultivator()
	var rng := seeded_rng()
	assert_eq(SecretRealms.pay_entry(c, def, Y), 10)
	assert_eq(SecretRealms.entry_cost(c, def, Y), 0, "paid once per opening")
	var first := SecretRealms.claim_floor(c, data, "test_realm", Y, {}, rng)
	assert_eq(first["floor_name"], "One")
	assert_false(first["last"])
	assert_eq(c.item_count("spirit_herb"), 2)
	assert_eq(SecretRealms.pay_entry(c, def, Y + 5), 0, "no second fee")
	assert_true(SecretRealms.claim_floor(c, data, "test_realm", Y + 5, {}, rng)["last"])
	assert_true(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", Y + 10) != "", "plundered")
	assert_eq(SecretRealms.floors_cleared(c, def, 6 * Y), 0, "next opening starts fresh")
	assert_eq(SecretRealms.entry_cost(c, def, 6 * Y), 10)
	assert_eq(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", 6 * Y), "")
	var restored := CharacterData.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	assert_eq(SecretRealms.floors_cleared(restored, def, Y + 10), 2, "progress is saved")
	data.secret_realms.erase("test_realm")


func test_data_is_valid() -> void:
	assert_gt(data().secret_realms.size(), 0)
	assert_eq(SecretRealms.validate(data()).size(), 0)
	assert_eq(SecretRealms.in_region(data(), "misty_forest"), ["verdant_remnant"])
	var c := _cultivator()
	assert_true(SecretRealms.status_text(c, data(), "verdant_remnant", 0).begins_with("Sealed"))


# --- GameState integration ----------------------------------------------------

func test_game_state_delves_the_verdant_remnant() -> void:
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var c := CharacterFactory.create("Delver", gs.data, seeded_rng(9))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	gs.rng.seed = 1  # the fight rolls a random form; pin it so adding regions (NPC generation) cannot flip it
	gs.current_region = "misty_forest"
	c.realm_index = 1
	c.stage = 8
	# Geared like a typical player: since QA-007d a bare one wins only ~70% of these fights.
	c.equipment = {"weapon": "iron_sword", "armor": "iron_scale_armor"}
	c.techniques["iron_fist"] = {"level": 3, "xp": 0.0}
	c.add_item("spirit_stone", 50)
	var def := SecretRealms.realm(gs.data, "verdant_remnant")
	gs.enter_secret_realm("verdant_remnant")
	assert_eq(SecretRealms.floors_cleared(c, def, clock.total_days), 0, "sealed at the start of the game")
	clock.total_days = SecretRealms.days_until_open(def, clock.total_days)
	var stones := c.item_count("spirit_stone")
	gs.enter_secret_realm("verdant_remnant")
	assert_eq(SecretRealms.floors_cleared(c, def, clock.total_days), 1, "a late Qi Refining cultivator beats the mist wolf")
	assert_eq(LifeStats.get_stat(c, "realm_floors_cleared"), 1, "MS-003: counted once per floor")
	assert_true(c.item_count("spirit_stone") >= stones - int(def["entry_stones"]))
	c.realm_index = 2
	gs.enter_secret_realm("verdant_remnant")
	assert_eq(SecretRealms.floors_cleared(c, def, clock.total_days), 1, "too strong to pass the barrier now")


# --- W-005d: expulsion and inheritances -----------------------------------------

func test_closing_realm_expels_mid_floor() -> void:
	var data := data()
	var def := _def()
	def["expulsion_injury"] = "broken_bones"
	data.secret_realms["test_realm"] = def
	var c := _cultivator()
	var close_day := Y + 59  # one day left, the first floor takes two
	assert_false(SecretRealms.closes_mid_floor(c, def, Y), "plenty of time")
	assert_true(SecretRealms.closes_mid_floor(c, def, close_day))
	assert_false(SecretRealms.closes_mid_floor(c, def, Y + 60), "closed realms do not expel")
	assert_true(SecretRealms.status_text(c, data, "test_realm", close_day).ends_with("closing before the next floor ends"))
	var result := SecretRealms.expel(c, data, def, close_day)
	assert_eq(result["days"], 1)
	assert_eq(result["injury"], "broken_bones")
	assert_true(c.injuries.has("broken_bones"))
	def.erase("expulsion_injury")
	assert_eq(SecretRealms.expel(c, data, def, close_day)["injury"], "", "no injury configured")
	data.secret_realms.erase("test_realm")


func test_inheritance_once_per_life() -> void:
	var data := data()
	var def := _def()
	def["inheritance"] = {"name": "Test Legacy", "text": "", "min_comprehension": 12, "effects": {"learn_technique": "iron_fist"}}
	data.secret_realms["test_realm"] = def
	var c := _cultivator()
	c.attributes["comprehension"] = 8
	assert_true(SecretRealms.check_inheritance(c, data, "test_realm").contains("comprehension"), "too dull")
	c.attributes["comprehension"] = 12
	assert_eq(SecretRealms.check_inheritance(c, data, "test_realm"), "")
	var notes := SecretRealms.claim_inheritance(c, data, "test_realm", {})
	assert_true(Techniques.knows(c, "iron_fist"))
	assert_eq(notes.size(), 1)
	assert_true(SecretRealms.has_inherited(c, "test_realm"))
	assert_true(SecretRealms.check_inheritance(c, data, "test_realm") != "", "only once")
	var restored := CharacterData.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	assert_true(SecretRealms.has_inherited(restored, "test_realm"), "saved")
	def.erase("inheritance")
	assert_true(SecretRealms.check_inheritance(new_character(), data, "test_realm") != "", "no inheritance")
	data.secret_realms.erase("test_realm")


func test_validate_rejects_bad_depth_fields() -> void:
	var data := data()
	var def := _def()
	def["id"] = "bad_realm"
	def["expulsion_injury"] = "nope"
	def["inheritance"] = {"name": "", "effects": {"learn_technique": "nope"}}
	(def["floors"] as Array)[0]["days"] = 60
	data.secret_realms["bad_realm"] = def
	var errors := SecretRealms.validate(data)
	data.secret_realms.erase("bad_realm")
	assert_eq(errors.size(), 4, str(errors))


func test_game_state_inheritance_and_expulsion() -> void:
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var c := CharacterFactory.create("Heir", gs.data, seeded_rng(9))
	gs.start_session(c)
	# No rival contests the floors or claims the inheritance (W-005f has its own test).
	var rivals: Dictionary = gs.data.secret_realm_rivals
	gs.data.secret_realm_rivals = {}
	gs.current_region = "misty_forest"
	c.realm_index = 1
	c.stage = 8
	c.attributes["comprehension"] = 15
	var def := SecretRealms.realm(gs.data, "verdant_remnant")
	var opening := SecretRealms.days_until_open(def, clock.total_days)
	# Skip the guarded floors: the last one is left.
	var floors: int = (def["floors"] as Array).size()
	c.secret_realms["verdant_remnant"] = {"opening": SecretRealms.opening_index(def, opening), "floor": floors - 1}
	clock.total_days = opening + int(def["open_days"]) - 1
	gs.enter_secret_realm("verdant_remnant")
	assert_eq(SecretRealms.floors_cleared(c, def, opening), floors - 1, "expelled without the floor")
	assert_true(c.injuries.has(String(def["expulsion_injury"])))
	assert_false(SecretRealms.is_open(def, clock.total_days), "time ran out with the realm")
	# Next opening, with time to spare: clear the last floor (its guardian set aside for the test).
	c.injuries.clear()
	var last_floor: Dictionary = (def["floors"] as Array)[floors - 1]
	var guardian: String = last_floor["guardian"]
	last_floor["guardian"] = ""
	var next_open: int = clock.total_days + SecretRealms.days_until_open(def, clock.total_days)
	c.secret_realms["verdant_remnant"] = {"opening": SecretRealms.opening_index(def, next_open), "floor": floors - 1}
	clock.total_days = next_open
	var tech := String(def["inheritance"]["effects"]["learn_technique"])
	c.techniques.erase(tech)
	gs.enter_secret_realm("verdant_remnant")
	last_floor["guardian"] = guardian
	assert_eq(SecretRealms.floors_cleared(c, def, next_open), floors, "the heart pavilion is plundered")
	assert_true(SecretRealms.has_inherited(c, "verdant_remnant"))
	assert_true(Techniques.knows(c, tech))
	assert_eq(LifeStats.get_stat(c, "inheritances_claimed"), 1, "MS-003: counted once")
	gs.data.secret_realm_rivals = rivals


## W-005c: one secret realm per region, Qi Refining to Nascent Soul, each with
## an entrance place.
func test_secret_realm_content_per_region() -> void:
	var d := data()
	var top := 0
	for region_id: String in d.regions:
		var realms := SecretRealms.in_region(d, region_id)
		assert_false(realms.is_empty(), "%s has no secret realm" % region_id)
		var has_entrance: bool = (d.regions[region_id].get("places", []) as Array).any(func(p: Dictionary) -> bool: return p.get("type", "") == "secret_realm")
		assert_true(has_entrance, "%s has no entrance" % region_id)
		for realm_id in realms:
			var def := SecretRealms.realm(d, realm_id)
			var floors: int = (def["floors"] as Array).size()
			assert_true(floors >= 3 and floors <= 5, "%s has %d floors" % [realm_id, floors])
			top = maxi(top, d.realm_index_of(String(def["max_realm"])))
	assert_eq(top, d.realm_index_of("nascent_soul"), "some realm reaches Nascent Soul")


## W-005f: rivals inside realms and rivals claiming inheritances.
func test_realm_rivals() -> void:
	var d := data()
	var def := SecretRealms.realm(d, "sunken_sword_tomb")
	var people := {}
	var rival := SecretRealms.spawn_rival(people, d, def, seeded_rng())
	assert_true(rival.realm_index >= d.realm_index_of(String(def["min_realm"])) and rival.realm_index <= d.realm_index_of(String(def["max_realm"])))
	assert_eq(rival.home_region, String(def["region"]))
	var hits := 0
	for i in 200:
		if SecretRealms.roll_rival(d, seeded_rng(i)):
			hits += 1
	assert_true(hits > 20 and hits < 120, "about chance_per_floor of floors: %d / 200" % hits)


func test_closing_and_lost_inheritance() -> void:
	var d := data()
	var def := SecretRealms.realm(d, "verdant_remnant")
	var open_day := int(def["offset_years"]) * Calendar.DAYS_PER_YEAR + int(def.get("offset_days", 0))
	var close_day := open_day + int(def["open_days"])
	assert_false(SecretRealms.closed_between(def, open_day, close_day - 1))
	assert_true(SecretRealms.closed_between(def, close_day - 1, close_day))
	assert_true(SecretRealms.closed_between(def, open_day + 5, close_day + 200))
	var c := new_character()
	assert_false(SecretRealms.cleared_last_opening(c, def, close_day))
	c.secret_realms["verdant_remnant"] = {"opening": 0, "floor": (def["floors"] as Array).size()}
	assert_true(SecretRealms.cleared_last_opening(c, def, close_day))
	var flags := {}
	assert_false(SecretRealms.rival_claims_inheritance(c, d, "verdant_remnant", true, flags, seeded_rng()), "cleared: nobody beats you to it")
	var lost := false
	for i in 40:
		if SecretRealms.rival_claims_inheritance(c, d, "verdant_remnant", false, flags, seeded_rng(i)):
			lost = true
			break
	assert_true(lost)
	assert_true(SecretRealms.check_inheritance(c, d, "verdant_remnant", flags).contains("rival claimed"))


## WU-016: character-sheet lines.
func test_progress_lines() -> void:
	var data := data()
	data.secret_realms.clear()
	data.secret_realms["test_realm"] = _def()
	var c := _cultivator()
	var day := Y + 1
	assert_eq(SecretRealms.progress_lines(c, data, day).size(), 0, "nothing yet")
	c.secret_realms["test_realm"] = {"opening": SecretRealms.opening_index(_def(), day), "floor": 1}
	assert_eq(SecretRealms.progress_lines(c, data, day), ["Test Realm: 1/2 floors (this opening)"] as Array[String])
	c.inheritances.append("test_realm")
	assert_eq(SecretRealms.progress_lines(c, data, day), ["Test Realm: inheritance claimed"] as Array[String])


# --- REALM-002: entry items -------------------------------------------------------

func test_entry_item_required_and_consumed() -> void:
	var data := data()
	var def := _def()
	def["entry_item"] = "spirit_herb"
	def["consume_entry_item"] = true
	data.secret_realms["test_realm"] = def
	var c := _cultivator()
	assert_eq(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", Y), "You need %s to find the way in." % data.items["spirit_herb"]["name"])
	c.add_item("spirit_herb", 1)
	assert_eq(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", Y), "")
	SecretRealms.pay_entry(c, def, Y)
	assert_eq(c.item_count("spirit_herb"), 0, "consumed on entry")
	assert_eq(SecretRealms.check_enter(c, data, "test_realm", "misty_forest", Y), "", "later floors of the same opening need no item")
	assert_true(SecretRealms.validate(data).is_empty(), str(SecretRealms.validate(data)))
	def["consume_entry_item"] = false
	var d2 := _cultivator()
	d2.add_item("spirit_herb", 1)
	SecretRealms.pay_entry(d2, def, Y)
	assert_eq(d2.item_count("spirit_herb"), 1, "kept when not flagged")
	def["entry_item"] = "nope"
	assert_eq(SecretRealms.validate(data).size(), 1)
	data.secret_realms.erase("test_realm")


## C-057: the Sunken Sword Tomb needs its map fragment, which can be found.
func test_sword_tomb_needs_its_map() -> void:
	var d := GameData.load_from_dir()
	var def := SecretRealms.realm(d, "sunken_sword_tomb")
	assert_eq(String(def.get("entry_item", "")), "sword_tomb_map_fragment")
	assert_true(Items.has_known_source(d, "sword_tomb_map_fragment"))
	var day := int(def["offset_years"]) * Y + 5
	var c := new_character()
	c.realm_index = d.realm_index_of("foundation_establishment")
	c.inventory = {"spirit_stone": 1000}
	var need := SecretRealms.check_enter(c, d, "sunken_sword_tomb", "azure_peak", day)
	assert_eq(need, "You need %s to find the way in." % d.items["sword_tomb_map_fragment"]["name"])
	c.add_item("sword_tomb_map_fragment", 1)
	assert_eq(SecretRealms.check_enter(c, d, "sunken_sword_tomb", "azure_peak", day), "")


## C-059: the Drowned Yin Palace needs the Yin King Gate Token, which can be found.
func test_yin_palace_needs_its_token() -> void:
	var d := GameData.load_from_dir()
	var def := SecretRealms.realm(d, "drowned_yin_palace")
	assert_eq(String(def.get("entry_item", "")), "yin_king_gate_token")
	assert_true(Items.has_known_source(d, "yin_king_gate_token"))
	var day := int(def["offset_years"]) * Y + 5
	var c := new_character()
	c.realm_index = d.realm_index_of("core_formation")
	c.inventory = {"spirit_stone": 5000}
	var need := SecretRealms.check_enter(c, d, "drowned_yin_palace", "withered_bone_marsh", day)
	assert_eq(need, "You need %s to find the way in." % d.items["yin_king_gate_token"]["name"])
	c.add_item("yin_king_gate_token", 1)
	assert_eq(SecretRealms.check_enter(c, d, "drowned_yin_palace", "withered_bone_marsh", day), "")


func test_notice_realms_names_the_realm_once() -> void:
	var d := data()
	var def := _def()
	d.secret_realms = {"test_realm": def}
	var c := _cultivator()
	assert_eq(SecretRealms.notice_realms(c, d, Y - 40, Y - 25), PackedStringArray([String(def["id"])]))
	assert_eq(SecretRealms.notice_realms(c, d, Y - 20, Y - 10).size(), 0)


func test_notice_news_crosses_the_notice_mark_once() -> void:
	var d := data()
	var def := _def()
	var saved := d.secret_realms
	d.secret_realms = {"test_realm": def}
	var c := _cultivator()
	var start := Y
	var lines := SecretRealms.notice_news(c, d, start - 40, start - 25)
	assert_eq(lines.size(), 1, str(lines))
	assert_true(lines[0].contains("Test Realm") and lines[0].contains("10 spirit stones"), lines[0])
	assert_eq(SecretRealms.notice_news(c, d, start - 20, start - 10).size(), 0, "already inside the notice window")
	assert_eq(SecretRealms.notice_news(c, d, start - 60, start + 5).size(), 0, "jumped past; opening_news covers it")
	c.realm_index = 0
	assert_eq(SecretRealms.notice_news(c, d, start - 40, start - 25).size(), 0, "barrier repels a mortal")
	c.realm_index = 1
	def["notice_days"] = 0
	assert_eq(SecretRealms.notice_news(c, d, start - 40, start - 25).size(), 0, "notice_days 0 disables it")
	def["notice_days"] = 10
	assert_eq(SecretRealms.notice_news(c, d, start - 40, start - 25).size(), 0, "30-day mark is outside a 10-day notice")
	assert_eq(SecretRealms.notice_news(c, d, start - 15, start - 5).size(), 1)
	d.secret_realms = saved


func test_game_state_posts_the_notice() -> void:
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var bus := _root().get_node("EventBus")
	var c := new_character(31)
	c.spiritual_roots = {"wood": 80}
	gs.start_session(c)
	c.realm_index = gs.data.realm_index_of("qi_refining")
	var def := SecretRealms.realm(gs.data, "verdant_remnant")
	clock.total_days = int(def.get("offset_years", 0)) * Y + int(def.get("offset_days", 0)) - 40
	var before: int = bus.history.size()
	gs.cultivate(20)
	var found := false
	for entry: Dictionary in bus.history.slice(before):
		found = found or String(entry["text"]).contains("Word spreads that the Verdant Remnant")
	assert_true(found, "notice posted")
	gs.end_session()


# --- WU-677: the delve card ------------------------------------------------------

func _delve_setup(stage: int) -> Array:
	var gs := _root().get_node("GameState")
	var clock := _root().get_node("GameClock")
	var c := CharacterFactory.create("Delver", gs.data, seeded_rng(9))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	gs.rng.seed = 1
	gs.current_region = "misty_forest"
	c.realm_index = 1
	c.stage = stage
	c.equipment = {"weapon": "iron_sword", "armor": "iron_scale_armor"}
	c.add_item("spirit_stone", 50)
	var def := SecretRealms.realm(gs.data, "verdant_remnant")
	clock.total_days = SecretRealms.days_until_open(def, clock.total_days)
	return [gs, c, def]


func test_delve_signal_fires_once_on_a_claim() -> void:
	var parts := _delve_setup(8)
	var gs: Node = parts[0]
	var got: Array = []
	var cb := func(r: Dictionary) -> void: got.append(r)
	EventBus.secret_realm_floor.connect(cb)
	gs.enter_secret_realm("verdant_remnant")
	EventBus.secret_realm_floor.disconnect(cb)
	assert_eq(got.size(), 1)
	if got.size() == 1:
		assert_eq(int(got[0]["floor_index"]), 1)
		assert_eq(int(got[0]["floor_count"]), 3)
		assert_eq(String(got[0]["outcome"]), "claimed")
		assert_eq(String(got[0]["guardian_id"]), "verdant_wolf")
		assert_false((got[0]["next"] as Dictionary).is_empty())
		assert_true(DelveCard.next_line(got[0], parts[1], gs.data).begins_with("Next: Collapsed Library"))


func test_delve_signal_reports_being_driven_out() -> void:
	var parts := _delve_setup(0)
	var gs: Node = parts[0]
	var c: CharacterData = parts[1]
	c.equipment = {}
	var was_lethal: bool = gs.data.enemies["mist_wolf"].get("lethal", false)
	gs.data.enemies["mist_wolf"]["lethal"] = false
	var got: Array = []
	var cb := func(r: Dictionary) -> void: got.append(r)
	EventBus.secret_realm_floor.connect(cb)
	for i in 6:  # a stage-0 bare cultivator should lose within a few tries
		gs.enter_secret_realm("verdant_remnant")
		if not got.is_empty() and String(got[-1]["outcome"]) == "expelled":
			break
	EventBus.secret_realm_floor.disconnect(cb)
	gs.data.enemies["mist_wolf"]["lethal"] = was_lethal
	assert_false(got.is_empty())
	if not got.is_empty() and String(got[-1]["outcome"]) == "expelled":
		assert_false(bool(got[-1]["won"]))


func test_delve_card_builds_for_each_outcome() -> void:
	var gs := _root().get_node("GameState")
	var c := CharacterFactory.create("Card", gs.data, seeded_rng(3))
	gs.start_session(c)
	var base := {"realm_id": "verdant_remnant", "realm_name": "Verdant Remnant", "look": "rift", "floor_index": 1, "floor_count": 3, "floor_name": "Overgrown Gardens", "floor_text": "Herbs.", "guardian_id": "mist_wolf", "items": {}, "qi": 0, "injury": "", "cleared_all": false, "won": true, "next": {"name": "Collapsed Library", "guardian_id": "garden_poacher"}}
	var card := DelveCard.new()
	for outcome in ["claimed", "expelled", "closed"]:
		var r := base.duplicate()
		r["outcome"] = outcome
		r["items"] = {"spirit_herb": 4} if outcome == "claimed" else {}
		r["injury"] = "Broken bones" if outcome == "closed" else ""
		card.open(r)
		assert_true(card.visible)
		assert_eq(card.title_text(), "Verdant Remnant, floor 1/3: Overgrown Gardens")
		assert_true(card.next_text().contains("Collapsed Library"))
	assert_eq(DelveCard.gain_text({"injury": "Broken bones"}), "Injured: Broken bones")
	assert_eq(DelveCard.gain_text({"qi": 0.4}), "+0.4 qi")
	assert_eq(DelveCard.gain_text({"qi": 120.0}), "+120 qi")
	var done := base.duplicate()
	done["cleared_all"] = true
	assert_eq(DelveCard.next_line(done, c, gs.data), "Every floor plundered.")
	card.free()


func test_verdant_remnant_guardians_are_first_delve_fair() -> void:
	var d: GameData = _root().get_node("GameState").data
	var c := CharacterFactory.create("Newcomer", d, seeded_rng(5))
	c.realm_index = d.realm_index_of("qi_refining")
	c.stage = 3
	var wolf: Dictionary = d.enemies["verdant_wolf"]
	assert_false(bool(wolf.get("lethal", true)), "the garden wolf is not lethal")
	assert_true(Combat.win_chance(c, d, wolf) > Combat.win_chance(c, d, d.enemies["mist_wolf"]), "weaker than the mist wolf")
	for f: Dictionary in d.secret_realms["verdant_remnant"]["floors"]:
		assert_true(d.enemies.has(String(f["guardian"])), "%s guardian exists" % f["name"])


## WU-679: a rival who takes the floor still reports it to the card.
func test_lost_rival_contest_emits_floor_report() -> void:
	var parts := _delve_setup(0)
	var gs: Node = parts[0]
	var c: CharacterData = parts[1]
	c.equipment = {}
	var old: Dictionary = gs.data.secret_realm_rivals.duplicate()
	gs.data.secret_realm_rivals["chance_per_floor"] = 1.0
	var got: Array = []
	var cb := func(r: Dictionary) -> void: got.append(r)
	EventBus.secret_realm_floor.connect(cb)
	for i in 8:
		gs.enter_secret_realm("verdant_remnant")
		if not got.is_empty() and String(got[-1]["outcome"]) == "rival_lost":
			break
	EventBus.secret_realm_floor.disconnect(cb)
	gs.data.secret_realm_rivals = old
	var lost: Array = got.filter(func(r: Dictionary) -> bool: return String(r["outcome"]) == "rival_lost")
	assert_false(lost.is_empty(), "a stage-0 cultivator loses a rival contest within 8 delves (setup)")
	if lost.is_empty():
		return
	assert_false(bool(lost[0]["won"]))
	assert_true(String(lost[0]["rival"]) != "")
	assert_true(DelveCard.verdict_for(lost[0], "").contains(String(lost[0]["rival"])))
	assert_true(DelveCard.next_line(lost[0], c, gs.data).begins_with("Try again"))


func test_delve_card_names_a_beaten_rival() -> void:
	var line := DelveCard.verdict_for({"outcome": "claimed", "rival": "Han Qiu"}, "the wolf")
	assert_true(line.contains("Han Qiu") and line.contains("the wolf"), line)
