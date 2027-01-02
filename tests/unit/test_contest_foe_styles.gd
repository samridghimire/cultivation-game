extends TestCase
## C-610: the outer-contest foes each carry a fighting style, and every sect's bouts mix at least two styles.

const STYLES := {
	"azure_outer_novice": "brute", "azure_outer_swordsman": "swift", "azure_outer_senior": "armored",
	"blood_outer_novice": "brute", "blood_outer_reaver": "swift", "blood_outer_pitfighter": "brute",
	"pavilion_outer_clerk": "swift", "pavilion_outer_warden": "armored",
}


func test_outer_contest_foe_styles_pinned() -> void:
	var data := GameData.load_from_dir()
	for id: String in STYLES:
		assert_true(data.enemies.has(id), "%s exists" % id)
		assert_eq(String(data.enemies.get(id, {}).get("style", "")), String(STYLES[id]), "%s style" % id)


func test_each_sect_mixes_styles() -> void:
	var data := GameData.load_from_dir()
	var checked := 0
	for sect_id: String in data.sects:
		var foes: Array = data.sects[sect_id].contest.get("foes", [])
		if foes.is_empty():
			continue
		var seen := {}
		for f in foes:
			seen[String(data.enemies.get(String(f), {}).get("style", ""))] = true
		seen.erase("")
		assert_true(seen.size() >= 2, "%s contest has >= 2 distinct styles" % sect_id)
		checked += 1
	assert_eq(checked, 3, "three sect contests checked")


const INNER_STYLES := {
	"azure_pavilion_warden": "armored", "azure_inner_enforcer": "brute", "azure_inner_champion": "swift",
	"blood_pit_champion": "brute", "grey_fang_alpha": "swift", "blood_inner_reaver_chief": "swift",
	"pavilion_treasure_guardian": "armored", "pavilion_inner_collector": "brute",
}


## C-611: the inner-contest foes carry styles too, and every sect's inner bouts mix at least two.
func test_inner_contest_foe_styles_pinned() -> void:
	var data := GameData.load_from_dir()
	for id: String in INNER_STYLES:
		assert_eq(String(data.enemies.get(id, {}).get("style", "")), String(INNER_STYLES[id]), "%s style" % id)
	var checked := 0
	for sect_id: String in data.sects:
		var foes: Array = data.sects[sect_id].inner_contest.get("foes", [])
		if foes.is_empty():
			continue
		var seen := {}
		for f in foes:
			seen[String(data.enemies.get(String(f), {}).get("style", ""))] = true
		seen.erase("")
		assert_true(seen.size() >= 2, "%s inner contest has >= 2 distinct styles" % sect_id)
		checked += 1
	assert_eq(checked, 3, "three inner contests checked")
