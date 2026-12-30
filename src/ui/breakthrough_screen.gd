class_name BreakthroughScreen
extends PanelContainer
## The window before a major breakthrough without a tribulation (WU-134): the
## chance and its terms, the risk of failing, "Take <pill>" buttons for held
## breakthrough items and the pill source when none is held. Focus never
## starts on Attempt. Rules live in Cultivation / Guidance / GameState.

signal closed

var _title: Label
var _blurb: Label
var _chance: Label
var _terms: Label
var _risk: Label
var _hint: Label
var _pills: VBoxContainer
var _vision_box: VBoxContainer
var _vision_text: Label
var _vision_choices: VBoxContainer
var _vision_outcome: Label
var _push_on_asked: bool = false
var _attempt_button: Button
var _later_button: Button
var _stage: BreakthroughStage
var _attempting := false  ## from Attempt until the window closes
var _outcome := 0  ## 1 success, -1 failure once breakthrough_attempted fired
var _tracking := false
var _details := ""  ## WU-846: the lines GameState emits with the result (lifespan, qi lost, injury)
var _result_realm := ""
var _outcome_box: VBoxContainer
var _outcome_title: Label
var _outcome_lines: Label
var _continue_button: Button
var _shown_outcome := false
var outcome_was_shown := false  ## WU-849: the last attempt's result went through this window (the HUD skips its card)
var notice_source: Callable = Callable()  ## WU-849: (since_frame) -> Array of "New" notice texts, set by the HUD
var _scroll: ScrollContainer  ## WU-632: everything between the title and the buttons; shrinks to fit short viewports
var _content: VBoxContainer
var _button_row: HBoxContainer
var _box: VBoxContainer

const VIEWPORT_MARGIN := 48.0


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(560, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	_box = box
	_title = UIStyle.label("", 26, UIStyle.ACCENT)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title_banner(_title))
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	box.add_child(_scroll)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 10)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_content)
	var inner := box
	box = _content
	_stage = BreakthroughStage.new()
	_stage.attempt_finished.connect(_on_stage_finished)
	_stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_stage)
	_blurb = UIStyle.label("", 15, UIStyle.HINT)
	_blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_blurb.custom_minimum_size = Vector2(520, 0)
	box.add_child(_blurb)
	_vision_box = VBoxContainer.new()
	_vision_box.add_theme_constant_override("separation", 6)
	box.add_child(_vision_box)
	_vision_text = UIStyle.label("", 16, UIStyle.ACCENT)
	_vision_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vision_text.custom_minimum_size = Vector2(520, 0)
	_vision_box.add_child(_vision_text)
	_vision_choices = VBoxContainer.new()
	_vision_choices.add_theme_constant_override("separation", 6)
	_vision_box.add_child(_vision_choices)
	_vision_outcome = UIStyle.label("", 15)
	_vision_outcome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vision_outcome.custom_minimum_size = Vector2(520, 0)
	_vision_outcome.visible = false
	_vision_box.add_child(_vision_outcome)
	_outcome_box = VBoxContainer.new()
	_outcome_box.add_theme_constant_override("separation", 6)
	_outcome_box.visible = false
	box.add_child(_outcome_box)
	_outcome_title = UIStyle.label("", 26, UIStyle.ACCENT)
	_outcome_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outcome_title.custom_minimum_size = Vector2(520, 0)
	_outcome_box.add_child(_outcome_title)
	_outcome_lines = UIStyle.label("", 16)
	_outcome_lines.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outcome_lines.custom_minimum_size = Vector2(520, 0)
	_outcome_box.add_child(_outcome_lines)
	_chance = UIStyle.label("", 24, UIStyle.ACCENT)  # WU-757: the odds stand out
	box.add_child(_chance)
	_terms = UIStyle.label("", 16)
	box.add_child(_terms)
	_risk = UIStyle.label("", 16, UIStyle.CATEGORY_COLORS["danger"])
	_risk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_risk)
	_hint = UIStyle.label("", 15, UIStyle.HINT)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_hint)
	_pills = VBoxContainer.new()
	_pills.add_theme_constant_override("separation", 6)
	box.add_child(_pills)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	inner.add_child(row)
	_button_row = row
	_attempt_button = UIStyle.button("Attempt", _attempt)
	_attempt_button.name = "Attempt"
	row.add_child(_attempt_button)
	_later_button = UIStyle.button("Not yet", close)
	_later_button.name = "NotYet"
	row.add_child(_later_button)
	_continue_button = UIStyle.button("Continue", _on_continue)
	_continue_button.name = "Continue"
	_continue_button.visible = false
	_continue_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # WU-849: spans the panel
	row.add_child(_continue_button)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if _stage.is_playing() and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept")):
		get_viewport().set_input_as_handled()
		_stage.skip()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## WU-632: the scroll area's height: the content's own height, or what is left of the viewport (minus a margin
