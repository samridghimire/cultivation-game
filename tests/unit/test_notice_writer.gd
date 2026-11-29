extends TestCase
## WU-665: the sect notice letter is signed by the sect's senior living member.


func test_notice_writer_picks_highest_rank_then_id() -> void:
	var a := new_character()
	a.sect = {"id": "azure_cloud_sect", "rank": 1}
	var b := new_character()
	b.sect = {"id": "azure_cloud_sect", "rank": 3}
	var c := new_character()
	c.sect = {"id": "azure_cloud_sect", "rank": 3}
	var d := new_character()
	d.sect = {"id": "azure_cloud_sect", "rank": 5}
	d.alive = false
	var e := new_character()
	e.sect = {"id": "other", "rank": 9}
	var npcs := {"a": a, "c": c, "b": b, "d": d, "e": e}
	assert_eq(Sects.notice_writer(npcs, "azure_cloud_sect"), "b")
	assert_eq(Sects.notice_writer(npcs, "nobody_sect"), "")
	assert_eq(Sects.notice_writer({}, "azure_cloud_sect"), "")
