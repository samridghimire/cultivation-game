extends TestCase
## ItemIcon kinds, size and caching (GFX-019).


func _kind(id: String) -> String:
	return ItemIcon.kind_of(data().items[id])


func test_kinds_cover_every_item_with_a_glyph() -> void:
	for id: String in data().items:
		assert_true(ItemIcon.GLYPHS.has(ItemIcon.kind_of(data().items[id])), id)


func test_kind_of_each_category() -> void:
	assert_eq(_kind("moon_cake"), "food")
	assert_eq(_kind("boar_hide_jerkin"), "armor")
	assert_eq(_kind("spirit_stone"), "spirit_stone")
	var seen: Dictionary = {}
	for id: String in data().items:
		seen[ItemIcon.kind_of(data().items[id])] = true
	for kind: String in ["pill", "herb", "ore", "beast_material", "weapon", "armor", "talisman", "manual", "scroll"]:
		assert_true(seen.has(kind), kind)


func test_unusable_untagged_item_is_a_pouch() -> void:
	assert_eq(ItemIcon.kind_of({"id": "x"}), "pouch")
	assert_eq(ItemIcon.kind_of({"equip": {"slot": "boots"}}), "armor")
	assert_eq(ItemIcon.kind_of({"equip": {"slot": "accessory"}}), "accessory")


func test_texture_size_and_cache() -> void:
	var item: Dictionary = {"icon": "food"}
	Sprites.override("icon_food", null)  # GFX-341: the pack icon would hide the generated glyph under test
	var tex := ItemIcon.texture("glyph_test_food", item)
	assert_eq(tex.get_width(), ItemIcon.SIZE * ItemIcon.ZOOM)
	assert_true(tex == ItemIcon.texture("glyph_test_food", item), "cached")
	Sprites.clear_overrides()


func test_pills_tint_per_item() -> void:
	var pill := {"usable": true}
	Sprites.override("icon_pill", null)  # GFX-005: the pack icon would hide the generated glyph under test
	var a := ItemIcon.texture("pill_a_tint", pill).get_image().get_pixel(10, 8)
	var found_different := false
	for id in ["pill_b", "pill_c", "pill_d", "pill_e"]:
		if ItemIcon.texture(id, pill).get_image().get_pixel(10, 8) != a:
			found_different = true
	Sprites.clear_overrides()
	assert_true(found_different)


func test_icon_field_and_tag_mapping() -> void:
	assert_eq(ItemIcon.kind_of({"id": "x", "icon": "kite", "usable": true}), "kite")
	assert_eq(ItemIcon.kind_of({"id": "x", "tags": ["trophy"]}), "trophy")
	assert_eq(ItemIcon.kind_of({"id": "x", "tags": ["meat"]}), "meat")
	assert_eq(ItemIcon.kind_of({"id": "x", "tags": ["grain"]}), "grain")
	assert_eq(ItemIcon.kind_of({"id": "x", "tags": ["keepsake"]}), "charm")
	assert_eq(ItemIcon.kind_of({"id": "x", "usable": true}), "pill")
	assert_eq(ItemIcon.kind_of({"id": "x"}), "pouch")


func test_icon_kinds_match_glyphs_and_bodies() -> void:
	for kind: String in GameData.ITEM_ICON_KINDS:
		assert_true(ItemIcon.GLYPHS.has(kind), "glyph " + kind)
		assert_true(ItemIcon.BODY.has(kind), "body " + kind)
	for kind: String in ItemIcon.GLYPHS:
		var rows: Array = ItemIcon.GLYPHS[kind]
		assert_eq(rows.size(), 12, kind)
		for row: String in rows:
			assert_eq(row.length(), 12, kind)
			for ch in row:
				assert_true(ch in "oab.", kind)


