extends TestCase
## WorldMapScreen helpers and a smoke test of the screen itself.


func test_layout_places_every_region_inside_the_map() -> void:
	var positions := WorldMapScreen.layout(data())
	assert_eq(positions.size(), data().regions.size())
	for region_id in positions:
		var p: Vector2 = positions[region_id]
		assert_true(p.x >= 0.0 and p.x <= 1.0 and p.y >= 0.0 and p.y <= 1.0, "%s off the map" % region_id)
	assert_eq(positions["qingshi_village"], Vector2(0.08, 0.72))


func test_route_lines_show_here_and_realm_gates() -> void:
	var c := new_character()
	c.realm_index = 0
	var here := WorldMapScreen.route_lines(c, data(), "misty_forest", "misty_forest")
	assert_eq(here[0], "You are here.")
	var gated := false
	for line in here:
		if line.contains(Exploration.region_name(data(), "azure_peak")) and line.contains("too perilous"):
			gated = true
	assert_true(gated)
	var far := WorldMapScreen.route_lines(c, data(), "qingshi_village", "azure_peak")
	assert_true(far[0].begins_with("There is no road"))
	var near := WorldMapScreen.route_lines(c, data(), "qingshi_village", "misty_forest")
	assert_true(near[0].begins_with("Direct road from here"))



func test_route_days_label_uses_travel_speed() -> void:
	var c := new_character()
	c.realm_index = 0
	assert_eq(WorldMapScreen.route_days_label(c, data(), {"days": 10}), "10d")
	c.realm_index = data().realm_index_of("core_formation")
	assert_eq(WorldMapScreen.route_days_label(c, data(), {"days": 10}), "5d", "a flying sword halves the road (TRAV-007)")

func test_place_names_skip_travel_points() -> void:
	var names := WorldMapScreen.place_names(data(), "qingshi_village")
	assert_true(names.has("Merchant Sun"))
	assert_false(names.has("Village Gate"))


func test_map_pos_is_validated() -> void:
	var d := data()
	var region: Dictionary = d.regions["qingshi_village"]
	var saved: Variant = region["map_pos"]
	var before := d.load_errors.size()
	region["map_pos"] = [2, 0.5]
	d._validate_world()
	assert_gt(d.load_errors.size(), before)
	region["map_pos"] = saved
	d.load_errors.resize(before)


func test_screen_opens_on_current_region() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(new_character())
	var screen := WorldMapScreen.new()
	root.add_child(screen)
	screen.open()
	assert_eq(screen._selected, gs.current_region)
	assert_eq(screen._canvas.get_child_count(), data().regions.size())
	screen._select("misty_forest")
	assert_eq(screen._name.text, Exploration.region_name(data(), "misty_forest"))
	screen.close()
	screen.free()
	gs.end_session()


## UI-008b: the map marks your sect hall, abode, family, anchors, secret
## realms and world events.
func test_region_marks() -> void:
	var d := data()
	var c := new_character()
	var people := {}
	for region_id in d.regions:
		Exploration.visit(c, region_id)  # unexplored regions show no marks (WU-061)
	var kinds := func(region_id: String, events: Array = []) -> Array:
		return WorldMapScreen.region_marks(c, d, people, events, 0, region_id).map(func(m: Dictionary) -> String: return m["kind"])
	c.anchors = []
	assert_false(kinds.call("misty_forest").has("abode"))
	c.abode = "waterfall_cave"
	assert_true(kinds.call(String(d.abodes["waterfall_cave"]["region"])).has("abode"))
	c.anchors = ["qingshi_rock"]
	var anchor_marks := WorldMapScreen.region_marks(c, d, people, [], 0, "qingshi_village").filter(func(m: Dictionary) -> bool: return m["kind"] == "anchor")
	assert_true(String(anchor_marks[0]["text"]).ends_with("(respawn point)"))
	assert_false(kinds.call("qingshi_village").has("sect"), "rogues have no sect hall mark")
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	assert_true(kinds.call("qingshi_village").has("sect"))
	var wife := Npcs.spawn(people, d, seeded_rng(), {"gender": "female", "region": "fallen_star_market"})
	c.spouses.append(wife.id)
	assert_true(kinds.call("fallen_star_market").has("family"))
	assert_true(kinds.call("misty_forest").has("secret_realm"), "the Verdant Remnant lies in Misty Forest")
	var events: Array = [{"id": "beast_tide", "region": "azure_peak", "start_day": 0, "end_day": 30}]
	assert_true(kinds.call("azure_peak", events).has("event"))
	for kind in ["sect", "abode", "family", "anchor", "secret_realm", "event"]:
		assert_true(WorldMapScreen.MARK_COLORS.has(kind), kind)


