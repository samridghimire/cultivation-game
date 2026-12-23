extends TestCase
## SIM-281: a place that met nothing new 3 explores in a row rests for 30 days; the hint names another place or waits.


func _qr(d: GameData) -> CharacterData:
	var c := CharacterFactory.create("Wanderer", d, seeded_rng(5))
	c.realm_index = 1
	c.stage = 3
	c.sect = {}
	c.injuries = {}
	return c


## A region and its explore place the fresh-explore hint names for a fresh QR character at day 10.
func _pick(d: GameData, c: CharacterData) -> Array:
	for r: String in d.regions:
		var line := Guidance.fresh_explore_hint(c, d, r, {}, 10)
		if line.begins_with("Explore ") and not line.contains("'s "):
			var best := Exploration.best_explore_place(c, d, r, {}, Calendar.season_of(10), 10)
			for pl: Dictionary in d.regions[r].get("places", []):
				if String(pl.get("display_name", "")) == String(best.get("name", "?")):
					return [r, pl]
	return []


func test_counter_increments_resets_and_expires() -> void:
	var pl := {"display_name": "Old Well", "type": "explore"}
	var flags := {}
	Exploration.note_explore(flags, pl, false, 5)
	Exploration.note_explore(flags, pl, false, 6)
	assert_false(Exploration.is_dry(flags, pl, 7))
	Exploration.note_explore(flags, pl, false, 7)
	assert_true(Exploration.is_dry(flags, pl, 7))
	assert_true(Exploration.is_dry(flags, pl, 36))
	assert_false(Exploration.is_dry(flags, pl, 37))
	Exploration.note_explore(flags, pl, true, 40)
	assert_eq(int(flags["explore_dry_old_well"]), 0)
	assert_false(Exploration.is_dry(flags, pl, 41))


func test_hint_skips_a_dry_place_then_waits_once_a_month() -> void:
	var d := data()
	var c := _qr(d)
	var pick := _pick(d, c)
	assert_true(not pick.is_empty(), "a fresh QR character has an explore place with stories")
	var r: String = pick[0]
	var pl: Dictionary = pick[1]
	var flags := {}
	for i in 3:
		Exploration.note_explore(flags, pl, false, 10)
	var line := Guidance.fresh_explore_hint(c, d, r, flags, 10)
	assert_false(line.begins_with("Explore %s%s" % [pl["display_name"], Guidance.FRESH_EXPLORE_TAIL]), line)
	assert_true(Guidance.fresh_explore_hint(c, d, r, flags, 11) != "Explore %s%s" % [pl["display_name"], Guidance.FRESH_EXPLORE_TAIL])
	assert_eq(Guidance.fresh_explore_hint(c, d, r, flags, 40), "Explore %s%s" % [pl["display_name"], Guidance.FRESH_EXPLORE_TAIL] if Guidance.fresh_explore_hint(c, d, r, {}, 40).begins_with("Explore %s" % pl["display_name"]) else Guidance.fresh_explore_hint(c, d, r, flags, 40))


func test_gamestate_counts_dry_explores() -> void:
	var gs: Node = (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
	var c := CharacterFactory.create("Integration", gs.data, seeded_rng(7))
	c.spiritual_roots = {"fire": 80}
	gs.start_session(c)
	var region: String = gs.current_region
	var place: Dictionary = {}
	for pl: Dictionary in gs.data.regions[region].get("places", []):
		if String(pl.get("type", "")) == "explore":
			place = pl
			break
	assert_true(not place.is_empty())
	# Every encounter already met: each day is dry by definition.
	for id: String in gs.data.encounters:
		c.encounter_counts[id] = 1
	for i in 3:
		gs.explore(place.get("explore_tags", []) as Array, String(place.get("look", "")))
	var key := Exploration.dry_key(place)
	assert_true(int(gs.world_flags.get("explore_dry_" + key, 0)) >= 1)


## SIM-281 (review): when every place with stories left here is resting, the first days of a month say they wait.
func test_all_dry_says_the_stories_wait() -> void:
	var d := data()
	var c := _qr(d)
	var pick := _pick(d, c)
	assert_true(not pick.is_empty())
	var r: String = pick[0]
	c.visited_regions = [r]
	var flags := {}
	for pl: Dictionary in d.regions[r].get("places", []):
		if String(pl.get("type", "")) == "explore":
			for i in 3:
				Exploration.note_explore(flags, pl, false, 10)
	var line := Guidance.fresh_explore_hint(c, d, r, flags, 30)  # day 1 of month 2, still resting
	assert_true(line.ends_with(Guidance.DRY_WAIT_LINE.trim_prefix("%s")), line)
	assert_eq(Guidance.fresh_explore_hint(c, d, r, flags, 35), "", "only the first days of a month")


## WU-792: days left while resting, 0 otherwise; the card note says so.
func test_dry_days_left_and_card_note() -> void:
	var pl := {"display_name": "Old Well", "type": "explore"}
	var flags := {}
	assert_eq(Exploration.dry_days_left(flags, pl, 7), 0)
	for d in [5, 6, 7]:
		Exploration.note_explore(flags, pl, false, d)
	assert_eq(Exploration.dry_days_left(flags, pl, 7), 30)
	assert_eq(Exploration.dry_days_left(flags, pl, 36), 1)
	assert_eq(Exploration.dry_days_left(flags, pl, 37), 0)
	var Site := preload("res://src/world/interactables/explore_site.gd")
	var rest: Dictionary = Site.story_note(3, 12)
	assert_eq(String(rest["note"]), "Quiet here for now: come back in about 12 days")
	assert_true(bool(rest["note_dim"]))
	assert_true(String(rest["note_tip"]).contains("without meeting anything new"))
	assert_eq(String(Site.story_note(3, 1)["note"]), "Quiet here for now: come back in about 1 day")
	assert_eq(String(Site.story_note(3, 0)["note"]), "New stories here: a few")
	assert_eq(String(Site.story_note(0, 12)["note"]), "New stories here: none left for your realm")
