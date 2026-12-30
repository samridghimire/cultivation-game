class_name FamilyScreen
extends PanelContainer
## Modal family tree (FAM-010), opened from the character sheet: the player's
## parents, spouses, children and grandchildren grouped by generation on the
## left (the departed marked), and for the selected relative their realm, age,
## spiritual roots, bloodline, home, favor, clan rank and training on the right,
## with "Training..." (the ChildTrainingScreen) and "Send to <sect>" / "Recall"
## (FAM-009c) for living children and "Name as heir" for clan members. Rules
## live in Family / Clans / Training / Sects.

signal closed

const NPC_SCRIPT := preload("res://src/world/interactables/npc.gd")
## WU-772: text width of a person row (the 300 px list minus the face, the right tag and the margins).
const ROW_NAME_AVAIL := 140.0
const GRANDCHILD_INDENT := 28
const EMPTY_TEXT := "No family yet. Court a villager you are close to, or adopt at the Temple of Mercy."
const RANK_WORDS := {"wife": "Wife", "concubine": "Concubine", "dao_companion": "Dao companion"}

var _list: VBoxContainer
var _name: Label
var _portrait: PortraitBox
var _relation: Label
var _info: Label
var _favor_slot: VBoxContainer  # WU-847: holds the heart row when the person has favour
var _actions: HBoxContainer
var _sect_actions: VBoxContainer
var _scroll: ScrollContainer  # WU-820: the people list's scroll
var _close_button: Button
var _selected := ""
var _match_open := false  # WU-812: the candidate list is showing in _sect_actions


func _init() -> void:
	add_theme_stylebox_override("panel", UIStyle.card_style())
	custom_minimum_size = Vector2(820, 0)
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	box.add_child(UIStyle.label("Family", 24, UIStyle.ACCENT))
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	box.add_child(columns)
	var scroll := ScrollContainer.new()
	_scroll = scroll
	scroll.follow_focus = true  # WU-820: a focused row scrolls into view
	scroll.custom_minimum_size = Vector2(300, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	var details := VBoxContainer.new()
	details.custom_minimum_size = Vector2(480, 0)
	details.add_theme_constant_override("separation", 8)
	columns.add_child(details)
	_portrait = PortraitBox.new(PortraitBox.SCALE)  # WU-725: the pack face in its frame, else the figure
	var framed := CenterContainer.new()
	framed.add_child(_portrait)
	details.add_child(framed)
	_name = UIStyle.label("", 20, UIStyle.ACCENT)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details.add_child(_name)
	_relation = UIStyle.label("", 15, Color(0.75, 0.75, 0.75))
	_relation.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details.add_child(_relation)
	_info = UIStyle.label("", 15, Color(0.85, 0.85, 0.85))
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_info)
	_favor_slot = VBoxContainer.new()
	details.add_child(_favor_slot)
	_actions = HBoxContainer.new()
	_actions.add_theme_constant_override("separation", 8)
	details.add_child(_actions)
	_sect_actions = VBoxContainer.new()
	_sect_actions.add_theme_constant_override("separation", 6)
	details.add_child(_sect_actions)
	_close_button = UIStyle.button("Close", close)
	box.add_child(_close_button)
	EventBus.player_changed.connect(_on_player_changed_rebuild)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _match_open:  # WU-812: cancel closes the list, not the screen
			_close_match()
			return
		close()


func open() -> void:
	_selected = ""
	_match_open = false
	_rebuild()
	visible = true
	_focus_selected.call_deferred()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## The player's relatives by generation: [[heading, [ids]]] with empty
## generations left out. Grandchildren are the children's children.
static func generations(c: CharacterData, people: Dictionary) -> Array:
	var grandchildren: Array[String] = []
	for child_id in c.children:
		var child: CharacterData = people.get(child_id)
		if child != null:
			for grandchild_id in child.children:
				if not grandchildren.has(grandchild_id):
					grandchildren.append(grandchild_id)
	var out: Array = []
	for group in [["Parents", c.parents], ["Spouses", c.spouses], ["Children", c.children], ["Grandchildren", grandchildren]]:
		var ids: Array = (group[1] as Array).filter(func(id: String) -> bool: return people.has(id))
		if not ids.is_empty():
			out.append([group[0], ids])
	return out


