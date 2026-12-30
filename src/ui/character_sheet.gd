class_name CharacterSheet
extends PanelContainer
## Modal character overview: identity and family, sect reputation, attributes, roots and
## professions, and a Gear strip whose filled rows unequip. "Train children" opens
## the ChildTrainingScreen. Items live in
## InventoryScreen. Old saves without a gender get a one-time gender picker here.
## The text scrolls (PgUp/PgDn, right stick) so a long sheet still fits a Steam Deck.

signal closed
## WU-417: the "Open village book" button on the Village crafts card.
signal book_requested

## Tallest the text area may grow before it scrolls, so the sheet fits 1280x800.
const MAX_TEXT_HEIGHT := 470.0
## WU-745: gap between right-column cards and their top/bottom padding (was 8 and 12).
const CARD_GAP := 4
const CARD_PAD_V := 6
const SCROLL_SPEED := 900.0
const LEFT_WIDTH := 250.0
## WU-772: text width of a gear row (the column minus the button margins and the 32 px icon).
const GEAR_ROW_AVAIL := 170.0
const CRAFTS_TITLE := "Village crafts"
const PATH_TITLE := "Path"
const ELEMENT_COLORS := {
	"metal": Color("c8ccd4"), "wood": Color("6fbf5a"), "water": Color("4a9be8"),
	"fire": Color("e8603a"), "earth": Color("c49a4a"),
}

var _scroll: ScrollContainer
## WU-744: shown only while the right column is taller than its scroll area.
var scroll_hint: Label
var _portrait: TextureRect
var _portrait_frame: PanelContainer
var _name_label: Label
var _realm_label: Label
var _age_label: Label
var _qi_bar: ProgressBar
var _qi_label: Label
var _root_title: Label
var _root_box: VBoxContainer
## Full BBCode source of the sheet (hidden); the visible cards are cut from it.
var _text: RichTextLabel
var _cards: VBoxContainer
var _recharge: Button
var _action_row: HFlowContainer
var _gender_row: HBoxContainer
var _equip_row: HBoxContainer
var _gear_box: VBoxContainer
## WU-834: the five attributes, two per row, in the left column.
var _attr_label: Label
var _gear_stats: Label
var _train_children: Button
var _tactic_button: Button
var _tactic_blurb: Label
var _family_button: Button
## Beast whose Release button awaits its confirming second press (FH-015).
var _release_confirm := ""
## Village skill rows for the "Village crafts" card (see craft_rows).
var _craft_rows: Array[Dictionary] = []


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(620 + LEFT_WIDTH + 12, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	box.add_child(columns)
	columns.add_child(_build_left_column())
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(_scroll)
	scroll_hint = UIStyle.hint_label("[PgUp/PgDn]: scroll", "Right stick: scroll", 14, Color(0.6, 0.6, 0.6))
	scroll_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	scroll_hint.visible = false
	box.add_child(scroll_hint)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.visible = false
	add_child(_text)
	_cards = VBoxContainer.new()
	_cards.add_theme_constant_override("separation", CARD_GAP)
	_cards.custom_minimum_size = Vector2(596, 0)
	_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards.resized.connect(_fit_scroll)
	_scroll.add_child(_cards)
	_gender_row = HBoxContainer.new()
	_gender_row.add_theme_constant_override("separation", 8)
	_gender_row.add_child(UIStyle.label("Your gender is unknown. Choose:", 16))
	for g in Names.genders(GameState.data):
		_gender_row.add_child(UIStyle.button(g.capitalize(), func(): _choose_gender(g)))
	box.add_child(_gender_row)
	_equip_row = HBoxContainer.new()
	_equip_row.add_theme_constant_override("separation", 8)
	box.add_child(_equip_row)
	var tactic_row := HBoxContainer.new()
	tactic_row.add_theme_constant_override("separation", 12)
	box.add_child(tactic_row)
	_tactic_button = UIStyle.button("Tactic: Steady", _cycle_tactic)
	_tactic_button.name = "TacticButton"
	tactic_row.add_child(_tactic_button)
	_tactic_blurb = UIStyle.label("", 14, UIStyle.HINT)
	_tactic_blurb.name = "TacticBlurb"
	tactic_row.add_child(_tactic_blurb)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	box.add_child(spacer)
	_action_row = HFlowContainer.new()
	_action_row.add_theme_constant_override("h_separation", 12)
	_action_row.add_theme_constant_override("v_separation", 8)
	box.add_child(_action_row)
	_recharge = UIStyle.button("Recharge artifact", func(): GameState.recharge_artifact())
	_action_row.add_child(_recharge)
	_train_children = UIStyle.button("Train children", func(): EventBus.child_training_requested.emit())
	_action_row.add_child(_train_children)
	_family_button = UIStyle.button("Family tree", func(): EventBus.family_requested.emit())
	_action_row.add_child(_family_button)
	_action_row.add_child(UIStyle.button("Close", close))
	EventBus.player_changed.connect(_on_player_changed_rebuild)


func _build_left_column() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(LEFT_WIDTH, 0)
	col.add_theme_constant_override("separation", 4)
	_portrait_frame = PanelContainer.new()
	var frame := _portrait_frame
	frame.add_theme_stylebox_override("panel", UIStyle.panel_style())
	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(PixelFigure.SIZE * 3)
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.add_child(_portrait)
	var framed := CenterContainer.new()
	framed.add_child(frame)
	col.add_child(framed)
	_name_label = UIStyle.label("", 24, UIStyle.ACCENT)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_name_label)
	_age_label = UIStyle.label("", 14, Color("bbbbbb"))
	_age_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_age_label)
	_realm_label = UIStyle.label("", 17)
	_realm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_realm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_realm_label)
	_qi_bar = UIStyle.bar(Vector2(0, 12), Color("6fd3c1"))
	col.add_child(_qi_bar)
	_qi_label = UIStyle.label("", 13, Color("bbbbbb"))
	_qi_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_qi_label)
	_root_title = UIStyle.label("", 15, UIStyle.ACCENT)
	col.add_child(_root_title)
	_root_box = VBoxContainer.new()
	_root_box.add_theme_constant_override("separation", 3)
	col.add_child(_root_box)
	_attr_label = UIStyle.label("", 14, Color("dddddd"))  # WU-834: visible without scrolling
	_attr_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_attr_label)
	col.add_child(UIStyle.label("Gear", 15, UIStyle.ACCENT))
	_gear_box = VBoxContainer.new()
	_gear_box.add_theme_constant_override("separation", 3)
	col.add_child(_gear_box)
	_gear_stats = UIStyle.label("", 14, Color("bbbbbb"))
	col.add_child(_gear_stats)
	return col