func test_the_eight_festival_items_have_distinct_kinds() -> void:
	var seen: Dictionary = {}
	for id: String in ["ancestor_incense", "dragon_boat_charm", "five_colour_thread", "jade_rabbit_lantern", "osmanthus_wine", "paper_kite"]:
		seen[_kind(id)] = true
	assert_eq(seen.size(), 6)
	assert_eq(_kind("green_dumpling"), "food")


func test_validation_rejects_unknown_icon() -> void:
	var d: GameData = data()
	var item: Dictionary = d.items["moon_cake"]
	item["icon"] = "banana"
	d.load_errors.clear()
	d._validate()
	var found := false
	for e: String in d.load_errors:
		if e.contains("moon_cake") and e.contains("icon"):
			found = true
	item["icon"] = "food"
	d.load_errors.clear()
	assert_true(found)


## GFX-005: every mapped pack icon loads, and the slot scaling is integer only.
func test_pack_icons_load_and_scale_by_integers() -> void:
	for kind in ["pill", "herb", "ore", "beast_material", "spirit_stone", "weapon", "armor", "accessory", "talisman", "manual", "scroll", "pouch"]:
		assert_true(Sprites.texture("icon_" + kind) != null, "icon_%s loads" % kind)
	for id in ["qi_gathering_pill", "iron_sword", "iron_scale_armor", "manual_iron_fist", "spirit_stone", "village_mugwort", "spirit_herb", "dew_grass", "peach_blossom_petal"]:
		assert_true(Sprites.texture("icon_" + id) != null, "icon_%s loads" % id)
	assert_eq(ItemRow.scaled_for_slot(Image.create(16, 16, false, Image.FORMAT_RGBA8), 24).get_width(), 16, "16 px stays 1:1")
	assert_eq(ItemRow.scaled_for_slot(Image.create(9, 11, false, Image.FORMAT_RGBA8), 24).get_width(), 18, "tiny art doubles")
	assert_eq(ItemRow.scaled_for_slot(Image.create(24, 24, false, Image.FORMAT_RGBA8), 24).get_width(), 24, "24 px stays")
	assert_eq(ItemRow.scaled_for_slot(Image.create(16, 16, false, Image.FORMAT_RGBA8), ItemRow.ICON_PX).get_width(), 32, "GFX-346: 16 px doubles in the 32 px slot")
	assert_eq(ItemRow.scaled_for_slot(Image.create(24, 24, false, Image.FORMAT_RGBA8), ItemRow.ICON_PX).get_width(), 24, "24 px stays 1:1")


## GFX-346: an empty gear slot resolves a dimmed pack texture; an equipped pack icon doubles.
func test_gear_slots_use_pack_art() -> void:
	for slot in ["weapon", "armor"]:
		var t := CharacterSheet.empty_slot_texture(slot)
		assert_true(t != null, "%s silhouette resolves" % slot)
		var w := Sprites.texture("icon_" + slot).get_width()
		assert_eq(t.get_width(), 2 * w if 2 * w <= ItemRow.ICON_PX else w, "%s silhouette uses whole-number scale" % slot)
	var wt := Sprites.texture("icon_weapon")
	assert_eq(ItemRow.doubled(wt).get_width(), 2 * wt.get_width() if 2 * wt.get_width() <= ItemRow.ICON_PX else wt.get_width())


## GFX-341: every icon kind has a pack icon, and every `icon_*` row is a kind or a real item id (no typos).
func test_every_kind_has_a_pack_icon_and_no_typo_keys() -> void:
	for kind: String in GameData.ITEM_ICON_KINDS:
		assert_true(Sprites.first(PackedStringArray(["icon_" + kind])) != null, "icon_%s resolves" % kind)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))
	var keys: Array = []
	_collect_icon_keys(parsed, keys)
	assert_true(keys.size() > 60, "icon rows found")
	for key: String in keys:
		if key == "icon_tint":
			continue  # WU-721: a sprite entry field, not an icon key
		var suffix := key.substr(5)
		assert_true(GameData.ITEM_ICON_KINDS.has(suffix) or data().items.has(suffix), "%s is a kind or item id" % key)


