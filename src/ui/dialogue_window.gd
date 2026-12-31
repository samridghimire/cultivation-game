class_name DialogueWindow
extends PanelContainer
## Modal conversation window. The HUD opens it on EventBus.dialogue_requested
## and closes it on dialogue_ended. It renders GameState.dialogue_view() and
## sends picks to GameState.choose_dialogue; locked choices show their reason.

signal closed

## Text column width without a portrait; with one it shrinks by PortraitBox.COLUMN_WIDTH.
const TEXT_WIDTH := 656

var _speaker: Label
var _scene: EncounterScene  # WU-833: the optional strip above a node's text
var _text: Label
var _choices: VBoxContainer
var _portrait: PortraitBox
## True when the talked-to world source gave a face; otherwise each node's speaker is resolved (WU-558).
var _source_has_portrait := false
var _friend_row: HBoxContainer
var _friend_hearts: TextureRect
var _friend_label: Label


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(680, 0)
	visible = false
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	_portrait = PortraitBox.new()
	row.add_child(_portrait)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(box)
	_scene = EncounterScene.new()
	_scene.visible = false
	_scene.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_scene)
	_speaker = UIStyle.label("", 22, UIStyle.ACCENT)
	box.add_child(_speaker)
	# WU-422: friendship hearts under a generated villager's name, as in the choice menu.
	_friend_row = HBoxContainer.new()
	_friend_row.add_theme_constant_override("separation", 8)
	_friend_row.visible = false
	_friend_hearts = TextureRect.new()
	_friend_hearts.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_friend_hearts.stretch_mode = TextureRect.STRETCH_KEEP
	_friend_row.add_child(_friend_hearts)
	_friend_label = UIStyle.label("", 15, Color(0.85, 0.75, 0.6))
	_friend_row.add_child(_friend_label)
	box.add_child(_friend_row)
	_text = UIStyle.label("", 17)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(TEXT_WIDTH, 0)
	box.add_child(_text)
	box.add_child(HSeparator.new())
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 6)
	box.add_child(_choices)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		GameState.end_dialogue()
		close()


## Button text for a dialogue_view() choice; locked ones carry their reason.
static func choice_label(choice: Dictionary) -> String:
	var text: String = choice["label"]
	if choice["disabled"] and choice["reason"] != "":
		text += "  (%s)" % choice["reason"]
	return text


## Shows the speaker's portrait left of the text; null hides the column and gives the text its width back.
func set_portrait(tex: Texture2D) -> void:
	_source_has_portrait = tex != null
	_apply_portrait(tex)


func _apply_portrait(tex: Texture2D) -> void:
	_portrait.set_portrait(tex)
	_text.custom_minimum_size.x = TEXT_WIDTH - (_portrait.column_width() if tex != null else 0)


## {label, hearts} from Npc.menu_header(); {} hides the row.
func set_header(header: Dictionary) -> void:
	_friend_row.visible = not header.is_empty()
	if header.is_empty():
		return
	_friend_label.text = String(header["label"])
	_friend_hearts.texture = header["hearts"]


func hearts_visible() -> bool:
	return _friend_row.visible


func portrait_visible() -> bool:
	return _portrait.visible


## Shows the current node of the conversation in progress (or closes if none).
func open() -> void:
	var view := GameState.dialogue_view()
	if view.is_empty():
		close()
		return
	_speaker.text = view["speaker"]
	_speaker.visible = _speaker.text != ""  # WU-833: a speakerless node leaves no blank band
	var scene_id := String(view.get("scene", ""))
	_scene.visible = scene_id != ""
	if scene_id != "":
		_scene.show_encounter({}, scene_id)
		_scene.set_night(bool(view.get("night", false)))
		if String(view.get("sky", "")) != "":
			_scene.set_sky(String(view["sky"]))
	if not _source_has_portrait:
		_apply_portrait(SpeakerPortrait.texture_for(String(view["speaker"])))
	_text.text = view["text"]
	if GameState.pending_greeting != "":  # WU-612: news opens the talk, read once
		_text.text = "%s\n\n%s" % [GameState.pending_greeting, view["text"]]
		GameState.pending_greeting = ""
	for child in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()
	for choice: Dictionary in view["choices"]:
		var b := UIStyle.button(choice_label(choice), _choose.bind(choice["index"]))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = choice["disabled"]
		_choices.add_child(b)
	visible = true
	_focus_first.call_deferred()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## Buttons currently offered, in order (for tests and focus).
func choice_buttons() -> Array[Button]:
	var out: Array[Button] = []
	for child in _choices.get_children():
		if child is Button:
			out.append(child)
	return out


func scene_visible() -> bool:
	return _scene.visible


func speaker_visible() -> bool:
	return _speaker.visible


func speaker_text() -> String:
	return _speaker.text


func line_text() -> String:
	return _text.text


func _choose(index: int) -> void:
	GameState.choose_dialogue(index)
	# dialogue_ended (via the HUD) closes us when the conversation is over.
	if GameState.in_dialogue():
		open()
	else:
		close()


func _focus_first() -> void:
	if not is_inside_tree():
		return
	for b in choice_buttons():
		if not b.disabled:
			b.grab_focus()
			return
