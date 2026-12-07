extends TestCase
## C-474: Hermit Zhi and Brother Heng are full friends: lessons that resolve, unique birthdays.

const KEYS := ["birthday", "birthday_line", "player_birthday_line", "attributes", "diligence", "activity",
	"spar_lines", "meditation_lines", "news_lines", "congrats_reply", "letter_thanks_lines", "lessons"]


func test_zhi_and_heng_are_complete() -> void:
	var d: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	assert_eq(d.load_errors.size(), 0, str(d.load_errors))
	for id: String in ["hermit_zhi", "brother_heng"]:
		var npc: Dictionary = d.npcs[id]
		for k: String in KEYS:
			assert_true(npc.has(k), "%s has %s" % [id, k])
		for l: Dictionary in npc["lessons"]:
			var fx: Dictionary = l["effects"]
			if fx.has("learn_technique"):
				assert_true(d.techniques.has(String(fx["learn_technique"])), "%s lesson technique resolves" % id)


func test_birthdays_clash_with_no_other_npc() -> void:
	var d: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	for id: String in ["hermit_zhi", "brother_heng"]:
		var bd: Dictionary = d.npcs[id]["birthday"]
		for other: String in d.npcs:
			if other == id or not (d.npcs[other] as Dictionary).has("birthday"):
				continue
			var ob: Dictionary = d.npcs[other]["birthday"]
			assert_false(int(ob["month"]) == int(bd["month"]) and int(ob["day"]) == int(bd["day"]), "%s clashes with %s" % [id, other])