## WU-834: attributes two per row ("Name: N   Name: N").
static func attribute_text(p: CharacterData, data: GameData) -> String:
	var rows: PackedStringArray = []
	var cells: PackedStringArray = []
	for attr in data.attributes:
		cells.append("%s %d" % [attr["name"], p.attribute(attr["id"])])
		if cells.size() == 2:
			rows.append("   ".join(cells))
			cells = []
	if not cells.is_empty():
		rows.append("   ".join(cells))
	return "\n".join(rows)


## Fills the left column from the player: portrait, name, age, realm, qi bar, root bars.
func _rebuild_left() -> void:
	var p := GameState.player
	var data := GameState.data
	var tex := PlayerLook.portrait(p, data)
	PlayerLook.show_in(_portrait, tex, 1, 3)  # GFX-342; WU-834: smaller so Attributes fit
	# GFX-384: a pack face sits in the same scaled faceset frame as the dialogue face.
	var box: StyleBox = PortraitBox.face_frame(1) if PortraitBox.is_face(tex) else null
	_portrait_frame.add_theme_stylebox_override("panel", box if box != null else UIStyle.panel_style())
	_name_label.text = p.name
	_attr_label.text = attribute_text(p, data)
	_age_label.text = "Age %d of %d · Born %s" % [p.age_years(), Cultivation.lifespan_years(p, data), Folk.player_birthday_text(p).replace("Month ", "M").replace(", Day ", " D")]
	var arts_years := Cultivation.arts_lifespan_years(p, data)
	if arts_years > 0:
		_age_label.text += " (+%d yrs from arts)" % arts_years
	var pace_density := Cultivation.pace_density(p, data, GameState.current_region)
	var pace := Cultivation.years_to_next_realm(p, data, pace_density)
	if pace >= 0.0:
		var pace_at := Cultivation.pace_region(p, data, GameState.current_region)
		if pace_at != "":
			_age_label.text += "\n%s (%s left, cultivating at %s)" % [Guidance.pace_text(p, data, pace, "").replace(" years", " yr").replace(" year", " yr"), Text.count_of(Cultivation.years_left(p, data), "yr"), Exploration.region_name(data, pace_at)]
		else:
			var recent := Cultivation.years_to_next_realm_recent(p, data, GameClock.total_days)
			var left := Cultivation.years_left(p, data)
			if recent >= 0.0 and recent < pace:
				_age_label.text += "\n" + recent_pace_line(p, data, recent, left)
				if recent > float(left):
					# pace > recent > left, so pace_lines has its second line: "Biggest speed-up: ..." or "No faster way known yet"
					_age_label.text += "\n" + Guidance.pace_lines(p, data, pace, left, pace_density, GameState.current_region, GameState.world_flags)[1]
				pace = recent
			else:
				_age_label.text += "\n" + "\n".join(Guidance.pace_lines(p, data, pace, Cultivation.years_left(p, data), pace_density, GameState.current_region, GameState.world_flags))
		_age_label.add_theme_color_override("font_color", UIStyle.CATEGORY_COLORS["warning"] if pace > float(Cultivation.years_left(p, data)) else Color("bbbbbb"))
	else:
		_age_label.add_theme_color_override("font_color", Color("bbbbbb"))
	_realm_label.text = Cultivation.realm_label(p, data)
	var need := Cultivation.qi_required(p, data)
	_qi_bar.max_value = maxf(need, 1.0)
	_qi_bar.value = _qi_bar.max_value if Cultivation.is_at_bottleneck(p, data) else minf(p.qi, need)
	_qi_label.text = "Qi %d / %d" % [int(p.qi), int(need)] if not Cultivation.is_at_bottleneck(p, data) else "At the bottleneck"
	_root_title.text = SpiritualRoots.grade_for(p.spiritual_roots, data).get("name", "No Spiritual Root")
	for child in _root_box.get_children():
		_root_box.remove_child(child)
		child.queue_free()
	for row in root_rows(p.spiritual_roots, data):
		var line := HBoxContainer.new()
		line.name = "root_" + String(row["id"])
		line.add_theme_constant_override("separation", 6)
		var name_label := UIStyle.label(String(row["name"]), 14)
		name_label.custom_minimum_size = Vector2(52, 0)
		line.add_child(name_label)
		var bar := UIStyle.bar(Vector2(150, 10), ELEMENT_COLORS.get(String(row["id"]), Color.WHITE))
		bar.max_value = 100
		bar.value = int(row["value"])
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(bar)
		var value_label := UIStyle.label(str(int(row["value"])), 14)
		value_label.custom_minimum_size = Vector2(28, 0)
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(value_label)
		_root_box.add_child(line)
	_rebuild_gear()


