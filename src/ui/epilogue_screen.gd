class_name EpilogueScreen
extends Control
## END-002: the full-screen "Ascension" epilogue. Shows the life from Epilogue.summary
## in short lines and one "Return to Main Menu" button (focused for keyboard/gamepad).

signal return_requested

const DIM := Color(0.75, 0.75, 0.75)

var _lines: Label
var _button: Button


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.05, 0.96)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var panel := UIStyle.panel(Vector2(620, 0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title := UIStyle.label("Ascension", 32, UIStyle.ACCENT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_lines = UIStyle.label("", 16, DIM)
	_lines.name = "Lines"
	_lines.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_lines)
	_button = UIStyle.button("Return to Main Menu", func() -> void: return_requested.emit())
	box.add_child(_button)
	add_child(UIStyle.centered(panel))


## Short lines for `s` (an Epilogue.summary). Empty parts are left out.
static func summary_lines(s: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	out.append("%s ascended at age %d." % [s.get("name", "?"), int(s.get("age_years", 0))])
	out.append("Realm: %s" % s.get("realm_name", "?"))
	out.append("Path: %s (%s, alignment %d)" % [s.get("path", "rogue"), s.get("alignment_label", "?"), int(s.get("alignment_value", 0))])
	if String(s.get("sect_name", "")) != "":
		out.append("Sect: %s, %s" % [s["sect_name"], s.get("sect_rank_name", "")])
	else:
		out.append("Sect: none (rogue cultivator)")
	var deeds: Array = s.get("top_deeds", [])
	if not deeds.is_empty():
		out.append("Deeds (%d): %s" % [int(s.get("deeds_count", deeds.size())), ", ".join(PackedStringArray(deeds))])
	if String(s.get("clan_name", "")) != "":
		out.append("Clan: %s" % s["clan_name"])
	if String(s.get("spouse_name", "")) != "":
		out.append("Spouse: %s" % s["spouse_name"])
	if int(s.get("children_count", 0)) > 0 or int(s.get("descendants_count", 0)) > 0:
		out.append("Children: %d, descendants: %d" % [int(s.get("children_count", 0)), int(s.get("descendants_count", 0))])
	var profs: Array = s.get("professions", [])
	if not profs.is_empty():
		var names := PackedStringArray()
		for p: Dictionary in profs:
			names.append("%s (%s)" % [p.get("name", "?"), p.get("rank_name", "")])
		out.append("Professions: %s" % ", ".join(names))
	out.append("Years in seclusion: %d" % int(s.get("years_cultivated", 0)))
	if int(s.get("deaths", 0)) > 0:
		out.append("Artifact lives spent: %d" % int(s["deaths"]))
	return out


func open(summary: Dictionary) -> void:
	_lines.text = "\n".join(summary_lines(summary))
	visible = true
	_button.grab_focus.call_deferred()


func close() -> void:
	visible = false
