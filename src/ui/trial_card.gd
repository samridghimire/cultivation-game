class_name TrialCard
extends PanelContainer
## WU-609: the promotion trial, staged. A centred card opened from the sect hall and the mission board before the
## fight: the sect banner, "Trial for <rank>", a drawn arena (you and the examiner), the examiner's realm, your odds,
## the never-lethal line and what the rank brings. "Step into the arena" emits `confirmed` (the HUD then runs
## GameState.attempt_promotion_trial); "Not yet" or cancel just closes. Focus starts on "Not yet" under 30 in 100.

signal closed
signal confirmed

const WRAP_WIDTH := 520
const RISKY_BELOW := 0.3
const SAFE_LINE := "A sparring match: losing can injure you, but never kills or robs you."

var _banner: SectCard.SectBanner
var _title: Label
var _subtitle: Label
var _foe: Label
var _odds: Label
var _prep: VBoxContainer  # WU-630
var _safe: Label
var _perks: Label
var _perk_box: VBoxContainer  # WU-832: the rank's rewards as Stipend / Duty / Treasury rows
var _step_button: Button
var _wait_button: Button
var arena: TrialArena
var _tactic_slot: VBoxContainer  # WU-865: holds the tactic row
var _enemy: Dictionary = {}


func _init() -> void:
	var style_source := UIStyle.card()
	add_theme_stylebox_override("panel", style_source.get_theme_stylebox("panel"))
	style_source.free()
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size = Vector2(WRAP_WIDTH, 0)
	add_child(box)
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 12)
	box.add_child(head)
	_banner = SectCard.SectBanner.new()
	_banner.custom_minimum_size = Vector2(26, 34)
	head.add_child(_banner)
	_title = UIStyle.label("", 26, UIStyle.ACCENT)
	head.add_child(_title)
	_subtitle = UIStyle.label("", 18)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_subtitle)
	arena = TrialArena.new()
	arena.custom_minimum_size = Vector2(TrialArena.W, TrialArena.H)
	arena.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	arena.clip_contents = true
	box.add_child(arena)
	_foe = _wrapped(box, 18)
	_odds = _wrapped(box, 18)
	_prep = VBoxContainer.new()
	_prep.name = "TrialPrep"
	box.add_child(_prep)
	_safe = _wrapped(box, 16, Color(0.75, 0.85, 0.7))
	_perks = _wrapped(box, 16)
	_perk_box = VBoxContainer.new()
	_perk_box.name = "PerkRows"
	box.add_child(_perk_box)
	_tactic_slot = VBoxContainer.new()
	_tactic_slot.name = "TacticSlot"
	box.add_child(_tactic_slot)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	_step_button = UIStyle.button("Step into the arena", _on_step)
	row.add_child(_step_button)
	_wait_button = UIStyle.button("Not yet", close)
	row.add_child(_wait_button)