## WU-554: one row per equipment slot (icon, name, stats); a filled row is a button that unequips it.
func _rebuild_gear() -> void:
	var p := GameState.player
	var data := GameState.data
	for child in _gear_box.get_children():
		_gear_box.remove_child(child)
		child.queue_free()
	for slot in Equipment.SLOTS:
		var item_id := String(p.equipment.get(slot, ""))
		var b := Button.new()
		b.name = "gear_" + slot
		b.flat = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 14)
		b.custom_minimum_size = Vector2(0, 44)
		if item_id == "" or not data.items.has(item_id):
			b.text = "No %s" % slot
			b.disabled = false
			b.focus_mode = Control.FOCUS_NONE
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_theme_color_override("font_color", Color("777777"))
			b.icon = _empty_slot_icon(slot)
			b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		else:
			b.text = "%s\n%s" % [data.items[item_id]["name"], Equipment.describe_stats(data, item_id)]
			b.tooltip_text = "Press to unequip"
			ItemIcon.apply(b, ItemRow.doubled(ItemIcon.for_id(data, item_id)))
			b.add_theme_constant_override("icon_max_width", ItemRow.ICON_PX)
			b.pressed.connect(func() -> void:
				Audio.play("press")
				_unequip(slot))
		UIStyle.fit_row_name(b, b.text, GEAR_ROW_AVAIL, 14, 44.0)  # WU-772: wrap, never cut
		_gear_box.add_child(b)
	var stats := Combat.stats(p, data)
	_gear_stats.text = "Attack %d  Defense %d" % [int(stats["attack"]), int(stats["defense"])]


## GFX-346: a dimmed pack silhouette for an empty slot (weapon: sword, armor: armour piece), drawn at 2x.
func _empty_slot_icon(slot: String) -> Texture2D:
	return empty_slot_texture(slot)


## The dimmed (modulate ~0.35) pack icon for an empty `slot`, doubled to 32 px; null when the pack has none.
static func empty_slot_texture(slot: String) -> Texture2D:
	var tex := Sprites.texture("icon_" + slot)
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img = ItemRow.scaled_for_slot(img, ItemRow.ICON_PX)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c.r * 0.35, c.g * 0.35, c.b * 0.35, c.a * 0.7))
	return ImageTexture.create_from_image(img)


## One row per element, in data order: {id, name, value 0-100}; a missing element is 0.
static func root_rows(roots: Dictionary, data: GameData) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for e in data.root_elements:
		rows.append({"id": e["id"], "name": e["name"], "value": int(roots.get(e["id"], 0))})
	return rows


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _process(delta: float) -> void:
	if not visible:
		return
	scroll_hint.visible = overflows()
	var dir := Input.get_axis("scroll_up", "scroll_down")
	if dir != 0.0:
		_scroll.scroll_vertical += int(dir * SCROLL_SPEED * delta)


## WU-744: true when the cards are taller than the scroll area may grow.
func overflows() -> bool:
	return _cards.get_combined_minimum_size().y > MAX_TEXT_HEIGHT + 1.0


## The scroll area is as tall as the text, up to MAX_TEXT_HEIGHT.
func _fit_scroll() -> void:
	_scroll.custom_minimum_size = Vector2(620, minf(_cards.size.y, MAX_TEXT_HEIGHT))


## WU-737: the recharge button's text; short of stones it says how many you have.
static func recharge_label(cost: int, stones: int) -> String:
	if stones < cost:
		return "Recharge artifact (%d spirit stones, you have %d)" % [cost, stones]
	return "Recharge artifact (%d spirit stones)" % cost


func open() -> void:
	_release_confirm = ""
	_rebuild()
	_scroll.scroll_vertical = 0
	scroll_hint.visible = overflows()
	visible = true
	_default_focus().grab_focus.call_deferred()


func _default_focus() -> Button:
	if _gender_row.visible:
		return _gender_row.get_child(1) as Button
	return _action_row.get_child(-1) as Button


func _choose_gender(gender: String) -> void:
	GameState.choose_gender(gender)
	_default_focus().grab_focus.call_deferred()


func close() -> void:
	_release_confirm = ""
	if not visible:
		return
	visible = false
	closed.emit()


## WU-556: "Son of the Lin family" (by gender); "" when nothing is known.
static func identity_line(p: CharacterData) -> String:
	var kin := {"male": "son", "female": "daughter"}.get(p.gender, "child") as String
	if p.surname != "":
		return "%s of the %s family" % [kin.capitalize(), p.surname]
	return p.gender.capitalize()


