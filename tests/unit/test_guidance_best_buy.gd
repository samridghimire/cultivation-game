extends TestCase
## SIM-085: the card's single best-buy line names an item a reachable merchant stocks and the player can afford.


func _walker(stones: int) -> CharacterData:
	var c := CharacterFactory.create("Buyer", data(), seeded_rng(5))
	c.realm_index = 1
	c.stage = 4
	c.techniques = {"blood_shadow_flight": {"level": 1}}
	c.equipment = {}
	c.inventory = {"spirit_stone": stones}
	return c


func test_absent_below_min_stones() -> void:
	var c := _walker(Guidance.BEST_BUY_MIN_STONES - 1)
	assert_eq(Guidance.best_buy_line(c, data(), "myriad_peaks_ridge"), "")


func test_names_something_a_reachable_merchant_sells() -> void:
	for region_id: String in ["myriad_peaks_ridge", "qingshi_village", "misty_forest", "withered_bone_marsh"]:
		var c := _walker(600)
		var o := Guidance.best_buy_offer(c, data(), region_id)
		if o.is_empty():
			continue
		assert_true(int(o["price"]) <= 600, "affordable in %s" % region_id)
		assert_true(int(o["days"]) <= Guidance.BEST_BUY_DAYS, "within reach in %s" % region_id)
		var line := Guidance.best_buy_line(c, data(), region_id)
		assert_true(line.begins_with("Buy " + String(o["name"])), line)
		assert_true(line.length() <= 84, line)


func test_armor_offer_and_owned_item_skipped() -> void:
	var c := _walker(600)
	var o := Guidance.best_buy_offer(c, data(), "myriad_peaks_ridge")
	assert_false(o.is_empty(), "something to buy at the ridge")
	var kind := String(o["kind"])
	# the same item owned: never offered again
	c.inventory[String(o["item_id"])] = 1
	var again := Guidance.best_buy_offer(c, data(), "myriad_peaks_ridge")
	if kind == "armor" or kind == "style":
		assert_true(again.is_empty() or String(again["item_id"]) != String(o["item_id"]), "owned %s not offered" % o["item_id"])


func test_armor_leads_after_a_lost_fight() -> void:
	var c := _walker(900)
	LifeStats.add(c, "fights_lost", 1)
	var o := Guidance.best_buy_offer(c, data(), "myriad_peaks_ridge")
	if not o.is_empty():
		var armor := Guidance.affordable_armor(c, data(), String(o["region_id"]))
		if armor != "":
			assert_eq(String(o["kind"]), "armor")


func test_nothing_when_no_region() -> void:
	assert_eq(Guidance.best_buy_line(_walker(600), data(), ""), "")


## [REVIEW] every region and purse size: the best-buy line fits the 84-char card budget.
func test_line_fits_the_card_in_every_region() -> void:
	var d := data()
	for stones in [Guidance.BEST_BUY_MIN_STONES, 400, 5000]:
		for region_id: String in d.regions:
			var c := _walker(stones)
			for realm in [1, 2]:
				c.realm_index = realm
				var line := Guidance.best_buy_line(c, d, region_id, {"_today": 30})
				assert_true(line.length() <= 84, "%s %d: %s" % [region_id, stones, line])
