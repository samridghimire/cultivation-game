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
	assert_eq(int(flags[Guidance.child_hint_key((s[3] as CharacterData).id)]), 100, "not re-stamped before 90 days")
	Guidance.note_child_hint(s[1], s[0], s[2], flags, 190)
	assert_eq(int(flags[Guidance.child_hint_key((s[3] as CharacterData).id)]), 190)