func _rebuild() -> void:
	var p := GameState.player
	var data := GameState.data
	var accent := UIStyle.ACCENT.to_html(false)
	_rebuild_left()
	var t := ""
	var identity := identity_line(p)
	if identity != "":
		t += "%s\n" % identity
	var bloodline := Bloodlines.describe(p, data)
	if bloodline != "":
		t += "Bloodline: %s\n" % bloodline
		var bonuses := bloodline_bonus_text(data, p.bloodline)
		if bonuses != "":
			t += "  [color=#aaaaaa]%s: %s[/color]\n" % ["Grants" if p.bloodline_awakened else "Will grant", bonuses]
	t += "Cultivation speed: %.2f qi/day here\n" % Cultivation.qi_per_day(p, data, GameState.hint_density())
	var devoured := "   |   Cultivators devoured: %d" % p.devoured if p.devoured > 0 else ""
	t += "Alignment: %s (%d)%s   |   %s\n\n" % [Alignment.tier_name(p.alignment, data), p.alignment, devoured, Sects.describe(p, data)]
	var rank_line := SectFactions.rank_line(p, GameState.sect_standings())
	var contribution := contribution_line(p)
	if rank_line != "":
		t += rank_line + "\n" + (contribution + "\n" if contribution != "" else "") + "\n"
	elif contribution != "":
		t += contribution + "\n\n"
	var rival_line := rival_line(p, data, GameState.npcs, GameState.npc_favor, GameState.world_flags, GameState.current_region)
	if rival_line != "":
		t += "[color=#%s]Rival[/color]\n  %s\n\n" % [accent, rival_line]
	_gender_row.visible = p.gender == ""
	_craft_rows = craft_rows(p, data)
	if not _craft_rows.is_empty():
		t += "[color=#%s]%s[/color]\n" % [accent, CRAFTS_TITLE]
		for row in _craft_rows:
			t += "  %s: %s (%d)\n" % [row["name"], row["rank"], row["xp"]]
			if String(row["note"]) != "":
				t += "  %s\n" % row["note"]
		t += "\n"
	var density := GameState.hint_density()
	var all_hints := Guidance.hints(p, data, density, 6, GameState.npcs, GameState.world_flags, GameState.current_region, GameClock.total_days, GameState.npc_favor, false, GameState.world_events)
	var goal := Guidance.goal_line(p, data, GameState.world_flags, GameState.clan, density, GameState.current_region, GameClock.total_days, GameState.npcs, GameState.npc_favor)
	var hints := next_step_rows(p, all_hints, goal, 4)
	if not hints.is_empty():
		t += "[color=#%s]Next steps[/color]\n" % accent
		t += next_steps_text(hints, InputConfig.current_label("toggle_journal")) + "\n"
	var family := Family.describe_links(p, GameState.npcs, data)
	family.append_array(Children.describe_pregnancies(p, GameState.npcs))
	if not family.is_empty():
		t += "[color=#%s]Family[/color]\n" % accent
		for line in family:
			t += "  %s\n" % (line if p.artifact_lives != 0 or not line.begins_with("Lives:") else "[color=#%s]%s[/color]" % [UIStyle.danger_color("Deadly").to_html(false), line])
		t += "\n"
	var karma := Karma.describe(p, GameState.npcs, GameState.data)
	if not karma.is_empty():
		t += "[color=#%s]Grudges & Debts[/color]\n" % accent
		for line in karma:
			t += "  %s\n" % line
		t += "\n"
	var adventures := SecretRealms.progress_lines(p, data, GameClock.total_days)
	adventures.append_array(Inheritances.progress_lines(p, data, GameState.world_flags))
	if not adventures.is_empty():
		t += "[color=#%s]Adventures[/color]\n" % accent
		for line in adventures:
			t += "  %s\n" % line
		t += "\n"
	var renown := Renown.describe(p, data)
	if not renown.is_empty():
		t += "[color=#%s]Renown[/color]\n" % accent
		for line in renown:
			t += "  %s\n" % line
		t += "\n"
	t += "[color=#%s]Sect Reputation[/color]\n" % accent
	for line in reputation_rows(p, data):
		t += "  %s\n" % line
	var stats := Combat.stats(p, data)
	t += "\n[color=#%s]Combat[/color]\n" % accent
	t += "  Health %d   Attack %d   Defense %d   Speed %d   Crit %d%%\n" % [int(stats["max_hp"]), int(stats["attack"]), int(stats["defense"]), int(stats["speed"]), roundi(stats["crit"] * 100)]
	var body := BodyTempering.describe(p, data)
	t += "  Body: %s\n" % body[0]
	for i in range(1, body.size()):
		t += "    %s\n" % body[i]
	if not p.companions.is_empty():
		t += "\n[color=#%s]Spirit Beasts[/color]\n" % accent
		for line in Beasts.describe(p, data):
			t += "  %s\n" % line
	_rebuild_equip_row()
	_refresh_tactic()
	_train_children.visible = not ChildTrainingScreen.living_children(p, GameState.npcs).is_empty()
	_family_button.visible = not (p.parents.is_empty() and p.spouses.is_empty() and p.children.is_empty())
	if Injuries.has_any(p):
		var danger := UIStyle.CATEGORY_COLORS["danger"].to_html(false)
		t += "\n[color=#%s]Injuries[/color]  (cultivation x%s, combat x%s)\n" % [danger, String.num(Injuries.cultivation_multiplier(p, data), 2), String.num(Injuries.combat_multiplier(p, data), 2)]
		for line in Injuries.describe(p, data):
			t += "  %s\n" % line
	if Buffs.has_any(p):
		t += "\n[color=#%s]Active arts[/color]\n" % accent
		for line in Buffs.describe(p):
			t += "  %s\n" % line
	if p.abode != "":
		var abode := Abodes.get_def(data, p.abode)
		t += "\n[color=#%s]Abode[/color]\n" % accent
		t += "  %s in %s (seclusion qi x%s, chest %d / %d kinds)\n" % [Abodes.abode_name(data, p.abode), Exploration.region_name(data, String(abode.get("region", ""))), String.num(float(abode.get("qi_density", 1.0)), 2), p.abode_storage.size(), Abodes.storage_slots(p, data)]
	t += "\n[color=#%s]Creation Artifact[/color]\n" % accent
	for line in CreationArtifact.describe(p, data):
		t += "  %s\n" % line
	var recharge_cost := CreationArtifact.recharge_cost(p, data)
	var stones := p.item_count("spirit_stone")
	_recharge.visible = p.artifact_lives < int(data.artifact.get("max_lives", 9))
	_recharge.text = recharge_label(recharge_cost, stones)
	_recharge.disabled = stones < recharge_cost
	t += "\n[color=#%s]Techniques[/color]\n" % accent
	if p.techniques.is_empty():
		t += "  None yet. Learn one from a manual.\n"
	for tech_id in TechniquesScreen.listed_ids(p, data):
		if Techniques.knows(p, tech_id):
			t += "  %s (level %d)\n" % [data.techniques[tech_id].name, Techniques.level(p, tech_id)]
	t += "\n[color=#%s]Dao insights[/color]\n" % accent
	var insights := Dao.known_ids(p, data)
	if insights.is_empty():
		t += "  None glimpsed yet. Rare encounters and long practice of a technique can reveal one.\n"
	for insight_id in insights:
		var insight := Dao.def_of(data, insight_id)
		t += "  %s %d/%d (+%d%% to its arts), %s\n" % [insight["name"], Dao.level(p, insight_id), Dao.max_level(data), roundi(float(insight.get("technique_bonus", 0.0)) * Dao.level(p, insight_id) * 100), Dao.progress_text(p, data, insight_id)]
	if not insights.is_empty():
		t += "  Breakthrough chance +%d%%. Contemplate an insight at a meditation spot.\n" % roundi(Dao.breakthrough_bonus(p, data) * 100)
	t += "\n[color=#%s]Professions[/color]\n" % accent
	if p.professions.is_empty():
		t += "  None yet. Work at the Village Workshop to learn a craft.\n"
	for prof_id in p.professions:
		var def: ProfessionDef = data.professions[prof_id]
		var rank := Professions.rank_of(p, prof_id)
		var next := "max" if rank >= Professions.max_rank(data) else "%d / %d xp" % [int(Professions.xp_of(p, prof_id)), int(def.xp_to_next(rank))]
		t += "  %s (%s)\n" % [Professions.rank_title(p, data, prof_id), next]
	t += "\n[color=#%s]Life record[/color]\n" % accent
	var record := LifeStats.lines(p)
	if record.is_empty():
		t += "  Nothing of note yet.\n"
	for line in record:
		t += "  %s\n" % line
	var strongest := strongest_foe_line(data, GameState.world_flags)
	if strongest != "":
		t += "  %s\n" % strongest
	var people_lines := people_lines(p, data, GameState.npcs, GameState.npc_favor, 6, GameState.world_flags, GameClock.total_days)
	if not people_lines.is_empty():
		t += "\n[color=#%s]People you know[/color]\n" % accent
		for line in people_lines:
			t += "  %s\n" % line
	t += "\n[color=#%s]Milestones (%d of %d)[/color]\n" % [accent, p.milestones.size(), data.milestones.size()]
	var upcoming := 0
	for def in data.milestones:
		var mid := String(def["id"])
		if p.milestones.has(mid):
			t += "  %s: %s\n" % [def["name"], def.get("description", "")]
		elif upcoming < 3:
			upcoming += 1
			var count := Milestones.progress_text(p, data, GameState.world_flags, GameState.clan, mid)
			t += "  [color=#888888]%s%s[/color]\n" % [def["name"], "" if count == "" else " (%s)" % count]
	t += "\n[color=#888888]Press [I] for your inventory and [K] for techniques.[/color]"
	_text.text = t
	_build_cards(t)


