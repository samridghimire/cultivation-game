class_name JournalScreen
extends PanelContainer
## Read-only journal (WU-007): "what can I do now?" Renders Guidance.journal
## grouped by section. Gamepad: right stick scrolls, B closes.

signal closed
## WU-414: the "Village book" button at the end of the Around the village card.
signal book_requested
signal calendar_requested

const SCROLL_SPEED := 900.0
const QUIET_DAY := "A quiet day. Meditate, gather, or walk the roads."
const DIM := Color(0.6, 0.6, 0.6)
const MET_GREEN := Color(0.55, 0.9, 0.55)  # WU-622: a met duty

var _scroll: ScrollContainer
var _cards: VBoxContainer
## WU-458: the Today page (first) and which page shows.
const BLOCK_CAP := 5  ## WU-517: rows per Today block
const PAGES: Array[String] = ["today", "sect", "journal", "foes"]  # WU-605: "sect" only shows for members
var _page := "today"
var _built: Dictionary = {}  ## PERF-037: page -> true once built since open()
var _today: VBoxContainer
const TREASURY_SHOWN := 8  ## WU-613: rows shown before "+N more", so This month fits the first screen
var _sect: VBoxContainer  ## WU-605: the Sect page
var _foes: VBoxContainer  ## WU-859: the Foes page
var _almanac := PackedStringArray()  ## WU-513: the almanac lines shown under the Today date
var _tabs: HBoxContainer
## Every card's text joined, for tests and search.
var _text: RichTextLabel
var _close_button: Button


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(760, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	box.add_child(UIStyle.label("Journal", 24, UIStyle.ACCENT))
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 8)
	box.add_child(_tabs)
	for page: String in PAGES:
		var tab := UIStyle.button(page.capitalize(), func() -> void: set_page(page))
		tab.name = "Tab_" + page
		tab.visible = page != "sect"
		_tabs.add_child(tab)
	# WU-576: the calendar has no pad button, so it sits in the header row, one d-pad step from the tabs.
	var cal_tab := UIStyle.button("Calendar", func() -> void: calendar_requested.emit())
	cal_tab.name = "CalendarTab"
	UIStyle.style_tab(cal_tab, false)
	_tabs.add_child(cal_tab)
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(736, 440)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(_scroll)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.visible = false
	add_child(_text)
	var pages := VBoxContainer.new()
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(pages)
	_today = VBoxContainer.new()
	_today.add_theme_constant_override("separation", 8)
	pages.add_child(_today)
	_sect = VBoxContainer.new()
	_sect.add_theme_constant_override("separation", 8)
	pages.add_child(_sect)
	_cards = VBoxContainer.new()
	_cards.add_theme_constant_override("separation", 8)
	_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages.add_child(_cards)
	_foes = VBoxContainer.new()
	_foes.add_theme_constant_override("separation", 6)
	_foes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages.add_child(_foes)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 16)
	box.add_child(footer)
	_close_button = UIStyle.button("Close", close)
	footer.add_child(_close_button)
	footer.add_child(UIStyle.hint_label("[PgUp/PgDn]: scroll", "Right stick: scroll", 14, DIM))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
	elif event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_focus_prev"):
		get_viewport().set_input_as_handled()
		var step := 1 if event.is_action_pressed("ui_focus_next") else -1
		var i := PAGES.find(_page)
		for _n in PAGES.size():
			i = posmod(i + step, PAGES.size())
			if (_tabs.get_node("Tab_" + PAGES[i]) as Button).visible:
				break
		set_page(PAGES[i])
		if not _focus_first_foe():
			(_tabs.get_node("Tab_" + _page) as Button).grab_focus()


## Shows "today" or "journal".
func set_page(page: String) -> void:
	_page = page
	_ensure_page(page)
	_today.visible = page == "today"
	_sect.visible = page == "sect"
	_cards.visible = page == "journal"
	_foes.visible = page == "foes"
	for tab in _tabs.get_children():
		if tab.name == "CalendarTab":
			continue
		UIStyle.style_tab(tab as Button, tab.name == "Tab_" + page)
	_scroll.scroll_vertical = 0
	# WU-613: a tab that holds the focus ring follows the page (open() then set_page("sect") used to leave it on Today).
	if is_inside_tree() and get_viewport().gui_get_focus_owner() in _tabs.get_children():
		(_tabs.get_node("Tab_" + page) as Button).grab_focus()
	_focus_first_foe()


## WU-859: on the Foes page the pad lands on the first row so the stick scrolls; false when there is none.
func _focus_first_foe() -> bool:
	if _page != "foes" or not is_inside_tree():
		return false
	for c in _foes.get_children():
		if c is Button:
			(c as Button).grab_focus()
			return true
	return false


func _process(delta: float) -> void:
	if not visible:
		return
	var dir := Input.get_axis("scroll_up", "scroll_down")
	if dir != 0.0:
		_scroll.scroll_vertical += int(dir * SCROLL_SPEED * delta)


func open() -> void:
	# PERF-037: only the first page is built now; the others build when their tab is first shown.
	_built.clear()
	_update_sect_tab()
	set_page("today")
	visible = true
	focus_page()


## PERF-037: build `page` if it has not been built since open(). Every path that shows or refreshes a page calls this first.
func _ensure_page(page: String) -> void:
	if _built.get(page, false):
		return
	match page:
		"today":
			_build_today(GameState.today_lines(), GameState.season_tasks(), GameState.season_reward_line(), GameState.earning_lines_here(), GameState.people_today_lines(), GameState.almanac_lines())
		"sect":
			_build_sect()
		"foes":
			_build_foes()
		"journal":
			var list := entries()
			_text.clear()
			_text.append_text(format_entries(list))
			_build_cards(list)


## Test hook: a refresh before any page exists must not crash (PERF-037).
func refresh_nothing_built_is_safe() -> void:
	for page: String in PAGES:
		if page != "sect" or (_tabs.get_node("Tab_sect") as Button).visible:
			_ensure_page(page)
	_built.clear()
	for c in _cards.get_children():
		c.queue_free()
	_cards.visible = false


## The Sect tab shows for members only (cheap; the page itself builds lazily).
func _update_sect_tab() -> void:
	var p := GameState.player
	(_tabs.get_node("Tab_sect") as Button).visible = not p.is_rogue() and GameState.data.sects.has(p.sect["id"])


