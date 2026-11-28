extends TestCase
## WU-661: the outing notice letter's Join / Travel button.


func _member() -> CharacterData:
	var d := data()
	var c := new_character()
	var sect_id := ""
	for id: String in d.sects:
		if not (d.sects[id] as SectDef).outing.is_empty():
			sect_id = id
			break
	c.sect = {"id": sect_id, "rank": 0, "contribution": 0}
	return c


func _open_day(c: CharacterData) -> int:
	return int(Sects.outing_def(c, data())["day_min"]) + 360 * 2


func test_action_none_outside_window() -> void:
	var c := _member()
	var home := Sects.home_region(data(), String(c.sect["id"]))
	assert_eq(Sects.outing_letter_action(c, data(), 360 * 2, home)["kind"], "")  # day 0 of the year: no notice yet
	assert_eq(Sects.outing_letter_action(c, data(), _open_day(c) + 100, home)["kind"], "")  # window over


func test_join_at_hall_and_travel_away() -> void:
	var c := _member()
	var home := Sects.home_region(data(), String(c.sect["id"]))
	assert_eq(Sects.outing_letter_action(c, data(), _open_day(c), home)["kind"], "join")
	var away := ""
	for rid: String in data().regions:
		if rid != home and Guidance.route_days(c, data(), rid, home) >= 1:
			away = rid
			break
	if away != "":
		var a := Sects.outing_letter_action(c, data(), _open_day(c), away)
		assert_eq(a["kind"], "travel")
		assert_eq(a["region"], home)
	c.sect["outing_year"] = Calendar.year_of(_open_day(c))
	assert_eq(Sects.outing_letter_action(c, data(), _open_day(c), home)["kind"], "")


func test_card_button() -> void:
	var card := LetterCard.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(card)
	card.open_notice("Notice.", {"kind": "travel", "region": "x", "days": 1})
	assert_true(card.outing_button().visible)
	assert_eq(card.outing_button().text, "Travel to the hall (1 day)")
	card.close()
	card.open_notice("Notice.", {"kind": "join", "region": "x", "days": 0})
	assert_eq(card.outing_button().text, "Join the outing")
	card.close()
	card.open_notice("Notice.", {"kind": "", "region": "", "days": 0})
	assert_false(card.outing_button().visible)
	card.close()
	card.open("xiao_ling", "Xiao Ling", "Hi.")
	assert_false(card.outing_button().visible)
	card.queue_free()


## Review: the notice arrives 14 days before the window, so away from the hall it already offers the road there.
func test_travel_during_notice() -> void:
	var c := _member()
	var home := Sects.home_region(data(), String(c.sect["id"]))
	var notice_day := _open_day(c) - 7
	assert_eq(Sects.outing_phase(c, data(), notice_day), "notice")
	assert_eq(Sects.outing_letter_action(c, data(), notice_day, home)["kind"], "", "at the hall: nothing to join yet")
	for rid: String in data().regions:
		if rid != home and Guidance.route_days(c, data(), rid, home) >= 1:
			assert_eq(Sects.outing_letter_action(c, data(), notice_day, rid)["kind"], "travel")
			break
