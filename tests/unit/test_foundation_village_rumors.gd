extends TestCase
## C-603: the Qingshi Foundation happenings and bounties have rumours a Foundation cultivator can hear.

const IDS: Array[String] = [
	"tell_village_fh_family_begs_protection",
	"tell_village_fh_headman_blesses_field",
	"tell_village_fh_childhood_friend_returns",
	"board_moon_ridge_elk_talk",
	"board_market_road_chieftain_talk",
	"board_founders_well_ghost_talk",
]


func test_foundation_hears_each_and_qi_refining_none() -> void:
	var fh := new_character()
	fh.realm_index = 2
	fh.stage = 2
	var qi := new_character()
	qi.realm_index = 1
	var heard := Rumors.eligible(fh, data(), {}, "qingshi_village") as Array
	var heard_qi := Rumors.eligible(qi, data(), {}, "qingshi_village") as Array
	for id: String in IDS:
		assert_true(data().rumors.has(id), "%s exists" % id)
		assert_true(heard.has(id), "%s heard at Foundation" % id)
		assert_false(heard_qi.has(id), "%s not heard at Qi Refining" % id)
		assert_true(String(data().rumors[id]["text"]).length() <= 120, "%s <= 120 chars" % id)


func test_tell_rumours_go_quiet_once_met() -> void:
	var fh := new_character()
	fh.realm_index = 2
	var flags := {"met_village_fh_family_begs_protection": true}
	var heard := Rumors.eligible(fh, data(), flags, "qingshi_village") as Array
	assert_false(heard.has("tell_village_fh_family_begs_protection"))
	assert_true(heard.has("tell_village_fh_headman_blesses_field"))


func test_board_rumours_share_their_bounties_min_stage() -> void:
	for id: String in IDS:
		if not id.begins_with("board_"):
			continue
		var enemy_bounty := id.trim_prefix("board_").trim_suffix("_talk") + "_bounty"
		assert_true(data().bounties.has(enemy_bounty), "%s has bounty %s" % [id, enemy_bounty])
		var b: Dictionary = data().bounties.get(enemy_bounty, {})
		var r: Dictionary = data().rumors[id]
		assert_eq(int(r.get("min_stage", 0)), int(b.get("min_stage", 0)), "%s min_stage matches %s" % [id, enemy_bounty])
