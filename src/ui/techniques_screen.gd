class_name TechniquesScreen
extends PanelContainer
## Modal technique overview: cultivation methods (the main one first) and known
## techniques (and manuals in the pouch that could be learned) on the left;
## details, mastery and actions (practice, learn, set as main method) on the right.

signal closed

const PRACTICE_DAYS: Array[int] = [7, 30]
const BADGE_WIDTH := 96.0
const LIST_MIN_WIDTH := 420.0
const ROW_EXTRA := 150.0  # icon, margins and the Lv badge beside the name
const ROW_FONT := 18
const ROW_FONT_SMALL := 15
const PANEL_WIDTH := 920.0
const KIND_NAMES := {"cultivation": "Cultivation Art", "combat": "Combat Art", "body": "Body Tempering", "method": "Cultivation Method"}

var _list: VBoxContainer
var _name: Label
var _info: Label
var _description: Label
var _bonuses: Label
var _levels: Label
var _taught: Label
var _mastery: Label
var _payoff: Label
var _xp_bar: ProgressBar
var _actions: HFlowContainer
var _close_button: Button
var _selected := ""
var _scroll: ScrollContainer
var _small_rows := false


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	box.add_child(UIStyle.label("Techniques", 24, UIStyle.ACCENT))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	box.add_child(columns)
	var scroll := ScrollContainer.new()
	_scroll = scroll
	scroll.custom_minimum_size = Vector2(LIST_MIN_WIDTH, 360)  # GFX-370, WU-746: widens to fit names
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)

	var details := VBoxContainer.new()
	details.custom_minimum_size = Vector2(440, 0)
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 8)
	columns.add_child(details)
	_name = UIStyle.label("", 20, UIStyle.ACCENT)
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # GFX-370: the full name lives here
	details.add_child(_name)
	_info = UIStyle.label("", 14, Color(0.7, 0.7, 0.7))
	details.add_child(_info)
	_description = UIStyle.label("", 16)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_description)
	_bonuses = UIStyle.label("", 15, UIStyle.CATEGORY_COLORS["progress"])
	_bonuses.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_bonuses)
	_levels = UIStyle.label("", 15)
	_levels.name = "Levels"
	_levels.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_levels)
	_mastery = UIStyle.label("", 15)
	_mastery.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_mastery)
	_payoff = UIStyle.label("", 14, Color(0.7, 0.7, 0.7))
	_payoff.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_payoff.visible = false
	details.add_child(_payoff)
	_taught = UIStyle.label("", 14, UIStyle.WOOD_HIGHLIGHT)
	_taught.name = "TaughtBy"
	_taught.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_taught)
	_xp_bar = ProgressBar.new()
	_xp_bar.custom_minimum_size = Vector2(420, 14)
	_xp_bar.show_percentage = false
	details.add_child(_xp_bar)
	_actions = HFlowContainer.new()
	_actions.add_theme_constant_override("separation", 8)
	details.add_child(_actions)

	_close_button = UIStyle.button("Close", close)
	box.add_child(_close_button)
	EventBus.player_changed.connect(_on_player_changed_rebuild)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	_selected = ""
	_rebuild()
	visible = true
	_focus_selected.call_deferred()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## Technique ids to list (methods excluded, see method_ids): known ones first
## (by name), then techniques whose manual the character carries but has not
## learned yet (by name).
static func listed_ids(c: CharacterData, data: GameData) -> Array:
	return _known_then_manuals(c, data, false)


## Cultivation method ids to list: the main method first, then other known
## methods, then method manuals in the pouch, and the starter method (never
## "known", always available) last if it is not the main one.
static func method_ids(c: CharacterData, data: GameData) -> Array:
	var main := Techniques.main_method(c, data)
	var out: Array = [main] if main != "" else []
	for id in _known_then_manuals(c, data, true):
		if id != main:
			out.append(id)
	if data.starter_method != "" and not out.has(data.starter_method):
		out.append(data.starter_method)
	return out