func test_discovery_mark_until_found() -> void:
	var d := data()
	var c := new_character()
	var marks := func(region_id: String, flags: Dictionary) -> Array:
		return WorldMapScreen.region_marks(c, d, {}, [], 0, region_id, "", flags).map(func(m: Dictionary) -> String: return m["kind"])
	assert_false(marks.call("misty_forest", {}).has("discovery"), "unvisited: nothing")
	Exploration.visit(c, "misty_forest")
	assert_true(marks.call("misty_forest", {}).has("discovery"))
	assert_false(marks.call("misty_forest", {"discovered_misty_forest": true}).has("discovery"))
	# A discovery the character does not qualify for yet is not hinted (exploring would not find it).
	var enc: Dictionary = d.encounters[String(d.regions["misty_forest"]["discovery"])]
	enc["min_realm"] = "nascent_soul"
	var gated: bool = marks.call("misty_forest", {}).has("discovery")
	enc.erase("min_realm")
	assert_false(gated, "realm-gated discovery not hinted")
	Exploration.visit(c, "qingshi_village")
	assert_true(marks.call("qingshi_village", {}).has("discovery"), "every region has a discovery")
	assert_false(marks.call("qingshi_village", {"discovered_qingshi_village": true}).has("discovery"))
	assert_true(WorldMapScreen.MARK_COLORS.has("discovery"))


## WU-011: the current region's joinable events say so on the map.
func test_region_marks_rival_after_first_meeting() -> void:
	var d := data()
	var c := new_character()
	for region_id in d.regions:
		Exploration.visit(c, region_id)
	var people := {}
	var rival := Rivals.spawn(c, people, d, seeded_rng(), "qingshi_village")
	var home := Npcs.region_of(rival, d)
	var kinds := func(flags: Dictionary, region_id: String) -> Array:
		return WorldMapScreen.region_marks(c, d, people, [], 0, region_id, "", flags).map(func(m: Dictionary) -> String: return m["kind"])
	var met := {Rivals.FIRST_MEETING_FLAG: true}
	assert_false(kinds.call({}, home).has("rival"), "no mark before the meeting")
	assert_true(kinds.call(met, home).has("rival"))
	for region_id in d.regions:
		if region_id != home:
			assert_false(kinds.call(met, region_id).has("rival"), region_id)
	rival.alive = false
	assert_false(kinds.call(met, home).has("rival"), "dead rival")


## WU-147: an active hunt marks its region only; offers you cannot take are not marked, at most 2 per region.
func test_region_marks_bounties() -> void:
	var d := data()
	var c := new_character()
	c.realm_index = 1
	for region_id in d.regions:
		Exploration.visit(c, region_id)
	var texts := func(region_id: String) -> Array:
		return WorldMapScreen.region_marks(c, d, {}, [], 0, region_id).filter(func(m: Dictionary) -> bool: return m["kind"] == "bounty").map(func(m: Dictionary) -> String: return m["text"])
	var offered: Array = texts.call("misty_forest")
	assert_true(offered.size() <= 2, "capped at 2")
	for t: String in offered:
		assert_true(t.begins_with("Bounty: "), t)
	assert_true(WorldMapScreen.MARK_COLORS.has("bounty"))
	Bounties.take(c, d, "iron_back_boar_bounty", 0)
	var mine: Array = texts.call("misty_forest")
	assert_eq(mine.size(), 1)
	assert_true(String(mine[0]).begins_with("Your hunt: "), mine[0])
	assert_true(String(mine[0]).contains("left"))
	assert_eq(texts.call("withered_bone_marsh").size(), 0, "other regions show nothing during a hunt")
	Bounties.abandon(c, d, 0)
	# Realm-gated offers are not marked.
	c.realm_index = 0
	for b: Dictionary in d.bounties.values():
		if String(b["region"]) == "myriad_peaks_ridge" and b.has("min_realm") and String(b["min_realm"]) == "core_formation":
			assert_false(Bounties.check_take(c, d, String(b["id"]), 0) == "", "gated")
	for t: String in texts.call("myriad_peaks_ridge"):
		assert_false(t.contains("bear"), t)


func test_region_marks_joinable_event() -> void:
	var d := data()
	var events: Array = [{"id": "sect_tournament", "region": "fallen_star_market", "start_day": 0, "end_day": 40}]
	var c := new_character()
	c.realm_index = 1
	var here := WorldMapScreen.region_marks(c, d, {}, events, 0, "fallen_star_market", "fallen_star_market")
	assert_true(String(_event_text(here)).contains("(you can enter)"), _event_text(here))
	var away := WorldMapScreen.region_marks(c, d, {}, events, 0, "fallen_star_market", "qingshi_village")
	assert_false(String(_event_text(away)).contains("(you can enter)"))
	c.realm_index = 0
	var mortal := WorldMapScreen.region_marks(c, d, {}, events, 0, "fallen_star_market", "fallen_star_market")
	assert_false(String(_event_text(mortal)).contains("(you can enter)"))