## Sect Reputation rows: known sects as "Name: Tier (value)", then one folded line
## "Unknown to: A, B" for every sect still at its Unknown tier with value 0.
static func reputation_rows(c: CharacterData, data: GameData) -> PackedStringArray:
	var rows: PackedStringArray = []
	var unknown: PackedStringArray = []
	for sect: SectDef in data.sects.values():
		if Reputation.value(c, data, sect.id) == 0 and Reputation.tier_name(c, data, sect.id) == "Unknown":
			unknown.append(sect.name)
		else:
			rows.append("%s: %s (%d)" % [sect.name, Reputation.tier_name(c, data, sect.id), Reputation.value(c, data, sect.id)])
	if not unknown.is_empty():
		rows.append("Unknown to: %s" % ", ".join(unknown))
	return rows


## Cuts the sheet's BBCode into headed sections: a header is a line that starts with an
## accent- or danger-colored title. Text before the first header is an untitled section.
## Returns [{title, head_color, body}], `title` being the header line's own text.
static func split_sections(t: String) -> Array[Dictionary]:
	var header := RegEx.new()
	header.compile("^\\[color=#(%s|%s)\\](.*?)\\[/color\\](.*)$" % [UIStyle.ACCENT.to_html(false), UIStyle.CATEGORY_COLORS["danger"].to_html(false)])
	var out: Array[Dictionary] = []
	var body := PackedStringArray()
	var cur := {"title": "", "note": "", "color": UIStyle.ACCENT}
	for line in t.split("\n"):
		var m := header.search(line)
		if m != null:
			out.append(_finish_section(cur, body))
			body = PackedStringArray()
			cur = {"title": m.get_string(2), "note": m.get_string(3).strip_edges(), "color": Color(m.get_string(1))}
		else:
			body.append(line)
	out.append(_finish_section(cur, body))
	return out.filter(func(sec: Dictionary) -> bool: return sec["title"] != "" or String(sec["body"]) != "")


