extends TestCase
## GFX-305: labels are drawn by default; only the screenshot flag (or the oath) suppresses them.

func test_labels_not_suppressed_by_default() -> void:
	assert_false(Interactable.labels_suppressed)
	var n := Interactable.new()
	n.display_name = "Test Place"
	assert_true(n.label_drawn())
	Interactable.labels_suppressed = true
	assert_false(n.label_drawn())
	Interactable.labels_suppressed = false
	n.free()


## WU-828: a dim-backdrop dialogue hides every plate; the arrival banner hides a place plate that repeats its title.
func test_dimmed_and_arrival_title_hide_plates() -> void:
	var n := Interactable.new()
	n.display_name = "Azure Peak"
	assert_true(n.label_drawn())
	Interactable.hidden_place_text = "Azure Peak"
	assert_false(n.label_drawn())
	n.display_name = "Hermit Forge"
	assert_true(n.label_drawn())
	Interactable.hidden_place_text = ""
	Interactable.labels_dimmed = true
	assert_false(n.label_drawn())
	Interactable.labels_dimmed = false
	assert_true(n.label_drawn())
	n.free()
