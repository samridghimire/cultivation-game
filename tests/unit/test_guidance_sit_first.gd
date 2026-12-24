extends TestCase
## SIM-309: the "Meditate beside <friend>" line replaces a top meditation line, or ranks right below the first line.

const SIT := "Meditate beside Mo at the Hall: +10% qi for 7 days"


func test_sit_replaces_a_top_meditation_line() -> void:
	var out := Guidance._sit_beats_meditation(PackedStringArray(["Meditate at the Hall: about 9 days to Layer 3.", "Gather herbs here", SIT]))
	assert_eq(out, PackedStringArray([SIT, "Gather herbs here"]))


func test_sit_goes_second_below_a_lecture_line() -> void:
	var out := Guidance._sit_beats_meditation(PackedStringArray(["Attend the lecture at the Hall", "Gather herbs here", "Reach Layer 3: meditate", SIT]))
	assert_eq(out[0], "Attend the lecture at the Hall")
	assert_eq(out[1], SIT)
	assert_eq(out.size(), 4)


func test_no_sit_line_changes_nothing() -> void:
	var lines := PackedStringArray(["Meditate at the Hall: about 9 days.", "Gather herbs here"])
	assert_eq(Guidance._sit_beats_meditation(lines), lines)
