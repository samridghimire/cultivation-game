extends TestCase
## SIM-445: every craft with paid jobs offers a rank-0, item-free job at a giver in the start region.


func test_every_craft_has_a_day_one_job_in_the_start_region() -> void:
	var contexts := {}
	for g: Dictionary in Earnings.deed_givers(data(), data().start_region, {}, 0):
		contexts[String(g["context"])] = true
	var crafts := {}
	for deed: Dictionary in data().deeds.values():
		var need: Variant = deed.get("requires", {}).get("profession", null)
		if need is Dictionary:
			crafts[String(need.get("id", ""))] = false
	assert_true(crafts.size() >= 6, "the six crafts have jobs")
	for deed: Dictionary in data().deeds.values():
		var req: Dictionary = deed.get("requires", {})
		var need: Variant = req.get("profession", null)
		if need is Dictionary and int(need.get("min_rank", 0)) == 0 and not req.has("items") and contexts.has(String(deed["context"])):
			crafts[String(need["id"])] = true
	for id: String in crafts:
		assert_true(crafts[id], "%s has a rank-0, item-free job at a Qingshi giver" % id)