static func _known_then_manuals(c: CharacterData, data: GameData, methods: bool) -> Array:
	var by_name := func(a, b): return data.techniques[a].name.naturalnocasecmp_to(data.techniques[b].name) < 0
	var known: Array = c.techniques.keys().filter(func(id): return data.techniques.has(id) and data.techniques[id].is_method() == methods)
	known.sort_custom(by_name)
	var manuals: Array = []
	for def: TechniqueDef in data.techniques.values():
		if def.is_method() == methods and def.manual_item != "" and c.item_count(def.manual_item) > 0 and not Techniques.knows(c, def.id):
			manuals.append(def.id)
	manuals.sort_custom(by_name)
	return known + manuals


func _rebuild() -> void:
	var p := GameState.player
	var data := GameState.data
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var methods := method_ids(p, data)
	var ids := listed_ids(p, data)
	if not methods.has(_selected) and not ids.has(_selected):
		_selected = (methods + ids)[0] if not (methods + ids).is_empty() else ""
	if not methods.is_empty():
		_add_header("Methods", methods.size())
		for tech_id in methods:
			_add_entry(tech_id)
		_add_header("Techniques", ids.size())
	if ids.is_empty():
		_add_hint("You know no techniques. Manuals can be bought or found while exploring.")
	var fighting := combat_hint(p, data, GameState.current_region)
	if fighting != "":
		_add_hint(fighting)
	var names: Array[String] = []
	for tech_id in ids:
		names.append(data.techniques[tech_id].name)
	var font := ThemeDB.fallback_font
	_scroll.custom_minimum_size.x = list_width(names, font, ROW_FONT, PANEL_WIDTH)
	_small_rows = _need_small(names, font, ROW_FONT, PANEL_WIDTH)
	for tech_id in ids:
		_add_entry(tech_id)
	_show_details()