func _collect_icon_keys(node: Variant, out: Array) -> void:
	if node is Dictionary:
		for k: Variant in node:
			if str(k).begins_with("icon_"):
				out.append(str(k))
			_collect_icon_keys(node[k], out)


## WU-721: item-specific pack icons that share a texture and region must differ by icon_tint.
func test_no_two_items_share_icon_and_tint() -> void:
	var sprites: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sprites.json"))["sprites"]
	var seen: Dictionary = {}
	for id: String in data().items:
		var key := "icon_" + id
		if not sprites.has(key):
			continue
		var e: Dictionary = sprites[key]
		if bool(e.get("tint_family", false)):
			continue  # WU-791: a school/profession/effect/species tint on the kind icon, shared on purpose
		if e.has("icon_tint"):
			assert_true(Color.html_is_valid(str(e["icon_tint"])), key + " icon_tint must be a colour")
		var sig := "%s|%s|%s" % [e.get("path"), e.get("region"), str(e.get("icon_tint", "")).to_lower()]
		assert_false(seen.has(sig), "%s shares icon and tint with %s" % [id, seen.get(sig, "")])
		seen[sig] = id


func test_icon_tint_multiplies_pack_icon() -> void:
	var base := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	base.fill(Color.WHITE)
	Sprites._set_entry_for_test("icon_tint_probe", {"path": "x", "icon_tint": "#ff0000"}, ImageTexture.create_from_image(base))
	var tex := ItemIcon.texture("tint_probe", {"id": "tint_probe"})
	assert_eq(tex.get_image().get_pixel(0, 0).to_html(false), "ff0000")
	Sprites.clear_overrides()


## GFX-396: the common pills resolve to different icon key + tint combinations.
func test_common_pills_have_distinct_icons() -> void:
	var seen: Dictionary = {}
	for id: String in ["qi_gathering_pill", "fox_spirit_pill", "clear_heart_pill", "spirit_gathering_pill", "foundation_establishment_pill", "superior_qi_gathering_pill"]:
		var e: Dictionary = Sprites._entry("icon_" + id)
		assert_true(not e.is_empty(), id + " has its own icon entry")
		var sig := "%s|%s" % [e.get("path"), str(e.get("icon_tint", "")).to_lower()]
		assert_true(not seen.has(sig), id + " shares its icon with " + str(seen.get(sig, "")))
		seen[sig] = id


func _icon_key(id: String) -> String:
	for key: String in ["icon_" + id, "icon_" + ItemIcon.kind_of(data().items[id])]:
		if Sprites.texture(key) != null:
			return key
	return ""


## GFX-398: hides, pelts and fangs no longer show the generic feather frame.
func test_materials_do_not_show_the_feather() -> void:
	var feather: Texture2D = Sprites.texture("icon_beast_material")
	for id: String in data().items:
		var low := id.to_lower()
		if low.contains("hide") or low.contains("pelt") or low.contains("fang") or low.contains("talon"):
			if data().items[id].has("equip"):
				continue
			var key := _icon_key(id)
			assert_true(key != "", id + " has an icon")
			if feather != null:
				assert_true(Sprites.texture(key) != feather, id + " is not the feather")


func test_starter_spoils_have_icons() -> void:
	for foe: String in ["wild_boar", "mist_wolf", "hill_dog", "bog_leech_swarm"]:
		var items: Dictionary = (data().enemies[foe].rewards as Dictionary).get("items", {}) if data().enemies.has(foe) else {}
		for id: String in items:
			assert_true(data().items.has(id), id)
			assert_true(_icon_key(id) != "", id + " icon key exists")


## GFX-405: an icon frame shared across kinds (or by many items) is listed; manuals and scrolls never share one.
func _frame_groups() -> Dictionary:
	var groups: Dictionary = {}
	for id: String in data().items:
		var item: Dictionary = data().items[id]
		var key := ItemIcon.frame_key(id, item)
		if not groups.has(key):
			groups[key] = []
		groups[key].append(id)
	return groups


