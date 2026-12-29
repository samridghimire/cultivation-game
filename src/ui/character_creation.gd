extends Control
## Name your character (surname + given name), pick a gender and roll
## attributes and spiritual roots.

const MAIN_MENU := "res://src/ui/main_menu.tscn"
const WORLD := "res://src/world/world.tscn"

var _candidate: CharacterData
var _surname_edit: LineEdit
var _name_edit: LineEdit
var _gender: OptionButton
var _portrait: TextureRect
var _frame: PanelContainer  # WU-779: the portrait's border panel
var _body: TextureRect  # WU-779: full-body walk sprite preview
var _body_holder: Control
var _body_time := 0.0
const BODY_ZOOM := 3
const FRAME_PAD := 6  # WU-779: portrait-to-border gap; the frame's min size is portrait + 2x(pad + border)
var _root_title: Label
var _root_box: VBoxContainer
var _talent_box: HBoxContainer
var _element_line: Label
var _attr_box: GridContainer
var _attr_about: Label  # WU-575: full description of the hovered/default attribute
var _attr_rows: Array[Array] = []  # WU-578: per attribute, its 4 grid cells
var _attr_descs: Array[String] = []
var _stick_held: bool = false
var _attr_index: int = 0  # the highlighted attribute row (mouse hover, right stick, PgUp/PgDn)
var _aura: Control
var _aura_colors: Array[Color] = []
var _bars: Array[ProgressBar] = []
var _begin_button: Button
var _reroll_button: Button
var _name_edited := false  # WU-830: the player typed a name, so rerolls leave it alone
## Screenshot scripts set this (>= 0) so the generated name and fate stay stable.
static var fixed_seed := -1