## The relation of `person` to `c` as a word: "Wife", "Concubine", "Dao companion", "Son", "Daughter",
## "Adopted son", "Father", "Grandson"... ("Relative" when unknown).
static func relation_word(c: CharacterData, person: CharacterData) -> String:
	var female := person.gender == "female"
	if c.spouses.has(person.id):
		var rank := String(c.spouse_ranks.get(person.id, ""))
		return String(RANK_WORDS.get(rank, "Spouse"))
	if c.children.has(person.id):
		var word := "daughter" if female else "son"
		return "Adopted " + word if Adoption.is_adopted(person) else word.capitalize()
	if c.parents.has(person.id):
		return "Mother" if female else "Father"
	return "Granddaughter" if female else "Grandson"


## Short realm tag for list rows: "Mortal", "QR 3" (Qi Refining layer), else the realm's first word.
static func realm_short(person: CharacterData, data: GameData) -> String:
	var realm: RealmDef = data.realms[person.realm_index]
	if realm.id == "mortal":
		return "Mortal"
	if realm.id == "qi_refining":
		return "QR %d" % (person.stage + 1)
	return realm.name.get_slice(" ", 0)


## The row tag: realm and age, or "(died, age N)" for the departed.
static func row_tag(person: CharacterData, data: GameData) -> String:
	if not person.alive:
		return "(died, age %d)" % person.age_years()
	return "%s  %d" % [realm_short(person, data), person.age_years()]


## WU-807: the last two milestone notes (SIM-335 `Children.notes`) whose text names `person`, oldest first, each dated
## ("Year 4, Month 2: ..."); undated old-save notes show bare.
static func milestone_lines(person: CharacterData, flags: Dictionary) -> PackedStringArray:
	var hits: Array[String] = []
	for note in Children.notes(flags):
		var text := String(note["text"])
		if not text.begins_with(person.name + " "):  # not "Shen Lin" for "Shen Li"
			continue
		var day := int(note["day"])
		hits.append("%s: %s" % [Calendar.format_date(day), text] if day >= 0 else text)
	var out: PackedStringArray = []
	for line in hits.slice(maxi(0, hits.size() - 2)):
		out.append(line)
	return out


## WU-807: true for a living child of `parent` who has reached the coming-of-age year.
static func came_of_age(parent: CharacterData, person: CharacterData, data: GameData) -> bool:
	return person.alive and parent.children.has(person.id) and person.age_years() >= int(data.family.get("coming_of_age", 16))


## WU-812/WU-814: the dim line under an own child's row: "Married to <Name> (<Clan>, <standing>)" (grandchildren have rows of their own).
static func marriage_lines(person: CharacterData, people: Dictionary, clans: Dictionary = {}, data: GameData = null) -> PackedStringArray:
	var out: PackedStringArray = []
	var spouse_names: PackedStringArray = []
	for sid in person.spouses:
		var sp: CharacterData = people.get(sid)
		if sp != null:
			var note := Family.match_candidate_note(sid, clans, data) if data != null else ""  # WU-814: clan and standing
			spouse_names.append("%s (%s)" % [sp.name, note] if note != "" else sp.name)
	if not spouse_names.is_empty():
		out.append("Married to %s" % ", ".join(spouse_names))
	return out


## WU-812: true for a living, unmarried own child or grandchild of age (the "Arrange a match" button shows).
static func can_offer_match(parent: CharacterData, person: CharacterData, data: GameData, people: Dictionary) -> bool:
	var adult := person.alive and person.age_years() >= int(data.family.get("coming_of_age", 16))
	return adult and Family.is_child_or_grandchild(parent, person.id, people) and Family.living_spouses(person, people).is_empty()  # SIM-349


## The figure look of a relative: a child figure under 16, grey hair when old, sect or plain robe.
static func look_of(person: CharacterData) -> Dictionary:
	var look: Dictionary = NPC_SCRIPT.look_of(person.id, Color("9a8f7a"))
	look["child"] = person.age_years() < 16
	return look


## WU-725: the pack face of a relative (same pick as every other card), null for the placeholder figure.
static func face_of(person: CharacterData) -> Texture2D:
	var tex: Texture2D = NPC_SCRIPT.face_for_id(person.id)
	return tex if PortraitBox.is_face(tex) else null


