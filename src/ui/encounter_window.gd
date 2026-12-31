class_name EncounterWindow
extends PanelContainer
## Modal for encounters that offer choices (help, rob, fight...). The HUD opens
## it on EventBus.encounter_choice_requested and closes it on
## encounter_choice_resolved. Locked choices show why. If every choice is
## locked, the player can walk away (GameState.dismiss_encounter).

signal closed

var _scene: EncounterScene
var _title: Label
var _text: Label
var _choices: VBoxContainer
var _footer: Label


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(680, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	_scene = EncounterScene.new()
	box.add_child(_scene)
	_title = UIStyle.label("Encounter", 22, UIStyle.ACCENT)
	box.add_child(_title)
	_text = UIStyle.label("", 17)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(656, 0)
	box.add_child(_text)
	box.add_child(HSeparator.new())
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 6)
	box.add_child(_choices)
	_footer = UIStyle.label("", 14, UIStyle.HINT)
	_footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_footer.custom_minimum_size = Vector2(656, 0)
	_footer.visible = false
	box.add_child(_footer)


## Button text for an encounter_choices() entry; locked ones carry their reason.
static func choice_label(choice: Dictionary) -> String:
	var text: String = choice["label"]
	if choice["disabled"]:
		if choice["reason"] != "":
			text += "  (%s)" % choice["reason"]
	elif String(choice.get("check", "")) != "":
		text = "[%s] %s" % [choice["check"], text]
	return text


## " (Even, 80 in 100, to the death)" for a fight choice carrying odds (chance >= 0), else "".
static func fight_suffix(choice: Dictionary) -> String:
	var chance: float = float(choice.get("chance", -1.0))
	if chance < 0.0:
		return ""
	if bool(choice.get("roll", false)):
		return " (about %d in 100)" % roundi(chance * 100.0)
	var loss := String(choice.get("loss", ""))  # SIM-235
	return " (%s%s)" % [UIStyle.odds_wording(chance, bool(choice.get("lethal", false)), String(choice.get("cost", ""))), "; " + loss if loss != "" else ""]


## True when at least one choice label carries a [bracketed] tag (see choice_label).
static func has_tags(choices: Array) -> bool:
	for choice: Dictionary in choices:
		if choice_label(choice).begins_with("["):
			return true
	return false


## Footer explaining the bracketed tags; `help_key` is the Help key's name.
static func tags_footer(help_key: String) -> String:
	var tail := "Help (%s): Choices and Checks." % help_key if help_key != "" else "Help: Choices and Checks."
	return "Tags in [brackets] show what a choice checks or costs. " + tail


## WU-552: the title of an ordinary encounter card by scene.
const SCENE_TITLES := {"trail": "On the road", "woods": "In the woods", "reeds": "In the reeds", "ruins": "Among the ruins",
	"ridge": "On the ridge", "cave": "In a cave", "village": "In the village", "river": "At the water"}


## Window title: "Discovery: <name>" for a region discovery, "Hidden path: <name>" for a deeper path,
## "A request for the renowned: <name>" for an encounter gated by renown; otherwise the encounter's `name`,
## else a scene title, led by the season for a seasonal one ("Spring, on the road"). `settlement` = the
## region has no wild look (no scene then reads "In the village"). `look` = the scene actually drawn
## (PlaceLooks.scene_look); an encounter without its own scene is titled by it, so the title matches the picture.
static func title_for(encounter: Dictionary, discovery: bool, deep_path: bool = false, settlement: bool = false, look: String = "") -> String:
	var renowned := encounter.has("min_renown")
	var name := String(encounter.get("name", String(encounter.get("id", "")).capitalize()))
	if discovery:
		return "Discovery: " + name
	if deep_path:
		return "Hidden path: " + name
	if renowned:
		return "A request for the renowned: " + name
	if encounter.has("name"):
		return name
	var scene := String(encounter.get("scene", ""))
	if scene == "":
		scene = look
	var base := String(SCENE_TITLES.get(scene, "In the village" if settlement else "On the road"))
	var seasons: Array = encounter.get("seasons", [])
	if not seasons.is_empty():
		return String(seasons[0]).capitalize() + ", " + base.substr(0, 1).to_lower() + base.substr(1)
	return base