## and the title/button chrome) when the content is taller; never below 120.
static func fit_height(content_h: float, viewport_h: float, chrome_h: float) -> float:
	return maxf(120.0, minf(content_h, viewport_h - VIEWPORT_MARGIN - chrome_h))


func _fit() -> void:
	if not visible or not is_inside_tree():
		return
	var chrome := _title.get_combined_minimum_size().y + _button_row.get_combined_minimum_size().y + 20.0 + 24.0
	# WU-757: a short viewport drops the scene art, then the realm blurb, before the odds and risk lines would scroll away.
	var viewport_h := get_viewport_rect().size.y
	var room := viewport_h - VIEWPORT_MARGIN - chrome
	_stage.visible = true
	_blurb.visible = _blurb.text != ""
	_scroll.custom_minimum_size.y = 0.0
	if _content.get_combined_minimum_size().y > room and not _attempting:
		_stage.visible = false
		if _content.get_combined_minimum_size().y > room:
			_blurb.visible = false
	_scroll.custom_minimum_size.y = fit_height(_content.get_combined_minimum_size().y, viewport_h, chrome)


## True from the moment Attempt is confirmed until the window closes (the HUD waits to show its card).
func is_attempting() -> bool:
	return _attempting


func _on_attempted(success: bool, realm_name: String) -> void:
	if _attempting:
		_outcome = 1 if success else -1
		_result_realm = realm_name


func _on_details(text: String) -> void:
	if _attempting:
		_details = text


## WU-846: swaps the chance block for what happened. Success names the realm, lifespan and qi cap;
## failure names the qi lost (read from the player's qi) and any injury.
func show_outcome(success: bool, realm_name: String, details: String, qi_cap: float, extras: Array = []) -> void:
	_shown_outcome = true
	outcome_was_shown = true
	for c: Control in [_chance, _terms, _risk, _hint, _pills, _vision_box, _blurb]:
		c.visible = false
	_outcome_box.visible = true
	if success:
		_outcome_title.text = "%s reached" % realm_name
		_outcome_title.add_theme_color_override("font_color", UIStyle.ACCENT)
		var lines: PackedStringArray = []
		if details != "":
			lines.append(details)
		lines.append("Qi cap %d" % roundi(qi_cap))
		for e in extras:
			lines.append(String(e))
		_outcome_lines.text = "\n".join(lines)
		_outcome_lines.add_theme_color_override("font_color", Color.WHITE)
	else:
		_outcome_title.text = "The breakthrough fails"
		_outcome_title.add_theme_color_override("font_color", UIStyle.CATEGORY_COLORS["danger"])
		_outcome_lines.text = details
		_outcome_lines.add_theme_color_override("font_color", UIStyle.CATEGORY_COLORS["danger"])
	_attempt_button.visible = false
	_later_button.visible = false
	_continue_button.visible = true
	_continue_button.disabled = false
	_fit.call_deferred()
	_continue_button.grab_focus.call_deferred()


## Test/walkthrough hook: the outcome as if the attempt just ended.
func debug_show_outcome(success: bool, qi_lost: int) -> void:
	var details := "Lifespan +50 years" if success else "Qi lost: %d of %d." % [qi_lost, qi_lost * 2]
	var next := GameState.data.realms[mini(GameState.player.realm_index + 1, GameState.data.realms.size() - 1)]
	show_outcome(success, next.name, details, next.qi_required(0))


## "Base (Foundation Establishment)  +35%" per term; negatives read "-N%".
static func term_line(term: Dictionary) -> String:
	var pct := roundi(float(term["value"]) * 100)
	return "%s  %s%d%%" % [term["label"], "+" if pct >= 0 else "-", absi(pct)]