func _ready() -> void:
	if fixed_seed >= 0:
		GameState.rng.seed = fixed_seed
	else:
		GameState.rng.randomize()
	var backdrop := TitleBackdrop.new()  # GFX-048: same night-mountain backdrop as the title screen
	backdrop.show_figure = false  # WU-826: the centred panel would hide his head; the portrait is the player here
	add_child(backdrop)

	var panel := UIStyle.panel(Vector2(860, 0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UIStyle.label("A New Life", 30, UIStyle.ACCENT))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	box.add_child(columns)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(260, 0)
	left.add_theme_constant_override("separation", 6)
	columns.add_child(left)
	var frame := PanelContainer.new()
	var fsb := StyleBoxFlat.new()  # WU-779: an even 2 px border by construction (the pack panel showed edges on two sides only)
	fsb.bg_color = Color(0.08, 0.1, 0.1)
	fsb.set_border_width_all(2)
	fsb.border_color = UIStyle.ACCENT.darkened(0.3)
	fsb.set_content_margin_all(FRAME_PAD)
	frame.add_theme_stylebox_override("panel", fsb)
	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(PixelFigure.SIZE * 6)
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_aura = Control.new()  # WU-575: soft glow behind the figure in the dominant root's colour
	_aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aura.draw.connect(_draw_aura)
	frame.add_child(_aura)
	frame.add_child(_portrait)
	var framed := CenterContainer.new()
	framed.add_child(frame)
	left.add_child(framed)
	_frame = frame
	_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # WU-779: even border on all four sides
	_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_body_holder = Control.new()  # WU-779: the world sprite the player will walk in, bobbing 1 source px
	_body_holder.name = "body_holder"
	_body_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_body = TextureRect.new()
	_body.name = "body_preview"
	_body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_body.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_body.stretch_mode = TextureRect.STRETCH_SCALE
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body_holder.add_child(_body)
	left.add_child(_body_holder)
	_surname_edit = _field(left, "Surname", "", 12)
	_name_edit = _field(left, "Given name", "", 16)
	left.add_child(UIStyle.label("Sex", 14, Color(0.75, 0.75, 0.75)))
	_gender = OptionButton.new()
	for g in Names.genders(GameState.data):
		_gender.add_item(g.capitalize())
		_gender.set_item_metadata(_gender.item_count - 1, g)
	_gender.item_selected.connect(func(_i: int) -> void: _on_gender_changed())
	left.add_child(_gender)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	columns.add_child(right)
	_root_title = UIStyle.label("", 20, UIStyle.ACCENT)
	right.add_child(_root_title)
	_root_box = VBoxContainer.new()
	_root_box.add_theme_constant_override("separation", 4)
	right.add_child(_root_box)
	_talent_box = HBoxContainer.new()
	_talent_box.add_theme_constant_override("separation", 8)
	right.add_child(_talent_box)
	_element_line = UIStyle.label("", 13, Color(0.6, 0.6, 0.6))
	_element_line.name = "element_line"
	_element_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_element_line)
	right.add_child(UIStyle.label("Attributes", 20, UIStyle.ACCENT))
	_attr_box = GridContainer.new()
	_attr_box.columns = 3
	_attr_box.add_theme_constant_override("h_separation", 8)
	_attr_box.add_theme_constant_override("v_separation", 4)
	_attr_box.draw.connect(_draw_attr_highlight)
	_attr_box.sort_children.connect(_attr_box.queue_redraw)  # the highlight follows the laid-out widths
	right.add_child(_attr_box)
	_attr_about = UIStyle.label("", 13, Color(0.7, 0.7, 0.7))
	_attr_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_attr_about.custom_minimum_size = Vector2(0, 36)
	right.add_child(_attr_about)
	var pad_hint := UIStyle.label(InputConfig.hint("(PgUp-PgDn: read about each)", "(Right stick: read about each)"), 12, Color(0.5, 0.5, 0.5))
	pad_hint.name = "pad_hint"
	right.add_child(pad_hint)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	_reroll_button = UIStyle.button("Reroll Fate", _reroll)
	_begin_button = UIStyle.button("Begin", _begin)
	var back := UIStyle.button("Back", func(): get_tree().change_scene_to_file(MAIN_MENU))
	for b: Button in [_reroll_button, _begin_button, back]:  # GFX-048: equal, finger-sized buttons
		b.custom_minimum_size = Vector2(160, 44)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(b)
	box.add_child(buttons)
	# Gamepad/keyboard path: name fields, sex and buttons are all reachable.
	add_child(UIStyle.centered(panel))
	_gender.focus_neighbor_bottom = _reroll_button.get_path()
	_reroll_button.focus_neighbor_top = _gender.get_path()

	_surname_edit.text_changed.connect(func(_t: String) -> void: _name_edited = true)
	_name_edit.text_changed.connect(func(_t: String) -> void: _name_edited = true)
	_roll_name(true)
	_roll(false)
	_begin_button.grab_focus.call_deferred()  # WU-568: Begin is the default focus; Reroll is one step left


func _field(parent: Control, caption: String, text: String, max_len: int) -> LineEdit:
	parent.add_child(UIStyle.label(caption, 14, Color(0.75, 0.75, 0.75)))
	var edit := LineEdit.new()
	edit.placeholder_text = caption
	edit.text = text
	edit.max_length = max_len
	parent.add_child(edit)
	return edit


## WU-830: fills the name fields with a generated, never-reserved name (given name only when `surname` is false).
func _roll_name(surname: bool) -> void:
	var data := GameState.data
	var sur := _surname_edit.text
	var given := ""
	for _try in 20:
		if surname:
			sur = Names.roll_surname(data, GameState.rng)
		given = Names.roll_given_name(data, _selected_gender(), GameState.rng)
		if not Names.is_reserved(data, Names.full_name(sur, given)):
			break
	_surname_edit.text = sur
	_name_edit.text = given
	_name_edited = false  # programmatic fill, not a typed name


## Reroll button: new fate, then focus Begin so a gamepad player can start at once.
func _reroll() -> void:
	if not _name_edited:
		_roll_name(true)
	_roll()
	_begin_button.grab_focus()