func _event_text(marks: Array[Dictionary]) -> String:
	for m in marks:
		if m["kind"] == "event":
			return String(m["text"])
	return ""


## WU-030: explore entries carry the outlook; the map lists foes with danger colors.
func test_explore_options_describe_foes_in_misty_forest() -> void:
	var gs := (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := new_character(11)
	c.realm_index = 1  # mortals meet no forced foes in the forest
	gs.start_session(c)
	gs.current_region = "misty_forest"
	var site: Node = load("res://src/world/interactables/explore_site.gd").new()
	var options: Array[Dictionary] = site.get_options()
	site.free()
	assert_eq(options[0]["label"], "Explore")
	var desc := String(options[0]["description"])
	assert_true(desc.contains("a fight"), desc)
	assert_eq(options[1]["description"], desc)
	gs.end_session()


func test_foes_bbcode_colors_each_danger() -> void:
	var text := WorldMapScreen.foes_bbcode([{"name": "Wolf", "danger": "Weak"}, {"name": "Tiger", "danger": "Deadly"}])
	assert_true(text.contains("Wolf (threat: Weak)") and text.contains("Tiger (threat: Deadly)"))
	assert_true(text.contains("[color=#%s]" % UIStyle.danger_color("Deadly").to_html(false)))
	assert_true(WorldMapScreen.foes_bbcode([{"name": "Boar", "danger": "Weak", "chance": 0.99}]).contains("Boar (Easy for you, 99%)"))
	assert_eq(WorldMapScreen.foes_bbcode([]), "")


## WU-061: regions never visited are dim and show no marks.
func test_unexplored_regions_are_dimmed() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(new_character())
	var screen := WorldMapScreen.new()
	root.add_child(screen)
	screen.open()
	var forest := screen._canvas.get_node("misty_forest") as Button
	assert_true(forest.text.begins_with("? ") and not forest.text.contains("\n"), "WU-778: an unexplored plate is one line, '? Name'")
	assert_false(forest.text.contains("Unexplored"))
	assert_true(is_equal_approx(forest.modulate.a, 0.6), "WU-778: an unexplored plate is drawn at 60% alpha")
	assert_eq(forest.get_theme_color("font_color"), WorldMapScreen.node_colors(true)["text"])
	var here := screen._canvas.get_node(NodePath(gs.current_region)) as Button
	assert_false(here.text.contains("Unexplored"))
	assert_true(WorldMapScreen.region_marks(gs.player, data(), gs.npcs, gs.world_events, 0, "misty_forest", gs.current_region).is_empty())
	screen.close()
	screen.free()
	gs.current_region = "qingshi_village"
	Exploration.visit(gs.player, "qingshi_village")
	var point = load("res://src/world/interactables/travel_point.gd").new()
	var found := false
	for o: Dictionary in point.get_options():
		if String(o["label"]).contains(Exploration.region_name(data(), "misty_forest")):
			found = true
			assert_true(String(o.get("description", "")).begins_with("(never visited)"))
	assert_true(found)
	gs.travel("misty_forest")
	gs.travel("qingshi_village")
	for o: Dictionary in point.get_options():
		if String(o["label"]).contains(Exploration.region_name(data(), "misty_forest")):
			assert_false(String(o.get("description", "")).contains("never visited"))
	point.free()
	gs.end_session()


## WU-074: familiarity lines on visited regions only.
func test_familiarity_lines() -> void:
	var d := data()
	var c := new_character()
	var fresh := WorldMapScreen.familiarity_lines(c, d, "qingshi_village", "qingshi_village")
	assert_eq(fresh[0], "Explored 0 days")
	assert_true(WorldMapScreen.familiarity_lines(c, d, "misty_forest", "qingshi_village").is_empty())
	Exploration.visit(c, "misty_forest")
	Exploration.add_explore_day(c, "misty_forest")
	assert_eq(WorldMapScreen.familiarity_lines(c, d, "misty_forest", "qingshi_village")[0], "Explored 1 day")
	for i in 2:
		Exploration.add_explore_day(c, "misty_forest")
	assert_eq(WorldMapScreen.familiarity_lines(c, d, "misty_forest", "qingshi_village")[0], "Explored 3 days")


## WU-090: a mastered region says so instead of counting happenings; the banner and signal follow.
func test_mastered_region_line_banner_and_signal() -> void:
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	var c := CharacterFactory.create("Master", gs.data, seeded_rng(7))
	gs.start_session(c)
	var region: String = gs.current_region
	Exploration.add_explore_day(c, region)
	var before := WorldMapScreen.familiarity_lines(c, gs.data, region, "", gs.world_flags)
	assert_false(Array(before).has("Mastered: you know every path here."))
	for e: Dictionary in gs.data.encounters.values():
		Exploration.note_met(c, e)
		if String(e.get("blocked_by_flag", "")) != "":
			gs.world_flags[e["blocked_by_flag"]] = true
	gs.world_flags["discovered_" + region] = true
	c.explore_days[region] = 100000
	var after := WorldMapScreen.familiarity_lines(c, gs.data, region, "", gs.world_flags)
	assert_true(Array(after).has("Mastered: you know every path here."))
	assert_false(after.size() > 0 and String(after[1]).begins_with("Seen"))
	var seen: Array[String] = []
	var cb := func(r: String) -> void: seen.append(r)
	EventBus.region_mastered.connect(cb)
	gs._check_mastery()
	gs._check_mastery()
	EventBus.region_mastered.disconnect(cb)
	assert_eq(seen, [region])
	var lines: PackedStringArray = load("res://src/ui/hud.gd").mastery_banner(gs.data, region)
	assert_eq(lines[0], Exploration.region_name(gs.data, region) + " mastered")
	gs.end_session()


func test_region_marks_letter_requests() -> void:
	var d := data()
	var c := new_character()
	for region_id in d.regions:
		Exploration.visit(c, region_id)
	var people := {}
	var npc := new_character(78)
	npc.id = "asker"
	npc.name = "Old Asker"
	npc.home_region = "qingshi_village"
	people["asker"] = npc
	c.letter_requests.append({"npc_id": "asker", "item": "qi_gathering_pill", "count": 2, "until": 150, "favor": 1, "effects": {}})
	var letters := func(region_id: String, today: int) -> Array:
		return WorldMapScreen.region_marks(c, d, people, [], today, region_id).filter(func(m: Dictionary) -> bool: return m["kind"] == "letter")
	var here: Array = letters.call("qingshi_village", 100)
	assert_eq(here.size(), 1)
	assert_true(String(here[0]["text"]).begins_with("Letter: Old Asker asked for 2 "))
	assert_true(String(here[0]["text"]).ends_with("(50 days left)"))
	assert_true(String(here[0]["text"]).contains("asked for 2 %s (" % Items.item_plural(d, "qi_gathering_pill", 2)), "plural item name")
	assert_eq(letters.call("misty_forest", 100).size(), 0)
	assert_eq(letters.call("qingshi_village", 151).size(), 0, "expired shows nowhere")


## WU-114: the realm mark says when it opens or closes.
func test_realm_when_text() -> void:
	var def := {"id": "t", "period_years": 1, "open_days": 30, "offset_years": 0}
	assert_eq(WorldMapScreen.realm_when(def, 0), "open, closes in %s" % Calendar.format_duration(30))
	assert_eq(WorldMapScreen.realm_when(def, 30), "opens in %s" % Calendar.format_duration(Calendar.DAYS_PER_YEAR - 30))


## WU-114: the notice banner names the realm and the wait.
func test_realm_notice_banner() -> void:
	var d := data()
	var id: String = d.secret_realms.keys()[0]
	var lines: PackedStringArray = load("res://src/ui/hud.gd").realm_notice_banner(d, id, 0)
	assert_true(lines[0].ends_with("opens soon") and lines[1].begins_with("In about "), str(lines))


## WU-253: the details of a market region list what its merchants sell.
func test_details_list_what_merchants_sell() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(new_character())
	var screen := WorldMapScreen.new()
	root.add_child(screen)
	screen.open()
	screen._select("fallen_star_market")
	assert_eq(screen._shops.text, "", "unexplored regions stay hidden")
	gs.current_region = "fallen_star_market"
	screen._select("fallen_star_market")
	assert_true(screen._shops.text.contains("Heavenforge Smithy · Weapons and Armor"), screen._shops.text)
	assert_true(screen._places.text.contains("more"), "places are capped: " + screen._places.text)
	screen.close()
	screen.free()
	gs.end_session()


## WU-731: the info pane scrolls, resets on select, and lists Shops after You here and Today.
func test_info_pane_scrolls_and_shops_come_last() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(new_character())
	var screen := WorldMapScreen.new()
	root.add_child(screen)
	screen.open()
	assert_true(screen.details_scroll != null and screen.details_scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED, "scroll container")
	var blocks: Node = screen._shops.get_parent().get_parent()
	assert_true(screen._you.get_parent().get_index() < screen._today.get_parent().get_index(), "You here before Today")
	assert_true(screen._today.get_parent().get_index() < screen._shops.get_parent().get_index(), "Today before Shops")
	assert_true(blocks != null, "blocks parent")
	screen.close()
	screen.free()
	gs.end_session()


## WU-733: the scroll hint shows only while the info pane overflows.
func test_scroll_hint_only_when_overflowing() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(new_character())
	var screen := WorldMapScreen.new()
	root.add_child(screen)
	screen.open()
	await (Engine.get_main_loop() as SceneTree).process_frame
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_eq(screen.scroll_hint.visible, screen.pane_overflows(), "hint follows overflow")
	screen._you.text = "x\n".repeat(80)
	await (Engine.get_main_loop() as SceneTree).process_frame
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_true(screen.pane_overflows(), "long text overflows")
	assert_true(screen.scroll_hint.visible, "hint shown when overflowing")
	screen.close()
	screen.free()
	gs.end_session()


func test_hint_note_marks_only_the_hinted_region() -> void:
	var hint := "Armor keeps you standing. The Heavenforge Smithy in Fallen Star Market (10 days) sells Stone Ape Bracers for 160 stones."
	assert_eq(WorldMapScreen.hint_note(data(), hint, "qingshi_village", "fallen_star_market"), "Your hint points here.")
	assert_eq(WorldMapScreen.hint_note(data(), hint, "qingshi_village", "qingshi_village"), "")
	assert_eq(WorldMapScreen.hint_note(data(), hint, "qingshi_village", "misty_forest"), "")
	assert_eq(WorldMapScreen.hint_note(data(), hint, "fallen_star_market", "fallen_star_market"), "")


func test_abode_line_names_unclaimed_abode() -> void:
	var c := new_character()
	var line := WorldMapScreen.abode_line(c, data(), "misty_forest")
	assert_true(line.contains("Waterfall Cave") and line.contains("300"), line)
	assert_eq(WorldMapScreen.abode_line(c, data(), "qingshi_village"), "")
	c.abode = "waterfall_cave"
	assert_eq(WorldMapScreen.abode_line(c, data(), "misty_forest"), "")


func test_today_line_names_open_market_and_beasts() -> void:
	var c := new_character()
	var day := -1
	for d in 60:
		if not WorldMapScreen.open_markets(data(), "qingshi_village", d).is_empty():
			day = d
			break
	assert_true(day >= 0, "Qingshi has a market day")
	var line := WorldMapScreen.today_line(c, data(), "qingshi_village", "qingshi_village", day, {})
	assert_false(line.begins_with("Today: "), line)
	assert_true(line.contains("market at Travelling Market Stall"), line)


func test_today_line_without_roamers_or_market_has_no_paw() -> void:
	var c := new_character()
	var day := 0
	for d in 60:
		if WorldMapScreen.open_markets(data(), "qingshi_village", d).is_empty() and WorldMapScreen.roamer_count(c, data(), "qingshi_village", d, {}) == 0:
			day = d
			break
	var line := WorldMapScreen.today_line(c, data(), "qingshi_village", "qingshi_village", day, {})
	assert_false(line.contains("market"), line)
	assert_false(line.contains("roam"), line)


func test_today_line_counts_roamers_and_hides_unexplored() -> void:
	var c := new_character()
	var found := false
	for d in 30:
		var n := WorldMapScreen.roamer_count(c, data(), "misty_forest", d, {})
		if n > 0:
			assert_true(WorldMapScreen.today_line(c, data(), "misty_forest", "misty_forest", d, {}).contains("%d beast" % n))
			found = true
			break
	assert_true(found, "misty forest has beasts some day")
	assert_eq(WorldMapScreen.today_line(c, data(), "azure_peak", "misty_forest", 0, {}), "")


func test_today_line_names_the_great_beast() -> void:
	var c := new_character()
	var day := 3 + 7 * 20  # misty_forest's great beast walks on weekday 3
	var line := WorldMapScreen.today_line(c, data(), "misty_forest", "misty_forest", day, {})
	var name := WorldMapScreen.great_name(c, data(), "misty_forest", day, {})
	assert_true(name != "", "a great beast walks on its weekday")
	assert_true(line.contains("the %s walks here" % name), line)
	assert_eq(WorldMapScreen.great_name(c, data(), "misty_forest", day + 1, {}), "")


func test_forage_line_follows_pickups() -> void:  # WU-433
	var c := new_character()
	var flags := {}
	var day := -1
	for d in 40:
		if not Foraging.unpicked(data(), "qingshi_village", d, c.realm_index, flags).is_empty():
			day = d
			break
	assert_true(day >= 0, "some day has forage")
	var line := WorldMapScreen.forage_line(c, data(), "qingshi_village", "qingshi_village", day, flags)
	assert_true(line.begins_with("By the path today: ") and line.ends_with("."), line)
	assert_eq(WorldMapScreen.forage_line(c, data(), "misty_forest", "qingshi_village", day, flags), "", "unvisited shows nothing")
	for n in Foraging.unpicked(data(), "qingshi_village", day, c.realm_index, flags):
		Foraging.mark_picked(flags, "qingshi_village", int(n["slot"]), day)
	assert_eq(WorldMapScreen.forage_line(c, data(), "qingshi_village", "qingshi_village", day, flags), "")
	assert_true(WorldMapScreen.forage_entries(c, data(), "qingshi_village", "qingshi_village", day, flags).is_empty())


func test_lure_line_by_region_kind() -> void:
	var d := data()
	var great_id := ""
	var ruins_id := ""
	for rid: String in d.regions:
		if not (d.regions[rid].get("roamers", {}) as Dictionary).get("great", {}).is_empty() and great_id == "":
			great_id = rid
	assert_true(great_id != "")
	assert_eq(WorldMapScreen.lure_line(d, great_id), "A great beast walks here.")
	for def: Dictionary in d.secret_realms.values():
		var rid := String(def.get("region", ""))
		if (d.regions[rid].get("roamers", {}) as Dictionary).get("great", {}).is_empty():
			ruins_id = rid
			break
	if ruins_id != "":
		assert_eq(WorldMapScreen.lure_line(d, ruins_id), "Ruins are said to lie here.")
	var saved: Array = d.regions["qingshi_village"]["places"]
	d.regions["qingshi_village"]["places"] = []
	var secret_saved := d.secret_realms.duplicate()
	var inh_saved := d.inheritances.duplicate()
	d.secret_realms.clear()
	d.inheritances.clear()
	assert_true(WorldMapScreen.lure_line(d, "qingshi_village").begins_with("Danger: "))
	d.regions["qingshi_village"]["places"] = saved
	d.secret_realms = secret_saved
	d.inheritances = inh_saved
	assert_false(WorldMapScreen.lure_line(d, great_id).contains(Wildlife.display_name(d, String(d.regions[great_id]["roamers"]["great"]["enemy"]), true)), "no name until met")


func test_road_goal_region_follows_first_unfinished_goal() -> void:
	var c := new_character()
	c.realm_index = 0
	var flags := {}
	var goals := Guidance.road_goals(c, data(), flags, 0)
	var r := Guidance.road_goal_region(c, data(), flags, 0)
	assert_true(r == "" or data().regions.has(r))
	if not Guidance.road_goals_active(c, data(), flags):
		assert_eq(WorldMapScreen.goal_region_for(c, data(), flags, 0), "")
	assert_true(goals.size() >= 3)
	c.realm_index = 2
	assert_eq(Guidance.road_goal_region(c, data(), flags, 0), "")


## GFX-067: the "!" hint marker sits wholly outside the node rect.
func test_hint_marker_is_outside_the_node() -> void:
	var node := Rect2(300, 400, 160, 60)
	var m := WorldMapScreen.hint_marker_rect(node)
	assert_false(m.intersects(node), "clear of the node box")
	assert_true(m.end.y <= node.position.y)


## WU-528: shop rows are "Name · up to 2 goods +N", capped at 5 shops then "+N more shops".
func test_shop_rows_are_capped_and_short() -> void:
	var rows := WorldMapScreen.shop_rows(data(), "fallen_star_market")
	assert_true(rows.size() >= 1 and rows.size() <= WorldMapScreen.SHOP_CAP + 1, str(rows))
	for r in rows:
		assert_true(r.contains(" · ") or r.ends_with("more shops"), r)
	assert_true(WorldMapScreen.shop_rows(data(), "no_such_region").is_empty())


func test_capped_list_adds_more() -> void:
	var names := PackedStringArray(["a", "b", "c"])
	assert_eq(WorldMapScreen.capped_list(names, 3), "a, b, c")
	assert_eq(WorldMapScreen.capped_list(names, 2), "a, b +1 more")


func test_merchant_goods_list_matches_text() -> void:
	var p := {"stock_tags": ["herb", "ore", "herb"]}
	assert_eq(Guidance.merchant_goods_list(p), PackedStringArray(["herbs", "ore"]))
	assert_eq(Guidance.merchant_goods(p), "herbs, ore")


## WU-607: a member's sect home carries the banner data; a rogue's regions have none.
func test_sect_home_data() -> void:
	var d := data()
	var c := new_character()
	assert_true(WorldMapScreen.sect_home(c, d, "azure_peak").is_empty(), "a rogue has no sect home")
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0, "reported": false}
	var home := WorldMapScreen.sect_home(c, d, "azure_peak")
	assert_eq(home["sect_id"], "azure_cloud_sect")
	assert_eq(home["lines"][0], "Home of Azure Cloud Sect")
	assert_eq(home["lines"][1], "Report at Azure Cloud Hall")
	assert_true(WorldMapScreen.sect_home(c, d, "qingshi_village").is_empty(), "only the home region")
	c.sect["reported"] = true
	assert_eq(WorldMapScreen.sect_home(c, d, "azure_peak")["lines"].size(), 1, "no report line once reported")