## WU-725: what the detail box shows: the pack face, else the figure frame.
static func portrait_of(person: CharacterData) -> Texture2D:
	var face := face_of(person)
	return face if face != null else PixelFigure.frame(look_of(person), "down", 0)


## The figure of `person` scaled `zoom`x (nearest) for button icons.
static func figure_texture(person: CharacterData, zoom: int) -> Texture2D:
	var img: Image = PixelFigure.frame(look_of(person), "down", 0).get_image().duplicate()
	img.resize(img.get_width() * zoom, img.get_height() * zoom, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)


## Detail lines for relative `person`.
static func person_lines(c: CharacterData, person: CharacterData, data: GameData, people: Dictionary, favor: Dictionary, clan: ClanData) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not person.alive:
		lines.append("Departed: %s, at %d." % [person.cause_of_death if person.cause_of_death != "" else "passed away", person.age_years()])
		return lines
	lines.append("%s, age %d" % [Cultivation.realm_label(person, data), person.age_years()])
	lines.append("Spiritual root: %s" % SpiritualRoots.describe(person.spiritual_roots, data))
	var bloodline := Bloodlines.describe(person, data)
	if bloodline != "":
		lines.append("Bloodline: %s" % bloodline)
	lines.append("Lives in %s" % Exploration.region_name(data, Npcs.region_of(person, data)))
	var sect := Sects.member_text(person, data)
	if sect != "":
		lines.append("%s%s" % [sect.left(1).to_upper(), sect.substr(1)])
	if clan != null and clan.members.has(person.id):
		var rank := Clans.rank_name(data, String(clan.members[person.id]), person.gender)
		if Clans.heir(clan, c, people, data) == person.id:
			rank += ", %s" % Clans.heir_title(data, person.gender)
		lines.append("%s of the %s" % [rank, clan.name])
	if c.children.has(person.id) or Children.is_grandchild(c, person.id, people):  # SIM-352
		var assignment := Training.current(person)
		lines.append("Training: %s" % (Training.assignment_name(data, assignment) if assignment != "" else "none"))
		if assignment == "" and person.age_years() < int(Training.rules(data).get("teach_min_age", 8)):
			lines.append("Not yet cultivating: too young to be taught (from age %d)." % int(Training.rules(data).get("teach_min_age", 8)))
	if Children.is_pregnant(person):
		lines.append("With child.")
	return lines


func _rebuild() -> void:
	var p := GameState.player
	var data := GameState.data
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var people := GameState.npcs
	var groups := generations(p, people)
	var ids: Array = []
	if groups.is_empty():
		var empty := UIStyle.label(EMPTY_TEXT, 16, Color(0.7, 0.7, 0.7))
		empty.name = "Empty"
		empty.custom_minimum_size = Vector2(280, 0)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_list.add_child(empty)
	var placed: Array = []
	for group in groups:
		if group[0] == "Grandchildren":  # WU-814: shown under their parent's row below
			continue
		_list.add_child(UIStyle.label(String(group[0]), 16, Color(0.75, 0.75, 0.75)))
		for id in group[1]:
			_add_person_row(p, people[id], 0, ids)
			if p.children.has(id):
				for gid in (people[id] as CharacterData).children:
					var grand: CharacterData = people.get(gid)
					if grand != null and not placed.has(gid):
						placed.append(gid)
						_add_person_row(p, grand, 1, ids)
	if not ids.has(_selected):
		_selected = ids[0] if not ids.is_empty() else ""
	_show_details()