## "1.60x, Earth Root (average is 1.0x)" for the talent line.
static func talent_text(roots: Dictionary, data: GameData) -> String:
	return "%.2fx, %s (average is 1.0x)" % [SpiritualRoots.cultivation_multiplier(roots, data), SpiritualRoots.grade_for(roots, data).get("name", "Unknown")]


## GFX-048: how good a talent multiplier is, as {"label", "color"}, so the reroll shows the root's quality at a glance.
static func talent_verdict(multiplier: float) -> Dictionary:
	if multiplier < 0.8:
		return {"label": "Poor", "color": Color("d98a6a")}
	if multiplier < 1.2:
		return {"label": "Average", "color": Color("d6d6d6")}
	if multiplier < 1.8:
		return {"label": "Good", "color": Color("9bd67a")}
	if multiplier < 2.6:
		return {"label": "Excellent", "color": Color("6fd0e8")}
	return {"label": "Heaven-sent", "color": UIStyle.ACCENT}


## Rolls a new candidate and rebuilds the portrait, root rows, talent badge and attribute rows.
func _roll(animate: bool = true) -> void:
	var data := GameState.data
	_candidate = CharacterFactory.create(_name_edit.text, data, GameState.rng, _selected_gender())
	_bars.clear()
	_refresh_portrait()
	var grade := SpiritualRoots.grade_for(_candidate.spiritual_roots, data)
	_root_title.text = root_title_text(grade)
	_root_title.tooltip_text = "%s Fewer elements, purer qi: %.1fx base%s" % [grade.get("blurb", ""), float(grade.get("cultivation_multiplier", 1.0)), breakthrough_text(grade)]
	_root_title.mouse_filter = Control.MOUSE_FILTER_PASS
	_clear(_root_box)
	for e in data.root_elements:
		var purity := int(_candidate.spiritual_roots.get(e["id"], 0))
		if purity <= 0:
			continue
		var row := HBoxContainer.new()
		row.name = "root_" + String(e["id"])
		row.add_theme_constant_override("separation", 8)
		var swatch := ColorRect.new()
		swatch.color = CharacterSheet.ELEMENT_COLORS.get(String(e["id"]), Color.WHITE)
		swatch.custom_minimum_size = Vector2(14, 14)
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(swatch)
		var name_label := UIStyle.label(String(e["name"]), 15)
		name_label.custom_minimum_size = Vector2(60, 0)
		row.add_child(name_label)
		row.add_child(_bar_for(swatch.color, purity, 100, Vector2(200, 12)))
		var num := UIStyle.label(str(purity), 15)
		num.custom_minimum_size = Vector2(32, 0)
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(num)
		_root_box.add_child(row)
	_clear(_talent_box)
	var mult := SpiritualRoots.cultivation_multiplier(_candidate.spiritual_roots, data)
	var verdict := talent_verdict(mult)
	var badge := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = (verdict["color"] as Color).darkened(0.65)
	sb.border_color = verdict["color"]
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	badge.add_theme_stylebox_override("panel", sb)
	badge.add_child(UIStyle.label(String(verdict["label"]), 15, verdict["color"]))
	badge.name = "talent_badge"
	_talent_box.add_child(badge)
	_talent_box.add_child(UIStyle.label("%.2fx cultivation speed (average is 1.0x)" % mult, 14, Color(0.6, 0.6, 0.6)))
	_element_line.text = dominant_description(_candidate.spiritual_roots, data)
	_clear(_attr_box)
	_attr_rows.clear()
	_attr_descs.clear()
	for attr in data.attributes:
		var desc := String(attr["description"])
		var name_label := UIStyle.label(String(attr["name"]), 15)
		name_label.name = "attr_" + String(attr["id"])
		name_label.custom_minimum_size = Vector2(150, 0)
		var value := _candidate.attribute(attr["id"])
		var num := UIStyle.label(str(value), 15)
		num.custom_minimum_size = Vector2(32, 0)
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var bar := _bar_for(UIStyle.ACCENT, value, maxi(int(attr.get("roll_max", 20)), 20), Vector2(300, 14))
		var idx := _attr_rows.size()
		var cells: Array = [name_label, num, bar]
		for c: Control in cells:
			c.tooltip_text = desc
			c.mouse_filter = Control.MOUSE_FILTER_PASS
			c.mouse_entered.connect(_select_attr.bind(idx))
			_attr_box.add_child(c)
		_attr_rows.append(cells)
		_attr_descs.append(desc)
	_attr_index = clampi(_attr_index, 0, maxi(_attr_rows.size() - 1, 0))
	_select_attr(_attr_index)
	if animate:
		_animate()


