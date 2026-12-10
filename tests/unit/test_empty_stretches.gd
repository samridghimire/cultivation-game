extends TestCase
## SIM-106: the empty-stretch finder of the first-hour sim.

const FirstHour := preload("res://tests/sim/first_hour.gd")


func _row(day: int, novel: Array, acted: String = "spar") -> Dictionary:
	return {"day": day, "novel": novel, "acted": acted, "line": "Spar with Hunter Ma 3/9"}


func test_finds_stretch_of_seven_plus_days() -> void:
	var rows: Array[Dictionary] = [_row(0, ["place"]), _row(7, []), _row(14, []), _row(21, ["fight won"]), _row(25, [])]
	var out := FirstHour.empty_stretch_rows(rows)
	assert_eq(out.size(), 1, "one stretch")
	assert_eq(int(out[0]["from"]), 0)
	assert_eq(int(out[0]["to"]), 14)
	assert_eq(int(out[0]["days"]), 14)
	assert_eq(int(out[0]["acts"]["spar"]), 2)


func test_short_gap_is_not_a_stretch() -> void:
	var rows: Array[Dictionary] = [_row(0, ["place"]), _row(7, ["technique"]), _row(13, [])]
	assert_true(FirstHour.empty_stretch_rows(rows).is_empty(), "a week with nothing new is not a stretch")
