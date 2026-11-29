extends TestCase
## WU-671: coming_up_event, the calendar's year-end/outing entries and CalendarScreen.open_on.


func _disciple() -> CharacterData:
	var c := new_character()
	c.spiritual_roots = {"fire": 80}
	c.realm_index = 1
	Sects.join(c, data(), "azure_cloud_sect")
	c.sect["reported"] = true
	return c


func test_event_matches_line() -> void:
	var c := _disciple()
	var day := int(Sects.year_end_def(c, data())["day_min"]) - 12
	c.sect["lecture_month"] = Sects._month_index(day)
	var ev := Guidance.coming_up_event(c, data(), {}, {}, "azure_peak", day)
	assert_false(ev.is_empty())
	assert_eq(int(ev["day"]), day + int(ev["days"]))
	assert_eq(String(ev["line"]), Guidance.coming_up_hint(c, data(), {}, {}, "azure_peak", day))
	assert_true(String(ev["text"]).contains("year-end"))


func test_event_empty_for_rogue_far() -> void:
	var rogue := new_character()
	rogue.realm_index = 1
	var ev := Guidance.coming_up_event(rogue, data(), {}, {}, "azure_peak", 10)
	assert_true(ev.is_empty() or int(ev["days"]) <= Guidance.COMING_UP_DAYS)


func _kinds(c: CharacterData, start: int, span: int) -> Array:
	var out: Array = []
	for e: Dictionary in VillageCalendar.upcoming(data(), {}, {}, [], "azure_peak", start, span, c):
		out.append(e["kind"])
	return out


func test_calendar_lists_year_end_and_outing() -> void:
	var c := _disciple()
	var ye := int(Sects.year_end_def(c, data())["day_min"])
	var ou := int(Sects.outing_def(c, data())["day_min"])
	assert_true(_kinds(c, ye - 5, 30).has("year_end"))
	assert_true(_kinds(c, ou - 5, 30).has("outing"))
	assert_false(_kinds(new_character(), ye - 5, 30).has("year_end"))
	c.sect["year_end_year"] = Calendar.year_of(ye)
	assert_false(_kinds(c, ye - 5, 30).has("year_end"))
	c.sect["outing_year"] = Calendar.year_of(ou)
	assert_false(_kinds(c, ou - 5, 30).has("outing"))


func test_open_on_far_day() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	gs.pending_event = ""
	var screen := CalendarScreen.new()
	root.add_child(screen)
	var target: int = GameClock.total_days + 45
	screen.open_on(target)
	for i in 3:
		await (Engine.get_main_loop() as SceneTree).process_frame
	var grid := screen.get("_grid") as GridContainer
	var cell := grid.find_child("Day_%d" % Calendar.day_of(target), false, false) as Button
	var owner := (Engine.get_main_loop() as SceneTree).root.gui_get_focus_owner()
	assert_true(cell != null and cell.has_focus(), "the target day is focused: off %s tgt %s want %d owner %s vis %s" % [screen.get("_offset"), screen.get("_target_day"), Calendar.day_of(target), owner.name if owner else "none", screen.visible])
	screen.queue_free()