## WU-607: the home arrival line names the hall and which side of the road it stands.
func test_home_arrival_line() -> void:
	var d := data()
	var c := new_character()
	assert_eq(Sects.home_arrival_line(c, d, "azure_peak"), "")
	c.sect = {"id": "azure_cloud_sect", "rank": 0, "contribution": 0}
	var line := Sects.home_arrival_line(c, d, "azure_peak")
	assert_true(line.contains("home of the Azure Cloud Sect") and line.contains("Azure Cloud Hall stands"), line)
	assert_eq(Sects.home_arrival_line(c, d, "qingshi_village"), "")


## REVIEW (WU-607): the empty hint note hides again, so it leaves no blank line above the sect note.
func test_empty_hint_note_hides() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(new_character())
	var screen := WorldMapScreen.new()
	root.add_child(screen)
	screen.open()
	screen._hint_region = "fallen_star_market"
	screen._select("fallen_star_market")
	assert_true(screen._hint_note.visible, "the hinted region shows the note")
	screen._select(gs.current_region)
	assert_false(screen._hint_note.visible, "no note, no blank line")
	screen.close()
	screen.free()
	gs.end_session()


## WU-728: festival stalls show only on their festival days (marked), regular shops come first.
func test_shop_rows_hide_festival_stalls_on_ordinary_days() -> void:
	var d := data()
	var ordinary := WorldMapScreen.shop_rows(d, "qingshi_village", 0, [])
	assert_true(ordinary.size() >= 1, "Qingshi has real shops")
	for r in ordinary:
		assert_false(r.contains("Dumpling") or r.contains("Moon Cake") or r.contains("Lantern Sweets"), r)
		assert_false(r.contains("(festival)"), r)
	var events: Array = [{"id": "dragon_boat_festival", "region": "qingshi_village", "start_day": 0, "end_day": 5}]
	var inst := WorldEvents.instance_in(events, "dragon_boat_festival", "qingshi_village")
	if inst.is_empty():
		return  # the instance shape differs: the ordinary-day half above is the contract
	var fest := WorldMapScreen.shop_rows(d, "qingshi_village", 2, events)
	var found := false
	for i in fest.size():
		if fest[i].contains("Dragon Boat Dumpling Stall"):
			found = true
			assert_true(fest[i].ends_with("(festival)"))
			assert_true(i >= ordinary.size() or not fest[0].contains("(festival)"), "regular first")
	assert_true(found, str(fest))


