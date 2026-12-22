extends TestCase
## WU-772: the longest names in data fit their list rows at 1280x800: wrapped by fit_row_name (or the map node's own width), never cut.


func _font() -> Font:
	return ThemeDB.fallback_font


func _width(text: String, size: int) -> float:
	return _font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _longest(names: Array) -> String:
	var best := ""
	for n in names:
		if String(n).length() > best.length():
			best = String(n)
	return best


func test_longest_item_name_fits_an_inventory_row() -> void:
	var names: Array = []
	for id in data().items:
		names.append(String(data().items[id].get("name", id)) + "  (readied)")
	var longest := _longest(names)
	var b := Button.new()
	var lines := UIStyle.fit_row_name(b, longest, InventoryScreen.ROW_NAME_AVAIL, 18, 44.0)
	assert_true(lines * InventoryScreen.ROW_NAME_AVAIL >= _width(longest, 18), "%s: %d lines" % [longest, lines])
	assert_false(b.clip_text)
	b.free()


func test_longest_person_name_fits_a_family_row() -> void:
	var names: Array = []
	for id in data().names.get("reserved_full_names", []):
		names.append(id)
	names.append("Hundred-Flower Valley Mistress Lin Yuehua")
	var longest := _longest(names)
	var b := Button.new()
	var lines := UIStyle.fit_row_name(b, longest, FamilyScreen.ROW_NAME_AVAIL, 18, 40.0)
	assert_true(lines * FamilyScreen.ROW_NAME_AVAIL >= _width(longest, 18))
	b.free()


func test_longest_mission_name_fits_the_name_column() -> void:
	var names: Array = []
	for id in data().sect_missions:
		names.append(String(data().sect_missions[id].get("name", id)))
	var longest := _longest(names)
	var lines := MissionBoard.name_lines_needed(longest, _font())
	assert_true(lines * MissionBoard.NAME_COL_WIDTH >= _width(longest, 18), "%s: %d lines" % [longest, lines])
	assert_true(lines <= 2, "%s should fit two rows" % longest)


func test_every_region_name_fits_its_map_node() -> void:
	for id in data().regions:
		var n := String(data().regions[id].get("name", id))
		var rect := WorldMapScreen.node_rect(n, Vector2.ZERO, _font(), 14)
		assert_true(rect.size.x >= _width(n, 14), n)


func test_gear_row_with_a_long_stat_line_wraps() -> void:
	var b := Button.new()
	var lines := UIStyle.fit_row_name(b, "Wandering Sword\nAttack +12, Defense +3, Speed +2, Luck +1", CharacterSheet.GEAR_ROW_AVAIL, 14, 44.0)
	assert_true(lines >= 3)
	assert_false(b.clip_text)
	b.free()
