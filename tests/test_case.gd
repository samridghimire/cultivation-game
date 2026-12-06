class_name TestCase
extends RefCounted
## Base class for unit tests. Methods named test_* are run by tests/run_tests.gd.
## Use the assert_* helpers; a test fails if any assertion fails or if the
## engine logs an error while it runs.

var failures: PackedStringArray = []
var _data: GameData


## Fresh copy of the real game data (cached per test file).
func data() -> GameData:
	if _data == null:
		_data = GameData.load_from_dir()
	return _data


## SECT-050: rank 1 of every real sect is won at the outer contest. A test of the promotion-trial machinery
## (trial card, advice, odds, lessons) calls this to give `sect_id`'s rank 1 the old trial again, on `d` only.
## `trial_id` picks another foe (the Azure examiner suits any sect). Returns the trial enemy id. The Azure examiner no longer exists in data/enemies.json, so it is added to `d`.
func give_rank_one_trial(d: GameData, sect_id: String, trial_id: String = "") -> String:
	var trials := {"azure_cloud_sect": "azure_sword_examiner", "blood_lotus_sect": "blood_pit_gladiator", "myriad_treasure_pavilion": "pavilion_vault_guard"}
	var enemy_id: String = trial_id if trial_id != "" else trials[sect_id]
	if enemy_id == "azure_sword_examiner" and not d.enemies.has(enemy_id):
		d.enemies[enemy_id] = {"id": enemy_id, "name": "Azure Cloud Sword Examiner", "description": "An Inner Disciple of the Azure Cloud Sect who tests every candidate's swordwork with a wooden sword that cuts like steel.", "realm": "qi_refining", "stage": 0, "hp": 0, "attack": -1, "defense": 0, "speed": 0, "lethal": false, "power_mult": 0.75, "techniques": ["metal_edge_sword", "wind_step"], "rewards": {}}
	var rank: Dictionary = (d.sects[sect_id] as SectDef).ranks[1]
	rank.erase("by_contest")
	rank["trial"] = enemy_id
	return enemy_id


## Undoes give_rank_one_trial on `d`. Needed whenever `d` is the shared GameState.data, which every later test sees.
func restore_rank_one_contest(d: GameData, sect_id: String) -> void:
	var rank: Dictionary = (d.sects[sect_id] as SectDef).ranks[1]
	rank.erase("trial")
	rank["by_contest"] = true
	d.enemies.erase("azure_sword_examiner")


## Every outcome effects dictionary of `encounter`: its own effects, then each
## choice's effects (W-004c), so content audits see choice rewards too.
func encounter_outcomes(encounter: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = [encounter.get("effects", {})]
	for choice: Dictionary in encounter.get("choices", []):
		out.append(choice.get("effects", {}))
	return out


func seeded_rng(seed_value: int = 12345) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func new_character(seed_value: int = 12345) -> CharacterData:
	return CharacterFactory.create("Tester", data(), seeded_rng(seed_value))


func assert_true(value: bool, message: String = "") -> void:
	if not value:
		_fail("expected true. " + message)


func assert_false(value: bool, message: String = "") -> void:
	if value:
		_fail("expected false. " + message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if typeof(actual) != typeof(expected) and not (_is_number(actual) and _is_number(expected)):
		_fail("expected %s (%s), got %s (%s). %s" % [expected, type_string(typeof(expected)), actual, type_string(typeof(actual)), message])
	elif actual != expected:
		_fail("expected %s, got %s. %s" % [expected, actual, message])


func assert_almost_eq(actual: float, expected: float, tolerance: float = 0.001, message: String = "") -> void:
	if absf(actual - expected) > tolerance:
		_fail("expected %f (+/- %f), got %f. %s" % [expected, tolerance, actual, message])


func assert_gt(actual: Variant, threshold: Variant, message: String = "") -> void:
	if not actual > threshold:
		_fail("expected %s > %s. %s" % [actual, threshold, message])


func _is_number(v: Variant) -> bool:
	return typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT


func _fail(message: String) -> void:
	failures.append(message)
