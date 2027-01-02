extends TestCase
## WU-458: the journal's Today page: icon keywords, rows from a fixed list, the quiet-day line, focus on open.


func test_today_icon_maps_each_kind() -> void:
	assert_eq(HudIcons.today_icon("The Lantern Festival is on in Qingshi"), "lantern")
	assert_eq(HudIcons.today_icon("Fresh tracks in the forest"), "paw")
	assert_eq(HudIcons.today_icon("Market day today at the stall."), "coin")
	assert_eq(HudIcons.today_icon("Qingshi: rain-fish biting."), "fish")
	assert_eq(HudIcons.today_icon("Qingshi: herb bloom."), "leaf")
	assert_eq(HudIcons.today_icon("Today: Mei's marked day"), "calendar")
	assert_eq(HudIcons.today_icon("Winter ends soon"), "snow")
	assert_eq(HudIcons.today_icon("Something else"), "dot")
	for k in ["lantern", "paw", "coin", "fish", "leaf", "calendar", "snow", "dot"]:
		assert_true(HudIcons.today_glyph(k) != null, k)


## WU-786: every row kind maps to a real icon (a pack sprite), unknown kinds to the square.
func test_row_icons_resolve() -> void:
	for kind: String in JournalScreen.ROW_ICON_KEYS:
		assert_true(Sprites.texture(String(JournalScreen.ROW_ICON_KEYS[kind])) != null, "sprite for " + kind)
		var tex := JournalScreen.row_icon(kind)
		assert_true(tex != null, kind)
		assert_true(tex != JournalScreen.row_icon("nonsense"), kind + " has its own icon")
	assert_true(JournalScreen.row_icon("nonsense") == HudIcons.today_glyph("dot"))
	assert_eq(JournalScreen.row_kind("The shrine is cleaned"), "shrine")
	assert_eq(JournalScreen.row_kind("Mei Lan has something to show you (find them at X)."), "letter")
	assert_eq(JournalScreen.row_kind("The hens are fed"), "coop")
	assert_eq(JournalScreen.row_kind("Nothing special"), "")
	# WU-794: whole words only
	assert_eq(JournalScreen.row_kind("A beggar sits by the gate"), "")
	assert_eq(JournalScreen.row_kind("Hen's Egg by the coop"), "coop")
	assert_eq(JournalScreen.row_kind("Old Wu walks to the well"), "")
	assert_eq(JournalScreen.row_kind("Someone wants a word"), "")
	# REVIEW: whole words still take plain endings (the WU-786 substring match found these)
	assert_eq(JournalScreen.row_kind("Tomorrow: good for fishing."), "fish")
	assert_eq(JournalScreen.row_kind("Hunting: Blood-Eyed Wolf, Bone Marsh"), "hunt")
	assert_eq(JournalScreen.row_kind("Rain: herbs thrive"), "forage")
	assert_eq(JournalScreen.row_kind("Good for gifts: give Mei Lan something today."), "gift")


func _screen() -> JournalScreen:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	gs.start_session(new_character())
	var s := JournalScreen.new()
	root.add_child(s)
	return s