static func _finish_section(head: Dictionary, body: PackedStringArray) -> Dictionary:
	# Only blank lines are trimmed at the top: strip_edges() would eat the first row's indent.
	var text := "\n".join(body).lstrip("\n").rstrip(" \n\t")
	if head["note"] != "":
		text = ("%s\n%s" % [head["note"], text]).rstrip(" \n\t")
	return {"title": head["title"], "color": head["color"], "body": text}


func _build_cards(t: String) -> void:
	for c in _cards.get_children():
		_cards.remove_child(c)
		c.queue_free()
	for sec in split_sections(t):
		var card := UIStyle.panel()
		var card_style := card.get_theme_stylebox("panel").duplicate()
		card_style.content_margin_top = CARD_PAD_V  # WU-745: tighter padding shows one more block
		card_style.content_margin_bottom = CARD_PAD_V
		card.add_theme_stylebox_override("panel", card_style)
		if String(sec["title"]) == "":
			sec["title"] = PATH_TITLE
		card.name = "card_" + String(sec["title"]).validate_node_name()
		card.set_meta("title", sec["title"])
		var inner := VBoxContainer.new()
		inner.add_theme_constant_override("separation", 2)
		card.add_child(inner)
		if sec["title"] != "":
			inner.add_child(UIStyle.label(sec["title"], 18, sec["color"]))
		if sec["title"] == CRAFTS_TITLE and not _craft_rows.is_empty():
			for row in _craft_rows:
				inner.add_child(_craft_row(row))
			var book := UIStyle.button("Open village book", func() -> void: book_requested.emit())
			book.name = "VillageBookButton"
			book.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			inner.add_child(book)
			_cards.add_child(card)
			continue
		var body := RichTextLabel.new()
		body.bbcode_enabled = true
		body.fit_content = true
		body.scroll_active = false
		body.add_theme_font_size_override("normal_font_size", 15)
		body.text = sec["body"]
		inner.add_child(body)
		_cards.add_child(card)


## Rows for the "Village crafts" card: {name, rank, xp, progress 0..1, note}; empty while
## no village skill has xp and the catch log is empty.
static func craft_rows(c: CharacterData, data: GameData) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if c.fishing_xp <= 0 and c.gather_xp <= 0 and c.catch_log.is_empty():
		return rows
	rows.append({"name": "Fishing", "rank": Fishing.rank_name(c.fishing_xp), "xp": c.fishing_xp,
		"progress": Fishing.progress(c.fishing_xp), "note": _join_notes([Fishing.rank_perk(c.fishing_xp), Fishing.log_summary(c, data)])})
	rows.append({"name": "Herb lore", "rank": HerbLore.rank_name(data.herb_lore, c.gather_xp), "xp": c.gather_xp,
		"progress": HerbLore.progress(data.herb_lore, c.gather_xp), "note": ""})
	return rows


static func _join_notes(parts: Array) -> String:
	var out: PackedStringArray = []
	for p: String in parts:
		if p != "":
			out.append(p)
	return " ".join(out)


func _craft_row(row: Dictionary) -> Control:
	var box := VBoxContainer.new()
	box.name = "craft_" + String(row["name"]).validate_node_name()
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	var name_label := UIStyle.label("%s: %s" % [row["name"], row["rank"]], 15)
	name_label.custom_minimum_size = Vector2(190, 0)
	line.add_child(name_label)
	var bar := UIStyle.bar(Vector2(200, 10), ELEMENT_COLORS["wood"])
	bar.name = "bar"
	bar.max_value = 1.0
	bar.step = 0.0
	bar.value = float(row["progress"])
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(bar)
	line.add_child(UIStyle.label("%d xp" % int(row["xp"]), 14, Color("bbbbbb")))
	box.add_child(line)
	if String(row["note"]) != "":
		box.add_child(UIStyle.label(String(row["note"]), 14, Color("bbbbbb")))
	return box


## WU-159: "Strongest foe beaten: <realm>" from the highest beat_realm flag set, "" when none.
static func strongest_foe_line(data: GameData, flags: Dictionary) -> String:
	for i in range(data.realms.size() - 1, -1, -1):
		if flags.get(Guidance.beat_realm_flag(data.realms[i].id), false):
			return "Strongest foe beaten: %s" % data.realms[i].name
	return ""