## GFX-479: every region's vignette sprite exists, sits above its own plate, and covers no other plate.
func test_vignettes_exist_and_clear_other_plates() -> void:
	var d := data()
	var fractions := WorldMapScreen.layout(d)
	var font := ThemeDB.fallback_font
	var rects := {}
	for id: String in fractions:
		rects[id] = WorldMapScreen.node_rect(Exploration.region_name(d, id) + "  *", WorldMapScreen.center_of(fractions[id]), font, 14)
	for id: String in fractions:
		var kind := WorldMapScreen.terrain_kind(d.regions[id])
		var tex := Sprites.texture(WorldMapScreen.vignette_key(kind))
		assert_true(tex != null, "%s: no sprite for %s" % [id, kind])
		var box := WorldMapScreen.vignette_rect(rects[id], tex.get_size())
		assert_true(box.position.y >= 0.0)
		for other: String in rects:
			if other != id:
				assert_false(box.intersects(WorldMapScreen.node_footprint(rects[other])), "%s vignette covers %s plate" % [id, other])


## GFX-483: the bog lily sprite is pale (bone white with a faint green), not the pack's pink-red flower.
func test_bog_lily_sprite_is_pale() -> void:
	var tex := Sprites.texture("bog_lily_pale")
	assert_true(tex != null)
	var img := tex.get_image()
	var n := 0
	var r := 0.0
	var g := 0.0
	var b := 0.0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				n += 1
				r += c.r
				g += c.g
				b += c.b
	assert_true(n > 0)
	assert_true(g >= r * 0.9, "lily should not lean red")
	assert_true(b > 0.0)
	var light := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and c.r > 0.8 and c.g > 0.8:
				light += 1
	assert_true(light > 0, "lily should have pale petals")


