extends TestCase
## SIM-415: tactics and styles show in the fight log (text only, no rng use).

const BRUTE := {"id": "t_brute", "name": "Test Brute", "style": "brute", "realm": "mortal", "stage": 2, "hp": 300, "attack": 12, "defense": 5}
const PLAIN := {"id": "t_plain", "name": "Plain Foe", "realm": "mortal", "stage": 2, "hp": 300, "attack": 12, "defense": 5}


func _qr3(tactic: String) -> CharacterData:
	var c := new_character()
	c.realm_index = 1
	c.stage = 3
	c.combat_tactic = tactic
	return c


func _log(c: CharacterData, enemy: Dictionary, quiet: bool = false) -> Dictionary:
	return Combat.resolve(c, data(), enemy, seeded_rng(7), [], -1, quiet)


func _count(lines: Array, needle: String) -> int:
	var n := 0
	for l in lines:
		if String(l).contains(needle):
			n += 1
	return n


func test_guard_vs_brute_logs_countered_line_once() -> void:
	var r := _log(_qr3("guard"), BRUTE)
	assert_eq(_count(Array(r["log"]), "Your guard soaks up its charges."), 1)
	assert_true(_count(Array(r["log"]), "from behind your guard") + _count(Array(r["log"]), "at an opening") >= 1)


func test_steady_vs_brute_logs_nothing_extra() -> void:
	var r := _log(_qr3("steady"), BRUTE)
	assert_eq(_count(Array(r["log"]), "soaks up"), 0)
	assert_eq(_count(Array(r["log"]), "guard"), 0)
	assert_eq(_count(Array(r["log"]), "pressing in"), 0)


func test_press_phrase_on_round_one() -> void:
	var r := _log(_qr3("press"), PLAIN)
	assert_true(_count(Array(r["log"]), ", pressing in") >= 1)


func test_quiet_logs_nothing() -> void:
	var r := _log(_qr3("guard"), BRUTE, true)
	assert_eq(Array(r["log"]).size(), 0)


func test_auto_and_steady_match_apart_from_log() -> void:
	var a := _log(_qr3("steady"), PLAIN)
	var b := _log(_qr3("auto"), PLAIN)
	for k in ["rounds", "victory", "player_hp", "enemy_hp"]:
		assert_eq(a[k], b[k])
	assert_eq(Array(a["trace"]).size(), Array(b["trace"]).size())


func test_lines_stay_short() -> void:
	var longest := ""
	for en in data().enemies.values():
		var nm := String(en.get("name", ""))
		if nm.length() > longest.length():
			longest = nm
	var foe := {"id": "t_long", "name": longest, "style": "brute", "realm": "mortal", "stage": 2, "hp": 300, "attack": 12, "defense": 5}
	for t in ["press", "guard"]:
		var r := _log(_qr3(t), foe)
		for l in r["log"]:
			assert_true(String(l).length() <= 120, "line too long: " + String(l))


func test_validation_rejects_bad_phrases() -> void:
	var d := data()
	var saved: Dictionary = d.combat_tactics["press"].duplicate(true)
	d.combat_tactics["press"]["strike_phrases"] = [5]
	d.load_errors.clear()
	d._validate()
	assert_true(d.load_errors.size() > 0)
	d.combat_tactics["press"]["strike_phrases"] = ["x".repeat(41)]
	d.load_errors.clear()
	d._validate()
	assert_true(d.load_errors.size() > 0)
	d.combat_tactics["press"] = saved
	d.load_errors.clear()