func _show_about(text: String) -> void:
	_attr_about.text = text


## F-005e: ", breakthroughs +10%" / "-10%" for a grade with a breakthrough_mod, else "".
static func breakthrough_text(grade: Dictionary) -> String:
	var pct := roundi(float(grade.get("breakthrough_mod", 0.0)) * 100.0)
	if pct == 0:
		return ""
	return ", breakthroughs %s%d%%" % ["+" if pct > 0 else "-", absi(pct)]


## WU-578: "Earth Root: two elements" (the grade's element_count as a word).
static func root_title_text(grade: Dictionary) -> String:
	var words := ["", "one", "two", "three", "four", "five"]
	var n := int(grade.get("element_count", 0))
	var name := String(grade.get("name", "Spiritual Root"))
	if n < 1 or n >= words.size():
		return name
	return "%s: %s element%s" % [name, words[n], "" if n == 1 else "s"]


## Highlights attribute row `i` and shows its full description.
func _select_attr(i: int) -> void:
	if i < 0 or i >= _attr_descs.size():
		return
	_attr_index = i
	_show_about(_attr_descs[i])
	_attr_box.queue_redraw()


func _draw_attr_highlight() -> void:
	if _attr_index < 0 or _attr_index >= _attr_rows.size():
		return
	var cells: Array = _attr_rows[_attr_index]
	var first: Control = cells[0]
	var last: Control = cells[cells.size() - 1]
	var r := Rect2(first.position - Vector2(4, 1), Vector2(last.position.x + last.size.x - first.position.x + 8, first.size.y + 2))
	_attr_box.draw_rect(r, Color(UIStyle.ACCENT, 0.12))


## Right stick / PageUp / PageDown step the highlighted attribute, so a pad player can read every "about" line.
func _unhandled_input(event: InputEvent) -> void:
	if _attr_rows.is_empty():
		return
	var step := 0
	if event is InputEventJoypadMotion:  # one step per stick push, not one per motion event
		var held := event.is_action_pressed("scroll_down") or event.is_action_pressed("scroll_up")
		if not held:
			# WU-580: only the right stick's Y axis returning to its dead zone re-arms a step (left-stick drift must not).
			if stick_released(event):
				_stick_held = false
			return
		if _stick_held:
			return
		_stick_held = true
	if event.is_action_pressed("scroll_down"):
		step = 1
	elif event.is_action_pressed("scroll_up"):
		step = -1
	if step != 0:
		_select_attr(clampi(_attr_index + step, 0, _attr_rows.size() - 1))
		get_viewport().set_input_as_handled()


## C-401: what the strongest element(s) favour; two equal top roots name both, with the first one's text.
static func dominant_description(roots: Dictionary, data: GameData) -> String:
	var best := 0
	for e in data.root_elements:
		best = maxi(best, int(roots.get(e["id"], 0)))
	if best <= 0:
		return ""
	var names: Array[String] = []
	var text := ""
	for e in data.root_elements:
		if int(roots.get(e["id"], 0)) == best and names.size() < 2:
			names.append(String(e["name"]))
			if text == "":
				text = String(e.get("description", ""))
	return "%s: %s" % [" and ".join(names), text]


