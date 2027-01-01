class_name CombatReport
extends PanelContainer
## Modal blow-by-blow report shown after a fight (EventBus.combat_finished).
## After beating a cultivator it offers "Devour their cultivation"
## (GameState.devour, DEM-001); the chance passes when the report closes.

signal closed

var _title: Label
var _rated: Label
var _log: RichTextLabel
var _devour_button: Button
var _close_button: Button
var _player_bar: ProgressBar
var _enemy_bar: ProgressBar
var _skip_button: Button
var _stage: DuelStage
var _names: HBoxContainer
var _you_name: Label
var _foe_name: Label
var _friendly: bool = false
## WU-773: false when the foe was beaten in a non-lethal fight, so a beaten person kneels instead of lying down.
var lethal: bool = true
## WU-548: the friendly spar's result block (verdict, practice, favor), shown under the log.
var _spar_lines: PackedStringArray = PackedStringArray()
var _timer: Timer

# Playback state (WU-036): lines revealed so far and what to show once done.
var _lines: PackedStringArray = PackedStringArray()
var _trace: Array = []
var _shown: int = 0
var _color: Color = Color.WHITE
var _victory: bool = false
var style_learned: String = ""  ## WU-866: a foe style this fight revealed; set before show_fight
## WU-878: the short odds recap shown once the fight has resolved ("" = keep the rating line); set before show_fight
var recap: String = ""
var _counter_box: VBoxContainer
var _counter_line: Label
var _counter_buttons: HBoxContainer
var _advice: String = ""
var _spoils: PackedStringArray = PackedStringArray()
var playing: bool = false
## WU-413: the friend who fought at your side ("" = none); set before show_fight.
var companion_name: String = ""
var _companion: Label
## WU-536: Combat.summary lines for a fight that was never in doubt ([] = show every blow); set before show_fight.
var summary: Array[String] = []
var _collapsed: bool = false
var _noted: bool = false  # advice/spoils already in the log
var _blows_button: Button
## WU-851: the log tells the fight, not every swing; plain runs collapse into one line until "Full log".
var _short: bool = false
var _plan: Array = []
var _log_rows: int = 0

