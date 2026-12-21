extends TestCase
## QA-293: sect bookkeeping keys survive to_dict/from_dict (the long-save sim found lecture_gift_taken dropped on load).


func test_lecture_gift_taken_round_trips() -> void:
	var c := new_character()
	c.sect = {"id": "myriad_treasure_pavilion", "rank": 1, "contribution": 5, "lecture_gift_taken": true}
	var back := CharacterData.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	assert_true(bool(back.sect.get("lecture_gift_taken", false)), "gift stays taken after load")


func test_trial_losses_round_trip() -> void:
	var c := new_character()
	c.sect = {"id": "myriad_treasure_pavilion", "rank": 1, "contribution": 5, "trial_losses": 2}
	var back := CharacterData.from_dict(JSON.parse_string(JSON.stringify(c.to_dict())))
	assert_eq(int(back.sect.get("trial_losses", 0)), 2)