## WU-608: focus the first control of the current page (the tab button).
func focus_page() -> void:
	_focus_current_tab.call_deferred()


func _focus_current_tab() -> void:  ## resolves the page when it runs, so open() then set_page("sect") lands on the Sect tab
	(_tabs.get_node("Tab_" + _page) as Button).grab_focus()


## WU-605: the Sect page: banner header, this month, the rank ladder. Members only; the tab hides for rogues.
func _build_sect() -> void:
	_built["sect"] = true
	for c in _sect.get_children():
		_sect.remove_child(c)
		c.queue_free()
	var p := GameState.player
	var member := not p.is_rogue() and GameState.data.sects.has(p.sect["id"])
	(_tabs.get_node("Tab_sect") as Button).visible = member
	if not member:
		return
	var def: SectDef = GameState.data.sects[p.sect["id"]]
	var color := Color(String(def.robe_color)) if String(def.robe_color) != "" else UIStyle.ACCENT
	var status := Sects.month_status(p, GameState.data, GameClock.total_days, GameState.world_flags)
	var head := UIStyle.panel()
	head.name = "SectHeader"
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 12)
	head.add_child(hrow)
	var banner := SectCard.SectBanner.new()
	banner.custom_minimum_size = Vector2(26, 34)
	banner.color = color
	hrow.add_child(banner)
	var htext := VBoxContainer.new()
	hrow.add_child(htext)
	htext.add_child(UIStyle.label(def.name, 22, color))
	htext.add_child(UIStyle.label("%s · %d contribution to spend" % [def.rank_name(int(p.sect["rank"])), int(status["balance"])], 16))
	var prog := Sects.rank_progress(p, GameState.data)
	if not prog.is_empty():
		var pbar := UIStyle.bar(Vector2(300, 14), color)
		pbar.name = "RankBar"
		pbar.max_value = maxi(1, int(prog["need"]))
		pbar.value = mini(int(prog["have"]), int(pbar.max_value))
		pbar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		htext.add_child(pbar)
		var ptxt := "%s: %s" % [String(prog["next_name"]), rank_progress_text(prog)]
		htext.add_child(UIStyle.label(ptxt, 14, DIM))
		if String(prog["trial_foe"]) != "":
			htext.add_child(UIStyle.label("Trial: %s" % String(prog["trial_foe"]), 14, DIM))
	_sect.add_child(head)
	var goal_rows := sect_goal_rows(p, GameState.data, GameState.world_flags)
	if not goal_rows.is_empty():  # WU-618: the next rank's goals, done/undone like the first-days rows
		var gpanel := UIStyle.panel()
		gpanel.name = "SectGoals"
		var gbox := VBoxContainer.new()
		gbox.add_theme_constant_override("separation", 4)
		gpanel.add_child(gbox)
		gbox.add_child(UIStyle.label(sect_goals_heading(p, GameState.data), 18, UIStyle.ACCENT))
		for g: Dictionary in goal_rows:
			gbox.add_child(goal_box_row(bool(g["done"]), String(g["text"]), DIM if bool(g["done"]) else Color.WHITE, 680))
		var preview := Guidance.trial_preview(p, GameState.data)  # SECT-051
		if not preview.is_empty():
			var prow := HBoxContainer.new()  # WU-630: same "Prepare" look as the trial card
			prow.name = "TrialPreview"
			prow.add_theme_constant_override("separation", 8)
			prow.add_child(UIStyle.label("Prepare", 14, UIStyle.ACCENT))
			var ptext := UIStyle.label("%s trial, now %s (%d in 100): %s" % [preview["rank_name"], preview["word"], roundi(float(preview["odds"]) * 100.0), preview["advice"]], 14, DIM)
			ptext.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ptext.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			prow.add_child(ptext)
			gbox.add_child(prow)
		_sect.add_child(gpanel)
	var month := UIStyle.panel()
	month.name = "SectMonth"
	var mbox := VBoxContainer.new()
	mbox.add_theme_constant_override("separation", 6)
	month.add_child(mbox)
	mbox.add_child(UIStyle.label("This month", 18, UIStyle.ACCENT))
	var names := Sects.ready_mission_names(p, GameState.data, GameState.world_flags)
	for line in month_lines(status):
		var met := line.begins_with("Duty:") and int(status["progress"]) >= int(status["duty"])
		mbox.add_child(UIStyle.label(line, 15, MET_GREEN if met else (DIM if line.begins_with("Contest record:") else Color.WHITE)))
		if line.begins_with("Missions:") and blockers_text(status) != "":
			var bl := UIStyle.label("    " + blockers_text(status), 14, DIM)
			bl.name = "MissionBlockers"
			mbox.add_child(bl)
		if line.begins_with("Missions:") and not names.is_empty():  # WU-613: the names sit right under the count
			mbox.add_child(UIStyle.label("    Ready: %s" % ", ".join(names), 14, DIM))
	var mates_line := FriendInvite.sect_mates_line(FriendInvite.sect_mates(p, GameState.npcs, GameState.data, GameState.world_flags))
	if mates_line != "":  # WU-638
		var ml := UIStyle.label(mates_line, 15, Color.WHITE)
		ml.name = "SectMates"
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mbox.add_child(ml)
	var rows := treasury_order(Sects.treasury_rows(p, GameState.data))
	if not rows.is_empty():
		mbox.add_child(UIStyle.label("Treasury", 15, UIStyle.ACCENT))
		var trow := HFlowContainer.new()
		trow.name = "SectTreasury"
		trow.custom_minimum_size = Vector2(700, 0)
		trow.add_theme_constant_override("h_separation", 20)
		for i in mini(rows.size(), TREASURY_SHOWN):
			trow.add_child(UIStyle.label(String(rows[i]["text"]), 14, Color.WHITE if bool(rows[i]["affordable"]) else DIM))
		if rows.size() > TREASURY_SHOWN:
			trow.add_child(UIStyle.label("+%d more at the hall" % (rows.size() - TREASURY_SHOWN), 14, DIM))
		mbox.add_child(trow)
	var duty := int(status["duty"])
	if duty > 0:
		var bar := ProgressBar.new()
		bar.name = "DutyBar"
		bar.max_value = duty
		bar.value = mini(int(status["progress"]), duty)
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(300, 14)
		bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		mbox.add_child(bar)
	_sect.add_child(month)
	var lad := UIStyle.panel()
	lad.name = "SectLadder"
	var lbox := VBoxContainer.new()
	lbox.add_theme_constant_override("separation", 4)
	lad.add_child(lbox)
	lbox.add_child(UIStyle.label("Ranks", 18, UIStyle.ACCENT))
	var seen_next := false
	for r: Dictionary in Sects.ladder(p, GameState.data):
		var needs := ", ".join(r["needs"] as PackedStringArray)
		var text := String(r["name"])
		var col := Color.WHITE
		if bool(r["current"]):
			text += "  (you)"
			col = color
		elif bool(r["reached"]):
			col = DIM
		else:
			if needs != "":
				text += ": " + needs
			if not seen_next:
				seen_next = true
				text = "Next: " + text
		if bool(r["reached"]) and not bool(r["current"]):
			lbox.add_child(goal_box_row(true, String(r["name"]), col, 680))
		else:
			var l := UIStyle.label(text, 15, col)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(700, 0)
			lbox.add_child(l)
		if bool(r["current"]) or seen_next and text.begins_with("Next: "):
			var parts := PackedStringArray()  # WU-832: Stipend / Duty / Treasury, not one comma wall
			if not (r["perks"] as PackedStringArray).is_empty():
				for pr in TrialCard.rows_from_perks("", r["perks"] as PackedStringArray):
					parts.append("%s: %s" % [pr["tag"], pr["text"]])
			var perks := "; ".join(parts)
			if perks != "":
				var pl := UIStyle.label("    " + perks, 14, DIM)
				pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				pl.custom_minimum_size = Vector2(700, 0)
				lbox.add_child(pl)
	_sect.add_child(lad)


