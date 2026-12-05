extends TestCase
## C-461: the marsh's third friend, Carver Ku, has the full friend shape.

const KEYS := ["year_end_lines", "spar_lines", "outing_lines", "meditation_lines", "news_lines", "congrats_reply",
	"letter_thanks_lines", "tend_lines", "drop_by_lines", "lend_lines", "call_lines", "activity",
	"player_birthday_gift", "player_birthday_line", "birthday", "birthday_line", "lessons",
	"spots", "likes", "dislikes", "dialogue"]


func test_carver_ku_is_complete() -> void:
	var d: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	assert_eq(d.load_errors.size(), 0, str(d.load_errors))
	var npc: Dictionary = d.npcs["carver_ku"]
	assert_eq(String(npc["region"]), "withered_bone_marsh")
	for k: String in KEYS:
		assert_true(npc.has(k), "carver_ku has %s" % k)
	assert_eq((npc["lessons"] as Array).size(), 2)
	var scenes := 0
	for s: Dictionary in d.scenes:
		if String(s["npc"]) == "carver_ku":
			scenes += 1
	assert_true(scenes >= 1, "friend scenes")
	assert_true(d.dialogues.has("carver_ku"))
