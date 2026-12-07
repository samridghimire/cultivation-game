extends TestCase
## SECT-035: the new disciple's first goals (Guidance.sect_goals).


func _azure() -> Array:
	var d := GameData.load_from_dir()
	var c := CharacterFactory.create("Goals", d, seeded_rng(3))
	c.realm_index = 1
	c.alignment = 50
	Sects.join(c, d, "azure_cloud_sect")
	return [c, d]


func test_fresh_member_rows() -> void:
	var p := _azure()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	var rows := Guidance.sect_goals(c, d, {})
	assert_eq(rows.size(), 4)
	assert_true(String(rows[0]["text"]).begins_with("Report at "))
	assert_true(String(rows[0]["text"]).contains("Azure Peak"))
	assert_false(rows[0]["done"])
	assert_true(String(rows[1]["text"]).begins_with("Attend "))
	assert_true(String(rows[2]["text"]).begins_with("Finish a sect mission"))
	assert_true(String(rows[3]["text"]).begins_with("Rise to "))
	assert_true(Guidance.sect_goals_active(c, d, {}))


func test_all_done_is_inactive() -> void:
	var p := _azure()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	c.sect["reported"] = true
	LifeStats.add(c, "lectures_attended")
	LifeStats.add(c, "missions_done")
	for row in Guidance.sect_goals(c, d, {}):
		assert_true(row["done"] or String(row["text"]).begins_with("Rise"))
	c.sect["contribution"] = 300
	c.sect["rank"] = 1
	# SECT-042: rank 1 has its own rows, still open
	assert_true(Guidance.sect_goals_active(c, d, {}))
	for row in Guidance.sect_goals(c, d, {}):
		assert_false(row["done"] and String(row.get("key", "")) in ["perk", "rank_mission", "realm"])


func test_rogue_and_foundation() -> void:
	var p := _azure()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	c.realm_index = 2
	assert_false(Guidance.sect_goals_active(c, d, {}))
	var rogue := CharacterFactory.create("Rogue", d, seeded_rng(4))
	assert_eq(Guidance.sect_goals(rogue, d, {}).size(), 0)
	assert_false(Guidance.sect_goals_active(rogue, d, {}))


func test_old_save_shape() -> void:
	var p := _azure()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	c.sect.erase("reported")
	c.sect["contribution"] = 50
	var rows := Guidance.sect_goals(c, d, {})
	assert_true(rows[0]["done"])
	assert_true(rows[2]["done"])
	assert_false(rows[3]["done"])


func test_ladder_id_and_lookup() -> void:
	var p := _azure()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	assert_eq(Guidance.goal_ladder("sect", c, d, {}).size(), 4)
	# first goals still open for a newcomer: the first ladder keeps the row
	assert_eq(Guidance.goal_ladder_id(c, d, {}), "first")


## REVIEW: the goal that flips the HUD onto or off the sect ladder is still announced (from the old ladder).
func test_hud_announces_across_the_sect_ladder() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var c := CharacterFactory.create("Goals", gs.data, seeded_rng(3))
	gs.start_session(c)
	c.techniques = {"basic_breathing": {"level": 1}, "iron_fist": {"level": 1, "xp": 0.0}}
	c.realm_index = 1
	c.stage = 1
	c.cooked_meals["x"] = 1
	LifeStats.add(c, "fights_won")
	LifeStats.add(c, "foraged")
	LifeStats.add(c, "harvests")
	c.alignment = 50
	Sects.join(c, gs.data, "azure_cloud_sect")
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	var banner: Banner = hud.get("_banner")
	hud.call("_sync_goals_done")
	assert_eq(hud.get("_goals_ladder"), "first")
	banner.visible = false
	banner.set("_queue", [])
	c.stage = 2  # the last first goal: the HUD moves to the sect ladder
	hud.call("_announce_goals_done")
	assert_eq(hud.get("_goals_ladder"), "sect")
	var texts := _banner_texts(banner)
	assert_true(texts.contains("Reach the 3rd Layer"), "last first goal announced: " + texts)
	banner.visible = false
	banner.set("_queue", [])
	c.sect["reported"] = true
	LifeStats.add(c, "lectures_attended")
	LifeStats.add(c, "missions_done")
	LifeStats.add(c, "perk_buys")
	LifeStats.add(c, "rank_missions_done")
	c.sect["contribution"] = 100000
	hud.call("_sync_goals_done")
	c.sect["rank"] = 1  # the last sect goal: the HUD leaves the sect ladder
	hud.call("_announce_goals_done")
	assert_eq(hud.get("_goals_ladder"), "first")
	# SECT-042: the rank-0 rows are replaced by the rank-1 rows, so no "Rise to" banner; the promotion has its own
	hud.free()
	gs.end_session()


