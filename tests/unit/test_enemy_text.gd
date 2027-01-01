extends TestCase
## C-604: every styled foe's description is present and never names its style or the counter.

const BANNED: Array[String] = ["brute", "swift", "armored", "guard", "press", "steady"]


func test_styled_foe_descriptions_hint_without_naming() -> void:
	var d := GameData.load_from_dir()
	var rx := RegEx.new()
	rx.compile("(?i)\\b(%s)\\b" % "|".join(BANNED))
	var checked := 0
	for id: String in d.enemies:
		var e: Dictionary = d.enemies[id]
		if String(e.get("style", "")) == "":
			continue
		checked += 1
		var text := String(e.get("description", ""))
		assert_true(text != "", "%s has a description" % id)
		assert_true(rx.search(text) == null, "%s description names a style or counter word" % id)
	assert_true(checked >= 47, "styled foes checked")