## "Chen Ming, Qi Refining (far ahead of you), a slight" for the player's named rival,
## "<name> has died" if they are dead, "" when there is no rival or you have not met yet.
## WU-763: the Next steps rows: the HUD's goal first (without "Goal: "), then the hints; the "Today in <region>"
## line goes once the player is past Qi Refining 1 or has foraged. At most `limit` rows, no duplicates.
static func next_step_rows(c: CharacterData, hints: PackedStringArray, goal: String, limit: int = 4) -> PackedStringArray:
	var out: PackedStringArray = []
	var goal_text := goal.trim_prefix("Goal: ")
	if goal_text != "":
		out.append(goal_text)
	var past_start := c.realm_index > 0 or c.stage > 0 or LifeStats.get_stat(c, "foraged") >= 1
	for h in hints:
		if past_start and h.begins_with("Today in "):
			continue
		if out.has(h) or h == goal_text:
			continue
		out.append(h)
	if out.size() > limit:
		out.resize(limit)
	return out


## WU-167: at most 3 hint lines; when more were found, a dim pointer to the journal.
static func next_steps_text(hints: PackedStringArray, journal_key: String) -> String:
	var t := ""
	for i in mini(hints.size(), 3):
		t += "- %s\n" % hints[i]
	if hints.size() > 3:
		t += "[color=#%s]More in the Journal (%s)[/color]\n" % [UIStyle.HINT.to_html(false), journal_key]
	return t


## "Contribution: M to spend (lifetime L)" for sect members; "" for rogues.
static func contribution_line(c: CharacterData) -> String:
	if c.is_rogue():
		return ""
	return "Contribution: %d to spend (lifetime %d)" % [Sects.contribution_balance(c), int(c.sect.get("contribution", 0))]


static func rival_line(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary, flags: Dictionary = {}, region_id: String = "") -> String:
	if not flags.get(Rivals.FIRST_MEETING_FLAG, false) or c.rival == "" or not people.has(c.rival):
		return ""
	var r: CharacterData = people[c.rival]
	if not r.alive:
		return "%s has died." % r.name
	var relation := Rivals.relation_text(c, r)
	var feeling := Rivals.attitude_text(Rivals.attitude(c, r, int(favor.get(r.id, 0)), data), r.gender)
	if feeling != "":
		relation += "; " + feeling
	var where := Rivals.where_text(r, data, region_id)  # WU-174: only when the rival is elsewhere
	var line := "%s, %s%s (%s)" % [r.name, Cultivation.realm_label(r, data), where, relation]
	var grudge := Karma.grudge(c, r.id)
	if grudge != 0:
		line += ", " + Karma.grudge_word(grudge, data)
	var fav := int(favor.get(r.id, 0))
	if fav != 0 and feeling == "":
		line += ", " + favor_word(fav, data)
	var record := Rivals.bout_record_text(flags)
	if record != "":
		line += " (%s)" % record
	return line


## WU-105: up to `limit` living non-family NPCs with the highest favor, as
## "Name, Realm, in Region: friendly". Strangers (favor 0) are left out. With `today` >= 0, a
## person waiting on a letter request gets "(asked for <item>, N days left)" (WU-115).
static func people_lines(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary, limit: int = 6, flags: Dictionary = {}, today: int = -1) -> PackedStringArray:
	var ranked: Array = []
	var ids: Dictionary = {}  # WU-178: debts and grudges list someone even at favor 0
	for id: String in favor:
		ids[id] = true
	for id: String in c.gratitude:
		ids[id] = true
	for id: String in c.grudges:
		ids[id] = true
	for id: String in ids:
		var other: CharacterData = people.get(id)
		var f := int(favor.get(id, 0))
		var owed := Karma.gratitude(c, id)
		var held := Karma.grudge(c, id)
		if other == null or not other.alive or id == c.rival:
			continue
		if f == 0 and owed <= 0 and held <= 0:
			continue
		if c.parents.has(id) or c.children.has(id) or c.spouses.has(id):
			continue
		ranked.append([f, other, id, owed, held])
	ranked.sort_custom(func(a: Array, b: Array) -> bool:
		if a[0] != b[0]:
			return a[0] > b[0]
		if a[3] != b[3]:
			return a[3] > b[3]
		return String(a[1].name) < String(b[1].name))
	var out := PackedStringArray()
	for entry: Array in ranked.slice(0, limit):
		var other: CharacterData = entry[1]
		var region_id := Npcs.region_of(other, data)
		var where := String(data.regions.get(region_id, {}).get("name", region_id))
		var line := "%s, %s%s: %s" % [other.name, Cultivation.realm_label(other, data), ", in %s" % where if where != "" else "", favor_word(int(entry[0]), data)]
		var tastes := Family.known_tastes(flags, data, String(entry[2]))
		var liked := 0
		for item_id: String in tastes:
			if int(tastes[item_id]) > 0:
				liked += 1
		if liked >= 1:
			line += " (likes %d known)" % liked
		var request := Letters.open_request(c, String(entry[2]), today) if today >= 0 else {}
		if not request.is_empty():
			var item_id := String(request["item"])
			line += " (asked for %s, %s left)" % [String(data.items.get(item_id, {}).get("name", item_id)), Text.count_of(int(request["until"]) - today, "day")]
		if int(entry[3]) >= int(data.karma.get("gratitude", {}).get("repay", {}).get("min_gratitude", 1)) and int(entry[3]) > 0:
			line += " (owes you)"
		if int(entry[4]) > 0:
			line += " (holds a grudge)"
		out.append(line)
	return out