## One list row (button, tag, dim notes). Depth 1 = a grandchild, indented under its parent (WU-814).
func _add_person_row(p: CharacterData, person: CharacterData, depth: int, ids: Array) -> void:
	var data := GameState.data
	var people := GameState.npcs
	var id := person.id
	var indent := depth * GRANDCHILD_INDENT
	var b := UIStyle.button(person.name, _select.bind(String(id)))
	UIStyle.style_list_row(b)  # GFX-372
	var face := face_of(person)
	b.icon = face if face != null else figure_texture(person, 2)  # WU-725
	b.expand_icon = false
	b.add_theme_constant_override("icon_max_width", face.get_width() if face != null else PixelFigure.SIZE.x * 2)
	b.custom_minimum_size.y = (face.get_height() if face != null else PixelFigure.SIZE.y * 2) + 4
	UIStyle.fit_row_name(b, person.name, ROW_NAME_AVAIL - indent, 18, b.custom_minimum_size.y)  # WU-772
	var tag := UIStyle.label(row_tag(person, data), 13, Color(0.65, 0.65, 0.65))
	tag.name = "Tag"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tag.offset_right = -10
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_child(tag)
	b.name = String(id)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.toggle_mode = true
	b.focus_entered.connect(_select.bind(String(id)))
	if not person.alive:
		b.modulate = Color(1, 1, 1, 0.55)
	var holder: Control = b
	if depth > 0:
		var wrap := MarginContainer.new()
		wrap.name = "Wrap_%s" % id
		wrap.add_theme_constant_override("margin_left", indent)
		wrap.add_child(b)
		holder = wrap
	_list.add_child(holder)
	var extra: PackedStringArray = milestone_lines(person, GameState.world_flags)
	if came_of_age(p, person, data):
		extra.insert(0, "Came of age")
	if p.children.has(person.id):
		extra.append_array(marriage_lines(person, people, GameState.npc_clans, data))  # WU-812, WU-814
	if depth > 0:
		extra.insert(0, "Roots: %s" % String(SpiritualRoots.grade_for(person.spiritual_roots, data).get("name", "none")))
	if not extra.is_empty():
		var memo := UIStyle.label("\n".join(extra), 13, Color(0.6, 0.6, 0.6))
		memo.name = "Notes_%s" % id
		memo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		memo.custom_minimum_size = Vector2(ROW_NAME_AVAIL + 60 - indent, 0)
		if depth > 0:
			var mwrap := MarginContainer.new()
			mwrap.add_theme_constant_override("margin_left", indent)
			mwrap.add_child(memo)
			_list.add_child(mwrap)
		else:
			_list.add_child(memo)
	ids.append(String(id))


func _select(id: String) -> void:
	_selected = id
	_show_details()
	_scroll_to_selected.call_deferred()


## WU-820: keep the selected row in view when it was picked by code (or a long list scrolled away).
func _scroll_to_selected() -> void:
	if _scroll == null or not is_inside_tree() or not _list.has_node(NodePath(_selected)):
		return
	var row: Control = _list.get_node(NodePath(_selected))
	_scroll.ensure_control_visible(row.get_parent() if row.get_parent() != _list else row)


func _show_details() -> void:
	var p := GameState.player
	var data := GameState.data
	for b in _list.find_children("*", "Button", true, false):
		(b as Button).set_pressed_no_signal(b.name == _selected)
	for row in [_actions, _sect_actions, _favor_slot]:
		for child in row.get_children():
			row.remove_child(child)
			child.queue_free()
	var person: CharacterData = GameState.npcs.get(_selected)
	_name.visible = person != null
	_info.visible = person != null
	_relation.visible = person != null
	_portrait.visible = person != null
	if person == null:
		return
	_name.text = person.name
	_relation.text = "%s, age %d" % [relation_word(p, person), person.age_years()]
	_portrait.set_portrait(portrait_of(person))
	_portrait.modulate = Color.WHITE if person.alive else Color(1, 1, 1, 0.5)
	_info.text = "\n".join(person_lines(p, person, data, GameState.npcs, GameState.npc_favor, GameState.clan))
	if person.alive and GameState.npc_favor.has(person.id):
		_favor_slot.add_child(HudIcons.favor_row(int(GameState.npc_favor[person.id]), GameState.friendship_hearts(person.id), GameState.friendship_tier_count()))
	if not person.alive:
		return
	if p.children.has(person.id) or Children.is_grandchild(p, person.id, GameState.npcs):  # SIM-352
		var assigned := Training.current(person) != ""
		var training := UIStyle.button("Change training" if assigned else "Assign training", func(): EventBus.child_training_requested.emit())
		training.name = "Training"
		_actions.add_child(training)
		var teach := UIStyle.button("Teach", _show_teach.bind(person.id))
		teach.name = "Teach"
		var teach_reason := teach_age_reason(person, data)  # WU-822: a too-young child gets a disabled button and the reason
		if teach_reason != "":
			teach.disabled = true
			teach.tooltip_text = teach_reason
		_actions.add_child(teach)
		_add_sect_actions(p, person, data)  # SIM-357: own child or grandchild
		_add_match_actions(p, person, data)
	elif Family.grandparent_generation(p, person.id, GameState.npcs) == 2:
		_add_match_actions(p, person, data)
	var clan: ClanData = GameState.clan
	if clan != null and clan.members.has(person.id):
		var people := GameState.npcs.duplicate()
		people[p.id] = p
		var reason := Clans.check_designate(p, clan, person, people)
		var heir := UIStyle.button("Name as %s" % Clans.heir_title(data, person.gender), func(): GameState.designate_heir(person.id))
		heir.name = "NameHeir"
		heir.disabled = reason != ""
		heir.tooltip_text = reason
		_actions.add_child(heir)