## WU-575: colour(s) of the strongest root(s): one colour, or two for two equal top roots.
static func dominant_colors(roots: Dictionary, data: GameData) -> Array[Color]:
	var best := 0
	for e in data.root_elements:
		best = maxi(best, int(roots.get(e["id"], 0)))
	var out: Array[Color] = []
	if best <= 0:
		return out
	for e in data.root_elements:
		if int(roots.get(e["id"], 0)) == best and out.size() < 2:
			out.append(CharacterSheet.ELEMENT_COLORS.get(String(e["id"]), Color.WHITE))
	return out


func _draw_aura() -> void:
	if _aura_colors.is_empty():
		return
	var size := _aura.size
	var centre := size * 0.5
	var radius := minf(size.x, size.y) * 0.5
	for i in 2:
		var col: Color = _aura_colors[mini(i, _aura_colors.size() - 1)]
		var off := Vector2.ZERO if _aura_colors.size() == 1 else Vector2(-radius * 0.28 if i == 0 else radius * 0.28, 0)
		for step in 7:
			var t := float(step) / 6.0
			var c := col
			c.a = 0.07 + 0.05 * t
			_aura.draw_circle(centre + off, radius * (1.0 - 0.75 * t), c)
		if _aura_colors.size() == 1:
			break


func _bar_for(color: Color, value: int, max_value: int, size: Vector2) -> ProgressBar:
	var bar := UIStyle.bar(size, color)
	bar.max_value = max_value
	bar.value = value
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bars.append(bar)
	return bar


## Bars grow from 0 and the portrait flashes (0.25 s) after a reroll.
func _animate() -> void:
	var tween := create_tween().set_parallel(true)
	for bar in _bars:
		var target := bar.value
		bar.value = 0
		tween.tween_property(bar, "value", target, 0.25)
	_portrait.modulate = Color(2, 2, 2)
	tween.tween_property(_portrait, "modulate", Color.WHITE, 0.15)


func _clear(box: Container) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()


func _refresh_portrait() -> void:
	_candidate.gender = _selected_gender()
	_aura_colors = dominant_colors(_candidate.spiritual_roots, GameState.data)
	_aura.queue_redraw()
	PlayerLook.show_in(_portrait, PlayerLook.portrait(_candidate, GameState.data), 3, 6)  # GFX-342
	_frame.custom_minimum_size = _portrait.custom_minimum_size + Vector2.ONE * float(2 * (FRAME_PAD + 2))  # WU-779: size from the portrait
	_refresh_body()


## WU-779: the sheet the world player uses, idle facing down, at an integer zoom.
func _refresh_body() -> void:
	var key := Player.sprite_key(Vector2.ZERO, "down", _candidate.gender, PlayerLook.sheet_prefix(_candidate))
	var tex := Sprites.frame(key, 0)
	_body.texture = tex
	if tex != null:
		_body.size = tex.get_size() * BODY_ZOOM
		_body_holder.custom_minimum_size = tex.get_size() * BODY_ZOOM + Vector2(0, BODY_ZOOM)
		_body.position = Vector2(0, BODY_ZOOM)


func _process(delta: float) -> void:
	_body_time += delta  # 2-frame idle step: a 1 source-pixel lift, frozen under reduced motion
	if _body != null and _body.texture != null:
		_body.position.y = BODY_ZOOM + Player.idle_bob(_body_time, MotionFx.reduced()) * BODY_ZOOM


func _on_gender_changed() -> void:
	if not _name_edited:
		_roll_name(false)
	_refresh_portrait()


func _begin() -> void:
	var given := _name_edit.text.strip_edges()
	Names.apply(_candidate, _surname_edit.text, given if given != "" else "Nameless")
	_candidate.gender = _selected_gender()
	GameState.start_session(_candidate)
	get_tree().change_scene_to_file(WORLD)


func _selected_gender() -> String:
	if _gender.selected < 0:
		return ""
	return String(_gender.get_item_metadata(_gender.selected))


## WU-580: true when `event` is the right stick's Y axis back inside the dead zone.
static func stick_released(event: InputEventJoypadMotion) -> bool:
	return event.axis == JOY_AXIS_RIGHT_Y and absf(event.axis_value) < 0.5
