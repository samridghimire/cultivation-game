class_name DelveCard
extends PanelContainer
## WU-677: one delved floor of a secret realm, shown from EventBus.secret_realm_floor(result). A band in the realm's
## colour with "<realm>, floor n/m: <name>", the floor text, the guardian duel (DuelStage end pose), the loot (item
## icons), qi gained or the injury, and the next floor's guardian with its odds. Continue / Esc / B close it;
## focus is on Continue. `closed` fires once.

signal closed

const W := 520
const MAX_ITEMS := 6
const LOOK_COLORS := {"rift": Color(0.48, 0.37, 0.75), "cleft": Color(0.45, 0.4, 0.35), "seal": Color(0.7, 0.35, 0.35), "gate": Color(0.5, 0.45, 0.3), "tomb": Color(0.35, 0.35, 0.45), "pavilion": Color(0.35, 0.4, 0.6)}

var _band: ColorRect
var _title: Label
var _text: Label
var _stage: DuelStage
var _verdict: Label
var _items_row: HBoxContainer
var _gain: Label
var _next: Label
var _ok: Button


func _init() -> void:
	var style_source := UIStyle.panel()
	add_theme_stylebox_override("panel", style_source.get_theme_stylebox("panel"))
	style_source.free()
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size = Vector2(W, 0)
	add_child(box)
	_band = ColorRect.new()
	_band.custom_minimum_size = Vector2(0, 8)
	box.add_child(_band)
	_title = UIStyle.label("", 22, Color(0.95, 0.8, 0.35))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_title)
	_text = UIStyle.label("", 16, Color(0.85, 0.85, 0.8))
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_text)
	_stage = DuelStage.new()
	_stage.name = "Stage"
	box.add_child(_stage)
	_verdict = UIStyle.label("", 17)
	_verdict.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_verdict)
	_items_row = HBoxContainer.new()
	_items_row.add_theme_constant_override("separation", 10)
	box.add_child(_items_row)
	_gain = UIStyle.label("", 17)
	_gain.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_gain)
	_next = UIStyle.label("", 16, Color(0.8, 0.8, 0.7))
	_next.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_next)
	_ok = UIStyle.button("Continue", close)
	box.add_child(_ok)


static func title_for(result: Dictionary) -> String:
	return "%s, floor %d/%d: %s" % [result.get("realm_name", ""), int(result.get("floor_index", 1)), int(result.get("floor_count", 1)), result.get("floor_name", "")]


static func verdict_for(result: Dictionary, guardian_name: String) -> String:
	match String(result.get("outcome", "")):
		"closed":
			return "The realm closes around you and hurls you out."
		"rival_lost":
			return "%s claims the floor before you." % String(result.get("rival", "A rival"))
		"expelled":
			return "%s drives you out. The floor is still waiting." % (guardian_name.substr(0, 1).to_upper() + guardian_name.substr(1))
		_:
			var line := "You beat %s and claim the floor." % guardian_name if guardian_name != "" else "Nothing guards this floor."
			if String(result.get("rival", "")) != "":
				line = "You beat %s, then %s." % [result["rival"], line.substr(0, 1).to_lower() + line.substr(1)]
			return line


## The footer line: the next floor and its guardian with the odds, or that every floor is plundered.
static func next_line(result: Dictionary, c: CharacterData, data: GameData) -> String:
	if String(result.get("outcome", "")) == "rival_lost":
		var left := int(result.get("days_left", 0))
		return "Try again tomorrow (%d days left)." % left if left > 1 else "Try again tomorrow, before the realm closes." if left == 1 else "The realm has closed."
	if bool(result.get("cleared_all", false)):
		return "Every floor plundered."
	var nxt: Dictionary = result.get("next", {})
	if nxt.is_empty():
		return ""
	var line := "Next: %s" % nxt.get("name", "")
	var gid := String(nxt.get("guardian_id", ""))
	if gid != "" and data != null and data.enemies.has(gid):
		var foe: Dictionary = data.enemies[gid]
		line += ", guardian %s (%s)" % [Combat.foe_name(foe), UIStyle.fight_label(c, data, foe)]
	return line


func open(result: Dictionary) -> void:
	var data: GameData = GameState.data
	_band.color = LOOK_COLORS.get(String(result.get("look", "rift")), LOOK_COLORS["rift"])
	_title.text = title_for(result)
	_text.text = String(result.get("floor_text", ""))
	var gid := String(result.get("guardian_id", ""))
	var foe: Dictionary = data.enemies.get(gid, {}) if data != null else {}
	var guardian_name := Combat.foe_name(foe) if not foe.is_empty() else ""
	var rival_lost := String(result.get("outcome", "")) == "rival_lost"
	_stage.visible = not foe.is_empty() or rival_lost
	if rival_lost:  # the contest with the rival: a robed cultivator, you on the ground
		_stage.setup("", [])
		_stage.show_end_pose(false, false)
	elif not foe.is_empty():
		_stage.setup(gid, foe.get("tags", []))
		_stage.show_end_pose(bool(result.get("won", false)), false)
	_verdict.text = verdict_for(result, guardian_name)
	_verdict.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6) if String(result.get("outcome", "")) == "claimed" else UIStyle.CATEGORY_COLORS["danger"])
	for c in _items_row.get_children():
		c.free()
	var ids: Array = (result.get("items", {}) as Dictionary).keys()
	ids.sort()
	for id: Variant in ids.slice(0, MAX_ITEMS):
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 3)
		var icon := TextureRect.new()
		icon.texture = ItemIcon.for_id(data, String(id))
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP
		hb.add_child(icon)
		var iname := String(data.items[id].get("name", id)) if data != null and data.items.has(id) else String(id)
		hb.add_child(UIStyle.label("%s x%d" % [iname, int(result["items"][id])], 16))
		_items_row.add_child(hb)
	_items_row.visible = not ids.is_empty()
	_gain.text = gain_text(result)
	_gain.add_theme_color_override("font_color", UIStyle.CATEGORY_COLORS["danger"] if String(result.get("injury", "")) != "" else Color(0.6, 0.9, 0.6))
	_gain.visible = _gain.text != ""
	_next.text = next_line(result, GameState.player, data)
	_next.visible = _next.text != ""
	visible = true
	_ok.grab_focus.call_deferred()


static func gain_text(result: Dictionary) -> String:
	if String(result.get("injury", "")) != "":
		return "Injured: %s" % result["injury"]
	if int(result.get("qi", 0)) > 0:
		return "+%d qi" % int(result["qi"])
	return ""


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func button() -> Button:
	return _ok


func title_text() -> String:
	return _title.text


func next_text() -> String:
	return _next.text if _next.visible else ""


func items_count() -> int:
	return _items_row.get_child_count() if _items_row.visible else 0


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
