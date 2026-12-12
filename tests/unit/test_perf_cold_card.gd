extends TestCase
## PERF-045: the quick-probe first-gear line equals the full scan, and the item-source index gives the old per-item answer.

const REGIONS := ["qingshi_village", "azure_peak", "misty_forest", "myriad_peaks_ridge", "withered_bone_marsh", "fallen_star_market"]


func _walker(realm: int, stage: int, stones: int, seed_value: int) -> CharacterData:
	var c := CharacterFactory.create("Buyer", data(), seeded_rng(seed_value))
	c.realm_index = realm
	c.stage = stage
	c.equipment = {}
	c.inventory = {"spirit_stone": stones}
	return c


func test_first_gear_quick_line_equals_full_scan() -> void:
	_check_quick_equals_full(data())


## QA-271: the quick path and the full scan must agree when the forest gains encounters (C-496 saw them diverge), proved on a test-local copy.
func test_first_gear_quick_line_equals_full_scan_with_extra_forest_encounters() -> void:
	var d := GameData.load_from_dir()
	var template: Dictionary = d.encounters["forest_snared_fox_kit"]
	for i in 2:
		var extra: Dictionary = template.duplicate(true)
		extra["id"] = "qa271_extra_forest_%d" % i
		d.encounters[extra["id"]] = extra
	_check_quick_equals_full(d)


func _check_quick_equals_full(d: GameData) -> void:
	for region_id: String in REGIONS:
		if not d.regions.has(region_id):
			continue
		for spec: Array in [[0, 1, 60], [1, 5, 400], [2, 3, 900]]:
			var c := _walker(int(spec[0]), int(spec[1]), int(spec[2]), 7)
			var flags := {"_today": 40, "_season": "Spring"}
			Guidance.clear_memos()
			Combat._chance_cache.clear()
			var full := Guidance._first_gear_full(c, d, region_id, flags, 40)
			Guidance.clear_memos()
			Combat._chance_cache.clear()
			var quick := Guidance.first_gear_hint(c, d, region_id, flags, 40)
			assert_eq(quick, full, "first gear line (%s, %s)" % [region_id, str(spec)])


func test_gives_index_matches_per_item_scan() -> void:
	var index := Items._gives_index(data())
	var sources := {
		"Dropped by creatures": data().enemies, "Reward from encounters": data().encounters, "Reward from sect missions": data().sect_missions,
		"Reward from inheritances": data().inheritances, "Found in secret realms": data().secret_realms, "Offered at auction": data().auction_houses,
		"Reward for deeds": data().deeds, "Reward from world events": data().world_events, "Reward from conversations": data().dialogues,
		"Given as a gratitude gift": data().karma,
	}
	for item_id: String in data().items:
		for label: String in sources:
			assert_eq((index[label] as Dictionary).has(item_id), Items._gives(sources[label], item_id), "%s / %s" % [label, item_id])
		for sect: SectDef in data().sects.values():
			var old := Items._gives(sect.shop, item_id) or Items._gives(sect.ranks, item_id)
			assert_eq((index["sect:" + sect.id] as Dictionary).has(item_id), old, "sect %s / %s" % [sect.id, item_id])


## SIM-122: the shortlist rates only foes already in `base`. A piece that helps only against a foe outside `base` is not
## shortlisted (documented choice: the card names fights the player already sees); the same piece is kept once its foe is in `base`.
func test_shortlist_ignores_foes_outside_base() -> void:
	var d := data()
	var c := _walker(0, 1, 400, 7)
	var offers: Array[Dictionary] = []
	for item_id: String in d.items:
		var slot := Equipment.slot_of(d, item_id)
		if slot != "" and int(d.items[item_id].get("equip", {}).get("grade", 1)) == 1:
			offers.append({"item": item_id, "slot": slot})
	var helped_foe := ""
	for foe_id: String in d.enemies:
		var before := roundi(Combat.win_chance(c, d, d.enemies[foe_id], Combat.QUICK_SAMPLES) * 100.0)
		for offer: Dictionary in offers:
			var probe: Dictionary = {offer["slot"]: offer["item"]}
			var gain: int = _with_equipment(c, d, probe, d.enemies[foe_id], before)
			if gain >= Guidance.FIRST_GEAR_MIN_GAIN:
				helped_foe = foe_id
				break
		if helped_foe != "":
			break
	assert_true(helped_foe != "", "some grade-1 piece helps against some foe")
	var empty_base: Array[Dictionary] = []
	assert_eq(Guidance._first_gear_shortlist(c, d, offers, empty_base).size(), 0, "no foe in base: nothing is shortlisted")
	var base: Array[Dictionary] = [{"enemy_id": helped_foe, "kind": "fight", "chance": 0.5}]
	assert_gt(Guidance._first_gear_shortlist(c, d, offers, base).size(), 0, "the helped foe in base: an offer is shortlisted")


func _with_equipment(c: CharacterData, d: GameData, gear: Dictionary, foe: Dictionary, before_pct: int) -> int:
	var saved: Dictionary = c.equipment
	c.equipment = gear
	var after := roundi(Combat.win_chance(c, d, foe, Combat.QUICK_SAMPLES) * 100.0)
	c.equipment = saved
	return after - before_pct