## WU-618: the rank goals (SECT-042) a member past the first rank is working on. [] for rogues and at rank 0
## (the first-days rows show those on the Today page) and at the top rank with nothing left to do.
static func sect_goal_rows(c: CharacterData, data: GameData, flags: Dictionary) -> Array[Dictionary]:
	if c.is_rogue() or not data.sects.has(c.sect["id"]) or int(c.sect["rank"]) < 1:
		return []
	var out: Array[Dictionary] = []
	var has_bar := not Sects.rank_progress(c, data).is_empty()
	for g: Dictionary in Guidance.sect_goals(c, data, flags):
		if has_bar and String(g.get("key", "")) == "contribution":  # the header's bar already shows it
			continue
		out.append(g)
	return out


## GFX-257: one goal row, a drawn tick box then the wrapped text. The box carries `done` for tests.
static func goal_box_row(done: bool, text: String, color: Color = Color.WHITE, width: int = 0) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var box := CheckBox_pixel.new(done)
	box.name = "GoalBox"
	box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(box)
	var l := UIStyle.label(text, 15, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if width > 0:
		l.custom_minimum_size = Vector2(width, 0)
	else:
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	return row


## WU-618: "Rise to Inner Disciple" for the heading over sect_goal_rows.
static func sect_goals_heading(c: CharacterData, data: GameData) -> String:
	var sect: SectDef = data.sects[c.sect["id"]]
	var rank := int(c.sect["rank"])
	if rank + 1 < sect.ranks.size():
		return "Rise to %s" % sect.rank_name(rank + 1)
	return "Goals"


## WU-610: "212 / 500 contribution" for a Sects.rank_progress. Pure.
static func rank_progress_text(prog: Dictionary) -> String:
	return "%d / %d contribution" % [int(prog["have"]), int(prog["need"])]


## WU-605: the This month text lines for a Sects.month_status. Pure.
static func month_lines(status: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	var duty := int(status.get("duty", 0))
	if duty > 0:
		out.append("Duty: %d / %d contribution, %s left" % [int(status["progress"]), duty, Text.count_of(int(status["days_left"]), "day")])
	else:
		out.append("No duty this month")
	var pay: Dictionary = status.get("stipend", {})
	var parts := PackedStringArray()
	if int(pay.get("spirit_stones", 0)) > 0:
		parts.append("%d spirit stones" % int(pay["spirit_stones"]))
	for id: String in pay.get("items", {}):
		parts.append("%d %s" % [int(pay["items"][id]), String(GameState.data.items.get(id, {}).get("name", id))])
	if not parts.is_empty():
		out.append("Stipend: %s" % ", ".join(parts))
	if String(status.get("lecture", "")) != "":
		out.append("Lecture: %s" % String(status["lecture"]))
	if String(status.get("contest", "")) != "":
		out.append(String(status["contest"]))
	if String(status.get("contest_record", "")) != "":
		out.append(String(status["contest_record"]))
	if String(status.get("contest_outer_record", "")) != "":
		out.append(String(status["contest_outer_record"]))
	if int(status.get("missions_total", 0)) > 0:
		out.append("Missions: %d of %d ready" % [int(status["missions_ready"]), int(status["missions_total"])])
	return out


## WU-622: "9 need a higher rank, 5 need items" for a month_status' `blockers`. "" with none. Pure.
static func blockers_text(status: Dictionary) -> String:
	var b: Dictionary = status.get("blockers", {})
	var parts := PackedStringArray()
	var labels := {"rank": "need a higher rank", "realm": "need a higher realm", "items": "need items", "wait": "are resting", "other": "are not open to you"}
	for k: String in ["rank", "realm", "items", "wait", "other"]:
		if int(b.get(k, 0)) > 0:
			parts.append("%d %s" % [int(b[k]), labels[k]])
	return ", ".join(parts)


## WU-613: treasury rows with the affordable ones first (stable order inside each group). Pure.
static func treasury_order(rows: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in rows:
		if bool(r["affordable"]):
			out.append(r)
	for r in rows:
		if not bool(r["affordable"]):
			out.append(r)
	return out


## The journal for the current session.
static func entries() -> Array[Dictionary]:
	return GameState.journal_entries()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## BBCode for journal `entries`: a heading per section, a bullet per line.
static func format_entries(entries: Array) -> String:
	var out := PackedStringArray()
	var last := ""
	for e: Dictionary in entries:
		var section := String(e["section"])
		if section != last:
			if last != "":
				out.append("")
			out.append("[color=#%s]%s[/color]" % [UIStyle.ACCENT.to_html(false), section])
			last = section
		var line := "  - %s" % String(e["text"]).replace("[", "[lb]")
		match String(e.get("tone", "normal")):
			"warning":
				line = "[color=#%s]%s[/color]" % [(UIStyle.CATEGORY_COLORS["warning"] as Color).to_html(false), line]
			"dim":
				line = "[color=#%s]%s[/color]" % [DIM.to_html(false), line]
		out.append(line)
	return "\n".join(out)


## Entries grouped by section, in order: [{section, entries: [...]}].
static func group_sections(entries: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in entries:
		if out.is_empty() or out[-1]["section"] != String(e["section"]):
			out.append({"section": String(e["section"]), "entries": []})
		(out[-1]["entries"] as Array).append(e)
	return out


## A goal line is "[x] text" or "[ ] text": returns {done, text}, or {} for a plain line.
static func parse_goal(text: String) -> Dictionary:
	if text.begins_with("[x] "):
		return {"done": true, "text": text.substr(4)}
	if text.begins_with("[ ] "):
		return {"done": false, "text": text.substr(4)}
	return {}


## WU-458: the date, weather and one icon row per Today line (a quiet-day line when there are none).
func _build_today(lines: PackedStringArray, tasks: Array = [], reward_line: String = "", earning: PackedStringArray = PackedStringArray(), people: PackedStringArray = PackedStringArray(), almanac: PackedStringArray = PackedStringArray()) -> void:
	_built["today"] = true
	_almanac = almanac
	for c in _today.get_children():
		_today.remove_child(c)
		c.queue_free()
	var card := UIStyle.panel()
	card.name = "TodayCard"
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 6)
	card.add_child(inner)
	var here := PackedStringArray()
	var village := PackedStringArray()
	for line in lines:
		if people.has(line):  # People lines are shown in the People card below
			continue
		if is_village_line(line):
			village.append(line)
		else:
			here.append(line)
	# WU-509: no empty main card; the date heading moves to the first card that has lines.
	var asked := Guidance.asked_of_you(GameState.player, GameState.data, GameState.npcs, GameState.current_region, GameClock.total_days)
	var craft := craft_rows(Deeds.craft_jobs(GameState.player, GameState.data, GameState.world_flags, GameClock.total_days))
	var main_empty: bool = tasks.is_empty() and asked.is_empty() and craft.is_empty() and here.is_empty() and village.is_empty() and not lines.is_empty()
	# WU-723: far from the season tasks' region they fold into one dim line, and Earning here comes first.
	var away := -1
	if not tasks.is_empty() and GameState.current_region != SeasonTasks.REGION:
		away = Guidance.route_days(GameState.player, GameState.data, GameState.current_region, SeasonTasks.REGION)
	var folded := away >= 1
	var earning_first := folded and not earning.is_empty()
	if earning_first:
		_today_card("EarningCard", "Earning here", earning, "coin", true)
	if not main_empty and not earning_first:
		_add_head(inner)
	if lines.is_empty():
		var quiet := UIStyle.label(QUIET_DAY, 15, DIM)
		quiet.name = "TodayQuiet"
		inner.add_child(quiet)
	# WU-517: three small headed blocks, each capped (WU-462: a done season task gets a check).
	_block(inner, "HereBlock", "Here today", here, null, "today_row")
	if folded:
		var fl := UIStyle.label(season_folded_line(tasks, Calendar.days_left_in_season(GameClock.total_days), away), 14, DIM)
		fl.name = "SeasonFolded"
		fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fl.custom_minimum_size.x = 400
		inner.add_child(fl)
	elif not tasks.is_empty():
		var sh := UIStyle.label(season_header(GameState.current_region), 15, UIStyle.ACCENT)
		sh.name = "SeasonHeader"
		inner.add_child(sh)
		var cap := UIStyle.label(season_caption(tasks, Calendar.days_left_in_season(GameClock.total_days)), 14, DIM)
		cap.name = "SeasonCaption"
		inner.add_child(cap)
		var pointed := pointed_task_index(tasks, Guidance.season_task_hint(GameState.player, GameState.data, GameState.current_region, GameClock.total_days))
		var shown := 0
		for i in tasks.size():
			if shown >= BLOCK_CAP:
				break
			var t: Dictionary = tasks[i]
			var row := _today_row(season_task_text(t), season_row_icon(t), "season_row")
			var state := season_row_state(t, i == pointed)
			row.set_meta("season_state", state)
			for ch in row.get_children():
				if ch is RichTextLabel and state != "open":
					(ch as RichTextLabel).add_theme_color_override("default_color", UIStyle.ACCENT if state == "pointed" else DIM)
			inner.add_child(row)
			shown += 1
		if tasks.size() > BLOCK_CAP:
			inner.add_child(_more_label(tasks.size() - BLOCK_CAP))
		if reward_line != "":
			inner.add_child(_today_row(reward_line, HudIcons.today_glyph("leaf"), "season_reward"))
	if not asked.is_empty():
		var ah := UIStyle.label("Asked of you", 15, UIStyle.ACCENT)
		ah.name = "AskedHeader"
		inner.add_child(ah)
		for i in mini(asked.size(), BLOCK_CAP):
			var a: Dictionary = asked[i]
			var arow := _today_row(String(a["text"]), HudIcons.today_glyph("check" if bool(a["held"]) else "dot"), "asked_row")
			inner.add_child(arow)
			if String(a["sub"]) != "":
				var sub := UIStyle.label(String(a["sub"]), 14, DIM)
				sub.name = "AskedSub"
				sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				sub.custom_minimum_size.x = 400
				var pad := MarginContainer.new()
				pad.add_theme_constant_override("margin_left", 32)
				pad.add_child(sub)
				inner.add_child(pad)
		if asked.size() > BLOCK_CAP:
			inner.add_child(_more_label(asked.size() - BLOCK_CAP))
	_craft_block(inner, craft)
	_block(inner, "VillageBlock", "Around the village", village, null, "today_row")
	if not main_empty:
		_today.add_child(card)
	else:
		card.free()  # never added to the tree, so it would leak
	if not earning_first:
		_today_card("EarningCard", "Earning here", earning, "coin", main_empty)
	_today_card("PeopleCard", "People today", people, "calendar", main_empty and earning.is_empty())
	_fit_fold.call_deferred()


## WU-828: the gap that pushes a card wholly below the fold when it would be cut by it: `tops`/`bottoms` are the cards' y
## ranges in the list, `view_h` the visible height. 0 when no card straddles the fold (or the straddler is the first card).
const FOLD_GAP_MAX := 48.0
static func fold_gap(tops: Array, bottoms: Array, view_h: float) -> float:
	for i in range(1, tops.size()):
		if float(tops[i]) < view_h and float(bottoms[i]) > view_h:
			# WU-889: a big gap is an empty page worse than a cut card (the scroll reaches it): leave it
			if view_h - float(tops[i]) + 4.0 > FOLD_GAP_MAX:
				return 0.0
			return view_h - float(tops[i]) + 4.0
	return 0.0


## WU-828: no card is cut at the bottom of the Today page; a straddling card starts below the fold (the scroll reaches it).
func _fit_fold() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame  # the cards have their sizes after one layout pass
	if not is_instance_valid(_today) or not _today.visible or _scroll == null or _scroll.size.y <= 0.0:
		return
	var old := _today.get_node_or_null("FoldGap")
	if old != null:
		_today.remove_child(old)
		old.queue_free()
	var tops := []
	var bottoms := []
	var cards: Array[Node] = []
	for c in _today.get_children():
		if c is Control:
			tops.append((c as Control).position.y)
			bottoms.append((c as Control).position.y + (c as Control).size.y)
			cards.append(c)
	var view_h := _scroll.size.y + _scroll.scroll_vertical
	var gap := fold_gap(tops, bottoms, view_h)
	if gap <= 0.0:
		return
	var spacer := Control.new()
	spacer.name = "FoldGap"
	spacer.custom_minimum_size.y = gap
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in range(1, tops.size()):
		if float(tops[i]) < view_h and float(bottoms[i]) > view_h:
			_today.add_child(spacer)
			_today.move_child(spacer, cards[i].get_index())
			return
	spacer.free()


## WU-786: the kinds a journal row can have, each with its sprites.json key (Ninja Adventure icons).
const ROW_ICON_KEYS := {
	"shop": "journal_shop", "forage": "journal_forage", "fish": "journal_fish", "hunt": "journal_hunt",
	"shrine": "journal_shrine", "incense": "journal_incense", "coop": "journal_egg", "duty": "journal_duty",
	"lecture": "journal_lecture", "letter": "journal_letter", "festival": "journal_festival",
	"gift": "journal_gift", "season": "journal_season",
}
const ROW_ICON_PX := 14
static var _row_icons: Dictionary = {}


## WU-794: whole-word keyword patterns per row kind, in match order (built once; "beggar" is not "egg"). Each word may take a
## plain ending (ROW_KIND_ENDINGS), so "fishing", "herbs", "Hunting:", "missions" and "gifts" still find their kind.
const ROW_KIND_WORDS: Array = [
	["festival", "festival|contest"],
	["shrine", "shrine"],
	["incense", "incense"],
	["coop", "coop|hen|egg"],
	["duty", "duty|duties|sect task|mission"],
	["lecture", "lecture|teaches|lesson"],
	["letter", "letter|has something to show"],
	["gift", "birthday|gift"],
	["hunt", "tracks|great beast|hunt|bait"],
	["shop", "market|wanted|is open|stall"],
	["fish", "fish"],
	["forage", "herb|forage|by the path"],
]
const ROW_KIND_ENDINGS := "(?:s|es|ing|ed|er|ers)?"
static var _row_kind_rx: Array = []


## WU-786: which kind a Today line is (a key of ROW_ICON_KEYS), by whole-word keyword; "" when none fits (the square stays).
static func row_kind(line: String) -> String:
	if _row_kind_rx.is_empty():
		for pair: Array in ROW_KIND_WORDS:
			var rx := RegEx.new()
			rx.compile("\\b(?:%s)%s\\b" % [String(pair[1]), ROW_KIND_ENDINGS])
			_row_kind_rx.append([pair[0], rx])
	var t := line.to_lower()
	for pair: Array in _row_kind_rx:
		if (pair[1] as RegEx).search(t) != null:
			return String(pair[0])
	return ""


## WU-786: the 14 px icon for a row kind; the shared square for an unknown kind or a missing sprite.
static func row_icon(kind: String) -> Texture2D:
	if _row_icons.has(kind):
		return _row_icons[kind]
	var tex: Texture2D = null
	if ROW_ICON_KEYS.has(kind):
		var src: Texture2D = Sprites.texture(String(ROW_ICON_KEYS[kind]))
		if src != null:
			var img := src.get_image()
			if img != null:
				img.convert(Image.FORMAT_RGBA8)
				var side := maxi(img.get_width(), img.get_height())
				var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
				sq.blit_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i((side - img.get_width()) / 2, (side - img.get_height()) / 2))
				sq.resize(ROW_ICON_PX, ROW_ICON_PX, Image.INTERPOLATE_NEAREST)
				tex = ImageTexture.create_from_image(sq)
	if tex == null:
		tex = HudIcons.today_glyph("dot")
	_row_icons[kind] = tex
	return tex


## WU-790: a season task row's icon: the check when done, else its kind's pack icon (catch -> fish, gather -> forage, hunt -> hunt, else duty).
static func season_row_icon(t: Dictionary) -> Texture2D:
	if bool(t.get("done", false)):
		return HudIcons.today_glyph("check")
	match String(t.get("kind", "")):
		"catch":
			return row_icon("fish")
		"gather":
			return row_icon("forage")
		"hunt":
			return row_icon("hunt")
	return row_icon("duty")


## WU-786: the icon of a Today line: its kind's pack icon, else the old keyword glyph.
static func line_icon(line: String) -> Texture2D:
	var kind := row_kind(line)
	if kind != "":
		return row_icon(kind)
	return HudIcons.today_glyph(HudIcons.today_icon(line))


## WU-517: lines about the village's own upkeep (shrine, incense, project stages, coop) rather than today's happenings.
static func is_village_line(line: String) -> bool:
	for k in ["shrine", "incense", "stages repaired", "is whole", "coop", "hens"]:
		if line.to_lower().contains(k):
			return true
	return false


## WU-517: a headed block of at most BLOCK_CAP icon rows plus a dim "+N more" line; nothing when empty.
func _block(inner: VBoxContainer, block_name: String, title: String, lines: PackedStringArray, _unused: Texture2D, meta: String) -> void:
	if lines.is_empty():
		return
	var blk := UIStyle.block(title, PackedStringArray())  # WU-530: shared heading; rows carry icons
	blk.name = block_name
	blk.get_child(1).queue_free()
	blk.remove_child(blk.get_child(1))
	inner.add_child(blk)
	for i in mini(lines.size(), BLOCK_CAP):
		blk.add_child(_today_row(lines[i], line_icon(lines[i]), meta))
	if lines.size() > BLOCK_CAP:
		blk.add_child(_more_label(lines.size() - BLOCK_CAP))


## WU-880/WU-889: the Today rows for `Deeds.craft_jobs` output, grouped by giver: ready ones first. Per giver one header row
## {header, prof, ready_n} ('Headman Zhou, Qingshi · 3 ready', ' · regular' for a regular client), then one indented job row
## {text, ready, prof} each. At most CRAFT_GIVERS givers and CRAFT_JOBS_PER_GIVER jobs each, then a trailing {more: N}.
const CRAFT_GIVERS := 3
const CRAFT_JOBS_PER_GIVER := 4
static func craft_rows(jobs: Array) -> Array[Dictionary]:
	var order: Array[String] = []
	var groups: Dictionary = {}
	for j: Dictionary in jobs:
		var key := "%s|%s" % [j["giver"], j["region"]]
		if not groups.has(key):
			groups[key] = []
			order.append(key)
		(groups[key] as Array).append(j)
	var out: Array[Dictionary] = []
	var cut := 0
	for gi in order.size():
		var list: Array = groups[order[gi]]
		if gi >= CRAFT_GIVERS:
			cut += list.size()
			continue
		var first: Dictionary = list[0]
		var ready_n := 0
		var regular := false
		for j: Dictionary in list:
			if bool(j["ready"]):
				ready_n += 1
			regular = regular or bool(j.get("regular", false))
		var head := "%s, %s" % [first["giver"], first["region"]]
		if ready_n > 0:
			head += " · %d ready" % ready_n
		if regular:
			head += " · regular"
		out.append({"header": head, "prof": String(first["profession"]), "ready_n": ready_n})
		for ji in list.size():
			if ji >= CRAFT_JOBS_PER_GIVER:
				cut += 1
				continue
			out.append(_craft_job_row(list[ji]))
	if cut > 0:
		out.append({"more": cut})
	return out


static func _craft_job_row(j: Dictionary) -> Dictionary:
	if bool(j["ready"]):
		return {"text": "%s (ready)" % j["name"], "ready": true, "prof": String(j["profession"])}
	var d := int(j["days_left"])
	# SIM-428: a job that waits on items (or another reason), not on its cooldown, says why instead of "in 0 days"
	var why := String(j.get("needs", "")) if d <= 0 else ""
	if d <= 0 and why == "":
		why = String(j.get("reason", ""))
	var tail := " - " + why if why != "" else " (in %d %s)" % [d, "day" if d == 1 else "days"]
	return {"text": "%s%s" % [j["name"], tail], "ready": false, "prof": String(j["profession"])}


## WU-880: the 'Craft work' block: labels only, no focus.
func _craft_block(inner: VBoxContainer, rows: Array[Dictionary]) -> void:
	if rows.is_empty():
		return
	var ch := UIStyle.label("Craft work", 15, UIStyle.ACCENT)
	ch.name = "CraftHeader"
	inner.add_child(ch)
	for r: Dictionary in rows:
		if r.has("more"):
			inner.add_child(_more_label(int(r["more"])))
			continue
		if r.has("header"):
			var hrow := _today_row(String(r["header"]), ItemIcon.for_profession(GameState.data, String(r["prof"])), "craft_giver")
			hrow.set_meta("craft_ready_n", int(r["ready_n"]))
			inner.add_child(hrow)
			continue
		var row := _today_row(String(r["text"]), null, "craft_row")
		row.set_meta("craft_ready", bool(r["ready"]))
		for c in row.get_children():
			if c is RichTextLabel and not bool(r["ready"]):
				(c as RichTextLabel).add_theme_color_override("default_color", DIM)
		inner.add_child(row)  # the empty 24 px icon slot indents it under its giver's header


func _more_label(n: int) -> Label:
	var l := UIStyle.label("+%d more" % n, 14, DIM)
	l.name = "MoreLine"
	return l


## WU-513: the date heading, then the almanac lines straight under it (today's with its omen glyph, tomorrow's dim).
func _add_head(inner: VBoxContainer) -> void:
	inner.add_child(_today_head())
	for i in _almanac.size():
		var plain := Almanac.is_plain(GameState.today_omen())
		var dim: bool = i > 0 or plain
		var row := _today_row(_almanac[i], HudIcons.omen_glyph(GameState.today_omen()) if i == 0 and not plain else null, "almanac_row")
		row.name = "AlmanacToday" if i == 0 else "AlmanacTomorrow"
		if dim:
			for c in row.get_children():
				if c is RichTextLabel:
					(c as RichTextLabel).add_theme_color_override("default_color", DIM)
		inner.add_child(row)


## The Today page's date and weather heading.
func _today_head() -> Label:
	var day: int = GameClock.total_days
	var weather := Weather.of(GameState.data, GameState.current_region, day)
	var head := UIStyle.label("%s · %s" % [Calendar.format_date_weekday(day), Weather.label(weather)], 18, UIStyle.ACCENT)
	head.name = "TodayHeader"
	return head


## WU-504: a titled card of icon rows under the main Today card; hidden (not built) when there are no lines.
func _today_card(card_name: String, title: String, lines: PackedStringArray, icon_kind: String, with_date: bool = false) -> void:
	if lines.is_empty():
		return
	var card := UIStyle.panel()
	card.name = card_name
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 6)
	card.add_child(inner)
	if with_date:
		_add_head(inner)
	inner.add_child(UIStyle.label(title, 15, UIStyle.ACCENT))
	for line in lines:
		inner.add_child(_today_row(line, line_icon(line) if icon_kind == "calendar" else HudIcons.today_glyph(icon_kind), "today_row"))
	_today.add_child(card)


## The Today page's season section title; says where the tasks are done when the player is elsewhere (WU-466).
static func season_header(region_id: String) -> String:
	return "The season's tasks" if region_id == SeasonTasks.REGION else "The season's tasks (in Qingshi Village)"


## WU-723: the one dim line that stands for the season tasks while the player is `away` days from their region.
static func season_folded_line(tasks: Array, days_left: int, away: int) -> String:
	var done := 0
	for t: Dictionary in tasks:
		if bool(t.get("done", false)):
			done += 1
	return "Qingshi's season tasks: %d of %d done, %d day%s left (%d day%s away)" % [done, tasks.size(), days_left, "" if days_left == 1 else "s", away, "" if away == 1 else "s"]


## WU-683: "2 of 3 done, 12 days left" for the season section's caption.
static func season_caption(tasks: Array, days_left: int) -> String:
	var done := 0
	for t: Dictionary in tasks:
		if bool(t.get("done", false)):
			done += 1
	return "%d of %d done, %d day%s left" % [done, tasks.size(), days_left, "" if days_left == 1 else "s"]


## WU-683: "done" (dimmed), "pointed" (the row the Next steps season line names, accent) or "open" (partial or untouched).
static func season_row_state(t: Dictionary, is_pointed: bool) -> String:
	if bool(t.get("done", false)):
		return "done"
	return "pointed" if is_pointed else "open"


## WU-683: index of the open task the Next steps season hint names (its text appears in the line), -1 for none.
static func pointed_task_index(tasks: Array, hint_line: String) -> int:
	if hint_line == "":
		return -1
	var low := hint_line.to_lower()
	for i in tasks.size():
		var t: Dictionary = tasks[i]
		if bool(t.get("done", false)):
			continue
		var text := String(t.get("text", "")).trim_suffix(".").to_lower()
		if text != "" and low.contains(text):
			return i
	return -1


## "<text> (n/count)" for a season task row (the count only when more than one is needed).
static func season_task_text(t: Dictionary) -> String:
	var text := String(t["text"])
	var where := String(t.get("where", ""))
	if where != "" and not bool(t.get("done", false)):
		text = SeasonTasks.with_where(text, where)
	var note := String(t.get("note", ""))
	if note != "" and not bool(t.get("done", false)):
		text = "%s %s" % [text, note]
	if int(t.get("count", 1)) > 1:
		return "%s (%d/%d)" % [text, t["n"], t["count"]]
	return text


func _today_row(line: String, tex: Texture2D, meta: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.set_meta(meta, true)
	if meta != "today_row":
		row.set_meta("today_row", true)
	row.add_theme_constant_override("separation", 8)
	var icon := TextureRect.new()
	icon.texture = tex
	icon.custom_minimum_size = Vector2(24, 24)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED if tex != null and tex.get_width() == ROW_ICON_PX else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(icon)
	var text := RichTextLabel.new()
	text.bbcode_enabled = false
	text.fit_content = true
	text.scroll_active = false
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_font_size_override("normal_font_size", 15)
	text.text = line
	row.add_child(text)
	return row


## WU-859: one row per foe fought, from wins_by_foe / losses_by_foe / fought_foes (when it exists).
## Each is {id, name, wins, losses, realm_index, realm_name, enemy}, newest realm first, then by name.
## Person foes (keyed by NPC id, not in enemies.json) are skipped.
static func foe_rows(c: CharacterData, data: GameData) -> Array:
	var ids := {}
	for id: String in c.wins_by_foe:
		ids[id] = true
	for id: String in c.losses_by_foe:
		ids[id] = true
	var fought: Variant = c.get("fought_foes")
	if fought is Dictionary or fought is Array:
		for id: Variant in fought:
			ids[String(id)] = true
	var rows: Array = []
	for id: String in ids:
		if not data.enemies.has(id):
			continue
		var enemy: Dictionary = data.enemies[id]
		var ri := maxi(0, data.realm_index_of(String(enemy.get("realm", "mortal"))))
		rows.append({"id": id, "name": String(enemy.get("name", id)), "wins": int(c.wins_by_foe.get(id, 0)),
			"losses": int(c.losses_by_foe.get(id, 0)), "realm_index": ri, "realm_name": data.realms[ri].name, "enemy": enemy})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["realm_index"] != b["realm_index"]:
			return int(a["realm_index"]) > int(b["realm_index"])
		return String(a["name"]) < String(b["name"]))
	return rows


## WU-862: person foes (rivals, duellists): ids fought that are not in enemies.json but are living NPCs.
## Each is {id, name, wins, losses, enemy, rival}, sorted by name. Removed NPCs are skipped.
static func person_foe_rows(c: CharacterData, data: GameData, npcs: Dictionary) -> Array:
	var ids := {}
	for id: String in c.wins_by_foe:
		ids[id] = true
	for id: String in c.losses_by_foe:
		ids[id] = true
	var fought: Variant = c.get("fought_foes")
	if fought is Dictionary or fought is Array:
		for id: Variant in fought:
			ids[String(id)] = true
	var rows: Array = []
	for id: String in ids:
		if data.enemies.has(id) or not npcs.has(id):
			continue
		var npc: CharacterData = npcs[id]
		var enemy := Karma.npc_enemy(npc, data, c)
		rows.append({"id": id, "name": npc.name, "wins": int(c.wins_by_foe.get(id, 0)),
			"losses": int(c.losses_by_foe.get(id, 0)), "enemy": enemy, "rival": c.rival == id})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["name"]) < String(b["name"]))
	return rows


