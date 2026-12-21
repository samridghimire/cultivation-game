extends TestCase
## WU-758: a stall's plate hangs under its counter first; a building whose plate would collide with it yields.

const MERCHANT_SCRIPT := preload("res://src/world/interactables/merchant.gd")
const VIEW := Rect2(0, 0, 1280, 800)


func test_stall_plate_keeps_its_spot_against_a_building_below() -> void:
	var stall: Interactable = MERCHANT_SCRIPT.new()
	stall.display_name = "Night Market Stall"
	stall.size = Vector2(80, 60)
	stall.position = Vector2(620, 320)
	var hall := Interactable.new()
	hall.display_name = "Sect Envoy Hall"
	hall.size = Vector2(160, 110)
	hall.position = Vector2(600, 450)
	var nodes: Array = [hall, stall]  # the building is listed first: it must still not push the stall's plate
	Interactable.spread_on_screen(nodes, VIEW, [] as Array[Rect2], Vector2(100, 100))
	assert_eq(stall.screen_lift, 0.0, "the stall's plate stays under its counter")
	assert_false(stall.drawn_label_rect(VIEW).intersects(Rect2(hall.position - hall.size / 2.0, hall.size)), "and off the hall's roof")
	stall.free()
	hall.free()