func _wrapped(box: Control, size: int, color: Color = Color.WHITE) -> Label:
	var l := UIStyle.label("", size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(WRAP_WIDTH, 0)
	box.add_child(l)
	return l


## "Azure Cloud Sword Examiner (Qi Refining)" style label of an enemy's realm. Pure.
static func foe_line(data: GameData, enemy: Dictionary) -> String:
	var realm_index := data.realm_index_of(String(enemy.get("realm", "mortal")))
	var stage := int(enemy.get("stage", 0))
	var realm_text := String(enemy.get("realm", ""))
	if realm_index >= 0 and realm_index < data.realms.size():
		realm_text = data.realms[realm_index].stage_label(stage) if stage > 0 else data.realms[realm_index].name
	return "%s (%s)" % [String(enemy.get("name", "The examiner")), realm_text]


## "Your odds: Risky (55 in 100)". Pure.
static func odds_line(chance: float) -> String:
	return "Your odds: %s (%d in 100)" % [Combat.odds_word(chance), roundi(chance * 100.0)]


## The colour of the odds line, from the danger ratings. Pure.
static func odds_color(chance: float) -> Color:
	return UIStyle.danger_color(Combat.label_for_chance(chance))


## True when the "Not yet" button should hold focus (the odds are under 30 in 100). Pure.
static func default_to_wait(chance: float) -> bool:
	return chance < RISKY_BELOW


## Opens for the player's next-rank trial. Does nothing (returns false) when no trial can be attempted.
func open(c: CharacterData, data: GameData, color: Color = UIStyle.ACCENT) -> bool:
	if Sects.check_promotion(c, data) != "":
		return false
	var sect: SectDef = data.sects[c.sect["id"]]
	var next := Sects.next_rank(c, data)
	var enemy := Sects.trial_foe(c, data)
	_enemy = enemy
	var chance := Combat.win_chance(c, data, enemy)  # once, on open: never on the frame loop
	_title.text = sect.name
	_title.add_theme_color_override("font_color", color)
	_banner.color = color
	_banner.queue_redraw()
	_subtitle.text = "Trial for %s" % sect.rank_name(next)
	arena.color = color
	arena.sect_id = String(c.sect["id"])
	arena.result = false
	arena.player_look = PlayerLook.of(c, data)
	arena.queue_redraw()
	_foe.text = foe_line(data, enemy)
	_odds.text = odds_line(chance)
	_odds.add_theme_color_override("font_color", odds_color(chance))
	_fill_prep(PackedStringArray())
	var lessons := lessons_line(c, data)  # WU-624
	if lessons != "":
		_odds.text += "\n" + lessons
	if chance < 0.5:  # SECT-040: the biggest gap, under the odds
		_fill_prep(Sects.trial_advice_items(c, data, 2, GameState.current_region))
	_safe.text = SAFE_LINE
	_perks.text = _perk_text(c, data, sect, next)
	_fill_perk_rows(perk_rows(c, data, sect, next))
	_perks.visible = false  # the rows replace the comma wall; _perks stays the plain text for the log and tests
	_step_button.visible = true
	_wait_button.text = "Not yet"
	_fill_tactic_row()
	visible = true
	if default_to_wait(chance):
		_wait_button.grab_focus.call_deferred()
	else:
		_step_button.grab_focus.call_deferred()
	return true


## WU-630: one "Prepare" row per advice item (a small accent tag, then the text).
func _fill_prep(items: PackedStringArray) -> void:
	for ch in _prep.get_children():
		_prep.remove_child(ch)
		ch.free()
	for item in items:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(UIStyle.label("Prepare", 15, UIStyle.ACCENT))
		var t := _wrapped(row, 16)
		t.custom_minimum_size = Vector2(WRAP_WIDTH - 80, 0)
		t.text = item
		_prep.add_child(row)


## WU-832: one "Tag  text" row per reward kind.
func _fill_perk_rows(rows: Array[Dictionary]) -> void:
	for ch in _perk_box.get_children():
		_perk_box.remove_child(ch)
		ch.free()
	for r in rows:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var tag := UIStyle.label(String(r["tag"]), 15, UIStyle.ACCENT)
		tag.custom_minimum_size = Vector2(110, 0)
		row.add_child(tag)
		var t := _wrapped(row, 16)
		t.custom_minimum_size = Vector2(WRAP_WIDTH - 130, 0)
		t.text = String(r["text"])
		_perk_box.add_child(row)


## WU-832: the next rank's rewards as rows {kind, tag, text}: stipend, duty, treasury (3 wares then "+N more").
static func perk_rows(c: CharacterData, data: GameData, sect: SectDef, rank: int) -> Array[Dictionary]:
	var rows := Sects.ladder(c, data)
	var perks := PackedStringArray()
	if rank < rows.size():
		perks = rows[rank]["perks"]
	return rows_from_perks(sect.rank_name(rank), perks)


## Pure split of ladder perk strings ("stipend: ...", "duty: ...", "can buy X") into rows.
static func rows_from_perks(rank_name: String, perks: PackedStringArray) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var wares := PackedStringArray()
	for p in perks:
		if p.begins_with("stipend: "):
			out.append({"kind": "stipend", "tag": "Stipend", "text": p.trim_prefix("stipend: ")})
		elif p.begins_with("duty: "):
			out.append({"kind": "duty", "tag": "Duty", "text": p.trim_prefix("duty: ")})
		elif p.begins_with("can buy "):
			wares.append(p.trim_prefix("can buy "))
		else:
			out.append({"kind": "other", "tag": "Perk", "text": p})
	if not wares.is_empty():
		var shown := ", ".join(wares.slice(0, 3))
		if wares.size() > 3:
			shown += " +%d more" % (wares.size() - 3)
		out.append({"kind": "wares", "tag": "Treasury opens", "text": shown})
	if out.is_empty():
		out.append({"kind": "none", "tag": rank_name, "text": "your standing in the sect rises"})
	var order := {"stipend": 0, "duty": 1, "wares": 2, "other": 3, "none": 4}
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return order[a["kind"]] < order[b["kind"]])
	return out


