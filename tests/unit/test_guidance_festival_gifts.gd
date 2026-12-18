extends TestCase
## SIM-120: the Next steps card counts a friend's festival likes (npcs.json festival_likes) when it suggests a gift.

const FEST := "dragon_boat_festival"


func _npcs(d: GameData) -> Dictionary:
	var npcs := {}
	Npcs.ensure_all(npcs, d, seeded_rng(3))
	return npcs


func _flags(d: GameData, events: Array) -> Dictionary:
	var flags := {"_events": events, "_today": 0}
	for id: String in d.npcs:
		flags["lend_" + id] = 0  # lending is on cooldown, so the card falls to the gift form
	return flags


func test_festival_liked_item_is_suggested_only_on_the_festival() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	c.add_item("green_dumpling", 2)
	assert_eq(Family.gift_taste(d, "xiao_ling", "green_dumpling"), 0, "not liked in ordinary days")
	var favor := {"xiao_ling": 25}
	var events := [{"id": FEST, "region": "qingshi_village", "start_day": 0, "end_day": 6}]
	var on_day := Guidance.make_friend_hint(c, d, npcs, _flags(d, events), "qingshi_village", 0, favor)
	var item_name := String(d.items["green_dumpling"].get("name", "green_dumpling"))
	assert_eq(on_day, "Become friends: give Xiao Ling the %s they like (favor 25/%d)." % [item_name, int(d.family["folk_tiers"][1]["min"])])
	c.add_item("spirit_stone", -c.item_count("spirit_stone"))  # SIM-126: no stones, so no buy line either
	assert_eq(Guidance.make_friend_hint(c, d, npcs, _flags(d, []), "qingshi_village", 0, favor), "", "the next day it is not suggested")


func test_npc_without_festival_likes_is_unchanged() -> void:
	var d := data()
	assert_false(d.npcs["elder_mo"].get("festival_likes", {}).has("qingming_festival"))
	var npcs := _npcs(d)
	var c := new_character()
	c.add_item("green_dumpling", 2)
	var events := [{"id": FEST, "region": "qingshi_village", "start_day": 0, "end_day": 6}]
	var line := Guidance.make_friend_hint(c, d, npcs, _flags(d, events), "qingshi_village", 0, {"elder_mo": 25})
	assert_false(line.contains("Elder Mo"), line)


func test_festival_stall_sells_lookup() -> void:
	var d := data()
	var events := [{"id": FEST, "region": "qingshi_village", "start_day": 0, "end_day": 6}]
	assert_eq(Places.festival_stall_selling(d, [], "qingshi_village", 0, "green_dumpling"), "", "no festival, no stall")
	var stall := Places.festival_stall_selling(d, events, "qingshi_village", 0, "green_dumpling")
	var flags := {"_events": events, "_today": 0}
	var want := ", from the %s" % stall if stall != "" else ", on sale here"
	assert_eq(Guidance._on_sale_note(d, flags, "qingshi_village", "green_dumpling"), want)


## QA-269 (SIM-126): a liked item only an open festival stall sells shows an exact "buy X at <stall>" line when affordable.
func test_buy_line_names_the_festival_stall() -> void:
	var d := data()
	var npcs := _npcs(d)
	var c := new_character()
	c.add_item("spirit_stone", 500 - c.item_count("spirit_stone"))
	var region := "azure_peak"
	var item_id := "ancestor_incense"
	var events := [{"id": "qingming_festival", "region": region, "start_day": 0, "end_day": 6}]
	var flags := {"_events": events, "_today": 0}
	var npc: CharacterData = npcs["elder_mo"]
	assert_true(Guidance.merchant_place(d, region, item_id).is_empty(), "no ordinary merchant sells it")
	assert_eq(Guidance._festival_stall_for(d, flags, region, item_id), "Qingming Offering Stall")
	var price := Guidance._place_price(c, d, region, item_id, {}, "")
	var want := "%s at Qingming Offering Stall (%d stones)" % [String(d.items[item_id].get("name", item_id)), price]
	assert_eq(Guidance._buy_gift_offer(c, d, flags, region, npc, 25), want)
	assert_false(Guidance._buy_gift_offer(c, d, {"_events": [], "_today": 0}, region, npc, 25).contains("Qingming"), "no festival, no stall line")
	c.add_item("spirit_stone", -c.item_count("spirit_stone"))
	assert_eq(Guidance._buy_gift_offer(c, d, flags, region, npc, 25), "", "cannot afford it")