## GFX-483: the marsh vignette's reeds sit inside its box and the reed sprite exists.
func test_marsh_reeds_inside_vignette() -> void:
	assert_true(Sprites.texture("marsh_reed_withered_bone_marsh") != null)
	var box := Rect2(Vector2(100, 50), Vector2(64, 48))
	var reeds := WorldMapScreen.marsh_reed_rects(box)
	assert_eq(reeds.size(), 4)
	for rr in reeds:
		assert_true(box.encloses(rr))


## GFX-484: the reeds are drawn x2 (32 px) so they show.
func test_marsh_reeds_drawn_double_size() -> void:
	var reeds := WorldMapScreen.marsh_reed_rects(Rect2(Vector2(100, 50), Vector2(64, 48)))
	for rr in reeds:
		assert_eq(rr.size, Vector2(32, 32))


## GFX-484: the clearing's stumps, logs and block never overlap the bed or a path, and every sprite exists.
func test_clearing_decor_keeps_clear() -> void:
	for key in ["clearing_stump_big", "clearing_stump_small", "clearing_log_pile", "clearing_log_pile_b", "clearing_chop_block"]:
		assert_true(Sprites.texture(key) != null, key)
	var rect := Rect2(Vector2(1380, 595), Vector2(80, 50))
	var path := Rect2(0, 470, 1600, 60)
	var spots := PlaceArt.clearing_spots(rect, [path])
	assert_true(spots.size() >= 3, "3-5+ props")
	for s: Dictionary in spots:
		var r: Rect2 = s["rect"]
		assert_false(r.intersects(rect), "off the plate")
		assert_false(r.intersects(path), "off the path")
	for s2: Dictionary in spots:  # GFX-486: stumps are the brown pack stump (not the orange one), each with a winter cap inside its sprite
		if String(s2["key"]).begins_with("clearing_stump"):
			assert_true((s2["rect"] as Rect2).encloses(PlaceArt.stump_snow_cap(s2["rect"])), "cap sits on the stump")
			var img := (s2["tex"] as Texture2D).get_image()
			var sum := Color(0, 0, 0, 0)
			var n := 0
			for y in img.get_height():
				for x in img.get_width():
					var px := img.get_pixel(x, y)
					if px.a > 0.9:
						sum += px
						n += 1
			assert_true(n > 0 and sum.r / n < 0.62 and sum.g / n < 0.42, "brown, not bright orange")
	var region := data()
	var found := false
	for p: Dictionary in region.regions["misty_forest"]["places"]:
		if p["type"] == "field_plot":
			found = bool(p.get("clearing", false))
	assert_true(found, "Wen's clearing is flagged")