## A word for how much `favor` an NPC has for you, from the courtship thresholds.
static func favor_word(favor: int, data: GameData) -> String:
	if favor < 0:
		return "cold"
	if favor >= int(data.family.get("proposal", {}).get("min_favor", 1000000)):
		return "devoted"
	if favor >= int(data.family.get("courtship", {}).get("min_favor", 1000000)):
		return "fond"
	return "friendly" if favor >= 10 else "acquainted"


## "+15% cultivation speed, +10% attack" for a bloodline's bonuses.
static func bloodline_bonus_text(data: GameData, bloodline_id: String) -> String:
	var names := {"qi_mult": "cultivation speed", "breakthrough": "breakthrough chance", "max_hp": "health"}
	var parts: PackedStringArray = []
	var bonuses: Dictionary = Bloodlines.def(data, bloodline_id).get("bonuses", {})
	for key in Bloodlines.BONUS_KEYS:
		if bonuses.has(key):
			parts.append("%+d%% %s" % [roundi(float(bonuses[key]) * 100), names.get(key, key.replace("_", " "))])
	var attrs := Bloodlines.attribute_bonuses(data, bloodline_id)
	for attr: Dictionary in data.attributes:
		if attrs.has(attr["id"]):
			parts.append("%+d %s" % [int(attrs[attr["id"]]), attr.get("name", attr["id"])])
	var drift := int(Bloodlines.def(data, bloodline_id).get("alignment_drift", 0))
	if drift != 0:
		parts.append("alignment %+d a year" % drift)
	return ", ".join(parts)


## "Feed <beast>" and Release buttons for spirit beast companions.
## WU-855: the Combat section's tactic button shows the standing tactic and its blurb.
func _refresh_tactic() -> void:
	var t: Dictionary = GameState.data.combat_tactics.get(GameState.player.combat_tactic, {})
	_tactic_button.text = "Tactic: %s" % String(t.get("name", GameState.player.combat_tactic))
	_tactic_blurb.text = String(t.get("blurb", ""))


func _cycle_tactic() -> void:
	GameState.set_combat_tactic(Combat.next_tactic(GameState.data, GameState.player.combat_tactic))
	_refresh_tactic()
	if is_inside_tree() and not _tactic_button.has_focus():
		_tactic_button.grab_focus()


func _rebuild_equip_row() -> void:
	for child in _equip_row.get_children():
		_equip_row.remove_child(child)
		child.queue_free()
	for beast_id in GameState.player.companions:
		var food := Beasts.best_food(GameState.player, GameState.data)
		var label := "Feed %s" % Beasts.beast_name(GameState.data, beast_id)
		if food != "":
			label += " (%s)" % GameState.data.items[food].get("name", food)
		var feed := UIStyle.button(label, func(): GameState.feed_companion(beast_id))
		feed.name = "feed_" + beast_id
		feed.disabled = food == "" or Beasts.check_feed(GameState.player, GameState.data, beast_id, food) != ""
		_equip_row.add_child(feed)
		var release := UIStyle.button("Confirm release?" if _release_confirm == beast_id else "Release", _release_pressed.bind(beast_id))
		release.name = "release_" + beast_id
		if _release_confirm == beast_id:
			release.focus_exited.connect(_release_focus_lost.bind(release).call_deferred)
		_equip_row.add_child(release)
	_equip_row.visible = _equip_row.get_child_count() > 0


## First press arms "Confirm release?", the second frees the beast.
func _release_pressed(beast_id: String) -> void:
	if _release_confirm != beast_id:
		_release_confirm = beast_id
		_rebuild_equip_row()
		var armed := _equip_row.get_node_or_null("release_" + beast_id) as Button
		if armed != null:
			_focus_if_in_tree.call_deferred(armed)
		return
	_release_confirm = ""
	GameState.release_companion(GameState.player.companions.find(beast_id))
	_rebuild_equip_row()
	_default_focus().grab_focus.call_deferred()


func _focus_if_in_tree(button: Control) -> void:
	if is_instance_valid(button) and button.is_inside_tree():
		button.grab_focus()


## Moving focus away from an armed Release button disarms it.
func _release_focus_lost(button: Button) -> void:
	if _release_confirm == "" or (is_instance_valid(button) and button.has_focus()):
		return
	_release_confirm = ""
	_rebuild_equip_row()


func _unequip(slot: String) -> void:
	GameState.unequip(slot)
	# The row was rebuilt by player_changed; keep gamepad focus inside the sheet.
	var target: Button = _default_focus()
	for b in _gear_box.get_children():
		if (b as Button).focus_mode != Control.FOCUS_NONE:
			target = b
			break
	target.grab_focus.call_deferred()


func _on_player_changed_rebuild() -> void:
	if visible:
		_rebuild()


## The "next realm" pace line (WU-727, SIM-237): "Qi Refining at this pace: ~3 months (57 years left)".
static func pace_line(p: CharacterData, data: GameData, pace_years: float, years_left: int) -> String:
	return Guidance.pace_with_left(p, data, pace_years, years_left)


## SIM-206: the sheet's forecast at the recent qi pace: "Qi Refining at your recent pace: ~4 years (57 years left)".
static func recent_pace_line(p: CharacterData, data: GameData, pace_years: float, years_left: int) -> String:
	return Guidance.pace_with_left(p, data, pace_years, years_left, "at your recent pace")
