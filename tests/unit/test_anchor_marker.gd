extends TestCase
## GFX-307: the anchor diamond stays near the place's art.


func test_small_place_uses_the_corner() -> void:
	assert_eq(Interactable.anchor_marker_offset(Vector2(80, 60)), Vector2(38, -28))


func test_big_place_is_capped() -> void:
	assert_eq(Interactable.anchor_marker_offset(Vector2(180, 90)), Vector2(44, -34))


func test_help_explains_the_diamond() -> void:
	var found := false
	for page: Dictionary in GameData.load_from_dir().help_pages:
		for line in page.get("body", []):
			if String(line).contains("gold diamond"):
				found = true
	assert_true(found)
