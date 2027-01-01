extends TestCase
## SIM-427: Sects.contest_stakes / stakes_line, what is at stake before the next bout.


func _member(sect_id: String, rank: int = 0) -> CharacterData:
	var c := CharacterFactory.create("Staker", data(), seeded_rng(11))
	c.realm_index = 1
	c.sect = {"id": sect_id, "rank": rank, "contribution": 0, "reported": true}
	return c


func test_after_round_one() -> void:
	var d := data()
	var c := _member("blood_lotus_sect")
	var prizes: Array = (d.sects["blood_lotus_sect"] as SectDef).contest["prizes"]
	var st := Sects.contest_stakes(c, d, {"index": 1, "won": 1, "kind": "outer"})
	assert_eq(int(st["round"]), 2)
	assert_eq(int(st["banked_stones"]), int(prizes[0]["spirit_stones"]))
	assert_eq(int(st["banked_contribution"]), int(prizes[0]["contribution"]))
	assert_eq(int(st["next_stones"]), int(prizes[1]["spirit_stones"]))
	assert_eq(int(st["next_contribution"]), int(prizes[1]["contribution"]))
	assert_false(bool(st["champion"]))
	assert_eq(Sects.stakes_line(st), "Round 2 of 3. Won so far: 15 stones, 10 contribution. Next win: +30 stones, +20 contribution.")


func test_last_round_names_rank() -> void:
	var d := data()
	var st := Sects.contest_stakes(_member("blood_lotus_sect"), d, {"index": 2, "won": 2, "kind": "outer"})
	assert_true(bool(st["champion"]))
	assert_eq(st["rank_on_win"], "Blood Disciple")
	var line := Sects.stakes_line(st)
	assert_true(line.length() <= 120, line)
	assert_true(line.contains("champion"), line)
	assert_true(line.contains("Blood Disciple") or line.length() > 90, line)


func test_fresh_run_banks_nothing() -> void:
	var st := Sects.contest_stakes(_member("blood_lotus_sect"), data(), {"index": 0, "won": 0, "kind": "outer"})
	assert_eq(int(st["banked_stones"]), 0)
	assert_eq(int(st["banked_contribution"]), 0)
	assert_eq(int(st["round"]), 1)


func test_inner_contest_prizes() -> void:
	var d := data()
	var c := _member("blood_lotus_sect", 2)
	var prizes: Array = (d.sects["blood_lotus_sect"] as SectDef).inner_contest["prizes"]
	var st := Sects.contest_stakes(c, d, {"index": 1, "won": 1, "kind": "inner"})
	assert_eq(int(st["banked_stones"]), int(prizes[0]["spirit_stones"]))
	assert_eq(int(st["next_stones"]), int(prizes[1]["spirit_stones"]))


func test_no_run() -> void:
	assert_eq(Sects.contest_stakes(_member("blood_lotus_sect"), data(), {}), {})
	assert_eq(Sects.stakes_line({}), "")