## WU-812: the match candidates of `child_id` with a Choose button each; Cancel (or ui_cancel) closes the list.
func _show_match(child_id: String) -> void:
	var child: CharacterData = GameState.npcs.get(child_id)
	if child == null:
		return
	_match_open = true
	for c in _sect_actions.get_children():
		_sect_actions.remove_child(c)
		c.queue_free()
	var p := GameState.player
	var data := GameState.data
	var gift := int(Family.child_match_rules(data).get("gift_stones", 0))
	_sect_actions.add_child(UIStyle.label("The betrothal gift costs %d spirit stones." % gift, 14, Color(0.6, 0.6, 0.6)))
	for cid in Family.child_match_candidates(p, child, GameState.npcs, data, GameState.npc_favor, GameState.npc_clans):
		var cand: CharacterData = GameState.npcs[cid]
		var row := HBoxContainer.new()
		row.name = "Cand_" + String(cid)
		row.add_theme_constant_override("separation", 8)
		var info := UIStyle.label("%s, %d, %s, %s, %s" % [cand.name, cand.age_years(), Cultivation.realm_label(cand, data), String(SpiritualRoots.grade_for(cand.spiritual_roots, data).get("name", "No root")), Exploration.region_name(data, Npcs.region_of(cand, data))], 14)
		var clan_note := GameState.child_match_note(String(cid))  # SIM-347: "<Clan>, <standing>"
		if clan_note != "":
			info.text += " (%s)" % clan_note
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(info)
		var reason := Family.check_child_match(p, child, cand, int(GameState.npc_favor.get(child_id, 0)), p.item_count("spirit_stone"), GameState.npcs, data, GameState.npc_favor)
		var choose := UIStyle.button("Choose", _choose_match.bind(child_id, String(cid)))
		choose.name = "Choose"
		choose.disabled = reason != ""
		choose.tooltip_text = reason
		row.add_child(choose)
		_sect_actions.add_child(row)
	var cancel := UIStyle.button("Cancel", _close_match)
	cancel.name = "CancelMatch"
	_sect_actions.add_child(cancel)
	var first: Button = cancel
	for row in _sect_actions.get_children():
		var ch := row.get_node_or_null("Choose") as Button
		if ch != null and not ch.disabled:
			first = ch
			break
	_grab.call_deferred(first)


func _choose_match(child_id: String, npc_id: String) -> void:
	_match_open = false
	GameState.arrange_child_match(child_id, npc_id)
	_rebuild()
	_focus_selected.call_deferred()


func _close_match() -> void:
	_match_open = false
	_show_details()
	var b := _actions.get_node_or_null("Match") as Button
	if b != null and not b.disabled:
		_grab.call_deferred(b)
	else:
		_focus_selected.call_deferred()


func _grab(b: Button) -> void:
	if is_instance_valid(b) and b.is_inside_tree() and b.is_visible_in_tree():
		b.grab_focus()


## WU-822: why `person` cannot be taught yet (age), or "".
static func teach_age_reason(person: CharacterData, data: GameData) -> String:
	var min_age := int(Training.rules(data).get("teach_min_age", 8))
	if person.age_years() < min_age:
		return "%s is too young to be taught (from age %d)." % [person.name, min_age]
	return ""