const TICK_SECONDS: float = 0.25
## WU-848: rows the log holds from the first blow; it grows with each line up to the planned height.
const PLAY_MIN_ROWS := 4
var _planned_log: float = 0.0


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(620, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	_title = UIStyle.label("", 24)
	box.add_child(_title)
	_rated = UIStyle.label("", 15)
	_rated.name = "Rated"
	_rated.visible = false
	box.add_child(_rated)
	_stage = DuelStage.new()
	_stage.name = "Stage"
	box.add_child(_stage)
	_names = HBoxContainer.new()
	_names.add_theme_constant_override("separation", 12)
	box.add_child(_names)
	_you_name = _make_name("You")
	_foe_name = _make_name("Foe")
	var bars := HBoxContainer.new()
	bars.add_theme_constant_override("separation", 12)
	box.add_child(bars)
	_player_bar = _make_bar(bars, "You", UIStyle.ACCENT)
	_enemy_bar = _make_bar(bars, "Foe", UIStyle.CATEGORY_COLORS["danger"])
	_companion = UIStyle.label("", 14, UIStyle.ACCENT)
	_companion.name = "Companion"
	_companion.visible = false
	box.add_child(_companion)
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.custom_minimum_size = Vector2(596, 360)
	_log.add_theme_font_size_override("normal_font_size", 15)
	box.add_child(_log)
	_devour_button = UIStyle.button("", _devour)
	_devour_button.name = "Devour"
	UIStyle.tint_button_text(_devour_button, UIStyle.CATEGORY_COLORS["danger"])
	box.add_child(_devour_button)
	_blows_button = UIStyle.button("Full log", show_every_blow)
	_blows_button.name = "ShowBlows"
	_blows_button.visible = false
	box.add_child(_blows_button)
	_skip_button = UIStyle.button("Skip", skip)
	_skip_button.name = "Skip"
	box.add_child(_skip_button)
	_counter_box = VBoxContainer.new()
	_counter_box.name = "CounterHint"
	_counter_box.visible = false
	box.add_child(_counter_box)
	_counter_line = UIStyle.label("", 15, UIStyle.ACCENT)
	_counter_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_counter_line.custom_minimum_size = Vector2(596, 0)
	_counter_box.add_child(_counter_line)
	_counter_buttons = HBoxContainer.new()
	_counter_buttons.add_theme_constant_override("separation", 12)
	_counter_box.add_child(_counter_buttons)
	_close_button = UIStyle.button("Continue", close)
	box.add_child(_close_button)
	_timer = Timer.new()
	_timer.wait_time = TICK_SECONDS
	_timer.timeout.connect(tick)
	add_child(_timer)


## WU-878: "Your odds were Easy (95 in 100) on Auto." for the resolved report (no hp, no style clause); "" for a friendly spar.
static func recap_line(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	if bool(enemy.get("friendly", false)):
		return ""
	var chance := Combat.win_chance(c, data, enemy)
	var line := "Your odds were %s (%d in 100)" % [Combat.odds_label_for(chance, ""), roundi(chance * 100.0)]
	var tactic := Combat.tactic_suffix(c, data).strip_edges().trim_prefix("(").trim_suffix(")")
	return line + (" on %s." % tactic if tactic != "" else ".")


## "Your odds before the fight: Even, 55 in 100." from the enemy as the fight began
## (WU-104), or "" for a friendly spar.
static func rating_line(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	if bool(enemy.get("friendly", false)):
		return ""
	var line := "Your odds before the fight%s: %s." % [Combat.tactic_suffix(c, data), UIStyle.odds_text(c, data, enemy, bool(enemy.get("lethal", false)))]
	var clause := Combat.style_clause(c, data, enemy)  # SIM-404
	return line if clause == "" else "%s · %s" % [line, clause]


## "Xiao Ling fights at your side" for the report header ("" when nobody came).
static func companion_line(friend: String) -> String:
	return "%s fights at your side" % friend if friend != "" else ""


const LOG_PAD := 6.0


## Height of the fight log for `rows` lines: short fights get a short panel (WU-087).
static func log_height(rows: int) -> float:
	return clampf(rows * 22.0 + 14.0, 96.0, 360.0)


## The most the log may take so the stage, bars and buttons still fit a viewport `height` px tall (GFX-028).
static func log_room(height: float) -> float:
	return maxf(height - 420.0, 120.0)


func _make_name(text: String) -> Label:
	var l := UIStyle.label(text, 14, Color("bbbbbb"))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_names.add_child(l)
	return l


func _make_bar(parent: Control, caption: String, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(290, 24)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.show_percentage = false
	bar.add_theme_font_size_override("font_size", 14)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("fill", fill)
	var track := StyleBoxFlat.new()  # visible when empty, so the loser's bar still shows
	track.bg_color = Color(0.2, 0.2, 0.26)
	track.set_border_width_all(1)
	track.border_color = Color(0.45, 0.45, 0.55)
	bar.add_theme_stylebox_override("background", track)
	bar.set_meta("caption", caption)
	# WU-741: "176 / 200" centred in the bar, outlined for contrast.
	var num := UIStyle.label("", 13, Color.WHITE)
	num.name = "Numbers"
	num.set_anchors_preset(Control.PRESET_FULL_RECT)
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num.add_theme_constant_override("outline_size", 4)
	bar.add_child(num)
	parent.add_child(bar)
	return bar


func _set_bar(bar: ProgressBar, hp: int, max_hp: int) -> void:
	bar.max_value = maxi(max_hp, 1)
	bar.value = hp
	bar.tooltip_text = "%s: %d / %d hp" % [bar.get_meta("caption"), hp, max_hp]
	var num := bar.get_node_or_null("Numbers") as Label
	if num != null:
		num.text = bar_text(hp, max_hp)
		var ratio := clampf(float(maxi(hp, 0)) / float(maxi(max_hp, 1)), 0.0, 1.0)
		var dark := bar_text_is_dark(ratio)
		num.add_theme_color_override("font_color", bar_text_color(ratio))
		num.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.85) if dark else Color.BLACK)


## WU-741: the numbers drawn in an hp bar, "176 / 200" (never below 0).
## WU-743: dark ink over the fill (the centre is under it at 50% or more), white over the empty track.
static func bar_text_is_dark(fill_ratio: float) -> bool:
	return fill_ratio >= 0.5


static func bar_text_color(fill_ratio: float) -> Color:
	return Color("#2a1d10") if bar_text_is_dark(fill_ratio) else Color.WHITE


static func bar_text(hp: int, max_hp: int) -> String:
	return "%d / %d" % [maxi(hp, 0), maxi(max_hp, 1)]


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if playing:
			skip()
		else:
			close()


## `trace`: Combat.resolve's per-line [your hp, foe hp]; with it (and the
## "Animate fights" setting) the lines are revealed one at a time. Without
## it, or with the setting off, the report is complete at once.
func show_fight(enemy_name: String, victory: bool, lines: PackedStringArray, advice: String = "", spoils: PackedStringArray = PackedStringArray(), trace: Array = [], player_max: int = 0, enemy_max: int = 0, friendly: bool = false, rated: String = "", enemy_id: String = "", enemy_tags: Array = []) -> void:
	_color = UIStyle.ACCENT if victory else UIStyle.CATEGORY_COLORS["danger"]
	_victory = victory
	_advice = advice
	_spoils = spoils
	_lines = lines
	_trace = trace
	_title.text = "Friendly spar: %s" % enemy_name if friendly else "%s: %s" % ["Victory" if victory else "Defeat", enemy_name]
	_title.add_theme_color_override("font_color", _color)
	_rated.text = rated
	_rated.visible = rated != "" and not friendly
	_companion.text = companion_line(companion_name)
	_companion.visible = companion_name != ""
	_log.clear()
	_noted = false
	_spar_lines = PackedStringArray()
	_collapsed = not summary.is_empty() and not lines.is_empty()
	_plan = short_plan(lines)
	_short = not _collapsed and plan_collapses(_plan)
	_log_rows = 0
	_blows_button.visible = false
	var shown_rows := (summary.size() + 1) if _collapsed else (plan_rows(_plan) if _short else lines.size())
	_log.custom_minimum_size.y = minf(log_height(shown_rows + spoils.size() + (4 if advice != "" else 0)), log_room(get_viewport_rect().size.y if is_inside_tree() else 800.0))
	_planned_log = _log.custom_minimum_size.y
	_shown = 0
	var has_bars := trace.size() >= lines.size() and not trace.is_empty() and player_max > 0 and enemy_max > 0
	_player_bar.get_parent().visible = has_bars
	_names.visible = has_bars
	_foe_name.text = enemy_name
	if has_bars:
		_player_bar.set_meta("max", player_max)
		_enemy_bar.set_meta("max", enemy_max)
		_set_bar(_player_bar, player_max, player_max)
		_set_bar(_enemy_bar, enemy_max, enemy_max)
		_enemy_bar.set_meta("caption", enemy_name)
	_friendly = friendly
	_stage.visible = has_bars
	_stage.setup(enemy_id, enemy_tags)
	playing = has_bars and bool(Settings.get_value("animate_fights")) and not _collapsed
	visible = true
	_devour_button.visible = false
	if playing:
		_log.custom_minimum_size.y = minf(log_height(PLAY_MIN_ROWS), _planned_log)  # WU-848: grows with the lines
		_close_button.disabled = true
		_skip_button.visible = true
		_timer.start()
		_skip_button.grab_focus.call_deferred()
	else:
		skip()


## One more line (and the bars it leads to). Public so tests can step it.
func tick() -> void:
	if not playing:
		return
	_reveal(_shown)
	_shown += 1
	if _shown >= _lines.size():
		_finish()


func _reveal(i: int, sound: bool = true) -> void:
	var line := _lines[i]
	if i == 0:
		line = "[color=#%s]%s[/color]" % [_color.to_html(false), line]
	elif i == _lines.size() - 1:
		line = finishing_line(line, _color)
	else:
		line = styled_line(line)
	if _short:
		var pre: String = _plan[i]["pre"]
		if pre != "":
			_log.append_text(pre + "\n")
			_log_rows += 1
		if not bool(_plan[i]["keep"]):
			line = ""
	if line != "" or not _short:
		_log.append_text(line + "\n")
		_log_rows += 1
	if playing:
		_grow_log(_log_rows)
	if i < _trace.size() and _player_bar.get_parent().visible:
		_set_bar(_player_bar, int(_trace[i][0]), int(_player_bar.get_meta("max")))
		_set_bar(_enemy_bar, int(_trace[i][1]), int(_enemy_bar.get_meta("max")))
		var prev: Array = [int(_player_bar.get_meta("max")), int(_enemy_bar.get_meta("max"))] if i == 0 else _trace[i - 1]
		if sound:
			var side := DuelStage.blow_side(prev, _trace[i])
			var struck := 1 if side == 1 else 0
			var heavy := side != 0 and MotionFx.is_heavy_hit(int(prev[struck]) - int(_trace[i][struck]), int(_player_bar.get_meta("max") if struck == 0 else _enemy_bar.get_meta("max")))
			_stage.element = DuelStage.element_of_technique(GameState.data, DuelStage.technique_of(_lines[i]))
			_stage.blow(side, _lines[i].contains("critically"), heavy)
			_stage.show_blow(DuelStage.blow_info(prev, _trace[i], _lines[i]), DuelStage.technique_of(_lines[i]))
	if sound and _is_hit(_lines[i]):
		Audio.play(_sound_for_line(_lines[i]))


## WU-848: the log fits the `lines` revealed so far (at least PLAY_MIN_ROWS), never past its planned height.
func _grow_log(lines: int) -> void:
	_log.custom_minimum_size.y = minf(log_height(maxi(lines, PLAY_MIN_ROWS)), maxf(_planned_log, log_height(PLAY_MIN_ROWS)))


## WU-851: a line worth keeping in the short log: anything but a plain exchange
## ("You strike for 7. (Foe: 26 hp)" / "Foe charges you for 9. (You: 31 hp)"; WU-852: also with a blow word,
## "You strike: a solid blow for 7."), i.e. technique and element strikes, crits, dodges, barriers, talismans, allies.
static func is_plain_exchange(line: String) -> bool:
	if not (line.contains(" for ") and line.contains(" hp)")):
		return false
	for marker in [" with ", "critically", "evade", "barrier", "burn", "hurl", "owes you", "heal", "injur"]:
		if line.contains(marker):
			return false
	return line.begins_with("You strike") or line.contains("(You: ")


## Per line: {keep, pre}. The opening, the closing, the last two lines and every special line are kept; a run of
## 2+ plain lines before a kept line is replaced by `pre`, "N exchanges: you deal X, take Y (You: hp)".
static func short_plan(lines: PackedStringArray) -> Array:
	var plan: Array = []
	var n := lines.size()
	var run: Array[int] = []
	for i in n:
		var plain := i > 0 and i < n - 1 and i < n - 3 and is_plain_exchange(lines[i])
		if plain:
			run.append(i)
			plan.append({"keep": false, "pre": ""})
			continue
		var pre := ""
		if run.size() >= 2:
			pre = _run_summary(lines, run)
		elif run.size() == 1:
			plan[run[0]]["keep"] = true
		run = []
		plan.append({"keep": true, "pre": pre})
	return plan


static func _run_summary(lines: PackedStringArray, run: Array[int]) -> String:
	var dealt := 0
	var taken := 0
	var hp := ""
	var you_n := 0
	var foe_n := 0
	var re := RegEx.new()
	re.compile(" for (\\d+)\\.")
	for i in run:
		var m := re.search(lines[i])
		var dmg := int(m.get_string(1)) if m != null else 0
		if lines[i].begins_with("You "):
			dealt += dmg
			you_n += 1
		else:
			taken += dmg
			foe_n += 1
			var at := lines[i].rfind("(You: ")
			if at >= 0:
				hp = lines[i].substr(at + 1).trim_suffix(")")
	var text := "%d exchanges: you deal %d, take %d" % [maxi(you_n, foe_n), dealt, taken]
	if hp != "":
		text += " (%s)" % hp
	return "[color=#aaaaaa]%s[/color]" % text


## True when the plan hides at least one line.
static func plan_collapses(plan: Array) -> bool:
	for e: Dictionary in plan:
		if not bool(e["keep"]):
			return true
	return false


## Log rows the short plan shows.
static func plan_rows(plan: Array) -> int:
	var rows := 0
	for e: Dictionary in plan:
		rows += (1 if bool(e["keep"]) else 0) + (1 if String(e["pre"]) != "" else 0)
	return rows


## The last log line: larger, bold, in the result color.
static func finishing_line(line: String, color: Color) -> String:
	return "[b][font_size=19][color=#%s]%s[/color][/font_size][/b]" % [color.to_html(false), line]


## BBCode tone for a middle log line: blows that hit you in the warning color,
## crushing blows (either way) in the accent, talisman and ally lines dim-accent,
## your own blows and the rest plain.
static func styled_line(line: String) -> String:
	var tint := Color.WHITE
	if line.contains(Combat.BLOW_WORD_CRUSHING):
		tint = UIStyle.ACCENT
	elif line.begins_with("You burn ") or line.begins_with("You hurl ") or line.contains("who owes you a debt"):
		tint = UIStyle.ACCENT.darkened(0.35)
	elif line.contains(" hits you") or line.contains(" attacks with ") or (line.contains(" for ") and line.contains("(You: ") and not line.begins_with("You ")):
		tint = UIStyle.CATEGORY_COLORS["warning"]
	if tint == Color.WHITE:
		return line
	return "[color=#%s]%s[/color]" % [tint.to_html(false), line]


## Sound name for a log line by blow weight (hits only; callers check _is_hit).
static func _sound_for_line(line: String) -> String:
	if line.contains(Combat.BLOW_WORD_CRUSHING):
		return "hit_heavy"
	if line.contains(Combat.BLOW_WORD_GLANCING):
		return "hit_light"
	return "hit"


func _is_hit(line: String) -> bool:
	return line.contains(" for ")


## Shows everything at once (Skip, accept/cancel, or animation off).
func skip() -> void:
	if not visible:
		return
	_stage.clear_floaters()
	if _collapsed:
		_render_summary()
	elif _shown < _lines.size():
		while _shown < _lines.size():
			_reveal(_shown, false)
			_shown += 1
	_finish()


## The short report: summary lines, then the closing "collapses" line (which also sets the final bars).
func _render_summary() -> void:
	if _shown >= _lines.size():
		return
	for line in summary:
		_log.append_text(line + "\n")
	_shown = _lines.size() - 1
	_reveal(_shown, false)
	_shown = _lines.size()
	_blows_button.visible = true
	_blows_button.text = "Show every blow"


## Expands the short report into the full blow-by-blow in place.
func show_every_blow() -> void:
	if not _collapsed and not _short:
		return
	_collapsed = false
	_short = false
	_log_rows = 0
	_blows_button.visible = false
	_log.clear()
	_noted = false
	_shown = 0
	while _shown < _lines.size():
		_reveal(_shown, false)
		_shown += 1
	_log.custom_minimum_size.y = minf(log_height(_lines.size() + _spoils.size() + (2 if _advice != "" else 0)), log_room(get_viewport_rect().size.y if is_inside_tree() else 800.0))
	_append_endnotes()
	fit_log()
	_close_button.grab_focus.call_deferred()


## WU-548: the result block of a friendly spar; appended at once if the report has already finished, else when it does.
func show_spar_result(lines: PackedStringArray) -> void:
	if not _friendly or not visible:
		return
	_spar_lines = lines
	if _noted:
		_append_spar_result()


func _append_spar_result() -> void:
	if _spar_lines.is_empty():
		return
	var rows: Array[String] = []
	for i in _spar_lines.size():
		rows.append(("[b]%s[/b]" if i == 0 else "%s") % _spar_lines[i])
	_log.append_text("[color=#%s]%s[/color]\n" % [UIStyle.ACCENT.to_html(false), "\n".join(rows)])
	_log.custom_minimum_size.y = minf(_log.custom_minimum_size.y + 22.0 * _spar_lines.size(), log_room(get_viewport_rect().size.y if is_inside_tree() else 800.0))
	_spar_lines = PackedStringArray()


func _append_endnotes() -> void:
	if _noted:
		return
	_noted = true
	_append_spar_result()
	if not _victory and _advice != "":
		_log.append_text("[color=#%s]%s[/color]\n" % [UIStyle.CATEGORY_COLORS["warning"].to_html(false), _advice])
	if _victory and not _spoils.is_empty():
		_log.append_text("[color=#%s]Spoils: %s[/color]\n" % [UIStyle.ACCENT.to_html(false), ", ".join(_spoils)])


func _finish() -> void:
	var was_playing := playing
	playing = false
	_timer.stop()
	_skip_button.visible = false
	_close_button.disabled = false
	if recap != "" and not _friendly:
		_rated.text = recap
		_rated.visible = true
	_stage.clear_fx()
	if _short:
		_blows_button.text = "Full log"
		_blows_button.visible = true
	if _stage.visible:
		_stage.show_end_pose(_victory, _friendly, was_playing, lethal)
	_append_endnotes()
	fit_log()
	_show_devour(_victory)
	_show_counter_hint()
	_close_button.grab_focus.call_deferred()


## WU-700: once the report is complete the log shrinks to its text, so no empty band sits above the buttons.
func fit_log() -> void:
	var room := log_room(get_viewport_rect().size.y if is_inside_tree() else 800.0)
	_log.custom_minimum_size.y = clampf(float(_log.get_content_height()) + LOG_PAD, 48.0, minf(maxf(room, 48.0), 360.0))


## "Devour their cultivation (+N qi, alignment -100, heart demon risk 25%)".
static func devour_label(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	return "Devour their cultivation (+%s qi, alignment %+d, heart demon risk %d%%)" % [
		Text.qi_amount(Cultivation.fixed_qi(c, data, float(Devouring.qi_gain(data, enemy)))), int(Devouring.rules(data).get("alignment", 0)), roundi(Devouring.heart_demon_chance(c, data) * 100.0)]


func _show_devour(victory: bool) -> void:
	var enemy: Dictionary = GameState.devour_target
	_devour_button.visible = victory and not enemy.is_empty()
	if not _devour_button.visible:
		return
	_devour_button.text = devour_label(GameState.player, GameState.data, enemy)
	var reason := Devouring.check_devour(GameState.player, GameState.data, enemy)
	_devour_button.disabled = reason != ""
	_devour_button.tooltip_text = reason
	if reason != "":
		_devour_button.text += " (%s)" % reason


## WU-866: the counter line for a style this fight just taught, with 'Use <counter>' / 'Use Auto' buttons.
## Pure part: the line, or "" when nothing should show (no style, no counter, or the counter already stands).
static func counter_line(c: CharacterData, data: GameData, style: String) -> String:
	var counter := Combat.tactic_counter(style, data)
	if style == "" or counter == "" or c.combat_tactic == counter:
		return ""
	var name := String(data.combat_tactics.get(counter, {}).get("name", counter))
	var line := "It fights like %s: %s counters it." % [Combat.style_phrase(style), name]
	if c.combat_tactic == "auto":
		line += " (Auto will use it next time.)"
	return line


func _show_counter_hint() -> void:
	for ch in _counter_buttons.get_children():
		_counter_buttons.remove_child(ch)
		ch.queue_free()
	var line := counter_line(GameState.player, GameState.data, style_learned) if not _friendly else ""
	_counter_box.visible = line != ""
	if line == "":
		return
	_counter_line.text = line
	if GameState.player.combat_tactic == "auto":
		return
	var counter := Combat.tactic_counter(style_learned, GameState.data)
	var cname := String(GameState.data.combat_tactics.get(counter, {}).get("name", counter))
	var use := UIStyle.button("Use %s" % cname, _set_tactic.bind(counter))
	use.name = "UseCounter"
	_counter_buttons.add_child(use)
	if GameState.data.combat_tactics.has("auto"):
		var auto := UIStyle.button("Use Auto", _set_tactic.bind("auto"))
		auto.name = "UseAuto"
		_counter_buttons.add_child(auto)


func _set_tactic(id: String) -> void:
	GameState.set_combat_tactic(id)
	for ch in _counter_buttons.get_children():
		_counter_buttons.remove_child(ch)
		ch.queue_free()
	_counter_line.text = "Tactic set: %s." % String(GameState.data.combat_tactics.get(id, {}).get("name", id))
	_close_button.grab_focus.call_deferred()


func _devour() -> void:
	GameState.devour()
	_devour_button.visible = false
	_close_button.grab_focus.call_deferred()


func close() -> void:
	if not visible:
		return
	if playing:
		return
	visible = false
	_timer.stop()
	GameState.devour_target = {}
	closed.emit()