func test_no_icon_frame_is_shared_by_a_manual_and_a_scroll() -> void:
	for key: String in _frame_groups():
		var kinds: Dictionary = {}
		for id: String in _frame_groups()[key]:
			kinds[_kind(id)] = true
		assert_false(kinds.has("manual") and kinds.has("scroll"), "manual and scroll share " + key)


func test_beast_materials_python_scale_quill_and_tail_have_distinct_frames() -> void:
	var seen: Dictionary = {}
	for id: String in ["python_scale", "iron_quill", "fox_spirit_tail"]:
		seen[ItemIcon.frame_key(id, data().items[id])] = true
		assert_false(ItemIcon.frame_key(id, data().items[id]).ends_with("feather.png||"), id)
	assert_eq(seen.size(), 3)


## WU-783: every `icon` an item names resolves to a sprite or a generated glyph.
func test_every_icon_value_has_a_sprite_or_glyph() -> void:
	for id: String in data().items:
		var icon := str(data().items[id].get("icon", ""))
		if icon != "":
			assert_true(Sprites.texture("icon_" + icon) != null or ItemIcon.GLYPHS.has(icon), "%s icon %s" % [id, icon])


## WU-783: keepsakes, festival foods and trophies no longer look like each other or like a generic flower.
func test_keepsakes_and_trophies_have_their_own_icons() -> void:
	for id: String in ["hearth_keepers_ladle", "ancestor_incense", "dogwood_sprig", "reed_sachet", "bai_moon_pin", "ye_tempering_spoon", "goat_meat", "old_tuskers_broken_tusk", "fire_strike_talisman", "iron_essence"]:
		assert_true(Sprites.texture("icon_" + id) != null, id)
	assert_true(ItemIcon.frame_key("hearth_keepers_ladle", data().items["hearth_keepers_ladle"]) != ItemIcon.frame_key("dogwood_sprig", data().items["dogwood_sprig"]))
	assert_true(ItemIcon.frame_key("ancestor_incense", data().items["ancestor_incense"]) != ItemIcon.frame_key("hearth_keepers_ladle", data().items["hearth_keepers_ladle"]))


## GFX-545: the herbs a Qi Refining player gathers or buys each draw their own icon (pack sprite + tint).
func test_early_herbs_have_distinct_icons() -> void:
	var ids: Array[String] = ["misty_fern", "ridge_lichen", "frozen_reed_root", "reed_plume", "cicada_shell", "highland_thyme", "bamboo_shoot",
		"azure_pine_needle", "cliff_edelweiss", "winter_plum_bud", "marsh_marigold", "rain_cap_mushroom", "fogbloom_moss"]
	var seen: Dictionary = {}
	for id: String in ids:
		assert_true(data().items.has(id), id)
		var key := ItemIcon.frame_key(id, data().items[id])
		assert_false(seen.has(key), "%s shares an icon with %s" % [id, seen.get(key, "")])
		seen[key] = id


## GFX-550: the late-game herbs each draw their own icon too.
func test_late_herbs_have_distinct_icons() -> void:
	var ids: Array[String] = ["soul_infant_fruit", "lotus_seed_pod", "frostbell_herb", "thousand_year_lingzhi", "nine_leaf_soul_grass",
		"purple_cloud_mushroom", "earth_marrow_fungus", "flame_lotus", "autumn_bog_lily", "misty_fern", "cliff_edelweiss", "marsh_marigold"]
	var seen: Dictionary = {}
	for id: String in ids:
		assert_true(data().items.has(id), id)
		var key := ItemIcon.frame_key(id, data().items[id])
		assert_false(seen.has(key), "%s shares an icon with %s" % [id, seen.get(key, "")])
		seen[key] = id