## What the next rank brings: its ladder perks (SECT-033). "" when none are listed.
static func _perk_text(c: CharacterData, data: GameData, sect: SectDef, rank: int) -> String:
	var rows := Sects.ladder(c, data)
	if rank >= rows.size():
		return ""
	var perks: PackedStringArray = rows[rank]["perks"]
	if perks.is_empty():
		return "%s: your standing in the sect rises." % sect.rank_name(rank)
	return "%s brings: %s." % [sect.rank_name(rank), ", ".join(perks)]


## WU-614: the result mode after a lost trial: the examiner lowers the wooden sword, what you lacked, any injury,
## the odds now and one "Back" button (focused). `info` is the promotion_trial_lost payload.
func open_lost(sect_name: String, info: Dictionary, color: Color = UIStyle.ACCENT, sect_id: String = "") -> void:
	_title.text = sect_name
	_title.add_theme_color_override("font_color", color)
	_banner.color = color
	_banner.queue_redraw()
	_subtitle.text = lost_subtitle(info)
	arena.color = color
	arena.result = true
	arena.queue_redraw()
	var lines := lost_lines(info)
	_foe.text = lines[0]
	_odds.text = lines[3]  # WU-670: the advice is shown once, as the Prepare row below
	_odds.remove_theme_color_override("font_color")
	_fill_prep(PackedStringArray([lines[1]]) if lines[1] != "" else PackedStringArray())
	_safe.text = lines[2]
	_perks.text = SectCard._elder_line(sect_id, "trial_lose")  # C-480: the examiner speaks, "" falls back to nothing
	var learned := lost_lesson_line(info)  # WU-624
	if learned != "":
		_perks.text = (_perks.text + "\n" + learned).strip_edges()
	_perks.visible = _perks.text != ""
	_step_button.visible = false
	_wait_button.text = "Back"
	visible = true
	_wait_button.grab_focus.call_deferred()


## WU-624: "Lessons from 2 tries: examiner -12%" under the odds; "" when nothing was learned yet. Pure.
static func lessons_line(c: CharacterData, data: GameData) -> String:
	var lesson := Sects.trial_lesson(c, data)
	if lesson <= 0.0:
		return ""
	var tries := int(c.sect.get("trial_losses", 0))
	return "Lessons from %d %s: examiner -%d%%" % [tries, "try" if tries == 1 else "tries", roundi(lesson * 100.0)]


## WU-624: what the lost trial taught, from the info dict's `lesson` (total) and `learned` (grew this time). "" when 0.
static func lost_lesson_line(info: Dictionary) -> String:
	var lesson := float(info.get("lesson", 0.0))
	if lesson <= 0.0:
		return ""
	if bool(info.get("learned", false)):
		return "You learned the examiner's forms: next time they fight %d%% weaker." % roundi(lesson * 100.0)
	return "You know the examiner's forms as well as you can (they fight %d%% weaker)." % roundi(lesson * 100.0)


## The result-mode subtitle: names the rank the trial was for (the next rank, not the current one). Pure.
static func lost_subtitle(info: Dictionary) -> String:
	return "Trial for %s: lost" % String(info.get("rank", "the next rank"))