## Shows the pending encounter (or closes if there is none).
func open() -> void:
	var choices := GameState.encounter_choices()
	if choices.is_empty():
		close()
		return
	var enc: Dictionary = GameState.data.encounters.get(GameState.pending_encounter, {})
	var region: Dictionary = GameState.data.regions.get(GameState.current_region, {})
	var wild: String = String((region.get("map", {}) as Dictionary).get("wild_look", ""))
	var look := PlaceLooks.scene_look(String(enc.get("scene", "")), GameState.last_explore_look, wild)
	_scene.show_encounter(enc, look)
	_scene.set_choice_count(choices.size())
	_title.text = title_for(enc, GameState.last_explore_discovery, GameState.last_explore_deep_path, wild == "", look)
	_text.text = GameState.rival_text(String(GameState.data.encounters.get(GameState.pending_encounter, {}).get("text", "")))
	for child in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()
	_footer.visible = has_tags(choices)
	_footer.text = tags_footer(InputConfig.current_label("toggle_help"))
	var any_enabled := false
	var row_done := false
	for choice in choices:
		if not row_done and bool(choice.get("fight", false)) and not bool(choice.get("disabled", false)) and float(choice.get("chance", -1.0)) >= 0.0 and not bool(choice.get("roll", false)):
			_choices.add_child(_tactic_row(float(choice["chance"]), choice.get("foe", {}) as Dictionary))
			row_done = true
		var label := choice_label(choice) + fight_suffix(choice)
		if choice.get("fight", false):
			label = Warnings.append_to(GameState.player, label)
		var b := UIStyle.button(GameState.rival_text(label), GameState.choose_encounter.bind(choice["index"]))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = choice["disabled"]
		any_enabled = any_enabled or not b.disabled
		_choices.add_child(b)
	if not any_enabled:
		var leave := UIStyle.button("Walk away", GameState.dismiss_encounter)
		leave.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_choices.add_child(leave)
	visible = true
	_focus_first.call_deferred()


## WU-855: the row above the first fight choice: 'Tactic: Press (odds 72 in 100) ◂▸'. Accept or left/right cycles it;
## the choices are rebuilt (re-rated for the new tactic) and focus stays on the row.
func _tactic_row(chance: float, foe: Dictionary = {}) -> Button:
	var t: Dictionary = GameState.data.combat_tactics.get(GameState.player.combat_tactic, {})
	var b := UIStyle.button(Combat.tactic_row_label(GameState.player, GameState.data, foe) + " ◂▸" if not foe.is_empty() else "Tactic: %s \u00b7 %d in 100 ◂▸" % [String(t.get("name", GameState.player.combat_tactic)), roundi(chance * 100.0)], _cycle_tactic)
	b.name = "TacticRow"
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.tooltip_text = String(t.get("blurb", ""))
	b.gui_input.connect(func(ev: InputEvent) -> void:
		if ev.is_action_pressed("ui_left") or ev.is_action_pressed("ui_right"):
			b.accept_event()
			_cycle_tactic())
	return b


func _cycle_tactic() -> void:
	GameState.set_combat_tactic(Combat.next_tactic(GameState.data, GameState.player.combat_tactic))
	open()
	var row := _choices.get_node_or_null("TacticRow") as Button
	if row != null:
		row.grab_focus.call_deferred()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## Buttons currently offered, in order (for tests and focus).
func choice_buttons() -> Array[Button]:
	var out: Array[Button] = []
	for child in _choices.get_children():
		if child is Button and child.name != "TacticRow":  # WU-855: the tactic row is not a choice
			out.append(child)
	return out


func encounter_text() -> String:
	return _text.text


func _focus_first() -> void:
	if not is_inside_tree():
		return
	for b in choice_buttons():
		if not b.disabled:
			b.grab_focus()
			return


func footer_text() -> String:
	return _footer.text if _footer.visible else ""


func scene_figure() -> String:
	return _scene.figure()
