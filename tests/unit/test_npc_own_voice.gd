extends TestCase
## C-493: every named NPC speaks their own thanks_line and festival_memory_line instead of the generic fallback.


func test_every_named_npc_has_own_lines() -> void:
	var d := data()
	for id: String in d.npcs:
		var n: Dictionary = d.npcs[id]
		var thanks := String(n.get("thanks_line", ""))
		assert_true(thanks != "" and thanks.length() <= 120, "%s has a thanks_line <= 120 chars" % id)
		var mem := String(n.get("festival_memory_line", ""))
		assert_true(mem != "" and mem.length() <= 140, "%s has a festival_memory_line <= 140 chars" % id)


func test_azure_peak_friends_like_festival_stall_items() -> void:
	var d := data()
	for id: String in ["swordsman_yun", "hermit_gu", "disciple_bai", "patriarch_lin", "hermit_zhi"]:
		var likes: Dictionary = d.npcs[id].get("festival_likes", {})
		assert_true(not likes.is_empty(), "%s has festival_likes" % id)
		for fid: String in likes:
			assert_true(fid in ["qingming_festival", "double_ninth_festival"], "%s: %s is an Azure Peak festival" % [id, fid])
