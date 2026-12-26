extends TestCase
## SIM-340: a child in a sect writes home once a year.


func _setup() -> Array:
	var d := data()
	var c := new_character()
	var kid := CharacterData.new()
	kid.id = "kid"
	kid.name = "Kid"
	kid.age_days = 14 * Calendar.DAYS_PER_YEAR
	var sect_id: String = d.sects.keys()[0]
	Sects.npc_join(kid, d, sect_id)
	c.children.append("kid")
	return [d, c, {"kid": kid}, kid]


func test_letter_once_per_year_names_rank_and_realm() -> void:
	var s := _setup()
	var flags := {}
	Children.record_sect_join(flags, s[3], 100)
	assert_eq(Children.sect_letters(s[1], s[2], s[0], flags, 300).size(), 0, "not yet a year")
	var out := Children.sect_letters(s[1], s[2], s[0], flags, 100 + Calendar.DAYS_PER_YEAR)
	assert_eq(out.size(), 1)
	assert_true(String(out[0]["text"]).contains("Kid writes from the"))
	assert_true(String(out[0]["text"]).contains("now"))
	assert_eq(Children.sect_letters(s[1], s[2], s[0], flags, 100 + Calendar.DAYS_PER_YEAR + 5).size(), 0, "once")


func test_rank_gain_is_named_and_survives_round_trip() -> void:
	var s := _setup()
	var flags := {}
	Children.record_sect_join(flags, s[3], 0)
	Children.sect_letters(s[1], s[2], s[0], flags, Calendar.DAYS_PER_YEAR)
	s[3].sect["rank"] = 1
	var copy: Dictionary = JSON.parse_string(JSON.stringify(flags))
	var out := Children.sect_letters(s[1], s[2], s[0], copy, 2 * Calendar.DAYS_PER_YEAR)
	assert_eq(out.size(), 1)
	assert_true(String(out[0]["text"]).contains("assed the trial"), out[0]["text"])


func test_dead_or_expelled_child_sends_nothing() -> void:
	var s := _setup()
	var flags := {}
	Children.record_sect_join(flags, s[3], 0)
	s[3].alive = false
	assert_eq(Children.sect_letters(s[1], s[2], s[0], flags, Calendar.DAYS_PER_YEAR).size(), 0)
	s[3].alive = true
	Sects.leave(s[3])
	assert_eq(Children.sect_letters(s[1], s[2], s[0], flags, Calendar.DAYS_PER_YEAR).size(), 0)


func test_child_already_in_a_sect_from_an_old_save_starts_writing() -> void:
	var s := _setup()
	var flags := {}
	assert_eq(Children.sect_letters(s[1], s[2], s[0], flags, 500).size(), 0, "no join day yet")
	assert_eq(int(flags.get("sect_join_kid", -1)), 500, "join day backfilled")
	assert_eq(Children.sect_letters(s[1], s[2], s[0], flags, 500 + Calendar.DAYS_PER_YEAR).size(), 1)