## WU-865: rows still waiting for their 'odds now' part, and how many are rated per frame.
var _pending_odds: Array[Dictionary] = []
var _foes_gen: int = 0
const ODDS_PER_FRAME := 3


func _build_foes() -> void:
	_built["foes"] = true
	_pending_odds.clear()
	_foes_gen += 1
	for c in _foes.get_children():
		_foes.remove_child(c)
		c.queue_free()
	var p := GameState.player
	var rows := foe_rows(p, GameState.data)
	var people := person_foe_rows(p, GameState.data, GameState.npcs)
	if rows.is_empty() and people.is_empty():
		var empty := UIStyle.label("No foes yet. Your first fight will be written here.", 16, DIM)
		empty.name = "FoesEmpty"
		_foes.add_child(empty)
		return
	if not people.is_empty():
		var ph := UIStyle.label("People", 18, UIStyle.ACCENT)
		ph.name = "FoesPeople"
		_foes.add_child(ph)
		for r: Dictionary in people:
			_add_foe_row(p, r)
	var realm := -1
	for r: Dictionary in rows:
		if int(r["realm_index"]) != realm:
			realm = int(r["realm_index"])
			_foes.add_child(UIStyle.label(String(r["realm_name"]), 18, UIStyle.ACCENT))
		_add_foe_row(p, r)
	_fill_foe_odds.call_deferred(_foes_gen)