## WU-805: "Teach the <technique>" per technique the player knows (disabled with the Training.check_teach reason).
func _show_teach(child_id: String) -> void:
	var child: CharacterData = GameState.npcs.get(child_id)
	if child == null:
		return
	for c in _sect_actions.get_children():
		_sect_actions.remove_child(c)
		c.queue_free()
	var p := GameState.player
	var data := GameState.data
	var ids: Array = p.techniques.keys()
	ids.sort()
	if ids.is_empty():
		_sect_actions.add_child(UIStyle.label("You know no technique to teach yet.", 14, Color(0.6, 0.6, 0.6)))
	for tech_id: String in ids:
		var reason := Training.check_teach(p, child, tech_id, data, GameState.npcs)
		var b := UIStyle.button("Teach the %s" % (data.techniques[tech_id] as TechniqueDef).name, GameState.teach_technique.bind(child_id, tech_id))
		b.name = "Teach_" + tech_id
		b.disabled = reason != ""
		b.tooltip_text = reason
		_sect_actions.add_child(b)
	for b in _sect_actions.get_children():  # focus the first technique that can be taught, not only the first row
		if b is Button and not (b as Button).disabled:
			(b as Button).grab_focus.call_deferred()
			break


## "Send to <sect>" per sect for a child outside any sect (disabled with the
## Sects.check_send_child reason), or "Recall from <sect>" (FAM-009c).
func _add_sect_actions(p: CharacterData, child: CharacterData, data: GameData) -> void:
	if not child.is_rogue():
		var sect_name := (data.sects[child.sect["id"]] as SectDef).name if data.sects.has(String(child.sect["id"])) else "sect"
		var recall := UIStyle.button("Recall from the %s" % sect_name, func(): GameState.recall_child_from_sect(child.id))
		recall.name = "Recall"
		_sect_actions.add_child(recall)
		return
	var min_age := int(data.family.get("sect_entry", {}).get("min_age_years", 12))
	if child.age_years() < min_age:
		_sect_actions.add_child(UIStyle.label("Sects take disciples from age %d." % min_age, 14, Color(0.6, 0.6, 0.6)))
		return
	var ids: Array = data.sects.keys()
	ids.sort()
	for sect_id: String in ids:
		var reason := Sects.check_send_child(p, child, data, sect_id, GameState.npcs)
		var send := UIStyle.button("Send to the %s" % (data.sects[sect_id] as SectDef).name, func(): GameState.send_child_to_sect(child.id, sect_id))
		send.name = "Send_" + sect_id
		send.disabled = reason != ""
		send.tooltip_text = reason
		_sect_actions.add_child(send)


func _focus_selected() -> void:
	if not visible:
		return
	var b: Button = _list.find_child(_selected, true, false) as Button if _selected != "" else null
	if b != null:
		b.grab_focus()
	else:
		_close_button.grab_focus()


func _on_player_changed_rebuild() -> void:
	if visible:
		_rebuild()


## SIM-349: the "Arrange a match" button (own child or grandchild of age, unmarried).
func _add_match_actions(p: CharacterData, person: CharacterData, data: GameData) -> void:
	if can_offer_match(p, person, data, GameState.npcs):
		var cands := Family.child_match_candidates(p, person, GameState.npcs, data, GameState.npc_favor, GameState.npc_clans)  # SIM-347: skips people you court
		var reason := ""
		if cands.is_empty():  # the rule reason (favor, rules) wins over the generic no-candidate line
			reason = Family.check_child_match(p, person, null, int(GameState.npc_favor.get(person.id, 0)), -1, GameState.npcs, data, GameState.npc_favor)
			if reason == "" or reason.ends_with("cannot marry."):
				reason = "No suitable match lives near %s." % person.name
		var match_b := UIStyle.button("Arrange a match", _show_match.bind(person.id))
		match_b.name = "Match"
		match_b.disabled = cands.is_empty()
		match_b.tooltip_text = reason
		_actions.add_child(match_b)
		if match_b.disabled:
			var dim := UIStyle.label(reason, 14, Color(0.6, 0.6, 0.6))
			dim.name = "MatchReason"
			_sect_actions.add_child(dim)
	if _match_open:
		_show_match(person.id)
