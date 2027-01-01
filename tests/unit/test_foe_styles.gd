extends TestCase
## C-601: the early foes carry a fighting style (SIM-398), and the first-hour foes stay
## as winnable for a typical player as before the styles went on.

const Balance := preload("res://tests/sim/combat_balance.gd")
const BRUTE: Array[String] = ["wild_boar", "mountain_bandit", "iron_back_boar", "old_tusker_boar", "tuskers_sow_boar", "bandit_lord", "blood_pit_gladiator", "drunk_bully_disciple", "stone_hide_boar_king", "scarred_old_tusker", "iron_horn_rhino", "thunder_horn_ram", "cracked_horn_ram", "mist_crowned_tiger", "bandit_chieftain", "moon_ridge_elk"]
const SWIFT: Array[String] = ["ridge_crow_flock", "thicket_monkey_troop", "mist_wolf", "young_mist_wolf", "verdant_wolf", "den_wolf", "hill_dog", "mist_fox", "azure_crane", "cloud_crane", "cloud_crane_mate", "marsh_eel", "mist_python", "blood_eyed_wolf", "gaunt_blood_wolf", "grey_fang_alpha", "mist_shrouded_leopard", "flame_tailed_fox", "cloud_eagle", "ice_soul_spider", "broken_crown_crane"]
const ARMORED: Array[String] = ["quillback_porcupine", "moss_back_ape", "stone_ape", "grave_guardian_ape", "bog_king_toad", "bog_prince_toad", "marsh_corpse_puppet", "pavilion_vault_guard", "bronze_corpse_puppet", "old_bog_king_toad", "mire_scale_caiman", "cave_guardian", "corpse_refiner_puppets"]
## Foes met in the first hour: a typical player entering their realm still wins at least this often.
const FIRST_HOUR: Array[String] = ["wild_boar", "mountain_bandit", "mist_fox", "young_mist_wolf"]
const FIRST_HOUR_MIN := 0.9


func _check(ids: Array[String], style: String) -> void:
	var data := GameData.load_from_dir()
	for id in ids:
		assert_true(data.enemies.has(id), "%s exists" % id)
		var got := String(data.enemies.get(id, {}).get("style", ""))
		assert_eq(got, style, "%s has style %s" % [id, style])
		assert_true(data.combat_styles.has(got), "%s style is defined" % id)


func test_brute_foes() -> void:
	_check(BRUTE, "brute")


func test_swift_foes() -> void:
	_check(SWIFT, "swift")


func test_armored_foes() -> void:
	_check(ARMORED, "armored")


func test_first_hour_foes_stay_winnable() -> void:
	var data := GameData.load_from_dir()
	var seen := {}
	for a: Dictionary in Balance.appearances(data):
		var id := String(a["enemy"])
		if not FIRST_HOUR.has(id) or seen.has(id):
			continue
		seen[id] = true
		var r := Balance.rate(data, a, 100)
		assert_true(float(r["entry"]) >= FIRST_HOUR_MIN, "%s entry odds %s" % [id, r["entry"]])
	assert_eq(seen.size(), FIRST_HOUR.size(), "every first-hour foe has an appearance")