## WU-865: rates a few pending foe rows per frame so opening the page never blocks on dozens of rating sims.
func _fill_foe_odds(gen: int) -> void:
	while not _pending_odds.is_empty():
		if gen != _foes_gen or not is_inside_tree():
			return
		for _i in ODDS_PER_FRAME:
			if _pending_odds.is_empty():
				break
			var it: Dictionary = _pending_odds.pop_front()
			var btn := it["btn"] as Button
			if not is_instance_valid(btn):
				continue
			var p := GameState.player
			var chance := Combat.win_chance_with(p, GameState.data, it["enemy"] as Dictionary, p.combat_tactic)
			var bits: PackedStringArray = it["bits"]
			bits.append("odds now %d in 100" % roundi(chance * 100.0))
			var line2 := " · ".join(bits)
			(it["l2"] as Label).text = line2
			btn.set_meta("line2", line2)
		await get_tree().process_frame


func _add_foe_row(p: CharacterData, r: Dictionary) -> void:
	var enemy: Dictionary = r["enemy"]
	var line1 := "%s%s · won %d, lost %d" % [r["name"], " (rival)" if bool(r.get("rival", false)) else "", r["wins"], r["losses"]]
	var bits := PackedStringArray()
	var clause := Combat.style_clause(p, GameState.data, enemy)
	if clause != "":
		bits.append(clause)
	var line2 := " · ".join(bits)  # WU-865: the odds part is filled lazily (_fill_foe_odds)
	var btn := Button.new()
	btn.name = "Foe_" + String(r["id"])
	btn.focus_mode = Control.FOCUS_ALL
	btn.flat = true
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.custom_minimum_size = Vector2(0, 50)
	btn.set_meta("line1", line1)
	btn.set_meta("line2", line2)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	vb.add_theme_constant_override("separation", 0)
	var l1 := UIStyle.label(line1, 17)
	var l2 := UIStyle.label(line2, 14, DIM)
	l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l2.clip_text = true
	vb.add_child(l1)
	vb.add_child(l2)
	btn.add_child(vb)
	btn.focus_entered.connect(show_row.bind(btn))
	_foes.add_child(btn)
	_pending_odds.append({"btn": btn, "l2": l2, "enemy": enemy, "bits": bits})