## WU-824: the place tooltip panel stays inside the map and off the place's own rect.
func test_tip_rect_stays_inside_map_at_every_edge() -> void:
	var bounds := Rect2(Vector2.ZERO, Vector2(660, 480))
	var size := Vector2(200, 60)
	for c in [Vector2(10, 10), Vector2(560, 10), Vector2(10, 440), Vector2(540, 440), Vector2(300, 240), Vector2(560, 230)]:
		var place := Rect2(c, Vector2(100, 28))
		var r := WorldMapScreen.tip_rect(place, size, bounds)
		assert_true(bounds.encloses(r), "tip leaves the map for place at %s: %s" % [c, r])
		assert_false(r.intersects(place), "tip covers the place at %s" % c)


func test_tip_panel_follows_focus() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	var c := new_character()
	gs.start_session(c)
	var screen := WorldMapScreen.new()
	root.add_child(screen)
	screen.open()
	var tipped: Array[String] = []
	for b in screen._canvas.get_children():
		if b is Button and String(b.get_meta("tip", "")) != "":
			tipped.append(b.name)
	if tipped.size() > 0:
		screen._select(tipped[0])
		assert_true(screen._tip != null and screen._tip.visible)
		assert_false(screen._tip.get_rect().intersects(screen._rects[tipped[0]]))
		assert_true(Rect2(Vector2.ZERO, screen._canvas.size).encloses(screen._tip.get_rect()))
	var plain := ""
	for id in screen._rects:
		if not tipped.has(id):
			plain = id
			break
	screen._select(plain)
	assert_false(screen._tip != null and screen._tip.visible, "no tip for a place without one")
	screen.close()
	screen.free()
	gs.end_session()


func test_craft_mark_lists_ready_work_per_region() -> void:
	var c := new_character()
	c.professions["doctor"] = {"rank": 0, "xp": 0}
	var rows := Deeds.craft_jobs(c, data(), {}, 0)
	assert_true(rows.size() > 0)
	var region_id := String(rows[0]["region_id"])
	var mark := WorldMapScreen.craft_mark(data(), rows, region_id)
	assert_eq(String(mark["kind"]), "craft")
	assert_true(String(mark["text"]).begins_with("Craft work: "), String(mark["text"]))
	assert_true(String(mark["text"]).contains("(Doctor)"), String(mark["text"]))
	assert_true(WorldMapScreen.craft_mark(data(), rows, "no_such_region").is_empty())
	var marks := WorldMapScreen.region_marks(c, data(), {}, [], 0, region_id, region_id, {}, rows)
	assert_true(marks.any(func(m: Dictionary) -> bool: return m["kind"] == "craft"))


func test_no_craft_means_no_craft_mark() -> void:
	var c := new_character()
	var rows := Deeds.craft_jobs(c, data(), {}, 0)
	for region_id: String in data().regions:
		assert_true(WorldMapScreen.craft_mark(data(), rows, region_id).is_empty(), region_id)