func _banner_texts(banner: Banner) -> String:
	var out := banner.subtitle_text() if banner.visible else ""
	for q: Array in banner.get("_queue"):
		out += " | " + String(q[1])
	return out


func _rank_one() -> Array:
	var p := _azure()
	var c: CharacterData = p[0]
	c.sect["reported"] = true
	c.sect["rank"] = 1
	c.sect["contribution"] = 300
	return p


## SECT-042: rank-1 rows read their numbers from sects.json.
func test_rank_one_rows() -> void:
	var p := _rank_one()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	var rows := Guidance.sect_goals(c, d, {})
	var keys: Array = []
	for r in rows:
		keys.append(String(r["key"]))
	assert_eq(keys, ["perk", "rank_mission", "realm", "contribution"])
	assert_true(String(rows[0]["text"]).begins_with("Claim "))
	assert_true(String(rows[2]["text"]).contains("Foundation Establishment"))
	assert_true(String(rows[3]["text"]).contains("2000"))
	for r in rows:
		assert_false(r["done"])


func test_rank_one_rows_complete() -> void:
	var p := _rank_one()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	LifeStats.add(c, "perk_buys")
	LifeStats.add(c, "rank_missions_done")
	c.sect["contribution"] = 2000
	c.realm_index = 2
	for r in Guidance.sect_goals(c, d, {}):
		assert_true(r["done"], String(r["text"]))
	assert_false(Guidance.sect_goals_active(c, d, {}))


func test_rank_one_skips_rows_the_sect_lacks() -> void:
	var p := _rank_one()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	var sect: SectDef = d.sects["azure_cloud_sect"]
	var saved := sect.ranks.duplicate(true)
	sect.ranks.resize(2)  # no rank 2: no realm or contribution row
	var keys: Array = []
	for r in Guidance.sect_goals(c, d, {}):
		keys.append(String(r["key"]))
	assert_eq(keys, ["perk", "rank_mission"])
	sect.ranks = saved


## RV-SECT042: perk_buys / rank_missions_done are lifetime counts, so a rank-2 member gets no perk or tier-mission
## row that would read done from the rank-1 purchase.
func test_rank_two_has_no_lifetime_rows() -> void:
	var p := _rank_one()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	c.sect["rank"] = 2
	LifeStats.add(c, "perk_buys")
	LifeStats.add(c, "rank_missions_done")
	for r in Guidance.sect_goals(c, d, {}):
		assert_false(String(r["key"]) in ["perk", "rank_mission"], String(r["text"]))


## GUIDE-346: the treasury goal shows the balance, names the mission place under half, says "now" when affordable.
func test_perk_goal_shows_balance() -> void:
	var p := _rank_one()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	var cost := 0
	for entry: Dictionary in (d.sects["azure_cloud_sect"] as SectDef).shop:
		if int(entry.get("min_rank", 0)) == 1 and (cost == 0 or int(entry["contribution"]) < cost):
			cost = int(entry["contribution"])
	c.sect["contribution"] = 0
	var low := String(Guidance.sect_goals(c, d, {})[0]["text"])
	assert_true(low.contains("(0/%d)" % cost), low)
	assert_true(low.contains("sect missions at "), low)
	assert_true(low.length() <= 84, low)
	c.sect["contribution"] = cost - 1
	var mid := String(Guidance.sect_goals(c, d, {})[0]["text"])
	assert_true(mid.contains("(%d/%d)" % [cost - 1, cost]), mid)
	assert_false(mid.contains("sect missions"), mid)
	c.sect["contribution"] = cost
	var full := String(Guidance.sect_goals(c, d, {})[0]["text"])
	assert_true(full.contains(" now (%d/%d)" % [cost, cost]), full)


func test_perk_goal_never_exceeds_hint_budget() -> void:
	var p := _rank_one()
	var c: CharacterData = p[0]
	var d: GameData = p[1]
	for sect_id: String in d.sects:
		var sect: SectDef = d.sects[sect_id]
		for entry: Dictionary in sect.shop:
			var nm := String(d.items.get(String(entry["item_id"]), {}).get("name", entry["item_id"]))
			c.sect["contribution"] = 0
			var t := Guidance.perk_goal_text(c, d, sect, nm, int(entry["contribution"]))
			assert_true(t.length() <= 84 or not t.contains(":"), t)