func _build_cards(list: Array) -> void:
	_built["journal"] = true
	for c in _cards.get_children():
		_cards.remove_child(c)
		c.queue_free()
	for sec in group_sections(list):
		var card := UIStyle.panel()
		card.name = "card_" + String(sec["section"]).validate_node_name()
		card.set_meta("title", sec["section"])
		var inner := VBoxContainer.new()
		inner.add_theme_constant_override("separation", 4)
		card.add_child(inner)
		inner.add_child(UIStyle.label(sec["section"], 18, UIStyle.ACCENT))
		for e: Dictionary in sec["entries"]:
			inner.add_child(_row(e))
		if sec["section"] == "Around the village":
			var book := UIStyle.button("Village book", func() -> void: book_requested.emit())
			book.name = "VillageBookButton"
			book.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			var cal := UIStyle.button("Calendar", func() -> void: calendar_requested.emit())
			cal.name = "CalendarButton"
			book.focus_entered.connect(show_row.bind(book))
			cal.focus_entered.connect(show_row.bind(cal))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			row.add_child(book)
			row.add_child(cal)
			inner.add_child(row)
		_cards.add_child(card)


func _row(e: Dictionary) -> Control:
	var tone := String(e.get("tone", "normal"))
	var color := Color.WHITE
	if tone == "warning":
		color = UIStyle.CATEGORY_COLORS["warning"]
	elif tone == "dim":
		color = DIM
	var goal := parse_goal(String(e["text"]))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var mark: Control
	if goal.is_empty():
		mark = UIStyle.label("-", 15, color)
	else:
		mark = CheckBox_pixel.new(goal["done"])
	mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(mark)
	if String(e.get("face", "")) != "":  # WU-657
		var face := LogFace.face_rect(String(e["face"]))
		if face != null:
			row.add_child(face)
	var text := RichTextLabel.new()
	text.bbcode_enabled = false
	text.fit_content = true
	text.scroll_active = false
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_font_size_override("normal_font_size", 15)
	text.add_theme_color_override("default_color", color)
	text.text = String(goal["text"]) if not goal.is_empty() else String(e["text"])
	row.add_child(text)
	if String(e.get("write_to", "")) != "":  # WU-653: a friend far away can only be written to
		var id := String(e["write_to"])
		var send := UIStyle.button("Send congratulations", func() -> void: _send_congratulations(id))
		send.name = "Send_" + id
		send.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		send.focus_entered.connect(show_row.bind(send))
		row.add_child(send)
	return row


