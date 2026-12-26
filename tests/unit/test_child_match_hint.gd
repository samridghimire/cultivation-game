extends TestCase
## SIM-344: the hint card names a match for a grown, unmarried child.


func _setup(age: int = 18) -> Array:
	var d := data()
	var p := new_character()
	p.add_item("spirit_stone", 100)
	var npcs := {}
	var kid := Npcs.spawn(npcs, d, seeded_rng(3), {"age_years": age, "region": "qingshi_village", "gender": "male"})
	kid.parents = [p.id]
	kid.spiritual_roots = {}  # no sect line
	kid.training = {"assignment": "busy"}  # no training line
	p.children.append(kid.id)
	Npcs.spawn(npcs, d, seeded_rng(4), {"age_years": 20, "region": "qingshi_village", "gender": "female"})
	return [d, p, npcs, kid]


func test_shown_with_candidates_and_gift() -> void:
	var s := _setup()
	var line := Guidance.child_training_hint(s[1], s[0], s[2], {}, 100)
	assert_true(line.contains("is of age and unmarried"), line)
	assert_true(line.contains("[F]") and line.contains("gift 30 stones"), line)
	assert_true(line.contains("1 candidates in"), line)


func test_broke_wording() -> void:
	var s := _setup()
	(s[1] as CharacterData).inventory.erase("spirit_stone")
	var line := Guidance.child_training_hint(s[1], s[0], s[2], {}, 100)
	assert_true(line.ends_with("once you hold 30 spirit stones."), line)


func test_hidden_when_married_or_under_age() -> void:
	var s := _setup()
	var kid: CharacterData = s[3]
	kid.spouses = ["x"]
	s[2]["x"] = CharacterData.new()
	assert_false(Guidance.child_training_hint(s[1], s[0], s[2], {}, 100).contains("unmarried"))
	var y := _setup(10)
	assert_false(Guidance.child_training_hint(y[1], y[0], y[2], {}, 100).contains("unmarried"))


func test_cooldown_ninety_days() -> void:
	var s := _setup()
	var flags := {}
	Guidance.note_child_hint(s[1], s[0], s[2], flags, 100)
	assert_true(Guidance.child_training_hint(s[1], s[0], s[2], flags, 105).contains("unmarried"))
	assert_eq(Guidance.child_training_hint(s[1], s[0], s[2], flags, 150), "", "quiet after shown window")
	Guidance.note_child_hint(s[1], s[0], s[2], flags, 150)
	assert_eq(int(flags[Guidance.child_hint_kind_key((s[3] as CharacterData).id, "match")]), 100, "not re-stamped before 90 days")
	Guidance.note_child_hint(s[1], s[0], s[2], flags, 190)
	assert_eq(int(flags[Guidance.child_hint_kind_key((s[3] as CharacterData).id, "match")]), 190)


## SIM-353: the sect line, once ignored, goes quiet and the match line gets the card.
func test_sect_and_match_lines_rotate() -> void:
	var s := _setup()
	(s[3] as CharacterData).spiritual_roots = {"fire": 60}
	var flags := {}
	var first := Guidance.child_training_hint(s[1], s[0], s[2], flags, 0)
	assert_true(first.contains("could join the"), first)
	Guidance.note_child_hint(s[1], s[0], s[2], flags, 0)
	assert_true(Guidance.child_training_hint(s[1], s[0], s[2], flags, 5).contains("could join the"), "still showing")
	assert_true(Guidance.child_training_hint(s[1], s[0], s[2], flags, 10).contains("unmarried"), "match line while the sect line is quiet")
	Guidance.note_child_hint(s[1], s[0], s[2], flags, 10)
	assert_true(Guidance.child_training_hint(s[1], s[0], s[2], flags, 12).contains("unmarried"))
	assert_true(Guidance.child_training_hint(s[1], s[0], s[2], flags, 30).contains("could join the"), "sect line back after its cooldown")
	assert_eq(Guidance.child_training_hint(s[1], s[0], s[2], flags, 25), "", "both quiet: nothing on the card")


func test_no_clock_returns_the_first_pick() -> void:
	var s := _setup()
	(s[3] as CharacterData).spiritual_roots = {"fire": 60}
	var flags := {Guidance.child_hint_kind_key((s[3] as CharacterData).id, "sect"): 0}
	assert_true(Guidance.child_training_hint(s[1], s[0], s[2], flags, -1).contains("could join the"))


func test_old_save_stamp_counts_for_the_first_line() -> void:
	var s := _setup()
	(s[3] as CharacterData).spiritual_roots = {"fire": 60}
	var id := (s[3] as CharacterData).id
	var flags := {Guidance.child_hint_key(id): 99}
	assert_true(Guidance.child_training_hint(s[1], s[0], s[2], flags, 100).contains("could join the"), "shown a day ago: still showing")
	Guidance.note_child_hint(s[1], s[0], s[2], flags, 100)
	assert_false(flags.has(Guidance.child_hint_kind_key(id, "sect")), "not re-stamped")
	flags = {Guidance.child_hint_key(id): 85}
	assert_true(Guidance.child_training_hint(s[1], s[0], s[2], flags, 100).contains("unmarried"), "sect line quiet by the old stamp")
	Guidance.note_child_hint(s[1], s[0], s[2], flags, 100)
	assert_true(flags.has(Guidance.child_hint_kind_key(id, "match")))