## "[Comprehension 14, 64%] Face it and let it pass"; choices without a check keep their label.
static func vision_choice_label(p: CharacterData, data: GameData, choice: Dictionary) -> String:
	var label := String(choice["label"])
	var check: Dictionary = choice.get("check", {})
	if check.is_empty():
		return label
	var attr_id := String(check["attribute"])
	var attr_name := attr_id.capitalize()
	for a: Dictionary in data.attributes:
		if String(a.get("id", "")) == attr_id:
			attr_name = String(a.get("name", attr_name))
	return "[%s %d, %d%%] %s" % [attr_name, int(check["target"]), roundi(Exploration.check_chance(p, choice) * 100), label]


## The description of the realm being reached; "" past the final realm.
static func realm_blurb(data: GameData, realm_index: int) -> String:
	if realm_index + 1 >= data.realms.size():
		return ""
	return data.realms[realm_index + 1].description


## The pill source plus how many stones you have against its price.
static func pill_hint(p: CharacterData, data: GameData) -> String:
	var claim := Guidance.sect_pill_claim(p, data)
	if claim != "":
		return claim
	var text := Guidance.pill_source_hint(p, data)
	var price := Guidance.next_realm_pill_price(p, data)
	if text == "" or price <= 0:
		return text
	var stones := p.item_count("spirit_stone")
	if stones >= price:
		return text + " You can afford it." + Guidance.sect_pill_rank_clause(p, data)
	return text + " You have %d of %d stones." % [stones, price] + Guidance.sect_pill_rank_clause(p, data)


func open() -> void:
	_push_on_asked = false
	_vision_outcome.visible = false
	_attempt_button.text = "Attempt"
	_attempting = false
	_shown_outcome = false
	_details = ""
	_outcome_box.visible = false
	_continue_button.visible = false
	_attempt_button.visible = true
	_later_button.visible = true
	_attempt_button.disabled = false
	_later_button.disabled = false
	_refresh()
	visible = true
	_fit.call_deferred()
	_focus_first.call_deferred()


## GFX-541: the title sits in a pack wood plank; the bare label when the banner sprite is missing.
static func title_banner(title: Label) -> Control:
	var plank := UIStyle.wood_box("ui_button_normal", 14.0, 4.0, 2)
	if plank == null:
		return title
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", plank)
	pc.add_child(title)
	return pc


func _refresh() -> void:
	var p := GameState.player
	var data := GameState.data
	var next: RealmDef = data.realms[mini(p.realm_index + 1, data.realms.size() - 1)]
	_title.text = "Breakthrough: %s" % next.name
	var mote := Color(0.95, 0.85, 0.5)
	var dom: Array[Color] = load("res://src/ui/character_creation.gd").dominant_colors(p.spiritual_roots, data)
	if not dom.is_empty():
		mote = dom[0]
	_stage.setup(PlayerLook.of(p, data), mini(p.realm_index + 1, data.realms.size() - 1), not GameState.heart_vision().is_empty(), mote)
	_blurb.text = realm_blurb(data, p.realm_index)
	_blurb.visible = _blurb.text != ""
	_refresh_vision(p, data)
	var ascending := Cultivation.can_attempt_ascension(p, data)
	if ascending:
		_title.text = "Ascension"
		_chance.text = "%d%% chance" % roundi(Cultivation.ascension_chance(p, data) * 100)
	else:
		_chance.text = "%d%% chance" % roundi(Cultivation.breakthrough_chance(p, data) * 100)
	var lines: PackedStringArray = []
	for term in (Cultivation.ascension_breakdown(p, data) if ascending else Cultivation.chance_breakdown(p, data)):
		lines.append(term_line(term))
	_terms.text = "\n".join(lines)
	_risk.text = Guidance.breakthrough_risk_text(p, data)
	var patience := Guidance.breakthrough_patience_line(p, data)
	if patience != "" and _risk.text != "":
		_risk.text += "\n" + patience
	_risk.visible = _risk.text != ""
	for child in _pills.get_children():
		_pills.remove_child(child)
		child.queue_free()
	for item_id in Guidance.breakthrough_item_ids(p, data):
		var bonus := roundi(float(data.items[item_id]["effects"]["breakthrough_bonus"]) * 100)
		var b := UIStyle.button("Take %s (+%d%%)" % [data.items[item_id]["name"], bonus], _take.bind(item_id))
		b.name = "Take_" + item_id
		_pills.add_child(b)
	_hint.text = pill_hint(p, data) if _pills.get_child_count() == 0 else ""
	_hint.visible = _hint.text != ""