## WU-660: scroll so the focused control's whole row (all its lines, not only the button) is visible.
func show_row(ctrl: Control) -> void:
	var row: Control = ctrl.get_parent() as Control if ctrl.get_parent() is HBoxContainer else ctrl
	_scroll_to_show.call_deferred(row)


func _scroll_to_show(row: Control) -> void:
	if not is_instance_valid(row) or not row.is_inside_tree():
		return
	var top := int(row.global_position.y - _scroll.global_position.y) + _scroll.scroll_vertical
	var bottom := top + int(row.size.y)
	var view := int(_scroll.size.y)
	if bottom > _scroll.scroll_vertical + view:
		_scroll.scroll_vertical = bottom - view + 4
	if top < _scroll.scroll_vertical:
		_scroll.scroll_vertical = top - 4


## WU-653: write to a far friend, then rebuild the cards (the row is gone) and keep the focus on a tab.
func _send_congratulations(npc_id: String) -> void:
	GameState.send_congratulations(npc_id)
	_build_cards(entries())
	focus_page()


## A 14 px pixel box, ticked when done.
class CheckBox_pixel extends Control:
	var done := false

	func _init(is_done: bool) -> void:
		done = is_done
		custom_minimum_size = Vector2(16, 20)

	func _draw() -> void:
		var r := Rect2(1, 3, 14, 14)
		draw_rect(r, Color(0.12, 0.12, 0.14))
		draw_rect(r, UIStyle.ACCENT.darkened(0.2), false, 2.0)
		if done:
			var ok := Color("7fd36b")
			draw_rect(Rect2(4, 9, 3, 3), ok)
			draw_rect(Rect2(7, 11, 3, 3), ok)
			draw_rect(Rect2(10, 6, 3, 5), ok)