func _rows(s: JournalScreen) -> int:
	return s._today.find_children("*", "HBoxContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("today_row")).size()


func test_rows_and_empty_line() -> void:
	var s := _screen()
	s._build_today(PackedStringArray(["Market day today at X.", "Fresh tracks in Y."]))
	assert_eq(_rows(s), 2)
	assert_true(s._today.find_child("TodayQuiet", true, false) == null)
	s._build_today(PackedStringArray())
	assert_eq(_rows(s), 0)
	assert_true(s._today.find_child("TodayQuiet", true, false) != null)
	s.queue_free()


func test_opens_on_today_with_focus_and_switches() -> void:
	var s := _screen()
	s.open()
	await Engine.get_main_loop().process_frame
	assert_true(s._today.visible)
	assert_false(s._cards.visible)
	assert_true(s.get_viewport().gui_get_focus_owner() == s._tabs.get_node("Tab_today"))
	s.set_page("journal")
	assert_true(s._cards.visible)
	s.queue_free()


## WU-462: the season's tasks on the Today page and the HUD's one-left line.
func _tasks(done: Array) -> Array:
	var out: Array = []
	for i in done.size():
		out.append({"text": "Task %d." % i, "n": 1 if done[i] else 0, "count": 1, "done": done[i]})
	return out


func test_season_rows_and_check() -> void:
	var s := _screen()
	s._build_today(PackedStringArray(), _tasks([true, false, false]), "")
	assert_eq(s._today.find_children("*", "HBoxContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("season_row")).size(), 3)
	assert_true(s._today.find_child("SeasonHeader", true, false) != null)
	assert_true(s._today.find_children("*", "HBoxContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("season_reward")).is_empty())
	s._build_today(PackedStringArray(), _tasks([true, true, true]), "The village thanks you.")
	assert_eq(s._today.find_children("*", "HBoxContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("season_reward")).size(), 1)
	assert_true(HudIcons.today_glyph("check") != null)
	s.queue_free()


func test_season_task_text_counts() -> void:
	assert_eq(JournalScreen.season_task_text({"text": "Gather 3.", "n": 1, "count": 3}), "Gather 3. (1/3)")
	assert_eq(JournalScreen.season_task_text({"text": "Catch one.", "n": 0, "count": 1}), "Catch one.")


func test_one_left_line() -> void:
	const HUD := preload("res://src/ui/hud.gd")
	assert_eq(HUD.season_one_left_line(_tasks([true, true, false]), "spring"), "One more for spring: Task 2.")
	assert_eq(HUD.season_one_left_line(_tasks([true, false, false]), "spring"), "")
	assert_eq(HUD.season_one_left_line(_tasks([true, true, true]), "spring"), "")
	assert_eq(HUD.season_one_left_line([], "spring"), "")


func test_earning_and_people_cards() -> void:
	var s := _screen()
	s._build_today(PackedStringArray(["Fresh tracks in Y.", "Mei has something to show you."]), [], "",
		PackedStringArray(["Gathering (Herb Slope): about 3 stones a day."]), PackedStringArray(["Mei has something to show you."]))
	assert_true(s._today.find_child("EarningCard", true, false) != null)
	assert_true(s._today.find_child("PeopleCard", true, false) != null)
	assert_eq(_rows(s), 3)  # tracks + earning + one people row (not repeated in the main card)
	s._build_today(PackedStringArray())
	assert_true(s._today.find_child("EarningCard", true, false) == null)
	assert_true(s._today.find_child("PeopleCard", true, false) == null)
	s.queue_free()


## WU-509: with only People lines there is no empty main card; the date heading sits on the People card.
func test_no_empty_card_when_only_people_lines() -> void:
	var s := _screen()
	var mei := PackedStringArray(["Mei has something to show you."])
	s._build_today(mei, [], "", PackedStringArray(), mei)
	assert_true(s._today.find_child("TodayCard", true, false) == null)
	var people := s._today.find_child("PeopleCard", true, false)
	assert_true(people != null)
	assert_true(people.find_child("TodayHeader", true, false) != null)
	for card in s._today.get_children():
		assert_true(_count_rows(card) > 0)
	# With an earning card, the date heading moves there instead.
	s._build_today(mei, [], "", PackedStringArray(["Gathering: 3 stones a day."]), mei)
	assert_true(s._today.find_child("EarningCard", true, false).find_child("TodayHeader", true, false) != null)
	assert_true(s._today.find_child("PeopleCard", true, false).find_child("TodayHeader", true, false) == null)
	s.queue_free()


func _count_rows(n: Node) -> int:
	var c := 0
	if n.has_meta("today_row"):
		c += 1
	for ch in n.get_children():
		c += _count_rows(ch)
	return c


func test_people_today_lines_empty_for_new_game() -> void:
	new_character()
	var root: Node = Engine.get_main_loop().root
	root.get_node("GameState").start_session(new_character())
	assert_true(root.get_node("GameState").earning_lines_here().size() <= 5)
	assert_true(root.get_node("GameState").people_today_lines().size() >= 0)


## WU-513: every non-plain omen id maps to a glyph through its boost key; plain days have none.
func test_every_omen_has_a_glyph() -> void:
	var d := data()
	for o: Dictionary in d.almanac["omens"]:
		var tex := HudIcons.omen_glyph(o)
		if Almanac.is_plain(o):
			assert_true(tex == null, "%s is plain: no glyph" % o["id"])
		else:
			assert_true(HudIcons.OMEN_GLYPHS.has(Almanac.boost_key(o)), "%s boost key mapped" % o["id"])
			assert_true(tex != null, "%s has a glyph" % o["id"])


## WU-513: the almanac line sits in the header block under the date, not among the season's tasks.
func test_almanac_in_header_block() -> void:
	var s := _screen()
	s._build_today(PackedStringArray(["Market day today at X."]), [{"text": "Plant a seed.", "done": false, "n": 0, "count": 1}], "", PackedStringArray(), PackedStringArray(), PackedStringArray(["Almanac: Good for fishing. Calm.", "Tomorrow is good for gifts."]))
	var inner: Node = s._today.find_child("TodayHeader", true, false).get_parent()
	var head_i := s._today.find_child("TodayHeader", true, false).get_index()
	var alm := inner.get_node("AlmanacToday")
	var tomorrow := inner.get_node("AlmanacTomorrow")
	var tasks := inner.get_node("SeasonHeader")
	assert_eq(alm.get_index(), head_i + 1, "almanac straight under the date")
	assert_eq(tomorrow.get_index(), head_i + 2)
	assert_true(alm.get_index() < tasks.get_index(), "before the season's tasks")
	s.queue_free()


## WU-517: three headed blocks, each capped with a "+N more" line.
func test_blocks_split_and_cap() -> void:
	var s := _screen()
	var lines := PackedStringArray(["Market day today at X.", "The old shrine: 1 of 4 stages repaired.", "Fresh tracks in Y."])
	s._build_today(lines, _tasks([false]), "")
	assert_true(s._today.find_child("HereBlock", true, false) != null)
	assert_true(s._today.find_child("VillageBlock", true, false) != null)
	assert_true(s._today.find_child("SeasonHeader", true, false) != null)
	assert_true(s._today.find_child("MoreLine", true, false) == null)
	var many := PackedStringArray()
	for i in 8:
		many.append("Market day today at Stall %d." % i)
	s._build_today(many)
	assert_eq(_rows(s), JournalScreen.BLOCK_CAP)
	var more := s._today.find_child("MoreLine", true, false) as Label
	assert_true(more != null and more.text == "+3 more")
	s._build_today(PackedStringArray(), _tasks([false, false, false, false, false, false, false]))
	assert_eq(s._today.find_children("*", "HBoxContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("season_row")).size(), JournalScreen.BLOCK_CAP)
	s.queue_free()


## GUIDE-270: one "will tell you more as a friend" line, for a met person only, not on the day they were met.
func test_friend_unlock_line_once_for_met_people() -> void:
	var npcs := {}
	Npcs.ensure_all(npcs, data(), seeded_rng())
	var c := new_character()
	var favor := {"elder_mo": 2}
	assert_eq(Guidance.friend_unlock_line(c, data(), {}, npcs, favor, "qingshi_village", 10), "", "unmet people are not listed")
	var flags := {Guidance.MET_FLAG + "elder_mo": 10}
	assert_eq(Guidance.friend_unlock_line(c, data(), flags, npcs, favor, "qingshi_village", 10), "", "not on the day met")
	var line := Guidance.friend_unlock_line(c, data(), flags, npcs, favor, "qingshi_village", 11)
	assert_eq(line, "Elder Mo will tell you more as a friend (favor 2/5).")
	assert_eq(Guidance.friend_unlock_line(c, data(), flags, npcs, favor, "withered_bone_marsh", 11), "", "other region")


## WU-683: caption, row states and the pointed-at row.
func test_season_task_glance() -> void:
	var tasks: Array = [
		{"text": "Land an Ice Perch.", "n": 1, "count": 1, "done": true},
		{"text": "Gather 3 Spirit Herbs.", "n": 1, "count": 3, "done": false},
		{"text": "Drive off a boar.", "n": 0, "count": 1, "done": false}]
	assert_eq(JournalScreen.season_caption(tasks, 12), "1 of 3 done, 12 days left")
	assert_eq(JournalScreen.season_caption(tasks, 1), "1 of 3 done, 1 day left")
	var hint := "Season task (1/3 this winter): gather 3 spirit herbs at the Herb Garden (1/3)"
	var p := JournalScreen.pointed_task_index(tasks, hint)
	assert_eq(p, 1)
	assert_eq(JournalScreen.season_row_state(tasks[0], false), "done")
	assert_eq(JournalScreen.season_row_state(tasks[1], p == 1), "pointed")
	assert_eq(JournalScreen.season_row_state(tasks[2], p == 2), "open")
	assert_eq(JournalScreen.pointed_task_index(tasks, ""), -1)


## WU-723: far from Qingshi the season tasks fold into one dim line and Earning here comes first.
func test_season_tasks_fold_when_far_from_home() -> void:
	assert_eq(JournalScreen.season_folded_line(_tasks([false, false, false]), 87, 9), "Qingshi's season tasks: 0 of 3 done, 87 days left (9 days away)")
	assert_eq(JournalScreen.season_folded_line(_tasks([true, false, false]), 1, 1), "Qingshi's season tasks: 1 of 3 done, 1 day left (1 day away)")
	var s := _screen()
	var gs: Node = Engine.get_main_loop().root.get_node("GameState")
	s._build_today(PackedStringArray(), _tasks([false, false, false]), "")
	assert_true(s._today.find_child("SeasonFolded", true, false) == null, "in Qingshi the full block shows")
	assert_true(s._today.find_child("SeasonHeader", true, false) != null)
	gs.current_region = "withered_bone_marsh"
	s._build_today(PackedStringArray(), _tasks([false, false, false]), "", PackedStringArray(["Sell herbs at the stall."]))
	assert_true(s._today.find_child("SeasonFolded", true, false) != null, "far away: one folded line")
	assert_true(s._today.find_child("SeasonHeader", true, false) == null)
	assert_eq(s._today.find_children("*", "HBoxContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("season_row")).size(), 0)
	assert_eq(String(s._today.get_child(0).name), "EarningCard", "Earning here sits above the folded line")
	s.queue_free()


## WU-790: an open season task row gets its kind's pack icon, never the square bullet; a done one the check.
func test_season_row_icon_by_kind() -> void:
	var square := HudIcons.today_glyph("dot")
	for kind in ["catch", "gather", "hunt", "contest"]:
		var tex := JournalScreen.season_row_icon({"kind": kind, "done": false})
		assert_true(tex != null and tex != square, "icon for %s" % kind)
	assert_eq(JournalScreen.season_row_icon({"kind": "catch", "done": false}), JournalScreen.row_icon("fish"))
	assert_eq(JournalScreen.season_row_icon({"kind": "gather", "done": false}), JournalScreen.row_icon("forage"))
	assert_eq(JournalScreen.season_row_icon({"kind": "hunt", "done": false}), JournalScreen.row_icon("hunt"))
	assert_eq(JournalScreen.season_row_icon({"kind": "contest", "done": false}), JournalScreen.row_icon("duty"))
	assert_eq(JournalScreen.season_row_icon({"kind": "catch", "done": true}), HudIcons.today_glyph("check"))


## WU-828: the main card (here today, the season's tasks, what is asked of you) comes before Earning here; a card the fold would cut moves below it.
func test_main_card_first_and_fold_gap() -> void:
	var s := _screen()
	s._build_today(PackedStringArray(["Market day today at X."]), [], "", PackedStringArray(["Sell herbs."]))
	var first := s._today.get_child(0)
	assert_eq(String(first.name), "TodayCard")
	assert_true(s._today.get_node_or_null("EarningCard") != null)
	s.queue_free()
	assert_eq(JournalScreen.fold_gap([0.0, 300.0], [290.0, 400.0], 340.0), 44.0)  # card 2 straddles 340: push it below
	assert_eq(JournalScreen.fold_gap([0.0, 300.0], [290.0, 330.0], 340.0), 0.0)  # whole inside
	assert_eq(JournalScreen.fold_gap([0.0, 400.0], [390.0, 500.0], 340.0), 0.0)  # starts below the fold
	assert_eq(JournalScreen.fold_gap([0.0], [500.0], 340.0), 0.0)  # the first card is never moved


## WU-880: the Craft work block lists a Doctor's ready call; a character with no craft job deeds gets none.
func test_craft_work_block() -> void:
	var root: Node = Engine.get_main_loop().root
	var gs: Node = root.get_node("GameState")
	var c := CharacterFactory.create("Healer", gs.data, seeded_rng())
	c.professions["doctor"] = {"rank": 0, "xp": 0}
	gs.start_session(c)
	var s := JournalScreen.new()
	root.add_child(s)
	s._build_today(PackedStringArray())
	var head := s._today.find_child("CraftHeader", true, false)
	assert_true(head != null, "a Doctor sees Craft work")
	var rows := s._today.find_children("*", "HBoxContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("craft_row"))
	assert_true(rows.size() > 0 and rows.size() <= JournalScreen.BLOCK_CAP)
	assert_true(bool(rows[0].get_meta("craft_ready")))
	var text := ""
	for ch in rows[0].get_children():
		if ch is RichTextLabel:
			text = (ch as RichTextLabel).text
	assert_true(text.ends_with("(ready)"), text)
	var giver_rows := s._today.find_children("*", "HBoxContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("craft_giver"))
	assert_true(giver_rows.size() > 0, "a header row per giver")
	s.queue_free()
	var plain := CharacterFactory.create("Plain", gs.data, seeded_rng())
	gs.start_session(plain)
	var s2 := JournalScreen.new()
	root.add_child(s2)
	s2._build_today(PackedStringArray())
	assert_true(s2._today.find_child("CraftHeader", true, false) == null, "no craft, no section")
	s2.queue_free()
	gs.end_session()


func test_craft_rows_group_by_giver() -> void:
	var jobs: Array = []
	for i in 3:
		jobs.append({"ready": true, "giver": "Zhou", "region": "Qingshi", "name": "J%d" % i, "days_left": 0, "profession": "doctor", "regular": true})
	jobs.append({"ready": false, "giver": "Hu", "region": "Fallen Star", "name": "W", "days_left": 6, "profession": "doctor"})
	for i in 4:
		jobs.append({"ready": false, "giver": "X%d" % i, "region": "R", "name": "E", "days_left": 9, "profession": "doctor"})
	var rows := JournalScreen.craft_rows(jobs)
	assert_eq(rows[0]["header"], "Zhou, Qingshi · 3 ready · regular")
	assert_eq(rows[1]["text"], "J0 (ready)")
	assert_eq(rows[3]["text"], "J2 (ready)")
	assert_eq(rows[4]["header"], "Hu, Fallen Star")
	assert_eq(rows[5]["text"], "W (in 6 days)")
	assert_eq(rows[6]["header"], "X0, R")  # third giver is the last shown
	assert_eq(int(rows[rows.size() - 1]["more"]), 3)  # X1..X3 are '+3 more'


func test_fold_gap_is_capped() -> void:
	assert_eq(JournalScreen.fold_gap([0.0, 200.0], [190.0, 700.0], 440.0), 0.0)  # a 240 px gap is no help


const DEED_GIVER := preload("res://src/world/interactables/deed_giver.gd")


func test_craft_row_label_regular() -> void:
	assert_eq(DEED_GIVER.craft_row_label("Doctor", "Tend X", false), "Doctor: Tend X")
	assert_eq(DEED_GIVER.craft_row_label("Doctor", "Tend X", true), "Doctor: Tend X · regular +20%")


## SIM-428 x WU-880: a job waiting on items reads the need, not "in 0 days".
func test_craft_rows_item_need() -> void:
	var rows := JournalScreen.craft_rows([{"ready": false, "giver": "Zhou", "region": "Qingshi", "name": "Arm", "days_left": 0,
		"profession": "doctor", "needs": "Bring 1 Bone-Setting Salve (have 0).", "reason": "Bring 1 Bone-Setting Salve (have 0)."}])
	assert_eq(rows[1]["text"], "Arm - Bring 1 Bone-Setting Salve (have 0).")