## WU-746: the list column width: wide enough for the longest name plus the badge, between today's width and 46% of the panel.
static func list_width(names: Array[String], font: Font, font_size: int, panel_w: float) -> float:
	var longest := 0.0
	for n in names:
		longest = maxf(longest, font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	return clampf(longest + ROW_EXTRA, LIST_MIN_WIDTH, maxf(LIST_MIN_WIDTH, panel_w * 0.46))


## WU-746: true when the longest name still does not fit at the full row font, so rows use the small font before any ellipsis.
static func _need_small(names: Array[String], font: Font, font_size: int, panel_w: float) -> bool:
	var longest := 0.0
	for n in names:
		longest = maxf(longest, font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	return longest + ROW_EXTRA > maxf(LIST_MIN_WIDTH, panel_w * 0.46)


## WU-270: what the next level opens, e.g. "At level 3 you would beat a Mist Wolf about 62 times in 100 (now 45)."; "" when nothing.
static func payoff_text(c: CharacterData, data: GameData, tech_id: String, region_id: String, today: int, flags: Dictionary = {}) -> String:
	var payoff := Guidance.practice_payoff(c, data, tech_id, region_id, today, flags)
	if payoff.is_empty():
		return ""
	return "At level %d you would beat %s about %d times in 100 (now %d)." % [payoff["level"], Text.a(String(payoff["enemy"])), roundi(float(payoff["next"]) * 100.0), roundi(float(payoff["now"]) * 100.0)]


## WU-119: the guidance line shown while the character knows no combat technique ("" otherwise).
static func combat_hint(c: CharacterData, data: GameData, region_id: String) -> String:
	return Guidance.first_combat_hint(c, data, region_id)


## GFX-370: a small section header with the group's count ("Methods 1").
func _add_header(title: String, count: int) -> void:
	var l := UIStyle.label("%s  %d" % [title, count], 16, Color(0.75, 0.75, 0.75))
	l.name = "Header" + title
	_list.add_child(l)


func _add_hint(text: String) -> void:
	var hint := UIStyle.label(text, 16, Color(0.7, 0.7, 0.7))
	hint.name = "Hint%d" % _list.get_child_count()
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(280, 0)
	_list.add_child(hint)


func _add_entry(tech_id: String) -> void:
	var p := GameState.player
	var data := GameState.data
	var def: TechniqueDef = data.techniques[tech_id]
	# WU-875: the row caption already says "Lv 1/5 · Foundation tier", so the right-hand tag drops its "Lv N"
	var suffix := "" if Techniques.knows(p, tech_id) and realm_mark(p, data, tech_id) != "" else ("Lv %d" % Techniques.level(p, tech_id) if Techniques.knows(p, tech_id) else "(manual)")
	if def.is_method() and Techniques.main_method(p, data) == tech_id:
		suffix = "(main)" if suffix == "" or not Techniques.knows(p, tech_id) else suffix + "  (main)"
	var b := UIStyle.button(def.name, _select.bind(tech_id))
	b.name = tech_id
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if _small_rows:
		b.add_theme_font_size_override("font_size", ROW_FONT_SMALL)
	b.icon = kind_icon(def)
	# WU-771: a name that does not fit wraps (taller row), it is never cut with '...'
	var row_font := ROW_FONT_SMALL if _small_rows else ROW_FONT
	var lines_n := UIStyle.fit_row_name(b, def.name, _scroll.custom_minimum_size.x - ROW_EXTRA, row_font, 40.0)
	b.tooltip_text = def.name
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 40.0)
	var frac := practice_fraction(p, data, tech_id)
	if frac >= 0.0:
		var bar := ProgressBar.new()
		bar.name = "PracticeBar"
		bar.show_percentage = false
		bar.max_value = 1.0
		bar.value = frac
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		bar.offset_top = -6.0
		bar.offset_left = 6.0
		bar.offset_right = -6.0
		bar.offset_bottom = -3.0
		b.add_child(bar)
	UIStyle.style_list_row(b)  # GFX-367
	for state in ["normal", "hover", "pressed", "hover_pressed"]:  # room for the badge on the right
		var box := b.get_theme_stylebox(state).duplicate() as StyleBox
		box.content_margin_right = BADGE_WIDTH
		if not Mentorship.taught_by_lines(p, tech_id, data, GameState.world_flags, GameClock.total_days).is_empty() or realm_mark(p, data, tech_id) != "":
			box.content_margin_bottom = 22.0  # GFX-378: room for the second line
		b.add_theme_stylebox_override(state, box)
	var badge := UIStyle.label(suffix, 14, UIStyle.WOOD_TEXT)
	badge.name = "Badge"
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	badge.offset_left = -BADGE_WIDTH
	badge.offset_right = -8.0
	b.add_child(badge)
	b.toggle_mode = true
	b.button_pressed = tech_id == _selected
	b.focus_entered.connect(_select.bind(tech_id))
	# GFX-378: the "Taught by" line lives inside its row (second line, smaller), so it is clearly that row's.
	var lines := Mentorship.taught_by_lines(p, tech_id, data, GameState.world_flags, GameClock.total_days)
	var mark := realm_mark_short(p, data, tech_id)  # WU-738/869: the realm mark leads, "Taught by" is trimmed first
	lines = row_caption_lines(mark, lines)
	if not lines.is_empty():
		b.custom_minimum_size.y = b.custom_minimum_size.y + 18.0 if lines_n > 1 else 58.0
		var l := UIStyle.label(" · ".join(lines), 13, UIStyle.CATEGORY_COLORS["warning"] if mark != "" else (UIStyle.WOOD_HIGHLIGHT if lines[0].ends_with("ready") else UIStyle.WOOD_DIM))
		l.name = "Taught_" + tech_id
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS  # WU-836: a long line ends in '...', not mid-letter
		l.tooltip_text = l.text
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		l.offset_left = 10.0
		l.offset_right = -BADGE_WIDTH
		l.offset_top = -24.0
		l.offset_bottom = -8.0
		b.add_child(l)
	_list.add_child(b)


## WU-868: a row's caption is one short line: the realm mark, else just the status after the '\u00b7' of the first "Taught by" line
## (the teacher's name and the rest live in the detail panel).
static func row_caption_lines(mark: String, taught: PackedStringArray) -> PackedStringArray:
	if mark != "":
		return PackedStringArray([mark])
	if taught.is_empty():
		return PackedStringArray()
	var parts := taught[0].split(" \u00b7 ")
	return PackedStringArray([parts[parts.size() - 1].substr(0, 1).to_upper() + parts[parts.size() - 1].substr(1) if parts.size() > 1 else taught[0]])


## WU-868: "Now (Lv 1): +3 attack. Next (Lv 2): +6 attack." for a known, non-method art with per-level bonuses; "" otherwise.
static func levels_text(c: CharacterData, data: GameData, tech_id: String) -> String:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or def.is_method() or not Techniques.knows(c, tech_id):
		return ""
	var lvl := Techniques.level(c, tech_id)
	var now := Techniques.describe_bonuses_at(c, data, tech_id, lvl)
	if now == "":
		return ""
	var text := "Now (Lv %d): %s" % [lvl, now]
	if lvl < def.max_level:
		text += "\nNext (Lv %d): %s" % [lvl + 1, Techniques.describe_bonuses_at(c, data, tech_id, lvl + 1)]
	return text


## WU-869: the one-line row caption, "Lv 1/5 · Foundation tier" (the detail keeps realm_mark's long form).
static func realm_mark_short(c: CharacterData, data: GameData, tech_id: String) -> String:
	if realm_mark(c, data, tech_id) == "":
		return ""
	return "Lv %d/%d · %s tier" % [Techniques.level(c, tech_id), Techniques.typical_level(data, c.realm_index, tech_id), data.realms[c.realm_index].short_label()]


## WU-738: "Lv 2 of 3 for Foundation" when a known combat/body art is below the level typical for the realm, else "".
static func realm_mark(c: CharacterData, data: GameData, tech_id: String) -> String:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or (def.kind != "combat" and def.kind != "body") or not Techniques.knows(c, tech_id):
		return ""
	var target := Techniques.typical_level(data, c.realm_index, tech_id)
	var lvl := Techniques.level(c, tech_id)
	if lvl >= target:
		return ""
	return "Lv %d of %d for %s" % [lvl, target, data.realms[c.realm_index].name]


## WU-551: share of the practice to the next level done (0..1); -1 when there is no bar (unknown, mastered or capped).
static func practice_fraction(c: CharacterData, data: GameData, tech_id: String) -> float:
	var def: TechniqueDef = data.techniques.get(tech_id)
	if def == null or not Techniques.knows(c, tech_id) or Techniques.level(c, tech_id) >= def.max_level:
		return -1.0
	var needed := def.xp_to_next(Techniques.level(c, tech_id))
	if needed <= 0.0:
		return -1.0
	return clampf(float(c.techniques[tech_id]["xp"]) / needed, 0.0, 1.0)


## WU-551: icon glyph name per art: method, combat, movement (speed-bonus or speed buff), defense (body / defense bonus).
static func kind_glyph(def: TechniqueDef) -> String:
	if def.is_method():
		return "method"
	var speedy: bool = float(def.bonuses.get("speed", 0)) > 0.0 or float(def.activation.get("buff", {}).get("speed", 0)) > 0.0
	if def.kind == "body" or (float(def.bonuses.get("defense", 0)) > 0.0 and not speedy):
		return "defense"
	var hits: bool = float(def.bonuses.get("attack", 0)) > 0.0 or float(def.activation.get("buff", {}).get("attack", 0)) > 0.0
	if speedy and not hits:
		return "movement"
	return "combat"


static var _icon_cache: Dictionary = {}


## A small 16x16 drawn glyph for the art's kind (cached).
static func kind_icon(def: TechniqueDef) -> Texture2D:
	var glyph := kind_glyph(def)
	if _icon_cache.has(glyph):
		return _icon_cache[glyph]
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var col := Color(0.95, 0.8, 0.4)
	match glyph:
		"method":  # a lotus-like diamond of qi
			for i in 8:
				for x in range(8 - i, 8 + i):
					img.set_pixel(x, 2 + i, col)
					img.set_pixel(x, 13 - i, col)
		"combat":  # a sword: blade and guard
			for i in 11:
				img.set_pixel(3 + i, 12 - i, col)
				img.set_pixel(4 + i, 12 - i, col)
			for i in 6:
				img.set_pixel(2 + i, 9 + (i - 3 if i > 3 else 0), col)
			img.set_pixel(2, 13, col)
			img.set_pixel(3, 13, col)
		"movement":  # speed chevrons
			for k in 2:
				for i in 6:
					var cx := 3 + k * 5 + (3 - absi(i - 3))
					img.set_pixel(cx, 2 + i * 2, col)
					img.set_pixel(cx, 3 + i * 2, col)
		"defense":  # a shield
			for y in 14:
				var half := 6 if y < 8 else 6 - (y - 7)
				for x in range(8 - half, 8 + half):
					img.set_pixel(x, 1 + y, col)
	var tex := ImageTexture.create_from_image(img)
	_icon_cache[glyph] = tex
	return tex


func _select(tech_id: String) -> void:
	if tech_id == _selected:
		return
	_selected = tech_id
	for b in _list.get_children():
		if b is Button:
			b.set_pressed_no_signal(b.name == tech_id)
	_show_details()


func _show_details() -> void:
	var p := GameState.player
	var data := GameState.data
	for child in _actions.get_children():
		_actions.remove_child(child)
		child.queue_free()
	var def: TechniqueDef = data.techniques.get(_selected)
	for c in [_name, _info, _description, _bonuses, _mastery, _xp_bar]:
		c.visible = def != null
	_levels.text = ""
	_levels.visible = false
	_taught.text = ""
	_taught.visible = false
	_payoff.visible = false
	if def == null:
		return
	_name.text = def.name
	var element := "any root" if def.element == "" else "%s element" % def.element.capitalize()
	var min_realm: RealmDef = data.realms[data.realm_index_of(def.min_realm)]
	_info.text = "%s  |  %s  |  requires %s" % [KIND_NAMES.get(def.kind, def.kind.capitalize()), element, min_realm.name]
	var is_main := def.is_method() and Techniques.main_method(p, data) == def.id
	if is_main:
		_info.text += "  |  your main method"
	_description.text = def.description
	_levels.text = levels_text(p, data, def.id)
	_levels.visible = _levels.text != ""
	var taught := Mentorship.taught_by_lines(p, def.id, data, GameState.world_flags, GameClock.total_days)
	_taught.text = "\n".join(taught)
	_taught.visible = not taught.is_empty()
	var bonuses := method_text(p, data, def.id)
	if def.id == data.starter_method and not Techniques.knows(p, def.id):
		_bonuses.text = bonuses
		_mastery.text = "Every cultivator knows this method; it cannot be practiced further."
		_xp_bar.visible = false
	elif Techniques.knows(p, def.id):
		_bonuses.text = bonuses
		var lvl := Techniques.level(p, def.id)
		if Techniques.is_mastered(p, data, def.id):
			_mastery.text = "Lv %d of %d (mastered)" % [lvl, def.max_level]
			_xp_bar.max_value = 1.0
			_xp_bar.value = 1.0
		else:
			var needed := def.xp_to_next(lvl)
			var have := float(p.techniques[def.id]["xp"])
			_mastery.text = "Lv %d of %d   %d / %d practice to Lv %d   ~%.1f per day" % [lvl, def.max_level, int(have), int(needed), lvl + 1, Techniques.xp_per_day(p)]
			var to_next := Techniques.days_to_next(p, data, def.id)
			if to_next > 0:
				_mastery.text += ", %s to level %d" % [Text.count_of(to_next, "day"), lvl + 1]
			_xp_bar.max_value = needed
			_xp_bar.value = have
			var lag := realm_mark(p, data, def.id)
			if lag != "":
				var typical := Techniques.typical_level(data, p.realm_index, def.id)
				_mastery.text += "\nA %s cultivator usually holds Lv %d: about %s of practice." % [data.realms[p.realm_index].name, typical, Text.count_of(Techniques.days_to_level(p, data, def.id, typical), "day")]
			_payoff.text = payoff_text(p, data, def.id, GameState.current_region, GameClock.total_days, GameState.world_flags)
			_payoff.visible = _payoff.text != ""
			if to_next > 0 and not PRACTICE_DAYS.has(to_next):
				var to_level := UIStyle.button("Practice to level %d (%s)" % [lvl + 1, Calendar.format_duration(to_next)], _practice.bind(to_next))
				to_level.name = "PracticeToLevel"
				_actions.add_child(to_level)
			for days in PRACTICE_DAYS:
				_actions.add_child(UIStyle.button("Practice %s" % Calendar.format_duration(days), _practice.bind(days)))
		if not def.activation.is_empty():
			_bonuses.text = Techniques.describe_activation(p, data, def.id)
			var activate := UIStyle.button("Activate (-%s)" % Text.count_of(int(def.activation.get("lifespan_cost", 0)), "year"), _activate)
			activate.disabled = Techniques.can_activate(p, data, def.id) != ""
			_actions.add_child(activate)
	else:
		_bonuses.text = "At level 1: %s" % bonuses if def.activation.is_empty() else Techniques.describe_activation(p, data, def.id)
		if def.is_method():
			_bonuses.text = bonuses
		_xp_bar.visible = false
		var reason := Techniques.can_learn(p, data, def.id)
		_mastery.text = reason if reason != "" else "You carry the manual for this technique."
		var learn := UIStyle.button("Learn", _learn)
		learn.disabled = reason != ""
		_actions.add_child(learn)
	if def.is_method() and not is_main and (def.id == data.starter_method or Techniques.knows(p, def.id)):
		var reason := Techniques.check_set_main(p, data, def.id)
		var set_main := UIStyle.button("Set as main method (%s)" % Calendar.format_duration(data.method_switch_days), _set_main)
		set_main.name = "SetMain"
		set_main.disabled = reason != ""
		_actions.add_child(set_main)
		if reason != "":
			_mastery.text += "\n" + reason


## Bonus text for the details panel: for a method its rate and realm cap
## (Techniques.describe_method), plus per-level bonuses that only apply while
## it is the main method.
static func method_text(c: CharacterData, data: GameData, tech_id: String) -> String:
	var def: TechniqueDef = data.techniques[tech_id]
	var bonuses := Techniques.describe_bonuses(c, data, tech_id)
	if not def.is_method():
		return bonuses
	var text := Techniques.describe_method(c, data, tech_id)
	if bonuses != "":
		text += "\n%s while it is your main method" % bonuses
	return text


func _practice(days: int) -> void:
	GameState.practice_technique(_selected, days)
	_focus_first_action.call_deferred()


func _activate() -> void:
	GameState.activate_technique(_selected)
	_focus_first_action.call_deferred()


func _set_main() -> void:
	GameState.set_main_method(_selected)
	_focus_selected.call_deferred()


func _learn() -> void:
	GameState.learn_technique(_selected)
	_focus_selected.call_deferred()


func _focus_selected() -> void:
	var b := _list.get_node_or_null(NodePath(_selected)) as Button
	if b != null:
		b.grab_focus()
	else:
		_close_button.grab_focus()


func _focus_first_action() -> void:
	for child in _actions.get_children():
		if child is Button and not child.disabled and not child.is_queued_for_deletion():
			child.grab_focus()
			return
	_focus_selected()


func _on_player_changed_rebuild() -> void:
	if visible:
		_rebuild()
