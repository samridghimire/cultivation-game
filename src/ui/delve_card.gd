class_name DelveCard
extends PanelContainer
## WU-677: one delved floor of a secret realm, shown from EventBus.secret_realm_floor(result). A band in the realm's
## colour with "<realm>, floor n/m: <name>", the floor text, the guardian duel (DuelStage end pose), the loot (item
## icons), qi gained or the injury, and the next floor's guardian with its odds. Continue / Esc / B close it;
## focus is on Continue. `closed` fires once.

signal closed

const W := 520
const MAX_ITEMS := 6
const BAND_H := 56

var _band: DelveBand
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
	_band = DelveBand.new()
	_band.custom_minimum_size = Vector2(0, BAND_H)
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


## WU-708: a floor not claimed (expelled, closed, rival took it) is a loss; its title wears the danger colour.
static func is_loss(result: Dictionary) -> bool:
	return String(result.get("outcome", "claimed")) != "claimed"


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
	_band.look = String(result.get("look", "rift"))
	_band.queue_redraw()
	_title.text = title_for(result)
	_title.add_theme_color_override("font_color", UIStyle.CATEGORY_COLORS["danger"] if is_loss(result) else Color(0.95, 0.8, 0.35))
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
	if float(result.get("qi", 0)) > 0.04:
		return "+%s qi" % Text.qi_amount(float(result["qi"]))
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


func title_color() -> Color:
	return _title.get_theme_color("font_color")


func next_text() -> String:
	return _next.text if _next.visible else ""


func items_count() -> int:
	return _items_row.get_child_count() if _items_row.visible else 0


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## GFX-291: the header band: the realm's entrance light drawn small (PlaceArt.draw_open_rift, scaled), on a dark ground.
class DelveBand extends Control:
	var look := "rift"

	func _init() -> void:
		clip_contents = true

	func _draw() -> void:
		var c := PlaceArt.realm_tint(look)
		draw_rect(Rect2(Vector2.ZERO, size), c.darkened(0.7))
		var tex := PixelPlace.texture(PixelPlace.realm_kind(look), Vector2(96, 64), c, false)  # the entrance art under the light
		if tex != null:
			draw_texture_rect(tex, Rect2(Vector2(size.x / 2.0 - 76.8, size.y * 0.55 - 51.2), Vector2(153.6, 102.4)), false)
		var k := 0.8
		draw_set_transform(Vector2(size.x / 2.0, size.y * 0.55), 0.0, Vector2(k, k))
		PlaceArt.draw_open_rift(self, Vector2(96, 64), c, 0.0, look)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
