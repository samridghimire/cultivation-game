extends TestCase
## QA-303: item and enemy plurals honour the data's `plural` field and never come out as "needlesses".


func _gdata() -> GameData:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data


func _bad(singular: String, plural: String) -> bool:
	var s := singular.to_lower()
	var p := plural.to_lower()
	if p.ends_with("sses") and not s.ends_with("ss"):
		return true
	if p.ends_with("eses") and not s.ends_with("es") and not s.ends_with("se"):
		return true
	return p.ends_with("ssesses") or p.ends_with("eses") and s.ends_with("s") and not s.ends_with("ss") and not s.ends_with("es")


func test_item_plurals() -> void:
	var d := _gdata()
	for id: String in d.items:
		var item: Dictionary = d.items[id]
		var got := Items.item_plural(d, id, 2)
		if item.has("plural"):
			assert_eq(got, String(item["plural"]), id)
		assert_false(_bad(String(item.get("name", id)), got), "%s -> %s" % [id, got])


func test_enemy_plurals() -> void:
	var d := _gdata()
	for id: String in d.enemies:
		var e: Dictionary = d.enemies[id]
		var got := Combat.enemy_plural(d, id, 2)
		if e.has("plural"):
			assert_eq(got, String(e["plural"]), id)
		assert_false(_bad(String(e.get("name", id)), got), "%s -> %s" % [id, got])
		assert_eq(Combat.enemy_plural(d, id, 1), String(e.get("name", id)))


func test_spoils_noun_uses_item_plural() -> void:
	var d := _gdata()
	for id: String in d.enemies:
		for item_id: Variant in d.enemies[id].get("rewards", {}).get("items", {}):
			if String(item_id) == "spirit_stone":
				continue
			assert_eq(Wildlife.spoils_noun(d, id), Items.item_plural(d, String(item_id), 2).to_lower())
			break


func test_ridge_spring_clause() -> void:
	var d := _gdata()
	var found := false
	for day in range(0, 120):
		if Calendar.season_of(day) != "Spring":
			continue
		var text := Wildlife.season_clause(d, "myriad_peaks_ridge", day)
		if text != "":
			assert_false(text.contains("sses") or text.contains("eses"), text)
			found = true
			break
	assert_true(found, "ridge has a spring clause")
