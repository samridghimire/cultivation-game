extends TestCase
## GUIDE-310: once the lecture is a routine, a never-done "first" line takes its slot on the Next steps card.

const LECTURE := "Lecture at the hall: 2 days."
const FRIEND := "Make a friend: lend Wei a hand (favor 3/40)."
const SPAR := "Lin (rival) here would spar with you."
const HOME := "Home to Qingshi (3 days): news."


func _char(lectures: int) -> CharacterData:
	var c := CharacterFactory.create("Firsts", data(), seeded_rng(3))
	LifeStats.add(c, "lectures_attended", lectures)
	return c


func _list() -> PackedStringArray:
	return PackedStringArray(["Goal: reach Qi 3.", LECTURE, "Sell herbs.", FRIEND, SPAR, HOME])


func test_few_lectures_unchanged() -> void:
	var c := _char(0)
	assert_eq(Guidance._firsts_over_repeats(_list(), c, 0, LECTURE), _list())


func test_routine_lecture_yields_slot_and_rotates() -> void:
	var c := _char(3)
	var seen := {}
	for week in 3:
		var out := Guidance._firsts_over_repeats(_list(), c, week * 7, LECTURE)
		assert_eq(out.size(), 6)
		assert_true(out.has(LECTURE), "lecture stays in the list")
		assert_eq(out[1] == LECTURE, false, "lecture moved off slot 2")
		assert_eq(out[2], LECTURE, "lecture goes right after")
		seen[out[1]] = true
	assert_eq(seen.size(), 3, "friend, spar and home each seen")


func test_spar_not_candidate_when_absent() -> void:
	var c := _char(3)
	var list := PackedStringArray(["Goal.", LECTURE, "Sell.", FRIEND])
	var out := Guidance._firsts_over_repeats(list, c, 7, LECTURE)
	assert_eq(out[1], FRIEND)


func test_breakthrough_line_stays_first() -> void:
	var c := _char(3)
	var list := PackedStringArray(["You are ready to break through.", LECTURE, "Sell.", FRIEND])
	var out := Guidance._firsts_over_repeats(list, c, 0, LECTURE)
	assert_eq(out[0], "You are ready to break through.")
	assert_eq(out[1], FRIEND)


func test_no_day_returns_unchanged() -> void:
	var c := _char(3)
	assert_eq(Guidance._firsts_over_repeats(_list(), c, -1, LECTURE), _list())


## SIM-073: a breakthrough you can attempt now sits below the urgent block and above season, home, friend and lecture lines.
func test_breakthrough_leads_over_season_and_home_lines() -> void:
	var list := PackedStringArray(["Practise Iron Fist.", "Season task: Hunt a Wild Boar.", "Home to Qingshi (10 days): task.", "You are ready to break through to Foundation (42% chance)."])
	var out := Guidance._breakthrough_leads(list, "")
	assert_eq(out[0], "You are ready to break through to Foundation (42% chance).")
	assert_eq(out.size(), 4)


func test_breakthrough_stays_below_injuries_and_report() -> void:
	var list := PackedStringArray(["Treat your injuries: rest.", "Report to the hall.", "Season task: x.", "You are ready to break through to Foundation (42% chance)."])
	var out := Guidance._breakthrough_leads(list, "Report to the hall.")
	assert_eq(out[2], "You are ready to break through to Foundation (42% chance).")
	assert_eq(out[0], "Treat your injuries: rest.")
	assert_eq(Guidance._breakthrough_leads(PackedStringArray(["a", "b"]), ""), PackedStringArray(["a", "b"]))