## [examiner line, what you lacked, injury line, odds now]; "" entries are empty. Pure.
static func lost_lines(info: Dictionary) -> Array[String]:
	var injuries: PackedStringArray = info.get("injuries", PackedStringArray())
	var out: Array[String] = []
	out.append("%s lowers the wooden sword." % String(info.get("examiner", "The examiner")))
	out.append(String(info.get("advice", "")))
	out.append("Your injury: %s." % ", ".join(injuries) if not injuries.is_empty() else "You come away unhurt.")
	out.append(odds_line(float(info["chance"])).replace("Your odds", "Your odds now") if info.has("chance") else "")
	return out


func _on_step() -> void:
	if not visible:
		return
	visible = false
	confirmed.emit()
	closed.emit()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func step_button() -> Button:
	return _step_button


func wait_button() -> Button:
	return _wait_button


func all_text() -> String:
	return "\n".join([_title.text, _subtitle.text, _foe.text, _odds.text, prep_text(), _safe.text, _perks.text])


## WU-670: the text of every "Prepare" row.
func prep_text() -> String:
	var out: PackedStringArray = []
	for row in _prep.get_children():
		out.append((row.get_child(1) as Label).text)
	return "\n".join(out)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## GFX-250: the arena at 2x (480x128), the SectVignette set (ground, ring/pit/vault props per sect) with the player on
## the left and the examiner (sect colour, white hair, wooden sword) on the right, facing each other.
class TrialArena extends SectCard.SectVignette:
	## WU-616: result mode after a lost trial: the player kneels back a step, the examiner's sword points down.
	var result := false

	## WU-719: the sect's named examiner when it has one, else a disciple of the pool.
	func _examiner_prefix() -> String:
		var named := elder_prefix(sect_id, "examiner")
		return named if named != "" else _dp("examiner")

	func _draw() -> void:
		draw_rect(Rect2(0, 0, W, H), Color(0.14, 0.15, 0.2))  # dusk sky
		draw_rect(Rect2(0, GROUND, W, H - GROUND), Color(0.3, 0.24, 0.17))  # packed earth
		draw_rect(Rect2(0, GROUND, W, 3), color)  # sect colour floor stripe
		_props()
		for x in [210, W - 214]:  # rope posts
			draw_rect(Rect2(x, 52, 6, 46), Color(0.45, 0.32, 0.2))
		draw_line(Vector2(213, 62), Vector2(W - 211, 62), color.darkened(0.2), 3.0)
		if result:
			draw_figure(self, _player(), 226, 122, 4.0, "right", false, _pp())
			draw_rect(Rect2(262, 118, 22, 4), Color(0.75, 0.6, 0.4))  # your sword on the ground
		else:
			draw_figure(self, _player(), 250, 118, 4.0, "right", false, _pp())
		var examiner := _disciple({"robe": color, "sash": Color(0.9, 0.75, 0.3), "accessories": PackedStringArray(["white_hair"])})
		draw_figure(self, examiner, 370, 118, 4.0, "left", false, _examiner_prefix())
		if result:
			draw_rect(Rect2(336, 84, 4, 22), Color(0.75, 0.6, 0.4))  # sword lowered, point down
		else:
			draw_rect(Rect2(332, 78, 22, 4), Color(0.75, 0.6, 0.4))  # wooden sword


## WU-865: the cycling tactic row above the buttons; the odds line re-rates after a change.
func _fill_tactic_row() -> void:
	for ch in _tactic_slot.get_children():
		_tactic_slot.remove_child(ch)
		ch.queue_free()  # it may be the button whose press is running this
	_tactic_slot.add_child(TacticRow.build(0.0, _enemy, _cycle_tactic))


func _cycle_tactic() -> void:
	TacticRow.cycle()
	var chance := Combat.win_chance(GameState.player, GameState.data, _enemy)
	var lessons := lessons_line(GameState.player, GameState.data)
	_odds.text = odds_line(chance) + ("\n" + lessons if lessons != "" else "")
	_odds.add_theme_color_override("font_color", odds_color(chance))
	_fill_tactic_row()
	var row := _tactic_slot.get_node_or_null(TacticRow.ROW_NAME) as Button
	if row != null and is_inside_tree():
		row.grab_focus.call_deferred()


func tactic_row() -> Button:
	return _tactic_slot.get_node_or_null(TacticRow.ROW_NAME) as Button