func _refresh_vision(p: CharacterData, data: GameData) -> void:
	var vision := GameState.heart_vision()
	_vision_box.visible = not vision.is_empty() or _vision_outcome.visible
	for child in _vision_choices.get_children():
		_vision_choices.remove_child(child)
		child.queue_free()
	_vision_text.visible = not vision.is_empty()
	if vision.is_empty():
		return
	_vision_text.text = String(vision["text"])
	var choices: Array = vision["choices"]
	for i in choices.size():
		var b := UIStyle.button(vision_choice_label(p, data, choices[i]), _face.bind(i))
		b.name = "Vision_%d" % i
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_vision_choices.add_child(b)


## Faces vision choice `index`, then shows the outcome line the log also got.
func _face(index: int) -> void:
	var before := GameState.player.heart_bonus
	GameState.face_heart_vision(index)
	_stage.fade_vision()
	var bonus := GameState.player.heart_bonus
	_vision_outcome.text = "Your heart is steadied." if bonus > before else ("Your heart is shaken." if bonus < before else "Your heart is unmoved.")
	_vision_outcome.visible = true
	_push_on_asked = false
	_attempt_button.text = "Attempt"
	_refresh()
	_fit.call_deferred()
	_focus_first.call_deferred()


func _focus_first() -> void:
	if not visible:
		return
	if _vision_choices.get_child_count() > 0:
		(_vision_choices.get_child(0) as Button).grab_focus()
		return
	if _pills.get_child_count() > 0:
		(_pills.get_child(0) as Button).grab_focus()
	else:
		_later_button.grab_focus()


func _take(item_id: String) -> void:
	GameState.use_item(item_id)
	_refresh()
	_fit.call_deferred()
	_focus_first.call_deferred()


func _attempt() -> void:
	if _vision_choices.get_child_count() > 0 and not _push_on_asked:
		_push_on_asked = true
		_attempt_button.text = "Push on without facing it?"
		return
	_attempting = true
	_outcome = 0
	if not EventBus.breakthrough_attempted.is_connected(_on_attempted):
		EventBus.breakthrough_attempted.connect(_on_attempted)
	if not EventBus.breakthrough_details.is_connected(_on_details):
		EventBus.breakthrough_details.connect(_on_details)
	_details = ""
	outcome_was_shown = false
	var since := Engine.get_process_frames()
	_attempt_button.disabled = true
	_later_button.disabled = true
	GameState.attempt_breakthrough()
	if _outcome == 0 or not visible or GameState.player == null:
		close()  # refused, or a tribulation took over: close at once as before
		return
	var ok := _outcome > 0
	var pl := GameState.player
	var realm: RealmDef = GameState.data.realms[pl.realm_index]
	show_outcome(ok, _result_realm, _details, realm.qi_required(pl.stage), _outcome_extras(ok, since))
	_stage.play_attempt(ok)


## WU-849: what only the realm card used to show: the rival surpassed and up to 3 "New" notices.
func _outcome_extras(ok: bool, since: int) -> Array:
	var extras: Array = []
	if not ok:
		return extras
	if GameState.last_surpassed_rival != "":
		extras.append(GameState.last_surpassed_rival)
	if notice_source.is_valid() and int(Settings.get_value("hud_hints")) > 0:
		for n in notice_source.call(since):
			if extras.size() >= 4:
				break
			extras.append("New: %s" % n)
	return extras


## The beat ended: the window stays up on the outcome until Continue; with no outcome shown it closes as before.
func _on_stage_finished() -> void:
	if not _shown_outcome:
		close()


func _on_continue() -> void:
	if _stage.is_playing():
		_stage.skip()
	_shown_outcome = false
	close()


func close() -> void:
	if not visible:
		return
	if _stage.is_playing():
		_stage.skip()
		if _shown_outcome:
			return  # stay on the outcome; Continue closes
	visible = false
	_attempting = false
	closed.emit()
