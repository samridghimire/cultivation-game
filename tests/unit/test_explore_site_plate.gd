extends TestCase
## WU-796: an explore place's plate shows whether stories remain (accent), or it rests / is spent (dim).

const Site := preload("res://src/world/interactables/explore_site.gd")


func test_plate_state() -> void:
	assert_eq(Site.plate_state(3, 0), "new")
	assert_eq(Site.plate_state(0, 0), "quiet")
	assert_eq(Site.plate_state(2, 10), "resting")
	assert_eq(Site.plate_state(0, 10), "resting")


func test_plate_text_and_colour_follow_state() -> void:
	var s: Node = Site.new()
	s.display_name = "Old Well"
	s._plate = "new"
	assert_eq(s.label_text(), "Old Well")
	assert_eq(s.label_color(), UIStyle.ACCENT)
	s._plate = "quiet"
	assert_eq(s.label_text(), "Old Well")
	assert_eq(s.label_color(), Site.PLATE_DIM)
	s._plate = "resting"
	assert_eq(s.label_text(), "Old Well (resting)")
	assert_eq(s.label_color(), Site.PLATE_DIM)
	s.free()
