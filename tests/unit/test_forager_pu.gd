extends TestCase
## C-460: the Misty Forest's third friend, Forager Pu, has the full friend shape.

const KEYS := ["year_end_lines", "spar_lines", "outing_lines", "meditation_lines", "news_lines", "congrats_reply",
	"letter_thanks_lines", "tend_lines", "drop_by_lines", "lend_lines", "call_lines", "activity",
	"player_birthday_gift", "player_birthday_line", "birthday", "birthday_line", "lessons",
	"spots", "likes", "dislikes", "dialogue"]


func test_forager_pu_is_complete() -> void:
	var d: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	assert_eq(d.load_errors.size(), 0, str(d.load_errors))
	var npc: Dictionary = d.npcs["forager_pu"]
	assert_eq(String(npc["region"]), "misty_forest")
	for k: String in KEYS:
		assert_true(npc.has(k), "forager_pu has %s" % k)
	assert_eq((npc["lessons"] as Array).size(), 2)
	var scenes := 0
	for s: Dictionary in d.scenes:
		if String(s["npc"]) == "forager_pu":
			scenes += 1
	assert_true(scenes >= 1, "friend scenes")
	assert_true(d.dialogues.has("forager_pu"))


func test_pu_lesson_teaches_rain_cap_broth() -> void:
	var d: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	var fx: Dictionary = (d.npcs["forager_pu"]["lessons"] as Array)[0]["effects"]
	assert_eq(String(fx.get("learn_dish", "")), "rain_cap_broth")
	var c := CharacterData.new()
	assert_eq(Effects.check(c, d, fx), "")
	var notes := Effects.apply(c, d, fx, {})
	assert_true(", ".join(notes).contains("Learned to cook Rain Cap Broth"), str(notes))
	assert_true(c.known_dishes.has("rain_cap_broth"))


## [REVIEW] a save that had Pu's first lesson before it taught the broth still knows the dish.
func test_old_save_with_pu_lesson_knows_broth() -> void:
	var d: GameData = (Engine.get_main_loop() as SceneTree).root.get_node("GameState").data
	var c := CharacterData.new()
	assert_false(Cooking.is_known(c, d, "rain_cap_broth"))
	c.lessons_taught["forager_pu:0"] = 30
	assert_true(Cooking.is_known(c, d, "rain_cap_broth"))
	assert_false(Cooking.learn(c, d, "rain_cap_broth"), "nothing more to learn")
