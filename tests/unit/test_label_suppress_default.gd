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
